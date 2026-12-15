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
  <img alt="Personal Finance Azure Architecture" src="docs/images/azure-architecture-light.svg" width="100%">
</p>

<p align="center">
  <strong>🔍 <a href="https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&layers=1&nav=1&title=13-architecture-v13.drawio&dark=auto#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">Open interactive diagram to zoom in ↗</a></strong>
</p>

### CI/CD and GitOps

GitHub Actions validates changes and publishes container images. Argo CD continuously reconciles the Kubernetes environment with the desired state stored in Git.

<p align="center">
  <img alt="Personal Finance CI/CD and GitOps" src="docs/images/cicd-gitops-light.png" width="100%">
</p>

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

The original application provides the business functionality. This repository extends it with **DevOps infrastructure, deployment automation, security improvements, observability, and operational documentation.**

See [LICENSE](LICENSE) for licensing information.
