#!/bin/bash

# TaskFlow Services Restart Script
# This script restarts all TaskFlow deployments to use updated images

set -e

echo "Restarting TaskFlow deployments..."

# Check if kubectl is available and cluster is accessible
if ! kubectl cluster-info > /dev/null 2>&1; then
    echo "Cannot connect to Kubernetes cluster. Please check your kubectl configuration."
    exit 1
fi

# Check if taskflow namespace exists
if ! kubectl get namespace taskflow > /dev/null 2>&1; then
    echo "TaskFlow namespace does not exist. Please deploy TaskFlow first using:"
    echo "  cd k8s && ./deploy.sh"
    exit 1
fi

echo "Restarting AuthService..."
kubectl rollout restart deployment auth-service -n taskflow

echo "Restarting TaskStorageService..."
kubectl rollout restart deployment task-storage-service -n taskflow

echo "Restarting TaskRestApiService..."
kubectl rollout restart deployment task-rest-api-service -n taskflow

echo "Restarting NotifyService (if exists)..."
kubectl rollout restart deployment notify-service -n taskflow 2>/dev/null || echo "NotifyService deployment not found, skipping..."

echo "Restarting Frontend..."
kubectl rollout restart deployment frontend -n taskflow

echo ""
echo "All deployments restarted successfully!"
echo ""
echo "You can check the status with:"
echo "  kubectl get pods -n taskflow"
echo ""
echo "To watch the rollout progress:"
echo "  kubectl rollout status deployment/auth-service -n taskflow"
echo "  kubectl rollout status deployment/task-storage-service -n taskflow"
echo "  kubectl rollout status deployment/task-rest-api-service -n taskflow"
echo "  kubectl rollout status deployment/frontend -n taskflow"
