"""The mechanic: a brilliant inventor. Brown leather, copper brass and cream.
He wears a buttoned leather waistcoat over a cream work shirt, breeches and plated boots,
she a clasped leather corset over a high-necked blouse, a ruffled skirt and laced boots."""
from cloth import *

HIDE, COPPER, CREAM = "#7a4a28", "#d08a3a", "#f0e2c4"
UMBER = "#4a2c19"     # the darker leather of straps and boots
DEEP = "#2e1b10"
BRASS = "#e2ab55"
COCOA = "#4b3428"     # his breeches
AMBER = "#ffc55a"     # a lit dial


def leather(c, base=HIDE):
    return c.grad([light(base, .13), base, dark(base, .2)])


def gear(r, x, y, size, color=COPPER, teeth=10, hole=None, turn=0):
    """A cog lying on the cloth."""
    def ring(q0, q1):
        d = ""
        for k in range(teeth):
            a = 2 * math.pi * k / teeth + math.radians(turn)
            for f, q in ((-.30, q0), (-.17, q1), (.17, q1), (.30, q0)):
                b = a + f * 2 * math.pi / teeth
                d += "%s%.2f %.2f" % ("L" if d else "M", x + math.sin(b) * q, y - math.cos(b) * q)
        return d + "Z"
    r.path(ring(size * .8, size), dark(color, .72), "metal", dark(color, .72), 2.6)
    r.path(ring(size * .8, size), r.c.grad([light(color, .45), color, dark(color, .3)]), "metal")
    r.dot(x, y, size * .58, dark(color, .55))
    r.dot(x, y, size * .52, r.c.grad([dark(color, .3), color, light(color, .25)]))
    r.dot(x, y, size * .24, hole or DEEP, "cloth")


def strap(r, d, w, color=UMBER):
    """A leather strap along a line, stitched down both sides."""
    r.shade(d, w=w + 8, opacity=.45)
    r.path(d, None, "cloth", DEEP, w + 2.6)
    r.path(d, None, "cloth", color, w)
    r.path(d, None, "cloth", light(color, .1), w * .74)
    r.path(d, None, "cloth", color, w * .5)


def buckle(r, x, y, w, h, turn=0, color=BRASS):
    with r.at(x, y, turn):
        r.rect(-w / 2 - 1.3, -h / 2 - 1.3, w + 2.6, h + 2.6, dark(color, .7), "metal", 4)
        r.rect(-w / 2, -h / 2, w, h, r.c.grad([light(color, .5), color, dark(color, .35), color]), "metal", 3.4)
        r.rect(-w / 2 + w * .2, -h / 2 + h * .2, w * .6, h * .6, UMBER, "cloth", 1.6)
        r.path("M0 %gV%g" % (-h * .3, h * .5), None, "metal", light(color, .4), w * .12)


def rivet(r, x, y, size=3.0, color=BRASS):
    r.dot(x, y, size + 1, dark(color, .7))
    r.dot(x, y, size, r.c.grad([light(color, .6), color, dark(color, .25)]))


def man(c):
    t = c.trunk
    # The shirt.
    t.all(c.grad([CREAM, mix(CREAM, COPPER, .16)]))
    for x in (-22, -11, 11, 22):
        t.path("M%g -8V120" % x, None, "cloth", mix(CREAM, HIDE, .2), 1.3)
    t.path("M0 -8V120", None, "cloth", mix(CREAM, HIDE, .45), 1.8)
    for y in (26, 48, 70):
        rivet(t, 0, y, 2.6, COPPER)
    # A leather waistcoat, double-breasted, cut close.
    vest = "M-260 -14H-62C-56 20 -46 58 -22 92L-6 112L30 92C46 60 56 20 62 -14H260V214H-260Z"
    t.shade("M-62 -14C-56 20 -46 58 -22 92L-6 112L30 92C46 60 56 20 62 -14", w=14, opacity=.45)
    t.path(vest, leather(c))
    with t.both():
        t.shade("M128 0V214", w=44, opacity=.32)
        t.path("M72 104C66 140 62 176 64 210", None, "cloth", dark(HIDE, .4), 2)
        t.path("M74 104C68 140 64 176 66 210", None, "cloth", light(HIDE, .2), .9)
        t.path("M196 20C186 90 188 150 184 210", None, "cloth", dark(HIDE, .4), 2)
        # Collar leaves of darker leather, stitched.
        t.path("M62 -14L96 -14L104 34L82 50L30 98C48 62 58 20 62 -14Z", c.grad([light(UMBER, .14), UMBER, dark(UMBER, .2)]))
        t.path("M96 -14L104 34L82 50L30 98", None, "cloth", DEEP, 3)
        t.seam("M90 -10L97 32L78 46L44 78", mix(COPPER, CREAM, .4), 1.3)
    t.path("M-62 -14C-56 20 -46 58 -22 92L-6 112L30 92C46 60 56 20 62 -14", None, "cloth", dark(UMBER, .5), 3)
    # It closes over to his left.
    t.path("M-6 112L36 92L42 212H-8Z", c.grad([light(HIDE, .2), light(HIDE, .06), dark(HIDE, .1)]))
    t.path("M-6 112L36 92L42 212", None, "cloth", dark(HIDE, .5), 2.4)
    t.seam("M31 100L36 210", mix(COPPER, CREAM, .4), 1.3)
    for y in (122, 146, 170):
        for x in (4, 26):
            rivet(t, x, y, 4.4, COPPER)
    # Deep armholes, bound; two rows of buttons down the fronts.
    for s in (1, -1):
        d = "M%g -14C%g 30 %g 132 %g 138C%g 132 %g 30 %g -14Z" % (s * 98, s * 90, s * 94, s * 130, s * 170, s * 172, s * 164)
        t.path(d, c.grad([CREAM, mix(CREAM, HIDE, .2)]), "cloth", dark(HIDE, .3), 3)
        for y in (116, 137, 158):
            rivet(t, s * 70, y, 4.6, COPPER)
    # A harness over both shoulders, crossed behind and ringed in brass.
    for s in (1, -1):
        strap(t, "M%g -14C%g 50 %g 120 %g 196" % (s * 84, s * 78, s * 86, s * 90), 12)
        buckle(t, s * 94, 150, 21, 17)
        strap(t, "M%g -14C%g 40 %g 78 %g 98" % (s * 182, s * 198, s * 222, s * 256), 15)
        strap(t, "M%g 196C%g 160 %g 124 %g 98" % (s * 172, s * 200, s * 230, s * 256), 15)
    for s in (1, -1):
        t.dot(s * 256, 98, 15, DEEP, "cloth")
        t.dot(s * 256, 98, 13, c.grad(gold(COPPER)))
        t.dot(s * 256, 98, 7.5, UMBER, "cloth")
    # The shirt's collar stands.
    t.path("M-260 -14H-52L-44 12C-110 26 -190 24 -260 20Z M260 -14H52L44 12C110 26 190 24 260 20Z", c.grad([CREAM, mix(CREAM, HIDE, .22)]))
    with t.both():
        t.path("M52 -14L44 12C110 26 190 24 260 20", None, "cloth", mix(CREAM, UMBER, .55), 2)
        t.seam("M50 8C110 20 190 18 260 14", COPPER, 1.2)
    # Below the belt: a split apron of hide, riveted at its corners.
    t.rect(-260, 208, 520, 160, c.grad([dark(HIDE, .1), HIDE, dark(HIDE, .12)]))
    # (A tongue of darker hide in front, edged in brass.)
    t.path("M-30 208L-34 322L0 352L34 322L30 208Z", c.grad([UMBER, light(UMBER, .1)]))
    t.path("M-30 208L-34 322L0 352L34 322L30 208", None, "cloth", DEEP, 5)
    t.path("M-26 208L-30 320L0 346L30 320L26 208", None, "metal", COPPER, 2.4)
    with t.both():
        t.path("M38 214L50 338H260", None, "cloth", DEEP, 6)
        t.path("M38 214L50 338H260", None, "cloth", UMBER, 4)
        t.path("M46 222L58 328H260", None, "cloth", mix(COPPER, CREAM, .3), 1.5)
        t.path("M128 226V336", None, "cloth", DEEP, 3)
        for x in (68, 116, 140, 196):
            rivet(t, x, 318, 3.2, COPPER)
    belt(c, 190, 32)
    sleeves(c)
    l = c.leg
    l.all(c.grad([COCOA, light(COCOA, .1), COCOA]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.3)
    l.path("M63 0V140", None, "cloth", HIDE, 15)
    l.path("M55 0V140M71 0V140", None, "cloth", DEEP, 1.6)
    l.seam("M58.5 0V140M67.5 0V140", mix(COPPER, CREAM, .4), 1.1)
    # A strap round the thigh, a knee guard.
    strap(l, "M-130 50H130", 12)
    buckle(l, 0, 50, 20, 18)
    l.shade("M-34 92Q0 78 34 92V126Q0 140 -34 126Z", opacity=.5)
    l.path("M-34 92Q0 78 34 92V122Q0 138 -34 122Z", leather(c), "cloth", DEEP, 2.4)
    l.path("M-22 98Q0 88 22 98V116Q0 126 -22 116Z", c.grad(gold(COPPER)), "metal", dark(COPPER, .7), 1.6)
    for s in (-1, 1):
        rivet(l, s * 28, 95, 2.6)
        rivet(l, s * 28, 119, 2.6)
    boots(c, 146, True)


def belt(c, y, h):
    """The tool belt: wide, double-stitched, loops of tools on its sides, a cog for a buckle."""
    t = c.trunk
    t.belt(y, h, UMBER)
    t.path("M-260 %gH260M-260 %gH260" % (y, y + h), None, "cloth", DEEP, 2.4)
    t.seam("M-260 %gH260M-260 %gH260" % (y + 5, y + h - 5), mix(COPPER, CREAM, .4), 1.4)
    for s in (1, -1):
        for k, x in enumerate((66, 172, 190, 222)):
            rivet(t, s * x, y + h / 2, 3.6, COPPER)
    t.dot(0, y + h / 2, h * .82, DEEP, "cloth")
    gear(t, 0, y + h / 2, h * .78, COPPER, 12)
    t.dot(0, y + h / 2, h * .3, dark(COPPER, .6))
    t.dot(0, y + h / 2, h * .25, c.grad(["#fff2c8", AMBER, "#e88a1e"], "o"), "light")


def sleeves(c):
    """A cream sleeve held by a band, a long leather glove with brass at its straps."""
    a = c.arm
    a.all(c.grad([CREAM, mix(CREAM, HIDE, .12)]))
    a.shade("M-94 0V150M94 0V150", w=40, opacity=.28)
    for x in (-30, -10, 12, 32):
        a.path("M%g -10C%g 30 %g 60 %g 84" % (x, x + 4, x - 2, x * .8), None, "cloth", mix(CREAM, HIDE, .24), 1.6)
    strap(a, "M-100 88H100", 13)
    buckle(a, 0, 88, 20, 18)
    a.shade("M-100 122H100", w=8, opacity=.4)
    glove(c, 124)


def glove(c, top):
    a = c.arm
    a.rect(-100, top, 200, 190, c.grad([light(HIDE, .1), HIDE, dark(HIDE, .25)]))
    a.path("M-100 %gH100V%gH-100Z" % (top, top + 13), c.grad([light(UMBER, .14), UMBER]))
    a.path("M-100 %gH100M-100 %gH100" % (top, top + 13), None, "cloth", DEEP, 2)
    a.seam("M-100 %gH100" % (top + 6.5), mix(COPPER, CREAM, .4), 1.3)
    for y in (top + 36, top + 66):
        strap(a, "M-100 %gH100" % y, 9)
        buckle(a, 0, y, 15, 14)
    a.path("M-24 236L0 228L24 236L18 262L0 268L-18 262Z", c.grad(gold(COPPER)), "metal", dark(COPPER, .7), 1.8)
    for x in (-12, 0, 12):
        rivet(a, x, 250, 2.6)


def boots(c, top, plate):
    l = c.leg
    l.shade("M-130 %gH130" % (top - 2), w=9, opacity=.5)
    l.rect(-130, top, 260, 160, leather(c) if plate else c.grad([light(UMBER, .12), UMBER, dark(UMBER, .2)]))
    l.rect(-130, top, 260, 16, c.grad([light(UMBER, .2), UMBER] if plate else [light(HIDE, .2), HIDE]))
    l.path("M-130 %gH130M-130 %gH130" % (top, top + 16), None, "cloth", DEEP, 2.2)
    l.seam("M-130 %gH130" % (top + 8), mix(COPPER, CREAM, .4), 1.4)
    if plate:
        for y in (top + 28, top + 50):
            strap(l, "M-130 %gH130" % y, 10)
            buckle(l, 22, y, 17, 15)
    else:
        for y in range(top + 26, 214, 11):
            l.path("M-11 %gL11 %gM11 %gL-11 %g" % (y, y + 8, y, y + 8), None, "cloth", CREAM, 2.4)
            for s in (-1, 1):
                rivet(l, s * 14, y, 2)
    if not plate:
        strap(l, "M-130 224H130", 11, light(UMBER, .08))
        buckle(l, 34, 224, 18, 16)
    l.path("M-40 300C-40 260 -22 250 0 250C22 250 40 260 40 300Z", c.grad(gold(COPPER)), "metal", dark(COPPER, .7), 2)
    l.seam("M-32 292C-32 266 -18 257 0 257C18 257 32 266 32 292", dark(COPPER, .5), 1.4)
    l.rect(-130, 280, 260, 20, DEEP)


def woman(c):
    t = c.trunk
    # A high-necked blouse, pleated on the breast.
    t.all(c.grad([CREAM, mix(CREAM, COPPER, .14)]))
    for x in range(-252, 256, 12):
        t.path("M%g 0V110" % x, None, "cloth", mix(CREAM, HIDE, .17), 1.3)
    t.rect(-260, -14, 520, 30, c.grad([light(HIDE, .14), HIDE]))
    t.path("M-260 16H260", None, "cloth", DEEP, 2.2)
    t.seam("M-260 10H260", mix(COPPER, CREAM, .4), 1.4)
    # A ribbon of copper silk at her throat, a cog to pin it.
    with t.both():
        t.path("M2 26C14 8 34 10 40 20C38 34 18 38 2 28Z", c.grad([light(COPPER, .2), COPPER, dark(COPPER, .3)]), "cloth", dark(COPPER, .55), 1.4)
        t.path("M3 30L22 72L12 78L8 66L0 72Z", c.grad([COPPER, dark(COPPER, .22)]), "cloth", dark(COPPER, .55), 1.4)
    gear(t, 0, 27, 10, BRASS, 8)
    # The corset: boned in copper, clasped in front, straps over the shoulders.
    for s in (1, -1):
        strap(t, "M%g -14C%g 30 %g 80 %g 120" % (s * 112, s * 96, s * 70, s * 50), 13)
        strap(t, "M%g -14C%g 40 %g 80 %g 128" % (s * 156, s * 182, s * 204, s * 216), 13)
        buckle(t, s * 87, 48, 18, 15, s * 22)
    top = "M-260 116C-226 120 -190 172 -128 174C-84 174 -64 160 -48 124C-36 104 -14 112 0 96C14 112 36 104 48 124C64 160 84 174 128 174C190 172 226 120 260 116"
    t.shade(top, w=12, opacity=.42)
    t.path(top + "V214H-260Z", c.grad([light(HIDE, .16), HIDE, dark(HIDE, .25)]))
    with t.both():
        t.shade("M128 176V214", w=44, opacity=.32)
        for x0, x1 in ((34, 26), (72, 54), (106, 92), (208, 204), (232, 230)):
            y0 = {34: 112, 72: 168, 106: 175, 208: 148, 232: 128}[x0]
            t.path("M%g %gC%g 160 %g 186 %g 212" % (x0, y0, x0 + 1, x1, x1), None, "cloth", DEEP, 4.2)
            t.path("M%g %gC%g 160 %g 186 %g 212" % (x0, y0, x0 + 1, x1, x1), None, "metal", COPPER, 2.2)
    t.path(top, None, "cloth", DEEP, 6)
    t.path(top, None, "cloth", light(HIDE, .24), 4)
    t.seam(top, CREAM, 1.3)
    t.path("M-13 98L0 106L13 98L11 212H-11Z", c.grad([UMBER, dark(UMBER, .2)]), "cloth", DEEP, 2)
    for y in (122, 143, 164):
        t.rect(-17, y - 6, 34, 12, dark(COPPER, .72), "metal", 5)
        t.rect(-15.5, y - 4.6, 31, 9.2, c.grad([light(BRASS, .5), BRASS, dark(BRASS, .35)]), "metal", 4)
        t.dot(0, y, 2.6, DEEP, "cloth")
    for s in (1, -1):
        t.path("M%g 120L%g 212" % (s * 246, s * 250), None, "cloth", DEEP, 1.5)
        for y in range(130, 190, 14):
            t.path("M%g %gL%g %g" % (s * 240, y, s * 258, y + 10), None, "cloth", CREAM, 2.4)
            rivet(t, s * 240, y, 2)
    # The skirt: hide over cream, drawn up on her left hip.
    t.rect(-260, 208, 520, 160, c.grad([mix(CREAM, HIDE, .3), CREAM]))
    for x in range(-252, 256, 14):
        t.path("M%g 250V340" % x, None, "cloth", mix(CREAM, HIDE, .24), 1.5)
    t.path("M-260 322H260", None, "metal", COPPER, 2.6)
    over = "M-260 208H260V302C220 304 190 300 160 286C140 274 112 250 92 262C60 284 20 304 -30 306C-110 310 -200 306 -260 302Z"
    t.shade(over, opacity=.35)
    t.path(over, c.grad([dark(HIDE, .18), HIDE, light(HIDE, .06)]))
    hem = "M260 302C220 304 190 300 160 286C140 274 112 250 92 262C60 284 20 304 -30 306C-110 310 -200 306 -260 302"
    t.path(hem, None, "cloth", DEEP, 7)
    t.path(hem, None, "metal", COPPER, 4)
    t.path(hem, None, "metal", light(COPPER, .5), 1.2)
    for x0, x1 in ((-210, -222), (-160, -168), (-112, -116), (-66, -68), (-18, -18), (30, 34), (150, 150), (200, 206)):
        t.path("M%g 224C%g 250 %g 270 %g 296" % (x0, x0, x1, x1), None, "cloth", dark(HIDE, .35), 2.2)
        t.path("M%g 224C%g 250 %g 270 %g 296" % (x0 + 3, x0 + 3, x1 + 3, x1 + 3), None, "cloth", light(HIDE, .14), 1.1)
    belt(c, 192, 27)
    a = c.arm
    a.all("#f2bd9c", "skin")
    a.rect(-100, -12, 200, 92, c.grad([CREAM, mix(CREAM, COPPER, .1)]))
    a.shade("M-94 0V80M94 0V80", w=34, opacity=.26)
    for k in range(-6, 7):
        a.path("M%g -10C%g 20 %g 50 %g 74" % (k * 15, k * 17, k * 17, k * 14), None, "cloth", mix(CREAM, HIDE, .22), 1.5)
    a.shade("M-100 90H100", w=6, opacity=.35)
    strap(a, "M-100 77H100", 12)
    buckle(a, 0, 77, 18, 16)
    glove(c, 126)
    l = c.leg
    l.all(c.grad([CREAM, mix(CREAM, COPPER, .12)]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.24)
    for k in range(-6, 7):
        l.path("M%g 0V130" % (k * 20 + 10), None, "cloth", mix(CREAM, HIDE, .2), 1.5)
    strap(l, "M-130 58H130", 13)
    buckle(l, 0, 58, 20, 18)
    l.path("M30 0V54M96 0V54", None, "cloth", DEEP, 8)
    l.path("M30 0V54M96 0V54", None, "cloth", HIDE, 5.6)
    boots(c, 122, False)


def suit(c, girl):
    (woman if girl else man)(c)
