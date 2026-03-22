# Download failed tools with corrected URLs
$ErrorActionPreference = 'Continue'
$ToolsPath = "C:\Users\User\Google Drive\AI_Stuff\claude-portable\ClaudeStick-SecurityEdition-NVMe\tools"
$TempPath = Join-Path $env:TEMP "claudestick-setup2"
New-Item -ItemType Directory -Force -Path $TempPath | Out-Null

# Download and extract Nmap
Write-Host "=== Downloading Nmap 7.92 ===" -ForegroundColor Cyan
$nmapPath = Join-Path $ToolsPath "nmap"
New-Item -ItemType Directory -Force -Path $nmapPath | Out-Null
$nmapZip = Join-Path $TempPath "nmap.zip"
try {
    Invoke-WebRequest -Uri "https://nmap.org/dist/nmap-7.92-win32.zip" -OutFile $nmapZip -UseBasicParsing
    Expand-Archive -Path $nmapZip -DestinationPath $nmapPath -Force
    Write-Host "[+] Nmap installed!" -ForegroundColor Green
} catch {
    Write-Host "[-] Nmap failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Download and extract Nuclei
Write-Host "=== Downloading Nuclei 3.6.2 ===" -ForegroundColor Cyan
$nucleiPath = Join-Path $ToolsPath "nuclei"
New-Item -ItemType Directory -Force -Path $nucleiPath | Out-Null
$nucleiZip = Join-Path $TempPath "nuclei.zip"
try {
    Invoke-WebRequest -Uri "https://github.com/projectdiscovery/nuclei/releases/download/v3.6.2/nuclei_3.6.2_windows_amd64.zip" -OutFile $nucleiZip -UseBasicParsing
    Expand-Archive -Path $nucleiZip -DestinationPath $nucleiPath -Force
    Write-Host "[+] Nuclei installed!" -ForegroundColor Green
} catch {
    Write-Host "[-] Nuclei failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Download and extract Gitleaks
Write-Host "=== Downloading Gitleaks 8.30.0 ===" -ForegroundColor Cyan
$gitleaksPath = Join-Path $ToolsPath "gitleaks"
New-Item -ItemType Directory -Force -Path $gitleaksPath | Out-Null
$gitleaksZip = Join-Path $TempPath "gitleaks.zip"
try {
    Invoke-WebRequest -Uri "https://github.com/gitleaks/gitleaks/releases/download/v8.30.0/gitleaks_8.30.0_windows_x64.zip" -OutFile $gitleaksZip -UseBasicParsing
    Expand-Archive -Path $gitleaksZip -DestinationPath $gitleaksPath -Force
    Write-Host "[+] Gitleaks installed!" -ForegroundColor Green
} catch {
    Write-Host "[-] Gitleaks failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Download Velociraptor
Write-Host "=== Downloading Velociraptor 0.75.3 ===" -ForegroundColor Cyan
$velociraptorPath = Join-Path $ToolsPath "velociraptor"
New-Item -ItemType Directory -Force -Path $velociraptorPath | Out-Null
$velociraptorExe = Join-Path $velociraptorPath "velociraptor.exe"
try {
    Invoke-WebRequest -Uri "https://github.com/Velocidex/velociraptor/releases/download/v0.75/velociraptor-v0.75.3-windows-amd64.exe" -OutFile $velociraptorExe -UseBasicParsing
    Write-Host "[+] Velociraptor installed!" -ForegroundColor Green
} catch {
    Write-Host "[-] Velociraptor failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Cleanup
Remove-Item -Path $TempPath -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ""
Write-Host "=== Download Complete ===" -ForegroundColor Green
