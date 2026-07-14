# How to Use This System

## Visual Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    AI CONFIGURATION SYSTEM                       │
│                   "OS for AI Agents"                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │         IDENTITY LAYER                   │
        │  ┌────────────┐  ┌──────────────┐      │
        │  │ PROFILE.md │  │ Who you are  │      │
        │  └────────────┘  └──────────────┘      │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │       PRINCIPLES LAYER                   │
        │  ┌──────────────┐  ┌──────────┐        │
        │  │ PRINCIPLES.md│  │ STYLE.md │        │
        │  │ How you think│  │ How you  │        │
        │  │              │  │communicate│        │
        │  └──────────────┘  └──────────┘        │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │          AGENT LAYER                     │
        │  ┌──────────┐  ┌──────────┐            │
        │  │Architect │  │  Staff   │            │
        │  │          │  │ Engineer │            │
        │  └──────────┘  └──────────┘            │
        │  ┌──────────┐  ┌──────────┐            │
        │  │Challenger│  │ Reviewer │            │
        │  └──────────┘  └──────────┘            │
        │  ┌──────────┐                           │
        │  │ Frontend │                           │
        │  └──────────┘                           │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │          TASK LAYER                      │
        │  ┌────────────┐  ┌──────────────┐      │
        │  │System      │  │Code Review   │      │
        │  │Design      │  │              │      │
        │  └────────────┘  └──────────────┘      │
        │  ┌────────────┐  ┌──────────────┐      │
        │  │Debugging   │  │RFC Writing   │      │
        │  └────────────┘  └──────────────┘      │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │        OUTPUT LAYER                      │
        │  ┌────────┐  ┌────────┐  ┌────────┐   │
        │  │  RFC   │  │  ADR   │  │   PR   │   │
        │  └────────┘  └────────┘  └────────┘   │
        │  ┌────────┐                            │
        │  │ Design │                            │
        │  │  Doc   │                            │
        │  └────────┘                            │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │      INTEGRATION LAYER                   │
        │  ┌────────┐  ┌────────┐  ┌────────┐   │
        │  │ GitHub │  │  Slack │  │ Postgres│  │
        │  │  MCP   │  │  MCP   │  │  MCP   │   │
        │  └────────┘  └────────┘  └────────┘   │
        └─────────────────────────────────────────┘
```

## Workflow Examples

### Example 1: Design a New System

```
You: Load ~/.ai/PROFILE.md
     Act as Architect from ~/.ai/agents/architect.md
     
     Design a user segment evaluation system.
     Requirements: [...]

AI:  [Uses your profile + principles + architect behavior]
     → Proposes architecture with diagrams
     → Explains tradeoffs
     → Provides alternatives

You: Switch to Challenger agent

AI:  [Same profile + principles + challenger behavior]
     → Questions assumptions
     → Finds edge cases
     → Proposes alternatives
     → Identifies risks

You: Thanks! Now generate an RFC.

AI:  [Uses RFC template]
     → Generates complete RFC document
```

### Example 2: Code Review

```
You: Load ~/.ai/PROFILE.md
     Act as Reviewer from ~/.ai/agents/reviewer.md
     
     Review this code: [paste code]

AI:  [Uses your profile + principles + reviewer behavior]
     → Checks for bugs
     → Evaluates readability
     → Suggests improvements
     → Identifies security issues
     → Checks tests
```

### Example 3: Staff Engineer Workflow

```
You: Load ~/.ai/PROFILE.md
     Act as Staff Engineer from ~/.ai/agents/staff-engineer.md
     
     5 teams are building similar authentication.
     Should we standardize?

AI:  [Uses your profile + principles + staff engineer behavior]
     → Evaluates cross-team impact
     → Considers alternatives
     → Proposes platform approach
     → Defines adoption strategy
     → Identifies metrics
```

## File Relationships

```
PROFILE.md ──────┐
                 ├──► AGENTS.md ──► Individual agents/
PRINCIPLES.md ───┤                   (inherit from all)
                 │
STYLE.md ────────┘
                                    ┌──► System Design
                                    │
prompts/ ────────────────────────┬──┼──► Code Review
(reusable templates)             │  │
                                 │  ├──► Debugging
                                 │  │
                                 │  └──► RFC Writing
                                 │
                                 │  ┌──► RFC.md
                                 │  │
templates/ ──────────────────────┼──┼──► ADR.md
(document structures)            │  │
                                 │  ├──► PR.md
                                 │  │
                                 │  └──► DesignDoc.md
                                 │
                                 └──► MCP configs
                                      (external tools)
```

## Integration Patterns

### Pattern 1: Global + Project Config

```
~/.ai/                          project/.github/
├── PROFILE.md                  ├── copilot-instructions.md
├── PRINCIPLES.md               │   "Load from ~/.ai"
└── agents/                     │   + project-specific context
    └── architect.md            │
                                └── Project inherits global
```

### Pattern 2: Multi-Agent Workflow

```
Session Start
    │
    ├─► Load PROFILE.md (once)
    │
    ├─► Agent 1: Architect
    │   └─► Design system
    │
    ├─► Agent 2: Challenger
    │   └─► Critique design
    │
    ├─► Agent 3: Reviewer
    │   └─► Review code
    │
    └─► All inherit same profile + principles
```

### Pattern 3: Tool Integration

```
AI Assistant ──► Load ~/.ai/PROFILE.md
                           │
                           ├──► Your identity
                           ├──► Your principles
                           └──► Your style
                           
AI Assistant ──► Use agent from ~/.ai/agents/
                           │
                           └──► Specialized behavior

AI Assistant ──► MCP ──► External tools
                    │
                    ├──► GitHub
                    ├──► Slack  
                    └──► Databases
```

## Quick Reference

| Want to... | Use... |
|------------|--------|
| Get consistent responses | Load PROFILE.md |
| Design a system | Architect agent |
| Challenge ideas | Challenger agent |
| Review code | Reviewer agent |
| Cross-team decision | Staff Engineer agent |
| React/frontend help | Frontend Expert agent |
| Write an RFC | RFC prompt + template |
| Document decision | ADR template |
| Debug an issue | Debugging prompt |

## Tips

1. **Always load PROFILE.md first** - This ensures consistency
2. **Pick the right agent** - Match agent to task
3. **Use prompts for common tasks** - Don't reinvent
4. **Generate documents from templates** - Quick structured output
5. **Switch agents mid-conversation** - Get different perspectives
6. **Evolve over time** - Update principles as you learn

---

**Remember:** This is your AI "operating system". Define once, use everywhere.
