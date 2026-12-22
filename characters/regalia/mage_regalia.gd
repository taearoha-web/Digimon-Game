extends RefCounted
## The mage's regalia: the star archmage. A wide-brimmed star hat worn back on the hair, a
## layered robe open in front under a mantle, bell sleeves, and a night cape sewn with stars.
## Each grade puts a layer on: the apprentice's felt hat and short robe, the scholar's gold
## trim, the crystal band, orbits round the hat, floating rune shoulders, the sunburst of
## heaven, and the Chatur's crown of orbits.

const Weaver := preload("res://characters/regalia/weaver.gd")
const OWN := {"tint": Color("4a35a8"), "deep": Color("1d1650"), "pale": Color("e8dcff"), "heaven": Color("fffaf0"),
	"chatur": Color("7a2cf0"), "abyss": Color("24105c"), "royal": Color("ffcb4d"), "star": Color("ffe9a8")}
const BACK := Vector3(0, 0, -1)


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := Weaver.dress(p, rank, OWN)
	if rank == Regalia.HEAVEN:
		q.deep = Color("6a48d0")
		q.gem = Color("c89aff")
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


## A little lit star.
static func _spark(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color) -> void:
	Weaver.star(b, at, basis, r, 4, color, true, 0.3, 0.16)


# --- The hat -----------------------------------------------------------------------

static func _hat(b: Dictionary, at: Vector3, basis: Basis, crown: float, brim: float, tall: float, q: Dictionary, points: bool) -> void:
	var n := 24
	var edge := func(u: float, k: int, drop: float) -> Vector3:
		var a := TAU * k / n
		var r := lerpf(crown * 0.9, brim, u)
		if points and u > 0.7:
			r += brim * 0.085 * (u - 0.7) / 0.3 * cos(a * 8.0)
		var y := u * u * brim * (0.13 * cos(a) - 0.12 * absf(sin(a)) + 0.045 * cos(a * 3.0 + 0.6)) - drop
		return at + basis * Vector3(sin(a) * r, y, cos(a) * r * 0.97)
	var tops := [[], [], [], []]
	var unders := [[], [], [], []]
	var rim := [[], [], []]
	var tint := [[], [], [], []]
	var shade := [[], [], [], []]
	var gold := [[], [], []]
	for k in n + 1:
		for i in 4:
			tops[i].append(edge.call(i / 3.0, k, 0.0))
			tint[i].append((q.main as Color).lerp(q.deep, 0.45 - 0.45 * i / 3.0))
			unders[i].append(edge.call(i / 3.0, k, 0.009))
			shade[i].append((q.pale as Color).darkened(0.3 - 0.07 * i))
		rim[0].append(edge.call(0.9, k, -0.003))
		rim[1].append((edge.call(1.02, k, 0.0025) as Vector3))
		rim[2].append(edge.call(0.92, k, 0.0115))
		for i in 3:
			gold[i].append(q.metal if q.g > 0 else (q.deep as Color).lightened(0.12))
	Tailor.sheet(b, tops, tint, at - basis.y)
	Tailor.sheet(b, unders, shade, at + basis.y)
	Tailor.sheet(b, rim, gold, at)
	# The cone: a crooked tip folding back and to the side.
	var line := Tailor.curve([Vector3(0, -0.01, 0), Vector3(0, tall * 0.42, -0.008), Vector3(0.015, tall * 0.8, -0.035), Vector3(0.06, tall * 1.03, -0.085), Vector3(0.115, tall * 1.02, -0.125)], 3)
	var radii := []
	var path := []
	for i in line.size():
		var u := float(i) / (line.size() - 1)
		path.append(at + basis * line[i])
		radii.append(lerpf(crown, crown * 0.05, pow(u, 0.72)) * (1.0 + 0.055 * sin(u * 19.0)))
	Tailor.horn(b, path, radii, [q.main, q.main, (q.main as Color).lerp(q.deep, 0.5), q.deep], false, 12)
	Weaver.star(b, path[-1], basis * Basis(Vector3.UP, 0.4), 0.034 + 0.0022 * q.g, 5, q.metal if q.g < 8 else q.gem, q.g >= 8, 0.45, 0.35)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var f := g / 11.0
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-14.5))
	var at := Vector3(0, 0.25, -0.03)
	var crown := 0.184
	var brim := lerpf(0.255, 0.335, f)
	var tall := lerpf(0.2, 0.33, f)
	_hat(b, at, tilt, crown, brim, tall, q, g >= 4)
	# The band and its star.
	var band := at + tilt * Vector3(0, 0.024, 0)
	var strap: Color = q.metal if g >= 3 else (q.pale if g > 0 else Color("a98656"))
	Weaver.hoop(b, band, tilt, Vector2(crown * 0.93, crown * 0.93), Vector2(0.01, 0.02 if g > 0 else 0.013), strap, 0.0, 360.0, false, 26)
	var brow := band + tilt * Vector3(0, 0.008, crown * 0.95 + 0.012)
	if g == 0:
		# The apprentice's patch and quill.
		Weaver.star(b, band + tilt * Vector3(0.09, 0.01, crown * 0.82), tilt * Basis(Vector3.UP, 0.55), 0.03, 5, q.pale, false, 0.45, 0.2)
		return
	Weaver.star(b, brow, tilt, 0.05 + 0.0025 * g, 8 if g >= 4 else 5, q.metal, false, 0.36 if g >= 4 else 0.46, 0.2, 1.3 if g >= 4 else 1.0)
	Tailor.jewel(b, brow + tilt * Vector3(0, 0, 0.007), tilt, Vector3(0.026, 0.026, 0.012), q.gem)
	if g >= 2:
		# Silk tails fall from the band behind.
		for s: float in [-1.0, 1.0]:
			var root := band + tilt * Vector3(s * 0.05, -0.012, -crown * 0.96)
			var fall := 0.12 + 0.012 * g
			Weaver.ribbon(b, Tailor.curve([root, root + Vector3(s * 0.03, -fall * 0.35, -0.045), root + Vector3(s * 0.05, -fall * 0.7, -0.03), root + Vector3(s * 0.085, -fall, -0.055)], 3), Vector3(1, 0, 0.2 * s), 0.028, 0.045, [q.deep, q.main, q.pale], q.metal)
	if g == 3 or g == 4 or g == 5:
		for k in 4:
			var a := [-62.0, -34.0, 34.0, 62.0][k] as float
			var turn := tilt * Weaver.turned(a, 10.0)
			var tall_one := 0.055 if absf(a) < 40.0 else 0.042
			if g == 5:
				Weaver.crystal(b, band + tilt * Basis(Vector3.UP, deg_to_rad(a)) * Vector3(0, 0.0, crown + 0.004), turn, 0.03, tall_one * 1.6, q.gem)
			else:
				Weaver.star(b, band + turn * Vector3(0, 0.006, crown + 0.004), turn, tall_one * 0.55, 4, q.metal, false, 0.36, 0.2)
	if g >= 6:
		# The archmage's crown stands round the band.
		Tailor.crown(b, band + tilt * Vector3(0, 0.012, 0), tilt, Vector2(crown * 0.98, crown * 0.98), 0.024, 5 if g < 11 else 7, 0.09 + 0.008 * (g - 6), q.metal, q.gem if g != 10 else Color("3fc79a"), "point", -82.0, 82.0, 0.02)
		Weaver.star(b, brow + tilt * Vector3(0, 0.012, 0.012), tilt, 0.05 + 0.003 * g, 8, q.edge, false, 0.34, 0.24, 1.35)
		Tailor.jewel(b, brow + tilt * Vector3(0, 0.012, 0.024), tilt, Vector3(0.032, 0.032, 0.014), q.gem, null)
	if g >= 6:
		# An orbit round the cone.
		var hub := at + tilt * Vector3(0.004, tall * 0.62, -0.02)
		var beads := [q.gem, q.edge, q.glow] if g >= 8 else [q.gem, q.edge]
		Weaver.orbit(b, hub, tilt * Basis.from_euler(Vector3(0.32, 0, 0.3)), 0.19 + 0.006 * (g - 6), 0.0075, q.metal, beads, 0.022, 30.0, false)
	if g >= 7:
		# The sign behind the hat: the eclipse's rays, a compass, a moon gate, heaven's burst,
		# the Chatur's star gate.
		var sun := at + Vector3(0, tall * 0.62, -0.13)
		var r := [0.17, 0.185, 0.195, 0.205, 0.235][g - 7] as float
		Weaver.ring(b, sun, Weaver.IDENTITY, r, 0.0135, q.metal, false, 0.0, 360.0, 24)
		if g >= 8:
			Weaver.ring(b, sun, Weaver.IDENTITY, r * 0.86, 0.008, q.glow if g != 9 else q.gem, true, 0.0, 360.0, 24)
		if g == 9 or g == 11:
			Weaver.moon(b, sun + Vector3(0, 0, -0.012), Weaver.IDENTITY, r * 1.16, 0.2, q.edge, false, 90.0, 0.07, q.pale, 18)
		var rays := [12, 8, 8, 16, 16][g - 7] as int
		for k in rays:
			var deg := 360.0 * k / rays
			if absf(wrapf(deg - 180.0, -180.0, 180.0)) < 50.0:
				continue
			var turn := Basis(Vector3.BACK, -deg_to_rad(deg))
			var long := (0.075 if k % 2 == 0 else 0.042) * (1.0 if g == 7 else 1.45)
			Weaver.star(b, sun + turn * Vector3(0, r + long * 0.55, 0), turn, long * 0.62, 4, q.metal if k % 2 == 0 else (q.gem if g != 10 else Color("3fc79a")), k % 2 == 1, 0.34, 0.14, 1.0, 1.6)
	if g == 9 or g >= 10:
		for s: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, deg_to_rad(90.0 - s * 90.0 + s * 38.0))
			Tailor.wing(b, band + Vector3(s * crown * 0.98, 0.0, -0.01), turn, 0.15 + 0.012 * (g - 9), 4, [q.pale, (q.pale as Color).lerp(q.gem, 0.45)], q.metal, 72.0, 8.0)


# --- The robe -----------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.006)
	var rim: Variant = q.metal if g > 0 else (q.deep as Color).lightened(0.1)
	# A pale tunic under an open waistcoat.
	Weaver.robe(b, c + Vector3(0, 0.07, 0.008), Weaver.IDENTITY, Vector2(0.084, 0.09), Vector2(0.128, 0.11), 0.185, -62.0, 62.0, 3, [q.pale, (q.pale as Color).darkened(0.1)], null, "flat", 0.0, 0.002, 0.1, 4, 0.6)
	Weaver.robe(b, c + Vector3(0, 0.075, 0.006), Weaver.IDENTITY, Vector2(0.088, 0.094), Vector2(0.137, 0.118), 0.19, 21.0, 339.0, 6, [q.main, q.main, q.deep], rim, "flat", 0.0, 0.002, 0.05, 4, 0.6)
	# The mantle over the shoulders.
	var drop := 0.075 + 0.004 * g
	Weaver.robe(b, c + Vector3(0, 0.112, -0.004), Weaver.IDENTITY, Vector2(0.052, 0.052), Vector2(0.158 + 0.002 * g, 0.132 + 0.002 * g), drop + 0.012, 13.0, 347.0, 9, [q.deep, q.main, (q.main as Color).lightened(0.08)], rim, "points" if g >= 3 else "flat", 0.0, 0.004, 0.13, 5, 0.62)
	if g >= 5:
		Weaver.robe(b, c + Vector3(0, 0.119, -0.004), Weaver.IDENTITY, Vector2(0.05, 0.05), Vector2(0.118, 0.104), 0.052, 13.0, 347.0, 9, [q.pale, q.pale], q.metal, "points", 0.0, 0.003, 0.18, 4, 0.62)
	if g >= 2:
		# A standing collar.
		Weaver.robe(b, c + Vector3(0, 0.1, -0.004), Weaver.IDENTITY, Vector2(0.056, 0.056), Vector2(0.088, 0.08), -0.05 - 0.002 * g, 48.0, 312.0, 5, [q.deep, q.main], q.metal, "flat", -0.12, 0.0, 0.16, 3, 1.1)
	# The clasp: a star.
	var clasp := Vector3(0, 0.07, 0.106)
	Weaver.star(b, clasp, Weaver.IDENTITY, 0.027 + 0.0016 * g, 5 if g < 4 else 8, q.metal, false, 0.44 if g < 4 else 0.36, 0.22, 1.0 if g < 4 else 1.3)
	if g >= 1:
		Tailor.jewel(b, clasp + Vector3(0, 0, 0.004), Weaver.IDENTITY, Vector3(0.018, 0.018, 0.009), q.gem)
	# The stole: two pale bands down the front.
	if g >= 3:
		for s: float in [-1.0, 1.0]:
			var turn := Weaver.turned(s * 27.0, 4.0)
			Tailor.panel(b, Vector3(s * 0.046, 0.058, 0.103), turn, 0.165, 0.04, [q.pale, q.pale, (q.pale as Color).lerp(q.gem, 0.3)], q.metal, "point", 0.012, 0.06, 0.0, 0.0, 0.004, false, 4)
			if g >= 4:
				_spark(b, Vector3(s * 0.056, -0.056, 0.13), turn, 0.0125, q.gem if g != 10 else q.deep)
	_cape(b, q)


## The night cape, sewn with stars; a long lining and star-ended tails from the high grades.
static func _cape(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var back := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.13)
	var at := Vector3(0, 0.08, -0.108)
	var long := [0.2, 0.27, 0.32, 0.36, 0.385, 0.4, 0.41, 0.42, 0.43, 0.435, 0.445, 0.455][g] as float
	var hem := [0.24, 0.27, 0.3, 0.33, 0.35, 0.37, 0.39, 0.41, 0.43, 0.44, 0.46, 0.5][g] as float
	var push := 0.07 + 0.007 * maxi(g - 5, 0)
	var night := [q.main, q.deep, q.deep, (q.deep as Color).lerp(q.gem, 0.28)] if g >= 5 else [q.main, q.main, q.deep]
	if g == 10:
		night = [q.main, q.main, Color("d9c8ff"), q.deep]
	if g >= 6:
		# The lining shows below and beside.
		Tailor.cape(b, at + Vector3(0, -0.01, 0.022), back, long + 0.022, 0.2, hem + 0.055, [q.pale, q.pale, (q.gem as Color).lerp(q.pale, 0.4)], q.metal if g >= 10 else null, 4, push - 0.01, "torn", 0.006)
	Tailor.cape(b, at, back, long, 0.19, hem, night, q.metal if g > 0 else null, 4, push, "round" if g < 4 else "swallow" if g in [4, 5] else "round", 0.011)
	if g >= 3:
		# The Dipper and its neighbours.
		var lights := [Vector2(-0.3, 0.42), Vector2(0.28, 0.5), Vector2(-0.06, 0.6), Vector2(0.34, 0.75), Vector2(-0.36, 0.72), Vector2(0.08, 0.82), Vector2(-0.18, 0.88)]
		for k in mini(3 + (g - 3), 7):
			var s: Vector2 = lights[k]
			var x := s.x * lerpf(0.19, hem, pow(s.y, 0.8))
			var out := push * s.y * s.y - 0.35 * 0.19 * s.x * s.x * 4.0 * (1.0 - 0.5 * s.y) + 0.017
			_spark(b, at + back * Vector3(x, -long * s.y, out), back, 0.017 if k % 2 == 0 else 0.0115, q.gem if g != 10 else q.metal)
	if g >= 8:
		# A great star embroidered between the shoulder blades' wings and the hem.
		var spot := at + back * Vector3(0, -long * 0.62, push * 0.38 + 0.017)
		Weaver.ring(b, spot, back, 0.048, 0.0035, q.metal, false, 0.0, 360.0, 20)
		Weaver.star(b, spot + back * Vector3(0, 0, 0.004), back, 0.045, 8, q.metal, false, 0.34, 0.14, 1.32)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var rim: Variant = q.metal if g > 0 else null
	# A bell sleeve over the upper arm.
	var arm := Basis(Vector3.BACK, side * 0.5)
	Weaver.robe(b, Vector3(side * 0.004, 0.02, 0.0), arm, Vector2(0.034, 0.045), Vector2(0.056 + 0.002 * g, 0.068 + 0.002 * g), 0.125 + 0.002 * g, 0.0, 360.0, 6, [q.main, q.main, q.pale if g >= 3 else q.deep], rim, "flat", 0.0, 0.003, 0.14, 4, 0.9)
	# The shoulder: silk first, plates and floating runes later.
	var top := Vector3(side * 0.012, 0.012, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	if g < 2:
		Tailor.plate(b, top, out, Vector3(0.062, 0.045, 0.058), 115.0, 88.0, 4.0, [q.main, q.deep], rim, 0.0, 0.0, 0.2, 0.05)
		return
	var grow := 1.0 + 0.028 * g
	if g >= 4:
		Tailor.plate(b, top + Vector3(side * 0.012, -0.016, 0), out, Vector3(0.076, 0.052, 0.072) * grow, 100.0, 60.0, -14.0, [q.deep, q.main], q.metal, 22.0, 0.03, 0.18, 0.14)
	Tailor.plate(b, top, out, Vector3(0.068, 0.052, 0.064) * grow, 112.0, 88.0, 2.0, [q.pale if g >= 6 else q.main, q.main], q.metal, 20.0, 0.05, 0.2, 0.12)
	var badge := top + Vector3(side * 0.05 * grow, 0.034 * grow, 0.03)
	var face := Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.5)
	Weaver.star(b, badge, face, 0.024 + 0.0014 * g, 5 if g < 4 else 8, q.metal, false, 0.42 if g < 4 else 0.34, 0.24, 1.0 if g < 4 else 1.32)
	Tailor.jewel(b, badge + face * Vector3(0, 0, 0.006), face, Vector3(0.016, 0.016, 0.008), q.gem)
	if g >= 5:
		# Crystals standing off the shoulder, floating free from the ★150 on.
		var lift := 0.0 if g < 6 else 0.022
		var n := 3 if g < 8 else (4 if g < 11 else 5)
		for k in n:
			var u := float(k) / (n - 1)
			var lean := Basis(Vector3.BACK, -side * lerpf(0.12, 1.0, u)) * Basis(Vector3.RIGHT, 0.0)
			var tall := (0.09 + 0.006 * (g - 5)) * (1.0 - 0.32 * absf(u - 0.3))
			Weaver.crystal(b, top + lean * Vector3(0, 0.055 * grow + lift, -0.012), lean, 0.026 + 0.001 * g, tall, q.gem if k % 2 == 0 else q.glow, true)
	if g >= 6:
		# The rune ring turning round the shoulder.
		var turn := Basis(Vector3.BACK, -side * 0.42)
		var beads := [q.gem, q.edge] if g < 8 else [q.gem, q.edge, q.glow, q.edge]
		Weaver.orbit(b, top + Vector3(side * 0.014, 0.022, 0), turn, 0.1 + 0.0035 * (g - 6), 0.0065, q.metal, beads, 0.0155, 45.0, false)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.005)
	var rim: Variant = q.metal if g > 0 else (q.deep as Color).lightened(0.1)
	var long := [0.15, 0.185, 0.205, 0.22, 0.225, 0.23, 0.235, 0.24, 0.245, 0.25, 0.255, 0.262][g] as float
	var wide := 0.2 + 0.0045 * g
	# The under-robe, pale and longer; the over-robe, open in front; from ★150 a third,
	# short and starred, over the hips.
	if g >= 2:
		Weaver.robe(b, c + Vector3(0, 0.085, 0), Weaver.IDENTITY, Vector2(0.136, 0.116), Vector2(wide - 0.014, wide - 0.024), long + 0.024, 30.0, 330.0, 9, [q.pale, q.pale, (q.pale as Color).lerp(q.gem, 0.35)], q.metal if g >= 4 else null, "points" if g >= 5 else "flat", 0.12, 0.007, 0.05)
	Weaver.robe(b, c + Vector3(0, 0.092, 0), Weaver.IDENTITY, Vector2(0.142, 0.122), Vector2(wide + 0.012, wide), long, 26.0 if g < 2 else 38.0, 334.0 if g < 2 else 322.0, 9, [q.main, q.main, q.deep] if g != 10 else [q.main, q.main, Color("e2d4ff")], rim, "flat" if g < 4 else "points", 0.1, 0.008, 0.07)
	if g >= 6:
		# Its two halves leave the back to the cape.
		for from: float in [44.0, 228.0]:
			Weaver.robe(b, c + Vector3(0, 0.098, 0), Weaver.IDENTITY, Vector2(0.148, 0.128), Vector2(0.205 + 0.003 * g, 0.19 + 0.003 * g), 0.1 + 0.004 * (g - 6), from, from + 88.0, 3, [q.deep, q.deep if g != 10 else q.pale], q.metal, "points", 0.0, 0.006, 0.12, 5)
	# The girdle.
	Weaver.hoop(b, c + Vector3(0, 0.092, 0), Weaver.IDENTITY, Vector2(0.142, 0.124), Vector2(0.012, 0.022), q.deep if g > 0 else Color("a98656"), 0.0, 360.0, false, 26)
	if g >= 1:
		for y: float in [0.112, 0.072]:
			Weaver.hoop(b, c + Vector3(0, y, 0), Weaver.IDENTITY, Vector2(0.146, 0.128), Vector2(0.0075, 0.0055), q.metal, 0.0, 360.0, false, 26)
	# The tabard falling between the knees.
	if g >= 1:
		var fall := 0.12 + 0.008 * mini(g, 10)
		Tailor.panel(b, Vector3(0, 0.075, 0.125), Weaver.turned(0.0, -6.0), fall, 0.085, [q.deep, q.main, q.main] if g != 10 else [q.deep, q.deep, q.main], q.metal, "point", 0.02, 0.12, 0.0, 0.0, 0.0055, false, 5)
		if g >= 3:
			var spot := Vector3(0, 0.075, 0.125) + Weaver.turned(0.0, -6.0) * Vector3(0, -fall * 0.56, 0.021)
			Weaver.star(b, spot, Weaver.turned(0.0, -12.0), 0.021, 8, q.metal, false, 0.34, 0.2, 1.35)
	var buckle := Vector3(0, 0.092, 0.137)
	if g == 0:
		# A rope knot and a pocket book at the hip.
		Weaver.orb(b, buckle, 0.018, Color("a98656"))
		Weaver.ribbon(b, [buckle + Vector3(-0.004, -0.01, 0.002), buckle + Vector3(-0.012, -0.05, 0.008), buckle + Vector3(-0.02, -0.095, 0.004)], Vector3.RIGHT, 0.014, 0.018, [Color("a98656"), Color("c9a878")])
		var book := Weaver.turned(62.0, -8.0)
		StarGearArt._part(b, MeshKit.box(), Color("5a2f7a"), book * Vector3(0, 0, 0.165) + Vector3(0, 0.035, 0), Vector3(0.062, 0.08, 0.026), Vector3(-8, 62, 0))
		StarGearArt._part(b, MeshKit.box(), q.pale, book * Vector3(0, 0, 0.165) + Vector3(0, 0.035, 0), Vector3(0.056, 0.084, 0.018), Vector3(-8, 62, 0))
		return
	Weaver.star(b, buckle, Weaver.IDENTITY, 0.032 + 0.0012 * g, 5 if g < 4 else 8, q.metal, false, 0.46 if g < 4 else 0.38, 0.24, 1.0 if g < 4 else 1.25)
	Tailor.jewel(b, buckle + Vector3(0, 0, 0.005), Weaver.IDENTITY, Vector3(0.022, 0.022, 0.011), q.gem)
	if g >= 5:
		# Star charms at the hips.
		for s: float in [-1.0, 1.0]:
			for k in (1 if g < 8 else 2):
				var turn := Weaver.turned(s * (33.0 + 17.0 * k), -10.0)
				var root := turn * Vector3(0, 0, 0.156) + Vector3(0, 0.08, 0)
				var hang := 0.085 - 0.022 * k
				Tailor.panel(b, root, turn, hang, 0.012, [q.metal, q.edge], null, "", 0.012, 0.1, 0.0, 0.0, 0.0, false, 2)
				Weaver.star(b, root + turn * Vector3(0, -hang - 0.014, 0.016), turn, 0.021, 4, q.gem, true, 0.34, 0.24)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.008)
	var rim: Variant = q.metal if g > 0 else null
	# A turned-down cuff, then a star greave, then ankle crystals.
	Weaver.robe(b, c + Vector3(0, 0.012, 0), Weaver.IDENTITY, Vector2(0.056, 0.058), Vector2(0.071, 0.074), 0.044 + 0.001 * g, 0.0, 360.0, 6, [q.main if g > 0 else q.pale, q.deep], rim, "points" if g >= 2 else "flat", 0.0, 0.002, 0.2, 3)
	if g >= 3:
		Tailor.plate(b, c + Vector3(0, -0.062, 0), Weaver.IDENTITY, Vector3(0.064, 0.085, 0.07), 62.0, 40.0, -30.0, [q.metal, (q.metal as Color).darkened(0.12)], q.edge, 16.0, 0.07, 0.16, 0.06, false, 6, 4)
	if g >= 1:
		var at := c + Vector3(0, -0.012, 0.078)
		Weaver.star(b, at, Weaver.IDENTITY, 0.018 + 0.001 * g, 5 if g < 4 else 8, q.edge, false, 0.44 if g < 4 else 0.36, 0.24, 1.0 if g < 4 else 1.3)
		Tailor.jewel(b, at + Vector3(0, 0, 0.004), Weaver.IDENTITY, Vector3(0.011, 0.011, 0.006), q.gem)
	if g >= 6:
		for s: float in [-1.0, 1.0]:
			var lean := Basis(Vector3.BACK, -s * 0.5)
			Weaver.crystal(b, c + Vector3(s * 0.068, -0.02, -0.006), lean, 0.017, 0.055 + 0.003 * (g - 6), q.gem, true, 5)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	Weaver.ring(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0045, q.metal, false, 0.0, 360.0, 14)
	Weaver.star(b, Vector3(0, 0, 0.029), Weaver.IDENTITY, 0.013 + 0.0009 * q.g, 5 if q.g < 4 else 8, q.metal, false, 0.4, 0.3, 1.0 if q.g < 4 else 1.3)
	Tailor.jewel(b, Vector3(0, 0, 0.031), Weaver.IDENTITY, Vector3(0.013, 0.013, 0.008), q.gem)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var at := Vector3(0, -0.004, 0.119)
	Weaver.ribbon(b, Tailor.curve([Vector3(-0.06, 0.085, 0.066), Vector3(-0.034, 0.03, 0.11), at + Vector3(0, 0.012, 0), Vector3(0.034, 0.03, 0.11), Vector3(0.06, 0.085, 0.066)], 3), Vector3(0, 0, 1).cross(Vector3.RIGHT), 0.007, 0.007, [q.metal])
	Weaver.moon(b, at, Weaver.IDENTITY, 0.022 + 0.0008 * g, 0.42, q.metal, false, 110.0, 0.2)
	Weaver.star(b, at + Vector3(0, 0.004, 0.004), Weaver.IDENTITY, 0.013 + 0.0006 * g, 4, q.gem, true, 0.36, 0.3)
