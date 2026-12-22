extends RefCounted
## The warrior's Dragon God pair: a fire dragon whose fingers are great swords. Five blades
## fan from the wrist behind guards of lion's gold, the skin between them burns from dark
## crimson to molten gold and is cut into tongues of flame, jade scales run down the arm, and
## a horned head at the wrist holds the leading sword in its jaws.
const K := preload("res://characters/regalia/heavy_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const S := preload("res://characters/regalia/wings/dragon/steel_skin.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")
const GOLD := Color("f8bc3c")
const INK := Color("4a0a16")
const CRIMSON := Color("96142a")
const FIRE := Color("ee4a1c")
const MOLTEN := Color("ffc23a")
const JADE := Color("1f9a72")
const JADE_LIT := Color("7ff0c0")
const SIZE := 0.82
const TILT := 2.0

const ELBOW := Vector3(0.46, 0.38, -0.03)
const WRIST := Vector3(0.82, 1.02, -0.06)
const HIP := Vector3(0.1, -0.08, 0.02)
## The swords: degrees from straight up, length from the wrist, half width.
const SWORDS := [[17.0, 1.84, 0.17], [47.0, 1.86, 0.165], [77.0, 1.72, 0.155], [108.0, 1.5, 0.14], [140.0, 1.3, 0.125]]
## How far along a sword the skin is fastened.
const REACH := 0.82


static func _dir(deg: float) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)), cos(deg_to_rad(deg)), 0)


static func _spar(k: int, u: float) -> Vector3:
	var s: Array = SWORDS[k]
	return WRIST + _dir(s[0]) * float(s[1]) * REACH * u + Vector3(0, 0, 0.1 * u * u)


static func _sword(b: Dictionary, k: int) -> void:
	var s: Array = SWORDS[k]
	var long: float = s[1]
	var wide: float = s[2]
	# Leaning with the skin: the point stands a little forward.
	var turn := Basis(Vector3.BACK, -deg_to_rad(s[0])) * Basis(Vector3.RIGHT, 0.06)
	var y := 0.34
	K.blade(b, WRIST, turn, [[y, -wide * 0.8, wide * 0.8, 0.045], [y + (long - y) * 0.4, -wide * 0.66, wide * 0.66, 0.05], [y + (long - y) * 0.72, -wide, wide, 0.042], [y + (long - y) * 0.85, -wide * 0.78, wide * 0.78, 0.032], [long, 0.0, 0.0, 0.0]],
		Color("ffd45e"), Color("fff6e4"), Color("ff5a2a"), true, 0.42, 0.2)
	# The guard: a lion's mane in gold, swept along the blade.
	for face in [1.0, -1.0]:
		var up := turn * Vector3(0, 0, face)
		for side in [-1.0, 1.0]:
			K.tuft(b, WRIST + turn * Vector3(side * 0.02, y - 0.04, 0.03 * face), turn * Vector3(side, 0.55, 0).normalized(), up, wide * 2.1, 0.17, GOLD.darkened(0.14), GOLD.lightened(0.4), 0.3 * side * face, 0.0, false, 2)
		K.tuft(b, WRIST + turn * Vector3(0, y - 0.06, 0.05 * face), turn * Vector3.UP, up, 0.34, 0.16, GOLD.darkened(0.1), GOLD.lightened(0.45), 0.0, 0.0, false, 2)
	Tailor.horn(b, [WRIST, WRIST + turn * Vector3(0, y + 0.02, 0)], [0.05, 0.055], [GOLD.darkened(0.3), GOLD], false, 5)


static func _arm(u: float) -> Vector3:
	return Vector3.ZERO.lerp(ELBOW, u * 2.0) if u < 0.5 else ELBOW.lerp(WRIST, u * 2.0 - 1.0)


static func draw(b: Dictionary) -> void:
	var ramp := [CRIMSON.darkened(0.3), CRIMSON, FIRE, Color("ff8a26")]
	var bands := [[MOLTEN, 0.05], [INK, 0.034]]
	for k in SWORDS.size() - 1:
		var from := func(u: float) -> Vector3: return _spar(k, u)
		var to := func(u: float) -> Vector3: return _spar(k + 1, u)
		S.web(b, from, to, S.flames(2, 0.82, 1.06), ramp, bands, 0.08)
		# A flame of light within each panel.
		for lift: float in [-0.018, 0.018]:
			S.web(b, from, to, [Vector2(0.27, 0.42), Vector2(0.38, 0.6), Vector2(0.47, 0.66), Vector2(0.55, 0.84), Vector2(0.62, 0.64), Vector2(0.73, 0.42)], [Color("ff7a22"), Color("ffa62e"), Color("ffe070")], [], 0.08, 0.26, 3, true, lift)
	# From the last sword to the hip.
	var last := SWORDS.size() - 1
	S.web(b, func(u: float) -> Vector3: return _spar(last, u), func(u: float) -> Vector3: return WRIST.lerp(HIP, minf(u * 1.25, 1.0)) + Vector3(0.22, -0.62, 0.05) * maxf(0.0, u - 0.2) * 1.2, S.flames(2, 0.84, 1.1), ramp, bands, 0.06)
	S.web(b, func(u: float) -> Vector3: return _arm(1.0 - u), func(u: float) -> Vector3: return WRIST.lerp(HIP, u), [Vector2(0, 1), Vector2(1, 1)], [CRIMSON, CRIMSON.darkened(0.3)], [], 0.0, 0.0, 4)
	for k in SWORDS.size():
		_sword(b, k)
	# The arm: crimson hide under two courses of jade scales, gold spines on its upper edge.
	Tailor.horn(b, [Vector3(-0.14, -0.05, 0), Vector3.ZERO, ELBOW * 0.55 + Vector3(0.03, -0.03, 0), ELBOW, ELBOW.lerp(WRIST, 0.5), WRIST], [0.09, 0.13, 0.125, 0.115, 0.1, 0.11], [GOLD.darkened(0.12), GOLD, GOLD.lightened(0.15)], false, 8)
	for face in [1.0, -1.0]:
		for row in 2:
			var n := 7 - row
			for k in n:
				var u := (k + 0.5 * row + 0.2) / 7.0
				var along := (_arm(minf(1.0, u + 0.1)) - _arm(maxf(0.0, u - 0.1))).normalized()
				var down := Vector3(along.y, -along.x, 0)
				K.tuft(b, _arm(u) + down * (0.1 - 0.1 * row) + Vector3(0, 0, (0.09 + 0.03 * row) * face), (down - along * 0.35).normalized(), Vector3(0, 0, face), 0.36 - 0.08 * row, 0.24, JADE.darkened(0.3) if row == 0 else JADE, JADE_LIT if row == 0 else GOLD.lightened(0.2), 0.0, 0.0, false, 2)
	for k in 4:
		var u := 0.2 + 0.2 * k
		var root := _arm(u)
		Tailor.horn(b, [root, root + Vector3(-0.13, 0.12, -0.02), root + Vector3(-0.17, 0.32 + 0.04 * k, -0.04)], [0.07, 0.048, 0.001], [CRIMSON, GOLD, GOLD.lightened(0.45)], false, 5)
	# The fire dragon's head at the wrist, the first sword in its jaws.
	var look := _dir(14.0)
	var brow := Vector3(-look.y, look.x, 0)
	D.dragon(b, WRIST + look * 0.16 + brow * 0.2 + Vector3(0, 0, -0.03), Basis(brow.cross(look), brow, look), 0.36, {"hide": Color("f0482a"), "horn": GOLD.lightened(0.15), "fin": MOLTEN, "gem": Color("8affd0")}, 1)
	# The heart of fire at the joint.
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		var spot := WRIST + _dir(100.0) * 0.08 + turn * Vector3(0, 0, 0.1)
		K.boss(b, spot, turn, 0.17, 0.06, GOLD, 10)
		Tailor.jewel(b, spot + turn * Vector3(0, 0, 0.05), turn, Vector3(0.17, 0.2, 0.08), Color("ff6a2a"), null, "drop")


static func clasp(b: Dictionary) -> void:
	var q := W.dress({"cloth": CRIMSON}, Regalia.PLAIN + 9)
	q.mane = Color("f0542a")
	q.gem = Color("8affd0")
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(side * 0.17, 0.08, 0.0), Vector3(side * 0.28, 0.05, 0.0)], [0.06, 0.07, 0.045], [GOLD, GOLD.darkened(0.15)], false, 6)
		# The horns of a dragon on the lion's brow.
		Tailor.horn(b, Tailor.curve([Vector3(side * 0.08, 0.12, -0.08), Vector3(side * 0.24, 0.24, -0.1), Vector3(side * 0.26, 0.46, -0.08)], 2), [0.042, 0.038, 0.03, 0.018, 0.002], [CRIMSON, GOLD, GOLD.lightened(0.4)], false, 5)
	W.lion(b, Vector3(0, 0.02, -0.09), Basis(Vector3.UP, PI), 0.21, q, 1)
