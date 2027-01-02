extends RefCounted
## The dark lord's Chatur set (ClassSuit): black, blood red and dark iron. He: a fitted long
## coat with a tall collar, raven feathers on his left shoulder, a thin crown of iron thorns
## low on the brow, clawed gauntlets. She: a queen in a corset, a diadem of thorns, a train
## of raven feathers. The scepter: an iron raven, its wings closed round a blood-red stone.

const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("77717f"), "edge": Color("b4adbd"), "cloth": Color("1d1823"), "gem": Color("d01426"),
	"dark": Color("2a2630"), "glow": Color("ff2a3c"), "blood": Color("b00e1e"), "wine": Color("5a0c1a"), "night": Color("39405e"), "coal": Color("131017")}
const PARTS := {"armor": ["belt", "chest", "pauldron", "bracer"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"scepter": 0.94}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _diadem(b, p) if girl else _crown(b, p)
		"chest":
			if girl:
				_brooch(b, p)
			else:
				_collar(b, p)
				_seal(b, p)
		"pauldron":
			if side > 0.0:
				_mantle(b, p, girl)
		"bracer": _gauntlet(b, p, side, girl)
		"belt":
			if girl:
				_train(b, p)
				_gown(b, p)
			else:
				_skirts(b, p)


# --- Shapes ------------------------------------------------------------------------------

## A briar of iron along [param path]: a stem [param r] thick, a thorn [param long] at every
## [param step]th point, each leaning on along the stem and out from the line of [param mid].
static func _briar(b: Dictionary, path: Array, r: float, ramp: Array, long: float, step: int, mid: Callable, tip: Variant = null, sides := 5) -> void:
	K.tube(b, path, [r], ramp, sides)
	var k := 0
	for i in range(1, path.size() - 1, step):
		var at: Vector3 = path[i]
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
		var out: Vector3 = (at - (mid.call(at) as Vector3)).normalized()
		var side := along.cross(out).normalized() * (0.75 if k % 2 == 0 else -0.75)
		_thorn(b, at, (out + side + along * 0.55).normalized(), long * (1.0 if k % 3 != 1 else 0.72), r * 1.25, ramp[0], tip if tip is Color else ramp[-1])
		k += 1


## One thorn, hooked a little on [param bend].
static func _thorn(b: Dictionary, at: Vector3, dir: Vector3, long: float, r: float, root: Color, tip: Color, bend := Vector3.ZERO, sides := 4) -> void:
	K.tube(b, [at, at + dir * long * 0.5 + bend * 0.3, at + dir * long + bend], [r, r * 0.55, 0.0], [root, root.lerp(tip, 0.4), tip], sides)


## A raven's feather from [param at] along [param dir], its face to [param normal]: black
## with a blue bloom to one side of its shaft, a pale line down it.
static func _feather(b: Dictionary, p: Dictionary, at: Vector3, dir: Vector3, normal: Vector3, long: float, wide: float, bend := Vector3.ZERO, red := 0.0, back := false) -> void:
	var coal := G.feather(p.coal)
	var night := G.feather((p.night as Color).lerp(p.blood, red))
	K.blade(b, at, dir, normal, long, wide, [coal, coal.lerp(night, 0.35), coal.lerp(night, 0.75), night], null, {"shape": "feather", "rows": 5, "ridge": 0.2, "bend": bend, "side": coal.lerp(night, 0.2), "back": back})


## A hanging cloth of two faces: [param spot] (u across 0..1, v down 0..1) says where it
## lies, [param out] (Callable of u) the way it looks there.
static func _cloth(b: Dictionary, spot: Callable, out: Callable, ramp: Array, lining: Array, trim: Color, size: Vector2, edge := 0.007, n := 5, m := 7, folds := 2.0) -> void:
	var eu := edge / size.x
	var ev := edge / size.y
	var us := [[0.0, 1], [eu, 1], [eu, 0]]
	for k in range(1, n):
		us.append([float(k) / n, 0])
	us.append_array([[1.0 - eu, 0], [1.0 - eu, 1], [1.0, 1]])
	var vs := []
	for k in m:
		vs.append([float(k) / m * (1.0 - ev), 0])
	vs.append_array([[1.0 - ev, 0], [1.0 - ev, 1], [1.0, 1]])
	for face: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		var outs := []
		for v: Array in vs:
			var line := []
			var tint := []
			var hints := []
			for u: Array in us:
				var way: Vector3 = out.call(u[0])
				line.append((spot.call(u[0], v[0]) as Vector3) + way * (0.0 if face > 0.0 else -0.0022))
				var fold := 0.5 - 0.5 * cos(TAU * folds * float(u[0]))
				var c: Color = trim if int(u[1]) + int(v[1]) > 0 else T.shade(ramp if face > 0.0 else lining, v[0])
				if int(u[1]) + int(v[1]) == 0:
					c = c.lightened(0.16 * (1.0 - fold)) if face > 0.0 else c.darkened(0.25 * fold)
				tint.append(c)
				hints.append(way * face)
			pts.append(line)
			cols.append(tint)
			outs.append(hints)
		H.grid(b, pts, cols, outs)


# --- Worn --------------------------------------------------------------------------------

## How far a crown is drawn in towards the brow: most heads are flatter there than round.
static func _brow(deg: float) -> float:
	return 0.017 * smoothstep(0.2, 1.0, cos(deg_to_rad(deg)))


## A strand of the crown: round the head, weaving in and out.
static func _strand(y: float, dip: float, turn: float, out: float, n := 54) -> Array:
	var line := []
	for k in n + 1:
		var deg := 360.0 * k / n
		var a := deg_to_rad(deg)
		line.append(ClassSuit.skull(deg, y - dip * (0.5 + 0.5 * cos(a)) + 0.0075 * sin(a * 7.0 + turn), out - _brow(deg) + 0.004 * cos(a * 7.0 + turn)))
	return line


static func _crown(b: Dictionary, p: Dictionary) -> void:
	var axis := func(at: Vector3) -> Vector3: return Vector3(0, at.y, 0)
	for k in 2:
		_briar(b, _strand(0.228, 0.032, PI * k, 0.008), 0.0042, [p.metal, p.edge, p.metal], 0.021, 4, axis, p.edge)
	# The long thorns over the brow.
	for k in 7:
		var deg := (k - 3) * 17.0
		var at := ClassSuit.skull(deg, 0.2 + 0.0018 * absf(k - 3.0), 0.01 - _brow(deg))
		var out := Vector3(at.x, 0, at.z).normalized()
		_thorn(b, at, (Vector3.UP + out * 0.24).normalized(), [0.056, 0.03, 0.042, 0.026][absi(k - 3)], 0.0058, p.metal, p.edge, out * -0.007, 5)
	K.stone(b, ClassSuit.skull(0, 0.196, 0.0), Basis.IDENTITY, Vector3(0.0092, 0.0135, 0.009), p.gem, p.metal, "oval")


## Hers stands: a diadem of thorns rising to the middle, a stone let down on her brow.
static func _diadem(b: Dictionary, p: Dictionary) -> void:
	var axis := func(at: Vector3) -> Vector3: return Vector3(0, at.y, 0)
	_briar(b, _strand(0.226, 0.022, 0.0, 0.006), 0.0036, [p.metal, p.edge, p.metal], 0.014, 6, axis, p.edge)
	for k in 9:
		var j := absf(k - 4.0)
		var deg := (k - 4) * 15.0
		var at := ClassSuit.skull(deg, 0.204 + 0.0016 * j, 0.007 - _brow(deg))
		var out := Vector3(at.x, 0, at.z).normalized()
		var tall: float = [0.1, 0.05, 0.074, 0.036, 0.05][int(j)]
		var lean := Vector3(-signf(k - 4.0) * 0.008, 0, 0) - out * 0.01
		K.blade(b, at, (Vector3.UP + out * 0.12).normalized(), out, tall, 0.017 if int(j) % 2 == 0 else 0.011, [p.metal, p.edge], null, {"shape": "flame", "rows": 5, "ridge": 0.45, "bend": lean / tall, "back": true})
		if int(j) % 2 == 0:
			K.stone(b, at + Vector3(0, 0.011, 0) + out * 0.005, Basis.looking_at(-out), Vector3(0.0062, 0.008, 0.006) * (1.25 if j == 0.0 else 1.0), p.gem, p.metal, "round")
	K.stone(b, ClassSuit.skull(0, 0.176, -0.006), Basis.IDENTITY, Vector3(0.0085, 0.013, 0.008), p.gem, p.metal, "drop")


## The collar stands behind his jaw: two wings of black lined in blood, a notch behind.
static func _collar(b: Dictionary, p: Dictionary) -> void:
	var high := func(deg: float) -> float:
		var a := absf(wrapf(deg, -180.0, 180.0))
		return 0.014 + 0.094 * smoothstep(44.0, 84.0, a) * (1.0 - 0.56 * smoothstep(90.0, 180.0, a))
	K.standing(b, Vector3(0, 0.125, 0.004), Basis.IDENTITY, Vector2(0.084, 0.07), 46.0, 314.0, 36.0, 0.16, high, [G.satin(p.coal), G.satin(p.cloth), G.satin((p.cloth as Color).lerp(p.night, 0.5))], p.blood, p.metal, 0.0042, 36, 3)


## His seal on the lapel: a stone in four short thorns, its pin run back through the cloth.
static func _seal(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0.062, 0.05, 0.06)
	var face := Basis(Vector3.UP, 0.4)
	K.tube(b, [at - Vector3(0.004, 0.006, 0.046), at], [0.009, 0.013], [p.coal, p.metal], 6)
	for k in 4:
		var a := PI * 0.5 * k
		_thorn(b, at, face * Vector3(sin(a), cos(a), 0.1), 0.026 if k != 2 else 0.036, 0.0058, p.metal, p.edge)
	K.stone(b, at + face.z * 0.002, face, Vector3(0.0115, 0.0115, 0.009), p.gem, p.metal, "round")


## At her heart a small raven of iron, wings up, a stone in its breast.
static func _brooch(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.062, 0.067)
	# (A knot of black satin behind it: not every chest is as full.)
	K.tube(b, [at + Vector3(0, -0.022, -0.062), at + Vector3(0, -0.01, -0.024), at - Vector3(0, 0, 0.002)], [0.028, 0.028, 0.015], [p.cloth, p.cloth, p.dark], 8)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var a := deg_to_rad(30.0 + 30.0 * k)
			K.blade(b, at + Vector3(s * 0.006, 0, -0.001 * k), Vector3(s * sin(a), cos(a), -0.16), Vector3.BACK, [0.04, 0.054, 0.05, 0.036][k], 0.0165, [p.metal, p.edge], null, {"shape": "feather", "rows": 4, "ridge": 0.3, "bend": Vector3(0, 0.12, -0.12)})
	K.blade(b, at, Vector3(0, -1, -0.05), Vector3.BACK, 0.052, 0.02, [p.metal, p.edge], null, {"shape": "spear", "rows": 4, "ridge": 0.3})
	K.stone(b, at + Vector3(0, 0, 0.003), Basis.IDENTITY, Vector3(0.014, 0.0185, 0.011), p.gem, p.metal, "oval")


## Raven feathers on his left shoulder, three rows falling over the arm from a clasp of thorns.
static func _mantle(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var d := Vector3(0.5, -0.86, 0.0).normalized()
	var x := Vector3(0.86, 0.5, 0.0).normalized()
	var z := Vector3.BACK
	var rows := [[0.01, 0.045, 0.12, 9, 118.0], [-0.016, 0.046, 0.102, 8, 112.0], [-0.04, 0.04, 0.084, 7, 104.0], [-0.058, 0.027, 0.062, 5, 90.0]]
	if girl:
		rows = [[0.0, 0.042, 0.096, 7, 104.0], [-0.028, 0.039, 0.08, 6, 96.0], [-0.052, 0.027, 0.058, 5, 84.0]]
	for i in rows.size():
		var q: Array = rows[i]
		for k in int(q[3]):
			var a := deg_to_rad(lerpf(-float(q[4]), float(q[4]), float(k) / (int(q[3]) - 1)))
			var out := (x * cos(a) + z * sin(a)).normalized()
			var long: float = float(q[2]) * (0.86 + 0.14 * cos(a * 1.0)) * (1.0 if k % 2 == i % 2 else 0.88)
			_feather(b, p, d * float(q[0]) + out * (float(q[1]) + 0.003 * i), d * 0.94 + out * lerpf(0.1, 0.24, i / 3.0), out, long, 0.042, -out * 0.12 + d * 0.04, 0.85 if (k + i) % 4 == 0 else 0.0)
	# The clasp.
	var at := d * -0.05 + x * 0.03 + z * 0.036
	var face := Basis.looking_at(-(x * 0.5 + z * 0.8 - d * 0.5).normalized())
	for k in 6:
		var a := TAU * k / 6.0
		_thorn(b, at, face * Vector3(sin(a), cos(a), 0.15), 0.026 if k % 2 == 0 else 0.018, 0.0055, p.metal, p.edge, Vector3.ZERO, 5)
	K.stone(b, at + face.z * 0.004, face, Vector3(0.011, 0.014, 0.011), p.gem, p.metal, "oval")


## Three short spines on the outside of each gauntlet, rooted in the arm: a slight arm
## shows more of them, a stout one only their tips.
static func _gauntlet(b: Dictionary, p: Dictionary, side: float, girl: bool) -> void:
	for k in 3:
		K.blade(b, Vector3(side * -0.012, -0.012 - 0.019 * k, 0.002), Vector3(side * 1.0, 0.62, 0.0), Vector3.BACK, (0.058 if girl else 0.068) - 0.006 * k, 0.021, [p.metal, p.metal, p.edge], null, {"shape": "fang", "rows": 5, "ridge": 0.4, "bend": Vector3(-side * 0.1, 0.22, 0.0), "back": true})


## The coat's skirts: four long panels from the belt, lined in blood, open before the legs.
static func _skirts(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		for q in [[178.0, 131.0, 0.29, 0.045], [127.0, 74.0, 0.235, 0.03]]:
			var from: float = q[0]
			var to: float = q[1]
			var long: float = q[2]
			var kick: float = q[3]
			var way := func(u: float) -> Vector3:
				var a := deg_to_rad(lerpf(from, to, u))
				return Vector3(s * sin(a), 0.1, cos(a)).normalized()
			var spot := func(u: float, v: float) -> Vector3:
				var a := deg_to_rad(lerpf(from, to, u))
				var out := kick * v + 0.012 * sin(minf(v * 3.0, 1.0) * PI * 0.5) + 0.006 * cos(TAU * 2.0 * u) * v
				var deep := 0.082 if cos(a) < 0.0 else 0.112
				# Each hem falls to a point.
				var fall := long * (1.0 - 0.17 * absf(u * 2.0 - 1.0) * smoothstep(0.3, 1.0, v))
				return Vector3(s * sin(a) * (0.113 + out), 0.118 - fall * v, cos(a) * (deep + out) + 0.008)
			var cloth := G.satin(p.cloth)
			_cloth(b, spot, way, [cloth.lerp(p.night, 0.22), cloth, cloth.lerp(p.wine, 0.5)], [p.wine, p.blood, p.blood], p.metal, Vector2(0.11, long), 0.0058)
			# A briar stitched up the cloth, its thorns flat on it.
			var face: Vector3 = way.call(0.5)
			var line := []
			for k in 12:
				line.append((spot.call(0.5 + 0.13 * sin(k * 1.15), lerpf(0.9, 0.34, k / 11.0)) as Vector3) + face * 0.003)
			K.tube(b, line, [0.0028], [p.blood], 4)
			for k in range(1, 11):
				var along: Vector3 = ((line[k + 1] as Vector3) - line[k - 1]).normalized()
				_thorn(b, line[k], (along * 0.7 + along.cross(face) * (1.0 if k % 2 == 0 else -1.0)).normalized(), 0.015, 0.0034, p.blood, p.blood)


## Over her hips, two narrow falls of blood red, longer on the right, lined in black.
static func _gown(b: Dictionary, p: Dictionary) -> void:
	for q in [[-1.0, 0.3, 124.0, 76.0], [1.0, 0.2, 118.0, 78.0]]:
		var s: float = q[0]
		var long: float = q[1]
		var way := func(u: float) -> Vector3:
			var a := deg_to_rad(lerpf(q[2], q[3], u))
			return Vector3(s * sin(a), 0.1, cos(a)).normalized()
		var spot := func(u: float, v: float) -> Vector3:
			var a := deg_to_rad(lerpf(q[2], q[3], u))
			var out := 0.046 * v + 0.012 * sin(minf(v * 3.0, 1.0) * PI * 0.5) + 0.006 * cos(TAU * 2.0 * u) * v
			var fall := long * (1.0 - 0.34 * u * smoothstep(0.2, 1.0, v))
			return Vector3(s * sin(a) * (0.112 + out), 0.118 - fall * v, cos(a) * (0.1 + out) + 0.008)
		var red := G.satin(p.blood)
		_cloth(b, spot, way, [red.darkened(0.25), red, red.lerp(p.wine, 0.6)], [p.coal, p.coal, p.wine], p.metal, Vector2(0.1, long), 0.0058)


## Her train: long raven feathers from the back of her belt, blood red among the black.
static func _train(b: Dictionary, p: Dictionary) -> void:
	for row in 3:
		var n: int = [7, 6, 5][row]
		for k in n:
			var u := float(k) / (n - 1) * 2.0 - 1.0
			var a := deg_to_rad(180.0 - u * [62.0, 54.0, 46.0][row])
			var out := Vector3(sin(a), 0, cos(a))
			var long: float = [0.3, 0.215, 0.14][row] * (1.0 - 0.26 * u * u)
			var at := Vector3(out.x * 0.109, 0.118 + 0.002 * row, out.z * 0.074 + 0.004) + out * (0.003 * row)
			_feather(b, p, at, Vector3.DOWN + out * (0.24 + 0.05 * row), out, long, 0.056 - 0.004 * row, out * 0.05, 0.9 if (k + row) % 3 == 1 else 0.0, true)


# --- The raven scepter -------------------------------------------------------------------

const ORB := Vector3(0, 0.88, 0.02)


static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var coal: Color = G.metal(Color("3a3542"))
	var red: Color = p.wine
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, [
		[0.75, 0.0, m], [0.745, 0.05, e], [0.725, 0.056, m], [0.7, 0.036, m], [0.67, 0.032, coal], [0.64, 0.044, e], [0.62, 0.044, m], [0.6, 0.03, coal],
		[0.2, 0.027, coal], [0.15, 0.032, coal], [0.15, 0.044, m], [0.135, 0.052, e], [0.115, 0.046, m], [0.1, 0.038, m], [0.1, 0.038, red], [0.05, 0.043, p.blood], [0.0, 0.039, red], [-0.05, 0.043, p.blood], [-0.1, 0.038, red],
		[-0.1, 0.038, m], [-0.115, 0.048, e], [-0.135, 0.046, m], [-0.15, 0.032, coal], [-0.3, 0.027, coal], [-0.31, 0.044, m], [-0.33, 0.052, e], [-0.35, 0.04, m], [-0.4, 0.026, m], [-0.5, 0.0, e]], 9)
	# A briar winding up the shaft.
	var line := []
	for k in 41:
		var u := k / 40.0
		var a := TAU * 2.6 * u
		line.append(Vector3(sin(a) * 0.04, lerpf(0.17, 0.62, u), cos(a) * 0.04))
	_briar(b, line, 0.0095, [m, e, m], 0.05, 4, func(at: Vector3) -> Vector3: return Vector3(0, at.y, 0), e, 5)
	# The stone, in four talons.
	var gem := G.gem(p.gem)
	A.ball(b, ORB, Basis.IDENTITY, Vector3(0.1, 0.125, 0.1), [gem.lightened(0.35), gem.lightened(0.08), gem, gem.darkened(0.35)], false, 12, 8)
	K.talons(b, ORB - Vector3(0, 0.012, 0), Basis.IDENTITY, 0.113, 4, 112.0, 0.02, [m, m, e], PI * 0.25)
	_raven(b, p)


static func _raven(b: Dictionary, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var coal := G.metal(Color("3a3542"))
	var ink := G.metal(Color("625c70"))
	# The body behind the stone, the breast over it, hackles at the throat.
	A.ball(b, Vector3(0, 0.98, -0.085), Basis(Vector3.RIGHT, 0.5), Vector3(0.075, 0.15, 0.08), [ink, coal, coal], false, 10, 7)
	K.tube(b, T.curve([Vector3(0, 1.04, -0.075), Vector3(0, 1.13, -0.045), Vector3(0, 1.185, 0.01)], 3), [0.062, 0.058, 0.054, 0.05, 0.048, 0.046, 0.046], [coal, ink], 9)
	for k in 7:
		var a := deg_to_rad((k - 3) * 26.0)
		K.blade(b, Vector3(sin(a) * 0.045, 1.1 + 0.012 * absf(k - 3.0), -0.03 + cos(a) * 0.045), Vector3(sin(a) * 0.55, -1, 0.42 * cos(a)), Vector3(sin(a), 0.25, cos(a)), 0.105 - 0.01 * absf(k - 3.0), 0.045, [coal, ink, e], null, {"shape": "spear", "rows": 4, "ridge": 0.25})
	# The head, looking ahead and down over the stone.
	var look := Basis(Vector3.RIGHT, 0.3)
	var at := Vector3(0, 1.215, 0.03)
	A.ball(b, at, look, Vector3(0.05, 0.05, 0.066), [ink.lightened(0.1), ink, coal], false, 10, 6)
	K.tube(b, T.curve([at + look * Vector3(0, 0.008, 0.045), at + look * Vector3(0, 0.01, 0.1), at + look * Vector3(0, -0.004, 0.15), at + look * Vector3(0, -0.032, 0.178)], 2), [0.034, 0.031, 0.027, 0.022, 0.016, 0.009, 0.0], [ink, m, e], 7)
	K.tube(b, [at + look * Vector3(0, -0.022, 0.04), at + look * Vector3(0, -0.034, 0.09), at + look * Vector3(0, -0.04, 0.132)], [0.022, 0.016, 0.0], [coal, m], 6)
	for s: float in [-1.0, 1.0]:
		T.turn(b, at + look * Vector3(s * 0.043, 0.014, 0.03), look * Basis(Vector3.BACK, -s * PI * 0.5), [Vector2(0.0, 0.012), Vector2(0.01, 0.005), Vector2(0.013, -0.004)], [p.glow, p.glow], 6, true)
		K.blade(b, at + look * Vector3(s * 0.03, 0.034, 0.045), look * Vector3(s * 0.12, 0.3, -1), look * Vector3(s * 0.7, 1, 0), 0.095, 0.03, [m, e], null, {"shape": "flame", "rows": 4, "ridge": 0.3, "bend": Vector3(0, 0.18, 0)})
		# A wing flung open: up from the shoulder to its wrist, then out to the tip.
		var bone := T.curve([Vector3(s * 0.04, 1.05, -0.07), Vector3(s * 0.1, 1.13, -0.08), Vector3(s * 0.158, 1.27, -0.06), Vector3(s * 0.212, 1.35, -0.035), Vector3(s * 0.268, 1.34, -0.01)], 3)
		K.tube(b, bone, [0.03, 0.032, 0.033, 0.033, 0.032, 0.031, 0.03, 0.029, 0.027, 0.024, 0.02, 0.015, 0.008], [coal, ink, m, e], 7)
		# The quills fan from beside the stone to the sky, every tip curling round towards it.
		for k in 8:
			var u := k / 7.0
			var root: Vector3 = bone[int(lerpf(2.0, 12.0, u))]
			var a := deg_to_rad(lerpf(10.0, 122.0, pow(u, 1.25)))
			var dir := Vector3(s * sin(a), -cos(a), 0.1)
			var curl := Vector3(-s * 0.24 * (1.0 - u), -0.1 - 0.16 * u, 0.1)
			K.blade(b, root + Vector3(0, 0, -0.005 * (7 - k)), dir, Vector3(s * 0.25, 0.1, 1), [0.3, 0.36, 0.4, 0.42, 0.4, 0.35, 0.29, 0.21][k], 0.102, [coal, ink, m], e, {"shape": "feather", "rows": 5, "ridge": 0.16, "edge": 0.0065, "bend": curl, "back": true})
		for k in 5:
			var u := k / 4.0
			var root: Vector3 = bone[3 + k * 2]
			var a := deg_to_rad(lerpf(8.0, 84.0, u))
			K.blade(b, root + Vector3(0, 0.004, 0.016), Vector3(s * sin(a), -cos(a), 0.1), Vector3(s * 0.25, 0.1, 1), 0.15 + 0.03 * sin(u * PI), 0.074, [p.wine, p.blood], m, {"shape": "feather", "rows": 4, "ridge": 0.2, "edge": 0.006})
	# The tail, behind the shaft.
	for k in 3:
		var a := (k - 1) * 0.3
		K.blade(b, Vector3((k - 1) * 0.02, 0.87, -0.11 - 0.006 * absf(k - 1.0)), Vector3(sin(a), -cos(a), -0.1), Vector3(0, 0, -1), 0.32 - 0.05 * absf(k - 1.0), 0.07, [coal, ink], e, {"shape": "feather", "rows": 4, "ridge": 0.2, "edge": 0.005})
