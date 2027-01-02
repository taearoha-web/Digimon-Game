"""The gunslinger: an ace of the frontier. Charcoal navy, lemon yellow and gunsteel.
He wears a fitted duster lined in lemon over a steel waistcoat, she a cropped riding coat
over a laced bodice and a short pleated skirt."""
from cloth import *

NAVY, NIGHT, LEMON, STEEL, PALE = "#262e40", "#141926", "#ffd61f", "#8a94a6", "#dfe5ee"
COAT = "#2b3650"     # the duster in daylight
HIDE = "#171b27"     # belts, holsters, gloves
VEST = "#66738c"
SLATE = "#515d74"    # trousers
BOOT = "#20283a"


def round_(r, x, y, turn, s=1.0, mat="metal"):
    """A cartridge in its loop, lying across the strap."""
    with r.at(x, y, turn, s):
        r.path("M-3.6 10V-5C-3.6 -9 -1.6 -12 0 -13C1.6 -12 3.6 -9 3.6 -5V10Z", "#0b0e16")
        r.path("M-2.8 9.4V-4H2.8V9.4Z", r.c.grad([dark(LEMON, .35), light(LEMON, .35), LEMON, dark(LEMON, .45)], "h"), mat)
        r.path("M-2.8 -4.4C-2.8 -8.4 -1.4 -11.4 0 -12.2C1.4 -11.4 2.8 -8.4 2.8 -4.4Z", r.c.grad([STEEL, PALE, dark(STEEL, .3)], "h"), mat)
        r.rect(-3.9, 1, 7.8, 4.6, light(HIDE, .12))


def strap(r, pts, w, step, skip=()):
    """A bandolier along a polyline: dark leather stitched at its edges, a cartridge every step."""
    d = "M" + "L".join("%g %g" % p for p in pts)
    r.shade(d, w=w + 9, opacity=.5)
    r.path(d, None, "cloth", "#090b12", w + 3)
    r.path(d, None, "cloth", HIDE, w)
    r.path(d, None, "cloth", light(HIDE, .14), w * .8)
    r.path(d, None, "cloth", light(HIDE, .05), w * .66)
    far = 0.0
    for a, b in zip(pts, pts[1:]):
        long = math.dist(a, b)
        turn = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        k = -far % step
        while k < long:
            x, y = a[0] + (b[0] - a[0]) * k / long, a[1] + (b[1] - a[1]) * k / long
            if not any(math.dist((x, y), s[:2]) < s[2] for s in skip):
                round_(r, x, y, turn, w / 24.0)
            k += step
        far += long


def star(r, x, y, size, metal=STEEL, heart=LEMON):
    """The ace's badge: five points in a ring."""
    r.dot(x, y, size + 2.2, dark(metal, .75))
    r.dot(x, y, size, r.c.grad([light(metal, .6), metal, dark(metal, .4)]))
    r.dot(x, y, size * .78, dark(NAVY, .35), "cloth")
    r.star(x, y, size * .8, r.c.grad([light(heart, .5), heart, dark(heart, .2)]), "metal", 5, .42)


def scroll(r, x, y, size, turn, flip=False, color=LEMON, w=2.6):
    """Saddler's scrollwork: two curls off one stem, a leaf between them."""
    def curl(sx, k, turns):
        pts = []
        for i in range(25):
            u = i / 24
            a = math.pi * (1 - 2 * turns * u)
            q = k * (1 - .8 * u)
            pts.append("%.2f %.2f" % (sx * (k + math.cos(a) * q), -math.sin(a) * q - 26))
        return "M0 0C0 -10 0 -18 " + "L".join(pts)
    with r.at(x, y, turn, size / 60.0, flip):
        for d in (curl(1, 15, 1.05), "M0 -6C-6 -14 -14 -16 -20 -10C-24 -4 -18 2 -13 -2", "M0 -26C-2 -42 -12 -50 -20 -46C-27 -42 -22 -33 -16 -37"):
            r.path(d, None, "cloth", dark(color, .6), (w + 2) * 60.0 / size)
            r.path(d, None, "metal", color, w * 60.0 / size)
        r.path("M0 -30C-5 -42 -1 -54 8 -62C9 -50 8 -40 0 -30Z", color, "metal")


def man(c):
    t = c.trunk
    t.all(c.grad([light(COAT, .07), COAT, dark(COAT, .18)]))
    # The waistcoat, steel grey, in the coat's opening; its buttons and watch chain.
    t.path("M-46 -12L-34 110L-34 208H34L34 110L46 -12Z", c.grad([light(VEST, .12), VEST, dark(VEST, .25)]))
    for x in (-24, -12, 12, 24):
        t.path("M%g 20V208" % x, None, "cloth", dark(VEST, .16), 1.3)
    t.path("M0 60V208", None, "cloth", dark(VEST, .5), 1.6)
    for y in (92, 116, 140, 164):
        t.dot(0, y, 4.2, dark(STEEL, .6))
        t.dot(0, y, 3.2, c.grad([PALE, STEEL]))
    t.path("M0 142C10 158 24 158 31 148", None, "metal", LEMON, 2.2)
    with t.both():
        t.shade("M40 20L34 120L36 208", w=12, opacity=.55, soft="soft2")
    # The kerchief: lemon, knotted in front, its point over the waistcoat.
    t.shade("M-50 6L0 84L50 6Z", opacity=.5)
    t.path("M-60 -12H60C56 18 30 50 0 78C-30 50 -56 18 -60 -12Z", c.grad([light(LEMON, .25), LEMON, mix(LEMON, "#c98a00", .35)]))
    with t.both():
        t.path("M52 -4C40 14 22 32 2 44M40 24C28 36 14 50 2 58", None, "cloth", mix(LEMON, "#a56d00", .45), 2.2)
        t.path("M50 2C40 20 22 38 2 50", None, "cloth", light(LEMON, .55), 1.5)
        t.path("M57 -2C50 24 28 50 0 72", None, "cloth", NAVY, 1.8)
    with t.both():
        t.shade("M128 0V356", w=40, opacity=.34)
        # The fronts folded back: lemon satin, quilted in its own gold.
        t.shade("M50 -12L90 -12L96 50L74 62L36 148Z", opacity=.5)
        t.path("M50 -12L88 -12L94 46L72 60L34 150L30 112Z", c.grad([light(LEMON, .22), LEMON, mix(LEMON, "#d89a00", .5)], "d"))
        for k in range(5):
            t.path("M%g %gL%g %g" % (52 - k * 2, 2 + k * 22, 90 - k * 9, 26 + k * 20), None, "cloth", mix(LEMON, "#c48a00", .4), 1.1)
        t.path("M88 -12L94 46L72 60L34 150L34 208", None, "cloth", dark(NAVY, .6), 5.4)
        t.trim("M88 -12L94 46L72 60L34 150L34 208", STEEL, 2.6)
        # A western yoke, its piping, its arrow; the seams that fit it.
        t.seam("M66 90C80 130 76 170 78 206", light(COAT, .35))
        t.seam("M196 84C186 120 190 170 188 206", light(COAT, .35))
    # The back: a storm flap with a point, over a pleat.
    flap = "M-260 92L-212 72C-190 84 -170 84 -146 74M260 92L212 72C190 84 170 84 146 74"
    t.shade("M-256 96L-212 78C-190 90 -170 90 -146 80M256 96L212 78C190 90 170 90 146 80", w=8, opacity=.55)
    t.path(flap, None, "cloth", dark(LEMON, .55), 4.6)
    t.path(flap, None, "cloth", LEMON, 2.8)
    t.path("M256 96V210M-256 96V210", None, "cloth", dark(COAT, .45), 2.4)
    for s in (1, -1):
        scroll(t, s * 250, 84, 52, -s * 8, s > 0, mix(LEMON, COAT, .08))
    # The standing collar, lemon at its lip.
    t.path("M-260 -12H-60L-52 20C-110 36 -180 30 -260 26Z M260 -12H60L52 20C110 36 180 30 260 26Z", c.grad([dark(COAT, .1), light(COAT, .08)]))
    with t.both():
        t.path("M52 20C110 36 180 30 260 26", None, "cloth", dark(COAT, .55), 3)
        t.path("M52 17C110 33 180 27 260 23", None, "cloth", LEMON, 2.2)
    # The bandolier: over his left shoulder, down to the right hip, and round the back.
    strap(t, [(104, -14), (60, 40), (-40, 138), (-96, 188), (-130, 214)], 24, 11.5)
    strap(t, [(150, -14), (190, 36), (256, 104), (262, 110)], 24, 11.5)
    strap(t, [(-262, 104), (-256, 110), (-190, 176), (-150, 214)], 24, 11.5)
    star(t, 27, 73, 11)
    # The skirts: open in front on the trousers, a line of the lining down each edge.
    t.path("M-34 208L-58 360H58L34 208Z", c.grad([NIGHT, dark(NIGHT, .25)]))
    with t.both():
        t.path("M34 208L44 208L74 360H58Z", c.grad([LEMON, mix(LEMON, "#d89a00", .45)]))
        t.trim("M44 208L72 352", STEEL, 2.4)
        t.path("M64 320C110 326 190 326 260 322", None, "cloth", dark(LEMON, .5), 4.4)
        t.path("M64 320C110 326 190 326 260 322", None, "cloth", LEMON, 2.6)
        scroll(t, 84, 318, 62, 6)
        t.shade("M128 226V340", w=16, opacity=.3)
    # The gun belt, its great buckle; rounds over the hips.
    t.belt(194, 28, HIDE)
    t.path("M-260 196H260M-260 220H260", None, "metal", STEEL, 2)
    for s in (1, -1):
        for k in range(7):
            round_(t, s * (64 + k * 11), 208, 0, .9)
        for x in (160, 184, 208, 232):
            t.dot(s * x, 208, 3, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1)
    t.rect(-24, 190, 48, 36, dark(STEEL, .75), "metal", 9)
    t.rect(-22, 192, 44, 32, c.grad([PALE, STEEL, dark(STEEL, .35), STEEL]), "metal", 8)
    t.rect(-17, 196.5, 34, 23, dark(NAVY, .3), "cloth", 5)
    t.star(0, 209, 12.5, c.grad([light(LEMON, .5), LEMON, dark(LEMON, .2)]), "metal", 5, .42)
    a = c.arm
    a.all(c.grad([light(COAT, .1), COAT, dark(COAT, .15)]))
    a.shade("M-94 0V286M94 0V286", w=42, opacity=.4)
    # A strap on the shoulder, a seam in lemon, a folded cuff.
    a.path("M-26 -12L-20 40L0 52L20 40L26 -12Z", dark(COAT, .25))
    a.path("M-26 -12L-20 40L0 52L20 40L26 -12", None, "cloth", LEMON, 2.4)
    a.dot(0, 38, 4.6, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1)
    a.seam("M0 62V138", light(COAT, .35))
    a.shade("M-100 176H100", w=8, opacity=.5)
    a.path("M-100 148L0 138L100 148V174H-100Z", c.grad([light(LEMON, .2), LEMON, mix(LEMON, "#d89a00", .4)]))
    a.trim("M-100 148L0 138L100 148", STEEL, 2.6)
    for y in (152, 163):
        a.dot(0, y, 3.6, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1)
    gloves(c, 174)
    l = c.leg
    l.all(c.grad([light(SLATE, .04), SLATE, dark(SLATE, .2)]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.4)
    l.path("M0 14V134", None, "cloth", dark(SLATE, .3), 1.6)
    l.path("M0 14V134", None, "cloth", light(SLATE, .12), .8)
    holster(c, 62)
    boots(c, 138, 44, True)


def gloves(c, top):
    """Gauntlet gloves: black leather, a steel plate over the back of the hand."""
    a = c.arm
    a.rect(-100, top, 200, 130, c.grad([light(HIDE, .1), HIDE, dark(HIDE, .2)]))
    a.trim("M-100 %gH100" % (top + 1), STEEL, 2.6)
    a.path("M-22 %gL22 %gL16 236L0 246L-16 236Z" % (top + 8, top + 8), c.grad([PALE, STEEL, dark(STEEL, .35)]), "metal", dark(STEEL, .7), 1.6)
    a.path("M0 %gV240" % (top + 10), None, "metal", dark(STEEL, .45), 1.4)
    for s in (-1, 1):
        a.path("M%g %gL%g 234" % (s * 14, top + 12, s * 10), None, "metal", LEMON, 1.6)
    a.seam("M-34 %gV280M34 %gV280" % (top + 10, top + 10), light(HIDE, .35))


def holster(c, y):
    """The tie round the thigh and the holster on its outer side (under the one that stands on it)."""
    l = c.leg
    l.shade("M-130 %gH130" % (y + 9), w=14, opacity=.5)
    l.rect(-130, y, 260, 15, c.grad([light(HIDE, .18), HIDE]))
    l.path("M-130 %gH130M-130 %gH130" % (y + 1.4, y + 13.6), None, "cloth", light(HIDE, .32), 1)
    l.rect(-12, y - 2.5, 24, 20, c.grad([PALE, STEEL, dark(STEEL, .3)]), "metal", 4)
    l.rect(-7, y + 2.5, 14, 10, HIDE, "cloth", 2)
    d = "M36 %gC50 %g 76 %g 90 %gL84 %gC80 %g 72 %g 63 %gC54 %g 46 %g 42 %gZ" % (y - 18, y - 24, y - 24, y - 18, y + 40, y + 54, y + 60, y + 60, y + 60, y + 54, y + 40)
    l.shade(d, w=8, opacity=.6)
    l.path(d, c.grad([light(BOOT, .16), BOOT, dark(BOOT, .25)]))
    l.path(d, None, "cloth", dark(LEMON, .55), 4)
    l.path(d, None, "cloth", LEMON, 2.4)
    star(l, 63, y + 6, 10)


def boots(c, top, dip, plate):
    """Riding boots: a scalloped shaft piped in lemon, a steel shin for him and straps for
    her, a steel toe, the spur's strap."""
    l = c.leg
    l.shade("M-130 %gH130" % (top - 2), w=9, opacity=.55)
    l.path("M-130 %gC-100 %g -80 %g -63 %gC-40 %g -18 %g 0 %gC18 %g 40 %g 63 %gC80 %g 100 %g 130 %gV300H-130Z" % (top + 8, top + 8, top - 4, top - 4, top - 4, top + dip * .5, top + dip * .5, top + dip * .5, top - 4, top - 4, top - 4, top + 8, top + 8), c.grad([light(BOOT, .14), BOOT, dark(BOOT, .25)]))
    lip = "M-130 %gC-100 %g -80 %g -63 %gC-40 %g -18 %g 0 %gC18 %g 40 %g 63 %gC80 %g 100 %g 130 %g" % (top + 8, top + 8, top - 4, top - 4, top - 4, top + dip * .5, top + dip * .5, top + dip * .5, top - 4, top - 4, top - 4, top + 8, top + 8)
    l.path(lip, None, "cloth", dark(LEMON, .55), 5.4)
    l.path(lip, None, "cloth", LEMON, 3.4)
    lip2 = top + dip * .5 + 10
    if plate:
        # A steel shin, its rib and its edge of gold.
        d = "M-30 %gC-18 %g -10 %g 0 %gC10 %g 18 %g 30 %gC32 %g 24 210 0 222C-24 210 -32 %g -30 %gZ" % (lip2 - 8, lip2 - 4, lip2, lip2, lip2, lip2 - 4, lip2 - 8, lip2 + 30, lip2 + 30, lip2 - 8)
        l.shade(d, w=8, opacity=.5)
        l.path(d, c.grad([PALE, STEEL, dark(STEEL, .32)]), "metal", dark(STEEL, .75), 2)
        l.path("M0 %gV218" % lip2, None, "metal", dark(STEEL, .4), 2)
        l.path("M1.6 %gV218" % lip2, None, "metal", light(PALE, .6), 1)
        l.path("M-24 %gC-26 %g -18 204 0 214C18 204 26 %g 24 %g" % (lip2 - 1, lip2 + 30, lip2 + 30, lip2 - 1), None, "metal", LEMON, 2)
    else:
        for y in (lip2 + 6, lip2 + 34):
            l.shade("M-130 %gH130" % (y + 6), w=9, opacity=.45)
            l.rect(-130, y, 260, 9, c.grad([light(BOOT, .28), light(BOOT, .1)]))
            l.rect(-9, y - 2, 18, 13, c.grad([PALE, STEEL, dark(STEEL, .3)]), "metal", 3)
            l.rect(-5, y + 1.5, 10, 6, BOOT, "cloth", 1.5)
    for s in (1, -1):
        l.path("M%g %gV214" % (s * 63, top + 2), None, "cloth", dark(LEMON, .4), 2)
    # The spur's strap and the steel toe.
    l.rect(-130, 217, 260, 11, c.grad([light(HIDE, .25), light(HIDE, .08)]))
    l.path("M-130 217H130M-130 228H130", None, "metal", STEEL, 1.8)
    l.dot(0, 222.5, 6.5, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1.2)
    l.path("M-34 300C-34 258 -18 250 0 250C18 250 34 258 34 300Z", c.grad([PALE, STEEL, dark(STEEL, .4)]), "metal", dark(STEEL, .7), 1.6)
    l.rect(-130, 273, 260, 20, "#0c0e15")


def woman(c):
    t = c.trunk
    # A pale blouse closed at the throat.
    t.all(c.grad([mix(PALE, STEEL, .85), mix(PALE, STEEL, .7)]))
    for x in range(-40, 41, 10):
        t.path("M%g 0V100" % x, None, "cloth", dark(STEEL, .12), 1.3)
    # The bodice: navy, boned, laced in lemon, to a point under the belt.
    top = "M-260 70H-128C-96 80 -70 66 -52 74C-30 84 -14 88 0 98C14 88 30 84 52 74C70 66 96 80 128 70H260"
    t.shade(top, w=12, opacity=.45)
    t.path(top + "V214H-260Z", c.grad([light(VEST, .1), VEST, dark(VEST, .35)]))
    with t.both():
        for x0, x1 in ((34, 22), (56, 40), (80, 62)):
            t.path("M%g 84C%g 120 %g 170 %g 208" % (x0, x0 + 4, x1, x1), None, "cloth", dark(VEST, .4), 2)
            t.path("M%g 84C%g 120 %g 170 %g 208" % (x0 + 2, x0 + 6, x1 + 2, x1 + 2), None, "cloth", light(VEST, .25), .9)
    t.path("M-15 88L0 98L15 88L11 208H-11Z", dark(NAVY, .3))
    for y in range(106, 196, 15):
        t.path("M-12 %gL12 %gM12 %gL-12 %g" % (y, y + 10, y, y + 10), None, "cloth", LEMON, 2.4)
    t.trim(top, STEEL, 3)
    # Her riding coat, cropped over the ribs and cut away, lined in lemon.
    coat = "M58 -14C66 30 74 60 88 92C100 124 116 142 134 150C180 166 220 168 260 168V-14Z"
    with t.both():
        t.shade("M58 -14C66 30 74 60 88 92C100 124 116 142 134 150C180 166 220 168 260 168", w=16, opacity=.5)
        t.path(coat, c.grad([light(COAT, .1), COAT, dark(COAT, .12)]))
        t.shade("M128 0V160", w=36, opacity=.3)
        t.path("M40 -14L74 -14C84 16 92 36 96 54L80 62C86 78 92 90 100 104C84 88 72 62 66 40Z", c.grad([light(LEMON, .22), LEMON, mix(LEMON, "#d89a00", .5)], "d"))
        t.path("M74 -14C84 16 92 36 96 54L80 62C90 92 106 128 134 148C180 164 220 166 260 166", None, "cloth", dark(NAVY, .6), 5)
        t.trim("M74 -14C84 16 92 36 96 54L80 62C90 92 106 128 134 148C180 164 220 166 260 166", LEMON, 2.8)
        for k, (x, y) in enumerate(((104, 92), (112, 112), (126, 130))):
            t.dot(x + 6, y - 6, 3.8, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1)
        t.seam("M196 20C188 70 190 120 186 160", light(COAT, .35))
    # Her back: two scrolls meeting over the seam.
    t.path("M256 20V166M-256 20V166", None, "cloth", dark(COAT, .45), 2.2)
    for s in (1, -1):
        scroll(t, s * 250, 150, 78, -s * 6, s > 0)
        scroll(t, s * 250, 78, 50, -s * 14, s > 0, mix(LEMON, COAT, .1))
    # The kerchief, tied at her throat.
    t.shade("M-56 4L0 66L56 4Z", opacity=.4)
    # (Lemon in front only: behind, long hair rests on the collar.)
    t.rect(-260, -14, 520, 26, NAVY)
    t.path("M-60 -12H60V12C44 30 22 50 0 62C-22 50 -44 30 -60 12Z", c.grad([light(LEMON, .25), LEMON, mix(LEMON, "#c98a00", .35)]))
    with t.both():
        t.path("M56 0C40 16 20 30 2 38M46 18C32 30 16 42 2 48", None, "cloth", mix(LEMON, "#a56d00", .45), 2)
        t.path("M62 8C46 28 22 48 0 58", None, "cloth", NAVY, 1.7)
    star(t, 0, 30, 9)
    # The skirt: navy, with a lemon pleat at every turn.
    t.rect(-260, 208, 520, 160, c.grad([light(COAT, .08), COAT, dark(COAT, .25)]))
    n = 12
    for k in range(n + 1):
        x = -256 + k * 512 / n
        t.path("M%g 214L%g 336H%gZ" % (x, x - 8, x + 8), c.grad([mix(LEMON, "#c98a00", .5), LEMON]))
        t.path("M%g 214L%g 336" % (x, x - 8), None, "cloth", dark(COAT, .6), 2)
        t.path("M%g 214L%g 336" % (x + 1, x + 8), None, "cloth", light(COAT, .2), 1)
    t.path("M-260 322H260", None, "cloth", dark(NAVY, .5), 5)
    t.trim("M-260 322H260", STEEL, 2.6)
    # Her gun belt, slung low to one side.
    t.belt(196, 16, HIDE)
    t.path("M-260 197H260M-260 212H260", None, "metal", STEEL, 1.6)
    strap(t, [(-262, 216), (-150, 232), (-60, 240), (40, 226), (140, 212), (262, 216)], 20, 11, [(0, 232, 24)])
    star(t, 0, 232, 15)
    a = c.arm
    a.all("#f2bd9c", "skin")
    a.rect(-100, -12, 200, 82, c.grad([light(COAT, .12), COAT, dark(COAT, .1)]))
    a.shade("M-94 0V84M94 0V84", w=34, opacity=.34)
    a.shade("M-100 90H100", w=7, opacity=.4)
    a.path("M-100 66L0 57L100 66V86H-100Z", c.grad([light(LEMON, .2), LEMON, mix(LEMON, "#d89a00", .4)]))
    a.trim("M-100 66L0 57L100 66", STEEL, 2.4)
    a.dot(0, 71, 4, c.grad([PALE, STEEL]), "metal", dark(STEEL, .7), 1)
    gloves(c, 128)
    a.path("M-100 128L-50 138L0 122L50 138L100 128V140L50 150L0 134L-50 150L-100 140Z", c.grad([light(LEMON, .2), LEMON]))
    l = c.leg
    l.all(c.grad([mix(PALE, STEEL, .55), mix(PALE, STEEL, .8)]))
    l.shade("M-126 0V286M126 0V286", w=40, opacity=.34)
    holster(c, 52)
    boots(c, 102, 52, False)


def suit(c, girl):
    (woman if girl else man)(c)
