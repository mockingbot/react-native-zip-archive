#!/usr/bin/env bash
# Install the Release simulator app and run the CI Maestro suite.
# Retries once after a simulator reboot: the iOS XCTest driver can drop the
# device mid-flow ("Device became unreachable" / timed-out UI query).
# Usage: run-ios-maestro.sh <app-path> <bundle-id>
set -euo pipefail

APP_PATH="${1:?app path}"
BUNDLE_ID="${2:?bundle id}"
DEVICE="${MAESTRO_IOS_DEVICE:?MAESTRO_IOS_DEVICE is required}"

run_suite() {
  xcrun simctl install "${DEVICE}" "${APP_PATH}"
  maestro test --device="${DEVICE}" --env "APP_ID=${BUNDLE_ID}" .maestro/flows/ci-master.yaml
}

if run_suite; then
  exit 0
fi

echo "Maestro failed; rebooting simulator ${DEVICE} and retrying once"
xcrun simctl shutdown "${DEVICE}" >/dev/null 2>&1 || true
xcrun simctl boot "${DEVICE}" >/dev/null 2>&1 || true
xcrun simctl bootstatus "${DEVICE}" -b
run_suite
