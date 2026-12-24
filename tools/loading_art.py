#!/usr/bin/env python3
"""The pictures of the travel screen (ui/travel_screen.gd): assets/ui/loading/ZONE.webp from the
photographs tests/tools/loading_art.tscn takes in the game (tools/loading_art.json is their plan).

  tools/loading_art.py PNG_DIR [zone,zone...]

Taken at twice the size and brought down here, which smooths every edge.
"""
import sys
from pathlib import Path

from PIL import Image, ImageEnhance

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/ui/loading"
SIZE = (1280, 640)
IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"
metadata={
"vram_texture": false
}

[deps]

source_file="res://assets/ui/loading/%s.webp"

[params]

compress/mode=1
compress/high_quality=false
compress/lossy_quality=0.8
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def main() -> None:
    src = Path(sys.argv[1])
    only = sys.argv[2].split(",") if len(sys.argv) > 2 else None
    OUT.mkdir(parents=True, exist_ok=True)
    total = 0
    for png in sorted(src.glob("*.png")):
        if only and png.stem not in only:
            continue
        img = Image.open(png).convert("RGB").resize(SIZE, Image.LANCZOS)
        img = ImageEnhance.Color(ImageEnhance.Contrast(img).enhance(1.04)).enhance(1.05)
        out = OUT / f"{png.stem}.webp"
        img.save(out, quality=90, method=6)
        settings = out.with_name(out.name + ".import")
        if not settings.exists():
            settings.write_text(IMPORT % png.stem)
        total += out.stat().st_size
        print(out.name, out.stat().st_size // 1024, "KB")
    print("total", total // 1024, "KB")


if __name__ == "__main__":
    main()
