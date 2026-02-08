# Quickstart Guide: Phase IV Todo Chatbot Deployment

## Prerequisites

### System Requirements
- **Operating System**: Windows, macOS, or Linux
- **Memory**: Minimum 8GB RAM (16GB recommended for Minikube)
- **Disk Space**: 20GB free space for images and cluster data
- **CPU**: 4+ cores recommended

### Required Tools
1. **Docker Desktop** (v4.53+ with Beta features enabled for Gordon)
   - Enable Docker AI Agent (Gordon) in Settings > Beta features
2. **Minikube** (latest version)
3. **Helm 3** (v3.10+)
4. **kubectl** (matching Kubernetes version)
5. **kubectl-ai plugin** (optional, for AI-assisted operations)
6. **Kagent** (optional, for cluster analysis)

## Installation Steps

### 1. Clone and Prepare Repository
```bash
# Navigate to your project directory
cd F:\phase -IV-local-kubernetes-deployment

# Ensure all dependencies are installed
npm install
# or if using pnpm
pnpm install
```

### 2. Start Minikube Cluster
```bash
# Start Minikube with sufficient resources
minikube start --cpus=4 --memory=8192 --disk-size=20g

# Verify cluster is running
kubectl cluster-info
kubectl get nodes
```

### 3. Build Application Images

#### Option A: Using Docker AI Agent (Gordon) - Recommended
```bash
# Navigate to frontend directory
cd apps/frontend
docker ai "optimize this Dockerfile for production"

# Navigate to backend directory
cd ../backend
docker ai "build optimized image for this FastAPI app"

# Tag images appropriately
docker tag todo-frontend:latest localhost:5000/todo-frontend:latest
docker tag todo-backend:latest localhost:5000/todo-backend:latest
```

#### Option B: Using Standard Docker Commands
```bash
# From project root
cd apps/frontend
docker build -t todo-frontend:latest .

cd ../backend
docker build -t todo-backend:latest .

# Tag for local registry
docker tag todo-frontend:latest localhost:5000/todo-frontend:latest
docker tag todo-backend:latest localhost:5000/todo-backend:latest
```

### 4. Deploy to Minikube

#### Option A: Using Helm (Recommended)
```bash
# Add local registry to Minikube Docker daemon
eval $(minikube docker-env)

# Rebuild images in Minikube context
cd apps/frontend
docker build -t todo-frontend:latest .
cd ../backend
docker build -t todo-backend:latest .

# Deploy using Helm
cd ../..
helm install todo-chatbot charts/todo-ai-chatbot/ --values charts/todo-ai-chatbot/values.yaml
```

#### Option B: Using AI-Assisted Deployment (kubectl-ai)
```bash
# If kubectl-ai is available
kubectl-ai "deploy todo frontend and backend with 2 replicas each"
kubectl-ai "expose frontend service with ingress"
kubectl-ai "connect frontend to backend service"
```

### 5. Verify Deployment
```bash
# Check pods status
kubectl get pods

# Check services
kubectl get services

# Check ingress
kubectl get ingress

# Port forward for immediate access
kubectl port-forward svc/todo-frontend-svc 3000:80
```

## Accessing the Application

### Via Ingress (Recommended)
```bash
# Get Minikube IP
minikube ip

# Access via browser
http://[MINIKUBE_IP]
```

### Via Port Forwarding
```bash
# Terminal 1: Frontend access
kubectl port-forward svc/todo-frontend-svc 3000:80

# Access at http://localhost:3000
```

## AI-Assisted Operations

### Using kubectl-ai
```bash
# Scale deployments
kubectl-ai "scale frontend to 3 replicas"
kubectl-ai "scale backend to 4 replicas"

# Troubleshoot issues
kubectl-ai "why are pods failing"
kubectl-ai "show logs for failing pods"

# Optimize resources
kubectl-ai "optimize resource usage for all deployments"
```

### Using Kagent
```bash
# Analyze cluster health
kagent "analyze cluster health"
kagent "show resource utilization"

# Get optimization suggestions
kagent "optimize resource allocation"
kagent "identify performance bottlenecks"
```

## Scaling the Application
```bash
# Horizontal Pod Autoscaling
kubectl autoscale deployment todo-frontend --cpu-percent=70 --min=2 --max=10
kubectl autoscale deployment todo-backend --cpu-percent=70 --min=2 --max=10

# Manual scaling
kubectl scale deployment todo-frontend --replicas=3
kubectl scale deployment todo-backend --replicas=3
```

## Cleanup
```bash
# Uninstall Helm release
helm uninstall todo-chatbot

# Stop Minikube
minikube stop

# Delete Minikube cluster (to free resources)
minikube delete
```

## Troubleshooting

### Common Issues

#### Pods in CrashLoopBackOff
```bash
# Check pod logs
kubectl logs -l app=todo-backend
kubectl logs -l app=todo-frontend

# Check events
kubectl describe pod -l app=todo-backend
```

#### Service Unavailable
```bash
# Verify services exist
kubectl get svc

# Check endpoints
kubectl get endpoints todo-backend-svc
```

#### Ingress Not Working
```bash
# Enable ingress addon in Minikube
minikube addons enable ingress

# Verify ingress controller
kubectl get pods -n ingress-nginx
```

### AI-Assisted Troubleshooting
```bash
# Use kubectl-ai for help
kubectl-ai "troubleshoot why pods are not starting"
kubectl-ai "show me the network connectivity between services"
```