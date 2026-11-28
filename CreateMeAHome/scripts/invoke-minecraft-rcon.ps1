# invoke-minecraft-rcon.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -RconCommand "spark tps"
#
# Envoie une commande RCON au serveur Minecraft local de benchmark.

param(
    [string]$HostName = "127.0.0.1",
    [int]$Port = 25575,
    [Parameter(Mandatory = $true)]
    [string]$Password,
    [Alias("Command")]
    [Parameter(Mandatory = $true)]
    [string]$RconCommand,
    [int]$TimeoutMs = 5000
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

function Write-RconPacket([System.IO.BinaryWriter]$Writer, [int]$RequestId, [int]$Type, [string]$Body) {
    $bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($Body)
    $length = 4 + 4 + $bodyBytes.Length + 2
    $packet = New-Object byte[] (4 + $length)
    [Array]::Copy([BitConverter]::GetBytes([int]$length), 0, $packet, 0, 4)
    [Array]::Copy([BitConverter]::GetBytes([int]$RequestId), 0, $packet, 4, 4)
    [Array]::Copy([BitConverter]::GetBytes([int]$Type), 0, $packet, 8, 4)
    if ($bodyBytes.Length -gt 0) {
        [Array]::Copy($bodyBytes, 0, $packet, 12, $bodyBytes.Length)
    }
    $packet[$packet.Length - 2] = 0
    $packet[$packet.Length - 1] = 0
    $Writer.BaseStream.Write($packet, 0, $packet.Length)
    $Writer.Flush()
}

function Read-RconPacket([System.IO.BinaryReader]$Reader) {
    $length = $Reader.ReadInt32()
    if ($length -lt 10 -or $length -gt 1048576) {
        throw "Paquet RCON invalide: length=$length"
    }
    $requestId = $Reader.ReadInt32()
    $type = $Reader.ReadInt32()
    $bodyLength = $length - 10
    $bodyBytes = if ($bodyLength -gt 0) { $Reader.ReadBytes($bodyLength) } else { New-Object byte[] 0 }
    [void]$Reader.ReadByte()
    [void]$Reader.ReadByte()
    return [pscustomobject]@{
        request_id = $requestId
        type = $type
        body = [System.Text.Encoding]::UTF8.GetString($bodyBytes)
    }
}

function Read-RconPacketsForRequest([System.IO.BinaryReader]$Reader, [int]$RequestId, [int]$ReadTimeoutMs) {
    $stream = $Reader.BaseStream
    $oldTimeout = $stream.ReadTimeout
    $stream.ReadTimeout = $ReadTimeoutMs
    $responses = New-Object System.Collections.Generic.List[string]
    try {
        while ($true) {
            try {
                $packet = Read-RconPacket $Reader
            }
            catch [System.IO.IOException] {
                break
            }
            catch [System.Net.Sockets.SocketException] {
                break
            }

            if ($packet.request_id -eq $RequestId -and $packet.body) {
                $responses.Add($packet.body) | Out-Null
            }
        }
    }
    finally {
        $stream.ReadTimeout = $oldTimeout
    }
    return ($responses -join "")
}

$client = [System.Net.Sockets.TcpClient]::new()
try {
    $connect = $client.BeginConnect($HostName, $Port, $null, $null)
    if (-not $connect.AsyncWaitHandle.WaitOne($TimeoutMs)) {
        throw "Timeout connexion RCON $HostName`:$Port."
    }
    $client.EndConnect($connect)
    $client.ReceiveTimeout = $TimeoutMs
    $client.SendTimeout = $TimeoutMs

    $stream = $client.GetStream()
    $writer = [System.IO.BinaryWriter]::new($stream)
    $reader = [System.IO.BinaryReader]::new($stream)
    try {
        Write-RconPacket $writer 1 3 $Password
        $auth = $null
        for ($i = 0; $i -lt 3; $i++) {
            $packet = Read-RconPacket $reader
            if ($packet.request_id -eq -1 -or $packet.request_id -eq 1) {
                $auth = $packet
                break
            }
        }
        if (-not $auth) {
            throw "Authentification RCON sans paquet de reponse attendu."
        }
        if ($auth.request_id -eq -1) {
            throw "Authentification RCON refusee."
        }

        [void](Read-RconPacketsForRequest $reader 0 200)

        Write-RconPacket $writer 2 2 $RconCommand
        Read-RconPacketsForRequest $reader 2 ([Math]::Min($TimeoutMs, 1500))
    }
    finally {
        $reader.Dispose()
        $writer.Dispose()
    }
}
finally {
    $client.Close()
}
