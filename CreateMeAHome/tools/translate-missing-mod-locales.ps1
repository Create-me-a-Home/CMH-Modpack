$ErrorActionPreference = 'Stop'
$skipNamespaces = @('chipped')
$batchSize = 8
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root 'resourcepacks/Create Me a Home Overrides/assets'
$delimiter = '|||CMH_MOD_TRANSLATION|||'
$targets = @('fr_fr.json', 'es_es.json')
$languages = @{ 'fr_fr.json' = 'fr'; 'es_es.json' = 'es' }

function Translate-Chunk($chunk, $language) {
  for ($attempt = 1; $attempt -le 4; $attempt++) {
    try {
      $query = [uri]::EscapeDataString(($chunk -join $delimiter))
      $url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=$language&dt=t&q=$query"
      $response = Invoke-RestMethod -Uri $url -TimeoutSec 60
      $text = (($response[0] | ForEach-Object { $_[0] }) -join '')
      $parts = @($text -split [regex]::Escape($delimiter), -1)
      if ($parts.Count -eq $chunk.Count) { return $parts }
    } catch { Start-Sleep -Milliseconds (500 * $attempt) }
  }
  if ($chunk.Count -gt 1) {
    $middle = [Math]::Floor($chunk.Count / 2)
    return @(Translate-Chunk @($chunk[0..($middle - 1)]) $language) + @(Translate-Chunk @($chunk[$middle..($chunk.Count - 1)]) $language)
  }
  throw "Translation failed for: $($chunk[0])"
}

Get-ChildItem $assets -Directory | ForEach-Object {
  if ($skipNamespaces -contains $_.Name) { return }
  $dir = Join-Path $_.FullName 'lang'
  $sourcePath = Join-Path $dir 'en_us.json'
  if (-not (Test-Path $sourcePath)) { return }
  $source = Get-Content $sourcePath -Raw | ConvertFrom-Json
  foreach ($targetName in $targets) {
    $targetPath = Join-Path $dir $targetName
    $target = if (Test-Path $targetPath) { Get-Content $targetPath -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
    $targetNames = @($target.PSObject.Properties | ForEach-Object Name)
    $missing = @($source.PSObject.Properties | Where-Object { -not ($targetNames -contains $_.Name) -and $_.Value -is [string] -and $_.Value.Trim() })
    if (-not $missing.Count) { continue }
    $unique = @($missing | ForEach-Object Value | Select-Object -Unique)
    $translated = @{}
    for ($offset = 0; $offset -lt $unique.Count; $offset += $batchSize) {
      $end = [Math]::Min($offset + $batchSize, $unique.Count)
      $chunk = @($unique[$offset..($end - 1)])
      $parts = @(Translate-Chunk $chunk $languages[$targetName])
      for ($i = 0; $i -lt $chunk.Count; $i++) { $translated[$chunk[$i]] = $parts[$i] }
      Write-Host "$($_.Name)/$targetName $end/$($unique.Count)"
    }
    $output = [ordered]@{}
    foreach ($entry in $source.PSObject.Properties) {
      if ($targetNames -contains $entry.Name) { $output[$entry.Name] = $target.($entry.Name) }
      elseif ($translated.ContainsKey($entry.Value)) { $output[$entry.Name] = $translated[$entry.Value] }
      else { $output[$entry.Name] = $entry.Value }
    }
    $output | ConvertTo-Json -Depth 20 | Set-Content $targetPath -Encoding utf8
  }
}
