$ErrorActionPreference = 'Stop'
$ksp = 'C:\Program Files (x86)\Steam\steamapps\common\Kerbal Space Program'
$f = Join-Path $ksp '.write_test'
try {
    Set-Content -Path $f -Value 'x'
    Remove-Item $f
    Write-Output 'WRITABLE'
} catch {
    Write-Output ('NOT_WRITABLE: ' + $_.Exception.Message)
}
