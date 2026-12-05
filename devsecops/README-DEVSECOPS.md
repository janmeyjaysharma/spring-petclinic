# DevSecOps Pipeline – Spring PetClinic

Workflow: `.github/workflows/devsecops.yml` (GitHub Actions)

| Stage | Tool | Output | DefectDojo scan type |
|---|---|---|---|
| Secrets scanning | Gitleaks (full git history) | `gitleaks.json` | Gitleaks Scan |
| SAST | Semgrep (p/java, p/owasp-top-ten, p/secrets) | `semgrep.json` | Semgrep JSON Report |
| SBOM | CycloneDX Maven plugin + Syft (image) | `sbom-cyclonedx.json`, `sbom-image.json` | CycloneDX Scan |
| SCA | Grype (on SBOM) + Trivy (container image) | `grype.json`, `trivy-image.json` | Anchore Grype, Trivy Scan |
| DAST | OWASP ZAP full scan against the running container | `zap-report.xml` | ZAP Scan |
| Reporting | DefectDojo (started inside the pipeline) | screenshots artifact | – |

## How it works
1. Secrets, SAST and Build/SBOM/SCA/DAST jobs run in parallel.
2. The app is built with Maven, packaged in a non-root Docker image, started, and scanned by ZAP.
3. The final job starts DefectDojo with docker compose, imports every report through the
   `/api/v2/import-scan/` API (`devsecops/import_to_defectdojo.sh`), and takes screenshots with Playwright.

## Screenshots
See the `screenshots/` folder.

## Run DefectDojo locally (optional, persistent)
```bash
git clone https://github.com/DefectDojo/django-DefectDojo && cd django-DefectDojo
docker compose up -d
docker compose logs initializer | grep "Admin password:"
# then download the `all-reports` artifact and run:
DD_URL=http://localhost:8080 DD_PASS=<password> bash devsecops/import_to_defectdojo.sh
```
