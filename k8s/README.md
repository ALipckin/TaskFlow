# TaskFlow Kubernetes Manifests

This directory contains Kubernetes manifests for deploying the TaskFlow task management system.

## Architecture

TaskFlow consists of the following components:

### Microservices
- **AuthService** - Authentication and authorization service (port 8081)
- **TaskStorageService** - gRPC service for task storage (port 50051)
- **TaskRestApiService** - REST API service (port 8080)
- **NotifyService** - Notification service via Kafka
- **Frontend** - Vue.js application (port 3000)

### Infrastructure
- **PostgreSQL** - Two databases (auth-db on port 5435, task-db on port 5432)
- **Redis** - Caching (port 6379)
- **Apache Kafka + Zookeeper** - Messaging system
- **Elasticsearch + Kibana** - Logging and monitoring system
- **Fluentd** - Log collection and processing
- **MailHog** - Email notification testing

## Manifest Files

| File | Description |
|------|-------------|
| `00-namespace.yaml` | Namespace for resource isolation |
| `01-secrets-configmaps.yaml` | Secrets and configurations |
| `02-databases.yaml` | PostgreSQL and Redis |
| `03-messaging.yaml` | Kafka and Zookeeper |
| `04-logging.yaml` | Elasticsearch, Kibana, Fluentd |
| `05-auth-service.yaml` | Authentication service |
| `06-task-storage-service.yaml` | gRPC task storage service |
| `07-task-rest-api-service.yaml` | REST API service |
| `08-notify-service.yaml` | Notification service + MailHog |
| `09-frontend.yaml` | Vue.js frontend |
| `10-ingress.yaml` | Ingress for external access |

## Quick Deployment

### Prerequisites

1. **Kubernetes cluster** - Minikube, Docker Desktop, or cloud cluster
2. **kubectl** - Configured to work with the cluster
3. **NGINX Ingress Controller** - For traffic routing

```bash
# Install NGINX Ingress Controller (for Minikube)
minikube addons enable ingress

# Or for other clusters
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
```

### Deployment

```bash
# Navigate to manifests directory
cd k8s

# Run automatic deployment
./deploy.sh
```

### Manual Deployment

```bash
# Apply manifests in correct order
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-secrets-configmaps.yaml
kubectl apply -f 02-databases.yaml

# Wait for databases to be ready
kubectl wait --for=condition=ready pod -l app=auth-db -n taskflow --timeout=300s
kubectl wait --for=condition=ready pod -l app=task-db -n taskflow --timeout=300s
kubectl wait --for=condition=ready pod -l app=redis -n taskflow --timeout=300s

# Continue with other components
kubectl apply -f 03-messaging.yaml
kubectl apply -f 04-logging.yaml
kubectl apply -f 05-auth-service.yaml
kubectl apply -f 06-task-storage-service.yaml
kubectl apply -f 07-task-rest-api-service.yaml
kubectl apply -f 08-notify-service.yaml
kubectl apply -f 09-frontend.yaml
kubectl apply -f 10-ingress.yaml
```

## Application Access

### Main URLs

After deployment, add to `/etc/hosts`:
```
127.0.0.1 taskflow.local
127.0.0.1 dev.taskflow.local
127.0.0.1 mail.taskflow.local
```

- **Frontend**: http://taskflow.local
- **API**: http://taskflow.local/api
- **Auth**: http://taskflow.local/auth
- **Kibana**: http://taskflow.local/kibana
- **MailHog**: http://taskflow.local/mailhog

### Development URLs

- **Kibana**: http://dev.taskflow.local
- **MailHog**: http://mail.taskflow.local

### Port Forward (alternative access)

```bash
# Frontend
kubectl port-forward svc/frontend 3000:3000 -n taskflow

# API
kubectl port-forward svc/task-rest-api-service 8080:8080 -n taskflow

# Kibana
kubectl port-forward svc/kibana 5601:5601 -n taskflow

# MailHog
kubectl port-forward svc/mailhog 8025:8025 -n taskflow
```

## Monitoring and Debugging

### View Status

```bash
# All pods
kubectl get pods -n taskflow

# All services
kubectl get services -n taskflow

# Ingress
kubectl get ingress -n taskflow

# PersistentVolumes
kubectl get pv,pvc -n taskflow
```

### Logs

```bash
# Logs for specific service
kubectl logs -f deployment/auth-service -n taskflow
kubectl logs -f deployment/task-storage-service -n taskflow
kubectl logs -f deployment/task-rest-api-service -n taskflow

# Logs for all pods with label
kubectl logs -f -l app=auth-service -n taskflow
```

### Debugging

```bash
# Connect to pod
kubectl exec -it deployment/auth-service -n taskflow -- /bin/sh

# Describe resource
kubectl describe pod <pod-name> -n taskflow
kubectl describe service <service-name> -n taskflow
```

## Configuration

### Secrets

Secrets are configured in `01-secrets-configmaps.yaml`. Values are base64 encoded:

- **auth-db-user**: `root`
- **auth-db-password**: `root`
- **auth-db-name**: `auth_db`
- **task-db-user**: `user`
- **task-db-password**: `password`
- **task-db-name**: `mydb`
- **jwt-secret**: `taskflow-jwt-secret-key`

### ConfigMaps

Application configuration in `01-secrets-configmaps.yaml`:

- Kafka: `kafka:9092`
- Redis: `redis:6379`
- gRPC port: `50051`
- API port: `8080`
- Frontend port: `3000`

## Scaling

### Horizontal Scaling

```bash
# Increase number of replicas
kubectl scale deployment auth-service --replicas=3 -n taskflow
kubectl scale deployment task-storage-service --replicas=3 -n taskflow
kubectl scale deployment task-rest-api-service --replicas=3 -n taskflow
```

### Resources

Each service has configured resource limits:

- **Requests**: Minimum guaranteed resources
- **Limits**: Maximum available resources

## Cleanup

```bash
# Automatic cleanup
./cleanup.sh

# Or manual deletion
kubectl delete namespace taskflow
```

## Creating Docker Images

Before deployment, you need to create Docker images for each service:

```bash
# AuthService
cd Backend/AuthService
docker build -t taskflow/auth-service:latest .

# TaskStorageService
cd ../TaskStorageService
docker build -t taskflow/task-storage-service:latest -f docker/Dockerfile .

# TaskRestApiService
cd ../TaskRestApiService
docker build -t taskflow/task-rest-api-service:latest -f docker/Dockerfile .

# NotifyService
cd ../NotifyService
docker build -t taskflow/notify-service:latest .

# Frontend
cd ../../Frontend
docker build -t taskflow/frontend:latest .
```

## Notes

1. **Persistent Volumes**: Database and Elasticsearch data is stored in PVCs
2. **Health Checks**: Readiness and liveness probes are configured
3. **Init Containers**: Ensure proper startup sequence
4. **Resource Limits**: CPU and memory limits configured for stable operation
5. **CORS**: Configured in Ingress for frontend-API communication
