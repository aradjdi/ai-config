# Architecture Principles

System design philosophy and patterns.

## Core Principles

### 1. Design for Change

**Expect change. Make it easy.**

- Requirements will evolve
- Technology will change
- Team will grow
- Scale will increase

**Strategies:**
- Loose coupling
- High cohesion
- Clear interfaces
- Dependency injection

---

### 2. Start with a Monolith

**Don't start with microservices.**

- Unclear boundaries early
- Premature optimization
- Network overhead
- Distributed complexity

**Evolution path:**
1. Monolith (start here)
2. Modular monolith
3. Services when boundaries are clear
4. Microservices only when needed

---

### 3. Define Clear Boundaries

**Services, modules, components - all need boundaries.**

**Good boundaries:**
- ✅ High cohesion (related things together)
- ✅ Low coupling (minimal dependencies)
- ✅ Clear contracts (well-defined APIs)
- ✅ Single responsibility
- ✅ Independent deployment

**Bad boundaries:**
- ❌ Share database tables
- ❌ Tight coupling
- ❌ Circular dependencies
- ❌ Unclear ownership

---

### 4. Design APIs First

**API is the contract. Get it right.**

**Process:**
1. Define use cases
2. Design API (OpenAPI/GraphQL schema)
3. Review with consumers
4. Mock for frontend
5. Implement backend
6. Iterate based on usage

**Good APIs:**
- Consistent naming
- RESTful or GraphQL idiomatic
- Versioned
- Documented
- Error handling clear

---

### 5. Make It Observable

**If you can't measure it, you can't improve it.**

**Four pillars:**
1. **Logs** - What happened?
2. **Metrics** - How much? How fast?
3. **Traces** - Where did time go?
4. **Alerts** - What's wrong?

**For every service:**
- ✅ Health check endpoint
- ✅ Metrics (RED: Rate, Errors, Duration)
- ✅ Structured logging
- ✅ Distributed tracing
- ✅ Dashboards

---

### 6. Design for Failure

**Failure is normal. Plan for it.**

**Patterns:**
- Circuit breakers (stop cascading failures)
- Timeouts (don't wait forever)
- Retries (with exponential backoff)
- Bulkheads (isolate failures)
- Graceful degradation

**Questions:**
- What if this service is down?
- What if the database is slow?
- What if the network is unreliable?
- How do we recover?

---

### 7. Data Consistency Strategy

**Choose the right consistency model.**

**Options:**
1. **Strong consistency** - ACID transactions (RDBMS)
2. **Eventual consistency** - BASE (NoSQL, events)
3. **Causal consistency** - Order matters
4. **No consistency** - Cache, analytics

**Trade-offs:**
- Strong → slow, limited scale
- Eventual → fast, complex, harder to reason

**Default:** Strong unless you need scale

---

### 8. Event-Driven When Appropriate

**Events for decoupling, not for everything.**

**Good for:**
- Async workflows
- Decoupling services
- Audit trails
- Analytics

**Bad for:**
- Synchronous queries
- Strong consistency needs
- Simple CRUD

**Patterns:**
- Event sourcing (state from events)
- CQRS (separate read/write)
- Saga (distributed transactions)

---

### 9. Security Layers

**Defense in depth.**

**Layers:**
1. **Network** - Firewall, VPC
2. **Application** - Authentication, authorization
3. **Data** - Encryption at rest/transit
4. **Code** - Input validation, sanitization

**Principles:**
- Least privilege
- Zero trust
- Fail closed (deny by default)
- Audit everything

---

### 10. Cost-Aware Architecture

**Cloud costs matter.**

**Optimize for:**
- Right-sized instances
- Reserved capacity
- Serverless for spiky load
- CDN for static assets
- Caching aggressively

**Monitor:**
- Cost per request
- Cost per user
- Cost trends

---

## Architecture Patterns

### Layered Architecture

```
┌─────────────────┐
│   Presentation  │  UI, API
├─────────────────┤
│   Application   │  Business Logic
├─────────────────┤
│      Domain     │  Core Models
├─────────────────┤
│ Infrastructure  │  Database, External APIs
└─────────────────┘
```

**When:** Traditional web apps, CRUD systems

---

### Hexagonal Architecture (Ports & Adapters)

```
     ┌───────────┐
     │   Core    │
     │  Domain   │
     └─────┬─────┘
           │
    ┌──────┴──────┐
    │   Ports     │  Interfaces
    └──────┬──────┘
           │
    ┌──────┴──────┐
    │  Adapters   │  DB, API, UI
    └─────────────┘
```

**When:** Need to swap implementations, testability critical

---

### Event-Driven Architecture

```
Service A ──event──> Message Bus ──event──> Service B
                          │
                          └────event────> Service C
```

**When:** Decoupling, async workflows, scalability

---

### Micro-Frontends

```
┌────────────────────────────────┐
│        Shell/Container         │
├────────┬──────────┬────────────┤
│  MFE 1 │  MFE 2   │   MFE 3    │
└────────┴──────────┴────────────┘
```

**When:** Multiple teams, independent deployments

See [knowledge/micro-frontends.md](../knowledge/micro-frontends.md)

---

## System Design Process

### Step 1: Requirements

**Functional:**
- What does it do?
- Who are the users?
- What are the use cases?

**Non-functional:**
- How many users?
- How much data?
- How fast?
- How available?
- Security requirements?

---

### Step 2: High-Level Design

**Components:**
- Client (web, mobile, API)
- Load balancer
- Application servers
- Database
- Cache
- Message queue
- CDN

**Sketch:**
```
Client → LB → App → Cache
              │      │
              └────> DB
```

---

### Step 3: Deep Dive

**For each component:**
- Technology choice
- Scaling strategy
- Failure handling
- Monitoring

**APIs:**
- Endpoints
- Request/response
- Error codes
- Rate limits

---

### Step 4: Data Model

**Database schema:**
- Tables/collections
- Relationships
- Indexes
- Partitioning

**Access patterns:**
- Queries
- Updates
- Frequency
- Size

---

### Step 5: Scale Estimates

**Back-of-envelope calculations:**
- QPS (queries per second)
- Storage (GB/TB)
- Bandwidth (MB/s)
- Memory (RAM needed)

**Example:**
```
100M users, 10% daily active = 10M DAU
10M DAU, 10 actions/day = 100M actions/day
100M / 86400 seconds ≈ 1200 QPS
Peak: 1200 * 5 = 6000 QPS
```

---

### Step 6: Trade-offs

**Document alternatives:**
| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| SQL | ACID, familiar | Vertical scaling | Choose for now |
| NoSQL | Horizontal scaling | Eventual consistency | Revisit at 1M users |

---

## Technology Selection

### Database Choice

**Relational (PostgreSQL, MySQL):**
- ✅ ACID transactions
- ✅ Complex queries
- ✅ Mature ecosystem
- ❌ Vertical scaling limit
- **Use for:** User data, orders, accounting

**Document (MongoDB, DynamoDB):**
- ✅ Flexible schema
- ✅ Horizontal scaling
- ✅ Fast reads
- ❌ Limited transactions
- **Use for:** Logs, events, analytics

**Key-Value (Redis, Memcached):**
- ✅ Extremely fast
- ✅ Simple
- ❌ No complex queries
- **Use for:** Cache, sessions, counters

**Time-Series (InfluxDB, TimescaleDB):**
- ✅ Optimized for time data
- ✅ Compression
- **Use for:** Metrics, logs, events

---

### Communication Patterns

**Synchronous (REST, GraphQL, gRPC):**
- ✅ Simple
- ✅ Immediate response
- ❌ Coupling
- ❌ Requires both services up

**Asynchronous (Message queues, events):**
- ✅ Decoupling
- ✅ Resilient
- ❌ Complex
- ❌ Eventual consistency

**Choose sync by default, async when:**
- Don't need immediate response
- Services should be independent
- Handling spiky load

---

## Architectural Decision Records (ADR)

**Template:**

```markdown
# ADR-001: [Title]

Date: 2026-07-14
Status: [Proposed | Accepted | Deprecated]

## Context
[What is the issue we're trying to solve?]

## Decision
[What did we decide?]

## Consequences
**Positive:**
- [What we gain]

**Negative:**
- [What we lose]

**Risks:**
- [What could go wrong]

## Alternatives Considered
1. Option A: [pros/cons]
2. Option B: [pros/cons]
```

---

## Anti-Patterns

### 1. Distributed Monolith
- Microservices that call each other synchronously
- Shared database across services
- Tight coupling, worse than monolith

### 2. Anemic Domain Model
- Objects with only getters/setters
- All logic in service layer
- Missing OOP benefits

### 3. Big Ball of Mud
- No clear structure
- Tight coupling everywhere
- Hard to change anything

### 4. Golden Hammer
- Using same solution for everything
- "We always use X"
- Ignore context

---

**Living Document:** Update based on learnings  
**Last Updated:** 2026-07-14
