$ErrorActionPreference = 'Stop'
$src = 'C:\Program Files (x86)\Steam\steamapps\common\Kerbal Space Program'
$dst = 'C:\Games\KSP_RO'

if (-not (Test-Path $src)) { throw "Source missing: $src" }
if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst | Out-Null }

Write-Output ('COPY_START: ' + (Get-Date -Format o))
Write-Output ('FROM: ' + $src)
Write-Output ('TO:   ' + $dst)

# /E    copy subdirs including empty
# /COPY:DAT  copy Data + Attributes + Timestamps (skip ACLs, which won't transfer cleanly from Program Files)
# /R:2 /W:5  retry twice, wait 5s
# /MT:8      8 threads
# /NFL /NDL  no per-file/per-dir logging (keep output short)
# /NP        no progress %
& robocopy $src $dst /E /COPY:DAT /R:2 /W:5 /MT:8 /NFL /NDL /NP
$rc = $LASTEXITCODE

Write-Output ('ROBOCOPY_EXIT: ' + $rc)
# Robocopy exit codes: 0-7 are success variants, 8+ are errors
if ($rc -ge 8) {
    Write-Output 'COPY_FAILED'
    exit 1
}
Write-Output 'COPY_OK'

$dstSize = (Get-ChildItem -Recurse -Force $dst -ErrorAction SilentlyContinue | Measure-Object -Sum Length).Sum
Write-Output ('DEST_SIZE_GB: ' + [math]::Round($dstSize/1GB, 2))
Write-Output ('DEST_TOP_LEVEL_ITEMS: ' + (Get-ChildItem -Force $dst).Count)
Write-Output ('COPY_END: ' + (Get-Date -Format o))
