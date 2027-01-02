"""The bard: a performer of the court. Cream, dusty rose and rose gold.
He wears a cream tailcoat over a rose waistcoat, with plum trousers and brown boots, she a short evening dress with a skirt of petals."""
from cloth import *

ROSE, CREAM, GOLD = "#f585ad", "#f6e4cb", "#e0a088"
DEEP, BLUSH, DUSK, WARM = "#cf4a76", "#fac3d2", "#c4607c", "#dfb79e"
PLUM, MILK, TAN = "#813a4f", "#fff3e0", "#b47f6c"  # (the rose's own shade, and the cream's light and shade)
UMBER, MAUVE, LEATHER, HIDE, SOOT = "#432838", "#7d586c", "#553229", "#95664f", "#20111a"  # (his trousers and velvet, their light; his boots, theirs; the dark of both)


def folds(r, lines, color, opacity=.3, w=7, soft="crease"):
    """Soft creases (or the light on their crests) along lines."""
    if not any("id='crease'" in d for d in r.c.defs):
        # (Measured in the cloth's units: a straight line has no box of its own to blur in.)
        r.c.defs += ["<filter id='%s' filterUnits='userSpaceOnUse' x='-400' y='-100' width='800' height='700'><feGaussianBlur stdDeviation='%g'/></filter>" % q for q in (("crease", 4), ("fine", 1.8))]
    for d in lines:
        r.shade(d, color, opacity, w, soft)


def rose(r, x, y, s, turn=0, tones=(BLUSH, ROSE, DEEP), line="#a83760"):
    """A rose seen from above, in silk thread: three whorls and a curled heart."""
    c = r.c
    with r.at(x, y, turn, s / 10.0):
        for ring, (n, far, wide, tone) in enumerate(((5, 5.4, 5.2, 0), (5, 3.5, 3.9, 1), (3, 1.7, 2.9, 1))):
            for k in range(n):
                a = math.tau * (k + .5 * ring) / n
                px, py = math.sin(a) * far, -math.cos(a) * far
                fill = c.grad([light(tones[tone], .12), tones[min(tone + (ring > 0), 2)]], "o")
                r.path("M%.2f %.2fm-%.2f 0a%.2f %.2f 0 1 0 %.2f 0a%.2f %.2f 0 1 0 -%.2f 0" % (px, py, wide, wide, wide, wide * 2, wide, wide, wide * 2), fill, "cloth", line, .55)
        r.dot(0, 0, 2.1, tones[2], "cloth")
        r.path("M-1.9 .3C-1.6 -2.2 1.9 -2 1.8 .2C1.7 1.7 -.6 1.6 -.5 .2", None, "cloth", line, .7)


def leaf(r, x, y, s, turn, fill=None, flip=False):
    fill = fill or r.c.grad([light(GOLD, .5), GOLD, dark(GOLD, .28)], "h")
    with r.at(x, y, turn, s / 10.0, flip):
        r.path("M0 0C-4.6 -2.4 -4.4 -7 0 -11C4.4 -7 4.6 -2.4 0 0Z", fill, "metal", dark(GOLD, .5), .6)
        r.path("M0 -.6V-8", None, None, dark(GOLD, .45), .6)


def button(r, x, y, s=4.2):
    r.dot(x, y + .8, s + 1.1, dark(GOLD, .72), "cloth")
    r.dot(x, y, s, r.c.grad([light(GOLD, .7), GOLD, dark(GOLD, .3)], "o"), "metal")
    r.dot(x - s * .3, y - s * .35, s * .3, light(GOLD, .85), "metal")


def man(c):
    t = c.trunk
    velvet = c.grad([mix(UMBER, MAUVE, .35), UMBER, mix(UMBER, SOOT, .4)])
    coat_fill = c.grad([MILK, CREAM, mix(CREAM, WARM, .55)])
    # Trousers show where the coat is cut away.
    t.all(c.grad([UMBER, UMBER, mix(UMBER, SOOT, .25)]))
    # The rose waistcoat and its two points.
    t.path("M-120 -12H120V214L62 226L34 250L0 222L-34 250L-62 226L-120 214Z", c.grad([mix(DUSK, BLUSH, .3), DUSK, mix(DUSK, PLUM, .35)]))
    with t.both():
        folds(t, ["M60 60C54 120 58 170 54 214", "M24 196C28 210 32 224 34 240"], PLUM, .7, 9)
        folds(t, ["M30 84C34 120 34 160 28 204"], BLUSH, .6, 7)
        t.trim("M0 222L34 250L62 226L120 214", GOLD, 3)
        for y in (100, 126, 152, 178, 203):
            button(t, 12, y, 4)
    t.path("M0 86V220", None, "cloth", PLUM, 1.8)
    # Cravat of cream silk.
    t.path("M-60 -12H60L26 66L0 86L-26 66Z", c.grad([MILK, mix(CREAM, WARM, .3)]))
    with t.both():
        t.path("M0 24C18 30 24 52 15 74C10 82 4 84 0 82Z", c.grad([MILK, CREAM, WARM], "h"), "cloth", TAN, 1.2)
        folds(t, ["M5 36C12 48 11 62 6 76", "M16 40C20 52 18 62 13 72", "M28 6L16 26"], TAN, .7, 2.6, "fine")
    t.jewel(0, 24, 7.5, DEEP, GOLD, 9)
    # The coat: cut away from the heart of the body to the tails.
    coat = "M58 -12C52 30 36 66 30 104C27 124 30 136 36 146C56 176 88 210 112 262C122 290 128 330 128 372H260V-12Z"
    with t.both():
        t.shade(coat, w=10, opacity=.5, soft="soft2")
        t.path(coat, coat_fill)
        folds(t, ["M128 20V356"], TAN, .5, 34)
        folds(t, ["M150 130C148 160 156 190 150 214", "M206 60C202 120 212 170 204 214", "M84 150C98 172 112 190 118 214", "M236 226C240 270 236 310 242 350", "M176 230C182 270 178 310 186 350", "M96 96C98 120 106 140 116 156"], TAN, .55, 7)
        folds(t, ["M70 90C66 120 74 150 84 168", "M226 30C224 90 230 170 226 200", "M210 232C214 270 210 310 214 350"], MILK, .9, 10)
        # Lapels of plum velvet.
        t.path("M46 -12L96 -12L106 34L82 46L92 62C76 92 52 112 31 126C26 96 40 50 46 -12Z", c.grad([mix(UMBER, MAUVE, .3), UMBER, mix(UMBER, SOOT, .4)], "h"))
        folds(t, ["M62 56C54 82 46 98 38 110"], MAUVE, .8, 6)
        t.trim("M96 -12L106 34L82 46L92 62C76 92 52 112 31 126", GOLD, 3.4)
        # The edge of the cut, in braid.
        t.trim("M30 116C27 128 30 138 36 146C56 176 88 210 112 262C122 290 128 330 128 372", GOLD, 4)
        # Three bars of braid towards the shoulder, a button on each.
        for k, y in enumerate((106, 131, 156)):
            x = 58 + k * 9
            t.trim("M%g %gC%g %g %g %g 122 %g" % (x, y, x + 18, y - 4, 104, y - 9, y - 9), GOLD, 3.4)
            button(t, x, y, 5)
    t.path("M-260 -12H-66C-90 18 -180 26 -260 22Z M260 -12H66C90 18 180 26 260 22Z", velvet)
    with t.both():
        t.trim("M96 16C140 26 200 26 260 22", GOLD, 3.2)
    # Behind: seams of braid down to the tails, a lyre between the shoulders, a rose at its foot.
    with t.both():
        t.trim("M178 23C170 90 196 150 216 213", GOLD, 3.4)
        t.trim("M128 214C170 222 220 220 260 214", GOLD, 3.8)
        button(t, 218, 216, 6.4)
        t.trim("M258 158C232 158 214 138 219 112C223 92 236 86 231 70C227 58 213 62 217 73", GOLD, 5)
        t.trim("M260 84H234", GOLD, 4)
        t.path("M246 86V146M256 86V150", None, "metal", GOLD, 2)
        leaf(t, 236, 160, 20, -72)
        t.path("M256 220V372", None, "cloth", TAN, 3)
    for s in (1, -1):
        rose(t, 256 * s, 158, 17)
    # Sleeves.
    a = c.arm
    a.all(coat_fill)
    folds(a, ["M-94 -10V300M94 -10V300"], TAN, .6, 34)
    folds(a, ["M-40 120C-10 108 20 124 46 112", "M-50 96C-20 104 10 90 40 98", "M-16 40C-20 60 -12 78 -18 92", "M22 36C26 60 18 76 26 90"], TAN, .55, 6)
    folds(a, ["M-2 34C0 60 -4 80 2 100", "M-30 108C0 98 20 108 50 102"], MILK, .9, 9)
    a.trim("M-100 17C-40 8 40 8 100 17", GOLD, 3.6)
    a.rect(-100, 134, 200, 66, velvet)
    a.shade("M-100 131H100", w=7, opacity=.45)
    folds(a, ["M-4 146V192"], MAUVE, .7, 20)
    a.path("M-36 133C-20 129 -8 124 0 120C8 124 20 129 36 133L0 141Z", UMBER)
    a.trim("M-100 136C-60 134 -34 130 0 118C34 130 60 134 100 136", GOLD, 4.4)
    a.trim("M-100 200H100", GOLD, 3.6)
    for y in (152, 168, 184):
        button(a, 30, y, 4.2)
    a.rect(-100, 203, 200, 25, c.grad([MILK, mix(CREAM, WARM, .4)]))
    folds(a, ["M%g 204V228" % x for x in range(-84, 90, 21)], TAN, .6, 3, "fine")
    a.rect(-100, 229, 200, 70, "#f2bd9c", "skin")
    # Long trousers with a stripe of braid, in riding boots of brown leather.
    l = c.leg
    l.all(c.grad([UMBER, mix(UMBER, MAUVE, .1), mix(UMBER, SOOT, .2)]))
    folds(l, ["M-126 -10V300M126 -10V300"], SOOT, .8, 46)
    folds(l, ["M6 14C2 56 10 90 4 128"], MAUVE, .85, 15)
    folds(l, ["M-34 104C-10 96 10 108 36 100", "M-30 122C-8 114 14 124 34 118", "M30 20C20 34 8 40 -6 44"], SOOT, .7, 6)
    l.trim("M66 0V134", GOLD, 4)
    boots(c, 134)


def boots(c, top):
    l = c.leg
    l.rect(-130, top, 260, 170, c.grad([mix(LEATHER, HIDE, .25), LEATHER, mix(LEATHER, SOOT, .35)]))
    folds(l, ["M-126 %gV300M126 %gV300" % (top, top)], SOOT, .75, 40)
    folds(l, ["M-44 208C-14 216 14 216 44 208", "M-46 192C-20 198 20 198 46 192", "M-26 244C-10 250 10 250 26 244"], SOOT, .6, 6)
    folds(l, ["M-4 180V206", "M0 222C0 232 0 240 0 262"], HIDE, .9, 14)
    folds(l, ["M-130 %gH130" % (top + 32)], SOOT, .7, 8)
    hem = "C90 %g 40 %g 0 %gC-40 %g -90 %g -130 %g" % (top + 24, top + 30, top + 42, top + 30, top + 24, top + 25)
    l.path("M-130 %gH130V%g%sZ" % (top, top + 25, hem), c.grad([mix(LEATHER, HIDE, .55), mix(LEATHER, HIDE, .2)]))
    l.trim("M130 %g%s" % (top + 25, hem), GOLD, 3.6)
    l.path("M-130 224C-70 212 -46 232 0 236C46 232 70 212 130 224", None, "cloth", SOOT, 5)
    l.trim("M-130 224C-70 212 -46 232 0 236C46 232 70 212 130 224", GOLD, 2.6)
    l.rect(-130, 270, 260, 24, c.grad([mix(LEATHER, SOOT, .5), SOOT]))
    l.trim("M-130 270H130", GOLD, 2)


def petals(t, y, n, tall, top, tip, rim, shift=0.0):
    """A row of rose petals hanging to y, each with its vein of light and a rim."""
    c, step = t.c, 512.0 / n
    fill = c.grad([top, mix(top, tip, .55), tip])
    for k in range(-1, n + 1):
        x = -256 + (k + .5 + shift) * step
        w = step * .66
        d = "M%g %gC%g %g %g %g %g %gC%g %g %g %g %g %gZ" % (x, y - tall, x - w * 1.25, y - tall * .5, x - w * .9, y - 4, x, y + 3, x + w * .9, y - 4, x + w * 1.25, y - tall * .5, x, y - tall)
        t.shade(d, dark(DEEP, .45), .4, 7, "soft2")
        t.path(d, fill, "cloth", rim, 2.2)
        folds(t, ["M%g %gC%g %g %g %g %g %g" % (x - w * .3, y - tall * .55, x - w * .42, y - tall * .3, x - w * .3, y - 14, x - w * .1, y - 8)], MILK, .5, 5)


def woman(c):
    t = c.trunk
    # A bodice of rose satin, drawn in at the sides.
    t.all(c.grad([light(ROSE, .1), ROSE, mix(ROSE, DEEP, .7)]))
    with t.both():
        folds(t, ["M128 60V214"], dark(DEEP, .35), .75, 50)
        folds(t, ["M40 96C52 126 48 160 36 196", "M214 96C206 130 208 170 216 206"], light(ROSE, .6), .6, 13)
        folds(t, ["M72 100C82 130 76 170 64 210", "M6 96C14 130 12 170 4 206"], dark(DEEP, .2), .4, 7)
        t.path("M92 84C100 120 92 170 76 212M176 84C166 120 168 170 182 212", None, "cloth", dark(DEEP, .25), 1.8)
    # A collar of petals round her shoulders, a ribbon at the throat.
    petals(t, 62, 8, 66, mix(BLUSH, CREAM, .3), CREAM, light(GOLD, .1))
    t.rect(-260, -12, 520, 27, c.grad([mix(DUSK, PLUM, .2), mix(DUSK, PLUM, .6)]))
    t.trim("M-260 15H260", GOLD, 3.2)
    # A skirt of petals, the colour deepening to the hem.
    t.rect(-260, 206, 520, 170, c.grad([ROSE, DEEP]))
    petals(t, 342, 7, 130, ROSE, DEEP, light(GOLD, .1))
    petals(t, 290, 7, 110, CREAM, mix(BLUSH, ROSE, .7), light(GOLD, .1), .5)
    t.belt(196, 19, mix(DUSK, PLUM, .6), GOLD, 3)
    # Petal sleeves over cream tulle, long gloves.
    a = c.arm
    a.all(c.grad([mix(BLUSH, CREAM, .2), mix(BLUSH, CREAM, .7), mix(BLUSH, CREAM, .5)]))
    folds(a, ["M-94 -14V130M94 -14V130"], mix(ROSE, TAN, .4), .6, 30)
    for x, turn, tone in ((-52, 6, mix(ROSE, DEEP, .3)), (52, -6, mix(ROSE, DEEP, .3)), (0, 0, mix(BLUSH, ROSE, .5))):
        with a.at(x, 0, turn):
            d = "M-44 -14C-58 30 -36 68 0 84C36 68 58 30 44 -14Z"
            a.shade(d, dark(DEEP, .5), .45, 7, "soft2")
            a.path(d, c.grad([BLUSH, tone, mix(tone, DEEP, .45)]), "cloth", light(GOLD, .15), 3)
            folds(a, ["M-12 10C-16 34 -10 52 -4 64"], MILK, .45, 6)
    a.rect(-100, 124, 200, 180, c.grad([light(ROSE, .12), ROSE, DEEP]))
    folds(a, ["M-94 124V300M94 124V300"], dark(DEEP, .3), .6, 36)
    folds(a, ["M-40 160C-14 168 10 158 36 166", "M-36 184C-8 192 14 182 40 190"], dark(DEEP, .3), .5, 5)
    folds(a, ["M-4 138V220"], light(ROSE, .6), .6, 9)
    a.path("M-100 122C-84 112 -66 112 -50 122C-34 112 -16 112 0 122C16 112 34 112 50 122C66 112 84 112 100 122V138H-100Z", CREAM)
    a.trim("M-100 139H100", GOLD, 3.4)
    a.trim("M-100 226C-50 220 -24 234 0 242C24 234 50 220 100 226", GOLD, 3)
    for y in (158, 174, 190, 206):
        a.dot(66, y, 3.6, c.grad([MILK, WARM]), "metal", dark(GOLD, .3), .8)
    # Sheer stockings with a garter, heeled shoes tied with ribbon.
    l = c.leg
    l.all("#f4d3c2")
    folds(l, ["M-126 -10V300M126 -10V300"], mix(ROSE, TAN, .5), .7, 40)
    folds(l, ["M0 60V136"], MILK, .7, 16)
    l.rect(-130, -12, 260, 52, c.grad([DEEP, mix(ROSE, DEEP, .6)]))
    folds(l, ["M-126 -12V40M126 -12V40"], dark(DEEP, .3), .6, 36)
    l.path("M-130 40C-113 32 -97 32 -80 40C-63 32 -47 32 -30 40C-13 32 3 32 20 40C37 32 53 32 70 40C87 32 103 32 130 40V58H-130Z", CREAM)
    l.trim("M-130 58H130", GOLD, 3)
    l.rect(-130, 132, 260, 160, c.grad([light(ROSE, .06), mix(ROSE, DEEP, .5), DEEP]))
    folds(l, ["M-126 132V300M126 132V300"], dark(DEEP, .35), .65, 36)
    folds(l, ["M0 240V262"], light(ROSE, .7), .7, 14)
    l.path("M-130 128H130V156C100 164 60 156 0 172C-60 156 -100 164 -130 156Z", c.grad([mix(CREAM, BLUSH, .2), mix(CREAM, BLUSH, .7)]))
    l.trim("M-130 156C-100 164 -60 156 0 172C60 156 100 164 130 156", GOLD, 3.6)
    l.trim("M-130 130H130", GOLD, 3)
    for y in (186, 200, 214):
        l.path("M-15 %gL15 %gM15 %gL-15 %g" % (y, y + 11, y, y + 11), None, "cloth", CREAM, 3.4)
    l.trim("M-130 228C-70 216 -46 236 0 240C46 236 70 216 130 228", GOLD, 3.2)
    l.rect(-130, 270, 260, 24, c.grad([DUSK, PLUM]))
    l.trim("M-130 270H130", GOLD, 2.2)


def suit(c, girl):
    (woman if girl else man)(c)
