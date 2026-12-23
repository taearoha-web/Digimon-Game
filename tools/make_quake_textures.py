#!/usr/bin/env python3
"""Bakes the two small data pictures of combat/ascend_ult/_quake_kit.gd. Own work: every
pixel is computed here, no outside art.
  python3 tools/make_quake_textures.py
quake_puffs.png  256 px, 2x2 puffs of smoke, each a heap of balls seen from the front:
                 R, G = the surface's normal (right, up), B = how open it lies (the creases
                 between the balls are dark), A = how thick the smoke is
quake_noise.png  128 px, seamless: R = soft clouds, G = distance from the nearest crack of a
                 broken crust (0 on the crack), B = billows"""
import math
import os

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures", "quake")


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def puff(seed, px=128, over=2):
    """One heap: big balls inside, small ones round the edge, melted into each other."""
    rng = np.random.default_rng(seed)
    n = px * over
    ax = (np.arange(n) + 0.5) / n * 2.0 - 1.0
    x, y = np.meshgrid(ax, -ax)
    # The outline is ragged: the balls are looked up through a bent picture.
    x = x + value_noise(n, 5, seed + 1) * 0.16 + value_noise(n, 13, seed + 3) * 0.05
    y = y + value_noise(n, 5, seed + 2) * 0.16 + value_noise(n, 13, seed + 4) * 0.05
    balls = [(0.0, -0.04, 0.0, 0.56)]
    for i in range(6):
        a = i / 6 * math.tau + rng.uniform(-0.35, 0.35)
        d = rng.uniform(0.34, 0.46)
        balls.append((math.cos(a) * d, math.sin(a) * d, rng.uniform(-0.05, 0.15), rng.uniform(0.28, 0.4)))
    for i in range(9):
        a = i / 9 * math.tau + rng.uniform(-0.3, 0.3)
        d = rng.uniform(0.56, 0.68)
        balls.append((math.cos(a) * d, math.sin(a) * d, rng.uniform(-0.12, 0.05), rng.uniform(0.14, 0.24)))
    for i in range(7):
        a = i / 7 * math.tau + rng.uniform(-0.4, 0.4)
        d = rng.uniform(0.14, 0.44)
        balls.append((math.cos(a) * d, math.sin(a) * d, rng.uniform(0.3, 0.44), rng.uniform(0.17, 0.27)))
    soft = 0.022
    total = np.full((n, n), math.exp(-0.32 / soft))
    top = np.full((n, n), -0.32)
    thick = np.zeros((n, n))
    for bx, by, bz, r in balls:
        h = np.sqrt(np.maximum(r * r - (x - bx) ** 2 - (y - by) ** 2, 0.0))
        z = np.where(h > 0.0, bz + h, -0.32)
        total += np.exp(z / soft) * (h > 0.0)
        top = np.maximum(top, z)
        thick += h
    z = np.log(total) * soft
    z = z + value_noise(n, 9, seed + 5) * 0.04 + value_noise(n, 21, seed + 6) * 0.012
    z = blur(blur(z, 1.6), 1.6)
    step = 2.0 / n
    gx = (np.roll(z, -1, 1) - np.roll(z, 1, 1)) / (2 * step)
    gy = (np.roll(z, 1, 0) - np.roll(z, -1, 0)) / (2 * step)
    size = np.sqrt(gx * gx + gy * gy + 1.0)
    nx, ny = -gx / size, -gy / size
    # The heap as a whole is round too: part of the normal follows the big ball.
    nx = np.clip(nx * 0.7 + x * 0.42, -1, 1)
    ny = np.clip(ny * 0.7 + y * 0.42, -1, 1)
    # A crease lies below its surroundings.
    wide = np.maximum(z, 0.25)
    z = np.maximum(z, 0.25)
    for _ in range(12):
        wide = blur(wide, 2.2)
    open_ = np.clip(0.75 + (z - wide) * 5.5, 0.0, 1.0)
    # Nothing reaches the picture's border.
    rr = np.sqrt(ax[None, :] ** 2 + ax[:, None] ** 2)
    alpha = blur(blur(smooth(0.0, 1.05, thick), 2.4), 2.4) * (1.0 - smooth(0.78, 0.94, rr))
    out = np.stack([nx * 0.5 + 0.5, ny * 0.5 + 0.5, open_, alpha], -1)
    # Averaged down with the colours weighted by the alpha.
    a = out[..., 3:4]
    w = np.maximum(a, 1e-3)
    def down(m):
        return m.reshape(px, over, px, over, -1).mean((1, 3))
    rgb = down(out[..., :3] * w) / down(w)
    return np.concatenate([rgb, down(a)], -1)


def blur(img, r):
    """A small soft blur of a tile (wraps, but its edge is empty)."""
    k = np.exp(-0.5 * (np.arange(-3, 4) / r) ** 2)
    k /= k.sum()
    for axis in (0, 1):
        img = sum(np.roll(img, i - 3, axis) * k[i] for i in range(7))
    return img


def value_noise(px, period, seed):
    rng = np.random.default_rng(seed)
    ang = rng.uniform(0, math.tau, (period, period))
    gx, gy = np.cos(ang), np.sin(ang)
    t = (np.arange(px) + 0.5) / px * period
    u, v = np.meshgrid(t, t)
    iu, iv = np.floor(u).astype(int), np.floor(v).astype(int)
    fu, fv = u - iu, v - iv
    def corner(a, b):
        i, j = (iu + a) % period, (iv + b) % period
        return gx[j, i] * (fu - a) + gy[j, i] * (fv - b)
    su, sv = (f * f * f * (f * (f * 6 - 15) + 10) for f in (fu, fv))
    lo = corner(0, 0) * (1 - su) + corner(1, 0) * su
    hi = corner(0, 1) * (1 - su) + corner(1, 1) * su
    return lo * (1 - sv) + hi * sv


def norm(m):
    return (m - m.min()) / (m.max() - m.min())


def cracks(px, cells, seed):
    """Distance to the border between the two nearest of a jittered grid's points."""
    rng = np.random.default_rng(seed)
    pts = (np.stack(np.meshgrid(np.arange(cells), np.arange(cells)), -1) + rng.uniform(0.12, 0.88, (cells, cells, 2))).reshape(-1, 2)
    t = (np.arange(px) + 0.5) / px * cells
    u, v = np.meshgrid(t, t)
    # The crust breaks along bent lines, not ruled ones.
    bend = cells * 0.05
    u = u + value_noise(px, 8, seed + 1) * bend * 1.6
    v = v + value_noise(px, 8, seed + 2) * bend * 1.6
    f1 = np.full((px, px), 9.0)
    f2 = np.full((px, px), 9.0)
    for p in pts:
        for ox in (-cells, 0, cells):
            for oy in (-cells, 0, cells):
                d = np.hypot(u - p[0] - ox, v - p[1] - oy)
                f2 = np.where(d < f1, f1, np.minimum(f2, d))
                f1 = np.minimum(f1, d)
    return np.clip((f2 - f1) / 0.62, 0.0, 1.0)


def main():
    os.makedirs(OUT, exist_ok=True)
    tiles = [blur(puff(s), 0.8) for s in (3, 11, 27, 40)]
    sheet = np.concatenate([np.concatenate(tiles[:2], 1), np.concatenate(tiles[2:], 1)], 0)
    Image.fromarray((np.clip(sheet, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, "quake_puffs.png"), optimize=True)
    px = 128
    cloud = norm(sum(value_noise(px, 4 * 2 ** o, 5 + o) * 0.5 ** o for o in range(4)))
    cloud = np.clip((cloud - 0.5) * 1.25 + 0.5, 0, 1)
    billow = norm(sum(np.abs(value_noise(px, 4 * 2 ** o, 50 + o)) * 0.5 ** o for o in range(4)))
    noise = np.stack([cloud, cracks(px, 5, 9), billow], -1)
    Image.fromarray((np.clip(noise, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB").save(os.path.join(OUT, "quake_noise.png"), optimize=True)


if __name__ == "__main__":
    main()
