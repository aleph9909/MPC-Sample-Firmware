#!/bin/sh
# MPCwarp quick gates (offline, cross image): self-test, preview text-fit on every page, keep preview PNGs for review.
set -eu
export PATH="/opt/cross/xtest-xbin:/opt/cross/xbin:${PATH}"
L=build/mpcwarp-logs; mkdir -p $L build/mpcwarp-preview
strings -a build/melodee | grep -c 'MPCwarp' | sed 's/^/MPCwarp strings in binary: /'
qemu-aarch64-static -L / build/melodee --self-test build/test.wav > $L/self-test.log 2>&1 && echo "self-test ok"
qemu-aarch64-static -L / build/melodee --melodee-preview build/mpcwarp-preview > $L/preview.log 2>&1; echo "preview rc=$?"
grep -E '^MELODEE_TEXT |^MELODEE_PREVIEW' $L/preview.log
ls build/mpcwarp-preview | grep -iE 'credit|about|boot|update' | head
