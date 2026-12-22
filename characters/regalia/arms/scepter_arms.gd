extends RefCounted
## The Dark Lord's scepters: the raven's talon closing on a stone, from a herald's iron
## rod to the crowned raven of the emperor and Lord Yama's danda. Grip at the origin, the
## shaft along +Y, the head by the hero's temple (StarGearArt._scepter's raw size).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const DRESS := preload("res://characters/regalia/darklord_regalia.gd")


static func draw(b: Dictionary, p: Dictionary, rank: int, cls: String) -> void:
	var q: Dictionary = DRESS.dress(p, rank)
	if rank == Regalia.DRAGON:
		q.merge({"coat": Color("0e4a40"), "coat2": Color("18685a"), "lining": Color("0e5a4c"), "metal": p.metal, "edge": Color("fff1b8"), "gem": p.gem, "plume": Color("0c3a34"), "sheen": Color("2fc79a")}, true)
		q["quill"] = [q.plume, q.sheen, p.edge]
	var s: int = q.s
	var I := Basis.IDENTITY
	var rod: Color = q.coat if rank != Regalia.HEAVEN else q.edge
	# The rod: tapering, ringed with metal, bound where the hand closes.
	T.horn(b, [Vector3(0, -0.34, 0), Vector3(0, -0.1, 0), Vector3(0, 0.3, 0), Vector3(0, 0.66, 0)], [0.03, 0.036, 0.034, 0.04], [rod, rod.lightened(0.12), rod], false, 8)
	T.turn(b, Vector3.ZERO, I, [Vector2(0.044, 0.1), Vector2(0.05, 0.05), Vector2(0.044, 0.0), Vector2(0.05, -0.05), Vector2(0.044, -0.1)], [q.lining, (q.lining as Color).darkened(0.2)], 8)
	for y in [0.125, -0.125]:
		_collar(b, y, 0.058, q)
	T.turn(b, Vector3(0, -0.34, 0), I, [Vector2(0.03, 0.03), Vector2(0.056, 0.0), Vector2(0.04, -0.04), Vector2(0.0, -0.09 - 0.002 * s)], [q.metal, q.edge, q.metal], 8)
	if s >= 5:
		_collar(b, 0.36, 0.052, q)
		T.jewel(b, Vector3(0, 0.44, 0.03), I, Vector3(0.026, 0.05, 0.02), q.gem, q.metal, "drop")
	if s >= 10:
		# A vine of metal climbing the rod.
		var vine := []
		for k in 13:
			var a := TAU * k / 6.0
			vine.append(Vector3(sin(a) * 0.045, 0.17 + 0.036 * k, cos(a) * 0.045))
		var thick := []
		thick.resize(13)
		thick.fill(0.011)
		T.horn(b, vine, thick, [q.metal, q.edge], false, 4)
	# The neck.
	T.turn(b, Vector3(0, 0.66, 0), I, [Vector2(0.05, 0.075), Vector2(0.075, 0.05), Vector2(0.05, 0.02), Vector2(0.062, -0.01), Vector2(0.036, -0.05)], [q.metal, q.edge, q.metal, q.metal], 10)
	var k := head_size(s)
	var orb := Vector3(0, 0.66 + 0.2 * k, 0)
	var r := 0.1 * k
	# The stone.
	A.ball(b, orb, I, Vector3.ONE * r, [(q.gem as Color).lightened(0.55), q.gem, (q.gem as Color).darkened(0.25)], s >= 3, 10, 6)
	# The talons.
	var claws := 3 if s < 3 else (4 if s < 10 else 5)
	for c in claws:
		var turn := Basis(Vector3.UP, TAU * c / claws + (0.0 if claws != 4 else PI * 0.25))
		var reach := 1.12 if s < 12 else 0.8
		var path := T.curve([Vector3(0, -r * 1.25, r * 0.35), Vector3(0, -r * 0.55, r * 1.18), Vector3(0, r * 0.4, r * 1.26), Vector3(0, r * reach, r * 0.62)], 2)
		for i in path.size():
			path[i] = orb + turn * path[i]
		T.horn(b, path, [0.022 * k, 0.027 * k, 0.025 * k, 0.021 * k, 0.016 * k, 0.009 * k, 0.0], [q.metal, q.metal, q.edge], false, 5)
	if s >= 2:
		_wings(b, q, orb, r, k)
	if s >= 6 and s < 12:
		_crown(b, q, orb + Vector3(0, r * 1.1, 0), 0.068 * k, 0.1 * k)
	# The raven that perches on the stone, its wings raised.
	if s >= 12:
		var c := orb + Vector3(0, r * 1.0 + 0.05 * k, 0.0)
		var hide := [q.sheen, q.coat, q.coat] if s != 18 else [q.sheen, q.plume, q.plume]
		A.ball(b, c, Basis(Vector3.RIGHT, 0.35), Vector3(0.062, 0.092, 0.062) * k, hide, false, 8, 5)
		A.raven(b, c + Vector3(0, 0.11 * k, 0.03 * k), I, 0.14 * k, hide, q.metal, q.gem, 0)
		_crown(b, q, c + Vector3(0, 0.165 * k, 0.012 * k), 0.036 * k, 0.09 * k)
		for x: float in [-1.0, 1.0]:
			T.wing(b, c + Vector3(x * 0.045 * k, 0.035 * k, -0.01), Basis(Vector3(x, 0, 0), Vector3.UP, Vector3.BACK) * Basis(Vector3.UP, 0.25), (0.29 + 0.008 * (s - 12)) * k, 6, q.quill, q.metal, 78.0, 2.0)
	if s >= 15:
		# Loose splinters of the stone drift round it.
		for c in 4:
			var a: float = deg_to_rad([-125.0, -80.0, 80.0, 125.0][c])
			T.jewel(b, orb + Vector3(sin(a), cos(a), 0) * 0.31 * k, Basis(Vector3.BACK, -a), Vector3(0.024, 0.055, 0.024) * k, q.gem, null, "drop")
	if s >= 18:
		# A sun of blades behind the raven.
		var sun := orb + Vector3(0, 0.12 * k, -0.045)
		A.cog_ring(b, sun, I, 0.235 * k, 0.024 * k, 0.02, 12, 0.0, q.metal)
		for c in 14:
			var a := TAU * c / 14.0
			var ray := c % 2 == 0
			T.panel(b, sun + Vector3(sin(a), cos(a), 0) * 0.23 * k, Basis(Vector3.BACK, PI - a), (0.13 if ray else 0.085) * k, 0.06 * k, [q.metal, q.edge] if ray else [q.gem, q.gem], null, "flame", 0.0, 0.1, 0.008, 0.0, 0.0, not ray, 4)
	if rank == Regalia.CHATUR:
		for x: float in [-1.0, 1.0]:
			# Yama's buffalo horns embrace the head.
			var line := T.curve([orb + Vector3(x * 0.05, -0.12, 0.03) * k, orb + Vector3(x * 0.2, -0.13, 0.04) * k, orb + Vector3(x * 0.3, 0.02, 0.05) * k, orb + Vector3(x * 0.24, 0.2, 0.05) * k], 4)
			var radii := []
			for c in line.size():
				radii.append(0.034 * k * pow(1.0 - float(c) / (line.size() - 1), 0.6))
			T.horn(b, line, radii, [q.metal, q.sheen, q.coat, q.metal, q.edge], false, 6)
	if rank == Regalia.DRAGON:
		DragonGearArt._dragon(b, DragonGearArt.palette(cls), "scepter")


## The head grows with the rank.
static func head_size(s: int) -> float:
	return 0.85 + 0.035 * s if s < 10 else 1.16 + 0.03 * (s - 10)


static func _collar(b: Dictionary, y: float, r: float, q: Dictionary) -> void:
	T.turn(b, Vector3(0, y, 0), Basis.IDENTITY, [Vector2(r * 0.7, 0.02), Vector2(r, 0.01), Vector2(r, -0.01), Vector2(r * 0.7, -0.02)], [q.edge, q.metal, q.metal], 8)


## Raven wings springing from the neck, wider with every rank.
static func _wings(b: Dictionary, q: Dictionary, orb: Vector3, r: float, k: float) -> void:
	var s: int = q.s
	var long := (0.15 + 0.012 * minf(s, 11.0)) * k if s < 12 else 0.2 * k
	for x: float in [-1.0, 1.0]:
		var face := Basis(Vector3(x, 0, 0), Vector3.UP, Vector3.BACK) * Basis(Vector3.UP, 0.2)
		if s < 12:
			T.wing(b, orb + Vector3(x * r * 0.75, -r * 0.9, -0.01), face, long, 3 + mini(s / 4, 2), q.quill, q.metal if s >= 5 else null, 66.0, -12.0)
		if s >= 9:
			T.wing(b, orb + Vector3(x * r * 0.7, -r * 0.95, 0.018), face, long * (0.6 if s < 12 else 1.0), 3, [q.metal, q.edge], null, 48.0, -22.0)


static func _crown(b: Dictionary, q: Dictionary, at: Vector3, r: float, tall: float) -> void:
	A.band(b, at, Basis.IDENTITY, Vector2(r, r), 0.24 * r, q.metal, 10, 0.006)
	for k in 5:
		var a := TAU * k / 5.0
		T.panel(b, at + Vector3(sin(a) * r, 0.006, cos(a) * r), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI - 0.22) * Basis(Vector3.UP, PI), tall, r * 0.95, [q.metal, q.edge], null, "flame", 0.0, 0.14, 0.006, 0.0, 0.0, false, 4)
