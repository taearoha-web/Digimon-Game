extends RefCounted
## The assassin's wardrobe: a lord or lady of the shadows. A crossed jerkin, a scarf and
## bound shins (Lv.1-30), the shinobi's laced corset under one shoulder of lacquered lames
## (Lv.40-60), an officer's split coat with a half cape (Lv.70-90), the champion's midnight
## and gold under a crescent (Lv.100). Then every star has its own cut: ★50 the jade serpent
## with its fangs, ★100 blades of ice, ★150 the raven's feathers, ★200 the moon's eclipse in
## a coat with a train, the divine one a night priest's robe with its great bow; the sets
## are a blood-lit demon in black lacquer (★250), clouds at dusk (★350) and the pale moon's
## moth (★500); the Chatur is the king of the dead with his horns and scythes. In all of
## them the high scarf whose tails fly behind, and the face free.
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const GOLD := Color("e2a93e")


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


## The rank's dyes: coat, lining, vest (seen in the crossing), band (embroidered border),
## lac (lacquer, three shades), lace (the lacquer's edge), metal and its light trim, gem,
## scarf (root to tip), hide. [i]step[/i]: 0-3 the plain cuts, 4 up the stars.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"step": 4, "hide": Color("3c3040"), "gem": p.get("gem", Color("c07aff")), "metal": GOLD, "trim": Color("ffe3a0")}
	var t := rank - Regalia.PLAIN
	if t >= 0:
		t = clampi(t, 0, 9)
		q.step = [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][t]
		# coat, lining, vest, band, lacquer, scarf, scarf's tip, metal
		var row: Array = [
			["5a5264", "3a3444", "cdbb9a", "443c50", "5c4030", "a8402f", "74261f", "b07c44"],
			["434e58", "2a323a", "cfc4a8", "333c46", "4a3a30", "6f8a4c", "3f5a30", "a9a08c"],
			["3c4c70", "252f48", "dfe3e2", "2c3856", "3c3844", "e2cf9e", "b08e50", "b7c0c8"],
			["3f3268", "8a2f3c", "ece2d4", "2a2048", "2c2340", "c43c4c", "7a1c34", "c8924c"],
			["8a222c", "2e1a20", "f0dfbc", "54141c", "34202a", "f0b84c", "b8641e", "d9a03e"],
			["1f5c68", "123640", "e4f0ee", "123e48", "17343e", "d4ece4", "5aa8a4", "b9c2d6"],
			["332d60", "8a5ad0", "e6e0f4", "221d44", "251f40", "a566ee", "5a2ea8", "c4cede"],
			["ddd6e2", "5a2f70", "fbf6ff", "6a3a86", "4a2a60", "8a48b8", "4a1f70", "d2a24a"],
			["3a2630", "b02430", "f2e2c2", "2a161e", "8e1c28", "f04a40", "9a1420", "e0a23c"],
			["2e2650", "7a4ae0", "f0e8ff", "1f1a3c", "221b3e", "a066ff", "5a2cc8", "e6ac3c"]][t]
		var fine: bool = q.step >= 1
		q.coat = F.satin(Color(row[0])) if fine else Color(row[0])
		q.lining = F.satin(Color(row[1])) if fine else Color(row[1])
		q.vest = Color(row[2])
		q.band = F.brocade(Color(row[3])) if q.step >= 2 else Color(row[3])
		q.lac = [Color(row[4]).lightened(0.16), Color(row[4]), Color(row[4]).darkened(0.2)]
		q.scarf = [Color(row[5]), Color(row[5]).lerp(Color(row[6]), 0.4), Color(row[6])]
		q.metal = Color(row[7])
		q.trim = Color(row[7]).lightened(0.42)
		q.hide = [Color("5c3c28"), Color("4a3a30"), Color("3a3440"), Color("30283c"), Color("3a2028"), Color("1f3038"), Color("282440"), Color("5a4458"), Color("2c1a20"), Color("2a2440")][t]
		return _finish(q, rank)
	match rank:
		Regalia.STAR:  # the jade serpent
			q.merge({"coat": F.satin(Color("22343c")), "lining": F.satin(Color("1f9a7c")), "vest": Color("e8f4e4"), "band": F.brocade(Color("16262e")),
				"lac": [Color("1f6a5c"), Color("164a44"), Color("0f3232")], "scarf": [Color("4ff0b8"), Color("22b088"), Color("0f5a50")], "hide": Color("23303a")}, true)
			q.gem = Color("4fffc0")
		Regalia.STAR + 1:  # ice
			q.merge({"coat": F.satin(Color("26406e")), "lining": F.satin(Color("9fdcf4")), "vest": Color("eefaff"), "band": F.brocade(Color("1a2c52")),
				"lac": [Color("d8f6ff"), Color("7cc8ee"), Color("3576b8")], "scarf": [Color("d8f8ff"), Color("8ad0f8"), Color("3f7cd0")], "hide": Color("26365a"),
				"metal": Color("a9c2d8"), "trim": Color("f0faff")}, true)
			q.gem = Color("38c4ff")
		Regalia.STAR + 2:  # the raven
			q.merge({"coat": F.satin(Color("1f2e5c")), "lining": F.satin(Color("b8d0f6")), "vest": Color("f4f6ff"), "band": F.brocade(Color("16214a")),
				"lac": [Color("33559c"), Color("20366c"), Color("142248")], "scarf": [Color("f4faff"), Color("a8ccf8"), Color("4a74c8")], "hide": Color("1f2844")}, true)
			q.gem = Color("6fd8ff")
		Regalia.STAR + 3:  # the moon's eclipse
			q.merge({"coat": F.satin(Color("33204c")), "lining": F.satin(Color("a044dc")), "vest": Color("f0d8ff"), "band": F.brocade(Color("201432")),
				"lac": [Color("6a3aa4"), Color("3a2264"), Color("22143c")], "scarf": [Color("e8a8ff"), Color("9a4ae0"), Color("48207c")], "hide": Color("2c2038"),
				"metal": Color("cf9238"), "trim": Color("ffdf96")}, true)
			q.gem = Color("d070ff")
		Regalia.DIVINE:  # a priest of the night
			q.merge({"coat": F.satin(Color("42356e")), "lining": F.satin(Color("ff9abc")), "vest": Color("fdeef6"), "band": F.brocade(Color("2c2252")),
				"lac": [Color("7a62b4"), Color("4f3e86"), Color("33285c")], "scarf": [Color("ffb8d0"), Color("e06a9a"), Color("7a3a80")], "hide": Color("3a2c54"),
				"metal": Color("b8a6e0"), "trim": Color("f6eeff")}, true)
			q.gem = Color("ff5a86")
		Regalia.SET, Regalia.DRAGON:  # the shadow in blood
			q.merge({"coat": F.satin(Color("2c202c")), "lining": F.satin(Color("cc1430")), "vest": Color("4a0c18"), "band": F.brocade(Color("4a0a16")),
				"lac": [Color("4a3a48"), Color("2a1e2a"), Color("1a1219")], "scarf": [Color("ff4058"), Color("d0142e"), Color("5c0818")], "hide": Color("241a22"),
				"metal": Color("8c8c9c"), "trim": Color("e4e0ea"), "lace": Color("f01c3c")}, true)
			q.gem = Color("ff2a4a")
		Regalia.SKY:  # clouds at dusk
			q.merge({"coat": F.satin(Color("dfe6f8")), "lining": F.satin(Color("ff9cbc")), "vest": Color("ffffff"), "band": F.brocade(Color("7a8ed0")),
				"lac": [Color("ffffff"), Color("c8d8f8"), Color("8ca6e0")], "scarf": [Color("ffffff"), Color("ffc4d6"), Color("ff86ac")], "hide": Color("7a88b8"),
				"metal": Color("a8b8dc"), "trim": Color("ffffff")}, true)
			q.gem = Color("ff7ab0")
		Regalia.HEAVEN:  # the pale moon's moth
			q.merge({"coat": F.pearl(Color("f4f0fb")), "lining": F.satin(Color("33408a")), "vest": Color("d8ecff"), "band": F.brocade(Color("2f3a80")),
				"lac": [F.pearl(Color("ffffff")), F.pearl(Color("e6ecfa")), F.pearl(Color("bcc8ec"))], "scarf": [Color("5a6cc8"), Color("8ea4ec"), Color("e4ecff")], "hide": Color("e0dcec"),
				"metal": Color("ecd08a"), "trim": Color("fffae4")}, true)
			q.gem = Color("7ac8ff")
		Regalia.CHATUR:  # the king of the dead
			q.merge({"coat": F.brocade(Color("5a0c42")), "lining": F.satin(Color("ff86d0")), "vest": Color("fff0f8"), "band": F.brocade(Color("300622")),
				"lac": [Color("d8329c"), Color("7a1458"), Color("34082a")], "scarf": [Color("ff74cc"), Color("d0249a"), Color("5c0a44")], "hide": Color("3a0c2c"),
				"metal": Color("f0ac2c"), "trim": Color("ffe9a0")}, true)
			q.gem = Color("ff5cc4")
	q.step = {Regalia.STAR: 4, Regalia.STAR + 1: 5, Regalia.STAR + 2: 6, Regalia.STAR + 3: 7, Regalia.DIVINE: 7, Regalia.SET: 8, Regalia.DRAGON: 8, Regalia.SKY: 9, Regalia.HEAVEN: 10, Regalia.CHATUR: 11}[rank]
	return _finish(q, rank)


static func _finish(q: Dictionary, rank: int) -> Dictionary:
	q.metal = F.metal(q.metal)
	q.trim = F.metal(q.trim)
	q.gem = F.gem(q.gem)
	if q.step >= 1:
		q.lac = (q.lac as Array).map(func(c: Color) -> Color: return c if q.step == 10 else (F.scale(c) if rank == Regalia.STAR else (F.gem(c) if q.step == 5 else F.metal(c))))
		q.scarf = (q.scarf as Array).map(func(c: Color) -> Color: return F.satin(c))
		q.vest = F.satin(q.vest)
	if not q.has("lace"):
		q["lace"] = q.metal if q.step >= 1 else (q.hide as Color).lightened(0.3)
	q["plate"] = [(q.metal as Color).lightened(0.18), q.metal, (q.metal as Color).darkened(0.12)]
	return q


static func _flip(line: Array) -> Array:
	return line.map(func(v: Vector2) -> Vector2: return Vector2(-v.x, v.y))


## A hem of [param tips] pointed blades, cut [param deep] of its length between them.
static func _blades(tips: float, deep: float) -> Callable:
	return func(x: float) -> float: return 1.0 - deep * absf(sin(PI * tips * 0.5 * (x + 1.0)))


# --- Chest ------------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var coat: Color = q.coat
	var metal: Color = q.metal
	var lac: Array = q.lac
	var edge: Color = q.lace
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.092, 0.094, 0.082, -0.007), Vector4(0.07, 0.119, 0.102, -0.007), Vector4(0.03, 0.132, 0.114, -0.007), Vector4(-0.01, 0.132, 0.115, -0.007), Vector4(-0.05, 0.128, 0.112, -0.007), Vector4(-0.122, 0.135, 0.12, -0.007)],
		[coat.lightened(0.05), coat.lightened(0.05), coat, coat, coat.darkened(0.08), coat.darkened(0.12)], -180.0, 180.0, 16)
	S.yoke(b, [coat.lightened(0.08), coat, coat.darkened(0.06)], metal if step >= 1 else edge, 62.0, 156.0, 0.007, -0.02, 0.12)
	S.spine(b, [coat, coat, coat.darkened(0.06)], 0.1, 138.0, -0.025)
	# The crossing: the vest in the opening, the left lapel over the right.
	S.patch(b, S.torso, [Vector3(0.088, -36, 36), Vector3(0.05, -25, 25), Vector3(0.01, -11, 12), Vector3(-0.03, -2, 4)], [q.vest, (q.vest as Color).darkened(0.12)], null, 0.003, 0.006, 3)
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(35, 0.066), Vector2(26, 0.04), Vector2(8, -0.004), Vector2(-16, -0.05)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.03, "strap", [q.band], metal if step >= 1 else null, 0.006 if s < 0.0 else 0.01, {"band": 0.004, "round": 0.08})
	# The corset: lacquer or hide, bound by straps of metal.
	var waist := Vector3(0, 0, -0.007)
	Cuts.band(b, waist, ID, Vector2(0.128, 0.111), [Vector2(0.004, -0.03), Vector2(0.0085, -0.034), Vector2(0.0085, -0.044), Vector2(0.0075, -0.045), Vector2(0.007, -0.075), Vector2(0.014, -0.124)], [edge, (edge as Color).lightened(0.15), edge, lac[1], lac[1], lac[2]], -180, 180, 16)
	if step == 0:
		for k in 2:
			S.on(b, S.torso, [Vector2(-14 + 28 * k, -0.05), Vector2(14 - 28 * k, -0.108)], 0.008, "strap", [q.vest], null, 0.012, {"steps": 2})
		if t_of(rank) >= 1:
			_baldric(b, q)
	else:
		for y: float in ([-0.068, -0.1] if step >= 2 else [-0.08]):
			var out := 0.0045 if y < -0.09 else 0.0
			Cuts.band(b, waist, ID, Vector2(0.133 + out, 0.116 + out), [Vector2(0.002, y + 0.008), Vector2(0.006, y + 0.005), Vector2(0.006, y - 0.005), Vector2(0.002, y - 0.008)], [metal.lightened(0.2), metal, metal, metal.darkened(0.25)], -180, 180, 16)
			S.stone(b, S.torso(Vector2(0, y), 0.014), ID, Vector3(0.024, 0.022, 0.006), q.trim, metal, "square")
	match rank:
		Regalia.STAR: _serpent(b, q)
		Regalia.STAR + 1: _ice_breast(b, q)
		Regalia.STAR + 2: _raven_breast(b, q)
		Regalia.STAR + 3: _moon_breast(b, q)
		Regalia.DIVINE: _cords(b, q)
		Regalia.SET, Regalia.DRAGON: _demon_breast(b, q)
		Regalia.SKY: _dusk_breast(b, q)
		Regalia.HEAVEN: _moth_breast(b, q)
		Regalia.CHATUR: _reaper_breast(b, q)
		_:
			if step >= 2:
				_fangs(b, q)
			elif step == 1:
				_baldric(b, q)
	if rank not in [Regalia.CHATUR]:
		_scarf(b, q, rank)
	if step in [2, 3] or rank in [Regalia.STAR, Regalia.STAR + 1, Regalia.SET, Regalia.DRAGON]:
		_half_cape(b, q, rank)
	if rank in [Regalia.STAR + 3, Regalia.SET, Regalia.DRAGON, Regalia.CHATUR, Regalia.STAR + 1, Regalia.PLAIN + 9]:
		_high_collar(b, q, rank)


static func t_of(rank: int) -> int:
	return clampi(rank - Regalia.PLAIN, -1, 9)


## The scarf: two folds round the neck and its tails: hanging for the plain, flying after
## the stars.
static func _scarf(b: Dictionary, q: Dictionary, _rank: int) -> void:
	var step: int = q.step
	var c: Array = q.scarf
	S.roll(b, Vector3(0, 0.09, -0.004), Vector2(0.098, 0.09), 0.029, [(c[0] as Color).lightened(0.14), c[0], c[1]], 0.1, 0.014, 14, 5)
	S.roll(b, Vector3(0, 0.064, -0.002), Vector2(0.108, 0.098), 0.024, [c[0], c[1], c[2]], 0.12, 0.016, 14, 5)
	var hem: Variant = q.metal if step >= 1 else null
	if step < 4:
		for k in 1 + int(step >= 1):
			var s := 1.0 - 2.0 * k
			var long := 1.0 + 0.12 * step - 0.18 * k
			S.sash(b, [Vector3(0.05 * s, 0.09, -0.092), Vector3(0.09 * s, 0.05, -0.15), Vector3(0.12 * s, -0.05 * long, -0.165), Vector3(0.17 * s, -0.13 * long, -0.215), Vector3(0.19 * s, -0.2 * long, -0.205)],
				[Vector3(0, 0.6, -0.8), Vector3(0, 0.4, -1), Vector3(0, 0.2, -1), Vector3(0.2 * s, 0.3, -1), Vector3(0.2 * s, 0.0, -1)], 0.05, 0.08, c, hem, null, 2)
		return
	var grand := 1.0 + 0.035 * (step - 4)
	for k in 2:
		S.sash(b, [Vector3(0.055, 0.092, -0.085), Vector3(0.13, 0.075 - 0.03 * k, -0.15), Vector3(0.21 * grand, 0.02 - 0.06 * k, -0.19), Vector3(0.29 * grand, 0.045 - 0.11 * k, -0.25), Vector3((0.4 - 0.09 * k) * grand, -0.04 - 0.13 * k, -0.29)],
			Vector3(0.2, 0.55, -0.8), 0.05, 0.09, c if k == 0 else [c[1], c[2]], hem, null, 3)


## Behind the scarf a stiff collar standing to the ears, open wide before the face.
static func _high_collar(b: Dictionary, q: Dictionary, rank: int) -> void:
	var tall: float = {Regalia.STAR + 1: 0.12, Regalia.STAR + 3: 0.14, Regalia.SET: 0.15, Regalia.DRAGON: 0.15, Regalia.CHATUR: 0.13}.get(rank, 0.1)
	var fill: Array = [q.coat] if rank != Regalia.STAR + 1 else [q.lac[1], q.lac[0]]
	S.collar(b, Vector3(0, 0.066, -0.006), Vector2(0.116, 0.1), 62.0, tall * 1.05, tall * 0.86, tall * 0.55, fill, q.lace, q.lining, {"side": tall * 0.8, "n": 14})


## The half cape on the free shoulder, its hem cut like knives.
static func _half_cape(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var long := 0.24 if step < 3 else (0.28 if step < 8 else 0.34)
	var tips := 2.0 if step < 4 else 3.0
	S.coat(b, Vector3(0, 0.076, -0.012), Vector2(0.126, 0.112), Vector2(0.215, 0.215), long, 190.0, 264.0, [q.coat, q.coat, (q.coat as Color).darkened(0.12)], {"rim": q.lace, "band": q.band if step >= 3 else null, "wide": 0.014, "lining": q.lining, "folds": 2, "deep": 0.012, "n": 12, "bow": 0.9, "cut": _blades(tips, 0.32), "wind": Vector3(-0.02, 0.0, -0.02) if rank not in [Regalia.SET, Regalia.DRAGON] else Vector3(-0.05, 0.03, -0.04)})
	S.stone(b, S.torso(Vector2(-40, 0.062), 0.02), S.facing(-40.0), Vector3(0.028, 0.028, 0.012), q.gem, q.metal, "oval")


static func _baldric(b: Dictionary, q: Dictionary) -> void:
	var hide: Color = q.hide
	var trim: Color = q.lace
	S.on(b, S.torso, [Vector2(46, 0.076), Vector2(20, 0.03), Vector2(-14, -0.022), Vector2(-52, -0.084)], 0.024, "strap", [hide.lightened(0.06)], trim, 0.013, {"band": 0.003, "round": 0.08})
	S.on(b, S.mantled, [Vector2(140, 0.076), Vector2(180, 0.02), Vector2(230, -0.05), Vector2(300, -0.09)], 0.024, "strap", [hide], trim, 0.007, {"band": 0.003, "round": 0.08})
	S.stone(b, S.torso(Vector2(6, 0.006), 0.018), Basis(Vector3.BACK, -0.75), Vector3(0.03, 0.03, 0.009), q.gem if q.step >= 1 else q.metal, q.metal if q.step >= 1 else (q.metal as Color).lightened(0.3), "square")


## Lv.70 up: two pairs of blades of lacquer crossing under a stone.
static func _fangs(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var line := [Vector2(2, -0.05 + 0.02 * k), Vector2(26, -0.022 + 0.024 * k), Vector2(56 - 8 * k, 0.034 + 0.022 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.044 - 0.012 * k, "blade", q.lac if k == 0 else q.plate, q.metal if k == 0 else q.trim, 0.011 + 0.004 * k, {"band": 0.0045, "round": 0.18})
	S.stone(b, S.torso(Vector2(0, -0.03), 0.018), Basis(Vector3.RIGHT, 0.02), Vector3(0.032, 0.046, 0.016), q.gem, q.metal, "drop")


## ★50: a serpent of gold winds up the breast, a stone in its jaws.
static func _serpent(b: Dictionary, q: Dictionary) -> void:
	var line := Tailor.curve([Vector3(-64, -0.108, 0), Vector3(-26, -0.072, 0), Vector3(20, -0.052, 0), Vector3(34, -0.014, 0), Vector3(6, 0.004, 0), Vector3(-22, 0.012, 0)], 4)
	var path := []
	var radii := []
	for i in line.size():
		var u := float(i) / (line.size() - 1)
		path.append(S.torso(Vector2(line[i].x, line[i].y), 0.014))
		radii.append(0.0125 * (0.25 + 0.95 * sin(PI * minf(0.12 + u * 0.72, 1.0))))
	var gold := F.scale(Color("f0bc4c"))
	Tailor.horn(b, path, radii, [gold.darkened(0.15), gold, gold.lightened(0.25)], false, 6)
	var head := S.torso(Vector2(-24, 0.013), 0.02)
	S.petal(b, head + Vector3(0.016, 0, 0.002), S.aim(Vector3(-1, 0.05, 0.12), Vector3(-0.35, 0.1, 1)), 0.055, 0.04, [gold.lightened(0.2), gold], q.trim, {"cut": "petal", "rows": 5, "round": 0.4, "band": 0.003})
	S.stone(b, S.torso(Vector2(4, -0.03), 0.018), Basis(Vector3.RIGHT, 0.02), Vector3(0.036, 0.048, 0.018), q.gem, q.metal, "drop")


## ★100: a fan of ice over the heart, its longest blade down the middle.
static func _ice_breast(b: Dictionary, q: Dictionary) -> void:
	for k in 5:
		var x := k - 2.0
		var yaw := x * 17.0
		S.on(b, S.torso, [Vector2(yaw * 0.6, 0.026), Vector2(yaw, -0.02), Vector2(yaw * 1.25, -0.092 + 0.022 * absf(x))], 0.034, "blade", q.lac, q.trim, 0.013 + 0.003 * (2.0 - absf(x)), {"band": 0.0035, "round": 0.26, "steps": 3})
	S.stone(b, S.torso(Vector2(0, 0.012), 0.024), ID, Vector3(0.036, 0.05, 0.02), q.gem, q.trim, "leaf")


## ★150: a bird's skull of gold, black feathers spreading from it.
static func _raven_breast(b: Dictionary, q: Dictionary) -> void:
	for row in 2:
		for s: float in [-1.0, 1.0]:
			for k in 4:
				var yaw := s * (13.0 + 25.0 * k)
				S.petal(b, S.round_at(yaw, Vector2(0.116 + 0.006 * row, 0.108 + 0.006 * row), 0.062 + 0.014 * row), S.facing(yaw, 13.0 + 9.0 * row, -s * 8.0), (0.108 - 0.014 * k) * (1.0 - 0.3 * row), 0.052, _plume(q), q.lace if row == 0 else null, {"cut": "feather", "bend": -0.3, "band": 0.0035, "rows": 4})
	var at := S.torso(Vector2(0, 0.012), 0.022)
	S.petal(b, at + Vector3(0, 0.02, 0.002), S.facing(0.0, 6.0), 0.092, 0.042, q.plate, q.trim, {"cut": "horn", "round": 0.5, "bend": -0.35, "band": 0.004})
	for s: float in [-1.0, 1.0]:
		S.petal(b, at + Vector3(s * 0.008, 0.012, 0.0), S.aim(Vector3(s, 0.62, -0.25), Vector3(s * 0.3, 0, 1)), 0.074, 0.03, q.plate, q.trim, {"band": 0.003, "rows": 4, "sway": s * 0.01})
		S.stone(b, at + Vector3(s * 0.013, 0.006, 0.01), S.facing(s * 25.0, 0.0, s * -20.0), Vector3(0.014, 0.018, 0.008), q.gem, q.metal, "leaf")


static func _plume(q: Dictionary) -> Array:
	return [F.feather(Color("131c3c")), F.feather(Color("23407e")), F.feather(Color("7fb0f4"))] if q.step == 6 else [F.feather((q.lac[2] as Color)), F.feather((q.lac[0] as Color))]


## ★200: the crescent holds the dark stone, lapels of violet behind it.
static func _moon_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(5, -0.066), Vector2(28, -0.036), Vector2(50, 0.016), Vector2(56, 0.07)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.062, "blade", q.lac, q.metal, 0.012, {"band": 0.005, "round": 0.1})
	var at := S.torso(Vector2(0, -0.012), 0.024)
	K.arc(b, at, ID, 0.034, 0.024, 0.009, 150.0, 390.0, q.metal, 14, true)
	S.stone(b, at + Vector3(0, 0.006, 0.0), ID, Vector3(0.04, 0.04, 0.018), q.gem, q.trim, "oval")


## The divine robe: cords of silk tied over the crossing, a flower knot and two tassels.
static func _cords(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(52, 0.062), Vector2(28, 0.024), Vector2(0, -0.006)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.009, "strap", [q.trim], null, 0.018, {"round": 0.5})
		Couture.tassel(b, S.torso(Vector2(s * 7.0, -0.01), 0.026), Basis(Vector3.BACK, s * 0.12), 0.075, Color(q.scarf[0], 1.0), q.metal)
	for k in 6:
		var a := TAU * k / 6.0
		S.petal(b, S.torso(Vector2(0, -0.006), 0.022), S.aim(Vector3(sin(a), cos(a), 0)), 0.032, 0.022, [q.scarf[1], q.scarf[0]], q.metal, {"cut": "petal", "rows": 3, "band": 0.0025, "round": 0.25})
	S.stone(b, S.torso(Vector2(0, -0.006), 0.027), ID, Vector3(0.02, 0.02, 0.01), q.gem, q.trim, "oval")


## ★250: a rib cage of black plate, blood alight in its seams.
static func _demon_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var line := [Vector2(3, -0.066 + 0.032 * k), Vector2(28, -0.046 + 0.034 * k), Vector2(54 - 4 * k, 0.004 + 0.032 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.036, "blade", q.lac, q.lace, 0.012 + 0.003 * k, {"band": 0.004, "round": 0.2})
		var seam := [Vector2(4, -0.086), Vector2(30, -0.07), Vector2(58, -0.024)]
		S.on(b, S.torso, seam if s > 0.0 else _flip(seam), 0.009, "blade", [Color("ff3a4c")], null, 0.0125, {"lit": true, "round": 0.3})
	S.stone(b, S.torso(Vector2(0, -0.016), 0.026), ID, Vector3(0.04, 0.062, 0.022), q.gem, q.metal, "leaf")


## ★350: two clouds and the evening star between them.
static func _dusk_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(4, -0.06), Vector2(26, -0.034), Vector2(46, 0.012), Vector2(56, 0.062)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.058, "leaf", [q.lac[2], q.lac[0]], q.metal, 0.012, {"band": 0.0045, "round": 0.08})
		S.cloud(b, S.torso(Vector2(s * 20.0, -0.024), 0.016), S.facing(s * 20.0), 0.03, [Color("ffd8e6"), Color.WHITE], q.metal, s, 0.0, 9)
		S.cloud(b, S.torso(Vector2(s * 40.0, 0.016), 0.014), S.facing(s * 40.0), 0.024, [Color("dfe8ff"), Color.WHITE], q.metal, s, 0.0, 9)
	S.stone(b, S.torso(Vector2(0, -0.022), 0.024), ID, Vector3(0.034, 0.054, 0.02), q.gem, q.trim, "drop")


## ★500: a moth of white gold, the moon in its body.
static func _moth_breast(b: Dictionary, q: Dictionary) -> void:
	var at := S.torso(Vector2(0, -0.016), 0.018)
	for s: float in [-1.0, 1.0]:
		var high := [Vector2(3, -0.018), Vector2(24, 0.012), Vector2(46, 0.044)]
		var low := [Vector2(3, -0.024), Vector2(20, -0.046), Vector2(32, -0.09)]
		S.on(b, S.torso, low if s > 0.0 else _flip(low), 0.05, "petal", [q.lac[2], q.lac[0]], q.metal, 0.012, {"band": 0.004, "round": 0.12})
		S.on(b, S.torso, high if s > 0.0 else _flip(high), 0.062, "petal", [q.lac[1], q.lac[0]], q.metal, 0.015, {"band": 0.004, "round": 0.12})
		S.stone(b, S.torso(Vector2(s * 31.0, 0.022), 0.022), S.facing(s * 31.0), Vector3(0.02, 0.02, 0.008), q.gem, q.trim, "oval")
	S.stone(b, at + Vector3(0, 0, 0.006), ID, Vector3(0.026, 0.066, 0.02), q.gem, q.metal, "leaf")


## The Chatur's collar of a judge: tiers of flame, the ribs of the dead in gold, a skull.
static func _reaper_breast(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var line := [Vector2(9, -0.026 - 0.024 * k), Vector2(32, -0.03 - 0.022 * k), Vector2(60 - 5 * k, 0.006 - 0.024 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.02, "blade", q.plate, q.trim, 0.013, {"band": 0.003, "round": 0.35})
	for row in 2:
		var n := 11 if row == 0 else 9
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (300.0 / n)
			var front := 0.5 + 0.5 * cos(deg_to_rad(yaw))
			S.petal(b, S.round_at(yaw, Vector2(0.112 + 0.006 * row, 0.1 + 0.006 * row), 0.082 + 0.012 * row), S.facing(yaw, 30.0 + 14.0 * row), (0.068 + 0.02 * front) * (1.0 if row == 0 else 0.62), 0.056 if row == 0 else 0.046, [q.lac[2], q.lac[0]] if row == 0 else q.plate, metal if row == 0 else q.trim, {"cut": "ogee", "bend": -0.3, "band": 0.005, "rows": 4})
	Cuts.band(b, Vector3(0, 0.088, -0.006), ID, Vector2(0.092, 0.08), [Vector2(-0.004, 0.026), Vector2(0.008, 0.016), Vector2(0.018, 0.0), Vector2(0.026, -0.006)], [q.trim, metal, metal, metal.darkened(0.2)], -180, 180, 18)
	_skull(b, S.torso(Vector2(0, -0.036), 0.024), ID, 0.034, q)


## A skull of ivory gold with eyes alight.
static func _skull(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary) -> void:
	var bone := F.pearl(Color("fff2d8"))
	K.dome(b, at + basis * Vector3(0, r * 0.12, -r * 0.5), basis, Vector3(r, r, r), 100.0, 88.0, -40.0, [bone, bone, bone.darkened(0.12)], q.metal, 0.0, 0.0, 8, 4)
	S.petal(b, at + basis * Vector3(0, -r * 0.35, r * 0.28), basis, r * 0.85, r * 1.05, [bone.darkened(0.08), bone], q.metal, {"cut": "shield", "rows": 4, "band": r * 0.08, "round": 0.2})
	for s: float in [-1.0, 1.0]:
		S.stone(b, at + basis * Vector3(s * r * 0.4, r * 0.05, r * 0.38), basis * S.facing(s * 20.0, 0.0, s * -18.0), Vector3(r * 0.5, r * 0.44, r * 0.2), Color("ff5cc4"), Color("3a0c2c"), "oval")


# --- Shoulders --------------------------------------------------------------------------

## A shoulder of lames, each hanging from under the last: [param n] of them, [param s] the
## size of all, [param tip] how far each comes to a point in its middle.
static func _lames(b: Dictionary, at: Vector3, side: float, n: int, s: float, fill: Array, rim: Color, tip := 0.4, span := 84.0, pipe := 0.0055) -> void:
	var basis := Basis(Vector3.BACK, side * -0.06)
	var cut := func(x: float) -> float: return 1.0 - tip * absf(x)
	for k in range(n - 1, -1, -1):
		var top: float = [0.014, 0.058, 0.074, 0.084, 0.09][k] * s
		var hem: float = [0.07, 0.087, 0.098, 0.106, 0.112][k] * s
		var y: float = [0.08, 0.054, 0.02, -0.018, -0.054][k] * s
		var c: Color = Tailor.shade(fill, float(k) / maxi(n - 1, 1))
		S.coat(b, at + basis * Vector3(0, y, 0), Vector2(top, top), Vector2(hem, hem * 0.96), (0.056 if k > 0 else 0.034) * s, side * 90.0 - span, side * 90.0 + span, [c.lightened(0.14), c, c.darkened(0.1)], {"rim": rim, "pipe": pipe, "rows": 2 if k == 0 else 1, "n": 6, "folds": 0.0, "deep": 0.0, "bow": 0.85, "cut": cut, "basis": basis, "open": false})


## A broad curved blade (a fang, a claw, a horn of plate) standing on the shoulder:
## [param lead] where it goes, [param hook] where it ends up turning.
static func _claw(b: Dictionary, root: Vector3, lead: Vector3, hook: Vector3, long: float, wide: float, fill: Array, rim: Variant, cut := "horn", face := Vector3.BACK) -> void:
	var d := lead.normalized()
	var h := hook.normalized()
	var path := Tailor.curve([root, root + d * long * 0.36, root + (d * 0.62 + h * 0.2) * long, root + (d * 0.72 + h * 0.62) * long], 3)
	S.lay(b, path, face, wide, cut, fill, rim, {"band": wide * 0.09, "round": 0.3})
	S.lay(b, path, -face, wide, cut, [(fill[-1] as Color).darkened(0.2)], null, {"round": 0.1})


static func _boss(b: Dictionary, at: Vector3, side: float, q: Dictionary, size := 1.0, shape := "drop") -> void:
	S.stone(b, at + Vector3(side * 0.04, 0.078 * (0.55 + 0.45 * size), 0.024), S.facing(side * 45.0, -48.0), Vector3(0.034, 0.042, 0.016) * size, q.gem, q.metal, shape)


static func _pauldron(b: Dictionary, q: Dictionary, rank: int, side: float) -> void:
	var metal: Color = q.metal
	var trim: Color = q.trim
	var lac: Array = q.lac
	var edge: Color = q.lace
	var grand := side > 0.0
	var at := Vector3(side * -0.01, 0.0, 0)
	match rank:
		Regalia.STAR:
			_lames(b, at, side, 4 if grand else 3, 1.18 if grand else 1.0, lac, metal, 0.42)
			for k in 2 if grand else 1:
				# The serpent's fangs.
				_claw(b, at + Vector3(side * (0.03 + 0.034 * k), 0.068 - 0.012 * k, 0.034 - 0.05 * k), Vector3(side * 0.7, 0.6, 0.1 - 0.2 * k), Vector3(side * 0.1, 1.0, -0.1), 0.19 - 0.03 * k, 0.062, [metal, trim, Color("fffaf0")], null, "horn", Vector3(side * 0.35, 0.0, 1).normalized())
			_boss(b, at, side, q, 1.15)
		Regalia.STAR + 1:
			_lames(b, at, side, 3, 1.16 if grand else 1.02, [lac[2], lac[1]], trim, 0.55)
			for k in 3 if grand else 2:
				var dir := Vector3(side * (0.5 + 0.34 * k), 1.0 - 0.32 * k, -0.22 - 0.1 * k)
				S.petal(b, at + Vector3(side * (0.022 + 0.032 * k), 0.066 - 0.014 * k, -0.01 + 0.012 * k), S.aim(dir, Vector3(side * 0.35, 0.2, 1)), 0.2 - 0.028 * k + (0.02 if grand else -0.02), 0.076, lac.duplicate() if k % 2 == 0 else [lac[2], lac[0]], trim, {"cut": "blade", "round": 0.3, "band": 0.005, "rows": 5})
			_boss(b, at, side, q, 1.2, "leaf")
		Regalia.STAR + 2:
			# The raven's coat, and its talons holding a stone.
			for row in 3 if grand else 2:
				for k in 5 - row:
					var off := k - (4 - row) * 0.5
					var yaw := side * 90.0 + off * 33.0
					S.petal(b, at + S.round_at(yaw, Vector2(0.034, 0.034), 0.03 + 0.02 * row), S.facing(yaw, 32.0 + 19.0 * row), (0.185 - 0.03 * row) * (1.08 if grand else 0.92), 0.07, _plume(q), metal if row == 0 else null, {"cut": "feather", "bend": -0.2 - 0.3 * row, "band": 0.004, "rows": 5, "round": 0.2})
			for k in 3:
				var yaw := side * 90.0 + (k - 1) * 48.0
				var d := S.round_at(yaw, Vector2.ONE, 0.0)
				_claw(b, at + Vector3(side * 0.018, 0.086, 0), d * 0.9 + Vector3(0, 0.18, 0), Vector3(d.x * 0.3, -1.0, d.z * 0.3), 0.105, 0.03, q.plate, trim, "horn", Vector3(0, 0.6, 0) + d * 0.5)
			_boss(b, at + Vector3(side * -0.022, 0.012, -0.02), side, q, 1.2, "oval")
		Regalia.STAR + 3:
			# Two sickles of the moon sweeping back over dark lames.
			_lames(b, at, side, 4 if grand else 3, 1.14 if grand else 1.02, lac, metal, 0.3)
			for k in 2:
				var r := (0.092 - 0.026 * k) * (1.12 if grand else 0.9)
				_crescent(b, at + Vector3(side * (0.05 + 0.02 * k), 0.13 - 0.014 * k, -0.02 + 0.03 * k), S.facing(side * 24.0, 0.0, side * -26.0), r, 0.052 - 0.014 * k, q.plate if k == 0 else [lac[1], lac[0]], trim if k == 0 else metal, 54.0, k == 0)
			_boss(b, at, side, q, 1.25, "oval")
		Regalia.DIVINE:
			# Wide sleeves that fall to a point, under lames tied with silk.
			var arm := S.aim(Vector3(side * 0.5, -1.0, 0), Vector3(0, 0, 1))
			S.coat(b, at + Vector3(side * 0.012, 0.034, 0), Vector2(0.056, 0.056), Vector2(0.116, 0.112), 0.17, -180.0, 180.0, [q.coat], {"rim": metal, "band": q.band, "lining": q.lining, "folds": 5, "deep": 0.007, "n": 20, "basis": arm, "bow": 0.7, "rows": 3, "wide": 0.018, "cut": func(x: float) -> float: return 0.84 + 0.3 * pow(absf(x), 2.0)})
			_lames(b, at, side, 3, 1.06, lac, metal, 0.2)
			for s: float in [-1.0, 1.0]:
				Couture.tassel(b, at + Vector3(side * 0.09, 0.02, s * 0.05), Basis(Vector3.BACK, side * 0.2), 0.07, Color(q.scarf[0], 1.0), trim)
			_boss(b, at, side, q, 1.05, "oval")
		Regalia.SET, Regalia.DRAGON:
			# The demon's hand closed on the shoulder; a smaller guard opposite.
			_lames(b, at, side, 4 if grand else 3, 1.2 if grand else 1.0, lac, edge, 0.5, 84.0, 0.006)
			for k in 3 if grand else 1:
				var z := 0.05 - 0.05 * k if grand else 0.0
				_claw(b, at + Vector3(side * 0.024, 0.066, z), Vector3(side * 0.95, 0.72 - 0.06 * absf(k - 1.0), z * 3.0), Vector3(side * 0.12, 1.0, -z * 1.5), 0.25 - 0.024 * absf(k - 1.0) if grand else 0.17, 0.078, [lac[1], lac[0], Color("ff3048")], edge, "horn", Vector3(side * 0.2, 0.25, 1).normalized())
			_boss(b, at, side, q, 1.3, "leaf")
		Regalia.SKY:
			_lames(b, at, side, 4 if grand else 3, 1.1 if grand else 1.0, [lac[0], lac[1], lac[2]], metal, 0.3)
			for k in 3:
				var place: Vector3 = [Vector3(0.028, 0.104, -0.03), Vector3(0.118, 0.066, -0.01), Vector3(0.072, 0.08, 0.036)][k]
				var size: float = [0.056, 0.052, 0.06][k] * (1.08 if grand else 0.92)
				S.cloud(b, at + Vector3(side * place.x, place.y, place.z), S.facing(side * (28.0 + 14.0 * k), -10.0), size, [Color("ffc8da") if k == 1 else Color("e0e8ff"), Color.WHITE], metal, side, PI * (0.5 - 0.5 * side) + side * 0.5)
			S.stone(b, at + Vector3(side * 0.09, 0.07, 0.064), S.facing(side * 48.0, -10.0), Vector3(0.026, 0.03, 0.014), q.gem, trim, "drop")
		Regalia.HEAVEN:
			# A moth's wing folded on the shoulder, the moon in its eye.
			_lames(b, at, side, 3, 1.1, [q.vest, q.lining], metal, 0.2)
			for k in 2:
				var dir := Vector3(side * (0.75 + 0.35 * k), 0.75 - 0.8 * k, -0.35 - 0.1 * k)
				var root := at + Vector3(side * (0.012 + 0.02 * k), 0.082 - 0.014 * k, 0.012 + 0.012 * k)
				S.petal(b, root, S.aim(dir, Vector3(side * 0.25, 0.45, 1)), (0.23 - 0.03 * k) * (1.06 if grand else 0.94), 0.135 - 0.015 * k, [lac[2], lac[1], lac[0]], metal, {"cut": "petal", "sway": side * -0.05, "band": 0.007, "round": 0.12, "rows": 7, "vein": trim, "rib": 0.05})
				S.stone(b, root + dir.normalized() * 0.13 + Vector3(0, 0.0, 0.014) + Vector3(side * 0.012, 0.012, 0), S.facing(side * 18.0, -24.0), Vector3(0.036, 0.036, 0.01), q.gem if k == 0 else F.gem(Color("a8f4d8")), metal, "oval")
			_boss(b, at, side, q, 1.15, "oval")
		Regalia.CHATUR:
			# Flames of lacquer and gold, a scythe rising out of them.
			for row in 3:
				for k in 5 - row:
					var off := k - (4 - row) * 0.5
					var yaw := side * 90.0 + off * 36.0
					S.petal(b, at + S.round_at(yaw, Vector2(0.036, 0.036), 0.026 + 0.021 * row), S.facing(yaw, 34.0 + 20.0 * row), 0.18 - 0.03 * row, 0.088, [lac[2], lac[1], lac[0]] if row != 1 else q.plate, metal if row != 1 else trim, {"cut": "ogee", "bend": -0.2 - 0.36 * row, "band": 0.006, "rows": 5, "round": 0.2})
			var path := Tailor.curve([at + Vector3(side * 0.02, 0.06, -0.01), at + Vector3(side * 0.07, 0.165, -0.02), at + Vector3(side * 0.155, 0.235, -0.03), at + Vector3(side * 0.265, 0.235, -0.04), at + Vector3(side * 0.35, 0.155, -0.05)], 3)
			for face: float in [1.0, -1.0]:
				S.lay(b, path, Vector3(0, 0.12, face).normalized(), 0.094, "blade", [lac[2], lac[1], lac[0], Color("ffd0f0")], metal, {"band": 0.009, "round": 0.18})
			_boss(b, at, side, q, 1.4)
		_:
			match int(q.step):
				0:
					if grand:
						_lames(b, at, side, 2 + int(t_of(rank) >= 1), 0.92, lac, edge if t_of(rank) < 2 else metal, 0.25, 78.0, 0.005)
					else:
						_lames(b, at, side, 1, 0.92, lac, edge, 0.25, 78.0, 0.005)
				1:
					_lames(b, at, side, 4 if grand else 2, 1.04 if grand else 0.95, lac, metal, 0.36)
					_boss(b, at, side, q, 0.95 if grand else 0.8)
				_:
					_lames(b, at, side, 4 if grand else 2, 1.12 if grand else 1.0, lac, metal, 0.42)
					if grand:
						for k in 1 + int(q.step == 3):
							_claw(b, at + Vector3(side * (0.02 + 0.036 * k), 0.07 - 0.01 * k, 0.012 - 0.03 * k), Vector3(side * 0.75, 0.62, -0.05 - 0.2 * k), Vector3(side * 0.2, 1.0, -0.4), 0.185 - 0.03 * k, 0.06, q.plate if k == 0 else [lac[1], lac[0]], trim if k == 0 else metal, "blade", Vector3(side * 0.35, 0.1, 1).normalized())
					_boss(b, at, side, q, 1.05)


# --- Waist ------------------------------------------------------------------------------

const HIP := Vector2(0.142, 0.13)


static func _belt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var c: Array = q.scarf
	S.waistcoat(b, q.coat, metal if step >= 1 else q.lace, 0.186)
	S.purse(b, q.hide, metal if step >= 1 else (q.hide as Color).lightened(0.25), q.gem if step >= 1 else (q.hide as Color).lightened(0.4))
	match rank:
		Regalia.STAR: _serpent_skirt(b, q)
		Regalia.STAR + 1: _ice_skirt(b, q)
		Regalia.STAR + 2: _raven_skirt(b, q)
		Regalia.STAR + 3: _eclipse_skirt(b, q)
		Regalia.DIVINE: _robe(b, q)
		Regalia.SET, Regalia.DRAGON: _demon_skirt(b, q)
		Regalia.SKY: _dusk_skirt(b, q)
		Regalia.HEAVEN: _moth_skirt(b, q)
		Regalia.CHATUR: _reaper_skirt(b, q)
		_: _plain_skirt(b, q, rank)
	# The sash, a cord of metal round its middle.
	var cloth: Color = c[1] if step != 10 else q.lining
	Cuts.band(b, Vector3(0, 0.09, -0.005), ID, Vector2(0.137, 0.124), [Vector2(0.0, 0.034), Vector2(0.011, 0.028), Vector2(0.009, 0.004), Vector2(0.012, 0.0), Vector2(0.01, -0.024), Vector2(0.0, -0.032)], [cloth.lightened(0.15), cloth.lightened(0.08), cloth.darkened(0.18), cloth.lightened(0.04), cloth, cloth.darkened(0.3)], -180, 180, 16)
	if step >= 1:
		Cuts.band(b, Vector3(0, 0.09, -0.005), ID, Vector2(0.15, 0.137), [Vector2(-0.003, 0.0085), Vector2(0.002, 0.005), Vector2(0.002, -0.005), Vector2(-0.003, -0.0085)], [metal.lightened(0.2), metal, metal, metal.darkened(0.25)], -180, 180, 16)
	_knives(b, q)
	if rank == Regalia.CHATUR:
		return
	# Its knot at the left hip, two ends falling.
	var hip := S.round_at(36.0, HIP + Vector2(0.014, 0.014), 0.088)
	if step >= 3:
		S.stone(b, Vector3(0, 0.09, 0.137), ID, Vector3(0.05, 0.05, 0.018) * (1.0 + 0.015 * step), q.gem, metal, "oval" if step != 5 else "square")
	else:
		S.stud(b, Vector3(0, 0.09, 0.128), ID, 0.018, metal if step >= 1 else (q.hide as Color).lightened(0.25))
	for k in 2:
		var turn := S.facing(36.0, 12.0, 8.0 - 20.0 * k)
		var long := 0.16 + 0.008 * step - 0.035 * k
		S.sash(b, [hip, hip + turn * Vector3(0, -long * 0.35, 0.01), hip + turn * Vector3(0.006, -long * 0.7, 0.002), hip + turn * Vector3(0, -long, 0.012)], turn.z, 0.034, 0.05, c, metal if step >= 1 else null, null, 2, 0.004)
	S.roll(b, hip, Vector2(0.01, 0.01), 0.016, [(c[0] as Color).lightened(0.1), c[0], c[1]], 0.0, 0.0, 7, 5)


## Two sheathed knives in the back of the sash, their hilts to the right hand.
static func _knives(b: Dictionary, q: Dictionary) -> void:
	var step: int = q.step
	for k in 1 + int(step >= 1):
		var yaw := -92.0 - 26.0 * k
		var basis := S.facing(yaw, 0.0, -62.0)
		var at := S.round_at(yaw, HIP + Vector2(0.018, 0.018), 0.094)
		var case: Color = q.lac[1] if step >= 1 else q.hide
		S.petal(b, at + basis * Vector3(0, -0.012, 0), basis, 0.125, 0.034, [case.lightened(0.1), case], q.metal, {"cut": "tail", "band": 0.004, "rows": 4, "round": 0.35})
		Tailor.horn(b, [at + basis * Vector3(0, -0.014, 0.004), at + basis * Vector3(0, 0.0, 0.004), at + basis * Vector3(0, 0.004, 0.004), at + basis * Vector3(0, 0.06, 0.006)], [0.02, 0.02, 0.0095, 0.011], [q.metal, q.metal, q.scarf[1], q.scarf[0]], false, 6)
		S.stud(b, at + basis * Vector3(0, 0.066, 0.006), basis * Basis(Vector3.RIGHT, -PI * 0.5), 0.013, q.trim, 0.8, 6)


## The short tunic under everything.
static func _under(b: Dictionary, q: Dictionary, long := 0.1, wide := 0.158, c: Variant = null) -> void:
	var cloth: Color = c if c is Color else Color(q.lining)
	S.coat(b, Vector3(0, 0.07, -0.005), Vector2(0.132, 0.12), Vector2(wide, wide * 0.94), long, -180.0, 180.0, [cloth, cloth.darkened(0.14)], {"rim": q.metal if q.step >= 1 else null, "pipe": 0.005, "folds": 8, "deep": 0.006, "n": 24, "rows": 2})


## Plates of lacquer hung over the hips from [param from] to [param to] degrees.
static func _hang(b: Dictionary, q: Dictionary, from: float, to: float, n: int, long: float, wide: float, o := {}) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var yaw := s * lerpf(from, to, float(k) / maxi(n - 1, 1))
			S.petal(b, S.round_at(yaw, HIP + Vector2.ONE * float(o.get("out", 0.006)), float(o.get("y", 0.078))), S.facing(yaw, float(o.get("lean", 20.0)), s * float(o.get("roll", 0.0))), long * (1.0 + float(o.get("longer", 0.0)) * k / maxi(n - 1, 1)), wide, o.get("fill", q.lac), o.get("rim", q.lace), {"cut": o.get("cut", "ogee"), "bend": o.get("bend", -0.12), "rows": 5, "round": 0.18, "band": 0.0055})


static func _plain_skirt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var coat: Color = q.coat
	var rim: Color = q.lace
	if step == 0:
		_under(b, q, 0.095)
		S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.198, 0.19), 0.135, 42.0, 318.0, [coat, coat.darkened(0.1)], {"rim": rim, "folds": 4, "deep": 0.008, "n": 20, "rows": 2, "cut": _blades(5.0, 0.3)})
		if t_of(rank) >= 1:
			_hang(b, q, 74.0, 74.0, 1, 0.1, 0.1, {"lean": 26.0})
		return
	_under(b, q, 0.1)
	if step == 1:
		S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.226, 0.216), 0.2, 40.0, 320.0, [coat, coat, coat.darkened(0.12)], {"rim": rim, "lining": q.lining, "folds": 5, "deep": 0.011, "n": 25, "rows": 3, "cut": _blades(5.0, 0.32)})
		_hang(b, q, 58.0, 100.0, 2, 0.115, 0.092, {"lean": 26.0})
		_front(b, q, 0.15, 0.066)
		return
	# The split coat: short before, two long tails behind.
	var long := 0.27 if step == 2 else 0.295
	for s: float in [-1.0, 1.0]:
		var from := 112.0 if s > 0.0 else 182.0
		S.coat(b, Vector3(0, 0.076, -0.005), HIP, Vector2(0.24, 0.24), long, from, from + 66.0, [coat, coat, coat.darkened(0.12)], {"rim": rim, "band": q.band, "wide": 0.016, "lining": q.lining, "folds": 2, "deep": 0.012, "n": 10, "cut": _blades(2.0, 0.26)})
		from = 40.0 if s > 0.0 else 236.0
		S.coat(b, Vector3(0, 0.08, -0.005), HIP + Vector2(0.004, 0.004), Vector2(0.222, 0.206), 0.19, from, from + 84.0, [coat, coat.darkened(0.08)], {"rim": rim, "lining": q.lining, "folds": 2, "deep": 0.01, "n": 12, "rows": 3, "cut": _blades(2.0, 0.3)})
	_hang(b, q, 56.0, 112.0, 2 if step == 2 else 3, 0.12, 0.094, {"lean": 26.0, "out": 0.012})
	_front(b, q, 0.17, 0.07)


## The cloth before the thighs, cut to a point.
static func _front(b: Dictionary, q: Dictionary, long: float, wide: float, cut := "tail") -> void:
	S.petal(b, S.round_at(0.0, HIP, 0.076), S.facing(0.0, 9.0), long, wide, [q.band], q.metal, {"cut": cut, "bend": -0.06, "round": 0.08, "band": 0.007})


## ★50: a skirt of the serpent's scales over an ink-black coat.
static func _serpent_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, 0.1)
	S.coat(b, Vector3(0, 0.076, -0.005), HIP, Vector2(0.244, 0.238), 0.275, 44.0, 316.0, [coat, coat, coat.darkened(0.1)], {"rim": q.metal, "band": q.band, "wide": 0.018, "lining": q.lining, "folds": 5, "deep": 0.013, "n": 25, "cut": _blades(5.0, 0.26)})
	_hang(b, q, 44.0, 158.0, 4, 0.15, 0.108, {"lean": 27.0})
	_hang(b, q, 62.0, 138.0, 3, 0.085, 0.09, {"lean": 36.0, "out": 0.014, "fill": q.plate, "rim": q.trim})
	_front(b, q, 0.18, 0.076)


## ★100: long blades of ice instead of a coat.
static func _ice_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, 0.11, 0.162, q.coat)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var yaw := s * (171.0 - 34.0 * k)
			S.petal(b, S.round_at(yaw, HIP + Vector2(0.004, 0.004) * (k % 2), 0.08), S.facing(yaw, 20.0, -s * 4.0), 0.31 - 0.035 * k, 0.104, [q.coat, q.coat, q.lac[1]] if k % 2 == 0 else [q.lac[2], q.lac[1], q.lac[0]], q.trim if k % 2 else q.metal, {"cut": "blade", "bend": 0.12, "rows": 6, "round": 0.2, "band": 0.007})
	_hang(b, q, 38.0, 96.0, 2, 0.13, 0.086, {"lean": 26.0, "out": 0.014, "cut": "blade"})
	_front(b, q, 0.17, 0.07, "blade")


## ★150: the raven's tail under a short coat.
static func _raven_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, 0.1)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var yaw := s * (176.0 - 23.0 * k)
			S.petal(b, S.round_at(yaw, HIP, 0.076), S.facing(yaw, 19.0 + 2.0 * k, -s * 3.0), 0.33 - 0.035 * k, 0.098, _plume(q), q.metal, {"cut": "feather", "bend": 0.16, "rows": 6, "round": 0.18, "band": 0.005})
	S.coat(b, Vector3(0, 0.08, -0.005), HIP + Vector2(0.004, 0.004), Vector2(0.216, 0.204), 0.165, 38.0, 322.0, [coat, coat.darkened(0.08)], {"rim": q.metal, "band": q.band, "wide": 0.015, "lining": q.lining, "folds": 6, "deep": 0.01, "n": 24, "rows": 3, "cut": _blades(6.0, 0.3)})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (60.0 + 32.0 * k)
			S.petal(b, S.round_at(yaw, HIP + Vector2(0.014, 0.014), 0.082), S.facing(yaw, 32.0), 0.1, 0.066, _plume(q), null, {"cut": "feather", "bend": -0.35, "rows": 4})
	_front(b, q, 0.18, 0.072)


## ★200: the coat of the eclipse, short on the left, a train on the right.
static func _eclipse_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, 0.11)
	S.coat(b, Vector3(0, 0.072, -0.005), HIP - Vector2(0.003, 0.003), Vector2(0.262, 0.262), 0.31, 52.0, 324.0, [coat, coat, coat.darkened(0.1)], {"rim": q.metal, "band": q.band, "wide": 0.024, "lining": q.lining, "folds": 5, "deep": 0.015, "n": 25, "bow": 0.85, "cut": func(x: float) -> float: return (0.76 + 0.2 * smoothstep(-1.0, 0.4, x)) * (1.0 - 0.14 * absf(sin(PI * 2.5 * (x + 1.0))))})
	S.coat(b, Vector3(0, 0.082, -0.005), HIP + Vector2(0.004, 0.004), Vector2(0.226, 0.216), 0.2, 196.0, 316.0, [q.lac[1], q.lac[0]], {"rim": q.metal, "folds": 3, "deep": 0.01, "n": 15, "rows": 3, "cut": _blades(3.0, 0.34)})
	_hang(b, q, 40.0, 40.0, 1, 0.16, 0.09, {"lean": 18.0, "out": 0.01})
	for k in 2:
		var yaw := 72.0 + 38.0 * k
		S.petal(b, S.round_at(yaw, HIP + Vector2(0.01, 0.01), 0.08), S.facing(yaw, 24.0), 0.15, 0.1, q.lac, q.metal, {"cut": "ogee", "bend": -0.1, "rows": 5})
	_front(b, q, 0.2, 0.076)


## The divine robe: to the ankles, wrapped over to the left, a great bow of silk behind.
static func _robe(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var silk := (q.vest as Color).lerp(q.lining, 0.5)
	_under(b, q, 0.13, 0.165, q.vest)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.25, 0.244), 0.29, 40.0, 321.0, [coat, coat, coat.darkened(0.08)], {"rim": q.metal, "band": q.band, "wide": 0.028, "lining": q.lining, "folds": 8, "deep": 0.011, "n": 30, "bow": 0.85})
	for s: float in [-1.0, 1.0]:
		S.petal(b, S.round_at(s * 15.0, HIP - Vector2(0.002, 0.002), 0.076), S.facing(s * 15.0, 12.0), 0.25 + 0.012 * s, 0.072, [q.vest, silk], q.metal, {"cut": "strap", "bend": -0.1, "round": 0.04})
	# The bow: two loops and two ends.
	var knot := Vector3(0, 0.086, -0.148)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var up := 0.05 - 0.075 * k
			S.sash(b, [knot, knot + Vector3(s * 0.07, up + 0.03, -0.03), knot + Vector3(s * 0.135, up, -0.028), knot + Vector3(s * 0.07, up - 0.035, -0.046), knot + Vector3(s * 0.01, -0.004, -0.02)], [Vector3(0, 0.2, -1), Vector3(0, 0.8, -0.8), Vector3(s, 0, -0.4), Vector3(0, -0.6, -1), Vector3(0, 0, -1)], 0.04, 0.05, [q.scarf[1], q.scarf[0], q.scarf[1]], q.metal, null, 2)
		S.sash(b, [knot, knot + Vector3(s * 0.04, -0.08, -0.03), knot + Vector3(s * 0.075, -0.19, -0.05), knot + Vector3(s * 0.1, -0.29, -0.085)], Vector3(0, 0.15, -1), 0.045, 0.07, q.scarf, q.metal, null, 2)
	S.stone(b, knot + Vector3(0, 0, -0.026), S.facing(180.0), Vector3(0.044, 0.05, 0.018), q.gem, q.metal, "oval")
	_front(b, q, 0.2, 0.07)


## ★250: a torn coat full of wind, crimson inside, black blades over it.
static func _demon_skirt(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	_under(b, q, 0.1, 0.156, q.lining)
	S.coat(b, Vector3(0, 0.076, -0.005), HIP, Vector2(0.258, 0.256), 0.32, 46.0, 314.0, [coat, coat, coat.darkened(0.15)], {"rim": q.lace, "pipe": 0.008, "lining": q.lining, "folds": 6, "deep": 0.02, "n": 28, "wind": Vector3(0.05, 0.02, -0.04), "cut": _blades(7.0, 0.4)})
	_hang(b, q, 40.0, 160.0, 4, 0.17, 0.1, {"lean": 24.0, "cut": "blade"})
	_hang(b, q, 60.0, 132.0, 3, 0.085, 0.084, {"lean": 34.0, "out": 0.014, "fill": q.plate, "rim": q.lace})
	_front(b, q, 0.19, 0.074, "blade")
	S.petal(b, S.round_at(0.0, HIP + Vector2(0.01, 0.01), 0.05), S.facing(0.0, 9.0), 0.12, 0.012, [Color("ff3a4c")], null, {"cut": "blade", "lit": true, "round": 0.3, "rows": 4})


## ★350: petals of evening cloud and two sashes afloat.
static func _dusk_skirt(b: Dictionary, q: Dictionary) -> void:
	var scallop := func(n: float) -> Callable: return func(x: float) -> float: return 0.86 + 0.14 * absf(sin(PI * n * 0.5 * (x + 1.0)))
	S.coat(b, Vector3(0, 0.066, -0.005), HIP - Vector2(0.006, 0.006), Vector2(0.25, 0.244), 0.275, 34.0, 326.0, [q.lining, (q.lining as Color).lightened(0.35)], {"rim": q.trim, "folds": 6, "deep": 0.013, "n": 30, "cut": scallop.call(6.0)})
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.23, 0.222), 0.2, 40.0, 320.0, [q.coat], {"rim": q.metal, "band": q.band, "wide": 0.018, "folds": 5, "deep": 0.011, "n": 25, "cut": scallop.call(5.0)})
	_under(b, q, 0.1, 0.158, q.coat)
	_hang(b, q, 52.0, 128.0, 3, 0.11, 0.1, {"lean": 32.0, "cut": "shield"})
	for s: float in [-1.0, 1.0]:
		S.cloud(b, S.round_at(s * 58.0, HIP + Vector2(0.03, 0.03), 0.07), S.facing(s * 58.0, -8.0), 0.042, [Color("ffc8da"), Color.WHITE], q.metal, s, 0.0, 9)
	_front(b, q, 0.18, 0.07)


## ★500: four wings of the moon's moth over a robe of midnight.
static func _moth_skirt(b: Dictionary, q: Dictionary) -> void:
	S.coat(b, Vector3(0, 0.066, -0.005), HIP - Vector2(0.006, 0.006), Vector2(0.24, 0.232), 0.29, 26.0, 334.0, [q.band, q.band, (q.band as Color).lightened(0.12)], {"rim": q.metal, "lining": q.lac[2], "folds": 7, "deep": 0.012, "n": 28, "bow": 0.88})
	_under(b, q, 0.12, 0.162, q.coat)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var yaw := s * (152.0 - 74.0 * k)
			var turn := S.facing(yaw, 27.0 - 3.0 * k, s * (4.0 - 10.0 * k))
			var at := S.round_at(yaw, HIP + Vector2(0.006, 0.006), 0.082)
			S.petal(b, at, turn, 0.3 - 0.07 * k, 0.2 - 0.03 * k, [q.lac[2], q.lac[1], q.lac[0]], q.metal, {"cut": "petal", "bend": 0.1, "rows": 8, "round": 0.16, "band": 0.009, "vein": q.trim, "rib": 0.05})
			S.stone(b, at + turn * Vector3(0, -0.17 + 0.03 * k, 0.036), turn, Vector3(0.05, 0.05, 0.012), q.gem, q.metal, "oval")
		S.petal(b, S.round_at(s * 38.0, HIP + Vector2(0.01, 0.01), 0.082), S.facing(s * 38.0, 20.0), 0.16, 0.08, [q.lac[1], q.lac[0]], q.metal, {"cut": "tail", "bend": -0.08})
	_front(b, q, 0.22, 0.08)


## The Chatur: a judge's front cloth between flames, scythes for coat-tails.
static func _reaper_skirt(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	S.coat(b, Vector3(0, 0.07, -0.005), HIP - Vector2(0.004, 0.004), Vector2(0.2, 0.19), 0.17, -180.0, 180.0, [q.vest, (q.vest as Color).lerp(q.lining, 0.35)], {"rim": metal, "folds": 12, "deep": 0.007, "n": 36, "rows": 2, "pipe": 0.009})
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.255, 0.255), 0.29, 70.0, 290.0, [q.coat], {"rim": metal, "band": q.band, "lining": q.lining, "folds": 4, "deep": 0.013, "n": 20, "wide": 0.022, "cut": _blades(4.0, 0.3)})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (38.0 + 30.0 * k)
			S.petal(b, S.round_at(yaw, HIP + Vector2(0.01, 0.01), 0.086), S.facing(yaw, 28.0), 0.2 - 0.012 * k, 0.096, [q.lac[2], q.lac[1], q.lac[0]] if k != 1 else q.plate, metal if k != 1 else q.trim, {"cut": "ogee", "bend": 0.28, "sway": s * 0.06, "vein": q.trim if k != 1 else null, "rib": 0.1})
		S.petal(b, S.round_at(s * 150.0, HIP + Vector2(0.01, 0.01), 0.086), S.facing(s * 150.0, 30.0), 0.17, 0.11, q.plate, q.trim, {"cut": "ogee", "bend": -0.1})
	S.petal(b, S.round_at(0.0, HIP + Vector2(0.006, 0.006), 0.084), S.facing(0.0, 9.0), 0.27, 0.094, [q.coat], metal, {"cut": "tail", "bend": -0.06, "round": 0.1, "band": 0.012, "rows": 8})
	_skull(b, Vector3(0, 0.084, 0.146), ID, 0.038, q)


# --- Head -------------------------------------------------------------------------------

const TILT := -8.0


static func _brow(yaw: float, up := 0.0, out := 0.0) -> Vector3:
	return Vector3(0, 0.205, -0.004) + Basis(Vector3.RIGHT, deg_to_rad(TILT)) * S.round_at(yaw, Vector2(0.184 + out, 0.171 + out) * _snug(yaw), up)


## How close the hair lies at [param yaw]: the parting leaves the left temple hollow.
static func _snug(yaw: float) -> float:
	return 1.0 - 0.13 * exp(-pow((wrapf(yaw, -180.0, 180.0) - 52.0) / 36.0, 2.0)) - 0.04 * exp(-pow((wrapf(yaw, -180.0, 180.0) + 52.0) / 36.0, 2.0))


## Cuts.band drawn in to the hair (_snug), its hidden inner edges reaching on to it.
static func _fillet(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, rows: Array, cols: Array, from := -180.0, to := 180.0, n := 20) -> void:
	var pts := []
	var tint := []
	var hints := []
	for i in rows.size():
		var row: Vector2 = rows[i]
		var line := []
		var paint := []
		var out := []
		for k in n + 1:
			var yaw := lerpf(from, to, float(k) / n)
			var d := S.round_at(yaw, r * _snug(yaw) + Vector2.ONE * row.x, row.y)
			line.append(at + basis * d)
			paint.append(cols[i])
			var a := deg_to_rad(yaw)
			var lip := signf(row.y) if i == 0 or i == rows.size() - 1 else 0.4 * signf(row.y)
			out.append(basis * Vector3(sin(a), lip * 1.6, cos(a)))
		pts.append(line)
		tint.append(paint)
		hints.append(out)
	K.grid(b, pts, tint, hints)


## A crescent with its horns up: [param from] and [param to] degrees round its centre.
static func _crescent(b: Dictionary, at: Vector3, basis: Basis, r: float, wide: float, fill: Array, rim: Variant, open := 70.0, both := false) -> void:
	var path := []
	for i in 13:
		var a := deg_to_rad(lerpf(90.0 + open, 450.0 - open, i / 12.0))
		path.append(at + basis * Vector3(cos(a) * r, sin(a) * r, 0))
	S.lay(b, path, basis.z, wide, "spindle", fill, rim, {"band": wide * 0.1, "round": 0.26})
	if both:
		S.lay(b, path, -basis.z, wide, "spindle", fill, rim, {"band": wide * 0.1, "round": 0.26})


static func _helm(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var c: Array = q.scarf
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(TILT))
	var at := Vector3(0, 0.205, -0.004)
	var r := Vector2(0.182, 0.169)
	# The band: cloth tied behind for the plain and the serpent, metal for the rest.
	if step <= 4:
		_fillet(b, at + Vector3(0, 0, -0.018), tilt, r + Vector2(0.004, 0.021), [Vector2(-0.034, 0.013), Vector2(0.0, 0.019), Vector2(0.006, 0.011), Vector2(0.006, -0.011), Vector2(0.0, -0.019), Vector2(-0.034, -0.013)], [c[2], c[0], c[1], c[1], c[2], c[2]])
		var knot := at + tilt * Vector3(-0.075, 0.0, -0.2)
		S.stud(b, knot + Vector3(-0.004, 0, -0.012), S.facing(-163.0), 0.022, c[0])
		for k in 2:
			S.sash(b, [knot, knot + Vector3(-0.045 - 0.02 * k, 0.012 - 0.02 * k, -0.04), knot + Vector3(-0.085 + 0.01 * k, -0.04 - 0.035 * k, -0.062), knot + Vector3(-0.15 + 0.06 * k, -0.075 - 0.075 * k, -0.085)], Vector3(-0.45, 0.45, -0.75), 0.03, 0.062, c, metal if step >= 1 else null, null, 3, 0.0045)
	else:
		_fillet(b, at, tilt, r, [Vector2(-0.024, 0.01), Vector2(0.0, 0.014), Vector2(0.007, 0.008), Vector2(0.004, 0.0), Vector2(0.007, -0.008), Vector2(0.0, -0.014), Vector2(-0.024, -0.01)], [metal.darkened(0.3), metal.lightened(0.25), metal.lightened(0.1), (q.lac[1] as Color), metal, metal.darkened(0.25), metal.darkened(0.4)], -140, 140, 18)
	match rank:
		Regalia.STAR: _fang_tiara(b, q)
		Regalia.STAR + 1: _ice_crest(b, q)
		Regalia.STAR + 2: _raven_crest(b, q)
		Regalia.STAR + 3: _moon_crown(b, q)
		Regalia.DIVINE: _hairpins(b, q)
		Regalia.SET, Regalia.DRAGON: _demon_horns(b, q)
		Regalia.SKY: _dusk_crown(b, q)
		Regalia.HEAVEN: _moth_crown(b, q)
		Regalia.CHATUR: _reaper_crown(b, q)
		_:
			if step == 0:
				if t_of(rank) >= 1:
					_fillet(b, at, tilt, r + Vector2(0.008, 0.01), [Vector2(0.0, 0.026), Vector2(0.007, 0.02), Vector2(0.008, -0.012), Vector2(0.0, -0.018)], [metal.darkened(0.2), metal.lightened(0.25), metal, metal.darkened(0.25)], -26.0, 26.0, 6)
				return
			_guard(b, q)
			if step >= 2:
				_side_moon(b, q)
			if step == 3:
				_crescent(b, _brow(0.0, 0.085, 0.012), tilt, 0.062, 0.03, q.plate, q.trim, 62.0)


## The brow guard: two broad blades of lacquer meeting under a stone.
static func _guard(b: Dictionary, q: Dictionary, wide := 0.044, reach := 74.0, fill: Variant = null) -> void:
	for s: float in [-1.0, 1.0]:
		var path := []
		var outs := []
		for i in 8:
			var u := i / 7.0
			var yaw := s * lerpf(0.0, reach, u)
			path.append(_brow(yaw, 0.012 + 0.03 * u * u, 0.012))
			outs.append(Vector3(sin(deg_to_rad(yaw)), 0.15, cos(deg_to_rad(yaw))))
		S.lay(b, path, outs, wide, "blade", fill if fill is Array else q.lac, q.metal, {"band": 0.0055, "round": 0.22})
	S.stone(b, _brow(0.0, 0.02, 0.018), Basis(Vector3.RIGHT, deg_to_rad(TILT)), Vector3(0.036, 0.048, 0.018), q.gem, q.metal, "drop")


## A small crescent and a blade worn at the left temple.
static func _side_moon(b: Dictionary, q: Dictionary) -> void:
	var at := _brow(66.0, 0.052, 0.014)
	for k in 2:
		S.petal(b, at + Vector3(0, -0.02, -0.01 - 0.02 * k), S.aim(Vector3(0.55 + 0.2 * k, 1.0 - 0.4 * k, -0.6), Vector3(1, 0, 0.5)), 0.17 - 0.03 * k, 0.056, q.lac if k == 0 else q.plate, q.metal if k == 0 else q.trim, {"cut": "blade", "sway": -0.02, "band": 0.0045, "rows": 5, "round": 0.24})
	_crescent(b, at, S.facing(62.0, -6.0), 0.036, 0.022, q.plate, q.trim, 60.0)
	S.stone(b, at, S.facing(62.0, -6.0), Vector3(0.026, 0.026, 0.012), q.gem, null, "oval")


## ★50: the serpent's two fangs rise from the brow.
static func _fang_tiara(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.05, 84.0)
	for s: float in [-1.0, 1.0]:
		_claw(b, _brow(s * 25.0, 0.022, 0.012), Vector3(s * 0.75, 0.75, -0.1), Vector3(s * -0.25, 1.0, -0.1), 0.15, 0.044, [q.metal, q.trim, Color("fffaf0")], null, "horn", Vector3(s * 0.4, 0, 1).normalized())
		_claw(b, _brow(s * 62.0, 0.03, 0.01), Vector3(s * 0.8, 0.6, -0.35), Vector3(s * 0.1, 1.0, -0.6), 0.17, 0.05, q.lac, q.metal, "blade", Vector3(s * 0.9, 0, 0.6).normalized())


## ★100: a crest of ice, all of it on one side, and a star of it on the brow.
static func _ice_crest(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.046, 66.0, [q.lac[1], q.lac[2]])
	for k in 5:
		var yaw := 34.0 + 21.0 * k
		var tall: float = [0.12, 0.17, 0.215, 0.18, 0.13][k]
		var a := deg_to_rad(yaw)
		S.petal(b, _brow(yaw, 0.0, 0.006 + 0.003 * (k % 2)), S.aim(Vector3(0.35 + 0.35 * sin(a), 1.0, 0.25 * cos(a) - 0.25), Vector3(sin(a), 0.1, cos(a))), tall, 0.074, [q.lac[2], q.lac[1], q.lac[0]], q.trim, {"cut": "blade", "band": 0.005, "rows": 5, "round": 0.28})
	for k in 2:
		S.petal(b, _brow(-52.0 - 24.0 * k, 0.0, 0.006), S.aim(Vector3(-0.6, 0.9 - 0.35 * k, -0.35), Vector3(-1, 0.1, 0.5)), 0.12 - 0.02 * k, 0.056, [q.lac[2], q.lac[0]], q.trim, {"cut": "blade", "band": 0.004, "rows": 4, "round": 0.28})


## ★150: the raven's beak over the brow, its crest of feathers swept back on the left.
static func _raven_crest(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.046, 80.0)
	S.petal(b, _brow(0.0, 0.075, 0.002), S.facing(0.0, 26.0), 0.085, 0.052, q.plate, q.trim, {"cut": "horn", "round": 0.5, "bend": -0.7, "band": 0.004})
	for k in 6:
		var u := k / 5.0
		var root := _brow(58.0 + 11.0 * u, 0.03 + 0.012 * u, 0.012)
		var dir := Vector3(lerpf(0.42, 0.75, u), lerpf(1.0, -0.05, u), lerpf(-0.55, -1.0, u))
		S.petal(b, root, S.aim(dir, Vector3(0.9, 0.3, 0.6)), 0.3 - 0.1 * absf(u - 0.35), 0.082, _plume(q), q.metal if k % 2 == 0 else q.trim, {"cut": "feather", "sway": 0.03, "band": 0.004, "rows": 6, "round": 0.18})
	for k in 3:
		S.petal(b, _brow(-60.0 - 8.0 * k, 0.03, 0.012), S.aim(Vector3(-0.42 - 0.1 * k, 0.62 - 0.3 * k, -1.0), Vector3(-1.0, 0.3, 0.2)), 0.19 - 0.02 * k, 0.062, _plume(q), q.metal, {"cut": "feather", "band": 0.004, "rows": 4, "round": 0.18})
	S.stone(b, _brow(62.0, 0.03, 0.024), S.facing(62.0), Vector3(0.04, 0.04, 0.018), q.gem, q.metal, "oval")


## ★200: the horned moon stands behind the head with three knives of light in its bay.
static func _moon_crown(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.05, 80.0)
	var hub := Vector3(0, 0.37, -0.14)
	_crescent(b, hub, ID, 0.2, 0.088, q.plate, q.trim, 46.0, true)
	_crescent(b, hub + Vector3(0, 0.012, 0.012), ID, 0.168, 0.03, [q.lac[0], q.gem], null, 52.0)
	for k in 3:
		var x := (k - 1) * 0.085
		S.petal(b, hub + Vector3(x, 0.2 - 0.05 * absf(k - 1.0), 0), S.aim(Vector3(x, -1.0, 0)), 0.16 - 0.03 * absf(k - 1.0), 0.036, [q.gem, (q.lac[0] as Color), q.lac[1]], q.trim, {"cut": "leaf", "rows": 6, "band": 0.004, "round": 0.3})
	for s: float in [-1.0, 1.0]:
		S.petal(b, _brow(s * 70.0, 0.02, 0.008), S.aim(Vector3(s * 0.6, 0.8, -0.6), Vector3(s, 0, 0.5)), 0.16, 0.056, q.lac, q.metal, {"cut": "blade", "sway": -s * 0.02, "rows": 5, "round": 0.24})


## The divine head: a low tiara, a fan of pins on either side and falling ribbons.
static func _hairpins(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.034, 52.0, q.plate)
	_crescent(b, _brow(0.0, 0.066, 0.008), Basis(Vector3.RIGHT, deg_to_rad(TILT)), 0.036, 0.018, q.plate, q.trim, 60.0)
	for s: float in [-1.0, 1.0]:
		var at := _brow(s * 78.0, 0.035, 0.012)
		for k in 4:
			S.petal(b, at, S.aim(Vector3(s * (0.35 + 0.3 * k), 1.0 - 0.34 * k, -0.3), Vector3(s * 0.8, 0.2, 0.8)), 0.13 - 0.008 * k, 0.034, q.plate, q.trim, {"cut": "tail", "band": 0.0035, "rows": 4, "round": 0.2})
		for k in 5:
			var a := TAU * k / 5.0
			S.petal(b, at + S.facing(s * 70.0) * Vector3(0, 0, 0.012), S.facing(s * 70.0) * S.aim(Vector3(sin(a), cos(a), 0.15)), 0.04, 0.032, [q.scarf[1], q.scarf[0]], q.metal, {"cut": "petal", "rows": 3, "band": 0.003, "round": 0.3})
		S.stone(b, at + S.facing(s * 70.0) * Vector3(0, 0, 0.018), S.facing(s * 70.0), Vector3(0.02, 0.02, 0.01), q.gem, q.trim, "oval")
		S.sash(b, [at + Vector3(0, -0.01, -0.01), at + Vector3(s * 0.02, -0.08, -0.03), at + Vector3(s * 0.01, -0.16, -0.05), at + Vector3(s * 0.035, -0.23, -0.07)], Vector3(s, 0.1, 0.1), 0.022, 0.03, [q.scarf[0], q.scarf[1]], q.metal, null, 2, 0.003)


## ★250: a demon's horns, black to blood, and his mask pushed aside.
static func _demon_horns(b: Dictionary, q: Dictionary) -> void:
	_guard(b, q, 0.054, 86.0)
	for s: float in [-1.0, 1.0]:
		var root := _brow(s * 38.0, 0.024, 0.0)
		var path := Tailor.curve([root, root + Vector3(s * 0.05, 0.05, 0.02), root + Vector3(s * 0.09, 0.13, 0.0), root + Vector3(s * 0.07, 0.22, -0.05), root + Vector3(s * 0.02, 0.28, -0.1)], 3)
		Tailor.horn(b, path, Cuts.spread([0.034, 0.032, 0.026, 0.017, 0.0], path.size(), 1.0), [q.lac[2], q.lac[1], Color("b81430"), Color("ff5060")], false, 8)
		Cuts.band(b, path[3], S.aim((path[2] as Vector3) - path[4]), Vector2(0.034, 0.034), [Vector2(-0.003, 0.012), Vector2(0.003, 0.006), Vector2(0.003, -0.006), Vector2(-0.003, -0.012)], [q.trim, q.metal, q.metal, q.metal], -180, 180, 8)
	# The mask on the right side of the hair.
	var turn := S.facing(-62.0, -16.0, 14.0)
	var at := Vector3(-0.142, 0.292, 0.06)
	var face := F.metal(Color("b0142c"))
	K.dome(b, at - turn.z * 0.05, turn, Vector3(0.082, 0.1, 0.09), 82.0, 62.0, -58.0, [face.lightened(0.1), face, face.darkened(0.2)], q.metal, 0.0, 0.0, 8, 5)
	for s: float in [-1.0, 1.0]:
		S.petal(b, at + turn * Vector3(s * 0.008, 0.004, 0.044), turn * S.aim(Vector3(s, 0.5, -0.2)), 0.05, 0.022, [Color("fff0a0"), Color("ffd040")], Color("1a0c10"), {"cut": "blade", "rows": 3, "band": 0.004})
		Tailor.horn(b, [at + turn * Vector3(s * 0.026, 0.07, 0.024), at + turn * Vector3(s * 0.046, 0.108, 0.034), at + turn * Vector3(s * 0.04, 0.146, 0.022)], [0.013, 0.01, 0.0], [q.lac[1], q.trim], false, 5)
		Tailor.horn(b, [at + turn * Vector3(s * 0.018, -0.046, 0.034), at + turn * Vector3(s * 0.022, -0.016, 0.052)], [0.0075, 0.0], [Color("fffaf0")], false, 5)


## ★350: the evening moon lying among clouds, knives of rose crystal in a ring above.
static func _dusk_crown(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (27.0 + 24.0 * k)
			S.cloud(b, _brow(yaw, 0.03 - 0.006 * k, 0.01), S.facing(yaw, -6.0), 0.046 - 0.006 * k, [Color("ffc8da") if k == 1 else Color("e0e8ff"), Color.WHITE], q.metal, -s, PI * (0.5 + 0.5 * s) - s * 0.5)
		for k in 2:
			S.petal(b, _brow(s * (88.0 + 8.0 * k), 0.01, 0.01), S.aim(Vector3(s * (0.55 + 0.4 * k), 1.0 - 0.5 * k, -0.55), Vector3(s, 0.2, 0.6)), 0.15 - 0.02 * k, 0.056, [q.lac[2], q.lac[0]], q.trim, {"cut": "blade", "rows": 4, "band": 0.004, "round": 0.26})
	_crescent(b, _brow(0.0, 0.112, 0.012), Basis(Vector3.RIGHT, deg_to_rad(TILT)), 0.078, 0.042, [Color("ffe6b0"), F.metal(Color("ffd884"))], q.trim, 58.0)
	S.stone(b, _brow(0.0, 0.024, 0.018), Basis(Vector3.RIGHT, deg_to_rad(TILT)), Vector3(0.036, 0.048, 0.018), q.gem, q.trim, "drop")
	for k in 7:
		var a := deg_to_rad(-60.0 + 20.0 * k)
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, Vector3(0, 0.32, -0.13) + d * 0.25, S.aim(-d), 0.1 if k % 2 else 0.075, 0.034, [q.gem, F.gem(Color("ffd4e4"))], q.trim, {"cut": "leaf", "rows": 4, "band": 0.004, "round": 0.36})


## ★500: a moth's feathered horns, a crescent on the brow and the full moon behind.
static func _moth_crown(b: Dictionary, q: Dictionary) -> void:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(TILT))
	_guard(b, q, 0.048, 80.0)
	_crescent(b, _brow(0.0, 0.092, 0.01), tilt, 0.066, 0.036, q.plate, q.trim, 58.0)
	var hub := Vector3(0, 0.37, -0.15)
	K.arc(b, hub, ID, 0.2, 0.03, 0.012, 0.0, 360.0, q.metal, 28)
	K.arc(b, hub, ID, 0.166, 0.012, 0.008, 0.0, 360.0, q.lining, 24)
	for k in 9:
		var a := deg_to_rad(-100.0 + 25.0 * k)
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, hub + d * 0.21, S.aim(d), 0.075 if k % 2 == 0 else 0.05, 0.05, [q.lac[1], q.lac[0]], q.metal, {"cut": "petal", "rows": 3, "band": 0.005, "round": 0.2})
	for s: float in [-1.0, 1.0]:
		# The antennae: a white gold rib with barbs on both sides, drawn as one broad feather.
		var root := _brow(s * 20.0, 0.024, 0.008)
		var path := Tailor.curve([root, root + Vector3(s * 0.06, 0.09, -0.02), root + Vector3(s * 0.14, 0.17, -0.07), root + Vector3(s * 0.24, 0.2, -0.13)], 3)
		for face: float in [1.0, -1.0]:
			S.lay(b, path, Vector3(s * 0.3, 0.2, face).normalized(), 0.062, "feather", [F.feather(Color("cfe0ff")), F.feather(Color("ffffff"))], null, {"vein": q.metal, "rib": 0.16, "round": 0.1})
		S.petal(b, _brow(s * 74.0, 0.012, 0.01), S.aim(Vector3(s * 0.8, 0.55, -0.5), Vector3(s, 0.2, 0.6)), 0.15, 0.09, [q.lac[2], q.lac[0]], q.metal, {"cut": "petal", "rows": 5, "round": 0.16})
		S.stone(b, _brow(s * 82.0, 0.055, 0.045), S.facing(s * 70.0), Vector3(0.026, 0.026, 0.01), q.gem, q.metal, "oval")


## The Chatur: the crown of the king of the dead: three tiers and a spire of flame between
## a buffalo's great horns, two scythes closing a ring behind.
static func _reaper_crown(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var hot: Color = q.lac[0]
	_guard(b, q, 0.05, 86.0, q.plate)
	for row in 3:
		var y := 0.258 + 0.041 * row
		var r := Vector2(0.166 - 0.04 * row, 0.158 - 0.038 * row)
		Cuts.band(b, Vector3(0, y, -0.02), Basis(Vector3.RIGHT, -0.1), r, [Vector2(-0.004, 0.018), Vector2(0.004, 0.012), Vector2(0.004, -0.01), Vector2(-0.004, -0.018)], [q.trim, gold, q.lac[1], gold.darkened(0.2)], -180, 180, 16)
		var n := 7 - row
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (250.0 / n)
			var a := deg_to_rad(yaw)
			S.petal(b, Vector3(0, y + 0.004, -0.02) + S.round_at(yaw, r, 0.0), S.aim(Vector3(sin(a) * 0.28, 1.0, cos(a) * 0.28 - 0.1), Vector3(sin(a), 0, cos(a))), 0.08 - 0.013 * row, 0.058 - 0.006 * row, [q.lac[1], hot] if (k + row) % 2 == 0 else q.plate, gold if (k + row) % 2 == 0 else q.trim, {"cut": "ogee", "rows": 4, "band": 0.005, "round": 0.22})
	Tailor.turn(b, Vector3(0, 0.363, -0.038), Basis(Vector3.RIGHT, -0.1), [Vector2(0.0, 0.15), Vector2(0.008, 0.106), Vector2(0.026, 0.074), Vector2(0.017, 0.066), Vector2(0.041, 0.039), Vector2(0.03, 0.031), Vector2(0.07, 0.0)], [q.trim, gold, hot, gold, q.lac[1], gold, gold], 9)
	for s: float in [-1.0, 1.0]:
		var root := Vector3(s * 0.15, 0.262, -0.01)
		var path := Tailor.curve([root, root + Vector3(s * 0.12, -0.012, 0.0), root + Vector3(s * 0.225, 0.055, -0.01), root + Vector3(s * 0.25, 0.15, -0.02), root + Vector3(s * 0.2, 0.23, -0.03)], 3)
		Tailor.horn(b, path, Cuts.spread([0.046, 0.042, 0.034, 0.022, 0.0], path.size(), 1.0), [q.lac[2], q.lac[2], q.lac[1], q.lac[0], Color("ffc4ea")], false, 8)
		for k in 2:
			var i := 3 + 4 * k
			var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
			Cuts.band(b, path[i], S.aim(-along), Vector2.ONE * (0.045 - 0.011 * k), [Vector2(-0.003, 0.014), Vector2(0.004, 0.007), Vector2(0.004, -0.007), Vector2(-0.003, -0.014)], [q.trim, gold, gold, gold.darkened(0.2)], -180, 180, 8)
		# The flame before the ear.
		S.petal(b, _brow(s * 84.0, 0.0, 0.012), S.aim(Vector3(s * 0.55, 1.0, -0.3), Vector3(s, 0, 0.7)), 0.15, 0.08, q.plate, q.trim, {"cut": "ogee", "sway": s * 0.05, "band": 0.006})
	S.stone(b, _brow(0.0, 0.028, 0.026), Basis(Vector3.RIGHT, deg_to_rad(TILT)), Vector3(0.05, 0.066, 0.024), q.gem, q.trim, "drop")


# --- Feet, hands, neck -------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var hide: Color = q.hide
	var c: Array = q.scarf
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.024, 0.066, 0.068, 0.0), Vector4(-0.008, 0.061, 0.063, 0.0), Vector4(-0.05, 0.056, 0.06, 0.0), Vector4(-0.1, 0.054, 0.058, 0.0)], [hide.lightened(0.1), hide, hide, hide.darkened(0.15)], -180.0, 180.0, 12)
	# The shins bound in the scarf's cloth.
	for k in 3 if step < 2 else 2:
		var y := -0.02 - 0.03 * k if step < 2 else -0.062 - 0.026 * k
		Cuts.band(b, Vector3(0, y, 0), Basis(Vector3.BACK, 0.22 - 0.44 * (k % 2)), Vector2(0.056, 0.06), [Vector2(0.002, 0.012), Vector2(0.007, 0.006), Vector2(0.007, -0.006), Vector2(0.002, -0.012)], [c[0], c[1], c[1], c[2]], -180, 180, 10)
	if step == 0:
		Cuts.band(b, Vector3(0, 0.02, 0), ID, Vector2(0.062, 0.064), [Vector2(0.0, 0.012), Vector2(0.007, 0.007), Vector2(0.007, -0.007), Vector2(0.0, -0.012)], [q.lace, q.lace, q.lace, hide], -180, 180, 12)
		if t_of(rank) >= 1:
			S.petal(b, Vector3(0, 0.03, 0.068), S.facing(0.0, 3.0), 0.11, 0.07, q.lac, q.lace, {"cut": "ogee", "bend": -0.12, "round": 0.24})
		return
	# The greave: a blade of lacquer down the shin, a second over the knee, one at the calf.
	var fill: Array = q.lac if step < 4 or step == 8 else [q.lac[0], q.lac[1]]
	S.petal(b, Vector3(0, 0.046, 0.066), S.facing(0.0, 4.0), 0.142, 0.092, fill, q.lace, {"cut": "ogee", "bend": -0.18, "round": 0.26})
	S.petal(b, Vector3(0, 0.03, 0.076), S.aim(Vector3(0, 1.0, 0.1), Vector3(0, -0.1, 1)), 0.064 + 0.003 * step, 0.066, q.plate, q.trim, {"cut": "ogee", "bend": 0.4, "round": 0.24, "rows": 5})
	if step >= 2:
		S.stone(b, Vector3(0, 0.028, 0.09), ID, Vector3(0.022, 0.028, 0.012), q.gem, metal, "drop")
		for s: float in [-1.0, 1.0]:
			for k in 1 + int(step >= 5):
				S.petal(b, Vector3(s * 0.056, 0.0 - 0.022 * k, -0.008), S.aim(Vector3(s * (0.5 + 0.2 * k), 0.95 - 0.45 * k, -0.62), Vector3(s, 0.1, 0.5)), 0.088 + 0.004 * step - 0.014 * k, 0.05, _plume(q) if step == 6 else fill, q.lace, {"cut": "feather" if step == 6 else ("petal" if step == 10 else "blade"), "band": 0.004, "rows": 4, "round": 0.24})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	Cuts.finger(b, q.metal)
	var s := 1.0 + 0.02 * int(q.step)
	_crescent(b, Vector3(0, 0.004, 0.026), ID, 0.017 * s, 0.01 * s, q.lac if q.step >= 1 else q.plate, q.metal, 48.0)
	S.stone(b, Vector3(0, 0.002, 0.026), ID, Vector3(0.02, 0.026, 0.012) * s, q.gem, q.metal, "drop")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var s := 1.0 + 0.012 * int(q.step)
	var hang := Vector3(0, 0.012, 0.138)
	Tailor.horn(b, Tailor.curve([Vector3(-0.074, 0.07, 0.092), Vector3(-0.04, 0.034, 0.126), hang, Vector3(0.04, 0.034, 0.126), Vector3(0.074, 0.07, 0.092)], 3), Cuts.spread([1, 1], 13, 0.0036), [metal], false, 4)
	_crescent(b, hang + Vector3(0, -0.006, 0.002), ID, 0.022 * s, 0.012 * s, q.plate, q.trim, 56.0)
	S.stone(b, hang + Vector3(0, -0.004, 0.003), ID, Vector3(0.02, 0.028, 0.012) * s, q.gem, metal, "drop")
