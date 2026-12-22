extends RefCounted
## The priest's wardrobe: a saint of the cathedral. A novice's linen and wooden cross; a
## curate's stole; the white alb over a coloured cassock; then, star by star, the split
## cope, the mitre crown, and behind the head a rose window of stained glass that opens
## wider with every tier (thin halo, arcs, full window, sunburst, double window), until
## Brahma's radiance: a tiered Thai crown in a wheel of golden rays.

const WHITE := Color("f8f2e6")
const GOLD := Color("f0bc4a")


## How far up the ladder: 0-9 plain, 10-13 the stars, 14 divine, 15 set, 16 sky, 17 heaven,
## 18 chatur.
static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var out := {"white": WHITE, "metal": GOLD, "gem": p.get("gem", Color("fff2a0")), "accent": p.cloth, "t": t}
	if t < 10:
		out.white = [Color("e2cfa8"), Color("e8dabb"), Color("f1e8d2"), Color("f6efdd"), WHITE][mini(t, 4)]
		out.metal = [Color("9a6a3c"), Color("b9804a"), Color("c9d0da"), Color("d8b070"), GOLD][mini(t, 4)]
		if t == 7:
			out.accent = Color("9a6fc0")
		elif t == 9:
			out.accent = Color("2f6fd0")
			out.gem = Color("7adcff")
	elif t < 14:
		out.accent = [Color("1f8a68"), Color("2b5fc0"), Color("2a8ad0"), Color("6a2f9a")][t - 10]
		out.metal = [GOLD, Color("b8d8f2"), Color("f2c862"), Color("e0a840")][t - 10]
		if t == 12:
			out.accent = Color("d8486a")
	elif t == 14:
		out.accent = Color("3f9d90")
		out.metal = Color("e4c878")
	elif t == 15:
		out.accent = Color("f2843a")
		out.metal = Color("f6c844")
	elif t == 16:
		out.accent = Color("58aef0")
		out.metal = Color("f4d488")
	elif t == 17:
		out.accent = Color("1fae86")
		out.metal = Color("f6c04a")
	else:
		out.white = Color("fff4d2")
		out.accent = Color("ffc21a")
		out.metal = Color("d8860e")
		out.gem = Color("fff2a0")
	out["deep"] = (out.accent as Color).darkened(0.35)
	out["glass"] = _glass(out, t)
	return out


## The window's panes.
static func _glass(q: Dictionary, t: int) -> Array:
	if t == 16:
		return [Color("ff8ab0"), Color("ffc65a"), Color("fff07a"), Color("7af0a8"), Color("6ad0ff"), Color("b08aff")]
	if t == 18:
		return [Color("ffe25a"), Color("fff6c8"), Color("ffb52a"), Color("fff6c8")]
	if t == 17:
		return [Color("4ae0b0"), Color("fff0b0"), Color("8af0ff"), Color("fff0b0")]
	if t == 15:
		return [Color("ffb84a"), Color("fff0a8"), Color("ff8a5a"), Color("fff0a8")]
	var a: Color = q.accent
	return [a.lightened(0.18), (q.gem as Color).lightened(0.15), Color("fff0b8"), (q.gem as Color).lightened(0.15)]


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _sleeve(b, q, side)
		"belt": _robe(b, q)
		"helm": _crown(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- Chest: alb, stole, mozzetta, collar, cope -----------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.008)
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	# The alb's bodice, closed all round.
	Couture.loft(b, mid, I, [Vector3(0.075, 0.075, 0.072), Vector3(0.045, 0.105, 0.098), Vector3(-0.02, 0.112, 0.106), Vector3(-0.08, 0.112, 0.102), Vector3(-0.125, 0.122, 0.108)], [white, white, white.darkened(0.08)])
	# The stole: two bands from the neck down the breast, over the bodice.
	if t >= 2:
		var w := 0.034 + 0.0012 * mini(t, 12)
		for s: float in [-1.0, 1.0]:
			var lean := Basis(Vector3.BACK, s * -0.1) * Basis(Vector3.RIGHT, 0.02)
			Tailor.panel(b, Vector3(s * 0.057, 0.07, 0.088), lean, 0.19, w, [accent.darkened(0.12), accent], metal if t >= 3 else null, "straight", 0.0, 0.05, 0.0, 0.0, 0.0045, false, 5)
	else:
		# The novice's wooden cross on a cord.
		StarGearArt._line(b, [Vector3(-0.05, 0.08, 0.07), Vector3(-0.026, 0.02, 0.099), Vector3(0, -0.008, 0.103), Vector3(0.026, 0.02, 0.099), Vector3(0.05, 0.08, 0.07)], 0.0035, (q.accent as Color).darkened(0.3))
		Couture.cross(b, Vector3(0, -0.03, 0.105), I, 0.022, metal, null, 1.4)
	# The shoulder cape: a novice's cowl, then the mozzetta, scalloped in gold.
	var cowl: Color = accent if t < 10 else white
	var wide := 0.142 + 0.0012 * mini(t, 10)
	if t < 10:
		Couture.loft(b, mid, I, [Vector3(0.105, 0.05, 0.052), Vector3(0.088, 0.08, 0.078), Vector3(0.062, 0.122, 0.104), Vector3(0.02, wide, 0.122)], [cowl.darkened(0.18), cowl, cowl.lightened(0.06)], metal if t >= 2 else cowl.darkened(0.3), -180.0 + (0.0 if t < 4 else 0.0), 180.0, 0, 0.0, 24, "front" if t < 4 else "points", 0.035, false, 0.2)
		if t < 4:
			# The hood lying on the back.
			Tailor.plate(b, Vector3(0, 0.075, -0.085), Basis(Vector3.UP, PI), Vector3(0.08, 0.07, 0.05), 85.0, 55.0, -60.0, [cowl.darkened(0.12), cowl.lightened(0.05)], cowl.darkened(0.3))
	else:
		# Two tiers of it, the upper in the tier's colour.
		Couture.loft(b, mid, I, [Vector3(0.08, 0.09, 0.084), Vector3(0.05, 0.135, 0.114), Vector3(-0.012, wide + 0.012, 0.132)], [white, white.darkened(0.06)], metal, -180.0, 180.0, 8, 0.03, 32, "points", 0.03, false, 0.2)
		Couture.loft(b, mid, I, [Vector3(0.106, 0.05, 0.052), Vector3(0.09, 0.082, 0.078), Vector3(0.066, 0.12, 0.102), Vector3(0.034, wide - 0.004, 0.12)], [accent.darkened(0.25), accent, accent.lightened(0.08)], metal, -180.0, 180.0, 0, 0.0, 24, "front", 0.03, false, 0.2)
	# The standing collar, higher and wider with the tiers, open at the throat.
	var collar: Color = white if t >= 4 else accent.lightened(0.05)
	Couture.collar(b, Vector3(0, 0.072, -0.012), Vector2(0.078, 0.08), 0.05, 0.052 + 0.0052 * t, 0.012 + 0.0032 * t, 34.0 if t < 10 else 38.0, [collar, collar.darkened(0.1)], metal if t >= 2 else null)
	# The pectoral cross.
	if t >= 4:
		var s := 0.024 + 0.0012 * (t - 4)
		if t >= 12:
			Couture.hoop(b, Vector3(0, 0.0, 0.118), I, s * 1.05, 0.0035, 0.004, metal, 0.0, 360.0, 14)
		Couture.cross(b, Vector3(0, 0.0, 0.12), I, s, metal.lightened(0.1), q.gem, 1.35)
	# The cope: two sweeps of cloth from the shoulders, clear of the wing roots between them.
	if t >= 8:
		_cope(b, q)
	elif t >= 4:
		Couture.band(b, Vector3(0, 0.06, -0.118), Basis(Vector3.UP, PI), 0.2, 0.09, [accent.darkened(0.2), accent], metal, metal, 0.02)


static func _cope(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	var long := 0.24 + 0.017 * mini(t - 8, 9)
	var wide := 0.18 + 0.008 * mini(t - 8, 9)
	var mid := Vector3(0, 0, -0.012)
	for s: float in [-1.0, 1.0]:
		var from := 100.0 if s > 0.0 else 200.0
		var to := 160.0 if s > 0.0 else 260.0
		# The lining shows as a second, longer cloth from the middle stars on.
		if t >= 11:
			Couture.loft(b, mid, Basis.IDENTITY, [Vector3(0.05, 0.12, 0.104), Vector3(-0.08, 0.15, 0.14), Vector3(-long * 0.65, wide, wide * 1.02), Vector3(-long - 0.035, wide + 0.035, wide * 1.24)], [accent.darkened(0.35), accent, accent.lightened(0.12)], metal, from - 3.0, to + 5.0, 2, 0.045, 12, "slope" if s < 0.0 else "rise", 0.03, false, 0.1)
		Couture.loft(b, mid, Basis.IDENTITY, [Vector3(0.056, 0.125, 0.11), Vector3(-0.07, 0.156, 0.148), Vector3(-long * 0.6, wide + 0.006, wide * 1.04), Vector3(-long, wide + 0.034, wide * 1.24)], [accent, accent.lightened(0.06)] if t < 11 else [white, white, white.darkened(0.05)], metal, from, to, 2, 0.05, 12, "", 0.0, false, 0.16)
	if t >= 12:
		# A sun of rays embroidered between them, on the alb's back.
		for k in 9:
			Couture.ray(b, Vector3(0, -0.02, -0.122), Basis(Vector3.UP, PI), TAU * k / 9.0, 0.014, 0.03 + 0.008 * (k % 2), 0.014, metal)
		Couture.cross(b, Vector3(0, -0.02, -0.126), Basis(Vector3.UP, PI), 0.022, metal.lightened(0.15), q.gem)


# --- Upper arms: bell sleeves and winged shoulders ----------------------------------

static func _sleeve(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	var arm := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.004, 0.004, -0.02)
	var long := 0.07 + 0.0035 * mini(t, 13)
	if t >= 10:
		# The coloured under-sleeve, showing at the cuff.
		Couture.loft(b, at, arm, [Vector3(-0.03, 0.05, 0.054), Vector3(-long * 0.7, 0.062, 0.064), Vector3(-long - 0.016, 0.078, 0.078)], [accent.darkened(0.2), accent], metal, -180.0, 180.0, 0, 0.0, 14, "", 0.0, false, 0.2)
	Couture.loft(b, at, arm, [Vector3(0.028, 0.026, 0.03), Vector3(0.014, 0.046, 0.05), Vector3(-0.03, 0.056, 0.06), Vector3(-long, 0.07 + 0.001 * t, 0.072 + 0.001 * t)], [white, white, white.darkened(0.06)], metal if t >= 2 else accent, -180.0, 180.0, 0, 0.0, 14, "", 0.0, false, 0.24)
	if t < 6:
		return
	# The shoulder: a gilded lame over the sleeve, one more with each step, then wings.
	var tilt := Basis(Vector3.BACK, -side * 0.35)
	var lames := 1 if t < 11 else 2
	for k in lames:
		var r := 0.074 + 0.0015 * (t - 6) + 0.011 * k
		var cloth := accent if k == 0 else white
		Tailor.plate(b, Vector3(side * 0.014, -0.004 - 0.02 * k, -0.018), tilt * Basis(Vector3.UP, side * PI * 0.5), Vector3(r, r * 0.92, r * 1.02), 105.0, 88.0, 8.0 - 12.0 * k, [cloth.lightened(0.1), cloth.darkened(0.08)], metal, 12.0, 0.0, 0.2, 0.1, false, 10, 4)
	var top := Vector3(side * 0.03, 0.07 + 0.001 * t, -0.018)
	Couture.cross(b, Vector3(side * 0.058, 0.04, 0.05), Basis(Vector3.UP, side * 0.7), 0.016 + 0.0006 * t, metal.lightened(0.1), null, 1.2)
	if t >= 12:
		# Small seraph wings, more feathers as they climb.
		var n := 3 if t < 15 else (4 if t < 17 else 5)
		var long2 := 0.1 + 0.011 * (t - 12)
		var face := Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
		Couture.wing(b, top + Vector3(side * 0.006, -0.02, -0.02), face * Basis(Vector3.RIGHT, -0.12 * side), long2, n, [white, white.darkened(0.04)] if t != 18 else [accent, white], metal, 66.0, 4.0, 0.34)
	if t >= 13:
		Tailor.jewel(b, Vector3(side * 0.062, 0.042, 0.056), Basis(Vector3.UP, side * 0.7), Vector3(0.022, 0.026, 0.01), q.gem, metal)


# --- Hips: cincture, alb, cassock, stole ends ----------------------------------------

static func _robe(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	var mid := Vector3(0, 0, -0.018)
	var long := minf(0.17 + 0.011 * t, 0.3)
	# The cassock under it, in the tier's colour, longer than the alb.
	if t >= 4:
		Couture.loft(b, mid, I, [Vector3(0.08, 0.118, 0.106), Vector3(-0.02, 0.15, 0.138), Vector3(0.075 - long - 0.02, 0.19, 0.18)], [accent.darkened(0.3), accent, accent.lightened(0.06)], metal if t >= 6 else null, 27.0, 333.0, 9, 0.05, 36, "", 0.0, false, 0.12)
	# The alb, folded, open in front for the legs.
	Couture.loft(b, mid, I, [Vector3(0.098, 0.118, 0.108), Vector3(0.05, 0.138, 0.126), Vector3(-0.04, 0.166, 0.154), Vector3(0.098 - long, 0.2, 0.19)], [white, white, white.darkened(0.05)], metal if t >= 2 else accent, 20.0, 340.0, 9, 0.055, 36, "back", 0.02 if t >= 8 else 0.0, false, 0.16)
	if t >= 11:
		# The tunicle: a short upper skirt with a pointed gold hem.
		var tint: Color = accent if t >= 13 else white
		Couture.loft(b, mid, I, [Vector3(0.1, 0.122, 0.112), Vector3(0.04, 0.152, 0.14), Vector3(-0.03, 0.184, 0.172)], [tint.darkened(0.08), tint], metal, 30.0, 330.0, 10, 0.03, 40, "points", 0.05, false, 0.3)
	# The scapular in front, between the legs.
	var front: Color = white if t < 4 else accent
	Couture.band(b, Vector3(0, 0.085, 0.108), I, long * 0.86, 0.07 + 0.001 * t, [front.darkened(0.1), front], metal if t >= 2 else accent, metal, 0.07, "straight" if t < 13 else "point", t >= 4)
	# The stole's ends beside it.
	if t >= 2:
		var stole: Color = accent if t < 4 else white
		for s: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, s * 0.5)
			Couture.band(b, turn * Vector3(0, 0.085, 0.122) + Vector3(0, 0, -0.012), turn, 0.13 + 0.008 * t, 0.04 + 0.0008 * t, [stole.darkened(0.06), stole], metal, accent if t >= 4 else null, 0.055, "straight", t >= 6)
	# The cincture: a rope, then a jewelled girdle.
	if t < 4:
		for k in 2:
			StarGearArt._ring_at(b, Vector3(0, 0.094 - 0.014 * k, -0.016), 0.128, 0.03, metal.lightened(0.1), Vector3.ZERO)
		for k in 2:
			StarGearArt._line(b, [Vector3(0.05, 0.09, 0.106), Vector3(0.056 + 0.016 * k, 0.02, 0.122), Vector3(0.054 + 0.02 * k, -0.03 - 0.02 * k, 0.13)], 0.005, metal.lightened(0.1))
			Couture.ball(b, Vector3(0.054 + 0.02 * k, -0.036 - 0.02 * k, 0.13), 0.01, metal, false, 6)
	else:
		Couture.loft(b, mid, I, [Vector3(0.112, 0.121, 0.111), Vector3(0.092, 0.13, 0.12), Vector3(0.07, 0.13, 0.12)], [accent.darkened(0.3)], null, -180.0, 180.0, 0, 0.0, 20)
		for y in [0.112, 0.07]:
			Couture.loft(b, mid, I, [Vector3(y + 0.006, 0.126, 0.116), Vector3(y, 0.134, 0.124), Vector3(y - 0.006, 0.126, 0.116)], [metal.lightened(0.2), metal, metal.darkened(0.15)], null, -180.0, 180.0, 0, 0.0, 20)
		Tailor.jewel(b, Vector3(0, 0.091, 0.114), I, Vector3(0.042 + 0.001 * t, 0.042 + 0.001 * t, 0.016), q.gem, metal)
		if t >= 12:
			for s: float in [-1.0, 1.0]:
				for k in 2:
					var a := s * (0.48 + 0.42 * k)
					Tailor.jewel(b, Vector3(sin(a) * 0.134, 0.091, cos(a) * 0.123 - 0.016), Basis(Vector3.UP, a), Vector3(0.02, 0.026, 0.01), q.gem, metal, "drop")
	if t >= 15:
		# Panes of glass set in gold hang over the tunicle.
		for deg in [62.0, 100.0, 138.0, 222.0, 260.0, 298.0]:
			var a := deg_to_rad(deg)
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.32)
			var glass: Color = (q.glass as Array)[int(deg) % (q.glass as Array).size()]
			var root := Vector3(sin(a) * 0.15, 0.052, cos(a) * 0.138 - 0.018)
			var down := turn * Basis(Vector3.BACK, PI)
			Couture.leaf(b, root, down, 0.105, 0.052, [metal, metal.lightened(0.15)], "leaf", 0.0, 0.1, 4)
			Couture.leaf(b, root + turn * Vector3(0, -0.014, 0.004), down, 0.078, 0.032, [glass.lightened(0.4), glass], "leaf", 0.0, 0.14, 4, true)


# --- Head: band, circlet, mitre crown and the rose window -----------------------------

static func _crown(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := Vector3(0, 0.2, 0.004)
	if t < 2:
		# A novice's linen band with a small wooden cross.
		Couture.loft(b, at, tilt, [Vector3(0.018, 0.186, 0.176), Vector3(0.0, 0.193, 0.183), Vector3(-0.018, 0.186, 0.176)], [white, white.darkened(0.08)], null, -180.0, 180.0, 0, 0.0, 24)
		Couture.cross(b, at + Vector3(0, 0.028, 0.186), tilt, 0.02 + 0.004 * t, metal, null, 1.3)
		return
	var tall := 0.012 + 0.0006 * t
	Couture.loft(b, at, tilt, [Vector3(tall, 0.19, 0.18), Vector3(0.0, 0.198, 0.188), Vector3(-tall, 0.19, 0.18)], [metal.lightened(0.25), metal, metal.darkened(0.15)], null, -180.0, 180.0, 0, 0.0, 26)
	# The lappets behind the ears.
	if t >= 3:
		for s: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, PI + s * -0.95)
			Couture.band(b, at + Vector3(s * 0.158, 0.0, -0.118), turn * Basis(Vector3.BACK, s * 0.05), 0.15 + 0.008 * t, 0.036 + 0.0006 * t, [accent.darkened(0.1), accent], metal, metal if t >= 6 else null, 0.045)
	if t < 4:
		Couture.cross(b, at + Vector3(0, 0.03, 0.192), tilt, 0.026 + 0.002 * t, metal.lightened(0.1), q.gem, 1.3)
		return
	if t == 18:
		_brahma(b, q, at, tilt)
		return
	# The mitre: pointed arches of white and gold standing round the brow, the hair free
	# between and above them; a second crown rises inside the ★500's.
	var high := 0.115 + 0.0085 * (t - 4)
	var arches := 1 if t < 7 else (3 if t < 13 else 5)
	for k in arches:
		var j := k - (arches - 1) / 2
		var a := j * 0.66
		var h := high * (1.0 - 0.34 * absf(j) + (0.05 * j * j if arches == 5 else 0.0))
		var w := (0.12 + 0.0028 * (t - 4)) * (1.0 - 0.17 * absf(j))
		_arch(b, at + tilt * Vector3(sin(a) * 0.194, tall * 0.6, cos(a) * 0.184), tilt * Basis(Vector3.UP, a), w, h, q, j == 0)
	if t == 17:
		Couture.crown(b, Vector3(0, 0.315, -0.03), tilt, Vector2(0.115, 0.11), 0.026, 9, 0.105, metal, q.glass[0], "leaf", -180.0, 180.0, 0.01)
		Couture.ball(b, Vector3(0, 0.42, -0.045), 0.035, q.gem, true, 10)
		Couture.cross(b, Vector3(0, 0.485, -0.05), tilt, 0.034, metal.lightened(0.15), null, 1.2)
	if t >= 5:
		_halo(b, q)
	if t >= 13:
		# Dove wings at the temples.
		for s: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, 0.75) if s > 0.0 else Basis(Vector3.UP, PI - 0.75)
			Couture.wing(b, Vector3(s * 0.18, 0.185, 0.05), out, (0.14 if t != 16 else 0.23) + 0.006 * (t - 13), 4 if t < 16 else 5, [white, white.darkened(0.03)], metal, 66.0, -4.0)


## One arch of the mitre: a gold rim, a white field, a pane of coloured glass; the great
## one in front bears the cross.
static func _arch(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, q: Dictionary, great: bool) -> void:
	var metal: Color = q.metal
	var white: Color = q.white
	Couture.leaf(b, at, basis, h, w, [metal.darkened(0.12), metal, metal.lightened(0.18)], "point", 0.012, 0.1, 5)
	Couture.leaf(b, at + basis * Vector3(0, h * 0.02, 0.004), basis, h * 0.86, w * 0.78, [white.darkened(0.08), white], "point", 0.012, 0.12, 5)
	if great:
		Couture.leaf(b, at + basis * Vector3(0, h * 0.02, 0.008), basis, h * 0.8, w * 0.3, [(q.accent as Color).lightened(0.1), q.accent], "straight", 0.011, 0.24, 3)
		Couture.cross(b, at + basis * Vector3(0, h * 0.45, 0.029 + w * 0.04), basis * Basis(Vector3.RIGHT, 0.08), w * 0.23, metal.lightened(0.16), q.gem, 1.4)
	else:
		Couture.leaf(b, at + basis * Vector3(0, h * 0.12, 0.008), basis, h * 0.56, w * 0.36, [q.glass[0], q.glass[1]], "leaf", 0.008, 0.16, 4, true)


## Behind the head: a thin gold halo, an arc of glass, a rose window, and beyond.
static func _halo(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var glass: Array = q.glass
	var c := Vector3(0, 0.2, -0.205)
	var I := Basis(Vector3.RIGHT, -0.06)
	match t:
		5, 6:
			Couture.hoop(b, c, I, 0.225, 0.007, 0.006, metal)
		7, 8:
			Couture.hoop(b, c, I, 0.235, 0.009, 0.007, metal)
			for k in 8:
				Couture.ray(b, c, I, TAU * k / 8.0, 0.245, 0.04, 0.02, metal.lightened(0.1))
		9:
			Couture.window(b, c, I, 0.212, 0.25, 8, glass, metal, -112.0, 112.0)
			for k in 9:
				Couture.ray(b, c, I, deg_to_rad(-112.0 + 28.0 * k), 0.256, 0.06 if k % 2 == 0 else 0.036, 0.024, metal.lightened(0.08))
		10:
			Couture.window(b, c, I, 0.21, 0.265, 12, glass, metal)
			for k in 11:
				Couture.ray(b, c, I, TAU * (k + 1) / 12.0, 0.27, 0.05, 0.026, metal.lightened(0.08))
			Couture.cross(b, c + Vector3(0, 0.305, 0), I, 0.034, metal, q.gem)
		11:
			Couture.window(b, c, I, 0.21, 0.268, 12, glass, metal, 0.0, 360.0, 0.034)
			Couture.cross(b, c + Vector3(0, 0.33, 0), I, 0.03, metal, q.gem)
		12:
			Couture.window(b, c, I, 0.205, 0.262, 12, glass, metal)
			Couture.window(b, c, I, 0.27, 0.306, 12, [glass[1], glass[0]], metal, 15.0, 375.0, 0.04)
			Couture.cross(b, c + Vector3(0, 0.372, 0), I, 0.034, metal, q.gem)
		13, 14:
			Couture.window(b, c, I, 0.205, 0.268, 14, glass, metal)
			Couture.window(b, c, I, 0.276, 0.31, 14, [glass[1], glass[0]], metal, 0.0, 360.0, 0.04)
			for k in 14:
				Couture.ray(b, c, I, TAU * k / 14.0, 0.31, 0.085 if k % 2 == 0 else 0.055, 0.026, metal.lightened(0.06))
			Couture.cross(b, c + Vector3(0, 0.42, 0), I, 0.036, metal, q.gem)
		15:
			Couture.window(b, c, I, 0.21, 0.29, 16, glass, metal, 0.0, 360.0)
			for k in 24:
				var great := k % 2 == 0
				Couture.ray(b, c, I, TAU * k / 24.0, 0.296, 0.135 if great else 0.08, 0.034 if great else 0.024, metal.lightened(0.06) if great else Color("ffe9a0"), not great)
		16:
			Couture.window(b, c, I, 0.2, 0.255, 12, glass, metal)
			Couture.window(b, c, I, 0.265, 0.335, 18, glass, metal, 0.0, 360.0, 0.05)
			for k in 18:
				Couture.ray(b, c, I, TAU * k / 18.0, 0.338, 0.075, 0.022, metal.lightened(0.1))
		_:
			Couture.window(b, c, I, 0.2, 0.255, 12, glass, metal)
			Couture.window(b, c, I, 0.265, 0.33, 16, [glass[1], glass[0], glass[3], glass[2]], metal, 0.0, 360.0, 0.05)
			for k in 16:
				Couture.ray(b, c, I, TAU * k / 16.0, 0.335, 0.13 if k % 2 == 0 else 0.08, 0.034, metal.lightened(0.1) if k % 2 == 0 else Color("fff0b0"), k % 2 == 1)
			Couture.hoop(b, c, I, 0.43, 0.006, 0.006, Color("fff0b0"), 0.0, 360.0, 32, 1.0, true)
			Couture.cross(b, c + Vector3(0, 0.48, 0.004), I, 0.045, metal, q.gem)


## Brahma: a crown of flame leaves in three tiers under a spire, golden ear flames, and
## the wheel of rays.
static func _brahma(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis) -> void:
	var metal: Color = q.metal
	var accent: Color = q.accent
	var white: Color = q.white
	Couture.crown(b, at + tilt * Vector3(0, 0.014, 0), tilt, Vector2(0.196, 0.186), 0.03, 11, 0.13, metal, accent, "leaf", -150.0, 150.0, 0.012)
	Tailor.jewel(b, at + tilt * Vector3(0, 0.07, 0.206), tilt, Vector3(0.05, 0.075, 0.022), Color("fff6c0"), metal, "drop")
	# The tiers standing on the hair.
	var y := 0.3
	for k in 4:
		var r := 0.12 - 0.027 * k
		Tailor.turn(b, Vector3(0, y, -0.02), tilt, [Vector2(r * 0.72, 0.04), Vector2(r * 1.05, 0.012), Vector2(r, -0.006)], [accent, accent.lightened(0.15), metal], 14)
		if k < 3:
			Couture.crown(b, Vector3(0, y + 0.002, -0.02), tilt, Vector2(r, r), 0.012, 8, 0.05 - 0.007 * k, metal, white, "leaf", -180.0, 180.0, 0.006)
		y += 0.044
	Tailor.turn(b, Vector3(0, y - 0.004, -0.024), tilt, [Vector2(0.0008, 0.15), Vector2(0.007, 0.09), Vector2(0.016, 0.05), Vector2(0.01, 0.035), Vector2(0.028, 0.0)], [Color("fff6c0"), metal.lightened(0.3), metal], 10)
	for s: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, s * 0.75)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.196, 0.1, 0.045), 0.23, 0.1, -s * 0.36, metal, s, false, 0.012, face)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.2, 0.115, 0.054), 0.15, 0.06, -s * 0.36, accent.lightened(0.15), s, false, 0.012, face)
		Couture.tassel(b, Vector3(s * 0.2, 0.09, 0.05), Basis.IDENTITY, 0.08, white, metal)
	# The wheel.
	var c := Vector3(0, 0.22, -0.21)
	var I := Basis(Vector3.RIGHT, -0.06)
	Couture.window(b, c, I, 0.205, 0.262, 16, q.glass, metal)
	Couture.window(b, c, I, 0.272, 0.335, 16, [Color("fff6c8"), Color("ffc83a")], metal, 11.25, 371.25, 0.05)
	for k in 32:
		var great := k % 4 == 0
		var mid := k % 2 == 0
		Couture.ray(b, c, I, TAU * k / 32.0, 0.34, 0.2 if great else (0.13 if mid else 0.08), 0.044 if great else 0.03, metal.lightened(0.2) if mid else Color("fff0a0"), not mid)


# --- Boots, ring, amulet ---------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.008)
	var wide := 0.062 + 0.0008 * t
	Couture.loft(b, mid, I, [Vector3(0.0, 0.056, 0.062), Vector3(-0.03, 0.058, 0.064), Vector3(-0.062, 0.052, 0.058)], [accent, accent.darkened(0.12)], null, -180.0, 180.0, 0, 0.0, 10)
	Couture.loft(b, mid, I, [Vector3(0.02 + 0.0012 * t, wide + 0.008, wide + 0.013), Vector3(0.002, wide, wide + 0.005), Vector3(-0.02, wide - 0.002, wide + 0.003)], [white, white.darkened(0.06)], null, -180.0, 180.0, 0, 0.0, 12)
	Couture.bangle(b, mid + Vector3(0, -0.02, 0), I, Vector2(wide + 0.002, wide + 0.007), 0.006, metal, 12)
	if t >= 6:
		# The greave: a pointed shin plate with the cross on it.
		Tailor.plate(b, Vector3(0, -0.02, -0.004), I, Vector3(0.062, 0.095, 0.074), 62.0, 38.0, -52.0, [white, white.darkened(0.08)], metal, 18.0, 0.0, 0.14, 0.0, false, 6, 3)
		Couture.cross(b, Vector3(0, -0.004, 0.076), I, 0.017 + 0.0006 * t, metal.lightened(0.1), null, 1.3)
	else:
		Couture.cross(b, Vector3(0, -0.004, 0.066 + 0.0008 * t), I, 0.014, metal.lightened(0.1))
	if t >= 12:
		for s: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, 0.5) if s > 0.0 else Basis(Vector3.UP, PI - 0.5)
			Couture.wing(b, Vector3(s * 0.058, 0.0, -0.03), out, 0.066 + 0.005 * (t - 12), 3, [white, white.darkened(0.04)], metal, 74.0, 20.0)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	Couture.bangle(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.024, 0.024), 0.006, q.metal, 12)
	var at := Vector3(0, 0, 0.028)
	for k in (0 if t < 6 else (6 if t < 12 else 8)):
		Couture.ray(b, at - Vector3(0, 0, 0.002), Basis.IDENTITY, TAU * (k + 0.5) / (6.0 if t < 12 else 8.0), 0.004, 0.018 + 0.0006 * t, 0.012, q.glass[k % 2], true)
	Couture.cross(b, at, Basis.IDENTITY, 0.015 + 0.0005 * t, (q.metal as Color).lightened(0.12), q.gem if t >= 4 else null, 1.2)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	StarGearArt._line(b, [Vector3(-0.07, 0.092, 0.06), Vector3(-0.045, 0.025, 0.118), Vector3(0, -0.012, 0.128), Vector3(0.045, 0.025, 0.118), Vector3(0.07, 0.092, 0.06)], 0.0038, metal)
	var at := Vector3(0, -0.026, 0.134)
	var r := 0.026 + 0.0008 * t
	if t >= 6:
		Couture.hoop(b, at, Basis.IDENTITY, r, 0.0035, 0.004, metal, 0.0, 360.0, 14)
		for k in 8:
			Couture.ray(b, at, Basis.IDENTITY, TAU * (k + 0.5) / 8.0, 0.003, r * 0.9, r * 0.5, q.glass[k % 2], true)
	if t >= 12:
		for k in 8:
			Couture.ray(b, at, Basis.IDENTITY, TAU * k / 8.0, r + 0.003, 0.014, 0.01, metal.lightened(0.1))
	Couture.cross(b, at + Vector3(0, 0, 0.004), Basis.IDENTITY, r * 0.72, metal.lightened(0.14), q.gem, 1.25)
