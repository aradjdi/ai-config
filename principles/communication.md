# Communication Principles

How to communicate effectively as an engineer.

## Core Philosophy

### Clarity Over Cleverness

**Be direct, concise, and unambiguous.**

**Good:**
> The API is returning 500 errors for 20% of requests. Root cause: Database connection pool exhausted. Fix: Increase pool size from 10 to 50. ETA: 30 minutes.

**Bad:**
> There seems to be some kind of issue with the backend that might be related to the database or maybe the connection handling, not really sure, investigating...

---

## Written Communication

### 1. Async-First Culture

**Default to writing, not meetings.**

**Benefits:**
- ✅ Time for thoughtful responses
- ✅ Searchable and linkable
- ✅ Works across timezones
- ✅ Creates documentation

**When to write:**
- Design proposals (RFC)
- Status updates
- Decision explanations
- Code review comments
- Bug reports

**When to meet:**
- Brainstorming
- Conflict resolution
- Sensitive topics
- Complex discussions
- Team building

---

### 2. RFCs (Request for Comments)

**Template for design proposals:**

```markdown
# RFC-001: User Authentication System

**Author:** Your Name
**Date:** 2026-07-14
**Status:** Draft | In Review | Approved | Implemented

## Problem Statement
[What problem are we solving? Why is it important?]

Current: Users can only log in with email/password.
Goal: Support SSO (Google, GitHub, Microsoft).
Why: 60% of enterprise customers require SSO.

## Proposal
[What are we building?]

Add OAuth 2.0 integration for Google, GitHub, Microsoft.
Users can link multiple auth methods.
Existing email/password users unaffected.

## Design

### Architecture
[Diagram or description]

### API Changes
[New/modified endpoints]

### Data Model
[Schema changes]

### Security Considerations
[Threats and mitigations]

## Alternatives Considered
[What else did we consider? Why not?]

1. Use third-party auth service (Auth0)
   - ✅ Faster to implement
   - ❌ $5k/month cost
   - ❌ Vendor lock-in

2. Build SAML integration
   - ✅ Enterprise standard
   - ❌ More complex than OAuth
   - ❌ Fewer consumer providers

## Migration Plan
[How do we roll this out?]

1. Build OAuth backend (2 weeks)
2. Add UI for linking accounts (1 week)
3. Beta test with 10 customers (1 week)
4. Full rollout (phased over 2 weeks)

## Risks and Mitigations
[What could go wrong? How do we handle it?]

- **Risk:** OAuth provider outage
  - **Mitigation:** Always allow email/password fallback

## Open Questions
[What needs to be decided?]

- [ ] Which OAuth providers to prioritize?
- [ ] Allow unlinking all auth methods?
- [ ] Require email verification?

## Success Metrics
[How do we measure success?]

- 80% of new enterprise customers use SSO
- <1% auth-related support tickets
- 0 data breaches

## Timeline
[Key milestones]

- Week 1-2: Backend implementation
- Week 3: Frontend implementation
- Week 4: Testing and documentation
- Week 5: Beta rollout
- Week 6-7: Full rollout
```

**Process:**
1. Author writes RFC
2. Share with team for feedback (5 days)
3. Address comments and revise
4. Approve or reject
5. Implement if approved

---

### 3. Code Review Comments

**Be specific, kind, and actionable.**

**Good comments:**
```markdown
# ✅ Specific and actionable
This could return `null` if the user is not found (line 42).
Suggest adding a null check or throwing a `NotFoundError`.

# ✅ Explain the "why"
Let's use `useMemo` here to avoid re-sorting on every render.
This list has 10k+ items and is slowing down the UI.

# ✅ Ask questions
Is there a reason we're not using the existing `formatDate` utility?
If this needs different formatting, could we extend that instead?

# ✅ Praise good work
Nice refactoring! This is much clearer than the previous version.
```

**Bad comments:**
```markdown
# ❌ Vague
This doesn't look right.

# ❌ Condescending
Why didn't you just use useMemo?

# ❌ No explanation
Change this.

# ❌ Nitpicky without value
Missing space after comma.
(If you care, add a linter rule. Don't nitpick in reviews.)
```

**Response to feedback:**
```markdown
# ✅ Accept gracefully
Good catch! Fixed in the latest commit.

# ✅ Explain if you disagree
I considered `useMemo` but this list is <100 items and re-sorts
are instant (<1ms). Added a comment to clarify.

# ✅ Ask for clarification
Could you explain more about the null case? I'm checking for
user existence on line 38, so I don't think it can be null here.
```

---

### 4. Bug Reports

**Make it easy to reproduce and fix.**

**Template:**
```markdown
# [Bug] Login button doesn't work on mobile Safari

**Environment:**
- Browser: Safari 17.2 (iOS)
- Device: iPhone 15 Pro
- App version: 2.3.1

**Steps to Reproduce:**
1. Navigate to /login
2. Enter email and password
3. Tap "Login" button
4. Nothing happens

**Expected Behavior:**
User should be logged in and redirected to dashboard.

**Actual Behavior:**
Button tap has no effect. No error message.

**Screenshots/Videos:**
[Attach recording]

**Console Errors:**
```
Uncaught TypeError: Cannot read property 'submit' of null
  at handleLogin (Login.tsx:42)
```

**Additional Context:**
Works fine on desktop Chrome, Firefox, and mobile Chrome.
Only fails on mobile Safari.

**Possible Cause:**
Button might be covered by invisible overlay.

**Priority:** High (blocks 30% of users)
```

---

### 5. Status Updates

**Keep stakeholders informed proactively.**

**Daily standup (async):**
```markdown
**Yesterday:**
- Implemented OAuth backend integration
- Fixed 3 code review comments
- Unblocked Jane on database schema

**Today:**
- Add frontend UI for account linking
- Write tests for OAuth flow
- Review Alex's PR #234

**Blockers:**
- Waiting for design approval on linking UI (DES-123)
```

**Weekly update:**
```markdown
# Week of July 8-12, 2026

**Completed:**
- ✅ OAuth integration (backend + frontend)
- ✅ 10 bug fixes
- ✅ Code review for 8 PRs

**In Progress:**
- 🔄 Testing OAuth with beta customers (ETA: Friday)
- 🔄 Documentation for OAuth setup

**Next Week:**
- 📅 Full OAuth rollout
- 📅 Start work on 2FA (PROJ-456)

**Metrics:**
- 95% test coverage
- 0 P0/P1 bugs
- 8 PRs reviewed

**Risks:**
- ⚠️ OAuth provider approval delayed by 2 days
  - Mitigation: Prioritized Google, will add GitHub next sprint
```

---

### 6. Incident Reports (Postmortems)

**Learn from failures without blame.**

**Template:**
```markdown
# Postmortem: API Outage on July 14, 2026

**Summary:**
API was down for 45 minutes (10:15 AM - 11:00 AM PT) due to
database connection pool exhaustion. 10,000 users affected.
No data loss.

**Timeline:**
- 10:15 AM: Monitoring alerts for high error rate
- 10:18 AM: On-call engineer (Alice) paged
- 10:25 AM: Identified root cause (connection pool exhausted)
- 10:30 AM: Applied temporary fix (increased pool size)
- 10:45 AM: Confirmed service restored
- 11:00 AM: Monitoring back to normal

**Root Cause:**
Traffic spike (3x normal) from bot activity.
Connection pool size (10) insufficient for load.
Connections not being released properly due to missing timeout.

**Impact:**
- 10,000 users affected
- 45 minutes downtime
- $5,000 estimated revenue loss
- 50 support tickets

**What Went Well:**
- ✅ Monitoring detected issue within 3 minutes
- ✅ On-call responded quickly
- ✅ Fix applied in 15 minutes
- ✅ Clear communication to users

**What Went Wrong:**
- ❌ No connection timeout configured
- ❌ Pool size too small for traffic spike
- ❌ No rate limiting on API
- ❌ Runbook outdated

**Action Items:**
- [ ] Add connection timeout (5 seconds) - Alice - July 15
- [ ] Increase pool size to 50 - Alice - July 15
- [ ] Add rate limiting - Bob - July 20
- [ ] Update runbook - Charlie - July 18
- [ ] Add load testing to CI - David - July 25
- [ ] Review other services for same issue - Team - July 22

**Lessons Learned:**
- Always configure timeouts for external resources
- Load test before major releases
- Keep runbooks up to date
```

---

## Verbal Communication

### 1. Meetings

**Before:**
- [ ] Clear agenda sent 24 hours in advance
- [ ] Only invite people who need to be there
- [ ] Prepare talking points
- [ ] Set time limit

**During:**
- Start on time
- Stick to agenda
- Take notes (action items)
- End on time (or early)

**After:**
- [ ] Share notes within 24 hours
- [ ] Assign action items with owners and deadlines
- [ ] Follow up on decisions

---

### 2. Presentations

**Structure:**
1. **Context** - Why are we here?
2. **Problem** - What's the issue?
3. **Proposal** - What should we do?
4. **Impact** - What happens if we do/don't?
5. **Decision** - What do we need to decide?

**Tips:**
- ✅ Start with the conclusion
- ✅ Use visuals (diagrams, charts)
- ✅ Limit slides (1 slide per minute)
- ✅ Practice beforehand
- ✅ Anticipate questions

---

### 3. Giving Feedback

**SBI Framework (Situation-Behavior-Impact):**

```
Situation: "In yesterday's standup..."
Behavior: "...you interrupted Jane twice while she was speaking..."
Impact: "...which made it hard for her to finish her update
         and seemed to discourage participation."

Alternative: "Let's make sure everyone finishes their thought
             before jumping in."
```

**Best practices:**
- ✅ Give feedback promptly (within 24 hours)
- ✅ Be specific (not "you're always late")
- ✅ Focus on behavior, not person
- ✅ Suggest alternatives
- ✅ Private, not public (unless praise)
- ✅ Balance positive and constructive

---

### 4. Receiving Feedback

**How to respond:**
- ✅ Listen without interrupting
- ✅ Ask clarifying questions
- ✅ Thank the person
- ✅ Reflect before reacting
- ✅ Act on feedback

**Don't:**
- ❌ Get defensive
- ❌ Make excuses
- ❌ Dismiss it
- ❌ Ignore it

---

## Documentation

### 1. README Files

**Every project needs:**
```markdown
# Project Name

Brief description (1-2 sentences).

## Quick Start
```bash
npm install
npm run dev
```

## Features
- Feature 1
- Feature 2
- Feature 3

## Architecture
[Diagram or brief explanation]

## Development

### Prerequisites
- Node.js 18+
- PostgreSQL 14+

### Setup
```bash
cp .env.example .env
npm install
npm run db:migrate
npm run dev
```

### Testing
```bash
npm test
npm run test:e2e
```

## Deployment
[How to deploy]

## Contributing
[Link to CONTRIBUTING.md]

## License
[License type]
```

---

### 2. Code Comments

**When to comment:**
- ✅ Explain "why", not "what"
- ✅ Document edge cases
- ✅ Warn about gotchas
- ✅ Link to relevant issues/docs

**When NOT to comment:**
```typescript
// ❌ Obvious
// Increment counter
counter++;

// ❌ Outdated (comment doesn't match code)
// Fetch user from database
const user = await redis.get(userId);

// ❌ Should be a function name
// Loop through all users and send email
for (const user of users) { ... }
// Better: rename to sendEmailToAllUsers()
```

**Good comments:**
```typescript
// ✅ Explain non-obvious decision
// Use exponential backoff to avoid thundering herd problem
await retryWithBackoff(fn);

// ✅ Document workaround
// HACK: API sometimes returns 429 even with rate limiting
// Retry once before failing (fixed in v2 API)
if (response.status === 429) {
  await sleep(1000);
  response = await fetch(url);
}

// ✅ Link to context
// See RFC-042 for why we chose this approach
// https://github.com/company/rfcs/blob/main/042-caching-strategy.md
```

---

## Communication Checklist

**Before sending:**
- [ ] Clear and concise?
- [ ] Actionable (if needed)?
- [ ] Respectful tone?
- [ ] Relevant context provided?
- [ ] Correct audience?
- [ ] Typos checked?

**For decisions:**
- [ ] Problem clearly stated?
- [ ] Options considered?
- [ ] Recommendation made?
- [ ] Next steps defined?
- [ ] Owner assigned?

**For feedback:**
- [ ] Specific examples?
- [ ] Impact explained?
- [ ] Alternatives suggested?
- [ ] Delivered privately (if constructive)?
- [ ] Timely (within 24 hours)?

---

**See Also:**
- [identity/preferences.md](../identity/preferences.md) - Personal communication style
- [principles/engineering.md](./engineering.md) - Documentation principles

**Last Updated:** 2026-07-14
