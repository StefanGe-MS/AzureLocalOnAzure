Add-DnsServerResourceRecordA -ZoneName 'azlocal.test' `
    -Name 'AZL01' -IPv4Address '192.168.100.220' `
    -CreatePtr -ErrorAction Stop

Add-DnsServerResourceRecordA -ZoneName 'azlocal.test' `
    -Name 'AZL02' -IPv4Address '192.168.100.224' `
    -CreatePtr -ErrorAction Stop

Add-DnsServerResourceRecordA -ZoneName 'azlocal.test' `
    -Name 'AL01' -IPv4Address '192.168.100.180' `
    -CreatePtr -ErrorAction Stop

    
    New-NetFirewallRule `
    -Name 'AzureLocalLab-Gateway-Ping' `
    -DisplayName 'Azure Local Lab - Ping zum internen Gateway' `
    -Direction Inbound `
    -Action Allow `
    -Protocol ICMPv4 `
    -IcmpType 8 `
    -LocalAddress '192.168.100.1' `
    -RemoteAddress '192.168.100.0/24' `
    -InterfaceAlias 'vEthernet (NestedNAT)' `
    -Profile Any