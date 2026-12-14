$arrVMNAme = @()
$arrVMNAme += "AZL01"
$arrVMNAme += "AZL02"

$arrIPAddr = @()
$arrIPAddr += "192.168.100.220"
$arrIPAddr += "192.168.100.221"
$arrIPAddr += "192.168.100.222"
$arrIPAddr += "192.168.100.223"
$arrIPAddr += "192.168.100.224"
$arrIPAddr += "192.168.100.225"
$arrIPAddr += "192.168.100.226"
$arrIPAddr += "192.168.100.227"

$GatewayIP = "192.168.100.1"
$DNSIP = "192.168.100.1"

$index = 0

$cred = get-credential

foreach($VMName in $arrVMNAme) {
    "$VMName - Read MACs..."
    ""
    $Node1macNIC1 = Get-VMNetworkAdapter -VMName $VMNAme -Name "NIC1"
    #$Node1macNIC1.MacAddress
    $Node1finalmacNIC1=$Node1macNIC1.MacAddress|ForEach-Object{($_.Insert(2,"-").Insert(5,"-").Insert(8,"-").Insert(11,"-").Insert(14,"-"))-join " "}
    "$VMName - NIC1 MAC: $Node1finalmacNIC1"

    $Node1macNIC2 = Get-VMNetworkAdapter -VMName $VMNAme -Name "NIC2"
    #$Node1macNIC2.MacAddress
    $Node1finalmacNIC2=$Node1macNIC2.MacAddress|ForEach-Object{($_.Insert(2,"-").Insert(5,"-").Insert(8,"-").Insert(11,"-").Insert(14,"-"))-join " "}
    "$VMName - NIC2 MAC: $Node1finalmacNIC2"

    $Node1macNIC3 = Get-VMNetworkAdapter -VMName $VMNAme -Name "NIC3"
    #$Node1macNIC3.MacAddress
    $Node1finalmacNIC3=$Node1macNIC3.MacAddress|ForEach-Object{($_.Insert(2,"-").Insert(5,"-").Insert(8,"-").Insert(11,"-").Insert(14,"-"))-join " "}
    "$VMName - NIC3 MAC: $Node1finalmacNIC3"

    $Node1macNIC4 = Get-VMNetworkAdapter -VMName $VMNAme -Name "NIC4"
    #$Node1macNIC4.MacAddress
    $Node1finalmacNIC4=$Node1macNIC4.MacAddress|ForEach-Object{($_.Insert(2,"-").Insert(5,"-").Insert(8,"-").Insert(11,"-").Insert(14,"-"))-join " "}
    "$VMName - NIC4 MAC: $Node1finalmacNIC4"

    "$VMName - Set MAC on NIC1"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($Node1finalmacNIC1) Get-NetAdapter -Physical | Where-Object {$_.MacAddress -eq $Node1finalmacNIC1} | Rename-NetAdapter -NewName "NIC1"} -ArgumentList $Node1finalmacNIC1
    "$VMName - Set MAC on NIC2"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($Node1finalmacNIC2) Get-NetAdapter -Physical | Where-Object {$_.MacAddress -eq $Node1finalmacNIC2} | Rename-NetAdapter -NewName "NIC2"} -ArgumentList $Node1finalmacNIC2
    "$VMName - Set MAC on NIC3"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($Node1finalmacNIC3) Get-NetAdapter -Physical | Where-Object {$_.MacAddress -eq $Node1finalmacNIC3} | Rename-NetAdapter -NewName "NIC3"} -ArgumentList $Node1finalmacNIC3
    "$VMName - Set MAC on NIC4"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($Node1finalmacNIC4) Get-NetAdapter -Physical | Where-Object {$_.MacAddress -eq $Node1finalmacNIC4} | Rename-NetAdapter -NewName "NIC4"} -ArgumentList $Node1finalmacNIC4

    "$VMName - Disable DHCP on NIC1"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Set-NetIPInterface -InterfaceAlias "NIC1" -Dhcp Disabled}
    "$VMName - Disable DHCP on NIC2"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Set-NetIPInterface -InterfaceAlias "NIC2" -Dhcp Disabled}
    "$VMName - Disable DHCP on NIC3"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Set-NetIPInterface -InterfaceAlias "NIC3" -Dhcp Disabled}
    "$VMName - Disable DHCP on NIC4"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Set-NetIPInterface -InterfaceAlias "NIC4" -Dhcp Disabled}

    "$VMName - Set IP to NIC1"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC1" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 -DefaultGateway $GatewayIP} -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($DNSIP) Set-DnsClientServerAddress -InterfaceAlias "NIC1" -ServerAddresses "$DNSIP"} -ArgumentList ($DNSIP)
    $index++
    "$VMName - Set IP to NIC2"
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC2" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 -DefaultGateway $GatewayIP} -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC2" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 } -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($DNSIP) Set-DnsClientServerAddress -InterfaceAlias "NIC2" -ServerAddresses "$DNSIP"} -ArgumentList ($DNSIP)
    $index++
    "$VMName - Set IP to NIC3"
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC3" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 -DefaultGateway $GatewayIP} -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC3" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 } -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($DNSIP) Set-DnsClientServerAddress -InterfaceAlias "NIC3" -ServerAddresses "$DNSIP"} -ArgumentList ($DNSIP)
    $index++
    "$VMName - Set IP to NIC4"
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC4" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 -DefaultGateway $GatewayIP} -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($arrIPAddr, $index, $GatewayIP) New-NetIPAddress -InterfaceAlias "NIC4" -IPAddress $arrIPAddr[$index] -PrefixLength 24 -AddressFamily IPv4 } -ArgumentList ($arrIPAddr, $index, $GatewayIP)
    #Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {param($DNSIP) Set-DnsClientServerAddress -InterfaceAlias "NIC4" -ServerAddresses "$DNSIP"} -ArgumentList ($DNSIP)
    $index++

    #Teaming aktivieren
    Get-VMNetworkAdapter -VMName $VMNAme | Set-VMNetworkAdapter -MacAddressSpoofing On -AllowTeaming On

    #enable Hyper-V
    "$VMName - Enable Hyper-V"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All }
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {Install-WindowsFeature -Name Hyper-V -IncludeManagementTools}

    #configure timesync
    "$VMName - Configure timesync"
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {w32tm /config /manualpeerlist:"0.at.pool.ntp.org 1.at.pool.ntp.org 2.at.pool.ntp.org 3.at.pool.ntp.org" /syncfromflags:manual /update}
    Invoke-Command -VMName $VMNAme -Credential $cred -ScriptBlock {w32tm /query /status}
}

