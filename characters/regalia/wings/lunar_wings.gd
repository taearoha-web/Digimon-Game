extends RefCounted
## The moon goddess's wings: white swan feathers breaking into violet, sprung from a silver
## crescent. ★100: a great golden moon rises behind the wrist, three tiers of feathers, lit
## veins, moonlight veils and the phases of the moon along the arm.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Rig := preload("res://characters/regalia/wings/wing_line.gd")
const WHITE := Color("ffffff")
const PEARL := Color("e6e2ff")
const VIOLET := Color("a08aff")
const DEEP := Color("5a45c0")
const SILVER := Color("dfe6fb")
const GOLD := Color("ffd98a")
const MOON := Color("fff6d8")


static func draw(b: Dictionary, star: bool) -> void:
	var metal := GOLD if star else SILVER
	var rim: Variant = GOLD if star else null
	var wrist: Vector3 = Rig.arm(0.7)
	if star:
		# Out by the wrist: nearer in, the two rings crossed the hair from behind.
		Weaver.moon(b, wrist + Vector3(0.44, 0.3, -0.15), Basis(Vector3.BACK, 0.55), 0.66, 0.3, GOLD, false, 104.0, 0.06, Color("fff4d0"), 28)
		Weaver.ring(b, wrist + Vector3(0.44, 0.3, -0.15), Basis.IDENTITY, 0.75, 0.035, MOON, true, 0.0, 360.0, 30)
	var n := 9 if star else 8
	for k in n:
		var u := float(k) / (n - 1)
		var root: Vector3 = Rig.arm(lerpf(1.0, 0.28, u)) + Vector3(0, 0, -0.012 * k)
		var deg := lerpf(34.0 if star else 46.0, 178.0, u)
		var long := (1.7 if star else 1.42) * (0.78 + 0.3 * sin(PI * (0.2 + 0.62 * u)))
		Tailor.panel(b, root, Rig.aim(deg), long, 0.31, [WHITE, WHITE, PEARL, VIOLET] if not star else [WHITE, PEARL, VIOLET, DEEP], rim, "leaf", 0.05, 0.13, 0.014, 0.06, 0.013, false, 7)
		if star and k % 2 == 0:
			Tailor.panel(b, root + Rig.toward(deg) * long * 0.42 + Vector3(0, 0, 0.034), Rig.aim(deg), long * 0.5, 0.075, [VIOLET, MOON], null, "leaf", 0.03, 0.05, 0.0, 0.035, 0.0, true, 5)
	for tier in (2 if star else 1):
		var m := 7 if star else 6
		for k in m:
			var u := float(k) / (m - 1)
			var root: Vector3 = Rig.arm(lerpf(0.98, 0.1, u)) + Vector3(0, 0, 0.035 + 0.035 * tier)
			var long := (0.62 if not star else [0.94, 0.52][tier] as float) * (1.0 - 0.2 * absf(u - 0.4))
			Tailor.panel(b, root, Rig.aim(lerpf(52.0, 184.0, u)), long, 0.28 - 0.03 * tier, [WHITE, PEARL] if tier == 0 else [SILVER, WHITE], rim if tier == 0 else null, "leaf", 0.03, 0.15, 0.012, 0.02, 0.011, false, 5)
	var line := []
	var radii := []
	for k in 11:
		line.append(Rig.arm(k / 10.0) + Vector3(0, 0, 0.08))
		radii.append(lerpf(0.07, 0.045, k / 10.0))
	line.append(Rig.arm(1.0) + Vector3(0.16, 0.26, 0.06))
	radii.append(0.002)
	Tailor.horn(b, line, radii, [metal.darkened(0.1), metal, WHITE], false, 7)
	# The crescent at the wrist, its pearl between the horns.
	var seat := wrist + Vector3(-0.02, 0.06, 0.12)
	var size := 0.27 if star else 0.24
	Weaver.moon(b, seat, Basis(Vector3.BACK, 0.55), size, 0.4, metal, false, 108.0, 0.2, WHITE, 18)
	Weaver.orb(b, seat, size * 0.34, MOON, true, 10)
	if not star:
		return
	# The phases along the arm.
	for k in 4:
		var u: float = [0.16, 0.32, 0.48, 0.92][k]
		var at: Vector3 = Rig.arm(u) + Vector3(0, 0, 0.17)
		Weaver.moon(b, at, Basis(Vector3.BACK, 0.8), 0.1, 0.45, GOLD, false, 108.0, 0.22, null, 10)
		Weaver.orb(b, at, 0.042, MOON, true, 7)
	# Two veils of moonlight falling from the arm.
	for k in 2:
		var root: Vector3 = Rig.arm(0.3 + 0.28 * k) + Vector3(0, -0.02, 0.02 + 0.05 * k)
		var fall := 1.5 - 0.1 * k
		Weaver.ribbon(b, Tailor.curve([root, root + Vector3(0.1, -fall * 0.3, 0.06), root + Vector3(-0.02, -fall * 0.65, 0.02), root + Vector3(0.16, -fall, 0.08)], 5), Vector3(1, 0, 0.35), 0.1, 0.2, [WHITE, PEARL, VIOLET], GOLD)


static func clasp(b: Dictionary, star: bool) -> void:
	var metal := GOLD if star else SILVER
	Weaver.moon(b, Vector3(0, 0.03, -0.06), Basis(Vector3.UP, PI), 0.17 if star else 0.14, 0.4, metal, false, 108.0, 0.2, WHITE, 16)
	Weaver.orb(b, Vector3(0, 0.05, -0.08), 0.055, MOON, true, 9)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(s * 0.05, 0.0, -0.02), Vector3(s * 0.17, 0.05, 0.0), Vector3(s * 0.27, 0.05, 0.0)], [0.035, 0.045, 0.035], [metal, metal.darkened(0.12)], false, 6)
