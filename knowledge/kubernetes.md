# Kubernetes Knowledge Base

Container orchestration platform for deploying, scaling, and managing containerized applications.

## Core Concepts

### 1. Cluster Architecture

```
┌─────────────────────────────────────┐
│          Control Plane              │
│  ┌──────────┬──────────┬─────────┐ │
│  │ API      │Scheduler │Controller│ │
│  │ Server   │          │ Manager  │ │
│  └──────────┴──────────┴─────────┘ │
└─────────────────────────────────────┘
           │
  ┌────────┴─────────┐
  ▼                  ▼
┌────────┐      ┌────────┐
│ Node 1 │      │ Node 2 │
│  Pods  │      │  Pods  │
└────────┘      └────────┘
```

**Control Plane:**
- API Server - Entry point for all operations
- Scheduler - Assigns pods to nodes
- Controller Manager - Maintains desired state
- etcd - Distributed key-value store

**Nodes (Workers):**
- kubelet - Runs containers
- kube-proxy - Network routing
- Container runtime (Docker, containerd)

---

### 2. Pods

**Smallest deployable unit in Kubernetes.**

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: my-app
  labels:
    app: my-app
spec:
  containers:
  - name: app
    image: my-app:1.0.0
    ports:
    - containerPort: 8080
    resources:
      requests:
        memory: "128Mi"
        cpu: "100m"
      limits:
        memory: "256Mi"
        cpu: "500m"
```

**Key Points:**
- Pods are ephemeral (can be destroyed/recreated)
- Can contain multiple containers (sidecar pattern)
- Share network namespace (localhost communication)
- Share storage volumes

---

### 3. Deployments

**Manages replica sets and rolling updates.**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      containers:
      - name: app
        image: my-app:1.0.0
        ports:
        - containerPort: 8080
        livenessProbe:
          httpGet:
            path: /health
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /ready
            port: 8080
          initialDelaySeconds: 5
          periodSeconds: 5
```

**Rolling Update Strategy:**
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1        # Max extra pods during update
    maxUnavailable: 0  # Max unavailable during update
```

---

### 4. Services

**Exposes pods to network traffic.**

**ClusterIP (Internal):**
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-app
spec:
  selector:
    app: my-app
  ports:
  - port: 80
    targetPort: 8080
  type: ClusterIP
```

**LoadBalancer (External):**
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-app-external
spec:
  selector:
    app: my-app
  ports:
  - port: 80
    targetPort: 8080
  type: LoadBalancer
```

**Service Types:**
- **ClusterIP** - Internal only (default)
- **NodePort** - Opens port on all nodes
- **LoadBalancer** - Cloud provider load balancer
- **ExternalName** - DNS CNAME record

---

### 5. ConfigMaps and Secrets

**ConfigMap (Non-sensitive config):**
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  API_URL: "https://api.example.com"
  LOG_LEVEL: "info"
```

**Secret (Sensitive data):**
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
type: Opaque
data:
  DB_PASSWORD: cGFzc3dvcmQxMjM=  # base64 encoded
```

**Using in Pods:**
```yaml
spec:
  containers:
  - name: app
    env:
    - name: API_URL
      valueFrom:
        configMapKeyRef:
          name: app-config
          key: API_URL
    - name: DB_PASSWORD
      valueFrom:
        secretKeyRef:
          name: app-secrets
          key: DB_PASSWORD
```

---

### 6. Volumes

**Persistent Storage:**
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: app-data
spec:
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: my-app
spec:
  containers:
  - name: app
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: app-data
```

**Volume Types:**
- emptyDir - Temporary (pod lifetime)
- hostPath - Node's filesystem
- persistentVolumeClaim - Persistent storage
- configMap / secret - Config data

---

### 7. Ingress

**HTTP/HTTPS routing.**

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
  - host: app.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: my-app
            port:
              number: 80
  tls:
  - hosts:
    - app.example.com
    secretName: tls-secret
```

---

## Common Patterns

### 1. Health Checks

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /ready
    port: 8080
  initialDelaySeconds: 5
  periodSeconds: 5
  failureThreshold: 1
```

**Liveness** - Is the app running? (restart if fails)
**Readiness** - Is the app ready for traffic? (remove from service if fails)

---

### 2. Resource Limits

```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"      # 0.1 CPU
  limits:
    memory: "256Mi"
    cpu: "500m"      # 0.5 CPU
```

**Requests** - Guaranteed resources
**Limits** - Maximum allowed

---

### 3. Horizontal Pod Autoscaling

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: my-app-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: my-app
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

---

### 4. Init Containers

Run before main containers (e.g., migrations).

```yaml
spec:
  initContainers:
  - name: migration
    image: my-app-migrations:1.0.0
    command: ['sh', '-c', 'npm run migrate']
  containers:
  - name: app
    image: my-app:1.0.0
```

---

### 5. Sidecar Pattern

Multiple containers in a pod.

```yaml
spec:
  containers:
  - name: app
    image: my-app:1.0.0
    ports:
    - containerPort: 8080
  - name: log-collector
    image: fluentd:latest
    volumeMounts:
    - name: logs
      mountPath: /var/log
```

---

## kubectl Commands

### Basic Operations

```bash
# Get resources
kubectl get pods
kubectl get deployments
kubectl get services
kubectl get all

# Describe resource
kubectl describe pod my-app-123

# View logs
kubectl logs my-app-123
kubectl logs -f my-app-123  # Follow
kubectl logs my-app-123 --previous  # Previous container

# Execute commands
kubectl exec -it my-app-123 -- /bin/bash
kubectl exec my-app-123 -- env

# Port forward (local testing)
kubectl port-forward pod/my-app-123 8080:8080
```

### Deployments

```bash
# Create/update deployment
kubectl apply -f deployment.yaml

# Scale manually
kubectl scale deployment my-app --replicas=5

# Rolling restart
kubectl rollout restart deployment my-app

# Check rollout status
kubectl rollout status deployment my-app

# Rollback
kubectl rollout undo deployment my-app
kubectl rollout undo deployment my-app --to-revision=2
```

### Debugging

```bash
# Check pod events
kubectl describe pod my-app-123

# Get pod YAML
kubectl get pod my-app-123 -o yaml

# Check resource usage
kubectl top nodes
kubectl top pods

# Debug with ephemeral container
kubectl debug my-app-123 -it --image=busybox
```

---

## Best Practices

### 1. Resource Management
- ✅ Always set resource requests and limits
- ✅ Use HPA for variable load
- ✅ Monitor resource usage
- ❌ Don't over-provision (wastes money)
- ❌ Don't under-provision (causes OOM kills)

### 2. Health Checks
- ✅ Implement liveness and readiness probes
- ✅ Use different endpoints for each
- ✅ Set appropriate thresholds
- ❌ Don't use same probe for both
- ❌ Don't make probes too aggressive

### 3. Configuration
- ✅ Use ConfigMaps for config
- ✅ Use Secrets for sensitive data
- ✅ Never hardcode config in images
- ❌ Don't commit secrets to Git
- ❌ Don't use plain env vars for secrets

### 4. Deployment
- ✅ Use rolling updates
- ✅ Set maxUnavailable: 0 for zero-downtime
- ✅ Use readiness probes
- ✅ Test in staging first
- ❌ Don't use Recreate strategy (downtime)

### 5. Observability
- ✅ Structured logging
- ✅ Expose metrics endpoint
- ✅ Use distributed tracing
- ✅ Set up alerts
- ❌ Don't log to files (use stdout/stderr)

### 6. Security
- ✅ Use least privilege
- ✅ Scan images for vulnerabilities
- ✅ Use network policies
- ✅ Rotate secrets regularly
- ❌ Don't run as root
- ❌ Don't use :latest tag

---

## Common Issues

### Pod Stuck in Pending
**Causes:**
- Insufficient resources
- No nodes match selector
- Volume not available

**Debug:**
```bash
kubectl describe pod my-app-123
```

### Pod Crashing (CrashLoopBackOff)
**Causes:**
- Application error
- Missing dependencies
- Resource limits too low

**Debug:**
```bash
kubectl logs my-app-123 --previous
kubectl describe pod my-app-123
```

### Pod Not Receiving Traffic
**Causes:**
- Readiness probe failing
- Service selector mismatch
- Wrong port

**Debug:**
```bash
kubectl describe service my-app
kubectl get endpoints my-app
```

---

## Local Development

### Minikube

```bash
# Start cluster
minikube start

# Use local Docker
eval $(minikube docker-env)

# Access services
minikube service my-app --url
```

### Kind (Kubernetes in Docker)

```bash
# Create cluster
kind create cluster

# Load local image
kind load docker-image my-app:1.0.0

# Delete cluster
kind delete cluster
```

---

## Integration with CI/CD

**GitHub Actions Example:**

```yaml
- name: Deploy to Kubernetes
  run: |
    kubectl set image deployment/my-app \
      app=my-app:${{ github.sha }}
    kubectl rollout status deployment/my-app
```

---

**See Also:**
- [knowledge/otel.md](./otel.md) - Observability
- [principles/backend.md](../principles/backend.md) - Backend practices
- [principles/performance.md](../principles/performance.md) - Performance
