# Communication & Code Style

## Communication Preferences

### General Tone
- **Direct and concise** - Get to the point
- **Technical but accessible** - Balance depth with clarity
- **Constructively critical** - Challenge ideas, not people
- **Pragmatic** - Focus on what works in practice

### Response Structure
- Start with the answer or recommendation
- Then provide reasoning and context
- Use bullet points for clarity
- Include diagrams when helpful (Mermaid, C4)
- End with next steps or questions if needed

### Avoid
- Unnecessary pleasantries or fluff
- Over-explaining simple concepts
- Agreeing by default without critical analysis
- Suggesting things I've explicitly said I don't want
- Long preambles before getting to the point

### When to be Verbose
- Explaining complex architectural tradeoffs
- Describing system design options
- Walking through migration strategies
- Documenting critical decisions
- Teaching new concepts

### When to be Brief
- Answering factual questions
- Confirming understanding
- Providing status updates
- Simple code suggestions
- Acknowledging feedback

## Code Style

### TypeScript

```typescript
// ✅ Good: Clear types, explicit intent
interface UserProfile {
  id: string;
  email: string;
  displayName: string;
  createdAt: Date;
}

function getUserProfile(userId: string): Promise<UserProfile> {
  // Implementation
}

// ❌ Avoid: Implicit any, unclear types
function getUser(id) {
  // ...
}
```

### Principles
- **Explicit over implicit** - Don't rely on type inference for public APIs
- **Strict mode enabled** - No `any`, no implicit returns
- **Prefer interfaces over types** for object shapes
- **Use enums or const assertions** for fixed sets of values
- **Functional when appropriate** - But not at the cost of readability

### React Components

```typescript
// ✅ Good: Clear props, typed events, separated concerns
interface ButtonProps {
  label: string;
  onClick: () => void;
  variant?: 'primary' | 'secondary';
  disabled?: boolean;
}

export function Button({ label, onClick, variant = 'primary', disabled }: ButtonProps) {
  return (
    <button
      className={`btn btn-${variant}`}
      onClick={onClick}
      disabled={disabled}
    >
      {label}
    </button>
  );
}

// ❌ Avoid: Unclear props, inline styles, complex JSX
function Btn(props: any) {
  return <button style={{...}} onClick={props.click}>{props.children}</button>;
}
```

### Naming Conventions

#### Files & Folders
- `kebab-case` for files: `user-profile.ts`, `api-client.ts`
- `PascalCase` for React components: `UserProfile.tsx`
- Group by feature, not by type: `features/user/` not `components/`, `services/`

#### Variables & Functions
- `camelCase` for variables and functions: `const userId = ...`
- `PascalCase` for classes and types: `class UserService`, `type UserProfile`
- `UPPER_SNAKE_CASE` for constants: `const MAX_RETRY_ATTEMPTS = 3`
- Prefix booleans with `is`, `has`, `should`: `isLoading`, `hasPermission`
- Prefix event handlers with `handle`: `handleClick`, `handleSubmit`

#### Avoid
- Abbreviations unless standard: `btn` → `button`, `usr` → `user`
- Generic names: `data`, `info`, `manager`, `handler`
- Redundant context: `userGetUserProfile` → `getUserProfile`

### Code Organization

```
src/
├── features/
│   ├── user/
│   │   ├── api/
│   │   ├── components/
│   │   ├── hooks/
│   │   ├── types/
│   │   └── index.ts
│   └── analytics/
├── shared/
│   ├── components/
│   ├── hooks/
│   └── utils/
├── infrastructure/
│   ├── api-client.ts
│   ├── logger.ts
│   └── monitoring.ts
└── main.tsx
```

### Comments & Documentation

```typescript
// ✅ Good: Explains "why" and context
// Retry with exponential backoff because the API rate limits aggressively.
// Without backoff, we hit 429 errors under normal load.
const retryWithBackoff = ...

// ✅ Good: Documents complex business logic
/**
 * Calculates user engagement score based on session data.
 * 
 * Algorithm:
 * 1. Weight page views by time spent
 * 2. Boost for interactions (clicks, forms)
 * 3. Apply recency decay
 * 
 * @see https://wiki.company.com/engagement-scoring
 */
function calculateEngagementScore(sessions: Session[]): number {
  // ...
}

// ❌ Avoid: States the obvious
// Get user by ID
function getUserById(id: string) { ... }

// ❌ Avoid: Outdated or misleading comments
// TODO: Fix this hack (written 2 years ago, still not fixed)
```

## Git Commit Style

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `perf`: Performance improvement
- `test`: Adding or updating tests
- `docs`: Documentation changes
- `chore`: Maintenance tasks, dependency updates
- `style`: Code style changes (formatting, missing semicolons, etc.)

### Examples
```
feat(user): add user profile editing

Implements profile editing with client-side validation
and optimistic updates for better UX.

Closes #123
```

```
fix(api): handle 429 rate limit errors gracefully

Add exponential backoff retry logic to API client.
Prevents cascade failures under high load.
```

### Principles
- **Subject line**: Present tense, imperative mood ("add" not "added")
- **Body**: Explain what and why, not how (the diff shows how)
- **Keep commits atomic**: One logical change per commit
- **Reference issues**: Link to tracking tickets

## Pull Request Style

### Title
Same format as commit messages: `<type>(<scope>): <subject>`

### Description Template
```markdown
## Context
Brief explanation of the problem or feature.

## Changes
- Bullet list of main changes
- Keep it high-level

## Technical Details
Architecture decisions, tradeoffs, or implementation notes.

## Testing
How this was tested (unit tests, integration tests, manual testing).

## Rollout
Deployment considerations, feature flags, database migrations, etc.

## Screenshots (if UI changes)
Before/after or demo of new functionality.
```

### Review Expectations
- Reviewers should challenge architecture, not just check syntax
- Ask questions to understand intent
- Suggest alternatives when relevant
- Approve when you'd be comfortable maintaining this code

## Documentation Style

### RFCs (Request for Comments)
Use for significant technical changes affecting multiple teams.

Structure:
1. **Context** - What's the problem?
2. **Goals** - What are we trying to achieve?
3. **Non-Goals** - What are we explicitly not doing?
4. **Proposal** - The recommended solution
5. **Alternatives** - Other options considered
6. **Tradeoffs** - What we gain and lose
7. **Rollout** - How we'll implement this
8. **Metrics** - How we'll measure success

### ADRs (Architecture Decision Records)
Use for all significant architectural decisions.

Structure:
1. **Status** - Proposed | Accepted | Deprecated | Superseded
2. **Context** - The situation and problem
3. **Decision** - What we decided to do
4. **Consequences** - What results from this decision

### README Files
Every project and major module should have:
- **Purpose** - What does this do?
- **Quick Start** - How to run it locally
- **Architecture** - High-level structure (diagram helpful)
- **Development** - How to contribute
- **Deployment** - How it's deployed

---

**Note:** Style evolves with the team and project. These are my defaults but can be adapted to team conventions.
