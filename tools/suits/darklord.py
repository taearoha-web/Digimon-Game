"""The dark lord: black, blood red and dark iron, thorns and ravens.
He wears a long fitted coat over a blood red waistcoat, she a corset and a gown slit to the hip.
Black is never flat: blue where the light grazes it, a deep red where it turns into shadow."""
from cloth import *

BLACK, BLOOD, IRON = "#1a1620", "#b00e1e", "#8b8590"
COAL, NIGHT, WINE, EMBER = "#0c090f", "#3d4260", "#4a0a16", "#e0283a"
STEEL = "#4e4a56"


def soft(r, lines, color, opacity=.5, w=8, blur="crease"):
    """Folds, and the light along them."""
    if not any("id='crease'" in d for d in r.c.defs):
        # (Measured in the cloth's units: a straight line has no box of its own to blur in.)
        r.c.defs += ["<filter id='%s' filterUnits='userSpaceOnUse' x='-400' y='-100' width='800' height='700'><feGaussianBlur stdDeviation='%g'/></filter>" % q for q in (("crease", 4), ("fine", 1.6), ("wide", 9))]
    for d in lines:
        r.shade(d, color, opacity, w, blur)


def iron(r, d, w=4.0):
    """A border of dark iron: bright enough at its crest to draw the black's outline."""
    r.path(d, None, "cloth", COAL, w + 2.8)
    r.path(d, None, "metal", STEEL, w)
    r.path(d, None, "metal", IRON, w * .6)
    r.path(d, None, "metal", "#d5cfda", w * .2)


def thorns(r, points, color=BLOOD, w=3.0, size=9, every=1, mat="cloth", turn=1):
    """A briar through points (x, y): a smooth stem with thorns to either side by turns."""
    d = "M%g %g" % points[0]
    spots = []
    for i in range(len(points) - 1):
        p0, p1 = points[max(i - 1, 0)], points[i]
        p2, p3 = points[i + 1], points[min(i + 2, len(points) - 1)]
        a = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        b = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += "C%.2f %.2f %.2f %.2f %.2f %.2f" % (*a, *b, *p2)
        for t in ((.25, .75) if every == 1 else (.5,)):
            q = [(1 - t) ** 3 * p1[k] + 3 * (1 - t) ** 2 * t * a[k] + 3 * (1 - t) * t * t * b[k] + t ** 3 * p2[k] for k in (0, 1)]
            v = [3 * (1 - t) ** 2 * (a[k] - p1[k]) + 6 * (1 - t) * t * (b[k] - a[k]) + 3 * t * t * (p2[k] - b[k]) for k in (0, 1)]
            spots.append((q, math.atan2(v[1], v[0])))
    r.path(d, None, "cloth", COAL, w + 2.4)
    for k, (q, ang) in enumerate(spots):
        s = turn * (1 if k % 2 else -1)
        ux, uy = math.cos(ang), math.sin(ang)
        nx, ny = -uy * s, ux * s
        tip = (q[0] + nx * size + ux * size * .75, q[1] + ny * size + uy * size * .75)
        r.path("M%.2f %.2fQ%.2f %.2f %.2f %.2fQ%.2f %.2f %.2f %.2fZ" % (
            q[0] - ux * size * .42, q[1] - uy * size * .42, q[0] + nx * size * .3, q[1] + ny * size * .3, *tip,
            q[0] + nx * size * .25 + ux * size * .5, q[1] + ny * size * .25 + uy * size * .5, q[0] + ux * size * .42, q[1] + uy * size * .42), color, mat, COAL, 1)
    r.path(d, None, mat, color, w)
    r.path(d, None, mat, light(color, .25), w * .35)


def stone(r, x, y, s, ry=None):
    r.jewel(x, y, s, BLOOD, IRON, ry)


def lames(r, top, n, tall, x=100, point=14):
    """Overlapping plates of iron round a limb, each drawn to a point at its middle."""
    for k in range(n - 1, -1, -1):
        y = top + k * tall
        d = "M%g %gH%gV%gC%g %g %g %g 0 %gC%g %g %g %g %g %gZ" % (-x, y, x, y + tall + 3, x * .5, y + tall + 3, x * .22, y + tall + 5, y + tall + point, -x * .22, y + tall + 5, -x * .5, y + tall + 3, -x, y + tall + 3)
        r.shade(d, COAL, .8, 5, "soft2")
        r.path(d, r.c.grad(["#6d6874", STEEL, "#2b2832"]), "metal", COAL, 1.6)
        e = "M%g %gC%g %g %g %g 0 %gC%g %g %g %g %g %g" % (-x, y + tall + 1, -x * .5, y + tall + 1, -x * .22, y + tall + 3, y + tall + point - 2.4, x * .22, y + tall + 3, x * .5, y + tall + 1, x, y + tall + 1)
        r.path(e, None, "metal", "#b9b3c0", 1.6)
        r.path("M0 %gV%g" % (y + 2, y + tall + point - 4), None, "metal", "#918b98", 2)


def man(c):
    t = c.trunk
    t.all(c.grad([mix(BLACK, NIGHT, .18), BLACK, mix(BLACK, WINE, .55)]))
    # The waistcoat: blood red, closed by clasps of iron.
    t.path("M-70 -12H70L44 214L0 250L-44 214Z", c.grad([mix(BLOOD, WINE, .2), BLOOD, WINE]))
    with t.both():
        soft(t, ["M46 30C38 90 38 150 42 214"], COAL, .8, 16)
        soft(t, ["M18 40C22 90 20 150 16 206"], EMBER, .5, 9)
        t.path("M0 60C7 110 7 160 0 214", None, "cloth", WINE, 2)
    for y in (78, 108, 138, 168):
        iron(t, "M-17 %gQ0 %g 17 %g" % (y, y + 9, y), 3.6)
        t.dot(0, y + 5, 4, c.grad(["#d5cfda", IRON, STEEL]), "metal", COAL, 1)
    stone(t, 0, 44, 8, 11)
    # The coat closes over it, its lapels lined in red and edged with iron.
    with t.both():
        coat = "M66 -12C56 40 34 90 36 150C37 176 42 196 46 214C58 260 76 310 84 372H260V-12Z"
        t.shade(coat, COAL, .9, 10, "soft2")
        t.path(coat, c.grad([mix(BLACK, NIGHT, .3), BLACK, mix(BLACK, WINE, .5)]))
        soft(t, ["M128 10V356"], COAL, .8, 40)
        # Where the light grazes the cloth, and where it dies into red.
        soft(t, ["M104 104C98 140 100 172 108 206", "M232 40C226 90 230 150 234 206", "M180 30C172 80 178 140 184 206", "M150 232C154 280 156 320 160 356", "M226 232C230 280 232 320 234 356", "M92 232C100 280 108 320 110 356"], NIGHT, .95, 12)
        soft(t, ["M206 60C202 110 206 160 210 210", "M84 130C76 160 82 190 92 210", "M190 236C194 290 196 320 198 356", "M126 240C130 290 132 320 134 356"], WINE, .8, 10)
        lapel = "M62 -12L104 -12L112 42L86 52L98 70C82 104 58 132 37 152C32 100 52 40 62 -12Z"
        t.path(lapel, c.grad([mix(BLOOD, WINE, .1), mix(BLOOD, WINE, .45), WINE], "h"))
        soft(t, ["M74 24C64 70 54 100 44 128"], EMBER, .45, 7)
        iron(t, "M104 -12L112 42L86 52L98 70C82 104 58 132 37 152", 4)
        iron(t, "M37 150C38 176 42 196 46 214C58 260 76 310 84 372", 4)
        # Thorns climb the open edge and the ribs.
        thorns(t, [(74, 372), (100, 330), (88, 290), (108, 252), (92, 224)][::-1], BLOOD, 3, 10)
        thorns(t, [(114, 206), (126, 174), (112, 146), (130, 114), (124, 80)], BLOOD, 2.8, 9)
    # Behind: a briar down the seams, and a raven of thread between the shoulders.
    with t.both():
        iron(t, "M196 30C184 84 204 150 224 212", 3)
        thorns(t, [(256, 200), (240, 180), (248, 156), (232, 140)], BLOOD, 2.6, 8)
        # Its wing, feather by feather.
        for k, (ang, long) in enumerate(((-62, 62), (-80, 58), (-98, 50), (-116, 40), (-134, 30))):
            with t.at(252, 92 + k * 4, ang):
                t.path("M-5 0C-10 -%g -6 -%g 2 -%gC9 -%g 9 -%g 4 0Z" % (long * .4, long * .75, long, long * .7, long * .35), c.grad([mix(BLOOD, EMBER, .3), BLOOD, WINE]), "cloth", COAL, 1.6)
        t.path("M256 70C248 72 246 80 249 88L246 118L256 140Z", BLOOD, "cloth", COAL, 1.4)
        t.path("M256 222V372", None, "cloth", COAL, 4)
    for s in (1, -1):
        t.dot(256 * s, 74, 8, BLOOD, "cloth", COAL, 1.4)
        stone(t, 256 * s, 104, 6, 8)
    # Hem, collar, belt.
    with t.both():
        iron(t, "M84 348C140 340 200 340 260 348", 4)
    t.rect(-260, -12, 196, 30, c.grad([mix(BLACK, NIGHT, .4), BLACK]))
    t.rect(64, -12, 196, 30, c.grad([mix(BLACK, NIGHT, .4), BLACK]))
    with t.both():
        iron(t, "M68 19C130 26 200 26 260 20", 3)
    t.belt(192, 30, "#241c26", None)
    iron(t, "M-260 192H260", 3)
    iron(t, "M-260 222H260", 3)
    for x in range(-240, 250, 32):
        if abs(x) > 40:
            t.path("M%g 207l7 -8l7 8l-7 8Z" % (x - 7), c.grad(["#b9b3c0", STEEL]), "metal", COAL, 1)
    t.path("M0 180L26 207L0 236L-26 207Z", c.grad(["#a49eaa", STEEL, "#2b2832"]), "metal", COAL, 2)
    t.path("M0 187L19 207L0 228L-19 207Z", None, "metal", "#cfc9d4", 1.5)
    stone(t, 0, 207, 7.5, 10)
    sleeves(c)
    l = c.leg
    l.all(c.grad([BLACK, mix(BLACK, NIGHT, .15), BLACK]))
    soft(l, ["M-126 -10V300M126 -10V300"], COAL, .9, 44)
    soft(l, ["M8 16C2 60 12 90 4 126"], NIGHT, .9, 15)
    soft(l, ["M-34 104C-10 96 10 108 36 100", "M34 20C20 36 6 42 -10 46"], COAL, .8, 6)
    soft(l, ["M-40 60C-34 90 -38 110 -34 128"], WINE, .8, 10)
    thorns(l, [(66, 4), (58, 36), (74, 66), (60, 98), (68, 126)], BLOOD, 2.8, 9)
    boots(c, 128)


def sleeves(c):
    a = c.arm
    a.all(c.grad([mix(BLACK, NIGHT, .3), BLACK, mix(BLACK, WINE, .4)]))
    soft(a, ["M-94 -10V300M94 -10V300"], COAL, .9, 36)
    soft(a, ["M4 20C-2 50 6 80 0 116", "M46 40C40 70 48 90 42 116"], NIGHT, .95, 11)
    soft(a, ["M-32 30C-38 60 -28 90 -36 116"], WINE, .9, 10)
    soft(a, ["M-40 112C-10 102 20 116 46 106", "M-46 90C-20 98 10 86 40 94"], COAL, .8, 5)
    thorns(a, [(22, 6), (32, 34), (18, 62), (30, 92), (20, 116)], BLOOD, 2.8, 9)
    # Gauntlets: plate over plate to the knuckles, iron at the fingers' ends.
    lames(a, 196, 3, 15, 100, 12)
    a.rect(-100, 126, 200, 74, c.grad(["#6d6874", STEEL, "#25222c"]), "metal")
    soft(a, ["M-94 126V200M94 126V200"], COAL, .8, 34)
    soft(a, ["M-20 132V194"], "#a8a2b0", .8, 9)
    a.path("M0 118L30 140L20 196L0 210L-20 196L-30 140Z", c.grad(["#7c7684", STEEL, "#2b2832"]), "metal", COAL, 2)
    a.path("M0 126L23 143L15 192L0 202L-15 192L-23 143Z", None, "metal", "#b9b3c0", 1.5)
    stone(a, 0, 160, 7, 12)
    iron(a, "M-100 126C-60 128 -30 124 0 112C30 124 60 128 100 126", 4.4)
    a.rect(-100, 250, 200, 50, c.grad([STEEL, "#25222c", BLOOD]), "metal")
    for x in range(-90, 100, 15):
        a.path("M%g 252V290" % x, None, "metal", COAL, 2)
        a.path("M%g 252V290" % (x + 6), None, "metal", "#8b8590", 1.6)
    a.path("M-100 264H100", None, "metal", "#a8a2b0", 1.6)


def boots(c, top):
    l = c.leg
    l.rect(-130, top, 260, 170, c.grad([mix(BLACK, NIGHT, .25), "#17131b", COAL]))
    soft(l, ["M-126 %gV300M126 %gV300" % (top, top)], COAL, .9, 40)
    soft(l, ["M34 %gC30 200 36 216 30 230" % (top + 30), "M-34 %gC-30 200 -36 216 -30 230" % (top + 30)], "#565c80", .9, 9)
    # The cuff turns down to a point; under it a greave runs down the shin to the toes.
    l.path("M0 168L24 176L20 210L11 232L0 242L-11 232L-20 210L-24 176Z", c.grad(["#6d6874", STEEL, "#25222c"]), "metal", COAL, 2.4)
    l.path("M0 176L17 182L14 209L8 227L0 234L-8 227L-14 209L-17 182Z", None, "metal", "#b9b3c0", 1.4)
    cuff = "M-130 %gH130V%gC90 %g 50 %g 0 %gC-50 %g -90 %g -130 %gZ" % (top, top + 26, top + 22, top + 28, top + 44, top + 28, top + 22, top + 26)
    l.shade(cuff, COAL, .9, 6, "soft2")
    l.path(cuff, c.grad([mix(BLACK, NIGHT, .45), BLACK]))
    iron(l, "M130 %gC90 %g 50 %g 0 %gC-50 %g -90 %g -130 %g" % (top + 26, top + 22, top + 28, top + 44, top + 28, top + 22, top + 26), 4)
    iron(l, "M-130 %gH130" % top, 2.8)
    for y in (196, 216):
        iron(l, "M-130 %gH-22M130 %gH22" % (y, y), 2.8)
    l.path("M0 246L26 250L32 272H-32L-26 250Z", c.grad(["#7c7684", STEEL]), "metal", COAL, 2)
    l.rect(-130, 272, 260, 24, COAL)
    l.path("M-130 272H130", None, "metal", STEEL, 2)


def woman(c):
    t = c.trunk
    # A corset of black satin, boned in iron, a blade of blood down its middle.
    t.all(c.grad([mix(BLACK, NIGHT, .3), BLACK, mix(BLACK, WINE, .35)]))
    with t.both():
        soft(t, ["M128 40V214"], COAL, .9, 46)
        soft(t, ["M58 70C66 110 60 160 48 206", "M232 60C224 110 226 160 234 206"], NIGHT, 1, 13)
        soft(t, ["M90 80C96 120 88 170 74 210", "M196 60C190 110 192 160 200 210"], WINE, .9, 10)
    t.path("M-30 54C-18 46 -8 46 0 54C8 46 18 46 30 54C32 100 20 150 16 214H-16C-20 150 -32 100 -30 54Z", c.grad([BLOOD, mix(BLOOD, WINE, .3), WINE]))
    soft(t, ["M-6 62C-4 110 -4 160 -3 206"], EMBER, .55, 9)
    with t.both():
        iron(t, "M0 54C8 46 18 46 30 54C32 100 20 150 16 214", 3.6)
        iron(t, "M62 62C68 110 58 166 46 214", 2.8)
        thorns(t, [(52, 204), (42, 174), (54, 144), (42, 114), (52, 84)], BLOOD, 2.6, 8)
        iron(t, "M30 54C48 40 78 42 100 54C150 72 210 72 260 62", 3.6)
        # Above it her shoulders are veiled in the darkest wine.
        t.path("M0 52C8 44 18 44 30 52C48 38 78 40 100 52C150 70 210 70 260 60V-12H0Z", c.grad([mix(WINE, BLACK, .45), mix(WINE, BLACK, .2)]))
        # Laced behind.
        t.path("M256 70L238 76C232 120 236 170 242 214H256Z", c.grad([BLOOD, WINE]), "cloth", COAL, 2)
    for k in range(7):
        y = 84 + k * 18
        for s in (1, -1):
            t.path("M%g %gL%g %g" % (256 * s, y + 9, 238 * s, y), None, "cloth", COAL, 4)
            t.path("M%g %gL%g %g" % (256 * s, y + 9, 238 * s, y), None, "metal", IRON, 2)
    t.rect(-260, -12, 520, 28, c.grad([mix(BLACK, NIGHT, .3), BLACK]))
    iron(t, "M-260 16H260", 3.2)
    stone(t, 0, 20, 7.5, 10)
    # The gown: blood red, open over the thigh, a border of black and iron at its hem.
    t.rect(-260, 206, 520, 170, c.grad([mix(BLOOD, WINE, .35), BLOOD, WINE]))
    with t.both():
        soft(t, ["M30 220C34 270 36 320 38 360", "M96 220C104 270 110 320 112 360", "M168 220C172 270 174 320 176 360", "M232 220C236 270 236 320 238 360"], COAL, .75, 13)
        soft(t, ["M10 226C14 270 14 300 14 330", "M64 226C72 270 74 300 76 330", "M134 226C138 270 140 300 142 330", "M204 226C206 270 206 300 208 330"], EMBER, .5, 10)
        t.path("M0 336C20 322 40 322 64 334C90 320 116 320 142 334C168 320 190 320 214 334C230 324 246 322 260 328V380H0Z", c.grad([BLACK, COAL]))
        iron(t, "M0 336C20 322 40 322 64 334C90 320 116 320 142 334C168 320 190 320 214 334C230 324 246 322 260 328", 3)
    t.belt(194, 24, "#241c26", None)
    iron(t, "M-260 194H260", 3)
    iron(t, "M-260 218H260", 3)
    t.path("M0 176L30 206L0 246L-30 206Z", c.grad(["#a49eaa", STEEL, "#2b2832"]), "metal", COAL, 2)
    t.path("M0 184L22 206L0 236L-22 206Z", None, "metal", "#cfc9d4", 1.5)
    stone(t, 0, 207, 8, 12)
    # The veil goes on over her shoulders, to long gloves of black satin, iron from the wrist.
    sleeves(c)
    a = c.arm
    a.rect(-100, -14, 200, 90, c.grad([mix(WINE, BLACK, .45), mix(WINE, BLACK, .1)]))
    soft(a, ["M-94 -14V76M94 -14V76"], COAL, .8, 34)
    soft(a, ["M0 4C-4 24 2 40 0 52"], mix(BLOOD, EMBER, .3), .6, 12)
    a.path("M-100 62C-70 52 -40 62 -10 56L0 40L10 56C40 62 70 52 100 62V84H-100Z", c.grad([mix(BLACK, NIGHT, .3), BLACK]))
    iron(a, "M-100 62C-70 52 -40 62 -10 56L0 40L10 56C40 62 70 52 100 62", 3.6)
    # Hose of the same dark wine, and thigh boots peaked over the knee.
    l = c.leg
    l.all(c.grad([mix(WINE, BLACK, .2), mix(WINE, BLACK, .45)]))
    l.rect(-130, 44, 260, 120, c.grad([mix(BLACK, NIGHT, .25), BLACK]))
    soft(l, ["M-126 -10V300M126 -10V300"], COAL, .9, 42)
    soft(l, ["M12 66C6 90 14 110 8 134"], NIGHT, 1, 14)
    soft(l, ["M-40 70C-36 96 -40 116 -36 136"], WINE, .9, 11)
    thorns(l, [(66, 62), (58, 84), (74, 106), (62, 130)], BLOOD, 2.8, 9)
    iron(l, "M-130 54C-90 52 -40 52 0 38C40 52 90 52 130 54", 4)
    boots(c, 134)


def suit(c, girl):
    (woman if girl else man)(c)
