<#
.SYNOPSIS
  Runs every read-only script against one server and reports pass or fail. Needs sqlcmd.
.EXAMPLE
  ./Test-Scripts.ps1 -ServerInstance localhost -Database SalesDb
#>
param(
    [Parameter(Mandatory)] [string] $ServerInstance,
    [string] $Database = 'master',
    [switch] $IncludeAzure
)

$root = Split-Path $PSScriptRoot -Parent
$scripts = Get-ChildItem $root -Recurse -Filter *.sql | Sort-Object FullName
if (-not $IncludeAzure) {
    $scripts = $scripts | Where-Object { $_.Directory.Name -ne 'azure-sql' }
}

$results = foreach ($s in $scripts) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    # -E Windows sign-in, -C trust the certificate, -b fail on error, -I quoted identifiers on, -t timeout in seconds
    $output = & sqlcmd -S $ServerInstance -d $Database -E -C -b -I -t 120 -i $s.FullName 2>&1
    $ok = $LASTEXITCODE -eq 0
    [pscustomobject]@{
        Script  = "$($s.Directory.Name)/$($s.Name)"
        Result  = if ($ok) { 'PASS' } else { 'FAIL' }
        Seconds = [math]::Round($sw.Elapsed.TotalSeconds, 1)
        Error   = if ($ok) { '' } else { ($output | Select-Object -First 3) -join ' ' }
    }
}

$results | Format-Table -AutoSize -Wrap
$failed = @($results | Where-Object Result -eq 'FAIL').Count
Write-Host "$($results.Count - $failed) passed, $failed failed"
exit $failed
