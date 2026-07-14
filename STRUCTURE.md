# AI Configuration System - Structure

```
ai-config/
│
├── README.md                    # Main documentation
├── QUICKSTART.md                # Quick start guide
├── CHANGELOG.md                 # Version history
├── .gitignore                   # Git ignore rules
├── setup.sh                     # Installation script
│
├── Core Configuration
│   ├── PROFILE.md              # Your professional profile
│   ├── PRINCIPLES.md           # Engineering principles
│   ├── STYLE.md                # Code & communication style
│   └── AGENTS.md               # Agent quick reference
│
├── agents/                      # Detailed agent definitions
│   ├── architect.md            # System design & architecture
│   ├── staff-engineer.md       # Cross-team leadership
│   ├── challenger.md           # Critical analysis
│   ├── reviewer.md             # Code review
│   └── frontend.md             # React/frontend expertise
│
├── prompts/                     # Reusable task prompts
│   ├── system-design.md        # System design template
│   ├── code-review.md          # Code review template
│   ├── debugging.md            # Debugging template
│   └── rfc-writing.md          # RFC writing template
│
├── templates/                   # Document templates
│   ├── RFC.md                  # Request for Comments
│   ├── ADR.md                  # Architecture Decision Record
│   ├── PR.md                   # Pull Request
│   └── DesignDoc.md            # Design Document
│
├── mcp/                         # Model Context Protocol
│   ├── README.md               # MCP setup guide
│   └── github.json             # GitHub MCP config
│
├── knowledge/                   # Domain knowledge (empty, for you to fill)
├── identity/                    # Identity files (empty, for you to fill)
└── principles/                  # Principles files (empty, for you to fill)
```

## File Counts

- **Core config:** 4 files
- **Agents:** 5 agents (Architect, Staff Engineer, Challenger, Reviewer, Frontend Expert)
- **Prompts:** 4 reusable prompts
- **Templates:** 4 document templates
- **Total:** ~30 files ready to use

## Usage Patterns

### Pattern 1: Quick Question
```
Load ~/.ai/PROFILE.md
[Your question]
```

### Pattern 2: Specialized Task
```
Load ~/.ai/PROFILE.md
Act as [Agent] from ~/.ai/agents/[agent].md
[Your task]
```

### Pattern 3: Multi-Agent Workflow
```
Load ~/.ai/PROFILE.md
Act as Architect → Design
Switch to Challenger → Critique
Switch to Reviewer → Review code
```

### Pattern 4: Use Prompt Template
```
Load ~/.ai/PROFILE.md
Act as [Agent]
[Copy content from ~/.ai/prompts/[prompt].md]
```

## Key Features

✅ **Single Source of Truth** - Define once, use everywhere
✅ **Tool Agnostic** - Works with ChatGPT, Claude, Copilot, Gemini
✅ **Composable** - Mix and match agents for complex workflows
✅ **Extensible** - Easy to add new agents, prompts, or templates
✅ **Version Controlled** - Track evolution of preferences
✅ **Professional Grade** - Built for Staff+ engineering workflows

## Philosophy

This is not just a collection of prompts. It's an **operating system for AI agents**:

- **Identity Layer:** Who you are (PROFILE.md)
- **Principles Layer:** How you think (PRINCIPLES.md, STYLE.md)
- **Agent Layer:** Specialized roles (agents/)
- **Task Layer:** Reusable workflows (prompts/)
- **Output Layer:** Structured documents (templates/)
- **Integration Layer:** External tools (mcp/)

## Next Steps

1. Run `./setup.sh` to create `~/.ai` symlink
2. Customize PROFILE.md, PRINCIPLES.md, STYLE.md
3. Try an agent in your next AI conversation
4. Use a prompt template for a real task
5. Generate an RFC or ADR from templates
6. Set up MCP for GitHub integration (optional)
7. Add project-specific config referencing global config

---

**Version:** 1.0.0
**Created:** 2026-07-14
**Philosophy:** Inspired by ChatGPT conversation about Staff Engineer AI configuration
