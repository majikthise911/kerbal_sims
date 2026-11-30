$ckan = 'C:\Games\KSP_RO\ckan.exe'
$variants = @('RSSTextures2048','RSSTextures4096','RSSTextures8192','RSSTextures16K')
foreach ($v in $variants) {
    Write-Output ('=== ' + $v + ' ===')
    & $ckan show $v 2>&1 | Select-String -Pattern 'Version|Filename|Download size|^\S+\s*:' | Select-Object -First 6
}
