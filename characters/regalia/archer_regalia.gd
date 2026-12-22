extends RefCounted
## The archer's clothes: a forest ranger who grows into the hawk. A hood thrown back over a
## jerkin, a quiver at the hip and one feather in the band (Lv.1-30); a mantle of leaves and
## a hawk clasp (Lv.50); a feathered half cape and hawk circlet (Lv.100); then each star
## adds a layer: leaf coat tails, winged shoulders, a crest, a ruff of tail feathers. The
## sets wear the hawk itself, ★500 its white and jade heavenly bird, the Chatur is Garuda.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")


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


## The feather colours of each rank: [param plume] the long feathers from root to tip,
## [param down] the short ones over them.
static func _dye(q: Dictionary, rank: int) -> Dictionary:
	var cloth: Color = q.cloth
	q["plume"] = [q.deep, cloth, cloth.lightened(0.22)]
	q["down"] = [cloth.lightened(0.1), cloth.lightened(0.42)]
	match rank:
		Regalia.PLAIN, Regalia.PLAIN + 1, Regalia.PLAIN + 2:
			q["deep"] = Color("4f6b3a")
			q["plume"] = [Color("55703c"), Color("7a9450"), Color("c8d890")]
			q["down"] = [Color("7a9450"), Color("b8cc80")]
		Regalia.PLAIN + 7, Regalia.PLAIN + 9:
			q["plume"] = [Color("1c5a3c"), Color("35995c"), Color("d4ec9a")]
			q["down"] = [Color("fff6dc"), Color("ffffff")]
			q["deep"] = Color("2a6446")
			q["light"] = Color("fffaf0")
		0:
			q["plume"] = [Color("1f5a40"), Color("2f8a58"), Color("9ad878")]
			q["down"] = [Color("3f9a5a"), Color("d8f0a0")]
		1:
			q["plume"] = [Color("1f4a72"), Color("2f7fae"), Color("a8ecff")]
			q["down"] = [Color("5fb8dc"), Color("f0fdff")]
		2:
			q["plume"] = [Color("2a5a90"), Color("5a9ad8"), Color("ffffff")]
			q["down"] = [Color("ffffff"), Color("cfe8ff")]
		3:
			q["plume"] = [Color("241a38"), Color("4a3a6a"), Color("c78af0")]
			q["down"] = [Color("5a4a80"), Color("ffd890")]
		Regalia.DIVINE:
			q["down"] = [Color("bfe8cc"), Color("fff6dc")]
		Regalia.SET:
			q["plume"] = [Color("0f4a30"), Color("1f8a55"), Color("7dffc0")]
			q["down"] = [Color("d8f4e2"), Color("ffffff")]
		Regalia.SKY:
			q["plume"] = [Color("3a8ab0"), Color("8fe3ff"), Color("ffffff")]
			q["down"] = [Color("ffffff"), Color("d2fff0")]
		Regalia.HEAVEN:
			q["plume"] = [Color("ffffff"), Color("fffaf0"), Color("5fdcae")]
			q["down"] = [Color("3fc898"), Color("c8ffe8")]
		Regalia.CHATUR:
			q["plume"] = [Color("06401a"), Color("12ab2a"), Color("9cf06a")]
			q["down"] = [Color("ffffff"), Color("d8ffcf")]
	return q


static func _chest(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var cloth: Color = q.cloth
	var leather: Color = q.leather if g < 8 else q.dark
	# The jerkin: two lapels over a light shirt.
	Tailor.plate(b, Vector3(0, 0.0, -0.005), Basis.IDENTITY, Vector3(0.118, 0.13, 0.106), 78.0, 38.0, -42.0, [cloth.lightened(0.08), cloth], metal if g >= 1 else leather, 14.0, 0.05, 0.14, 0.0, false, 10, 5)
	for s: float in [-1.0, 1.0]:
		Tailor.panel(b, Vector3(s * 0.058, 0.082, 0.07), Basis(Vector3.UP, s * 0.35) * Basis(Vector3.BACK, s * 0.34) * Basis(Vector3.RIGHT, -0.22), 0.13, 0.062, [leather.lightened(0.12), leather], metal if g >= 1 else leather.lightened(0.3), "point", 0.0, 0.16, 0.0, 0.0, 0.004, false, 5)
	# The hood thrown back: a cowl round the neck, its point on the shoulder blades.
	var hood: Color = q.deep if g < 8 else cloth
	Cuts.roll(b, Vector3(0, 0.094, -0.004), Basis(Vector3.RIGHT, 0.16), Vector2(0.094, 0.086), 0.026 if g < 8 else 0.022, [hood.lightened(0.25), hood, hood.darkened(0.25)], -0.25)
	Tailor.panel(b, Vector3(0, 0.1, -0.098), Cuts.facing(180.0, 16.0), 0.13, 0.17, [hood.lightened(0.15), hood], metal if g >= 2 else null, "point", 0.012, 0.34, 0.0, 0.0, 0.005, false, 6)
	if g >= 2:
		_mantle(b, q, g)
	if g >= 3:
		_cape(b, q, g)
	# The strap of the quiver and its clasp.
	if g < 3:
		for s: float in [1.0, -1.0]:
			Cuts.blade(b, Tailor.curve([Vector3(-0.1, 0.085, s * 0.062), Vector3(-0.01, 0.01, s * 0.118), Vector3(0.1, -0.09, s * 0.085)], 3), Cuts.spread([1, 1], 7, 0.012), Cuts.spread([1, 1], 7, 0.012), 0.006, [leather.lightened(0.15)], [leather.darkened(0.2)], Vector3(0, 0, s))
		Tailor.jewel(b, Vector3(-0.01, 0.012, 0.122), Basis.IDENTITY, Vector3(0.036, 0.036, 0.014), q.gem, metal, "square" if g == 0 else "oval")
	else:
		_clasp(b, Vector3(0, 0.03, 0.118), q, g)
	if g >= 7:
		_ruff(b, q, g)
	if rank == Regalia.CHATUR:
		# The jewelled collar of a god.
		for k in 7:
			var yaw := (k - 3) * 24.0
			ChaturGearArt._ga_leaf(b, Cuts.round_at(yaw, Vector2(0.112, 0.118), 0.074), 0.042, 0.062, PI, metal, q.cloth if k % 2 == 1 else Color("ffffff"), 0.006)


## Leaves of cloth and feathers round the shoulders: front and back, clear of the arms.
static func _mantle(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var long := 0.075 + 0.006 * g
	var rows := 1 if g < 4 else 2
	for row in rows:
		var fill: Array = q.plume if row == 0 else q.down
		var reach := Vector2(0.112 + 0.006 * row, 0.094 + 0.008 * row)
		var y := 0.076 + 0.018 * row
		var l := long * (1.0 if row == 0 else 0.62)
		for s: float in [-1.0, 1.0]:
			for k in (2 if row == 0 else 0):
				var yaw := s * (40.0 + 28.0 * k)
				Cuts.quill(b, Cuts.round_at(yaw, reach, y), Cuts.facing(yaw, 24.0, -s * 12.0), l * (1.0 + 0.12 * k), 0.07, fill, metal, 0.01, 0.0, false, 4)
			for k in 3:
				var yaw := s * (178.0 - 26.0 * (k + 0.5) - 6.0 * row)
				Cuts.quill(b, Cuts.round_at(yaw, reach, y), Cuts.facing(yaw, 18.0), l * 1.12, 0.062, fill, metal, 0.01, 0.0, false, 4)


## The cape: two leaves of cloth beside the wing roots, fringed with long tail feathers.
static func _cape(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var long: float = 0.2 + 0.014 * (g - 3)
	for s: float in [-1.0, 1.0]:
		var turned := Cuts.facing(180.0, 10.0, s * -5.0)
		var root := Vector3(s * 0.066, 0.08, -0.1)
		for k in 3:
			var x := (float(k) - 1.0) * 0.036
			var at := root + turned * Vector3(x, -long * (0.62 - 0.04 * absf(k - 1.0)), 0.014 + 0.004 * k)
			Cuts.quill(b, at, turned * Basis(Vector3.BACK, (k - 1) * 0.16) * Basis(Vector3.RIGHT, -0.1), long * (0.66 if k == 1 else 0.56), 0.05, q.plume, metal, 0.02, 0.0, false, 5)
		Tailor.cape(b, root, turned, long * 0.86, 0.1, 0.128, [q.cloth, q.cloth, q.deep], metal, 2, 0.02, "round", 0.007)


## The hawk's face on the breast between two small wings.
static func _clasp(b: Dictionary, at: Vector3, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var s := 0.05 + 0.0024 * g
	for side: float in [-1.0, 1.0]:
		var basis := Basis(Vector3.UP, side * 0.3) if side > 0.0 else Basis(Vector3.UP, -0.3) * Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3.BACK)
		for k in 3:
			var a := deg_to_rad(52.0 - 34.0 * k)
			var dir := Vector3(cos(a), sin(a), 0)
			Cuts.quill(b, at + basis * Vector3(0.008, 0.0, 0.0), basis * Cuts.aim(dir), s * (1.35 - 0.24 * k), s * 0.42, [metal, metal.lightened(0.25)], q.edge, 0.0, 0.0, false, 4)
	Tailor.jewel(b, at + Vector3(0, 0, 0.006), Basis.IDENTITY, Vector3(s * 0.7, s * 0.95, 0.016), q.gem, metal, "drop")


## A hawk's tail spread behind the shoulders, seen from the front past the neck.
static func _ruff(b: Dictionary, q: Dictionary, g: int) -> void:
	var n := 3 if g < 10 else 4
	for s: float in [-1.0, 1.0]:
		for k in n:
			var a := deg_to_rad(18.0 + 24.0 * k)
			var dir := Vector3(s * cos(a), sin(a), -0.34)
			var long := (0.15 + 0.009 * (g - 7)) * (1.0 - 0.1 * k)
			Cuts.quill(b, Vector3(s * (0.1 - 0.014 * k), 0.088, -0.086), Cuts.aim(dir, Vector3(0, 0.25, 1)), long, 0.058, q.plume, q.metal, 0.02, 0.0, false, 5)


static func _pauldron(b: Dictionary, q: Dictionary, g: int, rank: int, side: float) -> void:
	var metal: Color = q.metal
	var plate: Array = [q.leather.lightened(0.15), q.leather] if g < 2 else ([q.cloth.lightened(0.15), q.cloth] if g < 8 else [metal.lightened(0.25), metal])
	var out := Cuts.facing(side * 90.0)
	var at := Vector3(side * -0.008, -0.008, 0)
	# Feathers under the plates fall over the arm.
	if g >= 2:
		var n := 5
		for row in (1 if g not in [5, 6, 7, 10] else 2):
			for k in n - row:
				var yaw := side * 90.0 + (k - (n - row - 1) * 0.5) * 34.0
				var root := at + Cuts.round_at(yaw, Vector2(0.056, 0.056), 0.03 + 0.012 * row)
				Cuts.quill(b, root, Cuts.facing(yaw, 32.0 + 8.0 * row), (0.082 + 0.0045 * g) * (1.0 if row == 0 else 0.68), 0.052, q.plume if row == 0 else q.down, metal, 0.012, 0.0, false, 4)
	# The leaf-shaped plates, one over the other.
	var lames := 1 if g < 4 else (2 if g < 8 else 3)
	for k in lames:
		var grow := 1.0 + 0.012 * g - 0.12 * k
		Tailor.plate(b, at + Vector3(side * 0.006 * k, 0.012 * k, 0), out * Basis(Vector3.RIGHT, -0.12 - 0.16 * k), Vector3(0.072, 0.064, 0.07) * grow, 88.0, 88.0, 4.0 + 13.0 * k, plate, metal if g >= 1 else q.leather.darkened(0.3), 20.0, 0.05, 0.2, 0.06, false, 8, 4)
	if g >= 1:
		Tailor.jewel(b, at + Vector3(side * 0.054, 0.046, 0.018) * (1.0 + 0.012 * g), out * Basis(Vector3.UP, -side * 0.5) * Basis(Vector3.RIGHT, -0.7), Vector3(0.026, 0.034, 0.012), q.gem, metal, "drop")
	if g >= 5:
		# The hawk's wing rising from the shoulder.
		var up := Basis(Vector3.UP, -side * 0.35) if side > 0.0 else Basis(Vector3.UP, 0.35) * Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3.BACK)
		Cuts.wing(b, at + Vector3(side * 0.045, 0.052, -0.022), up, 0.105 + 0.011 * (g - 5), 3 if g < 8 else 4, q.plume, metal, metal, 66.0, 2.0, q.down)
	if rank == Regalia.CHATUR:
		for k in 2:
			ChaturGearArt._ga_kranok(b, at + Vector3(side * (0.03 + 0.04 * k), 0.06 - 0.03 * k, 0.045), 0.15 - 0.03 * k, 0.08, -side * (0.5 + 0.5 * k), metal, side, false, 0.01)


static func _belt(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var leather: Color = q.leather
	Cuts.band(b, Vector3(0, 0.088, -0.005), Basis.IDENTITY, Vector2(0.139, 0.126), [Vector2(0.0, 0.026), Vector2(0.008, 0.02), Vector2(0.01, -0.02), Vector2(0.0, -0.026)], [metal if g >= 2 else leather.lightened(0.2), leather.lightened(0.1), leather.darkened(0.1), metal if g >= 2 else leather.darkened(0.25)])
	# The skirt of leaves: parted in front, longer behind.
	var r := Vector2(0.142, 0.13)
	var long := 0.1 + 0.008 * g
	var rim: Color = metal if g >= 1 else leather.darkened(0.15)
	if g >= 4:
		# The under-layer: long coat tails of feathers.
		for s: float in [-1.0, 1.0]:
			for k in 3:
				var yaw := s * (168.0 - 33.0 * k)
				Cuts.quill(b, Cuts.round_at(yaw, r, 0.074), Cuts.facing(yaw, 11.0), 0.215 + 0.009 * (g - 4) - 0.022 * k, 0.1, q.plume, rim, 0.045, 0.0, false, 6)
	Cuts.skirt(b, 52.0, 308.0, 7, r + Vector2(0.008, 0.008), 0.078, long, 0.102, [q.cloth, q.cloth, q.light] if g < 4 else [q.deep, q.cloth], rim, "point", 15.0, 0.02, 0.28, 0.005)
	if g >= 6:
		for s: float in [-1.0, 1.0]:
			for k in 2:
				var yaw := s * (74.0 + 44.0 * k)
				Cuts.quill(b, Cuts.round_at(yaw, r + Vector2(0.016, 0.016), 0.084), Cuts.facing(yaw, 20.0), long * 0.66, 0.088, q.down, rim, 0.02, 0.0, false, 4)
	# In front two short leaves, from the stars on a long tabard feather.
	for s: float in [-1.0, 1.0]:
		Tailor.panel(b, Vector3(s * 0.052, 0.076, 0.125), Cuts.facing(s * 20.0, 8.0, s * 6.0), 0.085 + 0.005 * g, 0.068, [leather.lightened(0.1), leather] if g < 4 else [q.cloth, q.deep], rim, "point", 0.008, 0.12, 0.0, 0.0, 0.0045, false, 5)
	if g >= 5:
		Cuts.quill(b, Vector3(0, 0.074, 0.136), Cuts.facing(0.0, 5.0), 0.15 + 0.008 * (g - 5), 0.066, q.plume, metal, 0.012, 0.0, false, 6)
	Tailor.jewel(b, Vector3(0, 0.088, 0.13), Basis.IDENTITY, Vector3(0.042, 0.042, 0.014) * (1.0 + 0.02 * g), q.gem if g >= 1 else metal, metal, "square" if g < 3 else "oval")
	if g >= 8:
		for s: float in [-1.0, 1.0]:
			for k in 2:
				Cuts.quill(b, Vector3(s * 0.02, 0.09, 0.132), Cuts.aim(Vector3(s, 0.32 - 0.5 * k, -0.18)), 0.085 - 0.014 * k, 0.03, [metal, metal.lightened(0.2)], q.edge, 0.0, 0.0, false, 4)
	_quiver(b, q, g)
	if g < 3:
		# A forager's pouch.
		var hip := Cuts.facing(-62.0, 0.0)
		Tailor.panel(b, Cuts.round_at(-62.0, r + Vector2(0.012, 0.012), 0.074), hip, 0.062, 0.062, [leather.lightened(0.25), leather], leather.darkened(0.3), "round", 0.0, 0.5, 0.0, 0.0, 0.004, false, 5)


## The quiver at the hip, slung behind the left leg: a horn of leather with bright fletching.
static func _quiver(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var body: Color = q.leather if g < 4 else (q.deep if g < 10 else Color("fffaf0"))
	var s := 1.0 + 0.022 * g
	var basis := Basis(Vector3.BACK, -0.42) * Basis(Vector3.RIGHT, -0.34)
	var at := Vector3(0.166, 0.055, -0.088)
	Tailor.turn(b, at, basis, [Vector2(0.034, 0.085) * s, Vector2(0.041, 0.09) * s, Vector2(0.041, 0.07) * s, Vector2(0.036, 0.064) * s, Vector2(0.031, -0.05) * s, Vector2(0.036, -0.056) * s, Vector2(0.03, -0.085) * s, Vector2(0.0, -0.1) * s], [metal, metal.lightened(0.3), metal, body.lightened(0.15), body, metal, metal.darkened(0.1), metal], 9)
	var n := 3 if g < 5 else 4
	for k in n:
		var a := TAU * k / n + 0.5
		var root := at + basis * Vector3(cos(a) * 0.017, 0.07, sin(a) * 0.017) * s
		var up := (basis * Vector3(cos(a) * 0.16, 1.0, sin(a) * 0.16)).normalized()
		var top := root + up * (0.075 + 0.012 * (k % 2)) * s
		Tailor.horn(b, [root, top], [0.004, 0.004], [Color("e8d2a0")], false, 4)
		for f in 2:
			Cuts.quill(b, top + up * 0.018, Cuts.aim(-up, Basis(up, PI * 0.5 * f + 0.6) * basis.z), 0.05 * s, 0.03 * s, [q.down[1], q.down[0]] if k % 2 == 0 else [q.gem, q.light], null, 0.0, 0.0, false, 3)


static func _helm(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := Vector3(0, 0.205, -0.004)
	var r := Vector2(0.182, 0.169)
	var strip: Color = q.leather if g < 2 else metal
	var h := 0.011 + 0.0008 * g
	Cuts.band(b, at, tilt, r, [Vector2(0.0, h), Vector2(0.006, h * 0.6), Vector2(0.006, -h * 0.6), Vector2(0.0, -h)], [strip.lightened(0.25), strip, strip, strip.darkened(0.25)], -140, 140, 18)
	# The feathers behind the left ear: one, then more.
	var ear := Vector3(0.184, 0.222, -0.03)
	var count: int = [1, 2, 3, 3][g] if g < 4 else 0
	for k in count:
		var dir := Vector3(0.3 + 0.12 * k, 0.95 - 0.26 * k, -0.55 - 0.1 * k)
		Cuts.quill(b, ear, Cuts.aim(dir, Vector3(1, 0, 0.35)), 0.2 + 0.012 * g - 0.03 * k, 0.052, q.plume if k % 2 == 0 else q.down, metal if g >= 1 else null, -0.03, 0.0, false, 6)
	if g < 2:
		Tailor.jewel(b, ear + Vector3(0.008, -0.012, 0.012), Cuts.facing(80.0), Vector3(0.034, 0.034, 0.012), metal if g == 0 else q.gem, strip.lightened(0.2), "oval")
		return
	# The hawk's brow: a beak of metal over the forehead, brows swept back.
	var brow := Vector3(0, 0.226, 0.172)
	var s := 0.8 + 0.055 * g
	for side: float in ([-1.0, 1.0] if g < 8 else []):
		Cuts.blade(b, Tailor.curve([brow + Vector3(0, -0.012, 0.004), brow + Vector3(side * 0.06 * s, 0.018, -0.016), brow + Vector3(side * 0.118 * s, 0.04, -0.066), brow + Vector3(side * 0.186, 0.076 * s, -0.17)], 3), Cuts.spread([0.7, 1.0, 0.8, 0.0], 10, 0.017 * s), Cuts.spread([0.7, 1.0, 0.8, 0.0], 10, 0.017 * s), 0.009, [metal.lightened(0.3)], [metal.darkened(0.1)], Vector3(side * 0.45, 0.1, 1.0).normalized())
	Tailor.jewel(b, brow + Vector3(0, 0.008, 0.008), tilt, Vector3(0.036, 0.052, 0.018) * s, q.gem, metal, "drop")
	if g >= 3 and g < 8:
		# Small wings at the temples, larger with every star.
		_temple(b, q, 0.105 + 0.02 * (g - 3), 3 if g < 5 else 4, metal)
	if g >= 6 and g < 8:
		# The crest over the crown.
		for k in 5:
			var u := float(k) - 2.0
			Cuts.quill(b, Vector3(u * 0.03, 0.322 - 0.006 * absf(u), 0.03), Cuts.aim(Vector3(u * 0.17, 0.62, -0.8), Vector3(0, 0.8, 0.6)), 0.17 + 0.02 * (g - 6) - 0.018 * absf(u), 0.052, q.plume if k % 2 == 0 else q.down, metal, -0.03, 0.0, false, 5)
		Tailor.jewel(b, Vector3(0, 0.33, 0.07), Basis(Vector3.RIGHT, -0.8), Vector3(0.05, 0.05, 0.02), q.gem, metal, "oval")
	if g < 8:
		return
	# The hawk itself sits on the hair, its wings folded to the temples.
	_temple(b, q, 0.19 + 0.014 * (g - 8), 5, metal)
	if rank == Regalia.CHATUR:
		_garuda_crown(b, q)
		return
	Cuts.hawk(b, Vector3(0, 0.345, 0.075), Basis(Vector3.RIGHT, 0.12), 0.115 + 0.006 * (g - 8), q.down[0], metal, q.glow, 5, q.plume)
	if g >= 9:
		# A half ring of light with long rays behind the head.
		_sunrise(b, q, 0.24 if g == 9 else 0.27, 7 if g == 9 else 9)


static func _temple(b: Dictionary, q: Dictionary, long: float, n: int, bone: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var basis := Basis(Vector3.UP, 0.95) if side > 0.0 else Basis(Vector3.UP, -0.95) * Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3.BACK)
		Cuts.wing(b, Vector3(side * 0.187, 0.222, 0.0), basis, long, n, q.plume, q.metal, bone, 72.0, 8.0, q.down)


static func _sunrise(b: Dictionary, q: Dictionary, r: float, n: int) -> void:
	var hub := Vector3(0, 0.3, -0.17)
	var metal: Color = q.metal
	var pts := [[], [], []]
	var cols := [[], [], []]
	for k in 25:
		var a := deg_to_rad(-15.0 + 210.0 * k / 24.0)
		var d := Vector3(cos(a), sin(a), 0)
		for e in 3:
			pts[e].append(hub + d * (r + [-0.009, 0.0, 0.009][e]) + Vector3(0, 0, 0.006 if e == 1 else 0.0))
			cols[e].append([metal.darkened(0.1), metal.lightened(0.35), metal][e])
	Tailor.sheet(b, pts, cols, hub - Vector3(0, 0, 1))
	for k in n:
		var a := deg_to_rad(lerpf(0.0, 180.0, float(k) / (n - 1)))
		var d := Vector3(cos(a), sin(a), 0)
		var tall := 0.075 + 0.045 * sin(a)
		Cuts.blade(b, [hub + d * (r + 0.008), hub + d * (r + tall * 0.4), hub + d * (r + tall)], [0.008, 0.017, 0.0], [0.008, 0.017, 0.0], 0.008, [q.glow if k % 2 else metal.lightened(0.3)], [q.glow if k % 2 else metal], Vector3.BACK, k % 2 == 1)


## Garuda's crown: a beaked gold mask over the brow, tiers of leaves and flame to a spire.
static func _garuda_crown(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var green: Color = q.cloth
	Cuts.hawk(b, Vector3(0, 0.322, 0.13), Basis(Vector3.RIGHT, 0.2), 0.108, gold, Color("fff0b8"), q.glow, 0)
	Tailor.crown(b, Vector3(0, 0.295, -0.03), Basis(Vector3.RIGHT, -0.12), Vector2(0.142, 0.138), 0.034, 9, 0.13, gold, green, "flame", -150.0, 150.0, 0.02)
	Tailor.crown(b, Vector3(0, 0.37, -0.045), Basis(Vector3.RIGHT, -0.12), Vector2(0.095, 0.092), 0.028, 7, 0.11, gold, Color("ffffff"), "flame", -160.0, 160.0, 0.012)
	Tailor.turn(b, Vector3(0, 0.365, -0.05), Basis(Vector3.RIGHT, -0.12), [Vector2(0.0, 0.33), Vector2(0.008, 0.26), Vector2(0.02, 0.2), Vector2(0.014, 0.185), Vector2(0.034, 0.14), Vector2(0.026, 0.125), Vector2(0.056, 0.07), Vector2(0.046, 0.055), Vector2(0.09, 0.0)], [gold.lightened(0.4), gold, gold, green, gold, green, gold, green, gold], 10)
	_sunrise(b, q, 0.3, 11)
	for side: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, side * 0.75)
		ChaturGearArt._ga_kranok(b, Vector3(side * 0.198, 0.15, 0.04), 0.2, 0.09, -side * 0.42, gold, side, false, 0.01, face)
	Tailor.jewel(b, Vector3(0, 0.236, 0.196), Basis(Vector3.RIGHT, -0.14), Vector3(0.05, 0.072, 0.024), q.glow, gold, "drop")


static func _boots(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var leather: Color = q.leather
	var top: Color = leather.lightened(0.12) if g < 4 else q.cloth
	# The folded cuff.
	Cuts.band(b, Vector3(0, -0.02, 0), Basis.IDENTITY, Vector2(0.058, 0.06), [Vector2(0.0, 0.016), Vector2(0.012, 0.012), Vector2(0.017, -0.03), Vector2(0.008, -0.034)], [top.lightened(0.2), top.lightened(0.1), top, metal if g >= 1 else top.darkened(0.3)], -180, 180, 12)
	if g >= 1:
		# The greave: a leaf of metal down the shin.
		var fill: Array = [leather, leather.darkened(0.1)] if g < 3 else [metal.lightened(0.2), metal]
		Tailor.panel(b, Vector3(0, 0.035 + 0.002 * g, 0.066), Cuts.facing(0.0, 4.0), 0.105 + 0.004 * g, 0.062 + 0.001 * g, fill, metal if g < 3 else q.edge, "point", 0.004, 0.24, 0.006, 0.0, 0.004, false, 6)
	if g >= 3:
		for side: float in [-1.0, 1.0]:
			for k in 2 + int(g >= 6):
				var dir := Vector3(side * 0.42, 0.5 + 0.34 * k, -0.7)
				Cuts.quill(b, Vector3(side * 0.058, -0.03 - 0.006 * k, -0.016), Cuts.aim(dir, Vector3(side, 0, 0.7)), 0.08 + 0.006 * g - 0.008 * k, 0.042, q.plume if k % 2 == 0 else q.down, metal, 0.0, 0.0, false, 4)
	if g >= 3:
		Tailor.jewel(b, Vector3(0, 0.0, 0.092), Basis.IDENTITY, Vector3(0.022, 0.032, 0.01) * (1.0 + 0.02 * g), q.gem, metal, "drop")
	if rank == Regalia.CHATUR:
		for side: float in [-1.0, 1.0]:
			ChaturGearArt._ga_kranok(b, Vector3(side * 0.062, -0.01, 0.02), 0.1, 0.05, -side * 0.5, metal, side, false, 0.007, Basis(Vector3.UP, side * 0.9))


static func _ring(b: Dictionary, q: Dictionary, g: int) -> void:
	Cuts.finger(b, q.metal)
	for side: float in [-1.0, 1.0]:
		for k in 1 + int(g >= 4) + int(g >= 8):
			Cuts.quill(b, Vector3(0, 0, 0.026), Cuts.aim(Vector3(side, 0.7 - 0.5 * k, -0.1)), 0.036 - 0.005 * k, 0.014, q.plume, q.metal, 0.0, 0.0, false, 4)
	Tailor.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.022, 0.028, 0.01) * (1.0 + 0.02 * g), q.gem, q.metal, "drop")


static func _amulet(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var hang := Vector3(0, -0.028, 0.122)
	Tailor.horn(b, Tailor.curve([Vector3(-0.076, 0.088, 0.055), Vector3(-0.042, 0.012, 0.108), hang, Vector3(0.042, 0.012, 0.108), Vector3(0.076, 0.088, 0.055)], 3), Cuts.spread([1, 1], 13, 0.0036), [metal], false, 4)
	for side: float in [-1.0, 1.0]:
		for k in 1 + int(g < 3):
			Cuts.quill(b, hang, Cuts.aim(Vector3(side, -0.2 + 0.55 * k, 0.0)), 0.044 + 0.001 * g - 0.006 * k, 0.018, q.down, metal, 0.0, 0.0, false, 4)
	Tailor.jewel(b, hang + Vector3(0, -0.004, 0.004), Basis.IDENTITY, Vector3(0.022, 0.03, 0.012) * (1.0 + 0.01 * g), q.gem, metal, "drop")
