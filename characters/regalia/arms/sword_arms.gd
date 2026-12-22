extends RefCounted
## The warrior's swords, from a squire's iron blade to the Infernal Sovereign's greatsword:
## a knight's sword from Lv.50, a lion at the guard from Lv.100, then a broader blade, a
## winged guard and blades floating beside it. Arsenal's grip frame: the hand at the
## origin, +Y to the point, the flat to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")


## The dragon's own sword (DragonGearArt) keeps its coils.
static func draws(rank: int) -> bool:
	return rank != Regalia.DRAGON


static func _steel(q: Dictionary, rank: int) -> Array:
	match rank:
		Regalia.STAR + 0: return [Color("fffbe8"), Color("cfe2c8"), Color("4ff0b4")]
		Regalia.STAR + 1: return [Color("f4fdff"), Color("8fc8f0"), Color("4fe0ff")]
		Regalia.STAR + 2: return [Color("fffdf2"), Color("f2d99a"), Color("6fdcff")]
		Regalia.STAR + 3: return [Color("f2c469"), Color("463058"), Color("e79aff")]
		Regalia.SET: return [Color("ffd27a"), Color("a8281c"), Color("ffb52e")]
		Regalia.SKY: return [Color("ffffff"), Color("b9d8f6"), Color("56d8ff")]
		Regalia.HEAVEN: return [Color("ffe9a6"), Color("fffaf0"), Color("35e6b0")]
		Regalia.CHATUR: return [Color("ffd566"), Color("d3122e"), Color("fff2b0")]
	return [[Color("c9ced6"), Color("9aa2ac"), Color("7f8892")], [Color("d3dae2"), Color("a2acb8"), Color("828d99")], [Color("dde4ec"), Color("aab6c4"), Color("8795a6")],
		[Color("e4ebf2"), Color("b2bfce"), Color("c08a4a")], [Color("f2f6fa"), Color("bccad8"), Color("e0452f")], [Color("f4f2ff"), Color("b9b4e0"), Color("c26bff")],
		[Color("f2f6ff"), Color("9fb0e6"), Color("6fd0ff")], [Color("fffaf0"), Color("ecd9a4"), Color("ff7ad0")], [Color("ffc07a"), Color("7a2a20"), Color("ff7a2a")],
		[Color("ffffff"), Color("fff0c6"), Color("ffc02e")]][clampi(int(q.g), 0, 9)]


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := W.dress(p, rank)
	var g: int = q.g
	var steel := _steel(q, rank)
	var trim: Color = q.trim
	# The blade: how broad, how long, and its cut.
	var wide: float = K.step(g, [[0, 0.1], [1, 0.115], [2, 0.125], [4, 0.14], [6, 0.15], [8, 0.16], [9, 0.18], [10, 0.19], [11, 0.2], [12, 0.21], [13, 0.225], [15, 0.24], [18, 0.25], [19, 0.28]])
	var tip: float = K.step(g, [[0, 1.45], [1, 1.6], [2, 1.72], [4, 1.86], [6, 1.96], [8, 2.02], [9, 2.12], [10, 2.18], [11, 2.24], [12, 2.3], [13, 2.36], [15, 2.42], [19, 2.52]])
	var style: String = K.step(g, [[0, "straight"], [4, "knight"], [8, "flame"], [9, "royal"], [11, "crystal"], [12, "royal"], [13, "eclipse"], [14, "royal"], [15, "flame"], [17, "royal"], [18, "royal"], [19, "flame"]])
	var thick := 0.045 + 0.0016 * g
	K.blade(b, Vector3.ZERO, Basis.IDENTITY, _profile(style, 0.26, tip, wide, thick), steel[0], steel[1], steel[2], g >= 4, 0.34 if g < 13 else 0.3, 0.12 if g < 9 else 0.16)
	if g >= 9:
		# A gold tongue laid up the blade from the guard, both faces.
		for face in [0.0, PI]:
			var line := K.outline([Vector2(0, 0.92 + 0.02 * (g - 9)), Vector2(wide * 0.2, 0.7), Vector2(wide * 0.62, 0.52), Vector2(wide * 0.5, 0.3), Vector2(0, 0.24)], 2)
			K.board(b, Vector3(0, 0, 0), Basis(Vector3.UP, face), line, [[1.0, thick * 0.9, trim.darkened(0.12)], [0.7, thick + 0.024, trim.lightened(0.15)], [0.7, thick + 0.024, q.cape if g < 18 or g > 18 else q.wine], [0.0, thick + 0.034, q.cape if g != 18 else q.wine]], Vector2(0, 0.46))
	_hilt(b, q, g, wide)
	if g >= 13:
		_floating(b, q, g, wide, steel)


## Rows for K.blade: the cut of each style, from [param y0] to the point at [param y1].
static func _profile(style: String, y0: float, y1: float, wide: float, thick: float) -> Array:
	var rows := []
	var n := 13
	for i in n + 1:
		var u := float(i) / n
		var w := wide
		var off := 0.0
		match style:
			"straight": w *= 1.0 - 0.18 * u if u < 0.84 else (1.0 - 0.18 * 0.84) * (1.0 - (u - 0.84) / 0.16)
			"knight": w *= (1.0 - 0.32 * u) if u < 0.8 else 0.744 * pow(1.0 - (u - 0.8) / 0.2, 0.8)
			"royal":
				# Waisted over the guard, swelling to a broad head, then the point.
				w *= (0.92 - 0.2 * sin(PI * minf(u / 0.36, 1.0)) + 0.24 * smoothstep(0.3, 0.72, u)) if u < 0.76 else 1.16 * pow(maxf(0.0, 1.0 - (u - 0.76) / 0.24), 0.72)
			"crystal": w *= (0.8 + 0.3 * absf(fposmod(u * 3.0, 1.0) - 0.35)) * (1.12 - 0.2 * u) if u < 0.8 else 0.95 * (1.0 - (u - 0.8) / 0.2)
			"eclipse": w *= (0.9 - 0.34 * sin(PI * clampf((u - 0.16) / 0.3, 0.0, 1.0)) + 0.26 * smoothstep(0.42, 0.62, u)) if u < 0.72 else 1.16 * pow(maxf(0.0, 1.0 - (u - 0.72) / 0.28), 0.85)
			"flame":
				var wave := sin(u * PI * 4.6)
				off = wide * 0.2 * wave * (1.0 - 0.4 * u)
				w *= (1.04 + 0.1 * cos(u * PI * 4.6)) * (1.0 if u < 0.72 else pow(maxf(0.0, 1.0 - (u - 0.72) / 0.28), 0.8))
		var y := lerpf(y0, y1, u)
		rows.append([y, off - w, off + w, thick * (1.0 - 0.75 * u * u)])
	return rows


static func _hilt(b: Dictionary, q: Dictionary, g: int, wide: float) -> void:
	var trim: Color = q.trim
	var metal: Color = trim if g >= 2 else Color("8d959e")
	var wrap: Color = W.LEATHER if g < 4 else (q.cape as Color).darkened(0.25)
	if g == 18:
		wrap = q.wine
	# The grip, bound, and the pommel.
	var pts := [Vector2(0.036, 0.22), Vector2(0.05, 0.19), Vector2(0.05, 0.17)]
	for k in 5:
		pts.append(Vector2(0.046, 0.15 - 0.065 * k))
		pts.append(Vector2(0.038, 0.12 - 0.065 * k))
	var ramp := [metal, metal]
	for k in 5:
		ramp.append_array([wrap.lightened(0.08), wrap.darkened(0.2)])
	ramp.append(wrap.darkened(0.2))
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, pts, ramp, 8)
	var knob := 0.052 + 0.0016 * g
	Tailor.turn(b, Vector3(0, -0.2, 0), Basis.IDENTITY, [Vector2(0.04, 0.05), Vector2(knob * 1.06, 0.025), Vector2(knob * 1.16, 0.0), Vector2(knob * 0.95, -0.045), Vector2(0.0, -0.075)], [metal.lightened(0.1), metal, metal.lightened(0.15), metal.darkened(0.05), metal.darkened(0.2)], 9)
	if g >= 4:
		for face in [0.0, PI]:
			Tailor.jewel(b, Basis(Vector3.UP, face) * Vector3(0, -0.205, knob * 1.05), Basis(Vector3.UP, face), Vector3(0.03, 0.032, 0.02), q.gem, metal, "square")
	if g >= 11:
		for k in 5:
			var a := TAU * k / 5.0
			K.tuft(b, Vector3(sin(a) * 0.03, -0.24, cos(a) * 0.03), Vector3(sin(a) * 0.45, -1, cos(a) * 0.45).normalized(), Vector3(sin(a), 0.3, cos(a)).normalized(), 0.12, 0.06, q.mane, q.tip, 0.0, 0.0, false, 2)
	# The guard: a bar, then quillons curving up the blade, then a lion between wings.
	if g < 2:
		StarGearArt._part(b, MeshKit.box(), metal, Vector3(0, 0.245, 0), Vector3(0.4 + 0.06 * g, 0.055, 0.085))
		return
	var reach: float = K.step(g, [[2, 0.25], [4, 0.29], [6, 0.32], [9, 0.36], [11, 0.39], [13, 0.42], [15, 0.44], [18, 0.46], [19, 0.5]])
	var rise: float = K.step(g, [[2, 0.02], [4, 0.06], [6, 0.12], [9, 0.16], [12, 0.2], [15, 0.24]])
	for side in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(0, 0.25, 0), Vector3(side * reach * 0.45, 0.235, 0), Vector3(side * reach * 0.86, 0.25 + rise * 0.35, 0), Vector3(side * reach, 0.25 + rise, 0)], 3)
		var radii := []
		for k in path.size():
			var u := float(k) / (path.size() - 1)
			radii.append(lerpf(0.05, 0.03, u) if g < 6 else (0.055 * (1.0 - 0.95 * pow(u, 1.6)) + 0.004))
		Tailor.horn(b, path, radii, [metal.darkened(0.1), metal, metal.lightened(0.25)], false, 6)
		if g < 6:
			K.boss(b, Vector3(side * reach, 0.25 + rise, 0.02), Basis.IDENTITY, 0.045, 0.03, metal.lightened(0.1), 6)
			K.boss(b, Vector3(side * reach, 0.25 + rise, -0.02), Basis(Vector3.UP, PI), 0.045, 0.03, metal.lightened(0.1), 6)
	if g >= 10:
		# Feathers (flames for the sets) sweeping up beside the blade.
		var n: int = K.step(g, [[10, 2], [11, 3], [12, 4], [15, 4], [19, 5]])
		for side in [-1.0, 1.0]:
			for k in n:
				var u := float(k) / maxi(n - 1, 1)
				var dir: Vector3 = Vector3(side * lerpf(0.42, 1.0, u), lerpf(1.0, 0.22, u), 0).normalized()
				var long := lerpf(0.5, 0.36, u) * (1.0 + 0.03 * (g - 10))
				var root: Color = trim if not q.fire else q.mane
				var end: Color = trim.lightened(0.5) if not q.fire else q.tip
				K.tuft(b, Vector3(side * (wide * 0.35 + 0.06 * u), 0.28, 0.018), dir, Vector3(0, 0, 1), long, 0.12, root, end, -0.16 * side, 0.0, q.fire and k % 2 == 1)
				K.tuft(b, Vector3(side * (wide * 0.35 + 0.06 * u), 0.28, -0.018), dir, Vector3(0, 0, -1), long, 0.12, root, end, 0.16 * side, 0.0, q.fire and k % 2 == 1)
	if g >= 9:
		var s: float = K.step(g, [[9, 0.15], [11, 0.165], [13, 0.18], [15, 0.19], [19, 0.215]])
		W.lion(b, Vector3(0, 0.27, 0.075), Basis.IDENTITY, s, q, 1 if g < 12 else 2)
		W.lion(b, Vector3(0, 0.27, -0.075), Basis(Vector3.UP, PI), s, q, 0)
	else:
		for face in [0.0, PI]:
			var turned := Basis(Vector3.UP, face)
			K.boss(b, turned * Vector3(0, 0.25, 0.04), turned, 0.085, 0.03, metal.darkened(0.08), 10)
			if g >= 4:
				W.mark(b, turned * Vector3(0, 0.255, 0.068), turned, 0.062, metal.lightened(0.2))


## Blades and stars of light keeping pace beside the great swords.
static func _floating(b: Dictionary, q: Dictionary, g: int, wide: float, steel: Array) -> void:
	var n: int = K.step(g, [[13, 1], [15, 2], [17, 1], [18, 2], [19, 0]])
	for side in [-1.0, 1.0]:
		for k in n:
			var y := 0.86 + 0.36 * k
			var x: float = side * (wide * 1.2 + 0.13 - 0.02 * k)
			var long := 0.4 - 0.05 * k
			var rows := [[-long * 0.5, 0.0, 0.0, 0.0], [-long * 0.16, -0.045, 0.045, 0.022], [long * 0.5, 0.0, 0.0, 0.0]]
			K.blade(b, Vector3(x, y, 0), Basis(Vector3.BACK, -side * 0.1), rows, q.trim, steel[1], steel[2], true, 0.4, 0.3)
	if g == 17:
		# The sky's sword opens a second pair of wings over the first.
		for side in [-1.0, 1.0]:
			for k in 3:
				var dir: Vector3 = Vector3(side * lerpf(0.6, 1.0, k / 2.0), lerpf(1.0, 0.5, k / 2.0), 0).normalized()
				for face in [1.0, -1.0]:
					K.tuft(b, Vector3(side * wide * 0.6, 0.42, 0.01 * face), dir, Vector3(0, 0, face), 0.52 - 0.08 * k, 0.13, q.plate, Color("bfe6ff"), -0.2 * side * face, 0.0)
	if g == 18:
		# A sun stands behind the lion.
		K.arc(b, Vector3(0, 0.3, 0), Basis.IDENTITY, 0.43, 0.06, 0.024, -180.0, 180.0, q.trim, 26)
		K.arc(b, Vector3(0, 0.3, 0), Basis.IDENTITY, 0.37, 0.026, 0.02, -180.0, 180.0, q.gem, 26, false, true)
		for k in 12:
			var a := TAU * k / 12.0
			for face in [1.0, -1.0]:
				K.tuft(b, Vector3(sin(a) * 0.44, 0.3 + cos(a) * 0.44, 0), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), 0.2 if k % 2 == 0 else 0.13, 0.08, q.trim, q.tip, 0.0, 0.0, false, 2)
	if g == 19:
		# The blade itself burns: flames leap off both edges.
		for side in [-1.0, 1.0]:
			for k in 8:
				var y := 0.62 + 0.2 * k
				var wave := sin((y - 0.26) / 2.26 * PI * 4.6)
				var x: float = wide * (0.2 * wave + side * (0.96 - 0.03 * k))
				var hot := k % 2 == 0
				for face in [1.0, -1.0]:
					K.tuft(b, Vector3(x, y, 0), Vector3(side * 0.62, 1.0, 0).normalized(), Vector3(0, 0, face), 0.3 - 0.012 * k, 0.12, q.mane, q.tip, -0.35 * side * face, 0.0, hot, 2)
