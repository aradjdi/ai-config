# Authentication & Authorization Patterns

## Overview
Common authentication and authorization patterns for web applications, with focus on JWT, OAuth2, session management, and security best practices.

## Authentication Patterns

### JWT (JSON Web Tokens)

#### Structure
```
header.payload.signature
```

```json
// Header
{
  "alg": "HS256",
  "typ": "JWT"
}

// Payload
{
  "sub": "user123",
  "name": "John Doe",
  "iat": 1625097600,
  "exp": 1625101200
}
```

#### Implementation
```typescript
import jwt from 'jsonwebtoken';

// Sign token
function createToken(userId: string): string {
  return jwt.sign(
    { 
      sub: userId,
      iat: Math.floor(Date.now() / 1000),
      exp: Math.floor(Date.now() / 1000) + (60 * 60) // 1 hour
    },
    process.env.JWT_SECRET!,
    { algorithm: 'HS256' }
  );
}

// Verify token
function verifyToken(token: string): JWTPayload {
  try {
    return jwt.verify(token, process.env.JWT_SECRET!) as JWTPayload;
  } catch (error) {
    throw new Error('Invalid token');
  }
}

// Middleware
function authenticateJWT(req: Request, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  
  if (!authHeader?.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing token' });
  }
  
  const token = authHeader.substring(7);
  
  try {
    const payload = verifyToken(token);
    req.user = payload;
    next();
  } catch (error) {
    return res.status(401).json({ error: 'Invalid token' });
  }
}
```

#### Refresh Tokens
```typescript
interface TokenPair {
  accessToken: string;
  refreshToken: string;
}

function createTokenPair(userId: string): TokenPair {
  const accessToken = jwt.sign(
    { sub: userId, type: 'access' },
    process.env.JWT_SECRET!,
    { expiresIn: '15m' }
  );
  
  const refreshToken = jwt.sign(
    { sub: userId, type: 'refresh' },
    process.env.REFRESH_SECRET!,
    { expiresIn: '7d' }
  );
  
  return { accessToken, refreshToken };
}

app.post('/api/token/refresh', async (req, res) => {
  const { refreshToken } = req.body;
  
  try {
    const payload = jwt.verify(refreshToken, process.env.REFRESH_SECRET!);
    
    if (payload.type !== 'refresh') {
      throw new Error('Invalid token type');
    }
    
    // Check if refresh token is revoked
    const isRevoked = await isTokenRevoked(refreshToken);
    if (isRevoked) {
      throw new Error('Token revoked');
    }
    
    // Issue new access token
    const newAccessToken = createToken(payload.sub);
    
    res.json({ accessToken: newAccessToken });
  } catch (error) {
    res.status(401).json({ error: 'Invalid refresh token' });
  }
});
```

### Session-Based Authentication

#### Server-Side Sessions
```typescript
import session from 'express-session';
import RedisStore from 'connect-redis';
import { createClient } from 'redis';

const redisClient = createClient({ url: process.env.REDIS_URL });
await redisClient.connect();

app.use(session({
  store: new RedisStore({ client: redisClient }),
  secret: process.env.SESSION_SECRET!,
  resave: false,
  saveUninitialized: false,
  cookie: {
    secure: true, // HTTPS only
    httpOnly: true, // No JavaScript access
    maxAge: 1000 * 60 * 60 * 24, // 24 hours
    sameSite: 'lax'
  }
}));

// Login
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  
  const user = await User.findByEmail(email);
  if (!user || !(await user.verifyPassword(password))) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  
  req.session.userId = user.id;
  req.session.email = user.email;
  
  res.json({ success: true });
});

// Logout
app.post('/api/logout', (req, res) => {
  req.session.destroy(err => {
    if (err) {
      return res.status(500).json({ error: 'Logout failed' });
    }
    res.json({ success: true });
  });
});

// Auth middleware
function requireAuth(req: Request, res: Response, next: NextFunction) {
  if (!req.session.userId) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  next();
}
```

### OAuth 2.0 / OpenID Connect

#### Authorization Code Flow
```typescript
import { Issuer, generators } from 'openid-client';

// Setup client
const issuer = await Issuer.discover('https://accounts.google.com');
const client = new issuer.Client({
  client_id: process.env.GOOGLE_CLIENT_ID!,
  client_secret: process.env.GOOGLE_CLIENT_SECRET!,
  redirect_uris: ['http://localhost:3000/callback'],
  response_types: ['code']
});

// Initiate login
app.get('/auth/google', (req, res) => {
  const code_verifier = generators.codeVerifier();
  const code_challenge = generators.codeChallenge(code_verifier);
  
  req.session.code_verifier = code_verifier;
  
  const url = client.authorizationUrl({
    scope: 'openid email profile',
    code_challenge,
    code_challenge_method: 'S256'
  });
  
  res.redirect(url);
});

// Handle callback
app.get('/callback', async (req, res) => {
  const params = client.callbackParams(req);
  const code_verifier = req.session.code_verifier;
  
  try {
    const tokenSet = await client.callback(
      'http://localhost:3000/callback',
      params,
      { code_verifier }
    );
    
    const userInfo = await client.userinfo(tokenSet.access_token!);
    
    // Create or update user
    const user = await User.findOrCreateFromOAuth(userInfo);
    
    // Create session
    req.session.userId = user.id;
    
    res.redirect('/dashboard');
  } catch (error) {
    res.status(401).json({ error: 'Authentication failed' });
  }
});
```

## Authorization Patterns

### Role-Based Access Control (RBAC)

```typescript
enum Role {
  ADMIN = 'admin',
  EDITOR = 'editor',
  VIEWER = 'viewer'
}

enum Permission {
  SEGMENT_READ = 'segment:read',
  SEGMENT_WRITE = 'segment:write',
  SEGMENT_DELETE = 'segment:delete',
  USER_MANAGE = 'user:manage'
}

const rolePermissions: Record<Role, Permission[]> = {
  [Role.ADMIN]: [
    Permission.SEGMENT_READ,
    Permission.SEGMENT_WRITE,
    Permission.SEGMENT_DELETE,
    Permission.USER_MANAGE
  ],
  [Role.EDITOR]: [
    Permission.SEGMENT_READ,
    Permission.SEGMENT_WRITE
  ],
  [Role.VIEWER]: [
    Permission.SEGMENT_READ
  ]
};

// Check permission
function hasPermission(user: User, permission: Permission): boolean {
  const permissions = rolePermissions[user.role] || [];
  return permissions.includes(permission);
}

// Middleware
function requirePermission(permission: Permission) {
  return (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Unauthorized' });
    }
    
    if (!hasPermission(req.user, permission)) {
      return res.status(403).json({ error: 'Forbidden' });
    }
    
    next();
  };
}

// Usage
app.delete(
  '/api/segments/:id',
  authenticateJWT,
  requirePermission(Permission.SEGMENT_DELETE),
  deleteSegmentHandler
);
```

### Attribute-Based Access Control (ABAC)

```typescript
interface AccessRule {
  resource: string;
  action: string;
  condition: (context: Context) => boolean;
}

interface Context {
  user: User;
  resource: any;
  environment: {
    time: Date;
    ip: string;
  };
}

const rules: AccessRule[] = [
  {
    resource: 'segment',
    action: 'delete',
    condition: (ctx) => {
      // Owner can delete
      if (ctx.resource.userId === ctx.user.id) return true;
      
      // Admin can delete
      if (ctx.user.role === Role.ADMIN) return true;
      
      return false;
    }
  },
  {
    resource: 'segment',
    action: 'read',
    condition: (ctx) => {
      // Public segments readable by all
      if (ctx.resource.isPublic) return true;
      
      // Owner can read
      if (ctx.resource.userId === ctx.user.id) return true;
      
      // Shared with user
      if (ctx.resource.sharedWith.includes(ctx.user.id)) return true;
      
      return false;
    }
  }
];

function checkAccess(
  user: User,
  resource: any,
  action: string,
  environment: any
): boolean {
  const rule = rules.find(
    r => r.resource === resource.type && r.action === action
  );
  
  if (!rule) return false;
  
  return rule.condition({ user, resource, environment });
}

// Middleware
app.get('/api/segments/:id', authenticateJWT, async (req, res) => {
  const segment = await Segment.findById(req.params.id);
  
  if (!segment) {
    return res.status(404).json({ error: 'Not found' });
  }
  
  const canAccess = checkAccess(
    req.user,
    { type: 'segment', ...segment },
    'read',
    { time: new Date(), ip: req.ip }
  );
  
  if (!canAccess) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  
  res.json(segment);
});
```

### Resource Ownership

```typescript
// Check ownership middleware
function requireOwnership(
  getResource: (req: Request) => Promise<any>
) {
  return async (req: Request, res: Response, next: NextFunction) => {
    const resource = await getResource(req);
    
    if (!resource) {
      return res.status(404).json({ error: 'Not found' });
    }
    
    if (resource.userId !== req.user.id && req.user.role !== Role.ADMIN) {
      return res.status(403).json({ error: 'Forbidden' });
    }
    
    req.resource = resource;
    next();
  };
}

// Usage
app.put(
  '/api/segments/:id',
  authenticateJWT,
  requireOwnership(req => Segment.findById(req.params.id)),
  updateSegmentHandler
);
```

## Security Best Practices

### Password Hashing

```typescript
import bcrypt from 'bcrypt';

const SALT_ROUNDS = 12;

// Hash password
async function hashPassword(password: string): Promise<string> {
  return bcrypt.hash(password, SALT_ROUNDS);
}

// Verify password
async function verifyPassword(
  password: string,
  hash: string
): Promise<boolean> {
  return bcrypt.compare(password, hash);
}

// User model
class User {
  async setPassword(password: string) {
    // Validate strength
    if (password.length < 12) {
      throw new Error('Password must be at least 12 characters');
    }
    
    this.passwordHash = await hashPassword(password);
  }
  
  async verifyPassword(password: string): Promise<boolean> {
    return verifyPassword(password, this.passwordHash);
  }
}
```

### Rate Limiting

```typescript
import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import { createClient } from 'redis';

const redisClient = createClient({ url: process.env.REDIS_URL });

// General API rate limit
const apiLimiter = rateLimit({
  store: new RedisStore({ client: redisClient }),
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per window
  message: 'Too many requests, please try again later'
});

// Stricter limit for auth endpoints
const authLimiter = rateLimit({
  store: new RedisStore({ client: redisClient, prefix: 'auth:' }),
  windowMs: 15 * 60 * 1000,
  max: 5,
  message: 'Too many login attempts, please try again later'
});

app.use('/api/', apiLimiter);
app.post('/api/login', authLimiter, loginHandler);
```

### CSRF Protection

```typescript
import csrf from 'csurf';
import cookieParser from 'cookie-parser';

app.use(cookieParser());
app.use(csrf({ cookie: true }));

// Send token to client
app.get('/api/csrf-token', (req, res) => {
  res.json({ csrfToken: req.csrfToken() });
});

// Client includes token in requests
// X-CSRF-Token header or _csrf field in body
```

### Secure Token Storage (Frontend)

```typescript
// ❌ Bad: LocalStorage (vulnerable to XSS)
localStorage.setItem('token', jwt);

// ✅ Good: HttpOnly cookie (set by backend)
// Backend:
res.cookie('token', jwt, {
  httpOnly: true,
  secure: true,
  sameSite: 'strict',
  maxAge: 3600000
});

// ✅ Alternative: Memory + refresh pattern
class AuthService {
  private accessToken: string | null = null;
  
  async login(email: string, password: string) {
    const { accessToken, refreshToken } = await api.post('/login', {
      email,
      password
    });
    
    this.accessToken = accessToken; // Keep in memory
    // refreshToken stored in HttpOnly cookie by server
  }
  
  getToken(): string | null {
    return this.accessToken;
  }
  
  async refreshToken() {
    const { accessToken } = await api.post('/token/refresh');
    this.accessToken = accessToken;
  }
}
```

## Frontend Patterns

### React Authentication Context

```typescript
interface AuthContextType {
  user: User | null;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  isAuthenticated: boolean;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  
  useEffect(() => {
    // Check if user is logged in on mount
    checkAuth();
  }, []);
  
  async function checkAuth() {
    try {
      const user = await api.get('/auth/me');
      setUser(user);
    } catch (error) {
      setUser(null);
    } finally {
      setLoading(false);
    }
  }
  
  async function login(email: string, password: string) {
    const user = await api.post('/auth/login', { email, password });
    setUser(user);
  }
  
  async function logout() {
    await api.post('/auth/logout');
    setUser(null);
  }
  
  if (loading) return <LoadingSpinner />;
  
  return (
    <AuthContext.Provider
      value={{
        user,
        login,
        logout,
        isAuthenticated: user !== null
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
}

// Protected route
function ProtectedRoute({ children }: { children: ReactNode }) {
  const { isAuthenticated } = useAuth();
  
  if (!isAuthenticated) {
    return <Navigate to="/login" />;
  }
  
  return <>{children}</>;
}
```

### API Client with Token Refresh

```typescript
class ApiClient {
  private baseURL = 'https://api.example.com';
  private isRefreshing = false;
  private refreshSubscribers: Array<(token: string) => void> = [];
  
  async request(url: string, options: RequestInit = {}) {
    try {
      return await this.fetchWithAuth(url, options);
    } catch (error) {
      if (error.status === 401) {
        // Token expired, try refresh
        return this.handleTokenExpired(url, options);
      }
      throw error;
    }
  }
  
  private async fetchWithAuth(url: string, options: RequestInit) {
    const token = authService.getToken();
    
    const response = await fetch(`${this.baseURL}${url}`, {
      ...options,
      credentials: 'include', // Include cookies
      headers: {
        ...options.headers,
        ...(token && { Authorization: `Bearer ${token}` })
      }
    });
    
    if (!response.ok) {
      throw { status: response.status, message: await response.text() };
    }
    
    return response.json();
  }
  
  private async handleTokenExpired(url: string, options: RequestInit) {
    if (!this.isRefreshing) {
      this.isRefreshing = true;
      
      try {
        await authService.refreshToken();
        this.isRefreshing = false;
        this.notifySubscribers();
        
        return this.fetchWithAuth(url, options);
      } catch (error) {
        this.isRefreshing = false;
        // Refresh failed, redirect to login
        window.location.href = '/login';
        throw error;
      }
    } else {
      // Wait for refresh to complete
      return new Promise((resolve) => {
        this.refreshSubscribers.push(() => {
          resolve(this.fetchWithAuth(url, options));
        });
      });
    }
  }
  
  private notifySubscribers() {
    this.refreshSubscribers.forEach(callback => callback(authService.getToken()!));
    this.refreshSubscribers = [];
  }
}
```

## Common Vulnerabilities

### Insecure Direct Object Reference (IDOR)

```typescript
// ❌ Vulnerable
app.get('/api/segments/:id', async (req, res) => {
  const segment = await Segment.findById(req.params.id);
  res.json(segment); // Anyone can access any segment!
});

// ✅ Secure
app.get('/api/segments/:id', authenticateJWT, async (req, res) => {
  const segment = await Segment.findById(req.params.id);
  
  if (!segment) {
    return res.status(404).json({ error: 'Not found' });
  }
  
  if (segment.userId !== req.user.id) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  
  res.json(segment);
});
```

### Session Fixation

```typescript
// ✅ Regenerate session ID after login
app.post('/api/login', async (req, res) => {
  const user = await authenticate(req.body);
  
  // Regenerate session
  req.session.regenerate((err) => {
    if (err) return res.status(500).json({ error: 'Login failed' });
    
    req.session.userId = user.id;
    res.json({ success: true });
  });
});
```

## Testing

```typescript
describe('Authentication', () => {
  it('should authenticate with valid credentials', async () => {
    const response = await request(app)
      .post('/api/login')
      .send({ email: 'test@example.com', password: 'password123' });
    
    expect(response.status).toBe(200);
    expect(response.body).toHaveProperty('token');
  });
  
  it('should reject invalid credentials', async () => {
    const response = await request(app)
      .post('/api/login')
      .send({ email: 'test@example.com', password: 'wrong' });
    
    expect(response.status).toBe(401);
  });
  
  it('should require authentication for protected routes', async () => {
    const response = await request(app)
      .get('/api/segments');
    
    expect(response.status).toBe(401);
  });
  
  it('should enforce authorization', async () => {
    const token = createToken('user1');
    const segment = await createSegment({ userId: 'user2' });
    
    const response = await request(app)
      .delete(`/api/segments/${segment.id}`)
      .set('Authorization', `Bearer ${token}`);
    
    expect(response.status).toBe(403);
  });
});
```

## References
- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8725)
- [OAuth 2.0 Security Best Practices](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-security-topics)
