"""The summoner: lord and lady of the naga. Deep teal, black pearl and silver-aqua.
He wears his scales under a long fitted vest of black pearl; she a gown of scales with fins
for its hem, a silver naga lying across it from her hip to her shoulder."""
from cloth import *

TEAL, DEEP, BLACK, AQUA, FOAM, SILVER = "#0e7a73", "#0a4a4c", "#12272e", "#7ff0d8", "#d6fbf2", "#a9dcd6"
PEARL, GEM = "#2f525c", "#2cc9b6"


def silk(c, way="v"):
    """Black pearl: near black, a sheen of sea-green running through it."""
    return c.grad([mix(BLACK, PEARL, .85), BLACK, mix(BLACK, PEARL, .55), dark(BLACK, .25)], way, [0, .3, .62, 1])


def scales(c, size, base=TEAL, rim=None, shine=None):
    return c.scales(size, base, rim or dark(base, .5), shine or mix(base, AQUA, .28))


def fin(r, x, y, wide, long, root, tip, ribs=5, turn=0, edge=AQUA, lobes=True):
    """A fin spread downward from (x, y): webs hung between its ribs, each rib a little past them."""
    c = r.c
    ends = []
    for k in range(ribs):
        u = k / (ribs - 1) * 2 - 1
        ends.append((u * wide * .5, long * (1 - .2 * u * u)))
    d = "M%g 0" % (-wide * .14)
    d += "L%g %g" % ends[0]
    for (a, b), (p, q) in zip(ends, ends[1:]):
        d += "Q%g %g %g %g" % ((a + p) / 2, (b + q) / 2 - (long * .12 if lobes else 0), p, q)
    d += "L%g 0Z" % (wide * .14)
    with r.at(x, y, turn):
        r.path(d, c.grad([root, mix(root, tip, .4), tip], "v", [0, .5, 1]), "cloth", dark(root, .45), 1.6)
        for k, (a, b) in enumerate(ends):
            r.path("M%g 2L%g %g" % (wide * .1 * (k / (ribs - 1) * 2 - 1), a, b), None, "metal", edge, 1.5)
        cut = d[d.index("L"):d.rindex("L")]
        r.path("M" + cut[1:], None, "metal", edge, 2.0)


def man(c):
    t = c.trunk
    t.all(scales(c, 21, mix(TEAL, AQUA, .1)))
    t.path("M-60 -12H60V220H-60Z", c.grad([mix(TEAL, AQUA, .5), TEAL, DEEP]), None, opacity=.35)
    t.shade("M0 -10V210", "#bff7ea", .22, w=26)
    with t.both():
        t.shade("M40 20L30 210", w=26, opacity=.5)
    # The breastbone: a row of broad belly plates, silver on their lips.
    for k in range(9):
        y, w = 42 + k * 19, 15 - k * .55
        t.path("M%g %gH%gL%g %gQ0 %g %g %gZ" % (-w, y, w, w * .86, y + 15, y + 24, -w * .86, y + 15), c.grad([DEEP, mix(TEAL, AQUA, .42)]), "metal", dark(DEEP, .4), 1.2)
        t.path("M%g %gQ0 %g %g %g" % (-w * .86, y + 15, y + 24, w * .86, y + 15), None, "metal", SILVER, 1.5)
    # The vest, cut close, open from the collar to the hem.
    with t.both():
        vest = "M62 -12C54 30 42 70 38 110C36 150 34 190 36 214L58 360H262V-12Z"
        t.path(vest, silk(c, "h"))
        t.shade("M128 20V356", w=44, opacity=.42)
        t.shade("M84 10C76 90 74 150 82 210", "#5fa7ab", .34, w=9)
        t.path("M92 62C98 110 96 160 90 206", None, "cloth", dark(BLACK, .5), 1.6)
        t.seam("M95 62C101 110 99 160 93 206", mix(BLACK, AQUA, .4), .9)
        t.trim("M62 -12C54 30 42 70 38 110C36 150 34 190 36 214L58 360", SILVER, 3.6)
        # Waves of flame up the vest's fronts.
        for k, (x, y, z, a, f) in enumerate(((56, 196, 54, 8, False), (70, 176, 40, 26, False), (52, 158, 34, -8, True))):
            t.flame(x, y, z, c.grad([FOAM, SILVER, TEAL]), "metal", a, f, dark(DEEP, .5), .8)
        # Clasps across the opening: a bar of silver from pearl to pearl.
    for y in (92, 130, 168):
        t.path("M-40 %gQ0 %g 40 %g" % (y, y + 9, y), None, "cloth", dark(BLACK, .4), 6.4)
        t.trim("M-40 %gQ0 %g 40 %g" % (y, y + 9, y), SILVER, 2.6)
        for s in (-1, 1):
            t.dot(s * 40, y, 4.6, c.grad([FOAM, SILVER, dark(TEAL, .2)]), "metal", dark(BLACK, .5), 1)
        t.jewel(0, y + 4.5, 4, GEM, SILVER, 5)
    # The collar.
    t.path("M-262 -12H-50L-36 20C-92 34 -180 30 -262 26Z M262 -12H50L36 20C92 34 180 30 262 26Z", silk(c))
    with t.both():
        t.trim("M50 -12L36 20C92 34 180 30 262 26", SILVER, 3)
    # A yoke of scales over the shoulders, drawn to a point between the blades.
    with t.both():
        yoke = "M104 14C132 64 176 92 262 128V-12H104Z"
        t.path(yoke, scales(c, 21, mix(TEAL, AQUA, .14)))
        t.shade("M104 14C132 64 176 92 262 128", w=14, opacity=.45)
        t.trim("M104 14C132 64 176 92 262 128", SILVER, 3.4)
        t.path("M200 108C204 140 210 176 212 206", None, "cloth", dark(BLACK, .5), 1.6)
        t.flame(232, 196, 62, c.grad([FOAM, SILVER, TEAL]), "metal", 10, False, dark(DEEP, .5), .8)
        t.flame(214, 190, 42, c.grad([FOAM, SILVER, TEAL]), "metal", -24, True, dark(DEEP, .5), .8)
    # The hem: two rows of scales under a silver line.
    with t.both():
        t.path("M50 306L58 360H262V306Z", scales(c, 17, mix(TEAL, DEEP, .3)))
        t.shade("M50 306H262", w=8, opacity=.5)
        t.trim("M50 306H262", SILVER, 3.2)
        t.trim("M58 340H262", SILVER, 2.6)
    t.belt(192, 30, dark(BLACK, .1), SILVER, 2.8)
    t.path("M-262 207H262", None, "metal", TEAL, 9)
    t.path("M-262 207H262", None, "metal", mix(TEAL, AQUA, .5), 2)
    for x in range(-240, 256, 32):
        if abs(x) > 24:
            t.dot(x, 207, 3.6, c.grad([FOAM, SILVER, dark(TEAL, .3)]), "metal", dark(BLACK, .4), 1)
    a = c.arm
    a.all(scales(c, 19, mix(TEAL, AQUA, .14)))
    a.shade("M-94 0V286M94 0V286", w=46, opacity=.5)
    a.shade("M0 0V130", "#bff7ea", .2, w=22)
    # A cap of black pearl on the shoulder's point.
    a.path("M-100 -12H100V28C66 30 40 44 0 64C-40 44 -66 30 -100 28Z", silk(c))
    a.trim("M-100 28C-66 30 -40 44 0 64C40 44 66 30 100 28", SILVER, 3.4)
    a.flame(0, 52, 36, c.grad([FOAM, SILVER, TEAL]), "metal", 0)
    # The bracer: black pearl, a fin laid along it.
    a.rect(-100, 126, 200, 114, silk(c, "h"))
    a.shade("M-100 122H100", w=8, opacity=.5)
    a.shade("M-94 130V240M94 130V240", w=30, opacity=.5)
    a.trim("M-100 129H100", SILVER, 4)
    a.trim("M-100 140H100", TEAL, 2.4)
    fin(a, 0, 144, 74, 78, DEEP, mix(TEAL, AQUA, .6), 5, edge=SILVER)
    a.jewel(0, 148, 6.5, GEM, SILVER, 8)
    a.trim("M-100 236H100", SILVER, 3.6)
    a.rect(-100, 240, 200, 60, silk(c))
    a.path("M-34 242L0 272L34 242Z", scales(c, 11))
    a.trim("M-34 242L0 272L34 242", SILVER, 2)
    l = c.leg
    l.all(c.grad([mix(DEEP, TEAL, .2), DEEP, mix(BLACK, DEEP, .6)]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.4)
    l.shade("M0 0V130", "#5fa7ab", .22, w=20)
    l.path("M44 -12C52 40 56 90 54 140H74C76 90 80 40 84 -12Z", scales(c, 13))
    l.trim("M44 -12C52 40 56 90 54 140", SILVER, 2.4)
    l.trim("M84 -12C80 40 76 90 74 140", SILVER, 2.4)
    boots(c, 128)


def boots(c, top):
    l = c.leg
    l.rect(-130, top, 260, 170, scales(c, 15, mix(TEAL, DEEP, .25)))
    l.shade("M-130 %gH130" % (top - 2), w=8, opacity=.5)
    l.shade("M-126 %gV286M126 %gV286" % (top, top), w=36, opacity=.45)
    # Black pearl over the foot, its edge running up the shin to a point.
    l.path("M-130 236C-70 232 -34 214 0 178C34 214 70 232 130 236V300H-130Z", silk(c))
    l.trim("M-130 236C-70 232 -34 214 0 178C34 214 70 232 130 236", SILVER, 3)
    # The cuff: fins folded down all round it.
    l.path("M-130 %gH130V%gH-130Z" % (top, top + 14), silk(c))
    for k in range(6):
        fin(l, -105 + k * 42, top + 10, 50, 34 if k % 2 else 30, DEEP, mix(TEAL, AQUA, .5), 4, edge=SILVER)
    l.trim("M-130 %gH130" % top, SILVER, 3.4)
    l.trim("M-130 %gH130" % (top + 12), SILVER, 3)
    l.jewel(0, top + 8, 7.5, GEM, SILVER, 9)
    l.path("M-30 268C-20 244 20 244 30 268V290H-30Z", silk(c))
    l.trim("M-30 268C-20 244 20 244 30 268", SILVER, 2.6)
    l.rect(-130, 274, 260, 20, dark(BLACK, .35))
    l.trim("M-130 273H130", SILVER, 2)


def her_boots(c, top):
    """Tall and close, of black pearl, a crown of small fins standing at the top."""
    l = c.leg
    l.rect(-130, top, 260, 200, silk(c))
    l.shade("M-130 %gH130" % (top - 2), w=8, opacity=.5)
    l.shade("M-126 %gV286M126 %gV286" % (top, top), w=36, opacity=.45)
    l.shade("M16 %gV230" % (top + 20), "#7fc4c4", .4, w=10)
    for k in range(7):
        fin(l, -126 + k * 42, top + 20, 50, 42 if k == 3 else 32, DEEP, mix(AQUA, FOAM, .25), 5, 180, edge=SILVER)
    l.path("M-130 %gH130V%gH-130Z" % (top + 14, top + 26), silk(c))
    l.trim("M-130 %gH130" % (top + 14), SILVER, 3)
    l.trim("M-130 %gH130" % (top + 26), SILVER, 2.4)
    l.jewel(0, top + 20, 7, GEM, SILVER, 9)
    # A wave of silver down the shin, and scales over the toe.
    l.path("M0 %gC11 %g 9 196 0 232C-9 196 -11 %g 0 %gZ" % (top + 32, top + 60, top + 60, top + 32), c.grad([FOAM, SILVER, TEAL]), "metal", dark(DEEP, .4), 1.2)
    l.path("M-130 252C-60 250 -30 244 0 226C30 244 60 250 130 252V300H-130Z", scales(c, 12, mix(TEAL, AQUA, .1)))
    l.trim("M-130 252C-60 250 -30 244 0 226C30 244 60 250 130 252", SILVER, 2.8)
    l.rect(-130, 274, 260, 20, dark(BLACK, .35))
    l.trim("M-130 273H130", SILVER, 2)


def woman(c):
    t = c.trunk
    t.all(scales(c, 18, mix(TEAL, AQUA, .12)))
    t.shade("M0 20V200", "#d6fbf2", .3, w=40)
    with t.both():
        t.shade("M128 30V215", w=46, opacity=.5)
        # Panels of black pearl that draw the waist in.
        t.path("M78 60C66 100 50 150 46 214H150C140 150 140 110 146 60C124 76 98 74 78 60Z", silk(c, "h"))
        t.trim("M150 214C140 150 140 110 146 60C124 76 98 74 78 60C66 100 50 150 46 214", SILVER, 2.8)
    # The high collar, a drop of light at the throat.
    t.path("M-262 -12H262V24C180 30 60 34 0 52C-60 34 -180 30 -262 24Z", silk(c))
    t.trim("M-262 24C-180 30 -60 34 0 52C60 34 180 30 262 24", SILVER, 3.2)
    for k in range(-16, 17):
        x = k * 16
        y = 24 + 28 * max(0, 1 - abs(x) / 150) ** 1.5
        t.dot(x, y + 11, 3, c.grad(["#ffffff", FOAM, mix(SILVER, TEAL, .4)]), "metal")
    t.jewel(0, 46, 7.5, GEM, SILVER, 11)
    # The skirt: fins over fins, paler to the hem.
    t.rect(-262, 208, 524, 170, silk(c))
    for row, (y, n, long, tip) in enumerate(((232, 9, 112, mix(AQUA, FOAM, .3)), (222, 8, 82, mix(TEAL, AQUA, .55)), (212, 9, 54, mix(TEAL, AQUA, .15)))):
        step = 512 / n
        for k in range(n + 1):
            fin(t, -256 + (k + (.5 if row % 2 else 0)) * step, y, step * 1.5, long, DEEP, tip, 5, edge=SILVER if row else FOAM)
    t.belt(196, 22, BLACK, SILVER, 2.4)
    t.path("M-262 207H262", None, "metal", mix(TEAL, AQUA, .5), 2.4)
    for s in (-1, 1):
        t.flame(s * 20, 218, 26, SILVER, "metal", s * 90, s < 0)
    t.jewel(0, 207, 11, GEM, SILVER, 13)
    a = c.arm
    # Sleeves of sea silk, a cap of fins over them, then gloves of scales past the elbow.
    a.all(c.grad([mix(FOAM, AQUA, .35), FOAM, mix(FOAM, AQUA, .5)]))
    for k in range(-8, 9):
        a.path("M%g 0V120" % (k * 11.5), None, "cloth", mix(AQUA, TEAL, .35), 1.1, .55)
    a.shade("M-94 0V120M94 0V120", TEAL, .5, w=34)
    a.path("M-100 -12H100V44H-100Z", silk(c))
    for k in range(5):
        fin(a, -76 + k * 38, 16, 58, 52, DEEP, mix(TEAL, AQUA, .6), 5, edge=SILVER)
    a.trim("M-100 18H100", SILVER, 3)
    a.rect(-100, 104, 200, 200, scales(c, 14, mix(TEAL, AQUA, .1)))
    a.path("M-100 176H100V300H-100Z", c.grad(["#0a4a4c00", DEEP]), None, opacity=.6)
    a.shade("M-94 104V286M94 104V286", w=34, opacity=.45)
    a.path("M-100 104C-76 92 -62 92 -47 104C-32 92 -15 84 0 84C15 84 32 92 47 104C62 92 76 92 100 104V112C76 102 62 102 47 114C32 102 15 94 0 94C-15 94 -32 102 -47 114C-62 102 -76 102 -100 112Z", silk(c))
    a.trim("M-100 104C-76 92 -62 92 -47 104C-32 92 -15 84 0 84C15 84 32 92 47 104C62 92 76 92 100 104", SILVER, 2.6)
    a.path("M0 96C10 130 8 180 0 232C-8 180 -10 130 0 96Z", c.grad([FOAM, SILVER, TEAL]), "metal", dark(DEEP, .4), 1.2)
    a.jewel(0, 110, 5.5, GEM, SILVER, 7)
    a.trim("M-100 236H100", SILVER, 2.6)
    l = c.leg
    l.all(scales(c, 13, mix(TEAL, DEEP, .15)))
    l.path("M-130 -12H130V140H-130Z", c.grad([mix(AQUA, TEAL, .2), TEAL, DEEP]), None, opacity=.5)
    l.shade("M-126 0V140M126 0V140", w=40, opacity=.45)
    l.shade("M0 10V120", "#d6fbf2", .28, w=18)
    her_boots(c, 112)


def suit(c, girl):
    (woman if girl else man)(c)
