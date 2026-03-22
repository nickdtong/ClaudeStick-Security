# ClaudeStick Security Edition NVMe - Installation Status

**Last Updated:** January 29, 2026

---

## ✅ Completed

### Folder Structure
- `config/` - User configuration and credentials
- `config/.claude/skills/` - 15 security skills installed
- `docs/` - Documentation (Quick Start, User Guide, Customization)
- `runtimes/` - Python and Java portable runtimes
- `scripts/` - Tool download scripts
- `templates/` - Engagement and report templates
- `tools/` - Portable security tools

### Tools Installed

| Tool | Version | Status | Notes |
|------|---------|--------|-------|
| Nmap | 7.92 | ✅ Installed | Latest portable zip version |
| Nuclei | 3.6.2 | ✅ Installed | Run `nuclei -update-templates` after first use |
| SQLMap | master | ✅ Installed | Requires Python |
| osquery | 5.10.2 | ✅ Installed | Use `osqueryi.exe` |
| Velociraptor | 0.75.3 | ✅ Installed | Single exe |
| ffuf | 2.1.0 | ✅ Installed | Web fuzzer |
| Gitleaks | 8.30.0 | ✅ Installed | Secrets scanner |

### Malware Analysis Tools

| Tool | Version | Status | Notes |
|------|---------|--------|-------|
| YARA | 4.5.5 | ✅ Installed | Pattern-matching malware detection (yara64.exe, yarac64.exe) |
| capa | 9.3.1 | ✅ Installed | Binary capability ID, MITRE ATT&CK mapped (Mandiant) |
| HollowsHunter | 0.4.1.1 | ✅ Installed | System-wide in-memory malware scan (run as admin) |
| FLOSS | 3.1.1 | ✅ Installed | Obfuscated string extraction from malware (Mandiant) |

### Runtimes Installed

| Runtime | Version | Status |
|---------|---------|--------|
| Python | 3.11.7 (embed) | ✅ Installed |
| Java JDK | 21.0.10 | ✅ Installed |

### Skills Installed (15 total — trimmed from 19 on Jan 28, 2026)

**Trail of Bits (7):**
- static-analysis, semgrep-rule-creator, sharp-edges
- audit-context-building, differential-review, fix-review
- firebase-apk-scanner

**SecOpsAgentKit (8):**
- recon-nmap, analysis-tshark
- dast-nuclei, dast-zap, webapp-sqlmap
- forensics-osquery, ir-velociraptor, detection-sigma

**Removed (4 — Linux-only or not field-ready):**
- burpsuite-project-parser, dwarf-expert, testing-handbook-skills, variant-analysis

### Documentation
- ✅ QUICK-START.md
- ✅ USER-GUIDE.md
- ✅ CUSTOMIZATION.md
- ✅ CLAUDE.md (AI instructions)

### Templates
- ✅ Engagement templates (pentest, vuln-assessment, webapp, incident-response)
- ✅ Report templates (technical-report, executive-summary)

---

## ⏳ Manual Steps Required

### 1. Copy Core Files
Copy from existing ClaudeStick installation:
```
bin/claude.exe          → bin/claude.exe
git/                    → git/
ClaudeStick.bat         (already created)
start-claude.sh         (already created)
```

### 2. Download Wireshark Portable (Optional)
Wireshark requires manual installation due to driver requirements.

1. Download from: https://www.wireshark.org/download.html
2. Choose "Windows Portable" or install and copy files
3. Extract to: `tools/wireshark/`

**Note:** Wireshark may require Npcap drivers to be installed on the host PC.

### 3. Download OWASP ZAP (Optional)
For web application scanning:

1. Download from: https://www.zaproxy.org/download/
2. Choose "Cross Platform Package" (ZIP)
3. Extract to: `tools/zap/`

**Note:** Requires Java (already installed in runtimes).

### 4. Install Python pip (Optional)
For Semgrep and Sigma tools:

1. Download get-pip.py: https://bootstrap.pypa.io/get-pip.py
2. Run: `python get-pip.py`
3. Install packages:
   ```
   pip install pysigma semgrep
   ```

### 5. Update Nuclei Templates
After first launch:
```
nuclei -update-templates
```

### 6. Download Wordlists (Optional)
For ffuf and brute-forcing:
- SecLists: https://github.com/danielmiessler/SecLists
- rockyou.txt: Various sources

Place in: `wordlists/`

---

## Disk Space Usage

| Component | Size |
|-----------|------|
| Tools | ~500MB |
| Malware Tools | ~71MB |
| Runtimes | ~400MB |
| Skills | ~40MB |
| Git Portable | ~300MB |
| Claude Binary | ~150MB |
| **Total Base** | **~1.5GB** |
| Wireshark (optional) | +200MB |
| ZAP (optional) | +200MB |
| Wordlists (optional) | +500MB-5GB |

**Recommended Drive Size:** 256GB NVMe (plenty of room for engagements)

---

## Testing Checklist

After setup, verify with these commands:

```bash
# Network scanning
nmap --version

# Vulnerability scanning
nuclei -version

# SQL injection
python sqlmap/sqlmap.py --version

# Endpoint analysis
osqueryi --version

# Incident response
velociraptor.exe --version

# Web fuzzing
ffuf -V

# Secrets scanning
gitleaks version

# Malware analysis
yara64 --version
capa --version
hollows_hunter --version
floss --version

# Java (for ZAP)
java -version

# Python
python --version
```

---

## Troubleshooting

### "Tool not found"
Check that `start-claude.sh` has correct paths in the PATH export section.

### Nmap permission errors
Nmap needs Npcap drivers. Install from: `tools/nmap/nmap-7.92/npcap-1.50.exe`

### SQLMap not working
SQLMap is Python-based. Ensure Python is in PATH and run as:
```
python sqlmap.py -u "http://target"
```

### Nuclei template errors
Run `nuclei -update-templates` to download latest templates.
