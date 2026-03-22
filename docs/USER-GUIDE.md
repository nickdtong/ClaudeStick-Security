# ClaudeStick Security Edition - User Guide

## Welcome

ClaudeStick Security Edition is a portable, professional-grade security assessment toolkit. This guide covers everything you need to conduct security engagements effectively.

---

## Table of Contents

1. [Getting Started](#getting-started)
2. [Understanding the Interface](#understanding-the-interface)
3. [Running Engagements](#running-engagements)
4. [Using Security Tools](#using-security-tools)
5. [Documenting Findings](#documenting-findings)
6. [Generating Reports](#generating-reports)
7. [Best Practices](#best-practices)
8. [Tool Reference](#tool-reference)

---

## Getting Started

### System Requirements

- Windows 10/11 (64-bit)
- 8GB RAM minimum (16GB recommended)
- USB 3.0+ port (for NVMe speeds)
- Internet connection (for Claude API, unless offline mode)
- Administrator rights (for some tools)

### First Launch

1. **Plug in your ClaudeStick NVMe drive**
2. **Open the drive in File Explorer**
3. **Double-click `ClaudeStick.exe`**

The terminal launches in a Git Bash environment with all tools in PATH.

### Authentication

**Claude Pro/Max Subscription**:
- Best for heavy users
- Unlimited usage during subscription
- Sign in through browser when prompted

**API Key**:
- Pay-as-you-go pricing
- Get key from console.anthropic.com
- Enter when prompted

### Verifying Installation

After launching, verify everything works:

```
Check that all tools are installed and working
```

Claude will test each tool and report status.

---

## Understanding the Interface

### The Terminal

ClaudeStick runs in a terminal interface. You communicate with Claude by typing naturally.

**Good inputs**:
- "Scan 10.0.0.1 for vulnerabilities"
- "I found an SQL injection on the login page"
- "Generate the final report"

**The terminal can also run commands directly**:
```bash
# Run Nmap directly
nmap -sS -sV 192.168.1.1

# Run Nuclei directly
nuclei -u https://target.com -severity high
```

### Working Directory

Your default working directory is the ClaudeStick root. Engagement data goes to `engagements/`.

### File Locations

| Content | Location |
|---------|----------|
| Your engagements | `engagements/` |
| Templates | `templates/` |
| Tools | `tools/` |
| Documentation | `docs/` |
| Configuration | `config/` |

---

## Running Engagements

### Starting an Engagement

Tell Claude you're starting work:

```
I'm starting a new external penetration test for Acme Corporation
```

Claude will ask for:
- Client details (name, contact, address)
- Scope (IPs, domains, exclusions)
- Dates (start, end)
- Authorization status
- Special considerations

### Engagement Types

| Type | Use When |
|------|----------|
| External Pentest | Testing from the internet |
| Internal Pentest | Testing from inside the network |
| Web App Assessment | Testing web applications |
| Vulnerability Assessment | Identifying vulns without exploitation |
| Incident Response | Responding to security incidents |
| Forensic Analysis | Investigating compromises |
| Compliance Audit | Checking against standards (PCI, HIPAA) |

### Engagement Workflow

Every engagement follows phases:

1. **Reconnaissance** - Discover and map targets
2. **Scanning** - Identify vulnerabilities
3. **Exploitation** (if authorized) - Validate findings
4. **Analysis** - Assess risk and impact
5. **Reporting** - Deliver findings

Claude tracks your progress through each phase.

### Switching Engagements

If you have multiple active engagements:

```
Switch to the Acme Corp engagement
```

```
Show me all active engagements
```

### Closing an Engagement

When finished:

```
Close the current engagement and generate final deliverables
```

Claude will:
- Generate all reports
- Summarize findings
- Archive engagement data

---

## Using Security Tools

### Reconnaissance

**Network Discovery**:
```
Discover all hosts on 192.168.1.0/24
```

**Port Scanning**:
```
Run a full port scan on 10.0.0.5
```

**Service Enumeration**:
```
Enumerate services on the open ports
```

### Vulnerability Scanning

**Full Vulnerability Scan**:
```
Run a comprehensive vulnerability scan on target.com
```

**Targeted CVE Scan**:
```
Check for critical CVEs on 192.168.1.100
```

**Web Application Scan**:
```
Scan https://app.target.com for OWASP Top 10 vulnerabilities
```

### Web Application Testing

**SQL Injection**:
```
Test the id parameter on this page for SQL injection
```

**XSS Testing**:
```
Check for cross-site scripting on the search form
```

**Authentication Testing**:
```
Test the login form for authentication vulnerabilities
```

### Incident Response

**System Analysis**:
```
Analyze this system for signs of compromise
```

**Malware Hunting**:
```
Check for persistence mechanisms on this Windows host
```

**Network Analysis**:
```
Analyze this packet capture for suspicious activity
```

### Detection Engineering

**Create Detection Rule**:
```
Create a Sigma rule to detect this attack pattern
```

**Convert for SIEM**:
```
Convert this Sigma rule to Splunk format
```

---

## Documenting Findings

### Real-Time Documentation

Document findings as you discover them:

```
I found an SQL injection vulnerability. The login page at
https://app.target.com/login has a vulnerable username parameter.
I was able to extract the database name using sqlmap.
```

Claude will:
- Create a finding record
- Assign severity based on your description
- Ask for additional details
- Store in the engagement folder

### Finding Severity

| Severity | CVSS | Criteria |
|----------|------|----------|
| Critical | 9.0-10.0 | Remote code execution, auth bypass, data breach |
| High | 7.0-8.9 | Significant data exposure, privilege escalation |
| Medium | 4.0-6.9 | Limited data exposure, requires conditions |
| Low | 0.1-3.9 | Minor impact, difficult to exploit |
| Info | N/A | Best practice recommendations |

### Adding Evidence

**Screenshots**:
Save to `engagements/[name]/evidence/` and tell Claude:
```
I have a screenshot of the SQLi proof saved as sqli-proof.png
```

**Tool Output**:
```
Here's the Nmap output showing the open ports:
[paste output]
```

**Request/Response**:
```
The vulnerable request looks like this:
POST /api/login HTTP/1.1
Host: target.com
{"username": "admin' OR '1'='1", "password": "test"}
```

### Reviewing Findings

```
Show me all findings for this engagement
```

```
Show me the critical findings
```

```
What's the finding count by severity?
```

---

## Generating Reports

### Available Reports

| Report | Purpose |
|--------|---------|
| Executive Summary | 1-2 page overview for leadership |
| Technical Report | Full detailed findings with evidence |
| Vulnerability Report | Findings-focused document |
| Remediation Plan | Prioritized fix list |

### Generating Reports

**Executive Summary**:
```
Generate an executive summary for this engagement
```

**Full Technical Report**:
```
Generate the complete technical report
```

**All Deliverables**:
```
Generate all final deliverables for this engagement
```

### Report Customization

Reports use templates from `templates/reports/`. You can:
- Modify existing templates
- Add your branding
- Change formatting
- Add/remove sections

See `docs/CUSTOMIZATION.md` for details.

### Exporting Reports

Reports are generated as Markdown. To convert:

**To PDF** (requires Pandoc):
```bash
pandoc report.md -o report.pdf
```

**To Word** (requires Pandoc):
```bash
pandoc report.md -o report.docx
```

**To HTML**:
```bash
pandoc report.md -o report.html
```

---

## Best Practices

### Authorization

**ALWAYS get written authorization before testing**

- Keep authorization letter in engagement folder
- Verify scope before each test
- Document who authorized what
- Stop if scope is unclear

### Documentation

**Document as you go**

- Don't wait until the end
- Capture evidence immediately
- Note timestamps
- Record commands used

### Evidence Handling

**Preserve evidence integrity**

- Screenshot everything important
- Save tool output
- Note exact URLs and parameters
- Record reproduction steps

### Client Communication

**Keep clients informed**

- Report critical findings immediately
- Provide regular status updates
- Clarify scope questions right away
- Document all communications

### Data Security

**Protect client data**

- Encrypt sensitive data
- Don't store unnecessary data
- Follow retention policies
- Secure your ClaudeStick

---

## Tool Reference

### Nmap
Network scanner for host discovery and port scanning.

```bash
# Quick scan
nmap -F target

# Full port scan with service detection
nmap -sS -sV -p- target

# Aggressive scan
nmap -A target

# Script scan
nmap --script vuln target
```

### Nuclei
Vulnerability scanner with 7000+ templates.

```bash
# Full scan
nuclei -u https://target

# Critical/High only
nuclei -u https://target -severity critical,high

# Specific tags
nuclei -u https://target -tags cve,owasp

# Update templates
nuclei -update-templates
```

### SQLMap
SQL injection detection and exploitation.

```bash
# Basic test
sqlmap -u "https://target/page?id=1"

# POST parameter
sqlmap -u "https://target" --data="username=test"

# Dump database
sqlmap -u "https://target/page?id=1" --dbs

# With authentication
sqlmap -u "https://target/page?id=1" --cookie="session=abc"
```

### TShark
Command-line packet analyzer.

```bash
# Capture traffic
tshark -i eth0 -w capture.pcap

# Read capture
tshark -r capture.pcap

# Filter HTTP
tshark -r capture.pcap -Y "http"

# Extract hosts
tshark -r capture.pcap -T fields -e ip.dst | sort -u
```

### osquery
System interrogation via SQL.

```bash
# Interactive mode
osqueryi

# Single query
osqueryi "SELECT * FROM processes;"

# JSON output
osqueryi --json "SELECT * FROM listening_ports;"
```

### OWASP ZAP
Web application scanner.

```bash
# Baseline scan
zap-baseline.py -t https://target

# Full scan
zap-full-scan.py -t https://target
```

### ffuf
Web fuzzer for directory/parameter discovery.

```bash
# Directory fuzzing
ffuf -u https://target/FUZZ -w wordlist.txt

# Parameter fuzzing
ffuf -u "https://target/page?FUZZ=test" -w params.txt
```

---

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+C` | Cancel current operation |
| `Ctrl+L` | Clear screen |
| `Up Arrow` | Previous command |
| `Tab` | Autocomplete |

---

## Getting Help

### In-App Help
```
What skills do I have available?
How do I use Nuclei?
Show me the incident response template
```

### Documentation
- This guide: `docs/USER-GUIDE.md`
- Quick Start: `docs/QUICK-START.md`
- Troubleshooting: `docs/TROUBLESHOOTING.md`
- Customization: `docs/CUSTOMIZATION.md`

### Support
Email: support@forgeborn.dev

---

*ClaudeStick Security Edition by Forgeborn*
*Vibe coded with Claude*
