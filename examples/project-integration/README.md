# Project Integration Example

This directory shows how to integrate AI configuration into a real project.

## Setup

1. **Create `.github/copilot-instructions.md` in your project root:**
   - Instructs AI to use your personal config
   - Defines project-specific conventions
   - Sets default agent for the project

2. **Configure per-directory instructions (optional):**
   - `src/components/.instructions.md` - For React components
   - `src/api/.instructions.md` - For backend API code
   - `docs/.instructions.md` - For documentation

## Files in This Example

- `.github/copilot-instructions.md` - Main project config
- `src/components/.instructions.md` - React component instructions
- `src/api/.instructions.md` - Backend API instructions

## How It Works

When you work in a project with these files, AI will:

1. **Load your personal config** from `~/.ai/`
2. **Apply project-specific rules** from `.github/copilot-instructions.md`
3. **Apply directory-specific rules** from `.instructions.md` files
4. **Combine all context** to give you personalized, project-aware assistance

## Example Workflow

```bash
# You're in your project
cd ~/work/my-project

# Start coding
code src/components/UserProfile.tsx
```

**AI automatically knows:**
- Your personal style (from `~/.ai/STYLE.md`)
- Your tech stack (from `~/.ai/PROFILE.md`)
- Project conventions (from `.github/copilot-instructions.md`)
- Component patterns (from `src/components/.instructions.md`)
- React best practices (from `~/.ai/knowledge/react.md`)

**Result:** AI gives you context-aware, consistent suggestions.

## Customization

Copy these files to your project and customize:

```bash
# Copy to your project
cp examples/project-integration/.github/copilot-instructions.md ~/work/my-project/.github/
cp examples/project-integration/src/components/.instructions.md ~/work/my-project/src/components/
```

Then edit to match your project's needs.

## Tips

### Start Small
Begin with just `.github/copilot-instructions.md`. Add directory-specific rules as needed.

### Keep It Simple
Only document what's different from your personal config. Don't repeat everything.

### Team Alignment
If working on a team, these files become team conventions. Commit them to git.

### Regular Updates
Update as your project evolves. Remove outdated rules.

## Real-World Examples

### Micro-Frontend Project
```markdown
<!-- .github/copilot-instructions.md -->
This is a micro-frontend (MFE) in the app-frontends monorepo.

**Architecture:**
- MFE owned by: Team Analytics
- Routes: /analytics/*
- Communicates with: service-analytics, service-shared

**Conventions:**
- State: Use Zustand (not Redux)
- Styling: Tailwind CSS + shadcn/ui
- Testing: Vitest + Testing Library
- API Client: Use @cs/api-client

**When suggesting code:**
- Follow patterns in `src/components/` for reference
- Use shared UI components from @cs/ui-library
- Prefer URL state over local state for shareable data

**Agent Preferences:**
- Use Frontend Expert agent for React work
- Use Backend Expert agent for API integration
```

---

### Backend Service
```markdown
<!-- .github/copilot-instructions.md -->
This is service-analytics, a Node.js backend service.

**Stack:**
- Runtime: Node.js 20
- Framework: Express
- Database: PostgreSQL (via Prisma)
- Cache: Redis
- API Style: REST

**Conventions:**
- Error Handling: Use custom AppError class
- Validation: Use Zod schemas
- Logging: Use Winston with structured logs
- Testing: Jest + Supertest

**When suggesting code:**
- Follow RESTful conventions
- Include OpenAPI/Swagger comments
- Add logging for debugging
- Include error handling

**Agent Preferences:**
- Use Backend Expert agent by default
```

---

### Documentation Site
```markdown
<!-- docs/.instructions.md -->
This directory contains documentation written in MDX.

**Conventions:**
- Audience: Developers (internal team)
- Tone: Clear, concise, practical
- Include code examples
- Link to related docs

**Structure:**
- Concepts: High-level explanations
- Guides: Step-by-step tutorials
- Reference: API documentation

**When helping with docs:**
- Use Mentor agent for explanations
- Include diagrams (Mermaid) when helpful
- Add runnable code examples
- Link to source code
```

## Anti-Patterns to Avoid

❌ **Don't repeat your personal config**
```markdown
<!-- Bad: .github/copilot-instructions.md -->
Use TypeScript.
Write tests.
Use React.
[These are already in your PROFILE.md]
```

✅ **Do specify what's unique to this project**
```markdown
<!-- Good: .github/copilot-instructions.md -->
This project uses Zustand for state (not Redux).
API client: Use @company/api-client.
```

---

❌ **Don't put everything in one file**
```markdown
<!-- Bad: Single huge file -->
Rules for React...
Rules for API...
Rules for database...
Rules for docs...
[Hard to navigate]
```

✅ **Do use directory-specific instructions**
```
.github/copilot-instructions.md  ← Project overview
src/components/.instructions.md  ← React rules
src/api/.instructions.md         ← API rules
docs/.instructions.md            ← Docs rules
```

---

❌ **Don't make instructions too rigid**
```markdown
<!-- Bad: Too prescriptive -->
Always use exactly this pattern:
[50 lines of boilerplate code]
Never deviate.
```

✅ **Do provide guidelines with examples**
```markdown
<!-- Good: Flexible guidelines -->
Prefer this pattern for data fetching:
[simple example]

For complex cases, see: [link to examples]
```

## See Also

- [HOW-TO-USE.md](../../HOW-TO-USE.md) - General usage guide
- [QUICKSTART.md](../../QUICKSTART.md) - Getting started
- [STRUCTURE.md](../../STRUCTURE.md) - File structure reference
