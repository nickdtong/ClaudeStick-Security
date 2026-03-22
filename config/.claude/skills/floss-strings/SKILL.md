---
name: floss-strings
description: Extract obfuscated strings from malware using FLOSS. Automatically decodes encoded, encrypted, and obfuscated strings that regular 'strings' command misses. Use for malware analysis, IOC extraction, and understanding obfuscated binaries.
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
---

# FLOSS String Extraction

FireEye Labs Obfuscated String Solver - extracts hidden and encoded strings from malware.

## When to Use

- Extracting IOCs from obfuscated malware
- Finding hidden C2 addresses/domains
- Revealing decoded configuration data
- Understanding what malware does via its strings
- Supplementing static analysis

## When NOT to Use

- Plain text extraction (use regular `strings`)
- Capability analysis (use capa)
- Pattern matching (use YARA)
- Memory analysis (use HollowsHunter)

## Tool Location

```
tools/floss/floss.exe
```

## Quick Start

```bash
# Full analysis (static + decoded + stacked)
tools/floss/floss.exe suspicious.exe

# Quick mode (decoded strings only)
tools/floss/floss.exe --only decoded suspicious.exe

# Output to file
tools/floss/floss.exe suspicious.exe > strings.txt
```

## String Types

| Type | Description | Command |
|------|-------------|---------|
| **Static** | Plain ASCII/Unicode strings | Default |
| **Decoded** | XOR/Base64/custom decoded | `--only decoded` |
| **Stacked** | Stack-constructed strings | `--only stack` |

### Static Strings
Regular embedded strings (like `strings` command but better):
```
http://example.com
CreateProcess
kernel32.dll
```

### Decoded Strings
Strings that are encrypted/encoded at rest but decoded at runtime:
```
[DECODED] XOR key=0x55: evil-c2.com
[DECODED] Base64: powershell -enc ...
[DECODED] Custom: API_KEY=abc123
```

### Stacked Strings
Character-by-character string construction on stack:
```
[STACK] mov byte [esp], 'h'
        mov byte [esp+1], 't'
        mov byte [esp+2], 't'
        → "http"
```

## Analysis Options

### Output Filtering

```bash
# Only decoded strings
tools/floss/floss.exe --only decoded sample.exe

# Only stacked strings
tools/floss/floss.exe --only stack sample.exe

# Minimum string length
tools/floss/floss.exe -n 10 sample.exe

# JSON output
tools/floss/floss.exe -j sample.exe > results.json
```

### Performance

```bash
# Limit analysis time
tools/floss/floss.exe --timeout 60 sample.exe

# Skip specific analysis
tools/floss/floss.exe --no-static sample.exe
```

### Verbose Output

```bash
# Show decoding details
tools/floss/floss.exe -v sample.exe

# Very verbose (debug)
tools/floss/floss.exe -vv sample.exe
```

## Interpreting Results

### IOC Indicators

**Network IOCs:**
```
http://evil.com/beacon
192.168.1.100:4444
ftp://drop.site/exfil
```

**File System IOCs:**
```
C:\Users\Public\malware.exe
%TEMP%\config.dat
\\server\share\payload
```

**Registry IOCs:**
```
HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
HKCU\Software\MalwareConfig
```

### Credential Indicators

```
admin:password123
API_KEY=sk_live_xxx
Authorization: Bearer eyJ...
```

### Command Indicators

```
cmd.exe /c whoami
powershell -enc JAB...
net user /add backdoor
```

## Common Patterns

### XOR Encoded

```
[DECODED] Function: 0x401234
          XOR key: 0x55
          Result: "CreateRemoteThread"
```

**Meaning:** Malware hides API names with XOR to evade static analysis.

### Base64 Encoded

```
[DECODED] Function: 0x402000
          Encoding: Base64
          Result: "powershell -NoProfile -ExecutionPolicy Bypass..."
```

**Meaning:** Encoded PowerShell command for fileless execution.

### RC4/Custom Crypto

```
[DECODED] Function: 0x403000
          Algorithm: Custom
          Result: "c2.evil-domain.com"
```

**Meaning:** C2 server hidden with custom encryption.

## Workflow Integration

### Triage Pipeline

```bash
# Step 1: Extract all strings
tools/floss/floss.exe sample.exe > all_strings.txt

# Step 2: Focus on decoded (high value)
tools/floss/floss.exe --only decoded sample.exe > decoded.txt

# Step 3: Extract IOCs
grep -E "(http|https|ftp)://|[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+" decoded.txt
```

### With YARA

```bash
# Use FLOSS output to create YARA rules
tools/floss/floss.exe --only decoded sample.exe | grep -v "^\[" > unique_strings.txt

# Create rule from strings
echo 'rule Sample_IOCs {
    strings:' > rule.yar
cat unique_strings.txt | head -10 | while read line; do
    echo "        \$s$(date +%s%N) = \"$line\""
done >> rule.yar
echo '    condition:
        any of them
}' >> rule.yar
```

### With capa

```bash
# Combine capability + string analysis
echo "=== Capabilities ===" > report.txt
tools/capa/capa.exe sample.exe >> report.txt

echo -e "\n=== Decoded Strings ===" >> report.txt
tools/floss/floss.exe --only decoded sample.exe >> report.txt
```

## Batch Analysis

```bash
# Process multiple samples
for sample in samples/*.exe; do
    echo "=== $(basename $sample) ===" >> all_decoded.txt
    tools/floss/floss.exe --only decoded "$sample" 2>/dev/null >> all_decoded.txt
done

# Extract all URLs
grep -oE "https?://[^\"\' >]+" all_decoded.txt | sort -u > urls.txt

# Extract all IPs
grep -oE "\b[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b" all_decoded.txt | sort -u > ips.txt
```

## Limitations

- **Time consuming** on large files
- **False positives** in decoded strings
- **Packed samples** may yield few results
- **Custom crypto** may not be detected

## Tips

1. **Unpack first** if sample is packed
2. **Focus on decoded** strings for high-value IOCs
3. **Cross-reference** with capa capabilities
4. **Validate IOCs** before blocking
5. **Check function addresses** to understand context

## Output Example

```
FLOSS static ASCII strings
--------------------------
kernel32.dll
GetProcAddress
LoadLibraryA
VirtualAlloc

FLOSS decoded strings
---------------------
[DECODED] XOR 0x41 at 0x401234: http://c2.malware.com/beacon
[DECODED] Base64 at 0x402000: cmd.exe /c net user hacker P@ss /add
[DECODED] RC4 at 0x403000: HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run

FLOSS stacked strings
--------------------
[STACK] at 0x404000: CreateRemoteThread
[STACK] at 0x404100: NtMapViewOfSection
```
