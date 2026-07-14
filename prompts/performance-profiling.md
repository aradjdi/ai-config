# Performance Profiling Prompt

## Purpose
Guide systematic performance analysis and optimization with focus on measurement, profiling, and data-driven improvements.

## When to Use
- Application feels slow
- High CPU/memory usage
- Slow API responses
- Poor frontend performance
- Database query optimization
- Bundle size issues

## Prompt Template

```markdown
I need to investigate/optimize performance for:

## Component
[What's slow - API endpoint, page load, query, etc.]

## Symptoms
- Current performance: [response time, load time, etc.]
- Expected performance: [target metrics]
- When it happens: [always, under load, specific conditions]

## Context
- User count: [concurrent users]
- Data volume: [records, file sizes]
- Infrastructure: [server specs, database, CDN]

## Measurements
[Any profiling data, metrics, logs]

## Analysis Required
- [ ] Identify bottleneck
- [ ] Profile CPU/memory
- [ ] Analyze database queries
- [ ] Review network requests
- [ ] Check bundle size
- [ ] Measure Core Web Vitals

## Constraints
[Technical limitations, SLA requirements]
```

## Performance Metrics

### Backend Metrics
- **Response Time** - P50, P95, P99
- **Throughput** - Requests per second
- **Error Rate** - 4xx/5xx responses
- **CPU Usage** - Average and peak
- **Memory Usage** - Heap size, garbage collection
- **Database Queries** - Query time, N+1 queries

### Frontend Metrics (Core Web Vitals)
- **LCP** (Largest Contentful Paint) - < 2.5s
- **FID** (First Input Delay) - < 100ms
- **CLS** (Cumulative Layout Shift) - < 0.1
- **TTFB** (Time to First Byte) - < 600ms
- **FCP** (First Contentful Paint) - < 1.8s

## Profiling Workflow

### 1. Measure First
```markdown
Before optimizing, establish baseline:
- Current performance metrics
- Where time is spent (profiling)
- Resource usage patterns

Never optimize without data!
```

### 2. Identify Bottleneck
```markdown
Find the slowest part:
- Use profiler (Chrome DevTools, Node.js profiler)
- Check database query logs
- Review network waterfall
- Monitor resource usage
```

### 3. Optimize
```markdown
Focus on the bottleneck (biggest impact):
- Database: Indexes, query optimization
- Backend: Caching, async processing
- Frontend: Code splitting, lazy loading
- Network: CDN, compression
```

### 4. Measure Again
```markdown
Verify improvement:
- Compare before/after metrics
- Test under realistic load
- Check for regressions
```

## Backend Optimization

### Database Query Optimization

#### N+1 Query Problem
```typescript
// ❌ Bad: N+1 queries (1 + 100 queries)
const segments = await Segment.findAll();
for (const segment of segments) {
  segment.users = await User.findAll({
    where: { segmentId: segment.id }
  });
}

// ✅ Good: Single query with join
const segments = await Segment.findAll({
  include: [{ model: User }]
});
```

#### Missing Indexes
```sql
-- ❌ Slow: Full table scan
SELECT * FROM users WHERE email = 'user@example.com';

-- ✅ Fast: Index scan
CREATE INDEX idx_users_email ON users(email);
```

#### Query Profiling
```sql
-- PostgreSQL
EXPLAIN ANALYZE
SELECT * FROM users WHERE created_at > '2026-01-01';

-- MySQL
EXPLAIN
SELECT * FROM users WHERE created_at > '2026-01-01';
```

### Caching

#### Redis Caching
```typescript
// Cache expensive computation
async function getUserSegments(userId: string) {
  const cacheKey = `user:${userId}:segments`;
  
  // Check cache first
  const cached = await redis.get(cacheKey);
  if (cached) return JSON.parse(cached);
  
  // Compute and cache
  const segments = await computeUserSegments(userId);
  await redis.setex(cacheKey, 3600, JSON.stringify(segments)); // 1 hour
  return segments;
}
```

#### Cache Invalidation
```typescript
// Invalidate on update
async function updateSegment(segmentId: string, data: any) {
  await Segment.update(segmentId, data);
  
  // Invalidate affected users
  const userIds = await getUsersInSegment(segmentId);
  await Promise.all(
    userIds.map(id => redis.del(`user:${id}:segments`))
  );
}
```

### Async Processing

#### Background Jobs
```typescript
// ❌ Bad: Slow synchronous export
app.post('/api/segments/:id/export', async (req, res) => {
  const data = await generateHugeCSV(req.params.id); // 30 seconds
  res.send(data);
});

// ✅ Good: Async job
app.post('/api/segments/:id/export', async (req, res) => {
  const job = await queue.add('export', {
    segmentId: req.params.id,
    userId: req.user.id
  });
  
  res.status(202).json({
    jobId: job.id,
    statusUrl: `/api/jobs/${job.id}`
  });
});
```

### Connection Pooling
```typescript
// ❌ Bad: New connection per request
const db = new Client({ connectionString });
await db.connect();

// ✅ Good: Connection pool
const pool = new Pool({
  connectionString,
  max: 20, // Max connections
  idleTimeoutMillis: 30000
});
```

## Frontend Optimization

### Code Splitting

#### Route-based Splitting
```typescript
// ❌ Bad: Bundle entire app
import SegmentEditor from './SegmentEditor';
import Dashboard from './Dashboard';
import Reports from './Reports';

// ✅ Good: Split by route
const SegmentEditor = lazy(() => import('./SegmentEditor'));
const Dashboard = lazy(() => import('./Dashboard'));
const Reports = lazy(() => import('./Reports'));

<Suspense fallback={<Loading />}>
  <Route path="/segments" element={<SegmentEditor />} />
</Suspense>
```

#### Component-based Splitting
```typescript
// Heavy component loaded only when needed
const HeavyChart = lazy(() => import('./HeavyChart'));

function Dashboard() {
  const [showChart, setShowChart] = useState(false);
  
  return (
    <div>
      <button onClick={() => setShowChart(true)}>Show Chart</button>
      {showChart && (
        <Suspense fallback={<Spinner />}>
          <HeavyChart />
        </Suspense>
      )}
    </div>
  );
}
```

### Bundle Size Analysis
```bash
# Analyze bundle
npm run build -- --stats
webpack-bundle-analyzer dist/stats.json

# Check sizes
npm run build
ls -lh dist/*.js
```

### React Performance

#### Unnecessary Re-renders
```typescript
// ❌ Bad: Re-renders on every parent render
function UserList({ users }) {
  return users.map(user => <UserCard user={user} />);
}

// ✅ Good: Memoized
const UserCard = memo(({ user }) => {
  return <div>{user.name}</div>;
});
```

#### Expensive Computations
```typescript
// ❌ Bad: Recalculates on every render
function SegmentStats({ users }) {
  const stats = calculateComplexStats(users); // Expensive!
  return <div>{stats.average}</div>;
}

// ✅ Good: Memoized
function SegmentStats({ users }) {
  const stats = useMemo(
    () => calculateComplexStats(users),
    [users]
  );
  return <div>{stats.average}</div>;
}
```

#### Virtual Scrolling
```typescript
// ❌ Bad: Render 10,000 rows
function LargeList({ items }) {
  return items.map(item => <Row key={item.id} data={item} />);
}

// ✅ Good: Virtualized list
import { FixedSizeList } from 'react-window';

function LargeList({ items }) {
  return (
    <FixedSizeList
      height={600}
      itemCount={items.length}
      itemSize={50}
    >
      {({ index, style }) => (
        <Row style={style} data={items[index]} />
      )}
    </FixedSizeList>
  );
}
```

### Network Optimization

#### Request Batching
```typescript
// ❌ Bad: 100 separate requests
for (const id of segmentIds) {
  await fetch(`/api/segments/${id}`);
}

// ✅ Good: Single batched request
const segments = await fetch('/api/segments/batch', {
  method: 'POST',
  body: JSON.stringify({ ids: segmentIds })
});
```

#### Image Optimization
```typescript
// ❌ Bad: Large unoptimized image
<img src="/images/hero.png" />

// ✅ Good: Responsive images
<picture>
  <source srcset="/images/hero.webp" type="image/webp" />
  <source srcset="/images/hero.jpg" type="image/jpeg" />
  <img
    src="/images/hero.jpg"
    srcset="/images/hero-1x.jpg 1x, /images/hero-2x.jpg 2x"
    loading="lazy"
    alt="Hero"
  />
</picture>
```

#### Prefetching
```typescript
// Prefetch next page
<Link
  to="/segments"
  onMouseEnter={() => {
    import('./SegmentEditor'); // Prefetch on hover
  }}
>
  Edit Segments
</Link>
```

## Profiling Tools

### Backend Profiling

#### Node.js Profiler
```bash
# Generate CPU profile
node --prof app.js
node --prof-process isolate-0xnnnnnnnnnnnn-v8.log > profile.txt

# Memory profiling
node --inspect app.js
# Open chrome://inspect in Chrome
```

#### Database Profiling
```sql
-- PostgreSQL: Slow query log
ALTER SYSTEM SET log_min_duration_statement = 100; -- Log queries > 100ms

-- MySQL: Slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 0.1;
```

### Frontend Profiling

#### Chrome DevTools
- **Performance Tab** - Record runtime performance
- **Network Tab** - Analyze requests, waterfall
- **Coverage Tab** - Find unused code
- **Lighthouse** - Overall performance score

#### React DevTools Profiler
```typescript
import { Profiler } from 'react';

function onRenderCallback(
  id,
  phase,
  actualDuration,
  baseDuration,
  startTime,
  commitTime
) {
  console.log(`${id} (${phase}) took ${actualDuration}ms`);
}

<Profiler id="SegmentEditor" onRender={onRenderCallback}>
  <SegmentEditor />
</Profiler>
```

## Example Investigation

```markdown
## Problem: Slow Segment Filter Evaluation

### Symptoms
- Segment creation takes 15-30 seconds
- User count estimation times out
- High database CPU usage

### Measurements
- Database queries: 450ms (from logs)
- Filter evaluation: 28s (from profiling)
- Network transfer: 120ms

### Analysis
**Bottleneck identified**: Filter evaluation

Profiler shows:
- 95% time in `evaluateUserFilters()`
- N+1 query pattern (1 + 10,000 user queries)
- No indexes on `user_properties` table

### Root Cause
```typescript
// Current implementation
for (const user of users) { // 10,000 iterations
  const properties = await UserProperty.findAll({ userId: user.id });
  if (matchesFilters(properties, filters)) {
    matchingUsers.push(user);
  }
}
```

### Solution
1. Add database indexes
2. Push filter to database query
3. Use batch loading

```typescript
// Optimized: Single query with filter
const matchingUsers = await User.findAll({
  include: [{
    model: UserProperty,
    where: {
      name: 'session_count',
      value: { [Op.gte]: 10 }
    }
  }]
});
```

### Results
- Before: 28 seconds
- After: 450ms
- **Improvement: 62x faster**
```

## Performance Budget

Set performance budgets and monitor:

```json
{
  "budgets": {
    "backend": {
      "p95_response_time": "< 500ms",
      "p99_response_time": "< 1000ms",
      "error_rate": "< 0.1%"
    },
    "frontend": {
      "bundle_size": "< 300KB gzipped",
      "lcp": "< 2.5s",
      "fid": "< 100ms",
      "cls": "< 0.1"
    },
    "database": {
      "query_time_p95": "< 100ms",
      "connection_pool_usage": "< 80%"
    }
  }
}
```

## Monitoring

### Backend Monitoring
```typescript
// Log slow requests
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    if (duration > 1000) {
      logger.warn(`Slow request: ${req.method} ${req.path} took ${duration}ms`);
    }
  });
  next();
});
```

### Frontend Monitoring
```typescript
// Track Core Web Vitals
import { onLCP, onFID, onCLS } from 'web-vitals';

onLCP(metric => analytics.track('LCP', metric.value));
onFID(metric => analytics.track('FID', metric.value));
onCLS(metric => analytics.track('CLS', metric.value));
```

## References
- [Web.dev Performance](https://web.dev/performance/)
- [Chrome DevTools Performance](https://developer.chrome.com/docs/devtools/performance/)
- [Node.js Performance](https://nodejs.org/en/docs/guides/simple-profiling/)
- [React Performance](https://react.dev/learn/render-and-commit#optimizing-performance)
