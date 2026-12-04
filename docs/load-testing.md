# Load Testing and Autoscaling

## Objective

Validate backend performance and Kubernetes Horizontal Pod
Autoscaler (HPA) behavior under increasing HTTP traffic.

## Test Environment

- Kubernetes: local Kind cluster
- Ingress Controller: Traefik
- Metrics provider: Metrics Server
- Load testing tool: k6
- Endpoint: GET /api/accounts
- Duration: 4 minutes
- Maximum configured virtual users: 100

## HPA Configuration

| Parameter | Value |
|---|---|
| Target workload | Backend Deployment |
| Minimum replicas | 1 |
| Maximum replicas | 5 |
| Target CPU utilization | 60% |
| CPU request per container | 100m |
| Scale-down stabilization window | 300 seconds |

## Test Results

| Metric | Result |
|---|---|
| Total HTTP requests | 121,266 |
| Average requests per second | 505.24 |
| Successful checks | 100% |
| Failed HTTP requests | 0% |
| Average response time | 5.3 ms |
| p95 response time | 12.14 ms |
| Maximum response time | 110.53 ms |
| Thresholds | Passed |

## Autoscaling Results

The HPA successfully increased the number of backend replicas
as CPU utilization exceeded the configured target.

Scale-up: 1 → 2 → 3 → 4 → 5 replicas.

After the load test finished, CPU utilization decreased and
the HPA scaled the deployment back to one replica.

Scale-down: 5 → 1 replica.

Kubernetes Events confirmed all scaling operations.

## Reproduce the Test

With the application deployed and Traefik port-forwarding active:

    k6 run tests/load/backend.js

Monitor autoscaling:

    kubectl get hpa -n finance -w

Inspect scaling events:

    kubectl describe hpa backend -n finance

## Conclusion

The backend remained available throughout the load test,
with no failed HTTP requests.

CPU-based horizontal autoscaling was successfully validated
in both directions.

These results represent a local test of a single API endpoint
and should not be treated as a production capacity benchmark.