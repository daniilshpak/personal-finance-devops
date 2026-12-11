# GitOps and Continuous Delivery

## Overview

The project uses GitHub Actions for Continuous Integration (CI) and Argo CD for GitOps-based Continuous Delivery (CD) to Azure Kubernetes Service (AKS).

The `main` branch serves as the source of truth for the desired application and managed infrastructure state.

## 1. CI/CD Pipeline

1. A developer creates a pull request.
2. GitHub Actions detects changed application components.
3. Code validation, unit, integration and E2E tests, and Helm validation are performed.
4. Affected container images are built and scanned with Trivy.
5. After merging into `main`, the required images are built and published to GitHub Container Registry (GHCR).
6. Images are tagged with the Git commit SHA.
7. The pipeline updates the affected image tags in `helm/finance/values-azure.yaml` using `yq`.
8. A GitOps pull request is automatically created.
9. After required checks pass, the pull request is automatically merged.
10. Argo CD detects the changes and synchronizes the application with AKS.

## 2. CI/CD Pipeline Optimization

### Problem

The original pipeline rebuilt and scanned all three container images even when changes affected only one application component.

This resulted in unnecessary:

- Container image builds.
- Vulnerability scans.
- Image publication.
- Application rollouts.
- CI execution time and runner resource consumption.

### Solution

Component-specific change detection was introduced to build, scan and publish only the affected container images.

| Changed files | Frontend | Backend | Migration |
|---|---|---|---|
| `client/` | Build | Skip | Skip |
| `server/` | Skip | Build | Build |
| Both components | Build | Build | Build |
| `ci.yml` | Build | Build | Build |
| Documentation only | Skip | Skip | Skip |
| Infrastructure only | Skip | Skip | Skip |

The backend and migration images are rebuilt together because they share the server source directory and Dockerfile.

Application tests and Helm validation continue to run regardless of which component has changed.

For pushes to `main`, documentation-only and infrastructure-only changes skip image builds provided no undelivered application changes exist.

### Change Detection

**Pull requests:** The pipeline compares the pull request branch with its merge base to identify changes affecting the frontend or backend.

**Pushes to main:** The pipeline reads the configured image tags from `helm/finance/values-azure.yaml` and compares their source commits with the current `main` revision.

This allows the pipeline to detect application changes that have not yet been delivered, even when intermediate workflow runs are skipped or superseded.

If an image's source commit cannot be resolved, the corresponding component is rebuilt as a fallback.

### Independent Image Versioning

Frontend, backend and migration images no longer need to share the same commit SHA.

- Frontend changes update only the frontend image tag.
- Backend changes update both backend and migration image tags.
- Unchanged components retain their existing image tags.

This reduces unnecessary image publication and application rollouts.

### Concurrent Workflow Execution

GitHub Actions concurrency groups control overlapping workflow executions.

- Outdated pull request workflow runs are cancelled.
- Running `main` branch workflows are not automatically cancelled.
- Before creating a GitOps update, the pipeline verifies that its commit is still the latest `main` revision.
- If a newer revision exists, the outdated workflow stops before creating its GitOps pull request.

This reduces the risk of delivering outdated application versions.

Subsequent workflows detect undelivered application changes by comparing the current source code against the configured image tags.

## 3. Performance Results

### Container Build and Security Scan Optimization

| Scenario | Original Docker-build | Optimized Docker-build | Observed reduction |
|---|---:|---:|---:|
| Full build | 120s | 105s | 12.5% |
| Frontend-only | 120s | 36s | 70.0% |
| Backend-only | 120s | 97s | 19.2% |
| Documentation-only | 120s | Skipped | 100% |

**Key results:**

- Reduced observed Docker-build execution time for frontend-only changes from 120 to 36 seconds.
- Eliminated unnecessary container builds and image scans for documentation-only changes.
- Preserved application tests and Helm validation across all tested scenarios.

These measurements compare one historical execution of the original Docker-build job with individual executions of the optimized pipeline.

The percentages refer to the Docker-build job, not the entire CI pipeline. Execution times may vary depending on runner performance, caching and external services.

### Historical GitOps Loop Prevention Results

| Pipeline execution | Duration |
|---|---:|
| Full pipeline | 4m 20s |
| Image-tag-only update | 1m 14s |

Skipping unnecessary image builds reduced the observed execution time by approximately 72% for the image-tag-only update.

These measurements were recorded before component-specific build optimization and represent individual workflow runs.

## 4. Preventing CI/CD Loops

Automated GitOps pull requests update image tags in the Azure Helm values file.

When the configured image versions already represent the latest relevant application source code, these updates do not trigger another image build.

Application tests and Helm validation continue to run, but Docker builds and subsequent GitOps image tag updates are skipped.

This prevents recursive image builds and automated GitOps commits.

## 5. Scheduled Security Scanning

### Objective

New vulnerabilities may be discovered in existing container images even when application source code has not changed.

A separate scheduled workflow addresses this risk without rebuilding unchanged images.

### Configuration

| Parameter | Value |
|---|---|
| Workflow | `.github/workflows/security-scan.yml` |
| Schedule | Daily at 06:00 UTC |
| Manual execution | `workflow_dispatch` |
| Scanner | Trivy |
| Severity | HIGH, CRITICAL |
| Images | Frontend, backend, migration |
| Execution strategy | Parallel matrix jobs |
| Fail-fast | Disabled |

The workflow reads the desired production image references from `helm/finance/values-azure.yaml` and scans the corresponding images stored in GHCR.

No images are rebuilt, published or deployed during scheduled scanning.

### Verification

The initial manual execution completed successfully in 25 seconds.

Scan results are available under **GitHub Actions > Scheduled Security Scan**.

Automatic execution at the scheduled time has not yet been independently verified.

## 6. Argo CD Configuration

| Parameter | Value |
|---|---|
| Namespace | `argocd` |
| Application | `finance` |
| Target branch | `main` |
| Helm chart | `helm/finance` |
| Values file | `values-azure.yaml` |
| Destination namespace | `finance` |

Automated synchronization is configured with:

- **Auto Sync:** applies changes from Git automatically.
- **Self-Heal:** corrects configuration drift in the cluster.
- **Prune:** removes managed resources that are no longer defined in Git.

## 7. Infrastructure GitOps

Argo CD manages both application and infrastructure resources.

| Application | Source | Namespace | Auto Sync | Self-Heal | Prune |
|---|---|---|---|---|---|
| finance | Custom Helm chart | finance | Enabled | Enabled | Enabled |
| monitoring | External Helm chart | monitoring | Enabled | Enabled | Enabled |
| traefik | External Helm chart | traefik | Enabled | Enabled | Enabled |
| cert-manager | External Helm chart | cert-manager | Enabled | Enabled | Disabled |
| certificates | Kubernetes manifests | finance | Enabled | Enabled | Disabled |

### Helm-Based Deployments

External Helm charts use pinned chart versions and custom values stored in the project's Git repository.

Argo CD retrieves the Helm chart and custom values, renders them into Kubernetes manifests and applies the resulting resources to AKS.

This approach is used for finance, monitoring, Traefik and cert-manager.

### Manifest-Based Deployments

`Certificate` and `ClusterIssuer` resources are defined as Kubernetes manifests stored in the Git repository.

Argo CD applies these manifests directly without Helm rendering.

The cert-manager controller watches these resources and handles TLS certificate issuance and renewal.

### Synchronization and Safety

Automatic pruning is disabled for cert-manager and certificates to reduce the risk of accidental deletion of critical certificate management resources.

Targeted `ignoreDifferences` rules preserve AKS-managed webhook namespace selector expressions during cert-manager synchronization.

Argo CD Application definitions are stored in `infrastructure/argocd` and are currently applied manually using `kubectl`.

Changes to managed Helm values, Helm templates and Kubernetes manifests are synchronized automatically from `main`.

Changes to the Argo CD Application definitions themselves require manual application.

### Infrastructure Migration

**Objective:** Move manually managed infrastructure components under Argo CD management.

**Implementation:** Traefik, cert-manager, Certificate and ClusterIssuer resources were adopted without uninstalling the existing Helm releases.

**Verification:**

- Existing Traefik public IP address preserved.
- Existing TLS certificate preserved.
- AKS-managed webhook configuration preserved.
- All five Argo CD Applications verified as Synced and Healthy.

## 8. Deployment Order

Argo CD Sync Waves control the deployment sequence within the finance application.

| Wave | Resources |
|---:|---|
| 0 | Configuration, Services, ServiceAccounts and SecretProviderClasses |
| 1 | Database migration Job |
| 2 | Backend Deployment and HPA |
| 3 | Frontend Deployment |

The migration Job must complete successfully before subsequent deployment waves proceed.

Migration Job names include a hash of the migration image tag, allowing a new Job to be created when the tag changes.

## 9. Security

- Production application dependencies are checked using `npm audit`.
- Newly built container images are scanned with Trivy.
- HIGH and CRITICAL vulnerability findings block image publication.
- Existing desired production images are scanned by a separate scheduled workflow.
- Branch protection requires successful CI checks.
- A repository-scoped token is stored in GitHub Actions Secrets for automated GitOps pull requests.
- Application database credentials are retrieved from Azure Key Vault using Workload Identity.
- Argo CD is accessed locally through `kubectl port-forward`.

## 10. Rollback

Application image rollback through Git was validated before introducing component-specific change detection.

The original rollback procedure was:

1. Revert the relevant image tag update.
2. Create and merge a pull request.
3. Argo CD detects the previous image tags.
4. Kubernetes rolls out the previous container images.
5. Verify application health and synchronization status.

Database schema rollback is not performed automatically.

**Current limitation:** The optimized pipeline may detect newer application source code after an image rollback and trigger another build.

Maintaining an intentional rollback therefore requires coordinating the desired image versions with the application source state.

Rollback behavior requires revalidation after the CI optimization.

## 11. Validation Results

| Scenario | Result |
|---|---|
| Automated image publication | Passed |
| Automated GitOps pull request | Passed |
| Automatic PR merge | Passed |
| CI/CD loop prevention | Passed |
| Automatic deployment to AKS | Passed |
| Self-healing after manual scaling | Passed |
| Resource pruning | Passed |
| Git-based image rollback before CI optimization | Passed |
| Restoration of latest image tags | Passed |
| Traefik migration to Argo CD | Passed |
| cert-manager migration to Argo CD | Passed |
| Certificate and ClusterIssuer migration | Passed |
| Traefik public IP preservation | Passed |
| AKS webhook configuration preservation | Passed |
| TLS certificate readiness after migration | Passed |
| All five Argo CD Applications healthy after migration | Passed |
| Optimized full image build | Passed |
| Frontend-only build and security scan | Passed |
| Backend-only and migration build and security scan | Passed |
| Documentation-only build prevention | Passed |
| Application tests during selective builds | Passed |
| Manual execution of scheduled security workflow | Passed |

Selective build scenarios were validated using isolated test pull requests that were closed without merging into `main`.

## 12. Design Trade-offs

- Application tests continue to run for all changes to maintain cross-component compatibility.
- Backend and migration images are rebuilt together because they share application source code.
- Changes to the main CI workflow trigger all image builds as a conservative validation strategy.
- The latest-revision check reduces the risk of outdated GitOps updates but does not provide an atomic deployment lock.
- Scheduled security scans detect vulnerabilities but do not automatically remediate them.
- Scheduled scans inspect the desired image versions defined in Git rather than querying the actual running containers in AKS.
- Performance measurements are based on individual workflow executions rather than controlled benchmarks.
- The rollback test validates image version reconciliation, not recovery from an actual application failure.
- Rollback behavior has not been revalidated after introducing component-specific change detection.
- Database migrations must remain compatible with application rollback requirements.
- Argo CD Application definitions require manual application. An App of Apps approach could automate their management in the future.
- Automatic pruning is disabled for critical certificate management resources, so their removal requires manual intervention.
- Helm release metadata remains in the cluster after infrastructure migration. Future configuration changes to migrated resources should be managed through Git and Argo CD rather than manual Helm upgrades.