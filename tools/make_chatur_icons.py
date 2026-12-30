#!/usr/bin/env python3
"""Author the Chatur skill medallions (each class's top skill) in the frame of the Parasol
mage's glass butterfly (tools/make_parasol_icons.py: the god frame, its white ring, four
gems on the rim). Every picture is drawn here from splines, ribbons and feathers: one
silhouette with a dark rim on a calm disc in the class's hue. Standard-library only;
writes assets/icons/skills/<id>.svg.

The golden palm, the four-armed war god and the butterfly are not made here.

Usage: python3 tools/make_chatur_icons.py [OUT_DIR]
"""
from math import sin, cos, pi, hypot, atan2, radians, degrees, sqrt
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_skill_icons as m
import make_parasol_icons as p

INK = "#151c35"


# ---- shapes -----------------------------------------------------------------------------
class Sh:
    """A path of absolute M/L/C/Q/Z commands whose points can be moved, turned and mirrored."""

    def __init__(self, d):
        if isinstance(d, str):
            self.segs = []
            for cmd, body in re.findall(r"([MLCQZ])([^MLCQZ]*)", d):
                n = [float(v) for v in re.findall(r"-?\d*\.?\d+", body)]
                self.segs.append((cmd, list(zip(n[::2], n[1::2]))))
        else:
            self.segs = d

    def map(self, f):
        return Sh([(c, [f(x, y) for x, y in pts]) for c, pts in self.segs])

    def at(self, x=0, y=0, rot=0, s=1, sy=None):
        ca, sa, sy = cos(radians(rot)), sin(radians(rot)), s if sy is None else sy
        return self.map(lambda a, b: (x + a * s * ca - b * sy * sa, y + a * s * sa + b * sy * ca))

    def flip(self):
        return self.map(lambda a, b: (-a, b))

    def d(self):
        return "".join(c + " ".join(f"{x:.1f} {y:.1f}".replace(".0", "") for x, y in pts) for c, pts in self.segs)


def spl(*pts, closed=True):
    """A smooth curve through the points; (x, y, 1) is a corner."""
    n = len(pts)

    def ctrl(i, j, step):
        a, b = pts[i % n], pts[j % n]
        length = hypot(b[0] - a[0], b[1] - a[1])
        if len(a) > 2 or (not closed and i in (0, n - 1)):
            return (a[0] + (b[0] - a[0]) / 3, a[1] + (b[1] - a[1]) / 3)
        q = pts[(i - step) % n]
        dx, dy = b[0] - q[0], b[1] - q[1]
        k = length / 3 / (hypot(dx, dy) or 1)
        return (a[0] + dx * k, a[1] + dy * k)
    segs = [("M", [pts[0][:2]])]
    for i in range(n if closed else n - 1):
        segs.append(("C", [ctrl(i, i + 1, 1), ctrl(i + 1, i, -1), pts[(i + 1) % n][:2]]))
    return Sh(segs + ([("Z", [])] if closed else []))


def poly(*pts):
    return Sh([("M", [pts[0]]), ("L", list(pts[1:])), ("Z", [])])


def stroke(*pts):
    return Sh([("M", [pts[0]]), ("L", list(pts[1:]))])


def oval(x, y, rx, ry=None, rot=0):
    ry, k = rx if ry is None else ry, .5523
    return Sh([("M", [(0, -ry)]), ("C", [(k * rx, -ry), (rx, -k * ry), (rx, 0)]), ("C", [(rx, k * ry), (k * rx, ry), (0, ry)]),
               ("C", [(-k * rx, ry), (-rx, k * ry), (-rx, 0)]), ("C", [(-rx, -k * ry), (-k * rx, -ry), (0, -ry)]), ("Z", [])]).at(x, y, rot)


class Ribbon:
    """A band of changing width along a curve (necks, tails, bodies, claws)."""

    def __init__(self, pts, widths, n=30):
        segs = spl(*pts, closed=False).segs
        raw = []
        for i in range(1, len(segs)):
            a, (b, c, e) = segs[i - 1][1][-1], segs[i][1]
            for j in range(20):
                t = j / 20
                raw.append(tuple((1 - t) ** 3 * a[k] + 3 * t * (1 - t) ** 2 * b[k] + 3 * t * t * (1 - t) * c[k] + t ** 3 * e[k] for k in (0, 1)))
        raw.append(segs[-1][1][-1])
        run = [0]
        for a, b in zip(raw, raw[1:]):
            run.append(run[-1] + hypot(b[0] - a[0], b[1] - a[1]))
        self.raw, self.run, self.widths, self.n, self.length = raw, run, widths, n, run[-1]

    def pos(self, t):
        s = max(0, min(1, t)) * self.length
        i = next((k for k in range(1, len(self.run)) if self.run[k] >= s), len(self.run) - 1)
        a, b = self.raw[i - 1], self.raw[i]
        f = (s - self.run[i - 1]) / ((self.run[i] - self.run[i - 1]) or 1)
        lo, hi = self.raw[max(0, i - 3)], self.raw[min(len(self.raw) - 1, i + 2)]
        return a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, atan2(hi[1] - lo[1], hi[0] - lo[0])

    def w(self, t):
        f = max(0, min(1, t)) * (len(self.widths) - 1)
        i = min(int(f), len(self.widths) - 2)
        u = f - i
        u = u * u * (3 - 2 * u)
        return self.widths[i] + (self.widths[i + 1] - self.widths[i]) * u

    def side(self, t, o):
        """The point at t, o half-widths to the right of the way the ribbon runs."""
        x, y, a = self.pos(t)
        w = self.w(t) * o
        return (x - sin(a) * w, y + cos(a) * w)

    def band(self, o0=-1, o1=1, t0=0, t1=1, n=None):
        n = n or self.n
        ts = [t0 + (t1 - t0) * i / n for i in range(n + 1)]
        one, two = [self.side(t, o0) for t in ts], [self.side(t, o1) for t in reversed(ts)]
        one = [one[0] + (1,)] + one[1:-1] + [one[-1] + (1,)]
        two = [two[0] + (1,)] + two[1:-1] + [two[-1] + (1,)]
        if hypot(one[-1][0] - two[0][0], one[-1][1] - two[0][1]) < .3:
            two = two[1:]
        if hypot(one[0][0] - two[-1][0], one[0][1] - two[-1][1]) < .3:
            two = two[:-1]
        return spl(*(one + two))


def leaf(l, w):
    return Sh(f"M0 2 C{-w} {-l*.18} {-w} {-l*.68} 0 {-l} C{w} {-l*.68} {w} {-l*.18} 0 2Z")


def quill(l, w):
    """A flight feather, blunt at the tip and fuller behind."""
    return Sh(f"M{-w*.35} 2 C{-w} {-l*.3} {-w*1.05} {-l*.78} {-w*.25} {-l} C{w*.7} {-l*.92} {w*1.05} {-l*.45} {w*.35} 2Z")


def tongue(l, w, bend=.35):
    """A lick of flame, bending to the right by `bend` of its length."""
    return Sh(f"M{-w} 0 C{-w*1.15} {-l*.42} {-w*.1} {-l*.55} {l*bend} {-l} C{l*bend*.55} {-l*.62} {w*1.2} {-l*.4} {w} 0Z")


def reach(x, y, rot, r, cy=4):
    """How long a feather from (x, y) turned rot is when it ends on the circle of radius r."""
    dx, dy, y = sin(radians(rot)), -cos(radians(rot)), y - cy
    b = x * dx + y * dy
    return -b + sqrt(max(0, b * b - (x * x + y * y - r * r)))


class Pic:
    """Shapes in drawing order; out() puts one dark rim round all of them."""

    def __init__(self):
        self.items = []

    def add(self, sh, fill, w=2.4, ink=INK, sil=True, op=1):
        self.items.append((sh, fill, ink, w, sil, op))
        return self

    def line(self, sh, color, w=2, op=1, sil=False):
        self.items.append((sh, "none", color, w, sil, op))
        return self

    def join(self, other, x=0, y=0, rot=0, s=1, flip=False):
        for sh, fill, ink, w, sil, op in other.items:
            sh = sh.flip() if flip else sh
            self.items.append((sh.at(x, y, rot, s), fill, ink, round(w * s, 2), sil, op))
        return self

    def out(self, rim=8, glow=None, glow_w=16, glow_op=.5):
        shape = "".join(i[0].d() for i in self.items if i[4])
        res = m.path(shape, glow, glow, glow_w, f'opacity="{glow_op}"') if glow else ""
        res += m.path(shape, INK, INK, rim) if rim else ""
        for sh, fill, ink, w, _, op in self.items:
            res += m.path(sh.d(), fill, ink if w else "none", w, f'opacity="{op}"' if op != 1 else "")
        return res


def stops(cols):
    return "".join(f'<stop offset="{i/(len(cols)-1):.2f}" stop-color="{c}"/>' for i, c in enumerate(cols))


def radial(name, r, *cols, x=0, y=0):
    return f'<radialGradient id="{name}" gradientUnits="userSpaceOnUse" cx="{x}" cy="{y}" r="{r}">{stops(cols)}</radialGradient>'


def linear(name, x1, y1, x2, y2, *cols):
    return f'<linearGradient id="{name}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{stops(cols)}</linearGradient>'


# ---- the twelve pictures ----------------------------------------------------------------
def phoenix():
    """Warrior: the fire phoenix risen, its flight feathers swords, eyes on its tail."""
    defs = (radial("fire", 100, "#a3101c", "#d8241c", "#ff6a1a", "#ffc23c", "#fff2a8", y=0)
            + radial("cover", 66, "#c81c20", "#f0401c", "#ff8a24", "#ffc84a", x=0, y=4)
            + linear("body", 0, -84, 0, 40, "#ffc23c", "#ff7a1c", "#c01a20")
            + radial("steel", 104, "#ff7a1e", "#ff9a30", "#ffd25a", "#fff0b8", "#fff8dc"))
    a = Pic()
    # Tail: five plumes, an eye on each.
    for pts, turn, s in ((((-4, 24), (-24, 42), (-50, 46), (-70, 38)), -72, .9), (((4, 24), (24, 42), (50, 46), (70, 38)), 72, .9),
                         (((-3, 26), (-12, 50), (-28, 64), (-42, 70)), -146, 1.02), (((3, 26), (12, 50), (28, 64), (42, 70)), 146, 1.02), (((0, 26), (1, 44), (0, 60), (0, 70)), 180, 1.1)):
        a.add(Ribbon(pts, [6, 4, 4]).band(), "url(#cover)", 2)
        x, y = pts[-1]
        eye = Pic().add(Sh("M0 12 C-15 6 -16 -12 0 -34 C16 -12 15 6 0 12Z"), "#ff7a1e", 2.4).add(oval(0, -4, 8.4, 11.4), "#ffe07a", 0, sil=False).add(oval(0, -3, 5.6, 7.6), "#a3101c", 0, sil=False).add(oval(-1.2, -5.4, 2, 2.6), "#fff6cf", 0, sil=False)
        a.join(eye, x, y, turn, s)
    wing = Pic()
    wx, wy = 47, -26
    for i, rot in reversed(list(enumerate((11, 28, 45, 62, 79, 96)))):
        bx, by = wx - 1.2 * i, wy + 2.6 * i
        long = reach(bx, by, rot, (105, 107, 107, 106, 102, 95)[i])
        w, g = 7.2, long * .46
        sword = Pic().add(Sh(f"M{-w} 0 L{-w} {-long+18} L0 {-long} L{w} {-long+18} L{w} 0Z"), "url(#steel)", 2.2)
        sword.add(Sh(f"M0 0 L0 {-long+3} L{w-1.2} {-long+18} L{w-1.2} 0Z"), "#f0641c", 0, sil=False, op=.66)
        sword.add(Sh(f"M{-w-4} {-g-2} L{w+4} {-g-2} L{w+2} {-g+4} L{-w-2} {-g+4}Z"), "#c81e20", 1.8)
        wing.join(sword, bx, by, rot)
    for i in range(5):   # the inner wing hangs behind
        t = i / 4
        wing.add(leaf(50 - 10 * t, 10.5).at(40 - 28 * t, -14 + 18 * t, 112 + 30 * t), "url(#fire)", 2)
    for i, rot in reversed(list(enumerate((14, 34, 54, 74, 94, 114, 132)))):
        wing.add(leaf(31 - 1.2 * i, 10).at(45 - 4.4 * i, -24 + 3.8 * i, rot), "url(#cover)", 2)
    for i, rot in reversed(list(enumerate((30, 54, 78, 102, 124, 142)))):
        wing.add(leaf(17, 7.4).at(41 - 5.2 * i, -20 + 4.4 * i, rot), "#ffd24a", 1.8)
    wing.add(Ribbon([(0, 12), (16, 4), (32, -8), (44, -28), (52, -56)], [12, 10, 7.5, 5, 0]).band(), "#ff8a24", 2.2)
    a.join(wing, flip=True).join(wing)
    # Body, the long neck, the head turned to the right.
    for tip, mid, c in (((-41, -64), (-24, -84), "#ff6a1a"), ((-33, -88), (-18, -92), "#ffc23c"), ((-15, -106), (-10, -95), "#ff6a1a")):
        a.add(Ribbon([(2, -75), mid, tip], [3.6, 5, 6.4, 0]).band(), c, 2)
    a.add(spl((0, -22), (15, -6), (15, 14), (0, 38, 1), (-15, 14), (-15, -6)), "url(#body)", 2.6)
    for y, xs in ((23, (0,)), (14, (-6, 6)), (5, (0,))):
        for x in xs:
            a.add(Sh("M-5 -5 C-5 3 -2 6 0 7 C2 6 5 3 5 -5Z").at(x, y), "#ffb636", 1.4, "#a3101c", sil=False)
    neck = Ribbon([(0, 4), (-7, -16), (-11, -36), (-7, -56), (3, -70)], [15, 12, 8, 7, 8])
    a.add(neck.band(), "url(#body)", 2.6)
    a.add(neck.band(-.72, -.2, .3, .97), "#ffe68a", 0, sil=False, op=.9)
    for t, o in ((.14, 0), (.27, .3), (.4, .3), (.53, .3), (.66, .3)):
        x, y = neck.side(t, o)
        k = neck.w(t) / 11
        a.add(Sh("M-6 -5 C-6 3 -2 7 0 8 C2 7 6 3 6 -5Z").at(x, y, 4, k), "#ffb636", 1.4, "#a3101c", sil=False)
    beak = Pic().add(spl((22, -80, 1), (33, -77), (38, -68), (35, -58, 1), (30, -67), (20, -66, 1)), "#fff2a8", 2.2)
    beak.add(spl((-1, -68), (3, -80), (13, -85), (24, -81), (28, -73, 1), (22, -66), (12, -61)), "#ffb636", 2.6)
    beak.add(poly((9, -78), (22, -75.5), (15, -69.5)), INK, 0, sil=False).add(oval(15.4, -74.2, 1.8), "#ffffff", 0, sil=False)
    beak.add(Sh("M7 -74 C3 -70 2 -66 4 -61 C7 -65 10 -67 14 -68Z"), "#d8241c", 0, sil=False)
    a.join(beak, -7, -2)
    return defs, a.out(8, "#ffb040", 15, .35)


def raptor_head(main, brow, eye, beak, beak_light, raven=False):
    """A bird of prey's head from the side, looking to the left; the neck joins at (18, 6)."""
    h = Pic()
    if raven:
        h.add(spl((-12, -11, 1), (-28, -13), (-44, -6), (-57, 9, 1), (-42, 6), (-24, 9), (-10, 12, 1)), beak, 2.6)
        h.add(spl((-12, -10, 1), (-27, -11), (-42, -5), (-52, 5, 1), (-40, 0), (-24, -1), (-12, 1, 1)), beak_light, 0, sil=False)
    else:
        h.add(spl((-11, -10, 1), (-24, -11), (-35, -3), (-36, 14, 1), (-29, 6), (-20, 8), (-9, 9, 1)), beak, 2.6)
        h.add(spl((-12, -8, 1), (-22, -9), (-31, -3), (-33, 5), (-24, -1), (-12, 0, 1)), beak_light, 0, sil=False)
    h.add(spl((-15, -8), (-7, -18), (8, -20), (20, -14), (34, -12, 1), (25, -4), (36, 3, 1), (25, 6), (30, 17, 1), (16, 15), (12, 24, 1), (2, 16), (-9, 13), (-16, 4)), main, 2.8)
    h.add(Sh("M-15 -6 C-10 -15 2 -17 14 -12 C8 -12 6 -10 4 -7 C-2 -3 -8 -3 -15 -6Z"), brow, 1.8, sil=False)
    h.add(Sh("M-12 -4 C-7 -4 -1 -5 4 -7 C4 0 -2 4 -7 3 C-10 2 -12 0 -12 -4Z"), eye, 2, sil=False).add(oval(-5, -1.6, 2, 2.6), INK, 0, sil=False)
    return h


def tiger():
    """Boxer: the flame tiger roars out of the wrapped fist."""
    defs = (radial("mane", 86, "#ffd84a", "#ffb02a", "#ff6a14", "#c8240e", y=-26) + radial("mane2", 66, "#fff0a0", "#ffd84a", "#ff9a1e", y=-26)
            + linear("fur", 0, -74, 0, 34, "#ffb83a", "#ff8a1c", "#e2580e") + linear("wrap", 0, 44, 0, 100, "#fff6e0", "#e8c9a0", "#a8744e"))
    a = Pic()
    claws = Pic()
    # Claw marks: one swipe of three behind the fist.
    for i in range(3):
        c = Ribbon([(103 - 5 * i, 2 + 21 * i), (58, 32 + 20 * i), (0, 50 + 20 * i), (-58, 52 + 18 * i), (-99 + 9 * i, 40 + 20 * i)], [0, 5.5, 7, 5.5, 0])
        claws.add(c.band(), "#ff5a1a", 3, "#6a1206").add(c.band(-.5, .5, .06, .94), "#fff2a0", 0)
    for an, l, x, y in ((-34, 34, -26, 50), (34, 34, 26, 50), (-62, 30, -30, 58), (62, 30, 30, 58)):
        a.add(tongue(l, 11, .3 if an > 0 else -.3).at(x, y, an), "#ff7a1e", 2.4)
    # The fist.
    a.add(spl((-27, 92, 1), (-31, 74), (-38, 56), (-34, 40), (0, 34), (34, 40), (38, 56), (31, 74), (27, 92, 1), (0, 101)), "url(#wrap)", 3)
    for x in (-27, -9, 9, 27):
        a.add(spl((x - 9, 48), (x - 8, 38), (x, 35), (x + 8, 38), (x + 9, 48), (x + 8, 62), (x, 65), (x - 8, 62)), "#fff0d4" if abs(x) < 20 else "#f4d8b0", 2.4)
    a.add(spl((-34, 66), (-20, 61), (2, 63), (12, 69), (4, 77), (-18, 77), (-32, 77)), "#ffe2b8", 2.4)
    a.add(Sh("M-30 84 L30 84 L28 94 C12 100 -12 100 -28 94Z"), "#d8281e", 2.4)
    # The flame mane.
    for an in range(-132, 133, 24):
        s = 1 if an >= 0 else -1
        a.add(tongue(40 if an % 48 else 47, 13, .32 * s).at(40 * sin(radians(an)), -22 - 38 * cos(radians(an)), an), "url(#mane)", 2.4)
    for an in range(-120, 121, 24):
        s = 1 if an >= 0 else -1
        a.add(tongue(24, 10, .32 * s).at(38 * sin(radians(an)), -22 - 36 * cos(radians(an)), an), "url(#mane2)", 0, sil=False)
    # Ears, face.
    for s in (-1, 1):
        a.add(spl((s * 18, -58, 1), (s * 22, -76), (s * 36, -80), (s * 45, -66), (s * 42, -46, 1)), "url(#fur)", 2.8)
        a.add(spl((s * 25, -60, 1), (s * 28, -70), (s * 35, -71), (s * 38, -56, 1)), "#5a1410", 0, sil=False)
    a.add(spl((0, -68), (24, -62), (42, -44), (49, -20), (40, 4), (26, 24), (0, 34), (-26, 24), (-40, 4), (-49, -20), (-42, -44), (-24, -62)), "url(#fur)", 3)
    for s in (-1, 1):   # pale brows and cheeks
        a.add(spl((s * 8, -44, 1), (s * 20, -56), (s * 34, -50), (s * 36, -42, 1), (s * 22, -44)), "#fff0c0", 0, sil=False)
        a.add(spl((s * 48, -18, 1), (s * 34, -14), (s * 28, 4), (s * 30, 18, 1), (s * 41, 2)), "#fff0c0", 0, sil=False)
    # The mouth: jaws wide.
    a.add(spl((0, -8), (24, -8), (31, 4), (25, 22), (0, 31), (-25, 22), (-31, 4), (-24, -8)), "#4a0a10", 2.6, sil=False)
    a.add(spl((0, 12), (12, 15), (15, 24), (0, 28), (-15, 24), (-12, 15)), "#ff5a4a", 0, sil=False)
    for s in (-1, 1):
        a.add(Sh(f"M{s*13} 28 L{s*18} 11 L{s*23} 23Z"), "#fffbe8", 1.6, sil=False)
        a.add(Sh(f"M{s*11} -4 L{s*24} -3 C{s*22} 8 {s*20} 14 {s*17} 20 C{s*14} 13 {s*12} 5 {s*11} -4Z"), "#fffbe8", 1.8, sil=False)
    for x in (-5, 0, 5):
        a.add(poly((x - 2.6, -2), (x + 2.6, -2), (x, 5)), "#fffbe8", .8, sil=False)
    for s in (-1, 1):
        a.add(spl((0, -20), (s * 14, -25), (s * 29, -14), (s * 28, -2), (s * 12, 2), (0, -5)), "#fff6dc", 2.4, sil=False)
        a.add(oval(s * 14, -9, 1.6), INK, 0, sil=False).add(oval(s * 21, -10, 1.6), INK, 0, sil=False)
    a.add(spl((-12, -30), (0, -32), (12, -30), (7, -20), (0, -15), (-7, -20)), "#e8443a", 2.4, sil=False)
    a.add(spl((-9, -30, 1), (-7, -50), (7, -50), (9, -30, 1)), "url(#fur)", 0, sil=False)
    for s in (-1, 1):   # the eyes, then the stripes
        a.add(Sh(f"M{s*10} -31 C{s*16} -40 {s*27} -43 {s*38} -45 C{s*35} -31 {s*22} -26 {s*10} -31Z"), "#fff46a", 2.6, sil=False)
        a.add(oval(s * 23, -35.6, 2.7, 4.4), INK, 0, sil=False)
        a.add(Sh(f"M{s*8} -32 C{s*13} -44 {s*28} -51 {s*44} -53 L{s*38} -43 C{s*28} -41 {s*17} -38 {s*8} -32Z"), INK, 0, sil=False)
        for pts in (((47, -34), (38, -35), (36, -30, 1)), ((50, -18), (37, -20), (35, -13, 1)), ((45, -2), (36, -4), (33, 4, 1))):
            a.add(poly(*[(s * q[0], q[1]) for q in pts]), INK, 1, sil=False)
        a.add(Sh(f"M{s*5} -66 L{s*18} -64 C{s*12} -58 {s*9} -52 {s*8} -46 C{s*6} -54 {s*4} -60 {s*5} -66Z"), INK, 0, sil=False)
    a.add(Sh("M-3.5 -68 L3.5 -68 L0 -44Z"), INK, 0, sil=False)
    return defs, claws.out(0) + a.out(8, "#ffd060", 15, .3)


def rocket():
    """Gunslinger: the sight has locked; a golden rocket and a bolt fall on its middle."""
    defs = (linear("gold2", -16, 0, 16, 0, "#fff4b0", "#ffcf3e", "#e08a14") + linear("red2", -16, 0, 16, 0, "#ff8a6a", "#f0342a", "#a0101c")
            + linear("bolt2", 0, -80, 0, 30, "#ffffd8", "#fff04a", "#ffb81e") + linear("cloud2", 0, -104, 0, -48, "#7f95c8", "#46588c", "#26305c"))
    ringd = lambda r: oval(0, 18, r).d()
    back = m.path(ringd(72), "#3a0c1c", INK, 6, 'opacity=".55"')
    back += m.path(ringd(72), "none", INK, 17) + m.path(ringd(72), "none", "#ffcf3e", 11) + m.path(ringd(73), "none", "#e8261e", 5.5)
    back += m.path(ringd(44), "none", INK, 10) + m.path(ringd(44), "none", "#ff4a30", 5)
    t = Pic()
    for k in range(4):
        t.add(Sh("M-5.5 -84 L5.5 -84 L3 -44 L0 -38 L-3 -44Z").at(0, 18, 90 * k), "#ffcf3e", 2.6)
        t.add(Sh("M-15 -65 L15 -65 L11 -57 L-11 -57Z").at(0, 18, 90 * k + 45), "#ff5a34", 2.4)
    back += t.out(6)
    c = Pic()
    for x, y, r in ((-66, -58, 19), (66, -58, 19), (-44, -74, 23), (42, -76, 23), (0, -82, 27), (-22, -64, 19), (20, -64, 19)):
        c.add(oval(x, y, r, r * .86), "url(#cloud2)", 0)
    for x, y, r in ((-46, -80, 15), (-2, -90, 17), (42, -82, 15)):
        c.add(Sh(f"M{-r} 2 C{-r*.9} {-r*.8} {r*.4} {-r*1.1} {r*.8} {-r*.3}").at(x, y), "none", 0, sil=False).line(Sh(f"M{-r} 2 C{-r*.9} {-r*.8} {r*.4} {-r*1.1} {r*.8} {-r*.3}").at(x, y), "#b9c9f0", 4)
    b = Pic()
    b.add(poly((-62, -66), (-32, -66), (-40, -36), (-20, -39), (-28, -12), (-12, -15), (-4, 24), (-46, -4), (-32, -6), (-60, -26), (-44, -28)), "url(#bolt2)", 2.6)
    r = Pic()
    r.add(Sh("M-12 -48 C-21 -66 -9 -74 -5 -90 C2 -78 7 -80 9 -92 C21 -74 19 -62 12 -48Z"), "#ff7a1e", 2.4)
    r.add(Sh("M-7 -48 C-10 -60 -3 -66 0 -76 C5 -68 10 -60 7 -48Z"), "#fff2a0", 0, sil=False)
    r.add(Sh("M-13 -30 L-33 -54 L-31 -22 L-13 -4Z"), "url(#red2)", 2.6).add(Sh("M13 -30 L33 -54 L31 -22 L13 -4Z"), "#a0101c", 2.6)
    r.add(Sh("M-11 -42 L11 -42 L14 -52 L-14 -52Z"), "#46588c", 2.4)
    r.add(Sh("M-16 -42 L16 -42 C19 -20 19 -4 16 8 L-16 8 C-19 -4 -19 -20 -16 -42Z"), "url(#gold2)", 2.8)
    r.add(Sh("M-16 8 L16 8 C15 26 8 38 0 48 C-8 38 -15 26 -16 8Z"), "url(#gold2)", 2.8).add(Sh("M-16 5 L16 5 L15.6 13 L-15.6 13Z"), "url(#red2)", 2)
    r.add(Sh("M-17 -36 L17 -36 L18 -28 L-18 -28Z"), "url(#red2)", 2).add(oval(0, -11, 8.5), "#fff4b0", 2.4).add(oval(0, -11, 4.6), "#28c0d8", 0, sil=False)
    r.line(Sh("M-11 -24 C-13 -14 -13 -4 -11 4"), "#ffffff", 3.4, .8)
    hit = Pic().add(Sh("M0 -26 L6 -8 L24 -12 L12 2 L22 18 L5 12 L-4 28 L-8 10 L-26 12 L-13 0 L-22 -16 L-5 -10Z").at(0, 20, 8, .92), "#fff8c8", 2.6)
    return defs, back + c.out(8) + b.out(7) + hit.out(6) + Pic().join(r, 19, -20, 27, .96).out(8)


def hawk():
    """Archer: the emerald hawk stoops, its flock behind."""
    defs = (radial("em", 118, "#0a6a48", "#129a58", "#2cd074", "#c8f88a", x=0, y=30)
            + linear("back2", -20, 0, 20, 0, "#1eb468", "#0c7a50", "#0a5a44") + linear("aur", -10, 0, 30, 30, "#fff2a0", "#ffc832", "#e08a14"))
    h = Pic()
    for rot in (-30, 30, -15, 15, 0):   # tail fan
        h.add(quill(56, 9.5).at(0, -26, rot), "#1c9e5c" if rot else "#2cc070", 2.2).add(Sh("M-8 -40 L8 -40 L5 -50 L-5 -50Z").at(0, -26, rot), "#ffc832", 0, sil=False)
    wing = Pic()
    wx, wy = 50, 22
    for i in range(5):
        t = i / 4
        wing.add(quill(66 - 14 * t, 9.5).at(40 - 28 * t, 18 - 10 * t, 4 - 8 * t), ("#0f8a56", "#18a862")[i % 2], 2.2)
    for i, rot in enumerate((66, 53, 41, 29, 17, 6)):
        bx, by = wx - 1.6 * (5 - i) * .4, wy - 1.5 * i
        long = reach(bx, by, rot, (99, 103, 105, 106, 105, 101)[i], 0)
        wing.add(quill(long, 9.4).at(bx, by, rot), "url(#em)", 2.4)
        wing.line(stroke((0, -20), (0, -long + 7)).at(bx, by, rot), "#0a6a48", 1.8)
    for i, rot in enumerate((58, 42, 27, 14, 4, -4)):
        wing.add(leaf(36, 9.5).at(50 - 7.4 * i, 21 - 2.6 * i, rot), "#36d07a", 2)
    for i, rot in enumerate((52, 34, 18, 6, -4)):
        wing.add(leaf(18, 7).at(49 - 9 * i, 22 - 2.6 * i, rot), "#ffd24a", 1.8)
    wing.add(Ribbon([(4, 10), (22, 20), (42, 30), (56, 22), (66, 8)], [8, 7, 6, 4, 0]).band(), "url(#aur)", 2.4)
    h.join(wing).join(wing, flip=True)
    h.add(spl((0, -36), (13, -16), (15, 8), (11, 32), (0, 42), (-11, 32), (-15, 8), (-13, -16)), "url(#back2)", 2.8)
    for y, xs in ((-14, (0,)), (-5, (-6, 6)), (4, (0,)), (13, (-6, 6))):
        for x in xs:
            h.add(Sh("M-5 4 C-5 -4 -2 -7 0 -8 C2 -7 5 -4 5 4Z").at(x, y), "#4ae08a", 1.4, "#0a5a44", sil=False)
    claws = Pic()
    for x, y, r in ((-6, 40, 24), (14, 30, 4)):   # talons thrown forward
        t = Pic().add(Ribbon([(0, -6), (0, 8), (0, 20)], [7, 5, 4.4]).band(), "#ffc832", 2.2)
        for an in (-34, 0, 34):
            t.add(Ribbon([(0, 18), (13 * sin(radians(an)), 28), (13 * sin(radians(an)) - 2, 38)], [3.8, 3.4, 0]).band(), "#fff2a0", 1.8)
        claws.join(t, x, y, r)
    small = Pic().add(Sh("M0 20 C-5 14 -6 9 -7 5 C-18 6 -28 -2 -36 -20 C-26 -13 -16 -10 -7 -9 L-9 -28 L0 -21 L9 -28 L7 -9 C16 -10 26 -13 36 -20 C28 -2 18 6 7 5 C6 9 5 14 0 20Z"), "#ffd24a", 2.4)
    small.add(Sh("M0 14 C-4 8 -4 -4 -4 -18 L0 -15 L4 -18 C4 -4 4 8 0 14Z"), "#1c9e5c", 0, sil=False)
    flock = Pic()
    for x, y, s, r in ((-80, -28, .74, 40), (-46, -80, .56, 45), (84, -42, .66, 50), (36, 86, .8, 45), (82, 60, .56, 45)):
        flock.join(small, x, y, r, s)
    head = raptor_head("url(#aur)", "#0c7a50", "#ff5a2a", "#33405e", "#8a9cc4")
    return defs, flock.out(5) + claws.out(7) + Pic().join(h, 5, -7, 45, .88).out(8, "#f4ffb0", 14, .4) + Pic().join(head, -41, 38, -34, 1.02).out(8)


def fox():
    """Summoner: the nine-tailed fox sits before its fan of tails, blue foxfire at its feet."""
    defs = (radial("tail", 104, "#a884c8", "#d9c0e6", "#fbf2fc", "#ffffff", y=36) + radial("tip", 122, "#ffc24a", "#ffb03a", "#ff7a1e", "#ee2f18", y=30)
            + linear("furw", 0, -50, 0, 90, "#ffffff", "#f6ecfa", "#c9add8"))
    a = Pic()

    def tail(long, w):
        t = Pic()
        t.add(Sh(f"M0 4 C{-w*.5} {-long*.2} {-w*1.35} {-long*.55} {-w*.6} {-long*.82} C{-w*.35} {-long*.93} {-w*.1} {-long*.97} {w*.25} {-long} C{w*.3} {-long*.93} {w*.95} {-long*.86} {w*1.05} {-long*.62} C{w*1.1} {-long*.4} {w*.4} {-long*.2} 0 4Z"), "url(#tail)", 2.6)
        t.add(Sh(f"M{-w*.98} {-long*.6} C{-w*.9} {-long*.74} {-w*.75} {-long*.8} {-w*.6} {-long*.82} C{-w*.35} {-long*.93} {-w*.1} {-long*.97} {w*.25} {-long} C{w*.3} {-long*.93} {w*.95} {-long*.86} {w*1.05} {-long*.6} L{w*.62} {-long*.7} L{w*.36} {-long*.5} L{w*.02} {-long*.68} L{-w*.34} {-long*.48} L{-w*.56} {-long*.68}Z"), "url(#tip)", 1.6)
        return t
    cy = 38
    for rot in (-92, 92, -46, 46, 0, -69, 69, -23, 23):
        a.join(Pic().join(tail(reach(0, cy, abs(rot), 102), 15.5), 0, cy, abs(rot)), flip=rot < 0)
    # The body.
    a.add(spl((-20, 40), (-30, 64), (-29, 84), (-12, 92), (12, 92), (29, 84), (30, 64), (20, 40), (0, 30)), "url(#furw)", 2.8)
    for s in (-1, 1):
        a.add(spl((s * 4, 62), (s * 6, 80), (s * 3, 91), (s * 14, 95), (s * 18, 88), (s * 15, 74), (s * 14, 60)), "#ffffff", 2.4)
        a.line(Sh(f"M{s*8} 93 L{s*8} 88 M{s*12.5} 93 L{s*12.5} 88"), "#8a4a78", 1.6)
    a.add(poly((-20, 38), (20, 38), (12, 56), (6, 52), (0, 66), (-6, 52), (-12, 56)), "#ff7a2a", 2.2)
    # The head: great ears, red marks of the fox mask, gold eyes.
    for s in (-1, 1):
        a.add(spl((s * 10, -26, 1), (s * 24, -52), (s * 40, -68, 1), (s * 44, -38), (s * 36, -6, 1)), "#ee3a1c", 2.8)
        a.add(spl((s * 20, -26, 1), (s * 28, -44), (s * 36, -54, 1), (s * 38, -34), (s * 33, -16, 1)), "#3a1430", 0, sil=False)
        a.add(spl((s * 20, -26, 1), (s * 27, -30), (s * 31, -38), (s * 33, -26), (s * 33, -16, 1)), "#fff4fa", 0, sil=False)
    a.add(spl((0, -30), (22, -27), (37, -10), (50, 10, 1), (37, 14), (34, 24, 1), (22, 27), (10, 40), (0, 44), (-10, 40), (-22, 27), (-34, 24, 1), (-37, 14), (-50, 10, 1), (-37, -10), (-22, -27)), "url(#furw)", 3)
    a.add(spl((0, -31, 1), (9, -24), (6, -8), (0, 4, 1), (-6, -8), (-9, -24)), "#ee2f18", 0, sil=False).add(spl((0, -22, 1), (3.4, -16), (0, -7, 1), (-3.4, -16)), "#ffc24a", 0, sil=False)
    for s in (-1, 1):
        a.add(Sh(f"M{s*9} 12 C{s*13} -3 {s*26} -6 {s*40} -8 C{s*36} 7 {s*24} 17 {s*9} 12Z"), "#e0281c", 0, sil=False)
        a.add(Sh(f"M{s*11} 10 C{s*15} 0 {s*24} -2 {s*33} -2 C{s*30} 8 {s*21} 14 {s*11} 10Z"), "#ffd84a", 2.4, sil=False)
        a.add(oval(s * 21, 4.4, 2.6, 5), INK, 0, sil=False)
        a.add(Sh(f"M{s*28} 17 L{s*42} 13 L{s*31} 21Z"), "#ff7a2a", 0, sil=False)
    a.add(spl((-6, 27), (0, 25), (6, 27), (0, 34)), INK, 0, sil=False).line(Sh("M0 33 L0 37 M0 37 C-3 41 -7 40 -9 37 M0 37 C3 41 7 40 9 37"), INK, 2)
    f = Pic()
    for s in (-1, 1):
        f.add(Sh("M0 24 C-18 24 -22 8 -14 -6 C-12 4 -6 0 -6 -10 C-6 -24 2 -30 0 -44 C14 -32 12 -20 12 -12 C16 -16 16 -20 15 -24 C26 -8 22 24 0 24Z").at(s * 60, 76, 0, s * .68, .68), "url(#fire9)", 2.6)
        f.add(Sh("M0 20 C-11 18 -11 6 -4 -2 C-2 6 4 -2 2 -14 C14 0 12 18 0 20Z").at(s * 60, 76, 0, s * .68, .68), "#eaffff", 0, sil=False)
    defs += linear("fire9", 0, 44, 0, 94, "#1a52e8", "#38b0ff", "#a8f4ff")
    return defs, a.out(8, "#ffffff", 14, .22) + f.out(7)


def moon():
    """Moon maiden: eight crescent blades locked round a night-blue moon with silver seas."""
    defs = (radial("night", 74, "#2a48b8", "#142a86", "#0a1450", x=16, y=16)
            + radial("silver", 90, "#8fb0ea", "#c4d8fa", "#f4f9ff", x=20, y=20))
    a = Pic()
    a.add(oval(0, 4, 70), "#c87a18", 3).add(oval(0, 4, 66), "url(#night)", 2.6)
    blades = Pic()
    for k in range(8):
        c = Pic().add(Sh("M-33 20 C-32 -30 32 -30 33 20 C20 -6 -20 -6 -33 20Z"), "#ffc93e", 2.6)
        c.add(Sh("M-28 6 C-21 -21 21 -21 28 6 C18 -13 -18 -13 -28 6Z"), "#fff8d0", 0, sil=False)
        an = 45 * k + 22.5
        blades.join(c, 83 * sin(radians(an)), 4 - 83 * cos(radians(an)), an + 9, 1)
    # Silver seas and the lit limb.
    a.add(Sh("M-34 -56 C-70 -34 -80 24 -46 58 C-26 76 4 76 18 70 C-22 62 -46 34 -46 2 C-46 -22 -42 -42 -34 -56Z").at(3.5, 1.5, 0, .84), "url(#silver)", 0, sil=False)
    a.add(spl((-20, -34), (0, -46), (20, -40), (24, -26), (8, -20), (4, -8), (-12, -4), (-24, -14)), "#9dbcf0", 2, "#e8f1ff", sil=False)
    a.add(spl((-10, -28), (4, -36), (14, -30), (0, -22), (-8, -16)), "#5a80d0", 0, sil=False)
    a.add(spl((20, 14), (36, 4), (50, 10), (48, 26), (34, 32), (26, 44), (12, 42), (10, 26)), "#9dbcf0", 2, "#e8f1ff", sil=False)
    a.add(spl((26, 20), (38, 14), (40, 22), (26, 32), (20, 30)), "#5a80d0", 0, sil=False)
    a.add(oval(46, -20, 8), "none", 2.6, "#c4d8fa", sil=False).add(oval(46, -20, 2.6), "#e8f1ff", 0, sil=False)
    a.add(oval(-14, 28, 6), "none", 2.4, "#c4d8fa", sil=False).add(oval(-22, 12, 2.4), "#e8f1ff", 0, sil=False)
    return defs, a.out(8) + blades.out(7, "#f4f9ff", 13, .4)


def ice_fire():
    """Mage: the ice mountain and the fireball meet, half the world blue and half orange."""
    defs = (linear("trail", 20, -30, 96, -96, "#ffd24a", "#ff7a1e", "#d8240e")
            + linear("ice1", -60, -40, -20, 90, "#f2fdff", "#a8ecff", "#4ab0f4") + linear("ice2", -40, -30, 0, 90, "#6cc8fa", "#2a78dc", "#173f9c"))
    split = m.path("M-64 -62 C-30 -40 -30 -14 0 4 C30 22 30 44 62 66 A91 91 0 0 0 64 -62 A91 91 0 0 0 -64 -62Z", "url(#hot)", "none", 0)
    defs += radial("hot", 96, "#ff9a3a", "#c8401a", "#5a1418", x=30, y=-30)
    f = Pic()
    f.add(Sh("M-16 -34 C-10 -58 6 -70 22 -76 C28 -84 26 -92 30 -100 C38 -92 46 -90 58 -101 C62 -90 70 -85 86 -86 C80 -74 84 -66 101 -56 C90 -52 86 -44 91 -26 C80 -32 76 -22 66 -8 C54 10 24 18 4 10 C-12 4 -20 -14 -16 -34Z"), "url(#trail)", 2.8)
    f.add(Sh("M-10 -30 C-6 -50 10 -62 26 -66 C34 -72 38 -78 40 -86 C48 -76 56 -76 71 -76 C68 -64 74 -58 86 -52 C76 -50 74 -40 66 -24 C56 -2 26 12 8 4 C-6 0 -12 -14 -10 -30Z"), "#ffd24a", 0, sil=False)
    rock = spl((-1, -30), (4, -46), (18, -55), (34, -56, 1), (47, -48), (56, -33, 1), (54, -18), (43, -5, 1), (28, 0), (12, -3, 1), (2, -13))
    f.add(rock, "#7a1c14", 2.6, sil=False).add(spl((1, -30), (6, -44), (19, -53), (32, -53, 1), (28, -42), (12, -34), (8, -18, 1)), "#b83a1a", 0, sil=False)
    f.line(Sh("M-2 -22 L10 -26 L18 -36 L32 -34 L42 -44 L50 -43 M18 -36 L15 -50 L20 -55 M10 -26 L18 -14 L12 -3 M32 -34 L37 -20 L30 -10 L34 -1 M37 -20 L55 -22"), "#ff8a1e", 5.4)
    f.line(Sh("M-2 -22 L10 -26 L18 -36 L32 -34 L42 -44 L50 -43 M18 -36 L15 -50 L20 -55 M10 -26 L18 -14 L12 -3 M32 -34 L37 -20 L30 -10 L34 -1 M37 -20 L55 -22"), "#fff2a0", 2.2)
    i = Pic()

    def spire(tip, left, right, mid):
        i.add(poly(tip, right, mid, left), "url(#ice2)", 2.8)
        i.add(poly(tip, mid, left), "url(#ice1)", 0, sil=False)
        i.line(stroke(tip, mid), "#ffffff", 1.8)
    spire((-76, 2), (-88, 50), (-52, 66), (-70, 62))
    spire((46, 34), (18, 84), (58, 82), (38, 86))
    spire((-54, -36), (-78, 58), (-30, 74), (-54, 72))
    spire((-14, -18), (-44, 84), (20, 86), (-14, 92))
    spire((-44, 32), (-72, 70), (-28, 90), (-50, 88))
    spire((20, 36), (0, 88), (40, 90), (18, 96))
    i.line(Sh("M-20 10 L-30 40 M-60 -4 L-66 26 M-6 34 L4 60"), "#ffffff", 2.4, .8)
    hit = Pic().add(Sh("M0 -30 L6 -10 L26 -20 L14 0 L30 10 L10 11 L8 30 L-3 13 L-20 24 L-13 6 L-32 0 L-13 -6 L-18 -24 L-4 -12Z").at(-10, -14, 6, 1), "#fffbe0", 2.8)
    sh = Pic()
    for x, y, r, s, c in ((-34, -58, -30, 1, "#a8ecff"), (-12, -66, 10, .8, "#ffd24a"), (56, 14, 110, .9, "#a8ecff"), (72, 34, 130, .8, "#ff9a3a"), (-62, -62, -50, .7, "#6cc8fa")):
        sh.add(poly((0, -10), (5, 2), (0, 9), (-5, 2)).at(x, y, r, s * 1.1), c, 2.2)
    return defs, split + f.out(8) + i.out(8) + hit.out(6) + sh.out(4)


def petals():
    """Assassin: black-red petals whirl round a red-eyed shade; one crimson cut."""
    defs = linear("shade", 0, -60, 0, 80, "#2c0a1c", "#12040e", "#080208")
    a = Pic()

    def petal(dark):
        q = Pic().add(Sh("M-34 8 C-22 -14 8 -20 32 -4 C24 0 14 2 8 9 C-2 17 -20 16 -34 8Z"), "#160410" if dark else "#c8142c", 2.2)
        q.add(Sh("M-31 7 C-20 -12 6 -17 28 -4.6 C10 -10 -14 -6 -31 7Z"), "#f0283c" if dark else "#ff8a80", 0, sil=False)
        q.line(Sh("M-22 8 C-10 4 2 0 14 -1"), "#5a0a1c", 1.8)
        return q
    for k in range(11):
        an = 360 / 11 * k + 8
        a.join(petal(k % 2 == 0), (84 + 4 * (k % 3)) * sin(radians(an)), 4 - (84 + 4 * (k % 3)) * cos(radians(an)), an + 20, .92)
    for k in range(9):
        an = 40 * k + 26
        a.join(petal(k % 3 != 0), 62 * sin(radians(an)), 4 - 62 * cos(radians(an)), an + 26, .82)
    s = Pic()
    s.add(spl((0, -64, 1), (17, -48), (24, -26), (22, -10), (44, 4), (56, 34), (48, 78, 1), (34, 66), (24, 86, 1), (10, 72), (0, 90, 1), (-10, 72), (-24, 86, 1), (-34, 66), (-48, 78, 1), (-56, 34), (-44, 4), (-22, -10), (-24, -26), (-17, -48)), "url(#shade)", 3)
    s.add(spl((0, -44), (13, -32), (15, -18), (8, -4), (0, 0), (-8, -4), (-15, -18), (-13, -32)), "#050106", 0, sil=False)
    s.line(Sh("M0 -58 C12 -46 19 -34 19 -14 M-20 -14 C-28 -4 -40 4 -46 22 M20 -14 C28 -4 40 4 46 22"), "#a01a34", 2.6)
    for q in (-1, 1):
        s.add(Sh(f"M{q*2.5} -17 C{q*6} -23 {q*11} -26 {q*15} -27 C{q*14.5} -20 {q*9} -14 {q*2.5} -17Z"), "#ff2a3c", 0, sil=False)
        s.add(oval(q * 8.6, -20, 2), "#fff0c0", 0, sil=False)
    c = Pic()
    c.add(Sh("M-108 58 C-50 48 50 14 108 -44 C62 34 -40 72 -108 58Z"), "#ff1e3c", 2.8)
    c.add(Sh("M-92 57 C-44 48 48 18 92 -26 C52 26 -36 62 -92 57Z"), "#fff0ee", 0, sil=False)
    f = Pic()
    for x, y, r, k in ((-50, 74, 214, .8), (62, 50, 136, .8), (12, 88, 184, .7)):
        f.join(petal(False), x, y, r, k)
    return defs, a.out(6) + s.out(8, "#ff5a5a", 16, .55) + c.out(6) + f.out(5)


def harp():
    """Bard: the golden swan harp; one of its strings has left it as a blade."""
    defs = (linear("swan", -80, -60, 60, 80, "#fff6bc", "#ffce46", "#f0a020", "#b8641a") + linear("board", -60, 0, 40, 90, "#ff8ad8", "#e0349e", "#8a1878")
            + radial("feath", 112, "#c86a14", "#f09a20", "#ffc83c", "#fff2a8", x=8, y=4))
    a = Pic()
    frame = Ribbon([(38, 80), (4, 84), (-28, 70), (-44, 36), (-46, -10), (-38, -52), (-12, -80), (16, -80), (34, -62)], [6, 11, 13, 11, 8, 6.5, 6, 6, 6.5], n=44)
    # The swan's wing: flight feathers down the outer side, coverts over them.
    for k in range(11):
        t = .72 - .058 * k
        x, y, an = frame.pos(t)
        rot = degrees(an) + 52 - 3 * k
        a.add(quill(reach(x, y, rot, 100 + 4 * (k % 2)), 10.5).at(x, y, rot), "url(#feath)", 2.4)
    for k in range(11):
        t = .70 - .058 * k
        x, y, an = frame.pos(t)
        a.add(leaf(27, 8.5).at(x, y, degrees(an) + 52 - 3 * k), "#ffe07a", 1.8)
    strings = Pic()
    for k, c in enumerate(("#ff4a5a", "#ffa02a", "#ffee4a", "#4ae87a", "#4ad4ff")):
        x = -30 + 13.5 * k
        top, end = (-60, -76, -80, -80, -72)[k], (66, 76, 82, 82, 80)[k]
        strings.add(poly((x - 4.2, top), (x + 4.2, top), (x + 4.2, end), (x - 4.2, end)), c, 1.8)
        strings.line(stroke((x - 1.4, top), (x - 1.4, end)), "#ffffff", 2, .8)
    # The painted sounding board fills the lower corner.
    a.add(spl((-40, 4, 1), (-24, 34), (2, 54), (36, 66, 1), (38, 80), (4, 84), (-28, 70), (-44, 36)), "url(#board)", 2.8)
    a.line(Sh("M-34 30 C-24 54 -2 68 26 72"), "#ffd6f4", 2.6)
    a.add(frame.band(), "url(#swan)", 3)
    a.line(frame_line(frame, -.35, .42, .97), "#fffbe0", 2.8, .9)
    a.add(oval(38, 77, 10), "url(#swan)", 2.6).add(oval(38, 77, 4), "#e0349e", 1.8, sil=False)
    # The swan's head bends to the strings: black mask, slim golden bill, a crest of plumes.
    for tip, mid in (((-3, -104), (10, -97)), ((17, -109), (22, -97))):
        a.add(Ribbon([(29, -76), mid, tip], [3.2, 4.2, 0]).band(), "#ffe07a", 2)
    a.add(spl((42, -73, 1), (55, -63), (66, -44, 1), (53, -48), (41, -56, 1)), "#ff8a1e", 2.4).line(Sh("M46 -62 L60 -51"), "#a83a10", 1.8)
    a.add(spl((19, -74), (28, -81), (39, -79), (47, -71, 1), (47, -60), (42, -53, 1), (32, -54), (25, -60)), "url(#swan)", 2.8)
    a.add(poly((37, -72), (49, -69), (44, -55), (40, -61)), INK, 0, sil=False).add(oval(36, -69, 3), INK, 0, sil=False).add(oval(36.8, -70, 1.2), "#ffffff", 0, sil=False)
    b = Pic()
    b.add(Sh("M44 -38 C116 -14 112 62 42 100 C78 56 80 6 44 -38Z"), "#2aa8ff", 3)
    b.add(Sh("M56 -26 C106 0 103 56 55 88 C84 52 86 12 56 -26Z"), "#7af0e8", 0, sil=False)
    b.add(Sh("M64 -16 C100 8 98 50 63 78 C88 50 90 18 64 -16Z"), "#ffffff", 0, sil=False)
    return defs, strings.out(0) + a.out(8, "#fff0b0", 14, .3) + b.out(8)


def frame_line(rib, o, t0, t1, n=16):
    return spl(*[rib.side(t0 + (t1 - t0) * i / n, o) for i in range(n + 1)], closed=False)


def dragon():
    """Defender: the jade-and-gold dragon lies coiled round the shield."""
    defs = (radial("jade", 92, "#0a5a48", "#0c7a58", "#12a068", "#4ad896", y=12) + linear("head", 0, -34, 0, 26, "#8cf5c0", "#22b87c", "#0b6a50")
            + linear("sh1", -30, -20, 30, 60, "#fff3b0", "#ffc832", "#b8701a") + linear("sh2", -24, -20, 24, 60, "#8af5e0", "#1a9a9a", "#0c4a66"))
    a = Pic()
    # The shield in the middle.
    shield = lambda k: Sh("M0 -44 C14 -36 28 -34 38 -34 C40 2 30 32 0 50 C-30 32 -40 2 -38 -34 C-28 -34 -14 -36 0 -44Z").at(0, 14, 0, k)
    sd = Pic().add(shield(1.0), "url(#sh1)", 3).add(shield(.77), "url(#sh2)", 2.4, sil=False)
    sd.add(poly((0, -10), (14, 14), (0, 40), (-14, 14)), "#fff3b0", 2.2, sil=False).add(poly((0, 0), (7, 14), (0, 30), (-7, 14)), "#1a9a9a", 0, sil=False)
    # The body: once round, the tail out at the right.
    pts = []
    for k in range(17):
        an = -14 - 20.6 * k
        r = 70 + (9 if k > 14 else 0) + (6 if k > 15 else 0)
        pts.append((r * sin(radians(an)), 14 - r * cos(radians(an))))
    body = Ribbon(pts, [15, 17, 18, 18.5, 18.5, 18, 16, 12, 6, 0], n=60)
    for k in range(20):   # the crest down its back
        t = .03 + .047 * k
        q = body.side(t, .7)
        x, y, an = body.pos(t)
        l = body.w(t) * 1.05
        a.add(tongue(l * 1.1, 7.5, .6).at(q[0], q[1], degrees(an) + 180 - 28), "#ffd24a", 2)
    a.add(body.band(), "url(#jade)", 3)
    a.add(body.band(-.96, -.42, 0, .97), "#eafcd8", 1.6, sil=False)
    for k in range(34):
        t = .015 + .028 * k
        a.line(stroke(body.side(t, -.95), body.side(t, -.42)), "#4aa884", 1.6)
    for row, o in ((0, -.12), (1, .3), (0, .72)):
        for k in range(30):
            t = .02 + .031 * (k + .5 * row)
            if t > .93:
                continue
            x, y, an = body.pos(t)
            q = body.side(t, o)
            k2 = body.w(t) / 18.5
            a.add(Sh("M-5 -4 C1 -5 6 -2 7 0 C6 2 1 5 -5 4").at(q[0], q[1], degrees(an) + 180, k2), "none", 1.4, "#ffd24a", sil=False)
    # The head over the top of the ring, looking to the right.
    h = Pic()
    for x, y, r, l in ((-14, 12, -138, 30), (-20, 8, -120, 38), (-24, 0, -100, 44), (-24, -8, -80, 42)):
        h.add(leaf(l, 10).at(x, y, r), "#f4fff0", 2.2).line(stroke((0, -4), (0, -l * .75)).at(x, y, r), "#ffc832", 2)
    for dx, dy, tone in ((14, 0, "#d08a1e"), (0, 0, "#ffc832")):   # antlers, the far one behind
        for pts, ws in ((((-7, -14), (-13, -30), (-30, -38), (-50, -40)), [5, 4.8, 4, 0]), (((-16, -31), (-14, -44), (-22, -56)), [4, 3.6, 0]), (((-31, -38), (-34, -48), (-44, -55)), [3.6, 3, 0])):
            h.add(Ribbon([(x + dx, y + dy) for x, y in pts], ws).band(), tone, 2)
    h.add(spl((-20, 4, 1), (0, 8), (18, 14), (33, 12), (36, 19), (22, 27), (0, 24), (-16, 18)), "#16906a", 2.6)
    h.add(spl((-14, 4, 1), (8, 6), (34, 4, 1), (32, 14), (12, 16)), "#8a1828", 0, sil=False)
    h.add(spl((-30, 2), (-26, -14), (-10, -22), (4, -18, 1), (12, -13), (26, -14), (34, -20), (43, -12), (44, -1), (38, 6), (20, 5), (2, 7), (-14, 14), (-26, 12)), "url(#head)", 3)
    for x in (12, 21, 30, 38):
        h.add(poly((x - 3, 4), (x + 3, 4), (x, 12)), "#fffbe8", 1.2, sil=False)
    for x in (16, 26, 33):
        h.add(poly((x - 2.4, 16), (x + 2.4, 16), (x, 9)), "#fffbe8", 1, sil=False)
    h.add(Sh("M-8 -6 C-2 -14 8 -14 14 -8 C8 -2 -2 -1 -8 -6Z"), "#ffe23a", 2.2, sil=False).add(oval(4, -7.6, 2.2, 3.6), INK, 0, sil=False)
    h.add(Sh("M-14 -10 C-4 -22 8 -18 17 -9 L14 -14 C8 -24 -6 -28 -14 -10Z"), "#ffc832", 1.8, sil=False)
    h.add(oval(37, -11, 2.4, 1.8), INK, 0, sil=False).line(Sh("M-20 0 C-14 4 -4 4 4 1 M14 -6 C22 -8 28 -8 32 -12"), "#0b6a50", 2)
    w = Pic()
    for pts_ in (((38, -6), (56, -12), (62, 4), (52, 20), (60, 34)), ((28, 24), (32, 36), (24, 44), (28, 54))):
        w.add(Ribbon(list(pts_), [2.4, 2.4, 2.2, 0]).band(), "#ffd24a", 1.6)
    h.join(w)
    return defs, sd.out(8) + a.out(8, "#eafff0", 14, .25) + Pic().join(h, 5, -41, 8, 1.06).out(8)


def raven():
    """Dark lord: the emperor's raven falls out of the sky with its wings wide."""
    defs = (radial("blk", 108, "#3a1a78", "#1c0a40", "#12062c", "#2c1266", y=20)
            + linear("gold3", 0, -30, 0, 60, "#fff2a8", "#ffc832", "#c07414"))
    a = Pic()
    for rot in (-34, 34, -17, 17, 0):
        a.add(quill(50, 9.5).at(0, -30, rot), "#1c0a40", 2.2).line(stroke((0, -8), (0, -42)).at(0, -30, rot), "#8a4dff", 2)
    wing = Pic()
    wx, wy = 52, -14
    for i, rot in reversed(list(enumerate((28, 43, 58, 73, 88, 104)))):
        bx, by = wx - 2 * i, wy + 2.4 * i
        long = reach(bx, by, rot, (104, 105, 105, 104, 101, 96)[i])
        wing.add(quill(long, 9.4).at(bx, by, rot), "#140730", 2.2, "#9a6aff")
    for i in range(6):
        t = i / 5
        wing.add(quill(46 - 8 * t, 9.5).at(44 - 32 * t, 0 + 12 * t, 118 + 34 * t), "#1c0a40", 2, "#6a3cc8")
    for i, rot in reversed(list(enumerate((22, 42, 62, 82, 102, 122, 140)))):
        wing.add(leaf(27, 9).at(50 - 5.4 * i, -10 + 3 * i, rot), "#4a22a0", 2, "#12062c")
    for i in range(6):
        wing.add(leaf(14, 6.5).at(48 - 7 * i, -8 + 4 * i, 60 + 16 * i), "#7a44dc", 1.6, "#12062c")
    wing.add(Ribbon([(6, 22), (24, 8), (42, -6), (54, -26)], [8, 6.5, 6, 1]).band(), "url(#gold3)", 2.4)
    a.join(wing).join(wing, flip=True)
    a.add(spl((0, -34), (15, -14), (19, 12), (13, 34), (0, 42), (-13, 34), (-19, 12), (-15, -14)), "url(#blk)", 2.8)
    for y, xs in ((-14, (0,)), (-5, (-7, 7)), (4, (0,))):
        for x in xs:
            a.add(Sh("M-6 4 C-6 -4 -2 -8 0 -9 C2 -8 6 -4 6 4Z").at(x, y), "#5a2cb8", 1.6, "#12062c", sil=False)
    a.add(Sh("M-18 8 L0 17 L18 8 L16 21 L0 32 L-16 21Z"), "url(#gold3)", 2.4).add(poly((0, 13), (6, 21), (0, 29), (-6, 21)), "#ff3a5a", 1.8, sil=False)
    head = raptor_head("#2c1266", "url(#gold3)", "#ff2a4a", "#171226", "#8a78c0", raven=True)
    head.add(Sh("M-25 -13 L-18 -12 L-16 11 L-22 10Z"), "url(#gold3)", 1.8, sil=False)
    return defs, a.out(8, "#f0d0ff", 14, .55) + Pic().join(head, 8, 50, -42, 1.12).out(8, "#f0d0ff", 14, .4)


def fort():
    """Mechanic: the walking fortress, four legs, cannon at each shoulder, gold plumes."""
    defs = (linear("hull", 0, -30, 0, 50, "#5ad0e4", "#1a86ac", "#0c3e66") + linear("brass", 0, -40, 0, 60, "#fff0a0", "#ffc232", "#b8661a")
            + linear("barrel", 0, -14, 0, 14, "#7ae0ee", "#1a86ac", "#0a3256") + linear("plume", 0, -60, 0, 0, "#fff6b8", "#ffc832", "#e08a1a"))
    a = Pic()
    st = Pic()
    for x, y, r in ((-44, -78, 12), (-58, -72, 9), (44, -78, 12), (58, -72, 9)):
        st.add(oval(x, y, r), "#fff0dc", 0)
    # Hind legs.
    for s in (-1, 1):
        a.add(poly((s * 8, 30), (s * 28, 30), (s * 30, 58), (s * 12, 58)), "#11507e", 2.4).add(poly((s * 9, 54), (s * 32, 54), (s * 32, 63), (s * 10, 63)), "#d08a24", 2.2)
        a.add(poly((s * 11, 63), (s * 31, 63), (s * 35, 78), (s * 8, 78)), "#11507e", 2.4).add(poly((s * 7, 76), (s * 36, 76), (s * 36, 84), (s * 7, 84)), "#d08a24", 2.2)
        a.add(poly((s * 30, -34), (s * 42, -30), (s * 44, -58), (s * 34, -58)), "#1a86ac", 2.4).add(poly((s * 31, -64), (s * 47, -64), (s * 46, -56), (s * 32, -56)), "url(#brass)", 2.2)
    # Plumes on the crown.
    for rot in (-66, 66, -44, 44, -22, 22, 0):
        a.add(quill(56 - abs(rot) * .16, 10).at(0, -42, rot), "url(#plume)", 2.4).line(stroke((0, -12), (0, -44 + abs(rot) * .16)).at(0, -42, rot), "#c87a18", 2)
    # Shoulder cannon.
    for s in (-1, 1):
        g = Pic()
        g.add(Sh("M-20 -13 L22 -11 L22 11 L-20 13Z"), "url(#barrel)", 2.6).add(Sh("M18 -15 L32 -16 L32 16 L18 15Z"), "url(#brass)", 2.6).add(Sh("M-8 -14 L0 -14 L0 14 L-8 14Z"), "url(#brass)", 2)
        g.add(oval(32, 0, 5, 15), "url(#brass)", 2.4).add(oval(32.5, 0, 3, 9.6), "#1a0e18", 0, sil=False)
        a.join(g, 58, -24, -24, 1) if s > 0 else a.join(g_turn(g, 58, -24, -24), flip=True)
    # The hull.
    a.add(spl((-30, -38, 1), (-46, -20), (-50, 4), (-40, 28), (-22, 40, 1), (0, 44), (22, 40, 1), (40, 28), (50, 4), (46, -20), (30, -38, 1), (0, -43)), "url(#hull)", 3)
    a.add(Sh("M-48 -14 C-20 -6 20 -6 48 -14 L50 -4 C20 5 -20 5 -50 -4Z"), "url(#brass)", 2.4, sil=False)
    a.add(Sh("M-42 25 C-20 34 20 34 42 25 L36 33 C18 42 -18 42 -36 33Z"), "url(#brass)", 2.2, sil=False)
    a.add(Sh("M-36 -34 L-36 -54 L-24 -54 L-24 -47 L-16 -47 L-16 -57 L-5 -57 L-5 -49 L5 -49 L5 -57 L16 -57 L16 -47 L24 -47 L24 -54 L36 -54 L36 -34 C14 -40 -14 -40 -36 -34Z"), "url(#brass)", 2.6)
    # The gear and its furnace.
    gear = [((21 if (i // 2) % 2 == 0 else 15.5) * sin(2 * pi * (i + .5) / 32), 8 - (21 if (i // 2) % 2 == 0 else 15.5) * cos(2 * pi * (i + .5) / 32)) for i in range(32)]
    a.add(poly(*gear), "url(#brass)", 2.4).add(oval(0, 8, 10), "#ff5a1e", 2.4, sil=False).add(oval(0, 8, 5.4), "#fff2a0", 0, sil=False)
    for x in (-31, -20, 20, 31):   # lit arrow slits
        a.add(Sh("M-3.6 7 L-3.6 -4 C-3.4 -9 3.4 -9 3.6 -4 L3.6 7Z").at(x, -22), "#fff27a", 2.2, sil=False)
    # Fore legs.
    for s in (-1, 1):
        a.add(poly((s * 34, 14), (s * 62, 14), (s * 74, 52), (s * 50, 58)), "url(#hull)", 2.8)
        a.add(oval(s * 48, 18, 13), "url(#brass)", 2.6).add(oval(s * 48, 18, 5), "#0c3e66", 1.8, sil=False)
        a.add(poly((s * 48, 54), (s * 75, 47), (s * 78, 58), (s * 50, 66)), "url(#brass)", 2.4)
        a.add(poly((s * 52, 66), (s * 77, 59), (s * 88, 82), (s * 86, 90), (s * 42, 90), (s * 44, 80)), "url(#hull)", 2.8)
        a.add(poly((s * 42, 82), (s * 88, 82), (s * 86, 92), (s * 42, 92)), "url(#brass)", 2.4)
    return defs, m.group(st.out(6) + a.out(8, "#ffe9b0", 14, .3), 0, 3, .95)


def g_turn(g, x, y, rot):
    return Pic().join(g, x, y, rot)


# id: palette for the frame (dark, mid, main, light), the disc from its middle out, the picture.
ICONS = {
    "chatur_infernal_sovereign": (("2a0610", "8a1420", "ff6a2a", "ffe9b0"), ("#7a1626", "#4a0c1c", "#2a0614"), phoenix),
    "chatur_kalpa_tiger": (("2a1206", "9a4a10", "ffa030", "fff0c8"), ("#a8551a", "#5e2a0c", "#2e1206"), tiger),
    "chatur_thunderbolt": (("10182c", "3e4c74", "aab8e0", "fff0c0"), ("#66779e", "#36446c", "#161e38"), rocket),
    "chatur_emerald_garuda": (("06281c", "1c7a44", "7ae87a", "fbffd0"), ("#fff2a4", "#d2d862", "#4e8c34"), hawk),
    "chatur_naga_king": (("042a30", "14808a", "5ae8e0", "f0ffff"), ("#2ab0b0", "#0e6a78", "#063a48"), fox),
    "chatur_moon_goddess": (("1c3468", "6a94d0", "b8d8ff", "f8fcff"), ("#a8c8f0", "#6a94d0", "#2e5290"), moon),
    "chatur_infinite_arcana": (("0a1c4c", "2466b8", "7ad0ff", "fff0c8"), ("#3a8ae0", "#1a4a9c", "#0c2050"), ice_fire),
    "chatur_shadow_reaper": (("20040e", "a01430", "ff4a5a", "ffe0e0"), ("#ff6a5a", "#c41c34", "#4a0818"), petals),
    "chatur_gandharva": (("2e0a34", "a83090", "ff8ad8", "fff0fa"), ("#e070c8", "#9a2c90", "#46104e"), harp),
    "chatur_four_guardians": (("101c34", "4a6a92", "a8c8e8", "fff6d0"), ("#8aa8c8", "#48648e", "#1c2c4c"), dragon),
    "chatur_lord_yama": (("1c0838", "7a3cc0", "c88aff", "ffeec0"), ("#f0a8f4", "#a862e0", "#5a2a9c"), raven),
    "chatur_vishvakarman": (("2c1810", "a8683a", "ffc888", "fff4d8"), ("#e0a468", "#96582e", "#40220f"), fort),
}


def document(palette, disc, draw):
    m.PALETTES["chatur"] = palette
    defs, picture = draw()
    svg = p.crowned(m.document("chatur", "@@", god=True), palette[3], gems=True)
    calm = '<circle r="91" fill="url(#calm)"/>' + "".join(m.group(m.path("M-5 -34 L-11 -89 A90 90 0 0 1 11 -89 L5 -34Z", f"#{palette[3]}", "none", 0), rotate=22.5 * k + 11.25, opacity=.09) for k in range(16))
    svg = svg.replace("@@", calm, 1).replace("</defs>", radial("calm", 92, *disc) + defs + "</defs>", 1)
    # The picture lies over the rings of the frame and under its four gems.
    gem = svg.index(m.path("M0 -13 L10 0 L0 13 L-10 0Z", "#fff2b0", "#a86a20", 2.5))
    cut = svg.rindex("<g ", 0, gem)
    return svg[:cut] + '<g clip-path="url(#disc)">' + m.group(picture, 128, 124) + "</g>" + svg[cut:]


def main(out=m.OUT):
    out.mkdir(parents=True, exist_ok=True)
    for skill, (palette, disc, draw) in ICONS.items():
        (out / f"{skill}.svg").write_text(document(palette, disc, draw))
    print(f"Authored {len(ICONS)} Chatur medallions.")


if __name__ == "__main__":
    main(Path(sys.argv[1])) if len(sys.argv) > 1 else main()
