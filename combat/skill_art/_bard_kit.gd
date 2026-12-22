extends RefCounted
## The Bard's own forms (combat/skill_art, on the team kit _mystic.gd). One language for the
## whole song book: toon stickers cut from flat shapes with a dark plum edge (notes, beamed
## pairs, clefs, hearts, tears, shields, stars) and the instruments of a travelling band in
## lacquer and gold (lute, march drum, cymbals, trumpets, violin). Each skill is one
## instrument or one sign at full size; rose and gold, with one more colour per line
## (violet: discord, blue: sorrow and sleep, aqua: echoes and wards).
## Every mesh is built once per palette and cached by the god kit; nothing here adds nodes.
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const INK := Color("4a1038")
const INK_BLUE := Color("142458")
const INK_VIOLET := Color("2a0f55")
const ROSE := Color("ff4fa3")
const ROSE_HI := Color("ffc4e2")
const GOLD := Color("ffc02e")
const GOLD_HI := Color("fff0a8")
const GOLD_DK := Color("9a5a12")
const IVORY := Color("fff6e2")
const AQUA := Color("28c4ee")
const AQUA_HI := Color("c8f6ff")
const BLUE := Color("4a86ff")
const BLUE_HI := Color("c4dcff")
const VIOLET := Color("9a4dff")
const VIOLET_HI := Color("e2c8ff")
## Stickers keep their flat colour: hardly any rim, a tinted shade.
const FLAT := {"rim_color": Color("fff4ff"), "rim": 0.06, "shadow_tint": Color(0.92, 0.84, 0.96)}
const BODY := {"rim_color": Color("ffe8c8"), "rim": 0.3, "shadow_tint": Color(0.72, 0.55, 0.7)}



# ---------------------------------------------------------------------------
# Flat shapes (XY outlines, about 1 tall) and the sticker that inks them
# ---------------------------------------------------------------------------
static func ellipse(at: Vector2, rx: float, ry: float, tilt := 0.0, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		out.append(at + (Vector2(cos(TAU * i / n) * rx, sin(TAU * i / n) * ry)).rotated(tilt))
	return out


static func join(parts: Array) -> PackedVector2Array:
	var body: PackedVector2Array = parts[0]
	for i in range(1, parts.size()):
		var best := PackedVector2Array()
		for poly in Geometry2D.merge_polygons(body, parts[i]):
			if poly.size() > 2 and not Geometry2D.is_polygon_clockwise(poly) and poly.size() >= best.size():
				best = poly
		if best.size() > 2: body = best
	return body


static func shape(kind: String) -> PackedVector2Array:
	match kind:
		"note":
			return join([ellipse(Vector2(-0.12, 0.2), 0.32, 0.23, 0.35), PackedVector2Array([Vector2(0.06, 0.2), Vector2(0.19, 0.2), Vector2(0.19, 1.35), Vector2(0.06, 1.35)]),
				PackedVector2Array([Vector2(0.1, 1.42), Vector2(0.1, 0.98), Vector2(0.36, 0.86), Vector2(0.5, 0.66), Vector2(0.48, 0.44), Vector2(0.62, 0.62), Vector2(0.64, 0.86), Vector2(0.5, 1.08), Vector2(0.28, 1.24), Vector2(0.19, 1.42)])])
		"pair":
			return join([ellipse(Vector2(-0.52, 0.12), 0.3, 0.21, 0.35), PackedVector2Array([Vector2(-0.35, 0.1), Vector2(-0.23, 0.1), Vector2(-0.23, 1.1), Vector2(-0.35, 1.1)]),
				PackedVector2Array([Vector2(-0.35, 0.86), Vector2(0.6, 1.08), Vector2(0.6, 1.4), Vector2(-0.35, 1.18)]),
				PackedVector2Array([Vector2(0.48, 0.3), Vector2(0.6, 0.3), Vector2(0.6, 1.3), Vector2(0.48, 1.3)]), ellipse(Vector2(0.31, 0.32), 0.3, 0.21, 0.35)])
		"heart":
			var h := PackedVector2Array()
			for i in 28:
				var t := TAU * i / 28.0
				h.append(Vector2(-pow(sin(t), 3.0) * 0.8, (13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) * 0.05 + 0.1))
			return h
		"tear":
			var d := PackedVector2Array()
			for i in 22:
				var a := lerpf(-PI * 1.17, PI * 0.17, i / 21.0)
				d.append(Vector2(cos(a) * 0.46, sin(a) * 0.46 + 0.46))
			d.append(Vector2(0.17, 1.02)); d.append(Vector2(0.0, 1.5)); d.append(Vector2(-0.17, 1.02))
			return d
		"shield":
			return PackedVector2Array([Vector2(0, -0.95), Vector2(0.42, -0.62), Vector2(0.7, -0.1), Vector2(0.76, 0.66), Vector2(0.38, 0.7), Vector2(0, 0.9), Vector2(-0.38, 0.7), Vector2(-0.76, 0.66), Vector2(-0.7, -0.1), Vector2(-0.42, -0.62)])
		"moon":
			var m := PackedVector2Array()
			for i in 25:
				var a := lerpf(0.62, TAU - 0.62, i / 24.0)
				m.append(Vector2(cos(a), sin(a)))
			for i in 19:
				var a := lerpf(TAU - 1.02, 1.02, i / 18.0)
				m.append(Vector2(0.4 + cos(a) * 0.72, sin(a) * 0.68))
			return m
		"bolt":
			return PackedVector2Array([Vector2(0.18, 1.0), Vector2(-0.42, 0.06), Vector2(-0.05, 0.06), Vector2(-0.2, -1.0), Vector2(0.44, 0.24), Vector2(0.06, 0.24), Vector2(0.42, 1.0)])
	return star(5, 1.0, 0.46)


static func star(points: int, long: float, short: float, jitter := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points * 2:
		var a := PI * 0.5 + TAU * i / float(points * 2)
		var r := long if i % 2 == 0 else short
		if i % 4 == 2: r *= 1.0 - jitter
		out.append(Vector2(cos(a), sin(a)) * r)
	return out


static func _fill(b: K.Builder, poly: PackedVector2Array, z: float, lo: Color, hi: Color, box: Rect2) -> void:
	var ids := Geometry2D.triangulate_polygon(poly)
	var base := b.v.size()
	for p in poly:
		b.pt(Vector3(p.x, p.y, z), Vector3.BACK if z >= 0.0 else Vector3.FORWARD, lo.lerp(hi, clampf((p.y - box.position.y) / maxf(box.size.y, 0.01), 0.0, 1.0)))
	for i in ids: b.ix.append(base + i)


## One shape cut out of card: a dark plate a little larger, its coloured face on both sides
## and a paler inlay. Drawn at the builder's transform.
static func sticker(b: K.Builder, poly: PackedVector2Array, lo: Color, hi: Color, ink := INK, edge := 0.07, inlay := 0.09) -> void:
	var box := Rect2(poly[0], Vector2.ZERO)
	for p in poly: box = box.expand(p)
	if edge > 0.0:
		for ring in Geometry2D.offset_polygon(poly, edge, Geometry2D.JOIN_ROUND):
			if not Geometry2D.is_polygon_clockwise(ring): _fill(b, ring, 0.0, ink, ink, box)
	for side in [-1.0, 1.0]:
		_fill(b, poly, 0.03 * side, lo, hi, box)
		if inlay > 0.0:
			for ring in Geometry2D.offset_polygon(poly, -inlay, Geometry2D.JOIN_ROUND):
				if ring.size() > 2: _fill(b, ring, 0.05 * side, lo.lerp(hi, 0.55), hi.lerp(Color.WHITE, 0.45), box)


## A brush stroke along [param pts] (Vector2), [param widths] half-wide, inked at its edges.
static func stroke(b: K.Builder, pts: Array, widths: Array, lo: Color, hi: Color, ink := INK, edge := 0.05, z := 0.0) -> void:
	for pass_i in 3:
		var base := b.v.size()
		for i in pts.size():
			var p: Vector2 = pts[i]
			var t := ((pts[mini(i + 1, pts.size() - 1)] as Vector2) - (pts[maxi(i - 1, 0)] as Vector2)).normalized()
			var n := Vector2(-t.y, t.x)
			var f := float(i) / float(pts.size() - 1)
			var w: float = lerpf(float(widths[int(f * (widths.size() - 1))]), float(widths[mini(int(f * (widths.size() - 1)) + 1, widths.size() - 1)]), fposmod(f * (widths.size() - 1), 1.0))
			var tone := ink if pass_i == 0 else lo.lerp(hi, f)
			if pass_i == 0: w += edge
			var zz: float = z + [0.0, 0.03, -0.03][pass_i]
			for s in [-1.0, 1.0]:
				var q: Vector2 = p + n * w * float(s)
				b.pt(Vector3(q.x, q.y, zz), Vector3.BACK if zz >= 0.0 else Vector3.FORWARD, tone)
		for i in pts.size() - 1:
			var a := base + i * 2
			b.tri(a, a + 1, a + 3); b.tri(a, a + 3, a + 2)


static func curve(points: Array, steps := 6) -> Array:
	var c := []
	for p in points: c.append(Vector3(p.x, p.y, 0))
	return Array(K.smooth(c, steps)).map(func(p: Vector3): return Vector2(p.x, p.y))


## The treble clef (about 2.2 tall, its curl round the origin).
static func _clef(b: K.Builder, lo: Color, hi: Color, ink := INK) -> void:
	stroke(b, curve([Vector2(-0.3, -0.98), Vector2(-0.16, -1.14), Vector2(0.06, -1.08), Vector2(0.12, -0.8), Vector2(0.02, 0.0), Vector2(-0.12, 0.72), Vector2(-0.06, 1.12), Vector2(0.12, 1.24), Vector2(0.22, 1.0), Vector2(0.08, 0.62), Vector2(-0.3, 0.28), Vector2(-0.46, -0.08), Vector2(-0.34, -0.42), Vector2(0.02, -0.52), Vector2(0.34, -0.34), Vector2(0.36, -0.02), Vector2(0.12, 0.14), Vector2(-0.12, 0.02), Vector2(-0.1, -0.2)], 5),
		[0.05, 0.05, 0.05, 0.06, 0.07, 0.07, 0.05, 0.05, 0.08, 0.1, 0.1, 0.1, 0.09, 0.08, 0.05], lo, hi, ink, 0.06)
	b.xf = b.xf * Transform3D(Basis.IDENTITY, Vector3(-0.3, -0.94, 0))
	sticker(b, ellipse(Vector2.ZERO, 0.13, 0.13, 0.0, 12), lo, lo, ink, 0.05, 0.0)


# ---------------------------------------------------------------------------
# Meshes: signs
# ---------------------------------------------------------------------------
static func emblem(kind: String, lo: Color, hi: Color, ink := INK) -> ArrayMesh:
	return K.cached("bard_sign_%s_%s" % [kind, lo.to_html()], func():
		var b := K.Builder.new()
		if kind == "clef": _clef(b, lo, hi, ink)
		else: sticker(b, shape(kind), lo, hi, ink)
		return b.mesh())


## A comic pop: a spiky star of ink, colour, gold and white heat, facing its viewer.
static func pop(key: String, tone: Color, ink := INK, points := 11) -> ArrayMesh:
	return K.cached("bard_pop_" + key, func():
		var b := K.Builder.new()
		var z := 0.0
		for ring in [[1.0, ink], [0.88, tone], [0.62, GOLD], [0.4, Color("fffbe8")]]:
			var r: float = ring[0]
			b.emit = 0.0
			b.emit = 0.6 if r < 0.5 else 0.0
			var poly := star(points, r, r * 0.6, 0.24)
			for side in [-1.0, 1.0]: _fill(b, poly, z * side, ring[1], ring[1], Rect2(0, 0, 1, 1))
			z += 0.04
		return b.mesh())


## Signs hopping up and out of a hit (burst): [param kinds] cut in turn, facing the camera
## when the layer does.
static func scatter(key: String, kinds: Array, tones: Array, ink := INK, count := 9, up := 5.0, out_speed := 3.2, size := 0.42, start := 0.35) -> ArrayMesh:
	return K.cached("bard_scatter_" + key, func():
		var b := K.Builder.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = 17
		for i in count:
			var a := TAU * i / float(count) + rng.randf_range(-0.2, 0.2)
			var out := Vector3(sin(a), 0, cos(a))
			var tone: Array = tones[i % tones.size()]
			b.piece(out * start, out * out_speed * rng.randf_range(0.6, 1.1) + Vector3.UP * up * rng.randf_range(0.6, 1.1), rng.randf_range(0.0, 0.06), 0.0, Basis(Vector3.BACK, rng.randf_range(-0.45, 0.45)).scaled(Vector3.ONE * size * rng.randf_range(0.75, 1.2)))
			sticker(b, shape(String(kinds[i % kinds.size()])), tone[0], tone[1], ink, 0.1, 0.0)
		return b.mesh())


## Signs standing on a ring of radius 1 facing out: spin the layer.
static func parade(key: String, kinds: Array, tones: Array, ink := INK, count := 6, size := 0.3) -> ArrayMesh:
	return K.cached("bard_parade_" + key, func():
		var b := K.Builder.new()
		for i in count:
			var a := TAU * i / float(count)
			var tone: Array = tones[i % tones.size()]
			b.xf = Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * size), Vector3(sin(a), 0.16 if i % 2 else 0.0, cos(a)))
			sticker(b, shape(String(kinds[i % kinds.size()])), tone[0], tone[1], ink, 0.09, 0.0)
		return b.mesh())


## The song's print on the ground (radius 1): a lute's rosette. A scalloped hem edged in
## [param line], a ring of five staff lines with notes on it, eight petals round the heart.
static func rosette(key: String, base: Color, petal: Color, line: Color, scallops := 14, strength := 0.62) -> ArrayMesh:
	return K.cached("bard_rosette_" + key, func():
		var b := K.Builder.new()
		var segs := scallops * 6
		var hem := []
		for i in segs + 1:
			var a := TAU * i / float(segs)
			hem.append([Vector3(sin(a), 0, cos(a)), 0.93 + 0.07 * absf(sin(a * scallops * 0.5))])
		for i in segs:
			var d0: Vector3 = hem[i][0]; var d1: Vector3 = hem[i + 1][0]
			var r0: float = hem[i][1]; var r1: float = hem[i + 1][1]
			b.quad(d0 * 0.62, d1 * 0.62, d1 * (r1 - 0.045), d0 * (r0 - 0.045), Color(base, strength * 0.55), Color(base, strength))
			b.quad(d0 * (r0 - 0.045), d1 * (r1 - 0.045), d1 * r1, d0 * r0, Color(line, 0.98))
		for k in 5:
			var r := 0.665 + 0.045 * k
			b.annulus(r - 0.006, r + 0.006, 56, Color(line, 0.95), Color(line, 0.95), 0.004)
		b.annulus(0.58, 0.62, 56, Color(line, 0.95), Color(line, 0.95), 0.004)
		b.annulus(0.0, 0.58, 40, Color(base, strength * 0.35), Color(base, strength * 0.75))
		for i in 8:
			var a := TAU * i / 8.0
			var d := Vector3(sin(a), 0, cos(a)); var s := Vector3(d.z, 0, -d.x)
			var leaf := [d * 0.33]
			for j in 13:
				var t := TAU * j / 12.0
				leaf.append(d * (0.33 + 0.2 * cos(t)) + s * 0.1 * sin(t) * (1.15 + 0.35 * cos(t)) + Vector3.UP * 0.006)
			leaf[0] += Vector3.UP * 0.006
			b.fan(leaf, Color(petal, 0.95), Color(petal.lerp(line, 0.35), 0.85))
			# A vein of the line's colour down the petal and a bud between two petals.
			var up := Vector3.UP * 0.012
			b.quad(d * 0.17 + up, d * 0.3 - s * 0.022 + up, d * 0.45 + up, d * 0.3 + s * 0.022 + up, Color(line, 0.95))
			var e := Vector3(sin(a + PI / 8.0), 0, cos(a + PI / 8.0)); var g := Vector3(e.z, 0, -e.x)
			b.quad(e * 0.4 + up, e * 0.475 - g * 0.035 + up, e * 0.55 + up, e * 0.475 + g * 0.035 + up, Color(line, 0.95))
		b.annulus(0.0, 0.1, 16, Color(line, 1.0), Color(line, 0.95), 0.008)
		for i in 7:
			var a := TAU * (i + 0.3) / 7.0
			b.xf = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -PI / 2).scaled(Vector3.ONE * 0.13), Vector3(sin(a), 0.0, cos(a)) * (0.7 + 0.025 * (i % 4)) + Vector3.UP * 0.01)
			var poly := shape("note" if i % 2 else "pair")
			_fill(b, poly, 0.0, line, line.lerp(Color.WHITE, 0.4), Rect2(0, 0, 1, 1.4))
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Bold bands of sound (")))") of radius 0.45 .. 1 in XY, opening along +X, inked: a toon
## drawing of noise. [param whole] closes them into rings.
static func waves(key: String, tone: Color, hi: Color, ink := INK, count := 3, whole := false) -> ArrayMesh:
	return K.cached("bard_waves_" + key, func():
		var b := K.Builder.new()
		b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
		var half := PI if whole else 0.72
		for k in count:
			var r := lerpf(0.45, 1.0, float(k) / maxf(count - 1, 1))
			var w := lerpf(0.1, 0.06, float(k) / maxf(count - 1, 1))
			b.annulus(r - w - 0.03, r + 0.03, 40, Color(ink, 0.95), Color(ink, 0.95), 0.0, PI * 0.5 - half, PI * 0.5 + half)
			for y in [0.012, -0.012]:
				b.annulus(r - w, r, 40, Color(tone, 1.0), Color(hi, 1.0), y, PI * 0.5 - half + (0.0 if whole else 0.04), PI * 0.5 + half - (0.0 if whole else 0.04))
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Five staff lines waving along +Z (0..1, 1 wide), each inked: the wake of a note.
static func wake(key: String, line: Color, ink := INK) -> ArrayMesh:
	return K.cached("bard_wake_" + key, func():
		var b := K.Builder.new()
		var rows := 14
		for l in 5:
			var x := (l - 2) * 0.2
			for lay in 2:
				var w := 0.075 if lay == 0 else 0.036
				var up := Vector3.UP * (0.0 if lay == 0 else 0.02)
				for k in rows:
					var f0 := float(k) / rows; var f1 := float(k + 1) / rows
					var at := func(f: float) -> Vector3: return Vector3(x * lerpf(0.25, 1.0, sin(f * PI)), sin(f * 9.0) * 0.12 * f, f)
					var c0 := Color(ink if lay == 0 else line, smoothstep(0.0, 0.2, 1.0 - f0) * (0.75 if lay == 0 else 1.0))
					var c1 := Color(c0, smoothstep(0.0, 0.2, 1.0 - f1) * (0.75 if lay == 0 else 1.0))
					var p: Vector3 = at.call(f0) + up; var q: Vector3 = at.call(f1) + up
					b.quad(p - Vector3.RIGHT * w * 0.5, p + Vector3.RIGHT * w * 0.5, q + Vector3.RIGHT * w * 0.5, q - Vector3.RIGHT * w * 0.5, c0, c1)
		return b.mesh())


## Three staccato notes in a row along +Z (the last one leading), each its own colour.
static func trio() -> ArrayMesh:
	return K.cached("bard_trio", func():
		var b := K.Builder.new()
		var tones := [[ROSE, ROSE_HI], [GOLD, GOLD_HI], [AQUA, AQUA_HI]]
		for i in 3:
			b.xf = Transform3D(Basis(Vector3.BACK, 0.28 - 0.28 * i).scaled(Vector3.ONE * (0.5 + 0.11 * i)), Vector3(0.34 * (1 - i), 0.16 * (i % 2) - 0.3, 0.05 * i))
			sticker(b, shape("note"), tones[2 - i][0], tones[2 - i][1], INK, 0.09, 0.06)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## A little rain cloud with a sorry face, crying: it hangs over a foe whose strength is gone.
static func sad_cloud() -> ArrayMesh:
	return K.cached("bard_sad_cloud", func():
		var b := K.Builder.new()
		sticker(b, join([ellipse(Vector2(0, 0), 0.7, 0.3), ellipse(Vector2(-0.32, 0.22), 0.34, 0.32), ellipse(Vector2(0.16, 0.34), 0.42, 0.4), ellipse(Vector2(0.52, 0.12), 0.3, 0.26)]), Color("7fa4e8"), Color("eef4ff"), INK_BLUE, 0.07, 0.0)
		for z in [0.07, -0.07]:
			for side in [-1.0, 1.0]:
				b.xf = Transform3D(Basis.IDENTITY, Vector3(0.05 + 0.2 * side, 0.12, z))
				stroke(b, curve([Vector2(-0.09, 0.03), Vector2(0.0, -0.05), Vector2(0.09, 0.03)], 4), [0.03], INK_BLUE, INK_BLUE, INK_BLUE, 0.0)
			b.xf = Transform3D(Basis.IDENTITY, Vector3(0.05, -0.1, z))
			stroke(b, curve([Vector2(-0.07, -0.04), Vector2(0.0, 0.03), Vector2(0.07, -0.04)], 4), [0.025], INK_BLUE, INK_BLUE, INK_BLUE, 0.0)
		for i in 4:
			b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.2), Vector3(-0.45 + i * 0.3, -0.62 - 0.2 * (i % 2), 0))
			sticker(b, shape("tear"), BLUE, BLUE_HI, INK_BLUE, 0.14, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## A note snapped in two (discord): its halves out of true, a jagged gap between.
static func snapped(key: String, lo: Color, hi: Color, ink := INK_VIOLET) -> ArrayMesh:
	return K.cached("bard_snapped_" + key, func():
		var b := K.Builder.new()
		var saw := PackedVector2Array([Vector2(-1.5, -1.0), Vector2(1.5, -1.0), Vector2(1.5, 0.62), Vector2(0.5, 0.62), Vector2(0.2, 0.86), Vector2(0.0, 0.58), Vector2(-0.2, 0.86), Vector2(-0.45, 0.62), Vector2(-1.5, 0.7)])
		var low := Geometry2D.intersect_polygons(shape("pair"), saw)
		var high := Geometry2D.clip_polygons(shape("pair"), saw)
		for poly in low: sticker(b, poly, lo, hi, ink, 0.07, 0.0)
		b.xf = Transform3D(Basis(Vector3.BACK, -0.3), Vector3(0.12, 0.2, 0))
		for poly in high: sticker(b, poly, lo, hi, ink, 0.07, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Two drumsticks crossed (bead ends up, 1.4 tall).
static func crossed_sticks() -> ArrayMesh:
	return K.cached("bard_crossed_sticks", func():
		var b := K.Builder.new()
		for side in [-1.0, 1.0]:
			var d := Vector3(0.62 * side, 0.8, 0.0).normalized()
			var foot := -d * 0.75 + Vector3(0, 0, 0.05 * side)
			b.tube([foot, foot + d * 1.5], [0.105, 0.085], 7, [INK])
			b.tube([foot + Vector3.BACK * 0.05, foot + d * 1.5 + Vector3.BACK * 0.05], [0.09, 0.055], 7, [Color("c8783a"), Color("ffe0a8")])
			b.ball(foot + d * 1.55, Vector3(0.17, 0.17, 0.15), IVORY, GOLD, 10, 6)
			b.tube([foot + Vector3.BACK * 0.05 + d * 0.05, foot + d * 0.34 + Vector3.BACK * 0.05], [0.1], 7, [ROSE])
		return b.mesh())


# ---------------------------------------------------------------------------
# Meshes: the band's instruments (SOLID, lacquer and gold)
# ---------------------------------------------------------------------------
## A march drum (radius 1, 1.3 tall): a lacquered shell laced in gold, ivory head.
static func drum(key: String, shell: Color, dark: Color, laces := 10) -> ArrayMesh:
	return K.cached("bard_drum_" + key, func():
		var b := K.Builder.new()
		b.lathe([[1.0, 0.0, dark], [1.1, 0.02, INK], [1.12, 0.05, GOLD_DK], [1.12, 0.2, GOLD], [1.0, 0.22, INK], [1.04, 0.65, shell], [1.0, 1.08, INK], [1.12, 1.1, GOLD_DK], [1.12, 1.25, GOLD_HI], [1.0, 1.3, INK]], 22)
		b.emit = 0.0
		b.annulus(0.0, 0.93, 24, IVORY, IVORY, 1.3)
		b.annulus(0.93, 1.0, 24, INK, INK, 1.302)
		b.annulus(0.0, 0.34, 18, shell, shell, 1.31)
		b.annulus(0.34, 0.4, 18, INK, INK, 1.31)
		for i in laces:
			var a0 := TAU * i / float(laces); var a1 := TAU * (i + 0.5) / float(laces); var a2 := TAU * (i + 1) / float(laces)
			var p0 := Vector3(sin(a0) * 1.06, 1.08, cos(a0) * 1.06); var p1 := Vector3(sin(a1) * 1.06, 0.22, cos(a1) * 1.06); var p2 := Vector3(sin(a2) * 1.06, 1.08, cos(a2) * 1.06)
			b.tube([p0, p1, p2], [0.035], 4, [GOLD_HI], Vector3.UP, false)
		return b.mesh())


## A drumstick (1 long, +Y from its bead at the origin).
static func stick() -> ArrayMesh:
	return K.cached("bard_stick", func():
		var b := K.Builder.new()
		b.tube([Vector3(0, 0, 0), Vector3(0, 1.0, 0)], [0.05, 0.075], 7, [Color("ffe0a8"), Color("c4823a")])
		b.ball(Vector3.ZERO, Vector3(0.13, 0.11, 0.13), IVORY, GOLD, 9, 6)
		b.tube([Vector3(0, 0.78, 0), Vector3(0, 0.98, 0)], [0.085], 7, [ROSE])
		return b.mesh())


## A march pennant on its pole (1.9 tall, swallow-tailed, a note on the cloth) flying to +X;
## the cloth flaps (UV2.y).
static func pennant(key: String, cloth: Color, hi: Color) -> ArrayMesh:
	return K.cached("bard_pennant_" + key, func():
		var b := K.Builder.new()
		b.tube([Vector3(0, 0, 0), Vector3(0, 1.9, 0)], [0.04], 6, [[GOLD, GOLD_DK]])
		b.gem(Vector3(0, 1.98, 0), Vector3(0.09, 0.16, 0.09), GOLD, GOLD_HI)
		b.emit = 0.0
		var cols := 6
		for lay in 2:
			var grow := 0.045 if lay == 0 else 0.0
			for z in ([0.0] if lay == 0 else [0.02, -0.02]):
				for k in cols:
					var f0 := float(k) / cols; var f1 := float(k + 1) / cols
					var x0 := 0.03 + f0 * (1.05 + grow); var x1 := 0.03 + f1 * (1.05 + grow)
					var notch := 0.3
					for h in 2:
						var top := 1.82 + grow; var mid := 1.43; var low := 1.04 - grow
						var y0 := top if h == 0 else mid; var y1 := mid if h == 0 else low
						var cut0 := 1.0 - (notch * maxf(0.0, f0) if h == 0 else 0.0); var cut1 := 1.0 - (notch * f1 if h == 0 else 0.0)
						var cutb0 := 1.0 - (notch * f0 if h == 1 else 0.0); var cutb1 := 1.0 - (notch * f1 if h == 1 else 0.0)
						var tone0 := INK if lay == 0 else (hi if h == 0 else cloth)
						b.weight = f0 * 0.14
						var a := b.pt(Vector3(x0 * cutb0, y0, z), Vector3.BACK, tone0); var d := b.pt(Vector3(x0 * cut0, y1, z), Vector3.BACK, INK if lay == 0 else cloth)
						b.weight = f1 * 0.14
						var e := b.pt(Vector3(x1 * cutb1, y0, z), Vector3.BACK, tone0); var g := b.pt(Vector3(x1 * cut1, y1, z), Vector3.BACK, INK if lay == 0 else cloth)
						b.tri(a, d, g); b.tri(a, g, e)
		b.weight = 0.05
		for z in [0.035, -0.035]:
			b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3(0.4, 0.4, 1.0)), Vector3(0.32, 1.18, 0))
			_fill(b, shape("note"), z, IVORY, IVORY, Rect2(0, 0, 1, 1))
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## One cymbal (radius 1) in the XY plane, its cup bulging to -Z: beaten gold with inked
## grooves, a tasselled strap.
static func cymbal(key: String, metal: Color, dark: Color, ribbon: Color) -> ArrayMesh:
	return K.cached("bard_cymbal_" + key, func():
		var b := K.Builder.new()
		b.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
		var hi := metal.lerp(Color.WHITE, 0.45)
		b.lathe([[1.0, -0.02, dark], [1.03, 0.0, dark], [0.97, 0.03, hi], [0.95, 0.035, metal], [0.73, 0.075, metal], [0.72, 0.076, dark], [0.69, 0.08, dark], [0.68, 0.081, metal], [0.46, 0.118, metal], [0.45, 0.119, dark], [0.42, 0.124, dark], [0.41, 0.125, metal], [0.33, 0.16, metal], [0.24, 0.3, hi], [0.1, 0.38, metal], [0.0, 0.4, dark]], 30)
		b.emit = 0.0
		for a: float in [0.5, 0.5 + PI]:
			for w: Array in [[0.0, 0.34], [0.46, 0.1]]:
				b.lathe([[0.94, 0.042, hi], [0.42, 0.135, Color.WHITE]], 4, a + w[0], a + w[0] + w[1])
				b.lathe([[0.94, 0.012, hi], [0.42, 0.105, Color.WHITE]], 4, a + w[0], a + w[0] + w[1])
		b.tube([Vector3(0, 0.38, 0), Vector3(0, 0.55, 0.05), Vector3(0.1, 0.62, 0.3), Vector3(0.05, 0.5, 0.62)], [0.06, 0.05, 0.06, 0.12], 6, [ribbon, ribbon.lightened(0.3)])
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## A herald's trumpet along +X (2.6 long, mouthpiece at the origin) with a banner of
## [param cloth] hanging from it; the banner flaps.
static func trumpet(key: String, cloth: Color, cloth_hi: Color) -> ArrayMesh:
	return K.cached("bard_trumpet_" + key, func():
		var b := K.Builder.new()
		b.xf = Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3.ZERO)
		b.lathe([[0.1, -0.05, INK], [0.11, 0.0, GOLD_HI], [0.05, 0.12, GOLD], [0.055, 0.5, GOLD_DK], [0.09, 0.52, GOLD_HI], [0.06, 0.58, GOLD], [0.07, 1.6, GOLD], [0.11, 1.62, GOLD_HI], [0.08, 1.7, GOLD_DK], [0.13, 2.05, GOLD], [0.24, 2.3, GOLD], [0.44, 2.5, GOLD_HI], [0.52, 2.55, INK], [0.5, 2.57, GOLD_DK], [0.2, 2.25, Color("7a3a10")]], 14)
		b.xf = Transform3D.IDENTITY
		b.emit = 0.0
		for lay in 2:
			var grow := 0.05 if lay == 0 else 0.0
			for z in ([0.0] if lay == 0 else [0.025, -0.025]):
				for k in 4:
					var f0 := k / 4.0; var f1 := (k + 1) / 4.0
					var y0 := -0.07 - f0 * (0.85 + grow); var y1 := -0.07 - f1 * (0.85 + grow)
					for h in 2:
						var x0 := 0.62 - grow + h * (0.44 + grow); var x1 := x0 + 0.44 + grow
						var low0 := (0.22 if f1 >= 1.0 else 0.0)
						var c: Color = INK if lay == 0 else (cloth_hi if k == 0 else cloth)
						b.weight = f0 * 0.12
						var a := b.pt(Vector3(x0, y0, z), Vector3.BACK, c); var d := b.pt(Vector3(x1, y0, z), Vector3.BACK, c)
						b.weight = f1 * 0.12
						var e := b.pt(Vector3(x1, y1 + (low0 if h == 0 else 0.0), z), Vector3.BACK, c); var g := b.pt(Vector3(x0, y1 + (low0 if h == 1 else 0.0), z), Vector3.BACK, c)
						b.tri(a, d, e); b.tri(a, e, g)
		b.weight = 0.05
		b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.25), Vector3(1.06, -0.42, 0))
		b.weight = 0.2
		for side in [-0.2, 0.2]: _fill(b, star(5, 1.0, 0.45), side, GOLD_HI, GOLD_HI, Rect2(0, 0, 1, 1))
		b.xf = Transform3D.IDENTITY
		return b.mesh())


static func _violin_outline(grow := 0.0) -> PackedVector2Array:
	var half := [Vector2(0.0, -1.0), Vector2(0.4, -0.96), Vector2(0.66, -0.74), Vector2(0.7, -0.46), Vector2(0.56, -0.22), Vector2(0.4, -0.1), Vector2(0.38, 0.12), Vector2(0.52, 0.26), Vector2(0.56, 0.5), Vector2(0.42, 0.74), Vector2(0.16, 0.86), Vector2(0.0, 0.84)]
	var out := PackedVector2Array()
	for p in curve(half, 3): out.append(p)
	for i in range(out.size() - 2, 0, -1): out.append(Vector2(-out[i].x, out[i].y))
	return out if grow == 0.0 else Geometry2D.offset_polygon(out, grow, Geometry2D.JOIN_ROUND)[0]


## The weeping violin (about 3.2 tall, its board facing +Z).
static func violin(key: String, wood: Color, wood_hi: Color, dark: Color, ink := INK_BLUE) -> ArrayMesh:
	return K.cached("bard_violin_" + key, func():
		var b := K.Builder.new()
		var poly := _violin_outline()
		var box := Rect2(-0.7, -1.0, 1.4, 1.85)
		b.emit = 0.0
		var rim := _violin_outline(0.09)
		for z in [-0.17, 0.12]: _fill(b, rim, z, ink, ink, box)
		b.emit = 0.0
		for i in rim.size():
			var p := rim[i]; var q := rim[(i + 1) % rim.size()]
			b.quad(Vector3(p.x, p.y, -0.17), Vector3(q.x, q.y, -0.17), Vector3(q.x, q.y, 0.12), Vector3(p.x, p.y, 0.12), dark)
		b.emit = 0.0
		_fill(b, poly, 0.14, wood, wood_hi, box)
		_fill(b, poly, -0.19, dark, wood, box)
		for ring in Geometry2D.offset_polygon(poly, -0.12, Geometry2D.JOIN_ROUND): _fill(b, ring, 0.16, wood.lerp(wood_hi, 0.4), wood_hi.lerp(Color.WHITE, 0.3), box)
		for side in [-1.0, 1.0]:
			b.xf = Transform3D(Basis.IDENTITY, Vector3(0.27 * side, -0.24, 0.19))
			stroke(b, curve([Vector2(-0.07 * side, 0.2), Vector2(0.03 * side, 0.22), Vector2(0.0, 0.0), Vector2(-0.03 * side, -0.22), Vector2(0.07 * side, -0.2)], 4), [0.03, 0.045, 0.03], ink, ink, ink, 0.0)
		b.xf = Transform3D.IDENTITY
		b.box(Vector3(0, 1.0, 0.2), Vector3(0.24, 1.7, 0.1), ink, ink)
		b.box(Vector3(0, 1.95, 0.12), Vector3(0.22, 0.42, 0.2), GOLD_DK, GOLD)
		b.ball(Vector3(0, 2.24, 0.12), Vector3(0.2, 0.2, 0.16), GOLD_HI, GOLD_DK, 9, 6)
		for side in [-1.0, 1.0]:
			for y in [1.86, 2.04]: b.tube([Vector3(0.1 * side, y, 0.12), Vector3(0.36 * side, y + 0.03, 0.12)], [0.035, 0.07], 5, [GOLD])
		b.box(Vector3(0, -0.72, 0.2), Vector3(0.2, 0.34, 0.06), ink, ink)
		b.box(Vector3(0, -0.38, 0.22), Vector3(0.4, 0.07, 0.1), GOLD, GOLD_HI)
		for k in 4:
			var x := (k - 1.5) * 0.055
			b.quad(Vector3(x - 0.011, -0.62, 0.285), Vector3(x + 0.011, -0.62, 0.285), Vector3(x + 0.011, 1.85, 0.27), Vector3(x - 0.011, 1.85, 0.27), IVORY)
		return b.mesh())


## The violin's bow (2.6 long, along X, centred).
static func bow() -> ArrayMesh:
	return K.cached("bard_bow", func():
		var b := K.Builder.new()
		b.emit = 0.0
		b.tube([Vector3(-1.3, 0.12, 0), Vector3(-0.4, 0.2, 0), Vector3(0.6, 0.18, 0), Vector3(1.3, 0.02, 0)], [0.05, 0.045, 0.04, 0.03], 6, [GOLD_DK, GOLD, GOLD, GOLD_HI], Vector3.BACK)
		b.box(Vector3(-1.2, 0.02, 0), Vector3(0.2, 0.16, 0.1), INK_BLUE, INK_BLUE)
		b.emit = 0.0
		b.quad(Vector3(-1.2, -0.05, 0), Vector3(1.28, -0.03, 0), Vector3(1.28, 0.03, 0), Vector3(-1.2, 0.03, 0), IVORY)
		return b.mesh())


## The Bard's lute (about 3 tall, its board facing +Z): a ribbed pear of lacquer, an ivory
## board with a rosette, a bent peg box.
static func lute(key: String, wood: Color, dark: Color, ink := INK) -> ArrayMesh:
	return K.cached("bard_lute_" + key, func():
		var b := K.Builder.new()
		var half := curve([Vector2(0.0, -1.1), Vector2(0.45, -1.02), Vector2(0.76, -0.7), Vector2(0.8, -0.3), Vector2(0.6, 0.18), Vector2(0.3, 0.56), Vector2(0.13, 0.8), Vector2(0.0, 0.82)], 4)
		var poly := PackedVector2Array()
		for p in half: poly.append(p)
		for i in range(poly.size() - 2, 0, -1): poly.append(Vector2(-poly[i].x, poly[i].y))
		var box := Rect2(-0.8, -1.1, 1.6, 1.9)
		b.emit = 0.0
		_fill(b, Geometry2D.offset_polygon(poly, 0.08, Geometry2D.JOIN_ROUND)[0], 0.0, ink, ink, box)
		_fill(b, poly, 0.03, wood, wood.lightened(0.15), box)
		_fill(b, Geometry2D.offset_polygon(poly, -0.1, Geometry2D.JOIN_ROUND)[0], 0.05, Color("ffe6b8"), IVORY, box)
		b.emit = 0.0
		# The bowl: ribs of two lacquers behind the board.
		for i in 8:
			var a0 := PI * i / 8.0; var a1 := PI * (i + 1) / 8.0
			for k in half.size() - 1:
				var p: Vector2 = half[k]; var q: Vector2 = half[k + 1]
				var at := func(r: Vector2, a: float) -> Vector3: return Vector3(cos(a) * r.x, r.y, -sin(a) * r.x * 0.8)
				b.quad(at.call(p, a0), at.call(p, a1), at.call(q, a1), at.call(q, a0), wood if i % 2 else dark)
		b.emit = 0.0
		b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, -0.22, 0.08))
		b.annulus(0.0, 0.27, 20, ink, ink)
		b.annulus(0.27, 0.33, 20, GOLD, GOLD_HI)
		for i in 6:
			var a := TAU * i / 6.0
			b.annulus(0.05, 0.2, 5, ROSE, ROSE_HI, 0.02, a, a + 0.6)
		b.xf = Transform3D.IDENTITY
		b.box(Vector3(0, 1.25, 0.02), Vector3(0.24, 1.0, 0.12), ink, ink)
		for k in 5: b.box(Vector3(0, 0.86 + k * 0.19, 0.09), Vector3(0.24, 0.025, 0.03), GOLD_HI, GOLD_HI)
		b.xf = Transform3D(Basis(Vector3.RIGHT, -0.7), Vector3(0, 1.72, 0.0))
		b.box(Vector3(0, 0.25, 0), Vector3(0.26, 0.55, 0.12), wood, dark)
		b.ball(Vector3(0, 0.58, 0), Vector3(0.17, 0.17, 0.14), GOLD_HI, GOLD_DK, 9, 6)
		for side in [-1.0, 1.0]:
			for k in 3: b.tube([Vector3(0.1 * side, 0.08 + k * 0.17, 0), Vector3(0.34 * side, 0.1 + k * 0.17, 0)], [0.03, 0.06], 5, [GOLD])
		b.xf = Transform3D.IDENTITY
		b.box(Vector3(0, -0.78, 0.1), Vector3(0.5, 0.09, 0.08), ink, ink)
		for k in 5:
			var x := (k - 2) * 0.05
			b.quad(Vector3(x * 1.6 - 0.01, -0.76, 0.15), Vector3(x * 1.6 + 0.01, -0.76, 0.15), Vector3(x + 0.01, 1.75, 0.1), Vector3(x - 0.01, 1.75, 0.1), GOLD_DK)
		return b.mesh())


## The lullaby's mobile: a sleeping crescent moon (radius 1, facing +Z) and the stars and
## notes hanging from it on threads.
static func sleeping_moon() -> ArrayMesh:
	return K.cached("bard_sleeping_moon", func():
		var b := K.Builder.new()
		var butter := Color("ffd84a"); var butter_hi := Color("fff6c0")
		b.xf = Transform3D(Basis(Vector3.BACK, 0.3), Vector3.ZERO)
		sticker(b, shape("moon"), butter, butter_hi, INK_BLUE, 0.07, 0.08)
		for z in [0.08, -0.08]:
			b.xf = Transform3D(Basis(Vector3.BACK, 0.3), Vector3(0, 0, z))
			# A closed eye with its lashes, a rosy cheek, a small smile, on the belly of the moon.
			stroke(b, curve([Vector2(-0.74, 0.24), Vector2(-0.6, 0.13), Vector2(-0.44, 0.22)], 5), [0.025, 0.04, 0.025], INK_BLUE, INK_BLUE, INK_BLUE, 0.0)
			stroke(b, curve([Vector2(-0.62, -0.34), Vector2(-0.52, -0.42), Vector2(-0.4, -0.36)], 5), [0.02, 0.035, 0.02], INK_BLUE, INK_BLUE, INK_BLUE, 0.0)
			b.emit = 0.0
			_fill(b, ellipse(Vector2(-0.66, -0.1), 0.12, 0.085, 0.0, 12), 0.01 * signf(z), Color("ff9ab8"), Color("ff9ab8"), Rect2(0, 0, 1, 1))
		b.xf = Transform3D.IDENTITY
		b.emit = 0.0
		var hang := [[-0.75, -0.62, 0.85, "star", GOLD, GOLD_HI], [-0.25, -0.95, 0.65, "note", BLUE, BLUE_HI], [0.3, -0.9, 1.0, "star", Color("ff8ac8"), ROSE_HI], [0.78, -0.2, 1.05, "pair", VIOLET, VIOLET_HI]]
		for h in hang:
			var top := Vector3(h[0], h[1], 0); var foot := top + Vector3.DOWN * float(h[2])
			b.xf = Transform3D.IDENTITY
			b.quad(top - Vector3.RIGHT * 0.012, top + Vector3.RIGHT * 0.012, foot + Vector3.RIGHT * 0.012, foot - Vector3.RIGHT * 0.012, INK_BLUE)
			b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.24), foot - Vector3.UP * (0.2 if h[3] == "star" else 0.33))
			sticker(b, shape(String(h[3])), h[4], h[5], INK_BLUE, 0.14, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Letters of sleep ("Z") drifting: three on a rising path, larger and larger.
static func zeds() -> ArrayMesh:
	return K.cached("bard_zeds", func():
		var b := K.Builder.new()
		var z := PackedVector2Array([Vector2(-0.4, 0.5), Vector2(-0.4, 0.26), Vector2(0.08, 0.26), Vector2(-0.44, -0.32), Vector2(-0.44, -0.5), Vector2(0.42, -0.5), Vector2(0.42, -0.26), Vector2(-0.06, -0.26), Vector2(0.44, 0.3), Vector2(0.44, 0.5)])
		for i in 3:
			b.xf = Transform3D(Basis(Vector3.BACK, -0.2 + 0.2 * i).scaled(Vector3.ONE * (0.34 + 0.16 * i)), Vector3(0.1 + 0.38 * i, 0.5 * i, 0))
			sticker(b, z, BLUE, BLUE_HI, INK_BLUE, 0.13, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## The heart run through by a golden note-arrow and bound with a lute string (about 2 wide).
static func struck_heart() -> ArrayMesh:
	return K.cached("bard_struck_heart", func():
		var b := K.Builder.new()
		sticker(b, shape("heart"), Color("f0287a"), Color("ff8ac4"), INK, 0.08, 0.13)
		for z in [0.09, -0.09]:
			b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, z))
			stroke(b, curve([Vector2(-0.78, 0.3), Vector2(-0.3, 0.0), Vector2(0.3, 0.14), Vector2(0.78, -0.12)], 5), [0.03], GOLD, GOLD_HI, INK, 0.03)
			stroke(b, curve([Vector2(-0.62, -0.1), Vector2(-0.1, -0.24), Vector2(0.3, -0.18), Vector2(0.6, -0.36)], 5), [0.03], GOLD, GOLD_HI, INK, 0.03)
			b.emit = 0.0
			_fill(b, ellipse(Vector2(-0.4, 0.46), 0.17, 0.1, 0.6, 12), 0.0, Color.WHITE, Color.WHITE, Rect2(0, 0, 1, 1))
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## The arrow strung from a lute string (2.4 long, along +Z, its head at the origin): a
## heart-shaped head, a gold shaft, two notes for its feathers.
static func string_arrow() -> ArrayMesh:
	return K.cached("bard_string_arrow", func():
		var b := K.Builder.new()
		b.emit = 0.0
		b.tube([Vector3(0, 0, -0.35), Vector3(0, 0, -2.4)], [0.06, 0.045], 6, [GOLD_HI, GOLD])
		for turn in 2:
			var side := Basis(Vector3.BACK, PI / 2 * turn)
			b.xf = Transform3D(side * Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)).scaled(Vector3.ONE * 0.5), Vector3(0, 0, -0.36))
			sticker(b, shape("heart"), ROSE, ROSE_HI, INK, 0.12, 0.0)
			b.xf = Transform3D(side * Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)).scaled(Vector3.ONE * 0.5), Vector3(0, 0, -2.55))
			sticker(b, shape("pair"), GOLD, GOLD_HI, INK, 0.1, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## A ward shield of the ballad: a gold heater with a clef for its charge.
static func clef_shield(key: String, field_lo: Color, field_hi: Color, ink := INK) -> ArrayMesh:
	return K.cached("bard_clef_shield_" + key, func():
		var b := K.Builder.new()
		_clef_shield(b, Transform3D.IDENTITY, field_lo, field_hi, ink)
		return b.mesh())


static func _clef_shield(b: K.Builder, at: Transform3D, lo: Color, hi: Color, ink: Color) -> void:
	b.xf = at
	sticker(b, shape("shield"), GOLD, GOLD_HI, ink, 0.08, 0.0)
	var inner := Geometry2D.offset_polygon(shape("shield"), -0.12, Geometry2D.JOIN_ROUND)[0]
	var box := Rect2(-0.7, -0.8, 1.4, 1.6)
	b.emit = 0.0
	for side in [-1.0, 1.0]:
		_fill(b, inner, 0.05 * side, ink, ink, box)
		_fill(b, Geometry2D.offset_polygon(inner, -0.03, Geometry2D.JOIN_ROUND)[0], 0.06 * side, lo, hi, box)
		b.xf = at * Transform3D(Basis.IDENTITY.scaled(Vector3(0.52, 0.52, 1.0)), Vector3(0.0, 0.0, 0.1 * side))
		_clef(b, GOLD_HI, IVORY, ink)
		b.xf = at


## Clef shields standing guard on a ring of radius 1, facing out.
static func shield_wall(key: String, lo: Color, hi: Color, ink := INK, count := 6, size := 0.42) -> ArrayMesh:
	return K.cached("bard_shield_wall_" + key, func():
		var b := K.Builder.new()
		for i in count:
			var a := TAU * i / float(count)
			_clef_shield(b, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * size), Vector3(sin(a), 0, cos(a))), lo, hi, ink)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Great drums on a ring of radius 1, heads tipped inward to the sky, crossed sticks on each.
static func drum_ring(key: String, shell: Color, dark: Color, count := 5, size := 0.2) -> ArrayMesh:
	return K.cached("bard_drum_ring_" + key, func():
		var b := K.Builder.new()
		for i in count:
			var a := TAU * (i + 0.5) / float(count)
			var at := Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.5).scaled(Vector3.ONE * size), Vector3(sin(a), 0.05, cos(a)))
			b.xf = at
			b.lathe([[1.0, 0.0, dark], [1.12, 0.05, GOLD_DK], [1.12, 0.22, GOLD], [1.0, 0.24, INK], [1.06, 0.65, shell], [1.0, 1.06, INK], [1.12, 1.08, GOLD_DK], [1.12, 1.26, GOLD_HI], [1.0, 1.3, INK]], 14)
			b.annulus(0.0, 0.94, 16, IVORY, IVORY, 1.3)
			b.annulus(0.94, 1.0, 16, INK, INK, 1.302)
			b.annulus(0.0, 0.36, 12, shell, shell, 1.315)
			for k in 6:
				var a0 := TAU * k / 6.0; var a1 := TAU * (k + 0.5) / 6.0; var a2 := TAU * (k + 1) / 6.0
				b.tube([Vector3(sin(a0) * 1.08, 1.06, cos(a0) * 1.08), Vector3(sin(a1) * 1.08, 0.24, cos(a1) * 1.08), Vector3(sin(a2) * 1.08, 1.06, cos(a2) * 1.08)], [0.04], 3, [GOLD_HI], Vector3.UP, false)
			for side in [-1.0, 1.0]:
				b.tube([Vector3(0.25 * side, 1.45, 0.1), Vector3(1.15 * side, 2.1, 0.5)], [0.06, 0.08], 5, [Color("ffe0a8"), Color("c8783a")])
				b.ball(Vector3(0.25 * side, 1.45, 0.1), Vector3.ONE * 0.16, IVORY, GOLD, 8, 5)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## Toon thunderbolts (3 m tall at scale 1, their points on the ground) at the
## [param spots]: flat cards, so the layer's root should face the camera (S.face_away).
static func bolts(key: String, lo: Color, hi: Color, spots: Array, ink := INK_VIOLET) -> ArrayMesh:
	return K.cached("bard_bolts_" + key, func():
		var b := K.Builder.new()
		var i := 0
		for at: Vector3 in spots:
			for turn in 1:
				b.xf = Transform3D(Basis(Vector3.UP, [0.25, -0.3, 0.1][i % 3]).scaled(Vector3(1.0, 1.55, 1.0) * (1.0 - 0.12 * (i % 3))), at + Vector3.UP * 1.5 * (1.0 - 0.12 * (i % 3)))
				sticker(b, shape("bolt"), lo, hi, ink, 0.07, 0.1)
			i += 1
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## The great organ of discord (about 7 wide, 5 tall, facing +Z): ranks of brass pipes with
## dark mouths in a violet case, its teeth of a keyboard snarling.
static func organ() -> ArrayMesh:
	return K.cached("bard_organ", func():
		var b := K.Builder.new()
		var case_c := Color("5a2aa0"); var case_hi := Color("8a4ae0")
		b.box(Vector3(0, 0.6, -0.1), Vector3(7.2, 1.2, 1.3), INK_VIOLET, case_c)
		b.box(Vector3(0, 0.62, 0.56), Vector3(6.9, 0.94, 0.08), case_c, case_hi)
		b.box(Vector3(0, 1.24, 0.1), Vector3(7.4, 0.14, 1.6), GOLD_DK, GOLD)
		b.box(Vector3(0, 0.08, 0.1), Vector3(7.4, 0.16, 1.6), GOLD_DK, GOLD)
		# The keyboard, a row of teeth.
		b.box(Vector3(0, 0.62, 0.66), Vector3(4.6, 0.56, 0.1), INK_VIOLET, INK_VIOLET)
		for k in 15: b.box(Vector3((k - 7) * 0.295, 0.62 + 0.05 * (k % 2), 0.74), Vector3(0.25, 0.42, 0.1), Color("d8c8f0"), IVORY)
		for k in 13:
			var u := (k - 6) / 6.0
			var tall := 2.0 + 1.75 * (0.5 + 0.5 * cos(u * TAU)) if absf(u) > 0.5 else 3.75 - 1.5 * absf(u) * 2.0
			var x := u * 3.3
			var r := 0.2 + 0.05 * (1.0 - absf(u))
			var foot := Vector3(x, 1.3, 0.0 if k % 2 else 0.25)
			b.tube([foot, foot + Vector3.UP * 0.4, foot + Vector3.UP * 0.42, foot + Vector3.UP * (0.4 + tall)], [0.07, r, r, r], 9, [[GOLD_DK, GOLD_DK], [GOLD, GOLD], [GOLD_HI, GOLD], [GOLD_HI, GOLD]])
			b.tube([foot + Vector3.UP * (0.36 + tall), foot + Vector3.UP * (0.5 + tall)], [r * 1.25], 9, [INK_VIOLET])
			b.tube([foot + Vector3.UP * (0.5 + tall), foot + Vector3.UP * (0.56 + tall)], [r * 1.25], 9, [VIOLET])
			# The mouth: a dark slit and its lip.
			var m := foot + Vector3(0, 0.72, r + 0.012)
			b.quad(m + Vector3(-r * 0.62, -0.13, 0), m + Vector3(r * 0.62, -0.13, 0), m + Vector3(r * 0.62, 0.05, 0), m + Vector3(-r * 0.62, 0.05, 0), INK_VIOLET)
			b.tri3(m + Vector3(-r * 0.62, 0.05, 0), m + Vector3(r * 0.62, 0.05, 0), m + Vector3(0, 0.36, 0), VIOLET, VIOLET, VIOLET_HI)
		for side in [-1.0, 1.0]:
			b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.75), Vector3(3.55 * side, 1.75, 0.35))
			sticker(b, shape("bolt"), VIOLET, VIOLET_HI, INK_VIOLET, 0.09, 0.0)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## The proscenium of the grand finale (about 9 wide, 5 tall, facing +Z): crimson drapes
## drawn aside in folds, a scalloped valance fringed with gold, gold posts and a great star.
static func proscenium() -> ArrayMesh:
	return K.cached("bard_proscenium", func():
		var b := K.Builder.new()
		var red := Color("e02860"); var red_dk := Color("8a0f42"); var red_hi := Color("ff6a98")
		for side in [-1.0, 1.0]:
			# A drape gathered at the waist: folds are strips of three tones.
			var folds := 9
			for k in folds:
				var f0 := float(k) / folds; var f1 := float(k + 1) / folds
				var tone: Color = [red_dk, red, red_hi][[0, 1, 2, 1][k % 4]]
				for row in 8:
					var y0 := row / 8.0; var y1 := (row + 1) / 8.0
					var at := func(f: float, y: float) -> Vector3:
						var w := lerpf(1.05, 2.5, pow(absf(y - 0.3) / 0.7, 0.8)) if y > 0.3 else lerpf(1.5, 1.05, y / 0.3)
						return Vector3(side * (4.4 - f * w), y * 4.6, 0.16 * sin(f * folds * PI) + 0.1)
					b.quad(at.call(f0, y0), at.call(f1, y0), at.call(f1, y1), at.call(f0, y1), tone)
			b.box(Vector3(side * 3.85, 1.38, 0.3), Vector3(1.25, 0.18, 0.3), GOLD_DK, GOLD)
			b.ball(Vector3(side * 3.3, 1.3, 0.45), Vector3(0.17, 0.2, 0.17), GOLD_HI, GOLD_DK, 8, 5)
			b.cone(Vector3(side * 3.3, 1.2, 0.45), Vector3(side * 3.3, 0.75, 0.45), 0.02, 6, GOLD, GOLD_HI)
			b.tube([Vector3(side * 4.5, 0, 0), Vector3(side * 4.5, 4.7, 0)], [0.17], 8, [[GOLD_HI, GOLD]])
			b.ball(Vector3(side * 4.5, 4.95, 0), Vector3.ONE * 0.3, GOLD_HI, GOLD, 9, 6)
		var swags := 6
		for k in swags:
			var x0 := lerpf(-4.5, 4.5, float(k) / swags); var x1 := lerpf(-4.5, 4.5, float(k + 1) / swags)
			var steps := 8
			for j in steps:
				var a0 := float(j) / steps; var a1 := float(j + 1) / steps
				var d0 := 3.95 - 0.5 * sin(a0 * PI); var d1 := 3.95 - 0.5 * sin(a1 * PI)
				var p0 := Vector3(lerpf(x0, x1, a0), d0, 0.4); var p1 := Vector3(lerpf(x0, x1, a1), d1, 0.4)
				var q0 := Vector3(p0.x, 4.7, 0.3); var q1 := Vector3(p1.x, 4.7, 0.3)
				b.quad(p0, p1, q1, q0, red if j % 2 else red_hi, red_dk)
				b.quad(p0 - Vector3.UP * 0.16, p1 - Vector3.UP * 0.16, p1, p0, GOLD, GOLD_HI)
		b.box(Vector3(0, 4.75, 0.2), Vector3(9.2, 0.22, 0.5), GOLD_DK, GOLD)
		b.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.75), Vector3(0, 4.95, 0.62))
		sticker(b, shape("star"), GOLD, GOLD_HI, INK, 0.1, 0.12)
		b.xf = Transform3D.IDENTITY
		return b.mesh())


## The temple bell of the eternal echo (hung at the origin, 2.2 tall, radius 1).
static func bell() -> ArrayMesh:
	return K.cached("bard_bell", func():
		var b := K.Builder.new()
		b.tube([Vector3(0, 0.12, 0), Vector3(0, -0.3, 0)], [0.09], 7, [AQUA])
		b.lathe([[0.0, -0.24, INK_BLUE], [0.3, -0.26, GOLD_DK], [0.5, -0.4, GOLD_HI], [0.6, -0.7, GOLD], [0.63, -0.72, INK_BLUE], [0.64, -0.8, INK_BLUE], [0.63, -0.82, AQUA], [0.68, -1.1, AQUA_HI], [0.7, -1.12, INK_BLUE], [0.71, -1.2, INK_BLUE], [0.71, -1.22, GOLD], [0.8, -1.7, GOLD], [0.98, -2.0, GOLD_HI], [1.04, -2.08, GOLD_DK], [1.02, -2.16, INK_BLUE], [0.86, -2.1, INK_BLUE], [0.6, -1.4, INK_BLUE]], 22)
		for i in 5:
			var a := TAU * i / 5.0
			b.xf = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.12).scaled(Vector3.ONE * 0.24), Vector3(sin(a) * 0.88, -1.72, cos(a) * 0.88))
			sticker(b, shape("note"), AQUA, AQUA_HI, INK_BLUE, 0.1, 0.0)
		b.xf = Transform3D.IDENTITY
		b.ball(Vector3(0, -2.2, 0), Vector3.ONE * 0.2, GOLD_HI, GOLD_DK, 8, 6)
		return b.mesh())


# ---------------------------------------------------------------------------
# Beats shared by the skills
# ---------------------------------------------------------------------------
## The rosette under the caster for a wind-up of [param t] s.
static func gather(art: StarSkillArt, key: String, base: Color, petal: Color, line: Color, size: float, t: float) -> void:
	K.put(art, K.VEIL, rosette(key, base, petal, line), "BardRosette", Vector3.UP * 0.05, Vector3.ONE * size, Vector3.ZERO, t, {"initial": 0.35, "grow_time": 0.6, "fade_in": 0.12, "spin": 1.6, "decay": 0.9, "priority": -1})


## A sign swelling out of the lute: the wind-up's first beat, at the caster's side.
static func bloom(art: StarSkillArt, mesh: Mesh, at: Vector3, size: float, t: float, label := "BardBloom") -> void:
	K.put(art, K.SOLID, mesh, label, at, Vector3.ONE * size, Vector3.ZERO, t, {"initial": 0.15, "grow_time": 0.75, "fade_in": 0.08, "decay": 0.97, "face_camera": true, "front": true}, FLAT)


## A step towards the camera in the root's frame, so a pop reads on its foe instead of inside it.
static func front(art: StarSkillArt, reach := 0.9) -> Vector3:
	return art.global_basis.orthonormalized().inverse() * (M.away(art) * -reach + Vector3.UP * reach * 0.35)


## The pop on a struck foe: a comic star, its bands of sound and the signs it throws.
static func struck(parent: Node3D, skill: Dictionary, at: Vector3, key: String, tone: Color, hi: Color, ink: Color, burst: Mesh, size := 1.3) -> StarSkillArt:
	var c := M.beat(parent, skill, at)
	var art := c.open(Vector3(at.x, 0.0, at.z), 0.8, "Hit", null)
	if art == null: return null
	art.rotation.y = 0.0
	K.put(art, K.SOLID, pop(key, tone, ink), "BardPop", Vector3.UP * at.y + front(art), Vector3.ONE * size, Vector3.ZERO, 0.26, {"initial": 0.35, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.6, "face_camera": true}, FLAT)
	K.put(art, K.VEIL, waves(key + "_ring", tone, hi, ink, 2, true), "BardRing", Vector3.UP * at.y + front(art, 0.6), Vector3.ONE * size * 1.35, Vector3.ZERO, 0.42, {"initial": 0.3, "grow_time": 0.8, "fade_in": 0.01, "decay": 0.45, "face_camera": true})
	K.put(art, K.SOLID, burst, "BardSigns", Vector3.UP * at.y + front(art, 0.5), Vector3.ONE, Vector3.ZERO, 0.8, {"initial": 1.0, "fade_in": 0.01, "cull": 5.0, "decay": 0.8, "face_camera": true}, FLAT.merged({"burst": 1.0, "gravity": 11.0, "drag": 1.2, "life": 0.8}))
	return art


## A sign flying at a foe on its wake of staff lines.
static func fly(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, mesh: Mesh, size: float, line: Color, ink := INK) -> StarSkillArt:
	var c := M.beat(parent, skill, from)
	var art := c.open(from, seconds + 0.05, "Fly", null)
	if art == null: return null
	art.rotation.y = 0.0
	var dir := to - from
	var go := {"initial": 1.0, "travel": dir, "fade_in": 0.02, "decay": 0.97}
	K.put(art, K.SOLID, mesh, "BardCarrier", Vector3.DOWN * size * 0.6, Vector3.ONE * size, Vector3.ZERO, seconds, go.merged({"front": true, "face_camera": true}), FLAT)
	K.put(art, K.VEIL, wake("wake_" + line.to_html(), line, ink), "BardWake", Vector3.ZERO, Vector3(0.95, 0.95, minf(dir.length() * 0.8, 3.0)), M.toward(-dir) + Vector3(0, 0, 0.35), seconds, go)
	return art


## The Bard's basic attack: one small note plucked at the foe, popping where it lands.
## False when the budget is full (the caller then flies the plain projectile).
static func basic(parent: Node3D, from: Vector3, to: Vector3, seconds: float) -> bool:
	if not is_instance_valid(parent) or not parent.is_inside_tree() or not VfxBudget.can_decorate(2):
		return false
	var art := StarSkillArt._root(parent, from, seconds + 0.24, "BardBasicNote")
	if art == null: return false
	var dir := to - from
	var odd := Time.get_ticks_msec() / 400 % 2 == 0
	K.put(art, K.SOLID, emblem("note", ROSE, ROSE_HI) if odd else emblem("pair", GOLD, GOLD_HI), "BardCarrier", Vector3.DOWN * 0.3, Vector3.ONE * 0.52, Vector3.ZERO, seconds, {"initial": 1.0, "travel": dir, "fade_in": 0.02, "decay": 0.97, "front": true, "face_camera": true}, FLAT)
	K.put(art, K.VEIL, wake("wake_basic", ROSE_HI), "BardWake", Vector3.ZERO, Vector3(0.5, 0.5, 1.4), M.toward(-dir) + Vector3(0, 0, 0.35), seconds, {"initial": 1.0, "travel": dir, "fade_in": 0.02, "decay": 0.97})
	K.put(art, K.SOLID, pop("rose", ROSE), "BardPop", dir + front(art, 0.8), Vector3.ONE * 0.72, Vector3.ZERO, 0.22, {"initial": 0.35, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.6, "delay": seconds, "face_camera": true}, FLAT)
	M.show(art)
	return true
