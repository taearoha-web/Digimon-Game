extends RefCounted
## The archmage's staves (Arsenal: the hand at the origin, +Y up the shaft, face +Z): from a
## gnarled branch holding a shard, through the crescent and the compass star, to the star
## flower, the prism, the orrery and the eclipse gate, the galaxy, the dragon's pearl, the
## sky, heaven's sunburst and the Chatur's star gate.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Robes := preload("res://characters/regalia/mage_regalia.gd")
const TOP := Vector3(0, 2.05, 0)
const FACE := Basis.IDENTITY


## Held, a staff shows its side to whoever stands before the mage: its head is set a little
## round the shaft, so the emblem is seen from the front, the side and behind.
static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	if rank == Regalia.DRAGON:
		_whole(b, p, rank)
		return
	var own := StarGearArt._builder()
	_whole(own, p, rank)
	for layer: String in ["solid", "glow"]:
		if own[layer + "_count"] > 0:
			(b[layer] as SurfaceTool).append_from((own[layer] as SurfaceTool).commit(), 0, Transform3D(Basis(Vector3.UP, deg_to_rad(-35.0)), Vector3.ZERO))
			b[layer + "_count"] += own[layer + "_count"]


static func _whole(b: Dictionary, p: Dictionary, rank: int) -> void:
	var q := Weaver.dress(p, rank, Robes.OWN)
	if rank == Regalia.HEAVEN:
		q.deep = Color("6a48d0")
	if rank == Regalia.DRAGON:
		q.main = p.dark
		q.deep = (p.dark as Color).darkened(0.25)
		q.metal = p.metal
	var g: int = q.g
	if rank >= Regalia.PLAIN and g == 0:
		_branch(b, q, rank - Regalia.PLAIN)
		return
	_shaft(b, q)
	match g:
		1: _prongs(b, q)
		2: _crescent(b, q)
		3: _compass(b, q)
		4: _flower(b, q)
		5: _prism(b, q)
		6: _orrery(b, q)
		7: _eclipse(b, q)
		8: _galaxy(b, q)
		9:
			if rank == Regalia.DRAGON:
				_orrery(b, q)
				DragonGearArt._dragon(b, p, "staff")
				DragonGearArt._extras(b, p, "staff")
			else:
				_sky(b, q)
		10: _sunburst(b, q)
		11: _gate(b, q)


## The apprentice's branch: a crook of living wood round a raw shard; bound in copper, then
## silver, then gold as he learns.
static func _branch(b: Dictionary, q: Dictionary, t: int) -> void:
	var wood := [Color("7a5230"), Color("6a4a36"), Color("5c4640")][t] as Color
	var path := Tailor.curve([Vector3(0.02, -0.85, 0), Vector3(-0.025, -0.4, 0.01), Vector3(0, 0, 0), Vector3(0.02, 0.6, -0.01), Vector3(-0.03, 1.15, 0), Vector3(0.03, 1.55, 0), Vector3(0.24, 1.78, 0.0), Vector3(0.27, 2.05, 0), Vector3(0.08, 2.24, 0), Vector3(-0.13, 2.15, 0), Vector3(-0.16, 1.98, 0)], 4)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(lerpf(0.058, 0.022, pow(u, 1.6)) * (1.0 + 0.1 * sin(u * 31.0)))
	Tailor.horn(b, path, radii, [wood.darkened(0.25), wood, wood.lightened(0.12)], false, 8)
	Tailor.horn(b, Tailor.curve([Vector3(-0.02, 1.2, 0), Vector3(-0.16, 1.42, 0.01), Vector3(-0.17, 1.62, 0)], 3), [0.034, 0.03, 0.026, 0.022, 0.018, 0.012, 0.006], [wood, wood.lightened(0.12)], false, 6)
	for k in 2 + t:
		var leaf := Vector3(-0.17, 1.6, 0) if k == 0 else Vector3(0.05 + 0.1 * k, 1.68 + 0.04 * k, 0.03)
		Tailor.panel(b, leaf, Basis(Vector3.BACK, [2.6, 1.9, -2.3, 2.9][k]), 0.15, 0.075, [Color("4f9a52"), Color("86c45e")], null, "leaf", 0.0, 0.15, 0.01, 0.0, 0.0, false, 4)
	Weaver.crystal(b, Vector3(0.05, 1.82, 0), FACE, 0.17, 0.34, q.gem if t > 0 else Color("7ab8ff"), true)
	for y: float in [-0.16, 0.16]:
		_collar(b, y, 0.062, 0.05, q.metal)
	for y: float in [1.22] if t == 0 else [1.22, 0.75]:
		_collar(b, y, 0.058, 0.045, q.metal)
	_wrap(b, q.main)


static func _collar(b: Dictionary, y: float, r: float, h: float, color: Color) -> void:
	Tailor.turn(b, Vector3(0, y, 0), FACE, [Vector2(r * 0.8, h * 0.5), Vector2(r * 1.12, h * 0.28), Vector2(r * 1.12, -h * 0.28), Vector2(r * 0.8, -h * 0.5)], [color.lightened(0.25), color, color.darkened(0.15)], 9)


static func _wrap(b: Dictionary, color: Color) -> void:
	Tailor.turn(b, Vector3.ZERO, FACE, [Vector2(0.052, 0.14), Vector2(0.062, 0.1), Vector2(0.054, 0.05), Vector2(0.062, 0.0), Vector2(0.054, -0.05), Vector2(0.062, -0.1), Vector2(0.052, -0.14)], [color.lightened(0.1), color, color.darkened(0.12)], 9)


static func _shaft(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var wood: Color = Color("5a3a2c") if g == 1 else ((q.main as Color) if g in [3, 10] else (q.deep as Color).lightened(0.06))
	var w := 0.044 + 0.0016 * g
	var profile := [Vector2(w * 0.9, 1.6), Vector2(w * 1.25, 1.42), Vector2(w * 0.86, 1.2), Vector2(w, 0.7), Vector2(w * 0.94, 0.2), Vector2(w, -0.2), Vector2(w * 0.95, -0.6), Vector2(w * 0.7, -0.74)]
	Tailor.turn(b, Vector3.ZERO, FACE, profile, [wood.lightened(0.12), wood, wood, wood.darkened(0.15)], 10)
	_wrap(b, q.main if g not in [3, 10] else q.deep)
	for y: float in [0.17, -0.17]:
		_collar(b, y, 0.06 + 0.001 * g, 0.055, q.metal)
	_collar(b, -0.7, 0.056, 0.09, q.metal)
	# The foot: a spike, a crystal from the star staves on.
	if g < 4:
		Tailor.horn(b, [Vector3(0, -0.74, 0), Vector3(0, -0.87, 0)], [0.04, 0.004], [q.metal, q.edge], false, 7)
	else:
		Weaver.crystal(b, Vector3(0, -0.72, 0), Basis(Vector3.BACK, PI), 0.085, 0.15, q.gem, true, 6, 0.3)
	# Inlaid bands climb the shaft.
	for k in mini(1 + g / 3, 4):
		_collar(b, 0.52 + 0.24 * k, w * 1.15, 0.05, q.metal if k % 2 == 0 else q.edge)
	# The neck: a turned vase, leaves of metal opening under the head.
	Tailor.turn(b, Vector3(0, 1.55, 0), FACE, [Vector2(0.03, 0.12), Vector2(0.085, 0.07), Vector2(0.095, 0.02), Vector2(0.05, -0.05), Vector2(0.075, -0.1), Vector2(0.04, -0.16)], [q.edge, q.metal, (q.metal as Color).darkened(0.12), q.metal], 10)
	if g >= 3:
		for s: float in [-1.0, 1.0]:
			for k in (1 if g < 6 else 2):
				var leaf := Basis(Vector3.BACK, PI - s * (0.95 + 0.55 * k))
				Tailor.panel(b, Vector3(s * 0.03, 1.55 - 0.05 * k, 0), leaf, 0.24 + 0.012 * g - 0.05 * k, 0.1, [q.metal, q.edge], q.edge if g < 8 else q.gem, "leaf", 0.0, 0.16, 0.012, s * 0.05, 0.008, false, 6)
	if g >= 5:
		Tailor.jewel(b, Vector3(0, 1.55, 0.09), FACE, Vector3(0.075, 0.095, 0.03), q.gem, q.metal, "drop")
	if g >= 4:
		# A silk streamer tied under the head.
		for s: float in ([1.0] if g < 7 else [-1.0, 1.0]):
			var root := Vector3(s * 0.04, 1.4, -0.03)
			var fall := 0.36 + 0.03 * g
			Weaver.ribbon(b, Tailor.curve([root, root + Vector3(s * 0.12, -fall * 0.3, -0.04), root + Vector3(s * 0.08, -fall * 0.65, 0.0), root + Vector3(s * 0.17, -fall, -0.05)], 3), Vector3(1, 0, 0.3 * s), 0.05, 0.1, [q.deep, q.main, q.pale], q.metal)


static func _prongs(b: Dictionary, q: Dictionary) -> void:
	Weaver.crystal(b, Vector3(0, 1.68, 0), FACE, 0.27, 0.68, q.gem, true, 6, 0.55)
	for k in 4:
		var turn := Basis(Vector3.UP, TAU * k / 4.0 + 0.0)
		var path := Tailor.curve([Vector3(0, 1.5, 0.02), Vector3(0, 1.72, 0.2), Vector3(0, 2.0, 0.225), Vector3(0, 2.26, 0.09)], 3)
		for i in path.size():
			path[i] = turn * path[i]
		Tailor.horn(b, path, [0.03, 0.036, 0.04, 0.04, 0.036, 0.032, 0.027, 0.021, 0.014, 0.004], [q.metal, q.metal, q.edge], false, 6)


static func _crescent(b: Dictionary, q: Dictionary) -> void:
	Weaver.moon(b, TOP, FACE, 0.46, 0.4, q.metal, false, 92.0, 0.16, q.edge, 18)
	Weaver.star(b, TOP + Vector3(0, 0.06, 0), FACE, 0.24, 5, q.gem, true, 0.46, 0.28)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, Tailor.curve([Vector3(0, 1.45, 0), Vector3(s * 0.2, 1.5, 0), Vector3(s * 0.34, 1.68, 0)], 3), [0.032, 0.034, 0.034, 0.03, 0.024, 0.016, 0.005], [q.metal, q.edge], false, 6)
	Weaver.star(b, TOP + Vector3(0, 0.5, 0), FACE, 0.075, 4, q.edge, false, 0.34, 0.3)


static func _compass(b: Dictionary, q: Dictionary) -> void:
	Weaver.ring(b, TOP, FACE, 0.42, 0.034, q.metal, false, 0.0, 360.0, 30)
	Weaver.ring(b, TOP, FACE, 0.365, 0.012, q.glow, true, 0.0, 360.0, 30)
	Weaver.star(b, TOP, FACE, 0.33, 8, q.metal, false, 0.36, 0.2, 1.5, 1.08)
	Weaver.star(b, TOP + Vector3(0, 0, 0.03), FACE, 0.2, 4, q.edge, false, 0.4, 0.3)
	Weaver.orb(b, TOP + Vector3(0, 0, 0.03), 0.105, q.gem, true)
	for s: float in [-1.0, 1.0]:
		Tailor.wing(b, TOP + Vector3(s * 0.4, -0.12, -0.02), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), 0.36, 4, [q.edge, q.pale], q.metal, 62.0, 4.0)


## ★50: the star flower.
static func _flower(b: Dictionary, q: Dictionary) -> void:
	for ring in 2:
		for k in 8:
			var a := TAU * (k + 0.5 * ring) / 8.0
			var turn := Basis(Vector3.BACK, PI - a)
			var out := Vector3(sin(a), cos(a), 0)
			Tailor.panel(b, TOP + out * 0.1 + Vector3(0, 0, 0.03 * (1 - ring) - 0.02), turn, 0.44 if ring == 1 else 0.33, 0.19, [q.main, q.pale, q.edge] if ring == 1 else [q.metal, q.edge], q.metal if ring == 1 else null, "leaf", 0.03, 0.12, 0.012, 0.0, 0.011, false, 5)
	Weaver.orb(b, TOP + Vector3(0, 0, 0.05), 0.135, q.gem, true)
	Weaver.ring(b, TOP + Vector3(0, 0, 0.07), FACE, 0.155, 0.022, q.metal, false, 0.0, 360.0, 20)
	for k in 8:
		var a := TAU * k / 8.0
		Weaver.star(b, TOP + Vector3(sin(a), cos(a), 0) * 0.64, Basis(Vector3.BACK, -a), 0.05, 4, q.gem, true, 0.32, 0.25, 1.0, 1.5)


## ★100: the prism in a cage of silver thorns, its shards adrift.
static func _prism(b: Dictionary, q: Dictionary) -> void:
	Weaver.crystal(b, Vector3(0, 1.64, 0), FACE, 0.36, 1.05, q.gem, true, 6, 0.58)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.09, 0.09]:
			var path := Tailor.curve([Vector3(0, 1.5, z * 0.4), Vector3(s * 0.26, 1.62, z), Vector3(s * 0.42, 1.95, z), Vector3(s * 0.3, 2.32, z * 0.6), Vector3(s * 0.34, 2.56, 0)], 3)
			var radii := []
			for i in path.size():
				radii.append(lerpf(0.045, 0.004, pow(float(i) / (path.size() - 1), 1.3)))
			Tailor.horn(b, path, radii, [q.metal, q.metal, q.edge], false, 6)
		Weaver.crystal(b, Vector3(s * 0.16, 1.62, 0.02), Basis(Vector3.BACK, -s * 0.55), 0.13, 0.4, q.edge, true, 5)
		Weaver.crystal(b, Vector3(s * 0.56, 1.88, 0), Basis(Vector3.BACK, -s * 0.18), 0.105, 0.36, q.gem, true, 5)
		Weaver.crystal(b, Vector3(s * 0.5, 1.6, 0), Basis(Vector3.BACK, -s * 0.5), 0.07, 0.22, q.edge, true, 5)
	Weaver.hoop(b, Vector3(0, 2.0, 0), Basis.from_euler(Vector3(0.18, 0, 0.12)), Vector2(0.3, 0.3), Vector2(0.018, 0.03), q.metal, 0.0, 360.0, false, 24)


## ★150: a small sky: a sun inside three turning rings with their planets.
static func _orrery(b: Dictionary, q: Dictionary) -> void:
	Weaver.orb(b, TOP, 0.185, q.gem, true, 12)
	Weaver.ring(b, TOP, FACE, 0.5, 0.036, q.metal, false, 0.0, 360.0, 32)
	Weaver.orbit(b, TOP, Basis.from_euler(Vector3(0.5, 0.2, 0.35)), 0.4, 0.02, q.edge, [q.gem, q.main], 0.06, 40.0, false)
	Weaver.orbit(b, TOP, Basis.from_euler(Vector3(-0.55, 0.0, -0.5)), 0.32, 0.018, q.metal, [q.pale, q.metal], 0.05, 120.0, false)
	for k in 8:
		var a := TAU * k / 8.0
		var turn := Basis(Vector3.BACK, -a)
		if k == 4:
			continue
		Weaver.star(b, TOP + turn * Vector3(0, 0.57 if k % 2 == 0 else 0.545, 0), turn, 0.1 if k % 2 == 0 else 0.055, 4, q.metal if k % 2 == 0 else q.gem, k % 2 == 1, 0.34, 0.24, 1.0, 1.6)
	for s: float in [-1.0, 1.0]:
		Tailor.wing(b, Vector3(s * 0.12, 1.6, -0.03), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), 0.5, 4, [q.metal, q.edge], q.edge, 50.0, 0.0)


## ★200: the eclipse gate: a black sun with a burning rim in a ring of rays.
static func _eclipse(b: Dictionary, q: Dictionary) -> void:
	Weaver.orb(b, TOP, 0.215, Color("120c20"), false, 14)
	Weaver.ring(b, TOP, FACE, 0.245, 0.024, q.gem, true, 0.0, 360.0, 30)
	Weaver.moon(b, TOP + Vector3(0, 0, 0.02), Basis(Vector3.BACK, 0.6), 0.36, 0.26, q.edge, true, 60.0, 0.1, null, 16)
	Weaver.ring(b, TOP, FACE, 0.47, 0.045, q.metal, false, 0.0, 360.0, 32)
	for k in 12:
		var a := TAU * k / 12.0
		if k == 6:
			continue
		var turn := Basis(Vector3.BACK, -a)
		var big := k % 2 == 0
		Tailor.panel(b, TOP + turn * Vector3(0, 0.49, 0), turn * Basis(Vector3.BACK, PI), 0.3 if big else 0.2, 0.13 if big else 0.1, [q.metal, q.edge] if big else [q.gem, q.edge], null, "flame", 0.0, 0.16, 0.012, 0.03, 0.0, not big, 5)
	Tailor.crown(b, Vector3(0, 1.62, 0), FACE, Vector2(0.13, 0.13), 0.06, 8, 0.17, q.metal, q.gem, "point", -180.0, 180.0, 0.05)
	for s: float in [-1.0, 1.0]:
		Weaver.crystal(b, TOP + Vector3(s * 0.74, -0.24, 0), Basis(Vector3.BACK, -s * 0.2), 0.1, 0.34, q.gem, true, 6)


## ★250: the galaxy: two bright arms winding round a star, in a rune ring with its shards.
static func _galaxy(b: Dictionary, q: Dictionary) -> void:
	for arm in 2:
		var turn := Basis(Vector3.BACK, PI * arm)
		var path := []
		for k in 13:
			var u := k / 12.0
			var a := u * 3.9
			path.append(TOP + turn * Vector3(sin(a), cos(a), 0.0) * lerpf(0.1, 0.44, pow(u, 0.8)) + Vector3(0, 0, 0.03))
		Weaver.ribbon(b, path, Vector3.BACK, 0.02, 0.02, [q.glow, q.gem])
		var radii := []
		for k in 13:
			radii.append(0.012 + 0.05 * sin(PI * k / 12.0))
		Tailor.horn(b, path, radii, [q.pale, q.glow, q.gem, q.main], true, 6)
	Weaver.star(b, TOP + Vector3(0, 0, 0.04), FACE, 0.2, 8, q.edge, true, 0.34, 0.3, 1.5)
	Weaver.orb(b, TOP + Vector3(0, 0, 0.05), 0.085, Color.WHITE, true, 8)
	Weaver.ring(b, TOP, FACE, 0.54, 0.042, q.metal, false, 0.0, 360.0, 34)
	Weaver.ring(b, TOP, FACE, 0.485, 0.013, q.glow, true, 0.0, 360.0, 34)
	Weaver.orbit(b, TOP, Basis.from_euler(Vector3(0.38, 0, 0.3)), 0.66, 0.017, q.edge, [q.gem, q.metal, q.glow], 0.055, 20.0, false)
	for k in 6:
		var a := TAU * k / 6.0
		if k == 3:
			continue
		var turn := Basis(Vector3.BACK, -a)
		Weaver.star(b, TOP + turn * Vector3(0, 0.6, 0), turn, 0.115, 4, q.metal, false, 0.34, 0.24, 1.0, 1.5)
		Weaver.crystal(b, TOP + Basis(Vector3.BACK, -a - 0.52) * Vector3(0, 0.66, 0), Basis(Vector3.BACK, -a - 0.52), 0.07, 0.2, q.gem, true, 5)


## ★350: a crescent of cloud silver holding a sky pearl between swept wings.
static func _sky(b: Dictionary, q: Dictionary) -> void:
	Weaver.moon(b, TOP, FACE, 0.56, 0.36, q.metal, false, 84.0, 0.16, q.edge, 20)
	Weaver.moon(b, TOP + Vector3(0, 0, 0.03), FACE, 0.44, 0.14, q.glow, true, 84.0, 0.12, null, 16)
	Weaver.orb(b, TOP + Vector3(0, 0.05, 0), 0.2, q.gem, true, 12)
	Weaver.star(b, TOP + Vector3(0, 0.05, 0.13), FACE, 0.15, 8, q.edge, false, 0.34, 0.25, 1.45)
	Weaver.orbit(b, TOP + Vector3(0, 0.05, 0), Basis.from_euler(Vector3(0.42, 0, -0.3)), 0.34, 0.02, q.metal, [q.pale, q.glow, q.metal], 0.05, 0.0, false)
	for s: float in [-1.0, 1.0]:
		var side := Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI)
		Tailor.wing(b, TOP + Vector3(s * 0.36, -0.32, -0.03), side, 0.72, 6, [q.main, q.pale], q.metal, 78.0, 4.0)
		Weaver.star(b, TOP + Vector3(s * 0.28, 0.74, 0), FACE, 0.09, 4, q.gem, true, 0.32, 0.25, 1.0, 1.4)
	Weaver.star(b, TOP + Vector3(0, 0.62, 0), FACE, 0.14, 8, q.metal, false, 0.34, 0.25, 1.4)


## ★500: heaven's sunburst over a jade lotus.
static func _sunburst(b: Dictionary, q: Dictionary) -> void:
	var jade: Color = Star500Gear.JADE
	for k in 7:
		var a := deg_to_rad((k - 3) * 34.0)
		var turn := Basis(Vector3.BACK, PI - a)
		Tailor.panel(b, Vector3(0, 1.62, 0.05) + Vector3(sin(a), cos(a), 0) * 0.03, turn, 0.36, 0.17, [jade, jade.lightened(0.25), q.pale], q.metal, "leaf", 0.05, 0.15, 0.012, 0.0, 0.01, false, 5)
	for k in 16:
		if k == 8:
			continue
		var a := TAU * k / 16.0
		var turn := Basis(Vector3.BACK, -a)
		var big := k % 2 == 0
		Tailor.panel(b, TOP + turn * Vector3(0, 0.46, -0.01), turn * Basis(Vector3.BACK, PI), 0.36 if big else 0.22, 0.13 if big else 0.1, [q.metal, q.edge] if big else [q.gem, q.pale], null, "point", 0.0, 0.18, 0.014, 0.0, 0.0, not big, 4)
	Weaver.ring(b, TOP, FACE, 0.46, 0.05, q.metal, false, 0.0, 360.0, 34)
	Weaver.ring(b, TOP, FACE, 0.395, 0.016, Star500Gear.GOLD_LIGHT, true, 0.0, 360.0, 30)
	Weaver.star(b, TOP, FACE, 0.27, 8, q.edge, false, 0.38, 0.24, 1.4)
	Weaver.orb(b, TOP + Vector3(0, 0, 0.05), 0.13, q.gem, true, 12)
	Weaver.orbit(b, TOP, Basis.from_euler(Vector3(0.4, 0, 0.35)), 0.58, 0.018, jade, [q.gem, q.metal, jade.lightened(0.3)], 0.05, 60.0, false)
	for s: float in [-1.0, 1.0]:
		Tailor.wing(b, Vector3(s * 0.14, 1.62, -0.05), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), 0.7, 5, [q.pale, Color.WHITE], q.metal, 42.0, -12.0)


## Chatur: the star gate: three great rings, a burning eight-pointed star, a crown of
## crystals adrift.
static func _gate(b: Dictionary, q: Dictionary) -> void:
	Weaver.ring(b, TOP, FACE, 0.6, 0.06, q.metal, false, 0.0, 360.0, 36)
	Weaver.ring(b, TOP, FACE, 0.52, 0.03, q.main, false, 0.0, 360.0, 34)
	Weaver.ring(b, TOP + Vector3(0, 0, 0.012), FACE, 0.47, 0.014, q.glow, true, 0.0, 360.0, 34)
	Weaver.star(b, TOP, FACE, 0.31, 8, q.metal, false, 0.36, 0.22, 1.42)
	Weaver.star(b, TOP + Vector3(0, 0, 0.045), FACE, 0.215, 8, q.glow, true, 0.36, 0.24, 1.42)
	Weaver.orb(b, TOP + Vector3(0, 0, 0.09), 0.09, Color.WHITE, true, 10)
	Weaver.orbit(b, TOP, Basis.from_euler(Vector3(0.45, 0, 0.32)), 0.72, 0.022, q.metal, [q.glow, q.gem, q.main], 0.06, 15.0, false)
	for k in 8:
		if k == 4:
			continue
		var a := TAU * k / 8.0
		var turn := Basis(Vector3.BACK, -a)
		var big := k % 2 == 0
		if big:
			Tailor.panel(b, TOP + turn * Vector3(0, 0.6, 0), turn * Basis(Vector3.BACK, PI), 0.44 if k == 0 else 0.34, 0.2, [q.metal, q.edge], q.main, "flame", 0.0, 0.16, 0.02, 0.0, 0.016, false, 6)
			Tailor.jewel(b, TOP + turn * Vector3(0, 0.66, 0.045), turn, Vector3(0.09, 0.12, 0.03), q.gem, q.metal, "drop")
		else:
			Weaver.crystal(b, TOP + turn * Vector3(0, 0.72, 0), turn, 0.12, 0.36, q.glow, true, 6)
	for s: float in [-1.0, 1.0]:
		Tailor.wing(b, Vector3(s * 0.12, 1.55, -0.05), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), 0.78, 5, [q.main, q.pale], q.metal, 34.0, -24.0)
