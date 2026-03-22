# ClaudeStick Security Edition NVMe - Unified Setup Script
# Downloads all portable tools, runtimes, and resources from official sources
# Run: powershell -ExecutionPolicy Bypass -File setup.ps1
# Options:
#   -SkipWordlists    Skip large wordlist downloads (~300MB)
#   -SkipOptional     Skip Wireshark, ZAP, Hashcat, Semgrep, Mentalist
#   -ToolsOnly        Skip runtimes and wordlists
#   -RuntimesOnly     Skip tools and wordlists
#   -GitPortable      Also download portable Git for Windows

param(
    [string]$TargetPath = $PSScriptRoot,
    [switch]$SkipWordlists,
    [switch]$SkipOptional,
    [switch]$ToolsOnly,
    [switch]$RuntimesOnly,
    [switch]$GitPortable
)

$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# --- Output helpers ---
function Write-Status  { param($msg) Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Ok      { param($msg) Write-Host "[+] $msg" -ForegroundColor Green }
function Write-Warn    { param($msg) Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Err     { param($msg) Write-Host "[-] $msg" -ForegroundColor Red }
function Write-Section { param($msg) Write-Host "`n========================================" -ForegroundColor Magenta; Write-Host "  $msg" -ForegroundColor Magenta; Write-Host "========================================" -ForegroundColor Magenta }

# --- Paths ---
$ToolsPath    = Join-Path $TargetPath "tools"
$RuntimesPath = Join-Path $TargetPath "runtimes"
$TempPath     = Join-Path $env:TEMP "claudestick-setup"

New-Item -ItemType Directory -Force -Path $ToolsPath    | Out-Null
New-Item -ItemType Directory -Force -Path $RuntimesPath | Out-Null
New-Item -ItemType Directory -Force -Path $TempPath     | Out-Null

# --- Download / Extract helpers ---
function Get-Download {
    param([string]$URL, [string]$OutFile)
    if (Test-Path $OutFile) {
        Write-Warn "Already downloaded: $(Split-Path $OutFile -Leaf)"
        return $true
    }
    Write-Status "Downloading: $URL"
    try {
        Invoke-WebRequest -Uri $URL -OutFile $OutFile -UseBasicParsing
        return $true
    } catch {
        Write-Err "Failed: $_"
        return $false
    }
}

function Expand-Tool {
    param([string]$Archive, [string]$Destination)
    Write-Status "Extracting to: $Destination"
    try {
        Expand-Archive -Path $Archive -DestinationPath $Destination -Force
        return $true
    } catch {
        Write-Err "Extract failed: $_"
        return $false
    }
}

# Track results
$installed = @()
$failed    = @()
$skipped   = @()

function Install-Tool {
    param(
        [string]$Name,
        [string]$URL,
        [string]$Type,       # zip, exe, raw, pip, manual
        [string]$Dest,
        [string]$FileName,   # override filename for exe/raw downloads
        [string]$Note,
        [bool]$Optional = $false
    )

    if ($SkipOptional -and $Optional) {
        Write-Warn "Skipping $Name (optional)"
        $script:skipped += $Name
        return
    }

    Write-Host ""
    Write-Status "Installing: $Name"
    if ($Note) { Write-Warn "Note: $Note" }

    if ($Type -eq "manual") {
        Write-Warn "Manual install required - see note above"
        $script:skipped += $Name
        return
    }
    if ($Type -eq "pip") {
        Write-Warn "Python package - run: pip install $Name"
        $script:skipped += $Name
        return
    }
    if (-not $URL) {
        Write-Err "No URL defined for $Name"
        $script:failed += $Name
        return
    }

    New-Item -ItemType Directory -Force -Path $Dest | Out-Null

    $dlName = if ($FileName) { $FileName } else { Split-Path $URL -Leaf }
    $dlPath = Join-Path $TempPath $dlName

    $ok = Get-Download -URL $URL -OutFile $dlPath
    if (-not $ok) {
        $script:failed += $Name
        return
    }

    switch ($Type) {
        "zip" {
            if (Expand-Tool -Archive $dlPath -Destination $Dest) {
                $script:installed += $Name
            } else { $script:failed += $Name }
        }
        "exe" {
            $target = if ($FileName) { Join-Path $Dest $FileName } else { Join-Path $Dest (Split-Path $URL -Leaf) }
            Copy-Item $dlPath -Destination $target -Force
            $script:installed += $Name
        }
        "raw" {
            $target = if ($FileName) { Join-Path $Dest $FileName } else { Join-Path $Dest (Split-Path $URL -Leaf) }
            Copy-Item $dlPath -Destination $target -Force
            $script:installed += $Name
        }
    }
}

# ============================================================
# BANNER
# ============================================================
Write-Host ""
Write-Host "  ClaudeStick Security Edition - Setup" -ForegroundColor Magenta
Write-Host "  Downloads all tools from official sources" -ForegroundColor Magenta
Write-Host ""
Write-Status "Target: $TargetPath"

# ============================================================
# TOOLS
# ============================================================
if (-not $RuntimesOnly) {

    Write-Section "Network & Recon Tools"

    Install-Tool -Name "Nmap 7.92" `
        -URL "https://nmap.org/dist/nmap-7.92-win32.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "nmap") `
        -Note "Latest portable zip version. Npcap drivers may need host install."

    Install-Tool -Name "Wireshark Portable 4.4.3" `
        -URL "https://download3.portableapps.com/portableapps/WiresharkPortable/WiresharkPortable64_4.4.3.paf.exe" `
        -Type "exe" `
        -FileName "WiresharkPortable64_4.4.3.paf.exe" `
        -Dest (Join-Path $ToolsPath "wireshark") `
        -Note "Run the .paf.exe to extract Wireshark into tools/wireshark/. Needs Npcap on host." `
        -Optional $true

    Write-Section "Vulnerability Scanning"

    Install-Tool -Name "Nuclei 3.6.2" `
        -URL "https://github.com/projectdiscovery/nuclei/releases/download/v3.6.2/nuclei_3.6.2_windows_amd64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "nuclei") `
        -Note "Run 'nuclei -update-templates' after first use"

    Install-Tool -Name "OWASP ZAP 2.17.0" `
        -URL "https://github.com/zaproxy/zaproxy/releases/download/v2.17.0/ZAP_2.17.0_Crossplatform.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "zap") `
        -Note "Requires Java runtime" `
        -Optional $true

    Write-Section "Web Application Tools"

    Install-Tool -Name "SQLMap (latest)" `
        -URL "https://github.com/sqlmapproject/sqlmap/archive/refs/heads/master.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "sqlmap") `
        -Note "Requires Python. Usage: python tools/sqlmap/sqlmap-master/sqlmap.py"

    Install-Tool -Name "ffuf 2.1.0" `
        -URL "https://github.com/ffuf/ffuf/releases/download/v2.1.0/ffuf_2.1.0_windows_amd64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "ffuf")

    Install-Tool -Name "Apktool 2.10.0" `
        -URL "https://github.com/iBotPeaches/Apktool/releases/download/v2.10.0/apktool_2.10.0.jar" `
        -Type "raw" `
        -FileName "apktool.jar" `
        -Dest (Join-Path $ToolsPath "apktool") `
        -Note "Requires Java. Wrapper script needed for CLI use."

    Write-Section "Forensics & Incident Response"

    Install-Tool -Name "osquery 5.10.2" `
        -URL "https://github.com/osquery/osquery/releases/download/5.10.2/osquery-5.10.2.windows_x86_64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "osquery")

    Install-Tool -Name "Velociraptor 0.75.3" `
        -URL "https://github.com/Velocidex/velociraptor/releases/download/v0.75/velociraptor-v0.75.3-windows-amd64.exe" `
        -Type "exe" `
        -FileName "velociraptor.exe" `
        -Dest (Join-Path $ToolsPath "velociraptor")

    Write-Section "Malware Analysis"

    Install-Tool -Name "YARA 4.5.5" `
        -URL "https://github.com/VirusTotal/yara/releases/download/v4.5.5/yara-v4.5.5-2326-win64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "yara")

    Install-Tool -Name "capa 9.3.1" `
        -URL "https://github.com/mandiant/capa/releases/download/v9.3.1/capa-v9.3.1-windows.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "capa") `
        -Note "Mandiant binary capability analyzer"

    Install-Tool -Name "HollowsHunter 0.4.1.1" `
        -URL "https://github.com/hasherezade/hollows_hunter/releases/download/v0.4.1.1/hollows_hunter64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "hollows_hunter") `
        -Note "Run as admin for full system scan"

    Install-Tool -Name "FLOSS 3.1.1" `
        -URL "https://github.com/mandiant/flare-floss/releases/download/v3.1.1/floss-v3.1.1-windows.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "floss") `
        -Note "Mandiant obfuscated string extractor"

    Write-Section "Secrets & Static Analysis"

    Install-Tool -Name "Gitleaks 8.30.0" `
        -URL "https://github.com/gitleaks/gitleaks/releases/download/v8.30.0/gitleaks_8.30.0_windows_x64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "gitleaks")

    Install-Tool -Name "Semgrep" `
        -Type "pip" `
        -Dest (Join-Path $ToolsPath "semgrep") `
        -Note "pip install semgrep" `
        -Optional $true

    Write-Section "Active Directory Tools"

    Install-Tool -Name "NetExec (nxc) 1.3.0" `
        -URL "https://github.com/Pennyw0rth/NetExec/releases/download/v1.3.0/nxc-windows-x64.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "netexec") `
        -Note "Successor to CrackMapExec"

    Install-Tool -Name "Kerbrute 1.0.3" `
        -URL "https://github.com/ropnop/kerbrute/releases/download/v1.0.3/kerbrute_windows_amd64.exe" `
        -Type "exe" `
        -FileName "kerbrute.exe" `
        -Dest (Join-Path $ToolsPath "kerbrute")

    Install-Tool -Name "DomainPasswordSpray" `
        -URL "https://raw.githubusercontent.com/dafthack/DomainPasswordSpray/master/DomainPasswordSpray.ps1" `
        -Type "raw" `
        -FileName "DomainPasswordSpray.ps1" `
        -Dest (Join-Path $ToolsPath "DomainPasswordSpray")

    Install-Tool -Name "Mentalist" `
        -URL "https://github.com/sc0tfree/mentalist/archive/refs/heads/master.zip" `
        -Type "zip" `
        -Dest (Join-Path $ToolsPath "mentalist") `
        -Note "GUI wordlist generator. Requires Python." `
        -Optional $true

    Write-Section "Hashcat Rules"

    $rulesPath = Join-Path $ToolsPath "hashcat-rules"
    New-Item -ItemType Directory -Force -Path $rulesPath | Out-Null

    Install-Tool -Name "OneRuleToRuleThemStill" `
        -URL "https://raw.githubusercontent.com/stealthsploit/OneRuleToRuleThemStill/main/OneRuleToRuleThemStill.rule" `
        -Type "raw" `
        -FileName "OneRuleToRuleThemStill.rule" `
        -Dest $rulesPath

    Install-Tool -Name "Hob0Rules" `
        -URL "https://github.com/praetorian-inc/Hob0Rules/archive/refs/heads/master.zip" `
        -Type "zip" `
        -Dest $rulesPath

    # --- Wordlists ---
    if (-not $SkipWordlists -and -not $ToolsOnly) {
        Write-Section "Wordlists (~300MB)"
        Write-Warn "Use -SkipWordlists to skip this section"

        $wlPath = Join-Path $ToolsPath "wordlists"
        New-Item -ItemType Directory -Force -Path $wlPath | Out-Null

        Install-Tool -Name "rockyou.txt" `
            -URL "https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt" `
            -Type "raw" `
            -FileName "rockyou.txt" `
            -Dest $wlPath

        $slPath = Join-Path $wlPath "seclists"
        New-Item -ItemType Directory -Force -Path $slPath | Out-Null

        $seclistsBase = "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords"
        foreach ($file in @(
            "10-million-password-list-top-100000.txt",
            "10-million-password-list-top-1000000.txt",
            "xato-net-10-million-passwords.txt",
            "darkweb2017-top10000.txt",
            "probable-v2-top12000.txt"
        )) {
            Install-Tool -Name "SecLists/$file" `
                -URL "$seclistsBase/$file" `
                -Type "raw" `
                -FileName $file `
                -Dest $slPath
        }

        $unPath = Join-Path $wlPath "usernames"
        New-Item -ItemType Directory -Force -Path $unPath | Out-Null

        Install-Tool -Name "SecLists/top-usernames-shortlist.txt" `
            -URL "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Usernames/top-usernames-shortlist.txt" `
            -Type "raw" `
            -FileName "top-usernames-shortlist.txt" `
            -Dest $unPath

        Install-Tool -Name "SecLists/names.txt" `
            -URL "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Usernames/Names/names.txt" `
            -Type "raw" `
            -FileName "names.txt" `
            -Dest $unPath
    } else {
        Write-Warn "Skipping wordlists"
    }
}

# ============================================================
# RUNTIMES
# ============================================================
if (-not $ToolsOnly) {

    Write-Section "Runtimes"

    Install-Tool -Name "Python 3.11.7 (embedded)" `
        -URL "https://www.python.org/ftp/python/3.11.7/python-3.11.7-embed-amd64.zip" `
        -Type "zip" `
        -Dest (Join-Path $RuntimesPath "python") `
        -Note "After install: download get-pip.py and run 'python get-pip.py', then 'pip install pysigma semgrep'"

    Install-Tool -Name "Java JDK 21 (Adoptium)" `
        -URL "https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.6%2B7/OpenJDK21U-jdk_x64_windows_hotspot_21.0.6_7.zip" `
        -Type "zip" `
        -Dest (Join-Path $RuntimesPath "java") `
        -Note "Required for ZAP and Apktool"
}

# ============================================================
# PORTABLE GIT (optional)
# ============================================================
if ($GitPortable) {
    Write-Section "Portable Git"

    Install-Tool -Name "Git Portable 2.47.1" `
        -URL "https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.1/PortableGit-2.47.1-64-bit.7z.exe" `
        -Type "exe" `
        -FileName "PortableGit-2.47.1-64-bit.7z.exe" `
        -Dest (Join-Path $TargetPath "git") `
        -Note "Self-extracting archive. Run it and point extraction to the git/ folder."
}

# ============================================================
# APKTOOL WRAPPER (create if apktool was installed)
# ============================================================
$apktoolDir = Join-Path $ToolsPath "apktool"
$apktoolJar = Join-Path $apktoolDir "apktool.jar"
$apktoolBat = Join-Path $apktoolDir "apktool.bat"
if ((Test-Path $apktoolJar) -and -not (Test-Path $apktoolBat)) {
    Write-Status "Creating apktool.bat wrapper"
    @"
@echo off
java -jar "%~dp0apktool.jar" %*
"@ | Set-Content -Path $apktoolBat -Encoding ASCII
}

# ============================================================
# CLEANUP
# ============================================================
Write-Host ""
Write-Status "Cleaning up temp files..."
Remove-Item -Path $TempPath -Recurse -Force -ErrorAction SilentlyContinue

# ============================================================
# SUMMARY
# ============================================================
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Setup Complete" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

if ($installed.Count -gt 0) {
    Write-Host "Installed ($($installed.Count)):" -ForegroundColor Green
    $installed | ForEach-Object { Write-Host "  + $_" -ForegroundColor Green }
}
if ($skipped.Count -gt 0) {
    Write-Host ""
    Write-Host "Skipped ($($skipped.Count)):" -ForegroundColor Yellow
    $skipped | ForEach-Object { Write-Host "  ~ $_" -ForegroundColor Yellow }
}
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "Failed ($($failed.Count)):" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
}

Write-Host ""
Write-Host "Post-install steps:" -ForegroundColor Yellow
Write-Host "  1. Run 'nuclei -update-templates' on first use"
Write-Host "  2. For Semgrep: pip install semgrep"
Write-Host "  3. For Sigma:   pip install pysigma pysigma-backend-splunk"
Write-Host "  4. Place claude.exe in bin/ (download from claude.ai/download)"
Write-Host "  5. If Wireshark .paf.exe was downloaded, run it to extract"
Write-Host ""
Write-Host "Usage: Double-click ClaudeStick.bat to launch"
Write-Host ""
