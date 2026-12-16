# Local Kubernetes Deployment

The application can be deployed locally using Kind and Helm without requiring an Azure subscription or cloud resources.

## Docker Compose Quick Start

For local container integration without Kubernetes, run the following from the repository root.

**1. Create the local environment configuration:**

```bash
cp .env.example .env
```

**2. Configure the required environment variables in `.env`, then start the application:**

```bash
docker compose up --build -d
```

Check the container status:

```bash
docker compose ps
```

Open `http://localhost:8080` in a browser.

## Environment Overview

| Component | Configuration |
| --- | --- |
| Kubernetes | Kind |
| Container images | Locally built Docker images |
| Deployment | Helm |
| Database | PostgreSQL StatefulSet |
| Persistent storage | 1 GiB |
| Ingress | Traefik |
| Autoscaling | Horizontal Pod Autoscaler (HPA) |
| Resource metrics | Metrics Server |
| Secret management | Kubernetes Secrets |

## Prerequisites

- Docker
- Kind
- kubectl
- Helm
- k6 (optional, for load testing)

Run the following commands from the repository root.

## 1. Create the Kubernetes Cluster

```bash
kind create cluster --name finance-local
kubectl create namespace finance
```

## 2. Build and Load Container Images

```bash
docker build -t finance-frontend:local ./client
docker build -t finance-backend:local ./server
docker build --target migration -t finance-migration:local ./server

kind load docker-image \
  finance-frontend:local \
  finance-backend:local \
  finance-migration:local \
  --name finance-local
```

Images are loaded directly into the Kind cluster without using an external container registry.

## 3. Install Traefik

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update

helm upgrade --install traefik traefik/traefik \
  --version 43.0.0 \
  --namespace traefik \
  --create-namespace \
  -f helm/traefik/values-local.yaml
```

Traefik uses a ClusterIP Service and is accessed through port forwarding.

## 4. Install Metrics Server

```bash
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm repo update

helm upgrade --install metrics-server metrics-server/metrics-server \
  --version 3.14.0 \
  --namespace kube-system \
  -f helm/metrics-server/values-local.yaml
```

Verify metrics availability:

```bash
kubectl top nodes
```

Metrics Server provides resource metrics required by the HPA.

The `--kubelet-insecure-tls` setting is intended for local development only and must not be used in production.

## 5. Configure Database Credentials

```bash
DB_USER=finance_user
DB_PASSWORD=$(openssl rand -hex 24)

kubectl create secret generic finance-db-secret \
  --namespace finance \
  --from-literal=POSTGRES_USER="$DB_USER" \
  --from-literal=POSTGRES_PASSWORD="$DB_PASSWORD" \
  --from-literal=DATABASE_URL="postgresql://${DB_USER}:${DB_PASSWORD}@postgresql:5432/finance_db"

unset DB_USER DB_PASSWORD
```

Database credentials are generated locally and are not committed to Git.

## 6. Deploy the Application

```bash
helm lint ./helm/finance -f helm/finance/values-local.yaml

helm upgrade --install finance ./helm/finance \
  --namespace finance \
  -f helm/finance/values-local.yaml
```

Local configuration: [values-local.yaml](../helm/finance/values-local.yaml).

## 7. Validate the Deployment

```bash
kubectl get pods,svc,ingress,pvc,hpa -n finance
kubectl get jobs -n finance
```

Verify that:

- Application Pods are ready.
- PostgreSQL is running with persistent storage.
- The database migration Job has completed successfully.
- The HPA receives resource metrics.

## 8. Access the Application

Add the following entry to `/etc/hosts`:

```text
127.0.0.1 finance.test
```

Start port forwarding:

```bash
kubectl port-forward svc/traefik 8080:80 -n traefik
```

Open `http://finance.test:8080` in a browser.

Verify API availability:

```bash
curl -i http://finance.test:8080/api/accounts
```

## 9. Load Testing

See [Load Testing and Autoscaling](load-testing.md) for test procedures and performance results.

## 10. Cleanup

Remove the application:

```bash
helm uninstall finance -n finance
```

Permanently remove the local cluster and its data:

```bash
kind delete cluster --name finance-local
```

## Environment Differences

| Component | Local | Azure |
| --- | --- | --- |
| Kubernetes | Kind | AKS |
| Container images | Local builds | GHCR |
| Deployment | Helm | Helm + Argo CD |
| Database | PostgreSQL StatefulSet | Azure PostgreSQL Flexible Server |
| Secret management | Kubernetes Secrets | Azure Key Vault |
| Application access | HTTP and port forwarding | HTTPS and public Ingress |

See [Azure Deployment](azure-deployment.md) for cloud infrastructure configuration.
