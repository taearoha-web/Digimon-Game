extends RefCounted
## The archmage's staves (Arsenal: the hand at the origin, +Y up the shaft, face +Z): from a
## gnarled branch holding a shard, through the crescent and the compass, to the sun of eight
## blades, the spire of ice, the armillary, the eclipse in its horns, the turning galaxy,
## the dragon curled over its pearl, the cloud's moon, heaven's lotus and the Chatur's wheel
## of the Infinite Arcana. Each is cut from the same cloth and gold as its robe.

const R := preload("res://characters/regalia/robe_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const TOP := Vector3(0, 2.05, 0)
const FACE := Basis.IDENTITY


## Held, a staff shows its side to whoever stands before the mage: its head is set a little
## round the shaft, so the emblem is seen from the front, the side and behind.
static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var own := StarGearArt._builder()
	own["motif"] = b.get("motif", "")
	_whole(own, p, rank)
	R.K.add(b, own, Transform3D(Basis(Vector3.UP, deg_to_rad(-35.0)), Vector3.ZERO))


static func _whole(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := M.dress(p, rank)
	if rank == Regalia.DRAGON:
		_dragon(b, q)
		return
	match int(q.g):
		M.NOVICE: _branch(b, q, rank - Regalia.PLAIN)
		M.SCHOLAR: _claw(b, q)
		M.OFFICER: _crescent(b, q)
		M.CHAMPION: _compass(b, q)
		M.STAR: _sun(b, q)
		M.CRYSTAL: _ice(b, q)
		M.ASTROLABE: _armillary(b, q)
		M.ECLIPSE: _eclipse(b, q)
		M.GALAXY: _galaxy(b, q)
		M.CLOUD: _cloud(b, q)
		M.HEAVEN: _lotus(b, q)
		M.ARCANA: _wheel(b, q)


## A glint of light in the stone, before and behind: the staff's own colour, awake.
static func _spark(b: Dictionary, at: Vector3, r: float, color: Color, deep := 0.12) -> void:
	var light := Color.from_hsv(color.h, maxf(0.3, color.s * 0.55), 1.0)
	for face in 2:
		var turn := Basis(Vector3.UP, PI * face)
		Weaver.star(b, at + turn.z * deep, turn, r, 4, light, true, 0.2, 0.12, 1.0, 1.5)


## The apprentice's branch: a crook of living wood round a raw shard; bound in copper, then
## silver, then gold as he learns.
static func _branch(b: Dictionary, q: Dictionary, t: int) -> void:
	var wood := [Color("7a4f2c"), Color("6c4730"), Color("5a4038")][t] as Color
	var path := Tailor.curve([Vector3(0.02, -0.85, 0), Vector3(-0.025, -0.4, 0.01), Vector3(0, 0, 0), Vector3(0.02, 0.6, -0.01), Vector3(-0.03, 1.15, 0), Vector3(0.03, 1.55, 0), Vector3(0.26, 1.78, 0.0), Vector3(0.3, 2.07, 0), Vector3(0.09, 2.28, 0), Vector3(-0.15, 2.18, 0), Vector3(-0.18, 1.98, 0), Vector3(-0.08, 1.92, 0)], 3)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(lerpf(0.062, 0.022, pow(u, 1.8)) * (1.0 + 0.12 * sin(u * 37.0)))
	R.tube(b, path, radii, [wood.darkened(0.3), wood, wood.lightened(0.1)], 8)
	R.tube(b, Tailor.curve([Vector3(-0.02, 1.2, 0), Vector3(-0.17, 1.42, 0.01), Vector3(-0.18, 1.64, 0)], 3), [0.036, 0.032, 0.028, 0.024, 0.019, 0.013, 0.006], [wood, wood.lightened(0.1)], 6)
	for k in 2 + t:
		var at := [Vector3(-0.18, 1.6, 0), Vector3(0.12, 1.66, 0.03), Vector3(0.29, 1.98, 0.02), Vector3(-0.14, 2.2, 0.02)][k] as Vector3
		R.leaf(b, at, R.spun([-28.0, 64.0, 82.0, -40.0][k]), 0.2, 0.1, "leaf", Color("3f7a3c"), [Color("5fa548"), Color("9ccc5c")], 0.02, 0.2, 0.0, 0.006, 4, 0.12, Color("4f9040"))
	Weaver.crystal(b, Vector3(0.05, 1.76, 0), FACE, 0.2, 0.42, q.gem, false)
	Weaver.crystal(b, Vector3(0.14, 1.78, 0.02), R.spun(28.0), 0.1, 0.22, q.gem2, false, 5)
	_spark(b, Vector3(0.05, 1.98, 0), 0.055, q.gem, 0.1)
	for y: float in [-0.17, 0.17, 1.24] if t < 2 else [-0.17, 0.17, 0.72, 1.24]:
		R.lathe(b, Vector3(0, y, 0), FACE, [[0.03, 0.058, q.metal], [0.018, 0.072, q.metal], [-0.018, 0.072, q.metal], [-0.03, 0.058, q.metal]], 8)
	R.lathe(b, Vector3.ZERO, FACE, [[0.14, 0.064, q.main], [0.07, 0.07, q.main], [0.06, 0.062, q.main], [-0.06, 0.07, q.main], [-0.07, 0.062, q.main], [-0.14, 0.064, q.main]], 8)
	R.tassel(b, Vector3(0.075, 1.2, 0.02), 0.2, q.second, q.metal)


## The turned shaft: lacquer between gold rings, a silk-bound grip, a spiral of gold inlay,
## a finial below and a cup of leaves under the head.
static func _shaft(b: Dictionary, q: Dictionary, lacquer: Color, neck := true) -> void:
	var g: int = q.g
	var w := 0.046 + 0.0012 * g
	var m: Color = q.metal
	var grip: Color = GearFinish.tag(q.second if g not in [M.HEAVEN] else q.deep, GearFinish.CLOTH)
	var rows := [[1.62, w * 0.8, m], [1.56, w * 1.9, m], [1.5, w * 1.95, m], [1.44, w * 1.1, m], [1.4, w * 1.35, m], [1.36, w * 0.95, m], [1.36, w * 0.92, lacquer], [0.86, w, lacquer], [0.86, w * 1.3, m], [0.78, w * 1.3, m], [0.78, w, lacquer], [0.24, w, lacquer], [0.24, w * 1.4, m], [0.17, w * 1.4, m], [0.17, w * 1.15, grip], [0.06, w * 1.28, grip], [-0.06, w * 1.15, grip], [-0.17, w * 1.2, grip],
		[-0.17, w * 1.4, m], [-0.24, w * 1.4, m], [-0.24, w, lacquer], [-0.6, w * 0.95, lacquer], [-0.6, w * 1.25, m], [-0.68, w * 1.45, m], [-0.74, w * 0.8, m]]
	if not neck:
		rows = rows.slice(6)
	R.lathe(b, Vector3.ZERO, FACE, rows, 9)
	if g >= M.CHAMPION:
		for s in 2:
			var path := []
			var outs := []
			var widths := []
			for i in 13:
				var u := i / 12.0
				var a := TAU * (1.1 * u + 0.5 * s)
				outs.append(Vector3(sin(a), 0, cos(a)))
				path.append(outs[-1] * (w + 0.002) + Vector3(0, lerpf(0.28, 0.76, u), 0))
				widths.append(0.012)
			R.strap(b, path, outs, widths, 0.008, m, null, false)
	# The finial: a spike, a set crystal from the star staves on.
	if g < M.STAR:
		R.lathe(b, Vector3.ZERO, FACE, [[-0.74, 0.03, m], [-0.78, 0.046, m], [-0.88, 0.002, m]], 7)
	else:
		Weaver.crystal(b, Vector3(0, -0.7, 0), Basis(Vector3.BACK, PI), 0.1, 0.17, q.gem, false, 6, 0.3)
	if g >= M.OFFICER and neck:
		for s: float in [-1.0, 1.0]:
			R.leaf(b, Vector3(s * 0.05, 1.5, 0.0), R.spun(s * 52.0), 0.25 + 0.012 * g, 0.12, "leaf", m, [q.second, q.main] if g >= M.STAR else [m, m], 0.0, 0.18, -s * 0.05, 0.01, 4, 0.22, m)
	if g >= M.STAR and neck:
		R.stone(b, Vector3(0, 1.53, 0.09), FACE, Vector3(0.09, 0.11, 0.045), q.gem, m, "drop")


## Silk tied under the head, blown to one side.
static func _silk(b: Dictionary, q: Dictionary, both := false, long := 0.62) -> void:
	for s: float in ([-1.0, 1.0] if both else [1.0]):
		var root := Vector3(s * 0.05, 1.4, -0.03)
		R.sash(b, Tailor.curve([root, root + Vector3(s * 0.17, -long * 0.25, -0.03), root + Vector3(s * 0.13, -long * 0.6, 0.03), root + Vector3(s * 0.26, -long, -0.02)], 3), Vector3(1, 0, 0.4 * s), 0.1, [q.main, q.second, q.pale], q.metal, 1.35, Vector3(0, 0, 1))


## Lv.40-60: a shard held in four turned claws.
static func _claw(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, Color("5a3626"))
	Weaver.crystal(b, Vector3(0, 1.6, 0), FACE, 0.32, 0.82, q.gem, false, 6, 0.55)
	_spark(b, Vector3(0, 2.05, 0), 0.075, q.gem, 0.16)
	for k in 4:
		var turn := R.turned(90.0 * k + 45.0)
		var path := Tailor.curve([Vector3(0, 1.5, 0.04), Vector3(0, 1.68, 0.24), Vector3(0, 1.98, 0.27), Vector3(0, 2.26, 0.12)], 2)
		var outs := []
		for i in path.size():
			path[i] = turn * (path[i] as Vector3)
			outs.append(turn * Vector3(0, 0.1, 1))
		R.strap(b, path, outs, [0.04, 0.055, 0.058, 0.052, 0.042, 0.028, 0.006], 0.03, q.metal, null, true)
	R.lathe(b, Vector3(0, 1.8, 0), FACE, [[0.026, 0.236, q.metal], [0.0, 0.262, q.metal], [-0.026, 0.236, q.metal]], 14)
	_silk(b, q, false, 0.5)


## Lv.70-90: a broad moon inlaid with silk blue, a compass star riding in it.
static func _crescent(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	R.crescent(b, TOP, FACE, 0.5, 0.42, 88.0, 0.05, q.metal, q.band, true, 16)
	M._star(b, TOP + Vector3(0, 0.07, 0), FACE, 0.24, q)
	M._star(b, TOP + Vector3(0, 0.07, 0), Basis(Vector3.UP, PI), 0.22, q)
	_spark(b, TOP + Vector3(0, 0.07, 0), 0.05, q.gem, 0.125)
	for s: float in [-1.0, 1.0]:
		Weaver.star(b, TOP + Vector3(s * 0.36, 0.42, 0), FACE, 0.07, 4, q.metal, false, 0.36, 0.3, 1.0, 1.4)
		R.drop(b, TOP + Vector3(s * 0.34, -0.36, 0), 0.17, q.gem, q.metal)
	_silk(b, q)


## Lv.100: the compass of the stars in a graved ring.
static func _compass(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	R.ring(b, TOP, FACE, 0.42, 0.066, 0.045, q.metal, q.band, true, 24)
	for s in 2:
		var turn := Basis(Vector3.UP, PI * s)
		Weaver.star(b, TOP + turn.z * 0.01, turn, 0.32, 8, q.metal, false, 0.34, 0.2, 1.46, 1.1)
		R.stone(b, TOP + turn.z * 0.06, turn, Vector3(0.2, 0.2, 0.09), q.gem, q.metal)
	_spark(b, TOP, 0.07, q.gem, 0.16)
	for k in 8:
		if k == 4:
			continue
		var turn := R.spun(45.0 * k)
		R.leaf(b, TOP + turn * Vector3(0, 0.47, 0), turn, 0.22 if k % 2 == 0 else 0.13, 0.11, "point", q.metal, [q.metal, q.metal], 0.0, 0.2, 0.0, 0.01, 3, 0.2, q.metal)
	for s: float in [-1.0, 1.0]:
		R.drop(b, TOP + Vector3(s * 0.3, -0.37, 0), 0.17, q.gem, q.metal)
	_silk(b, q, true)


## ★50: a sun of eight blades round an emerald.
static func _sun(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	for face in 2:
		var side := Basis(Vector3.UP, PI * face)
		for ring in 2:
			for k in 8:
				var turn := side * R.spun(45.0 * k + 22.5 * ring)
				R.leaf(b, TOP + turn * Vector3(0, 0.12, 0.012 + 0.03 * (1 - ring)), turn, [0.44, 0.42][ring] * (1.0 if k % 2 == 0 else 0.86), [0.17, 0.2][ring], "point", q.metal, [q.metal, q.metal] if ring == 0 else [q.second, q.main], -0.03, 0.18, 0.0, 0.012, 3, 0.2)
		R.ring(b, TOP + side.z * 0.05, side, 0.19, 0.035, 0.03, q.metal, null, false, 16)
	R.ball(b, TOP, 0.165, [q.gem2, q.gem, q.gem], 12, 7)
	_spark(b, TOP, 0.1, q.gem, 0.175)
	for k in 4:
		var turn := R.spun([-62.0, -22.0, 22.0, 62.0][k])
		Weaver.star(b, TOP + turn * Vector3(0, 0.7, 0), turn, 0.065, 4, q.metal, false, 0.36, 0.3, 1.0, 1.4)
	_silk(b, q, true)


## ★100: a spire of ice in silver flames.
static func _ice(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.main, GearFinish.CLOTH))
	Weaver.crystal(b, Vector3(0, 1.6, 0), FACE, 0.36, 1.16, q.gem, false, 6, 0.5)
	_spark(b, TOP + Vector3(0, 0.12, 0), 0.1, q.gem, 0.19)
	for s: float in [-1.0, 1.0]:
		Weaver.crystal(b, Vector3(s * 0.1, 1.62, 0.05), R.spun(s * 24.0), 0.19, 0.66, q.gem2, false, 6, 0.5)
		Weaver.crystal(b, Vector3(s * 0.12, 1.6, -0.04), R.spun(s * 46.0), 0.14, 0.42, q.gem, false, 5, 0.5)
		Weaver.crystal(b, Vector3(s * 0.62, 2.02, 0), R.spun(s * 8.0), 0.12, 0.36, q.gem, false, 5, 0.5)
		for k in 2:
			var line := Tailor.curve([Vector3(0, 1.5, 0), Vector3(s * (0.3 + 0.12 * k), 1.6 - 0.04 * k, 0), Vector3(s * (0.42 + 0.14 * k), 1.88 - 0.1 * k, 0), Vector3(s * (0.3 + 0.24 * k), 2.24 - 0.3 * k, 0), Vector3(s * (0.36 + 0.36 * k), 2.52 - 0.46 * k, 0)], 2)
			var wide := []
			for i in line.size():
				wide.append([0.07, 0.05][k] * sin(PI * clampf(0.16 + 0.84 * float(i) / (line.size() - 1), 0.0, 1.0)))
			R.strap(b, line, FACE.z, wide, 0.045, q.metal, q.main if k == 0 else null, true)
	R.lathe(b, Vector3(0, 1.76, 0), FACE, [[0.03, 0.2, q.metal], [0.0, 0.235, q.metal], [-0.03, 0.2, q.metal]], 14)
	_silk(b, q, true)


## ★150: a small heaven: a globe of night in three graved rings.
static func _armillary(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	var night := GearFinish.gem(Color("2456d8"))
	R.ball(b, TOP, 0.2, [GearFinish.gem(Color("4a9cff")), night, night], 12, 7)
	Weaver.star(b, TOP, FACE, 0.24, 8, q.metal, false, 0.3, 0.9, 1.3)
	_spark(b, TOP, 0.1, night, 0.22)
	R.ring(b, TOP, FACE, 0.5, 0.06, 0.042, q.metal, q.band, true, 26)
	for k in 2:
		var turn := Basis.from_euler([Vector3(1.1, 0.0, 0.42), Vector3(1.25, 0.0, -0.5)][k])
		R.ring(b, TOP, turn, 0.41 - 0.07 * k, 0.03, 0.022, q.metal, [q.second, null][k], true, 22)
		R.ball(b, TOP + turn * Vector3(sin(0.8 + 2.4 * k), cos(0.8 + 2.4 * k), 0) * (0.41 - 0.07 * k), 0.065, [[q.gem2, q.gem][1 - k]], 9, 5)
	R.crescent(b, TOP + Vector3(0, -0.02, 0), FACE, 0.64, 0.24, 170.0, 0.05, q.metal, null, true, 14)
	M._star(b, TOP + Vector3(0, 0.62, 0), FACE, 0.13, q)
	for s: float in [-1.0, 1.0]:
		Weaver.star(b, TOP + Vector3(s * 0.66, 0.12, 0), FACE, 0.09, 4, q.metal, false, 0.36, 0.3, 1.0, 1.4)
	_silk(b, q, true)


## ★200: the black sun burning in the horns of a gold moon.
static func _eclipse(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	R.ball(b, TOP, 0.235, [GearFinish.gem(Color("2a0c34")), GearFinish.gem(Color("12061c"))], 14, 8)
	R.ring(b, TOP, FACE, 0.275, 0.034, 0.05, q.metal, q.gem, true, 22)
	_spark(b, TOP + Vector3(-0.08, 0.08, 0), 0.1, q.gem, 0.22)
	R.crescent(b, TOP, FACE, 0.62, 0.36, 74.0, 0.06, q.metal, q.second, true, 18)
	for k in 8:
		if k == 4:
			continue
		var turn := R.spun(45.0 * k)
		var big := k % 2 == 0
		R.leaf(b, TOP + turn * Vector3(0, 0.6 if k != 0 else 0.32, 0), turn, [0.24, 0.17][0 if big else 1] * (1.5 if k == 0 else 1.0), 0.13, "flame", q.metal, [q.gem, q.gem2] if k == 0 else [q.metal, q.metal], 0.0, 0.2, 0.03, 0.012, 4, 0.24, q.metal)
	for s: float in [-1.0, 1.0]:
		R.stone(b, TOP + Vector3(s * 0.4, -0.3, 0.05), FACE, Vector3(0.1, 0.1, 0.045), q.gem, q.metal)
		R.drop(b, TOP + Vector3(s * 0.5, -0.42, 0), 0.2, q.gem, q.metal)
	_silk(b, q, true, 0.72)


## ★250: two arms of a galaxy winding round their star, a planet's rings about them.
static func _galaxy(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	for arm in 2:
		var turn := R.spun(180.0 * arm)
		var path := []
		var widths := []
		for i in 17:
			var u := i / 16.0
			var a := 0.5 + u * 4.0
			path.append(TOP + turn * Vector3(sin(a), cos(a), 0.0) * lerpf(0.15, 0.6, pow(u, 0.9)))
			widths.append(0.082 * pow(sin(PI * clampf(0.08 + u * 0.92, 0.0, 1.0)), 0.7))
		R.strap(b, path, FACE.z, widths, 0.05, q.metal, q.gem if arm == 0 else q.second, true)
		var end: Vector3 = path[-1]
		M._star(b, end, FACE, 0.085, q, 8, false)
	R.ball(b, TOP, 0.17, [q.gem2, q.gem, q.gem], 12, 7)
	_spark(b, TOP, 0.13, q.gem, 0.18)
	var tilt := Basis.from_euler(Vector3(1.22, 0.0, 0.34))
	R.ring(b, TOP, tilt, 0.72, 0.034, 0.02, q.metal, q.deep, true, 30)
	for k in 3:
		var a := deg_to_rad([30.0, 165.0, 285.0][k])
		R.ball(b, TOP + tilt * Vector3(sin(a), cos(a), 0) * 0.72, [0.075, 0.055, 0.06][k], [[q.gem2, q.gem, q.metal][k]], 9, 5)
	for k in 3:
		Weaver.star(b, TOP + [Vector3(-0.42, 0.52, 0), Vector3(0.46, 0.5, 0), Vector3(0.5, -0.42, 0)][k], FACE, [0.08, 0.06, 0.07][k], 4, q.metal, false, 0.34, 0.3, 1.0, 1.3)
	_silk(b, q, true, 0.72)


## ★300: a jade dragon climbs the shaft and rears over its pearl.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var gold := GearFinish.metal(Color("ecae34"))
	var d := {"hide": GearFinish.scale(Color("16946c")), "belly": GearFinish.metal(Color("f0c860")), "fin": GearFinish.feather(Color("2fd0a0")), "horn": gold, "gem": GearFinish.gem(Color("ff4ec4"))}
	var s := q.duplicate()
	s.metal = gold
	s.second = GearFinish.satin(Color("0f6a54"))
	s.main = GearFinish.satin(Color("0c4a40"))
	s.gem = d.gem
	_shaft(b, s, Color("0a3a34"))
	var path := []
	var outs := []
	var radii := []
	var n := 30
	for i in n + 1:
		var u := float(i) / n
		var a := TAU * 2.75 * u + 0.7
		var out := Vector3(sin(a), 0, cos(a))
		outs.append(out)
		path.append(out * lerpf(0.1, 0.17, u) + Vector3(0, lerpf(0.3, 1.52, u), 0))
		radii.append(lerpf(0.02, 0.078, minf(1.0, u * 2.4)))
	for e in [[Vector3(-0.26, 1.7, -0.05), Vector3(-1, -0.3, -0.2), 0.08], [Vector3(-0.38, 1.96, -0.1), Vector3(-1, 0.1, -0.2), 0.08], [Vector3(-0.35, 2.26, -0.12), Vector3(-0.8, 0.7, -0.2), 0.078], [Vector3(-0.16, 2.44, -0.1), Vector3(-0.2, 1, -0.3), 0.076], [Vector3(0.0, 2.45, -0.03), Vector3(0, 1, -0.2), 0.076]]:
		path.append(e[0])
		outs.append((e[1] as Vector3).normalized())
		radii.append(e[2])
	R.wyrm(b, path, outs, radii, d)
	R.wyrm_head(b, Vector3(0.0, 2.43, 0.1), Basis(Vector3.RIGHT, 0.32), 0.27, d)
	var pearl := TOP + Vector3(0.02, -0.06, 0.02)
	R.ball(b, pearl, 0.21, [GearFinish.pearl(Color("ffe2f6")), GearFinish.pearl(Color("ff9ae0"))], 14, 8)
	_spark(b, pearl, 0.12, d.gem, 0.22)
	R.talons(b, Vector3(-0.3, 1.92, 0.05), pearl, 0.21, d)
	R.talons(b, Vector3(0.22, 1.78, 0.04), pearl, 0.21, d)
	R.tube(b, Tailor.curve([Vector3(0.12, 1.5, 0.08), Vector3(0.3, 1.6, 0.06), Vector3(0.23, 1.77, 0.04)], 2), [0.06, 0.055, 0.05, 0.045, 0.04], [d.hide, d.hide], 7)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			R.leaf(b, Vector3(side * 0.08, 1.58, -0.03), R.spun(side * (38.0 + 34.0 * k)), 0.5 - 0.1 * k, 0.15, "flame", gold, [s.second, d.fin], 0.0, 0.18, side * 0.08, 0.01, 5, 0.24, gold)
	_silk(b, s, true, 0.6)


## ★350: a moon rolled out of cloud, a drop of clear sky in it.
static func _cloud(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(q.pale)
	_shaft(b, q, GearFinish.tag(q.main, GearFinish.CLOTH))
	R.crescent(b, TOP, FACE, 0.56, 0.4, 80.0, 0.06, q.metal, q.main, true, 18)
	for s: float in [-1.0, 1.0]:
		for face in 2:
			var turn := Basis(Vector3.UP, PI * face)
			var hand := s * (1.0 if face == 0 else -1.0)
			R.scroll(b, TOP + Vector3(s * 0.5, -0.16, 0) + turn.z * 0.03, turn, 0.17, 1.35, 0.045, 0.05, pearl, null, 170.0, hand, false, 14)
			R.scroll(b, TOP + Vector3(s * 0.26, -0.44, 0) + turn.z * 0.05, turn, 0.14, 1.3, 0.04, 0.05, pearl, null, 200.0, hand, false, 13)
		for k in 3:
			R.leaf(b, TOP + Vector3(s * (0.5 + 0.02 * k), -0.08 + 0.02 * k, -0.02), R.spun(s * (18.0 + 28.0 * k)), 0.52 - 0.1 * k, 0.13, "leaf", q.metal, [q.main, q.second], 0.0, 0.18, s * 0.06, 0.008, 4, 0.2, q.second)
	R.ball(b, TOP + Vector3(0, 0.06, 0), 0.19, [q.gem, q.gem, GearFinish.gem(Color("1f7fd0"))], 12, 7)
	_spark(b, TOP + Vector3(0, 0.06, 0), 0.11, q.gem, 0.2)
	R.ring(b, TOP + Vector3(0, 0.06, 0), Basis.from_euler(Vector3(1.2, 0.0, -0.3)), 0.3, 0.028, 0.02, q.metal, null, true, 20)
	M._star(b, TOP + Vector3(0, 0.62, 0), FACE, 0.12, q)
	_silk(b, q, true, 0.8)


## ★500: heaven's lotus of jade and pearl under a wheel of white gold.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	var pearl := GearFinish.pearl(Color("ffffff"))
	var jade: Color = GearFinish.satin(Star500Gear.JADE.darkened(0.15))
	_shaft(b, q, GearFinish.pearl(Color("fbf4ff")))
	for ring in 2:
		R.petals(b, Vector3(0, 1.6 + 0.05 * ring, 0), Vector2(0.06, 0.06), 7 - ring, 0.0, 360.0, 128.0 + 22.0 * ring, 0.34 - 0.04 * ring, 0.2 - 0.02 * ring, "leaf", q.metal, [jade, jade] if ring == 0 else [q.second, pearl], 0.06, 0.2, 0.0, 4, 0.16, jade if ring == 0 else pearl)
	R.ring(b, TOP + Vector3(0, 0.06, 0), FACE, 0.44, 0.058, 0.045, q.metal, pearl, true, 26)
	for k in 12:
		if k in [5, 6, 7]:
			continue
		var turn := R.spun(30.0 * k)
		var big := k % 3 == 0
		R.leaf(b, TOP + Vector3(0, 0.06, 0) + turn * Vector3(0, 0.485, 0), turn, 0.32 if big else 0.18, 0.14 if big else 0.1, "point", q.metal, [pearl, q.second] if big else [q.metal, q.metal], 0.0, 0.18, 0.0, 0.01, 3, 0.24, q.metal)
	for face in 2:
		var turn := Basis(Vector3.UP, PI * face)
		Weaver.star(b, TOP + Vector3(0, 0.06, 0), turn, 0.29, 8, q.metal, false, 0.34, 0.2, 1.36)
		R.stone(b, TOP + Vector3(0, 0.06, 0) + turn.z * 0.05, turn, Vector3(0.24, 0.24, 0.12), q.gem, q.metal, "oval", 10)
	_spark(b, TOP + Vector3(0, 0.06, 0), 0.08, q.gem, 0.185)
	R.ring(b, TOP + Vector3(0, 0.06, 0), Basis.from_euler(Vector3(1.2, 0.0, 0.35)), 0.58, 0.022, 0.016, q.metal, null, true, 26)
	R.ball(b, TOP + Vector3(0, 0.94, 0), 0.055, [pearl], 9, 5)
	_silk(b, q, true, 0.8)


## Chatur: the wheel of the Infinite Arcana: the sign of infinity across a ring of gold
## flames, a temple spire above it.
static func _wheel(b: Dictionary, q: Dictionary) -> void:
	_shaft(b, q, GearFinish.tag(q.deep, GearFinish.CLOTH))
	var hub := TOP + Vector3(0, 0.05, 0)
	R.ring(b, hub, FACE, 0.5, 0.07, 0.055, q.metal, q.band, true, 28)
	for k in 14:
		if k in [6, 7, 8]:
			continue
		var turn := R.spun(360.0 / 14.0 * k)
		var lean := 0.0 if k == 0 else (-0.05 if k < 7 else 0.05)
		R.leaf(b, hub + turn * Vector3(0, 0.55, 0), turn, 0.3 if k % 2 == 0 else 0.21, 0.155 if k % 2 == 0 else 0.11, "flame", q.metal, [q.second, q.main] if k % 2 == 0 else [q.metal, q.metal], 0.0, 0.2, lean, 0.012, 4, 0.26, q.metal)
	for face in 2:
		var turn := Basis(Vector3.UP, PI * face)
		M._infinity(b, hub + turn.z * 0.02, turn, 0.42, 0.046, 0.04, q, q.gem2)
		Weaver.star(b, hub + turn.z * 0.06, turn, 0.2, 8, q.metal, false, 0.34, 0.22, 1.5, 1.2)
		R.stone(b, hub + turn.z * 0.1, turn, Vector3(0.14, 0.14, 0.07), q.gem, q.metal)
	_spark(b, hub, 0.06, q.gem2, 0.185)
	# The spire over the wheel.
	R.lathe(b, hub + Vector3(0, 0.8, 0), FACE, [[0.42, 0.002, q.metal], [0.24, 0.022, q.metal], [0.2, 0.05, q.metal], [0.17, 0.03, q.metal], [0.1, 0.075, q.metal], [0.06, 0.045, q.main], [0.0, 0.1, q.metal], [-0.05, 0.05, q.metal]], 9)
	for s: float in [-1.0, 1.0]:
		R.leaf(b, Vector3(s * 0.1, 1.52, 0.0), R.spun(s * 74.0), 0.5, 0.17, "flame", q.metal, [q.main, q.second], 0.0, 0.2, -s * 0.12, 0.01, 5, 0.26, q.metal)
		R.drop(b, hub + Vector3(s * 0.46, -0.4, 0), 0.22, q.gem2, q.metal)
	_silk(b, q, true, 0.8)
