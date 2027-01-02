"""The lancer: a dragoon of the sky. Royal blue, white and platinum.
He wears a cuirass fitted over a blue coat, white breeches and pointed greaves; she a short
breastplate over a laced bodice, a skirt of blue pinions over white pleats."""
from cloth import *

BLUE, NAVY, PALE, WHITE, PLAT, STEEL, SHADE, GEM = "#1f4fd8", "#12287a", "#6f9cff", "#f7f9ff", "#d9e2ee", "#93a4bf", "#46587e", "#3a86ff"


def soft(r, d, color, opacity, w, blur=2.5):
    """A blurred line (Region.shade cuts off the blur of a thin upright one)."""
    f = r.c._id("<filter id='%%s' filterUnits='userSpaceOnUse' x='-320' y='-60' width='640' height='520'><feGaussianBlur stdDeviation='%g'/></filter>" % blur)
    r._put("path d='%s'" % d, None, color, w, None, opacity, "filter='%s'" % f)


def steel(c, way="v"):
    """Platinum under an open sky: pale above, the horizon's dark line, pale again below."""
    return c.grad(["#eaf0fa", mix(PLAT, STEEL, .2), mix(PLAT, STEEL, .75), mix(STEEL, SHADE, .35), mix(PLAT, STEEL, .35), mix(STEEL, SHADE, .15)], way, [0, .24, .5, .57, .66, 1])


def plate(r, d, fill, rim=PLAT, w=3.2):
    """A plate with a raised border, its shadow on what lies under it."""
    r.shade(d, NAVY, .5, 8)
    r.path(d, fill, "metal")
    r.trim(d, rim, w, NAVY)


def pinion(r, x, y, long, turn, fill, rim=PLAT, fat=.17, bow=.12, w=2.2):
    """A feather of enamel from its root (x, y), its tip [turn] degrees from straight up."""
    with r.at(x, y, turn, long):
        d = "M0 0C%g -.1 %g -.6 %g -1C%g -.72 %g -.3 0 0Z" % (-fat - bow * .4, -fat * .8 - bow, bow, fat + bow * .1, fat * 1.1)
        r.path(d, fill, "metal", rim, w / long)
        r.path("M0 -.06Q%g -.5 %g -.86" % (-bow * .8, bow * .62), None, None, light(rim, .5), 1.3 / long)


def wings(r, y, size, blue, n=4):
    """A pair of wings in enamel, opened upward from the middle."""
    for s in (1, -1):
        for k in range(n):
            pinion(r, s * (5 + 4 * k), y - 3 * k, size * (1 - .13 * k), s * (72 - 17 * k), blue, bow=-.12 * s)


def folds(r, xs, y0, y1, color, deep=.34):
    for k, x in enumerate(xs):
        s = 5 if k % 2 else -4
        soft(r, "M%g %gC%g %g %g %g %g %g" % (x, y0, x + s, y0 + (y1 - y0) * .35, x - s, y0 + (y1 - y0) * .7, x + s * .4, y1), dark(color, .6), deep, 5)
        soft(r, "M%g %gC%g %g %g %g %g %g" % (x + 9, y0, x + 9 + s, y0 + (y1 - y0) * .35, x + 9 - s, y0 + (y1 - y0) * .7, x + 9, y1), light(color, .6), deep * .7, 4)


def greaves(c, top, knee, inlay):
    """Plate from the knee's point to the sole, blue hide behind the calf."""
    l = c.leg
    l.rect(-130, top, 260, 180, c.grad([BLUE, mix(BLUE, NAVY, .6)]))
    l.shade("M-126 %gV290M126 %gV290" % (top, top), NAVY, .6, 26)
    for y in (top + 34, top + 66):
        for s in (1, -1):
            l.path("M%g %gH%g" % (s * 82, y, s * 130), None, "cloth", NAVY, 8)
            l.dot(s * 96, y, 3, PLAT)
    d = "M0 %gC14 %g 40 %g 78 %gC86 %g 82 190 70 222C40 214 20 226 0 236C-20 226 -40 214 -70 222C-82 190 -86 %g -78 %gC-40 %g -14 %g 0 %gZ" % (knee, knee + 22, top + 2, top + 12, top + 40, top + 40, top + 12, top + 2, knee + 22, knee)
    plate(l, d, steel(c))
    for s in (1, -1):
        soft(l, "M%g %gC%g 180 %g 200 %g 222" % (s * 40, top + 20, s * 46, s * 42, s * 34), "#ffffff", .5, 8, 4)
        soft(l, "M%g %gC%g 180 %g 200 %g 222" % (s * 62, top + 20, s * 68, s * 62, s * 54), SHADE, .45, 10, 4)
    # A long point of enamel down the shin, its ridge alight.
    l.path("M0 %gC15 %g 17 %g 0 218C-17 %g -15 %g 0 %gZ" % (knee + 18, top + 16, top + 50, top + 50, top + 16, knee + 18), c.grad([light(inlay, .25), inlay, dark(inlay, .3)]), "metal", PLAT, 2.6)
    l.path("M0 %gV210" % (knee + 24), None, "metal", light(inlay, .6), 2)
    # The foot in lames.
    l.rect(-130, 228, 260, 48, steel(c))
    l.shade("M-130 226H130", NAVY, .5, 6, "soft2")
    for y in (240, 253):
        l.path("M-130 %gC-60 %g -30 %g 0 %gC30 %g 60 %g 130 %g" % (y, y - 4, y + 2, y + 9, y + 2, y - 4, y), None, "metal", SHADE, 2.2)
        l.path("M-130 %gC-60 %g -30 %g 0 %gC30 %g 60 %g 130 %g" % (y + 2.4, y - 1.6, y + 4.4, y + 11.4, y + 4.4, y - 1.6, y + 2.4), None, "metal", "#ffffff", 1.6)
    l.trim("M-130 227C-90 222 -76 220 -70 222C-40 214 -20 226 0 236C20 226 40 214 70 222C76 220 90 222 130 227", BLUE, 3.4, NAVY)
    l.rect(-130, 271, 260, 20, NAVY)


def vambrace(c, top, foot, glove):
    a = c.arm
    a.rect(-100, top, 200, 200, c.grad([BLUE, mix(BLUE, NAVY, .5)]))
    a.shade("M-94 %gV286M94 %gV286" % (top, top), NAVY, .6, 24)
    d = "M0 %gC16 %g 40 %g 72 %gL66 %gC40 %g 18 %g 0 %gC-18 %g -40 %g -66 %gL-72 %gC-40 %g -16 %g 0 %gZ" % (top - 26, top - 8, top + 2, top + 6, foot, foot - 4, foot, foot + 12, foot, foot - 4, foot, top + 6, top + 2, top - 8, top - 26)
    plate(a, d, steel(c))
    pinion(a, 0, foot - 2, foot - top + 8, 0, c.grad([light(BLUE, .3), BLUE, NAVY]), bow=0, fat=.2)
    for s in (1, -1):
        pinion(a, s * 8, foot - 4, (foot - top) * .72, s * 22, c.grad([light(BLUE, .3), BLUE, NAVY]), bow=-.08 * s, fat=.18)
    a.rect(-100, foot + 15, 200, 90, c.grad([glove, dark(glove, .2)]))
    a.trim("M-100 %gH100" % (foot + 15), PLAT, 3, NAVY)


def man(c):
    t = c.trunk
    t.all(c.grad([light(BLUE, .08), BLUE, mix(BLUE, NAVY, .4)]))
    with t.both():
        t.shade("M128 0V356", NAVY, .55, 40)
    # Lames of blue enamel from the ribs to the belt, and over them the cuirass, before and behind.
    for x in (0, 256, -256):
        with t.at(x, 0):
            for y in (176, 152, 128):
                d = "M-112 %gC-74 %g -34 %g 0 %gC34 %g 74 %g 112 %gL108 %gC70 %g 30 %g 0 %gC-30 %g -70 %g -108 %gZ" % (y - 20, y - 10, y - 4, y + 8, y - 4, y - 10, y - 20, y + 4, y + 14, y + 20, y + 32, y + 20, y + 14, y + 4)
                t.shade(d, NAVY, .6, 7, "soft2")
                t.path(d, c.grad([light(BLUE, .22), BLUE, mix(BLUE, NAVY, .6)]), "metal")
                t.trim("M-108 %gC-70 %g -30 %g 0 %gC30 %g 70 %g 108 %g" % (y + 4, y + 14, y + 20, y + 32, y + 20, y + 14, y + 4), PLAT, 2.8, NAVY)
            d = "M-36 8C-60 20 -88 16 -114 6C-108 34 -106 52 -116 78C-112 98 -90 112 -62 116C-32 120 -12 130 0 150C12 130 32 120 62 116C90 112 112 98 116 78C106 52 108 34 114 6C88 16 60 20 36 8C20 34 -20 34 -36 8Z"
            plate(t, d, steel(c), PLAT, 3.8)
            for s in (1, -1):
                # The breast (or the shoulder blade) catches the sky, and rounds off to the side.
                soft(t, "M%g 42C%g 44 %g 56 %g 72" % (s * 34, s * 62, s * 84, s * 88), "#ffffff", .6, 13, 6)
                soft(t, "M%g 118C%g 108 %g 108 %g 88" % (s * 22, s * 56, s * 88, s * 104), SHADE, .7, 9, 4)
                soft(t, "M%g 20C%g 44 %g 60 %g 80" % (s * 106, s * 98, s * 98, s * 108), SHADE, .6, 9, 4)
            soft(t, "M6 40V140", SHADE, .65, 6, 3)
            t.path("M0 38V142", None, "metal", "#ffffff", 3)
            wings(t, 98, 78, c.grad([light(BLUE, .22), BLUE, NAVY]))
            t.jewel(0, 92, 9, GEM, PLAT, 14)
    # The collar.
    t.path("M-260 -12H260V12C180 20 100 22 34 10C20 34 -20 34 -34 10C-100 22 -180 20 -260 12Z", c.grad([WHITE, dark(WHITE, .14)]))
    t.trim("M-260 12C-180 20 -100 22 -34 10C-20 34 20 34 34 10C100 22 180 20 260 12", BLUE, 3.4, NAVY)
    # The coat's skirts: turned back in white before, plates on the hips.
    t.rect(-260, 206, 520, 160, c.grad([mix(BLUE, NAVY, .35), BLUE, mix(BLUE, NAVY, .25)]))
    with t.both():
        for x in (50, 128, 176, 216):
            soft(t, "M%g 226V336" % x, NAVY, .6, 9, 4)
            soft(t, "M%g 226V336" % (x + 15), PALE, .35, 8, 4)
    t.path("M-10 206L-26 360H26L10 206Z", c.grad([WHITE, dark(WHITE, .2)]))
    with t.both():
        t.path("M10 206L26 360H56C52 320 34 260 24 206Z", c.grad([WHITE, dark(WHITE, .12)]))
        t.trim("M10 206L25 352", PLAT, 3, NAVY)
        t.trim("M24 206C34 260 48 300 54 324", PLAT, 3, NAVY)
        t.path("M50 322H260V340H56Z", WHITE)
        t.trim("M54 322H260", PLAT, 3.2, NAVY)
        d = "M58 212H122C126 246 116 276 92 304C66 276 54 246 58 212Z"
        plate(t, d, steel(c), PLAT, 3.2)
        for y in (236, 260):
            t.path("M%g %gQ90 %g %g %g" % (58 if y == 236 else 64, y, y + 16, 122 if y == 236 else 116, y), None, "metal", SHADE, 2)
            t.path("M%g %gQ90 %g %g %g" % (58 if y == 236 else 64, y + 2.6, y + 18.6, 122 if y == 236 else 116, y + 2.6), None, "metal", "#ffffff", 1.7)
    t.rect(-260, 339, 520, 30, NAVY)
    t.belt(194, 24, NAVY, PLAT)
    t.jewel(0, 206, 9, GEM, PLAT, 11)
    for s in (1, -1):
        for k in range(3):
            pinion(t, s * 10, 207 - 2 * k, 40 - 7 * k, s * (92 - 20 * k), c.grad(["#ffffff", PLAT, STEEL]), PLAT, .2, -.1 * s, 1.6)
    a = c.arm
    a.all(c.grad([light(BLUE, .08), BLUE, mix(BLUE, NAVY, .3)]))
    a.shade("M-94 0V140M94 0V140", NAVY, .55, 32)
    folds(a, (-52, -20, 18, 50), 50, 118, BLUE, .5)
    a.path("M-100 96H100V112H-100Z", WHITE)
    a.trim("M-100 96H100", PLAT, 2.6, NAVY)
    vambrace(c, 138, 214, WHITE)
    l = c.leg
    l.all(c.grad([mix(BLUE, NAVY, .5), mix(BLUE, NAVY, .25), mix(BLUE, NAVY, .6)]))
    l.shade("M-126 0V150M126 0V150", dark(NAVY, .4), .6, 34)
    folds(l, (-66, -30, 6, 34), 22, 110, mix(BLUE, NAVY, .3), .5)
    l.rect(55, -10, 16, 170, c.grad([WHITE, dark(WHITE, .14)], "h"))
    l.path("M54 0V150M72 0V150", None, "metal", PLAT, 2)
    greaves(c, 132, 92, BLUE)


def woman(c):
    t = c.trunk
    t.all(c.grad([light(BLUE, .1), BLUE, mix(BLUE, NAVY, .35)]))
    with t.both():
        t.shade("M128 20V212", NAVY, .55, 40)
    # A laced front of white pleats between the seams of the bodice.
    t.path("M-30 96L-16 212H16L30 96Z", c.grad([WHITE, dark(WHITE, .14)]))
    for x in (-15, -5, 5, 15):
        t.path("M%g 96L%g 212" % (x * 1.3, x * .8), None, "cloth", "#b9c4da", 1.6)
    with t.both():
        t.trim("M30 96L16 212", PLAT, 3.2, NAVY)
        for x0, x1 in ((66, 46), (190, 200), (222, 232)):
            t.path("M%g 110C%g 150 %g 180 %g 212" % (x0, x0 - 4, x1, x1), None, "cloth", NAVY, 2)
            t.path("M%g 110C%g 150 %g 180 %g 212" % (x0 + 3, x0 - 1, x1 + 3, x1 + 3), None, "cloth", PALE, 1.3)
    for y in (140, 158, 176):
        t.path("M-17 %gL17 %gM17 %gL-17 %g" % (y, y + 10, y, y + 10), None, "cloth", BLUE, 2.6)
    # The breastplate: two swept curves meeting in a point, and the same over the shoulder blades.
    d = "M-40 16C-66 30 -90 26 -112 14C-106 46 -104 62 -112 84C-96 112 -62 122 -34 116C-16 112 -6 122 0 142C6 122 16 112 34 116C62 122 96 112 112 84C104 62 106 46 112 14C90 26 66 30 40 16C22 44 -22 44 -40 16Z"
    for x in (0, 256, -256):
        with t.at(x, 0):
            plate(t, d, steel(c), PLAT, 3.6)
            for s in (1, -1):
                soft(t, "M%g 46C%g 42 %g 58 %g 76" % (s * 30, s * 58, s * 80, s * 82), "#ffffff", .6, 13, 6)
                soft(t, "M%g 108C%g 112 %g 104 %g 84" % (s * 22, s * 54, s * 84, s * 100), SHADE, .55, 10, 4)
                for k in range(3):
                    pinion(t, s * (8 + 3 * k), 96 - 5 * k, 72 - 12 * k, s * (74 - 20 * k), c.grad([light(BLUE, .32), BLUE, mix(BLUE, NAVY, .5)]), bow=-.14 * s, fat=.15)
            t.path("M0 44V134", None, "metal", "#ffffff", 2.6)
            t.jewel(0, 88, 8.5, GEM, PLAT, 13)
    t.path("M-260 -12H260V16C180 26 110 30 40 16C22 44 -22 44 -40 16C-110 30 -180 26 -260 16Z", c.grad([WHITE, dark(WHITE, .14)]))
    t.trim("M-260 16C-180 26 -110 30 -40 16C-22 44 22 44 40 16C110 30 180 26 260 16", BLUE, 3.2, NAVY)
    # The skirt: pleats of white, long blue pinions over them, parted before.
    t.rect(-260, 206, 520, 170, c.grad([dark(WHITE, .2), WHITE, dark(WHITE, .05)]))
    for x in range(-252, 260, 24):
        soft(t, "M%g 214V350" % x, "#7f93bd", .7, 5, 2)
    t.path("M-260 344H260", None, "cloth", BLUE, 4)
    for x0 in (1, -1):
        for k, x in enumerate((256, 204, 152, 100, 50)):
            long = (136, 132, 124, 112, 92)[k]
            y = 204
            q = x * x0
            d = "M%g %gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (q - 31, y, q - 35, y + long * .55, q - 16, y + long * .82, q + 2 * x0, y + long, q + 17, y + long * .8, q + 35, y + long * .5, q + 31, y)
            t.shade(d, NAVY, .55, 7, "soft2")
            t.path(d, c.grad([mix(BLUE, NAVY, .45), BLUE, light(BLUE, .16)]), "cloth", PLAT, 3)
            t.path("M%g %gL%g %g" % (q, y, q + 2 * x0, y + long * .9), None, "metal", light(PLAT, .3), 1.8)
            soft(t, "M%g %gL%g %g" % (q + 13, y + 20, q + 11, y + long * .7), PALE, .5, 8, 4)
    t.belt(192, 24, WHITE, PLAT)
    t.path("M-256 204H256", None, "cloth", BLUE, 5)
    t.jewel(0, 205, 9, GEM, PLAT, 11)
    for s in (1, -1):
        for k in range(3):
            pinion(t, s * 10, 206 - 2 * k, 40 - 7 * k, s * (92 - 20 * k), c.grad(["#ffffff", PLAT, STEEL]), PLAT, .2, -.1 * s, 1.6)
    a = c.arm
    a.all(c.grad([WHITE, dark(WHITE, .06), dark(WHITE, .18)]))
    a.shade("M-94 0V140M94 0V140", STEEL, .5, 30)
    folds(a, (-56, -26, 6, 34, 62), 46, 116, "#b9c4da", .5)
    a.path("M-100 -12H100V44C60 52 30 58 0 76C-30 58 -60 52 -100 44Z", c.grad([light(BLUE, .1), BLUE]))
    a.trim("M-100 44C-60 52 -30 58 0 76C30 58 60 52 100 44", PLAT, 3.2, NAVY)
    vambrace(c, 136, 216, BLUE)
    l = c.leg
    l.all(c.grad([NAVY, mix(NAVY, BLUE, .45), mix(NAVY, BLUE, .2)]))
    l.shade("M-126 0V150M126 0V150", dark(NAVY, .5), .6, 34)
    soft(l, "M12 10V100", BLUE, .7, 20, 9)
    l.rect(-130, 104, 260, 30, c.grad([WHITE, dark(WHITE, .12)]))
    l.trim("M-130 104H130", PLAT, 3, NAVY)
    greaves(c, 128, 84, WHITE)
    l.path("M0 104C14 142 16 180 0 216C-16 180 -14 142 0 104Z", c.grad([light(BLUE, .3), BLUE, NAVY]), "metal", PLAT, 2.6)
    l.path("M0 112V206", None, "metal", light(BLUE, .65), 2)


def suit(c, girl):
    (woman if girl else man)(c)
