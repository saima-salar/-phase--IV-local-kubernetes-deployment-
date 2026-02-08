@echo off
REM Script to deploy the Todo AI Chatbot application to Kubernetes using Helm
REM This script automates the deployment process for Phase IV

echo 🚀 Starting Todo AI Chatbot Kubernetes Deployment...

REM Function to print status messages
setlocal

REM Check prerequisites
echo Checking prerequisites...
where kubectl >nul 2>nul
if errorlevel 1 (
    echo ❌ kubectl is not installed. Please install kubectl and try again.
    exit /b 1
)

where helm >nul 2>nul
if errorlevel 1 (
    echo ❌ Helm is not installed. Please install Helm 3 and try again.
    exit /b 1
)

where docker >nul 2>nul
if errorlevel 1 (
    echo ❌ Docker is not installed. Please install Docker and try again.
    exit /b 1
)

echo ✅ Prerequisites check passed

REM Build Docker images
echo Building Docker images...

cd apps/frontend
echo Building frontend image...
docker build -t todo-frontend:latest .

cd ..\backend
echo Building backend image...
docker build -t todo-backend:latest .

cd ..\..

echo ✅ Docker images built successfully

REM Check if we're using Minikube
where minikube >nul 2>nul
if errorlevel 0 (
    echo Checking Minikube status...
    for /f %%i in ('minikube status --format "%%.Host" 2^>nul ^|^| echo stopped') do set MINIKUBE_STATUS=%%i
    if not "%MINIKUBE_STATUS%"=="Running" (
        echo Starting Minikube...
        minikube start
    )

    REM Load images into Minikube
    echo Loading Docker images into Minikube...
    minikube image load todo-frontend:latest
    minikube image load todo-backend:latest

    echo ✅ Images loaded into Minikube
)

REM Create namespace if it doesn't exist
set NAMESPACE=todo-ai
kubectl get namespace %NAMESPACE% >nul 2>nul
if errorlevel 1 (
    echo Creating namespace: %NAMESPACE%
    kubectl create namespace %NAMESPACE%
)

REM Add PostgreSQL Helm repo if needed
echo Adding PostgreSQL Helm repository...
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

REM Deploy using Helm
echo Deploying Todo AI Chatbot using Helm...

REM Create a custom values file with proper image pull policy for local development
(
echo frontend:
echo   image:
echo     repository: todo-frontend
echo     pullPolicy: Never  %% Since we're using local images
echo     tag: "latest"
echo   ingress:
echo     enabled: true
echo     hosts:
echo       - host: todo.local
echo         paths:
echo           - path: /
echo             pathType: Prefix
echo.
echo backend:
echo   image:
echo     repository: todo-backend
echo     pullPolicy: Never  %% Since we're using local images
echo     tag: "latest"
echo.
echo postgresql:
echo   enabled: true
echo   auth:
echo     postgresPassword: "postgres"
echo     username: "todo_user"
echo     password: "todo_password"
echo     database: "todo_db"
echo   architecture: standalone
echo   primary:
echo     persistence:
echo       enabled: false  %% Disable persistence for local development
echo     resources:
echo       limits:
echo         cpu: 500m
echo         memory: 512Mi
echo       requests:
echo         cpu: 100m
echo         memory: 128Mi
) > temp-values.yaml

REM Install the chart
helm upgrade --install todo-ai charts/todo-ai-chatbot ^
    --namespace %NAMESPACE% ^
    --values temp-values.yaml ^
    --wait ^
    --timeout 10m

echo ✅ Todo AI Chatbot deployed successfully!

REM Clean up temporary file
del temp-values.yaml

REM Show deployment status
echo Deployment status:
kubectl get pods,services,ingress -n %NAMESPACE%

REM If using Minikube, show how to access the application
where minikube >nul 2>nul
if errorlevel 0 (
    echo To access the application in Minikube:
    echo 1. Add to your hosts file: %MINIKUBE_IP% todo.local
    echo 2. Visit: http://todo.local
    echo    Or use: minikube service todo-ai-frontend --namespace todo-ai --url
)

echo 🎉 Todo AI Chatbot is now running on Kubernetes!
echo.
echo Next steps:
echo - Update the OpenAI API key in the secrets: kubectl edit secret todo-ai-secrets -n todo-ai
echo - Check application logs: kubectl logs -f -l app.kubernetes.io/instance=todo-ai -n todo-ai
echo - Access the application at: http://todo.local (after adding to hosts file)