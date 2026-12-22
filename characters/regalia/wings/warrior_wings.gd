extends RefCounted
## The warrior's wings, a thousand divine swords: every flight feather is a sword, its gold
## guard on the wing's arm, over a mane of red feathers, a lion at the wrist. ★100: broader
## swords in two ranks with burning edges, a sun of blades wheeling behind the lion.
const K := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")
const GOLD := Color("f6b83c")
const RED := Color("c81f2c")


## The arm's line, shoulder to hand.
static func arm(u: float) -> Vector3:
	var pts := [Vector3.ZERO, Vector3(0.4, 0.36, -0.03), Vector3(0.8, 0.96, -0.06), Vector3(1.12, 1.42, -0.08)]
	var at := clampf(u, 0.0, 1.0) * 3.0
	var i := mini(int(at), 2)
	return (pts[i] as Vector3).lerp(pts[i + 1], at - i)


## One sword for a feather: its pommel at [param at], pointing [param deg] (0 up, 90 out).
static func sword(b: Dictionary, at: Vector3, deg: float, long: float, wide: float, steel: Array, lit: bool) -> void:
	var turn := Basis(Vector3.BACK, -deg_to_rad(deg))
	var y := 0.2
	var rows := [[y, -wide * 0.72, wide * 0.72, 0.03], [y + (long - y) * 0.3, -wide * 0.6, wide * 0.6, 0.034], [y + (long - y) * 0.7, -wide, wide, 0.03], [y + (long - y) * 0.84, -wide * 0.72, wide * 0.72, 0.022], [long, 0.0, 0.0, 0.0]]
	K.blade(b, at, turn, rows, steel[0], steel[1], steel[2], lit, 0.34, 0.2)
	# Guard, grip and pommel.
	for side in [-1.0, 1.0]:
		for face in [1.0, -1.0]:
			K.tuft(b, at + turn * Vector3(0, y - 0.01, 0.012 * face), turn * Vector3(side, 0.42, 0).normalized(), Vector3(0, 0, face), wide * 1.4, 0.1, GOLD.darkened(0.12), GOLD.lightened(0.35), 0.0, 0.0, false, 2)
	Tailor.horn(b, [at + turn * Vector3(0, 0.02, 0), at + turn * Vector3(0, y + 0.01, 0)], [0.026, 0.034], [RED.darkened(0.3), RED], false, 5)


static func draw(b: Dictionary, star: bool) -> void:
	var steel := [Color("ffffff"), Color("cdd8e6"), Color("ff5a3c")] if not star else [Color("ffe9a8"), Color("fff8ea"), Color("ff8a2c")]
	var back := [GOLD.lightened(0.2), Color("d9382f"), Color("ffcf5a")]
	# The great swords.
	var n := 7 if not star else 9
	for k in n:
		var u := float(k) / (n - 1)
		var root: Vector3 = arm(lerpf(0.98, 0.3, u)) + Vector3(0, 0, -0.016 * k)
		var deg := lerpf(22.0, 172.0, pow(u, 0.94))
		var long := (1.38 if not star else 1.62) * (0.78 + 0.3 * sin(PI * (0.24 + 0.56 * u)))
		sword(b, root, deg, long, 0.165 if not star else 0.16, steel, true)
		if star:
			# Fire runs along each edge's last third.
			var turn := Basis(Vector3.BACK, -deg_to_rad(deg))
			for side in [-1.0, 1.0]:
				for face in [1.0, -1.0]:
					K.tuft(b, root + turn * Vector3(side * 0.1, long * 0.66, 0), turn * Vector3(side * 0.42, 1, 0).normalized(), Vector3(0, 0, face), 0.46, 0.17, Color("f0461e"), Color("ffd24a"), -0.25 * side * face, 0.0, false, 3)
	if star:
		# The second rank, red blades between them.
		for k in n - 1:
			var u := (k + 0.5) / (n - 1)
			var root: Vector3 = arm(lerpf(0.98, 0.3, u)) + Vector3(0, 0, 0.07 - 0.008 * k)
			sword(b, root, lerpf(22.0, 172.0, pow(u, 0.94)), 1.12 * (0.8 + 0.26 * sin(PI * (0.24 + 0.56 * u))), 0.13, back, false)
	# The mane: red feathers over the hilts, seen from both sides.
	for face in [1.0, -1.0]:
		var rows := [[8, 0.5, 0.24, RED.darkened(0.25), Color("f0503a"), 0.05], [7, 0.32, 0.2, Color("e8862a"), Color("ffd97a"), 0.085]]
		for r in rows:
			var m: int = r[0]
			for k in m:
				var u := float(k) / (m - 1)
				var a := deg_to_rad(lerpf(48.0, 176.0, u))
				var z: float = (float(r[5]) + (0.0 if face > 0.0 else 0.012 * k)) * face - (0.1 if face < 0.0 else 0.0)
				K.tuft(b, arm(lerpf(1.0, 0.06, u)) + Vector3(0, 0, z), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), float(r[1]) * (1.16 if star else 1.0), float(r[2]), r[3], r[4], 0.1, -0.08, false, 3)
	# The arm: gold plate, a spike at the hand.
	var line := []
	var radii := []
	for k in 9:
		line.append(arm(k / 8.0) + Vector3(0, 0, -0.02))
		radii.append(lerpf(0.095, 0.05, k / 8.0))
	line.append(arm(1.0) + Vector3(0.1, 0.3, -0.02))
	radii.append(0.002)
	Tailor.horn(b, line, radii, [GOLD.darkened(0.15), GOLD, GOLD.lightened(0.3)], false, 7)
	# The lion at the wrist, on both faces; behind the star's a sun of short blades.
	var q := W.dress({"cloth": RED}, Regalia.PLAIN + 9)
	q.gem = Color("ffe07a")
	if star:
		q.fire = true
		q.mane = Color("f0542a")
		q.tip = Color("ffe08a")
	var wrist := arm(0.7)
	var s := 0.24 if not star else 0.3
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		W.lion(b, wrist + turn * Vector3(0, 0, 0.14) - Vector3(0, 0, 0.04), turn, s, q, 1)
	if star:
		for k in 12:
			var a := TAU * k / 12.0
			var turn := Basis(Vector3.BACK, -a)
			K.blade(b, wrist + turn * Vector3(0, 0.3, 0) - Vector3(0, 0, 0.04), turn, [[0.0, -0.02, 0.02, 0.012], [0.1, -0.05, 0.05, 0.02], [0.32 if k % 2 == 0 else 0.2, 0.0, 0.0, 0.0]], GOLD.lightened(0.4), GOLD, Color("ff7a2c"), k % 2 == 0, 0.4, 0.3)


static func clasp(b: Dictionary, star: bool) -> void:
	var q := W.dress({"cloth": RED}, Regalia.PLAIN + 9)
	if star:
		q.mane = Color("f0542a")
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(side * 0.16, 0.06, 0.0), Vector3(side * 0.27, 0.04, 0.0)], [0.05, 0.055, 0.035], [GOLD, GOLD.darkened(0.15)], false, 6)
	W.lion(b, Vector3(0, 0.02, -0.07), Basis(Vector3.UP, PI), 0.17 if not star else 0.21, q, 1)
