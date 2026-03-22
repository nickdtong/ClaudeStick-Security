# ClaudeStick Security Edition - Quick Start Guide

## Welcome!

You now have the most powerful portable security toolkit available. Claude Code + professional security tools + engagement management = your new secret weapon.

**Time to first scan: ~5 minutes**

---

## Step 1: First Launch (2 minutes)

1. **Plug in your ClaudeStick NVMe drive**
2. **Open the drive in File Explorer**
3. **Double-click `ClaudeStick.bat`**

A terminal window will open. If this is your first time, you'll be asked to authenticate:

### Authentication Options

**Option A: Claude Pro/Max Subscription (Recommended)**
- Select "Sign in with Claude account"
- A browser window opens - log in with your Anthropic account
- Return to the terminal - you're authenticated!

**Option B: API Key**
- Get an API key from console.anthropic.com
- Enter it when prompted
- Pay-as-you-go pricing applies

---

## Step 2: Verify Tools (1 minute)

Once Claude is running, verify your tools are working:

```
Hey Claude, verify all security tools are working
```

Claude will check:
- Nmap
- Wireshark/TShark
- Nuclei
- SQLMap
- osquery
- And more...

---

## Step 3: Start Your First Engagement (2 minutes)

### Option A: Quick Scan (No Engagement Setup)

Just need to run a quick scan? Go for it:

```
Scan 192.168.1.1 for open ports and vulnerabilities
```

### Option B: Full Engagement (Recommended for Client Work)

For professional engagements with proper documentation:

```
I'm starting a new penetration test engagement
```

Claude will ask you:
- Client name
- Contact information
- Scope (IPs, domains, etc.)
- Engagement dates
- Any special requirements

All this info gets saved and used in your final report!

---

## Common Commands

### Reconnaissance
```
Scan the network 192.168.1.0/24 for live hosts
Run a full port scan on 10.0.0.5
Enumerate services on the target
```

### Vulnerability Scanning
```
Run a vulnerability scan on target.com
Check for critical CVEs on 192.168.1.100
Scan this web application for OWASP Top 10 issues
```

### Web Application Testing
```
Test login.target.com for SQL injection
Run a web application security scan on https://app.target.com
Check for XSS vulnerabilities on the search page
```

### Incident Response
```
I need to investigate a potentially compromised system
Analyze this packet capture for suspicious activity
Check this Windows system for persistence mechanisms
```

### Reporting
```
Show me the current engagement status
Document a new finding
Generate the final report
```

---

## Quick Reference: Skills

| Say This | Claude Uses |
|----------|-------------|
| "scan for ports" | Nmap |
| "analyze packets" | TShark/Wireshark |
| "vulnerability scan" | Nuclei |
| "SQL injection" | SQLMap |
| "investigate system" | osquery |
| "web app scan" | OWASP ZAP |
| "create detection rule" | Sigma |

---

## Folder Structure You Should Know

```
X:\                         Your ClaudeStick drive
|
+-- engagements\            Your client work goes here
|   +-- ClientName-2026\    Each engagement gets a folder
|       +-- findings\       Individual vulnerability findings
|       +-- evidence\       Screenshots, captures, proof
|       +-- reports\        Generated reports
|
+-- templates\              Pre-built templates
|   +-- engagements\        Engagement workflow templates
|   +-- reports\            Report templates
|
+-- tools\                  All portable security tools
+-- docs\                   Full documentation
```

---

## Tips for Success

### 1. Always Start with an Engagement
Even for quick jobs - it keeps everything organized and makes reporting easy.

### 2. Document As You Go
Tell Claude about findings immediately:
```
I found an SQL injection on the login page, parameter 'username'
```

### 3. Let Claude Generate Reports
At the end of your engagement:
```
Generate the final report for this engagement
```

### 4. Customize Your Templates
Templates are in `templates/` - edit them to match your branding and style.

### 5. Back Up Your Engagements
Client data is valuable. Periodically back up your `engagements/` folder.

---

## Getting Help

### In Claude
```
What security skills do I have available?
How do I use the Nuclei scanner?
Show me the engagement template for incident response
```

### Documentation
- `docs/USER-GUIDE.md` - Full user manual
- `docs/TOOL-REFERENCE.md` - Every tool explained
- `docs/ENGAGEMENT-GUIDE.md` - Running professional engagements
- `docs/CUSTOMIZATION.md` - Making it yours

### Troubleshooting
- `docs/TROUBLESHOOTING.md` - Common issues and fixes

---

## Note: Live Packet Capture (Npcap)

Most security tools work out of the box. However, **live packet capture** (sniffing traffic off the wire) requires Npcap, a Windows kernel driver that can't run from USB alone.

**Reading .pcap files works with zero setup** - no Npcap needed. This covers most forensic analysis.

For live capture, you have two options:

1. **Quick install (5 seconds):** Run `tools\nmap\nmap-7.92\npcap-1.50.exe` as admin on the host PC. One-click install, works instantly. Both Nmap and Wireshark/tshark share it.
2. **Already there:** Most IT/security workstations already have Npcap installed. If so, everything just works.

Npcap stays on the host PC after install. If you want to remove it later, use Windows Add/Remove Programs.

---

## Legal Reminder

**IMPORTANT**: Only use these tools on systems you have written authorization to test.

Unauthorized scanning/testing is illegal in most jurisdictions. Always:
1. Get written authorization before testing
2. Stay within the defined scope
3. Document everything
4. Handle client data responsibly

---

## Ready?

Let's go. Launch ClaudeStick and tell Claude:

```
I'm ready to start my first security engagement
```

Welcome to the future of security testing.

---

*ClaudeStick Security Edition by Forgeborn*
*Vibe coded with Claude*
