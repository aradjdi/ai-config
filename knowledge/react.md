# React Knowledge Base

## Overview

React patterns, best practices, and conventions for building maintainable components.

## Key Principles

1. **Component Composition** - Compose small, focused components
2. **Separation of Concerns** - Business logic separate from presentation
3. **Explicit over Implicit** - Clear props over magic behavior
4. **Performance by Default** - Optimize common patterns
5. **Type Safety** - TypeScript for all components

## Component Patterns

### Composition over Inheritance

Build applications through component composition rather than inheritance. Small, focused components compose together.

---

### Compound Components

**When:** Components that work together (e.g., tabs, accordions)

**Pattern:** Parent manages state via context, children consume it for coordinated behavior.

---

### Render Props (sparingly)

**When:** Need to share behavior but vary rendering

**Note:** Custom hooks are often cleaner than render props.

---

### Custom Hooks (preferred)

**When:** Sharing stateful logic

Extract reusable logic with state and effects into custom hooks for cleaner component code.

## State Management

### Local State First

Start with useState for component-only state.

### Lift State When Needed

When siblings need shared state, lift it to their common parent.

### Context for Global State

**When:** Many components need the same data

Create context with provider for app-wide state (theme, auth, i18n).

### External State Libraries

**When:** Complex state logic, global state with frequent updates

- **Zustand** (preferred for simplicity)
- **Redux Toolkit** (for complex apps)
- **Jotai/Recoil** (for atomic state)

## Performance Optimization

### 1. Memoization

Use `useMemo` for expensive computations, `useCallback` for callbacks passed to memoized children, and `React.memo` for components that re-render frequently.

**When to use:**
- ✅ Expensive computations
- ✅ Callbacks passed to memoized children
- ✅ Components that re-render frequently
- ❌ Premature optimization (measure first!)

---

### 2. Code Splitting

Use `React.lazy()` and `Suspense` to lazy load heavy components.

---

### 3. Virtualization

For long lists, use virtualization libraries like `react-window` or `react-virtual` to only render visible items.

## Anti-Patterns

### 1. Prop Drilling

❌ **Don't:** Pass props through many intermediate components

✅ **Do:** Use Context or component composition to avoid deep prop chains

---

### 2. Too Many useState

❌ **Don't:**
```typescript
const [firstName, setFirstName] = useState('');
const [lastName, setLastName] = useState('');
const [email, setEmail] = useState('');
const [phone, setPhone] = useState('');
// 10 more states...
```

✅ **Do:**
```typescript
const [form, setForm] = useState({
  firstName: '',
  lastName: '',
  email: '',
  phone: '',
});

// Or use useReducer for complex state
```

---

### 3. Side Effects in Render

❌ **Don't:**
```typescript
function Component() {
  // Side effect in render!
  fetch('/api/data').then(setData);
  return <div>...</div>;
}
```

✅ **Do:**
```typescript
function Component() {
  useEffect(() => {
    fetch('/api/data').then(setData);
  }, []);
  return <div>...</div>;
}
```

---

### 4. Index as Key

❌ **Don't:**
```typescript
{items.map((item, index) => (
  <Item key={index} {...item} />
))}
```

✅ **Do:**
```typescript
{items.map((item) => (
  <Item key={item.id} {...item} />
))}
```

## Testing

### Component Tests

```typescript
import { render, screen, fireEvent } from '@testing-library/react';

test('Counter increments', () => {
  render(<Counter />);
  
  const button = screen.getByRole('button');
  expect(button).toHaveTextContent('0');
  
  fireEvent.click(button);
  expect(button).toHaveTextContent('1');
});
```

### Hook Tests

```typescript
import { renderHook, act } from '@testing-library/react';

test('useCounter', () => {
  const { result } = renderHook(() => useCounter());
  
  expect(result.current.count).toBe(0);
  
  act(() => {
    result.current.increment();
  });
  
  expect(result.current.count).toBe(1);
});
```

## References

- [React Docs](https://react.dev/)
- [React TypeScript Cheatsheet](https://react-typescript-cheatsheet.netlify.app/)
- [Patterns.dev](https://www.patterns.dev/)
