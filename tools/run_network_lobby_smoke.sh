#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
go_bin=${GO_BIN:-go}
server_binary="/tmp/anima-wilds-lobby-smoke-$$"
server_log=${NETWORK_SERVER_LOG:-"$repo_root/.agent/logs/network-lobby-server-smoke.log"}
godot_test=${NETWORK_GODOT_SCRIPT:-res://tests/network_lobby_smoke.gd}
godot_log=${NETWORK_GODOT_LOG:-"$repo_root/.agent/logs/network-lobby-smoke.log"}
mkdir -p "$repo_root/.agent/logs"
(cd "$repo_root/server" && "$go_bin" build -o "$server_binary" ./cmd/lobby)
"$server_binary" -addr 127.0.0.1:0 >"$server_log" 2>&1 &
server_pid=$!
trap 'kill "$server_pid" 2>/dev/null || true' EXIT

for attempt in $(seq 1 50); do
	if grep -q '^READY ws_url=' "$server_log"; then
		break
	fi
	if ! kill -0 "$server_pid" 2>/dev/null; then
		cat "$server_log"
		exit 1
	fi
	sleep 0.1
done
lobby_url=$(sed -n 's/^READY ws_url=//p' "$server_log" | head -n 1)
if [[ -z "$lobby_url" ]]; then
	cat "$server_log"
	exit 1
fi
ANIMA_WILDS_LOBBY_URL="$lobby_url" GODOT_BIN=${GODOT_BIN:-godot} \
	"$repo_root/tools/run-godot-check.sh" "$godot_log" \
	--headless --path "$repo_root" --script "$godot_test"
