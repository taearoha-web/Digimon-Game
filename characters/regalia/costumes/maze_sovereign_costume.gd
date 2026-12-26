extends RefCounted
## เทพราชันหนึ่งในใต้หล้า, the sovereign of the maze (MazeCrown's prize): the emperor's black
## robe woven with golden dragon roundels over vermilion, waves of jade at its hem, a collar
## of sun rays, a golden dragon on each shoulder, a jade belt, the crown of sun flames; and
## behind him the great sun, a ring banded and flamed like the crown. The long mantle with its
## golden dragon, the crown's bead strands and the belt's tassels are CostumeArt's: they sway.
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")
const L := preload("res://characters/regalia/costumes/loong_kit.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("f4b32c"), "edge": Color("ffe796"), "cloth": Color("2f2839"), "gem": Color("2ee6a0"), "dark": Color("1a151f"),
	"red": Color("d5301e"), "wine": Color("8c1420"), "jade": Color("1fb583"), "light": Color("ffc83c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "maze_sovereign"
const I := Basis.IDENTITY
const CZ := -0.008


static func dress(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	q["black"] = F.satin(p.cloth)
	q["robe"] = F.brocade(p.cloth)
	q["night"] = F.satin(p.dark)
	q["lacquer"] = F.gem(Color("241b2c"))
	q["fire"] = F.satin(p.red)
	q["flag"] = F.brocade(p.red)
	q["deep"] = F.satin(p.wine)
	q["sea"] = F.satin(p.jade)
	q["stone"] = F.gem(p.jade)
	q["pearl"] = F.pearl(Color("fff6e0"))
	q["dragon"] = {"hide": p.metal, "coat": [F.metal(Color("d98f1c")), p.metal, p.metal], "belly": F.metal(Color("ffe9ae")), "horn": p.edge, "mane": F.satin(p.red), "tip": F.satin(Color("ffb338")), "gem": p.gem}
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := dress(p)
	match part:
		"chest": _robe(b, q)
		"pauldron": _arm(b, q, side)
		"belt": _skirts(b, q)
		"helm": _crown(b, q)
		"boots": _greave(b, q, side)
		"shoe": _shoe(b, q, side)
		"back": _sun(b, q)


static func _robe(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.108, 0.1, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.075, 0.127, 0.127, CZ), Vector4(-0.13, 0.131, 0.137, CZ)], [q.robe, q.robe], {"n": 20, "steps": 4, "shift": Vector2(0.5, 0.0)})
	# Crossed collars of vermilion, down into the belt.
	for s: float in [-1.0, 1.0]:
		var lift := 0.0026 if s > 0.0 else 0.0
		var path := Tailor.curve([Vector3(s * 0.05, 0.128, -0.07), Vector3(s * 0.082, 0.102, 0.02), Vector3(s * 0.066, 0.046, 0.099 + lift), Vector3(s * 0.012, -0.03, 0.128 + lift), Vector3(-s * 0.066, -0.118, 0.137 + lift)], 2)
		C.strip(b, path, [Vector3(s, 0.4, -0.2), Vector3(s, 0.5, 0.3), Vector3(s * 0.5, 0.35, 1), Vector3(0, 0.1, 1), Vector3(-s * 0.3, 0, 1)], 0.036, [q.fire, q.fire], {"trim": gold, "edge": 0.006, "bulge": 0.14})
	# The standing collar behind the neck, vermilion inside.
	R.standing(b, Vector3(0, 0.086, -0.014), I, Vector2(0.098, 0.092), 66.0, 294.0, 30.0, 0.35, func(deg: float) -> float: return 0.05 + 0.052 * pow(0.5 - 0.5 * cos(deg_to_rad(deg)), 1.4), [q.black, q.black], q.fire, gold, 0.006, 20, 3)
	# The collar of sun rays over the shoulders, two courses.
	for row in 2:
		C.ring(b, Vector3(0, 0, CZ), I, 0.056 + 0.022 * row, Vector2(0.128 - 0.026 * row, 0.108 - 0.02 * row), 10, 0.082 - 0.014 * row, 0.066 - 0.012 * row, "leaf", [q.fire, q.deep] if row == 0 else [gold, q.edge], gold, -52.0 - 8.0 * row, -114.0 + 11.0 * row, 114.0 + 11.0 * row, {"edge": 0.006, "rows": 3, "bulge": 0.2}, true)
	C.circlet(b, Vector3(0, 0.084, CZ), I, Vector2(0.1, 0.094), 0.007, gold, null, 22, 24.0, 336.0)
	# The great seal: a golden dragon coiled round the imperial jade.
	var at := Vector3(0, -0.008, 0.138)
	C.plaque(b, at, I, C.round_line(0.056, 0.056, 20), gold, q.night, 0.008, 0.86)
	var coil := []
	for k in 15:
		var u := k / 14.0
		var a := -2.6 + TAU * 0.96 * u
		coil.append(at + Vector3(sin(a) * (0.031 + 0.004 * u), cos(a) * (0.031 + 0.004 * u), 0.012))
	R.tube(b, coil, R.taper(coil.size(), 0.0085, 0.6, 0.002), [q.edge, gold, gold], 5)
	R.stone(b, at + Vector3(0, 0, 0.008), I, Vector3(0.02, 0.023, 0.018), q.gem, gold, "oval")


# --- Shoulders: the golden dragons, over the great sleeve ---------------------------------------

static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var gold: Color = q.metal
	var along := Basis(Vector3.BACK, side * 0.5)
	var root := Vector3(side * 0.004, 0.004, -0.02)
	C.robe(b, root, along, [Vector4(0.02, 0.05, 0.052, 0), Vector4(-0.03, 0.063, 0.065, 0), Vector4(-0.09, 0.07, 0.074, 0), Vector4(-0.145, 0.096, 0.1, 0)], [q.robe, q.robe], {"n": 18, "steps": 3, "folds": 6.0, "deep": 0.04, "trim": gold, "band": 0.01, "line": [q.sea, 0.014], "lining": q.fire, "drop": 0.05, "bite": 1.4, "cut": func(_f: float, a: float) -> float: return pow(0.5 + 0.5 * cos(a - side * 2.6), 1.6)})
	var shoulder := Basis(Vector3.BACK, -side * 0.34) * Basis(Vector3.UP, side * PI * 0.5)
	for k in 2:
		C.cap(b, Vector3(side * (0.02 - 0.008 * k), -0.008 + 0.014 * k, -0.016), shoulder, Vector3(0.108 - 0.012 * k, 0.102 - 0.008 * k, 0.11 - 0.012 * k), 114.0, 86.0, [-24.0, 4.0][k], [q.black, q.night], gold, 18.0, {"band": 0.15, "rows": 3, "n": 12})
	var look := Basis(Vector3.UP, side * 0.62) * Basis(Vector3.RIGHT, 0.16)
	L.head(b, Vector3(side * 0.034, 0.1, 0.012), look, 0.1, q.dragon, {"jaw": 0.55})


# --- Hips: the long robe, its waves, the knee cover and the jade belt ---------------------------------

const HZ := -0.018
const FALL := [Vector4(0.13, 0.116, 0.112, HZ), Vector4(0.08, 0.132, 0.126, HZ), Vector4(0.0, 0.152, 0.146, HZ), Vector4(-0.13, 0.188, 0.186, HZ), Vector4(-0.244, 0.216, 0.218, HZ)]


static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	# Vermilion under the open front.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.11, 0.106, HZ), Vector4(0.0, 0.136, 0.13, HZ), Vector4(-0.2, 0.172, 0.17, HZ)], [q.deep, q.fire, q.fire], {"from": -62.0, "to": 62.0, "n": 20, "steps": 3, "folds": 6.0, "deep": 0.05, "trim": gold, "band": 0.009, "side": 0.0})
	# The robe: the hem rolls in waves of jade under a golden line.
	C.robe(b, Vector3.ZERO, I, FALL, [q.robe, q.robe], {"from": 34.0, "to": 326.0, "n": 36, "steps": 4, "folds": 7.0, "deep": 0.05, "trim": gold, "band": 0.012, "side": 0.012, "line": [q.sea, 0.034], "lining": q.fire, "inset": 0.012, "weave": 0.8})
	# The knee cover: black, its dragons down the middle, a border of vermilion and gold.
	var width := func(u: float) -> float: return lerpf(0.086, 0.112, u)
	var fall := C.fall(Vector3(0, 0.09, 0.118), I, 0.285, 0.112, 0.0, 7)
	C.strip(b, fall.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.006, 0.004)), Vector3(0, 0.1, 1), func(u: float) -> float: return width.call(u) + 0.022, [q.fire, q.fire], {"trim": gold, "edge": 0.005, "bulge": 0.1, "cols": 3})
	C.strip(b, fall, Vector3(0, 0.1, 1), width, [q.robe, q.robe], {"trim": gold, "edge": 0.007, "bulge": 0.12, "cols": 4, "weave": 1.0, "fringe": q.fire, "thread": 0.016})
	# The belt: jade tablets on black between ropes of gold, the sun for its buckle.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.136, 0.134, 0.138, HZ + 0.004), Vector4(0.1, 0.143, 0.144, HZ + 0.002), Vector4(0.066, 0.142, 0.14, HZ)], [q.night, q.black, q.night], {"n": 22, "steps": 2})
	for y in [0.135, 0.067]:
		C.circlet(b, Vector3(0, y, HZ + 0.003), I, Vector2(0.139, 0.14), 0.009, gold, null, 24)
	C.studs(b, Vector3(0, 0.101, HZ + 0.002), I, Vector2(0.143, 0.144), [42.0, 76.0, 110.0, 145.0, 180.0, -42.0, -76.0, -110.0, -145.0], Vector3(0.034, 0.034, 0.012), q.stone, gold, "square")
	# The buckle: a jade cushion between two clouds of gold.
	var hub := Vector3(0, 0.101, 0.134)
	for s: float in [-1.0, 1.0]:
		C.scroll(b, hub, I, [Vector2(s * 0.02, -0.024), Vector2(s * 0.054, -0.022), Vector2(s * 0.07, 0.004), Vector2(s * 0.054, 0.024), Vector2(s * 0.04, 0.008)], 0.009, gold, true, 3, 5)
	C.gem(b, hub + Vector3(0, 0, 0.002), I, Vector3(0.07, 0.05, 0.022), q.gem, gold, "oval")


# --- Head: the crown of sun flames ----------------------------------------------------------------------

static func _crown(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var brow := Vector3(0, 0.222, 0.004)
	var on := func(deg: float, r: Vector2, y: float) -> Vector3:
		var a := deg_to_rad(deg)
		return brow + lean * Vector3(sin(a) * r.x, y, cos(a) * r.y)
	# The cap of black silk, ribbed in gold up to the finial.
	var dome := [Vector2(0.0, 0.2), Vector2(0.05, 0.188), Vector2(0.1, 0.158), Vector2(0.15, 0.1), Vector2(0.178, 0.02)]
	C.turn(b, brow, lean, dome, [q.black, q.black, q.night], 20, 2)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		var rib := []
		for v: Vector2 in dome:
			rib.append(brow + lean * Vector3(sin(a) * (v.x + 0.003), v.y + 0.003, cos(a) * (v.x * 0.96 + 0.003)))
		R.piping(b, Tailor.curve(rib, 2), 0.006, gold)
	# The band: black lacquer between golden rims, jade and vermilion stones in turn.
	C.circlet(b, brow + lean * Vector3(0, 0.014, 0), lean, Vector2(0.192, 0.182), 0.027, gold, q.night, 28)
	for k in 14:
		var deg := 360.0 * (k + 0.5) / 14.0
		if absf(wrapf(deg, -180.0, 180.0)) < 20.0:
			continue
		C.gem(b, on.call(deg, Vector2(0.203, 0.193), 0.014), lean * Basis(Vector3.UP, deg_to_rad(deg)), Vector3(0.024, 0.028, 0.013), q.gem if k % 2 == 0 else F.gem(q.red), gold, "oval", 6)
	# Sun flames all round, the tallest over the brow; a lesser one between each two.
	for k in 11:
		var deg := (k - 5.0) * 32.7
		var a := deg_to_rad(deg)
		var tall := 0.12 + 0.17 * pow(0.5 + 0.5 * cos(a), 2.0)
		var out := lean * Vector3(sin(a), 0, cos(a))
		var up := lean * Vector3(sin(a) * 0.3, 1, cos(a) * 0.24)
		var turn := signf(deg) if absf(deg) > 1.0 else 0.0
		R.blade(b, on.call(deg, Vector2(0.196, 0.186), 0.036), up, out, tall, 0.062 + 0.09 * (tall - 0.12), [q.deep, q.fire, F.satin(Color("ff9a2e"))], gold, {"shape": "flame", "rows": 5, "wave": 0.13 * turn, "ridge": 0.14, "edge": 0.0095, "back": true})
		var mid := deg + 16.35
		var c := deg_to_rad(mid)
		R.blade(b, on.call(mid, Vector2(0.194, 0.184), 0.036), lean * Vector3(sin(c) * 0.26, 1, cos(c) * 0.2), lean * Vector3(sin(c), 0, cos(c)), tall * 0.55, 0.04, [gold, q.edge], null, {"shape": "flame", "rows": 4, "ridge": 0.24, "back": true})
	# The sun on the brow round the imperial jade.
	var front: Vector3 = on.call(0.0, Vector2(0.2, 0.2), 0.03)
	var face := lean * Basis(Vector3.RIGHT, -0.12)
	for k in 14:
		C.beam(b, front, face, TAU * k / 14.0, 0.03, 0.042 if k % 2 == 0 else 0.028, 0.02, gold)
	C.brooch(b, front + face * Vector3(0, 0, 0.004), face, 0.042, gold, q.gem, 10, F.gem(q.red))
	# The finial: a lotus of gold, the pearl of the sun over it.
	var top := brow + lean * Vector3(0, 0.2, 0)
	R.lathe(b, top, lean, [[0.05, 0.004, q.edge], [0.036, 0.016, gold], [0.022, 0.01, gold], [0.008, 0.03, gold], [-0.012, 0.034, gold.darkened(0.15)]], 10)
	for k in 6:
		var a := TAU * k / 6.0
		R.blade(b, top + lean * Vector3(sin(a) * 0.014, 0.03, cos(a) * 0.014), lean * Vector3(sin(a) * 0.7, 1, cos(a) * 0.7), lean * Vector3(sin(a), 0.1, cos(a)), 0.06, 0.03, [gold, q.edge], null, {"shape": "petal", "rows": 4, "bend": Vector3(-sin(a) * 0.35, 0, -cos(a) * 0.35), "back": true})
	C.ball(b, top + lean * Vector3(0, 0.078, 0), 0.026, q.pearl, 10)
	R.blade(b, top + lean * Vector3(0, 0.096, 0), lean * Vector3.UP, Vector3.BACK, 0.07, 0.03, [gold, q.edge], null, {"shape": "flame", "rows": 4, "ridge": 0.4, "back": true})


# --- Legs ---------------------------------------------------------------------------------------------------

static func _greave(b: Dictionary, q: Dictionary, _side: float) -> void:
	var gold: Color = q.metal
	var mid := Vector3(0, -0.03, -0.008)
	C.robe(b, mid, I, [Vector4(0.03, 0.054, 0.06, 0), Vector4(-0.01, 0.061, 0.067, 0), Vector4(-0.05, 0.058, 0.064, 0), Vector4(-0.08, 0.055, 0.061, 0)], [q.black, q.night], {"n": 14, "steps": 3})
	C.circlet(b, mid + Vector3(0, 0.026, 0), I, Vector2(0.056, 0.062), 0.011, gold, q.sea, 16)
	C.petal(b, mid + Vector3(0, 0.034, 0.07), C.down(Basis(Vector3.RIGHT, 0.05)), 0.092, 0.07, "lotus", [q.fire, q.deep], gold, {"edge": 0.009, "bulge": 0.3})
	C.gem(b, mid + Vector3(0, 0.0, 0.088), I, Vector3(0.022, 0.028, 0.013), q.gem, gold, "oval", 6)


static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	Fort.shoe(b, side, q.black, q.night, q.metal, {"sole": q.wine})
	# The upturned toe of the court shoe.
	R.blade(b, Vector3(side * 0.012, -0.066, 0.12), Vector3(0, 0.25, 1), Vector3(0, 1, -0.3), 0.062, 0.06, [q.metal, q.edge], null, {"shape": "flame", "rows": 5, "bend": Vector3(0, 0.62, -0.2), "ridge": 0.4, "back": true})


# --- The great sun behind him --------------------------------------------------------------------------------

## One clean ring, the crown's own band made great: black lacquer between golden rims, its
## stones in turn, straight golden rays with a flame between each two, the pearl of the sun
## at its height. Open below, where the mantle falls.
static func _sun(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var at := Vector3(0, 0.365, -0.345)
	# (Leaning back, so that it clears the crown when the chest bends into a run.)
	var face := Basis(Vector3.RIGHT, deg_to_rad(-3.0))
	var r := 0.385
	C.hoop(b, at, face, r + 0.022, 0.013, gold, 0.0, 360.0, 44)
	C.hoop(b, at, face, r - 0.022, 0.0095, q.edge, 0.0, 360.0, 40)
	for z: float in [-1.0, 1.0]:
		var pts := []
		var dye := []
		for e: float in [-0.022, 0.022]:
			var row := []
			for k in 41:
				var a := TAU * k / 40.0
				row.append(at + face * Vector3(sin(a) * (r + e), cos(a) * (r + e), 0.003 * z))
			pts.append(row)
			var tone := []
			tone.resize(41)
			tone.fill(q.lacquer)
			dye.append(tone)
		K.grid(b, pts, dye, face * Vector3(0, 0, z))
	for k in 24:
		var a := TAU * k / 24.0
		if cos(a) < -0.72 or k == 0:
			continue
		var dir := face * Vector3(sin(a), cos(a), 0)
		if k % 2 == 0:
			C.beam(b, at, face, a, r + 0.034, 0.2 if k % 4 == 0 else 0.15, 0.05, gold)
		else:
			R.blade(b, at + dir * (r + 0.026), dir, face * Vector3.BACK, 0.115, 0.05, [q.deep, q.fire, F.satin(Color("ff9a2e"))], gold, {"shape": "flame", "rows": 4, "wave": 0.12 * signf(sin(a)), "edge": 0.008, "back": true})
		if k % 2 == 1 or k == 12:
			for z: float in [0.0, PI]:
				C.gem(b, at + dir * r + face * Vector3(0, 0, 0.004 * cos(z)), face * Basis(Vector3.BACK, -a) * Basis(Vector3.UP, z), Vector3(0.022, 0.026, 0.012), q.gem if k % 4 == 1 else F.gem(q.red), gold, "oval", 6)
	# The pearl of the sun in its flame.
	var top := at + face * Vector3(0, r + 0.03, 0.0)
	for k in 5:
		var a := (k - 2.0) * 0.5
		R.blade(b, top, face * Vector3(sin(a), cos(a), 0), face * Vector3.BACK, 0.17 - 0.03 * absf(k - 2.0), 0.055, [q.fire, F.satin(Color("ffb338"))], gold, {"shape": "flame", "rows": 4, "wave": 0.1 * signf(k - 2.0), "edge": 0.007, "back": true})
	C.ball(b, top + face * Vector3(0, 0.006, 0), 0.036, q.pearl, 10)
