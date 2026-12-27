# Draws the two small painted textures of the town that do not depend on its plan (the
# mask that does: tools/bake_town_ground.gd). Own work, no photos.
#   python3 -I tools/make_town_ground_tile.py assets/textures/town
# ground_tile.png, 512 x 512, one tile = 4 m of ground (shaders/town_ground.gdshader):
#   R  the cobbles' light: rounded stones lit from the south-west, dark in the joints (0.5 = as painted)
#   G  each stone's own tone
#   B  brush strokes of grass (0.5 = as painted)
#   A  small flowers in the grass, brightest at the petals' tips
# clouds.png, 1024 x 512, four storybook clouds (2 x 2), white tops over a lilac shade.
import sys

import numpy as np
from PIL import Image, ImageFilter

SIZE = 512
METRES = 4.0
rng = np.random.default_rng(20240607)


def wrap(d):
    return d - np.round(d)


def cobbles():
    n = 188
    pts = rng.random((n, 2))
    grid = (np.stack(np.meshgrid(np.arange(96), np.arange(96)), -1).reshape(-1, 2) + 0.5) / 96
    for _ in range(9):  # Lloyd: evens the stones out, not quite to a honeycomb
        d = wrap(grid[:, None] - pts[None])
        near = np.argmin((d ** 2).sum(-1), 1)
        for i in range(n):
            own = near == i
            if own.any():
                pts[i] = (pts[i] + 0.8 * wrap(grid[own] - pts[i]).mean(0)) % 1.0
    ax = (np.arange(SIZE) + 0.5) / SIZE
    x, y = np.meshgrid(ax, ax)
    height = np.zeros((SIZE, SIZE))
    tone = np.zeros((SIZE, SIZE))
    tones = rng.random(n)
    # Wobble the outline a little, so no edge is ruled.
    wx = x + 0.0022 * np.sin(2 * np.pi * (5 * y + 0.3)) + 0.0014 * np.sin(2 * np.pi * (11 * y + 3 * x))
    wy = y + 0.0022 * np.sin(2 * np.pi * (6 * x + 0.1)) + 0.0014 * np.sin(2 * np.pi * (13 * x - 4 * y))
    for row in range(SIZE):
        p = np.stack([wx[row], wy[row]], -1)
        d = wrap(p[:, None] - pts[None])
        dist = (d ** 2).sum(-1)
        order = np.argpartition(dist, 9, axis=1)[:, :9]
        r = np.arange(SIZE)
        own = order[r, np.argmin(dist[r[:, None], order], 1)]
        a = -d[r, own]
        edge = np.zeros(SIZE)
        k = 90.0
        for j in range(9):
            o = order[:, j]
            b = -d[r, o]
            ab = b - a
            l = np.maximum(np.sqrt((ab ** 2).sum(-1)), 1e-6)
            e = np.where(o == own, 9.0, (((a + b) * 0.5) * ab).sum(-1) / l)
            edge += np.where(o == own, 0.0, np.exp(-k * np.minimum(e, 0.5) * 1.6))
        height[row] = -np.log(edge + 1e-9) / (k * 1.6)  # metres / METRES to the joint, corners rounded
        tone[row] = tones[own]
    h = height * METRES
    joint = 0.0095
    dome = np.clip((h - joint) / 0.075, 0, 1)
    dome = np.sqrt(np.clip(1 - (1 - dome) ** 2, 0, 1))
    soft = blur(dome, 1.3)
    gx = np.roll(soft, -1, 1) - np.roll(soft, 1, 1)
    gy = np.roll(soft, -1, 0) - np.roll(soft, 1, 0)
    # Sun in the south-west: slopes facing -x / +z catch it.
    lit = gx * 0.62 - gy * 0.78
    body = 0.5 + 1.15 * np.clip(lit, -0.16, 0.13) + 0.035 * soft
    grain = blur(rng.standard_normal((SIZE, SIZE)), 0.9) * 0.018 + blur(rng.standard_normal((SIZE, SIZE)), 5.0) * 0.10
    body += grain
    stone = np.clip((h - joint * 0.45) / (joint * 0.9), 0, 1)
    light = 0.16 + (body - 0.16) * stone
    tone = 0.5 + (tone - 0.5) * stone
    return light, tone


def blur(a, sigma):
    r = int(sigma * 3 + 1)
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2)
    k /= k.sum()
    for axis in (0, 1):
        out = np.zeros_like(a)
        for i, w in zip(range(-r, r + 1), k):
            out += w * np.roll(a, i, axis)
        a = out
    return a


def grass():
    big = SIZE * 2
    out = np.full((big, big), 0.5)
    base = blur(rng.standard_normal((big, big)), 34.0)
    out += base / base.std() * 0.035
    count = 5200
    for i in range(count):
        cx, cy = rng.random(2) * big
        length = rng.uniform(26, 62)
        lean = rng.normal(0, 0.42) + 0.5 * np.sin(cx / big * 2 * np.pi) * np.cos(cy / big * 2 * np.pi)
        bend = rng.normal(0, 0.35)
        value = rng.normal(0.0, 0.058) + 0.012
        width = rng.uniform(2.4, 4.6)
        steps = int(length)
        t = np.linspace(0, 1, steps)
        ang = lean + bend * t
        px = cx + np.cumsum(np.sin(ang))
        py = cy - np.cumsum(np.cos(ang))
        w = width * (1 - t) ** 0.7 + 0.35
        for s in range(steps):
            r = int(np.ceil(w[s])) + 1
            xs = np.arange(int(px[s]) - r, int(px[s]) + r + 1)
            ys = np.arange(int(py[s]) - r, int(py[s]) + r + 1)
            gx, gy = np.meshgrid(xs, ys)
            d = np.sqrt((gx - px[s]) ** 2 + (gy - py[s]) ** 2)
            a = np.clip(w[s] - d + 0.5, 0, 1) * 0.5
            ix = np.ix_(ys % big, xs % big)
            goal = 0.5 + value * (0.35 + 0.9 * t[s])
            out[ix] = out[ix] * (1 - a) + goal * a
    return out.reshape(SIZE, 2, SIZE, 2).mean((1, 3))


def flowers():
    big = SIZE * 2
    out = np.zeros((big, big))
    spots = []
    tries = 0
    while len(spots) < 58 and tries < 9000:
        tries += 1
        p = rng.random(2) * big
        if all(np.hypot(*(((p - q + big / 2) % big) - big / 2)) > 66 for q in spots):
            spots.append(p)
    for i, (cx, cy) in enumerate(spots):
        r = rng.uniform(13, 24)
        turn = rng.random() * 6.283
        n = 5 if i % 3 else 6
        m = int(r) + 3
        xs = np.arange(int(cx) - m, int(cx) + m + 1)
        ys = np.arange(int(cy) - m, int(cy) + m + 1)
        gx, gy = np.meshgrid(xs, ys)
        dx, dy = gx - cx, gy - cy
        d = np.hypot(dx, dy)
        a = np.arctan2(dy, dx) + turn
        rim = r * (0.62 + 0.38 * np.abs(np.cos(a * n / 2)) ** 0.7)
        inside = np.clip(rim - d + 0.5, 0, 1)
        shade = 0.74 + 0.26 * np.clip(d / r, 0, 1)
        heart = np.clip(r * 0.27 - d + 0.5, 0, 1)
        value = inside * (shade * (1 - heart) + 0.45 * heart)
        ix = np.ix_(ys % big, xs % big)
        out[ix] = np.maximum(out[ix], value)
    return out.reshape(SIZE, 2, SIZE, 2).mean((1, 3))


def cloud(w, h, seed):
    """One cumulus: a flat foot, round heads, each ball shaded from its lit top to a lilac foot."""
    r = np.random.default_rng(seed)
    s = 2
    W, H = w * s, h * s
    y, x = np.mgrid[0:H, 0:W].astype(float)
    foot = H * 0.80
    alpha = np.zeros((H, W))
    rgb = np.zeros((H, W, 3))
    top = np.array([1.0, 0.995, 0.975])
    mid = np.array([0.86, 0.915, 0.995])
    low = np.array([0.66, 0.735, 0.945])
    balls = []
    n = 26
    for i in range(n):
        t = (i + 0.5) / n
        u = (t * 2 - 1)
        body = (1 - abs(u) ** 1.8)
        big = H * (0.085 + 0.17 * body * r.uniform(0.7, 1.15))
        for level in range(1 + int(body * 3.2)):
            cx = W * (0.5 + 0.40 * u) + r.normal(0, W * 0.02)
            cy = foot - big * 0.55 - level * H * 0.135 * r.uniform(0.75, 1.1)
            balls.append((cy, cx, big * (1.0 - 0.13 * level) * r.uniform(0.85, 1.1)))
    balls.sort()  # the high ones first (behind), the low ones over them
    for cy, cx, rad in balls:
        d = np.hypot(x - cx, (y - cy) * 1.04)
        # Small scallops along every ball's rim.
        a = np.arctan2(y - cy, x - cx)
        rim = rad * (1 + 0.035 * np.sin(a * 7 + cx) + 0.02 * np.sin(a * 13 + cy))
        cover = np.clip((rim - d) / 2.2, 0, 1)
        wavy = foot + H * 0.012 * np.sin(x / W * 31 + seed) + H * 0.008 * np.sin(x / W * 67)
        cover *= np.clip((wavy - y) / (H * 0.03) + 0.5, 0, 1)
        up = np.clip(((cy - y) * 0.86 + (cx - x) * 0.40) / rad * 0.5 + 0.5, 0, 1)
        up = np.clip(up * 0.90 + 0.10 * np.clip((foot - y) / (H * 0.62), 0, 1), 0, 1)
        k = np.clip((up - 0.60) / 0.26, 0, 1)[..., None]
        k2 = np.clip((up - 0.26) / 0.36, 0, 1)[..., None]
        col = (low * (1 - k2) + mid * k2) * (1 - k) + top * k
        rgb = rgb * (1 - cover[..., None]) + col * cover[..., None]
        alpha = 1 - (1 - alpha) * (1 - cover)
    # Colour under the clear parts, so the soft edge never turns grey.
    fill = np.where(alpha[..., None] > 0.02, rgb / np.maximum(alpha[..., None], 0.02), top)
    fill = np.clip(fill, 0, 1)
    out = np.concatenate([fill, alpha[..., None]], -1)
    out = out.reshape(h, s, w, s, 4).mean((1, 3))
    img = Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    a = img.getchannel("A").filter(ImageFilter.GaussianBlur(1.1))
    img.putalpha(a)
    return img


def main(folder):
    light, tone = cobbles()
    data = np.stack([light, tone, grass(), flowers()], -1)
    Image.fromarray((np.clip(data, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(folder + "/ground_tile.png", optimize=True)
    sheet = Image.new("RGBA", (1024, 512))
    for i in range(4):
        sheet.paste(cloud(512, 256, 11 + i * 7), ((i % 2) * 512, (i // 2) * 256))
    sheet.save(folder + "/clouds.png", optimize=True)


main(sys.argv[1])
