GODOT ?= godot
PYTHON ?= python3

.PHONY: run import test regenerate-art regenerate-audio verify-assets

run:
	$(GODOT) --path .

import:
	$(GODOT) --headless --editor --path . --quit

test: import
	$(GODOT) --headless --path . --script res://tests/arena_smoke.gd
	$(PYTHON) tools/validate_assets.py

regenerate-art:
	$(PYTHON) tools/split_creature_sheet.py

regenerate-audio:
	$(PYTHON) tools/generate_audio.py

verify-assets:
	$(PYTHON) tools/validate_assets.py
