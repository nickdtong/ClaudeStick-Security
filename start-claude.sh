#!/bin/bash
# Claude Code launcher for Git Bash
# ClaudeStick Security Edition NVMe - Professional Security Toolkit
# Version 2.0

# Get the directory where this script is located (Unix-style path like /f/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Convert to Windows path for CLAUDE_CODE_GIT_BASH_PATH
# Claude Code expects Windows-style paths like F:\git\bin\bash.exe
SCRIPT_DIR_WIN="$(cygpath -w "$SCRIPT_DIR")"

# ============================================================
# PORTABLE ENVIRONMENT SETUP
# ============================================================
# Redirect ALL user profile paths to the USB so nothing gets
# stored on the host PC. Credentials, config, and cache all
# stay on the drive.

export HOME="$(cygpath -w "$SCRIPT_DIR/config")"
export USERPROFILE="$(cygpath -w "$SCRIPT_DIR/config")"

# Tell Claude Code explicitly where to store its config
# Without this, it falls back to the host PC's user profile
export CLAUDE_CONFIG_DIR="$(cygpath -w "$SCRIPT_DIR/config/.claude")"

# Use Windows-style path for the bash executable
export CLAUDE_CODE_GIT_BASH_PATH="$(cygpath -w "$SCRIPT_DIR/git/bin/bash.exe")"

# Add bin/ to PATH so Claude Code can find its own binary
# This prevents it from looking at the host PC's .local/bin/
export PATH="$SCRIPT_DIR/bin:$PATH"

# ============================================================
# ADD PORTABLE TOOLS TO PATH
# ============================================================
# This allows skills to find tools like nmap, tshark, nuclei, etc.
# without needing full paths in the skill definitions.

# Core security tools (with correct subfolder paths)
export PATH="$SCRIPT_DIR/tools/nmap/nmap-7.92:$PATH"
export PATH="$SCRIPT_DIR/tools/wireshark/App/Wireshark:$PATH"
export PATH="$SCRIPT_DIR/tools/nuclei:$PATH"
export PATH="$SCRIPT_DIR/tools/sqlmap/sqlmap-master:$PATH"
export PATH="$SCRIPT_DIR/tools/osquery/osquery-5.10.2.windows_x86_64/Program Files/osquery:$PATH"
export PATH="$SCRIPT_DIR/tools/velociraptor:$PATH"
export PATH="$SCRIPT_DIR/tools/zap/ZAP_2.17.0:$PATH"
export PATH="$SCRIPT_DIR/tools/semgrep:$PATH"
export PATH="$SCRIPT_DIR/tools/ffuf:$PATH"
export PATH="$SCRIPT_DIR/tools/gitleaks:$PATH"
export PATH="$SCRIPT_DIR/tools/hashcat:$PATH"
export PATH="$SCRIPT_DIR/tools/apktool:$PATH"

# Malware analysis tools
export PATH="$SCRIPT_DIR/tools/yara:$PATH"
export PATH="$SCRIPT_DIR/tools/capa:$PATH"
export PATH="$SCRIPT_DIR/tools/hollows_hunter:$PATH"
export PATH="$SCRIPT_DIR/tools/floss:$PATH"

# Runtimes (with correct subfolder paths)
export PATH="$SCRIPT_DIR/runtimes/python:$PATH"
export PATH="$SCRIPT_DIR/runtimes/python/Scripts:$PATH"
export PATH="$SCRIPT_DIR/runtimes/java/jdk-21.0.10/bin:$PATH"

# Git (should already be in path from launcher, but ensure it)
export PATH="$SCRIPT_DIR/git/bin:$PATH"
export PATH="$SCRIPT_DIR/git/usr/bin:$PATH"

# ============================================================
# ENVIRONMENT VARIABLES FOR TOOLS
# ============================================================

# Python - ensure it finds modules in portable location
export PYTHONPATH="$SCRIPT_DIR/runtimes/python/Lib/site-packages"
export PYTHONHOME="$SCRIPT_DIR/runtimes/python"

# Java - for OWASP ZAP
export JAVA_HOME="$(cygpath -w "$SCRIPT_DIR/runtimes/java/jdk-21.0.10")"

# Nuclei - template location
export NUCLEI_TEMPLATES="$(cygpath -w "$SCRIPT_DIR/tools/nuclei/templates")"

# SQLMap - output directory
export SQLMAP_OUTPUT="$(cygpath -w "$SCRIPT_DIR/engagements")"

# ============================================================
# ENSURE DIRECTORIES EXIST
# ============================================================

mkdir -p "$SCRIPT_DIR/config/.claude" 2>/dev/null
mkdir -p "$SCRIPT_DIR/config/.local/bin" 2>/dev/null
mkdir -p "$SCRIPT_DIR/engagements" 2>/dev/null
mkdir -p "$SCRIPT_DIR/tools-output" 2>/dev/null

# ============================================================
# COPY CLAUDE.EXE TO .local/bin
# ============================================================
# Claude Code checks for itself in .local/bin and shows an error
# if not found. Copy it there to suppress the warning.

if [ -f "$SCRIPT_DIR/bin/claude.exe" ]; then
    cp "$SCRIPT_DIR/bin/claude.exe" "$SCRIPT_DIR/config/.local/bin/" 2>/dev/null
fi

# ============================================================
# OPTIONAL: LOAD API KEY
# ============================================================
# To use: create a file named .claude-api-key in the config folder with just your key
API_KEY_FILE="$SCRIPT_DIR/config/.claude-api-key"
if [ -f "$API_KEY_FILE" ]; then
    export ANTHROPIC_API_KEY="$(cat "$API_KEY_FILE" | tr -d '\n\r')"
fi

# ============================================================
# WELCOME BANNER
# ============================================================

clear
echo ""
echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║     ██████╗██╗      █████╗ ██╗   ██╗██████╗ ███████╗            ║"
echo "║    ██╔════╝██║     ██╔══██╗██║   ██║██╔══██╗██╔════╝            ║"
echo "║    ██║     ██║     ███████║██║   ██║██║  ██║█████╗              ║"
echo "║    ██║     ██║     ██╔══██║██║   ██║██║  ██║██╔══╝              ║"
echo "║    ╚██████╗███████╗██║  ██║╚██████╔╝██████╔╝███████╗            ║"
echo "║     ╚═════╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═════╝ ╚══════╝            ║"
echo "║                                                                  ║"
echo "║            SECURITY EDITION NVMe - v2.0                         ║"
echo "║         Professional AI-Powered Security Toolkit                 ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""
echo "  \"Speak softly. Carry ClaudeStick.\" — Claudy Roosevelt"
echo ""
echo "──────────────────────────────────────────────────────────────────"
echo "  TOOLS LOADED:"
echo "    Network:    nmap, tshark, wireshark"
echo "    Vuln Scan:  nuclei, zap, sqlmap"
echo "    Forensics:  osquery, velociraptor"
echo "    Malware:    yara, capa, hollows_hunter, floss"
echo "    Analysis:   semgrep, gitleaks, sigma"
echo "    Utilities:  ffuf, hashcat"
echo ""
echo "  QUICK START:"
echo "    • \"Start a new pentest engagement\""
echo "    • \"Scan 192.168.1.0/24 for vulnerabilities\""
echo "    • \"Analyze this system for compromise\""
echo "    • \"Generate my assessment report\""
echo ""
echo "  HELP: Type /help or ask Claude anything"
echo "──────────────────────────────────────────────────────────────────"
echo ""

# ============================================================
# VERIFY TOOLS (optional - uncomment to check on startup)
# ============================================================
# echo "Verifying tools..."
# command -v nmap >/dev/null 2>&1 && echo "  ✓ nmap" || echo "  ✗ nmap NOT FOUND"
# command -v tshark >/dev/null 2>&1 && echo "  ✓ tshark" || echo "  ✗ tshark NOT FOUND"
# command -v nuclei >/dev/null 2>&1 && echo "  ✓ nuclei" || echo "  ✗ nuclei NOT FOUND"
# command -v sqlmap >/dev/null 2>&1 && echo "  ✓ sqlmap" || echo "  ✗ sqlmap NOT FOUND"
# command -v osqueryi >/dev/null 2>&1 && echo "  ✓ osquery" || echo "  ✗ osquery NOT FOUND"
# echo ""

# ============================================================
# CHECK CLAUDE.EXE
# ============================================================

if [ ! -f "$SCRIPT_DIR/bin/claude.exe" ]; then
    echo "ERROR: claude.exe not found!"
    echo "Expected: $SCRIPT_DIR/bin/claude.exe"
    echo ""
    echo "Please ensure Claude Code is installed in the bin/ folder."
    echo ""
    read -p "Press Enter to exit..."
    exit 1
fi

# ============================================================
# LAUNCH CLAUDE CODE
# ============================================================

"$SCRIPT_DIR/bin/claude.exe"
