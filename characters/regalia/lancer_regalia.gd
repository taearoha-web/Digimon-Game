extends RefCounted
## The lancer's outfits: the dragon-rider. A scout's scarf and hide grow into a coat of
## storm-teal scales under silver plate, a finned helm with swept horns, dragon heads on the
## shoulders and long yellow pennon tails streaming behind; the sets call the thunder
## dragon, the sky's azure lightning, heaven's white-gold one, and Indra's own vajra. Drawn
## by Regalia for every tier, in ChibiGear's bone frames.
const K := preload("res://characters/regalia/heavy_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")

const TEAL := Color("128a96")
const YELLOW := Color("ffc928")
const LEATHER := Color("7a4c2c")


## The rank's colours: plate (silver), trim, scale (the mail) and its bright tip, tail (the
## pennons) and its shade, hide / horn / fin (the dragons), gem (the lightning).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("c4d2de"), "trim": Color("eef4fa"), "scale": TEAL, "tip": Color("46c8c8"), "tail": YELLOW, "shade": Color("e0781e"), "gem": Color("ffe34a"), "dark": Color("26303c"), "bolt": false}
	if rank >= Regalia.PLAIN:
		q.plate = [LEATHER, Color("8b939c"), Color("9aa6b0"), Color("a9b6c2"), Color("bccad8"), Color("c4d2e2"), Color("b0c4ea"), Color("e0e8f0"), Color("4a6076"), Color("eef4fa")][g]
		q.trim = [Color("a8794a"), Color("a8794a"), Color("b98a50"), Color("cf9c4c"), Color("f0c050"), Color("f0c050"), Color("f0c050"), Color("f4c452"), Color("ffb84a"), Color("ffcc4c")][g]
		q.scale = [Color("4d7a78"), Color("3f7f82"), Color("2f8288"), TEAL, TEAL, TEAL, Color("1b86a8"), Color("1892a0"), Color("0f6a78"), Color("12a0b4")][g]
		q.tip = (q.scale as Color).lightened(0.32)
	else:
		match rank:
			Regalia.STAR + 0:
				q.plate = Color("f0c55a"); q.trim = Color("fff3cc"); q.scale = Color("0f8a5e"); q.tip = Color("5cf0a8"); q.gem = Color("6affc0"); q.tail = Color("ffd23c"); q.shade = Color("1a9a6a")
			Regalia.STAR + 1:
				q.plate = Color("dcecf8"); q.trim = Color("8fd0f6"); q.scale = Color("1a86c8"); q.tip = Color("8fe6ff"); q.gem = Color("6fe6ff"); q.tail = Color("f4fbff"); q.shade = Color("4aa8e8")
			Regalia.STAR + 2:
				q.plate = Color("f2dca0"); q.trim = Color("ffcf4a"); q.scale = Color("1d4ea8"); q.tip = Color("6fb0ff"); q.gem = Color("ffe14a"); q.tail = Color("ffc22c"); q.shade = Color("e8681e")
			Regalia.STAR + 3:
				q.plate = Color("4a4272"); q.trim = Color("f2be50"); q.scale = Color("4b2f96"); q.tip = Color("b48cff"); q.gem = Color("f09cff"); q.tail = Color("e85cc8"); q.shade = Color("5a2a9c")
			Regalia.DIVINE:
				q.plate = p.get("metal", q.plate); q.trim = p.get("edge", YELLOW); q.scale = Color("8a2430"); q.tip = Color("ff9a5a"); q.gem = p.get("gem", q.gem); q.tail = Color("ff8a2c"); q.shade = Color("a01e28")
			Regalia.SET:
				q.plate = Color("9fb4d8"); q.trim = Color("ffd83c"); q.scale = Color("1d3c96"); q.tip = Color("6f9cff"); q.gem = Color("fff06a"); q.tail = Color("ffe03a"); q.shade = Color("2a50c0"); q.bolt = true
			Regalia.SKY:
				q.plate = Color("eef6fa"); q.trim = Color("f2be4c"); q.scale = Color("2f9ae0"); q.tip = Color("a8ecff"); q.gem = Color("7ff4e0"); q.tail = Color("eafaff"); q.shade = Color("1fb090"); q.bolt = true
			Regalia.HEAVEN:
				q.plate = Color("fffaf0"); q.trim = Color("f6c24a"); q.scale = Color("f4f0e0"); q.tip = Color("ffd873"); q.gem = Color("38e0ac"); q.tail = Color("fffaf0"); q.shade = Color("3a78e0"); q.bolt = true
			Regalia.CHATUR:
				q.plate = Color("2a62e8"); q.trim = Color("ffc83c"); q.scale = Color("173a9e"); q.tip = Color("ffd45e"); q.gem = Color("bfe8ff"); q.tail = Color("3f7cff"); q.shade = Color("0c1c5c"); q.dark = Color("101c48"); q.bolt = true
	q.hide = (q.plate as Color).lightened(0.08) if g < 15 or g >= 18 else (q.scale as Color).lightened(0.12)
	q.horn = q.trim
	q.fin = q.tip
	if g == 19:
		q.hide = q.trim
		q.horn = Color("f4f8ff")
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _pauldron(b, q, side)
		"belt": _belt(b, q)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	_tails(b, q)
	# The scale coat: a bib of scales, then the whole coat.
	var courses: int = K.step(g, [[0, 2], [1, 3], [2, 5]])
	var rows := [Vector4(0.08, 0.104, 0.09, -0.006), Vector4(0.048, 0.12, 0.104, -0.008), Vector4(0.014, 0.125, 0.108, -0.008), Vector4(-0.02, 0.125, 0.108, -0.008), Vector4(-0.054, 0.124, 0.107, -0.008)]
	D.mail(b, rows.slice(0, courses), 10, 0.034, q.scale, q.tip)
	_scarf(b, q)
	if g < 3:
		# A strap for the spear across it.
		var pts := []
		var cols := []
		for i in 7:
			var u := i / 6.0
			var x := lerpf(0.1, -0.1, u)
			var z := 0.118 - 5.0 * x * x
			pts.append([Vector3(x - 0.011, lerpf(0.075, -0.09, u) - 0.01, z), Vector3(x + 0.011, lerpf(0.075, -0.09, u) + 0.01, z)])
			cols.append([LEATHER.darkened(0.15), LEATHER.lightened(0.08)])
		K.grid(b, pts, cols, Vector3(0, 0, 1))
		K.boss(b, Vector3(0, -0.006, 0.118), Basis.IDENTITY, 0.018, 0.01, trim)
		return
	# A keel of plate over the breast, swept to a point: a dragon's breastbone.
	for side in [-1.0, 1.0]:
		var sweep := []
		var tint := []
		var outs := []
		for i in 6:
			var u := i / 5.0
			var y := lerpf(0.074, -0.07, u)
			var line := []
			var tone := []
			var out := []
			for e in 4:
				var x: float = [0.0, 0.6, 0.86, 1.0][e] * lerpf(0.112, 0.012, pow(u, 1.35))
				var a := asin(clampf(x / 0.138, -1.0, 1.0))
				line.append(Vector3(side * x, y - 0.012 * absf(x) * 8.0 * (1.0 - u), cos(a) * 0.122 - 0.008 + [0.011, 0.005, 0.006, -0.004][e]))
				tone.append([plate.lightened(0.24), plate.lightened(0.05), trim, trim.darkened(0.12)][e])
				out.append(Vector3(side * sin(a), 0.05, cos(a)))
			sweep.append(line)
			tint.append(tone)
			outs.append(out)
		K.grid(b, sweep, tint, outs)
	if g < 9:
		D.mark(b, Vector3(0, 0.012, 0.128), Basis(Vector3.RIGHT, -0.05), 0.03 + 0.001 * g, trim, q.gem)
	else:
		# The dragon looks out of the breastplate, wings spread at the collar.
		D.dragon(b, Vector3(0, 0.016, 0.118), Basis(Vector3.RIGHT, 0.42), 0.036 + 0.0006 * (g - 9), q, 1 if g < 15 else 2)
		for side in [-1.0, 1.0]:
			var n := 3 if g < 12 else 4
			for k in n:
				var u := float(k) / (n - 1)
				K.tuft(b, Vector3(side * 0.03, 0.03 - 0.012 * k, 0.12), Vector3(side, lerpf(0.62, -0.35, u), -0.42).normalized(), Vector3(side * 0.35, 0.1, 1).normalized(), 0.088 - 0.014 * k, 0.026, trim, trim.lightened(0.35))
	if q.bolt:
		for side in [-1.0, 1.0]:
			D.bolt(b, Vector3(side * 0.062, -0.024, 0.114), Basis(Vector3.UP, side * 0.5) * Basis(Vector3.BACK, side * 0.32), 0.062, trim, q.gem, 0.08)


## The dragon-rider's scarf, wound twice; its ends are the pennons behind. From the
## champion on, a collar of fins stands behind the neck.
static func _scarf(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c: Color = q.tail
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.122, 0.07, 0.066, -0.002), Vector4(0.114, 0.088, 0.083, 0.0), Vector4(0.098, 0.096, 0.091, 0.0), Vector4(0.092, 0.09, 0.085, 0.0), Vector4(0.084, 0.106, 0.1, 0.0), Vector4(0.066, 0.1, 0.095, 0.0)], [c.darkened(0.12), c.lightened(0.2), c, c.darkened(0.25), c.lightened(0.08), (q.shade as Color).lerp(c, 0.4)], -180.0, 180.0, 14, [], func(d: float) -> float: return 0.022 * maxf(0.0, 1.0 - absf(d) / 50.0))
	if g < 7:
		return
	var n: int = K.step(g, [[7, 2], [9, 3], [12, 4], [18, 5]])
	var long: float = K.step(g, [[7, 0.1], [9, 0.13], [10, 0.14], [11, 0.15], [12, 0.165], [13, 0.18], [15, 0.19], [18, 0.2], [19, 0.22]])
	for side in [-1.0, 1.0]:
		D.fins(b, Vector3(side * 0.075, 0.1, -0.052), Vector3(side * 0.55, 1.0, -0.45).normalized(), Vector3(side * 1.0, 0.12, -0.55).normalized(), Vector3(side * -0.35, 0.3, 0.9).normalized(), n, long, 0.036, q.trim, (q.trim as Color).lightened(0.4), q.scale, 0.35)


## The pennon tails: one scarf end, two, then four streaming beside the wings.
static func _tails(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c: Color = q.tail
	var ramp := [c, c, (q.shade as Color).lerp(c, 0.35), q.shade]
	var trim: Color = q.trim if g >= 4 else c.darkened(0.2)
	var long: float = K.step(g, [[0, 0.17], [1, 0.2], [2, 0.24], [3, 0.27], [4, 0.33], [6, 0.36], [7, 0.38], [9, 0.41], [10, 0.43], [11, 0.44], [12, 0.45], [15, 0.46], [19, 0.47]])
	var wide: float = K.step(g, [[0, 0.075], [2, 0.09], [4, 0.115], [7, 0.13], [9, 0.15], [11, 0.165], [13, 0.18], [15, 0.19], [18, 0.2], [19, 0.215]])
	var pull := 0.13 + 0.007 * g
	var lie := Basis(Vector3.UP, PI)
	for side in ([1.0] if g < 1 else [-1.0, 1.0]):
		D.pennon(b, Vector3(side * 0.045, 0.098, -0.112), lie * Basis(Vector3.BACK, -side * (0.12 + 0.012 * g)) * Basis(Vector3.RIGHT, 0.08), long * (1.0 if side > 0.0 or g >= 4 else 0.8), 0.07, wide, ramp, trim, pull)
		if g >= 11:
			# A second, shorter pair over them, spread wider.
			D.pennon(b, Vector3(side * 0.06, 0.102, -0.122), lie * Basis(Vector3.BACK, -side * (0.42 + 0.012 * (g - 11))) * Basis(Vector3.RIGHT, 0.1), long * 0.74, 0.06, wide * 0.8, [q.scale, q.scale, (q.scale as Color).lerp(q.tip, 0.4), q.tip], trim, pull * 0.9)
	if g >= 4:
		# The brooch that pins them, a scale skirt's worth of dorsal fins below it.
		K.boss(b, Vector3(0, 0.088, -0.118), lie, 0.026, 0.012, q.trim, 10)
		Tailor.jewel(b, Vector3(0, 0.088, -0.13), lie, Vector3(0.022, 0.026, 0.012), q.gem, null, "drop")
		for k in (3 if g < 9 else 4):
			K.tuft(b, Vector3(0, 0.052 - 0.036 * k, -0.112), Vector3(0, -0.2, -1).normalized(), Vector3(0, 1, -0.2).normalized(), (0.052 - 0.006 * k) * (1.0 + 0.03 * g), 0.034, q.scale, q.tip, 0.0, 0.3, false, 2)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g == 0 and side > 0.0:
		return  # the scout wears one shoulder guard, on the spear arm
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var size: float = K.step(g, [[0, 0.84], [2, 0.92], [4, 1.0], [7, 1.04], [10, 1.08], [12, 1.12], [15, 1.16], [19, 1.24]])
	var at := Vector3(side * 0.01, 0.0, 0)
	# Pointed scale lames, then a slim swept cap.
	var lames: int = K.step(g, [[0, 1], [2, 2], [4, 3], [12, 4]])
	for k in range(lames - 1, -1, -1):
		var tone: Color = (q.scale as Color).lightened(0.06 * (lames - k))
		K.dome(b, at + Vector3(side * (0.004 + 0.009 * k), -0.012 - 0.024 * k, 0), out * Basis(Vector3.RIGHT, 0.1), Vector3(0.064 + 0.003 * k, 0.07, 0.066 + 0.003 * k) * size, 108.0, 42.0, -8.0, [tone.darkened(0.22), tone, q.tip], trim if g >= 7 else null, 20.0, 0.14, 8, 2, 0.24)
	K.dome(b, at + Vector3(side * 0.004, 0.004, 0), out * Basis(Vector3.RIGHT, 0.26), Vector3(0.071, 0.066, 0.075) * size, 180.0, 88.0, 8.0, [plate.lightened(0.24), plate.lightened(0.06), plate.darkened(0.08)], trim, 16.0, 0.08, 14, 4, 0.2, 0.05 if g >= 2 else 0.0)
	if g < 2:
		K.boss(b, at + Vector3(side * 0.05, 0.045, 0.018) * size, Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.7), 0.013, 0.01, trim)
		return
	# Fins swept back off the shoulder.
	var n: int = K.step(g, [[2, 1], [4, 2], [7, 3], [12, 4], [18, 5]])
	var long: float = K.step(g, [[2, 0.07], [4, 0.09], [7, 0.11], [9, 0.13], [10, 0.14], [11, 0.155], [12, 0.17], [13, 0.185], [15, 0.195], [18, 0.205], [19, 0.23]])
	D.fins(b, at + Vector3(side * 0.04, 0.03, -0.03) * size, Vector3(side * 0.5, 0.95, -0.62).normalized(), Vector3(side * 1.0, 0.0, -0.8).normalized(), Vector3(side * 0.4, 0.3, 0.86).normalized(), n, long * size, 0.036, trim if g >= 4 else plate, trim.lightened(0.4) if g >= 4 else plate.lightened(0.3), q.scale if g >= 7 else null, 0.42, false)
	if g < 7:
		if g >= 4:
			D.mark(b, at + Vector3(side * 0.066, 0.014, 0.024) * size, Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.3), 0.022, trim, q.gem)
		return
	# The dragon on the shoulder, looking out and forward.
	var face := Basis(Vector3.UP, side * 0.72) * Basis(Vector3.RIGHT, 0.12)
	var s: float = K.step(g, [[7, 0.052], [9, 0.058], [10, 0.061], [11, 0.064], [12, 0.068], [13, 0.071], [15, 0.074], [18, 0.077], [19, 0.084]])
	D.dragon(b, at + Vector3(side * 0.034, 0.05, 0.03) * size, face, s, q, 1 if g < 11 else 2)
	if q.bolt:
		D.bolt(b, at + Vector3(side * 0.088, -0.01, 0.02) * size, Basis(Vector3.UP, side * 1.15) * Basis(Vector3.RIGHT, -0.05), 0.085, trim, q.gem, 0.06)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var scale: Color = q.scale
	var r := Vector2(0.136, 0.11)
	# A skirt of pointed scales, one course, two, three.
	var courses: int = K.step(g, [[0, 1], [2, 2], [7, 3]])
	for k in range(courses - 1, -1, -1):
		D.mail(b, [Vector4(0.086 - 0.036 * k, 0.138 + 0.013 * k, 0.112 + 0.013 * k, -0.008)], 10, 0.052, scale.darkened(0.06 * k), q.tip, 16.0, 344.0)
	# Slim tassets swept back over the hips, bordered.
	var degs: Array = K.step(g, [[0, []], [3, [70.0, 290.0]], [4, [56.0, 98.0, 262.0, 304.0]], [10, [46.0, 80.0, 116.0, 244.0, 280.0, 314.0]]])
	var drop: float = K.step(g, [[3, 0.12], [4, 0.14], [7, 0.155], [10, 0.165], [13, 0.175], [15, 0.18], [19, 0.19]])
	for deg in degs:
		K.leaf(b, deg, r * 1.1, 0.086, drop, 0.07, [plate.darkened(0.08), plate.lightened(0.1), plate.lightened(0.2)], trim, "leaf", 17.0, 0.03, 0.0055, 0.007, 5)
	# Long coat tails behind, the pennon in front.
	if g >= 4:
		for deg in ([152.0, 208.0] if g < 11 else [132.0, 164.0, 196.0, 228.0]):
			K.leaf(b, deg, r * 0.98, 0.084, 0.2 + 0.003 * g, 0.092, [scale.darkened(0.2), scale, q.tip], trim, "flame", 11.0, 0.07, 0.0055, 0.0, 6)
	var bib: float = K.step(g, [[0, 0.09], [2, 0.12], [4, 0.17], [9, 0.195], [15, 0.21]])
	K.leaf(b, 0.0, r * 1.02, 0.084, bib, 0.062 if g < 9 else 0.07, [q.tail, q.tail, q.shade], trim if g >= 2 else (q.tail as Color).darkened(0.25), "flame", 5.0, 0.014, 0.006)
	if g >= 9:
		for side in [-1.0, 1.0]:
			K.leaf(b, side * 25.0, r * 1.02, 0.084, bib * 0.74, 0.05, [scale, q.tip], trim, "flame", 7.0, 0.016, 0.005)
	var strap := LEATHER if g < 9 else (q.dark as Color)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.106, 0.138, 0.112, -0.008), Vector4(0.099, 0.145, 0.119, -0.008), Vector4(0.099, 0.145, 0.119, -0.008), Vector4(0.075, 0.146, 0.12, -0.008), Vector4(0.075, 0.146, 0.12, -0.008), Vector4(0.068, 0.142, 0.116, -0.008)],
		[trim, trim, strap, strap.darkened(0.12), trim, trim.darkened(0.15)] if g >= 4 else [strap.darkened(0.1), strap, strap, strap, strap, strap.darkened(0.2)], -180.0, 180.0, 18)
	if g < 7:
		K.boss(b, Vector3(0, 0.087, 0.112), Basis.IDENTITY, 0.025 + 0.0015 * g, 0.01, trim, 10)
		if g >= 3:
			Tailor.jewel(b, Vector3(0, 0.087, 0.122), Basis.IDENTITY, Vector3(0.018, 0.026, 0.01), q.gem, null, "drop")
	else:
		D.dragon(b, Vector3(0, 0.086, 0.11), Basis(Vector3.RIGHT, 0.5), 0.03 + 0.0005 * g, q, 0)
		# Fins at the hips.
		var n: int = K.step(g, [[7, 2], [12, 3]])
		for side in [-1.0, 1.0]:
			D.fins(b, Vector3(side * 0.146, 0.088, -0.02), Vector3(side * 0.8, 0.45, -0.75).normalized(), Vector3(side * 0.8, -0.6, -0.6).normalized(), Vector3(side * 0.7, 0.1, 0.72).normalized(), n, 0.08 + 0.002 * g, 0.03, trim, trim.lightened(0.35), scale, 0.3)


## The dragoon's helm worn high, the face free under it: a brow swept into a dragon's
## snout, fins and horns running back over the hair, a long plume from the crown.
static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-7.0))
	var at := Vector3(0, 0.2, -0.012)
	if g <= 1:
		# A scout's teal headband with two feathers over the ear.
		var c: Color = q.scale
		K.shell(b, at, tilt, [Vector4(0.02, 0.188, 0.182, 0), Vector4(0.008, 0.197, 0.191, 0), Vector4(-0.01, 0.198, 0.192, 0), Vector4(-0.02, 0.192, 0.186, 0)], [c.darkened(0.1), c.lightened(0.15), c, c.darkened(0.25)], -180.0, 180.0, 20)
		K.boss(b, at + tilt * Vector3(-0.19, 0.0, 0.03), tilt * Basis(Vector3.UP, -1.4), 0.018, 0.012, q.trim)
		for k in 1 + g:
			K.tuft(b, at + tilt * Vector3(-0.196, 0.0, 0.026 - 0.02 * k), Vector3(-0.45, 1.0 - 0.3 * k, -0.7).normalized(), Vector3(-0.9, 0.1, 0.6).normalized(), 0.15 - 0.02 * k, 0.045, q.tail, (q.tail as Color).lightened(0.4), 0.1)
		if g == 1:
			K.board(b, at + tilt * Vector3(0, 0, 0.19), tilt, K.outline([Vector2(0, 0.034), Vector2(0.04, 0.02), Vector2(0.03, -0.01), Vector2(0, -0.034)]), [[1.0, 0.0, trim], [0.76, 0.007, plate.lightened(0.2)], [0.0, 0.012, plate]])
		return
	# The band, dipping to a beak over the brow and rising behind the ears.
	var high: float = K.step(g, [[2, 0.024], [4, 0.034], [7, 0.04], [9, 0.046], [12, 0.05], [15, 0.054], [19, 0.06]])
	var pts := [[], [], [], [], []]
	var cols := [[], [], [], [], []]
	var outs := [[], [], [], [], []]
	for j in 27:
		var a := deg_to_rad(lerpf(-180.0, 180.0, j / 26.0))
		var front := pow(maxf(0.0, cos(a)), 8.0)
		var temple := pow(absf(sin(a)), 6.0)
		var hi := 0.012 + high * (0.75 * front + 0.4 * temple)
		var lo := -0.012 - 0.02 * front
		for e in 5:
			var y: float = [hi, hi - 0.007, hi - 0.007, lo + 0.007, lo][e]
			var w: float = [0.186, 0.193, 0.191, 0.193, 0.187][e] + 0.006 * front
			pts[e].append(at + tilt * Vector3(sin(a) * w, y, cos(a) * (w - 0.006)))
			cols[e].append([trim.lightened(0.15), trim, plate.lightened(0.16), plate.darkened(0.05), trim.darkened(0.1)][e])
			outs[e].append(Vector3(sin(a), 0, cos(a)))
	K.grid(b, pts, cols, outs)
	var brow := at + tilt * Vector3(0, 0.012, 0.192)
	if g < 7:
		Tailor.jewel(b, brow, tilt, Vector3(0.022, 0.034, 0.014), q.gem, trim, "drop")
	else:
		D.dragon(b, brow + tilt * Vector3(0, 0.03, -0.024), tilt * Basis(Vector3.RIGHT, 0.12), 0.05 + 0.0012 * (g - 7), q, 0 if g < 12 else 1)
	# Ear fins, swept back.
	var n: int = K.step(g, [[2, 1], [3, 2], [4, 3], [9, 4], [13, 5]])
	var long: float = K.step(g, [[2, 0.1], [3, 0.12], [4, 0.14], [6, 0.155], [7, 0.165], [9, 0.18], [10, 0.19], [11, 0.2], [12, 0.21], [13, 0.22], [15, 0.23], [18, 0.24], [19, 0.26]])
	for side in [-1.0, 1.0]:
		var root := at + tilt * Vector3(side * 0.194, 0.006, 0.02)
		K.boss(b, root, tilt * Basis(Vector3.UP, side * 1.45), 0.026 + 0.0006 * g, 0.014, trim, 10)
		D.fins(b, root + Vector3(side * 0.004, 0.0, -0.008), Vector3(side * 0.22, 0.95, -0.62).normalized(), Vector3(side * 0.42, -0.1, -1.0).normalized(), Vector3(side * 1.0, 0.0, 0.25).normalized(), n, long, 0.044, plate.lightened(0.1), trim, q.scale, 0.4)
		if g >= 7:
			Tailor.jewel(b, root + Vector3(side * 0.014, 0, 0.004), tilt * Basis(Vector3.UP, side * 1.45), Vector3(0.018, 0.022, 0.01), q.gem, null, "drop")
	# Horns from the champion on, running back over the hair.
	if g >= 9:
		var reach: float = K.step(g, [[9, 0.9], [10, 1.0], [12, 1.12], [15, 1.22], [18, 1.3], [19, 1.5]])
		for side in [-1.0, 1.0]:
			var path := Tailor.curve([at + Vector3(side * 0.11, 0.05, 0.15), at + Vector3(side * 0.16, 0.12, 0.08) , at + Vector3(side * 0.19, 0.12 + 0.08 * reach, -0.02), at + Vector3(side * (0.17 + 0.05 * reach), 0.12 + 0.17 * reach, -0.1 * reach)], 3)
			var radii := []
			for k in path.size():
				radii.append(0.021 * (1.0 - pow(float(k) / (path.size() - 1), 1.6)) + 0.001)
			Tailor.horn(b, path, radii, [trim.darkened(0.2), trim, trim.lightened(0.35), (q.gem as Color).lightened(0.3) if q.bolt else trim.lightened(0.5)], false, 6)
	# The plume: a mane of long tufts from the brow over the crown, falling behind.
	if g >= 4:
		_plume(b, q, g)
	if g >= 18:
		_storm(b, q, at, tilt, g)


static func _plume(b: Dictionary, q: Dictionary, g: int) -> void:
	var n: int = K.step(g, [[4, 5], [7, 7], [9, 8], [12, 9], [15, 10]])
	var long: float = K.step(g, [[4, 0.09], [6, 0.105], [7, 0.115], [9, 0.135], [11, 0.15], [13, 0.165], [15, 0.175], [18, 0.185], [19, 0.205]])
	var c: Color = q.tail
	for k in n:
		var u := float(k) / (n - 1)
		var a := deg_to_rad(lerpf(58.0, 172.0, u))
		var dir := Vector3(0, sin(a), cos(a))
		var root := Vector3(0, 0.155 + sin(a) * 0.18, cos(a) * 0.182 - 0.012)
		var lean := (dir * 0.55 + Vector3(0, -cos(a) * 1.0, -sin(a)) * Vector3(0, -1, 1) + Vector3(0, 0.12, -0.35)).normalized()
		var size := long * (0.62 + 0.75 * sin(PI * (0.12 + 0.72 * u)))
		var across := lean.cross(Vector3.RIGHT).normalized()
		if across.dot(dir) < 0.0:
			across = -across
		for side in [-1.0, 1.0]:
			K.tuft(b, root + Vector3(side * 0.006, 0, 0), (lean + Vector3(side * 0.16, 0, 0)).normalized(), (Vector3(side * 0.9, 0, 0) + across * 0.6).normalized(), size, 0.062, c, q.shade if k % 2 == 0 else c.lightened(0.3), 0.08 * side, 0.12, false, 3)


## Thunder round the highest helms: an arc of bolts behind the crown.
static func _storm(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis, g: int) -> void:
	var hub := at + tilt * Vector3(0, 0.13, -0.17)
	K.arc(b, hub, tilt, 0.17, 0.02, 0.01, -128.0, 128.0, q.trim, 20)
	var n := 5 if g == 18 else 7
	for k in n:
		var a := deg_to_rad(lerpf(-104.0, 104.0, float(k) / (n - 1)))
		var turn := tilt * Basis(Vector3.BACK, -a + PI)
		D.bolt(b, hub + tilt * Vector3(sin(a), cos(a), 0) * 0.165, turn, 0.13 if k % 2 == 0 else 0.095, q.trim, q.gem, 0.05)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g <= 1:
		var hide := LEATHER.lightened(0.06)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.0, 0.062, 0.066, 0), Vector4(-0.014, 0.068, 0.072, 0), Vector4(-0.036, 0.063, 0.067, 0)], [hide.lightened(0.1), hide, hide.darkened(0.25)], -180.0, 180.0, 10)
		if g == 1:
			D.mail(b, [Vector4(-0.03, 0.06, 0.066, 0.002), Vector4(-0.056, 0.058, 0.064, 0.002)], 7, 0.03, q.scale, q.tip, -90.0, 90.0)
		return
	# A greave with a keel down the shin, scales behind it.
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.01, 0.062, 0.068, 0.002), Vector4(-0.004, 0.066, 0.072, 0.002), Vector4(-0.004, 0.063, 0.07, 0.002), Vector4(-0.05, 0.061, 0.069, 0.002), Vector4(-0.1, 0.055, 0.062, 0.002), Vector4(-0.1, 0.058, 0.065, 0.002), Vector4(-0.112, 0.058, 0.066, 0.002)],
		[trim.lightened(0.1), trim, plate.lightened(0.22), plate.lightened(0.05), plate.darkened(0.12), trim, trim.darkened(0.1)], -120.0, 120.0, 12, [[0.0, -0.04, 11.0, 0.06, 0.012]])
	if g < 4:
		return
	# A pointed knee, a dragon's from the champion's on.
	var knee := Vector3(0, 0.014, 0.052)
	if g < 9:
		K.dome(b, knee - Vector3(0, 0, 0.024), Basis(Vector3.RIGHT, -0.2), Vector3(0.042, 0.052, 0.05), 80.0, 84.0, -50.0, [plate.lightened(0.28), plate], trim, 20.0, 0.0, 6, 3, 0.24, 0.08)
	else:
		D.dragon(b, knee + Vector3(0, 0.0, 0.004), Basis(Vector3.RIGHT, 0.35), 0.03 + 0.0004 * g, q, 0)
	# Fins and spurs swept back off the calf.
	var n: int = K.step(g, [[4, 1], [7, 2], [12, 3], [18, 4]])
	for side in [-1.0, 1.0]:
		D.fins(b, Vector3(side * 0.056, -0.012, -0.012), Vector3(side * 0.62, 0.72, -0.75).normalized(), Vector3(side * 0.7, -0.35, -0.85).normalized(), Vector3(side * 0.85, 0.0, 0.5).normalized(), n, 0.072 + 0.0024 * g, 0.028, trim, trim.lightened(0.35), q.scale if g >= 9 else null, 0.35)
	if g >= 7:
		K.dome(b, Vector3(0, -0.168, 0.026), Basis.IDENTITY, Vector3(0.056, 0.046, 0.088), 90.0, 72.0, 4.0, [plate.lightened(0.15), plate], trim, 0.0, 0.0, 8, 2, 0.22, 0.08)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.0045, q.trim)
	Tailor.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.012, 0.017, 0.01), q.gem, q.trim, "drop")
	if int(q.g) >= 7:
		for side in [-1.0, 1.0]:
			K.tuft(b, Vector3(side * 0.006, 0.004, 0.025), Vector3(side * 0.8, 1, 0.1).normalized(), Vector3(0, 0, 1), 0.018, 0.008, q.trim, (q.trim as Color).lightened(0.4))


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	StarGearArt._line(b, [Vector3(-0.08, 0.08, 0.074), Vector3(-0.042, 0.052, 0.118), Vector3(0, 0.044, 0.13), Vector3(0.042, 0.052, 0.118), Vector3(0.08, 0.08, 0.074)], 0.0036, q.trim)
	D.mark(b, Vector3(0, 0.036, 0.134), Basis.IDENTITY, 0.017 + 0.0004 * g, q.trim, q.gem)
