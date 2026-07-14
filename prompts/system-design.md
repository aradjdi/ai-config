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

## Tips

- Be specific about scale and performance requirements
- Clarify consistency requirements (strong vs. eventual)
- Mention existing systems to integrate with
- State your team's capabilities and constraints
- Ask for multiple alternatives to understand tradeoffs
