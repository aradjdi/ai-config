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

✅ **Do this:**
```typescript
// Small, composable components
function Card({ children }: { children: React.ReactNode }) {
  return <div className="card">{children}</div>;
}

function CardHeader({ children }: { children: React.ReactNode }) {
  return <div className="card-header">{children}</div>;
}

// Compose
<Card>
  <CardHeader>Title</CardHeader>
  <p>Content</p>
</Card>
```

❌ **Not this:**
```typescript
// Inheritance with many options
class Card extends Component {
  render() {
    const { title, showHeader, headerStyle, content } = this.props;
    // Complex conditional rendering
  }
}
```

---

### Compound Components

**When:** Components that work together (e.g., tabs, accordions)

```typescript
// Parent manages state
function Tabs({ children }: { children: React.ReactNode }) {
  const [activeTab, setActiveTab] = useState(0);
  
  return (
    <TabsContext.Provider value={{ activeTab, setActiveTab }}>
      <div className="tabs">{children}</div>
    </TabsContext.Provider>
  );
}

// Children consume context
function TabList({ children }: { children: React.ReactNode }) {
  return <div className="tab-list">{children}</div>;
}

function TabPanel({ index, children }: { index: number; children: React.ReactNode }) {
  const { activeTab } = useTabsContext();
  return activeTab === index ? <div>{children}</div> : null;
}

// Usage
<Tabs>
  <TabList>
    <Tab>Tab 1</Tab>
    <Tab>Tab 2</Tab>
  </TabList>
  <TabPanel index={0}>Content 1</TabPanel>
  <TabPanel index={1}>Content 2</TabPanel>
</Tabs>
```

---

### Render Props (sparingly)

**When:** Need to share behavior but vary rendering

```typescript
function DataFetcher<T>({
  url,
  render,
}: {
  url: string;
  render: (data: T | null, loading: boolean, error: Error | null) => React.ReactNode;
}) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  useEffect(() => {
    fetch(url)
      .then((res) => res.json())
      .then(setData)
      .catch(setError)
      .finally(() => setLoading(false));
  }, [url]);

  return <>{render(data, loading, error)}</>;
}

// Usage
<DataFetcher url="/api/users" render={(data, loading, error) => {
  if (loading) return <Spinner />;
  if (error) return <Error error={error} />;
  return <UserList users={data} />;
}} />
```

**Note:** Custom hooks are often cleaner than render props.

---

### Custom Hooks (preferred)

**When:** Sharing stateful logic

```typescript
// Extract logic into hook
function useDataFetcher<T>(url: string) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  useEffect(() => {
    fetch(url)
      .then((res) => res.json())
      .then(setData)
      .catch(setError)
      .finally(() => setLoading(false));
  }, [url]);

  return { data, loading, error };
}

// Usage
function UserList() {
  const { data, loading, error } = useDataFetcher<User[]>('/api/users');
  
  if (loading) return <Spinner />;
  if (error) return <Error error={error} />;
  return <ul>{data?.map(user => <li key={user.id}>{user.name}</li>)}</ul>;
}
```

## State Management

### Local State First

✅ **Start with useState:**
```typescript
function Counter() {
  const [count, setCount] = useState(0);
  return <button onClick={() => setCount(c => c + 1)}>{count}</button>;
}
```

### Lift State When Needed

```typescript
// When siblings need to share state, lift to common parent
function Parent() {
  const [count, setCount] = useState(0);
  return (
    <>
      <Counter value={count} onChange={setCount} />
      <Display value={count} />
    </>
  );
}
```

### Context for Global State

**When:** Many components need the same data

```typescript
// Define context
const ThemeContext = createContext<{ theme: 'light' | 'dark'; toggle: () => void }>(null!);

// Provider
function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setTheme] = useState<'light' | 'dark'>('light');
  
  const toggle = useCallback(() => {
    setTheme(t => t === 'light' ? 'dark' : 'light');
  }, []);
  
  return (
    <ThemeContext.Provider value={{ theme, toggle }}>
      {children}
    </ThemeContext.Provider>
  );
}

// Custom hook
function useTheme() {
  const context = useContext(ThemeContext);
  if (!context) throw new Error('useTheme must be used within ThemeProvider');
  return context;
}

// Usage
function Button() {
  const { theme, toggle } = useTheme();
  return <button className={theme} onClick={toggle}>Toggle</button>;
}
```

### External State Libraries

**When:** Complex state logic, global state with frequent updates

- **Zustand** (preferred for simplicity)
- **Redux Toolkit** (for complex apps)
- **Jotai/Recoil** (for atomic state)

```typescript
// Zustand example
import create from 'zustand';

interface UserStore {
  user: User | null;
  setUser: (user: User) => void;
  logout: () => void;
}

const useUserStore = create<UserStore>((set) => ({
  user: null,
  setUser: (user) => set({ user }),
  logout: () => set({ user: null }),
}));

// Usage
function Profile() {
  const user = useUserStore((state) => state.user);
  const logout = useUserStore((state) => state.logout);
  // ...
}
```

## Performance Optimization

### 1. Memoization

```typescript
// Memoize expensive computations
function DataTable({ data }: { data: Item[] }) {
  const sortedData = useMemo(
    () => data.sort((a, b) => a.name.localeCompare(b.name)),
    [data]
  );
  
  return <table>...</table>;
}

// Memoize callbacks
function Parent() {
  const [count, setCount] = useState(0);
  
  // Without useCallback, new function on every render
  const handleClick = useCallback(() => {
    setCount(c => c + 1);
  }, []);
  
  return <ExpensiveChild onClick={handleClick} />;
}

// Memoize components
const ExpensiveChild = React.memo(function ExpensiveChild({ onClick }) {
  // Only re-renders if onClick changes
  return <button onClick={onClick}>Click</button>;
});
```

**When to use:**
- ✅ Expensive computations
- ✅ Callbacks passed to memoized children
- ✅ Components that re-render frequently
- ❌ Premature optimization (measure first!)

---

### 2. Code Splitting

```typescript
// Lazy load heavy components
const HeavyChart = React.lazy(() => import('./HeavyChart'));

function Dashboard() {
  return (
    <Suspense fallback={<Spinner />}>
      <HeavyChart data={data} />
    </Suspense>
  );
}
```

---

### 3. Virtualization

```typescript
// For long lists
import { FixedSizeList } from 'react-window';

function VirtualList({ items }: { items: Item[] }) {
  return (
    <FixedSizeList
      height={600}
      itemCount={items.length}
      itemSize={50}
      width="100%"
    >
      {({ index, style }) => (
        <div style={style}>{items[index].name}</div>
      )}
    </FixedSizeList>
  );
}
```

## Anti-Patterns

### 1. Prop Drilling

❌ **Don't:**
```typescript
<App>
  <Header user={user} />
    <Nav user={user} />
      <UserMenu user={user} /> {/* Deeply nested */}
```

✅ **Do:**
```typescript
// Use Context
<UserProvider user={user}>
  <App>
    <Header />
      <Nav />
        <UserMenu /> {/* Gets user from context */}
</UserProvider>
```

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
