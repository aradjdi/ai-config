# Frontend Principles

React, TypeScript, and modern frontend best practices.

## Core Principles

### 1. User Experience First

**Everything serves the user.**

- Fast load times
- Responsive interactions
- Accessible to all users
- Works offline (when possible)
- Clear error messages

**Metrics:**
- Time to Interactive (TTI) < 3s
- First Contentful Paint (FCP) < 1.5s
- Cumulative Layout Shift (CLS) < 0.1
- Lighthouse score > 90

---

### 2. Progressive Enhancement

**Start with HTML, enhance with JavaScript.**

**Layers:**
1. Content (HTML) - works without JS
2. Styling (CSS) - enhances appearance
3. Behavior (JS) - adds interactivity

**Benefits:**
- Works with slow connections
- Resilient to JS errors
- Better SEO
- Accessible

---

### 3. Performance Budget

**Fast is a feature.**

**Budgets:**
- Bundle size < 200KB (gzipped)
- Load time < 3s (3G network)
- Time to Interactive < 5s
- No page should take > 1s to render

**Techniques:**
- Code splitting
- Lazy loading
- Tree shaking
- Image optimization
- CDN for static assets

---

### 4. Accessibility is Not Optional

**Design for everyone.**

**Requirements:**
- ✅ Keyboard navigation
- ✅ Screen reader support
- ✅ ARIA labels
- ✅ Sufficient color contrast
- ✅ Focus indicators
- ✅ Error messages clear

**Tools:**
- axe DevTools
- Lighthouse
- NVDA/JAWS testing

---

### 5. Component-Driven Development

**Build small, compose big.**

**Good components:**
- Single responsibility
- Reusable
- Well-named
- Documented (Storybook)
- Tested

**Example:**
```tsx
// ✅ Small, focused components
<UserProfile>
  <Avatar src={user.avatar} />
  <UserName>{user.name}</UserName>
  <UserBio>{user.bio}</UserBio>
</UserProfile>

// ❌ God component
<User data={everything} />
```

---

## React Best Practices

### Component Structure

```tsx
// 1. Imports (external, internal, types, styles)
import { useState, useEffect } from 'react';
import { Button } from '@/components';
import type { User } from './types';
import styles from './UserCard.module.css';

// 2. Types
interface UserCardProps {
  user: User;
  onEdit: (id: string) => void;
}

// 3. Component
export function UserCard({ user, onEdit }: UserCardProps) {
  // a. Hooks (state, effects, context)
  const [isEditing, setIsEditing] = useState(false);
  
  useEffect(() => {
    // Effect logic
  }, []);
  
  // b. Event handlers
  const handleEdit = () => {
    setIsEditing(true);
    onEdit(user.id);
  };
  
  // c. Render helpers
  const renderActions = () => (
    <Button onClick={handleEdit}>Edit</Button>
  );
  
  // d. Main render
  return (
    <div className={styles.card}>
      <h2>{user.name}</h2>
      {renderActions()}
    </div>
  );
}
```

---

### State Management

**Choose based on complexity:**

1. **Local state (useState)** - Component-only
2. **Lifted state** - Share between nearby components
3. **Context** - Share across component tree
4. **Global state (Zustand/Redux)** - Complex app state

**Rules:**
- Start with local state
- Lift only when needed
- Context for theme, auth, i18n
- Global state for complex apps

---

### Hooks Rules

**1. Only call at top level**
```tsx
// ❌ Don't do this
if (condition) {
  useEffect(() => {}, []);
}

// ✅ Do this
useEffect(() => {
  if (condition) {
    // Effect logic
  }
}, [condition]);
```

**2. Custom hooks for reusable logic**
```tsx
// ✅ Custom hook
function useUser(userId: string) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  
  useEffect(() => {
    fetchUser(userId).then(setUser).finally(() => setLoading(false));
  }, [userId]);
  
  return { user, loading };
}
```

**3. Memoize expensive computations**
```tsx
const sortedUsers = useMemo(
  () => users.sort((a, b) => a.name.localeCompare(b.name)),
  [users]
);
```

---

### Performance Optimization

**1. Avoid unnecessary re-renders**
```tsx
// ✅ Memoize components
const UserCard = memo(({ user }: { user: User }) => {
  return <div>{user.name}</div>;
});

// ✅ Memoize callbacks
const handleClick = useCallback(() => {
  doSomething(id);
}, [id]);
```

**2. Virtualize long lists**
```tsx
import { VirtualList } from 'react-window';

<VirtualList
  height={600}
  itemCount={users.length}
  itemSize={50}
>
  {({ index, style }) => (
    <UserCard user={users[index]} style={style} />
  )}
</VirtualList>
```

**3. Code split routes**
```tsx
const Dashboard = lazy(() => import('./Dashboard'));

<Suspense fallback={<Spinner />}>
  <Dashboard />
</Suspense>
```

---

## TypeScript Best Practices

### Type Everything

```tsx
// ✅ Props interface
interface ButtonProps {
  variant: 'primary' | 'secondary';
  onClick: () => void;
  children: React.ReactNode;
}

// ✅ API response types
interface UserResponse {
  data: User;
  error?: string;
}

// ✅ Event handlers
const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
  setValue(e.target.value);
};
```

---

### Avoid `any`

```tsx
// ❌ Loses type safety
const data: any = await fetch();

// ✅ Type the response
interface ApiResponse {
  users: User[];
}
const data: ApiResponse = await fetch();
```

---

### Use Utility Types

```tsx
// Pick subset of properties
type UserPreview = Pick<User, 'id' | 'name' | 'avatar'>;

// Make all properties optional
type PartialUser = Partial<User>;

// Make all properties readonly
type ImmutableUser = Readonly<User>;

// Extract prop types
type ButtonVariant = ComponentProps<typeof Button>['variant'];
```

---

## Styling Best Practices

### CSS Modules (Preferred)

```tsx
// UserCard.module.css
.card {
  padding: 1rem;
  border-radius: 8px;
}

// UserCard.tsx
import styles from './UserCard.module.css';

<div className={styles.card}>...</div>
```

**Pros:**
- Scoped by default
- Type-safe with TypeScript
- No runtime cost
- Familiar CSS syntax

---

### CSS-in-JS (When Needed)

```tsx
// Use for dynamic styles
const Button = styled.button<{ $primary?: boolean }>`
  background: ${props => props.$primary ? 'blue' : 'gray'};
  padding: 0.5rem 1rem;
`;
```

**Use when:**
- Styles depend on props
- Theme switching
- Complex dynamic styles

---

### Utility Classes (Tailwind)

```tsx
<div className="flex items-center gap-4 p-4 rounded-lg">
  <Avatar />
  <UserName />
</div>
```

**Pros:**
- Fast development
- Consistent design system
- Small bundle with purging

**Cons:**
- Verbose HTML
- Learning curve

---

## Testing Best Practices

### Test User Behavior, Not Implementation

```tsx
// ✅ Test what user sees/does
test('shows error when login fails', async () => {
  render(<LoginForm />);
  
  fireEvent.change(screen.getByLabelText('Email'), {
    target: { value: 'test@example.com' }
  });
  fireEvent.click(screen.getByRole('button', { name: 'Login' }));
  
  expect(await screen.findByText('Invalid credentials')).toBeInTheDocument();
});

// ❌ Don't test implementation
test('calls setState', () => {
  const { result } = renderHook(() => useState());
  // Testing React internals
});
```

---

### Testing Pyramid

1. **Unit tests (70%)** - Pure functions, hooks
2. **Integration tests (20%)** - Component interactions
3. **E2E tests (10%)** - Critical user flows

---

## Error Handling

### Error Boundaries

```tsx
class ErrorBoundary extends Component<Props, State> {
  state = { hasError: false };
  
  static getDerivedStateFromError(error: Error) {
    return { hasError: true };
  }
  
  componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    logError(error, errorInfo);
  }
  
  render() {
    if (this.state.hasError) {
      return <ErrorFallback />;
    }
    return this.props.children;
  }
}
```

---

### Async Error Handling

```tsx
function useUser(id: string) {
  const [state, setState] = useState<{
    data: User | null;
    error: Error | null;
    loading: boolean;
  }>({ data: null, error: null, loading: true });
  
  useEffect(() => {
    fetchUser(id)
      .then(data => setState({ data, error: null, loading: false }))
      .catch(error => setState({ data: null, error, loading: false }));
  }, [id]);
  
  return state;
}
```

---

## Micro-Frontend Patterns

See [knowledge/micro-frontends.md](../knowledge/micro-frontends.md) for detailed guide.

**Key principles:**
- Independent deployment
- Technology agnostic
- Shared design system
- Clear communication contracts

---

## Security

### XSS Prevention

```tsx
// ✅ React escapes by default
<div>{userInput}</div>

// ⚠️ Be careful with dangerouslySetInnerHTML
<div dangerouslySetInnerHTML={{ __html: sanitize(html) }} />

// ❌ Never trust user input directly
<div dangerouslySetInnerHTML={{ __html: userInput }} />
```

---

### CSRF Protection

```tsx
// Always include CSRF token
const response = await fetch('/api/user', {
  method: 'POST',
  headers: {
    'X-CSRF-Token': csrfToken,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify(data),
});
```

---

## Accessibility Checklist

- [ ] All interactive elements keyboard accessible
- [ ] Focus indicators visible
- [ ] Images have alt text
- [ ] Form inputs have labels
- [ ] Error messages announced to screen readers
- [ ] Color contrast ≥ 4.5:1
- [ ] Headings use semantic tags (h1-h6)
- [ ] Lists use ul/ol tags
- [ ] Buttons use button tag (not div)
- [ ] Links use anchor tag

---

## Performance Checklist

- [ ] Bundle size < 200KB (gzipped)
- [ ] Images optimized (WebP, lazy loading)
- [ ] Fonts subset and preloaded
- [ ] Code split by route
- [ ] Lazy load below-fold content
- [ ] Cache API responses
- [ ] Debounce expensive operations
- [ ] Virtualize long lists
- [ ] Memoize expensive computations
- [ ] Use production build

---

**See Also:**
- [knowledge/react.md](../knowledge/react.md) - Detailed React patterns
- [knowledge/typescript.md](../knowledge/typescript.md) - TypeScript utilities
- [knowledge/micro-frontends.md](../knowledge/micro-frontends.md) - MFE architecture

**Last Updated:** 2026-07-14
