---
name: ad-enum
description: >
  Active Directory enumeration using NetExec and Kerbrute for authorized penetration testing.
  Use when: (1) Performing authorized AD reconnaissance, (2) Enumerating domain users, groups, and
  computers, (3) Identifying service accounts and SPNs, (4) Mapping trust relationships,
  (5) Discovering shares and permissions, (6) Validating credentials across multiple protocols.
version: 1.0.0
maintainer: Forgeborn
category: offsec
tags: [active-directory, enumeration, netexec, kerbrute, internal-pentest, credential-validation]
frameworks: [MITRE-ATT&CK, PTES]
dependencies:
  packages: [netexec, kerbrute]
  tools: []
references:
  - https://github.com/Pennyw0rth/NetExec
  - https://github.com/ropnop/kerbrute
  - https://attack.mitre.org/techniques/T1087/002/
---

# Active Directory Enumeration

## Overview

This skill provides workflows for authorized Active Directory reconnaissance using NetExec (nxc) and Kerbrute. These tools enable efficient enumeration of domain users, groups, computers, shares, and service accounts during internal penetration tests.

**CRITICAL**: AD enumeration must only be performed with explicit written authorization. These activities generate logs and may trigger security alerts.

## Quick Start

```powershell
# NetExec - Enumerate SMB shares (null session)
nxc smb 192.168.1.0/24

# NetExec - Authenticated enumeration
nxc smb dc01.domain.local -u 'user' -p 'password' --users

# Kerbrute - User enumeration (no auth required)
kerbrute userenum --dc dc01.domain.local -d domain.local users.txt
```

## Tools

### NetExec (nxc)

Successor to CrackMapExec. Multi-protocol tool for AD enumeration and lateral movement testing.

**Supported Protocols:** SMB, LDAP, WinRM, MSSQL, SSH, RDP, WMI, FTP

### Kerbrute

Fast Kerberos enumeration tool. Performs user enumeration and password spraying via Kerberos pre-authentication.

## Core Workflow

### AD Enumeration Workflow

Progress:
[ ] 1. Verify authorization and scope
[ ] 2. Identify domain controllers
[ ] 3. Perform null session enumeration
[ ] 4. Enumerate users and groups
[ ] 5. Identify privileged accounts
[ ] 6. Map shares and permissions
[ ] 7. Enumerate SPNs (Kerberoasting targets)
[ ] 8. Document findings

### 1. Authorization Verification

Before ANY enumeration:
- Confirm written authorization (Rules of Engagement signed)
- Verify target domain is in scope
- Note any blacklisted systems or accounts
- Document engagement timeframe

### 2. Identify Domain Controllers

```powershell
# DNS lookup for DCs
nslookup -type=SRV _ldap._tcp.dc._msdcs.domain.local

# NetExec DC identification
nxc smb 192.168.1.0/24 --gen-relay-list dcs.txt
```

### 3. Null Session Enumeration

Test unauthenticated access:

```powershell
# SMB null session
nxc smb dc01.domain.local -u '' -p ''

# Anonymous LDAP bind
nxc ldap dc01.domain.local -u '' -p ''

# Guest account
nxc smb dc01.domain.local -u 'guest' -p ''
```

### 4. User Enumeration

**Kerbrute (No authentication required):**

```powershell
# Enumerate valid users via Kerberos
kerbrute userenum --dc dc01.domain.local -d domain.local users.txt

# Output valid users to file
kerbrute userenum --dc dc01.domain.local -d domain.local users.txt -o valid_users.txt
```

**NetExec (Authenticated):**

```powershell
# Enumerate all domain users
nxc smb dc01.domain.local -u 'user' -p 'password' --users

# Enumerate with LDAP
nxc ldap dc01.domain.local -u 'user' -p 'password' --users

# Get user descriptions (often contain passwords!)
nxc ldap dc01.domain.local -u 'user' -p 'password' --users | grep -i "description"

# Active users only
nxc ldap dc01.domain.local -u 'user' -p 'password' --active-users
```

### 5. Group Enumeration

```powershell
# All groups
nxc ldap dc01.domain.local -u 'user' -p 'password' --groups

# Domain Admins members
nxc ldap dc01.domain.local -u 'user' -p 'password' --admin-count

# Specific group membership
nxc ldap dc01.domain.local -u 'user' -p 'password' -M groupmembership -o GROUP="Domain Admins"
```

### 6. Computer Enumeration

```powershell
# All domain computers
nxc ldap dc01.domain.local -u 'user' -p 'password' --computers

# Identify Windows versions
nxc smb 192.168.1.0/24 -u 'user' -p 'password'
```

### 7. Share Enumeration

```powershell
# List shares on target
nxc smb dc01.domain.local -u 'user' -p 'password' --shares

# Enumerate readable shares across subnet
nxc smb 192.168.1.0/24 -u 'user' -p 'password' --shares

# Spider shares for sensitive files
nxc smb dc01.domain.local -u 'user' -p 'password' -M spider_plus
```

### 8. SPN Enumeration (Kerberoasting Targets)

```powershell
# Find Kerberoastable accounts
nxc ldap dc01.domain.local -u 'user' -p 'password' --kerberoasting

# Get AS-REP Roastable users
nxc ldap dc01.domain.local -u 'user' -p 'password' --asreproast
```

## Common Patterns

### Pattern 1: Initial Internal Recon

```powershell
# Step 1: Network sweep for SMB
nxc smb 192.168.1.0/24

# Step 2: Identify DCs
nxc smb 192.168.1.0/24 --gen-relay-list dcs.txt

# Step 3: Test null sessions on DCs
cat dcs.txt | ForEach-Object { nxc smb $_ -u '' -p '' }

# Step 4: If creds available, full enumeration
nxc ldap dc01 -u 'user' -p 'pass' --users --groups --computers
```

### Pattern 2: User Hunting (No Creds)

```powershell
# Generate username list from OSINT
# firstname.lastname format
# f.lastname format
# firstnamelastname format

# Validate users via Kerberos
kerbrute userenum --dc dc01.domain.local -d domain.local generated_users.txt -o valid_users.txt

# Check for AS-REP roastable (no preauth)
kerbrute userenum --dc dc01.domain.local -d domain.local valid_users.txt 2>&1 | grep "DONT_REQ_PREAUTH"
```

### Pattern 3: Credential Validation

```powershell
# Validate single credential across protocols
nxc smb dc01.domain.local -u 'user' -p 'password'
nxc winrm dc01.domain.local -u 'user' -p 'password'
nxc ldap dc01.domain.local -u 'user' -p 'password'
nxc mssql sql01.domain.local -u 'user' -p 'password'

# Check local admin rights
nxc smb 192.168.1.0/24 -u 'user' -p 'password' --local-auth
```

### Pattern 4: Privileged Account Discovery

```powershell
# Find Domain Admins
nxc ldap dc01 -u 'user' -p 'pass' -M get-desc-users | grep -i admin

# Find accounts with admin count
nxc ldap dc01 -u 'user' -p 'pass' --admin-count

# Find accounts with delegation
nxc ldap dc01 -u 'user' -p 'pass' --trusted-for-delegation

# Find LAPS passwords (if readable)
nxc ldap dc01 -u 'user' -p 'pass' -M laps
```

## Output Formats

```powershell
# JSON output
nxc smb dc01 -u 'user' -p 'pass' --users -o json

# Save to file
nxc ldap dc01 -u 'user' -p 'pass' --users > domain_users.txt

# Kerbrute output to file
kerbrute userenum --dc dc01 -d domain.local users.txt -o valid_users.txt
```

## Security Considerations

### Detection Risk

These activities are LOUD and will be logged:
- Windows Security Event 4768, 4769 (Kerberos)
- Windows Security Event 4624, 4625 (Logon)
- Windows Security Event 4662 (Directory access)
- LDAP query logging
- SMB access logging

### Operational Security

- **Timing**: Enumerate during business hours to blend with normal traffic
- **Rate Limiting**: Don't spray 10,000 users in 5 minutes
- **Account Lockout**: Know the lockout policy before password spraying
- **Service Accounts**: Be cautious - locking service accounts causes outages

### Compliance

- **PTES**: Information Gathering and Vulnerability Analysis phases
- **MITRE ATT&CK**: T1087.002 (Domain Account Discovery)
- **MITRE ATT&CK**: T1069.002 (Domain Groups Discovery)
- **MITRE ATT&CK**: T1018 (Remote System Discovery)

## Troubleshooting

### "STATUS_LOGON_FAILURE"
- Credentials incorrect
- Account locked out
- Password expired

### "KDC_ERR_C_PRINCIPAL_UNKNOWN"
- User doesn't exist in domain
- Wrong domain specified

### "STATUS_ACCESS_DENIED"
- Valid creds but no permissions for requested operation
- Need higher privilege account

### Connection Timeouts
- Firewall blocking
- Wrong DC IP
- Network segmentation

## References

- [NetExec Wiki](https://www.netexec.wiki/)
- [Kerbrute GitHub](https://github.com/ropnop/kerbrute)
- [MITRE ATT&CK: Domain Account Discovery](https://attack.mitre.org/techniques/T1087/002/)
- [AD Security Best Practices](https://adsecurity.org/)
