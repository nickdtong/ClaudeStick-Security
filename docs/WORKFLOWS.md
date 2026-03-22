# Common Security Workflows

Quick reference for common assessment workflows. For detailed procedures, see the engagement-specific templates in `templates/engagements/`.

## Quick Scan (No Formal Engagement)

When a user just wants to scan something quickly without full engagement setup:

1. **Confirm authorization** - "Do you have permission to test this target?"
2. **Run appropriate scan** - nmap, nuclei, or other tool
3. **Summarize results** - Key findings, severity, recommendations
4. **Offer to document** - "Want me to save these findings?"

## Reconnaissance Phase

Standard external recon workflow:

1. **Host discovery** - What's alive?
   ```bash
   nmap -sn 192.168.1.0/24
   ```

2. **Port scanning** - What services are running?
   ```bash
   nmap -sS -sV -p- target
   ```

3. **Service enumeration** - Version detection, banners
   ```bash
   nmap -sV -sC target
   ```

4. **Technology fingerprinting** - Web tech, frameworks
   ```bash
   nuclei -u https://target.com -t technologies/
   ```

5. **Document attack surface** - Save findings to engagement folder

## Vulnerability Assessment

Scan-based assessment (no exploitation):

1. **Run automated scans**
   ```bash
   nuclei -u https://target.com -severity critical,high,medium
   ```

2. **Web app scanning** (if applicable)
   ```bash
   zap-cli quick-scan https://target.com
   ```

3. **Manual verification** - Confirm findings are real, not false positives

4. **Risk assessment** - CVSS scoring, business context

5. **Document all findings** - Save to `findings/FINDING-XXX.json`

## Web Application Testing

OWASP-aligned web app assessment:

1. **Spider/crawl the application**
2. **Authentication testing** - Weak passwords, session management
3. **Injection testing** - SQL, XSS, command injection
   ```bash
   python tools/sqlmap/sqlmap.py -u "https://target.com/page?id=1"
   ```
4. **Business logic testing** - Authorization bypass, workflow abuse
5. **API testing** - If APIs are in scope
6. **Document with evidence** - Request/response pairs, screenshots

## Malware Triage

When investigating suspected malware:

1. **System-wide memory scan** (run as admin)
   ```bash
   hollows_hunter64.exe /hooks /shellc /iat
   ```

2. **Capability identification** on suspicious files
   ```bash
   capa.exe suspicious.exe
   ```

3. **Extract hidden strings**
   ```bash
   floss.exe suspicious.exe
   ```

4. **Pattern matching with YARA**
   ```bash
   yara64.exe rules.yar suspicious.exe
   ```

5. **Persistence checks** with osquery
   ```sql
   SELECT * FROM startup_items;
   SELECT * FROM scheduled_tasks;
   ```

6. **Generate YARA rules** from discovered IOCs

7. **Document and report** - Timeline, IOCs, affected systems

## Incident Response

Active incident handling (NIST 800-61 aligned):

1. **Gather incident details quickly**
   - What happened? When? What systems?

2. **Preserve volatile evidence**
   - Memory dumps before shutdown
   - Network connections, running processes

3. **Analyze systems** with osquery
   ```sql
   SELECT * FROM processes WHERE on_disk = 0;
   SELECT * FROM listening_ports;
   ```

4. **Capture network traffic** if needed
   ```bash
   tshark -i eth0 -w capture.pcap
   ```

5. **Build timeline** - Correlate events across sources

6. **Document everything** - Chain of custody matters

## Secret Detection

Scanning for leaked credentials:

1. **Scan git repository**
   ```bash
   gitleaks detect --source . -r report.json
   ```

2. **Scan git history**
   ```bash
   gitleaks detect --source . --log-opts="--all"
   ```

3. **Review findings** - False positives? Real secrets?

4. **Rotate compromised secrets immediately**

5. **Document for remediation tracking**

## Report Generation

Standard report workflow:

1. **Compile all findings** from `findings/` folder

2. **Calculate statistics**
   - Severity counts and percentages
   - Overall risk rating

3. **Write executive summary** (for management)
   - Business impact focus
   - No jargon

4. **Fill technical details** (for IT team)
   - Full evidence
   - CVSS, CWE, CVE references

5. **Create remediation roadmap**
   - Ordered by severity and effort
   - Specific, actionable guidance

6. **Run quality checklist** (see `report-guide.md`)

7. **Save to `reports/`**

---

*ClaudeStick Security Edition NVMe — Workflows Reference v1.0*
