# run-client-server-smoke.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\run-client-server-smoke.ps1
#
# Lance un smoke test hybride serveur dedie + client direct + connexion locale.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$ProfileName = "cmh-benchmark-smoke",
    [string]$PlayerName = "Peyrlac",
    [string]$Server = "127.0.0.1:25565",
    [string]$JavaPath = $(if ($env:CMH_JAVA) { $env:CMH_JAVA } else { "java" }),
    [int]$ServerMemoryMb = 6144,
    [int]$ServerTimeoutSeconds = 900,
    [int]$ClientMemoryMb = 12288,
    [int]$ClientWaitSeconds = 400,
    [int]$StableConnectionSeconds = 120,
    [string]$BenchmarkRconPassword = "cmh-local-benchmark",
    [switch]$UseExistingServer,
    [switch]$NoResetWorld,
    [switch]$BackupWorldBeforeReset,
    [switch]$EnableBenchmarkRcon,
    [switch]$KeepRunning,
    [switch]$RequireBenchmarkMarker = $true,
    [switch]$MarkBenchmarkProfile = $true
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$ReportsDir = Join-Path $PackDir "test-reports"
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportJson = Join-Path $ReportsDir "client-server-smoke-$Stamp.json"
$ReportMd = Join-Path $ReportsDir "client-server-smoke-$Stamp.md"
$Steps = New-Object System.Collections.Generic.List[object]

if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

Set-Location $PackDir

function Add-Step($Id, $Name, $Status, $ExitCode, $Output, $Artifact) {
    $Steps.Add([pscustomobject]@{
        id = $Id
        name = $Name
        status = $Status
        exit_code = $ExitCode
        output = @($Output)
        artifact = $Artifact
    }) | Out-Null
}

function Invoke-Captured($Id, $Name, [scriptblock]$Command) {
    Write-Host "$Id $Name" -ForegroundColor Cyan
    $global:LASTEXITCODE = 0
    $output = @(& $Command 2>&1)
    $exitCode = $LASTEXITCODE
    $status = if ($exitCode -eq 0) { "pass" } else { "fail" }
    $output | ForEach-Object { Write-Host $_ }
    Add-Step $Id $Name $status $exitCode $output $null
    if ($exitCode -ne 0) {
        throw "$Id $Name a echoue."
    }
}

function Invoke-PowershellFileCaptured($Id, $Name, [string[]]$Arguments) {
    Write-Host "$Id $Name" -ForegroundColor Cyan
    $stdoutPath = Join-Path $env:TEMP "create-me-a-home-$Id-$Stamp.out.log"
    $stderrPath = Join-Path $env:TEMP "create-me-a-home-$Id-$Stamp.err.log"
    Remove-Item -LiteralPath $stdoutPath, $stderrPath -Force -ErrorAction SilentlyContinue

    $process = Start-Process -FilePath "powershell" `
        -ArgumentList $Arguments `
        -RedirectStandardOutput $stdoutPath `
        -RedirectStandardError $stderrPath `
        -WindowStyle Hidden `
        -Wait `
        -PassThru

    $output = @()
    if (Test-Path $stdoutPath) {
        $output += Get-Content -LiteralPath $stdoutPath -ErrorAction SilentlyContinue
    }
    if (Test-Path $stderrPath) {
        $output += Get-Content -LiteralPath $stderrPath -ErrorAction SilentlyContinue
    }

    $status = if ($process.ExitCode -eq 0) { "pass" } else { "fail" }
    $output | ForEach-Object { Write-Host $_ }
    Add-Step $Id $Name $status $process.ExitCode $output $null
    if ($process.ExitCode -ne 0) {
        throw "$Id $Name a echoue."
    }
}

function Invoke-PowershellNoCapture($Id, $Name, [string[]]$Arguments) {
    Write-Host "$Id $Name" -ForegroundColor Cyan
    $process = Start-Process -FilePath "powershell" `
        -ArgumentList $Arguments `
        -WindowStyle Hidden `
        -Wait `
        -PassThru

    $output = @("PowerShell exit code: $($process.ExitCode)")
    $output | ForEach-Object { Write-Host $_ }
    $status = if ($process.ExitCode -eq 0) { "pass" } else { "fail" }
    Add-Step $Id $Name $status $process.ExitCode $output $null
    if ($process.ExitCode -ne 0) {
        throw "$Id $Name a echoue."
    }
}

function Get-ServerPort($Server) {
    $parts = $Server -split ':'
    if ($parts.Count -gt 1 -and $parts[-1] -match '^\d+$') {
        return [int]$parts[-1]
    }
    return 25565
}

function Test-TcpPort($HostName, $Port) {
    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $async = $client.BeginConnect($HostName, $Port, $null, $null)
        $connected = $async.AsyncWaitHandle.WaitOne(2000, $false)
        if ($connected) {
            $client.EndConnect($async)
        }
        $client.Close()
        return $connected
    }
    catch {
        return $false
    }
}

function Get-ServerProcess($ServerDir) {
    $pidPath = Join-Path $ServerDir "server.pid"
    if (-not (Test-Path $pidPath)) {
        return $null
    }
    $pidValue = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
    if (-not $pidValue) {
        return $null
    }
    Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
}

function Get-DirectClientProcess($ProfileName) {
    $pidPath = Join-Path (Join-Path $env:APPDATA "ModrinthApp\profiles\$ProfileName") "direct-client.pid"
    if (-not (Test-Path $pidPath)) {
        return $null
    }
    $pidValue = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
    if (-not $pidValue) {
        return $null
    }
    Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
}

function Invoke-StartServerDirect($Id, $Name, $ServerDir, $JavaPath, $MemoryMb, $TimeoutSeconds) {
    Write-Host "$Id $Name" -ForegroundColor Cyan

    $logsDir = Join-Path $ServerDir "logs"
    $pidPath = Join-Path $ServerDir "server.pid"
    if (-not (Test-Path $logsDir)) {
        New-Item -ItemType Directory -Path $logsDir | Out-Null
    }
    if (-not (Test-Path -LiteralPath $JavaPath -PathType Leaf)) {
        $javaCommand = Get-Command $JavaPath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $javaCommand) { throw "Java introuvable: $JavaPath" }
        $JavaPath = $javaCommand.Source
    }

    $serverJar = Get-ChildItem -Path $ServerDir -File -Filter "fabric-server-*.jar" |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if (-not $serverJar) {
        throw "Aucun fabric-server-*.jar trouve."
    }

    $serverStamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $stdout = Join-Path $logsDir "server-$serverStamp.out.log"
    $stderr = Join-Path $logsDir "server-$serverStamp.err.log"
    $args = @("-Xms1024M", "-Xmx${MemoryMb}M", "-jar", $serverJar.Name, "nogui")

    Write-Host "Demarrage serveur: $($serverJar.Name)"
    $process = Start-Process -FilePath $JavaPath `
        -ArgumentList $args `
        -WorkingDirectory $ServerDir `
        -RedirectStandardOutput $stdout `
        -RedirectStandardError $stderr `
        -WindowStyle Hidden `
        -PassThru

    Set-Content -LiteralPath $pidPath -Value $process.Id

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $ready = $false
    $failed = $false
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 2
        $running = Get-Process -Id $process.Id -ErrorAction SilentlyContinue
        $logText = ""
        if (Test-Path $stdout) {
            $logText += Get-Content -LiteralPath $stdout -Raw -ErrorAction SilentlyContinue
        }
        if (Test-Path $stderr) {
            $logText += "`n" + (Get-Content -LiteralPath $stderr -Raw -ErrorAction SilentlyContinue)
        }
        if ($logText -match 'Done \([0-9\.,]+s\)! For help, type "help"') {
            $ready = $true
            break
        }
        if ($logText -match '(?i)(Failed to start the minecraft server|A crash report has been saved|Could not execute entrypoint|Mod resolution failed|Caused by: net\.fabricmc\.loader\.impl\.FormattedException)') {
            $failed = $true
            break
        }
        if (-not $running) {
            $failed = $true
            break
        }
    }

    $output = @(
        "Demarrage serveur: $($serverJar.Name)",
        "PID: $($process.Id)",
        "STDOUT: $stdout",
        "STDERR: $stderr"
    )
    if ($ready) {
        $port = Get-ServerPort $Server
        $tcpReady = $false
        $tcpDeadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $tcpDeadline) {
            if (Test-TcpPort "127.0.0.1" $port) {
                $tcpReady = $true
                break
            }
            if (-not (Get-Process -Id $process.Id -ErrorAction SilentlyContinue)) {
                $failed = $true
                break
            }
            Start-Sleep -Seconds 1
        }

        if (-not $tcpReady) {
            $output += "Serveur Done detecte, mais port TCP 127.0.0.1:$port non joignable."
            $output | ForEach-Object { Write-Host $_ }
            Add-Step $Id $Name "fail" 3 $output $stdout
            throw "$Id $Name a echoue."
        }

        $output += "Serveur pret: Done detecte et TCP 127.0.0.1:$port joignable."
        $output | ForEach-Object { Write-Host $_ }
        Add-Step $Id $Name "pass" 0 $output $stdout
        return
    }

    $exitCode = if ($failed) { 1 } else { 2 }
    $output += "Le serveur n'a pas atteint l'etat pret."
    $output | ForEach-Object { Write-Host $_ }
    Add-Step $Id $Name "fail" $exitCode $output $stdout
    throw "$Id $Name a echoue."
}

function Stop-DirectClient($ProfileName) {
    $pidPath = Join-Path (Join-Path $env:APPDATA "ModrinthApp\profiles\$ProfileName") "direct-client.pid"
    if (Test-Path $pidPath) {
        $pidValue = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
        if ($pidValue) {
            Stop-Process -Id ([int]$pidValue) -Force -ErrorAction SilentlyContinue
            Get-CimInstance Win32_Process -Filter "Name = 'javaw.exe'" -ErrorAction SilentlyContinue |
                Where-Object { $_.CommandLine -match ("local\\crash_assistant\\" + [regex]::Escape([string]$pidValue) + "_") } |
                ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        }
        Remove-Item -LiteralPath $pidPath -Force -ErrorAction SilentlyContinue
    }
}

function Get-LatestServerLog($ServerDir) {
    Get-ChildItem (Join-Path $ServerDir "logs") -File -Filter "server-*.out.log" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

function Get-LatestClientLog($ProfileName) {
    $logsDir = Join-Path (Join-Path $env:APPDATA "ModrinthApp\profiles\$ProfileName") "logs"
    Get-ChildItem $logsDir -File -Filter "direct-client-*.out.log" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

function Get-JoinEvidence($ServerLog, $PlayerName) {
    if (-not $ServerLog -or -not (Test-Path $ServerLog.FullName)) {
        return $null
    }

    $lines = @(Get-Content -LiteralPath $ServerLog.FullName)
    $login = $null
    $join = $null
    $voice = $null
    $disconnect = $null
    $latest = $null

    foreach ($line in $lines) {
        $timeMatch = [regex]::Match($line, '^\[(\d{2}):(\d{2}):(\d{2})\]')
        $timeValue = $null
        if ($timeMatch.Success) {
            $timeValue = [TimeSpan]::new([int]$timeMatch.Groups[1].Value, [int]$timeMatch.Groups[2].Value, [int]$timeMatch.Groups[3].Value)
            $latest = $timeValue
        }

        if ($line -match ([regex]::Escape($PlayerName) + '.*logged in with entity id')) {
            $login = $timeValue
        }
        elseif ($line -match ([regex]::Escape($PlayerName) + ' joined the game')) {
            $join = $timeValue
        }
        elseif ($line -match ('Player ' + [regex]::Escape($PlayerName) + ' .*successfully connected to voice chat')) {
            $voice = $timeValue
        }
        elseif ($line -match ([regex]::Escape($PlayerName) + ' (lost connection|left the game)')) {
            $disconnect = $timeValue
        }
    }

    $durationSeconds = $null
    if ($join -and $disconnect -and $disconnect -ge $join) {
        $durationSeconds = [int]($disconnect - $join).TotalSeconds
    }
    elseif ($join -and $latest -and $latest -ge $join) {
        $durationSeconds = [int]($latest - $join).TotalSeconds
    }

    [pscustomobject]@{
        login = if ($login) { $login.ToString("hh\:mm\:ss") } else { $null }
        join = if ($join) { $join.ToString("hh\:mm\:ss") } else { $null }
        voice = if ($voice) { $voice.ToString("hh\:mm\:ss") } else { $null }
        disconnect = if ($disconnect) { $disconnect.ToString("hh\:mm\:ss") } else { $null }
        observed_duration_seconds = $durationSeconds
    }
}

function Wait-ClientJoin($ServerDir, $ProfileName, $PlayerName, $TimeoutSeconds) {
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $serverLog = Get-LatestServerLog $ServerDir
    $port = Get-ServerPort $Server

    while ((Get-Date) -lt $deadline) {
        $serverProcess = Get-ServerProcess $ServerDir
        $clientProcess = Get-DirectClientProcess $ProfileName
        $portOpen = Test-TcpPort "127.0.0.1" $port

        if (-not $serverProcess) {
            throw "Serveur disparu pendant attente client. Port 127.0.0.1:$port ouvert: $portOpen."
        }
        if (-not $portOpen) {
            throw "Port serveur 127.0.0.1:$port non joignable pendant attente client."
        }
        if (-not $clientProcess) {
            throw "Client direct disparu pendant attente de join."
        }

        $serverLog = Get-LatestServerLog $ServerDir
        $evidence = Get-JoinEvidence $serverLog $PlayerName
        if ($evidence -and $evidence.join) {
            return $evidence
        }

        Start-Sleep -Seconds 3
    }

    throw "Aucun join detecte pour $PlayerName avant timeout ${TimeoutSeconds}s. Serveur vivant: $([bool](Get-ServerProcess $ServerDir)); client vivant: $([bool](Get-DirectClientProcess $ProfileName)); port 127.0.0.1:$port ouvert: $(Test-TcpPort '127.0.0.1' $port)."
}

function Watch-StableConnection($ServerDir, $ProfileName, $PlayerName, $Seconds) {
    if ($Seconds -le 0) {
        return $true
    }

    $deadline = (Get-Date).AddSeconds($Seconds)
    $port = Get-ServerPort $Server

    while ((Get-Date) -lt $deadline) {
        $serverProcess = Get-ServerProcess $ServerDir
        $clientProcess = Get-DirectClientProcess $ProfileName
        $portOpen = Test-TcpPort "127.0.0.1" $port

        if (-not $serverProcess) {
            throw "Serveur disparu pendant observation stable."
        }
        if (-not $portOpen) {
            throw "Port serveur 127.0.0.1:$port ferme pendant observation stable."
        }
        if (-not $clientProcess) {
            throw "Client direct disparu pendant observation stable."
        }

        $serverLog = Get-LatestServerLog $ServerDir
        $evidence = Get-JoinEvidence $serverLog $PlayerName
        if ($evidence -and $evidence.disconnect) {
            throw "Deconnexion detectee apres join pour $PlayerName a $($evidence.disconnect)."
        }

        Start-Sleep -Seconds 3
    }

    return $true
}

$overall = "fail"
$serverLog = $null
$clientLog = $null
$serverAnalysisJson = $null
$clientAnalysisJson = $null
$joinEvidence = $null
$errorMessage = $null
$stableObservationPassed = $false

try {
    if ($KeepRunning) {
        Add-Step "C0" "Arret client direct precedent ignore" "pass" 0 @("KeepRunning actif: aucun cleanup client explicite.") $null
        Write-Host "C0 Arret client direct precedent ignore" -ForegroundColor Cyan
    }
    else {
        Invoke-Captured "C0" "Arret client direct precedent" {
            Stop-DirectClient $ProfileName
            Write-Host "Client direct precedent arrete si present."
        }
    }

    Invoke-Captured "C1" "Synchronisation profil client" {
        $syncArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $ScriptsDir "sync-client-profile.ps1"), "-PackDir", $PackDir, "-ProfileName", $ProfileName)
        if ($RequireBenchmarkMarker) {
            $syncArgs += "-RequireBenchmarkMarker"
        }
        if ($MarkBenchmarkProfile) {
            $syncArgs += "-MarkBenchmarkProfile"
        }
        & powershell @syncArgs
    }

    Invoke-Captured "A1" "Compatibilite Packwiz" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "compat-check.ps1") -PackDir $PackDir
    }

    if ($UseExistingServer) {
        Add-Step "S0" "Serveur existant conserve" "pass" 0 @("UseExistingServer actif.") $null
        Write-Host "S0 Serveur existant conserve" -ForegroundColor Cyan
    }
    else {
        if ($KeepRunning) {
            Add-Step "S0" "Arret serveur precedent ignore" "pass" 0 @("KeepRunning actif: aucun cleanup serveur explicite.") $null
            Write-Host "S0 Arret serveur precedent ignore" -ForegroundColor Cyan
        }
        else {
            Invoke-Captured "S0" "Arret serveur precedent" {
                & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "stop-compat-server.ps1") -ServerDir $ServerDir
            }
        }

        Invoke-Captured "S1" "Preparation runtime serveur" {
            $args = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $ScriptsDir "setup-compat-runtime.ps1"), "-PackDir", $PackDir, "-ServerDir", $ServerDir, "-ServerPort", (Get-ServerPort $Server))
            if (-not $NoResetWorld) {
                $args += "-ResetWorld"
            }
            if ($BackupWorldBeforeReset) {
                $args += "-BackupWorldBeforeReset"
            }
            if ($EnableBenchmarkRcon) {
                $args += @("-EnableBenchmarkRcon", "-BenchmarkRconPassword", $BenchmarkRconPassword)
            }
            & powershell @args
        }

        Invoke-StartServerDirect "S2" "Demarrage serveur" $ServerDir $JavaPath $ServerMemoryMb $ServerTimeoutSeconds
    }

    Invoke-Captured "S3" "Etat serveur pret" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "check-runtime-status.ps1") -ServerDir $ServerDir -ServerPort (Get-ServerPort $Server)
    }

    Invoke-Captured "C2" "Lancement client direct" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "launch-client-direct.ps1") `
            -ProfileName $ProfileName `
            -Server $Server `
            -MemoryMb $ClientMemoryMb `
            -Width 854 `
            -Height 480 `
            -UseJavaConsole
    }

    Invoke-Captured "C3" "Attente connexion client" {
        $script:joinEvidence = Wait-ClientJoin $ServerDir $ProfileName $PlayerName $ClientWaitSeconds
        Write-Host "Join detecte pour $PlayerName a $($script:joinEvidence.join)."
    }

    if ($StableConnectionSeconds -gt 0) {
        Invoke-Captured "C4" "Observation connexion durable" {
            Watch-StableConnection $ServerDir $ProfileName $PlayerName $StableConnectionSeconds | Out-Null
            Write-Host "Connexion stable observee ${StableConnectionSeconds}s depuis le join."
        }
        $stableObservationPassed = $true
    }

    $serverLog = Get-LatestServerLog $ServerDir
    $clientLog = Get-LatestClientLog $ProfileName
    if (-not $serverLog) {
        throw "Aucun log serveur trouve."
    }
    if (-not $clientLog) {
        throw "Aucun log client direct trouve."
    }

    $serverAnalysisJson = Join-Path $ReportsDir "server-log-$Stamp-smoke.json"
    Invoke-Captured "S4" "Analyse log serveur stricte" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "analyze-minecraft-log.ps1") -LogPath $serverLog.FullName -LogName "server-smoke-$Stamp" -OutJson $serverAnalysisJson -FailOnWarnings
    }
    $Steps[$Steps.Count - 1].artifact = $serverAnalysisJson

    $clientAnalysisJson = Join-Path $ReportsDir "client-log-$Stamp-smoke.json"
    Invoke-Captured "C5" "Analyse log client stricte" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "analyze-minecraft-log.ps1") -LogPath $clientLog.FullName -LogName "client-smoke-$Stamp" -OutJson $clientAnalysisJson -FailOnWarnings
    }
    $Steps[$Steps.Count - 1].artifact = $clientAnalysisJson

    $joinEvidence = Get-JoinEvidence $serverLog $PlayerName
    if (-not $joinEvidence -or -not $joinEvidence.join) {
        throw "Aucune entree join serveur trouvee pour $PlayerName."
    }
    if (-not $joinEvidence.voice) {
        throw "Aucune validation voice chat trouvee pour $PlayerName."
    }
    if ($joinEvidence) {
        $joinEvidence | Add-Member -NotePropertyName stable_observation_seconds -NotePropertyValue $(if ($stableObservationPassed) { $StableConnectionSeconds } else { 0 }) -Force
        $joinEvidence | Add-Member -NotePropertyName stable_connection_verified -NotePropertyValue $stableObservationPassed -Force
    }

    if (($joinEvidence.observed_duration_seconds -lt $StableConnectionSeconds) -and (-not $stableObservationPassed)) {
        throw "Connexion observee trop courte: $($joinEvidence.observed_duration_seconds)s < $StableConnectionSeconds s."
    }

    $overall = "pass"
}
catch {
    $errorMessage = $_.Exception.Message
    $serverLog = Get-LatestServerLog $ServerDir
    $clientLog = Get-LatestClientLog $ProfileName
    $port = Get-ServerPort $Server
    $serverAlive = [bool](Get-ServerProcess $ServerDir)
    $clientAlive = [bool](Get-DirectClientProcess $ProfileName)
    $portOpen = Test-TcpPort "127.0.0.1" $port
    $failureState = @(
        $errorMessage,
        "Serveur vivant: $serverAlive",
        "Client vivant: $clientAlive",
        "Port 127.0.0.1:$port ouvert: $portOpen",
        "Log serveur: $(if ($serverLog) { $serverLog.FullName } else { 'absent' })",
        "Log client: $(if ($clientLog) { $clientLog.FullName } else { 'absent' })"
    )
    Write-Host "Erreur smoke test: $errorMessage" -ForegroundColor Red
    Add-Step "E0" "Erreur smoke test" "fail" 1 $failureState $null
}
finally {
    if (-not $KeepRunning) {
        Stop-DirectClient $ProfileName
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "stop-compat-server.ps1") -ServerDir $ServerDir | Out-Null
    }
}

$safeSteps = @($Steps | ForEach-Object {
    [ordered]@{
        id = [string]$_.id
        name = [string]$_.name
        status = [string]$_.status
        exit_code = [int]$_.exit_code
        output = @($_.output)
        artifact = if ($_.artifact) { [string]$_.artifact } else { $null }
    }
})

$summary = [ordered]@{
    generated = (Get-Date).ToString("s")
    overall = $overall
    pack_dir = $PackDir
    server_dir = $ServerDir
    profile_name = $ProfileName
    player_name = $PlayerName
    server_log = if ($serverLog) { [string]$serverLog.FullName } else { $null }
    client_log = if ($clientLog) { [string]$clientLog.FullName } else { $null }
    server_analysis = $serverAnalysisJson
    client_analysis = $clientAnalysisJson
    join_evidence = $joinEvidence
    stable_observation_passed = $stableObservationPassed
    error = $errorMessage
    steps = $safeSteps
}

$summary | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $ReportJson

$md = New-Object System.Collections.Generic.List[string]
$md.Add("# Create Me a Home - smoke serveur/client $Stamp") | Out-Null
$md.Add("") | Out-Null
$md.Add("- Verdict: ``$overall``") | Out-Null
$md.Add("- Profil client: ``$ProfileName``") | Out-Null
$md.Add("- Joueur attendu: ``$PlayerName``") | Out-Null
$md.Add("- Log serveur: ``$(if ($serverLog) { $serverLog.FullName } else { 'absent' })``") | Out-Null
$md.Add("- Log client: ``$(if ($clientLog) { $clientLog.FullName } else { 'absent' })``") | Out-Null
$md.Add("- Analyse serveur: ``$serverAnalysisJson``") | Out-Null
$md.Add("- Analyse client: ``$clientAnalysisJson``") | Out-Null
if ($errorMessage) {
    $md.Add("- Erreur: ``$errorMessage``") | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Connexion") | Out-Null
$md.Add("") | Out-Null
if ($joinEvidence) {
    $md.Add("- Login: ``$($joinEvidence.login)``") | Out-Null
    $md.Add("- Join: ``$($joinEvidence.join)``") | Out-Null
    $md.Add("- Voice chat valide: ``$($joinEvidence.voice)``") | Out-Null
    $md.Add("- Duree observee: ``$($joinEvidence.observed_duration_seconds)s``") | Out-Null
    $md.Add("- Observation stable par timer: ``$($joinEvidence.stable_observation_seconds)s``") | Out-Null
    $md.Add("- Connexion stable verifiee: ``$($joinEvidence.stable_connection_verified)``") | Out-Null
}
else {
    $md.Add("- Aucune preuve de connexion extraite.") | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Etapes") | Out-Null
$md.Add("") | Out-Null
foreach ($step in $Steps) {
    $md.Add("- ``$($step.id)`` $($step.name): ``$($step.status)`` (exit ``$($step.exit_code)``)") | Out-Null
}

Set-Content -LiteralPath $ReportMd -Value $md

Write-Host "Rapport Markdown: $ReportMd" -ForegroundColor Green
Write-Host "Rapport JSON: $ReportJson" -ForegroundColor Green
Write-Host "Verdict: $overall" -ForegroundColor $(if ($overall -eq "pass") { "Green" } else { "Red" })

if ($overall -ne "pass") {
    exit 1
}

exit 0
