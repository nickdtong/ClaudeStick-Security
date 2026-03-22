# Download OWASP ZAP and Wireshark Portable
$ErrorActionPreference = 'Continue'
$ToolsPath = "C:\Users\User\Google Drive\AI_Stuff\claude-portable\ClaudeStick-SecurityEdition-NVMe\tools"
$TempPath = Join-Path $env:TEMP "claudestick-setup3"
New-Item -ItemType Directory -Force -Path $TempPath | Out-Null

# Download OWASP ZAP Cross-Platform ZIP
Write-Host "=== Downloading OWASP ZAP 2.17.0 ===" -ForegroundColor Cyan
$zapPath = Join-Path $ToolsPath "zap"
New-Item -ItemType Directory -Force -Path $zapPath | Out-Null
$zapZip = Join-Path $TempPath "zap.zip"
try {
    Invoke-WebRequest -Uri "https://github.com/zaproxy/zaproxy/releases/download/v2.17.0/ZAP_2.17.0_Crossplatform.zip" -OutFile $zapZip -UseBasicParsing
    Expand-Archive -Path $zapZip -DestinationPath $zapPath -Force
    Write-Host "[+] OWASP ZAP installed!" -ForegroundColor Green
} catch {
    Write-Host "[-] OWASP ZAP failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Download Wireshark Portable
Write-Host "=== Downloading Wireshark Portable 4.4.3 ===" -ForegroundColor Cyan
$wiresharkPath = Join-Path $ToolsPath "wireshark"
New-Item -ItemType Directory -Force -Path $wiresharkPath | Out-Null
$wiresharkExe = Join-Path $TempPath "WiresharkPortable.paf.exe"
try {
    # Get latest from PortableApps
    Invoke-WebRequest -Uri "https://download3.portableapps.com/portableapps/WiresharkPortable/WiresharkPortable64_4.4.3.paf.exe" -OutFile $wiresharkExe -UseBasicParsing
    Write-Host "[+] Wireshark Portable downloaded!" -ForegroundColor Green
    Write-Host "[!] Note: Run $wiresharkExe to install to tools/wireshark folder" -ForegroundColor Yellow
    # Copy the installer to the wireshark folder for manual installation
    Copy-Item $wiresharkExe -Destination $wiresharkPath
} catch {
    Write-Host "[-] Wireshark failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Cleanup temp (but keep wireshark installer)
Remove-Item -Path $zapZip -Force -ErrorAction SilentlyContinue
Write-Host ""
Write-Host "=== Download Complete ===" -ForegroundColor Green
