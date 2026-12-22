extends RefCounted
## The defender's greatshields: a cellar door, an iron-bound pavise, then the castle's own
## gate on his arm: battlements along the top, a lit portcullis, towers at its flanks,
## spires and wards. The glacier, the jade cliff and heaven's bastion each build theirs, and
## the Guardian's wears the star of the four quarters. Handle at the origin, face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const D := preload("res://characters/regalia/defender_regalia.gd")


static func draws(rank: int) -> bool:
	return rank != Regalia.DRAGON


## The right half of the board, top to foot: a door, a pavise, a gate with a pointed foot.
static func _shape(g: int) -> Array:
	return K.outline(K.step(g, [
		[0, [Vector2(0, 0.46), Vector2(0.27, 0.46), Vector2(0.27, -0.46), Vector2(0, -0.46)]],
		[2, [Vector2(0, 0.5), Vector2(0.24, 0.48), Vector2(0.3, 0.42), Vector2(0.3, -0.36), Vector2(0.2, -0.48), Vector2(0, -0.52)]],
		[4, [Vector2(0, 0.52), Vector2(0.33, 0.52), Vector2(0.33, -0.28), Vector2(0.24, -0.44), Vector2(0, -0.58)]],
		[9, [Vector2(0, 0.54), Vector2(0.36, 0.54), Vector2(0.36, -0.26), Vector2(0.28, -0.44), Vector2(0, -0.64)]],
		[12, [Vector2(0, 0.55), Vector2(0.38, 0.55), Vector2(0.38, -0.2), Vector2(0.42, -0.3), Vector2(0.26, -0.5), Vector2(0, -0.7)]]]))


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := D.dress(p, rank)
	# Drawn at full size, carried a little smaller and lower: the hero looks over it.
	var made := StarGearArt._builder()
	_draw(made, q)
	var size: float = K.step(q.g, [[0, 0.86], [4, 0.82], [9, 0.76], [12, 0.74], [18, 0.75], [19, 0.77]])
	K.add(b, made, Transform3D(Basis.from_scale(Vector3(size, size, 1.0)), Vector3(0, K.step(q.g, [[0, -0.03], [4, -0.07], [9, -0.15], [12, -0.19]]), 0)))


static func _draw(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var field: Color = q.cape if g < 18 else q.plate
	var deep := field.darkened(0.3) if g < 18 else field.darkened(0.12)
	var line := _shape(g)
	var at := Vector3(0, 0.04, 0.1)
	F.block(b, Vector3(0, -0.03, 0.0), Basis.IDENTITY, Vector3(0.3, 0.06, 0.05), q.dark)
	var lining: Color = Color("6a4a32") if g < 4 else ((q.deep as Color).lerp(q.cape, 0.35) if g < 18 else (q.cape as Color).lerp(q.deep, 0.5))
	K.inside(b, at, line, plate.darkened(0.2) if g < 4 else trim, lining, plate, [[0.25, 0.22], [-0.28, 0.2]])
	if g < 4:
		# Planks bound in iron.
		var wood := Color("94663c") if g < 2 else Color("7d5636")
		K.board(b, at, Basis.IDENTITY, line, [[1.0, 0.0, plate.darkened(0.15)], [0.98, 0.045, plate.lightened(0.05)], [0.88, 0.05, plate], [0.88, 0.036, wood.darkened(0.1)], [0.4, 0.07, wood.lightened(0.06)], [0.0, 0.08, wood.lightened(0.12)]])
		for x in [-0.14, 0.0, 0.14]:
			F.block(b, at + Vector3(x, -0.4, 0.05), Basis.IDENTITY, Vector3(0.012, 0.8, 0.02), wood.darkened(0.4))
		for y in [0.26, -0.3]:
			F.block(b, at + Vector3(0, y, 0.05), Basis.IDENTITY, Vector3(0.54, 0.075, 0.04), plate)
			for x in [-0.2, 0.2]:
				K.boss(b, at + Vector3(x, y + 0.037, 0.07), Basis.IDENTITY, 0.026, 0.02, plate.lightened(0.25), 7)
		K.boss(b, at + Vector3(0, 0.02, 0.06), Basis.IDENTITY, 0.12, 0.08, plate.lightened(0.05), 12)
		if g >= 2:
			F.mark(b, at + Vector3(0, 0.02, 0.135), Basis.IDENTITY, 0.055, trim)
		return
	# The wall: a thick rim, courses of the field, a raised gate in the middle.
	K.board(b, at, Basis.IDENTITY, line, [[1.0, 0.0, trim.darkened(0.22)], [0.985, 0.055, trim.lightened(0.05)], [0.87, 0.08, trim.lightened(0.2)], [0.85, 0.05, trim.darkened(0.15)], [0.85, 0.05, deep], [0.5, 0.085, field], [0.0, 0.1, field.lightened(0.1)]])
	var wide: float = absf(line[1].x)
	# Battlements along the top.
	var top := 0.52 if g < 9 else 0.55
	var merlons: int = K.step(g, [[4, 3], [6, 5]])
	var tall: float = K.step(g, [[4, 0.07], [7, 0.09], [10, 0.1], [15, 0.11]])
	for k in merlons:
		var x := (float(k) / (merlons - 1) * 2.0 - 1.0) * (wide - 0.055)
		F.block(b, at + Vector3(x, top - 0.02, 0.03), Basis.IDENTITY, Vector3(0.11 if merlons == 5 else 0.15, tall, 0.1), trim if g < 10 else plate.lightened(0.05), 0.94)
	if g < 9:
		if g >= 6:
			# A plate shield under the mark, studs in the corners.
			K.board(b, at + Vector3(0, 0, 0.07), Basis.IDENTITY, K.outline([Vector2(0, 0.33), Vector2(0.24, 0.27), Vector2(0.25, -0.1), Vector2(0.15, -0.28), Vector2(0, -0.38)]), [[1.0, 0.0, trim.darkened(0.12)], [0.96, 0.03, trim.lightened(0.12)], [0.88, 0.03, trim], [0.88, 0.024, plate.darkened(0.08)], [0.0, 0.045, plate.lightened(0.12)]])
			for side in [-1.0, 1.0]:
				K.boss(b, at + Vector3(side * 0.24, 0.38, 0.055), Basis.IDENTITY, 0.032, 0.03, trim.lightened(0.1), 8)
				K.boss(b, at + Vector3(side * 0.22, -0.34, 0.05), Basis.IDENTITY, 0.032, 0.03, trim.lightened(0.1), 8)
		F.mark(b, at + Vector3(0, 0.02, 0.095 if g < 6 else 0.115), Basis.IDENTITY, 0.2 if g < 6 else 0.17, trim if g < 6 else q.cape, q.gem if g >= 6 else q.deep)
		return
	_gate(b, q, g, at + Vector3(0, -0.02, 0.09))
	_flanks(b, q, g, at, wide)
	if g >= 12:
		_foot(b, q, g, at)
	if g >= 18:
		K.arc(b, at + Vector3(0, 0.3, -0.02), Basis.IDENTITY, 0.5, 0.07, 0.03, -128.0, 128.0, trim, 24)
		for k in 9:
			var a := deg_to_rad(-100.0 + 25.0 * k)
			var dir := Vector3(sin(a), cos(a), 0)
			for face in [1.0, -1.0]:
				K.tuft(b, at + Vector3(0, 0.3, -0.02) + dir * 0.5, dir, Vector3(0, 0, face), 0.26 if k % 2 == 0 else 0.17, 0.1, trim, trim.lightened(0.55), 0.0, 0.0, false, 2)
	if g == 18:
		K.arc(b, at + Vector3(0, 0.3, -0.02), Basis.IDENTITY, 0.43, 0.03, 0.03, -128.0, 128.0, q.gem, 22, false, true)
	if g == 19:
		_quarters(b, q, at)


## The gate: an arch of plate round a glowing portcullis, a keystone jewel over it.
static func _gate(b: Dictionary, q: Dictionary, g: int, at: Vector3) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	var arch := K.outline([Vector2(0, 0.3), Vector2(0.1, 0.26), Vector2(0.17, 0.15), Vector2(0.18, -0.3), Vector2(0, -0.3)])
	var stone := plate.lightened(0.05) if g < 18 else (q.deep as Color).lerp(q.cape, 0.25)
	K.board(b, at, Basis.IDENTITY, arch, [[1.12, -0.02, trim.darkened(0.15)], [1.08, 0.045, trim.lightened(0.1)], [1.0, 0.05, trim], [1.0, 0.05, stone], [0.76, 0.055, stone.lightened(0.08)], [0.72, 0.02, stone.darkened(0.35)]], Vector2(0, -0.04))
	K.board(b, at + Vector3(0, 0, 0.02), Basis.IDENTITY, arch, [[0.73, 0.0, q.gem], [0.0, 0.004, (q.gem as Color).lightened(0.45)]], Vector2(0, -0.04), true)
	for x in [-0.075, 0.0, 0.075]:
		F.block(b, at + Vector3(x, -0.25, 0.03), Basis.IDENTITY, Vector3(0.02, 0.4 if x == 0.0 else 0.35, 0.016), q.dark)
	for y in [-0.14, 0.0]:
		F.block(b, at + Vector3(0, y, 0.032), Basis.IDENTITY, Vector3(0.24, 0.02, 0.014), q.dark)
	Tailor.jewel(b, at + Vector3(0, 0.27, 0.05), Basis.IDENTITY, Vector3(0.1, 0.1, 0.06), q.gem, trim, "square")
	# Corner studs of the wall.
	for side in [-1.0, 1.0]:
		for y in [0.34, -0.22]:
			K.boss(b, at + Vector3(side * 0.26, y, -0.02), Basis.IDENTITY, 0.035, 0.03, trim.lightened(0.1), 8)


## The towers at its flanks from the stars on, growing roofs, pennants, ice and jade.
static func _flanks(b: Dictionary, q: Dictionary, g: int, at: Vector3, wide: float) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	# The keep over the gate.
	var keep: float = K.step(g, [[9, 0.09], [11, 0.1], [13, 0.11], [18, 0.12]])
	var roof: float = K.step(g, [[9, 0.14], [11, 0.17], [12, 0.19], [13, 0.22], [15, 0.0], [17, 0.24], [18, 0.26], [19, 0.3]])
	var top := at + Vector3(0, 0.55, 0.02)
	F.turret(b, top, Basis.IDENTITY, keep, 0.15, plate.lightened(0.04), trim, q.gem, roof, q.roof, q.cape if g in [11, 12, 13] else null)
	if g == 15:
		F.crystal(b, top + Vector3(0, 0.1, 0), Vector3.UP, 0.4, 0.075, q.cape, Color("f4feff"))
		for side in [-1.0, 1.0]:
			F.crystal(b, top + Vector3(side * 0.05, 0.08, 0.02), Vector3(side * 0.45, 1, 0), 0.24, 0.05, plate, q.trim)
	if g < 10:
		return
	var r: float = K.step(g, [[10, 0.07], [12, 0.078], [15, 0.082], [19, 0.088]])
	var high: float = K.step(g, [[10, 0.62], [12, 0.74], [15, 0.8], [19, 0.84]])
	for side in [-1.0, 1.0]:
		var foot := at + Vector3(side * (wide + 0.02), 0.6 - high, 0.02)
		Tailor.turn(b, foot, Basis.IDENTITY, [Vector2(r, high), Vector2(r * 0.96, 0.12), Vector2(r * 1.15, 0.1), Vector2(r * 1.15, 0.04), Vector2(0.004, -0.14)], [plate, plate.darkened(0.1), trim, trim.darkened(0.12), trim.lightened(0.2)], 8)
		for y in [high * 0.3, high * 0.62]:
			F.block(b, foot + Vector3(0, y, r * 0.94), Basis.IDENTITY, Vector3(0.036, 0.09, 0.02), q.gem, 0.6, true)
		var up: float = roof * 0.85
		F.turret(b, foot + Vector3(0, high, 0), Basis.IDENTITY, r, 0.12, plate.lightened(0.04), trim, q.gem, up, q.roof, null, side)
		if g == 15:
			F.crystal(b, foot + Vector3(0, high + 0.06, 0), Vector3(side * 0.12, 1, 0), 0.32, 0.06, q.cape, Color("f4feff"))
			F.crystal(b, foot + Vector3(side * 0.04, high + 0.04, 0.02), Vector3(side * 0.7, 1, 0), 0.19, 0.04, plate, q.trim)


## Grown out of the lower edge: gold thorns, ice, jade.
static func _foot(b: Dictionary, q: Dictionary, g: int, at: Vector3) -> void:
	for side in [-1.0, 1.0]:
		var n: int = K.step(g, [[12, 1], [13, 2], [15, 3], [18, 3]])
		for k in n:
			var root := at + Vector3(side * (0.42 - 0.09 * k), -0.28 - 0.13 * k, 0.0)
			var dir: Vector3 = Vector3(side * (1.0 - 0.3 * k), -0.35 - 0.3 * k, 0)
			if q.ice and g != 18:
				F.crystal(b, root, dir, 0.27 - 0.04 * k, 0.05, q.roof, (q.gem as Color).lightened(0.4))
			else:
				for face in [1.0, -1.0]:
					K.tuft(b, root, dir.normalized(), Vector3(0, 0, face), 0.22 - 0.03 * k, 0.12, q.trim, (q.trim as Color).lightened(0.45), 0.2 * side * face, 0.0, false, 3)


## The star of the four quarters over the gate, and four ward shields hung round the wall.
static func _quarters(b: Dictionary, q: Dictionary, at: Vector3) -> void:
	var trim: Color = q.trim
	for k in 8:
		var a := TAU * k / 8.0
		var dir := Vector3(sin(a), cos(a), 0)
		var long := 0.26 if k % 2 == 0 else 0.15
		K.tuft(b, at + Vector3(0, -0.02, 0.17) + dir * 0.03, dir, Vector3(0, 0, 1), long, 0.1, trim, trim.lightened(0.5), 0.0, 0.0, false, 2)
	K.boss(b, at + Vector3(0, -0.02, 0.18), Basis.IDENTITY, 0.085, 0.05, q.deep, 10)
	Tailor.jewel(b, at + Vector3(0, -0.02, 0.22), Basis.IDENTITY, Vector3(0.1, 0.1, 0.06), q.gem, trim, "star")
	var line := K.outline([Vector2(0, 0.13), Vector2(0.05, 0.1), Vector2(0.11, 0.12), Vector2(0.1, 0.0), Vector2(0.06, -0.09), Vector2(0, -0.14)])
	for side in [-1.0, 1.0]:
		for y in [0.34, -0.3]:
			var spot := at + Vector3(side * (0.6 if y > 0.0 else 0.56), y, 0.04)
			K.board(b, spot, Basis(Vector3.UP, side * 0.25), line, [[1.0, 0.0, trim.darkened(0.12)], [0.94, 0.03, trim.lightened(0.15)], [0.76, 0.03, trim], [0.76, 0.03, q.deep], [0.0, 0.06, q.cape]])
			K.board(b, spot, Basis(Vector3.UP, side * 0.25 + PI), line, [[1.0, 0.0, trim], [0.0, 0.03, trim.darkened(0.15)]])
			Tailor.jewel(b, spot + Vector3(side * 0.012, 0, 0.055), Basis(Vector3.UP, side * 0.25), Vector3(0.06, 0.08, 0.04), q.gem, null, "star")
