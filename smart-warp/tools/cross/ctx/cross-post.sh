#!/bin/sh
# Upstream build.sh checks that follow run_tests.py, on the exact tested binary (launcher swap, restore + verify).
set -eu
L=build/cross-test-logs
orig=$(sha256sum build/melodee | cut -d' ' -f1)
restore() { rc=$?; [ ! -f build/melodee.aarch64 ] || mv -f build/melodee.aarch64 build/melodee
  [ "$(sha256sum build/melodee | cut -d' ' -f1)" = "$orig" ] || { echo "sha mismatch" >&2; rc=1; }; echo "restored $orig"; exit $rc; }
trap restore EXIT
mv build/melodee build/melodee.aarch64
printf '%s\n' '#!/bin/sh' 'exec /usr/bin/qemu-aarch64-static -L / "$(readlink -f "$0").aarch64" "$@"' > build/melodee
chmod 0755 build/melodee
st=0
step() { n=$1; shift; if timeout 7200 "$@" > "$L/$n.log" 2>&1; then echo "PASS [$n]"; else echo "FAIL [$n] rc=$?"; tail -5 "$L/$n.log"; st=1; fi; }
step melodee-monkey build/melodee --melodee-monkey
step melodee-move-jobs build/melodee --melodee-move-jobs
step melodee-record-notes build/melodee --melodee-record-notes
mkdir -p build/melodee-preview
step melodee-preview build/melodee --melodee-preview build/melodee-preview
step melodee-move-preview build/melodee --melodee-move-preview build/melodee-move-preview
exit $st
