"""The assassin: a blade in the dark, in violet black and blackened steel, one magenta thread
running through it. He: a close wrap under two straps that cross at a steel ring, lames on
his forearms, shins bound in cord. She: a laced bodice under a slanting sash, a skirt cut in
petals, long gloves and high boots."""
from cloth import *

NIGHT, INK, DUSK = "#211b2b", "#120e18", "#372e47"
STEEL, SHINE, MAGENTA, WINE = "#6a657c", "#b9b4cc", "#e0218a", "#7a1050"
HIDE = "#57486a"


def cloth(c, lift=0.0):
    """The night cloth: a fine rib woven in it."""
    a = light(NIGHT, lift)
    return c.weave(5, 5, "<rect width='5' height='5' fill='%s'/><path d='M0 1H5' stroke='%s' stroke-width='1.4'/>" % (a, dark(a, .28)), 32)


def quilt(c):
    return c.quilt(15, DUSK, INK)


def strap(r, d, w=15):
    """A strap of hide, edged and stitched, along a line."""
    r.shade(d, w=w + 9, opacity=.55, soft="soft2")
    r.path(d, None, "cloth", INK, w + 3)
    r.path(d, None, "cloth", HIDE, w)
    r.path(d, None, "cloth", light(HIDE, .16), w * .5)
    r.path(d, None, "cloth", HIDE, w * .36)
    r.seam(d, SHINE, 1.2, "3.4 4")


def buckle(r, x, y, turn, w=11, h=9):
    with r.at(x, y, turn):
        r.path("M%g %gH%gV%gH%gZ" % (-w, -h, w, h, -w), None, "cloth", INK, 7)
        r.path("M%g %gH%gV%gH%gZ" % (-w, -h, w, h, -w), None, "metal", r.c.grad([SHINE, STEEL, SHINE]), 4)
        r.path("M0 %gV%g" % (-h, h * .6), None, "metal", SHINE, 2.4)


def edge(r, d, w=3.0):
    """The magenta thread along an edge."""
    r.path(d, None, "cloth", INK, w + 3)
    r.path(d, None, "cloth", dark(MAGENTA, .25), w)
    r.path(d, None, "light", MAGENTA, w * .5)


def lace(r, x, y0, y1, half, step=12, w=2.6):
    """A cord laced down between two rows of eyelets."""
    y = y0
    while y < y1:
        for s in (-1, 1):
            r.path("M%g %gL%g %g" % (x - s * half, y, x + s * half, y + step), None, "cloth", INK, w + 2)
            r.path("M%g %gL%g %g" % (x - s * half, y, x + s * half, y + step), None, "cloth", MAGENTA, w)
        y += step
    y = y0
    while y <= y1:
        for s in (-1, 1):
            r.dot(x + s * half, y, 2.5, SHINE)
        y += step


def boots(c, cuff, woman):
    l = c.leg
    hide = c.grad([light(NIGHT, .1), NIGHT, INK])
    l.shade("M-130 %gH130" % (cuff - 2), w=10, opacity=.6)
    if woman:
        top = "M-130 %gL-96 %gL-63 %gL-32 %gL0 %gL32 %gL63 %gL96 %gL130 %g" % (cuff + 10, cuff + 14, cuff + 10, cuff + 12, cuff - 14, cuff + 12, cuff + 10, cuff + 14, cuff + 10)
    else:
        top = "M-130 %gH130" % cuff
    l.path(top + "V300H-130Z", hide)
    l.path("M-22 %gL0 %gL22 %gL15 268H-15Z" % (cuff + 12, cuff - 8 if woman else cuff + 12, cuff + 12), c.grad([DUSK, NIGHT]))
    lace(l, 0, cuff + 18, 236, 15 if woman else 19, 14)
    for y in (200, 224):
        l.rect(-130, y, 260, 9, HIDE)
        l.seam("M-130 %gH130" % (y + 4.5), SHINE, 1)
        buckle(l, 62, y + 4.5, 0, 7, 7)
    edge(l, top, 3.4)
    # Steel at the toe and under the sole.
    l.path("M-58 292C-50 250 50 250 58 292Z", c.grad([SHINE, STEEL, dark(STEEL, .5)]), "metal")
    l.trim("M-60 290C-50 250 50 250 60 290", STEEL, 2.6)
    l.rect(-130, 276, 260, 20, INK)
    l.trim("M-130 276H130", STEEL, 2.4)


def lames(c, top, n, step):
    """Lames laid down the forearm, each pointed on its outer side."""
    a = c.arm
    for k in range(n - 1, -1, -1):
        y = top + k * step
        d = "M-52 %gL-40 %gL0 %gL40 %gL52 %gV%gH-52Z" % (y + step, y + step + 2, y + step + 15, y + step + 2, y + step, y)
        a.shade("M-50 %gL0 %gL50 %g" % (y + step + 4, y + step + 19, y + step + 4), w=6, opacity=.5, soft="soft2")
        a.path(d, c.grad([mix(STEEL, DUSK, .35), DUSK, dark(DUSK, .35)]), "metal")
        a.trim("M-52 %gL-40 %gL0 %gL40 %gL52 %g" % (y + step, y + step + 2, y + step + 15, y + step + 2, y + step), STEEL, 2.8)


def man(c):
    t, a, l = c.trunk, c.arm, c.leg
    t.all(cloth(c))
    a.all(cloth(c, .03))
    l.all(cloth(c, .05))
    # The wrap, its left side over the right.
    t.path("M-58 -12L74 200H-260V-12Z", c.grad([DUSK, NIGHT], "h"))
    t.shade("M-50 -6L82 204", w=12, opacity=.6)
    edge(t, "M-56 -12L74 200", 3.4)
    with t.both():
        # Quilted flanks, the chest lit, the belly in shadow.
        t.path("M104 92C96 130 92 168 88 200H168C164 168 160 130 152 92C140 104 116 104 104 92Z", quilt(c))
        t.trim("M104 92C96 130 92 168 88 200", STEEL, 2.6)
        t.trim("M152 92C160 130 164 168 168 200", STEEL, 2.6)
        t.shade("M14 64C40 48 78 52 92 74C80 96 36 100 14 64Z", "#6e5f8c", .55)
        t.shade("M10 110C36 124 66 118 92 92", "#000000", .5, 8)
        t.shade("M196 40C214 84 230 100 250 92", "#000000", .5, 9)
    # The two straps, crossing before and behind.
    for s in (1, -1):
        strap(t, "M%g -12L%g 204" % (s * 84, -s * 84), 17)
        strap(t, "M%g -12L%g 204" % (256 - s * 84, 256 + s * 84), 17)
        strap(t, "M%g -12L%g 204" % (-256 - s * 84, -256 + s * 84), 17)
    for s in (1, -1):
        buckle(t, s * 52, 30, s * 38)
    # Needles in the strap.
    for k in range(3):
        with t.at(-28 - k * 17, 132 + k * 22, 38):
            t.path("M-4 -15L0 -24L4 -15L3 10H-3Z", c.grad([SHINE, STEEL]), "metal")
            t.rect(-7, -1, 14, 6, INK)
    for x in (0, 256, -256):
        t.dot(x, 96, 21, INK, "cloth")
        t.dot(x, 96, 18, c.grad(gold(STEEL)))
        t.dot(x, 96, 12.5, INK, "cloth")
        t.star(x, 96, 13, c.grad([SHINE, STEEL]), "metal", 4, .34)
        t.jewel(x, 96, 4.6, MAGENTA, STEEL)
    # Below the belt: cloth in four tails, magenta along their edges.
    t.rect(-260, 206, 520, 170, c.grad([NIGHT, INK]))
    with t.both():
        t.path("M62 220L70 312L112 338L148 312L152 220Z", quilt(c))
        edge(t, "M62 220L70 312L112 338L148 312L152 220", 3)
        t.path("M176 220L186 330L226 352L262 340V220Z", c.grad([DUSK, NIGHT]))
        edge(t, "M176 220L186 330L226 352L262 340", 3)
    t.path("M-40 220L-34 322L0 352L34 322L40 220Z", c.grad([DUSK, NIGHT]))
    edge(t, "M-40 220L-34 322L0 352L34 322L40 220", 3.4)
    t.star(0, 300, 20, c.grad([SHINE, STEEL]), "metal", 4, .26)
    # The belt: a sash wound twice and a cord.
    t.belt(190, 46, DUSK, STEEL, 2.8)
    for y in (204, 214, 224):
        t.shade("M-260 %gC-120 %g 120 %g 260 %g" % (y, y + 7, y - 7, y), "#000000", .5, 3, "soft2")
    edge(t, "M-260 213C-120 219 120 207 260 213", 4)
    # Arms: a guard on the shoulder's cloth, bound above the elbow, lames on the forearm.
    a.path("M-60 -12C-56 30 -30 62 0 74C30 62 56 30 60 -12Z", quilt(c))
    a.trim("M-60 -12C-56 30 -30 62 0 74C30 62 56 30 60 -12", STEEL, 3)
    a.shade("M-94 0V286M94 0V286", w=40, opacity=.45)
    strap(a, "M-100 96H100", 13)
    buckle(a, 0, 96, 0, 8, 8)
    a.rect(-100, 128, 200, 170, c.grad([NIGHT, INK]))
    lace(a, 94, 136, 232, 14)
    lace(a, -94, 136, 232, 14)
    lames(c, 128, 5, 20)
    edge(a, "M-100 128H100", 3.4)
    a.rect(-100, 240, 200, 60, c.grad([DUSK, INK]))
    a.trim("M-100 240H100", STEEL, 2.8)
    a.rect(-34, 252, 68, 8, c.grad([SHINE, STEEL]), "metal", 3)
    # Legs: a quilted outer side, a strap, the shins bound.
    l.path("M34 -12L30 118H98L92 -12Z", quilt(c))
    l.trim("M34 -12L30 118", STEEL, 2.6)
    l.trim("M92 -12L98 118", STEEL, 2.6)
    l.shade("M-63 0V130", "#000000", .5, 30)
    l.shade("M0 20V90", "#6e5f8c", .35, 18)
    strap(l, "M-130 70H130", 12)
    buckle(l, 62, 70, 0, 8, 7)
    for y in (112, 124):
        l.rect(-130, y - 6, 260, 11, DUSK)
        l.shade("M-130 %gH130" % (y + 5), "#000000", .6, 3, "soft2")
    boots(c, 138, False)


def woman(c):
    t, a, l = c.trunk, c.arm, c.leg
    t.all(cloth(c, .02))
    a.all("#c4764a", "skin")
    l.all(cloth(c, .03))
    # The bodice: panels drawn in to the waist, lit along the breast.
    with t.both():
        t.path("M40 -12C52 60 34 130 30 212H98C104 150 116 120 128 104V-12Z", c.grad([DUSK, NIGHT, INK], "h"))
        t.path("M128 104C140 120 152 150 158 212H226C222 130 204 60 216 -12H128Z", c.grad([INK, NIGHT, DUSK], "h"))
        t.trim("M40 -12C52 60 34 130 30 212", STEEL, 2.4)
        t.trim("M216 -12C204 60 222 130 226 212", STEEL, 2.4)
        t.shade("M18 78C40 56 78 58 90 78C76 96 36 98 18 78Z", "#7d6c9e", .5)
        t.shade("M14 104C40 118 70 112 94 88", "#000000", .5, 9)
        t.shade("M128 100V212", "#000000", .5, 34)
    t.path("M-38 -12C-50 60 -32 130 -28 212H28C32 130 50 60 38 -12Z", c.scales(13, NIGHT, INK, DUSK))
    lace(t, 256, 24, 196, 20, 16, 3)
    lace(t, -256, 24, 196, 20, 16, 3)
    # The sash, from the left shoulder to the right hip.
    sash = "M96 -12C72 50 10 120 -92 192L-62 214C40 150 110 70 134 -12Z"
    t.shade("M90 -6C64 58 0 128 -100 196", w=12, opacity=.6)
    t.path(sash, c.grad([MAGENTA, mix(MAGENTA, WINE, .5), WINE], "d"))
    for k in (.3, .62):
        p = lambda u, v: u + (v - u) * k
        t.shade("M%g -12C%g %g %g %g %g %g" % (p(96, 134), p(72, 110), p(50, 70), p(10, 40), p(120, 150), p(-92, -62), p(192, 214)), WINE, .8, 5, "soft2")
    t.trim("M96 -12C72 50 10 120 -92 192", STEEL, 2.8)
    t.trim("M134 -12C110 70 40 150 -62 214", STEEL, 2.8)
    strap(t, "M-92 -12C-70 60 -10 130 92 196", 11)
    buckle(t, -52, 62, -42, 8, 8)
    strap(t, "M164 -12C186 60 246 130 348 196", 11)
    strap(t, "M-164 -12C-186 60 -246 130 -348 196", 11)
    # The skirt: petals laid over petals.
    t.rect(-260, 214, 520, 160, c.grad([INK, "#0c0911"]))
    for row, (top, tip, half, fill) in enumerate(((222, 372, 34, [WINE, MAGENTA]), (216, 352, 36, [DUSK, NIGHT]))):
        for k in range(-5, 6):
            x = k * 64 + (32 if row == 0 else 0)
            d = "M%g %gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (x - half * .72, top, x - half * 1.1, top + 50, x - half * .8, tip - 44, x, tip, x + half * .8, tip - 44, x + half * 1.1, top + 50, x + half * .72, top)
            t.shade(d, "#000000", .5)
            t.path(d, c.grad(fill))
            edge(t, d, 2.6) if row else t.trim(d, STEEL, 2)
            if row:
                t.shade("M%g %gV%g" % (x, top + 30, tip - 30), "#7d6c9e", .4, 9)
    # The laced belt.
    t.belt(188, 42, HIDE, STEEL, 2.8)
    t.seam("M-256 196H256", SHINE, 1)
    t.seam("M-256 222H256", SHINE, 1)
    for s in (1, -1):
        buckle(t, s * 74, 209, 0, 9, 10)
        buckle(t, s * 190, 209, 0, 9, 10)
    # Bare shoulders, long gloves laced down the inner side.
    a.rect(-100, -12, 200, 30, cloth(c, .02))
    edge(a, "M-100 18C-40 30 40 30 100 18", 3)
    a.path("M-100 72L-44 78L0 62L44 78L100 72V300H-100Z", c.grad([DUSK, NIGHT, INK]))
    a.shade("M-94 80V286M94 80V286", w=36, opacity=.45)
    edge(a, "M-100 72L-44 78L0 62L44 78L100 72", 3.4)
    a.path("M-17 100L0 84L17 100L13 212L0 228L-13 212Z", c.grad([STEEL, DUSK, dark(DUSK, .3)]), "metal")
    a.trim("M-17 100L0 84L17 100L13 212L0 228L-13 212Z", STEEL, 2.6)
    a.jewel(0, 116, 5, MAGENTA, STEEL, 8)
    lace(a, 94, 92, 228, 12, 14)
    lace(a, -94, 92, 228, 12, 14)
    strap(a, "M-100 234H100", 9)
    # Black stockings, a strap of needles at the thigh.
    l.shade("M0 0V120", "#7d6c9e", .45, 22)
    l.shade("M-63 0V130M126 0V130M-126 0V130", "#000000", .5, 26)
    strap(l, "M-130 58H130", 11)
    buckle(l, 34, 58, 0, 7, 7)
    boots(c, 112, True)


def suit(c, girl):
    (woman if girl else man)(c)
