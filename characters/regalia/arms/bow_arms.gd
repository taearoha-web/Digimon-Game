extends RefCounted
## The ranger's bows, one idea climbing: a hunter's yew bow; bound and tipped in metal; a
## hawk that settles on the riser; limbs that grow leaves, crystal, sky feathers, an
## eclipse; and from the sets on a bow that is a pair of spread wings. Grip at the origin,
## the limbs along Y, the belly to -x, the string at +x.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const YEW := Color("9a6236")
## How far behind the grip the resting string is: where the archer's draw looks for it.
const STRING := 0.209


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Cuts.dress(p, rank)
	if rank in [Regalia.PLAIN + 7, Regalia.PLAIN + 9]:
		q["cloth"] = Color("2f8a58")
		q["light"] = Color("c8f0a0")
	var g := Cuts.grade(rank)
	var dragon := rank == Regalia.DRAGON
	var tall := 0.62 + 0.014 * g if g < 4 else 0.68 + 0.018 * (g - 4)
	var metal: Color = q.metal
	# The limb: its heart and its edge.
	var core: Array = [YEW.darkened(0.1), YEW.lightened(0.08)]
	var edge: Array = [YEW.darkened(0.35)]
	if g in [1, 2]:
		core = [q.leather, (q.cloth as Color).lerp(YEW, 0.35)]
		edge = [metal.darkened(0.1), metal]
	elif g == 3:
		core = [q.cloth, (q.cloth as Color).lerp(metal, 0.5)]
		edge = [metal, metal.lightened(0.2)]
	elif rank == 0:
		core = [Color("6a4526"), Color("8d6a35"), q.metal]
		edge = [Color("3f7a4a"), q.metal]
	elif rank == 1:
		core = [Color("3a62b0"), Color("7fd4ff"), Color("e8fbff")]
		edge = [q.metal, Color("ffffff")]
	elif rank == 2:
		core = [Color("3f74c0"), Color("dff0ff"), Color("ffffff")]
		edge = [q.metal, (q.metal as Color).lightened(0.25)]
	elif rank == 3:
		core = [Color("2a1b3c"), Color("4a2f6a"), Color("7a4aa0")]
		edge = [q.metal, Color("ffd98a")]
	elif dragon:
		core = [q.dark, Color("1fa07e"), Color("7ff0cc")]
		edge = [q.metal]
	elif rank == Regalia.HEAVEN:
		core = [Color("fffaf0"), Color("e2fff2"), Color("fffaf0")]
		edge = [q.metal]
	elif rank == Regalia.CHATUR:
		core = [q.dark, q.cloth, (q.cloth as Color).lightened(0.2)]
		edge = [q.metal, q.edge]
	else:
		core = [q.cloth, (q.cloth as Color).lerp(q.edge, 0.55), q.edge]
		edge = [q.metal, q.edge]
	var foot := Vector3(0.17, -1.36 * tall, 0)
	var tip := Vector3(0.17, 1.24 * tall, 0)
	for side: float in [-1.0, 1.0]:
		var path := Tailor.curve(_limb(side, tall, g), 4 if g < 4 else 5)
		var n := path.size()
		var wide := (0.062 + 0.006 * g) * (1.0 if side < 0.0 or g < 4 else 0.84)
		Cuts.blade(b, path, Cuts.spread([0.6, 1.0, 1.05, 0.8, 0.5, 0.1], n, wide), Cuts.spread([0.6, 0.85, 0.8, 0.6, 0.4, 0.1], n, wide), 0.048 + 0.002 * g, core, edge)
		if g >= 3:
			# A vein of light along the heart of the limb.
			var vein := path.slice(2, n - 3)
			Cuts.blade(b, vein, Cuts.spread([0.0, 0.2, 0.2, 0.0], vein.size(), wide), Cuts.spread([0.0, 0.2, 0.2, 0.0], vein.size(), wide), 0.056 + 0.003 * g, [q.glow], [q.glow], Vector3.BACK, true)
		_dress_limb(b, path, side, q, g, rank)
		# Bindings and the nock.
		if g >= 1:
			_bind(b, path, int(n * 0.24), wide, metal)
			_bind(b, path, int(n * 0.8), wide * 0.72, metal)
	# The string: a cord, then light.
	var string: Color = Color("f2ead8") if g < 3 else (q.glow as Color).lightened(0.45)
	Tailor.horn(b, [foot, Vector3(STRING, 0, 0), tip], [0.008, 0.01, 0.008], [string], g >= 3, 4)
	_riser(b, q, g, rank)


## The points of a limb: it bends hard beside the hand and then rises along the string, so
## the upper one stands beside the face, never across it; the upper is the shorter.
static func _limb(side: float, tall: float, g: int) -> Array:
	var deep := 1.0 + 0.02 * g
	var pts := [Vector3(0.0, 0.08, 0), Vector3(-0.17 * deep, 0.28, 0), Vector3(-0.2 * deep, 0.56, 0), Vector3(-0.03, 0.92, 0), Vector3(0.17, 1.24, 0), Vector3(0.16 if g < 2 else 0.11 - 0.008 * g, 1.42 + 0.006 * g, 0)]
	if side < 0.0:
		pts = [Vector3(0.0, 0.08, 0), Vector3(-0.17 * deep, 0.32, 0), Vector3(-0.27 * deep, 0.72, 0), Vector3(-0.1, 1.1, 0), Vector3(0.17, 1.36, 0), Vector3(0.15 if g < 2 else 0.05 - 0.012 * g, 1.47 + 0.006 * g, 0)]
	return pts.map(func(v: Vector3) -> Vector3: return Vector3(v.x, v.y * side * tall, 0))


static func _bind(b: Dictionary, path: Array, i: int, wide: float, metal: Color) -> void:
	var along: Vector3 = ((path[i + 1] - path[i - 1]) as Vector3).normalized()
	Tailor.horn(b, [path[i] - along * 0.045, path[i] - along * 0.03, path[i] + along * 0.03, path[i] + along * 0.045], [wide * 0.8, wide * 1.12, wide * 1.12, wide * 0.8], [metal.darkened(0.15), metal.lightened(0.25), metal.darkened(0.1)], false, 6)


## What grows out of the limb's back (-x): leaves, shards, feathers.
static func _dress_limb(b: Dictionary, path: Array, side: float, q: Dictionary, g: int, rank: int) -> void:
	if g < 2:
		return
	var n := path.size()
	var count: int = [0, 0, 2, 3, 4, 5, 5, 6, 6, 6, 7, 7][g]
	var long: float = [0.0, 0.0, 0.22, 0.27, 0.31, 0.34, 0.38, 0.38, 0.42, 0.42, 0.48, 0.52][g]
	var fill: Array = [q.cloth, q.light]
	var small: Array = [q.edge]
	var rim: Color = q.metal
	match rank:
		0:
			fill = [Color("2f7a48"), Color("7fd070")]
			small = [Color("c8f090")]
		1:
			fill = [Color("5fb8f5"), Color("e6fbff")]
			small = [Color("9fe6ff")]
			rim = Color("ffffff")
		2:
			fill = [Color("ffffff"), Color("a9d4ff")]
			small = [Color("4a86d8")]
		3:
			fill = [Color("33224a"), Color("8a4fc0")]
			small = [Color("e8a8ff")]
		Regalia.DIVINE:
			fill = [q.cloth, q.light]
		Regalia.SET:
			fill = [Color("1f7a4d"), Color("57d998")]
			small = [Color("eafff2")]
		Regalia.SKY:
			fill = [Color("ffffff"), Color("8fe3ff")]
			small = [Color("bff5e4")]
		Regalia.DRAGON:
			fill = [Color("0e5a4c"), Color("3fd6a8")]
			small = [q.metal]
		Regalia.HEAVEN:
			fill = [Color("fffaf0"), Color("ffffff"), Color("8fe8c4")]
			small = [Color("3fd6a8"), Color("b9ffe6")]
		Regalia.CHATUR:
			fill = [q.dark, q.cloth, Color("5fe070")]
			small = [Color("ffffff"), Color("c9ffd0")]
	for k in count:
		var u := lerpf(0.26, 0.86, float(k) / maxi(count - 1, 1))
		var i := clampi(int(u * (n - 1)), 1, n - 2)
		var along: Vector3 = ((path[i + 1] - path[i - 1]) as Vector3).normalized()
		var out := Vector3(-along.y * side, along.x * side, 0)
		# The feathers sweep towards the tip, more the farther out they grow.
		var dir := (out * (1.0 - 0.45 * u) + along * (0.55 + 0.6 * u)).normalized()
		var size := long * (0.78 + 0.45 * sin(PI * (0.2 + 0.62 * u)))
		if side > 0.0:
			# Before the chest they sweep low; beside the face they lie close along the limb.
			dir = (out - along * 0.35 if u < 0.34 else out * 0.16 + along).normalized()
			size *= 0.62 if u < 0.34 else 0.72
		var root: Vector3 = path[i] + Vector3(0, 0, -0.012 - 0.002 * k)
		if rank == 1:
			# Crystal: straight shards.
			Cuts.blade(b, [root, root + dir * size * 0.55, root + dir * size], [0.02, 0.06, 0.0], [0.02, 0.06, 0.0], 0.034, fill, [rim])
		elif rank == Regalia.DRAGON:
			Cuts.blade(b, [root, root + dir * size * 0.5 + along * 0.02, root + dir * size + along * 0.12], [0.05, 0.05, 0.0], [0.05, 0.05, 0.0], 0.035, fill, [rim])
		else:
			Cuts.quill(b, root, Cuts.aim(dir), size, size * 0.34, fill, rim, 0.0, -side * size * 0.12, false, 5)
		if g >= 6 and k < count - 1 and (side < 0.0 or u > 0.34):
			Cuts.quill(b, root + along * 0.05 + Vector3(0, 0, 0.032), Cuts.aim((dir + along * 0.25).normalized()), size * 0.5, size * 0.22, small, rim, 0.0, 0.0, false, 4)


## The riser: the grip, and on it a gem, a hawk, a halo.
static func _riser(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var wrap: Color = q.leather if g < 8 else q.dark
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.036, 0.17), Vector2(0.056, 0.15), Vector2(0.05, 0.11), Vector2(0.046, 0.0), Vector2(0.05, -0.11), Vector2(0.056, -0.15), Vector2(0.036, -0.17)], [metal, metal.lightened(0.2), wrap, wrap.lightened(0.12), wrap, metal.lightened(0.2), metal], 8)
	if g == 1:
		Tailor.jewel(b, Vector3(-0.03, 0.2, 0.05), Basis.IDENTITY, Vector3(0.05, 0.07, 0.03), q.gem, metal)
	if g == 2:
		for side: float in [-1.0, 1.0]:
			Cuts.quill(b, Vector3(-0.03, side * 0.13, 0.0), Cuts.aim(Vector3(-0.8, side * 0.6, 0)), 0.24, 0.1, [metal, metal.lightened(0.25)], q.edge)
		Tailor.jewel(b, Vector3(-0.055, 0.0, 0.055), Basis.IDENTITY, Vector3(0.075, 0.1, 0.04), q.gem, metal)
	if g < 3:
		return
	# The hawk leans out over the hand, looking where the arrow goes.
	var ahead := Basis(Vector3.UP, -PI * 0.5)
	var size := 0.15 + 0.009 * g
	var head: Color = q.edge if g >= 8 else (q.cloth as Color).lerp(q.edge, 0.35)
	if rank == Regalia.CHATUR:
		head = q.metal
	Cuts.hawk(b, Vector3(-0.13 - size * 0.4, 0.2, 0), ahead, size, head, metal if rank != Regalia.CHATUR else Color("fff0b0"), q.glow, 3 if g < 8 else 5, [q.cloth, q.light])
	for side: float in [-1.0, 1.0]:
		Cuts.blade(b, Tailor.curve([Vector3(0.0, side * 0.13, 0), Vector3(-0.12, side * 0.17, 0), Vector3(-0.2, side * 0.32, 0), Vector3(-0.16, side * 0.44, 0)], 2), Cuts.spread([0.6, 1.0, 0.7, 0.0], 7, 0.05), Cuts.spread([0.6, 1.0, 0.7, 0.0], 7, 0.04), 0.062, [metal.lightened(0.2)], [metal.darkened(0.15)])
	Tailor.jewel(b, Vector3(-0.07, -0.2, 0.06), Basis.IDENTITY, Vector3(0.09, 0.13, 0.05), q.gem, metal, "drop")
	if g >= 7:
		# The halo behind the hand: an eclipse, a hawk's sun.
		var hub := Vector3(-0.28, 0, -0.05)
		var r := 0.25 + 0.012 * (g - 7)
		for k in 20:
			var a := TAU * k / 20.0
			var c := TAU * (k + 1) / 20.0
			if cos((a + c) * 0.5) * 1.0 > -2.0:
				var d0 := Vector3(cos(a), sin(a), 0)
				var d1 := Vector3(cos(c), sin(c), 0)
				Tailor.sheet(b, [[hub + d0 * r * 0.86, hub + d1 * r * 0.86], [hub + d0 * r, hub + d1 * r]], [[metal.darkened(0.1), metal.darkened(0.1)], [metal.lightened(0.25), metal.lightened(0.25)]], hub - Vector3(0, 0, 1))
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			if absf(a - PI) > 2.3:
				continue
			var d := Vector3(cos(a), sin(a), 0)
			Cuts.blade(b, [hub + d * r * 0.95, hub + d * r * 1.16, hub + d * r * (1.45 if k % 2 == 0 else 1.3)], [0.03, 0.035, 0.0], [0.03, 0.035, 0.0], 0.02, [q.glow], [q.glow], Vector3.BACK, true)
	if g >= 10:
		# Blades of light that float before the wings.
		for side: float in [-1.0, 1.0]:
			for k in 2 + int(g == 11):
				var at := Vector3(-0.74 + 0.1 * k, side * (0.42 + 0.34 * k), 0.03)
				var dir := Vector3(-0.35, side, 0).normalized()
				Cuts.blade(b, [at - dir * 0.1, at, at + dir * 0.17], [0.0, 0.034, 0.0], [0.0, 0.034, 0.0], 0.026, [(q.glow as Color).lightened(0.5)], [q.glow], Vector3.BACK, true)
