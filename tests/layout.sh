#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
for path in module.yaml CONTRIBUTING.md spec/README.md contracts/openapi.yaml contracts/asyncapi.yaml \
    sample-api/pom.xml sample-core/pom.xml sample-boot/pom.xml sample-ui/federation.config.js \
    sample-core/src/main/resources/db/migration/V1__baseline.sql \
    seed/masters.yaml seed/print-templates.yaml seed/workflows.yaml seed/roles.yaml; do
    test -s "$path" || { printf 'Missing %s\n' "$path" >&2; exit 1; }
done
