extends RefCounted
## The lancer's spears: a boar spear, a winged partisan with its pennon, a dragon that
## holds the blade in its jaws, then broader blades with fins, horns and lightning, up to
## Indra's vajra with its closed claws. Arsenal's grip frame: the hand at the origin, +Y to
## the point, the flat to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const R := preload("res://characters/regalia/lancer_regalia.gd")


static func draws(rank: int) -> bool:
	return rank != Regalia.DRAGON


static func _steel(q: Dictionary, rank: int) -> Array:
	match rank:
		Regalia.STAR + 0: return [Color("fffbe8"), Color("bfe6cc"), Color("4ff0b4")]
		Regalia.STAR + 1: return [Color("f6fdff"), Color("9ad2f4"), Color("4fe0ff")]
		Regalia.STAR + 2: return [Color("fffbe8"), Color("7fb0f0"), Color("ffe14a")]
		Regalia.STAR + 3: return [Color("f2c469"), Color("54409a"), Color("f09cff")]
		Regalia.SET: return [Color("fff2b0"), Color("5f86e0"), Color("fff06a")]
		Regalia.SKY: return [Color("ffffff"), Color("9fdcf8"), Color("7ff4e0")]
		Regalia.HEAVEN: return [Color("ffe9a6"), Color("fffaf0"), Color("35e6b0")]
		Regalia.CHATUR: return [Color("ffdc72"), Color("2a62e8"), Color("d4f0ff")]
	return [[Color("c9ced6"), Color("9aa2ac"), Color("7f8892")], [Color("d3dae2"), Color("a2acb8"), Color("828d99")], [Color("dde4ec"), Color("aab6c4"), Color("8795a6")],
		[Color("e4ebf2"), Color("b2bfce"), Color("c08a4a")], [Color("f2f6fa"), Color("a8ccd4"), Color("2ad0d0")], [Color("f4f8ff"), Color("9cc4d8"), Color("3adce0")],
		[Color("f2f6ff"), Color("9fb8ea"), Color("6fd0ff")], [Color("fffaf0"), Color("a8dcd8"), Color("4af0dc")], [Color("ffc07a"), Color("24586a"), Color("ffa23a")],
		[Color("ffffff"), Color("b4eef0"), Color("ffe04a")]][clampi(int(q.g), 0, 9)]


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := R.dress(p, rank)
	var g: int = q.g
	var steel := _steel(q, rank)
	# A long shaft: held across the body, it carries the head clear of the face.
	var y0: float = K.step(g, [[0, 1.36], [2, 1.46], [4, 1.62], [7, 1.72], [9, 1.94], [11, 2.0], [15, 2.04]])
	_shaft(b, q, g, y0)
	var tip: float = y0 + K.step(g, [[0, 0.46], [2, 0.54], [4, 0.62], [6, 0.68], [9, 0.78], [11, 0.84], [13, 0.9], [15, 0.94], [18, 0.98], [19, 1.06]])
	var wide: float = K.step(g, [[0, 0.085], [2, 0.1], [4, 0.115], [7, 0.128], [9, 0.15], [11, 0.162], [13, 0.174], [15, 0.182], [18, 0.19], [19, 0.17]])
	var style: String = K.step(g, [[0, "leaf"], [4, "partisan"], [9, "drake"], [15, "bolt"], [17, "drake"], [19, "vajra"]])
	K.blade(b, Vector3.ZERO, Basis.IDENTITY, _profile(style, y0, tip, wide, 0.042 + 0.0014 * g), steel[0], steel[1], steel[2], g >= 4, 0.34, 0.14 if g < 9 else 0.2)
	_collar(b, q, g, steel, y0, wide)
	if g >= 2:
		_ribbons(b, q, g, y0)


static func _profile(style: String, y0: float, y1: float, wide: float, thick: float) -> Array:
	var rows := []
	var n := 12
	for i in n + 1:
		var u := float(i) / n
		var w := wide
		var off := 0.0
		match style:
			"leaf": w *= sin(PI * (0.14 + 0.36 * u / 0.4)) if u < 0.4 else pow(1.0 - (u - 0.4) / 0.6, 0.85)
			"partisan": w *= (0.62 + 0.38 * smoothstep(0.0, 0.2, u)) if u < 0.26 else pow(maxf(0.0, 1.0 - (u - 0.26) / 0.74), 0.72) * (0.84 + 0.16 * cos((u - 0.26) * 9.0))
			"drake": w *= (0.6 + 0.4 * smoothstep(0.02, 0.3, u)) if u < 0.34 else pow(maxf(0.0, 1.0 - (u - 0.34) / 0.66), 0.66) * (1.0 if fposmod(u * 6.0, 1.0) < 0.5 else 0.88)
			"bolt":
				# A blade forged as a thunderbolt: it steps from side to side.
				off = wide * 0.34 * (1.0 if fposmod(u * 2.5, 1.0) < 0.5 else -1.0) * (1.0 - u)
				w *= (0.72 + 0.28 * smoothstep(0.0, 0.2, u)) * pow(maxf(0.0, 1.0 - u), 0.55)
			"vajra": w *= (0.7 + 0.3 * smoothstep(0.0, 0.16, u)) if u < 0.4 else pow(maxf(0.0, 1.0 - (u - 0.4) / 0.6), 0.7)
		rows.append([lerpf(y0, y1, u), off - w, off + w, thick * (1.0 - 0.8 * u * u)])
	return rows


static func _shaft(b: Dictionary, q: Dictionary, g: int, y0: float) -> void:
	var trim: Color = q.trim
	var wood := Color("8a5a34")
	if g >= 4:
		wood = (q.scale as Color).darkened(0.35)
	if g == 18:
		wood = Color("fff6e2")
	var r := 0.032 + 0.0004 * g
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(r * 0.9, y0), Vector2(r, 0.6), Vector2(r, 0.24)], [wood.lightened(0.1), wood, wood.lightened(0.06)], 7)
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(r, -0.24), Vector2(r, -0.6)], [wood.lightened(0.06), wood.darkened(0.12)], 7)
	# The grip, wound in the pennon's colour.
	var wind: Color = R.LEATHER if g < 4 else ((q.tail as Color).darkened(0.1) if g < 18 else q.shade)
	var pts := []
	var ramp := []
	for k in 6:
		pts.append(Vector2(r * 1.32, 0.23 - 0.08 * k))
		pts.append(Vector2(r * 1.1, 0.19 - 0.08 * k))
		ramp.append_array([wind.lightened(0.1), wind.darkened(0.2)])
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, pts, ramp, 7)
	var metal := trim if g >= 2 else Color("8d959e")
	for y in ([0.25, -0.25] if g < 7 else [0.25, -0.25, 0.86, 1.3, -0.5]):
		Tailor.turn(b, Vector3(0, y, 0), Basis.IDENTITY, [Vector2(r * 1.05, 0.03), Vector2(r * 1.55, 0.012), Vector2(r * 1.55, -0.012), Vector2(r * 1.05, -0.03)], [metal.lightened(0.2), metal, metal, metal.darkened(0.2)], 8)
	# The butt: an iron shoe, a spike, a dragon's claw round a gem.
	var foot := 0.05 + 0.0016 * g
	Tailor.turn(b, Vector3(0, -0.6, 0), Basis.IDENTITY, [Vector2(r * 1.1, 0.03), Vector2(foot, 0.0), Vector2(foot * 0.8, -0.05), Vector2(0.001, -0.12 - 0.012 * g)], [metal, metal.lightened(0.15), metal, metal.lightened(0.3)], 8)
	if g >= 9:
		for k in 4:
			var a := TAU * k / 4.0
			K.tuft(b, Vector3(sin(a) * foot * 0.9, -0.58, cos(a) * foot * 0.9), Vector3(sin(a) * 0.75, -0.8, cos(a) * 0.75).normalized(), Vector3(sin(a), 0.5, cos(a)).normalized(), 0.15 + 0.004 * g, 0.07, trim, trim.lightened(0.4), 0.0, -0.3, false, 3)


## What holds the blade: a socket, lugs, then a dragon's open jaws among fins and horns.
static func _collar(b: Dictionary, q: Dictionary, g: int, steel: Array, y0: float, wide: float) -> void:
	var trim: Color = q.trim
	var metal := trim if g >= 2 else Color("9aa2ac")
	Tailor.turn(b, Vector3(0, y0, 0), Basis.IDENTITY, [Vector2(0.03, 0.12), Vector2(0.05, 0.06), Vector2(0.058, 0.0), Vector2(0.046, -0.08), Vector2(0.056, -0.1), Vector2(0.04, -0.14)], [metal.lightened(0.2), metal, metal.lightened(0.1), metal.darkened(0.12), metal, metal.darkened(0.2)], 8)
	if g < 2:
		if g == 1:
			K.blade(b, Vector3(0, y0 + 0.02, 0), Basis(Vector3.BACK, PI * 0.5), [[-0.17, -0.004, 0.004, 0.004], [-0.1, -0.03, 0.03, 0.02], [0.1, -0.03, 0.03, 0.02], [0.17, -0.004, 0.004, 0.004]], metal.lightened(0.2), metal, metal, false)
		return
	# Side blades curving up like a dragon's horns.
	var reach: float = K.step(g, [[2, 0.17], [4, 0.22], [7, 0.24], [9, 0.25], [11, 0.27], [13, 0.29], [15, 0.31], [18, 0.33], [19, 0.31]])
	var rise: float = K.step(g, [[2, 0.14], [4, 0.24], [7, 0.32], [9, 0.38], [11, 0.42], [13, 0.48], [15, 0.52], [19, 0.78]])
	for side in [-1.0, 1.0]:
		var root := Vector3(side * 0.03, y0 - 0.02, 0)
		var path := Tailor.curve([root, Vector3(side * reach * 0.72, y0 + 0.0, 0), Vector3(side * reach, y0 + rise * 0.45, 0), Vector3(side * reach * (0.78 if g < 19 else 0.42), y0 + rise, 0)], 3)
		var radii := []
		for k in path.size():
			var u := float(k) / (path.size() - 1)
			radii.append(0.048 * (1.0 - pow(u, 1.7)) * (1.0 + 0.012 * g) + 0.002)
		Tailor.horn(b, path, radii, [metal.darkened(0.15), metal, metal.lightened(0.2), metal.lightened(0.45)], false, 6)
	if g >= 7:
		# Fins behind the horns.
		var n: int = K.step(g, [[7, 2], [10, 3], [12, 4], [18, 5]])
		var long: float = K.step(g, [[7, 0.28], [10, 0.31], [12, 0.34], [15, 0.37], [18, 0.4]])
		for side in [-1.0, 1.0]:
			for face in [1.0, -1.0]:
				D.fins(b, Vector3(side * 0.04, y0 - 0.05, 0.01 * face), Vector3(side * 0.8, 0.62, 0).normalized(), Vector3(side * 0.62, -0.85, 0).normalized(), Vector3(0, 0, face), n, long, 0.1, q.scale, q.tip, (q.scale as Color).darkened(0.15), 0.3, q.bolt)
	if g < 9:
		for face in [0.0, PI]:
			var turned := Basis(Vector3.UP, face)
			if g >= 4:
				D.mark(b, turned * Vector3(0, y0 + 0.02, 0.055), turned, 0.085 + 0.004 * (g - 4), trim, q.gem)
			else:
				K.boss(b, turned * Vector3(0, y0, 0.05), turned, 0.045, 0.025, metal.lightened(0.15), 8)
		return
	# The dragon: its open jaws hold the blade, a face to either side.
	var s: float = K.step(g, [[9, 0.16], [11, 0.17], [13, 0.178], [15, 0.185], [19, 0.2]])
	if g != 19:
		for face in [0.0, PI]:
			var up := Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, -1.05)
			D.dragon(b, Basis(Vector3.UP, face) * Vector3(0, y0 - 0.04, 0.05), up, s, q, 1 if g < 12 else 2)
	else:
		_vajra(b, q, steel, y0)
	if g in [13, 15, 17]:
		# Bolts keep pace with the blade.
		for side in [-1.0, 1.0]:
			D.bolt(b, Vector3(side * (wide + 0.22), y0 + 0.86, 0), Basis(Vector3.BACK, side * 0.12), 0.32, trim, q.gem)
	if g == 17:
		K.arc(b, Vector3(0, y0 + 0.16, 0), Basis.IDENTITY, 0.38, 0.045, 0.02, -150.0, 150.0, trim, 26, true)
	if g == 18:
		K.arc(b, Vector3(0, y0 + 0.24, 0), Basis.IDENTITY, 0.4, 0.055, 0.024, -180.0, 180.0, trim, 28)
		K.arc(b, Vector3(0, y0 + 0.24, 0), Basis.IDENTITY, 0.35, 0.026, 0.02, -180.0, 180.0, q.gem, 26, false, true)
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			var dir := Vector3(sin(a), cos(a), 0)
			D.bolt(b, Vector3(0, y0 + 0.24, 0) + dir * 0.39, Basis(Vector3.BACK, PI - a), 0.17, trim, q.gem)


## Indra's vajra: four claws closing round a star of lightning, a second set below.
static func _vajra(b: Dictionary, q: Dictionary, steel: Array, y0: float) -> void:
	var trim: Color = q.trim
	for part in [[1.0, y0 + 0.06, 0.66, 0.2], [-1.0, y0 - 0.12, 0.4, 0.15]]:
		var up: float = part[0]
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			var out := Vector3(sin(a), 0, cos(a))
			var at := Vector3(0, part[1], 0)
			var h: float = float(part[2]) * up
			var r: float = part[3]
			var path := Tailor.curve([at, at + out * r * 0.9 + Vector3(0, h * 0.12, 0), at + out * r * 1.15 + Vector3(0, h * 0.45, 0), at + out * r * 0.7 + Vector3(0, h * 0.8, 0), at + out * r * 0.12 + Vector3(0, h, 0)], 2)
			var radii := []
			for j in path.size():
				radii.append(0.036 * (1.0 - 0.75 * float(j) / (path.size() - 1)))
			Tailor.horn(b, path, radii, [trim.darkened(0.15), trim, trim.lightened(0.15), trim.lightened(0.45)], false, 5)
	Tailor.turn(b, Vector3(0, y0 - 0.03, 0), Basis.IDENTITY, [Vector2(0.05, 0.12), Vector2(0.12, 0.07), Vector2(0.14, 0.0), Vector2(0.12, -0.07), Vector2(0.05, -0.12)], [trim, trim.lightened(0.15), q.scale, trim, trim.darkened(0.15)], 10)
	for face in [0.0, PI]:
		var turned := Basis(Vector3.UP, face)
		Tailor.jewel(b, turned * Vector3(0, y0 - 0.03, 0.13), turned, Vector3(0.12, 0.12, 0.07), q.gem, trim, "star")
		for side in [-1.0, 1.0]:
			D.bolt(b, turned * Vector3(side * 0.4, y0 + 0.62, 0.0), turned * Basis(Vector3.BACK, side * 0.16), 0.34, trim, q.gem)
	K.arc(b, Vector3(0, y0 + 0.3, 0), Basis.IDENTITY, 0.44, 0.05, 0.022, -140.0, 140.0, q.scale, 26, true)


## The pennon under the head: one tail, two, then long streaming ones.
static func _ribbons(b: Dictionary, q: Dictionary, g: int, y0: float) -> void:
	var c: Color = q.tail
	var n: int = K.step(g, [[2, 1], [4, 2]])
	var long: float = K.step(g, [[2, 0.34], [4, 0.38], [7, 0.38], [9, 0.38], [12, 0.4], [15, 0.42]])
	Tailor.turn(b, Vector3(0, y0 - 0.17, 0), Basis.IDENTITY, [Vector2(0.045, 0.04), Vector2(0.066, 0.0), Vector2(0.045, -0.04)], [c.lightened(0.1), c, c.darkened(0.2)], 8)
	for k in n:
		var side := 1.0 if k == 0 else -1.0
		for face in [1.0, -1.0]:
			var turn := Basis(Vector3.BACK, side * 0.34)
			Tailor.panel(b, Vector3(side * 0.03, y0 - 0.17, 0.004 * face), turn if face > 0.0 else turn * Basis(Vector3.UP, PI), long * (1.0 if k == 0 else 0.84), 0.105 + 0.001 * g, [c, c, q.shade], (q.trim as Color) if g >= 4 else null, "flame", 0.0, 0.05, 0.0, -0.14 * side * face, 0.014, false, 6)
