# RFC Writing Prompt

Use this prompt to get AI assistance with writing RFCs (Request for Comments).

---

## Prompt Template

```
Load my profile from ~/.ai/PROFILE.md
Act as the Staff Engineer agent from ~/.ai/agents/staff-engineer.md

I need to write an RFC for:

## Problem
[What problem are we solving?]

## Context
[Background and current state]

## Proposed Solution (if you have one)
[High-level idea, or leave blank if you want help brainstorming]

## Constraints
- [Constraint 1]
- [Constraint 2]

## Stakeholders
- [Team/person 1]
- [Team/person 2]

Please help me:
1. Structure a complete RFC
2. Identify alternatives
3. Clarify tradeoffs
4. Anticipate concerns
5. Define success metrics
```

---

## Example Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Staff Engineer agent

I need to write an RFC proposing we standardize user authentication across
our 5 frontend applications.

## Problem
We have 5 different frontend apps (React, Vue) each implementing authentication
differently. This leads to:
- Inconsistent UX (different login flows)
- Duplicated code (5 implementations of token refresh, etc.)
- Security issues (not all apps implement MFA correctly)
- Slow feature development (have to update 5 codebases)

## Context
- 5 frontend apps: Dashboard (React), Admin (React), Widget (Vue), Mobile (React Native), Public Site (Vue)
- All use same backend auth service (OAuth2)
- Currently: each app has its own auth client library
- Teams: 3-4 engineers per app, limited coordination

## Proposed Solution
Create a shared authentication library that all apps use. Handles:
- Login/logout flows
- Token management (refresh, storage)
- MFA flows
- Session management

## Constraints
- Can't force immediate migration (teams have different priorities)
- Must work with both React and Vue
- Can't break existing apps during transition
- Need to maintain backward compatibility

## Stakeholders
- All 5 frontend teams
- Platform team (we'd build/maintain the library)
- Security team (must approve approach)

Help me write a complete RFC that addresses concerns and gets buy-in.
```

---

## For Technical Standards

```
Load my profile from ~/.ai/PROFILE.md
Act as the Staff Engineer agent

I want to propose a standard for [topic, e.g., API versioning, error handling]

## Problem
[Why we need a standard]

## Current State
[What teams do today]

## Proposed Standard
[What you're suggesting]

## Adoption Plan
[How teams would adopt this]

Help me write an RFC that:
1. Justifies the need
2. Proposes the standard
3. Addresses migration concerns
4. Defines success criteria
```

---

## Tips

- Start with the problem, not the solution
- Provide concrete examples of pain points
- Identify all stakeholders early
- Consider migration paths
- Acknowledge concerns and tradeoffs
- Define clear success metrics
- Make it easy to say yes (low friction adoption)
