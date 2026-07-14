# System Design Prompt

Use this prompt to get AI assistance with system design problems.

---

## Prompt Template

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md

I need to design a system with the following requirements:

## Problem
[Describe what you're trying to build]

## Requirements

### Functional
- [Requirement 1]
- [Requirement 2]

### Non-Functional
- **Scale:** [Users, requests, data volume]
- **Latency:** [Response time requirements]
- **Availability:** [Uptime requirements]
- **Consistency:** [Data consistency needs]

## Constraints
- [Constraint 1: e.g., team size, timeline]
- [Constraint 2: e.g., existing technology stack]

## Questions
Please provide:
1. High-level architecture with diagram
2. Component breakdown with responsibilities
3. Key API contracts
4. Data model
5. At least 2 alternative approaches with tradeoffs
6. Identified risks
7. Recommended approach with rationale
```

---

## Example Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent

I need to design a user segment management system:

## Problem
Build a system where users can create complex segments (groups) of customers
based on behavioral and demographic criteria, evaluate them in real-time,
and use them for targeting.

## Requirements

### Functional
- Create segments with nested AND/OR conditions
- Preview segment size before saving
- Real-time evaluation (is user in segment?)
- Support 100k+ segments
- Version history for segments

### Non-Functional
- **Scale:** 10M users, 100k segments, 1000 QPS
- **Latency:** < 100ms for segment evaluation
- **Availability:** 99.9% uptime
- **Consistency:** Eventually consistent OK for segment definitions

## Constraints
- Team of 4 engineers
- 3-month timeline
- Existing PostgreSQL and Redis infrastructure
- Node.js/TypeScript backend

Please provide architecture options with tradeoffs.
```

---

## Tips

- Be specific about scale and performance requirements
- Clarify consistency requirements (strong vs. eventual)
- Mention existing systems to integrate with
- State your team's capabilities and constraints
- Ask for multiple alternatives to understand tradeoffs
