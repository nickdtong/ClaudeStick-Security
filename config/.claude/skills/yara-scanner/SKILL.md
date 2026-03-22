---
name: yara-scanner
description: Pattern-matching malware detection using YARA rules. Use when scanning files for malware signatures, creating detection rules from IOCs, hunting for specific threat indicators, or analyzing suspicious executables.
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
---

# YARA Scanner

Pattern-matching malware detection using YARA rules.

## When to Use

- Scanning files for known malware patterns
- Creating custom detection rules from IOCs
- Hunting for specific threat indicators
- Analyzing suspicious executables or documents
- Bulk scanning directories for threats

## When NOT to Use

- Dynamic/behavioral analysis (use sandbox)
- Memory forensics without process dump (use HollowsHunter)
- Obfuscated string extraction (use FLOSS first)
- Binary capability analysis (use capa)

## Tool Location

```
tools/yara/yara64.exe      # Scanner
tools/yara/yarac64.exe     # Rule compiler
```

## Quick Start

### Scan with a Rule

```bash
# Scan single file
tools/yara/yara64.exe rule.yar suspicious.exe

# Scan directory recursively
tools/yara/yara64.exe -r rule.yar /path/to/scan/

# Scan with multiple rules
tools/yara/yara64.exe rules/*.yar suspicious.exe
```

### Compile Rules (Optional)

```bash
# Compile for faster scanning
tools/yara/yarac64.exe rules/*.yar compiled.yarc

# Use compiled rules
tools/yara/yara64.exe compiled.yarc suspicious.exe
```

## Writing YARA Rules

### Basic Structure

```yara
rule MalwareName {
    meta:
        description = "Detects specific malware"
        author = "Analyst"
        date = "2026-02-04"

    strings:
        $s1 = "malicious string"
        $s2 = { 4D 5A 90 00 }  // hex pattern
        $s3 = /regex[0-9]+/     // regex

    condition:
        any of them
}
```

### String Modifiers

```yara
strings:
    $a = "string" nocase          // Case insensitive
    $b = "string" wide            // UTF-16
    $c = "string" wide ascii      // Both encodings
    $d = "string" fullword        // Whole word only
    $e = { 4D 5A ?? ?? 00 }       // Wildcards in hex
    $f = { 4D 5A [2-4] 00 }       // Jump 2-4 bytes
```

### Common Conditions

```yara
condition:
    // PE file with specific strings
    uint16(0) == 0x5A4D and 2 of ($s*)

    // At least 3 of any strings
    3 of them

    // Specific combination
    $s1 and ($s2 or $s3)

    // String at specific offset
    $s1 at 0x100

    // File size limit
    filesize < 1MB and any of them
```

## Creating Rules from IOCs

### From Hash/Signature Report

Given IOCs like:
- String: "C2_SERVER=evil.com"
- Mutex: "Global\\MalwareX"
- File marker: "MWXV1"

Create rule:

```yara
rule MalwareX_IOCs {
    meta:
        description = "MalwareX indicators"
        source = "IR case 2026-001"

    strings:
        $c2 = "C2_SERVER=" ascii wide
        $mutex = "Global\\MalwareX" wide
        $marker = "MWXV1" ascii

    condition:
        uint16(0) == 0x5A4D and
        (any of ($c2, $mutex) or $marker)
}
```

### From Malware Sample

1. **Extract strings first** (use FLOSS for obfuscated):
```bash
strings suspicious.exe > strings.txt
tools/floss/floss.exe suspicious.exe > decoded_strings.txt
```

2. **Identify unique indicators**:
   - Unusual function names
   - Hardcoded IPs/domains
   - Unique error messages
   - File paths

3. **Create targeted rule** with 3-5 unique strings

## Scanning Strategies

### Full Directory Scan

```bash
# Scan with all rules, show only matches
tools/yara/yara64.exe -r rules/ /target/directory/ 2>/dev/null

# With metadata output
tools/yara/yara64.exe -r -m rules/ /target/directory/
```

### Targeted Scan

```bash
# Only executables
tools/yara/yara64.exe -r rules/ /target/**/*.exe

# Specific extensions
for ext in exe dll sys; do
    tools/yara/yara64.exe -r rules/ /target/**/*.$ext
done
```

### Performance Options

```bash
# Limit scan time per file (seconds)
tools/yara/yara64.exe -t 30 rule.yar target/

# Skip files larger than 100MB
tools/yara/yara64.exe --max-file-size=104857600 rule.yar target/

# Multi-threaded (if available)
tools/yara/yara64.exe -p 4 rule.yar target/
```

## Rule Sources

| Source | URL | Description |
|--------|-----|-------------|
| YARA-Rules | github.com/Yara-Rules/rules | Community maintained |
| Florian Roth | github.com/Neo23x0/signature-base | APT & malware rules |
| ReversingLabs | github.com/reversinglabs/reversinglabs-yara-rules | Threat intel |
| Malpedia | malpedia.caad.fkie.fraunhofer.de | Malware families |

## Output Interpretation

```
MalwareName /path/to/suspicious.exe
```

Means rule "MalwareName" matched file at path.

### Verbose Output

```bash
tools/yara/yara64.exe -s rule.yar suspicious.exe
```

Shows which strings matched:
```
MalwareName /path/to/suspicious.exe
0x1234:$s1: malicious string
0x5678:$s2: { 4D 5A 90 00 }
```

## Integration with Other Tools

### With capa
```bash
# YARA for detection, capa for capability analysis
tools/yara/yara64.exe rules/ suspicious.exe
tools/capa/capa.exe suspicious.exe
```

### With FLOSS
```bash
# Extract strings first, inform YARA rule creation
tools/floss/floss.exe suspicious.exe > strings.txt
# Create rules based on unique strings
# Then scan other files
tools/yara/yara64.exe new_rule.yar /target/
```

## Common Issues

| Issue | Solution |
|-------|----------|
| Rule syntax error | Use `yarac64.exe` to validate |
| False positives | Add more specific conditions |
| Slow scanning | Compile rules, limit file size |
| Missing matches | Check encoding (ascii/wide) |

## Best Practices

1. **Test rules** on known samples before deployment
2. **Include metadata** (author, date, description)
3. **Use specific conditions** to reduce false positives
4. **Version control** your rule files
5. **Combine with other tools** for comprehensive analysis
