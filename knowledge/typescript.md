# TypeScript Knowledge Base

## Overview

TypeScript patterns, type system usage, and best practices.

## Key Principles

1. **Strict Mode Always** - Enable all strict checks
2. **Type Inference** - Let TypeScript infer when possible
3. **Explicit Public APIs** - Type all function signatures
4. **Avoid `any`** - Use `unknown` or proper types
5. **Type Safety** - Compiler should catch bugs

## Type System Patterns

### Basic Types

Primitives: `string`, `number`, `boolean`, `null`, `undefined`
Arrays: `type[]` or `Array<type>`
Tuples: `[type1, type2]`
Objects: `{ key: type }`
Functions: `(param: type) => returnType`

### Interfaces vs Types

**Use interfaces for object shapes:**
Interfaces can be extended and merged, provide better error messages.

**Use types for unions, intersections, utilities:**
Types are more flexible for complex type operations.

**Both work for objects, prefer interfaces** (better error messages, extensible).

---

### Generics

**Function generics:** Allow functions to work with any type while preserving type information.

**Constrained generics:** Use `extends` to limit allowed types (e.g., `K extends keyof T`).

**Generic interfaces:** Create reusable type definitions with type parameters.

**Default generic parameters:** Provide fallback types with `T = DefaultType`.

---

### Utility Types

**Partial<T>** - Make all properties optional
**Required<T>** - Make all properties required
**Pick<T, K>** - Select specific properties
**Omit<T, K>** - Exclude specific properties
**Record<K, T>** - Create object type with specific keys
**Readonly<T>** - Make all properties immutable
**ReturnType<T>** - Extract function return type
**Parameters<T>** - Extract function parameter types

---

### Union Types

Combine multiple types with `|`. TypeScript narrows types based on checks.

**Discriminated unions:** Use a common property (discriminant) to distinguish union members.

---

### Type Guards

**typeof guard:** Narrow primitive types (`typeof value === 'string'`)

**instanceof guard:** Narrow class instances (`value instanceof ClassName`)

**Custom type guard:** Define predicate functions with `value is Type` return type.

**in operator:** Check property existence (`'property' in object`)
    console.log(value.name); // TypeScript knows value is User
  }
}
```

---

### Type Assertions

**Use sparingly:**
```typescript
// When you know more than TypeScript
const input = document.getElementById('input') as HTMLInputElement;
input.value = 'text';

// Prefer type guards when possible
const input = document.getElementById('input');
if (input instanceof HTMLInputElement) {
  input.value = 'text';
}
```

**Non-null assertion (!):**
```typescript
// When you know value is not null
const user = users.find(u => u.id === '1')!;

// Prefer optional chaining
const name = users.find(u => u.id === '1')?.name;
```

---

### `unknown` vs `any`

❌ **Don't use `any`:**
```typescript
function process(data: any) {
  data.anything(); // No type checking!
}
```

✅ **Use `unknown`:**
```typescript
function process(data: unknown) {
  // Must narrow type first
  if (typeof data === 'string') {
    console.log(data.toUpperCase());
  }
}
```

## Advanced Patterns

### Mapped Types

```typescript
// Make all properties optional and nullable
type Nullable<T> = {
  [K in keyof T]: T[K] | null;
};

interface User {
  id: string;
  name: string;
}

type NullableUser = Nullable<User>;
// { id: string | null; name: string | null; }
```

**Conditional property:**
```typescript
type OptionalByKey<T, K extends keyof T> = Omit<T, K> & Partial<Pick<T, K>>;

type UserWithOptionalEmail = OptionalByKey<User, 'email'>;
// { id: string; name: string; email?: string; }
```

---

### Template Literal Types

```typescript
type Color = 'red' | 'green' | 'blue';
type Shade = 'light' | 'dark';

type ColorShade = `${Shade}-${Color}`;
// 'light-red' | 'light-green' | 'light-blue' | 'dark-red' | ...
```

**Event names:**
```typescript
type EventName = 'click' | 'focus' | 'blur';
type EventHandler = `on${Capitalize<EventName>}`;
// 'onClick' | 'onFocus' | 'onBlur'
```

---

### Conditional Types

```typescript
type IsString<T> = T extends string ? true : false;

type A = IsString<string>; // true
type B = IsString<number>; // false
```

**Extract specific types:**
```typescript
type ExtractStrings<T> = T extends string ? T : never;

type Result = ExtractStrings<string | number | boolean>;
// string
```

---

### Recursive Types

```typescript
type JSONValue =
  | string
  | number
  | boolean
  | null
  | JSONValue[]
  | { [key: string]: JSONValue };

const data: JSONValue = {
  name: "Ahmed",
  age: 30,
  hobbies: ["coding", "reading"],
  address: {
    city: "Paris",
    zip: 75001,
  },
};
```

## Best Practices

### 1. Enable Strict Mode

```json
// tsconfig.json
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true
  }
}
```

### 2. Type Function Signatures

✅ **Do:**
```typescript
function getUser(id: string): Promise<User | null> {
  return db.users.findOne(id);
}
```

❌ **Don't:**
```typescript
function getUser(id) { // Implicit any
  return db.users.findOne(id);
}
```

### 3. Use Const Assertions

```typescript
const config = {
  apiUrl: 'https://api.example.com',
  timeout: 5000,
} as const;

// config.apiUrl = '...'; // Error! Readonly
// typeof config.apiUrl is 'https://api.example.com' (literal type)
```

### 4. Avoid Type Assertions

✅ **Prefer type guards:**
```typescript
if (typeof value === 'string') {
  // TypeScript knows value is string
}
```

❌ **Avoid assertions:**
```typescript
const value = unknownValue as string; // Unsafe!
```

### 5. Use Discriminated Unions

```typescript
type Action =
  | { type: 'SET_USER'; user: User }
  | { type: 'LOGOUT' }
  | { type: 'UPDATE_EMAIL'; email: string };

function reducer(state: State, action: Action) {
  switch (action.type) {
    case 'SET_USER':
      return { ...state, user: action.user }; // action.user exists
    case 'LOGOUT':
      return { ...state, user: null };
    case 'UPDATE_EMAIL':
      return { ...state, email: action.email }; // action.email exists
  }
}
```

## Common Pitfalls

### 1. Index Signature Assumptions

❌ **Problem:**
```typescript
interface Users {
  [key: string]: User;
}

const users: Users = {};
const user = users['nonexistent']; // Type is User, but runtime is undefined!
```

✅ **Solution:**
```typescript
// Enable noUncheckedIndexedAccess
const user = users['nonexistent']; // Type is User | undefined
```

---

### 2. Widening

❌ **Problem:**
```typescript
let status = 'active'; // Type is string (too wide)
```

✅ **Solution:**
```typescript
let status: 'active' | 'inactive' = 'active'; // Explicit type
// or
const status = 'active'; // Type is 'active' (literal)
```

---

### 3. Implicit any in Callbacks

❌ **Problem:**
```typescript
[1, 2, 3].map(item => item.toFixed(2)); // item is any if context is unclear
```

✅ **Solution:**
```typescript
const numbers: number[] = [1, 2, 3];
numbers.map(item => item.toFixed(2)); // item is number
```

## Testing Types

```typescript
// Use type assertions in tests
type AssertEqual<T, U> = T extends U ? (U extends T ? true : false) : false;

type Test1 = AssertEqual<Partial<User>, { id?: string; name?: string }>; // true
type Test2 = AssertEqual<string, number>; // false
```

## References

- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- [TypeScript Deep Dive](https://basarat.gitbook.io/typescript/)
- [Type Challenges](https://github.com/type-challenges/type-challenges)
