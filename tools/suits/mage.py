"""The mage: the archmage of the stars. Violet, midnight and pale gold.
He wears the night itself, a slim coat buttoned aside whose violet sinks to midnight at the
hem with the stars coming out; she a gown laced to the waist, its skirt a turning sky."""
from cloth import *

VIOLET, NIGHT, INK, GOLD, LILAC, PALE = "#6a35c8", "#2a2362", "#1a1640", "#f2dc94", "#b79bf0", "#fff6d8"
PLUM = "#4a24a0"


def sky(c, colors, way="v", stops=None):
    return c.grad(colors, way, stops)


def stars(r, spots, color=GOLD):
    """Small stars: (x, y, size), the larger ones of four points, the least a dot."""
    for x, y, z in spots:
        if z >= 4:
            r.star(x, y, z * 1.45, mix(color, VIOLET, .35), "metal", 4, .2, 45)
            r.star(x, y, z * 2, color, "light", 4, .2)
        else:
            r.dot(x, y, z * .62, color, "light")


def chart(r, spots, lines, color=GOLD, w=1.3, size=1.0):
    """A constellation: its stars joined by thin gold."""
    for i, k in lines:
        r.path("M%g %gL%g %g" % (*spots[i][:2], *spots[k][:2]), None, "metal", mix(color, VIOLET, .25), w)
    stars(r, [(x, y, z * size) for x, y, z in spots], color)


def moon(r, x, y, z, fill, turn=0, mat="metal", edge=None):
    with r.at(x, y, turn, z / 10):
        r.path("M4 -9.2A10 10 0 1 0 4 9.2A8.6 8.6 0 1 1 4 -9.2Z", fill, mat, edge, 1 if edge else 0)


def orbit(r, x, y, rx, ry, turn, color=GOLD, w=1.4):
    with r.at(x, y, turn):
        r._put("ellipse cx='0' cy='0' rx='%g' ry='%g'" % (rx, ry), None, color, w, "metal", 1.0)


def man(c):
    t = c.trunk
    t.all(sky(c, [light(VIOLET, .14), light(VIOLET, .04), VIOLET, PLUM], stops=[0, .28, .62, 1]))
    with t.both():
        t.shade("M128 0V356", w=48, opacity=.34)
        t.shade("M88 20C80 90 76 150 84 206", LILAC, .3, w=10)
        t.path("M74 40C84 96 82 150 76 206", None, "cloth", dark(PLUM, .4), 1.5)
        t.seam("M77 40C87 96 85 150 79 206", LILAC, .9)
    # The waistcoat of midnight in the coat's collar, a star chart's edge.
    t.path("M-44 -12H44L30 60L0 104L-30 60Z", sky(c, [NIGHT, INK]))
    for y in (30, 50, 70):
        t.dot(0, y, 3, c.grad(gold(GOLD)), "metal", dark(INK, .4), .8)
    # The coat closes to his left: a facing of midnight edged in gold, stars for buttons.
    t.path("M0 104L30 60L44 -12H74L84 40C66 84 58 130 58 210H8C8 170 6 130 0 104Z", sky(c, [light(NIGHT, .06), NIGHT, INK], "h"))
    t.shade("M8 210C8 170 6 130 0 104", w=9, opacity=.5, soft="soft2")
    t.trim("M8 210C8 170 6 130 0 104L-30 60L-44 -12", GOLD, 3.4)
    t.trim("M58 210C58 130 66 84 84 40L74 -12", GOLD, 3)
    for y in (112, 143, 174):
        t.path("M14 %gH52" % y, None, "metal", mix(GOLD, NIGHT, .25), 1.8)
        t.star(33, y, 9.5, c.grad([PALE, GOLD, dark(GOLD, .25)]), "metal", 4, .34)
        t.star(33, y, 6.5, c.grad(gold(GOLD)), "metal", 4, .4, 45)
        t.dot(33, y, 2.4, LILAC, "light")
    # The other lapel, folded back: midnight too, a moon on it.
    t.path("M-44 -12L-30 60L-62 74L-84 36L-74 -12Z", sky(c, [light(NIGHT, .1), INK], "h"))
    t.trim("M-74 -12L-84 36L-62 74L-30 60", GOLD, 3)
    # A constellation over his heart's other side.
    chart(t, [(-96, 84, 3.2), (-80, 104, 4.6), (-58, 112, 3), (-46, 136, 4), (-62, 156, 3), (-86, 146, 3.4)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 1)])
    # The high collar.
    t.path("M-262 -12H-38L-28 18C-90 34 -180 30 -262 26Z M262 -12H38L28 18C90 34 180 30 262 26Z", sky(c, [light(NIGHT, .1), INK]))
    with t.both():
        t.trim("M38 -12L28 18C90 34 180 30 262 26", GOLD, 3)
        # His back: a wedge of night from the shoulders to the waist.
        t.path("M170 28C196 84 224 150 236 210H262V20Z", sky(c, [light(NIGHT, .06), NIGHT, INK]))
        t.trim("M170 28C196 84 224 150 236 210", GOLD, 3.2)
        t.path("M182 26C206 84 232 150 243 210", None, "metal", mix(GOLD, NIGHT, .3), 1.3)
        stars(t, [(226, 66, 2), (240, 92, 3.4), (222, 104, 2), (244, 132, 2), (236, 158, 3), (212, 50, 3)], PALE)
        # Panels of night under the arms: they draw the coat in.
        t.path("M112 96C116 130 112 170 104 210H172C164 170 160 130 164 96Z", sky(c, [NIGHT, INK]))
        t.trim("M112 96C116 130 112 170 104 210", GOLD, 2.2)
        t.trim("M164 96C160 130 164 170 172 210", GOLD, 2.2)
    chart(t, [(-196, 96, 3), (-180, 84, 4.4), (-184, 116, 3), (-194, 142, 4.8), (-210, 164, 3)], [(0, 1), (1, 2), (2, 3), (3, 4)])
    chart(t, [(180, 92, 4.4), (194, 108, 3), (184, 132, 3), (202, 146, 4.8), (196, 176, 3)], [(0, 1), (1, 2), (2, 3), (3, 4)])
    # The coat's skirts: night fallen, the stars out, a hem of midnight.
    t.path("M8 208L-6 360H262V208ZM8 208L-6 360H-262V208Z", sky(c, [light(NIGHT, .05), NIGHT, INK]))
    chart(t, [(-206, 250, 3), (-184, 272, 4.4), (-158, 262, 3), (-136, 286, 4.8), (-108, 276, 3), (-92, 298, 3.4)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5)])
    chart(t, [(204, 288, 4.4), (182, 264, 3), (160, 282, 3.4), (132, 258, 4.6), (112, 284, 3), (88, 268, 3.6)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5)])
    stars(t, [(-230, 290, 2), (-170, 300, 2), (-120, 250, 2), (-70, 270, 2), (-40, 290, 3), (230, 262, 2), (150, 304, 2), (60, 292, 2), (40, 262, 4), (24, 300, 2)], PALE)
    t.path("M-262 314H-3L-6 360H-262ZM262 314H-3L-6 360H262Z", INK)
    t.trim("M-262 314H262", GOLD, 4)
    t.trim("M-262 322H262", GOLD, 1.6)
    t.trim("M8 208L-6 360", GOLD, 3.2)
    t.belt(194, 26, INK, GOLD, 2.8)
    for x in range(-240, 250, 40):
        if abs(x) > 30:
            moon(t, x, 207, 5, GOLD, 0 if x < 0 else 180)
    t.star(0, 207, 21, c.grad([PALE, GOLD, dark(GOLD, .3)]), "metal", 8, .5)
    t.jewel(0, 207, 7.5, VIOLET, GOLD)
    a = c.arm
    a.all(sky(c, [light(VIOLET, .1), VIOLET, PLUM]))
    a.shade("M-94 0V286M94 0V286", w=44, opacity=.4)
    a.shade("M0 10V120", LILAC, .28, w=16)
    a.path("M-100 -12H100V12C50 20 24 34 0 56C-24 34 -50 20 -100 12Z", sky(c, [light(NIGHT, .08), INK]))
    a.trim("M-100 12C-50 20 -24 34 0 56C24 34 50 20 100 12", GOLD, 3.2)
    a.star(0, 28, 11, c.grad([PALE, GOLD]), "metal", 4, .28)
    # The cuff turned back: midnight, its edge a point on the arm's outside.
    a.path("M-100 150C-54 148 -24 132 0 108C24 132 54 148 100 150V212H-100Z", sky(c, [light(NIGHT, .1), NIGHT, INK]))
    a.shade("M-100 148C-54 146 -24 130 0 106C24 130 54 146 100 148", w=8, opacity=.45)
    a.trim("M-100 150C-54 148 -24 132 0 108C24 132 54 148 100 150", GOLD, 3.6)
    a.trim("M-100 212H100", GOLD, 4)
    orbit(a, 0, 168, 26, 9, -24)
    orbit(a, 0, 168, 26, 9, 24)
    a.star(0, 168, 11, c.grad([PALE, GOLD]), "metal", 4, .3)
    a.rect(-100, 215, 200, 90, sky(c, [INK, light(INK, .06)]))
    a.trim("M-100 238H100", GOLD, 2)
    l = c.leg
    l.all(sky(c, [light(INK, .1), INK]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.35)
    l.shade("M0 0V90", LILAC, .16, w=18)
    l.trim("M63 -12V90", GOLD, 2.6)
    l.path("M56 -12V90M70 -12V90", None, "cloth", VIOLET, 2.2)
    boots(c, 92, PLUM, False)


def boots(c, top, base, girl):
    l = c.leg
    l.rect(-130, top, 260, 200, sky(c, [light(base, .12), base, dark(base, .45)]))
    l.shade("M-126 %gV286M126 %gV286" % (top, top), w=38, opacity=.45)
    l.shade("M0 %gV210" % (top + 40), LILAC, .3, w=12)
    l.shade("M-130 %gH130" % (top - 2), w=8, opacity=.5)
    if girl:
        cut = "M-130 %gC-60 %g -24 %g 0 %gC24 %g 60 %g 130 %g" % (top + 12, top + 10, top, top - 18, top, top + 10, top + 12)
        l.path(cut + "V%gH-130Z" % (top + 30), sky(c, [light(NIGHT, .1), INK]))
        l.trim(cut, GOLD, 3.2)
        l.trim("M-130 %gH130" % (top + 30), GOLD, 2.2)
        moon(l, 0, top + 10, 8.5, c.grad([PALE, GOLD]), -90)
        for k in range(5):
            y = top + 46 + k * 17
            l.path("M-11 %gL11 %gM11 %gL-11 %g" % (y, y + 11, y, y + 11), None, "metal", GOLD, 1.7)
    else:
        cut = "M-130 %gC-70 %g -30 %g 0 %gC30 %g 70 %g 130 %g" % (top + 24, top + 26, top + 36, top + 54, top + 36, top + 26, top + 24)
        l.path("M-130 %gH130V%gC70 %g 30 %g 0 %gC-30 %g -70 %g -130 %gZ" % (top, top + 24, top + 26, top + 36, top + 54, top + 36, top + 26, top + 24), sky(c, [light(NIGHT, .1), INK]))
        l.trim(cut, GOLD, 3.2)
        l.trim("M-130 %gH130" % top, GOLD, 3.2)
        l.star(0, top + 24, 15, c.grad([PALE, GOLD, dark(GOLD, .2)]), "metal", 4, .28)
        l.star(0, top + 24, 8, c.grad(gold(GOLD)), "metal", 4, .34, 45)
        l.trim("M-130 190C-60 184 60 184 130 190", GOLD, 2)
        l.trim("M-130 199C-60 193 60 193 130 199", GOLD, 2)
    l.path("M-34 272C-24 236 24 236 34 272V292H-34Z", sky(c, [light(NIGHT, .15), INK]), "cloth")
    l.trim("M-34 272C-24 236 24 236 34 272", GOLD, 2.4)
    l.rect(-130, 274, 260, 20, dark(INK, .3))
    l.trim("M-130 273H130", GOLD, 2)


def woman(c):
    t = c.trunk
    # A yoke of pale lilac silk, gathered at the throat.
    t.all(sky(c, [light(LILAC, .55), light(LILAC, .25)]))
    for x in range(-252, 256, 12):
        t.path("M%g 0V96" % x, None, "cloth", mix(LILAC, VIOLET, .25), 1.1, .6)
    t.path("M-262 -12H262V16H-262Z", sky(c, [light(NIGHT, .1), INK]))
    t.trim("M-262 16H262", GOLD, 3)
    # The bodice of midnight: a star's points for its neckline, boned in gold.
    top = "M-262 74C-210 66 -176 70 -142 84C-116 74 -84 48 -56 40C-40 54 -18 70 0 96C18 70 40 54 56 40C84 48 116 74 142 84C176 70 210 66 262 74"
    t.shade(top, w=12, opacity=.4)
    t.path(top + "V214H-262Z", sky(c, [light(NIGHT, .1), NIGHT, INK]))
    with t.both():
        t.shade("M128 96V212", w=44, opacity=.4)
        t.path("M56 42C66 100 46 160 36 212H84C92 160 104 120 104 66C84 50 70 44 56 42Z", sky(c, [light(VIOLET, .1), VIOLET, PLUM]))
        t.trim("M56 42C66 100 46 160 36 212", GOLD, 2.4)
        t.trim("M104 66C104 120 92 160 84 212", GOLD, 2)
        t.path("M160 82C154 130 150 170 150 212M210 74C206 130 206 170 206 212", None, "metal", mix(GOLD, NIGHT, .3), 1.4)
        stars(t, [(122, 120, 2), (134, 150, 3), (116, 176, 2), (182, 110, 3), (176, 160, 2), (190, 186, 3), (232, 120, 3), (228, 170, 2)], PALE)
    for y in (116, 136, 156, 176):
        t.path("M-22 %gL22 %gM22 %gL-22 %g" % (y, y + 13, y, y + 13), None, "metal", GOLD, 1.9)
    t.trim(top, GOLD, 3.8)
    t.star(0, 82, 20, c.grad([PALE, GOLD, dark(GOLD, .2)]), "metal", 4, .24)
    t.star(0, 82, 11, c.grad(gold(GOLD)), "metal", 4, .3, 45)
    t.jewel(0, 82, 4.6, VIOLET, GOLD)
    # The skirt: dusk above, night at the hem, the moon's phases round it.
    t.rect(-262, 208, 524, 160, sky(c, [light(VIOLET, .12), VIOLET, PLUM, INK], stops=[0, .25, .6, 1]))
    for k in range(-13, 14):
        x = k * 20
        t.shade("M%g 214L%g 350" % (x * .94, x), "#0c0814", .26, w=5, soft="soft2")
        t.shade("M%g 214L%g 340" % (x * .94 + 9, x + 9), LILAC, .24, w=4, soft="soft2")
    for s in (0, 1, 2, 3):
        x = -256 + s * 128
        spots = [(x + 12, 246, 3), (x + 34, 262, 4.6), (x + 58, 250, 3), (x + 80, 272, 4), (x + 104, 256, 3)]
        chart(t, spots, [(0, 1), (1, 2), (2, 3), (3, 4)])
    t.path("M-262 300H262V360H-262Z", INK)
    t.trim("M-262 300H262", GOLD, 3.6)
    for k in range(-8, 9):
        x = k * 30
        if k % 2 == 0:
            t.star(x, 319, 9, GOLD, "metal", 4, .26)
        else:
            moon(t, x, 319, 7, c.grad([PALE, GOLD]), 0 if x < 0 else 180)
    t.trim("M-262 338H262", GOLD, 3)
    t.belt(197, 22, PLUM, GOLD, 2.6)
    moon(t, 0, 208, 17, c.grad([PALE, GOLD, dark(GOLD, .2)]), -90, edge=dark(INK, .2))
    t.jewel(0, 203, 6.5, VIOLET, GOLD)
    a = c.arm
    # Full sleeves of lilac silk, a midnight glove with a star on it.
    a.all(sky(c, [light(LILAC, .5), light(LILAC, .3), LILAC]))
    for k in range(-8, 9):
        a.path("M%g 0V140" % (k * 11.5), None, "cloth", mix(LILAC, VIOLET, .3), 1.1, .6)
    a.shade("M-94 0V140M94 0V140", VIOLET, .5, w=34)
    a.path("M-100 -12H100V18C60 22 30 32 0 52C-30 32 -60 22 -100 18Z", sky(c, [light(VIOLET, .12), PLUM]))
    a.trim("M-100 18C-60 22 -30 32 0 52C30 32 60 22 100 18", GOLD, 3)
    a.star(0, 24, 9, GOLD, "metal", 4, .28)
    cuff = "M-100 138C-54 136 -24 122 0 98C24 122 54 136 100 138"
    a.shade(cuff, w=9, opacity=.35)
    a.path(cuff + "V300H-100Z", sky(c, [light(NIGHT, .12), NIGHT, INK]))
    a.shade("M-94 138V286M94 138V286", w=30, opacity=.35)
    a.trim(cuff, GOLD, 3.2)
    chart(a, [(0, 132, 4.4), (16, 152, 3), (-4, 170, 3.6), (14, 190, 3), (0, 208, 4)], [(0, 1), (1, 2), (2, 3), (3, 4)])
    a.trim("M-100 228H100", GOLD, 2.4)
    l = c.leg
    l.all(sky(c, [light(LILAC, .2), LILAC, mix(LILAC, VIOLET, .4)]))
    l.shade("M-126 0V120M126 0V120", VIOLET, .5, w=40)
    boots(c, 98, NIGHT, True)


def suit(c, girl):
    (woman if girl else man)(c)
