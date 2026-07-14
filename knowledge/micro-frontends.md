# Micro-Frontend Knowledge Base

## Overview

Micro-frontend architecture patterns, best practices, and common challenges.

## Key Principles

1. **Independent Deployment** - Each MFE deploys independently
2. **Technology Agnostic** - Different MFEs can use different frameworks
3. **Team Ownership** - Each MFE owned by a specific team
4. **Loose Coupling** - Minimal inter-MFE dependencies
5. **Shared Infrastructure** - Common tooling, deployment, monitoring

## Architecture Patterns

### 1. Route-Based (Preferred)

**Each MFE owns specific routes:**
```
/dashboard/*     → MFE-Dashboard
/analytics/*     → MFE-Analytics
/settings/*      → MFE-Settings
```

**Pros:**
- Clear boundaries
- Simple navigation
- Easy to reason about

**Cons:**
- Can't compose on same page easily
- More full-page transitions

**Implementation:**
```typescript
// app-shell/src/router.tsx
import { lazy, Suspense } from 'react';
import { BrowserRouter, Routes, Route } from 'react-router-dom';

const Dashboard = lazy(() => import('@mfe/dashboard'));
const Analytics = lazy(() => import('@mfe/analytics'));

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/dashboard/*" element={
          <Suspense fallback={<Loading />}>
            <Dashboard />
          </Suspense>
        } />
        <Route path="/analytics/*" element={
          <Suspense fallback={<Loading />}>
            <Analytics />
          </Suspense>
        } />
      </Routes>
    </BrowserRouter>
  );
}
```

---

### 2. Component-Based

**Multiple MFEs on same page:**
```html
<div class="page">
  <header-mfe></header-mfe>
  <main>
    <sidebar-mfe></sidebar-mfe>
    <content-mfe></content-mfe>
  </main>
</div>
```

**Pros:**
- Fine-grained composition
- No full-page refreshes

**Cons:**
- Complex coordination
- Shared state challenges
- Performance overhead

---

### 3. Build-Time Integration (Monorepo)

**All MFEs in one repository:**
```
monorepo/
├── packages/
│   ├── mfe-dashboard/
│   ├── mfe-analytics/
│   └── shared/
└── pnpm-workspace.yaml
```

**Pros:**
- Shared tooling
- Easy refactoring across MFEs
- Single CI/CD

**Cons:**
- Not truly independent
- Larger repo size
- Coordinated releases (unless independent versioning)

---

### 4. Runtime Integration (Module Federation)

**Load MFEs dynamically at runtime:**
```javascript
// webpack.config.js (host)
new ModuleFederationPlugin({
  name: 'host',
  remotes: {
    dashboard: 'dashboard@https://cdn.example.com/dashboard/remoteEntry.js',
    analytics: 'analytics@https://cdn.example.com/analytics/remoteEntry.js',
  },
});

// Usage
import Dashboard from 'dashboard/App';
```

**Pros:**
- True independence
- Version MFEs separately
- Load on demand

**Cons:**
- Complex setup
- Version conflicts
- Runtime errors if remote unavailable

## Communication Patterns

### 1. URL State (Preferred)

**Share state via URL:**
```typescript
// MFE A: Set state
const navigate = useNavigate();
navigate('/analytics?userId=123&dateRange=7d');

// MFE B: Read state
const searchParams = new URLSearchParams(location.search);
const userId = searchParams.get('userId'); // "123"
```

**Pros:**
- ✅ Shareable (users can copy URL)
- ✅ Bookmarkable
- ✅ Browser history works
- ✅ Decoupled (no direct dependency)

**Cons:**
- Limited data size
- URL pollution with many params

---

### 2. Custom Events

**Cross-MFE communication:**
```typescript
// MFE A: Dispatch event
window.dispatchEvent(
  new CustomEvent('user-updated', {
    detail: { id: '123', name: 'Ahmed' },
  })
);

// MFE B: Listen for event
useEffect(() => {
  const handler = (event: CustomEvent) => {
    const user = event.detail;
    setUser(user);
  };
  
  window.addEventListener('user-updated', handler as EventListener);
  
  return () => {
    window.removeEventListener('user-updated', handler as EventListener);
  };
}, []);
```

**Pros:**
- Decoupled
- Easy to implement
- No shared dependencies

**Cons:**
- No type safety
- Hard to track event flow
- Can become "event soup"

---

### 3. Shared State Management

**Use sparingly:**
```typescript
// shared-state/src/store.ts
import create from 'zustand';

export const useSharedStore = create((set) => ({
  user: null,
  setUser: (user) => set({ user }),
}));

// Both MFEs import same store
import { useSharedStore } from '@shared/state';
```

**Pros:**
- Type-safe
- Reactive

**Cons:**
- ❌ Tight coupling
- ❌ Shared dependency version
- ❌ Hard to change

**When to use:**
- Truly global state (current user, theme)
- Infrequently changing data
- Not MFE-specific logic

---

### 4. Backend API

**MFEs communicate via backend:**
```
MFE A → API → Database
                ↓
MFE B → API → Database
```

**Pros:**
- Source of truth in backend
- Consistent across MFEs
- Easy to audit

**Cons:**
- Latency
- Network overhead

## Shared Dependencies

### UI Library

**Centralized component library:**
```
packages/
└── ui-library/
    ├── Button/
    ├── Input/
    ├── Modal/
    └── index.ts
```

**Versioning Strategy:**
```json
// MFE package.json
{
  "dependencies": {
    "@company/ui-library": "^2.0.0"
  }
}
```

**Best Practices:**
- Semantic versioning
- Deprecation warnings
- Migration guides
- Changelogs

---

### Shared Utilities

```typescript
// shared-utils/src/date.ts
export function formatDate(date: Date): string {
  return date.toLocaleDateString('en-US');
}

// shared-utils/src/validation.ts
export function isValidEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}
```

**Guidelines:**
- Pure functions only
- No side effects
- Well-tested
- Documented

---

### Shared Types

```typescript
// shared-types/src/user.ts
export interface User {
  id: string;
  name: string;
  email: string;
}

// shared-types/src/api.ts
export interface APIResponse<T> {
  data: T;
  status: number;
  message: string;
}
```

**Version Management:**
- Breaking changes → major version
- New fields → minor version
- Bug fixes → patch version

## Performance Considerations

### 1. Code Splitting

```typescript
// Lazy load MFEs
const Analytics = lazy(() => import('@mfe/analytics'));

<Suspense fallback={<Loading />}>
  <Analytics />
</Suspense>
```

---

### 2. Shared Chunks

**Deduplicate common dependencies:**
```javascript
// webpack.config.js
optimization: {
  splitChunks: {
    chunks: 'all',
    cacheGroups: {
      vendor: {
        test: /node_modules/,
        name: 'vendor',
      },
      shared: {
        test: /shared/,
        name: 'shared',
      },
    },
  },
}
```

---

### 3. Preloading

```typescript
// Preload MFE when user hovers
<Link
  to="/analytics"
  onMouseEnter={() => import('@mfe/analytics')}
>
  Analytics
</Link>
```

---

### 4. Resource Hints

```html
<!-- Preconnect to API -->
<link rel="preconnect" href="https://api.example.com" />

<!-- Prefetch MFE -->
<link rel="prefetch" href="/analytics.js" />
```

## Deployment Strategies

### 1. Independent Deployment

**Each MFE deploys separately:**
```
MFE-Dashboard: v1.2.0 → v1.2.1 (deployed)
MFE-Analytics: v2.0.3 (no change)
```

**Deployment:**
```bash
# Build MFE
cd packages/mfe-dashboard
pnpm build

# Deploy to CDN
aws s3 sync dist/ s3://cdn.example.com/mfe-dashboard/v1.2.1/

# Update version pointer
echo "v1.2.1" > s3://cdn.example.com/mfe-dashboard/latest
```

---

### 2. Coordinated Deployment

**Deploy all MFEs together:**
```bash
# Build all
pnpm -r build

# Deploy all
./scripts/deploy-all.sh
```

**When to use:**
- Breaking changes in shared dependencies
- Major feature spanning multiple MFEs
- Synchronized releases

---

### 3. Canary Deployment

**Gradual rollout:**
```
10% users → MFE v2.0.0
90% users → MFE v1.9.0

Monitor metrics (error rate, latency)

If OK, increase to 50%, then 100%
```

## Testing Micro-Frontends

### 1. Unit Tests (per MFE)

```typescript
// mfe-dashboard/src/Dashboard.test.tsx
import { render } from '@testing-library/react';
import Dashboard from './Dashboard';

test('renders dashboard', () => {
  render(<Dashboard />);
  // Test MFE in isolation
});
```

---

### 2. Integration Tests (MFE + Backend)

```typescript
// mfe-dashboard/tests/integration/dashboard.test.ts
import { test } from '@playwright/test';

test('loads dashboard data', async ({ page }) => {
  await page.goto('/dashboard');
  await page.waitForSelector('[data-testid="dashboard-content"]');
  // Test MFE with real API
});
```

---

### 3. E2E Tests (All MFEs)

```typescript
// e2e/tests/user-flow.test.ts
test('user navigates from dashboard to analytics', async ({ page }) => {
  await page.goto('/dashboard');
  await page.click('a[href="/analytics"]');
  await page.waitForURL('/analytics');
  // Test across MFE boundaries
});
```

---

### 4. Contract Tests (API)

```typescript
// mfe-dashboard/tests/contract/api.test.ts
import { pactWith } from 'jest-pact';

pactWith({ consumer: 'MFE-Dashboard', provider: 'API' }, (provider) => {
  test('GET /api/dashboard/stats', async () => {
    await provider.addInteraction({
      state: 'user exists',
      uponReceiving: 'request for stats',
      withRequest: { method: 'GET', path: '/api/dashboard/stats' },
      willRespondWith: {
        status: 200,
        body: { views: 100, clicks: 50 },
      },
    });
    
    // Test against mock
  });
});
```

## Common Pitfalls

### 1. Too Many MFEs

❌ **Don't:** MFE for every component
```
mfe-button
mfe-input
mfe-modal
mfe-header
mfe-footer
...50+ MFEs
```

✅ **Do:** MFE per business domain
```
mfe-dashboard
mfe-analytics
mfe-settings
mfe-admin
...5-10 MFEs
```

---

### 2. Shared State Overuse

❌ **Don't:** Global store for everything
```typescript
// Tight coupling
const store = {
  dashboardFilters: {},
  analyticsData: {},
  settingsForm: {},
};
```

✅ **Do:** Minimal shared state
```typescript
// Only truly global
const store = {
  currentUser: {},
  theme: 'light',
};
```

---

### 3. Version Lock-in

❌ **Don't:** Force same React version everywhere
```json
// All MFEs must use React 18.2.0
{ "dependencies": { "react": "18.2.0" } }
```

✅ **Do:** Allow range
```json
// MFEs can use any React 18.x
{ "dependencies": { "react": "^18.0.0" } }
```

---

### 4. No Ownership

❌ **Don't:** Everyone touches all MFEs
```
Team A edits MFE-B
Team B edits MFE-A
→ No clear ownership
```

✅ **Do:** Clear ownership
```
Team A owns MFE-A
Team B owns MFE-B
Cross-team changes via PRs
```

## Monitoring

### Key Metrics

- **Load Time:** Time to interactive per MFE
- **Bundle Size:** Size of each MFE's JavaScript
- **Error Rate:** Errors per MFE
- **API Latency:** Backend call performance
- **Navigation Time:** Time to switch between MFEs

### Observability

```typescript
// Instrument MFE loading
performance.mark('mfe-start');
import('@mfe/analytics').then(() => {
  performance.mark('mfe-end');
  performance.measure('mfe-load', 'mfe-start', 'mfe-end');
  
  // Send to analytics
  sendMetric('mfe-load-time', performance.getEntriesByName('mfe-load')[0].duration);
});
```

## References

- [Micro Frontends](https://micro-frontends.org/)
- [Martin Fowler: Micro Frontends](https://martinfowler.com/articles/micro-frontends.html)
- [Module Federation](https://webpack.js.org/concepts/module-federation/)
- [Single-SPA](https://single-spa.js.org/)
