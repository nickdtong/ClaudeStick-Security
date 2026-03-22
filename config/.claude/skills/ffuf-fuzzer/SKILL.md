---
name: ffuf-fuzzer
description: Web fuzzing with ffuf. Use for directory/file discovery, parameter fuzzing, virtual host enumeration, and web application reconnaissance during authorized security testing.
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
---

# ffuf Web Fuzzer

Fast web fuzzer for discovering hidden content and testing web applications.

## When to Use

- Directory and file discovery
- Virtual host enumeration
- Parameter fuzzing
- API endpoint discovery
- POST data fuzzing
- Header fuzzing

## When NOT to Use

- Without explicit authorization
- Against production systems without permission
- For denial of service
- Vulnerability exploitation (use specific tools)

## Tool Location

```
tools/ffuf/ffuf.exe
```

## Quick Start

### Directory Discovery

```bash
# Basic directory brute force
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt

# Filter by status code
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -mc 200,301,302

# Filter out 404s
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -fc 404
```

### File Discovery

```bash
# With extension
tools/ffuf/ffuf.exe -u https://target.com/FUZZ.php -w wordlist.txt

# Multiple extensions
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -e .php,.html,.txt,.bak
```

## Common Use Cases

### 1. Directory Brute Force

```bash
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w /path/to/directory-list.txt \
    -mc 200,301,302,403 \
    -o results.json
```

### 2. Virtual Host Discovery

```bash
tools/ffuf/ffuf.exe -u https://target.com \
    -H "Host: FUZZ.target.com" \
    -w subdomains.txt \
    -fs 4242  # Filter by response size
```

### 3. Parameter Discovery

```bash
# GET parameters
tools/ffuf/ffuf.exe -u "https://target.com/page?FUZZ=test" \
    -w parameters.txt \
    -fs 1234  # Filter baseline size

# POST parameters
tools/ffuf/ffuf.exe -u https://target.com/login \
    -X POST \
    -d "username=admin&FUZZ=test" \
    -w parameters.txt
```

### 4. API Endpoint Discovery

```bash
tools/ffuf/ffuf.exe -u https://api.target.com/v1/FUZZ \
    -w api-endpoints.txt \
    -mc 200,201,401,403 \
    -H "Authorization: Bearer TOKEN"
```

### 5. Subdomain Enumeration

```bash
tools/ffuf/ffuf.exe -u https://FUZZ.target.com \
    -w subdomains.txt \
    -mc 200 \
    -o subdomains.json
```

## Key Options

### Filtering Results

| Option | Description | Example |
|--------|-------------|---------|
| `-mc` | Match status codes | `-mc 200,301,302` |
| `-fc` | Filter status codes | `-fc 404,403` |
| `-ms` | Match response size | `-ms 1234` |
| `-fs` | Filter response size | `-fs 0` |
| `-mw` | Match word count | `-mw 50` |
| `-fw` | Filter word count | `-fw 10` |
| `-ml` | Match line count | `-ml 100` |
| `-fl` | Filter line count | `-fl 5` |
| `-mr` | Match regex | `-mr "admin"` |
| `-fr` | Filter regex | `-fr "not found"` |

### Performance

| Option | Description | Example |
|--------|-------------|---------|
| `-t` | Threads | `-t 50` |
| `-rate` | Requests per second | `-rate 100` |
| `-p` | Delay between requests | `-p 0.1` |
| `-timeout` | HTTP timeout | `-timeout 10` |

### Output

| Option | Description | Example |
|--------|-------------|---------|
| `-o` | Output file | `-o results.json` |
| `-of` | Output format | `-of json,csv,html` |
| `-v` | Verbose | `-v` |
| `-s` | Silent (no banner) | `-s` |

### Request Options

| Option | Description | Example |
|--------|-------------|---------|
| `-X` | HTTP method | `-X POST` |
| `-H` | Header | `-H "Cookie: session=abc"` |
| `-d` | POST data | `-d "user=FUZZ"` |
| `-b` | Cookie | `-b "session=abc"` |
| `-r` | Follow redirects | `-r` |
| `-x` | Proxy | `-x http://127.0.0.1:8080` |

## Wordlists

### Common Locations

| Wordlist | Use Case |
|----------|----------|
| SecLists/Discovery/Web-Content/directory-list-2.3-medium.txt | Directory discovery |
| SecLists/Discovery/Web-Content/common.txt | Quick common paths |
| SecLists/Discovery/DNS/subdomains-top1million-5000.txt | Subdomain enumeration |
| SecLists/Discovery/Web-Content/api/api-endpoints.txt | API discovery |
| SecLists/Fuzzing/fuzz-Bo0oM.txt | General fuzzing |

### Custom Wordlists

```bash
# Generate numbers
seq 1 1000 > numbers.txt

# Combine wordlists
cat list1.txt list2.txt | sort -u > combined.txt
```

## Advanced Usage

### Multiple Fuzzing Points

```bash
# Two FUZZ keywords
tools/ffuf/ffuf.exe -u https://target.com/FUZZ1/FUZZ2 \
    -w dirs.txt:FUZZ1 \
    -w files.txt:FUZZ2
```

### Authentication

```bash
# Basic auth
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w wordlist.txt \
    -H "Authorization: Basic YWRtaW46cGFzc3dvcmQ="

# Bearer token
tools/ffuf/ffuf.exe -u https://api.target.com/FUZZ \
    -w wordlist.txt \
    -H "Authorization: Bearer eyJ..."

# Cookie session
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w wordlist.txt \
    -b "PHPSESSID=abc123"
```

### Recursive Scanning

```bash
# Not built-in, but can script
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -o dirs.json

# Then scan each found directory
for dir in $(jq -r '.results[].input.FUZZ' dirs.json); do
    tools/ffuf/ffuf.exe -u "https://target.com/$dir/FUZZ" -w wordlist.txt
done
```

### Through Proxy (Burp)

```bash
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w wordlist.txt \
    -x http://127.0.0.1:8080
```

## Output Formats

### JSON (Default)

```bash
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -o results.json
```

### CSV

```bash
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -o results.csv -of csv
```

### HTML Report

```bash
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -o results.html -of html
```

## Calibration

Auto-calibrate filters based on baseline:

```bash
# Auto-calibrate (recommended)
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w wordlist.txt \
    -ac  # Auto-calibrate filters
```

## Tips

1. **Start slow** with `-rate 10` to avoid detection/blocking
2. **Use -ac** for auto-calibration on new targets
3. **Filter noise** - find baseline response and filter it
4. **Save results** with `-o` for later analysis
5. **Use proxy** with `-x` for traffic inspection
6. **Check robots.txt** manually for hints
7. **Try multiple wordlists** for comprehensive coverage

## Common Issues

| Issue | Solution |
|-------|----------|
| Too many results | Add filters (-fs, -fc, -fw) |
| Getting blocked | Reduce rate, add delays |
| Missing results | Check filters aren't too aggressive |
| SSL errors | Add `-k` to ignore cert errors |
| Encoding issues | URL-encode payloads |

## Integration

### With Burp Suite

```bash
# Send through Burp for analysis
tools/ffuf/ffuf.exe -u https://target.com/FUZZ \
    -w wordlist.txt \
    -x http://127.0.0.1:8080 \
    -replay-proxy http://127.0.0.1:8080
```

### Export for Further Testing

```bash
# Get list of found paths
tools/ffuf/ffuf.exe -u https://target.com/FUZZ -w wordlist.txt -o results.json
jq -r '.results[].url' results.json > found_urls.txt
```
