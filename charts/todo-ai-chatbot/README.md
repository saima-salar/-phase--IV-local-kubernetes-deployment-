# Todo AI Chatbot Helm Chart

This Helm chart deploys the Todo AI Chatbot application, which includes:
- Frontend: Next.js application with chat interface
- Backend: FastAPI application with AI agent and MCP server
- Database: PostgreSQL for storing tasks, conversations, and messages

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- Minikube or a Kubernetes cluster
- Ingress controller (if using ingress)

## Installing the Chart

To install the chart with the release name `todo-ai`:

```bash
# Add the PostgreSQL dependency (if not already added)
helm repo add bitnami https://charts.bitnami.com/bitnami

# Install the chart
helm install todo-ai . --namespace todo-ai --create-namespace
```

### Installing with custom values

```bash
# Create a values file with your custom configuration
helm install todo-ai . -f my-values.yaml --namespace todo-ai --create-namespace
```

## Configuration

The following table lists the configurable parameters of the todo-ai-chart chart and their default values.

### Frontend Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `frontend.replicaCount` | Number of frontend replicas | `1` |
| `frontend.image.repository` | Frontend image repository | `todo-frontend` |
| `frontend.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `frontend.image.tag` | Image tag | `""` (defaults to appVersion) |
| `frontend.service.type` | Frontend service type | `ClusterIP` |
| `frontend.service.port` | Frontend service port | `3000` |
| `frontend.ingress.enabled` | Enable ingress | `true` |
| `frontend.ingress.hosts[0].host` | Ingress hostname | `todo.local` |

### Backend Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `backend.replicaCount` | Number of backend replicas | `1` |
| `backend.image.repository` | Backend image repository | `todo-backend` |
| `backend.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `backend.image.tag` | Image tag | `""` (defaults to appVersion) |
| `backend.service.type` | Backend service type | `ClusterIP` |
| `backend.service.port` | Backend service port | `8000` |

### MCP Server Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `mcpServer.replicaCount` | Number of MCP server replicas | `1` |
| `mcpServer.service.port` | MCP server service port | `8001` |

### PostgreSQL Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `postgresql.enabled` | Enable PostgreSQL | `true` |
| `postgresql.auth.username` | Database username | `todo_user` |
| `postgresql.auth.password` | Database password | `todo_password` |
| `postgresql.auth.database` | Database name | `todo_db` |

### Environment Variables

| Parameter | Description | Default |
|-----------|-------------|---------|
| `env.NEXT_PUBLIC_API_BASE_URL` | Frontend API base URL | `"http://todo.local/api"` |
| `env.DATABASE_URL` | Database connection string | `"postgresql://..."` |
| `env.OPENAI_MODEL` | OpenAI model to use | `"gpt-4-turbo"` |

## Upgrading the Chart

To upgrade the chart:

```bash
helm upgrade todo-ai . --namespace todo-ai
```

## Uninstalling the Chart

To uninstall/delete the `todo-ai` release:

```bash
helm delete todo-ai --namespace todo-ai
```

## Using with Minikube

1. Start Minikube:
```bash
minikube start
```

2. Enable ingress addon:
```bash
minikube addons enable ingress
```

3. Install the chart:
```bash
helm install todo-ai . --namespace todo-ai --create-namespace
```

4. Get the Minikube IP to access the application:
```bash
minikube ip
```

## Docker Images

The chart assumes you have built Docker images for the frontend and backend:

```bash
# Build frontend image
cd apps/frontend
docker build -t todo-frontend .

# Build backend image
cd apps/backend
docker build -t todo-backend .
```

## AI Tools Integration

This deployment supports the following AI-assisted tools:

- **Gordon (Docker AI Agent)**: For intelligent Docker operations
- **kubectl-ai**: For AI-assisted Kubernetes operations
- **Kagent**: For advanced cluster analysis and optimization

Example kubectl-ai commands:
```bash
kubectl-ai "deploy the todo frontend with 2 replicas"
kubectl-ai "scale the backend to handle more load"
kubectl-ai "check why the pods are failing"
```

Example Kagent commands:
```bash
kagent "analyze the cluster health"
kagent "optimize resource allocation"
```

## Troubleshooting

1. Check if all pods are running:
```bash
kubectl get pods --namespace todo-ai
```

2. Check pod logs:
```bash
kubectl logs -f -l app.kubernetes.io/instance=todo-ai --namespace todo-ai
```

3. Check if services are available:
```bash
kubectl get svc --namespace todo-ai
```

4. Check ingress status:
```bash
kubectl get ingress --namespace todo-ai
```

## Scaling

The chart includes Horizontal Pod Autoscaler configurations that can be enabled:

```yaml
frontend:
  autoscaling:
    enabled: true
    minReplicas: 2
    maxReplicas: 10
    targetCPUUtilizationPercentage: 80

backend:
  autoscaling:
    enabled: true
    minReplicas: 2
    maxReplicas: 10
    targetCPUUtilizationPercentage: 80
```

## Security Notes

- The chart creates secrets for sensitive data (OpenAI API key, JWT secret)
- Update the default secret values before deploying to production
- The application runs with non-root users for security
- Network policies can be added for additional security