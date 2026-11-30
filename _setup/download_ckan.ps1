$ErrorActionPreference = 'Stop'
$ksp = 'C:\Program Files (x86)\Steam\steamapps\common\Kerbal Space Program'
$dest = Join-Path $ksp 'ckan.exe'
$url = 'https://github.com/KSP-CKAN/CKAN/releases/latest/download/ckan.exe'

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Write-Output ('DOWNLOADING: ' + $url)
Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing

if (Test-Path $dest) {
    $sz = (Get-Item $dest).Length
    Write-Output ('DOWNLOADED: ' + $dest + ' (' + $sz + ' bytes)')
    try {
        $ver = (Get-Item $dest).VersionInfo.ProductVersion
        Write-Output ('VERSION: ' + $ver)
    } catch {
        Write-Output 'VERSION: unknown'
    }
} else {
    Write-Output 'DOWNLOAD_FAILED'
}
