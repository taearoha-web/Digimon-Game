"""Bake the hair mask of a chibi body whose rig has no hair bones (silver, ninja, curly,
lavender, braid, bun): which texels are hair, found by colour and by place.
usage: python3 tools/chibi_hair_mask.py NAME [PREVIEW.png]     (chibi_NAME.glb + its basecolor)

Every texel of the head gets its place in space from its triangle. Hair colours are learnt from
the crown and the back of the head, skin and eye colours from the middle of the face; a texel is
hair when it is nearer to the hair's colours, and outside the face oval any texel of the head is.
Written to chibi_NAME_look_mask.png: B = the hair's mean brightness (0 = not hair), which
shaders/chibi_outfit.gdshader reads as "hair, whatever its own colour"; R and G stay empty.
"""
import sys, json, struct
import numpy as np
from PIL import Image, ImageFilter

SIZE = 512
# A tail or braid lying on the clothes: its box (x, y, z from and to) and how near to the hair's colours.
TAIL = {"ninja": ((0.045, 0.14), (0.52, 0.76), (-0.06, 0.10), 9.0), "braid": ((0.03, 0.15), (0.44, 0.655), (-0.05, 0.16), 14.0)}
# How high over the eyes the bare forehead reaches, where it has the hair's own colour.
FOREHEAD = {"braid": 0.085, "bun": 0.105}
# Height of the eyes, and the face's half height and half width.
FACE = {"silver": (0.784, 0.10, 0.105), "ninja": (0.794, 0.10, 0.105), "curly": (0.774, 0.11, 0.115), "lavender": (0.776, 0.09, 0.105), "braid": (0.744, 0.10, 0.10), "bun": (0.776, 0.10, 0.11)}
name = sys.argv[1]
raw = open(f"assets/models/heroes/chibi_{name}.glb", "rb").read()
jlen = struct.unpack_from("<I", raw, 12)[0]
gl = json.loads(raw[20:20 + jlen])
bin0 = raw[28 + jlen:]
CT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def read(i):
    a = gl["accessors"][i]
    v = gl["bufferViews"][a["bufferView"]]
    n = a["count"] * NC[a["type"]]
    arr = np.frombuffer(bin0, CT[a["componentType"]], n, v.get("byteOffset", 0) + a.get("byteOffset", 0)).astype(np.float64)
    if a.get("normalized"):
        arr /= 255.0 if a["componentType"] == 5121 else 65535.0
    return arr.reshape(a["count"], NC[a["type"]]) if NC[a["type"]] > 1 else arr


prim = gl["meshes"][0]["primitives"][0]
V, N, UV = (read(prim["attributes"][k]) for k in ("POSITION", "NORMAL", "TEXCOORD_0"))
JJ = read(prim["attributes"]["JOINTS_0"]).astype(int)
WW = read(prim["attributes"]["WEIGHTS_0"])
F = read(prim["indices"]).astype(int).reshape(-1, 3)
names = [gl["nodes"][j]["name"] for j in gl["skins"][0]["joints"]]
head = (WW * np.array([n == "Head" for n in names])[JJ]).sum(axis=1)
tex = Image.open(f"assets/models/heroes/chibi_{name}_basecolor.jpg").convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
rgb = np.asarray(tex).astype(np.float64) / 255.0

pos = np.full((SIZE, SIZE, 3), np.nan)
nor = np.zeros((SIZE, SIZE, 3))
hw = np.zeros((SIZE, SIZE))
for tri in F:
    if head[tri].max() < 0.3 and not (name in TAIL and V[tri][:, 1].max() > 0.42):
        continue
    uv = UV[tri] * SIZE
    x0, y0 = np.floor(uv.min(0)).astype(int) - 1
    x1, y1 = np.ceil(uv.max(0)).astype(int) + 1
    xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1 + 1, SIZE)), np.arange(max(y0, 0), min(y1 + 1, SIZE)))
    xs, ys = xs.ravel(), ys.ravel()
    a, b, c = uv
    den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-9:
        continue
    px, py = xs + 0.5, ys + 0.5
    l0 = ((b[1] - c[1]) * (px - c[0]) + (c[0] - b[0]) * (py - c[1])) / den
    l1 = ((c[1] - a[1]) * (px - c[0]) + (a[0] - c[0]) * (py - c[1])) / den
    l2 = 1 - l0 - l1
    e = 0.6 / max(1.0, np.sqrt(abs(den)))
    ok = (l0 >= -e) & (l1 >= -e) & (l2 >= -e)
    L = np.stack([l0, l1, l2], 1)[ok]
    pos[ys[ok], xs[ok]] = L @ V[tri]
    nor[ys[ok], xs[ok]] = L @ N[tri]
    hw[ys[ok], xs[ok]] = L @ head[tri]

on = ~np.isnan(pos[..., 0]) & (hw > (0.12 if name == "lavender" else 0.5))
P, C, M = pos[on], rgb[on], nor[on]
top = V[:, 1].max()
hy = np.percentile(P[:, 1], [1, 50, 99])
front = np.percentile(P[:, 2], 98)
back = np.percentile(P[:, 2], 2)
midz = (front + back) / 2


def lab(c):
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    xyz = lin @ np.array([[0.4124, 0.2126, 0.0193], [0.3576, 0.7152, 0.1192], [0.1805, 0.0722, 0.9505]]) / np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def centres(x, k):
    rng = np.random.default_rng(3)
    m = x[rng.choice(len(x), k, replace=False)]
    for _ in range(25):
        d = ((x[:, None] - m[None]) ** 2).sum(-1).argmin(1)
        m = np.array([x[d == i].mean(0) if (d == i).any() else m[i] for i in range(k)])
    return m


L = lab(C)
cy, ry, rx = FACE[name]
# The face oval, seen from the front.
oval = np.sqrt((P[:, 0] / rx) ** 2 + ((P[:, 1] - cy) / ry) ** 2)
faces = P[:, 2] > midz
hair_seed = (P[:, 1] > top - 0.06) | ((P[:, 2] < midz - 0.02) & (P[:, 1] > cy - 0.02))
skin_seed = faces & (oval < 0.8) & (P[:, 1] < cy - 0.02)
pick = lambda m, n: L[m][np.random.default_rng(1).choice(m.sum(), min(n, m.sum()), replace=False)]
W = np.array([0.55, 1.0, 1.0])
hc, sc = centres(pick(hair_seed, 6000) * W, 5), centres(pick(skin_seed, 6000) * W, 5)
dh = np.sqrt(((L[:, None] * W - hc[None]) ** 2).sum(-1)).min(1)
ds = np.sqrt(((L[:, None] * W - sc[None]) ** 2).sum(-1)).min(1)
score = ds - dh
# Place helps where colour cannot tell: behind and on the crown it is hair; the eyes, the mouth
# and the chin are the face, whatever their colour.
score += np.where(faces, 3.0, 30.0)
score[P[:, 1] > cy + 0.165] += 30
eyes = faces & (np.abs(np.abs(P[:, 0]) - 0.05) < 0.034) & (np.abs(P[:, 1] - cy) < 0.042) & (P[:, 2] > front - 0.085)
score[eyes] = -40
if name in FOREHEAD:
    score[faces & (np.abs(P[:, 0]) < 0.034) & (P[:, 1] < cy + FOREHEAD[name])] = -40
low = faces & (np.abs(P[:, 0]) < rx * 0.62) & (P[:, 1] < cy)
score[low] = -40
ear = (np.abs(P[:, 0]) > rx * 0.9) & (np.abs(P[:, 1] - cy) < 0.07) & (ds < dh)
score[ear] = -40
# What is neither (a scarf, a collar, the neck) is not hair.
if name != "lavender":
    score[(dh > 16) & (P[:, 1] < cy - 0.02)] = -40
score[(P[:, 1] < cy - 0.05) & (ds < dh)] = -40
grid = np.zeros((SIZE, SIZE))
grid[on] = np.clip(score, -40, 40)
have = on.astype(float)


def blur(a, r=3, sigma=1.6):
    k = np.exp(-np.arange(-r, r + 1) ** 2 / (2 * sigma ** 2))
    for ax in (0, 1):
        a = sum(w * np.roll(a, i - r, ax) for i, w in enumerate(k / k.sum()))
    return a


soft = blur(grid) / np.maximum(blur(have), 1e-3)
hair = on & (soft > 0)
if name in TAIL:
    box = TAIL[name]
    off = ~np.isnan(pos[..., 0]) & ~on
    for ax in range(3):
        off &= (np.nan_to_num(pos[..., ax], nan=-9.0) > box[ax][0]) & (np.nan_to_num(pos[..., ax], nan=-9.0) < box[ax][1])
    far = np.full((SIZE, SIZE), 99.0)
    far[off] = np.sqrt(((lab(rgb[off])[:, None] * W - hc[None]) ** 2).sum(-1)).min(1)
    near = blur(np.where(off, far, 30.0))
    tail = off & (near < box[3])
    print("tail texels", int(tail.sum()), "of", int(off.sum()))
    hair |= tail
    on |= tail
lum = rgb @ np.array([0.299, 0.587, 0.114])
mean = float(lum[hair].mean())
out = np.zeros((SIZE, SIZE, 3), np.uint8)
out[..., 2] = np.where(hair, int(round(mean * 255)), 0)
img = Image.fromarray(out)
grown = np.asarray(img.filter(ImageFilter.MaxFilter(3)))
img = Image.fromarray(np.where(on[..., None], out, grown).astype(np.uint8))
img.save(f"assets/models/heroes/chibi_{name}_look_mask.png", optimize=True)
print(name, "head texels", int(on.sum()), "hair", int(hair.sum()), "brightness %.2f" % mean, "y", hy.round(3), "z", round(back, 3), round(front, 3))
if len(sys.argv) > 2:
    # Seen from the front, the side and the back: the texture, and the hair in magenta.
    views = []
    q = pos[on]
    for ax, dz in ((0, 2), (2, 0), (0, 2)):
        for painted in (False, True):
            im = np.ones((300, 300, 3))
            flip = len(views) >= 4
            depth = q[:, dz] * (-1 if flip else 1)
            order = np.argsort(depth)
            u = ((q[:, ax] * (-1 if flip else 1) + 0.3) / 0.6 * 299).astype(int).clip(0, 299)
            v = ((1.02 - q[:, 1]) / 0.6 * 299).astype(int).clip(0, 299)
            col = rgb[on].copy()
            if painted:
                h = hair[on]
                col[h] = np.stack([col[h].mean(-1), col[h].mean(-1) * 0.2, col[h].mean(-1)], -1)
            for du in (0, 1):
                for dv in (0, 1):
                    im[(v + dv).clip(0, 299)[order], (u + du).clip(0, 299)[order]] = col[order]
            views.append(im)
    Image.fromarray((np.concatenate(views, 1) * 255).astype(np.uint8)).save(sys.argv[2])
