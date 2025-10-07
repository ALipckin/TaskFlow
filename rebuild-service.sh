#!/bin/bash

# TaskFlow Single Service Build and Restart Script
# Usage: ./rebuild-service.sh <service-name>
# Available services: auth, task-storage, task-api, notify, frontend

set -e

if [ $# -eq 0 ]; then
    echo "Usage: $0 <service-name>"
    echo "Available services:"
    echo "  auth          - AuthService"
    echo "  task-storage  - TaskStorageService"
    echo "  task-api      - TaskRestApiService"
    echo "  notify        - NotifyService"
    echo "  frontend      - Frontend"
    echo ""
    echo "Example: $0 auth"
    exit 1
fi

SERVICE=$1

case $SERVICE in
    "auth")
        echo "Rebuilding AuthService..."
        docker build -t taskflow/auth-service:latest Backend/AuthService/
        minikube image load taskflow/auth-service:latest
        kubectl rollout restart deployment auth-service -n taskflow
        kubectl rollout status deployment/auth-service -n taskflow
        ;;
    "task-storage")
        echo "Rebuilding TaskStorageService..."
        docker build -t taskflow/task-storage-service:latest -f Backend/TaskStorageService/docker/Dockerfile Backend/TaskStorageService/
        minikube image load taskflow/task-storage-service:latest
        kubectl rollout restart deployment task-storage-service -n taskflow
        kubectl rollout status deployment/task-storage-service -n taskflow
        ;;
    "task-api")
        echo "Rebuilding TaskRestApiService..."
        docker build -t taskflow/task-rest-api-service:latest -f Backend/TaskRestApiService/docker/Dockerfile Backend/TaskRestApiService/
        minikube image load taskflow/task-rest-api-service:latest
        kubectl rollout restart deployment task-rest-api-service -n taskflow
        kubectl rollout status deployment/task-rest-api-service -n taskflow
        ;;
    "notify")
        echo "Rebuilding NotifyService..."
        docker build -t taskflow/notify-service:latest Backend/NotifyService/
        minikube image load taskflow/notify-service:latest
        kubectl rollout restart deployment notify-service -n taskflow 2>/dev/null || echo "NotifyService deployment not found"
        ;;
    "frontend")
        echo "Rebuilding Frontend..."
        docker build -t taskflow/frontend:latest Frontend/
        minikube image load taskflow/frontend:latest
        kubectl rollout restart deployment frontend -n taskflow
        kubectl rollout status deployment/frontend -n taskflow
        ;;
    *)
        echo "Unknown service: $SERVICE"
        echo "Available services: auth, task-storage, task-api, notify, frontend"
        exit 1
        ;;
esac

echo ""
echo "Service $SERVICE rebuilt and restarted successfully!"
echo ""
echo "Check pods status:"
echo "  kubectl get pods -n taskflow"
