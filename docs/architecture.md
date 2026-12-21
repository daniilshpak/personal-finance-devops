# Architecture

The Personal Finance application runs on Azure Kubernetes Service (AKS), with infrastructure provisioned through Terraform, application delivery managed through GitOps, and centralized monitoring and alerting.

## 1. Infrastructure Architecture
```mermaid
%%{init: {"flowchart":{"nodeSpacing":52,"rankSpacing":14,"padding":5,"subGraphTitleMargin":{"bottom":18},"wrappingWidth":165}}}%%
flowchart LR
    User["User"]

    subgraph Azure["Microsoft Azure"]
        LB["Azure Load<br/>Balancer"]
        LB --> Traefik
        KV["Azure<br/>Key Vault"]
        DNS["Private DNS Zone<br/>VNet link"]

        subgraph VNet["VNet — 10.0.0.0/16"]
            subgraph AKSSubnet["AKS Subnet — 10.0.1.0/24"]
                subgraph AKS["AKS"]
                    Traefik["Traefik<br/>Ingress"]
                    FrontendService["Frontend<br/>Service"]
                    BackendService["Backend<br/>Service"]
                    Frontend["React<br/>Frontend<br/>Nginx"]
                    Backend["Node.js<br/>Backend"]
                    HPA["HPA"]
                    Migration["Database<br/>Migration<br/>Job"]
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

            subgraph DBSubnet["DB Subnet — 10.0.2.0/24"]
                PostgreSQL["Azure<br/>PostgreSQL<br/>Flexible Server"]
            end
        end

        Backend -->|TLS / TCP<br/>5432| PostgreSQL
        Migration --> PostgreSQL
        DNS -.- VNet
        KV -->|Secrets via<br/>Workload Identity| CSI
    end

    User -->|HTTPS| LB
    Terraform["Terraform<br/>provisions<br/>Azure"] -.-> Azure
    style Azure fill:#182332,stroke:#657991,color:#f1f5f9
    style VNet fill:#1e3045,stroke:#708dac,color:#f1f5f9
    style AKSSubnet fill:#213950,stroke:#7598b6,color:#f1f5f9
    style DBSubnet fill:#213950,stroke:#7598b6,color:#f1f5f9
    style AKS fill:#16293f,stroke:#6395bd,color:#f1f5f9
    style Frontend fill:#254766,stroke:#729fc5,color:#f1f5f9,font-size:20px
    style Backend fill:#254766,stroke:#729fc5,color:#f1f5f9,font-size:20px
    style Traefik fill:#164944,stroke:#62ada5,color:#f1f5f9,font-size:20px
    style PostgreSQL fill:#45345e,stroke:#ac91cb,color:#f1f5f9,font-size:20px
    style Secrets fill:#563b28,stroke:#cd996a,color:#f1f5f9,font-size:20px
    style KV fill:#563b28,stroke:#cd996a,color:#f1f5f9,font-size:20px
    style User fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style LB fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style DNS fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style HPA fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style Migration fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style CSI fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style CertManager fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style Terraform fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style FrontendService fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    style BackendService fill:#2b3542,stroke:#8999ad,color:#f1f5f9,font-size:20px
    linkStyle default stroke:#8195ab,stroke-width:1.6px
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
        B --> C[Detect changes<br/>and validate]
        C --> D[Build + Trivy<br/>if required]
        D -->|Checks pass| E[Merge to main]
    end
    subgraph GITOPS["3. GitOps Delivery"]
        direction TB
        K[Update Helm<br/>image tags] --> L[Automated PR<br/>checks & merge]
    end
    subgraph BUILD["2. Main Pipeline"]
        direction TB
        F[Detect changes<br/>and validate] --> G{Build required?}
        G -->|Yes| H[Selective build<br/>and Trivy scan]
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
    style CI fill:#192637,stroke:#7287a0,color:#f1f5f9
    style BUILD fill:#192637,stroke:#7287a0,color:#f1f5f9
    style GITOPS fill:#192637,stroke:#7287a0,color:#f1f5f9
    style CD fill:#192637,stroke:#7287a0,color:#f1f5f9
    style A fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style B fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style C fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style D fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style E fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style F fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style G fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style I fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style H fill:#254766,stroke:#729fc5,color:#f1f5f9
    style J fill:#254766,stroke:#729fc5,color:#f1f5f9
    style K fill:#45345e,stroke:#ac91cb,color:#f1f5f9
    style L fill:#45345e,stroke:#ac91cb,color:#f1f5f9
    style M fill:#164944,stroke:#62ada5,color:#f1f5f9
    style N fill:#164944,stroke:#62ada5,color:#f1f5f9
    linkStyle default stroke:#8195ab,stroke-width:1.6px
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
    style Grafana fill:#164944,stroke:#62ada5,color:#f1f5f9
    style Prometheus fill:#254766,stroke:#729fc5,color:#f1f5f9
    style Backend fill:#254766,stroke:#729fc5,color:#f1f5f9
    style PostgreSQL fill:#45345e,stroke:#ac91cb,color:#f1f5f9
    style PGExporter fill:#45345e,stroke:#ac91cb,color:#f1f5f9
    style KV fill:#563b28,stroke:#cd996a,color:#f1f5f9
    style Alertmanager fill:#563b28,stroke:#cd996a,color:#f1f5f9
    style Nodes fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style KSM fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style Telegram fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    style Storage fill:#2b3542,stroke:#8999ad,color:#f1f5f9
    linkStyle default stroke:#8195ab,stroke-width:1.6px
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
