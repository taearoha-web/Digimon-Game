extends RefCounted
## The archer's wardrobe: a prince or princess of the high forest. A forester's hood, jerkin
## and feather (Lv.1-30), the rangers' short coat with a mantle of leaves on the bow arm
## (Lv.40-60), an officer's coat with a branch-work breastplate (Lv.70-90), the champion's
## ivory and gold laurel (Lv.100). Then every star has its own cut: ★50 the dawn forest's
## leaf mantle, ★100 crystal leaves over a swallow-tailed jacket, ★150 the sky king's folded
## wings and feather cape, ★200 the eclipse coat to the heels, the divine one a priest-king's
## robe; the sets are a gale that lifts the coat (★250), cloud and wind-drops (★350) and the
## white stag of heaven (★500); the Chatur is Garuda on the world tree.
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const BRONZE := Color("b07c44")
const GOLD := Color("e2a93e")
const SILVER := Color("b4c6d4")


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q, rank)
		"pauldron": _pauldron(b, q, rank, side)
		"belt": _belt(b, q, rank)
		"helm": _helm(b, q, rank)
		"boots": _boots(b, q, rank)
		"ring": _ring(b, q, rank)
		"amulet": _amulet(b, q, rank)


## The rank's cloth, leaves, metal and stones: coat (the main satin), lining, vest (the
## tunic under it), band (the embroidered border), leaf (root to tip), metal and its light
## trim, gem, plume (long feathers) and down (short ones), hide (leather). [i]step[/i]: 0-3
## the plain cuts, 4 up the stars.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"step": 4, "hide": Color("6b4226"), "gem": p.get("gem", Color("4fe0a0")), "metal": GOLD, "trim": Color("ffe3a0")}
	var t := rank - Regalia.PLAIN
	if t >= 0:
		q.step = [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(t, 0, 9)]
		var row: Array = [
			["6d7f3c", "3a4a22", "d8c69a", "5a3c22", "5f7f34", "a8c25a", "b07c44"],
			["5b6b34", "303c1e", "d8c69a", "50361f", "54762f", "a0bc58", "a9a08c"],
			["56708a", "2c3a4c", "dfe3e2", "4a3a30", "3f6b52", "9cc48c", "b7c0c8"],
			["236b48", "143a28", "ece2c4", "123a2a", "3a8a4e", "b4dc78", "c8924c"],
			["9c2f22", "4a1512", "f0dfbc", "5a1a14", "b8651e", "f4c04a", "d9a03e"],
			["4a358c", "241a4a", "e8e0f4", "2c1f5c", "5a6cc0", "b8d4f4", "b9c2d6"],
			["26397e", "121c44", "dfe8f8", "182556", "2f7f8c", "9ce4dc", "c4cede"],
			["e6dabb", "3f6b4a", "f8f2e2", "3f7350", "3f8a54", "b8dc84", "d2a24a"],
			["7a1f16", "36100c", "f2e2c2", "4a120e", "2f6b44", "a4cc68", "e0a23c"],
			["f4ead0", "1f6b46", "ffffff", "1f6a48", "1f8a52", "b4e878", "e6ac3c"]][clampi(t, 0, 9)]
		var fine: bool = q.step >= 1
		q.coat = F.satin(Color(row[0])) if fine else Color(row[0])
		q.lining = F.satin(Color(row[1])) if fine else Color(row[1])
		q.vest = Color(row[2]) if q.step < 2 else F.satin(Color(row[2]))
		q.band = Color(row[3]) if q.step < 2 else F.brocade(Color(row[3]))
		q.leaf = [Color(row[4]).darkened(0.1), Color(row[4]), Color(row[5])]
		q.metal = Color(row[6])
		q.trim = Color(row[6]).lightened(0.4)
		q.plume = [Color(row[4]).darkened(0.35), Color(row[4]), Color(row[5]).lightened(0.2)]
		q.down = [Color(row[2]), Color("ffffff")]
		q.hide = [Color("7a4e2c"), Color("6b4226"), Color("5c4434"), Color("5a3a24"), Color("5a2e1c"), Color("3c3040"), Color("2f3444"), Color("7a5434"), Color("4a2418"), Color("8a6238")][clampi(t, 0, 9)]
		return _finish(q)
	match rank:
		Regalia.STAR:  # the dawn forest
			q.merge({"coat": F.satin(Color("14543c")), "lining": F.satin(Color("0c2e24")), "vest": F.satin(Color("efe3bd")), "band": F.brocade(Color("0d3d2c")),
				"leaf": [Color("1f6a34"), Color("3f9a44"), Color("c6e26a")], "plume": [Color("14543c"), Color("2f8a58"), Color("c6e88a")], "down": [Color("efe3bd"), Color("ffffff")]}, true)
			q.gem = Color("3fe6a4")
		Regalia.STAR + 1:  # crystal indigo
			q.merge({"coat": F.satin(Color("1f4578")), "lining": F.satin(Color("9fd8f0")), "vest": F.satin(Color("e6f2fb")), "band": F.brocade(Color("15305c")),
				"leaf": [Color("2f7fc0"), Color("7fcdf0"), Color("effcff")], "plume": [Color("1f4a7a"), Color("4f9fd4"), Color("e6fbff")], "down": [Color("bfe8fa"), Color("ffffff")],
				"metal": Color("a9c2d8"), "trim": Color("f0faff"), "hide": Color("27405e")}, true)
			q.gem = Color("38c4ff")
		Regalia.STAR + 2:  # the king of the sky
			q.merge({"coat": F.brocade(Color("2350a4")), "lining": F.satin(Color("d6e6fa")), "vest": F.satin(Color("fbf6e6")), "band": F.brocade(Color("18387c")),
				"leaf": [Color("2350a4"), Color("5a92dc"), Color("ffffff")], "plume": [Color("8fb4e4"), Color("e6f0fc"), Color("ffffff")], "down": [Color("2f63bc"), Color("7fb2ee")],
				"hide": Color("2a3a64")}, true)
			q.gem = Color("5fd8ff")
		Regalia.STAR + 3:  # the eclipse
			q.merge({"coat": F.satin(Color("2a1a40")), "lining": F.satin(Color("7a35b8")), "vest": F.satin(Color("4a2a70")), "band": F.brocade(Color("1b102c")),
				"leaf": [Color("38205c"), Color("7a44b4"), Color("dca4ff")], "plume": [Color("1c1230"), Color("4e2f80"), Color("c08af4")], "down": [Color("7a44b4"), Color("e8c4ff")],
				"metal": Color("cf9238"), "trim": Color("ffdf96"), "hide": Color("2c2038")}, true)
			q.gem = Color("d070ff")
		Regalia.DIVINE:
			q.merge({"coat": F.satin(Color("f0e8d0")), "lining": F.satin(Color("4f8a64")), "vest": F.brocade(Color("4f8f68")), "band": F.brocade(Color("3c7a56")),
				"leaf": [Color("4a8a5c"), Color("8fc088"), Color("eef6c8")], "plume": [Color("6aa57c"), Color("cfe8c4"), Color("fffdf0")], "down": [Color("fffaf0"), Color("ffffff")],
				"metal": Color("dcae58"), "trim": Color("fff0c4"), "hide": Color("8a6a44")}, true)
			q.gem = Color("6ae0b0")
		Regalia.SET, Regalia.DRAGON:  # the emerald gale
			q.merge({"coat": F.satin(Color("0b6a46")), "lining": F.satin(Color("8fe8c0")), "vest": F.satin(Color("e4f6ec")), "band": F.brocade(Color("06402c")),
				"leaf": [Color("0a5a3c"), Color("1fa870"), Color("a4ffd4")], "plume": [Color("0a5a3c"), Color("27b27a"), Color("c8ffe4")], "down": [Color("dff6ea"), Color("ffffff")],
				"metal": Color("aac4be"), "trim": Color("f2fffa"), "hide": Color("133c30")}, true)
			q.gem = Color("28ff9c")
		Regalia.SKY:
			q.merge({"coat": F.satin(Color("dff0fc")), "lining": F.satin(Color("4fa8e4")), "vest": F.satin(Color("5fb4e8")), "band": F.brocade(Color("3f8fd0")),
				"leaf": [Color("4fb0ea"), Color("b4e6fc"), Color("ffffff")], "plume": [Color("7fcdf4"), Color("e2f7ff"), Color("ffffff")], "down": [Color("ffffff"), Color("d8fff4")],
				"metal": Color("9cc4dc"), "trim": Color("ffffff"), "hide": Color("4f7fa8")}, true)
			q.gem = Color("38dcff")
		Regalia.HEAVEN:  # the white stag
			q.merge({"coat": F.pearl(Color("fdf6ea")), "lining": F.satin(Color("2f9c7c")), "vest": F.satin(Color("d8f4e6")), "band": F.brocade(Color("2c8c70")),
				"leaf": [Color("e4f8ee"), Color("fffdf6"), Color("ffffff")], "plume": [Color("e8dcc4"), Color("fffaf0"), Color("ffffff")], "down": [Color("fff6e6"), Color("ffffff")],
				"metal": Color("eec25e"), "trim": Color("fff6d8"), "hide": Color("e8d8b8")}, true)
			q.gem = Color("26d29c")
		Regalia.CHATUR:  # Garuda on the world tree
			q.merge({"coat": F.brocade(Color("0a7a22")), "lining": F.satin(Color("f4f0d0")), "vest": F.satin(Color("fbf6e2")), "band": F.brocade(Color("06461a")),
				"leaf": [Color("056018"), Color("16b430"), Color("b8f46a")], "plume": [Color("054a16"), Color("12a02c"), Color("c0f870")], "down": [Color("fffdf0"), Color("dcffb0")],
				"metal": Color("f0ac2c"), "trim": Color("ffe9a0"), "hide": Color("0a4a1c")}, true)
			q.gem = Color("9cff4a")
	q.step = {Regalia.STAR: 4, Regalia.STAR + 1: 5, Regalia.STAR + 2: 6, Regalia.STAR + 3: 7, Regalia.DIVINE: 7, Regalia.SET: 8, Regalia.DRAGON: 8, Regalia.SKY: 9, Regalia.HEAVEN: 10, Regalia.CHATUR: 11}[rank]
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	q.metal = F.metal(q.metal)
	q.trim = F.metal(q.trim)
	q.gem = F.gem(q.gem)
	q.leaf = (q.leaf as Array).map(func(c: Color) -> Color: return F.pearl(c) if q.step == 10 else (F.satin(c) if q.step >= 1 else c))
	for key in ["plume", "down"]:
		q[key] = (q[key] as Array).map(func(c: Color) -> Color: return F.feather(c))
	q.plate = [(q.metal as Color).lightened(0.18), q.metal, (q.metal as Color).darkened(0.12)]
	return q


## The points of a line on the other side of the body.
static func _flip(line: Array) -> Array:
	return line.map(func(v: Vector2) -> Vector2: return Vector2(-v.x, v.y))


# --- Chest ------------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var coat: Color = q.coat
	var metal: Color = q.metal
	# The bodice, open over the tunic.
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.092, 0.094, 0.082, -0.007), Vector4(0.07, 0.119, 0.102, -0.007), Vector4(0.03, 0.132, 0.114, -0.007), Vector4(-0.01, 0.132, 0.115, -0.007), Vector4(-0.05, 0.128, 0.112, -0.007), Vector4(-0.122, 0.135, 0.12, -0.007)],
		[coat.lightened(0.05), coat.lightened(0.05), coat, coat, coat.darkened(0.08), coat.darkened(0.12)], -180.0, 180.0, 16)
	S.yoke(b, [coat.lightened(0.08), coat, coat.darkened(0.06)], metal if step >= 1 else (q.hide as Color).lightened(0.12))
	S.patch(b, S.torso, [Vector3(0.09, -34, 34), Vector3(0.045, -27, 27), Vector3(-0.01, -17, 17), Vector3(-0.06, -11, 11), Vector3(-0.12, -13, 13)], [q.vest], metal if step >= 1 else q.hide, 0.003, 0.006, 4)
	if step == 0:
		for k in 3:
			S.on(b, S.torso, [Vector2(-9, -0.03 - 0.03 * k), Vector2(9, -0.036 - 0.03 * k)], 0.008, "strap", [q.hide], null, 0.008, {"steps": 2})
		_hood(b, q, rank)
		_baldric(b, q)
		return
	for k in 3:
		var y := -0.028 - 0.03 * k
		S.on(b, S.torso, [Vector2(-9, y), Vector2(0, y - 0.004), Vector2(9, y)], 0.012, "spindle", [metal], null, 0.007, {"round": 0.35, "steps": 2})
	match rank:
		Regalia.STAR:
			_breast(b, q)
			_collar(b, q, 0.05, 0.062, 0.03)
			_nape(b, q, 0.15, 3, [q.leaf, [q.coat, q.coat]])
		Regalia.STAR + 1:
			_crystal_breast(b, q)
			_collar(b, q, 0.095, 0.085, 0.042, 40.0, 0.06)
			_nape(b, q, 0.12, 2, [[q.coat, q.coat], q.plate])
		Regalia.STAR + 2:
			_wing_breast(b, q)
			_collar(b, q, 0.055, 0.075, 0.034)
			_half_cape(b, q, 0.3, 0.2)
		Regalia.STAR + 3:
			_eclipse_breast(b, q)
			_collar(b, q, 0.105, 0.1, 0.055, 42.0, 0.07)
			_nape(b, q, 0.17, 3, [q.leaf, [q.coat, q.coat]])
		Regalia.DIVINE:
			_stole(b, q)
			_collar(b, q, 0.045, 0.055, 0.024)
			_nape(b, q, 0.12, 3, [[q.vest, q.vest]])
		Regalia.SET, Regalia.DRAGON:
			_gale_breast(b, q)
			_collar(b, q, 0.075, 0.075, 0.045, 38.0, 0.055)
			_scarf(b, q)
		Regalia.SKY:
			_cloud_breast(b, q)
			_collar(b, q, 0.05, 0.06, 0.03)
			_heaven_sash(b, q)
		Regalia.HEAVEN:
			_stag_breast(b, q)
			S.roll(b, Vector3(0, 0.092, -0.006), Vector2(0.1, 0.088), 0.036, [q.down[1], q.down[0], q.plume[0]], -0.2, 0.02, 20)
			_half_cape(b, q, 0.31, 0.21)
		Regalia.CHATUR:
			_garuda_breast(b, q)
		_:
			if step >= 2:
				_breast(b, q)
			else:
				_clasp(b, q)
			if step == 3:
				_collar(b, q, 0.045, 0.055, 0.026)
				_nape(b, q, 0.13, 3, [q.leaf])
			elif step == 2:
				_collar(b, q, 0.035, 0.045, 0.022)
				_nape(b, q, 0.11, 2, [q.leaf])
			else:
				_hood(b, q, rank)


static func _collar(b: Dictionary, q: Dictionary, tips: float, nape: float, flare: float, gap := 34.0, side := 0.04) -> void:
	S.collar(b, Vector3(0, 0.068, -0.006), Vector2(0.106, 0.092), gap, tips, nape, flare, [q.coat], q.metal, q.lining, {"side": minf(side, nape)})


## The forester's hood thrown back: a cowl round the neck, its point on the shoulder blades.
static func _hood(b: Dictionary, q: Dictionary, _rank: int) -> void:
	var cloth: Color = q.leaf[1] if q.step == 0 else q.coat
	S.roll(b, Vector3(0, 0.09, -0.004), Vector2(0.098, 0.09), 0.03, [cloth.lightened(0.18), cloth, cloth.darkened(0.3)], -0.25, 0.012)
	S.petal(b, Vector3(0, 0.1, -0.104), S.facing(180.0, 20.0), 0.15, 0.19, [cloth.lightened(0.1), cloth.darkened(0.12)], q.metal if q.step >= 1 else null, {"cut": "shield", "round": 0.22, "bend": -0.35})


## The quiver's strap across the breast, with its buckle.
static func _baldric(b: Dictionary, q: Dictionary) -> void:
	var hide: Color = q.hide
	S.on(b, S.torso, [Vector2(-42, 0.086), Vector2(-14, 0.036), Vector2(22, -0.03), Vector2(56, -0.1)], 0.026, "strap", [hide], hide.lightened(0.22), 0.01, {"band": 0.003, "round": 0.08})
	S.on(b, S.mantled, [Vector2(-140, 0.12), Vector2(-164, 0.06), Vector2(-190, 0.0), Vector2(-235, -0.06), Vector2(-300, -0.108)], 0.026, "strap", [hide], hide.lightened(0.22), 0.008, {"band": 0.003, "round": 0.08})
	S.stone(b, S.torso(Vector2(4, 0.004), 0.014), Basis(Vector3.BACK, 0.75), Vector3(0.03, 0.03, 0.007), q.metal, q.trim, "square")


## Leaves down the shoulder blades, clear of the wings between them.
static func _nape(b: Dictionary, q: Dictionary, long: float, n: int, rows: Array) -> void:
	for i in rows.size():
		for s: float in [-1.0, 1.0]:
			for k in n:
				var yaw := s * (163.0 - 27.0 * k - 9.0 * i)
				var root := 0.118 + 0.012 * i
				var end := root - 0.02 - long * (1.0 - 0.36 * i) * (1.0 - 0.1 * k)
				S.on(b, S.mantled, [Vector2(yaw, root), Vector2(yaw, lerpf(root, end, 0.5)), Vector2(yaw, end)], 0.088, "petal", rows[i], q.metal, 0.006 + 0.004 * i + 0.001 * k, {"round": 0.12})


## Two leaves of cape beside the wing roots, from the shoulders to the knees.
static func _half_cape(b: Dictionary, q: Dictionary, long: float, hem: float) -> void:
	for s: float in [-1.0, 1.0]:
		var from := 104.0 if s > 0.0 else 196.0
		S.coat(b, Vector3(0, 0.03, -0.012), Vector2(0.164, 0.128), Vector2(hem, hem * 0.95), long - 0.044, from, from + 60.0, [q.coat], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 2, "deep": 0.014, "n": 9, "bow": 0.9, "wide": 0.016})
		for row in 2:
			for k in 3:
				var yaw := s * (118.0 + 20.0 * k)
				var root := 0.08 + 0.036 * row
				S.on(b, S.mantled, [Vector2(yaw, root), Vector2(yaw, root - 0.05), Vector2(yaw, root - 0.12 + 0.024 * row)], 0.066, "feather", q.plume if row == 0 else q.down, q.trim if row == 0 else null, 0.007 + 0.005 * row, {"band": 0.004, "steps": 2})


## Lv.40-60: two leaves and a stone hold the coat.
static func _clasp(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 2:
			S.petal(b, S.torso(Vector2(s * 4, 0.042), 0.01), S.aim(Vector3(s, 0.35 - 0.75 * k, -0.24 * absf(s)), Vector3(s * 0.3, 0, 1)), 0.07 - 0.012 * k, 0.034, q.plate, q.trim, {"band": 0.003, "rows": 4})
	S.stone(b, S.torso(Vector2(0, 0.042), 0.012), Basis(Vector3.RIGHT, -0.12), Vector3(0.03, 0.036, 0.014), q.gem, q.metal, "oval")


## The breastplate of branches: two leaves of plate meeting under a stone, a golden bough
## growing over each.
static func _breast(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	for s: float in [-1.0, 1.0]:
		var low := [Vector2(5, -0.062), Vector2(24, -0.036), Vector2(46, 0.008), Vector2(60, 0.066)]
		var bough := [Vector2(4, -0.05), Vector2(22, -0.022), Vector2(40, 0.014), Vector2(52, 0.058)]
		S.on(b, S.torso, low if s > 0.0 else _flip(low), 0.078, "leaf", [q.band], metal, 0.006, {"band": 0.007, "round": 0.05})
		S.sprig(b, S.torso, bough if s > 0.0 else _flip(bough), 0.012, 5, 0.036, q.trim, q.plate, null, 0.013, {"hand": s, "first": 0.3})
	S.stone(b, S.torso(Vector2(0, -0.034), 0.012), Basis(Vector3.RIGHT, 0.04), Vector3(0.034, 0.046, 0.016), q.gem, metal, "drop")


## ★100: plates cut like crystal, laid like a bird's breast, and one long stone.
static func _crystal_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var line := [Vector2(3, -0.075 + 0.045 * k), Vector2(26, -0.05 + 0.044 * k), Vector2(56, 0.014 + 0.03 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.05, "blade", q.leaf if k % 2 == 0 else q.plate, q.metal if k % 2 == 0 else q.trim, 0.005 + 0.004 * k, {"band": 0.005, "round": 0.16})
	S.stone(b, S.torso(Vector2(0, -0.012), 0.018), Basis(Vector3.RIGHT, 0.02), Vector3(0.036, 0.082, 0.02), q.gem, q.trim, "leaf")


## ★150: the sky king's hawk, its wings spread over the breast.
static func _wing_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var line := [Vector2(4, -0.012 - 0.01 * k), Vector2(24 - 3 * k, 0.022 - 0.024 * k), Vector2(60 - 7 * k, 0.07 - 0.042 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.034, "feather", q.plate if k % 2 == 0 else [q.trim, q.trim], q.metal, 0.012 - 0.002 * k, {"band": 0.003})
	S.stone(b, S.torso(Vector2(0, -0.02), 0.014), Basis(Vector3.RIGHT, 0.02), Vector3(0.04, 0.056, 0.018), q.gem, q.metal, "drop")
	S.petal(b, S.torso(Vector2(0, 0.02), 0.014), S.aim(Vector3(0, 1, -0.1)), 0.045, 0.03, q.plate, q.trim, {"band": 0.003, "rows": 4})


## ★200: a sun swallowed by a dark stone, between two crescents of gold.
static func _eclipse_breast(b: Dictionary, q: Dictionary) -> void:
	var at := S.torso(Vector2(0, -0.004), 0.013)
	for s: float in [-1.0, 1.0]:
		var low := [Vector2(8, -0.075), Vector2(30, -0.05), Vector2(50, 0.0), Vector2(56, 0.07)]
		var high := [Vector2(14, -0.036), Vector2(30, -0.012), Vector2(40, 0.026), Vector2(42, 0.07)]
		S.on(b, S.torso, low if s > 0.0 else _flip(low), 0.05, "blade", [q.leaf[0], q.leaf[1]], q.metal, 0.006, {"band": 0.006})
		S.on(b, S.torso, high if s > 0.0 else _flip(high), 0.026, "blade", q.plate, null, 0.01, {"round": 0.3})
	for k in 12:
		var a := TAU * k / 12.0
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, at + d * 0.026, S.aim(d), 0.03 if k % 3 == 0 else 0.019, 0.014, [q.trim, q.metal], null, {"cut": "horn", "rows": 2, "round": 0.3})
	K.arc(b, at + Vector3(0, 0, 0.004), ID, 0.029, 0.012, 0.007, 0.0, 360.0, q.metal, 16)
	S.stone(b, at + Vector3(0, 0, 0.002), ID, Vector3(0.05, 0.05, 0.015), q.gem, null, "oval")


## The divine robe's stole: two bands of brocade from the collar to the belt and a medal.
static func _stole(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(40, 0.088), Vector2(27, 0.04), Vector2(19, -0.02), Vector2(17, -0.122)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.046, "strap", [q.vest], q.metal, 0.009, {"band": 0.005, "round": 0.03})
	for k in 8:
		var a := TAU * k / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, S.torso(Vector2(0, 0.0), 0.016) + d * 0.008, S.aim(d), 0.036, 0.022, [q.down[0], q.down[1]] if k % 2 == 0 else q.plate, null, {"cut": "petal", "rows": 3, "round": 0.25, "bend": 0.4})
	S.stone(b, S.torso(Vector2(0, 0.0), 0.024), ID, Vector3(0.026, 0.026, 0.012), q.gem, q.metal, "oval")


## ★250: the eye of the storm: scrolls of silver wind round a green stone.
static func _gale_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var line := [Vector2(-10, -0.03 + 0.012 * k), Vector2(8, -0.062 + 0.02 * k), Vector2(34, -0.05 + 0.034 * k), Vector2(58, 0.01 + 0.036 * k)]
			S.on(b, S.torso, line if s > 0.0 else _flip(line).map(func(v: Vector2) -> Vector2: return Vector2(v.x, v.y + 0.012)), 0.036 - 0.004 * k, "blade", [q.plate, q.leaf, q.plate][k], q.trim if k != 1 else q.metal, 0.006 + 0.004 * k, {"band": 0.003, "round": 0.2})
	S.stone(b, S.torso(Vector2(0, -0.022), 0.02), Basis(Vector3.RIGHT, 0.02), Vector3(0.048, 0.048, 0.02), q.gem, q.trim, "oval")


## The storm's scarf: round the neck, its two tails flying behind the left shoulder.
static func _scarf(b: Dictionary, q: Dictionary) -> void:
	var cloth: Color = q.vest
	S.roll(b, Vector3(0, 0.082, -0.004), Vector2(0.104, 0.092), 0.022, [cloth.lightened(0.1), cloth, cloth.darkened(0.25)], 0.2, 0.012, 14, 5)
	for k in 2:
		S.sash(b, [Vector3(0.07, 0.08, -0.085), Vector3(0.15, 0.1 - 0.03 * k, -0.15), Vector3(0.23, 0.06 - 0.05 * k, -0.19), Vector3(0.3 - 0.03 * k, 0.1 - 0.1 * k, -0.25), Vector3(0.4 - 0.06 * k, 0.05 - 0.12 * k, -0.29)], Vector3(0.15, 0.55, -0.8), 0.05, 0.085, [cloth, q.leaf[1]], q.metal, null, 3)


## ★350: lapels of cloud, a wind-drop hanging between them.
static func _cloud_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(6, -0.07), Vector2(24, -0.04), Vector2(44, 0.01), Vector2(54, 0.07)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.07, "leaf", [q.leaf[1], q.leaf[2]], q.metal, 0.006, {"band": 0.005, "round": 0.06})
		for k in 2:
			S.cloud(b, S.torso(Vector2(s * (21.0 + 20.0 * k), -0.028 + 0.046 * k), 0.008), S.facing(s * (21.0 + 20.0 * k)), 0.031 - 0.004 * k, [Color("dcf0ff"), Color.WHITE], q.metal, s, 0.0, 10)
	S.stone(b, S.torso(Vector2(0, -0.03), 0.014), Basis(Vector3.RIGHT, 0.02), Vector3(0.036, 0.056, 0.02), q.gem, q.trim, "drop")


## The heavenly sash: a loop of light cloth floating behind the shoulders, its ends flying.
static func _heaven_sash(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		S.sash(b, [Vector3(0, 0.235, -0.215), Vector3(s * 0.13, 0.2, -0.2), Vector3(s * 0.235, 0.09, -0.15), Vector3(s * 0.25, -0.03, -0.13), Vector3(s * 0.225, -0.14, -0.17), Vector3(s * 0.27, -0.25, -0.2), Vector3(s * 0.33, -0.31, -0.16)],
			[Vector3(0, 0.3, -1), Vector3(s * 0.3, 0.5, -0.8), Vector3(s, 0.2, -0.4), Vector3(s, 0, 0.1), Vector3(s, 0.1, -0.3), Vector3(s * 0.8, 0.5, 0.2), Vector3(s * 0.5, 0.8, 0.2)], 0.05, 0.07, [q.vest, (q.vest as Color).lerp(q.coat, 0.7), q.coat], q.trim, null, 3)


## ★500: two antlers of white gold cradle a stone of jade.
static func _stag_breast(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var low := [Vector2(4, -0.085), Vector2(26, -0.06), Vector2(48, -0.012), Vector2(60, 0.05)]
		S.on(b, S.torso, low if s > 0.0 else _flip(low), 0.07, "leaf", [q.band], q.metal, 0.006, {"band": 0.006, "round": 0.05})
		var bough := [Vector2(5, -0.058), Vector2(24, -0.044), Vector2(38, -0.006), Vector2(40, 0.05)]
		S.on(b, S.torso, bough if s > 0.0 else _flip(bough), 0.016, "horn", [q.metal, q.trim], null, 0.014, {"round": 0.45})
		for t in [[Vector2(18, -0.05), Vector2(19, -0.018), Vector2(16, 0.012)], [Vector2(33, -0.026), Vector2(28, 0.006), Vector2(27, 0.036)], [Vector2(36, -0.014), Vector2(49, 0.004), Vector2(54, 0.032)]]:
			S.on(b, S.torso, t if s > 0.0 else _flip(t), 0.012, "horn", [q.metal, q.trim], null, 0.015, {"round": 0.45, "steps": 2})
	S.stone(b, S.torso(Vector2(0, -0.026), 0.016), Basis(Vector3.RIGHT, 0.02), Vector3(0.042, 0.06, 0.02), q.gem, q.metal, "drop")


## The Chatur's collar of a god: three tiers of gold and green leaves, a great pendant and
## the crossed jewelled chains.
static func _garuda_breast(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(62, 0.07), Vector2(38, 0.02), Vector2(16, -0.034), Vector2(0, -0.066)]
		S.on(b, S.torso, line if s > 0.0 else _flip(line), 0.026, "strap", [q.band], metal, 0.008, {"band": 0.005, "round": 0.12})
		var back := [Vector2(118, 0.07), Vector2(140, 0.02), Vector2(162, -0.034), Vector2(180, -0.066)]
		S.on(b, S.mantled, back if s > 0.0 else _flip(back), 0.026, "strap", [q.band], metal, 0.006, {"band": 0.005, "round": 0.12, "steps": 2})
	for row in 2:
		var n := 11 if row == 0 else 9
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * (300.0 / n)
			var front := 0.5 + 0.5 * cos(deg_to_rad(yaw))
			if absf(yaw) > 58.0:  # over the mantle's shoulders
				var root := 0.122 + 0.012 * row
				var end := root - 0.02 - (0.1 if row == 0 else 0.066)
				S.on(b, S.mantled, [Vector2(yaw, root), Vector2(yaw, lerpf(root, end, 0.5)), Vector2(yaw, end)], 0.072 if row == 0 else 0.058, "ogee", q.leaf if row == 0 else [Color(q.vest), Color(q.vest)], metal, 0.006 + 0.005 * row, {"band": 0.006, "round": 0.12, "steps": 2})
				continue
			S.petal(b, S.round_at(yaw, Vector2(0.112 + 0.006 * row, 0.1 + 0.006 * row), 0.082 + 0.012 * row), S.facing(yaw, 30.0 + 14.0 * row), (0.07 + 0.026 * front) * (1.0 if row == 0 else 0.62), 0.056 if row == 0 else 0.046, q.leaf if row == 0 else [Color(q.vest), Color(q.vest)], metal, {"cut": "ogee", "bend": -0.3, "band": 0.006, "rows": 4})
	Cuts.band(b, Vector3(0, 0.088, -0.006), ID, Vector2(0.092, 0.08), [Vector2(-0.004, 0.026), Vector2(0.008, 0.016), Vector2(0.018, 0.0), Vector2(0.026, -0.006)], [q.trim, metal, metal, metal.darkened(0.2)], -180, 180, 18)
	S.stone(b, S.torso(Vector2(0, -0.058), 0.02), Basis(Vector3.RIGHT, 0.02), Vector3(0.05, 0.05, 0.022), q.gem, q.trim, "square")


# --- Shoulders --------------------------------------------------------------------------

## Rows of leaves over the shoulder joint, the lowest row first. A row: [count, degrees
## between them, lean from hanging, bend, length, width, fill, rim, height of its roots, how
## far out they stand, cut].
static func _leaves(b: Dictionary, at: Vector3, side: float, rows: Array) -> void:
	for row: Array in rows:
		for k in int(row[0]):
			var off: float = k - (int(row[0]) - 1) * 0.5
			var yaw: float = side * 90.0 + off * float(row[1])
			var long: float = float(row[4]) * (1.0 - 0.07 * absf(off))
			S.petal(b, at + S.round_at(yaw, Vector2(row[9], row[9]), row[8]), S.facing(yaw, row[2]), long, row[5], row[6], row[7], {"bend": row[3], "cut": row[10] if row.size() > 10 else "petal", "round": 0.2, "rows": 5})


## A stone on the crown of a shoulder.
static func _boss(b: Dictionary, at: Vector3, side: float, q: Dictionary, size := 1.0, shape := "drop") -> void:
	S.stone(b, at + Vector3(side * 0.034, 0.078, 0.014) * Vector3(1, size, 1), S.facing(side * 50.0, -50.0), Vector3(0.036, 0.046, 0.016) * size, q.gem, q.metal, shape)


static func _pauldron(b: Dictionary, q: Dictionary, rank: int, side: float) -> void:
	var metal: Color = q.metal
	var trim: Color = q.trim
	var step: int = q.step
	var grand := side > 0.0
	var at := Vector3(side * -0.012, 0.0, 0)
	match rank:
		Regalia.STAR:
			# The bow arm under a mantle of three rows of leaves; a single cap opposite.
			if grand:
				_leaves(b, at, side, [[5, 35.0, 46.0, -0.45, 0.172, 0.1, q.leaf, metal, 0.03, 0.036], [4, 39.0, 68.0, -0.8, 0.148, 0.1, [q.coat, q.coat], metal, 0.052, 0.026], [3, 46.0, 88.0, -1.1, 0.115, 0.09, q.plate, trim, 0.07, 0.012]])
				_boss(b, at, side, q, 1.15)
			else:
				_leaves(b, at, side, [[4, 38.0, 58.0, -0.8, 0.125, 0.09, q.leaf, metal, 0.04, 0.026], [2, 60.0, 84.0, -1.1, 0.1, 0.095, q.plate, trim, 0.062, 0.004]])
		Regalia.STAR + 1:
			# Crystal: long cut plates falling, shards standing up behind them.
			_leaves(b, at, side, [[4, 38.0, 44.0, -0.3, 0.165, 0.08, q.leaf, metal, 0.03, 0.036, "blade"], [3, 44.0, 72.0, -0.75, 0.14, 0.086, [q.coat, q.coat], metal, 0.054, 0.024, "ogee"], [2, 62.0, 92.0, -1.0, 0.1, 0.086, q.plate, trim, 0.07, 0.006, "ogee"]])
			for k in 3:
				var dir := Vector3(side * (0.5 + 0.24 * k), 1.0 - 0.24 * k, -0.18 - 0.1 * k)
				S.petal(b, at + Vector3(side * (0.03 + 0.024 * k), 0.05 - 0.008 * k, -0.016), S.aim(dir, Vector3(side * 0.4, 0.2, 1)), 0.15 - 0.022 * k + (0.02 if grand else 0.0), 0.05, [q.leaf[0], q.leaf[1], q.leaf[2]], trim, {"cut": "blade", "round": 0.32, "band": 0.004, "rows": 5})
			_boss(b, at, side, q, 1.15, "leaf")
		Regalia.STAR + 2:
			# The hawk's wing folded on the shoulder.
			_leaves(b, at, side, [[5, 34.0, 38.0, -0.25, 0.16, 0.066, q.plume, trim, 0.026, 0.04, "feather"], [4, 38.0, 60.0, -0.6, 0.125, 0.07, q.down, metal, 0.046, 0.03, "feather"]])
			for k in 5:
				var u := k / 4.0
				var dir := Vector3(side * lerpf(0.42, 1.05, u), lerpf(1.0, 0.02, u), lerpf(-0.34, -0.5, u))
				S.petal(b, at + Vector3(side * (0.022 + 0.052 * u), 0.066 - 0.026 * u, -0.012), S.aim(dir, Vector3(side * 0.3, 0.25, 1)), lerpf(0.2, 0.13, u), 0.058, q.plume, trim, {"cut": "feather", "sway": side * -0.02, "band": 0.004})
			S.bough(b, [at + Vector3(side * 0.0, 0.05, 0.03), at + Vector3(side * 0.03, 0.09, 0.03), at + Vector3(side * 0.075, 0.075, 0.02), at + Vector3(side * 0.115, 0.03, 0.0)], 0.02, [metal, trim])
			_leaves(b, at, side, [[3, 42.0, 86.0, -1.1, 0.082, 0.066, q.plate, trim, 0.06, 0.01]])
			_boss(b, at, side, q)
		Regalia.STAR + 3:
			# A crescent of gold rising over dark leaves.
			_leaves(b, at, side, [[5, 35.0, 42.0, -0.35, 0.172, 0.094, q.leaf, metal, 0.028, 0.038, "ogee"], [4, 40.0, 68.0, -0.8, 0.145, 0.096, [q.coat, q.coat], metal, 0.052, 0.026, "ogee"], [2, 64.0, 92.0, -1.1, 0.105, 0.09, q.plate, trim, 0.07, 0.006, "ogee"]])
			var turn := S.facing(side * 28.0, 0.0)
			K.arc(b, at + Vector3(side * 0.06, 0.092, -0.012), turn, 0.088 if grand else 0.076, 0.058, 0.018, 200.0 - side * 40.0, 460.0 - side * 40.0, metal, 16, true)
			S.stone(b, at + Vector3(side * 0.06, 0.088, -0.004), turn, Vector3(0.056, 0.056, 0.022), q.gem, trim, "oval")
		Regalia.DIVINE:
			# A priest-king's sleeve: a bell of ivory under two leaves of gold.
			var arm := S.aim(Vector3(side * 0.5, -1.0, 0), Vector3(0, 0, 1))
			S.coat(b, at + Vector3(side * 0.012, 0.03, 0), Vector2(0.056, 0.056), Vector2(0.108, 0.104), 0.15, -180.0, 180.0, [q.coat], {"rim": metal, "band": q.band, "lining": q.lining, "folds": 6, "deep": 0.008, "n": 18, "basis": arm, "bow": 0.7, "rows": 3, "wide": 0.016})
			_leaves(b, at, side, [[3, 48.0, 50.0, -0.5, 0.122, 0.092, q.leaf, metal, 0.046, 0.034], [2, 60.0, 68.0, -0.85, 0.094, 0.086, q.plate, trim, 0.066, 0.018]])
			_boss(b, at, side, q)
		Regalia.SET, Regalia.DRAGON:
			# Blades of silver wind that sweep up and back.
			_leaves(b, at, side, [[4, 40.0, 50.0, -0.4, 0.155, 0.094, q.leaf, metal, 0.034, 0.034, "ogee"], [3, 44.0, 76.0, -0.95, 0.125, 0.092, [q.coat, q.coat], metal, 0.056, 0.022, "ogee"]])
			for k in 3:
				var root := at + Vector3(side * 0.0, 0.05 + 0.014 * k, 0.05 - 0.03 * k)
				var long: float = (0.27 if grand else 0.23) * [0.92, 1.0, 0.8][k]
				var path := Tailor.curve([root, root + Vector3(side * 0.34, 0.16, 0.06) * long, root + Vector3(side * 0.62, 0.34 + 0.1 * k, -0.2) * long, root + Vector3(side * 0.7, 0.66 + 0.16 * k, -0.62) * long], 4)
				S.lay(b, path, Vector3(side * 0.55, 0.45, 0.7), 0.086 - 0.008 * k, "ogee", q.plate if k % 2 == 0 else [q.leaf[1], q.leaf[2]], trim if k % 2 == 0 else metal, {"band": 0.006, "round": 0.2})
			_boss(b, at + Vector3(side * 0.012, 0.018, 0.02), side, q, 1.1, "oval")
		Regalia.SKY:
			# Rolling cloud over drops of crystal.
			_leaves(b, at, side, [[5, 34.0, 36.0, -0.25, 0.165, 0.062, q.leaf, trim, 0.026, 0.038, "blade"], [4, 38.0, 62.0, -0.7, 0.13, 0.092, [q.leaf[2], q.leaf[2]], metal, 0.05, 0.026, "shield"]])
			for k in 3:
				var place: Vector3 = [Vector3(0.032, 0.1, -0.026), Vector3(0.112, 0.056, -0.016), Vector3(0.068, 0.07, 0.03)][k]
				var size: float = [0.054, 0.052, 0.06][k] * (1.1 if grand else 1.0)
				S.cloud(b, at + Vector3(side * place.x, place.y, place.z), S.facing(side * (30.0 + 12.0 * k), -10.0), size, [Color("dcf0ff"), Color.WHITE], metal, side, PI * (0.5 - 0.5 * side) + side * 0.5)
			S.stone(b, at + Vector3(side * 0.082, 0.072, 0.058), S.facing(side * 48.0, -10.0), Vector3(0.024, 0.024, 0.014), q.gem, trim, "oval")
		Regalia.HEAVEN:
			# White fur over long leaves of pearl, jade under them.
			_leaves(b, at, side, [[5, 35.0, 36.0, -0.2, 0.19, 0.078, [q.vest, q.lining], metal, 0.024, 0.038, "tail"], [4, 39.0, 56.0, -0.55, 0.16, 0.098, q.leaf, metal, 0.044, 0.03, "ogee"], [3, 46.0, 80.0, -1.0, 0.125, 0.092, q.leaf, metal, 0.064, 0.016, "ogee"]])
			for k in 2:
				S.bough(b, [at + Vector3(side * 0.035, 0.07, -0.01 - 0.02 * k), at + Vector3(side * (0.085 + 0.03 * k), 0.125 - 0.02 * k, -0.03 - 0.02 * k), at + Vector3(side * (0.105 + 0.055 * k), 0.2 - 0.05 * k, -0.045 - 0.02 * k)], 0.014, [metal, trim], [[0.45, Vector3(side * 0.8, 0.7, 0.2), 0.05], [0.7, Vector3(side * -0.1, 1, 0.2), 0.036]])
			_boss(b, at, side, q, 1.2)
		Regalia.CHATUR:
			# Garuda's own wing, tier over tier, and flames of gold.
			_leaves(b, at, side, [[5, 35.0, 34.0, -0.15, 0.19, 0.074, q.plume, metal, 0.022, 0.04, "feather"], [4, 39.0, 54.0, -0.5, 0.16, 0.09, [q.vest, q.vest], metal, 0.042, 0.03, "ogee"], [3, 46.0, 78.0, -0.95, 0.13, 0.092, q.plate, trim, 0.062, 0.016, "ogee"]])
			for k in 3:
				var u := k / 2.0
				var dir := Vector3(side * lerpf(0.5, 1.15, u), lerpf(1.0, 0.24, u), lerpf(-0.42, -0.5, u))
				S.petal(b, at + Vector3(side * (0.028 + 0.05 * u), 0.07 - 0.024 * u, -0.014), S.aim(dir, Vector3(side * 0.3, 0.2, 1)), lerpf(0.22, 0.17, u), 0.098, q.leaf if k != 1 else q.plate, metal if k != 1 else trim, {"cut": "ogee", "sway": side * -0.055, "band": 0.008, "vein": trim if k != 1 else null, "rib": 0.12})
			_boss(b, at, side, q, 1.35)
		_:
			match step:
				0:
					var hide: Color = q.hide
					var edge := hide.lightened(0.3)
					if grand:
						_leaves(b, at, side, [[3, 46.0, 56.0, -0.75, 0.11, 0.09, [q.leaf[1], q.leaf[1]] if rank > Regalia.PLAIN else [hide, hide], edge, 0.04, 0.024], [2, 60.0, 84.0, -1.1, 0.085, 0.088, [hide.lightened(0.08), hide], q.metal if rank >= Regalia.PLAIN + 2 else edge, 0.058, 0.004]])
					else:
						_leaves(b, at, side, [[2, 60.0, 74.0, -1.05, 0.095, 0.092, [hide.lightened(0.08), hide], edge, 0.052, 0.006]])
				1:
					if grand:
						_leaves(b, at, side, [[4, 38.0, 48.0, -0.5, 0.145, 0.092, q.leaf, metal, 0.03, 0.032], [3, 46.0, 74.0, -0.95, 0.115, 0.088, [q.coat, q.coat], metal, 0.054, 0.018]])
						_boss(b, at, side, q, 0.95)
					else:
						_leaves(b, at, side, [[3, 46.0, 66.0, -0.95, 0.108, 0.086, [q.coat, q.coat], metal, 0.05, 0.018]])
				_:
					_leaves(b, at, side, [[4, 39.0, 48.0, -0.5, 0.15, 0.095, q.leaf, metal, 0.03, 0.034], [3, 46.0, 74.0, -0.9, 0.125, 0.094, [q.coat, q.coat], metal, 0.054, 0.02], [2, 60.0, 92.0, -1.15, 0.088, 0.084, q.plate, trim, 0.068, 0.004]] if grand or step == 3 else [[4, 39.0, 58.0, -0.75, 0.125, 0.09, q.leaf, metal, 0.04, 0.026], [2, 60.0, 84.0, -1.1, 0.096, 0.09, q.plate, trim, 0.062, 0.004]])
					_boss(b, at, side, q)


# --- Waist ------------------------------------------------------------------------------

const HIP := Vector2(0.142, 0.13)


static func _belt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var metal: Color = q.metal
	var step: int = q.step
	var hide: Color = q.hide
	var edge: Color = metal if step >= 1 else hide.lightened(0.25)
	Cuts.band(b, Vector3(0, 0.088, -0.005), ID, Vector2(0.138, 0.125), [Vector2(0.0, 0.028), Vector2(0.008, 0.024), Vector2(0.008, 0.017), Vector2(0.006, 0.017), Vector2(0.009, 0.0), Vector2(0.006, -0.017), Vector2(0.008, -0.017), Vector2(0.008, -0.024), Vector2(0.0, -0.028)], [edge, edge, edge.darkened(0.1), hide, hide.lightened(0.12), hide.darkened(0.1), edge, edge, edge.darkened(0.2)])
	# A waistcoat under the coat, up to the ribs: when he draws or bends, the coat slides off it.
	var under := Vector3(0.008, 0.222, -0.006)
	Cuts.band(b, under, ID, Vector2(0.107, 0.096), [Vector2(-0.004, 0.003), Vector2(0.004, 0.0), Vector2(0.002, -0.008)], [edge.lightened(0.12), edge, edge.darkened(0.12)], -180.0, 180.0, 14)
	S.coat(b, under - Vector3(0, 0.008, 0), Vector2(0.108, 0.097), Vector2(0.131, 0.119), 0.13, -180.0, 180.0, [q.band], {"n": 14, "rows": 1, "bow": 1.0})
	match rank:
		Regalia.STAR: _dawn_skirt(b, q)
		Regalia.STAR + 1: _swallow_skirt(b, q)
		Regalia.STAR + 2: _feather_skirt(b, q)
		Regalia.STAR + 3: _eclipse_skirt(b, q)
		Regalia.DIVINE: _robe_skirt(b, q)
		Regalia.SET, Regalia.DRAGON: _gale_skirt(b, q)
		Regalia.SKY: _cloud_skirt(b, q)
		Regalia.HEAVEN: _stag_skirt(b, q)
		Regalia.CHATUR: _garuda_skirt(b, q)
		_: _plain_skirt(b, q, rank)
	_buckle(b, q, rank)
	_quiver(b, q, rank)


## The tunic's hem showing under a coat.
static func _under(b: Dictionary, q: Dictionary, long := 0.11, wide := 0.16) -> void:
	var c: Color = q.vest
	S.coat(b, Vector3(0, 0.07, -0.005), Vector2(0.132, 0.12), Vector2(wide, wide * 0.94), long, -180.0, 180.0, [c, c.darkened(0.12)], {"rim": q.metal if q.step >= 1 else null, "pipe": 0.005, "folds": 9, "deep": 0.006, "n": 27, "rows": 2})


## A ring of leaves over the hips from [param from] degrees back to [param to], both sides.
static func _peplum(b: Dictionary, from: float, to: float, n: int, long: float, wide: float, fill: Array, rim: Variant, o := {}) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var yaw := s * lerpf(from, to, float(k) / maxi(n - 1, 1))
			var opts := {"bend": -0.42, "cut": "petal", "rows": 5}
			opts.merge(o, true)
			S.petal(b, S.round_at(yaw, HIP + Vector2.ONE * float(o.get("out", 0.002)), float(o.get("y", 0.08))), S.facing(yaw, float(o.get("lean", 34.0))), long * (1.0 + float(o.get("longer", 0.0)) * k / maxi(n - 1, 1)), wide, fill, rim, opts)


static func _tassets(b: Dictionary, q: Dictionary, long: float, wide: float, fill: Array, cut := "shield", yaw := 20.0) -> void:
	for s: float in [-1.0, 1.0]:
		S.petal(b, S.round_at(s * yaw, HIP, 0.074), S.facing(s * yaw, 14.0), long, wide, fill, q.metal, {"bend": -0.1, "cut": cut})


static func _plain_skirt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	_under(b, q, 0.1)
	if step == 0:
		# A jerkin of leaves cut from hide and wool.
		var rim: Color = (q.hide as Color).lightened(0.25)
		_peplum(b, 34.0, 162.0, 4, 0.15, 0.115, [q.coat, (q.coat as Color).darkened(0.12)], rim, {"lean": 22.0, "bend": -0.25, "cut": "ogee"})
		if rank > Regalia.PLAIN:
			_peplum(b, 56.0, 140.0, 3, 0.085, 0.085, [q.leaf[1], q.leaf[1]], rim, {"lean": 34.0, "out": 0.008})
		return
	var long: float = [0.0, 0.175, 0.205, 0.235][step]
	var cut := func(x: float) -> float: return 0.86 + 0.14 * absf(cos(PI * 2.5 * x))
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.21, 0.2) + Vector2.ONE * 0.012 * step, long, 34.0, 326.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": metal, "band": q.band if step >= 2 else null, "lining": q.lining, "folds": 5, "deep": 0.012, "n": 20, "cut": cut})
	if step >= 2:
		_peplum(b, 54.0, 128.0, 3, 0.12, 0.1, q.leaf, metal)
	else:
		_peplum(b, 60.0, 120.0, 2, 0.105, 0.105, q.leaf, metal)
	_tassets(b, q, 0.1, 0.068, [q.coat])


## ★50: a coat whose hem is cut in leaves, a peplum of green ones over it.
static func _dawn_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.238, 0.228), 0.24, 34.0, 326.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 5, "deep": 0.013, "n": 20, "cut": func(x: float) -> float: return 0.84 + 0.16 * absf(cos(PI * 2.5 * x))})
	_peplum(b, 50.0, 134.0, 3, 0.14, 0.12, q.leaf, q.metal)
	_tassets(b, q, 0.11, 0.074, [q.coat])


## ★100: a short jacket in front, two long swallow's tails behind, plates of crystal.
static func _swallow_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, 0.1)
	for s: float in [-1.0, 1.0]:
		var from := 92.0 if s > 0.0 else 182.0
		S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.225, 0.235), 0.31, from, from + 86.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 2, "deep": 0.014, "n": 10, "bow": 0.85,
			"cut": func(x: float) -> float: return lerpf(0.42, 1.0, pow(0.5 + 0.5 * x * s, 0.8)) if absf(x) < 0.999 or x * s < 0.0 else 0.97})
	_peplum(b, 46.0, 126.0, 3, 0.18, 0.1, q.leaf, q.metal, {"cut": "blade", "lean": 26.0, "bend": -0.25, "longer": 0.12, "round": 0.26})
	_peplum(b, 66.0, 106.0, 2, 0.1, 0.08, q.plate, q.trim, {"cut": "ogee", "lean": 40.0, "out": 0.01})
	_tassets(b, q, 0.12, 0.064, [q.coat], "blade")


## ★150: brocade to the knee under rows of white feathers, an eagle's tail behind.
static func _feather_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.225, 0.215), 0.2, 32.0, 328.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal, "lining": q.lining, "folds": 6, "deep": 0.012, "n": 22})
	_peplum(b, 46.0, 170.0, 5, 0.14, 0.074, q.plume, q.trim, {"cut": "feather", "lean": 32.0, "longer": 0.75, "bend": -0.3, "band": 0.004})
	_peplum(b, 58.0, 150.0, 4, 0.085, 0.066, q.down, q.metal, {"cut": "feather", "lean": 44.0, "out": 0.01, "band": 0.004, "rows": 4})
	_tassets(b, q, 0.14, 0.06, [q.coat], "tail", 15.0)


## ★200: the long coat of the eclipse, open to its burning lining, a second one over it.
static func _eclipse_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, 0.12)
	S.coat(b, Vector3(0, 0.07, -0.005), HIP - Vector2(0.004, 0.004), Vector2(0.262, 0.256), 0.292, 38.0, 322.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 6, "deep": 0.015, "n": 24, "wide": 0.026, "bow": 0.85, "cut": func(x: float) -> float: return 0.9 + 0.1 * absf(cos(PI * 3.0 * x))})
	for s: float in [-1.0, 1.0]:
		var from := 58.0 if s > 0.0 else 212.0
		S.coat(b, Vector3(0, 0.082, -0.005), HIP + Vector2(0.004, 0.004), Vector2(0.215, 0.205), 0.17, from, from + 90.0, [q.leaf[0], q.leaf[1]], {"rim": q.metal, "folds": 3, "deep": 0.009, "n": 12, "cut": func(x: float) -> float: return 0.62 + 0.38 * absf(cos(PI * 1.5 * x))})
	_tassets(b, q, 0.17, 0.076, [q.leaf[0], q.leaf[1]], "ogee", 17.0)


## The divine robe: ivory to the ankles, a stole of green brocade before it.
static func _robe_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, 0.14)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.25, 0.242), 0.292, 26.0, 334.0, [q.coat, q.coat, (q.coat as Color).darkened(0.08)], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 8, "deep": 0.012, "n": 28, "wide": 0.024, "bow": 0.9})
	_peplum(b, 60.0, 150.0, 3, 0.13, 0.125, [q.vest, q.vest], q.metal, {"cut": "shield"})
	for s: float in [-1.0, 1.0]:
		S.petal(b, S.round_at(s * 13.0, HIP, 0.08), S.facing(s * 13.0, 13.0), 0.2, 0.056, [q.vest], q.metal, {"cut": "strap", "bend": -0.12, "round": 0.04})


## ★250: the storm takes the coat: every leaf of it lifts to one side.
static func _gale_skirt(b: Dictionary, q: Dictionary) -> void:
	_under(b, q, 0.11)
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.235, 0.23), 0.27, 34.0, 326.0, [q.coat, q.coat, (q.coat as Color).darkened(0.1)], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 5, "deep": 0.022, "n": 24, "wind": Vector3(0.075, 0.03, -0.05), "cut": func(x: float) -> float: return 0.78 + 0.22 * absf(cos(PI * 2.5 * x)) - 0.08 * x})
	for k in 7:
		var yaw := lerpf(52.0, 308.0, k / 6.0)
		var left := clampf(1.0 - k / 6.0, 0.0, 1.0)
		S.petal(b, S.round_at(yaw, HIP + Vector2(0.004, 0.004), 0.082), S.facing(yaw, 24.0 + 16.0 * left, 10.0), 0.15 + 0.06 * left, 0.1, q.leaf, q.metal, {"cut": "ogee", "bend": 0.1 + 0.55 * left, "sway": 0.05 * (1.0 if yaw < 180.0 else -1.0) * (0.4 + left), "rows": 7})
	_tassets(b, q, 0.12, 0.066, [q.coat], "ogee")


## ★350: three tiers of petals the colour of the sky at noon, scalloped like cloud.
static func _cloud_skirt(b: Dictionary, q: Dictionary) -> void:
	S.coat(b, Vector3(0, 0.06, -0.005), Vector2(0.136, 0.124), Vector2(0.245, 0.238), 0.27, 30.0, 330.0, [q.vest, q.vest, (q.vest as Color).darkened(0.12)], {"rim": q.trim, "band": q.band, "lining": q.coat, "folds": 6, "deep": 0.013, "n": 30, "cut": func(x: float) -> float: return 0.9 + 0.1 * absf(sin(PI * 3.0 * (x + 1.0)))})
	S.coat(b, Vector3(0, 0.074, -0.005), HIP, Vector2(0.226, 0.218), 0.185, 36.0, 324.0, [q.coat], {"rim": q.metal, "folds": 6, "deep": 0.012, "n": 36, "cut": func(x: float) -> float: return 0.82 + 0.18 * absf(sin(PI * 3.0 * (x + 1.0)))})
	_under(b, q, 0.1)
	_peplum(b, 48.0, 150.0, 4, 0.11, 0.1, [q.leaf[1], q.leaf[2]], q.metal, {"cut": "shield", "lean": 40.0})
	_tassets(b, q, 0.15, 0.06, [q.coat], "tail", 15.0)


## ★500: pearl to the heels, open over jade, with long white leaves and a hem of gold.
static func _stag_skirt(b: Dictionary, q: Dictionary) -> void:
	S.coat(b, Vector3(0, 0.06, -0.005), Vector2(0.136, 0.124), Vector2(0.2, 0.19), 0.2, -180.0, 180.0, [q.vest, q.lining], {"rim": q.metal, "folds": 9, "deep": 0.008, "n": 27, "rows": 3})
	S.coat(b, Vector3(0, 0.074, -0.005), HIP, Vector2(0.268, 0.262), 0.3, 42.0, 318.0, [q.coat], {"rim": q.metal, "band": q.band, "lining": q.lining, "folds": 7, "deep": 0.014, "n": 28, "wide": 0.028, "bow": 0.85, "cut": func(x: float) -> float: return 0.9 + 0.1 * absf(cos(PI * 3.5 * x))})
	_peplum(b, 46.0, 162.0, 4, 0.18, 0.1, q.leaf, q.metal, {"cut": "ogee", "lean": 30.0, "longer": 0.15, "vein": q.metal, "rib": 0.08})
	S.petal(b, S.round_at(0.0, HIP, 0.08), S.facing(0.0, 9.0), 0.21, 0.074, [q.band], q.metal, {"cut": "tail", "bend": -0.05, "round": 0.1})
	_tassets(b, q, 0.13, 0.06, q.leaf, "ogee", 24.0)


## The Chatur: a god's front cloth between curling hip-flames, Garuda's tail behind.
static func _garuda_skirt(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	S.coat(b, Vector3(0, 0.07, -0.005), HIP - Vector2(0.004, 0.004), Vector2(0.2, 0.19), 0.17, -180.0, 180.0, [q.vest, q.vest], {"rim": metal, "folds": 12, "deep": 0.007, "n": 36, "rows": 2, "pipe": 0.009})
	S.coat(b, Vector3(0, 0.078, -0.005), HIP, Vector2(0.25, 0.25), 0.25, 62.0, 298.0, [q.coat], {"rim": metal, "band": q.band, "lining": q.lining, "folds": 5, "deep": 0.012, "n": 20, "wide": 0.024, "cut": func(x: float) -> float: return 0.86 + 0.14 * absf(cos(PI * 2.5 * x))})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (178.0 - 24.0 * k)
			S.petal(b, S.round_at(yaw, HIP + Vector2(0.01, 0.01), 0.082), S.facing(yaw, 26.0), 0.34 - 0.045 * k, 0.1, q.plume, metal, {"cut": "tail", "bend": 0.12, "vein": q.vest, "rib": 0.16, "rows": 8})
		for k in 3:
			var yaw := s * (34.0 + 27.0 * k)
			S.petal(b, S.round_at(yaw, HIP + Vector2(0.008, 0.008), 0.086), S.facing(yaw, 28.0), 0.19 - 0.012 * k, 0.09, q.plate if k == 1 else q.leaf, q.trim if k == 1 else metal, {"cut": "ogee", "bend": 0.25, "sway": s * 0.05, "vein": q.trim, "rib": 0.1})
	S.petal(b, S.round_at(0.0, HIP + Vector2(0.006, 0.006), 0.084), S.facing(0.0, 9.0), 0.27, 0.094, [q.coat], metal, {"cut": "tail", "bend": -0.06, "round": 0.1, "band": 0.012, "rows": 8})
	S.petal(b, S.round_at(0.0, HIP + Vector2(0.016, 0.016), 0.084), S.facing(0.0, 11.0), 0.13, 0.066, q.plate, q.trim, {"cut": "ogee", "bend": -0.1})


static func _buckle(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var at := Vector3(0, 0.088, 0.131)
	if step == 0:
		S.stone(b, at, ID, Vector3(0.04, 0.038, 0.01), q.metal, q.trim, "square")
		return
	if step >= 2:
		for s: float in [-1.0, 1.0]:
			for k in 2:
				S.petal(b, at + Vector3(s * 0.016, 0, 0), S.aim(Vector3(s, 0.36 - 0.72 * k, -0.24), Vector3(s * 0.3, 0, 1)), 0.07 + 0.002 * step, 0.032, q.plate, q.trim, {"band": 0.003, "rows": 4})
	S.stone(b, at + Vector3(0, 0, 0.004), ID, Vector3(0.042, 0.04, 0.016) * (1.0 + 0.022 * step), q.gem, q.metal, "oval" if rank != Regalia.STAR + 1 else "square")


## The quiver behind the left hip: a horn of hide or brocade bound in metal, its mouth a
## crown of leaves, the arrows fletched in the class's feathers.
static func _quiver(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal if step >= 1 else (q.hide as Color).lightened(0.2)
	var body: Color = q.hide if step < 2 else q.band
	var s := 1.08 + 0.024 * mini(step, 10)
	var basis := Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, -0.46) * Basis(Vector3.RIGHT, -0.3)
	var at := Vector3(0.196, 0.066, -0.112)
	var rows := [[Vector2(0.036, 0.09), metal], [Vector2(0.044, 0.094), metal.lightened(0.2)], [Vector2(0.042, 0.07), metal], [Vector2(0.038, 0.066), metal.darkened(0.15)], [Vector2(0.038, 0.066), body.lightened(0.08)], [Vector2(0.036, 0.0), body], [Vector2(0.032, -0.05), body.darkened(0.1)], [Vector2(0.036, -0.052), metal], [Vector2(0.032, -0.08), metal], [Vector2(0.0, -0.112), metal.darkened(0.1)]]
	Tailor.turn(b, at, basis, rows.map(func(r: Array) -> Vector2: return r[0] * s), rows.map(func(r: Array) -> Color: return r[1]), 10)
	if step >= 1:
		for k in 3:
			var a := TAU * k / 3.0 + 0.6
			S.petal(b, at + basis * (Vector3(sin(a) * 0.038, 0.07, cos(a) * 0.038) * s), basis * S.facing(rad_to_deg(a), -3.0), 0.1 * s, 0.05 * s, [q.leaf[0], q.leaf[1]] if step >= 4 else [q.metal, q.metal], q.metal, {"cut": "ogee", "band": 0.004, "rows": 4})
		S.stone(b, at + basis * (Vector3(sin(0.6) * 0.045, 0.082, cos(0.6) * 0.045) * s), basis * S.facing(rad_to_deg(0.6)), Vector3(0.022, 0.026, 0.01), q.gem, q.metal, "drop")
	var n := 3 if step < 4 else 4
	for k in n:
		var a := TAU * k / n + 0.5
		var root := at + basis * (Vector3(cos(a) * 0.019, 0.07, sin(a) * 0.019) * s)
		var up := (basis * Vector3(cos(a) * 0.2, 1.0, sin(a) * 0.2)).normalized()
		var top: Vector3 = root + up * (0.088 + 0.016 * (k % 2)) * s
		Tailor.horn(b, [root, top], [0.004, 0.004], [Color("e8d2a0")], false, 4)
		for f in 2:
			S.petal(b, top + up * 0.022, S.aim(-up, Basis(up, PI * 0.5 * f + 0.6) * basis.z), 0.062 * s, 0.038 * s, q.down if k % 2 == 0 else [q.plume[1], q.plume[2]], null, {"cut": "feather", "rows": 3, "round": 0.05})


# --- Head -------------------------------------------------------------------------------

const TILT := -8.0


## A point on the circlet's line: [param yaw] round the head, [param up] over it.
static func _brow(yaw: float, up := 0.0, out := 0.0) -> Vector3:
	return Vector3(0, 0.205, -0.004) + Basis(Vector3.RIGHT, deg_to_rad(TILT)) * S.round_at(yaw, Vector2(0.184 + out, 0.171 + out), up)


static func _helm(b: Dictionary, q: Dictionary, rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(TILT))
	var strip: Color = q.hide if step == 0 else metal
	var h := 0.012 + 0.0005 * step
	Cuts.band(b, Vector3(0, 0.205, -0.004), tilt, Vector2(0.182, 0.169), [Vector2(0.0, h), Vector2(0.006, h * 0.6), Vector2(0.004, 0.0), Vector2(0.006, -h * 0.6), Vector2(0.0, -h)], [strip.lightened(0.25), strip.lightened(0.12), strip.darkened(0.12), strip, strip.darkened(0.25)], -140, 140, 18)
	match rank:
		Regalia.STAR:
			_laurel(b, q, 5, 0.092, [q.plate, q.leaf])
			_front(b, q, 0.095, q.plate)
			_plumes(b, q, 1.0, 2, 0.2)
		Regalia.STAR + 1: _crystal_tiara(b, q)
		Regalia.STAR + 2: _winged_diadem(b, q)
		Regalia.STAR + 3: _eclipse_crown(b, q)
		Regalia.DIVINE: _wreath(b, q)
		Regalia.SET, Regalia.DRAGON: _gale_helm(b, q)
		Regalia.SKY: _cloud_crown(b, q)
		Regalia.HEAVEN: _antlers(b, q)
		Regalia.CHATUR: _garuda_crown(b, q)
		_:
			var t := rank - Regalia.PLAIN
			if step == 0:
				_plumes(b, q, 1.0, 1 + mini(t, 2), 0.21 + 0.01 * t)
				S.stone(b, _brow(78.0, 0.0, 0.008), S.facing(78.0), Vector3(0.036, 0.036, 0.01), q.metal, q.trim, "oval")
			elif step == 1:
				_front(b, q, 0.055, q.plate)
				for k in 3:
					S.petal(b, _brow(84.0 - 13.0 * k, 0.0, 0.008), S.aim(Vector3(0.2, 0.75, 0.75 - 0.2 * k), Vector3(1, 0, 0.3)), 0.075, 0.04, q.leaf if k % 2 == 0 else q.plate, metal, {"band": 0.003, "rows": 4})
				_plumes(b, q, 1.0, 2, 0.22)
			elif step == 2:
				_laurel(b, q, 3, 0.082, [q.plate, q.leaf])
				_front(b, q, 0.075, q.plate)
				_plumes(b, q, 1.0, 3, 0.23)
			else:
				_laurel(b, q, 5, 0.09, [q.plate, q.leaf])
				_front(b, q, 0.085, q.plate)


## A laurel: leaves lying along the band, right and left, rising towards the brow.
static func _laurel(b: Dictionary, q: Dictionary, n: int, long: float, fills: Array) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var yaw := s * lerpf(112.0, 27.0, float(k) / (n - 1))
			var a := deg_to_rad(yaw)
			var ahead := Vector3(-s * cos(a), 0, s * sin(a))
			var out := Vector3(sin(a), 0, cos(a))
			for row in 2:
				var dir := ahead * (0.85 - 0.25 * row) + Vector3.UP * (0.42 + 0.55 * row) + out * (0.3 + 0.1 * row)
				S.petal(b, _brow(yaw, 0.004 - 0.006 * row, 0.006 + 0.003 * (1 - row)), S.aim(dir, out + Vector3.UP * 0.2), long * (1.0 if row == 1 else 0.82), long * 0.46, fills[row], q.trim if row == 0 else q.metal, {"band": 0.0035, "rows": 4, "bend": 0.25})


## The brow's jewel, a tall leaf behind it and two lower ones beside it.
static func _front(b: Dictionary, q: Dictionary, tall: float, fill: Array) -> void:
	for k in 3:
		var x := float(k) - 1.0
		S.petal(b, _brow(x * 9.0, 0.006, 0.002), S.aim(Vector3(x * 0.55, 1.0, 0.12)), tall * (1.0 if k == 1 else 0.72), tall * 0.44, fill, q.trim, {"band": 0.004, "rows": 5, "bend": -0.2, "cut": "ogee"})
	S.stone(b, _brow(0.0, 0.004, 0.012), Basis(Vector3.RIGHT, -0.12), Vector3(0.036, 0.046, 0.018) * (0.7 + tall * 4.0), q.gem, q.metal, "drop")


## Long feathers swept up and back from behind the ear on [param side].
static func _plumes(b: Dictionary, q: Dictionary, side: float, n: int, long: float) -> void:
	for k in n:
		var dir := Vector3(side * (0.24 + 0.2 * k), 1.0 - 0.3 * k, -0.42 - 0.24 * k)
		S.petal(b, _brow(side * (92.0 + 6.0 * k), 0.0, 0.006), S.aim(dir, Vector3(side, 0.1, 0.3)), long * (1.0 - 0.1 * k), long * 0.3, q.plume if k % 2 == 0 else q.down, null, {"cut": "feather", "bend": -0.35, "sway": side * -0.03, "rows": 7})


static func _crystal_tiara(b: Dictionary, q: Dictionary) -> void:
	for k in 7:
		var x := float(k) - 3.0
		var tall := [0.17, 0.125, 0.1, 0.075][int(absf(x))] as float
		var yaw := x * 15.0
		S.petal(b, _brow(yaw, 0.004, 0.004), S.facing(yaw) * S.aim(Vector3(x * 0.1, 1.0, 0.1)), tall, 0.046 - 0.003 * absf(x), [q.leaf[0], q.leaf[1], q.leaf[2]] if k % 2 == 1 else q.plate, q.trim, {"cut": "blade", "round": 0.34, "band": 0.004, "rows": 5})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			S.petal(b, _brow(s * (88.0 + 5.0 * k), -0.004 * k, 0.008), S.aim(Vector3(s * (0.4 + 0.3 * k), 1.0 - 0.36 * k, -0.6), Vector3(s, 0, 0.5)), 0.15 - 0.026 * k, 0.046, q.leaf, q.trim, {"cut": "blade", "round": 0.3, "band": 0.004, "rows": 5})
	S.stone(b, _brow(0.0, 0.012, 0.016), Basis(Vector3.RIGHT, -0.12), Vector3(0.038, 0.074, 0.02), q.gem, q.trim, "leaf")


static func _winged_diadem(b: Dictionary, q: Dictionary) -> void:
	_front(b, q, 0.1, q.plate)
	for s: float in [-1.0, 1.0]:
		var root := _brow(s * 84.0, 0.0, 0.008)
		for row in 2:
			for k in 5 - row * 2:
				var u := k / 4.0
				var dir := Vector3(s * (0.3 + 0.42 * u), lerpf(1.0, 0.1, u), lerpf(-0.24, -1.0, u))
				S.petal(b, root + Vector3(s * 0.006 * row, 0.008 - 0.02 * u, -0.016 * u + 0.012 * row), S.aim(dir, Vector3(s, 0.1, 0.45)), lerpf(0.25, 0.15, u) * (1.0 if row == 0 else 0.56), 0.062, q.plume if row == 0 else q.down, q.trim if row == 0 else q.metal, {"cut": "feather", "bend": -0.25, "sway": s * -0.02, "band": 0.004, "rows": 6})
		S.stone(b, root + Vector3(s * 0.014, 0.0, 0.012), S.facing(s * 72.0), Vector3(0.036, 0.036, 0.016), q.gem, q.metal, "oval")


static func _eclipse_crown(b: Dictionary, q: Dictionary) -> void:
	_front(b, q, 0.085, [q.leaf[0], q.leaf[1]])
	for s: float in [-1.0, 1.0]:
		S.bough(b, [_brow(s * 40.0, 0.006, 0.0), _brow(s * 58.0, 0.07, 0.026), _brow(s * 78.0, 0.14, 0.05), _brow(s * 84.0, 0.23, 0.044)], 0.014, [q.metal, q.trim], [[0.3, Vector3(s * 0.2, 1, 0.4), 0.07], [0.55, Vector3(s * 1.0, 0.7, -0.3), 0.075], [0.75, Vector3(s * -0.1, 1, 0.5), 0.05]])
		for k in 2:
			S.petal(b, _brow(s * (92.0 + 8.0 * k), 0.0, 0.006), S.aim(Vector3(s * (0.4 + 0.25 * k), 0.85 - 0.4 * k, -0.7), Vector3(s, 0.1, 0.4)), 0.17 - 0.03 * k, 0.056, q.plume, q.metal, {"cut": "feather", "bend": -0.3, "band": 0.004})
	# The ring of the hidden sun, floating behind the head.
	var hub := Vector3(0, 0.27, -0.2)
	K.arc(b, hub, ID, 0.215, 0.04, 0.012, -140.0, 140.0, q.metal, 28, true)
	K.arc(b, hub + Vector3(0, 0, 0.004), ID, 0.186, 0.012, 0.004, -128.0, 128.0, q.leaf[2], 24, true, true)
	for k in 5:
		var a := deg_to_rad((k - 2.0) * 38.0)
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, hub + d * 0.228, S.aim(d), 0.075 - 0.01 * absf(k - 2.0), 0.034, q.plate, q.trim, {"cut": "leaf", "band": 0.003, "rows": 4, "round": 0.25})


static func _wreath(b: Dictionary, q: Dictionary) -> void:
	_laurel(b, q, 5, 0.09, [q.plate, q.leaf])
	for k in 5:
		var yaw := (k - 2.0) * 34.0
		var at := _brow(yaw, 0.02, 0.014)
		var face := S.facing(yaw, -14.0)
		var r := 0.036 if k == 2 else 0.03
		for j in 5:
			var a := TAU * j / 5.0
			var d := face * Vector3(sin(a), cos(a), 0.25)
			S.petal(b, at, S.aim(d, face.z), r, r * 0.86, [Color(q.down[0]), Color(q.down[1])], null, {"cut": "shield", "rows": 3, "bend": 0.5, "round": 0.1})
		S.stone(b, at + face.z * 0.01, face, Vector3(0.018, 0.018, 0.01), q.gem if k == 2 else q.trim, q.metal, "oval")
	for s: float in [-1.0, 1.0]:
		S.sash(b, [_brow(s * 136.0, 0.0, 0.0), _brow(s * 140.0, -0.07, 0.016), _brow(s * 136.0, -0.15, 0.02), _brow(s * 132.0, -0.25, 0.05)], Vector3(s * 0.7, 0.1, -0.7), 0.026, 0.044, [q.vest, q.vest], q.metal, null, 3, 0.004)


## Three long blades of silver a side, blown back from the brow.
static func _gale_helm(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var from := _brow(s * (14.0 + 15.0 * k), 0.006, 0.006)
			var lift := 0.03 + 0.036 * (3 - k)
			var path := Tailor.curve([from, _brow(s * (46.0 + 12.0 * k), 0.012 + lift * 0.5, 0.022), _brow(s * (86.0 + 9.0 * k), lift + 0.02, 0.036), _brow(s * (118.0 + 7.0 * k), lift * 2.0 + 0.06, 0.09 - 0.012 * k)], 3)
			S.lay(b, path, S.facing(s * (62.0 + 10.0 * k)).z + Vector3(0, 0.35, 0), 0.05 - 0.003 * k, "blade", q.plate if k % 2 == 0 else [q.leaf[1], q.leaf[2]], q.trim if k % 2 == 0 else q.metal, {"band": 0.004, "round": 0.22})
	S.petal(b, _brow(0.0, 0.0, 0.004), S.aim(Vector3(0, 1.0, 0.04)), 0.13, 0.05, q.plate, q.trim, {"cut": "ogee", "band": 0.004, "bend": -0.5})
	S.stone(b, _brow(0.0, 0.004, 0.014), Basis(Vector3.RIGHT, -0.12), Vector3(0.048, 0.06, 0.022), q.gem, q.trim, "drop")


static func _cloud_crown(b: Dictionary, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var yaw := s * (19.0 + 25.0 * k)
			S.cloud(b, _brow(yaw, 0.03 - 0.008 * k, 0.01), S.facing(yaw, -6.0), 0.047 - 0.006 * k, [Color("dcf0ff"), Color.WHITE], q.metal, -s, PI * (0.5 + 0.5 * s) - s * 0.5)
		for k in 3:
			S.petal(b, _brow(s * (92.0 + 5.0 * k), 0.0, 0.008), S.aim(Vector3(s * (0.34 + 0.3 * k), 1.0 - 0.34 * k, -0.55), Vector3(s, 0.1, 0.45)), 0.19 - 0.03 * k, 0.056, q.leaf, q.trim, {"cut": "blade", "round": 0.26, "band": 0.004, "bend": -0.25})
	S.petal(b, _brow(0.0, 0.01, 0.004), S.aim(Vector3(0, 1.0, 0.05)), 0.12, 0.052, q.leaf, q.trim, {"cut": "leaf", "band": 0.004})
	S.stone(b, _brow(0.0, 0.034, 0.018), Basis(Vector3.RIGHT, -0.1), Vector3(0.044, 0.064, 0.022), q.gem, q.trim, "drop")
	# A hoop of wind over the crown, three drops riding it.
	var hub := Vector3(0, 0.43, -0.02)
	var turn := Basis(Vector3.RIGHT, -PI * 0.5 + 0.22)
	K.arc(b, hub, turn, 0.15, 0.016, 0.006, 0.0, 360.0, q.trim, 28)
	for k in 3:
		var a := TAU * k / 3.0
		S.stone(b, hub + turn * Vector3(sin(a), cos(a), 0) * 0.15, turn, Vector3(0.032, 0.032, 0.02), q.gem, q.metal, "oval")


## ★500: the white stag's antlers, leaves of jade on their tines, a halo behind.
static func _antlers(b: Dictionary, q: Dictionary) -> void:
	var jade: Array = [q.lining, F.satin(Color("8fe6c4"))]
	_laurel(b, q, 4, 0.085, [q.plate, q.leaf])
	_front(b, q, 0.11, q.plate)
	for s: float in [-1.0, 1.0]:
		var path := [_brow(s * 50.0, 0.07, -0.05), Vector3(s * 0.17, 0.4, 0.02), Vector3(s * 0.25, 0.48, -0.03), Vector3(s * 0.285, 0.59, -0.02), Vector3(s * 0.235, 0.7, 0.02)]
		S.bough(b, path, 0.021, [F.pearl(Color("fff4dc")), F.pearl(Color("fffdf4")), q.metal], [[0.16, Vector3(s * 0.1, 0.7, 0.9), 0.1], [0.42, Vector3(s * 0.95, 0.35, -0.2), 0.11], [0.62, Vector3(s * -0.75, 0.85, 0.2), 0.09], [0.78, Vector3(s * 0.8, 0.7, 0.1), 0.085]], 4, 6)
		for k in 4:
			var spot: Vector3 = [Vector3(0.27, 0.455, -0.045), Vector3(0.3, 0.55, -0.03), Vector3(0.24, 0.62, 0.02), Vector3(0.16, 0.36, 0.05)][k]
			S.petal(b, Vector3(s * spot.x, spot.y, spot.z), S.aim(Vector3(s * [0.8, 0.9, 0.5, 0.6][k], [-0.3, 0.2, 0.9, 0.1][k], 0.15), Vector3(0, 0.2, 1)), 0.066, 0.036, jade, q.metal, {"band": 0.003, "rows": 4, "bend": 0.4})
	var hub := Vector3(0, 0.33, -0.2)
	K.arc(b, hub, ID, 0.2, 0.014, 0.007, -120.0, 120.0, q.metal, 26)
	for k in 9:
		var a := deg_to_rad((k - 4.0) * 26.0)
		var d := Vector3(sin(a), cos(a), 0)
		S.petal(b, hub + d * 0.207, S.aim(d), 0.082 if k % 2 == 0 else 0.055, 0.036, q.leaf if k % 2 == 0 else jade, q.metal, {"band": 0.0035, "rows": 4})


## Garuda's crown: a beaked mask of gold over the brow, tiers of green and gold leaves
## climbing to a spire, feathered ears of flame.
static func _garuda_crown(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	Cuts.hawk(b, Vector3(0, 0.262, 0.172), Basis(Vector3.RIGHT, 0.16), 0.078, gold, q.trim, q.gem, 0)
	for row in 3:
		var n := [13, 9, 7][row] as int
		var r := [Vector2(0.172, 0.164), Vector2(0.125, 0.12), Vector2(0.082, 0.078)][row] as Vector2
		var y := [0.262, 0.35, 0.425][row] as float
		var z := [-0.012, -0.024, -0.032][row] as float
		Cuts.band(b, Vector3(0, y, z), ID, r, [Vector2(0.0, 0.016), Vector2(0.009, 0.004), Vector2(0.004, -0.016)], [q.trim, gold, gold.darkened(0.2)], -180, 180, 16)
		for k in n:
			var yaw := (k - (n - 1) * 0.5) * 360.0 / n
			var tall := [0.105, 0.09, 0.08][row] * (0.85 + 0.3 * cos(deg_to_rad(yaw))) as float
			S.petal(b, Vector3(0, y, z) + S.round_at(yaw, r + Vector2(0.004, 0.004), 0.004), S.facing(yaw) * S.aim(Vector3(0, 1, 0.22)), tall, tall * 0.62, q.leaf if (k + row) % 2 == 0 else [Color(q.vest), Color(q.vest)], gold, {"cut": "ogee", "band": 0.006, "rows": 4, "bend": -0.35})
	var spire := [Vector2(0.0, 0.3), Vector2(0.007, 0.24), Vector2(0.016, 0.19), Vector2(0.011, 0.18), Vector2(0.026, 0.135), Vector2(0.019, 0.124), Vector2(0.04, 0.074), Vector2(0.032, 0.062), Vector2(0.062, 0.0)]
	Tailor.turn(b, Vector3(0, 0.43, -0.034), ID, spire, [q.trim, q.trim, gold, gold, gold, gold, gold, gold.darkened(0.1), gold.darkened(0.15)], 10)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var u := k / 3.0
			S.petal(b, _brow(s * (78.0 + 9.0 * k), 0.012 - 0.022 * u, 0.012), S.aim(Vector3(s * (0.42 + 0.5 * u), 1.0 - 0.95 * u, -0.3 - 0.3 * u), Vector3(s * 0.8, 0.1, 0.6)), 0.24 - 0.05 * u, 0.07, q.leaf if k % 2 == 0 else q.plate, gold if k % 2 == 0 else q.trim, {"cut": "ogee", "sway": s * -0.045, "band": 0.006, "vein": q.trim, "rib": 0.1})
	S.stone(b, _brow(0.0, 0.0, 0.014), Basis(Vector3.RIGHT, -0.12), Vector3(0.046, 0.05, 0.02), q.gem, q.trim, "square")


# --- Boots, ring, pendant ---------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary, rank: int) -> void:
	var metal: Color = q.metal
	var step: int = q.step
	var hide: Color = q.hide
	K.shell(b, Vector3.ZERO, ID, [Vector4(0.024, 0.067, 0.069, 0.0), Vector4(-0.008, 0.062, 0.064, 0.0), Vector4(-0.05, 0.057, 0.061, 0.0), Vector4(-0.1, 0.055, 0.059, 0.0)], [hide.lightened(0.1), hide, hide, hide.darkened(0.15)], -180.0, 180.0, 12)
	if step == 0:
		# Laces, and a cuff turned down.
		for k in 3:
			for s: float in [-1.0, 1.0]:
				S.on(b, S.tube(Vector3.ZERO, ID, Vector2(0.062, 0.064), Vector2(0.056, 0.06), 0.1), [Vector2(-22.0 * s, -0.022 - 0.022 * k), Vector2(22.0 * s, -0.04 - 0.022 * k)], 0.006, "strap", [q.vest], null, 0.003, {"steps": 2})
		Cuts.band(b, Vector3(0, 0.016, 0), ID, Vector2(0.062, 0.064), [Vector2(0.0, 0.014), Vector2(0.009, 0.01), Vector2(0.014, -0.024), Vector2(0.005, -0.026)], [q.leaf[1], q.leaf[1], (q.leaf[1] as Color).darkened(0.15), hide], -180, 180, 12)
		return
	# The turned cuff, then a leaf of plate down the shin and one over the knee.
	S.coat(b, Vector3(0, 0.03, 0), Vector2(0.066, 0.068), Vector2(0.084, 0.084), 0.05, -180.0, 180.0, [q.coat], {"rim": metal, "folds": 4, "deep": 0.002, "n": 16, "rows": 1, "cut": func(x: float) -> float: return 0.8 + 0.35 * maxf(0.0, 1.0 - absf(x) * 3.0)})
	S.petal(b, Vector3(0, 0.05, 0.066), S.facing(0.0, 5.0), 0.138, 0.092, [q.coat, q.band] if step < 5 else q.plate, metal if step < 5 else q.trim, {"cut": "ogee", "bend": -0.2, "round": 0.24})
	if step >= 2:
		S.petal(b, Vector3(0, 0.064, 0.074), S.facing(0.0, 16.0), 0.082, 0.066, q.plate if step < 5 else [q.leaf[0], q.leaf[1]], q.trim if step < 5 else metal, {"cut": "petal", "bend": -0.5, "round": 0.24})
		S.stone(b, Vector3(0, 0.032, 0.09), Basis(Vector3.RIGHT, -0.05), Vector3(0.022, 0.028, 0.012), q.gem, metal, "drop")
	if step >= 3:
		# Leaves, feathers or blades at the calf.
		var fill: Array = q.leaf if rank in [Regalia.STAR, Regalia.STAR + 1, Regalia.STAR + 3, Regalia.SET, Regalia.SKY, Regalia.HEAVEN, Regalia.PLAIN + 9, Regalia.DIVINE] else q.plume
		for s: float in [-1.0, 1.0]:
			for k in 2 + int(step >= 8):
				var dir := Vector3(s * (0.55 + 0.12 * k), 0.95 - 0.42 * k, -0.62)
				S.petal(b, Vector3(s * 0.058, -0.012 - 0.012 * k, -0.01), S.aim(dir, Vector3(s, 0.1, 0.5)), 0.088 + 0.004 * step - 0.012 * k, 0.046, fill, metal, {"cut": "blade" if step in [5, 8, 9] else "leaf", "band": 0.004, "rows": 4, "round": 0.24})


static func _ring(b: Dictionary, q: Dictionary, _rank: int) -> void:
	Cuts.finger(b, q.metal)
	var step: int = q.step
	for s: float in [-1.0, 1.0]:
		for k in 1 + int(step >= 4) + int(step >= 8):
			S.petal(b, Vector3(0, 0, 0.026), S.aim(Vector3(s, 0.6 - 0.6 * k, -0.15)), 0.04 - 0.004 * k, 0.018, q.leaf if step >= 1 else q.plate, q.metal, {"band": 0.002, "rows": 4})
	S.stone(b, Vector3(0, 0, 0.027), ID, Vector3(0.022, 0.028, 0.011) * (1.0 + 0.02 * step), q.gem, q.metal, "drop")


static func _amulet(b: Dictionary, q: Dictionary, _rank: int) -> void:
	var step: int = q.step
	var metal: Color = q.metal
	var hang := Vector3(0, 0.026, 0.128)
	Tailor.horn(b, Tailor.curve([Vector3(-0.07, 0.092, 0.056), Vector3(-0.036, 0.052, 0.112), hang, Vector3(0.036, 0.052, 0.112), Vector3(0.07, 0.092, 0.056)], 3), Cuts.spread([1, 1], 13, 0.0036), [metal], false, 4)
	for s: float in [-1.0, 1.0]:
		for k in 1 + int(step >= 4):
			S.petal(b, hang + Vector3(0, 0.002, 0), S.aim(Vector3(s, 0.45 - 0.7 * k, 0)), 0.036, 0.017, q.plate, null, {"rows": 4, "round": 0.25})
	S.stone(b, hang + Vector3(0, -0.004, 0.003), ID, Vector3(0.022, 0.03, 0.013) * (1.0 + 0.012 * step), q.gem, metal, "drop")
