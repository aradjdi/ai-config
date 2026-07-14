# Caching Strategies

## Overview
Caching patterns and strategies for improving application performance, reducing database load, and scaling effectively.

## Caching Layers

```
┌─────────────┐
│   Browser   │ ← Browser cache, Service Worker
└─────────────┘
      ↓
┌─────────────┐
│     CDN     │ ← Edge caching
└─────────────┘
      ↓
┌─────────────┐
│   Reverse   │ ← Nginx, Varnish
│    Proxy    │
└─────────────┘
      ↓
┌─────────────┐
│ Application │ ← In-memory cache (Redis, Memcached)
│    Cache    │
└─────────────┘
      ↓
┌─────────────┐
│  Database   │ ← Query result cache
└─────────────┘
```

## Cache Patterns

### Cache-Aside (Lazy Loading)

```typescript
async function getUser(userId: string): Promise<User> {
  const cacheKey = `user:${userId}`;
  
  // 1. Try cache first
  const cached = await redis.get(cacheKey);
  if (cached) {
    return JSON.parse(cached);
  }
  
  // 2. Cache miss: Load from database
  const user = await db.users.findById(userId);
  if (!user) {
    throw new Error('User not found');
  }
  
  // 3. Store in cache
  await redis.setex(cacheKey, 3600, JSON.stringify(user)); // 1 hour
  
  return user;
}
```

**Pros:**
- Simple to implement
- Cache only what's requested
- Resilient to cache failures

**Cons:**
- Initial request is slow (cache miss)
- Cache stampede risk

### Read-Through Cache

```typescript
class UserCache {
  constructor(
    private redis: Redis,
    private db: Database
  ) {}
  
  async get(userId: string): Promise<User> {
    const cacheKey = `user:${userId}`;
    
    // Cache handles loading from DB automatically
    return this.getOrLoad(cacheKey, () => this.db.users.findById(userId));
  }
  
  private async getOrLoad<T>(
    key: string,
    loader: () => Promise<T>
  ): Promise<T> {
    const cached = await this.redis.get(key);
    if (cached) {
      return JSON.parse(cached);
    }
    
    const value = await loader();
    await this.redis.setex(key, 3600, JSON.stringify(value));
    
    return value;
  }
}
```

### Write-Through Cache

```typescript
async function updateUser(userId: string, data: Partial<User>) {
  // 1. Update database
  const user = await db.users.update(userId, data);
  
  // 2. Update cache
  const cacheKey = `user:${userId}`;
  await redis.setex(cacheKey, 3600, JSON.stringify(user));
  
  return user;
}
```

### Write-Behind (Write-Back) Cache

```typescript
// Queue writes, persist asynchronously
class WriteBehindCache {
  private writeQueue: Map<string, any> = new Map();
  private flushInterval = 5000; // 5 seconds
  
  constructor(private redis: Redis, private db: Database) {
    setInterval(() => this.flush(), this.flushInterval);
  }
  
  async set(key: string, value: any) {
    // 1. Write to cache immediately
    await this.redis.setex(key, 3600, JSON.stringify(value));
    
    // 2. Queue for DB write
    this.writeQueue.set(key, value);
  }
  
  private async flush() {
    if (this.writeQueue.size === 0) return;
    
    const writes = Array.from(this.writeQueue.entries());
    this.writeQueue.clear();
    
    // Batch write to DB
    await this.db.transaction(async (trx) => {
      for (const [key, value] of writes) {
        await trx.users.upsert(value);
      }
    });
  }
}
```

**Warning:** Risk of data loss if cache fails before flush.

## Cache Invalidation Strategies

### Time-Based (TTL)

```typescript
// Simple TTL
await redis.setex('user:123', 3600, JSON.stringify(user)); // 1 hour

// Different TTLs for different data
const TTLs = {
  user: 3600,           // 1 hour
  segment: 1800,        // 30 minutes
  report: 300,          // 5 minutes
  sessionData: 86400    // 24 hours
};

await redis.setex(`user:${userId}`, TTLs.user, JSON.stringify(user));
```

### Event-Based Invalidation

```typescript
// Invalidate on update
async function updateSegment(segmentId: string, data: any) {
  // Update database
  const segment = await db.segments.update(segmentId, data);
  
  // Invalidate cache
  await redis.del(`segment:${segmentId}`);
  await redis.del(`segments:list:${segment.userId}`);
  
  // Invalidate related caches
  await invalidateUserSegmentCache(segment.userId);
  
  return segment;
}

async function invalidateUserSegmentCache(userId: string) {
  const keys = await redis.keys(`user:${userId}:segments:*`);
  if (keys.length > 0) {
    await redis.del(...keys);
  }
}
```

### Cache Tags

```typescript
// Tag-based invalidation
class TaggedCache {
  async set(key: string, value: any, tags: string[], ttl: number) {
    // Store value
    await redis.setex(key, ttl, JSON.stringify(value));
    
    // Store tags
    for (const tag of tags) {
      await redis.sadd(`tag:${tag}`, key);
    }
  }
  
  async invalidateTag(tag: string) {
    // Get all keys with this tag
    const keys = await redis.smembers(`tag:${tag}`);
    
    if (keys.length > 0) {
      // Delete all tagged keys
      await redis.del(...keys);
      
      // Delete tag set
      await redis.del(`tag:${tag}`);
    }
  }
}

// Usage
await cache.set(
  'segment:123',
  segment,
  ['segments', 'user:456'],
  3600
);

// Invalidate all user's segments
await cache.invalidateTag('user:456');
```

## Advanced Patterns

### Cache Stampede Prevention

```typescript
// Problem: Multiple requests load same data simultaneously
// Solution: Lock while loading

async function getWithLock<T>(
  key: string,
  loader: () => Promise<T>,
  ttl: number
): Promise<T> {
  // Try cache first
  const cached = await redis.get(key);
  if (cached) {
    return JSON.parse(cached);
  }
  
  const lockKey = `lock:${key}`;
  const lockTimeout = 10; // 10 seconds
  
  // Try to acquire lock
  const acquired = await redis.set(lockKey, '1', 'EX', lockTimeout, 'NX');
  
  if (acquired) {
    try {
      // Load data
      const value = await loader();
      
      // Store in cache
      await redis.setex(key, ttl, JSON.stringify(value));
      
      return value;
    } finally {
      // Release lock
      await redis.del(lockKey);
    }
  } else {
    // Wait and retry
    await sleep(100);
    return getWithLock(key, loader, ttl);
  }
}

function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}
```

### Probabilistic Early Expiration

```typescript
// Refresh cache before TTL expires to prevent stampede
function computeExpiry(ttl: number, beta: number = 1): number {
  const delta = Math.random() * beta * ttl;
  return Math.floor(ttl - delta);
}

async function getWithEarlyExpiration<T>(
  key: string,
  loader: () => Promise<T>,
  ttl: number
): Promise<T> {
  const cached = await redis.get(key);
  
  if (cached) {
    const data = JSON.parse(cached);
    const now = Date.now();
    
    // Probabilistically refresh
    if (now - data.cachedAt > computeExpiry(ttl * 1000)) {
      // Refresh in background
      loader().then(value => {
        redis.setex(key, ttl, JSON.stringify({
          value,
          cachedAt: Date.now()
        }));
      });
    }
    
    return data.value;
  }
  
  // Cache miss: load and cache
  const value = await loader();
  await redis.setex(key, ttl, JSON.stringify({
    value,
    cachedAt: Date.now()
  }));
  
  return value;
}
```

### Multi-Level Cache

```typescript
class MultiLevelCache {
  private l1 = new Map<string, any>(); // In-memory
  private l2: Redis; // Redis
  
  async get<T>(key: string, loader: () => Promise<T>): Promise<T> {
    // L1: Memory cache
    if (this.l1.has(key)) {
      return this.l1.get(key);
    }
    
    // L2: Redis cache
    const cached = await this.l2.get(key);
    if (cached) {
      const value = JSON.parse(cached);
      this.l1.set(key, value); // Populate L1
      return value;
    }
    
    // Load from source
    const value = await loader();
    
    // Store in both levels
    this.l1.set(key, value);
    await this.l2.setex(key, 3600, JSON.stringify(value));
    
    return value;
  }
  
  async invalidate(key: string) {
    this.l1.delete(key);
    await this.l2.del(key);
  }
}
```

## HTTP Caching

### Cache-Control Headers

```typescript
app.get('/api/segments/:id', async (req, res) => {
  const segment = await getSegment(req.params.id);
  
  res.set({
    'Cache-Control': 'private, max-age=300', // 5 minutes
    'ETag': generateETag(segment),
    'Last-Modified': segment.updatedAt.toUTCString()
  });
  
  res.json(segment);
});

// Static assets: aggressive caching
app.use('/static', express.static('public', {
  maxAge: '1y',
  immutable: true
}));
```

### ETags

```typescript
function generateETag(data: any): string {
  const hash = crypto.createHash('md5');
  hash.update(JSON.stringify(data));
  return hash.digest('hex');
}

app.get('/api/segments/:id', async (req, res) => {
  const segment = await getSegment(req.params.id);
  const etag = generateETag(segment);
  
  // Check if client has current version
  if (req.headers['if-none-match'] === etag) {
    return res.status(304).send(); // Not Modified
  }
  
  res.set('ETag', etag);
  res.json(segment);
});
```

## Database Query Caching

### Query Result Cache

```typescript
async function getCachedQuery<T>(
  cacheKey: string,
  query: () => Promise<T>,
  ttl: number = 300
): Promise<T> {
  const cached = await redis.get(cacheKey);
  
  if (cached) {
    return JSON.parse(cached);
  }
  
  const result = await query();
  await redis.setex(cacheKey, ttl, JSON.stringify(result));
  
  return result;
}

// Usage
const activeSegments = await getCachedQuery(
  `segments:active:${userId}`,
  () => db.segments.findMany({
    where: { userId, isActive: true }
  }),
  600 // 10 minutes
);
```

### Materialized Views

```sql
-- PostgreSQL: Create materialized view
CREATE MATERIALIZED VIEW segment_stats AS
SELECT
  segment_id,
  COUNT(DISTINCT user_id) as user_count,
  AVG(session_count) as avg_sessions,
  MAX(last_visit) as last_activity
FROM user_segments
GROUP BY segment_id;

-- Refresh periodically
REFRESH MATERIALIZED VIEW segment_stats;
```

```typescript
// Refresh on schedule
async function refreshMaterializedViews() {
  await db.query('REFRESH MATERIALIZED VIEW segment_stats');
}

// Run every hour
setInterval(refreshMaterializedViews, 3600000);
```

## Redis Patterns

### Sets for Relationships

```typescript
// Store user's segments as set
await redis.sadd(`user:${userId}:segments`, segmentId);

// Check membership
const isMember = await redis.sismember(`user:${userId}:segments`, segmentId);

// Get all user's segments
const segments = await redis.smembers(`user:${userId}:segments`);

// Remove from set
await redis.srem(`user:${userId}:segments`, segmentId);
```

### Sorted Sets for Rankings

```typescript
// Leaderboard
await redis.zadd('leaderboard', score, userId);

// Get top 10
const top = await redis.zrevrange('leaderboard', 0, 9, 'WITHSCORES');

// Get user rank
const rank = await redis.zrevrank('leaderboard', userId);
```

### Pub/Sub for Cache Invalidation

```typescript
// Publisher (after update)
await redis.publish('cache:invalidate', JSON.stringify({
  pattern: 'segments:*',
  keys: ['segment:123', 'segments:list:user456']
}));

// Subscriber (cache layer)
const subscriber = redis.duplicate();
await subscriber.subscribe('cache:invalidate');

subscriber.on('message', async (channel, message) => {
  const { pattern, keys } = JSON.parse(message);
  
  // Invalidate matching keys
  if (pattern) {
    const matchingKeys = await redis.keys(pattern);
    if (matchingKeys.length > 0) {
      await redis.del(...matchingKeys);
    }
  }
  
  if (keys && keys.length > 0) {
    await redis.del(...keys);
  }
});
```

## Cache Monitoring

```typescript
// Track cache metrics
class CacheMetrics {
  private hits = 0;
  private misses = 0;
  
  recordHit() {
    this.hits++;
  }
  
  recordMiss() {
    this.misses++;
  }
  
  getHitRate(): number {
    const total = this.hits + this.misses;
    return total === 0 ? 0 : this.hits / total;
  }
  
  reset() {
    this.hits = 0;
    this.misses = 0;
  }
}

// Instrumented cache
async function getCached<T>(
  key: string,
  loader: () => Promise<T>
): Promise<T> {
  const cached = await redis.get(key);
  
  if (cached) {
    metrics.recordHit();
    return JSON.parse(cached);
  }
  
  metrics.recordMiss();
  const value = await loader();
  await redis.setex(key, 3600, JSON.stringify(value));
  
  return value;
}

// Report metrics periodically
setInterval(() => {
  console.log(`Cache hit rate: ${(metrics.getHitRate() * 100).toFixed(2)}%`);
  metrics.reset();
}, 60000);
```

## Common Pitfalls

### 1. Cache Never Expires
```typescript
// ❌ Bad: No TTL
await redis.set('user:123', JSON.stringify(user));

// ✅ Good: Always set TTL
await redis.setex('user:123', 3600, JSON.stringify(user));
```

### 2. Caching Errors
```typescript
// ❌ Bad: Cache errors
try {
  const user = await db.users.findById(userId);
  await redis.setex(`user:${userId}`, 3600, JSON.stringify(user));
} catch (error) {
  // Error gets cached!
  await redis.setex(`user:${userId}`, 3600, JSON.stringify({ error }));
}

// ✅ Good: Don't cache errors
try {
  const user = await db.users.findById(userId);
  await redis.setex(`user:${userId}`, 3600, JSON.stringify(user));
} catch (error) {
  // Don't cache, let error propagate
  throw error;
}
```

### 3. Large Objects
```typescript
// ❌ Bad: Cache huge objects
const allUsers = await db.users.findAll(); // 100k users
await redis.set('users', JSON.stringify(allUsers));

// ✅ Good: Cache smaller, focused data
const activeUsers = await db.users.findMany({ active: true, limit: 100 });
await redis.setex('users:active:page1', 300, JSON.stringify(activeUsers));
```

### 4. Cache Inconsistency
```typescript
// ❌ Bad: Update DB without invalidating cache
await db.segments.update(segmentId, data);
// Cache still has old data!

// ✅ Good: Invalidate on update
await db.segments.update(segmentId, data);
await redis.del(`segment:${segmentId}`);
```

## Testing

```typescript
describe('Caching', () => {
  let redis: Redis;
  
  beforeEach(async () => {
    redis = new Redis();
    await redis.flushall(); // Clear cache
  });
  
  it('should cache on first request', async () => {
    const loader = jest.fn().mockResolvedValue({ id: '123' });
    
    const result1 = await getCached('test', loader);
    const result2 = await getCached('test', loader);
    
    expect(loader).toHaveBeenCalledTimes(1); // Only once
    expect(result1).toEqual(result2);
  });
  
  it('should invalidate cache', async () => {
    await redis.set('test', JSON.stringify({ value: 'old' }));
    
    await invalidateCache('test');
    
    const exists = await redis.exists('test');
    expect(exists).toBe(0);
  });
  
  it('should respect TTL', async () => {
    await redis.setex('test', 1, JSON.stringify({ value: 'test' }));
    
    await sleep(1100); // Wait for expiry
    
    const exists = await redis.exists('test');
    expect(exists).toBe(0);
  });
});
```

## References
- [Caching Best Practices](https://aws.amazon.com/caching/best-practices/)
- [Redis Documentation](https://redis.io/documentation)
- [HTTP Caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching)
