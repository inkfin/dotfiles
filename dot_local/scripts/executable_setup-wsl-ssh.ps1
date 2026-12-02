# Run setup from PowerShell 7 as the Windows owner with UAC elevation.
[CmdletBinding(DefaultParameterSetName = 'Setup')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Setup')][string]$Distro,
    [Parameter(Mandatory, ParameterSetName = 'Setup')][string]$PublicKeyFile,
    [Parameter(Mandatory, ParameterSetName = 'Setup')][string[]]$AllowedRemoteAddress,
    [Parameter(ParameterSetName = 'Setup')][string]$ListenAddress = '0.0.0.0',
    [Parameter(Mandatory, ParameterSetName = 'Launch', DontShow)][switch]$Launch
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$owner = [Security.Principal.WindowsIdentity]::GetCurrent()
$stateRoot = Join-Path $env:LOCALAPPDATA 'chezmoi'
$state = Join-Path $stateRoot 'wsl-ssh'
$settingsFile = Join-Path $state 'settings.json'
$keyFile = Join-Path $state 'authorized_keys'
$log = Join-Path $state 'sshd.log'
$taskName = 'Chezmoi WSL SSH'
$ruleName = 'Chezmoi-WSL-SSH-16010'
$wsl = Join-Path $env:SystemRoot 'System32\wsl.exe'
$pwsh = Join-Path $PSHOME 'pwsh.exe'
$tokenGuard = Join-Path $PSScriptRoot 'test-wsl-ssh-token.ps1'
$linuxLauncher = Join-Path $PSScriptRoot 'start-wsl-sshd.sh'
$env:WSL_UTF8 = '1'

function Get-WslValue {
    $result = & $wsl -d $distroName --exec @args
    if ($LASTEXITCODE -ne 0) { throw "WSL command failed ($LASTEXITCODE): $args" }
    return ($result -join "`n").Trim()
}

if ($Launch) {
    try {
        $settings = Get-Content -LiteralPath $settingsFile -Raw | ConvertFrom-Json
        & $pwsh -NoProfile -NonInteractive -File $tokenGuard -ExpectedSid $settings.OwnerSid > $log
        if ($LASTEXITCODE -ne 0) { throw 'The launcher requires a standard Windows token for the desktop owner.' }
        $distroName = $settings.Distro
        $linuxUser = Get-WslValue id -un
        if ($linuxUser -notmatch '^[a-z_][a-z0-9_-]*$' -or $linuxUser -eq 'root') {
            throw 'Set a regular Linux account as the default user in the WSL distro.'
        }
        $launcher = Get-WslValue wslpath -a -u $linuxLauncher
        $keys = Get-WslValue wslpath -a -u $keyFile
        $windowsPwsh = Get-WslValue wslpath -a -u $pwsh
        & $wsl -d $distroName -u root --exec bash $launcher $linuxUser $keys $windowsPwsh $tokenGuard $settings.OwnerSid >> $log 2>&1
        exit $LASTEXITCODE
    } catch {
        $_ | Out-String | Add-Content -LiteralPath $log
        exit 1
    }
}

function Assert-IPv4([string]$Address) {
    $parsed = $null
    if (-not [Net.IPAddress]::TryParse($Address, [ref]$parsed) -or
        $parsed.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or
        $parsed.ToString() -ne $Address) {
        throw "Expected an IPv4 address: $Address"
    }
}

function Set-SetupOwner([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Expected a regular setup path: $Path"
    }
    $acl = Get-Acl -LiteralPath $Path
    if ($acl.GetOwner([Security.Principal.SecurityIdentifier]) -ne $owner.User) {
        $acl.SetOwner($owner.User)
        Set-Acl -LiteralPath $Path -AclObject $acl
    }
}

function Test-LocalSsh {
    $client = [Net.Sockets.TcpClient]::new()
    try {
        if (-not $client.ConnectAsync('127.0.0.1', 16011).Wait(500)) { return $false }
        $client.ReceiveTimeout = 500
        $reader = [IO.StreamReader]::new($client.GetStream())
        return $reader.ReadLine() -like 'SSH-2.0-*'
    } catch {
        return $false
    } finally {
        $client.Dispose()
    }
}

$principal = [Security.Principal.WindowsPrincipal]::new($owner)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run setup in an elevated PowerShell 7 as the Windows owner of the WSL distro.'
}
Assert-IPv4 $ListenAddress
foreach ($entry in $AllowedRemoteAddress) {
    $address, $prefix = $entry -split '/', 2
    Assert-IPv4 $address
    if ($address -eq '0.0.0.0' -or ($null -ne $prefix -and $prefix -notmatch '^(?:[1-9]|[12][0-9]|3[0-2])$')) {
        throw "Provide a source IPv4 or a scoped IPv4 CIDR: $entry"
    }
}
$keys = @(Get-Content -LiteralPath $PublicKeyFile | ForEach-Object Trim | Where-Object { $_ })
if ($keys.Count -eq 0 -or @($keys -notmatch '^(ssh-|ecdsa-|sk-)\S+ [A-Za-z0-9+/]+={0,2}(\s|$)').Count) {
    throw 'Provide a file of OpenSSH public keys, one per line.'
}
foreach ($path in $tokenGuard, $linuxLauncher) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path. Apply the chezmoi scripts first." }
}

$proxyKey = 'HKLM:\SYSTEM\CurrentControlSet\Services\PortProxy\v4tov4\tcp'
$proxyName = "$ListenAddress/16010"
$proxy = Get-ItemProperty -LiteralPath $proxyKey -ErrorAction SilentlyContinue
$old = Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue
$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if (($proxy.PSObject.Properties | Where-Object { $_.Name -like '*/16010' -and
        ($_.Name -ne $proxyName -or $_.Value -ne '127.0.0.1/16011' -or -not $old) }) -or
    ((Get-NetTCPConnection -State Listen -LocalPort 16010 -ErrorAction SilentlyContinue) -and -not $old)) {
    throw 'Windows port 16010 is already configured. Inspect the existing listener or portproxy before setup.'
}

if (-not (Test-Path -LiteralPath $stateRoot)) {
    New-Item -ItemType Directory -Path $stateRoot | Out-Null
    Set-SetupOwner $stateRoot
}
New-Item -ItemType Directory -Path $state -Force | Out-Null
# Limit ownership repairs to this installer's files and keep the input key file untouched.
foreach ($path in $PSCommandPath, $tokenGuard, $linuxLauncher, $state, $settingsFile, $keyFile) {
    if (Test-Path -LiteralPath $path) { Set-SetupOwner $path }
}
if ($task) { Stop-ScheduledTask -TaskName $taskName }
if ($old) { Disable-NetFirewallRule -Name $ruleName }
[IO.File]::WriteAllText($keyFile, ($keys -join "`n") + "`n")
Set-SetupOwner $keyFile
@{ Distro = $Distro; OwnerSid = $owner.User.Value } | ConvertTo-Json | Set-Content -LiteralPath $settingsFile
Set-SetupOwner $settingsFile
Remove-Item -LiteralPath $log -ErrorAction SilentlyContinue

$action = New-ScheduledTaskAction -Execute $pwsh -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -File `"$PSCommandPath`" -Launch"
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $owner.Name
$taskPrincipal = New-ScheduledTaskPrincipal -UserId $owner.Name -LogonType Interactive -RunLevel Limited
$taskSettings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
    -Principal $taskPrincipal -Settings $taskSettings -Force | Out-Null
Start-ScheduledTask -TaskName $taskName

$deadline = (Get-Date).AddMinutes(3)
do {
    Start-Sleep -Seconds 1
    $ready = (Test-Path -LiteralPath $log) -and
        (Select-String -LiteralPath $log -SimpleMatch -Quiet 'Server listening on 127.0.0.1 port 16011.') -and
        (Test-LocalSsh)
} until ($ready -or (Get-Date) -ge $deadline)
if (-not $ready) { throw "WSL SSH did not start. Check that the owner is signed into Windows, WSL is initialized, and localhost forwarding works. Log: $log" }

Start-Service iphlpsvc
$firewallLocalAddress = if ($ListenAddress -eq '0.0.0.0') { 'Any' } else { $ListenAddress }
if (-not $old) {
    New-NetFirewallRule -Name $ruleName -DisplayName 'Chezmoi WSL SSH (16010)' -Protocol TCP `
        -LocalAddress $firewallLocalAddress -LocalPort 16010 -RemoteAddress $AllowedRemoteAddress `
        -Direction Inbound -Action Allow | Out-Null
} else {
    $old | Get-NetFirewallAddressFilter | Set-NetFirewallAddressFilter `
        -LocalAddress $firewallLocalAddress -RemoteAddress $AllowedRemoteAddress
    Enable-NetFirewallRule -Name $ruleName
}
if ($proxy.$proxyName -ne '127.0.0.1/16011') {
    & netsh.exe interface portproxy add v4tov4 listenaddress=$ListenAddress listenport=16010 `
        connectaddress=127.0.0.1 connectport=16011
    if ($LASTEXITCODE -ne 0) { throw 'Could not install the Windows portproxy.' }
}
Get-Content -LiteralPath $log
"WSL SSH is configured on ${ListenAddress}:16010. Verify the host key and Windows token from the SSH client."
