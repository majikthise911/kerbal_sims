$root = 'C:\Games\KSP_RO'
$needed = @(
    'ckan.exe',
    'KSP_x64.exe',
    'KSP_x64_Data',
    'MonoBleedingEdge',
    'GameData',
    'Parts',
    'Resources',
    'Ships',
    'Launcher.exe',
    'UnityPlayer.dll',
    'buildID64.txt'
)
foreach ($n in $needed) {
    $p = Join-Path $root $n
    if (Test-Path $p) { Write-Output ('OK: ' + $n) }
    else { Write-Output ('MISSING: ' + $n) }
}
