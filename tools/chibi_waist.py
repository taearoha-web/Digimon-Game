#!/usr/bin/env python3
"""Presses the hero bodies' own belts, pouches and shirt folds flat against the waist, so
none of it pokes through the slim outfits worn over them (SlimFit, BodyFit). The original
bodies' waist is the measure; what stands out further keeps a fifth of it. Run once on the
bodies as imported (a second run presses a little more):  python3 tools/chibi_waist.py
"""
import json
import re
import struct
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
BODIES = {"boy": "", "girl": "", "silver": "0_1", "ninja": "0_2", "curly": "0_3", "lavender": "1_1", "braid": "1_2", "bun": "1_3"}
WAIST = np.array([0.125, 0.1])  # the outfits' waist, half width and depth
FREE = 0.9                      # up to here (a share of it) nothing changes
KEEP = 0.2
TYPES = {5126: "<f4", 5123: "<u2", 5121: "u1", 5125: "<u4"}
SIZES = {"VEC3": 3, "VEC4": 4, "MAT4": 16}


def fits():
    """The chest's fit of each picked body, as BodyFit has it."""
    out = {}
    for line in (ROOT / "characters/regalia/body_fit.gd").read_text().splitlines():
        m = re.match(r'\s*"(\d_\d)": .*?"Chest": \[Vector3\(([^)]*)\), Vector3(?:\.ONE|\(([^)]*)\))', line)
        if m:
            out[m[1]] = [np.array([float(x) for x in g.split(",")]) if g else np.ones(3) for g in (m[2], m[3])]
    return out


def press(path, fit):
    raw = bytearray(path.read_bytes())
    head = struct.unpack("<I", raw[12:16])[0]
    doc = json.loads(raw[20:20 + head])
    start = 28 + head

    def read(i):
        a = doc["accessors"][i]
        v = doc["bufferViews"][a["bufferView"]]
        kind, n = np.dtype(TYPES[a["componentType"]]), SIZES[a["type"]]
        step = v.get("byteStride", 0) or kind.itemsize * n
        at = start + v.get("byteOffset", 0) + a.get("byteOffset", 0)
        where = at + np.arange(a["count"])[:, None] * step + np.arange(kind.itemsize * n)[None]
        return np.frombuffer(bytes(raw), np.uint8)[where].copy().view(kind).reshape(a["count"], n), where

    skin = doc["skins"][0]
    names = [doc["nodes"][k]["name"] for k in skin["joints"]]
    binds = read(skin["inverseBindMatrices"])[0].reshape(-1, 4, 4).transpose(0, 2, 1)
    chest = np.linalg.inv(binds[names.index("Chest")])[:3, 3]
    trunk = [k for k, n in enumerate(names) if n in ("Hips", "Spine", "Chest")]
    moved = 0
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            at = prim["attributes"]
            if "JOINTS_0" not in at:
                continue
            points, where = read(at["POSITION"])
            joints = read(at["JOINTS_0"])[0]
            weights = read(at["WEIGHTS_0"])[0].astype(float)
            weights /= np.maximum(weights.sum(1, keepdims=True), 1e-9)
            share = (weights * np.isin(joints, trunk)).sum(1)
            own = (points - chest - fit[0]) / fit[1] + np.array([0, 0, 0.006])
            flat = own[:, [0, 2]]
            far = np.sqrt(((flat / WAIST) ** 2).sum(1))
            out = far > FREE
            # From the hips up to under the arms, fading out at both ends.
            y = points[:, 1]
            band = np.clip((y - 0.2) / 0.05, 0, 1) * np.clip((chest[1] + 0.02 - y) / 0.05, 0, 1)
            much = np.clip(share * 1.5, 0, 1) * band * out
            to = (FREE + (far - FREE) * KEEP) / np.maximum(far, 1e-9)
            own[:, [0, 2]] = flat * (1 + (to - 1) * much)[:, None]
            new = ((own - np.array([0, 0, 0.006])) * fit[1] + chest + fit[0]).astype("<f4")
            new = np.where(much[:, None] > 0, new, points)
            np_raw = np.frombuffer(raw, np.uint8)
            np_raw[where] = new.view(np.uint8).reshape(len(new), -1)
            moved += int((much > 0).sum())
            print("   largest move %.3f" % np.abs(new - points).max(), end="")
    path.write_bytes(raw)
    print("  %s: %d points" % (path.name, moved))


if __name__ == "__main__":
    known = fits()
    for name, key in BODIES.items():
        press(ROOT / ("assets/models/heroes/chibi_%s.glb" % name), known.get(key, [np.zeros(3), np.ones(3)]))
