#!/bin/sh
# Run a subset of upstream test modules with the same cross/QEMU environment as cross-test.sh (launcher for build/melodee,
# restored and verified afterwards). Usage inside the cross image: cross-subset.sh LOGDIR module.py...
set -eu
export PATH="/opt/cross/xbin:${PATH}"
export PKG_CONFIG_LIBDIR="/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig"
LOG_DIR="$1"; shift
mkdir -p "$LOG_DIR"
[ ! -e build/melodee.aarch64 ] || { echo "stale build/melodee.aarch64" >&2; exit 1; }
orig=$(sha256sum build/melodee | cut -d' ' -f1)
restore() { rc=$?; if [ -f build/melodee.aarch64 ]; then mv -f build/melodee.aarch64 build/melodee; fi
  [ "$(sha256sum build/melodee | cut -d' ' -f1)" = "$orig" ] || { echo "melodee sha mismatch" >&2; rc=1; }; exit $rc; }
trap restore EXIT
mv build/melodee build/melodee.aarch64
printf '%s\n' '#!/bin/sh' 'exec /usr/bin/qemu-aarch64-static -L / "$(readlink -f "$0").aarch64" "$@"' > build/melodee
chmod 0755 build/melodee
status=0
for m in "$@"; do
  folder=${m%/*}; name=${m##*/}
  if env CXX=/opt/cross/xtest-cxx CC=/opt/cross/xtest-cc PYTHONPATH=/opt/melodee-shim MELODEE_SPOOF_MACHINE=aarch64 \
       python3 -m unittest discover -s "$folder" -p "$name" -v > "$LOG_DIR/${name%.py}.log" 2>&1; then
    echo "ok     $m"
  else
    echo "FAILED $m"; status=1
  fi
done
exit $status
