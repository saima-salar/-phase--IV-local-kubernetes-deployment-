# Phase IV Deployment Data Model

## Kubernetes Resources

### Deployment Entities

#### Frontend Deployment
- **kind**: Deployment
- **apiVersion**: apps/v1
- **metadata**:
  - name: todo-frontend
  - labels: app=todo-frontend
- **spec**:
  - replicas: configurable via values
  - selector: matchLabels with app=todo-frontend
  - template:
    - containers:
      - name: frontend
      - image: configurable via values
      - ports: [3000]
      - env: environment variables from ConfigMap/Secret
    - resources: configurable CPU/memory limits
  - strategy: RollingUpdate

#### Backend Deployment
- **kind**: Deployment
- **apiVersion**: apps/v1
- **metadata**:
  - name: todo-backend
  - labels: app=todo-backend
- **spec**:
  - replicas: configurable via values
  - selector: matchLabels with app=todo-backend
  - template:
    - containers:
      - name: backend
      - image: configurable via values
      - ports: [8000]
      - env: environment variables from ConfigMap/Secret
    - resources: configurable CPU/memory limits
  - strategy: RollingUpdate

### Service Entities

#### Frontend Service
- **kind**: Service
- **apiVersion**: v1
- **metadata**:
  - name: todo-frontend-svc
  - labels: app=todo-frontend
- **spec**:
  - selector: app=todo-frontend
  - ports: [{port: 80, targetPort: 3000}]
  - type: ClusterIP

#### Backend Service
- **kind**: Service
- **apiVersion**: v1
- **metadata**:
  - name: todo-backend-svc
  - labels: app=todo-backend
- **spec**:
  - selector: app=todo-backend
  - ports: [{port: 80, targetPort: 8000}]
  - type: ClusterIP

### Ingress Entity
- **kind**: Ingress
- **apiVersion**: networking.k8s.io/v1
- **metadata**:
  - name: todo-ingress
  - annotations: ingress controller specific
- **spec**:
  - rules:
    - host: optional
    - http.paths:
      - path: /
      - pathType: Prefix
      - backend.service.name: todo-frontend-svc

### ConfigMap Entity
- **kind**: ConfigMap
- **apiVersion**: v1
- **metadata**:
  - name: todo-config
- **data**:
  - FRONTEND_ENV: configurable
  - BACKEND_URL: http://todo-backend-svc:80

### Secret Entity
- **kind**: Secret
- **apiVersion**: v1
- **metadata**:
  - name: todo-secrets
- **data**:
  - DATABASE_URL: base64 encoded
  - API_KEYS: base64 encoded

## Relationships

### Deployment to Service
- Frontend Deployment connects to Frontend Service via selector matchLabels
- Backend Deployment connects to Backend Service via selector matchLabels

### Service to Ingress
- Ingress routes traffic to Frontend Service
- Backend Service accessed internally by Frontend Service

### Configuration Dependencies
- Deployments mount ConfigMap and Secret as environment variables
- Services provide DNS resolution for inter-service communication

## Validation Rules

### Deployment Validation
- Replica count must be >= 1
- Image must be specified
- Required ports must be exposed
- Resource limits should be set

### Service Validation
- Selector must match deployment labels
- Ports must match container ports
- Service type appropriate for use case

### Ingress Validation
- Paths must be valid prefixes
- Backend services must exist
- Host rules must be properly formatted

## State Transitions

### Deployment States
- Pending → Running → Terminating (lifecycle)
- Active → Scaling (based on HPA)
- Healthy → Unhealthy (based on readiness probes)