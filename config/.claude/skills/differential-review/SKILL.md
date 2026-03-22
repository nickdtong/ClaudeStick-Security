---
name: differential-review
description: >
  Verifies that git commits address security audit findings without introducing bugs.
  This skill should be used when the user asks to "verify these commits fix the audit findings",
  "check if TOB-XXX was addressed", "review the fix branch", "validate remediation commits",
  "did these changes address the security report", "post-audit remediation review",
  "compare fix commits to audit report", or when reviewing commits against security audit reports.
allowed-tools:
  - Read
  - Write
  - Grep
  - Glob
  - Bash
  - WebFetch
---

# Differential Review

Security-focused code review for changes between commits, PRs, or branches.

## When to Use

- Reviewing PRs or commits for security implications
- Comparing branches for security-relevant changes
- Analyzing what changed between versions
- Security review of specific changesets

## When NOT to Use

- Full codebase security audit (use audit-context-building)
- Reviewing fix commits against audit reports (use fix-review)
- Creating Semgrep rules (use semgrep-rule-creator)

---

## Rationalizations (Do Not Skip)

| Rationalization | Why It's Wrong | Required Action |
|-----------------|----------------|-----------------|
| "Small change, low risk" | Small changes cause critical bugs | Analyze all changes systematically |
| "Just a refactor" | Refactors can change security properties | Verify behavior preservation |
| "Tests pass" | Tests don't prove absence of vulnerabilities | Security analysis independent of tests |
| "Same author reviewed" | Familiarity breeds blind spots | Fresh security perspective required |
| "Only touched non-security code" | All code can have security implications | Analyze for indirect effects |

---

## Quick Reference

### Input Requirements

| Input | Required | Format |
|-------|----------|--------|
| Source ref | Yes | Commit hash, branch, or tag (baseline) |
| Target ref | Yes | Commit hash, branch, or tag (to review) |
| Focus areas | No | Specific files, functions, or concerns |

### Change Categories

| Category | Security Relevance |
|----------|-------------------|
| Auth/authz | High - access control changes |
| Input handling | High - validation, parsing |
| Crypto | High - algorithms, keys, randomness |
| External calls | High - network, IPC, system calls |
| Error handling | Medium - information disclosure |
| Logging | Medium - sensitive data exposure |
| Configuration | Medium - security settings |
| Dependencies | Medium - supply chain |

---

## Workflow

### Phase 1: Change Enumeration

Get the full diff and changed files:

```bash
# List changed files
git diff <source>..<target> --name-only

# Get full diff
git diff <source>..<target>

# Get commit list
git log <source>..<target> --oneline
```

### Phase 2: Categorize Changes

For each changed file, categorize:

1. **Security-critical**: Auth, crypto, input validation, access control
2. **Security-relevant**: Error handling, logging, external calls
3. **Low-risk**: Documentation, comments, formatting

Focus detailed analysis on categories 1 and 2.

### Phase 3: Per-Change Analysis

For each security-relevant change:

1. **Understand the before state**
   - What was the original behavior?
   - What security properties did it have?

2. **Analyze the change**
   - What changed?
   - Why did it change? (commit message, PR description)
   - Does the change preserve security properties?

3. **Check for anti-patterns**
   - See [references/anti-patterns.md](skills/differential-review/references/anti-patterns.md) for common issues
   - Access control weakening
   - Validation removal or relaxation
   - Error swallowing
   - Timing attack introduction
   - Information leakage

4. **Consider edge cases**
   - Null/empty inputs
   - Boundary values
   - Concurrent access
   - Error conditions

### Phase 4: Cross-Change Analysis

After individual analysis:

1. **Interaction effects**: Do changes in different files interact?
2. **Cumulative impact**: Does the sum of changes create new risks?
3. **Missing changes**: Are there expected changes that are absent?

### Phase 5: Output Generation

Generate a structured report:

```markdown
# Differential Security Review

**Source:** <ref>
**Target:** <ref>
**Date:** <date>

## Summary

[1-2 paragraph overview]

## High-Risk Changes

### [File/Function Name]

**Change:** [Description]
**Risk:** [What could go wrong]
**Recommendation:** [Action needed]

## Medium-Risk Changes

[Same structure]

## Notes

[Additional observations, questions, areas needing clarification]
```

---

## Anti-Pattern Detection

Key patterns to watch for:

### Access Control

```diff
- if (!isAdmin(user)) revert();
+ // Removed admin check for testing
```

### Input Validation

```diff
- require(amount > 0 && amount <= MAX_AMOUNT);
+ require(amount > 0);
```

### Error Handling

```diff
- if (!success) revert TransferFailed();
+ success; // Ignore return value
```

### Cryptographic Changes

```diff
- hash = sha256(data + salt);
+ hash = sha256(data); // Removed salt
```

See [references/anti-patterns.md](skills/differential-review/references/anti-patterns.md) for comprehensive patterns.

---

## Integration with Other Skills

**audit-context-building:** For deep context before differential review

**fix-review:** When reviewing commits specifically against audit findings

**semgrep-rule-creator:** To create automated detection for found patterns

---

## Tips for Effective Reviews

**Do:**
- Read commit messages and PR descriptions for context
- Consider the change in context of the whole system
- Check for changes in dependencies
- Look for removed or weakened tests
- Consider timing and concurrency implications

**Don't:**
- Assume small changes are safe
- Trust that CI passing means secure
- Skip "obvious" refactors
- Ignore changes to test files
- Forget to check configuration changes
