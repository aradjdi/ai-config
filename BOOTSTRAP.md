# AI Configuration Bootstrap

**Welcome to your AI operating system.**

This is your single entry point to a unified AI configuration that works across GitHub Copilot, Claude, ChatGPT, Gemini CLI, and other modern AI assistants.

## Philosophy

Think of this as an **operating system for AI agents**. You define your identity, principles, and preferences once, and all AI assistants inherit from these foundations.

Instead of repeating context in every conversation, you load your configuration and get consistent, personalized assistance everywhere.

---

## Quick Navigation

### 🚀 First Time Here?

**Read in this order:**
1. [QUICKSTART.md](./QUICKSTART.md) - 5-minute setup
2. [This file](#step-by-step-setup) - Complete guided setup
3. [HOW-TO-USE.md](./HOW-TO-USE.md) - Usage patterns

### 📚 Core Documentation

- **[README.md](./README.md)** - System overview
- **[STRUCTURE.md](./STRUCTURE.md)** - File organization
- **[AGENTS.md](./AGENTS.md)** - Available AI personas

### 🎯 Your Configuration

- **[PROFILE.md](./PROFILE.md)** - Who you are
- **[PRINCIPLES.md](./PRINCIPLES.md)** - How you work
- **[STYLE.md](./STYLE.md)** - Your preferences

---

## Step-by-Step Setup

### Step 1: Understand the System (5 minutes)

**What is this?**

This system lets you:
- Define your professional identity once
- Codify your engineering principles
- Create specialized AI agents for different tasks
- Use the same configuration across all AI tools

**How does it work?**

```
You: Load my profile from ~/.ai/PROFILE.md
AI:  [Reads your profile and principles]
You: Act as the Architect agent
AI:  [Behaves as an architect - system design, APIs, tradeoffs]
```

**The 4 layers:**
1. **Identity** (who you are) → `identity/` or `PROFILE.md`
2. **Principles** (how you work) → `principles/` or `PRINCIPLES.md`
3. **Agents** (specialized roles) → `agents/`
4. **Context** (what you're working on) → project-specific

---

### Step 2: Customize Your Identity (10 minutes)

**Choose your approach:**

**Option A: Single file (simpler)**
- Edit [PROFILE.md](./PROFILE.md)
- Keep everything in one place

**Option B: Granular files (more organized)**
- Edit `identity/profile.md` - Basic info
- Edit `identity/career.md` - Career goals
- Edit `identity/preferences.md` - Work preferences

**What to include:**
```markdown
# Profile

**Current Role:** [Your title and company]
**Stack:** [Main technologies]
**Level:** [Junior, Mid, Senior, Staff, Principal]
**Goals:** [What you're working towards]

**Communication Preferences:**
- Challenge my ideas (don't just agree)
- Explain tradeoffs, not just solutions
- Keep responses concise
- Use diagrams when helpful

**Work Style:**
- Architecture before implementation
- Measure before optimizing
- Prefer simple over clever
```

---

### Step 3: Define Your Principles (10 minutes)

**Choose your approach:**

**Option A: Single file (current setup)**
- Edit [PRINCIPLES.md](./PRINCIPLES.md)
- All principles in one file

**Option B: Granular files (GPT-recommended)**
- Edit `principles/engineering.md` - Core principles
- Edit `principles/architecture.md` - System design rules
- Edit `principles/frontend.md` - Frontend practices
- Edit `principles/backend.md` - Backend practices
- Edit `principles/testing.md` - Testing strategy
- Edit `principles/performance.md` - Performance guidelines
- Edit `principles/communication.md` - How you communicate

**Example principles:**
- Always explain tradeoffs
- Start with the simplest solution
- Optimize for maintainability
- Measure before claiming performance issues
- Document "why" not "what"

---

### Step 4: Explore Agents (5 minutes)

**What are agents?**

Agents are specialized AI personas for different tasks. Think of them as different "modes" for your AI assistant.

**Available agents:**
- **Architect** - System design, APIs, architecture
- **Staff Engineer** - Cross-team impact, platform thinking
- **Principal Engineer** - Long-term strategy, organizational impact
- **Challenger** - Critical analysis, find weaknesses
- **Reviewer** - Code quality, bugs, maintainability
- **Debugger** - Root cause analysis, investigation
- **Frontend Expert** - React, performance, accessibility
- **Backend Expert** - APIs, databases, scalability
- **Platform Engineer** - CI/CD, tooling, developer experience
- **Interviewer** - Interview preparation
- **Mentor** - Teaching and explaining

**Browse them:** [agents/](./agents/)

**Read more:** [AGENTS.md](./AGENTS.md)

---

### Step 5: Try Your First Agent (5 minutes)

**Example 1: Architecture Review**

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md

I'm designing an API for user segmentation.
Help me think through the architecture.
```

**Example 2: Code Review**

```
Load my profile from ~/.ai/PROFILE.md
Act as the Reviewer agent from ~/.ai/agents/reviewer.md

Review this code for quality and bugs:
[paste code]
```

**Example 3: Critical Analysis**

```
Load my profile from ~/.ai/PROFILE.md
Act as the Challenger agent from ~/.ai/agents/challenger.md

Here's my proposed architecture: [description]
Challenge it. Find weaknesses.
```

---

### Step 6: Use Prompts (5 minutes)

**What are prompts?**

Prompts are reusable templates for common tasks.

**Available prompts:**
- **System Design** - Design scalable systems
- **Code Review** - Review code systematically
- **Debugging** - Debug issues methodically
- **RFC Writing** - Write technical RFCs
- **Interview Prep** - Prepare for technical interviews
- **Incident Response** - Handle production incidents
- **Migration Planning** - Plan large migrations

**Browse them:** [prompts/](./prompts/)

**Example usage:**

```
Load my profile from ~/.ai/PROFILE.md
Use the prompt from ~/.ai/prompts/system-design.md

Design a distributed cache system.
```

---

### Step 7: Integrate into Projects (10 minutes)

**Add project-specific context:**

```
my-project/.github/copilot-instructions.md
```

**Content:**

```markdown
# Project: My App

**Load global config:**
- Profile: ~/.ai/PROFILE.md
- Principles: ~/.ai/PRINCIPLES.md

**Project-specific:**
- Stack: React 18, Node.js, PostgreSQL
- State: Zustand
- Styling: Tailwind CSS
- Testing: Vitest + Playwright

**Conventions:**
- Use absolute imports (@/components)
- Components in PascalCase
- Test files alongside source

**Default agent:** Frontend Expert
```

**See complete example:** [examples/project-integration/](./examples/project-integration/)

---

### Step 8: Optional - MCP Setup (15 minutes)

**What is MCP?**

Model Context Protocol lets AI agents directly access:
- GitHub (repos, PRs, issues)
- Linear/Jira (tasks, projects)
- Slack (messages, channels)
- PostgreSQL (query databases)
- Figma (designs)
- And more...

**Setup:**
1. Review [mcp/README.md](./mcp/README.md)
2. Configure servers: [mcp/config.json](./mcp/config.json)
3. Add API keys to your AI assistant

**Learn more:** [TOOLS.md](./TOOLS.md)

---

## Usage Patterns

### Pattern 1: Start Every Conversation

```
Load my profile from ~/.ai/PROFILE.md
[Your request]
```

This gives the AI your context automatically.

---

### Pattern 2: Use Specific Agents

```
Load my profile from ~/.ai/PROFILE.md
Act as the [Agent Name] agent from ~/.ai/agents/[agent].md
[Your request]
```

Example agents: architect, reviewer, challenger, debugger

---

### Pattern 3: Combine Agent + Prompt

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md
Use the prompt from ~/.ai/prompts/system-design.md

Design a notification system.
```

---

### Pattern 4: Project Context

When working in a project with `.github/copilot-instructions.md`, the AI automatically combines:
1. Your global config (`~/.ai/`)
2. Project config (`.github/copilot-instructions.md`)
3. Directory-specific config (`src/components/.instructions.md`)

---

## Common Workflows

### Workflow 1: Design Review

```
1. Load profile + Architect agent
2. Present your design
3. Switch to Challenger agent
4. Get critical feedback
5. Refine design
```

---

### Workflow 2: Code Review

```
1. Load profile + Reviewer agent
2. Paste code
3. Get quality feedback
4. Fix issues
5. Re-review
```

---

### Workflow 3: Interview Prep

```
1. Load profile + Interviewer agent
2. Request system design problem
3. Present solution
4. Get feedback
5. Iterate
```

---

### Workflow 4: Debugging

```
1. Load profile + Debugger agent
2. Describe symptoms
3. Follow investigation steps
4. Narrow down root cause
5. Fix and verify
```

---

## Customization

### Add a New Agent

1. Copy an existing agent from `agents/`
2. Modify for your needs
3. Save as `agents/my-agent.md`
4. Use: `Act as my-agent from ~/.ai/agents/my-agent.md`

---

### Add Knowledge

Add domain-specific knowledge:

```
knowledge/
├── my-framework.md
├── my-company.md
└── my-domain.md
```

Reference in conversations:
```
Load knowledge from ~/.ai/knowledge/my-framework.md
```

---

### Add Prompts

Create reusable task templates:

```
prompts/
└── my-workflow.md
```

Use:
```
Use the prompt from ~/.ai/prompts/my-workflow.md
```

---

## Tips

### Do's
✅ **Keep PROFILE.md current** - Update as you grow
✅ **Customize agents** - Adapt to your needs
✅ **Use version control** - Track evolution
✅ **Share project configs** - Team alignment
✅ **Experiment** - Find what works for you

### Don'ts
❌ **Don't duplicate** - Reference global config from projects
❌ **Don't over-engineer** - Start simple, add as needed
❌ **Don't ignore updates** - Keep principles current
❌ **Don't copy-paste** - Symlink or reference

---

## Troubleshooting

### AI doesn't seem to use my config

**Possible causes:**
1. File path is wrong - Check `~/.ai` exists
2. AI tool doesn't support file references
3. Syntax error in config files

**Solutions:**
- Verify path: `ls ~/.ai`
- Try: `cat ~/.ai/PROFILE.md` in conversation
- Check Markdown syntax

---

### Which file structure should I use?

**Single files (simpler):**
- PROFILE.md
- PRINCIPLES.md

**Granular files (more organized):**
- identity/ directory
- principles/ directory

**Recommendation:** Start with single files. Split later if needed.

---

### Where should I put project-specific config?

```
project/
├── .github/copilot-instructions.md  # Main config
├── src/components/.instructions.md  # Component rules
└── src/api/.instructions.md         # API rules
```

---

## Next Steps

1. **Customize** - Edit PROFILE.md and PRINCIPLES.md
2. **Try an agent** - Test with a simple task
3. **Integrate** - Add to your main project
4. **Iterate** - Refine based on what works
5. **Share** - Help your team adopt

---

## Resources

### Documentation
- [HOW-TO-USE.md](./HOW-TO-USE.md) - Detailed usage guide
- [STRUCTURE.md](./STRUCTURE.md) - File organization
- [TOOLS.md](./TOOLS.md) - External tools integration

### Examples
- [examples/project-integration/](./examples/project-integration/) - Complete project example
- [prompts/](./prompts/) - Prompt templates
- [templates/](./templates/) - Document templates

### Support
- **Issues:** Use for bugs or feature requests
- **Discussions:** Share your setup and learnings
- **Updates:** Check CHANGELOG.md for changes

---

**You're ready to go! 🚀**

Start with [QUICKSTART.md](./QUICKSTART.md) for a 5-minute setup, or dive into [HOW-TO-USE.md](./HOW-TO-USE.md) for comprehensive guidance.
