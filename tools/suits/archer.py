"""The archer: the king's own ranger. Forest green, ivory and tan leather, bronze leaves.
He wears a fitted jerkin over linen sleeves and ivory breeches, she a laced corselet over a
blouse and a skirt cut as layered leaves."""
from cloth import *

GREEN, DEEP, MOSS, IVORY, TAN, HIDE, BRONZE = "#2b823c", "#15472a", "#74b862", "#f1e6c8", "#b07a45", "#6d4526", "#b98a3e"
THREAD = "#e6c676"


def soft(r, d, color, opacity, w, blur=2.5):
    """A blurred line (Region.shade cuts off the blur of a thin upright one)."""
    f = r.c._id("<filter id='%%s' filterUnits='userSpaceOnUse' x='-320' y='-60' width='640' height='520'><feGaussianBlur stdDeviation='%g'/></filter>" % blur)
    r._put("path d='%s'" % d, None, color, w, None, opacity, "filter='%s'" % f)


def leaf(r, x, y, long, turn, fill, vein=None, mat="cloth", fat=.3, bow=.1, rim=None):
    """A leaf from its stalk at (x, y), its tip [turn] degrees from straight up (+ to the right)."""
    with r.at(x, y, turn, long):
        d = "M0 0C%g -.2 %g -.62 %g -1C%g -.66 %g -.2 0 0Z" % (-fat - bow, -fat * .7 - bow, bow, fat * .9 + bow * .2, fat * 1.15)
        r.path(d, fill, mat, rim, .05 if rim else 0)
        if vein:
            r.path("M0 -.02Q%g -.5 %g -.9" % (-bow * .9, bow * .8), None, None, vein, .07)


def along(pts, n=40):
    """Points and headings (degrees, 0 up) along a smooth line through pts."""
    out = []
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = (pts[max(0, min(len(pts) - 1, i + k))] for k in (-1, 0, 1, 2))
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * (2 * p1[a] + (p2[a] - p0[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t + (3 * p1[a] - p0[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in (0, 1)))
    out.append(pts[-1])
    return [(x, y, math.degrees(math.atan2(out[min(i + 1, len(out) - 1)][0] - out[max(i - 1, 0)][0], -(out[min(i + 1, len(out) - 1)][1] - out[max(i - 1, 0)][1])))) for i, (x, y) in enumerate(out)]


def sprig(r, pts, n, long, wood=THREAD, fill=None, w=2.6, first=.12, spread=52, mat="metal", last=True):
    """A branch through pts with n pairs of leaves, smaller towards its tip."""
    line = along(pts)
    r.path("M" + "L".join("%.1f %.1f" % p[:2] for p in line), None, "cloth", dark(wood, .55), w + 1.6)
    r.path("M" + "L".join("%.1f %.1f" % p[:2] for p in line), None, mat, wood, w)
    fill = fill or r.c.grad([light(wood, .4), wood, dark(wood, .25)])
    for k in range(n):
        u = first + (1 - first) * k / n
        x, y, a = line[int(u * (len(line) - 1))]
        s = long * (1 - .45 * u)
        for side in (1, -1):
            leaf(r, x, y, s, a + side * spread, fill, dark(wood, .45), mat, .27, -.08 * side)
    if last:
        x, y, a = line[-1]
        leaf(r, x, y, long * .75, a, fill, dark(wood, .45), mat, .24, 0)


def linen(r, d, y0, y1, xs, color=IVORY):
    """Soft folds down a linen sleeve or leg."""
    for k, x in enumerate(xs):
        s = 5 if k % 2 else -4
        soft(r, "M%g %gC%g %g %g %g %g %g" % (x, y0, x + s, y0 + (y1 - y0) * .35, x - s, y0 + (y1 - y0) * .7, x + s * .4, y1), dark(color, .55), .34, 5)
        soft(r, "M%g %gC%g %g %g %g %g %g" % (x + 9, y0, x + 9 + s, y0 + (y1 - y0) * .35, x + 9 - s, y0 + (y1 - y0) * .7, x + 9, y1), "#ffffff", .5, 4)


def buckle(r, y, s=1.0):
    """Two bronze leaves about a stone."""
    with r.at(0, y, 0, s):
        for side in (1, -1):
            leaf(r, side * 3, 3, 30, side * 78, r.c.grad(gold(BRONZE)), dark(BRONZE, .5), "metal", .3, .06 * side, dark(BRONZE, .6))
            leaf(r, side * 2, 2, 20, side * 38, r.c.grad(gold(BRONZE)), dark(BRONZE, .5), "metal", .3, .06 * side, dark(BRONZE, .6))
        r.jewel(0, 1, 7, "#3fbf62", BRONZE, 9)


def boots(c, top, cuff, lace):
    """Tall tan boots, the cuff turned down in a leaf's points."""
    l = c.leg
    l.rect(-130, top, 260, 170, c.grad([light(TAN, .16), TAN, dark(TAN, .3)]))
    l.shade("M-126 %gV290M126 %gV290" % (top, top), HIDE, .5, 30)
    soft(l, "M34 %gV230" % (top + 44), light(TAN, .6), .4, 12, 6)
    l.path("M-130 214C-64 208 -40 224 0 224C40 224 64 208 130 214", None, "cloth", dark(HIDE, .1), 2.4)
    l.path("M-34 226C-30 246 -26 262 -30 274M34 226C30 246 26 262 30 274", None, "cloth", dark(TAN, .4), 1.6)
    for y in range(top + 40, 214, 14):
        l.path("M-12 %gL12 %gM12 %gL-12 %g" % (y, y + 9, y, y + 9), None, "cloth", lace, 2.8)
        for s in (1, -1):
            l.dot(s * 13, y, 2, BRONZE)
    d = "M-130 %gH130V%gQ106 %g 63 %gQ44 %g 30 %gQ16 %g 0 %gQ-16 %g -30 %gQ-44 %g -63 %gQ-106 %g -130 %gZ" % (top, top + 14, top + 20, top + 36, top + 22, top + 16, top + 30, top + 42, top + 30, top + 16, top + 22, top + 36, top + 20, top + 14)
    l.shade(d, w=9, opacity=.45)
    l.path(d, c.grad([light(cuff, .15), cuff, dark(cuff, .22)]))
    edge = "M-130 %gQ-106 %g -63 %gQ-44 %g -30 %gQ-16 %g 0 %gQ16 %g 30 %gQ44 %g 63 %gQ106 %g 130 %g" % (top + 14, top + 20, top + 36, top + 22, top + 16, top + 30, top + 42, top + 30, top + 16, top + 22, top + 36, top + 20, top + 14)
    l.trim(edge, BRONZE, 3.2)
    for x in (0, 63, -63):
        leaf(l, x, top + 31 - (5 if x else 0), 22, 0, c.grad(gold(BRONZE)), dark(BRONZE, .5), "metal", .28, 0)
    l.trim("M-130 %gH130" % top, BRONZE, 3)
    l.rect(-130, 271, 260, 20, dark(HIDE, .35))
    l.shade("M-130 267H130", w=6, opacity=.45, soft="soft2")


def bracer(c, top, foot):
    """The archer's leather guard: laced inside, a leaf worked on its outer side."""
    a = c.arm
    a.rect(-100, top, 200, foot - top, c.grad([light(TAN, .18), TAN, dark(TAN, .28)]))
    a.shade("M-94 %gV%gM94 %gV%g" % (top, foot, top, foot), HIDE, .6, 26)
    a.shade("M-100 %gH100" % (top - 2), w=7, opacity=.4)
    a.seam("M-36 %gV%gM36 %gV%g" % (top + 6, foot - 6, top + 6, foot - 6), light(TAN, .55), 1.5)
    a.trim("M-100 %gH100" % (top + 1), BRONZE, 4)
    a.trim("M-100 %gH100" % (foot - 1), BRONZE, 3.2)
    mid = (top + foot) / 2
    for s in (1, -1):
        leaf(a, 0, foot - 12, 38, s * 34, c.grad([light(GREEN, .25), GREEN, DEEP]), THREAD, "cloth", .28, .04 * s, BRONZE)
    leaf(a, 0, foot - 8, foot - top - 18, 0, c.grad([light(GREEN, .35), GREEN, DEEP]), THREAD, "cloth", .24, 0, BRONZE)


def man(c):
    t = c.trunk
    t.all(c.grad([light(GREEN, .14), GREEN, mix(GREEN, DEEP, .55)]))
    with t.both():
        t.shade("M128 0V356", DEEP, .55, 46)
        soft(t, "M62 40C76 90 70 150 60 206", light(GREEN, .5), .3, 18, 9)
        t.path("M86 -12C96 60 80 140 84 208", None, "cloth", DEEP, 2)
        t.seam("M91 -12C101 60 85 140 89 208", MOSS, 1.5)
        t.path("M196 -12C186 60 190 140 184 208", None, "cloth", DEEP, 2)
        t.seam("M191 -12C181 60 185 140 179 208", MOSS, 1.5)
    # The shirt in the jerkin's opening, laced.
    t.path("M-34 -12C-26 40 -16 84 0 116C16 84 26 40 34 -12Z", c.grad([IVORY, dark(IVORY, .14)]))
    with t.both():
        t.shade("M33 0C26 44 16 84 2 116", HIDE, .55, 9, "soft2")
        t.path("M34 -12L52 -12C46 44 32 92 10 124L0 134V114C16 84 26 40 34 -12Z", c.grad([light(TAN, .2), TAN, dark(TAN, .2)]))
        t.trim("M52 -12C46 44 32 92 10 124L0 134", BRONZE, 3.2)
    for k, y in enumerate((34, 54, 74)):
        x = 27 - k * 6
        t.path("M%g %gL%g %gM%g %gL%g %g" % (-x, y, x, y + 13, x, y, -x, y + 13), None, "cloth", HIDE, 3)
        for s in (1, -1):
            t.dot(s * (x + 4), y, 2.6, BRONZE)
    t.path("M0 130V200", None, "cloth", DEEP, 2)
    # Leaves embroidered up either side of the opening.
    with t.both():
        sprig(t, [(26, 196), (50, 160), (48, 122), (70, 84), (72, 40)], 5, 29)
    # On his back a tree, its boughs meeting over it.
    for s in (1, -1):
        with t.at(256 * s, 0):
            sprig(t, [(0, 184), (0, 130), (0, 64)], 4, 36, w=3.4, first=.3, spread=46)
            for f in (1, -1):
                sprig(t, [(f * 3, 178), (f * 42, 160), (f * 58, 112), (f * 40, 66), (f * 15, 44)], 6, 24, spread=54)
    # A tan yoke and collar.
    t.path("M-260 -12H-46C-58 10 -90 20 -128 22C-180 26 -220 34 -260 40Z M260 -12H46C58 10 90 20 128 22C180 26 220 34 260 40Z", c.grad([light(TAN, .2), TAN]))
    with t.both():
        t.shade("M50 2C62 16 90 24 128 26C180 30 220 38 260 44", w=6, opacity=.4, soft="soft2")
        t.trim("M49 2C60 13 90 20 128 22C180 26 220 34 260 40", BRONZE, 3.4)
    # The jerkin's skirt, split before and behind, leaves along its hem.
    t.rect(-260, 208, 520, 160, c.grad([mix(GREEN, DEEP, .35), GREEN, mix(GREEN, DEEP, .3)]))
    with t.both():
        for x in (44, 84, 128, 172, 214):
            soft(t, "M%g 226V330" % x, DEEP, .6, 9, 4)
            soft(t, "M%g 226V330" % (x + 15), light(GREEN, .4), .3, 9, 4)
    t.path("M-12 208L-30 360H30L12 208Z", c.grad([dark(DEEP, .3), dark(DEEP, .5)]))
    for s in (1, -1):
        t.path("M%g 208L%g 360H%g L%g 208Z" % (s * 250, s * 240, s * 262, s * 262), c.grad([dark(DEEP, .3), dark(DEEP, .5)]))
    for k in range(-6, 7):
        if k:
            x = k * 34 + (6 if k > 0 else -6)
            leaf(t, x, 322, 28, 24, c.grad(gold(BRONZE)), dark(BRONZE, .5), "metal", .27, .1)
            leaf(t, x, 322, 20, -34, c.grad([light(MOSS, .2), MOSS]), DEEP, "cloth", .27, -.1)
    with t.both():
        t.trim("M13 214L27 327L44 330H238L245 300L250 214", BRONZE, 4)
    t.rect(-260, 334, 520, 30, DEEP)
    t.belt(190, 30, TAN, BRONZE)
    t.path("M-256 205H256", None, "cloth", dark(TAN, .28), 9)
    t.seam("M-256 205H256", light(TAN, .5), 1.6)
    buckle(t, 205)
    # Linen sleeves, the guard, half a glove.
    a = c.arm
    a.all(c.grad([light(IVORY, .3), IVORY, dark(IVORY, .12)]))
    a.shade("M-94 0V140M94 0V140", dark(IVORY, .7), .4, 30)
    linen(a, None, 30, 128, (-56, -28, 4, 34, 62))
    a.rect(-100, 112, 200, 18, c.grad([light(GREEN, .1), DEEP]))
    a.trim("M-100 113H100", BRONZE, 2.6)
    bracer(c, 130, 212)
    a.rect(-100, 213, 200, 30, c.grad([HIDE, dark(HIDE, .2)]))
    a.rect(-100, 242, 200, 60, "#e9bba4", "skin")
    # Ivory breeches with a strip of hide down the side.
    l = c.leg
    l.all(c.grad([dark(IVORY, .1), IVORY, dark(IVORY, .1)]))
    l.shade("M-126 0V150M126 0V150", dark(IVORY, .75), .45, 36)
    linen(l, None, 20, 130, (-70, -34, 2, 30, 92))
    l.rect(54, -10, 18, 160, c.grad([light(TAN, .12), TAN, dark(TAN, .2)], "h"))
    l.seam("M58 0V140M68 0V140", light(TAN, .5), 1.5)
    boots(c, 128, GREEN, IVORY)


def petals(t, y, step, long, tones, shift=0.0):
    """A row of leaves hanging all round from y."""
    n = round(512 / step)
    step = 512 / n
    for k in range(-1, n + 1):
        x = -256 + (k + shift) * step
        w = step * .62
        d = "M%g %gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (x - w, y, x - w * 1.05, y + long * .55, x - w * .3, y + long * .8, x, y + long, x + w * .3, y + long * .8, x + w * 1.05, y + long * .55, x + w, y)
        t.shade(d, w=7, opacity=.35, soft="soft2")
        t.path(d, t.c.grad(tones), "cloth", mix(tones[-1], BRONZE, .75), 2.4)
        t.path("M%g %gV%g" % (x, y, y + long * .92), None, "cloth", mix(tones[-1], THREAD, .55), 2)
        for f in (.3, .52, .72):
            for s in (1, -1):
                t.path("M%g %gQ%g %g %g %g" % (x, y + long * f, x + s * w * .3, y + long * (f - .06), x + s * w * (.68 - .5 * max(0, f - .45)), y + long * (f - .2)), None, "cloth", mix(tones[-1], THREAD, .3), 1.3)


def woman(c):
    t = c.trunk
    # An ivory blouse, tucked fine.
    t.all(c.grad([light(IVORY, .35), IVORY, dark(IVORY, .1)]))
    for x in range(-252, 256, 13):
        t.path("M%g 8V110" % x, None, "cloth", dark(IVORY, .16), 1.4)
    t.rect(-260, -12, 520, 24, c.grad([light(GREEN, .15), GREEN]))
    t.trim("M-260 12H260", BRONZE, 2.8)
    t.jewel(0, 15, 7, "#3fbf62", BRONZE, 9)
    with t.both():
        leaf(t, 7, 17, 24, 68, c.grad(gold(BRONZE)), dark(BRONZE, .5), "metal", .27, .05)
    # The bodice: two leaves folded over the breast.
    top = "M-260 64C-214 56 -176 92 -128 88C-98 84 -82 46 -52 42C-30 42 -12 58 0 78C12 58 30 42 52 42C82 46 98 84 128 88C176 92 214 56 260 64"
    t.shade(top, w=12, opacity=.4)
    t.path(top + "V214H-260Z", c.grad([light(GREEN, .2), GREEN, mix(GREEN, DEEP, .5)]))
    with t.both():
        t.shade("M128 92V210", DEEP, .5, 40)
        soft(t, "M58 66C72 90 68 110 56 130", light(MOSS, .3), .35, 14, 8)
        sprig(t, [(34, 148), (58, 124), (84, 112), (104, 106)], 3, 24)
        sprig(t, [(214, 150), (200, 120), (206, 84)], 3, 24)
    t.trim(top, BRONZE, 4)
    # A wide belt of tan hide, pointed, laced before and behind.
    for s in (-1, 0, 1):
        with t.at(256 * s, 0):
            pass
    d = "M-260 128C-226 136 -190 148 -128 150C-80 150 -40 142 0 122C40 142 80 150 128 150C190 148 226 136 260 128V226C226 222 180 216 128 216C80 216 30 222 0 238C-30 222 -80 216 -128 216C-180 216 -226 222 -260 226Z"
    t.shade(d, w=8, opacity=.45)
    t.path(d, c.grad([light(TAN, .22), TAN, dark(TAN, .26)]))
    with t.both():
        t.shade("M128 152V216", HIDE, .5, 36)
        for x in (52, 92, 168, 212):
            t.path("M%g 142C%g 170 %g 196 %g 220" % (x, x - 6, x - 6, x), None, "cloth", dark(TAN, .35), 2)
            t.seam("M%g 146C%g 170 %g 196 %g 216" % (x + 5, x - 1, x - 1, x + 5), light(TAN, .5), 1.4)
    for x0 in (0, 256, -256):
        for y in range(142, 214, 16):
            t.path("M%g %gL%g %gM%g %gL%g %g" % (x0 - 13, y, x0 + 13, y + 11, x0 + 13, y, x0 - 13, y + 11), None, "cloth", IVORY, 3)
            for s in (1, -1):
                t.dot(x0 + s * 15, y, 2.4, BRONZE)
    t.trim("M-260 128C-226 136 -190 148 -128 150C-80 150 -40 142 0 122C40 142 80 150 128 150C190 148 226 136 260 128", BRONZE, 3.4)
    # The skirt: ivory under three falls of leaves.
    low = c.grad([IVORY, dark(IVORY, .15)])
    t.path("M-260 240H260V370H-260Z", low)
    petals(t, 262, 44, 84, [GREEN, light(GREEN, .1), mix(GREEN, MOSS, .45)], .5)
    petals(t, 232, 44, 78, [DEEP, GREEN, light(GREEN, .1)], 0)
    petals(t, 206, 44, 62, [mix(GREEN, DEEP, .6), mix(GREEN, DEEP, .2), GREEN], .5)
    t.path("M-260 200V226C-226 222 -180 216 -128 216C-80 216 -30 222 0 238C30 222 80 216 128 216C180 216 226 222 260 226V200C226 196 180 196 128 196C80 196 30 200 0 214C-30 200 -80 196 -128 196C-180 196 -226 196 -260 200Z", c.grad([TAN, dark(TAN, .26)]))
    t.trim("M-260 226C-226 222 -180 216 -128 216C-80 216 -30 222 0 238C30 222 80 216 128 216C180 216 226 222 260 226", BRONZE, 3.8)
    buckle(t, 212, .85)
    # A cap of leaf over the blouse's sleeve, the long guard.
    a = c.arm
    a.all(c.grad([light(IVORY, .35), IVORY, dark(IVORY, .1)]))
    a.shade("M-94 0V140M94 0V140", dark(IVORY, .7), .35, 30)
    linen(a, None, 40, 128, (-58, -30, 2, 32, 60))
    for k in (-2, 2, -1, 1, 0):
        leaf(a, k * 34, 0, 62 + (6 if k == 0 else 0), 180, c.grad([light(GREEN, .25), GREEN, mix(GREEN, DEEP, .5)]), THREAD, "cloth", .36, 0, BRONZE)
    a.path("M-100 112C-60 120 -40 108 0 116C40 108 60 120 100 112V130H-100Z", light(IVORY, .4))
    bracer(c, 128, 218)
    a.rect(-100, 219, 200, 90, "#efbfa8", "skin")
    # Stockings of dark green, a vine up the outer side.
    l = c.leg
    l.all(c.grad([mix(GREEN, DEEP, .55), DEEP, dark(DEEP, .15)]))
    l.shade("M-126 0V160M126 0V160", dark(DEEP, .6), .5, 36)
    soft(l, "M16 10V150", light(GREEN, .25), .4, 18, 9)
    sprig(l, [(63, 126), (70, 92), (58, 60), (64, 26)], 4, 20, w=2.2)
    boots(c, 128, IVORY, GREEN)


def suit(c, girl):
    (woman if girl else man)(c)
