extends RefCounted
## The mechanic's hammers: an iron sledge that grows, tier by tier, into a steam forge on
## a haft: a flared striking face ahead, a boiler with a burning jet behind, a great cog
## and its furnace heart on either flank, pipes and stacks on top and, for the highest,
## the wheel of the clockwork turning round it. Drawn by GearedHammer in its own frame:
## the right hand at the origin, the haft along +Y, the striking face to +X.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const DRESS := preload("res://characters/regalia/mechanic_regalia.gd")

## Turned so that a profile's +y runs along the hammer's +X.
const LIE := Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls := "mechanic") -> void:
	var q: Dictionary = DRESS.dress(p, rank)
	var s: int = q.s
	var I := Basis.IDENTITY
	var foot := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var h := GearedHammer.HEAD
	var half := GearedHammer.HANDLE * 0.5
	var steel: Color = q.steel
	var dark: Color = q.shade if s != 18 else q.pipe
	var wood: Color = q.hide if s != 18 else q.edge
	# The haft, its two bindings where the hands close, its collars and foot.
	T.horn(b, [Vector3(0, foot, 0), Vector3(0, top, 0)], [half, half * 1.12], [wood, wood], false, 8)
	for y: float in [0.0, GearedHammer.SUPPORT]:
		T.turn(b, Vector3(0, y, 0), I, [Vector2(half * 1.15, 0.13), Vector2(half * 1.3, 0.065), Vector2(half * 1.15, 0.0), Vector2(half * 1.3, -0.065), Vector2(half * 1.15, -0.13)], [q.coat, q.deep], 8)
		for k: float in [-0.14, 0.14]:
			A.band(b, Vector3(0, y + k, 0), I, Vector2(half * 1.4, half * 1.4), 0.032, q.metal, 8, 0.008)
	A.gear(b, Vector3(0, foot + 0.02, 0), Basis(Vector3.RIGHT, PI * 0.5), 0.07 + 0.002 * s, 0.05, 8, q.metal, dark, null)
	T.turn(b, Vector3(0, foot - 0.01, 0), I, [Vector2(0.05, 0.0), Vector2(0.044, -0.03), Vector2(0.0, -0.075 if s < 9 else -0.12)], [q.metal, q.edge], 8)
	# The neck, held by two steel cheeks.
	T.turn(b, Vector3(0, top, 0), I, [Vector2(0.075, 0.08), Vector2(0.082, 0.02), Vector2(0.056, -0.05), Vector2(0.075, -0.08), Vector2(0.07, -0.11), Vector2(half, -0.15)], [q.metal, q.edge, q.metal, q.metal], 8)
	var R := 0.142 + 0.0042 * s
	var L := 0.6 + 0.013 * s
	var face := L * 0.5
	# The block: eight-sided steel, a brass band either side of the haft.
	T.turn(b, h, LIE, [Vector2(R * 0.92, face - 0.1), Vector2(R, face * 0.35), Vector2(R, -face * 0.35), Vector2(R * 0.92, -face + 0.1)], [steel, steel, steel, dark], 8)
	for x: float in [-1.0, 1.0]:
		A.band(b, h + Vector3(x * face * 0.42, 0, 0), LIE, Vector2(R * 1.05, R * 1.05), 0.05, q.metal, 8, 0.02)
	# The striking face.
	var brow := func(x: float) -> void:
		var B := LIE if x > 0.0 else Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
		T.turn(b, h, B, [Vector2(0.0, face + 0.02), Vector2(R * 0.92, face + 0.02), Vector2(R * 1.24, face - 0.03), Vector2(R * 1.24, face - 0.105), Vector2(R * 0.9, face - 0.15)], [dark, dark, steel, steel, dark], 8)
		A.band(b, h + Vector3(x * (face - 0.068), 0, 0), LIE, Vector2(R * 1.25, R * 1.25), 0.034, q.metal, 8, 0.012)
	brow.call(1.0)
	if s >= 5:
		# Its brand: a cog of light on the face.
		A.gear(b, h + Vector3(face + 0.024, 0, 0), Basis(Vector3.UP, PI * 0.5), R * 0.62, 0.02, 8, q.metal, q.gem if s >= 9 else dark, q.gem)
	if s < 4:
		brow.call(-1.0)
	else:
		# The boiler and the jet that drives the blow.
		T.turn(b, h, Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK), [Vector2(R * 0.42, face + 0.05), Vector2(R * 0.72, face + 0.06), Vector2(R * 0.66, face - 0.02), Vector2(R * 0.5, face - 0.05), Vector2(R * 1.02, face - 0.11), Vector2(R * 1.06, face - 0.17)], [q.edge, q.metal, q.pipe, q.metal, steel, steel], 10)
		var hot: Color = q.gem
		A.ball(b, h - Vector3(face + 0.02, 0, 0), I, Vector3(0.03, R * 0.46, R * 0.46), [hot.lightened(0.3), hot], true, 8, 4)
		if s >= 7:
			var long := 0.12 + 0.016 * (s - 7)
			for k in 5:
				var a := TAU * k / 5.0
				var B := Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK) * Basis(Vector3.UP, a)
				A.flame(b, h - Vector3(face + 0.02, 0, 0) + B * Vector3(0, 0, R * 0.26), B, 0.0, 0.08, long * (1.0 if k % 2 == 0 else 0.76), R * 0.72, [hot, hot, hot.lightened(0.5)], null, -R * 0.2, 0.0, "flame", true, 4)
	# The great cog on either flank, the furnace burning in it.
	for z: float in [-1.0, 1.0]:
		var B := I if z > 0.0 else Basis(Vector3.UP, PI)
		A.gear(b, h + Vector3(0, 0, z * R * 0.98), B, R * (0.92 + 0.012 * s), 0.05, 10 if s < 9 else 12, q.metal, dark, q.gem if s >= 3 else null)
		if s >= 10:
			A.gear(b, h + Vector3(face * 0.5, -R * 0.5, z * R * 0.92), B * Basis(Vector3.BACK, 0.2), R * 0.45, 0.04, 8, q.pipe, dark, null)
	if s >= 2:
		# Steam pipes along the crown of the head.
		for z: float in [-1.0, 1.0] if s >= 6 else [0.0]:
			var y := R * 0.98
			var pipe := T.curve([h + Vector3(-face * 0.62, y * 0.86, z * R * 0.5), h + Vector3(-face * 0.4, y + 0.06, z * R * 0.52), h + Vector3(face * 0.4, y + 0.06, z * R * 0.52), h + Vector3(face * 0.64, y * 0.9, z * R * 0.5)], 2)
			var radii := []
			radii.resize(pipe.size())
			radii.fill(0.032)
			T.horn(b, pipe, radii, [q.pipe, q.metal, q.pipe], false, 6)
	if s >= 6:
		# The piston housing and its spike.
		T.turn(b, h + Vector3(0, R, 0), I, [Vector2(0.0, 0.1 + 0.012 * s), Vector2(0.034, 0.07), Vector2(0.078, 0.055), Vector2(0.084, 0.0), Vector2(0.11, -0.03)], [q.edge, q.metal, q.metal, steel], 8)
	if s >= 9:
		# Smoke stacks behind the crown.
		for z: float in [-1.0, 1.0]:
			var root := h + Vector3(-face * 0.55, R * 0.8, z * R * 0.4)
			DRESS.exhaust(b, [root, root + Vector3(-0.015, 0.09, z * 0.012), root + Vector3(-0.04, 0.16 + 0.004 * s, z * 0.03)], 0.034, q, s >= 11)
	if s >= 12:
		# Teeth of steel round the striking face, biting forward.
		for k in 6:
			var a := TAU * (k + 0.5) / 6.0
			var B := LIE * Basis(Vector3.UP, a)
			A.flame(b, h + LIE * Vector3(0, face - 0.12, 0) + B * Vector3(0, 0, R * 1.24), B, 0.0, 0.1, 0.24 + 0.006 * s, R * 0.62, [q.metal, q.metal, q.edge], null, -0.03, 0.0, "point", false, 4)
	if s >= 15 and s != 16:
		# The wheel of the clockwork round the whole head.
		A.cog_ring(b, h + Vector3(0, 0, -0.01), I, R * 2.15, 0.04, 0.035, 16, 0.045, q.metal)
		A.cog_ring(b, h + Vector3(0, 0, -0.01), I, R * 1.92, 0.022, 0.03, 9, 0.0, q.gem, true)
	if s >= 18:
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			A.flame(b, h + Vector3(sin(a), cos(a), 0) * R * 2.3, Basis(Vector3.BACK, -a), 0.0, 0.0, 0.14 if k % 2 == 0 else 0.1, 0.075, [q.metal, q.edge] if k % 2 == 0 else [q.gem, q.gem], null, 0.0, 0.0, "flame", k % 2 == 1, 3)
