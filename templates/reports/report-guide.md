# Report Generation Guide

## How This Works

When the user asks to generate a report, Claude should:

1. Determine the correct report template based on engagement type
2. Load all findings from the `findings/` directory
3. Load engagement metadata from `engagement.json`
4. Fill in the template with real data
5. Calculate statistics (severity counts, percentages, distributions)
6. Write the narrative sections (executive summary, risk narrative, business impact, attack narrative)
7. Generate the remediation roadmap based on severity and effort
8. Save the completed report to the `reports/` directory

---

## Which Template to Use

| Engagement Type | Primary Report | Executive Summary |
|-----------------|---------------|-------------------|
| External Penetration Test | `technical-report.md` | `executive-summary.md` |
| Internal Penetration Test | `technical-report.md` | `executive-summary.md` |
| Web Application Assessment | `technical-report.md` | `executive-summary.md` |
| Red Team Engagement | `technical-report.md` | `executive-summary.md` |
| Vulnerability Assessment | `vulnerability-assessment-report.md` | `executive-summary.md` |
| Incident Response | `incident-response-report.md` | Optional |
| Forensic Analysis | `forensic-analysis-report.md` | Optional |
| Compliance Audit | `technical-report.md` + compliance mapping | `executive-summary.md` |
| Wireless Assessment | `technical-report.md` | `executive-summary.md` |
| Cloud Security Review | `technical-report.md` | `executive-summary.md` |

**Most engagements produce two deliverables:**
1. Executive Summary (1-3 pages, for management)
2. Technical Report (full details, for the technical team)

**IR and Forensics typically produce a single combined report** since the audience is mixed.

---

## Writing Style Rules

### General
- **Write in past tense.** "The assessment identified..." not "The assessment identifies..."
- **Write as a neutral observer.** Never use first person ("I", "we", "our", "us"). Say "the assessment team" or "the analyst" if you need to reference who did something.
- **Be objective.** Stick to facts. No exaggeration, no emotional language, no assumptions about intent.
- **Be specific.** Don't say "a vulnerability was found." Say "CVE-2024-1234, an unauthenticated remote code execution vulnerability in Apache Tomcat 9.0.68, was identified on 3 servers."
- **Be prescriptive in remediation.** Don't say "patch the system." Say "upgrade Apache Tomcat to version 9.0.83 or later. Download from https://tomcat.apache.org/download-90.cgi."

### Executive Summary
- Written for non-technical readers (C-suite, board members, business managers)
- No jargon. If you must use a technical term, explain it in parentheses
- Focus on **business impact**, not technical details
- Keep it to 1-3 pages
- Lead with the most important information first
- Include positive findings — what's working, not just what's broken

### Technical Report
- Written for IT and security teams
- Full technical detail — enough for another assessor to reproduce findings
- Include evidence (command output, screenshots, request/response pairs)
- CVSS scores, CWE IDs, CVE numbers for every applicable finding
- MITRE ATT&CK mapping for pentest and red team engagements
- Attack narrative section showing how findings chain together

### IR / Forensics Reports
- May be used in legal proceedings — write accordingly
- Facts only. Never speculate without clearly labeling it as inference
- Maintain chain of custody documentation
- Include attorney-client privilege notice if legal counsel is involved
- Timeline is the backbone — every event needs a timestamp and evidence source
- Differentiate between what is confirmed (evidence exists) and what is inferred

---

## Calculating Statistics

### Severity Percentages
```
critical_pct = (critical_count / total_findings) * 100
high_pct = (high_count / total_findings) * 100
... etc.
```

### Text-Based Bar Charts
Use block characters to create simple visual bars:
```
Critical  [████████████] 12 (24%)
High      [████████] 8 (16%)
Medium    [████████████████████] 20 (40%)
Low       [████████] 8 (16%)
Info      [██] 2 (4%)
```
Scale: each █ represents ~2% (max bar width ~25 characters for 50%).

### Overall Risk Rating
Determine based on findings:
- **Critical**: Any critical findings, or 3+ high findings with exploitable chains
- **High**: High findings present, or many medium findings with cumulative risk
- **Medium**: Mostly medium findings, no easy exploitation paths
- **Low**: Only low/informational findings

### Risk Indicator Position
Position the `^` marker on the risk scale based on the overall rating:
```
  LOW         MEDIUM         HIGH         CRITICAL
   |------------|------------|------------|
   ^           <- Low rating
                ^           <- Medium rating
                             ^           <- High rating
                                          ^  <- Critical rating
```

---

## Filling in Narrative Sections

### Risk Narrative
Write 2-3 sentences that:
1. Summarize the overall security posture
2. Highlight the most significant risk
3. Provide context (comparison to previous assessment if available, general industry expectations)

**Bad**: "Several vulnerabilities were found across the network."
**Good**: "The external attack surface contained 3 critical vulnerabilities that could allow an unauthenticated attacker to gain remote access to internal systems. The most significant finding, an unpatched Apache Struts server (CVE-2024-XXXX), has a public exploit and is actively being targeted in the wild. Immediate remediation is strongly recommended."

### Business Impact Narrative
- What could an attacker **actually do** to this specific client?
- What data could they access?
- What business operations could be disrupted?
- What's the worst realistic scenario?

**Bad**: "The findings could lead to data breaches."
**Good**: "An attacker exploiting the SQL injection vulnerability on the customer portal could extract the full customer database, including names, email addresses, and encrypted passwords. Combined with the weak password policy finding, password cracking is likely to succeed for a significant portion of accounts. This would trigger breach notification requirements under state law and could expose the organization to regulatory fines."

### Attack Narrative (Technical Report only)
Tell the story chronologically:
1. What an attacker would discover during reconnaissance
2. Which finding provides initial access
3. How they could escalate privileges
4. What they could access after escalation
5. The full chain from discovery to objective

This is the most valuable section for many clients because it shows how individual findings combine into real attack scenarios.

---

## Positive Observations

**Always include positive findings.** This is not optional.

Look for:
- MFA enforcement
- Effective network segmentation
- Current patch levels on some systems
- IDS/IPS that detected testing activity
- Good TLS/SSL configurations
- Proper access controls
- Security headers on web applications
- Effective WAF rules
- Regular backup verification

If you attempted something and it was blocked by a security control, that's a positive finding.

---

## Remediation Effort Levels

| Effort | Description |
|--------|-------------|
| **Low** | Configuration change, no code changes, no downtime. Can be done by a single admin. |
| **Medium** | Patching, moderate configuration changes, brief maintenance window. May need testing. |
| **High** | Architecture changes, code rewrites, significant downtime or migration. Multi-team effort. |

---

## Compliance Framework Mapping

When the engagement requires compliance mapping, map each finding to the relevant control(s):

### Common Framework Controls

**PCI-DSS v4.0**
| Requirement | Topic |
|-------------|-------|
| 2.2 | System configuration standards |
| 4.1 | Strong cryptography for transmission |
| 6.2 | Secure software development |
| 6.4 | Web application firewall |
| 8.3 | Strong authentication |
| 11.3 | Penetration testing |
| 11.4 | Intrusion detection |

**NIST 800-53 Rev 5**
| Control Family | Topic |
|---------------|-------|
| AC | Access Control |
| AU | Audit and Accountability |
| CM | Configuration Management |
| IA | Identification and Authentication |
| SC | System and Communications Protection |
| SI | System and Information Integrity |

**HIPAA Security Rule**
| Standard | Topic |
|----------|-------|
| 164.312(a) | Access Control |
| 164.312(c) | Integrity Controls |
| 164.312(d) | Person or Entity Authentication |
| 164.312(e) | Transmission Security |

**CIS Controls v8**
| Control | Topic |
|---------|-------|
| 1 | Inventory of Enterprise Assets |
| 2 | Inventory of Software Assets |
| 3 | Data Protection |
| 4 | Secure Configuration |
| 5 | Account Management |
| 7 | Continuous Vulnerability Management |
| 8 | Audit Log Management |

---

## File Naming

| Report Type | Filename |
|-------------|----------|
| Executive Summary | `executive-summary-{YYYY-MM-DD}.md` |
| Technical Report | `technical-report-{YYYY-MM-DD}.md` |
| Vulnerability Assessment | `vuln-assessment-report-{YYYY-MM-DD}.md` |
| Incident Response | `incident-response-report-{YYYY-MM-DD}.md` |
| Forensic Analysis | `forensic-analysis-report-{YYYY-MM-DD}.md` |

Save all reports to the engagement's `reports/` directory.

---

## Quality Checklist

Before delivering a report, verify:

- [ ] All placeholder fields have been filled in (no `{PLACEHOLDER}` text remaining)
- [ ] Finding IDs are consistent between index and detailed sections
- [ ] CVSS scores match the severity labels
- [ ] Statistics add up correctly (counts, percentages)
- [ ] All evidence references point to files that exist
- [ ] Scope matches the engagement.json
- [ ] Client name and engagement ID are correct throughout
- [ ] No first-person language ("I", "we")
- [ ] Written in past tense
- [ ] Positive findings included
- [ ] Remediation is specific and actionable for each finding
- [ ] No sensitive data (real passwords, API keys) in the report unless explicitly authorized
- [ ] Confidentiality notice is present
- [ ] Compliance mapping included (if engagement requires it)
- [ ] Report date is accurate

---

*ClaudeStick Security Edition NVMe — Report Guide v1.0*
*Forgeborn*
