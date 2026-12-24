#!/usr/bin/env python3
"""The start page's pictures (tools/web/art) from the photographs of tests/tools/title_art.tscn.

    xvfb-run -a -s "-screen 0 3700x3700x24" godot --rendering-driver opengl3 --audio-driver Dummy \\
        --path . res://tests/tools/title_art.tscn -- tools/web/art/plan.json SHOTS
    python3 tools/title_art.py SHOTS

Every layer was photographed alone on black and on grey. What the grey shows through is what
the layer does not cover, so its light (auras, glows) comes out see-through as in the game.
Writes tools/web/art/<shot>-<layer>.webp, cut to what is painted, and layers.json with where
each piece lies on its picture in percent (package_web.py puts both into the page).
"""
import json
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "tools", "web", "art")
SIZES = {"land": (1800, 900), "port": (900, 1800)}
FLAT = {"land": (1200, 600), "port": (600, 1200)}


def see_through(on_black: np.ndarray, on_grey: np.ndarray) -> Image.Image:
    """Straight-alpha picture of a layer from its two photographs (floats 0..1)."""
    black, grey = on_black[2, 2], on_grey[2, 2]
    through = ((on_grey - on_black) / np.maximum(grey - black, 1e-3)).mean(axis=2)
    cover = np.clip(1.0 - through, 0.0, 1.0)
    light = np.clip(on_black - black * through[..., None], 0.0, 1.0)
    # Added light covers nothing: it needs as much opacity as it is bright.
    alpha = np.maximum(cover, light.max(axis=2))
    alpha[alpha < 0.02] = 0.0
    color = np.where(alpha[..., None] > 0, light / np.maximum(alpha[..., None], 1e-3), 0.0)
    return Image.fromarray((np.dstack([np.clip(color, 0, 1), alpha]) * 255 + 0.5).astype("uint8"), "RGBA")


def shrink(image: Image.Image, size: tuple) -> Image.Image:
    """Resized without dark edges (colours weighted by their opacity)."""
    return image.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")


def main() -> None:
    shots = sys.argv[1]
    with open(os.path.join(ART, "plan.json"), encoding="utf-8") as f:
        plan = json.load(f)["shots"]
    layers = {}
    for shot, spec in plan.items():
        size = SIZES[shot]
        read = lambda name: Image.open(os.path.join(shots, "%s_%s.png" % (shot, name))).convert("RGB")
        read("all").resize(FLAT[shot], Image.LANCZOS).save(os.path.join(ART, shot + "-flat.webp"), quality=74, method=6)
        read("back").resize(size, Image.LANCZOS).save(os.path.join(ART, shot + "-back.webp"), quality=80, method=6)
        layers[shot] = {"back": [0, 0, 100, 100]}
        for layer in ["fox"] + sorted({h.get("layer", "front") for h in spec["heroes"]}, key=["fly", "front"].index):
            pair = [np.asarray(read("%s_%s" % (layer, tone)), dtype=np.float32) / 255.0 for tone in "kg"]
            image = shrink(see_through(*pair), size)
            box = image.getchannel("A").point(lambda a: 255 if a > 6 else 0).getbbox()
            image.crop(box).save(os.path.join(ART, "%s-%s.webp" % (shot, layer)), quality=82, alpha_quality=88, method=6)
            layers[shot][layer] = [round(100.0 * v, 3) for v in (box[0] / size[0], box[1] / size[1],
                                   (box[2] - box[0]) / size[0], (box[3] - box[1]) / size[1])]
    with open(os.path.join(ART, "layers.json"), "w", encoding="utf-8") as f:
        json.dump(layers, f, indent=1)
        f.write("\n")
    for name in sorted(os.listdir(ART)):
        print("%-18s %7.1f KB" % (name, os.path.getsize(os.path.join(ART, name)) / 1024))


if __name__ == "__main__":
    main()
