$ErrorActionPreference = 'Stop'
$ksp = 'C:\Games\KSP_RO'
$src = Join-Path $ksp 'GameData\GameData\Principia'
$dst = Join-Path $ksp 'GameData\Principia'

if (-not (Test-Path $src)) { throw "Source not found: $src" }
if (Test-Path $dst) { throw "Dest already exists: $dst" }

Write-Output ('MOVE: ' + $src + ' -> ' + $dst)
Move-Item -Path $src -Destination $dst

# Remove now-empty wrapper
$wrapper = Join-Path $ksp 'GameData\GameData'
if (Test-Path $wrapper) {
    $remaining = Get-ChildItem -Force $wrapper
    if ($remaining.Count -eq 0) {
        Remove-Item $wrapper
        Write-Output ('REMOVED_EMPTY_WRAPPER: ' + $wrapper)
    } else {
        Write-Output ('WRAPPER_NOT_EMPTY — left in place. Contents:')
        $remaining | ForEach-Object { Write-Output ('  ' + $_.FullName) }
    }
}

# Verify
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

$sz = (Get-ChildItem -Recurse -Force $dst | Measure-Object -Sum Length).Sum
Write-Output ('PRINCIPIA_FOLDER_SIZE_MB: ' + [math]::Round($sz / 1MB, 2))
