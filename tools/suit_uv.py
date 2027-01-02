"""Gives every hero body (assets/models/heroes/chibi_*.glb) a second UV set: the body
unrolled as a tailor's pattern, the same for all eight bodies, so one painted suit
(assets/textures/suits/, tools/suits/) fits each of them (shaders/chibi_outfit.gdshader).

  python tools/suit_uv.py [boy girl ...]      (numpy; run once after a body is made anew)

The pattern, 512 x 512:
  trunk  x 0-512, y 0-288: all the way round, the front in the middle (x 256), the seam down
         the back; the collar at y 8, the belt at y 168, the coat's or skirt's hem at y 264
  arm    x 0-192, y 288-512: round the arm, its outer side in the middle (x 96), the front at
         x 50, the seam inside; both arms wear the same one, mirrored
  leg    x 192-448, y 288-512: round the leg, its front in the middle (x 320), the outer side
         at x 384, the seam behind; the sole at y 510
"""
import json, os, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
HEROES = os.path.join(HERE, "..", "assets", "models", "heroes")
# Height (model units) of each body's collar, belt and hem, read off its own clothes.
BODIES = {
    "boy": (.665, .435, .365), "girl": (.665, .480, .365), "silver": (.695, .478, .300), "ninja": (.695, .500, .350),
    "curly": (.680, .430, .375), "lavender": (.680, .530, .295), "braid": (.640, .472, .335), "bun": (.660, .495, .275),
}
TRUNK_Y = (8.0, 168.0, 264.0)
SIZE = 512.0
TYPES = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def read(path):
    data = open(path, "rb").read()
    n = struct.unpack("<I", data[12:16])[0]
    return json.loads(data[20:20 + n]), data[20 + n + 8:]


def array(doc, blob, i):
    a = doc["accessors"][i]
    v = doc["bufferViews"][a["bufferView"]]
    kind, n = TYPES[a["componentType"]], WIDTH[a["type"]]
    start, size = v.get("byteOffset", 0) + a.get("byteOffset", 0), np.dtype(kind).itemsize * n
    step = v.get("byteStride", size)
    raw = np.frombuffer(blob, np.uint8, count=step * (a["count"] - 1) + size, offset=start)
    return np.lib.stride_tricks.as_strided(raw, (a["count"], size), (step, 1)).copy().view(kind).reshape(-1, n)


def pattern(name, doc, blob, at, tris):
    """The pattern's place of every corner of every triangle (a corner may lie elsewhere for
    its neighbour's: at a seam, or where a sleeve meets the coat)."""
    p = at["POSITION"].astype(float)
    skin = doc["skins"][0]
    bones = [doc["nodes"][k]["name"] for k in skin["joints"]]
    rest = array(doc, blob, skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    joint = {b: np.linalg.inv(rest[i])[:3, 3] for i, b in enumerate(bones)}

    def weight(words):
        mine = np.array([any(w in b for w in words) for b in bones])
        return (at["WEIGHTS_0"] * mine[at["JOINTS_0"]]).sum(1)[tris].mean(1)

    collar, belt, hem = BODIES[name]
    mid = p[tris].mean(1)
    sleeve = (weight(["UpperArm", "LowerArm", "Hand", "Thumb", "Index", "Middle", "Ring", "Little"]) > .5) | (
        (weight(["Shoulder"]) > .3) & (np.abs(mid[:, 0]) > .125) & (mid[:, 1] < .66))
    hose = ~sleeve & (mid[:, 1] < hem) & (weight(["UpperLeg", "LowerLeg", "Foot", "Toes"]) > .5)
    out = np.zeros((len(tris), 3, 2))
    corner = p[tris]

    def turned(angle, left, wide):
        """Angles to x; a triangle over the seam keeps to the side most of it is on."""
        u = angle / np.pi * .5 + .5
        over = u.max(1) - u.min(1) > .5
        near = np.median(u, axis=1) > .5
        u = np.where((over & near)[:, None] & (u < .5), 1., np.where((over & ~near)[:, None] & (u > .5), 0., u))
        return left + u * wide

    # The trunk.
    t = ~sleeve & ~hose
    body = corner[t & (mid[:, 1] > hem) & (mid[:, 1] < collar)]
    depth = .5 * (np.percentile(body[:, :, 2], 2) + np.percentile(body[:, :, 2], 98))
    c = corner[t]
    out[t, :, 0] = turned(np.arctan2(c[:, :, 0], c[:, :, 2] - depth), 2, 508)
    y = c[:, :, 1]
    down = np.where(y > belt, TRUNK_Y[1] - (y - belt) / (collar - belt) * (TRUNK_Y[1] - TRUNK_Y[0]),
                    TRUNK_Y[1] + (belt - y) / (belt - hem) * (TRUNK_Y[2] - TRUNK_Y[1]))
    out[t, :, 1] = np.clip(down, 1, 286)
    # The legs, each round the line of its own bones.
    for side, sign in (("Left", 1.), ("Right", -1.)):
        m = hose & (mid[:, 0] * sign > 0)
        c = corner[m]
        line = [joint[side + b] for b in ("Foot", "LowerLeg", "UpperLeg")]
        ys = [q[1] for q in line]
        x = np.interp(c[:, :, 1], ys, [q[0] for q in line])
        z = np.interp(c[:, :, 1], ys, [q[2] for q in line])
        out[m, :, 0] = turned(np.arctan2((c[:, :, 0] - x) * sign, c[:, :, 2] - z), 194, 252)
        out[m, :, 1] = np.clip(290 + (.38 - (c[:, :, 1] - p[:, 1].min())) / .38 * 220, 290, 510)
    # The arms, along the upper arm and the forearm.
    for side, sign in (("Left", 1.), ("Right", -1.)):
        m = sleeve & (mid[:, 0] * sign > 0)
        c = corner[m]
        a, b, e = (joint[side + k] for k in ("UpperArm", "LowerArm", "Hand"))
        l1, l2 = np.linalg.norm(b - a), np.linalg.norm(e - b)
        d1, d2 = (b - a) / l1, (e - b) / l2
        t2 = (c - b) @ d2
        low = t2 > 0
        t1 = np.minimum((c - a) @ d1, l1)
        axis = np.where(low[..., None], d2, d1)
        foot = np.where(low[..., None], b + d2 * t2[..., None], a + d1 * t1[..., None])
        along = np.where(low, l1 + t2, t1) / (l1 + l2)
        ahead = np.array([0, 0, 1.]) - axis * axis[..., 2:3]
        ahead /= np.linalg.norm(ahead, axis=-1)[..., None]
        outward = np.cross(ahead, axis)
        outward *= np.sign(outward[..., :1]) * sign
        off = c - foot
        out[m, :, 0] = turned(np.arctan2(-(off * ahead).sum(-1), (off * outward).sum(-1)), 2, 188)
        out[m, :, 1] = np.clip(290 + (along + .25) / 1.5 * 220, 290, 510)
    return out / SIZE


def write(path, doc, blob, at, tris, place):
    """The glb again with the pattern as TEXCOORD_1, a vertex split where it has two places."""
    prim = doc["meshes"][0]["primitives"][0]
    flat = np.round(place.reshape(-1, 2) * 8192).astype(np.int64)
    key = np.stack([tris.reshape(-1), flat[:, 0], flat[:, 1]], 1)
    uniq, first, index = np.unique(key, axis=0, return_index=True, return_inverse=True)
    source = uniq[:, 0]
    fresh = {k: v[source] for k, v in at.items() if k != "TEXCOORD_1"}
    fresh["TEXCOORD_1"] = place.reshape(-1, 2)[first].astype(np.float32)
    index = index.reshape(-1)
    swapped = {}
    for k, v in fresh.items():
        if k not in prim["attributes"]:
            doc["bufferViews"].append({"buffer": 0, "byteLength": 0, "target": 34962})
            doc["accessors"].append({"bufferView": len(doc["bufferViews"]) - 1, "componentType": 5126, "type": "VEC2", "count": 0})
            prim["attributes"][k] = len(doc["accessors"]) - 1
        a = doc["accessors"][prim["attributes"][k]]
        a["count"] = len(v)
        a.pop("byteOffset", None)
        doc["bufferViews"][a["bufferView"]].pop("byteStride", None)
        swapped[a["bufferView"]] = v.tobytes()
    a = doc["accessors"][prim["indices"]]
    a.update({"componentType": 5123 if len(source) < 65535 else 5125, "count": len(index)})
    a.pop("byteOffset", None)
    swapped[a["bufferView"]] = index.astype(TYPES[a["componentType"]]).tobytes()
    parts, at_byte = [], 0
    for i, v in enumerate(doc["bufferViews"]):
        raw = swapped.get(i, None)
        if raw is None:
            raw = blob[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
        v["byteOffset"], v["byteLength"] = at_byte, len(raw)
        raw += b"\0" * (-len(raw) % 4)
        parts.append(raw)
        at_byte += len(raw)
    body = b"".join(parts)
    doc["buffers"][0]["byteLength"] = len(body)
    head = json.dumps(doc, separators=(",", ":"), ensure_ascii=False).encode()
    head += b" " * (-len(head) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(head) + len(body)))
        f.write(struct.pack("<II", len(head), 0x4E4F534A) + head + struct.pack("<II", len(body), 0x004E4942) + body)
    return len(source)


def main():
    for name in sys.argv[1:] or BODIES:
        path = os.path.join(HEROES, "chibi_%s.glb" % name)
        doc, blob = read(path)
        prim = doc["meshes"][0]["primitives"][0]
        at = {k: array(doc, blob, i) for k, i in prim["attributes"].items()}
        tris = array(doc, blob, prim["indices"]).reshape(-1, 3).astype(np.int64)
        before = os.path.getsize(path)
        n = write(path, doc, blob, at, tris, pattern(name, doc, blob, at, tris))
        print("%s: %d vertices -> %d, %d KB -> %d KB" % (name, len(at["POSITION"]), n, before // 1024, os.path.getsize(path) // 1024))


if __name__ == "__main__":
    main()
