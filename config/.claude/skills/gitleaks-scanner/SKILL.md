---
name: gitleaks-scanner
description: Detect secrets and sensitive data in git repositories using Gitleaks. Use for scanning repos for API keys, passwords, tokens, and other credentials before commits or during security audits.
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
---

# Gitleaks Secret Scanner

Scans git repositories for secrets, API keys, passwords, and sensitive data.

## When to Use

- Pre-commit hook to prevent secret commits
- CI/CD pipeline secret detection
- Security audit of existing repositories
- Scanning git history for leaked credentials
- Compliance checks for credential exposure

## When NOT to Use

- Non-git directories (use grep/YARA instead)
- Encrypted credential stores (they're supposed to be opaque)
- Binary file analysis (use FLOSS/strings)

## Tool Location

```
tools/gitleaks/gitleaks.exe
```

## Quick Start

### Scan Current Directory

```bash
# Scan current repo
tools/gitleaks/gitleaks.exe detect --source .

# Scan with verbose output
tools/gitleaks/gitleaks.exe detect --source . -v
```

### Scan Specific Path

```bash
tools/gitleaks/gitleaks.exe detect --source /path/to/repo
```

### Scan Git History

```bash
# Include all commits
tools/gitleaks/gitleaks.exe detect --source . --log-opts="--all"
```

## Scan Modes

### Detect Mode (Default)

Scans repository for secrets:

```bash
tools/gitleaks/gitleaks.exe detect --source .
```

### Protect Mode (Pre-commit)

Scans staged changes only:

```bash
tools/gitleaks/gitleaks.exe protect --source . --staged
```

### No-Git Mode

Scan directory without git (files only):

```bash
tools/gitleaks/gitleaks.exe detect --source . --no-git
```

## Common Options

### Output Options

| Option | Description | Example |
|--------|-------------|---------|
| `-r, --report` | Output report file | `-r secrets.json` |
| `-f, --format` | Report format | `-f json,csv,sarif` |
| `-v, --verbose` | Verbose output | `-v` |
| `--no-color` | Disable colors | `--no-color` |

### Scan Options

| Option | Description | Example |
|--------|-------------|---------|
| `--source` | Path to scan | `--source /repo` |
| `--no-git` | Scan files only | `--no-git` |
| `--log-opts` | Git log options | `--log-opts="--all"` |
| `--max-target-megabytes` | Max file size | `--max-target-megabytes 50` |

### Filter Options

| Option | Description | Example |
|--------|-------------|---------|
| `-c, --config` | Custom config | `-c custom.toml` |
| `--baseline-path` | Ignore known | `--baseline-path baseline.json` |
| `--exit-code` | Exit code on find | `--exit-code 1` |

## Output Formats

### JSON (Recommended)

```bash
tools/gitleaks/gitleaks.exe detect --source . -r report.json -f json
```

### SARIF (For GitHub/CI)

```bash
tools/gitleaks/gitleaks.exe detect --source . -r report.sarif -f sarif
```

### CSV

```bash
tools/gitleaks/gitleaks.exe detect --source . -r report.csv -f csv
```

## Understanding Results

### Sample Output

```
Finding:     AWS Access Key
Secret:      AKIA...REDACTED...
File:        config/settings.py
Line:        42
Commit:      abc123def456
Author:      developer@company.com
Date:        2024-01-15
Rule:        aws-access-key
```

### Severity Levels

| Type | Risk | Examples |
|------|------|----------|
| **API Keys** | High | AWS, GCP, Azure keys |
| **Tokens** | High | GitHub, Slack, JWT tokens |
| **Passwords** | High | Hardcoded passwords |
| **Private Keys** | Critical | SSH, PGP, SSL keys |
| **Credentials** | High | Database connection strings |

## Pre-Commit Integration

### Git Hook Setup

```bash
# Create pre-commit hook
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash
tools/gitleaks/gitleaks.exe protect --source . --staged --exit-code 1
if [ $? -ne 0 ]; then
    echo "Secrets detected! Commit blocked."
    exit 1
fi
EOF
chmod +x .git/hooks/pre-commit
```

### Using pre-commit Framework

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.0
    hooks:
      - id: gitleaks
```

## Baseline Management

### Create Baseline

Known false positives or accepted risks:

```bash
# Create baseline from current findings
tools/gitleaks/gitleaks.exe detect --source . -r baseline.json -f json
```

### Use Baseline

```bash
# Ignore baseline findings in future scans
tools/gitleaks/gitleaks.exe detect --source . --baseline-path baseline.json
```

## Custom Rules

### Config File Location

```bash
# Use custom config
tools/gitleaks/gitleaks.exe detect --source . -c custom-rules.toml
```

### Sample Custom Rule

```toml
# custom-rules.toml
title = "Custom Rules"

[[rules]]
id = "company-api-key"
description = "Company internal API key"
regex = '''company_api_[a-zA-Z0-9]{32}'''
tags = ["company", "api", "key"]

[[rules]]
id = "internal-password"
description = "Internal service password"
regex = '''INTERNAL_PASS=["']?[^"'\s]+["']?'''
tags = ["internal", "password"]
```

### Allowlist Paths

```toml
# Ignore test files
[allowlist]
paths = [
    '''test/.*''',
    '''.*_test\.go''',
    '''\.env\.example'''
]
```

## CI/CD Integration

### GitHub Actions

```yaml
name: Gitleaks
on: [push, pull_request]

jobs:
  gitleaks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

### GitLab CI

```yaml
gitleaks:
  stage: security
  image: zricethezav/gitleaks:latest
  script:
    - gitleaks detect --source . --report-format sarif --report-path gitleaks.sarif
  artifacts:
    reports:
      sast: gitleaks.sarif
```

## Scanning Strategies

### Full History Scan

```bash
# All branches, all history
tools/gitleaks/gitleaks.exe detect --source . --log-opts="--all --full-history"
```

### Recent Commits Only

```bash
# Last 100 commits
tools/gitleaks/gitleaks.exe detect --source . --log-opts="-n 100"

# Since specific date
tools/gitleaks/gitleaks.exe detect --source . --log-opts="--since='2024-01-01'"
```

### Specific Branch

```bash
tools/gitleaks/gitleaks.exe detect --source . --log-opts="main"
```

### PR Changes

```bash
# Compare branches
tools/gitleaks/gitleaks.exe detect --source . --log-opts="main..feature-branch"
```

## Handling Findings

### 1. Rotate Compromised Secrets

**Immediately** rotate any found secrets:
- Generate new API keys
- Change passwords
- Revoke tokens
- Issue new certificates

### 2. Remove from History (If Needed)

```bash
# Use BFG Repo Cleaner or git-filter-repo
# WARNING: Rewrites history
bfg --delete-files secrets.txt repo.git
```

### 3. Add to .gitignore

```gitignore
# Prevent future commits
.env
*.pem
*.key
credentials.json
```

### 4. Document as Baseline

For false positives or accepted risks:
```bash
tools/gitleaks/gitleaks.exe detect --source . -r baseline.json
# Review and keep only intentional findings
```

## Common Detections

| Rule ID | Description |
|---------|-------------|
| `aws-access-key` | AWS access key IDs |
| `aws-secret-access-key` | AWS secret keys |
| `github-pat` | GitHub personal access tokens |
| `private-key` | RSA/DSA private keys |
| `generic-api-key` | Generic API key patterns |
| `slack-webhook` | Slack webhook URLs |
| `stripe-api-key` | Stripe API keys |
| `google-api-key` | Google API keys |

## Tips

1. **Scan before pushing** - Use protect mode with pre-commit
2. **Full history matters** - Secrets in old commits are still exposed
3. **Rotate immediately** - Treat any found secret as compromised
4. **Use baselines** - Reduce noise from false positives
5. **CI/CD integration** - Automated scanning on every commit
6. **Custom rules** - Add patterns for internal systems

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Too slow | Use `--no-git` or limit with `--log-opts` |
| False positives | Add to baseline or allowlist |
| Missing findings | Check custom config isn't filtering |
| Memory issues | Set `--max-target-megabytes` |
