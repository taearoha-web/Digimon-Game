extends RefCounted
## The lancer's Dragon God pair: a thunder dragon, tall and swept up. Its fingers are gold
## lances tipped with broad spear heads, the skin between them royal blue, torn by lightning
## along the edge, a thunderbolt lit in every panel; antlers stand over the wrist and a
## tail bolt hangs below.
const K := preload("res://characters/regalia/heavy_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const S := preload("res://characters/regalia/wings/dragon/steel_skin.gd")
const GOLD := Color("f8c648")
const INK := Color("0c1440")
const NAVY := Color("172a7c")
const ROYAL := Color("2f5cf0")
const SKY := Color("8fd0ff")
const VOLT := Color("fff07a")
const JADE := Color("1f9a72")
const JADE_LIT := Color("7ff0c0")
const SIZE := 0.82

const ELBOW := Vector3(0.42, 0.38, -0.03)
const WRIST := Vector3(0.68, 1.08, -0.06)
const HIP := Vector3(0.1, -0.08, 0.02)
## The lances: degrees from straight up, length from the wrist, the head's half width.
const LANCES := [[5.0, 1.94, 0.155], [29.0, 1.9, 0.15], [54.0, 1.74, 0.145], [81.0, 1.5, 0.13], [110.0, 1.28, 0.12]]
## How far along a lance the skin is fastened.
const REACH := 0.76


static func _dir(deg: float) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)), cos(deg_to_rad(deg)), 0)


## The lances bow a little, upwards and back.
static func _along(k: int, u: float) -> Vector3:
	var s: Array = LANCES[k]
	var dir := _dir(s[0])
	return WRIST + dir * float(s[1]) * u + Vector3(dir.y, -dir.x, 0) * 0.12 * sin(PI * u) + Vector3(0, 0, 0.12 * u * u)


static func _lance(b: Dictionary, k: int) -> void:
	var s: Array = LANCES[k]
	var path := []
	for i in 5:
		path.append(_along(k, 0.78 * i / 4.0) + Vector3(0, 0, -0.01))
	Tailor.horn(b, path, [0.075, 0.06, 0.05, 0.046, 0.05], [GOLD.darkened(0.2), GOLD, GOLD.lightened(0.2)], false, 6)
	var root := _along(k, 0.76)
	var dir := (_along(k, 1.0) - _along(k, 0.8)).normalized()
	var turn := Basis(dir.cross(Vector3(0, 0, 1)).normalized(), dir, Vector3(0, 0, 1)).orthonormalized()
	var wide: float = s[2]
	var long: float = float(s[1]) * 0.3
	K.blade(b, root, turn, [[0.0, -wide * 0.3, wide * 0.3, 0.04], [long * 0.28, -wide, wide, 0.05], [long * 0.6, -wide * 0.62, wide * 0.62, 0.036], [long, 0.0, 0.0, 0.0]], GOLD.lightened(0.15), Color("f4f8ff"), Color("4a8cff"), true, 0.42, 0.24)
	# The lugs, two horns under the head.
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [root + turn * Vector3(0, -0.03, 0), root + turn * Vector3(side * wide * 1.15, 0.0, 0), root + turn * Vector3(side * wide * 1.75, 0.17, 0)], [0.05, 0.038, 0.001], [GOLD.darkened(0.1), GOLD, GOLD.lightened(0.4)], false, 5)


static func _arm(u: float) -> Vector3:
	return Vector3.ZERO.lerp(ELBOW, u * 2.0) if u < 0.5 else ELBOW.lerp(WRIST, u * 2.0 - 1.0)


## A thunderbolt lit in the skin between two lances, on both its sides.
static func _spark(b: Dictionary, from: Callable, to: Callable) -> void:
	var line := [[0.5, 0.26, 0.0], [0.41, 0.52, 0.06], [0.6, 0.48, 0.05], [0.46, 0.76, 0.0]]
	for lift: float in [-0.02, 0.02]:
		var pts := []
		var cols := []
		for i in line.size():
			var q: Array = line[i]
			var p := S.at(from, to, q[0], q[1], 0.08) + Vector3(0, 0, lift)
			var side: Vector3 = ((to.call(q[1]) as Vector3) - (from.call(q[1]) as Vector3)).normalized() * float(q[2])
			pts.append([p - side, p + side])
			var c := VOLT.lerp(Color.WHITE, 0.3 * (i % 2))
			cols.append([c, c])
		K.grid(b, pts, cols, Vector3(0, 0, signf(lift)), true)


static func draw(b: Dictionary) -> void:
	var ramp := [INK.lightened(0.05), NAVY, ROYAL, Color("4f8cff")]
	var bands := [[VOLT.darkened(0.04), 0.045], [INK, 0.034]]
	for k in LANCES.size() - 1:
		var from := func(u: float) -> Vector3: return _along(k, u * REACH)
		var to := func(u: float) -> Vector3: return _along(k + 1, u * REACH)
		S.web(b, from, to, S.jags(0.24, 1.0), ramp, bands, 0.08)
		_spark(b, from, to)
	var last := LANCES.size() - 1
	S.web(b, func(u: float) -> Vector3: return _along(last, u * REACH), func(u: float) -> Vector3: return WRIST.lerp(HIP, minf(u * 1.2, 1.0)) + Vector3(0.24, -0.6, 0.05) * maxf(0.0, u - 0.2) * 1.2, S.jags(0.22, 1.04), ramp, bands, 0.06)
	S.web(b, func(u: float) -> Vector3: return _arm(1.0 - u), func(u: float) -> Vector3: return WRIST.lerp(HIP, u), [Vector2(0, 1), Vector2(1, 1)], [NAVY, INK], [], 0.0, 0.0, 4)
	for k in LANCES.size():
		_lance(b, k)
	# The tail bolt.
	D.bolt(b, Vector3(0.3, 0.08, 0.05), Basis(Vector3.BACK, 0.42), 0.95, ROYAL.darkened(0.1), VOLT, 0.05)
	# The arm: gold under two courses of jade scales.
	Tailor.horn(b, [Vector3(-0.14, -0.05, 0), Vector3.ZERO, ELBOW * 0.55 + Vector3(0.03, -0.03, 0), ELBOW, ELBOW.lerp(WRIST, 0.5), WRIST], [0.09, 0.125, 0.12, 0.11, 0.095, 0.1], [GOLD.darkened(0.12), GOLD, GOLD.lightened(0.15)], false, 8)
	for face in [1.0, -1.0]:
		for row in 2:
			var n := 7 - row
			for k in n:
				var u := (k + 0.5 * row + 0.2) / 7.0
				var along := (_arm(minf(1.0, u + 0.1)) - _arm(maxf(0.0, u - 0.1))).normalized()
				var down := Vector3(along.y, -along.x, 0)
				K.tuft(b, _arm(u) + down * (0.09 - 0.1 * row) + Vector3(0, 0, (0.085 + 0.03 * row) * face), (down - along * 0.35).normalized(), Vector3(0, 0, face), 0.34 - 0.08 * row, 0.22, JADE.darkened(0.3) if row == 0 else NAVY, JADE_LIT if row == 0 else SKY, 0.0, 0.0, false, 2)
	# The thunder dragon's antlers over the wrist, and its eye.
	for q in [[Vector3(-0.12, 0.16, -0.03), Vector3(-0.13, 0.46, -0.08), Vector3(-0.27, 0.78, -0.1), 0.095]]:
		var path := Tailor.curve([WRIST, WRIST + q[0], WRIST + q[1], WRIST + q[2]], 2)
		var radii := []
		for i in path.size():
			radii.append(float(q[3]) * (1.0 - pow(float(i) / (path.size() - 1), 1.6)) + 0.002)
		Tailor.horn(b, path, radii, [GOLD.darkened(0.2), GOLD, GOLD.lightened(0.45)], false, 6)
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		D.mark(b, WRIST + turn * Vector3(0, 0, 0.1), turn, 0.2, GOLD, Color("7ff4e0"))


static func clasp(b: Dictionary) -> void:
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(side * 0.17, 0.08, 0.0), Vector3(side * 0.28, 0.05, 0.0)], [0.06, 0.07, 0.045], [GOLD, GOLD.darkened(0.15)], false, 6)
	D.dragon(b, Vector3(0, 0.05, -0.08), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.95), 0.25, {"hide": ROYAL.lightened(0.12), "horn": GOLD.lightened(0.2), "fin": GOLD, "gem": VOLT}, 1)
