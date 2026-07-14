# Testing Principles

Test strategy, quality, and best practices.

## Core Philosophy

### Test Behavior, Not Implementation

**Focus on what the code does, not how it does it.**

```typescript
// ✅ Test behavior
test('shows error message when login fails', async () => {
  render(<LoginForm />);
  
  fireEvent.click(screen.getByRole('button', { name: 'Login' }));
  
  expect(await screen.findByText('Invalid credentials')).toBeInTheDocument();
});

// ❌ Test implementation
test('calls setState when button clicked', () => {
  const setState = jest.fn();
  // Testing internal state management
});
```

---

## Testing Pyramid

**Balance speed, reliability, and coverage.**

```
        /\
       /  \    10% E2E (slow, brittle, high value)
      /────\
     /      \  20% Integration (medium speed, medium value)
    /────────\
   /          \ 70% Unit (fast, reliable, high coverage)
  /────────────\
```

### Unit Tests (70%)
- **Purpose:** Test individual functions/components
- **Speed:** Fast (milliseconds)
- **Scope:** Single unit in isolation
- **Mocks:** External dependencies
- **Example:** Pure functions, utilities, hooks

### Integration Tests (20%)
- **Purpose:** Test interaction between units
- **Speed:** Medium (seconds)
- **Scope:** Multiple components/modules
- **Mocks:** External APIs, databases
- **Example:** Component + API, Service + Database

### E2E Tests (10%)
- **Purpose:** Test critical user flows
- **Speed:** Slow (minutes)
- **Scope:** Entire application
- **Mocks:** None (or minimal)
- **Example:** Login → Browse → Checkout

---

## Unit Testing

### Pure Functions

```typescript
// ✅ Easy to test
function calculateTotal(items: CartItem[]): number {
  return items.reduce((sum, item) => sum + item.price * item.quantity, 0);
}

test('calculates total correctly', () => {
  const items = [
    { price: 10, quantity: 2 },
    { price: 5, quantity: 3 },
  ];
  expect(calculateTotal(items)).toBe(35);
});
```

---

### Testing React Components

```typescript
import { render, screen, fireEvent } from '@testing-library/react';
import { Counter } from './Counter';

test('increments count when button clicked', () => {
  render(<Counter />);
  
  // Initial state
  expect(screen.getByText('Count: 0')).toBeInTheDocument();
  
  // Click button
  fireEvent.click(screen.getByRole('button', { name: 'Increment' }));
  
  // Verify change
  expect(screen.getByText('Count: 1')).toBeInTheDocument();
});
```

**Query priority:**
1. `getByRole` - Most accessible
2. `getByLabelText` - Form inputs
3. `getByText` - Non-interactive content
4. `getByTestId` - Last resort

---

### Testing Custom Hooks

```typescript
import { renderHook, act } from '@testing-library/react';
import { useCounter } from './useCounter';

test('increments counter', () => {
  const { result } = renderHook(() => useCounter());
  
  expect(result.current.count).toBe(0);
  
  act(() => {
    result.current.increment();
  });
  
  expect(result.current.count).toBe(1);
});
```

---

### Mocking

**Mock external dependencies, not implementation details.**

```typescript
// ✅ Mock API calls
jest.mock('./api');
import { fetchUser } from './api';

test('displays user data', async () => {
  (fetchUser as jest.Mock).mockResolvedValue({
    id: '1',
    name: 'John Doe',
  });
  
  render(<UserProfile userId="1" />);
  
  expect(await screen.findByText('John Doe')).toBeInTheDocument();
});

// ✅ Mock timers
jest.useFakeTimers();

test('debounces search', () => {
  const onSearch = jest.fn();
  render(<SearchBox onSearch={onSearch} />);
  
  fireEvent.change(screen.getByRole('textbox'), {
    target: { value: 'query' }
  });
  
  expect(onSearch).not.toHaveBeenCalled();
  
  jest.advanceTimersByTime(300);
  
  expect(onSearch).toHaveBeenCalledWith('query');
});
```

---

## Integration Testing

### API Integration

```typescript
import request from 'supertest';
import { app } from './app';

describe('POST /users', () => {
  it('creates user successfully', async () => {
    const response = await request(app)
      .post('/users')
      .send({ email: 'test@example.com', name: 'Test User' })
      .expect(201);
    
    expect(response.body.data).toMatchObject({
      email: 'test@example.com',
      name: 'Test User',
    });
  });
  
  it('returns 400 for invalid email', async () => {
    const response = await request(app)
      .post('/users')
      .send({ email: 'invalid', name: 'Test' })
      .expect(400);
    
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });
});
```

---

### Database Integration

```typescript
import { beforeEach, afterAll } from 'vitest';
import { db } from './db';

beforeEach(async () => {
  // Clean database before each test
  await db.query('TRUNCATE users CASCADE');
});

afterAll(async () => {
  await db.end();
});

test('creates user in database', async () => {
  const user = await userService.create({
    email: 'test@example.com',
    name: 'Test User',
  });
  
  const result = await db.query('SELECT * FROM users WHERE id = $1', [user.id]);
  
  expect(result.rows[0].email).toBe('test@example.com');
});
```

---

### Component Integration

```typescript
test('loads and displays user data', async () => {
  // Mock API
  server.use(
    http.get('/api/users/1', () => {
      return HttpResponse.json({
        data: { id: '1', name: 'John Doe' }
      });
    })
  );
  
  render(<UserProfile userId="1" />);
  
  // Shows loading
  expect(screen.getByText('Loading...')).toBeInTheDocument();
  
  // Shows data after load
  expect(await screen.findByText('John Doe')).toBeInTheDocument();
});
```

---

## End-to-End Testing

### Playwright/Cypress

```typescript
import { test, expect } from '@playwright/test';

test('user can complete checkout flow', async ({ page }) => {
  // Navigate
  await page.goto('http://localhost:3000');
  
  // Login
  await page.fill('[name="email"]', 'user@example.com');
  await page.fill('[name="password"]', 'password123');
  await page.click('button:has-text("Login")');
  
  // Add to cart
  await page.click('text=Product 1');
  await page.click('button:has-text("Add to Cart")');
  
  // Checkout
  await page.click('[aria-label="Cart"]');
  await page.click('button:has-text("Checkout")');
  
  // Verify success
  await expect(page.locator('text=Order confirmed')).toBeVisible();
});
```

**Best practices:**
- Test critical user flows only
- Use data-testid for stable selectors
- Reset state between tests
- Run in CI on every PR

---

## Test Organization

### File Structure

```
src/
  components/
    Button/
      Button.tsx
      Button.test.tsx       # Unit tests
      Button.module.css
  services/
    userService.ts
    userService.test.ts     # Unit tests
  __tests__/
    integration/
      api.test.ts           # API integration
      database.test.ts      # DB integration
    e2e/
      checkout.test.ts      # E2E flows
```

---

### Test Naming

```typescript
// ✅ Descriptive names
test('shows error when email is invalid', () => {});
test('creates user successfully', () => {});
test('redirects to login when unauthorized', () => {});

// ❌ Vague names
test('test 1', () => {});
test('it works', () => {});
test('button test', () => {});
```

---

### Arrange-Act-Assert Pattern

```typescript
test('increments counter', () => {
  // Arrange
  const { result } = renderHook(() => useCounter(0));
  
  // Act
  act(() => result.current.increment());
  
  // Assert
  expect(result.current.count).toBe(1);
});
```

---

## Test Quality

### Good Tests

**Characteristics:**
- ✅ **Fast** - Run in milliseconds
- ✅ **Isolated** - No shared state
- ✅ **Repeatable** - Same result every time
- ✅ **Self-checking** - Pass/fail clear
- ✅ **Timely** - Written with code

---

### What to Test

**Do test:**
- ✅ User interactions
- ✅ Business logic
- ✅ Error handling
- ✅ Edge cases
- ✅ Integration points

**Don't test:**
- ❌ Framework internals
- ❌ Third-party libraries
- ❌ Trivial code (getters/setters)
- ❌ Implementation details
- ❌ Constants

---

### Test Coverage

**Target: 80% coverage, 100% critical paths**

```bash
# Generate coverage report
npm test -- --coverage

# View in browser
open coverage/index.html
```

**Focus on:**
- Business logic
- Error handling
- Critical user flows
- Complex algorithms

**Don't obsess over:**
- 100% coverage (diminishing returns)
- UI component rendering
- Type definitions

---

## Testing Anti-Patterns

### 1. Testing Implementation Details

```typescript
// ❌ Bad - tied to implementation
test('calls setState', () => {
  const wrapper = shallow(<Component />);
  wrapper.instance().handleClick();
  expect(wrapper.state('count')).toBe(1);
});

// ✅ Good - tests behavior
test('increments count when clicked', () => {
  render(<Component />);
  fireEvent.click(screen.getByRole('button'));
  expect(screen.getByText('Count: 1')).toBeInTheDocument();
});
```

---

### 2. Testing Everything

```typescript
// ❌ Not valuable
test('sets default props', () => {
  const wrapper = shallow(<Button />);
  expect(wrapper.prop('variant')).toBe('primary');
});

// ✅ Test meaningful behavior
test('calls onClick when clicked', () => {
  const onClick = jest.fn();
  render(<Button onClick={onClick}>Click</Button>);
  fireEvent.click(screen.getByRole('button'));
  expect(onClick).toHaveBeenCalled();
});
```

---

### 3. Brittle Tests

```typescript
// ❌ Breaks on style changes
expect(wrapper.find('.button-primary')).toHaveLength(1);

// ✅ Tests behavior
expect(screen.getByRole('button')).toHaveClass('primary');
```

---

### 4. Slow Tests

```typescript
// ❌ Unnecessary delays
await new Promise(resolve => setTimeout(resolve, 1000));

// ✅ Use fake timers
jest.useFakeTimers();
jest.advanceTimersByTime(1000);
```

---

## Snapshot Testing

**Use sparingly, mainly for error messages and config.**

```typescript
// ✅ Good use case
test('error message format', () => {
  const error = formatError({ code: 'NOT_FOUND', message: 'User not found' });
  expect(error).toMatchInlineSnapshot(`
    {
      "code": "NOT_FOUND",
      "message": "User not found",
      "timestamp": "2026-07-14T10:00:00Z"
    }
  `);
});

// ❌ Bad use case (brittle)
test('renders correctly', () => {
  const { container } = render(<UserProfile />);
  expect(container).toMatchSnapshot(); // Breaks on any UI change
});
```

---

## Test-Driven Development (TDD)

**Red-Green-Refactor cycle:**

1. **Red** - Write failing test
2. **Green** - Write minimal code to pass
3. **Refactor** - Improve code quality

```typescript
// 1. RED - Write test first
test('calculates total price', () => {
  const cart = new Cart();
  cart.addItem({ price: 10, quantity: 2 });
  expect(cart.total()).toBe(20); // FAILS
});

// 2. GREEN - Make it pass
class Cart {
  items = [];
  addItem(item) { this.items.push(item); }
  total() { return this.items[0].price * this.items[0].quantity; }
}

// 3. REFACTOR - Improve implementation
class Cart {
  items = [];
  addItem(item) { this.items.push(item); }
  total() {
    return this.items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  }
}
```

**Benefits:**
- Forces you to think about API before implementation
- Ensures tests are written
- Leads to better design

---

## Continuous Integration

**Run tests on every commit:**

```yaml
# .github/workflows/test.yml
name: Test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
      - run: npm ci
      - run: npm test
      - run: npm run test:e2e
```

**Quality gates:**
- ✅ All tests must pass
- ✅ Coverage ≥ 80%
- ✅ No failing E2E tests

---

## Performance Testing

**Load testing with k6:**

```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: 100, // 100 virtual users
  duration: '30s',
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

---

## Testing Checklist

**Before merging:**
- [ ] All tests pass
- [ ] New code has tests
- [ ] Edge cases covered
- [ ] Error handling tested
- [ ] Integration points tested
- [ ] No flaky tests
- [ ] Tests are fast (<5 minutes)
- [ ] Coverage meets threshold (80%)

---

**See Also:**
- [principles/engineering.md](./engineering.md) - Core engineering principles
- [principles/frontend.md](./frontend.md) - Frontend testing patterns
- [principles/backend.md](./backend.md) - Backend testing patterns

**Last Updated:** 2026-07-14
