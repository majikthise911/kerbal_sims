$src = 'C:\Program Files (x86)\Steam\steamapps\common\Kerbal Space Program'
$size = (Get-ChildItem -Recurse -Force $src -ErrorAction SilentlyContinue | Measure-Object -Sum Length).Sum
Write-Output ('SOURCE_SIZE_BYTES: ' + $size)
Write-Output ('SOURCE_SIZE_GB: ' + [math]::Round($size/1GB, 2))
Write-Output ('TOP_LEVEL_ITEMS: ' + (Get-ChildItem -Force $src).Count)
