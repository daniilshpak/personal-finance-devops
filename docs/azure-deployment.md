# Azure Deployment

The application runs on Azure Kubernetes Service (AKS). Azure infrastructure is provisioned with Terraform, Kubernetes resources are defined using Helm, and deployments are managed by Argo CD through GitOps.

This document describes infrastructure provisioning, database configuration, secret management, and deployment validation. Initial GitOps bootstrapping and monitoring configuration require additional manual setup.

## Infrastructure Overview

| Component | Configuration |
| --- | --- |
| Region | Sweden Central |
| Kubernetes | AKS Free tier, single-node cluster |
| Node size | Standard_D4as_v5 |
| Database | Azure PostgreSQL Flexible Server 16 |
| Database SKU | B_Standard_B1ms |
| Networking | Azure CNI Overlay |
| Ingress | Traefik |
| TLS | cert-manager |
| Secret management | Azure Key Vault and Workload Identity |
| Container registry | GitHub Container Registry (GHCR) |
| Terraform remote state | Azure Blob Storage |
| Continuous delivery | Argo CD |

## 1. Infrastructure Provisioning

### Terraform Structure

```text
infrastructure/terraform/
├── bootstrap/
├── azure/
└── modules/
    ├── resource-group/
    ├── networking/
    ├── aks/
    ├── postgresql/
    ├── key-vault/
    └── workload-identity/
```

The `bootstrap` configuration provisions remote state storage. The `azure` configuration provisions the application infrastructure using reusable Terraform modules.

### Prerequisites

- Azure subscription
- Azure CLI
- Terraform
- kubectl
- Helm
- OpenSSL

Authenticate to Azure:

```bash
az login
```

### Bootstrap Remote State

```bash
cd infrastructure/terraform/bootstrap

cp terraform.tfvars.example terraform.tfvars
```

Configure the subscription ID and a globally unique storage account name.

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Remote state security includes:

- Microsoft Entra ID authentication.
- Role-Based Access Control (RBAC).
- Blob versioning and soft delete.
- State locking.
- Disabled Shared Key authentication.

### Provision Azure Resources

```bash
cd ../azure

cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
```

Configure the subscription ID, PostgreSQL administrator password, and remote backend settings.

```bash
terraform init -backend-config=backend.hcl
terraform validate
terraform plan
terraform apply
```

Terraform state, sensitive variable files, and backend configuration files are excluded from Git.

Configure Kubernetes access:

```bash
az aks get-credentials \
  --resource-group finance-production-rg \
  --name finance-production-aks
```

## 2. Networking

| Network | Address Range |
| --- | --- |
| Virtual Network (VNet) | 10.0.0.0/16 |
| AKS subnet | 10.0.1.0/24 |
| PostgreSQL subnet | 10.0.2.0/24 |
| Kubernetes Pod CIDR | 10.244.0.0/16 |
| Kubernetes Service CIDR | 10.96.0.0/16 |
| CoreDNS Service IP | 10.96.0.10 |

AKS uses Azure Container Networking Interface (CNI) Overlay.

PostgreSQL runs in a dedicated delegated subnet with public network access disabled. A Private DNS Zone linked to the VNet enables private hostname resolution.

### Private DNS Resolution

```text
Backend Pod
    |
    v
CoreDNS
    |
    v
Azure DNS / Private DNS Zone
    |
    v
PostgreSQL private IP address
```

After DNS resolution, the backend connects to PostgreSQL over TCP port 5432 using TLS. Database traffic remains within the private network.

## 3. Database Access

Separate database roles enforce the principle of least privilege.

| Role | Responsibility |
| --- | --- |
| financeadmin | Database administration |
| finance_backend | Application data operations |
| finance_migration | Database schema migrations |

### Configure Application Roles

Connect to PostgreSQL from a temporary Kubernetes Pod:

```bash
kubectl run db-setup \
  --image=postgres:16 \
  --restart=Never --rm -it -- \
  psql "host=finance-production-postgresql.postgres.database.azure.com port=5432 dbname=finance_db user=financeadmin sslmode=require" -W
```

Create the application roles and configure permissions:

```sql
CREATE ROLE finance_backend LOGIN;
CREATE ROLE finance_migration LOGIN;

REVOKE CONNECT ON DATABASE finance_db FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

GRANT CONNECT ON DATABASE finance_db
TO finance_backend, finance_migration;

GRANT USAGE ON SCHEMA public TO finance_backend;
GRANT USAGE, CREATE ON SCHEMA public TO finance_migration;

ALTER DEFAULT PRIVILEGES FOR ROLE finance_migration
IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES
TO finance_backend;

ALTER DEFAULT PRIVILEGES FOR ROLE finance_migration
IN SCHEMA public
GRANT USAGE, SELECT ON SEQUENCES
TO finance_backend;
```

Generate unique passwords in a separate terminal:

```bash
openssl rand -hex 24
openssl rand -hex 24
```

Assign the passwords through the PostgreSQL session:

```sql
\password finance_backend
\password finance_migration
```

The backend can perform application data operations but cannot create tables. Schema changes are handled by the dedicated migration workload.

## 4. Secret Management

Four isolated Azure Managed Identities provide secret-level access to Azure Key Vault.

| Workload | Kubernetes Service Account | Key Vault Secret |
| --- | --- | --- |
| Backend | finance-backend | backend-database-url |
| Migration | finance-migration | migration-database-url |
| PostgreSQL Exporter | postgres-exporter | postgres-exporter-password |
| Alertmanager | monitoring-kube-prometheus-alertmanager | telegram-bot-token |

Each identity receives the Key Vault Secrets User role scoped to its corresponding secret.

Federated Identity Credentials establish trust between Kubernetes Service Accounts and Azure Managed Identities without storing Azure client credentials in Kubernetes.

### Configure Application Secrets

The following commands use Zsh syntax.

```bash
read -s "BACKEND_PASSWORD?Backend password: "
read -s "MIGRATION_PASSWORD?Migration password: "
```

Store the database connection strings in Azure Key Vault:

```bash
az keyvault secret set \
  --vault-name finance-production-kv-ds \
  --name backend-database-url \
  --value "postgresql://finance_backend:${BACKEND_PASSWORD}@finance-production-postgresql.postgres.database.azure.com:5432/finance_db?sslmode=require" \
  --output none

az keyvault secret set \
  --vault-name finance-production-kv-ds \
  --name migration-database-url \
  --value "postgresql://finance_migration:${MIGRATION_PASSWORD}@finance-production-postgresql.postgres.database.azure.com:5432/finance_db?sslmode=require" \
  --output none

unset BACKEND_PASSWORD MIGRATION_PASSWORD
```

### Application Secret Delivery

```text
Azure Key Vault
    |
    v
Secrets Store CSI Driver + Azure Key Vault Provider
    |
    v
Kubernetes Secret
    |
    v
Container environment variable
```

The Container Storage Interface (CSI) integration retrieves application secrets from Azure Key Vault and synchronizes them into Kubernetes Secrets.

Secret values are not stored in Helm values or committed to Git.

Secret rotation is enabled. Containers consuming secrets through environment variables must be restarted to receive updated values.

## 5. Application Deployment

Azure-specific Helm configuration is maintained in [`values-azure.yaml`](../helm/finance/values-azure.yaml).

The configuration:

- Disables in-cluster PostgreSQL.
- Enables Azure Workload Identity and Key Vault integration.
- Uses commit-specific container image tags from GHCR.
- Enables Traefik Ingress, TLS, and Basic Authentication.
- Enables application monitoring.

Environment-specific settings include Managed Identity client IDs, Azure tenant ID, Key Vault name, PostgreSQL hostname, and domain configuration.

These settings must match the provisioned Azure environment before deployment.

### GitOps Bootstrap

Argo CD manages application and infrastructure deployments from the `main` branch.

Application definitions are maintained in [`infrastructure/argocd`](../infrastructure/argocd).

Initial deployment requires:

- Installing Argo CD and configuring repository access where required.
- Configuring the environment-specific Helm values.
- Configuring application authentication secrets.
- Applying the Argo CD Application definitions in the appropriate dependency order.
- Configuring DNS records for the public ingress endpoint.

See [GitOps and Continuous Delivery](gitops.md) for deployment sources, synchronization policies, and application deployment order.

### Monitoring Prerequisites

The monitoring stack requires additional configuration:

- A dedicated PostgreSQL monitoring account and its password stored in Key Vault.
- A Telegram bot token stored in Key Vault.
- An Alertmanager configuration Secret containing the Telegram notification settings.

The [Alertmanager configuration example](examples/alertmanager-config.yaml) provides the notification configuration template. A valid Telegram chat ID must be configured before use.

Monitoring configuration is maintained in [`helm/monitoring`](../helm/monitoring) and [`helm/postgres-exporter`](../helm/postgres-exporter).

### Application Request Flow

```text
Client
    |
    | HTTPS
    v
Traefik Ingress
    |
    ├── /     → Frontend Service → Nginx
    |
    └── /api  → Backend Service → Node.js / Prisma
                                      |
                                      v
                              Azure PostgreSQL
```

Frontend static assets are served by Nginx. API requests are routed directly to the backend through Traefik.

## 6. Deployment Validation

Check application resources:

```bash
kubectl get pods,services,jobs,ingress -n finance
kubectl get certificates -n finance
kubectl logs deployment/backend -n finance
```

Identify the migration Job:

```bash
kubectl get jobs -n finance
```

Inspect migration logs using the current Job name:

```bash
kubectl logs job/<migration-job-name> -n finance -c migration
```

### Verified Results

- Private PostgreSQL DNS resolution and connectivity.
- Encrypted database connections.
- Automatic secret retrieval from Azure Key Vault.
- Successful database migrations.
- Separate database permissions for application and migration workloads.
- Frontend and backend Pod readiness.
- Application data creation and retrieval.

## 7. Infrastructure Trade-offs

The environment is designed within Azure trial subscription budget and compute quota limitations.

| Decision | Trade-off |
| --- | --- |
| AKS Free tier | No financially backed control plane SLA |
| Single-node AKS cluster | No node-level high availability |
| Burstable PostgreSQL | Limited sustained CPU performance |
| Seven-day backup retention | Limited recovery window |
| Locally redundant storage (LRS) | No regional outage protection |
| PostgreSQL without high availability | No automatic standby failover |

Managed database backups are configured, but full Point-in-Time Recovery (PITR) validation remains incomplete due to Azure resource limitations.

These decisions reduce infrastructure costs while limiting availability and scalability compared to a production-grade environment.

## 8. Cost Management

Stop compute resources when the environment is not required.

### Stop Resources

```bash
az aks stop \
  --resource-group finance-production-rg \
  --name finance-production-aks

az postgres flexible-server stop \
  --resource-group finance-production-rg \
  --name finance-production-postgresql
```

### Start Resources

```bash
az postgres flexible-server start \
  --resource-group finance-production-rg \
  --name finance-production-postgresql

az aks start \
  --resource-group finance-production-rg \
  --name finance-production-aks
```

Storage, backups, and associated resources may continue to incur charges while compute resources are stopped.

Azure PostgreSQL automatically restarts after seven days if it has not been started manually.