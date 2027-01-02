"""The parasol mage: Manimekhala, goddess of the sea. Coral, sea turquoise and pearl.
He is a prince of the sea in a tailored coat, she wears a shell-hemmed dress."""
from cloth import *

CORAL, DEEP, NAVY, SEA, PEARL, GOLD = "#ff7a66", "#d9483f", "#1c3b5a", "#27b5b5", "#fff3e6", "#f0bd5c"


def waves(r, y, color, n=16, step=32, up=9, w=2.2, mat="metal"):
    for k in range(-n // 2, n // 2):
        x = k * step
        r.path("M%g %g c6 -%g 16 -%g 20 -2 c2 7 -8 8 -8 2 M%g %g c6 6 14 4 %g 0" % (x, y, up, up * 1.4, x + 12, y + 1, step - 12), None, mat, color, w)


def man(c):
    t = c.trunk
    t.all(c.grad([light(CORAL, .08), CORAL, DEEP]))
    with t.both():
        t.shade("M128 0V356", w=46, opacity=.28)
        t.seam("M60 20C78 90 70 150 74 206", dark(CORAL, .45))
        t.seam("M196 10C186 90 190 150 188 206", dark(CORAL, .45))
    # The waistcoat in the coat's opening, and its collar.
    t.path("M-40 -12L-26 110L-30 208H30L26 110L40 -12Z", c.grad([PEARL, mix(PEARL, SEA, .18)]))
    with t.both():
        t.shade("M36 0L27 110L32 208", w=10, opacity=.4, soft="soft2")
        # Lapels, folded back: the sea inside the coral.
        t.path("M34 -12L70 -12L82 44L60 58L30 130L24 104Z", c.grad([light(SEA, .15), SEA, dark(SEA, .35)], "h"))
        t.trim("M70 -12L82 44L60 58L29 132L32 208", GOLD, 3.4)
        for y in (150, 178):
            t.dot(46, y, 5, c.grad(gold(GOLD)), "metal", dark(GOLD, .6), 1)
            t.path("M40 %g C34 %g 34 %g 30 %g" % (y, y + 6, y + 6, y), None, "metal", GOLD, 1.6)
    for y in (74, 98, 122, 146, 170):
        t.dot(0, y, 3.2, c.grad(gold(GOLD)), "metal", dark(GOLD, .6), .8)
    # The high collar.
    t.path("M-260 -12H-34L-22 26C-90 40 -180 34 -260 30Z M260 -12H34L22 26C90 40 180 34 260 30Z", c.grad([light(NAVY, .12), NAVY]))
    with t.both():
        t.trim("M22 26C90 40 180 34 260 30", GOLD, 3)
    t.jewel(0, 40, 8, SEA, GOLD, 10)
    # A wave breaking over the back.
    for s in (1, -1):
        with t.at(256 * s, 120):
            t.star(0, -30, 20, GOLD, points=8, inner=.5)
            t.dot(0, -30, 9, c.grad([light(SEA, .5), SEA]), "light")
            for f in (-1, 1):
                for k, z in enumerate((54, 42, 30)):
                    t.flame(f * (10 + k * 17), 46 - k * 3, z, GOLD if k % 2 == 0 else PEARL, "metal" if k % 2 == 0 else "cloth", f * (18 + 22 * k), f < 0)
    # The coat's skirts.
    t.path("M-260 208H260V356H-260Z", c.grad([CORAL, DEEP]))
    waves(t, 306, GOLD)
    waves(t, 292, light(CORAL, .4), w=1.6, mat="cloth")
    t.path("M-30 208L-44 360H44L30 208Z", c.grad([dark(NAVY, .1), dark(NAVY, .4)]))
    with t.both():
        t.trim("M30 208L44 330L64 331", GOLD, 3.4)
        t.trim("M64 331H260", GOLD, 4.4)
        t.shade("M128 226V330", w=16, opacity=.25)
    t.rect(-260, 337, 520, 30, dark(NAVY, .2))
    t.belt(192, 30, NAVY, GOLD)
    t.path("M-256 207H256", None, "cloth", SEA, 5)
    t.jewel(0, 207, 12, CORAL, GOLD, 13)
    a = c.arm
    a.all(c.grad([light(CORAL, .1), CORAL, DEEP]))
    a.shade("M-94 0V286M94 0V286", w=44, opacity=.35)
    a.seam("M0 40V126", dark(CORAL, .45))
    a.rect(-100, 126, 200, 84, c.grad([light(NAVY, .1), NAVY, dark(NAVY, .3)]))
    a.shade("M-100 122H100", w=8, opacity=.4)
    a.trim("M-100 128H100", GOLD, 4.6)
    a.trim("M-100 208H100", GOLD, 3.4)
    a.path("M-30 128L0 176L30 128", SEA)
    a.trim("M-30 128L0 176L30 128", GOLD, 2.8)
    a.dot(0, 144, 5, c.grad(gold(GOLD)))
    a.rect(-100, 211, 200, 90, c.grad([PEARL, dark(PEARL, .2)]))
    a.seam("M-20 226V286M20 226V286", "#b9a894")
    l = c.leg
    l.all(c.grad([light(NAVY, .06), NAVY, dark(NAVY, .25)]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.35)
    l.trim("M63 0V134", GOLD, 3.2)
    l.path("M56 0V134M70 0V134", None, "cloth", CORAL, 2)
    l.seam("M0 10V130", light(NAVY, .3))
    boots(c, NAVY, CORAL, 134)


def boots(c, base, cuff, top, heel="#5a2f26"):
    l = c.leg
    l.rect(-130, top, 260, 160, c.grad([light(base, .14), base, dark(base, .35)]))
    l.shade("M-130 %gH130" % (top - 2), w=8, opacity=.45)
    l.path("M-130 %gH130V%gL63 %gL0 %gL-63 %gL-130 %gZ" % (top, top + 22, top + 28, top + 44, top + 28, top + 22), c.grad([light(cuff, .15), cuff, dark(cuff, .2)]))
    l.trim("M-130 %gL-63 %gL0 %gL63 %gL130 %g" % (top + 22, top + 28, top + 44, top + 28, top + 22), GOLD, 3.4)
    l.trim("M-130 %gH130" % top, GOLD, 3.2)
    l.jewel(0, top + 22, 7, SEA, GOLD)
    l.trim("M-130 222C-60 214 -40 228 0 228C40 228 60 214 130 222", GOLD, 2.6)
    l.rect(-130, 272, 260, 20, heel)
    l.shade("M-130 268H130", w=6, opacity=.4, soft="soft2")


def woman(c):
    t = c.trunk
    # A pearl blouse under the bodice.
    t.all(c.grad([PEARL, mix(PEARL, CORAL, .18)]))
    for x in range(-252, 256, 14):
        t.path("M%g 0V92" % x, None, "cloth", "#f3d9cb", 1.4)
    t.rect(-260, -12, 520, 26, c.grad([light(SEA, .2), SEA]))
    t.trim("M-260 14H260", GOLD, 2.8)
    t.jewel(0, 18, 8, CORAL, GOLD, 10)
    for k in range(-9, 10):
        t.dot(k * 13, 31 + 7 * math.cos(k * .33), 3.1, c.grad(["#ffffff", "#ffe9dc", "#d9b9ae"]), "metal")
    # The bodice: a heart-shaped neckline, panels, laced down the front.
    top = "M-260 58C-210 52 -170 96 -128 88C-96 82 -84 44 -46 46C-18 48 -8 62 0 74C8 62 18 48 46 46C84 44 96 82 128 88C170 96 210 52 260 58"
    t.shade(top, w=12, opacity=.35)
    t.path(top + "V214H-260Z", c.grad([light(CORAL, .12), CORAL, DEEP]))
    with t.both():
        t.shade("M128 90V210", w=40, opacity=.28)
        t.path("M46 47C60 100 42 160 34 212", None, "cloth", dark(CORAL, .35), 1.6)
        t.path("M92 74C94 120 84 170 78 212", None, "cloth", dark(CORAL, .35), 1.6)
        t.flame(66, 176, 62, GOLD, turn=14)
        t.flame(60, 196, 38, PEARL, "cloth", turn=-16, flip=True)
    t.path("M-18 64L0 76L18 64L14 212H-14Z", c.grad([light(SEA, .25), SEA, dark(SEA, .25)]))
    for y in range(92, 200, 17):
        t.path("M-15 %gL15 %gM15 %gL-15 %g" % (y, y + 12, y, y + 12), None, "cloth", PEARL, 2.4)
    with t.both():
        t.trim("M18 64L14 212", GOLD, 2.6)
    t.trim(top, GOLD, 4)
    # The skirt: three tiers of shells, foam at each hem.
    t.rect(-260, 208, 520, 160, c.grad([dark(SEA, .1), SEA]))
    for y, step, a, b in ((330, 43, light(SEA, .35), SEA), (298, 37, light(CORAL, .5), CORAL), (262, 32, CORAL, DEEP)):
        n = int(512 / step)
        step = 512 / n
        for k in range(-1, n + 1):
            x = -256 + k * step
            d = "M%g 200V%gC%g %g %g %g %g %gV200Z" % (x, y - 12, x + 2, y + 8, x + step - 2, y + 8, x + step, y - 12)
            t.path(d, c.grad([b, b, a]), "cloth", dark(b, .3), 1.2)
            for f in (-.28, 0, .28):
                t.path("M%g %gL%g %g" % (x + step * (.5 + f * .5), y - 34, x + step * (.5 + f), y - 1), None, "cloth", mix(a, b, .55), 1.4)
            t.path("M%g %gC%g %g %g %g %g %g" % (x, y - 12, x + 2, y + 8, x + step - 2, y + 8, x + step, y - 12), None, "cloth", PEARL, 3.6)
            t.dot(x, y - 12, 2.8, c.grad(["#ffffff", "#e8cfc2"]), "metal")
    t.belt(192, 26, SEA, GOLD)
    t.path("M-256 205H256", None, "cloth", light(SEA, .35), 3)
    with t.at(0, 205):
        # A scallop shell for a buckle.
        for k in range(-3, 4):
            with t.at(0, 9, k * 24):
                t.path("M-4 0L-5.5 -21A5.5 5.5 0 0 1 5.5 -21L4 0Z", c.grad([light(GOLD, .5), GOLD]), "metal", dark(GOLD, .5), .9)
        t.jewel(0, 10, 5.5, CORAL, GOLD)
    a = c.arm
    a.all("#f2bd9c", "skin")
    a.rect(-100, -12, 200, 96, c.grad([light(CORAL, .15), CORAL, DEEP]))
    a.shade("M-94 0V84M94 0V84", w=36, opacity=.3)
    for k in range(-6, 7):
        a.path("M%g 0V80" % (k * 15), None, "cloth", dark(CORAL, .22), 1.2)
    a.path("M-100 74H100V86H-100Z", PEARL)
    a.trim("M-100 74H100", GOLD, 3)
    a.rect(-100, 130, 200, 180, c.grad([light(SEA, .2), SEA, dark(SEA, .3)]))
    a.shade("M-94 130V286M94 130V286", w=30, opacity=.3)
    a.path("M-100 130C-80 120 -66 120 -50 130C-34 120 -16 120 0 130C16 120 34 120 50 130C66 120 80 120 100 130V140H-100Z", PEARL)
    a.trim("M-100 141H100", GOLD, 3)
    for y in range(156, 226, 16):
        a.path("M-14 %gL14 %gM14 %gL-14 %g" % (y, y + 11, y, y + 11), None, "cloth", CORAL, 2.4)
    a.trim("M-100 236H100", GOLD, 2.6)
    l = c.leg
    l.all("#f2bd9c", "skin")
    l.rect(-130, 52, 260, 90, c.grad([PEARL, mix(PEARL, CORAL, .15)]))
    l.path("M-130 46H130V60H-130Z", SEA)
    l.trim("M-130 46H130", GOLD, 2.4)
    l.trim("M-130 61H130", GOLD, 2.4)
    l.dot(63, 53, 9, CORAL, "cloth", dark(CORAL, .4), 1)
    l.path("M63 53L48 78M63 53L78 78", None, "cloth", CORAL, 5)
    l.shade("M-126 50V140M126 50V140", w=34, opacity=.2)
    boots(c, CORAL, PEARL, 134, "#7a3a33")
    for y in range(184, 216, 15):
        l.path("M-13 %gL13 %gM13 %gL-13 %g" % (y, y + 10, y, y + 10), None, "cloth", PEARL, 2.4)


def suit(c, girl):
    (woman if girl else man)(c)
