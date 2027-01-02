extends RefCounted
## The gunslinger's wardrobe: an ace of the arcane frontier under a great hat. A drover's
## canvas coat, a kerchief and an old hat (Lv.1-30); the frontier cavalry's duster with brass
## epaulettes and a hat pinned up on one side (Lv.40-60); an officer's long coat lined in
## brocade, under a plume (Lv.70-90); the champion marshal in teal and gold (Lv.100). Then
## every star has its own cut: ★50 the longhorn rider in green suede and fringe, ★100 the
## winter marshal in ice and white fur, ★150 the admiral of eagles, ★200 the wanderer of the
## stars with a ring in orbit round the hat; the divine one keeps the hours, a dial on a tall
## hat. The sets: ★250 the rune thunder barrel (steel, gun barrels on the shoulder, light in
## the seams), ★350 a captain of the winds, ★500 heaven's marshal in pearl and jade under
## six stars; the Chatur wears the crown of the god of thunder. In all of them the
## bandolier's rune cartridges, tall cuffed boots with spurs, and the face free.
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const HIP := Vector2(0.142, 0.13)
const LIGHTNING := Color("f2ff38")  ## the Chatur's bolts
const FLAT := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q, rank)
		"pauldron": _pauldron(b, q, rank, side)
		"belt": _belt(b, q, rank)
		"helm": _helm(b, q, rank)
		"boots": _boots(b, q, rank)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


static func t_of(rank: int) -> int:
	return clampi(rank - Regalia.PLAIN, -1, 9)


## The rank's dyes: coat, lining, vest, silk (the cravat), hide (belts and boots), hat,
## band (embroidered border), lac (plates, three shades), lace (their edge), plume (root to
## tip), metal and its light trim, gem. [i]step[/i]: 0-3 the plain cuts, 4 up the stars.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"step": 4, "gem": p.get("gem", Color("5ae8f0")), "metal": Color("e2a93e"), "trim": Color("ffe7a8")}
	var t := rank - Regalia.PLAIN
	if t >= 0:
		t = clampi(t, 0, 9)
		q.step = [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][t]
		# coat, lining, vest, silk, hide, hat, metal, plume
		var row: Array = [
			["7a5638", "9c4a34", "d8c49a", "b8402f", "56382a", "5e4028", "b07c44", "cdbb9a"],
			["5f6048", "c89a50", "e2d6b6", "2f7480", "6a4630", "4c4836", "a9a08c", "a8b890"],
			["41567e", "d6b878", "e4dccb", "c44a38", "4a3428", "303f60", "b7c0c8", "e8e4da"],
			["565c6e", "b03a2c", "f0e6d0", "e8dcc0", "5e3626", "3e4250", "cf964c", "c43a2c"],
			["9a222c", "f0bc58", "33262e", "f8eed8", "3e2622", "641a22", "e2a83c", "f6e2b4"],
			["2c66a8", "dcecf8", "f4f6f8", "ffffff", "2c3a58", "20477a", "c4d0e0", "ffffff"],
			["47306a", "dca448", "f0e2c8", "f8f0ff", "3a2840", "33224c", "d6a44a", "b87af0"],
			["f0e8d8", "b03830", "86302a", "ffffff", "744230", "f2e9d6", "dca63c", "d84a3a"],
			["26346a", "cc3830", "f4e8cc", "ffffff", "30283c", "1e2a58", "e6ae3c", "f04a3a"],
			["12505c", "f2c252", "f8f0dc", "ffffff", "2c2c38", "0e3e4a", "eeb640", "5ae8f0"]][t]
		var fine: bool = q.step >= 1
		q.coat = F.satin(Color(row[0])) if fine else Color(row[0])
		q.lining = (F.brocade(Color(row[1])) if q.step >= 2 else F.satin(Color(row[1]))) if fine else Color(row[1])
		q.vest = Color(row[2])
		q.silk = Color(row[3])
		q.hide = Color(row[4])
		q.hat = Color(row[5])
		q.metal = Color(row[6])
		q.trim = Color(row[6]).lightened(0.45)
		q.band = F.brocade(Color(row[0]).darkened(0.35)) if q.step >= 2 else Color(row[0]).darkened(0.3)
		q.lac = [Color(row[4]).lightened(0.14), Color(row[4]), Color(row[4]).darkened(0.25)] if not fine else [Color(row[0]).lightened(0.12), Color(row[0]), Color(row[0]).darkened(0.25)]
		q.plume = [Color(row[7]).darkened(0.25), Color(row[7]), Color(row[7]).lightened(0.4)]
		return _finish(q, rank)
	match rank:
		Regalia.STAR:  # the longhorn rider
			q.merge({"coat": F.satin(Color("1f6a55")), "lining": F.brocade(Color("e0a848")), "vest": Color("f6ead0"), "silk": Color("e8543c"), "hide": Color("7c4a2c"), "hat": Color("1a5646"),
				"band": F.brocade(Color("123c34")), "lac": [Color("fff6e0"), Color("ecd6a8"), Color("a87c48")], "plume": [Color("1f8a6a"), Color("5ff0b8"), Color("d8ffe8")]}, true)
			q.gem = Color("4fffc0")
		Regalia.STAR + 1:  # the winter marshal
			q.merge({"coat": F.satin(Color("6fb0e6")), "lining": F.brocade(Color("2c62b0")), "vest": Color("f6fcff"), "silk": Color("ffffff"), "hide": Color("2c4470"), "hat": Color("4a8fd0"),
				"band": F.brocade(Color("2c5ca8")), "lac": [F.gem(Color("dcf8ff")), F.gem(Color("86d0f6")), F.gem(Color("3f86d0"))], "plume": [Color("8cd4ff"), Color("dcf6ff"), Color("ffffff")],
				"metal": Color("b4cce2"), "trim": Color("f4fbff"), "fur": [Color("ffffff"), Color("e8f4ff"), Color("b4d4f0")]}, true)
			q.gem = Color("38c4ff")
		Regalia.STAR + 2:  # the admiral of eagles
			q.merge({"coat": F.satin(Color("2c5ab4")), "lining": F.satin(Color("f4f8ff")), "vest": Color("ffffff"), "silk": Color("ffffff"), "hide": Color("26365e"), "hat": Color("234a9a"),
				"band": F.brocade(Color("1a3678")), "lac": [Color("5f92e4"), Color("2c5ab4"), Color("1a3678")], "plume": [F.feather(Color("a8c8f8")), F.feather(Color("f0f6ff")), F.feather(Color("ffffff"))]}, true)
			q.gem = Color("6fd8ff")
		Regalia.STAR + 3:  # the wanderer of the stars
			q.merge({"coat": F.satin(Color("38225a")), "lining": F.brocade(Color("a850e8")), "vest": Color("f0d8ff"), "silk": Color("e89aff"), "hide": Color("2e203c"), "hat": Color("2e1b4a"),
				"band": F.brocade(Color("201434")), "lac": [Color("7a48b8"), Color("44287a"), Color("28174a")], "plume": [Color("7a3ac8"), Color("d88aff"), Color("ffe0ff")],
				"metal": Color("d89c3e"), "trim": Color("ffe2a0")}, true)
			q.gem = Color("e070ff")
		Regalia.DIVINE:  # the keeper of the hours
			q.merge({"coat": F.satin(Color("f2f5fc")), "lining": F.brocade(Color("22b4d4")), "vest": Color("24366a"), "silk": Color("dff8ff"), "hide": Color("27396a"), "hat": Color("24366a"),
				"band": F.brocade(Color("27407c")), "lac": [Color("ffffff"), Color("dfe8fa"), Color("a8bce4")], "plume": [Color("4fd4f0"), Color("c8f6ff"), Color("ffffff")],
				"metal": Color("eab040"), "trim": Color("fff0c0")}, true)
			q.gem = Color("4ff0ff")
		Regalia.SET, Regalia.DRAGON:  # the rune thunder barrel
			q.merge({"coat": F.satin(Color("20304e")), "lining": F.brocade(Color("128aa8")), "vest": Color("16243c"), "silk": Color("46e8f8"), "hide": Color("1c2840"), "hat": F.metal(Color("2c3c58")),
				"band": F.brocade(Color("122038")), "lac": [Color("93a9c4"), Color("4c607e"), Color("26344c")], "plume": [Color("1fb8d8"), Color("8ff6ff"), Color("ffffff")],
				"metal": Color("a4b6cc"), "trim": Color("eaf4ff"), "lace": Color("35e4f4")}, true)
			q.gem = Color("3af0ff")
		Regalia.SKY:  # the captain of the winds
			q.merge({"coat": F.satin(Color("55c0dc")), "lining": F.brocade(Color("f4fcff")), "vest": Color("ffffff"), "silk": Color("7affd0"), "hide": Color("3a6a8c"), "hat": Color("48b0d0"),
				"band": F.brocade(Color("2c86b4")), "lac": [Color("ffffff"), Color("cdeefa"), Color("7cc8e4")], "plume": [F.feather(Color("6fe8d0")), F.feather(Color("d8fff4")), F.feather(Color("ffffff"))],
				"metal": Color("b8cfe0"), "trim": Color("ffffff")}, true)
			q.gem = Color("4dffc3")
		Regalia.HEAVEN:  # heaven's marshal
			q.merge({"coat": F.pearl(Color("fbf6ee")), "lining": F.brocade(Color("23a08c")), "vest": F.satin(Color("d6f6ea")), "silk": Color("ffffff"), "hide": Color("efe4d2"), "hat": F.pearl(Color("fffaf2")),
				"band": F.brocade(Color("1f8a7a")), "lac": [F.pearl(Color("ffffff")), F.pearl(Color("f2ecf4")), F.pearl(Color("c8dcd8"))], "plume": [F.feather(Color("3fd0b4")), F.feather(Color("d4fff2")), F.feather(Color("ffffff"))],
				"metal": Color("ecd08a"), "trim": Color("fffae4")}, true)
			q.gem = Color("3fe0b8")
		Regalia.CHATUR:  # the god of thunder
			# (Thunderclouds edged in gold, the lightning alone in colour.)
			q.merge({"coat": F.brocade(Color("232f45")), "lining": F.satin(Color("f8e61e")), "vest": Color("fbffd8"), "silk": Color("fff25a"), "hide": Color("1a2230"), "hat": Color("1b2537"),
				"band": F.brocade(Color("131b29")), "lac": [Color("cfdcec"), Color("5f7694"), Color("202c42")], "plume": [Color("5f7694"), Color("fff04a"), Color("ffffe6")],
				"metal": Color("f0b43c"), "trim": Color("ffecb0")}, true)
			q.gem = Color("f4ff3c")
	q.step = {Regalia.STAR: 4, Regalia.STAR + 1: 5, Regalia.STAR + 2: 6, Regalia.STAR + 3: 7, Regalia.DIVINE: 7, Regalia.SET: 8, Regalia.DRAGON: 8, Regalia.SKY: 9, Regalia.HEAVEN: 10, Regalia.CHATUR: 11}[rank]
	return _finish(q, rank)


static func _finish(q: Dictionary, rank: int) -> Dictionary:
	q.metal = F.metal(q.metal)
	q.trim = F.metal(q.trim)
	q.gem = F.gem(q.gem)
	if q.step >= 1:
		if q.step not in [5, 10]:
			q.lac = (q.lac as Array).map(func(c: Color) -> Color: return c if rank == Regalia.STAR else F.metal(c))
		if q.step not in [8, 10]:
			q.hat = F.satin(q.hat)
		q.silk = F.satin(q.silk)
		if q.step != 10:
			q.vest = F.satin(q.vest)
	if not q.has("lace"):
		q["lace"] = q.metal if q.step >= 1 else (q.hide as Color).lightened(0.3)
	q["plate"] = [(q.metal as Color).lightened(0.18), q.metal, (q.metal as Color).darkened(0.12)]
	return q


static func _flip(line: Array) -> Array:
	return line.map(func(v: Vector2) -> Vector2: return Vector2(-v.x, v.y))


static func _points(tips: float, deep: float) -> Callable:
	return func(x: float) -> float: return 1.0 - deep * absf(sin(PI * tips * 0.5 * (x + 1.0)))


# --- The class's marks ------------------------------------------------------------------

## A marshal's star of [param n] points facing +z, faceted, its border in [param rim].
static func _star(b: Dictionary, at: Vector3, basis: Basis, r: float, n: int, fill: Color, rim: Variant = null, inner := 0.46, both := false, high := 0.26) -> void:
	for face: float in ([1.0, -1.0] if both else [1.0]):
		var rows := [[1.0, 0.0], [0.8, 0.45], [0.8, 0.45], [0.0, 1.0]] if rim is Color else [[1.0, 0.0], [0.0, 1.0]]
		var pts := []
		var cols := []
		var outs := []
		for i in rows.size():
			var line := []
			var tint := []
			var out := []
			for k in 2 * n + 1:
				var a := PI * k / n
				var d := Vector3(sin(a), cos(a), 0) * (1.0 if k % 2 == 0 else inner)
				line.append(at + basis * (d * r * float(rows[i][0]) + Vector3(0, 0, r * high * float(rows[i][1]) * face)))
				var c: Color = rim if rim is Color and i < 2 else fill
				tint.append(c.lightened(0.16) if k % 2 == 0 else c.darkened(0.12))
				out.append(basis * Vector3(d.x, d.y, face * 1.6))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)


## A revolver's drum facing +z: six chambers of light round a star.
static func _chamber(b: Dictionary, at: Vector3, basis: Basis, r: float, deep: float, q: Dictionary, body: Variant = null) -> void:
	var c: Color = body if body is Color else Color(q.metal)
	Tailor.turn(b, at, basis * FLAT, [Vector2(0.0, deep), Vector2(r * 0.88, deep), Vector2(r, deep * 0.72), Vector2(r, 0.0)], [c.lightened(0.05), c.lightened(0.25), c, c.darkened(0.25)], 12)
	for k in 6:
		var a := TAU * k / 6.0
		S.stone(b, at + basis * Vector3(sin(a) * r * 0.58, cos(a) * r * 0.58, deep * 0.98), basis, Vector3(r * 0.4, r * 0.4, r * 0.16), q.gem, q.trim, "oval", 0.3)
	_star(b, at + basis * Vector3(0, 0, deep), basis, r * 0.32, 5, q.trim)


## A clock's face: [param r] across its half, a hand pointing to the sixth hour.
static func _dial(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, both := false) -> void:
	var pale := F.pearl(Color("fbfdff"))
	for face: float in ([1.0, -1.0] if both else [1.0]):
		var turn := basis if face > 0.0 else basis * Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))
		Tailor.turn(b, at, turn * FLAT, [Vector2(0.0, r * 0.1), Vector2(r * 0.9, r * 0.05)], [pale, pale.darkened(0.06)], 16)
		for k in 12:
			var a := TAU * k / 12.0
			var d := Vector3(sin(a), cos(a), 0)
			S.petal(b, at + turn * (d * r * 0.6 + Vector3(0, 0, r * 0.1)), turn * S.aim(d), r * (0.26 if k % 3 == 0 else 0.17), r * (0.13 if k % 3 == 0 else 0.07), [q.band], null, {"cut": "leaf", "rows": 2, "round": 0.2})
		for h in [[0.52, 180.0, 0.14], [0.68, 30.0, 0.1]]:
			var a := deg_to_rad(float(h[1]))
			S.petal(b, at + turn * Vector3(0, 0, r * 0.14), turn * S.aim(Vector3(sin(a), cos(a), 0)), r * float(h[0]), r * float(h[2]), [q.metal], null, {"cut": "leaf", "rows": 3, "round": 0.3})
		S.stone(b, at + turn * Vector3(0, 0, r * 0.13), turn, Vector3(r * 0.24, r * 0.24, r * 0.12), q.gem, q.metal, "oval")
	K.arc(b, at, basis, r, r * 0.2, r * 0.16, 0.0, 360.0, q.metal, 20)


## A thunderbolt from [param at] along [param dir], its flat to [param face].
static func _bolt(b: Dictionary, at: Vector3, dir: Vector3, face: Vector3, long: float, rim: Color, light: Color) -> void:
	Drake.bolt(b, at, S.aim(dir, face), long, rim, light, 0.05)


## A row of bullion or leather thongs hanging round [param at].
static func _fringe(b: Dictionary, at: Vector3, r: Vector2, long: float, from: float, to: float, fill: Array, n := 11, basis := ID, spread := 1.06, jag := 0.0) -> void:
	var o := {"folds": n, "deep": 0.0036, "n": n * 3, "rows": 1, "bow": 1.0, "basis": basis, "open": false}
	if jag > 0.0:
		o["cut"] = func(x: float) -> float: return 1.0 - jag * (0.5 - 0.5 * cos(TAU * n * (x * 0.5 + 0.5)))
	S.coat(b, at, r, r * spread, long, from, to, fill, o)


# --- Chest ------------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var coat: Color = q.coat
	var metal: Color = q.metal
	var edge: Color = q.metal if step >= 1 else q.lace
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.092, 0.094, 0.082, -0.007), Vector4(0.07, 0.119, 0.102, -0.007), Vector4(0.03, 0.132, 0.114, -0.007), Vector4(-0.01, 0.132, 0.115, -0.007), Vector4(-0.05, 0.13, 0.113, -0.007), Vector4(-0.122, 0.136, 0.121, -0.007), Vector4(-0.158, 0.128, 0.114, -0.007)],
		[coat.lightened(0.05), coat.lightened(0.05), coat, coat, coat.darkened(0.06), coat.darkened(0.1), coat.darkened(0.1)], -180.0, 180.0, 16)
	S.yoke(b, [coat.lightened(0.08), coat.lightened(0.03), coat], edge, 62.0, 152.0 if rank == Regalia.DIVINE else 140.0, 0.006, -0.02, 0.12)
	S.spine(b, [coat.lightened(0.03), coat, coat.darkened(0.06)], 0.075, 125.0)
	if rank != Regalia.DIVINE:
		# The coat's storm cape, over the shoulders behind (and over what is worn beneath).
		S.coat(b, Vector3(0, 0.13, -0.007), Vector2(0.108, 0.1), Vector2(0.168, 0.152), 0.114, 96.0, 264.0, [coat.lightened(0.1), coat.lightened(0.04), coat], {"rim": edge, "pipe": 0.0055, "folds": 2.0, "deep": -0.014, "n": 12, "rows": 4, "bow": 0.35, "cut": func(x: float) -> float: return 1.0 - 0.2 * absf(x)})
	# The waistcoat in the open coat, one row of buttons or two.
	S.patch(b, S.torso, [Vector3(0.09, -30, 30), Vector3(0.05, -29, 29), Vector3(0.0, -25, 25), Vector3(-0.06, -21, 21), Vector3(-0.121, -25, 25)], [q.vest, q.vest, (q.vest as Color).darkened(0.12)], null, 0.004, 0.006, 5)
	for s: float in ([0.0] if step == 0 else [-1.0, 1.0]):
		for k in 3 if step == 0 else 2:
			S.stud(b, S.torso(Vector2(s * 9.0, (0.012 if step == 0 else -0.068) - 0.036 * k), 0.006), S.facing(s * 9.0), 0.0095, metal, 0.7, 6)
	for s: float in [-1.0, 1.0]:
		# The front edge, the turned lapel over it, the collar's fall.
		var front := [Vector2(27, 0.0), Vector2(22, -0.05), Vector2(26, -0.12)]
		S.on(b, S.torso, front if s > 0.0 else _flip(front), 0.02, "strap", [q.band], edge, 0.007, {"band": 0.0045, "round": 0.1, "steps": 2})
		var lapel := [Vector2(34, 0.088), Vector2(41, 0.05), Vector2(35, 0.002), Vector2(22, -0.056)]
		S.on(b, S.torso, lapel if s > 0.0 else _flip(lapel), 0.074 if step >= 1 else 0.06, "blade", [q.lining], edge, 0.011, {"band": 0.0055, "round": 0.08})
		if step >= 1:
			var fall := [Vector2(26, 0.09), Vector2(46, 0.078), Vector2(62, 0.044)]
			S.on(b, S.torso, fall if s > 0.0 else _flip(fall), 0.046, "ogee", [coat.lightened(0.08), coat], edge, 0.018, {"band": 0.005, "round": 0.1})
	_neck(b, q, rank)
	if step >= 1 or t_of(rank) >= 1:
		if rank not in [Regalia.DIVINE, Regalia.SKY, Regalia.HEAVEN, Regalia.CHATUR]:
			_bandolier(b, q, 4 if step < 4 else 5)
	match rank:
		Regalia.STAR: _yoke(b, q)
		Regalia.STAR + 1: _frost_breast(b, q)
		Regalia.STAR + 2: _eagle_breast(b, q)
		Regalia.STAR + 3: _comet_breast(b, q)
		Regalia.DIVINE: _hour_breast(b, q)
		Regalia.SET, Regalia.DRAGON: _steel_breast(b, q)
		Regalia.SKY: _wind_breast(b, q)
		Regalia.HEAVEN: _pearl_breast(b, q)
		Regalia.CHATUR: _thunder_breast(b, q)
		_:
			if step == 1:
				_star(b, S.torso(Vector2(41, 0.004), 0.022), S.facing(41.0, 0.0, 8.0), 0.024 + 0.003 * step, 5 if step < 3 else 6, q.trim, metal)
			if step >= 2:
				_cords(b, q)


## The kerchief of the plain ranks, the cravat with its pin; the collar standing behind.
static func _neck(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var c: Color = q.silk
	var ramp := [c.lightened(0.14), c, c.darkened(0.2)]
	if step == 0:
		S.roll(b, Vector3(0, 0.088, -0.004), Vector2(0.098, 0.09), 0.027, ramp, 0.12, 0.014, 14, 5)
		S.petal(b, Vector3(0, 0.082, 0.112), S.facing(0.0, 8.0), 0.092, 0.142, [c, c.darkened(0.16)], c.darkened(0.3), {"cut": "shield", "bend": -0.3, "round": 0.1, "band": 0.005, "rows": 5})
		for s: float in [-1.0, 1.0]:
			S.petal(b, Vector3(s * 0.03, 0.09, -0.108), S.facing(180.0 - s * 16.0, 14.0, s * 12.0), 0.09, 0.044, [c, c.darkened(0.2)], null, {"cut": "tail", "rows": 4})
	else:
		S.roll(b, Vector3(0, 0.09, 0.002), Vector2(0.092, 0.08), 0.024, ramp, 0.1, 0.01, 14, 5)
		for s: float in [-1.0, 1.0]:
			# Two folded ends of silk, the left one over the right.
			S.petal(b, Vector3(s * 0.006, 0.08, 0.114 + 0.006 * maxf(s, 0.0)), S.facing(s * 5.0, 9.0, s * 13.0), 0.094 - 0.012 * maxf(s, 0.0), 0.056, [c, c.darkened(0.04), c.darkened(0.14)], q.metal if step >= 2 else c.darkened(0.24), {"cut": "tail", "bend": -0.3, "round": 0.22, "band": 0.004, "rows": 4})
		if rank != Regalia.CHATUR:
			S.stone(b, Vector3(0, 0.076, 0.132), S.facing(0.0, -14.0), Vector3(0.028, 0.034, 0.014), q.gem, q.metal, "oval")
	var tall: float = [0.05, 0.066, 0.08, 0.094, 0.09, 0.0, 0.104, 0.13, 0.13, 0.1, 0.11, 0.12][step]
	if rank == Regalia.DIVINE:
		tall = 0.1
	if tall > 0.0:
		S.collar(b, Vector3(0, 0.07, -0.006), Vector2(0.112, 0.097), 66.0, maxf(0.03, tall * 0.34), tall, tall * 0.5, [q.coat], q.lace, q.lining, {"side": tall * 0.78, "n": 14})


## The bandolier over the right shoulder: a strap and its rounds, their noses alight.
static func _bandolier(b: Dictionary, q: Dictionary, n: int) -> void:
	var hide: Color = q.hide
	var trim: Color = q.lace if q.step != 8 else q.metal
	S.on(b, S.torso, [Vector2(-50, 0.074), Vector2(-22, 0.03), Vector2(14, -0.026), Vector2(54, -0.092)], 0.032, "strap", [hide.lightened(0.08)], trim, 0.019, {"band": 0.0035, "round": 0.08})
	S.on(b, S.mantled, [Vector2(-140, 0.076), Vector2(-180, 0.02), Vector2(-230, -0.05), Vector2(-300, -0.094)], 0.03, "strap", [hide], trim, 0.007, {"band": 0.0035, "round": 0.08})
	for k in n:
		var u := lerpf(0.12, 0.94, float(k) / (n - 1))
		var spot := Vector2(lerpf(-46, 48, u), lerpf(0.066, -0.084, u))
		var at := S.torso(spot, 0.0225)
		var out := (S.torso(spot, 0.05) - at).normalized()
		var along := (S.torso(spot + Vector2(9.4, -0.015), 0.0225) - at).normalized()
		var up := along.cross(out).normalized() * -1.0
		if up.y < 0.0:
			up = -up
		Tailor.horn(b, [at - up * 0.026, at + up * 0.01], [0.0128, 0.0128], [q.trim, q.metal], false, 5)
		Tailor.horn(b, [at + up * 0.01, at + up * 0.034], [0.0116, 0.0], [q.gem, (q.gem as Color).lightened(0.4)], int(q.step) >= 1, 5)


## Aiguillettes: two cords of gold looped from the left shoulder to the lapel.
static func _cords(b: Dictionary, q: Dictionary) -> void:
	for k in 2:
		var line := [Vector2(74, 0.06), Vector2(62, 0.012 - 0.026 * k), Vector2(42, -0.004 - 0.026 * k), Vector2(30, 0.034 - 0.01 * k)]
		S.on(b, S.torso, line, 0.009, "strap", [q.trim, q.metal, q.trim], null, 0.026 - 0.004 * k, {"round": 0.5})


## ★50: a yoke of hide with its fringe, a steer's skull at the throat.
static func _yoke(b: Dictionary, q: Dictionary) -> void:
	var hide: Color = q.hide
	S.coat(b, Vector3(0, 0.09, -0.006), Vector2(0.104, 0.092), Vector2(0.148, 0.132), 0.056, 50.0, 310.0, [hide.lightened(0.12), hide], {"rim": q.metal, "pipe": 0.006, "folds": 0.0, "deep": 0.0, "n": 16, "rows": 2, "cut": _points(5.0, 0.22)})
	_fringe(b, Vector3(0, 0.05, -0.006), Vector2(0.142, 0.127), 0.062, 62.0, 298.0, [hide.lightened(0.05), hide.lightened(0.18)], 17, ID, 1.07, 0.22)
	_skull(b, S.torso(Vector2(0, -0.006), 0.022), S.facing(0.0, -4.0), 0.05, q)


## A steer's skull: long face, wide horns.
static func _skull(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary) -> void:
	var bone := Color("fff4dc")
	S.petal(b, at + basis * Vector3(0, r * 0.62, 0), basis, r * 1.75, r * 0.98, [bone, bone, bone.darkened(0.14)], q.metal, {"cut": "shield", "rows": 5, "round": 0.42, "band": r * 0.07})
	for s: float in [-1.0, 1.0]:
		S.stone(b, at + basis * Vector3(s * r * 0.24, r * 0.12, r * 0.3), basis * S.facing(s * 24.0, 0.0, s * 24.0), Vector3(r * 0.32, r * 0.42, r * 0.12), q.gem, bone.darkened(0.4), "leaf")
		Tailor.horn(b, Tailor.curve([at + basis * Vector3(s * r * 0.36, r * 0.42, r * 0.06), at + basis * Vector3(s * r * 1.05, r * 0.4, r * 0.08), at + basis * Vector3(s * r * 1.5, r * 0.78, r * 0.06), at + basis * Vector3(s * r * 1.42, r * 1.3, 0)], 3), Cuts.spread([0.2, 0.18, 0.12, 0.0], 10, r), [q.metal, bone, bone, bone.darkened(0.35)], false, 6)


## ★100: a collar of white fur, a star of frost on the breast.
static func _frost_breast(b: Dictionary, q: Dictionary) -> void:
	S.roll(b, Vector3(0, 0.088, -0.012), Vector2(0.126, 0.112), 0.05, q.fur, -0.28, 0.03, 18, 6)
	_star(b, S.torso(Vector2(0, -0.03), 0.026), ID, 0.05, 6, q.lac[1], q.trim, 0.34)
	S.stone(b, S.torso(Vector2(0, -0.03), 0.036), ID, Vector3(0.024, 0.024, 0.012), q.gem, q.trim, "oval")


## ★150: a spread eagle of gold.
static func _eagle_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var line := [Vector2(4, -0.03), Vector2(22 + 3 * k, -0.034 + 0.016 * k), Vector2(44 + 2 * k, -0.024 + 0.03 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.026, "feather", q.plate, q.trim, 0.028 - 0.003 * k, {"band": 0.003, "round": 0.2, "steps": 2})
	S.petal(b, S.torso(Vector2(0, 0.012), 0.028), S.facing(0.0, 2.0), 0.092, 0.05, q.plate, q.trim, {"cut": "shield", "round": 0.3, "band": 0.004, "rows": 5})
	S.stone(b, S.torso(Vector2(0, -0.024), 0.04), ID, Vector3(0.028, 0.038, 0.014), q.gem, q.trim, "drop")
	_cords(b, q)


## ★200: a comet crosses the breast, its star at the heart.
static func _comet_breast(b: Dictionary, q: Dictionary) -> void:
	var tail := [Vector2(20, -0.012), Vector2(-8, -0.036), Vector2(-38, -0.078)]
	S.on(b, S.torso, tail, 0.044, "horn", [q.trim, q.gem, q.lac[1]], null, 0.026, {"round": 0.2})
	_star(b, S.torso(Vector2(24, -0.006), 0.03), S.facing(24.0, 0.0, 14.0), 0.046, 5, q.trim, q.metal)
	S.stone(b, S.torso(Vector2(24, -0.006), 0.041), S.facing(24.0), Vector3(0.022, 0.022, 0.012), q.gem, q.metal, "oval")
	for at: Vector2 in [Vector2(-34, 0.02), Vector2(46, 0.05), Vector2(-24, -0.014)]:
		_star(b, S.torso(at, 0.024), S.facing(at.x, 0.0, at.x), 0.015, 4, q.trim, null, 0.36)


## The divine capelet with its clock.
static func _hour_breast(b: Dictionary, q: Dictionary) -> void:
	S.coat(b, Vector3(0, 0.134, -0.007), Vector2(0.11, 0.104), Vector2(0.18, 0.166), 0.136, 40.0, 320.0, [q.coat, q.coat, q.lac[1]], {"bow": 0.36, "rim": q.metal, "band": q.band, "wide": 0.018, "lining": q.lining, "folds": 7, "deep": 0.006, "n": 21, "rows": 3, "cut": _points(7.0, 0.1)})
	_dial(b, S.torso(Vector2(0, -0.022), 0.028), ID, 0.05, q)
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(48, 0.03), Vector2(32, -0.026), Vector2(12, -0.03)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.01, "strap", [q.trim], null, 0.026, {"round": 0.5})


## ★250: breastplates of blued steel, thunder in the seams.
static func _steel_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var line := [Vector2(3, -0.074 + 0.044 * k), Vector2(28, -0.05 + 0.046 * k), Vector2(56 - 4 * k, 0.004 + 0.044 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.054, "blade", [q.lac[2], q.lac[1], q.lac[0]], q.metal, 0.015 + 0.004 * k, {"band": 0.005, "round": 0.18})
		var seam := [Vector2(3, -0.052), Vector2(28, -0.028), Vector2(54, 0.024)]
		S.on(b, S.torso, seam if s > 0.0 else _flip(seam), 0.011, "blade", [Color("6ffaff")], null, 0.024, {"lit": true, "round": 0.3})
	_chamber(b, S.torso(Vector2(0, -0.026), 0.022), ID, 0.036, 0.014, q)


## ★350: clouds on the lapels, a windmill's wheel between them.
static func _wind_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		S.cloud(b, S.torso(Vector2(s * 26.0, -0.05), 0.016), S.facing(s * 26.0), 0.032, [Color("cdeefa"), Color.WHITE], q.metal, s, 0.0, 9)
		S.cloud(b, S.torso(Vector2(s * 46.0, -0.014), 0.016), S.facing(s * 46.0), 0.025, [Color("cdeefa"), Color.WHITE], q.metal, s, 0.0, 9)
	_wheel(b, S.torso(Vector2(0, -0.03), 0.03), ID, 0.054, q, 5)


## A wheel of curved blades: the wind's rosette.
static func _wheel(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, n := 4, both := false) -> void:
	for k in n:
		var a := TAU * k / n
		var d := Vector3(sin(a), cos(a), 0)
		var fill: Array = [q.lac[2], q.lac[1], q.lac[0]] if k % 2 == 0 or n % 2 == 1 else [q.gem, q.plume[1]]
		S.petal(b, at + basis * (d * r * 0.1), basis * S.aim(d), r * 0.95, r * 0.6, fill, q.metal, {"cut": "petal", "sway": r * 0.34, "rows": 4, "band": r * 0.06, "round": 0.2})
		if both:
			S.petal(b, at + basis * (d * r * 0.1), basis * S.aim(d, Vector3.FORWARD), r * 0.95, r * 0.6, fill, q.metal, {"cut": "petal", "sway": -r * 0.34, "rows": 4, "band": r * 0.06, "round": 0.2})
	S.stone(b, at + basis * Vector3(0, 0, r * 0.1), basis, Vector3(r * 0.46, r * 0.46, r * 0.24), q.gem, q.trim, "oval")


## ★500: a mantle of pearl petals, heaven's six pointed star.
static func _pearl_breast(b: Dictionary, q: Dictionary) -> void:
	for row in 2:
		var n := 11 if row == 0 else 9
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (296.0 / n)
			if absf(yaw) < 12.0:
				continue
			S.petal(b, S.round_at(yaw, Vector2(0.112 + 0.006 * row, 0.1 + 0.006 * row), 0.084 + 0.01 * row), S.facing(yaw, 30.0 + 14.0 * row), 0.082 if row == 0 else 0.052, 0.066 if row == 0 else 0.056, [q.lac[2], q.lac[0]] if row == 0 else [q.lining, q.vest], q.metal, {"cut": "petal", "bend": -0.3, "band": 0.005, "rows": 4})
	_star(b, S.torso(Vector2(0, -0.03), 0.026), ID, 0.056, 6, q.trim, q.metal, 0.5)
	S.stone(b, S.torso(Vector2(0, -0.03), 0.038), ID, Vector3(0.032, 0.032, 0.014), q.gem, q.metal, "oval")


## The Chatur's collar of the god of thunder: tiers of flame, a bolt on the breast.
static func _thunder_breast(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var line := [Vector2(6, -0.07 + 0.03 * k), Vector2(30, -0.06 + 0.03 * k), Vector2(56, -0.02 + 0.026 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.034, "blade", q.plate if k == 0 else [q.lac[2], q.lac[0]], q.trim if k == 0 else metal, 0.018 + 0.003 * k, {"band": 0.004, "round": 0.2})
	for row in 2:
		var n := 11 if row == 0 else 9
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (300.0 / n)
			var front := 0.5 + 0.5 * cos(deg_to_rad(yaw))
			S.petal(b, S.round_at(yaw, Vector2(0.112 + 0.006 * row, 0.1 + 0.006 * row), 0.082 + 0.012 * row), S.facing(yaw, 30.0 + 14.0 * row), (0.068 + 0.02 * front) * (1.0 if row == 0 else 0.62), 0.056 if row == 0 else 0.046, [q.lac[2], q.lac[1]] if row == 0 else q.plate, metal if row == 0 else q.trim, {"cut": "ogee", "bend": -0.3, "band": 0.005, "rows": 4})
	Cuts.band(b, Vector3(0, 0.088, -0.006), ID, Vector2(0.092, 0.08), [Vector2(-0.004, 0.026), Vector2(0.008, 0.016), Vector2(0.018, 0.0), Vector2(0.026, -0.006)], [q.trim, metal, metal, metal.darkened(0.2)], -180, 180, 18)
	_star(b, S.torso(Vector2(0, -0.02), 0.03), ID, 0.05, 8, q.trim, metal, 0.6)
	_bolt(b, S.torso(Vector2(0, 0.036), 0.05), Vector3(0, -1, 0), Vector3.BACK, 0.112, metal, LIGHTNING)


# --- Shoulders --------------------------------------------------------------------------

## The coat's sleeve head, down over the arm.
static func _sleeve(b: Dictionary, at: Vector3, side: float, q: Dictionary, long := 0.1, wide := 0.076) -> void:
	var arm := Basis(Vector3.BACK, side * 0.1)
	# Fuller behind, over the shoulder of the clothes beneath.
	S.coat(b, at + Vector3(side * -0.002, 0.056, -0.014), Vector2(0.044, 0.058), Vector2(wide + 0.004, wide * 1.24), long, -180.0, 180.0, [(q.coat as Color).lightened(0.06), q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal if q.step >= 1 else q.lace, "band": q.band if q.step >= 2 else null, "wide": 0.014, "folds": 0.0, "deep": 0.0, "n": 11, "rows": 2, "bow": 0.55, "basis": arm})


## An epaulette: a domed board edged with a roll of metal, bullion hanging from it.
static func _epaulette(b: Dictionary, at: Vector3, side: float, q: Dictionary, r: float, fringe: float, fill: Array, y := 0.066, wrap := 118.0) -> void:
	var basis := Basis(Vector3.BACK, side * -0.1)
	var top := at + Vector3(side * 0.012, y, 0)
	var from := side * 90.0 - wrap
	var to := side * 90.0 + wrap
	S.coat(b, top, Vector2(0.014, 0.014), Vector2(r, r * 0.94), 0.032, from, to, fill, {"rim": q.trim, "pipe": 0.008, "folds": 0.0, "deep": 0.0, "n": 10, "rows": 2, "bow": 0.72, "basis": basis, "open": false})
	var path := []
	for i in 12:
		path.append(top + basis * (S.round_at(lerpf(from, to, i / 11.0), Vector2(r, r * 0.94), -0.034)))
	Tailor.horn(b, path, Cuts.spread([0.7, 1.0, 1.0, 0.7], 12, 0.0105), [q.metal, q.trim, q.metal], false, 5)
	if fringe > 0.0:
		_fringe(b, top + basis * Vector3(0, -0.038, 0), Vector2(r, r * 0.94) * 0.98, fringe, from, to, [q.trim, q.metal, (q.metal as Color).darkened(0.22)], 12, basis, 1.05)


static func _boss(b: Dictionary, at: Vector3, side: float, q: Dictionary, size := 1.0, y := 0.088) -> void:
	S.stone(b, at + Vector3(side * 0.042, y, 0.03), S.facing(side * 42.0, -46.0), Vector3(0.032, 0.036, 0.016) * size, q.gem, q.metal, "oval")


static func _pauldron(b: Dictionary, q: Dictionary, rank: int, side: float) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var trim: Color = q.trim
	var lac: Array = q.lac
	var grand := side > 0.0
	var at := Vector3(side * -0.008, 0.0, 0)
	match rank:
		Regalia.STAR:
			# A cap of hide under long fringe, a longhorn's horn standing from it.
			_sleeve(b, at, side, q, 0.1)
			_fringe(b, at + Vector3(side * 0.012, 0.03, 0), Vector2(0.09, 0.086), 0.1, side * 90.0 - 118.0, side * 90.0 + 118.0, [(q.hide as Color), (q.hide as Color).lightened(0.2)], 13, Basis(Vector3.BACK, side * -0.1), 1.14, 0.2)
			_epaulette(b, at, side, q, 0.1, 0.0, [(q.hide as Color).lightened(0.16), q.hide])
			var root := at + Vector3(side * 0.04, 0.086, 0)
			var size := 1.0 if grand else 0.72
			Tailor.horn(b, Tailor.curve([root, root + Vector3(side * 0.085, 0.01, 0.0) * size, root + Vector3(side * 0.165, 0.06, -0.01) * size, root + Vector3(side * 0.185, 0.16, -0.03) * size], 3), Cuts.spread([0.036, 0.034, 0.024, 0.0], 10, size), [metal, lac[0], lac[0], lac[1], lac[2]], false, 8)
			Cuts.band(b, root + Vector3(side * 0.012, 0.002, 0), Basis(Vector3.BACK, side * -1.35), Vector2.ONE * 0.038 * size, [Vector2(-0.002, 0.014), Vector2(0.006, 0.006), Vector2(0.006, -0.006), Vector2(-0.002, -0.014)], [trim, metal, metal, metal.darkened(0.2)], -180, 180, 9)
			_boss(b, at, side, q, 1.0, 0.07)
		Regalia.STAR + 1:
			# White fur round a plate of ice, icicles for bullion, a star of frost.
			_sleeve(b, at, side, q, 0.105)
			for k in 5:
				var yaw := side * 90.0 + (k - 2) * 38.0
				S.petal(b, at + Vector3(side * 0.012, 0.024, 0) + S.round_at(yaw, Vector2(0.092, 0.088), 0.0), S.facing(yaw, 14.0), 0.13 - 0.016 * absf(k - 2.0), 0.05, [lac[2], lac[1], lac[0]], trim, {"cut": "blade", "round": 0.3, "band": 0.004, "rows": 4})
			_epaulette(b, at, side, q, 0.098, 0.0, [lac[0], lac[1]], 0.074)
			S.roll(b, at + Vector3(side * 0.012, 0.036, 0), Vector2(0.092, 0.088), 0.03, q.fur, 0.0, 0.0, 14, 5)
			_star(b, at + Vector3(side * 0.056, 0.13 if grand else 0.118, 0.01), S.facing(side * 24.0, -6.0), 0.088 if grand else 0.064, 6, lac[1], trim, 0.32, true)
			_boss(b, at, side, q, 0.7, 0.084)
		Regalia.STAR + 2:
			# Bullion, and an eagle's wing raised from the shoulder.
			_sleeve(b, at, side, q, 0.1)
			_epaulette(b, at, side, q, 0.1, 0.058, [lac[0], lac[1]])
			for k in 5 if grand else 4:
				var u := k / 4.0
				var dir := Vector3(side * lerpf(0.5, 1.0, u), lerpf(1.0, 0.16, u), lerpf(-0.42, -0.72, u))
				S.petal(b, at + Vector3(side * (0.026 + 0.012 * k), 0.092 - 0.006 * k, -0.012), S.aim(dir, Vector3(side * 0.4, 0.3, 1)), (0.27 - 0.034 * k) * (1.0 if grand else 0.78), 0.074, [q.lac[1], q.plume[0], q.plume[1]], metal, {"cut": "feather", "sway": side * -0.03, "band": 0.0045, "rows": 6, "round": 0.2})
			for k in 3:
				S.petal(b, at + Vector3(side * (0.03 + 0.012 * k), 0.088 - 0.004 * k, 0.004), S.aim(Vector3(side * (0.55 + 0.2 * k), 1.0 - 0.35 * k, -0.35), Vector3(side * 0.4, 0.3, 1)), 0.12 - 0.012 * k, 0.05, q.plate, trim, {"cut": "feather", "band": 0.0035, "rows": 4, "round": 0.24})
			_boss(b, at, side, q, 1.15, 0.08)
		Regalia.STAR + 3:
			# A star caught on the shoulder, its tail streaming behind.
			_sleeve(b, at, side, q, 0.105)
			_epaulette(b, at, side, q, 0.1, 0.056, [lac[0], lac[1]])
			var hub := at + Vector3(side * 0.056, 0.13, 0.016)
			for k in 2:
				var path := Tailor.curve([hub, hub + Vector3(side * 0.07, 0.04 - 0.035 * k, -0.05), hub + Vector3(side * (0.15 - 0.01 * k), 0.055 - 0.08 * k, -0.1), hub + Vector3(side * (0.23 - 0.03 * k), 0.12 - 0.12 * k, -0.14)], 3)
				S.lay(b, path, Vector3(side * 0.1, 0.35, 1.0), (0.104 - 0.016 * k) * (1.0 if grand else 0.8), "horn", [trim, q.gem, q.lining, lac[1]], metal if k == 0 else null, {"round": 0.16, "band": 0.004})
			_star(b, hub, S.facing(side * 22.0, -8.0, side * -12.0), 0.09 if grand else 0.066, 5, trim, metal, 0.44, true)
			S.stone(b, hub + S.facing(side * 22.0, -8.0) * Vector3(0, 0, 0.018), S.facing(side * 22.0, -8.0), Vector3(0.034, 0.034, 0.016), q.gem, metal, "oval")
		Regalia.DIVINE:
			_sleeve(b, at, side, q, 0.12, 0.084)
			_epaulette(b, at, side, q, 0.106, 0.066, [lac[0], lac[1]])
			_epaulette(b, at, side, q, 0.07, 0.0, [q.lining, q.band], 0.09)
			_dial(b, at + Vector3(side * 0.062, 0.128, 0.012), S.facing(side * 28.0, -8.0), 0.062 if grand else 0.048, q, true)
		Regalia.SET, Regalia.DRAGON:
			_sleeve(b, at, side, q, 0.1)
			for k in 3:
				# Lames of blued steel, light in the last seam.
				var y := 0.07 - 0.028 * k
				S.coat(b, at + Vector3(side * 0.01, y, 0), Vector2.ONE * (0.03 + 0.036 * k), Vector2.ONE * (0.088 + 0.012 * k), 0.046, side * 90.0 - 92.0, side * 90.0 + 92.0, [lac[0], lac[1], lac[2]], {"rim": metal if k < 2 else q.lace, "pipe": 0.0065, "folds": 0.0, "deep": 0.0, "n": 8, "rows": 1, "bow": 0.8, "open": false, "cut": func(x: float) -> float: return 1.0 - 0.3 * absf(x)})
			var dir := Vector3(side * 0.72, 0.86, -0.12).normalized()
			var hub := at + Vector3(side * 0.034, 0.088, 0.0)
			var turn := S.aim(-dir, Vector3.BACK)
			var size := 1.0 if grand else 0.74
			# The drum, and the barrels standing out of it, their mouths alight.
			Tailor.turn(b, hub, turn, [Vector2(0.03, 0.07) * size, Vector2(0.064, 0.064) * size, Vector2(0.07, 0.05) * size, Vector2(0.07, 0.0) * size, Vector2(0.058, -0.02) * size], [trim, metal, lac[1], lac[1], lac[2]], 12)
			for k in 3:
				var a := TAU * k / 3.0 + PI * 0.5
				var off := turn * Vector3(cos(a), 0, sin(a)) * 0.034 * size
				_barrel(b, hub + off + dir * 0.05 * size, turn, (0.17 if k == 0 else 0.14) * size, 0.024 * size, q)
			Cuts.band(b, hub + dir * 0.118 * size, turn, Vector2.ONE * 0.054 * size, [Vector2(0.0, 0.011), Vector2(0.007, 0.006), Vector2(0.007, -0.006), Vector2(0.0, -0.011)], [trim, metal, metal, metal.darkened(0.25)], -180, 180, 12)
			_boss(b, at, side, q, 1.2, 0.076)
		Regalia.SKY:
			_sleeve(b, at, side, q, 0.105)
			_epaulette(b, at, side, q, 0.1, 0.05, [lac[0], lac[1]])
			for k in 2:
				S.cloud(b, at + Vector3(side * (0.115 - 0.085 * k), 0.07 + 0.024 * k, 0.01 + 0.04 * k), S.facing(side * (40.0 - 18.0 * k), -10.0), 0.05, [Color("cdeefa"), Color.WHITE], metal, side, PI * (0.5 - 0.5 * side))
			_wheel(b, at + Vector3(side * 0.07, 0.142 if grand else 0.128, -0.012), S.facing(side * 24.0, -8.0), 0.115 if grand else 0.084, q, 4, true)
		Regalia.HEAVEN:
			_sleeve(b, at, side, q, 0.115, 0.082)
			for row in 3:
				for k in 5 - row:
					var off := k - (4 - row) * 0.5
					var yaw := side * 90.0 + off * 36.0
					S.petal(b, at + S.round_at(yaw, Vector2(0.036, 0.036), 0.028 + 0.021 * row), S.facing(yaw, 34.0 + 20.0 * row), (0.158 - 0.028 * row) * (1.08 if grand else 0.96), 0.088, [lac[2], lac[1], lac[0]] if row != 1 else [q.lining, q.vest], metal, {"cut": "petal", "bend": -0.2 - 0.36 * row, "band": 0.006, "rows": 5, "round": 0.18})
			for k in 3:
				# Swan feathers of white gold behind the star.
				S.petal(b, at + Vector3(side * (0.034 + 0.01 * k), 0.092, -0.022), S.aim(Vector3(side * (0.42 + 0.36 * k), 1.0 - 0.34 * k, -0.4), Vector3(side * 0.35, 0.3, 1)), (0.23 - 0.03 * k) * (1.0 if grand else 0.8), 0.08, [q.plume[0], q.plume[1], q.plume[2]], metal, {"cut": "feather", "sway": side * -0.035, "band": 0.005, "rows": 6, "round": 0.18})
			_star(b, at + Vector3(side * 0.06, 0.12, 0.03), S.facing(side * 26.0, -14.0), 0.062, 6, trim, metal, 0.5)
			S.stone(b, at + Vector3(side * 0.066, 0.123, 0.043), S.facing(side * 26.0, -14.0), Vector3(0.034, 0.034, 0.014), q.gem, metal, "oval")
		Regalia.CHATUR:
			_sleeve(b, at, side, q, 0.1)
			for row in 3:
				for k in 5 - row:
					var off := k - (4 - row) * 0.5
					var yaw := side * 90.0 + off * 36.0
					S.petal(b, at + S.round_at(yaw, Vector2(0.036, 0.036), 0.026 + 0.021 * row), S.facing(yaw, 34.0 + 20.0 * row), 0.17 - 0.03 * row, 0.088, [lac[2], lac[1], lac[0]] if row != 1 else q.plate, metal if row != 1 else trim, {"cut": "ogee", "bend": -0.2 - 0.36 * row, "band": 0.006, "rows": 5, "round": 0.2})
			for k in 3 if grand else 2:
				# The thunderbolts he throws, standing in a fan.
				var a := deg_to_rad((20.0 + 34.0 * k) if grand else (30.0 + 38.0 * k))
				_bolt(b, at + Vector3(side * (0.03 + 0.016 * k), 0.082 - 0.012 * k, -0.02 - 0.012 * k), Vector3(side * sin(a), cos(a), -0.2), Vector3(side * 0.15, 0.2, 1), (0.27 - 0.03 * k) * (1.0 if grand else 0.85), metal, LIGHTNING)
			_boss(b, at, side, q, 1.4, 0.082)
		_:
			match step:
				0:
					_sleeve(b, at, side, q, 0.092)
					if grand and t_of(rank) >= 1:
						# A patch of hide, laced.
						S.coat(b, at + Vector3(side * 0.008, 0.066, 0), Vector2(0.014, 0.014), Vector2(0.084, 0.08), 0.056, side * 90.0 - 96.0, side * 90.0 + 96.0, [(q.hide as Color).lightened(0.12), q.hide], {"rim": q.lace if t_of(rank) == 1 else metal, "folds": 0.0, "deep": 0.0, "n": 10, "rows": 2, "bow": 0.7, "open": false, "cut": func(x: float) -> float: return 1.0 - 0.35 * absf(x)})
						S.stud(b, at + Vector3(side * 0.05, 0.05, 0.03), S.facing(side * 60.0, -30.0), 0.013, metal)
				1:
					_sleeve(b, at, side, q, 0.1)
					_epaulette(b, at, side, q, 0.088, 0.04, [q.lining if t_of(rank) != 4 else q.coat, q.coat])
					S.stud(b, at + Vector3(side * 0.036, 0.062, 0.016), S.facing(side * 60.0, -66.0), 0.017, q.trim)
				_:
					# A short cape of the coat's cloth under the bullion.
					_sleeve(b, at, side, q, 0.1)
					S.coat(b, at + Vector3(side * 0.008, 0.064, 0), Vector2(0.03, 0.03), Vector2(0.112, 0.108), 0.1, side * 90.0 - 112.0, side * 90.0 + 112.0, [q.coat, (q.coat as Color).darkened(0.08)], {"rim": metal, "band": q.band, "wide": 0.012, "lining": q.lining, "folds": 4, "deep": 0.004, "n": 12, "rows": 2, "bow": 0.6})
					_epaulette(b, at, side, q, 0.094 if step == 2 else 0.1, 0.05, [q.lining, q.coat], 0.078)
					_star(b, at + Vector3(side * 0.046, 0.074 if step == 2 else 0.078, 0.034), S.facing(side * 44.0, -56.0), 0.034 if step == 2 else 0.046, 5 if step == 2 else 6, trim, metal)
					if step == 3:
						S.stone(b, at + Vector3(side * 0.05, 0.084, 0.039), S.facing(side * 44.0, -56.0), Vector3(0.022, 0.022, 0.012), q.gem, metal, "oval")


## A gun's barrel standing along [param turn]'s y: rings, a flared mouth, light down it.
static func _barrel(b: Dictionary, at: Vector3, turn: Basis, long: float, r: float, q: Dictionary) -> void:
	Tailor.turn(b, at, turn, [Vector2(r * 0.62, long), Vector2(r * 1.2, long * 0.99), Vector2(r * 1.32, long * 0.9), Vector2(r * 0.94, long * 0.84), Vector2(r * 0.86, long * 0.4), Vector2(r, 0.0)], [q.trim, q.trim, q.metal, q.lac[1], q.lac[0], q.lac[2]], 8)
	Tailor.turn(b, at, turn, [Vector2(0.0, long * 0.94), Vector2(r * 0.66, long * 1.005)], [Color.WHITE, q.gem], 8, true)


# --- Waist ------------------------------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var hide: Color = q.hide
	# The coat's own waist under the belt, so that no gap opens when he bends.
	for half: Array in [[24.0, 336.0, q.coat, 12], [-24.0, 24.0, q.vest, 4]]:
		S.coat(b, Vector3(0, 0.198, -0.005), Vector2(0.12, 0.107), Vector2(0.135, 0.122), 0.112, half[0], half[1], [half[2]], {"n": half[3], "rows": 1, "folds": 0.0, "deep": 0.0})
	match rank:
		Regalia.STAR: _rider_skirt(b, q)
		Regalia.STAR + 1: _winter_skirt(b, q)
		Regalia.STAR + 2: _admiral_skirt(b, q)
		Regalia.STAR + 3: _wanderer_skirt(b, q)
		Regalia.DIVINE: _hour_skirt(b, q)
		Regalia.SET, Regalia.DRAGON: _steel_skirt(b, q)
		Regalia.SKY: _wind_skirt(b, q)
		Regalia.HEAVEN: _pearl_skirt(b, q)
		Regalia.CHATUR: _thunder_skirt(b, q)
		_: _duster(b, q, rank)
	# The gun belt: one straight, one slung to the right hip, edged and studded.
	var rim: Color = metal if step >= 1 else hide.lightened(0.28)
	Cuts.band(b, Vector3(0, 0.092, -0.005), ID, Vector2(0.137, 0.124), [Vector2(0.0, 0.028), Vector2(0.009, 0.023), Vector2(0.011, 0.018), Vector2(0.011, -0.018), Vector2(0.009, -0.023), Vector2(0.0, -0.028)], [rim, rim, hide.lightened(0.14), hide, rim, rim.darkened(0.2)], -180, 180, 14)
	Cuts.band(b, Vector3(0, 0.062, -0.005), Basis(Vector3.BACK, 0.17), Vector2(0.147, 0.134), [Vector2(0.0, 0.019), Vector2(0.008, 0.014), Vector2(0.008, -0.014), Vector2(0.0, -0.019)], [rim, hide.lightened(0.18), hide.lightened(0.04), hide.darkened(0.25)], -180, 180, 16)
	for k in 5 if step >= 1 else 3:
		# Spare rounds in the slung belt.
		var yaw := 34.0 + 13.0 * k
		var at := S.round_at(yaw, Vector2(0.157, 0.144), 0.062 + sin(deg_to_rad(yaw)) * 0.026)
		Tailor.horn(b, [at - Vector3(0, 0.02, 0), at + Vector3(0, 0.012, 0)], [0.0088, 0.0088], [q.trim, metal], false, 5)
		Tailor.horn(b, [at + Vector3(0, 0.012, 0), at + Vector3(0, 0.028, 0)], [0.008, 0.0], [q.gem, q.gem], step >= 1, 5)
	S.purse(b, hide, rim, q.gem if step >= 1 else hide.lightened(0.4))
	for s: float in [-1.0, 1.0]:
		_holster(b, q, s)
	_buckle(b, q, rank)


static func _buckle(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var at := Vector3(0, 0.09, 0.132)
	if step == 0:
		S.petal(b, at + Vector3(0, 0.024, 0), ID, 0.05, 0.06, [q.metal], q.trim, {"cut": "strap", "rows": 2, "round": 0.1, "band": 0.008})
		return
	match rank:
		Regalia.STAR: _skull(b, at + Vector3(0, 0.004, 0.008), ID, 0.044, q)
		Regalia.STAR + 1: _star(b, at, ID, 0.052, 6, q.lac[0], q.trim, 0.42)
		Regalia.DIVINE: _dial(b, at + Vector3(0, 0, 0.004), ID, 0.044, q)
		Regalia.SKY: _wheel(b, at + Vector3(0, 0, 0.004), ID, 0.052, q, 5)
		Regalia.CHATUR: _star(b, at, ID, 0.056, 8, q.trim, q.metal, 0.6)
		_: _chamber(b, at, ID, 0.03 + 0.0014 * step, 0.014, q)
	if rank in [Regalia.STAR + 1, Regalia.CHATUR]:
		S.stone(b, at + Vector3(0, 0, 0.012), ID, Vector3(0.034, 0.034, 0.014), q.gem, q.metal, "oval")


## A pistol's holster on the thigh, tooled and tied.
static func _holster(b: Dictionary, q: Dictionary, s: float) -> void:
	var step: int = q.step
	var hide: Color = q.hide
	var rim: Color = q.lace if step != 8 else q.metal
	var yaw := s * 94.0
	var turn := S.facing(yaw, 20.0, -s * 7.0)
	var at := S.round_at(yaw, HIP + Vector2(0.03, 0.03), 0.062)
	S.petal(b, at, turn, 0.15, 0.086, [hide.lightened(0.16), hide, hide.darkened(0.12)], rim, {"cut": "tail", "rows": 5, "round": 0.3, "band": 0.005})
	S.petal(b, at + turn * Vector3(0, 0.014, 0.012), turn, 0.06, 0.096, [hide.lightened(0.24), hide.lightened(0.1)], q.metal, {"cut": "shield", "rows": 4, "round": 0.24, "band": 0.0055})
	if step >= 1:
		_star(b, at + turn * Vector3(0, -0.012, 0.025), turn, 0.02, 5, q.trim)


## A coat's long skirts, split behind: [param o] long, hem (half widths), from (where the
## front opens, degrees), cut, band, over (a second layer's length).
static func _tails(b: Dictionary, q: Dictionary, o: Dictionary) -> void:
	var coat: Color = q.coat
	var hem: Vector2 = o.get("hem", Vector2(0.236, 0.232))
	var from: float = o.get("from", 52.0)
	for s: float in [-1.0, 1.0]:
		var a := from if s > 0.0 else 182.0
		S.coat(b, Vector3(0, 0.078, -0.005), HIP, hem, o.long, a, a + 178.0 - from, [coat, coat, coat.darkened(0.12)], {"rim": q.lace, "band": q.band if o.get("band", true) else null, "wide": o.get("wide", 0.018), "lining": q.lining, "gap": 0.009, "folds": 3, "deep": 0.013, "n": 10, "rows": 3, "bow": 0.85, "cut": o.get("cut", Callable())})
		# The front corners turned back on their lining.
		if o.get("turned", true):
			S.petal(b, S.round_at(s * (from + 7.0), HIP + Vector2(0.004, 0.004), 0.066), S.facing(s * (from + 10.0), 19.0, s * -5.0), float(o.long) * 0.8, 0.084, [q.lining], q.lace, {"cut": "horn", "bend": 0.12, "rows": 5, "round": 0.08, "band": 0.006})


static func _under(b: Dictionary, q: Dictionary, c: Color, long := 0.1) -> void:
	S.coat(b, Vector3(0, 0.07, -0.005), Vector2(0.132, 0.12), Vector2(0.156, 0.146), long, -180.0, 180.0, [c, c.darkened(0.14)], {"rim": q.metal if q.step >= 1 else null, "pipe": 0.005, "folds": 6, "deep": 0.005, "n": 18, "rows": 1})


static func _hang(b: Dictionary, yaws: Array, y: float, long: float, wide: float, lean: float, fill: Array, rim: Color, cut := "ogee", out := 0.01, bend := -0.1) -> void:
	for s: float in [-1.0, 1.0]:
		for yaw: float in yaws:
			S.petal(b, S.round_at(s * yaw, HIP + Vector2(out, out), y), S.facing(s * yaw, lean), long, wide, fill, rim, {"cut": cut, "bend": bend, "rows": 5, "round": 0.18, "band": 0.0055})


static func _duster(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var coat: Color = q.coat
	if step == 0:
		_under(b, q, q.vest, 0.07)
		S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.206, 0.2), 0.165 + 0.012 * t_of(rank), 50.0, 310.0, [coat, coat, coat.darkened(0.12)], {"rim": q.lace, "lining": q.lining, "gap": 0.011, "folds": 5, "deep": 0.009, "n": 15, "rows": 2, "cut": func(x: float) -> float: return 1.0 - 0.1 * absf(x)})
		return
	_under(b, q, q.vest, 0.075)
	_tails(b, q, {"long": 0.232 if step == 1 else (0.285 if step == 2 else 0.305), "band": step >= 2, "hem": Vector2(0.228, 0.222) if step == 1 else Vector2(0.246, 0.242), "cut": func(x: float) -> float: return 0.94 + 0.06 * absf(x)})
	if step >= 2:
		# A cape of the skirts over them, scalloped.
		S.coat(b, Vector3(0, 0.086, -0.005), HIP + Vector2(0.006, 0.006), Vector2(0.222, 0.216), 0.135, 97.0, 263.0, [coat, coat.darkened(0.08)], {"rim": q.metal, "lining": q.lining, "gap": 0.011, "folds": 5, "deep": 0.008, "n": 15, "rows": 1, "cut": _points(5.0, 0.2)})
	if step == 3:
		S.petal(b, S.round_at(0.0, HIP, 0.074), S.facing(0.0, 8.0), 0.17, 0.08, [q.band], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.08, "band": 0.007})


## ★50: chaps with long fringe, a striped blanket hanging behind.
static func _rider_skirt(b: Dictionary, q: Dictionary) -> void:
	var hide: Color = q.hide
	_under(b, q, q.coat, 0.1)
	for band in 5:
		var tone: Color = [q.coat, F.satin(Color("f4e2b8")), F.satin(Color("e0503a")), q.lining, q.coat][band]
		var top := 0.078 - 0.058 * band
		S.coat(b, Vector3(0, top, -0.005 - 0.004 * band), HIP.lerp(Vector2(0.24, 0.25), band / 5.0), HIP.lerp(Vector2(0.24, 0.25), (band + 1) / 5.0), 0.06, 116.0 - 2.0 * band, 244.0 + 2.0 * band, [tone], {"folds": 4, "deep": 0.004 + 0.002 * band, "n": 14, "rows": 1, "bow": 1.0})
	_fringe(b, Vector3(0, -0.21, -0.025), Vector2(0.238, 0.248), 0.05, 106.0, 254.0, [q.trim, q.metal], 15, ID, 1.04, 0.2)
	for s: float in [-1.0, 1.0]:
		var yaw := s * 58.0
		var turn := S.facing(yaw, 11.0)
		var at := S.round_at(yaw, HIP + Vector2(0.004, 0.004), 0.07)
		S.petal(b, at, turn, 0.24, 0.17, [hide.lightened(0.16), hide, hide.darkened(0.06)], q.metal, {"cut": "tail", "rows": 6, "round": 0.16, "band": 0.007})
		for k in 2:
			_star(b, at + turn * Vector3(0, -0.07 - 0.07 * k, 0.024), turn, 0.026 - 0.006 * k, 5, q.trim, q.metal)
		_fringe(b, Vector3(0, -0.005, -0.005), Vector2(0.176, 0.166), 0.16, 90.0 if s > 0.0 else 232.0, 128.0 if s > 0.0 else 270.0, [hide, hide.lightened(0.24)], 6, ID, 1.2, 0.24)


## ★100: a coat hemmed in white fur.
static func _winter_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var hem := Vector2(0.24, 0.236)
	_under(b, q, q.lining, 0.11)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, hem, 0.27, 54.0, 306.0, [coat, coat, coat.lightened(0.2)], {"band": q.band, "wide": 0.026, "lining": q.lining, "gap": 0.011, "folds": 5, "deep": 0.006, "n": 25, "rows": 3, "bow": 0.85})
	var fur: Array = q.fur
	var path := []
	for i in 5:
		path.append(S.round_at(54.0 + i, HIP.lerp(hem, pow(i / 4.0, 0.85)) + Vector2(0.004, 0.004), 0.078 - 0.27 * i / 4.0) + Vector3(0, 0, -0.005))
	for i in range(1, 16):
		path.append(S.round_at(lerpf(58.0, 302.0, i / 16.0), hem + Vector2(0.004, 0.004), -0.192) + Vector3(0, 0, -0.005))
	for i in 5:
		path.append(S.round_at(302.0 + i, HIP.lerp(hem, pow(1.0 - i / 4.0, 0.85)) + Vector2(0.004, 0.004), -0.192 + 0.27 * i / 4.0) + Vector3(0, 0, -0.005))
	var radii := []
	for i in path.size():
		radii.append((0.027 if i > 3 and i < path.size() - 4 else 0.019) * (1.0 + 0.1 * (i % 2)))
	Tailor.horn(b, path, radii, [fur[0], fur[1], fur[0]], false, 6)
	_hang(b, [62.0, 112.0, 158.0], 0.084, 0.15, 0.094, 27.0, [q.lac[2], q.lac[1], q.lac[0]], q.trim, "blade", 0.012)
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 9.0), 0.17, 0.076, [q.band], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.08, "band": 0.007})


## ★150: an admiral's coat cut away before, two long tails over an eagle's.
static func _admiral_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, q.vest, 0.085)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (174.0 - 24.0 * k)
			S.petal(b, S.round_at(yaw, HIP - Vector2(0.004, 0.004), 0.074), S.facing(yaw, 20.0 + 2.0 * k, -s * 3.0), 0.345 - 0.035 * k, 0.1, [q.plume[0], q.plume[1], q.plume[2]], q.metal, {"cut": "feather", "bend": 0.12, "rows": 6, "round": 0.18, "band": 0.005})
		var a := 60.0 if s > 0.0 else 184.0
		S.coat(b, Vector3(0, 0.08, -0.005), HIP + Vector2(0.004, 0.004), Vector2(0.226, 0.23), 0.27, a, a + 116.0, [coat, coat, coat.darkened(0.1)], {"rim": q.metal, "band": q.band, "wide": 0.02, "lining": q.lining, "gap": 0.009, "folds": 3, "deep": 0.012, "n": 10, "rows": 3, "cut": func(x: float) -> float: return lerpf(0.5, 1.0, smoothstep(-1.0, 0.5, x * s))})
	_hang(b, [52.0, 92.0], 0.086, 0.13, 0.092, 28.0, [q.lac[0], q.lac[1]], q.metal, "ogee", 0.014)
	for s: float in [-1.0, 1.0]:
		S.sash(b, [S.round_at(s * 30.0, HIP + Vector2(0.012, 0.012), 0.08), S.round_at(s * 34.0, HIP + Vector2(0.03, 0.03), 0.02), S.round_at(s * 32.0, HIP + Vector2(0.036, 0.036), -0.05), S.round_at(s * 36.0, HIP + Vector2(0.05, 0.05), -0.11)], S.facing(s * 30.0, 12.0).z, 0.04, 0.056, [q.silk, q.plume[0]], q.metal, null, 2, 0.0045)


## ★200: a train of night sewn with stars.
static func _wanderer_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var hem := Vector2(0.262, 0.266)
	var long := 0.325
	_under(b, q, q.lac[1], 0.11)
	S.coat(b, Vector3(0, 0.074, -0.005), HIP - Vector2(0.003, 0.003), hem, long, 54.0, 306.0, [coat, coat, coat.lerp(q.lining, 0.4)], {"rim": q.metal, "band": q.band, "wide": 0.022, "lining": q.lining, "gap": 0.011, "folds": 6, "deep": 0.013, "n": 24, "rows": 3, "bow": 0.85, "cut": func(x: float) -> float: return 0.8 + 0.16 * (1.0 - absf(x)) - 0.08 * absf(sin(PI * 3.0 * (x + 1.0)))})
	for spot: Array in [[76.0, 0.5, 0.026], [112.0, 0.72, 0.03], [146.0, 0.44, 0.022], [172.0, 0.76, 0.034], [204.0, 0.5, 0.026], [236.0, 0.74, 0.03], [278.0, 0.56, 0.024]]:
		var u: float = spot[1]
		var yaw: float = spot[0]
		_star(b, S.round_at(yaw, HIP.lerp(hem, pow(u, 0.85)) + Vector2(0.018, 0.018), 0.074 - long * 0.9 * u), S.facing(yaw, 16.0, yaw), float(spot[2]), 4, q.trim, null, 0.36)
	_hang(b, [64.0, 106.0], 0.084, 0.16, 0.1, 25.0, [q.lac[2], q.lac[1], q.lac[0]], q.metal, "ogee", 0.012)
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 8.0), 0.19, 0.082, [q.band], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.08, "band": 0.007})


## The divine coat: full, pleated, edged in the key of the hours.
static func _hour_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	S.coat(b, Vector3(0, 0.07, -0.005), Vector2(0.134, 0.122), Vector2(0.2, 0.2), 0.165, -180.0, 180.0, [q.vest, q.band], {"rim": q.metal, "folds": 7, "deep": 0.008, "n": 21, "rows": 1})
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.262, 0.262), 0.315, 48.0, 312.0, [coat, coat, coat.darkened(0.06)], {"rim": q.metal, "band": q.band, "wide": 0.028, "lining": q.lining, "gap": 0.011, "folds": 8, "deep": 0.012, "n": 24, "rows": 3, "bow": 0.85, "cut": func(x: float) -> float: return 0.86 + 0.12 * (1.0 - absf(x))})
	S.coat(b, Vector3(0, 0.088, -0.005), HIP + Vector2(0.006, 0.006), Vector2(0.222, 0.214), 0.12, 60.0, 300.0, [q.vest, q.vest], {"rim": q.metal, "lining": q.lining, "gap": 0.011, "folds": 6, "deep": 0.007, "n": 24, "rows": 2, "cut": _points(6.0, 0.24)})
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 8.0), 0.21, 0.082, [q.silk, q.lining], q.metal, {"cut": "tail", "bend": -0.05, "round": 0.08, "band": 0.007})
	for s: float in [-1.0, 1.0]:
		Couture.tassel(b, S.round_at(s * 24.0, HIP + Vector2(0.018, 0.018), 0.05), Basis(Vector3.BACK, s * 0.1), 0.1, Color(q.gem, 1.0), q.metal)


## ★250: tassets of steel over the long coat, every hem alight.
static func _steel_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, q.vest, 0.1)
	_tails(b, q, {"long": 0.315, "hem": Vector2(0.256, 0.256), "wide": 0.022, "cut": _points(3.0, 0.16)})
	_hang(b, [64.0, 106.0, 150.0], 0.084, 0.165, 0.108, 25.0, [q.lac[0], q.lac[1], q.lac[2]], q.metal, "shield", 0.012)
	_hang(b, [64.0, 106.0, 150.0], 0.086, 0.088, 0.088, 33.0, [q.lac[2], q.lac[1]], q.lace, "ogee", 0.024)
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 8.0), 0.19, 0.084, [q.lac[1], q.lac[2]], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.16, "band": 0.007})
	_bolt(b, S.round_at(0.0, HIP + Vector2(0, 0.018), 0.044), Vector3(0, -1, 0.1), Vector3.BACK, 0.13, q.metal, Color("6ffaff"))


## ★350: a coat whose hem breaks into cloud, two sashes afloat.
static func _wind_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var hem := Vector2(0.25, 0.25)
	_under(b, q, q.vest, 0.1)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, hem, 0.3, 54.0, 306.0, [coat, coat, q.lac[0]], {"rim": q.metal, "lining": q.lining, "gap": 0.011, "folds": 6, "deep": 0.012, "n": 24, "rows": 3, "bow": 0.85, "cut": _points(6.0, 0.12)})
	for k in 6:
		var yaw := 62.0 + 47.2 * k
		S.cloud(b, S.round_at(yaw, hem + Vector2(0.004, 0.004), -0.182 + 0.02 * (k % 2)), S.facing(yaw, 12.0), 0.05, [Color("cdeefa"), Color.WHITE], q.metal, 1.0 if k < 3 else -1.0, 0.0, 9)
	_hang(b, [62.0, 104.0, 146.0], 0.084, 0.14, 0.1, 27.0, [q.lac[2], q.lac[1], q.lac[0]], q.metal, "petal", 0.012)
	for s: float in [-1.0, 1.0]:
		var root := S.round_at(s * 118.0, HIP + Vector2(0.016, 0.016), 0.09)
		S.sash(b, [root, root + Vector3(s * 0.08, 0.02, -0.05), root + Vector3(s * 0.15, -0.05, -0.1), root + Vector3(s * 0.23, -0.03, -0.14), root + Vector3(s * 0.29, -0.13, -0.17)], Vector3(s * 0.3, 0.42, -0.85), 0.05, 0.095, [q.silk, (q.silk as Color).lightened(0.4)], q.metal, null, 3, 0.0045)
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 8.0), 0.18, 0.08, [q.silk, q.lac[0]], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.1, "band": 0.007})


## ★500: three tiers of pearl petals over a jade train.
static func _pearl_skirt(b: Dictionary, q: Dictionary) -> void:
	S.coat(b, Vector3(0, 0.074, -0.005), HIP - Vector2(0.004, 0.004), Vector2(0.258, 0.262), 0.32, 54.0, 306.0, [q.lining, q.lining], {"rim": q.metal, "lining": q.band, "gap": 0.011, "folds": 6, "deep": 0.012, "n": 24, "rows": 3, "bow": 0.85, "cut": func(x: float) -> float: return 0.84 + 0.14 * (1.0 - absf(x))})
	_under(b, q, q.vest, 0.12)
	_hang(b, [162.0, 126.0, 92.0, 60.0], 0.08, 0.27, 0.136, 21.0, [q.lac[2], q.lac[1], q.lac[0]], q.metal, "petal", 0.006, 0.05)
	_hang(b, [144.0, 109.0, 74.0], 0.088, 0.14, 0.11, 32.0, [q.vest, q.lac[0]], q.metal, "petal", 0.018)
	S.petal(b, S.round_at(0.0, HIP, 0.078), S.facing(0.0, 8.0), 0.2, 0.086, [q.band], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.1, "band": 0.007})
	for s: float in [-1.0, 1.0]:
		Couture.tassel(b, S.round_at(s * 22.0, HIP + Vector2(0.02, 0.02), 0.05), Basis(Vector3.BACK, s * 0.1), 0.11, Color(q.lining, 1.0), q.metal)


## The Chatur's skirts: a coat of black and gold under tongues of flame, bolts between.
static func _thunder_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, q.lining, 0.12)
	S.coat(b, Vector3(0, 0.076, -0.005), HIP, Vector2(0.264, 0.264), 0.31, 54.0, 306.0, [coat, coat, coat.lightened(0.05)], {"rim": q.metal, "band": q.band, "wide": 0.024, "lining": q.lining, "gap": 0.011, "folds": 6, "deep": 0.013, "n": 24, "rows": 3, "bow": 0.85, "cut": _points(6.0, 0.2)})
	_hang(b, [162.0, 126.0, 92.0, 60.0], 0.084, 0.21, 0.116, 25.0, [q.lac[2], q.lac[1], q.lac[0]], q.metal, "ogee", 0.008)
	_hang(b, [144.0, 109.0, 75.0], 0.09, 0.125, 0.09, 33.0, q.plate, q.trim, "ogee", 0.02)
	S.petal(b, S.round_at(0.0, HIP, 0.078), S.facing(0.0, 8.0), 0.22, 0.09, [q.band], q.metal, {"cut": "tail", "bend": -0.06, "round": 0.1, "band": 0.008})
	_bolt(b, S.round_at(0.0, HIP + Vector2(0, 0.022), 0.03), Vector3(0, -1, 0.08), Vector3.BACK, 0.13, q.metal, LIGHTNING)


# --- Hats -------------------------------------------------------------------------------

const HAT := Vector3(0, 0.234, -0.012)
const BAND := Vector2(0.186, 0.18)


## The set of a hat on the hair: tipped back, a little to one side.
static func _lean(tip := 0.05, back := 0.13) -> Basis:
	return Basis(Vector3.RIGHT, -back) * Basis(Vector3.BACK, tip)


## A hat. [param brim]: Callable(yaw in radians) -> Vector2(how far it reaches out, how far
## its edge is raised). [param o]: tall, taper (the crown's top to its foot), dent (a crease
## down its middle), pinch (how the crease narrows the front), fill, lining, ribbon, rim, tip.
static func _hat(b: Dictionary, q: Dictionary, brim: Callable, o := {}) -> void:
	var lean: Basis = o.get("lean", _lean(o.get("tip", 0.05)))
	var c: Color = o.get("fill", q.hat)
	var lining: Color = o.get("lining", q.lining if q.step >= 1 else c.darkened(0.3))
	if q.step >= 1:
		# No woven crests under the brim: they would be drawn out of shape there.
		lining = F.satin(Color(lining, 1.0))
	var rim: Color = o.get("rim", q.metal if q.step >= 1 else (q.hide as Color).lightened(0.2))
	var ribbon: Color = o.get("ribbon", q.silk)
	var n: int = o.get("n", 26)
	var spot := func(a: float, u: float, drop: float) -> Vector3:
		var e: Vector2 = brim.call(a)
		var out := e.x * u + clampf(e.y * 6.0, 0.0, 1.0) * maxf(drop, 0.0) * 0.8
		return HAT + lean * Vector3(sin(a) * (BAND.x + out), e.y * pow(u, 1.7) - drop, cos(a) * (BAND.y + out))
	var edge: float = o.get("edge", 0.1)
	for face in 2:
		var pts := []
		var cols := []
		var hints := []
		var rows := [[0.0, 0], [0.55, 0], [1.0 - edge, 0], [1.0 - edge, 1], [1.0, 1]] if face == 0 else [[0.0, 0], [0.55, 0], [1.0 - edge, 0], [1.0 - edge * 0.6, 1], [1.0, 1]]
		for row in rows:
			var u: float = row[0]
			var line := []
			var tint := []
			var out := []
			for k in n + 1:
				var a := TAU * k / n
				line.append(spot.call(a, u, 0.009 * (1.0 - u) + 0.003 if face == 1 else -0.0025))
				tint.append(rim if int(row[1]) == 1 else (c.darkened(0.16 * (1.0 - u)) if face == 0 else lining.darkened(0.35 * (1.0 - u))))
				out.append(lean.y * (1.0 if face == 0 else -1.0))
			pts.append(line)
			cols.append(tint)
			hints.append(out)
		K.grid(b, pts, cols, hints)
	# The crown.
	var tall: float = o.get("tall", 0.15)
	if tall <= 0.0:
		return
	var taper: float = o.get("taper", 0.84)
	var dent: float = o.get("dent", 0.3)
	var pinch: float = o.get("pinch", 0.16)
	var pts := []
	var cols := []
	var hints := []
	for row in [[1.0, 0.0, 0.0], [0.99, 0.35, 0.0], [lerpf(1.0, taper, 0.8), 0.76, 0.0], [taper, 0.94, 0.1], [taper * 0.86, 1.0, 0.4], [taper * 0.5, 1.0, 0.9], [0.0, 1.0, 1.0]]:
		var line := []
		var tint := []
		var out := []
		for k in 17:
			var a := TAU * k / 16.0
			var x := sin(a) * float(row[0])
			var z := cos(a) * float(row[0])
			var low := dent * float(row[2]) * (1.0 - smoothstep(0.0, 0.62, absf(x)))
			x *= 1.0 - pinch * pow(maxf(0.0, cos(a)), 2.0) * float(row[1])
			line.append(HAT + lean * Vector3(x * BAND.x, tall * (float(row[1]) - low), z * BAND.y))
			tint.append(c.lightened(0.07 * float(row[1])).darkened(0.25 * low))
			out.append(lean * Vector3(sin(a) * (1.0 - 0.8 * float(row[2])), 0.3 + float(row[2]), cos(a) * (1.0 - 0.8 * float(row[2]))))
		pts.append(line)
		cols.append(tint)
		hints.append(out)
	K.grid(b, pts, cols, hints)
	Cuts.band(b, HAT, lean, BAND, [Vector2(0.002, 0.05), Vector2(0.007, 0.046), Vector2(0.007, 0.04), Vector2(0.008, 0.039), Vector2(0.009, 0.01), Vector2(0.004, 0.002)], [rim, rim, rim, ribbon, ribbon.darkened(0.1), ribbon.darkened(0.35)], -180, 180, 16)


## A place on the hat's band: [param yaw] degrees round, [param up] over the brim.
static func _on_hat(yaw: float, up := 0.03, out := 0.012, lean := Basis.IDENTITY) -> Vector3:
	var turn := lean if lean != ID else _lean()
	return HAT + turn * S.round_at(yaw, BAND + Vector2(out, out), up)


## A long plume from the band's left side, sweeping up and back.
static func _plume(b: Dictionary, q: Dictionary, at: Vector3, long: float, wide: float, fan := 0.0, side := 1.0) -> void:
	var path := Tailor.curve([at, at + Vector3(side * (0.09 + fan * 0.3), 0.12 - fan * 0.2, -0.06) * long, at + Vector3(side * (0.15 + fan), 0.2 - fan * 0.6, -0.2) * long, at + Vector3(side * (0.16 + fan * 1.2), 0.17 - fan, -0.36) * long, at + Vector3(side * (0.13 + fan * 1.2), 0.07 - fan * 1.2, -0.46) * long], 3)
	S.plume(b, path, wide, q.plume, Vector3(-0.95, 0, side * -0.3), q.metal, 20.0 * side)


static func _helm(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	match rank:
		Regalia.STAR: _longhorn_hat(b, q)
		Regalia.STAR + 1: _winter_hat(b, q)
		Regalia.STAR + 2: _admiral_hat(b, q)
		Regalia.STAR + 3: _orbit_hat(b, q)
		Regalia.DIVINE: _hour_hat(b, q)
		Regalia.SET, Regalia.DRAGON: _steel_hat(b, q)
		Regalia.SKY: _wind_hat(b, q)
		Regalia.HEAVEN: _pearl_hat(b, q)
		Regalia.CHATUR: _thunder_hat(b, q)
		_:
			match step:
				0:
					var t := t_of(rank)
					_hat(b, q, func(a: float) -> Vector2: return Vector2(0.088 + 0.006 * t, 0.052 * pow(sin(a), 2.0) + 0.012 * cos(a)), {"ribbon": q.hide if t == 0 else q.silk, "tall": 0.135, "dent": 0.34})
					if t == 1:
						_star(b, _on_hat(0.0, 0.028, 0.012), _lean(), 0.024, 5, q.metal, null)
					elif t == 2:
						S.petal(b, _on_hat(62.0, 0.02, 0.01), S.aim(Vector3(0.35, 1.0, -0.55), Vector3(1, 0, 0.5)), 0.15, 0.046, q.plume, null, {"cut": "feather", "sway": -0.02, "rows": 5})
				1:
					# The cavalry's hat, pinned up on the left under a cockade.
					_hat(b, q, func(a: float) -> Vector2: return Vector2(0.104, 0.03 * pow(sin(a), 2.0) + 0.012 * cos(a) + 0.1 * exp(-pow((a - PI * 0.5) / 0.62, 2.0))), {"ribbon": q.lining, "tall": 0.145})
					var pin := _on_hat(84.0, 0.075, 0.05)
					_star(b, pin, S.facing(82.0, -8.0), 0.04, 5, q.trim, q.metal)
					S.stone(b, pin + S.facing(82.0).z * 0.01, S.facing(82.0, -8.0), Vector3(0.02, 0.02, 0.01), q.gem, q.metal, "oval")
					S.petal(b, _on_hat(58.0, 0.03, 0.012), S.aim(Vector3(0.4, 1.0, -0.5), Vector3(1, 0, 0.6)), 0.19, 0.06, q.plume, null, {"cut": "feather", "sway": -0.03, "rows": 6})
					_star(b, _on_hat(0.0, 0.026, 0.012), _lean(), 0.026, 5, q.trim, q.metal)
				_:
					# An officer's wide hat, its sides rolled, a great plume (two for the champion).
					_hat(b, q, func(a: float) -> Vector2: return Vector2(0.116 + 0.008 * (step - 2), 0.075 * pow(sin(a), 2.0) + 0.022 * cos(a)), {"ribbon": q.band, "tall": 0.155 + 0.01 * (step - 2), "dent": 0.32})
					_plume(b, q, _on_hat(70.0, 0.03, 0.012), 1.0, 0.105)
					if step == 3:
						_plume(b, {"plume": [q.lining, q.trim, Color.WHITE], "metal": q.metal}, _on_hat(74.0, 0.02, 0.014), 0.86, 0.085, 0.16)
					S.stone(b, _on_hat(68.0, 0.028, 0.018), S.facing(68.0), Vector3(0.036, 0.036, 0.014), q.gem, q.metal, "oval")
					_star(b, _on_hat(0.0, 0.034 if step == 2 else 0.044, 0.012), _lean(), 0.036 if step == 2 else 0.054, 5 if step == 2 else 6, q.trim, q.metal)
					if step == 3:
						S.stone(b, _on_hat(0.0, 0.044, 0.024), _lean(), Vector3(0.028, 0.028, 0.012), q.gem, q.metal, "oval")


## ★50: a longhorn's horns spread from the hat, the skull at their middle.
static func _longhorn_hat(b: Dictionary, q: Dictionary) -> void:
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.112, 0.085 * pow(sin(a), 2.0) + 0.02 * cos(a)), {"ribbon": q.hide, "tall": 0.15, "dent": 0.36, "pinch": 0.22, "tip": 0.0})
	var bone: Array = q.lac
	var lean := _lean(0.0)
	for s: float in [-1.0, 1.0]:
		var root := HAT + lean * Vector3(s * 0.07, 0.052, 0.176)
		var path := Tailor.curve([root, HAT + lean * Vector3(s * 0.19, 0.078, 0.135), HAT + lean * Vector3(s * 0.32, 0.12, 0.09), HAT + lean * Vector3(s * 0.38, 0.215, 0.05), HAT + lean * Vector3(s * 0.345, 0.32, 0.02)], 3)
		Tailor.horn(b, path, Cuts.spread([0.032, 0.036, 0.031, 0.02, 0.0], path.size(), 1.0), [q.metal, bone[0], bone[0], bone[1], bone[2], (bone[2] as Color).darkened(0.4)], false, 8)
		var along: Vector3 = ((path[4] as Vector3) - path[2]).normalized()
		Cuts.band(b, path[3], S.aim(-along), Vector2.ONE * 0.036, [Vector2(-0.002, 0.014), Vector2(0.005, 0.007), Vector2(0.005, -0.007), Vector2(-0.002, -0.014)], [q.trim, q.metal, q.metal, (q.metal as Color).darkened(0.2)], -180, 180, 9)
	S.petal(b, HAT + lean * Vector3(0, 0.1, 0.19), lean * S.facing(0.0, 6.0), 0.11, 0.062, [bone[0], bone[0], bone[1]], q.metal, {"cut": "shield", "rows": 5, "round": 0.42, "band": 0.005})
	S.stone(b, HAT + lean * Vector3(0, 0.074, 0.214), lean, Vector3(0.028, 0.034, 0.014), q.gem, q.metal, "drop")
	_plume(b, q, _on_hat(112.0, 0.03, 0.012, lean), 0.8, 0.08, 0.1)


## ★100: a tricorne trimmed with fur, a star of ice for its cockade.
static func _winter_hat(b: Dictionary, q: Dictionary) -> void:
	var brim := func(a: float) -> Vector2:
		var c := 0.5 + 0.5 * cos(3.0 * (a - PI / 3.0))
		return Vector2(lerpf(0.05, 0.15, c), lerpf(0.125, 0.05, c))
	var lean := _lean(0.0)
	_hat(b, q, brim, {"tall": 0.12, "dent": 0.0, "pinch": 0.0, "taper": 0.9, "tip": 0.0, "ribbon": q.band, "edge": 0.06})
	var fur: Array = q.fur
	var path := []
	var radii := []
	for k in 37:
		var a := TAU * k / 36.0
		var e: Vector2 = brim.call(a)
		path.append(HAT + lean * Vector3(sin(a) * (BAND.x + e.x), e.y, cos(a) * (BAND.y + e.x)))
		radii.append(0.021 + 0.003 * (k % 2))
	radii[36] = radii[0]
	Tailor.horn(b, path, radii, [fur[0], fur[1], fur[0]], false, 6)
	_star(b, HAT + lean * Vector3(0, 0.086, 0.262), lean * Basis(Vector3.RIGHT, -0.35), 0.074, 6, q.lac[1], q.trim, 0.34)
	S.stone(b, HAT + lean * Vector3(0, 0.092, 0.278), lean * Basis(Vector3.RIGHT, -0.35), Vector3(0.034, 0.034, 0.016), q.gem, q.trim, "oval")
	for k in 3:
		S.petal(b, HAT + lean * Vector3(0.15 + 0.016 * k, 0.1, -0.03 - 0.03 * k), S.aim(Vector3(0.5 + 0.2 * k, 1.0 - 0.22 * k, -0.35 - 0.2 * k), Vector3(0.7, 0.2, 0.7)), 0.24 - 0.03 * k, 0.07, q.lac if k % 2 == 0 else [q.lac[2], q.lac[1]], q.trim, {"cut": "blade", "round": 0.3, "rows": 5, "band": 0.005})


## ★150: the admiral's two cornered hat, an eagle's wings for its cockades.
static func _admiral_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _lean(0.0, 0.1)
	_hat(b, q, func(a: float) -> Vector2:
		var c := pow(sin(a), 2.0)
		return Vector2(lerpf(0.045, 0.17, c * c), lerpf(0.17 if cos(a) > 0.0 else 0.2, 0.05, c * c)), {"tall": 0.13, "dent": 0.0, "pinch": 0.0, "taper": 0.86, "lean": lean, "ribbon": q.band, "edge": 0.09})
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var u := k / 3.0
			S.petal(b, HAT + lean * Vector3(s * (0.045 + 0.014 * k), 0.11 - 0.012 * k, 0.252 - 0.012 * k), S.aim(Vector3(s * lerpf(0.7, 1.0, u), lerpf(1.0, 0.22, u), -0.12 - 0.3 * u), Vector3(s * 0.2, 0.0, 1)), 0.22 - 0.024 * k, 0.056, q.plate if k % 2 == 0 else [q.plume[0], q.plume[1]], q.trim if k % 2 == 0 else q.metal, {"cut": "feather", "sway": s * -0.025, "rows": 5, "band": 0.004, "round": 0.2})
	S.petal(b, HAT + lean * Vector3(0, 0.168, 0.246), lean * S.facing(0.0, -8.0), 0.125, 0.085, q.plate, q.trim, {"cut": "shield", "round": 0.26, "rows": 5})
	S.stone(b, HAT + lean * Vector3(0, 0.115, 0.268), lean, Vector3(0.04, 0.05, 0.018), q.gem, q.trim, "drop")
	_plume(b, q, HAT + lean * Vector3(0.05, 0.19, -0.02), 1.15, 0.13, 0.05)
	_plume(b, q, HAT + lean * Vector3(-0.05, 0.19, -0.02), 1.0, 0.115, 0.05, -1.0)


## ★200: a wide hat of night with a ring of stars in orbit round it.
static func _orbit_hat(b: Dictionary, q: Dictionary) -> void:
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.13 + 0.03 * pow(absf(sin(a)), 3.0), 0.06 * pow(sin(a), 2.0) + 0.028 * cos(a)), {"tall": 0.19, "taper": 0.7, "dent": 0.24, "pinch": 0.2, "ribbon": q.band})
	var hub := HAT + Vector3(0, 0.155, 0.0)
	var tilt := Basis(Vector3.BACK, 0.34) * Basis(Vector3.RIGHT, 0.16)
	var r := 0.262
	K.arc(b, hub, tilt * Basis(Vector3.RIGHT, PI * 0.5), r, 0.032, 0.008, 0.0, 360.0, q.metal, 32)
	K.arc(b, hub, tilt * Basis(Vector3.RIGHT, PI * 0.5), r - 0.034, 0.014, 0.005, 0.0, 360.0, q.lining, 28)
	for k in 5:
		var yaw := 20.0 + 72.0 * k
		var big := 0.062 if k == 0 else 0.036
		_star(b, hub + tilt * S.round_at(yaw, Vector2(r, r), 0.012), S.facing(yaw, -6.0), big, 5, q.trim, q.metal if k == 0 else null, 0.42, true)
	S.stone(b, hub + tilt * S.round_at(20.0, Vector2(r + 0.014, r + 0.014), 0.012), S.facing(20.0, -6.0), Vector3(0.03, 0.03, 0.014), q.gem, q.metal, "oval")
	_star(b, _on_hat(0.0, 0.03, 0.014), _lean(), 0.044, 4, q.trim, q.metal, 0.36)
	_plume(b, q, _on_hat(-74.0, 0.03, 0.012), 0.9, 0.09, 0.05, -1.0)


## The divine hat: tall, with the clock on its front and its wheels at the side.
static func _hour_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _lean(0.0, 0.1)
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.1, 0.08 * pow(sin(a), 2.0) + 0.016 * cos(a)), {"tall": 0.18, "taper": 1.02, "dent": 0.0, "pinch": 0.0, "lean": lean, "ribbon": q.lining, "fill": q.coat, "lining": q.vest})
	Cuts.band(b, HAT + lean * Vector3(0, 0.176, 0), lean, BAND * 1.0, [Vector2(-0.004, 0.014), Vector2(0.007, 0.008), Vector2(0.007, -0.008), Vector2(-0.002, -0.014)], [q.trim, q.metal, q.metal, (q.metal as Color).darkened(0.2)], -180, 180, 20)
	_dial(b, HAT + lean * Vector3(0, 0.1, 0.198), lean, 0.084, q)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			S.petal(b, HAT + lean * Vector3(s * 0.188, 0.036 + 0.012 * k, 0.03 - 0.02 * k), S.aim(Vector3(s * (0.42 + 0.3 * k), 1.0 - 0.32 * k, -0.5), Vector3(s, 0.1, 0.6)), 0.19 - 0.026 * k, 0.062, [q.plume[0], q.plume[1], q.plume[2]], q.metal, {"cut": "feather", "rows": 5, "band": 0.004, "round": 0.2, "sway": s * -0.02})
		_star(b, HAT + lean * Vector3(s * 0.2, 0.034, 0.05), S.facing(s * 72.0), 0.038, 8, q.trim, q.metal, 0.66)


## ★250: a hat of blued steel: plates for a brim, thunder for horns.
static func _steel_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _lean(0.0)
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.118 + 0.022 * absf(cos(4.0 * a)), 0.074 * pow(sin(a), 2.0) + 0.024 * cos(a)), {"tall": 0.15, "taper": 0.8, "dent": 0.2, "pinch": 0.2, "tip": 0.0, "ribbon": Color("6ffaff"), "rim": q.metal, "lining": q.lining, "n": 32})
	for s: float in [-1.0, 1.0]:
		var root := HAT + lean * Vector3(s * 0.172, 0.046, 0.05)
		S.petal(b, root - Vector3(s * 0.012, 0.03, 0), S.aim(Vector3(s * 0.55, 1.0, -0.25), Vector3(s * 0.35, 0, 1)), 0.16, 0.1, [q.lac[2], q.lac[1], q.lac[0]], q.metal, {"cut": "ogee", "rows": 5, "round": 0.2, "band": 0.006})
		_bolt(b, root + Vector3(s * 0.01, 0.014, 0.012), Vector3(s * 0.62, 1.0, -0.12), Vector3(s * -0.1, 0, 1), 0.26, q.trim, Color("6ffaff"))
	for k in 3:
		S.petal(b, HAT + lean * Vector3((k - 1.0) * 0.052, 0.01, 0.196 - 0.012 * absf(k - 1.0)), lean * S.aim(Vector3((k - 1.0) * 0.42, 1.0, -0.12)), 0.15 if k == 1 else 0.112, 0.066, q.lac if k == 1 else [q.lac[1], q.lac[0]], q.metal, {"cut": "ogee", "rows": 5, "round": 0.22, "band": 0.0055})
	_chamber(b, HAT + lean * Vector3(0, 0.05, 0.212), lean, 0.044, 0.018, q)


## ★350: the captain's winged hat, his goggles on the band.
static func _wind_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _lean(0.0)
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.105, 0.085 * pow(sin(a), 2.0) + 0.022 * cos(a) + 0.012 * cos(8.0 * a)), {"tall": 0.145, "taper": 0.86, "dent": 0.26, "tip": 0.0, "ribbon": q.hide, "n": 32, "lining": q.lac[0]})
	for s: float in [-1.0, 1.0]:
		# The goggles.
		var at := HAT + lean * Vector3(s * 0.058, 0.068, 0.186)
		var turn := lean * S.facing(s * 17.0, -8.0)
		Tailor.turn(b, at, turn * FLAT, [Vector2(0.036, 0.026), Vector2(0.05, 0.02), Vector2(0.054, 0.0), Vector2(0.05, -0.02)], [q.trim, q.metal, q.metal, q.hide], 12)
		S.stone(b, at + turn * Vector3(0, 0, 0.012), turn, Vector3(0.078, 0.078, 0.018), q.gem, null, "oval")
		for k in 4:
			var u := k / 3.0
			S.petal(b, HAT + lean * Vector3(s * 0.18, 0.05 - 0.006 * k, 0.02 - 0.022 * k), S.aim(Vector3(s * lerpf(0.5, 1.0, u), lerpf(1.0, 0.2, u), lerpf(-0.35, -0.8, u)), Vector3(s * 0.5, 0.2, 0.8)), 0.29 - 0.036 * k, 0.078, q.plume, q.metal, {"cut": "feather", "sway": s * -0.035, "rows": 6, "band": 0.0045, "round": 0.18})
		S.cloud(b, HAT + lean * Vector3(s * 0.196, 0.04, 0.05), S.facing(s * 62.0), 0.044, [Color("cdeefa"), Color.WHITE], q.metal, s, 0.0, 9)
	S.petal(b, HAT + lean * Vector3(0, 0.082, 0.194), lean, 0.03, 0.03, [q.metal], q.trim, {"cut": "strap", "rows": 2, "band": 0.004})
	for k in 6:
		var a := deg_to_rad(-62.0 + 24.8 * k)
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, HAT + Vector3(0, 0.12, -0.13) + d * 0.27, S.aim(-d), 0.095 if k in [2, 3] else 0.075, 0.034, [q.gem, F.gem(Color("d4fff0"))], q.trim, {"cut": "leaf", "rows": 4, "band": 0.004, "round": 0.36})


## ★500: a wide hat of pearl petals, heaven's six stars on their ring behind it.
static func _pearl_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _lean(0.0)
	var hub := Vector3(0, 0.4, -0.16)
	K.arc(b, hub, ID, 0.215, 0.032, 0.012, 0.0, 360.0, q.metal, 32)
	K.arc(b, hub, ID, 0.178, 0.012, 0.008, 0.0, 360.0, q.lining, 28)
	for k in 6:
		var a := TAU * k / 6.0
		var d := Vector3(sin(a), cos(a), 0)
		_star(b, hub + d * 0.215 + Vector3(0, 0, 0.006), ID, 0.074 if k == 0 else 0.054, 6, q.gem, q.trim, 0.42, true)
		var c := a + PI / 6.0
		var e := Vector3(sin(c), cos(c), 0)
		S.petal(b, hub + e * 0.225, S.aim(e), 0.075, 0.045, [q.lac[1], q.lac[0]], q.metal, {"cut": "petal", "rows": 3, "band": 0.005, "round": 0.2})
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.128 + 0.016 * cos(10.0 * a), 0.082 * pow(sin(a), 2.0) + 0.024 * cos(a)), {"tall": 0.15, "taper": 0.84, "dent": 0.3, "tip": 0.0, "ribbon": q.band, "n": 30})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			S.petal(b, HAT + lean * Vector3(s * (0.03 + 0.05 * k), 0.012, 0.196 - 0.022 * k), lean * S.aim(Vector3(s * (0.3 + 0.3 * k), 1.0, -0.12 - 0.1 * k), Vector3(s * 0.2 * k, 0, 1)), 0.12 - 0.012 * k, 0.07, q.lac if k % 2 == 0 else [q.lining, q.vest], q.metal, {"cut": "petal", "rows": 4, "round": 0.18, "band": 0.005})
	_star(b, HAT + lean * Vector3(0, 0.06, 0.214), lean, 0.064, 6, q.trim, q.metal, 0.5)
	S.stone(b, HAT + lean * Vector3(0, 0.06, 0.229), lean, Vector3(0.04, 0.04, 0.016), q.gem, q.metal, "oval")
	_plume(b, q, _on_hat(76.0, 0.03, 0.012, lean), 1.05, 0.115, 0.04)
	_plume(b, q, _on_hat(-76.0, 0.03, 0.012, lean), 1.05, 0.115, 0.04, -1.0)


## The Chatur: his hat wears the crown of the god of thunder: three tiers and a spire
## between branching bolts.
static func _thunder_hat(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var lean := _lean(0.0, 0.1)
	_hat(b, q, func(a: float) -> Vector2: return Vector2(0.13 + 0.014 * cos(9.0 * a), 0.082 * pow(sin(a), 2.0) + 0.024 * cos(a)), {"tall": 0.0, "lean": lean, "n": 36, "lining": Color("34486c")})
	for row in 3:
		var y := 0.03 + 0.044 * row
		var r := BAND * (1.02 - 0.2 * row)
		Cuts.band(b, HAT + lean * Vector3(0, y, 0), lean, r, [Vector2(-0.03, 0.036), Vector2(-0.002, 0.026), Vector2(0.006, 0.016), Vector2(0.006, -0.012), Vector2(0.0, -0.032)], [q.lac[2], q.trim, gold, q.lac[1], gold.darkened(0.2)], -180, 180, 18)
		var n := 9 - 2 * row
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (270.0 / n)
			var a := deg_to_rad(yaw)
			var hot: bool = (k + row) % 2 == 0
			S.petal(b, HAT + lean * S.round_at(yaw, r + Vector2(0.004, 0.004), y + 0.004), lean * S.aim(Vector3(sin(a) * 0.3, 1.0, cos(a) * 0.3 - 0.06), Vector3(sin(a), 0, cos(a))), 0.092 - 0.014 * row, 0.066 - 0.008 * row, [q.lac[2], q.lac[0]] if hot else q.plate, gold if hot else q.trim, {"cut": "ogee", "rows": 4, "band": 0.005, "round": 0.22})
	Tailor.turn(b, HAT + lean * Vector3(0, 0.13, 0), lean, [Vector2(0.0, 0.165), Vector2(0.008, 0.118), Vector2(0.027, 0.08), Vector2(0.018, 0.071), Vector2(0.045, 0.041), Vector2(0.033, 0.033), Vector2(0.1, 0.0)], [q.trim, gold, q.lac[0], gold, q.lac[1], gold, gold], 9)
	for s: float in [-1.0, 1.0]:
		var root := HAT + lean * Vector3(s * 0.17, 0.05, 0.04)
		_bolt(b, root, Vector3(s * 0.8, 1.0, -0.12), Vector3(s * -0.1, 0, 1), 0.27, gold, LIGHTNING)
		_bolt(b, root + Vector3(s * 0.03, -0.012, -0.03), Vector3(s * 1.0, 0.42, -0.2), Vector3(s * -0.1, 0.2, 1), 0.22, q.trim, Color("e2ee10"))
		S.petal(b, root + Vector3(s * -0.004, -0.035, 0.012), S.aim(Vector3(s * 0.5, 1.0, -0.2), Vector3(s * 0.7, 0, 0.8)), 0.13, 0.09, q.plate, q.trim, {"cut": "ogee", "rows": 5, "band": 0.006, "sway": s * 0.03})
	_star(b, HAT + lean * Vector3(0, 0.05, 0.208), lean, 0.066, 8, q.trim, gold, 0.6)
	S.stone(b, HAT + lean * Vector3(0, 0.05, 0.222), lean, Vector3(0.044, 0.052, 0.02), q.gem, q.trim, "drop")


# --- Boots, ring, amulet ----------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var hide: Color = q.hide
	var rim: Color = q.lace
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.01, 0.063, 0.066, 0.0), Vector4(-0.04, 0.058, 0.062, 0.0), Vector4(-0.1, 0.055, 0.06, 0.0)], [hide.lightened(0.12), hide, hide.darkened(0.12)], -180.0, 180.0, 12)
	# The cuff, turned down over the shin, higher before the knee.
	var cuff: Color = q.lining if step >= 1 else hide.lightened(0.2)
	var tip := Basis(Vector3.RIGHT, -0.16)
	Cuts.band(b, Vector3(0, 0.0, 0), tip, Vector2(0.06, 0.063), [Vector2(0.004, 0.024), Vector2(0.011, 0.028), Vector2(0.015, 0.024), Vector2(0.013, -0.012), Vector2(0.014, -0.021), Vector2(0.003, -0.025)], [hide.darkened(0.3), rim, cuff, cuff, rim, rim.darkened(0.25)], -180, 180, 11)
	for k in 1 + int(step >= 1):
		# Straps and their buckles.
		var y := -0.05 - 0.034 * k
		Cuts.band(b, Vector3(0, y, 0), Basis(Vector3.BACK, 0.1 - 0.2 * k), Vector2(0.057, 0.061), [Vector2(0.0, 0.01), Vector2(0.006, 0.006), Vector2(0.006, -0.006), Vector2(0.0, -0.01)], [hide.lightened(0.24), hide.lightened(0.2), hide.lightened(0.08), hide.darkened(0.2)], -180, 180, 8)
		S.stud(b, S.round_at(40.0, Vector2(0.064, 0.067), y + 0.005), S.facing(40.0), 0.011, metal, 0.6, 6)
	if step == 0 and t_of(rank) == 0:
		return
	# The spur: a star that turns at the heel.
	var heel := Vector3(0, -0.112, -0.062)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(s * 0.05, -0.104, -0.012), Vector3(s * 0.034, -0.108, -0.052), heel + Vector3(s * 0.004, 0, -0.012)], [0.006, 0.007, 0.006], [metal], false, 4)
	_star(b, heel + Vector3(0, 0, -0.034), Basis(Vector3.UP, PI * 0.5), 0.026 + 0.0014 * step, 5 if step < 4 else 6, q.trim, null, 0.42, true, 0.16)
	if step == 0:
		return
	# A plate on the cuff with the class's star.
	var front := Vector3(0, 0.036, 0.075)
	match rank:
		Regalia.STAR:
			_fringe(b, Vector3(0, -0.02, 0), Vector2(0.073, 0.076), 0.062, 30.0, 330.0, [hide, hide.lightened(0.24)], 13, tip, 1.05, 0.2)
			S.petal(b, front, S.facing(0.0, 4.0), 0.09, 0.066, [q.lac[0], q.lac[1]], metal, {"cut": "shield", "round": 0.3})
		Regalia.STAR + 1:
			S.roll(b, Vector3(0, 0.014, 0.004), Vector2(0.07, 0.072), 0.02, q.fur, 0.0, 0.0, 12, 5)
			S.petal(b, Vector3(0, 0.0, 0.076), S.facing(0.0, 3.0), 0.12, 0.066, [q.lac[0], q.lac[1], q.lac[2]], q.trim, {"cut": "blade", "round": 0.28})
		Regalia.CHATUR:
			for s: float in [-1.0, 0.0, 1.0]:
				S.petal(b, S.round_at(s * 46.0, Vector2(0.073, 0.075), 0.034 - 0.01 * absf(s)), S.facing(s * 46.0, 3.0), 0.13 - 0.03 * absf(s), 0.078, [q.lac[2], q.lac[0]] if s == 0.0 else q.plate, metal if s == 0.0 else q.trim, {"cut": "ogee", "round": 0.24, "bend": -0.1})
		Regalia.HEAVEN:
			for s: float in [-1.0, 0.0, 1.0]:
				S.petal(b, S.round_at(s * 46.0, Vector2(0.073, 0.075), 0.034 - 0.01 * absf(s)), S.facing(s * 46.0, 3.0), 0.12 - 0.03 * absf(s), 0.082, [q.lac[1], q.lac[0]], metal, {"cut": "petal", "round": 0.22, "bend": -0.1})
		_:
			S.petal(b, front, S.facing(0.0, 4.0), 0.094 if step < 4 else 0.12, 0.066, q.lac if step >= 4 else [q.coat, q.coat], metal, {"cut": "shield", "round": 0.26, "bend": -0.08})
	if step >= 2:
		_star(b, Vector3(0, 0.004, 0.097), S.facing(0.0, 4.0), 0.024 + 0.001 * step, 5 if step < 4 else 6, q.trim, metal)
	if rank in [Regalia.STAR + 2, Regalia.DIVINE, Regalia.SKY, Regalia.HEAVEN]:
		# Wings at the calf.
		for s: float in [-1.0, 1.0]:
			for k in 2:
				S.petal(b, Vector3(s * 0.078, 0.006 - 0.02 * k, -0.012), S.aim(Vector3(s * (0.16 + 0.14 * k), 1.0 - 0.4 * k, -0.8), Vector3(s, 0.1, 0.5)), 0.11 - 0.02 * k, 0.05, q.plume, metal, {"cut": "feather", "band": 0.004, "rows": 4, "round": 0.22})
	elif rank in [Regalia.SET, Regalia.DRAGON, Regalia.CHATUR, Regalia.STAR + 3]:
		for s: float in [-1.0, 1.0]:
			if rank == Regalia.STAR + 3:
				_star(b, Vector3(s * 0.088, 0.012, 0.0), S.facing(s * 90.0), 0.034, 5, q.trim, metal)
			else:
				_bolt(b, Vector3(s * 0.082, 0.0, -0.006), Vector3(s * 0.5, 1.0, -0.5), Vector3(s, 0.1, 0.5), 0.13, metal, Color("6ffaff") if rank != Regalia.CHATUR else LIGHTNING)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	Cuts.finger(b, q.metal)
	var s := 1.0 + 0.02 * int(q.step)
	_star(b, Vector3(0, 0, 0.026), ID, 0.022 * s, 5 if q.step < 4 else 6, q.trim, q.metal, 0.5)
	S.stone(b, Vector3(0, 0, 0.032), ID, Vector3(0.017, 0.017, 0.01) * s, q.gem, q.metal, "oval")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var s := 1.0 + 0.012 * int(q.step)
	var hang := Vector3(0, 0.006, 0.142)
	Tailor.horn(b, Tailor.curve([Vector3(-0.074, 0.07, 0.096), Vector3(-0.04, 0.034, 0.13), hang + Vector3(0, 0.014, 0), Vector3(0.04, 0.034, 0.13), Vector3(0.074, 0.07, 0.096)], 3), Cuts.spread([1, 1], 13, 0.0036), [metal], false, 4)
	_star(b, hang, ID, 0.027 * s, 5 if q.step < 4 else 6, q.trim, metal, 0.5)
	S.stone(b, hang + Vector3(0, 0, 0.006), ID, Vector3(0.02, 0.022, 0.012) * s, q.gem, metal, "oval")
