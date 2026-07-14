# Knowledge Base

This directory contains domain-specific knowledge, patterns, and best practices that AI agents can reference.

## Purpose

- **Reusable Knowledge**: Company conventions, tech stack patterns, common solutions
- **Context**: Give AI agents domain-specific context
- **Consistency**: Ensure AI gives advice aligned with your practices
- **Learning**: Document lessons learned

## Structure

```
knowledge/
├── README.md (this file)
├── react.md (React patterns and best practices)
├── typescript.md (TypeScript guidelines)
├── contentsquare.md (Company-specific context)
├── micro-frontends.md (Micro-frontend architecture)
└── [add more as needed]
```

## How AI Uses This

When you work on a React component, AI can reference `react.md` for:
- Preferred patterns
- Common pitfalls to avoid
- Performance best practices
- Testing strategies

When you work on TypeScript code, AI can reference `typescript.md` for:
- Type system patterns
- Utility types usage
- Generic constraints
- Common type problems

## Creating New Knowledge Files

### When to Create

- Company-specific conventions
- Technology you use frequently
- Domain knowledge (e.g., analytics, authentication)
- Lessons learned from incidents
- Team-wide patterns

### Template

```markdown
# [Topic Name]

## Overview
Brief description of what this covers.

## Key Principles
- Principle 1
- Principle 2

## Common Patterns

### Pattern Name
**When to use:** [scenario]

**Implementation:**
```[language]
[code example]
```

**Tradeoffs:**
- Pro: [benefit]
- Con: [limitation]

## Anti-Patterns
### Anti-Pattern Name
❌ **Don't do this:**
```[language]
[bad code]
```

✅ **Do this instead:**
```[language]
[good code]
```

**Why:** [explanation]

## References
- [Internal docs]
- [External resources]
```

## Tips

### Keep It Focused
Each file should cover one domain or technology.

### Use Examples
Code examples are more valuable than abstract descriptions.

### Keep It Current
Update when patterns change or you learn better approaches.

### Link to Real Code
Reference actual projects when possible.

### Document the "Why"
Explain not just what to do, but why.

## Integration

### In Conversations
```
Load knowledge from ~/.ai/knowledge/react.md
I'm building a data table component.
```

### In Project Config
```markdown
<!-- .github/copilot-instructions.md -->
When working on React components, reference:
- ~/.ai/knowledge/react.md
- ~/.ai/knowledge/typescript.md
```

### In Agent Definitions
Agents automatically inherit access to knowledge files.

---

**Start small.** Add knowledge files as you encounter patterns worth documenting.
