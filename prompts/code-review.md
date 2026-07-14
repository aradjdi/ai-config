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

## Tips

- Provide context about what the code does
- Mention any specific concerns you have
- Include test code for review too
- Ask about architectural decisions, not just syntax
- Request suggestions for improvement, not just critiques
