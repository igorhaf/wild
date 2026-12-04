#!/usr/bin/env bash
set -o pipefail

if (( $# < 2 )); then
	printf 'usage: %s LOGFILE GODOT_ARGS...\n' "$0" >&2
	exit 2
fi

log_path=$1
shift
mkdir -p "$(dirname "$log_path")"
godot_bin=${GODOT_BIN:-godot}
set +e
"$godot_bin" "$@" 2>&1 | tee "$log_path"
godot_status=${PIPESTATUS[0]}
set -e

if (( godot_status != 0 )); then
	printf 'Godot exited with status %d\n' "$godot_status" >&2
	exit "$godot_status"
fi
if grep -Eq 'SCRIPT ERROR:|Parse Error:|(^| )ERROR:' "$log_path"; then
	printf 'Godot reported an error; see %s\n' "$log_path" >&2
	exit 1
fi
if [[ "$log_path" == *arena-smoke* ]] && ! grep -q 'arena_smoke: PASS' "$log_path"; then
	printf 'Arena smoke test did not report PASS; see %s\n' "$log_path" >&2
	exit 1
fi
