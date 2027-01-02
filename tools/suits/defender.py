"""The defender: the knight of the ice keep. Silver steel over slate, blue ice in its heart.
He stands in whole plate, fluted and keeled, over mail; she in a cuirass drawn to the waist
over a slate gown that freezes at its hem, and tall greaves."""
from cloth import *
from cloth import _Turned
from warrior import behind, lame, plate, raw, rivets, rounded, steel

STEEL, PALE, SLATE, NIGHT, ICE, FROST = "#b3c0cd", "#dbe6f0", "#35435a", "#1e2634", "#7fd6fb", "#c4efff"


def silver(c, way="v", top=.45):
    """Steel under a winter sky: white, its own grey, the dark of the ground, blue light from below."""
    return c.grad([light(STEEL, top), light(STEEL, .12), STEEL, "#8496a9", "#b4cddf"], way, [0, .22, .5, .84, 1])


def banded(r, d, fill=None, edge=3.2, band=3.6, tone=SLATE, drop=5, **o):
    """A plate with a rolled edge and a band of slate enamel inside it."""
    plate(r, d, fill or STEEL, None, drop=drop, **{"hot": .42, "lip": .5, "deep": .3, **o})
    hole = r.c._id("<clipPath id='%%s'><path d='%s'/></clipPath>" % d)
    line = "<path d='%s' fill='none' stroke='%s' stroke-width='%g' stroke-linejoin='round'/>"
    raw(r, "<g clip-path='%s'>%s%s%s%s</g>" % (hole, line % (d, dark(tone, .5), (edge + band) * 2 + 2), line % (d, tone, (edge + band) * 2), line % (d, "#7d8ea1", edge * 2 + 1), line % (d, PALE, edge * 2 - 1)))


def flute(r, d, w=2.0):
    """A hollow worked into the plate: a dark line with its light beside it."""
    r.path(d, None, None, "#66788c", w, .85)
    with r.at(1.6, 0):
        r.path(d, None, None, "#ffffff", w * .6, .75)


def keel(r, x, y0, y1, w=4):
    """The ridge down a plate's middle: one side in light, one in shade."""
    r.path("M%g %gL%g %gL%g %gL%g %gZ" % (x - w, y0, x, y0 - 2, x, y1 + 2, x - w, y1), "#ffffff", None, opacity=.55)
    r.path("M%g %gL%g %gL%g %gL%g %gZ" % (x + w * 1.4, y0, x, y0 - 2, x, y1 + 2, x + w * 1.4, y1), "#5f7288", None, opacity=.5)


def snow(r, x, y, s, color=ICE, mat="light", under=True):
    """A six-armed star of frost."""
    with r.at(x, y, 0, s):
        arms = ""
        for k in range(6):
            a = math.radians(60 * k)
            ux, uy = math.sin(a), -math.cos(a)
            arms += "M0 0L%.2f %.2f" % (ux * 20, uy * 20)
            for q, z in ((11, 6), (16, 4)):
                for t in (-1, 1):
                    b = a + t * math.radians(52)
                    arms += "M%.2f %.2fL%.2f %.2f" % (ux * q, uy * q, ux * q + math.sin(b) * z, uy * q - math.cos(b) * z)
        if under:
            r.path(arms, None, "metal", dark(SLATE, .4), 5)
        r.path(arms, None, mat, color, 2.4)


def crystal(r, x, y, w, h):
    """A long cut of ice in a steel setting, its point down."""
    with r.at(x, y):
        d = "M0 %gL%g %gL%g %gL0 %gL%g %gL%g %gZ" % (-h * .42, w, -h * .2, w * .9, h * .1, h * .58, -w * .9, h * .1, -w, -h * .2)
        r.path(d, None, "metal", dark(SLATE, .45), 11)
        r.path(d, None, "metal", PALE, 7)
        r.path(d, None, "metal", "#8da0b4", 3)
        r.path(d, r.c.grad([FROST, ICE, "#3f9fe0"]), "light")
        r.path("M0 %gL%g %gL0 %gZ" % (-h * .42, -w, -h * .2, h * .02), "#ffffff", "light", opacity=.55)
        r.path("M0 %gL%g %gL0 %gZ" % (h * .58, w * .9, h * .1, h * .02), "#2f86cc", "light", opacity=.5)


def mail(c):
    return c.weave(8, 7, "<rect width='8' height='7' fill='%s'/><ellipse cx='4' cy='3.5' rx='3.1' ry='2.6' fill='none' stroke='#6c7d90' stroke-width='1.3'/><ellipse cx='0' cy='0' rx='3.1' ry='2.6' fill='none' stroke='#55657a' stroke-width='1.2'/><ellipse cx='8' cy='0' rx='3.1' ry='2.6' fill='none' stroke='#55657a' stroke-width='1.2'/><ellipse cx='0' cy='7' rx='3.1' ry='2.6' fill='none' stroke='#55657a' stroke-width='1.2'/><ellipse cx='8' cy='7' rx='3.1' ry='2.6' fill='none' stroke='#55657a' stroke-width='1.2'/>" % NIGHT)


def enamel(r, d, edge=2.6, **o):
    """A plate of slate-blue enamel in a silver edge."""
    plate(r, d, light(SLATE, .08), None, **{"hot": .3, "lip": .3, "deep": .4, **o})
    r.path(d, None, "metal", dark(SLATE, .5), edge + 3)
    r.path(d, None, "metal", "#8da0b4", edge + 1)
    r.path(d, None, "metal", PALE, edge * .55)


def hoop(r, y0, y1, half=260, mid=0, rise=0, dip=0, tone=STEEL, **o):
    """A hoop of steel round the body or a limb, cut up by rise at its middle, a lit lip at its foot."""
    d = "C%g %g %g %g %g %gC%g %g %g %g %g %g" % (
        mid + half * .3, y1 + dip, mid + 34, y1 + dip, mid, y1 + dip - rise, mid - 34, y1 + dip, mid - half * .3, y1 + dip, mid - half, y1)
    _hoop(r, y0, y1, half, mid, rise, dip, tone, **o)
    r.path("M%g %g" % (mid + half, y1 - 2) + d, None, "metal", PALE if tone != SLATE else "#8da0b4", 1.7, .9)


def _hoop(r, y0, y1, half, mid, rise, dip, tone, **o):
    plate(r, "M%g %gH%gV%gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (
        mid - half, y0, mid + half, y1, mid + half * .3, y1 + dip, mid + 34, y1 + dip, mid, y1 + dip - rise, mid - 34, y1 + dip, mid - half * .3, y1 + dip, mid - half, y1), tone, None, **{"hot": .42, "lip": .7, "deep": .42, "drop": 4, **o})


def man(c):
    t = c.trunk
    chain = mail(c)
    t.all(c.grad([SLATE, NIGHT]))
    t.rect(-260, 0, 520, 220, chain, "metal")
    # A slate coat shows under the hoops of steel over his hips.
    t.rect(-260, 300, 520, 70, c.grad([dark(SLATE, .2), SLATE]))
    t.path("M-260 340H260", None, "metal", "#7d8ea1", 4.5)
    t.path("M-260 340H260", None, "metal", PALE, 2.2)
    for k in (2, 1, 0):
        y = 222 + k * 31
        hoop(t, y - 10, y + 27, rise=26 - k * 4, tone=SLATE if k == 1 else STEEL)
        rivets(t, [(x * s, y + 15) for x in (72, 128, 184, 240) for s in (1, -1)], "#9fb2c4", 2.2)
    # The breast: one proud plate, keeled and fluted, over a second that rises from the belt.
    d = "M0 62C16 58 32 48 44 34C60 44 84 50 114 52C100 68 104 92 122 112C112 140 104 158 100 174H-100C-104 158 -112 140 -122 112C-104 92 -100 68 -114 52C-84 50 -60 44 -44 34C-32 48 -16 58 0 62Z"
    banded(t, d, hot=.26, glint=[("M-84 72C-62 78 -44 74 -30 68", 10, .4)])
    with t.both():
        for x in (30, 54, 78):
            flute(t, "M%g 172C%g 140 %g 122 %g 104" % (x * .72, x * .8, x * 1.05, x * 1.12 + 8), 2.2)
    d = "M0 104C12 128 40 142 104 146V198H-104V146C-40 142 -12 128 0 104Z"
    enamel(t, d)
    with t.both():
        for x in (26, 52, 78):
            t.path("M%g 196C%g 180 %g 170 %g 158" % (x * .7, x * .8, x, x * 1.1 + 4), None, "metal", "#8296aa", 1.8)
    enamel(t, "M0 63C18 58 34 50 45 40C54 72 36 102 0 126C-36 102 -54 72 -45 40C-34 50 -18 58 0 63Z", 2.8)
    crystal(t, 0, 90, 14, 46)
    # His back.
    with behind(t):
        d = "M-92 20H92C84 50 88 84 104 112C90 134 60 150 0 168C-60 150 -90 134 -104 112C-88 84 -84 50 -92 20Z"
        banded(t, d, hot=.46)
        keel(t, 0, 32, 158)
        with t.both():
            for x in (26, 50, 72):
                flute(t, "M%g 146C%g 110 %g 74 %g 44" % (x * .6, x * 1.05, x * 1.1, x), 2.2)
        enamel(t, "M0 34C14 46 34 52 48 52C46 88 32 122 0 146C-32 122 -46 88 -48 52C-34 52 -14 46 0 34Z", 3)
        t.path("M0 48C12 57 26 62 37 63C34 90 24 114 0 132C-24 114 -34 90 -37 63C-26 62 -12 57 0 48Z", None, "metal", "#7f93a8", 2)
        for k in (1, 0):
            hoop(t, 160 + k * 17, 184 + k * 16, 118, hot=.34)
    # The gorget.
    hoop(t, 6, 24, dip=8, hot=.4)
    enamel(t, "M-260 -14H260V10C160 12 60 10 0 20C-60 10 -160 12 -260 10Z")
    # The belt.
    t.belt(194, 24, SLATE, "#aebccb", 2.8)
    rivets(t, [(x * s, 206) for x in range(36, 256, 22) for s in (1, -1)], "#c9d6e2", 2.8)
    plate(t, "M0 184L24 194V216L0 230L-24 216V194Z", STEEL, None, hot=.55)
    t.path("M0 190L17 198V213L0 223L-17 213V198Z", c.grad([ICE, "#3f9fe0"]), "light", SLATE, 2.4)
    t.path("M0 190L17 198L0 206L-17 198Z", FROST, "light", opacity=.8)

    a = c.arm
    a.all(chain, "metal")
    for k in (2, 1, 0):
        y = 6 + k * 25
        hoop(a, y - 10, y + 25, 100, dip=3, tone=SLATE if k == 1 else STEEL)
        rivets(a, [(-40, y + 14), (40, y + 14)], "#9fb2c4", 2.2)
    # The elbow's cop and its fan, the long cannon of the forearm.
    steel_arm(a, 138)
    hoop(a, 112, 140, 100, dip=6, hot=.5)
    with a.at(40, 126):
        a.dot(0, 2, 19, "#0a0510", None)
        a.dot(0, 0, 18, silver(c), "metal", "#5d6f83", 2)
        a.dot(0, 0, 9, c.grad([light(SLATE, .2), SLATE]), "metal", PALE, 2)
    rounded(a, 94, .3)

    l = c.leg
    l.all(chain, "metal")
    d = "M-62 30H76V104C50 112 28 118 8 128C-14 118 -40 112 -62 104Z"
    banded(l, d, hot=.46, glint=[("M-26 50C-30 70 -28 88 -20 104", 9, .5)])
    keel(l, 8, 44, 116)
    flute(l, "M36 46C38 70 34 92 28 110")
    flute(l, "M-20 46C-22 70 -18 92 -12 110")
    steel_leg(c, 134)
    rounded(l, 126, .35)


def steel_arm(a, top):
    d = "M-100 %gH100V%gC60 %g 40 %g 0 %gC-40 %g -60 %g -100 %gZ" % (top, 232, 236, 240, 246, 240, 236, 232)
    banded(a, d, hot=.5, glint=[("M-18 %gC-20 %g -18 %g -14 %g" % (top + 14, top + 40, top + 64, top + 84), 10, .5)])
    keel(a, 0, top + 10, 236)
    for x in (22, 44):
        flute(a, "M%g 232C%g %g %g %g %g %g" % (x * .7, x * .9, top + 64, x, top + 40, x * 1.1, top + 16))
        flute(a, "M%g 232C%g %g %g %g %g %g" % (-x * .7, -x * .9, top + 64, -x, top + 40, -x * 1.1, top + 16))
    a.path("M-100 %gH100" % (top + 12), None, "metal", SLATE, 7)
    a.path("M-100 %gH100" % (top + 16), None, "metal", PALE, 1.4)
    for k in (2, 1, 0):
        hoop(a, 242 + k * 13, 259 + k * 13, 100, hot=.4, deep=.5, tone=SLATE)


def steel_leg(c, top):
    l = c.leg
    d = "M-130 %gH130V%gH-130Z" % (top + 6, 230)
    plate(l, d, STEEL, None, hot=.42, lip=.4, deep=.3, glint=[("M-24 %gC-28 %g -24 %g -16 %g" % (top + 36, top + 56, top + 76, top + 90), 10, .5)])
    keel(l, 0, top + 30, 226)
    with l.both():
        enamel(l, "M60 %gC74 %g 70 %g 58 230H140V%gZ" % (top + 20, top + 50, top + 76, top + 20), 2.2)
        flute(l, "M24 %gC28 %g 24 %g 18 226" % (top + 34, top + 54, top + 74))
    # The knee: three lames and a pointed cop.
    for k in (1, 0):
        hoop(l, top + 10 + k * 11, top + 27 + k * 11, 130, dip=6, deep=.5)
    d = "M0 %gC16 %g 34 %g 52 %gC50 %g 30 %g 0 %gC-30 %g -50 %g -52 %gC-34 %g -16 %g 0 %gZ" % (top - 28, top - 16, top - 12, top - 12, top + 14, top + 22, top + 36, top + 22, top + 14, top - 12, top - 12, top - 16, top - 28)
    banded(l, d, edge=2.8, band=3, hot=.55)
    crystal(l, 0, top + 2, 6.5, 24)
    for k in (3, 2, 1, 0):
        hoop(l, 222 + k * 12, 238 + k * 12, 130, dip=6, deep=.5, hot=.4, tone=STEEL if k % 2 else SLATE)
    l.rect(-130, 275, 260, 20, NIGHT)


def woman(c):
    t = c.trunk
    gown = [light(SLATE, .1), SLATE, dark(SLATE, .25)]
    t.all(c.grad(gown))
    # The gown's skirt: slate that freezes towards its hem, stars of frost, leaves of steel.
    t.rect(-260, 206, 520, 160, c.grad([dark(SLATE, .2), SLATE, "#5f8fb4", "#a9dcf2", "#e6f7ff"], "v", [0, .34, .6, .82, 1]))
    for x in range(-256, 257, 21):
        t.shade("M%g 222V362" % x, NIGHT, .42, 6, "soft2")
        t.shade("M%g 236V362" % (x + 10), "#ffffff", .3, 4, "soft2")
    for k in range(-5, 6):
        snow(t, k * 51.2, 318, .5, "#ffffff", "metal", False)
    t.path("M-260 341H260", None, "metal", "#6d8297", 6)
    t.path("M-260 341H260", None, "metal", PALE, 3.4)
    n = 8
    step = 512 / n
    for k in range(-1, n + 2):
        x = -256 + k * step
        h = step * .5
        drop = 92 if k % 2 else 74
        d = "M%g 200H%gC%g %g %g %g %g %gC%g %g %g %g %g 200Z" % (x - h, x + h, x + h * 1.02, 200 + drop * .55, x + h * .46, 200 + drop * .78, x, 200 + drop, x - h * .46, 200 + drop * .78, x - h * 1.02, 200 + drop * .55, x - h)
        banded(t, d, edge=2.6, band=3, hot=.5)
        keel(t, x, 212, 200 + drop - 12, 3)
    # The cuirass, drawn in to her waist.
    top = "M-260 44C-214 38 -176 62 -140 86C-118 76 -98 64 -64 62C-38 62 -16 74 0 86C16 74 38 62 64 62C98 64 118 76 140 86C176 62 214 38 260 44"
    plate(t, top + "V198H-260Z", light(SLATE, .1), None, hot=.3, deep=.3, lip=.2)
    with t.both():
        for x in range(112, 250, 24):
            t.shade("M%g 60C%g 110 %g 160 %g 198" % (x, x - 4, x - 10, x - 14), "#9fc4de", .35, 2.4, "soft2")
    d = "M0 86C16 74 38 62 64 62C84 62 96 68 104 74C100 96 92 112 76 130C66 146 62 170 66 198H-66C-62 170 -66 146 -76 130C-92 112 -100 96 -104 74C-96 68 -84 62 -64 62C-38 62 -16 74 0 86Z"
    plate(t, d, STEEL, None, hot=.16, deep=.35, lip=.4)
    t.path(d, None, "metal", dark(SLATE, .4), 7)
    t.path(d, None, "metal", "#8da0b4", 4.4)
    t.path(d, None, "metal", PALE, 2)
    with t.both():
        raw(t, "<path d='M36 84C54 76 76 80 88 94' fill='none' stroke='#fff' stroke-width='9' opacity='.4' stroke-linecap='round' filter='url(#soft2)'/>")
        t.shade("M4 124C34 134 80 128 108 104", "#4d6076", .6, 8, "soft2")
        # Her waist's plate: a slate heart, flutes to the belt.
        for x in (32, 52):
            flute(t, "M%g 196C%g 174 %g 156 %g 140" % (x, x * .96, x * 1.04, x * 1.2))
    d = "M0 122C18 130 24 136 24 152C22 172 16 186 12 198H-12C-16 186 -22 172 -24 152C-24 136 -18 126 0 112Z"
    plate(t, d, SLATE, None, hot=.24)
    t.path(d, None, "metal", "#7d8ea1", 4.4)
    t.path(d, None, "metal", PALE, 2.4)
    snow(t, 0, 158, .62)
    t.path(top, None, "metal", dark(SLATE, .3), 11)
    t.path(top, None, "metal", SLATE, 8)
    with t.at(0, -2.4):
        t.path(top, None, "metal", "#8da0b4", 4)
        t.path(top, None, "metal", PALE, 2.6)
    crystal(t, 0, 100, 11, 38)
    with behind(t):
        banded(t, "M0 56C22 62 46 62 66 54C62 96 46 124 36 148C30 166 30 182 32 198H-32C-30 182 -30 166 -36 148C-46 124 -62 96 -66 54C-46 62 -22 62 0 56Z", hot=.42)
        keel(t, 0, 128, 192, 3)
        enamel(t, "M0 70L26 94L0 128L-26 94Z", 2.4)
        t.path("M0 80L17 95L0 117L-17 95Z", None, "metal", "#7f93a8", 1.8)
    # The gown's collar.
    t.path("M-260 -14H260V14C160 12 60 10 0 24C-60 10 -160 12 -260 14Z", c.grad([light(SLATE, .1), SLATE]))
    t.path("M-260 14C-160 12 -60 10 0 24C60 10 160 12 260 14", None, "metal", "#7d8ea1", 4.6)
    t.path("M-260 14C-160 12 -60 10 0 24C60 10 160 12 260 14", None, "metal", PALE, 2.6)
    t.belt(190, 20, SLATE, "#aebccb", 2.6)
    with t.both():
        for x in range(30, 256, 21):
            t.star(x, 200, 5, FROST, "light", 4, .34)
    crystal(t, 0, 198, 8, 30)

    a = c.arm
    a.all(c.grad(gown))
    for x in range(-90, 95, 18):
        a.shade("M%g 0V112" % x, NIGHT, .35, 4, "soft2")
    hoop(a, -10, 26, 100, dip=3)
    a.path("M-100 104H100", None, "metal", "#7d8ea1", 5)
    a.path("M-100 104H100", None, "metal", PALE, 2.8)
    steel_arm(a, 126)
    d = "M0 100C14 116 32 124 46 126C40 142 20 150 0 158C-20 150 -40 142 -46 126C-32 124 -14 116 0 100Z"
    banded(a, d, edge=2.6, band=3, hot=.55)
    rounded(a, 94, .3)

    l = c.leg
    l.all(c.grad([dark(SLATE, .1), SLATE, dark(SLATE, .15)]))
    l.shade("M-20 10C-24 50 -20 80 -22 100", "#8fb4d0", .5, 12)
    l.path("M-130 22H130", None, "metal", "#8da0b4", 4)
    l.path("M-130 22H130", None, "metal", PALE, 2)
    steel_leg(c, 124)
    d = "M0 70C12 92 34 104 54 106L50 128H-50L-54 106C-34 104 -12 92 0 70Z"
    banded(l, d, edge=2.8, band=3, hot=.5)
    steel_knee(l, 124)
    rounded(l, 126, .32)


def steel_knee(l, top):
    d = "M0 %gC14 %g 32 %g 46 %gC42 %g 26 %g 0 %gC-26 %g -42 %g -46 %gC-32 %g -14 %g 0 %gZ" % (top - 18, top - 10, top - 6, top - 6, top + 14, top + 22, top + 34, top + 22, top + 14, top - 6, top - 6, top - 10, top - 18)
    banded(l, d, edge=2.6, band=3, hot=.55)
    crystal(l, 0, top + 5, 6, 22)


def suit(c, girl):
    (woman if girl else man)(c)
