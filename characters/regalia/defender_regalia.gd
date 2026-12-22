extends RefCounted
## The defender's outfits: the living fortress. A gate guard's quilted coat and iron
## collar grow into walls of plate: a high bevor round the neck, a turret on either
## shoulder, layered tassets like ramparts, a crown of battlements and the keep's banner
## down the back. The sets freeze the walls into a glacier, raise them on jade cliffs,
## build them of white gold; the Guardian of the Four Quarters carries a ward shield to
## each. Drawn by Regalia for every tier, in ChibiGear's bone frames.
const K := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")

const NAVY := Color("23499a")
const GOLD := Color("f2b63e")
const LEATHER := Color("6d4a30")


## The rank's colours: plate (the walls), trim, cape (the banner) and its shade, roof, gem
## (the lit windows).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("b9c4d0"), "trim": GOLD, "cape": NAVY, "deep": Color("14285c"), "roof": NAVY, "gem": Color("ffd873"), "dark": Color("2a2c3c"), "ice": false}
	if rank >= Regalia.PLAIN:
		q.plate = [Color("8a8f98"), Color("8f98a2"), Color("9aa5b1"), Color("a6b2bf"), Color("bcc8d6"), Color("c4d0e0"), Color("a4bbe2"), Color("dfe7f2"), Color("5f82c4"), Color("eef3fb")][g]
		q.trim = [Color("a8794a"), Color("a8794a"), Color("b98a50"), Color("cf9c4c"), GOLD, GOLD, GOLD, GOLD, Color("ffc658"), Color("ffc94a")][g]
		q.cape = [Color("4d6a94"), Color("46659a"), Color("3a5c9c"), NAVY, NAVY, NAVY, NAVY, NAVY, Color("1d3a86"), Color("2450b4")][g]
		return q
	match rank:
		Regalia.STAR + 0:
			q.plate = Color("86a8d6"); q.trim = Color("f6c24c"); q.gem = Color("4bf0b4"); q.cape = Color("1c6a62"); q.deep = Color("0d3a3c"); q.roof = Color("1f8272")
		Regalia.STAR + 1:
			q.plate = Color("e2eefa"); q.trim = Color("6fb6f0"); q.gem = Color("5fe0ff"); q.cape = Color("1f62c4"); q.roof = Color("2f7fe0")
		Regalia.STAR + 2:
			q.plate = Color("3f6cc0"); q.trim = Color("ffd05c"); q.gem = Color("8fe8ff"); q.cape = Color("17357c"); q.deep = Color("0c1a48"); q.roof = Color("ffd05c")
		Regalia.STAR + 3:
			q.plate = Color("4a4682"); q.trim = Color("f4c052"); q.gem = Color("ec9cff"); q.cape = Color("5b3aa8"); q.deep = Color("27155a"); q.roof = Color("7a4fd0"); q.dark = Color("1c1838")
		Regalia.DIVINE:
			q.plate = p.get("metal", q.plate); q.trim = p.get("edge", GOLD); q.gem = p.get("gem", q.gem); q.cape = Color("8a2430"); q.deep = Color("3c0d18"); q.roof = Color("a83240")
		Regalia.SET:
			q.plate = Color("a9d3f2"); q.trim = Color("f2fbff"); q.gem = Color("8cf0ff"); q.cape = Color("2c74c6"); q.deep = Color("10346e"); q.roof = Color("6cc8f6"); q.ice = true
		Regalia.SKY:
			q.plate = Color("eaf5f2"); q.trim = Color("f0bc4c"); q.gem = Color("8ffce0"); q.cape = Color("2f8fd6"); q.deep = Color("0f7a68"); q.roof = Color("2fbf98"); q.ice = true
		Regalia.HEAVEN:
			q.plate = Color("fffaf0"); q.trim = Color("f4bf48"); q.gem = Color("38e0ac"); q.cape = Color("f4f8ff"); q.deep = Color("2f74cc"); q.roof = Color("f8cc5c"); q.ice = true
		Regalia.CHATUR:
			q.plate = Color("eef3fb"); q.trim = Color("f8be3e"); q.gem = Color("a8e4ff"); q.cape = Color("4f97ec"); q.deep = Color("16357e"); q.roof = Color("3f86e6"); q.dark = Color("1c2c50"); q.ice = true
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _pauldron(b, q, side)
		"belt": _belt(b, q)
		"helm": _helm(b, q)
		"boots": _boots(b, q, side)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	_banner(b, q)
	if g <= 1:
		# The gate guard: an iron collar over a quilted coat, a strap for the shield.
		var coat: Color = q.cape
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.092, 0.098, 0.088, -0.002), Vector4(0.06, 0.122, 0.104, -0.004), Vector4(0.02, 0.129, 0.108, -0.006), Vector4(-0.03, 0.128, 0.108, -0.006), Vector4(-0.075, 0.13, 0.11, -0.006)], [coat.lightened(0.16), coat, coat.lightened(0.08), coat.darkened(0.06), coat.darkened(0.2)], -180.0, 180.0, 18)
		for k in 5:
			var a := deg_to_rad(-48.0 + 24.0 * k)
			var out := Basis(Vector3.UP, a)
			F.block(b, Vector3(sin(a) * 0.13, -0.07, cos(a) * 0.109 - 0.006), out, Vector3(0.005, 0.12, 0.004), coat.darkened(0.3))
		_collar(b, q)
		if g == 1:
			K.boss(b, Vector3(0, 0.02, 0.108), Basis.IDENTITY, 0.04, 0.014, plate, 10)
			K.boss(b, Vector3(0, 0.02, 0.12), Basis.IDENTITY, 0.016, 0.01, trim, 8)
		return
	_walls(b, q)
	_collar(b, q)
	if g < 10:
		F.mark(b, Vector3(0, 0.012, 0.126), Basis(Vector3.RIGHT, -0.05), 0.03 + 0.0012 * g, trim, q.gem if g >= 6 else null)
	else:
		# The keep's own shield on the breast.
		var line := K.outline([Vector2(0, 0.062), Vector2(0.05, 0.05), Vector2(0.052, 0.0), Vector2(0.03, -0.04), Vector2(0, -0.062)], 2)
		K.board(b, Vector3(0, 0.004, 0.124), Basis(Vector3.RIGHT, -0.04), line, [[1.12, 0.0, trim.darkened(0.1)], [1.0, 0.008, trim.lightened(0.15)], [0.86, 0.009, trim], [0.86, 0.009, q.deep], [0.0, 0.018, q.cape]])
		F.mark(b, Vector3(0, 0.006, 0.139), Basis(Vector3.RIGHT, -0.04), 0.031, trim.lightened(0.1), q.gem)


## The cuirass as a wall: a broad, square breastplate over courses of stone-like lames.
static func _walls(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var low := plate.darkened(0.16)
	var from := -180.0 if g >= 4 else -110.0
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.092, 0.096, 0.086, -0.004), Vector4(0.076, 0.126, 0.106, -0.008), Vector4(0.076, 0.126, 0.106, -0.008), Vector4(0.046, 0.14, 0.121, -0.008), Vector4(-0.022, 0.14, 0.122, -0.008), Vector4(-0.036, 0.133, 0.115, -0.008), Vector4(-0.036, 0.136, 0.118, -0.008), Vector4(-0.05, 0.136, 0.118, -0.008)],
		[trim, trim.darkened(0.08), plate.lightened(0.2), plate.lightened(0.1), plate, plate.darkened(0.12), trim, trim.darkened(0.1)], from, -from, 20, [[38.0, 0.02, 12.0, 0.05, 0.007]])
	for k in 2:
		var y := -0.046 - 0.03 * k
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, 0.128, 0.11, -0.008), Vector4(y - 0.026, 0.134, 0.116, -0.008), Vector4(y - 0.026, 0.135, 0.117, -0.008), Vector4(y - 0.034, 0.134, 0.116, -0.008)], [low.darkened(0.12), low.lightened(0.1), trim if g >= 4 else low.darkened(0.2), trim.darkened(0.12) if g >= 4 else low.darkened(0.25)], from, -from, 16)


## The iron collar, then the bevor: a wall that stands round the neck and behind the head,
## open at the face, crowned with battlements from the veteran on.
static func _collar(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g < 4:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.124, 0.084, 0.078, -0.002), Vector4(0.112, 0.082, 0.076, -0.002), Vector4(0.112, 0.082, 0.076, -0.002), Vector4(0.088, 0.106, 0.094, -0.002), Vector4(0.07, 0.122, 0.106, -0.004)], [trim, trim.darkened(0.1), plate.lightened(0.15), plate, plate.darkened(0.15)], -180.0, 180.0, 16)
		return
	var high: float = K.step(g, [[4, 0.034], [6, 0.044], [9, 0.056], [11, 0.066], [13, 0.074], [15, 0.082], [18, 0.09], [19, 0.1]])
	var wide: float = K.step(g, [[4, 0.012], [9, 0.024], [13, 0.032], [18, 0.038], [19, 0.044]])
	# In front it only covers the throat; behind it stands to its full height.
	var pts := [[], [], [], [], [], []]
	var cols := [[], [], [], [], [], []]
	var outs := [[], [], [], [], [], []]
	var n := 20
	for j in n + 1:
		var a := deg_to_rad(lerpf(-180.0, 180.0, float(j) / n))
		var behind := smoothstep(-0.35, 0.85, -cos(a))
		var top := 0.108 + high * behind + 0.008 * (1.0 - behind)
		var w := wide * behind
		var rows := [Vector3(0.07 + w * 0.6, top - 0.004, 0), Vector3(0.082 + w, top, 0), Vector3(0.088 + w, top - 0.013, 0), Vector3(0.088 + w, top - 0.013, 0), Vector3(0.098 + w * 0.3, 0.092, 0), Vector3(0.124, 0.07, 0)]
		for e in 6:
			var r: Vector3 = rows[e]
			pts[e].append(Vector3(sin(a) * r.x, r.y, cos(a) * r.x * 0.9 - 0.006))
			cols[e].append([trim.darkened(0.2), trim.lightened(0.15), trim, plate.lightened(0.12), plate, plate.darkened(0.18)][e])
			outs[e].append(Vector3(sin(a), 0.3, cos(a)))
	K.grid(b, pts, cols, outs)
	if g >= 6:
		var r := 0.083 + wide
		F.battlement(b, Vector3(0, 0.104 + high, -0.006), Basis.IDENTITY, Vector2(r, r * 0.9), 5 if g < 11 else 7, Vector3(0.026, 0.018 + 0.0008 * g, 0.012), trim.lightened(0.1) if g < 15 else q.roof, 112.0, 248.0, -8.0)
	if g >= 9:
		Tailor.jewel(b, Vector3(0, 0.082, 0.112), Basis(Vector3.RIGHT, -0.35), Vector3(0.018, 0.018, 0.012), q.gem, trim, "square")


## The keep's banner down the back: a short one, a long one with the castle on it, then two
## halves beside the wing roots under a bordered shoulder cloth.
static func _banner(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	if g < 3:
		return
	var blue: Color = q.cape
	var ramp := [blue.lightened(0.05), blue, (q.deep as Color).lerp(blue, 0.4)]
	if g >= 15:
		ramp = [blue, blue, q.deep]
	var long: float = K.step(g, [[3, 0.2], [4, 0.27], [5, 0.29], [6, 0.31], [7, 0.33], [9, 0.365], [10, 0.38], [11, 0.39], [12, 0.4], [15, 0.41], [19, 0.42]])
	var hem: float = K.step(g, [[3, 0.24], [4, 0.28], [6, 0.31], [9, 0.42], [10, 0.45], [11, 0.49], [12, 0.53], [13, 0.57], [15, 0.62], [18, 0.67], [19, 0.74]])
	var at := Vector3(0, 0.08, -0.134)
	var lie := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.05)
	var kick := 0.06 + 0.004 * g
	if g < 9:
		K.mantle(b, at, lie, long, 0.22, hem, ramp, q.trim if g >= 4 else blue.darkened(0.3), {"folds": 3, "back": kick, "cut": "banner", "band": 0.013 if g >= 4 else 0.007, "wrap": 0.16, "deep": 0.007})
		F.mark(b, K.on_mantle(at, lie, long, 0.48, kick, 0.008), lie * Basis(Vector3.RIGHT, -0.14), 0.05 if g >= 4 else 0.036, q.trim, q.gem if g >= 6 else null)
		return
	for side in [-1.0, 1.0]:
		K.mantle(b, at, lie * Basis(Vector3.BACK, side * 0.04), long, 0.25, hem, ramp, q.trim, {"folds": 5, "back": kick, "cut": "banner", "band": 0.015 + 0.0006 * (g - 9), "x0": -1.0 if side < 0.0 else 0.06, "x1": -0.06 if side < 0.0 else 1.0, "deep": 0.009, "wrap": 0.1})
		if g >= 10:
			var spot: Vector3 = at + lie * Basis(Vector3.BACK, side * 0.04) * Vector3(side * hem * 0.23, -long * 0.6, kick * 0.36 + 0.03)
			F.mark(b, spot, lie * Basis(Vector3.RIGHT, -0.14), 0.036 + 0.001 * (g - 10), q.trim)
	if g >= 12:
		K.mantle(b, at + Vector3(0, 0.014, -0.012), lie, 0.14 + 0.004 * (g - 12), 0.28, 0.38 + 0.008 * (g - 12), [q.deep, (q.deep as Color).lightened(0.1)], q.trim, {"folds": 4, "back": 0.03, "cut": "points", "band": 0.012, "points": 4.0, "wrap": 0.3})


## The shoulders: a round iron cap, a drum of plate over square lames, a turret on it.
static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var size: float = K.step(g, [[0, 0.86], [2, 0.96], [4, 1.06], [7, 1.12], [10, 1.18], [12, 1.22], [15, 1.26], [18, 1.3], [19, 1.34]])
	var at := Vector3(side * 0.014, 0.0, 0)
	var lames: int = K.step(g, [[0, 0], [2, 1], [4, 2], [10, 3]])
	for k in range(lames - 1, -1, -1):
		var tone := plate.darkened(0.06 + 0.07 * k)
		K.dome(b, at + Vector3(side * (0.01 + 0.013 * k), -0.02 - 0.03 * k, 0), out * Basis(Vector3.RIGHT, 0.14), Vector3(0.073 + 0.005 * k, 0.07, 0.074 + 0.005 * k) * size, 115.0, 36.0, -16.0, [tone, tone.lightened(0.1)], trim if g >= 4 else tone.darkened(0.3), 0.0, 0.14, 9, 2, 0.3)
	var cap := plate if g < 19 else (q.cape as Color)
	K.dome(b, at + Vector3(side * 0.006, 0.002, 0), out * Basis(Vector3.RIGHT, 0.2), Vector3(0.082, 0.066, 0.083) * size, 180.0, 88.0, 0.0, [cap.lightened(0.24), cap.lightened(0.08), cap.darkened(0.08)], trim, 0.0, 0.1, 14, 4, 0.22)
	if g < 4:
		K.boss(b, at + Vector3(side * 0.034, 0.056, 0.01) * size, Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -1.1), 0.016, 0.012, trim)
		return
	var lean := Basis(Vector3.BACK, -side * (0.2 if g < 12 else 0.26))
	var seat := at + Vector3(side * 0.036, 0.052, -0.004) * size
	if g < 7:
		# A ring of merlons: the shoulder is a bastion.
		Tailor.turn(b, seat, lean, [Vector2(0.034, 0.016), Vector2(0.044, 0.016), Vector2(0.046, -0.012)], [trim.darkened(0.2), trim, plate], 10)
		F.battlement(b, seat + lean * Vector3(0, 0.014, 0), lean, Vector2(0.038, 0.038), 6, Vector3(0.022, 0.018, 0.012), plate.lightened(0.15))
		return
	var r: float = K.step(g, [[7, 0.034], [9, 0.037], [11, 0.039], [13, 0.041], [15, 0.042], [18, 0.044], [19, 0.046]])
	var h: float = K.step(g, [[7, 0.048], [9, 0.054], [10, 0.058], [12, 0.064], [15, 0.068], [18, 0.072], [19, 0.076]])
	var roof: float = K.step(g, [[7, 0.0], [9, 0.05], [10, 0.056], [11, 0.066], [12, 0.074], [13, 0.082], [15, 0.0], [17, 0.086], [18, 0.094], [19, 0.1]])
	F.turret(b, seat, lean, r, h, plate.lightened(0.04), trim, q.gem, roof, q.roof, q.cape if g in [11, 12, 13] else null, side)
	if g == 15:
		# The glacier has grown over its towers.
		F.crystal(b, seat + lean * Vector3(0, h * 0.8, 0), lean * Vector3(side * 0.08, 1, 0), 0.13, 0.026, q.cape, (q.gem as Color).lightened(0.3))
		for k in 4:
			var a := TAU * (k + 0.4) / 4.0
			F.crystal(b, seat + lean * Vector3(sin(a) * r * 0.6, h * 0.7, cos(a) * r * 0.6), lean * Vector3(sin(a) * 0.5, 1, cos(a) * 0.5), 0.075, 0.016, q.plate, q.trim)
	if g >= 12:
		_bastion(b, q, at, side, size)


## Beside the turret from ★150 on: a rampart shield before and behind the shoulder, ice or
## jade grown at its foot, and the four wards of the Guardian.
static func _bastion(b: Dictionary, q: Dictionary, at: Vector3, side: float, size: float) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var line := K.outline([Vector2(0, 0.056), Vector2(0.018, 0.044), Vector2(0.042, 0.05), Vector2(0.042, 0.0), Vector2(0.026, -0.036), Vector2(0, -0.056)])
	for front in [1.0, -1.0]:
		var turn := Basis(Vector3.UP, side * (0.86 if front > 0.0 else 2.3)) * Basis(Vector3.RIGHT, -0.12)
		var spot: Vector3 = at + turn * Vector3(0, 0.004, 0.098) * size
		var k := 1.0 if g < 19 else 1.2
		if g == 19:
			spot = at + turn * Vector3(0, 0.02, 0.124) * size
		var cut := []
		for v in line:
			cut.append((v as Vector2) * k)
		K.board(b, spot, turn, cut, [[1.14, 0.0, trim.darkened(0.15)], [1.0, 0.009, trim.lightened(0.15)], [0.84, 0.01, trim], [0.84, 0.01, q.deep], [0.0, 0.02, q.cape]])
		Tailor.jewel(b, spot + turn * Vector3(0, 0.002, 0.018), turn, Vector3(0.017, 0.024, 0.012) * k, q.gem, trim, "square" if g < 19 else "star")
	if g >= 15:
		for k in 3:
			var a: float = deg_to_rad(20.0 - 32.0 * k)
			var dir: Vector3 = Vector3(side * cos(a), sin(a) + 0.1, -0.3 + 0.16 * k)
			F.crystal(b, at + Vector3(side * 0.07, 0.0 - 0.018 * k, -0.02 + 0.02 * k) * size, dir, 0.11 - 0.018 * k, 0.017, q.roof if g != 18 else trim, (q.gem as Color).lightened(0.35) if g != 18 else Color("fffbe6"))


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var blue: Color = q.cape
	var r := Vector2(0.14, 0.114)
	# The coat's skirt under the plates.
	if g < 4:
		for deg in [40.0, 90.0, 140.0, 180.0, 220.0, 270.0, 320.0]:
			K.leaf(b, deg, r, 0.082, 0.1 + 0.008 * g, 0.105, [blue.darkened(0.12), blue, blue.darkened(0.16)], blue.darkened(0.35), "straight", 9.0, 0.02, 0.005)
	else:
		var tail: float = K.step(g, [[4, 0.18], [7, 0.2], [9, 0.22], [12, 0.235], [15, 0.245]])
		for deg in [110.0, 146.0, 180.0, 214.0, 250.0]:
			K.leaf(b, deg, r * 0.97, 0.082, tail, 0.108, [q.deep, blue.darkened(0.1), blue], trim, "straight", 8.0, 0.045, 0.006)
	# Tassets: courses of plate stepped over the hips like ramparts, open at the front.
	var rows: int = K.step(g, [[0, 0], [1, 1], [2, 2], [4, 3], [10, 4]])
	var grow: float = K.step(g, [[0, 0.0], [4, 0.006], [9, 0.01], [15, 0.015], [19, 0.02]])
	for side in [-1.0, 1.0]:
		for k in range(rows - 1, -1, -1):
			var y := 0.088 - 0.036 * k
			var w := 0.142 + (0.011 + grow * 0.3) * k
			var tone := plate.lightened(0.1 - 0.05 * k)
			var from: float = 24.0 + 3.0 * k
			var to: float = 132.0 - 6.0 * k
			K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(y, w, w * 0.84, -0.008), Vector4(y - 0.032, w + 0.014 + grow, (w + 0.014 + grow) * 0.86, -0.008), Vector4(y - 0.032, w + 0.017 + grow, (w + 0.017 + grow) * 0.86, -0.008), Vector4(y - 0.042, w + 0.016 + grow, (w + 0.016 + grow) * 0.86, -0.008)],
				[tone.darkened(0.18), tone.lightened(0.12), trim if g >= 4 else tone.darkened(0.25), trim.darkened(0.12) if g >= 4 else tone.darkened(0.3)], from if side > 0.0 else -to, to if side > 0.0 else -from, 8)
		if g >= 9:
			# A ward shield on either hip.
			var turn := Basis(Vector3.UP, side * 1.25) * Basis(Vector3.RIGHT, -0.2)
			var spot := turn * Vector3(0, 0.0, 0.178 + grow) + Vector3(0, 0.05, -0.008)
			K.board(b, spot, turn, K.outline([Vector2(0, 0.036), Vector2(0.03, 0.036), Vector2(0.03, -0.012), Vector2(0, -0.04)]), [[1.2, 0.0, trim.darkened(0.1)], [1.0, 0.008, trim.lightened(0.15)], [0.8, 0.008, q.deep], [0.0, 0.016, blue]])
			Tailor.jewel(b, spot + turn * Vector3(0, 0, 0.014), turn, Vector3(0.013, 0.018, 0.009), q.gem, null, "square")
	# The gate cloth in front, with the castle.
	var bib: float = K.step(g, [[0, 0.11], [4, 0.17], [7, 0.19], [10, 0.205], [15, 0.215]])
	K.leaf(b, 0.0, r, 0.084, bib, 0.09, [blue, blue, (q.deep as Color).lerp(blue, 0.35)], trim if g >= 3 else blue.darkened(0.35), "straight" if g < 10 else "point", 5.0, 0.012, 0.0065)
	if g >= 3:
		F.mark(b, Vector3(0, 0.084 - bib * 0.6, 0.139), Basis(Vector3.RIGHT, -0.09), 0.026, trim)
	var strap := LEATHER if g < 9 else (q.dark as Color)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.112, 0.14, 0.114, -0.008), Vector4(0.103, 0.148, 0.123, -0.008), Vector4(0.103, 0.148, 0.123, -0.008), Vector4(0.073, 0.149, 0.124, -0.008), Vector4(0.073, 0.149, 0.124, -0.008), Vector4(0.064, 0.145, 0.119, -0.008)],
		[trim, trim, strap, strap.darkened(0.12), trim, trim.darkened(0.15)] if g >= 4 else [strap.darkened(0.1), strap, strap, strap, strap, strap.darkened(0.2)], -180.0, 180.0, 18)
	if g < 4:
		F.block(b, Vector3(0, 0.068, 0.114), Basis.IDENTITY, Vector3(0.05, 0.042, 0.012), plate.lightened(0.1))
		F.block(b, Vector3(0, 0.077, 0.121), Basis.IDENTITY, Vector3(0.026, 0.022, 0.01), strap)
	else:
		K.board(b, Vector3(0, 0.088, 0.116), Basis.IDENTITY, K.outline([Vector2(0, 0.034), Vector2(0.036, 0.024), Vector2(0.036, -0.024), Vector2(0, -0.034)]), [[1.0, 0.0, trim.darkened(0.12)], [0.8, 0.009, trim.lightened(0.15)], [0.62, 0.009, trim], [0.62, 0.009, q.deep], [0.0, 0.012, q.cape]])
		Tailor.jewel(b, Vector3(0, 0.088, 0.127), Basis.IDENTITY, Vector3(0.022, 0.022, 0.012), q.gem, null, "square")


## The mural crown: an iron band, cheek guards beside the face, battlements, a gatehouse
## over the brow, then towers and spires round the head.
static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-6.0))
	var at := Vector3(0, 0.2, -0.014)
	var band: float = K.step(g, [[0, 0.013], [2, 0.016], [4, 0.019], [9, 0.022], [15, 0.024]])
	var iron := plate if g < 4 else trim
	K.shell(b, at, tilt, [Vector4(band, 0.187, 0.181, 0), Vector4(band * 0.55, 0.194, 0.188, 0), Vector4(band * 0.55, 0.193, 0.187, 0), Vector4(-band * 0.55, 0.194, 0.188, 0), Vector4(-band * 0.55, 0.195, 0.189, 0), Vector4(-band, 0.188, 0.182, 0)],
		[iron.lightened(0.2), iron, plate.lightened(0.15), plate.darkened(0.06), iron, iron.darkened(0.2)], -180.0, 180.0, 24)
	var brow := at + tilt * Vector3(0, 0, 0.188)
	if g < 2:
		if g == 0:
			K.boss(b, brow, tilt, 0.02, 0.012, trim)
		else:
			F.block(b, brow + tilt * Vector3(0, -0.02, 0.0), tilt, Vector3(0.05, 0.05, 0.014), plate.lightened(0.15), 0.7)
			K.boss(b, brow + tilt * Vector3(0, 0.004, 0.008), tilt, 0.012, 0.008, trim)
		return
	# Cheek guards.
	var cheek: float = K.step(g, [[2, 0.075], [4, 0.095], [7, 0.105], [10, 0.115], [15, 0.122]])
	for side in [-1.0, 1.0]:
		var a: float = deg_to_rad(82.0) * side
		var turn := tilt * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.06)
		Tailor.panel(b, at + tilt * Vector3(sin(a) * 0.194, 0.004, cos(a) * 0.188), turn, cheek, 0.078, [plate.lightened(0.15), plate, plate.darkened(0.08)], trim, "point", 0.004, 0.12, 0.004, side * -0.02, 0.006, false, 5)
		K.boss(b, at + tilt * Vector3(sin(a) * 0.196, 0.0, cos(a) * 0.19), tilt * Basis(Vector3.UP, a), 0.024 if g < 7 else 0.028, 0.014, trim, 10)
		if g >= 7:
			Tailor.jewel(b, at + tilt * Vector3(sin(a) * 0.212, 0.0, cos(a) * 0.2), tilt * Basis(Vector3.UP, a), Vector3(0.018, 0.018, 0.01), q.gem, null, "square")
	if g < 4:
		F.block(b, brow + tilt * Vector3(0, -0.016, -0.002), tilt, Vector3(0.046, 0.05, 0.014), plate.lightened(0.2), 0.8)
		return
	# Battlements round the band.
	var tall: float = K.step(g, [[4, 0.022], [6, 0.028], [9, 0.034], [11, 0.038], [15, 0.042], [19, 0.046]])
	F.battlement(b, at + tilt * Vector3(0, band * 0.8, 0), tilt, Vector2(0.186, 0.18), 14, Vector3(0.05, tall, 0.013), trim if g < 10 else plate.lightened(0.05), 13.0, 347.0, 4.0, 0.92)
	# The gatehouse.
	var gate: float = K.step(g, [[4, 0.03], [6, 0.036], [9, 0.042], [11, 0.046], [13, 0.05], [15, 0.054], [19, 0.058]])
	F.mark(b, brow + tilt * Vector3(0, gate * 0.72, 0.002), tilt, gate, trim if g >= 10 else plate.lightened(0.15), q.gem)
	if g < 7:
		return
	# Towers at the temples, then all round: 2, 4 and up.
	var spots: Array = K.step(g, [[7, [90.0]], [9, [62.0]], [11, [58.0, 122.0]], [13, [42.0, 84.0, 138.0]], [15, [38.0, 78.0, 128.0]], [19, [36.0, 72.0, 110.0, 150.0]]])
	var r: float = K.step(g, [[7, 0.02], [11, 0.021], [15, 0.022], [19, 0.023]])
	for i in spots.size():
		var s: float = 1.0 - 0.12 * i
		for side in [-1.0, 1.0]:
			var a: float = deg_to_rad(float(spots[i])) * side
			var root := at + tilt * Vector3(sin(a) * 0.182, band * 0.6, cos(a) * 0.176)
			var lean := tilt * Basis(Vector3(cos(a), 0, -sin(a)), 0.1)
			if g == 15:
				F.crystal(b, root, lean.y, (0.13 - 0.02 * i), 0.024, q.cape, (q.gem as Color).lightened(0.35))
				F.crystal(b, root + Vector3(cos(a) * 0.02, 0, -sin(a) * 0.02), lean * Vector3(0.25 * side, 1, 0), 0.075 - 0.01 * i, 0.016, plate, trim)
				continue
			var roof: float = K.step(g, [[7, 0.034], [9, 0.042], [11, 0.05], [13, 0.058], [17, 0.064], [18, 0.07], [19, 0.076]])
			F.spire(b, root, lean * Basis(Vector3.UP, a), r * s, 0.044 * s + 0.001 * g, plate.lightened(0.08), trim, q.gem, roof * s, q.roof)
	# The spire over the gate, a pennant flying from it.
	if g >= 10:
		var h: float = K.step(g, [[10, 0.05], [12, 0.062], [15, 0.075], [18, 0.085], [19, 0.1]])
		var top := brow + tilt * Vector3(0, gate * 1.6, -0.012)
		if g == 15:
			F.crystal(b, top - tilt * Vector3(0, 0.02, 0), tilt * Vector3(0, 1, -0.1), 0.12, 0.024, q.cape, Color("f4feff"))
		else:
			F.spire(b, top - tilt * Vector3(0, 0.018, 0.006), tilt, 0.022, 0.03, plate.lightened(0.08), trim, q.gem, h, q.roof)
	if g == 19:
		# The star of the four quarters stands behind the crown.
		var hub := at + Vector3(0, 0.15, -0.165)
		K.arc(b, hub, tilt, 0.13, 0.026, 0.012, -180.0, 180.0, trim, 20)
		for k in 8:
			var a := TAU * k / 8.0
			var dir := tilt * Vector3(sin(a), cos(a), 0)
			for face in [1.0, -1.0]:
				K.tuft(b, hub + dir * (0.125 if k % 2 == 0 else 0.11), dir, tilt * Vector3(0, 0, face), 0.16 if k % 2 == 0 else 0.09, 0.05, q.cape if k % 2 == 0 else trim, q.gem if k % 2 == 0 else trim.lightened(0.45), 0.0, 0.0, false, 2)
	if g == 18:
		# A nimbus of gold rays behind the crown.
		for k in 9:
			var a := deg_to_rad(-72.0 + 18.0 * k)
			K.tuft(b, at + Vector3(sin(a) * 0.17, 0.05 + cos(a) * 0.1, -0.15), Vector3(sin(a), cos(a), -0.25).normalized(), Vector3(0, 0.2, 1).normalized(), 0.13 if k % 2 == 0 else 0.09, 0.034, trim, q.gem if k % 2 == 0 else trim.lightened(0.5), 0.0, 0.0, false, 3)


## Massive greaves: a drum of plate with a parapet at the knee and a broad steel foot.
static func _boots(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	if g <= 1:
		var hide := LEATHER.lightened(0.06)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.0, 0.064, 0.068, 0), Vector4(-0.018, 0.069, 0.073, 0), Vector4(-0.04, 0.064, 0.068, 0)], [hide.lightened(0.1), hide, hide.darkened(0.25)], -180.0, 180.0, 10)
		if g == 1:
			K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.024, 0.064, 0.072, 0.002), Vector4(-0.105, 0.058, 0.066, 0.002)], [plate.lightened(0.15), plate.darkened(0.1)], -70.0, 70.0, 6)
		return
	var wide: float = K.step(g, [[2, 0.0], [4, 0.004], [9, 0.007], [15, 0.01]])
	var rim := trim if g >= 4 else plate.darkened(0.25)
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.012, 0.068 + wide, 0.074 + wide, 0.002), Vector4(-0.006, 0.07 + wide, 0.076 + wide, 0.002), Vector4(-0.006, 0.065 + wide, 0.071 + wide, 0.002), Vector4(-0.052, 0.062 + wide, 0.069 + wide, 0.002), Vector4(-0.1, 0.066 + wide, 0.073 + wide, 0.002), Vector4(-0.1, 0.069 + wide, 0.076 + wide, 0.002), Vector4(-0.116, 0.07 + wide, 0.077 + wide, 0.002)],
		[rim.lightened(0.1), rim, plate.lightened(0.2), plate.lightened(0.04), plate.darkened(0.1), rim, rim.darkened(0.12)], -150.0, 150.0, 14, [[0.0, -0.05, 12.0, 0.05, 0.007]])
	if g < 4:
		return
	# The steel foot in two courses.
	for k in 2:
		K.dome(b, Vector3(0, -0.168, 0.02 + 0.03 * k), Basis.IDENTITY, Vector3(0.062 - 0.006 * k, 0.05 - 0.008 * k, 0.082 - 0.008 * k), 100.0, 72.0, 4.0, [plate.lightened(0.15 - 0.1 * k), plate], trim, 0.0, 0.0, 8, 2, 0.24)
	if g < 7:
		K.boss(b, Vector3(0, -0.002, 0.08), Basis.IDENTITY, 0.02, 0.012, trim, 8)
		return
	F.battlement(b, Vector3(0, 0.01, 0.002), Basis.IDENTITY, Vector2(0.066 + wide, 0.072 + wide), 7, Vector3(0.025, 0.016 + 0.0006 * g, 0.01), trim if g < 10 else plate.lightened(0.1), -128.0, 128.0, 6.0)
	Tailor.jewel(b, Vector3(0, -0.004, 0.078 + wide), Basis.IDENTITY, Vector3(0.02, 0.022, 0.012), q.gem, trim, "square")
	if g >= 12:
		# A buttress outside each calf.
		var n: int = K.step(g, [[12, 1], [15, 2], [18, 3]])
		for s in [-1.0, 1.0]:
			for k in n:
				if q.ice:
					F.crystal(b, Vector3(s * 0.066, -0.03 - 0.026 * k, -0.01), Vector3(s * 0.7, 0.75 - 0.2 * k, -0.5), 0.075 - 0.01 * k, 0.012, q.roof if g != 18 else trim, (q.gem as Color).lightened(0.3))
				else:
					K.tuft(b, Vector3(s * 0.066, -0.05, -0.006), Vector3(s * 0.6, 0.8, -0.5).normalized(), Vector3(s, 0, 0.6).normalized(), 0.08, 0.034, trim, trim.lightened(0.35))


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.005, q.trim)
	F.block(b, Vector3(0, -0.009, 0.026), Basis.IDENTITY, Vector3(0.022, 0.018, 0.008), q.plate)
	if int(q.g) >= 7:
		F.battlement(b, Vector3(0, 0.008, 0.026), Basis.IDENTITY, Vector2(0.008, 0.0), 2, Vector3(0.006, 0.006, 0.007), q.trim, -180.0, 180.0)
	Tailor.jewel(b, Vector3(0, 0, 0.03), Basis.IDENTITY, Vector3(0.012, 0.012, 0.009), q.gem, q.trim, "square")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var z := 0.006 if g < 6 else 0.018
	StarGearArt._line(b, [Vector3(-0.076, 0.085, 0.07 + z), Vector3(-0.04, 0.056, 0.114 + z), Vector3(0, 0.046, 0.122 + z), Vector3(0.04, 0.056, 0.114 + z), Vector3(0.076, 0.085, 0.07 + z)], 0.0042, q.trim)
	F.mark(b, Vector3(0, 0.042, 0.124 + z), Basis.IDENTITY, 0.018 + 0.0004 * g, q.trim, q.gem)
