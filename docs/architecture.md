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
                    FrontendService["Frontend Service"]
                    BackendService["Backend Service"]
                    Frontend["React Frontend / Nginx"]
                    Backend["Node.js Backend"]
                    HPA["Horizontal Pod Autoscaler"]
                    Migration["Database Migration Job"]
                    CSI["Secrets Store CSI Driver"]
                    Secrets["Kubernetes Secrets"]
                    CertManager["cert-manager"]

                    Traefik -->|"/"| FrontendService
                    Traefik -->|"/api"| BackendService
                    FrontendService --> Frontend
                    BackendService --> Backend
                    HPA -.->|Scales| Backend
                    CSI -->|Synchronizes| Secrets
                    Secrets --> Backend
                    Secrets --> Migration
                    CertManager -.->|Manages TLS certificates| Traefik
                end
            end

            subgraph DBSubnet["Database Subnet — 10.0.2.0/24"]
                PostgreSQL["Azure PostgreSQL Flexible Server"]
            end
        end

        LB --> Traefik
        Backend -->|TLS / TCP 5432| PostgreSQL
        Migration -->|Schema migrations| PostgreSQL
        DNS -.-|VNet Link| VNet
        CSI -->|Authenticated secret retrieval| KV
    end

    User -->|HTTPS| LB
    Terraform["Terraform"] -.->|Provisions infrastructure| Azure
```

### Infrastructure Design

| Component | Responsibility |
| --- | --- |
| Terraform | Reproducible Azure infrastructure provisioning |
| AKS | Container orchestration and workload management |
| Azure Load Balancer | External traffic delivery to the ingress controller |
| Traefik | HTTPS traffic routing to application services |
| cert-manager | TLS certificate management |
| PostgreSQL Flexible Server | Managed database with private network access |
| Private DNS Zone | Private database hostname resolution |
| Azure Key Vault | Centralized secret storage |
| Workload Identity | Authentication to Azure resources without stored client credentials |
| Horizontal Pod Autoscaler | Automatic backend scaling based on CPU utilization |

The database is accessible through the private network without a public endpoint. Application workloads access secrets from Azure Key Vault through the Secrets Store CSI Driver, authenticated using Azure Workload Identity.

AKS uses Azure CNI Overlay, with a separate address range for Kubernetes Pods.

## 2. CI/CD and GitOps Architecture
```mermaid
flowchart TD
    A["Developer"] --> B["Pull Request"]

    subgraph CI["1. PR Validation"]
        C["Change Detection & Validation"]
        D["Build & Trivy Scan if Required"]
        C --> D
    end

    B --> C
    D -->|Checks passed| E["Merge to Main"]

    subgraph BUILD["2. Main Pipeline"]
        F["Change Detection & Validation"]
        G{"Build Required?"}
        H["Selective Builds & Trivy Scan"]
        F --> G
        G -->|Yes| H
        G -->|No| I["Skip Image Builds"]
    end

    E --> F
    H -->|Publish images| J["GHCR"]

    subgraph GITOPS["3. GitOps Delivery"]
        K["Update Helm Image Tags"]
        L["Automated PR, Checks & Merge"]
        K --> L
    end

    H -->|After publication| K
    L -.->|GitOps-only update| F

    subgraph CD["4. Continuous Delivery"]
        M["Argo CD"]
        N["AKS Workloads"]
        M -->|Render & synchronize| N
    end

    E --> M
    L --> M
    N -.->|Pull images| J
```

### Delivery Design

- **Automated validation** — pull request checks, Helm and Terraform validation, and mandatory dependency and container vulnerability scanning.
- **Selective builds** — only affected application components are rebuilt.
- **GitOps delivery** — automated image tag updates and continuous reconciliation through Argo CD.
- **Ordered deployments** — database migrations complete before application workloads are updated.

Documentation-only and image-tag-only changes skip image builds when no undelivered application changes exist.

See [GitOps and CI/CD](gitops.md) for implementation details and pipeline optimization results.

## 3. Monitoring and Alerting Architecture
```mermaid
flowchart LR
    Backend["Backend Metrics"]
    Nodes["Node Exporter"]
    KSM["kube-state-metrics"]
    PGExporter["PostgreSQL Exporter"]
    PostgreSQL["Azure PostgreSQL"]
    Prometheus["Prometheus"]
    Grafana["Grafana Dashboards"]
    Alertmanager["Alertmanager"]
    Telegram["Telegram"]
    KV["Azure Key Vault"]
    Storage["Persistent Storage — 10 GiB"]

    PGExporter -->|Queries database| PostgreSQL

    Prometheus -->|Scrapes metrics| Backend
    Prometheus -->|Scrapes metrics| Nodes
    Prometheus -->|Scrapes metrics| KSM
    Prometheus -->|Scrapes metrics| PGExporter

    Grafana -->|Queries metrics| Prometheus
    Prometheus -->|Alerts| Alertmanager
    Alertmanager -->|Notifications| Telegram

    KV -->|Telegram bot token via CSI| Alertmanager
    KV -->|Database password via CSI| PGExporter
    Prometheus -->|Stores time-series data| Storage
```

### Observability Design

| Component | Responsibility |
| --- | --- |
| Prometheus | Metrics collection, storage, and alert evaluation |
| Grafana | Application and infrastructure visualization |
| Node Exporter | Node-level resource metrics |
| kube-state-metrics | Kubernetes resource state metrics |
| PostgreSQL Exporter | Database performance and availability metrics |
| Alertmanager | Alert grouping, routing, and notifications |
| Telegram | Delivery of operational alerts |

Prometheus retains metrics for seven days using persistent storage. Monitoring covers application performance, Kubernetes workloads, node resources, and database health.

<p align="center">
  <img src="images/telegram-alerts.png" alt="Alertmanager Telegram firing and resolved notifications" width="450">
</p>

<p align="center"><em>Controlled integration test demonstrating firing and resolved notifications.</em></p>

See the [Alertmanager configuration example](examples/alertmanager-config.yaml). A valid Telegram chat ID is required before use.

## 4. Security and Operational Safeguards

- **Vulnerability management** — mandatory dependency and container vulnerability checks, daily scheduled image scanning, and remediation of vulnerable dependencies inherited from the original application.
- **Container hardening** — non-root backend and migration containers.
- **Private networking** — PostgreSQL connectivity without a public database endpoint.
- **Secret management** — Azure Key Vault integration through the Secrets Store CSI Driver.
- **Least-privilege access** — dedicated workload identities with secret-level permissions and separate database roles for application operations and schema migrations.
- **Encrypted traffic** — HTTPS termination with automated certificate management.
- **Repository protection** — branch protection and mandatory pull request validation.

Application health is checked through startup, readiness and liveness probes. Database readiness is checked before migrations. Managed PostgreSQL backups retain data for seven days. See [Azure deployment](azure-deployment.md#7-infrastructure-trade-offs) for recovery limitations and [GitOps](gitops.md#4-pipeline-security) for pipeline controls.

## Related Documentation

- [Azure Deployment](azure-deployment.md)
- [Local Kubernetes Deployment](local-kubernetes.md)
- [GitOps and CI/CD](gitops.md)
- [Load Testing and Autoscaling](load-testing.md)
- [Troubleshooting](troubleshooting.md)
