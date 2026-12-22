extends RefCounted
## The Dark Lord's great pairs above 100 stars, spread over his capes:
##   dragon   the black dragon emperor's: gold-spined fingers ending in long claws, a skin of
##            abyss violet hemmed in jade and gold, raven pinions fanning out behind every
##            scallop, jade scales down the arm and a gold dragon's head at the wrist
##   eclipse  the eclipse king's (★500): great onyx feathers over violet ones, a crescent at
##            each wrist, and between the wings a black sun in its corona of gold (sun)
## Each draws the right-hand wing: the shoulder at the origin, out along +x, the rear -z.
const V := preload("res://characters/regalia/wings/vane.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f7c64c")
const PALE := Color("fff0b8")
const JADE := Color("22c48c")
const ELBOW := Vector3(0.46, 0.34, -0.03)
const WRIST := Vector3(0.78, 0.98, -0.07)
## The claws' tips from the leading finger down, how far the skin runs along each.
const TIPS := [Vector3(1.12, 2.45, -0.06), Vector3(2.05, 2.1, -0.08), Vector3(2.62, 1.14, -0.08), Vector3(2.42, 0.02, -0.06), Vector3(1.66, -0.78, -0.02)]
const HIP := Vector3(0.24, -0.74, 0.02)


static func dragon(b: Dictionary) -> void:
	var lines := []
	for k in TIPS.size():
		lines.append(_line(WRIST, TIPS[k], 0.13 if k < 3 else 0.06))
	lines.append(Tailor.curve([WRIST, ELBOW + Vector3(0.02, -0.1, 0.02), HIP], 4))
	var abyss := [Color("120a22"), Color("3c1c86"), Color("7a3ce0")]
	for k in TIPS.size():
		V.skin(b, lines[k], lines[k + 1], abyss, JADE, GOLD, 0.2 if k < TIPS.size() - 1 else 0.12, 0.08, 0.0, 0.86)
		if k == TIPS.size() - 1:
			break
		# A raven's pinion behind every scallop, and a vein of jade light down the skin.
		var mid := V.on(lines[k], 0.86).lerp(V.on(lines[k + 1], 0.86), 0.5)
		var dir := (mid - WRIST).normalized()
		var span := mid.distance_to(WRIST)
		var sway := 0.12 * span
		V.vane(b, WRIST + dir * span * 0.5 - REAR * 0.17, dir, span * 0.72, [0.15, 0.2, 0.19, 0.12, 0.0], [Color("120a22"), Color("1c1038"), Color("8a5cf0")], GOLD, 0.03, 0.03, 0.0)
		V.vane(b, WRIST + dir * span * 0.3 - REAR * 0.02, dir, span * 0.42, [0.0, 0.045, 0.028, 0.0], [Color("7dffd0"), Color("b8ffe6")], null, 0.0, 0.03, sway * 0.0, true)
	# Two tail blades under the hip.
	for k in 2:
		V.vane(b, Vector3(0.34 - 0.12 * k, -0.24, 0.05), V.way(-66.0 - 19.0 * k), 1.12 - 0.16 * k, [0.1, 0.14, 0.13, 0.08, 0.0], [Color("120a22"), Color("3c1c86"), Color("8a5cf0")], GOLD, 0.026, 0.03)
	for k in TIPS.size():
		_claw(b, lines[k], 1.0 if k == 0 else 0.86)
	_arm(b, 0.095, Color("1a1030"), Color("4a2a9a"))
	# Jade scales over the arm and the roots of the fingers.
	for row in 2:
		var n := 6 - row
		for k in n:
			var u := float(k) / (n - 1)
			var at := V.on([Vector3(0.04, 0.02, 0), ELBOW, WRIST], lerpf(1.0, 0.04, u)) + REAR * (0.1 + 0.035 * row + 0.004 * k)
			var long := (0.52 if row == 0 else 0.34) * (1.0 - 0.18 * u)
			V.vane(b, at, V.way(lerpf(8.0, -98.0, pow(u, 0.8))), long, [0.1, 0.15, 0.13, 0.0], [Color("0a4a38"), JADE, Color("8ef0c8")] if row == 0 else [Color("241046"), Color("6a3cd0")], GOLD, 0.02, 0.05)
	# Spines along the leading edge.
	for k in 4:
		var u := 0.2 + 0.2 * k
		var at := V.on([Vector3.ZERO, ELBOW, WRIST], u) + REAR * 0.02
		var up := Vector3(-0.78, 0.62, 0) if u < 0.5 else Vector3(-0.92, 0.36, 0)
		Tailor.horn(b, [at, at + up * 0.17, at + up * 0.25 + Vector3(0.0, 0.12, 0)], [0.06, 0.04, 0.0], [GOLD.darkened(0.1), GOLD, PALE], false, 5)
	var p := DragonGearArt.palette("darklord")
	DragonGearArt._head(b, p, WRIST + Vector3(-0.02, 0.1, -0.1), Vector3(-0.2, 0.95, -0.2), Vector3(-0.35, 0.1, -0.9), 0.27)
	Tailor.jewel(b, WRIST + REAR * 0.2 + Vector3(0.05, -0.12, 0), Cuts.facing(180.0), Vector3(0.12, 0.15, 0.07), Color("b46bff"), GOLD)


static func _line(from: Vector3, to: Vector3, bow: float) -> Array:
	var out := []
	for k in 7:
		out.append(V.bent(from, to, bow, k / 6.0))
	return out


## A finger's gold spine and, beyond the skin, its claw.
static func _claw(b: Dictionary, line: Array, wide: float) -> void:
	var path := []
	for u: float in [0.0, 0.3, 0.6, 0.84, 0.88, 1.0, 1.08]:
		path.append(V.on(line, u) + REAR * 0.03)
	var side := [0.05, 0.05, 0.042, 0.034, 0.066, 0.034, 0.0].map(func(w: float) -> float: return w * wide)
	Cuts.blade(b, path, side, side, 0.075 * wide, [GOLD.lightened(0.35), GOLD.lightened(0.25), PALE], [GOLD.darkened(0.22), GOLD.darkened(0.08), GOLD], REAR)


static func _arm(b: Dictionary, fat: float, dark: Color, light: Color) -> void:
	var joints := [Vector3(-0.04, -0.02, 0.02), ELBOW, WRIST]
	for k in 2:
		var from: Vector3 = joints[k]
		var to: Vector3 = joints[k + 1]
		Tailor.horn(b, [from, from.lerp(to, 0.5), to], [fat, fat * 0.88, fat], [dark, light, dark], false, 7)
		var at := from.lerp(to, 0.36)
		var along := (to - from).normalized() * 0.045
		Tailor.horn(b, [at - along, at - along * 0.6, at + along * 0.6, at + along], [fat, fat * 1.3, fat * 1.3, fat], [GOLD.darkened(0.1), GOLD.lightened(0.25), GOLD], false, 7)
	Cuts.orb(b, ELBOW, fat * 1.4, GOLD, false)


## The eclipse king's wing.
static func eclipse(b: Dictionary) -> void:
	var sun := Vector3(0.86, 0.82, -0.1)
	var onyx := [Color("0c0818"), Color("241648"), Color("5a38b8")]
	var pearl := Color("fff2cc")
	# The long flight feathers, all round the sun's outer side; shorter violet ones between.
	for k in 9:
		var u := k / 8.0
		var deg := lerpf(100.0, -62.0, u)
		var dir := V.way(deg)
		var long := lerpf(1.86, 1.3, u) + 0.34 * sin(PI * u)
		V.vane(b, sun + dir * 0.26 - REAR * (0.04 + 0.012 * k), dir, long, [0.1, 0.19, 0.225, 0.2, 0.12, 0.0], onyx, GOLD, 0.034, 0.05, 0.16 * (1.0 - u) + 0.05)
		V.vane(b, sun + dir * 0.62 + REAR * 0.03, V.way(deg - 2.4 * (1.0 - u)), long * 0.52, [0.0, 0.034, 0.024, 0.0], [Color("ffd45a"), Color("fff6cf")], null, 0.0, 0.02, 0.05 * (1.0 - u), true)
		if k < 8:
			var half := V.way(deg - 10.0)
			V.vane(b, sun + half * 0.3 - REAR * 0.2, half, long * 0.8, [0.1, 0.18, 0.2, 0.13, 0.0], [Color("2c1a5c"), Color("7a4ee0"), Color("d8c4ff")], pearl, 0.026, 0.02, 0.08)
	# The trailing feathers under the arm.
	for k in 5:
		var u := k / 4.0
		var at := sun.lerp(Vector3(0.12, 0.02, 0), 0.2 + 0.75 * u) - REAR * (0.02 - 0.01 * k)
		V.vane(b, at, V.way(lerpf(-66.0, -94.0, u)), lerpf(1.3, 0.92, u), [0.12, 0.17, 0.18, 0.13, 0.0], onyx, GOLD, 0.03, 0.04, -0.06)
	# Coverts of violet over the roots of the feathers.
	for k in 8:
		var dir := V.way(lerpf(92.0, -84.0, k / 7.0))
		V.vane(b, sun + dir * 0.12 + REAR * (0.05 + 0.004 * k), dir, 0.62, [0.08, 0.14, 0.15, 0.1, 0.0], [Color("120c26"), Color("3a2290"), Color("8a5cf0")], GOLD, 0.022, 0.05)
	_arm(b, 0.085, Color("1a1036"), pearl)
	for k in 4:
		var u := float(k) / 3.0
		V.vane(b, Vector3.ZERO.lerp(sun, 0.12 + 0.6 * u) + REAR * 0.1, V.way(lerpf(-98.0, -40.0, u)), 0.46, [0.08, 0.13, 0.11, 0.0], [GOLD, pearl], Color("d89a2c"), 0.02, 0.04)
	# The crescent at the wrist, an emerald in its arms.
	var rear := Cuts.facing(180.0)
	Weaver.moon(b, sun + REAR * 0.18, rear * Basis(Vector3.BACK, 2.2), 0.3, 0.42, GOLD, false, 130.0, 0.14, PALE, 14)
	Tailor.jewel(b, sun + REAR * 0.18 + Vector3(-0.08, 0.05, 0), rear, Vector3(0.09, 0.11, 0.06), Color("9aff6a"), GOLD)


## The black sun between the wings, over the capelet: its corona, its burning rim, the disc.
static func sun(b: Dictionary) -> void:
	Weaver.star(b, Vector3(0, 0, 0.03), Basis.IDENTITY, 0.42, 16, Color("e09a1e"), false, 0.72, 0.06, 1.36)
	Weaver.star(b, Vector3.ZERO, Basis(Vector3.BACK, PI / 16.0), 0.4, 16, Color("ffd45a"), true, 0.76, 0.05, 1.12)
	var lie := Basis(Vector3.RIGHT, -PI * 0.5)
	Tailor.turn(b, Vector3.ZERO, lie, [Vector2(0.325, 0.04), Vector2(0.27, 0.07)], [Color("fff6cf"), Color("ffe48a")], 24, true)
	Tailor.turn(b, Vector3.ZERO, lie, [Vector2(0.0, 0.13), Vector2(0.17, 0.11), Vector2(0.28, 0.06)], [Color("08050e"), Color("0c0716"), Color("22123e")], 24)
	# The ring's one bright bead, as the shadow slides off.
	Weaver.star(b, Vector3(0.2, 0.22, -0.1), Basis.IDENTITY, 0.13, 8, Color("fffbe6"), true, 0.3, 0.1, 1.5)
