#!/usr/bin/env python3
"""Paints the magic umbrellas' silks (GearedUmbrella.LOOKS "silk"): one round painting per
look, seen from above, in the manner of Bo Sang's umbrellas. Own work, no outside art.
  python3 tools/make_umbrella_silks.py [NAME ...]
The disc fills the picture (its edge at 0.485 of the width); the corners are white: the
ribs and beads take their vertex colours through them."""
import math
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures", "umbrella")
SIZE = 512
S = 1536  # painted at three times the size
C = S / 2
R = S * 0.485


def rgb(h, a=255):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


def mix(a, b, t):
    pa, pb = rgb(a), rgb(b)
    return "%02x%02x%02x" % tuple(int(pa[i] + (pb[i] - pa[i]) * t) for i in range(3))


def pt(a, r):
    """Angle (turns) and radius (0..1) to the picture."""
    return (C + math.cos(a * math.tau) * r * R, C + math.sin(a * math.tau) * r * R)


class Silk:
    def __init__(self, stops):
        """stops: [(radius, colour), ...] from the crown out."""
        self.im = Image.new("RGBA", (S, S), rgb(stops[-1][1]))
        d = ImageDraw.Draw(self.im)
        steps = 200
        for k in range(steps, 0, -1):
            r = k / steps * 1.03
            i = 0
            while i < len(stops) - 2 and r > stops[i + 1][0]:
                i += 1
            (r0, c0), (r1, c1) = stops[i], stops[i + 1]
            t = min(1, max(0, (r - r0) / max(1e-6, r1 - r0)))
            t = t * t * (3 - 2 * t)
            d.ellipse([C - r * R, C - r * R, C + r * R, C + r * R], fill=rgb(mix(c0, c1, t)))
        self.d = ImageDraw.Draw(self.im, "RGBA")

    def poly(self, pts, color, a=255, line=None, w=0):
        self.d.polygon(pts, fill=rgb(color, a))
        if line:
            self.d.line(list(pts) + [pts[0], pts[1]], fill=rgb(line), width=int(w * R), joint="curve")

    def ring(self, r, w, color, a=255):
        o, i = r * R, (r - w) * R
        self.d.ellipse([C - o, C - o, C + o, C + o], outline=rgb(color, a), width=max(1, int(o - i)))

    def dot(self, a, r, size, color, al=255):
        x, y = pt(a, r)
        q = size * R
        self.d.ellipse([x - q, y - q, x + q, y + q], fill=rgb(color, al))

    def dots(self, n, r, size, color, shift=0.0, al=255):
        for k in range(n):
            self.dot((k + shift) / n, r, size, color, al)

    def curve(self, pts, w, color, al=255):
        self.d.line(pts, fill=rgb(color, al), width=max(1, int(w * R)), joint="curve")
        q = w * R / 2
        for x, y in (pts[0], pts[-1]):
            self.d.ellipse([x - q, y - q, x + q, y + q], fill=rgb(color, al))

    def shape(self, x, y, turn, size, outline, color, al=255, line=None, w=0.004):
        """outline: points with +y ahead, in units of size; turn in turns."""
        t = (turn + 0.0011) * math.tau  # never quite level: PIL loses such polygons
        ca, sa = math.cos(t), math.sin(t)
        pts = [(x + (py * ca - px * sa) * size * R, y + (py * sa + px * ca) * size * R) for px, py in outline]
        self.poly(pts, color, al, line, w)

    def petal(self, x, y, turn, length, width, color, al=255, tip=0.0, line=None):
        out = []
        for k in range(13):
            t = k / 12
            out.append((math.sin(t * math.pi) ** 0.8 * width / length * (0.6 + 0.5 * t) * 0.5, t + (tip if k == 12 else 0)))
        out += [(-px, py) for px, py in reversed(out[1:-1])]
        self.shape(x, y, turn, length, out, color, al, line)

    def flower(self, a, r, size, color, petals=5, heart="ffd860", spin=0.0, deep=None, layers=2, notch=True):
        x, y = pt(a, r)
        deep = deep or mix(color, "a01040", 0.35)
        for k in range(petals):
            t = a + spin + k / petals
            self.petal(x, y, t, size * 1.06, size * 1.06, mix(deep, "000000", 0.12))
        for k in range(petals):
            t = a + spin + k / petals
            self.petal(x, y, t, size, size * 0.94, color)
            self.petal(x, y, t, size * 0.62, size * 0.34, deep, 150)
        if layers > 1:
            for k in range(petals):
                t = a + spin + (k + 0.5) / petals
                self.petal(x, y, t, size * 0.56, size * 0.46, mix(color, "ffffff", 0.45))
        self.d.ellipse([x - size * .17 * R, y - size * .17 * R, x + size * .17 * R, y + size * .17 * R], fill=rgb(heart))
        for k in range(8):
            t = (k / 8 + spin) * math.tau
            px, py = x + math.cos(t) * size * .27 * R, y + math.sin(t) * size * .27 * R
            q = size * .045 * R
            self.d.ellipse([px - q, py - q, px + q, py + q], fill=rgb(heart))

    def leaf(self, a, r, turn, length, width, color, vein=None):
        x, y = pt(a, r)
        self.petal(x, y, turn, length, width, color, tip=0.12)
        t = turn * math.tau
        self.d.line([(x, y), (x + math.cos(t) * length * .9 * R, y + math.sin(t) * length * .9 * R)], fill=rgb(vein or mix(color, "ffffff", .35)), width=max(1, int(.007 * R)))

    def star(self, a, r, size, color, points=4, waist=0.26, spin=0.0, al=255):
        x, y = pt(a, r)
        out = []
        for k in range(points * 2):
            q = 1.0 if k % 2 == 0 else waist
            t = k / (points * 2) * math.tau
            out.append((math.sin(t) * q, math.cos(t) * q))
        self.shape(x, y, a + spin, size, out, color, al)

    def wave_ring(self, r, amp, n, w, color, phase=0.0, al=255, sharp=False):
        pts = []
        steps = n * 16
        for k in range(steps + 1):
            t = k / steps
            q = (t * n + phase) % 1.0
            s = (1 - abs(q * 2 - 1) * 2) if sharp else math.sin(q * math.tau)
            pts.append(pt(t, r + amp * s))
        self.d.line(pts, fill=rgb(color, al), width=max(1, int(w * R)), joint="curve")

    def lobes(self, r0, r1, n, color, shift=0.0, al=255, power=1.0, line=None, w=0.012):
        """A band whose outer edge swells in n lobes from r0 to r1, filled to the centre."""
        pts = []
        steps = n * 20
        for k in range(steps):
            t = k / steps
            q = abs(math.sin((t * n + shift) * math.pi)) ** power
            pts.append(pt(t, r0 + (r1 - r0) * q))
        self.poly(pts, color, al, line, w)

    def fan(self, a, r, size, color, line, folds=7):
        """A folded paper fan / fish scale opening outward."""
        x, y = pt(a, r)
        pts = [(x, y)]
        for k in range(13):
            t = (a - 0.17 + 0.34 * k / 12) * math.tau
            pts.append((x + math.cos(t) * size * R, y + math.sin(t) * size * R))
        self.poly(pts, color, line=line, w=.007)
        for k in range(1, folds):
            t = (a - 0.17 + 0.34 * k / folds) * math.tau
            self.d.line([(x, y), (x + math.cos(t) * size * R, y + math.sin(t) * size * R)], fill=rgb(line), width=max(1, int(.005 * R)))

    def cloud(self, a, r, size, color, line=None):
        """A Thai / Chinese curling cloud lying along the edge."""
        for pas in ((line, 1.16), (color, 1.0)) if line else ((color, 1.0),):
            for da, dr, q in ((-1.1, -.05, .42), (-.45, .28, .56), (.3, .32, .6), (1.0, 0, .46), (0, -.1, .62)):
                aa = a + da * size / (math.tau * max(r, .2))
                self.dot(aa, r + dr * size, q * size * pas[1] - (0 if pas[1] == 1 else 0), pas[0])

    def bolt(self, a, r0, r1, width, color, seed, al=255):
        rnd = random.Random(seed)
        n = 7
        mid = [(a + (rnd.random() - .5) * .055 * (0 if k in (0, n) else 1), r0 + (r1 - r0) * k / n) for k in range(n + 1)]
        left, right = [], []
        for k, (aa, rr) in enumerate(mid):
            w = width * (1 - k / n) ** .7 / max(rr, .15) / math.tau
            left.append(pt(aa - w, rr))
            right.append(pt(aa + w, rr))
        self.poly(left + right[::-1], color, al)

    def soft(self, painter, blur, strength=1.0):
        """Paints on a fresh layer, blurs it, lays it over."""
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        keep = (self.im, self.d)
        self.im, self.d = layer, ImageDraw.Draw(layer, "RGBA")
        painter()
        self.im, self.d = keep
        layer = layer.filter(ImageFilter.GaussianBlur(blur * R))
        if strength < 1:
            layer.putalpha(layer.getchannel("A").point(lambda v: int(v * strength)))
        self.im.alpha_composite(layer)
        self.d = ImageDraw.Draw(self.im, "RGBA")

    def save(self, name):
        im = self.im
        white = Image.new("RGBA", (S, S), (255, 255, 255, 255))
        mask = Image.new("L", (S, S), 0)
        ImageDraw.Draw(mask).ellipse([C - R * 1.03, C - R * 1.03, C + R * 1.03, C + R * 1.03], fill=255)
        im = Image.composite(im, white, mask).convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
        im.save(os.path.join(OUT, name + ".png"), optimize=True)


def oilpaper():
    s = Silk([(0, "b8783a"), (.16, "f4e2b4"), (.7, "f0d9a2"), (1, "e0ba78")])
    s.ring(1.03, .1, "a8452c")
    s.ring(.9, .018, "a8452c")
    s.ring(.3, .02, "a8452c")
    for k in range(8):
        a = (k + .5) / 8
        s.leaf(a - .012, .62, a - .16, .16, .075, "7c9a4c")
        s.leaf(a + .012, .62, a + .16, .16, .075, "7c9a4c")
        s.flower(a, .62, .1, "e07a5c", heart="ffe08a", layers=1)
    return s


def bosang():
    s = Silk([(0, "7a1020"), (.14, "d02a3c"), (.6, "e8404a"), (1, "c01e34")])
    s.ring(1.03, .05, "ffcf5a")
    s.ring(.955, .014, "ffe9b0")
    s.ring(.27, .025, "ffcf5a")
    s.dots(30, .915, .014, "ffe08a")
    for k in range(5):
        a = k / 5
        pts = [pt(a + t * .16 - .01, .6 + .14 * math.sin(t * 5.6)) for t in [i / 16 for i in range(17)]]
        s.curve(pts, .016, "2f6b3a")
        for t, side in ((.06, 1), (.13, -1), (.17, 1)):
            s.leaf(a + t, .6 + side * .06, a + t + side * .14, .16, .08, "3f8a48")
        s.flower(a, .62, .24, "ffb0c6", heart="ffd860", deep="e8557c")
        s.flower(a + .1, .8, .11, "fff0ea", heart="ffc24a", deep="ff9ab8", layers=1)
        s.flower(a + .1, .42, .1, "ffd8a0", heart="e8743a", deep="f0a050", layers=1)
    return s


def mithril():
    s = Silk([(0, "e6f6fb"), (.2, "a8d4e2"), (.55, "4aa0b8"), (1, "1e5f7e")])
    for row, (r, n, q) in enumerate(((.7, 16, .26), (.5, 16, .24), (.3, 16, .2))):
        for k in range(n):
            a = (k + (.5 if row % 2 else 0)) / n
            s.fan(a, r, q, ("2f7f9c", "4fa9c2", "8accdc")[row], "e8f8ff", 5)
    s.lobes(.2, .27, 16, "e8f8ff")
    s.ring(1.03, .07, "dff2fa")
    s.ring(.955, .012, "1a4a66")
    s.dots(32, .985, .012, "1a7a94")
    s.star(0, 0, .2, "2a86a0", 8, .5)
    return s


def royal():
    s = Silk([(0, "3a0f52"), (.3, "7a2aa0"), (.75, "6a2092"), (1, "42105e")])
    g, h = "ffcf52", "ffeeb0"
    for k in range(10):
        a = (k + .5) / 10
        x, y = pt(a, .5)
        for q, c in ((.33, g), (.28, "8f3ab8"), (.2, g), (.15, "c8407a")):
            s.petal(*pt(a, .72 - q), a, q * 1.18, q * .72, c, tip=.12)
        s.flower(a, .7, .055, h, heart="ff6a8a", layers=1)
        s.leaf(k / 10, .56, k / 10, .28, .07, g, "a8701a")
        s.dot(k / 10, .52, .026, h)
    s.ring(1.03, .05, g)
    s.ring(.965, .01, "3a0f52")
    s.ring(.95, .014, g)
    s.dots(40, .905, .013, h)
    s.lobes(.26, .33, 10, g)
    s.lobes(.23, .29, 10, "a03ac0")
    return s


def dragonfire():
    s = Silk([(0, "ffe07a"), (.16, "ff9a2a"), (.42, "d8301a"), (.8, "6a1214"), (1, "2a0a10")])
    for row in range(5):
        r = .84 - row * .125
        n = 24
        for k in range(n):
            a = (k + (.5 if row % 2 else 0)) / n
            x, y = pt(a, r - .06)
            c = ("5a1016", "8c1a18", "c22c1a", "e8551e", "ff8a28")[row]
            s.petal(x, y, a, .16, .17 * (r + .1), mix(c, "ffb040", .55))
            s.petal(x, y, a, .142, .15 * (r + .1), c)
    for k in range(8):
        a = (k + .5) / 8
        for q, c in ((.36, "ff6a1a"), (.26, "ffb03a"), (.15, "fff0a0")):
            out = [(0, 0), (.3, .22), (.24, .5), (.4, .42), (.16, .78), (.06, 1.1), (-.05, .74), (-.3, .52), (-.18, .5), (-.32, .24)]
            s.shape(*pt(a, .98), a + .5, q, out, c)
    s.ring(1.03, .035, "ffb03a")
    return s


def ice():
    s = Silk([(0, "ffffff"), (.2, "cdf2ff"), (.6, "7cc8f4"), (1, "3c86d8")])
    w = "ffffff"
    for k in range(6):
        a = (k + .5) / 6
        s.poly([pt(k / 6, .1), pt(a, .5), pt((k + 1) / 6, 1.03), pt(a, .82)], "5ab0ec", 120)
        for off in (0, .5 / 6):
            aa = a + off
            long = .62 if off == 0 else .9
            s.curve([pt(aa, .14), pt(aa, long)], .022, w)
            for r in (.3, .45, .6, .75):
                if r < long - .02:
                    for side in (1, -1):
                        q = .13 if off == 0 else .17
                        x, y = pt(aa, r)
                        t = (aa + side * .15) * math.tau
                        s.curve([(x, y), (x + math.cos(t) * q * R, y + math.sin(t) * q * R)], .016, w)
    s.star(0, 0, .19, "3a8ad8", 6, .5)
    s.dots(24, .9, .011, w, .25)
    s.ring(1.03, .03, "eafcff")
    return s


def shadow():
    s = Silk([(0, "8a4ae0"), (.2, "4a2490"), (.6, "24123f"), (1, "0e0718")])
    for k in range(7):
        a = (k + .5) / 7
        s.soft(lambda: s.dot(a, .7, .15, "a050ff"), .05, .55)
        # An eye that watches, or the moon with its bat.
        eye = [(-.5, 0), (-.25, .24), (0, .32), (.25, .24), (.5, 0), (.25, -.2), (0, -.26), (-.25, -.2)]
        s.shape(*pt(a, .66), a, .34, eye, "c47aff")
        s.shape(*pt(a, .66), a, .29, eye, "1a0c2c")
        s.dot(a, .67, .062, "e0a0ff")
        s.shape(*pt(a, .67), a, .06, [(-.2, 0), (0, 1), (.2, 0), (0, -1)], "180828")
        for r, q in ((.4, .05), (.9, .04)):
            s.star(a, r, q, "c890ff", 4, .24)
        s.curve([pt(k / 7 + .012 * math.sin(i * .9), .16 + i * .06) for i in range(15)], .014, "7a44c8")
    s.ring(1.03, .03, "9a5af0")
    return s


def holy():
    s = Silk([(0, "ffd873"), (.18, "fff3cf"), (.6, "fffdf6"), (1, "f6e6bc")])
    g = "e8b13c"
    for k in range(12):
        a = (k + .5) / 12
        s.curve([pt(a, .2), pt(a, .86)], .008, "f0cc74")
        for side in (1, -1):
            for q, (r, l) in enumerate(((.74, .25), (.67, .21), (.6, .17))):
                s.leaf(a, r, a + side * (.075 + .035 * q), l * .8, .066, ("ffe7a6", "f7cf6c", "e8b13c")[q], "fffbe8")
        s.star(a, .58, .07, "ffb93a", 4, .3)
        s.dot(a, .92, .02, "7fc8ff")
    s.ring(1.03, .05, g)
    s.ring(.965, .012, "fffbe8")
    s.ring(.88, .012, g)
    s.dots(48, .955, .009, "fffbe8")
    s.star(0, 0, .3, g, 12, .55)
    s.star(0, 0, .22, "fff6d8", 12, .55)
    return s


def thunder():
    s = Silk([(0, "9adfff"), (.16, "3f62d8"), (.5, "1f2f8e"), (1, "0f1648")])
    for k in range(8):
        a = (k + .5) / 8
        s.cloud(a, .5, .15, "33489f", "6f8cff")
        s.soft(lambda: s.bolt(a, .2, 1.0, .1, "7fd8ff", k), .03, .9)
        s.bolt(a, .2, 1.02, .075, "ffd53a", k)
        s.bolt(a, .22, .94, .03, "fffce0", k)
        s.cloud(k / 8, .8, .12, "2a3a92", "5a78f0")
    s.ring(1.03, .035, "ffd53a")
    s.ring(.23, .02, "ffd53a")
    return s


def blossom():
    s = Silk([(0, "ff8ab0"), (.3, "ffc2d4"), (.7, "ffe4ea"), (1, "ff9dbb")])
    for k in range(8):
        a = (k + .5) / 8
        s.petal(*pt(a, .1), a, .95, .56, "ffffff", 105)
        for j in range(-3, 4):
            s.curve([pt(a + j * .004, .2), pt(a + j * .013, .9 - abs(j) * .05)], .007, "ff7fa6", 150)
        s.dot(a, .94, .024, "ffd34f")
    for k in range(8):
        s.flower(k / 8, .56, .13, "ff6f9c", heart="ffe07a", deep="d83a70")
        s.leaf(k / 8, .72, k / 8, .15, .07, "7ac07a")
    s.flower(0, 0, .26, "ff5f92", petals=8, heart="ffd34f", deep="d02a66")
    s.ring(1.03, .028, "ffd878")
    return s


def dawnwood():
    s = Silk([(0, "ffe28a"), (.25, "c4dc6c"), (.6, "5cae5a"), (1, "257048")])
    for k in range(8):
        a = (k + .5) / 8
        s.petal(*pt(a, .06), a, 1.0, .62, "3f9450", 130, tip=.05)
        s.curve([pt(a, .12), pt(a, 1.0)], .02, "f6e58a")
        for r in (.3, .43, .56, .69, .82):
            for side in (1, -1):
                s.curve([pt(a, r), pt(a + side * .036, r + .12)], .01, "d8e88a")
    for k in range(8):
        s.flower(k / 8, .68, .14, "ffd9e4", heart="ffb52e", deep="ff8aa8")
        s.flower(k / 8, .42, .075, "ffffff", heart="ffb52e", deep="ffd0dc", layers=1)
    s.star(0, 0, .22, "ffb43a", 12, .6)
    s.ring(1.03, .03, "f0cf5a")
    return s


def crystal():
    s = Silk([(0, "d8f0ff"), (.3, "6a9cff"), (.7, "3a4fd8"), (1, "1c1f7a")])
    for k in range(8):
        a, b, m = k / 8, (k + 1) / 8, (k + .5) / 8
        s.poly([pt(a, .22), pt(m, .5), pt(a, .72)], "86b8ff", 170)
        s.poly([pt(b, .22), pt(m, .5), pt(b, .72)], "2f45c4", 190)
        s.poly([pt(a, .72), pt(m, .5), pt(m, .8)], "5b86ff", 180)
        s.poly([pt(b, .72), pt(m, .5), pt(m, .8)], "4a62ea", 180)
        s.poly([pt(a, .72), pt(m, .8), pt(a, 1.03)], "24309c", 190)
        s.poly([pt(b, .72), pt(m, .8), pt(b, 1.03)], "3040b4", 190)
        s.poly([pt(m - .02, .5), pt(m, .38), pt(m + .02, .5), pt(m, .74)], "eafaff")
        for q in ([pt(a, .22), pt(m, .5), pt(b, .22)], [pt(a, .72), pt(m, .5), pt(b, .72)], [pt(a, .72), pt(m, .8), pt(b, .72)]):
            s.curve(q, .01, "c4e8ff")
        s.star(m, .9, .06, "ffffff", 4, .2)
    s.star(0, 0, .24, "ffffff", 8, .6)
    s.ring(1.03, .03, "a8e0ff")
    return s


def skyking():
    s = Silk([(0, "fff3c8"), (.2, "a8dcff"), (.55, "4a98ec"), (1, "1f56b8")])
    for k in range(10):
        a = (k + .5) / 10
        s.cloud(a, .78, .13, "ffffff", "ffd24a")
        s.cloud(k / 10, .56, .1, "d8f0ff", "ffd24a")
        for side in (1, -1):
            for q in range(3):
                s.leaf(a, .42, a + side * (.07 + .05 * q), .15 - .03 * q, .05, "ffffff", "8ac4ff")
        s.dot(a, .42, .028, "ffcf3c")
    s.ring(1.03, .06, "ffd24a")
    s.ring(.965, .012, "fff6d0")
    s.wave_ring(.995, .012, 40, .01, "1f56b8")
    s.star(0, 0, .3, "ffd24a", 10, .55)
    s.star(0, 0, .22, "fff8dc", 10, .55)
    return s


def eclipse():
    s = Silk([(0, "050308"), (.24, "0a0610"), (.3, "ffd06a"), (.36, "ff7a24"), (.6, "7a1a28"), (1, "160a1e")])
    s.soft(lambda: s.star(0, 0, .95, "ff9a34", 12, .4), .015, .9)
    s.star(0, 0, .86, "ffd668", 12, .36, spin=0)
    s.star(0, 0, .66, "c02a24", 12, .5, spin=.5 / 12)
    s.star(0, 0, .56, "ffbe4a", 24, .72)
    s.dot(0, 0, .36, "fff0b4")
    s.dot(0, 0, .325, "0a0610")
    for k in range(12):
        a = (k + .5) / 12
        s.star(a, .84, .06, "ffe08a", 4, .24)
        x = k / 12
        s.dot(x, .92, .042, "ffb83e")
        s.dot(x + .006, .927, .036, "160a1e")
    s.ring(1.03, .04, "ffb83e")
    s.dots(60, .955, .007, "ffb83e")
    return s


def blossomrain():
    s = Silk([(0, "ffd0dc"), (.22, "f0607e"), (.6, "c8284a"), (1, "7e1232")])
    for k in range(10):
        a = (k + .5) / 10
        for r, q in ((.42, .055), (.6, .07), (.79, .08)):
            for side in (1, -1):
                aa = a + side * (.02 + .014 * (r < .7))
                x, y = pt(aa, r + (.04 if side > 0 else 0))
                drop = [(0, -.95), (.3, -.1), (.42, .35), (.24, .75), (0, .9), (-.24, .75), (-.42, .35), (-.3, -.1)]
                s.shape(x, y, aa, q, drop, "bdf2ff")
                s.shape(x, y, aa, q * .55, drop, "ffffff")
    for k in range(10):
        s.flower(k / 10, .7, .16, "ffc4d4", heart="ffd860", deep="ff6a90")
        s.flower(k / 10, .4, .08, "fff4f4", heart="ffd860", deep="ffa8c0", layers=1)
    s.wave_ring(.94, .02, 20, .014, "ffd890")
    s.ring(1.03, .035, "ffd890")
    s.flower(0, 0, .24, "fff0f4", petals=10, heart="ffcf52", deep="ff8aa8")
    return s


def goddess():
    s = Silk([(0, "ffd76a"), (.2, "ff9ab4"), (.5, "fff0f2"), (.8, "fffaf6"), (1, "ffb6c8")])
    prism = ["ff7a92", "ffb65c", "ffe46a", "7ade9a", "6ccaff", "a98aff"]
    for i, c in enumerate(prism):
        s.ring(.955 - i * .018, .02, c)
    for k in range(12):
        a = (k + .5) / 12
        s.petal(*pt(a, .16), a, .62, .3, "ff8fab", tip=.04)
        s.petal(*pt(a, .16), a, .56, .24, "ffd3de")
        s.curve([pt(a, .2), pt(a, .66)], .008, "ffcf52")
        s.star(a, .58, .05, "ffcf52", 4, .3)
    for k in range(12):
        a = k / 12
        s.petal(*pt(a, .1), a, .44, .23, "ffcf52", tip=.05)
        s.petal(*pt(a, .1), a, .39, .18, "fffaf0")
        s.flower(a, .7, .08, "ff6f92", heart="ffe07a", deep="d83a62")
    s.star(0, 0, .2, "ffcf52", 12, .6)
    s.ring(1.03, .045, "ffcf52")
    s.dots(60, 1.0, .008, "fffbe8")
    return s


def rainbow():
    s = Silk([(0, "ffffff"), (1, "ffffff")])
    hues = ["ff6f84", "ff9f5a", "ffd95c", "7bdc8c", "5cc8f8", "6f8cff", "b98aff"]
    for k, c in enumerate(hues):
        a, b = k / 7, (k + 1) / 7
        edge = [pt(a + (b - a) * i / 24, 1.04) for i in range(25)]
        s.poly([(C, C)] + edge, c)
        mid = [pt(a + (b - a) * i / 24, .5) for i in range(25)]
        s.poly([(C, C)] + mid, mix(c, "ffffff", .38))
        m = (k + .5) / 7
        s.cloud(m, .86, .17, "ffffff")
        s.cloud(m, .5, .09, "ffffff")
        s.star(m, .67, .07, "fffbe0", 4, .26)
        s.star(m - .03, .56, .032, "ffffff", 4, .26)
    for k in range(7):
        s.curve([pt(k / 7, .1), pt(k / 7, 1.02)], .014, "ffffff")
    s.star(0, 0, .22, "fff0a0", 7, .6)
    s.ring(1.03, .03, "ffffff")
    return s


def dragon():
    s = Silk([(0, "f8e08a"), (.18, "3fc49a"), (.55, "128068"), (1, "07453f")])
    for row in range(3):
        r = .5 - row * .12
        for k in range(16):
            a = (k + (.5 if row % 2 else 0)) / 16
            x, y = pt(a, r - .06)
            c = ("1a8a70", "2faa88", "5fd0a8")[row]
            s.petal(x, y, a, .165, .2 * (r + .16), "e8c860")
            s.petal(x, y, a, .145, .175 * (r + .16), c)
    for k in range(4):
        a0 = k / 4
        # A golden dragon chasing its pearl round the edge.
        spine = [(a0 + t * .19, .77 + .065 * math.sin(t * 10.5)) for t in [i / 30 for i in range(31)]]
        for i, (a, r) in enumerate(spine):
            q = .03 * math.sin(min(1, i / 30 * 1.6 + .08) * math.pi / 2)
            s.dot(a, r, q + .008, "7a4a10")
        for i, (a, r) in enumerate(spine):
            q = .03 * math.sin(min(1, i / 30 * 1.6 + .08) * math.pi / 2)
            s.dot(a, r, q, "ffd45a")
            if i % 3 == 0 and i > 4:
                x, y = pt(a, r + q)
                s.shape(x, y, a - .03, .04, [(-.45, 0), (0, 1), (.45, 0)], "ff8ab0")
        a, r = spine[-1]
        x, y = pt(a + .008, r)
        s.shape(x, y, a + .25, .1, [(-.4, -.4), (-.55, .2), (-.25, .3), (-.2, 1), (.1, .95), (.35, .3), (.75, -.5), (.4, -.1), (.4, -.5)], "ffd45a", line="7a4a10", w=.006)
        s.dot(a + .012, r + .012, .011, "c01838")
        s.dot(a + .042, .78, .035, "ffffff")
        s.dot(a + .042, .78, .027, "ff9ab8")
    s.ring(1.03, .05, "f0c44a")
    s.wave_ring(.93, .014, 32, .012, "f0c44a")
    s.dots(32, 1.005, .009, "0a5a4a")
    return s


def heaven():
    s = Silk([(0, "ffcf4a"), (.2, "fff6dc"), (.5, "fffaf0"), (.62, "8fe0bc"), (.74, "139a78"), (1, "075f58")])
    g, gd, j = "ffc93a", "a86c10", "2fc79a"
    for k in range(12):
        a = (k + .5) / 12
        # Thai flame leaves (kranok) in gold on a jade hem, a white lotus bud in each.
        for q, c in ((.44, gd), (.41, g), (.31, "0b7a68"), (.24, "fff6dc"), (.14, g)):
            s.petal(*pt(a, .9 - q), a, q, q * .56, c, tip=.18)
        for side in (1, -1):
            x, y = pt(k / 12, .6)
            s.petal(x, y, k / 12 + side * .045, .3, .085, g, tip=.1)
        s.petal(*pt(k / 12, .55), k / 12, .37, .08, "fff3c4", tip=.1)
        s.dot(k / 12, .53, .036, gd)
        s.dot(k / 12, .53, .027, j)
        s.petal(*pt(a, .16), a, .32, .16, g, tip=.08)
        s.petal(*pt(a, .16), a, .26, .11, "fffaf0")
    s.ring(1.03, .05, g)
    s.ring(.965, .012, gd)
    s.dots(48, 1.0, .011, "fff8e0")
    s.star(0, 0, .2, g, 12, .6)
    return s


def mekhala():
    s = Silk([(0, "ffffff"), (.2, "d2fff2"), (.45, "6ff5cf"), (.72, "22bfa4"), (1, "0a6f7a")])
    g, gd = "ffcf4a", "b87a14"
    n = 9
    # Her sea along the hem: one row of great swells, a line of foam on each.
    for k in range(n * 2):
        a = (k + .5) / (n * 2)
        for w, cc in ((1, "f2fffb"), (.86, "0a6f7a"), (.5, "7debd0"), (.38, "128f8c")):
            s.dot(a, .99, .19 * w, cc)
    for k in range(n):
        a = (k + .5) / n
        # The jewel in every panel, in a golden flame, light breaking from it.
        s.soft(lambda: s.dot(a, .6, .15, "eafff8"), .04, .9)
        for q, c in ((.4, gd), (.375, g), (.27, "0f8f86"), (.23, "eafff8")):
            s.petal(*pt(a, .84 - q), a, q, q * .66, c, tip=.16)
        cut = [(0, -1), (.62, -.1), (.42, .5), (-.42, .5), (-.62, -.1)]
        x, y = pt(a, .62)
        s.shape(x, y, a, .115, cut, "19b89a", line="ffffff", w=.006)
        s.shape(x, y, a, .115, [(0, -1), (.2, -.1), (0, .5), (-.2, -.1)], "c8fff0")
        s.shape(x, y, a, .115, [(.2, -.1), (.62, -.1), (.42, .5), (0, .5)], "5affc8")
        # Golden threads along the ribs, strung with pearls.
        b = k / n
        s.curve([pt(b, .2), pt(b, 1.02)], .024, gd)
        s.curve([pt(b, .2), pt(b, 1.02)], .015, g)
        for r, q in ((.42, .026), (.6, .034), (.76, .042)):
            s.dot(b, r, q + .009, gd)
            s.dot(b, r, q, "fbfffd")
    for k in range(n):
        s.petal(*pt(k / n, .08), k / n, .28, .17, g, tip=.06)
        s.petal(*pt(k / n, .08), k / n, .24, .13, "f4fffb")
    s.dot(0, 0, .13, g)
    s.dot(0, 0, .1, "ffffff")
    s.ring(1.03, .04, g)
    s.ring(.99, .008, gd)
    return s


ALL = [oilpaper, bosang, mithril, royal, dragonfire, ice, shadow, holy, thunder, blossom,
       dawnwood, crystal, skyking, eclipse, blossomrain, goddess, rainbow, dragon, heaven, mekhala]

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for fn in ALL:
        if len(sys.argv) < 2 or fn.__name__ in sys.argv[1:]:
            fn().save(fn.__name__)
