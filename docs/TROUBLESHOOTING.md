# Troubleshooting Guide

## Tool Not Found

If a tool doesn't run:

1. **Check the tools folder exists**
   ```bash
   ls tools/
   ```

2. **Verify the specific tool is installed**
   ```bash
   ls tools/nmap/
   ls tools/nuclei/
   ```

3. **Run the setup script** if tools are missing
   ```bash
   ./scripts/download-tools.ps1
   ```

4. **Use alternative approaches** if a tool isn't available
   - No nmap? Use PowerShell: `Test-NetConnection -Port 80 target`
   - No nuclei? Use manual checks or ZAP

## Permission Denied

If scanning fails due to permissions:

1. **Check if admin/root is needed**
   - Network scanning often requires elevated privileges
   - Run terminal as Administrator on Windows

2. **Try alternative scan types**
   - TCP connect scan instead of SYN scan
   - Higher ports that don't require privileged access

3. **Document the limitation** in your findings
   - Note what couldn't be tested due to permissions

## Target Unreachable

If the target doesn't respond:

1. **Verify network connectivity**
   ```bash
   ping target
   tracert target
   ```

2. **Check firewall rules**
   - Is your source IP allowlisted?
   - Is VPN connected (if required)?

3. **Try different scan techniques**
   - Different ports
   - UDP instead of TCP
   - ICMP disabled? Try TCP ping

4. **Document for the report**
   - Record what was attempted
   - Note connectivity issues as limitations

## SQLMap Issues

SQLMap is a Python script, not a standalone executable:

```bash
# Correct way to run SQLMap
python tools/sqlmap/sqlmap.py -u "https://target.com/page?id=1"

# Or if Python is in PATH
python -m sqlmap -u "https://target.com/page?id=1"
```

## Drive Letter Problems

The USB drive letter changes between PCs. Never hardcode paths.

**Wrong:**
```bash
E:\tools\nmap\nmap.exe
```

**Right:**
```bash
# Use relative paths from USB root
./tools/nmap/nmap.exe

# Or just the tool name (tools are in PATH)
nmap -sV target
```

## Java/ZAP Not Starting

ZAP requires Java. Check Java is available:

```bash
java -version
```

If not found, verify the Java runtime path in `start-claude.sh`.

## Engagement Folder Not Found

If Claude can't find the engagement:

1. Check the `engagements/` folder exists
2. Verify folder naming matches `{ClientName}-{YYYY-MM}/`
3. Ensure `engagement.json` exists in the folder

## Report Template Missing

Report templates are in `templates/reports/`. Available templates:

- `executive-summary.md`
- `technical-report.md`
- `vulnerability-assessment-report.md`
- `incident-response-report.md`
- `forensic-analysis-report.md`

If a template is missing, check if the templates folder was included on the USB.

---

*ClaudeStick Security Edition NVMe — Troubleshooting Guide v1.0*
