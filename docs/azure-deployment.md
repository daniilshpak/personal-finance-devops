# Azure Deployment

## Infrastructure Overview

The application runs on Azure Kubernetes Service (AKS).
Infrastructure is provisioned using Terraform, and application
workloads are deployed using Helm.

| Component | Configuration |
| --- | --- |
| Region | Sweden Central |
| AKS | Free tier, single-node cluster |
| Node size | Standard_D4as_v5 |
| Database | Azure PostgreSQL Flexible Server 16 |
| Database SKU | Standard_B1ms |
| Networking | Azure CNI Overlay |
| Secret management | Azure Key Vault and Workload Identity |
| Container registry | GitHub Container Registry (GHCR) |
| Terraform remote state | Azure Blob Storage |

## 1. Terraform

### Terraform Modules

The infrastructure is organized into reusable Terraform modules:

- `resource-group` — Azure Resource Group.
- `networking` — VNet, subnets, and Private DNS Zone.
- `aks` — AKS cluster, node pool, and Managed Identity.
- `postgresql` — PostgreSQL Flexible Server and database.
- `key-vault` — Azure Key Vault and RBAC permissions.
- `workload-identity` — Managed Identities, Federated Identity
  Credentials, and secret-level permissions.

### Directory Structure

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

The `bootstrap` configuration creates the remote state storage.
The `azure` configuration provisions the application infrastructure
using the Terraform modules.

### Prerequisites

- Azure subscription
- Azure CLI
- Terraform
- kubectl
- Helm

Authenticate to Azure:

```bash
az login
```

### Bootstrap Remote State

```bash
cd infrastructure/terraform/bootstrap

cp terraform.tfvars.example terraform.tfvars
```

Configure the subscription ID and a globally unique Storage Account
name in `terraform.tfvars`.

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

The remote state backend uses:

- Azure Blob Storage.
- Microsoft Entra ID authentication.
- RBAC with the Storage Blob Data Contributor role.
- Blob versioning and soft delete.
- State locking.
- Disabled Shared Key authentication.

### Provision Azure Infrastructure

```bash
cd ../azure

cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
```

Configure the subscription ID, PostgreSQL administrator password,
and remote backend settings.

```bash
terraform init -backend-config=backend.hcl
terraform validate
terraform plan
terraform apply
```

Terraform State, sensitive variable files, and backend configuration
files are excluded from Git.

## 2. Networking

### Network Configuration

| Network | CIDR |
| --- | --- |
| Virtual Network | 10.0.0.0/16 |
| AKS subnet | 10.0.1.0/24 |
| PostgreSQL subnet | 10.0.2.0/24 |
| Kubernetes Pod CIDR | 10.244.0.0/16 |
| Kubernetes Service CIDR | 10.96.0.0/16 |
| CoreDNS Service IP | 10.96.0.10 |

AKS uses Azure CNI Overlay networking.

PostgreSQL is deployed in a dedicated delegated subnet with
public network access disabled.

The Private DNS Zone is linked to the VNet through a
Virtual Network Link.

### Database Connectivity

The backend resolves the PostgreSQL hostname through
CoreDNS and Azure DNS.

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

After DNS resolution, the backend connects to PostgreSQL
through the VNet using TCP port 5432.

Database traffic does not pass through the public internet.

## 3. Database Access

Separate PostgreSQL roles are used to follow the
Principle of Least Privilege.

| Role | Responsibility |
| --- | --- |
| financeadmin | Database administration |
| finance_backend | Application data operations |
| finance_migration | Database schema migrations |

### Connect to PostgreSQL

Configure access to the AKS cluster:

```bash
az aks get-credentials \
  --resource-group finance-production-rg \
  --name finance-production-aks
```

Connect to PostgreSQL from a temporary Kubernetes Pod:

```bash
kubectl run db-setup \
  --image=postgres:16 \
  --restart=Never --rm -it -- \
  psql "host=finance-production-postgresql.postgres.database.azure.com port=5432 dbname=finance_db user=financeadmin sslmode=require" -W
```

### Configure Database Roles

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

Generate two unique passwords in a separate terminal:

```bash
openssl rand -hex 24
openssl rand -hex 24
```

Assign the generated passwords to the corresponding roles:

```sql
\password finance_backend
\password finance_migration
```

Exit PostgreSQL:

```sql
\q
```

The backend role can read and modify application data but cannot
create tables in the public schema.

The migration role can create and modify the database schema.

## 4. Secret Management

### Azure Key Vault

Database connection strings are stored in Azure Key Vault.

| Key Vault Secret | Database Role |
| --- | --- |
| backend-database-url | finance_backend |
| migration-database-url | finance_migration |

### Configure Key Vault Secrets

Read the previously generated database passwords without
displaying them in the terminal.

The following commands use Zsh syntax.

```bash
read -s "BACKEND_PASSWORD?Backend password: "
read -s "MIGRATION_PASSWORD?Migration password: "
```

Store the database connection strings in Key Vault:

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

### Workload Identity

The backend and migration workloads use separate Managed Identities
and Kubernetes Service Accounts.

| Component | Backend | Migration |
| --- | --- | --- |
| Service Account | finance-backend | finance-migration |
| Key Vault Secret | backend-database-url | migration-database-url |
| Kubernetes Secret | finance-backend-secret | finance-migration-secret |
| Database Role | finance_backend | finance_migration |

Federated Identity Credentials establish trust between Kubernetes
Service Accounts and Azure Managed Identities.

Each Managed Identity receives the Key Vault Secrets User role
for its corresponding secret only.

### Authentication Flow

```text
Kubernetes Service Account Token
    |
    v
Azure Key Vault Provider
    |
    v
Microsoft Entra ID
    |
    v
Federated Identity Credential validation
    |
    v
Azure Access Token
    |
    v
Key Vault (RBAC permission check)
```

### Secret Flow

```text
Azure Key Vault
    |
    v
Secrets Store CSI Driver + Azure Key Vault Provider
    |
    v
CSI Volume (mounted secret files)
    |
    v
Kubernetes Secret (synchronized secret)
    |
    v
DATABASE_URL environment variable
    |
    v
Backend / Migration container
```

The SecretProviderClass defines which secrets are retrieved
from Azure Key Vault and synchronized into Kubernetes Secrets.

Application containers receive the database connection string
through the `DATABASE_URL` environment variable.

Secret values are not stored in Helm values or committed to Git.

Secret rotation is enabled. Containers must be restarted to
receive updated secret values through environment variables.

## 5. Application Deployment

### Helm Configuration

The Azure-specific configuration is stored in:

```text
helm/finance/values-azure.yaml
```

This configuration:

- Disables the in-cluster PostgreSQL instance.
- Enables AKS Workload Identity.
- Configures Azure Key Vault integration.
- Uses Azure PostgreSQL Flexible Server.
- Pulls container images from GHCR.
- Disables Ingress for the initial Azure deployment.

Update the environment-specific values before deployment:

- Managed Identity client IDs from Terraform outputs.
- Azure tenant ID.
- Key Vault name.
- PostgreSQL hostname.
- Published GHCR image tags.

### Deploy Application

From the repository root, create the application namespace:

```bash
kubectl create namespace finance
```

Deploy the Helm chart:

```bash
helm upgrade --install finance ./helm/finance \
  --namespace finance \
  -f helm/finance/values-azure.yaml
```

The Migration Job applies database migrations.
The backend and frontend run as Kubernetes Deployments.

### Application Request Flow

```text
Browser
    |
    v
Frontend Service (port 80)
    |
    v
Frontend Pod (Nginx)
    |
    | /api requests
    v
Backend Service (port 4000)
    |
    v
Backend Pod (Node.js / Prisma)
    |
    | TCP 5432
    v
Azure PostgreSQL
```

Nginx serves frontend static files and forwards API requests
to the backend.

## 6. Deployment Validation

### Kubernetes Resources

```bash
kubectl get pods,services,jobs -n finance

kubectl get secrets -n finance

kubectl logs job/finance-migration-1 -n finance -c migration

kubectl logs deployment/backend -n finance
```

The Migration Job name includes the Helm release revision.
Adjust the Job name when checking later deployments.

### Application Access

```bash
kubectl port-forward svc/frontend 8080:80 -n finance
```

Open `http://localhost:8080`.

Create an account and refresh the page to verify database
write and read operations.

### Database Permissions

Connect to PostgreSQL as the administrator and verify
the permissions of both database roles:

```sql
SELECT
    rolname,
    has_schema_privilege(
        rolname, 'public', 'CREATE'
    ) AS can_create_tables,
    has_table_privilege(
        rolname, 'public."Account"', 'INSERT'
    ) AS can_insert,
    has_table_privilege(
        rolname, 'public."Account"', 'SELECT'
    ) AS can_select
FROM pg_roles
WHERE rolname IN ('finance_backend', 'finance_migration');
```

Expected permissions:

| Permission | Backend | Migration |
| --- | --- | --- |
| Create tables | No | Yes |
| Insert data | Yes | Yes |
| Read data | Yes | Yes |

### Verified Results

- Private PostgreSQL DNS resolution.
- TCP connectivity to PostgreSQL on port 5432.
- PostgreSQL authentication over TLS.
- Automatic secret retrieval from Azure Key Vault.
- Successful execution of all three database migrations.
- Frontend and backend Pod readiness.
- Application data creation and retrieval.
- Database role permission separation.
- Git history scanned with Gitleaks, with no secrets detected.

## 7. Infrastructure Trade-offs

The environment is designed within Azure trial subscription
budget and regional compute quota limitations.

| Decision | Trade-off |
| --- | --- |
| AKS Free tier | No financially backed control plane SLA |
| Single-node AKS cluster | No node-level high availability |
| Burstable PostgreSQL | Limited sustained CPU performance |
| Seven-day backup retention | Limited database recovery window |
| Locally redundant storage (LRS) | No protection against regional outages |
| PostgreSQL without HA | No automatic failover to a standby server |

These decisions reduce infrastructure costs while introducing
availability and scalability limitations compared to a
production environment.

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

Storage, backups, and associated resources may continue
to incur charges while compute resources are stopped.

Azure PostgreSQL automatically restarts after seven days
if it has not been started manually.