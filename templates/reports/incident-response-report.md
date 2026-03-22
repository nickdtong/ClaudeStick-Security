# Incident Response Report

---

**CONFIDENTIAL — DISTRIBUTION LIMITED TO AUTHORIZED PERSONNEL**

**ATTORNEY-CLIENT PRIVILEGE MAY APPLY — DO NOT DISTRIBUTE WITHOUT LEGAL REVIEW**

---

## Document Information

| Field | Value |
|-------|-------|
| **Report Title** | Cybersecurity Incident Report |
| **Client** | {CLIENT_NAME} |
| **Engagement ID** | {ENGAGEMENT_ID} |
| **Incident Date** | {INCIDENT_DATE} |
| **Report Date** | {REPORT_DATE} |
| **Report Version** | 1.0 |
| **Classification** | Confidential |

### Prepared By

| Role | Name | Contact |
|------|------|---------|
| Incident Responder | {RESPONDER_NAME} | {RESPONDER_EMAIL} |

### Prepared For

| Role | Name | Contact |
|------|------|---------|
| Primary Contact | {CLIENT_CONTACT} | {CLIENT_EMAIL} |
| Legal Counsel | {LEGAL_CONTACT} | {LEGAL_EMAIL} |

---

## Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | {REPORT_DATE} | {RESPONDER_NAME} | Initial release |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Incident Overview](#2-incident-overview)
3. [Timeline of Events](#3-timeline-of-events)
4. [Affected Systems and Data](#4-affected-systems-and-data)
5. [Technical Analysis](#5-technical-analysis)
6. [Containment Actions](#6-containment-actions)
7. [Eradication and Recovery](#7-eradication-and-recovery)
8. [Impact Assessment](#8-impact-assessment)
9. [Indicators of Compromise](#9-indicators-of-compromise)
10. [Root Cause Analysis](#10-root-cause-analysis)
11. [Recommendations](#11-recommendations)
12. [Lessons Learned](#12-lessons-learned)
13. [Appendices](#appendices)

---

## 1. Executive Summary

### Incident Summary

{2-3 paragraphs written for a non-technical audience. What happened, when, what was affected, what was done about it, and what the current status is. No jargon.}

### Key Facts

| Attribute | Value |
|-----------|-------|
| **Incident Type** | {Ransomware / Data Breach / Unauthorized Access / Malware / BEC / Insider Threat / DDoS / Other} |
| **Severity** | {Critical / High / Medium / Low} |
| **Date Detected** | {YYYY-MM-DD HH:MM UTC} |
| **Date Contained** | {YYYY-MM-DD HH:MM UTC} |
| **Date Eradicated** | {YYYY-MM-DD HH:MM UTC} |
| **Current Status** | {Active / Contained / Eradicated / Recovered / Closed} |
| **Systems Affected** | {COUNT} |
| **Users Affected** | {COUNT} |
| **Data Exposed** | {Yes/No — type of data if yes} |
| **Law Enforcement Notified** | {Yes/No — agency if yes} |

### Actions Taken

1. {Key action 1 — e.g., "Isolated affected systems from the network"}
2. {Key action 2 — e.g., "Preserved forensic evidence from 3 servers"}
3. {Key action 3 — e.g., "Reset credentials for all affected accounts"}

---

## 2. Incident Overview

### Detection

{How was the incident discovered? Who reported it? What triggered the alert?}

| Detection Detail | Value |
|-----------------|-------|
| **Detected By** | {Person/system/tool that detected the incident} |
| **Detection Method** | {Alert, user report, third-party notification, routine monitoring, etc.} |
| **Initial Report Time** | {YYYY-MM-DD HH:MM UTC} |
| **Initial Indicators** | {What was first observed — e.g., "Unusual outbound traffic to known C2 IP"} |

### Classification

| Attribute | Value |
|-----------|-------|
| **Incident Category** | {Per NIST: Unauthorized Access, Denial of Service, Malicious Code, Improper Usage, etc.} |
| **Threat Vector** | {Email, Web, Removable Media, Impersonation, Attrition, Loss/Theft, Other} |
| **Threat Actor Type** | {External / Insider / Partner / Unknown} |
| **Sophistication** | {Low / Medium / High / Advanced} |

### Scope

{Brief description of the scope of the incident — how many systems, networks, users, data types were involved. Was it localized or did it spread?}

---

## 3. Timeline of Events

{Chronological timeline of the incident from earliest known attacker activity through detection, response, and recovery. Use UTC timestamps. This is the backbone of the report.}

| Date/Time (UTC) | Event | Source | Notes |
|-----------------|-------|--------|-------|
| {YYYY-MM-DD HH:MM} | {Earliest known attacker activity} | {Log source} | {Details} |
| {YYYY-MM-DD HH:MM} | {Malware deployed / access gained} | {Log source} | {Details} |
| {YYYY-MM-DD HH:MM} | {Lateral movement observed} | {Log source} | {Details} |
| {YYYY-MM-DD HH:MM} | {Data access / exfiltration} | {Log source} | {Details} |
| {YYYY-MM-DD HH:MM} | {Incident detected} | {Alert/report} | {Details} |
| {YYYY-MM-DD HH:MM} | {IR team engaged} | {Communication} | {Details} |
| {YYYY-MM-DD HH:MM} | {Containment action taken} | {Responder} | {Details} |
| {YYYY-MM-DD HH:MM} | {Eradication completed} | {Responder} | {Details} |
| {YYYY-MM-DD HH:MM} | {Recovery / systems restored} | {Responder} | {Details} |

### Dwell Time Analysis

| Metric | Value |
|--------|-------|
| **Estimated Initial Compromise** | {Date/Time} |
| **Detection** | {Date/Time} |
| **Dwell Time** | {X days/hours between compromise and detection} |
| **Time to Containment** | {X hours from detection to containment} |
| **Time to Eradication** | {X hours from detection to eradication} |
| **Total Incident Duration** | {X days from first compromise to full recovery} |

---

## 4. Affected Systems and Data

### Affected Systems

| Hostname/IP | OS | Role | Impact | Current Status |
|-------------|-----|------|--------|----------------|
| {HOST_1} | {OS} | {Server/Workstation/etc.} | {Compromised/Infected/Accessed} | {Isolated/Rebuilt/Restored/Online} |
| {HOST_2} | {OS} | {Role} | {Impact} | {Status} |

### Affected Accounts

| Account | Type | Impact |
|---------|------|--------|
| {ACCOUNT_1} | {Domain Admin / User / Service} | {Compromised / Credential Stolen / Locked Out} |

### Affected Data

| Data Type | Classification | Volume | Exposure |
|-----------|---------------|--------|----------|
| {e.g., Customer PII} | {Confidential/Internal/Public} | {Record count or size} | {Accessed / Exfiltrated / Encrypted / Unknown} |

### Regulatory Implications

{Does the data exposure trigger any notification requirements?}

| Regulation | Applies | Notification Required | Deadline |
|-----------|---------|----------------------|----------|
| HIPAA | {Yes/No} | {Yes/No} | {60 days from discovery} |
| PCI-DSS | {Yes/No} | {Yes/No} | {Immediate} |
| GDPR | {Yes/No} | {Yes/No} | {72 hours} |
| State Breach Laws | {Yes/No} | {Yes/No} | {Varies by state} |
| CMMC | {Yes/No} | {Yes/No} | {72 hours} |

---

## 5. Technical Analysis

### Attack Vector

{How did the attacker gain initial access? Describe the specific technique, exploit, or social engineering used.}

### Malware Analysis

{If malware was involved, describe it. Include type, capabilities, persistence mechanisms, C2 communication methods.}

| Attribute | Value |
|-----------|-------|
| **Malware Name/Family** | {Known name or "Unknown"} |
| **File Name(s)** | {Filename(s)} |
| **File Hash (SHA-256)** | {Hash} |
| **File Size** | {Size} |
| **Capabilities** | {What it does — RAT, ransomware, keylogger, etc.} |
| **Persistence Mechanism** | {Registry key, scheduled task, service, etc.} |
| **C2 Communication** | {Protocol, destination, frequency} |

### Tools Used by Attacker

| Tool | Purpose | Evidence |
|------|---------|----------|
| {Tool name or "Custom"} | {What it was used for} | {Where evidence was found} |

### Lateral Movement

{Describe how the attacker moved within the environment. Which systems were pivoted through? What credentials or techniques were used?}

### Data Access / Exfiltration

{What data was accessed? Was exfiltration confirmed or suspected? What evidence supports this?}

### MITRE ATT&CK Mapping

| Tactic | Technique ID | Technique Name | Evidence |
|--------|-------------|----------------|----------|
| Initial Access | {T1566} | {Phishing} | {Phishing email recovered from user mailbox} |
| Execution | {T1059} | {Command and Scripting Interpreter} | {PowerShell commands in event logs} |
| Persistence | {T1053} | {Scheduled Task} | {Malicious scheduled task found} |
| Privilege Escalation | {T1068} | {Exploitation for Privilege Escalation} | {Evidence} |
| Defense Evasion | {T1070} | {Indicator Removal} | {Evidence} |
| Credential Access | {T1003} | {OS Credential Dumping} | {Evidence} |
| Lateral Movement | {T1021} | {Remote Services} | {Evidence} |
| Collection | {T1005} | {Data from Local System} | {Evidence} |
| Exfiltration | {T1041} | {Exfiltration Over C2 Channel} | {Evidence} |

---

## 6. Containment Actions

### Immediate Containment

| Action | Time (UTC) | Performed By | Result |
|--------|-----------|--------------|--------|
| {e.g., "Isolated server from network"} | {Time} | {Who} | {Outcome} |
| {e.g., "Blocked C2 IP at firewall"} | {Time} | {Who} | {Outcome} |
| {e.g., "Disabled compromised accounts"} | {Time} | {Who} | {Outcome} |

### Evidence Preservation

| Evidence Type | Source | Hash (SHA-256) | Storage Location |
|--------------|--------|----------------|------------------|
| {Disk image} | {Host} | {Hash} | {Location} |
| {Memory dump} | {Host} | {Hash} | {Location} |
| {Log export} | {Source} | {Hash} | {Location} |
| {Network capture} | {Interface} | {Hash} | {Location} |

### Containment Effectiveness

{Was containment successful? Did the attacker attempt to re-establish access after containment? Were there any gaps?}

---

## 7. Eradication and Recovery

### Eradication Steps

| Step | System | Action | Verification |
|------|--------|--------|-------------|
| 1 | {Host/System} | {Action taken — e.g., "Removed malware, deleted persistence mechanisms"} | {How verified} |
| 2 | {Host/System} | {Action taken — e.g., "Rebuilt system from clean image"} | {How verified} |
| 3 | {Environment} | {Action taken — e.g., "Reset all domain admin passwords"} | {How verified} |

### Recovery Steps

| Step | System | Action | Status |
|------|--------|--------|--------|
| 1 | {Host/System} | {Restored from backup dated {DATE}} | {Complete/In Progress} |
| 2 | {Service} | {Restarted and verified operation} | {Complete/In Progress} |
| 3 | {Network} | {Restored normal network connectivity} | {Complete/In Progress} |

### Post-Recovery Monitoring

{Describe enhanced monitoring put in place after recovery to detect any recurrence.}

- {Monitoring measure 1}
- {Monitoring measure 2}
- {Monitoring measure 3}

---

## 8. Impact Assessment

### Business Impact

| Category | Impact | Details |
|----------|--------|---------|
| **Operational** | {None / Low / Medium / High / Critical} | {Systems down, business processes affected} |
| **Financial** | {Estimated cost} | {Direct costs, lost revenue, recovery costs} |
| **Reputational** | {None / Low / Medium / High} | {Public awareness, customer impact} |
| **Legal/Regulatory** | {None / Low / Medium / High} | {Notification requirements, potential fines} |
| **Data Loss** | {None / Low / Medium / High} | {Type and volume of data compromised} |

### Downtime

| System/Service | Downtime Start | Downtime End | Total Duration |
|---------------|----------------|--------------|----------------|
| {System} | {Time} | {Time} | {Duration} |

---

## 9. Indicators of Compromise (IOCs)

### Network IOCs

| Type | Value | Context |
|------|-------|---------|
| IP Address | {IP} | {C2 server / Exfiltration destination} |
| Domain | {domain.com} | {Phishing / C2 / Staging} |
| URL | {Full URL} | {Malware delivery / C2 beacon} |

### Host IOCs

| Type | Value | Context |
|------|-------|---------|
| File Hash (SHA-256) | {Hash} | {Malware / Tool} |
| File Path | {Path} | {Malware location / Staging directory} |
| Registry Key | {Key} | {Persistence mechanism} |
| Scheduled Task | {Name} | {Persistence mechanism} |
| Service | {Name} | {Malicious service installed} |

### Email IOCs

| Type | Value | Context |
|------|-------|---------|
| Sender Address | {email} | {Phishing source} |
| Subject Line | {subject} | {Phishing campaign} |
| Attachment Hash | {hash} | {Malicious attachment} |

### YARA Rules

{If custom YARA rules were created during investigation, include them here or reference the file.}

```yara
rule {RULE_NAME} {
    meta:
        description = "{Description}"
        date = "{Date}"
        reference = "{Engagement ID}"
    strings:
        {STRING_DEFINITIONS}
    condition:
        {CONDITION}
}
```

---

## 10. Root Cause Analysis

### Primary Cause

{What was the root cause of the incident? Be specific. e.g., "Unpatched VPN appliance (CVE-XXXX-XXXXX) allowed unauthenticated remote code execution."}

### Contributing Factors

1. {Contributing factor 1 — e.g., "Patch for CVE was available for 90 days but not applied"}
2. {Contributing factor 2 — e.g., "No network segmentation between DMZ and internal network"}
3. {Contributing factor 3 — e.g., "MFA not enforced on VPN access"}
4. {Contributing factor 4 — e.g., "No endpoint detection on affected servers"}

### Detection Gaps

{Why wasn't this detected sooner? What monitoring or controls could have caught it earlier?}

---

## 11. Recommendations

### Immediate (0-30 Days)

| # | Recommendation | Addresses |
|---|---------------|-----------|
| 1 | {Specific recommendation} | {Root cause or contributing factor it addresses} |
| 2 | {Specific recommendation} | {What it addresses} |
| 3 | {Specific recommendation} | {What it addresses} |

### Short-Term (1-3 Months)

| # | Recommendation | Addresses |
|---|---------------|-----------|
| 1 | {Specific recommendation} | {What it addresses} |
| 2 | {Specific recommendation} | {What it addresses} |

### Long-Term (3-12 Months)

| # | Recommendation | Addresses |
|---|---------------|-----------|
| 1 | {Strategic recommendation — e.g., "Implement EDR across all endpoints"} | {What it addresses} |
| 2 | {Strategic recommendation — e.g., "Establish SOC monitoring capability"} | {What it addresses} |

---

## 12. Lessons Learned

### What Worked Well

- {e.g., "Incident was detected within 2 hours of initial alert"}
- {e.g., "Backup systems were current and recovery was straightforward"}
- {e.g., "Communication with executive team was timely and effective"}

### What Needs Improvement

- {e.g., "No runbook existed for this incident type, causing delays"}
- {e.g., "Log retention was insufficient — only 7 days available"}
- {e.g., "Forensic tools were not readily available, delaying evidence collection"}

### Process Improvements

| Area | Current State | Recommended State |
|------|--------------|-------------------|
| {Detection} | {Current capability} | {Target capability} |
| {Response Time} | {Current metric} | {Target metric} |
| {Communication} | {Current process} | {Target process} |
| {Documentation} | {Current state} | {Target state} |

---

## Appendices

### Appendix A: Evidence Inventory

| Evidence ID | Type | Source | Hash (SHA-256) | Collected By | Date | Storage |
|------------|------|--------|----------------|-------------|------|---------|
| E-001 | {Disk Image} | {Host} | {Hash} | {Name} | {Date} | {Location} |
| E-002 | {Memory Dump} | {Host} | {Hash} | {Name} | {Date} | {Location} |

### Appendix B: Tool Output

{Reference tool output files stored in `tools-output/` directory.}

| Tool | Target | Output File |
|------|--------|-------------|
| osquery | {Host} | `tools-output/osquery_{host}_{timestamp}.json` |
| Velociraptor | {Host} | `tools-output/velociraptor_{host}_{timestamp}.zip` |
| tshark | {Interface} | `tools-output/capture_{timestamp}.pcapng` |
| YARA | {Directory} | `tools-output/yara_scan_{timestamp}.txt` |
| capa | {File} | `tools-output/capa_{file}_{timestamp}.txt` |

### Appendix C: Communication Log

| Date/Time | From | To | Channel | Summary |
|-----------|------|-----|---------|---------|
| {Time} | {Name} | {Name} | {Email/Phone/Slack} | {Brief summary of communication} |

### Appendix D: Glossary

| Term | Definition |
|------|------------|
| C2 | Command and Control — attacker infrastructure used to manage compromised systems |
| Dwell Time | Duration between initial compromise and detection |
| IOC | Indicator of Compromise — forensic artifact indicating malicious activity |
| Lateral Movement | Attacker technique of moving between systems within a network |
| TTPs | Tactics, Techniques, and Procedures used by threat actors |

---

## Document End

**Report Prepared By**: Forgeborn
**AI Assistant**: Claude (Anthropic)
**Generated**: {GENERATION_DATE}

---

*This document contains confidential information and may be subject to attorney-client privilege. Distribution should be limited to authorized personnel only. Unauthorized disclosure may result in legal action.*
