extends "res://combat/gunslinger_art/gun_fx.gd"
## The umbrella caster's batch of small pieces: GunFx plus petals, blossoms and rainbow
## rings, each kind one MultiMesh on its root (a hundred petals are one draw).
const Meshes := preload("res://combat/parasol_art/parasol_meshes.gd")
const PINK := {"tint_a": Color("ff9ab8"), "tint_b": Color("ffe0ea"), "tint_c": Color("f0485a"), "deep": Color("d8345a")}
const RED := {"tint_a": Color("f0485a"), "tint_b": Color("ff8aa0"), "tint_c": Color("ffd0dc"), "deep": Color("a81c40")}
const GILT := {"tint_a": Color("ffe08a"), "tint_b": Color("ff9ab8"), "tint_c": Color("fff4d8"), "deep": Color("f0902a")}
const SKY := {"tint_a": Color("8adcff"), "tint_b": Color("e4f8ff"), "tint_c": Color("ff9ab8"), "deep": Color("3a8ae0")}
const VIOLET := {"tint_a": Color("c49cff"), "tint_b": Color("ffc4e0"), "tint_c": Color("8adcff"), "deep": Color("7a4ad8")}
const CLOUD := {"c_core": Color("ffffff"), "c_mid": Color("ffeef6"), "c_edge": Color("b8ccf8")}
const HUES := {"tint_a": Color("ffffff"), "tint_b": Color("ffffff"), "tint_c": Color("ffffff"), "deep": Color("e8508a"), "prism": 1.0}

var _nth := 0


func _petals(kind: String, look: Dictionary, params: Dictionary, xf: Transform3D, delay: float, life: float, factor := 0.0, height := 0.0) -> void:
	var key := "pt%s%d|%s|%.2f|%.2f|%.2f" % [kind, int(params.motion), str(look.hash()), life, float(params.get("rise", 0.0)), float(params.get("spin", params.get("burst", params.get("fall", 0.0))))]
	_put(key, Meshes.get_mesh(kind), Meshes.PETAL, look.merged(params).merged({"life": life}), xf, delay, life, factor)
	_nth += 1
	var customs: Array = _sets[key].customs
	customs[-1] = Color(maxf(delay, 0.0), K.rand(float(_nth) * 2.17 + xf.origin.x), factor, height)


static func _any(s: float, size: float, at: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(s * 5.0, s * TAU, s * 3.0)).scaled(Vector3.ONE * size), at)


## Petals let go in the air round [param at], drifting down.
func drift_petals(at: Vector3, radius: float, n: int, look: Dictionary, delay: float, life := 1.5, size := 0.3, height := 2.4, kind := "petal") -> void:
	var count := n_of(n, 3)
	for k in count:
		var s := K.rand(float(k) * 2.9 + radius + at.z)
		var spot := at + K.scatter(k, count, radius, at.x + delay) + Vector3.UP * height * (0.45 + 0.55 * s)
		_petals(kind, look, {"motion": 1, "drift": Vector3(0.25, -0.9, 0), "sway": 0.45, "tumble": 3.2}, _any(s, size * (0.7 + 0.6 * s), spot), delay + 0.3 * s, life)


## Petals blown out of [param at] round [param dir] (wide [param spread]: a full burst).
func petal_burst(at: Vector3, n: int, look: Dictionary, delay: float, speed := 7.0, life := 0.9, size := 0.26, dir := Vector3.UP, spread := 1.0, kind := "petal") -> void:
	var count := n_of(n, 4)
	for k in count:
		var s := float(k) * 2.31 + at.x * 0.7 + at.z * 1.3 + delay * 5.0
		var rnd := Vector3(K.rand(s) - 0.5, (K.rand(s + 1.7) - 0.35) * 0.8, K.rand(s + 3.1) - 0.5) * 2.0
		_petals(kind, look, {"motion": 2, "burst": speed, "gravity": 2.6, "sway": 0.3, "tumble": 6.0}, K.card(at, size * (0.7 + 0.6 * K.rand(s + 5.3)), (dir.normalized() + rnd * spread).normalized()), delay + 0.04 * K.rand(s + 7.7), life)


## A ring of petals sweeping outwards along the ground from [param at].
func petal_wave(at: Vector3, reach: float, n: int, look: Dictionary, delay: float, life := 0.8, size := 0.34) -> void:
	var count := n_of(n, 8)
	for k in count:
		var a := TAU * float(k) / float(count)
		_petals("petal", look, {"motion": 2, "burst": reach * 4.1, "gravity": 0.4, "sway": 0.12, "tumble": 5.0}, K.card(at + Vector3.UP * 0.35, size * (0.75 + 0.5 * K.rand(float(k) + reach)), Vector3(sin(a), 0.1, cos(a))), delay + 0.02 * float(k % 3), life)


## Petals whirling round the root's axis, out to [param radius], up to [param height].
## [param spin] rad/s, [param rise] m/s; [param widen] the radius' share from start to end.
func petal_whirl(radius: float, height: float, n: int, look: Dictionary, delay: float, life := 1.0, size := 0.3, spin := 7.0, rise := 0.8, widen := Vector2(0.3, 1.0), kind := "petal", spread := 0.35) -> void:
	var count := n_of(n, 6)
	for k in count:
		var s := K.rand(float(k) * 1.91 + radius)
		var r := radius * (1.0 - 0.6 * K.rand(float(k) * 3.3 + 1.0) * (0.4 + spread))
		_petals(kind, look, {"motion": 3, "spin": spin, "rise": rise, "widen": widen, "tumble": 3.0}, Transform3D(Basis.from_scale(Vector3.ONE * size * (0.7 + 0.6 * s)), Vector3.ZERO), delay + spread * 0.7 * K.rand(float(k) * 5.1), life, r, 0.25 + height * s)


## A petal rain falling from [param height] onto the disc and lying there a moment.
func petal_rain(at: Vector3, radius: float, n: int, look: Dictionary, delay: float, over := 0.6, height := 6.0, flight := 0.45, stay := 0.7, size := 0.32, kind := "petal") -> void:
	var count := n_of(n, 8)
	var life := flight + stay
	for k in count:
		var s := K.rand(float(k) * 1.7 + radius)
		var spot := at + K.scatter(k, count, radius, at.x + 2.0) + Vector3.UP * 0.07
		_petals(kind, look, {"motion": 4, "fall": height, "flight": flight, "slant": Vector3(-0.22, 1.0, 0.0), "sway": 0.5, "tumble": 9.0},
			Transform3D(Basis(Vector3.UP, s * TAU).scaled(Vector3.ONE * size * (0.7 + 0.6 * s)), spot), delay + over * fposmod(float(k) * 0.618, 1.0), life)


## Petals drawn in towards [param at] (a charge).
func petal_gather(at: Vector3, radius: float, n: int, look: Dictionary, delay: float, life := 0.45, size := 0.24) -> void:
	var count := n_of(n, 4)
	for k in count:
		var s := float(k) * 1.91 + radius
		var out := Vector3(K.rand(s) - 0.5, K.rand(s + 2.2) - 0.35, K.rand(s + 4.4) - 0.5).normalized()
		_petals("petal", look, {"motion": 5, "burst": radius * 3.5, "tumble": 7.0}, K.card(at, size, out), delay + 0.35 * life * K.rand(s + 6.0), life)


## A flower opening flat on the ground or facing [param normal] and gone again.
func flower(at: Vector3, size: float, look: Dictionary, delay: float, life := 0.8, normal := Vector3.UP, kind := "sakura") -> void:
	var y := normal.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var basis := Basis(x, y, x.cross(y).normalized()).rotated(y, at.x * 3.0 + at.z).scaled(Vector3.ONE * size)
	var key := "fl%s|%s|%.2f" % [kind, str(look.hash()), life]
	_put(key, Meshes.get_mesh(kind), Meshes.PETAL, look.merged({"motion": 1, "drift": Vector3.ZERO, "sway": 0.0, "tumble": 0.0, "life": life}), Transform3D(basis, at), delay, life)
	_sets[key].customs[-1] = Color(maxf(delay, 0.0), 0.0 if _sets[key].customs.size() % 2 == 1 else 0.07, 0, 0)


## The class's shock: a scalloped ring (rainbow, or c_a / c_b with prism 0).
func bloom_ring(at: Vector3, radius: float, delay: float, life := 0.55, silk := {}, thick := 1.0, normal := Vector3.UP) -> void:
	_put("br%s|%.2f|%.1f" % [str(silk.hash()), life, thick], K.mesh("quad"), Meshes.SILK, {"mode": 3, "p1": thick, "panels": 20.0}.merged(silk).merged({"life": life}), face_xf(at + Vector3.UP * 0.08 * normal.y, normal, Vector3.ONE * radius * 1.05), delay, life)


## Soft white cloud puffs in a ring of [param radius] round [param at].
func clouds(at: Vector3, radius: float, n: int, delay: float, life := 1.2, size := 0.8, spread := 0.5) -> void:
	var params: Dictionary = CLOUD.merged({"mode": 0, "billboard": true, "p1": 1.1, "gain": 0.95, "life": life, "burst": spread, "drift": Vector3(0, 0.12, 0), "sway": 0.12, "grow": Vector2(0.45, 1.15)})
	var count := n_of(n, 4)
	for k in count:
		var a := TAU * float(k) / float(count)
		var out := Vector3(sin(a), 0, cos(a))
		_put("cl%.2f|%.1f" % [life, spread], K.mesh("quad"), K.VEIL, params, K.card(at + out * radius * (0.7 + 0.3 * K.rand(float(k) + at.x)), size * (0.8 + 0.6 * K.rand(float(k) * 3.1)), out), delay + 0.04 * float(k % 4), life)


## Rain: thin streaks of light falling onto the disc, a ripple under each.
func rain(at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, over := 0.8, height := 3.6, width := 0.05) -> void:
	var count := n_of(n, 6)
	for k in count:
		var spot := at + K.scatter(k, count, radius, at.z + 3.0) + Vector3.UP * 0.05
		var t := delay + over * fposmod(float(k) * 0.618, 1.0)
		tracer(spot + Vector3(-0.25, 1.0, 0.0) * height, spot, width, pal, t, 0.05, 0.1, 1.3)
		if k % 2 == 0:
			ring(spot, 0.45, pal, t + 0.16, 0.4)
