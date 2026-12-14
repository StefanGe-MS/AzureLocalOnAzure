Install-WindowsFeature -Name DNS -IncludeManagementTools

Get-WindowsFeature -Name DNS
Get-Service -Name DNS