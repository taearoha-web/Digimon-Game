extends RefCounted
## The archmage's wings: a comet's fan. Long blades of night silk with starlit tips sweep
## from a gilt arm, a compass star burns at the wrist. ★100: twice the blades in two tiers,
## crystals along the arm, an astrolabe wheeling round the star and a constellation strung
## across the fan.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Rig := preload("res://characters/regalia/wings/wing_line.gd")
const NIGHT := Color("2b2a86")
const BLUE := Color("5a6cf0")
const VIOLET := Color("9a5cf6")
const PALE := Color("d8e2ff")
const LIGHT := Color("8fe6ff")
const GOLD := Color("ffd36a")


static func draw(b: Dictionary, star: bool) -> void:
	var rim: Variant = GOLD if star else Color("d8dcf4")
	# The long blades from hand to elbow.
	var n := 9 if star else 7
	var tips := []
	for k in n:
		var u := float(k) / (n - 1)
		var root: Vector3 = Rig.arm(lerpf(1.0, 0.36, u)) + Vector3(0, 0, -0.012 * k)
		var deg := lerpf(28.0 if star else 40.0, 172.0, pow(u, 0.92))
		var long := (1.62 if star else 1.36) * (0.8 + 0.28 * sin(PI * (0.22 + 0.6 * u)))
		Tailor.panel(b, root, Rig.aim(deg) * Basis(Vector3.UP, 0.12), long, 0.3, [NIGHT, BLUE if k % 2 == 0 else VIOLET, PALE], rim, "point", 0.05, 0.1, 0.03, 0.05, 0.016, false, 6)
		tips.append(root + Rig.toward(deg) * long)
	# The coverts, pale over dark.
	var m := 6 if star else 5
	for k in m:
		var u := float(k) / (m - 1)
		var root: Vector3 = Rig.arm(lerpf(0.98, 0.14, u)) + Vector3(0, 0, 0.035)
		Tailor.panel(b, root, Rig.aim(lerpf(44.0, 178.0, u)), (0.78 if star else 0.62) * (1.0 - 0.22 * absf(u - 0.4)), 0.27, [VIOLET, PALE] if star else [BLUE, PALE], rim, "point", 0.03, 0.1, 0.02, 0.03, 0.013, false, 4)
	if star:
		# Lit slivers between the blades.
		for k in n - 1:
			var u := (k + 0.5) / (n - 1)
			var root: Vector3 = Rig.arm(lerpf(1.0, 0.36, u)) + Vector3(0, 0, -0.07)
			var deg := lerpf(28.0, 172.0, pow(u, 0.92))
			Tailor.panel(b, root + Rig.toward(deg) * 0.7, Rig.aim(deg), 1.02 * (0.8 + 0.28 * sin(PI * (0.22 + 0.6 * u))), 0.12, [VIOLET, LIGHT], null, "leaf", 0.0, 0.05, 0.0, 0.05, 0.0, true, 4)
	# The gilt arm.
	var line := []
	var radii := []
	for k in 11:
		line.append(Rig.arm(k / 10.0) + Vector3(0, 0, 0.06))
		radii.append(lerpf(0.075, 0.045, k / 10.0))
	line.append(Rig.arm(1.0) + Vector3(0.14, 0.3, 0.05))
	radii.append(0.002)
	Tailor.horn(b, line, radii, [GOLD.darkened(0.12), GOLD, Color("fff0c0")], false, 7)
	var wrist: Vector3 = Rig.arm(0.68) + Vector3(0, 0, 0.13)
	var size := 0.34 if star else 0.26
	for z: float in [0.0, -0.22]:
		var turn := Basis.IDENTITY if z == 0.0 else Basis(Vector3.UP, PI)
		Weaver.star(b, wrist + Vector3(0, 0, z), turn, size, 8, GOLD, false, 0.36, 0.16, 1.4)
		Tailor.jewel(b, wrist + Vector3(0, 0, z) + turn * Vector3(0, 0, 0.045), turn, Vector3(size * 0.42, size * 0.42, 0.09), LIGHT, Color("fff0c0"), "oval")
	if not star:
		for k in 3:
			Weaver.star(b, tips[k * 2 + 1], Basis.IDENTITY, 0.08, 4, LIGHT, true, 0.3, 0.22, 1.0, 1.4)
		return
	# The astrolabe round the star.
	Weaver.ring(b, wrist - Vector3(0, 0, 0.1), Basis.IDENTITY, 0.47, 0.03, GOLD, false, 0.0, 360.0, 26)
	Weaver.ring(b, wrist - Vector3(0, 0, 0.1), Basis.from_euler(Vector3(0.9, 0.5, 0)), 0.52, 0.018, Color("fff0c0"), false, 0.0, 360.0, 24)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		Weaver.orb(b, wrist + Vector3(sin(a) * 0.47, cos(a) * 0.47, -0.08), 0.06 if k % 2 == 0 else 0.045, LIGHT if k % 2 == 0 else PALE, true, 8)
	# Crystals standing on the arm.
	for k in 4:
		var u := 0.26 + 0.24 * k
		if k == 2:
			continue
		Weaver.crystal(b, Rig.arm(u) + Vector3(-0.03, 0.03, 0.06), Basis(Vector3.BACK, 0.75 - 0.18 * k), 0.13, 0.4 + 0.05 * k, LIGHT if k % 2 == 0 else VIOLET.lightened(0.25), true, 6, 0.3)
	# The constellation at the blades' tips.
	for k in tips.size():
		Weaver.star(b, tips[k], Basis.IDENTITY, 0.12 if k % 2 == 0 else 0.075, 4, LIGHT if k % 2 == 0 else GOLD.lightened(0.4), true, 0.3, 0.22, 1.0, 1.45)


static func clasp(b: Dictionary, star: bool) -> void:
	Weaver.star(b, Vector3(0, 0.02, -0.06), Basis(Vector3.UP, PI), 0.2 if star else 0.16, 8, GOLD, false, 0.38, 0.2, 1.35)
	Tailor.jewel(b, Vector3(0, 0.02, -0.1), Basis(Vector3.UP, PI), Vector3(0.085, 0.085, 0.05), LIGHT, null, "oval")
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(s * 0.16, 0.07, 0.0), Vector3(s * 0.26, 0.05, 0.0)], [0.045, 0.05, 0.035], [GOLD, GOLD.darkened(0.15)], false, 6)
