#!/usr/bin/env python3
"""Author the umbrella caster's skill medallions (data/skill_lines/parasol.gd, its star
skills, the two Ascension ones and the Chatur skill) in the frame and hand of
tools/make_skill_icons.py: painted umbrellas, petals, blossoms, the tiered chatr and the
rainbow drawn here. Standard-library only; writes assets/icons/skills/<id>.svg.

Usage: python3 tools/make_parasol_icons.py [OUT_DIR]
"""
from math import sin, cos, pi
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_skill_icons as m
from make_skill_icons import group, path, ellipse, line, star, rays, ring, o

INK = "#151c35"
RED = ("#ff5c6c", "#c4203e")
PINK = ("#ffa6c2", "#ec5c8a")
SKY = ("#6cc6ff", "#2a68d8")
VIOLET = ("#bc94ff", "#6c40cc")
GOLD = ("#ffd566", "#ee8a2a")
JADE = ("#7ceab4", "#1c9468")
WHITE = ("#ffffff", "#ffc8da")
RAINBOW = ["#f5465c", "#ff9440", "#ffdb5c", "#76e090", "#6cd0ff", "#9e80ff", "#ff90c8"]
NINE = ["#f04658", "#ff8538", "#ffc740", "#74cc5c", "#2ebcae", "#48a8fa", "#6c6cf2", "#ae62f2", "#ff7ab8"]

m.PALETTES.update({
    "par_red": ("3a0c22", "8c1c40", "f0485a", "ffe2cc"),
    "par_pink": ("4a1636", "a83a6c", "ff9ab8", "fff2f6"),
    "par_sky": ("0e2450", "2a64b0", "7ad8ff", "f2fcff"),
    "par_violet": ("22104e", "5c36ae", "b48aff", "fff0fc"),
    "par_gold": ("40163a", "a84a50", "ffd878", "fffbe8"),
    "par_teal": ("0a2a44", "1c7c8c", "6af0d8", "f0fff8"),
    "par_jade": ("06302c", "177a5c", "5ae8a8", "f0fff8"),
    "par_dawn": ("3a1050", "b0407c", "ffb07a", "fff6e0"),
    "par_glass": ("0c1440", "2c3ca0", "8ad8ff", "f4fbff"),
})


def flat(d, fill, width=3.0, stroke=INK):
    return path(d, fill, stroke, width)


def flower(x=0, y=0, r=14, petal="#fff2f6", heart="#ffd25a", turn=0, n=5, edge=INK, width=1.6):
    """A five-petal flower seen from the front."""
    out = ""
    for k in range(n):
        out += group(flat(f"M0 0 C{-.62*r:.1f} {-.3*r:.1f} {-.5*r:.1f} {-r:.1f} {-.1*r:.1f} {-r:.1f} L0 {-.86*r:.1f} L{.1*r:.1f} {-r:.1f} C{.5*r:.1f} {-r:.1f} {.62*r:.1f} {-.3*r:.1f} 0 0Z", petal, width, edge), rotate=360 / n * k)
    return group(out + f'<circle r="{.24*r:.1f}" fill="{heart}"/>', x, y, 1, turn)


def peony(r=50, tones=("#c4203e", "#f0485a", "#ff86a4", "#ffc6d6")):
    """The great blossom: four rings of petals, the outer darkest."""
    out = ""
    for i, tone in enumerate(tones):
        s = 1 - .23 * i
        out += flower(0, 0, r * s, tone, "#ffd25a", 22 * i, 8 - i, INK, 2.6 - .4 * i)
    return out


def petal(x=0, y=0, s=1.0, a=0, tone="#ff9ab8", tip="#ffe6ee"):
    body = flat("M0 24 C-17 12 -16 -14 -4 -24 L0 -18 L4 -24 C16 -14 17 12 0 24Z", tone, 2.6)
    return group(body + path("M0 16 C-8 6 -8 -8 -3 -15 L1 -11 C-2 -2 -1 8 0 16Z", tip, "none", 0), x, y, s, a)


def umbrella(x=0, y=0, s=1.0, a=0, tones=RED, bloom="#fff2f6", handle=True, opacity=1):
    """An open umbrella from the side, 140 across: scalloped hem, ribs, painted flowers."""
    c1, c2 = tones
    dome = "M-70 14 C-66 -40 -30 -60 0 -60 C30 -60 66 -40 70 14 Q56 2 42 14 Q28 2 14 14 Q0 2 -14 14 Q-28 2 -42 14 Q-56 2 -70 14Z"
    body = ""
    if handle:
        body += path("M0 -8 L0 66 Q0 80 13 80 Q23 80 23 70", "none", INK, 12) + path("M0 -8 L0 66 Q0 80 13 80 Q23 80 23 70", "none", "#ecb868", 6)
        body += path("M-46 16 L0 26 L46 16", "none", "#8a5a34", 3)
    body += flat(dome, c1, 4)
    # Every other panel in the deeper paper.
    body += path("M-42 14 C-40 -22 -22 -50 0 -60 C-10 -42 -14 -14 -14 14 Q-28 2 -42 14Z", c2, "none", 0)
    body += path("M42 14 C40 -22 22 -50 0 -60 C10 -42 14 -14 14 14 Q28 2 42 14Z", c2, "none", 0)
    body += path("M-70 14 Q-56 2 -42 14 Q-28 2 -14 14 Q0 2 14 14 Q28 2 42 14 Q56 2 70 14", "none", "#ffd878", 5)
    body += path("M-42 12 C-40 -22 -22 -50 0 -60 M42 12 C40 -22 22 -50 0 -60 M-14 12 C-14 -14 -10 -42 0 -60 M14 12 C14 -14 10 -42 0 -60", "none", INK, 1.8)
    body += flower(0, -12, 13, bloom, turn=0) + flower(-37, -10, 11, bloom, turn=-20) + flower(37, -10, 11, bloom, turn=20)
    body += path("M-54 -22 C-44 -42 -28 -52 -12 -55", "none", "#ffffff", 3.5, 'opacity=".55"')
    body += ellipse(0, -61, 9, 5, "#ffd878", INK, 2.5) + flat("M0 -84 L6 -73 L0 -63 L-6 -73Z", "#a8f0ff", 2.5)
    return group(body, x, y, s, a, opacity)


def rosette(x=0, y=0, s=1.0, a=0, tones=RED, bloom="#fff2f6", n=8, flowers=True):
    """An open umbrella from above, 130 across."""
    c1, c2 = tones
    R = 65
    out = ""
    for k in range(n):
        a0, a1, am = 2 * pi * k / n, 2 * pi * (k + 1) / n, 2 * pi * (k + .5) / n
        p0 = (R * sin(a0), -R * cos(a0))
        p1 = (R * sin(a1), -R * cos(a1))
        pm = (R * .86 * sin(am), -R * .86 * cos(am))
        out += flat(f"M0 0 L{p0[0]:.1f} {p0[1]:.1f} Q{pm[0]:.1f} {pm[1]:.1f} {p1[0]:.1f} {p1[1]:.1f}Z", c1 if k % 2 == 0 else c2, 2)
        out += path(f"M{p0[0]:.1f} {p0[1]:.1f} Q{pm[0]:.1f} {pm[1]:.1f} {p1[0]:.1f} {p1[1]:.1f}", "none", "#ffd878", 4.5)
        out += f'<circle cx="{p0[0]:.1f}" cy="{p0[1]:.1f}" r="4" fill="#ffd878" stroke="{INK}" stroke-width="1.5"/>'
        if flowers and k % 2 == 0:
            out += flower(R * .55 * sin(am), -R * .55 * cos(am), 12.5, bloom, turn=360 * (k + .5) / n)
    out += ellipse(0, 0, 11, fill="#ffd878", width=2.5) + ellipse(0, 0, 5, fill="#a8f0ff", stroke="none")
    return group(out, x, y, s, a)


def shut(x=0, y=0, s=1.0, a=0, tones=RED):
    """The umbrella closed: a lance with a jewelled point (up)."""
    c1, c2 = tones
    body = path("M0 30 L0 76 Q0 88 10 88", "none", INK, 11) + path("M0 30 L0 76 Q0 88 10 88", "none", "#ecb868", 5.5)
    body += flat("M0 -66 C-12 -40 -20 -4 -17 34 L-8 26 L0 36 L8 26 L17 34 C20 -4 12 -40 0 -66Z", c1, 3.5)
    body += path("M0 -64 C-5 -36 -8 -6 -8 26 L0 36 L8 26 C8 -6 5 -36 0 -64Z", c2, "none", 0)
    body += path("M-17 34 L-8 26 L0 36 L8 26 L17 34", "none", "#ffd878", 4) + path("M-15 4 Q0 12 15 4", "none", "#ffd878", 4)
    body += flat("M0 -92 L7 -74 L0 -62 L-7 -74Z", "#a8f0ff", 2.5)
    return group(body, x, y, s, a)


def chatr(x=0, y=0, s=1.0, tiers=9, tones=("#ff9ec2", "#8cd0ff"), gold="#ffd25a", wide=50, tall=136):
    """A tiered ceremonial umbrella: a stack of flat round roofs, each with its own straight
    hanging valance and tassels, the staff seen between them."""
    body = path("M0 -70 L0 92", "none", INK, 10) + path("M0 -70 L0 92", "none", gold, 5.5)
    step = tall / tiers
    for k in range(tiers):
        f = k / max(tiers - 1, 1)
        w = wide * (1 - f ** 1.5) + 20 * f ** 1.5
        y0 = 50 - step * k
        roof, skirt = step * .34, step * .42
        c = tones[k % 2]
        body += flat(f"M{-w:.1f} {y0:.1f} Q{-w*.55:.1f} {y0-roof*1.5:.1f} 0 {y0-roof*1.7:.1f} Q{w*.55:.1f} {y0-roof*1.5:.1f} {w:.1f} {y0:.1f} L{w:.1f} {y0+skirt:.1f} L{-w:.1f} {y0+skirt:.1f}Z", c, 2.4)
        body += path(f"M{-w+1.5:.1f} {y0+.4:.1f} L{w-1.5:.1f} {y0+.4:.1f}", "none", gold, max(2.2, step * .16))
        n = max(2, round(w / 9))
        body += "".join(path(f"M{-w + 2*w*i/n:.1f} {y0+skirt:.1f} l0 {step*.2:.1f}", "none", gold, 3) for i in range(n + 1))
    top = 50 - step * (tiers - 1) - step * .5
    body += flat(f"M0 {top-26:.1f} L6 {top-6:.1f} L0 {top+2:.1f} L-6 {top-6:.1f}Z", gold, 2.4)
    return group(body, x, y, s)


def rainbow(r=70, w=7, x=0, y=0, a=0, s=1, sweep=180, opacity=1, colors=None):
    colors = colors or RAINBOW
    out = ""
    for i, c in enumerate(colors):
        q = r - w * i
        t = pi * sweep / 180
        out += path(f"M{-q:.1f} 0 A{q:.1f} {q:.1f} 0 {1 if sweep > 180 else 0} 1 {-q*cos(t):.1f} {-q*sin(t):.1f}", "none", c, w + .8, 'stroke-linecap="butt"').replace('stroke-linecap="round" ', '')
    return group(out, x, y, s, a, opacity)


def ribbon(d, w=6, colors=None, dx=0, dy=1):
    colors = colors or RAINBOW
    out = ""
    for i, c in enumerate(colors):
        k = (i - (len(colors) - 1) / 2) * w
        out += f'<g transform="translate({dx*k:.1f} {dy*k:.1f})">' + path(d, "none", c, w + .8) + '</g>'
    return out


def beam(length, w0, w1, colors):
    """A straight widening beam along +x."""
    n = len(colors)
    out = flat(f"M0 {-w0} L{length} {-w1} L{length} {w1} L0 {w0}Z", "#ffffff", 3)
    for i, c in enumerate(colors):
        a0, a1 = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
        out += path(f"M0 {a0*w0:.1f} L{length} {a0*w1:.1f} L{length} {a1*w1:.1f} L0 {a1*w0:.1f}Z", c, "none", 0)
    return out + path(f"M0 {-w0*.22:.1f} L{length} {-w1*.16:.1f} L{length} {w1*.16:.1f} L0 {w0*.22:.1f}Z", "#ffffff", "none", 0, 'opacity=".85"')


def drops(spots, s=.3, tone="#8ad8ff"):
    return "".join(group(flat("M0 -34 Q20 0 16 14 Q10 28 0 28 Q-10 28 -16 14 Q-20 0 0 -34Z", tone, 5) + path("M-6 8 Q-6 18 2 20", "none", "#ffffff", 5), x, y, s, 12) for x, y in spots)


def petals(spots, tones=("#ff9ab8", "#ffd6e2", "#f0586e")):
    return "".join(petal(x, y, s, a, tones[i % len(tones)]) for i, (x, y, s, a) in enumerate(spots))


def orbit(n, r, draw, start=0.0):
    return "".join(draw(k, r * sin(start + 2 * pi * k / n), -r * cos(start + 2 * pi * k / n), 360 * k / n) for k in range(n))


def cloud(x, y, s, tone="#ffffff"):
    return group(flat("M-52 20 Q-74 20 -72 0 Q-70 -18 -48 -18 Q-42 -42 -16 -40 Q4 -58 26 -36 Q52 -40 56 -14 Q76 -10 72 8 Q70 22 50 20Z", tone, 4) + path("M-40 -8 Q-34 -26 -16 -26", "none", "#cfe0ff", 5), x, y, s)


SWIRL = "".join(group(path("M0 -78 C44 -78 72 -46 70 -8", "none", c, 9, 'opacity=".95"') + path("M0 -78 C44 -78 72 -46 70 -8", "none", "#ffffff", 3), rotate=r) for r, c in ((0, "#ff86ac"), (120, "#ffd25a"), (240, "#ff86ac")))
SPLASH = "".join(ellipse(0, 66, rx, rx * .24, "none", "#a8e4ff", 4) for rx in (26, 50, 74))
FLAKE = "".join(group(path("M0 0 L0 -88 M0 -58 L-18 -76 M0 -58 L18 -76 M0 -36 L-14 -50 M0 -36 L14 -50", "none", INK, 11) + path("M0 0 L0 -88 M0 -58 L-18 -76 M0 -58 L18 -76 M0 -36 L-14 -50 M0 -36 L14 -50", "none", "#d8f4ff", 6), rotate=60 * k) for k in range(6))
BEAM = ["#ff6a86", "#ffa65a", "#ffe27a", "#8aeaa4", "#7ad4ff", "#ac8cff"]
AURORA = ["#5affc8", "#6ae0ff", "#8aa0ff", "#c48aff", "#ff8ad0"]

RECIPES = {
    # Line 1: the blossom shot, the rainbow arrow, the great blossom on its lance.
    "petal_bolt": ("par_pink", petals([(-52, 48, .95, 48), (-20, 60, .7, 65), (-62, 12, .7, 30), (-34, 22, .8, 45)]) + flower(24, -22, 50, "#ff86ac", "#ffd25a", 14, width=3.5) + flower(24, -22, 27, "#ffd6e2", "#ffd25a", 50, width=2.4)),
    "rainbow_bolt": ("par_sky", group(ribbon("M-6 34 Q-2 66 0 108", 7.5, None, 1, 0), rotate=48) + shut(18, -20, .98, 48)),
    "celestial_petal": ("par_red", group(flat("M0 -106 L15 -70 L6 -62 L6 96 L-6 96 L-6 -62 L-15 -70Z", "#ffe08a", 3.5) + path("M0 -100 L0 90", "none", "#ffffff", 3), rotate=42) + peony(64) + star(58, -60, 15)),
    # Line 2: the umbrella, its silk curtains, the nine tiers.
    "umbrella_shade": ("par_sky", umbrella(0, -8, 1.12, 0, RED, handle=False) + path("M0 4 L0 40", "none", INK, 11) + path("M0 4 L0 40", "none", "#ecb868", 6) + o("shield", 0, 44, .5)),
    "silken_canopy": ("par_violet", flat("M-66 -8 C-76 30 -62 56 -76 84 L-34 84 C-44 52 -28 26 -34 -8Z", "#ff9ed2", 3.5) + flat("M66 -8 C76 30 62 56 76 84 L34 84 C44 52 28 26 34 -8Z", "#ff9ed2", 3.5) + path("M-58 0 C-66 34 -52 56 -62 82 M-46 0 C-52 30 -40 54 -48 82 M58 0 C66 34 52 56 62 82 M46 0 C52 30 40 54 48 82", "none", "#ffe0f2", 4) + line("M-78 84 L-32 84 M32 84 L78 84", "#ffd878", 7) + umbrella(0, -22, 1.12, 0, VIOLET, handle=False) + star(0, 48, 18)),
    "heavenly_canopy": ("par_gold", rays(18) + flower(-62, 52, 17, "#ff9ab8", width=2.4) + flower(62, 52, 17, "#ff9ab8", width=2.4) + chatr(0, 2, 1.0)),
    # Line 3: the spin, the storm, the vortex.
    "petal_whirl": ("par_pink", SWIRL + rosette(0, 0, .82, 12, RED) + petals([(62, 46, .5, 120), (-70, 24, .5, 200), (4, -86, .5, 80)])),
    "blossom_tempest": ("par_red", "".join(ellipse(dx, y, rx, rx * .27, "none", c, 11) + ellipse(dx, y, rx, rx * .27, "none", "#ffe2ea", 3) for dx, y, rx, c in ((2, -58, 70, "#ff6a86"), (-6, -26, 54, "#f0384e"), (6, 4, 40, "#ff86a4"), (-3, 32, 27, "#f0384e"), (2, 56, 15, "#ff86a4"))) + petals([(-60, -36, .8, 60), (52, -20, .85, 140), (-34, 16, .7, 100), (34, 34, .65, 30), (8, -78, .75, 100), (-22, 60, .5, 40)], ("#ffc2d2", "#ff9ab8", "#fff0f4"))),
    "hundred_blossom_vortex": ("par_violet", "".join(group(ribbon("M0 -20 C38 -30 70 -6 72 40", 5, RAINBOW[::2]), rotate=r) for r in (0, 90, 180, 270)) + orbit(8, 72, lambda k, x, y, a: flower(x, y, 19, NINE[k], turn=a, width=2)) + orbit(6, 38, lambda k, x, y, a: flower(x, y, 15, ("#ffd6e2", "#d8c4ff")[k % 2], turn=a, width=1.8)) + flower(0, 0, 25, "#ff86ac", turn=10, width=2.5)),
    # Line 4: one flies home, two cross, nine fan out.
    "flying_parasol": ("par_red", path("M-62 48 C-20 92 76 70 78 6", "none", "#ffd25a", 9) + path("M-62 48 C-20 92 76 70 78 6", "none", "#fff6d8", 3) + flat("M78 -20 L95 14 L61 12Z", "#ffd25a", 3) + umbrella(-6, -14, .96, -24, RED)),
    "twin_parasols": ("par_sky", path("M-86 66 C-40 40 -10 0 30 -8", "none", "#ff8aa0", 8) + path("M86 66 C40 40 10 0 -30 -8", "none", "#a8e0ff", 8) + umbrella(-40, -14, .74, -26, SKY, "#ffeaf4") + umbrella(40, 6, .74, 26, RED)),
    "nine_parasols": ("par_gold", "".join(rosette(68 * sin(a := -pi * .72 + 2 * pi * .72 * k / 8), 14 - 72 * cos(a), .33, 0, (NINE[k], "#fff2e0"), flowers=False) for k in range(9)) + umbrella(0, 26, .72, 0, GOLD, "#ffffff")),
    # Line 5: the rains.
    "petal_rain": ("par_pink", umbrella(0, -34, .92, 0, PINK, "#ffffff", handle=False) + petals([(-46, 14, .62, 20), (-14, 22, .72, -15), (22, 12, .62, 30), (50, 26, .6, -20), (-34, 58, .72, 40), (6, 62, .62, 10), (38, 66, .7, -35)], ("#ffc2d4", "#fff0f5", "#ff86a4"))),
    "star_petal_rain": ("par_violet", umbrella(0, -40, .92, 0, VIOLET, "#fff0b0", handle=False) + "".join(path(f"M{x-20} {y-34} L{x} {y}", "none", "#ffe9a0", 6) + star(x, y, s) for x, y, s in ((-34, 20, 26), (22, 34, 32), (62, 6, 20), (-12, 72, 20))) + petals([(-60, 48, .5, 30), (56, 58, .5, -30), (0, 4, .42, 10)], ("#ff9ab8", "#ffd6e2"))),
    # Line 6: the dances.
    "rain_dance": ("par_sky", SPLASH + umbrella(4, -6, .92, 20, SKY, "#ffffff") + drops([(-66, -34), (-50, 10), (-74, 40), (70, 30), (-30, -66), (48, 58)], .36)),
    "rainbow_waltz": ("par_pink", "".join(group(ribbon("M0 -82 C46 -84 84 -50 80 -4 C76 28 52 32 42 18", 4.2, RAINBOW[::2] + ["#b48aff"], .45, .8), rotate=r) for r in (0, 180)) + umbrella(0, 0, .74, 16, PINK, "#ffffff") + star(-52, -52, 15) + star(54, 54, 13)),
    "sky_dancer": ("par_dawn", ellipse(0, -14, 52, 52, "#ffe48a", "none", 0) + group(rays(14), 0, -14, .95, 0, .7) + rainbow(86, 6, 0, 34) + umbrella(0, 2, .74, 0, GOLD, "#ffffff") + cloud(-40, 62, .62) + cloud(42, 66, .66)),
    # The beams.
    "prism_ray": ("par_sky", group(beam(150, 20, 26, BEAM), -34, 0) + '<g transform="translate(-44 0) scale(.42 1)">' + rosette(0, 0, 1, 0, RED) + '</g>' + star(66, -44, 14) + star(74, 44, 11)),
    "aurora_ray": ("par_teal", group(beam(190, 32, 74, AURORA), -48, 44, 1, -40) + rosette(-42, 40, .95, 12, VIOLET, "#fff0b0") + star(4, -62, 15) + star(70, 24, 13)),
    # Line 8: the dropped umbrella, the sky of flowers.
    "grand_parasol": ("par_red", o("ground", 0, 56, .92) + line("M-58 -92 L-58 -58 M-28 -98 L-28 -80 M28 -98 L28 -80 M58 -92 L58 -58", "#ffd878", 6) + umbrella(0, 22, 1.3, 0, RED, handle=False)),
    "blossom_heaven": ("par_gold", rosette(0, 2, 1.62, 22.5, PINK, "#ffffff") + flower(0, 2, 34, "#ff6a8a", "#ffd25a", 0, width=3) + petals([(-70, 58, .5, 40), (70, 56, .5, -40), (0, 82, .5, 0)], ("#ffffff",))),
    # Star skills.
    "petal_blizzard": ("par_pink", FLAKE + petals([(-52, -46, .8, 40), (52, -44, .85, 130), (-60, 34, .8, 110), (58, 40, .8, 20), (0, 76, .65, 90), (0, -80, .6, 80)], ("#ffffff", "#ffb8cc")) + flower(0, 0, 25, "#ff9ab8", turn=0, width=2.5)),
    "thousand_petal_lance": ("par_red", group("".join(petal((-1) ** k * (4 + 1.7 * k), -42 + 13.5 * k, .74, (-1) ** k * 26, ("#ff6a86", "#ffc2d2", "#f0384e")[k % 3]) for k in range(10)) + flat("M0 -108 L17 -62 L0 -40 L-17 -62Z", "#ffe08a", 3.5) + path("M0 -100 L0 -46", "none", "#ffffff", 4), rotate=45) + star(-54, -44, 14) + star(52, 50, 12)),
    "jade_canopy": ("par_jade", ring(1.08, 0) + chatr(0, -14, 1.0, 5, ("#8af0c0", "#2fb884"), wide=62) + o("shield", 0, 60, .46)),
    "sky_of_umbrellas": ("par_violet", umbrella(-48, -46, .5, -10, RED) + umbrella(48, -50, .5, 10, GOLD, "#ffffff") + umbrella(-64, 26, .42, -8, SKY) + umbrella(64, 24, .42, 8, JADE, "#ffffff") + umbrella(0, 14, .84, 0, VIOLET, "#fff0b0") + star(0, -72, 14)),
}


def glass_wing(side):
    """Half a butterfly of leaded glass (y down): the fore wing's fan of panes and the hind
    wing with its tail, dark gold between them, a light in every scallop of the margin."""
    lead = "#5a3410"
    out = ""

    def fan(root, inner, outer, cells, tones, rim, lights):
        nonlocal out
        n = len(tones)

        def at(row, f):
            f *= len(row) - 1
            i = min(int(f), len(row) - 2)
            t = f - i
            return (row[i][0] + (row[i + 1][0] - row[i][0]) * t, row[i][1] + (row[i + 1][1] - row[i][1]) * t)

        def p(q):
            return f"{side * q[0]:.1f} {q[1]:.1f}"
        for k in range(n):
            a0, a1, am = k / n, (k + 1) / n, (k + .5) / n
            i0, i1 = at(inner, a0), at(inner, a1)
            o0, o1, om = at(outer, a0), at(outer, a1), at(outer, am)
            m0 = tuple(i0[j] + (o0[j] - i0[j]) * .72 for j in (0, 1))
            m1 = tuple(i1[j] + (o1[j] - i1[j]) * .72 for j in (0, 1))
            out += flat(f"M{p(root)} L{p(i0)} L{p(i1)}Z", cells[k % len(cells)], 2.6, lead)
            out += flat(f"M{p(i0)} L{p(m0)} L{p(m1)} L{p(i1)}Z", tones[k], 2.6, lead)
            dip = tuple(root[j] + (om[j] - root[j]) * .95 for j in (0, 1))
            out += flat(f"M{p(m0)} L{p(o0)} Q{p(dip)} {p(o1)} L{p(m1)}Z", rim if k % 2 == 0 else lights[k // 2 % len(lights)], 2.6, lead)
    fan((5, 2), [(8, 14), (30, 18), (37, 34), (26, 44), (9, 40)], [(52, 6), (78, 22), (70, 52), (50, 62), (46, 94), (34, 62), (12, 56)],
        ["#19c8b4", "#2a8ee8"], ["#2a68f0", "#5a52f0", "#8a34ee", "#b83ad8", "#f03a8c"], "#2430a4", ["#ff9ac8", "#a6f4ff"])
    fan((5, -4), [(20, -44), (40, -46), (50, -26), (42, -8), (30, 0)], [(94, -86), (96, -60), (84, -36), (74, -12), (62, 2)],
        ["#5af0dc", "#19c8b4", "#2a8ee8"], ["#f03a8c", "#d83ab4", "#8a34ee", "#5a52f0", "#2a68f0"], "#2430a4", ["#a6f4ff", "#ff9ac8"])
    out += path(f"M{side * 24} -36 L{side * 70} -66 M{side * 20} -18 L{side * 62} -38", "none", "#ffffff", 4, 'opacity=".5"')
    return out


GLASS_BUTTERFLY = (glass_wing(-1) + glass_wing(1)
                   + path("M-3 -34 C-6 -54 -16 -66 -26 -70 M3 -34 C6 -54 16 -66 26 -70", "none", INK, 5) + path("M-3 -34 C-6 -54 -16 -66 -26 -70 M3 -34 C6 -54 16 -66 26 -70", "none", "#ffd878", 2)
                   + ellipse(0, -30, 7, 8, "#ffd878", INK, 2.5) + ellipse(0, -10, 8, 16, "#4c3ab0", INK, 2.5) + flat("M-7 4 Q0 0 7 4 C7 30 3 50 0 56 C-3 50 -7 30 -7 4Z", "#ffd878", 2.5)
                   + path("M-6 16 L6 16 M-5 28 L5 28 M-4 39 L4 39", "none", "#4c3ab0", 3))
GODDESS = (flat("M0 -30 C-34 -22 -40 20 -54 88 L54 88 C40 20 34 -22 0 -30Z", "#ffe6f0", 3.5) + path("M0 -20 C-10 10 -16 50 -18 86 L18 86 C16 50 10 10 0 -20Z", "#ff9ab8", "none", 0)
           + path("M-22 0 Q0 14 22 0", "none", "#ffd25a", 6) + ellipse(0, -44, 17, 19, "#ffe0cc", width=3) + flat("M-19 -48 C-24 -78 24 -78 19 -48 C10 -60 -10 -60 -19 -48Z", "#5a2440", 3)
           + flat("M-15 -66 L-8 -78 L0 -98 L8 -78 L15 -66Z", "#ffd25a", 2.6))
GOD = {
    "rain_goddess_parasol": ("par_sky", umbrella(0, -36, 1.18, 0, RED, handle=False) + group(GODDESS, 0, 24, .66) + drops([(-62, 20), (62, 18), (-74, 54), (74, 52), (-46, 62), (46, 64)], .34)),
}
ASCEND = {
    "myriad_parasol_heaven": ("par_dawn", "".join(group(beam(86, 5, 15, [c]), x, y, 1, 90 + x * -.28) for x, y, c in ((-56, -22, "#ff8aa0"), (0, -4, "#ffe27a"), (56, -22, "#7ad4ff"))) + umbrella(-58, -20, .48, -14, PINK, "#ffffff") + umbrella(58, -20, .48, 14, SKY, "#ffffff") + umbrella(-30, -62, .4, -6, GOLD, "#ffffff") + umbrella(30, -62, .4, 6, VIOLET, "#ffffff") + umbrella(0, -4, .74, 0, RED)),
    "undying_blossom": ("par_pink", path("M0 40 C-40 0 -94 10 -90 44 C-86 76 -40 76 0 40 C40 4 86 6 90 40 C94 74 40 78 0 40Z", "none", INK, 14) + path("M0 40 C-40 0 -94 10 -90 44 C-86 76 -40 76 0 40 C40 4 86 6 90 40 C94 74 40 78 0 40Z", "none", "#ffd25a", 8) + group(peony(62, ("#ec5c8a", "#ff86ac", "#ffb4cc", "#ffe6ee")), 0, -10)),
}
CHATUR = {
    "chatur_mekhala": ("par_glass", "".join(group(flat("M0 -112 L7 -86 L0 -70 L-7 -86Z", ("#a6f4ff", "#ff9ac8", "#5af0dc", "#b48aff")[k % 4], 2), rotate=30 * k + 15) for k in range(12)) + group(GLASS_BUTTERFLY, 0, 2, .94)),
}


def crowned(svg, light, gems=False):
    """The Ascension frame (tools/make_ascend_icons.py): a white ring and a sunburst; the
    Chatur one adds four gems on the rim."""
    halo = group(rays(32), 128, 124, 1.25, 0, .3) + '<circle cx="128" cy="124" r="100" fill="none" stroke="#ffffff" stroke-width="3" opacity=".6"/>'
    svg = svg.replace('<g clip-path="url(#disc)">', '<g clip-path="url(#disc)">' + halo, 1)
    extra = f'<circle cx="128" cy="128" r="106" fill="none" stroke="#{light}" stroke-width="2" stroke-dasharray="6 5" opacity=".85"/>'
    if gems:
        extra += "".join(group(flat("M0 -13 L10 0 L0 13 L-10 0Z", "#fff2b0", 2.5, "#a86a20"), 128 + 114 * sin(k * pi / 2), 128 - 114 * cos(k * pi / 2)) for k in range(4))
    return svg.replace('</svg>', extra + '</svg>')


def main(out=m.OUT):
    out.mkdir(parents=True, exist_ok=True)
    done = 0
    for table, god, crown_, gems in ((RECIPES, False, False, False), (GOD, True, False, False), (ASCEND, True, True, False), (CHATUR, True, True, True)):
        for skill, (palette, picture) in table.items():
            svg = m.document(palette, picture, god=god)
            if crown_:
                svg = crowned(svg, m.PALETTES[palette][3], gems)
            (out / f"{skill}.svg").write_text(svg)
            done += 1
    print(f"Authored {done} umbrella medallions.")


if __name__ == "__main__":
    main(Path(sys.argv[1])) if len(sys.argv) > 1 else main()
