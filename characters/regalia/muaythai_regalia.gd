extends RefCounted
## The Muay Thai fighter's regalia: a champion of the temple ring. Silk trunks with
## hanging banners, the sacred headband (มงคล) and armbands (ประเจียด), crossed gold
## sashes and a breast jewel, flame-tipped khon shoulders (อินทรธนู), and a marigold
## garland that turns to light; from a rope headband and hemp trunks at Lv.1 to the
## flame-maned tiger of the Chatur set. The star robe (CapeArt) hangs behind.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")

## The plain tiers: silk, second silk, metal, gem.
const PLAIN := [
	[Color("9a5a34"), Color("d8c49a"), Color("a88a5c"), Color("e8dcc0")],
	[Color("b0402a"), Color("e8d8b0"), Color("b4aa98"), Color("8ac8ff")],
	[Color("2c62b4"), Color("e8eef8"), Color("ccd6e2"), Color("ff5a5a")],
	[Color("1f8058"), Color("f0e2b8"), Color("d8a850"), Color("8aff9a")],
	[Color("d02c1e"), Color("ffe8b8"), Color("ecb846"), Color("ffd84a")],
	[Color("6a36b8"), Color("ffd0e8"), Color("f0c468"), Color("d88aff")],
	[Color("22389c"), Color("ff7a3a"), Color("ffd060"), Color("7ae0ff")],
	[Color("d8322a"), Color("fff4dc"), Color("ffd468"), Color("ff8ac8")],
	[Color("9c2014"), Color("ff9a3a"), Color("ffb040"), Color("ff7a30")],
	[Color("e03018"), Color("fff0c8"), Color("ffd24e"), Color("ff5a28")],
]


static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"s": A.stage(rank), "metal": p.metal, "gem": p.get("gem", p.get("glow", Color.WHITE)), "silk": Color("b82a1c"), "second": Color("ffe8b8"), "bloom": Color("ffa82a")}
	match rank:
		0:
			q.merge({"silk": Color("127056"), "second": Color("d8351e"), "gem": Color("8affd0")}, true)
		1:
			q.merge({"silk": Color("1f4cc0"), "second": Color("f4f8ff"), "metal": Color("c4d8ee"), "bloom": Color("6ad0ff")}, true)
		2:
			q.merge({"silk": Color("d2281a"), "second": Color("1c2a6a"), "bloom": Color("ffb028")}, true)
		3:
			q.merge({"silk": Color("6a1c8c"), "second": Color("ffe4c8"), "bloom": Color("ff7ad0")}, true)
		Regalia.DIVINE:
			q.merge({"silk": Color("b02c10"), "second": Color("fff2d8"), "gem": Color("ffb347")}, true)
		Regalia.SET:
			q.merge({"silk": Color("c02a0c"), "second": Color("4a140a"), "metal": Color("ffc04a"), "gem": Color("ffe25a"), "bloom": Color("ff8a2a")}, true)
		Regalia.SKY:
			q.merge({"silk": Color("2a7cb4"), "second": Color("fff0d0"), "metal": Color("f4dc9a"), "gem": Color("8affe0"), "bloom": Color("ffb45a")}, true)
		Regalia.HEAVEN:
			q.merge({"silk": Color("fff4e0"), "second": Color("f08a24"), "gem": Color("4cf0b0"), "bloom": Color("ffb43a")}, true)
		Regalia.DRAGON:
			q.merge({"silk": Color("0e6a56"), "second": Color("b9ffe6"), "gem": p.get("glow", Color.WHITE), "bloom": Color("ff8a2a")}, true)
		Regalia.CHATUR:
			q.merge({"silk": Color("f26a10"), "second": Color("26120c"), "metal": Color("ffc93c"), "gem": Color("ffe25a"), "bloom": Color("ff5a10")}, true)
	if rank >= Regalia.PLAIN:
		var row: Array = PLAIN[rank - Regalia.PLAIN]
		q.merge({"silk": row[0], "second": row[1], "metal": row[2], "gem": row[3]}, true)
	if rank != 1 and q.s >= 4:
		# Temple gold: deeper and warmer than the bare metal, so its flames read as gold.
		q.metal = (q.metal as Color).lerp(Color("f2a01e"), 0.45)
	q["edge"] = (q.metal as Color).lerp(Color("fff0b0"), 0.45)
	q["deep"] = (q.silk as Color).darkened(0.32) if rank != Regalia.HEAVEN else Color("ecd2a0")
	q["dusk"] = (q.metal as Color).lerp(q.silk if rank != Regalia.HEAVEN else q.second, 0.6).darkened(0.1)
	q["cord"] = (Color("f0e4c8") if q.s < 4 else (q.silk if q.s < 9 else q.metal))
	# The hanging silks: plain, or striped like a tiger's flank for the Chatur set.
	q["fall"] = [q.silk, q.silk, q.deep]
	if rank == Regalia.CHATUR:
		q["fall"] = [q.silk, q.silk, q.second, q.silk, (q.silk as Color).lightened(0.15), q.second, q.silk, Color("ffb43a")]
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


## A kanok flame: a leaf of metal with a tongue of colour laid on it.
static func _kanok(b: Dictionary, root: Vector3, basis: Basis, yaw: float, lean: float, long: float, width: float, q: Dictionary, curl := 0.0, sway := 0.0, lit := false) -> void:
	A.flame(b, root, basis, yaw, lean, long, width, [(q.metal as Color).darkened(0.12), q.metal, q.edge], null, curl, sway, "flame", false, 5)
	var out := basis * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean) * Vector3(0, 0, 1)
	A.flame(b, root + out * width * 0.16 + basis.y * long * 0.04, basis, yaw, lean, long * 0.62, width * 0.52, [q.gem, (q.gem as Color).lightened(0.35)] if lit else [q.deep, q.silk], null, curl * 0.4, sway * 0.5, "flame", lit, 3)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.008)
	# The fighter's sleeveless silk jacket, open on the chest from the start.
	A.shell(b, mid, I, [Vector3(0.082, 0.082, 0.072), Vector3(0.12, 0.052, 0.094), Vector3(0.131, 0.0, 0.106), Vector3(0.128, -0.06, 0.107), Vector3(0.128, -0.115, 0.107)], 0 if s >= 4 else 26, 360 if s >= 4 else 334, [q.silk, q.silk, q.deep], q.metal if s >= 2 else q.second, null, 18, 0.009)
	# The crossed sashes (สังวาล) and the jewel where they meet.
	if s >= 2 and s < 9:
		for x: float in [-1.0, 1.0]:
			var path := T.curve([Vector3(x * 0.088, 0.08, 0.05), Vector3(x * 0.072, 0.036, 0.108), Vector3(0, -0.018, 0.124), Vector3(-x * 0.082, -0.075, 0.1), Vector3(-x * 0.126, -0.105, 0.03)], 2)
			var thick := []
			for k in path.size():
				thick.append(0.01)
			A.rope(b, path, 0.0105, q.second if s < 4 else q.metal, (q.second as Color).darkened(0.15) if s < 4 else q.metal, 5)
	if s >= 3 and s < 9:
		T.jewel(b, Vector3(0, -0.016, 0.126), I, Vector3(0.018 + 0.0008 * s, 0.022 + 0.001 * s, 0.014), q.gem, q.metal, "square")
	# The broad collar (กรองคอ), then a second tier of flame leaves over the shoulders.
	if s >= 5:
		A.shell(b, Vector3(0, 0, -0.01), I, [Vector3(0.07, 0.096, 0.064), Vector3(0.1, 0.086, 0.09), Vector3(0.132, 0.058, 0.108)], 0, 360, [q.second, q.deep if s != 18 else q.second, q.silk if s != 18 else q.edge], q.metal, null, 20, 0.01, 0.0, 0.0, 10, -0.012)
	if s >= 11:
		A.fringe(b, Vector3(0, 0.074, -0.01), I, Vector2(0.118, 0.092), 0, 360, 12, 0.056 + 0.0014 * s, 0.05, 0.75, [q.metal, q.silk, q.deep] if s != 18 else [q.metal, q.second, q.edge], q.metal, "flame", 0.004, 3, 0.012)
	_garland(b, q)
	if s >= 9:
		# A gold disc of protection between the shoulder blades, above the robe's neck.
		T.jewel(b, Vector3(0, 0.03, -0.122), Basis(Vector3.UP, PI), Vector3(0.024, 0.024, 0.012), q.gem, q.metal)


## The marigold garland of the winner; from the ★200 on its blossoms are light.
static func _garland(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	if s < 9:
		return
	var n := 11
	var lit := s >= 13
	for k in n:
		var x := float(k) / (n - 1) * 2.0 - 1.0
		var at := Vector3(0.104 * sin(x * PI * 0.5), 0.088 - 0.135 * pow(cos(x * PI * 0.5), 1.25), 0.035 + 0.106 * pow(cos(x * PI * 0.5), 0.55))
		var r := 0.0235 * (1.0 + 0.2 * (1.0 - absf(x)))
		var tone: Color = (q.bloom as Color) if k % 2 == 0 else (q.bloom as Color).lerp(Color("fff6e0"), 0.75)
		A.ball(b, at, Basis.IDENTITY, Vector3.ONE * r, [tone.lightened(0.25), tone, tone.darkened(0.12)], lit, 6, 4)
	# The breast jewel (ทับทรวง) closing it, over a tassel.
	var c := Vector3(0, -0.056, 0.158)
	T.panel(b, c + Vector3(0, -0.012, -0.004), Basis(Vector3.RIGHT, -0.1), 0.075, 0.04, [q.bloom, (q.bloom as Color).lightened(0.4)], null, "round", 0.0, 0.2, 0.0, 0.0, 0.0, lit, 4)
	T.panel(b, c + Vector3(0, 0.05, 0), I, 0.1, 0.07 + 0.001 * s, [q.edge, q.metal, q.metal], null, "leaf", 0.0, 0.2, 0.0, 0.0, 0.0, false, 6)
	T.jewel(b, c + Vector3(0, 0.002, 0.012), I, Vector3(0.017 + 0.0005 * s, 0.022 + 0.0006 * s, 0.014), q.gem, q.edge, "drop")


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.004)
	var hem := -0.03 - 0.003 * minf(s, 10.0)
	# The trunks: a leg each side, slit at the hip, broad band at the waist.
	for x: float in [1.0, -1.0]:
		A.shell(b, mid, I, [Vector3(0.137, 0.1, 0.109), Vector3(0.151, 0.05, 0.124), Vector3(0.163, 0.0, 0.138), Vector3(0.176, hem, 0.15)], x * 3.0, x * 84.0, [q.silk, q.silk, q.deep], q.second if s < 4 else q.metal, q.deep, 8, 0.013, 1.0, 0.006)
		A.shell(b, mid, I, [Vector3(0.137, 0.1, 0.109), Vector3(0.151, 0.05, 0.124), Vector3(0.163, 0.0, 0.138), Vector3(0.176, hem, 0.15)], x * 92.0, x * 177.0, [q.silk, q.silk, q.deep], q.second if s < 4 else q.metal, q.deep, 8, 0.013, 1.0, 0.006)
	# The banner hanging in front, and two at the hips (ห้อยหน้า ห้อยข้าง).
	var long := 0.1 + 0.009 * minf(s, 14.0)
	var turn := Basis(Vector3.RIGHT, -0.13)
	if s >= 1:
		T.panel(b, Vector3(0, 0.09, 0.118), turn, long, 0.082 + 0.002 * minf(s, 14.0), q.fall if s in [0, 1, 19] else [q.second, q.second, (q.second as Color).darkened(0.12)], q.metal if s >= 2 else q.second, "point" if s < 9 else "flame", 0.012, 0.1, 0.0, 0.0, 0.007, false, 6 if s != 19 else 10)
	if s >= 6:
		T.panel(b, Vector3(0, 0.05, 0.13), turn, long * 0.66, 0.05, [q.metal, q.edge], null, "flame", 0.014, 0.16, 0.004, 0.0, 0.0, false, 4)
	if s >= 5:
		for x: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, x * 1.42)
			T.panel(b, mid + Vector3(0, 0.086, 0) + out * Vector3(0, 0, 0.132), out * Basis(Vector3.RIGHT, -0.24), long * 0.96, 0.1, q.fall if s in [18, 19] else [q.second, q.second, (q.second as Color).darkened(0.15)], q.metal, "point" if s < 9 else "flame", 0.02, 0.12, 0.0, 0.0, 0.007, false, 6 if s != 19 else 10)
	if s >= 10:
		# Two long silks behind the hips.
		for x: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, x * 2.2)
			T.panel(b, mid + Vector3(0, 0.086, 0) + out * Vector3(0, 0, 0.136), out * Basis(Vector3.RIGHT, -0.3), long * 1.1, 0.09, q.fall, q.metal, "flame", 0.03, 0.12, 0.0, x * 0.02, 0.007, false, 6 if s != 19 else 10)
	if s >= 12:
		# Flames of gold standing out at the hips.
		for x: float in [-1.0, 1.0]:
			for k in 2 if s < 15 else 3:
				_kanok(b, mid + Vector3(x * 0.14, 0.08 - 0.004 * k, 0.035 - 0.045 * k), I, x * (1.2 + 0.35 * k), 0.95 + 0.3 * k, 0.08 + 0.002 * s - 0.01 * k, 0.056, q, -0.03, 0.0, s >= 15)
	# The sash round the waist and its clasp.
	A.band(b, Vector3(0, 0.093, -0.004), I, Vector2(0.14, 0.112), 0.05, q.second if s < 5 or s == 18 else q.metal, 16, 0.008)
	if s >= 3:
		for y: float in [0.071, 0.115]:
			A.band(b, Vector3(0, y, -0.004), I, Vector2(0.142, 0.114), 0.011, q.metal if s < 5 or s == 18 else q.silk, 14, 0.008)
	var face := Vector3(0, 0.094, 0.12)
	if s < 3:
		# A knotted sash.
		A.ball(b, face, I, Vector3(0.018, 0.016, 0.012), [q.second], false, 6, 4)
		for x: float in [-1.0, 1.0]:
			T.panel(b, face + Vector3(x * 0.004, -0.004, 0.004), Basis(Vector3.BACK, x * 0.35) * Basis(Vector3.RIGHT, -0.12), 0.085, 0.026, [q.second, (q.second as Color).darkened(0.15)], null, "flat", 0.0, 0.1, 0.0, 0.0, 0.0, false, 3)
		return
	if s >= 7:
		for k in 5:
			var a := deg_to_rad(-60.0 + 30.0 * k)
			A.flame(b, face + Vector3(sin(a) * 0.012, cos(a) * 0.006, 0.0), Basis(Vector3.BACK, -a), 0.0, 0.0, 0.045 + 0.001 * s - 0.004 * absf(k - 2.0), 0.024, [q.metal, q.edge], null, 0.0, 0.0, "flame", false, 3)
	T.jewel(b, face + Vector3(0, 0, 0.004), I, Vector3(0.021 + 0.0005 * s, 0.02 + 0.0005 * s, 0.014), q.gem, q.metal, "oval")


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	# The armband (ประเจียด) knotted round the arm, its two tails flying.
	var along := Basis(Vector3(0.866, 0.5 * side, 0), Vector3(-0.5 * side, 0.866, 0), Vector3.BACK)
	var cuff := Vector3(side * 0.031, -0.056, 0.004)
	A.band(b, cuff, along, Vector2(0.048, 0.051), 0.026, q.second if s in [18, 19] else q.silk, 12, 0.006)
	if s >= 3:
		A.band(b, cuff, along, Vector2(0.052, 0.055), 0.009, q.metal, 12, 0.005)
	var knot := cuff + Vector3(side * 0.046, 0.02, 0.012)
	for k in 2:
		T.panel(b, knot, Basis(Vector3.UP, side * (1.25 + 0.5 * k)) * Basis(Vector3.RIGHT, -0.5 + 0.2 * k), 0.085 + 0.004 * s, 0.036, [q.second if s in [18, 19] else q.silk, q.deep], q.metal if s >= 4 else null, "flat", 0.02, 0.1, 0.0, side * 0.01, 0.0035, false, 4)
	A.ball(b, knot, Basis.IDENTITY, Vector3.ONE * 0.012, [q.metal if s >= 3 else q.second], false, 6, 4)
	if s < 2:
		return
	# The shoulder guard and its flames (อินทรธนู).
	var out := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.5)
	var at := Vector3(side * 0.002, -0.002, 0)
	var r := 0.06 + 0.0013 * s
	var plate := [q.edge, q.metal, (q.metal as Color).darkened(0.18)] if s >= 4 else [q.silk, q.deep]
	if s >= 9:
		T.plate(b, at + Vector3(side * 0.012, -0.016, 0), out, Vector3(r, r * 0.9, r) * 1.12, 86, 46, -20, [q.silk, q.deep] if s != 18 else [q.second, q.second], q.metal, 14, 0.0, 0.2, 0.1, false, 8, 3)
	T.plate(b, at, out, Vector3(r * 1.1, r, r * 1.1), 98, 88, 6, plate, q.metal if s < 4 else q.silk if s != 18 else q.second, 14, 0.05, 0.16, 0.06, false, 10, 4)
	if s >= 3:
		T.jewel(b, at + out * (Vector3(0, 0.44, 0.95) * r * 1.1), out * Basis(Vector3.RIGHT, -0.42), Vector3(0.012 + 0.0004 * s, 0.016 + 0.0004 * s, 0.01), q.gem, q.edge, "drop")
	if s < 5:
		return
	var n := 1 if s < 8 else (3 if s < 15 else 5)
	var long := 0.075 + 0.0062 * (s - 5)
	for k in n:
		var u := k - (n - 1) * 0.5
		var yaw := side * (PI * 0.5 - u * 0.62)
		var root := at + Basis(Vector3.UP, yaw) * Vector3(0, r * 0.52, r * 0.78)
		_kanok(b, root, Basis.IDENTITY, yaw, 0.95 - 0.12 * absf(u), long * (1.0 - 0.2 * absf(u)), 0.06 - 0.005 * absf(u), q, -0.045 - 0.002 * s, 0.0, s >= 13)
	if s >= 17:
		# A second crest rising from the neck side.
		for k in 3:
			var u := k - 1.0
			_kanok(b, at + Vector3(-side * 0.012, r * 0.86, u * 0.034 - 0.01), Basis.IDENTITY, side * (PI * 0.5 - u * 0.5), 0.38, long * (0.92 - 0.2 * absf(u)), 0.048, q, -0.02, 0.0, k == 1)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var lean := Basis(Vector3.RIGHT, -0.16)
	var at := Vector3(-0.004, 0.216, -0.01)
	var r := Vector2(0.18, 0.181)
	# The sacred headband (มงคล): a ring of twisted cord, its tail hanging behind.
	var cord: float = 0.0125 + 0.0006 * minf(s, 10.0)
	if s < 12:
		A.rope(b, A.loop(at, lean, r, 32), cord, q.cord, (q.cord as Color).darkened(0.16), 5)
	else:
		A.shell(b, at, lean, [Vector3(r.x, 0.026, r.y), Vector3(r.x + 0.012, 0.018, r.y + 0.012), Vector3(r.x + 0.008, 0.0, r.y + 0.008), Vector3(r.x + 0.012, -0.018, r.y + 0.012), Vector3(r.x, -0.026, r.y)], 0, 360, [q.edge, q.metal, q.silk if s != 18 else q.second, q.metal, q.metal], null, null, 20)
	var nape := at + lean * Vector3(0, 0, -r.y - 0.006)
	var tail := T.curve([nape, nape + Vector3(0, 0.02, -0.045), nape + Vector3(0, -0.05, -0.075), nape + Vector3(0, -0.12, -0.07)], 3)
	A.rope(b, tail, cord * 0.9, q.cord, (q.cord as Color).darkened(0.16), 5)
	T.panel(b, tail[-1] + Vector3(0, 0.008, 0), Basis(Vector3.UP, PI), 0.06, 0.036, [q.second, q.silk], null, "round", 0.0, 0.3, 0.0, 0.0, 0.0, false, 3)
	var brow := at + lean * Vector3(0, 0.0, r.y + cord * 0.8)
	if s >= 2:
		T.jewel(b, brow, lean, Vector3(0.016 + 0.0006 * s, 0.021 + 0.0008 * s, 0.014), q.gem, q.metal, "drop")
	# Flowers and a tassel at the ear.
	if s >= 3:
		for x: float in [-1.0, 1.0] if s >= 10 else [1.0]:
			var face := Basis(Vector3.UP, x * 1.15)
			var ear := at + lean * Vector3(x * (r.x + 0.006), -0.012, 0.055)
			for k in 3:
				var tone: Color = q.bloom if k != 1 else (q.bloom as Color).lerp(Color.WHITE, 0.6)
				A.ball(b, ear + face * Vector3((k - 1) * 0.022, 0.012 if k == 1 else -0.004, 0.006), face, Vector3(0.02, 0.02, 0.014), [tone.lightened(0.25), tone], s >= 15, 6, 4)
			T.panel(b, ear + face * Vector3(0, -0.016, 0.004), face, 0.09 + 0.003 * s, 0.028, [q.silk if s != 18 else q.second, q.bloom], q.metal if s >= 6 else null, "round", 0.0, 0.2, 0.0, 0.0, 0.003, false, 4)
	# Kanok flames rising round the brow, a tall crest in the middle.
	if s >= 5:
		var n := 3 if s < 7 else (5 if s < 10 else (7 if s < 15 else 9))
		var span := 30.0 * (n - 1) * (1.0 if n < 9 else 0.88)
		for k in n:
			var u := absf(k - (n - 1) * 0.5) / ((n - 1) * 0.5)
			var deg := lerpf(-span * 0.5, span * 0.5, float(k) / (n - 1))
			var a := deg_to_rad(deg)
			var tall := (0.075 + 0.0072 * (s - 5)) * (1.14 - 0.55 * u)
			_kanok(b, at + lean * Vector3(sin(a) * r.x, 0.008, cos(a) * r.y), lean, a, -0.1 + 0.12 * u, tall, 0.074 if n < 9 else 0.066, q, 0.0, -signf(deg) * 0.02 * u, s >= 13)
	if s >= 9 and s != 19:
		# Wings of flame swept back over the ears.
		for x: float in [-1.0, 1.0]:
			for k in 2 if s < 12 else 3:
				var root := at + lean * Vector3(x * (r.x + 0.004), 0.004 + 0.014 * k, -0.01 - 0.03 * k)
				var sweep := Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(x, 0, 0)) if x > 0 else Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(x, 0, 0))
				A.flame(b, root, sweep * Basis(Vector3.BACK, -x * (0.95 - 0.28 * k)), 0.0, 0.3, 0.13 + 0.004 * s - 0.014 * k, 0.048, [q.metal, q.edge] if k % 2 == 0 else [q.silk, q.bloom], q.metal if k % 2 == 1 else null, 0.02, 0.0, "flame", false, 4)
	if s >= 12:
		_spire(b, q, at, lean, r)
	if s == 19:
		# The tiger's ears.
		for x: float in [-1.0, 1.0]:
			var root := at + lean * Vector3(x * 0.125, 0.085, 0.04)
			A.flame(b, root, lean * Basis(Vector3.BACK, -x * 0.42), x * 0.3, 0.0, 0.13, 0.115, [q.silk, q.silk, q.second], q.metal, 0.01, 0.0, "shield", false, 5, 0.008)
			A.flame(b, root + Vector3(0, 0.012, 0.018), lean * Basis(Vector3.BACK, -x * 0.42), x * 0.3, 0.0, 0.085, 0.064, [Color("fff0d0"), q.gem], null, 0.01, 0.0, "shield", false, 4)


## The dancer-king's crown (ชฎา): tiers of gold drawn up into a spire over the hair.
static func _spire(b: Dictionary, q: Dictionary, at: Vector3, lean: Basis, r: Vector2) -> void:
	var s: int = q.s
	var base := at + lean * Vector3(0, 0.125, -0.035)
	var k := 0.72 + 0.055 * (s - 12)
	var rings := [Vector2(0.004, 0.235), Vector2(0.012, 0.17), Vector2(0.022, 0.14), Vector2(0.016, 0.13), Vector2(0.036, 0.1), Vector2(0.028, 0.088), Vector2(0.056, 0.056), Vector2(0.044, 0.044), Vector2(0.086, 0.008), Vector2(0.1, -0.02)]
	for i in rings.size():
		rings[i] = (rings[i] as Vector2) * Vector2(1.0, k)
	T.turn(b, base, lean, rings, [q.gem, q.edge, q.metal, q.dusk, q.metal, q.dusk, q.metal, q.dusk, q.metal, q.metal], 12)
	T.jewel(b, base + lean * Vector3(0, 0.03 * k, 0.078), lean * Basis(Vector3.RIGHT, -0.5), Vector3(0.016, 0.02, 0.014), q.gem, q.edge, "drop")
	if s >= 13:
		# Its aureole: a ring of light with flames, floating behind.
		var c := base + lean * Vector3(0, 0.07, -0.085)
		var turn := lean * Basis(Vector3.RIGHT, PI * 0.5)
		var wide := 0.15 + 0.01 * (s - 13)
		A.halo(b, c, turn, Vector2(wide, wide), 0.012, q.metal, false, 24)
		A.halo(b, c, turn, Vector2(wide - 0.022, wide - 0.022), 0.009, q.gem, true, 24)
		if s >= 15:
			for j in 13:
				var a := deg_to_rad(lerpf(-126, 126, j / 12.0))
				A.flame(b, c + lean * Vector3(sin(a), cos(a), 0) * wide, lean * Basis(Vector3.BACK, -a), 0.0, 0.0, (0.085 if j % 2 == 0 else 0.055) + 0.008 * (s - 15), 0.046, [q.metal, q.edge] if j % 2 == 0 else [q.bloom, q.gem], null, 0.0, 0.0, "flame", j % 2 == 1, 3)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	# Bandaged shins, the fighter's ankle wraps.
	A.shell(b, Vector3.ZERO, I, [Vector3(0.058, -0.012, 0.06), Vector3(0.061, -0.03, 0.064), Vector3(0.056, -0.05, 0.06), Vector3(0.06, -0.07, 0.065), Vector3(0.055, -0.09, 0.062), Vector3(0.058, -0.112, 0.066)], 0, 360, [q.second, (q.second as Color).darkened(0.12), q.second, (q.second as Color).darkened(0.12), q.second], null, null, 12)
	A.band(b, Vector3(0, -0.006, 0), I, Vector2(0.06, 0.063), 0.022, q.silk if s != 18 else q.second, 12, 0.006)
	if s < 3:
		return
	A.band(b, Vector3(0, -0.108, 0.002), I, Vector2(0.06, 0.068), 0.018, q.metal, 12, 0.007)
	# A shin guard with flames over the knee.
	T.plate(b, Vector3(0, -0.052, 0.004), I, Vector3(0.064, 0.082, 0.07), 58, 42, -40, [q.edge, q.metal, (q.metal as Color).darkened(0.15)] if s >= 4 else [q.silk, q.deep], q.metal if s < 4 else (q.silk if s != 18 else q.second), 10, 0.06, 0.16, 0.0, false, 8, 4)
	if s >= 5:
		_kanok(b, Vector3(0, -0.018, 0.066), I, 0.0, 0.12, 0.062 + 0.002 * s, 0.05, q, 0.0, 0.0, s >= 13)
		T.jewel(b, Vector3(0, -0.034, 0.075), I, Vector3(0.011, 0.014, 0.01), q.gem, q.edge)
	if s >= 9:
		for x: float in [-1.0, 1.0]:
			_kanok(b, Vector3(x * 0.036, -0.024, 0.054), I, x * 0.7, 0.2, 0.05 + 0.0015 * s, 0.036, q)
	if s >= 12:
		# Fire at the heels.
		for x: float in [-1.0, 1.0]:
			for k in 2:
				A.flame(b, Vector3(x * 0.056, -0.09 + 0.018 * k, -0.02), Basis(Vector3(-x * 0.35, 0, -0.94).cross(Vector3.UP) * -1.0, Vector3.UP, Vector3(-x * 0.35, 0, -0.94)), 0.0, 0.75 - 0.3 * k, 0.08 + 0.002 * s, 0.036, [q.metal, q.edge] if k == 0 else [q.bloom, q.gem], null, -0.02, 0.0, "flame", k == 1 and s >= 13, 4)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.015, q.metal, 10, 0.004)
	T.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.012, 0.015, 0.01), q.gem, q.metal, "drop")
	for x: float in [-1.0, 1.0]:
		A.flame(b, Vector3(x * 0.007, 0, 0.026), Basis(Vector3.BACK, -x * 0.8), 0.0, 0.0, 0.026, 0.014, [q.metal, q.edge], null, 0.0, 0.0, "flame", false, 3)


## An amulet of blessed clay in a gold case, on its cord.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	for x: float in [-1.0, 1.0]:
		T.horn(b, T.curve([Vector3(x * 0.066, 0.09, 0.07), Vector3(x * 0.04, 0.05, 0.118), Vector3(0, 0.026, 0.128)], 2), [0.004, 0.004, 0.004, 0.004, 0.004], [q.metal, q.edge], false, 4)
	T.panel(b, Vector3(0, 0.034, 0.13), Basis.IDENTITY, 0.034, 0.028, [q.edge, q.metal], q.metal, "shield", 0.0, 0.16, 0.0, 0.0, 0.004, false, 4)
	T.jewel(b, Vector3(0, 0.018, 0.137), Basis.IDENTITY, Vector3(0.007, 0.009, 0.006), q.gem)
