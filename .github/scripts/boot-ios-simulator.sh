#!/usr/bin/env bash
# Pick an available iPhone simulator and wait until it has finished booting.
set -euo pipefail

DEVICE_ID="$(
  python3 - <<'PY'
import json, subprocess, sys
raw = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"])
data = json.loads(raw)
for runtime, devices in data.get("devices", {}).items():
    if "iOS" not in runtime:
        continue
    for device in devices:
        name = device.get("name") or ""
        if device.get("isAvailable") and name.startswith("iPhone"):
            print(device["udid"])
            sys.exit(0)
sys.exit("No available iPhone simulator found")
PY
)"

echo "Booting simulator: ${DEVICE_ID}"
xcrun simctl boot "${DEVICE_ID}" >/dev/null 2>&1 || true
xcrun simctl bootstatus "${DEVICE_ID}" -b
echo "MAESTRO_IOS_DEVICE=${DEVICE_ID}" >> "${GITHUB_ENV}"
