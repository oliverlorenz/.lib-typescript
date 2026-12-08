#!/usr/bin/env bash
# Replaces leftover <REPO_NAME> placeholders from the oliverlorenz/.lib-typescript
# template with the real repo name and strips everything that only belongs to
# the template: marked blocks (`template-bootstrap:remove-*`), the `bootstrap`
# npm script and the template-only files listed below.
#
# Used by scripts/init-from-template.sh, scripts/create-lib.sh and the
# template smoke test workflow. Deleting the template-only files (this script
# included) is the last file operation.

set -euo pipefail

REPO_NAME="${1:?Usage: $0 <repo-name>}"

if [[ "$REPO_NAME" == ".lib-typescript" ]]; then
  echo "Refusing to run against the template repo itself." >&2
  exit 1
fi

cd "$(git rev-parse --show-toplevel)"

PLACEHOLDER_FILES=(
  package.json
  README.md
  CLAUDE.md
  .devcontainer/devcontainer.json
  src/index.ts
)

MARKED_FILES=(
  .github/workflows/release.yml
  CLAUDE.md
)

TEMPLATE_ONLY_FILES=(
  .github/workflows/template-smoke-test.yml
  scripts/replace-template-placeholders.sh
  scripts/init-from-template.sh
  scripts/create-lib.sh
  scripts/sync-template-issue.sh
)

for file in "${PLACEHOLDER_FILES[@]}"; do
  if [[ -f "$file" ]]; then
    sed -i "s/<REPO_NAME>/${REPO_NAME}/g" "$file"
  fi
done

squeeze_file="$(mktemp)"
trap 'rm -f "$squeeze_file"' EXIT

for file in "${MARKED_FILES[@]}"; do
  if [[ -f "$file" ]]; then
    sed -i '/template-bootstrap:remove-start/,/template-bootstrap:remove-end/d' "$file"
    sed -i '/template-bootstrap:remove-line/d' "$file"
    cat -s "$file" > "$squeeze_file"
    cat "$squeeze_file" > "$file"
  fi
done

sed -i '/"bootstrap": "scripts\/init-from-template.sh",/d' package.json

npm install

rm -f "${TEMPLATE_ONLY_FILES[@]}"
