#!/usr/bin/env python3
"""Sculpts the golden hand of ฝ่ามือสวรรค์ (combat/chatur_ult/_heaven_palm.gd) and paints its ornament.

  python3 tools/sculpt_heaven_palm.py OUT_DIR
  godot --headless --path . -s res://tools/bake_heaven_palm.gd -- OUT_DIR

Needs numpy, scipy and Pillow. Writes OUT_DIR/hand_{fine,plain}.json (the mesh and its skin; the
Godot script packs them into assets/vfx/heaven_palm/) and assets/vfx/heaven_palm/ornament.png.

A right hand lying open, seen from its back: +X to the little finger, +Y to the finger tips,
+Z out of the back of the hand; one unit is the palm's width at the knuckles, the wrist at the
origin. It is one skin over a field of distances (bones, pads, knuckles, tendons melted
together), so the webs and the palm are smooth; the shader bends it (shaders/heaven_palm.gdshaderinc,
which holds the same JOINTS).
"""
import json, os, sys
import numpy as np
from scipy import ndimage, sparse

# [knuckle, direction, back normal, the three bones' lengths, half thickness at the knuckle, the
# two joints and the tip]. The shader has the same first three columns.
FINGERS = {
    "thumb": ((-0.250, 0.205, -0.075), (-0.700, 0.700, -0.110), (-0.42, -0.20, 0.885), (0.500, 0.390, 0.350), (0.160, 0.120, 0.102, 0.050)),
    "index": ((-0.345, 1.040, 0.010), (-0.265, 1.0, 0.0), (0.0, 0.0, 1.0), (0.540, 0.360, 0.330), (0.124, 0.104, 0.088, 0.042)),
    "middle": ((-0.108, 1.105, 0.026), (0.070, 1.0, 0.0), (0.0, 0.0, 1.0), (0.590, 0.410, 0.350), (0.126, 0.107, 0.090, 0.043)),
    "ring": ((0.132, 1.050, 0.012), (0.215, 1.0, 0.0), (0.0, 0.0, 1.0), (0.545, 0.385, 0.340), (0.120, 0.101, 0.086, 0.041)),
    "little": ((0.350, 0.925, -0.022), (0.415, 1.0, 0.0), (0.0, 0.0, 1.0), (0.440, 0.290, 0.290), (0.106, 0.088, 0.075, 0.037)),
}
ORDER = list(FINGERS)


def unit(v):
    v = np.asarray(v, float)
    return v / np.linalg.norm(v)


def frame(name):
    at, along, back, bones, thick = FINGERS[name]
    y = unit(along)
    z = np.asarray(back, float)
    z = unit(z - y * z.dot(y))
    return np.asarray(at, float), np.cross(y, z), y, z, bones, thick


# --- Distances ---------------------------------------------------------------

def melt(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b + (a - b) * h - k * h * (1.0 - h)


def bone(p, a, b, ra, rb, squash=1.0, axis=None):
    """A round cone from a to b; squash < 1 flattens it along axis (a unit vector)."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = b - a
    t = np.clip(((p - a) @ d) / d.dot(d), 0.0, 1.0)
    r = p - (a + t[:, None] * d)
    if squash != 1.0:
        n = np.array([0, 0, 1.0]) if axis is None else np.asarray(axis, float)
        r = r + np.outer(r @ n, n) * (1.0 / squash - 1.0)
    return np.linalg.norm(r, axis=1) - (ra + (rb - ra) * t)


def egg(p, at, radii, axes=None):
    q = p - np.asarray(at, float)
    if axes is not None:
        q = q @ np.asarray(axes, float).T
    radii = np.asarray(radii, float)
    k0 = np.linalg.norm(q / radii, axis=1)
    k1 = np.linalg.norm(q / (radii * radii), axis=1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)


def finger(p, name):
    at, x, y, z, bones, thick = frame(name)
    s = [0.0, bones[0], bones[0] + bones[1], sum(bones)]
    pt = lambda k, up=0.0, over=0.0: at + y * (s[k] + over) + z * up
    r = thick
    d = bone(p, pt(0), pt(1), r[0], r[1], 0.94, z)
    # One long taper, a soft pad under each bone, the least swell over each joint.
    d = melt(d, bone(p, pt(1), pt(2), r[1], r[2], 0.93, z), 0.050)
    tip = at + y * (s[3] - r[3]) + z * -0.008
    d = melt(d, bone(p, pt(2), tip, r[2], r[3], 0.90, z), 0.050)
    for k, (f, w) in enumerate(((0.60, 0.62), (0.52, 0.62), (0.46, 0.66))):
        mid = at + y * (s[k] + bones[k] * f) - z * (0.022 + 0.014 * (k == 2))
        rr = r[k] * (1 - f) + r[k + 1] * f
        d = melt(d, egg(p, mid, (rr * 0.94, bones[k] * w, rr * 0.86), (x, y, z)), 0.060)
    for k in (1, 2):
        d = melt(d, egg(p, pt(k) + z * r[k] * 0.30, (r[k] * 0.74, 0.090, r[k] * 0.62), (x, y, z)), 0.050)
    # The nail: a low plate on the last bone.
    nail = at + y * (s[3] - bones[2] * 0.36) + z * (r[3] * 0.62 + 0.014)
    d = melt(d, egg(p, nail, (r[3] * 0.86, bones[2] * 0.30, 0.020), (x, y, z)), 0.012)
    return d


def hand(p):
    d = None
    # The palm: four long bones from the wrist to the knuckles.
    heel = {"index": (-0.170, 0.10, 0.0), "middle": (-0.055, 0.08, 0.012), "ring": (0.060, 0.08, 0.006), "little": (0.170, 0.10, -0.012)}
    for name, at in heel.items():
        to = np.asarray(FINGERS[name][0]) + np.array([0, -0.02, -0.022])
        b = bone(p, np.asarray(at) + np.array([0, 0, -0.018]), to, 0.165, 0.128, 0.88)
        d = b if d is None else melt(d, b, 0.15)
    d = melt(d, egg(p, (0.0, 0.60, -0.030), (0.400, 0.56, 0.135)), 0.08)
    # The pad under each finger, the heel's two, the hollow between them.
    for name in ("index", "middle", "ring", "little"):
        k = np.asarray(FINGERS[name][0])
        d = melt(d, egg(p, k + np.array([0, -0.045, -0.092]), (0.110, 0.150, 0.070)), 0.09)
    at, x, y, z, bones, thick = frame("thumb")
    d = melt(d, bone(p, at + y * -0.02 - z * 0.01, at + y * bones[0], 0.150, 0.120, 0.95, z), 0.11)
    d = melt(d, egg(p, at + y * 0.20 + np.array([0.095, -0.015, -0.085]), (0.150, 0.330, 0.135), (x, y, z)), 0.09)
    d = melt(d, egg(p, (0.255, 0.345, -0.105), (0.135, 0.315, 0.120)), 0.09)
    # Hollowed.
    d = -melt(-d, egg(p, (-0.020, 0.650, -0.275), (0.180, 0.250, 0.120)), 0.07)
    # Wrist.
    d = melt(d, bone(p, (0, 0.10, -0.012), (0, -0.40, -0.012), 0.232, 0.225, 0.78), 0.13)
    # The fingers, webbed to the palm and (a little) to each other.
    ff = {n: finger(p, n) for n in ORDER}
    four = ff["index"]
    for n in ("middle", "ring", "little"):
        four = melt(four, ff[n], 0.052)
    d = melt(d, four, 0.060)
    d = melt(d, ff["thumb"], 0.085)
    # The fold of skin between the thumb and the first finger.
    d = melt(d, bone(p, (-0.300, 0.800, -0.040), (-0.470, 0.560, -0.075), 0.070, 0.070), 0.10)
    # Knuckles, and the tendons that run to them.
    for n in ("index", "middle", "ring", "little"):
        k = np.asarray(FINGERS[n][0])
        d = melt(d, egg(p, k + np.array([0, 0.012, 0.072]), (0.076, 0.090, 0.060)), 0.040)
        d = melt(d, bone(p, (k[0] * 0.42, 0.30, 0.108), k + np.array([0, -0.06, 0.098]), 0.012, 0.022), 0.045)
    return d


# --- The skin: naive surface nets, then every corner set right on the surface -----

def skin(cell):
    lo = np.array([-1.35, -0.16, -0.42])
    hi = np.array([1.02, 2.62, 0.36])
    n = np.ceil((hi - lo) / cell).astype(int) + 1
    axes = [lo[i] + cell * np.arange(n[i]) for i in range(3)]
    grid = np.stack(np.meshgrid(*axes, indexing="ij"), -1)
    f = hand(grid.reshape(-1, 3)).reshape(n)
    inside = f < 0.0
    # Corners of a cell, its twelve edges.
    ids = -np.ones(n - 1, int)
    c = [np.array(q) for q in np.ndindex(2, 2, 2)]
    total = np.zeros(tuple(n - 1) + (3,))
    count = np.zeros(tuple(n - 1))
    cut = lambda q: tuple(slice(q[i], q[i] + n[i] - 1) for i in range(3))
    for a in c:
        for ax in range(3):
            if a[ax]:
                continue
            b = a.copy(); b[ax] = 1
            fa, fb = f[cut(a)], f[cut(b)]
            hit = (fa < 0) != (fb < 0)
            t = np.where(hit, fa / np.where(hit, fa - fb, 1.0), 0.0)
            spot = np.broadcast_to(a.astype(float), total.shape).copy()
            spot[..., ax] += t
            total += np.where(hit[..., None], spot, 0.0)
            count += hit
    has = count > 0
    ids[has] = np.arange(has.sum())
    cells = np.argwhere(has)
    v = lo + cell * (cells + total[has] / count[has][:, None])
    quads = []
    for ax in range(3):
        o = [i for i in range(3) if i != ax]
        s = [slice(1, n[i] - 1) for i in range(3)]
        s[ax] = slice(0, n[ax] - 1)
        t = list(s); t[ax] = slice(1, n[ax])
        a, b = inside[tuple(s)], inside[tuple(t)]
        for flip in (False, True):
            where = np.argwhere((a & ~b) if not flip else (~a & b))
            if not len(where):
                continue
            base = where + np.array([0 if i == ax else 1 for i in range(3)])
            def at(du, dv):
                q = base.copy(); q[:, o[0]] -= du; q[:, o[1]] -= dv
                return ids[q[:, 0], q[:, 1], q[:, 2]]
            q = np.stack([at(1, 1), at(0, 1), at(0, 0), at(1, 0)], 1)
            if flip ^ (ax == 1):
                q = q[:, ::-1]
            quads.append(q)
    quads = np.concatenate(quads)
    quads = quads[(quads >= 0).all(1)]
    # Even the net out, and lay it back on the surface.
    e = np.concatenate([quads[:, [0, 1]], quads[:, [1, 2]], quads[:, [2, 3]], quads[:, [3, 0]]])
    e = np.concatenate([e, e[:, ::-1]])
    m = sparse.csr_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(v), len(v)))
    m.data[:] = 1.0
    m = sparse.diags(1.0 / np.maximum(np.asarray(m.sum(1)).ravel(), 1)) @ m
    rim = v[:, 1] < lo[1] + cell * 1.6
    for i in range(8):
        w = m @ v
        w[rim] = v[rim]
        v = 0.5 * v + 0.5 * w
        for k in range(2):
            g = slope(v)
            v = v - g * hand(v)[:, None]
    g = slope(v)
    return v, unit_rows(g), quads, m


def slope(v, h=0.004):
    g = np.stack([hand(v + h * np.eye(3)[i]) - hand(v - h * np.eye(3)[i]) for i in range(3)], 1) / (2 * h)
    return g / np.maximum((g * g).sum(1, keepdims=True), 0.25)


def unit_rows(g):
    return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)


# --- Which finger moves which corner ----------------------------------------------

def weights(v, m):
    near = []
    for name in ORDER:
        at, x, y, z, bones, thick = frame(name)
        a = at + y * (-0.04 if name != "thumb" else 0.10)
        near.append(bone(v, a, at + y * sum(bones), thick[0], thick[3]))
    palm = bone(v, (0.05, 0.25, -0.03), (0.0, 0.96, -0.03), 0.30, 0.36, 0.5)
    w = np.exp(-np.stack(near, 1) / 0.035)
    # The palm holds its own only against the thumb: the other fingers do not bend it below their knuckle.
    still = np.exp(-palm / 0.05)
    t = w[:, 0] / (w[:, 0] + still + 1e-12)
    along = (v - np.asarray(FINGERS["thumb"][0])) @ unit(FINGERS["thumb"][1])
    t = t * np.clip((along + 0.02) / 0.24, 0, 1)
    rest = w[:, 1:] / np.maximum(w[:, 1:].sum(1, keepdims=True), 1e-12)
    out = np.concatenate([t[:, None], rest * (1 - t[:, None])], 1)
    for i in range(6):
        out = 0.5 * out + 0.5 * (m @ out)
    return out


# --- The bracelet and the forearm: turned on the wrist's axis --------------------------

class Turned:
    """Rings round the wrist's axis: [y, half width, half depth, tone]. part 1 the arm, 2 worked
    gold, 3 the jewels. UV: how often round, metres along; UV2: part, tone."""

    def __init__(self):
        self.v, self.n, self.uv, self.kind, self.tri = [], [], [], [], []

    def add(self, v, n, uv, part, tone, tri):
        base = len(self.v)
        self.v += [tuple(q) for q in v]
        self.n += [tuple(q) for q in n]
        self.uv += [tuple(q) for q in uv]
        self.kind += [(part, tone)] * len(v)
        self.tri += [(a + base, b + base, c + base) for a, b, c in tri]

    def surface(self, grid, part, tone, uv=None):
        """grid[i][j]: rows of points; wound and lit outwards by their own normals (given last)."""
        rows, cols = len(grid), len(grid[0])
        p = np.asarray(grid, float)
        du = np.roll(p, -1, 1) - np.roll(p, 1, 1)
        du[:, 0] = p[:, 1] - p[:, 0] if not np.allclose(p[:, 0], p[:, -1]) else p[:, 1] - p[:, -2]
        du[:, -1] = du[:, 0] if np.allclose(p[:, 0], p[:, -1]) else p[:, -1] - p[:, -2]
        dv = np.gradient(p, axis=0)
        n = np.cross(du, dv).reshape(-1, 3)
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        out = p.reshape(-1, 3) - np.array(self.middle)
        if (n * out).sum() < 0:
            n = -n
        tri = []
        for i in range(rows - 1):
            for j in range(cols - 1):
                a = i * cols + j
                tri += [(a, a + 1, a + cols + 1), (a, a + cols + 1, a + cols)]
        q = p.reshape(-1, 3)
        first = np.cross(q[tri[0][1]] - q[tri[0][0]], q[tri[0][2]] - q[tri[0][0]])
        if first.dot(n[tri[0][0]]) < 0:
            tri = [(a, c, b) for a, b, c in tri]
        if uv is None:
            uv = [(j / (cols - 1), i / (rows - 1)) for i in range(rows) for j in range(cols)]
        self.add(q, n, uv, part, tone, tri)

    middle = (0.0, -0.4, -0.012)

    def ring(self, rows, part, tone, sides=26):
        grid = []
        for y, w, d in rows:
            a = np.linspace(0, 2 * np.pi, sides + 1)
            grid.append(np.stack([np.sin(a) * w, np.full_like(a, y), np.cos(a) * d - 0.012], 1))
        uv = [(j / sides, -r[0]) for r in rows for j in range(sides + 1)]
        self.surface(grid, part, tone, uv)

    def egg(self, at, radii, part, tone, lon=8, lat=5):
        old, self.middle = self.middle, at
        grid = []
        for i in range(lat + 1):
            th = np.pi * i / lat
            a = np.linspace(0, 2 * np.pi, lon + 1)
            grid.append(np.stack([at[0] + np.sin(th) * np.cos(a) * radii[0], np.full_like(a, at[1] + np.cos(th) * radii[1]), at[2] + np.sin(th) * np.sin(a) * radii[2]], 1))
        self.surface(grid, part, tone)
        self.middle = old

    def petal(self, a, y, w, d, long, wide, lean, tone, n=5):
        """A lotus petal standing on the band at angle a, long along the arm (its sign the way)."""
        out = np.array([np.sin(a), 0, np.cos(a)])
        side = np.array([np.cos(a), 0, -np.sin(a)])
        foot = np.array([np.sin(a) * w, y, np.cos(a) * d - 0.012])
        grid = []
        for i in range(n + 1):
            t = i / n
            half = wide * (np.sin(np.pi * min(1.0, 0.22 + 0.78 * t) ** 0.85) if t < 1 else 0.0)
            c = foot + np.array([0, long * t, 0]) + out * (lean * t * t + 0.012)
            grid.append([c - side * half, c + out * half * 0.35, c + side * half])
        self.surface(grid, 2, tone, [(j / 2.0, i / n) for i in range(n + 1) for j in range(3)])


def bangle():
    k = Turned()
    # The arm, a little lost in the bracelet at one end and in the clouds at the other.
    k.ring([(y, w, w * s) for y, w, s in ((-0.10, 0.226, 0.79), (-0.30, 0.224, 0.80), (-0.62, 0.236, 0.84), (-0.95, 0.268, 0.88), (-1.35, 0.305, 0.90), (-1.80, 0.330, 0.90), (-2.30, 0.340, 0.90), (-2.90, 0.345, 0.90))], 1, 0.6, 24)
    f = 0.80
    # Rounded rims either side of a wide worked band, a slim one before them.
    for y, r, h in ((-0.150, 0.262, 0.028), (-0.235, 0.276, 0.024), (-0.520, 0.296, 0.030)):
        k.ring([(y + h, r - 0.030, (r - 0.030) * f), (y + h * 0.7, r + 0.004, (r + 0.004) * f), (y, r + 0.016, (r + 0.016) * f), (y - h * 0.7, r + 0.004, (r + 0.004) * f), (y - h, r - 0.030, (r - 0.030) * f)], 2, 1.0)
    k.ring([(-0.252, 0.268, 0.268 * f), (-0.31, 0.284, 0.284 * f), (-0.38, 0.292, 0.292 * f), (-0.45, 0.292, 0.292 * f), (-0.505, 0.286, 0.286 * f)], 2, 0.35)
    # Petals: a crown that opens up the arm, a small row lying towards the hand.
    for i in range(12):
        a = 2 * np.pi * i / 12
        k.petal(a, -0.535, 0.296, 0.296 * f, -0.235, 0.080, 0.095, 0.75)
        k.petal(a + np.pi / 12, -0.530, 0.288, 0.288 * f, -0.300, 0.070, 0.045, 0.45)
    for i in range(14):
        k.petal(2 * np.pi * i / 14, -0.135, 0.258, 0.258 * f, 0.105, 0.052, 0.018, 0.8, 4)
    # A flower of four leaves with a ruby heart, on the back and on each side; beads between.
    for a, big in ((0.0, 1.0), (np.pi / 2, 0.72), (-np.pi / 2, 0.72), (np.pi, 0.72)):
        r = 0.292
        at = np.array([np.sin(a) * r, -0.380, np.cos(a) * r * f - 0.012])
        out = np.array([np.sin(a), 0, np.cos(a)])
        side = np.array([np.cos(a), 0, -np.sin(a)])
        old, k.middle = k.middle, tuple(at - out * 0.3)
        for q in range(4):
            d = (side, np.array([0, 1.0, 0]), -side, np.array([0, -1.0, 0]))[q] * big
            w = np.cross(out, d)
            k.surface([[at + out * 0.018 - w * 0.012, at + out * 0.030, at + out * 0.018 + w * 0.012],
                       [at + d * 0.050 + out * 0.018 - w * 0.040, at + d * 0.055 + out * 0.046, at + d * 0.050 + out * 0.018 + w * 0.040],
                       [at + d * 0.118 + out * 0.012, at + d * 0.118 + out * 0.012, at + d * 0.118 + out * 0.012]], 2, 1.0)
        k.middle = old
        k.egg(tuple(at + out * 0.030), (0.034 * big + 0.004,) * 3, 3, 1.0, 8, 5)
    for i in range(24):
        a = 2 * np.pi * (i + 0.5) / 24
        k.egg((np.sin(a) * 0.272, -0.192, np.cos(a) * 0.272 * f - 0.012), (0.021,) * 3, 2, 1.0, 6, 4)
    return k


# --- The ornament: four fields of distances in one picture ---------------------------------
# R the drawn lines on the back of the hand, G its filled leaves, B the palm: its sun and its
# lines, A the open hand's own outline. 0.5 is the edge; brighter is inside.

LO, SPAN = np.array([-1.36, -0.30]), np.array([2.56, 3.20])
SIZE = (512, 640)
FINE = 4


class Ink:
    def __init__(self):
        from PIL import Image, ImageDraw
        self.im = Image.new("L", (SIZE[0] * FINE, SIZE[1] * FINE), 0)
        self.d = ImageDraw.Draw(self.im)

    def px(self, pts):
        q = (np.asarray(pts, float) - LO) / SPAN
        return [(float(a) * SIZE[0] * FINE, float(1 - b) * SIZE[1] * FINE) for a, b in q]

    def area(self, pts, value=255):
        self.d.polygon(self.px(pts), fill=value)

    def line(self, pts, w, w1=None):
        """A stroke of width w, or tapering from w to w1 (0: a point)."""
        pts = np.asarray(pts, float)
        w1 = w if w1 is None else w1
        k = SIZE[0] * FINE / SPAN[0]
        q = np.array(self.px(pts))
        n = len(q)
        r = np.maximum(0.8, 0.5 * k * np.linspace(w, w1, n))
        for i in range(n):
            self.d.ellipse((q[i][0] - r[i], q[i][1] - r[i], q[i][0] + r[i], q[i][1] + r[i]), fill=255)
            if i and np.hypot(*(q[i] - q[i - 1])) > 0.5:
                d = unit(q[i] - q[i - 1])
                s = np.array([-d[1], d[0]])
                self.d.polygon([tuple(q[i - 1] + s * r[i - 1]), tuple(q[i] + s * r[i]), tuple(q[i] - s * r[i]), tuple(q[i - 1] - s * r[i - 1])], fill=255)

    def field(self, reach):
        a = np.asarray(self.im) > 127
        d = np.where(a, ndimage.distance_transform_edt(a) - 0.5, 0.5 - ndimage.distance_transform_edt(~a))
        d = d / (SIZE[0] * FINE / SPAN[0]) / reach
        d = np.clip(0.5 + 0.5 * d, 0, 1)
        d = d.reshape(SIZE[1], FINE, SIZE[0], FINE).mean((1, 3))
        return (d * 255 + 0.5).astype(np.uint8)


def curve(*p, n=24):
    """A Bezier curve through its handles (2 to 4 of them)."""
    p = [np.asarray(q, float) for q in p]
    t = np.linspace(0, 1, n)[:, None]
    while len(p) > 1:
        p = [p[i] * (1 - t) + p[i + 1] * t if p[i].ndim == 1 and p[i + 1].ndim == 1 else p[i] * (1 - t) + p[i + 1] * t for i in range(len(p) - 1)]
    return p[0]


def flame(root, way, long, wide, bend, curl=1.0):
    """กนก: a leaf of flame. It swells out of its root, leans to one side (bend: + to the left of
    its way) and flicks its tip back the other way. Returns its spine and its two edges."""
    n = 40
    t = np.linspace(0, 1, n)
    head = np.arctan2(way[1], way[0]) + bend * (1.55 * np.sin(np.pi * np.clip(t * 1.15, 0, 1)) - 1.9 * curl * np.clip(t - 0.55, 0, 1) ** 1.2 * 2.2 - 0.55)
    step = long / (n - 1)
    spine = np.asarray(root, float) + np.concatenate([[[0, 0]], np.cumsum(np.stack([np.cos(head), np.sin(head)], 1)[:-1] * step, 0)])
    half = wide * np.sin(np.pi * t ** 0.62) ** 0.9 * (1 - 0.25 * t)
    nor = np.stack([-np.sin(head), np.cos(head)], 1)
    return spine, spine + nor * half[:, None], spine - nor * half[:, None]


def scroll(c, r, turns, start, way, n=60):
    t = np.linspace(0, 1, n)
    a = start + way * turns * 2 * np.pi * t
    q = r * (1 - 0.86 * t ** 0.8)
    return np.asarray(c) + np.stack([np.cos(a) * q, np.sin(a) * q], 1)


def ornament(path):
    from PIL import Image
    lines, leaves, palm, whole = Ink(), Ink(), Ink(), Ink()
    THIN, FAT = 0.0145, 0.022

    def leaf(root, way, long, wide, bend, curl=1.0, vein=True, barbs=0):
        s, a, b = flame(root, way, long, wide, bend, curl)
        leaves.area(np.concatenate([a, b[::-1]]))
        lines.line(a, THIN); lines.line(b, THIN)
        if vein:
            lines.line(s[6:30], THIN * 0.9, 0.003)
        # Smaller tongues off its back, each leaving it a little more.
        back = b if bend > 0 else a
        for i in range(barbs):
            k = 13 + i * 8
            d = back[k + 1] - back[k - 1]
            h = np.arctan2(d[1], d[0]) - np.sign(bend) * 0.62
            leaf(back[k] + 0.006 * np.array([np.cos(h), np.sin(h)]), (np.cos(h), np.sin(h)), long * (0.34 - 0.06 * i), wide * 0.50, bend * 0.9, curl, False)
        return s

    def both(fn):
        fn(1.0); fn(-1.0)

    # The flower in the middle of the back, between two rings.
    c = np.array([-0.005, 0.655])
    ring = lambda r, n=80: c + r * np.stack([np.cos(np.linspace(0, 2 * np.pi, n)), np.sin(np.linspace(0, 2 * np.pi, n))], 1)
    lines.line(ring(0.200), FAT); lines.line(ring(0.168), THIN)
    lines.line(ring(0.046), THIN); leaves.area(ring(0.046))
    for i in range(8):
        a = np.pi / 2 + i * np.pi / 4
        d = np.array([np.cos(a), np.sin(a)]); w = np.array([-d[1], d[0]])
        far = 0.158 if i % 2 == 0 else 0.118
        wide = 0.050 if i % 2 == 0 else 0.032
        e = [curve(c + d * 0.050, c + d * 0.085 + w * s * wide * 1.9, c + d * far * 0.80 + w * s * wide * 0.55, c + d * far) for s in (1, -1)]
        leaves.area(np.concatenate([e[0], e[1][::-1]]))
        lines.line(e[0], THIN); lines.line(e[1], THIN)
        lines.line([c + d * 0.07, c + d * far * 0.72], THIN * 0.8, 0.003)
    # Little tongues of fire all round it.
    for i in range(16):
        a = i * np.pi / 8 + np.pi / 16
        d = np.array([np.cos(a), np.sin(a)]); w = np.array([-d[1], d[0]])
        q = c + d * 0.208
        e = [curve(q + w * s * 0.034, q + d * 0.030 + w * s * 0.026, q + d * 0.062) for s in (1, -1)]
        lines.line(e[0], THIN * 0.9); lines.line(e[1], THIN * 0.9)
        leaves.area(np.concatenate([e[0], e[1][::-1]]))

    # A flame up to each knuckle, a seat of petals on it, and along the finger a ring, leaves, a nail.
    for name in ORDER:
        at, x, y, z, bones, thick = frame(name)
        loc = lambda across, along: (at + x * across + y * along)[:2]
        far = lambda pts: np.array([loc(a, b) for a, b in pts])
        side = {"thumb": 1.0, "index": 1.0, "middle": 1.0, "ring": -1.0, "little": -1.0}[name]
        if name != "thumb":
            k = np.asarray(FINGERS[name][0][:2])
            d = unit(k - c)
            root = c + d * 0.285
            leaf(root, d, max(0.17, np.linalg.norm(k - root) * 0.98), 0.046, 0.45 * side, 0.9, True)
        else:
            leaf(loc(-0.01, 0.15), y[:2], 0.27, 0.046, 0.40, 0.8, True)
        s1, s2, s3 = bones[0], bones[0] + bones[1], sum(bones)
        lift = 0.077 if name == "thumb" else 0.0
        # The knuckle's lotus: three petals open towards the finger.
        seat = 0.055 + lift * 4.6
        for q in (-1, 0, 1):
            e = [curve(loc(q * 0.048 - 0.030, seat), loc(q * 0.074 - 0.042, seat + 0.062), loc(q * 0.080, seat + 0.128 - abs(q) * 0.030)),
                 curve(loc(q * 0.048 + 0.030, seat), loc(q * 0.074 + 0.042, seat + 0.062), loc(q * 0.080, seat + 0.128 - abs(q) * 0.030))]
            leaves.area(np.concatenate([e[0], e[1][::-1]]))
            lines.line(e[0], THIN); lines.line(e[1], THIN)
        # Its ring: two lines round the bone and a lozenge between them.
        mid = bones[0] * (0.60 if name != "thumb" else 0.0) + (bones[0] + bones[1] * 0.42 if name == "thumb" else 0.0)
        w = thick[0] * 1.02
        for g in (-0.044, 0.044):
            lines.line(curve(loc(-w, mid + g - 0.014), loc(0, mid + g + 0.016), loc(w, mid + g - 0.014)), FAT)
        leaves.area(np.concatenate([curve(loc(-w, mid - 0.058), loc(0, mid - 0.028), loc(w, mid - 0.058)), curve(loc(w, mid + 0.030), loc(0, mid + 0.060), loc(-w, mid + 0.030))]))
        dia = far([(0, mid - 0.034), (0.040, mid + 0.001), (0, mid + 0.036), (-0.040, mid + 0.001), (0, mid - 0.034)])
        lines.line(dia, THIN); lines.line([loc(0, mid - 0.004), loc(0, mid + 0.006)], 0.030)
        if name != "thumb":
            # Flames that point on to the tip.
            leaf(loc(0, mid + 0.085), y[:2], bones[0] * 0.42, 0.040, 0.35 * side, 0.7, True)
            leaf(loc(-0.010 * side, s1 + 0.070), y[:2], bones[1] * 0.64, 0.042, 0.45 * side, 0.9, True)
            lines.line(curve(loc(-w * 0.86, s2 - 0.030), loc(0, s2 + 0.012), loc(w * 0.86, s2 - 0.030)), THIN)
            lines.line(curve(loc(-w * 0.86, s2 + 0.002), loc(0, s2 + 0.044), loc(w * 0.86, s2 + 0.002)), THIN)
        # The nail.
        r = thick[3] * 0.5 + thick[2] * 0.30
        a0, a1 = s2 + bones[2] * 0.36, s3 - 0.004
        e = [curve(loc(0, a0), loc(q * r * 1.9, a0 + 0.004), loc(q * r * 1.35, a0 + (a1 - a0) * 0.72), loc(0, a1)) for q in (1, -1)]
        lines.line(e[0], THIN); lines.line(e[1], THIN)

    # A wreath of flame that rises from the wrist and holds the flower, a bud between its arms.
    def low(m):
        leaf((m * 0.060, 0.170), (m * 0.80, 0.60), 0.56, 0.054, 0.60 * m, 0.75, True, 2)
        leaf((m * 0.050, 0.245), (m * 0.62, 0.78), 0.215, 0.032, 0.50 * m, 0.8, True)
        lines.line(scroll((m * 0.098, 0.300), 0.034, 1.1, np.pi / 2 + m * np.pi / 2, -m), THIN, 0.006)
    both(low)
    e = [curve((0, 0.165), (q * 0.062, 0.235), (q * 0.030, 0.330), (0, 0.405)) for q in (1, -1)]
    leaves.area(np.concatenate([e[0], e[1][::-1]]))
    lines.line(e[0], THIN); lines.line(e[1], THIN)
    lines.line([(0, 0.200), (0, 0.330)], THIN, 0.003)
    # Round the wrist a border of petals under two lines.
    for y0, w in ((0.000, FAT), (0.034, THIN)):
        lines.line(curve((-0.40, y0 - 0.02), (0, y0 + 0.02), (0.40, y0 - 0.02)), w)
    for i in range(-4, 5):
        x0 = i * 0.078
        e = [curve((x0 - 0.036, 0.048), (x0 - 0.038, 0.093), (x0, 0.126)), curve((x0 + 0.036, 0.048), (x0 + 0.038, 0.093), (x0, 0.126))]
        leaves.area(np.concatenate([e[0], e[1][::-1]]))
        lines.line(e[0], THIN); lines.line(e[1], THIN)

    # The palm: a sun of sixteen tongues between two rings, the three lines, the folds of the fingers.
    c = np.array([-0.005, 0.625])
    around = lambda r, n=90: c + r * np.stack([np.cos(np.linspace(0, 2 * np.pi, n)), np.sin(np.linspace(0, 2 * np.pi, n))], 1)
    palm.line(around(0.205), 0.020); palm.line(around(0.072), 0.018)
    palm.area(around(0.034))
    for i in range(16):
        a = i * np.pi / 8
        s, e0, e1 = flame(c + 0.088 * np.array([np.cos(a), np.sin(a)]), (np.cos(a + 0.12), np.sin(a + 0.12)), 0.098, 0.0150, 0.55, 0.8)
        palm.area(np.concatenate([e0, e1[::-1]]))
        big = i % 2 == 0
        s, e0, e1 = flame(c + 0.222 * np.array([np.cos(a), np.sin(a)]), (np.cos(a + 0.1), np.sin(a + 0.1)), 0.105 if big else 0.062, 0.024 if big else 0.016, 0.6, 0.9)
        palm.area(np.concatenate([e0, e1[::-1]]))
    palm.line(curve((0.445, 0.800), (0.26, 0.945), (0.02, 0.935), (-0.245, 1.045), n=40), 0.030, 0.012)
    palm.line(curve((-0.420, 0.800), (-0.33, 0.800), (-0.270, 0.745), (-0.235, 0.700), n=30), 0.030, 0.012)
    palm.line(curve((0.235, 0.560), (0.31, 0.520), (0.35, 0.440), (0.365, 0.360), n=30), 0.012, 0.026)
    palm.line(curve((-0.415, 0.775), (-0.300, 0.620), (-0.205, 0.330), (-0.215, 0.080), n=40), 0.030, 0.012)
    for name in ORDER:
        at, x, y, z, bones, thick = frame(name)
        loc = lambda across, along: (at + x * across + y * along)[:2]
        s = [0.215 if name != "thumb" else 0.47, bones[0] + 0.004, bones[0] + bones[1] + 0.004]
        for i, along in enumerate(s):
            if name == "thumb" and i == 1:
                continue
            w = thick[i] * 0.80
            palm.line(curve(loc(-w, along - 0.010), loc(0, along + 0.016), loc(w, along - 0.010)), 0.017)
        tip = sum(bones) - bones[2] * 0.52
        for r in (0.72, 0.42):
            a = np.linspace(0.25, 2 * np.pi - 0.25, 40) - np.pi / 2
            palm.line([loc(np.cos(q) * thick[2] * 0.80 * r, tip + np.sin(q) * bones[2] * 0.36 * r) for q in a], 0.011)

    # The outline: the skin looked at from above.
    k = np.stack(np.meshgrid(np.linspace(0, 1, 256), np.linspace(0, 1, 320), indexing="ij"), -1).reshape(-1, 2) * SPAN + LO
    low = np.full(len(k), 9.0)
    for z0 in np.linspace(-0.24, 0.12, 10):
        low = np.minimum(low, hand(np.concatenate([k, np.full((len(k), 1), z0)], 1)))
    solid = Image.fromarray(low.reshape(256, 320).T[::-1].astype(np.float32), "F").resize(whole.im.size, Image.BICUBIC)
    whole.im = Image.fromarray(((np.asarray(solid) < 0) * 255).astype(np.uint8))
    out = np.stack([lines.field(0.05), leaves.field(0.05), palm.field(0.05), whole.field(0.36)], -1)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    Image.fromarray(out, "RGBA").save(path, optimize=True)
    print("ornament", out.shape, os.path.getsize(path), "bytes")


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    if "--mesh" not in sys.argv: ornament(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "vfx", "heaven_palm", "ornament.png"))
    for label, cell in (("fine", 0.043), ("plain", 0.062)):
        v, n, q, m = skin(cell)
        w = weights(v, m)
        top = np.argsort(-w, axis=1)[:, :2]
        share = np.take_along_axis(w, top, 1)
        tris = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
        # The nearer corner pair makes the better diagonal.
        d0 = np.linalg.norm(v[q[:, 0]] - v[q[:, 2]], axis=1)
        d1 = np.linalg.norm(v[q[:, 1]] - v[q[:, 3]], axis=1)
        alt = d1 < d0
        k = len(q)
        tris[:k][alt] = q[alt][:, [0, 1, 3]]
        tris[k:][alt] = q[alt][:, [1, 2, 3]]
        fn = np.cross(v[tris[:, 1]] - v[tris[:, 0]], v[tris[:, 2]] - v[tris[:, 0]])
        out_of = (fn * (n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]])).sum(1)
        print(label, len(v), "corners", len(tris), "triangles; outward", round(float((out_of > 0).mean()), 3))
        extra = bangle()
        uv = (v[:, :2] - LO) / SPAN
        uv[:, 1] = 1.0 - uv[:, 1]
        base = len(v)
        kind = np.zeros((base, 2))
        v = np.concatenate([v, np.array(extra.v)]); n = np.concatenate([n, np.array(extra.n)])
        uv = np.concatenate([uv, np.array(extra.uv)]); kind = np.concatenate([kind, np.array(extra.kind)])
        tris = np.concatenate([tris, np.array(extra.tri) + base])
        top = np.concatenate([top, np.zeros((len(extra.v), 2), int)]); share = np.concatenate([share, np.zeros((len(extra.v), 2))])
        print("  with the bracelet and the arm:", len(v), "corners", len(tris), "triangles")
        json.dump({"uv": uv.round(4).ravel().tolist(), "kind": kind.round(3).ravel().tolist(), "v": v.round(4).ravel().tolist(), "n": n.round(3).ravel().tolist(), "tri": tris.ravel().tolist(),
                   "who": top.ravel().tolist(), "share": share.round(3).ravel().tolist()}, open(os.path.join(out, "hand_%s.json" % label), "w"))


if __name__ == "__main__":
    main()
