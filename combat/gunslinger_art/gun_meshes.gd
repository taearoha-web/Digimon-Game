extends RefCounted
## The gunslinger's procedural hero objects for god_solid (combat/gunslinger_skill_art.gd),
## each built once and cached: a rune round, a revolver cylinder, the deadeye's eye, the
## hands of the bullet-time clock, a phantom gunslinger (the kata's afterimages) and a
## pair of wings of light. Vertex data as god_solid reads it: COLOR the paint, UV.x how
## self-lit, UV.y opacity.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const BRASS := Color("ffd25a")
const RUNE := Color("5ae8f0")
const WHITE := Color("f2ffff")
const CRIMSON := Color("ff3a4a")
static var _cache := {}


static func get_mesh(kind: String) -> Mesh:
	if not _cache.has(kind):
		match kind:
			"bullet": _cache[kind] = _bullet()
			"cylinder": _cache[kind] = _cylinder()
			"eye": _cache[kind] = _eye()
			"hand_long": _cache[kind] = _hand(0.82, 0.045)
			"hand_short": _cache[kind] = _hand(0.52, 0.06)
			"phantom": _cache[kind] = _phantom()
			"wings": _cache[kind] = _wings()
	return _cache.get(kind)


## A rune round: its glowing nose at the origin pointing -Y, a brass case behind it up +Y
## and a fading cyan tail (god_solid motion 1 flies it nose first onto its origin).
static func _bullet() -> Mesh:
	var b := K.Build.new()
	b.emit = 1.0
	b.cone(Vector3(0, 0.2, 0), Vector3(0, 0.0, 0), 0.075, 8, WHITE, WHITE)
	b.emit = 0.55
	b.tube([Vector3(0, 0.2, 0), Vector3(0, 0.52, 0)], [0.078, 0.078], 8, BRASS, BRASS.darkened(0.25))
	b.emit = 1.0
	b.tube([Vector3(0, 0.27, 0), Vector3(0, 0.31, 0)], [0.085, 0.085], 8, RUNE, RUNE)
	b.alpha = 0.45
	b.tube([Vector3(0, 0.52, 0), Vector3(0, 1.4, 0)], [0.06, 0.005], 6, RUNE, WHITE)
	b.alpha = 1.0
	return b.commit()


## A revolver cylinder lying in the XZ plane, radius 1: a brass rim, a crimson hub, six
## rune-lit chambers and the flutes between them.
static func _cylinder() -> Mesh:
	var b := K.Build.new()
	b.emit = 0.6
	_loop(b, Vector3.ZERO, 1.0, 0.07, 32, BRASS)
	_loop(b, Vector3(0, 0.12, 0), 0.92, 0.04, 32, BRASS.lightened(0.3))
	b.emit = 1.0
	_loop(b, Vector3.ZERO, 0.22, 0.06, 14, CRIMSON)
	for k in 6:
		var a := TAU * float(k) / 6.0
		var c := Vector3(cos(a), 0, sin(a)) * 0.6
		b.emit = 1.0
		_loop(b, c, 0.22, 0.045, 12, RUNE)
		b.ball(c, Vector3(0.1, 0.05, 0.1), WHITE, RUNE, 6, 3)
		var f := a + TAU / 12.0
		b.emit = 0.5
		b.tube([Vector3(cos(f), 0, sin(f)) * 0.3, Vector3(cos(f), 0, sin(f)) * 0.86], [0.035, 0.03], 4, BRASS, BRASS)
	return b.commit()


static func _loop(b: K.Build, c: Vector3, r: float, thick: float, n: int, col: Color, plane := 0) -> void:
	var path := []
	var radii := []
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		path.append(c + (Vector3(cos(a), 0, sin(a)) if plane == 0 else Vector3(cos(a), sin(a), 0)) * r)
		radii.append(thick)
	b.tube(path, radii, 5, col, col)


## The deadeye's eye in the XY plane (it looks along +Z): gold lids, a cyan iris round a
## crimson slit, rays of light over the upper lid; about 2 m wide.
static func _eye() -> Mesh:
	var b := K.Build.new()
	b.emit = 1.0
	b.tube(K.Build.bezier(Vector3(-1, 0, 0), Vector3(0, 1.05, 0), Vector3(1, 0, 0), 14), _taper(15, 0.025, 0.07), 5, BRASS, BRASS)
	b.tube(K.Build.bezier(Vector3(-1, 0, 0), Vector3(0, -0.8, 0), Vector3(1, 0, 0), 14), _taper(15, 0.025, 0.05), 5, BRASS, BRASS)
	_loop(b, Vector3.ZERO, 0.36, 0.05, 20, RUNE, 1)
	_loop(b, Vector3.ZERO, 0.24, 0.025, 16, WHITE, 1)
	b.ball(Vector3(0, 0, 0.02), Vector3(0.07, 0.25, 0.04), CRIMSON, CRIMSON, 6, 4)
	for k in 5:
		var a := deg_to_rad(40.0 + 25.0 * float(k))
		var o := Vector3(cos(a), sin(a), 0)
		b.cone(o * 0.72 + Vector3(0, 0.12, 0), o * 1.2 + Vector3(0, 0.2, 0), 0.05, 4, BRASS, WHITE)
	return b.commit()


## Radii for an n-point lid that is thick in the middle and thin at both corners.
static func _taper(n: int, ends: float, mid: float) -> Array:
	var out := []
	for i in n:
		out.append(lerpf(ends, mid, sin(PI * float(i) / float(n - 1))))
	return out


## A clock hand in the XY plane from the origin up +Y, ending in a diamond.
static func _hand(length: float, width: float) -> Mesh:
	var b := K.Build.new()
	b.emit = 1.0
	b.tube([Vector3(0, -0.12, 0), Vector3(0, length * 0.8, 0)], [width, width * 0.7], 5, WHITE, WHITE)
	b.ball(Vector3(0, length * 0.86, 0), Vector3(width * 2.0, width * 3.0, width), WHITE, WHITE, 4, 3)
	b.ball(Vector3.ZERO, Vector3.ONE * width * 1.8, WHITE, WHITE, 6, 4)
	return b.commit()


## A phantom gunslinger, half see-through: feet at the origin, facing +Z, both pistols
## thrust forward, the coat flaring behind.
static func _phantom() -> Mesh:
	var b := K.Build.new()
	var ghost := Color("d8ccff")
	var deep := Color("7a5ad8")
	b.alpha = 0.7
	b.emit = 0.55
	b.ball(Vector3(0, 1.28, 0), Vector3(0.34, 0.32, 0.32), ghost, ghost, 10, 6)
	b.tube([Vector3(0, 0.98, 0), Vector3(0, 0.62, 0), Vector3(0, 0.38, -0.04)], [0.19, 0.22, 0.3], 8, ghost, deep)
	b.cone(Vector3(0, 0.62, -0.05), Vector3(0, 0.18, -0.45), 0.24, 6, deep, deep)
	for side in [1.0, -1.0]:
		b.tube([Vector3(side * 0.1, 0.42, 0), Vector3(side * 0.13, 0.0, 0.04)], [0.08, 0.07], 5, deep, deep)
		b.tube([Vector3(side * 0.2, 0.92, 0), Vector3(side * 0.16, 0.95, 0.3), Vector3(side * 0.12, 0.98, 0.5)], [0.07, 0.06, 0.055], 5, ghost, ghost)
		b.emit = 1.0
		b.alpha = 0.9
		b.tube([Vector3(side * 0.12, 0.98, 0.45), Vector3(side * 0.12, 1.02, 0.78)], [0.045, 0.04], 5, Color("efe8ff"), RUNE)
		b.alpha = 0.7
		b.emit = 0.55
	return b.commit()


## A pair of feathered wings of light, white with gold tips, shoulders at the origin.
static func _wings() -> Mesh:
	var b := K.Build.new()
	for side in [1.0, -1.0]:
		K._wing(b, side, 1, Vector3(side * 0.16, 0, 0), 30.0, 2.5, BRASS)
		K._wing(b, side, 2, Vector3(side * 0.16, -0.25, 0), -12.0, 1.9, RUNE)
	return b.commit()
