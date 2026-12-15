<div align="center">

# Personal Finance | DevOps Project

<p>
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml/badge.svg?branch=main" height="20" alt="CI Status"></a>&nbsp;&nbsp;
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml/badge.svg?branch=main" height="20" alt="Security Scan Status"></a>
</p>

<h3>End-to-end DevOps implementation for a full-stack personal finance application deployed on Microsoft Azure.</h3>

The project focuses on **infrastructure automation, containerization, Kubernetes orchestration, secure CI/CD, GitOps, observability, and operational reliability.**

<p>
  <img src="https://img.shields.io/badge/Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" height="32" alt="Azure">
  <img src="https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white" height="32" alt="Terraform">
  <img src="https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" height="32" alt="Kubernetes">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" height="32" alt="Docker">
  <img src="https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" height="32" alt="GitHub Actions">
</p>

<p>
  <img src="https://img.shields.io/badge/Argo_CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white" height="32" alt="Argo CD">
  <img src="https://img.shields.io/badge/Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white" height="32" alt="Helm">
  <img src="https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white" height="32" alt="Prometheus">
  <img src="https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white" height="32" alt="Grafana">
</p>

</div>

## 📊 Key Results

| Metric | Result |
| --- | --- |
| GitOps loop prevention | 72% shorter workflow — 4m 20s → 1m 14s for image-tag-only updates |
| Selective frontend builds | 70% shorter build job — 120s → 36s |
| Load testing | 204,236 HTTP requests across local and Azure environments |
| HTTP request failure rate | 0% during recorded load tests |
| Azure response time (p95) | 91.91 ms under tested load |
| Local response time (p95) | 12.14 ms under tested load |
| Horizontal autoscaling | 1–5 backend replicas, including automatic scale-down |
| Container security | All three application images passed HIGH and CRITICAL vulnerability checks during validation |

> CI/CD improvements were measured during separate optimization stages. Performance results reflect specific test scenarios rather than maximum system capacity.

## 🎯 Project Scope

My contribution focuses on the **end-to-end DevOps implementation** of an existing open-source application, rather than its business functionality.

- **Infrastructure automation** — Azure resource provisioning and Kubernetes deployments.
- **Continuous delivery** — secure CI/CD and GitOps-based application delivery.
- **Cloud security** — private networking, workload identities, and centralized secret management.
- **Observability and reliability** — monitoring, alerting, and operational safeguards.
- **Practical validation** — performance testing, autoscaling, and infrastructure behavior.

## 🏗️ Architecture

### Application Infrastructure

The application runs on Azure Kubernetes Service with HTTPS ingress, private database connectivity, centralized secret management, and integrated monitoring.

```mermaid
flowchart TD
    User(["User"]) -->|HTTPS| LB

    subgraph Azure["Microsoft Azure"]
        LB["Azure Load Balancer"]

        subgraph AKS["Azure Kubernetes Service"]
            Ingress["Traefik Ingress"]
            Frontend["React / Nginx"]
            Backend["Node.js API"]
            HPA["Horizontal Pod Autoscaler"]
            Monitoring["Prometheus / Grafana / Alertmanager"]

            Ingress -->|"/"| Frontend
            Ingress -->|"/api"| Backend
            HPA -.->|Scales| Backend
            Monitoring -.->|Scrapes metrics| Backend
        end

        DB[("Private PostgreSQL")]
        KV["Azure Key Vault"]

        LB --> Ingress
        Backend -->|TLS| DB
        KV -.->|Secrets via CSI| Backend
    end

    Monitoring -->|Notifications| Telegram["Telegram"]

    classDef external fill:#374151,stroke:#9ca3af,color:#ffffff
    classDef network fill:#075985,stroke:#38bdf8,color:#ffffff
    classDef application fill:#1e40af,stroke:#60a5fa,color:#ffffff
    classDef database fill:#065f46,stroke:#34d399,color:#ffffff
    classDef security fill:#92400e,stroke:#fbbf24,color:#ffffff
    classDef monitoring fill:#9a3412,stroke:#fb923c,color:#ffffff

    class User,Telegram external
    class LB,Ingress network
    class Frontend,Backend,HPA application
    class DB database
    class KV security
    class Monitoring monitoring

    style Azure fill:#64748b,fill-opacity:0.08,stroke:#38bdf8
    style AKS fill:#64748b,fill-opacity:0.08,stroke:#60a5fa
```

### CI/CD and GitOps

GitHub Actions validates changes and publishes container images. Argo CD continuously reconciles the Kubernetes environment with the desired state stored in Git.

```mermaid
flowchart TD
    Developer(["Developer"]) -->|Push / Pull Request| Git["GitHub Repository"]
    Git --> CI["GitHub Actions"]
    CI --> Tests["Tests / Helm Validation"]
    Tests --> Build["Build / Security Scan"]

    Build -->|Publish images| Registry["GitHub Container Registry"]
    Build -->|Update image tags| PR["Automated GitOps PR"]
    PR -->|Merge| Git

    Argo["Argo CD"] -->|Reads desired state| Git
    Argo -->|Synchronizes| AKS["Azure Kubernetes Service"]
    AKS -->|Pulls images| Registry

    classDef external fill:#374151,stroke:#9ca3af,color:#ffffff
    classDef source fill:#334155,stroke:#94a3b8,color:#ffffff
    classDef pipeline fill:#1e40af,stroke:#60a5fa,color:#ffffff
    classDef validation fill:#065f46,stroke:#34d399,color:#ffffff
    classDef gitops fill:#9a3412,stroke:#fb923c,color:#ffffff
    classDef cloud fill:#075985,stroke:#38bdf8,color:#ffffff

    class Developer external
    class Git,Registry source
    class CI,Build pipeline
    class Tests validation
    class PR,Argo gitops
    class AKS cloud
```

Both diagrams provide a high-level overview of the system.

📖 [Architecture Documentation](docs/architecture.md) — detailed infrastructure, networking, workload identities, database migrations, monitoring, and delivery flows.

## 🛠️ Technology Stack

| Area | Technologies |
| --- | --- |
| Cloud Infrastructure | Microsoft Azure, AKS, Virtual Network, Private DNS, Key Vault |
| Infrastructure as Code | Terraform, reusable modules, remote state |
| Containerization | Docker, Docker Compose, multi-stage builds |
| Orchestration | Kubernetes, Helm, Kind |
| CI/CD | GitHub Actions, GitHub Container Registry |
| GitOps | Argo CD |
| Networking and TLS | Traefik, Azure Load Balancer, cert-manager, Let's Encrypt |
| Database | PostgreSQL, Azure Database for PostgreSQL Flexible Server, Prisma |
| Security | Trivy, npm audit, Dependabot, Azure Workload Identity |
| Observability | Prometheus, Grafana, Alertmanager, Node Exporter, kube-state-metrics, PostgreSQL Exporter |
| Testing | Vitest, Playwright, k6 |

## ⚙️ CI/CD and GitOps

GitHub Actions automates application validation, container image publication, and GitOps-based delivery through Argo CD.

- **Selective builds** — component-specific change detection prevents unnecessary container builds.
- **Automated validation** — application tests, Helm validation, and vulnerability scanning.
- **GitOps delivery** — commit-specific image tags and automated pull requests.
- **Pipeline optimization** — concurrency control and GitOps loop prevention.
- **Ordered deployments** — database migrations coordinated through Argo CD sync waves.
- **Continuous reconciliation** — automated synchronization, self-healing, and resource pruning where enabled.

Unchanged components retain their existing image versions, avoiding unnecessary builds and deployments.

📖 [GitOps and CI/CD](docs/gitops.md) — workflow details, security gates, optimization results, and rollback limitations.

## 🔒 Security

- **Vulnerability management** — mandatory dependency and container vulnerability checks, daily scheduled image scanning, and remediation of vulnerable dependencies inherited from the original application.
- **Container hardening** — non-root backend and migration containers.
- **Private networking** — PostgreSQL connectivity without a public database endpoint.
- **Secret management** — Azure Key Vault integration through the Secrets Store CSI Driver.
- **Least-privilege access** — dedicated workload identities with secret-level permissions and separate database roles for application operations and schema migrations.
- **Encrypted traffic** — HTTPS termination with automated certificate management.
- **Repository protection** — branch protection and mandatory pull request validation.

## 📈 Monitoring and Reliability

- **Metrics collection** — Prometheus with persistent storage and seven-day retention.
- **Visualization** — Grafana dashboards for application, database, and infrastructure monitoring.
- **Alerting** — Alertmanager integration with Telegram notifications.
- **Application health** — Kubernetes startup, readiness, and liveness probes, plus database readiness checks before migration execution.
- **Autoscaling** — Horizontal Pod Autoscaler with automatic backend scaling.
- **Database protection** — managed PostgreSQL backups with seven-day retention.

Load testing validated backend performance and automatic scaling in both local Kubernetes and Azure environments.

📖 [Load Testing and Autoscaling](docs/load-testing.md) — test scenarios, performance results, scaling behavior, and limitations.

## 🚀 Deployment

The project supports three deployment environments:

| Environment | Purpose |
| --- | --- |
| Docker Compose | Local development and container integration |
| Kind | Local Kubernetes validation |
| Azure Kubernetes Service | Cloud infrastructure and GitOps deployment |

### Docker Compose

**1. Create the local environment configuration:**

```bash
cp .env.example .env
```

**2. Configure the required environment variables in `.env`, then start the application:**

```bash
docker compose up --build -d
```

### Kubernetes and Azure

- [**Local Kubernetes Deployment Guide**](docs/local-kubernetes.md) — local cluster setup and application validation.
- [**Azure Deployment Guide**](docs/azure-deployment.md) — infrastructure provisioning and cloud deployment.

> Azure deployment requires environment-specific configuration, initial GitOps bootstrapping, and monitoring setup.

## 📂 Repository Structure

```text
.
├── .github/
│   └── workflows/          # CI/CD and security scanning
├── client/                 # Frontend application
├── server/                 # Backend and database migrations
├── helm/                   # Application and infrastructure configuration
├── infrastructure/
│   ├── argocd/             # GitOps applications
│   ├── azure/              # Certificate resources
│   └── terraform/          # Azure infrastructure as code
├── tests/
│   └── load/               # k6 load testing
├── docs/                   # Technical documentation
└── compose.yaml            # Local container deployment
```

## 📚 Documentation

| Document | Description |
| --- | --- |
| [Architecture](docs/architecture.md) | Infrastructure, CI/CD, and monitoring diagrams |
| [GitOps and CI/CD](docs/gitops.md) | Delivery automation, security gates, and pipeline optimization |
| [Azure Deployment](docs/azure-deployment.md) | Terraform provisioning and cloud deployment |
| [Local Kubernetes Deployment](docs/local-kubernetes.md) | Local Kubernetes environment setup |
| [Load Testing and Autoscaling](docs/load-testing.md) | Performance measurements and scaling validation |
| [Troubleshooting](docs/troubleshooting.md) | Technical issues, investigations, and verified resolutions |
| [Alertmanager Configuration Example](docs/examples/alertmanager-config.yaml) | Telegram notification configuration template |

The Alertmanager configuration example requires a valid Telegram chat ID before use.

## Infrastructure Trade-offs

The Azure environment is designed as a **cost-conscious portfolio implementation using production-oriented practices.**

- **Cluster availability** — single-node AKS configuration rather than a highly available cluster.
- **Database availability** — burstable PostgreSQL instance without high availability.
- **Disaster recovery** — managed database backups are configured, but full Point-in-Time Recovery (PITR) validation remains incomplete due to Azure resource limitations.
- **Rollback validation** — Git-based rollback was validated before CI/CD optimization and requires revalidation with the optimized pipeline.
- **Scheduled security scanning** — validated through manual execution; automatic scheduled execution has not been independently validated.
- **Performance testing** — validates selected workloads rather than maximum production capacity.

## Attribution

Based on the original [Personal Finance App](https://github.com/Arquid/personal-finance-app).

The original application provides the business functionality. This repository extends it with **DevOps infrastructure, deployment automation, security improvements, observability, and operational documentation.**

See [LICENSE](LICENSE) for licensing information.