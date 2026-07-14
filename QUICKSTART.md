# Quick Start Guide

Welcome to your AI Configuration System! This guide will help you get started quickly.

## What You Have

A complete AI configuration system that works across multiple AI assistants (GitHub Copilot, Claude, ChatGPT, Gemini, etc.).

```
ai-config/
├── PROFILE.md          # Your professional profile
├── PRINCIPLES.md       # Your engineering principles
├── STYLE.md           # Code & communication style
├── AGENTS.md          # Available AI personas
├── agents/            # Detailed agent definitions
├── prompts/           # Reusable prompt templates
├── templates/         # Document templates (RFC, ADR, etc.)
├── mcp/              # MCP server configurations
└── setup.sh          # Setup script
```

## 1. Initial Setup

### Run the Setup Script

```bash
cd ~/Perso/aradjdi/ai-config
./setup.sh
```

This creates a symlink at `~/.ai` pointing to this directory.

### Customize Your Profile

Edit key files to match your preferences:

1. **[PROFILE.md](./PROFILE.md)** - Update with your actual information
2. **[PRINCIPLES.md](./PRINCIPLES.md)** - Adjust engineering principles
3. **[STYLE.md](./STYLE.md)** - Customize coding style preferences

## 2. Using with AI Assistants

### With ChatGPT or Claude

Start your conversation with:

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md

[Your question or task]
```

### With GitHub Copilot Chat

In your project, create or update `.github/copilot-instructions.md`:

```markdown
# Project Context

Load global context from ~/.ai/PROFILE.md and ~/.ai/PRINCIPLES.md

## Default Agent
Use the Architect agent from ~/.ai/agents/architect.md for design questions.
Use the Reviewer agent from ~/.ai/agents/reviewer.md for code reviews.

## Project-Specific Context
[Add project-specific details here]
```

### With VS Code (File References)

When chatting with Copilot in VS Code, you can reference files:

```
@~/.ai/PROFILE.md @~/.ai/agents/staff-engineer.md

How should we approach standardizing authentication across teams?
```

## 3. Available Agents

Choose the right agent for your task:

| Task | Agent | File |
|------|-------|------|
| System design | Architect | [agents/architect.md](./agents/architect.md) |
| Cross-team initiatives | Staff Engineer | [agents/staff-engineer.md](./agents/staff-engineer.md) |
| Critical review | Challenger | [agents/challenger.md](./agents/challenger.md) |
| Code review | Reviewer | [agents/reviewer.md](./agents/reviewer.md) |
| React/Frontend | Frontend Expert | [agents/frontend.md](./agents/frontend.md) |

## 4. Using Prompts

Pre-built prompts for common tasks:

### System Design
Use: [prompts/system-design.md](./prompts/system-design.md)

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent

[Copy the system design prompt template]
```

### Code Review
Use: [prompts/code-review.md](./prompts/code-review.md)

### Debugging
Use: [prompts/debugging.md](./prompts/debugging.md)

### Writing RFCs
Use: [prompts/rfc-writing.md](./prompts/rfc-writing.md)

## 5. Using Templates

Generate documents quickly:

### RFC (Request for Comments)
```bash
cp ~/.ai/templates/RFC.md ./docs/rfcs/001-auth-standardization.md
# Edit with your content
```

### ADR (Architecture Decision Record)
```bash
cp ~/.ai/templates/ADR.md ./docs/adrs/001-use-react-query.md
# Edit with your content
```

### Pull Request
```bash
cp ~/.ai/templates/PR.md ./.github/pull_request_template.md
# Customize for your project
```

## 6. Example Workflows

### Workflow 1: Design a New Feature

```
Load my profile from ~/.ai/PROFILE.md
Act as the Architect agent from ~/.ai/agents/architect.md

I need to design [feature].
Requirements:
- [Requirement 1]
- [Requirement 2]

Please provide architecture with tradeoffs.
```

Then:
```
Switch to Challenger agent from ~/.ai/agents/challenger.md

Challenge the architecture we just designed. What could go wrong?
```

### Workflow 2: Code Review

```
Load my profile from ~/.ai/PROFILE.md
Act as the Reviewer agent from ~/.ai/agents/reviewer.md

Review this code:
[paste code]

Focus on bugs, performance, and maintainability.
```

### Workflow 3: Write an RFC

```
Load my profile from ~/.ai/PROFILE.md
Act as the Staff Engineer agent from ~/.ai/agents/staff-engineer.md

Help me write an RFC for standardizing [topic] across teams.

Problem: [describe]
Current state: [describe]
Proposed solution: [describe]

Help me structure this and identify concerns.
```

## 7. MCP Setup (Optional)

MCP (Model Context Protocol) allows AI assistants to access external tools.

### For Claude Desktop

1. Get a GitHub Personal Access Token: https://github.com/settings/tokens
2. Edit `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_your_token_here"
      }
    }
  }
}
```

3. Restart Claude Desktop

See [mcp/README.md](./mcp/README.md) for more details.

## 8. Tips

### Single Source of Truth
Define your preferences once in the global config. Reference them in projects.

### Composable
Mix and match agents. Start with Architect, then switch to Challenger, then Reviewer.

### Evolve
Update your principles and agents as you learn. This is a living system.

### Version Control
Commit changes to Git. Track how your preferences evolve over time.

### Share
You can share specific agents or prompts with teammates.

## 9. Project-Specific Config

In each project, create lightweight config that references global:

```markdown
# .github/copilot-instructions.md

Load global context:
- ~/.ai/PROFILE.md
- ~/.ai/PRINCIPLES.md
- ~/.ai/STYLE.md

Default agent: Architect

## Project Context
- Next.js 14 app
- PostgreSQL database
- Deployed on Vercel
- Team of 3 engineers

## Conventions
- Use App Router (not Pages Router)
- Prefer server components
- API routes in app/api
```

## 10. Next Steps

1. ✅ Run `./setup.sh`
2. ✅ Customize `PROFILE.md`, `PRINCIPLES.md`, `STYLE.md`
3. Try using an agent in your next conversation
4. Use a prompt template for a real task
5. Create an RFC or ADR from a template
6. Set up MCP (optional but powerful)
7. Add project-specific config to your repositories

## Need Help?

- Check individual agent files for detailed behavior
- Look at prompt templates for examples
- Review templates for document structure
- Refer to [AGENTS.md](./AGENTS.md) for agent overview

---

**Remember:** This system is designed to reduce repetition. Define once, use everywhere. Make AI assistants work consistently across all your tools.
