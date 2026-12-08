#!/usr/bin/env bash
# Run once, right after generating a new repo from oliverlorenz/.lib-typescript
# via "Use this template" and cloning it. Replaces <REPO_NAME> placeholders
# with the real repo name (read from the `origin` remote), strips
# template-only scaffolding (including this script), and commits the result.
#
# scripts/create-lib.sh does all of this, including the push, in one command.

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

REMOTE_URL="$(git remote get-url origin)"
REPO_NAME="$(basename -s .git "$REMOTE_URL")"

./scripts/replace-template-placeholders.sh "$REPO_NAME"

git add -A
git commit -m "chore: bootstrap repo from .lib-typescript template

Replaces <REPO_NAME> placeholders with ${REPO_NAME} and removes
template-only scaffolding."

echo "Done. Review the changes, fill in package.json's description, then push."
echo "After the push, run scripts/setup-ruleset.sh once to protect main (required checks for auto-merge)."
