# performance-benchmark.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Template
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -ListScenes
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Runbook
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Status
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -SceneId BENCH-01
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers -CollectHardware
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Record -SceneId BENCH-01 -AvgFps 58 -OnePercentLowFps 43 -MinFps 37 -AvgMspt 18 -P95Mspt 25 -GpuPercent 92 -VramGb 5.1 -RamGb 7.4 -CpuMainThreadPercent 65 -BaselineSnapshot .\test-reports\performance-baseline-snapshot-YYYYMMDD-HHMMSS.md -HardwareSampleJson .\test-reports\hardware-BENCH-01.json -HardwareArgsFile .\test-reports\hardware-BENCH-01.args.txt
#   powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId BENCH-01 -Seconds 60 -OutArgs .\test-reports\hardware-BENCH-01.args.txt
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv .\test-reports\performance-benchmark-results.csv
#   powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Compare -BeforeCsv .\before.csv -AfterCsv .\after.csv
#
# Genere et valide les mesures FPS/MSPT et charge materielle du plan performance CMH.

param(
    [string]$PackDir = ".",
    [string]$ResultsCsv = ".\test-reports\performance-benchmark-results.csv",
    [string]$BeforeCsv,
    [string]$AfterCsv,
    [string]$ConfigLabel = "CMH Balanced baseline",
    [string]$RunId,
    [string]$SceneId,
    [string]$Dimension = "overworld",
    [string]$LocationXyz = "",
    [string]$Weather,
    [string]$TimeOfDay,
    [string]$Shader = "Complementary Reimagined",
    [string]$ShaderPreset = "ComplementaryReimagined_r5.10 + EuphoriaPatches_1.11.2",
    [int]$RenderDistance = 20,
    [int]$SimulationDistance = 6,
    [int]$EntityDistancePercent = 75,
    [int]$ServerViewDistance = 14,
    [int]$WarmupSeconds = 120,
    [int]$MeasurementSeconds = 60,
    [double]$AvgFps,
    [double]$OnePercentLowFps,
    [double]$MinFps,
    [double]$AvgMspt,
    [double]$P95Mspt,
    [double]$GpuPercent,
    [double]$VramGb,
    [double]$RamGb,
    [double]$CpuMainThreadPercent,
    [string]$HardwareOutArgs,
    [string]$HardwareOutJson,
    [string]$BaselineSnapshot,
    [string]$HardwareSampleJson,
    [string]$HardwareArgsFile,
    [string]$SparkTpsEvidence,
    [string]$StatusNotes = "",
    [switch]$Template,
    [switch]$ListScenes,
    [switch]$Runbook,
    [switch]$Snapshot,
    [switch]$Status,
    [switch]$SceneGuide,
    [switch]$NextScene,
    [switch]$RunTimers,
    [switch]$CollectHardware,
    [switch]$Record,
    [switch]$Validate,
    [switch]$Compare
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot
$ProvidedParameters = @{} + $PSBoundParameters

$PackDir = (Resolve-Path $PackDir).Path
$ReportsDir = Join-Path $PackDir "test-reports"
if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}
Set-Location $PackDir

$scenes = @(
    [pscustomobject]@{ scene_id = "BENCH-01"; scene_name = "Nature"; avg_fps_min = 55; one_percent_low_min = 40; min_fps_min = 0; mspt_avg_max = 30; mspt_p95_max = 40; notes = "Biome riche, vegetation, eau, relief, faune locale, jour clair." },
    [pscustomobject]@{ scene_id = "BENCH-02"; scene_name = "Ocean"; avg_fps_min = 50; one_percent_low_min = 38; min_fps_min = 0; mspt_avg_max = 30; mspt_p95_max = 40; notes = "Eau shader et contenu aquatique; mesurer surface et sous l'eau si possible." },
    [pscustomobject]@{ scene_id = "BENCH-03"; scene_name = "Village"; avg_fps_min = 45; one_percent_low_min = 40; min_fps_min = 0; mspt_avg_max = 30; mspt_p95_max = 40; notes = "Village, stockage, panneaux, decorations, habitants et activite normale." },
    [pscustomobject]@{ scene_id = "BENCH-04"; scene_name = "Create"; avg_fps_min = 40; one_percent_low_min = 35; min_fps_min = 0; mspt_avg_max = 40; mspt_p95_max = 50; notes = "Usine Create moyenne/large; machines actives puis arretees si deux passages." },
    [pscustomobject]@{ scene_id = "BENCH-05"; scene_name = "Train"; avg_fps_min = 40; one_percent_low_min = 35; min_fps_min = 0; mspt_avg_max = 40; mspt_p95_max = 50; notes = "Train en mouvement dans zone chargee; noter les spikes de chargement." },
    [pscustomobject]@{ scene_id = "BENCH-06A"; scene_name = "Exploration pregenerated"; avg_fps_min = 50; one_percent_low_min = 38; min_fps_min = 0; mspt_avg_max = 40; mspt_p95_max = 50; notes = "Exploration rapide sur chunks pre-generes." },
    [pscustomobject]@{ scene_id = "BENCH-06B"; scene_name = "Exploration new chunks"; avg_fps_min = 40; one_percent_low_min = 30; min_fps_min = 0; mspt_avg_max = 45; mspt_p95_max = 50; notes = "Exploration rapide sur chunks non generes; chutes temporaires tolerees si non durables." },
    [pscustomobject]@{ scene_id = "BENCH-07"; scene_name = "Night rain"; avg_fps_min = 40; one_percent_low_min = 35; min_fps_min = 0; mspt_avg_max = 40; mspt_p95_max = 50; notes = "Nuit/pluie, shader actif, lumieres, particules et mobs." }
)

function Read-KeyValueFile($Path, [string]$SeparatorPattern) {
    $values = @{}
    if (-not (Test-Path $Path)) {
        return $values
    }

    foreach ($line in Get-Content -LiteralPath $Path) {
        $trimmed = "$line".Trim()
        if ($trimmed -eq "" -or $trimmed.StartsWith("#")) {
            continue
        }
        $parts = [regex]::Split($trimmed, $SeparatorPattern, 2)
        if ($parts.Count -eq 2) {
            $values[$parts[0].Trim()] = $parts[1].Trim()
        }
    }
    return $values
}

function Get-ValueOrEmpty($Map, [string]$Key) {
    if ($Map.ContainsKey($Key)) {
        return [string]$Map[$Key]
    }
    return ""
}

$columns = @(
    "run_id",
    "timestamp",
    "config_label",
    "scene_id",
    "scene_name",
    "dimension",
    "location_xyz",
    "weather",
    "time_of_day",
    "shader",
    "shader_preset",
    "render_distance",
    "simulation_distance",
    "entity_distance_percent",
    "server_view_distance",
    "warmup_seconds",
    "measurement_seconds",
    "avg_fps",
    "one_percent_low_fps",
    "min_fps",
    "avg_mspt",
    "p95_mspt",
    "gpu_percent",
    "vram_gb",
    "ram_gb",
    "cpu_main_thread_percent",
    "baseline_snapshot",
    "hardware_sample_json",
    "hardware_args_file",
    "spark_tps_evidence",
    "status_notes"
)

function New-TemplateRows {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    foreach ($scene in $scenes) {
        [pscustomobject]@{
            run_id = "cmh-balanced-$stamp"
            timestamp = (Get-Date).ToString("s")
            config_label = $ConfigLabel
            scene_id = $scene.scene_id
            scene_name = $scene.scene_name
            dimension = "overworld"
            location_xyz = ""
            weather = if ($scene.scene_id -eq "BENCH-07") { "rain" } else { "clear" }
            time_of_day = if ($scene.scene_id -eq "BENCH-07") { "night" } else { "day" }
            shader = "Complementary Reimagined"
            shader_preset = "ComplementaryReimagined_r5.10 + EuphoriaPatches_1.11.2"
            render_distance = 20
            simulation_distance = 6
            entity_distance_percent = 75
            server_view_distance = 14
            warmup_seconds = 120
            measurement_seconds = 60
            avg_fps = ""
            one_percent_low_fps = ""
            min_fps = ""
            avg_mspt = ""
            p95_mspt = ""
            gpu_percent = ""
            vram_gb = ""
            ram_gb = ""
            cpu_main_thread_percent = ""
            baseline_snapshot = ""
            hardware_sample_json = ""
            hardware_args_file = ""
            spark_tps_evidence = ""
            status_notes = $scene.notes
        }
    }
}

function Get-SceneById([string]$Id) {
    $scene = $scenes | Where-Object { $_.scene_id -eq $Id } | Select-Object -First 1
    if (-not $scene) {
        throw "Scene inconnue: $Id. Utiliser -ListScenes."
    }
    return $scene
}

function Assert-RecordParameters {
    if (-not $SceneId) { throw "SceneId est requis avec -Record." }
    foreach ($required in @("AvgFps", "OnePercentLowFps", "MinFps", "AvgMspt", "P95Mspt", "GpuPercent", "VramGb", "RamGb", "CpuMainThreadPercent", "BaselineSnapshot", "HardwareSampleJson")) {
        if (-not $ProvidedParameters.ContainsKey($required)) {
            throw "$required est requis avec -Record."
        }
    }
}

function Update-BenchmarkRecord {
    Assert-RecordParameters
    $scene = Get-SceneById $SceneId
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    if (-not (Test-Path $resolved)) {
        New-TemplateRows | Export-Csv -LiteralPath $resolved -NoTypeInformation -Encoding UTF8
    }

    $rows = @(Import-BenchmarkCsv $resolved)
    $existing = $rows | Where-Object { $_.scene_id -eq $SceneId } | Select-Object -First 1
    if (-not $existing) {
        throw "Scene $SceneId absente du CSV $resolved. Regenerer le template."
    }

    if (-not $RunId) {
        $RunId = if ($existing.run_id) { $existing.run_id } else { "cmh-balanced-" + (Get-Date -Format "yyyyMMdd-HHmmss") }
    }
    if (-not $Weather) {
        $Weather = if ($SceneId -eq "BENCH-07") { "rain" } else { "clear" }
    }
    if (-not $TimeOfDay) {
        $TimeOfDay = if ($SceneId -eq "BENCH-07") { "night" } else { "day" }
    }

    foreach ($row in $rows) {
        if ($row.scene_id -eq $SceneId) {
            $row.run_id = $RunId
            $row.timestamp = (Get-Date).ToString("s")
            $row.config_label = $ConfigLabel
            $row.scene_name = $scene.scene_name
            $row.dimension = $Dimension
            $row.location_xyz = $LocationXyz
            $row.weather = $Weather
            $row.time_of_day = $TimeOfDay
            $row.shader = $Shader
            $row.shader_preset = $ShaderPreset
            $row.render_distance = $RenderDistance
            $row.simulation_distance = $SimulationDistance
            $row.entity_distance_percent = $EntityDistancePercent
            $row.server_view_distance = $ServerViewDistance
            $row.warmup_seconds = $WarmupSeconds
            $row.measurement_seconds = $MeasurementSeconds
            $row.avg_fps = $AvgFps.ToString([System.Globalization.CultureInfo]::InvariantCulture)
            $row.one_percent_low_fps = $OnePercentLowFps.ToString([System.Globalization.CultureInfo]::InvariantCulture)
            $row.min_fps = $MinFps.ToString([System.Globalization.CultureInfo]::InvariantCulture)
            $row.avg_mspt = $AvgMspt.ToString([System.Globalization.CultureInfo]::InvariantCulture)
            $row.p95_mspt = $P95Mspt.ToString([System.Globalization.CultureInfo]::InvariantCulture)
            $row.gpu_percent = if ($ProvidedParameters.ContainsKey("GpuPercent")) { $GpuPercent.ToString([System.Globalization.CultureInfo]::InvariantCulture) } else { $row.gpu_percent }
            $row.vram_gb = if ($ProvidedParameters.ContainsKey("VramGb")) { $VramGb.ToString([System.Globalization.CultureInfo]::InvariantCulture) } else { $row.vram_gb }
            $row.ram_gb = if ($ProvidedParameters.ContainsKey("RamGb")) { $RamGb.ToString([System.Globalization.CultureInfo]::InvariantCulture) } else { $row.ram_gb }
            $row.cpu_main_thread_percent = if ($ProvidedParameters.ContainsKey("CpuMainThreadPercent")) { $CpuMainThreadPercent.ToString([System.Globalization.CultureInfo]::InvariantCulture) } else { $row.cpu_main_thread_percent }
            $row.baseline_snapshot = $BaselineSnapshot
            $row.hardware_sample_json = $HardwareSampleJson
            $row.hardware_args_file = $HardwareArgsFile
            $row.spark_tps_evidence = $SparkTpsEvidence
            $row.status_notes = if ($StatusNotes) { $StatusNotes } else { $scene.notes }
        }
    }

    $rows | Export-Csv -LiteralPath $resolved -NoTypeInformation -Encoding UTF8
    $results = Test-BenchmarkRows $rows
    $sceneResult = $results | Where-Object { $_.scene_id -eq $SceneId } | Select-Object -First 1
    Write-Host "Mesure enregistree: $SceneId $($scene.scene_name)"
    Write-Host "Status scene: $($sceneResult.status)"
    Write-Host "Finding: $($sceneResult.finding)"
    Write-Host "CSV: $resolved"
}

function Convert-ToNumber($Value, $Name, $SceneId, [switch]$Required) {
    if ($null -eq $Value -or "$Value".Trim() -eq "") {
        if ($Required) {
            throw "${SceneId}: valeur manquante pour $Name."
        }
        return $null
    }

    $normalized = "$Value".Trim().Replace(",", ".")
    $number = 0.0
    if (-not [double]::TryParse($normalized, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$number)) {
        throw "${SceneId}: valeur non numerique pour ${Name}: $Value"
    }
    return $number
}

function Resolve-EvidencePath([string]$Value) {
    if (-not $Value -or $Value.Trim() -eq "") {
        return ""
    }

    $trimmed = $Value.Trim()
    if ([System.IO.Path]::IsPathRooted($trimmed)) {
        return $trimmed
    }
    return Join-Path $PackDir $trimmed
}

function Test-EvidencePath([string]$Value, [string]$Name, [string]$SceneId) {
    $resolved = Resolve-EvidencePath $Value
    if (-not $resolved) {
        return "${SceneId}: preuve manquante pour $Name."
    }
    if (-not (Test-Path -LiteralPath $resolved)) {
        return "${SceneId}: preuve introuvable pour ${Name}: $Value"
    }
    return ""
}

function Import-BenchmarkCsv($Path) {
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    if (-not (Test-Path $resolved)) {
        throw "CSV introuvable: $resolved"
    }
    $rows = @(Import-Csv -LiteralPath $resolved)
    if ($rows.Count -eq 0) {
        throw "CSV vide: $resolved"
    }
    foreach ($column in @("run_id", "scene_id", "scene_name")) {
        if (-not ($rows[0].PSObject.Properties.Name -contains $column)) {
            throw "Colonne manquante dans ${resolved}: $column"
        }
    }
    foreach ($row in $rows) {
        foreach ($column in $columns) {
            if (-not ($row.PSObject.Properties.Name -contains $column)) {
                $row | Add-Member -MemberType NoteProperty -Name $column -Value ""
            }
        }
    }
    return $rows
}

function Test-MeasurementColumnsPresent($Row) {
    return ($Row -and
        "$($Row.avg_fps)".Trim() -ne "" -and
        "$($Row.one_percent_low_fps)".Trim() -ne "" -and
        "$($Row.min_fps)".Trim() -ne "" -and
        "$($Row.avg_mspt)".Trim() -ne "" -and
        "$($Row.p95_mspt)".Trim() -ne "" -and
        "$($Row.gpu_percent)".Trim() -ne "" -and
        "$($Row.vram_gb)".Trim() -ne "" -and
        "$($Row.ram_gb)".Trim() -ne "" -and
        "$($Row.cpu_main_thread_percent)".Trim() -ne "" -and
        "$($Row.baseline_snapshot)".Trim() -ne "" -and
        "$($Row.hardware_sample_json)".Trim() -ne "")
}

function Get-NextUnmeasuredScene {
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    if (-not (Test-Path $resolved)) {
        return $scenes | Select-Object -First 1
    }

    $rows = @(Import-BenchmarkCsv $resolved)
    foreach ($scene in $scenes) {
        $row = $rows | Where-Object { $_.scene_id -eq $scene.scene_id } | Select-Object -Last 1
        if (-not (Test-MeasurementColumnsPresent $row)) {
            return $scene
        }
    }
    return $null
}

function Test-BenchmarkRows($Rows) {
    $results = New-Object System.Collections.Generic.List[object]
    $requiredIds = @($scenes.scene_id)

    foreach ($scene in $scenes) {
        $matching = @($Rows | Where-Object { $_.scene_id -eq $scene.scene_id })
        if ($matching.Count -eq 0) {
            $results.Add([pscustomobject]@{
                scene_id = $scene.scene_id
                scene_name = $scene.scene_name
                status = "missing"
                avg_fps = $null
                one_percent_low_fps = $null
                min_fps = $null
                avg_mspt = $null
                p95_mspt = $null
                gpu_percent = $null
                vram_gb = $null
                ram_gb = $null
                cpu_main_thread_percent = $null
                finding = "Scene absente du CSV."
            }) | Out-Null
            continue
        }

        $row = $matching | Select-Object -Last 1
        try {
            $avgFps = Convert-ToNumber $row.avg_fps "avg_fps" $scene.scene_id -Required
            $lowFps = Convert-ToNumber $row.one_percent_low_fps "one_percent_low_fps" $scene.scene_id -Required
            $minFps = Convert-ToNumber $row.min_fps "min_fps" $scene.scene_id
            $avgMspt = Convert-ToNumber $row.avg_mspt "avg_mspt" $scene.scene_id -Required
            $p95Mspt = Convert-ToNumber $row.p95_mspt "p95_mspt" $scene.scene_id -Required
            $gpuPercent = Convert-ToNumber $row.gpu_percent "gpu_percent" $scene.scene_id -Required
            $vramGb = Convert-ToNumber $row.vram_gb "vram_gb" $scene.scene_id -Required
            $ramGb = Convert-ToNumber $row.ram_gb "ram_gb" $scene.scene_id -Required
            $cpuMainThreadPercent = Convert-ToNumber $row.cpu_main_thread_percent "cpu_main_thread_percent" $scene.scene_id -Required
            $renderDistance = Convert-ToNumber $row.render_distance "render_distance" $scene.scene_id -Required
            $simulationDistance = Convert-ToNumber $row.simulation_distance "simulation_distance" $scene.scene_id -Required
            $entityDistancePercent = Convert-ToNumber $row.entity_distance_percent "entity_distance_percent" $scene.scene_id -Required
            $serverViewDistance = Convert-ToNumber $row.server_view_distance "server_view_distance" $scene.scene_id -Required
            $measurementSeconds = Convert-ToNumber $row.measurement_seconds "measurement_seconds" $scene.scene_id -Required
            $warmupSeconds = Convert-ToNumber $row.warmup_seconds "warmup_seconds" $scene.scene_id -Required
        }
        catch {
            $results.Add([pscustomobject]@{
                scene_id = $scene.scene_id
                scene_name = $scene.scene_name
                status = "fail"
                avg_fps = $row.avg_fps
                one_percent_low_fps = $row.one_percent_low_fps
                min_fps = $row.min_fps
                avg_mspt = $row.avg_mspt
                p95_mspt = $row.p95_mspt
                gpu_percent = $row.gpu_percent
                vram_gb = $row.vram_gb
                ram_gb = $row.ram_gb
                cpu_main_thread_percent = $row.cpu_main_thread_percent
                finding = $_.Exception.Message
            }) | Out-Null
            continue
        }

        $findings = @()
        if ($renderDistance -ne 20) { $findings += "render_distance doit rester 20." }
        if ($simulationDistance -lt 6) { $findings += "simulation_distance doit etre >= 6." }
        if ($entityDistancePercent -ne 75) { $findings += "entity_distance_percent doit rester 75." }
        if ($serverViewDistance -ne 14) { $findings += "server_view_distance doit rester 14." }
        if ("$($row.shader)".Trim() -eq "") { $findings += "shader doit etre renseigne et actif." }
        if ("$($row.shader_preset)".Trim() -eq "") { $findings += "shader_preset doit etre renseigne." }
        if ($warmupSeconds -lt 120) { $findings += "warmup_seconds doit etre >= 120." }
        if ($measurementSeconds -lt 60) { $findings += "measurement_seconds doit etre >= 60." }
        if ($avgFps -lt $scene.avg_fps_min) { $findings += "avg_fps $avgFps < seuil $($scene.avg_fps_min)." }
        if ($lowFps -lt $scene.one_percent_low_min) { $findings += "1% low $lowFps < seuil $($scene.one_percent_low_min)." }
        if ($avgMspt -gt $scene.mspt_avg_max) { $findings += "avg_mspt $avgMspt > seuil $($scene.mspt_avg_max)." }
        if ($p95Mspt -gt $scene.mspt_p95_max) { $findings += "p95_mspt $p95Mspt > seuil $($scene.mspt_p95_max)." }
        if ($gpuPercent -lt 0 -or $gpuPercent -gt 100) { $findings += "gpu_percent doit etre entre 0 et 100." }
        if ($cpuMainThreadPercent -lt 0 -or $cpuMainThreadPercent -gt 100) { $findings += "cpu_main_thread_percent doit etre entre 0 et 100." }
        if ($vramGb -le 0) { $findings += "vram_gb doit etre > 0." }
        if ($ramGb -le 0) { $findings += "ram_gb doit etre > 0." }
        foreach ($evidenceFinding in @(
            (Test-EvidencePath $row.baseline_snapshot "baseline_snapshot" $scene.scene_id),
            (Test-EvidencePath $row.hardware_sample_json "hardware_sample_json" $scene.scene_id)
        )) {
            if ($evidenceFinding) {
                $findings += $evidenceFinding
            }
        }
        if ("$($row.hardware_args_file)".Trim() -ne "") {
            $hardwareArgsFinding = Test-EvidencePath $row.hardware_args_file "hardware_args_file" $scene.scene_id
            if ($hardwareArgsFinding) {
                $findings += $hardwareArgsFinding
            }
        }

        $status = if ($findings.Count -eq 0) { "pass" } else { "fail" }
        $results.Add([pscustomobject]@{
            scene_id = $scene.scene_id
            scene_name = $scene.scene_name
            status = $status
            avg_fps = $avgFps
            one_percent_low_fps = $lowFps
            min_fps = $minFps
            avg_mspt = $avgMspt
            p95_mspt = $p95Mspt
            gpu_percent = $gpuPercent
            vram_gb = $vramGb
            ram_gb = $ramGb
            cpu_main_thread_percent = $cpuMainThreadPercent
            finding = if ($findings.Count -eq 0) { "OK" } else { $findings -join " " }
        }) | Out-Null
    }

    foreach ($row in $Rows) {
        if ($row.scene_id -notin $requiredIds) {
            $results.Add([pscustomobject]@{
                scene_id = $row.scene_id
                scene_name = $row.scene_name
                status = "warn"
                avg_fps = $row.avg_fps
                one_percent_low_fps = $row.one_percent_low_fps
                min_fps = $row.min_fps
                avg_mspt = $row.avg_mspt
                p95_mspt = $row.p95_mspt
                gpu_percent = $row.gpu_percent
                vram_gb = $row.vram_gb
                ram_gb = $row.ram_gb
                cpu_main_thread_percent = $row.cpu_main_thread_percent
                finding = "Scene supplementaire non bloquante."
            }) | Out-Null
        }
    }

    return $results.ToArray()
}

function Write-ValidationReport($Rows, $Results) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $jsonPath = Join-Path $ReportsDir "performance-benchmark-validation-$stamp.json"
    $mdPath = Join-Path $ReportsDir "performance-benchmark-validation-$stamp.md"
    $verdict = if (@($Results | Where-Object { $_.status -in @("fail", "missing") }).Count -eq 0) { "pass" } else { "fail" }

    [pscustomobject]@{
        date = (Get-Date).ToString("s")
        verdict = $verdict
        rows = $Rows
        results = $Results
    } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $jsonPath

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# CMH performance benchmark validation") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("- Date: $((Get-Date).ToString("s"))") | Out-Null
    $lines.Add("- Verdict: ``$verdict``") | Out-Null
    $lines.Add("- Source CSV: ``$ResultsCsv``") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("| Scene | Status | Avg FPS | 1% low | Min FPS | Avg MSPT | P95 MSPT | GPU % | VRAM GB | RAM GB | CPU main % | Finding |") | Out-Null
    $lines.Add("| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |") | Out-Null
    foreach ($result in $Results) {
        $lines.Add("| $($result.scene_id) $($result.scene_name) | $($result.status) | $($result.avg_fps) | $($result.one_percent_low_fps) | $($result.min_fps) | $($result.avg_mspt) | $($result.p95_mspt) | $($result.gpu_percent) | $($result.vram_gb) | $($result.ram_gb) | $($result.cpu_main_thread_percent) | $($result.finding) |") | Out-Null
    }
    $lines.Add("") | Out-Null
    $lines.Add("Critere: 20 chunks, shader actif, simulation >= 6, warmup >= 120s, mesure >= 60s, FPS/MSPT/GPU/VRAM/RAM/CPU renseignes, snapshot baseline et JSON hardware existants.") | Out-Null
    $lines | Set-Content -LiteralPath $mdPath

    Write-Host "Rapport JSON: $jsonPath"
    Write-Host "Rapport MD: $mdPath"
    Write-Host "Verdict: $verdict"
    if ($verdict -ne "pass") {
        exit 1
    }
}

function Write-BenchmarkStatus {
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    if (-not (Test-Path $resolved)) {
        Write-Host "CSV absent: $resolved" -ForegroundColor Yellow
        Write-Host "Generer: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Template"
        exit 1
    }

    $rows = Import-BenchmarkCsv $resolved
    $results = Test-BenchmarkRows $rows
    $passed = @($results | Where-Object { $_.status -eq "pass" }).Count
    $failed = @($results | Where-Object { $_.status -eq "fail" }).Count
    $missing = @($results | Where-Object { $_.status -eq "missing" }).Count
    $totalRequired = $scenes.Count
    $measuredRows = 0
    foreach ($scene in $scenes) {
        $row = $rows | Where-Object { $_.scene_id -eq $scene.scene_id } | Select-Object -Last 1
        if (Test-MeasurementColumnsPresent $row) {
            $measuredRows++
        }
    }

    Write-Host "Benchmark CSV: $resolved" -ForegroundColor Cyan
    Write-Host "Scenes mesurees: $measuredRows/$totalRequired"
    Write-Host "Scenes pass: $passed/$totalRequired"
    Write-Host "Scenes fail/incompletes: $failed"
    Write-Host "Scenes absentes: $missing"
    Write-Host ""
    $results |
        Select-Object scene_id, scene_name, status, avg_fps, one_percent_low_fps, avg_mspt, p95_mspt, gpu_percent, vram_gb, ram_gb, cpu_main_thread_percent, baseline_snapshot, hardware_sample_json, finding |
        Format-Table -AutoSize

    if (($failed + $missing) -gt 0) {
        exit 1
    }
}

function Get-LatestBaselineSnapshotPath {
    $snapshot = Get-ChildItem -LiteralPath $ReportsDir -Filter "performance-baseline-snapshot-*.md" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if ($snapshot) {
        return $snapshot.FullName
    }
    return "<baseline_snapshot.md>"
}

function Write-SceneGuide {
    if ($NextScene) {
        $next = Get-NextUnmeasuredScene
        if (-not $next) {
            Write-Host "Toutes les scenes ont deja des mesures dans le CSV." -ForegroundColor Green
            Write-Host "Valider: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv `"$ResultsCsv`""
            return
        }
        $script:SceneId = $next.scene_id
    }

    if (-not $SceneId) {
        throw "SceneId est requis avec -SceneGuide. Utiliser -ListScenes."
    }

    $scene = Get-SceneById $SceneId
    $weatherCommand = if ($scene.scene_id -eq "BENCH-07") { "/weather rain" } else { "/weather clear" }
    $timeCommand = if ($scene.scene_id -eq "BENCH-07") { "/time set night" } else { "/time set day" }
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    $hardwareArgsPath = if ($HardwareOutArgs) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($HardwareOutArgs) } else { Join-Path $ReportsDir "hardware-$($scene.scene_id).args.txt" }
    $hardwareJsonPath = if ($HardwareOutJson) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($HardwareOutJson) } else { Join-Path $ReportsDir "hardware-$($scene.scene_id).json" }
    $baselineSnapshotPath = Get-LatestBaselineSnapshotPath

    Write-Host "Scene: $($scene.scene_id) - $($scene.scene_name)" -ForegroundColor Cyan
    Write-Host "Seuils: avg FPS >= $($scene.avg_fps_min), 1% low >= $($scene.one_percent_low_min), avg MSPT <= $($scene.mspt_avg_max), p95 MSPT <= $($scene.mspt_p95_max)"
    Write-Host "Conditions en jeu:"
    Write-Host "  $weatherCommand"
    Write-Host "  $timeCommand"
    Write-Host "Notes: $($scene.notes)"
    Write-Host ""
    Write-Host "Avant la scene, verifier la baseline:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot"
    Write-Host ""
    Write-Host "Warmup: $WarmupSeconds secondes. Mesure: $MeasurementSeconds secondes."
    Write-Host "Apres la mesure, lancer en jeu: /spark tps"
    Write-Host "Si la session a ete lancee avec -EnableBenchmarkRcon:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -Command `"spark tps`""
    Write-Host "Relever aussi: GPU %, VRAM GB, RAM GB, CPU main thread %."
    Write-Host "Pendant la fenetre de mesure, collecte materielle conseillee:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId $($scene.scene_id) -Seconds $MeasurementSeconds -OutArgs `"$hardwareArgsPath`" -OutJson `"$hardwareJsonPath`""
    Write-Host ""

    if ($RunTimers) {
        Write-Host "Timer warmup lance..." -ForegroundColor Yellow
        Start-Sleep -Seconds $WarmupSeconds
        [console]::Beep(880, 250)
        Write-Host "Warmup termine. Demarrer la capture FPS maintenant." -ForegroundColor Green
        if ($CollectHardware) {
            Write-Host "Timer mesure + collecte materielle lances..." -ForegroundColor Yellow
            $hardwareArgs = @(
                "-ExecutionPolicy", "Bypass",
                "-File", (Join-Path $ScriptsDir "collect-performance-hardware.ps1"),
                "-SceneId", $scene.scene_id,
                "-Seconds", "$MeasurementSeconds",
                "-OutArgs", $hardwareArgsPath
            )
            $hardwareArgs += @("-OutJson", $hardwareJsonPath)
            & powershell @hardwareArgs
            if ($LASTEXITCODE -ne 0) {
                throw "Collecte materielle echouee pendant $($scene.scene_id)."
            }
        }
        else {
            Write-Host "Timer mesure lance..." -ForegroundColor Yellow
            Start-Sleep -Seconds $MeasurementSeconds
        }
        [console]::Beep(988, 250)
        Write-Host "Mesure terminee. Relever FPS et /spark tps." -ForegroundColor Green
        if ($CollectHardware -and (Test-Path $hardwareArgsPath)) {
            Write-Host "Arguments materiels sauvegardes:"
            Write-Host "  $hardwareArgsPath"
            Write-Host "  $((Get-Content -Raw -LiteralPath $hardwareArgsPath).Trim())"
        }
        Write-Host ""
    }
    else {
        Write-Host "Timers non lances. Ajouter -RunTimers pour cadencer warmup + mesure, ou -RunTimers -CollectHardware pour collecter les metriques materielles pendant la mesure." -ForegroundColor Yellow
        Write-Host ""
    }

    Write-Host "Commande d'enregistrement a remplir:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -ResultsCsv `"$resolved`" -Record -SceneId $($scene.scene_id) -AvgFps <avg> -OnePercentLowFps <low> -MinFps <min> -AvgMspt <avg_mspt> -P95Mspt <p95_mspt> -GpuPercent <gpu> -VramGb <vram> -RamGb <ram> -CpuMainThreadPercent <cpu> -BaselineSnapshot `"$baselineSnapshotPath`" -HardwareSampleJson `"$hardwareJsonPath`" -HardwareArgsFile `"$hardwareArgsPath`""
}

function Write-Runbook {
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    if (-not (Test-Path $resolved)) {
        New-TemplateRows | Export-Csv -LiteralPath $resolved -NoTypeInformation -Encoding UTF8
    }

    $rows = @(Import-BenchmarkCsv $resolved)
    $runIdForFile = ($rows | Select-Object -First 1).run_id
    if (-not $runIdForFile) {
        $runIdForFile = "cmh-balanced-" + (Get-Date -Format "yyyyMMdd-HHmmss")
    }
    $latestSnapshotPath = Get-LatestBaselineSnapshotPath

    $safeRunId = $runIdForFile -replace '[^a-zA-Z0-9_.-]', '-'
    $path = Join-Path $ReportsDir "performance-benchmark-runbook-$safeRunId.md"
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# CMH performance benchmark runbook") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("- Run ID: ``$runIdForFile``") | Out-Null
    $lines.Add("- CSV: ``$resolved``") | Out-Null
    $lines.Add("- Baseline: 1920x1080, render distance 20, simulation 6, entity distance 75 %, server view-distance 14, shader Complementary Reimagined LOW CMH.") | Out-Null
    $lines.Add("- Benchmark seed for new worlds: ``6420260828``.") | Out-Null
    $lines.Add("- Warmup: 120 secondes par scene.") | Out-Null
    $lines.Add("- Mesure: 60 secondes minimum par scene.") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("## Preuve baseline") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("Avant de mesurer, generer un snapshot des reglages reels:") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add('```powershell') | Out-Null
    $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot") | Out-Null
    $lines.Add('```') | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("Pour guider automatiquement la premiere scene incomplete:") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add('```powershell') | Out-Null
    $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers") | Out-Null
    $lines.Add('```') | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("Pour cadencer la premiere scene incomplete et collecter automatiquement GPU/VRAM/RAM/CPU pendant la mesure:") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add('```powershell') | Out-Null
    $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers -CollectHardware") | Out-Null
    $lines.Add('```') | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("## Mesures a relever") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("- FPS client: average, 1% low, minimum sur la fenetre de 60 secondes.") | Out-Null
    $lines.Add("- Serveur: lancer ``/spark tps`` apres la fenetre de mesure et relever MSPT mean/p95 sur 1 minute si disponible.") | Out-Null
    $lines.Add("- Variante serveur assistee: si la session a ete lancee avec ``start-performance-benchmark-session.ps1 -EnableBenchmarkRcon``, utiliser ``invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -Command `"spark tps`"``.") | Out-Null
    $lines.Add("- Diagnostic optionnel si une scene echoue: ``/spark profiler start --timeout 60`` puis conserver le lien ou le fichier genere.") | Out-Null
    $lines.Add("- Materiel obligatoire pour valider le plan: GPU %, VRAM GB, RAM GB, CPU main thread %. Ces valeurs servent a identifier GPU-bound, VRAM-bound, CPU-bound ou RAM/GC-bound si une scene echoue.") | Out-Null
    $lines.Add("- Collecte materielle assistee: ``collect-performance-hardware.ps1`` echantillonne le client pendant la mesure et imprime les arguments ``-GpuPercent``, ``-VramGb``, ``-RamGb`` et ``-CpuMainThreadPercent`` a recopier dans ``-Record``. Avec ``-OutArgs`` et ``-OutJson``, ces preuves sont sauvegardees en fichiers.") | Out-Null
    $lines.Add("- Preuves obligatoires a l'enregistrement: ``-BaselineSnapshot`` et ``-HardwareSampleJson`` doivent pointer vers des fichiers existants.") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("## Scenes") | Out-Null
    $lines.Add("") | Out-Null

    foreach ($scene in $scenes) {
        $row = $rows | Where-Object { $_.scene_id -eq $scene.scene_id } | Select-Object -First 1
        $weatherCommand = if ($scene.scene_id -eq "BENCH-07") { "/weather rain" } else { "/weather clear" }
        $timeCommand = if ($scene.scene_id -eq "BENCH-07") { "/time set night" } else { "/time set day" }
        $lines.Add("### $($scene.scene_id) - $($scene.scene_name)") | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add("- Seuils: avg FPS >= $($scene.avg_fps_min), 1% low >= $($scene.one_percent_low_min), avg MSPT <= $($scene.mspt_avg_max), p95 MSPT <= $($scene.mspt_p95_max).") | Out-Null
        $lines.Add("- Conditions: ``$weatherCommand`` puis ``$timeCommand``.") | Out-Null
        $lines.Add("- Coordonnees CSV actuelles: ``$($row.location_xyz)``.") | Out-Null
        $lines.Add("- Notes: $($scene.notes)") | Out-Null
        $lines.Add("- Assistant terminal:") | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add('```powershell') | Out-Null
        $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -SceneId $($scene.scene_id) -RunTimers -CollectHardware") | Out-Null
        $lines.Add('```') | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add("- Pendant 120s: ne pas enregistrer, laisser chunks/shader/entities se stabiliser.") | Out-Null
        $lines.Add("- Pendant 60s: capturer FPS average / 1% low / min, GPU %, VRAM GB, RAM GB, CPU main thread %, puis lancer ``/spark tps``.") | Out-Null
        $lines.Add("- Variante RCON si activee au demarrage de session:") | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add('```powershell') | Out-Null
        $lines.Add("powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -Command `"spark tps`"") | Out-Null
        $lines.Add('```') | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add("- Collecte materielle pendant la mesure:") | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add('```powershell') | Out-Null
        $lines.Add("powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId $($scene.scene_id) -Seconds 60 -OutArgs .\test-reports\hardware-$($scene.scene_id).args.txt -OutJson .\test-reports\hardware-$($scene.scene_id).json") | Out-Null
        $lines.Add('```') | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add("- Enregistrement:") | Out-Null
        $lines.Add("") | Out-Null
        $lines.Add('```powershell') | Out-Null
        $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Record -SceneId $($scene.scene_id) -AvgFps <avg> -OnePercentLowFps <low> -MinFps <min> -AvgMspt <avg_mspt> -P95Mspt <p95_mspt> -GpuPercent <gpu> -VramGb <vram> -RamGb <ram> -CpuMainThreadPercent <cpu> -BaselineSnapshot `"$latestSnapshotPath`" -HardwareSampleJson .\test-reports\hardware-$($scene.scene_id).json -HardwareArgsFile .\test-reports\hardware-$($scene.scene_id).args.txt") | Out-Null
        $lines.Add('```') | Out-Null
        $lines.Add("") | Out-Null
    }

    $lines.Add("## Validation") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add('```powershell') | Out-Null
    $lines.Add("powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv `"$resolved`"") | Out-Null
    $lines.Add('```') | Out-Null
    $lines | Set-Content -LiteralPath $path -Encoding UTF8

    Write-Host "Runbook benchmark: $path"
}

function Write-BaselineSnapshot {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $jsonPath = Join-Path $ReportsDir "performance-baseline-snapshot-$stamp.json"
    $mdPath = Join-Path $ReportsDir "performance-baseline-snapshot-$stamp.md"

    $yosbrPath = Join-Path $PackDir "config\yosbr\options.txt"
    $irisPath = Join-Path $PackDir "config\yosbr\config\iris.properties"
    $bobbyPath = Join-Path $PackDir "config\bobby.conf"
    $serverPropertiesPath = Join-Path $PackDir "test-profiles\server-current\server.properties"

    $yosbr = Read-KeyValueFile $yosbrPath ":"
    $iris = Read-KeyValueFile $irisPath "="
    $bobby = Read-KeyValueFile $bobbyPath "="
    $server = Read-KeyValueFile $serverPropertiesPath "="

    $shaderPackName = Get-ValueOrEmpty $iris "shaderPack"
    $shaderPresetPath = if ($shaderPackName) { Join-Path $PackDir ("shaderpacks\" + $shaderPackName + ".txt") } else { "" }
    $shaderPresetValues = Read-KeyValueFile $shaderPresetPath "="

    $checks = New-Object System.Collections.Generic.List[object]
    function Add-SnapshotCheck([string]$Name, [string]$Expected, [string]$Actual, [bool]$Pass, [string]$Source) {
        $checks.Add([pscustomobject]@{
            name = $Name
            expected = $Expected
            actual = $Actual
            status = if ($Pass) { "pass" } else { "fail" }
            source = $Source
        }) | Out-Null
    }

    Add-SnapshotCheck "renderDistance" "20" (Get-ValueOrEmpty $yosbr "renderDistance") ((Get-ValueOrEmpty $yosbr "renderDistance") -eq "20") $yosbrPath
    Add-SnapshotCheck "simulationDistance" "6" (Get-ValueOrEmpty $yosbr "simulationDistance") ((Get-ValueOrEmpty $yosbr "simulationDistance") -eq "6") $yosbrPath
    Add-SnapshotCheck "entityDistanceScaling" "0.75" (Get-ValueOrEmpty $yosbr "entityDistanceScaling") ((Get-ValueOrEmpty $yosbr "entityDistanceScaling") -eq "0.75") $yosbrPath
    Add-SnapshotCheck "graphicsMode" "1/fancy" (Get-ValueOrEmpty $yosbr "graphicsMode") ((Get-ValueOrEmpty $yosbr "graphicsMode") -eq "1") $yosbrPath
    Add-SnapshotCheck "particles" "1/reduced" (Get-ValueOrEmpty $yosbr "particles") ((Get-ValueOrEmpty $yosbr "particles") -eq "1") $yosbrPath
    Add-SnapshotCheck "enableShaders" "true" (Get-ValueOrEmpty $iris "enableShaders") ((Get-ValueOrEmpty $iris "enableShaders") -eq "true") $irisPath
    Add-SnapshotCheck "shaderPack" $ShaderPreset $shaderPackName ($shaderPackName -eq $ShaderPreset) $irisPath
    Add-SnapshotCheck "bobby.enabled" "true" (Get-ValueOrEmpty $bobby "enabled") ((Get-ValueOrEmpty $bobby "enabled") -eq "true") $bobbyPath
    Add-SnapshotCheck "bobby.max-render-distance" "32" (Get-ValueOrEmpty $bobby "max-render-distance") ((Get-ValueOrEmpty $bobby "max-render-distance") -eq "32") $bobbyPath
    Add-SnapshotCheck "bobby.no-block-entities" "true" (Get-ValueOrEmpty $bobby "no-block-entities") ((Get-ValueOrEmpty $bobby "no-block-entities") -eq "true") $bobbyPath
    Add-SnapshotCheck "server.level-seed" "6420260828" (Get-ValueOrEmpty $server "level-seed") ((Get-ValueOrEmpty $server "level-seed") -eq "6420260828") $serverPropertiesPath
    Add-SnapshotCheck "server.view-distance" "14" (Get-ValueOrEmpty $server "view-distance") ((Get-ValueOrEmpty $server "view-distance") -eq "14") $serverPropertiesPath
    Add-SnapshotCheck "server.sync-chunk-writes" "false" (Get-ValueOrEmpty $server "sync-chunk-writes") ((Get-ValueOrEmpty $server "sync-chunk-writes") -eq "false") $serverPropertiesPath
    Add-SnapshotCheck "server.simulation-distance" "6" (Get-ValueOrEmpty $server "simulation-distance") ((Get-ValueOrEmpty $server "simulation-distance") -eq "6") $serverPropertiesPath
    Add-SnapshotCheck "server.entity-broadcast-range-percentage" "75" (Get-ValueOrEmpty $server "entity-broadcast-range-percentage") ((Get-ValueOrEmpty $server "entity-broadcast-range-percentage") -eq "75") $serverPropertiesPath
    Add-SnapshotCheck "shader.shadowDistance" "128.0" (Get-ValueOrEmpty $shaderPresetValues "shadowDistance") ((Get-ValueOrEmpty $shaderPresetValues "shadowDistance") -eq "128.0") $shaderPresetPath
    Add-SnapshotCheck "shader.SSAO_QUALI_DEFINE" "0" (Get-ValueOrEmpty $shaderPresetValues "SSAO_QUALI_DEFINE") ((Get-ValueOrEmpty $shaderPresetValues "SSAO_QUALI_DEFINE") -eq "0") $shaderPresetPath
    Add-SnapshotCheck "shader.LIGHTSHAFT_QUALI_DEFINE" "0" (Get-ValueOrEmpty $shaderPresetValues "LIGHTSHAFT_QUALI_DEFINE") ((Get-ValueOrEmpty $shaderPresetValues "LIGHTSHAFT_QUALI_DEFINE") -eq "0") $shaderPresetPath
    Add-SnapshotCheck "shader.BLOOM" "false" (Get-ValueOrEmpty $shaderPresetValues "BLOOM") ((Get-ValueOrEmpty $shaderPresetValues "BLOOM") -eq "false") $shaderPresetPath

    $verdict = if (@($checks | Where-Object { $_.status -eq "fail" }).Count -eq 0) { "pass" } else { "fail" }
    [pscustomobject]@{
        date = (Get-Date).ToString("s")
        verdict = $verdict
        pack_dir = $PackDir
        checks = $checks
    } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $jsonPath -Encoding UTF8

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# CMH performance baseline snapshot") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("- Date: $((Get-Date).ToString("s"))") | Out-Null
    $lines.Add("- Verdict: ``$verdict``") | Out-Null
    $lines.Add("- Pack: ``$PackDir``") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("| Check | Status | Expected | Actual | Source |") | Out-Null
    $lines.Add("| --- | --- | --- | --- | --- |") | Out-Null
    foreach ($check in $checks) {
        $relativeSource = if ($check.source.StartsWith($PackDir, [System.StringComparison]::OrdinalIgnoreCase)) { $check.source.Substring($PackDir.Length + 1) } else { $check.source }
        $lines.Add("| $($check.name) | $($check.status) | $($check.expected) | $($check.actual) | $relativeSource |") | Out-Null
    }
    $lines | Set-Content -LiteralPath $mdPath -Encoding UTF8

    Write-Host "Snapshot JSON: $jsonPath"
    Write-Host "Snapshot MD: $mdPath"
    Write-Host "Verdict: $verdict"
    if ($verdict -ne "pass") {
        exit 1
    }
}

function Write-CompareReport($BeforeRows, $AfterRows) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $mdPath = Join-Path $ReportsDir "performance-benchmark-compare-$stamp.md"
    $jsonPath = Join-Path $ReportsDir "performance-benchmark-compare-$stamp.json"
    $comparison = New-Object System.Collections.Generic.List[object]

    foreach ($scene in $scenes) {
        $before = @($BeforeRows | Where-Object { $_.scene_id -eq $scene.scene_id } | Select-Object -Last 1)
        $after = @($AfterRows | Where-Object { $_.scene_id -eq $scene.scene_id } | Select-Object -Last 1)
        if ($before.Count -eq 0 -or $after.Count -eq 0) {
            $comparison.Add([pscustomobject]@{
                scene_id = $scene.scene_id
                scene_name = $scene.scene_name
                status = "missing"
                avg_fps_delta = $null
                one_percent_low_delta = $null
                avg_mspt_delta = $null
                finding = "Scene manquante dans avant ou apres."
            }) | Out-Null
            continue
        }

        $beforeAvg = Convert-ToNumber $before[0].avg_fps "before.avg_fps" $scene.scene_id -Required
        $afterAvg = Convert-ToNumber $after[0].avg_fps "after.avg_fps" $scene.scene_id -Required
        $beforeLow = Convert-ToNumber $before[0].one_percent_low_fps "before.one_percent_low_fps" $scene.scene_id -Required
        $afterLow = Convert-ToNumber $after[0].one_percent_low_fps "after.one_percent_low_fps" $scene.scene_id -Required
        $beforeMspt = Convert-ToNumber $before[0].avg_mspt "before.avg_mspt" $scene.scene_id -Required
        $afterMspt = Convert-ToNumber $after[0].avg_mspt "after.avg_mspt" $scene.scene_id -Required

        $comparison.Add([pscustomobject]@{
            scene_id = $scene.scene_id
            scene_name = $scene.scene_name
            status = "measured"
            avg_fps_delta = [math]::Round($afterAvg - $beforeAvg, 2)
            one_percent_low_delta = [math]::Round($afterLow - $beforeLow, 2)
            avg_mspt_delta = [math]::Round($afterMspt - $beforeMspt, 2)
            finding = "Positive FPS deltas are better; negative MSPT delta is better."
        }) | Out-Null
    }

    [pscustomobject]@{
        date = (Get-Date).ToString("s")
        before_csv = $BeforeCsv
        after_csv = $AfterCsv
        comparison = $comparison
    } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $jsonPath

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# CMH performance benchmark A/B compare") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("- Before: ``$BeforeCsv``") | Out-Null
    $lines.Add("- After: ``$AfterCsv``") | Out-Null
    $lines.Add("") | Out-Null
    $lines.Add("| Scene | Status | Avg FPS diff | 1% low diff | Avg MSPT diff | Finding |") | Out-Null
    $lines.Add("| --- | --- | ---: | ---: | ---: | --- |") | Out-Null
    foreach ($item in $comparison) {
        $lines.Add("| $($item.scene_id) $($item.scene_name) | $($item.status) | $($item.avg_fps_delta) | $($item.one_percent_low_delta) | $($item.avg_mspt_delta) | $($item.finding) |") | Out-Null
    }
    $lines | Set-Content -LiteralPath $mdPath

    Write-Host "Rapport JSON: $jsonPath"
    Write-Host "Rapport MD: $mdPath"
}

if ($Template) {
    $templatePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ResultsCsv)
    New-TemplateRows | Export-Csv -LiteralPath $templatePath -NoTypeInformation -Encoding UTF8
    Write-Host "Template benchmark: $templatePath"
    Write-Host "Remplir les colonnes avg_fps, one_percent_low_fps, min_fps, avg_mspt, p95_mspt, gpu_percent, vram_gb, ram_gb, cpu_main_thread_percent, baseline_snapshot et hardware_sample_json apres mesure en jeu."
}
elseif ($ListScenes) {
    $scenes |
        Select-Object scene_id, scene_name, avg_fps_min, one_percent_low_min, mspt_avg_max, mspt_p95_max, notes |
        Format-Table -AutoSize
}
elseif ($Runbook) {
    Write-Runbook
}
elseif ($Snapshot) {
    Write-BaselineSnapshot
}
elseif ($Status) {
    Write-BenchmarkStatus
}
elseif ($SceneGuide) {
    Write-SceneGuide
}
elseif ($Record) {
    Update-BenchmarkRecord
}
elseif ($Validate) {
    $rows = Import-BenchmarkCsv $ResultsCsv
    $results = Test-BenchmarkRows $rows
    Write-ValidationReport $rows $results
}
elseif ($Compare) {
    if (-not $BeforeCsv -or -not $AfterCsv) {
        throw "Utilise -BeforeCsv et -AfterCsv avec -Compare."
    }
    $beforeRows = Import-BenchmarkCsv $BeforeCsv
    $afterRows = Import-BenchmarkCsv $AfterCsv
    Write-CompareReport $beforeRows $afterRows
}
else {
    Write-Host "Choisir -Template, -ListScenes, -Runbook, -Snapshot, -Status, -SceneGuide, -Record, -Validate ou -Compare."
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Template"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Runbook"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Status"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -SceneId BENCH-01 -RunTimers"
    Write-Host "Exemple: powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Record -SceneId BENCH-01 -AvgFps 58 -OnePercentLowFps 43 -MinFps 37 -AvgMspt 18 -P95Mspt 25 -GpuPercent 92 -VramGb 5.1 -RamGb 7.4 -CpuMainThreadPercent 65 -BaselineSnapshot .\test-reports\performance-baseline-snapshot-YYYYMMDD-HHMMSS.md -HardwareSampleJson .\test-reports\hardware-BENCH-01.json"
}
