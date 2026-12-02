# Troubleshooting

Selected technical issues encountered while building the project's DevOps infrastructure.

## 1. Vulnerable npm Dependencies

**Problem:** CI failed after enabling mandatory security checks for high and critical vulnerabilities in production dependencies.

**Investigation:** Used `npm audit` and `npm explain` to identify vulnerable packages and trace their dependency chains. Some vulnerabilities remained in transitive dependencies (`deepmerge-ts` and `effect`) introduced through Prisma.

**Resolution:**
- Updated vulnerable dependencies with `npm audit fix`.
- Added scoped npm overrides for the remaining vulnerable dependencies.
- Updated lockfiles and kept the blocking security check enabled.

**Verification:** Production dependency audits and CI checks passed.

**Related commits:**
- [Enable security checks](https://github.com/daniilshpak/personal-finance-devops/commit/43fe0e4)
- [Fix vulnerable dependencies](https://github.com/daniilshpak/personal-finance-devops/commit/995377c)

---

## 2. Container Image Vulnerabilities

**Problem:** Trivy detected high and critical vulnerabilities in container images.

**Investigation:** Reviewed scan results and identified vulnerable Alpine packages and npm tooling that was not needed at runtime.

**Resolution:**
- Updated Alpine packages during image builds.
- Removed npm and npx from backend runtime and migration images.
- Ran application and migration commands directly through Node.js.
- Configured backend and migration containers to run as a non-root user for additional security.

**Verification:** All three application images (frontend, backend, and migration) passed the Trivy security check. The CI pipeline blocks image publication if high or critical vulnerabilities are detected.

**Related commits:**
- [Improve container security](https://github.com/daniilshpak/personal-finance-devops/commit/a707b45)
- [Integrate Trivy](https://github.com/daniilshpak/personal-finance-devops/commit/107bb9b)