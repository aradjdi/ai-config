# Incident Postmortem Prompt

## Purpose
Guide blameless postmortem analysis after incidents to learn, improve, and prevent recurrence.

## When to Use
- After production incidents
- System outages
- Security breaches
- Data loss events
- Major bugs affecting users

## Prompt Template

```markdown
I need to write a postmortem for:

## Incident Summary
- Date/Time: [When it happened]
- Duration: [How long]
- Severity: [Critical/High/Medium/Low]
- Impact: [Number of users, services affected]

## What Happened
[Timeline of events]

## Root Cause
[Technical root cause if known]

## Response Actions
[What we did to resolve it]

## Data/Logs
[Include error messages, metrics, logs]

Please help me:
1. Analyze the root cause
2. Identify contributing factors
3. Create a timeline
4. Propose preventive measures
5. Draft action items

Format as a blameless postmortem.
```

## Postmortem Template

```markdown
# Postmortem: [Incident Title]

**Date:** [YYYY-MM-DD]
**Authors:** [Names]
**Status:** Draft | Under Review | Finalized
**Severity:** Critical | High | Medium | Low

---

## Executive Summary

[2-3 sentences summarizing what happened, impact, and resolution]

---

## Impact

- **Duration:** [Start time] to [End time] ([X hours/minutes])
- **Users Affected:** [Number/percentage of users]
- **Services Affected:** [List services]
- **Business Impact:** [Revenue, reputation, SLA breach]
- **Data Loss:** None | [Description]

---

## Timeline (All times in UTC)

| Time | Event |
|------|-------|
| 14:23 | Deployment of version 2.5.0 to production |
| 14:27 | Alert fired: High error rate on /api/segments |
| 14:30 | Engineer investigates logs, sees database timeout errors |
| 14:35 | Database CPU at 98%, connection pool exhausted |
| 14:40 | Decision made to rollback deployment |
| 14:45 | Rollback initiated |
| 14:50 | Service recovery begins, error rate dropping |
| 14:55 | All services healthy, incident resolved |

---

## Root Cause Analysis

### What Happened
[Detailed technical explanation]

### Why It Happened
[Contributing factors, underlying issues]

### Five Whys
1. **Why did the service go down?**
   - Database connection pool was exhausted
2. **Why was the pool exhausted?**
   - New deployment opened too many connections per request
3. **Why did it open too many connections?**
   - Code refactor removed connection pooling
4. **Why wasn't this caught in testing?**
   - Load test environment uses smaller database
5. **Why didn't it match production?**
   - Test environment configuration out of sync

---

## What Went Well

- ✅ Alert fired within 4 minutes
- ✅ Engineer responded immediately
- ✅ Rollback completed in 15 minutes
- ✅ Communication was clear and timely
- ✅ No data loss occurred

---

## What Went Wrong

- ❌ Connection pooling regression not caught in code review
- ❌ Load testing didn't match production scale
- ❌ No canary deployment for this release
- ❌ Database connection metrics not monitored

---

## Action Items

| Action | Owner | Priority | Due Date |
|--------|-------|----------|----------|
| Add connection pool monitoring and alerts | @ops | P0 | 2026-07-20 |
| Implement canary deployments for API services | @platform | P0 | 2026-07-25 |
| Update load test to match production scale | @qa | P1 | 2026-07-30 |
| Add database connection check to code review checklist | @eng | P1 | 2026-07-18 |
| Document connection pooling patterns | @arch | P2 | 2026-08-05 |

**Priority Levels:**
- P0: Critical, blocks deployment
- P1: High, needed soon
- P2: Medium, planned work

---

## Lessons Learned

### Technical
- Connection pooling is critical for database performance
- Load tests must mirror production configuration
- Database connection metrics should be monitored

### Process
- Canary deployments would have limited blast radius
- Code review checklist needs database patterns
- Test environment sync is important

### Communication
- Incident communication was effective
- Status page updated quickly
- Stakeholders informed promptly

---

## Preventive Measures

**Immediate (Next 2 weeks):**
- Add connection pool monitoring
- Enable canary deployments

**Short-term (Next month):**
- Sync test environment configuration
- Update code review checklist
- Document database patterns

**Long-term (Next quarter):**
- Automated configuration drift detection
- Chaos engineering for database failures
- Comprehensive observability improvements

---

## Related Incidents

- [INC-2024-042] Database connection leak (2024-03-15)
- [INC-2026-003] API timeout during load spike (2026-01-10)

---

## Appendix

### Error Messages
```
Error: Connection pool exhausted
at Pool.acquire (/app/db.js:45)
at SegmentService.findAll (/app/services/segment.js:23)
```

### Graphs
[Include screenshots of metrics, dashboards]

### Code Changes
[Link to deployment, commits, or diffs]
```

---

## Blameless Postmortem Principles

### 1. **Focus on Systems, Not People**
❌ "Bob forgot to add connection pooling"
✅ "Connection pooling was removed during refactor without review catching it"

### 2. **Assume Good Intent**
Everyone was trying to do the right thing with the information they had.

### 3. **Learn and Improve**
Goal is prevention, not punishment.

### 4. **Be Specific and Honest**
Don't sugarcoat or hide details. Transparency enables learning.

### 5. **Ask "Why" Multiple Times**
Keep asking "why" until you find systemic issues, not just symptoms.

## Example: Real Postmortem

```markdown
# Postmortem: User Segment Export Service Outage

**Date:** 2026-07-14
**Severity:** High
**Duration:** 42 minutes

## Executive Summary
On July 14, 2026, the segment export service became unavailable for 42 minutes, affecting 2,500 users attempting to export segment data. The incident was caused by an unbounded memory leak in the CSV generation library, leading to Node.js out-of-memory crashes. The issue was resolved by rolling back to the previous version and implementing memory limits.

## Impact
- **Duration:** 14:23 UTC to 15:05 UTC (42 minutes)
- **Users Affected:** ~2,500 users (15% of active base)
- **Failed Exports:** 342 export requests failed
- **Revenue Impact:** Minimal (feature not critical to core workflow)
- **SLA Status:** No breach (99.9% uptime maintained over 30 days)

## Timeline

| Time | Event |
|------|-------|
| 14:23 | v3.2.0 deployed with new CSV library |
| 14:27 | First export request triggers memory spike |
| 14:35 | Multiple Node processes crash from OOM |
| 14:38 | Monitoring alerts fire: Service unhealthy |
| 14:40 | On-call engineer investigates |
| 14:45 | Memory leak identified in heap dump |
| 14:50 | Decision to rollback |
| 14:55 | Rollback completed |
| 15:00 | All services healthy |
| 15:05 | Incident closed, monitoring continued |

## Root Cause

### What Happened
The new CSV generation library (`fast-csv` v5.0.0) had a memory leak when processing large datasets (>100K rows). Each export request would allocate memory that wasn't released, causing Node.js processes to run out of memory and crash.

### Five Whys
1. **Why did the service crash?**
   - Node.js processes ran out of memory
2. **Why did they run out of memory?**
   - CSV library leaked memory on large exports
3. **Why did we use that version?**
   - Dependency upgrade to fix unrelated bug
4. **Why wasn't this caught before deployment?**
   - Testing only used small datasets (<1K rows)
5. **Why didn't tests use realistic data volumes?**
   - Test data generation limited by CI time constraints

## What Went Well
- ✅ Rollback was fast (15 minutes)
- ✅ No data corruption or loss
- ✅ Monitoring caught the issue quickly
- ✅ Clear communication on status page

## What Went Wrong
- ❌ Testing didn't cover realistic data volumes
- ❌ No memory limits configured on Node processes
- ❌ Dependency update not thoroughly tested
- ❌ No gradual rollout (immediate full deployment)

## Action Items

| Action | Owner | Priority | Due Date |
|--------|-------|----------|----------|
| Add memory limits to Node processes | @platform | P0 | 2026-07-16 |
| Add large dataset tests to CI | @qa | P0 | 2026-07-20 |
| Implement blue-green deployment | @platform | P0 | 2026-07-25 |
| Create realistic test data generators | @qa | P1 | 2026-07-30 |
| Add heap dump capture on OOM | @ops | P1 | 2026-08-05 |
| Document memory profiling process | @eng | P2 | 2026-08-10 |

## Lessons Learned

### Technical
- Memory limits prevent cascading failures
- Testing must use production-scale data
- Streaming is better than in-memory for large datasets

### Process
- Dependency updates need thorough testing
- Gradual rollouts limit blast radius
- Monitoring should include memory metrics

## Preventive Measures

**Immediate:**
```javascript
// Add memory limits
const worker = cluster.fork({
  NODE_OPTIONS: '--max-old-space-size=2048'
});
```

**Short-term:**
```yaml
# Add large dataset tests
- name: Test export with 500K rows
  run: npm test -- --suite=large-exports
```

**Long-term:**
- Implement streaming CSV generation
- Set up automated load testing
- Add pre-deployment smoke tests with real data volumes
```

## Common Incident Patterns

### Database Issues
- Connection pool exhaustion
- Missing indexes causing slow queries
- Deadlocks under high load

### Deployment Issues
- Configuration not updated
- Dependency incompatibility
- Feature flag misconfiguration

### Infrastructure Issues
- Resource limits reached
- Network connectivity problems
- Cascading failures

### Code Issues
- Memory leaks
- Infinite loops
- Unhandled edge cases

## Postmortem Review Process

1. **Draft** (within 48 hours of incident)
   - Technical lead writes initial postmortem
   - Includes timeline, root cause, immediate actions

2. **Review** (within 1 week)
   - Team reviews for accuracy and completeness
   - Add missing context, clarify technical details
   - Ensure blameless language

3. **Finalize** (within 2 weeks)
   - All action items assigned with owners and dates
   - Approved by engineering leadership
   - Shared with broader team

4. **Follow-up** (30 days after)
   - Review action item completion
   - Verify preventive measures implemented
   - Share learnings organization-wide

## References
- [Google SRE: Postmortem Culture](https://sre.google/sre-book/postmortem-culture/)
- [Atlassian Incident Postmortem Template](https://www.atlassian.com/incident-management/postmortem)
- [PagerDuty Postmortem Guide](https://postmortems.pagerduty.com/)
