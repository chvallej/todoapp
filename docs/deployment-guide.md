# Deployment Guide - Todo List Application

## Table of Contents
1. [Local Development Setup](#local-development-setup)
2. [Docker Deployment](#docker-deployment)
3. [Kubernetes Deployment](#kubernetes-deployment)
4. [Cloud Platform Deployment](#cloud-platform-deployment)
5. [CI/CD Pipeline](#cicd-pipeline)
6. [Monitoring & Logging](#monitoring--logging)
7. [Backup & Recovery](#backup--recovery)
8. [Troubleshooting](#troubleshooting)

---

## Local Development Setup

### Prerequisites

- Node.js 18+ and npm/yarn
- PostgreSQL 14+
- Redis 7+
- Git

### Step 1: Clone Repository

```bash
git clone https://github.com/yourusername/todo-app.git
cd todo-app
```

### Step 2: Environment Setup

```bash
# Copy environment variables
cp .env.example .env

# Edit .env with your configuration
nano .env
```

### Step 3: Install Dependencies

```bash
# Install backend dependencies
cd server
npm install

# Install frontend dependencies
cd ../client
npm install
```

### Step 4: Database Setup

```bash
# Create database
createdb todoapp

# Run migrations
cd server
npm run migration:run

# Seed database (optional)
npm run seed
```

### Step 5: Start Development Servers

```bash
# Terminal 1: Start backend
cd server
npm run dev

# Terminal 2: Start frontend
cd client
npm run dev

# Terminal 3: Start Redis (if not running as service)
redis-server
```

### Access Application

- Frontend: http://localhost:5173
- Backend API: http://localhost:3000
- API Documentation: http://localhost:3000/api-docs

---

## Docker Deployment

### Development Environment

#### Step 1: Build and Start Containers

```bash
# Start all services
docker-compose up -d

# Start with development tools (Adminer, Redis Commander)
docker-compose --profile dev up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

#### Step 2: Access Services

- Frontend: http://localhost:5173
- Backend: http://localhost:3000
- Adminer (DB UI): http://localhost:8080
- Redis Commander: http://localhost:8081

#### Database Migrations

```bash
# Run migrations
docker-compose exec backend npm run migration:run

# Revert migration
docker-compose exec backend npm run migration:revert

# Generate migration
docker-compose exec backend npm run migration:generate -- -n MigrationName
```

### Production Environment

#### Step 1: Build Production Images

```bash
# Build backend
cd server
docker build -t todoapp/backend:latest --target production .

# Build frontend
cd ../client
docker build -t todoapp/frontend:latest --target production .
```

#### Step 2: Production Docker Compose

```bash
# Start production stack with NGINX
docker-compose --profile production up -d

# Scale backend instances
docker-compose up -d --scale backend=3
```

#### Step 3: Environment Variables

Create `.env.production` file:

```bash
NODE_ENV=production
DB_PASSWORD=strong-production-password
REDIS_PASSWORD=strong-redis-password
JWT_SECRET=strong-jwt-secret
JWT_REFRESH_SECRET=strong-refresh-secret
```

---

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (v1.24+)
- kubectl configured
- Helm 3+ (optional)

### Kubernetes Manifests

#### 1. Namespace

```yaml
# k8s/namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: todo-app
```

#### 2. ConfigMap

```yaml
# k8s/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: todo-config
  namespace: todo-app
data:
  NODE_ENV: "production"
  DB_HOST: "postgres-service"
  DB_PORT: "5432"
  DB_NAME: "todoapp"
  REDIS_HOST: "redis-service"
  REDIS_PORT: "6379"
```

#### 3. Secrets

```yaml
# k8s/secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: todo-secrets
  namespace: todo-app
type: Opaque
data:
  DB_PASSWORD: <base64-encoded-password>
  REDIS_PASSWORD: <base64-encoded-password>
  JWT_SECRET: <base64-encoded-secret>
  JWT_REFRESH_SECRET: <base64-encoded-secret>
```

#### 4. PostgreSQL Deployment

```yaml
# k8s/postgres-deployment.yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
  namespace: todo-app
spec:
  serviceName: postgres-service
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
      - name: postgres
        image: postgres:16-alpine
        ports:
        - containerPort: 5432
          name: postgres
        env:
        - name: POSTGRES_DB
          valueFrom:
            configMapKeyRef:
              name: todo-config
              key: DB_NAME
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: todo-secrets
              key: DB_PASSWORD
        volumeMounts:
        - name: postgres-storage
          mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
  - metadata:
      name: postgres-storage
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 10Gi
---
apiVersion: v1
kind: Service
metadata:
  name: postgres-service
  namespace: todo-app
spec:
  selector:
    app: postgres
  ports:
  - port: 5432
    targetPort: 5432
  clusterIP: None
```

#### 5. Redis Deployment

```yaml
# k8s/redis-deployment.yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: redis
  namespace: todo-app
spec:
  serviceName: redis-service
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
      - name: redis
        image: redis:7-alpine
        ports:
        - containerPort: 6379
          name: redis
        command:
        - redis-server
        - --requirepass
        - $(REDIS_PASSWORD)
        env:
        - name: REDIS_PASSWORD
          valueFrom:
            secretKeyRef:
              name: todo-secrets
              key: REDIS_PASSWORD
        volumeMounts:
        - name: redis-storage
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: redis-storage
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 5Gi
---
apiVersion: v1
kind: Service
metadata:
  name: redis-service
  namespace: todo-app
spec:
  selector:
    app: redis
  ports:
  - port: 6379
    targetPort: 6379
  clusterIP: None
```

#### 6. Backend Deployment

```yaml
# k8s/backend-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: todo-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: backend
        image: todoapp/backend:latest
        ports:
        - containerPort: 3000
          name: http
        envFrom:
        - configMapRef:
            name: todo-config
        - secretRef:
            name: todo-secrets
        resources:
          limits:
            memory: "512Mi"
            cpu: "500m"
          requests:
            memory: "256Mi"
            cpu: "250m"
        livenessProbe:
          httpGet:
            path: /health
            port: 3000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 3000
          initialDelaySeconds: 10
          periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: backend-service
  namespace: todo-app
spec:
  selector:
    app: backend
  ports:
  - port: 3000
    targetPort: 3000
  type: ClusterIP
```

#### 7. Frontend Deployment

```yaml
# k8s/frontend-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: todo-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
      - name: frontend
        image: todoapp/frontend:latest
        ports:
        - containerPort: 80
          name: http
        resources:
          limits:
            memory: "256Mi"
            cpu: "250m"
          requests:
            memory: "128Mi"
            cpu: "100m"
---
apiVersion: v1
kind: Service
metadata:
  name: frontend-service
  namespace: todo-app
spec:
  selector:
    app: frontend
  ports:
  - port: 80
    targetPort: 80
  type: ClusterIP
```

#### 8. Ingress

```yaml
# k8s/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: todo-ingress
  namespace: todo-app
  annotations:
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - todoapp.com
    - api.todoapp.com
    secretName: todoapp-tls
  rules:
  - host: todoapp.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend-service
            port:
              number: 80
  - host: api.todoapp.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: backend-service
            port:
              number: 3000
```

### Deploy to Kubernetes

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Create secrets (base64 encode values first)
echo -n "your-password" | base64
kubectl apply -f k8s/secrets.yaml

# Apply ConfigMap
kubectl apply -f k8s/configmap.yaml

# Deploy databases
kubectl apply -f k8s/postgres-deployment.yaml
kubectl apply -f k8s/redis-deployment.yaml

# Wait for databases to be ready
kubectl wait --for=condition=ready pod -l app=postgres -n todo-app --timeout=300s
kubectl wait --for=condition=ready pod -l app=redis -n todo-app --timeout=300s

# Deploy application
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml

# Deploy ingress
kubectl apply -f k8s/ingress.yaml

# Check deployment status
kubectl get all -n todo-app

# View logs
kubectl logs -f deployment/backend -n todo-app
kubectl logs -f deployment/frontend -n todo-app
```

---

## Cloud Platform Deployment

### AWS (Elastic Beanstalk + RDS + ElastiCache)

#### Backend Deployment

```bash
# Initialize EB
eb init -p node.js-18 todo-backend

# Create environment
eb create todo-backend-prod

# Configure environment variables
eb setenv NODE_ENV=production \
  DB_HOST=your-rds-endpoint \
  DB_NAME=todoapp \
  DB_USER=postgres \
  DB_PASSWORD=your-password \
  REDIS_HOST=your-elasticache-endpoint

# Deploy
eb deploy
```

#### Frontend Deployment (S3 + CloudFront)

```bash
# Build frontend
cd client
npm run build

# Upload to S3
aws s3 sync dist/ s3://your-bucket-name --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation --distribution-id YOUR_DIST_ID --paths "/*"
```

### Google Cloud Platform (Cloud Run + Cloud SQL)

```bash
# Build and push images
gcloud builds submit --tag gcr.io/PROJECT_ID/backend

# Deploy backend
gcloud run deploy backend \
  --image gcr.io/PROJECT_ID/backend \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars NODE_ENV=production

# Deploy frontend
gcloud run deploy frontend \
  --image gcr.io/PROJECT_ID/frontend \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

### Heroku

```bash
# Create apps
heroku create todo-backend
heroku create todo-frontend

# Add PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev -a todo-backend

# Add Redis
heroku addons:create heroku-redis:hobby-dev -a todo-backend

# Configure environment
heroku config:set NODE_ENV=production JWT_SECRET=your-secret -a todo-backend

# Deploy backend
git subtree push --prefix server heroku master

# Deploy frontend
cd client
heroku buildpacks:set heroku/nodejs
git push heroku master
```

---

## CI/CD Pipeline

### GitHub Actions

```yaml
# .github/workflows/ci-cd.yml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test-backend:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
      redis:
        image: redis:7
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - name: Install dependencies
        run: cd server && npm ci
      - name: Run linter
        run: cd server && npm run lint
      - name: Run tests
        run: cd server && npm test
        env:
          DB_HOST: localhost
          DB_PORT: 5432
          DB_NAME: postgres
          DB_USER: postgres
          DB_PASSWORD: postgres
          REDIS_HOST: localhost
          REDIS_PORT: 6379

  test-frontend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - name: Install dependencies
        run: cd client && npm ci
      - name: Run linter
        run: cd client && npm run lint
      - name: Run tests
        run: cd client && npm test
      - name: Build
        run: cd client && npm run build

  deploy:
    needs: [test-backend, test-frontend]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Build and push Docker images
        run: |
          echo ${{ secrets.DOCKER_PASSWORD }} | docker login -u ${{ secrets.DOCKER_USERNAME }} --password-stdin
          docker build -t todoapp/backend:latest ./server
          docker build -t todoapp/frontend:latest ./client
          docker push todoapp/backend:latest
          docker push todoapp/frontend:latest
      - name: Deploy to Kubernetes
        run: |
          kubectl set image deployment/backend backend=todoapp/backend:latest -n todo-app
          kubectl set image deployment/frontend frontend=todoapp/frontend:latest -n todo-app
```

---

## Monitoring & Logging

### Prometheus + Grafana

```yaml
# k8s/monitoring/prometheus-config.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-config
  namespace: todo-app
data:
  prometheus.yml: |
    global:
      scrape_interval: 15s
    scrape_configs:
      - job_name: 'backend'
        kubernetes_sd_configs:
          - role: pod
            namespaces:
              names:
                - todo-app
        relabel_configs:
          - source_labels: [__meta_kubernetes_pod_label_app]
            regex: backend
            action: keep
```

### ELK Stack (Elasticsearch, Logstash, Kibana)

```bash
# Deploy ELK stack using Helm
helm repo add elastic https://helm.elastic.co
helm install elasticsearch elastic/elasticsearch -n logging
helm install kibana elastic/kibana -n logging
helm install filebeat elastic/filebeat -n logging
```

---

## Backup & Recovery

### Database Backup

```bash
# Manual backup
pg_dump -h localhost -U postgres todoapp > backup_$(date +%Y%m%d).sql

# Restore
psql -h localhost -U postgres todoapp < backup_20260406.sql

# Automated backup (cron)
0 2 * * * pg_dump -h localhost -U postgres todoapp > /backups/backup_$(date +\%Y\%m\%d).sql
```

### Kubernetes Backup (Velero)

```bash
# Install Velero
velero install --provider aws --bucket my-backup-bucket

# Backup namespace
velero backup create todo-backup --include-namespaces todo-app

# Restore
velero restore create --from-backup todo-backup
```

---

## Troubleshooting

### Common Issues

**Database Connection Failed:**
```bash
# Check database status
kubectl get pods -n todo-app
kubectl logs postgres-0 -n todo-app

# Test connection
kubectl exec -it backend-pod -n todo-app -- psql -h postgres-service -U postgres
```

**Redis Connection Failed:**
```bash
# Check Redis status
kubectl exec -it redis-0 -n todo-app -- redis-cli ping

# View logs
kubectl logs redis-0 -n todo-app
```

**Application Not Starting:**
```bash
# Check pod status
kubectl describe pod backend-pod-name -n todo-app

# View logs
kubectl logs backend-pod-name -n todo-app --tail=100
```

---

This deployment guide provides comprehensive instructions for deploying the todo list application across different environments and platforms.
