extends RefCounted
## The warrior's shields: a planked buckler, a red heater with the lion's crown, then the
## lion himself looking out of it under a crowned rim, his mane growing round the board
## until it burns. The handle at the origin, the face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")


static func draws(rank: int) -> bool:
	return rank != Regalia.DRAGON


static func _shape(g: int) -> Array:
	if g < 3:
		var out := []
		for k in 20:
			var a := TAU * k / 20.0
			out.append(Vector2(sin(a), cos(a)) * (0.42 + 0.03 * g))
		return out
	var half: Array = K.step(g, [
		[3, [Vector2(0, 0.52), Vector2(0.28, 0.5), Vector2(0.45, 0.46), Vector2(0.45, 0.05), Vector2(0.3, -0.32), Vector2(0, -0.56)]],
		[6, [Vector2(0, 0.62), Vector2(0.2, 0.52), Vector2(0.5, 0.56), Vector2(0.5, 0.05), Vector2(0.32, -0.36), Vector2(0, -0.62)]],
		[9, [Vector2(0, 0.72), Vector2(0.22, 0.52), Vector2(0.56, 0.64), Vector2(0.52, 0.06), Vector2(0.36, -0.36), Vector2(0, -0.68)]],
		[11, [Vector2(0, 0.78), Vector2(0.2, 0.54), Vector2(0.6, 0.7), Vector2(0.5, 0.2), Vector2(0.56, -0.08), Vector2(0.32, -0.42), Vector2(0, -0.74)]],
		[15, [Vector2(0, 0.8), Vector2(0.22, 0.54), Vector2(0.64, 0.74), Vector2(0.5, 0.24), Vector2(0.6, -0.08), Vector2(0.34, -0.42), Vector2(0, -0.78)]]])
	return K.outline(half, 2)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := W.dress(p, rank)
	var g: int = q.g
	var trim: Color = q.trim
	var field: Color = q.cape if g != 18 else Color("fff6e6")
	if g == 13:
		field = q.plate
	var line := _shape(g)
	var at := Vector3(0, 0.05, 0.1)
	# The handle and the back.
	StarGearArt._part(b, MeshKit.box(), q.dark, Vector3(0, 0, 0.0), Vector3(0.3, 0.06, 0.06))
	K.inside(b, at, line, trim if g >= 3 else (q.plate as Color) if g > 0 else Color("8d959e"), Color("6a4a32") if g < 9 else (q.wine as Color).lerp(q.cape, 0.3), q.plate if g > 0 else Color("8d959e"), [[0.22, 0.28], [-0.16, 0.26]])
	if g >= 9:
		_rim(b, q, g, at)
	if g < 3:
		var wood := Color("9a6a3c")
		K.board(b, at, Basis.IDENTITY, line, [[1.0, 0.0, q.plate if g > 0 else Color("8d959e")], [0.97, 0.05, q.plate if g > 0 else Color("9aa2ac")], [0.84, 0.06, Color("aab2bc")], [0.84, 0.05, wood if g < 2 else field], [0.4, 0.09, wood.lightened(0.12) if g < 2 else field.lightened(0.06)], [0.0, 0.1, wood.lightened(0.2) if g < 2 else field.lightened(0.1)]])
		if g < 2:
			for x in [-0.2, 0.0, 0.2]:
				StarGearArt._part(b, MeshKit.box(), wood.darkened(0.3), at + Vector3(x, 0, 0.073 - 0.4 * x * x), Vector3(0.014, 0.66 - 1.6 * x * x, 0.02))
		K.boss(b, at + Vector3(0, 0, 0.085), Basis.IDENTITY, 0.13, 0.07, Color("aab2bc") if g < 2 else trim, 10)
		return
	var deep := field.darkened(0.3)
	K.board(b, at, Basis.IDENTITY, line, [[1.0, 0.0, trim.darkened(0.2)], [0.985, 0.045, trim.lightened(0.05)], [0.86, 0.075, trim.lightened(0.2)], [0.83, 0.052, trim.darkened(0.15)], [0.83, 0.052, deep], [0.6, 0.1, field.darkened(0.08)], [0.3, 0.13, field.lightened(0.08)], [0.0, 0.14, field.lightened(0.12)]], Vector2(0, 0.04))
	if g < 9:
		# A gold pale and the lion's crown.
		if g >= 5:
			K.board(b, at + Vector3(0, 0, 0.09), Basis.IDENTITY, K.outline([Vector2(0, 0.42), Vector2(0.05, 0.36), Vector2(0.05, -0.26), Vector2(0, -0.44)]), [[1.0, 0.0, trim.darkened(0.1)], [0.5, 0.05, trim]])
			K.boss(b, at + Vector3(0, 0.05, 0.11), Basis.IDENTITY, 0.2, 0.04, trim.darkened(0.08), 14)
		W.mark(b, at + Vector3(0, 0.06, 0.13 if g < 5 else 0.14), Basis.IDENTITY, 0.17, trim.lightened(0.08) if g < 5 else (q.plate as Color).lightened(0.2))
		if g >= 7:
			Tailor.jewel(b, at + Vector3(0, 0.02, 0.185), Basis.IDENTITY, Vector3(0.05, 0.06, 0.04), q.gem, trim, "drop")
		return
	var s: float = K.step(g, [[9, 0.29], [11, 0.31], [13, 0.33], [15, 0.34], [19, 0.38]])
	W.lion(b, at + Vector3(0, 0.07, 0.17), Basis.IDENTITY, s, q, 1 if g < 11 else 2)
	Tailor.jewel(b, at + Vector3(0, -0.4, 0.09), Basis(Vector3.RIGHT, 0.15), Vector3(0.05, 0.075, 0.04), q.gem, trim, "drop")
	if g >= 17:
		_wings(b, q, g, at)
	if g >= 12:
		for side in [-1.0, 1.0]:
			Tailor.jewel(b, at + Vector3(side * 0.42, 0.42, 0.07), Basis.IDENTITY, Vector3(0.035, 0.05, 0.03), q.gem, trim, "drop")


## What stands behind the board from the champion's on: blades at its corners, then rays or
## a burning mane all round.
static func _rim(b: Dictionary, q: Dictionary, g: int, at: Vector3) -> void:
	var trim: Color = q.trim
	var list: Array = K.step(g, [
		[9, [[0, 0.2]]],
		[10, [[0, 0.24], [52, 0.2]]],
		[11, [[0, 0.26], [50, 0.24], [105, 0.18]]],
		[12, [[0, 0.28], [28, 0.2], [52, 0.26], [105, 0.22], [140, 0.18]]],
		[13, [[0, 0.3], [28, 0.24], [52, 0.3], [84, 0.22], [110, 0.24], [142, 0.2]]],
		[15, [[0, 0.32], [26, 0.26], [50, 0.32], [76, 0.24], [102, 0.28], [128, 0.24], [154, 0.2]]],
		[18, [[0, 0.36], [24, 0.28], [48, 0.36], [72, 0.28], [98, 0.34], [124, 0.28], [150, 0.26]]],
		[19, [[0, 0.42], [24, 0.32], [48, 0.42], [72, 0.32], [98, 0.4], [124, 0.32], [150, 0.3]]]])
	for item in list:
		for side in ([1.0] if int(item[0]) == 0 else [-1.0, 1.0]):
			var a: float = deg_to_rad(float(item[0])) * side
			var dir := Vector3(sin(a), cos(a), 0)
			var from := at + Vector3(dir.x * 0.48, dir.y * (0.56 if dir.y > 0.0 else 0.5) + 0.02, 0.02)
			var root: Color = trim if not q.fire else q.mane
			var tip: Color = trim.lightened(0.5) if not q.fire else q.tip
			for face in [1.0, -1.0]:
				K.tuft(b, from, dir, Vector3(0, 0, face), float(item[1]) + 0.12, 0.19, root, tip, 0.12 * side * face, 0.0, false)


## The last three spread wings behind the board: cloud feathers, a sun's halo, dragonfire.
static func _wings(b: Dictionary, q: Dictionary, g: int, at: Vector3) -> void:
	var trim: Color = q.trim
	for side in [-1.0, 1.0]:
		for k in 5:
			var a: float = deg_to_rad(lerpf(38.0, 118.0, k / 4.0)) * side
			var dir := Vector3(sin(a), cos(a), 0)
			var long := lerpf(0.62, 0.36, k / 4.0) * (1.0 if g < 19 else 1.1)
			var root: Color = q.plate if g < 19 else q.cape
			for face in [1.0, -1.0]:
				K.tuft(b, at + Vector3(side * 0.4, 0.2 - 0.08 * k, -0.01), dir, Vector3(0, 0, face), long, 0.17, trim, root.lightened(0.1) if g < 19 else q.tip, -0.2 * side * face, 0.0, g == 19 and k % 2 == 0)
	if g >= 18:
		K.arc(b, at + Vector3(0, 0.02, 0.0), Basis.IDENTITY, 0.72, 0.07, 0.03, -180.0, 180.0, trim, 28)
	if g == 18:
		K.arc(b, at + Vector3(0, 0.02, 0.0), Basis.IDENTITY, 0.65, 0.03, 0.035, -180.0, 180.0, q.gem, 28, false, true)
