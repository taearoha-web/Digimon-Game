extends RefCounted
## The shaman's wings: a spirit bird's. Feathers of teal spirit fire hang from an arm of
## bone and horn, a fox-fire orb glows at the wrist. ★100: a second tier of jade feathers,
## antler tines along the arm, burning tips, a moon-ringed spirit orb and strings of beads.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Rig := preload("res://characters/regalia/wings/wing_line.gd")
const DEEP := Color("0e4f56")
const TEAL := Color("22a59a")
const MINT := Color("a6ffe2")
const FIRE := Color("5affd0")
const BONE := Color("f7ecd2")
const GOLD := Color("f2c25c")
const PLUM := Color("5a3a86")


static func draw(b: Dictionary, star: bool) -> void:
	var rim: Variant = GOLD if star else null
	var n := 9 if star else 7
	for k in n:
		var u := float(k) / (n - 1)
		var root: Vector3 = Rig.arm(lerpf(1.0, 0.3, u)) + Vector3(0, 0, -0.012 * k)
		var deg := lerpf(38.0 if star else 50.0, 176.0, u)
		var long := (1.66 if star else 1.38) * (0.8 + 0.28 * sin(PI * (0.2 + 0.62 * u)))
		# A dark quill feather, its end a tongue of fire.
		Tailor.panel(b, root, Rig.aim(deg), long * 0.86, 0.33, [DEEP, TEAL, TEAL.lerp(MINT, 0.55)], rim, "leaf", 0.04, 0.12, 0.02, 0.07 if k % 2 == 0 else 0.03, 0.015, false, 6)
		Weaver.flame(b, root + Rig.toward(deg) * long * 0.56 + Vector3(0, 0, 0.026), Rig.aim(deg + 180.0), long * (0.5 if star else 0.4), 0.17, [FIRE.darkened(0.1), MINT, Color("f0fff8")], 0.06 if k % 2 == 0 else -0.04)
	var m := 7 if star else 5
	for k in m:
		var u := float(k) / (m - 1)
		var root: Vector3 = Rig.arm(lerpf(0.98, 0.1, u)) + Vector3(0, 0, 0.035)
		Tailor.panel(b, root, Rig.aim(lerpf(56.0, 182.0, u)), (0.84 if star else 0.62) * (1.0 - 0.2 * absf(u - 0.4)), 0.29, [PLUM, TEAL, MINT] if star else [TEAL, MINT], rim, "round" if star else "leaf", 0.03, 0.14, 0.012, 0.03, 0.013, false, 5)
	if star:
		# A white ruff of small feathers over the coverts.
		for k in 7:
			var u := float(k) / 6.0
			Tailor.panel(b, Rig.arm(lerpf(0.95, 0.06, u)) + Vector3(0, 0, 0.075), Rig.aim(lerpf(62.0, 184.0, u)), 0.4, 0.23, [BONE, Color("ffffff")], null, "leaf", 0.03, 0.16, 0.012, 0.0, 0.0, false, 4)
	# The arm: bone swelling at the joints, a horn past the hand.
	var line := []
	var radii := []
	for k in 13:
		var u := k / 12.0
		line.append(Rig.arm(u) + Vector3(0, 0, 0.07))
		radii.append(0.05 + 0.028 * pow(absf(cos(u * PI * 1.5)), 2.0))
	line.append_array([Rig.arm(1.0) + Vector3(0.2, 0.2, 0.06), Rig.arm(1.0) + Vector3(0.24, 0.48, 0.05)])
	radii.append_array([0.045, 0.002])
	Tailor.horn(b, line, radii, [BONE.darkened(0.2), BONE, BONE, GOLD if star else TEAL], false, 7)
	if star:
		for k in 4:
			var u := 0.22 + 0.2 * k
			var root: Vector3 = Rig.arm(u) + Vector3(-0.02, 0.03, 0.07)
			var out := Vector3(-0.72 + 0.1 * k, 0.7, 0).normalized()
			var tall := 0.3 + 0.06 * k
			Tailor.horn(b, Tailor.curve([root, root + out * tall * 0.55 + Vector3(-0.03, 0, 0), root + out * tall + Vector3(0.05, 0.08, 0)], 3), [0.042, 0.04, 0.036, 0.03, 0.022, 0.012, 0.001], [BONE.darkened(0.1), BONE, GOLD], false, 6)
	var wrist: Vector3 = Rig.arm(0.68) + Vector3(0, 0, 0.1)
	var size := 0.17 if star else 0.13
	Weaver.orb(b, wrist, size, FIRE, true, 12)
	Weaver.ring(b, wrist, Basis.IDENTITY, size * 1.28, 0.035, GOLD, false, 0.0, 360.0, 18)
	for k in (6 if star else 4):
		var a := TAU * k / (6.0 if star else 4.0) + PI * 0.25
		Tailor.panel(b, wrist + Vector3(sin(a), cos(a), 0) * size * 1.25 + Vector3(0, 0, 0.01), Basis(Vector3.BACK, PI - a), size * 1.1, size * 0.8, [GOLD, BONE], null, "flame", 0.0, 0.18, 0.02, 0.02, 0.0, false, 4)
	# Charms swinging under the arm.
	for k in (3 if star else 1):
		var root: Vector3 = Rig.arm(0.2 + 0.2 * k) + Vector3(0, -0.02, 0.13)
		for i in 3:
			Weaver.orb(b, root - Vector3(0, 0.1 + 0.095 * i, 0), 0.045 - 0.004 * i, GOLD if i % 2 == 0 else FIRE, i % 2 == 1, 7)
		Tailor.panel(b, root - Vector3(0, 0.36, 0), Basis.IDENTITY, 0.3, 0.13, [BONE, PLUM], null, "leaf", 0.0, 0.14, 0.01, 0.0, 0.0, false, 4)


static func clasp(b: Dictionary, star: bool) -> void:
	# A small horned mask.
	var turn := Basis(Vector3.UP, PI)
	Tailor.panel(b, Vector3(0, 0.12, -0.05), turn, 0.26, 0.22, [BONE, BONE.darkened(0.12)], GOLD, "leaf", 0.0, 0.16, 0.02, 0.0, 0.014, false, 5)
	Tailor.jewel(b, Vector3(0, 0.03, -0.1), turn, Vector3(0.07, 0.09, 0.05), FIRE, GOLD, "drop")
	for s: float in [-1.0, 1.0]:
		var tall := 0.24 if star else 0.17
		Tailor.horn(b, Tailor.curve([Vector3(s * 0.05, 0.08, -0.04), Vector3(s * 0.2, 0.12, -0.03), Vector3(s * 0.24, 0.12 + tall, -0.03)], 3), [0.045, 0.044, 0.04, 0.033, 0.025, 0.014, 0.001], [GOLD, BONE], false, 6)
