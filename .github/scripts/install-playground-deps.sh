#!/usr/bin/env bash
# Install a playground app's JS dependencies from its lockfile when present.
set -euo pipefail

dir="${1:?playground directory required}"
cd "${dir}"

if [[ -f pnpm-lock.yaml ]]; then
  corepack enable
  corepack prepare pnpm@9 --activate
  pnpm install --frozen-lockfile
elif [[ -f package-lock.json ]]; then
  npm ci
else
  npm install
fi
