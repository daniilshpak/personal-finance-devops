# Load Testing and Autoscaling

## Objective

Validate backend performance and Kubernetes Horizontal Pod
Autoscaler (HPA) behavior under increasing HTTP traffic
in both local and Azure environments.

## Test Environments

| Component | Local | Azure |
|---|---|---|
| Kubernetes | Kind | Azure Kubernetes Service (AKS) |
| Ingress Controller | Traefik | Traefik |
| Database | PostgreSQL | Azure Database for PostgreSQL Flexible Server |
| Metrics Provider | Metrics Server | Metrics Server |
| Authentication | None | Basic Auth |
| Load Testing Tool | k6 | k6 |

## Load Testing Scenario

- Endpoint: `GET /api/accounts`
- Duration: 4 minutes
- Maximum configured virtual users: 100
- Maximum acceptable HTTP failure rate: 1%
- Maximum acceptable p95 response time: 1 second

| Stage | Duration | Target Virtual Users |
|---|---:|---:|
| Initial ramp-up | 30 seconds | 20 |
| Increased load | 1 minute | 50 |
| Peak load ramp-up | 2 minutes | 100 |
| Ramp-down | 30 seconds | 0 |

## HPA Configuration

| Parameter | Value |
|---|---|
| Target workload | Backend Deployment |
| Minimum replicas | 1 |
| Maximum replicas | 5 |
| Target CPU utilization | 60% |
| CPU request per container | 100m |
| Scale-down stabilization window | 300 seconds |

## Performance Results

| Metric | Local | Azure |
|---|---:|---:|
| Total HTTP requests | 121,266 | 82,970 |
| Average requests per second | 505.24 | 345.66 |
| Successful checks | 100% | 100% |
| Failed HTTP requests | 0% | 0% |
| Average response time | 5.3 ms | 53.88 ms |
| p95 response time | 12.14 ms | 91.91 ms |
| Maximum response time | 110.53 ms | — |
| Thresholds | Passed | Passed |

## Autoscaling Results

### Local Environment

- Scale-up: 1 → 2 → 3 → 4 → 5 replicas.
- Scale-down: 5 → 1 replica.
- Kubernetes Events confirmed scaling operations.

### Azure Environment

- Scale-up: 1 → 2 → 4 → 5 replicas.
- Scale-down: 5 → 3 → 2 → 1 replica.
- All five backend pods reached the Running state.
- No container restarts were observed.

The HPA automatically increased the number of backend
replicas when CPU utilization exceeded the configured target.

After the load test finished, CPU utilization decreased
and the HPA returned the deployment to one replica.

## Monitoring

During Azure load testing, the following tools were used:

- k6 — HTTP traffic generation and performance measurement.
- Kubernetes HPA — replica scaling and CPU utilization.
- K9s — real-time pod status and resource observation.
- Prometheus — application and infrastructure metrics collection.
- Grafana — visualization of backend performance and availability.

The Grafana dashboard provided visibility into request rate,
response latency, HTTP error rate, CPU and memory usage,
PostgreSQL connections, and service availability.

## Reproduce the Test

### Local Environment

With the application deployed and Traefik port-forwarding active:

```bash
k6 run tests/load/backend.js
```

### Azure Environment

Configure the application URL and Basic Auth credentials:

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

### Monitor Autoscaling

Watch HPA behavior:

```bash
kubectl get hpa -n finance -w
```

Inspect scaling events:

```bash
kubectl describe hpa backend -n finance
```

Observe backend pods:

```bash
k9s -n finance
```

## Conclusion

The backend remained available throughout both load tests,
processing a combined total of 204,236 HTTP requests
with zero failed HTTP requests.

CPU-based horizontal autoscaling was successfully validated
in both directions in local and Azure environments.

The Azure deployment achieved an average throughput of
345.66 requests per second with a p95 response time
of 91.91 ms.

Both environments successfully passed the configured
performance thresholds.

These results represent a specific load scenario against
a single API endpoint, not the maximum production capacity.

Local and Azure response times are not directly comparable
due to differences in infrastructure, network latency,
TLS, and authentication.