# GitOps and Continuous Delivery

## Overview

The project uses GitHub Actions for Continuous Integration (CI)
and Argo CD for GitOps-based Continuous Delivery (CD) to Azure
Kubernetes Service (AKS).

The `main` branch serves as the source of truth for the desired
application and managed infrastructure state.

## 1. CI/CD Pipeline

1. A developer creates a pull request.
2. GitHub Actions detects changed application components.
3. Application tests and Helm validation are performed.
4. Affected container images are built and scanned with Trivy.
5. After merging into `main`, the required images are published to GHCR.
6. Image tags are updated in `helm/finance/values-azure.yaml` using `yq`.
7. An automated GitOps pull request is created and merged after required checks pass.
8. Argo CD synchronizes the desired state with AKS.

Container images are tagged with their source Git commit SHA.

## 2. CI/CD Optimization

### Problem

The original pipeline rebuilt and scanned all three container
images even when only one application component had changed.

This increased CI execution time and caused unnecessary
image publication and application rollouts.

### Solution

Component-specific change detection was introduced to build,
scan and publish only affected container images.

| Changes | Frontend | Backend | Migration |
|---|---|---|---|
| `client/` | Build | Skip | Skip |
| `server/` | Skip | Build | Build |
| Both components | Build | Build | Build |
| `ci.yml` | Build | Build | Build |
| Documentation | Skip | Skip | Skip |
| Infrastructure | Skip | Skip | Skip |

Backend and migration images are rebuilt together because
they share the server source directory and Dockerfile.

Application tests and Helm validation continue to run
for all changes.

### Change Detection and Image Versioning

- **Pull requests:** Changed files are detected using a Git
  comparison against the merge base.
- **Pushes to main:** Application source code is compared
  against the source commits of the configured image tags.
- **Independent versioning:** Only affected image tags are
  updated. Unchanged components retain their existing versions.
- **Fallback:** If an image's source commit cannot be resolved,
  the corresponding component is rebuilt.

Comparing source commits instead of only the latest push
allows the pipeline to detect undelivered application changes.

Documentation and infrastructure changes skip image builds
when no undelivered application changes exist.

### Concurrency and Loop Prevention

Outdated pull request workflows are cancelled automatically.

Before creating a GitOps pull request, the pipeline verifies
that its commit is still the latest `main` revision.

Automated image tag updates do not trigger another image build
when the configured images already represent the latest
relevant application source code.

This reduces the risk of outdated deployments and prevents
recursive image builds and GitOps commits.

## 3. Performance Results

### Selective Container Builds

| Scenario | Before | After | Observed reduction |
|---|---:|---:|---:|
| Full build | 120s | 105s | 12.5% |
| Frontend-only | 120s | 36s | 70.0% |
| Backend-only | 120s | 97s | 19.2% |
| Documentation-only | 120s | Skipped | 100% |

**Key results:**

- Reduced observed frontend-only Docker-build time by 70%.
- Eliminated unnecessary image builds for documentation changes.
- Preserved application tests and security validation.

The measurements compare one historical Docker-build execution
with individual executions of the optimized pipeline.

Percentages refer to the Docker-build job, not the entire CI
pipeline. Results may vary between workflow runs.

### GitOps Loop Prevention

| Workflow execution | Duration |
|---|---:|
| Full pipeline | 4m 20s |
| Image-tag-only update | 1m 14s |

An approximately 72% reduction in total workflow duration
was observed for an image-tag-only update before introducing
component-specific builds.

These measurements represent individual workflow executions.

## 4. Security

The CI/CD pipeline implements the following security controls:

- Production dependency scanning with `npm audit`.
- Container vulnerability scanning with Trivy.
- HIGH and CRITICAL vulnerabilities block image publication.
- Required CI checks through GitHub branch protection.
- Repository-scoped token stored in GitHub Actions Secrets.
- Azure Key Vault integration through Workload Identity.

### Scheduled Vulnerability Scanning

A separate workflow scans existing desired production images
to detect newly discovered vulnerabilities.

| Parameter | Value |
|---|---|
| Workflow | `.github/workflows/security-scan.yml` |
| Schedule | Daily at 06:00 UTC |
| Manual execution | `workflow_dispatch` |
| Scanner | Trivy |
| Severity | HIGH, CRITICAL |
| Strategy | Parallel matrix jobs |
| Fail-fast | Disabled |

Image references are retrieved from the Azure Helm values file.

The workflow scans images stored in GHCR without rebuilding
or deploying them.

The initial manual execution completed successfully in 25 seconds.

Results are available under **GitHub Actions > Scheduled Security Scan**.

## 5. Argo CD and Infrastructure GitOps

Argo CD manages both application and infrastructure resources.

| Application | Source | Namespace | Prune |
|---|---|---|---|
| finance | Custom Helm chart | finance | Enabled |
| monitoring | External Helm chart | monitoring | Enabled |
| traefik | External Helm chart | traefik | Enabled |
| cert-manager | External Helm chart | cert-manager | Disabled |
| certificates | Kubernetes manifests | finance | Disabled |

All five Applications use automated synchronization
and self-healing.

### Deployment Sources

- **Custom Helm chart:** Application resources are rendered
  from `helm/finance` using `values-azure.yaml`.
- **External Helm charts:** Pinned chart versions are combined
  with custom values stored in the Git repository.
- **Kubernetes manifests:** Certificate and ClusterIssuer
  resources are applied directly without Helm rendering.

### Infrastructure Migration

Traefik, cert-manager and certificate resources were migrated
from manually managed deployments to Argo CD.

Existing resources were adopted without uninstalling
the Helm releases.

**Verified results:**

- Traefik public IP address preserved.
- Existing TLS certificate preserved.
- AKS-managed webhook configuration preserved.
- All five Applications Synced and Healthy.

Automatic pruning is disabled for cert-manager and certificates
to reduce the risk of accidental resource deletion.

Targeted `ignoreDifferences` rules preserve AKS-managed
webhook namespace selector expressions.

Argo CD Application definitions are stored in
`infrastructure/argocd` and are applied manually using `kubectl`.

## 6. Deployment Order

Argo CD Sync Waves control the application deployment sequence.

| Wave | Resources |
|---:|---|
| 0 | Configuration, Services, ServiceAccounts and SecretProviderClasses |
| 1 | Database migration Job |
| 2 | Backend Deployment and HPA |
| 3 | Frontend Deployment |

The migration Job must complete successfully before
subsequent deployment waves proceed.

Migration Job names include a hash of the migration image tag,
allowing a new Job to be created when the image version changes.

## 7. Rollback

Git-based image rollback was validated before introducing
component-specific change detection.

The original procedure was:

1. Revert the relevant image tag update.
2. Merge the rollback pull request.
3. Allow Argo CD to synchronize the previous image versions.
4. Verify application health.

Database schema rollback is not performed automatically.

The optimized pipeline may detect newer application source code
after a rollback and trigger another build.

Rollback behavior therefore requires revalidation.

## 8. Validation Results

| Scenario | Result |
|---|---|
| Automated image publication and GitOps delivery | Passed |
| Automatic GitOps PR merge | Passed |
| CI/CD loop prevention | Passed |
| Self-healing and resource pruning | Passed |
| Git-based rollback before CI optimization | Passed |
| Infrastructure migration to Argo CD | Passed |
| Public IP and TLS certificate preservation | Passed |
| Optimized full image build | Passed |
| Frontend-only build and scan | Passed |
| Backend-only and migration build and scan | Passed |
| Documentation-only build prevention | Passed |
| Manual scheduled security workflow execution | Passed |

Selective builds were validated using isolated test pull
requests that were closed without merging into `main`.

## 9. Design Trade-offs

- Application tests run for all changes to maintain
  cross-component compatibility.
- The latest-revision check reduces deployment race conditions
  but does not provide an atomic deployment lock.
- Scheduled scans inspect desired images in Git rather than
  actual running containers in AKS.
- Vulnerability remediation remains manual.
- Automatic scheduled execution and rollback after CI
  optimization require further verification.
- Argo CD Application definitions require manual application.
  An App of Apps approach could automate their management.
- Database migrations must remain compatible with
  application rollback requirements.
- Helm release metadata remains after infrastructure migration.
  Future changes should be managed through Git and Argo CD.