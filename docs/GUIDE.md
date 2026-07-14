# Complete AI Configuration Guide

**Complete setup, usage, and maintenance guide for your AI configuration system.**

---

## Table of Contents

1. [What Is This?](#what-is-this)
2. [Installation](#installation)
3. [Configuration](#configuration)
4. [Usage Patterns](#usage-patterns)
5. [File Organization](#file-organization)
6. [Advanced Usage](#advanced-usage)
7. [Maintenance](#maintenance)

---

## What Is This?

This is your **personal AI configuration system** - a unified environment that works across multiple AI assistants (GitHub Copilot, Claude, ChatGPT, Gemini, etc.).

### Philosophy

Think of this as an **operating system for AI agents**. Instead of repeating context in every conversation, define it once and let all agents inherit from these foundations.

### Benefits

- ✅ **Consistent assistance** - Same quality across all AI tools
- ✅ **Minimal repetition** - Define once, use everywhere
- ✅ **Specialized agents** - Different personas for different tasks
- ✅ **Focused context** - Load only what's needed
- ✅ **Version controlled** - Track evolution of preferences

---

## Installation

### Step 1: Clone or Fork

```bash
# If using this template
git clone https://github.com/aradjdi/ai-config.git ~/Perso/aradjdi/ai-config

# Or create your own
mkdir -p ~/Perso/yourname/ai-config
cd ~/Perso/yourname/ai-config
git init
```

### Step 2: Run Setup Script

```bash
cd ~/Perso/aradjdi/ai-config
chmod +x scripts/setup.sh
./scripts/setup.sh
```

This creates a symlink: `~/.ai` → `~/Perso/aradjdi/ai-config`

### Step 3: Verify Installation

```bash
ls -la ~/.ai
# Should show: ~/.ai -> /Users/yourname/Perso/aradjdi/ai-config

cat ~/.ai/identity/profile.md
# Should display your profile
```

---

## Configuration

### Step 1: Update Your Identity

Edit the identity files with your actual information:

```bash
# Basic professional info
code ~/.ai/identity/profile.md

# Career goals and aspirations
code ~/.ai/identity/career.md

# Work preferences and style
code ~/.ai/identity/preferences.md
```

### Step 2: Customize Principles (Optional)

The default principles are designed for Staff+ engineers. Adjust if needed:

```bash
# Review and modify as needed
code ~/.ai/principles/engineering.md
code ~/.ai/principles/architecture.md
code ~/.ai/principles/frontend.md
```

### Step 3: Configure AI Tools

#### GitHub Copilot

In your project, create `.github/copilot-instructions.md`:

```markdown
# Project Context

Load core identity and principles:
- ~/.ai/identity/profile.md
- ~/.ai/principles/engineering.md

Use the Architect agent for design questions.
Use the Reviewer agent for code reviews.

## Project-Specific Context
[Add your project details here]
```

#### Claude Desktop / ChatGPT / Other

Start conversations with:

```
Load my profile from ~/.ai/identity/profile.md
Load principles from ~/.ai/principles/engineering.md
Act as the Architect agent from ~/.ai/agents/architect.md

[Your question or task]
```

---

## Usage Patterns

### Pattern 1: Quick Question

**When:** Simple questions, no specialized context needed

```
Load ~/.ai/identity/profile.md

What's the best way to handle API rate limiting in Node.js?
```

### Pattern 2: Specialized Agent

**When:** Task-specific work (design, review, debugging)

```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/architecture.md
Act as Architect from ~/.ai/agents/architect.md

Design a real-time notification system that handles 10k concurrent users.
```

### Pattern 3: Multi-Agent Workflow

**When:** Complex tasks requiring different perspectives

```
Load ~/.ai/identity/profile.md

# Step 1: Design
Act as Architect from ~/.ai/agents/architect.md
Design user authentication with OAuth

# Step 2: Challenge
Switch to Challenger from ~/.ai/agents/challenger.md
What are the weaknesses in this design?

# Step 3: Review
Switch to Reviewer from ~/.ai/agents/reviewer.md
Review the implementation code
```

### Pattern 4: Using Prompts

**When:** Common tasks with established templates

```
Load ~/.ai/identity/profile.md
Act as Architect from ~/.ai/agents/architect.md

[Copy template from ~/.ai/prompts/system-design.md]
[Fill in your requirements]
```

### Pattern 5: Domain-Specific Knowledge

**When:** Working with specific technologies

```
Load ~/.ai/identity/profile.md
Load ~/.ai/knowledge/react.md
Load ~/.ai/knowledge/typescript.md
Act as Frontend Expert from ~/.ai/agents/frontend.md

Build a data table component with virtualization for 50k rows
```

---

## File Organization

### Core Structure

```
ai-config/
├── identity/           # Who you are (load every time)
│   ├── profile.md     # Basic info, role, stack
│   ├── career.md      # Goals and aspirations
│   └── preferences.md # Work style and communication
│
├── principles/        # How you work (load selectively)
│   ├── engineering.md # General engineering principles
│   ├── architecture.md # System design principles
│   ├── frontend.md    # Frontend-specific principles
│   ├── backend.md     # Backend-specific principles
│   ├── testing.md     # Testing philosophy
│   └── performance.md # Performance optimization
│
├── knowledge/         # What you know (load on-demand)
│   ├── react.md       # React patterns
│   ├── typescript.md  # TypeScript best practices
│   ├── kubernetes.md  # K8s operational knowledge
│   └── ...
│
├── agents/           # Specialized personas (load one at a time)
│   ├── architect.md  # System design
│   ├── staff-engineer.md # Cross-team leadership
│   ├── challenger.md # Critical analysis
│   └── ...
│
├── prompts/          # Task templates (copy and fill)
│   ├── system-design.md
│   ├── code-review.md
│   └── ...
│
└── templates/        # Document templates
    ├── RFC.md
    ├── ADR.md
    └── ...
```

### Loading Strategy

**Minimal Context (fastest):**
```
Load ~/.ai/identity/profile.md only
```

**Standard Context (most common):**
```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/[relevant].md
Load ~/.ai/agents/[agent].md
```

**Full Context (when needed):**
```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/engineering.md
Load ~/.ai/principles/architecture.md
Load ~/.ai/knowledge/[technology].md
Load ~/.ai/agents/[agent].md
```

---

## Advanced Usage

### Custom Agents

Create new specialized agents in `agents/` directory:

```markdown
# My Custom Agent

**Inherits from:** identity/profile.md, principles/engineering.md

## Mission
[What this agent specializes in]

## Behavior
[How this agent acts differently]

## Use Cases
[When to use this agent]
```

### Project-Specific Config

For each project, create `.github/copilot-instructions.md`:

```markdown
# Load global context
- ~/.ai/identity/profile.md
- ~/.ai/principles/engineering.md
- ~/.ai/principles/frontend.md

# Project conventions
- Use Tailwind for styling
- State management with Zustand
- API calls via React Query
- Tests with Vitest

# Default agents
- Design: Architect agent
- Review: Reviewer agent
- Debug: Debugger agent
```

### MCP Integration

Connect AI to external tools using Model Context Protocol:

1. Edit `mcp/config.json`
2. Add MCP servers (GitHub, Linear, PostgreSQL, etc.)
3. Configure in Claude Desktop or compatible tools

See [MCP README](../mcp/README.md) for details.

---

## Maintenance

### When to Update

**Update identity/** when:
- Job change
- Stack changes
- Career goals evolve
- Work preferences change

**Update principles/** when:
- You adopt new practices
- Learn better patterns
- Team conventions change
- Technology evolves

**Add knowledge/** when:
- Learn new technology deeply
- Establish patterns in a domain
- Document company-specific knowledge

**Add agents/** when:
- Need new specialized perspective
- Develop new expertise
- Identify gaps in current agents

### Version Control

Commit changes regularly:

```bash
cd ~/.ai
git add -A
git commit -m "Update frontend principles with new React patterns"
git push
```

### Review and Refine

Quarterly review:
- Are principles still relevant?
- Do agents serve their purpose?
- Is knowledge base current?
- Any duplications to remove?

---

## Troubleshooting

### AI Not Loading Files

**Problem:** AI says it can't read files  
**Solution:** Use full paths: `~/.ai/identity/profile.md`

### Context Too Large

**Problem:** Exceeding token limits  
**Solution:** Load fewer files, use selective loading pattern

### Inconsistent Responses

**Problem:** AI not following your style  
**Solution:** Ensure you're loading identity + relevant principles

### File Not Found

**Problem:** Symlink broken  
**Solution:** Re-run `./scripts/setup.sh`

---

## Getting Help

- **Issues:** Open issue on GitHub
- **Questions:** Check existing discussions
- **Updates:** Watch repository for changes

---

**Last Updated:** 2026-07-14
