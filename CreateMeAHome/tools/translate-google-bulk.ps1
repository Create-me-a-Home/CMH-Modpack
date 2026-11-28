$ErrorActionPreference = 'Stop'
$batchSize = 8
$root = Split-Path -Parent $PSScriptRoot
$targets = @{
  'assets/cmh/lang' = @('fr_fr.json', 'en_us.json', 'es_es.json')
  'assets/cmh_tips/lang' = @('fr_fr.json', 'en_us.json', 'es_es.json')
}
$languages = @{ 'en_us.json' = 'en'; 'es_es.json' = 'es' }
$delimiter = '|||CMH_TRANSLATION|||'

function Translate-Chunk($chunk, $language, $delimiter) {
  for ($attempt = 1; $attempt -le 4; $attempt++) {
    try {
      $query = [uri]::EscapeDataString(($chunk -join $delimiter))
      $url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=fr&tl=$language&dt=t&q=$query"
      $response = Invoke-RestMethod -Uri $url -TimeoutSec 60
      $text = (($response[0] | ForEach-Object { $_[0] }) -join '')
      $parts = @($text -split [regex]::Escape($delimiter), -1)
      if ($parts.Count -eq $chunk.Count) { return $parts }
    } catch { Start-Sleep -Milliseconds (500 * $attempt) }
  }
  if ($chunk.Count -gt 1) {
    $middle = [Math]::Floor($chunk.Count / 2)
    return @(Translate-Chunk @($chunk[0..($middle - 1)]) $language $delimiter) + @(Translate-Chunk @($chunk[$middle..($chunk.Count - 1)]) $language $delimiter)
  }
  throw "Translation failed for: $($chunk[0])"
}

foreach ($relative in $targets.Keys) {
  $dir = Join-Path (Join-Path $root 'resourcepacks/Create Me a Home Overrides') $relative
  $source = Get-Content (Join-Path $dir 'fr_fr.json') -Raw | ConvertFrom-Json
  $entries = @($source.PSObject.Properties)
  $unique = @($entries | ForEach-Object Value | Where-Object { $_ -is [string] } | Select-Object -Unique)
  foreach ($targetName in $languages.Keys) {
    $translated = [ordered]@{}
    for ($offset = 0; $offset -lt $unique.Count; $offset += $batchSize) {
      $end = [Math]::Min($offset + $batchSize, $unique.Count)
      $chunk = @($unique[$offset..($end - 1)])
      $parts = @(Translate-Chunk $chunk $languages[$targetName] $delimiter)
      for ($i = 0; $i -lt $chunk.Count; $i++) { $translated[$chunk[$i]] = $parts[$i] }
      Write-Host "$targetName $relative $end/$($unique.Count)"
    }
    $output = [ordered]@{}
    foreach ($entry in $entries) {
      $output[$entry.Name] = if ($entry.Value -is [string]) { $translated[$entry.Value] } else { $entry.Value }
    }
    $output | ConvertTo-Json -Depth 20 | Set-Content (Join-Path $dir $targetName) -Encoding utf8
  }
}
