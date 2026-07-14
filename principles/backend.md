# Backend Principles

API design, services, data, and scalability.

## Core Principles

### 1. API Design First

**Design the interface before implementation.**

**Process:**
1. Define use cases
2. Design endpoints (OpenAPI)
3. Review with consumers
4. Mock for testing
5. Implement
6. Version appropriately

---

### 2. RESTful Best Practices

**Resources, HTTP methods, status codes.**

**Resource naming:**
```
GET    /users          # List users
GET    /users/123      # Get user
POST   /users          # Create user
PUT    /users/123      # Update user (full)
PATCH  /users/123      # Update user (partial)
DELETE /users/123      # Delete user
```

**Nested resources:**
```
GET /users/123/orders          # User's orders
GET /users/123/orders/456      # Specific order
```

**HTTP Status Codes:**
- `200 OK` - Success
- `201 Created` - Resource created
- `204 No Content` - Success with no body
- `400 Bad Request` - Invalid input
- `401 Unauthorized` - Not authenticated
- `403 Forbidden` - Not authorized
- `404 Not Found` - Resource doesn't exist
- `409 Conflict` - Conflicting state
- `422 Unprocessable Entity` - Validation failed
- `429 Too Many Requests` - Rate limited
- `500 Internal Server Error` - Server error
- `503 Service Unavailable` - Temporarily down

---

### 3. Consistent API Response Format

```typescript
// Success response
{
  "data": {
    "id": "123",
    "name": "John"
  },
  "meta": {
    "timestamp": "2026-07-14T10:00:00Z"
  }
}

// Error response
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid email format",
    "details": [
      {
        "field": "email",
        "message": "Must be a valid email"
      }
    ]
  },
  "meta": {
    "timestamp": "2026-07-14T10:00:00Z",
    "requestId": "abc-123"
  }
}

// List response
{
  "data": [...],
  "pagination": {
    "page": 1,
    "pageSize": 20,
    "total": 100,
    "totalPages": 5
  }
}
```

---

### 4. Validation

**Validate early, validate thoroughly.**

```typescript
// ✅ Validation middleware
app.post('/users', validateSchema(userSchema), async (req, res) => {
  // req.body is validated
  const user = await createUser(req.body);
  res.status(201).json({ data: user });
});

// Schema example (Zod)
const userSchema = z.object({
  email: z.string().email(),
  age: z.number().int().min(18).max(120),
  name: z.string().min(1).max(100),
});
```

**Layers of validation:**
1. Type validation (schema)
2. Business rules (age ≥ 18)
3. Existence checks (user exists)
4. Permission checks (can edit)

---

### 5. Authentication & Authorization

**Separate authentication from authorization.**

**Authentication** (Who are you?):
```typescript
// JWT token validation
const decoded = verifyToken(token);
req.user = await getUserById(decoded.userId);
```

**Authorization** (What can you do?):
```typescript
// Permission check
if (!req.user.hasPermission('users:edit')) {
  return res.status(403).json({ error: 'Forbidden' });
}
```

**Best practices:**
- Use JWT for stateless auth
- Short-lived access tokens (15 min)
- Long-lived refresh tokens (7 days)
- Rotate refresh tokens
- Store tokens securely (httpOnly cookies)

---

### 6. Error Handling

**Centralized error handling.**

```typescript
// Custom error classes
class ValidationError extends Error {
  constructor(public details: any) {
    super('Validation failed');
    this.name = 'ValidationError';
  }
}

class NotFoundError extends Error {
  constructor(resource: string) {
    super(`${resource} not found`);
    this.name = 'NotFoundError';
  }
}

// Error handler middleware
app.use((err, req, res, next) => {
  if (err instanceof ValidationError) {
    return res.status(422).json({
      error: {
        code: 'VALIDATION_ERROR',
        message: err.message,
        details: err.details,
      }
    });
  }
  
  if (err instanceof NotFoundError) {
    return res.status(404).json({
      error: { code: 'NOT_FOUND', message: err.message }
    });
  }
  
  // Log unexpected errors
  logger.error(err);
  
  res.status(500).json({
    error: { code: 'INTERNAL_ERROR', message: 'Something went wrong' }
  });
});
```

---

### 7. Rate Limiting

**Protect against abuse.**

```typescript
import rateLimit from 'express-rate-limit';

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per window
  message: 'Too many requests',
  standardHeaders: true, // Return rate limit info in headers
  legacyHeaders: false,
});

app.use('/api/', limiter);
```

**Different limits for different endpoints:**
- Public endpoints: 100/15min
- Authenticated: 1000/15min
- Write operations: 20/min
- Login attempts: 5/15min

---

### 8. Database Best Practices

**Use connection pooling:**
```typescript
const pool = new Pool({
  max: 20, // Max connections
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});
```

**Use prepared statements:**
```typescript
// ✅ Safe from SQL injection
const result = await pool.query(
  'SELECT * FROM users WHERE email = $1',
  [email]
);

// ❌ SQL injection vulnerability
const result = await pool.query(
  `SELECT * FROM users WHERE email = '${email}'`
);
```

**Use transactions:**
```typescript
const client = await pool.connect();
try {
  await client.query('BEGIN');
  await client.query('INSERT INTO orders...');
  await client.query('UPDATE inventory...');
  await client.query('COMMIT');
} catch (e) {
  await client.query('ROLLBACK');
  throw e;
} finally {
  client.release();
}
```

**Index appropriately:**
```sql
-- Index foreign keys
CREATE INDEX idx_orders_user_id ON orders(user_id);

-- Composite index for common queries
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

-- Partial index for filtered queries
CREATE INDEX idx_active_users ON users(id) WHERE status = 'active';
```

---

### 9. Caching Strategy

**Cache what's expensive, invalidate carefully.**

**Levels:**
1. **CDN** - Static assets
2. **HTTP Cache** - API responses (Cache-Control headers)
3. **Application Cache** - Redis
4. **Database Query Cache** - Built-in

**Patterns:**
```typescript
// Cache-aside pattern
async function getUser(id: string) {
  // Try cache first
  const cached = await redis.get(`user:${id}`);
  if (cached) return JSON.parse(cached);
  
  // Fetch from DB
  const user = await db.query('SELECT * FROM users WHERE id = $1', [id]);
  
  // Store in cache (5 minutes)
  await redis.setex(`user:${id}`, 300, JSON.stringify(user));
  
  return user;
}

// Invalidate on update
async function updateUser(id: string, data: any) {
  await db.query('UPDATE users SET ... WHERE id = $1', [id]);
  await redis.del(`user:${id}`); // Invalidate cache
}
```

**Cache headers:**
```typescript
// Public, cacheable for 1 hour
res.set('Cache-Control', 'public, max-age=3600');

// Private, cacheable for 5 minutes
res.set('Cache-Control', 'private, max-age=300');

// Don't cache
res.set('Cache-Control', 'no-store');
```

---

### 10. Logging & Monitoring

**Structured logging:**
```typescript
logger.info('User created', {
  userId: user.id,
  email: user.email,
  timestamp: new Date().toISOString(),
  requestId: req.id,
});

logger.error('Payment failed', {
  userId: user.id,
  amount: order.total,
  error: err.message,
  stack: err.stack,
  requestId: req.id,
});
```

**Log levels:**
- `ERROR` - Something failed
- `WARN` - Something unexpected but handled
- `INFO` - Important events (user actions)
- `DEBUG` - Detailed info for debugging

**What to log:**
- ✅ User actions
- ✅ API calls
- ✅ Errors and exceptions
- ✅ Performance metrics
- ❌ Passwords
- ❌ Credit cards
- ❌ Personal data (be careful)

---

## Performance & Scalability

### Database Query Optimization

```typescript
// ❌ N+1 query problem
const orders = await getOrders();
for (const order of orders) {
  order.user = await getUser(order.userId); // N queries
}

// ✅ Join or eager loading
const orders = await db.query(`
  SELECT orders.*, users.name as user_name
  FROM orders
  JOIN users ON orders.user_id = users.id
`);
```

**Use EXPLAIN:**
```sql
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 123;
```

---

### Pagination

```typescript
// Offset-based (simple, but slow for large offsets)
app.get('/users', async (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const pageSize = parseInt(req.query.pageSize) || 20;
  const offset = (page - 1) * pageSize;
  
  const [users, total] = await Promise.all([
    db.query('SELECT * FROM users LIMIT $1 OFFSET $2', [pageSize, offset]),
    db.query('SELECT COUNT(*) FROM users'),
  ]);
  
  res.json({
    data: users,
    pagination: {
      page,
      pageSize,
      total: total.count,
      totalPages: Math.ceil(total.count / pageSize),
    }
  });
});

// Cursor-based (efficient for large datasets)
app.get('/users', async (req, res) => {
  const cursor = req.query.cursor;
  const pageSize = 20;
  
  const users = await db.query(
    'SELECT * FROM users WHERE id > $1 ORDER BY id LIMIT $2',
    [cursor || 0, pageSize]
  );
  
  res.json({
    data: users,
    pagination: {
      nextCursor: users[users.length - 1]?.id,
      hasMore: users.length === pageSize,
    }
  });
});
```

---

### Async Processing

**Use message queues for:**
- Email sending
- Report generation
- Image processing
- Batch operations
- Long-running tasks

```typescript
// Producer
await queue.publish('emails', {
  type: 'welcome',
  userId: user.id,
  email: user.email,
});

// Consumer
queue.subscribe('emails', async (message) => {
  await sendEmail(message.email, message.type);
});
```

---

### Graceful Shutdown

```typescript
let server: Server;

async function gracefulShutdown() {
  logger.info('Shutting down gracefully...');
  
  // Stop accepting new connections
  server.close(() => {
    logger.info('HTTP server closed');
  });
  
  // Close database connections
  await db.end();
  
  // Close Redis
  await redis.quit();
  
  logger.info('Shutdown complete');
  process.exit(0);
}

process.on('SIGTERM', gracefulShutdown);
process.on('SIGINT', gracefulShutdown);
```

---

## Security Best Practices

### Input Validation

```typescript
// ✅ Whitelist approach
const allowedFields = ['name', 'email', 'age'];
const sanitized = pick(req.body, allowedFields);

// ✅ Sanitize inputs
import sanitize from 'sanitize-html';
const clean = sanitize(userInput, {
  allowedTags: ['b', 'i', 'em', 'strong'],
});
```

---

### SQL Injection Prevention

```typescript
// ✅ Parameterized queries
await db.query('SELECT * FROM users WHERE email = $1', [email]);

// ✅ ORM (Prisma, TypeORM)
await prisma.user.findMany({ where: { email } });

// ❌ String concatenation
await db.query(`SELECT * FROM users WHERE email = '${email}'`);
```

---

### Authentication Security

```typescript
// ✅ Hash passwords
import bcrypt from 'bcrypt';
const hashed = await bcrypt.hash(password, 10);

// ✅ Compare safely
const valid = await bcrypt.compare(password, user.hashedPassword);

// ❌ Plain text passwords
// ❌ Weak hashing (MD5, SHA1)
```

---

### Environment Variables

```typescript
// ✅ Never commit secrets
// .env
DATABASE_URL=postgresql://...
JWT_SECRET=...

// ✅ Validate at startup
const config = z.object({
  DATABASE_URL: z.string().url(),
  JWT_SECRET: z.string().min(32),
  PORT: z.string().transform(Number),
}).parse(process.env);
```

---

## Testing

### Unit Tests

```typescript
describe('UserService', () => {
  it('creates user with valid data', async () => {
    const user = await userService.create({
      email: 'test@example.com',
      name: 'Test User',
    });
    
    expect(user.id).toBeDefined();
    expect(user.email).toBe('test@example.com');
  });
  
  it('throws error for duplicate email', async () => {
    await userService.create({ email: 'test@example.com' });
    
    await expect(
      userService.create({ email: 'test@example.com' })
    ).rejects.toThrow('Email already exists');
  });
});
```

---

### Integration Tests

```typescript
describe('POST /users', () => {
  it('creates user and returns 201', async () => {
    const response = await request(app)
      .post('/users')
      .send({ email: 'test@example.com', name: 'Test' })
      .expect(201);
    
    expect(response.body.data.email).toBe('test@example.com');
    
    // Verify in database
    const user = await db.query('SELECT * FROM users WHERE id = $1', [
      response.body.data.id
    ]);
    expect(user.rows[0].email).toBe('test@example.com');
  });
});
```

---

**See Also:**
- [principles/testing.md](./testing.md) - Testing strategies
- [principles/performance.md](./performance.md) - Performance optimization

**Last Updated:** 2026-07-14
