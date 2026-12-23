#!/usr/bin/env bash
# Final verification of the fixed binary: full upstream suite, then the build.sh post checks.
set -uo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
d="$here/archive-logs/pre-fix-$(date -u +%H%M%S)"; mkdir -p "$d"
[ ! -d "$here/tree/build/cross-test-logs" ] || mv "$here/tree/build/cross-test-logs" "$d/"
sha256sum "$here/tree/build/melodee"
bash "$here/run.sh" test > "$here/logs/final-test.log" 2>&1; echo "suite rc=$?"
grep -E '^==== ' "$here/tree/build/cross-test-logs/run-tests.log" | grep -v ' ok$'
grep -cE '^==== .* ok$' "$here/tree/build/cross-test-logs/run-tests.log"
bash "$here/run.sh" exec sh /opt/cross/cross-post.sh; echo "post rc=$?"
sha256sum "$here/tree/build/melodee"
