#!/bin/sh
# Run one melodee self-check mode on the base-revision binary (tree-base) under QEMU; usage: base-check.sh MODE...
set -eu
cd /work
exec /usr/bin/qemu-aarch64-static -L / build/melodee "$@"
