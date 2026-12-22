extends "res://combat/skill_art/_toon_kit.gd"
## The Defender's forms: heraldry and masonry. Heater shields of steel and lapis hemmed in
## gold, pale stone (walls, towers, a titan's fists), crimson where the defender dares the
## foe: a lion, a heart; a ring of thorns, a cut diamond, a temple. Cosmetic only
## (see _toon_kit.gd).
const ROCK := {"hi": Color("fff4dc"), "lo": Color("d2b78c"), "edge": Color("9a7448"), "ink": Color("452c18")}
const THORN := {"hi": Color("b6f06a"), "lo": Color("4cae3c"), "edge": Color("1f7440"), "ink": Color("0a3326")}
const TURF := {"hi": Color("93d653"), "lo": Color("62b93c"), "edge": Color("3c9636"), "ink": Color("1e5a2c")}
## A crack in the dry ground: dark inside, pale lips.
const CLEFT := {"hi": Color("6a4426"), "lo": Color("40260f"), "edge": Color("2e1a0a"), "ink": Color("e0c08a")}
const LAY := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))


static func _new(emit := 0.9) -> K.Build:
	var b := K.Build.new()
	b.emit = emit
	return b


# ---------------------------------------------------------------------------
# Heraldry
# ---------------------------------------------------------------------------
static func _mark(b: K.Build, kind: String, base: Transform3D) -> void:
	b.xf = base
	match kind:
		"cross":
			sticker(b, cross2(0.52, 0.66, 0.42, 0.08, 1.9), GOLD, 0.03, 0.035, 0.01, false)
		"star":
			sticker(b, star2(8, 0.24, 0.5), GOLD, 0.035, 0.035, 0.01, false)
		"tower":
			sticker(b, poly([[-0.34, 0.5], [-0.34, 0.24], [-0.22, 0.14], [-0.22, -0.5], [0.22, -0.5], [0.22, 0.14], [0.34, 0.24], [0.34, 0.5], [0.2, 0.5], [0.2, 0.36], [0.08, 0.36], [0.08, 0.5], [-0.08, 0.5], [-0.08, 0.36], [-0.2, 0.36], [-0.2, 0.5]]), GOLD, 0.03, 0.035, 0.01, false)
			b.xf = base * at(0, -0.5, 0, 1.0, 0.03)
			sticker(b, gothic2(0.09, 0.34), LAPIS, 0.0, 0.02, 0.005, false)
		"heart":
			sticker(b, heart2(0.5), CRIMSON, 0.045, 0.04, 0.01, false)
			b.xf = base * at(-0.2, 0.2, 0.5, 1.0, 0.03)
			sticker(b, disc2(0.09, 10, 0.55), IVORY, 0.0, 0.0, 0.004, false)
		"lion":
			b.xf = base * at(0, 0, 0, 0.62)
			_lion(b, b.xf)
		"chevron":
			for k in 2:
				b.xf = base * at(0, 0.12 - 0.36 * float(k), 0, 1.0, 0.004 * float(k))
				sticker(b, mirrored([[0, 0.34], [0.5, 0.0], [0.5, -0.2], [0, 0.12]]), GOLD, 0.03, 0.03, 0.01, false)


## A heater shield (about 1.7 wide, 2 high, its middle at the origin), the same from both
## sides: a gold hem, a field parted in two tones, rivets and a charge.
static func shield(key: String, field: Dictionary = LAPIS, hem: Dictionary = GOLD, mark := "cross") -> Mesh:
	return keep("df_shield_" + key, func():
		var b := _new()
		_shield(b, Transform3D.IDENTITY, field, hem, mark)
		_shield(b, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.18)), field, hem, mark)
		return b.commit())


static func _shield(b: K.Build, base: Transform3D, field: Dictionary, hem: Dictionary, mark: String) -> void:
	var outline := shield2(0.84, 1.62)
	b.xf = base * at(0, 0, 0, 1.0, -0.09)
	sticker(b, outline, STEEL, 0.06, 0.075, 0.012, true)
	b.xf = base
	sticker(b, outline, hem, 0.05, 0.06, 0.016, false)
	var inner: PackedVector2Array = _grown(outline, -0.15)[0]
	b.xf = base * at(0, 0, 0, 1.0, 0.04)
	sticker(b, inner, field, 0.0, 0.03, 0.01, false)
	var deep := {"hi": field.lo, "lo": field.edge, "edge": field.edge, "ink": field.edge}
	for q in [[[0, 0.1], [2, 0.1], [2, 2], [0, 2]], [[-2, -2], [0, -2], [0, 0.1], [-2, 0.1]]]:
		for part: PackedVector2Array in Geometry2D.intersect_polygons(inner, poly(q)):
			b.xf = base * at(0, 0, 0, 1.0, 0.065)
			sticker(b, part, deep, 0.0, 0.0, 0.004, false)
	for spot in [[-0.72, 0.68], [0.72, 0.68], [0, 0.76], [-0.74, 0.0], [0.74, 0.0], [0, -0.99]]:
		b.xf = base * at(spot[0], spot[1], 0, 1.0, 0.05)
		sticker(b, disc2(0.055, 8), IVORY, 0.0, 0.025, 0.008, false)
	if mark != "":
		_mark(b, mark, base * at(0, 0.06, 0, 1.0, 0.085))


## A tall wall shield (a pavise): 1 wide, 2.1 high, its foot at the origin.
static func pavise(key: String, field: Dictionary = LAPIS, hem: Dictionary = GOLD) -> Mesh:
	return keep("df_pavise_" + key, func():
		var b := _new()
		_pavise(b, Transform3D.IDENTITY, field, hem)
		return b.commit())


static func _pavise(b: K.Build, base: Transform3D, field: Dictionary, hem: Dictionary) -> void:
	var outline := mirrored([[0, 2.16], [0.36, 2.06], [0.52, 1.88], [0.52, 0.06], [0.44, 0.0], [0, 0.0]])
	b.xf = base * at(0, 0, 0, 1.0, -0.07)
	sticker(b, outline, STEEL, 0.05, 0.05, 0.012, true)
	b.xf = base
	sticker(b, outline, STEEL, 0.05, 0.05, 0.014, false)
	b.xf = base * at(0, 0, 0, 1.0, 0.035)
	sticker(b, _grown(outline, -0.13)[0], field, 0.0, 0.03, 0.01, false)
	for y in [0.42, 1.62]:
		b.xf = base * at(0, y, 0, 1.0, 0.055)
		sticker(b, poly([[-0.5, -0.08], [0.5, -0.08], [0.5, 0.08], [-0.5, 0.08]]), hem, 0.02, 0.025, 0.008, false)
	b.xf = base * at(0, 1.02, 0, 1.0, 0.06)
	sticker(b, cross2(0.36, 0.42, 0.28, 0.055, 1.9), hem, 0.025, 0.03, 0.01, false)


## Shields standing in a ring of radius 1 with their faces out.
static func shield_ring(key: String, n: int, tall: bool, size: float, field: Dictionary = LAPIS, mark := "") -> Mesh:
	return keep("df_ring_%s%d" % [key, n], func():
		var b := _new()
		for k in n * 2:
			var turn := Transform3D(Basis(Vector3.UP, TAU * float(k / 2) / float(n)), Vector3.ZERO)
			var base := turn * Transform3D(Basis(Vector3.RIGHT, -0.08).scaled(Vector3.ONE * size), Vector3(0, 0, 1))
			if k % 2 == 1: # the same from the inside
				base = base * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.14))
			var tone: Dictionary = field if (k / 2) % 2 == 0 else CRIMSON
			if tall:
				_pavise(b, base, tone, GOLD)
			else:
				_shield(b, base, tone, GOLD, mark)
		return b.commit())


## A lion's head, roaring (about 2 across).
static func _lion(b: K.Build, base: Transform3D) -> void:
	var fur := {"hi": Color("ffe07a"), "lo": Color("ffb02e"), "edge": Color("e07a10"), "ink": Color("5a2208")}
	var mane := {"hi": Color("ff9a3a"), "lo": Color("e2481c"), "edge": Color("a82410"), "ink": Color("4c1008")}
	b.xf = base
	sticker(b, star2(15, 0.82, 1.18, PI / 2, 0.14), mane, 0.06, 0.06, 0.012, false)
	b.xf = base * at(0, 0.02, 0.2, 1.0, 0.03)
	sticker(b, star2(13, 0.7, 0.92, PI / 2, 0.12), {"hi": Color("ffc04a"), "lo": Color("ff7a24"), "edge": mane.lo, "ink": mane.edge}, 0.04, 0.0, 0.01, false)
	for side: float in [-1.0, 1.0]:
		b.xf = base * at(side * 0.5, 0.56, side * -0.4, 1.0, 0.055)
		sticker(b, disc2(0.19, 12), fur, 0.05, 0.045, 0.01, false)
	b.xf = base * at(0, 0, 0, 1.0, 0.085)
	sticker(b, mirrored([[0, 0.6], [0.36, 0.52], [0.54, 0.2], [0.46, -0.16], [0.42, -0.62], [0.2, -0.8], [0, -0.82]]), fur, 0.04, 0.045, 0.012, false)
	# The open mouth with its fangs.
	b.xf = base * at(0, -0.4, 0, 1.0, 0.115)
	sticker(b, mirrored([[0, 0.12], [0.3, 0.16], [0.32, -0.1], [0.2, -0.32], [0, -0.35]]), {"hi": Color("c01830"), "lo": Color("ff5a5a"), "edge": Color("7a0a20"), "ink": Color("4c0810")}, 0.03, 0.03, 0.008, false)
	for side: float in [-1.0, 1.0]:
		b.xf = base * at(side * 0.21, -0.26, 0, 1.0, 0.14)
		sticker(b, poly([[-0.065, 0.03], [0.065, 0.03], [0, -0.22]]), IVORY, 0.0, 0.015, 0.004, false)
		b.xf = base * at(side * 0.16, -0.7, 0, 1.0, 0.14)
		sticker(b, poly([[-0.05, 0], [0.05, 0], [0, 0.16]]), IVORY, 0.0, 0.015, 0.004, false)
		# Eyes under a frown.
		b.xf = base * at(side * 0.25, 0.12, side * 0.22, 1.0, 0.12)
		sticker(b, poly([[-0.13, 0.05], [0.13, 0.05], [0.1, -0.07], [-0.08, -0.08]]), {"hi": Color.WHITE, "lo": Color("fff2a0"), "edge": Color.WHITE, "ink": fur.ink}, 0.0, 0.035, 0.006, false)
		b.xf = base * at(side * 0.23, 0.12, 0, 1.0, 0.135)
		sticker(b, disc2(0.045, 8), {"hi": Color("20100a"), "lo": Color("20100a"), "edge": Color("20100a"), "ink": Color("20100a")}, 0.0, 0.0, 0.004, false)
		b.xf = base * at(side * 0.26, 0.27, side * 0.36, 1.0, 0.13)
		sticker(b, poly([[-0.2, 0.05], [0.2, 0.05], [0.18, -0.03], [-0.18, -0.05]]), mane, 0.0, 0.0, 0.004, false)
	b.xf = base * at(0, -0.14, 0, 1.0, 0.13)
	sticker(b, mirrored([[0, 0.1], [0.17, 0.1], [0.1, -0.05], [0, -0.1]]), {"hi": Color("8a3a2a"), "lo": Color("4c1408"), "edge": fur.ink, "ink": fur.ink}, 0.0, 0.02, 0.006, false)


static func lion() -> Mesh:
	return keep("df_lion", func():
		var b := _new()
		_lion(b, Transform3D.IDENTITY)
		return b.commit())


## A great heart hemmed in gold (2 wide).
static func heart() -> Mesh:
	return keep("df_heart", func():
		var b := _new()
		sticker(b, heart2(1.0), GOLD, 0.07, 0.07, 0.014, true)
		b.xf = at(0, 0, 0, 1.0, 0.035)
		sticker(b, heart2(0.8), {"hi": Color("ff8a94"), "lo": Color("e8203c"), "edge": Color("b00c2c"), "ink": GOLD.ink}, 0.05, 0.03, 0.012, false)
		b.xf = at(-0.36, 0.36, 0.6, 1.0, 0.07)
		sticker(b, disc2(0.17, 12, 0.5), IVORY, 0.0, 0.0, 0.004, false)
		b.xf = at(0, -0.02, 0, 0.9, 0.07)
		sticker(b, poly([[0.1, 0.34], [0.1, 0.1], [0.34, 0.1], [0.34, -0.1], [0.1, -0.1], [0.1, -0.34], [-0.1, -0.34], [-0.1, -0.1], [-0.34, -0.1], [-0.34, 0.1], [-0.1, 0.1], [-0.1, 0.34]]), IVORY, 0.03, 0.035, 0.01, false)
		return b.commit())


## The mark of anger over the head of the dared (1 across).
static func anger() -> Mesh:
	return keep("df_anger", func():
		var b := _new(1.0)
		for k in 4:
			b.xf = at(0, 0, TAU * float(k) / 4.0 + 0.2)
			sticker(b, poly([[0.1, 0.5], [0.1, 0.2], [0.2, 0.1], [0.5, 0.1], [0.5, 0.24], [0.27, 0.27], [0.24, 0.5]]), CRIMSON, 0.03, 0.05, 0.01, true)
		return b.commit())


# ---------------------------------------------------------------------------
# Prints
# ---------------------------------------------------------------------------
## The plan of a star fort (radius 1): a ring wall with six arrowhead bastions, a shield in its court.
static func plan(key := "lapis", wall := GOLD, field := LAPIS) -> Mesh:
	return keep("df_plan_" + key, func():
		var b := _new(0.97)
		for k in 6:
			var a := TAU * (float(k) + 0.5) / 6.0
			b.xf = at(cos(a) * 0.79, sin(a) * 0.79, a - PI / 2, 1.0, 0.012)
			sticker(b, mirrored([[0, 0.21], [0.17, 0.07], [0.1, -0.05], [0, -0.05]]), wall, 0.026, 0.02, 0.006, false)
			b.xf = b.xf * at(0, 0.03, 0, 1.0, 0.012)
			sticker(b, poly([[-0.045, -0.03], [0.045, -0.03], [0, 0.09]]), field, 0.0, 0.01, 0.004, false)
		b.xf = at(0, 0, 0, 1.0, 0.002)
		band(b, 0.74, 0.84, wall, 0.02, 0.016, 0.006, 6 * 8)
		b.xf = at(0, 0, 0, 1.0, 0.004)
		band(b, 0.62, 0.68, field, 0.012, 0.014, 0.006, 48)
		b.xf = at(0, -0.02)
		sticker(b, shield2(0.42, 0.82), field, 0.04, 0.016, 0.006, false)
		b.xf = at(0, 0.0, 0, 1.0, 0.014)
		sticker(b, cross2(0.3, 0.38, 0.24, 0.045, 1.8), wall, 0.016, 0.012, 0.005, false)
		return b.commit())


## The ground broken from its middle (radius 1): dark cracks, embers or light in them.
static func cracks(key: String, pal: Dictionary, arms := 13) -> Mesh:
	return keep("df_cracks_" + key, func():
		var b := _new(1.0)
		for k in arms:
			var a := TAU * (float(k) + 0.45 * K.rand(float(k) * 2.1)) / float(arms)
			var long := (1.0 if k % 2 == 0 else 0.62) * (0.8 + 0.2 * K.rand(float(k) * 4.7))
			var w := 0.62 if k % 2 == 0 else 0.45
			var bend := (K.rand(float(k) * 5.3) - 0.5) * 0.2
			var arm := at(0, 0, a - PI / 2, 1.0, 0.0006 * float(k))
			b.xf = arm
			sticker(b, poly([[-0.07 * w, 0.03], [0.07 * w, 0.03], [0.05 * w + bend, 0.36 * long], [0.13 * w + bend, 0.42 * long], [0.04 * w + bend * 0.2, 0.7 * long], [bend * 1.4, long], [-0.03 * w + bend * 0.2, 0.66 * long], [-0.06 * w + bend, 0.4 * long]]), pal, 0.012, 0.012, 0.005, false)
			if k % 2 == 0:
				b.xf = arm * at(bend + 0.03, 0.4 * long, -0.8 if bend > 0.0 else 0.8, 1.0, 0.0003)
				sticker(b, poly([[-0.025, -0.02], [0.03, -0.02], [0.02, 0.1], [0.03, 0.22], [-0.01, 0.1]]), pal, 0.0, 0.012, 0.005, false)
		b.xf = at(0, 0, 0, 1.0, 0.012)
		sticker(b, star2(9, 0.09, 0.15, 0.0, 0.2), pal, 0.015, 0.014, 0.005, false)
		return b.commit())


# ---------------------------------------------------------------------------
# Masonry
# ---------------------------------------------------------------------------
## A block between two corners, lit from above, with ink along its upper edges.
static func _block(b: K.Build, c: Vector3, h: Vector3, pal: Dictionary) -> void:
	var e := func(x: float, y: float, z: float) -> Vector3: return c + Vector3(x * h.x, y * h.y, z * h.z)
	for f in [[[-1, 0, 1], [1, 0, 1]], [[1, 0, 1], [1, 0, -1]], [[1, 0, -1], [-1, 0, -1]], [[-1, 0, -1], [-1, 0, 1]]]:
		var p: Array = f[0]
		var q: Array = f[1]
		var side: Color = pal.lo if absf(float(p[2]) + float(q[2])) > 1.5 else (pal.lo as Color).lerp(pal.edge, 0.45)
		b.quad(e.call(p[0], -1, p[2]), e.call(q[0], -1, q[2]), e.call(q[0], 0.8, q[2]), e.call(p[0], 0.8, p[2]), side.lerp(pal.edge, 0.35), side)
		b.quad(e.call(p[0], 0.8, p[2]), e.call(q[0], 0.8, q[2]), e.call(q[0], 1, q[2]), e.call(p[0], 1, p[2]), pal.ink, pal.ink)
	b.quad(e.call(-1, 1, 1), e.call(1, 1, 1), e.call(1, 1, -1), e.call(-1, 1, -1), pal.hi, pal.hi)


## A stretch of wall on the circle of radius 1 between two angles, [param h] high, toothed.
static func _wall(b: K.Build, a0: float, a1: float, h: float, thick: float, pal: Dictionary, teeth: int, tooth := 0.3) -> void:
	var steps := maxi(teeth * 2, 4)
	var pt := func(a: float, r: float, y: float) -> Vector3: return Vector3(sin(a) * r, y, cos(a) * r)
	for i in steps:
		var u := lerpf(a0, a1, float(i) / float(steps))
		var v := lerpf(a0, a1, float(i + 1) / float(steps))
		var top := h * (1.0 + tooth) if i % 2 == 0 else h
		for r: float in [1.0, 1.0 - thick]:
			var tone: Color = pal.lo if r == 1.0 else (pal.lo as Color).lerp(pal.edge, 0.4)
			b.quad(pt.call(u, r, 0.0), pt.call(v, r, 0.0), pt.call(v, r, h * 0.14), pt.call(u, r, h * 0.14), pal.ink, pal.edge)
			b.quad(pt.call(u, r, h * 0.14), pt.call(v, r, h * 0.14), pt.call(v, r, h * 0.52), pt.call(u, r, h * 0.52), tone.lerp(pal.edge, 0.25), tone)
			b.quad(pt.call(u, r, h * 0.52), pt.call(v, r, h * 0.52), pt.call(v, r, h * 0.57), pt.call(u, r, h * 0.57), pal.edge, pal.edge)
			b.quad(pt.call(u, r, h * 0.57), pt.call(v, r, h * 0.57), pt.call(v, r, top - h * 0.07), pt.call(u, r, top - h * 0.07), tone, (pal.hi as Color).lerp(tone, 0.35))
			b.quad(pt.call(u, r, top - h * 0.07), pt.call(v, r, top - h * 0.07), pt.call(v, r, top), pt.call(u, r, top), pal.ink, pal.ink)
		b.quad(pt.call(u, 1.0, top), pt.call(v, 1.0, top), pt.call(v, 1.0 - thick, top), pt.call(u, 1.0 - thick, top), pal.hi, pal.hi)
		for w: float in [u, v]:
			b.quad(pt.call(w, 1.0, h * 0.9), pt.call(w, 1.0 - thick, h * 0.9), pt.call(w, 1.0 - thick, top), pt.call(w, 1.0, top), pal.edge, pal.edge)


## A ring of battlements (radius 1, [param h] high) with gaps between its stretches.
static func rampart(key: String, pal: Dictionary, parts := 6, h := 0.2, thick := 0.07, gap := 0.14, teeth := 5) -> Mesh:
	return keep("df_rampart_" + key, func():
		var b := _new(0.8)
		for k in parts:
			var a := TAU * float(k) / float(parts)
			_wall(b, a + gap * 0.5, a + TAU / float(parts) - gap * 0.5, h, thick, pal, teeth)
		return b.commit())


## A round tower, 1 high to its walk and about 0.35 wide, a roof of [param roof] or teeth.
static func _tower(b: K.Build, spot: Vector3, size: Vector3, pal: Dictionary, roof: Dictionary, roofed := true) -> void:
	b.xf = Transform3D(Basis.from_scale(size), spot)
	lathe(b, [[0.0, 0.42, pal.ink], [0.05, 0.42, pal.edge], [0.08, 0.36, pal.edge], [0.4, 0.32, pal.lo], [0.4, 0.33, pal.edge], [0.44, 0.33, pal.edge], [0.44, 0.32, pal.lo], [0.78, 0.31, pal.hi], [0.8, 0.31, pal.ink], [0.83, 0.42, pal.ink], [0.84, 0.42, pal.lo], [0.98, 0.43, pal.hi], [1.0, 0.43, pal.ink], [1.0, 0.0, pal.edge]], 14)
	for k in 8:
		var frame := Transform3D(Basis(Vector3.UP, TAU * float(k) / 8.0), Vector3.ZERO)
		b.xf = Transform3D(Basis.from_scale(size), spot) * frame
		_block(b, Vector3(0, 1.06, 0.37), Vector3(0.09, 0.08, 0.06), pal)
		if k % 2 == 0:
			b.xf = b.xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0.335))
			sticker(b, gothic2(0.055, 0.18), {"hi": Color("3a2a5a"), "lo": Color("1a1236"), "edge": pal.ink, "ink": pal.ink}, 0.0, 0.018, 0.004, false)
	b.xf = Transform3D(Basis.from_scale(size), spot)
	if roofed:
		lathe(b, [[1.0, 0.36, roof.ink], [1.03, 0.4, roof.ink], [1.05, 0.38, roof.edge], [1.3, 0.2, roof.lo], [1.6, 0.03, roof.hi], [1.72, 0.012, GOLD.lo], [1.78, 0.0, GOLD.hi]], 12)
	b.xf = Transform3D.IDENTITY


## The bastion that falls on a foe: a tower 1 high with a shield on its face, banner on top.
static func bastion() -> Mesh:
	return keep("df_bastion", func():
		var b := _new(0.8)
		_tower(b, Vector3.ZERO, Vector3(1.15, 1, 1.15), ROCK, LAPIS, false)
		b.emit = 0.95
		_shield(b, Transform3D(Basis.from_scale(Vector3.ONE * 0.24), Vector3(0, 0.6, 0.42)), LAPIS, GOLD, "cross")
		b.xf = Transform3D.IDENTITY
		b.tube([Vector3(0, 1.0, 0), Vector3(0, 1.72, 0)], [0.02, 0.018], 6, ROCK.ink, ROCK.edge)
		b.xf = at(0.02, 1.68)
		sticker(b, poly([[0, 0], [0.5, -0.06], [0.36, -0.17], [0.5, -0.3], [0, -0.3]]), CRIMSON, 0.02, 0.02, 0.008, true)
		return b.commit())


## A fortress round its court (radius 1, wall 0.2 high): walls, six roofed towers, a gate shield each side.
static func fortress(h := 0.2) -> Mesh:
	return keep("df_fortress", func():
		var b := _new(0.8)
		for k in 6:
			var a := TAU * float(k) / 6.0
			b.xf = Transform3D.IDENTITY
			_wall(b, a + 0.12, a + TAU / 6.0 - 0.12, h, 0.06, ROCK, 5)
			_tower(b, Vector3(sin(a), 0, cos(a)), Vector3(0.3, h * 1.7, 0.3), ROCK, LAPIS if k % 2 == 0 else CRIMSON)
		return b.commit())


## A sod of the ground thrown up: earth below, turf on top, 1 high from the origin.
static func slab(variant := 0) -> Mesh:
	return keep("df_slab%d" % variant, func():
		var b := _new(0.78)
		var n := 5 if variant == 0 else 6
		var ring := func(r: float, y: float, salt: float) -> Array:
			var out := []
			for k in n:
				var a := TAU * float(k) / float(n) + 0.3 * salt
				var far := r * (0.82 + 0.36 * K.rand(float(k) * 2.7 + float(variant) * 5.0 + 1.0))
				out.append(Vector3(sin(a) * far, y, cos(a) * far * 0.85))
			return out
		var rows := [[ring.call(0.2, -0.15, 0.0), STONE.ink], [ring.call(0.42, 0.3, 0.0), STONE.edge], [ring.call(0.5, 0.66, 0.0), STONE.lo], [ring.call(0.52, 0.67, 0.0), TURF.ink], [ring.call(0.54, 0.75, 0.0), TURF.edge], [ring.call(0.55, 0.77, 0.0), TURF.lo], [ring.call(0.5, 0.92, 0.0), TURF.hi]]
		for i in rows.size() - 1:
			for k in n:
				var m := (k + 1) % n
				b.quad(rows[i][0][k], rows[i][0][m], rows[i + 1][0][m], rows[i + 1][0][k], rows[i][1], rows[i + 1][1])
		var top: Array = rows[-1][0]
		for k in n:
			b.tri(top[k], top[(k + 1) % n], Vector3(0, 0.97, 0), TURF.hi, TURF.hi, Color("a9e465"))
		return b.commit())


## A titan's fist of stone knuckles down (2 high from the ground it stands on), a cuff of gold.
static func fist() -> Mesh:
	return keep("df_fist", func():
		var b := _new(0.78)
		var pale := {"hi": Color("fffaea"), "lo": Color("e6cfa2"), "edge": ROCK.edge, "ink": ROCK.ink}
		var dark := {"hi": ROCK.ink, "lo": ROCK.ink, "edge": ROCK.ink, "ink": ROCK.ink}
		# The hand: its back, four fingers rolled under it, the thumb across.
		_block(b, Vector3(0, 0.74, -0.06), Vector3(0.62, 0.4, 0.42), ROCK)
		_block(b, Vector3(0, 0.34, 0.1), Vector3(0.56, 0.3, 0.36), dark)
		for k in 4:
			var x := -0.465 + 0.31 * float(k)
			var drop := 0.03 * absf(float(k) - 1.4)
			_block(b, Vector3(x, 0.62 - drop, 0.36), Vector3(0.135, 0.2, 0.2), pale)
			_block(b, Vector3(x, 0.22, 0.28), Vector3(0.13, 0.2, 0.26), ROCK)
		_block(b, Vector3(0.68, 0.5, 0.18), Vector3(0.13, 0.17, 0.34), pale)
		# The wrist in a cuff of gold, the forearm.
		b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 1.1, -0.06))
		lathe(b, [[0.0, 0.5, GOLD.ink], [0.04, 0.58, GOLD.ink], [0.06, 0.58, GOLD.lo], [0.24, 0.6, GOLD.hi], [0.26, 0.6, GOLD.ink], [0.3, 0.48, GOLD.ink], [0.31, 0.44, ROCK.edge], [0.9, 0.52, ROCK.lo], [1.1, 0.5, ROCK.hi], [1.14, 0.42, ROCK.ink], [1.14, 0.0, ROCK.edge]], 10)
		b.emit = 1.0
		b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 1.76, 0.44))
		sticker(b, star2(8, 0.16, 0.32), FIRE, 0.03, 0.035, 0.01, false)
		return b.commit())


## A ring of briar (radius 1): two twined stems, thorns out, roses.
static func briar() -> Mesh:
	return keep("df_briar", func():
		var b := _new(0.7)
		var n := 48
		for s in 2:
			var path := []
			for i in n + 1:
				var a := TAU * float(i) / float(n)
				var w := a * 5.0 + PI * float(s)
				path.append(Vector3(sin(a) * (1.0 + 0.09 * cos(w)), 0.12 * sin(w), cos(a) * (1.0 + 0.09 * cos(w))))
			b.tube(path, [0.075], 6, THORN.edge if s == 0 else THORN.ink, THORN.lo if s == 0 else THORN.edge)
			for i in range(s, n, 3):
				var p: Vector3 = path[i]
				var out := Vector3(p.x, 0, p.z).normalized()
				var dir := (out + Vector3.UP * (0.7 if (i / 2) % 2 == 0 else -0.35)).normalized()
				b.cone(p, p + dir * 0.36, 0.085, 5, THORN.edge, IVORY.hi)
		b.emit = 0.95
		for k in 6:
			var a := TAU * (float(k) + 0.5) / 6.0
			b.xf = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.4), Vector3(sin(a), 0.08, cos(a)) * 1.14)
			sticker(b, star2(6, 0.13, 0.2), CRIMSON, 0.03, 0.03, 0.01, false)
			b.xf = b.xf * at(0, 0, 0.4, 0.55, 0.028)
			sticker(b, star2(6, 0.13, 0.2), ROSE, 0.0, 0.02, 0.01, false)
		return b.commit())


## A cut diamond standing on its point (radius 1, from y 0 to 2.1): clear facets, bright edges.
static func diamond() -> Mesh:
	return keep("df_diamond", func():
		var b := _new(1.0)
		var sides := 8
		var pt := func(k: int, r: float, y: float, off := 0.0) -> Vector3:
			var a := TAU * (float(k) + off) / float(sides)
			return Vector3(sin(a) * r, y, cos(a) * r)
		var tones := [ICE.hi, ICE.lo, Color.WHITE, SKYLIGHT]
		for k in sides:
			b.alpha = 0.26 + 0.14 * float(k % 2)
			var t: Color = tones[k % 4]
			var u: Color = tones[(k + 1) % 4]
			b.tri(Vector3.ZERO, pt.call(k, 1.0, 1.35), pt.call(k + 1, 1.0, 1.35), t, t, t)
			b.quad(pt.call(k, 1.0, 1.35), pt.call(k + 1, 1.0, 1.35), pt.call(k + 1, 0.66, 1.86), pt.call(k, 0.66, 1.86), u, u)
			b.tri(pt.call(k, 0.66, 1.86), pt.call(k + 1, 0.66, 1.86), Vector3(0, 1.86, 0), t, t, t)
			b.alpha = 1.0
			for e in [[Vector3.ZERO, pt.call(k, 1.0, 1.35)], [pt.call(k, 1.0, 1.35), pt.call(k + 1, 1.0, 1.35)], [pt.call(k, 1.0, 1.35), pt.call(k, 0.66, 1.86)], [pt.call(k, 0.66, 1.86), pt.call(k + 1, 0.66, 1.86)]]:
				b.tube([e[0], e[1]], [0.036, 0.036], 4, LAPIS.lo, ICE.lo)
		return b.commit())

const SKYLIGHT := Color("9ad0ff")


const TEMPLE_GATE := 0.95

## A round temple (radius 1, columns 1 high): seven columns of ivory on two steps, a ring of
## stone and gold over them, open to the sky and, a gate wide, to its front (+Z).
static func temple() -> Mesh:
	return keep("df_temple", func():
		var b := _new(0.75)
		var ivory := {"hi": Color.WHITE, "lo": Color("f2e2c0"), "edge": Color("c89a58"), "ink": Color("5a3a1a")}
		lathe(b, [[0.0, 1.28, ivory.ink], [0.035, 1.28, ivory.lo], [0.05, 1.27, ivory.ink], [0.052, 1.16, ivory.hi], [0.085, 1.16, ivory.lo], [0.1, 1.15, ivory.ink], [0.102, 0.86, ivory.hi]], 32)
		for k in 7:
			var a := lerpf(TEMPLE_GATE, TAU - TEMPLE_GATE, float(k) / 6.0)
			b.xf = Transform3D(Basis.IDENTITY, Vector3(sin(a), 0.09, cos(a)))
			lathe(b, [[0.0, 0.13, ivory.ink], [0.02, 0.13, GOLD.lo], [0.06, 0.12, GOLD.hi], [0.065, 0.085, ivory.ink], [0.09, 0.085, ivory.lo], [0.84, 0.07, ivory.hi], [0.86, 0.08, ivory.ink], [0.9, 0.13, GOLD.lo], [0.95, 0.14, GOLD.hi], [0.96, 0.14, ivory.ink]], 9)
		b.xf = Transform3D.IDENTITY
		var rows := [[1.04, 0.88, ivory.edge], [1.04, 1.12, ivory.ink], [1.06, 1.13, ivory.lo], [1.13, 1.13, ivory.hi], [1.13, 1.14, LAPIS.lo], [1.2, 1.15, LAPIS.hi], [1.2, 1.17, GOLD.ink], [1.22, 1.18, GOLD.lo], [1.27, 1.2, GOLD.hi], [1.28, 1.19, GOLD.ink], [1.28, 0.9, ivory.hi], [1.27, 0.89, GOLD.hi], [1.21, 0.89, GOLD.lo], [1.2, 0.89, GOLD.ink], [1.2, 0.88, ivory.hi], [1.04, 0.88, ivory.lo]]
		var from := TEMPLE_GATE - 0.13
		var pt := func(k: int, row: Array) -> Vector3:
			var a := lerpf(from, TAU - from, float(k) / 26.0)
			return Vector3(sin(a) * float(row[1]), float(row[0]), cos(a) * float(row[1]))
		for k in 26:
			for i in rows.size() - 1:
				b.quad(pt.call(k, rows[i]), pt.call(k + 1, rows[i]), pt.call(k + 1, rows[i + 1]), pt.call(k, rows[i + 1]), rows[i][2], rows[i + 1][2])
		for k: int in [0, 26]: # the two cut ends
			b.quad(pt.call(k, [1.04, 0.88]), pt.call(k, [1.04, 1.13]), pt.call(k, [1.28, 1.19]), pt.call(k, [1.28, 0.9]), ivory.lo, ivory.hi)
		b.emit = 0.95
		for k in 7:
			var a := lerpf(TEMPLE_GATE, TAU - TEMPLE_GATE, float(k) / 6.0)
			b.xf = Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * 0.2), Vector3(sin(a), 0, cos(a)) * 1.05 + Vector3.UP * 1.3)
			sticker(b, mirrored([[0, 1.0], [0.3, 0.55], [0.7, 0.4], [0.75, 0.0], [0, 0]]), GOLD, 0.08, 0.09, 0.03, true)
		return b.commit())


## Two wings for a shield (white, [param tips] at the ends).
static func shield_wings(key: String, tips: Dictionary) -> Mesh:
	return wings("df_" + key, PEARL, tips, [[34.0, 2.3, 0.0]])


# ---------------------------------------------------------------------------
# Beats
# ---------------------------------------------------------------------------
## The gathering of a cast: the fortress plan drawn under the feet, light run in.
static func gather(c: A.Cast, aim: Vector3, duration: float, size: float, key := "lapis", wall := GOLD, field := LAPIS) -> K:
	var r := c.toward(ground(c.origin), ground(aim), duration + 0.1, "Gather", duration)
	if r:
		printed(r, plan(key, wall, field), size, 0.0, duration + 0.1, 0.0, {"scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.08}, Vector3.ZERO, upright(r))
		var fx := bits(c, r)
		fx.gather_in("spark", Vector3.UP * 1.1, 1.3 + size * 0.3, 8, wall, 0.0, maxf(duration, 0.2), 0.26)
		fx.flush()
	return r


## A shield driven forward along +Z from the hero's arm to [param far], its face to the foe.
static func bash(r: K, mesh: Mesh, far: float, size: float, y: float, start: float, hold: float, o := {}) -> void:
	show(r, mesh, Vector3(0, y, 0.35), size, Vector3(0.0, 0, 0), start, hold, {"travel": Vector3(0, 0, maxf(far - 0.35, 0.1)), "tw": Vector2(0, 0.07), "ease": 1, "scale_curve": [0.0, 0.6, 0.07, 1.1, 0.14, 1.0, hold - 0.14, 1.0, hold, 0.4], "fout": 0.1, "priority": 1}.merged(o, true), {"rim": 0.0})


## Stars turning over a stunned head.
static func dizzy() -> Mesh:
	return keep("df_dizzy", func():
		var b := _new()
		for k in 4:
			var turn := Basis(Vector3.UP, TAU * float(k) / 4.0)
			b.xf = Transform3D(turn, turn * Vector3(0, 0, 1))
			sticker(b, star2(5, 0.13, 0.3), GOLD, 0.03, 0.04, 0.01, true)
		return b.commit())


static func struck(c: A.Cast, at_point: Vector3, size: float, key: String, outer: Dictionary, inner: Dictionary, chip_kind := "spark") -> void:
	var r := c.root(at_point, 0.62, "Hit", at_point + Vector3.BACK)
	if r:
		hit(c, r, Vector3.ZERO, size, key, outer, inner, 0.0, chip_kind, 7)


## Slabs of ground thrown up on circles round the root: [[count, radius, height], ...].
static func upheaval(c: A.Cast, r: K, rings: Array, hold := 0.6, step := 0.05) -> void:
	if not r:
		return
	var fx := bits(c, r)
	for v in 2:
		var spots := []
		var late := []
		for i in rings.size():
			var ring: Array = rings[i]
			var n := int(ring[0]) if c.has(1) else int(ring[0]) * 2 / 3
			for k in n:
				if k % 2 != v:
					continue
				var a := TAU * (float(k) + 0.4 * K.rand(float(k) * 1.7 + float(i))) / float(n)
				var out := Vector3(sin(a), 0, cos(a))
				var tall := float(ring[2]) * (0.75 + 0.5 * K.rand(float(k) * 3.1 + float(i)))
				spots.append(Transform3D((Basis(out.cross(Vector3.UP).normalized(), 0.46) * Basis(Vector3.UP, a)).scaled(Vector3(tall * 0.85, tall, tall * 0.85)), out * float(ring[1])))
				late.append(step * float(i) + 0.02 * K.rand(float(k)))
		fx.copies(slab(v), spots, late, hold + 0.4, {"motion": 2, "hold": hold}, "slab%d" % v)
	fx.flush()


## The Defender's basic blow: the shield's edge.
static func basic(field: Node3D, at_point: Vector3, facing: float) -> void:
	var c := cast(field, {"id": "defender_basic"}, at_point, 0.4, null, false)
	var front := Vector3(sin(facing), 0, cos(facing))
	var r := c.toward(ground(at_point), at_point + front, 0.36, "Bash")
	if r:
		bash(r, shield("cross"), 2.3, 0.72, 1.15, 0.0, 0.32)
		silk(r, sweep("bash", -1.1, 1.1, 0.4), Vector3(0, 0.95, 0), Vector3.ONE * 2.1, Vector3.ZERO, LAPIS.lo, PEARL.hi, 0.0, 0.1, 0.18)
