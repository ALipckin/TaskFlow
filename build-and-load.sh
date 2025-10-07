#!/bin/bash

# TaskFlow Docker Images Build and Load Script
# This script builds all TaskFlow Docker images and loads them into Minikube

set -e

echo "Starting TaskFlow Docker images build and load process..."

# Check if Minikube is running
if ! minikube status > /dev/null 2>&1; then
    echo "Minikube is not running. Please start Minikube first."
    exit 1
fi

echo "Minikube is running. Proceeding with build process..."

# Build AuthService
echo "Building AuthService..."
docker build -t taskflow/auth-service:latest Backend/AuthService/
if [ $? -eq 0 ]; then
    echo "AuthService built successfully"
else
    echo "Failed to build AuthService"
    exit 1
fi

# Build NotifyService
echo "Building NotifyService..."
docker build -t taskflow/notify-service:latest Backend/NotifyService/
if [ $? -eq 0 ]; then
    echo "NotifyService built successfully"
else
    echo "Failed to build NotifyService"
    exit 1
fi

# Build TaskRestApiService
echo "Building TaskRestApiService..."
docker build -t taskflow/task-rest-api-service:latest -f Backend/TaskRestApiService/docker/Dockerfile Backend/TaskRestApiService/
if [ $? -eq 0 ]; then
    echo "TaskRestApiService built successfully"
else
    echo "Failed to build TaskRestApiService"
    exit 1
fi

# Build TaskStorageService
echo "Building TaskStorageService..."
docker build -t taskflow/task-storage-service:latest -f Backend/TaskStorageService/docker/Dockerfile Backend/TaskStorageService/
if [ $? -eq 0 ]; then
    echo "TaskStorageService built successfully"
else
    echo "Failed to build TaskStorageService"
    exit 1
fi

# Build Frontend
echo "Building Frontend..."
docker build -t taskflow/frontend:latest Frontend/
if [ $? -eq 0 ]; then
    echo "Frontend built successfully"
else
    echo "Failed to build Frontend"
    exit 1
fi

echo "All Docker images built successfully!"

# Load images into Minikube
echo "Loading images into Minikube..."

echo "Loading AuthService..."
minikube image load taskflow/auth-service:latest

echo "Loading NotifyService..."
minikube image load taskflow/notify-service:latest

echo "Loading TaskRestApiService..."
minikube image load taskflow/task-rest-api-service:latest

echo "Loading TaskStorageService..."
minikube image load taskflow/task-storage-service:latest

echo "Loading Frontend..."
minikube image load taskflow/frontend:latest

echo "All images loaded into Minikube successfully!"

# Verify images in Minikube
echo "Verifying images in Minikube..."
minikube image ls | grep taskflow

echo ""
echo "Build and load process completed successfully!"
echo ""
echo "You can now deploy or restart your Kubernetes services:"
echo "  kubectl rollout restart deployment auth-service -n taskflow"
echo "  kubectl rollout restart deployment task-storage-service -n taskflow"
echo "  kubectl rollout restart deployment task-rest-api-service -n taskflow"
echo "  kubectl rollout restart deployment notify-service -n taskflow"
echo "  kubectl rollout restart deployment frontend -n taskflow"
echo ""
echo "Or run the full deployment:"
echo "  cd k8s && ./deploy.sh"
