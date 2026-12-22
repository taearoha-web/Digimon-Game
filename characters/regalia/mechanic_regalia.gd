extends RefCounted
## The mechanic's regalia: the steam-forge engineer. A leather greatcoat over a steel
## cuirass with a glowing reactor geared into the breast, a forge apron, geared shoulder
## engines whose exhausts rise behind the arms, goggles on the brow and a cog of the
## great clockwork turning into a crown; from an apprentice's canvas at Lv.1 to
## Vishvakarman, the maker of the gods, in the Chatur set.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")

## The plain tiers: coat, second leather, steel, brass, glow.
const PLAIN := [
	[Color("8a6844"), Color("5c4230"), Color("868c92"), Color("a88456"), Color("ffb060")],
	[Color("6a5a40"), Color("8a4a26"), Color("9aa2aa"), Color("b8873a"), Color("ff9a40")],
	[Color("34527c"), Color("7a4a2a"), Color("a8b6c4"), Color("d0a040"), Color("ffb04a")],
	[Color("3f5a34"), Color("6e4426"), Color("aab0b4"), Color("d8a840"), Color("ffc060")],
	[Color("7c2a1a"), Color("3a2018"), Color("9a9490"), Color("d89038"), Color("ff6a1a")],
	[Color("4a3468"), Color("38241c"), Color("b0b0c0"), Color("dca848"), Color("8ae8ff")],
	[Color("26365e"), Color("6a3a20"), Color("a8b4c8"), Color("e0a83c"), Color("7ad0ff")],
	[Color("8a4a22"), Color("3c2620"), Color("d8d2c4"), Color("e8b044"), Color("ffd060")],
	[Color("5a1e20"), Color("2c1c1a"), Color("a4a4ae"), Color("ecaa3c"), Color("ff8a30")],
	[Color("6e3a1a"), Color("2a1a16"), Color("ccd0d8"), Color("f0b03c"), Color("ff8a20")],
]


static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"s": A.stage(rank), "coat": Color("6e3a1a"), "hide": Color("2e1c16"), "steel": Color("b8bec8"), "metal": Color("f0ac3a"), "gem": p.get("gem", p.get("glow", Color.WHITE))}
	match rank:
		0:
			q.merge({"coat": Color("2c5a3c"), "hide": Color("5c351c"), "steel": Color("b4beb8"), "gem": Color("7affc8")}, true)
		1:
			q.merge({"coat": Color("28487c"), "hide": Color("5a3a28"), "steel": Color("d4e2f0"), "metal": Color("dca44a"), "gem": Color("6ae0ff")}, true)
		2:
			q.merge({"coat": Color("7a2c14"), "hide": Color("24202c"), "steel": Color("c0c4d0"), "metal": Color("f4ac38"), "gem": Color("ff7a1e")}, true)
		3:
			q.merge({"coat": Color("4a2a6e"), "hide": Color("241a30"), "steel": Color("d2c8e0"), "metal": Color("f4b444"), "gem": Color("e08aff")}, true)
		Regalia.DIVINE:
			q.merge({"coat": Color("7a4014"), "hide": Color("2a1810"), "steel": Color("ece4d4"), "metal": Color("ffbc38"), "gem": Color("ff8a20")}, true)
		Regalia.SET:
			q.merge({"coat": Color("9a4a14"), "hide": Color("2a2024"), "steel": Color("6e7684"), "metal": Color("ffb23a"), "gem": Color("ff8a24")}, true)
		Regalia.SKY:
			q.merge({"coat": Color("2e6a94"), "hide": Color("23384c"), "steel": Color("dcecf4"), "metal": Color("f0c468"), "gem": Color("7affea")}, true)
		Regalia.HEAVEN:
			q.merge({"coat": Color("fff6e4"), "hide": Color("c8742a"), "steel": Color("fffaf0"), "metal": Color("f4b43c"), "gem": Color("40ecb0")}, true)
		Regalia.DRAGON:
			q.merge({"coat": Color("0e6a56"), "hide": Color("0c3a34"), "steel": Color("4ac8a4"), "metal": Color("f4b83c"), "gem": p.get("glow", Color.WHITE)}, true)
		Regalia.CHATUR:
			q.merge({"coat": Color("5a3012"), "hide": Color("241508"), "steel": Color("f6e8cc"), "metal": Color("ffbe2c"), "gem": Color("ff9a2a")}, true)
	if rank >= Regalia.PLAIN:
		var row: Array = PLAIN[rank - Regalia.PLAIN]
		q.merge({"coat": row[0], "hide": row[1], "steel": row[2], "metal": row[3], "gem": row[4]}, true)
	q["edge"] = (q.metal as Color).lerp(Color("fff2c0"), 0.45)
	q["deep"] = (q.coat as Color).darkened(0.3) if rank != Regalia.HEAVEN else Color("ecd8b0")
	q["shade"] = (q.steel as Color).darkened(0.32) if rank != Regalia.HEAVEN else Color("e8cf96")
	q["pipe"] = (q.metal as Color).lerp(Color("b85a24"), 0.45) if rank != Regalia.HEAVEN else q.metal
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


## An exhaust pipe along [param path] with a flared brass mouth, fire in it when lit.
static func exhaust(b: Dictionary, path: Array, r: float, q: Dictionary, lit: bool) -> void:
	var radii := []
	for k in path.size():
		radii.append(r)
	T.horn(b, path, radii, [q.pipe, q.pipe, q.metal], false, 7)
	var end: Vector3 = path[-1]
	var up := (end - (path[-2] as Vector3)).normalized()
	var x := up.cross(Vector3.BACK if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var B := Basis(x, up, x.cross(up))
	T.turn(b, end, B, [Vector2(r * 0.9, r * 0.9), Vector2(r * 1.6, r * 1.1), Vector2(r * 1.5, 0.0), Vector2(r * 0.95, -r * 0.7)], [q.edge, q.metal, q.metal], 8)
	if lit:
		T.horn(b, [end + up * r * 0.5, end + up * r * 1.8, end + up * r * 3.2, end + up * r * 5.4], [r * 0.95, r * 1.15, r * 0.7, 0.0], [q.gem, q.gem, (q.gem as Color).lightened(0.55)], true, 6)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.008)
	# The coat, open over the breast.
	var gap := 40.0 if s < 6 else 48.0
	A.shell(b, mid, I, [Vector3(0.076, 0.088, 0.066), Vector3(0.122, 0.054, 0.096), Vector3(0.133, 0.0, 0.107), Vector3(0.13, -0.06, 0.107), Vector3(0.13, -0.115, 0.107)], gap, 360 - gap, [q.coat, q.coat, q.deep], q.hide if s < 2 else q.metal, null, 14, 0.009)
	# What it opens on: a leather bib, then a steel cuirass.
	if s < 4:
		A.shell(b, mid, I, [Vector3(0.09, 0.062, 0.092), Vector3(0.122, 0.03, 0.104), Vector3(0.126, -0.05, 0.106), Vector3(0.126, -0.115, 0.108)], -40, 40, [(q.hide as Color).lightened(0.08), q.hide], q.metal if s >= 1 else null, null, 8, 0.007)
	else:
		T.plate(b, Vector3(0, 0.012, -0.004), I, Vector3(0.128, 0.09, 0.124), 62, 52, -46, [q.steel, q.steel, q.shade], q.metal, 14, 0.05, 0.13, 0.0, false, 10, 5)
		A.shell(b, mid, I, [Vector3(0.124, -0.04, 0.111), Vector3(0.127, -0.078, 0.113), Vector3(0.127, -0.115, 0.111)], -46, 46, [q.shade, q.steel, q.shade], null, null, 8)
	# Braces over the shoulders, buckled.
	if s < 9:
		for x: float in [-1.0, 1.0]:
			T.panel(b, Vector3(x * 0.066, 0.08, 0.077), Basis(Vector3.BACK, -x * 0.1) * Basis(Vector3.RIGHT, -0.32), 0.12, 0.028, [q.hide, (q.hide as Color).lightened(0.12)], null, "flat", 0.0, 0.1, 0.0, 0.0, 0.0, false, 3)
			T.jewel(b, Vector3(x * 0.064, 0.044, 0.099), Basis(Vector3.RIGHT, -0.3), Vector3(0.019, 0.015, 0.006), q.edge, null, "square") if s >= 6 else A.ball(b, Vector3(x * 0.064, 0.044, 0.097), I, Vector3(0.012, 0.012, 0.006), [q.metal], false, 6, 3)
	# The heart: a gear, then a reactor in a ring of cogs with pipes over the shoulders.
	if s >= 2:
		var c := Vector3(0, -0.004, 0.122)
		var r := 0.032 + 0.0014 * s
		if s >= 5:
			A.gear(b, c, Basis(Vector3.RIGHT, -0.08), r, 0.016, 10, q.metal, q.hide, null)
			T.jewel(b, c + Vector3(0, 0, 0.01), I, Vector3(r * 0.52, r * 0.52, 0.014), q.gem, q.edge)
		else:
			A.gear(b, c, Basis(Vector3.RIGHT, -0.08), r, 0.014, 8, q.metal, q.hide, null)
		if s >= 9:
			for x: float in [-1.0, 1.0]:
				A.gear(b, c + Vector3(x * (r + 0.02), -0.03, -0.01), Basis(Vector3.UP, x * 0.4) * Basis(Vector3.BACK, 0.3), r * 0.55, 0.012, 7, q.pipe, q.hide, null)
		if s >= 7:
			for x: float in [-1.0, 1.0]:
				var pipe := T.curve([c + Vector3(x * r * 0.75, r * 0.6, -0.002), Vector3(x * 0.07, 0.062, 0.1), Vector3(x * 0.084, 0.098, 0.02), Vector3(x * 0.07, 0.06, -0.105)], 3)
				var radii := []
				radii.resize(pipe.size())
				radii.fill(0.0105 if s < 13 else 0.013)
				T.horn(b, pipe, radii, [q.pipe, q.metal, q.pipe], false, 6)
	# A high riveted collar.
	if s >= 3:
		var tall := 0.03 + 0.0024 * minf(s, 14.0)
		A.shell(b, Vector3(0, 0, -0.012), I, [Vector3(0.098, 0.082 + tall, 0.088), Vector3(0.082, 0.082, 0.07), Vector3(0.1, 0.066, 0.086)], 52, 308, [q.coat, q.coat, q.hide], q.metal if s >= 4 else q.hide, q.hide if s != 18 else q.coat, 12, 0.008)
	# The boiler on the back.
	if s >= 5:
		var at := Vector3(0, 0.0, -0.122)
		var R := 0.034 + 0.0008 * s
		T.turn(b, at, Basis(Vector3.BACK, PI * 0.5), [Vector2(0.0, 0.088), Vector2(R * 0.8, 0.08), Vector2(R, 0.062), Vector2(R, -0.062), Vector2(R * 0.8, -0.08), Vector2(0.0, -0.088)], [q.metal, q.steel, q.steel, q.metal], 10)
		for x: float in [-0.045, 0.0, 0.045]:
			A.band(b, at + Vector3(x, 0, 0), Basis(Vector3.BACK, PI * 0.5), Vector2(R + 0.003, R + 0.003), 0.013, q.metal, 10, 0.004)
		if s >= 8:
			A.gear(b, at + Vector3(0, 0, -R), Basis(Vector3.UP, PI), 0.036 + 0.0008 * s, 0.016, 10, q.metal, q.hide, q.gem)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.004)
	var hem := -0.02 - 0.009 * minf(s, 14.0)
	# The coat's skirts, a slit behind; from the champion's on they swing in two long tails.
	if s >= 1:
		var wide := 0.166 + 0.0016 * minf(s, 14.0)
		var cut := [Vector3(0.137, 0.1, 0.109), Vector3(0.151, 0.045, 0.124), Vector3(wide, lerpf(0.045, hem, 0.6), wide - 0.026), Vector3(wide + 0.008, hem, wide - 0.014)]
		for x: float in [1.0, -1.0]:
			A.shell(b, mid, I, cut, x * (54.0 if s < 9 else 72.0), x * 177.0, [q.coat, q.coat, q.deep], q.hide if s < 2 else q.metal, q.hide if s != 18 else q.deep, 9, 0.01, 2.0, 0.006)
	# The forge apron.
	var long := 0.1 + 0.008 * minf(s, 14.0)
	var turn := Basis(Vector3.RIGHT, -0.14)
	var leather := [(q.hide as Color).lightened(0.12), (q.hide as Color).lightened(0.04), q.hide]
	T.panel(b, Vector3(0, 0.09, 0.116), turn, long, 0.104 + 0.001 * s, leather, q.metal if s >= 2 else null, "shield" if s < 9 else "point", 0.012, 0.16, 0.0, 0.0, 0.008, false, 6)
	if s >= 4:
		A.gear(b, Vector3(0, 0.096 - long * 0.46, 0.142 + long * 0.08), turn, 0.024 + 0.0008 * s, 0.01, 8, q.metal, q.coat, null)
	# Steel tassets on the thighs.
	if s >= 6:
		for x: float in [-1.0, 1.0]:
			for k in 1 if s < 10 else 2:
				var out := Basis(Vector3.UP, x * 0.98)
				T.panel(b, mid + Vector3(0, 0.09 - 0.045 * k, 0) + out * Vector3(0, 0, 0.128 + 0.01 * k), out * Basis(Vector3.RIGHT, -0.22), 0.085 + 0.002 * s, 0.094 - 0.006 * k, [q.steel, q.steel, q.shade], q.metal, "shield", 0.01, 0.18, 0.006, 0.0, 0.008, false, 5)
	# Belt, pouches and tools.
	A.band(b, Vector3(0, 0.093, -0.004), I, Vector2(0.141, 0.113), 0.042, q.hide if s != 18 else q.metal, 16, 0.009)
	if s >= 4 and s != 18:
		A.band(b, Vector3(0, 0.114, -0.004), I, Vector2(0.141, 0.113), 0.01, q.metal, 16, 0.009)
	for x: float in [-1.0, 1.0] if s >= 1 else [1.0]:
		var out := Basis(Vector3.UP, x * 1.62)
		var bag := mid + Vector3(0, 0.07, 0) + out * Vector3(0, 0, 0.158)
		var hide: Color = (q.hide as Color).lightened(0.16) if s != 18 else q.hide
		T.plate(b, bag, out, Vector3(0.036, 0.038, 0.026), 95, 80, -80, [hide, hide, hide.darkened(0.25)], null, 0.0, 0.0, 0.0, 0.0, false, 6, 4)
		T.panel(b, bag + Vector3(0, 0.03, 0) + out * Vector3(0, 0, 0.016), out * Basis(Vector3.RIGHT, -0.25), 0.04, 0.066, [hide.lightened(0.1), hide], q.metal if s >= 3 else null, "shield", 0.0, 0.1, 0.0, 0.0, 0.004, false, 3)
	if s >= 3:
		# A spanner on the left hip.
		var at := Vector3(0.112, 0.07, 0.092)
		var B := Basis(Vector3.UP, 0.85) * Basis(Vector3.BACK, 0.3)
		T.horn(b, [at + B * Vector3(0, 0.03, 0), at + B * Vector3(0, -0.075, 0)], [0.009, 0.009], [q.steel, q.shade], false, 5)
		A.cog_ring(b, at + B * Vector3(0, 0.046, 0), B, 0.022, 0.012, 0.012, 3, 0.004, q.steel)
	# Pistons at the hips, venting.
	if s >= 12:
		for x: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, x * 2.2)
			var root := mid + Vector3(0, 0.085, 0) + out * Vector3(0, 0, 0.13)
			exhaust(b, T.curve([root, root + out * Vector3(0, 0.012, 0.05), root + out * Vector3(0, -0.03, 0.09 + 0.002 * s)], 2), 0.014, q, s >= 13)
	var face := Vector3(0, 0.094, 0.122)
	if s < 3:
		T.jewel(b, face, I, Vector3(0.024, 0.02, 0.008), q.metal, null, "square") if s >= 1 else A.ball(b, face, I, Vector3(0.02, 0.017, 0.008), [q.metal], false, 4, 3)
		return
	A.gear(b, face, I, 0.031 + 0.0009 * s, 0.018, 10, q.metal, q.hide, q.gem if s >= 5 else null)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var out := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.5)
	var at := Vector3(side * 0.004, 0.0, 0)
	var r := 0.058 + 0.0014 * s
	if s < 2:
		# An apprentice's leather cap.
		T.plate(b, at, out, Vector3(r, r * 0.94, r) * 1.05, 88, 86, 4, [(q.hide as Color).lightened(0.12), q.hide], q.metal if s == 1 else q.coat, 10, 0.0, 0.16, 0.05, false, 8, 3)
		return
	if s >= 6:
		T.plate(b, at + Vector3(side * 0.018, -0.03, 0), out, Vector3(r, r * 0.9, r) * 1.12, 82, 44, -20, [q.steel, q.shade], q.metal, 8, 0.0, 0.2, 0.1, false, 8, 3)
	if s >= 11:
		T.plate(b, at + Vector3(side * 0.028, -0.054, 0), out, Vector3(r, r * 0.86, r) * 1.12, 74, 30, -26, [q.coat, q.deep], q.metal, 8, 0.0, 0.2, 0.12, false, 8, 3)
	T.plate(b, at, out, Vector3(r * 1.12, r, r * 1.12), 98, 88, 2, [q.steel, q.steel, q.shade], q.metal, 6, 0.0, 0.18, 0.07, false, 10, 4)
	# The great cog on the shoulder.
	if s >= 3:
		var cog := out * Basis(Vector3.RIGHT, -0.62)
		var hub := at + cog.z * r * 1.12
		A.gear(b, hub, cog, 0.03 + 0.0014 * s, 0.018, 9 if s < 10 else 11, q.metal, q.hide, q.gem if s >= 5 else null)
	# Its engine: exhausts rising behind the arm, one then two then three.
	if s >= 7:
		var n := 1 if s < 9 else (2 if s < 15 else 3)
		for k in n:
			var root := at + Vector3(side * (0.004 + 0.03 * k), r * 0.62 - 0.014 * k, -0.034 - 0.004 * k)
			var tall := 0.075 + 0.0055 * (s - 7) - 0.022 * k
			exhaust(b, T.curve([root, root + Vector3(side * 0.02, tall * 0.45, -0.034), root + Vector3(side * (0.034 + 0.012 * k), tall, -0.036)], 3), 0.0155 + 0.0003 * s, q, s >= 9)
	if s >= 13:
		# Blades of steel round the outer rim, like the teeth of a greater wheel.
		var teeth := 3 if s < 17 else 5
		for k in teeth:
			var u := k - (teeth - 1) * 0.5
			var yaw := side * (PI * 0.5 - u * 0.52)
			A.flame(b, at + Basis(Vector3.UP, yaw) * Vector3(0, r * 0.2, r * 1.05), Basis.IDENTITY, yaw, 1.1, 0.07 + 0.003 * (s - 13) - 0.008 * absf(u), 0.048, [q.metal, q.edge], null, -0.02, 0.0, "point", false, 4)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var lean := Basis(Vector3.RIGHT, -0.16)
	var at := Vector3(-0.004, 0.214, -0.01)
	var r := Vector2(0.178, 0.179)
	# The strap of the goggles; steel bound in brass from the uniform on.
	if s < 6:
		A.band(b, at, lean, r, 0.03, q.hide, 20, 0.008)
	else:
		A.shell(b, at, lean, [Vector3(r.x, 0.03, r.y), Vector3(r.x + 0.01, 0.024, r.y + 0.01), Vector3(r.x + 0.007, 0.014, r.y + 0.007), Vector3(r.x + 0.007, -0.014, r.y + 0.007), Vector3(r.x + 0.01, -0.022, r.y + 0.01), Vector3(r.x, -0.028, r.y)], 0, 360, [q.edge, q.metal, q.hide if s < 9 or s == 18 else q.steel, q.hide if s < 9 or s == 18 else q.steel, q.metal, q.metal], null, null, 18)
	# The goggles, pushed up on the brow.
	var lens: float = 0.036 + 0.0006 * s
	for x: float in [-1.0, 1.0]:
		var B := lean * Basis(Vector3.UP, x * 0.27) * Basis(Vector3.RIGHT, -0.12)
		var c := at + lean * Vector3(x * 0.05, 0.012, r.y - 0.004)
		var tube := B * Basis(Vector3.RIGHT, PI * 0.5)
		T.turn(b, c, tube, [Vector2(lens * 0.74, 0.034), Vector2(lens * 1.0, 0.036), Vector2(lens * 1.08, 0.024), Vector2(lens * 0.94, 0.012), Vector2(lens * 0.94, -0.012)], [q.edge, q.metal, q.metal, q.hide], 12)
		T.jewel(b, c + B.z * 0.022, B, Vector3(lens * 0.8, lens * 0.8, 0.012), q.gem)
	A.band(b, at + lean * Vector3(0, 0.012, r.y + 0.012), lean * Basis(Vector3.BACK, PI * 0.5), Vector2(0.007, 0.007), 0.024, q.metal, 6, 0.0)
	if s >= 4:
		# Ear-cups: a cog each side.
		for x: float in [-1.0, 1.0]:
			var B := Basis(Vector3.UP, x * PI * 0.5)
			var c := at + lean * Vector3(x * (r.x + 0.01), -0.006, 0.0)
			A.gear(b, c, B, 0.036 + 0.0012 * s, 0.022, 9, q.metal, q.hide, q.gem if s >= 9 else null)
			if s >= 10:
				# An aerial blade swept up and back.
				for k in 1 if s < 12 else 2:
					var sweep := Basis(Vector3(0, 0, -x), Vector3.UP, Vector3(x, 0, 0))
					A.flame(b, c + Vector3(x * 0.012, 0.01, -0.01 - 0.02 * k), sweep * Basis(Vector3.BACK, -x * (0.32 + 0.42 * k)), 0.0, 0.24, 0.13 + 0.006 * (s - 10) - 0.02 * k, 0.044, [q.steel, q.edge] if k == 0 else [q.coat, q.metal], q.metal, 0.0, 0.0, "point", false, 4)
	# The cog crown standing over the brow behind the goggles.
	if s >= 6:
		var n := 5 if s < 9 else (7 if s < 15 else 9)
		var span := 30.0 * (n - 1) * (1.0 if n < 9 else 0.9)
		for k in n:
			var u := absf(k - (n - 1) * 0.5) / ((n - 1) * 0.5)
			var a := deg_to_rad(lerpf(-span * 0.5, span * 0.5, float(k) / (n - 1)))
			var tall := (0.05 + 0.0052 * (s - 6)) * (1.25 - 0.45 * u)
			var root := at + lean * Vector3(sin(a) * r.x, 0.022, cos(a) * r.y)
			# Square teeth like a gear's, inlaid.
			A.flame(b, root, lean, a, -0.12 + 0.1 * u, tall, 0.056, [q.metal, q.metal, q.edge], null, 0.0, 0.0, "flat" if s < 9 else "shield", false, 3)
			if s >= 9:
				A.flame(b, root + lean * Basis(Vector3.UP, a) * Vector3(0, tall * 0.1, 0.008), lean, a, -0.12 + 0.1 * u, tall * 0.62, 0.026, [q.gem, (q.gem as Color).lightened(0.4)] if s >= 13 else [q.coat, q.coat], null, 0.0, 0.0, "shield", s >= 13, 3)
	# The great wheel of the clockwork floating behind the head.
	if s >= 12:
		var c := at + lean * Vector3(0, 0.13 + 0.005 * (s - 12), -0.15)
		var wide := 0.15 + 0.0095 * (s - 12)
		A.cog_ring(b, c, lean, wide, 0.03, 0.02, 14 if s < 15 else 16, 0.026, q.metal)
		if s >= 13:
			A.halo(b, c, lean * Basis(Vector3.RIGHT, PI * 0.5), Vector2(wide - 0.044, wide - 0.044), 0.011, q.gem, true, 24)
		if s >= 15:
			# Spokes of light and a second wheel.
			for k in 8:
				var a := TAU * (k + 0.5) / 8.0
				A.flame(b, c + lean * Vector3(sin(a), cos(a), 0) * (wide + 0.02), lean * Basis(Vector3.BACK, -a), 0.0, 0.0, (0.07 if k % 2 == 0 else 0.1) + 0.006 * (s - 15), 0.04, [q.metal, q.edge] if k % 2 == 1 else [q.gem, (q.gem as Color).lightened(0.4)], null, 0.0, 0.0, "point", k % 2 == 0, 3)
	if s >= 17:
		# The maker's spire: a tower of cogs over the brow.
		var c := at + lean * Vector3(0, 0.14, -0.03)
		var k := 0.82 + 0.09 * (s - 17)
		T.turn(b, c, lean, [Vector2(0.0, 0.2) * k, Vector2(0.014, 0.13) * k, Vector2(0.03, 0.115) * k, Vector2(0.024, 0.1) * k, Vector2(0.05, 0.07) * k, Vector2(0.04, 0.05) * k, Vector2(0.08, 0.012) * k, Vector2(0.094, -0.016) * k], [q.gem, q.edge, q.metal, q.pipe, q.metal, q.pipe, q.metal, q.metal], 10)
		T.jewel(b, c + lean * Vector3(0, 0.026 * k, 0.074 * k), lean * Basis(Vector3.RIGHT, -0.5), Vector3(0.018, 0.022, 0.014), q.gem, q.edge, "drop")


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	# Heavy work boots.
	A.shell(b, Vector3.ZERO, I, [Vector3(0.067, 0.004, 0.07), Vector3(0.061, -0.03, 0.065), Vector3(0.059, -0.08, 0.066), Vector3(0.062, -0.118, 0.074)], 0, 360, [q.hide, (q.hide as Color).lightened(0.08), q.hide], q.metal if s >= 2 else q.coat, null, 12, 0.012)
	for y: float in [-0.04, -0.085]:
		A.band(b, Vector3(0, y, 0), I, Vector2(0.063, 0.069), 0.014, q.coat if s < 4 else q.metal, 12, 0.006)
	if s < 3:
		return
	T.plate(b, Vector3(0, -0.05, 0.004), I, Vector3(0.068, 0.084, 0.074), 58, 44, -44, [q.steel, q.steel, q.shade], q.metal, 8, 0.05, 0.16, 0.0, false, 8, 4)
	# A toecap of steel.
	T.plate(b, Vector3(0, -0.146, 0.038), I, Vector3(0.05, 0.05, 0.078), 84, 74, 0, [q.steel, q.shade], q.metal, 0.0, 0.0, 0.2, 0.0, false, 8, 3)
	if s >= 5:
		A.gear(b, Vector3(0, 0.0, 0.074), Basis(Vector3.RIGHT, -0.15), 0.026 + 0.0008 * s, 0.014, 8, q.metal, q.hide, q.gem if s >= 9 else null)
	if s >= 9:
		# Heel jets.
		for x: float in [-1.0, 1.0]:
			var root := Vector3(x * 0.05, -0.09, -0.03)
			exhaust(b, [root, root + Vector3(x * 0.014, 0.022, -0.026), root + Vector3(x * 0.022, 0.056 + 0.001 * s, -0.04)], 0.0115, q, s >= 11)
	if s >= 15:
		for x: float in [-1.0, 1.0]:
			A.flame(b, Vector3(x * 0.05, -0.02, 0.03), I, x * 0.95, 0.3, 0.065 + 0.0015 * s, 0.04, [q.metal, q.edge], null, -0.01, 0.0, "point", false, 4)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.015, q.steel, 10, 0.004)
	A.gear(b, Vector3(0, 0, 0.026), Basis.IDENTITY, 0.018, 0.009, 7, q.metal, q.hide, q.gem)


## A pressure gauge on a chain.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	for x: float in [-1.0, 1.0]:
		T.horn(b, T.curve([Vector3(x * 0.062, 0.094, 0.068), Vector3(x * 0.036, 0.07, 0.11), Vector3(0, 0.054, 0.124)], 2), [0.0036, 0.0036, 0.0036, 0.0036, 0.0036], [q.metal, q.edge], false, 4)
	var c := Vector3(0, 0.05, 0.126)
	A.gear(b, c, Basis(Vector3.RIGHT, -0.2), 0.016, 0.008, 7, q.steel, q.hide, q.gem)
