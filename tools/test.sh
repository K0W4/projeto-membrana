#!/usr/bin/env bash
# Runs the GUT suite headless. GUT exits 0 even when a test script fails to
# parse (it just skips the file), so this also fails on script load errors.
# Usage: tools/test.sh [extra GUT args, e.g. -gtest=res://tests/test_health.gd]
set -u
out=$(godot --headless -s addons/gut/gut_cmdln.gd -gexit "$@" 2>&1)
code=$?
printf '%s\n' "$out"
if printf '%s\n' "$out" | grep -qE 'SCRIPT ERROR|Parse Error|Failed to load script'; then
  echo "tools/test.sh: a script failed to load or parse (see above)" >&2
  exit 1
fi
exit "$code"
