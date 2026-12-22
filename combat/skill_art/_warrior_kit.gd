extends RefCounted
## The Warrior's language: the lion king's arms. Great blades and crescents, a roaring golden lion,
## a mane of spikes on the ground; lion gold and crimson over cold steel (holy gold for the knight's
## line). Built on _paint.gd; used by the Warrior's combat/skill_art/<skill id>.gd only.
const P := preload("res://combat/skill_art/_paint.gd")
const A := P.A
const K := P.K
const B := preload("res://combat/skill_art/_blade.gd")
const M := preload("res://combat/star_art/_melee.gd")
# Palettes, dark to light: ink, deep, body, light, core.
const GOLD := [Color("7a3408"), Color("d8790e"), Color("ffb01e"), Color("ffdc4e"), Color("fffce6")]
const CRIMSON := [Color("5a0a18"), Color("a81222"), Color("ec2a34"), Color("ff8a3c"), Color("fff2c0")]
const STEEL := [Color("1c2844"), Color("4f638a"), Color("a6bad6"), Color("e4eef9"), Color("ffffff")]
const HOLY := [Color("7a4c0c"), Color("dc9a1c"), Color("ffd048"), Color("fff0a4"), Color("ffffff")]
const FIRE := [Color("560a08"), Color("c61d0e"), Color("ff5610"), Color("ffb224"), Color("fff4b4")]
const FACE := [Color("7a3408"), Color("d8790e"), Color("ffc02e"), Color("ffe06a"), Color("fff6dc")]
const DUST := [Color("7a5a3a"), Color("b08a5c"), Color("d9b988"), Color("f4dfb6"), Color("fff6e0")]
const IVORY := [Color("6a4a2a"), Color("c8a468"), Color("f2ddae"), Color("fff6da"), Color("ffffff")]
const ROCKS := [Color("8f7860"), Color("b39a78"), Color("6e5a48")]


## A cast's root at its origin, +Z towards the foe (or where the warrior faces).
static func root(c: A.Cast, at: Vector3, target: Vector3, seconds: float, part: String, windup := 0.0) -> K:
	var to := target
	if P.A.flat(target - at).length_squared() < 0.04:
		var v := c.visual
		to = at + (v.global_basis.z if is_instance_valid(v) and v.is_inside_tree() else Vector3.BACK)
	return c.toward(at, to, seconds, part, windup)


## The hand's place in the root.
static func hand(c: A.Cast, r: K) -> Vector3:
	return r.to_local(c.hand())


# ---------------------------------------------------------------------------
# Arms
# ---------------------------------------------------------------------------
## The great sword: grip at the origin, point at +Y 1.
static func sword(kind := "steel") -> Mesh:
	return P.solid("w_sword_" + kind, func() -> Variant:
		match kind:
			"crimson": return B.sword(Color("d02430"), Color("ffb224"), Color("ffe27a"), Color("3a1210"), 0.095)
			"holy": return B.sword(Color("f2f4fb"), Color("ffc22e"), Color("ffdf66"), Color("8a4a1c"), 0.1)
			"gold": return B.sword(Color("ffc531"), Color("d8303a"), Color("fff6c8"), Color("6a2410"), 0.09)
		return B.sword(Color("cddaec"), Color("f0a01c"), Color("ffd24a"), Color("6a2a18"), 0.085))


## The lion shield standing on its point, face +Z, 1 tall.
static func shield(kind := "crimson") -> Mesh:
	return P.solid("w_shield_" + kind, func() -> Variant:
		if kind == "royal":
			return M.shield(Color("2a56c8"), Color("ffc22e"), Color("ffe88a"))
		return M.shield(Color("cf2430"), Color("ffc22e"), Color("ffe88a")))


## The painted round shields of the hall, face +Z, and its horned helm.
static func round_shield(n := 0) -> Mesh:
	return P.solid("w_round%d" % n, func() -> Variant:
		return B.round_shield(Color("e03038") if n == 0 else Color("2a5fd0"), Color("fff0c8") if n == 0 else Color("ffc531"), Color("d8902a"), Color("ffd24a")))


static func helm() -> Mesh:
	return P.solid("w_helm", func() -> Variant: return B.horned_helm(Color("ffc42e"), Color("fff4da"), Color("d8792a")))


## A curved ivory fang standing on the origin, 1 tall, bending towards +Z.
static func fang() -> Mesh:
	return P.solid("w_fang", func() -> Variant:
		var p := P.MK.Part.new()
		var line := [Vector3(0, -0.1, 0), Vector3(0, 0.25, -0.08), Vector3(0, 0.55, -0.02), Vector3(0, 0.82, 0.16), Vector3(0, 1.0, 0.38)]
		var wide := [0.19, 0.17, 0.13, 0.075, 0.004]
		for i in 4:
			p.ink(Color("c08a50").lerp(Color("fffbe8"), minf(1.0, 0.45 + float(i) * 0.4)), 0.4)
			p.tube(line[i], line[i + 1], wide[i], wide[i + 1], 7, 1.0, false)
		return p)


## A jagged spike of rock, 1 tall.
static func spike(n := 0) -> Mesh:
	return P.solid("w_spike%d" % n, func() -> Variant:
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 + n
		return P.MK.spike(rng, Color("b39a78"), 0.12))


# ---------------------------------------------------------------------------
# The lion
# ---------------------------------------------------------------------------
## The roaring lion's head, front on, radius about 1. [param mane]: the mane's palette.
static func lion(mane: Array, face := FACE, eyes := Color("fff6c0")) -> Mesh:
	return P.keep("w_lion|%s|%s|%s" % [mane.hash(), face.hash(), eyes.to_html()], func() -> Mesh:
		var k := P.Ink.new()
		var ink: Color = mane[0]
		# The mane: crowns of curling tufts, each lighter towards the face.
		k.mane(Vector2(0, 0.02), 13, 0.76, 1.2, ink, 0.34, 0.0)
		k.mane(Vector2(0, 0.02), 13, 0.73, 1.13, mane[2], 0.34, 0.0)
		k.mane(Vector2(0, 0.02), 13, 0.66, 0.96, mane[1], 0.3, 0.24)
		k.mane(Vector2(0, 0.02), 13, 0.62, 0.9, mane[3], 0.3, 0.24)
		k.mane(Vector2.ZERO, 12, 0.5, 0.72, mane[2], 0.26, 0.05)
		# Ears.
		for s in [-1.0, 1.0]:
			k.dot(Vector2(s * 0.4, 0.5), Vector2(0.18, 0.19), ink)
			k.dot(Vector2(s * 0.4, 0.5), Vector2(0.13, 0.14), face[2])
			k.dot(Vector2(s * 0.41, 0.49), Vector2(0.07, 0.08), mane[1])
		# The face: brow, cheeks, jaw.
		var head := P.mirror([0.0, -0.66, 0.2, -0.62, 0.32, -0.44, 0.46, -0.16, 0.45, 0.16, 0.36, 0.42, 0.16, 0.54, 0.0, 0.5])
		k.inked(head, ink, 0.045, face[2])
		k.fill(P.mirror([0.0, -0.02, 0.14, 0.02, 0.2, 0.3, 0.1, 0.46, 0.0, 0.44]), face[3])
		# The roaring mouth.
		k.fill(P.mirror([0.0, -0.58, 0.17, -0.54, 0.27, -0.36, 0.27, -0.16, 0.0, -0.12]), ink)
		k.fill(P.mirror([0.0, -0.54, 0.14, -0.5, 0.22, -0.34, 0.2, -0.2, 0.0, -0.18]), Color("7a0a18"))
		k.fill(P.mirror([0.0, -0.53, 0.12, -0.49, 0.13, -0.38, 0.0, -0.34]), Color("ff6a6a"))
		# Muzzle over it.
		for s in [-1.0, 1.0]:
			k.dot(Vector2(s * 0.13, -0.12), Vector2(0.17, 0.12), ink)
			k.dot(Vector2(s * 0.13, -0.11), Vector2(0.145, 0.095), face[4])
			# Fangs.
			k.fill(P.pts([s * 0.1, -0.19, s * 0.2, -0.19, s * 0.155, -0.38] if s > 0 else [s * 0.2, -0.19, s * 0.1, -0.19, s * 0.155, -0.38]), Color("fffdf0"))
			k.fill(P.pts([s * 0.07, -0.5, s * 0.15, -0.49, s * 0.12, -0.36] if s > 0 else [s * 0.15, -0.49, s * 0.07, -0.5, s * 0.12, -0.36]), Color("fffdf0"))
		k.fill(P.mirror([0.0, -0.13, 0.1, -0.03, 0.08, 0.04, 0.0, 0.05]), ink)
		# The eyes under an angry brow.
		for s in [-1.0, 1.0]:
			var eye := [s * 0.09, 0.12, s * 0.33, 0.2, s * 0.3, 0.3, s * 0.12, 0.2]
			var shape := P.pts(eye)
			if s < 0:
				shape.reverse()
			k.fill(P.fat(shape, 0.035), ink)
			k.fill(shape, eyes)
			k.dot(Vector2(s * 0.19, 0.2), Vector2(0.03, 0.05), ink, 8)
			var brow := P.pts([s * 0.05, 0.17, s * 0.38, 0.31, s * 0.36, 0.4, s * 0.06, 0.25])
			if s < 0:
				brow.reverse()
			k.fill(brow, mane[1])
		return k.done())


## Three raking claw marks side by side (one crescent mesh each side of the middle one).
static func claw(c: Array, r := 1.0) -> Mesh:
	return P.crescent(c, r, -0.95, 1.05, 0.2, 0.25)


## A cross of four great blades lying on the ground (points outward), each 1 long.
static func cross(c: Array) -> Mesh:
	return P.keep("w_cross|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		var line := [[0.03, 0.03], [0.09, 0.05], [0.11, 0.15], [0.15, 0.15], [0.17, 0.062], [0.5, 0.068], [0.86, 0.06], [1.0, 0.0]]
		for arm in 4:
			k.xf = Transform3D(Basis(Vector3.UP, PI * 0.5 * float(arm)), Vector3.ZERO)
			for layer in [[0.016, 1.0, c[0]], [0.0, 1.0, c[2]], [0.0, 0.62, c[3]], [0.0, 0.22, c[4]]]:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for q in line:
					var w := float(q[1]) * float(layer[1]) + float(layer[0])
					var z := float(q[0]) + (float(layer[0]) * 1.6 if q == line[-1] else 0.0)
					a.append(Vector3(w, 0, z))
					b.append(Vector3(-w, 0, z))
				for i in a.size() - 1:
					for v in [[a[i]], [b[i]], [b[i + 1]], [a[i]], [b[i + 1]], [a[i + 1]]]:
						k.v(v[0], layer[2], (v[0] as Vector3).z)
		return k.done())


# ---------------------------------------------------------------------------
# Beats
# ---------------------------------------------------------------------------
## The wind-up every blade shares: light runs up the raised steel and gathers in it.
static func ready(c: A.Cast, r: K, seconds: float, pal: Array, big := 1.0) -> void:
	if not r:
		return
	var h := hand(c, r)
	P.card(r, P.glint(pal), h + Vector3.UP * 0.35, 0.75 * big, 0.0, seconds, {"face": 2, "roll": 2.5, "pop": 0.1, "life": seconds, "shrink": 0.3}, {"priority": 3})
	P.gather(r, h, 1.5 * big, pal, 0.0, seconds, c.n(4, 7, 10), 0.2 * big)


## One sweep of a blade: a crescent drawn on in [param secs], its tail wiped after it.
static func slash(r: K, pal: Array, at: Vector3, radius: float, angles: Vector3, start: float, secs := 0.07, w := 0.36, a0 := -1.3, a1 := 1.3, torn := 0.5, hold := 4.0) -> void:
	P.card(r, P.crescent(pal, 1.0, a0, a1, w, torn), at, radius, start, secs * (hold + 1.3), {"sweep": secs, "tail": hold}, {"priority": 2, "fout": secs * 1.2}, angles)


## The ground breaks: clefts, rocks thrown, dust.
static func smash(c: A.Cast, r: K, at: Vector3, size: float, pal: Array, start: float, rocks := 12) -> void:
	if not r:
		return
	P.card(r, P.cracks(pal, 8, 5), at + Vector3.UP * 0.05, size, start, 0.95, {}, {"grow": 0.08, "from": 0.3, "fout": 0.4, "priority": -1})
	if c.has(0):
		var key := "w_rocks%d" % rocks
		r.add(P.debris(key, "rock", rocks, 0.1, 0.4, 2.6, 5.0, ROCKS, 0.24, 7), P.BITS, {"life": 0.75, "gravity": 15.0, "piece": 0.24, "floor_y": 0.05, "shrink": 0.75, "spin": 7.0}, at, Vector3.ONE * size * 0.45, Vector3.ZERO, start, 0.85, {"fin": 0.01, "fout": 0.15})
	P.dust(r, at, size * 0.35, c.n(0, 5, 8), DUST, start, 0.42 * sqrt(size * 0.5), 0.55, size)


## A foe struck by an area skill: a small comic star where the blade met him.
static func struck(parent: Node3D, skill: Dictionary, at: Vector3, pal: Array, size := 0.8, n := 5) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, 0.5, "Hit", at + Vector3.BACK)
	if r:
		P.hit(r, Vector3.ZERO, size, pal, 0.0, c.n(0, n - 2, n))


## A great sword driven into the ground at [param at]: [param fall] seconds of fall ending at [param land].
static func plunge(r: K, kind: String, at: Vector3, size: float, land: float, stay: float, lean := Vector3.ZERO, fall := 0.1, from := 6.0) -> void:
	if not r:
		return
	# The point is at +Y 1: hung upside down, its point [size] below its grip.
	var basis := Basis.from_euler(lean) * Basis(Vector3.RIGHT, PI)
	var grip := at + basis * Vector3(0, -size * 0.86, 0)
	var up := basis * Vector3(0, -from, 0)
	P.thing(r, sword(kind), grip + up, size, basis.get_euler(), maxf(0.0, land - fall), fall + stay, {"glow": Color("fff0b0")}, {"travel": -up, "tw": Vector2(0, fall), "ease": 1, "fin": 0.01, "fout": 0.22})


## A fence of champions' swords round [param at], open towards the camera. [param delay] < 0: already standing.
static func arena(c: A.Cast, r: K, at: Vector3, radius: float, start: float, secs: float, delay: float) -> void:
	if not r:
		return
	for k in 2:
		var xf := []
		var data := []
		var spots := P.halo(r, c.n(6, 10, 14), radius, 0.7)
		for i in range(k, spots.size(), 2):
			var out: Vector3 = (spots[i] as Vector3).normalized()
			var size := 2.7 if k == 0 else 2.2
			xf.append(Transform3D(Basis(Vector3.UP, atan2(out.x, out.z)) * Basis(Vector3.RIGHT, PI - 0.12 + 0.2 * K.rand(float(i))) * Basis.from_scale(Vector3.ONE * size), at + (spots[i] as Vector3) + Vector3.UP * size * 0.82))
			data.append(Color(delay if delay < 0.0 else 0.012 * float(i), 0, 0, 0))
		P.things(r, sword("gold" if k == 0 else "steel"), xf, data, start, secs, {"motion": 1, "flight": 0.12, "travel": 5.0, "hold": secs} if delay >= 0.0 else {}, {"fout": 0.02 if delay >= 0.0 else 0.35})


## The basic attack: steel-gold crescents left and right, every third one crimson and wider, and the cut
## it leaves on the foe.
static func basic(parent: Node3D, at: Vector3, facing: float, to: Vector3, combo: int) -> void:
	var c := A.cast(parent, {"id": "basic"}, at, 0.0, null, false)
	if c.lv < 0:
		return
	var ahead := Vector3(sin(facing), 0, cos(facing))
	var r := c.toward(at, at + ahead, 0.4, "Swing")
	if not r:
		return
	var third := combo % 3 == 2
	var way := 1.0 if combo % 2 == 0 else -1.0
	var pal: Array = CRIMSON if third else GOLD
	slash(r, pal, Vector3(0, 0.95, 0), 1.85 if third else 1.55, Vector3(-0.35, 0, way * 0.4), 0.0, 0.055, 0.36, -1.35 * way, 1.35 * way, 0.4, 3.0)
	var foe := r.to_local(to)
	P.cut(r, foe, 2.6 if third else 2.0, pal, -way * 0.6 + (PI if way < 0.0 else 0.0), 0.01, 0.05, 0.16, 0.3)
	P.sparks(r, foe, 0.24, pal, 0.02, c.n(0, 3, 5), 6.0)
