#!/usr/bin/env bash
# Install a pinned Maestro CLI. The upstream install script always fetches
# latest, which makes E2E results drift between runs.
set -euo pipefail

MAESTRO_VERSION="${MAESTRO_VERSION:-2.14.0}"
INSTALL_ROOT="${HOME}/.maestro"
ZIP_URL="https://github.com/mobile-dev-inc/maestro/releases/download/cli-${MAESTRO_VERSION}/maestro.zip"

if [[ -x "${INSTALL_ROOT}/bin/maestro" ]]; then
  current="$("${INSTALL_ROOT}/bin/maestro" --version 2>/dev/null || true)"
  if [[ "${current}" == *"${MAESTRO_VERSION}"* ]]; then
    echo "Maestro ${MAESTRO_VERSION} already installed"
    echo "${INSTALL_ROOT}/bin" >> "${GITHUB_PATH:-/dev/null}"
    exit 0
  fi
fi

tmpdir="$(mktemp -d)"
cleanup() { rm -rf "${tmpdir}"; }
trap cleanup EXIT

for attempt in 1 2 3; do
  echo "Downloading Maestro ${MAESTRO_VERSION} (attempt ${attempt})..."
  if curl -fsSL "${ZIP_URL}" -o "${tmpdir}/maestro.zip"; then
    break
  fi
  if [[ "${attempt}" -eq 3 ]]; then
    echo "Failed to download Maestro ${MAESTRO_VERSION}" >&2
    exit 1
  fi
  sleep $((attempt * 5))
done

rm -rf "${INSTALL_ROOT}"
unzip -q "${tmpdir}/maestro.zip" -d "${tmpdir}"
if [[ -x "${tmpdir}/maestro/bin/maestro" ]]; then
  mv "${tmpdir}/maestro" "${INSTALL_ROOT}"
elif [[ -x "${tmpdir}/bin/maestro" ]]; then
  mkdir -p "${INSTALL_ROOT}"
  mv "${tmpdir}/bin" "${INSTALL_ROOT}/bin"
else
  echo "Unexpected Maestro zip layout:" >&2
  find "${tmpdir}" -maxdepth 3 -type f | head -50 >&2
  exit 1
fi

echo "${INSTALL_ROOT}/bin" >> "${GITHUB_PATH:-/dev/null}"
"${INSTALL_ROOT}/bin/maestro" --version
