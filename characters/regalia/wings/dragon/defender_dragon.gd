extends RefCounted
## The defender's Dragon God pair, the ice dragon's bulwark: a dragon's wing whose skin is a
## wall of broad shield-scales, course over course, held between gold finger bones that end
## in claws of ice; thick horned arms under jade plates, a shield of frost at the wrist.

const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const REAR := Vector3(0, 0, -1)
const SIZE := 0.735
const TILT := 3.0

const GOLD := Color("f6c04a")
const PALE := Color("fff0b4")
const ABYSS := Color("0b1c4e")
const DEEP := Color("1a4aa8")
const ICE := Color("4fb0f2")
const FROST := Color("d8f6ff")
const JADE := Color("2fc79a")
const JADE_DEEP := Color("0b6152")
const LIGHT := Color("5fe0ff")

const ELBOW := Vector3(0.44, 0.46, -0.03)
const WRIST := Vector3(0.88, 1.0, -0.06)
## Where the finger bones end, from the leading one down, and the hip the last panel runs to.
const TIPS := [Vector3(1.42, 2.02, 0.0), Vector3(2.2, 1.5, 0.05), Vector3(2.42, 0.56, 0.08), Vector3(2.02, -0.42, 0.08), Vector3(1.2, -1.0, 0.05), Vector3(0.3, -0.86, 0.0)]


## The arm's line, 0 the shoulder, 1 the wrist.
static func arm(u: float) -> Vector3:
	return Vector3.ZERO.lerp(ELBOW, u * 2.0) if u < 0.5 else ELBOW.lerp(WRIST, u * 2.0 - 1.0)


## A point of the wing's skin: [param t] 0 the leading finger .. 1 the hip, [param u] 0 the
## arm .. 1 the hem, which the fingers stretch into scallops.
static func skin(t: float, u: float, dip := 0.15) -> Vector3:
	var f := clampf(t, 0.0, 1.0) * (TIPS.size() - 1)
	var i := mini(int(f), TIPS.size() - 2)
	var root := arm(lerpf(1.0, 0.16, smoothstep(0.42, 1.0, t)))
	var hem := (TIPS[i] as Vector3).lerp(TIPS[i + 1], f - i)
	hem = hem.lerp(root, dip * sin(PI * (f - i)))
	return root.lerp(hem, u) + Vector3(0, 0, 0.09 * sin(PI * u))


## One shield-scale lying on the skin round [param t], [param half] wide in t, from [param u0]
## to its point at [param u1]: a rim, a lit and a shaded side to its crease. [param lift]
## off the skin, below zero toward the rear.
static func scale(b: Dictionary, t: float, half: float, u0: float, u1: float, lift: float, ramp: Array, rim: Color) -> void:
	const DOWN := [0.0, 0.4, 0.68, 0.86, 1.0]
	const WIDE := [0.94, 1.0, 0.9, 0.56, 0.0]
	var pts := []
	var cols := []
	var out := signf(lift)
	for r in DOWN.size():
		var v: float = DOWN[r]
		var tone := Tailor.shade(ramp, v)
		var line := []
		for x: float in [-1.0, -0.7, 0.0, 0.7, 1.0]:
			var high := lift + out * 0.055 * (1.0 - absf(x)) * sin(PI * minf(0.25 + v, 1.0))
			line.append(skin(t + x * half * float(WIDE[r]), lerpf(u0, u1, v), 0.1) + Vector3(0, 0, high))
		pts.append(line)
		cols.append([rim, tone.lightened(0.16), tone.lightened(0.06), tone.darkened(0.2), rim.darkened(0.1)])
	K.grid(b, pts, cols, Vector3(0, 0, out))


static func draw(b: Dictionary) -> void:
	_membrane(b)
	var n := TIPS.size() - 1
	for i in n:
		for side: float in [-1.0, 1.0]:
			# The great course at the hem, two shields a panel; the middle course over them.
			for f: float in [0.27, 0.73]:
				scale(b, (i + f) / n, 0.235 / n, 0.5, 1.03, side * 0.03, [DEEP, ICE, Color("a4e0ff")], GOLD)
			scale(b, (i + 0.5) / n, 0.4 / n, 0.2, 0.74, side * 0.07, [ABYSS, DEEP, ICE], PALE)
		var at := skin((i + 0.5) / n, 0.6) + REAR * 0.16
		var way := (skin((i + 0.5) / n, 0.9) - skin((i + 0.5) / n, 0.3)).normalized()
		Weaver.star(b, at, Cuts.aim(-way, REAR), 0.05, 4, LIGHT, true, 0.4, 0.3, 1.0, 1.9)
	_fingers(b)
	_coverts(b)
	_arm(b)
	_frost_shield(b, WRIST + REAR * 0.16, 0.3)


## The skin between the shields: midnight blue, a line of ice light at its hem.
static func _membrane(b: Dictionary) -> void:
	var n := TIPS.size() - 1
	for i in n:
		var pts := []
		var cols := []
		for u: float in [0.0, 0.35, 0.7, 0.95, 0.955, 1.0]:
			var line := []
			var tint := []
			for k in 5:
				line.append(skin((i + k / 4.0) / n, u))
				tint.append(LIGHT if u > 0.952 else ABYSS.lerp(DEEP, u * 0.7))
			pts.append(line)
			cols.append(tint)
		K.grid(b, pts, cols, REAR)


## Gold finger bones, each in a socket that holds a claw of ice; horns on the leading one.
static func _fingers(b: Dictionary) -> void:
	var n := TIPS.size() - 1
	for i in n:
		var path := []
		for u: float in [0.0, 0.3, 0.65, 1.0]:
			path.append(skin(float(i) / n, u) + REAR * 0.075)
		var fat := 1.25 if i == 0 else 1.0
		var side := [0.06, 0.055, 0.045, 0.04].map(func(w: float) -> float: return w * fat)
		Cuts.blade(b, path, side, side, 0.09 * fat, [PALE, GOLD.lightened(0.3)], [GOLD.darkened(0.18), GOLD], REAR)
		var tip: Vector3 = path[3]
		var dir: Vector3 = (path[3] - path[2]).normalized()
		var hook := Vector3(-dir.y, dir.x, 0) * (0.3 if i == 0 else -0.24)
		var long: float = [0.56, 0.46, 0.44, 0.42, 0.34][i]
		Tailor.horn(b, [tip - dir * 0.1, tip - dir * 0.03, tip + dir * 0.05], [0.045 * fat, 0.095 * fat, 0.07 * fat], [GOLD.darkened(0.12), PALE, GOLD], false, 6)
		var claw := Tailor.curve([tip, tip + dir * long * 0.5 + hook * long * 0.12, tip + (dir + hook) * long], 2)
		var wide := [0.07, 0.09, 0.07, 0.045, 0.0].map(func(w: float) -> float: return w * fat)
		Cuts.blade(b, claw, wide, wide, 0.07 * fat, [Color.WHITE], [LIGHT.lightened(0.25), LIGHT, FROST], REAR, true)
	for k in 3:
		var at := skin(0.0, 0.3 + 0.24 * k) + REAR * 0.08
		var up := Vector3(-0.8, 0.6, 0)
		Tailor.horn(b, [at, at + up * 0.16, at + up * 0.24 + Vector3(0.03, 0.1, 0)], [0.06, 0.04, 0.0], [ICE, FROST], false, 5)


## Jade plates fanned from the arm over the roots of the shields.
static func _coverts(b: Dictionary) -> void:
	for k in 7:
		var u := k / 6.0
		var a := deg_to_rad(lerpf(42.0, 178.0, pow(u, 0.85)))
		var dir := Vector3(sin(a), cos(a), 0)
		var at := arm(lerpf(1.0, 0.1, u))
		var long := 0.6 - 0.12 * u
		for face: Vector3 in [REAR, Vector3.BACK]:
			Tailor.panel(b, at + face * (0.13 + 0.006 * k), Cuts.aim(dir, face), long, 0.36, [JADE_DEEP, JADE, Color("a8f8dc")], GOLD, "shield", 0.0, 0.16, 0.0, 0.0, 0.026, false, 4)


## The arm: a limb of dark ice in gold bands, great horns along its ridge.
static func _arm(b: Dictionary) -> void:
	var path := []
	var fat := []
	for k in 7:
		path.append(arm(k / 6.0) + REAR * 0.1)
		fat.append(lerpf(0.13, 0.11, k / 6.0))
	Tailor.horn(b, path, fat, [ABYSS, DEEP, ICE], false, 8)
	for u: float in [0.08, 0.5, 0.78]:
		var at := arm(u) + REAR * 0.1
		var way := (arm(u + 0.02) - arm(u - 0.02)).normalized() * 0.055
		Tailor.horn(b, [at - way, at - way * 0.7, at + way * 0.7, at + way], [0.12, 0.165, 0.165, 0.12], [GOLD.darkened(0.12), PALE, GOLD], false, 8)
	for k in 4:
		var u := 0.2 + 0.2 * k
		var at := arm(u) + REAR * 0.1
		var tall := 0.3 + 0.06 * k
		var out := Vector3(-0.72, 0.7, 0)
		Tailor.horn(b, [at + out * 0.05, at + out * tall * 0.6, at + out * tall + Vector3(0.06, 0.14, 0)], [0.085, 0.06, 0.0], [DEEP, ICE, FROST], false, 6)
	# The thumb: the greatest horn, over the wrist.
	var hub := WRIST + REAR * 0.1
	Tailor.horn(b, Tailor.curve([hub, hub + Vector3(-0.16, 0.36, 0), hub + Vector3(-0.06, 0.78, 0)], 3), [0.13, 0.12, 0.105, 0.085, 0.06, 0.032, 0.0], [GOLD, FROST, Color.WHITE], false, 7)


## The keep's shield at the wrist with a star of frost on it, on both faces.
static func _frost_shield(b: Dictionary, at: Vector3, s: float) -> void:
	var line := K.outline([Vector2(0, 1.0), Vector2(0.34, 0.78), Vector2(0.88, 0.92), Vector2(0.84, 0.0), Vector2(0.5, -0.66), Vector2(0, -1.12)], 1)
	for i in line.size():
		line[i] *= s
	for turn: Basis in [Basis(Vector3.UP, PI), Basis.IDENTITY]:
		var on := at + (Vector3.ZERO if turn.z.z < 0.0 else Vector3(0, 0, 0.3))
		K.board(b, on, turn, line, [[1.06, 0.0, GOLD.darkened(0.15)], [0.98, 0.055, PALE], [0.8, 0.055, GOLD], [0.8, 0.045, ABYSS], [0.0, 0.09, DEEP]])
		Weaver.star(b, on + turn.z * 0.1, turn, s * 0.34, 12, LIGHT, true, 0.36, 0.16, 1.9)


## The clasp: a frost star on a gold boss between two horns.
static func clasp(b: Dictionary) -> void:
	var turn := Basis(Vector3.UP, PI)
	for side: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0, -0.02), Vector3(side * 0.18, 0.03, -0.01), Vector3(side * 0.3, 0.0, 0.02)], [0.07, 0.08, 0.05], [GOLD, GOLD.darkened(0.15)], false, 6)
		Tailor.horn(b, [Vector3(side * 0.08, 0.04, -0.18), Vector3(side * 0.18, 0.2, -0.2), Vector3(side * 0.15, 0.36, -0.18)], [0.05, 0.034, 0.0], [ICE, FROST], false, 5)
	_frost_shield(b, Vector3(0, -0.04, -0.2), 0.2)
