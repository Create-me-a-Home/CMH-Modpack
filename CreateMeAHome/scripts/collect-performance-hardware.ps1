# collect-performance-hardware.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId BENCH-01 -Seconds 60
#
# Collecte les metriques materielles demandees par le plan benchmark CMH.
# Les FPS restent a mesurer avec un outil client dedie.

param(
    [string]$PackDir = ".",
    [string]$ProfileName = "cmh-performance-benchmark",
    [string]$SceneId,
    [int]$ClientPid = 0,
    [int]$Seconds = 60,
    [int]$IntervalSeconds = 1,
    [string]$OutJson,
    [string]$OutArgs,
    [switch]$Quiet
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ReportsDir = Join-Path $PackDir "test-reports"
if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

function Resolve-ClientPid {
    if ($ClientPid -gt 0) {
        return $ClientPid
    }

    $profileDir = Join-Path $env:APPDATA "ModrinthApp\profiles\$ProfileName"
    $pidPath = Join-Path $profileDir "direct-client.pid"
    if (Test-Path $pidPath) {
        $fromFile = (Get-Content -Raw -LiteralPath $pidPath).Trim()
        $parsed = 0
        if ([int]::TryParse($fromFile, [ref]$parsed)) {
            $proc = Get-Process -Id $parsed -ErrorAction SilentlyContinue
            if ($proc) {
                return $parsed
            }
        }
    }

    $javaw = Get-Process -Name javaw -ErrorAction SilentlyContinue |
        Sort-Object StartTime -Descending |
        Select-Object -First 1
    if ($javaw) {
        return [int]$javaw.Id
    }

    throw "Client Minecraft javaw introuvable. Fournir -ClientPid ou relancer le profil benchmark."
}

function Get-NvidiaSample {
    $result = [pscustomobject]@{
        gpu_percent = $null
        vram_gb = $null
        vram_total_gb = $null
        source = "unavailable"
    }

    $output = & nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $output) {
        return $result
    }

    $first = @($output)[0]
    $parts = @($first -split "," | ForEach-Object { $_.Trim() })
    if ($parts.Count -ge 3) {
        $gpu = 0.0
        $used = 0.0
        $total = 0.0
        [void][double]::TryParse($parts[0], [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$gpu)
        [void][double]::TryParse($parts[1], [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$used)
        [void][double]::TryParse($parts[2], [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$total)
        $result.gpu_percent = $gpu
        $result.vram_gb = [math]::Round($used / 1024, 3)
        $result.vram_total_gb = [math]::Round($total / 1024, 3)
        $result.source = "nvidia-smi"
    }

    return $result
}

function Get-ThreadCpuMap($Process) {
    $map = @{}
    foreach ($thread in $Process.Threads) {
        if ($thread.TotalProcessorTime) {
            $map[[int]$thread.Id] = [double]$thread.TotalProcessorTime.TotalSeconds
        }
    }
    return $map
}

function Get-Stats($Values) {
    $numbers = @($Values | Where-Object { $null -ne $_ })
    if ($numbers.Count -eq 0) {
        return [pscustomobject]@{ avg = $null; min = $null; max = $null; p95 = $null }
    }

    $sorted = @($numbers | Sort-Object)
    $p95Index = [Math]::Min($sorted.Count - 1, [Math]::Ceiling($sorted.Count * 0.95) - 1)
    return [pscustomobject]@{
        avg = [math]::Round((($numbers | Measure-Object -Average).Average), 2)
        min = [math]::Round($sorted[0], 2)
        max = [math]::Round($sorted[$sorted.Count - 1], 2)
        p95 = [math]::Round($sorted[$p95Index], 2)
    }
}

if (-not $SceneId) {
    throw "SceneId est requis."
}
if ($Seconds -lt 1) {
    throw "Seconds doit etre >= 1."
}
if ($IntervalSeconds -lt 1) {
    throw "IntervalSeconds doit etre >= 1."
}

$resolvedPid = Resolve-ClientPid
$process = Get-Process -Id $resolvedPid -ErrorAction Stop
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if (-not $OutJson) {
    $safeScene = $SceneId -replace '[^a-zA-Z0-9_.-]', '-'
    $OutJson = Join-Path $ReportsDir "hardware-sample-$safeScene-$stamp.json"
}
else {
    $OutJson = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutJson)
}
if ($OutArgs) {
    $OutArgs = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutArgs)
}

$logicalProcessors = [Environment]::ProcessorCount
$samples = New-Object System.Collections.Generic.List[object]
$previousProcess = $process
$previousThreads = Get-ThreadCpuMap $previousProcess
$previousTime = Get-Date
$deadline = $previousTime.AddSeconds($Seconds)

if (-not $Quiet) {
    Write-Host "Collecte materielle CMH" -ForegroundColor Cyan
    Write-Host "Scene: $SceneId"
    Write-Host "Client PID: $resolvedPid"
    Write-Host "Duree: $Seconds s, intervalle: $IntervalSeconds s"
}

while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds $IntervalSeconds
    $now = Get-Date
    $elapsed = [Math]::Max(0.001, ($now - $previousTime).TotalSeconds)
    $currentProcess = Get-Process -Id $resolvedPid -ErrorAction Stop
    $currentThreads = Get-ThreadCpuMap $currentProcess
    $nvidia = Get-NvidiaSample

    $threadCpuTotalDelta = 0.0
    $topThreadPercent = $null
    foreach ($id in $currentThreads.Keys) {
        if ($previousThreads.ContainsKey($id)) {
            $threadDelta = $currentThreads[$id] - $previousThreads[$id]
            if ($threadDelta -gt 0) {
                $threadCpuTotalDelta += $threadDelta
            }
            $threadPercent = ($threadDelta / $elapsed) * 100
            if ($null -eq $topThreadPercent -or $threadPercent -gt $topThreadPercent) {
                $topThreadPercent = $threadPercent
            }
        }
    }
    $processCpuPercent = ($threadCpuTotalDelta / $elapsed / $logicalProcessors) * 100

    $sample = [pscustomobject]@{
        timestamp = $now.ToString("s")
        process_cpu_percent = [math]::Round([Math]::Max(0, $processCpuPercent), 2)
        cpu_main_thread_percent = if ($null -eq $topThreadPercent) { $null } else { [math]::Round([Math]::Max(0, $topThreadPercent), 2) }
        ram_gb = [math]::Round($currentProcess.WorkingSet64 / 1GB, 3)
        private_ram_gb = [math]::Round($currentProcess.PrivateMemorySize64 / 1GB, 3)
        gpu_percent = $nvidia.gpu_percent
        vram_gb = $nvidia.vram_gb
        vram_total_gb = $nvidia.vram_total_gb
        gpu_source = $nvidia.source
    }
    $samples.Add($sample) | Out-Null

    $previousProcess = $currentProcess
    $previousThreads = $currentThreads
    $previousTime = $now
}

$gpuStats = Get-Stats @($samples | ForEach-Object { $_.gpu_percent })
$vramStats = Get-Stats @($samples | ForEach-Object { $_.vram_gb })
$ramStats = Get-Stats @($samples | ForEach-Object { $_.ram_gb })
$privateRamStats = Get-Stats @($samples | ForEach-Object { $_.private_ram_gb })
$processCpuStats = Get-Stats @($samples | ForEach-Object { $_.process_cpu_percent })
$mainThreadStats = Get-Stats @($samples | ForEach-Object { $_.cpu_main_thread_percent })

$summary = [pscustomobject]@{
    generated = (Get-Date).ToString("s")
    scene_id = $SceneId
    client_pid = $resolvedPid
    seconds_requested = $Seconds
    interval_seconds = $IntervalSeconds
    sample_count = $samples.Count
    gpu_percent_avg = $gpuStats.avg
    gpu_percent_p95 = $gpuStats.p95
    gpu_percent_max = $gpuStats.max
    vram_gb_avg = $vramStats.avg
    vram_gb_max = $vramStats.max
    ram_gb_avg = $ramStats.avg
    ram_gb_max = $ramStats.max
    private_ram_gb_avg = $privateRamStats.avg
    private_ram_gb_max = $privateRamStats.max
    process_cpu_percent_avg = $processCpuStats.avg
    process_cpu_percent_p95 = $processCpuStats.p95
    cpu_main_thread_percent_avg = $mainThreadStats.avg
    cpu_main_thread_percent_p95 = $mainThreadStats.p95
    cpu_main_thread_percent_max = $mainThreadStats.max
    record_arguments = "-GpuPercent $($gpuStats.avg) -VramGb $($vramStats.avg) -RamGb $($ramStats.avg) -CpuMainThreadPercent $($mainThreadStats.avg)"
    cpu_process_source = "sum_thread_deltas"
    cpu_main_thread_source = "max_thread_delta"
}

[pscustomobject]@{
    summary = $summary
    samples = $samples
} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $OutJson -Encoding UTF8

if ($OutArgs) {
    $summary.record_arguments | Set-Content -LiteralPath $OutArgs -Encoding UTF8
}

if (-not $Quiet) {
    Write-Host "Rapport JSON: $OutJson"
    Write-Host "GPU avg: $($summary.gpu_percent_avg) %"
    Write-Host "VRAM avg: $($summary.vram_gb_avg) GB"
    Write-Host "RAM client avg: $($summary.ram_gb_avg) GB"
    Write-Host "CPU process avg: $($summary.process_cpu_percent_avg) %"
    Write-Host "CPU main thread avg: $($summary.cpu_main_thread_percent_avg) %"
    Write-Host "Arguments -Record:"
    Write-Host "  $($summary.record_arguments)"
    if ($OutArgs) {
        Write-Host "Arguments sauvegardes: $OutArgs"
    }
}
