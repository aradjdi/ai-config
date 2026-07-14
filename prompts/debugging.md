# Debugging Prompt

Use this prompt to get AI assistance with debugging issues.

---

## Prompt Template

```
Load my profile from ~/.ai/PROFILE.md

I'm investigating a bug/issue and need help debugging.

## Symptoms
[What's happening? What's broken?]

## Expected Behavior
[What should happen instead?]

## Environment
- **Platform:** [e.g., Production, Staging, Local]
- **Browser/Runtime:** [if applicable]
- **Version:** [relevant version info]

## Evidence

### Logs
```
[Paste relevant logs]
```

### Error Messages
```
[Paste error messages]
```

### Metrics/Data
[Any relevant metrics, traces, or data]

## What I've Tried
- [Thing 1]
- [Thing 2]

## Context
[Brief explanation of the system/feature involved]

Please help me:
1. Form hypotheses about root causes
2. Suggest diagnostic steps
3. Narrow down the problem
4. Propose fixes
```

---

## Example Usage

```
Load my profile from ~/.ai/PROFILE.md

## Symptoms
Users report slow page loads (5-10 seconds) on the dashboard after we deployed
the new segment evaluation feature yesterday.

## Expected Behavior
Dashboard should load in < 1 second

## Environment
- **Platform:** Production (AWS)
- **Users affected:** ~20% of users
- **Started:** Yesterday 3pm after deploy

## Evidence

### Logs
```
2026-07-14T10:23:45 INFO Segment evaluation started user=123
2026-07-14T10:23:52 INFO Segment evaluation completed user=123 duration=7234ms
```

### Metrics
- P95 response time: 7.2s (was 800ms before deploy)
- Database query count per request: 150 (was 10 before)

## What I've Tried
- Checked database slow query log - seeing N+1 query pattern
- Checked APM traces - 95% of time spent in segment evaluation
- Rolled back partially but issue persists

## Context
We added real-time segment evaluation to the dashboard. Each user can be in
100+ segments. We check membership in all segments on page load.

Please help diagnose the root cause and suggest fixes.
```

---

## For Performance Issues

```
Load my profile from ~/.ai/PROFILE.md

## Performance Issue
[What's slow?]

## Measurements
- Current: [actual numbers]
- Expected: [target numbers]
- Change: [what changed recently?]

## Profiling Data
[Paste profiling results, traces, or flame graphs]

## System
[Architecture context]

Help me identify:
1. Where the bottleneck is
2. Why it's slow
3. How to optimize
```

---

## For Production Incidents

```
Load my profile from ~/.ai/PROFILE.md

🚨 PRODUCTION INCIDENT

## Impact
- [What's broken?]
- [How many users affected?]
- [Business impact?]

## Timeline
- [When did it start?]
- [What changed?]

## Current Status
- [What's the situation now?]

## Evidence
- Logs: [paste]
- Errors: [paste]
- Metrics: [describe]

## Immediate Actions Needed
Help me:
1. Find root cause quickly
2. Suggest immediate mitigations
3. Plan proper fix
```

---

## Tips

- Include actual data (logs, metrics, errors)
- Specify what changed recently (deploys, config, traffic)
- Describe what you've already tried
- Provide system context
- Be specific about symptoms and impact
- Include relevant code sections if known
