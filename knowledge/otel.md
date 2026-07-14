# OpenTelemetry (OTel) Knowledge Base

Observability framework for cloud-native software - traces, metrics, and logs.

## What is OpenTelemetry?

**Vendor-neutral** observability framework that provides:
- **Traces** - Request flow through distributed system
- **Metrics** - Numerical measurements (counters, gauges, histograms)
- **Logs** - Structured event records

**Why OpenTelemetry?**
- ✅ Vendor-neutral (not locked to Datadog, New Relic, etc.)
- ✅ Auto-instrumentation for common frameworks
- ✅ Correlate traces, metrics, and logs
- ✅ Industry standard (CNCF project)

---

## Three Pillars of Observability

### 1. Traces (Distributed Tracing)

**Shows request flow across services.**

```
User Request
    │
    ▼
Frontend (Span 1) ─────┐
    │                  │
    ▼                  │
API Gateway (Span 2)   │ Trace
    │                  │
    ├─► Auth (Span 3)  │
    │                  │
    └─► DB (Span 4) ───┘
```

**Key Concepts:**
- **Trace** - Complete request journey
- **Span** - Single operation (with start/end time)
- **Context** - Propagates trace ID across services

**Example Span:**
```json
{
  "traceId": "abc123...",
  "spanId": "def456...",
  "parentSpanId": "ghi789...",
  "name": "GET /api/users",
  "kind": "SERVER",
  "startTime": "2026-07-14T10:00:00Z",
  "endTime": "2026-07-14T10:00:00.150Z",
  "attributes": {
    "http.method": "GET",
    "http.url": "/api/users",
    "http.status_code": 200
  }
}
```

---

### 2. Metrics (Measurements)

**Numerical data over time.**

**Types:**
- **Counter** - Cumulative value (requests, errors)
- **Gauge** - Point-in-time value (memory, active connections)
- **Histogram** - Distribution (request duration)

**Example Metrics:**
```
http_requests_total{method="GET", status="200"} 1543
http_request_duration_seconds_bucket{le="0.1"} 987
http_request_duration_seconds_bucket{le="0.5"} 1432
memory_usage_bytes 134217728
```

---

### 3. Logs (Structured Events)

**Timestamped records of events.**

**Structured Logging:**
```json
{
  "timestamp": "2026-07-14T10:00:00Z",
  "level": "ERROR",
  "message": "Failed to fetch user",
  "traceId": "abc123...",
  "spanId": "def456...",
  "service": "api-gateway",
  "userId": "user-123",
  "error": "User not found"
}
```

**Key: Include trace/span IDs to correlate with traces.**

---

## Setup: Node.js / TypeScript

### 1. Install Dependencies

```bash
npm install @opentelemetry/sdk-node \
  @opentelemetry/auto-instrumentations-node \
  @opentelemetry/exporter-trace-otlp-http \
  @opentelemetry/exporter-metrics-otlp-http
```

---

### 2. Initialize Tracing

```typescript
// tracing.ts
import { NodeSDK } from '@opentelemetry/sdk-node';
import { getNodeAutoInstrumentations } from '@opentelemetry/auto-instrumentations-node';
import { OTLPTraceExporter } from '@opentelemetry/exporter-trace-otlp-http';
import { Resource } from '@opentelemetry/resources';
import { SemanticResourceAttributes } from '@opentelemetry/semantic-conventions';

const sdk = new NodeSDK({
  resource: new Resource({
    [SemanticResourceAttributes.SERVICE_NAME]: 'my-service',
    [SemanticResourceAttributes.SERVICE_VERSION]: '1.0.0',
  }),
  traceExporter: new OTLPTraceExporter({
    url: 'http://localhost:4318/v1/traces', // Or your collector URL
  }),
  instrumentations: [getNodeAutoInstrumentations()],
});

sdk.start();

process.on('SIGTERM', () => {
  sdk.shutdown()
    .then(() => console.log('Tracing terminated'))
    .catch((error) => console.error('Error terminating tracing', error))
    .finally(() => process.exit(0));
});
```

---

### 3. Start App with Tracing

```typescript
// index.ts
import './tracing'; // Import FIRST
import express from 'express';

const app = express();

app.get('/api/users', async (req, res) => {
  // Automatically traced!
  const users = await fetchUsers();
  res.json(users);
});

app.listen(3000);
```

**Important:** Import tracing BEFORE any other code.

---

### 4. Manual Instrumentation

```typescript
import { trace } from '@opentelemetry/api';

const tracer = trace.getTracer('my-service');

async function fetchUsers() {
  const span = tracer.startSpan('fetchUsers');
  
  try {
    span.setAttribute('db.system', 'postgresql');
    span.setAttribute('db.operation', 'SELECT');
    
    const users = await db.query('SELECT * FROM users');
    
    span.setAttribute('db.rows_returned', users.length);
    
    return users;
  } catch (error) {
    span.recordException(error);
    span.setStatus({ code: SpanStatusCode.ERROR });
    throw error;
  } finally {
    span.end();
  }
}
```

---

### 5. Custom Metrics

```typescript
import { metrics } from '@opentelemetry/api';

const meter = metrics.getMeter('my-service');

// Counter
const requestCounter = meter.createCounter('http_requests_total', {
  description: 'Total HTTP requests',
});

app.use((req, res, next) => {
  requestCounter.add(1, {
    method: req.method,
    route: req.route?.path || req.path,
    status: res.statusCode,
  });
  next();
});

// Histogram
const requestDuration = meter.createHistogram('http_request_duration_seconds');

app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = (Date.now() - start) / 1000;
    requestDuration.record(duration, {
      method: req.method,
      route: req.route?.path,
    });
  });
  next();
});
```

---

### 6. Structured Logging

```typescript
import pino from 'pino';
import { trace } from '@opentelemetry/api';

const logger = pino();

function log(message: string, data: any = {}) {
  const span = trace.getActiveSpan();
  const traceId = span?.spanContext().traceId;
  const spanId = span?.spanContext().spanId;
  
  logger.info({
    ...data,
    traceId,
    spanId,
    message,
  });
}

// Usage
log('User created', { userId: user.id });
```

---

## Collectors and Backends

### OpenTelemetry Collector

**Receives, processes, and exports telemetry data.**

```yaml
# otel-collector-config.yaml
receivers:
  otlp:
    protocols:
      http:
        endpoint: 0.0.0.0:4318
      grpc:
        endpoint: 0.0.0.0:4317

processors:
  batch:
    timeout: 1s
    send_batch_size: 1024

exporters:
  otlp/jaeger:
    endpoint: jaeger:4317
    tls:
      insecure: true
  prometheus:
    endpoint: 0.0.0.0:9090

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [otlp/jaeger]
    metrics:
      receivers: [otlp]
      processors: [batch]
      exporters: [prometheus]
```

**Run with Docker:**
```bash
docker run -p 4318:4318 -p 4317:4317 \
  -v $(pwd)/otel-collector-config.yaml:/etc/otel-collector-config.yaml \
  otel/opentelemetry-collector:latest \
  --config=/etc/otel-collector-config.yaml
```

---

### Visualization Backends

**Traces:**
- **Jaeger** - Open source, UI for traces
- **Tempo** - Grafana's tracing backend
- **Zipkin** - Older, but widely used

**Metrics:**
- **Prometheus** - Time-series database
- **Grafana** - Visualization

**Logs:**
- **Loki** - Log aggregation (pairs with Grafana)
- **Elasticsearch** - Search and analytics

**All-in-one:**
- **Grafana Cloud** - Traces + Metrics + Logs
- **Datadog** - Commercial APM
- **New Relic** - Commercial APM
- **Honeycomb** - Commercial observability

---

## Best Practices

### 1. Sampling

**Don't trace everything in production (too expensive).**

```typescript
import { TraceIdRatioBasedSampler } from '@opentelemetry/sdk-trace-base';

const sdk = new NodeSDK({
  sampler: new TraceIdRatioBasedSampler(0.1), // Sample 10%
});
```

**Sampling Strategies:**
- **Always sample** - Development
- **Rate-based** - Sample X% of requests
- **Tail-based** - Sample only slow/error requests

---

### 2. Span Naming

**Good:**
```typescript
tracer.startSpan('GET /api/users');
tracer.startSpan('db.query');
tracer.startSpan('redis.get');
```

**Bad:**
```typescript
tracer.startSpan('GET /api/users/123'); // Don't include IDs
tracer.startSpan('operation'); // Too vague
```

---

### 3. Attributes (Tags)

**Use semantic conventions:**

```typescript
span.setAttribute('http.method', 'GET');
span.setAttribute('http.url', '/api/users');
span.setAttribute('http.status_code', 200);
span.setAttribute('db.system', 'postgresql');
span.setAttribute('db.operation', 'SELECT');
span.setAttribute('user.id', '123'); // Custom
```

**See:** [OpenTelemetry Semantic Conventions](https://opentelemetry.io/docs/reference/specification/trace/semantic_conventions/)

---

### 4. Error Handling

```typescript
try {
  await riskyOperation();
} catch (error) {
  span.recordException(error); // Records stack trace
  span.setStatus({
    code: SpanStatusCode.ERROR,
    message: error.message,
  });
  throw error;
}
```

---

### 5. Context Propagation

**Automatically propagated by auto-instrumentation, but for custom code:**

```typescript
import { context, trace } from '@opentelemetry/api';

async function parentFunction() {
  const span = tracer.startSpan('parent');
  
  await context.with(trace.setSpan(context.active(), span), async () => {
    await childFunction(); // Automatically inherits context
  });
  
  span.end();
}

async function childFunction() {
  const span = tracer.startSpan('child');
  // Automatically linked to parent
  span.end();
}
```

---

## Common Patterns

### 1. Database Tracing

```typescript
import { trace } from '@opentelemetry/api';

async function queryDatabase(sql: string, params: any[]) {
  const span = tracer.startSpan('db.query', {
    attributes: {
      'db.system': 'postgresql',
      'db.statement': sql,
      'db.operation': sql.split(' ')[0], // SELECT, INSERT, etc.
    },
  });
  
  try {
    const result = await db.query(sql, params);
    span.setAttribute('db.rows_returned', result.rows.length);
    return result;
  } finally {
    span.end();
  }
}
```

---

### 2. HTTP Client Tracing

```typescript
async function fetchExternal(url: string) {
  const span = tracer.startSpan('http.request', {
    attributes: {
      'http.url': url,
      'http.method': 'GET',
    },
  });
  
  try {
    const response = await fetch(url);
    span.setAttribute('http.status_code', response.status);
    return response;
  } catch (error) {
    span.recordException(error);
    throw error;
  } finally {
    span.end();
  }
}
```

---

### 3. Background Jobs

```typescript
async function processJob(jobId: string) {
  const span = tracer.startSpan('job.process', {
    attributes: {
      'job.id': jobId,
      'job.type': 'email',
    },
  });
  
  try {
    await sendEmail(jobId);
    span.setStatus({ code: SpanStatusCode.OK });
  } catch (error) {
    span.recordException(error);
    span.setStatus({ code: SpanStatusCode.ERROR });
    throw error;
  } finally {
    span.end();
  }
}
```

---

## Debugging with OpenTelemetry

### Finding Slow Requests

1. **Query traces by duration**
   - In Jaeger: Filter by `duration > 500ms`
2. **Find slow span**
   - Identify which service/operation is slow
3. **Inspect attributes**
   - Check DB queries, HTTP calls, etc.
4. **Optimize**

### Finding Errors

1. **Query traces with errors**
   - In Jaeger: Filter by `error=true`
2. **Check error message and stack trace**
3. **Follow trace to see where error originated**

### Service Dependencies

**See which services call which:**
- Jaeger: System Architecture view
- Shows service dependency graph

---

## Metrics to Monitor

### RED Method (Requests, Errors, Duration)

```typescript
// Rate - Requests per second
const requestCounter = meter.createCounter('http_requests_total');

// Errors - Error rate
const errorCounter = meter.createCounter('http_errors_total');

// Duration - Response time
const durationHistogram = meter.createHistogram('http_request_duration_seconds');
```

### USE Method (Utilization, Saturation, Errors)

```typescript
// Utilization - CPU, memory usage
const cpuGauge = meter.createGauge('process_cpu_percent');

// Saturation - Queue depth, waiting requests
const queueGauge = meter.createGauge('job_queue_depth');

// Errors - Error count
const errorCounter = meter.createCounter('errors_total');
```

---

## Integration with Kubernetes

**Inject trace context in Kubernetes:**

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    instrumentation.opentelemetry.io/inject-sdk: "true"
spec:
  containers:
  - name: app
    env:
    - name: OTEL_EXPORTER_OTLP_ENDPOINT
      value: "http://otel-collector:4318"
    - name: OTEL_SERVICE_NAME
      value: "my-service"
```

---

**See Also:**
- [knowledge/kubernetes.md](./kubernetes.md) - Container orchestration
- [principles/backend.md](../principles/backend.md) - Backend practices
- [principles/performance.md](../principles/performance.md) - Performance monitoring
