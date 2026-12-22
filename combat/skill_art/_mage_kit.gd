extends RefCounted
## The Mage's language: star runes and true elements. A star circle writes itself at his feet and before
## his staff in every wind-up; then the element itself comes, drawn as what it is: toon fire, standing
## ice, violet-gold thunder, curling water, ghosts, clocks and books of the arcane. Built on _paint.gd;
## used by the Mage's combat/skill_art/<skill id>.gd only.
const P := preload("res://combat/skill_art/_paint.gd")
const A := P.A
const K := P.K
# Palettes, dark to light: ink, deep, body, light, core.
const FIRE := [Color("5c0c08"), Color("cc200e"), Color("ff5c14"), Color("ffb828"), Color("fff6bc")]
const ICE := [Color("123a86"), Color("2f7fe0"), Color("6fc4ff"), Color("cdf1ff"), Color("ffffff")]
const WATER := [Color("083878"), Color("1268cc"), Color("2fb0f4"), Color("a8ecff"), Color("ffffff")]
const STORM := [Color("38187a"), Color("7a48e4"), Color("ffd62c"), Color("fff28c"), Color("ffffff")]
const ARCANE := [Color("2a1064"), Color("6a34dc"), Color("a67cff"), Color("dccdff"), Color("ffffff")]
const VOID := [Color("2c0838"), Color("7c1690"), Color("d63ad2"), Color("ffa0f0"), Color("fff2ff")]
const HOLY := [Color("7a4c0c"), Color("dc9a1c"), Color("ffd048"), Color("fff0a4"), Color("ffffff")]
const ROSE := [Color("7a1c50"), Color("e0529a"), Color("ff9cc8"), Color("ffdcea"), Color("fffbe8")]
const SMOKE := [Color("4a2a24"), Color("7a4a3a"), Color("b07a5a"), Color("e8b888"), Color("fff0d8")]
const NIGHT := [Color("1a1244"), Color("34287c"), Color("5a4cb4"), Color("9a90e4"), Color("ffffff")]
const COLD := {"shadow": Color("6a9ae0"), "glow": Color("f0fbff"), "rim": 0.6}


static func root(c: A.Cast, at: Vector3, target: Vector3, seconds: float, part: String, windup := 0.0) -> K:
	return P.root(c, at, target, seconds, part, windup)


static func hand(c: A.Cast, r: K) -> Vector3:
	return r.to_local(c.hand())


static func struck(parent: Node3D, skill: Dictionary, at: Vector3, pal: Array, size := 0.8, n := 5) -> void:
	P.struck(parent, skill, at, pal, size, n)


# ---------------------------------------------------------------------------
# Runes
# ---------------------------------------------------------------------------
## The star circle on the ground plane, radius 1: two rings, a star of [param n] points and glyphs
## between the rings.
static func rune(c: Array, n := 5, step := 2, w := 0.045, wash := 0.22) -> Mesh:
	return P.keep("m_rune|%s|%d %d %.3f %.2f" % [c.hash(), n, step, w, wash], func() -> Mesh:
		var k := P.Ink.new()
		k.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
		var circle := func(r: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in 65:
				var a := TAU * float(i) / 64.0
				arr.append(Vector3(sin(a) * r, cos(a) * r, k.z))
			return arr
		if wash > 0.0:
			k.band(circle.call(0.97), circle.call(0.0), P.al(c[1], wash), P.al(c[2], wash * 0.55))
		for layer in [[0.013, c[0]], [0.0, c[2]]]:
			var g: float = layer[0]
			k.band(circle.call(1.0), circle.call(1.0 - w - g * 2.0), layer[1], layer[1])
			k.band(circle.call(0.78 + g), circle.call(0.78 - w * 0.6 - g), layer[1], layer[1])
			for i in n:
				var a := TAU * float(i) / float(n)
				var b := TAU * float(i + step) / float(n)
				var p0 := Vector2(sin(a), cos(a)) * 0.77
				var p1 := Vector2(sin(b), cos(b)) * 0.77
				var side := (p1 - p0).normalized().orthogonal() * (w * 0.42 + g)
				k.fill(_ccw(PackedVector2Array([p0 - side, p1 - side, p1 + side, p0 + side])), layer[1])
			for i in n * 2:
				var a := TAU * (float(i) + 0.5) / float(n * 2)
				var at := Vector2(sin(a), cos(a)) * 0.875
				k.fill(P.moved(P.star(4 if i % 2 == 0 else 3, 0.3, 1.0), at, 0.062 + g * 1.4, -a), layer[1] if g > 0.0 else c[3])
		k.band(circle.call(0.992 - w * 0.25), circle.call(0.992 - w * 0.55), c[4], c[4])
		for i in n:
			var a := TAU * float(i) / float(n)
			k.dot(Vector2(sin(a), cos(a)) * 0.77, Vector2.ONE * 0.06, c[0], 12)
			k.dot(Vector2(sin(a), cos(a)) * 0.77, Vector2.ONE * 0.042, c[4], 12)
		return k.done())


static func _ccw(poly: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	return poly


## The mage's wind-up: a star circle opens under him and a smaller one before his staff, power running in.
static func chant(c: A.Cast, r: K, seconds: float, pal: Array, points := 5, radius := 1.7, front := true) -> void:
	if not r:
		return
	P.card(r, rune(pal, points), Vector3.UP * 0.06, radius, 0.0, seconds + 0.02, {}, {"grow": minf(0.22, seconds * 0.6), "from": 0.15, "spin": Vector3(0, 1.6, 0), "fout": 0.02})
	if front:
		P.card(r, rune(pal, points, 2, 0.06, 0.0), Vector3(0, 1.5, 1.1), 0.85, seconds * 0.15, seconds * 0.85 + 0.02, {"roll": -3.0}, {"grow": seconds * 0.4, "from": 0.2, "fout": 0.02, "priority": 1}, Vector3(PI / 2, 0, 0))
	P.gather(r, hand(c, r), 1.6, pal, 0.0, seconds, c.n(3, 7, 10), 0.22)


## The release: the front circle bursts forward off the staff.
static func release(c: A.Cast, r: K, pal: Array, big := 1.0) -> void:
	if not r:
		return
	P.card(r, rune(pal, 5, 2, 0.06, 0.0), Vector3(0, 1.4, 0.9), 0.9 * big, 0.0, 0.34, {"roll": -5.0}, {"scale_curve": [0.0, 0.9, 0.34, 1.7], "travel": Vector3(0, 0, 0.8), "fout": 0.2}, Vector3(PI / 2, 0, 0))
	P.sparks(r, Vector3(0, 1.4, 1.0), 0.26 * big, pal, 0.0, c.n(0, 5, 8), 7.0, Vector3(0, 0.1, 1), 0.5)


# ---------------------------------------------------------------------------
# Drawn things
# ---------------------------------------------------------------------------
## A wailing ghost's skull, front on, radius about 1.
static func skull(c: Array) -> Mesh:
	return P.keep("m_skull|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		k.mane(Vector2(0, 0.08), 9, 0.7, 1.15, c[0], 0.5, 0.2)
		k.mane(Vector2(0, 0.08), 9, 0.66, 1.05, c[2], 0.5, 0.2)
		var head := P.mirror([0.0, -0.78, 0.2, -0.76, 0.3, -0.56, 0.3, -0.34, 0.52, -0.2, 0.62, 0.08, 0.6, 0.4, 0.42, 0.66, 0.18, 0.78, 0.0, 0.8])
		k.inked(head, c[0], 0.05, c[3])
		k.fill(P.moved(P.mirror([0.0, -0.1, 0.36, -0.06, 0.48, 0.14, 0.44, 0.4, 0.28, 0.6, 0.0, 0.68]), Vector2(-0.03, 0.04)), c[4])
		for s in [-1.0, 1.0]:
			var socket := P.pts([s * 0.08, 0.02, s * 0.2, -0.1, s * 0.42, -0.02, s * 0.46, 0.22, s * 0.26, 0.2])
			if s < 0:
				socket.reverse()
			k.fill(socket, c[0])
			k.dot(Vector2(s * 0.29, 0.06), Vector2(0.075, 0.075), c[2], 12)
			k.dot(Vector2(s * 0.29, 0.06), Vector2(0.035, 0.035), c[4], 10)
		k.fill(P.mirror([0.0, -0.16, 0.07, -0.18, 0.0, -0.02]), c[0])
		k.fill(P.mirror([0.0, -0.66, 0.15, -0.62, 0.2, -0.44, 0.17, -0.28, 0.0, -0.26]), c[0])
		for i in 4:
			var x := -0.12 + 0.08 * float(i)
			k.fill(P.pts([x - 0.03, -0.36, x + 0.03, -0.36, x + 0.03, -0.26, x - 0.03, -0.26]), c[4])
		return k.done())


## A curling wave, 1 high, breaking to +X.
static func wave(c: Array) -> Mesh:
	return P.keep("m_wave|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		var body := P.pts([-0.7, 0.0, 0.62, 0.0, 0.42, 0.14, 0.24, 0.32, 0.17, 0.54, 0.25, 0.71, 0.4, 0.71, 0.49, 0.56, 0.6, 0.76, 0.48, 0.97, 0.22, 1.05, -0.06, 0.95, -0.28, 0.7, -0.44, 0.36])
		k.inked(body, c[0], 0.05, c[1])
		k.fill(P.pts([-0.52, 0.03, 0.36, 0.03, 0.18, 0.2, 0.08, 0.46, 0.12, 0.72, 0.27, 0.84, 0.44, 0.82, 0.28, 0.96, -0.03, 0.86, -0.21, 0.6, -0.34, 0.3]), c[2])
		k.fill(P.pts([-0.34, 0.05, 0.02, 0.05, -0.08, 0.3, -0.05, 0.6, 0.06, 0.82, -0.08, 0.7, -0.2, 0.42]), c[3])
		for f in [[0.52, 0.74, 0.12], [0.36, 0.93, 0.13], [0.16, 1.0, 0.1], [0.62, 0.58, 0.08], [0.5, 0.06, 0.1], [0.68, 0.04, 0.07]]:
			k.dot(Vector2(f[0], f[1]), Vector2.ONE * (float(f[2]) + 0.03), c[0], 12)
		for f in [[0.52, 0.74, 0.12], [0.36, 0.93, 0.13], [0.16, 1.0, 0.1], [0.62, 0.58, 0.08], [0.5, 0.06, 0.1], [0.68, 0.04, 0.07]]:
			k.dot(Vector2(f[0], f[1]), Vector2.ONE * float(f[2]), c[4], 12)
		return k.done())


## A snow crystal of radius 1.
static func flake(c: Array) -> Mesh:
	return P.keep("m_flake|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		for layer in [[0.16, c[0]], [0.09, c[4]]]:
			for i in 6:
				var a := TAU * float(i) / 6.0
				var d := Vector2(sin(a), cos(a))
				var o := d.orthogonal()
				k.stroke(PackedVector2Array([Vector2.ZERO, d * 0.5, d * (1.0 if layer[1] == c[4] else 1.06)]), layer[0], layer[1], 0.4, 0.8)
				for s in [-1.0, 1.0]:
					k.stroke(PackedVector2Array([d * 0.5, d * 0.64 + o * s * 0.14, d * 0.8 + o * s * 0.3]), layer[0] * 0.8, layer[1], 0.4, 0.7)
		return k.done())


## The clock face on the ground plane, radius 1 (its hands are apart: clock_hand).
static func clock(c: Array) -> Mesh:
	return P.keep("m_clock|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		k.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
		var circle := func(r: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in 65:
				arr.append(Vector3(sin(TAU * float(i) / 64.0) * r, cos(TAU * float(i) / 64.0) * r, k.z))
			return arr
		k.band(circle.call(0.95), circle.call(0.0), P.al(c[1], 0.3), P.al(c[2], 0.16))
		for layer in [[0.012, c[0]], [0.0, c[2]]]:
			var g: float = layer[0]
			k.band(circle.call(1.0 + g), circle.call(0.925 - g), layer[1], layer[1])
			k.band(circle.call(0.66 + g), circle.call(0.635 - g), layer[1], layer[1])
			for i in 12:
				var a := -TAU * float(i) / 12.0
				var big := i % 3 == 0
				var w := 0.034 if big else 0.02
				for bar in ([-1.0, 1.0] if big else [0.0]):
					k.fill(P.moved(P.pts([bar * 0.045 - w * 0.6 - g, 0.7 - g, bar * 0.045 + w * 0.6 + g, 0.7 - g, bar * 0.045 + w + g, 0.89 + g, bar * 0.045 - w - g, 0.89 + g]), Vector2.ZERO, 1.0, a), layer[1] if g > 0.0 else c[4 if big else 3])
		k.band(circle.call(0.975), circle.call(0.957), c[4], c[4])
		return k.done())


static func clock_hand(c: Array) -> Mesh:
	return P.keep("m_hand|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		k.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
		var shape := P.mirror([0.0, -0.16, 0.05, -0.12, 0.03, 0.0, 0.035, 0.5, 0.12, 0.62, 0.05, 0.72, 0.0, 1.0])
		k.inked(shape, c[0], 0.03, c[3])
		k.dot(Vector2.ZERO, Vector2.ONE * 0.12, c[0], 16)
		k.dot(Vector2.ZERO, Vector2.ONE * 0.085, c[4], 16)
		return k.done())


## An open spell book, front on, about 2 wide, a star written on each page.
static func book(c: Array) -> Mesh:
	return P.keep("m_book|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		var cover := P.mirror([0.0, -0.62, 1.08, -0.5, 1.12, 0.62, 0.0, 0.52])
		k.inked(cover, c[0], 0.06, c[1])
		for s in [-1.0, 1.0]:
			for leaf in [[1.02, -0.06, Color("d8c494")], [0.97, 0.0, Color("fff6dc")]]:
				var w: float = leaf[0]
				var page := P.pts([0.0, -0.52, s * 0.3, -0.42 + leaf[1], s * 0.65, -0.4 + leaf[1], s * w, -0.46 + leaf[1], s * w, 0.6 + leaf[1], s * 0.65, 0.68 + leaf[1], s * 0.3, 0.65 + leaf[1], 0.0, 0.54])
				k.fill(_ccw(page), leaf[2])
			k.fill(P.moved(P.star(5, 0.4, 1.0), Vector2(s * 0.5, 0.2), 0.27), c[0])
			k.fill(P.moved(P.star(5, 0.4, 1.0), Vector2(s * 0.5, 0.2), 0.21), c[2])
			for i in 3:
				var y := -0.12 - 0.1 * float(i)
				k.fill(_ccw(P.pts([s * 0.2, y, s * (0.8 - 0.12 * float(i)), y + 0.01, s * (0.8 - 0.12 * float(i)), y + 0.045, s * 0.2, y + 0.035])), c[1])
		k.fill(P.pts([-0.03, -0.6, 0.03, -0.6, 0.03, 0.54, -0.03, 0.54]), c[0])
		return k.done())


## A crescent moon of radius 1.
static func moon(c: Array) -> Mesh:
	return P.keep("m_moon|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		for layer in [[1.06, 0.72, c[0]], [1.0, 0.78, c[2]], [0.92, 0.9, c[3]]]:
			var out := PackedVector2Array()
			for i in 25:
				var a := lerpf(0.62, TAU - 0.62, float(i) / 24.0)
				out.append(Vector2(cos(a), sin(a)) * float(layer[0]))
			var b0 := out[24]
			var b1 := out[0]
			for i in range(1, 24):
				var t := float(i) / 24.0
				var bulge := sin(t * PI) * float(layer[1])
				out.append(b0.lerp(b1, t) + Vector2(-bulge, 0))
			k.fill(_ccw(out), layer[2])
		for spot in [[-0.8, 0.25, 0.09], [-0.78, -0.2, 0.06], [-0.62, 0.55, 0.05]]:
			k.dot(Vector2(spot[0], spot[1]), Vector2.ONE * float(spot[2]), c[2], 12)
		return k.done())


## A hexagon plate of force, radius 1, in the XY plane, clear in the middle.
static func hex(c: Array) -> Mesh:
	return P.keep("m_hex|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		var six := func(r: float) -> PackedVector3Array:
			var arr := PackedVector3Array()
			for i in 7:
				arr.append(Vector3(sin(TAU * float(i) / 6.0) * r, cos(TAU * float(i) / 6.0) * r, k.z))
			return arr
		k.band(six.call(0.9), six.call(0.0), P.al(c[2], 0.5), P.al(c[3], 0.22))
		k.band(six.call(1.0), six.call(0.8), c[0], c[0])
		k.band(six.call(0.96), six.call(0.84), c[2], c[2])
		k.band(six.call(0.92), six.call(0.88), c[4], c[4])
		k.fill(P.pts([-0.42, 0.1, -0.3, 0.02, 0.12, 0.5, 0.0, 0.58]), P.al(c[4], 0.8))
		return k.done())


## A shaft of light standing on the origin (or laid along +Y), 1 wide, 1 long, inked, on [param planes] planes.
static func ray(c: Array, planes := 2) -> Mesh:
	return P.keep("m_ray|%s|%d" % [c.hash(), planes], func() -> Mesh:
		var k := P.Ink.new()
		for plane in planes:
			k.xf = Transform3D(Basis(Vector3.UP, PI * float(plane) / float(planes)), Vector3.ZERO)
			for layer in [[1.0, c[0]], [0.9, c[1]], [0.76, c[2]], [0.54, c[3]], [0.32, c[4]]]:
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for i in 25:
					var t := float(i) / 24.0
					var hw := 0.5 * float(layer[0]) * (1.0 + 0.03 * sin(t * 31.0 + float(plane))) * minf(1.0, 0.35 + t * 9.0)
					a.append(Vector3(hw, t, 0))
					b.append(Vector3(-hw, t, 0))
				k.band(a, b, layer[1], layer[1])
		return k.done())


# ---------------------------------------------------------------------------
# Solid things
# ---------------------------------------------------------------------------
## A cluster of ice standing on the origin, 1 tall. [param n]: which cut.
static func ice(n := 0) -> Mesh:
	return P.solid("m_ice%d" % n, func() -> Variant:
		var p := P.MK.Part.new()
		var blades := [[Vector3(0, 1.0, 0), 0.15], [Vector3(0.34, 0.62, 0.08), 0.1], [Vector3(-0.3, 0.7, 0.1), 0.11], [Vector3(0.05, 0.5, 0.32), 0.09], [Vector3(-0.08, 0.55, -0.3), 0.09]]
		for i in (5 if n == 0 else 3):
			var tip: Vector3 = blades[i][0]
			var w: float = blades[i][1]
			var foot := Vector3(tip.x * 0.2, -0.1, tip.z * 0.2)
			var neck := foot.lerp(tip, 0.68)
			p.ink(Color("4aa8f4"), 0.6)
			p.tube(foot, foot.lerp(tip, 0.35), w * 0.9, w, 6, 1.0, false)
			p.ink(Color("9adcff"), 0.7)
			p.tube(foot.lerp(tip, 0.35), neck, w, w * 0.86, 6, 1.0, false)
			p.ink(Color("eafaff"), 0.8, 0.2)
			p.tube(neck, tip, w * 0.86, 0.0, 6, 1.0, false)
		return p)


## An icicle, its point at +Y 1 (for P.shower: stood on its point).
static func icicle() -> Mesh:
	return P.planted("m_icicle", func() -> Variant:
		var p := P.MK.Part.new()
		p.ink(Color("eafaff"), 0.8, 0.2)
		p.tube(Vector3(0, 0.0, 0), Vector3(0, 0.22, 0), 0.0, 0.13, 6, 1.0, false)
		p.ink(Color("8ad4ff"), 0.7)
		p.tube(Vector3(0, 0.22, 0), Vector3(0, 0.55, 0), 0.13, 0.1, 6, 1.0, false)
		p.ink(Color("4aa8f4"), 0.6)
		p.tube(Vector3(0, 0.55, 0), Vector3(0, 1.0, 0), 0.1, 0.0, 6, 1.0, false)
		return p, 0.2)


## A burning rock of radius 1: dark crust split by lava.
static func meteor() -> Mesh:
	return P.solid("m_meteor", func() -> Variant:
		var p := P.MK.Part.new()
		p.ink(Color("6a3a2c"), 0.2)
		p.ball(Vector3.ZERO, Vector3.ONE, 10, 7)
		for i in p.v.size():
			var d := p.v[i].normalized()
			p.v[i] = d * (0.88 + 0.2 * sin(d.x * 5.0 + 1.0) * cos(d.y * 4.0 + d.z * 5.0))
		for i in range(0, p.v.size(), 3):
			var mid := (p.v[i] + p.v[i + 1] + p.v[i + 2]).normalized()
			var hot := sin(mid.x * 7.0 + mid.y * 3.0) * cos(mid.z * 6.0 - mid.y * 5.0)
			var col := Color("ff8a1e") if hot > 0.45 else (Color("d8421a") if hot > 0.25 else Color("6a3a2c").lerp(Color("9a5a40"), K.rand(float(i))))
			for j in 3:
				p.c[i + j] = col
				p.g[i + j] = 1.0 if hot > 0.45 else (0.5 if hot > 0.25 else 0.0)
		return p)


## Stands clusters of ice on [param spots].
static func freeze(r: K, spots: Array, size: float, start: float, seconds: float, spread := 0.12, n := 0) -> void:
	if not r:
		return
	var xf := []
	var data := []
	for i in spots.size():
		var s := K.rand(float(i) * 2.3 + size)
		xf.append(Transform3D(Basis(Vector3.UP, s * TAU) * Basis.from_scale(Vector3.ONE * size * (0.7 + 0.55 * K.rand(float(i) * 1.3))), spots[i]))
		data.append(Color(spread * K.rand(float(i) * 3.7), 0, 0, 0))
	P.things(r, ice(n), xf, data, start, seconds, {"motion": 2, "hold": seconds - spread - 0.35}.merged(COLD))


## A great rock on fire falling onto [param at] over [param fall] s, landing at [param land].
static func fall(r: K, at: Vector3, size: float, land: float, seconds: float, from: Vector3) -> void:
	if not r:
		return
	var way := -from
	var opts := {"travel": way, "tw": Vector2(0, seconds), "ease": 1, "fin": 0.04, "fout": 0.02}
	P.card(r, P.comet(FIRE), at + from + Vector3.UP * size * 0.6, Vector3(size * 5.2, size * 6.0, size * 5.2), land - seconds, seconds + 0.02, {}, opts, A.along(way))
	P.thing(r, meteor(), at + from + Vector3.UP * size * 0.7, size, Vector3.ZERO, land - seconds, seconds + 0.02, {"glow": Color("ffd060"), "shadow": Color("8a4a40")}, opts.merged({"spin": Vector3(4, 2, 0), "priority": 1}))


## [param n] waves standing in a ring and breaking outward.
static func breakers(r: K, n: int, radius: float, size: float, start: float, seconds: float) -> void:
	if not r:
		return
	var xf := []
	var data := []
	for i in n:
		var a := TAU * float(i) / float(n)
		# Seen across the ring: each wave leans along the rim, breaking round the pool.
		xf.append(Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * size * (1.0 if i % 2 == 0 else 0.75)), Vector3(sin(a), 0, cos(a)) * radius))
		data.append(Color(0.04 * K.rand(float(i)), K.rand(float(i) * 2.0), 0, 0))
	P.many(r, wave(WATER), xf, data, start, seconds, {"pop": 0.14, "shrink": 0.4}, {"spin": Vector3(0, 1.6, 0)})


## Flakes of snow thrown and drifting.
static func snow(r: K, at: Vector3, radius: float, n: int, start: float, size := 0.28, life := 1.0) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var s := float(i) * 1.37
		var a := TAU * float(i) / float(n) + K.rand(s)
		xf.append(K.card(at + Vector3(sin(a), 0.6 * K.rand(s + 2.0), cos(a)) * radius * (0.4 + 0.6 * K.rand(s + 1.0)), size * (0.7 + 0.6 * K.rand(s + 3.0))))
		data.append(Color(0.15 * K.rand(s + 4.0), K.rand(s + 5.0), 0, 0))
	P.many(r, flake(ICE), xf, data, start, life, {"face": 2, "drift": Vector3(0, 0.7, 0), "sway": 0.6, "roll": 2.0, "pop": 0.08, "shrink": 0.4})


## Spirits (or tongues of any palette) flying out of [param at] in every direction.
static func spirits(r: K, at: Vector3, n: int, pal: Array, start: float, size: float, reach: float, life := 0.6) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := Vector3(sin(a), 0.12 + 0.14 * float(i % 2), cos(a)).normalized()
		xf.append(K.card(at + out * 0.8, size * (0.85 if i % 2 == 0 else 1.15), out))
		data.append(Color(0.03 * float(i % 3), K.rand(float(i)), 0, 0))
	P.many(r, P.comet(pal), xf, data, start, life, {"burst": reach * 3.4, "brake": 3.0, "pop": 0.06, "shrink": 0.4})


## The painted beats inside the storm's and the ray's own sequences (their clocks and hits are theirs).
static func storm_strike(parent: Node3D, at: Vector3, n: int) -> void:
	var c := A.cast(parent, {"id": "thunder_storm"}, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, 0.6, "Strike", at + Vector3.BACK)
	if not r:
		return
	P.card(r, P.bolt(STORM, n % 3, 2), Vector3(0, -1.0, 0), Vector3(7.5, 8.5, 7.5), 0.0, 0.34, {"face": 1, "sweep": 0.04, "near": 0.4}, {"fout": 0.14, "priority": 2, "curves": {"gain": [0.0, 1.5, 0.1, 1.0, 0.14, 1.5, 0.2, 1.0]}})
	P.hit(r, Vector3.ZERO, 1.15, STORM, 0.0, c.n(0, 4, 7))
	P.card(r, P.cracks(STORM, 7, 3 + n % 4), Vector3(0, -0.95, 0), 1.6, 0.0, 0.5, {}, {"grow": 0.05, "from": 0.4, "fout": 0.25, "priority": -1})


## The storm's stage while its sequence runs: a violet deck of cloud and the thunder star on the ground.
static func storm_open(parent: Node3D, at: Vector3, radius: float, seconds: float) -> void:
	var c := A.cast(parent, {"id": "thunder_storm"}, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, seconds, "Deck", at + Vector3.BACK)
	if not r:
		return
	P.card(r, rune(STORM, 6, 2, 0.03, 0.12), Vector3.UP * 0.09, radius, 0.0, seconds, {}, {"grow": 0.4, "from": 0.2, "spin": Vector3(0, 0.35, 0), "fout": 0.4, "priority": -1})
	var xf := []
	var data := []
	var n := c.n(5, 9, 13)
	for i in n:
		var a := TAU * float(i) / float(n)
		var far := radius * (0.3 + 0.55 * K.rand(float(i) * 2.1))
		xf.append(K.card(Vector3(sin(a) * far, 5.2 + 0.5 * K.rand(float(i)), cos(a) * far * 0.7), 1.5 * (0.8 + 0.6 * K.rand(float(i) * 3.0))))
		data.append(Color(0.3 * K.rand(float(i) * 1.3), K.rand(float(i) * 4.0), 0, 0))
	P.many(r, P.puff(NIGHT), xf, data, 0.0, seconds - 0.35, {"face": 2, "pop": 0.25, "shrink": 0.15, "scatter": 0.2})


## A landing of Armageddon: the giant itself ([param giant]) or one of its fragments.
static func doom_strike(parent: Node3D, at: Vector3, radius: float, giant: bool) -> void:
	var c := A.cast(parent, {"id": "armageddon"}, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, 1.2 if giant else 0.7, "Doom", at + Vector3.BACK)
	if not r:
		return
	P.card(r, P.hit_star(FIRE, 13 if giant else 9), Vector3(0, 1.3 if giant else 0.7, 0), 4.0 if giant else 1.7, 0.0, 0.3, {"face": 2, "pop": 0.07, "shrink": 0.5, "life": 0.3, "near": 0.5}, {"priority": 3, "fout": 0.04})
	if giant:
		P.shock(r, Vector3.ZERO, radius, FIRE, 0.0, 0.8, 0.05, 28, 0.12, 0.14)
		P.fires(r, P.circle(c.n(6, 12, 18), radius * 0.62), A.delays(18, 0.08), 1.6, FIRE, 0.04, 0.95)
		P.fires(r, P.circle(c.n(4, 6, 8), radius * 0.3, 0.0, 0.3), A.delays(8, 0.05), 2.4, FIRE, 0.0, 0.8)
		P.dust(r, Vector3.ZERO, radius * 0.4, c.n(0, 8, 12), SMOKE, 0.1, 0.9, 0.9, 6.0)
	else:
		P.fires(r, P.circle(c.n(2, 4, 5), 0.9), A.delays(5, 0.05), 1.2, FIRE, 0.0, 0.55)


static func judgment_strike(parent: Node3D, at: Vector3) -> void:
	var c := A.cast(parent, {"id": "judgment_ray"}, at, 0.0, null, false)
	if c.lv < 0:
		return
	var r := c.root(at, 1.1, "Verdict", at + Vector3.BACK)
	if not r:
		return
	P.card(r, ray(HOLY, 3), Vector3.UP * 0.02, Vector3(1.7, 11.0, 1.7), 0.0, 0.55, {}, {"scale_curve": [0.0, 1.25, 0.08, 1.0, 0.3, 0.95, 0.55, 0.5], "fout": 0.25, "priority": 1})
	P.card(r, rune(HOLY, 8, 3, 0.05, 0.45), Vector3.UP * 0.08, 2.7, 0.0, 1.0, {}, {"grow": 0.1, "from": 0.5, "spin": Vector3(0, 1.2, 0), "fout": 0.35, "priority": -1})
	P.hit(r, Vector3.UP * 1.0, 1.7, HOLY, 0.0, c.n(4, 8, 13))
	P.shock(r, Vector3.ZERO, 3.2, HOLY, 0.0, 0.5, 0.05, 16, 0.16, 0.0)
	P.card(r, P.cracks(HOLY, 8, 3), Vector3.UP * 0.05, 2.4, 0.0, 0.95, {}, {"grow": 0.06, "from": 0.4, "fout": 0.4, "priority": -1})


## The basic attack: a little star of the staff, flying point over point, and the glint where it lands.
static func basic(parent: Node3D, from: Vector3, to: Vector3, seconds: float) -> void:
	var c := A.cast(parent, {"id": "basic"}, from, 0.0, null, false)
	var made := P.fly(c, P.star5(ARCANE), from, to, seconds, 0.56, {"face": 2, "roll": 14.0}, ARCANE, 0.53, {}, true)
	var t: K = made[1]
	if t:
		var path: Vector3 = made[2]
		P.card(t, P.hit_star(ARCANE), path, 0.8, seconds, 0.2, {"face": 2, "pop": 0.05, "shrink": 0.6, "life": 0.2, "near": 0.6}, {"priority": 3, "fout": 0.03})
		P.sparks(t, path, 0.2, ARCANE, seconds, c.n(0, 3, 5), 5.0)
