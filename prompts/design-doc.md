# Design Doc Prompt

Use this prompt to write detailed technical design documents (different from system design interviews).

## Context

Design docs are more detailed than RFCs. They focus on **how** to implement a solution that's already been approved in principle.

**When to use:**
- After an RFC is approved
- Before starting implementation of a large feature
- When multiple engineers need to coordinate
- When implementation details need review

**Difference from RFC:**
- RFC = What should we build? (Proposal)
- Design Doc = How will we build it? (Implementation plan)

---

## Template

```markdown
# Design Doc: [Feature Name]

**Author:** [Your Name]
**Date:** [Date]
**Status:** Draft | In Review | Approved | Implemented
**Related RFC:** [Link if applicable]

## Overview

[2-3 paragraph summary of what we're building and why]

---

## Goals

**In Scope:**
- [Specific deliverable 1]
- [Specific deliverable 2]
- [Specific deliverable 3]

**Out of Scope:**
- [What we're explicitly NOT doing]
- [Future work that's deferred]

**Success Metrics:**
- [How we measure success]
- [Performance targets]
- [Quality metrics]

---

## Background

**Current State:**
[Describe the existing system/process]

**Problems:**
[What issues exist today?]

**Constraints:**
- Technical: [Database limits, API limits, etc.]
- Business: [Timeline, budget, etc.]
- Team: [Staffing, skills, etc.]

---

## Detailed Design

### Architecture

[Diagram or detailed description]

**Components:**
1. **Component A** - Purpose and responsibility
2. **Component B** - Purpose and responsibility
3. **Component C** - Purpose and responsibility

**Data Flow:**
```
User → API Gateway → Service A → Database
                   → Service B → Cache
```

### API Design

**New Endpoints:**

```typescript
// Create user
POST /api/v2/users
Request: { email: string, name: string }
Response: { id: string, email: string, name: string }

// Get user
GET /api/v2/users/:id
Response: { id: string, email: string, name: string }
```

**Modified Endpoints:**
- None

**Deprecated Endpoints:**
- `GET /api/v1/users` (remove in 6 months)

### Data Model

**New Tables:**

```sql
CREATE TABLE users_v2 (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users_v2(email);
```

**Schema Changes:**
- Add `migrated_at` column to `users` table

**Migration Plan:**
1. Create new table
2. Backfill data (batch process)
3. Dual-write to both tables
4. Switch reads to new table
5. Remove old table (after 3 months)

### Frontend Changes

**New Components:**
- `UserProfileV2` - Displays user information
- `UserFormV2` - Handles user creation/editing

**Modified Components:**
- `UserList` - Update to use v2 API
- `UserCard` - Add new fields

**State Management:**
- Add `usersV2` slice to Redux store
- Update `useUser` hook to support v2

---

## Implementation Plan

### Phase 1: Foundation (Week 1-2)
- [ ] Create database schema
- [ ] Implement core API endpoints
- [ ] Write unit tests
- [ ] Deploy to staging

### Phase 2: Frontend (Week 3)
- [ ] Build React components
- [ ] Integrate with API
- [ ] Write component tests
- [ ] Review with design team

### Phase 3: Migration (Week 4)
- [ ] Implement dual-write
- [ ] Backfill existing data
- [ ] Monitor performance
- [ ] Validate data integrity

### Phase 4: Rollout (Week 5-6)
- [ ] Beta test with 10 users
- [ ] Monitor metrics
- [ ] Fix issues
- [ ] Full rollout (gradual)

---

## Testing Strategy

**Unit Tests:**
- All API endpoints (100% coverage)
- All React components (>80% coverage)
- Database queries

**Integration Tests:**
- API → Database flow
- Frontend → API flow
- Error scenarios

**E2E Tests:**
- User creation flow
- User editing flow
- Migration process

**Performance Tests:**
- Load test: 1000 req/s
- Stress test: 5000 req/s
- Database query performance

---

## Observability

**Metrics:**
- API response time (p50, p95, p99)
- Error rate
- Database query time
- Migration progress

**Logs:**
- All API requests
- Migration batches
- Errors and exceptions

**Alerts:**
- Error rate > 1%
- Response time > 500ms (p99)
- Migration stalled > 1 hour

**Dashboards:**
- Create Grafana dashboard for v2 metrics

---

## Security Considerations

**Authentication:**
- All endpoints require JWT token
- Token expiry: 15 minutes

**Authorization:**
- Users can only access their own data
- Admins can access all users

**Input Validation:**
- Email format validation
- Name length limits (1-255 chars)
- SQL injection prevention (prepared statements)

**Data Privacy:**
- PII encrypted at rest
- PII redacted from logs
- GDPR compliance (deletion endpoint)

---

## Performance

**Expected Load:**
- 100 requests/second (average)
- 500 requests/second (peak)

**Response Time Targets:**
- API: < 100ms (p50), < 300ms (p99)
- Frontend: < 2s Time to Interactive

**Database:**
- Connection pool: 50 connections
- Query timeout: 5 seconds
- Indexes on all foreign keys

**Caching:**
- Redis cache for user data (5 min TTL)
- CDN for static assets

---

## Rollout Plan

**Feature Flags:**
- `users_v2_enabled` (off by default)
- `users_v2_migration` (admin only)

**Rollout Schedule:**
1. **Week 5:** Internal team (50 users)
2. **Week 6:** Beta customers (500 users)
3. **Week 7:** 10% of users (gradual)
4. **Week 8:** 50% of users
5. **Week 9:** 100% of users

**Rollback Plan:**
- Disable feature flag
- Revert to v1 API
- Data still preserved (dual-write)

---

## Risks and Mitigations

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Migration fails | Medium | High | Test thoroughly, implement checkpoints |
| Performance degradation | Low | High | Load test, gradual rollout |
| Data loss | Low | Critical | Backup before migration, dual-write |
| User confusion | Medium | Medium | Clear communication, docs, support |

---

## Dependencies

**Internal:**
- Auth service (for JWT validation)
- Email service (for notifications)

**External:**
- PostgreSQL 14+ (for new features)
- Redis 6+ (for caching)

**Teams:**
- Design (for UI mockups)
- QA (for testing)
- DevOps (for deployment)

---

## Open Questions

- [ ] Should we support bulk user import?
- [ ] Do we need real-time user status updates?
- [ ] What's the retention policy for old data?

---

## Alternatives Considered

### Alternative 1: In-place migration
**Pros:** Simpler, no dual-write
**Cons:** Risky, hard to rollback
**Decision:** Rejected (too risky)

### Alternative 2: GraphQL instead of REST
**Pros:** Flexible queries
**Cons:** More complex, requires new skills
**Decision:** Deferred to future iteration

---

## References

- [RFC-042: User Management Redesign](link)
- [API Design Guidelines](link)
- [Database Migration Best Practices](link)
```

---

## Tips

**Good design docs:**
- ✅ Detailed and specific
- ✅ Cover edge cases
- ✅ Include diagrams
- ✅ Define success metrics
- ✅ Address security and performance
- ✅ Have clear rollout plan

**Bad design docs:**
- ❌ Too high-level (sounds like RFC)
- ❌ Missing implementation details
- ❌ No testing strategy
- ❌ No rollout plan
- ❌ Ignore edge cases

**Key difference from RFC:**
- RFC answers "What and Why?"
- Design Doc answers "How and When?"

---

**Related:**
- [RFC Prompt](./rfc-writing.md) - For proposals
- [System Design](./system-design.md) - For interviews
- [Architecture Review](./architecture-review.md) - For reviewing designs
