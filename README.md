# AI Configuration System

Personal AI configuration system - a unified environment that works across multiple AI assistants (GitHub Copilot, Claude, ChatGPT, Gemini, etc.).

> **🚀 New here? Read [docs/GUIDE.md](./docs/GUIDE.md)** for complete setup and usage

---

## What Is This?

An **operating system for AI agents**. Define your identity, principles, and preferences once - use them everywhere.

```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/architecture.md
Act as Architect from ~/.ai/agents/architect.md

Design a caching system for 10k requests/second...
```

---

## Quick Start

### 1. Install
```bash
cd ~/Perso/aradjdi/ai-config
./scripts/setup.sh
```

### 2. Customize
```bash
# Edit with your information
code ~/.ai/identity/profile.md
code ~/.ai/identity/career.md
code ~/.ai/identity/preferences.md
```

### 3. Use
```
Load ~/.ai/identity/profile.md
Act as Architect from ~/.ai/agents/architect.md

[Your question or task]
```

---

## Structure

```
ai-config/
├── identity/         # Who you are (load every time)
│   ├── profile.md
│   ├── career.md
│   └── preferences.md
│
├── principles/       # How you work (load selectively)
│   ├── engineering.md
│   ├── architecture.md
│   ├── frontend.md
│   └── ...
│
├── agents/          # Specialized personas (load one at a time)
│   ├── architect.md
│   ├── staff-engineer.md
│   └── ...
│
├── knowledge/       # What you know (load on-demand)
│   ├── react.md
│   ├── typescript.md
│   └── ...
│
├── prompts/         # Task templates
├── templates/       # Document templates (RFC, ADR)
└── docs/           # Documentation
    └── GUIDE.md    # Complete guide
```

---

## Documentation

| Document | Purpose |
|----------|---------|
| [docs/GUIDE.md](./docs/GUIDE.md) | Complete setup and usage guide |
| [AGENTS.md](./AGENTS.md) | Available agent personas |
| [STYLE.md](./STYLE.md) | Communication preferences |
| [TOOLS.md](./TOOLS.md) | External tools (MCP) |
| [CHANGELOG.md](./CHANGELOG.md) | Version history |

---

## Core Principles

1. **Minimal Context** - Load only what's needed per conversation
2. **Single Source of Truth** - Each fact exists in one place
3. **Granular Structure** - Small, focused files over monoliths
4. **Selective Loading** - Choose what to load based on task
5. **Version Controlled** - Track evolution over time

See [principles/ai-context.md](./principles/ai-context.md) for details.

---

## Available Agents

| Agent | Use When |
|-------|----------|
| [Architect](./agents/architect.md) | Designing systems, APIs, services |
| [Staff Engineer](./agents/staff-engineer.md) | Cross-team initiatives |
| [Challenger](./agents/challenger.md) | Need critical review |
| [Reviewer](./agents/reviewer.md) | Code review |
| [Debugger](./agents/debugger.md) | Investigating issues |
| [Frontend Expert](./agents/frontend.md) | React, UI, performance |

See [AGENTS.md](./AGENTS.md) for full list.

---

## Usage Examples

### Design a System
```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/architecture.md
Act as Architect from ~/.ai/agents/architect.md

Design a notification system for 10k concurrent users
```

### Review Code
```
Load ~/.ai/identity/profile.md
Load ~/.ai/principles/frontend.md
Act as Reviewer from ~/.ai/agents/reviewer.md

Review this React component: [code]
```

### Debug Issue
```
Load ~/.ai/identity/profile.md
Act as Debugger from ~/.ai/agents/debugger.md

Users report slow page loads. Symptoms: [details]
```

---

## Maintenance

Update when:
- ✏️ Career or role changes → Update `identity/`
- 📚 Learn new patterns → Update `principles/`
- 🛠️ Gain expertise → Add to `knowledge/`
- 🎭 Need new perspective → Add to `agents/`

---

**Last Updated:** 2026-07-14
