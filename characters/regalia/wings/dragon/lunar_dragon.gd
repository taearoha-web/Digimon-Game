extends RefCounted
## The jade moon dragon's pair (★300, the moon goddess): a deep jade membrane darkening to
## the night at its hem, hung in crescent scallops; its spars end in crescent claws, pearl
## and violet feathers lie over the arm, the moon's phases shine in the panels, and a great
## gold crescent rears its horns behind the pearl at the wrist.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Veil := preload("res://characters/regalia/wings/dragon/membrane.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("ffcb52")
const PEARL := Color("ffffff")
const VIOLET := Color("8a66f2")
const MOON := Color("fff4cc")
const JADE := Color("14a37c")
const SIZE := 0.69
const WING := {
	"arm": [Vector3.ZERO, Vector3(0.44, 0.38, -0.02), Vector3(0.84, 0.96, -0.04)],
	"hip": Vector3(0.26, -0.74, 0.0),
	"tips": [Vector3(1.66, 1.84, 0.0), Vector3(2.24, 1.2, 0.02), Vector3(2.26, 0.36, 0.03), Vector3(1.84, -0.4, 0.03), Vector3(1.12, -0.88, 0.02)],
	"bow": [0.2, 0.16, 0.11, 0.06, 0.03],
	"billow": 0.12,
	"hem": [1.0, 0.86, 0.775, 0.745, 0.775, 0.86, 1.0],
}


static func draw(b: Dictionary) -> void:
	Veil.stretch(b, WING, [Color("c8ffe6"), Color("3fd8a6"), Color("0f9672"), Color("0a6a66"), Color("1d3f86")], Color("7dffd0"), GOLD, Color("0a2440"))
	Veil.bones(b, WING, 0.062, GOLD)
	for i in WING.tips.size():
		_claw(b, i, [0.62, 0.64, 0.6, 0.54, 0.46][i])
		_phase(b, i)
	_arm(b)
	_moon(b, WING.arm[2] + Vector3(0, 0, -0.08))


## A crescent for a claw: a sickle hooked down from the spar's end, gold on its back.
static func _claw(b: Dictionary, i: int, long: float) -> void:
	var at := Veil.spar(WING, i, 0.96)
	var dir := Veil.way(WING, i)
	var side := Vector3(dir.y, -dir.x, 0)
	var path := Tailor.curve([at - dir * 0.08, at + dir * long * 0.42 - side * long * 0.1, at + dir * long * 0.86 + side * long * 0.06, at + dir * long * 1.02 + side * long * 0.42], 3)
	var wide := Cuts.spread([0.1, 0.2, 0.15, 0.0], path.size(), long)
	Cuts.blade(b, path, wide, wide, long * 0.12, [PEARL, Color("eafff6")], [GOLD, GOLD.lightened(0.35)], REAR)


## The phases of the moon, one a panel, from the new to the full.
static func _phase(b: Dictionary, i: int) -> void:
	var at := Veil.on(WING, i, 0.6 if i < 4 else 0.66, 0.5 if i < 4 else 0.42, -0.03)
	if i == 2:
		for z: float in [0.0, 0.06]:
			Tailor.turn(b, at + Vector3(0, 0, z), Basis(Vector3.RIGHT, -PI * 0.5 if z == 0.0 else PI * 0.5), [Vector2(0.0, 0.03), Vector2(0.145, 0.0)], [Color("ffffff"), MOON], 14, true)
		return
	Weaver.moon(b, at + Vector3(0, 0, 0.03), Basis(Vector3.BACK, -0.6 if i < 2 else 2.4), 0.16, [0.34, 0.66, 0.0, 0.66, 0.34][i], MOON, true, 124.0, 0.36, Color.WHITE, 9)


static func _arm(b: Dictionary) -> void:
	# Long feathers of pearl and violet over the roots of the spars, short ones above.
	for row in 2:
		var n := 8 - row
		for k in n:
			var u := float(k) / (n - 1)
			var at := Veil.bone(WING, u * 0.92) + Vector3(0, 0, -0.1 - 0.05 * row - 0.004 * k)
			var deg := lerpf(38.0, -100.0, pow(u, 0.85))
			var dir := Vector3(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)), 0)
			var long := (0.92 if row == 0 else 0.5) * (1.0 - 0.28 * u)
			Cuts.quill(b, at, Cuts.aim(dir, REAR), long, long * (0.32 if row == 0 else 0.44), [PEARL, Color("d9ccff"), VIOLET] if row == 0 else [PEARL, Color("f0ecff")], GOLD, 0.0, 0.0, false, 4)
	for k in 6:
		var u := k / 5.0
		var deg := lerpf(30.0, -100.0, u)
		var dir := Vector3(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)), 0)
		Cuts.quill(b, Veil.bone(WING, u * 0.92) + Vector3(0, 0, 0.09 + 0.004 * k), Cuts.aim(dir, Vector3.BACK), 0.8 * (1.0 - 0.28 * u), 0.27, [PEARL, Color("d9ccff"), VIOLET], GOLD, 0.0, 0.0, false, 4)
	var path := Tailor.curve([WING.arm[0], WING.arm[1], WING.arm[2]], 5)
	var radii := []
	for k in path.size():
		radii.append(lerpf(0.1, 0.08, float(k) / (path.size() - 1)))
	for z: float in [-0.12, 0.0]:
		Tailor.horn(b, path.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)), radii, [GOLD.darkened(0.12), GOLD, GOLD.lightened(0.25)], false, 7)
	# Jade horns along the arm's brow, each a small sickle.
	for k in 5:
		var u := 0.14 + 0.17 * k
		var at := Veil.bone(WING, 1.0 - u) + Vector3(0, 0, -0.05)
		var long := 0.2 + 0.055 * k
		var up := Vector3(-0.8, 0.6, 0)
		var line := Tailor.curve([at, at + up * long * 0.7, at + up * long + Vector3(0.2, 0.34, 0) * long], 3)
		var wide := Cuts.spread([0.2, 0.17, 0.0], line.size(), long)
		Cuts.blade(b, line, wide, wide, long * 0.16, [Color("7df0c4"), PEARL], [JADE, Color("a8f5d4")], REAR)


## The pearl in a crescent whose horns stand over the wing's brow, a jade ring about them.
static func _moon(b: Dictionary, at: Vector3) -> void:
	var lean := Basis(Vector3.BACK, 0.12)
	Weaver.moon(b, at + Vector3(0, 0.1, 0.1), lean, 0.74, 0.3, GOLD, false, 96.0, 0.12, Color("fff2c0"), 22)
	Weaver.ring(b, at + Vector3(0, 0.02, -0.08), Basis.IDENTITY, 0.27, 0.035, GOLD.lightened(0.2), false, 0.0, 360.0, 22)
	Weaver.ring(b, at + Vector3(0, 0.02, -0.06), Basis.IDENTITY, 0.34, 0.045, JADE, false, 0.0, 360.0, 22)
	Weaver.orb(b, at + Vector3(0, 0.02, -0.06), 0.22, MOON, true, 12)
	for spot: Vector3 in [Vector3(-0.06, 0.08, 0.075), Vector3(0.08, 0.0, 0.055), Vector3(-0.03, -0.07, 0.045)]:
		Weaver.orb(b, at + Vector3(spot.x, spot.y + 0.02, -0.06 - sqrt(0.0484 - spot.x * spot.x - spot.y * spot.y) + spot.z * 0.7), spot.z, Color("d8c8ff"), true, 7)


static func clasp(b: Dictionary) -> void:
	var rear := Basis(Vector3.UP, PI)
	Weaver.moon(b, Vector3(0, 0.05, -0.08), rear, 0.25, 0.4, GOLD, false, 104.0, 0.2, Color("fff2c0"), 16)
	Weaver.orb(b, Vector3(0, 0.06, -0.1), 0.09, MOON, true, 10)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, Tailor.curve([Vector3(s * 0.05, 0, -0.03), Vector3(s * 0.18, 0.06, 0.0), Vector3(s * 0.3, 0.04, 0.02)], 3), [0.05, 0.06, 0.07, 0.07, 0.07, 0.065, 0.06], [JADE, GOLD], false, 6)
