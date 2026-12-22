extends RefCounted
## Painted toon shapes for the class skills' own art (combat/skill_art/<skill id>.gd): the Warrior's,
## Archer's and Mage's kits (_warrior_kit.gd, _archer_kit.gd, _mage_kit.gd) are written with it.
## Cosmetic ONLY. A shape is a stack of flat colours in one cached mesh (dark ink first, the light
## last) drawn by shaders/skill_paint.gdshader: it covers what is behind it, so it reads on sunlit
## grass where additive light vanishes, and at night as well. Solid things (swords, shields, ice, rock)
## are Parts of the melee kit baked for god_solid. Everything stands on the sky kit's roots
## (_sky.gd: Cast, GodRangedKit): one clock a root, one draw and one VfxBudget decoration a piece or
## swarm, gone with the caster. Colours are written as seen (sRGB); the bakers convert them.
const A := preload("res://combat/skill_art/_sky.gd")
const K := A.K
const MK := preload("res://combat/god_art/_kit_melee.gd")
const PAINT := preload("res://shaders/skill_paint.gdshader")
const BITS := MK.BITS
const FLAT := Vector3(-PI / 2, 0, 0)
static var _meshes := {}
## Where the last thrown body left from: a hit that carries on its line reads it (cosmetic only).
static var thrown_from := Vector3.ZERO


## The game's sunny grade deepens colours: a little less than the full sRGB curve keeps them as picked.
static func lin(c: Color) -> Color:
	return Color(pow(c.r, 1.6), pow(c.g, 1.6), pow(c.b, 1.6), c.a)


static func al(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


## The cached mesh of [param key], built by [param make] the first time.
static func keep(key: String, make: Callable) -> Mesh:
	if not _meshes.has(key):
		_meshes[key] = make.call()
	return _meshes[key]


# ---------------------------------------------------------------------------
# The brush: flat colours in layers
# ---------------------------------------------------------------------------
class Ink:
	var st := SurfaceTool.new()
	## Where the drawing plane (x right, y up, z towards the viewer) lies.
	var xf := Transform3D.IDENTITY
	## Later layers cover earlier ones by their order in the mesh (the shader writes no depth).
	var z := 0.0

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func v(p: Vector3, c: Color, u := 0.0, h := 0.0) -> void:
		st.set_color(c)
		st.set_uv(Vector2(u, h))
		st.add_vertex(xf * p)

	func p2(p: Vector2, c: Color, u := 0.0) -> void:
		v(Vector3(p.x, p.y, z), c, u, maxf(p.y, 0.0))

	func fill(poly: PackedVector2Array, c: Color) -> void:
		var tris := Geometry2D.triangulate_polygon(poly)
		for i in tris:
			p2(poly[i], c)

	## [param poly] under a dark outline [param w] wide.
	func inked(poly: PackedVector2Array, ink: Color, w: float, c: Color) -> void:
		fill(fat(poly, w), ink)
		fill(poly, c)

	## A crown of [param n] curved tufts of fur or fire round [param at], from radius r0 to about r1.
	func mane(at: Vector2, n: int, r0: float, r1: float, c: Color, curl := 0.25, turn := 0.0, wild := 0.25) -> void:
		var body := ellipse(at, Vector2.ONE * r0, 24)
		for i in n:
			var a := TAU * (float(i) + 0.5) / float(n) + turn
			var way := 1.0 if sin(a) >= 0.0 else -1.0
			var tip := r1 * (1.0 - wild * fposmod(float(i) * 0.618 + turn, 1.0))
			var half := PI / float(n) * 1.35
			var l := PackedVector3Array()
			var m := PackedVector3Array()
			for q in 7:
				var t := float(q) / 6.0
				var mid := a + way * curl * t * t
				var hw := half * (1.0 - 0.35 * t - 0.65 * t * t * t)
				var rr := lerpf(r0 * 0.8, tip, t)
				l.append(Vector3(at.x + sin(mid - hw) * rr, at.y + cos(mid - hw) * rr, z))
				m.append(Vector3(at.x + sin(mid + hw) * rr, at.y + cos(mid + hw) * rr, z))
			band(l, m, c, c, 0.0, 0.0)
		fill(body, c)

	func dot(at: Vector2, r: Vector2, c: Color, n := 18) -> void:
		fill(ellipse(at, r, n), c)

	## A band between two lines of points; UV.x runs along it from [param u0] to [param u1].
	func band(a: PackedVector3Array, b: PackedVector3Array, ca: Color, cb: Color, u0 := 0.0, u1 := 1.0) -> void:
		var n := mini(a.size(), b.size())
		for i in n - 1:
			var ua := lerpf(u0, u1, float(i) / float(n - 1))
			var ub := lerpf(u0, u1, float(i + 1) / float(n - 1))
			v(a[i], ca, ua, a[i].y)
			v(b[i], cb, ua, b[i].y)
			v(b[i + 1], cb, ub, b[i + 1].y)
			v(a[i], ca, ua, a[i].y)
			v(b[i + 1], cb, ub, b[i + 1].y)
			v(a[i + 1], ca, ub, a[i + 1].y)

	## A tapering brush stroke through [param pts] (in the plane), widest at [param belly].
	func stroke(pts: PackedVector2Array, w: float, c: Color, belly := 0.4, blunt := 0.0) -> void:
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		var n := pts.size()
		for i in n:
			var t := float(i) / float(n - 1)
			var dir := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var side := Vector2(-dir.y, dir.x)
			var k := (t / belly if t < belly else (1.0 - t) / (1.0 - belly))
			var hw := w * 0.5 * maxf(blunt, sin(clampf(k, 0.0, 1.0) * PI * 0.5))
			a.append(Vector3(pts[i].x + side.x * hw, pts[i].y + side.y * hw, z))
			b.append(Vector3(pts[i].x - side.x * hw, pts[i].y - side.y * hw, z))
		band(a, b, c, c)

	func done() -> ArrayMesh:
		return st.commit()

	static func ellipse(at: Vector2, r: Vector2, n := 18) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in n:
			var a := TAU * float(i) / float(n)
			out.append(at + Vector2(cos(a) * r.x, sin(a) * r.y))
		return out

	static func fat(poly: PackedVector2Array, w: float) -> PackedVector2Array:
		var grown := Geometry2D.offset_polygon(poly, w, Geometry2D.JOIN_MITER)
		var best := poly
		var most := 0.0
		for g in grown:
			var box := Rect2(g[0], Vector2.ZERO)
			for p in g:
				box = box.expand(p)
			if box.get_area() > most and not Geometry2D.is_polygon_clockwise(g):
				most = box.get_area()
				best = g
		return best


static func fat(poly: PackedVector2Array, w: float) -> PackedVector2Array:
	return Ink.fat(poly, w)


static func pts(list: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, list.size(), 2):
		out.append(Vector2(float(list[i]), float(list[i + 1])))
	return out


## [param half] (its right side, bottom to top) and its mirror image as one outline.
static func mirror(half: Array) -> PackedVector2Array:
	var right := pts(half)
	var out := right.duplicate()
	for i in range(right.size() - 1, -1, -1):
		if absf(right[i].x) > 0.001:
			out.append(Vector2(-right[i].x, right[i].y))
	return out


static func moved(poly: PackedVector2Array, at: Vector2, size := 1.0, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(at + p.rotated(turn) * size)
	return out


## A star outline of [param n] points between radius r0 and r1; [param wild] jitters them.
static func star(n: int, r0: float, r1: float, wild := 0.0, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n * 2:
		var a := PI * float(i) / float(n) + turn
		var j := K.rand(float(i) * 1.37 + float(n))
		var r := (r1 * (1.0 - wild * j) if i % 2 == 0 else r0 * (1.0 + wild * 0.4 * (j - 0.5)))
		out.append(Vector2(sin(a), cos(a)) * r)
	out.reverse()
	return out


# ---------------------------------------------------------------------------
# Shapes. [param c]: a palette, dark to light: [ink, deep, body, light, core]
# ---------------------------------------------------------------------------
static func _key(name: String, c: Array, extra := "") -> String:
	return "%s|%s|%s" % [name, extra, str(c.hash())]


## A blade crescent round +Y in the ground plane: radius [param r], from angle a0 to a1 (0 is +Z,
## PI/2 is +X), [param w] thick at its belly near the head. [param torn]: tongues of light trail off
## its inner edge. Draw it on with sweep / tail; stand it up with the layer's angles.
static func crescent(c: Array, r := 1.0, a0 := -1.3, a1 := 1.3, w := 0.35, torn := 0.0, rise := 0.0) -> Mesh:
	return keep(_key("cres", c, "%.2f %.2f %.2f %.2f %.2f %.2f" % [r, a0, a1, w, torn, rise]), func() -> Mesh:
		var k := Ink.new()
		var n := 44
		var line := func(share: float, out: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in n + 1:
				var t := float(i) / float(n)
				var belly := pow(sin(pow(t, 1.35) * PI), 0.8)
				var tooth := 1.0
				if torn > 0.0 and share > 0.3:
					var f := fposmod(t * 7.0, 1.0)
					tooth = 1.0 + torn * share * (f if int(t * 7.0) % 2 == 0 else f * 0.55)
				var a := lerpf(a0, a1, t)
				var rr := r + out * (0.35 + 0.65 * belly) - w * belly * share * tooth
				arr.append(Vector3(sin(a) * rr, rise * (t - 0.5) + 0.12 * w * share, cos(a) * rr))
			return arr
		var rim := w * 0.055
		for layer in [[rim, 1.12, c[0]], [0.0, 1.0, c[1]], [0.0, 0.74, c[2]], [-rim * 0.2, 0.42, c[3]], [-rim * 0.4, 0.17, c[4]]]:
			k.band(line.call(0.0, layer[0]), line.call(layer[1], 0.0), layer[2], layer[2])
		return k.done())


## A flying crescent in the XY plane, its bow at the origin and leading along +Y, 2 across.
static func wave(c: Array, w := 0.5, open := 1.25) -> Mesh:
	return keep(_key("wave", c, "%.2f %.2f" % [w, open]), func() -> Mesh:
		var k := Ink.new()
		# Leant on two planes, so it reads from behind as well as from above.
		for lean in [0.62, -0.62]:
			k.xf = Transform3D(Basis(Vector3.UP, PI * 0.5 + lean), Vector3.ZERO)
			for layer in [[0.05, 1.1, c[0]], [0.0, 1.0, c[1]], [0.0, 0.76, c[2]], [-0.015, 0.42, c[3]], [-0.03, 0.16, c[4]]]:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for i in 31:
					var t := float(i) / 30.0
					var ang := lerpf(-open, open, t)
					var belly := pow(sin(t * PI), 0.8)
					var r0 := 1.0 + float(layer[0]) * (0.3 + 0.7 * belly)
					var r1 := 1.0 - w * belly * float(layer[1])
					a.append(Vector3(sin(ang) * r0, cos(ang) * r0 - 1.0, 0))
					b.append(Vector3(sin(ang) * r1, cos(ang) * r1 - 1.0 , 0))
				k.band(a, b, layer[2], layer[2], 0.0, 0.0)
		return k.done())


## A gash in the air, 2 long and gently bowed, in the XY plane: the mark a cut leaves on a foe (turned to
## the camera and to its own angle with face 2 and turn).
static func gash(c: Array, w := 0.3, bow := 0.3) -> Mesh:
	return keep(_key("gash", c, "%.2f %.2f" % [w, bow]), func() -> Mesh:
		var k := Ink.new()
		for layer in [[1.0, 0.045, c[0]], [1.0, 0.0, c[1]], [0.76, 0.0, c[2]], [0.46, 0.0, c[3]], [0.2, 0.0, c[4]]]:
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			for i in 29:
				var t := float(i) / 28.0
				var x := lerpf(-1.0, 1.0, t) * (1.0 + float(layer[1]) * 0.9)
				var y := bow * (1.0 - x * x)
				var belly := pow(sin(pow(t, 1.3) * PI), 1.1) * w * 0.5 * float(layer[0]) + float(layer[1]) * sin(t * PI)
				a.append(Vector3(x, y + belly * 0.7, k.z))
				b.append(Vector3(x, y - belly * 1.3, k.z))
			k.band(a, b, layer[2], layer[2])
		return k.done())


## A pair of spread wings in the XY plane, shoulders at the origin, about 1.2 to each side.
static func wings(c: Array, n := 7) -> Mesh:
	return keep(_key("wings", c, str(n)), func() -> Mesh:
		var k := Ink.new()
		var quill := pts([0.0, 0.0, 0.1, 0.2, 0.13, 0.55, 0.08, 0.85, 0.0, 1.0, -0.07, 0.8, -0.09, 0.45, -0.06, 0.15])
		for row in [[n, 1.12, 0.0, c[2], c[3]], [n - 1, 0.68, 0.06, c[3], c[4]], [n - 2, 0.38, 0.1, c[2], c[3]]]:
			for s in [-1.0, 1.0]:
				for i in int(row[0]):
					var t := float(i) / float(int(row[0]) - 1)
					var ang := lerpf(2.25, 0.62, t)
					var foot := Vector2(s * (0.08 + 0.34 * t), 0.02 + 0.36 * t)
					var long := float(row[1]) * lerpf(0.55, 1.0, sin(t * PI * 0.62))
					var shape := moved(quill, foot, long, -s * ang)
					k.fill(fat(shape, 0.022), c[0])
					k.fill(shape, row[3])
					k.fill(moved(quill, foot + Vector2(s * sin(ang), cos(ang)) * long * 0.08, long * 0.74, -s * ang), row[4])
		return k.done())


## A tongue of toon fire standing on the origin, 1 high.
static func flame(c: Array) -> Mesh:
	return keep(_key("flame", c), func() -> Mesh:
		var k := Ink.new()
		var shape := pts([0.0, 0.0, 0.24, 0.03, 0.38, 0.18, 0.36, 0.36, 0.27, 0.5, 0.33, 0.66, 0.17, 0.58, 0.13, 0.76, 0.04, 1.0, -0.06, 0.82, -0.2, 0.7, -0.22, 0.52, -0.38, 0.6, -0.34, 0.4, -0.4, 0.2, -0.26, 0.04])
		k.inked(shape, c[0], 0.045, c[1])
		k.fill(moved(shape, Vector2(0.0, 0.03), 0.78), c[2])
		k.fill(moved(shape, Vector2(0.01, 0.05), 0.54), c[3])
		k.fill(moved(shape, Vector2(0.01, 0.07), 0.3), c[4])
		return k.done())


## A comic hit star of radius 1, [param n] uneven rays.
static func hit_star(c: Array, n := 9) -> Mesh:
	return keep(_key("star", c, str(n)), func() -> Mesh:
		var k := Ink.new()
		k.fill(star(n, 0.46, 1.0, 0.32), c[0])
		k.fill(star(n, 0.42, 0.91, 0.32), c[2])
		k.fill(star(n, 0.32, 0.66, 0.32), c[3])
		k.fill(star(n, 0.2, 0.42, 0.3), c[4])
		return k.done())


## A slim four-point glint of radius 1.
static func glint(c: Array) -> Mesh:
	return keep(_key("glint", c), func() -> Mesh:
		var k := Ink.new()
		k.fill(star(4, 0.16, 1.0), al(c[3], 0.9))
		k.fill(star(4, 0.1, 0.72), c[4])
		return k.done())


## A five-point stun star, inked.
static func star5(c: Array) -> Mesh:
	return keep(_key("star5", c), func() -> Mesh:
		var k := Ink.new()
		k.fill(star(5, 0.5, 1.0), c[0])
		k.fill(star(5, 0.38, 0.8), c[3])
		k.fill(moved(star(5, 0.2, 0.42), Vector2(-0.05, 0.08)), c[4])
		return k.done())


## A thrown splinter of light: a long drop, its point ahead (+Y).
static func spark(c: Array) -> Mesh:
	return keep(_key("spark", c), func() -> Mesh:
		var k := Ink.new()
		var drop := pts([0.0, -1.0, 0.13, 0.1, 0.1, 0.36, 0.0, 0.6, -0.1, 0.36, -0.13, 0.1])
		k.inked(drop, c[0], 0.045, c[2])
		k.fill(moved(drop, Vector2(0, 0.08), 0.6), c[4])
		return k.done())


## A feather (or a leaf with [param leaf]), its tip up, 1 long.
static func feather(c: Array, leaf := false) -> Mesh:
	return keep(_key("feather", c, str(leaf)), func() -> Mesh:
		var k := Ink.new()
		var shape := pts([0.0, -0.5, 0.05, -0.3, 0.2, -0.12, 0.22, 0.12, 0.14, 0.32, 0.0, 0.52, -0.13, 0.3, -0.18, 0.18, -0.1, 0.12, -0.2, 0.0, -0.17, -0.14, -0.05, -0.3]) if not leaf else \
			pts([0.0, -0.5, 0.07, -0.34, 0.24, -0.16, 0.27, 0.06, 0.16, 0.3, 0.0, 0.52, -0.16, 0.3, -0.27, 0.06, -0.24, -0.16, -0.07, -0.34])
		k.inked(shape, c[0], 0.035, c[2])
		k.fill(pts([0.0, -0.42, 0.18, -0.08, 0.19, 0.12, 0.11, 0.3, 0.0, 0.48]), c[3])
		k.stroke(pts([0.0, -0.62, 0.01, -0.2, 0.0, 0.42]), 0.05, c[4], 0.3)
		return k.done())


## A puff of cartoon dust: round lobes, inked, lit from above.
static func puff(c: Array) -> Mesh:
	return keep(_key("puff", c), func() -> Mesh:
		var k := Ink.new()
		var lobes := [[-0.42, -0.08, 0.36], [0.4, -0.12, 0.38], [0.02, 0.2, 0.5], [-0.12, -0.28, 0.36], [0.2, -0.3, 0.3]]
		for l in lobes:
			k.dot(Vector2(l[0], l[1]), Vector2.ONE * (float(l[2]) + 0.07), c[0], 14)
		for l in lobes:
			k.dot(Vector2(l[0], l[1]), Vector2.ONE * float(l[2]), c[2], 14)
		for l in lobes:
			k.dot(Vector2(float(l[0]) - 0.03, float(l[1]) + 0.09), Vector2.ONE * float(l[2]) * 0.7, c[3], 14)
		return k.done())


## A bolt of lightning standing on the origin, 1 high, inked; [param seed_value] picks its bends.
static func bolt(c: Array, seed_value := 0, forks := 2) -> Mesh:
	return keep(_key("bolt", c, "%d %d" % [seed_value, forks]), func() -> Mesh:
		var k := Ink.new()
		var line := PackedVector2Array()
		var n := 8
		for i in n + 1:
			var t := float(i) / float(n)
			var side := (1.0 if i % 2 == 0 else -1.0) * (0.035 + 0.06 * K.rand(float(i * 3 + seed_value) + 0.4))
			line.append(Vector2(0.0 if i == 0 else side, t))
		var arms := [[line, 1.0]]
		for f in forks:
			var from := line[2 + f * 2]
			var way := 1.0 if (f + seed_value) % 2 == 0 else -1.0
			arms.append([PackedVector2Array([from, from + Vector2(way * 0.1, -0.05), from + Vector2(way * 0.12, -0.14), from + Vector2(way * 0.2, -0.2)]), 0.5])
		for layer in [[0.15, c[0]], [0.105, c[1]], [0.075, c[2]], [0.035, c[4]]]:
			for arm in arms:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				var path: PackedVector2Array = arm[0]
				for i in path.size():
					var t := float(i) / float(path.size() - 1)
					var hw := float(layer[0]) * 0.5 * float(arm[1]) * (0.35 + 0.65 * t if arm[1] == 1.0 else 1.0 - t * 0.9)
					var lean := Vector2(1.0, 0.35 if i % 2 == 0 else -0.35) if arm[1] == 1.0 else Vector2(0.5, 1.0).normalized()
					a.append(Vector3(path[i].x + lean.x * hw, path[i].y + lean.y * hw, k.z))
					b.append(Vector3(path[i].x - lean.x * hw, path[i].y - lean.y * hw, k.z))
				k.band(a, b, layer[1], layer[1], 1.0, 0.0)
		return k.done())


## A ground ring in the XZ plane, radius 1: an inked band [param w] wide; [param spikes] points stand
## out of it (a mane, thorns, a sun), [param curl] bends them round. UV.x runs round it.
static func ring(c: Array, w := 0.1, spikes := 0, long := 0.2, curl := 0.0, inner := true, wash := 0.0) -> Mesh:
	return keep(_key("ring", c, "%.3f %d %.2f %.2f %s %.2f" % [w, spikes, long, curl, inner, wash]), func() -> Mesh:
		var k := Ink.new()
		var n := maxi(56, spikes * 4)
		var circle := func(r: float, y: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in n + 1:
				var a := TAU * float(i) / float(n)
				arr.append(Vector3(sin(a) * r, y, cos(a) * r))
			return arr
		var out := 1.0 - (long if spikes > 0 else 0.0)
		if wash > 0.0:
			k.band(circle.call(out - w, 0.0), circle.call(out * 0.45, 0.0), al(c[2], wash), al(c[2], 0.0))
		for layer in [[0.014, c[0], 1.0], [0.0, c[2], 0.94], [-w * 0.18, c[3], 0.6]]:
			var g: float = layer[0]
			if spikes > 0:
				for i in spikes:
					var a := TAU * (float(i) + 0.5) / float(spikes)
					var half := PI / float(spikes) * (1.02 if g > 0.0 else (0.86 if g == 0.0 else 0.4))
					var tall := (long * (1.0 if i % 2 == 0 else 0.62)) * float(layer[2]) + g * 0.8
					var u := (float(i) + 0.5) / float(spikes)
					var l := PackedVector3Array()
					var m := PackedVector3Array()
					for q in 6:
						var t := float(q) / 5.0
						var mid := a + curl * t * t
						var hw := half * (1.0 - t * t * 0.55 - t * 0.45)
						var rr := out - w * 0.5 + (tall + w * 0.5) * t
						l.append(Vector3(sin(mid - hw) * rr, 0.002, cos(mid - hw) * rr))
						m.append(Vector3(sin(mid + hw) * rr, 0.002, cos(mid + hw) * rr))
					k.band(l, m, layer[1], layer[1], u, u)
			k.band(circle.call(out + g, 0.0), circle.call(out - w - g, 0.0), layer[1], layer[1])
		k.band(circle.call(out - w * 0.22, 0.0), circle.call(out - w * 0.45, 0.0), c[4], c[4])
		if inner:
			k.band(circle.call(out - w * 1.9, 0.0), circle.call(out - w * 2.25, 0.0), c[2], c[2])
		return k.done())


## The mark of an area on the ground: its outer edge at exactly radius 1, [param teeth] pointing in from it
## (arrowheads with [param arrows], else fangs), the middle left clear.
static func zone(c: Array, teeth := 24, arrows := false) -> Mesh:
	return keep(_key("zone", c, "%d %s" % [teeth, arrows]), func() -> Mesh:
		var k := Ink.new()
		k.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
		var circle := func(r: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in 73:
				arr.append(Vector3(sin(TAU * float(i) / 72.0) * r, cos(TAU * float(i) / 72.0) * r, 0.0))
			return arr
		k.band(circle.call(0.965), circle.call(0.55), al(c[2], 0.3), al(c[2], 0.0))
		for layer in [[1.0, c[0]], [0.62, c[2]]]:
			var g: float = layer[0]
			k.band(circle.call(1.0 - 0.012 * (1.0 - g)), circle.call(0.965 - 0.012 * g), layer[1], layer[1])
			k.band(circle.call(0.8 + 0.008 * g), circle.call(0.8 - 0.008 * g), layer[1], layer[1])
			for i in teeth:
				var a := TAU * float(i) / float(teeth)
				var tooth := pts([-0.6, 0.0, 0.0, -1.0, 0.6, 0.0, 0.0, -0.42]) if arrows else pts([-0.42, 0.0, 0.0, -1.0, 0.42, 0.0])
				# Shrunk on its own middle, so the ink shows all round.
				var small := PackedVector2Array()
				for q in tooth:
					small.append(Vector2(q.x * g, (q.y + 0.4) * g - 0.4))
				if Geometry2D.is_polygon_clockwise(small):
					small.reverse()
				k.fill(moved(small, Vector2(sin(a), cos(a)) * 0.935, 0.1, -a), layer[1])
		k.band(circle.call(0.988), circle.call(0.978), c[4], c[4])
		return k.done())


## A soft round shade lying on the ground (radius 1), to seat a set piece on bright grass.
static func shade(c: Color, a := 0.5) -> Mesh:
	return keep("shade|%s|%.2f" % [c.to_html(), a], func() -> Mesh:
		var k := Ink.new()
		var n := 32
		for i in n:
			var a0 := TAU * float(i) / float(n)
			var a1 := TAU * float(i + 1) / float(n)
			var p0 := Vector3(sin(a0), 0, cos(a0))
			var p1 := Vector3(sin(a1), 0, cos(a1))
			for q in [[Vector3.ZERO, a], [p0 * 0.6, a * 0.8], [p1 * 0.6, a * 0.8], [p0 * 0.6, a * 0.8], [p0, 0.0], [p1, 0.0], [p0 * 0.6, a * 0.8], [p1, 0.0], [p1 * 0.6, a * 0.8]]:
				k.v(q[0], al(c, q[1]))
		return k.done())


## Fissures split open on the ground (radius 1): dark clefts with a hot heart.
static func cracks(c: Array, rays := 7, seed_value := 3, w := 0.1) -> Mesh:
	return keep(_key("cracks", c, "%d %d %.2f" % [rays, seed_value, w]), func() -> Mesh:
		var k := Ink.new()
		var arms := []
		for i in rays:
			var a := TAU * (float(i) + 0.35 * K.rand(float(i + seed_value))) / float(rays)
			var reach := 0.7 + 0.3 * K.rand(float(i) * 2.3 + float(seed_value))
			var line := PackedVector2Array()
			for s in 7:
				var t := float(s) / 6.0
				var bend := (0.16 if s % 2 == 0 else -0.16) * K.rand(float(s * 5 + i * 11 + seed_value)) if s > 0 else 0.0
				line.append(Vector2(sin(a + bend / (0.4 + t)), cos(a + bend / (0.4 + t))) * reach * t)
			arms.append([line, 1.0])
			var from := line[3]
			var side := a + (0.6 if i % 2 == 0 else -0.6)
			arms.append([PackedVector2Array([from, from + Vector2(sin(side), cos(side)) * reach * 0.16, from + Vector2(sin(side * 1.0 + 0.2), cos(side + 0.2)) * reach * 0.34]), 0.6])
		for layer in [[1.0, c[0]], [0.55, c[2]], [0.24, c[4]]]:
			for arm in arms:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				var path: PackedVector2Array = arm[0]
				for i in path.size():
					var t := float(i) / float(path.size() - 1)
					var dir := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
					var hw := w * 0.5 * float(layer[0]) * float(arm[1]) * (1.0 - t * 0.95)
					a.append(Vector3(path[i].x - dir.y * hw, 0.0, path[i].y + dir.x * hw))
					b.append(Vector3(path[i].x + dir.y * hw, 0.0, path[i].y - dir.x * hw))
				k.band(a, b, layer[1], layer[1])
		return k.done())


## A long tapering ribbon along +Y from 0 to 1 ([param w] wide), on two crossed planes: a trail.
static func trail(c: Array, w := 0.3, planes := 2) -> Mesh:
	return keep(_key("trail", c, "%.2f %d" % [w, planes]), func() -> Mesh:
		var k := Ink.new()
		for plane in planes:
			k.xf = Transform3D(Basis(Vector3.UP, PI * float(plane) / float(planes)), Vector3.ZERO)
			for layer in [[1.0, al(c[1], 0.75)], [0.62, al(c[2], 0.9)], [0.26, c[4]]]:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for i in 13:
					var t := float(i) / 12.0
					var hw := w * 0.5 * float(layer[0]) * pow(t, 0.7) * (1.0 if t < 0.92 else 1.0 - (t - 0.92) * 9.0)
					a.append(Vector3(hw, t, 0))
					b.append(Vector3(-hw, t, 0))
				k.band(a, b, layer[1], layer[1])
		return k.done())


## [param turns] of ribbon winding up round +Y, radius r0 at the foot to r1 at height 1.
static func coil(c: Array, r0 := 1.0, r1 := 1.0, turns := 1.5, w := 0.14, strands := 2) -> Mesh:
	return keep(_key("coil", c, "%.2f %.2f %.2f %.2f %d" % [r0, r1, turns, w, strands]), func() -> Mesh:
		var k := Ink.new()
		for s in strands:
			for layer in [[1.0, c[0], 0.0], [0.8, c[2], 0.0], [0.42, c[3], 0.12], [0.16, c[4], 0.2]]:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				var n := int(28.0 * turns)
				for i in n + 1:
					var t := float(i) / float(n)
					var ang := TAU * (t * turns + float(s) / float(strands))
					var r := lerpf(r0, r1, t)
					var hw := w * 0.5 * float(layer[0]) * pow(sin(clampf(t * 0.94 + 0.03, 0.0, 1.0) * PI), 0.6)
					var mid := t + float(layer[2]) * w
					a.append(Vector3(sin(ang) * (r + hw * 0.5), mid - hw, cos(ang) * (r + hw * 0.5)))
					b.append(Vector3(sin(ang) * (r - hw * 0.1), mid + hw, cos(ang) * (r - hw * 0.1)))
				k.band(a, b, layer[1], layer[1])
		return k.done())


# ---------------------------------------------------------------------------
# Solid pieces
# ---------------------------------------------------------------------------
## A melee-kit Part (written in seen colours) baked for god_solid.
static func solid(key: String, make: Callable, xf := Transform3D.IDENTITY) -> Mesh:
	return keep("solid|" + key, func() -> Mesh:
		var parts: Variant = make.call()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in (parts if parts is Array else [[parts, Transform3D.IDENTITY]]):
			var part: MK.Part = item[0]
			var at: Transform3D = xf * (item[1] as Transform3D)
			for i in range(0, part.v.size(), 3):
				var a := at * part.v[i]
				var b := at * part.v[i + 1]
				var d := at * part.v[i + 2]
				var n := (b - a).cross(d - a)
				n = n.normalized() if n.length_squared() > 0.0000001 else Vector3.UP
				for j in 3:
					var col := lin(part.c[i + j])
					st.set_color(Color(col.r, col.g, col.b, 1.0))
					st.set_uv(Vector2(part.g[i + j], 1.0))
					st.set_uv2(Vector2.ZERO)
					st.set_normal(n)
					st.add_vertex([a, b, d][j])
		return st.commit())


## A burst of thrown matter (rock, shard, ember, feather ...) in one mesh, colours as seen.
static func debris(key: String, shape: String, count: int, r0: float, r1: float, out: float, up: float, colors: Array, piece: float, seed_value := 3) -> Mesh:
	return keep("debris|" + key, func() -> Mesh:
		return MK.burst("paint_" + key, shape, count, r0, r1, out, up, colors.map(func(c: Color) -> Color: return lin(c)), piece, 0.05, seed_value))


# ---------------------------------------------------------------------------
# Placing them on a root (all in root space)
# ---------------------------------------------------------------------------
## One painted piece. params: the shader's; o: GodRangedKit.add's options.
static func card(r: K, mesh: Mesh, at: Vector3, size: Variant, start: float, seconds: float, params := {}, o := {}, angles := Vector3.ZERO) -> MeshInstance3D:
	if not r:
		return null
	var s: Vector3 = size if size is Vector3 else Vector3.ONE * float(size)
	return r.add(mesh, PAINT, params, at, s, angles, start, seconds, {"fin": 0.01, "fout": minf(0.18, seconds * 0.35)}.merged(o, true))


## Many of one painted piece: [param xf] their places, [param data] their Color(delay, seed, size).
static func many(r: K, mesh: Mesh, xf: Array, data: Array, start: float, life: float, params := {}, o := {}) -> void:
	if not r or xf.is_empty():
		return
	var last := 0.0
	for d in data:
		last = maxf(last, (d as Color).r)
	r.swarm(mesh, PAINT, {"life": life}.merged(params, true), xf, data, start, life + last + 0.05, {"fin": 0.01, "fout": 0.02}.merged(o, true))


## A solid object with the toon light of the class kits. [param o].paint overrides its paint.
static func thing(r: K, mesh: Mesh, at: Vector3, size: Variant, angles: Vector3, start: float, seconds: float, paint := {}, o := {}) -> MeshInstance3D:
	if not r:
		return null
	var s: Vector3 = size if size is Vector3 else Vector3.ONE * float(size)
	return r.add(mesh, K.SOLID, SOLID_PAINT.merged(paint, true), at, s, angles, start, seconds, {"fin": 0.03, "fout": 0.2}.merged(o, true))


const SOLID_PAINT := {"whole": 1.0, "rim": 0.4, "glow": Color("fff0c8"), "shadow": Color("6e5c72")}


## A swarm of solid things: motion 1 falls along the piece's -Y onto its spot, 2 pops out of the ground.
static func things(r: K, mesh: Mesh, xf: Array, data: Array, start: float, seconds: float, paint := {}, o := {}) -> void:
	if r and not xf.is_empty():
		r.swarm(mesh, K.SOLID, SOLID_PAINT.merged(paint, true), xf, data, start, seconds, {"fin": 0.01, "fout": 0.12}.merged(o, true))


# ---------------------------------------------------------------------------
# The recurring beats
# ---------------------------------------------------------------------------
## A blow landing at [param at]: a comic star snapping open and splinters flying.
static func hit(r: K, at: Vector3, size: float, c: Array, start: float, n := 7, dir := Vector3.UP, spread := 1.0) -> void:
	if not r:
		return
	card(r, hit_star(c), at, size, start, 0.24, {"face": 2, "pop": 0.07, "shrink": 0.55, "roll": 0.8, "life": 0.24, "near": 0.6}, {"priority": 3, "fout": 0.03})
	sparks(r, at, size * 0.34, c, start, n, size * 6.5, dir, spread)


## The mark of one cut across [param at], [param size] long, turned [param turn] radians on the screen.
static func cut(r: K, at: Vector3, size: float, c: Array, turn: float, start: float, secs := 0.06, hold := 0.26, w := 0.34) -> void:
	card(r, gash(c, w), at, size * 0.5, start, secs + hold + 0.1, {"face": 2, "turn": turn, "sweep": secs, "tail": (hold + secs) / secs, "near": 1.0}, {"priority": 3, "fout": 0.08})


static func sparks(r: K, at: Vector3, size: float, c: Array, start: float, n: int, speed := 8.0, dir := Vector3.UP, spread := 1.0, life := 0.42, gravity := 7.0) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var s := float(i) * 2.31 + at.x + at.z * 1.7
		var a := TAU * (float(i) + 0.5 * K.rand(s)) / float(n)
		var out := (dir.normalized() * (1.15 - spread) + Vector3(sin(a), 0.15 + 0.7 * K.rand(s + 1.3), cos(a)) * spread).normalized()
		xf.append(K.card(at + out * size * 0.6, size * (0.65 + 0.7 * K.rand(s + 2.9)), out))
		data.append(Color(0.03 * K.rand(s + 4.0), K.rand(s + 5.0), 0, 0))
	many(r, spark(c), xf, data, start, life, {"face": 2, "align": true, "burst": speed, "gravity": gravity, "shrink": 0.6, "near": 0.6}, {"priority": 2})


## Splinters drawn in towards [param at]: power gathering.
static func gather(r: K, at: Vector3, radius: float, c: Array, start: float, seconds: float, n: int, size := 0.24) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	var life := seconds * 0.6
	for i in n:
		var s := float(i) * 1.91 + radius
		var a := TAU * (float(i) + 0.4 * K.rand(s)) / float(n)
		var out := Vector3(sin(a), 0.1 + 0.9 * K.rand(s + 2.2), cos(a)).normalized()
		xf.append(K.card(at + out * radius, size * (0.7 + 0.5 * K.rand(s + 1.0)), -out))
		data.append(Color((seconds - life) * K.rand(s + 6.0), K.rand(s + 3.0), 0, 0))
	many(r, spark(c), xf, data, start, life, {"face": 2, "align": true, "burst": radius / life * 1.35, "brake": 0.6, "pop": 0.05, "shrink": 0.4}, {"priority": 2})


## A ring running out over the ground to [param radius].
static func shock(r: K, at: Vector3, radius: float, c: Array, start: float, seconds := 0.4, w := 0.1, spikes := 0, long := 0.2, curl := 0.0) -> void:
	card(r, ring(c, w, spikes, long, curl, false), at + Vector3.UP * 0.08, radius, start, seconds, {}, {"grow": seconds * 0.7, "from": 0.15, "fout": seconds * 0.45, "priority": 0})


## Toon dust rolling out round [param at].
static func dust(r: K, at: Vector3, radius: float, n: int, c: Array, start: float, size := 0.5, life := 0.55, speed := 2.5) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var a := TAU * (float(i) + 0.5 * K.rand(float(i) + radius)) / float(n)
		var out := Vector3(sin(a), 0.12, cos(a)).normalized()
		xf.append(K.card(at + out * radius + Vector3.UP * size * 0.3, size * (0.7 + 0.6 * K.rand(float(i) * 3.7)), out))
		data.append(Color(0.05 * K.rand(float(i) * 1.7), K.rand(float(i) * 2.9), 0, 0))
	many(r, puff(c), xf, data, start, life, {"face": 2, "burst": speed, "pop": 0.1, "shrink": 0.55, "scatter": 0.35, "drift": Vector3(0, 0.35, 0)}, {"priority": -1})


## Tongues of fire standing on [param spots]; [param delays] in seconds.
static func fires(r: K, spots: Array, delays: Array, size: float, c: Array, start: float, life: float, wide := 1.0) -> void:
	if not r:
		return
	var xf := []
	var data := []
	for i in spots.size():
		var s := K.rand(float(i) * 2.7 + size)
		var k := size * (0.72 + 0.5 * s)
		xf.append(Transform3D(Basis.from_scale(Vector3(k * wide * (1.0 if i % 2 == 0 else -1.0), k, k)), spots[i]))
		data.append(Color(float(delays[i]) if i < delays.size() else 0.0, s, 0, 0))
	many(r, flame(c), xf, data, start, life, {"face": 1, "lick": 0.16, "pop": 0.12, "shrink": 0.45})


## [param n] places evenly round a circle.
static func circle(n: int, radius: float, y := 0.0, turn := 0.0, jitter := 0.0) -> Array:
	var out := []
	for i in n:
		var a := TAU * float(i) / float(n) + turn
		var rr := radius * (1.0 - jitter * K.rand(float(i) * 3.1 + radius))
		out.append(Vector3(sin(a) * rr, y, cos(a) * rr))
	return out


## Places round a hero that leave the side towards the camera open, so he is seen.
static func halo(r: K, n: int, radius: float, gap := 0.75) -> Array:
	var cam := r.toward_camera()
	var from := atan2(cam.x, cam.z) + gap
	var out := []
	for i in n:
		var a := from + (TAU - gap * 2.0) * float(i) / float(maxi(1, n - 1))
		out.append(Vector3(sin(a), 0, cos(a)) * radius)
	return out


## Stun stars circling over a foe's head.
static func daze(r: K, at: Vector3, c: Array, start: float, seconds := 0.7, n := 3, radius := 0.55) -> void:
	if not r:
		return
	for i in n:
		var a := TAU * float(i) / float(n)
		var node := card(r, star5(c), at + Vector3(sin(a), 0.12 * sin(a * 2.0), cos(a)) * radius, 0.2, start, seconds, {"face": 2, "pop": 0.1, "shrink": 0.2, "roll": 3.0, "life": seconds}, {"priority": 2})
		if node == null:
			return


## The living foes near [param at] as root-space ground spots.
static func foes(r: K, parent: Node, at: Vector3, radius: float, most: int) -> Array:
	var out := []
	if r:
		for spot in A.foes(parent, at, radius, most):
			out.append(r.to_local(spot if spot is Vector3 else (spot as Node3D).global_position))
	return out


## A thrown body and its trail for SkillTableau.flight: the essential body flies from the hand to the foe in
## [param seconds]; [param dress] (root, path, trail root) may add to it. Its point is +Y.
static func fly(c: A.Cast, mesh: Mesh, from: Vector3, to: Vector3, seconds: float, size: float, paint := {}, trail_c := [], trail_w := 0.4, o := {}, painted := false) -> Array:
	thrown_from = from
	var r := c.root(from, seconds + 0.02, "Flight", from - (to - from))
	if not r:
		return [null, null, Vector3.ZERO]
	var path := r.to_local(to)
	var angles := A.along(path)
	var opts := {"travel": path, "tw": Vector2(0, seconds), "fin": 0.01, "fout": 0.02, "priority": 2}.merged(o, true)
	var body := card(r, mesh, Vector3.ZERO, size, 0.0, seconds + 0.02, paint, opts, angles) if painted else thing(r, mesh, Vector3.ZERO, size, angles, 0.0, seconds + 0.02, paint, opts)
	if not A.essential(r, body):
		return [null, null, path]
	var t: K = null
	if not trail_c.is_empty():
		t = c.root(from, seconds + 0.35, "Trail", from - (to - from))
		if t:
			card(t, trail(trail_c, 1.0), Vector3.ZERO, Vector3(trail_w, path.length(), trail_w), 0.0, seconds + 0.3, {"sweep": seconds, "tail": 0.75}, {"fout": 0.1}, angles)
	return [r, t, path]


# ---------------------------------------------------------------------------
# Shared by the classes that throw and fire
# ---------------------------------------------------------------------------
## A head of toon fire flying point first: its nose at the origin, 1 of tail along -Y, on two planes.
static func comet(c: Array) -> Mesh:
	return keep(_key("comet", c), func() -> Mesh:
		var k := Ink.new()
		var shape := mirror([0.0, 0.16, 0.13, 0.12, 0.23, 0.0, 0.25, -0.14, 0.2, -0.34, 0.24, -0.52, 0.13, -0.48, 0.12, -0.72, 0.04, -0.66, 0.0, -1.0])
		for plane in 2:
			k.xf = Transform3D(Basis(Vector3.UP, PI * 0.5 * float(plane)), Vector3.ZERO)
			k.z = 0.0
			k.inked(shape, c[0], 0.03, c[1])
			k.fill(moved(shape, Vector2(0, 0.01), 0.8), c[2])
			k.fill(moved(shape, Vector2(0, 0.02), 0.56), c[3])
			k.fill(moved(shape, Vector2(0, 0.03), 0.32), c[4])
		return k.done())


## A bird seen from above, wings spread, its beak along +Y, about 2 across. [param plumes]: a phoenix's
## crest and long curling tail.
static func bird(c: Array, plumes := false) -> Mesh:
	return keep(_key("bird", c, str(plumes)), func() -> Mesh:
		var k := Ink.new()
		var quill := pts([0.0, 0.0, 0.07, 0.16, 0.1, 0.5, 0.07, 0.82, 0.0, 1.0, -0.06, 0.8, -0.07, 0.45, -0.05, 0.14])
		# Tail.
		if plumes:
			for s in [-1.0, 1.0, 0.0]:
				var line := PackedVector2Array()
				for i in 15:
					var t := float(i) / 14.0
					line.append(Vector2(s * (0.05 + 0.34 * sin(t * PI * 0.9) + 0.18 * t * t), -0.2 - 1.15 * t * (1.0 if s != 0.0 else 1.12)))
				k.stroke(line, 0.2, c[0], 0.75)
				k.stroke(line, 0.14, c[2], 0.75)
				k.stroke(line, 0.06, c[4], 0.75)
				k.dot(line[14] + Vector2(0, 0.03), Vector2(0.1, 0.12), c[0], 12)
				k.dot(line[14] + Vector2(0, 0.03), Vector2(0.075, 0.095), c[3], 12)
				k.dot(line[14] + Vector2(0, 0.03), Vector2(0.035, 0.05), c[1], 10)
		else:
			for i in 5:
				var a := PI + (float(i) - 2.0) * 0.2
				var q := moved(quill, Vector2(0, -0.2), 0.62, -a)
				k.fill(fat(q, 0.02), c[0])
				k.fill(q, c[2] if i % 2 == 0 else c[1])
				k.fill(moved(quill, Vector2(sin(a), cos(a)) * 0.06 + Vector2(0, -0.2), 0.4, -a), c[3])
		# Wings: long primaries fanned from the wrist, coverts over them, the leading arm on top.
		for s in [-1.0, 1.0]:
			for row in [[9, 0.78, c[1], c[2]], [8, 0.48, c[2], c[3]], [6, 0.26, c[3], c[4]]]:
				var n: int = row[0]
				for i in n:
					var t := float(i) / float(n - 1)
					var a := lerpf(3.0, 0.95, pow(t, 1.3))
					var foot := Vector2(s * lerpf(0.06, 0.56, minf(1.0, t * 1.15)), 0.06 + 0.24 * sin(minf(1.0, t * 1.15) * PI * 0.5))
					var long := float(row[1]) * lerpf(0.62, 1.0, t)
					var q := moved(quill, foot, long, -s * a)
					k.fill(fat(q, 0.018), c[0])
					k.fill(q, row[2])
					k.fill(moved(quill, foot + Vector2(s * sin(a), cos(a)) * long * 0.05, long * 0.72, -s * a), row[3])
			k.stroke(PackedVector2Array([Vector2(s * 0.04, 0.0), Vector2(s * 0.2, 0.17), Vector2(s * 0.4, 0.3), Vector2(s * 0.62, 0.33)]), 0.13, c[0], 0.5, 0.5)
			k.stroke(PackedVector2Array([Vector2(s * 0.05, 0.0), Vector2(s * 0.2, 0.17), Vector2(s * 0.4, 0.3), Vector2(s * 0.61, 0.33)]), 0.08, c[2], 0.5, 0.5)
		# Body, crest, head and beak.
		k.fill(Ink.ellipse(Vector2(0, 0.02), Vector2(0.17, 0.36)), c[0])
		k.fill(Ink.ellipse(Vector2(0, 0.02), Vector2(0.135, 0.325)), c[2])
		k.fill(Ink.ellipse(Vector2(0, 0.06), Vector2(0.075, 0.24)), c[3])
		if plumes:
			for s in [-1.0, 0.0, 1.0]:
				var q := moved(quill, Vector2(-0.04, 0.55), 0.36, 0.55 + s * 0.42)
				k.fill(fat(q, 0.018), c[0])
				k.fill(q, c[3])
		# The head in profile, a hooked beak and one fierce eye.
		var neck := pts([-0.1, 0.24, 0.1, 0.24, 0.12, 0.4, 0.17, 0.5, 0.29, 0.5, 0.33, 0.42, 0.33, 0.55, 0.22, 0.64, 0.1, 0.69, -0.03, 0.68, -0.12, 0.6, -0.14, 0.46])
		k.fill(fat(neck, 0.03), c[0])
		k.fill(neck, c[3])
		k.fill(pts([0.12, 0.505, 0.29, 0.5, 0.325, 0.44, 0.325, 0.545, 0.21, 0.63, 0.13, 0.64]), Color("ffa81a") if not plumes else c[4])
		k.fill(pts([-0.02, 0.6, 0.13, 0.565, 0.13, 0.6, 0.0, 0.645]), c[0])
		k.dot(Vector2(0.055, 0.565), Vector2(0.036, 0.036), c[0], 10)
		k.dot(Vector2(0.062, 0.572), Vector2(0.014, 0.014), Color.WHITE, 8)
		return k.done())


## A great eye, 2 wide, on the XY plane.
static func eye(c: Array, iris: Array) -> Mesh:
	return keep(_key("eye", c, str(iris.hash())), func() -> Mesh:
		var k := Ink.new()
		for i in 9:
			var a := lerpf(-1.25, 1.25, float(i) / 8.0)
			var lash := moved(pts([-0.07, 0.0, 0.07, 0.0, 0.0, 0.42]), Vector2(sin(a) * 0.72, cos(a) * 0.34 + 0.08), 1.0 if i % 2 == 0 else 0.72, -a)
			k.fill(fat(lash, 0.025), c[0])
			k.fill(lash, c[2])
		var lid := pts([-1.0, 0.0, -0.62, -0.3, -0.2, -0.46, 0.2, -0.46, 0.62, -0.3, 1.0, 0.0, 0.62, 0.36, 0.22, 0.54, -0.22, 0.54, -0.62, 0.36])
		k.fill(fat(lid, 0.05), c[0])
		k.fill(lid, c[2])
		k.fill(moved(lid, Vector2(0, -0.01), 0.84), c[0])
		k.fill(moved(lid, Vector2(0, -0.01), 0.79), Color("fffdf0"))
		k.dot(Vector2(0, 0.02), Vector2(0.37, 0.39), iris[0], 24)
		k.dot(Vector2(0, 0.02), Vector2(0.33, 0.35), iris[1], 24)
		k.dot(Vector2(0, -0.03), Vector2(0.26, 0.26), iris[2], 24)
		k.dot(Vector2(0, -0.08), Vector2(0.18, 0.15), iris[3], 20)
		k.fill(pts([0.0, -0.31, 0.085, 0.02, 0.0, 0.35, -0.085, 0.02]), iris[0])
		k.dot(Vector2(-0.14, 0.17), Vector2(0.075, 0.075), Color.WHITE, 12)
		return k.done())


## A marksman's sight in the XY plane, radius 1.
static func reticle(c: Array) -> Mesh:
	return keep(_key("reticle", c), func() -> Mesh:
		var k := Ink.new()
		for layer in [[0.03, c[0]], [0.0, c[2]], [-0.03, c[4]]]:
			var g: float = layer[0]
			for q in 4:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for i in 11:
					var ang := PI * 0.5 * float(q) + lerpf(0.22, PI * 0.5 - 0.22, float(i) / 10.0) 
					a.append(Vector3(sin(ang) * (0.82 + g), cos(ang) * (0.82 + g), k.z))
					b.append(Vector3(sin(ang) * (0.7 - g), cos(ang) * (0.7 - g), k.z))
				k.band(a, b, layer[1], layer[1])
				var spike := moved(pts([-0.1 - g, 1.0 + g, 0.0, 0.42 - g * 2.0, 0.1 + g, 1.0 + g]), Vector2.ZERO, 1.0, PI * 0.5 * float(q))
				k.fill(spike, layer[1])
		return k.done())


## The solid arrow: tail at the origin, point at +Y 1; [param paints]: shaft, head, head's edge, vanes, vane tips.
static func arrow(key: String, paints: Array, wide := 1.0, barbs := false) -> Mesh:
	return solid("arrow_" + key, func() -> Variant:
		var p := MK.Part.new()
		p.ink(paints[0], 0.3)
		p.tube(Vector3(0, 0.06, 0), Vector3(0, 0.76, 0), 0.02 * wide, 0.02 * wide, 6)
		p.ink(paints[2], 0.4, 0.35)
		p.ball(Vector3(0, 0.71, 0), Vector3(0.04, 0.03, 0.04) * wide, 6, 3)
		for turn in 2:
			var part := MK.Part.new()
			for s in [-1.0, 1.0]:
				# The head: a broad blade, bevelled to its bright edge.
				for z in [-1.0, 1.0]:
					var ridge := Vector3(0, 0.78, 0.022 * z) * Vector3(1, 1, wide)
					var tip := Vector3(0, 1.0, 0)
					var out := Vector3(s * 0.095 * wide, 0.76, 0)
					var back := Vector3(s * 0.12 * wide, 0.69, 0) if barbs else Vector3(s * 0.06 * wide, 0.7, 0)
					part.ink(paints[1], 0.6)
					part.tri(ridge, tip, out)
					part.ink(paints[2], 0.6, 0.3)
					part.tri(ridge, out, back)
				# The vanes.
				part.ink(paints[3], 0.3)
				part.quad(Vector3(0, 0.05, 0), Vector3(s * 0.08 * wide, 0.0, 0), Vector3(s * 0.085 * wide, 0.17, 0), Vector3(0, 0.27, 0))
				part.ink(paints[4], 0.3, 0.2)
				part.quad(Vector3(s * 0.05 * wide, 0.018, 0), Vector3(s * 0.1 * wide, -0.02, 0), Vector3(s * 0.1 * wide, 0.16, 0), Vector3(s * 0.055 * wide, 0.21, 0))
			p.add(part, Transform3D(Basis(Vector3.UP, PI * 0.5 * float(turn)), Vector3.ZERO))
		return p)


## Things falling along [param dir] point first onto [param spots] (their point is +Y), each landing at
## [param land] + its delay, standing [param stay] s.
static func shower(r: K, mesh: Mesh, spots: Array, delays: Array, dir: Vector3, size: float, fall: float, land: float, stay: float, high := 9.0, paint := {}, sink := 0.12) -> void:
	if not r or spots.is_empty():
		return
	var xf := []
	var data := []
	var last := 0.0
	for i in spots.size():
		var s := size * (0.85 + 0.3 * K.rand(float(i) * 3.3 + 0.7))
		# god_solid's fall moves a piece in along its own -Y: the mesh is stood on its point.
		var t := K.falling(spots[i], dir, s, K.rand(float(i)) * TAU)
		data.append(Color(float(delays[i]), K.rand(float(i) * 1.9), 0, 0))
		last = maxf(last, float(delays[i]))
		xf.append(t)
	things(r, mesh, xf, data, land - fall, last + fall + stay + 0.1, {"motion": 1, "flight": fall, "travel": high / size, "hold": stay, "accelerate": 0.4}.merged(paint, true), {"fout": 0.05})


## The same body turned to stand on its point: tip a little under the origin, tail along +Y.
static func planted(key: String, mesh_of: Callable, sink := 0.1) -> Mesh:
	return solid(key, mesh_of, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 1.0 - sink, 0)))


## [param n] spots strewn evenly over a disc.
static func strewn(n: int, radius: float, salt := 0.0) -> Array:
	return A.spots(n, radius, salt)


## A cast's root at its origin, +Z towards the foe (or where the hero faces).
static func root(c: A.Cast, at: Vector3, target: Vector3, seconds: float, part: String, windup := 0.0) -> K:
	var to := target
	if A.flat(target - at).length_squared() < 0.04:
		var v := c.visual
		to = at + (v.global_basis.z if is_instance_valid(v) and v.is_inside_tree() else Vector3.BACK)
	return c.toward(at, to, seconds, part, windup)


## The player's hero has fallen: a hit of his that still lands shows its number alone.
static func fallen(parent: Node3D) -> bool:
	if not VfxBudget.for_hero() or not is_instance_valid(parent) or not parent.is_inside_tree():
		return false
	for item in parent.get_tree().get_nodes_in_group("hero"):
		if item.has_method("is_dead") and bool(item.call("is_dead")):
			return true
	return false


## A foe struck by an area skill: a small comic star on him.
static func struck(parent: Node3D, skill: Dictionary, at: Vector3, pal: Array, size := 0.8, n := 5) -> void:
	if fallen(parent):
		return
	var c := A.cast(parent, skill, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, 0.5, "Hit", at + Vector3.BACK)
	if r:
		hit(r, Vector3.ZERO, size, pal, 0.0, c.n(0, n - 2, n))


## Runs [param dress] (root, index) on a root at each creature the cast has just called.
static func gates(c: A.Cast, seconds: float, dress: Callable) -> void:
	(func() -> void:
		if not is_instance_valid(c.parent) or not c.parent.is_inside_tree():
			return
		if c.hero:
			VfxBudget.hero_begin()
		var found := 0
		for node in c.parent.get_tree().get_nodes_in_group("summons"):
			if found >= 3 or not node is Node3D or String(node.get("skill_id")) != c.id:
				continue
			if is_instance_valid(c.caster) and node.get("summoner") != c.caster:
				continue
			var spot := A.flat((node as Node3D).global_position)
			if is_instance_valid(c.caster) and A.flat(c.caster.global_position).distance_to(spot) > 6.0:
				continue
			var r := c.root(spot, seconds, "Gate%d" % found, spot + Vector3.FORWARD)
			if r:
				dress.call(r, found)
			found += 1
		if c.hero:
			VfxBudget.hero_end()).call_deferred()
