extends RefCounted
## The defender's outfits: the living fortress. A gate guard's quilted coat and iron collar
## grow into walls of plate: a rampart round the neck, a lit castle gate on the breast, a
## tower on either shoulder, courses of lamellar over the hips and the keep's banners down
## the back instead of a cape. Every star is a keep of its own: the emerald one with green
## cones, the ice-blue citadel with a second wall, the sun gate under gold domes, the dark
## cathedral with its rose window; the gods' white colonnade, the Glacier Bastion of grown
## ice, the jade pagoda on its cliff, heaven's pearl domes, and the Guardian of the Four
## Quarters under his prang with a ward shield to each. Drawn by Regalia for every tier, in
## ChibiGear's bone frames.
## The outfit has shoes of its own (the part "shoe"), worn on the Foot bones.
const SHOES := true
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")

const NAVY := Color("1d3f8a")
const GOLD := Color("d0882c")
const LEATHER := Color("6d4a30")


## The rank's colours: plate (the walls) and low (its second metal), trim, cape (the
## banners) and deep (their lining), coat (the second cloth), roof, gem (the lit windows),
## jewel (the set stones).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("93a2b4"), "low": Color("5d6c80"), "trim": GOLD, "cape": NAVY, "deep": Color("101f4a"), "coat": Color("182a5c"), "roof": Color("1f4a9c"), "gem": Color("ffd06a"), "jewel": Color("3aa0ff"), "dark": Color("20242f"), "ice": false}
	if rank >= Regalia.PLAIN:
		q.plate = [Color("767c86"), Color("7d8691"), Color("8791a0"), Color("8f9bab"), Color("94a3b6"), Color("98a8bd"), Color("8ba2c8"), Color("a5b2c2"), Color("4c6da8"), Color("a6b4c8")][g]
		q.trim = [Color("95662f"), Color("95662f"), Color("a0702f"), Color("b07a30"), GOLD, GOLD, GOLD, GOLD, GOLD, GOLD][g]
		q.cape = [Color("4d6a94"), Color("46659a"), Color("3a5c9c"), NAVY, NAVY, NAVY, NAVY, NAVY, Color("1a357c"), Color("1c44a0")][g]
		return _finish(q)
	match rank:
		Regalia.STAR + 0:
			q.plate = Color("5a7ba0"); q.low = Color("1f6a58"); q.trim = Color("d08a30"); q.gem = Color("5cf5bc"); q.jewel = Color("1fd68c"); q.cape = Color("0f5a48"); q.deep = Color("08302c"); q.coat = Color("20364e"); q.roof = Color("16785c")
		Regalia.STAR + 1:
			q.plate = Color("a3b5ca"); q.low = Color("2a5cae"); q.trim = Color("e2edf8"); q.gem = Color("7fe8ff"); q.jewel = Color("36c8ff"); q.cape = Color("1c52ac"); q.deep = Color("0d2458"); q.coat = Color("2c3f60"); q.roof = Color("2560c0")
		Regalia.STAR + 2:
			q.plate = Color("23407e"); q.low = Color("d08a30"); q.trim = Color("d08a30"); q.gem = Color("ffdf8a"); q.jewel = Color("4fd0ff"); q.cape = Color("152c68"); q.deep = Color("0a1636"); q.coat = Color("ece2cc"); q.roof = Color("d2902e")
		Regalia.STAR + 3:
			q.plate = Color("3a3560"); q.low = Color("6a3aa0"); q.trim = Color("cc8a34"); q.gem = Color("ec9cff"); q.jewel = Color("d86bff"); q.cape = Color("4a2494"); q.deep = Color("180c34"); q.coat = Color("1f1a3a"); q.roof = Color("5a34a8"); q.dark = Color("151226")
		Regalia.DIVINE:
			q.plate = Color("d4d8e0"); q.low = Color("24489a"); q.trim = Color("d0983c"); q.gem = Color("8fe2ff"); q.jewel = Color("3f9aff"); q.cape = Color("2248a0"); q.deep = Color("10244e"); q.coat = Color("ece6da"); q.roof = Color("d0983c")
		Regalia.SET:
			q.plate = Color("9ad4f6"); q.low = Color("3a96e0"); q.trim = Color("e6f4fc"); q.gem = Color("a4f4ff"); q.jewel = Color("7fe4ff"); q.cape = Color("1f64b4"); q.deep = Color("0b2656"); q.coat = Color("123a78"); q.roof = Color("4aa8e6"); q.dark = Color("123058"); q.ice = true
		Regalia.SKY:
			q.plate = Color("e2ece8"); q.low = Color("1f9a78"); q.trim = Color("d29436"); q.gem = Color("9fffe0"); q.jewel = Color("1fc894"); q.cape = Color("168a6c"); q.deep = Color("0a4a40"); q.coat = Color("3a8cd0"); q.roof = Color("159672"); q.dark = Color("124a40")
		Regalia.HEAVEN:
			q.plate = Color("f4efe6"); q.low = Color("2c5cb4"); q.trim = Color("dcA648"); q.gem = Color("7ff0d0"); q.jewel = Color("2f7be8"); q.cape = Color("fff8ea"); q.deep = Color("2450a4"); q.coat = Color("2450a4"); q.roof = Color("dca040"); q.dark = Color("1c3468")
		Regalia.CHATUR:
			q.plate = Color("dfe8f4"); q.low = Color("2c6cc8"); q.trim = Color("d8983a"); q.gem = Color("b8ecff"); q.jewel = Color("6cc4ff"); q.cape = Color("2a6cd0"); q.deep = Color("0e2a68"); q.coat = Color("e8eef8"); q.roof = Color("2f78dc"); q.dark = Color("16264c")
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var g: int = q.g
	for key in ["plate", "low", "trim", "roof"]:
		q[key] = GearFinish.metal(q[key])
	if g == 18:
		q.plate = GearFinish.pearl(q.plate)
	if g == 15:
		q.plate = GearFinish.gem(q.plate)
		q.low = GearFinish.gem(q.low)
	q["bars"] = GearFinish.metal(q.dark)
	q.jewel = GearFinish.gem(q.jewel)
	if g >= 4:
		q.cape = GearFinish.tag(q.cape, GearFinish.BROCADE if g >= 9 else GearFinish.SATIN)
		q.coat = GearFinish.satin(q.coat)
		q.deep = GearFinish.satin(q.deep)
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _pauldron(b, q, side)
		"belt": _belt(b, q)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": _shoe(b, q, side)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- The chest -------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	_banners(b, q)
	if g < 2:
		_guard(b, q)
	else:
		_walls(b, q)
	_gorget(b, q)


## Lv.1-20: a quilted blue coat, a strap for the shield, an iron disc over the heart.
static func _guard(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.cape
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.092, 0.096, 0.086, -0.004), Vector4(0.06, 0.128, 0.109, -0.006), Vector4(0.02, 0.135, 0.115, -0.007), Vector4(-0.03, 0.131, 0.112, -0.007), Vector4(-0.08, 0.131, 0.112, -0.007), Vector4(-0.1, 0.134, 0.115, -0.007)], [coat.lightened(0.14), coat.lightened(0.05), coat, coat.darkened(0.06), coat.darkened(0.14), coat.darkened(0.3)], -180.0, 180.0, 18)
	for k in 7:
		var a := deg_to_rad(-66.0 + 22.0 * k)
		F.block(b, Vector3(sin(a) * 0.134, -0.09, cos(a) * 0.115 - 0.007), Basis(Vector3.UP, a), Vector3(0.005, 0.15, 0.004), coat.darkened(0.32))
	for y in [0.03, -0.05]:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y + 0.004, 0.137, 0.117, -0.007), Vector4(y - 0.004, 0.137, 0.117, -0.007)], [coat.darkened(0.3), coat.darkened(0.34)], -180.0, 180.0, 16)
	var pts := []
	var cols := []
	var strap := LEATHER.darkened(0.25)
	for i in 8:
		var a: float = deg_to_rad(lerpf(-62.0, 58.0, i / 7.0))
		var y := lerpf(0.078, -0.092, i / 7.0)
		var out := Vector3(sin(a), 0, cos(a) * 0.87)
		var way := Vector3(-0.01, 0.014, 0)
		pts.append([out * 0.139 - way + Vector3(0, y, -0.007), out * 0.144 + Vector3(0, y, -0.007), out * 0.139 + way + Vector3(0, y, -0.007)])
		cols.append([strap.darkened(0.12), strap.lightened(0.14), strap])
	K.grid(b, pts, cols, Vector3(0, 0, 1))
	if int(q.g) == 1:
		K.boss(b, Vector3(0.0, 0.01, 0.112), Basis.IDENTITY, 0.05, 0.016, q.plate, 12)
		F.mark(b, Vector3(0.0, 0.012, 0.127), Basis.IDENTITY, 0.024, q.trim)
	else:
		K.boss(b, Vector3(0, -0.006, 0.122), Basis.IDENTITY, 0.02, 0.012, q.trim, 8)


## The cuirass: a barrel of plate like a drum tower, a gold keel, lamellar under it, and on
## the breast the castle: its mark, then a gate with the light on behind the portcullis.
static func _walls(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var fluted := g == 14
	var lumps := [[36.0, 0.02, 24.0, 0.04, 0.007]]
	if fluted:
		lumps = []
		for k in 6:
			lumps.append([8.0 + 16.0 * k, 0.01, 4.6, 0.06, 0.005])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.02, 0.129, 0.111, -0.008), Vector4(-0.06, 0.124, 0.107, -0.008), Vector4(-0.15, 0.136, 0.117, -0.008)], [(q.coat as Color).darkened(0.35), (q.coat as Color).darkened(0.1), (q.coat as Color).darkened(0.25)], -180.0, 180.0, 12)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.094, 0.094, 0.083, -0.005), Vector4(0.074, 0.126, 0.107, -0.008), Vector4(0.074, 0.126, 0.107, -0.008), Vector4(0.046, 0.146, 0.126, -0.008), Vector4(0.0, 0.15, 0.131, -0.008), Vector4(-0.03, 0.145, 0.126, -0.008), Vector4(-0.03, 0.15, 0.131, -0.008), Vector4(-0.038, 0.153, 0.134, -0.008), Vector4(-0.048, 0.147, 0.128, -0.008)],
		[trim, trim.darkened(0.1), plate.lightened(0.12), plate.lightened(0.05), plate, plate.darkened(0.12), trim, trim.lightened(0.14), trim.darkened(0.14)], -180.0, 180.0, 18 if not fluted else 36, lumps)
	# Lamellar to the belt.
	if g >= 4:
		F.lamellar(b, [Vector4(-0.082, 0.131, 0.113, -0.008), Vector4(-0.046, 0.136, 0.118, -0.008)], 12, 0.044, plate.darkened(0.1) if g < 9 else q.low, trim if g >= 9 else plate.lightened(0.15), -120.0, 120.0)
	else:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.046, 0.134, 0.116, -0.008), Vector4(-0.092, 0.137, 0.119, -0.008)], [plate.darkened(0.25), plate.darkened(0.05)], -180.0, 180.0, 14)
	var ground := P.wrap(Vector2(0.151, 0.133), 0.0)
	if g < 9:
		var line := K.outline([Vector2(0, 0.062), Vector2(0.044, 0.062), Vector2(0.056, 0.05), Vector2(0.056, 0.0), Vector2(0.034, -0.036), Vector2(0, -0.054)])
		if g >= 4:
			P.framed(b, ground, line, 0.0075, 0.007, trim, q.cape if g < 7 else q.low, Vector2.ZERO, 0.3)
		F.mark(b, ground.call(Vector3(0, 0.008, 0.008)), Basis(Vector3.RIGHT, -0.04), 0.026 + 0.0012 * g, trim.lightened(0.08), q.gem if g >= 6 else null)
		return
	match g:
		14:
			_aegis(b, q, ground, Vector2(0, 0.0), 0.058, 0.004)
			return
		15:
			_ice_gate(b, q, ground)
			return
		19:
			for side in [-1.0, 1.0]:
				for k in 3:
					P.tress(b, ground.call(Vector3(side * 0.03, 0.024 - 0.022 * k, 0.004)), Vector3(side, 0.42 - 0.36 * k, -0.34).normalized(), Vector3(side * 0.3, 0.1, 1).normalized(), 0.1 - 0.012 * k, 0.034, q.low, q.low, 0.18 * side, 0.0, {"rim": trim, "edge": 0.26, "rows": 3})
			ward(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0.0, 0.008)), 0.06, q)
			return
	# Two drum towers in relief flank the gate, a wall between them.
	var field: Color = q.low if g != 12 else plate.lightened(0.08)
	var wall := K.outline([Vector2(0, 0.056), Vector2(0.076, 0.056), Vector2(0.086, 0.038), Vector2(0.086, -0.024), Vector2(0.046, -0.046), Vector2(0, -0.06)])
	if g in [13, 18]:
		wall = K.outline([Vector2(0, 0.072), Vector2(0.04, 0.054), Vector2(0.086, 0.046), Vector2(0.086, -0.024), Vector2(0.046, -0.046), Vector2(0, -0.06)])
	P.framed(b, ground, wall, 0.007, 0.007, trim, field, Vector2.ZERO, 0.3)
	F.gate(b, ground, Vector2(0, -0.038), 0.033, 0.077, 0.009, q, g in [13, 18], 2 if g < 13 else 3)
	for side in [-1.0, 1.0]:
		var at: Vector3 = ground.call(Vector3(side * 0.062, -0.036, 0.004))
		F.tower(b, at, Basis(Vector3.UP, side * 0.42), 0.0165, 0.066, q, {"lite": true, "sides": 6, "merlons": 0, "windows": 1, "high": {10: 0.026, 11: 0.028, 12: 0.022, 13: 0.04, 17: 0.024, 18: 0.024}.get(g, 0.02), "roof": _style(g)})


## The gods' aegis: a round shield of lapis in a gold rim, a sun with eight rays on it.
static func _aegis(b: Dictionary, q: Dictionary, map: Callable, at: Vector2, r: float, z: float) -> void:
	var trim: Color = q.trim
	var line := []
	for k in 16:
		var a := TAU * k / 16.0
		line.append(at + Vector2(sin(a), cos(a)) * r)
	P.board(b, map, line, [[0.0, z, trim.darkened(0.2)], [r * 0.06, z + r * 0.16, trim.lightened(0.14)], [r * 0.2, z + r * 0.1, trim.darkened(0.05)], [r * 0.2, z + r * 0.1, q.plate], [r * 0.32, z + r * 0.13, q.plate], [r * 0.32, z + r * 0.13, (q.low as Color).darkened(0.1)], [r * 0.32, z + r * 0.22, q.low, 0.0]], at)
	star(b, map, at, r * 0.72, z + r * 0.18, trim, trim.lightened(0.2))
	P.stone(b, map, at, Vector3(r * 0.2, r * 0.2, z + r * 0.5), q.jewel, trim)


## A gate the frost has closed: a white rim, one great facet of ice, three shards over it.
static func _ice_gate(b: Dictionary, q: Dictionary, map: Callable) -> void:
	var white := GearFinish.gem(Color("eefaff"))
	var line := K.outline([Vector2(0, 0.062), Vector2(0.036, 0.044), Vector2(0.084, 0.05), Vector2(0.07, 0.004), Vector2(0.078, -0.026), Vector2(0.036, -0.036), Vector2(0, -0.066)])
	P.framed(b, map, line, 0.007, 0.007, q.trim, q.low, Vector2(0, 0.0), 0.3)
	for side in [-1.0, 1.0]:
		F.crystal(b, map.call(Vector3(side * 0.03, -0.012, 0.012)), Vector3(side * 0.5, 1.0, 0.24), 0.074, 0.013, q.plate, white)
		F.crystal(b, map.call(Vector3(side * 0.05, -0.02, 0.01)), Vector3(side * 0.95, 0.75, 0.1), 0.054, 0.01, q.plate, white)
	P.stone(b, map, Vector2(0, 0.004), Vector3(0.024, 0.036, 0.026), q.jewel, white, "kite")


## The roof every keep of the ladder is known by.
static func _style(g: int) -> String:
	return {12: "dome", 13: "spire", 15: "spire", 17: "pagoda", 18: "dome", 19: "spire", 14: "dome"}.get(g, "cone")


## The gorget: an iron collar, then a rampart with merlons, from ★100 on a second wall
## standing behind the shoulders, open where the wings grow.
static func _gorget(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var lining: Color = q.cape if g < 4 else GearFinish.satin(q.cape)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.13, 0.086, 0.08, -0.004), Vector4(0.112, 0.08, 0.074, -0.004), Vector4(0.112, 0.088, 0.082, -0.004), Vector4(0.104, 0.092, 0.085, -0.004), Vector4(0.104, 0.089, 0.082, -0.004), Vector4(0.084, 0.106, 0.094, -0.004), Vector4(0.07, 0.13, 0.11, -0.007)],
		[lining, lining.darkened(0.2), trim.lightened(0.1) if g >= 2 else plate.lightened(0.1), trim.darkened(0.1) if g >= 2 else plate, plate.lightened(0.1), plate, plate.darkened(0.15)], -180.0, 180.0, 14)
	if g < 4:
		return
	var high: float = K.step(g, [[4, 0.034], [7, 0.042], [9, 0.05], [13, 0.056]])
	F.rampart(b, Vector3(0, 0, -0.006), Basis.IDENTITY, Vector2(0.104, 0.094), Vector2(0.128 if g < 9 else 0.134, 0.114 if g < 9 else 0.12), 0.078, 0.078 + high, 34.0, 326.0, 12 if g < 9 else 15, plate, trim, q.cape if g < 9 else q.deep, Vector3(0.026 if g < 9 else 0.024, 0.014 + 0.0005 * g, 0.009) if g not in [15, 17] else Vector3.ZERO)
	if g < 11 or g == 14:
		return
	# The second wall.
	var tall: float = {11: 0.085, 12: 0.07, 13: 0.11, 15: 0.08, 17: 0.075, 18: 0.085, 19: 0.1}[g]
	for side in [-1.0, 1.0]:
		var from := 62.0 if side > 0.0 else -152.0
		F.rampart(b, Vector3(0, 0, -0.01), Basis.IDENTITY, Vector2(0.14, 0.124), Vector2(0.186, 0.168), 0.084, 0.084 + tall, from, from + 90.0, 5, q.low if g != 12 else plate, trim, q.deep, Vector3(0.036, 0.022, 0.011) if g not in [13, 15, 17] else Vector3.ZERO)
		for k in 5:
			var a := deg_to_rad(from + 18.0 * (k + 0.5))
			var out := Basis(Vector3.UP, a)
			var top := Vector3(sin(a) * 0.186, 0.084 + tall, cos(a) * 0.168 - 0.01)
			match g:
				13:
					# Pointed gables, each with its lit lancet.
					P.tress(b, top - Vector3(0, 0.012, 0), (Vector3.UP + out.z * 0.3).normalized(), out.z, 0.06, 0.052, q.plate, (q.plate as Color).lightened(0.1), 0.0, 0.0, {"rows": 2, "rim": trim, "edge": 0.26, "start": 1.0, "belly": 0.0, "taper": 1.0})
				15:
					F.crystal(b, top - Vector3(0, 0.02, 0), Vector3.UP + out.z * 0.35, 0.1 if k % 2 == 0 else 0.07, 0.016, q.plate, (q.trim as Color))
				17:
					# A roofed wall: jade tiles with turned-up ends.
					P.tress(b, top - Vector3(0, 0.004, 0) - out.x * 0.0, (out.z * 0.9 + Vector3.UP * 0.35).normalized(), (Vector3.UP - out.z * 0.3).normalized(), 0.036, 0.062, q.roof, trim, 0.0, 0.5, {"rows": 2, "start": 0.9, "taper": 0.3})
		if g in [12, 18, 19]:
			for k in 2:
				var a := deg_to_rad(from + 27.0 + 36.0 * k)
				var ground := P.on(Vector3(sin(a) * 0.168, 0.084 + tall * 0.42, cos(a) * 0.15 - 0.01), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.5))
				P.stone(b, ground, Vector2.ZERO, Vector3(0.012, 0.018, 0.012), q.jewel, trim, "drop")


## The banners: one over the back at first, then a pair of long ones left and right of the
## wing roots and a shorter pair over the shoulder blades, each with its own foot.
static func _banners(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	if g < 2:
		return
	var cape: Color = q.cape
	var trim: Color = q.trim
	var lie := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.05)
	var at := Vector3(0, 0.088, -0.146)
	var ramp := [cape.darkened(0.08), cape, cape.darkened(0.16)]
	if g < 9:
		var long: float = 0.24 + 0.026 * (g - 2)
		P.cloth(b, at, lie, minf(long, 0.37), 0.22, 0.3 + 0.012 * g, ramp, trim if g >= 3 else cape.darkened(0.35), {"folds": 2.0, "back": 0.085, "band": 0.012, "line": g >= 7, "wrap": 0.2, "deep": 0.01, "cut": "round" if g < 5 else "shield", "cols": 10, "rows": 4})
		if g >= 4:
			F.mark(b, at + lie * Vector3(0, -0.16, 0.034), lie * Basis(Vector3.RIGHT, -0.14), 0.042, trim)
		return
	var cutting: String = {10: "petal", 11: "swallow", 12: "point", 13: "point", 14: "round", 15: "points", 17: "wave", 18: "petal", 19: "swallow"}.get(g, "swallow")
	var long: float = K.step(g, [[9, 0.4], [10, 0.42], [12, 0.44], [13, 0.475], [14, 0.45], [15, 0.46], [18, 0.48]])
	var second: Color = {10: q.coat, 11: q.coat, 12: q.coat, 14: q.coat, 17: q.coat, 19: q.coat}.get(g, q.deep)
	var frost := ramp
	if g == 15:
		frost = [cape.darkened(0.2), cape, GearFinish.brocade(Color("d6f0ff"))]
	elif g == 17:
		frost = [cape.darkened(0.1), cape, GearFinish.brocade(Color("9fe6d0"))]
	for side in [-1.0, 1.0]:
		var hang := lie * Basis(Vector3.BACK, side * 0.05)
		# The outer pair first: wider set, in the second cloth.
		P.cloth(b, Vector3(-side * 0.128, 0.1, -0.106), lie * Basis(Vector3.UP, side * 0.42) * Basis(Vector3.BACK, side * 0.2), long * 0.8, 0.085, 0.145 + 0.004 * (g - 9), [second.darkened(0.1), second, second.darkened(0.12)], trim, {"folds": 1.0, "back": 0.1, "band": 0.012, "line": false, "deep": 0.008, "cut": cutting, "points": 1.0, "cols": 4 if cutting != "points" else 6, "rows": 2})
		P.cloth(b, at + Vector3(-side * 0.066, 0, -0.004), hang, long, 0.112, 0.19 + 0.006 * (g - 9), frost, trim, {"folds": 2.0, "back": 0.1, "band": 0.014, "line": g >= 11, "deep": 0.009, "cut": cutting, "points": 2.0 if cutting in ["petal", "points", "wave"] else 1.0, "cols": 6 if cutting in ["swallow", "point", "round", "shield"] else 8, "rows": 3, "lining": q.deep})
		if g >= 10:
			var spot := at + Vector3(-side * 0.066, 0, -0.004) + hang * Vector3(0, -long * 0.62, 0.062)
			F.mark(b, spot, hang * Basis(Vector3.RIGHT, -0.32), 0.036, trim.lightened(0.05))
	# What they hang from: a gold rail across the back with stones.
	for side in [-1.0, 1.0]:
		K.boss(b, Vector3(side * 0.112, 0.098, -0.126), Basis(Vector3.UP, PI - side * 0.4), 0.026, 0.016, trim, 8)
	if g == 17:
		# Scarves of wind on either side of the cliff.
		for side in [-1.0, 1.0]:
			P.sash(b, Tailor.curve([Vector3(side * 0.13, 0.1, -0.13), Vector3(side * 0.27, 0.05, -0.2), Vector3(side * 0.35, -0.1, -0.2), Vector3(side * 0.33, -0.24, -0.25), Vector3(side * 0.43, -0.33, -0.23)], 2), [0.04, 0.086, 0.076, 0.06, 0.004], Vector3(side * 0.5, 0.3, 1).normalized(), [Color("f4fbff"), Color("9ad4f6"), Color("e8f8ff")], trim, 0.14)


# --- The shoulders ---------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var lean := Basis(Vector3.RIGHT, -0.36)
	var out := lean * Basis(Vector3.UP, side * PI * 0.5)
	var size: float = K.step(g, [[0, 0.88], [2, 0.98], [4, 1.06], [7, 1.12], [9, 1.16], [10, 1.2], [15, 1.24], [19, 1.28]])
	var at := Vector3(side * 0.014, -0.002, 0.0)
	var spot := func(x: float, y: float, z: float) -> Vector3: return at + lean * Vector3(side * x, y, z) * size
	# Square-cut courses down the arm, then the broad cap.
	var count: int = K.step(g, [[0, 0], [2, 1], [4, 2], [11, 3], [14, 1], [15, 3]])
	if g == 14:
		# White strips tipped with gold, as the old gods wore them.
		for k in 7:
			var a := deg_to_rad(-78.0 + 26.0 * k)
			var turn := out * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.16)
			_strip(b, q, P.on(spot.call(0.0, -0.05, 0.0) + turn * Vector3(0, 0, 0.09) * size, turn), 0.021 * size, 0.085 * size)
	for k in range(count - 1, -1, -1):
		var tone: Color = (plate if k % 2 == 1 or g < 9 else (q.low as Color)).darkened(0.04 * k)
		var r := Vector3(0.092 - 0.006 * k, 0.082, 0.092 - 0.006 * k) * size
		P.lame(b, spot.call(0.0, -0.018 - 0.03 * k, 0.0), out, r, 120.0, 34.0, -16.0, [tone.darkened(0.3), tone, tone.lightened(0.06)], trim if g >= 4 else plate.lightened(0.15), {"flare": 0.16, "band": 0.2, "n": 9, "rows": 1, "cut": "banner" if g in [11, 14] else ("point" if g == 15 else ""), "points": 5.0, "drop": 6.0 if g in [11, 14, 15] else 0.0})
	P.lame(b, spot.call(0.004, 0.0, 0.0), out, Vector3(0.102, 0.084, 0.102) * size, 156.0, 89.0, 6.0, [plate.lightened(0.14), plate.lightened(0.05), plate.darkened(0.1)], trim if g >= 2 else plate.darkened(0.25), {"flare": 0.14, "lift": 0.12 if g >= 9 else 0.0, "band": 0.17, "line": g >= 12, "n": 12, "rows": 3})
	if g < 2:
		K.boss(b, spot.call(0.066, 0.056, 0.022), lean * Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.7), 0.017, 0.012, trim)
		return
	# The tower on it, upright whatever the arm does.
	var up := lean * Basis(Vector3.BACK, -side * 0.16)
	var seat: Vector3 = spot.call(0.05, 0.056, -0.004)
	if g < 4:
		F.battlement(b, spot.call(0.03, 0.07, 0.0), up, Vector2(0.036, 0.036), 5, Vector3(0.026, 0.02, 0.013), plate.lightened(0.12))
		return
	# A small ward shield on the front of the cap.
	if g >= 7 and g not in [14, 15, 19]:
		var facing := lean * Basis(Vector3.UP, side * 0.62) * Basis(Vector3.RIGHT, -0.24)
		var ground := P.on(spot.call(0.004, 0.0, 0.0) + facing * Vector3(0, 0.01, 0.104) * size, facing, 0.1)
		var line := P.sized(K.outline([Vector2(0, 0.034), Vector2(0.03, 0.034), Vector2(0.032, 0.0), Vector2(0.02, -0.024), Vector2(0, -0.038)]), size)
		P.framed(b, ground, line, 0.006, 0.008, trim, q.cape if g < 9 else q.low, Vector2.ZERO, 0.3)
		P.stone(b, ground, Vector2(0, 0.0), Vector3(0.0105, 0.013, 0.014), q.jewel, trim, "square" if g < 14 else "drop")
	var r: float = K.step(g, [[4, 0.04], [7, 0.044], [9, 0.05], [10, 0.056], [12, 0.054], [13, 0.05], [15, 0.05], [17, 0.054], [19, 0.054]]) * size
	var h: float = K.step(g, [[4, 0.04], [7, 0.056], [9, 0.066], [10, 0.07], [11, 0.08], [12, 0.066], [13, 0.08], [17, 0.064], [18, 0.068], [19, 0.07]]) * size
	match g:
		4, 5, 6:
			F.tower(b, seat, up, r, h, q, {"merlons": 6, "windows": 0})
		7, 8:
			F.tower(b, seat, up, r, h, q, {"merlons": 6, "windows": 3})
		9:
			F.tower(b, seat, up, r, h, q, {"merlons": 6, "windows": 3, "high": 0.066 * size, "roof_color": q.roof})
		10:
			F.tower(b, seat, up, r * 1.06, h, q, {"high": 0.1 * size})
		11:
			# A keep and its own watchtower beside it.
			F.tower(b, seat, up, r, h, q, {"high": 0.105 * size, "flag": q.cape, "side": side})
			F.tower(b, spot.call(0.108, 0.02, -0.03), up, r * 0.62, h * 0.8, q, {"lite": true, "high": 0.07 * size, "merlons": 0, "windows": 1})
		12:
			F.tower(b, seat, up, r, h, q, {"high": 0.082 * size, "roof": "dome"})
			for k in 2:
				F.tower(b, spot.call(0.112, 0.014, -0.05 + 0.1 * k), up, r * 0.56, h * 0.66, q, {"high": 0.05 * size, "lite": true, "roof": "dome", "merlons": 0, "windows": 0, "sides": 7})
		13:
			F.tower(b, seat, up, r, h, q, {"high": 0.17 * size, "roof": "spire", "merlons": 0})
			for k in 3:
				var a := deg_to_rad(-70.0 + 70.0 * k)
				var root: Vector3 = spot.call(0.052 + 0.07 * cos(a), 0.03, -0.004 + 0.07 * sin(a))
				F.tower(b, root, up, r * 0.34, h * 0.86, q, {"high": 0.085 * size, "lite": true, "roof": "spire", "merlons": 0, "windows": 0, "sides": 5})
		14:
			# The gods' aegis on the shoulder, laurel rising behind it.
			var turn := lean * Basis(Vector3.UP, side * 0.98) * Basis(Vector3.RIGHT, -0.42)
			_aegis(b, q, P.on(spot.call(0.0, 0.0, 0.0) + turn * Vector3(0, 0.034, 0.104) * size, turn, 0.2), Vector2.ZERO, 0.084 * size, 0.0)
			for k in 5:
				var a := deg_to_rad(96.0 - 27.0 * k)
				P.tress(b, spot.call(0.062, 0.06 - 0.008 * k, -0.034), lean * Vector3(side * cos(a), sin(a), -0.34).normalized(), lean * Vector3(side * 0.3, 0.15, 1).normalized(), [0.13, 0.15, 0.15, 0.13, 0.1][k] * size, 0.052 * size, trim.darkened(0.08), trim.lightened(0.14), -0.14 * side, 0.0, {"rows": 3})
		15:
			_glacier(b, q, spot, lean, side, size)
		17:
			F.tower(b, seat, up, r * 0.94, h, q, {"merlons": 0, "high": 0.098 * size, "roof": "pagoda"})
			for k in 2:
				var turn := lean * Basis(Vector3.UP, side * (0.62 + 1.5 * k)) * Basis(Vector3.RIGHT, -0.3)
				F.cloud(b, P.on(spot.call(0.012, 0.004, 0.0) + turn * Vector3(0, 0.014, 0.112) * size, turn, 0.2), 0.062 * size, Color("eef6fc"), Color("a9d6ee"), side * (1.0 if k == 0 else -1.0))
		18:
			_colonnade(b, q, seat, up, r, h, side)
			for k in 3:
				var a := deg_to_rad(34.0 - 30.0 * k)
				P.tress(b, spot.call(0.09, 0.034 - 0.02 * k, -0.05), lean * Vector3(side * cos(a), sin(a), -0.36).normalized(), lean * Vector3(side * 0.2, 0.15, 1).normalized(), (0.15 - 0.02 * k) * size, 0.062 * size, q.plate, q.plate, -0.16 * side, 0.0, {"rim": trim, "edge": 0.2, "rows": 3})
		19:
			_wards(b, q, spot, lean, up, side, size)


## A strip of white cloth hanging from the origin of [param map], a gold plate at its foot.
static func _strip(b: Dictionary, q: Dictionary, map: Callable, w: float, long: float) -> void:
	var trim: Color = q.trim
	P.framed(b, map, [Vector2(0, 0), Vector2(w, 0), Vector2(w, -long), Vector2(0, -long - w * 0.5), Vector2(-w, -long), Vector2(-w, 0)], w * 0.26, w * 0.16, trim, q.coat, Vector2(0, -long * 0.5), 0.2)
	P.framed(b, map, [Vector2(0, -long + w * 1.3), Vector2(w * 0.9, -long + w * 0.7), Vector2(w, -long), Vector2(0, -long - w * 0.6), Vector2(-w, -long), Vector2(-w * 0.9, -long + w * 0.7)], w * 0.2, w * 0.34, trim, trim.lightened(0.1), Vector2(0, -long + w * 0.2))


## A ring of pillars round a lit lantern, a dome on it.
static func _colonnade(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, r: float, h: float, _side: float) -> void:
	var plate: Color = q.plate
	var trim: Color = q.trim
	Tailor.turn(b, at, basis, [Vector2(r * 0.9, h * 0.2), Vector2(r * 1.16, h * 0.18), Vector2(r * 1.2, h * 0.06), Vector2(r * 1.1, 0.0)], [plate, trim.lightened(0.14), trim, trim.darkened(0.15)], 10)
	Tailor.turn(b, at, basis, [Vector2(r * 0.66, h * 0.95), Vector2(r * 0.66, h * 0.2)], [(q.gem as Color).lightened(0.3), q.gem], 8, true)
	for k in 6:
		var a := TAU * k / 6.0
		F.block(b, at + basis * Vector3(sin(a) * r * 0.92, h * 0.18, cos(a) * r * 0.92), basis * Basis(Vector3.UP, a), Vector3(r * 0.3, h * 0.76, r * 0.3), plate.lightened(0.06), 0.86)
	Tailor.turn(b, at + basis * Vector3(0, h * 0.92, 0), basis, [Vector2(r * 0.8, h * 0.18), Vector2(r * 1.2, h * 0.16), Vector2(r * 1.24, h * 0.05), Vector2(r * 1.04, 0.0)], [plate, trim.lightened(0.14), trim, trim.darkened(0.2)], 10)
	F.roof(b, at + basis * Vector3(0, h * 1.1, 0), basis, r * 0.96, h * 0.86, q.roof, trim, "dome", 10)


## Ice grown over the shoulder: one great crystal, its brood round it, frost at the foot.
static func _glacier(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float) -> void:
	var white := GearFinish.gem(Color("eefaff"))
	for c in [[0.052, 0.05, -0.012, 0.16, 1.0, -0.12, 0.23, 0.044], [0.086, 0.036, -0.03, 0.62, 1.0, -0.3, 0.175, 0.034], [0.03, 0.06, -0.04, -0.06, 1.0, -0.4, 0.15, 0.03], [0.1, 0.016, 0.012, 1.0, 0.7, 0.1, 0.13, 0.028], [0.07, 0.05, 0.034, 0.4, 1.0, 0.35, 0.11, 0.026], [0.1, -0.004, -0.044, 1.0, 0.25, -0.35, 0.12, 0.026]]:
		F.crystal(b, spot.call(c[0], c[1], c[2]), lean * Vector3(side * float(c[3]), c[4], c[5]), float(c[6]) * size, float(c[7]) * size, q.low if c[6] > 0.12 else q.plate, white)
	for k in 5:
		var a := deg_to_rad(-80.0 + 40.0 * k)
		P.tress(b, spot.call(0.004, 0.012, 0.0) + lean * Basis(Vector3.UP, side * PI * 0.5) * Vector3(sin(a) * 0.112, 0.006, cos(a) * 0.112) * size, lean * Vector3(side * cos(a) * 0.35, -1.0, -sin(a) * 0.35 * side).normalized(), lean * Basis(Vector3.UP, side * PI * 0.5) * Vector3(sin(a), 0.2, cos(a)).normalized(), 0.066 * size, 0.034 * size, white, white, 0.0, 0.1, {"rows": 2, "taper": 1.2})


## The Guardian's shoulders: a broad azure wing of plates and two of the four ward shields
## standing on them, one looking forward, one back.
static func _wards(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, up: Basis, side: float, size: float) -> void:
	var trim: Color = q.trim
	for k in 4:
		var a := deg_to_rad(62.0 - 27.0 * k)
		P.tress(b, spot.call(0.05 + 0.016 * k, 0.05 - 0.016 * k, -0.05), lean * Vector3(side * cos(a), sin(a), -0.34).normalized(), lean * Vector3(side * 0.22, 0.15, 1).normalized(), [0.23, 0.25, 0.21, 0.16][k] * size, 0.078 * size, q.low if k % 2 == 0 else q.plate, (q.low as Color).lightened(0.2) if k % 2 == 0 else q.plate, -0.16 * side, -0.08, {"rim": trim, "edge": 0.2, "rows": 3, "taper": 0.8, "crease": 0.2})
	F.tower(b, spot.call(0.05, 0.056, -0.004), up, 0.044 * size, 0.056 * size, q, {"merlons": 0, "high": 0.13 * size, "roof": "spire", "roof_color": q.trim, "windows": 3})
	for face in [1.0, -1.0]:
		var turn := lean * Basis(Vector3.UP, side * (0.62 if face > 0.0 else 2.6)) * Basis(Vector3.RIGHT, -0.2)
		ward(b, P.on(spot.call(0.012, 0.004, 0.0) + turn * Vector3(0, 0.026, 0.118) * size, turn, 0.14), 0.06 * size, q)


## A ward shield of the four quarters: a star of light in azure under a gold rim, both its
## faces, [param s] half its height.
static func ward(b: Dictionary, map: Callable, s: float, q: Dictionary, back := false) -> void:
	var trim: Color = q.trim
	var line := P.sized(K.outline([Vector2(0, 1.1), Vector2(0.4, 0.78), Vector2(0.84, 0.9), Vector2(0.8, 0.0), Vector2(0.5, -0.66), Vector2(0, -1.16)]), s)
	P.board(b, map, line, [[0.0, 0.0, trim.darkened(0.15)], [s * 0.08, s * 0.14, trim.lightened(0.15)], [s * 0.22, s * 0.08, trim], [s * 0.22, s * 0.08, (q.deep as Color).lightened(0.05)], [s * 0.22, s * 0.24, q.low, 0.0]])
	if back:
		P.board(b, func(v: Vector3) -> Vector3: return map.call(Vector3(-v.x, v.y, -v.z)), line, [[0.0, 0.0, trim], [0.0, s * 0.1, trim.darkened(0.2), 0.0]])
	star(b, map, Vector2(0, 0.02 * s), s * 0.6, s * 0.2, trim, q.gem)


## The star of the four quarters: four long rays, four short, a lit heart.
static func star(b: Dictionary, map: Callable, at: Vector2, s: float, z: float, color: Color, light: Color) -> void:
	for layer in 2:
		var line := []
		for k in 16:
			var a := TAU * k / 16.0
			var r: float = [1.0, 0.22, 0.52, 0.22][k % 4]
			line.append(at + Vector2(sin(a), cos(a)) * r * s * (1.0 if layer == 0 else 0.5))
		if layer == 0:
			P.board(b, map, line, [[0.0, z, color.darkened(0.12)], [0.0, z + s * 0.2, color.lightened(0.25), 0.0]], at)
		else:
			P.board(b, map, line, [[0.0, z + s * 0.16, light], [0.0, z + s * 0.24, light.lightened(0.6), 0.0]], at, true)


# --- The belt --------------------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var cape: Color = q.cape
	var coat: Color = q.coat if g >= 4 else cape.darkened(0.1)
	var r0 := Vector2(0.134, 0.109)
	var tail: float = K.step(g, [[0, 0.1], [2, 0.13], [4, 0.17], [7, 0.19], [9, 0.21], [11, 0.24], [13, 0.31], [14, 0.29], [15, 0.26], [18, 0.31], [19, 0.31]])
	var wide: float = K.step(g, [[0, 0.176], [4, 0.2], [9, 0.216], [11, 0.23], [13, 0.27], [14, 0.22], [15, 0.25], [18, 0.28], [19, 0.28]])
	P.skirt(b, 32.0, 328.0, 0.084, tail, r0, Vector2(wide, wide * 0.9), [coat.darkened(0.2), coat, coat.lightened(0.04)], trim if g >= 2 else coat.darkened(0.35), {"folds": 9.0 if g != 14 else 16.0, "deep": 0.009, "band": 0.011, "cut": "points" if g == 15 else ("wave" if g == 17 else "round"), "points": 8.0, "cols": 18 if g != 14 else 32, "behind": 0.1 if g < 11 else 0.0, "train": K.step(g, [[0, 0.02], [4, 0.04], [11, 0.075], [14, 0.11], [15, 0.08]]), "rows": 3})
	_hips(b, q)
	# The banner in front between two narrow ones.
	var hang := Basis(Vector3.RIGHT, -0.06)
	var bib: float = K.step(g, [[0, 0.1], [2, 0.13], [4, 0.18], [9, 0.215], [13, 0.23]])
	var foot: String = {11: "swallow", 12: "point", 14: "round", 15: "points", 17: "wave", 18: "petal", 19: "swallow"}.get(g, "shield")
	if g >= 9:
		for side in [-1.0, 1.0]:
			P.cloth(b, Vector3(side * 0.078, 0.078, 0.102), Basis(Vector3.UP, side * 0.56) * hang, bib * 0.86, 0.058, 0.076, [coat, coat.lightened(0.05)], trim, {"folds": 1.0, "deep": 0.003, "back": 0.034, "band": 0.009, "line": false, "cut": "point", "points": 1.0, "cols": 4, "rows": 2})
	P.cloth(b, Vector3(0, 0.08, 0.126), hang, bib, 0.09 if g < 9 else 0.104, 0.1 if g < 9 else 0.124, [cape.darkened(0.06), cape, cape.darkened(0.12)], trim if g >= 2 else cape.darkened(0.35), {"folds": 1.0, "deep": 0.003, "back": 0.036, "band": 0.008 if g < 4 else 0.011, "line": g >= 10, "cut": foot, "points": 1.0 if foot in ["point", "swallow", "shield"] else 2.0, "cols": 4 if foot != "points" else 6, "rows": 3})
	if g >= 4:
		var spot := Vector3(0, 0.08 - bib * 0.55, 0.143 + bib * 0.03)
		if g < 19:
			F.mark(b, spot, hang * Basis(Vector3.RIGHT, -0.18), 0.027 if g < 9 else 0.032, trim.lightened(0.05), q.gem if g >= 10 else null)
		else:
			star(b, P.on(spot, hang * Basis(Vector3.RIGHT, -0.18)), Vector2.ZERO, 0.044, 0.004, trim, q.gem)
	# The war belt and its gate of a buckle.
	var strap := LEATHER.darkened(0.3) if g < 9 else GearFinish.tag(q.dark, GearFinish.CLOTH)
	var tall: float = K.step(g, [[0, 0.0], [4, 0.006], [9, 0.012]])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.112 + tall * 0.4, 0.14, 0.115, -0.008), Vector4(0.106 + tall * 0.4, 0.152, 0.127, -0.008), Vector4(0.1 + tall * 0.3, 0.149, 0.124, -0.008), Vector4(0.1 + tall * 0.3, 0.149, 0.124, -0.008), Vector4(0.072 - tall * 0.5, 0.151, 0.126, -0.008), Vector4(0.072 - tall * 0.5, 0.151, 0.126, -0.008), Vector4(0.066 - tall * 0.6, 0.156, 0.131, -0.008), Vector4(0.058 - tall * 0.6, 0.148, 0.123, -0.008)],
		[trim, trim.lightened(0.12), trim.darkened(0.1), strap.lightened(0.06), strap.darkened(0.1), trim.darkened(0.05), trim.lightened(0.1), trim.darkened(0.2)] if g >= 4 else [strap.darkened(0.1), strap.lightened(0.14), strap, strap, strap, strap, strap.lightened(0.1), strap.darkened(0.25)], -180.0, 180.0, 16)
	var plaque := K.outline([Vector2(0, 0.036), Vector2(0.034, 0.036), Vector2(0.046, 0.022), Vector2(0.046, -0.022), Vector2(0.034, -0.036), Vector2(0, -0.036)])
	var ground := P.on(Vector3(0, 0.086, 0.119), Basis.IDENTITY)
	P.framed(b, ground, P.sized(plaque, 0.76 if g < 4 else 1.0 + 0.012 * g), 0.008, 0.01, trim if g >= 2 else plate, strap if g < 4 else (q.low if g >= 9 else plate), Vector2.ZERO, 0.3)
	if g >= 9:
		P.stone(b, ground, Vector2.ZERO, Vector3(0.021, 0.021, 0.022), q.jewel, trim, "square")
		for deg in [46.0, 78.0]:
			for side in [-1.0, 1.0]:
				var a: float = deg_to_rad(deg) * side
				P.stone(b, P.on(Vector3(sin(a) * 0.152, 0.086, cos(a) * 0.127 - 0.008), Basis(Vector3.UP, a)), Vector2.ZERO, Vector3(0.011, 0.011, 0.011), q.jewel, trim, "square")
	elif g >= 4:
		F.mark(b, Vector3(0, 0.086, 0.13), Basis.IDENTITY, 0.021, trim.lightened(0.1), q.gem)


## Over the hips every keep is walled its own way: scalloped courses, lamellar, great
## shields, gothic lancets, the gods' strips, shards of ice, tiled eaves, petals of pearl,
## the Guardian's wards.
static func _hips(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var low: Color = q.low
	var courses: int = K.step(g, [[0, 0], [2, 1], [4, 2], [9, 3], [11, 0], [12, 1], [13, 0]])
	var notch := func(d: float) -> float: return 0.014 if int(floorf((absf(d) - 26.0) / 9.5)) % 2 == 0 else 0.0
	for k in range(courses - 1, -1, -1):
		var tone: Color = plate if k % 2 == 0 or g < 9 else low
		_course(b, 0.074 - 0.042 * k, 0.142 + 0.017 * k, 0.038, tone, trim, notch if g >= 7 else Callable(), 14 if g >= 7 else 7)
	match g:
		11:
			for side in [-1.0, 1.0]:
				F.lamellar(b, [Vector4(-0.02, 0.182, 0.158, -0.008), Vector4(0.028, 0.164, 0.14, -0.008), Vector4(0.074, 0.146, 0.122, -0.008)], 9, 0.056, plate, low.lightened(0.05), 26.0 * side, 156.0 * side)
		12:
			_tassets(b, [54.0, 92.0, 130.0], 0.05, 0.166, 0.36, func(map: Callable, _k: int) -> void:
				P.framed(b, map, P.sized(K.outline([Vector2(0, 0.034), Vector2(0.03, 0.026), Vector2(0.052, 0.036), Vector2(0.054, -0.03), Vector2(0.032, -0.074), Vector2(0, -0.1)]), 1.12), 0.008, 0.01, trim, plate, Vector2(0, -0.02), 0.4)
				P.stone(b, map, Vector2(0, -0.022), Vector3(0.015, 0.018, 0.02), q.jewel, trim, "drop"))
		13:
			for row in 2:
				_tassets(b, [46.0, 74.0, 102.0, 130.0] if row == 0 else [60.0, 88.0, 116.0], 0.07 - 0.014 * row, 0.14 + 0.02 * row, 0.3 + 0.08 * row, func(map: Callable, _k: int) -> void:
					var s := 1.0 if row == 0 else 0.92
					P.framed(b, map, P.sized(K.outline([Vector2(0, 0.01), Vector2(0.036, 0.01), Vector2(0.036, -0.086), Vector2(0.024, -0.12), Vector2(0, -0.156)]), s), 0.0075, 0.008, trim, low if row == 0 else plate, Vector2(0, -0.05), 0.3)
					if row == 1:
						P.board(b, map, K.outline([Vector2(0, -0.022), Vector2(0.01, -0.04), Vector2(0.01, -0.092), Vector2(0, -0.112)]), [[0.0, 0.014, q.gem], [0.004, 0.017, (q.gem as Color).lightened(0.4), 0.0]], Vector2(0, -0.066), true))
		14:
			_tassets(b, [33.0, 51.0, 69.0, 87.0, 105.0, 123.0, 141.0], 0.076, 0.146, 0.36, func(map: Callable, _k: int) -> void:
				_strip(b, q, map, 0.0225, 0.13))
			_course(b, 0.082, 0.146, 0.034, low, trim, Callable(), 8)
		15:
			var white := GearFinish.gem(Color("eefaff"))
			for row in 2:
				_tassets(b, [44.0, 76.0, 108.0, 140.0] if row == 1 else [60.0, 92.0, 124.0], 0.064 - 0.01 * row, 0.146 + 0.016 * row, 0.34 + 0.12 * row, func(map: Callable, k: int) -> void:
					var s := (1.1 if row == 1 else 0.94) * (1.0 if k % 2 == 0 else 0.84)
					P.framed(b, map, P.sized(K.outline([Vector2(0, 0.02), Vector2(0.032, 0.006), Vector2(0.044, -0.05), Vector2(0.02, -0.108), Vector2(0, -0.15)]), s), 0.0065, 0.008, white, low if row == 1 else plate, Vector2(0.008, -0.05) * s, 0.9))
		17:
			# Two tiled roofs, their corners turned up.
			var corner := func(d: float) -> float: return -0.02 * pow(absf(sin(deg_to_rad(absf(d) - 26.0) * 1.385 * 2.0 + PI * 0.5)), 4.0)
			for k in [1, 0]:
				for side in [-1.0, 1.0]:
					var y: float = 0.076 - 0.058 * k
					var r: float = 0.138 + 0.022 * k
					K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, r, r * 0.84, -0.008), Vector4(y - 0.026, r + 0.012, r * 0.84 + 0.012, -0.008), Vector4(y - 0.044, r + 0.04, r * 0.84 + 0.04, -0.008), Vector4(y - 0.044, r + 0.04, r * 0.84 + 0.04, -0.008), Vector4(y - 0.05, r + 0.05, r * 0.84 + 0.05, -0.008), Vector4(y - 0.058, r + 0.042, r * 0.84 + 0.042, -0.008), Vector4(y - 0.054, r + 0.01, r * 0.84 + 0.01, -0.008)],
						[low.darkened(0.2), low.lightened(0.06), low, trim, trim.lightened(0.16), trim.darkened(0.2), (q.deep as Color)], 26.0 * side if side > 0.0 else -156.0, 156.0 if side > 0.0 else -26.0, 18, [], corner)
			for side in [-1.0, 1.0]:
				var turn := Basis(Vector3.UP, side * 1.02)
				F.cloud(b, P.on(Vector3(side * 0.194, -0.052, 0.09), turn, 0.2), 0.07, Color("eef6fc"), Color("a9d6ee"), side)
		18:
			for row in 2:
				_tassets(b, [44.0, 78.0, 112.0, 144.0] if row == 1 else [61.0, 95.0, 128.0], 0.07 - 0.02 * row, 0.144 + 0.018 * row, 0.4 + 0.1 * row, func(map: Callable, _k: int) -> void:
					P.framed(b, map, P.sized(K.outline([Vector2(0, 0.02), Vector2(0.034, 0.01), Vector2(0.05, -0.04), Vector2(0.034, -0.086), Vector2(0, -0.118)]), 1.0 + 0.08 * row), 0.0065, 0.008, trim, plate if row == 1 else low, Vector2(0, -0.04), 0.4)
					if row == 1:
						P.stone(b, map, Vector2(0, -0.076), Vector3(0.009, 0.012, 0.016), q.gem, trim, "drop"))
		19:
			_tassets(b, [40.0, 90.0, 138.0], 0.07, 0.144, 0.3, func(map: Callable, _k: int) -> void:
				P.framed(b, map, K.outline([Vector2(0, 0.012), Vector2(0.044, 0.01), Vector2(0.05, -0.08), Vector2(0.03, -0.098), Vector2(0, -0.15)]), 0.008, 0.008, trim, low, Vector2(0, -0.04), 0.4))
			_tassets(b, [65.0, 114.0], 0.012, 0.184, 0.34, func(map: Callable, _k: int) -> void:
				ward(b, map, 0.08, q))


## One course of plate over either hip.
static func _course(b: Dictionary, y: float, r: float, high: float, tone: Color, trim: Color, hem: Callable, n: int) -> void:
	for side in [-1.0, 1.0]:
		var e := high
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, r, r * 0.84, -0.008), Vector4(y - e, r + 0.02, r * 0.84 + 0.02, -0.008), Vector4(y - e, r + 0.023, r * 0.84 + 0.023, -0.008), Vector4(y - e - 0.008, r + 0.027, r * 0.84 + 0.027, -0.008), Vector4(y - e - 0.014, r + 0.023, r * 0.84 + 0.023, -0.008)],
			[tone.darkened(0.3), tone.lightened(0.06), trim, trim.lightened(0.14), trim.darkened(0.16)], 26.0 if side > 0.0 else -156.0, 156.0 if side > 0.0 else -26.0, n, [], hem)


## Calls [param draw_one] with the ground map of every plate hung from the belt at the
## angles [param degs] on both hips, tipped [param tip] radians out at the foot.
static func _tassets(_b: Dictionary, degs: Array, y: float, r: float, tip: float, draw_one: Callable) -> void:
	for k in degs.size():
		for side in [-1.0, 1.0]:
			var a: float = deg_to_rad(degs[k]) * side
			draw_one.call(P.on(Vector3(sin(a) * r, y, cos(a) * r * 0.84 - 0.008), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -tip), 0.09), k)


# --- The head --------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-5.0))
	var at := Vector3(0, 0.216 if g < 2 else 0.208, 0.0 if g < 2 else -0.014)
	var brow := at + tilt * Vector3(0, 0, 0.19)
	var ring := func(deg: float, y: float, w := 0.196) -> Vector3: return at + tilt * Vector3(sin(deg_to_rad(deg)) * w, y, cos(deg_to_rad(deg)) * (w - 0.006))
	if g < 2:
		# The guard's iron band over a leather one, riveted.
		K.shell(b, at, tilt, [Vector4(0.024, 0.19, 0.185, 0), Vector4(0.012, 0.2, 0.195, 0), Vector4(-0.014, 0.201, 0.196, 0), Vector4(-0.024, 0.194, 0.189, 0)], [plate.lightened(0.14), plate.lightened(0.04), plate.darkened(0.06), plate.darkened(0.25)], -180.0, 180.0, 22)
		for k in 8:
			var deg := -157.5 + 45.0 * k
			K.boss(b, ring.call(deg, 0.0, 0.2), tilt * Basis(Vector3.UP, deg_to_rad(deg)), 0.009, 0.008, trim, 6)
		if g == 1:
			P.framed(b, P.on(brow + tilt * Vector3(0, 0.004, 0.006), tilt, 0.19), K.outline([Vector2(0, 0.034), Vector2(0.034, 0.034), Vector2(0.034, -0.012), Vector2(0, -0.034)]), 0.007, 0.006, trim, q.cape)
		return
	# The wall round the brow.
	var tall: float = K.step(g, [[2, 0.012], [4, 0.018], [7, 0.024], [9, 0.026], [10, 0.028], [14, 0.014], [15, 0.022]])
	var high := func(_deg: float) -> float: return tall
	var low := func(deg: float) -> float: return -0.014 - 0.008 * pow(maxf(0.0, cos(deg_to_rad(deg))), 16.0)
	P.circlet(b, at, tilt, Vector2(0.191, 0.185), low, high, trim, plate if g < 9 or g in [12, 14, 15, 18] else q.low, 0.0065, 22 if g < 14 or g > 15 else 26, 0.04)
	if g < 4:
		F.mark(b, brow + tilt * Vector3(0, 0.022, 0.006), tilt, 0.026, trim)
		return
	if g not in [14, 15, 17]:
		F.battlement(b, at + tilt * Vector3(0, tall - 0.001, 0), tilt, Vector2(0.196, 0.19), 14, Vector3(0.05, 0.02 + 0.0012 * g, 0.012), plate.lightened(0.06), -180.0, 180.0, 3.0)
	# Stones along it.
	if g >= 9:
		for k in 3:
			for side in [-1.0, 1.0]:
				var deg: float = side * (24.0 + 24.0 * k)
				P.stone(b, P.on(ring.call(deg, 0.004, 0.198), tilt * Basis(Vector3.UP, deg_to_rad(deg))), Vector2.ZERO, Vector3(0.009, 0.009, 0.009), q.jewel, trim, "square")
	# Cheek plates over the temples, clear of the face.
	if g in [7, 8, 9, 11, 13, 19]:
		for side in [-1.0, 1.0]:
			var turn := tilt * Basis(Vector3.UP, side * 1.62)
			P.framed(b, P.on(ring.call(side * 96.0, -0.012, 0.202), turn, 0.19), K.outline([Vector2(0, 0.03), Vector2(0.03, 0.028), Vector2(0.034, -0.03), Vector2(0.018, -0.058), Vector2(0, -0.076)]), 0.007, 0.006, trim, plate if g < 11 else q.low, Vector2.ZERO, 0.3)
	# The gatehouse over the brow.
	var gatehouse := {"merlons": 0, "windows": 0, "sides": 8}
	if g < 9:
		P.framed(b, P.on(brow + tilt * Vector3(0, 0.02, 0.006), tilt, 0.19), K.outline([Vector2(0, 0.052 + 0.002 * (g - 4)), Vector2(0.036, 0.044), Vector2(0.038, -0.004), Vector2(0.022, -0.026), Vector2(0, -0.036)]), 0.007, 0.008, trim, q.cape, Vector2.ZERO, 0.3)
		F.mark(b, brow + tilt * Vector3(0, 0.03, 0.015), tilt, 0.022, trim.lightened(0.1), q.gem if g >= 6 else null)
		return
	match g:
		9, 10, 11, 12, 13, 18:
			var h: float = {9: 0.072, 10: 0.078, 11: 0.088, 12: 0.078, 13: 0.084, 18: 0.08}[g]
			var over: float = {9: 0.05, 10: 0.066, 11: 0.08, 12: 0.054, 13: 0.13, 18: 0.06}[g]
			gatehouse["high"] = over
			gatehouse["roof"] = _style(g)
			F.tower(b, brow + tilt * Vector3(0, -0.012, -0.012), tilt, 0.03, h, q, gatehouse)
			F.gate(b, P.on(brow + tilt * Vector3(0, 0, 0.018), tilt), Vector2(0, -0.012), 0.017, 0.044, 0.0, q, g in [13, 18], 0)
			# Towers round the wall, lower to the back.
			var n: int = {9: 1, 10: 2, 11: 3, 12: 2, 13: 3, 18: 2}[g]
			for k in n:
				for side in [-1.0, 1.0]:
					var deg: float = side * ((44.0 if n < 3 else 34.0) + 38.0 * k)
					var s := 1.0 - 0.14 * k
					F.tower(b, ring.call(deg, 0.0, 0.196), tilt * Basis(Vector3.UP, deg_to_rad(deg)), 0.019 * s, (h - 0.012) * s, q, {"lite": true, "merlons": 0, "windows": 1, "sides": 6, "high": over * 0.86 * s, "roof": _style(g), "flag": q.cape if g == 11 and k == 0 else null, "side": side})
		14:
			_tiara(b, q, at, tilt, brow, ring)
		15:
			# A crown of grown ice.
			var white := GearFinish.gem(Color("eefaff"))
			for k in 6:
				for side in ([1.0] if k == 0 else [-1.0, 1.0]):
					var deg: float = side * 19.0 * k
					var a := deg_to_rad(deg)
					var long: float = [0.17, 0.09, 0.13, 0.08, 0.1, 0.06][k]
					F.crystal(b, ring.call(deg, 0.0, 0.196), tilt * Vector3(sin(a) * 0.36, 1.0, cos(a) * 0.2 - 0.1), long, [0.03, 0.018, 0.025, 0.017, 0.02, 0.014][k], q.low if k % 2 == 0 else q.plate, white)
			P.stone(b, P.on(brow + tilt * Vector3(0, 0.008, 0.012), tilt), Vector2.ZERO, Vector3(0.018, 0.022, 0.014), q.jewel, trim, "kite")
		17:
			# A pagoda over the brow, eaves all round.
			for k in 14:
				var deg := -180.0 + 360.0 * (k + 0.5) / 14.0
				var a := deg_to_rad(deg)
				var out := tilt * Vector3(sin(a), 0, cos(a))
				P.tress(b, ring.call(deg, tall - 0.004, 0.186), (out * 0.9 + Vector3.UP * 0.4).normalized(), (Vector3.UP - out * 0.35).normalized(), 0.044, 0.092, q.roof, trim, 0.0, 0.55, {"rows": 2, "start": 0.95, "taper": 0.25})
			F.tower(b, brow + tilt * Vector3(0, -0.01, -0.014), tilt, 0.029, 0.07, q, {"merlons": 0, "windows": 0, "high": 0.076, "roof": "pagoda"})
			F.gate(b, P.on(brow + tilt * Vector3(0, 0, 0.016), tilt), Vector2(0, -0.01), 0.017, 0.042, 0.0, q, false, 0)
			for side in [-1.0, 1.0]:
				F.tower(b, ring.call(side * 62.0, 0.0, 0.196), tilt * Basis(Vector3.UP, side * 1.08), 0.02, 0.054, q, {"merlons": 0, "windows": 1, "sides": 6, "high": 0.056, "roof": "pagoda"})
		19:
			_prang(b, q, at, tilt, brow, ring)
	if g == 13:
		_rose(b, q, at + Vector3(0, 0.13, -0.17), tilt)
	elif g == 12:
		# The sun gate's rays fan up behind the crown.
		for k in 7:
			var a := deg_to_rad(-66.0 + 22.0 * k)
			for face in [1.0, -1.0]:
				P.tress(b, at + Vector3(sin(a) * 0.1, 0.03 + cos(a) * 0.12, -0.165), Vector3(sin(a), cos(a), -0.1).normalized(), tilt * Vector3(0, 0, face), 0.17 if k % 2 == 1 else 0.12, 0.054, trim.darkened(0.05), trim.lightened(0.18), 0.0, 0.0, {"rows": 2, "taper": 0.8, "belly": 0.4})
	elif g == 18:
		var hub := at + Vector3(0, 0.1, -0.175)
		K.arc(b, hub, tilt, 0.15, 0.016, 0.009, -140.0, 140.0, trim, 24)
		for k in 9:
			# A ring of little arches, pearl under gold.
			var a := deg_to_rad(-112.0 + 28.0 * k)
			var turn := tilt * Basis(Vector3.BACK, -a)
			for face in [0.0, PI]:
				P.framed(b, P.on(hub + turn * Vector3(0, 0.178, 0), turn * Basis(Vector3.UP, face)), K.outline([Vector2(0, 0.04), Vector2(0.022, 0.022), Vector2(0.024, -0.02), Vector2(0, -0.02)]), 0.006, 0.004, trim, q.low if k % 2 == 0 else q.plate, Vector2.ZERO, 0.3)


## The gods' tiara: a row of low arches with a lapis in each, laurel to the back.
static func _tiara(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis, brow: Vector3, ring: Callable) -> void:
	var trim: Color = q.trim
	for k in 4:
		for side in ([1.0] if k == 0 else [-1.0, 1.0]):
			var deg: float = side * 17.0 * k
			var turn := tilt * Basis(Vector3.UP, deg_to_rad(deg))
			var s := 1.0 - 0.13 * k
			var ground := P.on(ring.call(deg, 0.022 * s, 0.198), turn)
			P.framed(b, ground, P.sized(K.outline([Vector2(0, 0.062), Vector2(0.022, 0.042), Vector2(0.028, 0.0), Vector2(0.028, -0.02), Vector2(0, -0.02)]), s), 0.007, 0.006, trim, q.low, Vector2.ZERO, 0.3)
			P.stone(b, ground, Vector2(0, 0.008), Vector3(0.0105, 0.014, 0.01) * s, q.jewel, trim, "drop")
	for side in [-1.0, 1.0]:
		for k in 6:
			var deg: float = side * (74.0 + 18.0 * k)
			var a := deg_to_rad(deg)
			var out := tilt * Vector3(sin(a), 0, cos(a))
			var along: Vector3 = tilt * Vector3(-cos(a), 0, sin(a)) * side
			P.tress(b, ring.call(deg, 0.004, 0.2), (along + Vector3.UP * 0.8 + out * 0.2).normalized(), (out + Vector3.UP * 0.3).normalized(), 0.064, 0.032, trim.darkened(0.1), trim.lightened(0.15), 0.12 * side, -0.2, {"rows": 3})


## The rose window of the dark cathedral standing behind the crown.
static func _rose(b: Dictionary, q: Dictionary, hub: Vector3, tilt: Basis) -> void:
	var trim: Color = q.trim
	K.arc(b, hub, tilt, 0.13, 0.024, 0.01, -180.0, 180.0, trim, 20)
	K.arc(b, hub, tilt, 0.104, 0.022, 0.006, -180.0, 180.0, q.jewel, 20)
	for k in 8:
		var a := TAU * k / 8.0
		var dir := tilt * Vector3(sin(a), cos(a), 0)
		for face in [1.0, -1.0]:
			P.tress(b, hub + dir * 0.03, dir, tilt * Vector3(0, 0, face), 0.074, 0.036, q.low, q.low, 0.0, 0.0, {"rows": 2, "rim": trim, "edge": 0.3})
			P.tress(b, hub + dir * 0.135, dir, tilt * Vector3(0, 0, face), 0.075 if k % 2 == 0 else 0.05, 0.034, q.plate, trim, 0.0, 0.0, {"rows": 2, "taper": 1.0, "belly": 0.2})
	for face in [0.0, PI]:
		P.stone(b, P.on(hub, tilt * Basis(Vector3.UP, face)), Vector2.ZERO, Vector3(0.026, 0.026, 0.018), q.jewel, trim)


## The Guardian's crown: a prang of gold rings rising over the brow, the star of the four
## quarters on a disc behind it.
static func _prang(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis, brow: Vector3, ring: Callable) -> void:
	var trim: Color = q.trim
	var plate: Color = q.plate
	var profile := []
	var ramp := []
	var y := 0.0
	for k in 4:
		var r: float = [0.122, 0.086, 0.057, 0.035][k]
		var h: float = [0.054, 0.042, 0.035, 0.028][k]
		var field: Color = q.low if k % 2 == 0 else plate
		for v in [[1.0, 0.0, trim.darkened(0.2)], [1.1, 0.01, trim.lightened(0.16)], [0.95, 0.018, trim.darkened(0.1)], [0.95, 0.018, field.darkened(0.06)], [0.78, h, field.lightened(0.12)]]:
			profile.push_front(Vector2(r * float(v[0]), y + float(v[1])))
			ramp.push_front(v[2])
		y += h
	for v in [[0.032, 0.0, trim.darkened(0.1)], [0.036, 0.008, trim.lightened(0.2)], [0.017, 0.016, trim], [0.013, 0.036, trim.lightened(0.15)], [0.021, 0.045, trim.lightened(0.25)], [0.0005, 0.092, trim.lightened(0.35)]]:
		profile.push_front(Vector2(v[0], y + float(v[1])))
		ramp.push_front(v[2])
	Tailor.turn(b, at + Vector3(0, 0.1, -0.02), tilt, profile, ramp, 12)
	for k in 6:
		# Leaves stand round the lowest tier.
		var a := TAU * (k + 0.5) / 6.0
		var out := tilt * Vector3(sin(a), 0, cos(a))
		P.tress(b, at + Vector3(0, 0.128, -0.02) + out * 0.118, (Vector3.UP - out * 0.1).normalized(), out, 0.074, 0.058, trim.darkened(0.05), trim.lightened(0.2), 0.0, 0.0, {"rows": 3})
	# Gold leaves round the wall, one great one over the brow.
	for k in 5:
		for side in ([1.0] if k == 0 else [-1.0, 1.0]):
			var deg: float = side * 24.0 * k
			var a := deg_to_rad(deg)
			var out := tilt * Vector3(sin(a), 0, cos(a))
			P.tress(b, ring.call(deg, 0.012, 0.2), (Vector3.UP - out * 0.12).normalized(), out, [0.14, 0.1, 0.085, 0.07, 0.056][k], [0.066, 0.05, 0.046, 0.042, 0.036][k], q.low, (q.low as Color).lightened(0.15), 0.0, 0.0, {"rim": trim, "edge": 0.26, "rows": 3, "crease": 0.16})
	star(b, P.on(brow + tilt * Vector3(0, 0.03, 0.022), tilt), Vector2.ZERO, 0.034, 0.0, trim, q.gem)
	var hub := at + Vector3(0, 0.145, -0.185)
	K.arc(b, hub, tilt, 0.165, 0.018, 0.01, -124.0, 124.0, trim, 20)
	K.arc(b, hub, tilt, 0.147, 0.01, 0.006, -124.0, 124.0, q.jewel, 20)
	for k in 8:
		if k == 4:
			continue
		var a := TAU * k / 8.0
		var dir := tilt * Vector3(sin(a), cos(a), 0)
		var big := k % 2 == 0
		for face in [1.0, -1.0]:
			P.tress(b, hub + dir * (0.145 if big else 0.165), dir, tilt * Vector3(0, 0, face), (0.115 if k == 0 else 0.145) if big else 0.07, 0.07 if big else 0.04, q.low if big else trim, q.plate if big else trim.lightened(0.2), 0.0, 0.0, {"rows": 3, "rim": trim if big else null, "edge": 0.22, "taper": 1.0, "belly": 0.25})


# --- The legs --------------------------------------------------------------------

## Drums of plate with a parapet at the knee, a gate on the kneecap and a broad steel foot.
static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g < 2:
		var hide := LEATHER.lightened(0.05)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.008, 0.066, 0.07, 0), Vector4(-0.012, 0.074, 0.078, 0), Vector4(-0.038, 0.068, 0.072, 0), Vector4(-0.1, 0.06, 0.066, 0.002)], [hide.lightened(0.14), hide.lightened(0.05), hide.darkened(0.2), hide.darkened(0.1)], -180.0, 180.0, 12)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.03, 0.07, 0.077, 0.002), Vector4(-0.04, 0.074, 0.081, 0.002), Vector4(-0.1, 0.066, 0.074, 0.002)], [plate.lightened(0.15), plate, plate.darkened(0.12)], -64.0 - 20.0 * g, 64.0 + 20.0 * g, 8)
		return
	var big: float = K.step(g, [[2, 0.002], [4, 0.006], [9, 0.01], [15, 0.012]])
	var full := 180.0 if g >= 9 else 145.0
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.014, 0.074 + big, 0.08 + big, 0.002), Vector4(-0.004, 0.077 + big, 0.083 + big, 0.002), Vector4(-0.01, 0.072 + big, 0.078 + big, 0.002), Vector4(-0.01, 0.069 + big, 0.075 + big, 0.002), Vector4(-0.05, 0.066 + big, 0.072 + big, 0.002), Vector4(-0.092, 0.066 + big, 0.072 + big, 0.002), Vector4(-0.092, 0.069 + big, 0.076 + big, 0.002), Vector4(-0.101, 0.072 + big, 0.08 + big, 0.002), Vector4(-0.112, 0.068 + big, 0.076 + big, 0.002)],
		[trim, trim.lightened(0.12), trim.darkened(0.14), plate.lightened(0.1), plate, plate.darkened(0.12), trim, trim.lightened(0.12), trim.darkened(0.18)], -full, full, 12, [[0.0, -0.05, 16.0, 0.05, 0.007]])
	if g < 4:
		return
	if g not in [14, 15, 17]:
		F.battlement(b, Vector3(0, 0.012, 0.002), Basis.IDENTITY, Vector2(0.074 + big, 0.08 + big), 7, Vector3(0.028, 0.017 + 0.0006 * g, 0.01), plate.lightened(0.08), -150.0, 150.0, 6.0)
	# The kneecap.
	var knee := P.on(Vector3(0, 0.004, 0.084 + big), Basis(Vector3.RIGHT, -0.06), 0.08)
	var line := K.outline([Vector2(0, 0.054), Vector2(0.034, 0.05), Vector2(0.042, 0.036), Vector2(0.042, -0.012), Vector2(0.024, -0.036), Vector2(0, -0.05)])
	match g:
		13, 18: line = K.outline([Vector2(0, 0.08), Vector2(0.018, 0.052), Vector2(0.042, 0.034), Vector2(0.042, -0.012), Vector2(0.024, -0.036), Vector2(0, -0.05)])
		15: line = K.outline([Vector2(0, 0.09), Vector2(0.026, 0.05), Vector2(0.05, 0.02), Vector2(0.03, -0.03), Vector2(0, -0.066)])
		19: line = K.outline([Vector2(0, 0.076), Vector2(0.02, 0.05), Vector2(0.046, 0.054), Vector2(0.044, -0.008), Vector2(0.026, -0.036), Vector2(0, -0.056)])
	P.framed(b, knee, line, 0.007, 0.01, trim, q.low if g >= 9 else q.cape, Vector2(0, 0.004))
	if g == 19:
		star(b, knee, Vector2(0, 0.004), 0.03, 0.013, trim, q.gem)
	elif g >= 9 and g != 15:
		F.gate(b, knee, Vector2(0, -0.022), 0.019, 0.048, 0.011, q, g in [13, 18], 0)
	else:
		P.stone(b, knee, Vector2(0, 0.004), Vector3(0.012, 0.014, 0.018), q.jewel, trim, "square" if g != 15 else "kite")
	for side in [-1.0, 1.0]:
		match g:
			11, 12:
				P.tress(b, Vector3(side * (0.07 + big), -0.006, 0.0), Vector3(side * 0.55, 0.85, -0.6).normalized(), Vector3(side * 0.85, 0.0, 0.5).normalized(), 0.09, 0.044, trim, trim.lightened(0.15), 0.2 * side, 0.0, {"rows": 3})
			13:
				F.tower(b, Vector3(side * (0.076 + big), -0.03, -0.01), Basis.IDENTITY, 0.012, 0.05, q, {"lite": true, "merlons": 0, "windows": 0, "sides": 5, "high": 0.05, "roof": "spire"})
			15:
				for k in 3:
					F.crystal(b, Vector3(side * (0.066 + big), -0.01 - 0.026 * k, -0.006), Vector3(side * (0.55 + 0.1 * k), 0.95 - 0.3 * k, -0.55), 0.1 - 0.016 * k, 0.016, q.low, GearFinish.gem(Color("eefaff")))
			17:
				P.scroll(b, P.on(Vector3(side * (0.082 + big), -0.05, 0.01), Basis(Vector3.UP, side * 1.35)), [Vector2(-0.044, -0.014), Vector2(0.0, 0.022), Vector2(0.042, 0.008), Vector2(0.032, -0.018), Vector2(0.012, -0.006)], 0.02, 0.0, GearFinish.pearl(Color("f4faff")), 2)
			18, 19:
				for k in 2:
					P.tress(b, Vector3(side * (0.07 + big), -0.002 - 0.028 * k, 0.0), Vector3(side * 0.6, 0.8 - 0.3 * k, -0.66).normalized(), Vector3(side * 0.85, 0.0, 0.5).normalized(), 0.105 - 0.016 * k, 0.046, q.low if g == 19 else q.plate, q.low if g == 19 else q.plate, 0.24 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.24})


## The shoe on the foot (the Foot bone's frame): leather with an iron rim, then a broad
## square toe of plate.
static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	if g < 4:
		var hide := LEATHER.lightened(0.05)
		F.shoe(b, side, hide, q.plate, hide.darkened(0.3) if g < 2 else GearFinish.metal(Color("7f8892")), {"lite": g < 2})
		return
	F.shoe(b, side, q.plate, (q.plate as Color).lightened(0.08) if g < 9 else q.low, q.trim, {"sole": (q.dark as Color).lerp(LEATHER, 0.3)})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.005, q.trim)
	var ground := P.on(Vector3(0, 0, 0.024), Basis.IDENTITY)
	P.framed(b, ground, K.outline([Vector2(0, 0.014), Vector2(0.013, 0.014), Vector2(0.013, -0.014), Vector2(0, -0.014)]), 0.003, 0.004, q.trim, q.plate)
	if int(q.g) >= 7:
		F.battlement(b, Vector3(0, 0.013, 0.025), Basis.IDENTITY, Vector2(0.009, 0.0), 2, Vector3(0.007, 0.007, 0.007), q.trim, -180.0, 180.0)
	P.stone(b, ground, Vector2.ZERO, Vector3(0.0085, 0.0085, 0.011), q.jewel, q.trim, "square")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var z := 0.008 if g < 4 else 0.016
	var y := 0.0 if g < 4 else 0.026
	var chain := Tailor.curve([Vector3(-0.08, 0.1 + y * 0.3, 0.066 + z), Vector3(-0.044, 0.064 + y * 0.7, 0.108 + z), Vector3(0, 0.05 + y, 0.12 + z), Vector3(0.044, 0.064 + y * 0.7, 0.108 + z), Vector3(0.08, 0.1 + y * 0.3, 0.066 + z)], 2)
	Tailor.horn(b, chain, [0.0054, 0.0046, 0.0054, 0.0046, 0.0054, 0.0046, 0.0054, 0.0046, 0.0054], [trim.lightened(0.1), trim], false, 5)
	var ground := P.on(Vector3(0, 0.042 + y, 0.122 + z), Basis.IDENTITY)
	P.framed(b, ground, P.sized(K.outline([Vector2(0, 0.02), Vector2(0.017, 0.018), Vector2(0.018, -0.004), Vector2(0, -0.024)]), 1.0 + 0.01 * g), 0.0045, 0.005, trim, q.low if g >= 9 else q.cape)
	P.stone(b, ground, Vector2(0, 0.0), Vector3(0.009, 0.0105, 0.01) * (1.0 + 0.01 * g), q.jewel, trim, "square")
