"""Paints the suits: python tools/suits/paint.py [class ...]  (see cloth.py)
Needs Pillow, numpy and a Chromium ($CHROMIUM, or the machine's)."""
import importlib, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import Cloth

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "textures", "suits")
CHROMIUM = os.environ.get("CHROMIUM", "/opt/pw-browsers/chromium")


def shot(svg, where):
    """The svg four times as large, shrunk to 512."""
    page = os.path.join(where, "p.html")
    open(page, "w").write("<body style='margin:0;background:#000'>%s</body>" % svg)
    png = os.path.join(where, "p.png")
    subprocess.run([CHROMIUM, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars", "--disable-component-update", "--disable-background-networking", "--disable-sync", "--force-device-scale-factor=3",
                    "--window-size=512,512", "--user-data-dir=" + os.path.join(where, "prof"), "--screenshot=" + png, "file://" + page], check=True, capture_output=True)
    return Image.open(png).convert("RGB").resize((512, 512), Image.LANCZOS)


def main():
    names = sys.argv[1:] or sorted(f[:-3] for f in os.listdir(os.path.dirname(os.path.abspath(__file__))) if f.endswith(".py") and f not in ("cloth.py", "paint.py"))
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as where:
        for name in names:
            art = importlib.import_module(name)
            for girl in (False, True):
                c = Cloth()
                art.suit(c, girl)
                paint = np.dstack([np.asarray(shot(c.svg("color"), where)), np.asarray(shot(c.svg("mat"), where))[:, :, 0]])
                path = os.path.join(OUT, "%s_%s.webp" % (name, "f" if girl else "m"))
                Image.fromarray(paint, "RGBA").save(path, quality=92, alpha_quality=90, method=6, exact=True)
                print("%s %d KB" % (os.path.basename(path), os.path.getsize(path) // 1024))


if __name__ == "__main__":
    main()
