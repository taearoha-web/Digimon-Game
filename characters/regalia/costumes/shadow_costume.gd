extends RefCounted
## ชุดเงาอสูร: the demon prince of the dusk. A breastplate cut like a bat's wings over a
## heart of magenta fire whose cracks run through the steel; talons on the shoulders; a robe
## of flames that thins into violet smoke at the hem; great swept horns and a third eye. The
## wings and the spade tail sway (CostumeArt); their spine is here.
## Night violet, lilac steel at every edge (it reads by day), one light: magenta. No gold.

const C := preload("res://characters/regalia/court_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")

const PALETTE := {"metal": Color("6d55ae"), "edge": Color("cdbcfb"), "cloth": Color("39215f"), "gem": Color("ff3ecb"), "dark": Color("1c1030"), "light": Color("ff5ad8"),
	"violet": Color("7038c4"), "smoke": Color("c2a0ff"), "horn": Color("4a3486")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "shadow"

const I := Basis.IDENTITY
const CZ := -0.008
const HZ := -0.018


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	match part:
		"chest": _chest(b, p)
		"belt": _robe(b, p)
		"pauldron": _arm(b, p, side)
		"helm": _horns(b, p)
		"boots": _boots(b, p)
		"shoe": _shoe(b, p, side)
		"back": _spine(b, p)


## A crack of light over [param map] through the flat points [param pts], [param wide] at its
## root: a hot rim round a white heart.
static func crack(b: Dictionary, map: Callable, pts: Array, wide: float, z: float, light: Color) -> void:
	var n := pts.size() - 1
	for layer in 2:
		var rows := []
		var cols := []
		var outs := []
		for i in n + 1:
			var q: Vector2 = pts[i]
			var along := ((pts[mini(i + 1, n)] as Vector2) - (pts[maxi(i - 1, 0)] as Vector2)).normalized()
			var half := Vector2(-along.y, along.x) * wide * 0.5 * (1.0 - 0.9 * float(i) / n) * (1.0 if layer == 0 else 0.42)
			var lift := z + 0.0014 * layer
			rows.append([map.call(Vector3(q.x - half.x, q.y - half.y, lift)), map.call(Vector3(q.x + half.x, q.y + half.y, lift))])
			var tone := light if layer == 0 else light.lightened(0.62)
			cols.append([tone, tone])
			var out: Vector3 = (map.call(Vector3(q.x, q.y, 0.02)) as Vector3) - (map.call(Vector3(q.x, q.y, 0.0)) as Vector3)
			outs.append([out, out])
		K.grid(b, rows, cols, outs)


## A talon from [param at] through the offsets [param way], violet steel with a lit point.
static func _claw(b: Dictionary, p: Dictionary, at: Vector3, way: Array, thick: float, sides := 6) -> void:
	var line := [at]
	for q in way:
		line.append(at + (q as Vector3))
	var path := Tailor.curve(line, 3)
	R.tube(b, path, R.taper(path.size(), thick, 0.75), [p.metal, p.metal, p.edge, F.metal(Color("ff9ae8"))], sides)


# --- Body ----------------------------------------------------------------------------------------

static func _chest(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var night := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.108, 0.1, CZ), Vector4(-0.02, 0.12, 0.118, CZ), Vector4(-0.075, 0.122, 0.122, CZ), Vector4(-0.13, 0.126, 0.13, CZ)], [night, night, F.satin(p.dark)], {"n": 20, "steps": 4})
	C.robe(b, Vector3(0, 0, -0.004), I, [Vector4(0.08, 0.077, 0.075, 0), Vector4(0.116, 0.07, 0.067, 0)], [night, night], {"n": 18, "steps": 1, "trim": rim, "band": 0.005})
	# The collar: a bat's ears drawn up either side of the neck.
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.07, 0.086, 0.084, 0), Vector4(0.11, 0.106, 0.104, 0), Vector4(0.15, 0.15, 0.146, 0)], [night, F.brocade(p.cloth)], {"from": 48.0, "to": 312.0, "n": 30, "steps": 3, "trim": rim, "band": 0.008, "cut": "points", "teeth": 5.0, "drop": -0.026, "bite": 2.0, "lining": F.satin(Color("b0248f"))})
	# Shoulder leaves behind, to cover the back.
	C.ring(b, Vector3(0, 0, CZ), I, 0.076, Vector2(0.112, 0.102), 7, 0.15, 0.1, "spear", [night, F.brocade(p.cloth)], rim, -34.0, 78.0, 282.0, {"edge": 0.006, "rows": 4, "bulge": 0.16}, true)
	# The breastplate, its foot cut like a wing's.
	var map := P.wrap(Vector2(0.128, 0.128), 0.0)
	var line := K.outline([Vector2(0, 0.056), Vector2(0.03, 0.078), Vector2(0.07, 0.092), Vector2(0.112, 0.074), Vector2(0.138, 0.03), Vector2(0.142, -0.022), Vector2(0.106, -0.012), Vector2(0.082, -0.058), Vector2(0.048, -0.04), Vector2(0.026, -0.086), Vector2(0, -0.118)])
	P.framed(b, map, line, 0.0085, 0.013, rim, steel, Vector2(0, -0.01), 0.7)
	for s: float in [-1.0, 1.0]:
		crack(b, map, [Vector2(s * 0.022, 0.002), Vector2(s * 0.044, 0.026), Vector2(s * 0.056, 0.018), Vector2(s * 0.082, 0.05), Vector2(s * 0.1, 0.05)], 0.0095, 0.0225, p.gem)
		crack(b, map, [Vector2(s * 0.022, -0.014), Vector2(s * 0.05, -0.012), Vector2(s * 0.062, -0.028), Vector2(s * 0.088, -0.018)], 0.0085, 0.0225, p.gem)
	crack(b, map, [Vector2(0, -0.034), Vector2(0.008, -0.058), Vector2(-0.006, -0.074), Vector2(0.0, -0.1)], 0.0095, 0.0235, p.gem)
	# The heart, held in four claws.
	var at: Vector3 = map.call(Vector3(0, -0.006, 0.018))
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		R.blade(b, at + Vector3(sin(a), cos(a), 0) * 0.046, Vector3(-sin(a), -cos(a), 0.18), Vector3(0, 0, 1), 0.034, 0.018, [steel, rim], rim, {"shape": "point", "rows": 3, "edge": 0.003})
	C.gem(b, at, I, Vector3(0.046, 0.064, 0.03), p.gem, rim, "diamond")


static func _robe(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var night := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.112, 0.102, HZ), Vector4(0.07, 0.124, 0.116, HZ), Vector4(-0.04, 0.142, 0.136, HZ), Vector4(-0.16, 0.176, 0.176, HZ)], [night, night, F.satin(p.violet)], {"from": 12.0, "to": 348.0, "n": 28, "steps": 3, "folds": 8.0, "deep": 0.05, "lining": F.satin(p.dark)})
	# Flames for a skirt: the longest thin away to smoke, those over them are bordered.
	for k in 13:
		var u := (k + 0.5) / 13.0
		var deg := lerpf(12.0, 348.0, u)
		var a := deg_to_rad(deg)
		var back := 0.5 - 0.5 * cos(a)
		var turn := C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.24 - 0.08 * back))
		C.petal(b, Vector3(sin(a) * 0.13, 0.05, cos(a) * 0.122 + HZ), turn, (0.255 if k % 2 == 0 else 0.3) + 0.055 * back, 0.112, "flame", [F.satin(p.dark), F.satin(p.violet), F.satin(p.smoke), F.satin((p.smoke as Color).lightened(0.35))], null, {"rows": 6, "bulge": 0.16, "sway": 0.03 if k % 2 == 0 else -0.03, "curl": 0.02})
	for k in 9:
		var deg := lerpf(34.0, 326.0, (k + 0.5) / 9.0)
		var a := deg_to_rad(deg)
		var back := 0.5 - 0.5 * cos(a)
		C.petal(b, Vector3(sin(a) * 0.136, 0.072, cos(a) * 0.128 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.26)), 0.18 + 0.05 * back, 0.112, "flame", [night, F.brocade(p.cloth), F.satin(p.violet)], rim, {"rows": 5, "edge": 0.0065, "bulge": 0.16, "sway": 0.018 if k % 2 == 0 else -0.018})
	# The cloth between the knees, runes burning down it.
	C.strip(b, C.fall(Vector3(0, 0.07, 0.112), I, 0.26, 0.09), Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.066, 0.05, u), [night, F.satin(p.dark)], {"trim": rim, "edge": 0.006, "bulge": 0.14, "end": "point", "tip": 0.05})
	for k in 3:
		var u: float = [0.24, 0.48, 0.72][k]
		var at := Vector3(0, 0.07 - 0.26 * u, 0.112 + 0.09 * u * u + 0.009)
		var tip := Basis(Vector3.RIGHT, 0.2 + 0.4 * u)
		C.gem(b, at, tip, Vector3(0.012, 0.03, 0.006), p.gem, null, "diamond")
		for s: float in [-1.0, 1.0]:
			C.gem(b, at + tip * Vector3(s * 0.0115, 0.005 if k != 1 else -0.006, 0), tip * Basis(Vector3.BACK, -s * (0.7 if k != 1 else 2.3)), Vector3(0.006, 0.02, 0.005), p.gem, null, "diamond")
	# Two pointed tassets of steel.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.08, 0.078, 0.098), C.down(Basis(Vector3.UP, s * 0.62) * Basis(Vector3.RIGHT, -0.3)), 0.165, 0.086, "spear", [steel.lightened(0.08), steel], rim, {"rows": 4, "edge": 0.0075, "bulge": 0.22, "sway": -s * 0.018})
		C.gem(b, Vector3(s * 0.094, 0.034, 0.125), Basis(Vector3.UP, s * 0.62) * Basis(Vector3.RIGHT, -0.3), Vector3(0.018, 0.034, 0.012), p.gem, rim, "diamond")
	C.robe(b, Vector3.ZERO, I, [Vector4(0.122, 0.13, 0.128, HZ + 0.004), Vector4(0.096, 0.138, 0.136, HZ + 0.003), Vector4(0.072, 0.138, 0.134, HZ)], [steel.lightened(0.1), steel, steel.darkened(0.1)], {"n": 26, "steps": 2, "trim": rim, "band": 0.0065, "cut": "front", "drop": 0.018})
	C.circlet(b, Vector3(0, 0.124, HZ + 0.004), I, Vector2(0.131, 0.129), 0.005, rim, null, 24)
	# The eye for a buckle, between two small horns.
	var at := Vector3(0, 0.088, 0.128)
	for s: float in [-1.0, 1.0]:
		_claw(b, p, at + Vector3(s * 0.02, 0.008, 0.004), [Vector3(s * 0.026, 0.006, 0.004), Vector3(s * 0.044, 0.024, 0.0), Vector3(s * 0.04, 0.048, 0.002)], 0.0115, 5)
	C.gem(b, at, I, Vector3(0.05, 0.034, 0.02), p.gem, rim, "diamond")


# --- Shoulders and boots -----------------------------------------------------------------------------

static func _arm(b: Dictionary, p: Dictionary, side: float) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var night := F.satin(p.cloth)
	var along := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.004, 0.004, -0.012)
	C.robe(b, at, along, [Vector4(0.036, 0.05, 0.05, 0), Vector4(-0.01, 0.057, 0.059, 0), Vector4(-0.13, 0.051, 0.054, 0)], [night, night, F.satin(p.dark)], {"n": 14, "steps": 3})
	# Flames of cloth from under the steel.
	for k in 5:
		var a := deg_to_rad(-68.0 + 34.0 * k)
		C.petal(b, at + along * Vector3(side * cos(a) * 0.05, 0.0, sin(a) * 0.05), along * C.down(Basis(Vector3.UP, side * PI * 0.5 - side * a) * Basis(Vector3.RIGHT, -0.24)), 0.135 - 0.012 * absf(k - 2.0), 0.056, "flame", [F.satin(p.dark), F.satin(p.violet), F.satin(p.smoke)], null, {"rows": 4, "sway": 0.012 * (1.0 if k % 2 == 0 else -1.0)})
	var lie := Basis(Vector3.BACK, -side * 0.34) * Basis(Vector3.UP, side * PI * 0.5)
	for k in 2:
		C.cap(b, Vector3(side * 0.01, -0.002 + 0.014 * k, -0.012), lie, Vector3(0.105, 0.092, 0.098) * (1.0 - 0.1 * k), 112.0, 88.0, -8.0 + 24.0 * k, [steel.lightened(0.1), steel, steel.darkened(0.08)], rim, 26.0, {"n": 12, "rows": 3, "band": 0.12, "flare": 0.12, "ridge": 0.05})
	# Three talons closing upwards.
	for k in 3:
		var z := [0.044, 0.0, -0.046][k] as float
		var big := 1.0 if k == 1 else 0.78
		_claw(b, p, Vector3(side * 0.07, 0.05, z - 0.01), [Vector3(side * 0.06, 0.02, z * 0.3) * big, Vector3(side * 0.108, 0.082, z * 0.4) * big, Vector3(side * 0.096, 0.17, z * 0.3) * big], 0.025 * big, 7)
	C.gem(b, Vector3(side * 0.082, 0.03, 0.06), Basis(Vector3.UP, side * 0.7) * Basis(Vector3.RIGHT, -0.2), Vector3(0.026, 0.04, 0.018), p.gem, rim, "diamond")


static func _boots(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var mid := Vector3(0, -0.01, -0.004)
	C.robe(b, mid, I, [Vector4(0.036, 0.056, 0.061, 0), Vector4(-0.02, 0.059, 0.065, 0), Vector4(-0.07, 0.053, 0.06, 0)], [F.satin(p.cloth), F.satin(p.dark)], {"n": 14, "steps": 2})
	C.robe(b, mid, I, [Vector4(0.03, 0.061, 0.067, 0), Vector4(-0.02, 0.062, 0.069, 0), Vector4(-0.056, 0.056, 0.064, 0)], [steel.lightened(0.08), steel], {"n": 18, "steps": 2, "trim": rim, "band": 0.006, "cut": "front", "drop": 0.016, "lining": F.satin(p.dark)})
	# The knee drawn up to a point, a crack down the shin.
	C.petal(b, mid + Vector3(0, 0.004, 0.07), Basis(Vector3.RIGHT, -0.04), 0.078, 0.066, "spear", [steel, steel.lightened(0.12)], rim, {"rows": 4, "edge": 0.0065, "bulge": 0.24, "both": true})
	C.gem(b, mid + Vector3(0, 0.026, 0.083), I, Vector3(0.018, 0.034, 0.012), p.gem, rim, "diamond")


static func _shoe(b: Dictionary, p: Dictionary, side: float) -> void:
	Fort.shoe(b, side, F.satin(p.cloth), p.metal, p.edge, {"sole": p.dark, "toe": 0.012})
	D.talons(b, Vector3(side * 0.01, -0.072, 0.128), 0.042, p.edge)


# --- Head -----------------------------------------------------------------------------------------------

const BROW := Vector3(0, 0.205, 0.004)


static func _horns(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var lean := Basis(Vector3.RIGHT, -0.14)
	var on := func(deg: float, y: float, out: float) -> Vector3:
		var a := deg_to_rad(deg)
		return BROW + lean * Vector3(sin(a) * out, y, cos(a) * (out - 0.01))
	C.circlet(b, BROW, lean, Vector2(0.192, 0.182), 0.0125, steel, null, 20, -84.0, 84.0)
	C.circlet(b, BROW + lean * Vector3(0, 0.012, 0), lean, Vector2(0.194, 0.184), 0.004, rim, null, 20, -84.0, 84.0)
	# The diadem: blades swept back from the third eye.
	for k in 7:
		var deg := (k - 3) * 15.0
		var tall: float = [0.05, 0.066, 0.084, 0.118, 0.084, 0.066, 0.05][k]
		C.petal(b, on.call(deg, 0.004, 0.197), lean * Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.BACK, -signf(deg) * 0.42), tall, 0.05 if k == 3 else 0.036, "spear", [steel, steel.lightened(0.16)], rim, {"both": true, "back": steel, "rows": 3, "edge": 0.0055, "bulge": 0.24})
	C.gem(b, on.call(0.0, 0.034, 0.211), lean, Vector3(0.034, 0.054, 0.02), p.gem, rim, "diamond")
	for s: float in [-1.0, 1.0]:
		# The great pair: back, up, and out again at the tips; rings of light in their grooves.
		var line := Tailor.curve([Vector3(s * 0.128, 0.226, 0.05), Vector3(s * 0.176, 0.3, 0.034), Vector3(s * 0.214, 0.39, -0.022), Vector3(s * 0.222, 0.486, -0.09), Vector3(s * 0.262, 0.572, -0.13), Vector3(s * 0.352, 0.62, -0.134)], 4)
		var fat := R.taper(line.size(), 0.046, 0.62)
		for i in fat.size():
			fat[i] = float(fat[i]) * (1.1 if i % 2 == 0 and i < 14 else 1.0)
		R.tube(b, line, fat, [F.metal(p.dark), F.metal(p.horn), steel, F.metal(Color("a878f0")), F.metal(Color("ff7ade")), F.metal(Color("ffd0f4"))], 9)
		for i in [3, 7, 11]:
			var along: Vector3 = ((line[i + 1] as Vector3) - line[i - 1]).normalized()
			var x := along.cross(Vector3.BACK).normalized()
			C.hoop(b, line[i], Basis(x, along.cross(x).normalized() * -1.0, along), float(fat[i]) * 1.02, 0.0042, p.gem, 0.0, 360.0, 10)
		C.circlet(b, Vector3(s * 0.13, 0.23, 0.05), Basis(Vector3.BACK, -s * 0.5), Vector2(0.047, 0.047), 0.007, rim, null, 12)
		# The lesser pair stands out beside them.
		var low := Tailor.curve([Vector3(s * 0.176, 0.222, -0.014), Vector3(s * 0.232, 0.244, -0.03), Vector3(s * 0.282, 0.294, -0.052), Vector3(s * 0.294, 0.372, -0.07)], 3)
		R.tube(b, low, R.taper(low.size(), 0.028, 0.7), [F.metal(p.dark), F.metal(p.horn), steel, F.metal(Color("ff7ade"))], 7, {"ring": 0.1})


# --- The back, without wings -------------------------------------------------------------------------------

## The spine the wings grow from: five vertebrae of steel round a second heart.
static func _spine(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var rim: Color = p.edge
	var turn := Basis(Vector3.UP, PI)
	for k in 5:
		var y := 0.066 - 0.04 * k
		var at := Vector3(0, y, -0.132 - 0.008 * sin(PI * k / 4.0))
		C.petal(b, at, turn * Basis(Vector3.RIGHT, 0.5), 0.05, 0.062 - 0.007 * absf(k - 1.5), "spear", [steel, steel.lightened(0.14)], rim, {"both": true, "rows": 3, "edge": 0.005, "bulge": 0.3})
		_claw(b, p, at, [Vector3(0, 0.012, -0.03), Vector3(0, 0.036, -0.05)], 0.0125, 5)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.016, 0.0, -0.145), turn * Basis(Vector3.BACK, s * 1.0), 0.112, 0.056, "flame", [steel, steel.lightened(0.1)], rim, {"rows": 4, "edge": 0.0055, "bulge": 0.2})
	C.gem(b, Vector3(0, 0.008, -0.156), turn, Vector3(0.044, 0.062, 0.026), p.gem, rim, "diamond")
