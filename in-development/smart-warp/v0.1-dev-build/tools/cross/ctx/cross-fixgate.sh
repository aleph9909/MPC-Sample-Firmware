#!/bin/sh
# Quick gates for the fix (offline in the cross image): RED/GREEN smart_warp test, then preview on the rebuilt binary.
set -eu
export PATH="/opt/cross/xtest-xbin:/opt/cross/xbin:${PATH}"
L=build/fix-logs; mkdir -p $L
# RED: new test against the pre-fix header (from git HEAD) must fail to compile or fail at run time.
mkdir -p /tmp/old/melodee/shell
git -c safe.directory="*" show HEAD:src/melodee/shell/smart_warp.h > /tmp/old/melodee/shell/smart_warp.h
if /opt/cross/xtest-cxx -std=c++17 -O1 -Wall -Wextra -Werror -I/tmp/old -Isrc -Icore/src tests/smart_warp.cpp -o /tmp/old/t >/dev/null 2>&1 && /tmp/old/t >/dev/null 2>&1; then
  echo "RED FAILED: new test passes on old code"; exit 1; else echo "RED ok: new test fails on pre-fix header"; fi
# GREEN: upstream module test_smart_warp with the fixed header.
python3 -m unittest discover -s tests -p test_smart_warp.py -v > $L/smart_warp.log 2>&1 && echo "GREEN test_smart_warp ok"
qemu-aarch64-static -L / build/melodee --self-test build/test.wav > $L/self-test.log 2>&1 && echo "self-test ok"
mkdir -p /tmp/prev && qemu-aarch64-static -L / build/melodee --melodee-preview /tmp/prev > $L/preview.log 2>&1; echo "preview rc=$?"
grep -E '^MELODEE_TEXT |^MELODEE_PREVIEW' $L/preview.log
