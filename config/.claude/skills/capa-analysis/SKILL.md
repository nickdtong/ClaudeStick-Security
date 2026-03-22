---
name: capa-analysis
description: Binary capability analysis using capa. Identifies what a program can do based on MITRE ATT&CK techniques. Use when analyzing malware capabilities, triaging suspicious executables, or mapping samples to ATT&CK framework.
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
---

# capa Binary Analysis

Identifies program capabilities and maps them to MITRE ATT&CK techniques.

## When to Use

- Triaging suspicious executables
- Understanding malware capabilities
- Mapping samples to ATT&CK framework
- Analyzing binary behavior without execution
- Prioritizing samples for deeper analysis

## When NOT to Use

- Pattern/signature matching (use YARA)
- String extraction (use FLOSS)
- Memory analysis (use HollowsHunter)
- Dynamic analysis (use sandbox)

## Tool Location

```
tools/capa/capa.exe
```

## Quick Start

```bash
# Basic analysis
tools/capa/capa.exe suspicious.exe

# JSON output for parsing
tools/capa/capa.exe -j suspicious.exe > results.json

# Verbose with rule matches
tools/capa/capa.exe -v suspicious.exe
```

## Output Understanding

### Capability Categories

| Category | Description |
|----------|-------------|
| **Collection** | Data gathering capabilities |
| **Command and Control** | C2 communication |
| **Defense Evasion** | Anti-analysis techniques |
| **Discovery** | System/network enumeration |
| **Execution** | Code execution methods |
| **Exfiltration** | Data theft capabilities |
| **Impact** | Destructive capabilities |
| **Persistence** | System persistence methods |
| **Privilege Escalation** | Elevation techniques |

### Sample Output

```
+------------------------+----------------------------+
| ATT&CK Tactic          | ATT&CK Technique           |
|------------------------+----------------------------|
| DEFENSE EVASION        | Obfuscated Files [T1027]   |
| DISCOVERY              | System Info Discovery      |
| EXECUTION              | Shared Modules [T1129]     |
| PERSISTENCE            | Registry Run Keys [T1547]  |
+------------------------+----------------------------+

+------------------------+----------------------------+
| MBC Objective          | MBC Behavior               |
|------------------------+----------------------------|
| ANTI-BEHAVIORAL ANALYSIS| Debugger Detection        |
| FILE SYSTEM            | Create Directory           |
| PROCESS                | Create Process             |
+------------------------+----------------------------+

+------------------------+----------------------------+
| Capability             | Namespace                  |
|------------------------+----------------------------|
| check for debugger     | anti-analysis/anti-debug   |
| create mutex           | host-interaction/mutex     |
| write file             | host-interaction/file-sys  |
+------------------------+----------------------------+
```

## Analysis Options

### Output Formats

```bash
# Default text
tools/capa/capa.exe sample.exe

# JSON (for scripting)
tools/capa/capa.exe -j sample.exe > capa_results.json

# Verbose (shows matching rules)
tools/capa/capa.exe -v sample.exe

# Very verbose (shows rule details)
tools/capa/capa.exe -vv sample.exe
```

### Filtering Results

```bash
# Only ATT&CK techniques
tools/capa/capa.exe -t sample.exe

# Filter by ATT&CK tactic
tools/capa/capa.exe sample.exe | grep -A 10 "DEFENSE EVASION"

# JSON with jq filtering
tools/capa/capa.exe -j sample.exe | jq '.rules | keys'
```

### Backend Selection

```bash
# Use specific backend
tools/capa/capa.exe -b viv sample.exe    # Vivisect (default)
tools/capa/capa.exe -b pefile sample.exe # PE-only analysis (faster)
```

## Interpreting Capabilities

### High-Priority Capabilities

**Immediate Concern:**
- `encrypt data using AES/RC4/XOR` → Ransomware potential
- `create TCP socket` + `receive data` → C2 communication
- `inject code into process` → Process injection
- `bypass UAC` → Privilege escalation attempt
- `delete shadow copies` → Ransomware indicator

**Suspicious Combinations:**
- Anti-debug + process injection = Evasive malware
- Registry persistence + scheduled task = Persistent threat
- Keylogging + screenshot + C2 = Spyware

### Mapping to ATT&CK

capa automatically maps to ATT&CK. Use the technique IDs for:
- Threat intel correlation
- Detection rule creation
- Incident response playbooks
- Report writing

```bash
# Extract ATT&CK techniques
tools/capa/capa.exe -j sample.exe | jq '.attack'
```

## Batch Analysis

### Multiple Files

```bash
# Analyze directory
for file in samples/*.exe; do
    echo "=== $file ==="
    tools/capa/capa.exe "$file" 2>/dev/null
done

# JSON output per file
for file in samples/*.exe; do
    tools/capa/capa.exe -j "$file" > "${file%.exe}_capa.json"
done
```

### Summarize Capabilities

```bash
# Quick capability extraction
tools/capa/capa.exe -j sample.exe | jq -r '.rules | keys[]'
```

## Integration with Other Tools

### With YARA

```bash
# capa for capability, YARA for detection
tools/capa/capa.exe sample.exe           # What can it do?
tools/yara/yara64.exe rules/ sample.exe  # What family is it?
```

### With FLOSS

```bash
# FLOSS for strings, capa for behavior
tools/floss/floss.exe sample.exe > strings.txt
tools/capa/capa.exe sample.exe > capabilities.txt
```

### Triage Workflow

```bash
# Quick triage pipeline
echo "=== capa capabilities ==="
tools/capa/capa.exe -q sample.exe

echo "=== Suspicious strings ==="
tools/floss/floss.exe --only=decoded sample.exe | head -20

echo "=== YARA matches ==="
tools/yara/yara64.exe rules/ sample.exe
```

## Limitations

- **Static analysis only**: Won't detect runtime-generated behavior
- **Packed samples**: May miss capabilities in packed/encrypted code
- **Custom packers**: Unpack first for best results
- **Shellcode**: Use `-f sc32` or `-f sc64` for raw shellcode

## Tips

1. **Unpack first** if sample is packed (UPX, custom)
2. **Check entropy** - high entropy sections may be encrypted
3. **Cross-reference** with FLOSS strings for context
4. **Note "anti-analysis"** capabilities - indicates sophistication
5. **Track ATT&CK IDs** for threat intel correlation

## Common Findings and Meanings

| Finding | Likely Behavior |
|---------|-----------------|
| check for debugger | Evasive, anti-analysis |
| create mutex | Instance control, may indicate RAT |
| query registry | Recon or persistence check |
| create service | Persistence mechanism |
| inject thread | Process injection for stealth |
| encrypt data | Ransomware or data protection |
| HTTP communication | C2 or data exfil |
| capture screenshot | Spyware capability |
| log keystrokes | Credential theft |
