#!/usr/bin/env bash
# Release simulator build for a playground app.
# Usage: build-ios-playground.sh <dir> <workspace> <scheme>
set -euo pipefail

DIR="${1:?playground directory}"
WORKSPACE="${2:?xcworkspace name}"
SCHEME="${3:?scheme name}"

cd "${DIR}/ios"
xcodebuild \
  -workspace "${WORKSPACE}" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  COMPILER_INDEX_STORE_ENABLE=NO
