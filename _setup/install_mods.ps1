$ErrorActionPreference = 'Continue'
$ckan = 'C:\Games\KSP_RO\ckan.exe'
$log = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\ckan_install.log'

$mods = @(
    'RealSolarSystem',
    'RealismOverhaul',
    'kOS',
    'MechJeb2',
    'FerramAerospaceResearchContinued'
)

Write-Output ('INSTALL_START: ' + (Get-Date -Format o))
Write-Output ('MODS: ' + ($mods -join ', '))
Write-Output ('LOG: ' + $log)
Write-Output '---'

& $ckan install --headless --no-recommends @mods 2>&1 | Tee-Object -FilePath $log
$rc = $LASTEXITCODE

Write-Output '---'
Write-Output ('INSTALL_END: ' + (Get-Date -Format o))
Write-Output ('CKAN_EXIT: ' + $rc)
