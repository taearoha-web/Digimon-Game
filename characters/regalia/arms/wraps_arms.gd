extends RefCounted
## The Muay Thai fighter's fists: hands bound in rope (คาดเชือก) with a knuckle guard of
## iron, growing into golden gauntlets with flame claws, a jewelled plate on the back of
## the hand and a mane of kanok fire round the wrist. Drawn by HandWraps in its own grip
## space (a right fist: knuckles to +X, back of the hand to +Z), a little bigger each
## tier round HandWraps.HAND_CENTRE so the fists read from afar.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const DRESS := preload("res://characters/regalia/muaythai_regalia.gd")

## The fist's own frame: x across the knuckles, y out of them, z the back of the hand.
const FIST := Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK)


## How much bigger than the bare hand the gauntlet is at stage [param s].
static func grow(s: int) -> float:
	return 1.16 + 0.036 * s


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls := "muaythai") -> void:
	var q: Dictionary = DRESS.dress(p, rank)
	var s: int = q.s
	var g := grow(s)
	var c := HandWraps.HAND_CENTRE
	var at := func(x: float, y: float, z: float) -> Vector3: return c + FIST * Vector3(x, y, z) * g
	var F := FIST
	var glove: Color = q.silk if s != 18 else q.second
	var rope: Color = q.second if s != 18 else Color("fff4e0")
	if s == 19:
		rope = q.metal
	# The bound hand: cloth from the wrist to the knuckles, rope wound over it.
	A.shell(b, at.call(0, 0, 0), F, [Vector3(0.074, 0.046, 0.05) * g, Vector3(0.094, 0.026, 0.066) * g, Vector3(0.095, -0.02, 0.068) * g, Vector3(0.074, -0.062, 0.064) * g, Vector3(0.07, -0.115, 0.066) * g], 0, 360, [glove, glove, (glove as Color).darkened(0.25)], null, null, 14)
	for y: float in [0.016, -0.014] if s >= 4 else [0.026, 0.002, -0.022]:
		A.band(b, at.call(0, y, 0), F, Vector2(0.097, 0.07) * g, 0.02 * g, rope, 14, 0.006 * g)
	# The cuff.
	A.band(b, at.call(0, -0.09, 0), F, Vector2(0.074, 0.069) * g, (0.034 if s < 4 else 0.05) * g, rope if s < 3 else q.metal, 14, 0.01 * g)
	if s >= 4:
		A.band(b, at.call(0, -0.09, 0), F, Vector2(0.078, 0.073) * g, 0.018 * g, glove, 14, 0.01 * g)
	# The knuckle guard: a bar with a boss on every knuckle, then spikes, then claws.
	var bar := -0.02
	A.ball(b, at.call(0, 0.04, bar), F, Vector3(0.1, 0.022, 0.034) * g, [q.metal], false, 8, 4)
	for k in 4:
		var x := (k - 1.5) * 0.047
		var mid := absf(k - 1.5) < 1.0
		if s < 9:
			var tall := 0.026 if s < 3 else (0.052 if s < 6 else 0.066)
			T.turn(b, at.call(x, 0.046, bar), F, [Vector2(0.0, tall) * g, Vector2(0.015 if s < 3 else 0.012, tall * 0.62) * g, Vector2(0.025, 0.012) * g, Vector2(0.026, -0.006) * g], [q.edge, q.metal, (q.metal as Color).darkened(0.15)], 6)
		else:
			# A claw of flame, curling up over the fist.
			var long := (0.082 + 0.0048 * (s - 9)) * (1.12 if mid else 0.92) * g
			var root: Vector3 = at.call(x, 0.046, bar)
			var tip := F * Vector3(x * 1.1, 0, 0)
			var path := T.curve([root, root + F * Vector3(0, long * 0.5, -long * 0.06) + tip * 0.4, root + F * Vector3(0, long, long * 0.34) + tip], 2)
			var hot: Color = q.gem if s >= 13 else q.edge
			T.horn(b, path, [0.024 * g, 0.023 * g, 0.019 * g, 0.012 * g, 0.0], [q.metal, q.metal, q.edge, hot], false, 5)
	# The plate on the back of the hand and its stone.
	if s >= 4:
		A.flame(b, at.call(0, -0.082, 0.07), F, 0.0, -0.06, 0.132 * g, 0.12 * g, [q.edge, q.metal, (q.metal as Color).darkened(0.12)], null, 0.004, 0.0, "shield", false, 6)
		A.flame(b, at.call(0, -0.062, 0.082), F, 0.0, -0.06, 0.094 * g, 0.076 * g, [glove, (glove as Color).darkened(0.2)], null, 0.004, 0.0, "shield", false, 5)
		T.jewel(b, at.call(0, -0.02, 0.092), F, Vector3(0.022, 0.028, 0.016) * g, q.gem, q.metal, "drop")
	elif s >= 2:
		T.jewel(b, at.call(0, -0.006, 0.07), F, Vector3(0.018, 0.018, 0.012) * g, q.gem, q.metal, "square")
	# Flames swept back from the plate, then a whole mane round the cuff.
	if s >= 7 and s != 16:
		for x: float in [-1.0, 1.0]:
			for k in 1 if s < 11 else 2:
				DRESS._kanok(b, at.call(x * 0.052, -0.05 - 0.03 * k, 0.06), F * Basis(Vector3.BACK, x * (2.1 + 0.4 * k)), 0.0, 0.42, (0.1 + 0.003 * s - 0.012 * k) * g, 0.052 * g, q, 0.02, 0.0, s >= 13)
	if s >= 10 and s != 16:
		var n := 6 if s < 15 else 8
		var back := F * Basis(Vector3.RIGHT, PI)
		for k in n:
			var a := TAU * (k + 0.5) / n
			var root: Vector3 = at.call(0, -0.088, 0) + back * Vector3(sin(a) * 0.076, 0, cos(a) * 0.071) * g
			var lit := s >= 15 and k % 2 == 1
			A.flame(b, root, back, a, 0.62, (0.082 + 0.003 * (s - 10)) * (1.0 if k % 2 == 0 else 0.8) * g, 0.055 * g, [q.metal, q.edge] if k % 2 == 0 else ([q.bloom, q.gem] if lit else [glove, q.bloom]), null, -0.015, 0.0, "flame", lit, 4)
	if s >= 15 and s != 16:
		# A ring of the garland's light round the wrist.
		A.halo(b, at.call(0, -0.115, 0), F * Basis(Vector3.RIGHT, 0.18), Vector2(0.125, 0.12) * g, 0.012 * g, q.gem, true, 18)
