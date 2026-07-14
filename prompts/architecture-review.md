# Architecture Review Prompt

Use this prompt to conduct thorough architecture reviews before implementation begins.

## Purpose

Architecture reviews catch design issues **before** code is written. They're cheaper and faster than fixing issues after implementation.

**When to use:**
- After a design doc is written
- Before starting a major feature
- Before architectural changes
- When joining a new codebase (review existing architecture)

---

## Review Checklist

### 1. Requirements and Scope

**Questions:**
- [ ] Are the requirements clear and complete?
- [ ] Is the scope well-defined (in-scope vs out-of-scope)?
- [ ] Are success metrics defined?
- [ ] Do we understand the problem we're solving?
- [ ] Are there hidden requirements?

**Red Flags:**
- 🚩 Vague requirements ("make it better")
- 🚩 No success metrics
- 🚩 Scope creep during design
- 🚩 Solving symptoms, not root causes

---

### 2. Architecture and Design

**Questions:**
- [ ] Is the architecture appropriate for the problem?
- [ ] Are component boundaries clear?
- [ ] Is the design simple enough?
- [ ] Are we over-engineering or under-engineering?
- [ ] Does it follow established patterns?
- [ ] Is there proper separation of concerns?

**Red Flags:**
- 🚩 Unnecessary complexity
- 🚩 Tight coupling between components
- 🚩 God objects or services
- 🚩 Circular dependencies
- 🚩 Mixing concerns (business logic in UI)

---

### 3. Scalability

**Questions:**
- [ ] Can this handle expected load?
- [ ] How does it scale (vertical vs horizontal)?
- [ ] What's the bottleneck?
- [ ] Have we load tested?
- [ ] What happens at 10x traffic?
- [ ] Are there scaling limits?

**Red Flags:**
- 🚩 No load testing
- 🚩 Single point of failure
- 🚩 In-memory state in stateless services
- 🚩 N+1 query problems
- 🚩 No caching strategy

---

### 4. Performance

**Questions:**
- [ ] What are the performance targets?
- [ ] Have we profiled the system?
- [ ] Are database queries optimized?
- [ ] Is caching used appropriately?
- [ ] Are there unnecessary network calls?
- [ ] Is the payload size reasonable?

**Red Flags:**
- 🚩 No performance targets
- 🚩 Premature optimization
- 🚩 Missing indexes
- 🚩 Fetching more data than needed
- 🚩 Synchronous calls where async would work

---

### 5. Reliability

**Questions:**
- [ ] What's the availability target (99.9%? 99.99%)?
- [ ] How do we handle failures?
- [ ] Are there timeouts on all network calls?
- [ ] Do we retry with backoff?
- [ ] Is there a circuit breaker?
- [ ] Can we rollback easily?

**Red Flags:**
- 🚩 No timeout handling
- 🚩 Retries without backoff (thundering herd)
- 🚩 No graceful degradation
- 🚩 Can't rollback deployments
- 🚩 Single point of failure

---

### 6. Security

**Questions:**
- [ ] Is authentication required?
- [ ] Is authorization implemented correctly?
- [ ] Are inputs validated?
- [ ] Are we protecting against SQL injection?
- [ ] Are we protecting against XSS?
- [ ] Is sensitive data encrypted?
- [ ] Are secrets managed properly?

**Red Flags:**
- 🚩 Storing passwords in plain text
- 🚩 Trusting user input
- 🚩 Missing input validation
- 🚩 Secrets in code or logs
- 🚩 No rate limiting

---

### 7. Observability

**Questions:**
- [ ] Can we debug production issues?
- [ ] Are there sufficient logs?
- [ ] Are metrics collected?
- [ ] Are there alerts?
- [ ] Can we trace requests?
- [ ] Are errors monitored?

**Red Flags:**
- 🚩 No structured logging
- 🚩 No distributed tracing
- 🚩 No error monitoring (Sentry, etc.)
- 🚩 No dashboards
- 🚩 No alerts for critical issues

---

### 8. Testing

**Questions:**
- [ ] How will we test this?
- [ ] Are unit tests planned?
- [ ] Are integration tests planned?
- [ ] Are E2E tests needed?
- [ ] Can we test in isolation?
- [ ] What's the test coverage target?

**Red Flags:**
- 🚩 "We'll add tests later"
- 🚩 Hard to test design
- 🚩 No test strategy
- 🚩 Testing only happy path
- 🚩 No plan for testing edge cases

---

### 9. Data Model

**Questions:**
- [ ] Is the schema normalized appropriately?
- [ ] Are indexes planned?
- [ ] Is the data model extensible?
- [ ] How do we handle migrations?
- [ ] What's the data retention policy?
- [ ] Are foreign keys defined?

**Red Flags:**
- 🚩 No indexes on foreign keys
- 🚩 Storing JSON in VARCHAR (no schema)
- 🚩 No migration plan
- 🚩 Tight coupling to database schema
- 🚩 No data versioning strategy

---

### 10. API Design

**Questions:**
- [ ] Is the API RESTful (or GraphQL idiomatic)?
- [ ] Is it versioned?
- [ ] Are errors handled consistently?
- [ ] Is pagination implemented?
- [ ] Is filtering/sorting supported?
- [ ] Is the API documented?

**Red Flags:**
- 🚩 Inconsistent naming
- 🚩 Mixing GET/POST semantics
- 🚩 No versioning
- 🚩 Returning all data (no pagination)
- 🚩 Generic error messages

---

### 11. Deployment and Operations

**Questions:**
- [ ] How do we deploy this?
- [ ] Is it automated (CI/CD)?
- [ ] Can we do blue-green or canary deployments?
- [ ] How do we rollback?
- [ ] What's the disaster recovery plan?
- [ ] Are there runbooks for incidents?

**Red Flags:**
- 🚩 Manual deployments
- 🚩 No rollback plan
- 🚩 No monitoring for deployment health
- 🚩 All-or-nothing rollout
- 🚩 No disaster recovery plan

---

### 12. Dependencies

**Questions:**
- [ ] What are the dependencies?
- [ ] What happens if a dependency fails?
- [ ] Are dependencies versioned?
- [ ] Are there circular dependencies?
- [ ] Do we have fallbacks?

**Red Flags:**
- 🚩 Tight coupling to external services
- 🚩 No fallback for external failures
- 🚩 Circular dependencies
- 🚩 Using deprecated dependencies
- 🚩 No dependency injection

---

### 13. Cost

**Questions:**
- [ ] What's the estimated cost?
- [ ] Are we over-provisioning?
- [ ] Can we use cheaper alternatives?
- [ ] What's the cost per user/request?
- [ ] Are we optimizing for cost?

**Red Flags:**
- 🚩 No cost estimate
- 🚩 Using expensive services unnecessarily
- 🚩 No cost monitoring
- 🚩 Over-provisioned resources

---

### 14. Maintainability

**Questions:**
- [ ] Can new team members understand this?
- [ ] Is the code/architecture documented?
- [ ] Are there clear conventions?
- [ ] Is technical debt manageable?
- [ ] Can we change this easily?

**Red Flags:**
- 🚩 Complex, hard-to-understand design
- 🚩 No documentation
- 🚩 Inconsistent patterns
- 🚩 Accumulating technical debt
- 🚩 Hard to change without breaking things

---

### 15. Alternatives

**Questions:**
- [ ] Were alternatives considered?
- [ ] Why was this approach chosen?
- [ ] What are the trade-offs?
- [ ] Are there simpler solutions?
- [ ] What did we give up?

**Red Flags:**
- 🚩 Only one solution considered
- 🚩 No trade-off analysis
- 🚩 Not challenging assumptions
- 🚩 Resume-driven development

---

## Review Process

### 1. Preparation (Before Meeting)
- Read the design doc thoroughly
- Identify questions and concerns
- Research alternatives
- Check for similar patterns in codebase

### 2. Review Meeting
- Author presents design (15 min)
- Q&A and discussion (30 min)
- Capture action items
- Decide: Approve, Revise, Reject

### 3. Follow-up
- Author addresses feedback
- Update design doc
- Schedule follow-up if needed
- Document final decisions

---

## Review Template

Use this template to structure your review:

```markdown
# Architecture Review: [Feature Name]

**Reviewer:** [Your Name]
**Date:** [Date]
**Design Doc:** [Link]

## Summary
[Brief overview of the design]

## Strengths
- [What's good about this design]
- [What they got right]

## Concerns

### High Priority (Must Address)
1. **[Concern]**
   - Why it matters: [Impact]
   - Suggestion: [How to fix]

2. **[Concern]**
   - Why it matters: [Impact]
   - Suggestion: [How to fix]

### Medium Priority (Should Address)
1. **[Concern]**
   - Suggestion: [How to improve]

### Low Priority (Nice to Have)
1. **[Suggestion]**

## Questions
- [ ] [Question 1]
- [ ] [Question 2]

## Alternatives to Consider
- **Alternative 1:** [Description]
  - Pros: [Benefits]
  - Cons: [Drawbacks]

## Recommendation
- [ ] **Approve** - Ready to implement
- [ ] **Approve with minor changes** - Address low priority items
- [ ] **Revise** - Address high priority concerns, re-review
- [ ] **Reject** - Fundamental issues, need new approach

## Action Items
- [ ] [Owner] - [Action]
- [ ] [Owner] - [Action]
```

---

## Tips for Reviewers

**Do:**
- ✅ Be constructive, not critical
- ✅ Ask "why" questions
- ✅ Propose alternatives
- ✅ Focus on high-impact issues
- ✅ Acknowledge good decisions

**Don't:**
- ❌ Nitpick minor details
- ❌ Demand perfection
- ❌ Block without suggesting alternatives
- ❌ Assume malice or incompetence
- ❌ Focus only on problems

---

## Tips for Authors

**Do:**
- ✅ Listen to feedback
- ✅ Explain trade-offs
- ✅ Ask for clarification
- ✅ Update the design doc
- ✅ Thank reviewers

**Don't:**
- ❌ Get defensive
- ❌ Dismiss concerns
- ❌ Argue for the sake of arguing
- ❌ Ignore feedback
- ❌ Rush through revisions

---

**Related:**
- [Design Doc Prompt](./design-doc.md) - For writing design docs
- [RFC Prompt](./rfc-writing.md) - For proposals
- [System Design](./system-design.md) - For interviews
