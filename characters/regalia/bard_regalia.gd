extends RefCounted
## The bard's wardrobe: a minstrel of the road in cap and capelet; a player of the court
## in doublet, ruff and plumed beret; then the star of the royal stage: a cutaway tailcoat
## with swallow tails, a half cape swung from one shoulder, puffed sleeves and epaulettes,
## a cavalier's hat under ever greater plumes, an arch of music behind the head; last of
## all the Gandharva of heaven, in a flame crown on a wheel of song.

const CREAM := Color("f8efe0")
const GOLD := Color("f0bc4a")


static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


## coat, lining (the cape's inside, the peplum), cream, metal, gem, plume colours.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var out := {"t": t, "cream": CREAM, "metal": GOLD, "gem": p.get("gem", Color("8afff0")), "coat": p.cloth, "lining": Color("d83a86"), "plume": [Color("ffd0e4"), Color("f06aa8")], "glow": p.get("glow", Color("fff0b8"))}
	if t < 10:
		out.coat = [Color("4f7a4a"), Color("7a5a34"), Color("5a7a9a"), Color("2f7a55"), Color("b8352a"), Color("5b3fa8"), Color("2e3a9f"), Color("a8306a"), Color("8f2a26"), Color("f6ecd6")][t]
		out.lining = [Color("c9803a"), Color("4a7a5a"), Color("d8a24a"), Color("e8b84a"), Color("f0c05a"), Color("f0a0c8"), Color("e0b050"), Color("3ac0b8"), Color("f0b050"), Color("c22a6a")][t]
		out.metal = [Color("a8743c"), Color("c08a4a"), Color("d0d6e0"), Color("e0b868"), GOLD][mini(t, 4)]
		out.cream = [Color("e6d6b4"), Color("eadcc0"), Color("f2e8d4"), CREAM][mini(t, 3)]
		out.plume = [(out.lining as Color).lightened(0.25), out.lining]
		if t == 9:
			out.plume = [Color("ffe0ee"), Color("e0488a")]
			out.gem = Color("7affea")
	elif t < 14:
		out.coat = [Color("1f8260"), Color("2a56b8"), Color("c82a5a"), Color("4c2486")][t - 10]
		out.lining = [Color("f0c860"), Color("bfe4ff"), Color("ffc26a"), Color("e84aa0")][t - 10]
		out.metal = [GOLD, Color("c4def4"), Color("f4c862"), Color("f0b850")][t - 10]
		out.plume = [[Color("fff0c0"), Color("5ac890")], [Color("f4fcff"), Color("6ab8ff")], [Color("fff0d8"), Color("ff6a90")], [Color("ffd0f0"), Color("a04ae0")]][t - 10]
	elif t == 14:
		out.coat = Color("8a2058")
		out.lining = Color("7fe8ff")
		out.metal = Color("f0c870")
	elif t == 15:
		# Aurora: magenta silk lined with the northern lights.
		out.coat = Color("c02a84")
		out.lining = Color("5af0d8")
		out.metal = Color("ffd074")
		out.plume = [Color("d0fff4"), Color("4ae0d0")]
	elif t == 16:
		out.coat = Color("8a6ae0")
		out.lining = Color("9ae4ff")
		out.metal = Color("fbe0a0")
		out.plume = [Color("ffffff"), Color("a8d8ff")]
	elif t == 17:
		out.coat = Color("fdf4e6")
		out.lining = Color("ff7ab8")
		out.metal = Color("f6c04a")
		out.gem = Color("4ae8b4")
		out.plume = [Color("ffffff"), Color("ffb0d4")]
	else:
		out.coat = Color("ff86cc")
		out.lining = Color("fff2f8")
		out.metal = Color("ffc02e")
		out.gem = Color("aaf4ff")
		out.plume = [Color("ffffff"), Color("ff9fdc")]
	out["tints"] = [out.gem, Color("ffd0ea"), Color("fff0a0")]
	return out


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _sleeve(b, q, side)
		"belt": _coat(b, q)
		"helm": _hat(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- Chest: coat, shirt front, ruff, collar, half cape ------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var coat: Color = q.coat
	var cream: Color = q.cream
	var metal: Color = q.metal
	var mid := Vector3(0, 0, -0.008)
	# The shirt, then the coat over it, open down the front.
	Couture.loft(b, mid, I, [Vector3(0.082, 0.07, 0.07), Vector3(0.05, 0.1, 0.097), Vector3(-0.05, 0.106, 0.102), Vector3(-0.12, 0.112, 0.104)], [cream, cream.darkened(0.08)], null, -60.0, 60.0, 0, 0.0, 8)
	var open := 24.0 if t >= 4 else 12.0
	Couture.loft(b, mid, I, [Vector3(0.082, 0.076, 0.074), Vector3(0.05, 0.111, 0.103), Vector3(-0.03, 0.117, 0.11), Vector3(-0.088, 0.114, 0.106), Vector3(-0.125, 0.122, 0.112)], [coat.lightened(0.06), coat, coat.darkened(0.12)], metal if t >= 2 else null, open, 360.0 - open, 0, 0.0, 22, "", 0.0, false, 0.12)
	# Lapels turned back to show the lining.
	if t >= 5:
		for s: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, s * 0.32) * Basis(Vector3.BACK, s * -0.2)
			Tailor.panel(b, Vector3(s * 0.066, 0.074, 0.088), turn, 0.15, 0.052 + 0.0012 * t, [q.lining, (q.lining as Color).darkened(0.12)], metal, "point", 0.0, 0.1, 0.0, 0.0, 0.005, false, 5)
	# Buttons, or a jabot falling in frills.
	if t < 5:
		for k in 3:
			Couture.ball(b, Vector3(0, 0.02 - 0.042 * k, 0.1), 0.0085, metal, false, 6)
	else:
		for k in 3:
			var w := 0.032 + 0.009 * k
			Couture.loft(b, Vector3(0, 0.052 - 0.036 * k, 0.082), Basis(Vector3.RIGHT, -0.1), [Vector3(0.012, w * 0.55, 0.012), Vector3(-0.012, w * 0.85, 0.028), Vector3(-0.046, w * 1.15, 0.036)], [cream.darkened(0.1), cream, Color.WHITE.lerp(cream, 0.5)], null, -100.0, 100.0, 4, 0.13, 16)
		Tailor.jewel(b, Vector3(0, 0.062, 0.112), I, Vector3(0.03 + 0.0007 * t, 0.034 + 0.0007 * t, 0.014), q.gem, metal)
	# The ruff.
	if t >= 3:
		var out := 0.026 + 0.0024 * mini(t, 12)
		Couture.ruffle(b, Vector3(0, 0.094, -0.012), I, Vector2(0.07, 0.07), out, 0.022, cream, null, 11)
		if t >= 9:
			Couture.ruffle(b, Vector3(0, 0.112, -0.014), I, Vector2(0.066, 0.066), out * 0.75, 0.018, Color.WHITE.lerp(cream, 0.6), null, 11)
	else:
		# A minstrel's capelet with a pointed hem.
		Couture.loft(b, mid, I, [Vector3(0.1, 0.056, 0.058), Vector3(0.076, 0.1, 0.092), Vector3(0.036, 0.142, 0.118)], [(q.lining as Color).darkened(0.15), q.lining], metal, -180.0, 180.0, 10, 0.02, 30, "points", 0.045, false, 0.18)
	# The standing collar of the stage, from the first star on.
	if t >= 10:
		Couture.collar(b, Vector3(0, 0.07, -0.014), Vector2(0.09, 0.088), 0.03, 0.1 + 0.007 * (t - 10), 0.046 + 0.005 * (t - 10), 78.0, [q.lining, coat], metal, 14)
	elif t >= 6:
		Couture.collar(b, Vector3(0, 0.07, -0.014), Vector2(0.088, 0.088), 0.02, 0.07, 0.025, 80.0, [coat, coat.darkened(0.1)], metal, 14)
	if t >= 5:
		_cape(b, q)
	elif t >= 2:
		Couture.band(b, Vector3(0, 0.06, -0.122), Basis(Vector3.UP, PI), 0.16, 0.1, [(q.lining as Color).darkened(0.1), q.lining], metal, null, 0.02, "point")
	if t >= 14:
		Couture.note(b, Vector3(0, -0.035, -0.125), Basis(Vector3.UP, PI), 0.075, metal, true)


## The half cape, thrown over the left shoulder; the great tiers wear a second, shorter
## one on the right.
static func _cape(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var lining: Color = q.lining
	var coat: Color = q.coat
	var over: Color = lining if t < 13 else (coat.darkened(0.12) if t != 17 else lining)
	var mid := Vector3(0, 0, -0.012)
	var long := 0.17 + 0.017 * (mini(t, 14) - 5)
	var wide := 0.165 + 0.0055 * (mini(t, 14) - 5)
	if t >= 11:
		Couture.loft(b, mid, Basis.IDENTITY, [Vector3(0.05, 0.13, 0.106), Vector3(-0.08, 0.158, 0.146), Vector3(-long - 0.03, wide + 0.035, wide * 1.3)], [coat.darkened(0.2) if over == lining else lining.darkened(0.1), coat if over == lining else lining], metal, 60.0, 166.0, 3, 0.06, 15, "slope", 0.05, false, 0.09)
	Couture.loft(b, mid, Basis.IDENTITY, [Vector3(0.078, 0.092, 0.09), Vector3(0.048, 0.15, 0.116), Vector3(-0.07, 0.166, 0.15), Vector3(-long, wide + 0.03, wide * 1.26)], [over.lightened(0.08), over, over.darkened(0.12)], metal, 52.0, 158.0, 3, 0.07, 18, "slope", 0.045, false, 0.14)
	if t >= 13:
		Couture.loft(b, mid, Basis.IDENTITY, [Vector3(0.078, 0.092, 0.09), Vector3(0.048, 0.15, 0.116), Vector3(-0.07, 0.166, 0.15), Vector3(-long * 0.82, wide + 0.02, wide * 1.2)], [over.lightened(0.08), over, over.darkened(0.12)], metal, 202.0, 300.0, 3, 0.07, 18, "rise", 0.045, false, 0.14)
	# Its cord across the breast.
	StarGearArt._line(b, [Vector3(0.105, 0.062, 0.076), Vector3(0.05, 0.02, 0.118), Vector3(-0.05, 0.024, 0.118), Vector3(-0.1, 0.066, 0.074)], 0.0045, metal)
	if t >= 12:
		# A line of light notes on the great cape.
		for k in 3:
			var a := deg_to_rad(84.0 + 27.0 * k)
			var r := 0.19 + 0.012 * k
			Couture.note(b, Vector3(sin(a) * r, -0.12 - 0.035 * k, cos(a) * r * 1.02 - 0.012), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.15), 0.055, metal.lightened(0.15), k == 1)


# --- Upper arms: puffed sleeves, epaulettes, feathers ---------------------------------

static func _sleeve(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var coat: Color = q.coat
	var metal: Color = q.metal
	var cream: Color = q.cream
	var arm := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.006, 0.006, -0.02)
	var puff := 0.062 + 0.0014 * mini(t, 14)
	var long := 0.066 + 0.0016 * mini(t, 14)
	# The slashed puff: cream showing between the folds of the coat's cloth.
	if t >= 4:
		Couture.loft(b, at, arm, [Vector3(0.03, 0.03, 0.033), Vector3(0.004, puff * 0.96, puff), Vector3(-long * 0.6, puff * 0.98, puff * 1.02), Vector3(-long, 0.05, 0.053)], [q.lining if t >= 10 else cream], null, -180.0, 180.0, 0, 0.0, 12)
	Couture.loft(b, at, arm, [Vector3(0.036, 0.026, 0.03), Vector3(0.014, puff * 0.86, puff * 0.9), Vector3(-long * 0.35, puff * 1.02, puff * 1.06), Vector3(-long * 0.75, puff * 0.92, puff * 0.96), Vector3(-long, 0.05, 0.053)], [coat.lightened(0.1), coat, coat.darkened(0.1)], null, -180.0, 180.0, 7, 0.11 if t >= 4 else 0.04, 28)
	Couture.bangle(b, at + arm * Vector3(0, -long - 0.004, 0), arm, Vector2(0.05, 0.053), 0.008, metal, 12)
	if t >= 3:
		Couture.ruffle(b, at + arm * Vector3(0, -long - 0.008, 0), arm, Vector2(0.046, 0.049), 0.016 + 0.0008 * t, 0.026, cream, null, 7)
	if t < 6:
		return
	# The epaulette: a gold plate with a deep fringe.
	var tilt := Basis(Vector3.BACK, -side * 0.42)
	var top := Vector3(side * 0.012, 0.018, -0.018)
	var r := 0.062 + 0.0016 * t
	Tailor.turn(b, top + tilt * Vector3(0, 0.032, 0), tilt, [Vector2(0.001, 0.026 + 0.0006 * t), Vector2(r * 0.6, 0.02), Vector2(r, 0.0), Vector2(r * 0.96, -0.012)], [coat.lightened(0.12) if t >= 10 else metal.lightened(0.2), metal, metal.darkened(0.12)], 14)
	Couture.loft(b, top + tilt * Vector3(0, 0.022, 0), tilt, [Vector3(0.0, r * 0.94, r * 0.94), Vector3(-0.034 - 0.001 * t, r * 1.1, r * 1.1)], [metal.darkened(0.08), metal.lightened(0.15)], null, -180.0, 180.0, 12, 0.05, 24, "points", 0.014)
	Tailor.jewel(b, top + tilt * Vector3(side * r * 0.72, 0.046, r * 0.5), tilt * Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, -0.5), Vector3(0.024, 0.026, 0.012), q.gem, metal, "star" if t >= 12 else "oval")
	if t >= 12:
		# Plumes sprung from the shoulder.
		var out := Basis.IDENTITY if side > 0.0 else Basis(Vector3.UP, PI)
		Couture.wing(b, top + Vector3(side * 0.02, 0.05, -0.035), out, 0.12 + 0.01 * (t - 12), 3 if t < 15 else 4, [q.plume[0], q.plume[1]], metal, 72.0, 14.0, 0.34)


# --- Hips: sash, cutaway tails, peplum ------------------------------------------------

static func _coat(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var coat: Color = q.coat
	var lining: Color = q.lining
	var metal: Color = q.metal
	var cream: Color = q.cream
	var mid := Vector3(0, 0, -0.018)
	var tail := 0.02 + 0.021 * mini(t, 12)
	# The frilled petticoat (cream), then the lining's peplum, then the coat's skirt cut away
	# to the tails.
	if t >= 11:
		Couture.loft(b, mid, I, [Vector3(0.07, 0.12, 0.11), Vector3(-0.02, 0.158, 0.146), Vector3(-0.075, 0.19, 0.178)], [cream.darkened(0.1), cream], metal if t >= 15 else null, 40.0, 320.0, 13, 0.07, 52, "back", 0.09, false, 0.14)
	if t >= 7:
		for s: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, PI + s * 0.34) * Basis(Vector3.RIGHT, -0.12) * Basis(Vector3.BACK, s * -0.05)
			Tailor.panel(b, turn * Vector3(0, 0.085, 0.112) + mid, turn, 0.14 + tail * 0.72, 0.11, [lining.darkened(0.2), lining], metal, "point", 0.05, 0.06, 0.0, 0.0, 0.006, false, 6)
	for s: float in [-1.0, 1.0]:
		var from := 34.0 if s > 0.0 else 183.0
		var to := 177.0 if s > 0.0 else 326.0
		Couture.loft(b, mid, I, [Vector3(0.1, 0.124, 0.114), Vector3(0.05, 0.142, 0.13), Vector3(0.0, 0.16, 0.15), Vector3(-0.03, 0.172, 0.162)], [coat, coat, coat.darkened(0.08)], metal if t >= 2 else lining, from, to, 3, 0.05, 20, "slope" if s > 0.0 else "rise", tail, false, 0.18)
	# The waistcoat's points in front.
	var front := lining if t >= 5 else coat.darkened(0.1)
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, s * 0.26)
		Tailor.panel(b, turn * Vector3(0, 0.095, 0.112) + Vector3(0, 0, -0.012), turn, 0.085 + 0.002 * t, 0.062, [front.darkened(0.1), front], metal if t >= 2 else null, "point", 0.018, 0.1, 0.0, 0.0, 0.005, false, 5)
	# The sash and its buckle.
	var sash: Color = lining if t < 5 else coat.darkened(0.35) if t != 17 else lining
	Couture.loft(b, mid, I, [Vector3(0.118, 0.122, 0.112), Vector3(0.093, 0.132, 0.122), Vector3(0.068, 0.128, 0.118)], [sash.lightened(0.08), sash], null, -180.0, 180.0, 0, 0.0, 20)
	if t >= 4:
		Couture.bangle(b, mid + Vector3(0, 0.07, 0), I, Vector2(0.13, 0.12), 0.007, metal, 20)
		Tailor.jewel(b, Vector3(0, 0.094, 0.115), I, Vector3(0.04 + 0.001 * t, 0.036 + 0.001 * t, 0.015), q.gem, metal, "star" if t >= 13 else "square")
	if t < 8:
		# A sash end at the hip.
		Tailor.panel(b, Vector3(-0.085, 0.085, 0.088), Basis(Vector3.UP, -0.7) * Basis(Vector3.BACK, -0.08), 0.13 + 0.006 * t, 0.046, [sash.darkened(0.08), sash], metal, "straight", 0.03, 0.06, 0.0, 0.0, 0.004, false, 4)
	else:
		# Chains with little bells across the hips.
		for s: float in [-1.0, 1.0]:
			var pts: Array[Vector3] = []
			for k in 6:
				var a := s * lerpf(0.35, 1.7, k / 5.0)
				var dip := 0.072 - 0.05 * sin(PI * k / 5.0)
				pts.append(Vector3(sin(a) * 0.158, dip, cos(a) * 0.146 - 0.016))
			StarGearArt._line(b, pts, 0.0042, metal)
			Couture.ball(b, pts[2] - Vector3(0, 0.012, 0), 0.012, metal.lightened(0.1), false, 6)
	if t >= 14:
		# Long tail plumes between the swallow tails.
		for k in 3:
			var s := k - 1.0
			var path := Tailor.curve([Vector3(s * 0.03, 0.06, -0.15), Vector3(s * 0.075, -0.06, -0.2), Vector3(s * 0.11, -0.19, -0.24), Vector3(s * 0.15, -0.255 if k != 1 else -0.29, -0.3)], 3)
			Couture.plume(b, path, 0.075, [q.plume[1], q.plume[0]], Vector3(s * 0.3, 0.3, -1), metal)
			Tailor.jewel(b, path[7] + Vector3(0, 0.0, -0.008), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.35), Vector3(0.03, 0.04, 0.01), q.gem, metal, "drop")


# --- Head: cap, beret, cavalier's hat, the arch of music ---------------------------------

static func _hat(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	if t == 18:
		_gandharva(b, q)
		return
	var coat: Color = q.coat
	var metal: Color = q.metal
	var cloth: Color = coat if t != 9 else q.lining
	var lean := Basis(Vector3.BACK, 0.2) * Basis(Vector3.RIGHT, -0.24)
	var at := Vector3(-0.022, 0.262, -0.03)
	var r := 0.172 + 0.0022 * mini(t, 14)
	if t < 12:
		# The beret: a band on the hair, the crown of it puffed and pulled to the right.
		Tailor.turn(b, at, lean, [Vector2(0.176, 0.02), Vector2(0.184, 0.0), Vector2(0.178, -0.022)], [cloth.darkened(0.3), cloth.darkened(0.2)] if t < 3 else [metal.lightened(0.2), metal, metal.darkened(0.15)], 20)
		var slump := lean * Basis(Vector3.BACK, 0.12)
		var fat := r * (1.0 + 0.012 * t)
		Couture.loft(b, at + lean * Vector3(-0.012, 0, -0.012), slump, [Vector3(0.115 + 0.002 * t, 0.004, 0.004), Vector3(0.108 + 0.002 * t, fat * 0.42, fat * 0.42), Vector3(0.08, fat * 0.86, fat * 0.86), Vector3(0.045, fat * 1.13, fat * 1.13), Vector3(0.012, 0.176, 0.176)], [cloth.lightened(0.14), cloth, cloth, cloth.darkened(0.18)], null, -180.0, 180.0, 9 if t >= 3 else 0, 0.025, 27 if t >= 3 else 18)
		Couture.ball(b, at + slump * Vector3(-0.012, 0.12 + 0.002 * t, -0.012), 0.014, metal, false, 6)
	else:
		# The cavalier's hat: a wide brim swept up on the left, a creased crown.
		var brim := [[], [], []]
		var tint := [[], [], []]
		for j in 25:
			var a := TAU * j / 24.0
			var sweep := pow(maxf(0.0, sin(a - 0.25)), 2.0)
			var front := pow(maxf(0.0, cos(a)), 2.0)
			for e in 3:
				var out := [0.176, 0.25, 0.292][e] as float
				out *= 1.0 - 0.16 * sweep * e * 0.5 - 0.13 * front * e * 0.5
				brim[e].append(at + lean * Vector3(sin(a) * out, 0.004 + (0.022 * e * e + 0.012 * e) * (0.4 + 2.2 * sweep + 0.7 * front) * (0.5 if e == 1 else 0.62), cos(a) * out))
				tint[e].append([cloth.darkened(0.2), cloth, cloth.lightened(0.1)][e])
		Tailor.sheet(b, brim, tint, at - lean.y * 10.0)
		var edge := [[], []]
		var gold := [[], []]
		for j in 25:
			edge[0].append(brim[2][j] + (brim[1][j] - brim[2][j]) * 0.14 + lean.y * 0.004)
			edge[1].append(brim[2][j] + (brim[2][j] - brim[1][j]) * 0.05 + lean.y * 0.002)
			for e in 2:
				gold[e].append(metal.lightened(0.1))
		Tailor.sheet(b, edge, gold, at - lean.y * 10.0)
		Couture.loft(b, at, lean, [Vector3(0.12, 0.004, 0.004), Vector3(0.128, 0.09, 0.085), Vector3(0.105, 0.14, 0.135), Vector3(0.05, 0.166, 0.162), Vector3(0.0, 0.18, 0.178)], [cloth.lightened(0.1), cloth, cloth.darkened(0.12)], null, -180.0, 180.0, 0, 0.0, 18)
		Tailor.turn(b, at + lean * Vector3(0, 0.026, 0), lean, [Vector2(0.176, 0.02), Vector2(0.185, 0.0), Vector2(0.184, -0.022)], [metal.lightened(0.2), metal, metal.darkened(0.15)] if t < 15 else [q.lining, q.lining, metal], 20)
	_plumes(b, q, at, lean)
	if t >= 13:
		var c := Vector3(0, 0.2, -0.215)
		var arc := 118.0 if t < 15 else 180.0
		Couture.stave(b, c, Basis.IDENTITY, 0.27, 0.026, 3 if t < 15 else 4, 5 if t < 15 else (8 if t < 17 else 10), metal.lightened(0.25), q.tints, -arc, arc, 0.085 + 0.005 * (t - 13))
	if t == 15 or t == 16:
		# The northern lights standing over the arch.
		Couture.curtain(b, Vector3(0, 0.2, -0.218), Basis.IDENTITY, 0.362, 0.2 if t == 15 else 0.24, 7 if t == 15 else 9, [Color("b46aff"), q.lining, Color("6affa8"), q.lining, Color("ff8ad8")] if t == 15 else [Color("ffa8d8"), Color("fff0a8"), Color("a8ffd8"), Color("8ad8ff"), Color("c0a0ff")], Color.WHITE, -125.0, 125.0)
	if t == 17:
		# Gold laurels round the hat; rays beyond the music.
		for s: float in [-1.0, 1.0]:
			for k in 6:
				var a := s * (0.35 + 0.42 * k)
				Couture.leaf(b, at + lean * Vector3(sin(a) * 0.19, 0.03, cos(a) * 0.19), lean * Basis(Vector3.UP, a) * Basis(Vector3.BACK, -s * 0.9), 0.085, 0.045, [metal, metal.lightened(0.3)], "leaf", 0.012, 0.14, 3)
		var c := Vector3(0, 0.2, -0.22)
		Couture.hoop(b, c, Basis.IDENTITY, 0.375, 0.011, 0.01, metal, 0.0, 360.0, 26)
		for k in 20:
			Couture.ray(b, c, Basis.IDENTITY, TAU * k / 20.0, 0.385, 0.17 if k % 2 == 0 else 0.1, 0.05, metal.lightened(0.12) if k % 2 == 0 else Color("ffb0d8"), k % 2 == 1)


## The plumes, pinned over the left ear with a jewel and swept back over the hat.
static func _plumes(b: Dictionary, q: Dictionary, at: Vector3, lean: Basis) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var root := at + lean * Vector3(0.15, 0.03, 0.108)
	var n := 1 if t < 6 else (2 if t < 11 else 3)
	var grow := 0.62 + 0.042 * mini(t, 15)
	for k in n:
		# Up from the brooch, back over the hat, drooping at the tip.
		var spread := [0.0, 0.55, -0.45][k] as float
		var tall := 0.22 - 0.035 * k
		var path := Tailor.curve([root, root + Vector3(0.035 + 0.03 * spread, tall * 0.62, -0.035) * grow, root + Vector3(0.05 + 0.1 * spread, tall, -0.13) * grow, root + Vector3(0.07 + 0.2 * spread, tall * 0.92, -0.25) * grow, root + Vector3(0.1 + 0.27 * spread, tall * 0.5, -0.34) * grow], 3 if t >= 4 else 2)
		var tone: Color = q.plume[k % 2]
		Couture.plume(b, path, (0.075 + 0.0058 * mini(t, 15)) * (1.0 - 0.08 * k), [tone, tone.lerp(q.plume[1 - k % 2], 0.45)], Vector3(0.62, 0.35, 0.7), metal if t >= 8 else null)
	if t < 3:
		Couture.ball(b, root, 0.014, metal, false, 6)
	else:
		Tailor.jewel(b, root + Vector3(0.008, 0, 0.01), Basis(Vector3.UP, 0.8), Vector3(0.044 + 0.001 * t, 0.044 + 0.001 * t, 0.018), q.gem, metal, "star" if t >= 10 else "oval")
	if t >= 9:
		Couture.note(b, root + Vector3(0.022, -0.06, 0.012), Basis(Vector3.UP, 0.8), 0.07 + 0.0015 * t, metal.lightened(0.15), true)


## The Gandharva: a flame crown with lotus leaves and a spire, long plumes behind the
## ears, and a wheel of song in petals of rose and gold.
static func _gandharva(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var coat: Color = q.coat
	var white := Color("fff6fb")
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := Vector3(0, 0.2, 0.004)
	Couture.loft(b, at, tilt, [Vector3(0.02, 0.19, 0.18), Vector3(0.0, 0.199, 0.189), Vector3(-0.02, 0.19, 0.18)], [metal.lightened(0.25), metal, metal.darkened(0.15)], null, -180.0, 180.0, 0, 0.0, 24)
	Couture.crown(b, at + tilt * Vector3(0, 0.02, 0), tilt, Vector2(0.196, 0.186), 0.012, 11, 0.15, metal, coat, "leaf", -150.0, 150.0, 0.014, false, 1.05)
	Tailor.jewel(b, at + tilt * Vector3(0, 0.05, 0.208), tilt, Vector3(0.05, 0.07, 0.022), q.gem, metal, "drop")
	var y := 0.3
	for k in 3:
		var r := 0.12 - 0.032 * k
		Couture.crown(b, Vector3(0, y, -0.02), tilt, Vector2(r, r), 0.022, 9 - k, 0.075 - 0.008 * k, metal, white if k % 2 == 0 else coat, "leaf", -180.0, 180.0, 0.016, false, 1.1)
		Tailor.turn(b, Vector3(0, y + 0.008, -0.02), tilt, [Vector2(r * 0.5, 0.05), Vector2(r * 0.95, 0.0)], [coat, coat.lightened(0.2)], 12)
		y += 0.05
	Tailor.turn(b, Vector3(0, y - 0.004, -0.03), tilt, [Vector2(0.0008, 0.17), Vector2(0.007, 0.1), Vector2(0.018, 0.055), Vector2(0.01, 0.036), Vector2(0.028, 0.0)], [Color("fff6d0"), metal.lightened(0.3), metal], 10)
	for s: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, s * 0.75)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.196, 0.1, 0.045), 0.22, 0.1, -s * 0.36, metal, s, false, 0.012, face)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.2, 0.115, 0.054), 0.14, 0.06, -s * 0.36, coat.lightened(0.15), s, false, 0.012, face)
		for k in 2:
			var root := Vector3(s * 0.19, 0.2 - 0.03 * k, -0.04)
			var path := Tailor.curve([root, root + Vector3(s * 0.09, 0.13 - 0.05 * k, -0.06), root + Vector3(s * 0.2, 0.17 - 0.1 * k, -0.14), root + Vector3(s * 0.31, 0.08 - 0.13 * k, -0.2)], 3)
			Couture.plume(b, path, 0.105, [q.plume[k], q.plume[1 - k]], Vector3(s * 0.3, 0.3, 1.0), metal)
	var c := Vector3(0, 0.23, -0.22)
	Couture.stave(b, c, Basis.IDENTITY, 0.25, 0.024, 4, 12, metal.lightened(0.2), [Color("aaf4ff"), Color("fff0a0"), Color("ffffff")], 0.0, 360.0, 0.09)
	Couture.hoop(b, c, Basis.IDENTITY, 0.345, 0.012, 0.01, metal, 0.0, 360.0, 26)
	for k in 16:
		var petal := Basis(Vector3.BACK, -TAU * k / 16.0)
		Couture.leaf(b, c + petal * Vector3(0, 0.345, -0.004), petal, 0.19 if k % 2 == 0 else 0.13, 0.138, [metal, metal.lightened(0.2)], "leaf", 0.0, 0.1, 4)
		Couture.leaf(b, c + petal * Vector3(0, 0.36, 0.003), petal, 0.145 if k % 2 == 0 else 0.092, 0.092, [coat.lightened(0.3), coat] if k % 2 == 0 else [white, Color("ffd0ea")], "leaf", 0.0, 0.12, 3, true)
		Couture.leaf(b, c + petal * Vector3(0, 0.36, -0.011), petal * Basis(Vector3.UP, PI), 0.145 if k % 2 == 0 else 0.092, 0.092, [coat.lightened(0.3), coat] if k % 2 == 0 else [white, Color("ffd0ea")], "leaf", 0.0, 0.12, 3, true)


# --- Boots, ring, amulet ------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var metal: Color = q.metal
	var coat: Color = q.coat
	var cuff: Color = q.lining if t >= 4 else coat.darkened(0.15)
	var mid := Vector3(0, 0, -0.008)
	var tall := 0.02 + 0.0016 * t
	var flare := 0.014 + 0.0016 * t
	# The bucket top, turned out over a frill.
	if t >= 4:
		Couture.ruffle(b, mid + Vector3(0, tall + 0.012, 0), I, Vector2(0.056, 0.06), flare + 0.012, 0.018, q.cream, null, 8)
	Couture.loft(b, mid, I, [Vector3(tall, 0.06 + flare, 0.065 + flare), Vector3(tall * 0.3, 0.06 + flare * 0.55, 0.065 + flare * 0.55), Vector3(-0.026, 0.057, 0.062)], [cuff.lightened(0.1), cuff, cuff.darkened(0.12)], null, -180.0, 180.0, 0, 0.0, 14)
	Couture.bangle(b, mid + Vector3(0, tall, 0), I, Vector2(0.06 + flare, 0.065 + flare), 0.006, metal, 14)
	Couture.loft(b, mid, I, [Vector3(-0.02, 0.056, 0.061), Vector3(-0.075, 0.051, 0.057)], [coat, coat.darkened(0.2)], null, -180.0, 180.0, 0, 0.0, 10)
	Couture.bangle(b, mid + Vector3(0, -0.03, 0), I, Vector2(0.059, 0.064), 0.007, metal, 12)
	if t >= 3:
		Tailor.jewel(b, Vector3(0, -0.024, 0.06), I, Vector3(0.026, 0.028, 0.012), q.gem, metal, "star" if t >= 12 else "square")
	if t >= 10:
		# Ribbon loops at the shin, then little plumes at the ankles.
		for s: float in [-1.0, 1.0]:
			Couture.leaf(b, Vector3(0, -0.024, 0.058), Basis(Vector3.BACK, -s * 1.35), 0.045 + 0.001 * t, 0.03, [q.lining, (q.lining as Color).lightened(0.15)], "round", -0.008, 0.2, 3)
	if t >= 12:
		for s: float in [-1.0, 1.0]:
			var out := Basis(Vector3.UP, 0.55) if s > 0.0 else Basis(Vector3.UP, PI - 0.55)
			Couture.wing(b, Vector3(s * 0.058, -0.015, -0.03), out, 0.07 + 0.005 * (t - 12), 3, [q.plume[0], q.plume[1]], metal, 74.0, 20.0)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	Couture.bangle(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.024, 0.024), 0.006, q.metal, 12)
	var at := Vector3(0, 0, 0.026)
	Tailor.jewel(b, at, Basis.IDENTITY, Vector3(0.024 + 0.0008 * t, 0.024 + 0.0008 * t, 0.01), q.gem, q.metal, "star" if t >= 10 else "oval")
	if t >= 5:
		Couture.note(b, at + Vector3(-0.002, -0.01, 0.012), Basis.IDENTITY, 0.024, (q.metal as Color).lightened(0.3), t >= 10)
	if t >= 12:
		for s: float in [-1.0, 1.0]:
			Couture.wing(b, at + Vector3(s * 0.012, 0, -0.004), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), 0.03, 3, [q.plume[0], q.plume[1]], q.metal, 60.0, -10.0)


## A little gold lyre on a chain.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	StarGearArt._line(b, [Vector3(-0.07, 0.092, 0.06), Vector3(-0.045, 0.025, 0.118), Vector3(0, -0.012, 0.13), Vector3(0.045, 0.025, 0.118), Vector3(0.07, 0.092, 0.06)], 0.0038, metal)
	var at := Vector3(0, -0.034, 0.138)
	var s := 0.026 + 0.0007 * t
	for side: float in [-1.0, 1.0]:
		var path := Tailor.curve([at + Vector3(0, -s, 0), at + Vector3(side * s * 0.95, -s * 0.5, 0), at + Vector3(side * s * 0.62, s * 0.35, 0), at + Vector3(side * s * 1.05, s, 0)], 2)
		Tailor.horn(b, path, [0.005, 0.0055, 0.005, 0.0045, 0.004, 0.0035, 0.002], [metal, metal.lightened(0.25)], false, 5)
	StarGearArt._line(b, [at + Vector3(-s * 0.75, s * 0.6, 0), at + Vector3(s * 0.75, s * 0.6, 0)], 0.003, metal.lightened(0.15))
	for k in 3:
		Couture._bar(b, at + Vector3((k - 1) * s * 0.28, -s * 0.8, 0.002), at + Vector3((k - 1) * s * 0.28, s * 0.6, 0.002), Vector3(0.0011, 0, 0), q.gem, Vector3.BACK, true)
	Tailor.jewel(b, at + Vector3(0, -s * 0.85, 0.004), Basis.IDENTITY, Vector3(0.02, 0.02, 0.009), q.gem, metal, "drop" if t < 10 else "star")
