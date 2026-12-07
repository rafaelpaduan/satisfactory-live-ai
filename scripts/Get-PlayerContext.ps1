#Requires -Version 5.1
[CmdletBinding()]
param(
    [string] $PlayerName,
    [ValidateRange(1, 65535)]
    [int] $Port = 8080
)

$api = "http://localhost:$Port"
$session = Invoke-RestMethod "$api/getSessionInfo" -ErrorAction Stop
$players = Invoke-RestMethod "$api/getPlayer" -ErrorAction Stop

if ($PlayerName) {
    $players = $players | Where-Object Name -eq $PlayerName
}
if (-not $players) { throw 'Nenhum jogador encontrado com esse filtro.' }

$players | ForEach-Object {
    [pscustomobject]@{
        Session = $session.SessionName
        Player  = $_.Name
        X       = $_.location.x
        Y       = $_.location.y
        Z       = $_.location.z
        Heading = $_.location.rotation
        Pitch   = $_.location.pitch
    }
}
