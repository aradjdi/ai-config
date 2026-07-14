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

```typescript
// Primitives
const name: string = "Ahmed";
const age: number = 30;
const active: boolean = true;

// Arrays
const numbers: number[] = [1, 2, 3];
const strings: Array<string> = ["a", "b"];

// Tuples
const tuple: [string, number] = ["Ahmed", 30];

// Objects
const user: { name: string; age: number } = {
  name: "Ahmed",
  age: 30,
};

// Functions
const add = (a: number, b: number): number => a + b;
```

### Interfaces vs Types

**Use interfaces for object shapes:**
```typescript
interface User {
  id: string;
  name: string;
  email: string;
}

// Can be extended
interface Employee extends User {
  department: string;
}
```

**Use types for unions, intersections, utilities:**
```typescript
type Status = 'active' | 'inactive' | 'pending';
type ID = string | number;
type Result<T> = { success: true; data: T } | { success: false; error: string };
```

**Both work for objects, prefer interfaces** (better error messages, extensible).

---

### Generics

**Function generics:**
```typescript
function identity<T>(value: T): T {
  return value;
}

const num = identity(42); // T inferred as number
const str = identity("hello"); // T inferred as string
```

**Constrained generics:**
```typescript
function getProperty<T, K extends keyof T>(obj: T, key: K): T[K] {
  return obj[key];
}

const user = { name: "Ahmed", age: 30 };
const name = getProperty(user, "name"); // string
// getProperty(user, "invalid"); // Error!
```

**Generic interfaces:**
```typescript
interface Response<T> {
  data: T;
  status: number;
  message: string;
}

const userResponse: Response<User> = {
  data: { id: "1", name: "Ahmed", email: "..." },
  status: 200,
  message: "Success",
};
```

**Default generic parameters:**
```typescript
interface APIResponse<T = unknown> {
  data: T;
  status: number;
}

// Uses default
const response: APIResponse = { data: {}, status: 200 };

// Explicit type
const userResponse: APIResponse<User> = { data: user, status: 200 };
```

---

### Utility Types

**Partial - Make all properties optional:**
```typescript
interface User {
  id: string;
  name: string;
  email: string;
}

function updateUser(id: string, updates: Partial<User>) {
  // Can update any subset of properties
}

updateUser("1", { name: "New Name" }); // OK
```

**Required - Make all properties required:**
```typescript
interface Config {
  host?: string;
  port?: number;
}

const config: Required<Config> = {
  host: "localhost", // Must provide
  port: 3000, // Must provide
};
```

**Pick - Select specific properties:**
```typescript
interface User {
  id: string;
  name: string;
  email: string;
  password: string;
}

type PublicUser = Pick<User, 'id' | 'name' | 'email'>;
// { id: string; name: string; email: string; }
```

**Omit - Exclude specific properties:**
```typescript
type UserWithoutPassword = Omit<User, 'password'>;
// { id: string; name: string; email: string; }
```

**Record - Create object type with keys:**
```typescript
type Roles = 'admin' | 'user' | 'guest';
type Permissions = Record<Roles, string[]>;

const permissions: Permissions = {
  admin: ['read', 'write', 'delete'],
  user: ['read', 'write'],
  guest: ['read'],
};
```

**Readonly - Make immutable:**
```typescript
interface Config {
  apiUrl: string;
  timeout: number;
}

const config: Readonly<Config> = {
  apiUrl: "https://api.example.com",
  timeout: 5000,
};

// config.apiUrl = "..."; // Error!
```

**ReturnType - Extract function return type:**
```typescript
function getUser() {
  return { id: "1", name: "Ahmed" };
}

type User = ReturnType<typeof getUser>;
// { id: string; name: string; }
```

**Parameters - Extract function parameters:**
```typescript
function createUser(name: string, age: number) {
  return { name, age };
}

type CreateUserParams = Parameters<typeof createUser>;
// [string, number]
```

---

### Union Types

```typescript
type Status = 'loading' | 'success' | 'error';

function handleStatus(status: Status) {
  if (status === 'loading') {
    // TypeScript knows status is 'loading'
  }
}
```

**Discriminated unions:**
```typescript
type Result<T> =
  | { success: true; data: T }
  | { success: false; error: string };

function handleResult<T>(result: Result<T>) {
  if (result.success) {
    // TypeScript knows result.data exists
    console.log(result.data);
  } else {
    // TypeScript knows result.error exists
    console.log(result.error);
  }
}
```

---

### Type Guards

**typeof guard:**
```typescript
function print(value: string | number) {
  if (typeof value === 'string') {
    console.log(value.toUpperCase()); // string methods
  } else {
    console.log(value.toFixed(2)); // number methods
  }
}
```

**instanceof guard:**
```typescript
class Dog {
  bark() {}
}
class Cat {
  meow() {}
}

function speak(animal: Dog | Cat) {
  if (animal instanceof Dog) {
    animal.bark();
  } else {
    animal.meow();
  }
}
```

**Custom type guard:**
```typescript
interface User {
  id: string;
  name: string;
}

function isUser(value: unknown): value is User {
  return (
    typeof value === 'object' &&
    value !== null &&
    'id' in value &&
    'name' in value
  );
}

function process(value: unknown) {
  if (isUser(value)) {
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
