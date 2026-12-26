extends RefCounted
## The eastern dragon the two rarest costumes share (the jade dragon god, the sovereign of
## the maze): its head with antlers, whiskers and a mane of flames, its scaled body with a
## crest, its claws, and the lucky clouds it flies through. On top of the class kits; same
## builder and frames as Tailor ([param basis]: x across, y up, z the way it looks).
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const FANG := Color("fffaf0")


## A dragon's head, [param s] about half its length. [param q]: hide, belly, horn (antlers,
## brows, whiskers), mane, tip (the mane's ends), gem (its eyes). [param o]: fine (the great
## one: whiskers, a second row of mane), jaw (how far it opens, radians), locks.
static func head(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, o := {}) -> void:
	var fine: bool = o.get("fine", false)
	var hide: Color = q.hide
	var horn: Color = q.horn
	var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x, y, z) * s
	var way := func(x: float, y: float, z: float) -> Vector3: return basis * Vector3(x, y, z)
	# A broad brow, a dip, a long snout that rises again at the nose.
	D.hull(b, at, basis, [[-0.6, 0.26, 0.24, 0.04, -0.2], [-0.2, 0.42, 0.42, 0.12, -0.18], [0.14, 0.42, 0.42, 0.12, -0.1], [0.4, 0.27, 0.22, 0.05, -0.06], [0.72, 0.24, 0.2, 0.05, -0.06], [0.96, 0.29, 0.31, 0.1, -0.05], [1.14, 0.17, 0.2, 0.06, -0.02], [1.18, 0.02, 0.08, 0.04, 0.0]], s, hide, q.belly)
	D.hull(b, spot.call(0, -0.17, -0.02), basis * Basis(Vector3.RIGHT, float(o.get("jaw", 0.42))), [[-0.2, 0.3, 0.02, -0.05, -0.17], [0.4, 0.21, 0.0, -0.03, -0.14], [0.8, 0.17, 0.03, 0.0, -0.1], [0.94, 0.04, 0.06, 0.03, 0.0]], s, hide.darkened(0.08), q.belly)
	for side: float in [-1.0, 1.0]:
		R.stone(b, spot.call(side * 0.31, 0.24, 0.27), basis * Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.4), Vector3(0.15, 0.12, 0.09) * s, q.gem, horn, "eye", 0.35)
		# The brow: a flame that sweeps up over the eye.
		R.blade(b, spot.call(side * 0.14, 0.3, 0.42), way.call(side * 0.62, 0.62, -0.75), way.call(side * 0.35, 0.9, 0.55), 0.72 * s, 0.26 * s, [horn, horn.lightened(0.15)], null, {"shape": "flame", "rows": 3, "bend": way.call(0, 0.25, -0.1), "ridge": 0.3})
		C.ball(b, spot.call(side * 0.17, 0.24, 1.0), 0.12 * s, hide.lightened(0.08), 6)
		R.blade(b, spot.call(side * 0.17, 0.0, 0.92), way.call(0, -1, 0.06), way.call(side, 0, 0.6), 0.26 * s, 0.12 * s, [FANG], null, {"shape": "fang", "rows": 3, "ridge": 0.4})
		# The antler, with one tine.
		var root := Vector3(side * 0.2, 0.36, -0.05)
		var path := [root, Vector3(side * 0.34, 0.72, -0.4), Vector3(side * 0.42, 0.9, -0.85), Vector3(side * 0.38, 1.3, -1.2)]
		S.bough(b, path.map(func(v: Vector3) -> Vector3: return spot.call(v.x, v.y, v.z)), 0.115 * s, [horn.darkened(0.15), horn, horn.lightened(0.3)], [[0.42, way.call(side * 0.5, 0.95, 0.15), 0.5 * s], [0.7, way.call(side * 0.9, 0.35, -0.6), 0.36 * s]] if fine else [[0.45, way.call(side * 0.5, 0.95, 0.1), 0.45 * s]], 3 if fine else 2, 6 if fine else 5)
		# The mane: flames swept back from the cheek and the nape.
		var locks: int = o.get("locks", 4 if fine else 3)
		for k in locks:
			var a := deg_to_rad(lerpf(72.0, -58.0, float(k) / maxi(locks - 1, 1)))
			var out: Vector3 = way.call(side * cos(a), sin(a), 0.0)
			var root_at: Vector3 = spot.call(side * 0.3 * cos(a), 0.08 + 0.28 * sin(a), -0.3)
			R.blade(b, root_at, out * 0.75 + way.call(0, 0.12, -1.0), out + way.call(0, 0, 0.55), (1.15 - 0.1 * absf(k - 1.0)) * s, 0.4 * s, [q.mane, q.mane, q.tip], null, {"shape": "flame", "rows": 4, "bend": out * 0.12 + way.call(0, 0.3, 0.05), "ridge": 0.24, "back": fine})
		if fine:
			# The whisker, a long S from the lip.
			var line := [Vector3(side * 0.24, 0.12, 0.98), Vector3(side * 0.62, 0.16, 1.06), Vector3(side * 0.9, -0.06, 0.7), Vector3(side * 1.12, -0.34, 0.5), Vector3(side * 1.42, -0.3, 0.52), Vector3(side * 1.56, -0.06, 0.6)]
			var smooth := Tailor.curve(line.map(func(v: Vector3) -> Vector3: return spot.call(v.x, v.y, v.z)), 3)
			R.tube(b, smooth, R.taper(smooth.size(), 0.055 * s, 0.7, 0.012 * s), [horn, horn.lightened(0.25)], 5)
	# The crest between the antlers and the beard under the jaw.
	for k in (3 if fine else 1):
		R.blade(b, spot.call(0, 0.4 - 0.08 * k, -0.12 - 0.22 * k), way.call(0, 0.8, -1.0), way.call(0, 1.0, 0.8), (0.95 - 0.1 * k) * s, 0.34 * s, [q.mane, q.mane, q.tip], null, {"shape": "flame", "rows": 4, "bend": way.call(0, 0.35, 0.0), "ridge": 0.3, "back": fine})
	for k in (3 if fine else 1):
		var x := (k - 1.0) * 0.16 if fine else 0.0
		R.blade(b, spot.call(x, -0.32, 0.42 - 0.1 * absf(x) * 6.0), way.call(x * 1.6, -1.0, -0.35), way.call(x, 0.2, 1.0), 0.62 * s, 0.24 * s, [q.mane, q.tip], null, {"shape": "flame", "rows": 3, "bend": way.call(0, 0.1, -0.25), "ridge": 0.25, "back": fine})


## Its body along [param path]: scales over a pale belly that looks to [param belly_to]
## (Callable(i) -> Vector3), a crest of flames up the back.
static func body(b: Dictionary, path: Array, radii: Array, q: Dictionary, belly_to: Callable, fins: int, fin_long := 1.9, sides := 9) -> void:
	R.serpent(b, path, radii, q.get("coat", [q.hide]), q.belly, q.mane, belly_to, 0, 0.0, sides)
	var last := path.size() - 1
	for k in fins:
		var f := (k + 0.4) / fins * last
		var i := mini(int(f), last - 1)
		var p: Vector3 = (path[i] as Vector3).lerp(path[i + 1], f - i)
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i]).normalized()
		var low: Vector3 = belly_to.call(i)
		low = (low - along * low.dot(along)).normalized()
		var r: float = lerpf(radii[i], radii[i + 1], f - i)
		R.blade(b, p - low * r * 0.8, -low - along * 0.9, along.cross(low), r * fin_long, r * 1.35, [q.mane, q.tip], null, {"shape": "flame", "rows": 3, "ridge": 0.12, "bend": -along * 0.3 - low * 0.1, "back": true})


## Where the belly looks along [param path] for a body whose crest runs outside its bends:
## into each bend, rolling over by [param by] where one bend turns into the next.
static func bends(path: Array, by: Vector3) -> Callable:
	var last := path.size() - 1
	var out := []
	for i in last + 1:
		var bow: Vector3 = ((path[maxi(i - 2, 0)] as Vector3) + path[mini(i + 2, last)]) * 0.5 - path[i]
		out.append(bow.normalized() * clampf(bow.length() * 90.0, 0.0, 1.0))
	for pass_ in 5:
		var soft := []
		for i in last + 1:
			soft.append(((out[maxi(i - 1, 0)] as Vector3) + out[i] + out[mini(i + 1, last)]) / 3.0)
		out = soft
	return func(i: int) -> Vector3: return (out[i] as Vector3) + by


## The flame at the end of its tail, leaving [param at] along [param dir], seen flat along
## [param face].
static func tail_flame(b: Dictionary, at: Vector3, dir: Vector3, face: Vector3, long: float, q: Dictionary) -> void:
	var side := dir.cross(face).normalized()
	for k in 5:
		var x: float = [-2.0, 2.0, -1.0, 1.0, 0.0][k]
		R.blade(b, at - dir * long * 0.05, dir + side * x * 0.36, face, long * (1.0 - 0.17 * absf(x)), long * 0.3, [q.mane, q.mane, q.tip], q.horn, {"shape": "flame", "rows": 5, "bend": side * x * -0.06, "wave": 0.1 * signf(x), "ridge": 0.16, "edge": long * 0.028, "back": true})


## A clawed foot at the end of a short leg from [param from] to [param to], its four
## talons reaching along [param dir].
static func leg(b: Dictionary, from: Vector3, knee: Vector3, to: Vector3, dir: Vector3, r: float, q: Dictionary) -> void:
	var path := Tailor.curve([from, knee, to], 3)
	R.tube(b, path, [r * 1.25, r * 1.2, r * 1.05, r * 0.85, r * 0.72, r * 0.7, r * 0.85], q.get("coat", [q.hide]), 6)
	R.blade(b, knee, (knee - from).normalized() + Vector3(0, 0.3, 0), Vector3(0, 0, -1), r * 3.0, r * 1.5, [q.mane, q.tip], null, {"shape": "flame", "rows": 3, "back": true})
	var d := dir.normalized()
	var x := d.cross(Vector3.UP if absf(d.y) < 0.8 else Vector3.BACK).normalized()
	var up := x.cross(d).normalized()
	for k in 4:
		var a := (k - 1.5) * 0.5
		var out := (d * cos(a) + x * sin(a)).normalized() if k < 3 else (-d * 0.7 - up * 0.6).normalized()
		Tailor.horn(b, [to, to + out * r * 1.5 + up * r * 0.6, to + out * r * 2.7 - up * r * 0.5], [r * 0.5, r * 0.42, 0.0004], [q.horn, (q.horn as Color).lightened(0.3)], false, 5)


## A lucky cloud facing +z, [param r] high: a great curl between two lesser ones over its
## trailing tail, bordered in [param rim]; both faces with [param both].
static func cloud(b: Dictionary, at: Vector3, basis: Basis, r: float, fill: Array, rim: Color, hand := 1.0, both := false) -> void:
	for face in (2 if both else 1):
		var turned := basis if face == 0 else basis * Basis(Vector3.UP, PI)
		var h := hand if face == 0 else -hand
		S.petal(b, at + turned * Vector3(-h * r * 0.2, -r * 0.42, -r * 0.05), turned * Basis(Vector3.BACK, h * PI * 0.5), r * 2.5, r * 0.62, fill, rim, {"cut": "leaf", "round": 0.1, "band": r * 0.09, "rows": 6, "sway": -h * r * 0.35})
		S.cloud(b, at + turned * Vector3(-h * r * 0.95, -r * 0.22, r * 0.02), turned, r * 0.5, fill, rim, h, 0.4, 9)
		S.cloud(b, at + turned * Vector3(h * r * 0.72, -r * 0.2, r * 0.04), turned, r * 0.56, fill, rim, -h, 2.6, 9)
		S.cloud(b, at + turned * Vector3(-h * r * 0.1, r * 0.12, r * 0.08), turned, r * 0.76, fill, rim, h, 0.0, 11)
