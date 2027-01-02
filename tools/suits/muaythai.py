"""The Muay Thai fighter: the champion tiger of the ring, in tiger orange, black and bronze.
He fights bare to the waist, striped in ink, she in a fitted high-necked top; both in satin
shorts under a broad belt, their fists and ankles bound in rope."""
from cloth import *

TIGER, EMBER, BLACK, BRONZE, ROPE = "#ff8a1e", "#d4530b", "#1a1512", "#c98a3c", "#ecd2a0"
INK, TAN, SHADE, GLEAM = "#1b1110", "#c4764a", "#682d1b", "#ffe7cc"
SATIN = "#ffd9a0"
# Between bare skin and cloth: ink lies in the skin, and the sun has been on it.
MATS.update({"ink": "#3a3a3a", "tan": "#232323"})


def soft(r, d, much, w=7, color=SHADE, blur="soft2"):
    """Shading laid in bare skin (or a light on it): as much of it as the skin lets in."""
    a, b = 0.0, 1.0
    for _ in range(20):
        m = (a + b) / 2
        a, b = (m, b) if 3 * m * m - 2 * m ** 3 < much else (a, m)
    g = "#" + ("%02x" % round((.08 + .2 * a) * 255)) * 3
    line = "<path d='%s' fill='%s' stroke='%s' stroke-width='%g' stroke-linejoin='round' stroke-linecap='round' filter='url(#%s)' %s/>"
    for t in r.turns:
        go, end = r.open + ("<g transform='%s'>" % t if t else ""), ("</g>" if t else "") + "</g></g>"
        r.c.mat.append(go + line % (d, "none" if w else g, g if w else "none", w, blur, "style='mix-blend-mode:lighten'") + end)
        r.c.color.append(go + line % (d, "none" if w else color, color if w else "none", w * 1.3, blur, "") + end)


def stripe(r, a, b, bow, w, fill=INK, mat="ink", fat=.24):
    """One stripe of a tiger from a (its broad end) to b (its point), bowed aside by bow."""
    (x0, y0), (x1, y1) = a, b
    dx, dy = x1 - x0, y1 - y0
    far = math.hypot(dx, dy)
    mx, my = (x0 + x1) / 2 - dy / far * bow * 2, (y0 + y1) / 2 + dx / far * bow * 2
    left, right = [], []
    for i in range(19):
        t = i / 18
        x, y = ((1 - t) ** 2 * p + 2 * t * (1 - t) * m + t * t * q for p, m, q in ((x0, mx, x1), (y0, my, y1)))
        tx, ty = 2 * (1 - t) * (mx - x0) + 2 * t * (x1 - mx), 2 * (1 - t) * (my - y0) + 2 * t * (y1 - my)
        k = math.hypot(tx, ty)
        h = w * .5 * ((t / fat) ** .7 if t < fat else ((1 - t) / (1 - fat)) ** .85)
        left.append((x - ty / k * h, y + tx / k * h))
        right.append((x + ty / k * h * .7, y - tx / k * h * .7))
    r.path("M" + "L".join("%.1f %.1f" % p for p in left + right[::-1]) + "Z", fill, mat)


def rope(r, lines, w=8):
    """Turns of rope, each a twisted strand with its own shadow."""
    for d in lines:
        r.path(d, None, "cloth", "#6d4a22", w + 2.4)
        r.path(d, None, "cloth", ROPE, w)
        r._put("path d='%s'" % d, None, "#a9793f", w, None, .75, "stroke-dasharray='2 4.5' style='stroke-linecap:butt'")
        r._put("path d='%s'" % d, None, "#fff4d6", w * .3, None, .6, "transform='translate(0 %g)'" % (-w * .22))


def satin(r, folds, y0, y1, k=.38):
    """Soft folds running down: a shadow and the light beside it."""
    for x in folds:
        h = (y1 - y0) / 3
        r.shade("M%g %gC%g %g %g %g %g %g" % (x, y0, x + 6, y0 + h, x - 5, y0 + 2 * h, x + 4, y1), EMBER, k, 10)
        r.shade("M%g %gC%g %g %g %g %g %g" % (x + 13, y0 + 4, x + 18, y0 + h, x + 9, y0 + 2 * h, x + 15, y1 - 10), SATIN, k, 6, "soft2")


def belt(c):
    """The broad waistband, black, a row of bronze and orange lozenges round it."""
    t = c.trunk
    t.shade("M-260 256H260", w=10, opacity=.5)
    t.rect(-260, 178, 520, 74, c.grad([light(BLACK, .16), BLACK, "#0e0b0a"]))
    for k in range(-8, 8):
        x = k * 32 + 16
        if abs(x) > 40:
            t.path("M%g 205L%g 218L%g 231L%g 218Z" % (x, x + 12, x, x - 12), c.grad([light(TIGER, .2), EMBER]))
            t.path("M%g 211L%g 218L%g 225L%g 218Z" % (x, x + 6, x, x - 6), BLACK)
            t.dot(x + 16, 218, 3, BRONZE)
    t.trim("M-260 180H260", BRONZE, 4.4)
    t.trim("M-260 250H260", BRONZE, 4.4)


def feet(c):
    """The ankle supports: rope over a black sock, bound to the foot."""
    l = c.leg
    l.shade("M-130 146H130", w=9, opacity=.4)
    l.rect(-130, 150, 260, 150, c.grad([light(BLACK, .14), BLACK, "#0d0a09"]))
    l.rect(-130, 150, 260, 15, c.grad([light(TIGER, .15), TIGER, EMBER]))
    l.trim("M-130 150H130", BRONZE, 3)
    l.trim("M-130 166H130", BRONZE, 2.6)
    rope(l, ["M-130 %gC-60 %g 60 %g 130 %g" % (y, y + 5, y - 5, y) for y in (184, 196, 208)], 9)
    rope(l, ["M-70 214C-30 230 20 244 62 250", "M70 214C30 230 -20 244 -62 250"], 8)
    for s in (1, -1):
        stripe(l, (s * 126, 236), (s * 60, 262), -4 * s, 12, TIGER, "cloth")
    l.rect(-130, 268, 260, 30, "#3a2216")
    l.trim("M-130 268H130", BRONZE, 2.4)


def arms(c, band, fist):
    """Bare arms: the prajioud above the elbow, rope from the forearm to the knuckles."""
    a = c.arm
    a.shade("M-100 %gH100" % (band + 26), w=6)
    a.rect(-100, band, 200, 24, c.grad([light(TIGER, .15), TIGER, EMBER]))
    for k in range(-5, 6):
        a.path("M%g %gl10 10l-10 10" % (k * 18 - 6, band + 2), None, "cloth", BLACK, 4)
    a.trim("M-100 %gH100" % band, BRONZE, 3.4)
    a.trim("M-100 %gH100" % (band + 24), BRONZE, 3.4)
    a.rect(-100, fist, 200, 130, "#b88a50")
    rope(a, ["M-100 %gC-50 %g 50 %g 100 %g" % (y, y + 7, y - 7, y) for y in range(fist + 5, 290, 11)], 10)
    a.rect(-100, fist - 8, 200, 12, c.grad([light(TIGER, .2), TIGER, EMBER]))
    a.trim("M-100 %gH100" % (fist - 8), BRONZE, 2.6)
    a.trim("M-100 %gH100" % (fist + 5), BRONZE, 2.6)
    a.shade("M-94 %gV286M94 %gV286" % (fist, fist), w=26, opacity=.3)


def flesh(c):
    for r in (c.trunk, c.arm, c.leg):
        r.all(TAN, "tan")


def man(c):
    t, a, l = c.trunk, c.arm, c.leg
    flesh(c)
    soft(t, "M-38 54H38V182H-38Z", .26, 0, mix(TAN, SHADE, .5), "soft")
    with t.both():
        # Chest and belly.
        soft(t, "M16 62C44 54 78 58 92 74C84 96 40 102 14 94Z", .3, 0, GLEAM, "soft")
        soft(t, "M5 104C28 117 66 113 98 82", .66, 8)
        soft(t, "M10 40C36 30 66 30 104 24", .45, 6)
        for y in (126, 146, 166):
            soft(t, "M8 %gC18 %g 28 %g 32 %gZ" % (y - 7, y - 13, y - 11, y - 4), .34, 4, GLEAM)
            soft(t, "M4 %gC14 %g 26 %g 36 %g" % (y + 2, y + 6, y + 5, y - 1), .55, 5)
        soft(t, "M42 110C52 136 48 162 36 180", .55, 7)
        # Back.
        soft(t, "M252 24V180", .55, 8)
        soft(t, "M192 46C206 84 228 100 246 92", .5, 9)
        soft(t, "M176 128C200 150 224 166 240 182", .45, 8)
        soft(t, "M206 54C224 56 236 66 240 78C226 86 212 76 206 54Z", .3, 0, GLEAM)
    soft(t, "M0 50V104", .5, 6)
    soft(t, "M0 110V180", .58, 5)
    soft(t, "M-260 176H260", .55, 9)
    # The tiger's stripes: in from the flanks, over the shoulders, down the back.
    with t.both():
        for y, far, w in ((110, 56, 15), (134, 46, 17), (158, 50, 15)):
            stripe(t, (138, y + 6), (far, y - 6), 6, w)
            stripe(t, (130, y + 8), (212, y - 4), -6, w)
        for y, far in ((122, 92), (146, 86)):
            stripe(t, (134, y + 6), (far, y - 1), 4, 9)
            stripe(t, (134, y + 6), (178, y - 1), -4, 9)
        stripe(t, (116, 40), (40, 76), -8, 17)
        stripe(t, (116, 62), (58, 92), -6, 12)
        stripe(t, (166, 26), (232, 50), 8, 15)
        stripe(t, (170, 48), (222, 72), 7, 12)
    # The sign between his shoulders: a lozenge within a lozenge, flames to either side.
    for s in (1, -1):
        with t.at(256 * s, 108):
            t.path("M0 -46L26 -6L0 34L-26 -6Z M0 -33L-18 -6L0 21L18 -6Z", INK, "ink")
            t.path("M0 -22L10 -6L0 10L-10 -6Z", INK, "ink")
            for f in (-1, 1):
                stripe(t, (f * 6, 42), (f * 46, 14), f * 8, 12)
                stripe(t, (f * 4, 56), (f * 34, 36), f * 6, 9)
            stripe(t, (0, 38), (0, 72), 0, 11)
    # Under the cord about his neck.
    t.path("M-260 -12H260V12C170 20 110 18 62 26L40 46L24 30L0 -12L-24 30L-40 46L-62 26C-110 18 -170 20 -260 12Z", c.grad([light(BLACK, .1), BLACK]))
    # Arms.
    soft(a, "M-52 62C-30 86 30 86 52 62", .45, 8)
    soft(a, "M-34 20C-10 10 14 12 30 26C26 50 -14 54 -34 20Z", .3, 0, GLEAM, "soft")
    soft(a, "M-58 84C-46 108 -46 124 -60 148", .45, 8)
    soft(a, "M52 84C44 108 46 124 58 148", .45, 8)
    for y, w in ((12, 15), (38, 16), (62, 13)):
        stripe(a, (-64, y + 10), (14, y - 4), 6, w)
        stripe(a, (64, y + 18), (-6, y + 9), -6, w - 2)
    arms(c, 84, 158)
    # The shorts.
    cloth = c.grad([light(TIGER, .18), TIGER, mix(TIGER, EMBER, .55)])
    t.rect(-260, 196, 520, 180, cloth)
    l.rect(-130, -12, 260, 134, c.grad([TIGER, mix(TIGER, EMBER, .35), mix(TIGER, EMBER, .7)]))
    with t.both():
        satin(t, (22, 58, 196, 236), 254, 356)
    satin(l, (-96, -52, -16, 24, 100), 0, 118)
    side = c.grad([light(BLACK, .12), BLACK])
    with t.both():
        t.path("M104 250L98 360H158L152 250Z", side)
        t.trim("M104 250L98 360", BRONZE, 3)
        t.trim("M152 250L158 360", BRONZE, 3)
        for y in (272, 298, 324):
            stripe(t, (101, y), (140, y + 7), -3, 10, TIGER, "cloth")
            stripe(t, (155, y + 12), (118, y + 20), 3, 10, TIGER, "cloth")
    l.path("M34 -12L30 122H98L92 -12Z", side)
    l.trim("M34 -12L30 108", BRONZE, 3)
    l.trim("M92 -12L98 108", BRONZE, 3)
    for y in (14, 40, 66, 92):
        stripe(l, (31, y), (76, y + 8), -3, 11, TIGER, "cloth")
        stripe(l, (96, y + 12), (52, y + 21), 3, 11, TIGER, "cloth")
    l.rect(-130, 106, 260, 16, side)
    l.trim("M-130 106H130", BRONZE, 3.2)
    l.trim("M-130 121H130", BRONZE, 2.6)
    belt(c)
    soft(l, "M-130 126H130", .5, 8)
    soft(l, "M-24 132C-8 142 10 142 26 132", .4, 6)
    soft(l, "M-64 126C-56 138 -56 144 -62 150M64 126C56 138 56 144 62 150", .4, 8)
    feet(c)


def woman(c):
    t, a, l = c.trunk, c.arm, c.leg
    flesh(c)
    side = c.grad([light(BLACK, .12), BLACK])
    # The top: black, high at the neck, cut away at the shoulders, a tiger's flanks.
    neck = "M0 -12H70C84 4 84 26 88 44C92 70 104 96 128 112C152 96 176 70 184 44C188 26 192 4 200 -12H262V200H0Z"
    with t.both():
        soft(t, "M76 -12C92 20 92 60 128 118M196 -12C190 30 176 80 128 118", .6, 10)
        t.path(neck, c.grad([light(BLACK, .2), light(BLACK, .06), BLACK]))
        t.shade("M128 112V190", w=40, opacity=.4)
        t.shade("M22 92C42 104 70 102 88 86", "#000000", .5, 9)
        t.shade("M30 64C48 56 66 60 76 72", "#6b5648", .5, 12)
        for y, far, w in ((104, 46, 17), (132, 26, 22), (160, 40, 17)):
            stripe(t, (150, y + 14), (far, y - 8), 8, w, TIGER, "cloth")
            stripe(t, (118, y + 14), (212, y - 6), -8, w, TIGER, "cloth")
        # Piping down the front, flames rising from the belt.
        t.trim("M70 -12C84 4 84 26 88 44C92 70 104 96 128 112C152 96 176 70 184 44C188 26 192 4 200 -12", BRONZE, 3.6)
    for s in (1, -1):
        with t.at(256 * s, 0):
            for f in (-1, 1):
                stripe(t, (f * 2, 150), (f * 34, 96), f * 10, 16, TIGER, "cloth")
                stripe(t, (f * 2, 168), (f * 46, 128), f * 8, 12, TIGER, "cloth")
    t.rect(-260, -12, 520, 34, c.grad([light(TIGER, .2), TIGER, EMBER]))
    for k in range(-9, 10):
        stripe(t, (k * 27 + 6, -12), (k * 27, 20), 3, 10, BLACK, "cloth")
    t.trim("M-260 23H260", BRONZE, 3.6)
    # Open at the throat.
    throat = "M-54 -12C-52 34 -34 76 0 104C34 76 52 34 54 -12Z"
    t.path(throat, TAN, "tan")
    soft(t, "M-54 10C-50 38 -32 78 0 104C32 78 50 38 54 10", .55, 9)
    t.trim("M-54 -12C-52 34 -34 76 0 104C34 76 52 34 54 -12", BRONZE, 5)
    t.jewel(0, 110, 7.5, TIGER, BRONZE, 10)
    # Bare arms.
    soft(a, "M-34 14C-10 4 14 6 30 20C26 44 -14 48 -34 14Z", .28, 0, GLEAM, "soft")
    soft(a, "M-94 20V150M94 20V150", .5, 26, blur="soft")
    arms(c, 62, 150)
    # The shorts: short, slit at the sides, bronze flames on black.
    t.rect(-260, 196, 520, 180, c.grad([light(TIGER, .18), TIGER, mix(TIGER, EMBER, .4)]))
    l.rect(-130, -12, 260, 76, c.grad([TIGER, mix(TIGER, EMBER, .5)]))
    with t.both():
        satin(t, (24, 64, 176, 214), 254, 356)
    satin(l, (-96, -52, -16, 24, 100), 0, 60)
    with t.both():
        t.path("M128 250C116 282 104 312 96 334L92 360H164L160 334C152 312 140 282 128 250Z", side)
        t.trim("M92 360L96 334C104 312 116 282 128 250C140 282 152 312 160 334L164 360", BRONZE, 3.4)
        t.flame(128, 342, 62, c.grad(gold(BRONZE)))
        t.flame(113, 346, 34, TIGER, "cloth", -14)
        t.flame(143, 346, 34, TIGER, "cloth", 14, True)
    t.rect(-260, 318, 520, 14, side)
    t.trim("M-260 318H260", BRONZE, 3)
    t.trim("M-260 333H260", BRONZE, 3)
    l.rect(-130, 46, 260, 18, side)
    l.trim("M-130 46H130", BRONZE, 3)
    l.trim("M-130 64H130", BRONZE, 3)
    belt(c)
    soft(l, "M-130 70H130", .55, 9)
    soft(l, "M-126 70V150M126 70V150", .45, 30, blur="soft")
    soft(l, "M-22 112C-8 122 10 122 24 112", .35, 6)
    soft(l, "M-16 74C-6 70 12 72 18 82C14 100 -10 100 -16 74Z", .25, 0, GLEAM, "soft")
    feet(c)


def suit(c, girl):
    (woman if girl else man)(c)
