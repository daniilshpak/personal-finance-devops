# Load Testing and Autoscaling

Load testing validates backend performance, availability, and CPU-based horizontal autoscaling in both local and Azure Kubernetes environments.

## 1. Test Environments

| Component | Local | Azure |
| --- | --- | --- |
| Kubernetes | Kind | Azure Kubernetes Service (AKS) |
| Ingress | Traefik | Traefik |
| Database | PostgreSQL StatefulSet | Azure PostgreSQL Flexible Server |
| Resource metrics | Metrics Server | Metrics Server |
| Authentication | None | Basic Authentication |
| Load testing | k6 | k6 |

## 2. Load Testing Scenario

| Parameter | Configuration |
| --- | --- |
| Endpoint | GET /api/accounts |
| Duration | 4 minutes |
| Peak virtual users | 100 |
| HTTP failure rate threshold | < 1% |
| p95 response time threshold | < 1,000 ms |
| Request interval | 100 ms sleep between iterations |
| Expected HTTP status | 200 |

### Load Profile

| Stage | Duration | Target Virtual Users |
| --- | ---: | ---: |
| Initial ramp-up | 30s | 20 |
| Increased load | 60s | 50 |
| Peak load ramp-up | 120s | 100 |
| Ramp-down | 30s | 0 |

Test implementation: [backend.js](../tests/load/backend.js).

## 3. Autoscaling Configuration

The Horizontal Pod Autoscaler (HPA) adjusts backend replicas based on CPU utilization.

| Parameter | Configuration |
| --- | --- |
| Target workload | Backend Deployment |
| Minimum replicas | 1 |
| Maximum replicas | 5 |
| Target CPU utilization | 60% |
| CPU request per container | 100m |
| Scale-down stabilization window | 300s (Kubernetes default) |

Configuration: [backend-hpa.yaml](../helm/finance/templates/backend-hpa.yaml).

## 4. Performance Results

| Metric | Local | Azure |
| --- | ---: | ---: |
| Total HTTP requests | 121,266 | 82,970 |
| Average requests per second | 505.24 | 345.66 |
| Successful checks | 100% | 100% |
| Failed HTTP requests | 0% | 0% |
| Average response time | 5.30 ms | 53.88 ms |
| p95 response time | 12.14 ms | 91.91 ms |
| Maximum response time | 110.53 ms | — |
| Performance thresholds | Passed | Passed |

**Key results:**

- Processed 204,236 HTTP requests across both environments with zero failed requests.
- Achieved 345.66 requests per second in Azure.
- Maintained an Azure p95 response time below 100 ms.
- Passed all configured performance thresholds.

![Azure k6 load test results](images/k6-azure-load-test.png)

*Recorded Azure load test: 82,970 requests, zero failures, and 91.91 ms p95 latency.*

## 5. Autoscaling Results

| Environment | Scale-up | Scale-down |
| --- | --- | --- |
| Local | 1 → 2 → 3 → 4 → 5 | 5 → 1 |
| Azure | 1 → 2 → 4 → 5 | 5 → 3 → 2 → 1 |

The HPA increased backend replicas as CPU utilization exceeded the configured target and returned the deployment to one replica after the load decreased.

Additional validation:

- Kubernetes Events confirmed scaling operations in the local environment.
- All five backend Pods reached the Running state in Azure.
- No container restarts were observed during Azure testing.

![Horizontal Pod Autoscaler output](images/hpa-scaling.png)

*Recorded Azure HPA output during load testing and recovery.*

![K9s backend workloads](images/k9s-scaled-workloads.png)

*Five backend Pods running during Azure load testing.*

## 6. Monitoring

The following tools were used to observe Azure load testing:

| Tool | Responsibility |
| --- | --- |
| k6 | Traffic generation and performance measurement |
| Kubernetes HPA | CPU utilization and replica scaling |
| K9s | Real-time Pod and resource observation |
| Prometheus | Application and infrastructure metrics |
| Grafana | Metrics visualization |

The Grafana dashboard provided visibility into request rate, response latency, HTTP error rate, CPU and memory usage, PostgreSQL connections, and service availability.

Dashboard configuration: [finance-overview.yaml](../helm/monitoring/dashboards/finance-overview.yaml).

## 7. Reproduce the Test

Run the following commands from the repository root with k6 installed.

### Local Environment

Ensure the application is deployed and Traefik port forwarding is active.

```bash
k6 run tests/load/backend.js
```

See [Local Kubernetes Deployment](local-kubernetes.md) for environment setup.

### Azure Environment

Configure the application URL and Basic Authentication credentials.

The following commands use Zsh syntax.

```bash
export BASE_URL="https://finance-devops.cloud"
export BASIC_AUTH_USER="admin"
read -rs "BASIC_AUTH_PASSWORD?Password: "
export BASIC_AUTH_PASSWORD
```

Run the load test:

```bash
k6 run tests/load/backend.js
```

Remove the environment variables after testing:

```bash
unset BASIC_AUTH_PASSWORD BASIC_AUTH_USER BASE_URL
```

### Observe Autoscaling

Watch HPA behavior:

```bash
kubectl get hpa -n finance -w
```

Inspect scaling events:

```bash
kubectl describe hpa backend -n finance
```

Observe backend Pods:

```bash
k9s -n finance
```

## 8. Test Limitations

- Results represent individual test executions rather than averaged benchmarks.
- Testing covers a single read-only API endpoint, not the entire application.
- Results do not establish maximum production capacity.
- Local and Azure response times are not directly comparable due to differences in infrastructure, network latency, TLS, and authentication.
- Horizontal Pod autoscaling was validated, but cluster-level autoscaling was not tested.
