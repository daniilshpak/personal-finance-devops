# Personal Finance | DevOps Project

<p>
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/ci.yml/badge.svg?branch=main" height="20" alt="CI Status"></a>&nbsp;&nbsp;
  <a href="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml"><img src="https://github.com/daniilshpak/personal-finance-devops/actions/workflows/security-scan.yml/badge.svg?branch=main" height="20" alt="Security Scan Status"></a>
</p>

<h3>End-to-end DevOps implementation for a full-stack personal finance application deployed on Microsoft Azure.</h3>

The project focuses on infrastructure automation, containerization, Kubernetes orchestration, secure CI/CD, GitOps, observability, and operational reliability.

<p>
  <img src="https://img.shields.io/badge/Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" alt="Azure">
  <img src="https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform">
  <img src="https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" alt="Kubernetes">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/Argo_CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white" alt="Argo CD">
  <img src="https://img.shields.io/badge/Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white" alt="Helm">
  <img src="https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white" alt="Prometheus">
  <img src="https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white" alt="Grafana">
</p>

## 📊 Key Results

| Metric | Result |
| --- | --- |
| GitOps loop prevention | 4m 20s → 1m 14s (72% shorter workflow for image-tag-only updates) |
| Selective frontend builds | 120s → 36s (70% shorter build job) |
| Load testing | 204,236 HTTP requests across local and Azure environments |
| HTTP request failure rate | 0% during recorded load tests |
| Azure response time (p95) | 91.91 ms under tested load |
| Local response time (p95) | 12.14 ms under tested load |
| Horizontal autoscaling | 1–5 backend replicas, including automatic scale-down |
| Container security | All three application images passed HIGH and CRITICAL vulnerability checks during validation |

CI/CD improvements were measured during separate optimization stages. Performance results reflect specific test scenarios rather than maximum system capacity.

## 🎯 Project Scope

My contribution focuses on the end-to-end DevOps implementation of an existing open-source application, rather than its business functionality.

- Automated Azure infrastructure provisioning and Kubernetes deployments.
- Implemented secure CI/CD and GitOps-based application delivery.
- Configured private networking, workload identities, and centralized secret management.
- Established observability, alerting, and operational reliability.
- Validated performance, autoscaling, and infrastructure behavior through practical testing.

## 🏗️ Architecture

```mermaid
flowchart TD
    Developer["Developer"] --> GitHub["GitHub Repository"]
    GitHub --> CI["GitHub Actions"]
    CI --> Registry["GitHub Container Registry"]
    CI --> GitOps["Automated GitOps Pull Request"]
    GitOps -->|Merge| GitHub
    ArgoCD["Argo CD"] -->|Reads desired state| GitHub

    subgraph Azure["Microsoft Azure"]
        LB["Azure Load Balancer"]

        subgraph AKS["Azure Kubernetes Service"]
            Traefik["Traefik Ingress"]
            Frontend["React Frontend / Nginx"]
            Backend["Node.js Backend"]
            Migration["Migration Job"]
            HPA["Horizontal Pod Autoscaler"]
            Monitoring["Prometheus, Grafana and Alertmanager"]

            Traefik -->|"/"| Frontend
            Traefik -->|"/api"| Backend
            HPA -.->|Scales| Backend
        end

        DB["Private PostgreSQL"]
        KV["Azure Key Vault"]

        LB --> Traefik
        Backend -->|TLS| DB
        Migration -->|Schema migrations| DB
        KV -->|Secrets via Workload Identity and CSI| Backend
        KV -->|Secrets via Workload Identity and CSI| Migration
        KV -->|Secrets via CSI| Monitoring
    end

    User["User"] -->|HTTPS| LB
    ArgoCD -->|Synchronizes resources| AKS
    AKS -->|Pulls container images| Registry
    Terraform["Terraform"] -.->|Provisions infrastructure| Azure
    Monitoring --> Telegram["Telegram Alerts"]
```

Detailed infrastructure, delivery, and monitoring diagrams are available in the [Architecture Documentation](docs/architecture.md).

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

Key implementation features:

- Component-specific change detection and selective container builds.
- Automated application tests, Helm validation, and vulnerability scanning.
- Commit-specific image tags and automated GitOps pull requests.
- Concurrency control and GitOps loop prevention.
- Ordered database migrations using Argo CD sync waves.
- Automated synchronization, self-healing, and resource pruning where enabled.

Unchanged components retain their existing image versions, avoiding unnecessary builds and deployments.

See [GitOps and CI/CD](docs/gitops.md) for workflow details, security gates, optimization results, and rollback limitations.

## 🔒 Security

- Mandatory dependency and container vulnerability checks.
- Daily scheduled container image vulnerability scanning.
- Non-root backend and migration containers.
- Private PostgreSQL connectivity without a public database endpoint.
- Azure Key Vault integration through the Secrets Store CSI Driver.
- Dedicated workload identities with secret-level access permissions.
- Separate database roles for application operations and schema migrations.
- HTTPS termination with automated certificate management.
- Branch protection and pull request validation.
- Remediation of vulnerable dependencies inherited from the original application.

## 📈 Monitoring and Reliability

- Prometheus metrics collection with persistent storage and seven-day retention.
- Grafana dashboards for application, database, and infrastructure monitoring.
- Alertmanager integration with Telegram notifications.
- Kubernetes startup, readiness, and liveness probes.
- Database readiness checks before migration execution.
- Horizontal Pod Autoscaler with automatic backend scaling.
- Managed PostgreSQL backups with seven-day retention.

Load testing validated backend performance and automatic scaling in both local Kubernetes and Azure environments.

See [Load Testing and Autoscaling](docs/load-testing.md) for test scenarios, results, and limitations.

## 🚀 Deployment

The project supports three deployment environments:

| Environment | Purpose |
| --- | --- |
| Docker Compose | Local development and container integration |
| Kind | Local Kubernetes validation |
| Azure Kubernetes Service | Cloud infrastructure and GitOps deployment |

### Docker Compose

Create the local environment configuration:

```bash
cp .env.example .env
```

Configure the required environment variables in `.env`, then start the application:

```bash
docker compose up --build -d
```

### Kubernetes and Azure

- [Local Kubernetes Deployment Guide](docs/local-kubernetes.md)
- [Azure Deployment Guide](docs/azure-deployment.md)

Azure deployment requires environment-specific configuration, initial GitOps bootstrapping, and monitoring setup.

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

The Azure environment is designed as a cost-conscious portfolio implementation using production-oriented practices.

- Single-node AKS configuration rather than a highly available cluster.
- Burstable PostgreSQL instance without high availability.
- Managed database backups are configured, but full Point-in-Time Recovery (PITR) validation remains incomplete due to Azure resource limitations.
- Git-based rollback was validated before CI/CD optimization and requires revalidation with the optimized pipeline.
- Scheduled vulnerability scanning was validated through manual execution; automatic scheduled execution has not been independently validated.
- Load testing validates selected workloads rather than maximum production capacity.

## Attribution

Based on the original [Personal Finance App](https://github.com/Arquid/personal-finance-app).

The original application provides the business functionality. This repository extends it with DevOps infrastructure, deployment automation, security improvements, observability, and operational documentation.

See [LICENSE](LICENSE) for licensing information.