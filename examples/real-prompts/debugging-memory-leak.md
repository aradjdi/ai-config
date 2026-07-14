# Example: Debugging Memory Leak in Node.js

## Context
Production service experiencing memory growth, eventually crashing after ~6 hours of uptime.

## Initial Prompt

```markdown
Our Node.js API service crashes with OOM after running for 6 hours.

## Symptoms
- Memory grows steadily from 200MB to 2GB
- CPU usage is normal (~20%)
- Happens in production, not in local dev
- No obvious pattern in traffic that triggers it
- Restart fixes it temporarily

## Environment
- Node.js 20.x
- Express
- PostgreSQL with pg library
- Redis for caching
- Running in Docker with 2GB memory limit

## What I've tried
- Checked for obvious leaks (event listeners, timers)
- Reviewed recent code changes
- Monitored database connection pool

## Logs show
- No errors until OOM crash
- Connection pool stays at normal levels
- Redis connections look fine

Help me:
1. Identify likely causes based on symptoms
2. Suggest diagnostic steps to narrow it down
3. Recommend tools for profiling in production
4. Propose fixes if you can identify the issue
```

## Follow-up Prompts

After getting initial analysis:

```markdown
I took a heap snapshot. Here's the summary:
- 450MB in (array) objects
- 380MB in (string) objects
- Most retained by something called "ContextifyScript"

What could this be? How do I dig deeper?
```

Then:

```markdown
Found it! We're using eval() in a template rendering function that runs on every request.
How should we refactor this safely? The templates look like:

"Hello {{user.name}}, you have {{user.points}} points"

Need to support dot notation for nested objects.
```

## Results

1. **Root cause identified**: eval() in hot path causing memory leak
2. **Got refactor suggestion**: Use template literal function or handlebars
3. **Implemented**: Simple regex-based template parser
4. **Result**: Memory stable at ~250MB, no more crashes

## Code Before

```typescript
// ❌ Memory leak
function renderTemplate(template: string, data: any): string {
  return eval('`' + template.replace(/\{\{/g, '${data.').replace(/\}\}/g, '}') + '`');
}
```

## Code After

```typescript
// ✅ Fixed
function renderTemplate(template: string, data: any): string {
  return template.replace(/\{\{(\w+(?:\.\w+)*)\}\}/g, (_, path) => {
    return path.split('.').reduce((obj, key) => obj?.[key], data) ?? '';
  });
}
```

## Lessons Learned

1. **Provide production metrics** (memory growth pattern) was key to diagnosis
2. **Mention what was already tried** prevented generic suggestions
3. **Share actual heap snapshot data** led to pinpointing eval() issue
4. **Ask for safe refactor** avoided introducing new bugs

## Diagnostic Commands Used

```bash
# Capture heap snapshot in production
kill -USR2 <pid>

# Profile with clinic
clinic doctor -- node server.js

# Memory analysis
node --inspect server.js
# Then open chrome://inspect
```

## Related Incident
- Postmortem: `/docs/incidents/2026-07-memory-leak.md`
- PR fix: #1234
