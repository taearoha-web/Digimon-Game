extends RefCounted
## The assassin's clothes: a phantom of the night, known by the scarf whose two tails fly
## behind. A cloth wrap and a knotted sash (Lv.1-30); the high collar and a skirt of blades
## (Lv.50); the moon-horned brow (Lv.100); the stars add plates, a second row of blades,
## shadow blades behind the shoulders and an eclipse; the ★250 set wears a demon's mask on
## the hair, ★500 is the phantom in pearl and gold, the Chatur the reaper himself.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const NIGHT := Color("2a2338")


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := _dye(Cuts.dress(p, rank), rank)
	var g := Cuts.grade(rank)
	match part:
		"chest": _chest(b, q, g, rank)
		"pauldron": _pauldron(b, q, g, rank, side)
		"belt": _belt(b, q, g, rank)
		"helm": _helm(b, q, g, rank)
		"boots": _boots(b, q, g, rank)
		"ring": _ring(b, q, g)
		"amulet": _amulet(b, q, g)


## [param night] the dark cloth and blades, [param scarf] the flying silk from the neck to
## its ends, [param steel] the blades' edge.
static func _dye(q: Dictionary, rank: int) -> Dictionary:
	var cloth: Color = q.cloth
	q["night"] = NIGHT.lerp(cloth, 0.14)
	q["scarf"] = [cloth.lightened(0.12), cloth.lightened(0.05), cloth.darkened(0.25)]
	q["steel"] = q.edge
	match rank:
		Regalia.PLAIN, Regalia.PLAIN + 1:
			q["scarf"] = [Color("8c3a34"), Color("7a2e2c"), Color("5a2026")]
		Regalia.PLAIN + 7, Regalia.PLAIN + 9:
			q["scarf"] = [Color("8a4ae0"), Color("6a34c0"), Color("3a1f7a")]
		0:
			q["scarf"] = [Color("35c49a"), Color("1f8a78"), Color("173f4a")]
		1:
			q["scarf"] = [Color("8fe6ff"), Color("4a9ae8"), Color("2a3f8a")]
		2:
			q["scarf"] = [Color("ffffff"), Color("9ac8f8"), Color("3f62b0")]
		3:
			q["scarf"] = [Color("e4a1ff"), Color("8a48d0"), Color("2f1f55")]
		Regalia.DIVINE:
			q["scarf"] = [Color("ff7aa0"), Color("b0408a"), Color("3f2a68")]
		Regalia.SET:
			q["scarf"] = [Color("ff3a55"), Color("c8142f"), Color("50081a")]
			q["night"] = Color("1c1624")
		Regalia.SKY:
			q["scarf"] = [Color("ffffff"), Color("ff9ab0"), Color("8f3a6a")]
			q["night"] = Color("33405a")
		Regalia.HEAVEN:
			q["scarf"] = [Color("ff4f6a"), Color("d8284a"), Color("7a1234")]
			q["night"] = Color("fff4e2")
			q["steel"] = Color("ffffff")
		Regalia.CHATUR:
			q["scarf"] = [Color("ff6ac8"), Color("c41b8a"), Color("4a0a3a")]
			q["night"] = Color("2a1230")
	return q


static func _chest(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var night: Color = q.night
	var rim: Color = metal if g >= 1 else q.leather
	# A crossed vest of dark cloth, tight to the body.
	for s: float in [-1.0, 1.0]:
		var z := 0.0 if s < 0.0 else 0.006
		Tailor.panel(b, Vector3(s * 0.05, 0.082, 0.078 + z), Basis(Vector3.UP, s * 0.28) * Basis(Vector3.BACK, -s * 0.3) * Basis(Vector3.RIGHT, -0.05), 0.172, 0.108, [night.lightened(0.12), night], rim, "point", -0.012, 0.16, 0.0, 0.0, 0.0045, false, 6)
	if g >= 2:
		# The breast blades: a chevron of plates.
		for k in 1 + int(g >= 5) + int(g >= 8):
			for s: float in [-1.0, 1.0]:
				Cuts.blade(b, [Vector3(0, -0.038 - 0.026 * k, 0.114 - 0.004 * k), Vector3(s * 0.046, 0.002 - 0.026 * k, 0.106 - 0.004 * k), Vector3(s * (0.1 - 0.008 * k), 0.052 - 0.028 * k, 0.07)], [0.008, 0.017, 0.0], [0.008, 0.015, 0.0], 0.009, [metal.lightened(0.15)], [metal.darkened(0.25)], Vector3(s * 0.4, 0, 1).normalized())
		Tailor.jewel(b, Vector3(0, -0.026, 0.12), Basis.IDENTITY, Vector3(0.03, 0.044, 0.016) * (1.0 + 0.02 * g), q.gem, metal, "drop")
	# The scarf: a thick roll round the neck, a second fold, and the flying tails.
	var fat := 0.027 + 0.0008 * g
	Cuts.roll(b, Vector3(0, 0.092, 0.0), Basis(Vector3.RIGHT, 0.2), Vector2(0.092, 0.084), fat, [(q.scarf[0] as Color).lightened(0.15), q.scarf[0], q.scarf[1]], 0.22)
	Cuts.roll(b, Vector3(0, 0.063, 0.006), Basis(Vector3.RIGHT, 0.34) * Basis(Vector3.BACK, 0.12), Vector2(0.098, 0.086), fat * 0.78, [q.scarf[0], q.scarf[1], q.scarf[2]], 0.2)
	var tails := 1 if g == 0 else 2
	for k in tails:
		var s := 1.0 if k == 0 else -1.0
		var long := (0.27 + 0.022 * g) * (1.0 if k == 0 else 0.86)
		var hem: Variant = rim if g >= 2 else null
		Cuts.ribbon(b, Vector3(s * 0.052, 0.09, -0.1), Cuts.facing(180.0 + s * -24.0, 34.0, -s * 14.0), long, 0.05, 0.078 + 0.004 * g, q.scarf, hem, 0.024 + 0.001 * g, 0.95, 0.05)
	Tailor.panel(b, Vector3(0, 0.1, -0.1), Cuts.facing(180.0, 8.0), 0.05, 0.052, [q.scarf[0], q.scarf[1]], null, "round", 0.0, 0.4, 0.0, 0.0, 0.0, false, 4)
	if g >= 2:
		_collar(b, q, g)
	# The back: a narrow plate down the spine, and later the shadow blades.
	Tailor.panel(b, Vector3(0, 0.07, -0.1), Cuts.facing(180.0, -3.0), 0.16, 0.13, [night.lightened(0.08), night], rim, "point", -0.01, 0.12, 0.0, 0.0, 0.004, false, 5)
	if g >= 6:
		_shadow_blades(b, q, g)
	if rank == Regalia.CHATUR:
		for k in 5:
			var yaw := (k - 2) * 26.0
			ChaturGearArt._ga_leaf(b, Cuts.round_at(yaw, Vector2(0.122, 0.124), 0.052), 0.044, 0.07, PI, metal, q.cloth if k % 2 == 0 else q.night, 0.007)


## The half hood: two tall flaps round the neck, open in front, their points outward.
static func _collar(b: Dictionary, q: Dictionary, g: int) -> void:
	var night: Color = q.night
	var tall := 0.075 + 0.0065 * g
	for s: float in [-1.0, 1.0]:
		for k in 2 + int(g >= 4):
			var yaw := s * (62.0 + 38.0 * k)
			var at := Cuts.round_at(yaw, Vector2(0.104, 0.096), 0.072)
			var up := Cuts.standing(Cuts.facing(yaw, -26.0 - 5.0 * k, s * -6.0))
			Tailor.panel(b, at, up, tall * (1.05 - 0.13 * k), 0.088, [night, night.lightened(0.14)], q.metal, "point", 0.014, 0.1, 0.0, 0.0, 0.005, false, 5)


## Blades of shadow fanned behind the shoulders, their edges lit.
static func _shadow_blades(b: Dictionary, q: Dictionary, g: int) -> void:
	var n := 2 if g < 8 else 3
	for s: float in [-1.0, 1.0]:
		for k in n:
			var a := deg_to_rad(58.0 - 36.0 * k)
			var dir := Vector3(s * cos(a), sin(a), -0.32).normalized()
			var side := Vector3(-s * sin(a), cos(a), 0)
			var long := (0.17 + 0.012 * (g - 6)) * (1.0 - 0.12 * k)
			var root := Vector3(s * 0.085, 0.07 - 0.02 * k, -0.095)
			var path := Tailor.curve([root, root + dir * long * 0.5 + side * long * 0.05, root + dir * long - side * long * 0.12], 3)
			Cuts.blade(b, path, Cuts.spread([0.5, 1.0, 0.75, 0.0], path.size(), 0.021), Cuts.spread([0.5, 1.0, 0.75, 0.0], path.size(), 0.021), 0.009, [q.night, q.night, q.scarf[1]], [q.steel, q.gem], Vector3(0, 0.2, 1).normalized())


static func _pauldron(b: Dictionary, q: Dictionary, g: int, rank: int, side: float) -> void:
	var metal: Color = q.metal
	var night: Color = q.night
	var at := Vector3(side * 0.004, -0.008, 0)
	var out := Cuts.facing(side * 90.0)
	var rim: Color = metal if g >= 1 else q.leather
	# The sleeve cap of cloth.
	Tailor.plate(b, at, out * Basis(Vector3.RIGHT, -0.05), Vector3(0.076, 0.066, 0.078), 95.0, 88.0, -8.0, [night.lightened(0.14), night], rim, 18.0, 0.03, 0.14, 0.1, false, 8, 4)
	if g < 1:
		return
	# Curved blades laid over each other, their points out and down.
	var lames := mini(1 + g / 2, 4)
	for k in lames:
		var grow := 1.0 + 0.016 * g
		var y := 0.052 - 0.021 * k
		var root := at + Vector3(side * (0.002 + 0.012 * k), y, 0)
		var tip := Vector3(side * (0.108 + 0.008 * k) * grow, y - 0.03 - 0.012 * k + 0.052 * float(g >= 5) - 0.03 * float(g >= 5) * k, -0.012)
		var path := Tailor.curve([root + Vector3(-side * 0.03, 0.004, 0), root + Vector3(side * 0.042, 0.012, 0), at + tip], 3)
		Cuts.blade(b, path, Cuts.spread([0.55, 1.0, 0.8, 0.0], path.size(), 0.05 * grow), Cuts.spread([0.55, 1.0, 0.8, 0.0], path.size(), 0.05 * grow), 0.015, [metal.lightened(0.12), metal] if k % 2 == 0 else [night.lightened(0.2), q.scarf[1]], [metal.darkened(0.3), q.steel], Vector3(side * 0.42, 1.0, 0).normalized())
	Tailor.jewel(b, at + Vector3(side * 0.034, 0.063, 0.034), Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.75), Vector3(0.024, 0.032, 0.014) * (1.0 + 0.02 * g), q.gem, metal, "drop")
	if g >= 5:
		# A claw standing on the shoulder; a pair of them from the sets on.
		for k in 1 + int(g >= 8):
			var base := at + Vector3(side * (0.024 + 0.036 * k), 0.056 - 0.012 * k, -0.02)
			var tall := (0.1 + 0.009 * (g - 5)) * (1.0 - 0.2 * k)
			Tailor.horn(b, Tailor.curve([base, base + Vector3(side * 0.03, 0.48, -0.1) * tall + Vector3(side * 0.012, 0, 0), base + Vector3(side * 0.62, 1.0, -0.3) * tall], 3), Cuts.spread([1.0, 0.75, 0.4, 0.0], 7, 0.017), [night, metal, q.steel], false, 6)
	if rank == Regalia.CHATUR:
		ChaturGearArt._ga_kranok(b, at + Vector3(side * 0.05, 0.03, 0.06), 0.13, 0.07, -side * 1.1, metal, side, false, 0.01)


static func _belt(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var night: Color = q.night
	var rim: Color = metal if g >= 1 else q.leather
	var r := Vector2(0.139, 0.126)
	# The sash.
	Cuts.band(b, Vector3(0, 0.086, -0.005), Basis.IDENTITY, r, [Vector2(0.0, 0.032), Vector2(0.01, 0.02), Vector2(0.007, 0.0), Vector2(0.011, -0.02), Vector2(0.0, -0.03)], [q.scarf[0], q.scarf[1], q.scarf[2], q.scarf[1], q.scarf[2]])
	# The skirt of blades, dark on dark with lit edges: parted in front, longest behind.
	var long := 0.115 + 0.007 * g
	if g >= 4:
		for s: float in [-1.0, 1.0]:
			for k in 3:
				var yaw := s * (163.0 - 36.0 * k)
				Tailor.panel(b, Cuts.round_at(yaw, r, 0.07), Cuts.facing(yaw, 10.0, s * 4.0), 0.21 + 0.009 * (g - 4) - 0.02 * k, 0.092, [q.scarf[2], q.scarf[1]], rim, "flame", 0.04, 0.1, 0.0, s * 0.014, 0.005, false, 7)
	for k in 6:
		var yaw := [50.0, 95.0, 145.0, 215.0, 265.0, 310.0][k] as float
		var near := 0.84 if k in [0, 5] else (1.0 if k in [1, 4] else 1.22)
		Tailor.panel(b, Cuts.round_at(yaw, r + Vector2(0.007, 0.007), 0.074), Cuts.facing(yaw, 13.0), long * near, 0.112, [night.lightened(0.12), night], rim, "flame", 0.024, 0.11, 0.006, 0.0, 0.005 + 0.0002 * g, false, 6)
	if g >= 6:
		# Short plates over the hips.
		for s: float in [-1.0, 1.0]:
			for k in 2:
				var yaw := s * (72.0 + 46.0 * k)
				Tailor.panel(b, Cuts.round_at(yaw, r + Vector2(0.016, 0.016), 0.08), Cuts.facing(yaw, 20.0), long * 0.58, 0.092, [metal.lightened(0.18), metal], q.steel, "point", 0.012, 0.16, 0.008, 0.0, 0.004, false, 5)
	# In front: the sash's knot at the hip with its two ends, and from the stars a long blade.
	var hip := Cuts.round_at(34.0, r + Vector2(0.012, 0.012), 0.084)
	for k in 2:
		Cuts.ribbon(b, hip, Cuts.facing(34.0, 8.0, 7.0 - 18.0 * k), 0.15 + 0.008 * g - 0.03 * k, 0.03, 0.046, q.scarf, rim if g >= 2 else null, 0.008, 0.8, 0.02, 6)
	Cuts.orb(b, hip + Vector3(0.002, 0, 0.004), 0.021, q.scarf[0], false)
	if g >= 5:
		Tailor.panel(b, Vector3(0, 0.074, 0.132), Cuts.facing(0.0, 5.0), 0.15 + 0.007 * (g - 5), 0.07, [night.lightened(0.15), night], metal, "flame", 0.008, 0.14, 0.007, 0.0, 0.005, false, 7)
		Tailor.jewel(b, Vector3(0, 0.02, 0.152), Basis.IDENTITY, Vector3(0.018, 0.034, 0.01), q.gem, metal, "drop")
	if g >= 2:
		Tailor.jewel(b, Vector3(0, 0.086, 0.13), Basis.IDENTITY, Vector3(0.046, 0.04, 0.016) * (1.0 + 0.02 * g), q.gem, metal, "square" if g < 4 else "oval")
	if g >= 8:
		for s: float in [-1.0, 1.0]:
			Tailor.horn(b, Tailor.curve([Vector3(s * 0.024, 0.086, 0.134), Vector3(s * 0.06, 0.066, 0.13), Vector3(s * 0.088, 0.092, 0.112), Vector3(s * 0.096, 0.125, 0.1)], 2), Cuts.spread([1, 0.9, 0.6, 0.0], 7, 0.0125), [metal, q.steel], false, 6)
	# Throwing knives at the right hip.
	for k in 2 + int(g >= 3):
		var yaw := -58.0 - 15.0 * k
		var at := Cuts.round_at(yaw, r + Vector2(0.024, 0.024), 0.066)
		var turned := Cuts.facing(yaw, 9.0)
		Cuts.blade(b, [at, at + turned * Vector3(0, -0.035, 0), at + turned * Vector3(0, -0.075, 0)], [0.009, 0.013, 0.0], [0.009, 0.013, 0.0], 0.006, [q.steel], [metal], turned.z)
		Tailor.horn(b, [at, at + turned * Vector3(0, 0.03, 0)], [0.007, 0.009], [q.leather, metal], false, 5)


static func _helm(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var night: Color = q.night
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := Vector3(0, 0.205, 0.002)
	var r := Vector2(0.186, 0.176)
	# The headband, its two ends flying from a knot behind the right ear.
	Cuts.band(b, at, tilt, r, [Vector2(0.0, 0.019), Vector2(0.006, 0.011), Vector2(0.006, -0.011), Vector2(0.0, -0.019)], [q.scarf[0], q.scarf[1], q.scarf[1], q.scarf[2]], -180, 180, 24)
	var knot := Vector3(-0.17, 0.222, -0.12)
	for k in 2:
		Cuts.ribbon(b, knot, Cuts.facing(-128.0 - 20.0 * k, 38.0 - 14.0 * k, 10.0 - 26.0 * k), 0.17 + 0.012 * mini(g, 7) - 0.03 * k, 0.026, 0.042, q.scarf, metal if g >= 2 else null, 0.018, 0.9, 0.02, 7)
	Cuts.orb(b, knot, 0.02, q.scarf[0], false)
	# The forehead plate: iron, then a blade over the brow.
	var brow := Vector3(0, 0.225, 0.185)
	if g < 2:
		Cuts.band(b, at, tilt, r, [Vector2(0.007, 0.03), Vector2(0.012, 0.024), Vector2(0.012, -0.018), Vector2(0.007, -0.024)], [metal.darkened(0.2), metal.lightened(0.3), metal, metal.darkened(0.25)], -27.0, 27.0, 6)
		if g == 1:
			Tailor.jewel(b, brow + Vector3(0, 0.002, 0.006), tilt, Vector3(0.026, 0.034, 0.012), q.gem, metal.darkened(0.2), "drop")
		return
	var s := 0.86 + 0.04 * g
	for side: float in [-1.0, 1.0]:
		var path := Tailor.curve([brow + Vector3(0, -0.02, 0.006), brow + Vector3(side * 0.06, 0.012, -0.008), brow + Vector3(side * 0.128, 0.022, -0.058), brow + Vector3(side * 0.196, 0.066, -0.16)], 3)
		Cuts.blade(b, path, Cuts.spread([0.9, 1.0, 0.7, 0.0], 10, 0.021 * s), Cuts.spread([0.9, 1.0, 0.7, 0.0], 10, 0.021 * s), 0.01, [night.lightened(0.15)] if rank != Regalia.HEAVEN else [metal.lightened(0.2)], [metal, q.steel], Vector3(side * 0.5, 0.1, 1.0).normalized())
	Tailor.jewel(b, brow + Vector3(0, 0.0, 0.01), tilt, Vector3(0.036, 0.054, 0.018) * s, q.gem, metal, "drop")
	if g < 8:
		_moon_horns(b, brow, q, 0.074 + 0.021 * (g - 2), g)
	if g >= 4 and g < 8:
		# Swept blades at the temples, one more a star.
		for side: float in [-1.0, 1.0]:
			for k in g - 3:
				_swept(b, side, k, 0.12 + 0.012 * g, q)
	if g == 7:
		_eclipse(b, q, 0.13, 0)
	if g >= 8:
		for side: float in [-1.0, 1.0]:
			for k in 3 + int(g >= 10):
				_swept(b, side, k, 0.2 + 0.012 * (g - 8), q)
		if rank == Regalia.CHATUR:
			_reaper_crown(b, q)
		else:
			_mask(b, q, g)
			_moon_horns(b, Vector3(0, 0.3, 0.155), q, 0.2 + 0.018 * (g - 8), g)
			if g >= 9:
				_eclipse(b, q, 0.17 + 0.02 * (g - 9), 8 if g == 9 else 12)


## A blade swept back and up from the temple.
static func _swept(b: Dictionary, side: float, k: int, long: float, q: Dictionary) -> void:
	var root := Vector3(side * 0.184, 0.222 - 0.012 * k, 0.03 - 0.035 * k)
	var a := deg_to_rad(74.0 - 24.0 * k)
	var dir := Vector3(side * 0.42 * cos(a) + side * 0.16, sin(a), -0.75 * cos(a) - 0.12).normalized()
	var path := Tailor.curve([root, root + dir * long * 0.5 + Vector3(side * 0.02, 0, 0), root + dir * long + Vector3(-side * 0.02, 0.012, -0.02)], 3)
	Cuts.blade(b, path, Cuts.spread([0.6, 1.0, 0.7, 0.0], 7, 0.02), Cuts.spread([0.6, 1.0, 0.7, 0.0], 7, 0.02), 0.008, [q.night, q.scarf[1]] if k % 2 == 0 else [q.metal, q.metal.lightened(0.3)], [q.metal, q.steel], Vector3(side, 0.1, 0.35).normalized())


## The crescent: two horns rising from the brow in a moon.
static func _moon_horns(b: Dictionary, at: Vector3, q: Dictionary, size: float, g: int) -> void:
	for side: float in [-1.0, 1.0]:
		var pts := []
		for k in 8:
			var a := deg_to_rad(-90.0 + 20.0 * k)
			pts.append(at + Vector3(side * cos(a) * size * 0.78, (sin(a) + 1.0) * size * 0.78 + 0.006, 0.004 - 0.16 * size * k / 7.0))
		Cuts.blade(b, pts, Cuts.spread([1.0, 0.9, 0.62, 0.0], 8, 0.11 * size + 0.004), Cuts.spread([1.0, 0.9, 0.62, 0.0], 8, 0.11 * size + 0.004), 0.011, [(q.metal as Color).lightened(0.25), q.steel], [q.metal, (q.gem as Color) if g >= 5 else q.metal], Vector3.BACK)


## A black sun in a ring of light behind the head.
static func _eclipse(b: Dictionary, q: Dictionary, r: float, rays: int) -> void:
	var hub := Vector3(0, 0.36, -0.15)
	var pts := [[], [], [], []]
	var cols := [[], [], [], []]
	var dark: Color = q.night if (q.night as Color).v < 0.6 else q.scarf[1]
	for k in 25:
		var a := TAU * k / 24.0
		var d := Vector3(cos(a), sin(a), 0)
		for e in 4:
			pts[e].append(hub + d * r * [0.7, 0.88, 0.96, 1.05][e] + Vector3(0, 0, [0.0, 0.004, 0.01, 0.0][e]))
			cols[e].append([dark, dark.lightened(0.1), q.metal, (q.metal as Color).darkened(0.2)][e])
	Tailor.sheet(b, pts, cols, hub - Vector3(0, 0, 1))
	for k in rays:
		var a := TAU * (k + 0.5) / rays
		var d := Vector3(cos(a), sin(a), 0)
		var long := 0.09 if k % 2 == 0 else 0.055
		Cuts.blade(b, [hub + d * r, hub + d * (r + long * 0.4), hub + d * (r + long)], [0.008, 0.016, 0.0], [0.008, 0.016, 0.0], 0.007, [q.gem], [q.gem], Vector3.BACK, true)


## The demon's half mask worn pushed up on the hair.
static func _mask(b: Dictionary, q: Dictionary, g: int) -> void:
	var at := Vector3(0, 0.265, 0.045)
	var turned := Basis(Vector3.RIGHT, -0.42)
	var face: Color = Color("fff4ea") if g != 8 else Color("b81230")
	Tailor.plate(b, at, turned, Vector3(0.15, 0.1, 0.152), 58.0, 42.0, -22.0, [face.lightened(0.15), face, face.darkened(0.12)], q.metal, 16.0, 0.06, 0.12, 0.0, false, 10, 6)
	for side: float in [-1.0, 1.0]:
		# Eyes of light under angry brows, and two fangs.
		var eye := at + turned * Vector3(side * 0.06, 0.014, 0.144)
		Cuts.blade(b, [eye + turned * Vector3(-side * 0.03, -0.012, 0.004), eye, eye + turned * Vector3(side * 0.034, 0.018, -0.014)], [0.003, 0.012, 0.0], [0.003, 0.009, 0.0], 0.01, [q.gem.lightened(0.4)], [q.gem], (turned * Vector3(side * 0.4, 0, 1)).normalized(), true)
		Cuts.blade(b, [eye + turned * Vector3(-side * 0.04, 0.012, 0.012), eye + turned * Vector3(0, 0.026, 0.008), eye + turned * Vector3(side * 0.05, 0.05, -0.016)], [0.005, 0.012, 0.0], [0.005, 0.008, 0.0], 0.012, [q.metal], [q.metal.darkened(0.3)], (turned * Vector3(side * 0.4, 0, 1)).normalized())
		Tailor.horn(b, [at + turned * Vector3(side * 0.036, -0.03, 0.146), at + turned * Vector3(side * 0.04, -0.062, 0.15)], [0.009, 0.0], [Color("fffaf0")], false, 5)


## The reaper's crown: a ring of scythe blades about a great crescent, a black moon in it.
static func _reaper_crown(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var hot: Color = q.cloth
	Tailor.crown(b, Vector3(0, 0.285, -0.02), Basis(Vector3.RIGHT, -0.1), Vector2(0.158, 0.155), 0.036, 9, 0.12, gold, hot, "flame", -160.0, 160.0, 0.025)
	Tailor.crown(b, Vector3(0, 0.355, -0.03), Basis(Vector3.RIGHT, -0.1), Vector2(0.106, 0.104), 0.028, 7, 0.1, gold, q.night, "flame", -170.0, 170.0, 0.016)
	Tailor.turn(b, Vector3(0, 0.35, -0.035), Basis(Vector3.RIGHT, -0.1), [Vector2(0.0, 0.3), Vector2(0.007, 0.23), Vector2(0.022, 0.17), Vector2(0.014, 0.155), Vector2(0.036, 0.11), Vector2(0.026, 0.095), Vector2(0.1, 0.0)], [gold.lightened(0.4), gold, hot, gold, hot, gold, q.night], 10)
	_moon_horns(b, Vector3(0, 0.27, 0.165), q, 0.17, 11)
	_eclipse(b, q, 0.25, 12)
	# The scythes over the halo.
	for side: float in [-1.0, 1.0]:
		var pts := []
		for k in 9:
			var a := deg_to_rad(-20.0 + 14.0 * k)
			pts.append(Vector3(side * cos(a) * 0.36, 0.34 + sin(a) * 0.36, -0.17))
		Cuts.blade(b, pts, Cuts.spread([0.4, 1.0, 0.8, 0.0], 9, 0.034), Cuts.spread([0.2, 0.5, 0.4, 0.0], 9, 0.034), 0.012, [q.night, hot], [gold, q.steel], Vector3.BACK)
		var face := Basis(Vector3.UP, side * 0.75)
		ChaturGearArt._ga_kranok(b, Vector3(side * 0.198, 0.15, 0.04), 0.16, 0.085, -side * 0.42, gold, side, false, 0.01, face)
	Tailor.jewel(b, Vector3(0, 0.24, 0.198), Basis(Vector3.RIGHT, -0.14), Vector3(0.05, 0.07, 0.024), q.glow, gold, "drop")


static func _boots(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var night: Color = q.night
	var rim: Color = metal if g >= 1 else q.leather
	# Bound shins: wraps of the scarf's silk over the boot.
	Cuts.band(b, Vector3(0, -0.012, 0), Basis.IDENTITY, Vector2(0.055, 0.058), [Vector2(0.0, 0.026), Vector2(0.008, 0.018), Vector2(0.004, 0.006), Vector2(0.01, -0.004), Vector2(0.005, -0.016), Vector2(0.011, -0.026), Vector2(0.004, -0.036)], [rim, q.scarf[1], q.scarf[2], q.scarf[1], q.scarf[2], q.scarf[1], rim], -180, 180, 12)
	if g < 1:
		return
	Tailor.panel(b, Vector3(0, 0.05 + 0.002 * g, 0.068), Cuts.facing(0.0, 2.0), 0.112 + 0.004 * g, 0.062 + 0.001 * g, [night.lightened(0.16), night] if g < 4 else [metal.lightened(0.18), metal.darkened(0.05)], metal if g < 4 else q.steel, "flame", 0.004, 0.22, 0.008, 0.0, 0.0045, false, 6)
	if g >= 4:
		for side: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 7):
				var root := Vector3(side * 0.056, 0.0 - 0.024 * k, -0.012)
				var tip := root + Vector3(side * 0.03, 0.05 - 0.02 * k + 0.003 * g, -0.055 - 0.003 * g)
				Cuts.blade(b, [root, root.lerp(tip, 0.5) + Vector3(side * 0.01, -0.006, 0), tip], [0.02, 0.018, 0.0], [0.02, 0.018, 0.0], 0.008, [night.lightened(0.2)] if k % 2 else [metal], [q.steel], Vector3(side, 0.3, 0.7).normalized())
	if g >= 3:
		Tailor.jewel(b, Vector3(0, 0.02, 0.09), Basis.IDENTITY, Vector3(0.022, 0.032, 0.011) * (1.0 + 0.02 * g), q.gem, metal, "drop")


static func _ring(b: Dictionary, q: Dictionary, g: int) -> void:
	Cuts.finger(b, q.metal)
	_moon_horns(b, Vector3(0, -0.012, 0.028), q, 0.024 + 0.0012 * g, g)
	Tailor.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.022, 0.028, 0.01) * (1.0 + 0.02 * g), q.gem, q.metal, "drop")


static func _amulet(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var hang := Vector3(0, -0.042, 0.124)
	Tailor.horn(b, Tailor.curve([Vector3(-0.078, 0.07, 0.066), Vector3(-0.044, 0.0, 0.112), hang, Vector3(0.044, 0.0, 0.112), Vector3(0.078, 0.07, 0.066)], 3), Cuts.spread([1, 1], 13, 0.0036), [metal], false, 4)
	_moon_horns(b, hang + Vector3(0, -0.022, 0.0), q, 0.034 + 0.0014 * g, g)
	Tailor.jewel(b, hang + Vector3(0, 0.0, 0.005), Basis.IDENTITY, Vector3(0.022, 0.03, 0.012) * (1.0 + 0.02 * g), q.gem, metal, "drop")
