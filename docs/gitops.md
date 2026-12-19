# GitOps and Continuous Delivery

GitHub Actions handles Continuous Integration (CI), while Argo CD provides GitOps-based Continuous Delivery (CD) to Azure Kubernetes Service (AKS).

The `main` branch is the source of truth for the desired application and GitOps-managed infrastructure state.

## 1. CI/CD Workflow

```text
Developer Pull Request
         |
         v
GitHub Actions: Tests, Validation, Build and Security Scan
         |
         v
Merge to main
         |
         v
Publish Container Images to GHCR
         |
         v
Update Helm Image Tags
         |
         v
Automated GitOps Pull Request
         |
         v
Merge GitOps Pull Request
         |
         v
Argo CD Synchronization
         |
         v
Azure Kubernetes Service
```

- Frontend and backend tests, Playwright end-to-end (E2E) tests, Helm validation, and Terraform validation run for all changes.
- Only affected container images are built and scanned.
- Images are published to GitHub Container Registry (GHCR) after merging into `main`.
- Images are tagged with their source Git commit SHA.
- Image tags are updated automatically using `yq`.
- Automated GitOps pull requests are merged after required checks pass.
- Argo CD reconciles the desired state with the cluster.

Terraform validation checks formatting recursively and runs `terraform init -backend=false` and `terraform validate` for both the `bootstrap` and `azure` configurations without accessing remote state or provisioning resources.

Pipeline configuration: [ci.yml](../.github/workflows/ci.yml).

## 2. Selective Container Builds

The original pipeline rebuilt all three container images regardless of which application component changed.

Component-specific change detection eliminates unnecessary builds, scans, image publication, and application rollouts.

| Changes | Frontend | Backend | Migration |
| --- | --- | --- | --- |
| `client/` | Build | Skip | Skip |
| `server/` | Skip | Build | Build |
| Both components | Build | Build | Build |
| `ci.yml` | Build | Build | Build |
| Documentation | Skip | Skip | Skip |
| Infrastructure | Skip | Skip | Skip |

Build decisions also account for undelivered application changes.

Backend and migration images share the server source directory and Dockerfile, so they are rebuilt together.

### Change Detection

- Pull requests compare changed files against the Git merge base.
- Pushes to `main` compare application source code against the source commits of the configured image tags.
- Unchanged components retain their existing image versions.
- If an image's source commit cannot be resolved, the corresponding component is rebuilt.

Comparing source commits instead of only the latest push prevents undelivered application changes from being overlooked.

### Concurrency and Loop Prevention

- Outdated pull request workflows are cancelled automatically.
- The pipeline checks that its commit is still the latest `main` revision before creating a GitOps pull request.
- Image-tag-only updates do not trigger unnecessary image builds when the configured images already represent the latest relevant application source code.

## 3. Performance Results

### Docker Build Optimization

| Scenario | Before | After | Reduction |
| --- | ---: | ---: | ---: |
| Full build | [120s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48827235437/job/150132735632) | [105s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48844171643/job/150192759164) | 12.5% |
| Frontend-only | [120s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48827235437/job/150132735632) | [36s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48846994818/job/150202769636) | 70.0% |
| Backend-only | [120s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48827235437/job/150132735632) | [97s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48847747621/job/150205689301) | 19.2% |
| Documentation-only | [120s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48827235437/job/150132735632) | [Skipped](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48848566497/job/150208297497) | 100% |

**Key achievement:** Reduced observed frontend-only Docker build time by 70% while preserving application tests and security validation.

Documentation-only changes skip image builds when no undelivered application changes exist.

### GitOps Loop Prevention

| Workflow | Duration |
| --- | ---: |
| Full pipeline | [4m 20s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48204766735) |
| Image-tag-only update | [1m 14s](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48205920146) |

An approximately 72% reduction in total workflow duration was observed for image-tag-only updates before introducing selective builds.

Measurements represent individual workflow executions rather than averaged benchmarks. Docker build reductions refer to the build job, not the entire CI pipeline.

## 4. Pipeline Security

| Control | Implementation |
| --- | --- |
| Dependency scanning | npm audit |
| Container vulnerability scanning | Trivy |
| Vulnerability gate | HIGH and CRITICAL vulnerabilities block image publication |
| Branch protection | Required application tests, change detection, Docker build, Helm validation, and Terraform validation |
| Automation credentials | Repository-scoped token stored in GitHub Actions Secrets |
| Runtime secrets | Azure Key Vault and Workload Identity |

### Scheduled Vulnerability Scanning

All three application images passed vulnerability checks during both [manual](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48846202753) and [scheduled](https://github.com/daniilshpak/personal-finance-devops/actions/runs/49434302737) workflow executions.

A separate workflow scans existing desired production images without rebuilding or deploying them.

| Parameter | Configuration |
| --- | --- |
| Schedule | Daily at 06:00 UTC |
| Manual execution | Enabled |
| Scanner | Trivy |
| Severity | HIGH, CRITICAL |
| Execution | Parallel matrix jobs |
| Fail-fast | Disabled |

Image references are retrieved from the Azure Helm values file.

Workflow configuration: [security-scan.yml](../.github/workflows/security-scan.yml).

## 5. Argo CD Applications

Argo CD manages six application and infrastructure components.

| Application | Responsibility | Namespace |
| --- | --- | --- |
| finance | Application workloads | finance |
| monitoring | Prometheus, Grafana and Alertmanager | monitoring |
| postgres-exporter | PostgreSQL metrics | monitoring |
| traefik | Ingress controller | traefik |
| cert-manager | Certificate management | cert-manager |
| certificates | TLS certificate resources | finance |

Application definitions are stored in [`infrastructure/argocd`](../infrastructure/argocd).

### Deployment Sources

- Custom Helm chart for the application.
- External Helm charts with pinned versions and repository-managed values.
- Kubernetes manifests for certificate resources.

### Synchronization

Automated synchronization reconciles cluster resources with the desired state in Git.

Self-healing corrects configuration drift. Pruning removes resources that are no longer defined in Git where enabled.

Pruning is intentionally disabled for cert-manager and certificates to reduce the risk of accidental resource deletion.

### Infrastructure Migration

Traefik, cert-manager, and certificate resources were migrated from manually managed deployments to Argo CD without uninstalling the existing Helm releases.

Verified results:

- Existing Traefik public IP address preserved.
- Existing TLS certificate preserved.
- AKS-managed webhook configuration preserved.

Targeted `ignoreDifferences` rules prevent conflicts with AKS-managed webhook namespace selectors.

## 6. Deployment Order

Argo CD Sync Waves enforce the application deployment sequence.

| Wave | Resources |
| ---: | --- |
| 0 | Configuration, Services, ServiceAccounts and SecretProviderClasses |
| 1 | Database migration Job |
| 2 | Backend Deployment and Horizontal Pod Autoscaler (HPA) |
| 3 | Frontend Deployment |

Database migrations must complete successfully before subsequent deployment waves proceed.

Migration Job names include a hash of the migration image tag, allowing a new Job to be created when the image version changes.

## 7. Rollback

A dedicated rollback mode prevents automatic image builds and GitOps image tag updates on `main`.

Rollback procedure:

1. Ensure no active image builds or pending automated GitOps pull requests remain.
2. Set `rollback.enabled: true` in `helm/finance/values-azure.yaml` and restore the required image tags.
3. Merge the rollback pull request.
4. Allow Argo CD to synchronize the selected image versions and verify application health.
5. Set `rollback.enabled: false` when ready to resume automated delivery.

Application tests and configuration validation remain active during rollback mode.

Database schema rollback is not performed automatically.

Rollback mode activation and normal delivery restoration were validated in CI. End-to-end Kubernetes rollback after CI optimization remains unverified.

## 8. Validation Results

| Scenario | Result |
| --- | --- |
| Automated image publication and GitOps delivery | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48204766735) |
| Automatic GitOps pull request merge | [Passed](https://github.com/daniilshpak/personal-finance-devops/pull/33) |
| Terraform validation | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/50429301597) |
| Rollback mode activation | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/50426219509) |
| Automated delivery restoration | [Passed](https://github.com/daniilshpak/personal-finance-devops/pull/92) |
| CI/CD loop prevention | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48205920146) |
| Self-healing and resource pruning | Passed |
| Git-based rollback before CI optimization | [Passed](https://github.com/daniilshpak/personal-finance-devops/pull/34) ([Restoration](https://github.com/daniilshpak/personal-finance-devops/pull/35)) |
| Infrastructure migration to Argo CD | [Passed](https://github.com/daniilshpak/personal-finance-devops/pull/45) |
| Public IP and TLS certificate preservation | Passed |
| Selective container builds | Passed ([Frontend](https://github.com/daniilshpak/personal-finance-devops/pull/48), [Backend](https://github.com/daniilshpak/personal-finance-devops/pull/49)) |
| Documentation-only build prevention | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48848566497) |
| Manual execution of the security scanning workflow | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/48846202753) |
| Automatic scheduled security scanning | [Passed](https://github.com/daniilshpak/personal-finance-devops/actions/runs/49434302737) |

Selective builds were validated using isolated test pull requests that were closed without merging into `main`.

Both manual and scheduled security scans completed successfully for all three application images.

## 9. Design Trade-offs

- Application tests run for all changes to maintain cross-component compatibility.
- The latest-revision check reduces deployment race conditions but does not provide an atomic deployment lock.
- Scheduled vulnerability scans inspect desired images in Git rather than actual running containers.
- Vulnerability remediation remains manual.
- End-to-end Kubernetes rollback after CI optimization remains unverified.
- Argo CD Application definitions are applied manually. An App of Apps approach could automate their management.
- Database migrations must remain compatible with application rollback requirements.
- Infrastructure changes are managed through Git and Argo CD after migration.