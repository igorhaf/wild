GODOT ?= godot
PYTHON ?= python3
GO ?= go

.PHONY: run run-network-coop-lab import test package-local-servers export-linux-debug smoke-linux-debug network-protocol-smoke network-endpoint-policy-smoke community-server-directory-smoke network-lobby-smoke network-matchmaking-smoke network-spectator-smoke network-replay-smoke network-arena-smoke network-team-arena-smoke network-coop-lab-smoke network-resilience-smoke network-session-rate-limit-smoke local-lobby-server-smoke ai-adaptive-boundary-smoke arena-special-visual-smoke arena-airborne-visual-smoke capture-airborne-visuals arena-heavy-attack-visual-smoke capture-heavy-attack-visuals arena-guard-dodge-visual-smoke capture-guard-dodge-visuals capture-special-visuals arena-hit-reaction-visual-smoke capture-hit-reaction-visuals capture-main-menu-settings animation-contact-sheet capture-rpg-battle-ui benchmark-rpg-balance benchmark-mirror benchmark-mirror-v3 trace-ai-mirror-divergence benchmark-styles benchmark-combat-smoke benchmark-combat-100k analyze-combat-100k-v4 benchmark-arena-pve-balance analyze-competitive-sources trace-team-target regenerate-art regenerate-audio regenerate-evolution-art regenerate-background regenerate-content verify-assets verify-audio-runtime

run:
	$(GODOT) --path .

export-linux-debug: import
	mkdir -p build
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/export-linux-debug.log --headless --path . --export-debug "Linux/X11" build/anima-wilds-linux-debug.x86_64

smoke-linux-debug: export-linux-debug
	GODOT_BIN="$(CURDIR)/build/anima-wilds-linux-debug.x86_64" tools/run-godot-check.sh .agent/logs/local-linux-debug-headless-smoke.log --headless --quit-after 120
	xvfb-run -a env GODOT_BIN="$(CURDIR)/build/anima-wilds-linux-debug.x86_64" tools/run-godot-check.sh .agent/logs/local-linux-debug-graphical-smoke.log --audio-driver Dummy --quit-after 120

run-network-coop-lab:
	$(GODOT) --path . res://scenes/network_coop_lab.tscn

capture-rpg-battle-ui:
	xvfb-run -a $(GODOT) --path . --script res://tools/capture_rpg_battle_ui.gd

import:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/editor-import.log --headless --editor --path . --quit

test: import package-local-servers
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-protocol-smoke.log --headless --path . --script res://tests/network_protocol_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-adaptive-boundary-smoke.log --headless --path . --script res://tests/ai_adaptive_boundary_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-endpoint-policy-smoke.log --headless --path . --script res://tests/network_endpoint_policy_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/community-server-directory-smoke.log --headless --path . --script res://tests/community_server_directory_smoke.gd
	cd server && $(GO) test ./...
	cd server && $(GO) test -count=10 -run TestCooperativeFaultScheduleAndReconnectRejectsReplayedSequence ./internal/lobby
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/local-lobby-server-smoke.log --headless --path . --script res://tests/local_lobby_server_smoke.gd
	GO_BIN="$(GO)" bash tools/run_network_lobby_smoke.sh
	GO_BIN="$(GO)" GODOT_BIN="$(GODOT)" bash tools/run_network_arena_smoke.sh
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-coop-lab-smoke.log --headless --path . --script res://tests/network_coop_lab_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-smoke.log --headless --path . --script res://tests/arena_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-attack-visual-smoke.log --headless --path . --script res://tests/arena_attack_visual_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-special-visual-smoke.log --headless --path . --script res://tests/arena_special_visual_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-hit-reaction-visual-smoke.log --headless --path . --script res://tests/arena_hit_reaction_visual_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/combat-determinism-smoke.log --headless --path . --script res://tests/combat_determinism_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/impact-state-smoke.log --headless --path . --script res://tests/impact_state_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/team-arena-smoke.log --headless --path . --script res://tests/team_arena_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/tournament-bracket-smoke.log --headless --path . --script res://tests/tournament_bracket_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/tournament-flow-smoke.log --headless --path . --script res://tests/tournament_flow_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-only-smoke.log --headless --path . --script res://tests/ai_only_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/progression-pvp-isolation-smoke.log --headless --path . --script res://tests/progression_pvp_isolation_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/control-settings-smoke.log --headless --path . --script res://tests/control_settings_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/audio-settings-smoke.log --headless --path . --script res://tests/audio_settings_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/audio-effects-smoke.log --headless --path . --script res://tests/audio_effects_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd

	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/rpg-battle-ui-smoke.log --headless --path . --script res://tests/rpg_battle_ui_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/rpg-battle-ledger-smoke.log --headless --path . --script res://tests/rpg_battle_ledger_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/rpg-battle-balance-smoke.log --headless --path . --script res://tests/rpg_battle_balance_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/rpg-battle-smoke.log --headless --path . --script res://tests/rpg_battle_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/class-mechanics-smoke.log --headless --path . --script res://tests/class_mechanics_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/competitive-capacity-smoke.log --headless --path . --script res://tests/competitive_capacity_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/unified-capacity-runtime-smoke.log --headless --path . --script res://tests/unified_capacity_runtime_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/competitive-borrowed-loadout-smoke.log --headless --path . --script res://tests/competitive_borrowed_loadout_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-ruleset-smoke.log --headless --path . --script res://tests/arena_ruleset_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/equipment-inventory-smoke.log --headless --path . --script res://tests/equipment_inventory_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/exploration-shop-smoke.log --headless --path . --script res://tests/exploration_shop_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/exploration-smoke.log --headless --path . --script res://tests/exploration_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ground-race-smoke.log --headless --path . --script res://tests/ground_race_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/treasure-hunt-smoke.log --headless --path . --script res://tests/treasure_hunt_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/precision-trial-smoke.log --headless --path . --script res://tests/precision_trial_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/aquatic-race-smoke.log --headless --path . --script res://tests/aquatic_race_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/aerial-circuit-smoke.log --headless --path . --script res://tests/aerial_circuit_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/obstacle-course-smoke.log --headless --path . --script res://tests/obstacle_course_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/flag-capture-smoke.log --headless --path . --script res://tests/flag_capture_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/survival-waves-smoke.log --headless --path . --script res://tests/survival_waves_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/creature-football-smoke.log --headless --path . --script res://tests/creature_football_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/knockout-arena-smoke.log --headless --path . --script res://tests/knockout_arena_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/cooperative-expedition-smoke.log --headless --path . --script res://tests/cooperative_expedition_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/elemental-memory-smoke.log --headless --path . --script res://tests/elemental_memory_smoke.gd
	$(PYTHON) tools/validate_assets.py
	$(PYTHON) tools/validate_audio_catalog.py
	$(PYTHON) tools/validate_content.py
	$(PYTHON) tests/ai_combat_benchmark_unit.py

community-server-directory-smoke:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/community-server-directory-smoke.log --headless --path . --script res://tests/community_server_directory_smoke.gd

network-protocol-smoke:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-protocol-smoke.log --headless --path . --script res://tests/network_protocol_smoke.gd

network-endpoint-policy-smoke:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-endpoint-policy-smoke.log --headless --path . --script res://tests/network_endpoint_policy_smoke.gd

ai-adaptive-boundary-smoke:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-adaptive-boundary-smoke.log --headless --path . --script res://tests/ai_adaptive_boundary_smoke.gd

arena-special-visual-smoke: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-special-visual-smoke.log --headless --path . --script res://tests/arena_special_visual_smoke.gd

arena-guard-dodge-visual-smoke: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-guard-dodge-visual-smoke.log --headless --path . --script res://tests/arena_guard_dodge_visual_smoke.gd

arena-heavy-attack-visual-smoke: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-heavy-attack-visual-smoke.log --headless --path . --script res://tests/arena_heavy_attack_visual_smoke.gd

arena-airborne-visual-smoke: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-airborne-visual-smoke.log --headless --path . --script res://tests/arena_airborne_visual_smoke.gd

capture-airborne-visuals: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/arena-airborne-visual-capture.log --path . --resolution 1280x720 --script res://tools/capture_airborne_visuals.gd

capture-heavy-attack-visuals: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/arena-heavy-attack-visual-capture.log --path . --resolution 1280x720 --script res://tools/capture_heavy_attack_visuals.gd

capture-guard-dodge-visuals: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/arena-guard-dodge-visual-capture.log --path . --resolution 1280x720 --script res://tools/capture_guard_dodge_visuals.gd

capture-special-visuals: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/arena-special-visual-capture.log --path . --script res://tools/capture_roster_species_special_visuals.gd

arena-hit-reaction-visual-smoke: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-hit-reaction-visual-smoke.log --headless --path . --script res://tests/arena_hit_reaction_visual_smoke.gd

capture-hit-reaction-visuals: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/arena-hit-reaction-visual-capture.log --path . --script res://tools/capture_roster_species_hit_reactions.gd

capture-main-menu-settings: import
	GODOT_BIN="$(GODOT)" xvfb-run -a tools/run-godot-check.sh .agent/logs/main-menu-settings-capture.log --path . --resolution 1280x720 --script res://tools/capture_main_menu_settings.gd

animation-contact-sheet:
	$(PYTHON) tools/build_animation_contact_sheet.py

network-lobby-smoke:
	cd server && $(GO) test ./...
	GO_BIN="$(GO)" bash tools/run_network_lobby_smoke.sh

network-matchmaking-smoke:
	cd server && $(GO) test ./internal/protocol -count=1
	cd server && $(GO) test ./internal/lobby -run 'TestMatchmaking' -count=10
	NETWORK_GODOT_SCRIPT=res://tests/network_matchmaking_smoke.gd GO_BIN="$(GO)" bash tools/run_network_lobby_smoke.sh

network-spectator-smoke:
	cd server && $(GO) test ./internal/protocol -count=1
	cd server && $(GO) test ./internal/lobby -run 'TestArenaSpectator' -count=10
	NETWORK_GODOT_SCRIPT=res://tests/network_spectator_smoke.gd GO_BIN="$(GO)" bash tools/run_network_lobby_smoke.sh

network-replay-smoke:
	cd server && $(GO) test ./internal/simulation/arena ./internal/protocol -count=1
	cd server && $(GO) test ./internal/lobby -run 'TestArenaReplayDownloadsVerifiedFramesAndCommandsInBoundedPages' -count=1
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-replay-protocol-smoke.log --headless --path . --script res://tests/network_protocol_smoke.gd
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-replay-playback-smoke.log --headless --path . --script res://tests/network_replay_playback_smoke.gd
	NETWORK_GODOT_SCRIPT=res://tests/network_replay_download_smoke.gd GO_BIN="$(GO)" GODOT_BIN="$(GODOT)" bash tools/run_network_lobby_smoke.sh

network-arena-smoke: package-local-servers
	cd server && $(GO) test ./internal/simulation/arena ./internal/lobby
	GO_BIN="$(GO)" GODOT_BIN="$(GODOT)" bash tools/run_network_arena_smoke.sh

network-team-arena-smoke: package-local-servers
	cd server && $(GO) test ./internal/simulation/arena ./internal/protocol ./internal/lobby -run 'TestTeam|TestVersionFour|TestAuthoritativeTeamArenaFourClientStartAndSnapshot|TestTeamArenaReconnectRestoresAssignedSlotAndContinues|TestTeamArenaTerminalReplayIsVerifiedByLobby'
	NETWORK_GODOT_SCRIPT=res://tests/network_team_arena_smoke.gd NETWORK_SERVER_LOG="$(CURDIR)/.agent/logs/network-team-arena-server-smoke.log" NETWORK_GODOT_LOG="$(CURDIR)/.agent/logs/network-team-arena-godot-smoke.log" GO_BIN="$(GO)" GODOT_BIN="$(GODOT)" bash tools/run_network_lobby_smoke.sh
	NETWORK_GODOT_SCRIPT=res://tests/network_team_arena_scene_smoke.gd NETWORK_SERVER_LOG="$(CURDIR)/.agent/logs/network-team-arena-scene-server-smoke.log" NETWORK_GODOT_LOG="$(CURDIR)/.agent/logs/network-team-arena-scene-smoke.log" GO_BIN="$(GO)" GODOT_BIN="$(GODOT)" bash tools/run_network_lobby_smoke.sh

network-resilience-smoke:
	cd server && $(GO) test -count=10 -run 'Test(CooperativeFaultScheduleAndReconnectRejectsReplayedSequence|AuthoritativeCoopReconnectRestoresPausedMatchAndRotatesToken)$$' ./internal/lobby

network-session-rate-limit-smoke:
	cd server && $(GO) test -count=10 -run 'Test(SessionMessageTokenBucketBurstRefillAndIsolation|OverLimitSessionGetsErrorThenCloses)$$' ./internal/lobby

network-coop-lab-smoke:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/network-coop-lab-smoke.log --headless --path . --script res://tests/network_coop_lab_smoke.gd

SERVER_GO_SOURCES := $(shell find server -name '*.go' -type f)

package-local-servers: server/packaged/linux-amd64/anima-wilds-lobby.bin server/packaged/windows-amd64/anima-wilds-lobby.exe

server/packaged/linux-amd64/anima-wilds-lobby.bin: $(SERVER_GO_SOURCES) server/go.mod server/go.sum
	mkdir -p server/packaged/linux-amd64
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 $(GO) -C server build -trimpath -ldflags "-s -w" -o packaged/linux-amd64/anima-wilds-lobby.bin ./cmd/lobby

server/packaged/windows-amd64/anima-wilds-lobby.exe: $(SERVER_GO_SOURCES) server/go.mod server/go.sum
	mkdir -p server/packaged/windows-amd64
	CGO_ENABLED=0 GOOS=windows GOARCH=amd64 $(GO) -C server build -trimpath -ldflags "-s -w" -o packaged/windows-amd64/anima-wilds-lobby.exe ./cmd/lobby

local-lobby-server-smoke: package-local-servers import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/local-lobby-server-smoke.log --headless --path . --script res://tests/local_lobby_server_smoke.gd

benchmark-mirror: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-mirror-matrix.log --headless --path . --script res://tools/run_ai_mirror_matrix.gd

benchmark-mirror-v3: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-mirror-matrix-v3.log --headless --path . --script res://tools/run_ai_mirror_matrix.gd -- --output=res://.agent/evidence/ai-mirror-matrix-v3.json

trace-ai-mirror-divergence: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-mirror-divergence-trace.log --headless --path . --script res://tools/trace_ai_mirror_divergence.gd

benchmark-rpg-balance: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/rpg-battle-balance.log --headless --path . --script res://tools/benchmark_rpg_battle.gd

benchmark-styles: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-style-matrix.log --headless --path . --script res://tools/run_ai_style_matrix.gd

benchmark-combat-smoke: import
	$(PYTHON) tools/run_ai_combat_benchmark.py --target-matches 864 --batch-limit 1 --manifest .agent/evidence/ai-combat-benchmark-smoke.json --reset
	$(PYTHON) tools/run_ai_combat_benchmark.py --target-matches 864 --batch-limit 1 --manifest .agent/evidence/ai-combat-benchmark-smoke.json

benchmark-combat-100k: import
	$(PYTHON) tools/run_ai_combat_benchmark.py --target-matches 100000

analyze-combat-100k-v4:
	$(PYTHON) tools/analyze_ai_combat_benchmark_v4.py

benchmark-arena-pve-balance: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-pve-balance-matrix.log --headless --path . --script res://tools/run_arena_pve_balance_matrix.gd
	$(PYTHON) tools/analyze_arena_pve_balance.py

analyze-competitive-sources: benchmark-styles
	$(PYTHON) tools/analyze_competitive_sources.py

trace-team-target: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/ai-team-target-trace.log --headless --path . --script res://tools/trace_ai_team_target.gd

regenerate-art:
	$(PYTHON) tools/split_creature_sheet.py

regenerate-audio:
	$(PYTHON) tools/generate_audio.py

regenerate-evolution-art:
	$(PYTHON) tools/process_evolution_art.py

regenerate-background:
	$(PYTHON) tools/process_mosslight_background.py

regenerate-content:
	$(PYTHON) tools/generate_fusions.py

verify-assets:
	$(PYTHON) tools/validate_assets.py
	$(PYTHON) tools/validate_audio_catalog.py
	$(PYTHON) tools/validate_content.py

verify-audio-runtime:
	xvfb-run -a $(GODOT) --path . --script res://tests/audio_ambience_runtime_smoke.gd
