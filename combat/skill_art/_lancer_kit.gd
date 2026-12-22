extends "res://combat/skill_art/_toon_kit.gd"
## The Lancer's forms: white steel and the wind (teal) for the spear arts, crimson and fire
## for the dragon's, gold for the gods' spears: lances, wind blades, hoops torn in the air,
## whirlwinds, fangs, a serpent dragon, war banners. A lance art runs along +Z of its root,
## from the hero's feet, over the skill's true length (reach). Cosmetic only (_toon_kit.gd).
const SKY := {"hi": Color("f2fdff"), "lo": Color("6fd0ff"), "edge": Color("1f86ea"), "ink": Color("123a86")}
const FIRE_SKIN := {"hi": Color("ffc04a"), "lo": Color("ff7a1e"), "edge": Color("e0480e"), "ink": Color("6e1006")}
const SHAFT := Color("4a2c1c")
## A sticker's up (+Y) laid along +Z: face up / standing on its edge.
const LAY := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))
const EDGE := Basis(Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0))


static func _new(emit := 0.88) -> K.Build:
	var b := K.Build.new()
	b.emit = emit
	return b


static func reach(skill: Dictionary, fallback := 5.0) -> float:
	return float((skill.get("pierce", {}) as Dictionary).get("len", fallback))


# ---------------------------------------------------------------------------
# Lances
# ---------------------------------------------------------------------------
static func _head(b: K.Build, base: Transform3D, blade: Dictionary, collar: Dictionary, size := 1.0) -> void:
	for turn in [0.0, PI / 2]:
		var x := base * Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), Vector3.ZERO)
		b.xf = x
		sticker(b, mirrored([[0, 1.35], [0.13, 0.95], [0.27, 0.52], [0.2, 0.2], [0.07, 0.0], [0, 0.0]]), blade, 0.045, 0.045, 0.012, true)
		b.xf = x * at(0, 0.0, 0, 1.0, 0.026)
		sticker(b, mirrored([[0, 1.1], [0.05, 0.6], [0.035, 0.12], [0, 0.1]]), collar, 0.0, 0.0, 0.006, true)
		b.xf = x * at(0, 0.0, 0, 1.0, 0.0)
		sticker(b, mirrored([[0, 0.1], [0.2, 0.12], [0.36, 0.34], [0.34, 0.02], [0.14, -0.16], [0, -0.18]]), collar, 0.035, 0.04, 0.02, true)


## A lance (its butt at the origin, its point at +Y [param long]): shaft, bands, a leaf blade,
## a tassel of [param cloth].
static func lance(key: String, blade: Dictionary, collar: Dictionary, cloth: Dictionary, long := 3.4, head := 1.0, shaft := SHAFT) -> Mesh:
	return keep("ln_lance_" + key, func():
		var b := _new(0.8)
		var neck := long - 1.35 * head
		b.tube([Vector3.ZERO, Vector3(0, neck, 0)], [0.075 * head, 0.065 * head], 8, shaft, shaft.lightened(0.15))
		for y in [0.02, neck * 0.42, neck * 0.5, neck - 0.3 * head]:
			b.tube([Vector3(0, y, 0), Vector3(0, y + 0.1 * head, 0)], [0.115 * head, 0.115 * head], 8, collar.lo, collar.hi)
		b.emit = 0.9
		for k in 3:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * float(k) / 3.0) * Basis(Vector3.RIGHT, PI - 0.4), Vector3(0, neck - 0.12 * head, 0)).scaled_local(Vector3.ONE * head)
			sticker(b, poly([[0.09, 0], [0.15, 0.4], [0.05, 0.62], [0.0, 0.5], [-0.07, 0.66], [-0.15, 0.4], [-0.09, 0]]), cloth, 0.03, 0.03, 0.01, true)
		_head(b, Transform3D(Basis.IDENTITY, Vector3(0, neck, 0)), blade, collar, head)
		return b.commit())


static func steel() -> Mesh:
	return lance("steel", STEEL, TEAL, TEAL)


## The streak a stab leaves: a barbed spike of wind from the origin to +Z 8, two crossed plates.
static func spike(key: String, outer: Dictionary, inner: Dictionary) -> Mesh:
	return keep("ln_spike_" + key, func():
		var b := _new(1.0)
		var shape := mirrored([[0, 8.0], [0.2, 6.9], [0.44, 6.0], [0.26, 5.95], [0.5, 4.5], [0.28, 4.4], [0.44, 2.7], [0.2, 2.6], [0.26, 1.2], [0, 0.4]])
		var core := mirrored([[0, 7.2], [0.13, 5.9], [0.17, 3.6], [0.08, 1.4], [0, 0.9]])
		for turn: Basis in [LAY, EDGE]:
			var size := 1.0 if turn == LAY else 0.62
			var x := Transform3D(turn * Basis.from_scale(Vector3(size, 1, 1)), Vector3.ZERO)
			b.xf = x
			sticker(b, shape, outer, 0.075, 0.06, 0.012, true)
			b.xf = x * at(0, 0, 0, 1.0, 0.03)
			sticker(b, core, inner, 0.0, 0.0, 0.004, true)
			b.xf = x * at(0, 0, 0, 1.0, -0.03)
			sticker(b, core, inner, 0.0, 0.0, 0.004, true)
		return b.commit())


## A hoop torn in the air (radius 1), facing along +Z: an edge of barbs behind the ring.
static func hoop(key: String, pal: Dictionary) -> Mesh:
	return keep("ln_hoop_" + key, func():
		var b := _new(1.0)
		for k in 10:
			var a := TAU * float(k) / 10.0
			b.xf = Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO)
			sticker(b, poly([[0.95, -0.16], [1.3, 0.12], [0.95, 0.12]]), pal, 0.03, 0.03, 0.006, true)
		b.xf = at(0, 0, 0, 1.0, 0.0)
		band(b, 0.8, 1.0, pal, 0.05, 0.05, 0.014, 32, true)
		return b.commit())


## Chevrons lying on the ground pointing along +Z: [param n] of them over a length of 1 each.
static func chevrons(key: String, pal: Dictionary, n := 5) -> Mesh:
	return keep("ln_chevron_%s%d" % [key, n], func():
		var b := _new(0.98)
		for k in n:
			var s := lerpf(0.7, 1.15, float(k) / float(maxi(n - 1, 1)))
			b.xf = Transform3D(LAY, Vector3(0, 0, float(k) + 0.1))
			sticker(b, mirrored([[0, 0.8 * s], [0.62 * s, 0.24 * s], [0.62 * s, -0.08 * s], [0, 0.42 * s]]), pal, 0.05, 0.04, 0.006, false)
		return b.commit())


# ---------------------------------------------------------------------------
# Wind
# ---------------------------------------------------------------------------
## Crescent blades of wind chasing each other round +Y, their backs at radius 1.
static func blades(key: String, pal: Dictionary, n := 3, thick := 0.3, span := 0.86) -> Mesh:
	return keep("ln_blades_%s%d" % [key, n], func():
		var b := _new(1.0)
		var half := []
		var steps := 12
		var shape := PackedVector2Array()
		for i in steps + 1:
			var a := lerpf(-span, span, float(i) / float(steps))
			shape.append(Vector2(cos(a), sin(a)))
		for i in range(steps - 1, 0, -1):
			var f := float(i) / float(steps)
			var a := lerpf(-span, span, f)
			shape.append(Vector2(cos(a), sin(a)) * (1.0 - thick * pow(f, 0.7) * sin(pow(f, 0.7) * PI) * 1.2))
		for k in n:
			b.xf = Transform3D(LAY * Basis(Vector3.BACK, TAU * float(k) / float(n)), Vector3.ZERO)
			sticker(b, shape, pal, 0.03, 0.025, 0.01, true)
		return b.commit())


## A solid ribbon of wind winding up round +Y, from radius [param r0] at the foot to
## [param r1] at height 1: ink, edge, face, edge, ink side by side.
static func twist(key: String, pal: Dictionary, turns := 2.2, w := 0.16, r0 := 0.45, r1 := 1.0, strands := 1) -> Mesh:
	return keep("ln_twist_" + key, func():
		var b := _new(1.0)
		var tones := [pal.ink, pal.edge, pal.lo, pal.hi, pal.ink]
		var cuts := [-0.5, -0.38, -0.12, 0.38, 0.5]
		var n := int(turns * 16.0)
		for s in strands:
			var shift := TAU * float(s) / float(strands)
			var row := func(i: int) -> Array:
				var f := float(i) / float(n)
				var a := shift + TAU * turns * f
				var r := lerpf(r0, r1, pow(f, 1.3))
				var wide := w * pow(sin(clampf(f * 0.94 + 0.03, 0.0, 1.0) * PI), 0.6)
				var out := Vector3(sin(a), 0, cos(a))
				return [out * r + Vector3.UP * f, (Vector3.UP + out * 0.35).normalized() * wide]
			for i in n:
				var p: Array = row.call(i)
				var q: Array = row.call(i + 1)
				for c in 4:
					var l: float = cuts[c] - (0.0 if c > 0 else 0.0)
					var h: float = cuts[c + 1]
					var tone: Color = [pal.ink, pal.edge, pal.lo, pal.hi][c]
					if c == 3:
						b.quad(p[0] + p[1] * h, p[0] + p[1] * (h + 0.1), q[0] + q[1] * (h + 0.1), q[0] + q[1] * h, pal.ink, pal.ink)
					b.quad(p[0] + p[1] * l, p[0] + p[1] * h, q[0] + q[1] * h, q[0] + q[1] * l, tone, tone)
		return b.commit())


## A cone of wind before a charge, its nose at +Z 1 (radius 1 at the back).
static func ram(key: String, pal: Dictionary) -> Mesh:
	return keep("ln_ram_" + key, func():
		var b := _new(1.0)
		for k in 5:
			var turn := TAU * float(k) / 5.0
			var pts := []
			for i in 9:
				var f := float(i) / 8.0
				var a := turn + f * 1.7
				var r := pow(1.0 - f, 0.8)
				pts.append([Vector3(sin(a) * r, cos(a) * r, f), Vector3(cos(a), -sin(a), 0) * r * 0.3])
			for i in 8:
				var p: Array = pts[i]
				var q: Array = pts[i + 1]
				for c in [[-1.15, -1.0, pal.ink], [-1.0, -0.7, pal.edge], [-0.7, 0.5, pal.lo], [0.5, 1.0, pal.hi], [1.0, 1.15, pal.ink]]:
					b.quad(p[0] + p[1] * c[0], p[0] + p[1] * c[1], q[0] + q[1] * c[1], q[0] + q[1] * c[0], c[2], c[2])
		return b.commit())


## A pinwheel of six blades on the ground (radius 1): the stance's print.
static func pinwheel(key: String, pal: Dictionary, mark: Dictionary) -> Mesh:
	return keep("ln_pinwheel_" + key, func():
		var b := _new(0.96)
		band(b, 0.93, 1.0, pal, 0.018, 0.014, 0.006, 56)
		for k in 6:
			b.xf = Transform3D(Basis(Vector3.BACK, TAU * float(k) / 6.0), Vector3.ZERO)
			sticker(b, poly([[0.0, 0.2], [0.3, 0.34], [0.42, 0.6], [0.36, 0.86], [0.2, 0.62], [0.02, 0.46]]), pal, 0.025, 0.018, 0.006, false)
		b.xf = Transform3D.IDENTITY
		for k in 3:
			b.xf = Transform3D(Basis(Vector3.BACK, TAU * float(k) / 3.0), Vector3.ZERO)
			sticker(b, mirrored([[0, 0.32], [0.07, 0.16], [0.045, 0.0], [0, 0.0]]), mark, 0.016, 0.014, 0.006, false)
		return b.commit())


# ---------------------------------------------------------------------------
# The dragon
# ---------------------------------------------------------------------------
## Its head at [param xf] (+Z forward, +Y up), about 1 long.
static func _dragon_head(b: K.Build, xf: Transform3D, pal: Dictionary, crest: Dictionary) -> void:
	b.xf = xf
	b.emit = 0.62
	var x := Vector3.RIGHT
	var y := Vector3.UP
	b.loft([
		[Vector3(0, 0.0, -0.15), x * 0.2, y * 0.2, pal.edge],
		[Vector3(0, 0.05, 0.12), x * 0.34, y * 0.28, pal.lo],
		[Vector3(0, 0.08, 0.38), x * 0.35, y * 0.25, pal.lo],
		[Vector3(0, 0.05, 0.6), x * 0.2, y * 0.15, pal.lo],
		[Vector3(0, 0.05, 0.86), x * 0.18, y * 0.12, pal.hi],
		[Vector3(0, 0.03, 1.0), x * 0.05, y * 0.04, pal.hi]], 10)
	b.loft([
		[Vector3(0, -0.14, 0.12), x * 0.22, y * 0.08, pal.edge],
		[Vector3(0, -0.24, 0.5), x * 0.17, y * 0.06, crest.lo],
		[Vector3(0, -0.28, 0.84), x * 0.08, y * 0.04, crest.hi]], 8)
	b.emit = 1.0
	for side: float in [-1.0, 1.0]:
		# Eyes, brows, nostrils' whiskers, horns, cheek fins.
		b.ball(Vector3(side * 0.27, 0.19, 0.42), Vector3(0.09, 0.1, 0.09), Color("fffbd0"), Color("ffe04a"), 8, 4)
		b.ball(Vector3(side * 0.31, 0.2, 0.48), Vector3(0.04, 0.07, 0.04), pal.ink, pal.ink, 6, 3)
		b.tube(K.Build.bezier(Vector3(side * 0.18, 0.28, 0.2), Vector3(side * 0.36, 0.62, 0.0), Vector3(side * 0.3, 0.8, -0.6), 6), [0.1, 0.095, 0.08, 0.06, 0.04, 0.02, 0.003], 6, IVORY.lo, IVORY.hi)
		b.tube(K.Build.bezier(Vector3(side * 0.14, 0.02, 0.9), Vector3(side * 0.6, 0.1, 0.8), Vector3(side * 0.75, 0.25, 0.05), 6), [0.03, 0.035, 0.03, 0.025, 0.018, 0.01, 0.002], 5, crest.lo, crest.hi)
		for k in 4:
			b.cone(Vector3(side * (0.1 + 0.03 * float(k)), -0.03, 0.9 - 0.14 * float(k)), Vector3(side * (0.11 + 0.03 * float(k)), -0.17, 0.9 - 0.14 * float(k)), 0.035, 4, Color.WHITE, Color.WHITE)
		for k in 3:
			b.xf = xf * Transform3D(Basis(Vector3.BACK, side * (-0.9 - 0.5 * float(k))) * Basis(Vector3.RIGHT, -0.9), Vector3(side * 0.24, 0.05 - 0.05 * float(k), 0.05))
			sticker(b, leaf2(0.62 - 0.08 * float(k), 0.26), crest, 0.035, 0.03, 0.008, true)
		b.xf = xf


## A serpent dragon along [param path] (tail first), [param thick] at its neck: banded body,
## a comb of fins on its back, its head at the end looking on ([param slim]: a long thin tail).
static func serpent(b: K.Build, path: Array, thick: float, pal: Dictionary, crest: Dictionary, head := 2.4, look := Vector3.ZERO, up := Vector3.UP, slim := 0.0) -> void:
	var n := path.size()
	b.emit = 0.6
	b.xf = Transform3D.IDENTITY
	var rings := []
	var sides := 9
	for i in n:
		var f := float(i) / float(n - 1)
		var t: Vector3 = ((path[mini(i + 1, n - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var u := t.cross(up).normalized()
		var w := u.cross(t).normalized()
		var r := thick * (0.12 + 0.95 * pow(sin(clampf(f * 0.62 + 0.03, 0.0, 1.0) * PI), 0.8))
		if slim > 0.0:
			r = thick * (0.06 + 0.94 * smoothstep(0.0, 0.85, f)) # a tail that runs out long and thin
		rings.append([path[i], u * r, w * r, pal.lo if i % 2 == 0 else pal.edge, t, w, r])
	for i in n - 1:
		for j in sides:
			var a0 := TAU * float(j) / float(sides)
			var a1 := TAU * float(j + 1) / float(sides)
			var mid := (a0 + a1) * 0.5
			var belly := sin(mid) < -0.35
			var p: Array = rings[i]
			var q: Array = rings[i + 1]
			var tone: Color = (crest.hi if i % 2 == 0 else crest.lo) if belly else (p[3] as Color).lerp(pal.hi, 0.35 * maxf(sin(mid), 0.0))
			b.quad(p[0] + p[1] * cos(a0) + p[2] * sin(a0), q[0] + q[1] * cos(a0) + q[2] * sin(a0), q[0] + q[1] * cos(a1) + q[2] * sin(a1), p[0] + p[1] * cos(a1) + p[2] * sin(a1), tone, tone)
	b.emit = 0.95
	for i in range(2, n - 1, 2):
		var p: Array = rings[i]
		var t: Vector3 = p[4]
		var w: Vector3 = p[5]
		b.xf = Transform3D(Basis(-t, w, -t.cross(w)), (p[0] as Vector3) + w * float(p[6]) * 0.8)
		var s := float(p[6]) * 2.1
		sticker(b, poly([[-0.38 * s, 0], [0.18 * s, 0.75 * s], [0.38 * s, 0]]), crest, 0.03 * s + 0.01, 0.035 * s, 0.012, true)
	var end: Vector3 = path[n - 1]
	var front := look if look != Vector3.ZERO else (rings[n - 1][4] as Vector3)
	front = front.normalized()
	var side := up.cross(front).normalized()
	_dragon_head(b, Transform3D(Basis(side, front.cross(side).normalized(), front).scaled(Vector3.ONE * thick * head), end), pal, crest)
	b.xf = Transform3D.IDENTITY


## The dragon loosed along +Z, 8 long from nose to tail, swimming.
static func dragon_line(key: String, pal: Dictionary, crest: Dictionary) -> Mesh:
	return keep("ln_dragon_line_" + key, func():
		var b := _new()
		var path := []
		for i in 27:
			var f := float(i) / 26.0
			path.append(Vector3(sin(f * TAU * 1.35) * lerpf(1.15, 0.5, f), 0.25 * cos(f * TAU * 1.35) + 1.25 * smoothstep(0.66, 1.0, f), -7.6 + 7.6 * f))
		serpent(b, path, 0.44, pal, crest, 3.0, Vector3(0.12, -0.15, 1.0), Vector3.UP, 1.0)
		return b.commit())


## The dragon wound round the lancer: it climbs from the ground, its head over one shoulder.
static func dragon_coil(key: String, pal: Dictionary, crest: Dictionary) -> Mesh:
	return keep("ln_dragon_coil_" + key, func():
		var b := _new()
		var path := []
		for i in 45:
			var f := float(i) / 44.0
			var a := -TAU * 1.75 * (1.0 - f) + 0.45
			var r := lerpf(1.55, 1.05, f)
			path.append(Vector3(sin(a) * r, 0.18 + 2.35 * pow(f, 1.35), cos(a) * r))
		serpent(b, path, 0.27, pal, crest, 3.1, Vector3(-0.55, -0.12, 0.75))
		return b.commit())


## One fang, 1 high from the origin, bending towards +X.
static func fang() -> Mesh:
	return keep("ln_fang", func():
		var b := _new(0.75)
		var rings := []
		for i in 9:
			var f := float(i) / 8.0
			var r := 0.18 * pow(1.0 - f, 0.62) + 0.002
			rings.append([Vector3(-0.16 * sin(f * PI) + 0.34 * f * f, f, 0), Vector3(r, 0, 0), Vector3(0, 0, r), Color("e8b070").lerp(Color.WHITE, smoothstep(0.0, 0.55, f)), b.emit, 1.0])
		b.loft(rings, 8)
		b.emit = 0.9
		b.loft([[Vector3(0, -0.05, 0), Vector3(0.27, 0, 0), Vector3(0, 0, 0.27), CRIMSON.ink], [Vector3(-0.03, 0.12, 0), Vector3(0.21, 0, 0), Vector3(0, 0, 0.21), CRIMSON.lo]], 8)
		return b.commit())


## The great hook laid flat, swung from its butt at the origin: shaft along +Z to 1, the bill
## of steel beyond it curling towards -X (its sweep's way), about 1.6 across.
static func hook() -> Mesh:
	return keep("ln_hook", func():
		var b := _new(0.92)
		b.tube([Vector3(0, 0, 0.3), Vector3(0, 0, 3.0)], [0.09, 0.08], 8, SHAFT, SHAFT.lightened(0.2))
		b.tube([Vector3(0, 0, 2.55), Vector3(0, 0, 2.85)], [0.14, 0.14], 8, TEAL.lo, TEAL.hi)
		b.xf = Transform3D(LAY, Vector3(0, 0, 3.0))
		sticker(b, poly([[-0.16, -0.2], [0.16, -0.2], [0.2, 0.3], [0.55, 0.6], [1.05, 0.55], [1.42, 0.2], [1.58, -0.5], [1.86, 0.25], [1.62, 0.92], [1.05, 1.28], [0.45, 1.22], [0.08, 0.98], [-0.14, 1.7], [-0.3, 0.8]]), STEEL, 0.08, 0.07, 0.03, true)
		b.xf = Transform3D(LAY, Vector3(0, 0.075, 3.05))
		sticker(b, disc2(0.15, 10), TEAL, 0.03, 0.03, 0.01, true)
		return b.commit())


## A war banner on its lance (3.6 high, foot at the origin): a cloth of crimson, a gold spearhead on it.
static func banner() -> Mesh:
	return keep("ln_banner", func():
		var b := _new(0.92)
		b.tube([Vector3.ZERO, Vector3(0, 3.1, 0)], [0.065, 0.055], 8, SHAFT, SHAFT.lightened(0.15))
		b.tube([Vector3(-0.8, 2.95, 0.02), Vector3(0.8, 2.95, 0.02)], [0.05, 0.05], 6, GOLD.edge, GOLD.lo)
		_head(b, Transform3D(Basis.IDENTITY, Vector3(0, 3.1, 0)), STEEL, GOLD, 0.62)
		b.xf = at(0, 2.92, 0, 1.0, 0.09)
		sticker(b, mirrored([[0, 0], [0.7, 0.0], [0.74, -1.7], [0.42, -1.4], [0, -2.0]]), CRIMSON, 0.07, 0.045, 0.012, true)
		b.xf = at(0, 1.65, 0, 1.0, 0.13)
		sticker(b, mirrored([[0, 0.95], [0.16, 0.6], [0.3, 0.3], [0.12, 0.18], [0.34, -0.1], [0.12, 0.0], [0.07, -0.35], [0, -0.35]]), GOLD, 0.03, 0.025, 0.01, true)
		return b.commit())


## A valkyrie's helm seen from the front (about 1 high), wings at its temples.
static func helm() -> Mesh:
	return keep("ln_helm", func():
		var b := _new(0.9)
		for side: float in [-1.0, 1.0]:
			for k in 4:
				b.xf = Transform3D(Basis(Vector3.BACK, side * (-0.25 - 0.36 * float(k))) * Basis.from_scale(Vector3(side, 1, 1)), Vector3(side * 0.4, 0.34 - 0.07 * float(k), -0.02 * float(k)))
				sticker(b, feather2(1.2 - 0.2 * float(k), 0.36), PEARL, 0.045, 0.045, 0.008, true)
		b.xf = at(0, 0, 0, 1.0, 0.06)
		sticker(b, mirrored([[0, 0.86], [0.3, 0.78], [0.5, 0.5], [0.52, 0.12], [0.5, -0.3], [0.3, -0.42], [0.26, 0.04], [0.07, 0.06], [0.05, -0.22], [0, -0.26]]), GOLD, 0.055, 0.055, 0.02, true)
		b.xf = at(0, 0.5, 0, 1.0, 0.12)
		sticker(b, star2(4, 0.07, 0.2), SKY, 0.0, 0.03, 0.01, true)
		return b.commit())


## A crack torn in the ground along +Z (8 long), fire in it.
static func rift(key: String, pal: Dictionary) -> Mesh:
	return keep("ln_rift_" + key, func():
		var b := _new(1.0)
		var right := []
		var left := []
		for i in 13:
			var f := float(i) / 12.0
			var w := 0.52 * sin(clampf(f * 0.9 + 0.06, 0.0, 1.0) * PI) + 0.06
			var x := (K.rand(float(i) * 1.7) - 0.5) * 0.5
			right.append(Vector2(x + w * (0.55 + 0.6 * K.rand(float(i) * 3.1)), f * 8.0))
			left.append(Vector2(x - w * (0.55 + 0.6 * K.rand(float(i) * 4.7)), f * 8.0))
		left.reverse()
		var shape := PackedVector2Array(right + left)
		b.xf = Transform3D(LAY, Vector3.ZERO)
		sticker(b, shape, pal, 0.1, 0.09, 0.008, false)
		for k in 8:
			var side := 1.0 if k % 2 == 0 else -1.0
			b.xf = Transform3D(LAY, Vector3.ZERO) * at(side * 0.3, 0.8 + 0.85 * float(k), side * -1.0)
			sticker(b, poly([[-0.12, 0], [0.12, 0], [0.05, 0.5], [0.1, 0.62], [0.0, 1.05], [-0.04, 0.55]]), pal, 0.04, 0.05, 0.008, false)
		return b.commit())


## A flame standing on the origin, 1 high, two crossed plates.
static func fire_tongue() -> Mesh:
	return keep("ln_flame", func():
		var b := _new(1.0)
		for turn in [0.0, PI / 2]:
			b.xf = Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
			sticker(b, flame2(1.0, 0.42), {"hi": FIRE.edge, "lo": FIRE.lo, "edge": FIRE.edge, "ink": FIRE.ink}, 0.05, 0.045, 0.012, true)
			b.xf = b.xf * at(0, 0.02, 0, 0.55, 0.03)
			sticker(b, flame2(1.0, 0.42), {"hi": FIRE.hi, "lo": Color("fffbe0"), "edge": FIRE.hi, "ink": FIRE.hi}, 0.0, 0.0, 0.01, true)
		return b.commit())


## The black sun of the last day (radius 1): a dark disc in a crown of crimson fire.
static func eclipse() -> Mesh:
	return keep("ln_eclipse", func():
		var b := _new(1.0)
		sticker(b, star2(18, 0.72, 1.12, PI / 2, 0.22), CRIMSON, 0.05, 0.04, 0.012, false)
		b.xf = at(0, 0, 0.12, 1.0, 0.03)
		sticker(b, star2(14, 0.7, 0.92, PI / 2, 0.2), FIRE, 0.03, 0.0, 0.012, false)
		b.xf = at(0, 0, 0, 1.0, 0.06)
		sticker(b, disc2(0.64, 36), {"hi": Color("3a0a28"), "lo": Color("160414"), "edge": Color("fff0a0"), "ink": Color("ff9a1e")}, 0.035, 0.03, 0.012, false)
		return b.commit())


## A torn puff of cloud (white, sky below): what a lance of the sky pushes aside.
static func cloud() -> Mesh:
	return keep("ln_cloud", func():
		var b := _new(1.0)
		var puff := PackedVector2Array()
		for p in [[-0.7, 0.0, 0.32], [-0.25, 0.2, 0.42], [0.3, 0.16, 0.4], [0.75, -0.02, 0.28]]:
			var ball := Transform2D(0.0, Vector2(p[0], p[1])) * disc2(float(p[2]), 12)
			puff = ball if puff.is_empty() else Geometry2D.merge_polygons(puff, ball)[0]
		sticker(b, puff, {"hi": Color.WHITE, "lo": Color("bfe6ff"), "edge": Color("7cc0f4"), "ink": Color("2a62b4")}, 0.06, 0.05, 0.012, true)
		return b.commit())


# ---------------------------------------------------------------------------
# Beats
# ---------------------------------------------------------------------------
## The gathering of a stab: the lance drawn back over the shoulder, points of light run in.
static func draw_back(c: A.Cast, aim: Vector3, duration: float, mesh: Mesh, size: float, pal: Dictionary, print_size := 1.2, print_mesh: Mesh = null) -> K:
	var r := c.toward(ground(c.origin), ground(aim), duration + 0.06, "Gather", duration)
	if r:
		printed(r, print_mesh if print_mesh else pinwheel("wind", TEAL, STEEL), print_size, 0.0, duration + 0.06, 3.0, {"scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.05})
		show(r, mesh, Vector3(0.55, 1.35, 0.1 - size * 1.2), size, Vector3(PI / 2, 0, 0), 0.0, duration + 0.02, {"travel": Vector3(0, 0, -0.7), "tw": Vector2(0, duration), "ease": 2, "pop": duration * 0.5, "out": 0.0, "scale_curve": [0.0, 0.3, duration * 0.5, 1.0], "fout": 0.01})
		var fx := bits(c, r)
		fx.gather_in("spark", Vector3(0.4, 1.4, 1.4), 1.6, 8, pal, 0.0, maxf(duration, 0.18), 0.28)
		fx.flush()
	return r


## The stab itself, on a root whose +Z is its line: the lance shoots out over [param far],
## the barbed streak after it, hoops torn one after another. [param o]: size, width, hoops,
## hoop (radius), y, hold, hoop_pal key.
static func stab(c: A.Cast, r: K, far: float, body: Mesh, streak: Mesh, ring: Mesh, o := {}) -> void:
	if not r:
		return
	var size := float(o.get("size", 1.0))
	var y := float(o.get("y", 1.1))
	var fly_time := float(o.get("time", 0.1))
	var hold := float(o.get("hold", 0.34))
	var long := float(o.get("long", 3.4)) * size
	if body:
		show(r, body, Vector3(0, y, -long * 0.5), size, Vector3(PI / 2, 0, 0), 0.0, fly_time + hold * 0.6, {"travel": Vector3(0, 0, far - long * 0.5), "tw": Vector2(0, fly_time), "ease": 2, "scale_curve": [0.0, 1.0], "fout": hold * 0.5, "priority": 2})
	if streak:
		var width := float(o.get("width", 1.0))
		stretch(r, show(r, streak, Vector3(0, y, 0), 1.0, Vector3.ZERO, 0.0, fly_time + hold, {"scale_curve": [0.0, 0.12, fly_time, 1.0], "to": Vector3(0.04, 0.04, 1.0), "fout": 0.06, "priority": 1}), Vector3(width * 1.5, width * 1.5, far / 8.0))
	var n := c.n(1, int(o.get("hoops", 3)) - 1, int(o.get("hoops", 3)))
	if ring and n > 0:
		var spots := []
		var late := []
		for k in n:
			var f := (float(k) + 0.6) / float(n)
			spots.append(Transform3D(Basis(Vector3.BACK, float(k) * 0.7).scaled(Vector3.ONE * float(o.get("hoop", 0.8)) * lerpf(0.75, 1.15, f)), Vector3(0, y, far * f)))
			late.append(fly_time * f)
		var fx := bits(c, r)
		fx.copies(ring, spots, late, fly_time + 0.55, {"motion": 2, "hold": 0.16}, "hoops")
		fx.flush()


## A stab's hit on one foe.
static func struck(c: A.Cast, at_point: Vector3, size: float, key: String, outer: Dictionary, inner: Dictionary, chip_kind := "spark", ring := true) -> void:
	var r := c.root(at_point, 0.62, "Hit", at_point + Vector3.BACK)
	if not r:
		return
	hit(c, r, Vector3.ZERO, size, key, outer, inner, 0.0, chip_kind, 8)
	if ring:
		shock(r, Vector3.UP * -at_point.y, 1.7 * size, outer, 0.02, 0.4)


## Stars turning over a stunned head.
static func dizzy() -> Mesh:
	return keep("ln_dizzy", func():
		var b := _new()
		for k in 4:
			var turn := Basis(Vector3.UP, TAU * float(k) / 4.0)
			b.xf = Transform3D(turn, turn * Vector3(0, 0, 1))
			sticker(b, star2(5, 0.13, 0.3), GOLD, 0.03, 0.04, 0.01, true)
		return b.commit())


## The Lancer's basic stab.
static func basic(field: Node3D, at_point: Vector3, facing: float) -> void:
	var c := cast(field, {"id": "lancer_basic"}, at_point, 0.4, null, false)
	var front := Vector3(sin(facing), 0, cos(facing))
	var r := c.toward(ground(at_point), at_point + front, 0.36, "Stab")
	stab(c, r, 3.6, null, spike("wind", TEAL, PEARL), null, {"width": 0.75, "time": 0.06, "hold": 0.24})
	flash(r, Vector3(0, 1.1, 3.0), 0.8, TEAL, 0.03, 0.16)
