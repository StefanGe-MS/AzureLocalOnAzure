#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
Rebuilds only the AZLHOST lab DNS configuration, with or without existing zones.
Requires the earlier NestedNAT network step: 192.168.100.1/24 on the host.
Existing records in the two lab zones are backed up, then replaced.
Does not modify the Azure NIC, Hyper-V switches, NAT, or other DNS zones.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param()

$ErrorActionPreference = 'Stop'
$zoneFiles = [ordered]@{
    'azlocal.test' = 'azlocal.test.dns'
    '100.168.192.in-addr.arpa' = '100.168.192.in-addr.arpa.dns'
}
$namespaces = @('azlocal.test', '.azlocal.test', '.100.168.192.in-addr.arpa')
$labAddress = '192.168.100.1'
$serverName = 'azlhost.azlocal.test.'
$dnsDirectory = Join-Path $env:SystemRoot 'System32\dns'
$dnsCommand = Join-Path $env:SystemRoot 'System32\dnscmd.exe'

function Wait-LabDnsReady {
    $deadline = (Get-Date).AddSeconds(60)
    while ($true) {
        try {
            $null = Get-DnsServerZone -ErrorAction Stop
            return
        }
        catch [Microsoft.Management.Infrastructure.CimException] {
            if ($_.FullyQualifiedErrorId -notmatch '^WIN32 (21|1722),' -or (Get-Date) -ge $deadline) {
                throw
            }
            Write-Warning "DNS management is starting: $($_.Exception.Message). Retrying."
            Start-Sleep -Seconds 1
        }
    }
}

if ($env:COMPUTERNAME -ine 'AZLHOST') {
    throw 'This script is intended only for AZLHOST.'
}
$labIp = @(Get-NetIPAddress -InterfaceAlias 'vEthernet (NestedNAT)' -AddressFamily IPv4 -PolicyStore ActiveStore -ErrorAction Stop |
    Where-Object { $_.IPAddress -eq $labAddress -and $_.PrefixLength -eq 24 -and $_.AddressState -eq 'Preferred' })
if ($labIp.Count -ne 1) {
    throw 'Complete the NestedNAT network step first: 192.168.100.1/24 must be Preferred.'
}
$azureIp = @(Get-NetIPAddress -AddressFamily IPv4 -PolicyStore ActiveStore -ErrorAction Stop |
    Where-Object { $_.IPAddress -eq '10.0.0.4' -and $_.AddressState -eq 'Preferred' })
if ($azureIp.Count -ne 1) {
    throw 'Expected Azure NIC address 10.0.0.4 was not found in Preferred state.'
}
$azureDnsBefore = @(Get-DnsClientServerAddress -InterfaceIndex $azureIp[0].InterfaceIndex -AddressFamily IPv4 -ErrorAction Stop |
    Select-Object -ExpandProperty ServerAddresses)

if (-not $PSCmdlet.ShouldProcess(
    'AZLHOST: azlocal.test, 100.168.192.in-addr.arpa and their host DNS policy',
    'Back up and replace lab zones/records; configure DNS listener, forwarder, firewall and NRPT; restart DNS service')) {
    return
}

Import-Module ServerManager -ErrorAction Stop
if (-not (Get-WindowsFeature -Name DNS -ErrorAction Stop).Installed) {
    Write-Host 'Installing the DNS Server role and management tools.'
    $install = Install-WindowsFeature -Name DNS -IncludeManagementTools -ErrorAction Stop
    if (-not $install.Success) {
        throw 'DNS Server role installation failed. No zone cleanup was performed.'
    }
    if ("$($install.RestartNeeded)" -eq 'Yes') {
        throw 'DNS installation requires a reboot. Reboot AZLHOST, then rerun this script.'
    }
}
Import-Module DnsServer -ErrorAction Stop
Set-Service -Name DNS -StartupType Automatic -ErrorAction Stop
Start-Service -Name DNS -ErrorAction Stop
Wait-LabDnsReady
if (-not (Test-Path -LiteralPath $dnsCommand -PathType Leaf)) {
    throw 'dnscmd.exe is missing. Install the DNS management tools before continuing.'
}

$existingZones = @(Get-DnsServerZone -ErrorAction Stop |
    Where-Object { $_.ZoneName -in $zoneFiles.Keys })
foreach ($zone in $existingZones) {
    if ($zone.IsDsIntegrated -or "$($zone.ZoneType)" -ne 'Primary' -or
        $zone.ZoneFile -ine $zoneFiles[$zone.ZoneName]) {
        throw "Unexpected type or zone file for $($zone.ZoneName). Refusing to remove it."
    }
}
$labNrptRules = @(Get-DnsClientNrptRule -ErrorAction Stop | Where-Object {
    $_.DisplayName -eq 'Azure Local lab DNS' -or
    @($_.Namespace | Where-Object { $_ -in $namespaces }).Count -gt 0
})
foreach ($rule in $labNrptRules) {
    if (@($rule.Namespace | Where-Object { $_ -notin $namespaces }).Count -gt 0) {
        throw "NRPT rule $($rule.Name) also covers unrelated namespaces. Review it before cleanup."
    }
}
$dnsRules = @(Get-NetFirewallRule -PolicyStore PersistentStore `
    -Name 'DNSSrv-DNS-TCP-In', 'DNSSrv-DNS-UDP-In' -ErrorAction Stop)
if ($dnsRules.Count -ne 2) {
    throw 'The expected Windows DNS TCP/UDP firewall rules were not found.'
}

$backupRoot = Join-Path $env:ProgramData 'AzureLocalLab\DNS-Backups'
$null = New-Item -ItemType Directory -Path $backupRoot -Force -ErrorAction Stop
$backupDirectory = Join-Path $backupRoot (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
$null = New-Item -ItemType Directory -Path $backupDirectory -ErrorAction Stop
Write-Host "Backing up the current lab DNS configuration to $backupDirectory"
Export-Clixml -InputObject $existingZones -LiteralPath (Join-Path $backupDirectory 'zones.clixml') -ErrorAction Stop
Export-Clixml -InputObject $labNrptRules -LiteralPath (Join-Path $backupDirectory 'nrpt.clixml') -ErrorAction Stop
Get-DnsServerForwarder -ErrorAction Stop |
    Export-Clixml -LiteralPath (Join-Path $backupDirectory 'forwarder.clixml') -ErrorAction Stop
$dnsRules | Export-Clixml -LiteralPath (Join-Path $backupDirectory 'firewall-rules.clixml') -ErrorAction Stop
$dnsRules | Get-NetFirewallAddressFilter -ErrorAction Stop |
    Export-Clixml -LiteralPath (Join-Path $backupDirectory 'firewall-addresses.clixml') -ErrorAction Stop

foreach ($zone in $existingZones) {
    & $dnsCommand localhost /ZoneWriteBack $zone.ZoneName
    if ($LASTEXITCODE -ne 0) {
        throw "Saving zone $($zone.ZoneName) failed: $LASTEXITCODE. No zone cleanup was performed."
    }
    if (-not (Test-Path -LiteralPath (Join-Path $dnsDirectory $zone.ZoneFile) -PathType Leaf)) {
        throw "The saved file for $($zone.ZoneName) was not found. No zone cleanup was performed."
    }
}
foreach ($file in $zoneFiles.Values) {
    $path = Join-Path $dnsDirectory $file
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Copy-Item -LiteralPath $path -Destination (Join-Path $backupDirectory $file) -ErrorAction Stop
    }
}

Write-Host 'Removing only the existing lab zones, their files and matching NRPT rules.'
foreach ($rule in $labNrptRules) {
    Remove-DnsClientNrptRule -Name $rule.Name -Force -ErrorAction Stop
}
foreach ($zone in $existingZones) {
    Remove-DnsServerZone -Name $zone.ZoneName -Force -Confirm:$false -ErrorAction Stop
}
foreach ($file in $zoneFiles.Values) {
    $path = Join-Path $dnsDirectory $file
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Remove-Item -LiteralPath $path -Force -ErrorAction Stop
    }
}

Write-Host 'Creating clean file-backed forward and reverse zones.'
Add-DnsServerPrimaryZone -Name 'azlocal.test' -ZoneFile $zoneFiles['azlocal.test'] -DynamicUpdate None -ErrorAction Stop
Add-DnsServerPrimaryZone -NetworkId '192.168.100.0/24' -ZoneFile $zoneFiles['100.168.192.in-addr.arpa'] -DynamicUpdate None -ErrorAction Stop
Add-DnsServerResourceRecordA -Name 'azlhost' -ZoneName 'azlocal.test' -IPv4Address $labAddress -CreatePtr -ErrorAction Stop

foreach ($zoneName in $zoneFiles.Keys) {
    $oldSoa = Get-DnsServerResourceRecord -ZoneName $zoneName -Name '@' -RRType SOA -ErrorAction Stop
    $newSoa = $oldSoa.Clone()
    $newSoa.RecordData.PrimaryServer = $serverName
    $newSoa.RecordData.ResponsiblePerson = 'hostmaster.azlocal.test.'
    Set-DnsServerResourceRecord -ZoneName $zoneName -OldInputObject $oldSoa -NewInputObject $newSoa -ErrorAction Stop

    $oldNs = Get-DnsServerResourceRecord -ZoneName $zoneName -Name '@' -RRType NS -ErrorAction Stop
    $newNs = $oldNs.Clone()
    $newNs.RecordData.NameServer = $serverName
    Set-DnsServerResourceRecord -ZoneName $zoneName -OldInputObject $oldNs -NewInputObject $newNs -ErrorAction Stop
}

Set-DnsServerForwarder -IPAddress '168.63.129.16' -UseRootHint $false -ErrorAction Stop

# Configure only the assigned lab address, never loopback in the explicit listener list.
& $dnsCommand localhost /ResetListenAddresses $labAddress
if ($LASTEXITCODE -ne 0) {
    throw "Resetting DNS listen addresses failed: $LASTEXITCODE."
}
$dnsRules | Set-NetFirewallRule -Enabled True -Profile Any -Direction Inbound -Action Allow `
    -LocalAddress '192.168.100.1', '127.0.0.1' `
    -RemoteAddress '192.168.100.0/24', '127.0.0.1' -ErrorAction Stop

Restart-Service -Name DNS -ErrorAction Stop
Wait-LabDnsReady

# Only lab namespaces use local DNS; Azure NIC DNS configuration stays untouched.
Add-DnsClientNrptRule -Namespace $namespaces -NameServers $labAddress `
    -DisplayName 'Azure Local lab DNS' -ErrorAction Stop
Clear-DnsClientCache -ErrorAction Stop

Write-Host 'Checking listener, UDP/TCP, reverse lookup, public DNS and host DNS routing.'
$dnsProcessId = (Get-CimInstance -ClassName Win32_Service -Filter "Name='DNS'" -ErrorAction Stop).ProcessId
$tcpListeners = @(Get-NetTCPConnection -State Listen -ErrorAction Stop |
    Where-Object { $_.LocalPort -eq 53 -and $_.OwningProcess -eq $dnsProcessId })
$udpListeners = @(Get-NetUDPEndpoint -ErrorAction Stop |
    Where-Object { $_.LocalPort -eq 53 -and $_.OwningProcess -eq $dnsProcessId })
if ($labAddress -notin $tcpListeners.LocalAddress -or $labAddress -notin $udpListeners.LocalAddress) {
    throw 'The DNS Server process is not listening on 192.168.100.1 for both TCP and UDP.'
}
$unexpectedListeners = @(@($tcpListeners) + @($udpListeners) |
    Where-Object { $_.LocalAddress -notin @($labAddress, '127.0.0.1', '::1') })
if ($unexpectedListeners.Count -gt 0) {
    throw "DNS still listens on unexpected addresses: $($unexpectedListeners.LocalAddress -join ', ')."
}

foreach ($tcpOnly in @($false, $true)) {
    $answer = @(Resolve-DnsName -Name 'azlhost.azlocal.test' -Type A -Server $labAddress -DnsOnly -NoHostsFile -TcpOnly:$tcpOnly -ErrorAction Stop)
    if (@($answer | Where-Object { $_.Type -eq 'A' -and $_.IPAddress -eq $labAddress }).Count -eq 0) {
        throw "Incorrect host A record response (TCP-only=$tcpOnly)."
    }
}
$ptr = @(Resolve-DnsName -Name $labAddress -Type PTR -Server $labAddress -DnsOnly -NoHostsFile -ErrorAction Stop)
if (@($ptr | Where-Object { $_.Type -eq 'PTR' -and $_.NameHost.TrimEnd('.') -ieq 'azlhost.azlocal.test' }).Count -eq 0) {
    throw 'The lab host PTR record does not resolve to azlhost.azlocal.test.'
}
$publicAnswer = @(Resolve-DnsName -Name 'www.microsoft.com' -Type A -Server $labAddress -DnsOnly -NoHostsFile -ErrorAction Stop |
    Where-Object Type -eq 'A')
if ($publicAnswer.Count -eq 0) {
    throw 'External DNS resolution through the lab server did not return an A record.'
}
$hostAnswer = @(Resolve-DnsName -Name 'azlhost.azlocal.test' -Type A -DnsOnly -NoHostsFile -ErrorAction Stop)
if (@($hostAnswer | Where-Object { $_.Type -eq 'A' -and $_.IPAddress -eq $labAddress }).Count -eq 0) {
    throw 'Host name resolution through the lab NRPT rule returned an unexpected address.'
}
$azureDnsAfter = @(Get-DnsClientServerAddress -InterfaceIndex $azureIp[0].InterfaceIndex -AddressFamily IPv4 -ErrorAction Stop |
    Select-Object -ExpandProperty ServerAddresses)
if (($azureDnsBefore -join ',') -cne ($azureDnsAfter -join ',')) {
    throw 'The Azure NIC DNS configuration unexpectedly changed. Review it before continuing.'
}

Write-Host 'Lab DNS configuration completed successfully.'
[pscustomobject]@{
    Host = $env:COMPUTERNAME
    ForwardZone = 'azlocal.test'
    ReverseZone = '100.168.192.in-addr.arpa'
    HostRecord = 'azlhost.azlocal.test -> 192.168.100.1'
    Forwarder = '168.63.129.16'
    AzureNicDnsUnchanged = $true
    BackupDirectory = $backupDirectory
    Checks = 'Listener, UDP, TCP, PTR, external DNS and host NRPT passed'
} | Format-List
