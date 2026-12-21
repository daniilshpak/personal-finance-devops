# Architecture

The Personal Finance application runs on Azure Kubernetes Service (AKS), with infrastructure provisioned through Terraform, application delivery managed through GitOps, and centralized monitoring and alerting.

## 1. Infrastructure Architecture
```mermaid
%%{init: {"flowchart":{"nodeSpacing":24,"rankSpacing":32,"padding":9,"subGraphTitleMargin":{"bottom":18},"wrappingWidth":220}}}%%
flowchart LR
    User["User"]

    subgraph Azure["Microsoft Azure"]
        LB["Azure Load<br/>Balancer"]
        LB --> Traefik
        KV["Azure Key Vault"]
        DNS["Private DNS Zone<br/>linked to VNet"]

        subgraph VNet["VNet — 10.0.0.0/16"]
            subgraph AKSSubnet["AKS Subnet — 10.0.1.0/24"]
                subgraph AKS["Azure Kubernetes Service"]
                    Traefik["Traefik<br/>Ingress"]
                    FrontendService["Frontend<br/>Service"]
                    BackendService["Backend<br/>Service"]
                    Frontend["React Frontend<br/>Nginx"]
                    Backend["Node.js<br/>Backend"]
                    HPA["HPA"]
                    Migration["Database<br/>Migration Job"]
                    CSI["Secrets Store<br/>CSI Driver"]
                    Secrets["Kubernetes<br/>Secrets"]
                    CertManager["cert-manager"]

                    Traefik -->|"/"| FrontendService
                    Traefik -->|"/api"| BackendService
                    FrontendService --> Frontend
                    BackendService --> Backend
                    HPA -.->|Scales| Backend
                    CSI -->|Sync| Secrets
                    Secrets --> Backend
                    Secrets --> Migration
                    CertManager -.->|TLS| Traefik
                end
            end

            subgraph DBSubnet["Database Subnet — 10.0.2.0/24"]
                PostgreSQL["Azure PostgreSQL<br/>Flexible Server"]
            end
        end

        Backend -->|TLS / TCP 5432| PostgreSQL
        Migration -->|Migrations| PostgreSQL
        DNS -.- VNet
        CSI -->|Workload Identity| KV
    end

    User -->|HTTPS| LB
    Terraform["Terraform<br/>provisions Azure"] -.-> Azure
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
%%{init: {"flowchart":{"nodeSpacing":24,"rankSpacing":32,"padding":9,"wrappingWidth":130}}}%%
flowchart LR
    subgraph CI["1. PR Validation"]
        direction TB
        A[Developer] --> B[Pull Request]
        B --> C[Detect changes & validate]
        C --> D[Build & Trivy scan if required]
        D -->|Checks pass| E[Merge to main]
    end
    subgraph GITOPS["3. GitOps Delivery"]
        direction TB
        K[Update Helm image tags] --> L[Automated PR, checks & merge]
    end
    subgraph BUILD["2. Main Pipeline"]
        direction TB
        F[Detect changes & validate] --> G{Build required?}
        G -->|Yes| H[Selective build & Trivy scan]
        G -->|No| I[Skip builds]
        H -->|Publish| J[GHCR]
    end
    subgraph CD["4. Continuous Delivery"]
        direction TB
        M["Argo CD<br/>Tracks main"] -->|Render & sync| N["AKS workloads<br/>Pull from GHCR"]
    end
    CI --> BUILD
    BUILD -->|Images published| GITOPS
    GITOPS -.->|Tags only: skip builds| BUILD
    GITOPS -->|Merged to main| CD
    CI -.->|Helm changes on main| CD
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
