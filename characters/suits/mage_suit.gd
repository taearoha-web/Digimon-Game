extends RefCounted
## The mage's Chatur set (ClassSuit): the archmage of the stars, in violet, midnight and pale
## gold. He: a midnight hat slouched back, a star on its band, star plates on his shoulders,
## two narrow tails to his coat. She: a slender violet hat curled over at its tip, a moon on
## its band and a veil behind, a comet's tails at the back of her gown.
## In the hand a tall staff: an orrery, its star held in turning rings between a moon's horns.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const W := preload("res://characters/regalia/weaver.gd")

const PALETTE := {"metal": Color("ecd28a"), "edge": Color("fbeebc"), "cloth": Color("6a35c8"), "gem": Color("8f5cf0"),
	"dark": Color("1a1640"), "glow": Color("d9c4ff"), "night": Color("2a2362"), "plum": Color("4a24a0"), "lilac": Color("b79bf0"), "pale": Color("e9dfff")}
const PARTS := {"armor": ["belt", "pauldron"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"staff": 0.96}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _her_hat(b, p) if girl else _his_hat(b, p)
		"belt": _comet(b, p) if girl else _tails(b, p)
		"pauldron":
			if not girl:
				_star_plate(b, p, side)


static func arm(b: Dictionary, kind: String, p: Dictionary) -> void:
	if kind == "staff":
		_orrery(b, p)


# --- Hats -----------------------------------------------------------------------------

## A hat's crown: [param line] its middle from the band to the tip, [param radii] one a point,
## smoothed. Gives back Callable(deg, u, lift) -> where that lies on it (u 0 the band).
static func _crown(b: Dictionary, line: Array, radii: Array, ramp: Array, sides := 18) -> Callable:
	var path := T.curve(line, 4)
	var wide := []
	var last := path.size() - 1
	for i in path.size():
		var f := float(i) / last * (radii.size() - 1)
		var k := mini(int(f), radii.size() - 2)
		wide.append(lerpf(radii[k], radii[k + 1], smoothstep(0.0, 1.0, f - k) * 0.35 + (f - k) * 0.65))
	R.tube(b, path, wide, ramp, sides, false, Vector3.BACK)
	return func(deg: float, u: float, lift: float) -> Vector3:
		var f := clampf(u, 0.0, 1.0) * last
		var k := mini(int(f), last - 1)
		var along: Vector3 = ((path[k + 1] as Vector3) - path[k]).normalized()
		var z := (Vector3.BACK - along * along.z).normalized()
		var x := along.cross(z)
		var a := deg_to_rad(deg)
		return (path[k] as Vector3).lerp(path[k + 1], f - k) + (x * sin(a) + z * cos(a)) * (lerpf(wide[k], wide[k + 1], f - k) + lift)


## A star lying on the crown [param on], its face out.
static func _pin(b: Dictionary, on: Callable, deg: float, u: float, r: float, color: Color, n := 4) -> void:
	var at: Vector3 = on.call(deg, u, 0.0015)
	var out := ((on.call(deg, u, 0.02) as Vector3) - at).normalized()
	var x := Vector3.UP.cross(out).normalized()
	W.star(b, at, Basis(x, out.cross(x), out), r, n, color, false, 0.3, 0.16, 1.5 if n == 8 else 1.0)


## A constellation sewn on the crown: [param spots] of [deg, u, size], each joined to the next.
static func _sewn(b: Dictionary, on: Callable, spots: Array, thread: Color) -> void:
	for i in spots.size():
		var q: Array = spots[i]
		_pin(b, on, q[0], q[1], q[2], thread)
		if i > 0:
			var o: Array = spots[i - 1]
			var line := []
			for k in 4:
				var f := k / 3.0
				line.append(on.call(lerpf(o[0], q[0], f), lerpf(o[1], q[1], f), 0.0008))
			K.piping(b, line, 0.0011, thread, 3)


## The band round the foot of the crown, edged in gold.
static func _ribbon(b: Dictionary, p: Dictionary, on: Callable, low: float, high: float, field: Color) -> void:
	var rows := []
	for e in [[low, 0.0035, p.metal], [lerpf(low, high, 0.16), 0.0055, p.edge], [lerpf(low, high, 0.16), 0.004, field], [lerpf(low, high, 0.84), 0.004, field], [lerpf(low, high, 0.84), 0.0055, p.edge], [high, 0.0035, p.metal]]:
		rows.append(e)
	var pts := []
	var cols := []
	var outs := []
	for e in rows:
		var line := []
		var tint := []
		var out := []
		for k in 25:
			var deg := 360.0 * k / 24.0
			var at: Vector3 = on.call(deg, e[0], e[1])
			line.append(at)
			tint.append(e[2])
			out.append(at - (on.call(deg, e[0], -0.05) as Vector3))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	R.weave(b, pts, cols, outs, true)


## Stars laid flat round the top of a brim, [param r] out from its middle.
static func _brim_stars(b: Dictionary, at: Vector3, tilt: Basis, r: float, up: float, color: Color) -> void:
	for k in 12:
		var a := TAU * (k + 0.5) / 12.0
		W.star(b, at + tilt * Vector3(sin(a) * r, up, cos(a) * r), tilt * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -PI * 0.5), 0.0125 if k % 2 == 0 else 0.0075, 4, color, false, 0.3, 0.2)


static func _his_hat(b: Dictionary, p: Dictionary) -> void:
	var tilt := Basis(Vector3.RIGHT, -0.1) * Basis(Vector3.BACK, -0.05)
	var at := Vector3(0, 0.208, -0.012)
	var night: Color = p.night
	var on := _crown(b, [at + tilt * Vector3(0, -0.004, 0), at + tilt * Vector3(0, 0.048, -0.006), at + tilt * Vector3(0.0, 0.104, -0.012), at + tilt * Vector3(0.006, 0.158, -0.022), at + tilt * Vector3(0.032, 0.206, -0.046), at + tilt * Vector3(0.08, 0.222, -0.084), at + tilt * Vector3(0.126, 0.19, -0.112)],
		[0.181, 0.173, 0.152, 0.094, 0.05, 0.029, 0.006], [p.dark, night, night, (p.plum as Color).lerp(night, 0.3), p.cloth, (p.cloth as Color).lerp(p.lilac, 0.35)])
	# The brim: a disc of cloth, dipped before and behind, lifted at the sides, more on his left.
	R.brim(b, at, tilt, Vector2(0.179, 0.179), func(deg: float) -> float: return 0.24 + 0.006 * absf(sin(deg_to_rad(deg))),
		func(deg: float, u: float) -> float: return u * u * (-0.016 * absf(cos(deg_to_rad(deg))) + 0.02 * absf(sin(deg_to_rad(deg))) + 0.012 * maxf(0.0, sin(deg_to_rad(deg)))),
		[[0.0, p.dark], [0.5, night], [1.0, night.lerp(p.plum, 0.35)]], [[0.0, p.plum], [1.0, p.cloth]], p.metal, 0.0034, 36, 4)
	_brim_stars(b, at, tilt, 0.21, 0.004, p.metal)
	_ribbon(b, p, on, 0.02, 0.15, p.cloth)
	# A star of eight points for its buckle, the night sewn round the crown.
	var front: Vector3 = on.call(16.0, 0.088, 0.006)
	var face := Basis(Vector3.UP, 0.28) * Basis(Vector3.RIGHT, -0.24)
	W.star(b, front, face, 0.031, 8, p.metal, false, 0.5, 0.2, 1.42)
	K.stone(b, front + face.z * 0.006, face, Vector3(0.0125, 0.0125, 0.01), p.gem, p.edge, "round")
	_sewn(b, on, [[-62.0, 0.24, 0.008], [-34.0, 0.33, 0.012], [-8.0, 0.27, 0.008], [14.0, 0.38, 0.01], [44.0, 0.33, 0.013], [66.0, 0.43, 0.008]], p.metal)
	_sewn(b, on, [[122.0, 0.25, 0.009], [150.0, 0.36, 0.013], [178.0, 0.28, 0.009], [204.0, 0.4, 0.011], [236.0, 0.3, 0.012]], p.metal)
	# A star hung from the tip.
	var tip: Vector3 = on.call(0.0, 1.0, 0.0)
	K.piping(b, [tip, tip + Vector3(0.004, -0.02, -0.004), tip + Vector3(0.004, -0.036, -0.004)], 0.0016, p.metal, 3)
	W.star(b, tip + Vector3(0.004, -0.056, -0.004), Basis(Vector3.UP, 0.5), 0.022, 4, p.edge, false, 0.36, 0.26)


static func _her_hat(b: Dictionary, p: Dictionary) -> void:
	var tilt := Basis(Vector3.RIGHT, -0.14) * Basis(Vector3.BACK, 0.09)
	var at := Vector3(0, 0.21, -0.012)
	var violet: Color = p.cloth
	var on := _crown(b, [at + tilt * Vector3(0, -0.004, 0), at + tilt * Vector3(0, 0.056, 0), at + tilt * Vector3(0.0, 0.124, -0.004), at + tilt * Vector3(-0.004, 0.186, -0.014), at + tilt * Vector3(-0.018, 0.238, -0.034), at + tilt * Vector3(-0.052, 0.266, -0.056), at + tilt * Vector3(-0.088, 0.25, -0.066), at + tilt * Vector3(-0.1, 0.216, -0.062)],
		[0.176, 0.165, 0.128, 0.078, 0.046, 0.028, 0.016, 0.004], [p.plum, violet, violet.lightened(0.06), violet.lightened(0.12), p.lilac])
	R.brim(b, at, tilt, Vector2(0.173, 0.173), func(deg: float) -> float: return 0.238 + 0.005 * cos(deg_to_rad(deg * 4.0)),
		func(deg: float, u: float) -> float: return u * u * (-0.02 * absf(sin(deg_to_rad(deg))) + 0.012 * absf(cos(deg_to_rad(deg))) + 0.008 * cos(deg_to_rad(deg * 4.0 + 30.0))),
		[[0.0, p.plum], [0.5, violet], [1.0, violet.lightened(0.1)]], [[0.0, (p.lilac as Color).darkened(0.3)], [1.0, p.lilac]], p.metal, 0.003, 44, 4)
	_brim_stars(b, at, tilt, 0.207, 0.003, p.edge)
	_ribbon(b, p, on, 0.02, 0.125, p.dark)
	for k in 7:
		if k != 3:
			_pin(b, on, (k - 3) * 24.0 + 26.0, 0.074, 0.0078, p.edge)
	# The moon on its band, a star between its horns.
	var moon: Vector3 = on.call(26.0, 0.1, 0.008)
	var face := Basis(Vector3.UP, 0.45) * Basis(Vector3.RIGHT, -0.24)
	W.moon(b, moon, face * Basis(Vector3.BACK, -0.9), 0.034, 0.36, p.metal, false, 96.0, 0.16, p.edge)
	W.star(b, moon + face * Vector3(0.008, 0.006, 0.002), face, 0.015, 4, p.edge, false, 0.34, 0.3)
	_sewn(b, on, [[-52.0, 0.24, 0.008], [-24.0, 0.31, 0.011], [2.0, 0.25, 0.008], [26.0, 0.36, 0.011], [58.0, 0.28, 0.008]], p.edge)
	_sewn(b, on, [[126.0, 0.26, 0.009], [154.0, 0.35, 0.012], [184.0, 0.27, 0.009], [214.0, 0.37, 0.011], [240.0, 0.29, 0.008]], p.edge)
	# A veil let down behind, and the star at the tip.
	for s: float in [1.0, -1.0]:
		var root: Vector3 = on.call(180.0 - s * 15.0, 0.06, 0.004)
		for f: float in [1.0, -1.0]:
			K.sash(b, T.curve([root, root + Vector3(s * 0.012, 0.0, -0.045), root + Vector3(s * 0.022, -0.004, -0.076), root + Vector3(s * 0.033, -0.06, -0.084), root + Vector3(s * 0.05, -0.19, -0.078)], 2), 0.036, 0.062, [p.cloth, p.lilac, p.pale], p.metal, Vector3(s * 0.25, 0.1, -1) * f, 0.003, 0.03)
	var tip: Vector3 = on.call(0.0, 1.0, 0.0)
	K.piping(b, [tip, tip + Vector3(0, -0.014, 0.002), tip + Vector3(0, -0.026, 0.002)], 0.0014, p.metal, 3)
	W.star(b, tip + Vector3(0, -0.045, 0.002), Basis(Vector3.UP, 0.3), 0.02, 4, p.edge, false, 0.34, 0.26)


# --- The body -------------------------------------------------------------------------

## Stars scattered down a hanging cloth, before and behind it alike: [along, across, size].
static func _scatter(b: Dictionary, line: Array, half: float, out: Vector3, spots: Array, color: Color) -> void:
	var last := line.size() - 1
	for q in spots:
		var f := float(q[0]) * last
		var k := mini(int(f), last - 1)
		var along: Vector3 = ((line[k + 1] as Vector3) - line[k]).normalized()
		var x := along.cross(out).normalized()
		var z := x.cross(along).normalized()
		z = z if z.dot(out) > 0.0 else -z
		W.star(b, (line[k] as Vector3).lerp(line[k + 1], f - k) + x * half * float(q[1]) + z * half * 0.24, Basis(x, z.cross(x), z), q[2], 4, color, false, 0.3, 0.12)


## The coat's two tails, the night outside and violet within, each drawn to a point.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var root := Vector3(s * 0.05, 0.118, -0.066)
		var line := T.curve([root, root + Vector3(s * 0.008, -0.07, -0.018), root + Vector3(s * 0.018, -0.13, -0.046), root + Vector3(s * 0.026, -0.176, -0.072)], 2)
		var out := Vector3(s * 0.25, 0, -1)
		K.sash(b, line, 0.094, 0.078, [p.plum, p.night, p.dark], p.metal, out, 0.0042, 0.05)
		K.sash(b, line, 0.094, 0.078, [p.plum, p.cloth], p.metal, -out, 0.0042, 0.05)
		_scatter(b, line, 0.04, out, [[0.3, -0.45 * s, 0.007], [0.44, 0.3 * s, 0.011], [0.6, -0.3 * s, 0.009], [0.74, 0.25 * s, 0.007], [0.9, -0.05 * s, 0.013]], p.edge)


## Rays of midnight laid over the shoulder, a star where they meet.
static func _star_plate(b: Dictionary, p: Dictionary, side: float) -> void:
	var root := Vector3(side * -0.03, 0.036, 0.0)
	for k in 3:
		var a := (k - 1) * 0.72
		var way := Vector3(side * cos(a), -0.42 if k == 1 else -0.34, sin(a))
		var face := Vector3(side * 0.42, 1.0, sin(a) * 0.3)
		K.blade(b, root + face.normalized() * (0.004 if k == 1 else 0.0), way, face, 0.1 if k == 1 else 0.082, 0.062 if k == 1 else 0.05, [p.night, p.dark], p.metal, {"shape": "spear", "rows": 5, "ridge": 0.14, "edge": 0.004, "bend": Vector3(0, -0.28, 0), "back": true})
	var up := Basis(Vector3.BACK, side * -0.4) * Basis(Vector3.RIGHT, -PI * 0.5)
	W.star(b, root + Vector3(side * 0.02, 0.006, 0), up, 0.018, 8, p.metal, false, 0.5, 0.22, 1.5)
	K.stone(b, root + Vector3(side * 0.021, 0.0095, 0), up, Vector3(0.007, 0.007, 0.006), p.gem, p.edge, "round")


## The comet behind her waist: a star, and its light falling in four ribbons.
static func _comet(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.176, -0.092)
	for s: float in [1.0, -1.0]:
		for k in 2:
			var w := 1.0 if k == 0 else 0.78
			var wide := s * (0.03 + 0.042 * k)
			var line := T.curve([at + Vector3(s * 0.006, 0, 0.002 * k), at + Vector3(wide * 0.6, -0.07, -0.016 + 0.006 * k), at + Vector3(wide * 1.1, -0.15 * w, -0.044 + 0.014 * k), at + Vector3(wide * 1.7, -0.245 * w, -0.066 + 0.02 * k)], 2)
			var out := Vector3(s * (0.15 + 0.3 * k), 0.1, -1)
			for f: float in [1.0, -1.0]:
				K.sash(b, line, 0.022, 0.082 if k == 0 else 0.062, [p.pale, p.lilac, p.cloth, p.night] if k == 0 else [p.lilac, p.cloth, p.plum], p.metal, out * f, 0.0036, 0.05)
			if k == 0:
				_scatter(b, line, 0.034, out, [[0.6, 0.2 * s, 0.008], [0.78, -0.35 * s, 0.008], [0.92, 0.1 * s, 0.013]], p.edge)
	var back := Basis(Vector3.UP, PI)
	W.star(b, at + Vector3(0, 0, -0.012), back, 0.036, 8, p.metal, false, 0.46, 0.2, 1.5)
	K.stone(b, at + Vector3(0, 0, -0.019), back, Vector3(0.012, 0.012, 0.01), p.gem, p.edge, "round")


# --- The staff ------------------------------------------------------------------------

static func _orrery(b: Dictionary, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var turn := Basis(Vector3.UP, deg_to_rad(-35.0))
	# The shaft: midnight lacquer between rings of gold, a violet grip, a star's point below.
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, [[1.0, 0.03, m], [0.98, 0.056, e], [0.93, 0.05, m], [0.9, 0.032, m], [0.9, 0.029, p.night], [0.56, 0.032, p.dark], [0.56, 0.046, m], [0.535, 0.052, e], [0.51, 0.046, m], [0.51, 0.033, p.dark], [0.2, 0.036, p.night], [0.2, 0.05, m], [0.175, 0.056, e], [0.15, 0.05, m], [0.15, 0.042, p.cloth], [0.0, 0.046, p.plum], [-0.15, 0.042, p.cloth],
		[-0.15, 0.05, m], [-0.175, 0.056, e], [-0.2, 0.05, m], [-0.2, 0.036, p.night], [-0.66, 0.03, p.dark], [-0.66, 0.042, m], [-0.69, 0.052, e], [-0.73, 0.04, m], [-0.76, 0.02, m]], 9)
	K.crystal(b, Vector3(0, -0.74, 0), Vector3.DOWN, 0.17, 0.075, p.gem, 0.3, 6)
	# A thread of gold winding up the upper shaft.
	for s in 2:
		var line := []
		for i in 15:
			var u := i / 14.0
			var a := TAU * (0.9 * u + 0.5 * s)
			line.append(Vector3(sin(a) * 0.035, lerpf(0.58, 0.89, u), cos(a) * 0.035))
		K.piping(b, line, 0.006, m, 3)
	# The moon that holds it all, its horns up.
	var heart := Vector3(0, 1.32, 0)
	R.crescent(b, heart, turn, 0.335, 0.2, 128.0, 0.026, m, p.cloth, true, 20)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			K.blade(b, turn * Vector3(s * 0.03, 0.97 - 0.03 * k, 0), turn * Vector3(s * (1.0 - 0.3 * k), 0.5 - 0.9 * k, 0), turn.z, 0.15 - 0.03 * k, 0.06, [m, e], null, {"shape": "flame", "rows": 4, "ridge": 0.25, "bend": turn * Vector3(0, 0.35, 0), "back": true})
	# The rings, each on its own axis, a world riding on each.
	var rings := [[0.245, 0.0105, Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.34), 1.1, 0.036, p.gem], [0.2, 0.009, Basis(Vector3.BACK, 0.95) * Basis(Vector3.UP, 0.3), 3.9, 0.026, GearFinish.pearl(p.pale)], [0.222, 0.0085, Basis(Vector3.BACK, -0.8) * Basis(Vector3.RIGHT, 0.4), 5.4, 0.022, p.edge]]
	for q in rings:
		var way: Basis = turn * (q[2] as Basis)
		W.hoop(b, heart, way, Vector2(q[0], q[0]), Vector2(q[1], float(q[1]) * 1.3), m, 0.0, 360.0, false, 28, 4)
		var a: float = q[3]
		C.ball(b, heart + way * Vector3(sin(a), 0, cos(a)) * float(q[0]), q[4], q[5], false, 8)
	# The axis they turn on, from the moon's heart up to a small star.
	K.tube(b, [Vector3(0, 0.99, 0), heart, heart + Vector3(0, 0.33, 0)], [0.013, 0.009, 0.007], [m, e, m], 5)
	for s: float in [-1.0, 1.0]:
		C.ball(b, heart + turn * Vector3(s * 0.2985, 0.145, 0), 0.02, e, false, 6)
	# The star: a core of light in a star of pale gold.
	W.star(b, heart, turn, 0.105, 8, Color("fff2c4"), true, 0.5, 0.34, 1.5, 1.0)
	W.star(b, heart, turn * Basis(Vector3.UP, PI * 0.5), 0.1, 8, Color("ffe9a0"), true, 0.5, 0.34, 1.4, 1.0)
	W.star(b, heart + Vector3(0, 0.37, 0), turn, 0.05, 4, e, false, 0.34, 0.3, 1.0, 1.3)
