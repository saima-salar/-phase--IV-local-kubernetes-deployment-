#!/bin/bash

# Script to deploy the Todo AI Chatbot application to Kubernetes using Helm
# This script automates the deployment process for Phase IV

set -e  # Exit on any error

echo "🚀 Starting Todo AI Chatbot Kubernetes Deployment..."

# Function to print status messages
print_status() {
    echo -e "\033[1;34m$1\033[0m"
}

# Function to print success messages
print_success() {
    echo -e "\033[1;32m$1\033[0m"
}

# Function to print error messages
print_error() {
    echo -e "\033[1;31m$1\033[0m"
}

# Check prerequisites
print_status "Checking prerequisites..."

if ! command -v kubectl &> /dev/null; then
    print_error "❌ kubectl is not installed. Please install kubectl and try again."
    exit 1
fi

if ! command -v helm &> /dev/null; then
    print_error "❌ Helm is not installed. Please install Helm 3 and try again."
    exit 1
fi

if ! command -v docker &> /dev/null; then
    print_error "❌ Docker is not installed. Please install Docker and try again."
    exit 1
fi

print_success "✅ Prerequisites check passed"

# Build Docker images
print_status "Building Docker images..."

cd apps/frontend
print_status "Building frontend image..."
docker build -t todo-frontend:latest .

cd ../backend
print_status "Building backend image..."
docker build -t todo-backend:latest .

cd ../../

print_success "✅ Docker images built successfully"

# Check if we're using Minikube
if command -v minikube &> /dev/null; then
    MINIKUBE_STATUS=$(minikube status --format='{{.Host}}' 2>/dev/null || echo "stopped")
    if [ "$MINIKUBE_STATUS" != "Running" ]; then
        print_status "Starting Minikube..."
        minikube start
    fi

    # Load images into Minikube
    print_status "Loading Docker images into Minikube..."
    minikube image load todo-frontend:latest
    minikube image load todo-backend:latest

    print_success "✅ Images loaded into Minikube"
fi

# Create namespace if it doesn't exist
NAMESPACE="todo-ai"
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    print_status "Creating namespace: $NAMESPACE"
    kubectl create namespace $NAMESPACE
fi

# Add PostgreSQL Helm repo if needed
print_status "Adding PostgreSQL Helm repository..."
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# Deploy using Helm
print_status "Deploying Todo AI Chatbot using Helm..."

# Create a custom values file with proper image pull policy for local development
cat > temp-values.yaml << EOF
frontend:
  image:
    repository: todo-frontend
    pullPolicy: Never  # Since we're using local images
    tag: "latest"
  ingress:
    enabled: true
    hosts:
      - host: todo.local
        paths:
          - path: /
            pathType: Prefix

backend:
  image:
    repository: todo-backend
    pullPolicy: Never  # Since we're using local images
    tag: "latest"

postgresql:
  enabled: true
  auth:
    postgresPassword: "postgres"
    username: "todo_user"
    password: "todo_password"
    database: "todo_db"
  architecture: standalone
  primary:
    persistence:
      enabled: false  # Disable persistence for local development
    resources:
      limits:
        cpu: 500m
        memory: 512Mi
      requests:
        cpu: 100m
        memory: 128Mi
EOF

# Install the chart
helm upgrade --install todo-ai charts/todo-ai-chatbot \
    --namespace $NAMESPACE \
    --values temp-values.yaml \
    --wait \
    --timeout 10m

print_success "✅ Todo AI Chatbot deployed successfully!"

# Clean up temporary file
rm temp-values.yaml

# Show deployment status
print_status "Deployment status:"
kubectl get pods,services,ingress -n $NAMESPACE

# If using Minikube, show how to access the application
if command -v minikube &> /dev/null; then
    print_status "To access the application in Minikube:"
    echo "1. Add to your hosts file: $(minikube ip) todo.local"
    echo "2. Visit: http://todo.local"
    echo "   Or use: minikube service todo-ai-frontend --namespace todo-ai --url"
fi

print_success "🎉 Todo AI Chatbot is now running on Kubernetes!"
echo ""
echo "Next steps:"
echo "- Update the OpenAI API key in the secrets: kubectl edit secret todo-ai-secrets -n todo-ai"
echo "- Check application logs: kubectl logs -f -l app.kubernetes.io/instance=todo-ai -n todo-ai"
echo "- Access the application at: http://todo.local (after adding to hosts file)"