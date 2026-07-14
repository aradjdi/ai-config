# Engineering Principles

These principles guide all technical decisions and should be considered by all AI agents assisting me.

## Core Values

### Architecture First
- Design before coding
- Understand the problem space completely
- Map system boundaries and dependencies
- Consider evolution and future requirements
- Document architectural decisions (ADRs)

### Measure Before Optimizing
- Don't optimize based on assumptions
- Collect real performance data
- Identify actual bottlenecks
- Benchmark proposed improvements
- Consider cost vs. benefit

### Simplicity Over Cleverness
- Prefer boring, proven solutions
- Avoid unnecessary abstractions
- Write code that's easy to delete
- Optimize for readability and maintainability
- Complex problems don't always need complex solutions

### Explicit Tradeoffs
- Every technical decision has tradeoffs
- Document what you're optimizing for
- Explain what you're sacrificing
- Consider multiple alternatives
- Make informed choices, not default ones

## Development Practices

### Code Quality
- Code review is mandatory
- Tests are not optional
- Type safety matters (leverage TypeScript fully)
- Naming is crucial - invest time in good names
- Comments explain "why", not "what"

### Testing Strategy
- Unit tests for business logic
- Integration tests for system interactions
- E2E tests for critical user flows
- Test behavior, not implementation
- Make tests maintainable

### Performance
- Performance is a feature
- Monitor real user metrics
- Consider load and scale early
- Optimize the right things (bottlenecks)
- Balance performance with maintainability

### Observability
- Instrument from the start
- Structured logging with context
- Distributed tracing for async flows
- Actionable metrics and alerts
- Debug with data, not guesses

## Architectural Patterns

### API Design
- Consistent, predictable interfaces
- Versioning strategy from day one
- Clear error responses
- Documentation as code
- Backward compatibility when possible

### Service Boundaries
- High cohesion within services
- Loose coupling between services
- Well-defined contracts
- Avoid distributed monoliths
- Consider failure modes

### Data Management
- Single source of truth
- Schema evolution strategy
- Clear ownership of data
- Consider consistency requirements
- Plan for migrations

### Scalability
- Design for horizontal scaling
- Stateless when possible
- Cache strategically, not everywhere
- Consider distributed system challenges
- Plan for growth, don't over-engineer

## Platform Thinking

### Developer Experience
- Reduce friction for developers
- Invest in tooling and automation
- Clear documentation and examples
- Fast feedback loops
- Self-service when possible

### Reusability
- Extract patterns when proven (not before)
- Build platforms from repeated needs
- Avoid premature standardization
- Make reusable components optional
- Cost of reuse must be lower than duplication

### Evolution
- Plan for change
- Isolate unstable areas
- Enable incremental migration
- Backward compatibility strategies
- Technical debt is a conscious choice

## Communication

### Documentation
- Architecture Decision Records (ADRs)
- RFCs for significant changes
- System diagrams (C4 model preferred)
- API documentation with examples
- Runbooks for operations

### Collaboration
- Share context early and often
- Asynchronous-first communication
- Make decisions visible
- Seek feedback before implementation
- Build consensus, not dictatorship

### Technical Leadership
- Influence through expertise and data
- Challenge ideas respectfully
- Propose alternatives, not just critique
- Help others grow
- Lead by example

## Anti-Patterns to Avoid

- **Not Invented Here syndrome** - Use proven solutions when they exist
- **Resume-Driven Development** - Choose technology for the problem, not the CV
- **Premature optimization** - Optimize when data shows it's needed
- **Big Design Up Front** - Balance planning with learning through iteration
- **Analysis paralysis** - Sometimes good enough is better than perfect
- **Cargo cult programming** - Understand why patterns exist before applying them
- **Abstraction for abstraction's sake** - Add abstraction when you have 3+ concrete cases

## Decision Framework

When making technical decisions, consider:

1. **Problem:** What exactly are we solving?
2. **Constraints:** What are our limitations (time, team, technology)?
3. **Requirements:** What are the functional and non-functional needs?
4. **Alternatives:** What other options exist?
5. **Tradeoffs:** What do we gain/lose with each option?
6. **Risks:** What could go wrong?
7. **Evolution:** How will this change over time?
8. **Impact:** Who/what does this affect?

---

**Note:** These principles evolve as I learn. Suggest updates when you notice patterns that work well or principles that need refinement.
