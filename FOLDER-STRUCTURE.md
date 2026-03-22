# ClaudeStick Security Edition NVMe - Folder Structure

```
X:\                                    # USB NVMe Drive Root
|
+-- ClaudeStick.exe                    # Main launcher (PyInstaller)
+-- start-claude.sh                    # Git Bash launcher script
+-- ClaudeStick.ico                    # Custom icon
+-- README.txt                         # Quick orientation
|
+-- bin\                               # Claude Code binary
|   +-- claude.exe
|   +-- node.exe                       # Node.js runtime
|
+-- git\                               # Portable Git (includes Git Bash)
|   +-- bin\
|   +-- usr\
|   +-- etc\
|
+-- tools\                             # Portable Security Tools
|   +-- nmap\                          # Network scanner
|   |   +-- nmap.exe
|   |   +-- ncat.exe
|   |   +-- nping.exe
|   |   +-- scripts\                   # NSE scripts
|   |
|   +-- wireshark\                     # Packet analyzer (portable)
|   |   +-- Wireshark.exe
|   |   +-- tshark.exe
|   |   +-- dumpcap.exe
|   |
|   +-- nuclei\                        # Vulnerability scanner
|   |   +-- nuclei.exe
|   |   +-- templates\                 # 7000+ community templates
|   |
|   +-- sqlmap\                        # SQL injection tool
|   |   +-- sqlmap.py
|   |   +-- lib\
|   |
|   +-- osquery\                       # System forensics
|   |   +-- osqueryi.exe
|   |   +-- osqueryd.exe
|   |
|   +-- velociraptor\                  # Incident response
|   |   +-- velociraptor.exe
|   |
|   +-- zap\                           # OWASP ZAP (web app scanner)
|   |   +-- zap.bat
|   |   +-- zap.jar
|   |
|   +-- semgrep\                       # Static analysis
|   |   +-- semgrep.exe
|   |
|   +-- hashcat\                       # Password cracking (optional)
|   |   +-- hashcat.exe
|   |
|   +-- ffuf\                          # Web fuzzer
|   |   +-- ffuf.exe
|   |
|   +-- gitleaks\                      # Secrets scanner
|   |   +-- gitleaks.exe
|
+-- runtimes\                          # Language runtimes
|   +-- python\                        # Portable Python 3.11+
|   |   +-- python.exe
|   |   +-- Scripts\                   # pip, etc.
|   |   +-- Lib\site-packages\         # Pre-installed packages
|   |       +-- pysigma\
|   |       +-- requests\
|   |       +-- etc...
|   |
|   +-- java\                          # Portable JRE (for ZAP)
|       +-- bin\java.exe
|
+-- config\                            # Configuration
|   +-- .claude\                       # Claude Code config
|   |   +-- settings.json
|   |   +-- skills\                    # All 19+ security skills
|   |       +-- recon-nmap\
|   |       +-- analysis-tshark\
|   |       +-- dast-nuclei\
|   |       +-- ... (all skills)
|   |
|   +-- tool-configs\                  # Tool-specific configs
|       +-- nuclei-config.yaml
|       +-- osquery.conf
|       +-- zap-config.xml
|
+-- templates\                         # Engagement Templates
|   +-- engagements\                   # Pre-built engagement workflows
|   |   +-- pentest-external.md        # External penetration test
|   |   +-- pentest-internal.md        # Internal penetration test
|   |   +-- webapp-assessment.md       # Web application security
|   |   +-- vuln-assessment.md         # Vulnerability assessment
|   |   +-- incident-response.md       # IR engagement
|   |   +-- forensic-analysis.md       # Digital forensics
|   |   +-- red-team.md                # Red team operations
|   |   +-- compliance-audit.md        # Compliance (PCI, HIPAA, etc.)
|   |   +-- cloud-security.md          # Cloud security review
|   |   +-- wireless-assessment.md     # Wireless security
|   |
|   +-- reports\                       # Report templates
|   |   +-- executive-summary.md       # C-level summary
|   |   +-- technical-report.md        # Full technical findings
|   |   +-- vulnerability-report.md    # Vuln-focused report
|   |   +-- incident-report.md         # IR report
|   |   +-- forensic-report.md         # Forensic findings
|   |   +-- remediation-plan.md        # Remediation roadmap
|   |
|   +-- checklists\                    # Assessment checklists
|   |   +-- owasp-top10.md
|   |   +-- cis-benchmarks.md
|   |   +-- nist-csf.md
|   |   +-- pci-dss.md
|   |   +-- hipaa.md
|   |
|   +-- scopes\                        # Scope document templates
|       +-- rules-of-engagement.md
|       +-- scope-definition.md
|       +-- authorization-letter.md
|
+-- engagements\                       # Active & Past Engagements
|   +-- .gitkeep                       # (User creates subdirs per engagement)
|   +-- EXAMPLE-Acme-Corp-2026-01\     # Example structure
|       +-- engagement.json            # Engagement metadata
|       +-- scope.md                   # Approved scope
|       +-- notes\                     # Session notes
|       +-- evidence\                  # Screenshots, captures
|       +-- findings\                  # Individual findings
|       +-- reports\                   # Generated reports
|       +-- tools-output\              # Raw tool output
|
+-- wordlists\                         # Password/fuzzing wordlists
|   +-- passwords\
|   |   +-- rockyou.txt               # Classic password list
|   |   +-- common-passwords.txt
|   +-- discovery\
|   |   +-- directories.txt
|   |   +-- subdomains.txt
|   +-- fuzzing\
|       +-- sqli.txt
|       +-- xss.txt
|       +-- lfi.txt
|
+-- docs\                              # Documentation
|   +-- QUICK-START.md                 # 5-minute getting started
|   +-- USER-GUIDE.md                  # Comprehensive user guide
|   +-- TOOL-REFERENCE.md              # All tools and their usage
|   +-- ENGAGEMENT-GUIDE.md            # How to run engagements
|   +-- CUSTOMIZATION.md               # How to customize templates
|   +-- SKILLS-REFERENCE.md            # All skills and when to use
|   +-- TROUBLESHOOTING.md             # Common issues and fixes
|   +-- LEGAL-DISCLAIMER.md            # Legal/liability info
|   +-- CHANGELOG.md                   # Version history
|
+-- scripts\                           # Utility scripts
|   +-- setup-environment.bat          # First-run setup
|   +-- update-tools.bat               # Update all tools
|   +-- update-nuclei-templates.bat    # Update Nuclei templates
|   +-- backup-engagements.bat         # Backup engagement data
|   +-- new-engagement.bat             # Create new engagement
|
+-- THIRD-PARTY-NOTICES.txt            # License attributions
+-- LICENSE.txt                        # ClaudeStick license
+-- VERSION.txt                        # Version info
```

## Size Estimates

| Component | Estimated Size |
|-----------|---------------|
| Claude Code + Node.js | ~150 MB |
| Portable Git | ~300 MB |
| Nmap | ~30 MB |
| Wireshark Portable | ~200 MB |
| Nuclei + Templates | ~150 MB |
| SQLMap | ~20 MB |
| osquery | ~30 MB |
| Velociraptor | ~50 MB |
| OWASP ZAP | ~500 MB |
| Semgrep | ~150 MB |
| ffuf | ~10 MB |
| gitleaks | ~15 MB |
| hashcat | ~20 MB |
| Portable Python | ~100 MB |
| Portable Java JRE | ~200 MB |
| Wordlists (basic) | ~500 MB |
| Templates & Docs | ~10 MB |
| **Total** | **~2.5 GB** |

Leaves ~253 GB free for engagement data, packet captures, and user files.

## Notes

- All tools configured to use relative paths
- No installation required - true portable operation
- User data stored in `engagements\` - easy to backup
- Templates are markdown - easy to customize
- Skills reference tools in `tools\` directory via PATH setup
