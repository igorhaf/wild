GODOT ?= godot
PYTHON ?= python3

.PHONY: run import test regenerate-art regenerate-audio verify-assets

run:
	$(GODOT) --path .

import:
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/editor-import.log --headless --editor --path . --quit

test: import
	GODOT_BIN="$(GODOT)" tools/run-godot-check.sh .agent/logs/arena-smoke.log --headless --path . --script res://tests/arena_smoke.gd
	$(PYTHON) tools/validate_assets.py

regenerate-art:
	$(PYTHON) tools/split_creature_sheet.py

regenerate-audio:
	$(PYTHON) tools/generate_audio.py

verify-assets:
	$(PYTHON) tools/validate_assets.py
