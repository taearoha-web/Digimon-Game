# Paints the sheet of grasses and wild flowers the town's meadows are planted with
# (world/town/town_garden.gd, shaders/town_meadow.gdshader). Own work, no photos.
#   python3 -I tools/make_town_plants.py assets/textures/town
# plants.png, 512 x 512: eight plants, two pictures of 128 x 128 each, standing on their lower
# edge, two plants a row:
#   short grass | tall grass with seeds / daisies | tulips / spikes | ferns / bells | a carpet
#   R  light: dark at the foot, bright at the tips    G  petals (take the drift's colour)
#   B  the flowers' golden hearts                     A  the outline
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H, UP = 128, 128, 5
rng = np.random.default_rng(90210)


class Card:
    def __init__(self):
        self.im = Image.new("RGBA", (W * UP, H * UP), (90, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, light, petal=0.0, heart=0.0):
        c = tuple(int(255 * np.clip(v, 0, 1)) for v in (light, petal, heart)) + (255,)
        self.d.polygon([(x * UP, (H - y) * UP) for x, y in pts], fill=c)

    def oval(self, x, y, rx, ry, light, petal=0.0, heart=0.0, turn=0.0):
        a = np.linspace(0, 2 * np.pi, 18, endpoint=False)
        px, py = np.cos(a) * rx, np.sin(a) * ry
        self.poly(list(zip(x + px * np.cos(turn) - py * np.sin(turn), y + px * np.sin(turn) + py * np.cos(turn))), light, petal, heart)

    # A blade or stem from (x, 0) bending over to (x + lean, h); its colour climbs from the foot.
    def blade(self, x, lean, h, wide, tone=1.0, foot=0.0, tip=0.0):
        n = 9
        t = np.linspace(0, 1, n)
        cx, cy = x + lean * t ** 1.9, foot + (h - foot) * (1 - (1 - t) ** 1.25)
        w = wide * 0.5 * np.maximum((1 - t) ** 0.62 * (0.75 + 0.6 * np.sin(np.pi * np.minimum(t * 1.4, 1.0))), tip)
        for i in range(n - 1):
            light = tone * (0.22 + 0.66 * (cy[i] / 92.0) ** 0.75)
            # The lit side and the shaded side of the fold.
            for s, k in ((-1, 1.10), (1, 0.90)):
                self.poly([(cx[i], cy[i]), (cx[i] + s * w[i], cy[i]), (cx[i + 1] + s * w[i + 1], cy[i + 1] + 0.3), (cx[i + 1], cy[i + 1] + 0.3)], light * k)
        return cx[-1], cy[-1]

    def grass(self, count, low, high, wide=6.5, edge=12, tone=1.0):
        xs = np.linspace(edge, W - edge, count) + rng.uniform(-5, 5, count)
        for i in rng.permutation(count):
            x = xs[i]
            # Lower toward the card's ends, so clumps are round.
            dome = 1 - 0.45 * abs(x / W * 2 - 1) ** 2.2
            h = rng.uniform(low, high) * dome
            lean = np.clip(rng.normal(0, 10) + (x / W - 0.5) * 20, -x + 5, W - x - 5)
            self.blade(x, lean, h, wide * rng.uniform(0.8, 1.25), tone * rng.uniform(0.86, 1.12), rng.uniform(0, 9))

    def daisy(self, x, y, r, tilt=0.62):
        n = 8
        own = rng.uniform(0, 1)
        for i in range(n):
            a = 2 * np.pi * (i + own) / n
            self.oval(x + np.cos(a) * r * 0.62, y + np.sin(a) * r * 0.62 * tilt, r * 0.42, r * 0.25 * (tilt + 0.25), 0.80 + 0.18 * np.sin(a), 1.0, 0.0, np.arctan2(np.sin(a) * tilt, np.cos(a)))
        self.oval(x, y + r * 0.05, r * 0.30, r * 0.30 * (tilt + 0.15), 0.95, 0.0, 1.0)

    def tulip(self, x, y, r):
        for dx, k in ((-0.42, 0.74), (0.42, 0.80), (0.0, 0.97)):
            t = np.linspace(-1, 1, 10)
            half = r * 0.44 * np.sqrt(np.clip(1 - np.abs(t) ** 2.4, 0, 1))
            cy = y + r * 0.85 * t
            cx = x + dx * r * (0.55 + 0.45 * (t + 1) / 2)
            self.poly(list(zip(cx - half, cy)) + list(zip((cx + half)[::-1], cy[::-1])), k, 1.0)

    def spike(self, x, y0, y1, r):
        n = max(5, int((y1 - y0) / (r * 0.72)))
        for i in range(n):
            t = i / (n - 1)
            size = r * (1.0 - 0.62 * t)
            for s in rng.permutation([-1, 0, 1]):
                self.oval(x + s * size * 0.72, y0 + (y1 - y0) * t + (0 if s else size * 0.2), size * 0.62, size * 0.56, 0.66 + 0.28 * t + 0.10 * (s == 0), 1.0)

    def bell(self, x, y, r, s):
        self.poly([(x - r * 0.35, y + r), (x + r * 0.35, y + r), (x + r * 0.62, y), (x + r * 0.95, y - r * 0.75), (x + r * 0.35, y - r * 0.52), (x, y - r * 0.85), (x - r * 0.35, y - r * 0.52), (x - r * 0.95, y - r * 0.75), (x - r * 0.62, y)], 0.88, 1.0)
        self.oval(x - s * r * 0.2, y + r * 0.15, r * 0.2, r * 0.55, 1.0, 1.0)

    def fern(self, x, lean, h, tone):
        n = 15
        t = np.linspace(0, 1, n)
        cx, cy = x + lean * t ** 1.5, h * np.sin(t * np.pi * 0.62) / np.sin(np.pi * 0.62)
        for i in range(1, n):
            along = np.arctan2(cy[i] - cy[i - 1], cx[i] - cx[i - 1])
            size = 15.0 * np.sin(np.pi * min(t[i] * 0.9 + 0.12, 1.0)) ** 0.8 + 1.0
            light = tone * (0.34 + 0.52 * t[i])
            for s, k in ((-1, 0.88), (1, 1.08)):
                a = along + s * 1.15
                self.oval(cx[i] + np.cos(a) * size * 0.5, cy[i] + np.sin(a) * size * 0.5, size * 0.55, 2.9, light * k, 0, 0, a)
        for i in range(n - 1):
            self.poly([(cx[i] - 1.0, cy[i]), (cx[i] + 1.0, cy[i]), (cx[i + 1] + 0.7, cy[i + 1]), (cx[i + 1] - 0.7, cy[i + 1])], tone * 0.5)

    # Down to size, the colours of the outline carried out past it so no dark rim shows.
    def done(self):
        a = np.asarray(self.im).astype(float) / 255.0
        al = a[..., 3:]
        small = lambda q: q.reshape(H, UP, W, UP, -1).mean((1, 3))
        alpha = small(al)
        rgb = small(a[..., :3] * al) / np.maximum(alpha, 1e-6)
        spread = Image.fromarray((np.concatenate([rgb * (alpha > 0.02), alpha > 0.02], -1) * 255).astype(np.uint8), "RGBA")
        for _ in range(5):
            q = np.asarray(spread).astype(float) / 255.0
            pre = Image.fromarray((np.concatenate([q[..., :3] * q[..., 3:], q[..., 3:]], -1) * 255).astype(np.uint8), "RGBA").filter(ImageFilter.GaussianBlur(2))
            b = np.asarray(pre).astype(float) / 255.0
            near = b[..., 3:] > 0.01
            fill = np.where(near, b[..., :3] / np.maximum(b[..., 3:], 1e-3), 0)
            keep = q[..., 3:] > 0.5
            q = np.concatenate([np.where(keep, q[..., :3], fill), np.where(keep | near, 1.0, 0.0)], -1)
            spread = Image.fromarray((np.clip(q, 0, 1) * 255).astype(np.uint8), "RGBA")
        out = np.asarray(spread).astype(float) / 255.0
        solid = alpha > 0.4
        return np.concatenate([np.where(solid, rgb, out[..., :3]), alpha], -1)


def heads(count, low, high, edge=20):
    xs = np.linspace(edge, W - edge, count) + rng.uniform(-6, 6, count)
    ys = np.array([rng.uniform(low, high) * (1 - 0.35 * abs(x / W * 2 - 1) ** 2) for x in xs])
    return [(xs[i], ys[i]) for i in np.argsort(-ys)]


def short():
    c = Card()
    c.grass(14, 34, 64, tone=0.86)
    c.grass(12, 22, 50)
    return c


def tall():
    c = Card()
    c.grass(11, 50, 88, 6.0, tone=0.82)
    for x, y in heads(4, 84, 116):
        ex, ey = c.blade(x, rng.uniform(-14, 14), y, 2.6, 1.0, 0.0, 0.5)
        for i in range(6):
            c.oval(ex + (-1) ** i * 2.4, ey - i * 3.6 + 4, 2.3, 3.8, 0.96 - 0.03 * i, 0.0, 0.14, (-1) ** i * -0.5)
    c.grass(12, 28, 60)
    return c


def daisies():
    c = Card()
    c.grass(12, 34, 58, tone=0.84)
    for x, y in heads(5, 50, 108):
        ex, ey = c.blade(x, rng.uniform(-9, 9), y, 2.8, 0.9, 0.0, 0.6)
        c.daisy(ex, ey, rng.uniform(11.5, 15.5))
    c.grass(10, 18, 40)
    return c


def tulips():
    c = Card()
    c.grass(9, 34, 60, 8.5, tone=0.80)
    for x, y in heads(4, 58, 104):
        ex, ey = c.blade(x, rng.uniform(-7, 7), y, 3.4, 0.9, 0.0, 0.7)
        c.tulip(ex, ey + 4, rng.uniform(11.0, 14.0))
    c.grass(9, 20, 44, 8.5)
    return c


def spikes():
    c = Card()
    c.grass(11, 28, 50, tone=0.82)
    for x, y in heads(5, 70, 121, 18):
        c.blade(x, 0, y - 6, 3.0, 0.85, 0.0, 0.7)
        c.spike(x, y * 0.40, y, rng.uniform(8.0, 10.0))
    c.grass(11, 16, 38)
    return c


def ferns():
    c = Card()
    for i in rng.permutation(6):
        s = i / 5 * 2 - 1
        c.fern(W / 2 + s * 12, s * 44 + rng.uniform(-6, 6), (98 - 44 * abs(s)) * rng.uniform(0.9, 1.1), rng.uniform(0.84, 1.1))
    c.grass(5, 14, 30, 6, 40)
    return c


def bells():
    c = Card()
    c.grass(11, 30, 60, 7.0, tone=0.80)
    for x, y in heads(4, 62, 108, 28):
        s = 1 if rng.random() < 0.5 else -1
        ex, ey = c.blade(x, s * 13, y, 2.8, 0.9, 0.0, 0.6)
        for i in range(4):
            c.bell(ex - s * (i * 4.2 - 3), ey - 6 - i * 12 + (i % 2) * 3, 7.6 - i * 0.5, s)
    c.grass(10, 18, 42)
    return c


def carpet():
    c = Card()
    c.grass(15, 20, 40, 7.0, tone=0.84)
    for x, y in heads(16, 14, 56, 12):
        c.daisy(x, y, rng.uniform(6.0, 9.0), 0.8)
    c.grass(8, 10, 24, 7.0)
    return c


cards = [f().done() for f in (short, tall, daisies, tulips, spikes, ferns, bells, carpet) for _ in range(2)]
# Nothing touches a picture's sides or its top: neighbours must not show there.
for c in cards:
    c[:2, :, 3] = 0
    c[:, :2, 3] = 0
    c[:, -2:, 3] = 0
sheet = np.concatenate([np.concatenate(cards[i:i + 4], 1) for i in range(0, 16, 4)], 0)
Image.fromarray((np.clip(sheet, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(sys.argv[1] + "/plants.png")
