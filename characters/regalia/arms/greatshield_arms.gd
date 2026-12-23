extends RefCounted
## The defender's greatshields: a cellar door, a painted pavise, then the castle's own wall
## on his arm. Every star is a keep of its own: the emerald gatehouse, the ice-blue citadel
## in three steps, the sun gate under gold domes, the dark cathedral's front with its rose
## window; a slab of grown glacier with a gate frozen in it, the dragon coiled round a gate
## of jade, the pagoda on its cliff, heaven's pearl arch in its glory, and the Guardian's
## four wards joined round the star of the four quarters. Handle at the origin, face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const D := preload("res://characters/regalia/defender_regalia.gd")
const S := preload("res://characters/regalia/arms/sword_arms.gd")
const AT := Vector3(0, 0.04, 0.09)
const LEATHER := Color("7a4c2c")


static func draws(_rank: int) -> bool:
	return true


## The board's outline, both halves, top to foot.
static func _shape(g: int) -> Array:
	match g:
		0, 1: return K.outline([Vector2(0, 0.47), Vector2(0.27, 0.45), Vector2(0.28, 0.0), Vector2(0.27, -0.47), Vector2(0, -0.48)])
		2, 3: return K.outline([Vector2(0, 0.52), Vector2(0.22, 0.49), Vector2(0.32, 0.4), Vector2(0.33, -0.1), Vector2(0.27, -0.4), Vector2(0.14, -0.51), Vector2(0, -0.55)])
		4, 5: return K.outline([Vector2(0, 0.5), Vector2(0.36, 0.5), Vector2(0.37, 0.1), Vector2(0.34, -0.24), Vector2(0.22, -0.46), Vector2(0, -0.6)])
		6, 7, 8: return K.outline([Vector2(0, 0.52), Vector2(0.38, 0.52), Vector2(0.36, 0.12), Vector2(0.38, -0.2), Vector2(0.24, -0.46), Vector2(0, -0.66)])
		11: return K.outline([Vector2(0, 0.6), Vector2(0.2, 0.6), Vector2(0.24, 0.42), Vector2(0.42, 0.38), Vector2(0.4, -0.1), Vector2(0.46, -0.26), Vector2(0.24, -0.46), Vector2(0, -0.78)])
		12: return K.outline([Vector2(0, 0.62), Vector2(0.17, 0.57), Vector2(0.31, 0.46), Vector2(0.39, 0.28), Vector2(0.4, -0.22), Vector2(0.3, -0.42), Vector2(0.12, -0.56), Vector2(0, -0.72)])
		13: return K.outline([Vector2(0, 0.86), Vector2(0.12, 0.62), Vector2(0.28, 0.42), Vector2(0.4, 0.32), Vector2(0.4, -0.22), Vector2(0.3, -0.38), Vector2(0.22, -0.58), Vector2(0, -0.84)])
		15: return K.outline([Vector2(0, 0.62), Vector2(0.14, 0.5), Vector2(0.26, 0.58), Vector2(0.42, 0.36), Vector2(0.36, 0.14), Vector2(0.48, -0.06), Vector2(0.38, -0.3), Vector2(0.24, -0.44), Vector2(0.18, -0.62), Vector2(0, -0.86)])
		16: return K.outline([Vector2(0, 0.6), Vector2(0.2, 0.54), Vector2(0.38, 0.42), Vector2(0.4, 0.0), Vector2(0.34, -0.32), Vector2(0.18, -0.52), Vector2(0, -0.68)])
		17: return K.outline([Vector2(0, 0.48), Vector2(0.34, 0.46), Vector2(0.35, 0.1), Vector2(0.44, -0.12), Vector2(0.38, -0.32), Vector2(0.28, -0.42), Vector2(0.2, -0.62), Vector2(0, -0.78)])
		18: return K.outline([Vector2(0, 0.66), Vector2(0.16, 0.62), Vector2(0.31, 0.5), Vector2(0.39, 0.32), Vector2(0.4, -0.16), Vector2(0.34, -0.38), Vector2(0.2, -0.56), Vector2(0, -0.76)])
		19: return K.outline([Vector2(0, 0.66), Vector2(0.13, 0.46), Vector2(0.3, 0.36), Vector2(0.34, 0.1), Vector2(0.24, 0.0), Vector2(0.34, -0.12), Vector2(0.28, -0.4), Vector2(0.12, -0.56), Vector2(0, -0.84)])
	return K.outline([Vector2(0, 0.54), Vector2(0.38, 0.54), Vector2(0.38, -0.18), Vector2(0.3, -0.42), Vector2(0.12, -0.58), Vector2(0, -0.72)])


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := D.dress(p, rank)
	if rank == Regalia.DRAGON:
		q.merge(S.dragon_dress(p), true)
		q["g"] = 16
		q["plate"] = GearFinish.metal(Color("dfeae2"))
		q["low"] = GearFinish.metal(Color("0f6e5a"))
		q["roof"] = GearFinish.metal(Color("12806a"))
		q["gem"] = Color("9fffd8")
		q["jewel"] = GearFinish.gem(Color("2fe0b0"))
		q["bars"] = GearFinish.metal(Color("0a3a34"))
		q["deep"] = Color("0a3a34")
	# Drawn at full size, carried a little smaller and lower: the hero looks over it.
	var made := StarGearArt._builder()
	_draw(made, q)
	var size: float = K.step(q.g, [[0, 0.86], [4, 0.82], [9, 0.76], [12, 0.74], [16, 0.78], [17, 0.75], [19, 0.77]])
	K.add(b, made, Transform3D(Basis.from_scale(Vector3(size, size, 1.0)), Vector3(0, K.step(q.g, [[0, -0.03], [4, -0.07], [9, -0.15], [12, -0.22], [13, -0.2], [16, -0.09], [17, -0.18], [18, -0.23], [19, -0.21]]), 0)))


static func _draw(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var iron := GearFinish.metal(Color("7f8892"))
	var line := _shape(g)
	F.block(b, Vector3(0, -0.03, 0.0), Basis.IDENTITY, Vector3(0.3, 0.06, 0.05), GearFinish.tag(q.dark, GearFinish.CLOTH))
	var ground := P.on(AT, Basis.IDENTITY, 1.4, 2.8)
	P.back(b, ground, line, trim if g >= 3 else iron, LEATHER.darkened(0.2) if g < 4 else GearFinish.tag((q.deep as Color).lightened(0.05), GearFinish.CLOTH), LEATHER, [0.2, -0.24], 0.25 if g < 4 else 0.31)
	if g < 4:
		_door(b, q, g, line, ground, iron)
		return
	if g >= 9:
		_behind(b, q, g)
	# The wall: a rolled rim, a groove, the field with a second fine line inside it.
	var field: Color = GearFinish.metal(q.cape) if g < 9 else q.low
	match g:
		12, 18: field = plate
		13: field = plate.darkened(0.12)
		19: field = q.low
	P.board(b, ground, line, [[0.0, 0.0, trim.darkened(0.22)], [0.018, 0.05, trim], [0.042, 0.068, trim.lightened(0.16)], [0.068, 0.046, trim.darkened(0.12)], [0.068, 0.046, field.darkened(0.38)], [0.1, 0.05, field.darkened(0.12)], [0.1, 0.052, trim], [0.114, 0.062, trim.lightened(0.14)], [0.128, 0.052, trim.darkened(0.06)], [0.128, 0.052, field.darkened(0.04)], [0.128, 0.078, field.lightened(0.12), 0.0]], Vector2(0, -0.02))
	if g < 9:
		_pavise(b, q, g, ground)
		return
	_face(b, q, g, ground)


## Lv.1-40: planks bound in iron, then a painted board with a keel.
static func _door(b: Dictionary, q: Dictionary, g: int, line: Array, ground: Callable, iron: Color) -> void:
	var wood := Color("94663c") if g < 2 else GearFinish.tag(q.cape, GearFinish.CLOTH)
	P.board(b, ground, line, [[0.0, 0.0, iron.darkened(0.2)], [0.015, 0.045, iron.lightened(0.08)], [0.05, 0.05, iron], [0.05, 0.038, wood.darkened(0.25)], [0.09, 0.05, wood], [0.09, 0.08, wood.lightened(0.1), 0.0]])
	if g < 2:
		for x in [-0.155, -0.05, 0.05, 0.155]:
			F.block(b, ground.call(Vector3(x, -0.42, 0.054)), Basis.IDENTITY, Vector3(0.012, 0.84, 0.02), wood.darkened(0.42))
		for y in [0.27, -0.3]:
			var band := K.outline([Vector2(0, 0.045), Vector2(0.26, 0.045), Vector2(0.26, -0.045), Vector2(0, -0.045)])
			P.board(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, y, 0.06)), band, [[0.0, 0.0, iron.darkened(0.2)], [0.012, 0.022, iron.lightened(0.1)], [0.012, 0.03, iron, 0.0]])
			for x in [-0.2, 0.2]:
				K.boss(b, ground.call(Vector3(x, y, 0.082)), Basis.IDENTITY, 0.028, 0.022, iron.lightened(0.2), 7)
		if g == 1:
			for side in [-1.0, 1.0]:
				P.framed(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(side * 0.1, 0.01, 0.06)), K.outline([Vector2(0, 0.17), Vector2(0.07, 0.12), Vector2(0.07, -0.12), Vector2(0, -0.17)]), 0.014, 0.012, iron, GearFinish.tag(q.cape, GearFinish.CLOTH))
		K.boss(b, ground.call(Vector3(0, 0.0, 0.066)), Basis.IDENTITY, 0.14, 0.03, iron.darkened(0.05), 14)
		K.boss(b, ground.call(Vector3(0, 0.0, 0.08)), Basis.IDENTITY, 0.095, 0.085, q.trim if g == 1 else iron.lightened(0.12), 12)
		return
	# The pavise: a steel keel down the middle, the castle's mark in brass.
	var keel := K.outline([Vector2(0, 0.46), Vector2(0.06, 0.42), Vector2(0.075, 0.0), Vector2(0.05, -0.42), Vector2(0, -0.48)])
	P.board(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.066)), keel, [[0.0, 0.0, iron.darkened(0.1)], [0.012, 0.03, iron.lightened(0.14)], [0.012, 0.066, iron.lightened(0.05), 0.0]])
	P.framed(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0.05, 0.1)), K.outline([Vector2(0, 0.19), Vector2(0.15, 0.15), Vector2(0.16, -0.04), Vector2(0.09, -0.15), Vector2(0, -0.2)]), 0.024, 0.03, q.trim, plate_of(q), Vector2.ZERO, 0.5)
	F.mark(b, ground.call(Vector3(0, 0.05, 0.15)), Basis.IDENTITY, 0.11, q.trim)
	for y in [0.33, -0.3]:
		for side in [-1.0, 1.0]:
			K.boss(b, ground.call(Vector3(side * 0.22, y, 0.06)), Basis.IDENTITY, 0.03, 0.026, q.trim if g == 3 else iron.lightened(0.2), 7)


static func plate_of(q: Dictionary) -> Color:
	return (q.plate as Color).darkened(0.05)


## Lv.50-90: a steel wall under battlements, scrolls in gold, the keep in relief.
static func _pavise(b: Dictionary, q: Dictionary, g: int, ground: Callable) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	for k in 5:
		F.block(b, ground.call(Vector3((k - 2) * 0.165, 0.5, 0.024)), Basis.IDENTITY, Vector3(0.105, 0.09 if g < 7 else 0.11, 0.08), plate.lightened(0.05), 0.94)
	P.filigree(b, ground, Vector2(0, -0.44), 0.21, 0.066, trim, 1.1)
	if g >= 5:
		P.filigree(b, ground, Vector2(0, 0.42), -0.13, 0.066, trim, 2.0, 0.16)
	var inner := K.outline([Vector2(0, 0.27), Vector2(0.09, 0.22), Vector2(0.2, 0.22), Vector2(0.2, -0.06), Vector2(0.12, -0.2), Vector2(0, -0.29)])
	P.framed(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0.0, 0.085)), inner, 0.022, 0.03, trim, plate, Vector2.ZERO, 0.6)
	if g < 7:
		F.mark(b, ground.call(Vector3(0, 0.0, 0.14)), Basis.IDENTITY, 0.14, trim, q.gem)
	else:
		F.gate(b, ground, Vector2(0, -0.13), 0.1, 0.26, 0.125, q, false, 3)
	for side in [-1.0, 1.0]:
		if g >= 6:
			_gem(b, ground, Vector2(side * 0.27, 0.43), Vector3(0.026, 0.026, 0.085), q.jewel, trim, "square")
	_gem(b, ground, Vector2(0, -0.45), Vector3(0.03, 0.04, 0.09), q.jewel, trim, "drop")


## A set stone on the board, its foot sunk no deeper than the wall.
static func _gem(b: Dictionary, ground: Callable, at: Vector2, size: Vector3, color: Color, metal: Color, shape := "oval") -> void:
	P.stone(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.045)), at, size - Vector3(0, 0, 0.045), color, metal, shape)


## A round tower standing in the wall from [param foot] up: a drum on a gold corbel, lit
## slits down it, its parapet and roof.
static func _drum(b: Dictionary, q: Dictionary, foot: Vector3, r: float, high: float, roof: float, style: String, side: float, o := {}) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	Tailor.turn(b, foot, Basis.IDENTITY, [Vector2(r * 0.95, high), Vector2(r * 0.98, 0.1), Vector2(r * 0.98, 0.1), Vector2(r * 1.2, 0.08), Vector2(r * 1.2, 0.03), Vector2(r * 0.7, -0.05), Vector2(r * 0.3, -0.1), Vector2(0.004, -0.17)], [plate.lightened(0.06), plate.darkened(0.12), trim, trim.lightened(0.16), trim.darkened(0.1), trim.darkened(0.2), trim.lightened(0.1), trim.lightened(0.2)], 10)
	for k in 2:
		var y := high * (0.26 + 0.34 * k)
		F.block(b, foot + Vector3(0, y, r * 0.93), Basis.IDENTITY, Vector3(r * 0.42, r * 1.1, 0.024), q.gem, 0.55, true)
	Tailor.turn(b, foot + Vector3(0, high * 0.52, 0), Basis.IDENTITY, [Vector2(r * 0.96, 0.02), Vector2(r * 1.12, 0.012), Vector2(r * 1.12, -0.012), Vector2(r * 0.96, -0.02)], [trim, trim.lightened(0.15), trim, trim.darkened(0.2)], 10)
	var look := {"merlons": 6, "windows": 0, "high": roof, "roof": style, "sides": 10, "side": side}
	look.merge(o, true)
	F.tower(b, foot + Vector3(0, high, 0), Basis.IDENTITY, r * 1.04, 0.12, q, look)


static func _spray(b: Dictionary, at: Vector3, degs: Array, long: float, width: float, root: Color, tip: Color, r: Vector2, o := {}, curl := 0.0) -> void:
	for d in degs:
		var a := deg_to_rad(float(d))
		var dir := Vector3(sin(a), cos(a), 0)
		var way := 0.0 if absf(float(d)) < 1.0 else signf(float(d))
		var s: float = 1.0 - float(o.get("fade", 0.0)) * absf(float(d)) / 90.0
		for face in [1.0, -1.0]:
			P.tress(b, at + Vector3(dir.x * r.x, dir.y * r.y, 0.004 * face), dir, Vector3(0, 0, face), long * s, width, root, tip, curl * way * face, 0.0, o)


## What stands behind and round the wall: the rays, the glory, the ice, the roofs.
static func _behind(b: Dictionary, q: Dictionary, g: int) -> void:
	var trim: Color = q.trim
	var plate: Color = q.plate
	var low: Color = q.low
	match g:
		10:
			for side in [-1.0, 1.0]:
				_spray(b, AT + Vector3(0, -0.36, -0.01), [side * 100.0, side * 128.0, side * 152.0], 0.24, 0.15, low, low.lightened(0.15), Vector2(0.3, 0.22), {"rows": 3, "rim": trim, "edge": 0.2, "crease": 0.2}, 0.25)
		11:
			# Blades of ice-blue steel fan from the wall's hips.
			for side in [-1.0, 1.0]:
				_spray(b, AT + Vector3(0, -0.12, -0.01), [side * 62.0, side * 88.0, side * 114.0], 0.36, 0.13, low, plate, Vector2(0.36, 0.34), {"rows": 3, "rim": trim, "edge": 0.22, "taper": 1.0, "crease": 0.2, "fade": 0.16}, -0.14)
		12:
			# The sun rises behind the gate.
			_spray(b, AT + Vector3(0, 0.28, -0.02), [-90.0, -72.0, -54.0, -36.0, -18.0, 0.0, 18.0, 36.0, 54.0, 72.0, 90.0], 0.27, 0.13, trim.darkened(0.06), trim.lightened(0.2), Vector2(0.36, 0.32), {"rows": 2, "taper": 0.9, "belly": 0.45, "fade": 0.12})
			for side in [-1.0, 1.0]:
				_spray(b, AT + Vector3(0, -0.36, -0.01), [side * 112.0, side * 142.0], 0.24, 0.15, trim, trim.lightened(0.14), Vector2(0.28, 0.2), {"rows": 3, "crease": 0.2}, 0.25)
		13:
			for side in [-1.0, 1.0]:
				_spray(b, AT + Vector3(0, -0.3, -0.01), [side * 82.0, side * 106.0, side * 130.0], 0.4, 0.15, low, plate, Vector2(0.3, 0.26), {"rows": 3, "rim": trim, "edge": 0.2, "taper": 1.0, "crease": 0.2, "fade": 0.2}, 0.3)
		14:
			_spray(b, AT + Vector3(0, 0.2, -0.01), [-80.0, -48.0, -16.0, 16.0, 48.0, 80.0], 0.26, 0.16, trim, trim.lightened(0.16), Vector2(0.34, 0.34), {"rows": 3})
		15:
			var white := GearFinish.gem(Color("eefaff"))
			for c in [[0.0, 0.5, 0.0, 0.46, 0.1], [0.12, 0.44, 0.24, 0.34, 0.075], [0.26, 0.4, 0.5, 0.36, 0.085], [0.38, 0.2, 0.9, 0.28, 0.066], [0.4, -0.04, 1.25, 0.34, 0.075], [0.34, -0.3, 1.9, 0.28, 0.062], [0.2, -0.52, 2.5, 0.26, 0.055]]:
				for side in ([1.0] if c[0] == 0.0 else [-1.0, 1.0]):
					F.crystal(b, AT + Vector3(side * float(c[0]), c[1], -0.005), Vector3(side * sin(c[2]), cos(c[2]), 0.0), c[3], c[4], q.low if c[3] > 0.3 else q.plate, white)
		16:
			for side in [-1.0, 1.0]:
				_spray(b, AT + Vector3(0, -0.05, -0.02), [side * 40.0, side * 66.0, side * 92.0, side * 118.0, side * 144.0], 0.3, 0.2, q.fin, q.tip, Vector2(0.36, 0.44), {"rows": 3, "rim": trim, "edge": 0.18, "taper": 1.0, "fade": 0.12}, 0.3)
		17:
			# Jade crystal in the cliff's flanks, scarves of wind from the roof.
			for side in [-1.0, 1.0]:
				for c in [[0.36, -0.02, 1.0, 0.3, 0.06], [0.38, -0.2, 1.5, 0.26, 0.056], [0.3, -0.4, 2.1, 0.24, 0.05]]:
					F.crystal(b, AT + Vector3(side * float(c[0]), c[1], 0.0), Vector3(side * sin(c[2]), cos(c[2]), 0.0), c[3], c[4], GearFinish.gem(Color("2fcf9c")), GearFinish.gem(Color("e2fff4")))
				P.sash(b, Tailor.curve([AT + Vector3(side * 0.36, 0.44, -0.03), AT + Vector3(side * 0.56, 0.36, -0.05), AT + Vector3(side * 0.54, 0.16, -0.03), AT + Vector3(side * 0.68, 0.0, -0.05), AT + Vector3(side * 0.62, -0.2, -0.03)], 2), [0.05, 0.11, 0.1, 0.08, 0.005], Vector3(0, 0.25, 1).normalized(), [Color("f4fbff"), Color("8fd0f4"), Color("e8f8ff")], trim, 0.14)
		18:
			# The glory: a gold ring, petals of pearl and lapis all round the arch.
			var hub := AT + Vector3(0, 0.1, -0.02)
			K.arc(b, hub, Basis.IDENTITY, 0.6, 0.05, 0.03, -118.0, 118.0, trim, 28)
			K.arc(b, hub, Basis.IDENTITY, 0.53, 0.02, 0.02, -118.0, 118.0, q.gem, 26, false, true)
			for k in 11:
				var a := -112.5 + 22.5 * k
				var big := k % 2 == 1
				if absf(a) < 40.0:
					continue  # (the hero's face is over the arch)
				_spray(b, hub, [a], (0.3 if big else 0.22) * (1.0 if absf(a) > 50.0 else 0.72), 0.17 if big else 0.13, plate if big else low, plate if big else low.lightened(0.1), Vector2(0.58, 0.58), {"rows": 3, "rim": trim, "edge": 0.2, "taper": 0.75})
		19:
			# Eight rays of the quarters behind the wards.
			for k in 8:
				var big := k % 2 == 0
				_spray(b, AT + Vector3(0, 0.0, -0.03), [45.0 * k if k <= 4 else 45.0 * k - 360.0], (0.68 if k != 0 else 0.5) if big else 0.36, 0.24 if big else 0.13, low if big else trim.darkened(0.05), plate if big else trim.lightened(0.2), Vector2(0.2, 0.3) if big else Vector2(0.5, 0.5), {"rows": 3, "rim": trim if big else null, "edge": 0.2, "taper": 1.0, "belly": 0.25})


static func _face(b: Dictionary, q: Dictionary, g: int, ground: Callable) -> void:
	var trim: Color = q.trim
	var plate: Color = q.plate
	var low: Color = q.low
	if g == 16:
		_dragon(b, q, ground)
		return
	if g == 19:
		_quarters(b, q, ground)
		return
	var raised := func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.075))
	match g:
		9, 10:
			F.gate(b, raised, Vector2(0, -0.3), 0.17, 0.54, 0.0, q, false, 3)
			for k in 4:
				F.block(b, ground.call(Vector3([-0.26, -0.13, 0.13, 0.26][k], 0.52, 0.02)), Basis.IDENTITY, Vector3(0.09, 0.09, 0.09), plate.lightened(0.05), 0.94)
			F.tower(b, ground.call(Vector3(0, 0.46, 0.03)), Basis.IDENTITY, 0.085, 0.16, q, {"high": 0.17 if g == 10 else 0.12, "windows": 3, "sides": 10})
			if g == 10:
				for side in [-1.0, 1.0]:
					_drum(b, q, AT + Vector3(side * 0.41, -0.06, 0.02), 0.076, 0.6, 0.18, "cone", side)
		11:
			F.gate(b, raised, Vector2(0, -0.26), 0.15, 0.46, 0.0, q, false, 3)
			F.tower(b, ground.call(Vector3(0, 0.52, 0.03)), Basis.IDENTITY, 0.1, 0.18, q, {"high": 0.2, "windows": 3, "sides": 10, "flag": q.cape})
			for side in [-1.0, 1.0]:
				_drum(b, q, AT + Vector3(side * 0.44, -0.12, 0.02), 0.07, 0.5, 0.17, "cone", side)
				F.tower(b, ground.call(Vector3(side * 0.24, 0.36, 0.04)), Basis.IDENTITY, 0.06, 0.15, q, {"high": 0.13, "windows": 1, "sides": 8, "lite": true, "merlons": 0})
				_gem(b, ground, Vector2(side * 0.27, -0.2), Vector3(0.034, 0.05, 0.09), q.jewel, trim, "kite")
			_gem(b, ground, Vector2(0, -0.52), Vector3(0.05, 0.085, 0.1), q.jewel, trim, "kite")
		12:
			F.gate(b, raised, Vector2(0, -0.32), 0.18, 0.52, 0.0, q, false, 3, trim.darkened(0.08))
			_roundel(b, ground, Vector2(0, 0.37), 0.1, 0.075, q)
			F.tower(b, AT + Vector3(0, 0.6, 0.02), Basis.IDENTITY, 0.07, 0.09, q, {"high": 0.17, "windows": 0, "sides": 10, "roof": "dome", "merlons": 0})
			for side in [-1.0, 1.0]:
				_drum(b, q, AT + Vector3(side * 0.43, -0.1, 0.02), 0.08, 0.46, 0.17, "dome", side, {"merlons": 0})
		13:
			F.gate(b, raised, Vector2(0, -0.36), 0.16, 0.5, 0.0, q, true, 3)
			_window(b, q, ground, Vector2(0, 0.42), 0.13)
			for side in [-1.0, 1.0]:
				_drum(b, q, AT + Vector3(side * 0.42, -0.12, 0.02), 0.068, 0.48, 0.3, "spire", side, {"merlons": 0})
				# Lancets on either side of the gate.
				P.board(b, ground, P.sized(K.outline([Vector2(0, 0.14), Vector2(0.03, 0.06), Vector2(0.03, -0.12), Vector2(0, -0.12)]), 1.0).map(func(v: Vector2) -> Vector2: return v + Vector2(side * 0.255, 0.04)), [[-0.016, 0.066, trim.darkened(0.1)], [-0.006, 0.088, trim.lightened(0.14)], [0.0, 0.08, trim]], Vector2(side * 0.255, 0.04))
				P.board(b, ground, K.outline([Vector2(0, 0.14), Vector2(0.03, 0.06), Vector2(0.03, -0.12), Vector2(0, -0.12)]).map(func(v: Vector2) -> Vector2: return v + Vector2(side * 0.255, 0.04)), [[0.0, 0.08, q.gem], [0.0, 0.084, (q.gem as Color).lightened(0.4), 0.0]], Vector2(side * 0.255, 0.04), true)
			_gem(b, ground, Vector2(0, -0.6), Vector3(0.036, 0.06, 0.09), q.jewel, trim, "kite")
		14:
			D._aegis(b, q, ground, Vector2(0, 0.02), 0.27, 0.06)
			F.gate(b, ground, Vector2(0, -0.5), 0.07, 0.16, 0.07, q, false, 0)
		15:
			_glacier(b, q, ground)
		17:
			F.gate(b, raised, Vector2(0, -0.32), 0.17, 0.5, 0.0, q, false, 3)
			# The mountain gate's two roofs over the whole wall.
			for tier in 2:
				_eaves(b, q, AT + Vector3(0, 0.44 + 0.15 * tier, 0.03), 0.5 - 0.17 * tier, 0.14 - 0.02 * tier)
			F.tower(b, AT + Vector3(0, 0.68, 0.02), Basis.IDENTITY, 0.06, 0.05, q, {"high": 0.15, "windows": 0, "roof": "pagoda", "merlons": 0})
			for side in [-1.0, 1.0]:
				Tailor.turn(b, ground.call(Vector3(side * 0.29, -0.32, 0.075)), Basis.IDENTITY, [Vector2(0.034, 0.74), Vector2(0.034, 0.08), Vector2(0.05, 0.07), Vector2(0.052, 0.0)], [plate, plate.darkened(0.06), trim.lightened(0.1), trim.darkened(0.1)], 8)
			for c in [[-0.22, -0.4, 0.2, 1.0], [0.24, -0.46, 0.18, -1.0], [0.0, -0.6, 0.16, 1.0]]:
				F.cloud(b, P.on(ground.call(Vector3(c[0], c[1], 0.09)), Basis.IDENTITY), c[2], Color("eef6fc"), Color("9ccfec"), c[3])
		18:
			F.gate(b, raised, Vector2(0, -0.34), 0.19, 0.58, 0.0, q, false, 0, low)
			D.star(b, ground, Vector2(0, -0.08), 0.17, 0.16, trim, Color("fff6d8"))
			for side in [-1.0, 1.0]:
				_drum(b, q, AT + Vector3(side * 0.42, -0.14, 0.02), 0.08, 0.5, 0.17, "dome", side, {"merlons": 0})
				P.filigree(b, ground, Vector2(side * 0.27, 0.3), 0.1, 0.07, trim, side)
			F.tower(b, AT + Vector3(0, 0.6, 0.03), Basis.IDENTITY, 0.086, 0.1, q, {"high": 0.15, "windows": 3, "sides": 10, "roof": "dome", "merlons": 0})
			_gem(b, ground, Vector2(0, -0.52), Vector3(0.045, 0.07, 0.1), q.jewel, trim, "drop")
	if g in [9, 10]:
		P.filigree(b, ground, Vector2(0, 0.32), 0.12, 0.068, trim, 2.2, 0.17)
		for side in [-1.0, 1.0]:
			P.scroll(b, ground, [Vector2(side * 0.08, -0.4), Vector2(side * 0.2, -0.36), Vector2(side * 0.23, -0.2), Vector2(side * 0.21, -0.06)], 0.026, 0.066, trim, 2)
		_gem(b, ground, Vector2(0, -0.47), Vector3(0.04, 0.056, 0.095), q.jewel, trim, "square")


## A sun of gold: a small round boss with rays over the gate.
static func _roundel(b: Dictionary, ground: Callable, at: Vector2, r: float, z: float, q: Dictionary) -> void:
	var trim: Color = q.trim
	D.star(b, ground, at, r * 1.25, z, trim, trim.lightened(0.3))
	_gem(b, ground, at, Vector3(r * 0.36, r * 0.36, z + 0.07), q.jewel, trim)


## The rose window: eight petals of stained light in tracery.
static func _window(b: Dictionary, q: Dictionary, ground: Callable, at: Vector2, r: float) -> void:
	var trim: Color = q.trim
	var ring := func(s: float) -> Array:
		var out := []
		for k in 16:
			var a := TAU * k / 16.0
			out.append(at + Vector2(sin(a), cos(a)) * r * s)
		return out
	P.board(b, ground, ring.call(1.0), [[0.0, 0.06, trim.darkened(0.15)], [r * 0.1, 0.095, trim.lightened(0.15)], [r * 0.22, 0.085, trim]], at)
	P.board(b, ground, ring.call(0.8), [[0.0, 0.07, q.gem], [0.0, 0.074, (q.gem as Color).lightened(0.3), 0.0]], at, true)
	for k in 8:
		var a := TAU * k / 8.0
		var dir := Vector2(sin(a), cos(a))
		var root: Vector3 = ground.call(Vector3(at.x + dir.x * r * 0.2, at.y + dir.y * r * 0.2, 0.08))
		P.tress(b, root, Vector3(dir.x, dir.y, 0), Vector3(0, 0, 1), r * 0.66, r * 0.2, trim, trim.lightened(0.1), 0.0, 0.0, {"rows": 2})
	_gem(b, ground, at, Vector3(r * 0.26, r * 0.26, 0.12), q.jewel, trim)


## A roof seen from its front: tiles running down to eaves that turn up at the ends.
static func _eaves(b: Dictionary, q: Dictionary, at: Vector3, half: float, high: float) -> void:
	var roof: Color = q.roof
	var trim: Color = q.trim
	for face in [1.0, -1.0]:
		var pts := []
		var cols := []
		var outs := []
		for e in [[1.0, 0.5, 0.0, trim], [0.9, 0.52, 0.02, roof.lightened(0.1)], [0.5, 0.7, 0.05, roof], [0.16, 0.92, 0.1, roof.darkened(0.08)], [0.16, 0.93, 0.105, trim], [0.04, 1.0, 0.12, trim.lightened(0.15)], [-0.12, 0.98, 0.1, trim.darkened(0.2)], [-0.14, 0.8, 0.0, trim.darkened(0.35)]]:
			var line := []
			var tint := []
			var out := []
			for k in 17:
				var x := float(k) / 16.0 * 2.0 - 1.0
				var up := 0.6 * high * pow(absf(x), 3.0) * float(e[1])
				line.append(at + Vector3(x * face * half * float(e[1]), high * float(e[0]) + up, face * (float(e[2]) + 0.012)))
				var rib := 0.16 if k % 2 == 1 and float(e[0]) > 0.15 and e[0] != 1.0 else 0.0
				tint.append((e[3] as Color).darkened(rib))
				out.append(Vector3(0, 0.6 if float(e[0]) > 0.0 else -0.8, face))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)


## The glacier's wall: great facets of ice round a gate the frost has closed, light in it.
static func _glacier(b: Dictionary, q: Dictionary, ground: Callable) -> void:
	var white := GearFinish.gem(Color("eefaff"))
	for side in [-1.0, 1.0]:
		for c in [[[Vector2(0.17, 0.4), Vector2(0.26, 0.44), Vector2(0.34, 0.3), Vector2(0.27, 0.16)], q.plate], [[Vector2(0.23, 0.12), Vector2(0.3, 0.16), Vector2(0.38, -0.05), Vector2(0.28, -0.22), Vector2(0.22, -0.08)], q.low], [[Vector2(0.2, -0.24), Vector2(0.28, -0.26), Vector2(0.18, -0.42), Vector2(0.06, -0.5)], q.plate]]:
			var line := []
			var mid := Vector2.ZERO
			for v in c[0]:
				line.append(Vector2(v.x * side, v.y))
				mid += Vector2(v.x * side, v.y) / c[0].size()
			if side < 0.0:
				line.reverse()
			P.board(b, ground, line, [[0.0, 0.05, white], [0.012, 0.1, white], [0.012, 0.13, c[1], 0.0]], mid + Vector2(0.02, 0.03) * side)
	F.gate(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.075)), Vector2(0, -0.3), 0.17, 0.5, 0.0, q, true, 0, q.plate)
	for c in [[-0.07, 0.3, 0.036], [0.07, 0.24, 0.032], [0.0, 0.42, 0.05]]:
		F.crystal(b, ground.call(Vector3(c[0], -0.3, 0.12)), Vector3(float(c[0]) * 1.2, 1.0, 0.1), c[1], c[2], q.low, white)
	_gem(b, ground, Vector2(0, 0.36), Vector3(0.06, 0.1, 0.13), q.jewel, white, "kite")
	_gem(b, ground, Vector2(0, -0.62), Vector3(0.04, 0.075, 0.1), q.jewel, white, "kite")


## Four ward shields joined round the star, the prang of the Guardian over them.
static func _quarters(b: Dictionary, q: Dictionary, ground: Callable) -> void:
	var trim: Color = q.trim
	for side in [-1.0, 1.0]:
		for up in [1.0, -1.0]:
			var turn := Basis(Vector3.BACK, -side * (0.5 if up > 0.0 else 0.32)) * Basis(Vector3.UP, side * 0.22)
			D.ward(b, P.on(ground.call(Vector3(side * 0.34, 0.27 if up > 0.0 else -0.28, 0.075)), turn, 0.8), 0.25 if up > 0.0 else 0.22, q, true)
	# The great star on its disc of azure.
	var ring := []
	for k in 24:
		var a := TAU * k / 24.0
		ring.append(Vector2(sin(a), cos(a)) * 0.235 + Vector2(0, 0.0))
	P.board(b, ground, ring, [[0.0, 0.07, trim.darkened(0.2)], [0.014, 0.15, trim.lightened(0.15)], [0.04, 0.135, trim.darkened(0.06)], [0.04, 0.13, q.plate], [0.066, 0.135, q.plate], [0.066, 0.14, trim], [0.08, 0.13, (q.deep as Color)], [0.08, 0.17, q.low, 0.0]])
	D.star(b, ground, Vector2.ZERO, 0.27, 0.16, trim, q.gem)
	_gem(b, ground, Vector2.ZERO, Vector3(0.05, 0.05, 0.27), q.jewel, trim)
	var profile := []
	var ramp := []
	var y := 0.0
	for k in 3:
		var r: float = [0.1, 0.072, 0.048][k]
		var h: float = [0.056, 0.05, 0.044][k]
		var field: Color = q.low if k % 2 == 0 else q.plate
		for v in [[1.0, 0.0, trim.darkened(0.2)], [1.12, 0.012, trim.lightened(0.16)], [0.95, 0.022, trim.darkened(0.1)], [0.95, 0.022, field.darkened(0.06)], [0.78, h, field.lightened(0.12)]]:
			profile.push_front(Vector2(r * float(v[0]), y + float(v[1])))
			ramp.push_front(v[2])
		y += h
	for v in [[0.044, 0.0, trim.darkened(0.1)], [0.05, 0.012, trim.lightened(0.2)], [0.02, 0.026, trim], [0.0005, 0.1, trim.lightened(0.35)]]:
		profile.push_front(Vector2(v[0], y + float(v[1])))
		ramp.push_front(v[2])
	Tailor.turn(b, AT + Vector3(0, 0.53, 0.03), Basis.IDENTITY, profile, ramp, 10)
	_gem(b, ground, Vector2(0, -0.6), Vector3(0.045, 0.08, 0.1), q.jewel, trim, "kite")


## The dragon lies round the jade gate: tail at the foot, his body over the wall's crown,
## his head come down before the gate with the pearl in it.
static func _dragon(b: Dictionary, q: Dictionary, ground: Callable) -> void:
	var trim: Color = q.trim
	F.gate(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.07)), Vector2(0, -0.34), 0.19, 0.54, 0.0, q, false, 0)
	K.boss(b, ground.call(Vector3(0, -0.08, 0.08)), Basis.IDENTITY, 0.13, 0.13, GearFinish.pearl(Color("fff4e2")), 14)
	var path := []
	var inner := []
	var n := 34
	for i in n + 1:
		var u := float(i) / n
		var a := deg_to_rad(lerpf(-196.0, 122.0, u))
		var r := 1.0 + 0.09 * sin(u * TAU * 3.0)
		path.append(AT + Vector3(sin(a) * 0.36 * r, cos(a) * 0.5 * r - 0.03, 0.11 + 0.035 * cos(u * TAU * 3.0)))
		inner.append(AT + Vector3(sin(a) * 0.1, cos(a) * 0.2, 0.0))
	P.serpent(b, path, inner, func(u: float) -> float: return 0.012 + 0.076 * pow(sin(PI * clampf(0.03 + u * 0.74, 0.0, 1.0)), 0.7), q.hide, q.belly, q.fin, q.tip, 2)
	var look := {"hide": q.hide, "belly": q.belly, "horn": q.horn, "fin": q.fin, "tip": q.tip, "gem": q.eye}
	var nose := Vector3(-0.92, 0.2, 0.3).normalized()
	var up := Vector3(0.25, 1.0, 0.45)
	up = (up - nose * nose.dot(up)).normalized()
	P.dragon(b, AT + Vector3(0.3, -0.26, 0.23), Basis(up.cross(nose), up, nose), 0.26, look, {"grand": 2, "glow": true})
	_gem(b, ground, Vector2(0, 0.42), Vector3(0.04, 0.05, 0.1), q.jewel, trim, "square")
