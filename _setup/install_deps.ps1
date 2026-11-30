$ckan = 'C:\Games\KSP_RO\ckan.exe'
$log = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\ckan_install_deps.log'

Write-Output ('INSTALL_START: ' + (Get-Date -Format o))
& $ckan install --headless --no-recommends RSSTextures8192 KSPBurst 2>&1 | Tee-Object -FilePath $log
$rc = $LASTEXITCODE
Write-Output ('INSTALL_END: ' + (Get-Date -Format o))
Write-Output ('CKAN_EXIT: ' + $rc)
