#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Ping', 'Pause', 'Resume')]
    [string] $Action,
    [Parameter(Mandatory)]
    [string] $Id,
    [ValidateRange(0, 60)]
    [int] $DelaySeconds = 0,
    [ValidateRange(1, 65535)]
    [int] $Port = 8080
)

$api = "http://localhost:$Port"
$refinery = (Invoke-RestMethod "$api/getRefinery" -ErrorAction Stop) |
    Where-Object ID -eq $Id | Select-Object -First 1
if (-not $refinery) { throw "Refinaria '$Id' nao encontrada." }

if ($Action -eq 'Ping') {
    $endpoint = 'createPing'
    $body = @{ x = $refinery.location.x; y = $refinery.location.y; z = $refinery.location.z }
} else {
    $endpoint = 'setEnabled'
    $body = @{ ID = $Id; status = ($Action -eq 'Resume') }
}

$token = Read-Host 'Token do FRM' -AsSecureString
$credential = [System.Net.NetworkCredential]::new('', $token)
$request = @{
    Uri         = "$api/$endpoint"
    Method      = 'Post'
    Headers     = @{ 'X-FRM-Authorization' = $credential.Password }
    ContentType = 'application/json'
    Body        = ($body | ConvertTo-Json -Compress)
    ErrorAction = 'Stop'
}

if ($DelaySeconds -gt 0) {
    Write-Host "Volte ao jogo. Envio em $DelaySeconds segundos."
    Start-Sleep -Seconds $DelaySeconds
}

$response = Invoke-RestMethod @request
if ($Action -eq 'Ping') {
    # A successful ping can have an empty response. Confirm the marker in the game.
    [pscustomobject]@{ ID = $Id; Action = $Action; Location = $refinery.location; ApiResponse = $response }
    return
}

$updated = (Invoke-RestMethod "$api/getRefinery" -ErrorAction Stop) |
    Where-Object ID -eq $Id | Select-Object -First 1

if (-not $updated -or $null -eq $updated.IsPaused -or $updated.IsPaused -ne ($Action -eq 'Pause')) {
    throw "A leitura de retorno nao confirmou a acao '$Action' na refinaria '$Id'."
}

[pscustomobject]@{
    ID            = $Id
    Action        = $Action
    StandbyBefore = $refinery.IsPaused
    StandbyAfter  = $updated.IsPaused
    IsProducing   = $updated.IsProducing
}
