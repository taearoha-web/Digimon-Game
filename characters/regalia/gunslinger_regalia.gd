extends RefCounted
## The gunslinger's clothes: a duelist of the moonlight, known by the hat on the hair and
## the long split coat. A drover's hat, a waistcoat and short tails (Lv.1-30); the high
## collar, epaulettes and a moon on the hatband (Lv.50); a plume and a capelet (Lv.100);
## the stars lengthen the coat, stack the shoulders and light the brim; the sets wear the
## great moon on the crown, ★500 white and gold under a ring of stars, the Chatur a black
## coat lined with lightning.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const NAVY := Color("1f2a44")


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


## [param coat] the coat from collar to hem, [param lining] what flashes under it,
## [param vest] the waistcoat, [param plume] the feather on the hat.
static func _dye(q: Dictionary, rank: int) -> Dictionary:
	var cloth: Color = q.cloth
	var coat := cloth.lerp(NAVY, 0.45)
	q["coat"] = [coat.lightened(0.1), coat, coat.darkened(0.15)]
	q["lining"] = cloth.lightened(0.3)
	q["vest"] = [cloth.lightened(0.18), cloth]
	q["plume"] = [cloth, cloth.lightened(0.45)]
	match rank:
		Regalia.PLAIN, Regalia.PLAIN + 1, Regalia.PLAIN + 2:
			q["coat"] = [q.leather.lightened(0.05), q.leather.darkened(0.12), q.leather.darkened(0.28)]
			q["lining"] = Color("b8453a")
			q["vest"] = [Color("e6d8b8"), Color("cdb98f")]
			q["plume"] = [Color("e6d8b8"), Color("ffffff")]
		Regalia.PLAIN + 7, Regalia.PLAIN + 9:
			q["coat"] = [Color("35406a"), Color("28325a"), Color("1c2446")]
			q["lining"] = Color("f2c45e")
			q["plume"] = [Color("ffffff"), Color("cfd8ff")]
		0:
			q["coat"] = [Color("1f5a5c"), Color("17474c"), Color("10343c")]
			q["lining"] = Color("8fe8c8")
			q["plume"] = [Color("2f9a80"), Color("d0fff0")]
		1:
			q["coat"] = [Color("2f5a92"), Color("24487e"), Color("183264")]
			q["lining"] = Color("8fe0ff")
			q["plume"] = [Color("7ad0ff"), Color("ffffff")]
		2:
			q["coat"] = [Color("f4f8ff"), Color("dfe9f8"), Color("a9c4e8")]
			q["lining"] = Color("3f74c0")
			q["vest"] = [Color("4a82cc"), Color("2f5a9a")]
			q["plume"] = [Color("3f74c0"), Color("ffffff")]
		3:
			q["coat"] = [Color("3a2a54"), Color("2a1e42"), Color("1a1230")]
			q["lining"] = Color("b070e8")
			q["plume"] = [Color("5a3a8a"), Color("f0c0ff")]
		Regalia.DIVINE:
			q["lining"] = Color("5ae8f0")
			q["plume"] = [Color("ffffff"), Color("aef4ff")]
		Regalia.SET:
			q["coat"] = [Color("24486a"), Color("16304a"), Color("0c1e34")]
			q["lining"] = Color("3ae8e0")
			q["plume"] = [Color("3ae8e0"), Color("eaffff")]
		Regalia.SKY:
			q["coat"] = [Color("f4fbff"), Color("cfeaff"), Color("8ac8ee")]
			q["lining"] = Color("2f6aa8")
			q["vest"] = [Color("2f6aa8"), Color("1f4a80")]
			q["plume"] = [Color("4dffc3"), Color("ffffff")]
		Regalia.HEAVEN:
			q["coat"] = [Color("ffffff"), Color("fff8ea"), Color("ffe9c0")]
			q["lining"] = Color("2fae9c")
			q["vest"] = [Color("2f8a86"), Color("1f5a64")]
			q["plume"] = [Color("3fd6c0"), Color("ffffff")]
		Regalia.CHATUR:
			q["coat"] = [Color("2c3440"), Color("1c222c"), Color("12161e")]
			q["lining"] = Color("a6ff1f")
			q["vest"] = [Color("86d818"), Color("4f8a10")]
			q["plume"] = [Color("a6ff1f"), Color("f4ffd8")]
	return q


static func _chest(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var rim: Color = metal if g >= 1 else (q.leather as Color).lightened(0.25)
	# The waistcoat with its buttons, the lapels of the coat over it.
	Tailor.plate(b, Vector3(0, 0.0, -0.005), Basis.IDENTITY, Vector3(0.116, 0.13, 0.104), 60.0, 40.0, -44.0, q.vest, null, 12.0, 0.03, 0.14, 0.0, false, 8, 5)
	for k in 3:
		Cuts.orb(b, Vector3(0.02 if k % 2 == 0 and g >= 2 else 0.0, 0.03 - 0.036 * k, 0.106 - 0.003 * k), 0.0085, metal, false)
	for s: float in [-1.0, 1.0]:
		Tailor.panel(b, Vector3(s * 0.066, 0.092, 0.066), Basis(Vector3.UP, s * 0.42) * Basis(Vector3.BACK, s * 0.05) * Basis(Vector3.RIGHT, -0.2), 0.19, 0.082 + 0.0015 * g, q.coat, rim, "point", -0.03, 0.18, 0.0, -s * 0.004, 0.005, false, 6)
		Tailor.panel(b, Vector3(s * 0.05, 0.094, 0.086), Basis(Vector3.UP, s * 0.36) * Basis(Vector3.BACK, s * 0.3) * Basis(Vector3.RIGHT, -0.2), 0.105 + 0.002 * g, 0.05 + 0.0015 * g, [q.coat[0], q.coat[1]] if g > 0 else [q.lining, q.lining], rim, "point", 0.004, 0.16, 0.0, 0.0, 0.004, false, 5)
	# The back of the coat.
	Tailor.panel(b, Vector3(0, 0.086, -0.094), Cuts.facing(180.0, -4.0), 0.18, 0.2, q.coat, null, "shield", -0.012, 0.13, 0.0, 0.0, 0.0, false, 5)
	_collar(b, q, g, rim)
	# The bandolier: rounds of rune light across the chest.
	var strap := Tailor.curve([Vector3(0.094, 0.085, 0.064), Vector3(0.03, 0.022, 0.12), Vector3(-0.045, -0.052, 0.113), Vector3(-0.108, -0.105, 0.05)], 3)
	Cuts.blade(b, strap, Cuts.spread([1, 1], strap.size(), 0.0125), Cuts.spread([1, 1], strap.size(), 0.0125), 0.006, [(q.leather as Color).lightened(0.1)], [(q.leather as Color).darkened(0.25)], Vector3(0, 0.1, 1).normalized())
	for k in 4 + int(g >= 3):
		var at: Vector3 = strap[1 + 2 * k if g < 3 else 1 + int(1.7 * k)]
		var across := Vector3(0.62, -0.72, 0).normalized()
		Tailor.horn(b, [at + Vector3(0, 0, 0.012) - across * 0.017, at + Vector3(0, 0, 0.013) + across * 0.006, at + Vector3(0, 0, 0.012) + across * 0.019], [0.0068, 0.0068, 0.0], [metal, q.gem], g >= 3, 5)
	if g >= 2:
		_moon(b, Vector3(0.0, 0.066, 0.118), Basis(Vector3.RIGHT, -0.15), 0.028 + 0.001 * g, q)
	if g >= 3:
		_capelet(b, q, g, rim)
	if g >= 6:
		# Long points of the coat's shoulders, standing off the back like blades of moonlight.
		for s: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 8):
				var root := Vector3(s * 0.088, 0.086 - 0.03 * k, -0.092)
				var a := deg_to_rad(40.0 - 32.0 * k)
				var dir := Vector3(s * cos(a), sin(a), -0.36).normalized()
				Tailor.panel(b, root, Cuts.aim(dir, Vector3(0, 0.2, 1)), 0.13 + 0.01 * (g - 5), 0.07, [q.coat[1], q.lining], metal, "flame", 0.015, 0.1, 0.0, s * 0.02, 0.005, false, 5)
	if rank == Regalia.CHATUR:
		for s: float in [-1.0, 1.0]:
			ChaturGearArt._ga_zap(b, Vector3(s * 0.08, 0.05, 0.118), 0.15, 0.034, PI + s * 0.35, q.lining, s, true, 0.007)


## The high collar: broad wings of cloth beside the neck, lined, open at the throat.
static func _collar(b: Dictionary, q: Dictionary, g: int, rim: Color) -> void:
	var tall := 0.05 + 0.0075 * g
	for s: float in [-1.0, 1.0]:
		for k in 2:
			var yaw := s * (64.0 + 58.0 * k)
			var at := Cuts.round_at(yaw, Vector2(0.092, 0.09), 0.076)
			var up := Cuts.standing(Cuts.facing(yaw, -20.0 - 8.0 * k, -s * 5.0))
			Tailor.panel(b, at, up, tall * (1.08 - 0.1 * k), 0.098, [q.coat[2], q.coat[0]], rim, "round" if g < 3 else "point", 0.016, 0.1, 0.0, 0.0, 0.005, false, 5)
			if g >= 2:
				Tailor.panel(b, at + up * Vector3(0, -0.006, -0.006), up, tall * 0.9 * (1.08 - 0.1 * k), 0.082, [q.lining, (q.lining as Color).lightened(0.15)], null, "round" if g < 3 else "point", 0.016, 0.06, 0.0, 0.0, 0.0, false, 4)
	Cuts.roll(b, Vector3(0, 0.086, 0.004), Basis(Vector3.RIGHT, 0.12), Vector2(0.082, 0.078), 0.017, [(q.lining as Color).lightened(0.15), q.lining, (q.lining as Color).darkened(0.2)], 0.3, 12)


## A short cape over the left shoulder; over both from the sets on.
static func _capelet(b: Dictionary, q: Dictionary, g: int, rim: Color) -> void:
	for s: float in ([1.0] if g < 8 else [1.0, -1.0]):
		for k in 2:
			var yaw := s * (118.0 + 34.0 * k)
			Tailor.panel(b, Cuts.round_at(yaw, Vector2(0.112, 0.1), 0.082), Cuts.facing(yaw, 22.0, s * 6.0), 0.15 + 0.007 * g - 0.01 * k, 0.128, [q.coat[0], q.coat[1], q.lining], rim, "round" if g < 6 else "point", 0.03, 0.14, 0.0, 0.0, 0.006, false, 6)
	Tailor.horn(b, Tailor.curve([Vector3(0.09, 0.09, 0.056), Vector3(0.04, 0.058, 0.112), Vector3(-0.03, 0.07, 0.108), Vector3(-0.082, 0.09, 0.06)], 3), Cuts.spread([1, 1], 10, 0.0042), [rim], false, 4)


## The class's moon: a crescent with a rune of light in its arms.
static func _moon(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, open := 35.0, star := true) -> void:
	var pts := []
	var n := 11
	for k in n:
		var a := deg_to_rad(lerpf(open + 20.0, open + 290.0, float(k) / (n - 1)))
		pts.append(at + basis * Vector3(cos(a), sin(a), 0) * r)
	Cuts.blade(b, pts, Cuts.spread([0.0, 0.7, 1.0, 0.7, 0.0], n, r * 0.34), Cuts.spread([0.0, 0.3, 0.4, 0.3, 0.0], n, r * 0.34), r * 0.2, [(q.metal as Color).lightened(0.35)], [q.metal], basis.z)
	if star:
		Tailor.jewel(b, at + basis * Vector3(0.1 * r, 0.1 * r, r * 0.05), basis, Vector3(r * 1.1, r * 1.1, r * 0.25), q.gem, null, "star")


static func _pauldron(b: Dictionary, q: Dictionary, g: int, rank: int, side: float) -> void:
	var metal: Color = q.metal
	var rim: Color = metal if g >= 1 else (q.leather as Color).lightened(0.25)
	var at := Vector3(side * -0.008, -0.008, 0)
	var out := Cuts.facing(side * 90.0)
	# The coat's sleeve head.
	Tailor.plate(b, at, out, Vector3(0.071, 0.064, 0.071), 100.0, 88.0, -14.0, [q.coat[0], q.coat[1]], rim, 6.0, 0.0, 0.12, 0.1, false, 8, 4)
	if g < 1:
		return
	# Epaulettes: a board edged in metal over a fringe, one more from every second star.
	var stack := 1 + int(g >= 5) + int(g >= 8)
	for k in stack:
		var r := (0.075 + 0.0016 * g) * (1.0 - 0.16 * k)
		var up := at + Vector3(side * 0.008 * k, 0.014 + 0.018 * k, 0)
		Tailor.plate(b, up, out * Basis(Vector3.RIGHT, -0.1), Vector3(r, 0.056, r), 96.0, 88.0, 22.0, [q.coat[1], q.coat[0]] if k % 2 == 0 else [q.lining, (q.lining as Color).darkened(0.2)], metal, 0.0, 0.0, 0.3, 0.05, false, 8, 3)
		if k == 0 or g >= 10:
			for f in 7:
				var yaw := side * 90.0 + (f - 3) * 26.0
				Cuts.quill(b, up + Cuts.round_at(yaw, Vector2(r * 0.96, r * 0.96), 0.02), Cuts.facing(yaw, 12.0), 0.044 + 0.0035 * g, 0.021, [metal, metal.lightened(0.3)], metal.darkened(0.25), 0.004, 0.0, false, 3)
	var top := at + Vector3(side * 0.03, 0.066 + 0.018 * (stack - 1), 0.03)
	if g >= 2:
		_moon(b, top + Vector3(side * 0.012, -0.004, 0.016), Basis(Vector3.UP, side * 0.7) * Basis(Vector3.RIGHT, -0.5), 0.022 + 0.0016 * g, q, 90.0 - 55.0 * side)
	if g >= 6:
		# A crescent blade rising off the shoulder.
		var pts := []
		var r := 0.075 + 0.008 * (g - 6)
		for k in 8:
			var a := deg_to_rad(-70.0 + 22.0 * k)
			pts.append(at + Vector3(side * (0.05 + cos(a) * r), 0.07 + r * 0.85 + sin(a) * r, -0.018))
		Cuts.blade(b, pts, Cuts.spread([0.7, 1.0, 0.8, 0.0], 8, 0.026), Cuts.spread([0.7, 1.0, 0.8, 0.0], 8, 0.02), 0.011, [metal.lightened(0.35)], [metal], Vector3.BACK)
	if rank == Regalia.CHATUR:
		ChaturGearArt._ga_zap(b, at + Vector3(side * 0.09, 0.05, 0.01), 0.16, 0.05, -side * 0.9, q.lining, side, true, 0.008)


static func _belt(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var leather: Color = q.leather
	var rim: Color = metal if g >= 1 else leather.lightened(0.25)
	var r := Vector2(0.14, 0.127)
	Cuts.band(b, Vector3(0, 0.088, -0.005), Basis.IDENTITY, r, [Vector2(0.0, 0.024), Vector2(0.009, 0.018), Vector2(0.009, -0.018), Vector2(0.0, -0.024)], [rim, leather.lightened(0.1), leather.darkened(0.12), rim])
	# A second belt slung to the right for the holster.
	Cuts.band(b, Vector3(0, 0.064, -0.005), Basis(Vector3.BACK, 0.16), r + Vector2(0.008, 0.008), [Vector2(0.0, 0.014), Vector2(0.006, 0.0), Vector2(0.0, -0.014)], [leather.lightened(0.2), leather, leather.darkened(0.25)])
	# The coat: two long tails behind, split up the middle, and the skirts at the sides.
	var long := 0.19 + 0.0112 * g
	for s: float in [-1.0, 1.0]:
		var tail := Cuts.facing(s * 156.0, 10.0, s * 3.0)
		var root := Cuts.round_at(s * 153.0, r, 0.084)
		var hem := "straight" if g < 5 else "point"
		Tailor.panel(b, root, tail, long, 0.16 + 0.004 * g, q.coat, rim, hem, 0.05, 0.09, 0.0, s * 0.02, 0.006, false, 8)
		Tailor.panel(b, root + tail * Vector3(0, -0.01, -0.012), tail, long - 0.02, 0.146 + 0.004 * g, [q.lining, (q.lining as Color).darkened(0.12)], null, hem, 0.05, 0.05, 0.0, s * 0.02, 0.0, false, 5)
		var flank := Cuts.facing(s * 98.0, 13.0, -s * 3.0)
		var hip := Cuts.round_at(s * 98.0, r + Vector2(0.005, 0.005), 0.082)
		Tailor.panel(b, hip, flank, long * 0.86, 0.13 + 0.002 * g, q.coat, rim, hem, 0.035, 0.1, 0.0, 0.0, 0.006, false, 7)
		# The open front of the coat, cut away from the legs.
		Tailor.panel(b, Cuts.round_at(s * 56.0, r + Vector2(0.004, 0.004), 0.08), Cuts.facing(s * 58.0, 12.0, -s * 12.0), long * 0.62, 0.092, [q.coat[0], q.coat[1], q.lining], rim, "point", 0.02, 0.1, 0.0, 0.0, 0.0055, false, 6)
		if g >= 4:
			# A second, shorter layer over the tails.
			for k in 2:
				var yaw := s * (166.0 - 46.0 * k)
				Tailor.panel(b, Cuts.round_at(yaw, r + Vector2(0.014, 0.014), 0.088), Cuts.facing(yaw, 18.0), long * (0.44 + 0.012 * (g - 4)), 0.13, [q.coat[0], q.coat[1]] if g < 8 else [q.lining, q.coat[1]], metal, "point", 0.024, 0.12, 0.0, 0.0, 0.0055, false, 5)
		_holster(b, q, g, s)
	# The buckle: a moon, the revolver's six chambers round it from the stars on.
	Tailor.plate(b, Vector3(0, 0.088, 0.03), Basis.IDENTITY, Vector3(0.1, 0.1, 0.108), 17.0 + 0.5 * g, 16.0, -16.0, [metal.lightened(0.25), metal], metal.darkened(0.2), 0.0, 0.0, 0.2, 0.0, false, 5, 2)
	if g >= 1:
		_moon(b, Vector3(0, 0.088, 0.146), Basis.IDENTITY, 0.017 + 0.0008 * g, q)
	if g >= 5:
		for k in 6:
			var a := TAU * k / 6.0
			Cuts.orb(b, Vector3(sin(a) * 0.036, 0.088 + cos(a) * 0.036, 0.137), 0.007, q.gem)
	if g >= 7:
		# A banner of the coat's lining before the knees.
		Tailor.panel(b, Vector3(0, 0.066, 0.134), Cuts.facing(0.0, 5.0), 0.14 + 0.006 * (g - 7), 0.062, [q.vest[0], q.vest[1]], metal, "point", 0.008, 0.13, 0.0, 0.0, 0.005, false, 6)
	if rank == Regalia.CHATUR:
		for s: float in [-1.0, 1.0]:
			ChaturGearArt._ga_zap(b, Cuts.round_at(s * 98.0, r + Vector2(0.04, 0.04), 0.04), 0.16, 0.05, PI, q.lining, s, true, 0.006, Basis(Vector3.UP, s * PI * 0.5))


static func _holster(b: Dictionary, q: Dictionary, g: int, s: float) -> void:
	var leather: Color = q.leather
	var yaw := s * 80.0
	var turned := Cuts.facing(yaw, 9.0, -s * 6.0)
	var at := Cuts.round_at(yaw, Vector2(0.166, 0.15), 0.05)
	Tailor.panel(b, at, turned, 0.1, 0.05, [leather.lightened(0.2), leather, leather.darkened(0.2)], q.metal if g >= 1 else leather.darkened(0.35), "round", 0.0, 0.42, 0.0, 0.0, 0.004, false, 5)
	Cuts.quill(b, at + turned * Vector3(0, 0.018, 0.016), turned, 0.05, 0.05, [leather.darkened(0.1), leather], q.metal, 0.006, 0.0, false, 3)
	if g >= 2:
		Tailor.jewel(b, at + turned * Vector3(0, -0.008, 0.026), turned, Vector3(0.016, 0.016, 0.008), q.gem, q.metal, "oval")


static func _helm(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var rim: Color = metal if g >= 1 else (q.leather as Color).lightened(0.25)
	# The hat sits back on the hair, a little to one side.
	var lean := Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, 0.07)
	var at := Vector3(0, 0.252, -0.022)
	var wide := 0.25 + 0.0056 * g
	_brim(b, at, lean, wide, q, rim, g)
	# The crown of the hat with its crease.
	var tall := 0.115 + 0.0055 * g
	Cuts.band(b, at, lean, Vector2(0.166, 0.17), [Vector2(-0.06, tall * 0.9), Vector2(-0.032, tall), Vector2(-0.014, tall * 0.86), Vector2(-0.002, tall * 0.4), Vector2(0.004, 0.0)], [q.coat[1], q.coat[0], q.coat[0], q.coat[1], q.coat[2]], -180, 180, 16)
	Tailor.turn(b, at, lean, [Vector2(0.0, tall * 1.04), Vector2(0.06, tall * 1.02), Vector2(0.112, tall * 0.92)], [q.coat[1], q.coat[0], q.coat[0]], 12)
	# The hatband.
	Cuts.band(b, at + lean * Vector3(0, 0.022, 0), lean, Vector2(0.167, 0.171), [Vector2(0.001, 0.02), Vector2(0.007, 0.012), Vector2(0.008, -0.012), Vector2(0.004, -0.02)], [rim, q.lining, (q.lining as Color).darkened(0.15), rim], -180, 180, 16)
	if g == 0:
		Tailor.jewel(b, at + lean * Vector3(0, 0.022, 0.182), lean, Vector3(0.036, 0.03, 0.012), metal, rim, "square")
		return
	# The plume behind, on the left side.
	var feathers: int = [0, 1, 2, 3, 3, 4, 4, 5, 5, 5, 6, 6][g]
	for k in feathers:
		var root := at + lean * Vector3(0.16, 0.03, -0.02 - 0.014 * k)
		var dir := Vector3(0.62 - 0.05 * k, 0.72 - 0.17 * k, -0.62 - 0.1 * k)
		Cuts.quill(b, root, Cuts.aim(dir, Vector3(0.9, 0.35, 0.5)), 0.17 + 0.0125 * g - 0.013 * k, 0.05 + 0.001 * g, q.plume if k % 2 == 0 else [q.coat[1], q.lining], metal, -0.045, 0.0, false, 6)
	Tailor.jewel(b, at + lean * Vector3(0.17, 0.028, 0.03), Basis(Vector3.UP, 1.35), Vector3(0.034, 0.034, 0.014), q.gem, metal, "oval")
	# The moon on the front of the hat.
	var front := lean * Basis(Vector3.RIGHT, -0.12)
	var size := 0.034 + 0.0038 * g
	if g >= 8:
		size = 0.082 + 0.006 * (g - 8)
	_moon(b, at + lean * Vector3(0, 0.04 + (0.026 if g >= 8 else 0.012), 0.186), front, size, q, 70.0 if g >= 8 else 35.0)
	if g >= 6:
		# Rounds of light standing in the hatband.
		for k in 6:
			var yaw := -100.0 + 40.0 * k
			if absf(yaw) < 24.0:
				continue
			var up := at + lean * Cuts.round_at(yaw, Vector2(0.177, 0.181), 0.012)
			Tailor.horn(b, [up, up + lean * Vector3(0, 0.026, 0), up + lean * Vector3(0, 0.044, 0)], [0.0085, 0.0085, 0.0], [metal, q.gem], true, 5)
	if g >= 9:
		_star_ring(b, q, 0.2 + 0.018 * (g - 9), g)
	if rank == Regalia.HEAVEN or rank == Regalia.SET or rank == Regalia.SKY:
		for s: float in [-1.0, 1.0]:
			var basis := Basis(Vector3.UP, 0.8) if s > 0.0 else Basis(Vector3.UP, -0.8) * Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3.BACK)
			Cuts.wing(b, at + lean * Vector3(s * 0.165, 0.045, 0.05), basis, 0.15 + 0.02 * (g - 8), 4, [q.coat[0], q.plume[1]], metal, metal, 74.0, 14.0)
	if rank == Regalia.CHATUR:
		# The crown of the thunderbolt about the hat.
		Cuts.crown(b, at + lean * Vector3(0, 0.05, 0), lean, Vector2(0.178, 0.182), 0.026, 9, 0.12, metal, q.lining, 28.0, 332.0, 0.03)
		Cuts.crown(b, at + lean * Vector3(0, tall * 0.94, 0), lean, Vector2(0.105, 0.108), 0.024, 7, 0.11, metal, Color("ffffff"), -170.0, 170.0, 0.012)
		Tailor.turn(b, at + lean * Vector3(0, tall * 0.9, 0), lean, [Vector2(0.0, 0.25), Vector2(0.007, 0.19), Vector2(0.02, 0.14), Vector2(0.013, 0.125), Vector2(0.034, 0.08), Vector2(0.024, 0.065), Vector2(0.07, 0.0)], [metal.lightened(0.4), metal, q.lining, metal, q.lining, metal, q.coat[1]], 9)
		for s: float in [-1.0, 1.0]:
			ChaturGearArt._ga_zap(b, at + lean * Vector3(s * 0.2, 0.03, 0.05), 0.26, 0.085, -s * 0.5, q.lining, s, true, 0.011, Basis(Vector3.UP, s * 0.5))
			ChaturGearArt._ga_zap(b, at + lean * Vector3(s * 0.2, 0.025, 0.04), 0.28, 0.115, -s * 0.5, metal, s, false, 0.007, Basis(Vector3.UP, s * 0.5))


## The brim: rolled up at the sides, dipping over the brow, edged.
static func _brim(b: Dictionary, at: Vector3, lean: Basis, wide: float, q: Dictionary, rim: Color, g: int) -> void:
	var n := 28
	var reach := [0.15, 0.205, wide - 0.012, wide, wide + 0.001]
	var pts := [[], [], [], [], []]
	var cols := [[], [], [], [], []]
	for k in n + 1:
		var a := TAU * k / n
		var curl := pow(absf(sin(a)), 2.0) * (0.05 + 0.003 * g) - 0.016 * maxf(0.0, cos(a)) - 0.01 * maxf(0.0, -cos(a))
		# From the stars on the brim is drawn to points at the brow and the nape.
		var point := 1.0 + (0.0 if g < 5 else 0.07) * pow(absf(cos(a)), 6.0)
		for e in 5:
			var d: float = reach[e] * (point if e >= 2 else 1.0)
			var u := clampf((d - 0.15) / 0.13, 0.0, 1.0)
			pts[e].append(at + lean * Vector3(sin(a) * d * 0.98, curl * u * u - (0.012 if e == 4 else 0.0), cos(a) * d))
			cols[e].append([q.coat[2], q.coat[1], q.coat[0], rim.lightened(0.15), rim.darkened(0.15)][e])
	Tailor.sheet(b, pts, cols, at - lean.y)
	if g >= 2:
		# The lining under the brim, seen from the front.
		var under := [[], []]
		var tint := [[], []]
		for k in n + 1:
			for e in 2:
				under[e].append((pts[1 + e][k] as Vector3) - lean.y * 0.007)
				tint[e].append([(q.lining as Color).darkened(0.35), q.lining][e])
		Tailor.sheet(b, under, tint, at + lean.y)


## Six stars on a ring of gold behind the hat: the chambers of the heavens.
static func _star_ring(b: Dictionary, q: Dictionary, r: float, g: int) -> void:
	var hub := Vector3(0, 0.42, -0.17)
	var pts := [[], [], []]
	var cols := [[], [], []]
	var metal: Color = q.metal
	for k in 25:
		var a := TAU * k / 24.0
		var d := Vector3(cos(a), sin(a), 0)
		for e in 3:
			pts[e].append(hub + d * (r + [-0.008, 0.0, 0.008][e]) + Vector3(0, 0, 0.006 if e == 1 else 0.0))
			cols[e].append([metal.darkened(0.1), metal.lightened(0.35), metal][e])
	Tailor.sheet(b, pts, cols, hub - Vector3(0, 0, 1))
	for k in 6:
		var a := TAU * k / 6.0 + PI * 0.5
		var d := Vector3(cos(a), sin(a), 0)
		var size := 0.05 + 0.008 * (g - 9)
		Tailor.jewel(b, hub + d * r, Basis.IDENTITY, Vector3(size, size, 0.012) * (1.35 if k == 0 else 1.0), q.gem, null, "star")
		var c := a + PI / 6.0
		var e := Vector3(cos(c), sin(c), 0)
		Cuts.blade(b, [hub + e * (r + 0.006), hub + e * (r + 0.03), hub + e * (r + 0.075)], [0.007, 0.014, 0.0], [0.007, 0.014, 0.0], 0.007, [metal.lightened(0.3)], [metal])


static func _boots(b: Dictionary, q: Dictionary, g: int, rank: int) -> void:
	var metal: Color = q.metal
	var leather: Color = q.leather if g < 8 else q.coat[1]
	var rim: Color = metal if g >= 1 else leather.lightened(0.25)
	# A riding boot's flared top, higher in front.
	Cuts.band(b, Vector3(0, 0.0, 0), Basis(Vector3.RIGHT, -0.12), Vector2(0.05, 0.053), [Vector2(0.014 + 0.0006 * g, 0.026 + 0.001 * g), Vector2(0.012, 0.018), Vector2(0.008, -0.02), Vector2(0.006, -0.046)], [rim, leather.lightened(0.15), leather, leather.darkened(0.15)], -180, 180, 12)
	Cuts.band(b, Vector3(0, -0.05, 0), Basis.IDENTITY, Vector2(0.056, 0.06), [Vector2(0.0, 0.009), Vector2(0.007, 0.0), Vector2(0.0, -0.009)], [leather.darkened(0.1), leather.darkened(0.25), leather.darkened(0.35)], -180, 180, 10)
	if g >= 1:
		# The spur: a star of metal at the heel.
		Tailor.jewel(b, Vector3(0, -0.062, -0.082), Basis(Vector3.UP, PI * 0.5), Vector3(0.036 + 0.002 * g, 0.036 + 0.002 * g, 0.008), metal.lightened(0.15), null, "star")
		Tailor.horn(b, [Vector3(0, -0.055, -0.05), Vector3(0, -0.062, -0.082)], [0.007, 0.005], [metal], false, 4)
	if g >= 2:
		Tailor.panel(b, Vector3(0, 0.044 + 0.002 * g, 0.076), Cuts.facing(0.0, -2.0), 0.092 + 0.003 * g, 0.06 + 0.001 * g, [metal.lightened(0.2), metal] if g >= 4 else [q.coat[0], q.coat[1]], metal if g < 4 else q.edge, "shield", 0.0, 0.2, 0.0, 0.0, 0.004, false, 5)
		_moon(b, Vector3(0, 0.02, 0.098), Basis.IDENTITY, 0.014 + 0.0008 * g, q)
	if g >= 5:
		for side: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 8):
				Tailor.panel(b, Vector3(side * 0.066, 0.0 - 0.012 * k, -0.018), Cuts.aim(Vector3(side * 0.5, 0.62 - 0.5 * k, -0.72), Vector3(side, 0, 0.6)), 0.075 + 0.004 * g, 0.036, [q.coat[1], q.lining], metal, "flame", 0.0, 0.1, 0.0, 0.0, 0.0035, false, 4)
	if rank == Regalia.CHATUR:
		for side: float in [-1.0, 1.0]:
			ChaturGearArt._ga_zap(b, Vector3(side * 0.078, 0.02, 0.02), 0.11, 0.036, -side * 0.35, q.lining, side, true, 0.006, Basis(Vector3.UP, side * 0.9))


static func _ring(b: Dictionary, q: Dictionary, g: int) -> void:
	Cuts.finger(b, q.metal)
	_moon(b, Vector3(0, 0, 0.03), Basis.IDENTITY, 0.017 + 0.0009 * g, q)


static func _amulet(b: Dictionary, q: Dictionary, g: int) -> void:
	var metal: Color = q.metal
	var hang := Vector3(0, -0.03, 0.128)
	Tailor.horn(b, Tailor.curve([Vector3(-0.076, 0.088, 0.055), Vector3(-0.042, 0.012, 0.11), hang + Vector3(0, 0.02, 0), Vector3(0.042, 0.012, 0.11), Vector3(0.076, 0.088, 0.055)], 3), Cuts.spread([1, 1], 13, 0.0034), [metal], false, 4)
	_moon(b, hang, Basis.IDENTITY, 0.024 + 0.0012 * g, q)
