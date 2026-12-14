# Architecture

The Personal Finance application runs on Azure Kubernetes Service (AKS), with infrastructure provisioned through Terraform, application delivery managed through GitOps, and centralized monitoring and alerting.

## 1. Infrastructure Architecture

```mermaid
flowchart TB
    User["User"]

    subgraph Azure["Microsoft Azure"]
        LB["Azure Load Balancer"]
        KV["Azure Key Vault"]
        DNS["Private DNS Zone"]

        subgraph VNet["Virtual Network — 10.0.0.0/16"]
            subgraph AKSSubnet["AKS Subnet — 10.0.1.0/24"]
                subgraph AKS["Azure Kubernetes Service"]
                    Traefik["Traefik Ingress Controller"]
                    Frontend["React Frontend"]
                    Backend["Node.js Backend"]
                    HPA["Horizontal Pod Autoscaler"]
                    Migration["Database Migration Job"]
                    CSI["Secrets Store CSI Driver"]

                    Traefik -->|"/"| Frontend
                    Traefik -->|"/api"| Backend
                    HPA -.->|Scales| Backend
                    CSI -->|Secrets| Backend
                    CSI -->|Secrets| Migration
                end
            end

            subgraph DBSubnet["Database Subnet — 10.0.2.0/24"]
                PostgreSQL["Azure PostgreSQL Flexible Server"]
            end
        end

        LB --> Traefik
        Backend -->|PostgreSQL connection| PostgreSQL
        Migration -->|Schema migrations| PostgreSQL
        DNS -.->|Private DNS resolution| VNet
        CSI -->|Workload Identity| KV
    end

    User -->|HTTPS| LB
    Terraform["Terraform"] -.->|Provisions infrastructure| Azure
```

### Infrastructure Design

| Component | Responsibility |
|---|---|
| Terraform | Reproducible Azure infrastructure provisioning |
| AKS | Container orchestration and workload management |
| Traefik | HTTPS traffic routing to application services |
| cert-manager | TLS certificate management |
| PostgreSQL Flexible Server | Managed database with private network access |
| Azure Key Vault | Centralized secret storage |
| Workload Identity | Credential-free authentication to Azure resources |
| Horizontal Pod Autoscaler | Automatic backend scaling based on CPU utilization |

The database is accessible through the private network without a public endpoint. Application workloads retrieve secrets through Azure Workload Identity and the Secrets Store CSI Driver.

## 2. CI/CD and GitOps Architecture

```mermaid
flowchart TD
    Developer["Developer"] --> PR["Pull Request"]
    PR --> CI["GitHub Actions"]

    CI --> Checks["Application Tests, Security Checks and Helm Validation"]
    Checks --> Merge["Merge to Main"]
    Merge --> Detect["Detect Component Changes"]

    Detect -->|Application changes| Build["Build Required Docker Images"]
    Detect -->|Documentation or image tag changes| Skip["Skip Unnecessary Builds"]

    Build --> Trivy["Trivy Vulnerability Scan"]
    Trivy -->|Passed| GHCR["GitHub Container Registry"]
    GHCR --> Update["Update Helm Image Tags"]
    Update --> GitOpsPR["Automated GitOps Pull Request"]
    GitOpsPR --> Git["Main Branch"]

    Git --> ArgoCD["Argo CD"]
    ArgoCD --> Helm["Render Helm Charts"]
    Helm --> AKS["Synchronize Kubernetes Resources"]
    GHCR -->|Container images| AKS
```

### Delivery Design

- Pull requests are validated before merging.
- Container images are built selectively based on component changes.
- Security gates block vulnerable dependencies and container images.
- Image tags are updated through automated GitOps pull requests.
- Argo CD reconciles the cluster with the desired state stored in Git.
- Database migrations execute before application workloads are updated.

See [GitOps and CI/CD](gitops.md) for implementation details and pipeline optimization results.

## 3. Monitoring and Alerting Architecture

```mermaid
flowchart LR
    Backend["Backend Metrics"]
    Nodes["Node Exporter"]
    KSM["kube-state-metrics"]
    PGExporter["PostgreSQL Exporter"]
    PostgreSQL["Azure PostgreSQL"]

    PostgreSQL -->|Database metrics| PGExporter

    Backend --> Prometheus["Prometheus"]
    Nodes --> Prometheus
    KSM --> Prometheus
    PGExporter --> Prometheus

    Prometheus --> Grafana["Grafana Dashboards"]
    Prometheus -->|Alerting rules| Alertmanager["Alertmanager"]
    Alertmanager -->|Notifications| Telegram["Telegram"]

    KV["Azure Key Vault"] -->|Telegram bot token via CSI| Alertmanager
    Prometheus --> Storage["Persistent Storage — 10 GiB"]
```

### Observability Design

| Component | Responsibility |
|---|---|
| Prometheus | Metrics collection, storage, and alert evaluation |
| Grafana | Application and infrastructure visualization |
| Node Exporter | Node-level resource metrics |
| kube-state-metrics | Kubernetes resource state metrics |
| PostgreSQL Exporter | Database performance and availability metrics |
| Alertmanager | Alert grouping, routing, and notifications |
| Telegram | Delivery of operational alerts |

Prometheus retains metrics for seven days using persistent storage. Monitoring covers application performance, Kubernetes workloads, node resources, and database health.

## Related Documentation

- [Azure Deployment](azure-deployment.md)
- [Local Kubernetes Deployment](local-kubernetes.md)
- [GitOps and CI/CD](gitops.md)
- [Load Testing and Autoscaling](load-testing.md)
- [Troubleshooting](troubleshooting.md)