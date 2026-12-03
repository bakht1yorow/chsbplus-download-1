$ErrorActionPreference = "Stop"

$manifestUrl = "https://github.com/bakht1yorow/chsbplus-download-1/releases/download/Latest/latest.json"

Write-Host "Checking latest version of CHSBPlus..."
$resp = Invoke-WebRequest -Uri $manifestUrl -UseBasicParsing
if ($resp.Content -is [byte[]]) {
    $rawJson = [System.Text.Encoding]::UTF8.GetString($resp.Content)
} else {
    $rawJson = [string]$resp.Content
}
$rawJson = $rawJson.TrimStart([char]0xFEFF)
$manifest = $rawJson | ConvertFrom-Json

$tempFile = Join-Path $env:TEMP "CHSBPlus-normal_v$($manifest.version).exe"

Write-Host "Downloading version $($manifest.version)..."
Invoke-WebRequest -Uri $manifest.url -OutFile $tempFile -UseBasicParsing

Write-Host "Verifying file integrity..."
$actualHash = (Get-FileHash -Path $tempFile -Algorithm SHA256).Hash
if ($actualHash -ne $manifest.sha256.ToUpper()) {
    Remove-Item -Path $tempFile -Force -ErrorAction SilentlyContinue
    throw "Checksum mismatch. The downloaded file was deleted for safety."
}

Write-Host "Launching CHSBPlus-normal.exe..."
Start-Process -FilePath $tempFile
