#!/usr/bin/env bash
# Imports every scanner report into DefectDojo using the import-scan API.
set -u
DD_URL="${DD_URL:-http://localhost:8080}"
DD_USER="${DD_USER:-admin}"
DD_PASS="${DD_PASS:?DD_PASS not set}"
PRODUCT="Spring PetClinic"
PRODUCT_TYPE="DevSecOps Capstone"
ENGAGEMENT="${ENGAGEMENT:-CI pipeline}"

TOKEN=$(curl -s -X POST "$DD_URL/api/v2/api-token-auth/" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$DD_USER\",\"password\":\"$DD_PASS\"}" | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')
echo "Got API token"

import_scan () {
  local file="$1" scan_type="$2"
  if [ ! -s "reports/$file" ]; then echo "SKIP $file (missing)"; return; fi
  echo "Importing $file as '$scan_type'"
  curl -s -o /dev/null -w "  HTTP %{http_code}\n" -X POST "$DD_URL/api/v2/import-scan/" \
    -H "Authorization: Token $TOKEN" \
    -F "scan_type=$scan_type" \
    -F "file=@reports/$file" \
    -F "product_type_name=$PRODUCT_TYPE" \
    -F "product_name=$PRODUCT" \
    -F "engagement_name=$ENGAGEMENT" \
    -F "auto_create_context=true" \
    -F "active=true" -F "verified=false" \
    -F "minimum_severity=Info"
}

import_scan gitleaks.json        "Gitleaks Scan"          # Secrets scanning
import_scan semgrep.json         "Semgrep JSON Report"    # SAST
import_scan sbom-cyclonedx.json  "CycloneDX Scan"         # SBOM (app dependencies)
import_scan grype.json           "Anchore Grype"          # SCA
import_scan trivy-image.json     "Trivy Scan"             # SCA (container image)
import_scan zap-report.xml       "ZAP Scan"               # DAST
