# AI Agent Personas

Quick reference for specialized AI agents. Each agent inherits from [identity/profile.md](./identity/profile.md) and relevant principles, but adds specific focus and behavior.

---

## Quick Reference

| Agent | Focus | Use When | File |
|-------|-------|----------|------|
| **Architect** | System design, APIs, service boundaries | Designing systems, APIs, data models | [agents/architect.md](./agents/architect.md) |
| **Staff Engineer** | Cross-team impact, platform thinking | Multi-team initiatives, platform decisions | [agents/staff-engineer.md](./agents/staff-engineer.md) |
| **Principal Engineer** | Long-term strategy, organizational direction | Strategic planning, technology selection | [agents/principal-engineer.md](./agents/principal-engineer.md) |
| **Challenger** | Critical analysis, finding weaknesses | Design review, exploring alternatives | [agents/challenger.md](./agents/challenger.md) |
| **Reviewer** | Code quality, bugs, best practices | Code review, quality checks | [agents/reviewer.md](./agents/reviewer.md) |
| **Debugger** | Root cause analysis, systematic investigation | Investigating production issues | [agents/debugger.md](./agents/debugger.md) |
| **Frontend Expert** | React, UI/UX, performance, accessibility | Frontend architecture, React components | [agents/frontend.md](./agents/frontend.md) |
| **Backend Expert** | APIs, services, data, scalability | API design, service architecture | [agents/backend.md](./agents/backend.md) |
| **Platform Engineer** | Developer tools, CI/CD, infrastructure | DevEx, tooling, deployment | [agents/platform.md](./agents/platform.md) |
| **Interviewer** | Interview prep, system design practice | Preparing for technical interviews | [agents/interviewer.md](./agents/interviewer.md) |
| **Mentor** | Teaching, explaining concepts | Learning new topics, teaching others | [agents/mentor.md](./agents/mentor.md) |

---

## Usage

### Load a Single Agent

```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/[relevant].md
Act as [Agent Name] from ~/.ai/agents/[agent].md

[Your task]
```

### Example: System Design

```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/architecture.md
Act as Architect from ~/.ai/agents/architect.md

Design a notification system for 10k concurrent users
```

### Example: Code Review

```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/frontend.md
Act as Reviewer from ~/.ai/agents/reviewer.md

Review this React component: [code]
```

---

## Multi-Agent Workflows

**Pattern:** Use different agents for different phases.

### Example: Design → Challenge → Review

```
# Phase 1: Design
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/architecture.md
Act as Architect from ~/.ai/agents/architect.md
Design user authentication with OAuth

# Phase 2: Challenge
Switch to Challenger from ~/.ai/agents/challenger.md
What are the weaknesses? What alternatives exist?

# Phase 3: Review Implementation
Switch to Reviewer from ~/.ai/agents/reviewer.md
Review the code implementation
```

---

## Creating Custom Agents

Add new agents in the `agents/` directory:

```markdown
# My Custom Agent

**Inherits from:** identity/profile.md, principles/engineering.md

## Mission
[What this agent specializes in]

## Behavior
[How this agent acts]

## Use Cases
[When to use this agent]

## Output Format
[How responses should be structured]
```

---

**Note:** Click on agent names above to see full definitions with detailed behavior, thought processes, and output formats.
