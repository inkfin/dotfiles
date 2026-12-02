param([string]$ExpectedSid)

$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
$groups = & (Join-Path ([Environment]::SystemDirectory) 'whoami.exe') /groups /fo csv /nh
if ($LASTEXITCODE -ne 0) { throw 'whoami /groups failed' }
$integrity = @($groups | ConvertFrom-Csv -Header Name,Type,Sid,Attributes |
    Where-Object { $_.Sid -match '^S-1-16-\d+$' })
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -or
    $integrity.Count -ne 1 -or $integrity[0].Sid -ne 'S-1-16-8192' -or
    ($ExpectedSid -and $identity.User.Value -ne $ExpectedSid)) {
    throw "Expected the owner's non-admin Medium token. Identity: $($identity.Name). Integrity: $($integrity.Sid -join ',')."
}
'Windows standard token verified: ' + $identity.Name
