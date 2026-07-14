# Contentsquare Knowledge Base

## Overview

Company-specific context, architecture patterns, and conventions at Contentsquare.

## Company Context

**Industry:** Digital Experience Analytics
**Product:** Analytics platform for understanding user behavior on websites and apps
**Scale:** Enterprise SaaS, millions of sessions processed daily
**Tech Stack:** TypeScript, React, Node.js, Micro-frontends

## Key Domains

### 1. Analytics
- **Session Replay**: Record and replay user sessions
- **Heatmaps**: Visualize user interactions (clicks, hovers, scrolls)
- **Journey Analysis**: Understand user flows through the product
- **Zoning Analysis**: Analyze engagement by page zones
- **Conversion Funnels**: Track conversion paths and drop-offs

### 2. User Segmentation
- **Segments**: Define user cohorts based on behavior and attributes
- **Custom Fields**: User-defined properties for segmentation
- **Real-time Filtering**: Query and filter sessions in real-time

### 3. Data Pipeline
- **Tag Collection**: JavaScript SDK collects user interactions
- **Ingestion**: High-throughput event ingestion
- **Processing**: Real-time and batch processing
- **Storage**: Optimized for fast queries on large datasets

## Architecture

### Micro-Frontend Architecture

**Structure:**
- **app-frontends**: Main monorepo for micro-frontends
- **service-***: Backend services (Go, Node.js)
- **gateway-web**: API gateway for frontend-service communication

**Key Patterns:**
```
┌─────────────────────────────────────────┐
│         app-frontends (MFEs)            │
│  ┌─────────┐ ┌─────────┐ ┌──────────┐  │
│  │ MFE #1  │ │ MFE #2  │ │  MFE #3  │  │
│  └────┬────┘ └────┬────┘ └─────┬────┘  │
└───────┼───────────┼────────────┼────────┘
        │           │            │
        └───────────┼────────────┘
                    │
           ┌────────▼────────┐
           │  gateway-web    │
           └────────┬────────┘
                    │
        ┌───────────┼───────────┐
        │           │           │
   ┌────▼────┐ ┌───▼────┐ ┌───▼────┐
   │service-1│ │service-2│ │service-3│
   └─────────┘ └─────────┘ └─────────┘
```

**MFE Communication:**
- **Route-based**: Each MFE owns specific routes
- **Shared state**: Minimal, prefer URL state
- **Events**: Custom events for cross-MFE communication
- **Shared UI**: `@cs/ui-library` for common components

### Backend Services

**Common Patterns:**
- **Go services**: High-throughput data processing
- **Node.js services**: API orchestration, BFF (Backend for Frontend)
- **gRPC**: Inter-service communication
- **REST**: Frontend-facing APIs

### Data Stack

**Storage:**
- **PostgreSQL**: Metadata, configuration
- **ClickHouse**: Analytics queries, large datasets
- **S3**: Session replay data, archives
- **Redis**: Caching, real-time state

**Processing:**
- **Kafka**: Event streaming
- **Flink**: Stream processing
- **Airflow**: Batch jobs, ETL

## Development Patterns

### Monorepo (app-frontends)

**Structure:**
```
app-frontends/
├── packages/
│   ├── mfe-dashboard/
│   ├── mfe-analytics/
│   └── shared/
│       ├── ui-library/
│       ├── api-client/
│       └── utils/
├── pnpm-workspace.yaml
└── package.json
```

**Key Commands:**
```bash
# Install dependencies
pnpm install

# Run specific MFE
pnpm --filter @cs/mfe-dashboard dev

# Build all packages
pnpm -r build

# Lint
pnpm lint
```

**Shared Dependencies:**
- Managed via pnpm workspaces
- Versioning: Independent per package
- Publishing: Internal npm registry

### Testing

**Frontend:**
- **Unit**: Vitest + Testing Library
- **Integration**: Playwright
- **E2E**: Cypress (being migrated to Playwright)

**Backend:**
- **Unit**: Go testing package, Jest (Node.js)
- **Integration**: TestContainers
- **Contract**: Pact (service boundaries)

### CI/CD

**Pipeline Stages:**
1. **Lint & Type Check** (< 2min)
2. **Unit Tests** (< 5min)
3. **Build** (< 5min)
4. **Integration Tests** (< 10min)
5. **Deploy to Dev** (automatic on merge)
6. **Deploy to Staging** (automatic)
7. **Deploy to Production** (manual approval)

**Environments:**
- **dev**: Latest changes, ephemeral
- **staging**: Production-like, stable
- **production**: Customer-facing

## Common Challenges

### 1. Cross-MFE State Management

❌ **Don't:** Global state across MFEs
```typescript
// Brittle, hard to maintain
window.__GLOBAL_STATE__ = { user, settings };
```

✅ **Do:** URL state or custom events
```typescript
// URL state for shareable state
const searchParams = new URLSearchParams(window.location.search);
const userId = searchParams.get('userId');

// Custom events for runtime communication
window.dispatchEvent(new CustomEvent('user-updated', { detail: user }));
```

---

### 2. API Gateway Routing

**Pattern: BFF per MFE**
```
/api/dashboard/* → service-dashboard
/api/analytics/* → service-analytics
/api/shared/*    → service-shared
```

**Authentication:**
- JWT tokens (short-lived)
- Refresh tokens (HTTP-only cookie)
- Gateway validates tokens before forwarding

---

### 3. Session Data Queries

**Challenge:** Querying large session datasets efficiently

**Solutions:**
- **Pre-aggregation**: Materialize common queries
- **Sampling**: Show partial results for large datasets
- **Time-based partitioning**: Query recent data first
- **Caching**: Cache frequent queries (Redis)

## Glossary

- **Session**: User visit to a website/app
- **Pageview**: Specific page within a session
- **Event**: User interaction (click, input, scroll)
- **Segment**: User cohort based on filters
- **Zoning**: Page divided into zones for analysis
- **Heatmap**: Visual representation of clicks/attention
- **Journey**: User flow through pages
- **Custom Field**: User-defined property for segmentation
- **Tag**: JavaScript snippet collecting user data

## References

- Internal Wiki: `wiki.contentsquare.com`
- Architecture Docs: `docs.contentsquare.com/architecture`
- Developer Portal: `dev.contentsquare.com`
- Slack Channels:
  - `#eng-frontend` - Frontend discussions
  - `#eng-backend` - Backend discussions
  - `#eng-platform` - Platform and infrastructure
  - `#eng-help` - General engineering help
