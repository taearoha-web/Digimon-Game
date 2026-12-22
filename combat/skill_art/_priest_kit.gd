extends "res://combat/skill_art/_toon_kit.gd"
## The Priest's forms: a cathedral of saint's gold, ivory and lapis blue (jade where it
## heals): crosses with a halo, stars, doves, angels' wings, a bell, stained glass, the
## hands of God, the scales and the sword of judgement. Cosmetic only (see _toon_kit.gd).
const THUNDER := {"hi": Color("fffde0"), "lo": Color("ffe240"), "edge": Color("f59a0c"), "ink": Color("1c2a86")}


static func _new(emit := 0.88) -> K.Build:
	var b := K.Build.new()
	b.emit = emit
	return b


## A cross before its halo (radius 1): the class's mark.
static func halo_cross() -> Mesh:
	return keep("pr_halo_cross", func():
		var b := _new()
		band(b, 0.56, 0.74, LAPIS, 0.03, 0.03, 0.01, 40, true)
		b.xf = at(0, 0, 0, 1.0, 0.03)
		sticker(b, cross2(1.05, 1.25, 0.86, 0.13, 1.9), GOLD, 0.045, 0.045, 0.01, true)
		b.xf = at(0, 0, 0, 1.0, 0.055)
		sticker(b, star2(4, 0.1, 0.34), IVORY, 0.0, 0.0, 0.01, false)
		return b.commit())


## A four-pointed star of gold with an ivory heart; [param n] of them on an arc of radius 1.
static func stars(n: int, size := 1.0) -> Mesh:
	return keep("pr_stars%d_%.2f" % [n, size], func():
		var b := _new()
		for k in n:
			var a := PI / 2 + (0.0 if n == 1 else lerpf(-1.25, 1.25, float(k) / float(n - 1)))
			var spot := Vector2.ZERO if n == 1 else Vector2(cos(a), sin(a))
			b.xf = at(spot.x, spot.y, 0.0, size)
			sticker(b, star2(4, 0.3, 1.0), GOLD, 0.07, 0.07, 0.01, n == 1)
			b.xf = at(spot.x, spot.y, 0.0, size, 0.03)
			sticker(b, star2(4, 0.16, 0.56), IVORY, 0.0, 0.0, 0.01, false)
		return b.commit())


static func _dove(b: K.Build, xf: Transform3D) -> void:
	b.xf = xf
	sticker(b, mirrored([[0, 0.44], [0.13, 0.34], [0.2, 0.2], [0.42, 0.52], [0.78, 0.78], [1.12, 0.72], [0.98, 0.5], [1.04, 0.38], [0.82, 0.26], [0.84, 0.12], [0.55, 0.02], [0.2, -0.08], [0.3, -0.52], [0.1, -0.44], [0, -0.56]]), PEARL, 0.05, 0.05, 0.01, true)
	b.xf = xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.36, 0.03))
	sticker(b, star2(4, 0.05, 0.13), GOLD, 0.0, 0.0, 0.01, false)


## White doves with their wings up: one, or [param n] on an arc of radius 1.
static func doves(n: int, size := 1.0) -> Mesh:
	return keep("pr_doves%d_%.2f" % [n, size], func():
		var b := _new()
		for k in n:
			var a := PI / 2 + (0.0 if n == 1 else lerpf(-1.3, 1.3, float(k) / float(n - 1)))
			_dove(b, at(0.0 if n == 1 else cos(a), 0.0 if n == 1 else sin(a), 0.0 if n == 1 else (a - PI / 2) * 0.4, size))
		return b.commit())


## The seal under a prayer (radius 1): a gold ring, a cross pattée, four stars between.
static func seal(key := "lapis", ring := LAPIS, mark := GOLD) -> Mesh:
	return keep("pr_seal_" + key, func():
		var b := _new(0.96)
		band(b, 0.9, 1.0, mark, 0.022, 0.014, 0.006, 56)
		band(b, 0.74, 0.86, ring, 0.02, 0.012, 0.006, 48)
		for k in 12:
			var a := TAU * float(k) / 12.0
			b.xf = at(cos(a) * 0.8, sin(a) * 0.8, a, 1.0, 0.014)
			sticker(b, star2(4, 0.014, 0.042), IVORY, 0.0, 0.0, 0.004, false)
		b.xf = at(0, 0)
		sticker(b, cross2(0.68, 0.68, 0.68, 0.075, 2.5), mark, 0.024, 0.014, 0.006, false)
		for k in 4:
			var a := TAU * (float(k) + 0.5) / 4.0
			b.xf = at(cos(a) * 0.45, sin(a) * 0.45, a)
			sticker(b, star2(4, 0.045, 0.15), ring, 0.015, 0.012, 0.006, false)
		return b.commit())


## The seal of the last judgement (radius 1), written over a whole field: thin rings, twelve
## crosses between them, a great cross of glass, so the ground stays readable under it.
static func grand_seal() -> Mesh:
	return keep("pr_grand_seal", func():
		var b := _new(0.96)
		band(b, 0.975, 1.0, GOLD, 0.006, 0.004, 0.004, 80)
		band(b, 0.81, 0.83, LAPIS, 0.005, 0.004, 0.004, 72)
		band(b, 0.4, 0.42, GOLD, 0.005, 0.004, 0.004, 56)
		for k in 12:
			var a := TAU * float(k) / 12.0
			b.xf = at(cos(a) * 0.9, sin(a) * 0.9, a - PI / 2)
			sticker(b, cross2(0.055, 0.065, 0.045, 0.009, 1.9), GOLD, 0.004, 0.004, 0.003, false)
		for k in 4:
			var a := TAU * float(k) / 4.0
			b.xf = Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO)
			sticker(b, poly([[0.05, 0.44], [0.13, 0.78], [0.0, 0.72], [-0.13, 0.78], [-0.05, 0.44]]), GOLD, 0.012, 0.008, 0.004, false, 0.45)
			b.xf = Transform3D(Basis(Vector3.BACK, a + TAU / 8.0), Vector3.ZERO)
			sticker(b, poly([[0.0, 0.44], [0.055, 0.56], [0.0, 0.78], [-0.055, 0.56]]), LAPIS, 0.01, 0.007, 0.004, false, 0.5)
		b.xf = Transform3D.IDENTITY
		for k in 8:
			b.xf = Transform3D(Basis(Vector3.BACK, TAU * float(k) / 8.0), Vector3.ZERO)
			sticker(b, mirrored([[0, 0.38], [0.05, 0.3], [0.0, 0.1]]), GOLD if k % 2 == 0 else LAPIS, 0.008, 0.007, 0.004, false, 0.5)
		return b.commit())


## A rose window (radius 1): petals of stained glass in lapis, rose and jade between leads
## of gold. [param rings] 1 or 2 rings of panes.
static func rose_window(key: String, rings := 2, leaves := 12, glass := 1.0) -> Mesh:
	return keep("pr_rose_" + key, func():
		var b := _new(0.96)
		var tones := [LAPIS, ROSE, LAPIS, VIOLET]
		band(b, 0.94, 1.0, GOLD, 0.014, 0.01, 0.004, 72)
		var r0 := 0.52 if rings > 1 else 0.3
		for k in leaves:
			var a := TAU * float(k) / float(leaves)
			var wide := sin(PI / float(leaves)) * 0.78
			b.xf = Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(cos(a), sin(a), 0) * r0)
			sticker(b, mirrored([[0, 0.4], [wide * 0.75, 0.36], [wide, 0.24], [wide * 0.72, 0.06], [0, 0]]), tones[k % 4], 0.012, 0.012, 0.004, false, glass)
			var m := a + PI / float(leaves)
			b.xf = at(cos(m) * 0.885, sin(m) * 0.885)
			sticker(b, disc2(0.03, 8), GOLD, 0.0, 0.008, 0.004, false)
		if rings > 1:
			b.xf = Transform3D.IDENTITY
			band(b, 0.45, 0.5, GOLD, 0.012, 0.008, 0.004, 56)
			for k in 8:
				var a := TAU * float(k) / 8.0
				b.xf = Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(cos(a), sin(a), 0) * 0.17)
				sticker(b, mirrored([[0, 0.26], [0.07, 0.22], [0.085, 0.14], [0.05, 0.03], [0, 0]]), tones[(k + 1) % 4], 0.01, 0.01, 0.004, false, glass)
		b.xf = at(0, 0, 0, 1.0, 0.006)
		sticker(b, cross2(0.2, 0.2, 0.2, 0.035, 2.0), GOLD, 0.01, 0.01, 0.004, false)
		return b.commit())


## A saint's nimbus standing behind the head (radius 1): a ring, sixteen rays, long and short.
static func nimbus() -> Mesh:
	return keep("pr_nimbus", func():
		var b := _new()
		for k in 16:
			var a := TAU * float(k) / 16.0
			var long := 1.0 if k % 2 == 0 else 0.8
			b.xf = Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(cos(a), sin(a), 0) * 0.5)
			sticker(b, poly([[0.075, 0.0], [0.0, long - 0.5], [-0.075, 0.0]]), GOLD if k % 2 == 0 else FIRE, 0.018, 0.02, 0.008, false)
		b.xf = Transform3D.IDENTITY
		band(b, 0.42, 0.56, LAPIS, 0.03, 0.025, 0.012, 48)
		band(b, 0.32, 0.37, IVORY, 0.012, 0.015, 0.012, 40)
		return b.commit())


## A halo to hang over a head (radius 1 in XY): thin bright gold.
static func halo() -> Mesh:
	return keep("pr_halo", func():
		var b := _new()
		band(b, 0.76, 1.0, GOLD, 0.06, 0.05, 0.012, 40, true)
		return b.commit())


## A hoop round a body (radius 1 round +Y): lapis hemmed in gold, crosses on it.
static func hoop() -> Mesh:
	return keep("pr_hoop", func():
		var b := _new(0.92)
		var h := 0.13
		lathe(b, [[-h, 1.0, GOLD.ink], [-h * 0.82, 1.01, GOLD.ink], [-h * 0.82, 1.01, GOLD.lo], [-h * 0.5, 1.02, GOLD.hi], [-h * 0.5, 1.02, LAPIS.edge], [0, 1.03, LAPIS.lo], [h * 0.5, 1.02, LAPIS.edge], [h * 0.5, 1.02, GOLD.hi], [h * 0.82, 1.01, GOLD.lo], [h * 0.82, 1.01, GOLD.ink], [h, 1.0, GOLD.ink]], 32)
		for k in 8:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * float(k) / 8.0), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.05))
			sticker(b, star2(4, 0.04, 0.13), IVORY, 0.0, 0.02, 0.01, true)
		return b.commit())


## The bell of the last hour: its crown at the origin, 1.55 high, 1 wide at the lip.
static func bell() -> Mesh:
	return keep("pr_bell", func():
		var b := _new(0.45)
		var g: Color = GOLD.lo
		var hi: Color = GOLD.hi
		var e: Color = GOLD.edge
		var ink: Color = GOLD.ink
		lathe(b, [[0.12, 0.02, ink], [0.1, 0.16, e], [-0.02, 0.22, ink], [-0.06, 0.3, e], [-0.2, 0.46, hi], [-0.42, 0.53, g], [-0.46, 0.56, ink], [-0.52, 0.56, ink],
			[-0.52, 0.57, LAPIS.lo, 0.8], [-0.7, 0.6, LAPIS.lo, 0.8], [-0.7, 0.6, ink], [-0.75, 0.61, ink], [-0.76, 0.61, hi], [-1.05, 0.7, g], [-1.28, 0.86, e], [-1.36, 0.96, hi], [-1.5, 1.02, g], [-1.52, 1.03, ink], [-1.57, 1.02, ink], [-1.55, 0.9, ink]], 22)
		b.emit = 0.6
		lathe(b, [[-1.35, 0.03, ink], [-1.55, 0.05, ink], [-1.6, 0.16, e], [-1.74, 0.2, g], [-1.86, 0.12, e], [-1.88, 0.01, ink]], 10)
		b.emit = 0.95
		for k in 4:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * float(k) / 4.0), Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, -0.28), Vector3(0, -0.98, 0.72))
			sticker(b, cross2(0.2, 0.24, 0.17, 0.035, 1.9), IVORY, 0.0, 0.025, 0.012, false)
		b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0))
		band(b, 0.07, 0.14, GOLD, 0.0, 0.03, 0.01, 16, true)
		return b.commit())


## Six tall panes of stained glass standing in a ring of radius 1 (translucent, leads of gold).
static func glass_ring(n := 6, h := 1.35) -> Mesh:
	return keep("pr_glass%d_%.2f" % [n, h], func():
		var b := _new(0.95)
		var tones := [LAPIS, ROSE, JADE]
		for k in n:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * (float(k) + 0.5) / float(n)), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.0))
			var shape := gothic2(0.36, h)
			var pal: Dictionary = tones[k % 3]
			b.alpha = 0.6
			_fill(b, [shape], 0.0, pal.lo, pal.hi, 0.0, h)
			b.alpha = 1.0
			for face: float in [1.0, -1.0]:
				_hem(b, shape, 0.028, GOLD.ink, 0.006 * face)
				_hem(b, gothic2(0.335, h - 0.04), 0.045, GOLD.lo, 0.012 * face)
			b.quad(Vector3(-0.32, h * 0.34, 0.01), Vector3(0.32, h * 0.34, 0.01), Vector3(0.32, h * 0.37, 0.01), Vector3(-0.32, h * 0.37, 0.01), GOLD.lo, GOLD.lo)
			var base := b.xf
			b.xf = base * at(0, h * 0.62, 0, 1.0, 0.014)
			sticker(b, cross2(0.2, 0.24, 0.16, 0.03, 2.0), IVORY, 0.0, 0.02, 0.006, true)
		return b.commit())


## A hand of God seen from its palm (about 2 high, fingers up, thumb towards +X), its cuff
## of lapis and gold at the origin.
static func _hand(b: K.Build, side: float) -> void:
	var skin := {"hi": Color("fffdf0"), "lo": Color("ffd98a"), "edge": Color("f0a63c"), "ink": Color("7c4210")}
	var base := b.xf * Transform3D(Basis.IDENTITY.scaled(Vector3(side, 1, 1)), Vector3.ZERO)
	b.xf = base
	var z := 0.0
	for f in [[0.33, 1.02, 0.62, -0.2], [0.12, 1.1, 0.78, -0.06], [-0.1, 1.08, 0.74, 0.06], [-0.31, 0.98, 0.56, 0.2]]:
		z += 0.012
		b.xf = base * at(f[0], float(f[1]) - 0.16, f[3], 1.0, z)
		sticker(b, mirrored([[0, float(f[2]) + 0.16], [0.07, float(f[2]) + 0.12], [0.105, float(f[2])], [0.12, 0.3], [0.12, 0.0], [0, -0.04]]), skin, 0.022, 0.03, 0.01, true)
	b.xf = base * at(0.36, 0.5, -0.85, 1.0, z + 0.012)
	sticker(b, mirrored([[0, 0.62], [0.08, 0.57], [0.125, 0.42], [0.14, 0.1], [0, -0.1]]), skin, 0.022, 0.03, 0.01, true)
	b.xf = base * at(0, 0, 0, 1.0, z + 0.03)
	sticker(b, mirrored([[0, 1.06], [0.3, 1.02], [0.45, 0.9], [0.46, 0.6], [0.34, 0.3], [0.27, 0.12], [0, 0.1]]), skin, 0.03, 0.0, 0.01, true)
	b.xf = base * at(0, 0.64, 0, 1.0, z + 0.06)
	sticker(b, star2(8, 0.09, 0.25), GOLD, 0.02, 0.018, 0.008, true)
	b.xf = base * at(0, 0, 0, 1.0, z + 0.05)
	sticker(b, poly([[0.36, 0.22], [0.46, -0.3], [-0.46, -0.3], [-0.36, 0.22]]), LAPIS, 0.03, 0.035, 0.01, true)
	b.xf = base * at(0, 0, 0, 1.0, z + 0.075)
	sticker(b, poly([[0.4, 0.26], [0.42, 0.12], [-0.42, 0.12], [-0.4, 0.26]]), GOLD, 0.02, 0.025, 0.01, true)


static func hands(side: float) -> Mesh:
	return keep("pr_hand%.0f" % side, func():
		var b := _new()
		_hand(b, side)
		return b.commit())


## The sword of judgement: its point at the origin, the blade up +Y to 2.5, the hilt a cross
## with a halo; two crossed plates so it reads from every side.
static func sword() -> Mesh:
	return keep("pr_sword", func():
		var b := _new()
		for turn in [0.0, PI / 2]:
			var base := Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
			b.xf = base
			sticker(b, mirrored([[0, 2.5], [0.19, 2.5], [0.2, 0.55], [0, 0.0]]), IVORY if turn == 0.0 else PEARL, 0.05, 0.045, 0.012, true)
			b.xf = base * at(0, 0, 0, 1.0, 0.0)
		b.xf = at(0, 0, 0, 1.0, 0.036)
		sticker(b, mirrored([[0, 2.4], [0.045, 2.4], [0.04, 0.9], [0, 0.62]]), LAPIS, 0.0, 0.0, 0.006, false)
		b.xf = at(0, 0, 0, 1.0, -0.036)
		sticker(b, mirrored([[0, 2.4], [0.045, 2.4], [0.04, 0.9], [0, 0.62]]), LAPIS, 0.0, 0.0, 0.006, true)
		b.xf = at(0, 2.62)
		band(b, 0.42, 0.54, LAPIS, 0.025, 0.03, 0.02, 36, true)
		b.xf = at(0, 2.6, 0, 1.0, 0.01)
		sticker(b, cross2(0.95, 0.22, 0.82, 0.095, 1.9), GOLD, 0.035, 0.04, 0.03, true)
		b.xf = at(0, 2.6, 0, 1.0, 0.09)
		sticker(b, star2(4, 0.07, 0.24), IVORY, 0.0, 0.0, 0.01, false)
		return b.commit())


## The scales of justice (2 wide): the beam's middle at the origin, the post below it.
static func scales() -> Mesh:
	return keep("pr_scales", func():
		var b := _new()
		sticker(b, mirrored([[0, 0.42], [0.09, 0.3], [0.07, 0.06], [0.05, -1.0], [0.26, -1.12], [0.28, -1.22], [0, -1.22]]), GOLD, 0.02, 0.035, 0.01, true)
		b.xf = at(0, 0, 0, 1.0, 0.03)
		sticker(b, mirrored([[0, 0.1], [0.4, 0.07], [0.95, -0.02], [1.04, 0.04], [1.04, -0.1], [0.92, -0.12], [0.4, -0.05], [0, -0.06]]), GOLD, 0.02, 0.035, 0.01, true)
		for side: float in [-1.0, 1.0]:
			var x := side * 0.98
			for lean: float in [-0.3, 0.3]:
				b.quad(Vector3(x - 0.018, -0.12, 0.02), Vector3(x + 0.018, -0.12, 0.02), Vector3(x + lean + 0.018, -0.72, 0.02), Vector3(x + lean - 0.018, -0.72, 0.02), GOLD.ink, GOLD.ink)
			b.xf = at(x, -0.72, 0, 1.0, 0.03)
			sticker(b, mirrored([[0, 0.02], [0.38, 0.02], [0.3, -0.12], [0.14, -0.2], [0, -0.22]]), GOLD, 0.02, 0.03, 0.01, true)
			b.xf = at(x, -0.58, 0, 1.0, 0.025)
			sticker(b, heart2(0.17) if side < 0.0 else feather2(0.34, 0.2), ROSE if side < 0.0 else PEARL, 0.02, 0.025, 0.01, true)
			b.xf = Transform3D.IDENTITY
		b.xf = at(0, 0.42, 0, 1.0, 0.03)
		sticker(b, star2(4, 0.07, 0.24), IVORY, 0.03, 0.03, 0.01, true)
		return b.commit())


## A crown of gold and jewels, its band at the origin (about 1 high, 1 to each side).
static func crown() -> Mesh:
	return keep("pr_crown", func():
		var b := _new(0.6)
		var points := 8
		lathe(b, [[-0.02, 1.0, GOLD.ink], [0.04, 1.03, GOLD.ink], [0.05, 1.03, GOLD.edge], [0.14, 1.06, GOLD.hi], [0.3, 1.04, GOLD.lo], [0.32, 1.04, GOLD.ink], [0.36, 1.03, GOLD.ink]], 28)
		b.emit = 0.9
		for k in points:
			var frame := Transform3D(Basis(Vector3.UP, TAU * float(k) / float(points)), Vector3.ZERO)
			b.xf = frame * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.3, 1.02))
			sticker(b, mirrored([[0, 0.72 if k % 2 == 0 else 0.5], [0.12, 0.34], [0.34, 0.2], [0.38, 0.0], [0, -0.02]]), GOLD, 0.04, 0.035, 0.01, true)
			b.xf = frame * Transform3D(Basis.IDENTITY, Vector3(0, 0.17, 1.075))
			sticker(b, disc2(0.09, 10), LAPIS if k % 2 == 0 else ROSE, 0.0, 0.03, 0.01, true)
			b.xf = frame * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.98 if k % 2 == 0 else 0.78, 1.12))
			sticker(b, disc2(0.085, 10), IVORY, 0.0, 0.035, 0.01, true)
		return b.commit())


## A thunderbolt: its point at the origin, 5 long up +Y, navy ink round gold.
static func thunder(variant := 0, w := 0.2, forks := 0) -> Mesh:
	return keep("pr_thunder%d_%.2f_%d" % [variant, w, forks], func():
		var b := _new(1.0)
		for k in forks:
			b.xf = at(0.0, 1.6 + 1.3 * float(k), (0.75 if k % 2 == 0 else -0.8) + PI, 1.0, -0.02)
			sticker(b, bolt2(1.3, w * 0.45, 3, float(k) + 2.0), THUNDER, w * 0.12, w * 0.24, 0.01, true)
		b.xf = Transform3D.IDENTITY
		sticker(b, bolt2(5.0, w, 6, float(variant) * 3.7), THUNDER, w * 0.22, w * 0.42, 0.01, true)
		return b.commit())


## A bolt mesh between two points, its flat side to the camera.
static func strike(r: K, mesh: Mesh, from: Vector3, to: Vector3, width: float, start: float, seconds: float) -> void:
	if not r or from.distance_to(to) < 0.1:
		return
	var y := (from - to).normalized()
	var x := y.cross(r.toward_camera() + Vector3.UP * 0.45).normalized()
	var basis := Basis(x, y, x.cross(y).normalized())
	r.add(mesh, K.SOLID, PAINT, to, Vector3(width, from.distance_to(to) / 5.0, 1.0), basis.get_euler(), start, seconds, {"fin": 0.001, "fout": 0.09, "scale_curve": [0.0, 1.0, seconds, 1.0], "priority": 2})


## A crystal of ice standing on the origin: 1 high, six facets of alternating tone.
static func _crystal(b: K.Build, foot: Vector3, top: Vector3, radius: float) -> void:
	var y := (top - foot).normalized()
	var x := y.cross(Vector3.FORWARD).normalized()
	var z := x.cross(y).normalized()
	var tones: Array = [ICE.lo, ICE.hi, ICE.edge, ICE.lo, ICE.hi, ICE.edge]
	var long := foot.distance_to(top)
	for k in 6:
		var a0 := TAU * float(k) / 6.0
		var a1 := TAU * float(k + 1) / 6.0
		var d0 := x * cos(a0) + z * sin(a0)
		var d1 := x * cos(a1) + z * sin(a1)
		var tone: Color = tones[k]
		var low: Color = tone.lerp(ICE.ink, 0.45)
		var p0 := foot + d0 * radius * 0.8
		var p1 := foot + d1 * radius * 0.8
		var q0 := foot + d0 * radius + y * long * 0.66
		var q1 := foot + d1 * radius + y * long * 0.66
		b.quad(p0, p1, q1, q0, low, tone)
		b.tri(q0, q1, top, tone.lerp(Color.WHITE, 0.25), tone.lerp(Color.WHITE, 0.25), Color.WHITE)


static func ice_cluster(variant := 0) -> Mesh:
	return keep("pr_ice%d" % variant, func():
		var b := _new(0.95)
		_crystal(b, Vector3.ZERO, Vector3(0.1 * float(variant) - 0.1, 1.0, 0.05), 0.15)
		_crystal(b, Vector3(0.14, 0, 0.05), Vector3(0.42, 0.62, 0.1), 0.1)
		_crystal(b, Vector3(-0.13, 0, 0.08), Vector3(-0.38, 0.54 + 0.1 * float(variant), 0.18), 0.09)
		_crystal(b, Vector3(0.0, 0, -0.14), Vector3(0.05, 0.5, -0.4), 0.09)
		return b.commit())


## A lance of ice, its point at the origin, 3.4 long.
static func ice_lance() -> Mesh:
	return keep("pr_ice_lance", func():
		var b := _new(0.95)
		_crystal(b, Vector3(0, 2.0, 0), Vector3.ZERO, 0.42)
		_crystal(b, Vector3(0, 1.7, 0), Vector3(0, 3.6, 0), 0.26)
		for k in 6:
			var a := TAU * float(k) / 6.0
			_crystal(b, Vector3(0, 1.75, 0), Vector3(cos(a) * 0.95, 2.35, sin(a) * 0.95), 0.13)
		return b.commit())


## A snowflake (radius 1): six feathered arms and the rim of its circle.
static func snowflake() -> Mesh:
	return keep("pr_snowflake", func():
		var b := _new(0.96)
		band(b, 0.965, 1.0, ICE, 0.01, 0.008, 0.004, 72)
		for k in 6:
			var turn := TAU * float(k) / 6.0
			b.xf = at(0, 0, turn, 1.0, 0.001 * float(k))
			sticker(b, mirrored([[0, 0.93], [0.03, 0.86], [0.022, 0.12], [0, 0]]), ICE, 0.006, 0.01, 0.005, false)
			for j in 3:
				var y := 0.32 + 0.2 * float(j)
				for side: float in [-1.0, 1.0]:
					b.xf = at(0, 0, turn) * at(0, y, side * -0.95, 1.0, 0.002)
					sticker(b, leaf2(0.3 - 0.06 * float(j), 0.045), ICE, 0.006, 0.009, 0.005, false)
			b.xf = at(0, 0, turn + PI / 6.0) * at(0, 0.62)
			sticker(b, star2(4, 0.02, 0.07), PEARL, 0.0, 0.008, 0.005, false)
		return b.commit())


## The gate of heaven: a gothic arch of gold (2 wide, 3 high) with its doors thrown open and
## the blue of another sky between.
static func gate() -> Mesh:
	return keep("pr_gate", func():
		var b := _new()
		sticker(b, gothic2(1.22, 3.3), GOLD, 0.05, 0.05, 0.01, true)
		b.xf = at(0, 0, 0, 1.0, 0.03)
		sticker(b, gothic2(1.0, 2.98), {"hi": Color("d8f6ff"), "lo": Color("3a7cf0"), "edge": Color("1a3aa8"), "ink": GOLD.ink}, 0.06, 0.03, 0.012, true)
		for k in 7:
			b.xf = at((K.rand(float(k)) - 0.5) * 1.3, 0.5 + 1.9 * K.rand(float(k) + 5.0), 0, 1.0, 0.07)
			sticker(b, star2(4, 0.03, 0.12), IVORY, 0.0, 0.0, 0.01, false)
		for side: float in [-1.0, 1.0]:
			b.xf = Transform3D(Basis(Vector3.UP, side * -1.0), Vector3(side * 1.05, 0, 0.05))
			var door := poly([[0, 0], [side * 0.95, 0], [side * 0.95, 1.5], [side * 0.8, 2.0], [side * 0.5, 2.45], [side * 0.1, 2.8], [0, 2.8]])
			sticker(b, door, IVORY, 0.05, 0.05, 0.012, true)
			b.xf = b.xf * at(side * 0.48, 1.1, 0, 1.0, 0.035)
			sticker(b, cross2(0.55, 0.6, 0.34, 0.06, 2.0), GOLD, 0.02, 0.025, 0.01, true)
		b.xf = at(0, 3.3, 0, 1.0, 0.03)
		sticker(b, cross2(0.42, 0.3, 0.3, 0.06, 2.0), GOLD, 0.02, 0.035, 0.01, true)
		return b.commit())


## A small sun of gold on two wings: a seraph's orb.
static func winged_orb() -> Mesh:
	return keep("pr_winged_orb", func():
		var b := _new()
		for side: float in [-1.0, 1.0]:
			for k in 4:
				b.xf = Transform3D(Basis(Vector3.BACK, side * (-0.7 - 0.42 * float(k))) * Basis.from_scale(Vector3(side, 1, 1)), Vector3(side * 0.2, 0.05, -0.01 * float(k)))
				sticker(b, feather2(1.15 - 0.17 * float(k), 0.32), PEARL, 0.04, 0.04, 0.006, true)
		b.xf = at(0, 0, 0, 1.0, 0.03)
		sticker(b, star2(8, 0.36, 0.52), GOLD, 0.04, 0.045, 0.01, true)
		b.xf = at(0, 0, 0, 1.0, 0.06)
		sticker(b, disc2(0.24, 14), IVORY, 0.0, 0.0, 0.01, true)
		return b.commit())


## The gathering every cast of the class shares: its seal at the feet, stars drawn to the hand.
static func gather(c: A.Cast, aim: Vector3, duration: float, size: float, print_key := "lapis", ring := LAPIS, mark := GOLD) -> K:
	var r := c.toward(c.origin, aim, duration + 0.12, "Gather", duration)
	if r:
		printed(r, seal(print_key, ring, mark), size, 0.0, duration + 0.12, 1.4, {"scale_curve": [0.0, 0.1, duration * 0.7, 1.0, duration + 0.12, 1.06], "fout": 0.1}, Vector3.ZERO, upright(r))
		var fx := bits(c, r)
		fx.gather_in("spark", r.to_local(c.hand()), 1.1 + size * 0.2, 8, mark, 0.0, maxf(duration, 0.2), 0.24)
		fx.flush()
	return r


## An open lotus (radius about 1): three tiers of petals, white at heart, rose at the hem.
static func lotus() -> Mesh:
	return keep("pr_lotus", func():
		var b := _new(0.92)
		var petal := {"hi": Color("ffb6d2"), "lo": Color("ffffff"), "edge": Color("f0709e"), "ink": Color("7a2450")}
		for tier in [[8, 1.0, 1.28, 0.62, 0.0], [8, 0.74, 0.9, 0.56, 0.5], [6, 0.46, 0.5, 0.46, 0.25]]:
			for k in int(tier[0]):
				var turn := TAU * (float(k) + float(tier[4])) / float(tier[0])
				b.xf = Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, float(tier[2])), Vector3(0, 0.05, 0) + Basis(Vector3.UP, turn) * Vector3(0, 0, 0.18))
				sticker(b, leaf2(float(tier[1]), float(tier[3])), petal, 0.035, 0.03, 0.01, true)
		return b.commit())


## The holy grail: a cup of gold with lapis jewels, its lip at y 1, its foot at the origin.
static func grail() -> Mesh:
	return keep("pr_grail", func():
		var b := _new(0.45)
		var g: Color = GOLD.lo
		var hi: Color = GOLD.hi
		var e: Color = GOLD.edge
		var ink: Color = GOLD.ink
		lathe(b, [[-0.02, 0.44, ink], [0.02, 0.45, ink], [0.03, 0.42, hi], [0.1, 0.3, g], [0.16, 0.1, e], [0.26, 0.08, g], [0.3, 0.16, ink], [0.34, 0.18, hi], [0.38, 0.16, g], [0.42, 0.08, ink],
			[0.46, 0.14, e], [0.54, 0.38, g], [0.66, 0.52, hi], [0.68, 0.54, LAPIS.lo, 0.9], [0.78, 0.57, LAPIS.lo, 0.9], [0.8, 0.57, hi], [0.94, 0.6, g], [0.95, 0.64, ink], [0.99, 0.65, ink], [1.0, 0.63, hi], [1.0, 0.56, e]], 22)
		b.emit = 1.0
		lathe(b, [[0.97, 0.56, JADE.lo], [0.99, 0.3, JADE.hi], [1.0, 0.0, Color.WHITE]], 22)
		for k in 6:
			b.xf = Transform3D(Basis(Vector3.UP, TAU * float(k) / 6.0), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0.73, 0.6))
			sticker(b, star2(4, 0.03, 0.1), IVORY, 0.0, 0.015, 0.01, true)
		return b.commit())


## The water of life running over the grail's lip: [param n] falling ribbons, from height 1
## at radius 0.2 down to the ground at radius 1.
static func spill(n := 7) -> Mesh:
	return keep("pr_spill%d" % n, func():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var steps := 12
		for k in n:
			var a := TAU * (float(k) + 0.5) / float(n)
			var out := Vector3(sin(a), 0, cos(a))
			var side := Vector3(cos(a), 0, -sin(a))
			for i in steps:
				for c in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 0], [i + 1, 1], [i, 1]]:
					var f := float(c[0]) / float(steps)
					var p := out * (0.2 + 0.8 * sqrt(f) * lerpf(0.7, 1.0, f)) + Vector3.UP * (1.0 + 0.12 * sin(minf(f * 4.0, 1.0) * PI) - f * f)
					st.set_color(Color.WHITE)
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(float(c[1]), 1.0 - f))
					st.add_vertex(p + side * (0.1 + 0.14 * f) * (float(c[1]) - 0.5))
		return st.commit())


## A cloud of storm with a gold lining, for a thunderbolt to fall from (2 wide).
static func storm_cloud() -> Mesh:
	return keep("pr_cloud", func():
		var b := _new()
		var dark := {"hi": Color("8ea2ec"), "lo": Color("3a46a8"), "edge": Color("ffd23c"), "ink": Color("1c2a86")}
		var puff := PackedVector2Array()
		for p in [[-0.8, 0.0, 0.3], [-0.35, 0.22, 0.4], [0.2, 0.3, 0.46], [0.72, 0.08, 0.34], [0.0, -0.05, 0.4]]:
			var ball := Transform2D(0.0, Vector2(p[0], p[1])) * disc2(float(p[2]), 14)
			if puff.is_empty():
				puff = ball
			else:
				puff = Geometry2D.merge_polygons(puff, ball)[0]
		sticker(b, puff, dark, 0.06, 0.05, 0.012, true)
		return b.commit())


## The Priest's own small shot (basic attack): one star on a blue streak.
static func basic(field: Node3D, from: Vector3, to: Vector3, seconds: float) -> void:
	var c := cast(field, {"id": "priest_basic"}, from, seconds + 0.4, null, false)
	if fly(c, from, to, seconds, stars(1), 0.3, [LAPIS.lo, GOLD.hi], 0.3, {"face": true, "yaw_cam": true, "spin": Vector3(0, 0, 14.0)}, 0.16) == null:
		VfxKit.projectile(field, GOLD.lo, from, to, seconds, 0.3)
