extends RefCounted
## The assassin's divine pair, after the uploaded model: the fang of the eclipse. A long black
## blade that bends like a claw, its edges a line of rose light and an engraved panel of night
## in its face; it rises out of a dark sun, a crescent of rose light about it, the corona's
## bronze rays behind and two sickles of violet lacquer swept up beside the blade; crystals of
## night grow from its back, and a rose diamond hangs in a claw at the butt. The same knife in
## each hand. DivineGearArt asks here first.
const Arms := preload("res://characters/regalia/arms/dagger_arms.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const BACK := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))
## The held size of a knife drawn in the raw size (Arsenal's).
const SIZE := 0.62
const SUN := Vector3(0, 0.37, 0)
const ROSE := Color("ff5c92")


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "dagger":
		return false
	const KEY := "arms_divine_assassin_dagger"
	if not StarGearArt._cache.has(KEY):
		var b := StarGearArt._builder()
		b["motif"] = "assassin"
		_knife(b)
		StarGearArt._store(KEY, b)
	StarGearArt._attach(root, KEY)
	var art := root.get_child(-1) as Node3D
	art.scale = Vector3.ONE * SIZE
	art.set_meta("divine_gear", true)
	art.set_meta("polished", true)
	return true


static func _knife(b: Dictionary) -> void:
	var bronze := F.metal(Color("d9a860"))
	var pale := F.metal(Color("ffe6ba"))
	var silver := F.metal(Color("c9b6f2"))
	var night := [F.metal(Color("120c22")), F.metal(Color("1c1338")), F.metal(Color("3a2870"))]
	var lac := [F.satin(Color("2a1c50")), F.satin(Color("553a9c")), F.satin(Color("a78af0"))]
	var crystal := [F.gem(Color("7a4ce0")), F.gem(Color("b890ff")), F.gem(Color("f0e2ff"))]
	var rose := F.gem(Color("ff4f88"))
	# The blade.
	var n := 16
	var path := []
	for i in n:
		var u := float(i) / (n - 1)
		path.append(Vector3(-0.15 * sin(u * PI * 0.95) + 0.27 * u * u * u, SUN.y + 0.06 + 1.42 * u, 0))
	var left := Cuts.spread([0.9, 1.0, 1.0, 0.9, 0.74, 0.5, 0.24, 0.0], n, 0.15)
	var right := Cuts.spread([0.86, 1.0, 1.12, 1.16, 1.0, 0.72, 0.36, 0.0], n, 0.17)
	Cuts.blade(b, path, left, right, 0.05, night, [F.metal(Color("33205e")), F.metal(Color("7a56cc")), F.metal(Color("dcb8ff"))])
	S.inlay(b, path.slice(1, 13), left.slice(1, 13), right.slice(1, 13), 0.05, [0.66, 0.7, 0.66, 0.5, 0.0], [F.brocade(Color("1e1240")), F.brocade(Color("4c2c8c"))], silver, 0.013)
	S.inlay(b, path.slice(2, 12), left.slice(2, 12), right.slice(2, 12), 0.05, [0.0, 0.15, 0.13, 0.09, 0.0], [ROSE, Color("ffb4cf")], null, 0.0, 0.011, true)
	for e: float in [-1.0, 1.0]:
		# A line of light along either edge.
		var edge := []
		for i in n:
			var along: Vector3 = ((path[mini(i + 1, n - 1)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
			edge.append((path[i] as Vector3) + Vector3(along.y, -along.x, 0) * e * (right[i] if e > 0.0 else left[i]))
		Tailor.horn(b, edge, Cuts.spread([0.0, 0.013, 0.013, 0.01, 0.004], n, 1.0), [ROSE, Color("ff9cc0")], true, 3)
	for k in 3:
		var i := 3 + 3 * k
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
		for face: float in [1.0, -1.0]:
			S.stone(b, (path[i] as Vector3) + Vector3(0, 0, face * 0.068), S.aim(-along, Vector3(0, 0, face)), Vector3(0.062, 0.1, 0.02) * (1.0 - 0.15 * k), rose, pale, "leaf")
	# Crystals of night along the back, and one before the edge.
	for k in 4:
		var i := 2 + 3 * k
		Arms._twin(b, (path[i] as Vector3) - Vector3(left[i] * 0.72, 0, 0), Vector3(-0.72, 1.0 + 0.1 * k, 0), [0.36, 0.33, 0.27, 0.2][k], 0.1 - 0.012 * k, crystal, silver, "blade", {"round": 0.32, "band": 0.007, "rows": 4})
	# The dark sun, the rose crescent and the ring of the corona.
	var dark := F.gem(Color("150c28"))
	Tailor.turn(b, SUN, Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.0, 0.112), Vector2(0.075, 0.1), Vector2(0.13, 0.062), Vector2(0.14, 0.074), Vector2(0.162, 0.05), Vector2(0.162, -0.05), Vector2(0.14, -0.074), Vector2(0.13, -0.062), Vector2(0.075, -0.1), Vector2(0.0, -0.112)],
		[dark.lightened(0.2), dark, dark.lightened(0.1), pale, silver, silver, pale, dark.lightened(0.1), dark, dark.lightened(0.2)], 16)
	for face: float in [1.0, -1.0]:
		S.stone(b, SUN + Vector3(0, 0, face * 0.1), ID if face > 0.0 else BACK, Vector3(0.085, 0.13, 0.035), rose, pale, "leaf")
	_crescent(b, 0.215, 0.075, [ROSE, Color("ffc2d8")], null, 34.0, true)
	K.arc(b, SUN, ID, 0.285, 0.032, 0.026, 42.0, 318.0, silver, 20)
	for k in 9:
		var a := deg_to_rad(90.0 + 62.0 + 236.0 * k / 8.0)
		var d := Vector3(cos(a), sin(a), 0)
		Arms._twin(b, SUN + d * 0.28, d, 0.23 if k % 2 == 0 else 0.13, 0.062 if k % 2 == 0 else 0.046, [bronze, pale], null, "horn", {"round": 0.34, "rows": 2})
	# Two sickles beside the blade.
	for side: float in [-1.0, 1.0]:
		var sickle := Tailor.curve([SUN + Vector3(side * 0.1, -0.12, 0), SUN + Vector3(side * 0.33, -0.05, 0), SUN + Vector3(side * 0.44, 0.17, 0), SUN + Vector3(side * 0.36, 0.44, 0), SUN + Vector3(side * 0.43, 0.64, 0)], 4)
		S.twice(b, sickle, Vector3.BACK, 0.135, "spindle", lac, silver, {"band": 0.015, "round": 0.24, "vein": bronze, "rib": 0.12})
	# The grip: silk of night between bronze rings, the diamond in its claw, a ribbon of rose.
	var wrap := F.satin(Color("251a44"))
	var rows := [Vector2(0.05, 0.2), Vector2(0.07, 0.18), Vector2(0.07, 0.155), Vector2(0.052, 0.14)]
	var cols := [pale, bronze, bronze, bronze.darkened(0.2)]
	for k in 3:
		var y := 0.09 - 0.1 * k
		rows.append_array([Vector2(0.052, y + 0.02), Vector2(0.064, y), Vector2(0.052, y - 0.02)])
		cols.append_array([wrap, pale if k == 1 else bronze, wrap])
	rows.append_array([Vector2(0.052, -0.165), Vector2(0.072, -0.185), Vector2(0.072, -0.21), Vector2(0.03, -0.225)])
	cols.append_array([wrap, bronze, pale, bronze])
	Tailor.turn(b, Vector3.ZERO, ID, rows, cols, 8)
	var hub := Vector3(0, -0.36, 0)
	Tailor.turn(b, hub, ID, [Vector2(0.0, 0.13), Vector2(0.078, 0.02), Vector2(0.0, -0.17)], [ROSE.lightened(0.5), ROSE, ROSE.lightened(0.25)], 6, true)
	for k in 4:
		var d := Vector3(cos(TAU * k / 4.0), 0, sin(TAU * k / 4.0))
		S.petal(b, Vector3(0, -0.21, 0) + d * 0.045, S.aim(d * 0.62 + Vector3(0, -1, 0), d), 0.19, 0.06, [pale, bronze], null, {"cut": "horn", "bend": -0.7, "round": 0.3, "rows": 3})
	S.sash(b, [Vector3(-0.05, -0.2, 0), Vector3(-0.17, -0.3, 0.0), Vector3(-0.16, -0.44, 0.02), Vector3(-0.27, -0.55, 0.0)], Vector3(0, 0, 1), 0.035, 0.085, [F.satin(Color("c23a72")), F.satin(Color("ff9ec0"))], silver, null, 3)


## A crescent about the dark sun, its horns up, seen from both faces.
static func _crescent(b: Dictionary, r: float, wide: float, fill: Array, rim: Variant, open: float, lit: bool) -> void:
	var path := []
	for i in 13:
		var a := deg_to_rad(lerpf(90.0 + open, 450.0 - open, i / 12.0))
		path.append(SUN + Vector3(cos(a) * r, sin(a) * r, 0))
	for face: float in [1.0, -1.0]:
		S.lay(b, path, Vector3(0, 0, face), wide, "spindle", fill, rim, {"round": 0.5, "lit": lit})
