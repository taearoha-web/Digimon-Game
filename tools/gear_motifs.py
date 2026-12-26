#!/usr/bin/env python3
"""Draws the woven motif of each class's cloth, and of a costume's (assets/textures/gear/<name>.png, 128 px,
white thread on black, tiling, a half-drop repeat; the tile's corner stays blank: cloth
without a weave sits on it).  python3 tools/gear_motifs.py [class ...]"""
"""Draws the woven motif of each class's cloth, and of the costumes that have their own
(assets/textures/gear/<class>.png, 128 px, white thread on black, tiling, a half-drop
repeat; the tile's corner stays blank: cloth without a weave sits on it).
python3 tools/gear_motifs.py [class ...]"""
import math
import sys
from PIL import Image, ImageDraw, ImageFilter

N = 1024
OUT = 128


class Pen:
    """Unit square round a motif's middle, y up."""

    def __init__(self, d, cx, cy, s):
        self.d, self.cx, self.cy, self.s = d, cx, cy, s

    def at(self, x, y):
        return (self.cx + x * self.s, self.cy - y * self.s)

    def poly(self, pts, v=255):
        self.d.polygon([self.at(*p) for p in pts], fill=v)

    def disc(self, x, y, r, v=255):
        a, b = self.at(x, y)
        r *= self.s
        self.d.ellipse([a - r, b - r, a + r, b + r], fill=v)

    def ring(self, x, y, r, w, v=255, a0=0, a1=360):
        a, b = self.at(x, y)
        r *= self.s
        self.d.arc([a - r, b - r, a + r, b + r], a0, a1, fill=v, width=max(1, int(w * self.s)))

    def line(self, pts, w, v=255):
        q = [self.at(*p) for p in pts]
        self.d.line(q, fill=v, width=max(1, int(w * self.s)), joint="curve")
        r = w * self.s * 0.5
        for a, b in (q[0], q[-1]):
            self.d.ellipse([a - r, b - r, a + r, b + r], fill=v)

    def both(self, pts, v=255):
        self.poly(pts, v)
        self.poly([(-x, y) for x, y in pts], v)

    def curl(self, x, y, r, w, turn=1, start=0.0, sweep=1.4, v=255):
        pts = []
        for i in range(40):
            u = i / 39
            a = start + turn * sweep * math.tau * 0.75 * u
            q = r * (1 - 0.72 * u)
            pts.append((x + q * math.cos(a), y + q * math.sin(a)))
        for side in (1, -1):
            self.line([(px * side, py) for px, py in pts], w, v)


def leaf(p, x, y, ang, length, wide, v=255):
    c, s = math.cos(ang), math.sin(ang)
    left, right = [], []
    for i in range(13):
        u = i / 12
        h = wide * math.sin(math.pi * u ** 0.8) * 0.5
        left.append((x + c * length * u - s * h, y + s * length * u + c * h))
        right.append((x + c * length * u + s * h, y + s * length * u - c * h))
    p.poly(left + right[::-1], v)


def petals(p, x, y, n, length, wide, turn=0.0, v=255, inner=0.0):
    for k in range(n):
        a = math.tau * k / n + turn
        leaf(p, x + inner * math.cos(a), y + inner * math.sin(a), a, length, wide, v)


def star(p, x, y, n, r, inner, turn=0.0, v=255):
    p.poly([(x + (r if k % 2 == 0 else r * inner) * math.sin(math.pi * k / n + turn), y + (r if k % 2 == 0 else r * inner) * math.cos(math.pi * k / n + turn)) for k in range(2 * n)], v)


def warrior(p):  # the lion's crown over a flame palmette
    p.both([(0, 0.95), (0.16, 0.5), (0.34, 0.78), (0.4, 0.36), (0.72, 0.56), (0.56, 0.02), (0, 0.02)])
    p.poly([(-0.6, -0.06), (0.6, -0.06), (0.52, -0.22), (-0.52, -0.22)])
    leaf(p, 0, -0.95, math.pi / 2, 0.66, 0.26)
    for s in (1, -1):
        leaf(p, 0, -0.9, math.pi / 2 - s * 0.75, 0.62, 0.2)
        leaf(p, 0, -0.92, math.pi / 2 - s * 1.35, 0.6, 0.16)


def defender(p):  # a tower on a shield
    p.both([(0, 0.92), (0.7, 0.72), (0.66, -0.2), (0, -0.95)])
    p.both([(0, 0.76), (0.56, 0.6), (0.52, -0.16), (0, -0.76)], 0)
    p.both([(0, -0.3), (0.26, -0.3), (0.26, 0.22), (0.36, 0.28), (0.36, 0.5), (0.22, 0.5), (0.22, 0.38), (0.1, 0.38), (0.1, 0.5), (0, 0.5)])
    p.both([(0, -0.3), (0.09, -0.3), (0.09, -0.04), (0, 0.06)], 0)


def lancer(p):  # two dragon wings round a lance
    p.both([(0, 1.0), (0.12, 0.55), (0.05, 0.45), (0.05, -0.95), (0, -1.0)])
    for s in (1, -1):
        for k, (a, l) in enumerate([(1.15, 0.92), (0.75, 0.9), (0.32, 0.78), (-0.15, 0.6)]):
            ang = a if s > 0 else math.pi - a
            leaf(p, s * 0.08, -0.15 - 0.06 * k, ang, l, 0.2)


def archer(p):  # a sprig of leaves
    p.line([(0, -0.95), (0, 0.5)], 0.06)
    leaf(p, 0, 0.3, math.pi / 2, 0.68, 0.3)
    for k, y in enumerate((-0.6, -0.2, 0.2)):
        for s in (1, -1):
            leaf(p, 0, y, math.pi / 2 - s * 0.95, 0.66 - 0.08 * k, 0.24)


def assassin(p):  # crossed crescents and a dagger
    for s in (1, -1):
        for i in range(24):
            u = i / 23
            a = math.radians(lerp(-60, 110, u))
            p.disc(s * (0.1 + 0.62 * math.cos(a)), 0.62 * math.sin(a) - 0.05, 0.1 * math.sin(math.pi * u) + 0.015)
    p.both([(0, 1.0), (0.12, 0.3), (0, -0.2)])
    p.poly([(-0.26, -0.24), (0.26, -0.24), (0.2, -0.34), (-0.2, -0.34)])
    p.line([(0, -0.34), (0, -0.7)], 0.08)
    p.disc(0, -0.82, 0.09)


def gunslinger(p):  # a revolver's cylinder in rope scrolls
    p.disc(0, 0.1, 0.56)
    for k in range(6):
        a = math.tau * k / 6 + math.pi / 6
        p.disc(0.34 * math.cos(a), 0.1 + 0.34 * math.sin(a), 0.125, 0)
    star(p, 0, 0.1, 5, 0.17, 0.45, 0, 0)
    p.curl(0.42, -0.74, 0.3, 0.075, -1, 2.4, 1.2)


def mage(p):  # a compass star with small ones
    star(p, 0, 0, 4, 1.0, 0.16)
    star(p, 0, 0, 4, 0.52, 0.34, math.pi / 4)
    p.ring(0, 0, 0.62, 0.05)
    for s in (1, -1):
        star(p, s * 0.66, 0.66, 4, 0.2, 0.25)
        star(p, s * 0.66, -0.66, 4, 0.14, 0.25)


def summoner(p):  # antlers over a spirit's paw
    for s in (1, -1):
        p.line([(s * 0.1, 0.1), (s * 0.36, 0.42), (s * 0.4, 0.92)], 0.09)
        p.line([(s * 0.36, 0.42), (s * 0.72, 0.62)], 0.075)
        p.line([(s * 0.39, 0.66), (s * 0.66, 0.92)], 0.06)
        p.disc(s * 0.16, -0.22, 0.12)
        p.disc(s * 0.4, -0.36, 0.11)
    p.poly([(0.26 * math.cos(t / 20 * math.tau) * (1.1 if t < 10 else 1.35), -0.62 + 0.24 * math.sin(t / 20 * math.tau)) for t in range(20)])


def lunar(p):  # a crescent holding a star, its phases beside it
    p.disc(0, 0, 0.72)
    p.disc(0.2, 0.14, 0.58, 0)
    star(p, 0.22, 0.14, 4, 0.36, 0.24)
    for s in (1, -1):
        p.disc(0, s * 0.92, 0.075)
        p.disc(s * 0.9, 0, 0.055)


def priest(p):  # a cross of lilies in a ring of light
    p.ring(0, 0, 0.5, 0.05)
    for k in range(4):
        a = math.tau * k / 4 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        n = lambda u, v: (c * u - s * v, s * u + c * v)
        p.poly([n(0.0, 0.07), n(0.62, 0.11), n(0.62, -0.11), n(0.0, -0.07)])
        leaf(p, *n(0.56, 0), a, 0.42, 0.3)
        for t in (1, -1):
            leaf(p, *n(0.6, 0), a + t * 1.15, 0.36, 0.2)
        leaf(p, 0, 0, a + math.pi / 4, 0.4, 0.17)
    p.disc(0, 0, 0.13)
    p.disc(0, 0, 0.06, 0)


def bard(p):  # a lyre in a wreath of laurel
    for s in (1, -1):
        pts = [(s * (0.1 + 0.4 * math.sin(math.pi * u) + 0.16 * u), -0.42 + 1.0 * u) for u in [i / 20 for i in range(21)]]
        p.line(pts, 0.1)
        p.ring(s * 0.4, 0.62, 0.15, 0.075)
        p.line([(s * 0.17, -0.34), (s * 0.17, 0.36)], 0.04)
        for k in range(4):
            a = math.pi * (1.5 + s * (0.13 + 0.15 * k))
            leaf(p, 0.72 * math.cos(a), 0.72 * math.sin(a) + 0.02, a + s * (math.pi / 2 - 0.55), 0.3, 0.16)
    p.line([(-0.42, 0.38), (0.42, 0.38)], 0.075)
    p.line([(0, -0.34), (0, 0.36)], 0.04)
    p.poly([(-0.24, -0.38), (0.24, -0.38), (0.15, -0.56), (-0.15, -0.56)])
    star(p, 0, 0.78, 4, 0.16, 0.05, math.pi / 4)


def parasol(p):  # a cherry blossom
    for k in range(5):
        a = math.tau * k / 5 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        for off in (-0.13, 0.13):
            p.disc(0.5 * c - s * off, 0.5 * s + c * off, 0.27)
        leaf(p, 0, 0, a, 0.6, 0.42)
        p.disc(0.84 * c, 0.84 * s, 0.09, 0)
    for k in range(5):
        a = math.tau * k / 5 + math.pi / 2
        p.line([(0, 0), (0.3 * math.cos(a), 0.3 * math.sin(a))], 0.04, 0)
    p.disc(0, 0, 0.09, 0)


def darklord(p):  # a raven's wings under a black crown
    p.both([(0, 0.95), (0.12, 0.6), (0.3, 0.84), (0.34, 0.44), (0, 0.44)])
    for s in (1, -1):
        for k, (a, l) in enumerate([(0.55, 0.95), (0.18, 0.9), (-0.22, 0.8), (-0.62, 0.66), (-1.05, 0.55)]):
            leaf(p, s * 0.05, 0.12 - 0.1 * k, a if s > 0 else math.pi - a, l, 0.17)
    p.both([(0, 0.34), (0.1, 0.1), (0, -0.95)])


def muaythai(p):  # kanok flames
    def kanok(x, y, s, lean, side):
        pts = []
        for i in range(17):
            u = i / 16
            pts.append((x + side * s * (0.34 * math.sin(math.pi * u) + lean * u * u), y + s * u * 1.0))
        for i in range(16, -1, -1):
            u = i / 16
            pts.append((x + side * s * (-0.16 * math.sin(math.pi * u) + lean * u * u), y + s * u * 1.0))
        p.poly(pts)
    kanok(0, -0.3, 1.3, 0.0, 1)
    kanok(0, -0.3, 1.3, 0.0, -1)
    for s in (1, -1):
        kanok(s * 0.3, -0.45, 0.95, 0.34, s)
        kanok(s * 0.42, -0.75, 0.7, 0.55, s)
    p.poly([(0, 0.55), (0.1, 0.25), (0, 0.0), (-0.1, 0.25)], 0)
    p.disc(0, -0.62, 0.17)
    p.disc(0, -0.62, 0.08, 0)


def mechanic(p):  # a cogwheel round a spanner's star
    for k in range(8):
        a = math.tau * k / 8
        c, s = math.cos(a), math.sin(a)
        p.poly([(0.6 * c - s * 0.13, 0.6 * s + c * 0.13), (0.9 * c - s * 0.09, 0.9 * s + c * 0.09), (0.9 * c + s * 0.09, 0.9 * s - c * 0.09), (0.6 * c + s * 0.13, 0.6 * s - c * 0.13)])
    p.disc(0, 0, 0.68)
    p.disc(0, 0, 0.44, 0)
    star(p, 0, 0, 4, 0.46, 0.4)
    p.disc(0, 0, 0.09, 0)


# The reward-shop costumes' own (characters/regalia/costumes).

def sakura(p):  # a cherry blossom, its petals notched, two loose ones beside it
    for k in range(5):
        a = math.tau * k / 5 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        for off in (-0.1, 0.1):
            leaf(p, 0.1 * c, 0.1 * s, a - off * 1.7, 0.72, 0.42)
        p.poly([(0.58 * c, 0.58 * s), (0.95 * c - s * 0.16, 0.95 * s + c * 0.16), (0.95 * c + s * 0.16, 0.95 * s - c * 0.16)], 0)
        p.line([(0.12 * c, 0.12 * s), (0.38 * c, 0.38 * s)], 0.045, 0)
        p.disc(0.4 * c, 0.4 * s, 0.05, 0)
    p.disc(0, 0, 0.09, 0)
    leaf(p, 0.78, -0.86, 0.7, 0.34, 0.2)
    leaf(p, -0.92, 0.62, 2.0, 0.3, 0.18)


def midnight(p):  # a bat flying across the crescent
    p.disc(-0.04, 0.06, 0.86)
    p.disc(0.2, 0.2, 0.7, 0)
    p.both([(0, 0.18), (0.07, 0.3), (0.12, 0.17), (0.3, 0.38), (0.74, 0.34), (0.6, 0.12), (0.5, -0.06), (0.36, 0.04), (0.24, -0.12), (0.13, 0.0), (0, -0.22)])
    star(p, 0.42, 0.78, 4, 0.2, 0.26)


def kitsune(p):  # the fox's jewel in its three tongues of fire
    for a, long, wide in ((90, 1.0, 0.62), (142, 0.86, 0.5), (38, 0.86, 0.5)):
        leaf(p, 0, -0.42, math.radians(a), long, wide)
    p.disc(0, -0.36, 0.42)
    p.disc(0, -0.34, 0.31, 0)
    p.disc(0, -0.34, 0.2)
    p.curl(0.66, -0.52, 0.2, 0.08, 1, 1.4, 1.2)


def seafoam(p):  # a scallop shell with a pearl at its hinge
    for k in range(7):
        leaf(p, 0, -0.5, math.radians(90 + (k - 3) * 21), 1.36 - 0.07 * abs(k - 3), 0.36)
    for k in range(6):
        a = math.radians(90 + (k - 2.5) * 21)
        p.line([(0.3 * math.cos(a), -0.5 + 0.3 * math.sin(a)), (1.2 * math.cos(a), -0.5 + 1.2 * math.sin(a))], 0.045, 0)
    p.disc(0, -0.58, 0.27, 0)
    p.disc(0, -0.58, 0.18)


def royal(p):  # the lily of a crown
    leaf(p, 0, -0.18, math.radians(90), 1.16, 0.46)
    p.both([(0.1, -0.16), (0.2, 0.22), (0.42, 0.5), (0.72, 0.46), (0.84, 0.16), (0.7, -0.02), (0.6, 0.12), (0.62, 0.26), (0.48, 0.28), (0.36, 0.06), (0.32, -0.16)])
    p.poly([(-0.42, -0.2), (0.42, -0.2), (0.42, -0.36), (-0.42, -0.36)])
    p.poly([(-0.08, -0.36), (0.08, -0.36), (0.16, -0.8), (0, -1.0), (-0.16, -0.8)])
    p.both([(0.14, -0.4), (0.3, -0.42), (0.46, -0.78), (0.3, -0.72)])


def shadow(p):  # an eye between horns, a spade under it
    p.both([(0.1, 0.24), (0.42, 0.3), (0.66, 0.56), (0.6, 0.98), (0.86, 0.62), (0.8, 0.2), (0.5, 0.0), (0.2, 0.02)])
    p.poly([(-0.56, -0.12), (0, 0.18), (0.56, -0.12), (0, -0.42)])
    p.poly([(0, 0.1), (0.1, -0.12), (0, -0.34), (-0.1, -0.12)], 0)
    p.poly([(0, -0.5), (0.2, -0.7), (0, -1.04), (-0.2, -0.7)])


def celestial(p):  # a guiding star between two feathers
    star(p, 0, 0.08, 4, 0.92, 0.15)
    star(p, 0, 0.08, 4, 0.5, 0.3, math.pi / 4)
    for s in (1, -1):
        for k in range(3):
            a = -0.62 - 0.36 * k
            leaf(p, s * 0.13, -0.42 - 0.05 * k, a if s > 0 else math.pi - a, 0.62 - 0.12 * k, 0.15)
        p.disc(s * 0.62, 0.52, 0.06)


def loykrathong(p):  # the rice-offering bud (phum khao bin) in its flames
    def ogee(w, h, y0, v):
        pts = [(w * (math.sin(math.pi * u ** 0.62) ** 0.9 if 0 < u < 1 else 0), y0 + h * u) for u in [i / 24 for i in range(25)]]
        p.poly(pts + [(-x, y) for x, y in pts[::-1]], v)
    ogee(0.6, 1.95, -0.98, 255)
    ogee(0.47, 1.6, -0.84, 0)
    for s in (1, -1):
        leaf(p, 0, -0.62, math.pi / 2 - s * 0.62, 0.72, 0.26)
    leaf(p, 0, -0.55, math.pi / 2, 1.12, 0.3)
    p.disc(0, -0.3, 0.07, 0)
    for s in (1, -1):
        leaf(p, s * 0.6, -0.5, math.pi / 2 - s * 0.35, 0.5, 0.17)


def santa(p):  # a snowflake
    for k in range(6):
        a = math.tau * k / 6 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        p.line([(0, 0), (0.86 * c, 0.86 * s)], 0.1)
        for r, l in ((0.42, 0.27), (0.64, 0.2)):
            for t in (1, -1):
                p.line([(r * c, r * s), (r * c + l * math.cos(a + t * 0.9), r * s + l * math.sin(a + t * 0.9))], 0.075)
        p.disc(0.92 * c, 0.92 * s, 0.075)
    star(p, 0, 0, 6, 0.3, 0.6, math.pi / 6)


def lerp(a, b, u):
    return a + (b - a) * u


def dragon_god(p):  # a lucky cloud: three curls over a trailing tail (the jade dragon's costume)
    for x, y, r, turn, start in ((-0.4, 0.02, 0.36, 1, 0.0), (0.42, 0.02, 0.36, -1, math.pi), (0.0, 0.42, 0.42, 1, -0.5)):
        pts = []
        for i in range(36):
            u = i / 35
            a = start + turn * 1.35 * math.tau * u
            q = r * (1 - 0.8 * u)
            pts.append((x + q * math.cos(a), y + q * math.sin(a)))
        p.line(pts, 0.13)
    p.line([(-0.86, -0.36), (-0.4, -0.42), (0.1, -0.34), (0.5, -0.42), (0.9, -0.34)], 0.12)
    p.line([(-0.4, -0.66), (0.0, -0.74), (0.46, -0.64)], 0.1)


def maze_sovereign(p):  # the emperor's roundel: a dragon coiled round the sun
    p.ring(0, 0, 1.0, 0.07)
    body = []
    for i in range(80):
        u = i / 79
        a = -0.6 + 1.3 * math.tau * u
        q = 0.34 + 0.38 * u ** 0.8
        body.append((q * math.cos(a), q * math.sin(a), 0.04 + 0.09 * math.sin(math.pi * min(1.0, u * 1.02) ** 1.5)))
    for x, y, r in body:
        p.disc(x, y, r)
    # The back's flames, outward, and four clawed legs.
    for i in range(30, 76, 5):
        x, y, r = body[i]
        a = math.atan2(y, x)
        leaf(p, x + r * 0.6 * math.cos(a), y + r * 0.6 * math.sin(a), a - 0.7, 0.17, 0.1)
    hx, hy, _ = body[-1]
    a = math.atan2(hy, hx) + math.pi * 0.5
    c, s = math.cos(a), math.sin(a)
    head = [(-0.16, 0.13), (0.04, 0.16), (0.2, 0.08), (0.34, 0.1), (0.36, -0.01), (0.18, -0.03), (0.3, -0.12), (0.06, -0.14), (-0.14, -0.1)]
    p.poly([(hx + 1.25 * (c * x - s * y), hy + 1.25 * (s * x + c * y)) for x, y in head])
    for lift in (0.5, 0.95):
        leaf(p, hx - 0.1 * c, hy - 0.1 * s, a + math.pi - lift, 0.36, 0.09)
    p.disc(0, 0, 0.16)


ALL = dict(warrior=warrior, defender=defender, lancer=lancer, archer=archer, assassin=assassin, gunslinger=gunslinger, mage=mage, summoner=summoner,
           lunar=lunar, priest=priest, bard=bard, parasol=parasol, darklord=darklord, muaythai=muaythai, mechanic=mechanic)
ALL.update(sakura=sakura, midnight=midnight, kitsune=kitsune)
ALL.update(seafoam=seafoam, royal=royal, shadow=shadow)
ALL.update(celestial=celestial, loykrathong=loykrathong, santa=santa, dragon_god=dragon_god, maze_sovereign=maze_sovereign)


def draw(name):
    im = Image.new("L", (N, N), 0)
    d = ImageDraw.Draw(im)
    s = N * 0.205
    # Fine vines between the motifs.
    for x, y in ((0.5, 0.25), (0.0, 0.75), (1.0, 0.75)):
        ALL[name](Pen(d, x * N, y * N, s))
    for x, y in ((0.25, 0.5), (0.75, 0.5), (0.25, 0.0), (0.75, 0.0), (0.25, 1.0), (0.75, 1.0)):
        p = Pen(d, x * N, y * N, N * 0.034)
        star(p, 0, 0, 4, 1.0, 0.36)
    im = im.filter(ImageFilter.GaussianBlur(2.0)).resize((OUT, OUT), Image.LANCZOS)
    im.save("assets/textures/gear/%s.png" % name, optimize=True)
    return im


if __name__ == "__main__":
    for n in (sys.argv[1:] or ALL):
        draw(n)
