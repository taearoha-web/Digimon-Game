"""The priest: the sun's own clergy. Radiant ivory and sun gold, its folds in soft lilac.
He wears a fitted cassock cut short in front, she a slender gown; both the slim stole."""
from cloth import *

IVORY, WARM, LILAC, MAUVE, SUN, GOLD, AMBER = "#f4e8cf", "#efd8ae", "#d6c2f2", "#a184d8", "#f7c636", "#f0b838", "#ff9a2e"
LINE = "#8a5f1c"


def sun(r, x, y, size, rays=16, face=True, mat="metal", color=GOLD):
    """The sun embroidered: straight and waving rays by turns round a ring."""
    with r.at(x, y):
        for k in range(rays):
            with r.at(0, 0, 360.0 * k / rays):
                long = size if k % 2 == 0 else size * .76
                w = size * (.105 if rays > 12 else .13)
                if k % 2 == 0:
                    r.path("M%g %gL0 %gL%g %gZ" % (-w, -size * .42, -long, w, -size * .42), color, mat)
                else:
                    r.path("M%g %gC%g %g %g %g 0 %gC%g %g %g %g %g %gZ" % (-w, -size * .42, -w * 1.6, -size * .58, w * .8, -size * .62, -long, w * 1.9, -size * .6, 0, -size * .56, w, -size * .42), light(color, .3), mat)
        r.dot(0, 0, size * .44, dark(color, .45), mat)
        r.dot(0, 0, size * .39, r.c.grad(gold(color)), mat)
        if face:
            r.dot(0, 0, size * .27, dark(color, .4), mat)
            r.dot(0, 0, size * .23, r.c.grad(["#fff3c0", AMBER, dark(AMBER, .25)]), "light")
            r.dot(-size * .07, -size * .09, size * .06, "#ffffff", "light")


def stole(r, line, width):
    """A band of sun gold along x(y) = line: [(x, y), ...], bordered in ivory."""
    a = "M" + "L".join("%g %g" % (x - width, y) for x, y in line)
    b = "L" + "L".join("%g %g" % (x + width, y) for x, y in reversed(line))
    mid = "M" + "L".join("%g %g" % p for p in line)
    r.shade(mid, MAUVE, .55, width * 2 + 7, "soft2")
    r.path(a + b + "Z", r.c.grad([light(SUN, .18), SUN, mix(SUN, "#d98a1c", .45)]))
    r.path(mid, None, "cloth", light(SUN, .32), width * .7, .55)
    for s in (-1, 1):
        edge = "M" + "L".join("%g %g" % (x + s * (width - 1.4), y) for x, y in line)
        r.path(edge, None, "cloth", LINE, 4.4)
        r.path(edge, None, "cloth", IVORY, 2.6)


def folds(r, xs, y0, y1, color, w=7, opacity=.5, lean=.0):
    """Soft shadows down the cloth, all in one path (a lone upright line has no breadth to blur)."""
    r.shade("".join("M%g %gL%g %g" % (x, y0, x * (1 + lean), y1) for x in xs), color, opacity, w, "soft" if w > 12 else "soft2")


def man(c):
    t = c.trunk
    t.all(c.grad([IVORY, IVORY, mix(IVORY, LILAC, .45)]))
    folds(t, (-128, 128), 20, 356, MAUVE, 40, .5)
    with t.both():
        # The fitted seams.
        t.path("M84 40C92 100 86 150 88 206", None, "cloth", mix(LILAC, MAUVE, .45), 2)
        t.path("M190 20C180 90 184 150 184 206", None, "cloth", mix(LILAC, MAUVE, .45), 2)
    # The cassock closes down the middle under small gold buttons.
    folds(t, (-6, 6), 20, 200, MAUVE, 9, .45)
    t.path("M-9 20V208H9V20Z", c.grad([IVORY, mix(IVORY, LILAC, .2)]))
    with t.both():
        t.path("M9 20V208", None, "metal", GOLD, 2.2)
    for y in range(38, 190, 17):
        t.dot(0, y, 3.6, c.grad(gold(GOLD)), "metal", LINE, 1.2)
    # A short cape over the shoulders.
    cape = "M-260 74C-214 78 -176 62 -140 62C-112 62 -92 66 -72 50C-62 42 -58 34 -54 20"
    full = cape + "L54 20C58 34 62 42 72 50C92 66 112 62 140 62C176 62 214 78 260 74"
    for s in (1, -1):
        with t.at(0, 0, 0, 1, s < 0):
            d = "M260 74C214 78 176 62 140 62C112 62 92 66 72 50C62 42 58 34 54 20"
            t.shade(d, MAUVE, .6, 12)
            t.path(d + "L54 -14H260Z", c.grad([IVORY, IVORY, WARM]))
            t.trim(d, GOLD, 4.2)
            t.path("M260 62C214 66 176 50 142 50C116 50 98 54 82 42", None, "metal", mix(GOLD, IVORY, .25), 1.6)
    with t.both():
        stole(t, [(38, -12), (52, 30), (62, 90), (60, 208)], 13)
        sun(t, 62, 112, 12, 12, False, "cloth", IVORY)
        for y in (74, 90, 140, 156, 172):
            t.star(60 if y < 80 else 61.5, y, 4.8, IVORY, "cloth", 4, .3)
    # The collar.
    t.path("M-260 -14H260V22C180 26 90 30 30 24L0 16L-30 24C-90 30 -180 26 -260 22Z", c.grad([IVORY, WARM]))
    with t.both():
        t.trim("M0 16L30 24C90 30 180 26 260 22", GOLD, 3.4)
    t.jewel(0, 24, 6.5, AMBER, GOLD, 7.5)
    # The sun rising on his back.
    for s in (1, -1):
        sun(t, 256 * s, 128, 40, 24)
    # The skirts: open in front, a border of rays round the hem.
    t.rect(-260, 206, 520, 160, c.grad([IVORY, mix(IVORY, LILAC, .5)]))
    folds(t, (-232, -206, -160, -112, 112, 160, 206, 232), 226, 322, MAUVE, 8, .5)
    t.path("M-11 206L-24 360H24L11 206Z", c.grad([mix(IVORY, LILAC, .6), IVORY]))
    for x in range(-252, 256, 18):
        t.path("M%g 322L%g 306L%g 322Z" % (x - 6, x, x + 6), GOLD, "metal")
    t.rect(-260, 321, 520, 50, c.grad([light(GOLD, .3), GOLD, dark(GOLD, .2)]), "metal")
    t.path("M-260 321H260", None, "cloth", LINE, 1.6)
    t.rect(-260, 340, 520, 40, WARM)
    t.path("M-11 206L-24 360H24L11 206Z", c.grad([mix(IVORY, LILAC, .6), IVORY]))
    with t.both():
        t.trim("M11 206L24 350", GOLD, 3.4)
        stole(t, [(60, 206), (57, 360)], 13.5)
    # The cincture.
    t.belt(190, 32, WARM, GOLD, 3)
    for y in (200, 207, 214):
        t.path("M-256 %gH256" % y, None, "cloth", mix(WARM, MAUVE, .35), 1.3)
    t.rect(-21, 188, 42, 36, c.grad([light(GOLD, .3), GOLD, dark(GOLD, .3)]), "metal", 6)
    sun(t, 0, 206, 20, 16)
    a = c.arm
    a.all(c.grad([IVORY, IVORY, mix(IVORY, LILAC, .3)]))
    a.shade("M-94 0V286M94 0V286", MAUVE, .42, 40)
    folds(a, (-34, 30), 62, 122, MAUVE, 6, .35)
    a.shade("M-100 54H100", MAUVE, .5, 9)
    a.rect(-100, -14, 200, 64, c.grad([IVORY, WARM]))
    a.trim("M-100 50H100", GOLD, 4.2)
    a.path("M-100 40H100", None, "metal", mix(GOLD, IVORY, .25), 1.5)
    a.star(0, 24, 13, GOLD, "metal", 8, .42)
    bracer(c, 124)
    l = c.leg
    l.all(c.grad(["#faecd0", "#faecd0", IVORY]))
    l.shade("M-126 0V286M126 0V286", MAUVE, .45, 40)
    folds(l, (-66, -58), 0, 140, MAUVE, 20, .3)
    l.trim("M63 0V134", GOLD, 3.4)
    l.path("M54 0V134M72 0V134", None, "cloth", mix(GOLD, IVORY, .35), 1.5)
    l.seam("M0 46V128", mix(LILAC, MAUVE, .5))
    boots(c, 132)


def bracer(c, top):
    """Ivory over the forearm, rays of gold at its mouth, a glove of white kid."""
    a = c.arm
    a.shade("M-100 %gH100" % (top - 4), MAUVE, .6, 9)
    a.rect(-100, top, 200, 90, c.grad([IVORY, IVORY, WARM]))
    for k in range(-6, 7):
        a.path("M%g %gL%g %gL%g %gZ" % (k * 16 - 6.5, top + 2, k * 16, top + 26, k * 16 + 6.5, top + 2), c.grad([GOLD, light(GOLD, .3)]), "metal")
    a.trim("M-100 %gH100" % top, GOLD, 5)
    a.star(0, top + 48, 17, GOLD, "metal", 8, .4)
    a.jewel(0, top + 48, 5.5, AMBER, GOLD)
    a.trim("M-100 %gH100" % (top + 80), GOLD, 4)
    a.trim("M-100 %gH100" % (top + 87), GOLD, 2.4)
    a.rect(-100, top + 89, 200, 90, c.grad([IVORY, WARM]))
    a.seam("M-20 226V286M0 226V286M20 226V286", mix(LILAC, MAUVE, .6))


def boots(c, top, sole="#a9803c"):
    l = c.leg
    l.shade("M-130 %gH130" % (top - 3), MAUVE, .6, 9)
    l.rect(-130, top, 260, 170, c.grad(["#faecd0", IVORY, WARM]))
    l.shade("M-126 %gV286M126 %gV286" % (top, top), MAUVE, .35, 30)
    cuff = "M-130 %gC-100 %g -84 %g -63 %gC-40 %g -18 %g 0 %gC18 %g 40 %g 63 %gC84 %g 100 %g 130 %g" % (top + 16, top + 16, top + 20, top + 24, top + 30, top + 34, top + 52, top + 34, top + 30, top + 24, top + 20, top + 16, top + 16)
    l.path(cuff + "V%gH-130Z" % top, c.grad([light(GOLD, .3), GOLD, dark(GOLD, .12)]), "metal")
    l.path(cuff, None, "cloth", LINE, 3.6)
    l.path(cuff, None, "metal", light(GOLD, .5), 1.6)
    l.trim("M-130 %gH130" % top, GOLD, 3.6)
    l.star(0, top + 21, 12, IVORY, "cloth", 8, .42)
    l.jewel(0, top + 21, 4.4, AMBER, GOLD)
    l.trim("M-130 214C-70 208 -40 220 0 220C40 220 70 208 130 214", GOLD, 3)
    l.path("M-34 292C-34 262 -18 250 0 250C18 250 34 262 34 292Z", c.grad([light(GOLD, .3), GOLD]), "metal")
    l.path("M-34 292C-34 262 -18 250 0 250C18 250 34 262 34 292", None, "cloth", LINE, 1.6)
    l.rect(-130, 272, 260, 20, sole)
    l.path("M-130 272H130", None, "cloth", LINE, 1.6)


def woman(c):
    t = c.trunk
    t.all(c.grad([IVORY, IVORY, mix(IVORY, LILAC, .3)]))
    folds(t, (-128, 128), 40, 206, MAUVE, 38, .5)
    # A bodice drawn in at the waist by gold seams that open like rays from the heart.
    with t.both():
        for x0, x1, x2 in ((6, 9, 5), (84, 88, 74), (190, 176, 190), (226, 220, 228)):
            t.path("M%g 64C%g 96 %g 150 %g 208" % (x0 if x0 < 100 else x1, x1, x1 * .96, x2), None, "metal", mix(GOLD, IVORY, .12), 2)
    # The sheer mantle over her shoulders, scalloped.
    for s in (1, -1):
        with t.at(0, 0, 0, 1, s < 0):
            d = "M0 66C10 72 20 72 28 64C38 72 52 72 60 62C72 72 88 72 98 62C110 72 126 72 138 64C152 74 168 74 180 66C194 76 210 76 222 68C234 76 248 78 260 74"
            t.shade(d, MAUVE, .6, 11)
            t.path(d + "V-14H0Z", c.grad([IVORY, mix(IVORY, LILAC, .55)]))
            t.path(d, None, "cloth", LINE, 5)
            t.path(d, None, "metal", GOLD, 3)
            for x in (28, 60, 98, 138, 180, 222):
                t.dot(x, 64, 2.8, c.grad(["#ffffff", "#efe3f4"]), "metal")
            t.path("M44 22C40 36 24 46 12 54M84 22C86 36 78 44 70 50M130 22C130 36 124 44 118 50M180 22C180 36 184 46 190 54M226 22C226 36 230 48 236 56", None, "cloth", mix(LILAC, MAUVE, .35), 1.6)
    # The stole, drawn together at the waist.
    with t.both():
        stole(t, [(40, -12), (56, 24), (60, 60), (46, 120), (22, 200)], 11.5)
        sun(t, 59, 72, 10.5, 12, False, "cloth", IVORY)
        for x, y in ((55, 94), (49, 110), (43, 126), (37, 144), (31, 162)):
            t.star(x, y, 4.4, IVORY, "cloth", 4, .3)
    # The collar, and the sun at its throat.
    t.rect(-260, -14, 520, 34, c.grad([IVORY, WARM]))
    t.trim("M-260 20H260", GOLD, 3.2)
    sun(t, 0, 34, 20, 16)
    for s in (1, -1):
        sun(t, 256 * s, 42, 17, 16)
    # Her gown's skirt: soft folds, and the dawn along the hem.
    t.rect(-260, 206, 520, 160, c.grad([IVORY, mix(IVORY, LILAC, .55)]))
    folds(t, [k * 23 - 253 for k in range(23)], 224, 352, MAUVE, 6, .42)
    for x in range(-256, 260, 32):
        t.path("M%g 356A16 15 0 0 1 %g 356Z" % (x - 15, x + 15), c.grad([light(GOLD, .35), GOLD]), "metal", LINE, 1)
        for k in range(-2, 3):
            with t.at(x, 352, k * 30):
                t.path("M-2 -17L0 %gL2 -17Z" % (-29 + abs(k) * 2), GOLD, "metal")
    t.belt(188, 34, WARM, GOLD, 3)
    with t.both():
        for x in range(26, 250, 15):
            t.path("M%g 192L%g 219" % (x, x + 7), None, "metal", mix(GOLD, IVORY, .2), 1.5)
            t.path("M%g 192L%g 219" % (x + 7, x), None, "metal", mix(GOLD, IVORY, .2), 1.5)
    sun(t, 0, 205, 24, 16)
    a = c.arm
    a.all(c.grad([IVORY, IVORY, mix(IVORY, LILAC, .3)]))
    a.shade("M-94 0V286M94 0V286", MAUVE, .42, 38)
    folds(a, (-40, -14, 14, 40), 58, 122, MAUVE, 5, .35)
    hem = "M-100 50C-88 58 -72 58 -62 50C-50 58 -32 58 -21 50C-10 58 10 58 21 50C32 58 50 58 62 50C72 58 88 58 100 50"
    a.shade(hem, MAUVE, .6, 9)
    a.path(hem + "V-14H-100Z", c.grad([IVORY, mix(IVORY, LILAC, .55)]))
    a.path(hem, None, "cloth", LINE, 5)
    a.path(hem, None, "metal", GOLD, 3)
    for x in (-62, -21, 21, 62):
        a.dot(x, 50, 2.8, c.grad(["#ffffff", "#efe3f4"]), "metal")
    bracer(c, 128)
    l = c.leg
    l.all(c.grad([mix(IVORY, LILAC, .35), "#faecd0", IVORY]))
    l.shade("M-126 0V286M126 0V286", MAUVE, .45, 40)
    folds(l, (-66, -58), 0, 140, MAUVE, 20, .3)
    boots(c, 128, "#b88f4a")


def suit(c, girl):
    (woman if girl else man)(c)
