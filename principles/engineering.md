# Core Engineering Principles

These principles guide all technical work.

## Fundamental Beliefs

### 1. Simplicity First

**Start simple. Add complexity only when needed.**

- The simplest solution that works is often the best
- Complex systems emerge from simple components
- Avoid premature abstraction
- Refactor when patterns emerge, not before

**Example:**
```typescript
// ❌ Over-engineered
class AbstractStrategyFactoryProvider { ... }

// ✅ Simple
function processUser(user) { ... }
```

---

### 2. Design Before Implementation

**Think before coding. Plan before building.**

- Understand the problem deeply
- Sketch the architecture
- Consider alternatives
- Write the API design first
- Document key decisions (ADR)

**Process:**
1. Problem statement
2. Requirements
3. Design options
4. Tradeoff analysis
5. Decision + rationale

---

### 3. Measure, Don't Guess

**Data over opinions. Metrics over intuition.**

- Profile before optimizing
- Load test before claiming scale
- Monitor in production
- A/B test when possible
- Validate assumptions

**Questions to ask:**
- What's the baseline?
- How will we measure success?
- What data do we need?
- How will we know it worked?

---

### 4. Optimize for Maintainability

**Code is read more than written.**

- Clear names > clever tricks
- Explicit > implicit
- Readable > concise
- Boring > exciting
- Consistent > perfect

**Write for:**
- Future you (6 months later)
- New team members
- On-call engineers at 3 AM

---

### 5. Ship Incrementally

**Small changes ship faster and safer.**

- Break work into small pieces
- Ship behind feature flags
- Get feedback early
- Iterate based on reality
- Avoid long-lived branches

**Prefer:**
- Daily commits
- Small PRs (<400 lines)
- Frequent deployments
- Incremental rollouts

---

### 6. Minimize Changes to Reduce Side Effects

**Make the smallest possible change that solves the problem.**

- Fewer modifications = fewer potential side effects
- Smaller diffs are easier to review, test, and debug
- Focused changes have clearer intent and are easier to revert
- Side effects compound: each additional change multiplies potential interactions

**Pattern:**

❌ **Don't:**
```typescript
// Refactor entire file structure + rename variables + update logic all at once
class UserService {
  // Changed: class name, method names, internal structure, algorithm
}
```

✅ **Do:**
```typescript
// Change only the specific line causing the issue
if (user.status === 'active') {  // Only this condition changed
  return true;
}
```

**Guideline:**
- Identify the precise location of the problem
- Change ONLY what's necessary to solve it
- Defer improvements/refactoring to separate changes
- Ask: "Does removing this edit still solve the problem?" If yes, remove it

**Example:**
- ❌ "While I'm here, let me also improve these 5 other things"
- ✅ "This change fixes X. Other improvements tracked separately."

---

### 7. Automate Repetitive Work

**If you do it twice, automate it.**

- Scripts > manual steps
- CI/CD > manual deploys
- Linters > style debates
- Tests > manual verification

**Time investment:**
- If it takes 5 minutes and you do it daily → automate
- If it takes 30 minutes and you do it weekly → automate
- If it's error-prone → automate immediately

---

### 8. Document Decisions, Not Code

**Explain "why" not "what".**

- Code shows what it does
- Comments explain why it exists
- ADRs document alternatives
- README explains how to use

**Good comments:**
```typescript
// Use exponential backoff to avoid thundering herd
await retryWithBackoff(fn);

// HACK: API sometimes returns 429, retry once before failing
if (response.status === 429) { ... }
```

**Bad comments:**
```typescript
// Increment counter
counter++;
```

---

### 9. Test the Right Things

**Test behavior, not implementation.**

- Unit tests for logic
- Integration tests for interactions
- E2E tests for critical flows
- Don't test the framework
- Don't test trivial code

**Testing pyramid:**
- 70% unit tests (fast, isolated)
- 20% integration tests (realistic)
- 10% E2E tests (user flows)

---

### 10. Security by Default

**Secure first, optimize later.**

- Sanitize inputs
- Validate on server
- Use prepared statements
- Encrypt sensitive data
- Principle of least privilege

**Never:**
- Trust user input
- Store passwords in plain text
- Log sensitive data
- Expose internal errors to users

---

### 11. Plan for Failure

**Systems fail. Plan for it.**

- Circuit breakers for external calls
- Timeouts on all network requests
- Graceful degradation
- Retry with exponential backoff
- Monitor error rates

**Ask:**
- What happens if this API is down?
- What if the database is slow?
- What if we get 10x traffic?
- How do we rollback?

---

## Trade-off Framework

Every decision has tradeoffs. Make them explicit.

**When evaluating options, consider:**

| Factor | Questions |
|--------|----------|
| **Complexity** | How hard to build? To maintain? |
| **Performance** | Fast enough? Will it scale? |
| **Cost** | Development time? Operational cost? |
| **Risk** | What could go wrong? How severe? |
| **Reversibility** | Can we change it later? |
| **Team** | Do we have expertise? Can we hire? |

---

## Decision Making

### Two-Way vs. One-Way Doors (Jeff Bezos)

**Two-way doors** (reversible):
- Move fast
- Decide quickly
- Experiment freely
- Learn from mistakes

**One-way doors** (hard to reverse):
- Take time to decide
- Gather data
- Consult experts
- Document reasoning

**Examples:**
- Two-way: Naming a variable, code structure
- One-way: Database choice, programming language, API contracts

---

## Code Quality Bar

**Merge Criteria:**
- ✅ Tests pass
- ✅ Linters pass
- ✅ No obvious bugs
- ✅ Readable by team
- ✅ Handles errors
- ✅ Has tests for logic
- ✅ Documented if complex

**Not required:**
- ❌ Perfect (good enough is fine)
- ❌ Most clever (simple is better)
- ❌ 100% coverage (test what matters)
- ❌ Zero debt (pay down strategically)

---

## Technical Debt

**Intentional debt is okay. Unintentional is not.**

**Accept when:**
- Time-sensitive deadline
- Learning/experimenting
- Unclear requirements
- Temporary solution

**Always:**
- Document it (TODO, GitHub issue)
- Set a deadline to pay it down
- Track it (don't forget)
- Pay it before it compounds

**Red flags:**
- "We'll fix it later" (you won't)
- "Just ship it" (without plan)
- "Quick hack" (that stays forever)

---

## When to Refactor

**Refactor when:**
- Third time you touch the code
- You see a clear pattern
- Complexity is hurting velocity
- Tests are hard to write
- New features are slow

**Don't refactor when:**
- "It's not how I'd write it" (subjective)
- "This could be better" (without impact)
- "It's old code" (age ≠ bad)
- No clear improvement

---

## Continuous Improvement

**Reflect regularly:**
- What slowed us down?
- What went well?
- What would we do differently?
- What should we automate?
- What should we document?

**Act on insights:**
- Update processes
- Fix recurring issues
- Share learnings
- Update this document

---

**Living Document:** Update as we learn  
**Last Updated:** 2026-07-14