#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

dry_run=false
if [[ ${1:-} == --dry-run ]]; then
  dry_run=true
  shift
elif [[ $# == 4 && $4 == --dry-run ]]; then
  dry_run=true
  set -- "$1" "$2" "$3"
fi
[[ $# == 3 ]] || fail 'Usage: scripts/new-module.sh [--dry-run] CODE NAME SCHEMA'

code=$1
name=$2
schema=$3
[[ $code =~ ^[A-Z][A-Z0-9]{0,9}$ ]] || fail 'Use an uppercase module code of up to 10 letters or digits.'
[[ $name =~ [^[:space:]] && ! $name =~ [[:cntrl:]] ]] || fail 'Use a nonempty, single-line module name.'
[[ $schema =~ ^[a-z][a-z0-9]{0,55}service$ ]] || fail 'Use a lowercase schema in the form <module>service.'
slug=${schema%service}
case $slug in
  abstract|assert|boolean|break|byte|case|catch|char|class|const|continue|default|do|double|else|enum|extends|false|final|finally|float|for|goto|if|implements|import|instanceof|int|interface|long|native|new|null|package|private|protected|public|return|short|static|strictfp|super|switch|synchronized|this|throw|throws|transient|true|try|void|volatile|while)
    fail 'The module part of the schema must be a valid package name.'
    ;;
esac
if ! $dry_run; then
  command -v gh >/dev/null || fail 'Repository creation requires an authenticated repository client.'
fi

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
repo="arkaa-module-$slug"
destination="$(pwd -P)/$repo"
mkdir -- "$destination" || fail "Cannot create a fresh output directory at $destination."
trap 'rm -rf -- "$destination"' EXIT

git -C "$root" archive HEAD -- . ':(exclude)scripts' \
  ':(exclude)tests/generator.sh' ':(exclude).github/workflows/generator.yml' |
  tar -xf - -C "$destination"

python3 - "$destination" "$code" "$name" "$schema" "$slug" <<'PY'
import html
import json
from pathlib import Path
import re
import sys

output, code, name, schema, slug = sys.argv[1:]
root = Path(output)
class_prefix = slug[:1].upper() + slug[1:]
html_name = html.escape(name).translate({
    ord(character): f"&#{ord(character)};" for character in "\\{}@"
})
replacements = {
    "sample": slug,
    "sampleservice": schema,
    "SAMPLE": code,
    "SampleApplication": class_prefix + "Application",
    "SampleWidget": class_prefix + "Widget",
    "Sample Module": html_name,
}
placeholders = re.compile(r"\b(?:" + "|".join(replacements) + r")\b")
renamed_paths = {"sample": slug, "SampleApplication.java": class_prefix + "Application.java"}
renamed_paths.update({f"sample-{part}": f"{slug}-{part}" for part in ("api", "boot", "core", "ui")})

for path in sorted(root.rglob("*"), key=lambda entry: len(entry.parts), reverse=True):
    if path.is_file() and not path.is_symlink() and path.name not in {"AGENTS.md", "CLAUDE.md"}:
        relative = path.relative_to(root).as_posix()
        try:
            source = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if relative == "README.md":
            content = (
                f"# {html.escape(name)}\n\n"
                "See [build and verification instructions](docs/context.md) "
                "and the [module specification outline](spec/README.md).\n"
            )
        elif relative == "docs/context.md":
            instructions = source.split("\n\n", 2)[2]
            content = "# Module context\n\n" + placeholders.sub(
                lambda match: replacements[match[0]], instructions
            )
        elif relative in {"contracts/openapi.yaml", "contracts/asyncapi.yaml"}:
            suffix = "HTTP API" if relative.endswith("/openapi.yaml") else "events"
            content = source.replace(
                f"title: Sample module {suffix}", f"title: {json.dumps(name + ' ' + suffix, ensure_ascii=False)}"
            )
        elif relative == "module.yaml":
            content = source.replace("name: Sample Module", f"name: {json.dumps(name, ensure_ascii=False)}")
            content = re.sub(r"^(code|licence-sku): SAMPLE$", rf"\1: {code}", content, flags=re.M)
        elif relative == "sample-ui/package-lock.json":
            content = source.replace('"sample-ui"', f'"{slug}-ui"', 2)
        else:
            content = placeholders.sub(lambda match: replacements[match[0]], source)
        if content != source:
            path.write_text(content, encoding="utf-8")
    if path.name in renamed_paths:
        path.rename(path.with_name(renamed_paths[path.name]))
PY

trap - EXIT
printf 'Generated %s\n' "$destination"
if $dry_run; then
  exit 0
fi

git -C "$destination" init --quiet --initial-branch=main
git -C "$destination" add --all
git -C "$destination" -c user.name='Arkaa Engineering' -c user.email='engineering@arkaadigital.com' \
  commit --quiet -m 'Initialize module'
gh repo create "Arkaa-Digital/$repo" --private --source "$destination" --remote origin --push
