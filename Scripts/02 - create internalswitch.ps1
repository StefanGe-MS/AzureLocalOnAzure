$ErrorActionPreference = 'Stop'

New-VMSwitch -Name 'NestedNAT' -SwitchType Internal

New-NetIPAddress `
    -InterfaceAlias 'vEthernet (NestedNAT)' `
    -IPAddress '192.168.100.1' `
    -PrefixLength 24

New-NetNat `
    -Name 'NestedNAT' `
    -InternalIPInterfaceAddressPrefix '192.168.100.0/24'

Get-VMSwitch -Name 'NestedNAT'
Get-NetIPAddress -InterfaceAlias 'vEthernet (NestedNAT)' -AddressFamily IPv4
Get-NetNat -Name 'NestedNAT'