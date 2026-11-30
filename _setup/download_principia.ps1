$ErrorActionPreference = 'Stop'
$fileId = '1k37xpDS9bd2r6Hb5chPH13cDDstFRtHT'
$out = 'C:\Users\jclay\Desktop\main\code\kerbal_sims\_setup\principia_lehmer.zip'

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Try the modern Drive download endpoint first
$url1 = 'https://drive.usercontent.google.com/download?id=' + $fileId + '&export=download&confirm=t'
Write-Output ('ATTEMPT_1: ' + $url1)

try {
    Invoke-WebRequest -Uri $url1 -OutFile $out -UseBasicParsing -MaximumRedirection 10
    $sz = (Get-Item $out).Length
    Write-Output ('DOWNLOADED: ' + $sz + ' bytes')
    # If the result is HTML it's probably a confirmation page, not the actual zip
    $head = [System.IO.File]::ReadAllBytes($out)[0..3]
    $magic = [BitConverter]::ToString($head)
    Write-Output ('MAGIC_BYTES: ' + $magic)
    # ZIP magic is 50-4B-03-04 (PK\x03\x04)
    if ($magic -eq '50-4B-03-04') {
        Write-Output 'IS_ZIP: yes'
    } else {
        Write-Output 'IS_ZIP: no — likely got a Drive confirmation page'
        # Show first 500 chars to confirm
        $text = (Get-Content $out -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)
        if ($text) { Write-Output ($text.Substring(0, [Math]::Min(500, $text.Length))) }
    }
} catch {
    Write-Output ('FAILED: ' + $_.Exception.Message)
}
