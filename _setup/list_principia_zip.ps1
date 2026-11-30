$zip = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\principia_lehmer.zip'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
try {
    $archive.Entries | Sort-Object FullName | ForEach-Object {
        $sz = if ($_.Length -gt 0) { ' (' + [math]::Round($_.Length / 1MB, 2) + ' MB)' } else { '' }
        Write-Output ($_.FullName + $sz)
    }
} finally {
    $archive.Dispose()
}
