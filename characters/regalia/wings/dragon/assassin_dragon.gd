extends RefCounted
## The assassin's Dragon God pair (★300): a shadow dragon's wings. Gold fingers that end in
## black scythes, a night membrane torn along its crimson hem, a scythe for a thumb, jade
## scales and gold horns on the arm, and tails of shadow smoke curling off below.

const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const SIZE := 0.75
const TILT := 0.0
const BEAT := 18.0
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f2b83c")
const JADE := Color("1fae82")
const JADE_LIGHT := Color("9cf5cf")
const INK := Color("0c0714")
const NIGHT := Color("24103c")
const WINE := Color("6e1236")
const CRIMSON := Color("ff2b50")
const EMBER := Color("ff9aa6")

const ELBOW := Vector3(0.5, 0.4, -0.03)
const WRIST := Vector3(0.84, 1.08, -0.06)
## Where the membrane ends on each finger, first finger highest, then its last corner.
const TIPS := [Vector3(1.62, 2.02, -0.1), Vector3(2.3, 1.42, -0.12), Vector3(2.4, 0.5, -0.12), Vector3(1.86, -0.34, -0.1), Vector3(1.0, -0.8, -0.07)]
const HIP := Vector3(0.2, -0.72, -0.02)
## The torn hem: how far each step across a panel falls short of the line between the tips.
const TEARS := [0.0, 0.1, 0.36, 0.06, 0.12, 0.27, 0.05, 0.0]
const AT := [0.0, 0.2, 0.34, 0.42, 0.6, 0.7, 0.78, 1.0]
const ROWS := [0.0, 0.42, 0.74, 0.91, 0.915, 1.0]


static func draw(b: Dictionary) -> void:
	for i in TIPS.size():
		_panel(b, i)
	_root(b)
	for k in 3:
		_smoke(b, k)
	for i in TIPS.size():
		_finger(b, i)
	_arm(b)


static func clasp(b: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var line := Tailor.curve([Vector3(side * 0.04, -0.02, -0.05), Vector3(side * 0.2, 0.12, -0.07), Vector3(side * 0.2, 0.34, -0.05)], 3)
		Tailor.horn(b, line, Cuts.spread([0.06, 0.05, 0.0], line.size(), 1.0), [GOLD.darkened(0.1), GOLD, Color("fff0b8")], false, 5)
		_scythe(b, Vector3(side * 0.06, -0.12, -0.05), Vector3(side * 0.35, -1, 0).normalized(), side, 0.42, 0.1)
	Tailor.jewel(b, Vector3(0, 0, -0.07), Cuts.facing(180.0), Vector3(0.2, 0.28, 0.08), CRIMSON, GOLD, "oval")
	Cuts.blade(b, [Vector3(0, 0.1, -0.15), Vector3(0, 0, -0.17), Vector3(0, -0.1, -0.15)], [0.0, 0.022, 0.0], [0.0, 0.022, 0.0], 0.01, [INK], [INK], REAR)


static func _way(tip: Vector3) -> Vector3:
	return (tip - WRIST).normalized()


## Across to the hero's side of a direction: the way every scythe hooks.
static func _down(dir: Vector3) -> Vector3:
	return Vector3(dir.y, -dir.x, 0)


static func _along(i: int, u: float) -> Vector3:
	var tip: Vector3 = TIPS[i]
	return WRIST.lerp(tip, u) + (Vector3(0, 0, -0.07) - _down(_way(tip)) * 0.07) * sin(PI * u)


## The skin between two fingers (the last: down to the hip), torn at the hem.
static func _panel(b: Dictionary, i: int) -> void:
	var last := i == TIPS.size() - 1
	var pts := []
	var cols := []
	for r in ROWS.size():
		var line := []
		var tint := []
		for k in TEARS.size():
			var t: float = AT[k] if i % 2 == 0 else 1.0 - float(AT[TEARS.size() - 1 - k])
			var u: float = ROWS[r]
			# The tear reaches in from the hem: the root of the skin is whole.
			var reach := u * (1.0 - float(TEARS[k if i % 2 == 0 else TEARS.size() - 1 - k]) * (0.55 if last else 1.0) * smoothstep(0.35, 1.0, u) - 0.04 * sin(PI * t) * u)
			var far := WRIST.lerp(HIP, reach) if last else _along(i + 1, reach)
			line.append(_along(i, reach).lerp(far, t) + Vector3(0, 0, -0.09 * sin(PI * t) * sin(PI * minf(u, 0.95))))
			tint.append(_skin(r, absf(t * 2.0 - 1.0)))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, WRIST + Vector3(0, 0, 4.0))


static func _skin(r: int, side: float) -> Color:
	if r >= 4:
		return CRIMSON
	return ([INK, NIGHT, WINE.lerp(NIGHT, 0.25), Color("b01c46")][r] as Color).darkened(0.35 * pow(side, 3.0))


## The skin from the arm down to the back and the hip.
static func _root(b: Dictionary) -> void:
	var pts := []
	var cols := []
	for r in ROWS.size():
		var line := []
		var tint := []
		for k in 7:
			var s := k / 6.0
			var top := Vector3.ZERO.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(WRIST, s * 2.0 - 1.0)
			var low := Vector3(-0.04, -0.44, 0.02).lerp(HIP, s) + Vector3(0, [0.0, 0.08, 0.24, 0.02, 0.1, 0.2, 0.0][k], 0)
			line.append(top.lerp(low, ROWS[r]) + Vector3(0, 0, -0.05 * sin(PI * s) * sin(PI * float(ROWS[r]))))
			tint.append(_skin(r, 0.0))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, Vector3(0.4, 0, 4.0))


## A finger: a gold spar out to the hem, a collar, and a black scythe hooked down from it.
static func _finger(b: Dictionary, i: int) -> void:
	var path := []
	for u: float in [0.0, 0.35, 0.7, 1.0]:
		path.append(_along(i, u))
	var side := [0.052, 0.056, 0.046, 0.05]
	Cuts.blade(b, path, side, side, 0.09, [GOLD.lightened(0.4)], [GOLD.darkened(0.18)], REAR)
	var dir := _way(TIPS[i])
	var tip: Vector3 = TIPS[i]
	Tailor.horn(b, [tip - dir * 0.09, tip - dir * 0.02, tip + dir * 0.06], [0.05, 0.095, 0.05], [GOLD, GOLD.lightened(0.35), GOLD.darkened(0.1)], false, 6)
	_scythe(b, tip, dir, 1.0, [1.0, 0.95, 0.88, 0.8, 0.68][i], 0.2)
	# A line of blood-light down the skin beside it.
	if i < 4:
		var mid := func(u: float) -> Vector3: return _along(i, u).lerp(_along(i + 1, u), 0.5) + Vector3(0, 0, -0.115 * sin(PI * u))
		Cuts.blade(b, [mid.call(0.2), mid.call(0.4), mid.call(0.62)], [0.0, 0.032, 0.0], [0.0, 0.032, 0.0], 0.012, [EMBER], [CRIMSON], REAR, true)


## A scythe blade from [param at]: out along [param dir], then hooked round towards its
## [param turn] side; night steel, a crimson cutting edge along the inside of the hook.
static func _scythe(b: Dictionary, at: Vector3, dir: Vector3, turn: float, long: float, wide: float) -> void:
	var hook := _down(dir) * turn
	var path := Tailor.curve([at - dir * 0.1, at + (dir * 0.4 - hook * 0.04) * long, at + (dir * 0.76 + hook * 0.12) * long, at + (dir * 0.98 + hook * 0.5) * long], 3)
	var n := path.size()
	var back := Cuts.spread([0.3, 0.5, 0.45, 0.28, 0.0], n, wide)
	var edge := Cuts.spread([0.3, 1.0, 1.0, 0.6, 0.0], n, wide)
	Cuts.blade(b, path, back if turn > 0.0 else edge, edge if turn > 0.0 else back, 0.05, [Color("5a2f86"), Color("3a1a5e"), INK], [CRIMSON, CRIMSON, EMBER], REAR)


## A tail of shadow smoke from under the skin: it swells, winds twice and thins to a wisp.
static func _smoke(b: Dictionary, k: int) -> void:
	var at: Vector3 = [Vector3(1.5, 0.1, 0.02), Vector3(0.95, -0.2, 0.03), Vector3(0.45, -0.15, 0.04)][k]
	var deg := deg_to_rad([-52.0, -72.0, -92.0][k] as float)
	var long: float = [1.45, 1.5, 1.4][k]
	var dir := Vector3(cos(deg), sin(deg), 0)
	var out := Vector3(-dir.y, dir.x, 0)
	var line := Tailor.curve([at, at + (dir * 0.32 - out * 0.05) * long, at + (dir * 0.6 + out * 0.09) * long, at + (dir * 0.8 - out * 0.06) * long, at + (dir * 1.02 + out * 0.1) * long], 3)
	var side := Cuts.spread([0.04, 0.12, 0.17, 0.1, 0.09, 0.0], line.size(), 1.0)
	Cuts.blade(b, line, side, side, 0.04, [INK, Color("3a1a66"), Color("8a3ad0")], [INK, Color("7a2a9c"), Color("e08cff")], REAR)


## The arm: black steel under jade scales, gold horns along its back, the thumb a scythe.
static func _arm(b: Dictionary) -> void:
	var lift := Vector3(0, 0, -0.05)
	var line := Tailor.curve([lift, ELBOW + lift, WRIST + lift], 4)
	Tailor.horn(b, line, Cuts.spread([0.11, 0.1, 0.09, 0.1], line.size(), 1.0), [NIGHT, Color("4a2a72"), NIGHT], false, 7)
	for row in 2:
		var n := 8 - row
		for k in n:
			var u := (k + 0.5 * row) / 7.5
			var at: Vector3 = line[mini(int(u * 8.0), 7)].lerp(line[mini(int(u * 8.0) + 1, 8)], fmod(u * 8.0, 1.0))
			var a := deg_to_rad(lerpf(-102.0, -22.0, u))
			var dir := Vector3(cos(a), sin(a), 0)
			var long := (0.42 if row == 0 else 0.26) * (0.85 + 0.3 * u)
			Cuts.quill(b, at + Vector3(0, 0, -0.07 - 0.035 * row + 0.004 * k), Cuts.aim(dir, REAR), long, long * 0.56, [JADE.darkened(0.45), JADE] if row == 0 else [JADE, JADE_LIGHT], GOLD, 0.0, 0.0, false, 3)
			if row == 0:
				Cuts.quill(b, at + Vector3(0, 0, 0.06), Cuts.aim(dir, Vector3.BACK), long, long * 0.56, [JADE.darkened(0.45), JADE], GOLD, 0.0, 0.0, false, 3)
	for k in 4:
		var u := 0.2 + 0.2 * k
		var at: Vector3 = line[int(u * 8.0)]
		var up := Vector3(-0.72, 0.7, 0) if u < 0.5 else Vector3(-0.88, 0.45, 0)
		Tailor.horn(b, [at, at + up * 0.17, at + up * 0.25 + Vector3(0.03, 0.1, 0)], [0.058, 0.036, 0.0], [GOLD, Color("fff2c0")], false, 5)
	var hub := WRIST + lift
	_scythe(b, hub + Vector3(0, 0.02, -0.01), Vector3(0.02, 1, 0).normalized(), -1.0, 0.92, 0.17)
	Tailor.horn(b, [hub + Vector3(0, 0.04, 0), hub + Vector3(0, 0.12, 0), hub + Vector3(0, 0.2, 0)], [0.07, 0.105, 0.06], [GOLD, GOLD.lightened(0.35), GOLD.darkened(0.1)], false, 6)
	# The dragon's eye at the wrist, on both faces.
	for face: float in [180.0, 0.0]:
		var out := Cuts.facing(face)
		Tailor.jewel(b, hub + out.z * 0.1, out * Basis(Vector3.BACK, 0.5), Vector3(0.24, 0.34, 0.09), CRIMSON, GOLD, "oval")
		var up := (out * Basis(Vector3.BACK, 0.5)).y
		var eye := hub + out.z * 0.2
		Cuts.blade(b, [eye - up * 0.13, eye, eye + up * 0.13], [0.0, 0.028, 0.0], [0.0, 0.028, 0.0], 0.01, [INK], [INK], out.z)
