# GitOps and Continuous Delivery

## Overview

The project uses GitHub Actions for Continuous Integration
and Argo CD for GitOps-based Continuous Delivery to Azure
Kubernetes Service (AKS).

The main branch serves as the source of truth for the
desired application state.

## CI/CD Pipeline

1. A developer creates a pull request.
2. GitHub Actions runs code validation, unit, integration
   and E2E tests, Helm validation and container security scans.
3. After merging into main, the pipeline builds and publishes
   frontend, backend and migration images to GHCR.
4. Images are tagged with the Git commit SHA.
5. The pipeline updates image tags in
   helm/finance/values-azure.yaml using yq.
6. A GitOps pull request is automatically created.
7. After required checks pass, the pull request is
   automatically merged.
8. Argo CD detects the changes and synchronizes the
   application with AKS.

## Argo CD Configuration

- Namespace: argocd
- Application: finance
- Target branch: main
- Helm chart: helm/finance
- Values file: values-azure.yaml
- Destination namespace: finance

Automated synchronization is configured with:

- Auto Sync: applies changes from Git automatically.
- Self-Heal: corrects configuration drift in the cluster.
- Prune: removes resources that are no longer defined in Git.

## Deployment Order

Argo CD Sync Waves control the deployment sequence.

| Wave | Resources |
|------|-----------|
| 0 | Configuration, Services, ServiceAccounts and SecretProviderClasses |
| 1 | Database migration Job |
| 2 | Backend Deployment and HPA |
| 3 | Frontend Deployment |

The migration Job must complete successfully before
subsequent deployment waves proceed.

Migration Job names include a hash of the migration image
tag, allowing a new Job to be created when the tag changes.

## Security

- Container images are scanned with Trivy.
- HIGH and CRITICAL vulnerabilities block image publication.
- Branch protection requires successful CI checks.
- A repository-scoped token is stored in GitHub Actions
  Secrets for automated GitOps pull requests.
- Application database credentials are retrieved from
  Azure Key Vault using Workload Identity.
- Argo CD is accessed locally through kubectl port-forward.

## Preventing CI/CD Loops

The pipeline detects changes to the Azure Helm values file.

When only values-azure.yaml changes on main, Docker Build
and GitOps image tag updates are skipped.

Validation and application tests continue to run.

This prevents recursive image builds and GitOps commits.

### Observed Pipeline Duration

| Pipeline execution | Duration |
|--------------------|----------|
| Full pipeline | 4m 20s |
| Image-tag-only update | 1m 14s |

The observed execution time was reduced by approximately
72% for the image-tag-only update.

These measurements represent individual workflow runs,
not an averaged benchmark.

## Rollback

Application image versions can be rolled back through Git
without manually modifying Kubernetes resources.

1. Revert the image tag update.
2. Create and merge a pull request.
3. Argo CD detects the previous image tags.
4. Kubernetes rolls out the previous container images.
5. Verify application health and synchronization status.

Database schema rollback is not performed automatically.

## Validation Results

| Scenario | Result |
|----------|--------|
| Automated image publication | Passed |
| Automated GitOps pull request | Passed |
| Automatic PR merge | Passed |
| CI/CD loop prevention | Passed |
| Automatic deployment to AKS | Passed |
| Self-healing after manual scaling | Passed |
| Resource pruning | Passed |
| Git-based image rollback | Passed |
| Restoration of latest image tags | Passed |

## Design Trade-offs

- All three images currently share the same commit SHA.
- Changes outside the Azure values file trigger a full
  image build, even when application code is unchanged.
- Component-specific build detection could reduce
  unnecessary builds in the future.
- The rollback test validates image version reconciliation,
  not recovery from an actual application failure.
- Database migrations must remain compatible with
  application rollback requirements.