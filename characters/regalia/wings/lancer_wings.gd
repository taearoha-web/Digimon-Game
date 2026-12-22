extends RefCounted
## The lancer's wings, the divine fire dragon's: skin stretched between horned fingers,
## ember red to molten gold at the scalloped edge, scales down the arm, claws at the joints.
## ★100: a taller wing with a finger more, flames breaking off its edge, lit veins, a second
## small wing under it and a burning eye at the wrist.
const K := preload("res://characters/regalia/heavy_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const EMBER := Color("8c1220")
const FIRE := Color("e8401c")
const MOLTEN := Color("ffb02e")
const GOLD := Color("f8c048")
const HORN := Color("3a1a20")

const ELBOW := Vector3(0.42, 0.42, -0.03)
const WRIST := Vector3(0.86, 1.02, -0.06)


## The fingers' tips from the leading one to the last, then the hip.
static func _tips(star: bool) -> Array:
	if star:
		return [Vector3(1.2, 2.34, 0.06), Vector3(1.92, 1.86, 0.12), Vector3(2.18, 1.04, 0.14), Vector3(1.9, 0.2, 0.12), Vector3(1.26, -0.42, 0.08)]
	return [Vector3(1.3, 1.98, 0.05), Vector3(1.86, 1.34, 0.1), Vector3(1.8, 0.52, 0.11), Vector3(1.2, -0.16, 0.07)]


static func _finger(tip: Vector3, u: float) -> Vector3:
	var mid := WRIST.lerp(tip, 0.5) + Vector3(-(tip.y - WRIST.y), tip.x - WRIST.x, 0) * 0.1 + Vector3(0, 0, -0.06)
	return WRIST.lerp(mid, u).lerp(mid.lerp(tip, u), u)


## The skin between two lines of [param rows] points, its foot drawn in to a scallop.
static func _skin(b: Dictionary, from: Callable, to: Callable, colors: Array, veins: bool, dip := 0.16, across := 6, down := 7) -> void:
	var pts := []
	var cols := []
	for i in down + 1:
		var u := float(i) / down
		var line := []
		var tint := []
		for j in across + 1:
			var t := float(j) / across
			var bow := sin(PI * t)
			var v := u * (1.0 - dip * bow)
			var p: Vector3 = (from.call(v) as Vector3).lerp(to.call(v), t)
			line.append(p + Vector3(0, 0, 0.07 * bow * u))
			var c := Tailor.shade(colors, pow(u, 1.15))
			tint.append(c.lightened(0.1 * (1.0 - absf(t * 2.0 - 1.0))) if j % 2 == 0 else c.darkened(0.07))
		pts.append(line)
		cols.append(tint)
	K.grid(b, pts, cols, Vector3(0, 0, -1))
	if veins:
		for t: float in [0.33, 0.67]:
			for face in [1.0, -1.0]:
				var strip := []
				var tones := []
				for i in range(1, 7):
					var u := i / 7.0
					var v := u * (1.0 - dip * sin(PI * t))
					var p: Vector3 = (from.call(v) as Vector3).lerp(to.call(v), t) + Vector3(0, 0, 0.07 * sin(PI * t) * u + 0.012 * face)
					var side: Vector3 = ((to.call(v) as Vector3) - (from.call(v) as Vector3)).normalized() * 0.018 * (1.0 - u * 0.7)
					strip.append([p - side, p + side])
					tones.append([MOLTEN, MOLTEN.lightened(0.3)])
				K.grid(b, strip, tones, Vector3(0, 0, face), true)


static func _wing(b: Dictionary, star: bool, xform: Transform3D) -> void:
	var tips := _tips(star)
	var colors := [EMBER, FIRE, MOLTEN] if star else [EMBER.darkened(0.12), Color("c42a1c"), Color("f58a2a")]
	var arm := func(u: float) -> Vector3: return ELBOW.lerp(WRIST, clampf(u * 2.0 - 1.0, 0.0, 1.0)) if u > 0.5 else Vector3.ZERO.lerp(ELBOW, u * 2.0)
	var made := StarGearArt._builder()
	for i in tips.size() - 1:
		var a: Vector3 = tips[i]
		var c: Vector3 = tips[i + 1]
		_skin(made, func(u: float) -> Vector3: return _finger(a, u), func(u: float) -> Vector3: return _finger(c, u), colors, star, 0.17 + 0.03 * (i % 2))
	# From the last finger to the body: the skin hangs from the arm.
	var last: Vector3 = tips[-1]
	_skin(made, func(u: float) -> Vector3: return _finger(last, u), func(u: float) -> Vector3: return Vector3(0.1, -0.05, 0.02).lerp(Vector3(0.36, -0.62 if star else -0.5, 0.04), u) if u > 0.0 else Vector3(0.1, -0.05, 0.02), colors, false, 0.14)
	_skin(made, func(u: float) -> Vector3: return arm.call(1.0 - u), func(u: float) -> Vector3: return WRIST.lerp(Vector3(0.1, -0.05, 0.02), u), [EMBER, EMBER], false, 0.0, 2, 4)
	# The fingers: dark horn into gold claws.
	for i in tips.size():
		var tip: Vector3 = tips[i]
		var path := []
		var radii := []
		for k in 7:
			path.append(_finger(tip, k / 6.0) + Vector3(0, 0, -0.01))
			radii.append(lerpf(0.05 if i > 0 else 0.066, 0.026, k / 6.0))
		var out := (tip - _finger(tip, 0.8)).normalized()
		path.append(tip + out * (0.2 if star else 0.15) + Vector3(0, -0.02, -0.05))
		radii.append(0.001)
		Tailor.horn(made, path, radii, [GOLD, GOLD.darkened(0.12), GOLD, GOLD.lightened(0.4)] if star else [HORN, HORN.lightened(0.1), Color("7a3020"), GOLD], false, 6)
	# The arm in scales, spikes along its upper edge, a hooked thumb.
	Tailor.horn(made, [Vector3(-0.12, -0.04, 0.0), Vector3.ZERO, ELBOW * 0.5 + Vector3(0.03, -0.03, 0), ELBOW, ELBOW.lerp(WRIST, 0.5), WRIST], [0.08, 0.11, 0.105, 0.09, 0.08, 0.085], [HORN.lightened(0.05), EMBER, HORN.lightened(0.1)], false, 8)
	for face in [1.0, -1.0]:
		for k in (9 if star else 7):
			var u: float = float(k) / (8.0 if star else 6.0)
			var at: Vector3 = arm.call(u)
			K.tuft(made, at + Vector3(0, 0, 0.07 * face), ((arm.call(minf(1.0, u + 0.2)) as Vector3) - (arm.call(maxf(0.0, u - 0.2)) as Vector3)).normalized() * -1.0 + Vector3(0.5, -0.4, 0), Vector3(0, 0, face), 0.26, 0.2, GOLD.darkened(0.1) if star else Color("c8441e"), MOLTEN.lightened(0.25), 0.0, 0.0, false, 2)
	for k in (5 if star else 3):
		var u: float = 0.3 + 0.62 * k / (4.0 if star else 2.0)
		var at: Vector3 = arm.call(u)
		Tailor.horn(made, [at, at + Vector3(-0.09, 0.1, -0.02), at + Vector3(-0.13, 0.26 + 0.03 * k, -0.04)], [0.05, 0.034, 0.001], [HORN if not star else GOLD.darkened(0.2), GOLD, GOLD.lightened(0.4)], false, 5)
	Tailor.horn(made, Tailor.curve([WRIST, WRIST + Vector3(-0.02, 0.2, -0.04), WRIST + Vector3(0.08, 0.42, -0.08), WRIST + Vector3(0.24, 0.5, -0.1)], 2), [0.08, 0.075, 0.066, 0.05, 0.034, 0.018, 0.001], [HORN if not star else GOLD.darkened(0.15), GOLD, GOLD.lightened(0.4)], false, 6)
	if star:
		# Flames break off the edge between the fingers.
		for i in tips.size():
			var a: Vector3 = tips[i]
			var c: Vector3 = tips[i + 1] if i + 1 < tips.size() else Vector3(0.36, -0.62, 0.04)
			for k in 4:
				var t := (k + 0.5) / 4.0
				var u := 1.0 - 0.17 * sin(PI * t)
				var p: Vector3 = _finger(a, u).lerp(_finger(c, u) if i + 1 < tips.size() else c, t)
				var out := (p - WRIST).normalized()
				for face in [1.0, -1.0]:
					K.tuft(made, p - out * 0.06 + Vector3(0, 0, 0.05), out, Vector3(0, 0, face), 0.3 if k % 2 == 0 else 0.42, 0.17, MOLTEN, Color("fff0a0"), 0.35 * face * (1.0 if k % 2 == 0 else -1.0), 0.0, k % 2 == 1, 3)
	K.add(b, made, xform)


static func draw(b: Dictionary, star: bool) -> void:
	_wing(b, star, Transform3D.IDENTITY)
	# The dragon's eye at the wrist.
	var s := 0.13 if not star else 0.2
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		var at := WRIST + turn * Vector3(0, 0, 0.1)
		K.boss(b, at - turn * Vector3(0, 0, 0.03), turn, s, 0.05, GOLD, 10)
		Tailor.jewel(b, at, turn, Vector3(s * 1.1, s * 1.35, 0.07), Color("ffe45a"), null, "drop")
		if star:
			for k in 10:
				var a := TAU * k / 10.0
				K.tuft(b, at - turn * Vector3(0, 0, 0.03) + turn * Vector3(sin(a), cos(a), 0) * s * 0.85, turn * Vector3(sin(a), cos(a), 0), turn * Vector3(0, 0, 1), 0.2 if k % 2 == 0 else 0.13, 0.1, GOLD, GOLD.lightened(0.45), 0.25, 0.0, false, 2)
	if star:
		# The second, smaller wing below.
		var low := StarGearArt._builder()
		_wing(low, false, Transform3D.IDENTITY)
		K.add(b, low, Transform3D(Basis(Vector3.BACK, -0.95).scaled(Vector3.ONE * 0.62), Vector3(0.05, -0.14, 0.1)))


static func clasp(b: Dictionary, star: bool) -> void:
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(side * 0.16, 0.06, 0.0), Vector3(side * 0.27, 0.04, 0.0)], [0.06, 0.065, 0.04], [GOLD.darkened(0.1), EMBER], false, 6)
	var q := {"hide": GOLD if star else Color("c8341e"), "horn": GOLD.lightened(0.2), "fin": MOLTEN, "gem": Color("ffe45a")}
	D.dragon(b, Vector3(0, 0.03, -0.06), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.5), 0.13 if not star else 0.16, q, 1)
