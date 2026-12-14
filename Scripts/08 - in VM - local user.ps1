$pw = ConvertTo-SecureString 'pHIR2312K-R,9Fgj' -AsPlainText -Force
New-LocalUser -Name AZL-ADMIN -Password $pw -FullName 'Azure Local Administrator' -Description 'Lokaler Benutzer'
Add-LocalGroupMember -Group Administrators -Member AZL-ADMIN