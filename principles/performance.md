# Performance Principles

Optimization, profiling, and scale.

## Core Philosophy

### Premature Optimization is Evil

**"Premature optimization is the root of all evil" - Donald Knuth**

**Do:**
1. ✅ Write simple, readable code first
2. ✅ Measure performance
3. ✅ Identify bottlenecks
4. ✅ Optimize the bottleneck
5. ✅ Measure again

**Don't:**
- ❌ Optimize before measuring
- ❌ Sacrifice readability for minor gains
- ❌ Optimize things that don't matter

---

## Performance Budget

**Define targets before building.**

### Frontend Budgets

| Metric | Target | Measurement |
|--------|--------|-------------|
| **First Contentful Paint** | < 1.5s | Lighthouse |
| **Time to Interactive** | < 3s | Lighthouse |
| **Largest Contentful Paint** | < 2.5s | Lighthouse |
| **Cumulative Layout Shift** | < 0.1 | Lighthouse |
| **Total Bundle Size** | < 200KB (gzipped) | Webpack Bundle Analyzer |
| **Main Thread Blocking** | < 300ms | Chrome DevTools |

### Backend Budgets

| Metric | Target | Measurement |
|--------|--------|-------------|
| **API Response Time (p50)** | < 100ms | APM tools |
| **API Response Time (p99)** | < 500ms | APM tools |
| **Database Query Time** | < 50ms | Query logs |
| **Memory Usage** | < 512MB | Monitoring |
| **CPU Usage** | < 50% | Monitoring |

---

## Measurement Tools

### Frontend

**Chrome DevTools:**
- Performance tab → Record page load
- Network tab → Analyze requests
- Lighthouse → Generate report

**Webpack Bundle Analyzer:**
```bash
npm install --save-dev webpack-bundle-analyzer
npx webpack-bundle-analyzer build/stats.json
```

**Core Web Vitals:**
```typescript
import { getCLS, getFID, getFCP, getLCP, getTTFB } from 'web-vitals';

getCLS(console.log);
getFID(console.log);
getFCP(console.log);
getLCP(console.log);
getTTFB(console.log);
```

---

### Backend

**Node.js Profiling:**
```bash
# CPU profiling
node --prof app.js
node --prof-process isolate-*.log > profile.txt

# Memory profiling
node --inspect app.js
# Open chrome://inspect
```

**Query Analysis:**
```sql
-- PostgreSQL
EXPLAIN ANALYZE SELECT * FROM users WHERE email = 'test@example.com';

-- See slow queries
SELECT query, calls, total_time, mean_time
FROM pg_stat_statements
ORDER BY total_time DESC
LIMIT 10;
```

---

## Frontend Optimization

### 1. Bundle Size Reduction

**Code splitting:**
```typescript
// Route-based splitting
const Dashboard = lazy(() => import('./Dashboard'));
const Settings = lazy(() => import('./Settings'));

<Suspense fallback={<Spinner />}>
  <Routes>
    <Route path="/dashboard" element={<Dashboard />} />
    <Route path="/settings" element={<Settings />} />
  </Routes>
</Suspense>
```

**Tree shaking:**
```typescript
// ✅ Named imports (tree-shakeable)
import { Button, Input } from '@/components';

// ❌ Default import (not tree-shakeable)
import * as Components from '@/components';
```

**Dynamic imports:**
```typescript
// Load heavy library only when needed
const handleExport = async () => {
  const XLSX = await import('xlsx');
  XLSX.writeFile(workbook, 'export.xlsx');
};
```

---

### 2. Image Optimization

**Modern formats:**
```html
<picture>
  <source srcset="image.avif" type="image/avif">
  <source srcset="image.webp" type="image/webp">
  <img src="image.jpg" alt="Description">
</picture>
```

**Responsive images:**
```html
<img
  srcset="image-400.jpg 400w, image-800.jpg 800w, image-1200.jpg 1200w"
  sizes="(max-width: 600px) 400px, (max-width: 1000px) 800px, 1200px"
  src="image-800.jpg"
  alt="Description"
>
```

**Lazy loading:**
```html
<img src="image.jpg" loading="lazy" alt="Description">
```

---

### 3. Rendering Optimization

**Avoid unnecessary re-renders:**
```typescript
// ✅ Memoize expensive components
const UserCard = memo(({ user }: { user: User }) => {
  return <div>{user.name}</div>;
}, (prev, next) => prev.user.id === next.user.id);

// ✅ Memoize callbacks
const handleClick = useCallback(() => {
  doSomething(id);
}, [id]);

// ✅ Memoize expensive calculations
const sortedUsers = useMemo(
  () => users.sort((a, b) => a.name.localeCompare(b.name)),
  [users]
);
```

**Virtualize long lists:**
```typescript
import { FixedSizeList } from 'react-window';

<FixedSizeList
  height={600}
  itemCount={users.length}
  itemSize={50}
  width="100%"
>
  {({ index, style }) => (
    <div style={style}>
      {users[index].name}
    </div>
  )}
</FixedSizeList>
```

---

### 4. Network Optimization

**HTTP/2 Server Push:**
```html
<link rel="preload" href="/critical.css" as="style">
<link rel="preload" href="/critical.js" as="script">
```

**Prefetch/Preconnect:**
```html
<link rel="preconnect" href="https://api.example.com">
<link rel="dns-prefetch" href="https://analytics.example.com">
<link rel="prefetch" href="/next-page.js">
```

**Resource hints:**
```typescript
// Prefetch next page data
const router = useRouter();
useEffect(() => {
  router.prefetch('/dashboard');
}, []);
```

---

### 5. Caching Strategies

**Service Worker:**
```javascript
// Cache static assets
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open('v1').then((cache) => {
      return cache.addAll([
        '/styles.css',
        '/script.js',
        '/logo.png',
      ]);
    })
  );
});

// Serve from cache, fall back to network
self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request).then((response) => {
      return response || fetch(event.request);
    })
  );
});
```

**HTTP caching:**
```typescript
// Cache API responses
res.set('Cache-Control', 'public, max-age=3600'); // 1 hour

// Don't cache dynamic data
res.set('Cache-Control', 'no-store');
```

---

## Backend Optimization

### 1. Database Optimization

**Indexes:**
```sql
-- Index foreign keys
CREATE INDEX idx_orders_user_id ON orders(user_id);

-- Composite index for multi-column queries
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

-- Partial index for filtered queries
CREATE INDEX idx_active_users ON users(id) WHERE status = 'active';

-- Verify index usage
EXPLAIN ANALYZE SELECT * FROM orders WHERE user_id = 123 AND status = 'active';
```

**N+1 Query Problem:**
```typescript
// ❌ N+1 queries
const orders = await getOrders(); // 1 query
for (const order of orders) {
  order.user = await getUser(order.userId); // N queries
}

// ✅ Single query with JOIN
const orders = await db.query(`
  SELECT orders.*, users.name as user_name, users.email as user_email
  FROM orders
  JOIN users ON orders.user_id = users.id
`);

// ✅ Batch loading with DataLoader
const loader = new DataLoader(async (userIds) => {
  const users = await db.query('SELECT * FROM users WHERE id = ANY($1)', [userIds]);
  return userIds.map(id => users.find(u => u.id === id));
});

const orders = await getOrders();
const ordersWithUsers = await Promise.all(
  orders.map(async order => ({
    ...order,
    user: await loader.load(order.userId),
  }))
);
```

**Connection pooling:**
```typescript
const pool = new Pool({
  max: 20, // Max connections
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Reuse connections
const result = await pool.query('SELECT ...');
```

---

### 2. Caching

**Multi-level cache:**
```
Request → Application Cache (Redis) → Database
```

**Cache-aside pattern:**
```typescript
async function getUser(id: string): Promise<User> {
  // L1: Memory cache (fast, small)
  const memCached = memoryCache.get(`user:${id}`);
  if (memCached) return memCached;
  
  // L2: Redis cache (medium speed, larger)
  const redisCached = await redis.get(`user:${id}`);
  if (redisCached) {
    const user = JSON.parse(redisCached);
    memoryCache.set(`user:${id}`, user, 60); // 1 minute
    return user;
  }
  
  // L3: Database (slow, source of truth)
  const user = await db.query('SELECT * FROM users WHERE id = $1', [id]);
  
  // Populate caches
  await redis.setex(`user:${id}`, 300, JSON.stringify(user)); // 5 minutes
  memoryCache.set(`user:${id}`, user, 60); // 1 minute
  
  return user;
}
```

**Cache invalidation:**
```typescript
async function updateUser(id: string, data: Partial<User>) {
  await db.query('UPDATE users SET ... WHERE id = $1', [id]);
  
  // Invalidate all cache layers
  memoryCache.del(`user:${id}`);
  await redis.del(`user:${id}`);
}
```

---

### 3. Async Processing

**Offload heavy work:**
```typescript
// ❌ Slow endpoint
app.post('/export', async (req, res) => {
  const data = await fetchData(); // Slow
  const file = await generateExport(data); // Slow
  res.download(file);
});

// ✅ Async job
app.post('/export', async (req, res) => {
  const jobId = await queue.publish('exports', { userId: req.user.id });
  res.json({ jobId, status: 'processing' });
});

// Worker processes job
queue.subscribe('exports', async (job) => {
  const data = await fetchData();
  const file = await generateExport(data);
  await notifyUser(job.userId, file);
});
```

---

### 4. Compression

**Enable gzip/brotli:**
```typescript
import compression from 'compression';

app.use(compression({
  filter: (req, res) => {
    if (req.headers['x-no-compression']) {
      return false;
    }
    return compression.filter(req, res);
  },
  level: 6, // Balance speed/compression
}));
```

---

### 5. Rate Limiting

**Protect against abuse:**
```typescript
import rateLimit from 'express-rate-limit';

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per window
  standardHeaders: true,
});

app.use('/api/', limiter);

// Different limits for different endpoints
const strictLimiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 5, // 5 requests per minute
});

app.use('/api/login', strictLimiter);
```

---

## Load Testing

**k6 script:**
```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '1m', target: 50 },   // Ramp up to 50 users
    { duration: '3m', target: 50 },   // Stay at 50 users
    { duration: '1m', target: 100 },  // Ramp up to 100 users
    { duration: '3m', target: 100 },  // Stay at 100 users
    { duration: '1m', target: 0 },    // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'], // 95% of requests < 500ms
    http_req_failed: ['rate<0.01'],   // Error rate < 1%
  },
};

export default function() {
  const res = http.get('https://api.example.com/users');
  
  check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 200ms': (r) => r.timings.duration < 200,
  });
  
  sleep(1);
}
```

**Run:**
```bash
k6 run load-test.js
```

---

## Monitoring

### Application Performance Monitoring (APM)

**Metrics to track:**
- Request rate (requests/second)
- Response time (p50, p95, p99)
- Error rate (%)
- CPU usage (%)
- Memory usage (MB)
- Database connection pool size

**Example (Prometheus + Grafana):**
```typescript
import prometheus from 'prom-client';

// Request duration histogram
const httpDuration = new prometheus.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.01, 0.05, 0.1, 0.5, 1, 5],
});

// Middleware to record metrics
app.use((req, res, next) => {
  const start = Date.now();
  
  res.on('finish', () => {
    const duration = (Date.now() - start) / 1000;
    httpDuration.observe({
      method: req.method,
      route: req.route?.path || req.path,
      status_code: res.statusCode,
    }, duration);
  });
  
  next();
});

// Expose metrics endpoint
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', prometheus.register.contentType);
  res.end(await prometheus.register.metrics());
});
```

---

## Optimization Checklist

### Frontend
- [ ] Bundle size < 200KB (gzipped)
- [ ] Code splitting enabled
- [ ] Images optimized (WebP/AVIF)
- [ ] Lazy loading for images
- [ ] Fonts preloaded
- [ ] Critical CSS inlined
- [ ] Service worker caching
- [ ] Lighthouse score > 90

### Backend
- [ ] Database queries indexed
- [ ] N+1 queries eliminated
- [ ] Caching strategy in place
- [ ] Connection pooling configured
- [ ] Compression enabled
- [ ] Rate limiting configured
- [ ] Async processing for heavy tasks
- [ ] Response time < 100ms (p50)

---

**See Also:**
- [principles/frontend.md](./frontend.md) - Frontend optimization
- [principles/backend.md](./backend.md) - Backend optimization

**Last Updated:** 2026-07-14
