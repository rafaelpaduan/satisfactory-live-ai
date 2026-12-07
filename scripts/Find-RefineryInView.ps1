#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $PlayerName,
    [ValidateRange(1, 10000)]
    [double] $MaxDistanceM = 80,
    [ValidateRange(1, 50)]
    [int] $Top = 3,
    [ValidateRange(0, 60)]
    [int] $DelaySeconds = 10,
    [ValidateRange(1, 65535)]
    [int] $Port = 8080
)

$api = "http://localhost:$Port"
if ($DelaySeconds -gt 0) {
    Write-Host "Mire na refinaria. Captura em $DelaySeconds segundos."
    Start-Sleep -Seconds $DelaySeconds
}

$player = (Invoke-RestMethod "$api/getPlayer" -ErrorAction Stop) |
    Where-Object Name -eq $PlayerName | Select-Object -First 1
if (-not $player) { throw "Jogador '$PlayerName' nao encontrado." }

$position = $player.location
if ($null -eq $position.rotation -or $null -eq $position.pitch) {
    throw 'A API do jogador precisa informar rotation e pitch.'
}

# The FRM heading is north-based. Unreal world yaw is east-based.
$radians = [Math]::PI / 180.0
$yaw = ([double]$position.rotation - 90.0) * $radians
$pitch = [double]$position.pitch * $radians
$viewX = [Math]::Cos($pitch) * [Math]::Cos($yaw)
$viewY = [Math]::Cos($pitch) * [Math]::Sin($yaw)
$viewZ = [Math]::Sin($pitch)

$refineries = Invoke-RestMethod "$api/getRefinery" -ErrorAction Stop
$candidates = foreach ($refinery in $refineries) {
    $dx = [double]$refinery.location.x - [double]$position.x
    $dy = [double]$refinery.location.y - [double]$position.y
    $dz = [double]$refinery.location.z - [double]$position.z
    $distanceCm = [Math]::Sqrt($dx * $dx + $dy * $dy + $dz * $dz)
    $forward = $dx * $viewX + $dy * $viewY + $dz * $viewZ
    if ($distanceCm -lt 1 -or $distanceCm / 100.0 -gt $MaxDistanceM -or $forward -le 0) {
        continue
    }

    # Explicit doubles keep the clamp from selecting an integer overload in Windows PowerShell.
    $cosAngle = [Math]::Min([double]1, [double]($forward / $distanceCm))
    [pscustomobject]@{
        ID         = $refinery.ID
        AngleDeg   = [Math]::Acos($cosAngle) / $radians
        DistanceM  = $distanceCm / 100.0
        IsPaused   = $refinery.IsPaused
    }
}

if (-not $candidates) {
    Write-Warning "Nenhuma refinaria a frente em ate $MaxDistanceM metros."
    return
}

$candidates | Sort-Object AngleDeg, DistanceM | Select-Object -First $Top -Property ID,
    @{ Name = 'AngleDeg'; Expression = { [Math]::Round($_.AngleDeg, 2) } },
    @{ Name = 'DistanceM'; Expression = { [Math]::Round($_.DistanceM, 1) } }, IsPaused
