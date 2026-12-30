#!/usr/bin/env python3
"""Synthesised sound effects for the Defender's shield skills, the Assassin's
twin daggers, the Bard's lute, songs and drums, the Fairy Spirit and the star skills (original, simple waveforms; the helpers come from
generate_placeholder_audio.py). Each file is a short 22 kHz mono WAV under 40 KB.

  shield_bash   metal clang (shield edge hits)         shield_quake  ground thud + rumble
  shield_taunt  horn call + clang (provoke)            shield_throw  whoosh + ring (toss / rebound)
  shield_holy   bright choir chime (holy shield arts)  fairy_heal    sparkle chime
  fairy_twirl   soft bell flourish                     star_charge   rising shimmer (wind-up)
  star_release  big impact with a sub boom             star_beat     per-beat hit
  blade_swish   twin dagger swish + ting (cuts)        blade_throw   whistling knives (throws)
  shadow_vanish smoke puff + dark whoosh (vanish)      venom_hiss    bubbling hiss (poison)
  shadow_dark   deep reversed swell + boom (night arts)
  lute_strum    bright A-major lute strum (notes)      song_rise     strum + rising sung pad (songs)
  song_discord  tritone pluck + beating saws (discord) drum_boom     war-drum flam + deep kick (drums)
  harp_string   one colossal harp string, E5, with an edge of steel (chatur_gandharva: its pitch is
                shifted for each of its nine strings)
  harp_chord    all nine strings let go at once: a low A, the chord rolled up, a wall of air
  The gunslinger's rune pistols (SkillSound.gun_shot / FAMILIES):
  gun_shot      a pistol crack, a low thump and a rune ping (basic shots, single shots)
  gun_burst     a rapid burst of six twin-pistol shots (the spin barrage, the gun kata)
  gun_ricochet  a shot and two whining ricochet pings (ricochet)
  gun_rail      a rising charge whine and one heavy boom with a rolling tail (the rails)
  gun_execute   a ticking clock, a stopped breath and a crushing boom (bullet time, the ult)
  gun_rain      a scatter of distant shots raining down (glyph rain, the sky waltz)
  gun_volley    a converging volley of many guns and a deep boom (the god skill)
  gun_reload    a cylinder spin and the hammer cocked (the draw buffs)
  The umbrella caster (SkillSound.petal_flick / FAMILIES):
  parasol_petal    a plucked khim note and a flutter (petal bolts, the basic attack)
  parasol_rainbow  a glass glissando up seven notes (the rainbow arrow)
  parasol_open     paper snapped open and a two-note chime (shades, canopies)
  parasol_spin     the whirr of spinning paper with bells in it (whirls, flying umbrellas)
  parasol_rain     drops on oiled paper over soft rain (the rains)
  parasol_dance    a little ranat waltz (the dances)
  parasol_beam     a chord of light swelling and holding (the beams)
  parasol_drop     a falling whoosh, a great soft thump and a temple bell (the great umbrellas)
  Its thousand glass butterflies (combat/chatur_ult/chatur_mekhala.gd):
  glass_note    a struck wine glass (the three pulses, each a step higher)
  glass_click   an umbrella snapped shut (the held breath before the end)
  glass_shatter a pane of glass blown out and its splinters raining down
  The Parasol's held beam (ParasolBeam):
  beam_gather   petals of light drawn in to the umbrella's tip (a rising glass shimmer)
  beam_hold     the beam's note, a seamless loop (LOOPS): a warm glass chord with a bright air
  beam_end      the chord let go: a falling sigh and a few last chimes
  The Archer's ฝูงนกล่าเหยื่อ (combat/chatur_ult/chatur_emerald_garuda.gd):
  hawk_cry      a hawk's long falling scream (the arrow, the great hawk)
  wing_flock    many wings opening at once (the arrow bursts into its birds)

Usage: python3 tools/generate_skill_sfx.py [name ...]    (writes audio/sfx/<name>.wav; all without names)
"""
import importlib.util
import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("gpa", os.path.join(HERE, "generate_placeholder_audio.py"))
gpa = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gpa)
R = gpa.RATE
tone, noise_burst, note_freq, sfx = gpa.tone, gpa.noise_burst, gpa.note_freq, gpa.sfx
MAX_BYTES = 40 * 1024


def metal(b, start, base, vol, decay=0.35, partials=((1.0, 1.0), (1.47, 0.7), (2.09, 0.5), (2.56, 0.4), (3.3, 0.25))):
    """Inharmonic ringing partials: a struck metal plate."""
    for ratio, amp in partials:
        tone(b, R, start, decay, base * ratio, "sine", vol * amp, a=0.002, d=decay * 0.3, s=0.35, r=decay * 0.6)


def shield_bash(b):
    noise_burst(b, R, 0.0, 0.14, 0.7, decay=34, lowpass=0.9)
    tone(b, R, 0.0, 0.12, 180, "sine", 0.6, 55, a=0.001, d=0.05, s=0.3, r=0.06)
    metal(b, 0.005, 1850, 0.32, decay=0.42)


def shield_quake(b):
    noise_burst(b, R, 0.0, 0.08, 0.6, decay=40, lowpass=0.5)     # crack
    tone(b, R, 0.0, 0.32, 95, "sine", 0.9, 32, a=0.001, d=0.1, s=0.5, r=0.18)   # thud
    noise_burst(b, R, 0.04, 0.85, 0.8, decay=4.5, lowpass=0.06)  # rumble
    tone(b, R, 0.1, 0.6, 48, "sine", 0.4, 30, a=0.05, d=0.2, s=0.6, r=0.3)


def shield_taunt(b):
    for det in (0.994, 1.0, 1.006):                               # horn call
        tone(b, R, 0.0, 0.5, 233 * det, "saw", 0.16, 311 * det, a=0.04, d=0.1, s=0.85, r=0.1, vibrato=0.01)
    tone(b, R, 0.0, 0.5, 116, "square", 0.12, 155, duty=0.4, a=0.04, d=0.1, s=0.8, r=0.1)
    noise_burst(b, R, 0.5, 0.1, 0.5, decay=40, lowpass=0.9)      # clang on the shield
    metal(b, 0.5, 1500, 0.3, decay=0.35)


def shield_throw(b):
    noise_burst(b, R, 0.0, 0.42, 0.55, decay=5.5, lowpass=0.18)  # whoosh
    noise_burst(b, R, 0.08, 0.3, 0.3, decay=9, lowpass=0.35)
    tone(b, R, 0.15, 0.6, 2200, "sine", 0.26, 2150, a=0.004, d=0.15, s=0.4, r=0.4)   # ring
    tone(b, R, 0.15, 0.5, 3310, "sine", 0.14, 3250, a=0.004, d=0.12, s=0.35, r=0.35)
    tone(b, R, 0.15, 0.3, 1100, "tri", 0.12, a=0.004, d=0.1, s=0.3, r=0.15)


def shield_holy(b):
    for i, n in enumerate(["C5", "E5", "G5", "C6"]):
        f = note_freq(n)
        for det in (0.996, 1.004):
            tone(b, R, i * 0.03, 0.8 - i * 0.03, f * det, "tri", 0.1, a=0.06, d=0.2, s=0.7, r=0.3, vibrato=0.006)
        tone(b, R, i * 0.03, 0.8 - i * 0.03, f * 2, "sine", 0.05, a=0.08, d=0.2, s=0.6, r=0.3, vibrato=0.006)
    for i, n in enumerate(["E6", "G6", "C7", "E7"]):
        tone(b, R, 0.08 + i * 0.05, 0.5, note_freq(n), "sine", 0.1, a=0.003, d=0.1, s=0.3, r=0.35)


def fairy_heal(b):
    for i, n in enumerate(["E6", "G#6", "B6", "E7", "G#7"]):
        tone(b, R, i * 0.06, 0.4, note_freq(n), "sine", 0.22, a=0.003, d=0.08, s=0.45, r=0.3)
        tone(b, R, i * 0.06, 0.3, note_freq(n) * 2.76, "sine", 0.04, a=0.003, d=0.05, s=0.2, r=0.2)
    noise_burst(b, R, 0.0, 0.4, 0.05, decay=8, lowpass=0.98)


def fairy_twirl(b):
    for i, n in enumerate(["A5", "C#6", "E6", "A6", "E6", "C#6"]):
        f = note_freq(n)
        tone(b, R, i * 0.09, 0.35, f, "tri", 0.16, a=0.003, d=0.08, s=0.4, r=0.25)
        tone(b, R, i * 0.09, 0.25, f * 2.76, "sine", 0.03, a=0.003, d=0.05, s=0.2, r=0.15)
    tone(b, R, 0.5, 0.35, 880, "sine", 0.14, 1760, a=0.02, d=0.1, s=0.5, r=0.15, vibrato=0.02)


def star_charge(b):
    tone(b, R, 0.0, 0.88, 220, "saw", 0.08, 1760, a=0.1, d=0.2, s=0.9, r=0.1, vibrato=0.01)
    tone(b, R, 0.0, 0.88, 330, "sine", 0.18, 2640, a=0.1, d=0.2, s=0.9, r=0.1, vibrato=0.01)
    for i in range(16):
        f = 800 * 2 ** (i / 8.0)
        tone(b, R, 0.05 + i * 0.045, 0.12, f, "sine", 0.12 + 0.01 * i, a=0.002, d=0.04, s=0.4, r=0.06)
    noise_burst(b, R, 0.3, 0.55, 0.12, decay=2, lowpass=0.9)


def star_release(b):
    noise_burst(b, R, 0.0, 0.5, 0.85, decay=9, lowpass=0.55)
    tone(b, R, 0.0, 0.7, 75, "sine", 0.95, 28, a=0.001, d=0.15, s=0.6, r=0.3)        # sub boom
    tone(b, R, 0.0, 0.18, 420, "square", 0.25, 110, duty=0.4, a=0.001, d=0.08, s=0.3, r=0.08)
    for i, n in enumerate(["E6", "B6", "E7"]):
        tone(b, R, 0.03 + i * 0.04, 0.45, note_freq(n), "sine", 0.12, a=0.002, d=0.1, s=0.3, r=0.3)
    noise_burst(b, R, 0.1, 0.7, 0.3, decay=5, lowpass=0.08)


def star_beat(b):
    noise_burst(b, R, 0.0, 0.16, 0.6, decay=28, lowpass=0.6)
    tone(b, R, 0.0, 0.12, 900, "square", 0.18, 300, duty=0.35, a=0.001, d=0.05, s=0.3, r=0.05)
    tone(b, R, 0.0, 0.18, 130, "sine", 0.6, 48, a=0.001, d=0.06, s=0.4, r=0.08)
    tone(b, R, 0.02, 0.2, note_freq("B6"), "sine", 0.08, a=0.002, d=0.05, s=0.3, r=0.12)


def blade_swish(b):
    for k, start in enumerate((0.0, 0.09)):                      # two daggers, one after the other
        noise_burst(b, R, start, 0.16, 0.55, decay=16, lowpass=0.3 + 0.1 * k)
        tone(b, R, start + 0.05, 0.22, 3900 - 500 * k, "sine", 0.12, 3700 - 500 * k, a=0.002, d=0.06, s=0.3, r=0.12)
        tone(b, R, start + 0.05, 0.18, 5300 - 600 * k, "sine", 0.05, a=0.002, d=0.05, s=0.2, r=0.1)
    tone(b, R, 0.0, 0.1, 260, "sine", 0.25, 120, a=0.001, d=0.04, s=0.3, r=0.04)


def blade_throw(b):
    for k in range(3):                                            # knives whistle past
        start = k * 0.07
        tone(b, R, start, 0.26, 2600 + 300 * k, "sine", 0.11, 1500 + 200 * k, a=0.01, d=0.06, s=0.6, r=0.12)
        noise_burst(b, R, start, 0.22, 0.3, decay=11, lowpass=0.22)
    noise_burst(b, R, 0.26, 0.06, 0.4, decay=50, lowpass=0.8)      # thunk
    metal(b, 0.26, 2400, 0.12, decay=0.25)


def shadow_vanish(b):
    noise_burst(b, R, 0.0, 0.5, 0.7, decay=6, lowpass=0.08)       # smoke puff
    noise_burst(b, R, 0.0, 0.1, 0.35, decay=30, lowpass=0.6)
    tone(b, R, 0.02, 0.45, 520, "sine", 0.16, 90, a=0.01, d=0.1, s=0.6, r=0.2, vibrato=0.01)
    tone(b, R, 0.1, 0.4, 1240, "tri", 0.05, 620, a=0.04, d=0.1, s=0.4, r=0.2)


def venom_hiss(b):
    noise_burst(b, R, 0.0, 0.7, 0.45, decay=3.5, lowpass=0.85)    # hiss
    for i in range(6):                                            # bubbles
        f = 300 + random.random() * 500
        tone(b, R, 0.05 + i * 0.09, 0.08, f, "sine", 0.12, f * 1.8, a=0.002, d=0.03, s=0.3, r=0.03)


def shadow_dark(b):
    tone(b, R, 0.0, 0.42, 70, "saw", 0.14, 140, a=0.35, d=0.02, s=0.9, r=0.03)   # reversed swell
    noise_burst(b, R, 0.0, 0.42, 0.12, decay=0.6, lowpass=0.12)
    noise_burst(b, R, 0.42, 0.34, 0.7, decay=10, lowpass=0.35)   # release
    tone(b, R, 0.42, 0.42, 82, "sine", 0.8, 30, a=0.001, d=0.15, s=0.5, r=0.2)
    for i, n in enumerate(["D5", "F5", "A#5"]):
        tone(b, R, 0.44 + i * 0.03, 0.3, note_freq(n), "tri", 0.07, a=0.005, d=0.1, s=0.3, r=0.18)


def pluck(b, start, dur, freq, vol, bright=0.8, damp=1.6, k=10):
    """A plucked string: additive partials 1/k^(1/bright), each fading faster than the last
    (the zone-music lute timbre, stdlib only, no random)."""
    n0, n = int(start * R), int(dur * R)
    if n0 + n > len(b):
        b.extend([0.0] * (n0 + n - len(b)))
    parts = [(i, (1.0 / i ** (1.0 / bright)), (2.2 + 1.6 * i) * damp) for i in range(1, k + 1) if freq * i < R * 0.45]
    norm = sum(a for _, a, _ in parts)
    tail = int(0.04 * R)
    for s in range(n):
        t = s / R
        v = sum(a * math.exp(-d * t) * math.sin(2 * math.pi * freq * i * t) for i, a, d in parts)
        att = min(1.0, t / 0.0015)
        rel = min(1.0, (n - s) / tail)
        b[n0 + s] += v / norm * vol * att * rel


def lute_strum(b):
    """A bright three-string strum (A major, low to high), pick ticks and the body knock."""
    for i, nm in enumerate(["E4", "A4", "C#5", "E5"]):
        noise_burst(b, R, i * 0.018, 0.012, 0.18, decay=220, lowpass=0.9)
        pluck(b, i * 0.018, 0.46 - i * 0.018, note_freq(nm), 0.52, bright=0.85, damp=1.4)
    tone(b, R, 0.0, 0.07, 190, "sine", 0.32, 120, a=0.001, d=0.03, s=0.3, r=0.03)
    pluck(b, 0.09, 0.36, note_freq("A5"), 0.24, bright=1.1, damp=1.8)


def song_rise(b):
    """A song begins: a soft strum, a rising sung pad (D5 -> G5) over a G major chord, then
    a music-box sparkle climbing to the top."""
    for i, nm in enumerate(["G3", "D4", "G4", "B4"]):
        pluck(b, i * 0.03, 0.8 - i * 0.03, note_freq(nm), 0.3, bright=0.8, damp=1.0)
    for det in (0.995, 1.005):
        tone(b, R, 0.05, 0.75, note_freq("D5") * det, "tri", 0.14, note_freq("G5") * det, a=0.28, d=0.1, s=0.85, r=0.25, vibrato=0.012)
        tone(b, R, 0.05, 0.75, note_freq("B4") * det, "sine", 0.11, note_freq("D5") * det, a=0.3, d=0.1, s=0.8, r=0.25, vibrato=0.01)
    for i, nm in enumerate(["G5", "B5", "D6", "G6", "B6"]):
        pluck(b, 0.32 + i * 0.07, 0.42 - i * 0.04, note_freq(nm), 0.18, bright=1.3, damp=2.2)
    noise_burst(b, R, 0.0, 0.82, 0.035, decay=1.5, lowpass=0.97)


def song_discord(b):
    """An out-of-tune clash: a tritone pluck, beating detuned saws, a bent-down whine and grit."""
    pluck(b, 0.0, 0.55, note_freq("C5"), 0.42, bright=0.9, damp=1.2)
    pluck(b, 0.012, 0.55, note_freq("F#5"), 0.4, bright=0.9, damp=1.2)
    for f in (311.0, 329.0, 349.0):
        tone(b, R, 0.02, 0.5, f, "saw", 0.07, f * 0.94, a=0.02, d=0.1, s=0.7, r=0.2, vibrato=0.03)
    tone(b, R, 0.05, 0.42, 880, "sine", 0.14, 600, a=0.01, d=0.1, s=0.6, r=0.18, vibrato=0.025)
    noise_burst(b, R, 0.0, 0.3, 0.3, decay=9, lowpass=0.35)


def harp_string(b):
    """One string of the colossal harp (E5): a hard clear pluck, its octave below, and the blade
    of air it sends off, a thin ring of steel."""
    f = note_freq("E5")
    noise_burst(b, R, 0.0, 0.010, 0.34, decay=260, lowpass=0.95)
    pluck(b, 0.0, 0.78, f, 1.0, bright=1.15, damp=0.75)
    pluck(b, 0.004, 0.70, f * 0.5, 0.48, bright=0.8, damp=0.9)
    tone(b, R, 0.0, 0.34, f * 5.42, "sine", 0.075, f * 5.30, a=0.002, d=0.08, s=0.35, r=0.2)
    noise_burst(b, R, 0.012, 0.20, 0.16, decay=17, lowpass=0.55)


def harp_chord(b):
    """All nine let go together: a deep A under it, A major rolled up over three octaves in a
    twentieth of a second, and the wall of air that leaves them."""
    noise_burst(b, R, 0.0, 0.05, 0.40, decay=60, lowpass=0.7)
    tone(b, R, 0.0, 0.55, 110, "sine", 0.50, 55, a=0.001, d=0.14, s=0.55, r=0.3)
    for i, nm in enumerate(["A2", "E3", "A3", "C#4", "E4", "A4", "C#5", "E5", "A5"]):
        pluck(b, i * 0.006, 0.86 - i * 0.006, note_freq(nm), 0.24, bright=1.0, damp=0.55)
    noise_burst(b, R, 0.03, 0.70, 0.34, decay=5.0, lowpass=0.22)
    for i, nm in enumerate(["E6", "A6", "C#7"]):
        tone(b, R, 0.05 + i * 0.03, 0.6, note_freq(nm), "sine", 0.045, a=0.01, d=0.15, s=0.4, r=0.35)


def drum_boom(b):
    """A war drum: a flam (grace hit then the main hit), a deep pitch-dropping kick, the skin
    slap and a short room rumble."""
    tone(b, R, 0.0, 0.14, 150, "sine", 0.26, 70, a=0.001, d=0.05, s=0.3, r=0.06)
    noise_burst(b, R, 0.0, 0.05, 0.16, decay=60, lowpass=0.4)
    tone(b, R, 0.06, 0.42, 118, "sine", 0.48, 42, a=0.001, d=0.12, s=0.55, r=0.22)
    tone(b, R, 0.06, 0.18, 230, "tri", 0.15, 110, a=0.001, d=0.06, s=0.3, r=0.08)
    noise_burst(b, R, 0.06, 0.12, 0.32, decay=30, lowpass=0.3)
    noise_burst(b, R, 0.1, 0.48, 0.16, decay=5.5, lowpass=0.05)


def _crack(b, start, vol, body=140.0, bright=0.95, ping=1.0):
    """One pistol shot: a bright noise crack, a short thumping body that drops in pitch and
    a faint glassy rune ping after it."""
    noise_burst(b, R, start, 0.09, vol, decay=48, lowpass=bright)
    noise_burst(b, R, start, 0.16, vol * 0.55, decay=22, lowpass=0.18)
    tone(b, R, start, 0.12, body, "sine", vol * 0.8, body * 0.4, a=0.001, d=0.04, s=0.3, r=0.06)
    if ping > 0.0:
        tone(b, R, start + 0.012, 0.16, 2350 * ping, "sine", vol * 0.12, 2100 * ping, a=0.002, d=0.04, s=0.4, r=0.08)


def gun_shot(b):
    _crack(b, 0.0, 0.8)


def gun_burst(b):
    for k in range(6):
        _crack(b, 0.058 * k, 0.62 if k % 2 == 0 else 0.55, body=150 if k % 2 == 0 else 135, ping=1.0 + 0.04 * (k % 3))


def gun_ricochet(b):
    _crack(b, 0.0, 0.7)
    for k, (f0, f1) in enumerate(((3200, 1500), (2700, 1200))):
        start = 0.09 + 0.13 * k
        tone(b, R, start, 0.2, f0, "sine", 0.2 - 0.05 * k, f1, a=0.002, d=0.05, s=0.6, r=0.1)
        noise_burst(b, R, start, 0.05, 0.25, decay=60, lowpass=0.95)


def gun_rail(b):
    tone(b, R, 0.0, 0.22, 380, "saw", 0.08, 1500, a=0.05, d=0.05, s=0.9, r=0.02)
    tone(b, R, 0.0, 0.22, 760, "sine", 0.06, 3000, a=0.05, d=0.05, s=0.9, r=0.02)
    _crack(b, 0.22, 0.95, body=90, bright=0.98, ping=0.8)
    tone(b, R, 0.22, 0.45, 60, "sine", 0.6, 32, a=0.001, d=0.15, s=0.5, r=0.25)
    noise_burst(b, R, 0.24, 0.55, 0.35, decay=6, lowpass=0.06)


def gun_execute(b):
    for k in range(3):
        noise_burst(b, R, 0.07 * k, 0.02, 0.22, decay=120, lowpass=0.95)
        tone(b, R, 0.07 * k, 0.03, 1800, "sine", 0.1, 1700, a=0.001, d=0.01, s=0.3, r=0.01)
    _crack(b, 0.26, 1.0, body=75, bright=0.97, ping=0.7)
    tone(b, R, 0.26, 0.55, 48, "sine", 0.7, 28, a=0.001, d=0.2, s=0.5, r=0.3)
    noise_burst(b, R, 0.28, 0.6, 0.32, decay=5, lowpass=0.05)


def gun_rain(b):
    random.seed(77)
    for k in range(11):
        t = 0.04 * k + random.uniform(0.0, 0.03)
        _crack(b, t, 0.32 + 0.12 * random.random(), body=170, bright=0.8, ping=0.0)
    noise_burst(b, R, 0.0, 0.6, 0.12, decay=4, lowpass=0.08)


def gun_volley(b):
    random.seed(99)
    for k in range(14):
        t = 0.025 * k + random.uniform(0.0, 0.02)
        _crack(b, t, 0.28 + 0.08 * random.random(), body=160, bright=0.85, ping=0.0)
    _crack(b, 0.4, 0.9, body=70, bright=0.97, ping=0.6)
    tone(b, R, 0.4, 0.5, 52, "sine", 0.55, 30, a=0.001, d=0.18, s=0.5, r=0.25)
    noise_burst(b, R, 0.42, 0.5, 0.3, decay=5, lowpass=0.05)


def gun_reload(b):
    for k in range(6):
        noise_burst(b, R, 0.035 * k, 0.012, 0.3, decay=200, lowpass=0.9)
        metal(b, 0.035 * k, 2600 + 80 * k, 0.05, decay=0.05)
    noise_burst(b, R, 0.28, 0.03, 0.55, decay=90, lowpass=0.9)
    metal(b, 0.28, 1700, 0.18, decay=0.12)
    tone(b, R, 0.3, 0.3, 1200, "sine", 0.08, 1400, a=0.01, d=0.05, s=0.5, r=0.2)


def khim(b, start, freq, vol, decay=0.55):
    """A hammered string: bright partials that die fast over a long fundamental."""
    for ratio, amp, d in ((1.0, 1.0, 1.0), (2.003, 0.5, 0.6), (3.01, 0.28, 0.4), (5.03, 0.12, 0.22)):
        tone(b, R, start, decay * d, freq * ratio, "sine", vol * amp, a=0.002, d=decay * d * 0.35, s=0.35, r=decay * d * 0.6)
    noise_burst(b, R, start, 0.012, vol * 0.5, decay=220, lowpass=0.7)


def flutter(b, start, dur, vol, rate=26, lowpass=0.35):
    """Paper or petals beating the air."""
    n = int(dur * rate)
    for k in range(n):
        f = k / max(n - 1, 1)
        noise_burst(b, R, start + dur * f, 0.8 / rate, vol * math.sin(math.pi * (0.15 + 0.85 * f)), decay=rate * 2.2, lowpass=lowpass)


def parasol_petal(b):
    khim(b, 0.0, note_freq("A5"), 0.4, 0.42)
    khim(b, 0.035, note_freq("E6"), 0.2, 0.3)
    flutter(b, 0.0, 0.26, 0.42, rate=32)


def parasol_rainbow(b):
    for k, n in enumerate(("D5", "E5", "F#5", "A5", "B5", "D6", "F#6")):
        khim(b, 0.035 * k, note_freq(n), 0.24 + 0.015 * k, 0.5)
    noise_burst(b, R, 0.0, 0.3, 0.16, decay=9, lowpass=0.6)
    tone(b, R, 0.24, 0.5, note_freq("D7"), "sine", 0.09, a=0.005, d=0.12, s=0.5, r=0.3, vibrato=0.006)


def parasol_open(b):
    noise_burst(b, R, 0.0, 0.07, 0.75, decay=48, lowpass=0.55)
    tone(b, R, 0.0, 0.12, 210, "sine", 0.45, 90, a=0.001, d=0.05, s=0.3, r=0.06)
    flutter(b, 0.05, 0.16, 0.3, rate=40, lowpass=0.3)
    khim(b, 0.08, note_freq("A5"), 0.3, 0.7)
    khim(b, 0.18, note_freq("D6"), 0.28, 0.72)
    tone(b, R, 0.12, 0.7, note_freq("D5"), "sine", 0.1, a=0.08, d=0.2, s=0.6, r=0.35, vibrato=0.004)


def parasol_spin(b):
    for k in range(18):
        f = k / 17.0
        noise_burst(b, R, 0.72 * f ** 1.12, 0.05, 0.5 * math.sin(math.pi * (0.12 + 0.86 * f)) + 0.06, decay=46, lowpass=0.22 + 0.3 * math.sin(math.pi * f))
    tone(b, R, 0.0, 0.75, 170, "sine", 0.14, 300, a=0.1, d=0.2, s=0.7, r=0.3, vibrato=0.05)
    for t, n in ((0.06, "D6"), (0.2, "F#6"), (0.34, "A6")):
        khim(b, t, note_freq(n), 0.13, 0.36)


def parasol_rain(b):
    random.seed(77)
    noise_burst(b, R, 0.0, 0.86, 0.34, decay=2.4, lowpass=0.5)
    scale = ("A5", "B5", "D6", "E6", "F#6", "A6")
    for k in range(15):
        t = 0.64 * k / 15.0 + random.uniform(0.0, 0.03)
        noise_burst(b, R, t, 0.02, 0.6, decay=150, lowpass=0.4)
        if k % 2 == 0:
            khim(b, t, note_freq(random.choice(scale)), 0.3, 0.2)


def parasol_dance(b):
    for t, n, v in ((0.0, "D5", 0.36), (0.13, "A5", 0.2), (0.24, "D6", 0.22), (0.36, "E5", 0.34), (0.48, "B5", 0.2), (0.56, "F#6", 0.26)):
        khim(b, t, note_freq(n), v, 0.32)
    tone(b, R, 0.0, 0.86, note_freq("D4"), "sine", 0.13, a=0.05, d=0.2, s=0.6, r=0.35)


def parasol_beam(b):
    for k, n in enumerate(("D4", "A4", "D5", "F#5", "A5")):
        tone(b, R, 0.025 * k, 0.88 - 0.025 * k, note_freq(n), "sine", 0.2 - 0.02 * k, a=0.06, d=0.15, s=0.75, r=0.3, vibrato=0.004)
        tone(b, R, 0.025 * k, 0.88 - 0.025 * k, note_freq(n) * 1.004, "sine", 0.12, a=0.09, d=0.15, s=0.75, r=0.3)
    noise_burst(b, R, 0.0, 0.8, 0.16, decay=3.2, lowpass=0.75)
    khim(b, 0.0, note_freq("D6"), 0.26, 0.6)


def parasol_drop(b):
    tone(b, R, 0.0, 0.12, 620, "sine", 0.16, 200, a=0.02, d=0.04, s=0.7, r=0.04)
    noise_burst(b, R, 0.08, 0.12, 0.8, decay=26, lowpass=0.3)
    tone(b, R, 0.09, 0.45, 110, "sine", 0.85, 42, a=0.001, d=0.14, s=0.5, r=0.25)
    metal(b, 0.1, note_freq("D5"), 0.2, decay=0.78, partials=((1.0, 1.0), (2.0, 0.55), (2.76, 0.4), (4.1, 0.18)))
    flutter(b, 0.2, 0.5, 0.22, rate=22, lowpass=0.3)

def glass(b, start, freq, vol, decay):
    """A struck wine glass: a pure note with a high, quick shimmer over it."""
    for ratio, amp, d in ((1.0, 1.0, 1.0), (2.76, 0.32, 0.55), (5.4, 0.16, 0.3), (1.004, 0.5, 0.9)):
        tone(b, R, start, decay * d, freq * ratio, "sine", vol * amp, a=0.002, d=decay * d * 0.3, s=0.45, r=decay * d * 0.62)


def glass_note(b):
    glass(b, 0.0, note_freq("A5"), 0.42, 0.8)
    glass(b, 0.0, note_freq("E6"), 0.16, 0.6)
    noise_burst(b, R, 0.0, 0.02, 0.2, decay=160, lowpass=0.9)


def glass_click(b):
    noise_burst(b, R, 0.0, 0.05, 0.5, decay=70, lowpass=0.3)
    noise_burst(b, R, 0.045, 0.02, 1.0, decay=260, lowpass=0.95)
    tone(b, R, 0.045, 0.07, 1500, "sine", 0.5, 900, a=0.001, d=0.02, s=0.3, r=0.04)
    tone(b, R, 0.05, 0.12, 190, "sine", 0.6, 100, a=0.001, d=0.04, s=0.3, r=0.07)
    glass(b, 0.055, note_freq("E7"), 0.1, 0.32)


def glass_shatter(b):
    noise_burst(b, R, 0.0, 0.16, 1.0, decay=24, lowpass=0.95)
    tone(b, R, 0.0, 0.34, 130, "sine", 0.7, 48, a=0.001, d=0.1, s=0.5, r=0.2)
    rng = random.Random(31)
    for k in range(26):
        at = 0.64 * (k / 26.0) ** 1.7 + rng.uniform(0.0, 0.03)
        fall = 1.0 - 0.75 * at / 0.7
        glass(b, at, rng.uniform(1500.0, 5200.0), 0.2 * fall, rng.uniform(0.08, 0.26))
        noise_burst(b, R, at, 0.02, 0.32 * fall, decay=200, lowpass=0.95)


def beam_gather(b):
    for k, n in enumerate(["A4", "C#5", "E5", "A5", "C#6", "E6"]):
        tone(b, R, 0.05 * k, 0.42 - 0.03 * k, note_freq(n), "sine", 0.11, a=0.05, d=0.05, s=0.8, r=0.14)
    tone(b, R, 0, 0.5, 180, "sine", 0.24, 620, a=0.2, d=0.05, s=0.8, r=0.08)
    noise_burst(b, R, 0.36, 0.2, 0.34, decay=16, lowpass=0.5)
    tone(b, R, 0.4, 0.22, 110, "sine", 0.42, 62, a=0.002, d=0.08, s=0.5, r=0.12)


HOLD_SECONDS = 0.9


def beam_hold(b):
    """Every partial turns a whole number of times in the loop, so its ends meet."""
    n = int(HOLD_SECONDS * R)
    b.extend([0.0] * n)
    rng = random.Random(77)
    parts = [(110.0, 0.2), (220.0, 0.15), (330.0, 0.075), (440.0, 0.06), (554.4, 0.045), (660.0, 0.04), (880.0, 0.028), (1320.0, 0.014)]
    parts += [(rng.uniform(1600.0, 5200.0), 0.0052) for _ in range(46)]
    for freq, vol in parts:
        turns = max(1, round(freq * HOLD_SECONDS))
        beat = rng.choice([2, 3, 4, 5, 7])
        at, sway = rng.random(), rng.random()
        for i in range(n):
            t = i / n
            b[i] += math.sin(math.tau * (turns * t + at)) * vol * (1.0 + 0.32 * math.sin(math.tau * (beat * t + sway)))


def beam_end(b):
    tone(b, R, 0, 0.5, 520, "sine", 0.2, 150, a=0.005, d=0.1, s=0.6, r=0.3)
    noise_burst(b, R, 0, 0.4, 0.2, decay=8, lowpass=0.35)
    for k, n in enumerate(["E6", "C#6", "A5"]):
        tone(b, R, 0.07 * k, 0.4, note_freq(n), "sine", 0.12, a=0.004, d=0.06, s=0.5, r=0.28)


def hawk_cry(b):
    """A hawk's scream: up in a breath, then a long fall, rough with its own rattle."""
    n = int(0.86 * R)
    b.extend([0.0] * n)
    rng = random.Random(31)
    phase, air = 0.0, 0.0
    for i in range(n):
        t = i / n
        freq = 1750 + 1500 * min(t / 0.09, 1.0) - 1050 * max(t - 0.12, 0.0) ** 1.2
        phase += freq * (1.0 + 0.012 * math.sin(math.tau * 31 * t)) / R
        air += 0.55 * (rng.uniform(-1, 1) - air)
        loud = min(t / 0.03, 1.0) * (1.0 - max(t - 0.55, 0.0) / 0.45) ** 1.6
        rattle = 0.72 + 0.28 * math.sin(math.tau * 74 * t)
        voice = math.sin(math.tau * phase) + 0.42 * math.sin(math.tau * phase * 2) + 0.2 * math.sin(math.tau * phase * 3)
        b[i] += loud * rattle * (0.27 * voice + 0.16 * air * math.sin(math.tau * phase))


def wing_flock(b):
    rng = random.Random(40)
    for k in range(22):                                            # wing beats, thinning out
        start = 0.62 * (k / 22.0) ** 1.3 + rng.uniform(0.0, 0.02)
        noise_burst(b, R, start, 0.09, 0.42 * (1.0 - 0.6 * k / 22.0), decay=34, lowpass=rng.uniform(0.12, 0.34))
    noise_burst(b, R, 0.0, 0.5, 0.3, decay=6, lowpass=0.12)
    tone(b, R, 0.0, 0.3, 420, "sine", 0.12, 980, a=0.01, d=0.08, s=0.5, r=0.14)


# Loops are written without the closing fade the others get.
LOOPS = ("beam_hold",)

SOUNDS = {
    "shield_bash": shield_bash, "shield_quake": shield_quake, "shield_taunt": shield_taunt,
    "shield_throw": shield_throw, "shield_holy": shield_holy, "fairy_heal": fairy_heal,
    "fairy_twirl": fairy_twirl, "star_charge": star_charge, "star_release": star_release, "star_beat": star_beat,
    "blade_swish": blade_swish, "blade_throw": blade_throw, "shadow_vanish": shadow_vanish, "venom_hiss": venom_hiss,
    "shadow_dark": shadow_dark,
    "lute_strum": lute_strum, "song_rise": song_rise, "song_discord": song_discord, "drum_boom": drum_boom,
    "harp_string": harp_string, "harp_chord": harp_chord,
    "gun_shot": gun_shot, "gun_burst": gun_burst, "gun_ricochet": gun_ricochet, "gun_rail": gun_rail,
    "gun_execute": gun_execute, "gun_rain": gun_rain, "gun_volley": gun_volley, "gun_reload": gun_reload,
    "parasol_petal": parasol_petal, "parasol_rainbow": parasol_rainbow, "parasol_open": parasol_open,
    "parasol_spin": parasol_spin, "parasol_rain": parasol_rain, "parasol_dance": parasol_dance,
    "parasol_beam": parasol_beam, "parasol_drop": parasol_drop,
    "hawk_cry": hawk_cry, "wing_flock": wing_flock,
    "glass_note": glass_note, "glass_click": glass_click, "glass_shatter": glass_shatter,
    "beam_gather": beam_gather, "beam_hold": beam_hold, "beam_end": beam_end,
}


if __name__ == "__main__":
    random.seed(4242)
    os.makedirs(gpa.SFX_DIR, exist_ok=True)
    for name, builder in SOUNDS.items():
        if len(sys.argv) > 1 and name not in sys.argv[1:]:
            continue
        if name in LOOPS:
            loop = []
            builder(loop)
            gpa.write_wav(os.path.join(gpa.SFX_DIR, name + ".wav"), loop, R)
        else:
            sfx(name, builder)
        path = os.path.join(gpa.SFX_DIR, name + ".wav")
        size = os.path.getsize(path)
        assert size <= MAX_BYTES, "%s is %d bytes" % (name, size)
        print("%-14s %5.1f KB" % (name, size / 1024.0))
