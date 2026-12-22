extends RefCounted
## The Dark Lord's regalia: the raven emperor. A long black coat lined in blood, a high
## spiked collar, a mantle of raven feathers and a black crown, from the errand rider's
## coat of Lv.1 with one feather in the headband up to Lord Yama's black-gold-crimson
## court dress. The wing slot holds his cape (CapeArt), so the back stays flat.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")

const BLACK := Color("241c2e")
const BLOOD := Color("a3182c")
## The plain tiers: coat, metal, gem. The lining takes the tier's own cloth colour,
## which the sleeves and trousers are dyed in.
const PLAIN := [
	[Color("4a382c"), Color("9a8468"), Color("d8c8a8")],
	[Color("3c342f"), Color("a8a49c"), Color("8ab8e0")],
	[Color("2c3040"), Color("bcc6d6"), Color("e05060")],
	[Color("22302c"), Color("c8a45c"), Color("7ae08a")],
	[Color("2a1a20"), Color("e0ac4c"), Color("ffcc40")],
	[Color("261c3a"), Color("ccb4f0"), Color("c878ff")],
	[Color("1c2242"), Color("b8caf4"), Color("80d8ff")],
	[Color("2c2524"), Color("f0cc74"), Color("ff70a8")],
	[Color("2a1518"), Color("f2a048"), Color("ff6a30")],
	[Color("221a26"), Color("ffcf5e"), Color("ff3c50")],
]


## The class's colours at a rank: coat, lining, plume, metal, edge, gem, glow.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := {"s": A.stage(rank), "metal": p.metal, "gem": p.get("gem", p.get("glow", Color.WHITE)), "coat": BLACK, "lining": BLOOD, "plume": Color("1d1728"), "sheen": Color("4a3a6c")}
	match rank:
		0:
			q.merge({"coat": Color("20292a"), "lining": Color("a02634"), "sheen": Color("33504c")}, true)
		1:
			q.merge({"coat": Color("1e2442"), "lining": Color("7e1c48"), "sheen": Color("3e5290")}, true)
		2:
			q.merge({"coat": Color("221f3c"), "lining": Color("b01c3c"), "sheen": Color("4c4a94")}, true)
		3:
			q.merge({"coat": Color("241632"), "lining": Color("b0184c"), "sheen": Color("6a3a8c")}, true)
		Regalia.DIVINE:
			q.merge({"coat": Color("2a1018"), "lining": Color("c01c34"), "sheen": Color("7a2438"), "gem": Color("ff4a6a")}, true)
		Regalia.SET:
			q.merge({"coat": Color("1c1230"), "lining": Color("2c7a3a"), "metal": Color("9488bc"), "sheen": Color("3c7a4a"), "gem": Color("86ff5e")}, true)
		Regalia.SKY:
			q.merge({"coat": Color("22365a"), "lining": Color("1f8f8a"), "metal": Color("c8e0f4"), "sheen": Color("4aa0b4"), "gem": Color("7affd8")}, true)
		Regalia.HEAVEN:
			q.merge({"coat": Color("fbf3e2"), "lining": Color("177a62"), "plume": Color("2a2450"), "sheen": Color("6a5cc0"), "gem": Color("4cf0b0")}, true)
		Regalia.CHATUR:
			q.merge({"coat": Color("16111c"), "lining": Color("c0142c"), "metal": Color("ffc93c"), "plume": Color("120e18"), "sheen": Color("8a1428"), "gem": Color("ff3048")}, true)
	if rank >= Regalia.PLAIN:
		var row: Array = PLAIN[rank - Regalia.PLAIN]
		q.merge({"coat": row[0], "metal": row[1], "gem": row[2], "lining": (p.cloth as Color).darkened(0.12) if rank < Regalia.PLAIN + 9 else Color("b01c34"), "sheen": (row[0] as Color).lerp(p.cloth, 0.45)}, true)
	q["edge"] = (q.metal as Color).lightened(0.35)
	q["coat2"] = (q.coat as Color).lightened(0.1) if rank != Regalia.HEAVEN else Color("e6d8bc")
	q["quill"] = [q.plume, (q.plume as Color).lerp(q.sheen, 0.55), q.sheen]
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


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var mid := Vector3(0, 0, -0.008)
	var I := Basis.IDENTITY
	# The waistcoat in front and the coat over it.
	A.shell(b, mid, I, [Vector3(0.075, 0.075, 0.074), Vector3(0.118, 0.045, 0.096), Vector3(0.128, 0.0, 0.103), Vector3(0.126, -0.06, 0.104), Vector3(0.126, -0.115, 0.104)], -34, 34, [q.lining, (q.lining as Color).darkened(0.18)], null, null, 6)
	A.shell(b, mid, I, [Vector3(0.078, 0.088, 0.07), Vector3(0.122, 0.055, 0.094), Vector3(0.134, 0.0, 0.108), Vector3(0.132, -0.06, 0.109), Vector3(0.134, -0.12, 0.11)], 20, 340, [q.coat2, q.coat, q.coat], q.metal if s >= 2 else q.sheen, null, 18, 0.009)
	# Lapels turned out in the lining's colour, and buttons.
	if s >= 2:
		for k in 2:
			var x := 1.0 if k == 0 else -1.0
			T.panel(b, Vector3(x * 0.052, 0.088, 0.066), Basis(Vector3.UP, x * 0.42) * Basis(Vector3.BACK, x * 0.16) * Basis(Vector3.RIGHT, -0.24), 0.13, 0.062, [(q.lining as Color).lightened(0.1), q.lining], q.metal, "point", 0.0, 0.1, 0.0, 0.0, 0.0045, false, 4)
	if s >= 4:
		for k in 3:
			for x: float in [-1.0, 1.0]:
				T.jewel(b, Vector3(x * (0.024 - 0.002 * k), -0.036 - 0.03 * k, 0.097), Basis(Vector3.UP, x * 0.2), Vector3(0.0065, 0.0065, 0.005), q.edge, null, "square")
	_collar(b, q)
	# The feather mantle over the shoulders, a row more as he rises.
	var rows := 0 if s < 3 else (1 if s < 8 else (2 if s < 13 else 3))
	for k in rows:
		var u := float(k)
		var far := rows - 1 - k
		A.fringe(b, Vector3(0, 0.075 + 0.014 * u, -0.012), I, Vector2(0.108 - 0.012 * u, 0.08 - 0.012 * u), 42, 318, 11 - k * 2 if s >= 6 else 9, 0.082 + 0.016 * far + 0.0012 * s, 0.062, 0.62 + 0.16 * u, q.quill, q.metal if s >= 10 and k == rows - 1 else null, "leaf", 0.0035, 3, 0.02, 0.25)
	# A short cape of his own until the raven cape of Lv.100.
	if s >= 2 and s <= 8:
		T.cape(b, Vector3(0, 0.075, -0.105), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.0), 0.2 + 0.03 * s, 0.17, 0.26 + 0.016 * s, [q.coat, q.coat2, q.sheen], q.metal if s >= 4 else q.sheen, 4, 0.05, "torn" if s < 5 else "round", 0.01)
	# The brooch: a jewel, then a raven spreading its wings.
	var at := Vector3(0, 0.026, 0.112)
	if s >= 3:
		T.jewel(b, at, I, Vector3(0.017 + 0.0006 * s, 0.02 + 0.0006 * s, 0.012), q.gem, q.metal, "drop")
	if s >= 9:
		for x: float in [-1.0, 1.0]:
			A.pinion(b, at + Vector3(x * 0.014, 0.004, -0.004), Basis(Vector3(x, 0, 0), Vector3.UP, Vector3(0, 0, 1)) * Basis(Vector3.UP, 0.42), 0.054 + 0.001 * s, 3 if s < 13 else 4, [q.metal, q.edge], 48.0, -48.0)
	if s >= 15:
		# Chains of state from shoulder to shoulder.
		for x: float in [-1.0, 1.0]:
			T.horn(b, T.curve([Vector3(x * 0.1, 0.066, 0.082), Vector3(x * 0.075, -0.01, 0.118), Vector3(x * 0.02, -0.02, 0.122)], 3), [0.005, 0.005, 0.005, 0.005, 0.005, 0.005, 0.005], [q.metal, q.edge], false, 4)
			T.jewel(b, Vector3(x * 0.078, -0.012, 0.114), Basis(Vector3.UP, x * 0.7), Vector3(0.012, 0.015, 0.009), q.gem, q.metal)


## The standing collar: a plain cowl, a stand-up collar, then the tall spiked collar.
static func _collar(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var at := Vector3(0, 0, -0.012)
	if s < 2:
		A.shell(b, at, Basis.IDENTITY, [Vector3(0.066, 0.1, 0.066), Vector3(0.1, 0.09, 0.094), Vector3(0.122, 0.055, 0.108), Vector3(0.118, 0.03, 0.106)], 0, 360, [q.lining, (q.lining as Color).darkened(0.15)], null, null, 14)
		return
	var tall := 0.05 + 0.0075 * minf(s, 10.0) + 0.003 * maxf(0.0, s - 10.0)
	var teeth := 0 if s < 5 else (5 if s < 10 else 7)
	A.shell(b, at, Basis.IDENTITY, [Vector3(0.078, 0.07, 0.07), Vector3(0.094 + tall * 0.12, 0.075 + tall * 0.4, 0.084 + tall * 0.14), Vector3(0.1 + tall * 0.75, 0.08 + tall, 0.09 + tall * 0.72)], 44, 316, [q.coat, q.coat2, q.coat], q.metal, q.lining, 21 if teeth > 0 else 14, 0.009, 0, 0, teeth, -0.03 - 0.0012 * s if teeth > 0 else 0.0)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var mid := Vector3(0, 0, -0.004)
	# The coat's skirts: two tails, open in front and behind so he can stride.
	var hem := [0.02, -0.0, -0.04, -0.06, -0.09, -0.11, -0.13, -0.145, -0.16, -0.175][mini(s, 9)] as float - 0.003 * maxf(0.0, s - 9.0)
	for k in 2:
		# (Under the raven cape the tails part wider behind, clear of its cloth.)
		var gap := 4.0 if s < 9 else (10.0 if s == 14 else 30.0)
		var from := 36.0 if k == 0 else 180.0 + gap
		var to := 180.0 - gap if k == 0 else 324.0
		A.shell(b, mid, I, [Vector3(0.136, 0.1, 0.108), Vector3(0.15, 0.055, 0.124), Vector3(0.164, lerpf(0.055, hem, 0.5), 0.142), Vector3(0.186 + 0.0006 * s, hem, 0.168 + 0.0008 * s)], from, to, [q.coat2, q.coat, q.coat, (q.coat as Color).lerp(q.sheen, 0.5 if s != 18 else 0.16)], q.metal if s >= 2 else q.sheen, q.lining, 14, 0.01, 3.0 if s >= 3 else 2.0, 0.008, 0 if s < 11 else 4, 0.03)
	# Hip feathers over the skirts.
	if s >= 11:
		for x: float in [1.0, -1.0]:
			A.fringe(b, Vector3(0, 0.09, -0.004), I, Vector2(0.15, 0.118), x * 52, x * (150 if s != 14 else 172), 5 if s != 14 else 6, 0.13 + 0.002 * s, 0.075, 0.42, q.quill, q.metal if s >= 13 else null, "leaf", 0.004, 3, 0.02)
	# The tabard: blood silk with a raven's feather in metal.
	if s >= 5:
		var long := 0.15 + 0.006 * minf(s, 12.0)
		T.panel(b, Vector3(0, 0.085, 0.112), Basis(Vector3.RIGHT, -0.12), long, 0.082, [q.lining, (q.lining as Color).darkened(0.12), (q.lining as Color).darkened(0.3)], q.metal, "point", 0.012, 0.1, 0.0, 0.0, 0.006, false, 6)
		if s >= 7:
			T.panel(b, Vector3(0, 0.03, 0.131), Basis(Vector3.RIGHT, -0.14), long * 0.5, 0.03, [q.metal, q.edge], null, "leaf", 0.008, 0.1, 0.004, 0.0, 0.0, false, 4)
	if s >= 15:
		# Tassets of black lacquer.
		for x: float in [-1.0, 1.0]:
			for k in 2:
				var turn := Basis(Vector3.UP, x * (0.62 + 0.62 * k))
				T.panel(b, Vector3(0, 0.082, -0.004) + turn * Vector3(0, 0, 0.148), turn * Basis(Vector3.RIGHT, -0.3), 0.115 - 0.016 * k, 0.074, [q.sheen, q.coat], q.metal, "point", 0.0, 0.14, 0.006, 0.0, 0.006, false, 5)
	A.band(b, Vector3(0, 0.095, -0.004), I, Vector2(0.14, 0.112), 0.036 if s >= 2 else 0.028, Color("5a3c28") if s < 2 else (q.coat as Color).darkened(0.35) if s != 18 else q.lining)
	var face := Vector3(0, 0.095, 0.118)
	if s < 3:
		T.jewel(b, face, I, Vector3(0.02, 0.018, 0.008), q.metal, null, "square")
		return
	T.jewel(b, face, I, Vector3(0.019 + 0.0006 * s, 0.018 + 0.0006 * s, 0.013), q.gem, q.metal, "square" if s < 9 else "oval")
	if s >= 6:
		for x: float in [-1.0, 1.0]:
			A.pinion(b, face + Vector3(x * 0.022, 0.0, -0.004), Basis(Vector3(x, 0, 0), Vector3.UP, Vector3.BACK) * Basis(Vector3.UP, 0.5), 0.05 + 0.0012 * s, 3, [q.metal, q.edge], 32.0, -32.0)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var out := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.5)
	var at := Vector3(side * 0.004, -0.004, 0)
	var r := 0.062 + 0.0014 * s
	# Feathers under the plates.
	if s >= 4:
		A.fringe(b, at + Vector3(side * 0.006, 0.006, 0), Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.12), Vector2(r * 0.72, r * 0.62), -100, 100, 5 if s < 10 else 6, 0.092 + 0.003 * s, 0.055 + 0.001 * s, 0.32, q.quill, null, "leaf", 0.003, 3, 0.01, 0.2)
	var plate := [q.sheen, q.coat, (q.coat as Color).darkened(0.15)] if s != 18 else [Color("ffffff"), q.coat, q.coat2]
	if s < 2:
		T.plate(b, at, out, Vector3(r, r * 0.8, r), 100, 88, 8, [q.lining, (q.lining as Color).darkened(0.2)], q.sheen if s == 0 else q.metal, 0.0, 0.0, 0.2, 0.0, false, 8, 3)
		return
	if s >= 15:
		T.plate(b, at + Vector3(side * 0.024, -0.036, 0), out, Vector3(r, r * 0.9, r) * 1.18, 80, 40, -22, plate, q.metal, 14, 0.04, 0.22, 0.12, false, 8, 3)
	if s >= 9:
		T.plate(b, at + Vector3(side * 0.012, -0.018, 0), out, Vector3(r, r * 0.9, r) * 1.1, 88, 50, -22, plate, q.metal, 14, 0.04, 0.2, 0.1, false, 8, 3)
	T.plate(b, at, out, Vector3(r * 1.12, r, r * 1.12), 100, 88, 4, plate, q.metal, 16, 0.05, 0.2, 0.08, false, 10, 4)
	var top := at + out * Vector3(0, r * 0.75, r * 0.55)
	if s >= 5 and s < 12:
		T.jewel(b, at + out * (Vector3(0, 0.42, 0.92) * r * 1.13), out * Basis(Vector3.RIGHT, -0.4), Vector3(0.013, 0.017, 0.01), q.gem, q.metal, "drop")
	# A horn, then the raven's head, then a crest of spines.
	var up := Vector3(side, 0, 0)
	if s in [8, 9, 10, 11]:
		var tall := 0.07 + 0.006 * (s - 8)
		T.horn(b, T.curve([top, top + up * tall * 0.55 + Vector3(0, tall * 0.35, 0), top + up * tall * 0.75 + Vector3(0, tall * 1.15, 0)], 3), [0.02, 0.018, 0.015, 0.011, 0.007, 0.003, 0.0], [q.coat, q.metal, q.edge], false, 6)
	if s >= 12:
		var look := Basis(Vector3.UP, side * PI * 0.5 - side * 0.35)
		A.raven(b, top + up * 0.012 + Vector3(0, 0.014, 0), look, 0.112 + 0.0025 * (s - 12), [q.sheen, q.coat, q.coat] if s != 18 else [q.sheen, q.plume, q.plume], q.metal, q.gem, 3)
	if s >= 13:
		for k in 2 if s < 17 else 3:
			var z := (k - (0.5 if s < 17 else 1.0)) * 0.05
			var tall := 0.085 + 0.004 * (s - 13)
			var root := at + Vector3(side * 0.006, r * 0.8, z - 0.02)
			T.horn(b, T.curve([root, root + Vector3(side * tall * 0.2, tall * 0.6, z * 0.3 - 0.02), root + Vector3(side * tall * 0.7, tall * 1.2, z * 0.8 - 0.035)], 3), [0.014, 0.0135, 0.012, 0.009, 0.006, 0.003, 0.0], [q.coat if s != 18 else q.metal, q.metal, q.edge], false, 5)
	if s >= 18:
		# Heaven and the Chatur court: a raven's wing folded up behind the shoulder.
		T.wing(b, at + Vector3(side * 0.03, 0.02, -0.055), Basis(Vector3(side, 0, 0), Vector3.UP, Vector3.BACK) * Basis(Vector3.UP, 0.5), 0.2, 5, [q.plume, q.sheen, q.gem if s == 19 else q.sheen], q.metal, 72.0, -4.0)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var lean := Basis(Vector3.RIGHT, -0.14)
	var at := Vector3(-0.004, 0.214, -0.01)
	var r := Vector2(0.175, 0.176)
	# One raven's feather in a headband, the errand rider's; a second and a third later.
	if s < 6:
		if s < 2:
			A.band(b, at, lean, r, 0.03, q.lining, 20, 0.004)
		else:
			A.band(b, at, lean, r, 0.026, q.metal, 20, 0.005)
			T.jewel(b, at + lean * Vector3(0, 0.004, r.y + 0.008), lean, Vector3(0.016, 0.022, 0.012), q.gem, q.metal, "drop")
		for k in 1 + s / 2:
			var a := 1.05 + 0.24 * k
			var root := at + lean * Vector3(sin(a) * (r.x + 0.006), 0.0, cos(a) * (r.y + 0.006))
			T.panel(b, root, lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI - 0.35) * Basis(Vector3.BACK, 0.25 + 0.15 * k), 0.15 + 0.008 * s - 0.02 * k, 0.05, q.quill, q.metal if s >= 4 else null, "leaf", -0.02, 0.1, 0.003, 0.0, 0.003, false, 5)
		if s >= 4:
			for x: float in [-1.0, 1.0]:
				_spine(b, at, lean, r, x * 26.0, 0.045 + 0.006 * (s - 4), 0.05, q)
			_spine(b, at, lean, r, 0.0, 0.062 + 0.008 * (s - 4), 0.05, q)
		return
	# The black crown, a spine for each of his victories.
	var tall := 0.085 + 0.006 * (s - 6)
	at = Vector3(-0.004, 0.262, -0.012)
	r = Vector2(0.17, 0.168)
	A.shell(b, at, lean, [Vector3(r.x, 0.024, r.y), Vector3(r.x + 0.01, 0.018, r.y + 0.01), Vector3(r.x + 0.006, 0.01, r.y + 0.006), Vector3(r.x + 0.006, -0.01, r.y + 0.006), Vector3(r.x + 0.01, -0.018, r.y + 0.01), Vector3(r.x, -0.024, r.y)], 0, 360, [q.edge, q.metal, q.coat if s != 18 else q.metal, q.coat if s != 18 else q.metal, q.metal, q.metal], null, null, 18)
	var n := 5 if s < 9 else (7 if s < 13 else 9)
	for k in n:
		var deg := lerpf(-104, 104, float(k) / (n - 1)) if n < 9 else lerpf(-128, 128, float(k) / (n - 1))
		var h := tall * (1.0 - 0.38 * absf(k - (n - 1) * 0.5) / ((n - 1) * 0.5))
		if k % 2 == 1 and s >= 9:
			h *= 0.72
		_spine(b, at + lean * Vector3(0, 0.012, 0), lean, r, deg, h, 0.062 if n < 9 else 0.066, q)
	T.jewel(b, at + lean * Vector3(0, 0.012, r.y + 0.012), lean, Vector3(0.021 + 0.0006 * s, 0.03 + 0.0008 * s, 0.017), q.gem, q.metal, "drop")
	for x: float in [-1.0, 1.0]:
		if s >= 9:
			var a := deg_to_rad(x * 34.7)
			T.jewel(b, at + lean * Vector3(sin(a) * (r.x + 0.008), 0, cos(a) * (r.y + 0.008)), lean * Basis(Vector3.UP, a), Vector3(0.011, 0.014, 0.01), q.gem, q.metal)
		# Raven wings at the temples.
		if s >= 10:
			var root := at + lean * Vector3(x * (r.x + 0.004), 0.0, 0.045)
			var long := 0.13 + 0.013 * minf(s - 10, 5.0)
			A.pinion(b, root, Basis(Vector3(0, 0, -1) * 0.8 + Vector3(x * 0.6, 0, 0), Vector3.UP, Vector3(x * 0.8, 0, 0.6)), long, 4 if s < 11 else 5, q.quill, 74.0, 6.0, 4, q.metal if s >= 11 else null)
	if s >= 15:
		# Cold fire burning between the spines.
		for k in 6:
			var a := deg_to_rad(-65.0 + 26.0 * k)
			T.panel(b, at + lean * Vector3(sin(a) * (r.x - 0.012), 0.012, cos(a) * (r.y - 0.012)), lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, PI), tall * 0.95, 0.044, [q.gem, (q.gem as Color).lightened(0.5)], null, "flame", 0.0, 0.1, 0.0, 0.008 * (1 if k % 2 == 0 else -1), 0.0, true, 3)
	if s >= 13 and s != 18:
		_horns(b, q, at, lean)
	if s >= 17:
		# A black sun behind the crown.
		var c := at + lean * Vector3(0, 0.15, -0.16)
		var sun := lean * Basis(Vector3.RIGHT, PI * 0.5)
		A.halo(b, c, sun, Vector2(0.2, 0.2), 0.013, q.metal, false, 28)
		A.halo(b, c + Vector3(0, 0, 0.002), sun, Vector2(0.178, 0.178), 0.01, q.gem, true, 28)
		if s >= 18:
			for k in 11:
				var a := deg_to_rad(lerpf(-112, 112, k / 10.0))
				T.panel(b, c + lean * Vector3(sin(a), cos(a), 0) * 0.198, lean * Basis(Vector3.BACK, PI - a), 0.075 if k % 2 == 0 else 0.05, 0.034, [q.metal, q.edge] if k % 2 == 0 or s == 18 else [q.gem, q.gem], null, "flame", 0.0, 0.1, 0.004, 0.0, 0.0, k % 2 == 1 and s == 19, 4)


static func _spine(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, deg: float, tall: float, wide: float, q: Dictionary) -> void:
	var a := deg_to_rad(deg)
	var root := at + basis * Vector3(sin(a) * r.x, 0.0, cos(a) * r.y)
	T.panel(b, root, basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI - 0.16) * Basis(Vector3.UP, PI), tall, wide, [q.coat, (q.coat as Color).lerp(q.metal, 0.35)] if q.s != 18 else [q.edge, q.metal], q.metal if q.s != 18 else q.edge, "flame", -0.012, 0.16, 0.006, 0.0, 0.006, false, 4)


## The emperor's horns, curving up from the crown: a buffalo's for Lord Yama.
static func _horns(b: Dictionary, q: Dictionary, at: Vector3, lean: Basis) -> void:
	var s: int = q.s
	var h := 0.15 + 0.012 * (s - 13)
	for x: float in [-1.0, 1.0]:
		var root := at + lean * Vector3(x * 0.15, 0.045, 0.085)
		var path := [root, root + Vector3(x * 0.07, 0.035, 0.0), root + Vector3(x * 0.115, 0.11, -0.01), root + Vector3(x * 0.085, 0.11 + h * 0.55, 0.0)]
		if s == 19:
			path = [root, root + Vector3(x * 0.1, 0.03, 0.0), root + Vector3(x * 0.19, 0.1, -0.01), root + Vector3(x * 0.185, 0.21, 0.0), root + Vector3(x * 0.115, 0.29, 0.015)]
		var line := T.curve(path, 4)
		var radii := []
		for k in line.size():
			radii.append(0.03 * pow(1.0 - float(k) / (line.size() - 1), 0.7))
		T.horn(b, line, radii, [q.metal, q.coat, q.coat, q.metal, q.edge] if s != 18 else [q.metal, q.edge, q.edge, q.metal], false, 7)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var I := Basis.IDENTITY
	var at := Vector3(0, 0, 0.0)
	var tall := 0.0 if s < 2 else (0.012 if s < 7 else 0.024)
	A.shell(b, at, I, [Vector3(0.06 + tall * 0.4, tall, 0.063 + tall * 0.4), Vector3(0.06, -0.03, 0.064), Vector3(0.057, -0.075, 0.063), Vector3(0.056, -0.11, 0.063)], 0, 360, [q.coat2, q.coat, q.coat], null, null, 12)
	# The turned-over cuff in the lining's colour.
	A.shell(b, at, I, [Vector3(0.061 + tall * 0.4, tall + 0.002, 0.065 + tall * 0.4), Vector3(0.071 + tall * 0.3, tall - 0.012, 0.074 + tall * 0.3), Vector3(0.069, tall - 0.036, 0.073)], 0, 360, [(q.lining as Color).lightened(0.08), q.lining], q.metal if s >= 2 else q.sheen, null, 12, 0.007, 0, 0, 0 if s < 6 else 4, 0.014)
	if s < 4:
		return
	# A greave with a raised keel, a knee spine and, higher up, wings at the ankles.
	T.plate(b, at + Vector3(0, -0.05, 0.004), I, Vector3(0.063, 0.085, 0.067), 62, 40, -42, [q.sheen, q.coat], q.metal, 10, 0.06, 0.18, 0.0, false, 8, 4)
	if s >= 7:
		T.panel(b, at + Vector3(0, -0.012, 0.07), Basis(Vector3.RIGHT, PI - 0.3) * Basis(Vector3.UP, PI), 0.05 + 0.0012 * s, 0.046, [q.coat, q.sheen] if s != 18 else [q.edge, q.metal], q.metal, "flame", 0.0, 0.16, 0.005, 0.0, 0.005, false, 4)
		T.jewel(b, at + Vector3(0, -0.02, 0.078), I, Vector3(0.011, 0.014, 0.01), q.gem, q.metal)
	if s >= 11:
		for x: float in [-1.0, 1.0]:
			A.pinion(b, at + Vector3(x * 0.054, -0.075, -0.012), Basis(Vector3(x * 0.35, 0, -0.94), Vector3.UP, Vector3(x * 0.94, 0, 0.35)), 0.078 + 0.003 * (s - 11), 3, q.quill, 62.0, 8.0, 3, q.metal if s >= 13 else null)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.014, q.metal, 10, 0.004)
	T.jewel(b, Vector3(0, 0, 0.026), Basis.IDENTITY, Vector3(0.013, 0.016, 0.01), q.gem, q.metal, "drop")
	for x: float in [-1.0, 1.0]:
		A.pinion(b, Vector3(x * 0.008, 0, 0.026), Basis(Vector3(x, 0, 0), Vector3.UP, Vector3.BACK) * Basis(Vector3.UP, 0.6), 0.024, 2, [q.coat, q.metal], 45.0, -10.0, 2)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	for x: float in [-1.0, 1.0]:
		T.horn(b, T.curve([Vector3(x * 0.07, 0.088, 0.066), Vector3(x * 0.046, 0.02, 0.114), Vector3(0, -0.018, 0.126)], 2), [0.004, 0.004, 0.004, 0.004, 0.004], [q.metal, q.edge], false, 4)
	var c := Vector3(0, -0.03, 0.124)
	T.jewel(b, c, Basis.IDENTITY, Vector3(0.017, 0.021, 0.012), q.gem, q.metal, "drop")
