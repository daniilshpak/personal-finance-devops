<div align="center">

# Personal Finance | DevOps Project

<p>
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml/badge.svg?branch=main" height="20" alt="CI Status"></a>&nbsp;&nbsp;
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml/badge.svg?branch=main" height="20" alt="Security Scan Status"></a>
</p>

<h3>End-to-end DevOps implementation for a full-stack personal finance application deployed on Microsoft Azure.</h3>

The project focuses on **infrastructure automation, containerization, Kubernetes orchestration, secure CI/CD, GitOps, observability, and operational reliability.**

<p>
  <img src="https://img.shields.io/badge/Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" height="30" alt="Azure">
  <img src="https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white" height="30" alt="Terraform">
  <img src="https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" height="30" alt="Kubernetes">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" height="30" alt="Docker">
  <img src="https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" height="30" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/Argo_CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white" height="30" alt="Argo CD">
  <img src="https://img.shields.io/badge/Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white" height="30" alt="Helm">
  <br>
  <img src="https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white" height="30" alt="Prometheus">
  <img src="https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white" height="30" alt="Grafana">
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

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/azure-architecture-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/images/azure-architecture-light.svg">
    <img alt="Personal Finance Azure Architecture" src="docs/images/azure-architecture-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <sub>🔍 <a href="https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&layers=1&nav=1&title=personal-finance-azure-architecture-v9.drawio&dark=auto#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
  ">Open interactive diagram to zoom in ↗</a></sub>
</p>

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
| ☁️ Cloud Infrastructure | Microsoft Azure, AKS, Virtual Network, Private DNS, Key Vault |
| 🏗️ Infrastructure as Code | Terraform, reusable modules, remote state |
| 📦 Containerization | Docker, Docker Compose, multi-stage builds |
| ☸️ Orchestration | Kubernetes, Helm, Kind |
| ⚙️ CI/CD | GitHub Actions, GitHub Container Registry |
| 🔄 GitOps | Argo CD |
| 🌐 Networking and TLS | Traefik, Azure Load Balancer, cert-manager, Let's Encrypt |
| 🗄️ Database | PostgreSQL, Azure Database for PostgreSQL Flexible Server, Prisma |
| 🔒 Security | Trivy, npm audit, Dependabot, Azure Workload Identity |
| 📊 Observability | Prometheus, Grafana, Alertmanager, Node Exporter, kube-state-metrics, PostgreSQL Exporter |
| 🧪 Testing | Vitest, Playwright, k6 |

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

## 👤 Author & Attribution

**Daniil Shpak**

DevOps | Cloud Infrastructure | Automation

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/daniilshpak)

Based on the original [Personal Finance App](https://github.com/Arquid/personal-finance-app).
INTERACTIVE_URL
The original application provides the business functionality. This repository extends it with **DevOps infrastructure, deployment automation, security improvements, observability, and operational documentation.**

See [LICENSE](LICENSE) for licensing information.