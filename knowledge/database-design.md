# Database Design Best Practices

## Overview
Database schema design, normalization, indexing strategies, query optimization, and common patterns for relational databases.

## Schema Design Principles

### Normalization

#### First Normal Form (1NF)
- Atomic values (no arrays, no comma-separated values)
- Each column contains only one value

```sql
-- ❌ Bad: Violates 1NF
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  emails VARCHAR(500)  -- 'john@example.com, jane@example.com'
);

-- ✅ Good: Normalized
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100)
);

CREATE TABLE user_emails (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  email VARCHAR(255) UNIQUE NOT NULL
);
```

#### Second Normal Form (2NF)
- Must be in 1NF
- No partial dependencies (all non-key attributes depend on entire primary key)

```sql
-- ❌ Bad: Violates 2NF
CREATE TABLE order_items (
  order_id INT,
  product_id INT,
  product_name VARCHAR(100),  -- Depends only on product_id
  product_price DECIMAL,      -- Depends only on product_id
  quantity INT,
  PRIMARY KEY (order_id, product_id)
);

-- ✅ Good: 2NF
CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(id),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  price DECIMAL(10, 2)
);

CREATE TABLE order_items (
  id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(id),
  product_id INT REFERENCES products(id),
  quantity INT NOT NULL,
  price_at_time DECIMAL(10, 2)  -- Snapshot of price when ordered
);
```

#### Third Normal Form (3NF)
- Must be in 2NF
- No transitive dependencies (non-key attributes depend only on primary key)

```sql
-- ❌ Bad: Violates 3NF
CREATE TABLE employees (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  department_id INT,
  department_name VARCHAR(100),  -- Depends on department_id, not id
  department_head VARCHAR(100)   -- Depends on department_id, not id
);

-- ✅ Good: 3NF
CREATE TABLE employees (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  department_id INT REFERENCES departments(id)
);

CREATE TABLE departments (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  head_id INT REFERENCES employees(id)
);
```

### Denormalization

When to denormalize for performance:

```sql
-- Normalized (requires JOIN)
SELECT u.name, COUNT(o.id) as order_count
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
GROUP BY u.id, u.name;

-- Denormalized (faster read)
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  order_count INT DEFAULT 0  -- Cached count
);

-- Update with trigger
CREATE OR REPLACE FUNCTION update_order_count()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE users SET order_count = order_count + 1 WHERE id = NEW.user_id;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE users SET order_count = order_count - 1 WHERE id = OLD.user_id;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER maintain_order_count
AFTER INSERT OR DELETE ON orders
FOR EACH ROW EXECUTE FUNCTION update_order_count();
```

## Data Types

### Choosing the Right Type

```sql
-- ✅ Good: Appropriate types
CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,           -- Auto-incrementing 64-bit integer
  uuid UUID DEFAULT gen_random_uuid(), -- UUID for external references
  email VARCHAR(255) NOT NULL,        -- Variable length string
  is_active BOOLEAN DEFAULT true,     -- Boolean
  birth_date DATE,                    -- Date only
  created_at TIMESTAMPTZ DEFAULT NOW(), -- Timestamp with timezone
  metadata JSONB,                     -- Structured data
  tags TEXT[]                         -- Array of strings
);

-- ❌ Bad: Wrong types
CREATE TABLE users (
  id VARCHAR(50),           -- Should be BIGSERIAL
  email TEXT,               -- Should be VARCHAR(255)
  is_active VARCHAR(10),    -- Should be BOOLEAN
  created_at VARCHAR(50)    -- Should be TIMESTAMPTZ
);
```

### JSON vs Structured Columns

```sql
-- ❌ Bad: Everything in JSON
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  data JSONB  -- Contains name, price, category, etc.
);

-- ✅ Good: Structure important fields, JSON for flexible data
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  category_id INT REFERENCES categories(id),
  metadata JSONB  -- Additional flexible attributes
);

-- Query structured fields easily
SELECT * FROM products WHERE price < 100;

-- Query JSON when needed
SELECT * FROM products WHERE metadata->>'color' = 'red';
```

## Indexing Strategies

### When to Add Indexes

```sql
-- Index foreign keys
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- Index frequently queried columns
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_orders_created_at ON orders(created_at);

-- Composite indexes for multi-column queries
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

-- Partial indexes for filtered queries
CREATE INDEX idx_active_users ON users(email) WHERE is_active = true;

-- Unique indexes
CREATE UNIQUE INDEX idx_users_email_unique ON users(email);
```

### Index Types

```sql
-- B-tree (default, most common)
CREATE INDEX idx_users_name ON users(name);

-- Hash index (equality only)
CREATE INDEX idx_users_email_hash ON users USING HASH (email);

-- GIN index (for arrays, JSONB, full-text search)
CREATE INDEX idx_products_tags ON products USING GIN (tags);
CREATE INDEX idx_products_metadata ON products USING GIN (metadata);

-- GiST index (for geometric data, ranges)
CREATE INDEX idx_events_time_range ON events USING GIST (time_range);

-- Full-text search
CREATE INDEX idx_products_search ON products USING GIN (to_tsvector('english', name || ' ' || description));
```

### Analyzing Index Usage

```sql
-- Check if index is being used
EXPLAIN ANALYZE
SELECT * FROM users WHERE email = 'test@example.com';

-- Find unused indexes
SELECT
  schemaname,
  tablename,
  indexname,
  idx_scan as index_scans
FROM pg_stat_user_indexes
WHERE idx_scan = 0
  AND indexrelname NOT LIKE 'pg_toast%'
ORDER BY pg_relation_size(indexrelid) DESC;

-- Index size
SELECT
  tablename,
  indexname,
  pg_size_pretty(pg_relation_size(indexrelid)) as size
FROM pg_stat_user_indexes
ORDER BY pg_relation_size(indexrelid) DESC;
```

## Query Optimization

### Avoiding N+1 Queries

```sql
-- ❌ Bad: N+1 queries
-- 1 query for users
SELECT * FROM users;

-- Then N queries for each user's orders
SELECT * FROM orders WHERE user_id = 1;
SELECT * FROM orders WHERE user_id = 2;
-- ...

-- ✅ Good: Single query with JOIN
SELECT
  u.id,
  u.name,
  o.id as order_id,
  o.total
FROM users u
LEFT JOIN orders o ON o.user_id = u.id;
```

### Using CTEs

```sql
-- Complex query with CTEs (Common Table Expressions)
WITH active_users AS (
  SELECT id, name, email
  FROM users
  WHERE is_active = true
),
recent_orders AS (
  SELECT user_id, COUNT(*) as order_count
  FROM orders
  WHERE created_at > NOW() - INTERVAL '30 days'
  GROUP BY user_id
)
SELECT
  u.name,
  u.email,
  COALESCE(o.order_count, 0) as recent_orders
FROM active_users u
LEFT JOIN recent_orders o ON o.user_id = u.id
ORDER BY o.order_count DESC NULLS LAST;
```

### Window Functions

```sql
-- Ranking
SELECT
  name,
  department,
  salary,
  RANK() OVER (PARTITION BY department ORDER BY salary DESC) as rank
FROM employees;

-- Running total
SELECT
  date,
  amount,
  SUM(amount) OVER (ORDER BY date) as running_total
FROM transactions;

-- Moving average
SELECT
  date,
  value,
  AVG(value) OVER (
    ORDER BY date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) as moving_avg_7d
FROM metrics;
```

## Common Patterns

### Soft Delete

```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  deleted_at TIMESTAMPTZ NULL
);

-- Partial unique index (ignore deleted)
CREATE UNIQUE INDEX idx_users_email_active
ON users(email)
WHERE deleted_at IS NULL;

-- Soft delete
UPDATE users SET deleted_at = NOW() WHERE id = 123;

-- Query active users
SELECT * FROM users WHERE deleted_at IS NULL;
```

### Audit Trail

```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(255),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  created_by INT REFERENCES users(id),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  updated_by INT REFERENCES users(id)
);

-- Auto-update timestamp trigger
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();
```

### Versioning / History

```sql
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255),
  price DECIMAL(10, 2),
  version INT DEFAULT 1
);

CREATE TABLE products_history (
  id SERIAL PRIMARY KEY,
  product_id INT REFERENCES products(id),
  name VARCHAR(255),
  price DECIMAL(10, 2),
  version INT,
  changed_at TIMESTAMPTZ DEFAULT NOW(),
  changed_by INT REFERENCES users(id)
);

-- Trigger to save history
CREATE OR REPLACE FUNCTION save_product_history()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO products_history (product_id, name, price, version)
  VALUES (OLD.id, OLD.name, OLD.price, OLD.version);
  
  NEW.version = OLD.version + 1;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER product_history
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION save_product_history();
```

### Polymorphic Associations

```sql
-- ❌ Bad: NULL columns for different types
CREATE TABLE comments (
  id SERIAL PRIMARY KEY,
  text TEXT,
  post_id INT,
  video_id INT,
  photo_id INT
);

-- ✅ Good: Polymorphic pattern
CREATE TABLE comments (
  id SERIAL PRIMARY KEY,
  text TEXT,
  commentable_type VARCHAR(50),  -- 'Post', 'Video', 'Photo'
  commentable_id INT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_comments_polymorphic
ON comments(commentable_type, commentable_id);

-- Query
SELECT * FROM comments
WHERE commentable_type = 'Post' AND commentable_id = 123;
```

### Many-to-Many Relationships

```sql
-- Users can be in multiple groups
-- Groups can have multiple users

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100)
);

CREATE TABLE groups (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100)
);

-- Junction table
CREATE TABLE user_groups (
  user_id INT REFERENCES users(id) ON DELETE CASCADE,
  group_id INT REFERENCES groups(id) ON DELETE CASCADE,
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  role VARCHAR(50) DEFAULT 'member',  -- Additional data
  PRIMARY KEY (user_id, group_id)
);

CREATE INDEX idx_user_groups_group ON user_groups(group_id);

-- Query users in a group
SELECT u.*
FROM users u
INNER JOIN user_groups ug ON ug.user_id = u.id
WHERE ug.group_id = 1;

-- Query groups for a user
SELECT g.*
FROM groups g
INNER JOIN user_groups ug ON ug.group_id = g.id
WHERE ug.user_id = 1;
```

## Transactions

### ACID Properties

```sql
BEGIN;

-- Deduct from account A
UPDATE accounts SET balance = balance - 100 WHERE id = 1;

-- Add to account B
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

-- Log transaction
INSERT INTO transactions (from_account, to_account, amount)
VALUES (1, 2, 100);

COMMIT;  -- or ROLLBACK on error
```

### Isolation Levels

```sql
-- Read Committed (default)
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Repeatable Read
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Serializable (strongest)
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```

### Handling Deadlocks

```sql
-- Consistent lock ordering prevents deadlocks
BEGIN;

-- Always lock in same order (by ID)
SELECT * FROM accounts WHERE id IN (1, 2) ORDER BY id FOR UPDATE;

-- Perform updates
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

COMMIT;
```

## Migrations

### Safe Migration Patterns

```sql
-- 1. Add nullable column
ALTER TABLE users ADD COLUMN phone VARCHAR(20);

-- 2. Backfill data
UPDATE users SET phone = '000-000-0000' WHERE phone IS NULL;

-- 3. Add NOT NULL constraint
ALTER TABLE users ALTER COLUMN phone SET NOT NULL;

-- 4. Add index (with CONCURRENTLY to avoid locking)
CREATE INDEX CONCURRENTLY idx_users_phone ON users(phone);
```

### Zero-Downtime Schema Changes

```sql
-- Renaming a column (3-step process)

-- Step 1: Add new column
ALTER TABLE users ADD COLUMN full_name VARCHAR(200);

-- Step 2: Dual-write to both columns (in application)
-- UPDATE users SET name = ?, full_name = ? WHERE id = ?

-- Step 3: Backfill
UPDATE users SET full_name = name WHERE full_name IS NULL;

-- Step 4: Switch reads to new column (in application)

-- Step 5: Drop old column
ALTER TABLE users DROP COLUMN name;
```

## Performance Monitoring

```sql
-- Slow queries
SELECT
  query,
  calls,
  total_time,
  mean_time,
  max_time
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 10;

-- Table sizes
SELECT
  tablename,
  pg_size_pretty(pg_total_relation_size(tablename::regclass)) as size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(tablename::regclass) DESC;

-- Connection stats
SELECT
  datname,
  count(*) as connections,
  count(*) FILTER (WHERE state = 'active') as active,
  count(*) FILTER (WHERE state = 'idle') as idle
FROM pg_stat_activity
GROUP BY datname;

-- Cache hit ratio
SELECT
  sum(heap_blks_hit) / (sum(heap_blks_hit) + sum(heap_blks_read)) as cache_hit_ratio
FROM pg_statio_user_tables;
```

## TypeScript Integration

```typescript
// Using Prisma
// schema.prisma
model User {
  id        Int      @id @default(autoincrement())
  email     String   @unique
  name      String?
  posts     Post[]
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

model Post {
  id        Int      @id @default(autoincrement())
  title     String
  content   String?
  published Boolean  @default(false)
  author    User     @relation(fields: [authorId], references: [id])
  authorId  Int
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

// Query
const user = await prisma.user.findUnique({
  where: { email: 'test@example.com' },
  include: { posts: true }
});
```

## References
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Database Design Best Practices](https://dba.stackexchange.com/)
- [SQL Style Guide](https://www.sqlstyle.guide/)
- [Designing Data-Intensive Applications](https://dataintensive.net/)
