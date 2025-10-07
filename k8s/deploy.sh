#!/bin/bash

# TaskFlow Kubernetes Deployment Script
# This script deploys all TaskFlow components to Kubernetes

set -e

echo "Starting TaskFlow deployment to Kubernetes..."

# Check kubectl availability
if ! command -v kubectl &> /dev/null; then
    echo "kubectl not found. Please install kubectl and try again."
    exit 1
fi

# Check cluster connection
if ! kubectl cluster-info &> /dev/null; then
    echo "No connection to Kubernetes cluster. Please check configuration."
    exit 1
fi

echo "Connection to Kubernetes cluster established"

# Create namespace
echo "Creating namespace..."
kubectl apply -f 00-namespace.yaml

# Apply secrets and configmaps
echo "Applying secrets and configmaps..."
kubectl apply -f 01-secrets-configmaps.yaml

# Deploy databases
echo "Deploying databases..."
kubectl apply -f 02-databases.yaml

# Wait for databases to be ready
echo "Waiting for databases to be ready..."
kubectl wait --for=condition=ready pod -l app=auth-db -n taskflow --timeout=300s
kubectl wait --for=condition=ready pod -l app=task-db -n taskflow --timeout=300s
kubectl wait --for=condition=ready pod -l app=redis -n taskflow --timeout=300s

# Deploy messaging (Kafka, Zookeeper)
echo "Deploying messaging system..."
kubectl apply -f 03-messaging.yaml

# Wait for Kafka to be ready
echo "Waiting for Kafka to be ready..."
kubectl wait --for=condition=ready pod -l app=zookeeper -n taskflow --timeout=300s
kubectl wait --for=condition=ready pod -l app=kafka -n taskflow --timeout=300s

# Deploy logging system
echo "Deploying logging system..."
kubectl apply -f 04-logging.yaml

# Wait for Elasticsearch to be ready
echo "Waiting for Elasticsearch to be ready..."
kubectl wait --for=condition=ready pod -l app=elasticsearch -n taskflow --timeout=300s

# Deploy services
echo "Deploying AuthService..."
kubectl apply -f 05-auth-service.yaml

echo "Deploying TaskStorageService..."
kubectl apply -f 06-task-storage-service.yaml

echo "Deploying TaskRestApiService..."
kubectl apply -f 07-task-rest-api-service.yaml

echo "Deploying NotifyService..."
kubectl apply -f 08-notify-service.yaml

# Deploy frontend
echo "Deploying Frontend..."
kubectl apply -f 09-frontend.yaml

# Apply Ingress
echo "Configuring Ingress..."
kubectl apply -f 10-ingress.yaml

# Check deployment status
echo "Checking deployment status..."
kubectl get pods -n taskflow

echo ""
echo "TaskFlow deployment completed!"
echo ""
echo "Useful commands:"
echo "   kubectl get pods -n taskflow                    # View pod status"
echo "   kubectl get services -n taskflow                # View services"
echo "   kubectl logs -f deployment/auth-service -n taskflow    # AuthService logs"
echo "   kubectl port-forward svc/frontend 3000:3000 -n taskflow # Frontend access"
echo ""
echo "Application access:"
echo "   Frontend:     http://taskflow.local"
echo "   API:          http://taskflow.local/api"
echo "   Auth:         http://taskflow.local/auth"
echo "   Kibana:       http://taskflow.local/kibana"
echo "   MailHog:      http://taskflow.local/mailhog"
echo ""
echo "   For development:"
echo "   Kibana:       http://dev.taskflow.local"
echo "   MailHog:      http://mail.taskflow.local"
echo ""
echo "Don't forget to add entries to /etc/hosts:"
echo "   127.0.0.1 taskflow.local"
echo "   127.0.0.1 dev.taskflow.local"
echo "   127.0.0.1 mail.taskflow.local"
