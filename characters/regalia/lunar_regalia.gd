extends RefCounted
## The moon goddess's regalia: a flowing gown of white over violet, a crescent tiara, moon
## plates on the shoulders and long moonlight veils. She starts as a temple maiden with a
## ribbon and a paper moon; the gown gains a layer, a sleeve and a veil at a time; then the
## moonflower, the ice moon, the halo, the eclipse, the full moon of her own set, heaven's
## golden moon, and the Chatur's mandorla of crescents.

const Weaver := preload("res://characters/regalia/weaver.gd")
const OWN := {"tint": Color("e4defc"), "deep": Color("4b3a9a"), "pale": Color("fbf9ff"), "heaven": Color("fffbf2"), "plain": 0.5, "star_mix": 0.62,
	"chatur": Color("3fb4f4"), "abyss": Color("173a8c"), "royal": Color("ffd25e"), "star": Color("eafaff")}
const IDENTITY := Basis.IDENTITY


static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := Weaver.dress(p, rank, OWN)
	var g: int = q.g
	if rank in [Regalia.SET, Regalia.SKY]:
		q.main = Color("f3f0ff") if rank == Regalia.SET else Color("dcecff")
		q.deep = Color("6a55c8") if rank == Regalia.SET else Color("3f78d0")
		q.pale = Color("ffffff")
		q.dark = Color("33276e") if rank == Regalia.SET else Color("1f3f80")
	elif rank == Regalia.DIVINE:
		q.main = Color("f1eefe")
		q.deep = Color("5a45b0")
	elif rank == Regalia.HEAVEN:
		q.deep = Color("8f78e0")
		q.gem = Color("c0a4ff")
	# What shines: moonlight in the tier's own tone.
	q.moon = [Color("fff4d8"), Color("e8f0ff"), Color("dff0ff"), Color("fff8e0"), Color("d8ffe8"), Color("c8f2ff"), Color("fff2c8"), Color("d9b0ff"), Color("e6dcff"), Color("d4f0ff"), Color("fff6d0"), Color("f2fdff")][g]
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


## A flower of the moon: six petals and a lit heart.
static func _bloom(b: Dictionary, at: Vector3, basis: Basis, r: float, petal: Color, tip: Color, heart: Color) -> void:
	for k in 6:
		var turn := basis * Basis(Vector3.BACK, PI + TAU * k / 6.0)
		Tailor.panel(b, at, turn, r, r * 0.72, [tip, petal, petal], null, "leaf", r * 0.22, 0.14, 0.0, 0.0, 0.0, false, 3)
	Weaver.orb(b, at + basis * Vector3(0, 0, r * 0.12), r * 0.2, heart, true, 6)


static func _teardrop(b: Dictionary, at: Vector3, basis: Basis, h: float, q: Dictionary) -> void:
	Tailor.panel(b, at, basis, h * 0.45, h * 0.05, [q.metal, q.metal], null, "", 0.0, 0.0, 0.0, 0.0, 0.0, false, 1)
	Weaver.crystal(b, at + basis * Vector3(0, -h, 0), basis, h * 0.24, h * 0.55, q.moon, true, 5, 0.35)


# --- The tiara ------------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var f := g / 11.0
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var c := Vector3(0, 0.212, 0.0)
	var r := Vector2(0.193, 0.19)
	var brow := c + tilt * Vector3(0, 0.012, r.y + 0.01)
	Weaver.hoop(b, c, tilt, r, Vector2(0.0065, 0.012 if g > 0 else 0.016), q.metal if g > 0 else q.deep, 0.0, 360.0, false, 24)
	if g == 0:
		# A ribbon, a paper moon and a bow over the ear.
		Weaver.moon(b, brow + Vector3(0, 0.012, 0), tilt * Basis(Vector3.BACK, -0.45), 0.036, 0.42, q.moon, false, 105.0, 0.16)
		for s: float in [-1.0, 1.0]:
			var at := c + Vector3(0.19, 0.012, 0.03)
			var face := Basis(Vector3.UP, 1.15)
			Tailor.panel(b, at, face * Basis(Vector3.BACK, s * 1.35), 0.085, 0.062, [q.deep, q.main], null, "round", 0.0, 0.3, 0.0, 0.0, 0.0, false, 4)
			Weaver.ribbon(b, Tailor.curve([at, at + Vector3(0.014, -0.06, 0.012 * s), at + Vector3(0.008, -0.13, 0.03 * s)], 3), face * Vector3.RIGHT, 0.026, 0.034, [q.deep, q.main])
		return
	# The crescent stands over the brow, on a band that rises to it.
	var size := lerpf(0.058, 0.098, f)
	for s: float in [-1.0, 1.0]:
		for k in 2 + mini(g / 3, 2):
			var a := deg_to_rad(s * (17.0 + 15.0 * k))
			var at := c + tilt * Vector3(sin(a) * r.x, 0.008, cos(a) * r.y)
			var turn := tilt * Basis(Vector3.UP, a)
			Tailor.panel(b, at, turn * Basis(Vector3.BACK, PI + s * 0.5), (0.062 + 0.005 * g) * (1.0 - 0.2 * k), 0.03, [q.metal, q.edge], q.metal if g >= 5 else null, "leaf", 0.0, 0.16, 0.003, 0.0, 0.003, false, 4)
			if g >= 2 and k < 2:
				Tailor.jewel(b, at + turn * Vector3(0, 0.0, 0.009), turn, Vector3(0.015, 0.02, 0.008), q.gem, null, "drop")
	Weaver.moon(b, brow + tilt * Vector3(0, size * 0.72, 0.004), tilt, size, 0.4, q.metal, false, 108.0, 0.17, q.edge, 16)
	Weaver.orb(b, brow + tilt * Vector3(0, size * 0.78, 0.006), size * 0.34, q.moon, true, 9)
	Tailor.jewel(b, brow + tilt * Vector3(0, -0.012, 0.004), tilt, Vector3(0.022, 0.03, 0.011), q.gem, q.metal, "drop")
	if g >= 3:
		Weaver.star(b, brow + tilt * Vector3(0, size * 1.75, 0.0), tilt, 0.026 + 0.0018 * g, 4, q.moon, true, 0.38, 0.25, 1.0, 1.4)
	# Teardrops at the ears.
	for s: float in [-1.0, 1.0]:
		if g >= 2:
			_teardrop(b, c + Vector3(s * 0.207, -0.005, 0.03), Basis(Vector3.UP, s * 1.0), 0.07 + 0.004 * g, q)
		if g == 4 or g == 10:
			_bloom(b, c + Vector3(s * 0.2, 0.024, 0.052), Basis(Vector3.UP, s * 1.15), 0.05, Color("ffffff"), q.gem if g == 4 else Star500Gear.JADE.lightened(0.4), q.moon)
			_bloom(b, c + Vector3(s * 0.196, 0.062, 0.012), Basis(Vector3.UP, s * 1.4), 0.036, q.pale, q.gem, q.moon)
		if g == 5:
			for k in 3:
				var a := deg_to_rad(s * (52.0 + 15.0 * k))
				Weaver.crystal(b, c + tilt * Vector3(sin(a) * r.x, 0.0, cos(a) * r.y), tilt * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.3), 0.026, 0.1 - 0.016 * k, q.gem, true, 5)
		if g == 6 or g >= 8:
			Tailor.wing(b, c + Vector3(s * 0.2, 0.012, -0.004), Basis(Vector3.UP, PI * 0.5 - s * PI * 0.5 + s * 0.65), 0.125 + 0.009 * (g - 6), 4, [q.pale, q.main], q.metal, 74.0, 4.0)
	# The veils: moonlight falling either side of the hair.
	if g >= 3:
		var long := 0.3 + 0.021 * (g - 3)
		for s: float in [-1.0, 1.0]:
			for k in (1 if g < 6 else 2):
				var root := c + Vector3(s * (0.155 - 0.05 * k), 0.012, -0.125 - 0.045 * k)
				var fall := long * (1.0 - 0.14 * k)
				Weaver.ribbon(b, Tailor.curve([root, root + Vector3(s * 0.075, -fall * 0.26, -0.05), root + Vector3(s * 0.07, -fall * 0.6, -0.055), root + Vector3(s * 0.13, -fall, -0.115)], 4), Vector3(1.0, 0, 0.55 * s), 0.075, 0.12 + 0.004 * g, [q.pale, q.pale, q.main, (q.gem as Color).lerp(q.pale, 0.35)], q.metal if g >= 5 else null)
	# The moon behind the head.
	if g >= 6:
		var halo := c + Vector3(0, 0.125, -0.135)
		var big := 0.2 + 0.013 * (g - 6)
		match g:
			6, 8, 9:
				Weaver.moon(b, halo, IDENTITY, big, 0.2, q.metal, false, 74.0, 0.07, q.edge, 24)
				Weaver.ring(b, halo, IDENTITY, big * 1.12, 0.009, q.moon, true, 62.0, 298.0, 20)
			7:
				Weaver.ring(b, halo, IDENTITY, big, 0.02, q.dark, false, 50.0, 310.0, 24)
				Weaver.ring(b, halo, IDENTITY, big * 1.11, 0.009, q.moon, true, 50.0, 310.0, 24)
				Weaver.moon(b, halo + Vector3(0, 0, 0.012), Basis(Vector3.BACK, 0.5), big, 0.2, q.metal, false, 130.0, 0.06, q.edge, 18)
			10, 11:
				Weaver.moon(b, halo, IDENTITY, big * 1.08, 0.24, q.metal, false, 70.0, 0.07, q.edge, 26)
				Weaver.moon(b, halo + Vector3(0, 0.0, 0.014), IDENTITY, big * 0.86, 0.14, q.main if g == 11 else Star500Gear.JADE, false, 76.0, 0.09, q.moon, 22)
				Weaver.ring(b, halo, IDENTITY, big * 1.2, 0.009, q.moon, true, 62.0, 298.0, 22)
		# The phases ride its rim.
		if g >= 8:
			var n := [7, 7, 9, 9][g - 8] as int
			for k in n:
				var a := deg_to_rad(lerpf(-104.0, 104.0, float(k) / (n - 1)))
				var at := halo + Vector3(sin(a), cos(a), 0) * big * (1.12 if g < 10 else 1.2)
				if k == n / 2:
					Weaver.star(b, at + Vector3(0, 0.012, 0.004), IDENTITY, 0.048 + 0.004 * (g - 8), 8, q.metal, false, 0.36, 0.2, 1.4)
					Tailor.jewel(b, at + Vector3(0, 0.012, 0.012), IDENTITY, Vector3(0.024, 0.024, 0.01), q.gem)
				elif g >= 10 and k % 2 == 1:
					Tailor.panel(b, at, Basis(Vector3.BACK, PI - a), 0.075, 0.034, [q.metal, q.edge], null, "flame", 0.0, 0.2, 0.003, 0.0, 0.0, false, 4)
				else:
					Weaver.orb(b, at, 0.021, q.moon if k % 2 == 0 else q.gem, true, 7)


# --- The gown ---------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.006)
	var rim: Variant = q.metal if g > 0 else q.deep
	# The bodice: violet beneath, white silk crossing over the breast.
	Weaver.robe(b, c + Vector3(0, 0.068, 0.008), IDENTITY, Vector2(0.086, 0.092), Vector2(0.132, 0.114), 0.185, 0.0, 360.0, 6, [q.deep, q.deep, q.main], null, "flat", 0.0, 0.0015, 0.1, 4, 0.6)
	for s: float in [-1.0, 1.0]:
		var z := 0.0 if s < 0.0 else 0.005
		Weaver.ribbon(b, Tailor.curve([Vector3(s * 0.098, 0.078, 0.045), Vector3(s * 0.056, 0.03, 0.115 + z), Vector3(-s * 0.02, -0.04, 0.132 + z), Vector3(-s * 0.094, -0.1, 0.094)], 4), Vector3(s * 0.55, 0.8, 0.25), 0.066, 0.056, [q.main, q.pale, q.main], rim)
	# The back of the bodice and the off-shoulder drape.
	Weaver.robe(b, c + Vector3(0, 0.075, 0), IDENTITY, Vector2(0.09, 0.09), Vector2(0.137, 0.115), 0.18, 74.0, 286.0, 5, [q.main, q.main, q.pale], null, "flat", 0.0, 0.002, 0.05, 4, 0.6)
	Weaver.robe(b, c + Vector3(0, 0.1, -0.003), IDENTITY, Vector2(0.068, 0.064), Vector2(0.152 + 0.0016 * g, 0.128 + 0.0014 * g), 0.074 + 0.003 * g, 20.0, 340.0, 10, [q.main, q.pale], rim, "waves" if g < 5 else "points", 0.1, 0.005, 0.13, 5, 0.66)
	if g >= 5:
		Weaver.robe(b, c + Vector3(0, 0.109, -0.003), IDENTITY, Vector2(0.06, 0.058), Vector2(0.122, 0.106), 0.052, 20.0, 340.0, 9, [q.deep, (q.deep as Color).lerp(q.gem, 0.4)], q.metal, "waves", 0.1, 0.003, 0.16, 4, 0.66)
	# A choker and the breast moon.
	Weaver.hoop(b, c + Vector3(0, 0.112, 0.002), IDENTITY, Vector2(0.057, 0.055), Vector2(0.0055, 0.009), q.metal if g > 0 else q.deep, 0.0, 360.0, false, 18)
	var at := Vector3(0, 0.045, 0.127)
	var size := 0.026 + 0.0014 * g
	Weaver.moon(b, at, IDENTITY, size, 0.42, q.metal, false, 105.0, 0.2, q.edge, 12)
	Weaver.orb(b, at + Vector3(0, size * 0.12, 0.002), size * 0.4, q.moon, true, 7)
	if g >= 2:
		for s: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 6):
				var spot := Vector3(s * (0.046 + 0.032 * k), 0.057 + 0.012 * k, 0.114 - 0.022 * k)
				Tailor.jewel(b, spot, Basis(Vector3.UP, s * (0.4 + 0.3 * k)), Vector3(0.013, 0.019, 0.008), q.gem, q.metal, "drop")
	_veils(b, q)


## The moonlight at her back: a narrow train and long veils drifting off to either side.
static func _veils(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var back := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.15)
	var at := Vector3(0, 0.072, -0.106)
	var long := [0.2, 0.27, 0.32, 0.36, 0.375, 0.39, 0.4, 0.405, 0.415, 0.42, 0.43, 0.445][g] as float
	var hem := [0.2, 0.23, 0.26, 0.28, 0.3, 0.32, 0.33, 0.34, 0.36, 0.37, 0.39, 0.42][g] as float
	var push := 0.075 + 0.0075 * maxi(g - 5, 0)
	Tailor.cape(b, at, back, long, 0.16, hem, [q.deep, q.deep, (q.deep as Color).lerp(q.gem, 0.55)] if g in [0, 1, 2, 7] else [q.main, q.pale, (q.gem as Color).lerp(q.pale, 0.45), q.deep], q.metal if g >= 2 else q.main, 4, push, "round", 0.011)
	if g >= 2:
		# Veils, a pair more with each age.
		var pairs := [0, 0, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3][g] as int
		for s: float in [-1.0, 1.0]:
			for k in pairs:
				var root := Vector3(s * (0.07 + 0.022 * k), 0.082 - 0.012 * k, -0.1 + 0.012 * k)
				var fall := long * (0.96 - 0.1 * k) + 0.02
				var wide := 0.12 + 0.05 * k + 0.004 * g
				Weaver.ribbon(b, Tailor.curve([root, root + Vector3(s * wide * 0.72, -fall * 0.24, -0.055), root + Vector3(s * wide * 0.62, -fall * 0.58, -0.075), root + Vector3(s * (wide + 0.05), -fall, -0.13)], 4), Vector3(1.0, 0, 0.4 * s), 0.05, 0.088, [q.pale, q.main, (q.gem as Color).lerp(q.pale, 0.3)] if k % 2 == 0 else [q.deep, (q.deep as Color).lerp(q.gem, 0.5), q.moon], q.metal if g >= 4 else null)
	if g >= 4:
		# The moon's course sewn down the train.
		for k in mini(g - 1, 5):
			var u := 0.38 + 0.125 * k
			var spot := at + back * Vector3(0, -long * u * 0.98, push * u * u + 0.016)
			if k % 2 == 0:
				Weaver.moon(b, spot, back * Basis(Vector3.BACK, 0.5), 0.021 + 0.0012 * g - 0.002 * k, 0.4, q.metal, false, 110.0, 0.12, null, 10)
			else:
				Weaver.star(b, spot, back, 0.016, 4, q.gem if g != 7 else q.moon, true, 0.32, 0.16)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var rim: Variant = q.metal if g > 0 else q.deep
	var arm := Basis(Vector3.BACK, side * 0.5)
	# A slit sleeve of silk, its tail longer as she rises.
	Weaver.robe(b, Vector3(side * 0.004, 0.014, 0.0), arm, Vector2(0.035, 0.045), Vector2(0.058 + 0.0015 * g, 0.07 + 0.0015 * g), 0.1 + 0.002 * g, 0.0, 360.0, 6, [q.main, q.pale, (q.gem as Color).lerp(q.pale, 0.55)], rim, "waves", 0.0, 0.004, 0.13, 4, 0.85)
	if g >= 3:
		for k in 1 + int(g >= 6):
			var turn := arm * Weaver.turned(180.0 if k == 0 else side * 115.0, -14.0)
			Tailor.panel(b, Vector3(side * 0.012, -0.05, 0.0) + turn * Vector3(0, 0, 0.05), turn, 0.15 + 0.007 * g, 0.075, [q.main, q.pale, q.deep], q.metal, "leaf", 0.03, 0.14, 0.0, side * 0.02, 0.0045, false, 7)
	var top := Vector3(side * 0.012, 0.012, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var grow := 1.0 + 0.024 * g
	if g < 2:
		# A puff of cloth caught with a ribbon.
		Tailor.plate(b, top, out, Vector3(0.063, 0.048, 0.058), 116.0, 88.0, -4.0, [q.pale, q.main], rim, 0.0, 0.0, 0.2, 0.0)
		if g == 1:
			Weaver.moon(b, top + Vector3(side * 0.045, 0.034, 0.03), Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.4), 0.021, 0.42, q.metal, false, 105.0, 0.2, null, 10)
		return
	# Petals of silver laid like a wing's coverts, then the moon standing on them.
	var plates := 2 if g < 6 else 3
	for k in plates:
		# Each one laps over the one below it.
		Tailor.plate(b, top + Vector3(0, -0.004, 0), out, Vector3(0.064 + 0.0045 * k, 0.05 + 0.0035 * k, 0.06 + 0.0045 * k) * grow, 104.0, 88.0, lerpf(-16.0, 26.0, float(k) / plates), [q.pale, q.main] if k > 0 else [q.deep, q.deep], q.metal, 20.0, 0.03, 0.2, 0.1, false, 8, 3)
	var crest := top + Vector3(side * 0.028 * grow, 0.064 * grow, 0.004)
	var face := Basis(Vector3.UP, side * 0.5) * Basis(Vector3.BACK, -side * 0.42)
	var size := 0.036 + 0.0032 * g
	Weaver.moon(b, crest + face * Vector3(0, size * 0.5, 0), face, size, 0.36, q.metal, false, 100.0, 0.17, q.edge, 14)
	Weaver.orb(b, crest + face * Vector3(0, size * 0.55, 0), size * 0.34, q.moon, true, 8)
	if g >= 8:
		Weaver.moon(b, crest + face * Vector3(0, size * 0.72, -0.016), face, size * 1.36, 0.2, q.gem if g < 10 else q.main, false, 92.0, 0.1, q.moon, 16)
	if g == 6 or g >= 9:
		Tailor.wing(b, top + Vector3(side * 0.04, 0.03, -0.028), Basis.IDENTITY if side > 0.0 else Basis(Vector3.UP, PI), 0.13 + 0.008 * (g - 6), 4, [q.pale, q.main], q.metal, 58.0, -10.0)
	if g >= 5:
		_teardrop(b, top + Vector3(side * 0.06 * grow, -0.012, 0.03), Basis(Vector3.UP, side * 0.9), 0.07 + 0.002 * g, q)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.005)
	var rim: Variant = q.metal if g > 0 else q.deep
	var long := [0.16, 0.195, 0.215, 0.23, 0.235, 0.24, 0.245, 0.25, 0.255, 0.258, 0.264, 0.272][g] as float
	var wide := 0.205 + 0.0045 * g
	# Violet beneath, white over it, a short silver overskirt from ★100 on.
	Weaver.robe(b, c + Vector3(0, 0.086, 0), IDENTITY, Vector2(0.136, 0.116), Vector2(wide, wide - 0.012), long + (0.02 if g > 0 else 0.0), 24.0, 336.0, 9, [q.deep, q.deep, (q.deep as Color).lerp(q.gem, 0.6)], q.metal if g >= 4 else null, "waves", 0.12, 0.008, 0.05)
	Weaver.robe(b, c + Vector3(0, 0.092, 0), IDENTITY, Vector2(0.142, 0.122), Vector2(wide + 0.018, wide + 0.006), long * (0.86 if g > 0 else 0.8), 40.0, 320.0, 9, [q.main, q.pale, q.pale if g < 5 else (q.gem as Color).lerp(q.pale, 0.62)], rim, "waves" if g < 3 else "points", 0.22, 0.01, 0.06)
	if g >= 5:
		# Its two halves leave the back to the train.
		for from: float in [52.0, 226.0]:
			Weaver.robe(b, c + Vector3(0, 0.098, 0), IDENTITY, Vector2(0.148, 0.128), Vector2(0.21 + 0.0025 * g, 0.196 + 0.0025 * g), 0.095 + 0.005 * (g - 5), from, from + 82.0, 3, [q.metal if g == 7 else q.deep, q.deep, q.main], q.metal, "points", 0.1, 0.007, 0.12, 5)
	Weaver.hoop(b, c + Vector3(0, 0.092, 0), IDENTITY, Vector2(0.143, 0.125), Vector2(0.011, 0.02), q.deep, 0.0, 360.0, false, 26)
	if g >= 1:
		for y: float in [0.111, 0.073]:
			Weaver.hoop(b, c + Vector3(0, y, 0), IDENTITY, Vector2(0.147, 0.129), Vector2(0.0065, 0.005), q.metal, 0.0, 360.0, false, 26)
	# The sash's two tails before the knees, the moon that clasps it.
	var fall := 0.14 + 0.009 * mini(g, 10)
	for s: float in [-1.0, 1.0]:
		var root := Vector3(s * 0.016, 0.08, 0.13)
		Weaver.ribbon(b, Tailor.curve([root, root + Vector3(s * 0.028, -fall * 0.35, 0.022), root + Vector3(s * 0.022, -fall * 0.7, 0.03), root + Vector3(s * 0.05, -fall, 0.05)], 3), Vector3(1, 0, -0.2 * s), 0.036, 0.06, [q.pale, q.main, (q.gem as Color).lerp(q.pale, 0.35)] if s > 0.0 else [q.deep, q.deep, (q.deep as Color).lerp(q.gem, 0.5)], rim)
	var buckle := Vector3(0, 0.094, 0.139)
	var size := 0.032 + 0.0018 * g
	Weaver.moon(b, buckle, IDENTITY, size, 0.4, q.metal if g > 0 else q.moon, false, 105.0, 0.2, q.edge, 14)
	Weaver.orb(b, buckle + Vector3(0, size * 0.12, 0.003), size * 0.36, q.moon if g > 0 else q.gem, g > 0, 8)
	if g >= 3:
		# Strings of moons looping over the hips.
		for s: float in [-1.0, 1.0]:
			for k in 4:
				var u := (k + 0.5) / 4.0
				var deg := s * lerpf(18.0, 78.0, u)
				var sag := 0.034 * sin(PI * u) + 0.012
				var spot := Weaver.turned(deg) * Vector3(0, 0, 0.158) + Vector3(0, 0.074 - sag, 0)
				Weaver.orb(b, spot, 0.0085 + 0.0003 * g, q.moon if k % 2 == 0 else q.metal, k % 2 == 0, 6)
			if g >= 6:
				_teardrop(b, Weaver.turned(s * 82.0) * Vector3(0, 0, 0.162) + Vector3(0, 0.075, 0), Weaver.turned(s * 82.0, -8.0), 0.095, q)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.008)
	Weaver.robe(b, c + Vector3(0, 0.012, 0), IDENTITY, Vector2(0.055, 0.057), Vector2(0.068, 0.071), 0.036 + 0.001 * g, 0.0, 360.0, 6, [q.pale, q.main], q.metal if g > 0 else q.deep, "waves" if g < 4 else "points", 0.0, 0.003, 0.2, 3)
	for k in 2 + int(g >= 4):
		Weaver.hoop(b, c + Vector3(0, -0.054 - 0.024 * k, 0.003), Basis(Vector3.BACK, 0.32 * (1.0 if k % 2 == 0 else -1.0)), Vector2(0.054, 0.056), Vector2(0.0035, 0.005), q.metal if g >= 2 else q.pale, 0.0, 360.0, false, 14)
	if g >= 1:
		var size := 0.019 + 0.0011 * g
		var at := c + Vector3(0, -0.01, 0.075)
		Weaver.moon(b, at, IDENTITY, size, 0.4, q.metal, false, 105.0, 0.2, q.edge, 10)
		Weaver.orb(b, at + Vector3(0, size * 0.1, 0.002), size * 0.36, q.moon, true, 6)
	if g >= 4:
		for s: float in [-1.0, 1.0]:
			Tailor.wing(b, c + Vector3(s * 0.058, -0.012, -0.014), Basis(Vector3.UP, PI * 0.5 - s * PI * 0.5 + s * 0.7), 0.062 + 0.0045 * (g - 4), 3, [q.pale, q.main], q.metal, 64.0, 10.0)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	Weaver.ring(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0045, q.metal, false, 0.0, 360.0, 14)
	Weaver.moon(b, Vector3(0, 0, 0.029), IDENTITY, 0.014 + 0.0008 * q.g, 0.42, q.metal, false, 105.0, 0.25, q.edge, 10)
	Weaver.orb(b, Vector3(0, 0.002, 0.031), 0.0066 + 0.0003 * q.g, q.moon, true, 6)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, 0.0, 0.136)
	Weaver.ribbon(b, Tailor.curve([Vector3(-0.058, 0.09, 0.066), Vector3(-0.036, 0.034, 0.116), at + Vector3(0, 0.012, 0), Vector3(0.036, 0.034, 0.116), Vector3(0.058, 0.09, 0.066)], 3), Vector3(0, 1, 0.3), 0.006, 0.006, [q.metal])
	Weaver.star(b, at, IDENTITY, 0.016 + 0.0006 * q.g, 8, q.metal, false, 0.38, 0.2, 1.3)
	Tailor.jewel(b, at + Vector3(0, 0, 0.003), IDENTITY, Vector3(0.014, 0.018, 0.009), q.gem, null, "drop")
	_teardrop(b, at + Vector3(0, -0.014, 0.002), IDENTITY, 0.036, q)
