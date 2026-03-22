# ClaudeStick Security Edition - Customization Guide

## Overview

Everything in ClaudeStick is designed to be customized. Your branding, your templates, your workflows. This guide shows you how.

---

## Table of Contents

1. [Branding & Identity](#branding--identity)
2. [Report Templates](#report-templates)
3. [Engagement Templates](#engagement-templates)
4. [Tool Configurations](#tool-configurations)
5. [Adding New Skills](#adding-new-skills)
6. [Wordlists](#wordlists)
7. [Creating Custom Workflows](#creating-custom-workflows)

---

## Branding & Identity

### Company Information

Edit `config/company.json` to set your company details:

```json
{
  "company_name": "Your Security Company",
  "company_tagline": "Your Tagline Here",
  "address": {
    "street": "123 Security Lane",
    "city": "Cybertown",
    "state": "ST",
    "zip": "12345",
    "country": "USA"
  },
  "contact": {
    "email": "contact@yourcompany.com",
    "phone": "(555) 123-4567",
    "website": "https://yourcompany.com"
  },
  "branding": {
    "primary_color": "#1a1a2e",
    "accent_color": "#e94560"
  }
}
```

This information will be used in:
- Report headers and footers
- Client communications
- Generated documents

### Logo

Place your logo in `config/branding/`:
- `logo.png` - Full logo (recommended: 400x100px)
- `logo-icon.png` - Square icon (recommended: 64x64px)
- `logo-dark.png` - For dark backgrounds

---

## Report Templates

### Template Location
All report templates are in `templates/reports/`

### Template Variables

Use these placeholders in your templates - Claude will replace them:

**Client Information**:
- `{CLIENT_NAME}` - Client company name
- `{CLIENT_CONTACT}` - Primary contact name
- `{CLIENT_EMAIL}` - Contact email
- `{CLIENT_ADDRESS}` - Full address

**Engagement Information**:
- `{ENGAGEMENT_ID}` - Unique engagement ID
- `{ENGAGEMENT_TYPE}` - Type of assessment
- `{START_DATE}` - Engagement start date
- `{END_DATE}` - Engagement end date
- `{REPORT_DATE}` - Report generation date

**Findings Statistics**:
- `{TOTAL_FINDINGS}` - Total finding count
- `{CRITICAL_COUNT}` - Critical findings
- `{HIGH_COUNT}` - High findings
- `{MEDIUM_COUNT}` - Medium findings
- `{LOW_COUNT}` - Low findings
- `{INFO_COUNT}` - Informational findings
- `{CRITICAL_PCT}` - Critical percentage
- `{HIGH_PCT}` - High percentage
- etc.

**Assessor Information**:
- `{ASSESSOR_NAME}` - Your name
- `{ASSESSOR_EMAIL}` - Your email
- `{ASSESSOR_CERTS}` - Your certifications

### Creating a New Report Template

1. Copy an existing template:
   ```
   templates/reports/technical-report.md → templates/reports/my-report.md
   ```

2. Edit the structure and formatting

3. Keep the variable placeholders where you want dynamic content

4. Add your template to the template index:
   ```
   templates/reports/index.json
   ```

### Example: Custom Executive Summary

```markdown
# {CLIENT_NAME}
## Security Assessment Results

**Assessment Period**: {START_DATE} - {END_DATE}
**Conducted By**: {COMPANY_NAME}

---

### The Bottom Line

We found **{CRITICAL_COUNT} critical** and **{HIGH_COUNT} high** severity
issues that require immediate attention.

{RISK_NARRATIVE}

### What We Tested
{SCOPE_SUMMARY}

### Key Findings
{TOP_FINDINGS_LIST}

### Our Recommendations
{TOP_RECOMMENDATIONS}

---

*Questions? Contact {ASSESSOR_NAME} at {ASSESSOR_EMAIL}*
```

---

## Engagement Templates

### Template Location
`templates/engagements/`

### Available Templates
- `pentest-external.md` - External penetration test
- `pentest-internal.md` - Internal penetration test
- `webapp-assessment.md` - Web application security
- `vuln-assessment.md` - Vulnerability assessment
- `incident-response.md` - IR engagement
- `forensic-analysis.md` - Digital forensics
- `compliance-audit.md` - Compliance assessments

### Customizing an Engagement Template

Each template has sections:

1. **Intake Questions** - What to ask the client
2. **Workflow Phases** - Steps in the engagement
3. **Tools & Commands** - Specific tool usage
4. **Documentation Requirements** - What to capture
5. **Report Generation** - How to produce deliverables

Modify any section to match your methodology.

### Creating a New Engagement Type

1. Create new file in `templates/engagements/`:
   ```
   templates/engagements/my-custom-engagement.md
   ```

2. Follow the structure:
   ```markdown
   # [Engagement Type] Template

   ## Engagement Intake
   [Questions to ask]

   ## Phase 1: [Name]
   [Tasks, tools, deliverables]

   ## Phase 2: [Name]
   [Tasks, tools, deliverables]

   ## Findings Documentation
   [How to document findings]

   ## Report Generation
   [What reports to produce]

   ## Quick Commands
   [Shortcuts for this engagement type]
   ```

3. Register in `templates/engagements/index.json`

---

## Tool Configurations

### Configuration Location
`config/tool-configs/`

### Nuclei Configuration

Edit `config/tool-configs/nuclei-config.yaml`:

```yaml
# Severity filter
severity:
  - critical
  - high
  - medium

# Rate limiting (requests per second)
rate-limit: 100

# Concurrency
concurrency: 25

# Custom template paths
templates:
  - tools/nuclei/templates/
  - config/custom-templates/

# Exclusions
exclude-tags:
  - dos
  - fuzz

# Output
output: findings/nuclei-output.txt
json-export: findings/nuclei-output.json
```

### osquery Configuration

Edit `config/tool-configs/osquery.conf`:

```json
{
  "options": {
    "logger_plugin": "filesystem",
    "logger_path": "tools-output/osquery/",
    "disable_events": false
  },
  "schedule": {
    "process_monitor": {
      "query": "SELECT * FROM processes;",
      "interval": 60
    }
  }
}
```

### ZAP Configuration

Edit `config/tool-configs/zap-config.xml` for default scan policies.

---

## Adding New Skills

### Skill Location
`config/.claude/skills/`

### Skill Structure
```
skills/
+-- my-new-skill/
    +-- SKILL.md        # Skill instructions
    +-- scripts/        # Helper scripts (optional)
    +-- references/     # Reference docs (optional)
```

### Creating a New Skill

1. Create skill folder:
   ```
   config/.claude/skills/my-awesome-skill/
   ```

2. Create `SKILL.md`:
   ```markdown
   ---
   name: my-awesome-skill
   description: >
     What this skill does and when to use it.
   version: 1.0.0
   maintainer: your@email.com
   category: security
   tags: [tag1, tag2]
   dependencies:
     tools: [tool1, tool2]
   ---

   # My Awesome Skill

   ## Overview
   [What this skill does]

   ## Quick Start
   [Basic usage]

   ## Workflows
   [Step-by-step guides]

   ## Commands
   [Specific commands]
   ```

3. Test by asking Claude to use it:
   ```
   Use the my-awesome-skill to analyze this target
   ```

---

## Wordlists

### Location
`wordlists/`

### Structure
```
wordlists/
+-- passwords/
|   +-- rockyou.txt
|   +-- common-passwords.txt
|   +-- default-creds.txt
|
+-- discovery/
|   +-- directories.txt
|   +-- subdomains.txt
|   +-- files.txt
|
+-- fuzzing/
    +-- sqli.txt
    +-- xss.txt
    +-- lfi.txt
    +-- command-injection.txt
```

### Adding Custom Wordlists

1. Place your wordlist file in the appropriate category
2. Reference in tool commands:
   ```bash
   ffuf -u https://TARGET/FUZZ -w wordlists/discovery/my-custom-list.txt
   ```

### Recommended Wordlists

- **SecLists** - https://github.com/danielmiessler/SecLists
- **PayloadsAllTheThings** - https://github.com/swisskyrepo/PayloadsAllTheThings

---

## Creating Custom Workflows

### What's a Workflow?

A workflow is a series of steps Claude follows for a specific task. You can create custom workflows for your unique processes.

### Workflow Location
`templates/workflows/`

### Example: Custom Recon Workflow

Create `templates/workflows/my-recon-workflow.md`:

```markdown
# Custom Reconnaissance Workflow

## When to Use
Use this workflow when starting any external engagement.

## Steps

### Step 1: Passive Recon
```
[ ] WHOIS lookup
[ ] DNS enumeration
[ ] Certificate transparency
[ ] Wayback Machine
[ ] Social media / LinkedIn
```

**Commands**:
[Your specific commands]

### Step 2: Active Recon
```
[ ] Port scan
[ ] Service enumeration
[ ] Technology fingerprinting
```

**Commands**:
[Your specific commands]

### Step 3: Documentation
Create recon summary with:
- All discovered assets
- Technology stack
- Potential attack vectors

## Output
Save results to `notes/recon-summary.md`
```

### Triggering Custom Workflows

Tell Claude:
```
Run my custom recon workflow on target.com
```

Claude will load and follow your workflow.

---

## Advanced: CLAUDE.md Customization

### What is CLAUDE.md?

The master instruction file that tells Claude how to behave. Located at the drive root.

### Safe Customizations

**Add custom commands**:
```markdown
## Custom Commands

When user says "quick pentest", automatically:
1. Start new external pentest engagement
2. Run discovery scan
3. Run Nuclei critical/high scan
4. Summarize findings
```

**Add company-specific rules**:
```markdown
## Company Rules

- Always include our liability disclaimer in reports
- Use 5-tier severity rating (Critical/High/Medium/Low/Info)
- CC security@ourcompany.com on all client emails
```

**Add tool preferences**:
```markdown
## Tool Preferences

- Prefer Nuclei over ZAP for initial scanning
- Always use --batch flag with SQLMap
- Default Nmap scan: -sS -sV -O -p-
```

### Caution

Be careful modifying CLAUDE.md - incorrect instructions can break functionality. Always keep a backup.

---

## Backup Your Customizations

### What to Backup
```
config/
templates/
wordlists/ (if customized)
CLAUDE.md
```

### Recommended Approach
Keep your customizations in a separate Git repo that you sync to the ClaudeStick.

---

## Getting Help

- Check `docs/TROUBLESHOOTING.md` for common issues
- Review existing templates for examples
- Test changes in a safe environment first

---

*ClaudeStick Security Edition by Forgeborn*
