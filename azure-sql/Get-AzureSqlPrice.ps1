<#
.SYNOPSIS
  Reads current Azure SQL Database compute prices per vCore-hour (Gen5, pay as you go, USD).
.EXAMPLE
  ./Get-AzureSqlPrice.ps1 -Region eastus, uksouth, centralindia
.NOTES
  General Purpose and Business Critical prices exclude the SQL licence charge.
  Calculator: https://sqlcloudlab.blogspot.com/p/azure-sql-database-pricing-calculator.html
  License: MIT
#>
param(
    [string[]] $Region = @('eastus')
)

$products = [ordered]@{
    'General Purpose'   = 'SQL Database Single/Elastic Pool General Purpose - Compute Gen5'
    'Business Critical' = 'SQL Database Single/Elastic Pool Business Critical - Compute Gen5'
    'Hyperscale'        = 'SQL Database SingleDB/Elastic Pool Hyperscale - Compute Gen5'
}

foreach ($r in $Region) {
    foreach ($tier in $products.Keys) {
        $filter = "serviceName eq 'SQL Database' and armRegionName eq '$r' and productName eq '$($products[$tier])' and skuName eq '1 vCore' and meterName eq 'vCore' and priceType eq 'Consumption'"
        $uri = 'https://prices.azure.com/api/retail/prices?$filter=' + [uri]::EscapeDataString($filter)
        $item = (Invoke-RestMethod -Uri $uri).Items | Select-Object -First 1
        [pscustomobject]@{
            Region       = $r
            Tier         = $tier
            PerVCoreHour = $item.retailPrice
        }
        Start-Sleep -Milliseconds 700   # the API limits bursts
    }
}
