#!/usr/bin/env python3
"""Generate deterministic, original audio for the first arena slice."""

import math
import hashlib
import json
import random
import struct
import wave
import argparse
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]

# Static minigame/boss cues are authored individually and are not synthesized
# from the SFX_CUES table. Keep their gameplay metadata beside the manifest
# generation so the catalog can prove every playable context has audio.
STATIC_SCENE_CUES = {
    "ground_race_start.wav": ("ground_race", "start"),
    "aquatic_race_start.wav": ("aquatic_race", "start"),
    "aquatic_pearl.wav": ("aquatic_race", "pickup"),
    "aerial_circuit_start.wav": ("aerial_circuit", "start"),
    "aerial_ring.wav": ("aerial_circuit", "checkpoint"),
    "obstacle_course_start.wav": ("obstacle_course", "start"),
    "obstacle_clear.wav": ("obstacle_course", "pickup"),
    "flag_capture_start.wav": ("flag_capture", "start"),
    "flag_score.wav": ("flag_capture", "score"),
    "survival_start.wav": ("survival_waves", "start"),
    "survival_wave_clear.wav": ("survival_waves", "wave_clear"),
    "football_start.wav": ("creature_football", "start"),
    "football_kick.wav": ("creature_football", "kick"),
    "football_goal.wav": ("creature_football", "goal"),
    "knockout_start.wav": ("knockout_arena", "start"),
    "knockout_hit.wav": ("knockout_arena", "hit"),
    "ring_out.wav": ("knockout_arena", "ring_out"),
    "expedition_start.wav": ("cooperative_expedition", "start"),
    "expedition_pulse.wav": ("cooperative_expedition", "objective_pulse"),
    "expedition_clear.wav": ("cooperative_expedition", "clear"),
    "treasure_found.wav": ("treasure_hunt", "discovery"),
    "precision_hit.wav": (["precision_trial", "elemental_memory"], "success"),
    "rootback_warning.wav": ("rootback", "warning"),
    "rootback_impact.wav": ("rootback", "impact"),
}

RATE = 22050

MUSIC_TRACKS = (
    {"file":"music_menu_theme.wav", "title":"Wildseed Welcome", "category":"menu", "bpm":92, "root":60, "mode":"major", "progression":[0, 4, 5, 3], "motif":[0, 2, 4, 5, 4, 2, 1, 2], "voice":"glass", "pulse":0.34},
    {"file":"music_reedwater_delta.wav", "title":"Reedwater Delta", "category":"biome_aquatic", "bpm":82, "root":57, "mode":"mixolydian", "progression":[0, 4, 3, 0], "motif":[0, 2, 4, 6, 4, 2, 1, 4], "voice":"reed", "pulse":0.18},
    {"file":"music_skycanopy_windways.wav", "title":"Skycanopy Windways", "category":"biome_aerial", "bpm":104, "root":62, "mode":"lydian", "progression":[0, 4, 1, 4], "motif":[0, 2, 3, 6, 4, 3, 2, 0], "voice":"glass", "pulse":0.25},
    {"file":"music_stoneburrow_cavern.wav", "title":"Stoneburrow Echoes", "category":"biome_cavern", "bpm":78, "root":50, "mode":"dorian", "progression":[0, 5, 2, 4], "motif":[0, 3, 4, 2, 6, 4, 3, 1], "voice":"wood", "pulse":0.10},
    {"file":"music_sunmeadow_canopy.wav", "title":"Sunmeadow Canopy", "category":"biome_meadow", "bpm":96, "root":65, "mode":"major", "progression":[0, 3, 4, 0], "motif":[0, 2, 4, 6, 5, 4, 2, 1], "voice":"plucked", "pulse":0.22},
    {"file":"music_rainroot_marsh.wav", "title":"Rainroot Marsh", "category":"biome_marsh", "bpm":86, "root":55, "mode":"dorian", "progression":[0, 3, 5, 4], "motif":[0, 2, 3, 5, 4, 2, 0, 3], "voice":"reed", "pulse":0.14},
    {"file":"music_arena_verdant_ring.wav", "title":"Verdant Ring", "category":"arena", "bpm":112, "root":57, "mode":"mixolydian", "progression":[0, 3, 4, 5], "motif":[0, 2, 4, 2, 5, 4, 2, 4], "voice":"wood", "pulse":0.46},
    {"file":"music_arena_crystal_trial.wav", "title":"Crystal Trial", "category":"arena", "bpm":118, "root":62, "mode":"minor", "progression":[0, 5, 3, 6], "motif":[0, 3, 5, 6, 5, 3, 2, 0], "voice":"glass", "pulse":0.55},
    {"file":"music_rootback_ancient_guardian.wav", "title":"Rootback, Ancient Guardian", "category":"boss", "bpm":88, "root":45, "mode":"minor", "progression":[0, 5, 3, 6], "motif":[0, 0, 3, 4, 6, 5, 3, 0], "voice":"low", "pulse":0.66},
    {"file":"music_rootback_awakening.wav", "title":"Rootback Awakening", "category":"boss_phase", "bpm":98, "root":48, "mode":"phrygian", "progression":[0, 1, 5, 6], "motif":[0, 1, 5, 4, 3, 1, 6, 5], "voice":"low", "pulse":0.72},
    {"file":"music_seedmoon_festival.wav", "title":"Seedmoon Festival", "category":"event", "bpm":108, "root":60, "mode":"lydian", "progression":[0, 4, 1, 5], "motif":[0, 2, 4, 6, 5, 3, 2, 4], "voice":"glass", "pulse":0.42},
    {"file":"music_wildgames_carnival.wav", "title":"Wildgames Carnival", "category":"minigame", "bpm":116, "root":62, "mode":"major", "progression":[0, 4, 5, 3], "motif":[0, 4, 2, 5, 4, 6, 5, 2], "voice":"plucked", "pulse":0.52},
    {"file":"music_hollow_community.wav", "title":"Hollow Hearth Gathering", "category":"community", "bpm":80, "root":55, "mode":"major", "progression":[0, 4, 1, 5], "motif":[0, 2, 4, 5, 3, 2, 1, 0], "voice":"wood", "pulse":0.12},
    {"file":"music_cooperative_expedition.wav", "title":"Together Through Mosslight", "category":"cooperative_exploration", "bpm":90, "root":57, "mode":"dorian", "progression":[0, 4, 3, 5], "motif":[0, 2, 4, 5, 4, 6, 5, 2], "voice":"reed", "pulse":0.24},
    {"file":"music_tournament_clash.wav", "title":"Clash of Clans", "category":"tournament", "bpm":108, "root":50, "mode":"harmonic_minor", "progression":[0, 3, 4, 6], "motif":[0, 3, 4, 6, 5, 4, 3, 1], "voice":"low", "pulse":0.62},
)

SCALES = {
    "major":(0, 2, 4, 5, 7, 9, 11),
    "minor":(0, 2, 3, 5, 7, 8, 10),
    "dorian":(0, 2, 3, 5, 7, 9, 10),
    "mixolydian":(0, 2, 4, 5, 7, 9, 10),
    "lydian":(0, 2, 4, 6, 7, 9, 11),
    "phrygian":(0, 1, 3, 5, 7, 8, 10),
    "harmonic_minor":(0, 2, 3, 5, 7, 8, 11),
}

SFX_CUES = (
    {"file":"ui_confirm.wav", "event":"ui_confirm", "title":"Seed Confirm", "kind":"chime", "duration":0.24, "notes":[784.0, 1046.5]},
    {"file":"ui_cancel.wav", "event":"ui_cancel", "title":"Leaf Dismiss", "kind":"chime", "duration":0.27, "notes":[587.33, 440.0]},
    {"file":"attack_swipe.wav", "event":"attack", "title":"Quickleaf Swipe", "kind":"sweep_down", "duration":0.19, "frequency":940.0},
    {"file":"guard_deflect.wav", "event":"defense", "title":"Bark Guard Deflect", "kind":"metallic", "duration":0.28, "frequency":312.0},
    {"file":"counter_bloom.wav", "event":"defense", "variant":"counter", "title":"Heartwood Counter", "kind":"chime", "duration":0.36, "notes":[246.94, 369.99, 493.88]},
    {"file":"dodge_whoosh.wav", "event":"dodge", "title":"Windstep Dodge", "kind":"sweep_down", "duration":0.31, "frequency":720.0},
    {"file":"dodge_up.wav", "event":"dodge", "variant":"up", "title":"Canopy Vault", "kind":"sweep_up", "duration":0.29, "frequency":610.0},
    {"file":"dodge_down.wav", "event":"dodge", "variant":"down", "title":"Burrow Dip", "kind":"sweep_down", "duration":0.34, "frequency":310.0},
    {"file":"power_charge.wav", "event":"power", "title":"Wildspark Charge", "kind":"sweep_up", "duration":0.52, "frequency":230.0},
    {"file":"element_cast.wav", "event":"element", "title":"Elemental Bloom", "kind":"chime", "duration":0.38, "notes":[392.0, 587.33, 783.99]},
    {"file":"element_fire_cast.wav", "event":"element", "variant":"fire", "title":"Cinderwing Cast", "kind":"sweep_up", "duration":0.34, "frequency":286.0},
    {"file":"element_water_cast.wav", "event":"element", "variant":"water", "title":"Tidepool Cast", "kind":"chime", "duration":0.40, "notes":[392.0, 587.33, 783.99]},
    {"file":"element_earth_cast.wav", "event":"element", "variant":"earth", "title":"Rootstone Cast", "kind":"metallic", "duration":0.36, "frequency":174.0},
    {"file":"element_wind_cast.wav", "event":"element", "variant":"wind", "title":"Skydrift Cast", "kind":"sweep_down", "duration":0.31, "frequency":840.0},
    {"file":"element_ice_cast.wav", "event":"element", "variant":"ice", "title":"Frostglass Cast", "kind":"chime", "duration":0.42, "notes":[659.25, 987.77, 1318.51]},
    {"file":"element_electricity_cast.wav", "event":"element", "variant":"electricity", "title":"Stormseed Cast", "kind":"beating", "duration":0.32, "notes":[493.88, 523.25, 1046.5]},
    {"file":"element_light_cast.wav", "event":"element", "variant":"light", "title":"Dawnpetal Cast", "kind":"chime", "duration":0.38, "notes":[587.33, 880.0, 1174.66]},
    {"file":"element_shadow_cast.wav", "event":"element", "variant":"shadow", "title":"Duskleaf Cast", "kind":"beating", "duration":0.39, "notes":[196.0, 196.8, 392.0]},
    {"file":"element_nature_cast.wav", "event":"element", "variant":"nature", "title":"Greenheart Cast", "kind":"chime", "duration":0.44, "notes":[329.63, 392.0, 493.88]},
    {"file":"element_metal_cast.wav", "event":"element", "variant":"metal", "title":"Ironbloom Cast", "kind":"metallic", "duration":0.33, "frequency":247.0},
    {"file":"element_spirit_cast.wav", "event":"element", "variant":"spirit", "title":"Wispchorus Cast", "kind":"vocal", "duration":0.48, "frequency":392.0},
    {"file":"element_gravity_cast.wav", "event":"element", "variant":"gravity", "title":"Deeporbit Cast", "kind":"sweep_down", "duration":0.46, "frequency":118.0},
    {"file":"fusion_sync.wav", "event":"fusion", "title":"Twinseed Fusion", "kind":"beating", "duration":0.44, "notes":[349.23, 523.25, 698.46]},
    {"file":"fusion_class.wav", "event":"fusion", "variant":"class", "title":"Bramblebound Calling", "kind":"beating", "duration":0.52, "notes":[261.63, 392.0, 523.25, 659.25]},
    {"file":"fusion_element.wav", "event":"fusion", "variant":"element", "title":"Elemental Braiding", "kind":"chime", "duration":0.50, "notes":[349.23, 466.16, 698.46, 932.33]},
    {"file":"evolution_call.wav", "event":"evolution", "title":"Wildheart Evolution", "kind":"vocal", "duration":0.72, "frequency":147.0},
    {"file":"victory_chime.wav", "event":"victory", "title":"Grove Victory", "kind":"chime", "duration":0.72, "notes":[523.25, 659.25, 783.99]},
    {"file":"defeat_chime.wav", "event":"defeat", "title":"Gentle Setback", "kind":"chime", "duration":0.72, "notes":[440.0, 349.23, 293.66]},
    {"file":"vocal_ember_fox.wav", "event":"creature_vocalization", "title":"Ember Fox Yip", "kind":"vocal", "duration":0.34, "frequency":620.0},
    {"file":"vocal_moss_badger.wav", "event":"creature_vocalization", "title":"Moss Badger Chuff", "kind":"vocal", "duration":0.42, "frequency":155.0},
    {"file":"vocal_river_otter.wav", "event":"creature_vocalization", "title":"River Otter Chirrup", "kind":"vocal", "duration":0.39, "frequency":480.0},
    {"file":"vocal_amber_beetle.wav", "event":"creature_vocalization", "title":"Amber Beetle Trill", "kind":"vocal", "duration":0.36, "frequency":310.0},
)

AMBIENCE_TRACKS = (
    {"file":"ambience_mosslight.wav", "event":"grove", "title":"Mosslight Birdsong and Fern Air", "duration":12.0, "kind":"looping birdcall motif over softly modulated fern-canopy air"},
    {"file":"ambience_water.wav", "event":"water", "title":"Reedwater Lapping", "duration":12.0, "kind":"periodic water resonance with soft bubbles"},
    {"file":"ambience_wind.wav", "event":"wind", "title":"Skycanopy Wind", "duration":12.0, "kind":"slow modulated harmonic air bed"},
    {"file":"ambience_rain.wav", "event":"rain", "title":"Rainroot Canopy", "duration":12.0, "kind":"periodic synthesized droplets over tonal patter"},
    {"file":"ambience_cave.wav", "event":"cave", "title":"Stoneburrow Resonance", "duration":12.0, "kind":"low cave drone and periodic echo drops"},
    {"file":"ambience_festival.wav", "event":"festival", "title":"Seedmoon Lantern Air", "duration":12.0, "kind":"soft repeating seed bell atmosphere"},
)


def write_wav(path: Path, samples, loop: bool = False):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples))


def update_manifest():
    paths = (
        (ROOT / "assets/audio/arena_ambience.wav", "looping ambient music bed"),
        (ROOT / "assets/audio/creature_impact.wav", "combat impact sound"),
        (ROOT / "assets/audio/rootback_warning.wav", "Crowned Rootback attack telegraph call"),
        (ROOT / "assets/audio/rootback_impact.wav", "Crowned Rootback root sweep and ground impact"),
        (ROOT / "assets/audio/mosslight_theme.wav", "looping Mosslight Grove exploration music"),
        (ROOT / "assets/audio/ground_race_start.wav", "original melodic ground-race start signal"),
        (ROOT / "assets/audio/aquatic_race_start.wav", "original bubbling water-race start signal"),
        (ROOT / "assets/audio/aquatic_pearl.wav", "original bright pearl pickup chime for the aquatic race"),
        (ROOT / "assets/audio/aerial_circuit_start.wav", "original airy ascending start signal for the aerial circuit"),
        (ROOT / "assets/audio/aerial_ring.wav", "original high shimmer for flying through a sky ring"),
        (ROOT / "assets/audio/obstacle_course_start.wav", "original rhythmic start signal for the obstacle course"),
        (ROOT / "assets/audio/obstacle_clear.wav", "original short pickup sound for course berries"),
        (ROOT / "assets/audio/flag_capture_start.wav", "original playful start signal for the animal flag match"),
        (ROOT / "assets/audio/flag_score.wav", "original paired chime for a successful flag capture"),
        (ROOT / "assets/audio/survival_start.wav", "original low-to-high call for the start of the animal survival challenge"),
        (ROOT / "assets/audio/survival_wave_clear.wav", "original bright chord for clearing an animal survival wave"),
        (ROOT / "assets/audio/football_start.wav", "original whistle-like call for the animal football match"),
        (ROOT / "assets/audio/football_kick.wav", "original soft impact cue for kicking or passing the football"),
        (ROOT / "assets/audio/football_goal.wav", "original bright chord for an animal football goal"),
        (ROOT / "assets/audio/knockout_start.wav", "original energetic call for the animal ring-out arena"),
        (ROOT / "assets/audio/knockout_hit.wav", "original soft woody impact for a non-graphic animal strike"),
        (ROOT / "assets/audio/ring_out.wav", "original low descending cue for an animal leaving the ring"),
        (ROOT / "assets/audio/expedition_start.wav", "original woodland chord for a cooperative animal expedition launch"),
        (ROOT / "assets/audio/expedition_pulse.wav", "original gentle pulse while animals cooperate at a shrine"),
        (ROOT / "assets/audio/expedition_clear.wav", "original bright seed chime for clearing a cooperative expedition shrine"),
        (ROOT / "assets/audio/treasure_found.wav", "soft original chime for discovered seed caches"),
        (ROOT / "assets/audio/precision_hit.wav", "short original ping for a seed target hit"),
    )
    paths = paths + tuple(
        (ROOT / "assets/audio" / track["file"], f"original structured {track['category']} music")
        for track in MUSIC_TRACKS
    )
    paths = paths + tuple(
        (ROOT / "assets/audio" / cue["file"], f"original synthesized {cue['event']} sound")
        for cue in SFX_CUES
    )
    paths = paths + tuple(
        (ROOT / "assets/audio" / track["file"], f"original synthesized {track['event']} ambience loop")
        for track in AMBIENCE_TRACKS
    )
    assets = []
    for path, role in paths:
        entry = {
            "path": str(path.relative_to(ROOT)),
            "role": role,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "size_bytes": path.stat().st_size,
            "source": "deterministic local synthesis; no external sample",
        }
        if path.name == "mosslight_theme.wav":
            entry.update({"loop_seconds": 16.0, "title": "Mosslight Theme", "category": "exploration",
                          "bpm": 72, "key_midi": 62, "mode": "major", "bars": 4,
                          "instrumentation": ["glass bells", "soft chord pad", "sub-bass"],
                          "structure": "four changing chords with a recurring bell melody"})
        track = next((item for item in MUSIC_TRACKS if item["file"] == path.name), None)
        if track:
            entry.update({"title": track["title"], "category": track["category"],
                          "bpm": track["bpm"], "key_midi": track["root"], "mode": track["mode"],
                          "bars": 8, "loop_seconds": round(32 * 60.0 / track["bpm"], 6),
                          "instrumentation": [track["voice"], "synthesized bass", "soft drums", "pulse"],
                          "structure": "eight-bar chord progression, bass movement, syncopated motif and synthesized rhythm"})
        cue = next((item for item in SFX_CUES if item["file"] == path.name), None)
        if cue:
            entry.update({"title": cue["title"], "category": "sound_effects", "event": cue["event"],
                          "duration_seconds": cue["duration"], "synthesis_kind": cue["kind"]})
            if cue.get("variant"):
                entry["variant"] = cue["variant"]
        ambience_track = next((item for item in AMBIENCE_TRACKS if item["file"] == path.name), None)
        if ambience_track:
            entry.update({"title": ambience_track["title"], "category": "ambience", "event": ambience_track["event"],
                          "loop_seconds": ambience_track["duration"], "synthesis_kind": ambience_track["kind"]})
        static_cue = STATIC_SCENE_CUES.get(path.name)
        if static_cue:
            context, event = static_cue
            entry.update({"category": "boss" if path.name.startswith("rootback_") else "minigame",
                          "event": event, "context": context})
        assets.append(entry)
    manifest = {
        "generator": "tools/generate_audio.py",
        "generator_sha256": hashlib.sha256(Path(__file__).resolve().read_bytes()).hexdigest(),
        "version": "1.0",
        "date": "2026-12-04",
        "sample_rate_hz": RATE,
        "channels": 1,
        "format": "PCM signed 16-bit WAV",
        "assets": assets,
    }
    output = ROOT / "assets/audio/manifest.json"
    output.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")


def ambience():
    duration = 8.0
    chord_sets = ((110.0, 164.81, 220.0), (98.0, 146.83, 196.0), (130.81, 164.81, 196.0), (87.31, 130.81, 174.61))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        chord = chord_sets[int(t // 2) % len(chord_sets)]
        fade = min(1.0, t / 0.8, (duration - t) / 0.8)
        value = 0.0
        for j, frequency in enumerate(chord):
            phase = 2.0 * math.pi * frequency * t
            value += (0.12 / (j + 1)) * math.sin(phase + 0.025 * math.sin(2.0 * math.pi * 0.13 * t))
            value += 0.035 * math.sin(phase * 2.0) / (j + 1)
        value += 0.045 * math.sin(2 * math.pi * 440.0 * t) ** 5 * max(0.0, math.sin(2 * math.pi * 0.25 * t))
        samples.append(value * max(0.0, fade))
    return samples


def mosslight_theme():
    """Quiet, loopable original music for the first exploration grove."""
    duration = 16.0
    chords = (
        (146.83, 174.61, 220.0, 261.63),
        (116.54, 146.83, 174.61, 220.0),
        (130.81, 164.81, 196.0, 293.66),
        (130.81, 146.83, 196.0, 261.63),
    )
    melody = (
        (0.55, 440.00), (1.80, 587.33), (3.10, 523.25),
        (4.45, 349.23), (6.00, 440.00), (7.35, 523.25),
        (8.55, 392.00), (10.10, 523.25), (11.45, 659.25),
        (12.65, 523.25), (14.10, 440.00), (15.20, 392.00),
    )
    frame_count = int(RATE * duration)
    fade_frames = int(RATE * 0.08)
    samples = []
    for i in range(frame_count):
        t = i / RATE
        chord = chords[int(t // 4.0) % len(chords)]
        value = 0.0
        slow_breath = 0.88 + 0.12 * math.sin(2.0 * math.pi * 0.11 * t)
        for index, frequency in enumerate(chord):
            phase = 2.0 * math.pi * frequency * t
            detune = 2.0 * math.pi * (frequency * 1.003) * t
            value += (0.075 / (index + 1)) * math.sin(phase + 0.018 * math.sin(2.0 * math.pi * 0.07 * t))
            value += (0.018 / (index + 1)) * math.sin(detune)
        value += 0.027 * math.sin(2.0 * math.pi * (chord[0] * 0.5) * t)
        value += 0.010 * math.sin(2.0 * math.pi * 31.0 * t + 0.4 * math.sin(2.0 * math.pi * 0.09 * t))
        for start, frequency in melody:
            age = t - start
            if 0.0 <= age < 1.45:
                envelope = min(1.0, age * 42.0) * math.exp(-2.7 * age)
                bell = math.sin(2.0 * math.pi * frequency * age)
                bell += 0.31 * math.sin(2.0 * math.pi * frequency * 2.01 * age)
                bell += 0.11 * math.sin(2.0 * math.pi * frequency * 3.97 * age)
                value += 0.105 * bell * envelope
        edge = min(1.0, i / fade_frames, (frame_count - 1 - i) / fade_frames)
        samples.append(value * slow_breath * max(0.0, edge))
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.72 / peak) for sample in samples]
    return samples


def midi_hz(note: int) -> float:
    return 440.0 * (2.0 ** ((note - 69) / 12.0))


def _add_note(buffer, start, duration, frequency, voice, amplitude):
    """Add a deterministic, enveloped synthesized note to a mono buffer."""
    first = max(0, int(start * RATE))
    last = min(len(buffer), int((start + duration) * RATE))
    count = max(1, last - first)
    for index in range(first, last):
        age = (index / RATE) - start
        phase = 2.0 * math.pi * frequency * age
        progress = (index - first) / count
        attack = min(1.0, age / (0.012 if voice in ("plucked", "glass") else 0.035))
        release = min(1.0, max(0.0, (duration - age) / 0.07))
        if voice == "glass":
            tone = math.sin(phase) + 0.32 * math.sin(phase * 2.01) + 0.10 * math.sin(phase * 3.97)
            envelope = math.exp(-1.9 * age) * attack * release
        elif voice == "reed":
            tone = math.sin(phase) + 0.24 * math.sin(phase * 2.0) + 0.08 * math.sin(phase * 3.0)
            envelope = (0.72 + 0.28 * math.sin(math.pi * progress)) * attack * release
        elif voice == "wood":
            tone = math.sin(phase) + 0.18 * math.sin(phase * 2.7)
            envelope = (0.78 + 0.22 * math.sin(math.pi * progress)) * attack * release
        elif voice == "low":
            tone = math.sin(phase) + 0.28 * math.sin(phase * 0.5) + 0.08 * math.sin(phase * 2.0)
            envelope = (0.85 + 0.15 * math.sin(math.pi * progress)) * attack * release
        else:  # plucked
            tone = math.sin(phase) + 0.22 * math.sin(phase * 2.0) + 0.07 * math.sin(phase * 3.0)
            envelope = math.exp(-3.8 * age) * attack * release
        buffer[index] += amplitude * tone * envelope


def _add_drum(buffer, start, frequency, amplitude, decay):
    first = max(0, int(start * RATE))
    last = min(len(buffer), first + int(0.22 * RATE))
    for index in range(first, last):
        age = (index - first) / RATE
        sweep = frequency * (1.0 - min(0.72, age * 3.0))
        buffer[index] += amplitude * math.sin(2.0 * math.pi * sweep * age) * math.exp(-decay * age)


def structured_music(track):
    """Render an original eight-bar loop with harmony, bass, melody and rhythm."""
    beat = 60.0 / track["bpm"]
    duration = beat * 32.0
    samples = [0.0] * int(round(RATE * duration))
    scale = SCALES[track["mode"]]
    root = track["root"]
    progression = track["progression"]
    # Eight bars: one changing triad, bass movement, and a syncopated motif per bar.
    for bar in range(8):
        bar_start = bar * beat * 4.0
        degree = progression[bar % len(progression)]
        triad_degrees = (degree, (degree + 2) % 7, (degree + 4) % 7)
        for chord_degree in triad_degrees:
            note = root + scale[chord_degree] + (12 if chord_degree < degree else 0)
            _add_note(samples, bar_start, beat * 3.85, midi_hz(note), track["voice"], 0.018)
        bass_note = root - 24 + scale[degree]
        for beat_index in (0, 2):
            _add_note(samples, bar_start + beat * beat_index, beat * 1.7,
                      midi_hz(bass_note), "low", 0.052)
        for step, motif_degree in enumerate(track["motif"]):
            if (step + bar) % 7 == 6:
                continue
            start = bar_start + beat * (step * 0.5) + (beat * 0.125 if (bar + step) % 3 == 1 else 0.0)
            octave = 12 if track["category"] in ("boss", "boss_phase", "tournament") else 19
            note = root + octave + scale[motif_degree]
            note_duration = beat * (0.34 if step % 2 else 0.48)
            _add_note(samples, start, note_duration, midi_hz(note), track["voice"], 0.055)
        # Soft kick and alternating woody/clap accents; no sampled material.
        for beat_index in range(4):
            at = bar_start + beat * beat_index
            _add_drum(samples, at, 78.0 if beat_index in (0, 2) else 48.0,
                      0.075 if beat_index in (0, 2) else 0.032, 22.0)
        for beat_index in (1, 3):
            _add_drum(samples, bar_start + beat * beat_index, 190.0, 0.027, 30.0)
        # A quiet, synthesized high pulse gives each arrangement its own density.
        for eighth in range(8):
            if (eighth + bar) % 2 == 0:
                at = bar_start + beat * (eighth * 0.5)
                _add_note(samples, at, min(beat * 0.12, 0.09), 4800.0,
                          "glass", track["pulse"] * 0.004)
    # A short zero-crossing bed at each edge removes clicks at the repeat seam.
    edge = int(0.012 * RATE)
    for index in range(edge):
        fade = index / max(1, edge - 1)
        samples[index] *= fade
        samples[-1 - index] *= fade
    peak = max(abs(value) for value in samples) or 1.0
    gain = min(0.78 / peak, 1.0)
    return [value * gain for value in samples]


def synthesized_cue(cue):
    """Create a short, deterministic non-speech cue with a specified role."""
    duration = float(cue["duration"])
    frame_count = int(round(RATE * duration))
    kind = cue["kind"]
    base = float(cue.get("frequency", 440.0))
    samples = []
    for index in range(frame_count):
        t = index / RATE
        progress = t / duration
        attack = min(1.0, t / 0.009)
        release = min(1.0, max(0.0, (duration - t) / 0.025))
        value = 0.0
        if kind == "chime":
            notes = cue["notes"]
            spacing = duration * 0.20
            for note_index, frequency in enumerate(notes):
                age = t - note_index * spacing
                if age >= 0.0:
                    envelope = min(1.0, age * 90.0) * math.exp(-5.0 * age)
                    phase = 2.0 * math.pi * float(frequency) * age
                    value += (math.sin(phase) + 0.21 * math.sin(phase * 2.01)) * envelope
        elif kind == "sweep_down" or kind == "sweep_up":
            delta = 0.72 * base / duration
            phase = 2.0 * math.pi * (base * t + (-0.5 if kind == "sweep_down" else 0.5) * delta * t * t)
            value = math.sin(phase) + 0.25 * math.sin(phase * 1.94)
            value *= attack * math.exp(-3.8 * t) * release
        elif kind == "metallic":
            phase = 2.0 * math.pi * base * t
            value = (math.sin(phase) + 0.52 * math.sin(phase * 2.71) + 0.16 * math.sin(phase * 4.2))
            value *= attack * math.exp(-8.0 * t) * release
        elif kind == "beating":
            for note_index, frequency in enumerate(cue["notes"]):
                phase = 2.0 * math.pi * float(frequency) * t
                value += math.sin(phase + note_index * 0.4) / (note_index + 1)
            value *= attack * math.sin(math.pi * progress) * release
        else:  # animal-like harmonic calls; no speech or imported recording.
            glide = 1.0 + 0.12 * math.sin(2.0 * math.pi * (1.2 + base / 400.0) * t)
            phase = 2.0 * math.pi * base * glide * t
            value = math.sin(phase) + 0.38 * math.sin(phase * 2.03) + 0.17 * math.sin(phase * 3.97)
            value *= attack * math.exp(-2.1 * t) * release
        samples.append(value)
    peak = max(abs(value) for value in samples) or 1.0
    return [value * (0.72 / peak) for value in samples]


def synthesized_ambience(track):
    """Render a periodic, non-musical environmental bed from deterministic tones."""
    duration = float(track["duration"])
    count = int(round(RATE * duration))
    samples = []
    event = track["event"]
    for index in range(count):
        t = index / RATE
        value = 0.0
        if event == "water":
            swell = 0.72 + 0.28 * math.sin(2.0 * math.pi * t / 4.0)
            value = swell * (0.11 * math.sin(2.0 * math.pi * 108.0 * t) + 0.052 * math.sin(2.0 * math.pi * 162.0 * t + 0.3) + 0.028 * math.sin(2.0 * math.pi * 216.0 * t))
            age = t % 0.75
            if age < 0.30:
                envelope = min(1.0, age * 34.0) * math.exp(-8.0 * age)
                phase = 2.0 * math.pi * (310.0 * age + 360.0 * age * age)
                value += 0.08 * envelope * math.sin(phase)
        elif event == "wind":
            breath = math.sin(2.0 * math.pi * 0.25 * t)
            value = 0.085 * math.sin(2.0 * math.pi * 54.0 * t + 2.4 * breath)
            value += 0.045 * math.sin(2.0 * math.pi * 81.0 * t + 1.5 * breath)
            value += 0.022 * math.sin(2.0 * math.pi * 108.0 * t + 0.7 * breath)
            value *= 0.64 + 0.36 * math.sin(2.0 * math.pi * 0.25 * t + 1.1)
        elif event == "rain":
            ripple = 0.7 + 0.3 * math.sin(2.0 * math.pi * 0.5 * t)
            value = ripple * (0.042 * math.sin(2.0 * math.pi * 1224.0 * t) + 0.031 * math.sin(2.0 * math.pi * 1680.0 * t + 0.4) + 0.019 * math.sin(2.0 * math.pi * 2352.0 * t))
            age = t % 0.375
            if age < 0.13:
                envelope = min(1.0, age * 80.0) * math.exp(-28.0 * age)
                value += 0.065 * envelope * math.sin(2.0 * math.pi * (980.0 + 1100.0 * age) * age)
        elif event == "cave":
            value = 0.095 * math.sin(2.0 * math.pi * 48.0 * t) + 0.044 * math.sin(2.0 * math.pi * 72.0 * t + 0.17) + 0.021 * math.sin(2.0 * math.pi * 96.0 * t)
            age = t % 2.0
            if age < 0.65:
                envelope = min(1.0, age * 10.0) * math.exp(-4.2 * age)
                value += 0.11 * envelope * (math.sin(2.0 * math.pi * 420.0 * age) + 0.3 * math.sin(2.0 * math.pi * 840.0 * age))
        elif event == "festival":  # soft, animal-free bell air for a festival setting
            value = 0.024 * math.sin(2.0 * math.pi * 130.81 * t) + 0.018 * math.sin(2.0 * math.pi * 196.0 * t + 0.25)
            for onset, frequency in ((0.1, 659.25), (0.8, 783.99), (1.6, 987.77), (2.7, 783.99)):
                age = (t % 4.0) - onset
                if age >= 0.0:
                    envelope = min(1.0, age * 90.0) * math.exp(-5.0 * age)
                    phase = 2.0 * math.pi * frequency * age
                    value += 0.07 * envelope * (math.sin(phase) + 0.22 * math.sin(phase * 2.01))
        elif event == "grove":
            breath = math.sin(2.0 * math.pi * 0.17 * t)
            value = 0.028 * math.sin(2.0 * math.pi * 82.41 * t + 0.48 * breath)
            value += 0.018 * math.sin(2.0 * math.pi * 123.47 * t + 0.29 * breath)
            value += 0.011 * math.sin(2.0 * math.pi * 164.81 * t + 0.14 * breath)
            # A small, pitched three-note animal call repeats as a recognizable
            # Mosslight cue. Envelopes meet silence smoothly at every onset.
            for cycle, phrase in ((0.24, (659.25, 783.99, 987.77)), (1.73, (783.99, 659.25, 587.33)), (3.61, (987.77, 880.0, 783.99))):
                phrase_age = t % 4.0 - cycle
                if phrase_age >= 0.0:
                    note_index = int(phrase_age / 0.16)
                    if note_index < len(phrase):
                        age = phrase_age - note_index * 0.16
                        envelope = min(1.0, age * 60.0) * max(0.0, (0.135 - age) / 0.035)
                        frequency = phrase[note_index] * (1.0 + 0.012 * math.sin(2.0 * math.pi * 8.0 * age))
                        phase = 2.0 * math.pi * frequency * age
                        value += 0.044 * envelope * (math.sin(phase) + 0.17 * math.sin(phase * 2.01))
        else:
            raise ValueError(f"Unknown ambience event: {event}")
        samples.append(value)
    # Identical short fades on both ends suppress quantization clicks at loop boundaries.
    edge = int(0.03 * RATE)
    for index in range(edge):
        fade = index / max(1, edge - 1)
        samples[index] *= fade
        samples[-1 - index] *= fade
    peak = max(abs(value) for value in samples) or 1.0
    gain = min(0.62 / peak, 1.0)
    return [value * gain for value in samples]


def ground_race_start():
    """Short ascending four-note bell signal for the animal race start."""
    duration = 1.05
    notes = ((0.00, 523.25), (0.26, 659.25), (0.52, 783.99), (0.78, 1046.50))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.42:
                envelope = min(1.0, age * 100.0) * math.exp(-7.0 * age)
                value += 0.19 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.24 * math.sin(2.0 * math.pi * frequency * 2.73 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.72 / peak) for sample in samples]
    return samples


def aquatic_race_start():
    """Bubbling, ascending water tone for the aquatic race start."""
    duration = 1.15
    notes = ((0.00, 293.66), (0.24, 392.00), (0.48, 523.25), (0.72, 659.25))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.43:
                envelope = min(1.0, age * 70.0) * math.exp(-5.4 * age)
                value += 0.15 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.2 * math.sin(2.0 * math.pi * frequency * 2.61 * age)
                )
        for start in (0.04, 0.19, 0.37, 0.59, 0.82):
            age = t - start
            if 0.0 <= age < 0.16:
                envelope = min(1.0, age * 95.0) * math.exp(-17.0 * age)
                chirp_phase = 170.0 * age + 150.0 * age * age
                value += 0.055 * envelope * math.sin(2.0 * math.pi * chirp_phase)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.7 / peak) for sample in samples]
    return samples


def aquatic_pearl():
    """Clear three-note shimmer for a pearl found underwater."""
    duration = 0.58
    notes = ((0.0, 1046.50), (0.07, 1396.91), (0.16, 1760.00))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.42:
                envelope = min(1.0, age * 105.0) * math.exp(-7.8 * age)
                value += 0.13 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.14 * math.sin(2.0 * math.pi * frequency * 2.03 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.68 / peak) for sample in samples]
    return samples


def aerial_circuit_start():
    """Light ascending whistle and bell cue for the animal flight circuit."""
    duration = 1.08
    notes = ((0.0, 392.0), (0.23, 523.25), (0.47, 659.25), (0.71, 783.99))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.4:
                envelope = min(1.0, age * 95.0) * math.exp(-6.2 * age)
                vibrato = 1.0 + 0.006 * math.sin(2.0 * math.pi * 6.0 * age)
                value += 0.14 * envelope * (
                    math.sin(2.0 * math.pi * frequency * vibrato * age)
                    + 0.17 * math.sin(2.0 * math.pi * frequency * 2.99 * age)
                )
        glide_age = t - 0.12
        if 0.0 <= glide_age < 0.62:
            envelope = math.sin(math.pi * glide_age / 0.62) ** 2
            glide_phase = 440.0 * glide_age + 420.0 * glide_age * glide_age
            value += 0.045 * envelope * math.sin(2.0 * math.pi * glide_phase)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.68 / peak) for sample in samples]
    return samples


def aerial_ring():
    """Crisp airy double chime for passing a floating course ring."""
    duration = 0.48
    notes = ((0.0, 1318.51), (0.11, 1760.0))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.32:
                envelope = min(1.0, age * 120.0) * math.exp(-9.0 * age)
                value += 0.16 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.13 * math.sin(2.0 * math.pi * frequency * 2.01 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.65 / peak) for sample in samples]
    return samples


def obstacle_course_start():
    """Warm wood taps and a rising call to start the forest obstacle course."""
    duration = 1.05
    taps = (0.0, 0.28, 0.56)
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start in taps:
            age = t - start
            if 0.0 <= age < 0.2:
                envelope = min(1.0, age * 90.0) * math.exp(-18.0 * age)
                tone = math.sin(2.0 * math.pi * (190.0 - 80.0 * age) * age)
                value += 0.19 * envelope * tone
        age = t - 0.62
        if 0.0 <= age < 0.36:
            envelope = min(1.0, age * 90.0) * math.exp(-5.0 * age)
            value += 0.13 * envelope * math.sin(2.0 * math.pi * 587.33 * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.68 / peak) for sample in samples]
    return samples


def obstacle_clear():
    """Soft paired berry chime for the forest trail obstacle race."""
    duration = 0.42
    notes = ((0.0, 783.99), (0.1, 1046.5))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.28:
                envelope = min(1.0, age * 120.0) * math.exp(-10.0 * age)
                value += 0.16 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.64 / peak) for sample in samples]
    return samples


def flag_capture_start():
    """Playful bouncing call for a teams-of-animals flag match."""
    duration = 0.92
    notes = ((0.0, 392.0), (0.19, 523.25), (0.39, 659.25), (0.61, 783.99))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.31:
                envelope = min(1.0, age * 100.0) * math.exp(-7.0 * age)
                value += 0.17 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.67 / peak) for sample in samples]
    return samples


def flag_score():
    """Bright paired victory chime for carrying the rival flag home."""
    duration = 0.62
    notes = ((0.0, 659.25), (0.1, 783.99), (0.23, 1046.5), (0.34, 1318.51))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.34:
                envelope = min(1.0, age * 110.0) * math.exp(-6.8 * age)
                value += 0.14 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.1 * math.sin(2.0 * math.pi * frequency * 2.0 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.65 / peak) for sample in samples]
    return samples


def survival_start():
    """Warm three-note call that introduces the animal survival challenge."""
    duration = 0.86
    notes = ((0.0, 261.63), (0.18, 392.0), (0.42, 523.25))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.38:
                envelope = min(1.0, age * 80.0) * math.exp(-5.4 * age)
                value += 0.2 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.65 / peak) for sample in samples] if peak > 0.0 else samples


def survival_wave_clear():
    """Short rising chord to confirm that an animal rival pack was defeated."""
    duration = 0.54
    notes = ((0.0, 523.25), (0.08, 659.25), (0.17, 783.99), (0.29, 1046.5))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.3:
                envelope = min(1.0, age * 100.0) * math.exp(-7.2 * age)
                value += 0.16 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.64 / peak) for sample in samples] if peak > 0.0 else samples


def football_start():
    """Short bright whistle-like fanfare for a friendly animal football match."""
    duration = 0.72
    notes = ((0.0, 659.25), (0.16, 783.99), (0.34, 1046.5))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.29:
                envelope = min(1.0, age * 95.0) * math.exp(-6.5 * age)
                value += 0.18 * envelope * (math.sin(2.0 * math.pi * frequency * age) + 0.2 * math.sin(2.0 * math.pi * frequency * 2.0 * age))
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.62 / peak) for sample in samples] if peak > 0.0 else samples


def football_kick():
    """Muted wooden thump for a ball pass or kick."""
    duration = 0.18
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-28.0 * t)
        sweep = 105.0 - 48.0 * t / duration
        samples.append(0.56 * envelope * math.sin(2.0 * math.pi * sweep * t))
    return samples


def football_goal():
    """Joyful three-note chime for a ball crossing the goal line."""
    duration = 0.9
    notes = ((0.0, 523.25), (0.11, 659.25), (0.23, 783.99), (0.4, 1046.5))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.43:
                envelope = min(1.0, age * 90.0) * math.exp(-4.9 * age)
                value += 0.16 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.62 / peak) for sample in samples] if peak > 0.0 else samples


def knockout_start():
    """Brisk rising drum-and-bell call for the friendly ring-out challenge."""
    duration = 0.78
    notes = ((0.0, 329.63), (0.15, 440.0), (0.33, 587.33), (0.52, 783.99))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.26:
                envelope = min(1.0, age * 100.0) * math.exp(-7.5 * age)
                value += 0.18 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.63 / peak) for sample in samples] if peak > 0.0 else samples


def knockout_hit():
    """Soft midrange thump for an abstract ring strike, without harsh transient."""
    duration = 0.15
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-30.0 * t)
        frequency = 155.0 - 72.0 * t / duration
        samples.append(0.42 * envelope * math.sin(2.0 * math.pi * frequency * t))
    return samples


def ring_out():
    """Gentle descending two-note cue when a creature is pushed beyond the ring."""
    duration = 0.48
    notes = ((0.0, 392.0), (0.16, 293.66))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.25:
                envelope = min(1.0, age * 90.0) * math.exp(-8.0 * age)
                value += 0.2 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.62 / peak) for sample in samples] if peak > 0.0 else samples


def expedition_start():
    """Warm layered woodland chord to begin a cooperative route."""
    duration = 1.05
    notes = ((0.0, 261.63), (0.18, 329.63), (0.36, 392.0), (0.6, 523.25))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.55:
                envelope = min(1.0, age * 48.0) * math.exp(-3.7 * age)
                value += 0.15 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.62 / peak) for sample in samples] if peak > 0.0 else samples


def expedition_pulse():
    """Soft paired plucks that mark the partners working in sync."""
    duration = 0.22
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-15.0 * t)
        tone = math.sin(2.0 * math.pi * 659.25 * t) + 0.45 * math.sin(2.0 * math.pi * 987.77 * t)
        samples.append(0.18 * envelope * tone)
    return samples


def expedition_clear():
    """Three rising bell tones for restoring a grove shrine."""
    duration = 0.9
    notes = ((0.0, 523.25), (0.18, 659.25), (0.38, 783.99))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.48:
                envelope = min(1.0, age * 90.0) * math.exp(-4.4 * age)
                value += 0.17 * envelope * math.sin(2.0 * math.pi * frequency * age)
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    return [sample * (0.6 / peak) for sample in samples] if peak > 0.0 else samples


def treasure_found():
    """Soft, short bell chord for a successfully discovered grove cache."""
    duration = 0.82
    notes = ((0.00, 659.25), (0.09, 783.99), (0.18, 987.77), (0.28, 1174.66))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.56:
                envelope = min(1.0, age * 110.0) * math.exp(-5.2 * age)
                value += 0.13 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.19 * math.sin(2.0 * math.pi * frequency * 3.11 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.66 / peak) for sample in samples]
    return samples


def precision_hit():
    """Bright two-note ping for a precise seed throw."""
    duration = 0.5
    notes = ((0.0, 880.0), (0.13, 1318.51))
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, frequency in notes:
            age = t - start
            if 0.0 <= age < 0.31:
                envelope = min(1.0, age * 100.0) * math.exp(-9.0 * age)
                value += 0.16 * envelope * (
                    math.sin(2.0 * math.pi * frequency * age)
                    + 0.16 * math.sin(2.0 * math.pi * frequency * 2.4 * age)
                )
        samples.append(value)
    peak = max(abs(sample) for sample in samples)
    if peak > 0.0:
        samples = [sample * (0.7 / peak) for sample in samples]
    return samples


def impact():
    rng = random.Random(4107)
    duration = 0.28
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-13.0 * t) * min(1.0, t * 90.0)
        frequency = 170.0 - 90.0 * (t / duration)
        tone = math.sin(2.0 * math.pi * frequency * t) + 0.25 * math.sin(2.0 * math.pi * frequency * 2.4 * t)
        grit = (rng.random() * 2.0 - 1.0) * math.exp(-35.0 * t)
        samples.append((0.48 * tone + 0.12 * grit) * envelope)
    return samples


def rootback_warning():
    duration = 0.62
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = min(1.0, t * 12.0) * max(0.0, (duration - t) / 0.1)
        pulse = 0.55 + 0.45 * math.sin(2.0 * math.pi * 3.0 * t) ** 2
        frequency = 104.0 - 24.0 * t
        tone = math.sin(2.0 * math.pi * frequency * t) + 0.28 * math.sin(2.0 * math.pi * frequency * 1.49 * t)
        samples.append(0.32 * tone * pulse * envelope)
    return samples


def rootback_impact():
    rng = random.Random(6812)
    duration = 0.42
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        envelope = math.exp(-8.0 * t) * min(1.0, t * 100.0)
        frequency = 95.0 - 48.0 * t
        rumble = math.sin(2.0 * math.pi * frequency * t) + 0.35 * math.sin(2.0 * math.pi * frequency * 2.1 * t)
        crack = (rng.random() * 2.0 - 1.0) * math.exp(-24.0 * t)
        samples.append((0.42 * rumble + 0.16 * crack) * envelope)
    return samples


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", nargs="+", metavar="FILE", help="generate only the requested original music/effect/ambience files and refresh their manifest")
    arguments = parser.parse_args()
    if arguments.only:
        selected = set(arguments.only)
        known = set()
        for track in MUSIC_TRACKS:
            if track["file"] in selected:
                write_wav(ROOT / "assets/audio" / track["file"], structured_music(track), loop=True)
                known.add(track["file"])
        for cue in SFX_CUES:
            if cue["file"] in selected:
                write_wav(ROOT / "assets/audio" / cue["file"], synthesized_cue(cue))
                known.add(cue["file"])
        for track in AMBIENCE_TRACKS:
            if track["file"] in selected:
                write_wav(ROOT / "assets/audio" / track["file"], synthesized_ambience(track), loop=True)
                known.add(track["file"])
        missing = selected - known
        if missing:
            parser.error("unknown or unsupported selected audio file(s): " + ", ".join(sorted(missing)))
        update_manifest()
        raise SystemExit(0)
    write_wav(ROOT / "assets/audio/arena_ambience.wav", ambience())
    write_wav(ROOT / "assets/audio/mosslight_theme.wav", mosslight_theme())
    for music_track in MUSIC_TRACKS:
        write_wav(ROOT / "assets/audio" / music_track["file"], structured_music(music_track), loop=True)
    for cue in SFX_CUES:
        write_wav(ROOT / "assets/audio" / cue["file"], synthesized_cue(cue))
    for ambience_track in AMBIENCE_TRACKS:
        write_wav(ROOT / "assets/audio" / ambience_track["file"], synthesized_ambience(ambience_track), loop=True)
    write_wav(ROOT / "assets/audio/ground_race_start.wav", ground_race_start())
    write_wav(ROOT / "assets/audio/aquatic_race_start.wav", aquatic_race_start())
    write_wav(ROOT / "assets/audio/aquatic_pearl.wav", aquatic_pearl())
    write_wav(ROOT / "assets/audio/aerial_circuit_start.wav", aerial_circuit_start())
    write_wav(ROOT / "assets/audio/aerial_ring.wav", aerial_ring())
    write_wav(ROOT / "assets/audio/obstacle_course_start.wav", obstacle_course_start())
    write_wav(ROOT / "assets/audio/obstacle_clear.wav", obstacle_clear())
    write_wav(ROOT / "assets/audio/flag_capture_start.wav", flag_capture_start())
    write_wav(ROOT / "assets/audio/flag_score.wav", flag_score())
    write_wav(ROOT / "assets/audio/survival_start.wav", survival_start())
    write_wav(ROOT / "assets/audio/survival_wave_clear.wav", survival_wave_clear())
    write_wav(ROOT / "assets/audio/football_start.wav", football_start())
    write_wav(ROOT / "assets/audio/football_kick.wav", football_kick())
    write_wav(ROOT / "assets/audio/football_goal.wav", football_goal())
    write_wav(ROOT / "assets/audio/knockout_start.wav", knockout_start())
    write_wav(ROOT / "assets/audio/knockout_hit.wav", knockout_hit())
    write_wav(ROOT / "assets/audio/ring_out.wav", ring_out())
    write_wav(ROOT / "assets/audio/expedition_start.wav", expedition_start())
    write_wav(ROOT / "assets/audio/expedition_pulse.wav", expedition_pulse())
    write_wav(ROOT / "assets/audio/expedition_clear.wav", expedition_clear())
    write_wav(ROOT / "assets/audio/treasure_found.wav", treasure_found())
    write_wav(ROOT / "assets/audio/precision_hit.wav", precision_hit())
    write_wav(ROOT / "assets/audio/creature_impact.wav", impact())
    write_wav(ROOT / "assets/audio/rootback_warning.wav", rootback_warning())
    write_wav(ROOT / "assets/audio/rootback_impact.wav", rootback_impact())
    update_manifest()
