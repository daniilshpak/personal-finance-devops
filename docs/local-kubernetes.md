# Local Kubernetes Deployment

## Prerequisites

- Docker
- Kind
- kubectl
- Helm
- k6 (optional, for load testing)

## 1. Create a Kubernetes Cluster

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

## 3. Install Traefik

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update

helm upgrade --install traefik traefik/traefik \
  --version 43.0.0 \
  --namespace traefik \
  --create-namespace \
  -f infrastructure/local/traefik-values.yaml
```

## 4. Install Metrics Server

```bash
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm repo update

helm upgrade --install metrics-server metrics-server/metrics-server \
  --version 3.14.0 \
  --namespace kube-system \
  -f infrastructure/local/metrics-server-values.yaml
```

Verify metrics availability:

```bash
kubectl top nodes
```

Metrics may take a short time to become available.

The insecure kubelet TLS setting is intended for local
development only and must not be used in production.

## 5. Create Database Credentials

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

Database credentials are generated locally and are not
stored in the Git repository.

## 6. Deploy the Application

```bash
helm lint ./helm/finance -f helm/finance/values-local.yaml

helm upgrade --install finance ./helm/finance \
  --namespace finance \
  -f helm/finance/values-local.yaml
```

## 7. Verify the Deployment

```bash
kubectl get pods,svc,ingress,pvc,hpa -n finance
kubectl get jobs -n finance
```

Ensure that application pods are ready and the database
migration job has completed successfully.

## 8. Access the Application

Add the following entry to the local hosts file:

```text
127.0.0.1 finance.test
```

Start port forwarding:

```bash
kubectl port-forward svc/traefik 8080:80 -n traefik
```

Open http://finance.test:8080 in a browser.

Verify API availability:

```bash
curl -i http://finance.test:8080/api/accounts
```

## 9. Load Testing

See [Load Testing and Autoscaling](load-testing.md)
for instructions and validated test results.

## 10. Cleanup

Remove the application while retaining database storage
and credentials:

```bash
helm uninstall finance -n finance
```

To permanently remove the entire local cluster and its data:

```bash
kind delete cluster --name finance-local
```