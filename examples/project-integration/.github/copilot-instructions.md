# Copilot Instructions for [Project Name]

**Load Personal Config:**
- Profile: `~/.ai/PROFILE.md`
- Principles: `~/.ai/PRINCIPLES.md`
- Style: `~/.ai/STYLE.md`
- Agents: `~/.ai/AGENTS.md`

---

## Project Overview

**Description:** [Brief project description]

**Tech Stack:**
- Frontend: [e.g., React 18, TypeScript, Vite]
- Backend: [e.g., Node.js, Express, PostgreSQL]
- Deployment: [e.g., Kubernetes, AWS]

**Team:** [Team name]
**Codebase:** [Monorepo | Polyrepo]

---

## Project-Specific Conventions

### Architecture

**Pattern:** [e.g., Micro-frontend, Monolithic, Microservices]

**Key Directories:**
```
src/
├── components/    # React components
├── pages/         # Page-level components
├── api/           # API integration
├── hooks/         # Custom React hooks
├── utils/         # Utility functions
└── types/         # TypeScript types
```

**Module Boundaries:**
- [Define what depends on what]

---

### Technology Choices

**State Management:** [e.g., Zustand, Redux Toolkit, Context API]
**Styling:** [e.g., Tailwind CSS, CSS Modules, styled-components]
**Testing:** [e.g., Vitest, Jest, Testing Library, Playwright]
**API Client:** [e.g., Fetch, Axios, Custom client]
**Forms:** [e.g., React Hook Form, Formik]

---

### Code Conventions

**Naming:**
```typescript
// Files
MyComponent.tsx          // Components (PascalCase)
useCustomHook.ts         // Hooks (camelCase with 'use' prefix)
user-api.ts             // Services (kebab-case)

// Folders
my-feature/             // kebab-case
```

**Imports:**
```typescript
// Absolute imports via path aliases
import { Button } from '@/components/Button';
import { api } from '@/api/client';
```

**Error Handling:**
```typescript
// Use custom error classes
throw new AppError('User not found', 404);
```

**Logging:**
```typescript
// Structured logging
logger.info('User logged in', { userId, timestamp });
```

---

### Testing Strategy

**Test Files:**
```
MyComponent.tsx
MyComponent.test.tsx    # Unit tests
MyComponent.spec.tsx    # Integration tests (if separate)
```

**Coverage Target:** [e.g., 80% for new code]

**What to Test:**
- ✅ Business logic
- ✅ User interactions
- ✅ Error handling
- ✅ Edge cases
- ❌ Third-party libraries
- ❌ Trivial code

---

### API Conventions

**REST Patterns:**
```
GET    /api/v1/users       # List
POST   /api/v1/users       # Create
GET    /api/v1/users/:id   # Get one
PUT    /api/v1/users/:id   # Update
DELETE /api/v1/users/:id   # Delete
```

**Response Format:**
```typescript
{
  "data": { ... },
  "status": 200,
  "message": "Success"
}

// Errors
{
  "error": "VALIDATION_ERROR",
  "message": "Invalid input",
  "details": { ... }
}
```

---

### Documentation

**Where to Document:**
- Code comments: Complex logic, "why" not "what"
- README: Setup, architecture, conventions
- ADRs: Significant decisions (`docs/adr/`)
- API Docs: OpenAPI/Swagger

**Style:**
```typescript
/**
 * Calculates user retention rate.
 * 
 * @param users - List of users
 * @param period - Time period to analyze
 * @returns Retention rate as percentage
 * 
 * @example
 * const rate = calculateRetention(users, '7d');
 * // => 65.5
 */
```

---

## Agent Preferences

**Default Agent:** [e.g., Frontend Expert, Backend Expert]

**Agent Selection:**
- Frontend work → Frontend Expert agent
- Backend work → Backend Expert agent
- Architecture discussions → Architect agent
- Code review → Reviewer agent
- Debugging → Debugger agent

---

## Knowledge References

**Always Reference:**
- `~/.ai/knowledge/react.md` - React patterns
- `~/.ai/knowledge/typescript.md` - TypeScript patterns
- `~/.ai/knowledge/[company].md` - Company conventions

---

## Project-Specific Patterns

### [Pattern Name]

**When to use:** [scenario]

**Example:**
```typescript
// Code example
```

**Why:** [explanation]

---

### [Another Pattern]

**When to use:** [scenario]

**Example:**
```typescript
// Code example
```

**Why:** [explanation]

---

## Common Tasks

### Adding a New Component
```bash
# 1. Create component file
src/components/MyComponent/MyComponent.tsx

# 2. Create test file
src/components/MyComponent/MyComponent.test.tsx

# 3. Export from index
src/components/MyComponent/index.ts

# 4. Update storybook (if applicable)
src/components/MyComponent/MyComponent.stories.tsx
```

---

### Adding a New API Endpoint
```typescript
// 1. Define route
app.get('/api/v1/resource', handler);

// 2. Add validation schema
const schema = z.object({ ... });

// 3. Implement handler
async function handler(req, res) { ... }

// 4. Add tests
describe('GET /api/v1/resource', () => { ... });

// 5. Document in OpenAPI
```

---

### Running Tests
```bash
# Unit tests
npm run test

# Integration tests
npm run test:integration

# E2E tests
npm run test:e2e

# Watch mode
npm run test:watch

# Coverage
npm run test:coverage
```

---

## Common Pitfalls

### [Pitfall Name]

❌ **Don't:**
```typescript
// Bad example
```

✅ **Do:**
```typescript
// Good example
```

**Why:** [explanation]

---

## Resources

- **Documentation:** [link]
- **Wiki:** [link]
- **Slack Channels:**
  - `#team-[name]` - Team discussion
  - `#eng-help` - General help
- **Key People:**
  - Tech Lead: @username
  - Product Manager: @username

---

## Getting Started

```bash
# Clone repository
git clone [repo-url]

# Install dependencies
npm install

# Set up environment
cp .env.example .env

# Run development server
npm run dev

# Run tests
npm test
```

---

**Note:** This file defines project-specific rules. It complements (doesn't replace) personal AI configuration in `~/.ai/`.
