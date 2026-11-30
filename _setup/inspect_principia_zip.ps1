$zip = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\principia_lehmer.zip'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
try {
    Write-Output ('TOTAL_ENTRIES: ' + $archive.Entries.Count)
    Write-Output '--- Top-level entries ---'
    $top = $archive.Entries | ForEach-Object {
        $parts = $_.FullName -split '/'
        $parts[0]
    } | Sort-Object -Unique
    $top | ForEach-Object { Write-Output $_ }
    Write-Output ''
    Write-Output '--- Entries matching 1.12.5 or windows ---'
    $archive.Entries | Where-Object { $_.FullName -match '1\.12' -or $_.FullName -match '(?i)win' } | Select-Object -First 30 | ForEach-Object { Write-Output ($_.FullName) }
} finally {
    $archive.Dispose()
}
