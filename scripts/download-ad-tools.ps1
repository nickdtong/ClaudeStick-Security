# ClaudeStick Security Edition NVMe - AD Tools Downloader
# Downloads Active Directory assessment tools and password cracking resources
# Run as Administrator for best results

param(
    [string]$TargetPath = (Split-Path -Parent $PSScriptRoot),
    [switch]$SkipWordlists,
    [switch]$Verbose
)

$ErrorActionPreference = "Continue"

# Colors for output
function Write-Status { param($msg) Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Success { param($msg) Write-Host "[+] $msg" -ForegroundColor Green }
function Write-Warning { param($msg) Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Err { param($msg) Write-Host "[-] $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "=============================================" -ForegroundColor Magenta
Write-Host "  ClaudeStick AD Tools & Wordlists Setup" -ForegroundColor Magenta
Write-Host "=============================================" -ForegroundColor Magenta
Write-Host ""

$ToolsPath = Join-Path $TargetPath "tools"
$WordlistsPath = Join-Path $ToolsPath "wordlists"
$RulesPath = Join-Path $ToolsPath "hashcat-rules"
$TempPath = Join-Path $env:TEMP "claudestick-ad-setup"

# Create directories
New-Item -ItemType Directory -Force -Path $ToolsPath | Out-Null
New-Item -ItemType Directory -Force -Path $WordlistsPath | Out-Null
New-Item -ItemType Directory -Force -Path $RulesPath | Out-Null
New-Item -ItemType Directory -Force -Path $TempPath | Out-Null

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
        Write-Err "Failed to download: $_"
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
        Write-Err "Failed to extract: $_"
        return $false
    }
}

# ============================================
# AD Assessment Tools
# ============================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "  Installing AD Assessment Tools" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow

# NetExec (nxc) - successor to CrackMapExec
Write-Host ""
Write-Status "Installing NetExec (nxc) ~50MB"
Write-Warning "NetExec is the successor to CrackMapExec - AD lateral movement and credential validation"
$netexecPath = Join-Path $ToolsPath "netexec"
New-Item -ItemType Directory -Force -Path $netexecPath | Out-Null

$netexecUrl = "https://github.com/Pennyw0rth/NetExec/releases/download/v1.3.0/nxc-windows-x64.zip"
$netexecZip = Join-Path $TempPath "nxc-windows.zip"

if (Download-File -URL $netexecUrl -OutFile $netexecZip) {
    Extract-Archive -Archive $netexecZip -Destination $netexecPath
    Write-Success "NetExec installed!"
} else {
    Write-Err "NetExec download failed. Try manual download from: https://github.com/Pennyw0rth/NetExec/releases"
}

# Kerbrute - Kerberos enumeration and password spraying
Write-Host ""
Write-Status "Installing Kerbrute ~8MB"
Write-Warning "Kerberos user enumeration and password spraying"
$kerbrute = Join-Path $ToolsPath "kerbrute"
New-Item -ItemType Directory -Force -Path $kerbrute | Out-Null

$kerbruteUrl = "https://github.com/ropnop/kerbrute/releases/download/v1.0.3/kerbrute_windows_amd64.exe"
$kerbruteExe = Join-Path $kerbrute "kerbrute.exe"

if (Download-File -URL $kerbruteUrl -OutFile $kerbruteExe) {
    Write-Success "Kerbrute installed!"
} else {
    Write-Err "Kerbrute download failed. Try: https://github.com/ropnop/kerbrute/releases"
}

# DomainPasswordSpray.ps1
Write-Host ""
Write-Status "Installing DomainPasswordSpray.ps1 ~50KB"
Write-Warning "Native PowerShell AD password spraying"
$dpsPath = Join-Path $ToolsPath "DomainPasswordSpray"
New-Item -ItemType Directory -Force -Path $dpsPath | Out-Null

$dpsUrl = "https://raw.githubusercontent.com/dafthack/DomainPasswordSpray/master/DomainPasswordSpray.ps1"
$dpsFile = Join-Path $dpsPath "DomainPasswordSpray.ps1"

if (Download-File -URL $dpsUrl -OutFile $dpsFile) {
    Write-Success "DomainPasswordSpray installed!"
} else {
    Write-Err "DomainPasswordSpray download failed. Try: https://github.com/dafthack/DomainPasswordSpray"
}

# Mentalist - Custom wordlist generator (Python-based)
Write-Host ""
Write-Status "Installing Mentalist ~15MB"
Write-Warning "GUI-based custom wordlist generator (requires Python)"
$mentalistPath = Join-Path $ToolsPath "mentalist"
New-Item -ItemType Directory -Force -Path $mentalistPath | Out-Null

$mentalistUrl = "https://github.com/sc0tfree/mentalist/archive/refs/heads/master.zip"
$mentalistZip = Join-Path $TempPath "mentalist.zip"

if (Download-File -URL $mentalistUrl -OutFile $mentalistZip) {
    Extract-Archive -Archive $mentalistZip -Destination $mentalistPath
    Write-Success "Mentalist installed!"
    Write-Warning "Run with: python mentalist-master/mentalist.py"
} else {
    Write-Err "Mentalist download failed. Try: https://github.com/sc0tfree/mentalist"
}

# ============================================
# Hashcat Rules
# ============================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "  Installing Hashcat Rules" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow

# OneRuleToRuleThemStill
Write-Host ""
Write-Status "Installing OneRuleToRuleThemStill ~2MB"
$oneRuleUrl = "https://raw.githubusercontent.com/stealthsploit/OneRuleToRuleThemStill/main/OneRuleToRuleThemStill.rule"
$oneRuleFile = Join-Path $RulesPath "OneRuleToRuleThemStill.rule"

if (Download-File -URL $oneRuleUrl -OutFile $oneRuleFile) {
    Write-Success "OneRuleToRuleThemStill installed!"
} else {
    Write-Err "OneRuleToRuleThemStill download failed"
}

# Hob0Rules
Write-Host ""
Write-Status "Installing Hob0Rules ~1MB"
$hob0Url = "https://github.com/praetorian-inc/Hob0Rules/archive/refs/heads/master.zip"
$hob0Zip = Join-Path $TempPath "hob0rules.zip"

if (Download-File -URL $hob0Url -OutFile $hob0Zip) {
    Extract-Archive -Archive $hob0Zip -Destination $RulesPath
    Write-Success "Hob0Rules installed!"
} else {
    Write-Err "Hob0Rules download failed"
}

# ============================================
# Wordlists
# ============================================

if (-not $SkipWordlists) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  Installing Wordlists (~1.2GB total)" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Warning "This will take a while. Use -SkipWordlists to skip."

    # rockyou.txt
    Write-Host ""
    Write-Status "Installing rockyou.txt ~140MB"
    $rockyouUrl = "https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt"
    $rockyouFile = Join-Path $WordlistsPath "rockyou.txt"

    if (Download-File -URL $rockyouUrl -OutFile $rockyouFile) {
        Write-Success "rockyou.txt installed!"
    } else {
        Write-Err "rockyou.txt download failed"
    }

    # SecLists Passwords (specific useful lists, not full repo)
    Write-Host ""
    Write-Status "Installing SecLists Password wordlists..."
    $seclistsPasswordPath = Join-Path $WordlistsPath "seclists"
    New-Item -ItemType Directory -Force -Path $seclistsPasswordPath | Out-Null

    $seclistsFiles = @(
        @{name="10-million-password-list-top-100000.txt"; size="1MB"},
        @{name="10-million-password-list-top-1000000.txt"; size="10MB"},
        @{name="xato-net-10-million-passwords.txt"; size="80MB"},
        @{name="darkweb2017-top10000.txt"; size="100KB"},
        @{name="probable-v2-top12000.txt"; size="100KB"}
    )

    foreach ($file in $seclistsFiles) {
        $fileUrl = "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/$($file.name)"
        $filePath = Join-Path $seclistsPasswordPath $file.name
        Write-Status "  Downloading $($file.name) (~$($file.size))"
        Download-File -URL $fileUrl -OutFile $filePath | Out-Null
    }
    Write-Success "SecLists password files installed!"

    # Common usernames
    Write-Host ""
    Write-Status "Installing username wordlists..."
    $usernamesPath = Join-Path $WordlistsPath "usernames"
    New-Item -ItemType Directory -Force -Path $usernamesPath | Out-Null

    $usernameFiles = @(
        "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Usernames/top-usernames-shortlist.txt",
        "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Usernames/Names/names.txt"
    )

    foreach ($url in $usernameFiles) {
        $fileName = Split-Path $url -Leaf
        $filePath = Join-Path $usernamesPath $fileName
        Download-File -URL $url -OutFile $filePath | Out-Null
    }
    Write-Success "Username wordlists installed!"

} else {
    Write-Warning "Skipping wordlist downloads. Run without -SkipWordlists to install."
}

# Cleanup temp
Write-Host ""
Write-Status "Cleaning up temporary files..."
Remove-Item -Path $TempPath -Recurse -Force -ErrorAction SilentlyContinue

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  AD Tools Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Tools installed:" -ForegroundColor White
Write-Host "  - NetExec (nxc)           : tools\netexec\nxc.exe"
Write-Host "  - Kerbrute                : tools\kerbrute\kerbrute.exe"
Write-Host "  - DomainPasswordSpray.ps1 : tools\DomainPasswordSpray\"
Write-Host "  - Mentalist               : tools\mentalist\ (requires Python)"
Write-Host ""
Write-Host "Hashcat Rules:" -ForegroundColor White
Write-Host "  - OneRuleToRuleThemStill  : tools\hashcat-rules\"
Write-Host "  - Hob0Rules               : tools\hashcat-rules\Hob0Rules-master\"
Write-Host ""
if (-not $SkipWordlists) {
    Write-Host "Wordlists:" -ForegroundColor White
    Write-Host "  - rockyou.txt             : tools\wordlists\"
    Write-Host "  - SecLists passwords      : tools\wordlists\seclists\"
    Write-Host "  - Usernames               : tools\wordlists\usernames\"
}
Write-Host ""
Write-Host "Usage Examples:" -ForegroundColor Yellow
Write-Host "  # NetExec SMB enumeration"
Write-Host "  nxc smb 192.168.1.0/24"
Write-Host ""
Write-Host "  # Kerbrute user enumeration"
Write-Host "  kerbrute userenum --dc dc01.domain.local -d domain.local users.txt"
Write-Host ""
Write-Host "  # Password spray with Kerbrute"
Write-Host "  kerbrute passwordspray --dc dc01.domain.local -d domain.local users.txt 'Password123!'"
Write-Host ""
Write-Host "  # DomainPasswordSpray"
Write-Host "  Import-Module .\DomainPasswordSpray.ps1"
Write-Host "  Invoke-DomainPasswordSpray -Password 'Summer2024!'"
Write-Host ""
