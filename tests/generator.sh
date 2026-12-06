#!/usr/bin/env bash
set -euo pipefail

template=$(cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd -- "$work"

mkdir bin
export REPO_REQUEST="$work/repo-request"
cat > bin/gh <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
[[ $# == 9 && $1 == repo && $2 == create && $4 == --private &&
   $5 == --source && $7 == --remote && $8 == origin && $9 == --push ]]
[[ $(git -C "$6" branch --show-current) == main ]]
[[ $(git -C "$6" log -1 --format='%an <%ae>') == 'Arkaa Engineering <engineering@arkaadigital.com>' ]]
[[ -f "$6/module.yaml" ]]
printf '%s\n' "$3" > "$REPO_REQUEST"
STUB
chmod +x bin/gh
export PATH="$work/bin:$PATH"

generator="$template/scripts/new-module.sh"
"$generator" --dry-run CLM 'Claims: "Review" & Intake' claimsservice
sample=arkaa-module-claims
test ! -e "$REPO_REQUEST"
test ! -e "$sample/.git"
test ! -e "$sample/scripts/new-module.sh"
test ! -e "$sample/.github/workflows/generator.yml"
sh "$sample/tests/layout.sh"
grep -Fx 'code: CLM' "$sample/module.yaml"
grep -Fx 'name: "Claims: \"Review\" & Intake"' "$sample/module.yaml"
grep -Fx '  title: "Claims: \"Review\" & Intake HTTP API"' "$sample/contracts/openapi.yaml"
grep -Fq 'Claims: &quot;Review&quot; &amp; Intake' "$sample/claims-ui/src/widgets.ts"
grep -Fx 'CREATE SCHEMA IF NOT EXISTS claimsservice;' \
  "$sample/claims-core/src/main/resources/db/migration/V1__baseline.sql"
grep -Fx 'public class ClaimsApplication {' \
  "$sample/claims-boot/src/main/java/com/arkaa/claims/boot/ClaimsApplication.java"
grep -Fx '        working-directory: claims-ui' "$sample/.github/workflows/verify.yml"

python3 - "$template" "$sample" <<'PY'
import json
from pathlib import Path
import sys

template, generated = map(Path, sys.argv[1:])
before = json.loads((template / "sample-ui/package-lock.json").read_text())
after = json.loads((generated / "claims-ui/package-lock.json").read_text())
before["name"] = before["packages"][""]["name"] = "claims-ui"
assert before == after
PY

if "$generator" CLM 'Duplicate' claimsservice --dry-run; then
  echo 'Existing output directory was accepted' >&2
  exit 1
fi
if "$generator" --dry-run CLM 'Invalid schema' '../unsafe'; then
  echo 'Invalid schema was accepted' >&2
  exit 1
fi
grep -Fx 'name: "Claims: \"Review\" & Intake"' "$sample/module.yaml"
test ! -e "$REPO_REQUEST"

"$generator" INV 'Inventory' inventoryservice
test "$(cat "$REPO_REQUEST")" = 'Arkaa-Digital/arkaa-module-inventory'
