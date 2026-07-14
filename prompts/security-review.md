# Security Review Prompt

## Purpose
Guide comprehensive security reviews covering authentication, authorization, input validation, data protection, and common vulnerabilities (OWASP Top 10).

## When to Use
- Security-sensitive feature development
- Pre-release security audit
- Incident post-mortem
- Third-party integration review

## Prompt Template

```markdown
I need a security review for:

## Component/Feature
[Name and description]

## Scope
- [ ] Authentication
- [ ] Authorization
- [ ] Input Validation
- [ ] Data Protection
- [ ] API Security
- [ ] Frontend Security
- [ ] Infrastructure

## Context
[What this feature does, what data it handles, who can access it]

## Code/Configuration
[Include relevant code, API endpoints, or configuration]

## Threat Model
[Known threats or attack vectors to consider]

## Review Requirements
Please analyze:
1. OWASP Top 10 vulnerabilities
2. Authentication/Authorization gaps
3. Input validation weaknesses
4. Data exposure risks
5. Dependency vulnerabilities
6. Configuration security
7. Logging and monitoring
```

## Security Checklist

### 🔐 Authentication

#### JWT/Token Security
- [ ] Tokens have expiration (not too long)
- [ ] Refresh token rotation implemented
- [ ] Tokens stored securely (HttpOnly cookies, not localStorage)
- [ ] Token signature verified on every request
- [ ] Algorithm whitelist (no `alg: none`)

```typescript
// ❌ Bad: Token in localStorage
localStorage.setItem('token', jwt);

// ✅ Good: HttpOnly cookie
res.cookie('token', jwt, {
  httpOnly: true,
  secure: true,
  sameSite: 'strict',
  maxAge: 3600000 // 1 hour
});
```

#### Password Security
- [ ] Passwords hashed with strong algorithm (bcrypt, Argon2)
- [ ] Salt is unique per password
- [ ] Minimum password strength enforced
- [ ] Password reset tokens expire
- [ ] Rate limiting on login attempts

```typescript
// ❌ Bad: Weak hashing
const hash = crypto.createHash('md5').update(password).digest('hex');

// ✅ Good: bcrypt with proper cost
const hash = await bcrypt.hash(password, 12);
```

### 🛡️ Authorization

#### Access Control
- [ ] Principle of least privilege applied
- [ ] Role-based access control (RBAC) implemented
- [ ] Resource ownership verified
- [ ] Authorization checked at every layer
- [ ] Default deny policy

```typescript
// ❌ Bad: No ownership check
app.delete('/api/segments/:id', async (req, res) => {
  await Segment.delete(req.params.id);
});

// ✅ Good: Verify ownership
app.delete('/api/segments/:id', async (req, res) => {
  const segment = await Segment.findById(req.params.id);
  if (segment.userId !== req.user.id) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  await segment.delete();
});
```

#### Insecure Direct Object Reference (IDOR)
- [ ] User cannot access other users' resources by changing IDs
- [ ] UUIDs used instead of sequential IDs
- [ ] Authorization middleware on all protected routes

### 🔍 Input Validation

#### SQL Injection Prevention
- [ ] Parameterized queries used (no string concatenation)
- [ ] ORM used correctly
- [ ] Input sanitization for raw queries

```typescript
// ❌ Bad: SQL injection vulnerable
const query = `SELECT * FROM users WHERE email = '${email}'`;

// ✅ Good: Parameterized query
const query = 'SELECT * FROM users WHERE email = ?';
db.query(query, [email]);
```

#### XSS Prevention
- [ ] User input escaped before rendering
- [ ] Content Security Policy (CSP) header set
- [ ] dangerouslySetInnerHTML avoided
- [ ] HTML sanitization library used if needed

```typescript
// ❌ Bad: XSS vulnerable
<div>{userInput}</div>

// ✅ Good: React escapes by default
<div>{sanitize(userInput)}</div>

// CSP Header
Content-Security-Policy: default-src 'self'; script-src 'self' 'nonce-{random}'
```

#### Command Injection
- [ ] User input never passed directly to shell
- [ ] Whitelist allowed commands
- [ ] Use language APIs instead of shell

```typescript
// ❌ Bad: Command injection
exec(`convert ${userFilename} output.png`);

// ✅ Good: Use library
const sharp = require('sharp');
await sharp(userFilename).toFile('output.png');
```

### 🔒 Data Protection

#### Sensitive Data
- [ ] PII encrypted at rest
- [ ] Sensitive data not logged
- [ ] Secrets not in code or git history
- [ ] API keys in environment variables
- [ ] Database credentials rotated

```typescript
// ❌ Bad: Secrets in code
const API_KEY = 'sk_live_abc123';

// ✅ Good: Environment variables
const API_KEY = process.env.API_KEY;
if (!API_KEY) throw new Error('API_KEY not configured');
```

#### Data Transmission
- [ ] HTTPS/TLS enforced
- [ ] HSTS header set
- [ ] Certificate validation not disabled
- [ ] Secure WebSocket (wss://) used

```typescript
// HSTS Header
Strict-Transport-Security: max-age=31536000; includeSubDomains
```

### 🌐 API Security

#### Rate Limiting
- [ ] Rate limits per endpoint
- [ ] Stricter limits for authentication
- [ ] Distributed rate limiting (Redis)
- [ ] 429 status returned when exceeded

```typescript
const rateLimit = require('express-rate-limit');

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 5, // 5 requests per window
  message: 'Too many login attempts'
});

app.post('/api/login', loginLimiter, loginHandler);
```

#### CORS Configuration
- [ ] Specific origins allowed (not `*`)
- [ ] Credentials handling configured correctly
- [ ] Preflight requests handled

```typescript
// ❌ Bad: Allow all origins
cors({ origin: '*', credentials: true })

// ✅ Good: Whitelist origins
cors({
  origin: ['https://app.contentsquare.com'],
  credentials: true,
  maxAge: 86400
})
```

### 🖥️ Frontend Security

#### Client-Side Storage
- [ ] No sensitive data in localStorage
- [ ] Session storage cleared on logout
- [ ] Cookies secured (HttpOnly, Secure, SameSite)

#### Third-Party Scripts
- [ ] Subresource Integrity (SRI) used
- [ ] Third-party scripts reviewed
- [ ] CSP blocks inline scripts

```html
<!-- ✅ Good: SRI hash -->
<script
  src="https://cdn.example.com/script.js"
  integrity="sha384-oqVuAfXRKap7fdgcCY5uykM6+R9GqQ8K/uxy9rx7HNQlGYl1kPzQho1wx4JwY8wC"
  crossorigin="anonymous"
></script>
```

### 📦 Dependencies

#### Vulnerability Scanning
- [ ] `npm audit` or `yarn audit` run regularly
- [ ] Dependabot/Renovate configured
- [ ] Known CVEs addressed
- [ ] Dependencies kept up to date

```bash
# Check for vulnerabilities
npm audit
npm audit fix

# Automate with CI
- run: npm audit --audit-level=high
```

#### Supply Chain Security
- [ ] Lock files committed (package-lock.json, yarn.lock)
- [ ] Dependencies from trusted sources
- [ ] Private packages authenticated

### 🏗️ Infrastructure

#### Environment Security
- [ ] Secrets in secret manager (not env files in git)
- [ ] Least privilege IAM roles
- [ ] Network segmentation
- [ ] Firewall rules configured

#### Logging & Monitoring
- [ ] Security events logged
- [ ] Anomaly detection configured
- [ ] Sensitive data not logged
- [ ] Logs retained and monitored

```typescript
// ❌ Bad: Log sensitive data
logger.info(`User login: ${email}, password: ${password}`);

// ✅ Good: Log security events only
logger.info(`Login attempt for user: ${userId}`, {
  ip: req.ip,
  userAgent: req.headers['user-agent'],
  success: true
});
```

## OWASP Top 10 (2021)

1. **A01: Broken Access Control** - Authorization flaws
2. **A02: Cryptographic Failures** - Sensitive data exposure
3. **A03: Injection** - SQL, command, XSS injection
4. **A04: Insecure Design** - Missing security requirements
5. **A05: Security Misconfiguration** - Default settings, verbose errors
6. **A06: Vulnerable Components** - Outdated dependencies
7. **A07: Authentication Failures** - Weak auth, session management
8. **A08: Data Integrity Failures** - Unverified software updates
9. **A09: Logging Failures** - Insufficient logging
10. **A10: Server-Side Request Forgery (SSRF)** - Unvalidated URLs

## Example Review

```markdown
## Component: User Segment Export API

POST /api/v1/segments/{id}/export

## Current Implementation
- Generates CSV file of user data matching segment
- Returns download URL
- Stores file in S3 bucket
- No authentication required currently (BUG!)

## Security Issues Found

### 🔴 Critical: Missing Authentication
No bearer token required. Anyone can export user data.

**Fix:**
```typescript
app.post('/api/v1/segments/:id/export',
  authenticateUser,  // Add this
  async (req, res) => { ... }
);
```

### 🔴 Critical: IDOR Vulnerability
User can export any segment by changing ID.

**Fix:**
```typescript
const segment = await Segment.findById(req.params.id);
if (segment.userId !== req.user.id) {
  return res.status(403).json({ error: 'Forbidden' });
}
```

### 🟡 High: PII Exposure
CSV contains unencrypted emails and names.

**Fix:**
- Encrypt CSV files in S3
- Add pre-signed URL with 5-minute expiration
- Log export events for audit

### 🟡 High: No Rate Limiting
Could trigger thousands of expensive exports.

**Fix:**
```typescript
const exportLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 10
});
```
```

## Tools & Resources

### Scanning Tools
- **OWASP ZAP** - Automated security testing
- **Burp Suite** - Manual penetration testing
- **npm audit** - Dependency scanning
- **Snyk** - Vulnerability detection
- **SonarQube** - Code security analysis

### Testing
```bash
# Dependency audit
npm audit --audit-level=moderate

# Docker image scanning
docker scan myimage:latest

# SAST scanning
semgrep --config=auto .
```

### References
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- [CWE Top 25](https://cwe.mitre.org/top25/)
- [Security Headers](https://securityheaders.com/)
