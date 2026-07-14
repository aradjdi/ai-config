# Code Review Prompt

Use this prompt to get AI assistance with code reviews.

---

## Prompt Template

```
Load my profile from ~/.ai/PROFILE.md
Act as the Reviewer agent from ~/.ai/agents/reviewer.md

Please review this code:

## Context
[What does this code do? What problem does it solve?]

## Code

[Paste code here or specify file path]

## Specific Areas of Concern
[Optional: specific things you want feedback on]
- [Concern 1]
- [Concern 2]

Please check for:
1. Bugs and edge cases
2. Security vulnerabilities
3. Performance issues
4. Readability and maintainability
5. Test coverage
6. Potential improvements
```

---

## Example Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Reviewer agent

Please review this React component:

## Context
User profile editing component with optimistic updates

## Code

```typescript
import { useState } from 'react';
import { updateUserProfile } from './api';

export function ProfileEditor({ userId, initialData }) {
  const [data, setData] = useState(initialData);
  const [loading, setLoading] = useState(false);

  async function handleSave() {
    setLoading(true);
    const result = await updateUserProfile(userId, data);
    setData(result);
    setLoading(false);
  }

  return (
    <form onSubmit={handleSave}>
      <input
        value={data.name}
        onChange={e => setData({ ...data, name: e.target.value })}
      />
      <button disabled={loading}>Save</button>
    </form>
  );
}
```

## Specific Areas of Concern
- Error handling
- Race conditions
- Type safety

Please provide a thorough review.
```

---

## For Pull Request Review

```
Load my profile from ~/.ai/PROFILE.md
Act as the Reviewer agent

Review this Pull Request:

**PR Title:** [Title]
**Description:** [What the PR does]
**Files Changed:**
- [File 1]: [Summary of changes]
- [File 2]: [Summary of changes]

**Code:** [Paste relevant code sections or provide file paths]

Focus on:
- Architecture and design
- Potential bugs
- Missing tests
- Breaking changes
```

---

## Tips

- Provide context about what the code does
- Mention any specific concerns you have
- Include test code for review too
- Ask about architectural decisions, not just syntax
- Request suggestions for improvement, not just critiques
