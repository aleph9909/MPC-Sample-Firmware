#!/bin/sh
set -eu

export PATH="/opt/cross/xbin:${PATH}"
export PKG_CONFIG_LIBDIR="/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig"
unset PKG_CONFIG_PATH PKG_CONFIG_SYSROOT_DIR

LOG_DIR="${CROSS_LOG_DIR:-build/cross-test-logs}"
mkdir -p "$LOG_DIR"

if [ -f build/melodee.aarch64 ]; then
  printf 'ERROR: stale build/melodee.aarch64 exists; aborting\n' >&2
  exit 1
fi
if [ ! -f build/melodee ]; then
  printf 'ERROR: build/melodee not found\n' >&2
  exit 1
fi
if ! readelf -h build/melodee 2>/dev/null | grep -Eq 'Machine:[[:space:]]+AArch64'; then
  printf 'ERROR: build/melodee is not an AArch64 ELF binary\n' >&2
  exit 1
fi

orig_sha=$(sha256sum build/melodee | awk '{print $1}')
printf '%s  build/melodee\n' "$orig_sha" > "$LOG_DIR/melodee.sha256"

restored=0
restore_melodee() {
  rc=$?
  if [ "$restored" -eq 0 ] && [ -f build/melodee.aarch64 ]; then
    restored=1
    mv -f build/melodee.aarch64 build/melodee
    after_sha=$(sha256sum build/melodee | awk '{print $1}')
    if [ "$after_sha" != "$orig_sha" ]; then
      printf 'ERROR: build/melodee sha256 mismatch! before=%s after=%s\n' "$orig_sha" "$after_sha" >&2
      rc=1
    else
      printf 'Verified build/melodee sha256 restored: %s\n' "$after_sha"
    fi
  fi
  exit "$rc"
}
trap 'exit 130' INT
trap 'exit 143' TERM
trap restore_melodee EXIT

mv build/melodee build/melodee.aarch64
cat > build/melodee <<'EOF'
#!/bin/sh
self="$0"
case "$self" in
  */*) ;;
  *) self=$(command -v -- "$self" 2>/dev/null || printf '%s' "$self") ;;
esac
real=$(readlink -f -- "$self" 2>/dev/null || printf '%s' "$self")
exec /usr/bin/qemu-aarch64-static -L / "${real}.aarch64" "$@"
EOF
chmod 0755 build/melodee

run_step() {
  name="$1"
  shift
  log="$LOG_DIR/${name}.log"
  printf '=== [%s] %s ===\n' "$name" "$*"
  set +e
  "$@" >"$log" 2>&1
  rc=$?
  set -e
  cat "$log"
  if [ "$rc" -ne 0 ]; then
    printf 'FAIL [%s] exit=%d (log: %s)\n' "$name" "$rc" "$log" >&2
    return "$rc"
  fi
  printf 'PASS [%s]\n' "$name"
}

run_step self-test build/melodee --self-test build/test.wav
run_step run-tests env PATH="/opt/cross/xtest-xbin:/opt/cross/xbin:${PATH}" CXX=/opt/cross/xtest-cxx CC=/opt/cross/xtest-cc PYTHONPATH=/opt/melodee-shim MELODEE_SPOOF_MACHINE=aarch64 MELODEE_SPOOF_LOG=/work/build/cross-test-logs/shim.log MELODEE_TIMEOUT_SCALE=6 MELODEE_TEST_JOBS=4 python3 tools/run_tests.py
run_step melodee-monkey build/melodee --melodee-monkey
run_step melodee-move-jobs build/melodee --melodee-move-jobs
run_step melodee-record-notes build/melodee --melodee-record-notes
run_step melodee-preview sh -c 'mkdir -p build/melodee-preview && build/melodee --melodee-preview build/melodee-preview'
run_step melodee-move-preview build/melodee --melodee-move-preview build/melodee-move-preview
