# RFC (Request for Comments) Template

**Title:** [Descriptive title of the proposal]

**Author(s):** [Names]

**Status:** [Draft | In Review | Approved | Implemented | Rejected]

**Created:** YYYY-MM-DD

**Last Updated:** YYYY-MM-DD

**Reviewers:** [Names of people who should review]

---

## Summary

[2-3 sentence summary of the proposal. What are we proposing and why?]

---

## Motivation

### Problem

[What problem are we solving? Provide context and evidence.]

### Goals

- [Goal 1]
- [Goal 2]
- [Goal 3]

### Non-Goals

[What are we explicitly NOT trying to solve?]

- [Non-goal 1]
- [Non-goal 2]

---

## Background

[Context needed to understand this proposal. What's the current state?]

### Current State

[How do things work today?]

### Pain Points

- [Pain point 1]
- [Pain point 2]

---

## Proposal

[Detailed description of what you're proposing]

### Architecture Overview

[High-level diagram and description]

```mermaid
graph LR
    A[Component A] --> B[Component B]
    B --> C[Component C]
```

### Components

#### [Component 1 Name]
- **Responsibility:** [What it does]
- **Interface:** [How others interact with it]
- **Implementation:** [Key technical details]

#### [Component 2 Name]
[Same structure]

### Data Model

[Key entities, relationships, schemas]

### APIs

#### Endpoint 1
```
POST /api/v1/resource
```

**Request:**
```json
{
  "field": "value"
}
```

**Response:**
```json
{
  "id": "123",
  "status": "success"
}
```

### User Experience

[If applicable, how users interact with this]

---

## Alternatives Considered

### Alternative 1: [Name]

**Description:** [How this differs from the proposal]

**Pros:**
- [Advantage 1]
- [Advantage 2]

**Cons:**
- [Disadvantage 1]
- [Disadvantage 2]

**Why not chosen:** [Reasoning]

### Alternative 2: [Name]

[Same structure]

---

## Tradeoffs

[Explicit discussion of what we're optimizing for and what we're sacrificing]

| Dimension | Choice | Tradeoff |
|-----------|--------|----------|
| Performance vs. Simplicity | [Choice] | [What we give up] |
| Flexibility vs. Consistency | [Choice] | [What we give up] |
| Time to Market vs. Future-proofing | [Choice] | [What we give up] |

---

## Impact

### Teams Affected

- [Team 1]: [How they're affected]
- [Team 2]: [How they're affected]

### Migration Required

[Do existing systems need to change? What's the migration path?]

### Breaking Changes

[Any APIs or contracts that change?]

---

## Rollout Plan

### Phase 1: [Name]
- **Timeline:** [Dates]
- **Scope:** [What's included]
- **Success Criteria:** [How we know it worked]

### Phase 2: [Name]
[Same structure]

### Rollback Plan

[How do we revert if this fails?]

---

## Risks & Mitigations

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| [Risk 1] | [H/M/L] | [H/M/L] | [How we reduce risk] |
| [Risk 2] | [H/M/L] | [H/M/L] | [How we reduce risk] |

---

## Success Metrics

[How will we measure if this was successful?]

- **Metric 1:** [Definition and target]
- **Metric 2:** [Definition and target]
- **Metric 3:** [Definition and target]

---

## Open Questions

1. [Question that needs resolution before implementation]
2. [Another open question]

---

## Dependencies

- [Dependency 1: What needs to happen first]
- [Dependency 2: What we depend on]

---

## Timeline

- **RFC Review:** [Date range]
- **Approval:** [Target date]
- **Implementation Start:** [Date]
- **Completion:** [Target date]

---

## References

- [Related RFC 1]
- [Related ADR 1]
- [External documentation]
- [Research or data supporting this]

---

## Appendix

[Any additional diagrams, code examples, or detailed technical information]
