# Testing Best Practices

## Overview
Comprehensive testing strategies for modern web applications, covering unit tests, integration tests, E2E tests, and best practices.

## Testing Pyramid

```
        /\
       /E2E\      Few, slow, expensive
      /------\
     /Integr.\   More, moderate
    /----------\
   /   Unit     \ Many, fast, cheap
  /--------------\
```

**Goal:** Many fast unit tests, moderate integration tests, few E2E tests.

## Unit Testing

### Jest Basics

```typescript
// sum.ts
export function sum(a: number, b: number): number {
  return a + b;
}

// sum.test.ts
import { sum } from './sum';

describe('sum', () => {
  it('should add two numbers', () => {
    expect(sum(2, 3)).toBe(5);
  });
  
  it('should handle negative numbers', () => {
    expect(sum(-1, 1)).toBe(0);
  });
  
  it('should handle zero', () => {
    expect(sum(0, 5)).toBe(5);
  });
});
```

### Testing React Components

```typescript
// Button.tsx
export function Button({ onClick, children, disabled }: ButtonProps) {
  return (
    <button onClick={onClick} disabled={disabled}>
      {children}
    </button>
  );
}

// Button.test.tsx
import { render, screen, fireEvent } from '@testing-library/react';
import { Button } from './Button';

describe('Button', () => {
  it('should render children', () => {
    render(<Button>Click me</Button>);
    expect(screen.getByText('Click me')).toBeInTheDocument();
  });
  
  it('should call onClick when clicked', () => {
    const handleClick = jest.fn();
    render(<Button onClick={handleClick}>Click me</Button>);
    
    fireEvent.click(screen.getByText('Click me'));
    
    expect(handleClick).toHaveBeenCalledTimes(1);
  });
  
  it('should not call onClick when disabled', () => {
    const handleClick = jest.fn();
    render(<Button onClick={handleClick} disabled>Click me</Button>);
    
    fireEvent.click(screen.getByText('Click me'));
    
    expect(handleClick).not.toHaveBeenCalled();
  });
});
```

### Testing Hooks

```typescript
// useCounter.ts
import { useState } from 'react';

export function useCounter(initialValue = 0) {
  const [count, setCount] = useState(initialValue);
  
  const increment = () => setCount(c => c + 1);
  const decrement = () => setCount(c => c - 1);
  const reset = () => setCount(initialValue);
  
  return { count, increment, decrement, reset };
}

// useCounter.test.ts
import { renderHook, act } from '@testing-library/react';
import { useCounter } from './useCounter';

describe('useCounter', () => {
  it('should initialize with default value', () => {
    const { result } = renderHook(() => useCounter());
    expect(result.current.count).toBe(0);
  });
  
  it('should initialize with custom value', () => {
    const { result } = renderHook(() => useCounter(10));
    expect(result.current.count).toBe(10);
  });
  
  it('should increment', () => {
    const { result } = renderHook(() => useCounter());
    
    act(() => {
      result.current.increment();
    });
    
    expect(result.current.count).toBe(1);
  });
  
  it('should reset to initial value', () => {
    const { result } = renderHook(() => useCounter(5));
    
    act(() => {
      result.current.increment();
      result.current.increment();
      result.current.reset();
    });
    
    expect(result.current.count).toBe(5);
  });
});
```

### Testing Async Code

```typescript
// userService.ts
export async function fetchUser(id: string): Promise<User> {
  const response = await fetch(`/api/users/${id}`);
  if (!response.ok) throw new Error('User not found');
  return response.json();
}

// userService.test.ts
describe('fetchUser', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });
  
  it('should fetch user successfully', async () => {
    global.fetch = jest.fn().mockResolvedValue({
      ok: true,
      json: async () => ({ id: '123', name: 'John' })
    });
    
    const user = await fetchUser('123');
    
    expect(user).toEqual({ id: '123', name: 'John' });
    expect(fetch).toHaveBeenCalledWith('/api/users/123');
  });
  
  it('should throw error when user not found', async () => {
    global.fetch = jest.fn().mockResolvedValue({
      ok: false
    });
    
    await expect(fetchUser('999')).rejects.toThrow('User not found');
  });
});
```

### Mocking Modules

```typescript
// segmentService.ts
import { api } from './api';

export async function getSegments(): Promise<Segment[]> {
  return api.get('/segments');
}

// segmentService.test.ts
import { getSegments } from './segmentService';
import { api } from './api';

jest.mock('./api');

describe('getSegments', () => {
  it('should fetch segments', async () => {
    const mockSegments = [
      { id: '1', name: 'Segment 1' },
      { id: '2', name: 'Segment 2' }
    ];
    
    (api.get as jest.Mock).mockResolvedValue(mockSegments);
    
    const segments = await getSegments();
    
    expect(segments).toEqual(mockSegments);
    expect(api.get).toHaveBeenCalledWith('/segments');
  });
});
```

## Integration Testing

### API Integration Tests

```typescript
import request from 'supertest';
import { app } from '../app';
import { db } from '../db';

describe('Segments API', () => {
  let authToken: string;
  
  beforeAll(async () => {
    // Setup test database
    await db.migrate.latest();
    
    // Create test user and get auth token
    const response = await request(app)
      .post('/api/auth/register')
      .send({ email: 'test@example.com', password: 'password123' });
    
    authToken = response.body.token;
  });
  
  afterAll(async () => {
    // Cleanup
    await db.destroy();
  });
  
  beforeEach(async () => {
    // Reset data before each test
    await db('segments').truncate();
  });
  
  describe('POST /api/segments', () => {
    it('should create a segment', async () => {
      const response = await request(app)
        .post('/api/segments')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          name: 'Test Segment',
          filters: { /* ... */ }
        });
      
      expect(response.status).toBe(201);
      expect(response.body).toMatchObject({
        name: 'Test Segment',
        id: expect.any(String)
      });
      
      // Verify it's in database
      const segment = await db('segments')
        .where({ id: response.body.id })
        .first();
      
      expect(segment).toBeDefined();
    });
    
    it('should require authentication', async () => {
      const response = await request(app)
        .post('/api/segments')
        .send({ name: 'Test' });
      
      expect(response.status).toBe(401);
    });
    
    it('should validate input', async () => {
      const response = await request(app)
        .post('/api/segments')
        .set('Authorization', `Bearer ${authToken}`)
        .send({ name: '' }); // Invalid: empty name
      
      expect(response.status).toBe(400);
      expect(response.body.error).toBeDefined();
    });
  });
  
  describe('GET /api/segments/:id', () => {
    it('should get segment by id', async () => {
      // Create segment
      const created = await request(app)
        .post('/api/segments')
        .set('Authorization', `Bearer ${authToken}`)
        .send({ name: 'Test Segment', filters: {} });
      
      // Get segment
      const response = await request(app)
        .get(`/api/segments/${created.body.id}`)
        .set('Authorization', `Bearer ${authToken}`);
      
      expect(response.status).toBe(200);
      expect(response.body).toMatchObject({
        id: created.body.id,
        name: 'Test Segment'
      });
    });
    
    it('should return 404 for non-existent segment', async () => {
      const response = await request(app)
        .get('/api/segments/nonexistent')
        .set('Authorization', `Bearer ${authToken}`);
      
      expect(response.status).toBe(404);
    });
  });
});
```

### Database Integration Tests

```typescript
import { db } from '../db';
import { SegmentRepository } from './SegmentRepository';

describe('SegmentRepository', () => {
  let repository: SegmentRepository;
  
  beforeAll(async () => {
    repository = new SegmentRepository(db);
    await db.migrate.latest();
  });
  
  afterAll(async () => {
    await db.destroy();
  });
  
  beforeEach(async () => {
    await db('segments').truncate();
  });
  
  describe('create', () => {
    it('should create segment', async () => {
      const segment = await repository.create({
        name: 'Test Segment',
        userId: 'user123',
        filters: {}
      });
      
      expect(segment.id).toBeDefined();
      expect(segment.name).toBe('Test Segment');
    });
    
    it('should enforce unique constraint', async () => {
      await repository.create({
        name: 'Test',
        userId: 'user123',
        filters: {}
      });
      
      await expect(
        repository.create({
          name: 'Test',
          userId: 'user123',
          filters: {}
        })
      ).rejects.toThrow();
    });
  });
  
  describe('findByUserId', () => {
    it('should find user segments', async () => {
      await repository.create({ name: 'Segment 1', userId: 'user123', filters: {} });
      await repository.create({ name: 'Segment 2', userId: 'user123', filters: {} });
      await repository.create({ name: 'Segment 3', userId: 'user456', filters: {} });
      
      const segments = await repository.findByUserId('user123');
      
      expect(segments).toHaveLength(2);
      expect(segments.every(s => s.userId === 'user123')).toBe(true);
    });
  });
});
```

## End-to-End Testing

### Playwright E2E Tests

```typescript
import { test, expect } from '@playwright/test';

test.describe('Segment Management', () => {
  test.beforeEach(async ({ page }) => {
    // Login
    await page.goto('/login');
    await page.fill('[name=email]', 'test@example.com');
    await page.fill('[name=password]', 'password123');
    await page.click('button[type=submit]');
    
    // Wait for redirect
    await page.waitForURL('/dashboard');
  });
  
  test('should create new segment', async ({ page }) => {
    // Navigate to segments page
    await page.goto('/segments');
    
    // Click create button
    await page.click('text=Create Segment');
    
    // Fill form
    await page.fill('[name=name]', 'Test Segment');
    await page.selectOption('[name=property]', 'session_count');
    await page.selectOption('[name=operator]', '>=');
    await page.fill('[name=value]', '10');
    
    // Submit
    await page.click('button:has-text("Create")');
    
    // Verify success
    await expect(page.locator('text=Segment created successfully')).toBeVisible();
    await expect(page.locator('text=Test Segment')).toBeVisible();
  });
  
  test('should edit segment', async ({ page }) => {
    await page.goto('/segments');
    
    // Click edit on first segment
    await page.click('[data-testid=segment-row]:first-child [data-testid=edit-button]');
    
    // Update name
    await page.fill('[name=name]', 'Updated Segment');
    await page.click('button:has-text("Save")');
    
    // Verify update
    await expect(page.locator('text=Updated Segment')).toBeVisible();
  });
  
  test('should delete segment', async ({ page }) => {
    await page.goto('/segments');
    
    // Click delete on first segment
    await page.click('[data-testid=segment-row]:first-child [data-testid=delete-button]');
    
    // Confirm deletion
    await page.click('button:has-text("Confirm")');
    
    // Verify deletion
    await expect(page.locator('text=Segment deleted')).toBeVisible();
  });
});
```

### Visual Regression Testing

```typescript
import { test, expect } from '@playwright/test';

test.describe('Visual Regression', () => {
  test('segment list page', async ({ page }) => {
    await page.goto('/segments');
    await expect(page).toHaveScreenshot('segment-list.png');
  });
  
  test('segment editor', async ({ page }) => {
    await page.goto('/segments/new');
    await expect(page).toHaveScreenshot('segment-editor.png');
  });
  
  test('segment editor with filters', async ({ page }) => {
    await page.goto('/segments/new');
    
    // Add filter
    await page.click('text=Add Filter');
    await page.selectOption('[name=property]', 'session_count');
    
    await expect(page).toHaveScreenshot('segment-editor-with-filter.png');
  });
});
```

## Test Patterns

### Arrange-Act-Assert (AAA)

```typescript
it('should calculate total', () => {
  // Arrange
  const items = [
    { price: 10, quantity: 2 },
    { price: 5, quantity: 3 }
  ];
  
  // Act
  const total = calculateTotal(items);
  
  // Assert
  expect(total).toBe(35);
});
```

### Test Fixtures

```typescript
// fixtures/segments.ts
export const segmentFixtures = {
  basic: {
    id: 'seg_123',
    name: 'Test Segment',
    filters: {},
    userId: 'user_123'
  },
  withFilters: {
    id: 'seg_456',
    name: 'Active Users',
    filters: {
      operator: 'AND',
      conditions: [
        { property: 'session_count', operator: '>=', value: 10 }
      ]
    },
    userId: 'user_123'
  }
};

// Usage
import { segmentFixtures } from './fixtures/segments';

it('should process segment', () => {
  const result = processSegment(segmentFixtures.withFilters);
  expect(result).toBeDefined();
});
```

### Test Builders

```typescript
class SegmentBuilder {
  private segment: Partial<Segment> = {};
  
  withName(name: string): this {
    this.segment.name = name;
    return this;
  }
  
  withFilters(filters: any): this {
    this.segment.filters = filters;
    return this;
  }
  
  belongingTo(userId: string): this {
    this.segment.userId = userId;
    return this;
  }
  
  build(): Segment {
    return {
      id: 'seg_' + Math.random().toString(36).substr(2, 9),
      name: this.segment.name || 'Test Segment',
      filters: this.segment.filters || {},
      userId: this.segment.userId || 'user_123',
      createdAt: new Date(),
      updatedAt: new Date()
    };
  }
}

// Usage
it('should handle segment', () => {
  const segment = new SegmentBuilder()
    .withName('Custom Segment')
    .withFilters({ /* ... */ })
    .belongingTo('user_456')
    .build();
  
  expect(processSegment(segment)).toBeDefined();
});
```

## Testing Anti-Patterns

### ❌ Testing Implementation Details

```typescript
// ❌ Bad: Tests internal state
it('should update internal counter', () => {
  const component = new Counter();
  component.increment();
  expect(component._counter).toBe(1); // Internal detail
});

// ✅ Good: Tests behavior
it('should display incremented value', () => {
  render(<Counter />);
  fireEvent.click(screen.getByText('Increment'));
  expect(screen.getByText('Count: 1')).toBeInTheDocument();
});
```

### ❌ Too Many Assertions

```typescript
// ❌ Bad: Multiple concerns in one test
it('should handle user', async () => {
  const user = await createUser({ name: 'John' });
  expect(user.id).toBeDefined();
  expect(user.name).toBe('John');
  expect(user.createdAt).toBeInstanceOf(Date);
  
  await updateUser(user.id, { name: 'Jane' });
  const updated = await getUser(user.id);
  expect(updated.name).toBe('Jane');
  
  await deleteUser(user.id);
  await expect(getUser(user.id)).rejects.toThrow();
});

// ✅ Good: Separate tests for each concern
describe('User operations', () => {
  it('should create user', async () => {
    const user = await createUser({ name: 'John' });
    expect(user).toMatchObject({
      id: expect.any(String),
      name: 'John'
    });
  });
  
  it('should update user', async () => {
    const user = await createUser({ name: 'John' });
    await updateUser(user.id, { name: 'Jane' });
    const updated = await getUser(user.id);
    expect(updated.name).toBe('Jane');
  });
  
  it('should delete user', async () => {
    const user = await createUser({ name: 'John' });
    await deleteUser(user.id);
    await expect(getUser(user.id)).rejects.toThrow();
  });
});
```

### ❌ Flaky Tests

```typescript
// ❌ Bad: Race condition
it('should load data', async () => {
  fetchData();
  await wait(100); // Arbitrary wait
  expect(getData()).toBeDefined();
});

// ✅ Good: Wait for actual condition
it('should load data', async () => {
  const promise = fetchData();
  await promise;
  expect(getData()).toBeDefined();
});
```

## Test Coverage

### Measuring Coverage

```json
// package.json
{
  "scripts": {
    "test": "jest",
    "test:coverage": "jest --coverage"
  },
  "jest": {
    "coverageThreshold": {
      "global": {
        "branches": 80,
        "functions": 80,
        "lines": 80,
        "statements": 80
      }
    }
  }
}
```

### Coverage Goals

- **Critical paths:** 100% coverage
- **Business logic:** 90%+ coverage
- **Utilities:** 80%+ coverage
- **UI components:** 70%+ coverage

**Note:** Coverage ≠ quality. Focus on meaningful tests, not just numbers.

## Continuous Integration

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'
          
      - name: Install dependencies
        run: npm ci
        
      - name: Run linter
        run: npm run lint
        
      - name: Run unit tests
        run: npm test -- --coverage
        
      - name: Run integration tests
        run: npm run test:integration
        
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        
  e2e:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        
      - name: Install dependencies
        run: npm ci
        
      - name: Install Playwright
        run: npx playwright install --with-deps
        
      - name: Run E2E tests
        run: npm run test:e2e
        
      - name: Upload test results
        if: always()
        uses: actions/upload-artifact@v3
        with:
          name: playwright-report
          path: playwright-report/
```

## References
- [Jest Documentation](https://jestjs.io/)
- [React Testing Library](https://testing-library.com/react)
- [Playwright](https://playwright.dev/)
- [Testing Best Practices](https://testingjavascript.com/)
