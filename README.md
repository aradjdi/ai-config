# AI Configuration System

This repository contains my personal AI agent configuration system - a unified environment that works across multiple AI assistants (GitHub Copilot, Claude, ChatGPT, Gemini CLI, etc.).

> **🚀 New here? Start with [BOOTSTRAP.md](./BOOTSTRAP.md)** - Complete setup and usage guide

## Philosophy

Treat this as an **operating system for AI agents**. Instead of repeating context in every conversation, define it once and let all agents inherit from these foundations.

## Structure

```
ai-config/
├── identity/         # Who I am and my preferences
├── principles/       # Engineering principles and guidelines
├── agents/          # Specialized AI personas
├── prompts/         # Reusable task templates
├── templates/       # Document templates (RFC, ADR, etc.)
├── knowledge/       # Domain-specific knowledge bases
└── mcp/            # Model Context Protocol configurations
```

## Quick Start

**See [BOOTSTRAP.md](./BOOTSTRAP.md) for complete setup instructions.**

Quick version:
1. Clone this repository
2. Create symlink: `ln -s ~/path/to/ai-config ~/.ai`
3. Configure your AI tools (see BOOTSTRAP.md)
4. Start using agents and prompts

## Documentation

- **[BOOTSTRAP.md](./BOOTSTRAP.md)** - Setup guide and getting started
- **[TOOLS.md](./TOOLS.md)** - External tools integration (MCP, CLI)
- **[AGENTS.md](./AGENTS.md)** - Available agent personas
- **[CHANGELOG.md](./CHANGELOG.md)** - Version history

## Key Files

- **[PROFILE.md](./PROFILE.md)** - My professional profile and preferences
- **[PRINCIPLES.md](./PRINCIPLES.md)** - Engineering principles I follow
- **[AGENTS.md](./AGENTS.md)** - Available AI personas and when to use them
- **[STYLE.md](./STYLE.md)** - Communication and coding style preferences

## Principles

1. **Single Source of Truth** - Define once, use everywhere
2. **Minimal Duplication** - Project-specific configs reference global ones
3. **Composable** - Mix and match agents, prompts, and principles
4. **Version Controlled** - Track evolution of preferences over time
5. **Tool Agnostic** - Works with any modern AI assistant

## Maintenance

As I learn and grow:
- Update principles when adopting new practices
- Add agents for new roles or specializations
- Expand knowledge bases with domain learnings
- Refine prompts based on what works well

---

**Last Updated:** 2026-07-14
