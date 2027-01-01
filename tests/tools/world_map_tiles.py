"""The challenge tiles of the warp crystal's page (ui/warp_challenges.gd) in one small sheet, from
the travel screen's pictures:  python tests/tools/world_map_tiles.py   (pip install pillow)"""
from PIL import Image

ORDER = ["fox_shrine", "maze_war", "raid", "dragon_tomb", "tower", "celestial_trial", "pvp"]
W, H, ACROSS = 384, 216, 3
sheet = Image.new("RGB", (W * ACROSS, H * ((len(ORDER) + ACROSS - 1) // ACROSS)))
for i, name in enumerate(ORDER):
    art = Image.open("assets/ui/loading/%s.webp" % name).convert("RGB")
    cut = art.height * W // H
    left = (art.width - cut) // 2
    sheet.paste(art.crop((left, 0, left + cut, art.height)).resize((W, H), Image.LANCZOS), (i % ACROSS * W, i // ACROSS * H))
sheet.save("assets/ui/world_map/challenges.webp", quality=84, method=6)
