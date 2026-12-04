#!/usr/bin/env python3
"""Generate deterministic, original audio for the first arena slice."""

import math
import hashlib
import json
import random
import struct
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
RATE = 22050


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
            entry["loop_seconds"] = 16.0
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
    write_wav(ROOT / "assets/audio/arena_ambience.wav", ambience())
    write_wav(ROOT / "assets/audio/mosslight_theme.wav", mosslight_theme())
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
