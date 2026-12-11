GitOps and Continuous Delivery

Overview

The project uses GitHub Actions for Continuous Integration and Argo CD for GitOps-based Continuous Delivery to Azure Kubernetes Service (AKS).

The main branch serves as the source of truth for the desired application and managed infrastructure state.

CI/CD Pipeline

1. A developer creates a pull request.
2. GitHub Actions detects which application components have changed.
3. Code validation, unit, integration and E2E tests, and Helm validation are performed.
4. Affected container images are built and scanned for vulnerabilities.
5. After merging into main, the pipeline builds and publishes the required images to GitHub Container Registry (GHCR).
6. Images are tagged with the Git commit SHA.
7. The pipeline updates only the affected image tags in helm/finance/values-azure.yaml using yq.
8. A GitOps pull request is automatically created.
9. After required checks pass, the pull request is automatically merged.
10. Argo CD detects the changes and synchronizes the application with AKS.

CI/CD Pipeline Optimization

Problem

The original pipeline rebuilt and scanned all three container images even when changes affected only one application component.

This resulted in unnecessary:

* Container image builds.
* Vulnerability scans.
* Image publication.
* Application rollouts.
* CI execution time and runner resource consumption.

Solution

Component-specific change detection was introduced to build, scan and publish only the affected container images.

Changed files	Frontend	Backend	Migration
client/	Build	Skip	Skip
server/	Skip	Build	Build
Both components	Build	Build	Build
ci.yml	Build	Build	Build
Documentation only	Skip	Skip	Skip
Infrastructure only	Skip	Skip	Skip

The backend and migration images are treated as related components because they share the server source directory and Dockerfile.

Application tests and Helm validation continue to run regardless of which component has changed.

Change Detection

Change detection uses different strategies depending on the workflow event.

Pull requests

The pipeline compares the pull request branch with its merge base to identify changes affecting the frontend or backend.

Pushes to main

The pipeline reads the currently configured image tags from helm/finance/values-azure.yaml.

Each image tag represents the Git commit SHA from which the corresponding image was built.

The pipeline compares that commit with the current main revision to determine whether the component requires rebuilding.

This approach allows the pipeline to detect application changes that have not yet been delivered, even when intermediate workflow runs are skipped or superseded.

If an image’s source commit cannot be resolved, the corresponding component is rebuilt as a fallback.

Independent Image Versioning

Frontend, backend and migration images no longer need to share the same commit SHA.

When only the frontend changes, its image tag is updated while the backend and migration tags remain unchanged.

When the backend changes, both backend and migration image tags are updated.

This reduces unnecessary image publication and application rollouts.

Concurrent Workflow Execution

GitHub Actions concurrency groups control overlapping workflow executions.

* Outdated pull request workflow runs are cancelled when newer changes are pushed.
* Running main branch workflows are not automatically cancelled.
* Before creating a GitOps update, the pipeline verifies that its commit is still the latest main revision.
* If a newer revision exists, the outdated workflow stops before creating its GitOps pull request.

This reduces the risk of delivering outdated application versions.

Comparing application source code against the configured image tags allows subsequent workflows to include changes that have not yet been delivered.

Preventing CI/CD Loops

Automated GitOps pull requests update image tags in the Azure Helm values file.

When the configured image versions already represent the latest relevant application source code, these updates do not trigger another image build.

Application tests and Helm validation continue to run, but Docker builds and subsequent GitOps image tag updates are skipped.

This prevents recursive image builds and automated GitOps commits.

Scheduled Security Scanning

Selective builds reduce unnecessary image scanning during regular CI execution.

However, new vulnerabilities may be discovered in existing container images even when application source code has not changed.

A separate scheduled security workflow addresses this risk.

Workflow: .github/workflows/security-scan.yml

* Runs daily at 06:00 UTC.
* Supports manual execution through workflow_dispatch.
* Reads the desired production image references from the Azure Helm values file.
* Scans frontend, backend and migration images independently using a matrix strategy.
* Uses Trivy to detect HIGH and CRITICAL vulnerabilities.
* Allows all image scans to complete independently if one scan fails.

The workflow scans existing images stored in GHCR without rebuilding, publishing or deploying them.

Scan results are available in GitHub Actions.

Performance Results

Container Build and Security Scan Optimization

The following measurements compare an observed historical execution of the original Docker-build job with individual executions of the optimized pipeline.

Scenario	Original Docker-build	Optimized Docker-build	Observed reduction
Full build	120s	105s	12.5%
Frontend-only	120s	36s	70.0%
Backend-only	120s	97s	19.2%
Documentation-only	120s	Skipped	100%

Frontend-only changes reduced the observed Docker-build execution time by 84 seconds.

Documentation-only changes eliminated the need for container builds and image security scans when no application changes were pending.

The optimization reduces unnecessary CI work and can shorten developer feedback cycles.

These measurements represent individual workflow executions rather than a controlled or averaged benchmark. Execution times may vary depending on runner performance, caching and external services.

The percentages refer specifically to the Docker-build job, not the entire CI pipeline.

Historical GitOps Loop Prevention Results

Before component-specific build optimization, the following pipeline execution times were observed:

Pipeline execution	Duration
Full pipeline	4m 20s
Image-tag-only update	1m 14s

Skipping unnecessary image builds reduced the observed execution time by approximately 72% for the image-tag-only update.

These historical measurements represent individual workflow runs.

Argo CD Configuration

* Namespace: argocd
* Application: finance
* Target branch: main
* Helm chart: helm/finance
* Values file: values-azure.yaml
* Destination namespace: finance

Automated synchronization for the finance application is configured with:

* Auto Sync: applies changes from Git automatically.
* Self-Heal: corrects configuration drift in the cluster.
* Prune: removes managed resources that are no longer defined in Git.

Infrastructure GitOps

Argo CD manages both application and infrastructure resources.

Application	Source	Namespace	Auto Sync	Self-Heal	Prune
finance	Custom Helm chart	finance	Enabled	Enabled	Enabled
monitoring	External Helm chart	monitoring	Enabled	Enabled	Enabled
traefik	External Helm chart	traefik	Enabled	Enabled	Enabled
cert-manager	External Helm chart	cert-manager	Enabled	Enabled	Disabled
certificates	Kubernetes manifests	finance	Enabled	Enabled	Disabled

Helm-Based Deployments

External Helm charts use pinned chart versions and custom values stored in the project’s Git repository.

Argo CD retrieves the Helm chart and custom values, renders them into Kubernetes manifests and applies the resulting resources to AKS.

This approach is used for finance, monitoring, Traefik and cert-manager.

Manifest-Based Deployments

Certificate and ClusterIssuer resources are defined as ready-to-use Kubernetes manifests stored in the Git repository.

Argo CD applies these manifests directly without Helm rendering.

The cert-manager controller watches these resources and handles TLS certificate issuance and renewal.

Synchronization and Safety

Automatic pruning is disabled for cert-manager and certificates to reduce the risk of accidental deletion of critical certificate management resources.

Targeted ignoreDifferences rules preserve AKS-managed webhook namespace selector expressions during cert-manager synchronization.

Argo CD Application definitions are stored in infrastructure/argocd and are currently applied manually using kubectl.

Changes to managed Helm values, Helm templates and Kubernetes manifests are synchronized automatically from main.

Changes to the Argo CD Application definitions themselves require manual application.

Infrastructure Migration

Traefik, cert-manager, Certificate and ClusterIssuer resources were migrated from manually managed deployments to Argo CD management.

Existing resources were adopted without uninstalling the Helm releases.

The migration preserved the Traefik public IP address, existing TLS certificate and AKS-managed webhook configuration.

All five Argo CD Applications were verified as Synced and Healthy after the migration.

Deployment Order

Argo CD Sync Waves control the deployment sequence within the finance application.

Wave	Resources
0	Configuration, Services, ServiceAccounts and SecretProviderClasses
1	Database migration Job
2	Backend Deployment and HPA
3	Frontend Deployment

The migration Job must complete successfully before subsequent deployment waves proceed.

Migration Job names include a hash of the migration image tag, allowing a new Job to be created when the tag changes.

Security

* Production application dependencies are checked using npm audit.
* Newly built container images are scanned with Trivy.
* HIGH and CRITICAL vulnerability findings from image scans block image publication.
* Existing desired production images are scanned by a separate scheduled workflow.
* Branch protection requires successful CI checks.
* A repository-scoped token is stored in GitHub Actions Secrets for automated GitOps pull requests.
* Application database credentials are retrieved from Azure Key Vault using Workload Identity.
* Argo CD is accessed locally through kubectl port-forward.

Rollback

Application image versions can be rolled back through Git without manually modifying Kubernetes resources.

1. Revert the relevant image tag update.
2. Create and merge a pull request.
3. Argo CD detects the previous image tags.
4. Kubernetes rolls out the previous container images.
5. Verify application health and synchronization status.

Database schema rollback is not performed automatically.

The optimized change detection mechanism may identify newer application source code after an image rollback and trigger another build. Maintaining an intentional rollback therefore requires coordinating the desired image versions with the application source state.

Validation Results

Scenario	Result
Automated image publication	Passed
Automated GitOps pull request	Passed
Automatic PR merge	Passed
CI/CD loop prevention	Passed
Automatic deployment to AKS	Passed
Self-healing after manual scaling	Passed
Resource pruning	Passed
Git-based image rollback before CI optimization	Passed
Restoration of latest image tags	Passed
Traefik migration to Argo CD	Passed
cert-manager migration to Argo CD	Passed
Certificate and ClusterIssuer migration	Passed
Traefik public IP preservation	Passed
AKS webhook configuration preservation	Passed
TLS certificate readiness after migration	Passed
All five Argo CD Applications Synced and Healthy after migration	Passed
Optimized full image build	Passed
Frontend-only build and security scan	Passed
Backend-only and migration build and security scan	Passed
Documentation-only build prevention	Passed
Application tests during selective builds	Passed
Manual execution of scheduled security workflow	Passed

Selective build scenarios were validated using isolated test pull requests that were closed without merging into main.

Design Trade-offs

* Application tests continue to run for all changes to maintain cross-component compatibility.
* Backend and migration images are rebuilt together because they share application source code.
* Changes to the main CI workflow trigger all image builds as a conservative validation strategy.
* The latest-revision check reduces the risk of outdated GitOps updates but does not provide an atomic deployment lock.
* Scheduled security scans detect vulnerabilities but do not automatically remediate them.
* Scheduled scans inspect the desired image versions defined in Git rather than querying the actual running containers in AKS.
* Performance measurements are based on individual workflow executions rather than controlled benchmarks.
* The rollback test validates image version reconciliation, not recovery from an actual application failure.
* Rollback behavior has not been revalidated after introducing component-specific change detection.
* Database migrations must remain compatible with application rollback requirements.
* Argo CD Application definitions require manual application. An App of Apps approach could automate their management in the future.
* Automatic pruning is disabled for critical certificate management resources, so their removal requires manual intervention.
* Helm release metadata remains in the cluster after infrastructure migration. Future configuration changes to migrated resources should be managed through Git and Argo CD rather than manual Helm upgrades.