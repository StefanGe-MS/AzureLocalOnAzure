# This commandline downloads the Azure Local installation scripts to your Disk

git clone https://github.com/StefanGe-MS/AzureLocalOnAzure.git C:\AZL
Set-Location C:\AZL

# After cloning the Git repository, download the Azure Local installation ISO to C:\AZL.
#
# Open the Azure portal and navigate to:
# Azure Local → Get started → Download software
#
# Select version 2610, accept the license terms, and click Download.
# Save the ISO to:
# C:\AZL\AzureLocal24H2.26100.32230.LCM.12.2610.0.3098.x64.en-us.iso
#
# If a newer version is downloaded, update the ISO filename referenced in
# "06 - VMs anlegen.ps1" to match the downloaded file.