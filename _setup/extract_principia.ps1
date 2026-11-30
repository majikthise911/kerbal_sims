$ErrorActionPreference = 'Stop'
$zip = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\principia_lehmer.zip'
$ksp = 'C:\Games\KSP_RO'
$gameData = Join-Path $ksp 'GameData'

if (-not (Test-Path $gameData)) { throw "GameData missing: $gameData" }

# Existing Principia folder (shouldn't be there, but safeguard)
$principiaDst = Join-Path $gameData 'Principia'
if (Test-Path $principiaDst) {
    Write-Output ('WARN_EXISTING: ' + $principiaDst + ' already exists; removing before extract')
    Remove-Item -Recurse -Force $principiaDst
}

Write-Output ('EXTRACT_START: ' + (Get-Date -Format o))
Write-Output ('ZIP: ' + $zip)
Write-Output ('INTO: ' + $gameData)

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $gameData)

Write-Output ('EXTRACT_END: ' + (Get-Date -Format o))

if (-not (Test-Path $principiaDst)) { throw "Extraction did not produce Principia folder!" }

# Verify key files
$expected = @(
    'GameData\Principia\ksp_plugin_adapter.dll',
    'GameData\Principia\Windows\x64\principia.dll',
    'GameData\Principia\Windows\x64_AVX_FMA\principia.dll',
    'GameData\Principia\real_solar_system\gravity_model.cfg',
    'GameData\Principia\localization\en-us.cfg'
)
foreach ($e in $expected) {
    $p = Join-Path $ksp $e
    if (Test-Path $p) { Write-Output ('OK: ' + $e) } else { Write-Output ('MISSING: ' + $e) }
}

$sz = (Get-ChildItem -Recurse -Force $principiaDst | Measure-Object -Sum Length).Sum
Write-Output ('PRINCIPIA_FOLDER_SIZE_MB: ' + [math]::Round($sz / 1MB, 2))
