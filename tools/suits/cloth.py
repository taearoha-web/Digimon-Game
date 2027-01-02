"""The tailor's table for the suits painted on the hero's body (ClassSuit).

One file a class beside this one: tools/suits/<class>.py with  def suit(c, girl): ...
    python tools/suits/paint.py warrior [parasol ...]     -> assets/textures/suits/<class>_<m|f>.webp

Three regions, each drawn in its own units (the same across and down, 1 is about 1.1 mm of a
1 m hero; +y runs down), the front (the arm's outer side) at x 0:
  c.trunk  x -256..256 (+-128 the sides, +-256 the back), y 0 collar, 208 belt, 333 hem, ..356
           the armholes lie round x +-143, y 30..135
  c.arm    x -94..94, 0 the outer side, -47 the front, +47 the back; y 0..286:
           10 the shoulder's top, 165 the elbow, 130-238 the forearm (the bracer), 238 the wrist, then the hand
  c.leg    x -126..126, 0 the front, +63 the outer side, -63 the inner; y 0..286:
           10-45 right under the coat or the skirt, 130-160 the boot's cuff, 220 the ankle, 286 the sole
What a shape is made of: mat "skin" (the hero's own shows), "cloth", "metal" (shines), "light" (glows).
"""
import math

MATS = {"skin": "#000000", "cloth": "#666666", "metal": "#b3b3b3", "light": "#ffffff"}
TALL = 1.3
REGIONS = {"trunk": (256, 8, 0, 0, 512, 288), "arm": (96, 290, 0, 288, 192, 224), "leg": (320, 290, 192, 288, 256, 224)}


def rgb(c):
    c = c.lstrip("#")
    return [int(c[i:i + 2], 16) for i in (0, 2, 4)]


def mix(a, b, t):
    return "#" + "".join("%02x" % round(x + (y - x) * t) for x, y in zip(rgb(a), rgb(b)))


def dark(c, t=.3):
    return mix(c, "#0c0814", t)


def light(c, t=.3):
    return mix(c, "#ffffff", t)


def gold(c):
    """A metal's ramp from its colour: for grad()."""
    return [light(c, .55), c, dark(c, .35), light(c, .2), dark(c, .2)]


class Cloth:
    def __init__(self):
        self.defs, self.n = [], 0
        self.color, self.mat = [], []
        self.trunk, self.arm, self.leg = (Region(self, k) for k in ("trunk", "arm", "leg"))

    def _id(self, body):
        self.n += 1
        self.defs.append(body % ("d%d" % self.n))
        return "url(#d%d)" % self.n

    def grad(self, colors, way="v", stops=None):
        """A gradient over the shape it fills: way "v" down, "h" across, "d" aslant, "o" from the middle out."""
        ends = {"v": "x1='0' y1='0' x2='0' y2='1'", "h": "x1='0' y1='0' x2='1' y2='0'", "d": "x1='0' y1='0' x2='1' y2='1'"}
        s = "".join("<stop offset='%.3f' stop-color='%s'/>" % ((stops[i] if stops else i / max(len(colors) - 1, 1)), c) for i, c in enumerate(colors))
        if way == "o":
            return self._id("<radialGradient id='%%s'>%s</radialGradient>" % s)
        return self._id("<linearGradient id='%%s' %s>%s</linearGradient>" % (ends[way], s))

    def weave(self, w, h, body, turn=0):
        """A repeating pattern: body is svg drawn in a w x h cell."""
        return self._id("<pattern id='%%s' width='%g' height='%g' patternUnits='userSpaceOnUse' patternTransform='rotate(%g)'>%s</pattern>" % (w, h, turn, body))

    def scales(self, size, base, rim, shine=None):
        """Overlapping scales (fish, dragon, feather)."""
        s, h = size, size * .5
        shine = shine or light(base, .25)
        one = "<path d='M%g %g a%g %g 0 0 0 %g 0' fill='%s' stroke='%s' stroke-width='%g'/><path d='M%g %g a%g %g 0 0 0 %g 0' fill='%s' opacity='.55'/>"
        rows = ""
        for y in (-h, 0, h):
            for x in ((-h, h) if y == 0 else (0, s, -s)):
                rows = one % (x, y, h, h * 1.15, s, base, rim, s * .07, x + s * .2, y, h * .6, h * .55, s * .6, shine) + rows
        return self.weave(s, s, "<rect width='%g' height='%g' fill='%s'/>%s" % (s, s, base, rows))

    def quilt(self, size, base, line):
        return self.weave(size, size, "<rect width='%g' height='%g' fill='%s'/><path d='M0 0H%gM0 0V%g' stroke='%s' stroke-width='%g'/><circle r='%g' fill='%s'/>" % (size, size, base, size, size, line, size * .09, size * .1, light(line, .5)), 45)

    def svg(self, which):
        return ("<svg xmlns='http://www.w3.org/2000/svg' width='512' height='512' viewBox='0 0 512 512'><defs>%s"
                "<filter id='soft' x='-50%%' y='-50%%' width='200%%' height='200%%'><feGaussianBlur stdDeviation='5'/></filter>"
                "<filter id='soft2' x='-50%%' y='-50%%' width='200%%' height='200%%'><feGaussianBlur stdDeviation='2'/></filter></defs>%s</svg>"
                % ("".join(self.defs) + "".join("<clipPath id='c_%s'><rect x='%g' y='%g' width='%g' height='%g'/></clipPath>" % (k, *v[2:]) for k, v in REGIONS.items()),
                   "".join(self.color if which == "color" else self.mat)))


class Region:
    def __init__(self, cloth, name):
        self.c, self.name = cloth, name
        x, y = REGIONS[name][:2]
        self.open = "<g clip-path='url(#c_%s)'><g transform='translate(%g %g) scale(1 %g)'>" % (name, x, y, 1 / TALL)
        self.turns = [""]

    def _put(self, shape, fill, stroke, w, mat, opacity, extra=""):
        for t in self.turns:
            a, z = self.open + ("<g transform='%s'>" % t if t else ""), ("</g>" if t else "") + "</g></g>"
            self.c.color.append("%s<%s fill='%s' stroke='%s' stroke-width='%g' opacity='%g' stroke-linejoin='round' stroke-linecap='round' %s/>%s" % (a, shape, fill or "none", stroke or "none", w, opacity, extra, z))
            if mat is not None:
                g = MATS[mat]
                self.c.mat.append("%s<%s fill='%s' stroke='%s' stroke-width='%g' stroke-linejoin='round' stroke-linecap='round'/>%s" % (a, shape, g if fill else "none", g if stroke else "none", w, z))

    # Both sides at once: with c.trunk.both(): ...
    def both(self):
        return _Turned(self, ["", "scale(-1 1)"])

    def at(self, x, y, turn=0, scale=1.0, flip=False):
        """What is drawn inside is moved, turned and sized."""
        return _Turned(self, ["translate(%g %g) rotate(%g) scale(%g %g)" % (x, y, turn, -scale if flip else scale, scale)])

    def path(self, d, fill=None, mat="cloth", stroke=None, w=0, opacity=1.0):
        self._put("path d='%s'" % d, fill, stroke, w, mat, opacity)

    def rect(self, x, y, w, h, fill, mat="cloth", r=0):
        self._put("rect x='%g' y='%g' width='%g' height='%g' rx='%g'" % (x, y, w, h, r), fill, None, 0, mat, 1.0)

    def dot(self, x, y, r, fill, mat="metal", stroke=None, w=0, ry=None):
        self._put("ellipse cx='%g' cy='%g' rx='%g' ry='%g'" % (x, y, r, ry or r), fill, stroke, w, mat, 1.0)

    def all(self, fill, mat="cloth"):
        self.rect(-260, -12, 520, 400, fill, mat)

    def shade(self, d, color="#0c0814", opacity=.35, w=0, soft="soft"):
        """A soft shadow (or, in a light colour, a soft light); w: along the line instead of inside it."""
        self._put("path d='%s'" % d, None if w else color, color if w else None, w, None, opacity, "filter='url(#%s)'" % soft)

    def trim(self, d, metal, w=4.0, edge=None):
        """A metal (or braid) border along a line: dark under it, a light down its middle."""
        self.path(d, None, "cloth", edge or dark(metal, .7), w + 2.6)
        self.path(d, None, "metal", dark(metal, .18), w)
        self.path(d, None, "metal", metal, w * .7)
        self.path(d, None, "metal", light(metal, .5), w * .26)

    def seam(self, d, color, w=1.1, dash="3 2.4"):
        """Stitches."""
        self._put("path d='%s'" % d, None, color, w, None, .8, "stroke-dasharray='%s'" % dash)

    def jewel(self, x, y, r, color, metal, ry=None, turn=0):
        """A cut stone in a metal setting."""
        ry = ry or r
        with self.at(x, y, turn):
            self.dot(0, 0, r + 2.6, dark(metal, .6), "metal", ry=ry + 2.6)
            self.dot(0, 0, r + 1.7, self.c.grad(gold(metal)), "metal", ry=ry + 1.7)
            self.dot(0, 0, r, self.c.grad([light(color, .5), color, dark(color, .35)]), "light", ry=ry)
            self.dot(-r * .28, -ry * .36, r * .3, "#ffffff", "light", ry=ry * .24)

    def flame(self, x, y, size, fill, mat="metal", turn=0, flip=False, stroke=None, w=0):
        """A kranok, the Thai flame curl: its foot at (x, y), its tip up."""
        with self.at(x, y, turn, size / 100.0, flip):
            self.path("M0 0C-26 -10 -34 -40 -12 -56C-22 -38 -8 -28 2 -34C18 -44 2 -66 12 -100C18 -78 40 -62 32 -30C28 -12 14 -4 0 0Z", fill, mat, stroke, w * 100.0 / size)

    def star(self, x, y, r, fill, mat="metal", points=4, inner=.28, turn=0):
        d = ""
        for i in range(points * 2):
            a = math.pi * i / points + math.radians(turn)
            q = r if i % 2 == 0 else r * inner
            d += "%s%.2f %.2f" % ("L" if i else "M", x + math.sin(a) * q, y - math.cos(a) * q)
        self.path(d + "Z", fill, mat)

    def belt(self, y, h, color, metal=None, w=2.6):
        """A belt all the way round."""
        g = self.c.grad([light(color, .18), color, dark(color, .4)])
        self.shade("M-256 %gH256" % (y + h + 2), w=9, opacity=.4)
        self.rect(-260, y, 520, h, g)
        if metal:
            self.trim("M-260 %gH260" % y, metal, w)
            self.trim("M-260 %gH260" % (y + h), metal, w)


class _Turned:
    def __init__(self, region, turns):
        self.r, self.turns = region, turns

    def __enter__(self):
        self.old = self.r.turns
        self.r.turns = [(a + " " + b).strip() for a in self.old for b in self.turns]

    def __exit__(self, *_):
        self.r.turns = self.old
