#!/usr/bin/env bash
# GitHub-hosted Ubuntu runners expose /dev/kvm, but the runner user is not in
# the kvm group by default. Without this, android-emulator-runner launches
# with -accel off. Emulator 37+ then exits immediately:
#   Software CPU emulation (-accel off) is not supported.
set -euo pipefail

if [[ ! -e /dev/kvm ]]; then
  echo "KVM device /dev/kvm is missing on this runner" >&2
  ls -l /dev/kvm || true
  exit 1
fi

echo 'KERNEL=="kvm", GROUP="kvm", MODE="0666", OPTIONS+="static_node=kvm"' \
  | sudo tee /etc/udev/rules.d/99-kvm4all.rules >/dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger --name-match=kvm
# udev can lag behind the trigger on a fresh runner.
for _ in 1 2 3 4 5; do
  if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    break
  fi
  sleep 1
done

ls -l /dev/kvm
if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
  echo "KVM device is not readable/writable after udev setup" >&2
  exit 1
fi

echo "KVM is available"
