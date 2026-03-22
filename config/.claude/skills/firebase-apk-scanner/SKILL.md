---
name: firebase-apk-scanner
description: >
  Scans Android APKs for Firebase misconfigurations and exposed credentials.
  Use when analyzing Android apps for Firebase security issues, checking for
  exposed API keys, or auditing mobile app Firebase configurations.
allowed-tools:
  - Bash
  - Read
  - Grep
  - Glob
---

# Firebase APK Scanner

Automated scanning of Android APKs for Firebase misconfigurations and exposed credentials.

## When to Use

- Analyzing Android APKs for Firebase security issues
- Checking for exposed Firebase API keys and configurations
- Mobile app security assessments
- Bug bounty hunting on Android apps

## When NOT to Use

- iOS app analysis (different extraction process)
- Web application Firebase audits (inspect network traffic instead)
- General Android reverse engineering (use dedicated RE tools)

---

## Prerequisites

Required tools:

```bash
# Check if tools are installed
command -v apktool >/dev/null && echo "apktool: installed" || echo "apktool: NOT installed"
command -v jadx >/dev/null && echo "jadx: installed" || echo "jadx: NOT installed"
```

**apktool** - APK decompilation
```bash
# macOS
brew install apktool

# Linux
apt install apktool
```

**jadx** - DEX to Java decompiler (optional, for deeper analysis)
```bash
# macOS
brew install jadx

# Linux - download from https://github.com/skylot/jadx/releases
```

---

## Quick Reference

### Firebase Configuration Files

| File | Location | Contains |
|------|----------|----------|
| google-services.json | assets/, res/raw/ | API keys, project IDs |
| GoogleService-Info.plist | Extracted from res/ | iOS config (rare in APKs) |
| strings.xml | res/values/ | Hardcoded keys |

### Critical Firebase Keys

| Key | Risk if Exposed |
|-----|-----------------|
| API Key | Can access Firebase services |
| Database URL | Direct database access |
| Storage Bucket | File access |
| Project ID | Identify target project |
| GCM/FCM Sender ID | Push notification abuse |

---

## Workflow

### Phase 1: APK Extraction

```bash
# Create working directory
mkdir -p firebase_scan && cd firebase_scan

# Decompile APK
apktool d target.apk -o decompiled

# Alternative: unzip for quick inspection
unzip -q target.apk -d extracted
```

### Phase 2: Find Firebase Configuration

```bash
# Search for google-services.json
find decompiled -name "google-services.json" -o -name "GoogleService-Info.plist"

# Search for Firebase URLs in all files
grep -r "firebaseio.com" decompiled/
grep -r "firebase.google.com" decompiled/
grep -r "firebasestorage.googleapis.com" decompiled/

# Search for API keys in strings.xml
grep -i "api_key\|apikey\|firebase" decompiled/res/values/strings.xml

# Search for hardcoded keys in smali
grep -r "AIza[0-9A-Za-z_-]\{35\}" decompiled/
```

### Phase 3: Extract Configuration

If google-services.json found:

```bash
# Pretty print the config
cat decompiled/assets/google-services.json | python3 -m json.tool
```

Extract these values:
- `project_info.project_id`
- `project_info.firebase_url`
- `project_info.storage_bucket`
- `client[].api_key[].current_key`
- `client[].client_info.mobilesdk_app_id`

### Phase 4: Test Firebase Security

**Database Rules Check:**
```bash
# Check if database is readable without auth
curl "https://<PROJECT_ID>.firebaseio.com/.json"

# Expected secure response: {"error":"Permission denied"}
# Vulnerable response: actual data or {}
```

**Storage Bucket Check:**
```bash
# Check storage bucket permissions
curl "https://firebasestorage.googleapis.com/v0/b/<BUCKET>/o"

# Expected secure response: 403 or requires auth
# Vulnerable response: file listing
```

**Firestore Check:**
```bash
# Check Firestore (if used)
curl "https://firestore.googleapis.com/v1/projects/<PROJECT_ID>/databases/(default)/documents"
```

### Phase 5: Deeper Analysis (Optional)

Use jadx for Java source analysis:

```bash
# Decompile to Java
jadx -d jadx_out target.apk

# Search decompiled Java for Firebase usage
grep -r "FirebaseDatabase\|FirebaseAuth\|FirebaseStorage" jadx_out/
```

Look for:
- Custom authentication implementations
- Security rules bypasses
- Admin SDK usage in client code
- Hardcoded admin credentials

---

## Common Misconfigurations

### 1. Open Database Rules

```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```

**Impact:** Anyone can read/write all data

### 2. Open Storage Rules

```
allow read, write: if true;
```

**Impact:** Anyone can access/modify files

### 3. Exposed Admin Credentials

```java
// Found in decompiled code
FirebaseOptions options = new FirebaseOptions.Builder()
    .setCredentials(GoogleCredentials.fromStream(
        new FileInputStream("service-account.json")))
    .build();
```

**Impact:** Full administrative access

### 4. Insecure Custom Auth

```java
// Client-side "validation"
if (user.email.endsWith("@company.com")) {
    grantAdminAccess();
}
```

**Impact:** Trivially bypassable

---

## Output Format

Generate a report:

```markdown
# Firebase Security Scan Report

**APK:** [filename]
**Package:** [com.example.app]
**Date:** [date]

## Configuration Found

**Project ID:** [project-id]
**Database URL:** [url]
**Storage Bucket:** [bucket]
**API Keys:** [list]

## Security Findings

### [CRITICAL/HIGH/MEDIUM/LOW] Finding Title

**Issue:** [Description]
**Location:** [File path or URL]
**Evidence:** [Proof]
**Impact:** [What an attacker could do]
**Recommendation:** [How to fix]

## Test Results

| Test | Result | Notes |
|------|--------|-------|
| Database read | VULNERABLE/SECURE | [details] |
| Storage access | VULNERABLE/SECURE | [details] |
| Firestore access | VULNERABLE/SECURE | [details] |

## Recommendations

[Summary of fixes needed]
```

---

## Rationalizations (Do Not Skip)

| Rationalization | Why It's Wrong | Required Action |
|-----------------|----------------|-----------------|
| "It's just an API key" | API keys can access services | Test what the key can do |
| "The app requires login" | Client-side auth is bypassable | Test backend directly |
| "It's a debug build" | Debug configs often match prod | Report anyway |
| "Rules are probably secure" | Many projects have open rules | Always test |

---

## Resources

- [Firebase Security Rules](https://firebase.google.com/docs/rules)
- [Firebase Security Checklist](https://firebase.google.com/docs/rules/security-checklist)
- [APKTool Documentation](https://ibotpeaches.github.io/Apktool/)
- [jadx GitHub](https://github.com/skylot/jadx)
