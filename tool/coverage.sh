#!/usr/bin/env bash
# Line coverage without generated files. Fails below the floor (default 60).
# Usage: flutter test --coverage && bash tool/coverage.sh
set -euo pipefail
FILE=coverage/lcov.info
FLOOR=${1:-60}
[ -f "$FILE" ] || { echo "Missing $FILE. Run: flutter test --coverage"; exit 1; }
awk -F: -v floor="$FLOOR" '
  { sub(/\r$/, "") }
  /^SF:/ { skip = ($0 ~ /\.(g|freezed)\.dart$/) }
  !skip && /^LF:/ { found += $2 }
  !skip && /^LH:/ { hit += $2 }
  END {
    if (found == 0) { print "No coverage data"; exit 1 }
    pct = 100 * hit / found
    printf "Line coverage: %.1f%% (%d of %d)\n", pct, hit, found
    exit (pct < floor)
  }
' "$FILE"
