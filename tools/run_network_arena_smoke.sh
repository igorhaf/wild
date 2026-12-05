#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
go_bin=${GO_BIN:-go}
godot_bin=${GODOT_BIN:-godot}
temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/anima-wilds-network-v3.XXXXXX")
server_pid=""
cleanup() {
	if [[ -n "$server_pid" ]]; then
		kill "$server_pid" 2>/dev/null || true
		wait "$server_pid" 2>/dev/null || true
	fi
	rm -rf "$temp_dir"
}
trap cleanup EXIT

evidence_dir="$repo_root/.agent/evidence"
mkdir -p "$evidence_dir"

(cd "$repo_root/server" && "$go_bin" build -o "$temp_dir/lobby" ./cmd/lobby)
"$temp_dir/lobby" -addr 127.0.0.1:0 >"$temp_dir/server.log" 2>&1 &
server_pid=$!

for attempt in $(seq 1 50); do
	if grep -q '^READY ws_url=' "$temp_dir/server.log"; then
		break
	fi
	if ! kill -0 "$server_pid" 2>/dev/null; then
		cat "$temp_dir/server.log"
		exit 1
	fi
	sleep 0.1
done
lobby_url=$(sed -n 's/^READY ws_url=//p' "$temp_dir/server.log" | head -n 1)
if [[ -z "$lobby_url" ]]; then
	cat "$temp_dir/server.log"
	exit 1
fi
ANIMA_WILDS_ARENA_URL="$lobby_url" GODOT_BIN="$godot_bin" \
	"$repo_root/tools/run-godot-check.sh" "$evidence_dir/network-arena-client-smoke-v1.txt" \
	--headless --path "$repo_root" --script res://tests/network_arena_client_smoke.gd
grep -q 'network_arena_client_smoke: PASS' "$evidence_dir/network-arena-client-smoke-v1.txt"
ANIMA_WILDS_ARENA_URL="$lobby_url" GODOT_BIN="$godot_bin" \
	"$repo_root/tools/run-godot-check.sh" "$evidence_dir/network-arena-scene-smoke-v1.txt" \
	--headless --path "$repo_root" --script res://tests/network_arena_scene_smoke.gd
grep -q 'network_arena_scene_smoke: PASS' "$evidence_dir/network-arena-scene-smoke-v1.txt"
ANIMA_WILDS_ARENA_URL="" GODOT_BIN="$godot_bin" \
	"$repo_root/tools/run-godot-check.sh" "$evidence_dir/network-arena-packaged-client-smoke.txt" \
	--headless --path "$repo_root" --script res://tests/network_arena_scene_smoke.gd
grep -q 'network_arena_scene_smoke: PASS (bundled packaged server' "$evidence_dir/network-arena-packaged-client-smoke.txt"
