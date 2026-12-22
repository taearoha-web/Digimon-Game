extends RefCounted
## The "sticker book" kit of the Priest's, Lancer's and Defender's class skills
## (combat/skill_art/<skill id>.gd, SkillSignature). Cosmetic ONLY: the hero / companion
## code owns every hit, target, buff and timing.
##
## Most fights happen in daylight over bright grass, where additive light vanishes. So the
## forms here are cut like cartoon stickers: a dark ink line, a saturated edge and a face
## graded from light to deep (sticker / band), next to small solid bodies (lathe, lance).
## Light is only the accent. Everything is staged on GodRangedKit roots through the sky
## team's cast (_sky.gd: who casts, how much it may draw, the watch on the caster): one
## clock a root, one draw a piece, one MultiMesh a swarm, every mesh built once and cached,
## painted by shaders already in the game (god_solid, god_veil, parasol_silk, parasol_petal).
const K := preload("res://combat/god_art/_kit_ranged.gd")
const A := preload("res://combat/skill_art/_sky.gd")
const P := preload("res://combat/parasol_art/parasol_meshes.gd")
const FLAT := Vector3(-PI / 2, 0, 0)
## A palette: the face's light and deep tones, its edge, the ink line round it.
const GOLD := {"hi": Color("fff2a8"), "lo": Color("ffbc2a"), "edge": Color("dd7f0c"), "ink": Color("71360a")}
const IVORY := {"hi": Color("ffffff"), "lo": Color("fbeecb"), "edge": Color("eeb44a"), "ink": Color("8a4f12")}
const PEARL := {"hi": Color("ffffff"), "lo": Color("e6efff"), "edge": Color("9db8ee"), "ink": Color("35509c")}
const LAPIS := {"hi": Color("86c4ff"), "lo": Color("2c62e4"), "edge": Color("1b3cae"), "ink": Color("0f1c58")}
const JADE := {"hi": Color("d6ffd2"), "lo": Color("34d188"), "edge": Color("0f8f62"), "ink": Color("07493c")}
const ICE := {"hi": Color("f4ffff"), "lo": Color("86dcff"), "edge": Color("2f8fe6"), "ink": Color("143c8c")}
const ROSE := {"hi": Color("ffe2ea"), "lo": Color("ff7ea6"), "edge": Color("d6366c"), "ink": Color("6a1036")}
const CRIMSON := {"hi": Color("ffb08a"), "lo": Color("f0382e"), "edge": Color("b0121e"), "ink": Color("4c0614")}
const FIRE := {"hi": Color("fff0a0"), "lo": Color("ff9a1e"), "edge": Color("ec3e10"), "ink": Color("6e1006")}
const STEEL := {"hi": Color("ffffff"), "lo": Color("b9cbe2"), "edge": Color("6f88ae"), "ink": Color("253352")}
const STONE := {"hi": Color("f2dfba"), "lo": Color("b88f5e"), "edge": Color("7e5630"), "ink": Color("3c2413")}
const TEAL := {"hi": Color("e2fff4"), "lo": Color("3fdcc0"), "edge": Color("0e9a98"), "ink": Color("06464e")}
const VIOLET := {"hi": Color("f0dcff"), "lo": Color("a06cf4"), "edge": Color("6a34c6"), "ink": Color("2e1266")}
static var _store := {}


static func keep(key: String, make: Callable) -> Mesh:
	if not _store.has(key):
		_store[key] = make.call()
	return _store[key]


## Paint of the solid pieces (god_solid): their own colours, a light rim.
const PAINT := {"rim": 0.0, "whole": 1.0, "shadow": Color("5a4668")}
const BODY := {"rim": 0.35, "whole": 1.0, "glow": Color("fff2cc"), "shadow": Color("5a4668")}


# ---------------------------------------------------------------------------
# Stickers: flat shapes with an ink line, an edge and a graded face (XY plane, front +Z)
# ---------------------------------------------------------------------------
static func _grown(poly: PackedVector2Array, by: float) -> Array:
	return Geometry2D.offset_polygon(poly, by, Geometry2D.JOIN_MITER)


static func _fill(b: K.Build, polys: Array, z: float, low: Color, high: Color, y0: float, y1: float, face := 1.0) -> void:
	var n := Vector3(0, 0, face)
	for poly: PackedVector2Array in polys:
		var ids := Geometry2D.triangulate_polygon(poly)
		for i in ids:
			var p := poly[i]
			b.v(Vector3(p.x, p.y, z), n, low.lerp(high, clampf((p.y - y0) / maxf(y1 - y0, 0.001), 0.0, 1.0)), b.emit, b.alpha)


## One sticker of [param poly]: [param rim] the edge band, [param line] the ink outside it,
## [param d] the step between its layers. Two-sided unless [param back] is false.
## [param glass] below 1: a pane, its face that clear between solid leads (wide prints,
## so the ground and a foe's warning on it still show).
static func sticker(b: K.Build, poly: PackedVector2Array, pal: Dictionary, rim := 0.04, line := 0.03, d := 0.012, back := true, glass := 1.0) -> void:
	var y0 := INF
	var y1 := -INF
	for p in poly:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
	if glass < 1.0:
		_hem(b, _grown(poly, line)[0], line * 1.6, pal.ink, 0.0)
		_hem(b, poly, rim, pal.edge, d)
		b.alpha = glass
		_fill(b, _grown(poly, -rim), d * 2.0, pal.lo, pal.hi, y0, y1)
		b.alpha = 1.0
		return
	if line > 0.0:
		_fill(b, _grown(poly, line), 0.0, pal.ink, pal.ink, y0, y1)
	var inner := _grown(poly, -rim) if rim > 0.0 else [poly]
	for side: float in ([1.0, -1.0] if back else [1.0]):
		if rim > 0.0:
			_fill(b, [poly], d * side, pal.edge, pal.edge, y0, y1, side)
		_fill(b, inner, d * 2.0 * side, pal.lo, pal.hi, y0, y1, side)


## The hem of an outline: a band [param w] wide just inside it.
static func _hem(b: K.Build, shape: PackedVector2Array, w: float, tone: Color, z: float) -> void:
	var n := shape.size()
	var turn := 1.0 if Geometry2D.is_polygon_clockwise(shape) else -1.0
	var inner := []
	for i in n:
		var p := shape[i]
		var d0 := (p - shape[(i + n - 1) % n]).normalized()
		var d1 := (shape[(i + 1) % n] - p).normalized()
		inner.append(p + (Vector2(d0.y, -d0.x) + Vector2(d1.y, -d1.x)).normalized() * turn * w)
	for i in n:
		var j := (i + 1) % n
		b.quad(Vector3(shape[i].x, shape[i].y, z), Vector3(shape[j].x, shape[j].y, z), Vector3(inner[j].x, inner[j].y, z), Vector3(inner[i].x, inner[i].y, z), tone, tone)


static func _annulus(b: K.Build, r0: float, r1: float, z: float, low: Color, high: Color, segs: int, from := 0.0, arc := TAU) -> void:
	var n := Vector3(0, 0, 1)
	for i in segs:
		var a0 := from + arc * float(i) / float(segs)
		var a1 := from + arc * float(i + 1) / float(segs)
		var c0 := low.lerp(high, 0.5 + 0.5 * sin(a0))
		var c1 := low.lerp(high, 0.5 + 0.5 * sin(a1))
		var p := [Vector3(cos(a0) * r0, sin(a0) * r0, z), Vector3(cos(a0) * r1, sin(a0) * r1, z), Vector3(cos(a1) * r1, sin(a1) * r1, z), Vector3(cos(a1) * r0, sin(a1) * r0, z)]
		for k in [[0, c0], [1, c0], [2, c1], [0, c0], [2, c1], [3, c1]]:
			b.v(p[k[0]], n, k[1], b.emit, b.alpha)


## A ring sticker from radius [param r0] to [param r1].
static func band(b: K.Build, r0: float, r1: float, pal: Dictionary, rim := 0.02, line := 0.02, d := 0.012, segs := 48, back := false, from := 0.0, arc := TAU) -> void:
	if line > 0.0:
		_annulus(b, maxf(r0 - line, 0.0), r1 + line, 0.0, pal.ink, pal.ink, segs, from, arc)
	for side: float in ([1.0, -1.0] if back else [1.0]):
		if rim > 0.0:
			_annulus(b, r0, r1, d * side, pal.edge, pal.edge, segs, from, arc)
		_annulus(b, minf(r0 + rim, r1), maxf(r1 - rim, r0), d * 2.0 * side, pal.lo, pal.hi, segs, from, arc)


## Where a sticker of the mesh goes: turned [param turn] in its plane, [param size] big.
static func at(x: float, y: float, turn := 0.0, size := 1.0, z := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, turn).scaled(Vector3(size, size, 1.0)), Vector3(x, y, z))


# --- outlines (Vector2, y up) ------------------------------------------------
static func poly(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(Vector2(p[0], p[1]))
	return out


## Mirrors the right half (from the top point down to the bottom one) into a whole outline.
static func mirrored(half: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in half:
		out.append(Vector2(p[0], p[1]))
	for i in range(half.size() - 1, -1, -1):
		if absf(float(half[i][0])) > 0.0001:
			out.append(Vector2(-float(half[i][0]), half[i][1]))
	return out


static func star2(points: int, r0: float, r1: float, turn := PI / 2, uneven := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points * 2:
		var a := turn + PI * float(i) / float(points)
		var r := r1 if i % 2 == 0 else r0
		if uneven > 0.0 and i % 2 == 0:
			r *= 1.0 - uneven * K.rand(float(i) * 3.3)
		out.append(Vector2(cos(a), sin(a)) * r)
	return out


static func disc2(r: float, n := 24, squash := 1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		out.append(Vector2(cos(a) * r, sin(a) * r * squash))
	return out


## A cross with flared arms: [param up], [param down], [param side] long, [param w] half wide at the heart.
static func cross2(up := 1.0, down := 1.0, side := 1.0, w := 0.12, flare := 2.0) -> PackedVector2Array:
	var f := w * flare
	var notch := w * 0.5
	return poly([[0, up - notch], [f, up], [w, w], [side, f], [side - notch, 0], [side, -f], [w, -w], [f, -down], [0, -down + notch], [-f, -down], [-w, -w], [-side, -f], [-side + notch, 0], [-side, f], [-w, w], [-f, up]])


## A feather from its quill at the origin to its tip at +Y.
static func feather2(length: float, w: float) -> PackedVector2Array:
	return poly([[0, 0], [w * 0.5, length * 0.22], [w * 0.62, length * 0.55], [w * 0.42, length * 0.84], [0.0, length], [-w * 0.3, length * 0.78], [-w * 0.42, length * 0.45], [-w * 0.3, length * 0.18]])


static func leaf2(length: float, w: float) -> PackedVector2Array:
	return mirrored([[0, length], [w * 0.32, length * 0.72], [w * 0.5, length * 0.42], [w * 0.3, length * 0.14], [0, 0]])


## A knight's shield, its middle at the origin.
static func shield2(w: float, h: float) -> PackedVector2Array:
	return mirrored([[0, h * 0.52], [w * 0.55, h * 0.44], [w, h * 0.5], [w * 0.98, h * 0.1], [w * 0.78, -h * 0.24], [w * 0.4, -h * 0.5], [0, -h * 0.68]])


static func heart2(r: float) -> PackedVector2Array:
	return mirrored([[0, r * 0.5], [r * 0.3, r * 0.85], [r * 0.68, r * 0.88], [r * 0.96, r * 0.56], [r * 0.92, r * 0.1], [r * 0.5, -r * 0.45], [0, -r * 0.95]])


## A gothic window: a pointed arch standing on the origin.
static func gothic2(w: float, h: float) -> PackedVector2Array:
	return mirrored([[0, h], [w * 0.45, h * 0.88], [w * 0.82, h * 0.72], [w, h * 0.52], [w, 0]])


## A crown with [param points] points, its foot at the origin.
static func crown2(w: float, h: float) -> PackedVector2Array:
	return mirrored([[0, h], [w * 0.22, h * 0.45], [w * 0.52, h * 0.82], [w * 0.66, h * 0.42], [w * 1.12, h * 0.72], [w * 0.92, 0]])


## A crescent opening to +Y, its belly at -Y (radius r).
static func moon2(r: float, thick: float, span := 1.25, n := 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(-span, span, float(i) / float(n)) - PI / 2
		out.append(Vector2(cos(a), sin(a)) * r)
	for i in range(n - 1, 0, -1):
		var f := float(i) / float(n)
		var a := lerpf(-span, span, f) - PI / 2
		out.append(Vector2(cos(a), sin(a)) * (r - thick * sin(f * PI)))
	return out


## A jagged thunderbolt from (0, length) down to its point at the origin.
static func bolt2(length: float, w: float, zig := 5, salt := 0.0) -> PackedVector2Array:
	var right := []
	var left := []
	for i in zig:
		var f := 1.0 - float(i) / float(zig)
		var x := (K.rand(float(i) * 2.3 + salt) - 0.5) * w * 2.6 * (1.0 if i > 0 else 0.4)
		var half := w * (0.35 + 0.65 * f)
		var y := length * f
		var kick := w * (0.9 if i % 2 == 0 else -0.9)
		right.append(Vector2(x + half, y))
		right.append(Vector2(x + half * 0.55 + kick, y - length / float(zig) * 0.72))
		left.append(Vector2(x - half, y))
		left.append(Vector2(x - half * 0.75 + kick, y - length / float(zig) * 0.88))
	var out := PackedVector2Array()
	for p in right:
		out.append(p)
	out.append(Vector2.ZERO)
	for i in range(left.size() - 1, -1, -1):
		out.append(left[i])
	return out


static func flame2(h: float, w: float) -> PackedVector2Array:
	return poly([[0, 0], [w * 0.75, h * 0.1], [w, h * 0.34], [w * 0.62, h * 0.6], [w * 0.74, h * 0.82], [w * 0.2, h * 0.68], [0, h], [-w * 0.42, h * 0.62], [-w * 0.72, h * 0.74], [-w * 0.95, h * 0.36], [-w * 0.7, h * 0.1]])


# --- solid bodies ------------------------------------------------------------
## A turned body round +Y: [param profile] = [[y, radius, colour, self-lit 0..1], ...].
static func lathe(b: K.Build, profile: Array, sides := 16) -> void:
	var rings := []
	for i in profile.size():
		var p: Array = profile[i]
		var r := maxf(float(p[1]), 0.002)
		rings.append([Vector3(0, p[0], 0), Vector3(r, 0, 0), Vector3(0, 0, r), p[2], float(p[3]) if p.size() > 3 else b.emit, b.alpha])
	b.loft(rings, sides)


## A wing of feather stickers for side [param side] (-1 / +1), [param length] long, its arm
## lifted [param lift] degrees; god_solid folds it (spread) and beats it (flap) as wing
## [param pair] (1 the top one .. 3 the lowest) from the shoulder height [param y].
static func wing(b: K.Build, side: float, y: float, lift: float, length: float, pal: Dictionary, tips: Dictionary, pair := 1) -> void:
	b.uv2 = Vector2(side * float(pair), y)
	b.emit = 0.88
	var dir := func(deg: float) -> Vector3:
		var r := deg_to_rad(deg)
		return Vector3(side * cos(r), sin(r), 0)
	var p0 := Vector3(side * 0.16, y, 0)
	var p1: Vector3 = p0 + dir.call(lift + 14.0) * length * 0.36
	var p2: Vector3 = p1 + dir.call(lift - 8.0) * length * 0.28
	var z := [-0.02 * float(pair)] # (an array: a lambda keeps copies of plain values)
	var put := func(base: Vector3, deg: float, long: float, wide: float, paint: Dictionary) -> void:
		z[0] += 0.011
		b.xf = Transform3D(Basis(Vector3.BACK, deg_to_rad(deg if side > 0.0 else 180.0 - deg) - PI / 2) * Basis.from_scale(Vector3(side, 1, 1)), base + Vector3(0, 0, z[0]))
		sticker(b, feather2(long, wide), paint, wide * 0.1, wide * 0.09, 0.004, false)
	for k in 7:
		var f := float(k) / 6.0
		put.call(p1.lerp(p2, f * 0.95), lift - 84.0 + 92.0 * f, length * lerpf(0.5, 0.66, f), length * 0.135, tips)
	for k in 5:
		var f := float(k) / 4.0
		put.call(p0.lerp(p1, 0.12 + f * 0.8), lift - 98.0 + 16.0 * f, length * lerpf(0.3, 0.46, f), length * 0.13, tips)
	for k in 7:
		var f := float(k) / 6.0
		put.call(p0.lerp(p1, f * 1.7) if f < 0.58 else p1.lerp(p2, (f - 0.58) * 2.2), lift - 92.0 + 78.0 * f, length * lerpf(0.2, 0.3, f), length * 0.105, pal)
	b.xf = Transform3D.IDENTITY
	b.uv2 = Vector2.ZERO


## Pairs of wings: [param pairs] = [[lift, length, shoulder y], ...].
static func wings(key: String, pal: Dictionary, tips: Dictionary, pairs: Array) -> Mesh:
	return keep("wings_" + key, func():
		var b := K.Build.new()
		for i in range(pairs.size() - 1, -1, -1):
			var w: Array = pairs[i]
			for side: float in [-1.0, 1.0]:
				wing(b, side, float(w[2]), float(w[0]), float(w[1]), pal, tips, i + 1)
		return b.commit())


## A strip of cloth or light along [param points], as wide as [param widths] says at each
## (parasol_silk mode 0 draws it out from its start and wipes it away after).
static func taper(points: Array, widths: Array, sides: Array) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := points.size()
	for i in n - 1:
		for c in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 0], [i + 1, 1], [i, 1]]:
			var j: int = c[0]
			var s: Vector3 = sides[j]
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(float(c[1]), 1.0 - float(j) / float(n - 1)))
			st.add_vertex((points[j] as Vector3) + s * float(widths[j]) * (float(c[1]) - 0.5))
	return st.commit()


## A sweeping blade of force: an arc of radius 1 round +Y from [param a0] to [param a1]
## (0 is +Z), [param w] wide at its belly, thin at both ends; its outer edge is UV.x 1.
static func sweep(key: String, a0: float, a1: float, w := 0.34, rise := 0.0, tilt := 0.0) -> Mesh:
	return keep("sweep_" + key, func():
		var pts := []
		var wide := []
		var side := []
		var n := 30
		for i in n + 1:
			var f := float(i) / float(n)
			var a := lerpf(a0, a1, f)
			var out := Vector3(sin(a), 0, cos(a))
			pts.append(out * (1.0 - w * 0.5 * sin(f * PI)) + Vector3.UP * rise * f)
			wide.append(w * pow(sin(clampf(f * 0.94 + 0.04, 0.0, 1.0) * PI), 0.7))
			side.append((out + Vector3.UP * tilt).normalized())
		return taper(pts, wide, side))


## A spiral of ribbon winding up round +Y: radius 1, height 1.
static func coil(key: String, turns: float, w := 0.12, r0 := 1.0, r1 := 1.0, phase := 0.0) -> Mesh:
	return keep("coil_" + key, func():
		var pts := []
		var wide := []
		var side := []
		var n := int(26.0 * turns) + 4
		for i in n + 1:
			var f := float(i) / float(n)
			var a := phase + TAU * turns * f
			pts.append(Vector3(sin(a) * lerpf(r0, r1, f), f, cos(a) * lerpf(r0, r1, f)))
			wide.append(w * sin(clampf(f * 0.9 + 0.06, 0.0, 1.0) * PI))
			side.append(Vector3.UP)
		return taper(pts, wide, side))


# ---------------------------------------------------------------------------
# Small solid chips (parasol_petal: opaque, one MultiMesh a swarm)
# ---------------------------------------------------------------------------
static func chip(kind: String) -> Mesh:
	return keep("chip_" + kind, func():
		var shape := star2(4, 0.16, 0.5)
		match kind:
			"cross": shape = cross2(0.5, 0.5, 0.36, 0.09, 1.5)
			"plus": shape = poly([[0.14, 0.44], [0.14, 0.14], [0.44, 0.14], [0.44, -0.14], [0.14, -0.14], [0.14, -0.44], [-0.14, -0.44], [-0.14, -0.14], [-0.44, -0.14], [-0.44, 0.14], [-0.14, 0.14], [-0.14, 0.44]])
			"feather": shape = Transform2D(0.0, Vector2(0, -0.5)) * feather2(1.0, 0.34)
			"leaf": shape = Transform2D(0.0, Vector2(0, -0.5)) * leaf2(1.0, 0.42)
			"shard": shape = poly([[0, 0.5], [0.17, 0.05], [0.06, -0.5], [-0.15, -0.12]])
			"heart": shape = heart2(0.45)
			"rock": shape = poly([[0.05, 0.42], [0.4, 0.2], [0.34, -0.24], [-0.02, -0.42], [-0.4, -0.18], [-0.32, 0.26]])
			"scale": shape = mirrored([[0, 0.5], [0.34, 0.2], [0.36, -0.12], [0, -0.45]])
			"spark": shape = star2(4, 0.07, 0.5)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var layers := [[_grown(shape, 0.05), 0.0, 0.0], [_grown(shape, -0.02), 0.012, 0.62]]
		for l in layers:
			for side: float in [1.0, -1.0]:
				for part: PackedVector2Array in l[0]:
					for i in Geometry2D.triangulate_polygon(part):
						st.set_color(Color.WHITE)
						st.set_normal(Vector3(0, 0, side))
						st.set_uv(Vector2(0.15, l[2] + (0.3 * (part[i].y + 0.5) if l[2] > 0.0 else 0.0)))
						st.set_uv2(Vector2.ZERO)
						st.add_vertex(Vector3(part[i].x, part[i].y, float(l[1]) * side))
		return st.commit())


## The chip shader's tones of a palette.
static func look(pal: Dictionary) -> Dictionary:
	return {"tint_a": pal.lo, "tint_b": pal.hi, "tint_c": pal.edge, "deep": pal.ink}


## A light (god_glow) palette of one of ours.
static func shine(pal: Dictionary) -> Dictionary:
	return {"c_core": (pal.hi as Color).lerp(Color.WHITE, 0.3), "c_mid": pal.lo, "c_edge": pal.edge}


## The batch of small pieces of one root: every kind and palette is one swarm.
class Bits extends "res://combat/parasol_art/parasol_fx.gd":
	const Kit := preload("res://combat/skill_art/_toon_kit.gd")

	func _init(r: GodRangedKit, thin := 1.0) -> void:
		super(r)
		share *= thin

	func _chip(kind: String, pal: Dictionary, params: Dictionary, xf: Transform3D, delay: float, life: float, factor := 0.0, height := 0.0) -> void:
		var key := "ch%s%d|%s|%.2f|%.1f" % [kind, int(params.motion), str(pal.hash()), life, float(params.get("burst", params.get("spin", params.get("fall", 0.0))))]
		_put(key, Kit.chip(kind), ParasolMeshes.PETAL, Kit.look(pal).merged(params).merged({"life": life}), xf, delay, life, factor)
		_nth += 1
		_sets[key].customs[-1] = Color(maxf(delay, 0.0), GodRangedKit.rand(float(_nth) * 2.17 + xf.origin.x), factor, height)

	## Thrown out of [param at] round [param dir].
	func burst(kind: String, at: Vector3, n: int, pal: Dictionary, delay: float, speed := 7.0, life := 0.7, size := 0.26, dir := Vector3.UP, spread := 1.0, gravity := 5.0) -> void:
		for k in n_of(n, 3):
			var s := float(k) * 2.31 + at.x * 0.7 + at.z * 1.3 + delay * 5.0
			var rnd := Vector3(GodRangedKit.rand(s) - 0.5, (GodRangedKit.rand(s + 1.7) - 0.3) * 0.9, GodRangedKit.rand(s + 3.1) - 0.5) * 2.0
			_chip(kind, pal, {"motion": 2, "burst": speed, "gravity": gravity, "sway": 0.1, "tumble": 7.0}, GodRangedKit.card(at, size * (0.65 + 0.7 * GodRangedKit.rand(s + 5.3)), (dir.normalized() + rnd * spread).normalized()), delay + 0.03 * GodRangedKit.rand(s + 7.7), life)

	## Drawn in to [param at].
	func gather_in(kind: String, at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, life := 0.4, size := 0.2) -> void:
		for k in n_of(n, 3):
			var s := float(k) * 1.91 + radius
			var out := Vector3(GodRangedKit.rand(s) - 0.5, GodRangedKit.rand(s + 2.2) - 0.35, GodRangedKit.rand(s + 4.4) - 0.5).normalized()
			_chip(kind, pal, {"motion": 5, "burst": radius * 3.5, "tumble": 5.0}, GodRangedKit.card(at, size, out), delay + 0.3 * life * GodRangedKit.rand(s + 6.0), life)

	## Rising (or sinking) through the air over a disc.
	func float_up(kind: String, at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, life := 1.1, size := 0.24, rise := 1.5, over := 0.35, height := 1.0) -> void:
		for k in n_of(n, 3):
			var s := GodRangedKit.rand(float(k) * 2.9 + radius)
			var spot := at + GodRangedKit.scatter(k, n_of(n, 3), radius, at.x + delay) + Vector3.UP * (0.2 + height * s)
			_chip(kind, pal, {"motion": 1, "drift": Vector3(0, rise, 0), "sway": 0.25, "tumble": 1.2}, Transform3D(Basis(Vector3.UP, s * TAU).scaled(Vector3.ONE * size * (0.7 + 0.6 * s)), spot), delay + over * fposmod(float(k) * 0.618, 1.0), life)

	## A ring of them running out along the ground.
	func wave(kind: String, at: Vector3, reach: float, n: int, pal: Dictionary, delay: float, life := 0.6, size := 0.3, up := 0.25) -> void:
		var count := n_of(n, 6)
		for k in count:
			var a := TAU * (float(k) + 0.3 * GodRangedKit.rand(float(k))) / float(count)
			_chip(kind, pal, {"motion": 2, "burst": reach * 4.0, "gravity": 3.0, "sway": 0.05, "tumble": 6.0}, GodRangedKit.card(at + Vector3.UP * 0.2, size * (0.7 + 0.6 * GodRangedKit.rand(float(k) + reach)), Vector3(sin(a), up, cos(a)).normalized()), delay, life)

	## Whirling round the root's axis.
	func whirl(kind: String, radius: float, height: float, n: int, pal: Dictionary, delay: float, life := 0.9, size := 0.28, spin := 7.0, rise := 0.6, widen := Vector2(0.3, 1.0)) -> void:
		for k in n_of(n, 5):
			var s := GodRangedKit.rand(float(k) * 1.91 + radius)
			_chip(kind, pal, {"motion": 3, "spin": spin, "rise": rise, "widen": widen, "tumble": 3.0}, Transform3D(Basis.from_scale(Vector3.ONE * size * (0.7 + 0.6 * s)), Vector3.ZERO), delay + 0.2 * GodRangedKit.rand(float(k) * 5.1), life, radius * (0.55 + 0.45 * GodRangedKit.rand(float(k) * 3.3)), 0.2 + height * GodRangedKit.rand(float(k) * 4.7))

	## Copies of one solid mesh, still in the air or on the ground, each with its own delay.
	func copies(geometry: Mesh, spots: Array, delays: Array, life: float, paint := {}, key := "") -> void:
		for k in spots.size():
			solid(geometry, Kit.PAINT.merged(paint, true), spots[k], float(delays[k]) if k < delays.size() else 0.0, life, key)


static func bits(c: A.Cast, r: K) -> Bits:
	return Bits.new(r, 1.0 if c.hero else 0.45) if r else null


# ---------------------------------------------------------------------------
# The cast and its roots
# ---------------------------------------------------------------------------
static func cast(parent: Node3D, skill: Dictionary, origin: Vector3, seconds: float, visual: HeroVisual = null, beat := true) -> A.Cast:
	return A.cast(parent, skill, origin, seconds, visual, beat)


static func ground(p: Vector3, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.z)


# ---------------------------------------------------------------------------
# Pieces
# ---------------------------------------------------------------------------
## A piece that pops in ([param pop] s, a little over its size) and shrinks away at its end.
static func show(r: K, mesh: Mesh, spot: Vector3, size: float, angles: Vector3, start: float, seconds: float, o := {}, paint := {}) -> MeshInstance3D:
	if not r:
		return null
	var pop := float(o.get("pop", 0.1))
	var out := float(o.get("out", 0.16))
	var base := {"fin": 0.01, "fout": 0.05}
	if not o.has("scale_curve"):
		base["scale_curve"] = [0.0, 0.25, pop, 1.12, pop * 1.7, 1.0, maxf(seconds - out, pop * 1.8), 1.0, seconds, 0.0]
	return r.add(mesh, K.SOLID, PAINT.merged(paint, true), spot, Vector3.ONE * size, angles, start, seconds, base.merged(o, true))


## Gives the piece just shown its own size along each axis (a lane as long as its skill).
static func stretch(r: K, node: MeshInstance3D, size: Vector3) -> void:
	if node:
		r.pieces[-1].size = size


## The same standing to face the camera, leaned back to meet its look.
static func face(r: K, mesh: Mesh, spot: Vector3, size: float, start: float, seconds: float, o := {}, paint := {}, roll := 0.0, lean := -0.3) -> MeshInstance3D:
	return show(r, mesh, spot, size, Vector3(lean, 0, roll), start, seconds, {"yaw_cam": true}.merged(o, true), paint)


## A print on the ground, opening from its middle.
static func printed(r: K, mesh: Mesh, radius: float, start: float, seconds: float, spin := 0.0, o := {}, spot := Vector3.ZERO, yaw := 0.0) -> MeshInstance3D:
	return show(r, mesh, spot + Vector3.UP * 0.05, radius, Vector3(-PI / 2, yaw, 0), start, seconds, {"spin": Vector3(0, spin, 0), "priority": -1, "pop": 0.14, "fout": 0.2, "scale_curve": [0.0, 0.1, 0.16, 1.03, 0.24, 1.0, seconds, 1.0]}.merged(o, true))


## A soft pool of colour under a print.
static func pool(r: K, radius: float, a: Color, b: Color, start: float, seconds: float, gain := 0.6, spot := Vector3.ZERO) -> void:
	if r:
		r.add(K.mesh("quad"), P.SILK, {"mode": 5, "p1": 0.7, "c_a": a, "c_b": b, "gain": gain}, spot + Vector3.UP * 0.035, Vector3.ONE * radius, FLAT, start, seconds, {"fin": 0.08, "fout": seconds * 0.5, "priority": -2, "grow": 0.18, "from": 0.4})


## A toon shock ring running out to [param radius]: two flat tones, a pale lip.
static func shock(r: K, spot: Vector3, radius: float, pal: Dictionary, start: float, life := 0.45, thick := 0.8, scallops := 0.0, angles := FLAT, o := {}) -> void:
	if r:
		r.add(K.mesh("quad"), P.SILK, {"mode": 3, "p1": thick, "panels": scallops, "prism": 0.0, "c_a": pal.edge, "c_b": pal.lo, "life": life}, spot + Vector3.UP * (0.08 if angles == FLAT else 0.0), Vector3.ONE * radius * 1.06, angles, start, life, {"fin": 0.001, "fout": 0.04}.merged(o, true))


## A streak of two flat tones from [param from] to [param to]: a flight's tail, a falling light.
static func trail(r: K, from: Vector3, to: Vector3, width: float, a: Color, b: Color, start: float, draw: float, linger := 0.18, o := {}) -> void:
	if r and from.distance_to(to) > 0.05:
		var life := draw + linger
		r.add(K.mesh("beam"), P.SILK, {"mode": 0, "p1": draw / life, "prism": 0.0, "c_a": a, "c_b": b}, from, Vector3(width, from.distance_to(to), width), A.along(to - from), start, life, {"fin": 0.001, "fout": 0.03}.merged(o, true))


## A cached strip (sweep, coil) drawn out in [param draw] s and wiped away.
static func silk(r: K, mesh: Mesh, spot: Vector3, size: Vector3, angles: Vector3, a: Color, b: Color, start: float, draw: float, linger := 0.2, o := {}) -> void:
	if r:
		var life := draw + linger
		r.add(mesh, P.SILK, {"mode": 0, "p1": draw / life, "prism": 0.0, "c_a": a, "c_b": b}, spot, size, angles, start, life, {"fin": 0.001, "fout": 0.04}.merged(o, true))


static func flash(r: K, spot: Vector3, size: float, pal: Dictionary, start: float, seconds := 0.22, gain := 0.55) -> void:
	A.flash(r, spot, size, shine(pal), start, seconds, gain)


## The blink of a release: a small cut star over a soft flash (light alone is lost on grass).
static func glint(r: K, spot: Vector3, size: float, pal: Dictionary, start := 0.0, seconds := 0.2) -> void:
	if not r:
		return
	face(r, keep("glint_%d" % pal.hash(), func():
		var b := K.Build.new()
		b.emit = 1.0
		sticker(b, star2(4, 0.2, 1.0), pal, 0.07, 0.06, 0.01, false)
		b.xf = at(0, 0, PI / 4, 0.55, 0.03)
		sticker(b, star2(4, 0.3, 1.0), {"hi": Color.WHITE, "lo": pal.hi, "edge": pal.hi, "ink": pal.hi}, 0.0, 0.0, 0.01, false)
		return b.commit()), spot + r.toward_camera() * 0.25, size, start, seconds, {"pop": seconds * 0.3, "out": seconds * 0.6, "priority": 1}, {}, 0.25)


static func light(r: K, spot: Vector3, color: Color, energy: float, reach: float, start: float, seconds := 0.4) -> void:
	if not r or not VfxBudget.can_light():
		return
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = 0.0
	lamp.omni_range = reach
	lamp.position = spot
	VfxBudget.track_light(lamp)
	r.add_child(lamp)
	var tween := r.create_tween()
	tween.tween_interval(maxf(start, 0.0))
	tween.tween_property(lamp, "light_energy", energy * 0.45, 0.04)
	tween.tween_property(lamp, "light_energy", 0.0, seconds)


## The comic burst behind a blow: a jagged star of two palettes.
static func pow_mesh(key: String, outer: Dictionary, inner: Dictionary, points := 9) -> Mesh:
	return keep("pow_" + key, func():
		var b := K.Build.new()
		b.emit = 0.95
		sticker(b, star2(points, 0.5, 1.0, PI / 2, 0.28), outer, 0.07, 0.05, 0.012, false)
		b.xf = at(0, 0, 0.3, 0.58, 0.03)
		sticker(b, star2(points, 0.45, 1.0, PI / 2, 0.2), inner, 0.0, 0.0, 0.012, false)
		return b.commit())


## A blow lands: the comic burst for a blink, a ring round it, chips thrown out.
static func hit(c: A.Cast, r: K, spot: Vector3, size: float, key: String, outer: Dictionary, inner: Dictionary, start: float, kind := "spark", n := 9, dir := Vector3.UP) -> void:
	if not r:
		return
	var cam := r.toward_camera()
	face(r, pow_mesh(key, outer, inner), spot + cam * 0.35, size, start, 0.27, {"pop": 0.05, "out": 0.12, "priority": 1}, {}, 0.4 * K.rand(size + spot.x) - 0.2)
	if c.has(1):
		flash(r, spot + cam * 0.4, size * 1.5, inner, start, 0.2, 0.5)
	var fx := bits(c, r)
	fx.burst(kind, spot + cam * 0.2, n, outer, start, 5.5 + size * 2.0, 0.55, 0.2 + 0.09 * size, dir)
	fx.flush()


## A projectile that is a drawn thing: [param mesh] flies nose (+Y) first from [param from] to
## [param to] on a two-toned streak. Null: no room (the shared essential body flies).
static func fly(c: A.Cast, from: Vector3, to: Vector3, seconds: float, mesh: Mesh, size: float, tones: Array, width: float, o := {}, tail := 0.22) -> K:
	var r := c.root(from, seconds + 0.02, "Bolt", from - (to - from))
	if not r:
		return null
	var path := r.to_local(to)
	var pose := Vector3(-0.3, 0, 0) if bool(o.get("face", false)) else A.along(path, float(o.get("roll", 0.0)))
	var body := r.add(mesh, K.SOLID, PAINT, Vector3.ZERO, Vector3.ONE * size, pose, 0.0, seconds + 0.02, {"travel": path, "tw": Vector2(0, seconds), "fin": 0.001, "fout": 0.02, "priority": 2}.merged(o, true))
	if not A.essential(r, body):
		return null
	var t := c.root(from, seconds + tail + 0.1, "Trail", from - (to - from))
	if t:
		trail(t, Vector3.ZERO, path, width, tones[0], tones[1], 0.0, seconds, tail)
	return r


## Yaw so a print's top points away from the camera (it reads upright on screen).
static func upright(r: K) -> float:
	return A.S.face_camera(r) if r else 0.0
