# Migration Planning Prompt

Use this prompt for planning large-scale migrations (framework upgrades, architecture changes, technology migrations).

## Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md

We need to migrate: [what]
From: [current state]
To: [target state]
Constraints: [timeline, team size, zero downtime, etc.]

Help me plan this migration.
```

## Migration Planning Process

### Phase 1: Assessment

**Prompt:**
```
We're planning to migrate [system] from [current] to [target].

**Current State:**
- Technology: [e.g., React 16 → React 18]
- Scale: [# of files, LOC, services, etc.]
- Dependencies: [what relies on this]
- Team: [# of engineers, expertise]

**Constraints:**
- Zero downtime required: [Yes/No]
- Timeline: [ideal completion date]
- Budget: [resources available]
- Risk tolerance: [Low/Medium/High]

Help me:
1. Assess complexity (Simple/Medium/Complex)
2. Identify risks
3. Estimate effort
4. Determine approach (Big Bang vs Incremental)
```

**Complexity Assessment:**
```
Simple (1-2 weeks):
- Single service/module
- Well-defined scope
- No user-facing changes
- Low dependency count

Medium (1-2 months):
- Multiple services
- Some architectural changes
- User-facing changes
- Moderate dependencies

Complex (3-6+ months):
- System-wide changes
- Major architectural shift
- High user impact
- Many dependencies
- Cross-team coordination
```

---

### Phase 2: Strategy Selection

**Prompt:**
```
Help me choose a migration strategy.

**Options:**
1. Big Bang (all at once)
2. Incremental (gradual migration)
3. Strangler Fig (new system alongside old)
4. Feature Flags (toggle between old/new)
5. Blue-Green (duplicate environment)

For each strategy:
- Pros and cons
- Risks
- Timeline
- Team impact
- Rollback capability

Recommend best strategy given our constraints.
```

**Strategy Comparison:**

| Strategy | Downtime | Rollback | Complexity | Best For |
|----------|----------|----------|------------|----------|
| Big Bang | Yes | Hard | Low | Small, low-risk changes |
| Incremental | No | Easy | Medium | Most migrations |
| Strangler Fig | No | Easy | High | Large system rewrites |
| Feature Flags | No | Instant | Medium | User-facing changes |
| Blue-Green | No | Easy | Medium | Infrastructure changes |

---

### Phase 3: Breaking Down Work

**Prompt:**
```
We'll use [strategy] for this migration.

Help me break this down into phases/milestones:
1. Define phases (logical groupings)
2. Identify dependencies (what blocks what)
3. Estimate effort per phase
4. Create a timeline
5. Assign ownership

Consider:
- Incremental value delivery
- Risk mitigation
- Parallel workstreams
- Team capacity
```

**Example Breakdown (React 16 → 18):**
```markdown
## Phase 1: Preparation (Week 1-2)
**Goal:** Set up foundation, no user impact

- [ ] Audit dependencies (identify incompatible packages)
- [ ] Create migration runbook
- [ ] Set up staging environment with React 18
- [ ] Add feature flag for new rendering mode
- [ ] Train team on React 18 changes

**Risks:** None (no production changes)
**Owner:** @alice

---

## Phase 2: Update Build System (Week 3)
**Goal:** Upgrade tooling, still using React 16

- [ ] Upgrade Webpack to v5
- [ ] Update ESLint rules for React 18
- [ ] Update TypeScript to 4.9+
- [ ] Verify builds work

**Risks:** Low (can rollback easily)
**Owner:** @bob

---

## Phase 3: Upgrade Core Libraries (Week 4)
**Goal:** Update React and React-DOM

- [ ] Update react@18, react-dom@18
- [ ] Update react-test-renderer
- [ ] Fix breaking changes (ReactDOM.render → createRoot)
- [ ] Run full test suite

**Risks:** Medium (potential test failures)
**Owner:** @alice

---

## Phase 4: Migrate Components (Week 5-8)
**Goal:** Adopt React 18 features incrementally

**4.1: Low-risk components (Week 5)**
- [ ] Migrate static components
- [ ] Deploy to 10% of users (feature flag)
- [ ] Monitor for errors

**4.2: Medium-risk components (Week 6-7)**
- [ ] Migrate forms and interactive components
- [ ] Deploy to 50% of users
- [ ] Performance testing

**4.3: High-risk components (Week 8)**
- [ ] Migrate complex state management
- [ ] Deploy to 100% of users
- [ ] Remove feature flag

**Risks:** High (user-facing changes)
**Owner:** @charlie

---

## Phase 5: Cleanup (Week 9)
**Goal:** Remove old code, finalize migration

- [ ] Remove React 16 compatibility layer
- [ ] Update documentation
- [ ] Remove feature flags
- [ ] Conduct retrospective

**Risks:** Low
**Owner:** @alice
```

---

### Phase 4: Risk Mitigation

**Prompt:**
```
Identify risks and mitigation strategies.

For each phase of the migration:
1. What could go wrong?
2. What's the impact if it does?
3. How do we prevent it?
4. How do we recover if it happens?

Create a risk register.
```

**Risk Register Template:**

| Risk | Likelihood | Impact | Mitigation | Owner |
|------|------------|--------|------------|-------|
| Breaking production | Low | Critical | Incremental rollout, feature flags | @alice |
| Performance regression | Medium | High | Benchmark tests, monitoring | @bob |
| Team unavailable | Medium | Medium | Cross-train, document well | @charlie |
| Dependencies incompatible | High | Medium | Audit early, maintain compat layer | @alice |

---

### Phase 5: Testing Strategy

**Prompt:**
```
Design a testing strategy for this migration.

**Current Test Coverage:**
- Unit tests: [%]
- Integration tests: [%]
- E2E tests: [%]

Help me:
1. Identify what to test
2. Prioritize testing efforts
3. Define success criteria
4. Plan for regression testing
5. Determine performance benchmarks
```

**Testing Checklist:**
```
□ Existing tests still pass
□ New tests for changed behavior
□ Performance benchmarks (before/after)
□ Accessibility tests (if UI changes)
□ Cross-browser testing
□ Load testing (if scale concerns)
□ Security testing (if auth/data changes)
□ Integration tests (if API changes)
□ Smoke tests for critical paths
□ Canary deployment tests
```

---

### Phase 6: Rollout Plan

**Prompt:**
```
Create a detailed rollout plan.

**Rollout Strategy:** [e.g., incremental with feature flags]

For each rollout stage:
1. What gets deployed?
2. Who's affected? (% users, specific cohorts)
3. Success metrics?
4. Monitoring?
5. Rollback trigger?
6. How long before next stage?

Define rollout stages from 0% → 100%.
```

**Example Rollout (Incremental):**

```markdown
## Stage 1: Internal Testing (0.1%)
**Who:** Internal employees only
**Duration:** 3 days
**Success Criteria:**
- Zero critical errors
- No performance regression
- Positive internal feedback

**Rollback Trigger:**
- Any critical error
- P95 latency > 500ms

---

## Stage 2: Beta Users (5%)
**Who:** Opted-in beta users
**Duration:** 1 week
**Success Criteria:**
- Error rate < 0.1%
- P95 latency within 10% of baseline
- No negative feedback

**Rollback Trigger:**
- Error rate > 0.5%
- P95 latency > 20% increase

---

## Stage 3: Gradual Rollout (25% → 50% → 100%)
**Who:** Random sample of users
**Duration:** 2 weeks (1 week per stage)
**Success Criteria:**
- Error rate < 0.05%
- P95 latency within 5% of baseline
- Positive user feedback

**Rollback Trigger:**
- Error rate > 0.1%
- P95 latency > 10% increase

---

## Stage 4: Full Rollout (100%)
**Who:** All users
**Success Criteria:**
- Migration complete
- Old system decommissioned
- Monitoring shows stable metrics

**Post-Rollout:**
- Keep old code for 1 week (safety net)
- Remove feature flags after 2 weeks
- Conduct retrospective
```

---

### Phase 7: Communication Plan

**Prompt:**
```
Create a communication plan for stakeholders.

**Stakeholders:**
- Engineering team
- Product managers
- Customer support
- End users (if customer-facing)

For each stakeholder group:
1. What do they need to know?
2. When do they need to know it?
3. How will we communicate?
4. Who's responsible?
```

**Communication Timeline:**

```markdown
## 4 weeks before migration
**Audience:** Engineering team
**Message:** Migration kickoff, timeline, responsibilities
**Channel:** Team meeting, Slack announcement

## 2 weeks before migration
**Audience:** Product managers, Customer support
**Message:** What's changing, user impact, rollout plan
**Channel:** Stakeholder meeting, written summary

## 1 week before migration
**Audience:** End users (if applicable)
**Message:** Upcoming improvements, what to expect
**Channel:** Email, in-app notification

## During rollout (daily)
**Audience:** Engineering team, Stakeholders
**Message:** Rollout status, metrics, issues
**Channel:** Slack updates, dashboard

## After completion
**Audience:** All stakeholders
**Message:** Migration complete, results, learnings
**Channel:** Email, retrospective doc
```

---

### Phase 8: Rollback Plan

**Prompt:**
```
Define a comprehensive rollback plan.

For each migration phase:
1. How do we rollback? (feature flag, code deployment, data migration)
2. How long does rollback take?
3. What data could be lost?
4. Who can trigger rollback?
5. What's the rollback decision criteria?

Assume worst-case scenario.
```

**Rollback Checklist:**
```
□ Feature flags allow instant disable
□ Old code still deployed (can switch back)
□ Database migrations are reversible
□ Data backed up before migration
□ Rollback runbook documented
□ Rollback tested in staging
□ Clear rollback decision criteria
□ On-call engineer can execute rollback
□ Stakeholders notified of rollback process
```

---

### Phase 9: Success Metrics

**Prompt:**
```
Define success metrics for the migration.

**Categories:**
- Technical metrics (performance, reliability)
- User metrics (adoption, satisfaction)
- Team metrics (velocity, incidents)
- Business metrics (cost, revenue)

For each metric:
1. Baseline (current state)
2. Target (desired state)
3. How to measure
4. When to measure (during, after)
```

**Example Success Metrics:**

| Metric | Baseline | Target | Measurement |
|--------|----------|--------|-------------|
| P95 API Latency | 500ms | ≤ 550ms | APM dashboard |
| Error Rate | 0.05% | < 0.1% | Error tracking |
| Build Time | 10min | < 12min | CI/CD logs |
| Bundle Size | 2MB | < 2.2MB | Webpack bundle analyzer |
| Test Coverage | 75% | ≥ 75% | Coverage report |
| Developer Satisfaction | 7/10 | ≥ 7/10 | Post-migration survey |

---

### Phase 10: Post-Migration Cleanup

**Prompt:**
```
Plan post-migration cleanup.

After migration is complete:
1. What old code can be removed?
2. What feature flags can be deleted?
3. What documentation needs updating?
4. What technical debt was created?
5. What learnings should be captured?

Create cleanup checklist and retrospective outline.
```

**Cleanup Checklist:**
```
□ Remove old code (compatibility layer, polyfills)
□ Remove feature flags
□ Update documentation (README, wiki, runbooks)
□ Update onboarding docs
□ Archive old dashboards/monitors
□ Decommission old infrastructure
□ Update dependencies to latest
□ Address technical debt created during migration
□ Conduct team retrospective
□ Share learnings with broader org
```

## Migration Templates

### Strangler Fig Pattern

**Best for:** Large monolith → microservices migrations

```markdown
## Strangler Fig Migration: Monolith → Microservices

### Phase 1: Identify Boundaries
- [ ] Map monolith modules
- [ ] Identify service boundaries
- [ ] Define API contracts
- [ ] Choose first service to extract

### Phase 2: Build New Service
- [ ] Build new microservice
- [ ] Implement same functionality
- [ ] Add integration tests
- [ ] Deploy alongside monolith

### Phase 3: Route Traffic
- [ ] Add router/proxy
- [ ] Route 1% traffic to new service
- [ ] Monitor and compare results
- [ ] Gradually increase traffic

### Phase 4: Deprecate Old Code
- [ ] Route 100% traffic to new service
- [ ] Remove old code from monolith
- [ ] Update documentation

### Repeat for next service
```

---

### Database Migration

**Best for:** Schema changes, database engine migrations

```markdown
## Database Migration Plan

### Phase 1: Preparation
- [ ] Backup production database
- [ ] Test migration in staging
- [ ] Measure current query performance
- [ ] Plan rollback procedure

### Phase 2: Dual-Write Phase
- [ ] Write to both old and new schema
- [ ] Backfill new schema with existing data
- [ ] Verify data consistency

### Phase 3: Dual-Read Phase
- [ ] Read from both schemas
- [ ] Compare results (log discrepancies)
- [ ] Fix any data issues

### Phase 4: Cutover
- [ ] Switch reads to new schema
- [ ] Monitor for issues
- [ ] Stop dual-write after validation period

### Phase 5: Cleanup
- [ ] Drop old schema
- [ ] Remove compatibility code
```

## References

- [Martin Fowler: StranglerFigApplication](https://martinfowler.com/bliki/StranglerFigApplication.html)
- [Stripe: Online Migrations](https://stripe.com/blog/online-migrations)
- [GitHub: Upgrading GitHub to Ruby 2.7](https://github.blog/2021-04-29-upgrading-github-to-ruby-2-7/)
