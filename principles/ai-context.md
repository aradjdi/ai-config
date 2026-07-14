# AI Context Management Principles

**How to structure AI configuration files for minimal context and maximum efficiency.**

---

## Core Principle: Minimize Context Per Conversation

**Goal:** Load only what's needed for each conversation.

**Why:**
- Faster AI responses (less tokens to process)
- Lower costs (tokens = money)
- More focused answers (less noise)
- Better performance (smaller context windows)

---

## Rules

### 1. Granular Over Monolithic

**❌ Don't:**
```
Load ~/.ai/EVERYTHING.md  (500 lines)
```

**✅ Do:**
```
Load ~/.ai/identity/profile.md      (50 lines)
Load ~/.ai/principles/frontend.md   (100 lines)
Load ~/.ai/agents/reviewer.md       (100 lines)
```

**Benefit:** Load 250 lines instead of 500 lines

---

### 2. Single Source of Truth

**Each fact should exist in exactly ONE place.**

**❌ Don't:**
- Define "career goals" in PROFILE.md AND identity/career.md
- List "architecture principles" in PRINCIPLES.md AND principles/architecture.md
- Show "React patterns" in STYLE.md AND knowledge/react.md

**✅ Do:**
- Career goals → **only** in identity/career.md
- Architecture principles → **only** in principles/architecture.md
- React patterns → **only** in knowledge/react.md

---

### 3. Reference, Don't Repeat

**Link to detailed files instead of copying content.**

**❌ Don't:**
```markdown
# AGENTS.md
## Architect Agent
- Design systems
- Consider scalability
- Document decisions
[Full 200-line agent definition copied here]

## Staff Engineer Agent
[Another 200 lines copied here]
```

**✅ Do:**
```markdown
# AGENTS.md
| Agent | Focus | File |
|-------|-------|------|
| Architect | System design | [agents/architect.md] |
| Staff Engineer | Cross-team | [agents/staff-engineer.md] |
```

---

### 4. Load on Demand

**Only load knowledge when you need it.**

**❌ Don't load everything:**
```
Load profile.md
Load principles.md (includes frontend, backend, architecture, testing, performance)
Load knowledge.md (includes React, TypeScript, Kubernetes, etc.)
```

**✅ Load selectively:**
```
# For frontend work:
Load identity/profile.md
Load principles/frontend.md
Load knowledge/react.md
Load agents/frontend.md

# For system design:
Load identity/profile.md
Load principles/architecture.md
Load agents/architect.md
```

---

### 5. Prefer Small Files

**Target: 50-150 lines per file.**

**Why:**
- Easier to load selectively
- Clearer scope
- Simpler to maintain
- Faster to scan

**Split large files:**
- `PRINCIPLES.md` (300 lines) → Split into 6 files (~50 lines each)
- `knowledge/full-stack.md` (500 lines) → Split by technology

---

### 6. Structure by Concern

**Organize by what the file is about, not when it's used.**

**Good structure:**
```
principles/
  ├── engineering.md      # General principles
  ├── architecture.md     # System design
  ├── frontend.md         # Frontend-specific
  ├── backend.md          # Backend-specific
  ├── testing.md          # Testing philosophy
  └── performance.md      # Performance optimization
```

**Bad structure:**
```
principles/
  ├── always-load.md      # Mixed concerns
  ├── sometimes-load.md   # Mixed concerns
  └── rarely-load.md      # Mixed concerns
```

---

### 7. Separate Identity, Principles, Knowledge

**Three distinct categories:**

1. **Identity** - Who you are (load every time)
   - Profile info
   - Career goals
   - Communication preferences

2. **Principles** - How you work (load selectively)
   - Engineering philosophy
   - Domain-specific principles

3. **Knowledge** - What you know (load on-demand)
   - Technology patterns
   - Tool usage
   - Domain expertise

---

## File Size Guidelines

| File Type | Target Size | Max Size | Reason |
|-----------|-------------|----------|---------|
| Identity | 50-80 lines | 100 lines | Load every time |
| Principles | 80-120 lines | 150 lines | Load selectively |
| Knowledge | 100-200 lines | 300 lines | Reference material |
| Agents | 100-150 lines | 200 lines | Specialized behavior |
| Prompts | 50-100 lines | 150 lines | Task templates |

---

## Loading Patterns

### Pattern 1: Minimal (50-100 lines)
**When:** Quick questions, simple tasks
```
Load identity/profile.md
```

### Pattern 2: Standard (150-300 lines)
**When:** Most common tasks
```
Load identity/profile.md
Load principles/[relevant].md
Load agents/[agent].md
```

### Pattern 3: Focused (250-400 lines)
**When:** Specialized work in one domain
```
Load identity/profile.md
Load principles/[domain].md
Load knowledge/[technology].md
Load agents/[specialist].md
```

### Pattern 4: Comprehensive (400-600 lines)
**When:** Complex, cross-cutting tasks
```
Load identity/profile.md
Load principles/engineering.md
Load principles/[domain1].md
Load principles/[domain2].md
Load knowledge/[tech1].md
Load knowledge/[tech2].md
Load agents/[agent].md
```

---

## Prompt Writing Principles

### Teach How to Build, Not What to Avoid

**Focus on positive construction instructions rather than negative constraints.**

**Why:**
- Negative framing teaches BOTH right and wrong patterns (Pink Elephant Effect)
- "Do not use X" makes the LLM aware of X as a valid option
- LLMs pattern-match on all words in the prompt, including negatives

**Pattern:**

❌ **Don't:**
```
Do not use 'event' as type. Do not use 'eventId' field.
```

✅ **Do:**
```
Build the type field: use literal 'symbol' for numeric IDs,
'builtin' for enum values, 'custom' for string identifiers.
```

❌ **Don't:**
```
array of datasource IDs (not objects)
```

✅ **Do:**
```
array of bare project ID numbers: [418396, 418496]
```

**Key Strategy:**
Show the correct construction pattern explicitly. If constraint awareness is needed, state what TO use, not what NOT to use.

---

## Anti-Patterns to Avoid

### ❌ The Kitchen Sink
Loading everything "just in case"
```
Load all of ~/.ai/*
```

### ❌ The Monolith
One giant file with everything
```
EVERYTHING.md (1500 lines)
```

### ❌ The Duplication
Same content in multiple files
```
PROFILE.md: Career goals
identity/career.md: Career goals (duplicate)
```

### ❌ The Outdated Reference
Files that reference deleted files
```
"See PRINCIPLES.md" (deleted file)
```

---

## Validation Checklist

Before committing changes, check:

- [ ] No file exceeds recommended size
- [ ] No duplicate content across files
- [ ] All references point to existing files
- [ ] Loading patterns make sense
- [ ] README.md reflects current structure
- [ ] Each file has clear, focused purpose

---

## Maintenance

### Monthly Review
- Check for duplications
- Verify file sizes
- Update outdated content
- Remove unused files

### When Adding Content
1. **Find the right file** - Don't create new unless needed
2. **Check for duplicates** - Search before adding
3. **Keep it focused** - Split if file gets too large
4. **Update references** - If restructuring

---

**Remember:** The goal is to make each conversation with AI as efficient as possible by loading exactly what's needed and nothing more.
