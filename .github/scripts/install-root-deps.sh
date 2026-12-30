#!/usr/bin/env bash
# Install the library's JS toolchain from the committed pnpm lockfile.
# `npm install` is not reproducible here (no package-lock.json) and can pull
# transitive packages that break ESLint 6.
set -euo pipefail

corepack enable
corepack prepare pnpm@9 --activate
pnpm install --frozen-lockfile
