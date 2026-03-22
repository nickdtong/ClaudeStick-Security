# ClaudeStick Security Edition NVMe - Tool Downloader
# Run this script to download and set up all portable security tools
# Requires: PowerShell 5.1+, Internet connection
# Run as Administrator for best results

param(
    [string]$TargetPath = (Split-Path -Parent $PSScriptRoot),
    [switch]$SkipLargeTools,
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"

# Colors for output
function Write-Status { param($msg) Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Success { param($msg) Write-Host "[+] $msg" -ForegroundColor Green }
function Write-Warning { param($msg) Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Error { param($msg) Write-Host "[-] $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "=============================================" -ForegroundColor Magenta
Write-Host "  ClaudeStick Security Edition Tool Setup" -ForegroundColor Magenta
Write-Host "=============================================" -ForegroundColor Magenta
Write-Host ""

$ToolsPath = Join-Path $TargetPath "tools"
$RuntimesPath = Join-Path $TargetPath "runtimes"
$TempPath = Join-Path $env:TEMP "claudestick-setup"

# Create directories
New-Item -ItemType Directory -Force -Path $ToolsPath | Out-Null
New-Item -ItemType Directory -Force -Path $RuntimesPath | Out-Null
New-Item -ItemType Directory -Force -Path $TempPath | Out-Null

# Tool definitions with download URLs
$Tools = @{
    # Core Network Tools
    "nmap" = @{
        Name = "Nmap"
        URL = "https://nmap.org/dist/nmap-7.92-win32.zip"
        Type = "zip"
        Size = "22MB"
        Essential = $true
        Note = "7.92 is latest portable zip version - newer versions require installer"
    }

    # Packet Analysis
    "wireshark" = @{
        Name = "Wireshark Portable"
        URL = "https://2.na.dl.wireshark.org/win64/WiresharkPortable64_4.2.0.paf.exe"
        Type = "portableapps"
        Size = "80MB"
        Essential = $true
        Note = "Download manually from wireshark.org - installer required"
    }

    # Vulnerability Scanning
    "nuclei" = @{
        Name = "Nuclei"
        URL = "https://github.com/projectdiscovery/nuclei/releases/download/v3.6.2/nuclei_3.6.2_windows_amd64.zip"
        Type = "zip"
        Size = "40MB"
        Essential = $true
        PostInstall = "nuclei -update-templates"
    }

    # SQL Injection
    "sqlmap" = @{
        Name = "SQLMap"
        URL = "https://github.com/sqlmapproject/sqlmap/archive/refs/heads/master.zip"
        Type = "zip"
        Size = "20MB"
        Essential = $true
        RequiresPython = $true
    }

    # Forensics
    "osquery" = @{
        Name = "osquery"
        URL = "https://github.com/osquery/osquery/releases/download/5.10.2/osquery-5.10.2.windows_x86_64.zip"
        Type = "zip"
        Size = "30MB"
        Essential = $true
    }

    # Incident Response
    "velociraptor" = @{
        Name = "Velociraptor"
        URL = "https://github.com/Velocidex/velociraptor/releases/download/v0.75/velociraptor-v0.75.3-windows-amd64.exe"
        Type = "exe"
        Size = "50MB"
        Essential = $true
    }

    # Web Fuzzer
    "ffuf" = @{
        Name = "ffuf"
        URL = "https://github.com/ffuf/ffuf/releases/download/v2.1.0/ffuf_2.1.0_windows_amd64.zip"
        Type = "zip"
        Size = "10MB"
        Essential = $true
    }

    # Secrets Scanner
    "gitleaks" = @{
        Name = "Gitleaks"
        URL = "https://github.com/gitleaks/gitleaks/releases/download/v8.30.0/gitleaks_8.30.0_windows_x64.zip"
        Type = "zip"
        Size = "10MB"
        Essential = $true
    }

    # Web App Scanner (Large)
    "zap" = @{
        Name = "OWASP ZAP"
        URL = "https://github.com/zaproxy/zaproxy/releases/download/v2.14.0/ZAP_2.14.0_Core.zip"
        Type = "zip"
        Size = "200MB"
        Essential = $false
        RequiresJava = $true
    }

    # Static Analysis (Large)
    "semgrep" = @{
        Name = "Semgrep"
        Note = "Install via pip: pip install semgrep"
        Type = "pip"
        Size = "150MB"
        Essential = $false
        RequiresPython = $true
    }

    # Password Cracking
    "hashcat" = @{
        Name = "Hashcat"
        URL = "https://hashcat.net/files/hashcat-6.2.6.7z"
        Type = "7z"
        Size = "20MB"
        Essential = $false
    }
}

# Runtimes
$Runtimes = @{
    "python" = @{
        Name = "Python Portable"
        URL = "https://www.python.org/ftp/python/3.11.7/python-3.11.7-embed-amd64.zip"
        Type = "zip"
        Size = "20MB"
        PostInstall = @(
            "Download get-pip.py and install pip",
            "pip install pysigma pysigma-backend-splunk pysigma-backend-elasticsearch requests"
        )
    }

    "java" = @{
        Name = "Java JRE Portable"
        URL = "https://download.oracle.com/java/21/latest/jdk-21_windows-x64_bin.zip"
        Note = "Download OpenJDK from adoptium.net"
        Type = "zip"
        Size = "200MB"
    }
}

# Function to download file
function Download-File {
    param(
        [string]$URL,
        [string]$OutFile
    )

    Write-Status "Downloading: $URL"

    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $URL -OutFile $OutFile -UseBasicParsing
        $ProgressPreference = 'Continue'
        return $true
    }
    catch {
        Write-Error "Failed to download: $_"
        return $false
    }
}

# Function to extract archive
function Extract-Archive {
    param(
        [string]$Archive,
        [string]$Destination
    )

    Write-Status "Extracting to: $Destination"

    try {
        Expand-Archive -Path $Archive -DestinationPath $Destination -Force
        return $true
    }
    catch {
        Write-Error "Failed to extract: $_"
        return $false
    }
}

# Main installation loop
Write-Host ""
Write-Status "Target installation path: $TargetPath"
Write-Host ""

foreach ($toolKey in $Tools.Keys) {
    $tool = $Tools[$toolKey]

    if ($SkipLargeTools -and -not $tool.Essential) {
        Write-Warning "Skipping $($tool.Name) (large/optional)"
        continue
    }

    $toolPath = Join-Path $ToolsPath $toolKey

    Write-Host ""
    Write-Host "----------------------------------------" -ForegroundColor DarkGray
    Write-Status "Installing: $($tool.Name) (~$($tool.Size))"

    if ($tool.Note) {
        Write-Warning "Note: $($tool.Note)"
    }

    if ($tool.Type -eq "pip") {
        Write-Warning "Python package - install with pip after Python setup"
        continue
    }

    if (-not $tool.URL) {
        Write-Warning "No direct download - manual installation required"
        continue
    }

    # Create tool directory
    New-Item -ItemType Directory -Force -Path $toolPath | Out-Null

    $fileName = Split-Path $tool.URL -Leaf
    $downloadPath = Join-Path $TempPath $fileName

    # Download
    $downloaded = Download-File -URL $tool.URL -OutFile $downloadPath

    if ($downloaded) {
        # Extract based on type
        switch ($tool.Type) {
            "zip" {
                Extract-Archive -Archive $downloadPath -Destination $toolPath
            }
            "exe" {
                Copy-Item $downloadPath -Destination $toolPath
            }
            "7z" {
                Write-Warning "7z extraction requires 7-Zip - extract manually"
            }
        }

        Write-Success "$($tool.Name) installed!"

        if ($tool.PostInstall) {
            Write-Warning "Post-install: $($tool.PostInstall)"
        }
    }
}

# Install runtimes
Write-Host ""
Write-Host "========================================" -ForegroundColor Magenta
Write-Host "  Installing Runtimes" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta

foreach ($runtimeKey in $Runtimes.Keys) {
    $runtime = $Runtimes[$runtimeKey]
    $runtimePath = Join-Path $RuntimesPath $runtimeKey

    Write-Host ""
    Write-Status "Setting up: $($runtime.Name)"

    if ($runtime.Note) {
        Write-Warning $runtime.Note
    }

    New-Item -ItemType Directory -Force -Path $runtimePath | Out-Null

    if ($runtime.URL) {
        $fileName = Split-Path $runtime.URL -Leaf
        $downloadPath = Join-Path $TempPath $fileName

        $downloaded = Download-File -URL $runtime.URL -OutFile $downloadPath

        if ($downloaded -and $runtime.Type -eq "zip") {
            Extract-Archive -Archive $downloadPath -Destination $runtimePath
            Write-Success "$($runtime.Name) installed!"
        }
    }
}

# Cleanup temp
Write-Host ""
Write-Status "Cleaning up temporary files..."
Remove-Item -Path $TempPath -Recurse -Force -ErrorAction SilentlyContinue

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Tools installed to: $ToolsPath"
Write-Host "Runtimes installed to: $RuntimesPath"
Write-Host ""
Write-Host "Manual steps remaining:" -ForegroundColor Yellow
Write-Host "1. Download Wireshark Portable from wireshark.org"
Write-Host "2. Install Python pip and packages"
Write-Host "3. Download Java JRE from adoptium.net (for ZAP)"
Write-Host "4. Run: nuclei -update-templates"
Write-Host "5. Download wordlists (rockyou.txt, SecLists, etc.)"
Write-Host ""
Write-Host "See docs/SETUP-MANUAL.md for detailed instructions."
Write-Host ""
