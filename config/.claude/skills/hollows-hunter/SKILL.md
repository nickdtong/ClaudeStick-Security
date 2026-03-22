---
name: hollows-hunter
description: In-memory malware detection using HollowsHunter. Scans running processes for process hollowing, injection, and other memory-resident threats. Use for live system triage, detecting fileless malware, or finding injected code.
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
---

# HollowsHunter Memory Scanner

Detects in-memory malware, process hollowing, and code injection on live systems.

## When to Use

- Live system triage for active threats
- Detecting process hollowing/injection
- Finding fileless malware
- Incident response memory analysis
- Hunting for memory-resident threats

## When NOT to Use

- Static file analysis (use capa, YARA)
- Memory dump analysis (use Volatility)
- String extraction (use FLOSS)
- Signature-based detection (use YARA)

## Tool Location

```
tools/hollows_hunter/hollows_hunter.exe
```

**Requires:** Administrator privileges

## Quick Start

```bash
# Scan all processes (requires admin)
tools/hollows_hunter/hollows_hunter.exe

# Scan specific PID
tools/hollows_hunter/hollows_hunter.exe /pid 1234

# Output to specific directory
tools/hollows_hunter/hollows_hunter.exe /dir scan_results
```

## Detection Capabilities

| Technique | Description |
|-----------|-------------|
| **Process Hollowing** | Legitimate process with replaced code |
| **Process Doppelganging** | Transacted hollowing technique |
| **Module Stomping** | Legitimate DLL with overwritten code |
| **Reflective DLL Injection** | DLL loaded without LoadLibrary |
| **Shellcode Injection** | Raw code in process memory |
| **PE Injection** | Full PE injected into process |
| **Hook Detection** | API hooking/detours |

## Scan Options

### Basic Scans

```bash
# Full system scan
tools/hollows_hunter/hollows_hunter.exe

# Single process
tools/hollows_hunter/hollows_hunter.exe /pid 4567

# Specific process name
tools/hollows_hunter/hollows_hunter.exe /pname notepad.exe
```

### Output Options

```bash
# Custom output directory
tools/hollows_hunter/hollows_hunter.exe /dir C:\analysis\results

# JSON output
tools/hollows_hunter/hollows_hunter.exe /json

# Quiet mode (less verbose)
tools/hollows_hunter/hollows_hunter.exe /quiet
```

### Scan Depth

```bash
# Quick scan (headers only)
tools/hollows_hunter/hollows_hunter.exe /shellc 0

# Deep scan (full memory)
tools/hollows_hunter/hollows_hunter.exe /shellc 2

# Include .NET analysis
tools/hollows_hunter/hollows_hunter.exe /dotnet
```

### Dump Options

```bash
# Dump suspicious modules
tools/hollows_hunter/hollows_hunter.exe /dump

# Don't dump (scan only)
tools/hollows_hunter/hollows_hunter.exe /nodump

# Dump with original headers
tools/hollows_hunter/hollows_hunter.exe /dump /imp
```

## Understanding Output

### Console Output

```
HollowsHunter v0.3.x

Scanning...
[*] PID: 1234 (notepad.exe)
    [!] Suspicious: Hollowed module detected
        Module: C:\Windows\System32\ntdll.dll
        Anomaly: Code section modified

[*] PID: 5678 (svchost.exe)
    [!] Suspicious: Injected shellcode
        Address: 0x7FFE12340000
        Size: 0x1000
```

### Output Files

```
scan_results/
├── scan_report.json       # Full JSON report
├── 1234_notepad.exe/
│   ├── hollowed_module.dll    # Dumped module
│   └── module_info.txt        # Module details
└── 5678_svchost.exe/
    └── shellcode.bin          # Dumped shellcode
```

### Severity Levels

| Level | Meaning | Action |
|-------|---------|--------|
| **Replaced** | Code completely replaced | High priority - likely hollowed |
| **Implanted** | Code injected alongside legitimate | Investigate - injection detected |
| **Hooked** | API hooks detected | Check if legitimate security tool |
| **Modified** | Section permissions changed | Review - could be packer or malware |

## Triage Workflow

### Step 1: Initial Scan

```bash
tools/hollows_hunter/hollows_hunter.exe /quiet /json > initial_scan.json
```

### Step 2: Review Findings

```bash
# Parse JSON for suspicious processes
cat initial_scan.json | jq '.scanned[] | select(.suspicious > 0)'
```

### Step 3: Deep Scan Suspicious PIDs

```bash
tools/hollows_hunter/hollows_hunter.exe /pid 1234 /dump /dir evidence
```

### Step 4: Analyze Dumps

```bash
# Analyze dumped modules with capa
tools/capa/capa.exe evidence/1234_notepad.exe/hollowed_module.dll

# Check strings
tools/floss/floss.exe evidence/1234_notepad.exe/hollowed_module.dll
```

## Common Findings

### Process Hollowing

**Indicators:**
- Legitimate process (notepad, svchost) with unexpected behavior
- Code section doesn't match disk image
- Entry point outside legitimate code

**Response:**
1. Dump the hollowed module
2. Analyze with capa/YARA
3. Check parent process
4. Capture network connections

### Reflective DLL Injection

**Indicators:**
- Module not in loaded modules list
- PE header in memory without file backing
- Unusual RWX memory regions

**Response:**
1. Dump the injected module
2. Check for known malware families
3. Identify injection source

### Shellcode Injection

**Indicators:**
- Executable memory without module
- Small code regions with no PE header
- RWX permissions on otherwise RW regions

**Response:**
1. Dump shellcode
2. Analyze for C2 beacons
3. Check for common shellcode patterns

## Integration with Other Tools

### With Volatility (Memory Dump)

```bash
# HollowsHunter for live system
tools/hollows_hunter/hollows_hunter.exe /dump

# Volatility for memory dump analysis
volatility -f memory.dmp --profile=Win10x64 malfind
```

### With YARA

```bash
# Scan HollowsHunter dumps with YARA
tools/yara/yara64.exe -r rules/ evidence/
```

### With capa

```bash
# Analyze capability of dumped modules
for dump in evidence/*/*.dll; do
    echo "=== $dump ==="
    tools/capa/capa.exe "$dump"
done
```

## Limitations

- **Requires admin** privileges
- **Anti-forensics** can evade detection
- **Kernel-level** threats not detected
- **Performance impact** on system during scan

## Tips

1. **Run as admin** - required for process access
2. **Baseline first** - know what's normal for your environment
3. **Check parent processes** - hollowed process has suspicious parent
4. **Cross-reference** dumps with other tools
5. **Save dumps** for offline analysis before system changes
