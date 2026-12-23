extends RefCounted
## The priest's gospel. A strapped leather book; a cloth one with silver corners; the
## framed missal with its clasps; then treasure bindings, one a rank: the jewelled cross,
## the winged shield, the rose window, the violet sun, the dawn over the sea, the naga
## round its pearl, the rainbow in its clouds, the seraph's wings on mother-of-pearl, and
## Brahma's wheel on a lotus.
const Dress := preload("res://characters/regalia/priest_regalia.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY
const MID := Vector3(0, 0.05, 0.03)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Dress.dress(p, rank)
	var t: int = q.t
	if rank == Regalia.DRAGON:
		q.merge({"metal": F.metal(Color("eeb03a")), "pale": F.metal(Color("fff0c4")), "accent": F.satin(Color("8a1a3a")), "rich": F.brocade(Color("8a1a3a")), "gem": F.gem(Color("ffc22e")), "gem2": F.gem(Color("4ab8ff")), "t": 15}, true)
	var w := 0.54 + 0.005 * t
	var h := 0.68 + 0.006 * t
	var deep := 0.13 + 0.0015 * t
	var metal: Color = q.metal
	var cover: Color = {16: q.white, 17: q.pearl, 18: q.white}.get(t, q.rich if t >= 4 else q.accent)
	_block(b, w - 0.05, h - 0.06, deep, Color("e8d2a0") if t < 10 else F.satin(Color("ffeec8")))
	# From the stars on the back is of the vestment's white: it is what the front of the
	# hero shows, and a dark one reads as a block at the hip.
	_spine(b, q, w, h, deep, cover if t < 7 else q.white)
	for face: float in [1.0, -1.0]:
		var turn := Basis(Vector3.UP, 0.0 if face > 0.0 else PI)
		var at := MID + turn.z * (deep * 0.5)
		var rim: Color = metal if t >= 7 else cover.darkened(0.15)
		var layers := [[0.0, 0.0, rim.darkened(0.1)], [0.0, 0.026, rim], [0.012, 0.036, rim.lightened(0.12)], [0.03, 0.036, rim], [0.03, 0.03, cover]]
		C.tablet(b, at, turn, w, h, 0.02 if t < 7 else 0.05, layers, 0.8)
		if t >= 2:
			_corners(b, q, at + turn.z * 0.034, turn, w, h)
		var heart := at + turn.z * 0.036
		if face > 0.0:
			_cover(b, q, heart, w, h, rank == Regalia.DRAGON)
		elif t >= 7:
			C.brooch(b, heart, turn, 0.12, metal, q.gem, 10, q.accent)
	if t < 2:
		# A strap round it.
		C.tablet(b, MID + Vector3(0.13, 0, deep * 0.5 + 0.03), I, 0.06, h + 0.02, 0.0, [[0.0, 0.0, Color("5a3a22")], [0.008, 0.01, Color("7a5232")]])
		C.gem(b, MID + Vector3(0.13, 0, deep * 0.5 + 0.045), I, Vector3(0.06, 0.06, 0.02), metal, metal.darkened(0.2), "square")
	else:
		_clasps(b, q, w, h, deep)
	# The marker ribbons.
	for k in (1 if t < 7 else 2):
		var tone: Color = q.gem2 if k == 1 else q.gem
		tone = F.satin(tone)
		C.strip(b, [MID + Vector3(0.05 + 0.1 * k, -h * 0.5 + 0.03, 0.01), MID + Vector3(0.055 + 0.11 * k, -h * 0.5 - 0.06, 0.03), MID + Vector3(0.045 + 0.13 * k, -h * 0.5 - 0.16 - 0.03 * k, 0.02)], Vector3(0, 0, 1), 0.05, [tone, tone.darkened(0.1)], {"end": "swallow", "tip": 0.03, "bulge": 0.2})


## The pages, gilt at the edge from the first star.
static func _block(b: Dictionary, w: float, h: float, deep: float, edge: Color) -> void:
	StarGearArt._part(b, MeshKit.box(), edge, MID + Vector3(0.012, 0, 0), Vector3(w, h, deep))


static func _spine(b: Dictionary, q: Dictionary, w: float, h: float, deep: float, cover: Color) -> void:
	var t: int = q.t
	var at := MID + Vector3(-w * 0.5 + 0.01, 0, 0)
	var turn := Basis(Vector3.UP, -PI * 0.5)
	var r := deep * 0.5 + 0.034
	C.robe(b, at, turn, [Vector4(h * 0.5, r, r * 0.62, 0), Vector4(0, r, r * 0.62, 0), Vector4(-h * 0.5, r, r * 0.62, 0)], [cover, cover.darkened(0.1)], {"from": -90.0, "to": 90.0, "n": 6, "steps": 1})
	var bands := 3 if t < 7 else 4
	for k in bands:
		var y := lerpf(-0.36, 0.36, float(k) / (bands - 1.0)) * h
		var tone: Color = q.metal if t >= 2 else cover.lightened(0.12)
		C.robe(b, at + Vector3(0, y, 0), turn, [Vector4(0.026, r + 0.002, r * 0.62 + 0.002, 0), Vector4(0.0, r + 0.014, r * 0.62 + 0.016, 0), Vector4(-0.026, r + 0.002, r * 0.62 + 0.002, 0)], [tone, tone.lightened(0.14), tone], {"from": -90.0, "to": 90.0, "n": 6, "steps": 1})
	# An ornament in every field between the bands, the great one in the middle.
	if t < 4:
		return
	var ridge := at + turn.z * (r * 0.62 + 0.004)
	for k in bands - 1:
		var y := lerpf(-0.36, 0.36, (k + 0.5) / (bands - 1.0)) * h
		if t < 7 or k == 1:
			C.plaque(b, ridge + Vector3(0, y, 0), turn, C.cross_line(0.07 + 0.002 * t, 1.2, 0.46, 0.18), q.metal, null, 0.012)
			C.gem(b, ridge + Vector3(0, y, 0) + turn.z * 0.018, turn, Vector3(0.05, 0.05, 0.024), q.gem, q.pale)
		else:
			C.gem(b, ridge + Vector3(0, y, 0), turn, Vector3(0.085, 0.125, 0.03), q.accent, q.metal, "diamond")


## Corner mounts: small shields of metal, a stone in each from the first star.
static func _corners(b: Dictionary, q: Dictionary, at: Vector3, turn: Basis, w: float, h: float) -> void:
	var t: int = q.t
	var s := 0.1 + 0.0035 * t
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var tip := at + turn * Vector3(sx * (w * 0.5 + 0.004), sy * (h * 0.5 + 0.004), 0)
			var line := C.corner_line(s * 1.35).map(func(v: Vector2) -> Vector2: return Vector2(v.x * sx, v.y * sy))
			var heart := Vector2(-sx, -sy) * s * 0.36
			C.K.board(b, tip, turn, line, [[1.0, -0.014, (q.metal as Color).darkened(0.1)], [1.0, 0.006, q.metal], [0.82, 0.02, (q.metal as Color).lightened(0.14)], [0.0, 0.026, q.metal]], heart)
			if t >= 7:
				C.gem(b, tip + turn * Vector3(heart.x, heart.y, 0.022), turn, Vector3(0.055, 0.055, 0.026), q.gem2, q.pale)


static func _clasps(b: Dictionary, q: Dictionary, w: float, h: float, deep: float) -> void:
	for s: float in [-1.0, 1.0]:
		var at := MID + Vector3(w * 0.5 + 0.004, s * h * 0.2, 0)
		C.tablet(b, at + Vector3(0.012, 0, 0), Basis(Vector3.UP, PI * 0.5), deep + 0.09, 0.07, 0.02, [[0.0, -0.02, q.metal], [0.008, 0.012, (q.metal as Color).lightened(0.12)]])
		for face: float in [1.0, -1.0]:
			C.tablet(b, at + Vector3(-0.05, 0, face * (deep * 0.5 + 0.036)), Basis(Vector3.UP, 0.0 if face > 0.0 else PI), 0.13, 0.066, 0.028, [[0.0, -0.004, q.metal], [0.01, 0.014, (q.metal as Color).lightened(0.12)]])
		if int(q.t) >= 7:
			C.gem(b, at + Vector3(0.024, 0, 0), Basis(Vector3.UP, PI * 0.5), Vector3(0.055, 0.042, 0.022), q.gem, q.pale)


static func _cover(b: Dictionary, q: Dictionary, at: Vector3, w: float, h: float, naga: bool) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var pale: Color = q.pale
	if naga:
		_naga(b, q, at)
		return
	if t < 4:
		C.plaque(b, at, I, C.cross_line(0.13 + 0.012 * t, 1.4, 0.42, 0.17), metal, null, 0.022)
		if t >= 2:
			C.gem(b, at + Vector3(0, 0, 0.034), I, Vector3(0.08, 0.08, 0.035), q.gem, pale)
		return
	if t < 7:
		C.plaque(b, at, I, C.round_line(0.17, 0.225, 16), metal, q.white, 0.02, 0.84)
		C.plaque(b, at + Vector3(0, 0.015, 0.022), I, C.cross_line(0.12, 1.4, 0.42, 0.17), metal, null, 0.018)
		C.gem(b, at + Vector3(0, 0.015, 0.05), I, Vector3(0.075, 0.075, 0.034), q.gem, pale)
		return
	if t < 10:
		# A lancet window let into the cover.
		C.plaque(b, at + Vector3(0, -0.02, 0), I, C.arch_line(0.32, 0.56), metal, q.white, 0.022, 0.86)
		for k in 6:
			C.pane(b, at + Vector3(0, 0.05, 0.02), I, 0.045, 0.115, 60.0 * k, 60.0 * k + 60.0, q.glass[k % 4], metal, 0.012, 0.01, 0.012, 2, false)
		C.gem(b, at + Vector3(0, 0.05, 0.026), I, Vector3(0.075, 0.075, 0.035), q.gem, metal)
		C.plaque(b, at + Vector3(0, -0.125, 0.024), I, C.cross_line(0.05, 1.3), metal, null, 0.012)
		return
	match t:
		10:
			# The great cross, its foot to the border; stones in the four fields.
			C.plaque(b, at + Vector3(0, 0.05, 0), I, C.cross_line(0.24, 1.42, 0.4, 0.17), metal, q.white, 0.03, 0.8)
			C.brooch(b, at + Vector3(0, 0.05, 0.03), I, 0.085, metal, q.gem, 10)
			for sx: float in [-1.0, 1.0]:
				C.gem(b, at + Vector3(sx * 0.165, 0.05, 0.034), I, Vector3(0.05, 0.05, 0.024), q.gem2, metal)
				C.gem(b, at + Vector3(sx * 0.135, -0.14, 0.0), I, Vector3(0.07, 0.1, 0.034), q.gem, metal)
			C.gem(b, at + Vector3(0, 0.2, 0.034), I, Vector3(0.05, 0.06, 0.024), q.gem2, metal)
			C.gem(b, at + Vector3(0, -0.17, 0.034), I, Vector3(0.05, 0.06, 0.024), q.gem2, metal)
		11:
			for s: float in [-1.0, 1.0]:
				_flat_wing(b, at + Vector3(s * 0.07, -0.01, 0.006), s, 0.27, 4, [metal, metal], pale, 74.0, 0.0)
			C.plaque(b, at + Vector3(0, -0.01, 0.02), I, C.shield_line(0.25, 0.42), pale, q.accent, 0.026, 0.84)
			C.plaque(b, at + Vector3(0, 0.015, 0.05), I, C.cross_line(0.09, 1.35), metal, null, 0.014)
			C.gem(b, at + Vector3(0, 0.015, 0.068), I, Vector3(0.07, 0.07, 0.032), q.gem, metal)
		12:
			for k in 12:
				C.pane(b, at, I, 0.085, 0.185, 30.0 * k, 30.0 * k + 30.0, q.glass[k % 4], metal, 0.035, 0.011, 0.02, 2, false)
			for k in 6:
				C.pane(b, at + Vector3(0, 0, 0.006), I, 0.03, 0.085, 60.0 * k, 60.0 * k + 60.0, q.glass[(k + 1) % 4], metal, 0.0, 0.01, 0.016, 2, false)
			C.gem(b, at + Vector3(0, 0, 0.014), I, Vector3(0.085, 0.085, 0.04), q.gem, metal)
			for sy: float in [-1.0, 1.0]:
				C.plaque(b, at + Vector3(0, sy * 0.295, 0), I, C.cross_line(0.045, 1.1), metal, null, 0.012)
		13:
			for k in 16:
				C.beam(b, at + Vector3(0, 0, 0.012), I, TAU * k / 16.0, 0.09, 0.19 if k % 2 == 0 else 0.11, 0.075 if k % 2 == 0 else 0.055, metal if k % 2 == 0 else pale)
			C.brooch(b, at + Vector3(0, 0, 0.012), I, 0.13, metal, q.gem, 12, q.lining)
			for sx: float in [-1.0, 1.0]:
				for sy: float in [-1.0, 1.0]:
					C.gem(b, at + Vector3(sx * 0.18, sy * 0.13, 0), I, Vector3(0.05, 0.065, 0.026), q.gem, pale)
		15, 14:
			# The dawn: a sun standing on the sea, its beams to the borders.
			var c := at + Vector3(0, -0.06, 0.008)
			for k in 9:
				var great := k % 2 == 0
				C.beam(b, c, I, (k - 4) * 0.36, 0.12, (0.24 if k == 4 else 0.19) if great else 0.12, 0.09 if great else 0.065, metal if great else pale, F.metal(Color("f0703a")) if great else null)
			for k in 4:
				C.pane(b, c, I, 0.06, 0.145, -90.0 + 45.0 * k, -45.0 + 45.0 * k, q.glass[k % 4], metal, 0.01, 0.011, 0.016, 2, false)
			C.brooch(b, c + Vector3(0, 0.0, 0.012), I, 0.075, metal, q.gem, 10)
			for k in 3:
				C.strip(b, [c + Vector3(-0.23, -0.05 - 0.055 * k, 0.004), c + Vector3(-0.08, -0.035 - 0.055 * k, 0.012), c + Vector3(0.08, -0.065 - 0.055 * k, 0.012), c + Vector3(0.23, -0.05 - 0.055 * k, 0.004)], Vector3(0, 0, 1), 0.04, [q.white if k == 1 else q.gem, q.white if k == 1 else q.gem], {"trim": metal, "edge": 0.008, "bulge": 0.2})
		16:
			for k in 6:
				C.pane(b, at + Vector3(0, 0.03, 0.006), I, 0.07, 0.18, 60.0 * k, 60.0 * k + 60.0, q.glass[k], metal, 0.03, 0.013, 0.02, 3, false)
			C.gem(b, at + Vector3(0, 0.03, 0.012), I, Vector3(0.12, 0.12, 0.05), q.gem2, metal)
			for s: float in [-1.0, 1.0]:
				Dress._ruyi(b, at + Vector3(s * 0.13, -0.13, 0.008), I, 0.15, q.pearl, metal, q.accent)
			Dress._ruyi(b, at + Vector3(0, -0.1, 0.016), I, 0.19, q.pearl, metal, q.accent)
		17:
			var mint := F.pearl(Color("bff0dc"))
			for row in 2:
				for s: float in [-1.0, 1.0]:
					_flat_wing(b, at + Vector3(s * 0.06, 0.05 - 0.1 * row, 0.004 + 0.008 * row), s, 0.25, 4, [F.pearl(Color("fff8ee")), F.pearl(Color("fff8ee"))], mint, 78.0 - 80.0 * row, 10.0 - 76.0 * row)
			C.hoop(b, at + Vector3(0, 0, 0.01), I, 0.225, 0.013, metal, 0.0, 360.0, 26)
			C.plaque(b, at + Vector3(0, 0.02, 0.026), I, C.cross_line(0.16, 1.4, 0.42, 0.17), metal, q.accent, 0.024, 0.78)
			C.brooch(b, at + Vector3(0, 0.02, 0.05), I, 0.066, metal, q.gem, 10)
		_:
			for k in 12:
				var a := TAU * k / 12.0
				C.petal(b, at + Vector3(sin(a), cos(a), 0) * 0.12 + Vector3(0, 0, 0.004), Basis(Vector3.BACK, -a), 0.15, 0.1, "lotus", [q.dark, F.satin(Color("c02a50"))] if k % 2 == 0 else [q.accent, q.accent], metal, {"edge": 0.011, "rows": 4})
			Dress._wheel(b, at + Vector3(0, 0, 0.026), I, 0.135, q, 8)
			for s: float in [-1.0, 1.0]:
				Dress._kranok(b, at + Vector3(0, s * 0.27, 0.0) , Basis(Vector3.BACK, PI * 0.5), 0.13, 0.0, metal, -s, q.dark)
				Dress._kranok(b, at + Vector3(0, s * 0.27, 0.0), Basis(Vector3.BACK, -PI * 0.5), 0.13, 0.0, metal, s, q.dark)


## A wing laid flat on the cover towards [param side], lit from the front.
static func _flat_wing(b: Dictionary, at: Vector3, side: float, long: float, n: int, ramp: Array, tip: Color, from: float, to: float) -> void:
	for k in n:
		var u := float(k) / (n - 1)
		C.feather(b, at + Vector3(0, -u * long * 0.1, long * 0.01 * k), Basis(Vector3.BACK, side * deg_to_rad(lerpf(from, to, u) + 90.0)), long * (1.0 - 0.42 * u), long * 0.34 * (1.0 - 0.3 * u), ramp, tip, 0.0, 4)


## ★300: the naga coiled round the pearl of dawn on a cover of crimson.
static func _naga(b: Dictionary, q: Dictionary, at: Vector3) -> void:
	var gold: Color = q.metal
	var hide := F.scale(Color("2a78d0"))
	var belly := F.metal(Color("f2c04e"))
	var fin := F.satin(Color("8fd8ff"))
	for k in 12:
		C.beam(b, at + Vector3(0, 0, 0.004), I, TAU * k / 12.0, 0.2, 0.085 if k % 2 == 0 else 0.055, 0.07, gold if k % 2 == 0 else q.pale)
	C.plaque(b, at, I, C.round_line(0.2, 0.2, 18), gold, q.accent, 0.012, 0.9)
	C.gem(b, at + Vector3(0, 0, 0.012), I, Vector3(0.17, 0.17, 0.085), q.gem, gold, "oval", 12)
	C.hoop(b, at + Vector3(0, 0, 0.02), I, 0.133, 0.008, Color("ffe08a"), 0.0, 360.0, 22, false, 1.0, true)
	var path := []
	for k in 27:
		var u := k / 26.0
		var a := -2.9 + 6.9 * u
		var r := lerpf(0.205, 0.155, u)
		path.append(at + Vector3(sin(a) * r, cos(a) * r, 0.026 + 0.05 * u))
	C.serpent(b, path, func(u: float) -> float: return 0.042 * (smoothstep(-0.05, 0.35, u) * 0.85 + 0.15), hide, belly, fin, at, 9)
	C.naga(b, path[-1] + Vector3(0.02, 0.035, 0.02), Basis(Vector3(-0.35, 0.3, 0.88).normalized().cross(Vector3.UP).normalized() * -1.0, Vector3.UP, Vector3(-0.35, 0.0, 0.93).normalized()).orthonormalized(), 0.125, {"hide": hide, "belly": belly, "horn": gold, "fin": fin, "gem": F.gem(Color("ff5a4a"))})
