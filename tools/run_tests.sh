#!/usr/bin/env bash
# Runs the test suite headless. Set GODOT to the editor binary if it is not on PATH.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

"$GODOT" --headless --import 2>&1 | tee "$log"
import_status=${PIPESTATUS[0]}
timeout 300 "$GODOT" --headless res://tests/test_runner.tscn 2>&1 | tee -a "$log"
test_status=${PIPESTATUS[0]}

# Godot can exit 0 after a script error, so the log is checked too.
if grep -qE "SCRIPT ERROR|Parse Error|^ERROR:" "$log"; then
	echo "Godot reported errors." >&2
	exit 1
fi
[ "$import_status" -eq 0 ] && [ "$test_status" -eq 0 ]
