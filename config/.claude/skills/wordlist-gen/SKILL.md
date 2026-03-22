---
name: wordlist-gen
description: >
  Custom wordlist generation for password cracking using Mentalist and Hashcat rules.
  Use when: (1) Creating targeted wordlists from OSINT, (2) Applying transformation rules
  to base wordlists, (3) Generating company-specific password candidates, (4) Optimizing
  wordlists for Hashcat attacks, (5) Building keyword-based mutation lists.
version: 1.0.0
maintainer: Forgeborn
category: offsec
tags: [wordlist, password-cracking, hashcat, mentalist, osint]
frameworks: [MITRE-ATT&CK, PTES]
dependencies:
  packages: [mentalist, hashcat]
  tools: [python3]
references:
  - https://github.com/sc0tfree/mentalist
  - https://github.com/stealthsploit/OneRuleToRuleThemStill
  - https://github.com/praetorian-inc/Hob0Rules
  - https://hashcat.net/wiki/doku.php?id=rule_based_attack
---

# Custom Wordlist Generation

## Overview

Effective password cracking requires targeted wordlists. Generic lists like rockyou.txt work for common passwords, but targeted lists based on OSINT dramatically improve success rates. This skill covers wordlist generation with Mentalist and optimization with Hashcat rules.

## Quick Start

```powershell
# Mentalist (GUI) - Launch wordlist generator
python tools\mentalist\mentalist-master\mentalist.py

# Hashcat with rules
hashcat -m 1000 hashes.txt wordlist.txt -r tools\hashcat-rules\OneRuleToRuleThemStill.rule

# Quick rule-based expansion
hashcat --stdout wordlist.txt -r best64.rule > expanded.txt
```

## Tools & Wordlists

### Included Tools

| Tool | Location | Purpose |
|------|----------|---------|
| Mentalist | `tools\mentalist\` | GUI wordlist generator |
| OneRuleToRuleThemStill | `tools\hashcat-rules\` | Optimized Hashcat rule |
| Hob0Rules | `tools\hashcat-rules\Hob0Rules-master\` | Corporate password rules |

### Included Wordlists

| Wordlist | Location | Size | Purpose |
|----------|----------|------|---------|
| rockyou.txt | `tools\wordlists\` | 140MB | Classic breach list |
| SecLists Top 10M | `tools\wordlists\seclists\` | 80MB | Modern passwords |
| Usernames | `tools\wordlists\usernames\` | ~1MB | Username enumeration |

## Core Workflow

### Wordlist Generation Workflow

Progress:
[ ] 1. Gather OSINT keywords
[ ] 2. Build base word list
[ ] 3. Apply transformations
[ ] 4. Deduplicate and sort
[ ] 5. Test against target hashes
[ ] 6. Refine based on results

## Mentalist (GUI Wordlist Generator)

### Launch Mentalist

```powershell
cd tools\mentalist\mentalist-master
python mentalist.py
```

### Building a Targeted List

1. **Add Base Words** (Node → Add → Basewords)
   - Company name and variations
   - Product names
   - City/location names
   - Sports teams
   - Industry terms

2. **Add Transformations** (Node → Add → Case)
   - lowercase
   - UPPERCASE
   - Capitalize
   - aLtErNaTiNg

3. **Add Appends** (Node → Add → Append)
   - Years: 2023, 2024, 2025
   - Numbers: 1, 123, 12345
   - Symbols: !, @, #, !@#

4. **Add Prepends** (Node → Add → Prepend)
   - Numbers: 1, 123
   - Symbols: @, #

5. **Add Substitutions** (Node → Add → Substitution)
   - a → @
   - e → 3
   - i → 1
   - o → 0
   - s → $

6. **Generate** → Export to file

### Example Mentalist Chain

```
Base: company, Company, COMPANY
  ↓
Case: capitalize, uppercase, lowercase
  ↓
Append: 2024, 2023, !, 1, 123
  ↓
Substitution: a→@, e→3, o→0

Output examples:
Company2024!
C0mp@ny2023
COMPANY123
company2024!
```

## Hashcat Rules

### Rule Files Explained

**OneRuleToRuleThemStill** (~50,000 rules)
- Optimized combination of best rules
- Excellent for general cracking
- Use as primary rule file

**Hob0Rules**
- `hob064.rule` - Fast, 64 common mutations
- `d3adhob0.rule` - Comprehensive, ~65,000 rules
- Corporate-focused mutations

**Built-in Hashcat Rules** (in hashcat/rules/)
- `best64.rule` - Quick wins
- `rockyou-30000.rule` - From rockyou patterns
- `dive.rule` - Deep mutations

### Using Rules with Hashcat

```powershell
# Single rule file
hashcat -m 1000 hashes.txt wordlist.txt -r OneRuleToRuleThemStill.rule

# Multiple rule files (applied in sequence)
hashcat -m 1000 hashes.txt wordlist.txt -r best64.rule -r toggles1.rule

# Generate mutated wordlist (no cracking)
hashcat --stdout wordlist.txt -r best64.rule > mutated.txt
```

### Rule Syntax Basics

| Rule | Effect | Example |
|------|--------|---------|
| `:` | Do nothing | password → password |
| `l` | Lowercase all | PassWord → password |
| `u` | Uppercase all | password → PASSWORD |
| `c` | Capitalize first | password → Password |
| `t` | Toggle case | password → PASSWORD |
| `$X` | Append X | password$1 → password1 |
| `^X` | Prepend X | password^1 → 1password |
| `sXY` | Replace X with Y | passwordsa@ → p@ssword |
| `d` | Duplicate | password → passwordpassword |
| `r` | Reverse | password → drowssap |

### Custom Rules

Create targeted rules for specific patterns:

```
# company_rules.rule
# Append years
$2$0$2$3
$2$0$2$4
$2$0$2$5

# Append year + symbol
$2$0$2$4$!
$2$0$2$4$@
$2$0$2$4$#

# Capitalize + append
c$2$0$2$4$!
c$2$0$2$4$@

# Leetspeak
sa@
se3
si1
so0
ss$
```

## Common Patterns

### Pattern 1: Company-Specific Wordlist

```powershell
# Step 1: Create base words file
@"
acme
Acme
ACME
acmecorp
AcmeCorp
"@ | Out-File -Encoding ascii company_base.txt

# Step 2: Create custom rules
@"
:
c
u
$2024
$2024!
$2024@
$2023
$2023!
c$2024!
c$2024@
sa@
se3
so0
"@ | Out-File -Encoding ascii company.rule

# Step 3: Generate wordlist
hashcat --stdout company_base.txt -r company.rule > company_wordlist.txt

# Step 4: Crack
hashcat -m 1000 hashes.txt company_wordlist.txt
```

### Pattern 2: OSINT-Based Generation

```powershell
# Gather from target research:
# - Employee names (LinkedIn)
# - Pets (social media)
# - Sports teams (location)
# - Company milestones (founding year, acquisitions)

# base_osint.txt
@"
fluffy
mittens
yankees
giants
2015founded
"@ | Out-File -Encoding ascii base_osint.txt

# Expand with rules
hashcat --stdout base_osint.txt -r OneRuleToRuleThemStill.rule > osint_expanded.txt
```

### Pattern 3: Keyboard Walk Patterns

Common keyboard patterns to include:

```
qwerty
qwerty123
qwertyuiop
asdfgh
asdfghjkl
zxcvbn
1qaz2wsx
qazwsx
!QAZ2wsx
1q2w3e4r
```

### Pattern 4: Hybrid Attack

Combine wordlist with mask:

```powershell
# Wordlist + 4 digits
hashcat -m 1000 hashes.txt wordlist.txt -a 6 ?d?d?d?d

# Wordlist + 2 digits + symbol
hashcat -m 1000 hashes.txt wordlist.txt -a 6 ?d?d?s

# Mask + wordlist (prepend)
hashcat -m 1000 hashes.txt -a 7 ?d?d?d?d wordlist.txt
```

## Wordlist Optimization

### Remove Duplicates

```powershell
# PowerShell
Get-Content wordlist.txt | Sort-Object -Unique | Set-Content wordlist_unique.txt

# Or with hashcat
hashcat --stdout wordlist.txt | Sort-Object -Unique > clean.txt
```

### Sort by Length

```powershell
# Shorter passwords first (faster to try)
Get-Content wordlist.txt | Sort-Object { $_.Length } | Set-Content sorted.txt
```

### Filter by Policy

```powershell
# Only passwords 8+ chars with numbers
Get-Content wordlist.txt | Where-Object {
    $_.Length -ge 8 -and $_ -match '\d'
} | Set-Content policy_filtered.txt
```

## Included Wordlist Details

### rockyou.txt (140MB, ~14M passwords)
- From 2009 RockYou breach
- Real user passwords
- Best for: General cracking, common passwords

### SecLists Passwords
- `10-million-password-list-top-1000000.txt` - Modern common passwords
- `xato-net-10-million-passwords.txt` - Large breach compilation
- `darkweb2017-top10000.txt` - Dark web market passwords

### Username Lists
- `top-usernames-shortlist.txt` - 17 most common usernames
- `names.txt` - ~10K first names

## Security Considerations

### Storage
- Large wordlists can fill drives quickly
- OneRuleToRuleThemStill against 10M word list = 500B+ combinations
- Use masks for truly large keyspaces

### Time Estimates
- Rule-based attacks: Minutes to hours
- Large wordlists + rules: Hours to days
- Full keyspace: Years to impossible

### Legal
- Only use against hashes you have authorization to crack
- Obtained hashes should be handled per engagement ROE

## References

- [Mentalist GitHub](https://github.com/sc0tfree/mentalist)
- [Hashcat Rule-Based Attack](https://hashcat.net/wiki/doku.php?id=rule_based_attack)
- [OneRuleToRuleThemStill](https://github.com/stealthsploit/OneRuleToRuleThemStill)
- [Hob0Rules](https://github.com/praetorian-inc/Hob0Rules)
- [SecLists](https://github.com/danielmiessler/SecLists)
