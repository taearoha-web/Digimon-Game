extends RefCounted
## The mechanic's hammers. An iron sledge that takes on bands and a cog (Lv.1-30), a steam
## hammer with its boiler and nozzle (40-60), the royal engine, furnace-hearted and piped
## (70-100); then a locomotive on a haft (star 50), an airship and its screw (100), the
## black anvil of the colossus (150), a clock tower (200), the orrery (divine), the forge
## furnace itself (250), the jade dragon wound about its drum with the pearl in its claws
## (300), the storm in crystal (350), the clock of heaven in pearl (500) and Vishvakarman's
## sun-wheel (Chatur). Drawn by GearedHammer in its own frame: the right hand at the
## origin, the haft along +Y, the striking face to +X.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const DRESS := preload("res://characters/regalia/mechanic_regalia.gd")

const I := Basis.IDENTITY
## Turned so that a profile's +y runs along the hammer's +X.
const LIE := Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK)
## The same towards -X.
const BACK := Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
const HEAD := GearedHammer.HEAD


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls := "mechanic") -> void:
	b["motif"] = "mechanic"
	var q: Dictionary = DRESS.dress(p, rank)
	var s: int = q.s
	# Half the head's length, and its girth.
	q["f"] = 0.3 + 0.0065 * s
	q["r"] = 0.146 + 0.0044 * s
	_haft(b, q)
	match rank:
		0: _locomotive(b, q)
		1: _airship(b, q)
		2: _anvil(b, q)
		3: _clock(b, q)
		8: _orrery(b, q)
		4: _furnace(b, q)
		9: _dragon(b, q)
		5: _storm(b, q)
		6: _heaven(b, q)
		7: _maker(b, q)
		_:
			if s < 3:
				_sledge(b, q)
			else:
				_engine(b, q)


# --- What they are made of ---------------------------------------------------------------------

## The haft: two bound grips where the hands close, collars, a foot, a neck.
static func _haft(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var foot := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var half := GearedHammer.HANDLE * 0.5
	var wood: Color = Color("6e4426") if s < 6 else (q.hide if not (q.rank in [6, 7]) else q.metal)
	if q.rank == Regalia.DRAGON:
		wood = q.second
	elif q.rank == Regalia.CHATUR:
		wood = GearFinish.metal(Color("4a2010"))
	K.tube(b, [Vector3(0, foot, 0), Vector3(0, 0.5, 0), Vector3(0, top, 0)], [half, half * 1.05, half * 1.15], [wood.lightened(0.08), wood], 8, {"hint": Vector3.BACK})
	var wrap: Color = q.coat if s >= 3 else (q.hide as Color)
	for y: float in [0.0, GearedHammer.SUPPORT]:
		var rows := []
		for k in 7:
			var u := k / 6.0
			rows.append([y + 0.13 - 0.26 * u, half * (1.42 if k % 2 == 1 else 1.18), wrap.lightened(0.08) if k % 2 == 1 else wrap.darkened(0.18)])
		K.lathe(b, Vector3.ZERO, I, rows, 8)
		for e: float in [-0.145, 0.145]:
			K.lathe(b, Vector3(0, y + e, 0), I, [[0.02, half * 1.15, q.metal], [0.012, half * 1.55, q.edge], [-0.012, half * 1.55, q.metal], [-0.02, half * 1.15, q.metal]], 8)
	# The foot.
	if s < 3:
		K.lathe(b, Vector3(0, foot, 0), I, [[0.05, half, q.metal], [0.03, half * 1.5, q.edge], [-0.02, half * 1.45, q.metal], [-0.035, 0.0, q.dark]], 8)
	else:
		A.gear(b, Vector3(0, foot + 0.035, 0), Basis(Vector3.RIGHT, PI * 0.5), 0.078 + 0.0016 * s, 0.04, 8, q.metal, q.iron, null)
		K.lathe(b, Vector3(0, foot, 0), I, [[0.02, half * 1.3, q.metal], [0.0, half * 1.7, q.edge], [-0.03, half * 1.3, q.metal], [-0.05 - 0.004 * s, 0.0, q.gem if s >= 6 else q.edge]], 8)
	# The neck.
	K.lathe(b, Vector3(0, top, 0), I, [[0.1, 0.105, q.steel], [0.05, 0.098, q.steel], [0.045, 0.108, q.metal], [0.02, 0.114, q.edge], [-0.005, 0.1, q.metal], [-0.05, 0.062, q.metal], [-0.08, 0.075, q.edge], [-0.1, 0.066, q.metal], [-0.16, half * 1.12, q.metal]], 8)


## A great striking disc at [param x] along the head, facing [param B]'s +y.
static func _striker(b: Dictionary, q: Dictionary, B: Basis, x: float, r: float, skin: Color, thick := 0.09, brand := true) -> void:
	K.lathe(b, HEAD, B, [[x + 0.02, 0.0, skin], [x + 0.02, r * 0.55, skin], [x + 0.008, r * 0.6, q.metal], [x + 0.008, r * 0.72, q.edge], [x + 0.02, r * 0.78, skin], [x + 0.02, r * 0.95, skin], [x, r * 1.08, q.edge], [x - thick * 0.25, r * 1.12, q.metal], [x - thick * 0.26, r * 1.08, skin], [x - thick * 0.8, r * 1.05, skin], [x - thick * 0.82, r * 1.1, q.metal], [x - thick, r * 1.04, q.edge], [x - thick * 1.3, r * 0.76, q.metal]], 12)
	if brand and q.s >= 5:
		A.gear(b, HEAD + B.y * (x + 0.026), B * Basis(Vector3.RIGHT, -PI * 0.5), r * 0.44, 0.016, 8, q.metal, skin, q.gem)


## The nozzle behind, that drives the blow; fire [param lit] long in it.
static func _jet(b: Dictionary, q: Dictionary, x: float, r: float, lit: float) -> void:
	K.lathe(b, HEAD, BACK, [[x + 0.0, r * 0.3, q.iron], [x + 0.07, r * 0.66, q.iron], [x + 0.08, r * 0.76, q.edge], [x + 0.05, r * 0.82, q.metal], [x - 0.03, r * 0.5, q.metal], [x - 0.05, r * 0.6, q.edge], [x - 0.08, r * 0.7, q.metal]], 10)
	if lit > 0.0:
		for k in 3:
			var a := TAU * k / 3.0
			K.fire(b, HEAD + BACK * Vector3(sin(a) * r * 0.2, x + 0.03, cos(a) * r * 0.2), BACK * Vector3(sin(a) * 0.12, 1, cos(a) * 0.12), BACK * Vector3(sin(a), 0, cos(a)), lit * (1.0 if k == 0 else 0.8), r * 0.72, q.gem, 0.08)


## A ring of brass round the head at [param x], [param r] the girth under it.
static func _hoop(b: Dictionary, x: float, r: float, wide: float, q: Dictionary, sides := 12) -> void:
	K.lathe(b, HEAD, LIE, [[x + wide * 0.5, r - 0.004, q.metal], [x + wide * 0.34, r + 0.014, q.edge], [x - wide * 0.34, r + 0.014, q.metal], [x - wide * 0.5, r - 0.004, q.metal]], sides)


## A slab of plate seen from the flank, both faces: [param line] its outline in X and Y,
## [param d] half its thickness, a rolled rim round a field.
static func _slab(b: Dictionary, at: Vector3, line: Array, d: float, skin: Color, rim: Color, field: Color, middle := Vector2.ZERO, band := 0.12) -> void:
	# (Lacquer, not cloth: a slab has no weave to show.)
	skin = GearFinish.metal(skin)
	field = GearFinish.metal(field)
	for z: float in [-1.0, 1.0]:
		var pts := []
		for v: Vector2 in line:
			pts.append(Vector2(v.x * z, v.y))
		H.board(b, at, I if z > 0.0 else Basis(Vector3.UP, PI), pts, [[1.0, 0.0, skin], [1.0, d * 0.8, skin], [0.985, d * 0.82, rim], [0.95, d, rim.lightened(0.15)], [0.95 - band * 0.7, d, rim], [0.95 - band, d * 0.92, rim], [0.95 - band, d * 0.915, field], [0.0, d * 0.92, field.lightened(0.05)]], Vector2(middle.x * z, middle.y))


static func _mirror(half: Array) -> Array:
	return H.outline(half, 0)


## Pipes along the crown of the head.
static func _pipes(b: Dictionary, q: Dictionary, y: float, z: float, from: float, to: float, r := 0.024) -> void:
	for side: float in [-1.0, 1.0]:
		K.tube(b, T.curve([HEAD + Vector3(from, y * 0.8, side * z), HEAD + Vector3(from + 0.05, y + 0.035, side * z), HEAD + Vector3(to - 0.05, y + 0.035, side * z), HEAD + Vector3(to, y * 0.8, side * z)], 2), [r], [q.metal, q.dark, q.metal], 6)


# --- The plain ranks -----------------------------------------------------------------------------

static func _sledge(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	var s: int = q.s
	var c: Color = q.steel
	var lo := c.darkened(0.28)
	K.lathe(b, HEAD, LIE, [[f, 0.0, c.lightened(0.1)], [f, r * 0.92, c.lightened(0.1)], [f - 0.02, r * 1.12, c.lightened(0.16)], [f - 0.1, r * 1.12, c], [f - 0.14, r * 0.86, lo], [0.09, r * 0.84, c], [-0.09, r * 0.84, c], [-f + 0.14, r * 0.86, lo], [-f + 0.1, r * 1.12, c], [-f + 0.02, r * 1.12, c.lightened(0.08)], [-f, r * 0.92, lo], [-f, 0.0, lo]], 8)
	for x: float in [-1.0, 1.0]:
		_hoop(b, x * 0.105, r * 0.85, 0.042, q, 8)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		if s < 1:
			K.lathe(b, HEAD + Vector3(0, 0, z * r * 0.82), DRESS.face(B), [[0.026, 0.0, q.edge], [0.02, 0.036, q.edge], [0.0, 0.048, q.metal]], 8)
		else:
			A.gear(b, HEAD + Vector3(0, 0, z * r * 0.88), B, 0.088 + 0.012 * s, 0.045, 8, q.metal, q.iron, q.gem if s == 2 else null)
	K.lathe(b, HEAD + Vector3(0, r * 0.8, 0), I, [[0.075, 0.0, q.edge], [0.06, 0.03, q.metal], [0.03, 0.045, q.metal], [0.025, 0.066, q.edge], [0.0, 0.07, q.metal]], 8)
	if s >= 2:
		_hoop(b, f - 0.06, r * 1.12, 0.03, q, 8)
		_hoop(b, -f + 0.06, r * 1.12, 0.03, q, 8)


## The steam hammer, from the foreman's boiler to the royal engine.
static func _engine(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	var s: int = q.s
	var hull: Color = q.coat
	K.lathe(b, HEAD, LIE, [[f - 0.12, r * 0.8, q.steel], [f - 0.17, r * 0.98, hull], [0.0, r, hull], [-f + 0.12, r * 0.98, hull], [-f + 0.06, r * 0.7, q.steel]], 12)
	_striker(b, q, LIE, f, r * (1.06 if s < 6 else 1.14), q.steel, 0.1)
	_hoop(b, f - 0.19, r, 0.04, q)
	_hoop(b, -f + 0.15, r, 0.045, q)
	_jet(b, q, f - 0.04, r, 0.0 if s < 5 else 0.13 + 0.013 * (s - 5))
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		var at := HEAD + Vector3(-0.015, 0, z * r * 0.94)
		if s < 7:
			A.gear(b, at, B, r * (0.76 + 0.03 * (s - 3)), 0.05, 10, q.metal, q.iron, q.gem if s >= 4 else null)
		else:
			A.gear(b, at, B, r * 0.96, 0.05, 11, q.metal, q.iron, null)
			DRESS.furnace(b, at + B.z * 0.02, B, r * 0.5, q, 2 if s < 9 else 3)
	if s < 6:
		K.tube(b, T.curve([HEAD + Vector3(-0.2, r * 0.8, 0), HEAD + Vector3(-0.15, r + 0.05, 0), HEAD + Vector3(0.1, r + 0.05, 0), HEAD + Vector3(0.16, r * 0.8, 0)], 2), [0.03], [q.metal, q.dark, q.metal], 6)
	else:
		_pipes(b, q, r, r * 0.42, -0.23, 0.2)
		DRESS.stack(b, [HEAD + Vector3(-0.09, r * 0.8, 0), HEAD + Vector3(-0.095, r + 0.06, 0), HEAD + Vector3(-0.11, r + 0.1 + 0.012 * (s - 6), 0)], 0.045, q.steel, q, 0.0 if s < 8 else 0.12)
	if s == 9:
		for k in 6:
			# The champion's: a crown of blades round the striking face.
			var a := TAU * (k + 0.5) / 6.0
			var d := LIE * Vector3(sin(a), 0, cos(a))
			K.blade(b, HEAD + Vector3(f - 0.13, 0, 0) + d * r * 1.1, Vector3(1, 0, 0) + d * 0.35, d, 0.19, 0.11, [q.coat, q.coat], q.metal, {"shape": "tongue", "rows": 4, "ridge": 0.14, "edge": 0.012, "bend": -d * 0.12})


# --- The star houses --------------------------------------------------------------------------------

## ★50: the baron's locomotive, its smokebox the striking face.
static func _locomotive(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 0.98
	var red: Color = q.enamel
	K.lathe(b, HEAD, LIE, [[f - 0.13, r * 0.98, q.iron], [f - 0.15, r, q.coat], [-0.12, r, q.coat], [-0.17, r * 0.9, q.coat]], 14)
	_striker(b, q, LIE, f, r * 1.08, q.iron, 0.13, false)
	# Its lamp.
	K.lathe(b, HEAD + Vector3(f + 0.02, 0, 0), LIE, [[0.02, r * 0.3, q.iron], [0.045, r * 0.38, q.edge], [0.03, r * 0.46, q.metal], [0.0, r * 0.5, red]], 10)
	A.ball(b, HEAD + Vector3(f + 0.036, 0, 0), LIE, Vector3(r * 0.32, 0.03, r * 0.32), [(q.gem as Color).lightened(0.55), q.gem], true, 8, 4)
	for x: float in [0.14, 0.0]:
		_hoop(b, x, r, 0.028, q, 14)
	# Funnel, dome and cab.
	K.lathe(b, HEAD + Vector3(0.19, r * 0.8, 0), I, [[0.2, 0.05, q.iron], [0.24, 0.084, q.edge], [0.222, 0.092, q.metal], [0.18, 0.078, red], [0.13, 0.044, red], [0.13, 0.05, q.metal], [0.11, 0.05, q.metal], [0.11, 0.042, q.iron], [0.03, 0.046, q.iron], [0.0, 0.08, q.metal]], 12)
	K.lathe(b, HEAD + Vector3(0.03, r * 0.86, 0), I, [[0.11, 0.0, q.edge], [0.1, 0.03, q.edge], [0.07, 0.056, q.metal], [0.03, 0.06, q.metal], [0.0, 0.074, q.dark]], 10)
	var cab := [Vector2(-0.13, -0.17), Vector2(-0.13, 0.2), Vector2(-0.31, 0.2), Vector2(-0.31, -0.17)]
	_slab(b, HEAD, cab, r * 0.98, q.coat, q.metal, q.coat, Vector2(-0.22, 0.015), 0.16)
	var roof := [Vector2(-0.1, 0.19), Vector2(-0.12, 0.235), Vector2(-0.22, 0.26), Vector2(-0.32, 0.235), Vector2(-0.35, 0.19)]
	_slab(b, HEAD, roof, r * 1.14, red, q.metal, red, Vector2(-0.22, 0.215), 0.2)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		K.stone(b, HEAD + Vector3(-0.22, 0.09, z * r * 0.95), B, Vector3(0.045, 0.05, 0.02), q.gem, q.metal, "square")
		# Driving wheels and their rod.
		for x: float in [-0.21, 0.03]:
			var c := HEAD + Vector3(x, -r * 0.62, z * r * 1.0)
			H.arc(b, c, B, 0.098, 0.028, 0.018, 0, 360, q.metal, 14)
			for k in 6:
				var a := TAU * k / 6.0
				K.blade(b, c, Vector3(sin(a), cos(a), 0), B.z, 0.09, 0.022, [red], null, {"shape": "tongue", "rows": 3, "ridge": 0.4})
			A.ball(b, c + B.z * 0.01, B, Vector3(0.032, 0.032, 0.026), [q.edge, q.metal], false, 7, 4)
		K.tube(b, [HEAD + Vector3(-0.235, -r * 0.8, z * r * 1.16), HEAD + Vector3(0.05, -r * 0.8, z * r * 1.16)], [0.02], [q.steel, q.edge], 6)
	for k in 5:
		# The cowcatcher under the smokebox.
		var x := (k - 2) / 2.0
		K.blade(b, HEAD + Vector3(f - 0.12, -r * 0.82, x * r * 0.6), Vector3(0.85, -0.55, x * 0.34), Vector3(0.6, 0.8, 0), 0.19 - 0.03 * absf(x), 0.05, [red], q.metal, {"shape": "tongue", "rows": 3, "ridge": 0.2, "edge": 0.008})


## ★100: the admiral's airship, rammed home by its own screw.
static func _airship(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 1.08
	# The envelope, navy silk between ribs of silver, its nose the striking face.
	K.lathe(b, HEAD, LIE, [[f - 0.1, r * 0.86, q.steel], [f - 0.15, r * 0.98, q.steel], [f - 0.155, r * 0.98, q.coat], [0.04, r * 1.08, q.coat], [-0.09, r * 1.0, q.coat], [-0.2, r * 0.78, q.coat], [-0.205, r * 0.8, q.steel], [-f + 0.03, r * 0.42, q.steel], [-f, r * 0.2, q.iron]], 16)
	_striker(b, q, LIE, f, r * 1.04, q.steel, 0.1)
	_hoop(b, 0.045, r * 1.07, 0.034, q, 16)
	_hoop(b, -0.2, r * 0.79, 0.034, q, 16)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var d := LIE * Vector3(sin(a), 0, cos(a))
		K.tube(b, [HEAD + Vector3(f - 0.16, 0, 0) + d * r * 0.98, HEAD + Vector3(0.04, 0, 0) + d * r * 1.09, HEAD + Vector3(-0.09, 0, 0) + d * r * 1.01, HEAD + Vector3(-0.2, 0, 0) + d * r * 0.79], [0.011], [q.second, q.second], 5)
	DRESS.propeller(b, HEAD + Vector3(-f - 0.015, 0, 0), Basis(Vector3.UP, -PI * 0.5), r * 1.3, 4, [q.second, q.steel], q, 0.42, PI * 0.25)
	for k in 3:
		# Tail fins.
		var a: float = [0.0, PI * 0.5, -PI * 0.5][k]
		var d := Vector3(0, cos(a), sin(a))
		K.blade(b, HEAD + Vector3(-0.1, 0, 0) + d * r * 0.9, d + Vector3(-0.75, 0, 0), d.cross(Vector3(1, 0, 0)), 0.23, 0.17, [q.coat, q.coat], q.metal, {"shape": "tongue", "rows": 4, "ridge": 0.06, "edge": 0.012, "bend": Vector3(-0.35, 0, 0)})
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		K.badge(b, HEAD + Vector3(0.03, 0, z * r * 1.05), B, 0.13, [q.enamel, q.enamel], q.gem, 3, "round")
	_pipes(b, q, -r, r * 0.3, -0.18, 0.18, 0.018)


## ★150: the colossus' anvil, chained, a horn of black iron behind.
static func _anvil(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	var body := [Vector2(f - 0.05, 0.21), Vector2(f - 0.05, -0.2), Vector2(0.14, -0.13), Vector2(0.1, -0.2), Vector2(-0.12, -0.2), Vector2(-0.15, -0.09), Vector2(-0.3, -0.03), Vector2(-0.47, 0.13), Vector2(-0.3, 0.19), Vector2(-0.12, 0.225), Vector2(0.14, 0.225)]
	_slab(b, HEAD, body, r * 0.82, q.iron, q.metal, q.coat, Vector2(0.03, 0.02), 0.13)
	# The face: two plates of polished steel bolted on.
	var plate := [Vector2(f + 0.03, 0.235), Vector2(f + 0.055, 0.2), Vector2(f + 0.055, -0.19), Vector2(f + 0.03, -0.225), Vector2(f - 0.1, -0.225), Vector2(f - 0.1, 0.235)]
	_slab(b, HEAD, plate, r * 1.14, q.enamel, q.metal, q.enamel, Vector2(f - 0.02, 0.0), 0.2)
	A.gear(b, HEAD + Vector3(f + 0.058, 0.004, 0), Basis(Vector3.UP, PI * 0.5), 0.15, 0.024, 11, GearFinish.metal(q.coat), q.iron, q.gem)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		A.gear(b, HEAD + Vector3(0.02, 0.012, z * r * 0.86), B, 0.165, 0.05, 11, q.metal, q.iron, null)
		DRESS.dial(b, HEAD + Vector3(0.02, 0.012, z * (r * 0.86 + 0.034)), B, 0.092, q, Color("f4ead0"), 6)
		DRESS.piston(b, HEAD + Vector3(0.0, 0.2, z * r * 0.62), HEAD + Vector3(f - 0.08, 0.2, z * r * 0.62), 0.034, q, q.enamel)
		K.chain(b, T.curve([HEAD + Vector3(-0.27, 0.1, z * r * 0.86), HEAD + Vector3(-0.2, -0.13, z * r * 1.0), HEAD + Vector3(-0.02, -0.21, z * r * 0.9), HEAD + Vector3(0.17, -0.13, z * r * 0.95)], 3), 0.02, q.enamel)
		for k in 4:
			var at := HEAD + Vector3(f - 0.022, 0.15 - 0.1 * k, z * r * 1.1)
			K.lathe(b, at, DRESS.face(B), [[0.022, 0.0, q.edge], [0.014, 0.018, q.edge], [0.0, 0.023, q.metal]], 6)
	for k in 2:
		DRESS.stack(b, [HEAD + Vector3(-0.08 - 0.12 * k, 0.18, 0), HEAD + Vector3(-0.09 - 0.125 * k, 0.28 - 0.03 * k, 0), HEAD + Vector3(-0.11 - 0.13 * k, 0.33 - 0.04 * k, 0)], 0.044, q.iron, q, 0.15)


## ★200: the emperor's clock tower, struck on the hour.
static func _clock(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	var tower := [Vector2(f - 0.1, 0.19), Vector2(f - 0.1, -0.19), Vector2(-f + 0.1, -0.19), Vector2(-f + 0.1, 0.19), Vector2(0, 0.3)]
	_slab(b, HEAD, tower, r * 0.86, q.coat, q.metal, q.coat, Vector2(0, 0.02), 0.1)
	for x: float in [-1.0, 1.0]:
		var B := LIE if x > 0.0 else BACK
		_striker(b, q, B, f - (0.0 if x > 0.0 else 0.03), r * (1.14 if x > 0.0 else 0.98), q.steel, 0.1)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		var c := HEAD + Vector3(0, 0.0, z * r * 0.9)
		A.gear(b, c, B, 0.2, 0.034, 14, q.metal, q.coat, null)
		DRESS.dial(b, c + B.z * 0.024, B, 0.15, q, Color("fff2d6"), 12)
	for k in 3:
		# Spire and pinnacles.
		var x: float = [-0.19, 0.19, 0.0][k]
		var tall: float = [0.22, 0.22, 0.36][k]
		var w: float = [0.034, 0.034, 0.058][k]
		K.lathe(b, HEAD + Vector3(x, [0.2, 0.2, 0.25][k], 0), I, [[tall, 0.0, q.edge], [tall * 0.62, w * 0.5, q.metal], [tall * 0.58, w * 1.1, q.edge], [tall * 0.5, w * 0.85, q.metal], [tall * 0.5, w * 0.84, q.coat], [tall * 0.18, w, q.coat], [tall * 0.18, w * 1.03, q.metal], [tall * 0.08, w * 1.5, q.edge], [-0.03, w * 1.25, q.metal]], 8)
	K.stone(b, HEAD + Vector3(0, 0.33, r * 0.36), I, Vector3(0.026, 0.036, 0.02), q.gem, q.metal, "drop")
	K.stone(b, HEAD + Vector3(0, 0.33, -r * 0.36), Basis(Vector3.UP, PI), Vector3(0.026, 0.036, 0.02), q.gem, q.metal, "drop")


## The orrery: a small sun hung on its rings between two drums of ivory and copper.
static func _orrery(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 1.04
	for x: float in [-1.0, 1.0]:
		var B := LIE if x > 0.0 else BACK
		var e := f - (0.0 if x > 0.0 else 0.05)
		K.lathe(b, HEAD, B, [[e - 0.09, r * 0.86, q.coat], [e - 0.16, r * 0.98, q.coat], [e - 0.17, r * 1.02, q.metal], [e - 0.2, r * 0.9, q.edge], [e - 0.215, r * 0.5, q.metal], [e - 0.235, 0.0, q.metal]], 12)
		_striker(b, q, B, e, r * (1.1 if x > 0.0 else 0.94), q.hide, 0.09)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var d := Vector3(0, cos(a), sin(a)) * r * 0.92
		K.tube(b, [HEAD + d + Vector3(-0.17, 0, 0), HEAD + d * 1.12, HEAD + d + Vector3(0.2, 0, 0)], [0.019, 0.024, 0.019], [q.metal, q.edge, q.metal], 6)
	A.ball(b, HEAD, I, Vector3.ONE * 0.118, [(q.gem as Color).lightened(0.55), q.gem, (q.gem as Color).lerp(Color("ff5a14"), 0.4)], true, 12, 7)
	for k in 12:
		# The sun's rays through its girdle of gold, long and short.
		var a := TAU * (k + 0.5) / 12.0
		if absf(sin(a)) < 0.3:
			continue
		var d := Vector3(sin(a) * 0.32, cos(a), sin(a)).normalized()
		K.blade(b, HEAD + d * 0.2, d, Vector3(0.94, 0, -0.32), 0.13 if k % 2 == 0 else 0.085, 0.05, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "ridge": 0.3, "back": true})
	for x: float in [-1.0, 1.0]:
		for k in 6:
			# White enamel petals closing on the sun from either drum.
			var a := TAU * (k + 0.5) / 6.0
			var d := Vector3(0, cos(a), sin(a))
			K.blade(b, HEAD + Vector3(x * (f - (0.15 if x > 0.0 else 0.2)), 0, 0) + d * r * 0.9, Vector3(-x, 0, 0) + d * 0.34, d, 0.13, 0.105, [q.coat, q.coat], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.14, "edge": 0.007, "bend": d * 0.16})
	H.arc(b, HEAD, I, 0.2, 0.026, 0.012, 0, 360, q.metal, 24)
	H.arc(b, HEAD, Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, 0.5), 0.165, 0.022, 0.01, 0, 360, q.enamel, 22)
	H.arc(b, HEAD, Basis(Vector3.UP, -0.8) * Basis(Vector3.RIGHT, -0.4), 0.135, 0.018, 0.009, 0, 360, q.metal, 20)
	for k in 4:
		var a := deg_to_rad([28.0, 122.0, 214.0, 318.0][k])
		A.ball(b, HEAD + Vector3(sin(a), cos(a), 0) * 0.2, I, Vector3.ONE * [0.036, 0.026, 0.032, 0.022][k], [[q.enamel, q.edge, q.hide, q.enamel][k]], false, 8, 6)
	K.lathe(b, HEAD + Vector3(0, 0.2, 0), I, [[0.17, 0.0, q.edge], [0.075, 0.02, q.metal], [0.055, 0.042, q.edge], [0.03, 0.026, q.metal], [0.0, 0.04, q.metal]], 8)


# --- The sets ----------------------------------------------------------------------------------------

## ★250: the furnace itself, black iron round a molten heart, full draught behind.
static func _furnace(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 1.04
	K.lathe(b, HEAD, LIE, [[f - 0.14, r * 0.9, q.steel], [f - 0.18, r * 1.04, q.steel], [0.0, r * 1.08, q.iron], [-f + 0.16, r * 1.02, q.steel], [-f + 0.06, r * 0.7, q.iron]], 10)
	_striker(b, q, LIE, f, r * 1.18, q.steel, 0.12)
	_hoop(b, f - 0.17, r * 1.03, 0.04, q, 10)
	_hoop(b, -f + 0.17, r * 1.02, 0.05, q, 10)
	for k in 6:
		# Molten seams, and iron teeth biting forward over them.
		var a := TAU * (k + 0.5) / 6.0
		var d := LIE * Vector3(sin(a), 0, cos(a))
		K.fire(b, HEAD + Vector3(f - 0.14, 0, 0) + d * r * 1.12, Vector3(1, 0, 0) + d * 0.5, d, 0.23, 0.12, q.enamel)
		K.blade(b, HEAD + Vector3(f - 0.13, 0, 0) + d * r * 1.14, Vector3(1, 0, 0) + d * 0.3, d, 0.21, 0.1, [q.steel, q.steel, q.shade], q.metal, {"shape": "sword", "rows": 4, "ridge": 0.2, "edge": 0.011, "bend": -d * 0.1})
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		var c := HEAD + Vector3(-0.01, 0, z * r * 1.02)
		A.gear(b, c, B, r * 1.12, 0.05, 12, q.metal, q.iron, null)
		DRESS.furnace(b, c + B.z * 0.02, B, r * 0.68, q, 4)
	for k in 3:
		var a := deg_to_rad([0.0, 118.0, -118.0][k])
		var d := Vector3(0, cos(a), sin(a)) * r * 0.42
		DRESS.stack(b, [HEAD + d + Vector3(-f + 0.12, 0, 0), HEAD + d * 1.1 + Vector3(-f + 0.02, 0, 0), HEAD + d * 1.25 + Vector3(-f - 0.05, 0, 0)], 0.048, q.steel, q, 0.0)
		K.fire(b, HEAD + d * 1.3 + Vector3(-f - 0.08, 0, 0), Vector3(-1, 0.12, 0) + d * 0.8, d, 0.2, 0.12, q.gem, 0.1)
	for x: float in [-0.14, 0.08]:
		DRESS.stack(b, [HEAD + Vector3(x, r * 0.8, 0), HEAD + Vector3(x - 0.005, r + 0.07, 0), HEAD + Vector3(x - 0.03, r + 0.14, 0)], 0.044, q.steel, q, 0.17)


## ★300: the jade dragon climbs the haft and lies along the drum, its breath before the
## blow, the pearl held in its claws behind.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 0.98
	var hide := GearFinish.scale(Color("22b48c"))
	K.lathe(b, HEAD, LIE, [[f - 0.1, r * 0.86, q.coat], [f - 0.16, r, q.coat], [-f + 0.2, r, q.coat], [-f + 0.13, r * 0.8, q.coat]], 12)
	_striker(b, q, LIE, f, r * 1.14, GearFinish.satin(Color("0f7a62")), 0.11)
	_hoop(b, f - 0.17, r, 0.04, q)
	_hoop(b, -f + 0.18, r, 0.05, q)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		A.gear(b, HEAD + Vector3(0.0, -0.01, z * r * 0.94), B, r * 0.7, 0.045, 10, q.metal, q.coat, q.gem)
	# The pearl.
	var pearl := GearFinish.pearl(Color("eafff6"))
	var at := HEAD + Vector3(-f - 0.02, 0, 0)
	A.ball(b, at, BACK, Vector3.ONE * r * 0.62, [Color(1, 1, 1, pearl.a), pearl, pearl.darkened(0.08)], false, 12, 7)
	K.talons(b, at, BACK, r * 0.62, 5, 128.0, 0.024, [q.metal, q.metal, q.edge])
	# The dragon: tail above the upper hand, twice round the haft, up behind the head and over.
	var path := []
	var radii := []
	for k in 17:
		var u := k / 16.0
		var a := TAU * 1.75 * u + PI * 0.5
		path.append(Vector3(sin(a) * lerpf(0.07, 0.115, u), lerpf(0.68, 1.16, u), cos(a) * lerpf(0.07, 0.115, u)))
		radii.append(lerpf(0.012, 0.05, u))
	for v: Vector3 in T.curve([Vector3(-0.14, 1.24, -0.12), Vector3(-0.2, HEAD.y + 0.02, -r * 1.14), Vector3(-0.17, HEAD.y + r * 0.95, -r * 0.62), Vector3(-0.08, HEAD.y + r * 1.34, 0.0), Vector3(0.04, HEAD.y + r * 1.42, 0.0)], 3):
		path.append(v)
		radii.append(0.056)
	K.serpent(b, path, radii, [hide.darkened(0.25), hide, hide], q.metal, GearFinish.feather(Color("5cf0c4")), func(i: int) -> Vector3:
		var v: Vector3 = path[i]
		return -Vector3(v.x, 0, v.z) if v.y < 1.2 else HEAD - v, 9, 1.5, 7)
	var look := Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, 0.16)
	var head := HEAD + Vector3(0.1, r * 1.62, 0)
	D.dragon(b, head, look, 0.26, {"hide": hide, "horn": q.metal, "fin": GearFinish.feather(Color("5cf0c4")), "gem": q.gem}, 1)
	for z: float in [-1.0, 1.0]:
		K.fire(b, head + look * Vector3(z * 0.035, -0.06, 0.24), look * Vector3(z * 0.24, -0.1, 1), look * Vector3(z, 1, 0), 0.27, 0.13, Color("4affc4"), 0.12 * z)


## ★350: a storm in crystal, cloud rolling off the drum, the screw turning behind.
static func _storm(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	K.lathe(b, HEAD, LIE, [[f - 0.13, r * 0.84, q.second], [f - 0.17, r * 1.0, q.second], [0.09, r * 1.02, q.second], [0.09, r * 1.02, q.coat], [-0.09, r * 1.02, q.coat], [-0.09, r * 1.02, q.second], [-f + 0.16, r, q.second], [-f + 0.08, r * 0.6, q.second]], 14)
	_striker(b, q, LIE, f - 0.06, r * 1.12, q.steel, 0.1, false)
	for k in 7:
		# The striking face: a cluster of crystal.
		var a := TAU * k / 6.0
		var d := LIE * Vector3(sin(a), 0, cos(a)) * (0.0 if k == 6 else 1.0)
		K.crystal(b, HEAD + Vector3(f - 0.06, 0, 0) + d * r * 0.55, Vector3(1, 0, 0) + d * 0.42, 0.24 if k == 6 else 0.17, 0.15 if k == 6 else 0.105, q.gem, 0.5, 6 if k == 6 else 5)
	_hoop(b, 0.1, r * 1.02, 0.03, q, 14)
	_hoop(b, -0.1, r * 1.02, 0.03, q, 14)
	DRESS.propeller(b, HEAD + Vector3(-f - 0.01, 0, 0), Basis(Vector3.UP, -PI * 0.5), r * 1.55, 5, [q.second, q.steel, q.enamel], q, 0.36, 0.0)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		for k in 3:
			var R: float = [0.082, 0.062, 0.05][k]
			K.scroll(b, HEAD + Vector3([-0.17, -0.02, 0.15][k], [0.0, 0.1, 0.05][k], z * r * [1.02, 0.96, 1.0][k]), Vector3([-1.0, 1.0, 1.0][k], 0.2, 0), Vector3(0, 1, 0), R, 1.25, R * 0.34, [q.metal, q.second, q.edge], 12, 6, R)
		D.bolt(b, HEAD + Vector3(0.0, -0.05, z * r * 1.1), B, 0.15, q.metal, (q.gem as Color).lightened(0.4))
	K.crystal(b, HEAD + Vector3(0, r * 0.9, 0), Vector3(0, 1, 0), 0.26, 0.095, q.gem, 0.4, 6)
	for x: float in [-1.0, 1.0]:
		K.crystal(b, HEAD + Vector3(x * 0.07, r * 0.85, 0), Vector3(x * 0.6, 1, 0), 0.16, 0.06, q.gem, 0.4, 5)


## ★500: the clock of heaven, two bells of pearl in lotus leaves and a wheel of rays.
static func _heaven(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r * 1.0
	var white := Color(1, 1, 1, (q.coat as Color).a)
	K.lathe(b, HEAD, LIE, [[f - 0.12, r * 0.98, white], [f - 0.2, r * 0.92, q.coat], [0.07, r * 0.78, q.coat], [0.07, r * 0.86, q.metal], [0.0, r * 0.92, q.edge], [-0.07, r * 0.86, q.metal], [-0.07, r * 0.78, q.coat], [-f + 0.2, r * 0.88, q.coat], [-f + 0.1, r * 0.7, white], [-f + 0.05, r * 0.4, white]], 14)
	_striker(b, q, LIE, f, r * 1.12, white, 0.1)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var d := LIE * Vector3(sin(a), 0, cos(a))
		K.blade(b, HEAD + Vector3(f - 0.13, 0, 0) + d * r * 0.98, Vector3(-1, 0, 0) + d * 0.5, d, 0.2, 0.13, [q.second, q.second] if k % 2 == 0 else [q.coat, white], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.12, "edge": 0.011, "bend": d * 0.1})
	_jet(b, q, f - 0.08, r * 0.92, 0.2)
	var c := HEAD
	A.cog_ring(b, c, I, 0.3, 0.04, 0.045, 16, 0.026, q.metal)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		DRESS.dial(b, c + Vector3(0, 0, z * r * 0.94), B, 0.155, q, white, 12)
	for k in 12:
		if k in [5, 6, 7]:
			continue
		var a := TAU * k / 12.0
		var d := Vector3(sin(a), cos(a), 0)
		if k % 3 == 0:
			K.tube(b, [c + d * 0.14, c + d * 0.27], [0.017], [q.metal, q.edge], 5)
		K.blade(b, c + d * 0.315, d, Vector3(0, 0, 1), 0.15 if k % 3 == 0 else 0.09, 0.066, [q.coat, white] if k % 3 == 0 else [q.metal, q.edge], q.metal if k % 3 == 0 else null, {"shape": "spear", "rows": 4, "ridge": 0.24, "edge": 0.009})


## Chatur: Vishvakarman's hammer, the wheel of the sun between two faces of enamel.
static func _maker(b: Dictionary, q: Dictionary) -> void:
	var f: float = q.f
	var r: float = q.r
	var dark := GearFinish.metal(Color("3a1a0a"))
	for x: float in [-1.0, 1.0]:
		# The two hammer-heads, stepped like a temple's plinth.
		var e := f + (0.02 if x > 0.0 else -0.06)
		var line := []
		for v: Vector2 in [Vector2(e, 0.21), Vector2(e, -0.21), Vector2(e - 0.1, -0.25), Vector2(e - 0.15, -0.2), Vector2(e - 0.24, -0.12), Vector2(e - 0.24, 0.12), Vector2(e - 0.15, 0.2), Vector2(e - 0.1, 0.25)]:
			line.append(Vector2(v.x * x, v.y))
		_slab(b, HEAD, line, r * 0.98, q.steel, q.metal, q.steel, Vector2(x * (e - 0.11), 0), 0.17)
		var tip := [Vector2(x * (e + 0.045), 0.185), Vector2(x * (e + 0.045), -0.185), Vector2(x * (e - 0.015), -0.235), Vector2(x * (e - 0.015), 0.235)]
		_slab(b, HEAD, tip, r * 1.06, dark, q.metal, dark, Vector2(x * (e + 0.015), 0), 0.3)
		A.gear(b, HEAD + Vector3(x * (e + 0.05), 0, 0), Basis(Vector3.UP, x * PI * 0.5), 0.15, 0.022, 12, q.metal, q.steel, q.gem)
		for z: float in [-1.0, 1.0]:
			K.scroll(b, HEAD + Vector3(x * (e - 0.12), 0.01, z * r * 0.96), Vector3(x, 0.3, 0).normalized(), Vector3(0, 1, 0), 0.05, 1.25, 0.017, [q.metal, q.edge], 11, 5, 0.05)
			K.scroll(b, HEAD + Vector3(x * (e - 0.12), -0.02, z * r * 0.96), Vector3(x, -0.3, 0).normalized(), Vector3(0, -1, 0), 0.05, 1.25, 0.017, [q.metal, q.edge], 11, 5, 0.05)
	K.lathe(b, HEAD, LIE, [[0.2, r * 0.62, dark], [-0.2, r * 0.62, dark]], 10)
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		var c := HEAD + Vector3(0, 0, z * r * 0.92)
		for k in 10:
			var a := TAU * (k + 0.5) / 10.0
			var d := B * Vector3(sin(a), cos(a), 0)
			K.blade(b, c - B.z * 0.012 + d * 0.17, d, B.z, 0.13 if k % 2 == 0 else 0.095, 0.075, [q.metal, q.edge] if k % 2 == 0 else [q.enamel, q.enamel], null if k % 2 == 0 else q.metal, {"shape": "flame", "rows": 3, "bend": B * Vector3(cos(a), -sin(a), 0) * 0.26, "ridge": 0.2, "edge": 0.009})
		A.gear(b, c, B, 0.2, 0.05, 12, q.metal, dark, null)
		DRESS.furnace(b, c + B.z * 0.026, B, 0.115, q, 0)
		K.stone(b, c + B.z * 0.05, B, Vector3(0.05, 0.05, 0.036), q.gem, q.edge, "round")
	# The finial, a tower of small wheels alight.
	K.lathe(b, HEAD + Vector3(0, 0.22, 0), I, [[0.26, 0.0, q.edge], [0.14, 0.024, q.metal], [0.115, 0.05, q.edge], [0.1, 0.03, q.metal], [0.095, 0.075, q.edge], [0.075, 0.075, q.metal], [0.07, 0.045, q.steel], [0.05, 0.05, q.steel], [0.045, 0.1, q.edge], [0.02, 0.1, q.metal], [-0.03, 0.06, q.metal]], 10)
	for x: float in [-1.0, 1.0]:
		K.fire(b, HEAD + Vector3(x * 0.07, 0.23, 0), Vector3(x * 0.55, 1, 0), Vector3(0, 0, 1), 0.2, 0.1, q.gem, 0.1 * x)
