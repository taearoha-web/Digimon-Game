extends RefCounted
## A batch of the gunslinger's small pieces (combat/gunslinger_skill_art.gd): every tracer,
## flash, spark spray, ring, scorch, glyph and mote a skill asks for is gathered by kind and
## palette and drawn as ONE MultiMesh swarm per kind on its GodRangedKit root (each
## instance has its own start delay), so a skill of a hundred pieces is a dozen draw calls
## and a dozen VfxBudget decorations. Cosmetic only; everything frees with the root.
const K := preload("res://combat/god_art/_kit_ranged.gd")
## Scorch marks: black char with crimson-gold cooling cracks (god_veil, alpha blended).
const SCORCH := {"c_core": Color("fff0c8"), "c_mid": Color("ff5a3a"), "c_edge": Color("140a12")}

## The painted face of the same cards (a solid body, a dark ink edge) and its comic burst:
## what the regular skills of the gunslinger, the lunar dancer and the mechanic wear.
const TOON := preload("res://shaders/skill_toon.gdshader")

var toon := false
var root: K
var _sets := {}
var _order: Array[String] = []
## Spray density: the quality's share (phones and the low setting get fewer).
var share := 1.0


func _init(r: K) -> void:
	root = r
	share = [0.4, 0.7, 1.0][VfxBudget.quality()] * MemoryGuard.effect_scale()


## How many of [param n] pieces this batch draws (never below [param least]).
func n_of(n: int, least := 1) -> int:
	return maxi(least, int(ceil(float(n) * share)))


func _put(key: String, geometry: Mesh, shader: Shader, params: Dictionary, xf: Transform3D, delay: float, life: float, factor := 0.0) -> void:
	if toon and shader == K.GLOW:
		shader = TOON
	if not _sets.has(key):
		_sets[key] = {"geometry": geometry, "shader": shader, "params": params, "xforms": [], "customs": [], "end": 0.0}
		_order.append(key)
	var s: Dictionary = _sets[key]
	s.xforms.append(xf)
	s.customs.append(Color(maxf(delay, 0.0), K.rand(float(s.xforms.size()) * 1.37 + delay * 7.1), factor, 0))
	s.end = maxf(s.end, maxf(delay, 0.0) + life)


## A transform laying the beam mesh (+Y, 1 m) from [param from] to [param to], [param width] wide.
static func beam_xf(from: Vector3, to: Vector3, width: float) -> Transform3D:
	var d := to - from
	var y := d.normalized()
	var ref := Vector3.UP if absf(y.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(y).normalized()
	var z := x.cross(y).normalized()
	return Transform3D(Basis(x * width, y * maxf(d.length(), 0.01), z * width), from)


## A transform turning a quad's face (+Z) along [param normal], [param size] across.
static func face_xf(at: Vector3, normal: Vector3, size: Vector3) -> Transform3D:
	var z := normal.normalized()
	var ref := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Transform3D(Basis(x * size.x, y * size.y, z * size.z), at)


## A streak of light drawn out from [param from] to [param to] in [param reach] seconds
## (god_glow mode 16): a tracer, a rail's core or its glow.
func tracer(from: Vector3, to: Vector3, width: float, pal: Dictionary, delay: float, reach := 0.06, linger := 0.16, gain := 1.1) -> void:
	# A white-hot core laid over a coloured glow (gain 1.3 and up): a painted stroke has its
	# own heart, so the core is only drawn for the glowing art.
	if from.distance_to(to) < 0.05 or (toon and gain >= 1.3):
		return
	var life := reach * 4.0 + linger
	if toon:
		width *= 0.62 # a solid stroke reads thicker than a glow
	_put("tr%s|%.2f|%.2f|%.2f" % [pal.c_mid.to_html(), reach, linger, gain], K.mesh("beam"), K.GLOW,
		pal.merged({"mode": 16, "p1": 7.0, "p2": 1.0, "gain": gain, "life": life}), beam_xf(from, to, width), delay, life)


## A flash: a soft disc that swells and a four-point star.
func flash(at: Vector3, size: float, pal: Dictionary, delay: float, life := 0.3) -> void:
	if toon:
		_put("fb%s|%.2f" % [pal.c_mid.to_html(), life], K.mesh("quad"), TOON,
			pal.merged({"mode": 30, "p1": 11.0, "billboard": true, "life": life, "grow": Vector2(0.5, 1.15)}), K.card(at, size * 0.8), delay, life)
		return
	_put("fd%s|%.2f" % [pal.c_mid.to_html(), life], K.mesh("quad"), K.GLOW,
		pal.merged({"mode": 9, "billboard": true, "gain": 0.85, "life": life, "grow": Vector2(0.55, 1.4)}), K.card(at, size), delay, life)
	_put("fs%s|%.2f" % [pal.c_mid.to_html(), life], K.mesh("quad"), K.GLOW,
		pal.merged({"mode": 10, "billboard": true, "gain": 1.0, "life": life * 0.85, "grow": Vector2(0.7, 1.35)}), K.card(at, size * 0.85), delay, life * 0.85)


## A spray of [param n] spark stars bursting from [param at] round [param dir].
func sparks(at: Vector3, n: int, pal: Dictionary, delay: float, speed := 7.0, life := 0.5, size := 0.16, dir := Vector3.UP, spread := 1.0) -> void:
	var key := "sp%s|%.1f|%.2f" % [pal.c_mid.to_html(), speed, life]
	var params: Dictionary = pal.merged({"mode": 10, "billboard": true, "gain": 1.2, "life": life, "burst": speed, "gravity": 5.0, "grow": Vector2(1.1, 0.35)})
	var count := n_of(n, 2)
	for k in count:
		var s := float(k) * 2.31 + at.x * 0.7 + at.z * 1.3 + delay * 5.0
		var rnd := Vector3(K.rand(s) - 0.5, K.rand(s + 1.7) - 0.3, K.rand(s + 3.1) - 0.5) * 2.0
		var out := (dir.normalized() + rnd * spread).normalized()
		_put(key, K.mesh("quad"), K.GLOW, params, K.card(at, size * (0.7 + 0.6 * K.rand(s + 5.3)), out), delay + 0.03 * K.rand(s + 7.7), life)


## A shock ring that runs out to [param radius], lying (or facing [param normal]).
func ring(at: Vector3, radius: float, pal: Dictionary, delay: float, life := 0.5, normal := Vector3.UP, second := 0.6) -> void:
	_put("rg%s|%.2f|%.1f" % [pal.c_mid.to_html(), life, second], K.mesh("quad"), K.GLOW,
		pal.merged({"mode": 1, "p1": 1.0, "p2": second, "gain": 1.0, "life": life}), face_xf(at + Vector3.UP * 0.07 * normal.y, normal, Vector3.ONE * radius), delay, life)


## A glyph circle writing itself (god_glow mode 17), lying or facing [param normal].
func glyph(at: Vector3, size: float, pal: Dictionary, delay: float, life: float, points := 6, normal := Vector3.UP, reveal := 4.0) -> void:
	_put("gl%s|%d|%.2f|%.1f" % [pal.c_mid.to_html(), points, life, reveal], K.mesh("quad"), K.GLOW,
		pal.merged({"mode": 17, "p1": float(points), "p2": reveal, "gain": 1.0, "life": life}), face_xf(at, normal, Vector3.ONE * size), delay, life)


## A scorch mark on the ground: black char with cracks that cool from crimson-gold.
func scorch(at: Vector3, size: float, delay: float, life := 1.5, stretch := Vector2.ONE, yaw := 0.0) -> void:
	var xf := Transform3D(Basis.from_euler(Vector3(-PI / 2, yaw, 0)) * Basis.from_scale(Vector3(size * stretch.x, size * stretch.y, 1.0)), Vector3(at.x, at.y + 0.04, at.z))
	_put("sc|%.2f" % life, K.mesh("quad"), K.VEIL, SCORCH.merged({"mode": 7, "gain": 1.0, "life": life}), xf, delay, life)


## A soft pool of light lying on the ground (or a glow facing [param normal]).
func pool(at: Vector3, radius: float, pal: Dictionary, delay: float, life := 0.6, normal := Vector3.UP) -> void:
	_put("po%s|%.2f" % [pal.c_mid.to_html(), life], K.mesh("quad"), K.GLOW,
		pal.merged({"mode": 9, "gain": 0.8, "life": life}), face_xf(at + Vector3.UP * 0.05 * normal.y, normal, Vector3.ONE * radius), delay, life)


## Motes of rune light drifting up from a disc round [param at].
func motes(at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, life := 1.0, rise := 1.4) -> void:
	var key := "mo%s|%.2f|%.1f" % [pal.c_mid.to_html(), life, rise]
	var params: Dictionary = pal.merged({"mode": 9, "billboard": true, "gain": 1.1, "life": life, "drift": Vector3(0, rise, 0), "sway": 0.35})
	var count := n_of(n, 2)
	for k in count:
		var s := K.rand(float(k) * 3.7 + radius + at.x)
		_put(key, K.mesh("quad"), K.GLOW, params, K.card(at + K.scatter(k, count, radius, at.z) + Vector3.UP * (0.15 + s * 1.2), 0.1 + 0.1 * s), delay + 0.25 * s, life)


## Little rune diamonds converging on [param at] from a shell of [param radius] (a charge).
func gather(at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, life := 0.5) -> void:
	var key := "ga%s|%.2f|%.1f" % [pal.c_mid.to_html(), life, radius]
	var params: Dictionary = pal.merged({"mode": 10, "billboard": true, "gain": 1.2, "life": life, "burst": radius * 3.5 * 0.97, "grow": Vector2(1.0, 0.4)})
	var count := n_of(n, 3)
	for k in count:
		var s := float(k) * 1.91 + radius
		var out := Vector3(K.rand(s) - 0.5, K.rand(s + 2.2) - 0.35, K.rand(s + 4.4) - 0.5).normalized()
		_put(key, K.mesh("quad"), K.GLOW, params, K.card(at + out * radius, 0.16, -out), delay + 0.3 * life * K.rand(s + 6.0), life)


## Solid pieces (god_solid) of one mesh: rune rounds, pistols, afterimages.
func solid(geometry: Mesh, look: Dictionary, xf: Transform3D, delay: float, life: float, key := "") -> void:
	_put("so" + key + str(geometry.get_instance_id()) + "|%.2f" % life, geometry, K.SOLID, look, xf, delay, life)


## Draws every gathered set (one swarm each) and empties the batch.
func flush() -> void:
	for key in _order:
		var s: Dictionary = _sets[key]
		root.swarm(s.geometry, s.shader, s.params, s.xforms, s.customs, 0.0, float(s.end) + 0.03, {"fin": 0.005, "fout": 0.02})
	_sets.clear()
	_order.clear()
