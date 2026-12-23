extends RefCounted
## The gods' greatshield of the defender, after the one the hero has always known: a heater
## of deep blue in broad gold, the ringed cross of light on it with the rose pearl in its
## heart, wings of gold leaves at its shoulders, small guardian shields at its foot. Now of
## one house with the white and lapis outfit: a sun's glory behind it, a band of white,
## laurel round the pearl. Drawn low, so that the hero looks over it.
## WeaponKit's grip frame: the handle at the origin, the face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const D := preload("res://characters/regalia/defender_regalia.gd")
const AT := Vector3(0, 0.04, 0.09)
const LIGHT := Color("8ff2ff")
const ROSE := Color("f27ad8")


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "greatshield":
		return false
	P.forge(root, "divine_defender_greatshield", "defender", func(b: Dictionary) -> void:
		var made := StarGearArt._builder()
		_draw(made)
		K.add(b, made, Transform3D(Basis.from_scale(Vector3(1.16, 1.16, 1.5)), Vector3(0, -0.3, 0))))
	return true


static func _draw(b: Dictionary) -> void:
	var q := D.dress(GearFinish.palette(StarGearData.palette(200, "defender")), Regalia.DIVINE)
	var trim: Color = q.trim
	var navy := GearFinish.metal(Color("16296a"))
	var steel := GearFinish.metal(Color("4a5468"))
	q.gem = LIGHT
	q["snow"] = GearFinish.feather(Color("f0ece4"))
	q["gild"] = GearFinish.feather(Color("d0903a"))
	var line := K.outline([Vector2(0, 0.5), Vector2(0.2, 0.47), Vector2(0.44, 0.56), Vector2(0.45, 0.1), Vector2(0.38, -0.24), Vector2(0.22, -0.5), Vector2(0, -0.72)], 1)
	F.block(b, Vector3(0, -0.03, 0.0), Basis.IDENTITY, Vector3(0.3, 0.06, 0.05), GearFinish.tag(q.dark, GearFinish.CLOTH))
	var ground := P.on(AT, Basis.IDENTITY, 1.3, 2.6)
	P.back(b, ground, line, trim, GearFinish.tag((q.deep as Color).lightened(0.05), GearFinish.CLOTH), Color("7a4c2c"), [0.2, -0.22], 0.33)
	_behind(b, q, steel)
	# Broad gold, a band of white, a gold bead, the deep blue field.
	P.board(b, ground, line, [[0.0, 0.0, trim.darkened(0.22)], [0.022, 0.06, trim], [0.05, 0.08, trim.lightened(0.18)], [0.08, 0.056, trim.darkened(0.12)], [0.08, 0.054, (q.plate as Color).darkened(0.2)], [0.122, 0.062, q.plate], [0.122, 0.066, trim], [0.138, 0.08, trim.lightened(0.16)], [0.154, 0.066, trim.darkened(0.06)], [0.154, 0.062, navy.darkened(0.3)], [0.18, 0.07, navy], [0.18, 0.1, navy.lightened(0.08), 0.0]], Vector2(0, 0.0))
	var heart := Vector2(0, 0.05)
	var face := func(v: Vector3) -> Vector3: return ground.call(v + Vector3(heart.x, heart.y, 0))
	# Two rings of light in gold, the long cross through them.
	for e in [[0.262, 0.034, 0.012], [0.165, 0.028, 0.01]]:
		_ring(b, face, e[0], e[1], 0.09 if e[0] > 0.2 else 0.1, trim, false)
		_ring(b, face, e[0], e[2], 0.112 if e[0] > 0.2 else 0.12, LIGHT, true)
	for k in 8:
		var a := k * PI * 0.25
		var dir := Vector2(sin(a), cos(a))
		var side := Vector2(dir.y, -dir.x)
		var great := k % 2 == 0
		var long: float = [0.36, 0.2, 0.31, 0.2, 0.52, 0.2, 0.31, 0.2][k]
		var w := 0.052 if great else 0.036
		var arm := [dir * 0.06 - side * w * 0.6, dir * long * 0.46 - side * w, dir * long, dir * long * 0.46 + side * w, dir * 0.06 + side * w * 0.6]
		P.board(b, face, arm, [[0.0, 0.09, trim.darkened(0.14)], [0.0, 0.135, trim.lightened(0.2), 0.0]], dir * long * 0.42)
		if great:
			var seam := [dir * 0.08, dir * long * 0.46 - side * 0.016, dir * long * 0.92, dir * long * 0.46 + side * 0.016]
			P.board(b, face, seam, [[0.0, 0.134, LIGHT], [0.0, 0.14, Color.WHITE, 0.0]], dir * long * 0.42, true)
	# The rose pearl in a wreath of small gold leaves, a spark of light in it.
	for k in 12:
		var a := TAU * k / 12.0
		P._leaf(b, face, Vector3(sin(a) * 0.075, cos(a) * 0.075, 0), Vector3(sin(a), cos(a), 0), 0.075, 0.126, trim, trim.lightened(0.25))
	K.boss(b, face.call(Vector3(0, 0, 0.12)), Basis.IDENTITY, 0.088, 0.1, GearFinish.pearl(ROSE), 14)
	K.arc(b, face.call(Vector3(0, 0, 0.13)), Basis.IDENTITY, 0.094, 0.026, 0.02, -180.0, 180.0, trim.lightened(0.1), 16)
	K.boss(b, face.call(Vector3(0, 0, 0.205)), Basis.IDENTITY, 0.034, 0.026, LIGHT.lightened(0.4), 6, true)
	# Set stones in the white band, laurel at the foot.
	for side in [-1.0, 1.0]:
		for e in [Vector2(0.335, 0.41), Vector2(0.35, 0.09), Vector2(0.262, -0.29)]:
			_gem(b, ground, Vector2(side * e.x, e.y), Vector3(0.024, 0.034, 0.1), q.jewel, trim, "kite")
		P.laurel(b, ground, [Vector2(side * 0.02, -0.5), Vector2(side * 0.14, -0.41), Vector2(side * 0.24, -0.2)], 0.085, 4, 0.086, trim, trim.lightened(0.22))
	_gem(b, ground, Vector2(0, -0.55), Vector3(0.04, 0.062, 0.11), GearFinish.gem(ROSE), trim, "drop")
	_gem(b, ground, Vector2(0, 0.45), Vector3(0.036, 0.036, 0.11), GearFinish.gem(ROSE), trim, "square")


static func _ring(b: Dictionary, map: Callable, r: float, wide: float, z: float, color: Color, lit: bool) -> void:
	var n := 28
	var pts := [[], [], []]
	var cols := [[], [], []]
	for k in n + 1:
		var a := TAU * k / n
		var o := Vector3(sin(a), cos(a), 0)
		pts[0].append(map.call(o * (r - wide * 0.5) + Vector3(0, 0, z)))
		pts[1].append(map.call(o * r + Vector3(0, 0, z + wide * 0.4)))
		pts[2].append(map.call(o * (r + wide * 0.5) + Vector3(0, 0, z)))
		for j in 3:
			cols[j].append([color.darkened(0.12), color.lightened(0.2), color.darkened(0.05)][j] if not lit else color.lightened(0.3 if j == 1 else 0.0))
	K.grid(b, pts, cols, Vector3(0, 0, 1), lit)


## A set stone on the board, its foot sunk no deeper than the plate.
static func _gem(b: Dictionary, ground: Callable, at: Vector2, size: Vector3, color: Color, metal: Color, shape: String) -> void:
	P.stone(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.05)), at, size - Vector3(0, 0, 0.05), color, metal, shape)


## The glory behind the wall: gold rays, the leaf wings at its shoulders, three flames of
## light over the brow, the guardian shields and the sword it was sheathed over.
static func _behind(b: Dictionary, q: Dictionary, steel: Color) -> void:
	var trim: Color = q.trim
	var ray := func(at: Vector2, deg: float, long: float, width: float, root: Color, tip: Color, z: float, o: Dictionary, curl := 0.0) -> void:
		var a := deg_to_rad(deg)
		for face in [1.0, -1.0]:
			P.tress(b, AT + Vector3(at.x, at.y, z + 0.004 * face), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), long, width, root, tip, curl * face, 0.0, o)
	for side in [-1.0, 1.0]:
		# The glory: broad rays between the wings and the foot.
		for e in [[0.4, -0.06, 98.0, 0.34], [0.37, -0.2, 116.0, 0.3], [0.28, -0.36, 136.0, 0.3]]:
			ray.call(Vector2(side * float(e[0]), e[1]), side * float(e[2]), e[3], 0.13, trim.darkened(0.06), trim.lightened(0.2), -0.03, {"rows": 2, "taper": 1.0, "crease": 0.24})
		# The wings: long white leaves rimmed in gold, gold ones over them.
		for k in 4:
			var u := k / 3.0
			ray.call(Vector2(side * (0.38 + 0.03 * u), 0.42 - 0.22 * u), side * lerpf(62.0, 108.0, u), 0.6 - 0.12 * u, 0.17, q.snow, (q.snow as Color).lightened(0.2), -0.02 - 0.004 * k, {"rows": 3, "rim": trim, "edge": 0.17, "taper": 0.62, "crease": 0.18}, -0.22 * side)
		for k in 3:
			var u := k / 2.0
			ray.call(Vector2(side * (0.38 + 0.02 * u), 0.38 - 0.18 * u), side * lerpf(70.0, 102.0, u), 0.36 - 0.05 * u, 0.15, q.gild, (q.gild as Color).lightened(0.2), 0.012, {"rows": 3, "taper": 0.62, "crease": 0.2}, -0.22 * side)
		# Guardian shields of the host.
		for e in [[0.6, -0.36, 0.5, 0.1], [0.42, -0.6, 0.72, 0.09]]:
			var turn := Basis(Vector3.BACK, -side * float(e[2]) * 0.6)
			D.ward(b, P.on(AT + Vector3(side * float(e[0]), e[1], 0.0), turn), e[3], q, true)
			P.stone(b, P.on(AT + Vector3(side * float(e[0]), e[1], 0.03), turn), Vector2.ZERO, Vector3(0.024, 0.024, 0.03), GearFinish.gem(ROSE), trim, "square")
	for e in [[0.0, 0.48, 0.14, 0.045], [0.12, 0.45, 0.1, 0.036]]:
		for side in ([1.0] if e[0] == 0.0 else [-1.0, 1.0]):
			F.crystal(b, AT + Vector3(side * float(e[0]), e[1], -0.005), Vector3(side * float(e[0]) * 1.4, 1, 0).normalized(), e[2], e[3], LIGHT.darkened(0.12), LIGHT.lightened(0.5), true)
	# The sword's dark point below.
	P.blade(b, AT + Vector3(0, -0.64, -0.03), Basis(Vector3.BACK, PI), [[0.0, -0.07, 0.07, 0.03], [0.2, -0.06, 0.06, 0.026], [0.33, 0.0, 0.0, 0.0]], [[0.0, 0.7, steel.darkened(0.2)], [0.2, 1.0, trim], [0.2, 0.8, steel], [0.7, 0.6, steel.lightened(0.1)], [1.0, 0.0, GearFinish.metal(Color("e0e6f0"))]])
