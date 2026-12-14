#Define the subscription where you want to register your machine as Arc device
#msdn $Subscription = "a12c1d92-01ee-4779-92ee-7b0f2e248918"
$Subscription = "57b86118-52d8-48c0-932b-fd80b8b8e6f4"

#Define the resource group where you want to register your machine as Arc device
$RG = "RG-AZL002"

#Define the region to use to register your server as Arc device
#Do not use spaces or capital letters when defining region
$Region = "eastus"
#$Region = "westeurope"

#Define the tenant you will use to register your machine as Arc device
#msdn $Tenant = "20bd10c8-6643-4551-a7b4-3f88b1d1cdf8"
$Tenant = "1e3fd2be-8e24-4388-8419-d505bb2b07c1"

#Define the proxy address if your Azure Local deployment accesses the internet via proxy
#$ProxyServer = "http://proxyaddress:port"

#exit
#Connect to your Azure account and Subscription
#Connect-AzAccount -SubscriptionId $Subscription -TenantId $Tenant -DeviceCode

#Get the Access Token for the registration
#$ARMtoken = (Get-AzAccessToken -WarningAction SilentlyContinue).Token

#Get the Account ID for the registration
#$id = (Get-AzContext).Account.Id   

#Invoke the registration script. Use a supported region.
#Invoke-AzStackHciArcInitialization -SubscriptionID $Subscription -ResourceGroup $RG -TenantID $Tenant -Region $Region -Cloud "AzureCloud" -ArmAccessToken $ARMtoken -AccountID $id
#Invoke the registration script. Use a supported region.
Invoke-AzStackHciArcInitialization -TenantId $Tenant -SubscriptionID $Subscription -ResourceGroup $RG -Region $Region -Cloud "AzureCloud"