$arrVMNAme = @()
$arrVMNAme += "AZL01"
$arrVMNAme += "AZL02"
#$arrVMNAme += "AZL003"
$CPUCores = 8
$VMSwitchName = "NestedNAT"
$VHDXBasePath = "c:\AZL"
$ExtraVHDXBasePath = "c:\AZL\ExtraDisks"
$OSInstallIsoPath = "C:\AZL\AzureLocal24H2.26100.32230.LCM.12.2610.0.3098.x64.en-us.iso"

$arrDisk = @()
$arrDisk += "e:"
$arrDisk += "f:"
$n=0

#create the VMs
foreach($VMName in $arrVMNAme) {
    $VHDXPath = $VHDXBasePath.Replace("c:", $arrDisk[$n])
    $ExtraVHDXPath = $ExtraVHDXBasePath.Replace("c:", $arrDisk[$n])
    
    # Optional - Clean Up existing VM
    Remove-VM -Name $VMName -Force
    
    # delete the source files of the VM on the hyper-v host
    if(test-path($VHDXPath + "\" + $VMName) -PathType Container) {remove-item -path ($VHDXPath + "\" + $VMName) -Recurse -Force }
    
    #remove extradisks if exist
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D1.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D1.vhdx")}
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D2.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D2.vhdx")}
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D3.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D3.vhdx")}
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D4.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D4.vhdx")}
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D5.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D5.vhdx")}
    if(test-path($ExtraVHDXPath + "\" + $VMName + "_D6.vhdx")) {remove-item -Path ($ExtraVHDXPath + "\" + $VMName + "_D6.vhdx")}

    # Create the VM
    if(test-path($VHDXPath + "\" + $VMName + "\" + $VMName + ".vhdx") -PathType Leaf) {remove-item -path ($VHDXPath + "\" + $VMName + ".vhdx") -Force }
    # Crete OS disk for the new VM
    New-VHD -Path ($VHDXPath + "\" + $VMName + "\" + $VMName + ".vhdx") -SizeBytes 512GB
    # create the VM in HYper-V
    New-VM -Name $VMNAme -MemoryStartupBytes 40GB -VHDPath ($VHDXPath + "\" + $VMName + "\" + $VMName + ".vhdx") -Generation 2 -Path $VHDXPath
    # Disable dynamic memory
    Set-VMMemory -VMName $VMNAme -DynamicMemoryEnabled $false
    # Disable VM checkpoints
    Set-VM -VMName $VMNAme -CheckpointType Disabled
    # Remove the default network adapter
    Get-VMNetworkAdapter -VMName $VMNAme | Remove-VMNetworkAdapter
    # Add new network adapters
    Add-VmNetworkAdapter -VmName $VMNAme -Name "NIC1"
    Add-VmNetworkAdapter -VmName $VMNAme -Name "NIC2"
    Add-VmNetworkAdapter -VmName $VMNAme -Name "NIC3"
    Add-VmNetworkAdapter -VmName $VMNAme -Name "NIC4"
    # Attach all network adapters to the virtual switch
    Get-VmNetworkAdapter -VmName $VMNAme | Connect-VmNetworkAdapter -SwitchName $VMSwitchName
    # Enable MAC spoofing 
    Get-VmNetworkAdapter -VmName $VMNAme | Set-VmNetworkAdapter -MacAddressSpoofing On
    # Enable trunk port
    Get-VmNetworkAdapter -VmName $VMNAme | Set-VMNetworkAdapterVlan -Trunk -NativeVlanId 0 -AllowedVlanIdList 0-1000
    # Create a new key protector and assign it 
    Set-VMKeyProtector -VMName $VMName -NewLocalKeyProtector -ErrorAction Stop
    Enable-VMTPM -VMName $VMName -ErrorAction Stop
    # assign CPU cores 
    Set-VmProcessor -VMName $VMNAme -Count $CPUCores
    # Create extra drives
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D1.vhdx") -SizeBytes 1024GB
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D2.vhdx") -SizeBytes 1024GB
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D3.vhdx") -SizeBytes 1024GB
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D4.vhdx") -SizeBytes 1024GB
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D5.vhdx") -SizeBytes 1024GB
    new-VHD -Path ($ExtraVHDXPath + "\" + $VMName + "_D6.vhdx") -SizeBytes 1024GB
    # Attach drives to the newly created VHDXs for the VM
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D1.vhdx")
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D2.vhdx")
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D3.vhdx")
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D4.vhdx")
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D5.vhdx")
    Add-VMHardDiskDrive -VMName $VMNAme -Path ($ExtraVHDXPath + "\" + $VMName + "_D6.vhdx")
    # Disable time synchronization
    Get-VMIntegrationService -VMName $VMNAme | Where-Object {$_.name -like "Time*"} | Disable-VMIntegrationService #ENU
    Get-VMIntegrationService -VMName $VMNAme | Where-Object {$_.name -like "Zeit*"} | Disable-VMIntegrationService #DE
    # Enable nested virtualization
    Set-VMProcessor -VMName $VMNAme -ExposeVirtualizationExtensions $true
    # Create a DVD drive with the 
    Add-VMDvdDrive -VMName $VMNAme -Path $OSInstallIsoPath 
    # move to top of the boot order
    $bootOrder = Get-VMFirmware -VMName $VMName
    foreach ($bootdev in $bootorder.BootOrder) {
        if ($bootdev.Device.Path -eq $OSInstallIsoPath) {
            Set-VMFirmware  -VMName $VMName -FirstBootDevice $bootdev
        }
    }
    $n++
}