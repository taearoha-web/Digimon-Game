extends RefCounted
## The twin crescents (TwinCrescents, in its held units: the hand at the origin on a grip
## along +Y, the blade's belly to +X). [param g] is Weaver.grade's ladder: a plain steel moon,
## the gilt inner rim, the star, the winged white moon; the moonflower, the ice moon, the
## feathered moon and the eclipse; the full moon, the sky's and heaven's.

const Weaver := preload("res://characters/regalia/weaver.gd")
const FACE := Basis.IDENTITY
## Turns Weaver.moon so its horns sweep back past the hand.
const LIE := Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1))


## A point of the blade: [param t] -1..1 from the lower horn to the upper, on radius [param r].
static func _on(c: Vector3, r: float, t: float) -> Vector3:
	var a := t * 1.95
	return c + Vector3(cos(a), sin(a), 0) * r


## [param q]: blade, accent, gem, and dark (the grip).
static func draw(b: Dictionary, q: Dictionary, g: int) -> void:
	var c := Vector3(0.05, 0, 0)
	var r := 0.345 + 0.011 * g
	var blade: Color = q.blade
	var gold: Color = q.accent
	var gem: Color = q.gem
	var wide := [0.3, 0.33, 0.35, 0.36, 0.36, 0.34, 0.36, 0.4, 0.38, 0.38, 0.4, 0.4][g] as float
	# The blade, its lit edge and its inner rim.
	Weaver.moon(b, c, LIE, r, wide, blade, false, 128.0, 0.085, blade.lightened(0.55), 24)
	if g >= 1:
		Weaver.moon(b, c + Vector3(0.004, 0, 0), LIE, r * (1.0 - wide * 0.72), 0.17, gold, false, 140.0, 0.17, gold.lightened(0.35), 20)
	if g >= 2:
		# A vein of light along the belly.
		Weaver.moon(b, c, LIE, r * (1.0 - wide * 0.34), 0.06, gem, true, 170.0, 0.1, null, 16)
	# The grip and its arms.
	Tailor.turn(b, Vector3.ZERO, FACE, [Vector2(0.024, 0.12), Vector2(0.034, 0.08), Vector2(0.028, 0.04), Vector2(0.034, 0.0), Vector2(0.028, -0.04), Vector2(0.034, -0.08), Vector2(0.024, -0.12)], [q.dark.lightened(0.15), q.dark], 8)
	for s: float in [-1.0, 1.0]:
		var cap := Vector3(0, s * 0.125, 0)
		Tailor.turn(b, cap, FACE, [Vector2(0.02, 0.026), Vector2(0.046, 0.012), Vector2(0.046, -0.012), Vector2(0.02, -0.026)], [gold.lightened(0.25), gold], 9)
		var foot := _on(c, r * (1.0 - wide * 0.8), s * 0.5)
		Tailor.horn(b, Tailor.curve([cap, Vector3(0.03, s * 0.185, 0), foot], 3), [0.022, 0.024, 0.024, 0.022, 0.02, 0.019, 0.018], [gold, gold.lightened(0.2)], false, 6)
	var belly := _on(c, r * (1.0 - wide * 0.42), 0.0)
	match g:
		0:
			for t: float in [-0.42, 0.0, 0.42]:
				Weaver.orb(b, _on(c, r * (1.0 - wide * 0.5), t), 0.021, gold.lightened(0.2), false, 6)
			return
		1:
			_seal(b, belly, 0.05, q)
		2, 3:
			_seal(b, belly, 0.062, q)
			for s: float in [-1.0, 1.0]:
				_stud(b, _on(c, r * (1.0 - wide * 0.4), s * 0.4), 0.034, q)
		4:
			# ★50: moonflower petals about the seal, leaves at the horns.
			for k in 7:
				var a := deg_to_rad((k - 3) * 38.0)
				for z: float in [-1.0, 1.0]:
					Tailor.panel(b, belly + Vector3(-0.02, 0, z * 0.034), Basis(Vector3.UP, 0.0 if z > 0.0 else PI) * Basis(Vector3.BACK, PI * 0.5 * z + a * z), 0.115, 0.058, [gem.lightened(0.4), Color.WHITE, blade.lightened(0.4)], gold, "leaf", 0.02, 0.14, 0.0, 0.0, 0.005, false, 4)
			_seal(b, belly, 0.05, q)
			for s: float in [-1.0, 1.0]:
				for k in 2:
					Tailor.panel(b, _on(c, r * 0.8, s * (0.55 + 0.17 * k)), Basis(Vector3.BACK, s * (2.0 + 0.4 * k)), 0.12, 0.05, [Color("3f9a5a"), Color("a8e07a")], gold, "leaf", 0.0, 0.15, 0.004, 0.0, 0.004, false, 4)
		5:
			# ★100: teeth of ice along the edge.
			_seal(b, belly, 0.06, q)
			for k in 9:
				var t := (k - 4) / 4.0 * 0.74
				var a := t * 1.95
				Weaver.crystal(b, _on(c, r * 0.93, t), Basis(Vector3.BACK, a - PI * 0.5 + 0.35 * signf(t)), 0.048, 0.155 - 0.075 * absf(t), gem if k % 2 == 0 else gem.lightened(0.45), true, 5, 0.4)
		6:
			# ★150: feathers sweeping back from the horns.
			_seal(b, belly, 0.066, q)
			for s: float in [-1.0, 1.0]:
				_stud(b, _on(c, r * (1.0 - wide * 0.4), s * 0.4), 0.036, q)
			_feathers(b, c, r, 4, 0.24, q)
		7:
			# ★200: the eclipse: a burning rim behind a black moon.
			Weaver.moon(b, c, LIE, r * 1.07, 0.12, gem, true, 120.0, 0.1, gem.lightened(0.5), 22)
			for k in 9:
				var t := (k - 4) / 4.0 * 0.8
				Tailor.panel(b, _on(c, r * 1.02, t), Basis(Vector3.BACK, t * 1.95 + PI * 0.5), 0.13 if k % 2 == 0 else 0.09, 0.066, [gold, gold.lightened(0.45)] if k % 2 == 0 else [gem, gem.lightened(0.5)], null, "flame", 0.0, 0.18, 0.008, 0.02, 0.0, k % 2 == 1, 4)
			_seal(b, belly, 0.07, q)
			_feathers(b, c, r, 3, 0.2, q)
		_:
			_grand(b, q, g, c, r, wide, belly)
	if g >= 3:
		_silk(b, q, g)


## The seal at the belly: a star in a ring round a moonstone, on both faces.
static func _seal(b: Dictionary, at: Vector3, r: float, q: Dictionary) -> void:
	Weaver.star(b, at, FACE, r * 1.25, 8, q.accent, false, 0.4, 0.62, 1.4)
	Weaver.ring(b, at, FACE, r * 0.72, r * 0.16, (q.accent as Color).lightened(0.25), false, 0.0, 360.0, 14, false, 2.6)
	for z: float in [-1.0, 1.0]:
		Tailor.jewel(b, at + Vector3(0, 0, z * r * 0.35), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), Vector3(r, r, r * 0.6), q.gem, null, "oval")


static func _stud(b: Dictionary, at: Vector3, r: float, q: Dictionary) -> void:
	Weaver.star(b, at, FACE, r, 4, (q.accent as Color).lightened(0.2), false, 0.4, 0.95)


## Feathers fanned from the grip's arms, sweeping back.
static func _feathers(b: Dictionary, c: Vector3, r: float, n: int, long: float, q: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for k in n:
			var at := _on(c, r * 0.84, s * (0.62 + 0.1 * k))
			Tailor.panel(b, at, Basis(Vector3.BACK, s * (-1.15 - 0.2 * k) + (PI if s > 0.0 else 0.0)), long * (1.0 - 0.13 * k), long * 0.26, [q.accent, (q.blade as Color).lightened(0.35), Color.WHITE], (q.accent as Color).lightened(0.2), "leaf", 0.0, 0.14, 0.005, s * 0.03, 0.006, false, 5)


## A silk tail tied to the lower cap.
static func _silk(b: Dictionary, q: Dictionary, g: int) -> void:
	for k in 1 + int(g >= 6):
		var root := Vector3(-0.01, -0.15, 0.0)
		var fall := 0.2 + 0.012 * g - 0.04 * k
		var x := -0.05 - 0.06 * k
		Weaver.ribbon(b, Tailor.curve([root, root + Vector3(x, -fall * 0.35, 0.02), root + Vector3(x * 0.6, -fall * 0.7, -0.01), root + Vector3(x * 1.7, -fall, 0.02)], 3), Vector3(1, 0, 0.35), 0.026, 0.05, [q.dark, (q.gem as Color).lerp(Color.WHITE, 0.35)] if k == 0 else [q.accent, Color.WHITE], q.accent)


## ★250 and up: a second moon, a star hung in the opening, feathers and rays.
static func _grand(b: Dictionary, q: Dictionary, g: int, c: Vector3, r: float, wide: float, belly: Vector3) -> void:
	var gold: Color = q.accent
	var gem: Color = q.gem
	# The moon's ghost behind the blade.
	Weaver.moon(b, c + Vector3(0.028, 0, 0), LIE, r * 1.1, 0.11, gem, true, 116.0, 0.1, Color.WHITE, 24)
	var rays := [7, 7, 9, 11][g - 8] as int
	for k in rays:
		var t := (float(k) / (rays - 1) * 2.0 - 1.0) * 0.76
		var a := t * 1.95
		var big := k % 2 == (rays / 2) % 2
		if g == 8:
			Weaver.star(b, _on(c, r * 1.13, t), Basis(Vector3.BACK, a - PI * 0.5), 0.05 if big else 0.032, 4, gold if big else gem, not big, 0.34, 0.24, 1.0, 1.5)
		elif g == 9:
			Weaver.crystal(b, _on(c, r * 1.04, t), Basis(Vector3.BACK, a - PI * 0.5), 0.042, 0.15 if big else 0.1, gem if big else Color("ffffff"), true, 5, 0.4)
		else:
			Tailor.panel(b, _on(c, r * 1.03, t), Basis(Vector3.BACK, a + PI * 0.5), 0.17 if big else 0.11, 0.074, [gold, gold.lightened(0.5)] if big else [gem, Color.WHITE], null, "flame" if g == 11 else "point", 0.0, 0.18, 0.01, 0.0, 0.0, not big, 4)
	_seal(b, belly, 0.074 + 0.004 * (g - 8), q)
	for s: float in [-1.0, 1.0]:
		_stud(b, _on(c, r * (1.0 - wide * 0.4), s * 0.36), 0.038, q)
		Weaver.orb(b, _on(c, r * (1.0 - wide * 0.4), s * 0.58), 0.02, gem, true, 6)
	_feathers(b, c, r, 4 if g < 10 else 5, 0.25 + 0.012 * (g - 8), q)
	# A star adrift in the opening, held by the two horns.
	var heart := c + Vector3(-r * 0.98, 0, 0)
	Weaver.star(b, heart, FACE, 0.05 + 0.004 * (g - 8), 8, Color.WHITE if g != 10 else gold, g != 10, 0.34, 0.3, 1.5)
