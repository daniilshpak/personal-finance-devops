# Troubleshooting

Selected technical issues encountered during the implementation of the project's DevOps infrastructure, including their investigation, resolution, and verification.

## 1. Redundant CI/CD Builds

**Problem:** Automated Helm image tag updates triggered additional CI pipeline runs and unnecessary container image builds, even when application source code remained unchanged.

**Investigation:** Analyzed workflow triggers, changed files, and image build conditions to identify the cause of redundant builds.

**Resolution:**

- Implemented loop prevention to avoid redundant image builds after automated image tag updates.
- Introduced component-specific change detection based on the source commits associated with configured image tags.
- Skipped unnecessary image builds when application source code remained unchanged.
- Preserved application tests, Helm validation, and security checks.

**Verification:**

- GitOps loop prevention: observed workflow duration decreased from 4m 20s to 1m 14s for image-tag-only updates, a reduction of approximately 72%.
- Selective builds: observed build job duration decreased from 120s to 36s for frontend-only changes, a reduction of 70%.

These results were recorded during separate optimization stages.

**Related documentation:** [GitOps and CI/CD](gitops.md)

## 2. Database Migration Startup Failure

**Problem:** The database migration Job failed with Prisma error P1001 because PostgreSQL was not reachable at `postgresql:5432` during startup. A subsequent retry completed successfully.

**Investigation:** Inspected Kubernetes Pod and Job statuses using `kubectl` and analyzed migration container logs. Database readiness was identified as the likely cause.

**Resolution:**

- Added an init container to the migration workload.
- Used `pg_isready` to check PostgreSQL availability.
- Delayed migration execution until PostgreSQL accepted connections.

**Verification:** The init container detected that PostgreSQL was unavailable during startup and waited until it became ready. The migration Job completed on the first attempt without failed migration Pods.

**Related commit:**

- [Fix migration startup failure](https://github.com/daniilshpak/personal-finance-devops/commit/89bb481)

## 3. Container Image Vulnerabilities

**Problem:** Trivy detected HIGH and CRITICAL vulnerabilities in application container images.

**Investigation:** Analyzed vulnerability scan results and identified vulnerable Alpine packages and npm tooling that was unnecessary at runtime.

**Resolution:**

- Updated Alpine packages during image builds.
- Removed npm and npx from backend runtime and migration images.
- Executed application and migration commands directly through Node.js.
- Configured backend and migration containers to run as a non-root user.

**Verification:** Frontend, backend, and migration images passed Trivy vulnerability scans. The CI pipeline blocks image publication when HIGH or CRITICAL vulnerabilities are detected.

**Related commits:**

- [Improve container security](https://github.com/daniilshpak/personal-finance-devops/commit/a707b45)
- [Integrate Trivy](https://github.com/daniilshpak/personal-finance-devops/commit/107bb9b)

## 4. Vulnerable npm Dependencies

**Problem:** Mandatory security checks revealed HIGH and CRITICAL vulnerabilities in production dependencies inherited from the original application.

**Investigation:** Used `npm audit` and `npm explain` to identify vulnerable packages and trace their dependency chains. Remaining vulnerabilities were found in transitive dependencies (`deepmerge-ts` and `effect`) introduced through Prisma.

**Resolution:**

- Updated vulnerable dependencies using `npm audit fix`.
- Added scoped npm overrides for remaining vulnerable dependencies.
- Updated dependency lockfiles without weakening the security gate.

**Verification:** Production dependency audits and CI checks passed.

**Related commits:**

- [Enable security checks](https://github.com/daniilshpak/personal-finance-devops/commit/43fe0e4)
- [Fix vulnerable dependencies](https://github.com/daniilshpak/personal-finance-devops/commit/995377c)