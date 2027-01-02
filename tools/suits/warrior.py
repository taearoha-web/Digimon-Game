"""The warrior: the dragon's general. Crimson and black lacquer, old gold at the edges.
He wears a general's lacquered plates laced over scale, she a close cuirass and a short
skirt of pointed plates. (The plate-smith's tools at the top are the defender's too.)"""
from cloth import *

RED, WINE, BLACK, INK, GOLD, EMBER = "#b6101a", "#7c0b14", "#1c1418", "#2c2026", "#b8862e", "#ff4a26"

MATS["lacquer"] = "#888888"  # (between cloth and metal: it shines without glare)


# The plate-smith's tools.
def raw(r, body):
    """Svg straight into the picture, in the region's units and turns."""
    for t in r.turns:
        r.c.color.append("%s<g transform='%s'>%s</g></g></g>" % (r.open, t, body))


def steel(c, base, way="v", hot=.5):
    """A polished plate's ramp: sky at its top, the ground's edge, a light thrown back below."""
    return c.grad([light(base, hot), light(base, hot * .3), base, dark(base, .36), dark(base, .12)], way, [0, .2, .5, .84, 1])


def plate(r, d, base, rim=None, w=3.0, drop=5, hot=.5, way="v", lip=.7, deep=.5, mat="lacquer", glint=None):
    """A plate that stands on what is under it: its shadow, a rounded edge lit from above, a
    rolled rim. glint: paths of soft light on it, [(d, width, opacity)]."""
    hole = r.c._id("<clipPath id='%%s'><path d='%s'/></clipPath>" % d)
    raw(r, "<g transform='translate(0 %g)'><path d='%s' fill='#0a0510' opacity='.6' filter='url(#soft2)'/></g>" % (drop, d))
    r.path(d, None, "cloth", dark(base, .72), 3.2)
    r.path(d, steel(r.c, base, way, hot) if isinstance(base, str) else base, mat)
    shine = "".join("<path d='%s' fill='none' stroke='#ffffff' stroke-width='%g' opacity='%g' stroke-linecap='round' filter='url(#soft2)'/>" % g for g in glint or [])
    line = "<path d='%s' fill='none' stroke='%s' stroke-width='%g' opacity='%g' %s/>"
    raw(r, "<g clip-path='%s'>%s%s<g transform='translate(0 2)'>%s</g><g transform='translate(0 -2)'>%s</g></g>" % (
        hole, line % (d, "#0a0510", 11, deep * .7, "filter='url(#soft2)'"), shine,
        line % (d, light(base, .75), 2.2, lip, ""), line % (d, "#0a0510", 3, deep, "")))
    if rim:
        r.trim(d, rim, w)


def rivets(r, spots, metal, size=2.3):
    for x, y in spots:
        r.dot(x, y + 1, size + 1, "#0a0510", "metal")
        r.dot(x, y, size, r.c.grad([light(metal, .7), metal, dark(metal, .45)]), "metal")


def lame(r, y0, y1, base, rim=None, w=2.4, dip=0, half=100, mid=0, **o):
    """A strip of plate round a limb or a waist, its foot dipping at mid."""
    plate(r, "M%g %gH%gV%gQ%g %g %g %gZ" % (mid - half, y0, mid + half, y1, mid, y1 + dip * 2, mid - half, y1), base, None, **o)
    if rim:
        r.trim("M%g %gQ%g %g %g %g" % (mid - half, y1, mid, y1 + dip * 2, mid + half, y1), rim, w)


def rounded(r, half, opacity=.45, w=44):
    """A limb turning away: shade down its inner seam."""
    r.shade("M%g -10V300M%g -10V300" % (-half, half), w=w, opacity=opacity)


def behind(r):
    """Both ends of the trunk's strip: what is drawn at 0 lies in the middle of the back."""
    return _Turned(r, ["translate(256 0)", "translate(-256 0)"])


from cloth import _Turned


# The general.
def lacing(r, x0, x1, y, color, step=9, tall=7):
    """Silk cords holding one lame to the next."""
    d = ""
    x = x0
    while x <= x1:
        d += "M%g %gl2.4 %gM%g %gl-2.4 %g" % (x - 1.2, y, tall, x + 1.2, y, tall)
        x += step
    r.path(d, None, "cloth", dark(color, .45), 2.6)
    r.path(d, None, "cloth", color, 1.5)


def crest(t, y, s, heart=EMBER):
    """The dragon's mark: a stone between two horns and two whiskers of flame."""
    with t.at(0, y, 0, s):
        with t.both():
            t.path("M4 6C22 4 34 -8 34 -30C44 -14 42 10 24 20C14 25 6 20 4 6Z", t.c.grad(gold(GOLD)), "metal", dark(GOLD, .7), 1.6)
            t.path("M6 20C18 30 34 28 44 14C44 32 26 44 8 34Z", t.c.grad(gold(GOLD)), "metal", dark(GOLD, .7), 1.4)
            t.path("M5 34C12 44 20 46 28 42C22 54 10 56 3 46Z", t.c.grad(gold(GOLD)), "metal", dark(GOLD, .7), 1.3)
        t.jewel(0, 10, 9, heart, GOLD, 14)


def claws(r, x, y, s, turn=0, main=GOLD):
    """Three talons of gold, the long one in the middle."""
    with r.at(x, y, turn, s / 100):
        g = r.c.grad([light(main, .45), main, dark(main, .3)])
        for d in ("M8 -4C28 -14 40 -40 36 -74C26 -54 10 -36 8 -4Z", "M-8 -4C-28 -14 -40 -40 -36 -74C-26 -54 -10 -36 -8 -4Z", "M0 4C-13 -22 -11 -66 0 -100C11 -66 13 -22 0 4Z"):
            r.path(d, None, "metal", dark(main, .75), 7)
            r.path(d, g, "metal")
        r.path("M0 -6V-90", None, None, light(main, .6), 3)


def man(c):
    t = c.trunk
    scale = c.scales(12, INK, "#0c070a", "#4a363c")
    t.all(scale)
    with t.both():
        t.shade("M128 0V356", w=50, opacity=.4)
    # The skirt of the coat of scales, and the plates hung over it.
    for mid, half in ((54, 36), (128, 32), (204, 38)):
        with t.both():
            for k in (2, 1, 0):
                y = 226 + k * 33
                h = half + k * 2.5
                lame(t, y - 8, y + 32, RED, GOLD, 2.8 if k == 2 else 1.6, 5, h, mid, hot=.34)
                if k < 2:
                    lacing(t, mid - h + 10, mid + h - 9, y + 23, GOLD, 9, 8)
    # The belly: black lames laced in red.
    for k in range(4, -1, -1):
        y = 118 + k * 17
        lame(t, y - 6, y + 17, INK, None, 2, 3, 260, hot=.34)
        t.path("M-260 %gH260" % (y + 15.5), None, "metal", dark(GOLD, .1), 1.3)
        for m in (0, 256, -256, 128, -128):
            lacing(t, m - 44, m + 44, y + 7, RED, 11, 8)
    # The breastplate: two wings of lacquer meeting on a keel.
    for s in (1, -1):
        with t.at(0, 0, flip=s < 0):
            plate(t, "M0 58L24 40L46 22C62 38 84 48 112 50C100 70 104 92 120 110C96 134 58 138 30 148L0 168Z", RED, None, hot=.36,
                  glint=[("M34 50C48 64 74 72 94 72", 8, .3), ("M10 134C30 122 60 120 88 110", 4, .16)])
            t.path("M10 78C26 96 60 98 96 94M12 92C28 110 60 112 98 106", None, None, dark(RED, .45), 1.6)
            t.trim("M0 168L30 148C58 138 96 134 120 110C104 92 100 70 112 50C84 48 62 38 46 22L24 40L0 58", GOLD, 3.8)
            rivets(t, [(101, 60), (107, 107), (62, 131)], GOLD)
    t.trim("M0 58V166", GOLD, 2.6)
    crest(t, 82, .9)
    # His back: the same lacquer over the blades, the lames of the spine between.
    with behind(t):
        for s in (1, -1):
            with t.at(0, 0, flip=s < 0):
                plate(t, "M10 24L86 22C80 50 84 82 96 108C70 128 40 134 10 146Z", RED, GOLD, 3.2, hot=.36, glint=[("M24 40C40 46 60 46 74 42", 8, .3)])
                claws(t, 46, 118, 76, 8)
                rivets(t, [(76, 32), (20, 34), (86, 104)], GOLD)
        for k in range(6, -1, -1):
            plate(t, "M-12 %gH12L9 %gL0 %gL-9 %gZ" % (20 + k * 18, 38 + k * 18, 44 + k * 18, 38 + k * 18), INK, None, hot=.4)
        t.trim("M-12 20V146M12 20V146", GOLD, 2)
    # The collar.
    plate(t, "M-260 -14H260V16C200 24 150 20 100 22C60 24 40 28 0 40C-40 28 -60 24 -100 22C-150 20 -200 24 -260 16Z", INK, GOLD, 3, hot=.3)
    # The belt.
    t.belt(192, 28, BLACK, GOLD, 3)
    t.path("M-256 206H256", None, "cloth", RED, 6)
    with t.both():
        rivets(t, [(x, 206) for x in range(40, 256, 24)], GOLD, 2.8)
    plate(t, "M-30 190L-22 184H22L30 190V220L0 240L-30 220Z", GOLD, None, hot=.5)
    crest(t, 198, .62)

    a = c.arm
    a.all(scale)
    for k in (2, 1, 0):
        y = 8 + k * 24
        lame(a, y - 8, y + 24, INK if k == 1 else RED, GOLD, 2.8 if k == 2 else 1.8, 3, hot=.34)
    bracer(a, 136, RED)
    hand(a, BLACK)
    rounded(a, 94)

    l = c.leg
    cloth_legs(l, c)
    with l.at(18, 0):
        for k in (2, 1, 0):
            lame(l, 34 + k * 28, 66 + k * 28, RED, GOLD, 2.8 if k == 2 else 1.8, 6, 50 - k * 2, 6, hot=.34)
        l.trim("M-44 34V128M56 34V128", GOLD, 2)
    greave(c, 132, INK, BLACK)
    rounded(l, 126, .5)


def cloth_legs(l, c):
    l.all(c.grad([light(BLACK, .1), BLACK, dark(BLACK, .2)]))
    for x in (-96, -64, 84, 104):
        l.shade("M%g 20C%g 60 %g 90 %g 126" % (x, x + 8, x - 6, x + 4), light(BLACK, .4), .22, 5, "soft2")


def bracer(a, top, main):
    """The forearm: a shield of plate over its outer side, black lames under the strap side."""
    for k in range(4, -1, -1):
        y = top + 4 + k * 19
        lame(a, y - 5, y + 19, INK, None, 2, 0, hot=.3)
    a.path("M-100 %gH100M-100 %gH100" % (top + 34, top + 76), None, "cloth", "#5a2a1c", 6)
    plate(a, "M0 %gC18 %g 38 %g 46 %gC50 %g 42 %g 30 %gH-30C-42 %g -50 %g -46 %gC-38 %g -18 %g 0 %gZ" % (
        top - 22, top - 10, top - 2, top + 2, top + 40, top + 74, top + 100, top + 74, top + 40, top + 2, top - 2, top - 10, top - 22), main, GOLD, 3.2, hot=.45,
        glint=[("M-16 %gC-20 %g -18 %g -12 %g" % (top + 6, top + 36, top + 64, top + 88), 7, .3)])
    claws(a, 0, top + 88, 76)
    rivets(a, [(-34, top + 14), (34, top + 14), (-25, top + 90), (25, top + 90)], GOLD, 2)
    a.trim("M-100 %gH100" % (top + 102), GOLD, 3)


def hand(a, glove):
    a.rect(-100, 240, 200, 60, a.c.grad([light(glove, .16), glove]))
    a.shade("M-100 240H100", w=7, opacity=.5)
    for k in (1, 0):
        lame(a, 240 + k * 14, 256 + k * 14, INK, GOLD, 1.4, 3, 30, hot=.5)


def greave(c, top, main, under):
    """Knee, shin and foot."""
    l = c.leg
    l.rect(-130, top, 260, 170, c.grad([light(under, .1), under, dark(under, .35)]), "lacquer")
    l.shade("M-130 %gH130" % (top - 2), w=9, opacity=.6)
    l.path("M-130 %gH-50M50 %gH130M-130 %gH-46M46 %gH130" % (top + 34, top + 34, top + 66, top + 66), None, "cloth", "#5a2a1c", 6)
    l.trim("M-130 %gH130" % top, GOLD, 2.4)
    # The shin.
    plate(l, "M-44 %gL0 %gL44 %gC54 %g 46 %g 34 %gL0 %gL-34 %gC-46 %g -54 %g -44 %gZ" % (top + 10, top + 18, top + 10, top + 36, top + 62, top + 86, top + 94, top + 86, top + 62, top + 36, top + 10), main, GOLD, 3, hot=.42,
          glint=[("M-20 %gC-24 %g -20 %g -12 %g" % (top + 26, top + 48, top + 66, top + 80), 7, .3)])
    l.trim("M0 %gV%g" % (top + 22, top + 92), GOLD, 2)
    # The knee.
    plate(l, "M0 %gC14 %g 34 %g 46 %gC42 %g 24 %g 0 %gC-24 %g -42 %g -46 %gC-34 %g -14 %g 0 %gZ" % (top - 30, top - 16, top - 12, top - 14, top + 12, top + 22, top + 34, top + 22, top + 12, top - 14, top - 12, top - 16, top - 30), RED, GOLD, 3.2, hot=.42)
    l.jewel(0, top + 4, 6, EMBER, GOLD, 8)
    # The foot: lames to the toe.
    for k in (3, 2, 1, 0):
        y = top + 92 + k * 13
        lame(l, y - 6, y + 13, main if k == 0 else INK, GOLD if k in (0, 3) else None, 2.2, 5, 130, hot=.36)
    l.rect(-130, 274, 260, 20, "#120c0e")


def woman(c):
    t = c.trunk
    t.all(c.grad([light(BLACK, .1), BLACK, dark(BLACK, .1)]))
    # The skirt: black pleats under a girdle of pointed plates.
    t.rect(-260, 206, 520, 160, c.grad([dark(WINE, .4), WINE, dark(WINE, .2)]))
    for x in range(-256, 257, 16):
        t.shade("M%g 220V360" % x, w=5, opacity=.5, soft="soft2")
        t.path("M%g 220V360" % (x + 8), None, None, light(WINE, .18), 1.4)
    t.trim("M-260 338H260", GOLD, 3)
    n = 10
    step = 512 / n
    for row, (y, drop, base) in enumerate(((204, 120, INK), (200, 86, RED))):
        for k in range(-1, n + 1):
            x = -256 + (k + (.5 if row == 0 else 0) + .0) * step + (0 if row else 0)
            h = step * .5
            plate(t, "M%g %gH%gV%gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (x - h, y, x + h, y + drop * .5, x + h, y + drop * .78, x + h * .4, y + drop * .9, x, y + drop, x - h * .4, y + drop * .9, x - h, y + drop * .78, x - h, y + drop * .5), base, GOLD, 2.4, hot=.38)
            if row:
                claws(t, x, y + drop - 9, 40)
    # The cuirass.
    top = "M-260 40C-214 34 -176 62 -140 84C-118 72 -98 46 -62 42C-36 42 -14 56 0 72C14 56 36 42 62 42C98 46 118 72 140 84C176 62 214 34 260 40"
    low = "V196H-260Z"
    plate(t, top + low, RED, None, hot=.36)
    with t.both():
        t.shade("M128 90V200", w=48, opacity=.45)
        raw(t, "<path d='M36 64C54 56 74 62 86 78' fill='none' stroke='#fff' stroke-width='8' opacity='.24' stroke-linecap='round' filter='url(#soft2)'/>")
        # The cup's lower edge, the seams that draw her waist in.
        t.shade("M4 120C34 130 78 124 104 100", w=8, opacity=.5, soft="soft2")
        t.path("M0 116C34 126 78 120 108 92", None, "metal", light(RED, .25), 1.5)
        t.path("M70 118C58 144 48 168 46 196M108 112C92 140 84 168 82 196", None, None, dark(RED, .5), 1.8)
        t.path("M71.5 118C59.5 144 49.5 168 47.5 196", None, None, light(RED, .3), 1)
        claws(t, 34, 108, 46, 66)
    plate(t, "M0 104L20 122C22 150 16 176 12 196H-12C-16 176 -22 150 -20 122Z", INK, GOLD, 2.6, hot=.34)
    for y in range(134, 192, 14):
        t.star(0, y, 5, GOLD, points=4, inner=.35)
    crest(t, 88, .84)
    t.trim(top, GOLD, 3.8)
    with behind(t):
        # Laced down the back.
        plate(t, "M-15 42H15L11 196H-11Z", INK, GOLD, 2.4, hot=.3)
        for y in range(56, 190, 15):
            t.path("M-10 %gL10 %gM10 %gL-10 %g" % (y, y + 10, y, y + 10), None, "cloth", RED, 2.4)
        with t.both():
            claws(t, 50, 118, 56, 16)
            t.path("M44 120C34 150 30 170 30 196M84 104C66 140 62 168 62 196", None, None, dark(RED, .5), 1.8)
    # The high collar.
    plate(t, "M-260 -14H260V12C160 8 60 6 0 22C-60 6 -160 8 -260 12Z", INK, GOLD, 2.8, hot=.3)
    t.belt(190, 22, BLACK, GOLD, 2.8)
    with t.both():
        for x in range(34, 256, 20):
            t.star(x, 201, 5, GOLD, points=4, inner=.4)
    crest(t, 190, .74)

    a = c.arm
    a.all("#f2bd9c", "skin")
    a.shade("M-94 50V130M94 50V130", "#a0583c", .22, 30)
    for k in (2, 1, 0):
        lame(a, 2 + k * 17, 26 + k * 17, RED, GOLD, 2.2, 4, hot=.42)
    a.rect(-100, 104, 200, 200, c.grad([light(BLACK, .14), BLACK, dark(BLACK, .1)]))
    a.shade("M-100 102H100", "#7a3c28", .4, 7, "soft2")
    a.trim("M-100 106H100", GOLD, 2.8)
    plate(a, "M0 112C14 130 32 138 44 140C48 172 38 206 24 232H-24C-38 206 -48 172 -44 140C-32 138 -14 130 0 112Z", RED, GOLD, 3, hot=.45, glint=[("M-16 150C-20 176 -16 200 -10 218", 7, .3)])
    claws(a, 0, 222, 66)
    a.path("M-100 160H-44M44 160H100M-100 196H-38M38 196H100", None, "cloth", RED, 3)
    a.trim("M-100 236H100", GOLD, 2.6)
    lame(a, 240, 258, RED, GOLD, 1.6, 4, 26, hot=.5)
    a.shade("M-94 110V286M94 110V286", w=40, opacity=.4)

    l = c.leg
    l.all(c.grad([light(BLACK, .16), BLACK, BLACK]))
    l.shade("M-14 10C-18 50 -14 80 -16 110", light(BLACK, .5), .28, 9)
    l.trim("M-130 64H130", GOLD, 2.2)
    l.path("M-130 70H130", None, "cloth", RED, 4)
    # Tall greaves, a flame of plate over the knee.
    l.rect(-130, 118, 260, 180, c.grad([light(RED, .1), RED, dark(RED, .45)]), "lacquer")
    l.shade("M-130 116H130", w=9, opacity=.6)
    l.trim("M-130 118H130", GOLD, 2.6)
    with l.both():
        l.path("M63 124V222", None, None, dark(RED, .55), 1.6)
        l.shade("M110 120V290", w=34, opacity=.4)
    plate(l, "M0 88C10 108 30 116 46 116C52 150 40 190 24 216L0 228L-24 216C-40 190 -52 150 -46 116C-30 116 -10 108 0 88Z", INK, GOLD, 3.2, hot=.36, glint=[("M-20 132C-26 160 -18 186 -10 204", 7, .24)])
    claws(l, 0, 212, 70)
    l.jewel(0, 124, 5.5, EMBER, GOLD, 8)
    for k in (3, 2, 1, 0):
        y = 226 + k * 12
        lame(l, y - 6, y + 13, RED, GOLD if k in (0, 3) else None, 2, 5, 130, hot=.36)
    l.rect(-130, 274, 260, 20, "#120c0e")


def suit(c, girl):
    (woman if girl else man)(c)
