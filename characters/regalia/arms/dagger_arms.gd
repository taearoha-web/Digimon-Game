extends RefCounted
## The phantom's twin fangs, one in each hand: a plain curved knife with a ring at its
## butt that grows a claw guard, a hooked back, a second blade beside the first and, from
## the sets on, the moon round its hilt. Grip at the origin, the blade up +Y, its cutting
## edge to +x, its face to +z (raw size, Arsenal holds it at 0.62).
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const NIGHT := Color("2a2338")


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Cuts.dress(p, rank)
	var g := Cuts.grade(rank)
	var metal: Color = q.metal
	# [heart of the blade, its edge, the second blade, the light in it]
	var heart: Array = [Color("8f98a6"), Color("c2cad6")]
	var edge: Array = [Color("e8eef6")]
	var second: Array = [NIGHT, NIGHT.lightened(0.15)]
	var light: Color = q.glow
	match rank:
		Regalia.PLAIN + 2, Regalia.PLAIN + 3:
			heart = [(q.cloth as Color).darkened(0.2), Color("aebccc")]
		0:
			heart = [Color("1f5a4c"), Color("3aa882")]
			edge = [Color("d8ffe8")]
			second = [metal, metal.lightened(0.3)]
		1:
			heart = [Color("2f62c0"), Color("8fdcff")]
			edge = [Color("ffffff")]
			second = [Color("5fb8f5"), Color("e0faff")]
		2:
			heart = [Color("3a64a8"), Color("cfe4ff")]
			edge = [Color("fff0c8")]
			second = [Color("ffffff"), Color("bcd8ff")]
		3:
			heart = [Color("1a1228"), Color("4a2a70")]
			edge = [Color("e4a1ff")]
			second = [metal, Color("ffe0a0")]
		Regalia.SET:
			heart = [Color("160c14"), Color("3a0c1a")]
			edge = [Color("ff3355")]
			second = [Color("5a0c1e"), Color("c8142f")]
		Regalia.SKY:
			heart = [Color("4a6a90"), Color("eaf6ff")]
			edge = [Color("ff9ab4"), Color("ffffff")]
			second = [Color("ffffff"), Color("8fe3ff")]
		Regalia.DRAGON:
			heart = [Color("0c4a40"), Color("22a880")]
			edge = [Color("b9ffe6")]
			second = [metal, Color("fff1b8")]
		Regalia.HEAVEN:
			heart = [Color("fff6e4"), Color("ffffff")]
			edge = [Color("ff6a80"), Color("ffe0e4")]
			second = [Color("3fd6a8"), Color("d8fff0")]
		Regalia.CHATUR:
			heart = [Color("2a0c2c"), Color("6a1258")]
			edge = [Color("ff5cc4"), Color("ffd0f0")]
			second = [q.metal, Color("fff0b8")]
		_:
			if g == 2:
				heart = [NIGHT.lightened(0.1), (q.cloth as Color)]
				edge = [q.edge]
			elif g == 3:
				heart = [NIGHT, Color("5a3aa0")]
				edge = [Color("cbb0ff")]
				second = [metal, metal.lightened(0.3)]
			elif rank == Regalia.DIVINE:
				heart = [NIGHT, Color("6e52a8")]
	_hilt(b, q, g, metal)
	# The blade: a fang that curves over to its edge, longer and broader up the ladder.
	var tall := 1.02 + 0.036 * g
	var wide := 0.088 + 0.0075 * g
	var bend := 0.1 + 0.014 * g
	var n := 13
	var path := []
	for i in n:
		var u := float(i) / (n - 1)
		path.append(Vector3(-bend * sin(u * PI * 0.92) + bend * 1.05 * u * u, 0.2 + tall * u, 0))
	var back: Array = [0.9, 1.0, 1.05, 0.95, 0.8, 0.45, 0.0]
	if g >= 4:
		# The hooked back.
		back = [0.9, 1.0, 1.1, 1.0, 1.75, 0.55, 0.62, 0.35, 0.0]
	if g >= 8:
		back = [0.9, 1.2, 0.95, 1.65, 0.85, 1.85, 0.7, 0.55, 0.0]
	Cuts.blade(b, path, Cuts.spread(back, n, wide * 0.85), Cuts.spread([0.8, 1.05, 1.25, 1.3, 1.1, 0.65, 0.0], n, wide), 0.036 + 0.002 * g, heart, edge)
	if g >= 2:
		# The fuller, lit from the champion's knife on.
		var vein := path.slice(1, 10)
		Cuts.blade(b, vein, Cuts.spread([0.0, 0.22, 0.26, 0.14, 0.0], 9, wide), Cuts.spread([0.0, 0.2, 0.24, 0.14, 0.0], 9, wide), 0.045 + 0.0024 * g, [light], [light.darkened(0.12)], Vector3.BACK, true)
	if g >= 5:
		# The second blade, shorter, sprung from the guard on the edge's side.
		var far := []
		var m := 8
		var reach := (0.36 + 0.045 * (g - 5)) * tall
		for i in m:
			var u := float(i) / (m - 1)
			far.append(Vector3(0.1 + 0.17 * sin(u * PI * 0.8) - 0.03 * u, 0.2 + reach * u, -0.004))
		Cuts.blade(b, far, Cuts.spread([0.6, 0.9, 0.8, 0.0], m, 0.052), Cuts.spread([0.6, 1.1, 1.0, 0.0], m, 0.056), 0.03, second, [metal, q.edge])
	if g >= 8:
		_moon(b, q, g, second)
	if g >= 10:
		# Splinters of light following the edge.
		for k in 3 + int(g == 11):
			var u := 0.36 + 0.17 * k
			var at := Vector3(0.36 - 0.03 * k + 0.05 * float(g == 11), 0.2 + tall * u + 0.12, 0.0)
			Cuts.blade(b, [at + Vector3(-0.01, -0.09, 0), at + Vector3(0.012, 0, 0), at + Vector3(-0.02, 0.13, 0)], [0.0, 0.03, 0.0], [0.0, 0.034, 0.0], 0.022, [light.lightened(0.5)], [light], Vector3.BACK, true)


static func _hilt(b: Dictionary, q: Dictionary, g: int, metal: Color) -> void:
	var wrap: Color = q.leather if g < 2 else ((q.cloth as Color).darkened(0.25) if g < 8 else q.dark)
	# The grip, bound in cord.
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(0.05, 0.17), Vector2(0.052, 0.09), Vector2(0.044, 0.06), Vector2(0.054, 0.02), Vector2(0.044, -0.02), Vector2(0.054, -0.06), Vector2(0.044, -0.1), Vector2(0.05, -0.17)], [wrap, wrap.lightened(0.2), wrap, wrap.lightened(0.2), wrap, wrap.lightened(0.2), wrap, wrap], 8)
	# The ring at the butt.
	var hub := Vector3(0, -0.27, 0)
	var ring := []
	for k in 11:
		var a := TAU * k / 10.0 + PI * 0.5
		ring.append(hub + Vector3(cos(a), sin(a), 0) * (0.082 + 0.002 * g))
	Cuts.blade(b, ring, Cuts.spread([1, 1], 11, 0.024), Cuts.spread([1, 1], 11, 0.024), 0.028, [metal.lightened(0.25)], [metal.darkened(0.15)])
	if g >= 3:
		Tailor.jewel(b, hub + Vector3(0, -0.0, 0.0), Basis.IDENTITY, Vector3(0.09, 0.09, 0.04), q.gem)
	# The guard.
	if g < 2:
		Tailor.turn(b, Vector3(0, 0.19, 0), Basis.IDENTITY.scaled(Vector3(1, 1, 0.55)), [Vector2(0.06, 0.035), Vector2(0.115, 0.012), Vector2(0.115, -0.012), Vector2(0.06, -0.035)], [metal.lightened(0.25), metal.lightened(0.1), metal, metal.darkened(0.2)], 10)
	else:
		for side: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 4) + int(g >= 8):
				var size := (1.0 + 0.045 * g) * (1.0 - 0.26 * k)
				var tip := Vector3(side * 0.25, 0.13 - 0.2 * k, 0) * size
				var root := Vector3(0, 0.19 - 0.03 * k, 0)
				var path := Tailor.curve([root, root + Vector3(side * 0.13 * size, 0.0 - 0.035 * k, 0), root + tip], 3)
				Cuts.blade(b, path, Cuts.spread([1.0, 0.95, 0.6, 0.0], 7, 0.042 * size), Cuts.spread([1.0, 0.95, 0.6, 0.0], 7, 0.042 * size), 0.044 - 0.006 * k, [metal.lightened(0.25)] if k % 2 == 0 else [q.dark, q.cloth], [metal.darkened(0.15), q.edge])
	if g >= 1:
		var size := 0.1 + 0.005 * g
		for side: float in [-1.0, 1.0]:
			Tailor.jewel(b, Vector3(0, 0.2, side * 0.036), Basis.IDENTITY if side > 0.0 else Basis(Vector3.UP, PI), Vector3(size, size * 1.35, 0.045), q.gem, metal, "drop")


## The moon about the hilt: a crescent ring of metal with light along its inside.
static func _moon(b: Dictionary, q: Dictionary, g: int, second: Array) -> void:
	var hub := Vector3(-0.02, 0.22, -0.004)
	var r := 0.27 + 0.016 * (g - 8)
	var pts := []
	var n := 15
	for k in n:
		var a := deg_to_rad(lerpf(118.0, 412.0, float(k) / (n - 1)))
		pts.append(hub + Vector3(cos(a), sin(a), 0) * r)
	Cuts.blade(b, pts, Cuts.spread([0.0, 0.45, 0.6, 0.45, 0.0], n, 0.05), Cuts.spread([0.0, 0.9, 1.5, 0.9, 0.0], n, 0.05), 0.024, second, [q.metal])
	Cuts.blade(b, pts.slice(2, n - 2), Cuts.spread([0.0, 0.2, 0.0], n - 4, 0.05), Cuts.spread([0.0, 0.2, 0.0], n - 4, 0.05), 0.03, [q.glow], [q.glow], Vector3.BACK, true)
	if g == 11:
		for k in 5:
			var a := deg_to_rad(205.0 + 32.0 * k)
			var d := Vector3(cos(a), sin(a), 0)
			Cuts.blade(b, [hub + d * (r + 0.04), hub + d * (r + 0.1), hub + d * (r + 0.17 + 0.03 * float(k == 2))], [0.03, 0.026, 0.0], [0.03, 0.026, 0.0], 0.02, [q.metal], [q.edge])
