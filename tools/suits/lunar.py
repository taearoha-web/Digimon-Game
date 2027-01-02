"""The moon's own: silver-white silk under sky blue, silver for every edge, clouds and the
moon's phases in the embroidery. He is a prince in a fighting robe crossed over the chest,
she the moon's goddess in a cloud collar and a skirt that pales into mist."""
from cloth import *

SKY, AZURE, PALE, MIST, SILVER, INK = "#8ccbff", "#5f9ff0", "#e9f1ff", "#bcd6fb", "#c6d4ea", "#2f54a0"


def moon(r, x, y, size, fill, mat="metal", turn=0, thin=.88, edge=INK, w=0.0):
    """A crescent lying on its back, its horns up."""
    hx, hy, q = size * .77, -size * .64, size * thin
    with r.at(x, y, turn):
        r.path("M%g %gA%g %g 0 1 0 %g %gA%g %g 0 1 1 %g %gZ" % (-hx, hy, size, size, hx, hy, q, q, -hx, hy), fill, mat, edge if w else None, w)


def cloud(r, x, y, s, color, w=1.8, flip=False, mat="metal"):
    """A curling cloud of the old scrolls, its tail trailing."""
    with r.at(x, y, 0, s / 40.0, flip):
        for d in ("M-44 10H-20C-12 10 -14 -1 -6 -2C-8 -17 14 -19 14 -4C24 -9 33 2 25 9C19 13 13 7 18 3", "M-6 -2C2 -1 2 8 -5 8C-10 8 -10 2 -6 3", "M-30 16H8M16 16H26"):
            r.path(d, None, mat, color, w * 40.0 / s)


def phases(r, x, y, step, size, color=SILVER, n=2, upright=False):
    """The full moon between its waxing and its waning."""
    r.dot(x, y, size, r.c.grad(["#ffffff", PALE, MIST], "o"), "metal", INK, .9)
    for k in range(1, n + 1):
        for s in (1, -1):
            px, py = (x, y + s * step * k) if upright else (x + s * step * k, y)
            moon(r, px, py, size * (1 - .12 * k), light(color, .4), "metal", (180 if s > 0 else 0) if upright else 90 * s, .82 + .07 * k)


def mists(r, y, color, step=64, s=30, w=1.7):
    for k in range(int(512 / step)):
        cloud(r, -256 + step * (k + .5), y, s, color, w, k % 2 == 1)


def folds(r, xs, y0, y1, color, w=7, opacity=.5, lean=.0):
    """Soft shadows down the cloth, all in one path (a lone upright line has no breadth to blur)."""
    r.shade("".join("M%g %gL%g %g" % (x, y0, x * (1 + lean), y1) for x in xs), color, opacity, w, "soft" if w > 12 else "soft2")


def lapel(r, d, width):
    """A crossed collar: white silk, a cord of silver at its edge, stitched clouds of blue."""
    r.shade(d, INK, .5, width + 8, "soft2")
    r.path(d, None, "cloth", INK, width + 2)
    r.path(d, None, "cloth", PALE, width)
    r.path(d, None, "metal", SILVER, 2.2)


def man(c):
    t = c.trunk
    t.all(c.grad([light(SKY, .12), SKY, AZURE]))
    folds(t, (-128, 128), 20, 356, INK, 40, .38)
    folds(t, (-206, 206, -78, 78), 50, 206, INK, 9, .22)
    # The white under-robe at the throat, and the robe's two edges crossed, the left on top.
    t.path("M-40 -14L0 84L40 -14Z", c.grad([PALE, MIST]))
    t.path("M-26 -14L0 52L26 -14", None, "cloth", mix(SKY, INK, .25), 2)
    for d in ("M-42 -18C-34 28 -18 66 14 104", "M44 -18C36 34 8 92 -66 196"):
        t.shade(d, INK, .55, 26, "soft2")
        t.path(d, None, "cloth", INK, 21)
        t.path(d, None, "cloth", "#f2f7ff", 18)
        t.path(d, None, "metal", SILVER, 11)
        t.path(d, None, "cloth", "#dbe8ff", 8)
    # A moon in its clouds over the heart, another across his back.
    moon(t, 74, 98, 17, c.grad(["#ffffff", SILVER]), "metal", 28, .87, INK, 1)
    t.star(81, 90, 7, "#ffffff", "light")
    cloud(t, 84, 124, 30, PALE, 1.7)
    for s in (1, -1):
        moon(t, 256 * s, 108, 44, c.grad(["#ffffff", SILVER, dark(SILVER, .12)]), "metal", 0, .87, INK, 1.4)
        t.star(256 * s, 92, 15, "#ffffff", "light")
        cloud(t, 256 * s - 54, 158, 40, PALE, 1.9, False)
        cloud(t, 256 * s + 54, 158, 40, PALE, 1.9, True)
    # A standing collar behind.
    t.path("M-260 -14H-46L-30 14C-90 30 -180 26 -260 24Z M260 -14H46L30 14C90 30 180 26 260 24Z", c.grad([mix(AZURE, INK, .3), mix(AZURE, INK, .55)]))
    with t.both():
        t.trim("M36 14C90 30 180 26 260 24", SILVER, 3)
        # The seam of the shoulder, a silver cord.
        t.path("M112 26C104 60 104 96 112 132", None, "cloth", INK, 3.6)
        t.path("M112 26C104 60 104 96 112 132", None, "metal", SILVER, 1.9)
    # The robe's short skirts over white silk.
    t.rect(-260, 206, 520, 160, c.grad([SKY, AZURE, mix(AZURE, INK, .25)]))
    folds(t, (-230, -200, -164, -100, -64, 64, 100, 164, 200, 230), 224, 320, INK, 8, .32)
    mists(t, 300, light(SKY, .45), 64, 32)
    t.rect(-260, 318, 520, 24, c.grad(["#f2f7ff", MIST]))
    t.trim("M-260 318H260", SILVER, 3)
    t.rect(-260, 340, 520, 40, mix(MIST, INK, .18))
    t.path("M-30 206L-40 360H40L30 206Z", c.grad(["#f2f7ff", MIST]))
    folds(t, (-12, 14), 226, 350, AZURE, 7, .35)
    with t.both():
        t.trim("M30 206L40 356", SILVER, 3.2)
    phases(t, 0, 270, 21, 9, upright=True)
    # A broad girdle, and the full moon for its buckle.
    t.belt(178, 46, mix(AZURE, INK, .55), SILVER, 3)
    t.rect(-260, 190, 520, 22, c.grad(["#f2f7ff", PALE, MIST]))
    with t.both():
        t.path("M-260 190H260M-260 212H260", None, "metal", SILVER, 1.8)
        for x in range(44, 250, 30):
            t.path("M%g 201l6 -7l6 7l-6 7Z" % x, mix(AZURE, INK, .3), "cloth")
    t.dot(0, 201, 26, dark(SILVER, .55), "metal")
    t.dot(0, 201, 24, c.grad(gold(SILVER)), "metal")
    t.dot(0, 201, 18, c.grad([INK, mix(INK, AZURE, .6)]), "cloth")
    moon(t, 0, 202, 14, c.grad(["#ffffff", SILVER]), "metal", 0, .86)
    t.star(0, 196, 7, "#ffffff", "light")
    a = c.arm
    a.all(c.grad([light(SKY, .12), SKY, AZURE]))
    folds(a, (-94, 94), 0, 286, INK, 40, .38)
    folds(a, (-34, 32), 40, 118, INK, 7, .25)
    a.trim("M-100 62H100", SILVER, 2.4)
    a.trim("M-100 69H100", SILVER, 1.8)
    guards(c, 122)
    l = c.leg
    l.all(c.grad(["#e8f2ff", "#dcebff", "#c6defc"]))
    folds(l, (-126, 126), 0, 286, AZURE, 40, .42)
    folds(l, (-64, -56), 0, 140, AZURE, 18, .3)
    folds(l, (-22, 26), 30, 130, AZURE, 7, .3)
    l.trim("M63 0V134", SILVER, 3.2)
    l.path("M55 0V134M71 0V134", None, "cloth", AZURE, 1.6)
    boots(c, 130, mix(AZURE, INK, .12), "#2c4a8c")


def guards(c, top):
    """White silk strapped to the forearm, a plate of silver over it with the moon on it."""
    a = c.arm
    a.shade("M-100 %gH100" % (top - 4), INK, .5, 9)
    a.rect(-100, top, 200, 92, c.grad(["#f2f7ff", PALE, MIST]))
    for y in range(top + 16, top + 88, 17):
        a.path("M-100 %gC-60 %g 60 %g 100 %g" % (y, y + 7, y + 7, y), None, "cloth", mix(AZURE, INK, .3), 3)
    plate = "M0 %gC-22 %g -32 %g -30 %gC-28 %g -14 %g 0 %gC14 %g 28 %g 30 %gC32 %g 22 %g 0 %gZ" % tuple(top + v for v in (-2, 6, 20, 42, 64, 78, 90, 78, 64, 42, 20, 6, -2))
    a.path(plate, c.grad(gold(SILVER)), "metal", INK, 1.8)
    moon(a, 0, top + 42, 14, mix(AZURE, INK, .35), "cloth", 0, .87)
    a.star(0, top + 36, 7, "#ffffff", "light")
    a.trim("M-100 %gH-28M28 %gH100" % (top, top), SILVER, 4)
    a.trim("M-100 %gH100" % (top + 91), SILVER, 4)
    a.rect(-100, top + 93, 200, 90, c.grad([mix(AZURE, INK, .3), mix(AZURE, INK, .55)]))
    a.seam("M-20 226V286M0 226V286M20 226V286", SKY)


def boots(c, top, base, sole="#24386e"):
    l = c.leg
    l.shade("M-130 %gH130" % (top - 3), INK, .5, 9)
    l.rect(-130, top, 260, 170, c.grad([light(base, .2), base, mix(base, INK, .5)]))
    cuff = "M-130 %gC-100 %g -84 %g -63 %gC-40 %g -14 %g 0 %gC14 %g 40 %g 63 %gC84 %g 100 %g 130 %g" % tuple(top + v for v in (14, 14, 22, 32, 30, 24, 10, 24, 30, 32, 22, 14, 14))
    l.path(cuff + "V%gH-130Z" % top, c.grad(["#f2f7ff", MIST]))
    l.trim(cuff, SILVER, 3)
    l.trim("M-130 %gH130" % top, SILVER, 3.4)
    moon(l, 0, top + 30, 12, c.grad(["#ffffff", SILVER]), "metal", 0, .86, INK, 1)
    l.star(0, top + 25, 5.5, "#ffffff", "light")
    for s in (-1, 1):
        cloud(l, s * 62, 196, 34, light(base, .55), 1.7, s > 0)
    l.trim("M-130 222C-70 216 -40 226 0 226C40 226 70 216 130 222", SILVER, 2.6)
    l.path("M-34 292C-34 262 -18 250 0 250C18 250 34 262 34 292Z", c.grad(gold(SILVER)), "metal", INK, 1.6)
    l.rect(-130, 272, 260, 20, sole)


def woman(c):
    t = c.trunk
    t.all(c.grad(["#f2f7ff", PALE, MIST]))
    folds(t, (-128, 128), 30, 206, AZURE, 38, .42)
    # A bodice of sky blue wrapped over white silk, tied high under the heart.
    wrap = "M-260 74H-130C-96 74 -62 70 -40 52L0 110L40 52C62 70 96 74 130 74H260V212H-260Z"
    t.shade(wrap, INK, .4, 8)
    t.path(wrap, c.grad([light(SKY, .1), SKY, AZURE]))
    folds(t, (-128, 128), 80, 206, INK, 34, .3)
    for d in ("M-34 -18C-30 26 -12 62 18 104", "M36 -18C30 32 8 74 -40 124"):
        t.shade(d, INK, .5, 20, "soft2")
        t.path(d, None, "cloth", INK, 15.5)
        t.path(d, None, "cloth", "#f2f7ff", 13)
        t.path(d, None, "metal", SILVER, 5)
        t.path(d, None, "cloth", SKY, 2.6)
    # The cloud collar: lobes of white silk over the shoulders, a moon in every one.
    for s in (1, -1):
        with t.at(0, 0, 0, 1, s < 0):
            d = "M44 20C40 42 52 60 70 56C76 76 100 80 110 64C124 84 156 84 166 62C180 80 206 78 212 58C226 72 246 74 260 62"
            t.shade(d, INK, .5, 11)
            t.path(d + "V-14H52Z", c.grad(["#ffffff", PALE, mix(MIST, SKY, .35)]))
            t.path(d, None, "cloth", INK, 5)
            t.path(d, None, "metal", light(SILVER, .25), 3)
            for x, y in ((110, 46), (166, 44), (212, 42)):
                moon(t, x, y, 8.5, AZURE, "cloth", 0, .86)
            t.path("M62 22C60 34 66 42 76 42M134 24C132 44 140 56 138 62M188 24C188 42 190 52 190 60M236 24C234 40 236 50 238 58", None, "cloth", mix(SKY, AZURE, .35), 1.7)
    t.rect(-260, -14, 214, 32, c.grad([SKY, AZURE]))
    t.rect(46, -14, 214, 32, c.grad([SKY, AZURE]))
    with t.both():
        t.trim("M46 18H260", SILVER, 3)
    # The girdle, high and broad, of white with the phases of the moon.
    t.belt(160, 62, mix(AZURE, INK, .35), SILVER, 3)
    t.rect(-260, 170, 520, 42, c.grad(["#ffffff", PALE, MIST]))
    t.path("M-260 170H260M-260 212H260", None, "metal", SILVER, 2)
    for k in range(-3, 4):
        if k:
            phases(t, k * 73, 191, 16, 7, n=1)
    t.dot(0, 191, 21, dark(SILVER, .5), "metal")
    t.dot(0, 191, 19.4, c.grad(gold(SILVER)), "metal")
    t.dot(0, 191, 14, c.grad([mix(INK, AZURE, .2), AZURE]), "cloth")
    moon(t, 0, 192, 11, "#ffffff", "metal", 0, .86)
    # The skirt pales from the sky into mist.
    t.rect(-260, 222, 520, 150, c.grad([AZURE, SKY, mix(SKY, PALE, .7), "#f2f7ff"], "v", [0, .3, .7, 1]))
    folds(t, [k * 23 - 253 for k in range(23)], 232, 352, INK, 6, .26)
    mists(t, 314, light(SILVER, .2), 64, 36, 2)
    t.trim("M-260 338H260", SILVER, 3.4)
    a = c.arm
    a.all(c.grad([light(SKY, .1), SKY, AZURE]))
    folds(a, (-94, 94), 0, 286, INK, 38, .34)
    hem = "M-100 48C-86 60 -66 60 -54 48C-40 62 -14 62 0 48C14 62 40 62 54 48C66 60 86 60 100 48"
    a.shade(hem, INK, .5, 9)
    a.path(hem + "V-14H-100Z", c.grad(["#ffffff", PALE, mix(MIST, SKY, .35)]))
    a.path(hem, None, "cloth", INK, 5)
    a.path(hem, None, "metal", light(SILVER, .25), 3)
    for x in (-27, 27):
        moon(a, x, 36, 9, AZURE, "cloth", 0, .86)
    a.star(0, 24, 7, AZURE, "cloth")
    # White silk from the elbow, drawn in at the wrist.
    a.shade("M-100 112H100", INK, .45, 9)
    a.rect(-100, 116, 200, 180, c.grad(["#ffffff", PALE, mix(MIST, SKY, .3)]))
    folds(a, (-94, 94), 120, 286, AZURE, 34, .4)
    folds(a, (-44, -15, 15, 44), 128, 200, AZURE, 6, .34)
    a.trim("M-100 116H100", SILVER, 4)
    a.path("M-100 123H100", None, "cloth", AZURE, 2)
    a.rect(-100, 204, 200, 24, c.grad([SKY, AZURE]))
    a.trim("M-100 204H100", SILVER, 3)
    a.trim("M-100 228H100", SILVER, 3)
    phases(a, 0, 216, 15, 6.5, n=2)
    l = c.leg
    l.all(c.grad([mix(SKY, PALE, .5), "#e6effe", "#eef4ff"]))
    folds(l, (-126, 126), 0, 286, AZURE, 40, .42)
    folds(l, (-64, -56), 0, 140, AZURE, 18, .3)
    boots(c, 134, mix(SKY, AZURE, .55), "#3f64b0")


def suit(c, girl):
    (woman if girl else man)(c)
