# Incident Response Prompt

Use this prompt for production incident investigation and resolution.

## Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Debugger agent from ~/.ai/agents/debugger.md
We have a production incident: [brief description]
Follow the incident response process.
```

## Incident Response Process

### Phase 1: Triage (First 5 minutes)

**Prompt:**
```
PRODUCTION INCIDENT

**Symptoms:**
- [What users are experiencing]
- [Error messages, if any]
- [When it started]
- [Affected services/features]

**Initial Data:**
- [Monitoring alerts]
- [Recent deployments]
- [External factors (e.g., traffic spike)]

Help me:
1. Assess severity (P0/P1/P2)
2. Form initial hypothesis
3. Identify quick wins (cache flush, rollback, etc.)
4. Determine investigation steps
```

**Severity Levels:**
- **P0 (Critical)**: Complete outage, all users affected, revenue impacted
- **P1 (High)**: Major feature down, many users affected
- **P2 (Medium)**: Degraded performance, some users affected
- **P3 (Low)**: Minor issue, few users affected

---

### Phase 2: Mitigation (First 30 minutes)

**Focus: Stop the bleeding first, debug later**

**Prompt:**
```
We need to mitigate immediately.

**Current State:**
- [What's broken]
- [Impact on users]

**Available Actions:**
- Rollback deployment?
- Disable feature flag?
- Scale up resources?
- Restart services?
- Failover to backup?

For each option:
1. What does it fix?
2. What are the risks?
3. How long will it take?

Recommend the fastest, safest mitigation.
```

**Common Mitigations:**
```
| Action | Time | Risk | When to Use |
|--------|------|------|-------------|
| Rollback | 5-10 min | Low | Recent bad deploy |
| Feature flag disable | 2-5 min | Low | Specific feature broken |
| Restart service | 2-5 min | Medium | Memory leak, stuck state |
| Scale up | 5-15 min | Low | Resource exhaustion |
| Cache flush | 1-2 min | Low | Stale cache data |
| Failover | 5-10 min | Medium | Regional outage |
```

---

### Phase 3: Investigation (After mitigation)

**Prompt:**
```
Incident mitigated. Now let's find root cause.

**What we know:**
- [Timeline of events]
- [What we changed to mitigate]
- [Current system state]

**Available Data:**
- Application logs: [link or sample]
- Monitoring dashboards: [link]
- APM traces: [link]
- Database slow queries: [link]
- Error tracking (Sentry): [link]

Help me:
1. Form hypotheses (what could cause this?)
2. Prioritize investigation steps
3. Identify data to collect
4. Narrow down root cause
```

**Investigation Checklist:**
```
□ Check recent deployments (last 24h)
□ Check monitoring dashboards (CPU, memory, latency, errors)
□ Check application logs (errors, warnings)
□ Check APM traces (slow requests, bottlenecks)
□ Check database performance (slow queries, locks)
□ Check external dependencies (APIs, databases)
□ Check infrastructure (network, disk, DNS)
□ Check recent config changes
□ Check traffic patterns (spike, anomaly)
```

---

### Phase 4: Root Cause Analysis

**Prompt:**
```
We suspect: [hypothesis]

**Evidence:**
- [Data supporting hypothesis]
- [Timeline correlation]

Help me:
1. Validate this hypothesis
2. Identify contributing factors
3. Explain exactly why it happened
4. Reproduce the issue (if safe)
5. Verify the fix will work
```

**5 Whys Technique:**
```
Problem: API requests timing out

Why? → Database queries are slow
Why? → Missing index on users table
Why? → Recent migration didn't add index
Why? → Migration PR didn't run against prod-size data
Why? → No performance testing in CI/CD

Root Cause: No performance testing in pipeline
```

---

### Phase 5: Resolution

**Prompt:**
```
Root cause identified: [cause]

Proposed fix: [description]

Help me:
1. Evaluate fix (will it work?)
2. Identify risks (what could go wrong?)
3. Plan deployment (how to roll out safely?)
4. Define validation (how to verify it works?)
5. Consider fallback (if fix doesn't work?)
```

**Fix Validation Checklist:**
```
□ Fix tested in dev environment
□ Fix tested in staging (prod-like data)
□ Load tested (if performance issue)
□ Rollback plan prepared
□ Monitoring in place to verify fix
□ Team notified of deployment
□ On-call ready to respond if issue recurs
```

---

### Phase 6: Post-Incident Review

**Prompt:**
```
Incident resolved. Let's conduct a post-incident review.

Help me write:
1. Incident timeline
2. Root cause explanation
3. What went well
4. What could be improved
5. Action items to prevent recurrence

Format as a blameless post-mortem.
```

## Templates

### Incident Status Update

```
**Incident Status Update - [HH:MM UTC]**

**Status:** [Investigating / Mitigating / Resolved / Monitoring]

**Impact:**
- [Who's affected]
- [What's broken]
- [Estimated affected users]

**Timeline:**
- [HH:MM] - Incident detected
- [HH:MM] - Team notified
- [HH:MM] - Mitigation applied
- [HH:MM] - Service restored

**Current Actions:**
- [What we're doing now]

**Next Update:** [In X minutes]
```

---

### Post-Incident Report (Blameless)

```markdown
# Incident Report: [Title]

**Date:** [YYYY-MM-DD]
**Duration:** [Start time - End time (total hours)]
**Severity:** [P0/P1/P2]
**Responders:** [Names]

## Summary
[2-3 sentences: what happened, impact, resolution]

## Impact
- **Users Affected:** [number or percentage]
- **Services Affected:** [list]
- **Revenue Impact:** [if applicable]
- **Customer-Facing:** [Yes/No]

## Timeline

| Time (UTC) | Event |
|------------|-------|
| 14:23 | First alert: API latency P95 > 5s |
| 14:25 | Engineer paged, incident declared |
| 14:30 | Investigation started |
| 14:35 | Root cause identified: Missing DB index |
| 14:40 | Mitigation: Added index to production DB |
| 14:45 | Service fully restored |
| 14:50 | Monitoring confirmed normal operation |

## Root Cause
[Detailed technical explanation of what went wrong and why]

**Trigger:** [What initiated the incident]

**Contributing Factors:**
1. [Factor 1]
2. [Factor 2]

## Resolution
[What we did to fix it]

## Detection
**How we detected it:**
- [Monitoring alert, user report, etc.]

**Time to detect:** [Duration from start to detection]

## What Went Well
1. [Something positive]
2. [Something positive]

## What Didn't Go Well
1. [Something to improve]
2. [Something to improve]

## Action Items

| Action | Owner | Due Date | Status |
|--------|-------|----------|--------|
| Add performance tests to CI | @alice | 2026-08-01 | Open |
| Improve monitoring for X | @bob | 2026-07-25 | Open |
| Document runbook for Y | @charlie | 2026-07-30 | Open |

## Lessons Learned
[Key takeaways for the team]
```

## Common Incident Patterns

### 1. Slow Database Queries

**Symptoms:**
- High API latency
- Database CPU at 100%
- Slow query log showing same query

**Investigation:**
```sql
-- Find slow queries
SELECT query, mean_exec_time, calls
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;

-- Check for missing indexes
EXPLAIN ANALYZE SELECT ...;
```

**Mitigation:**
- Add missing index
- Optimize query
- Add query timeout
- Scale up database

---

### 2. Memory Leak

**Symptoms:**
- Memory usage increasing over time
- OOMKilled containers
- Slow performance, then crash

**Investigation:**
- Heap dump analysis
- Memory profiling
- Check for global state
- Check for event listener leaks

**Mitigation:**
- Restart services (short-term)
- Fix leak (long-term)
- Add memory monitoring

---

### 3. Rate Limit Exceeded

**Symptoms:**
- 429 errors from external API
- Requests timing out
- Dependency failure alerts

**Investigation:**
- Check API quota usage
- Review request patterns
- Identify which service is making calls

**Mitigation:**
- Implement backoff/retry
- Add caching
- Request quota increase
- Batch requests

---

### 4. Deployment Rollout Issue

**Symptoms:**
- Errors spike after deployment
- New code not working as expected
- Only affecting some users

**Investigation:**
- Check deployment logs
- Compare old vs new version behavior
- Review recent code changes

**Mitigation:**
- Rollback deployment
- Fix issue, redeploy
- Use feature flags next time

---

### 5. Traffic Spike

**Symptoms:**
- Latency increasing
- Error rate increasing
- Resources at capacity

**Investigation:**
- Check traffic source (DDoS? Marketing campaign?)
- Identify bottleneck (API, DB, cache)

**Mitigation:**
- Scale up resources
- Enable rate limiting
- Add caching
- Implement backpressure

## Communication Templates

### Slack Update (During Incident)

```
🚨 **INCIDENT - P0** 🚨

**What:** API is timing out for all users
**Impact:** All users unable to access dashboard
**Status:** Investigating
**ETA:** Unknown

**Current Actions:**
- Checking recent deployments
- Reviewing logs

**War Room:** #incident-2026-07-15

Updates every 10 minutes or when status changes.
```

---

### Customer-Facing Status Update

```
We're currently experiencing issues with [service].

**What's happening:**
Some users may see [symptom].

**Impact:**
[Affected features/users]

**Status:**
Our team is actively working on a fix.

**Next update:**
We'll update this in [X] minutes or when resolved.

We apologize for the inconvenience.
```

## Prevention Checklist

After resolving, ask:

```
□ Can we detect this earlier? (Add monitoring/alerting)
□ Can we prevent this? (Add validation/tests)
□ Can we mitigate faster? (Improve runbooks)
□ Can we reduce impact? (Add circuit breaker/graceful degradation)
□ Can we automate response? (Auto-rollback, auto-scale)
□ Do we need to change process? (Deploy windows, review process)
```

---

**Remember:**
- **Stay calm** - Panic doesn't help
- **Communicate often** - Updates every 10-15 minutes
- **Mitigate first** - Stop the bleeding before debugging
- **Blameless culture** - Focus on systems, not people
- **Learn and improve** - Every incident is an opportunity
