#!/bin/bash

# TaskFlow Kubernetes Cleanup Script
# This script removes all TaskFlow resources from Kubernetes

set -e

echo "Starting TaskFlow cleanup from Kubernetes..."

# Check kubectl availability
if ! command -v kubectl &> /dev/null; then
    echo "kubectl not found."
    exit 1
fi

echo "Removing all TaskFlow resources..."

# Remove in reverse order
kubectl delete -f 10-ingress.yaml --ignore-not-found=true
kubectl delete -f 09-frontend.yaml --ignore-not-found=true
kubectl delete -f 08-notify-service.yaml --ignore-not-found=true
kubectl delete -f 07-task-rest-api-service.yaml --ignore-not-found=true
kubectl delete -f 06-task-storage-service.yaml --ignore-not-found=true
kubectl delete -f 05-auth-service.yaml --ignore-not-found=true
kubectl delete -f 04-logging.yaml --ignore-not-found=true
kubectl delete -f 03-messaging.yaml --ignore-not-found=true
kubectl delete -f 02-databases.yaml --ignore-not-found=true
kubectl delete -f 01-secrets-configmaps.yaml --ignore-not-found=true

# Wait for pods to be deleted
echo "Waiting for pods to be deleted..."
kubectl wait --for=delete pod --all -n taskflow --timeout=300s

# Delete namespace (this will also delete all PVCs)
kubectl delete -f 00-namespace.yaml --ignore-not-found=true

echo "TaskFlow cleanup completed!"
