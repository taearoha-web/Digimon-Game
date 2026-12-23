extends RefCounted
## The warrior's shields: a planked buckler, a red heater with the lion's crown, the lion's
## own face in high relief on enamel and scrollwork. Every star has its own board: a leaf
## between leaves, a hexagon of crystal, the winged king's, the eclipse's black sun, one cut
## by flames, a dragon ring holding a pearl, a pair of the sky's wings, heaven's lotus wheel
## and the Infernal lion whose mane is the shield. The handle at the origin, the face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")
const S := preload("res://characters/regalia/arms/sword_arms.gd")
const AT := Vector3(0, 0.05, 0.08)
const LEATHER := Color("7a4c2c")


static func draws(_rank: int) -> bool:
	return true


static func _round(r: float, n: int, wave := 0.0, times := 8.0) -> Array:
	var out := []
	for k in n:
		var a := TAU * k / n
		out.append(Vector2(sin(a), cos(a)) * r * (1.0 + wave * cos(a * times)))
	return out


static func _shape(g: int) -> Array:
	match g:
		0, 1, 2: return _round(0.42 + 0.03 * g, 16)
		3, 4, 5: return K.outline([Vector2(0, 0.52), Vector2(0.28, 0.5), Vector2(0.46, 0.47), Vector2(0.46, 0.05), Vector2(0.3, -0.33), Vector2(0, -0.58)], 1)
		6, 7, 8: return K.outline([Vector2(0, 0.6), Vector2(0.2, 0.52), Vector2(0.5, 0.56), Vector2(0.5, 0.05), Vector2(0.32, -0.36), Vector2(0, -0.64)], 1)
		10: return K.outline([Vector2(0, 0.78), Vector2(0.2, 0.6), Vector2(0.44, 0.46), Vector2(0.52, 0.12), Vector2(0.4, -0.3), Vector2(0, -0.76)], 2)
		11: return K.outline([Vector2(0, 0.74), Vector2(0.2, 0.52), Vector2(0.5, 0.56), Vector2(0.48, 0.14), Vector2(0.58, -0.02), Vector2(0.34, -0.42), Vector2(0, -0.76)])
		12: return K.outline([Vector2(0, 0.66), Vector2(0.24, 0.56), Vector2(0.52, 0.62), Vector2(0.52, 0.06), Vector2(0.36, -0.36), Vector2(0, -0.7)], 1)
		13: return _round(0.54, 24)
		15: return K.outline([Vector2(0, 0.62), Vector2(0.16, 0.56), Vector2(0.3, 0.72), Vector2(0.38, 0.54), Vector2(0.6, 0.62), Vector2(0.52, 0.3), Vector2(0.64, 0.12), Vector2(0.5, -0.1), Vector2(0.52, -0.34), Vector2(0.32, -0.42), Vector2(0.26, -0.64), Vector2(0, -0.78)])
		16: return _round(0.5, 24)
		17: return K.outline([Vector2(0, 0.62), Vector2(0.22, 0.58), Vector2(0.44, 0.44), Vector2(0.48, 0.06), Vector2(0.34, -0.36), Vector2(0, -0.72)], 2)
		18: return _round(0.52, 32, 0.045, 8.0)
		19: return _round(0.5, 24)
	return K.outline([Vector2(0, 0.68), Vector2(0.22, 0.54), Vector2(0.54, 0.62), Vector2(0.52, 0.06), Vector2(0.36, -0.36), Vector2(0, -0.68)], 1)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q: Dictionary = S.dragon_dress(p) if rank == Regalia.DRAGON else W.dress(p, rank)
	var g: int = q.g
	var trim: Color = q.trim
	var line := _shape(g)
	var iron := GearFinish.metal(Color("7f8892"))
	# The handle and the back.
	StarGearArt._part(b, MeshKit.box(), GearFinish.tag(q.dark, GearFinish.CLOTH), Vector3.ZERO, Vector3(0.3, 0.06, 0.06))
	var ground := P.on(AT, Basis.IDENTITY, 1.5, 1.9)
	P.back(b, ground, line, trim if g >= 3 else iron, Color("5c3d28") if g < 9 else q.wine, LEATHER)
	if g < 3:
		_buckler(b, q, g, line, iron)
		return
	if g >= 9:
		_behind(b, q, g)
	# The board: a rolled rim, a dark groove, an enamel field with a second gold line on it.
	var field: Color = {10: q.enamel, 11: q.enamel, 13: q.plate, 15: q.plate, 16: q.enamel, 17: q.enamel, 18: q.plate, 19: q.enamel}.get(g, q.cape if g < 9 else GearFinish.metal(Color("a8141f")))
	if g < 9:
		field = GearFinish.metal(Color("a8141f"))
	var layers := [[0.0, 0.0, trim.darkened(0.2)], [0.02, 0.05, trim], [0.045, 0.064, trim.lightened(0.16)], [0.075, 0.044, trim.darkened(0.1)], [0.075, 0.044, field.darkened(0.35)], [0.12, 0.05, field.darkened(0.08)]]
	if g >= 6:
		layers.append_array([[0.12, 0.052, trim], [0.138, 0.066, trim.lightened(0.12)], [0.156, 0.054, trim.darkened(0.06)], [0.156, 0.054, field]])
	layers.append([0.156, 0.13, field.lightened(0.12), 0.0])
	P.board(b, ground, line, layers, Vector2(0, 0.02))
	if g < 9:
		# A gold pale and the lion's crown.
		if g >= 4:
			for side in [-1.0, 1.0]:
				P.scroll(b, ground, [Vector2(side * 0.1, 0.36), Vector2(side * 0.3, 0.34), Vector2(side * 0.3, 0.14), Vector2(side * 0.2, 0.16), Vector2(side * 0.22, 0.24)], 0.03, 0.074, trim, 2)
				P.scroll(b, ground, [Vector2(side * 0.06, -0.38), Vector2(side * 0.2, -0.24), Vector2(side * 0.24, -0.06), Vector2(side * 0.15, -0.06), Vector2(side * 0.17, -0.14)], 0.028, 0.078, trim, 2)
		var line2 := K.outline([Vector2(0, 0.24), Vector2(0.14, 0.16), Vector2(0.19, 0.0), Vector2(0.12, -0.16), Vector2(0, -0.25)], 1)
		P.framed(b, P.on(AT + Vector3(0, 0.03, 0.094), Basis.IDENTITY, 1.5), line2, 0.03, 0.03, trim, q.plate, Vector2.ZERO, 0.6)
		W.mark(b, AT + Vector3(0, 0.05, 0.15), Basis.IDENTITY, 0.12 + 0.004 * g, trim.lightened(0.08))
		if g >= 7:
			P.stone(b, P.on(AT + Vector3(0, 0.02, 0.165), Basis.IDENTITY), Vector2.ZERO, Vector3(0.036, 0.046, 0.03), q.gem, trim, "drop")
			_gem(b, ground, Vector2(0, -0.42), Vector3(0.03, 0.044, 0.09), q.gem, trim, "drop")
		return
	_face(b, q, g, ground)


static func _buckler(b: Dictionary, q: Dictionary, g: int, line: Array, iron: Color) -> void:
	var wood := Color("9a6a3c")
	var paint: Color = q.cape
	P.board(b, P.on(AT, Basis.IDENTITY, 1.5, 1.9), line, [[0.0, 0.0, iron.darkened(0.15)], [0.02, 0.05, iron.lightened(0.1)], [0.07, 0.056, iron], [0.07, 0.044, wood if g < 2 else paint], [0.2, 0.07, wood.lightened(0.1) if g < 2 else paint.lightened(0.06)], [0.2, 0.1, wood.lightened(0.16) if g < 2 else paint.lightened(0.1), 0.0]])
	if g < 2:
		for x in [-0.22, -0.075, 0.075, 0.22]:
			StarGearArt._part(b, MeshKit.box(), wood.darkened(0.35), AT + Vector3(x, 0, 0.066 - 0.4 * x * x), Vector3(0.012, 0.64 - 1.8 * x * x, 0.02))
	else:
		W.mark(b, AT + Vector3(0, 0.0, 0.09), Basis.IDENTITY, 0.24, q.trim)
	if g < 2:
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			K.boss(b, AT + Vector3(sin(a) * 0.36, cos(a) * 0.36, 0.045), Basis.IDENTITY, 0.026, 0.02, iron.lightened(0.15), 6)
		K.boss(b, AT + Vector3(0, 0, 0.075), Basis.IDENTITY, 0.14, 0.09, iron.lightened(0.08) if g == 0 else q.trim, 12)


## What the great boards carry: the lion in relief among scrolls, stones round him.
static func _face(b: Dictionary, q: Dictionary, g: int, ground: Callable) -> void:
	var trim: Color = q.trim
	var s: float = K.step(g, [[9, 0.25], [11, 0.26], [12, 0.27], [13, 0.3], [15, 0.29], [17, 0.27], [18, 0.27], [19, 0.36]])
	if g == 16:
		_dragon(b, q)
		return
	match g:
		13:
			# The ring of the eclipse: lit gold round a black sun, stones on it.
			K.arc(b, AT + Vector3(0, 0, 0.07), Basis.IDENTITY, 0.36, 0.05, 0.03, -180.0, 180.0, trim, 24)
			for k in 8:
				var a := TAU * (k + 0.5) / 8.0
				_gem(b, ground, Vector2(sin(a), cos(a)) * 0.43, Vector3(0.026, 0.026, 0.075), q.gem, trim, "square" if k % 2 == 0 else "oval")
		18:
			# Lotus petals of pearl in two rows, jade between.
			K.arc(b, AT + Vector3(0, 0, 0.05), Basis.IDENTITY, 0.44, 0.03, 0.03, -180.0, 180.0, q.gem, 28)
			for r in 2:
				for k in 8:
					var a := TAU * (k + 0.5 * r) / 8.0
					P.tress(b, AT + Vector3(sin(a) * 0.2, cos(a) * 0.2, 0.1 - 0.02 * (1 - r)), Vector3(sin(a), cos(a), 0.16 - 0.06 * r).normalized(), Vector3(0, 0, 1), 0.27 - 0.07 * r, 0.2 - 0.04 * r, q.enamel if r == 0 else q.plate, (q.enamel as Color).lightened(0.15) if r == 0 else q.plate, 0.0, 0.0, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 0.8, "crease": 0.12})
		19:
			# The mane of fire is the shield's whole face.
			for r in 2:
				for k in 12:
					var a := TAU * (k + 0.5 * r) / 12.0
					var way := 1.0 if sin(a) >= 0.0 else -1.0
					P.tress(b, AT + Vector3(sin(a) * 0.24, cos(a) * 0.24 + 0.02, 0.11 + 0.03 * r), Vector3(sin(a), cos(a), 0.12).normalized(), Vector3(0, 0, 1), 0.42 - 0.12 * r, 0.2 - 0.03 * r, q.cape if r == 0 else q.mane, q.mane if r == 0 else q.tip, 0.24 * way, -0.12, {"rows": 3, "rim": trim if r == 0 else null, "edge": 0.18, "taper": 1.15, "glow": r == 1 and k % 2 == 0})
		_:
			for side in [-1.0, 1.0]:
				P.scroll(b, ground, [Vector2(side * 0.12, 0.42), Vector2(side * 0.33, 0.42), Vector2(side * 0.36, 0.22), Vector2(side * 0.26, 0.2), Vector2(side * 0.27, 0.3)], 0.034, 0.072, trim, 2)
				P.scroll(b, ground, [Vector2(side * 0.05, -0.46), Vector2(side * 0.24, -0.3), Vector2(side * 0.32, -0.06), Vector2(side * 0.22, -0.05), Vector2(side * 0.23, -0.15)], 0.032, 0.076, trim, 2)
				if g == 15:
					P.crack(b, ground, [Vector2(side * 0.46, 0.44), Vector2(side * 0.4, 0.3), Vector2(side * 0.46, 0.16), Vector2(side * 0.38, 0.02), Vector2(side * 0.42, -0.12)], 0.04, 0.078, Color("ff6a12"), Color("ffe08a"))
	P.lion(b, AT + Vector3(0, 0.04, 0.12), Basis.IDENTITY, s, q, {"mane": {9: 1, 10: 1, 11: 1, 18: 1, 19: 0}.get(g, 2), "long": 0.92, "roar": g in [13, 15, 19], "glow": g == 15, "sweep": 0.2, "lite": g < 12})
	if g != 13:
		_gem(b, ground, Vector2(0, -0.44 if g != 18 else -0.4), Vector3(0.036, 0.054, 0.085), q.gem, trim, "drop" if g != 11 else "kite")
		if g >= 11 and g not in [18, 19]:
			for side in [-1.0, 1.0]:
				_gem(b, ground, Vector2(side * 0.4, 0.42 if g != 17 else 0.3), Vector3(0.028, 0.038, 0.08), q.gem, trim, "oval" if g != 11 else "kite")


## What stands behind the board, both its faces.
static func _behind(b: Dictionary, q: Dictionary, g: int) -> void:
	var trim: Color = q.trim
	var petal := func(a: float, r: Vector2, long: float, width: float, root: Color, tip: Color, curl: float, o: Dictionary, z := 0.02) -> void:
		var dir := Vector3(sin(a), cos(a), 0)
		for face in [1.0, -1.0]:
			P.tress(b, AT + Vector3(dir.x * r.x, dir.y * r.y, z + 0.004 * face), dir, Vector3(0, 0, face), long, width, root, tip, curl * face, 0.0, o)
	match g:
		9:
			petal.call(0.0, Vector2(0.5, 0.56), 0.3, 0.22, trim, trim.lightened(0.15), 0.0, {"rows": 3, "crease": 0.2})
			for side in [-1.0, 1.0]:
				petal.call(side * 0.86, Vector2(0.6, 0.66), 0.26, 0.18, trim, trim.lightened(0.15), 0.1 * side, {"rows": 3, "crease": 0.2})
		10:
			for side in [-1.0, 1.0]:
				for k in 4:
					petal.call(side * deg_to_rad(24.0 + 28.0 * k), Vector2(0.4, 0.46), 0.42 - 0.03 * k, 0.24, q.enamel, (q.enamel as Color).lightened(0.12), -0.2 * side, {"rows": 3, "rim": trim, "edge": 0.18, "crease": 0.2})
			petal.call(0.0, Vector2(0.4, 0.5), 0.46, 0.26, q.enamel, (q.enamel as Color).lightened(0.12), 0.0, {"rows": 3, "rim": trim, "edge": 0.18, "crease": 0.2})
		11:
			for side in [-1.0, 1.0]:
				for k in 3:
					var a: float = side * deg_to_rad(36.0 + 30.0 * k)
					W._shard(b, AT + Vector3(sin(a) * 0.46, cos(a) * 0.5, 0.0), Vector3(sin(a), cos(a), 0), 0.42 - 0.08 * k, 0.075 - 0.01 * k, q.gem, trim)
			W._shard(b, AT + Vector3(0, 0.62, 0.0), Vector3.UP, 0.4, 0.085, q.gem, trim)
		12, 17:
			var sky := g == 17
			for side in [-1.0, 1.0]:
				for k in 5:
					petal.call(side * deg_to_rad(34.0 + 21.0 * k), Vector2(0.4, 0.4), (0.66 if sky else 0.56) - 0.06 * k, 0.2, GearFinish.feather(Color("8fc8ee")) if sky else trim.darkened(0.05), GearFinish.feather(Color.WHITE) if sky else trim.lightened(0.2), -0.2 * side, {"rows": 3, "rim": trim if sky else null, "edge": 0.14, "taper": 0.58, "crease": 0.18})
			petal.call(0.0, Vector2(0.5, 0.52), 0.34, 0.24, trim, trim.lightened(0.15), 0.0, {"rows": 3, "crease": 0.2})
			if sky:
				# A swirl of cloud under the board on each side.
				for side in [-1.0, 1.0]:
					P.scroll(b, P.on(AT + Vector3(0, 0, 0.05), Basis.IDENTITY), [Vector2(side * 0.1, -0.68), Vector2(side * 0.42, -0.6), Vector2(side * 0.56, -0.36), Vector2(side * 0.4, -0.26), Vector2(side * 0.36, -0.42)], 0.11, 0.0, GearFinish.pearl(Color("f0f8ff")), 3)
		13:
			for k in 16:
				var tall := k % 2 == 0
				petal.call(TAU * k / 16.0, Vector2(0.48, 0.48), 0.36 if tall else 0.22, 0.17, q.plate if tall else trim, (q.plate as Color).lightened(0.1) if tall else trim.lightened(0.16), 0.0, {"rows": 2, "rim": trim if tall else null, "edge": 0.24, "taper": 1.0})
		15:
			for side in [-1.0, 1.0]:
				for k in 4:
					petal.call(side * deg_to_rad(16.0 + 34.0 * k), Vector2(0.5, 0.56), 0.42 - 0.04 * k, 0.24, q.mane, q.tip, 0.34 * side, {"rows": 3, "taper": 1.15, "glow": k % 2 == 0})
		16:
			for side in [-1.0, 1.0]:
				for k in 4:
					petal.call(side * deg_to_rad(28.0 + 38.0 * k), Vector2(0.46, 0.46), 0.36 - 0.03 * k, 0.24, q.fin, q.tip, 0.3 * side, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 1.0})
		18:
			K.arc(b, AT + Vector3(0, 0, 0.0), Basis.IDENTITY, 0.7, 0.04, 0.03, -180.0, 180.0, trim, 28)
			for k in 16:
				petal.call(TAU * k / 16.0, Vector2(0.46, 0.46), 0.34 if k % 2 == 0 else 0.27, 0.18, q.plate if k % 2 == 0 else q.enamel, q.plate if k % 2 == 0 else (q.enamel as Color).lightened(0.2), 0.0, {"rows": 2, "rim": trim, "edge": 0.2, "taper": 0.75})
		19:
			for side in [-1.0, 1.0]:
				for k in 7:
					petal.call(side * deg_to_rad(13.0 + 26.0 * k), Vector2(0.44, 0.44), 0.5 if k % 2 == 0 else 0.38, 0.24, q.plate, q.cape, 0.3 * side, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 1.1})


## The dragon ring: he runs all round the board and bites over its crown at a great pearl.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var path := []
	var inner := []
	var n := 34
	for i in n + 1:
		var u := float(i) / n
		var a := deg_to_rad(lerpf(200.0, -128.0, u))
		var r := 0.47 + 0.035 * sin(u * TAU * 3.0)
		path.append(AT + Vector3(sin(a) * r, cos(a) * r, 0.1 + 0.03 * cos(u * TAU * 3.0)))
		inner.append(AT + Vector3(sin(a) * 0.2, cos(a) * 0.2, 0.0))
	P.serpent(b, path, inner, func(u: float) -> float: return 0.012 + 0.075 * pow(sin(PI * clampf(0.03 + u * 0.74, 0.0, 1.0)), 0.7), q.hide, q.belly, q.fin, q.tip, 2)
	var look := {"hide": q.hide, "belly": q.belly, "horn": q.horn, "fin": q.fin, "tip": q.tip, "gem": q.eye}
	# His head in profile, over the board, his jaws towards the pearl.
	var nose := Vector3(0.9, 0.24, 0.3).normalized()
	var up := Vector3(-0.3, 1.0, 0.45)
	up = (up - nose * nose.dot(up)).normalized()
	P.dragon(b, AT + Vector3(-0.36, -0.1, 0.24), Basis(up.cross(nose), up, nose), 0.27, look, {"grand": 2, "glow": true})
	# The pearl in its cloud of gold.
	for k in 8:
		var a := TAU * k / 8.0
		P.tress(b, AT + Vector3(0.06 + sin(a) * 0.13, 0.04 + cos(a) * 0.13, 0.11), Vector3(sin(a), cos(a), 0.2).normalized(), Vector3(0, 0, 1), 0.18, 0.13, q.trim, (q.trim as Color).lightened(0.2), 0.3, -0.1, {"rows": 3, "taper": 1.0})
	K.boss(b, AT + Vector3(0.06, 0.04, 0.12), Basis.IDENTITY, 0.15, 0.13, GearFinish.pearl(Color("fff4e2")), 14)
	K.arc(b, AT + Vector3(0.06, 0.04, 0.13), Basis.IDENTITY, 0.165, 0.03, 0.02, -180.0, 180.0, q.trim, 16)
	K.boss(b, AT + Vector3(0.06, 0.04, 0.2), Basis.IDENTITY, 0.06, 0.07, q.eye, 8, true)


## A set stone on the board, its foot sunk no deeper than the wood: nothing of it comes out
## behind the lining.
static func _gem(b: Dictionary, ground: Callable, at: Vector2, size: Vector3, color: Color, metal: Color, shape := "oval") -> void:
	P.stone(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.04)), at, size - Vector3(0, 0, 0.04), color, metal, shape)
