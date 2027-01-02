extends RefCounted
## The bard's Chatur set (ClassSuit): a performer of the court, in cream, rose and rose gold.
## He: a tailcoat with rose-lined swallowtails, a velvet beret worn aslant under one long
## plume, a rose in his lapel. She: a short evening dress, its train of petals behind, a
## laurel of roses. The lute is a rose-heart: heart-shaped, carved in rose gold.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("f0a78d"), "edge": Color("ffc8ae"), "cloth": Color("ff88ac"), "gem": Color("ff6fa4"),
	"dark": Color("5c2a3c"), "glow": Color("ffc4dc"), "cream": Color("fff1dc"), "deep": Color("d64a72"), "blush": Color("ffc2cb"), "warm": Color("f4d2b6"), "dusk": Color("d2708b"), "plum": Color("8c4058"), "umber": Color("5b384c")}
const PARTS := {"armor": ["belt", "chest"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
## (1.1667 puts the rosette drawn at ROSE on WeaponKit.LUTE_ROSETTE.)
const ARMS := {"lute": 1.16667}
const ROSE := Vector3(0, -0.3, 0.03)


static func draw(b: Dictionary, part: String, p: Dictionary, _side: float, girl: bool) -> void:
	match part:
		"helm": _laurel(b, p) if girl else _beret(b, p)
		"belt": _train(b, p) if girl else _tails(b, p)
		"chest":
			if girl:
				_brooch(b, p)
			else:
				_boutonniere(b, p)


# --- Shapes ------------------------------------------------------------------------------

## A rose facing the basis' +z: whorls of petals round a curled heart, each rolled out at its
## lip. [param fine] 0..2: how many whorls and how smooth.
static func _rose(b: Dictionary, at: Vector3, basis: Basis, r: float, ramp: Array, fine := 2, trim: Variant = null) -> void:
	var whorls: Array = [[5, 1.0, 0.0, 0.34], [5, 0.74, 0.2, 0.46], [4, 0.5, 0.34, 0.56], [3, 0.28, 0.44, 0.62]]
	if fine == 1:
		whorls = [[5, 1.0, 0.0, 0.34], [4, 0.66, 0.24, 0.5], [3, 0.34, 0.4, 0.6]]
	elif fine == 0:
		whorls = [[5, 1.0, 0.0, 0.32], [3, 0.52, 0.26, 0.54]]
	var n := 4 if fine == 2 else 2
	for w in whorls.size():
		var q: Array = whorls[w]
		var count: int = q[0]
		var far: float = q[1]
		for k in count:
			var mid := TAU * (k + 0.5 * (w % 2)) / count + 0.35 * w
			var half := PI / count * 1.34
			var pts := []
			var cols := []
			var outs := []
			for row in 4:
				var v := row / 3.0
				var line := []
				var tint := []
				var out := []
				for j in n + 1:
					var x := float(j) / n * 2.0 - 1.0
					var a := mid + x * half * lerpf(0.72, 1.0, v)
					var lip := 1.0 - 0.17 * x * x * v
					# Out of the heart, up, and over at the lip.
					var out_r: float = far * [0.22, 0.66, 0.9, 1.04][row] * lip
					var z: float = float(q[2]) + float(q[3]) * [0.0, 0.28, 0.42, 0.34][row] - 0.1 * far * x * x
					var d := Vector3(sin(a), cos(a), 0)
					line.append(at + basis * (d * out_r + Vector3(0, 0, z)) * r)
					var c := T.shade(ramp, clampf(v * 0.8 + 0.22 * (1.0 - far), 0.0, 1.0))
					if row == 3:
						c = trim if trim is Color else c.lightened(0.16)
					tint.append(c.darkened(0.1 * absf(x)))
					out.append(basis * (Vector3(0, 0, 1) - d * 0.35))
				pts.append(line)
				cols.append(tint)
				outs.append(out)
			H.grid(b, pts, cols, outs)
	var heart := float(whorls[-1][2]) + 0.22
	C.turn(b, at + basis.z * r * heart, basis * Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.0, r * 0.1), Vector2(r * 0.1, r * 0.06), Vector2(r * 0.17, -r * 0.1)], [(ramp[-1] as Color), ramp[0]], 6)


## A rose leaf from [param at] along [param dir], its face to [param normal].
static func _leaf(b: Dictionary, at: Vector3, dir: Vector3, normal: Vector3, long: float, p: Dictionary, bend := Vector3.ZERO) -> void:
	K.blade(b, at, dir, normal, long, long * 0.62, [p.metal, p.edge, (p.edge as Color).lightened(0.15)], null, {"shape": "spear", "rows": 4, "ridge": 0.2, "bend": bend})


## A hanging cloth of two faces: [param spot] (u across 0..1, v down 0..1) says where it
## lies. Outside in [param ramp], inside in [param lining], [param trim] sewn round it.
static func _cloth(b: Dictionary, spot: Callable, out: Vector3, ramp: Array, lining: Array, trim: Color, size: Vector2, edge := 0.006, n := 5, m := 8, folds := 2.0) -> void:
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
		for v: Array in vs:
			var line := []
			var tint := []
			for u: Array in us:
				line.append((spot.call(u[0], v[0]) as Vector3) + out * (0.0 if face > 0.0 else -0.0022))
				var fold := 0.09 - 0.09 * cos(TAU * folds * float(u[0]))
				var c: Color = trim if int(u[1]) + int(v[1]) > 0 else T.shade(ramp if face > 0.0 else lining, v[0]).darkened(fold)
				tint.append(c)
			pts.append(line)
			cols.append(tint)
		H.grid(b, pts, cols, out * face)


## A long soft plume along [param path]: barbs laid close down both sides of its shaft, curling
## over at their ends. Its face turns from [param flat0] at the root to [param flat1].
static func _plume(b: Dictionary, path: Array, wide: float, ramp: Array, flat0: Vector3, flat1: Vector3, shaft: Color, barbs := 32) -> void:
	var n := path.size() - 1
	for side: float in [-1.0, 1.0]:
		for k in barbs:
			var u := lerpf(0.06, 1.0, float(k) / (barbs - 1))
			var i := mini(int(u * n), n - 1)
			var at: Vector3 = (path[i] as Vector3).lerp(path[i + 1], u * n - i)
			var along: Vector3 = ((path[i + 1] as Vector3) - path[i]).normalized()
			var flat := flat0.lerp(flat1, smoothstep(0.0, 0.6, u))
			var across := along.cross(flat).normalized() * side
			var face := across.cross(along).normalized() * side
			# Short at the root, full at two thirds, closing round the tip.
			var long := wide * (0.3 + 0.7 * smoothstep(0.0, 0.5, u)) * (1.0 - 0.28 * smoothstep(0.75, 1.0, u)) * (0.88 + 0.12 * sin(k * 2.4))
			var out := (across * lerpf(1.0, 0.35, smoothstep(0.7, 1.0, u)) + along * lerpf(0.5, 1.25, u)).normalized()
			var c := T.shade(ramp, u)
			var pts := []
			var cols := []
			for row in 4:
				var v: float = [0.0, 0.4, 0.78, 1.0][row]
				var mid := at + out * long * v + along * long * 0.22 * v * v - face * long * (0.1 * v + 0.34 * v * v)
				var half: float = wide * [0.05, 0.13, 0.11, 0.0][row]
				pts.append([mid - along * half, mid + face * half * 0.35, mid + along * half])
				var tone := c.lightened(0.1 * v)
				cols.append([tone.darkened(0.14), tone, tone.darkened(0.03)])
			H.grid(b, pts, cols, face)
	K.tube(b, path, K.taper(path.size(), wide * 0.045, 0.6, 0.0008), [shaft], 4)


# --- Worn --------------------------------------------------------------------------------

## The height his beret's band runs at, [param deg] round his head: high on his left.
static func _brim(deg: float) -> float:
	return 0.222 + 0.042 * sin(deg_to_rad(deg + 12.0))


## How far headgear is drawn in towards the brow: most heads are flatter there than round.
static func _ahead(deg: float) -> float:
	return 0.01 * smoothstep(0.2, 1.0, cos(deg_to_rad(deg)))


static func _beret(b: Dictionary, p: Dictionary) -> void:
	var plum := G.satin(p.umber)
	var velvet := [plum.darkened(0.35), plum.darkened(0.16), plum, plum.lightened(0.14), plum.lightened(0.06), plum, plum.darkened(0.1)]
	var top := Vector3(-0.03, 0.354, -0.016)
	var n := 48
	var pts := []
	var cols := []
	var outs := []
	for k in n + 1:
		var deg := 360.0 * k / n
		var a := deg_to_rad(deg)
		var out := Vector3(sin(a), 0, cos(a))
		# It slumps to his right and back.
		var low := 0.5 - 0.5 * sin(a + 0.45)
		var foot := ClassSuit.skull(deg, _brim(deg), 0.011 - _ahead(deg))
		var puff := lerpf(0.015, 0.031, low)
		var gather := 0.005 * cos(a * 9.0 + 0.6) * (0.6 + 0.4 * low)
		var sag := 0.009 * low * sin(a * 3.0)
		var ring := T.curve([foot, foot + out * (puff + gather) + Vector3(0, 0.014, 0), foot + out * (puff * 0.8 + gather * 0.8) + Vector3(0, lerpf(0.03, 0.06, low) + sag, 0), Vector3(out.x * 0.092, lerpf(0.344, 0.33, low) + sag, out.z * 0.092) + top * Vector3(0.7, 0, 0.7), top + out * 0.03 + Vector3(0, -0.003, 0), top], 3)
		for i in ring.size():
			if k == 0:
				pts.append([])
				cols.append([])
				outs.append([])
			var q: Vector3 = ring[i]
			# (Never under his hair.)
			var flat := Vector2(q.x, q.z)
			var hair := ClassSuit.skull(0, q.y, 0.02).z if q.y < 0.33 else 0.0
			if flat.length() < hair:
				flat = flat.normalized() * hair
			var u := float(i) / (ring.size() - 1)
			pts[i].append(Vector3(flat.x, q.y, flat.y))
			cols[i].append(T.shade(velvet, u).darkened((0.5 - 0.5 * cos(a * 9.0 + 0.6)) * (1.0 - smoothstep(0.1, 0.7, u)) * 0.3))
			outs[i].append(out + Vector3(0, 0.3 + u * 1.4, 0))
	H.grid(b, pts, cols, outs)
	# A band turned in under the brim, close to any head of hair; its edge bound in gold.
	var band := []
	var under := [[], []]
	var dim := [[], []]
	for k in 41:
		var deg := 360.0 * k / 40.0
		band.append(ClassSuit.skull(deg, _brim(deg) - 0.001, 0.012 - _ahead(deg)))
		under[0].append(band[-1])
		under[1].append(ClassSuit.skull(deg, _brim(deg) + 0.012, -0.034))
		for i in 2:
			dim[i].append((p.umber as Color).darkened(0.35 + 0.25 * i))
	H.grid(b, under, dim, Vector3.DOWN)
	K.tube(b, band, [0.0082], [p.dusk, p.cloth, p.dusk, p.cloth, p.dusk], 6)
	T.horn(b, [top + Vector3(0, -0.006, 0), top + Vector3(0.002, 0.008, 0), top + Vector3(0.006, 0.015, 0)], [0.006, 0.0045, 0.003], [velvet[2], velvet[3]], false, 5)
	# The brooch over his left brow, the plume rising from it and back over his shoulder.
	var at := ClassSuit.skull(46, _brim(46) + 0.018, 0.026)
	var face := Basis.looking_at(-Vector3(sin(deg_to_rad(46)), 0.12, cos(deg_to_rad(46))))
	var path := T.curve([at, at + Vector3(0.028, 0.05, -0.03), at + Vector3(0.046, 0.088, -0.086), at + Vector3(0.04, 0.094, -0.15), at + Vector3(0.026, 0.066, -0.21), at + Vector3(0.016, 0.026, -0.235)], 4)
	_plume(b, path, 0.066, [p.cream, p.cream, p.cream, p.blush], Vector3(0.45, 0.35, 0.85), Vector3(0.85, 0.5, -0.1), p.edge)
	for s: float in [-1.0, 1.0]:
		_leaf(b, at, face * Vector3(s, 0.1 - 0.5 * s, 0), face.z, 0.046, p)
	_rose(b, at + face.z * 0.004, face, 0.026, _petal(p, 0), 2)


## The tones of a rose from its heart out: 0 rose, 1 pale, 2 deep.
static func _petal(p: Dictionary, tone: int) -> Array:
	var deep: Color = p.deep
	return [[deep.darkened(0.42), deep, p.cloth, p.blush], [deep.darkened(0.1), p.cloth, p.blush, p.cream], [deep.darkened(0.6), deep.darkened(0.25), deep, p.cloth]][tone]


static func _boutonniere(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0.062, 0.05, 0.058)
	# (Its stem runs back through the lapel: not every chest is as full.)
	K.tube(b, [at - Vector3(0.004, 0.006, 0.045), at - Vector3(0, 0, 0.001)], [0.008, 0.012], [p.metal, p.edge], 6)
	var face := Basis.looking_at(-Vector3(0.45, 0.12, 1).normalized())
	for d: Vector2 in [Vector2(-0.9, -0.5), Vector2(0.2, -1.0), Vector2(0.95, -0.2)]:
		_leaf(b, at, face * Vector3(d.x, d.y, 0), face.z, 0.032, p)
	_rose(b, at + face.z * 0.002, face, 0.0195, _petal(p, 2), 2)


## The one great rose of her dress, at her heart.
static func _brooch(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.058, 0.064)
	# (A knot of the same silk behind it: not every chest is as full.)
	K.tube(b, [at + Vector3(0, -0.02, -0.06), at + Vector3(0, -0.01, -0.024), at - Vector3(0, 0, 0.004)], [0.03, 0.03, 0.02], [p.plum, p.dusk, p.dusk], 8)
	var face := Basis(Vector3.RIGHT, -0.16)
	for s: float in [-1.0, 1.0]:
		_leaf(b, at, face * Vector3(s, 0.34, 0), face.z, 0.058, p)
		_leaf(b, at, face * Vector3(s, -0.45, 0), face.z, 0.048, p)
	_rose(b, at + face.z * 0.003, face, 0.034, _petal(p, 0), 2)


## The coat's swallowtails, lined in rose, a button at the head of each.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var spot := func(u: float, v: float) -> Vector3:
			# Out from the vent at the middle, its outer edge cut away to the point.
			var wide := lerpf(0.098, 0.112, v) * (1.0 - 0.46 * smoothstep(0.3, 1.0, v))
			var x := 0.002 + 0.02 * v + wide * u
			var long := 0.285 * (1.0 - 0.36 * pow(u, 1.4))
			var z := -0.07 - 0.03 * sin(minf(v * 3.2, 1.0) * PI * 0.5) * (1.0 - 0.5 * u) - 0.034 * v - 0.014 * v * v + 4.2 * x * x * (1.0 - 0.6 * v) + 0.005 * cos(TAU * 2.0 * u) * v
			return Vector3(s * x, 0.13 - long * v, z)
		_cloth(b, spot, Vector3(s * 0.25, 0, -1).normalized(), [G.satin(Color("ffe9da")), G.satin(Color("ffe9da")), G.satin(Color("ffdccb"))], [p.plum, (p.plum as Color).lerp(p.dusk, 0.5), p.dusk], p.metal, Vector2(0.105, 0.27), 0.009)
		C.ball(b, (spot.call(0.3, 0.05) as Vector3) + Vector3(0, 0, -0.002), 0.0085, p.edge, 8)


## Her laurel: rose-gold leaves round her hair, roses gathered over her left temple.
static func _laurel(b: Dictionary, p: Dictionary) -> void:
	var run := func(deg: float) -> Vector3: return ClassSuit.skull(deg, 0.206 + 0.006 * cos(deg_to_rad(deg)) + 0.014 * sin(deg_to_rad(deg)), 0.004 - 1.5 * _ahead(deg))
	var line := []
	for k in 31:
		line.append(run.call(lerpf(-128.0, 108.0, k / 30.0)))
	K.tube(b, line, K.taper(31, 0.0048, 0.0, 0.0048), [p.metal, p.edge, p.metal], 5)
	for k in 11:
		var deg := -124.0 + k * 12.4
		var at: Vector3 = run.call(deg)
		var out := Vector3(at.x, 0, at.z).normalized()
		var along := ((run.call(deg - 3.0) as Vector3) - at).normalized()
		if k % 2 == 1:
			C.ball(b, at + out * 0.006, 0.0068, G.pearl(p.cream), 6)
		for s: float in [-1.0, 1.0]:
			_leaf(b, at, along * 0.72 + Vector3(0, s * 0.7, 0) + out * 0.15, out, 0.044 if s > 0.0 else 0.036, p, along * 0.15)
	for q in [[62.0, 0.226, 0.036, 0.0], [37.0, 0.214, 0.029, 1.0], [86.0, 0.212, 0.029, 2.0], [18.0, 0.21, 0.02, 0.0], [104.0, 0.198, 0.021, 1.0], [72.0, 0.266, 0.021, 2.0]]:
		var at := ClassSuit.skull(q[0], q[1], 0.008)
		var out := Vector3(at.x, 0.03, at.z).normalized()
		var face := Basis.looking_at(-out)
		for j in 2:
			var a := deg_to_rad(float(q[0]) * 3.0 + 150.0 * j)
			_leaf(b, at, face * Vector3(cos(a), sin(a), 0.1), out, float(q[2]) * 1.5, p)
		_rose(b, at, face, q[2], _petal(p, int(q[3])), 2 if float(q[2]) > 0.028 else 1)


## The train of her skirt: long petals fallen one over the other behind, a rose at the waist.
static func _train(b: Dictionary, p: Dictionary) -> void:
	for q in [[0.0, 0.23, 0.1, 0], [-0.052, 0.19, 0.084, 1], [0.052, 0.19, 0.084, 1], [-0.088, 0.135, 0.07, 2], [0.088, 0.135, 0.07, 2], [-0.026, 0.13, 0.076, 3], [0.026, 0.13, 0.076, 3]]:
		var x0: float = q[0]
		var layer: int = q[3]
		var long: float = q[1]
		var wide: float = q[2]
		var spot := func(u: float, v: float) -> Vector3:
			var half := wide * 0.5 * (0.45 + 0.55 * sin(minf(v / 0.55, 1.0) * PI * 0.5)) * (1.0 if v < 0.55 else sqrt(maxf(0.0, 1.0 - pow((v - 0.55) / 0.46, 2.4))))
			var x := x0 * (1.0 + 0.55 * v) + (u * 2.0 - 1.0) * half
			return Vector3(x, 0.118 - long * v, -0.066 - 0.008 * layer * 0.0 - [0.02, 0.026, 0.03, 0.034][layer] * v - 0.045 * v * v * (long / 0.23) - 0.004 * layer * (1.0 if layer == 3 else -0.4) + 2.4 * x0 * x0 * (1.0 - 0.3 * v) + 0.02 * pow(absf(u * 2.0 - 1.0), 2.0) * sin(PI * minf(v + 0.2, 1.0)))
		var ramp: Array = [[p.cloth, p.cloth, p.deep], [p.blush, p.cloth, p.cloth], [p.blush, p.blush, p.cloth], [p.cream, p.blush, p.cloth]][layer]
		_cloth(b, spot, Vector3(x0 * 4.0, 0.05, -1).normalized(), ramp, [p.cloth, p.cloth, p.deep], p.edge, Vector2(wide * 0.8, long), 0.005, 4, 7, 0.0)


# --- The rose-heart lute -----------------------------------------------------------------

const HEART := [Vector2(0, -0.135), Vector2(0.05, -0.1), Vector2(0.128, -0.1), Vector2(0.204, -0.156), Vector2(0.228, -0.254), Vector2(0.204, -0.366), Vector2(0.142, -0.466), Vector2(0.068, -0.548), Vector2(0, -0.606)]
const MID := Vector2(0, -0.32)


static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var line := H.outline(HEART, 3)
	var wood: Color = p.dark
	_bowl(b, p, line)
	# The soundboard: a carved rim, a band of rosewood, a line of gold, spruce stained in rose
	# towards its edge.
	H.board(b, Vector3.ZERO, Basis.IDENTITY, line, [[1.045, -0.006, (p.metal as Color).darkened(0.15)], [1.06, 0.012, p.metal], [1.03, 0.032, p.edge], [0.965, 0.03, p.metal], [0.965, 0.024, wood], [0.87, 0.024, wood.lightened(0.06)], [0.87, 0.028, p.edge], [0.842, 0.028, p.metal], [0.842, 0.024, (p.deep as Color).lerp(p.cloth, 0.3)], [0.7, 0.0243, (p.cloth as Color).lerp(p.blush, 0.55)], [0.5, 0.0247, Color("ffe2c8")], [0.0, 0.026, Color("fff0d8")]], MID)
	_neck(b, p)
	_sound_rose(b, p)
	# The strings, and the bridge they are tied to.
	K.blade(b, Vector3(0, -0.472, 0.03), Vector3.RIGHT, Vector3.BACK, 0.088, 0.034, [wood, wood.lightened(0.1)], p.metal, {"shape": "spear", "ridge": 0.3, "edge": 0.005})
	K.blade(b, Vector3(0, -0.472, 0.03), Vector3.LEFT, Vector3.BACK, 0.088, 0.034, [wood, wood.lightened(0.1)], p.metal, {"shape": "spear", "ridge": 0.3, "edge": 0.005})
	for k in 5:
		var x := (k - 2.0) * 0.0092
		Couture._bar(b, Vector3(x * 0.75, 0.318, 0.028), Vector3(x * 1.7, -0.47, 0.043), Vector3(0.0019, 0, 0), Color("fff0e0"), Vector3.BACK, true)
	_carving(b, p)


## The round back: ribs of rosewood and rose, gold between them.
static func _bowl(b: Dictionary, p: Dictionary, line: Array) -> void:
	var n := line.size()
	var pts := []
	var cols := []
	var outs := []
	for i in 5:
		var u := deg_to_rad([0.0, 24.0, 48.0, 70.0, 90.0][i])
		var row := []
		var tint := []
		var out := []
		for j in n + 1:
			var d: Vector2 = (line[j % n] as Vector2) - MID
			var q := MID + d * maxf(cos(u), 0.01)
			row.append(Vector3(q.x, q.y, 0.006 - sin(u) * 0.125))
			tint.append(((p.dark as Color) if j % 6 < 3 else (p.deep as Color).lerp(p.dark, 0.35)).darkened(0.05 * i))
			out.append(Vector3(d.x, d.y, 0).normalized() * cos(u) + Vector3(0, 0, -sin(u) - 0.05))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)


## The neck (bare from the heart to y 0.3, where the hand closes), and the head: a tendril
## curled over a rose.
static func _neck(b: Dictionary, p: Dictionary) -> void:
	var wood: Color = p.dark
	C.turn(b, Vector3(0, 0, -0.004), Basis.from_scale(Vector3(1, 1, 0.82)), [Vector2(0.027, 0.33), Vector2(0.024, 0.1), Vector2(0.03, -0.14)], [wood.lightened(0.12), wood], 8)
	C.tablet(b, Vector3(0, 0.09, 0.0155), Basis.IDENTITY, 0.05, 0.48, 0.006, [[0.0, -0.004, Color("2c1220")], [0.003, 0.005, Color("3a1a2a")]])
	for y: float in [0.22, 0.16, 0.1, 0.04, -0.02, -0.08]:
		Couture._bar(b, Vector3(-0.024, y, 0.0222), Vector3(0.024, y, 0.0222), Vector3(0, 0.0026, 0), p.metal, Vector3.BACK)
	C.circlet(b, Vector3(0, 0.322, -0.004), Basis.IDENTITY, Vector2(0.028, 0.024), 0.014, p.metal, null, 10)
	var path := T.curve([Vector3(0, 0.32, -0.004), Vector3(0, 0.4, -0.03), Vector3(0, 0.49, -0.052), Vector3(0, 0.562, -0.03), Vector3(0, 0.58, 0.024), Vector3(0, 0.54, 0.05)], 3)
	K.tube(b, path, [0.032, 0.031, 0.03, 0.029, 0.028, 0.027, 0.026, 0.025, 0.024, 0.023, 0.021, 0.019, 0.017, 0.014, 0.01, 0.006], [wood, wood, p.metal, p.edge], 7)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			var peg := Vector3(s * 0.026, 0.376 + k * 0.042, -0.024 - k * 0.011)
			C.turn(b, peg, Basis(Vector3.BACK, -s * PI * 0.5), [Vector2(0.0, 0.044), Vector2(0.013, 0.036), Vector2(0.013, 0.028), Vector2(0.0055, 0.02), Vector2(0.0055, 0.0)], [G.pearl(p.cream), G.pearl(p.cream), p.metal, p.metal], 6)
	var at := Vector3(0, 0.508, 0.052)
	for d: Vector2 in [Vector2(-1, 0.5), Vector2(1, 0.5), Vector2(-0.8, -0.7), Vector2(0.8, -0.7)]:
		_leaf(b, at - Vector3(0, 0, 0.004), Vector3(d.x, d.y, -0.15), Vector3.BACK, 0.078, p)
	_rose(b, at, Basis.IDENTITY, 0.046, _petal(p, 0), 2)


## The rosette: a rose carved through the board, light behind it.
static func _sound_rose(b: Dictionary, p: Dictionary) -> void:
	H.board(b, ROSE - Vector3(0, 0, 0.003), Basis.IDENTITY, C.round_line(0.066, 0.066, 16), [[1.0, 0.0, Color("3a1426")], [0.0, 0.0, Color("240c18")]])
	C.hoop(b, ROSE - Vector3(0, 0, 0.001), Basis.IDENTITY, 0.066, 0.0075, p.metal, 0.0, 360.0, 20)
	_rose(b, ROSE - Vector3(0, 0, 0.002), Basis.from_scale(Vector3(1, 1, 0.22)), 0.06, [(p.metal as Color).darkened(0.62), (p.metal as Color).darkened(0.2), p.edge], 1)


## Rose gold laid on the board and growing off the heart's shoulder.
static func _carving(b: Dictionary, p: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		# A vine up from the heart's point.
		var vine := T.curve([Vector3(s * 0.006, -0.54, 0.03), Vector3(s * 0.074, -0.47, 0.032), Vector3(s * 0.126, -0.39, 0.032), Vector3(s * 0.152, -0.3, 0.032), Vector3(s * 0.14, -0.218, 0.032), Vector3(s * 0.098, -0.2, 0.032), Vector3(s * 0.088, -0.232, 0.032), Vector3(s * 0.106, -0.24, 0.032)], 3)
		K.tube(b, vine, K.taper(vine.size(), 0.0088, 0.35, 0.004), [p.metal, p.edge, p.metal], 5)
		for q in [[4, 1.0], [6, -1.0], [8, 1.0], [10, -1.0], [12, 1.0]]:
			var i: int = q[0]
			var along: Vector3 = ((vine[i + 1] as Vector3) - vine[i]).normalized()
			_leaf(b, vine[i], along * 0.7 + Vector3(along.y, -along.x, 0) * s * float(q[1]) * 0.9, Vector3.BACK, 0.052 if float(q[1]) > 0.0 else 0.062, p)
		# The heart's horns: a lyre's, curled over clear of the hand on the neck.
		var horn := T.curve([Vector3(s * 0.13, -0.122, 0.0), Vector3(s * 0.216, -0.086, 0.004), Vector3(s * 0.262, -0.005, 0.006), Vector3(s * 0.238, 0.076, 0.006), Vector3(s * 0.178, 0.084, 0.006), Vector3(s * 0.158, 0.036, 0.006), Vector3(s * 0.19, 0.012, 0.006), Vector3(s * 0.212, 0.032, 0.006)], 3)
		K.tube(b, horn, K.taper(horn.size(), 0.023, 0.55, 0.006), [p.metal, p.metal, p.edge], 7)
		C.ball(b, horn[-1], 0.0125, p.edge, 8)
		K.blade(b, Vector3(s * 0.188, -0.108, 0.01), Vector3(s * 0.8, 0.62, 0), Vector3.BACK, 0.16, 0.07, [p.metal, p.edge], null, {"shape": "flame", "rows": 6, "bend": Vector3(s * 0.3, 0.1, 0.0), "ridge": 0.24, "back": true})
	# A rose blown on one shoulder, a bud below it.
	var at := Vector3(-0.178, -0.14, 0.036)
	for d: Vector2 in [Vector2(-1, 0.3), Vector2(0.1, 1), Vector2(-0.6, -1), Vector2(1, -0.35)]:
		_leaf(b, at - Vector3(0, 0, 0.006), Vector3(d.x, d.y, 0.0), Vector3.BACK, 0.105, p)
	_rose(b, at, Basis.IDENTITY, 0.062, _petal(p, 0), 2)
	_rose(b, Vector3(-0.222, -0.232, 0.03), Basis.IDENTITY, 0.034, _petal(p, 2), 1)
