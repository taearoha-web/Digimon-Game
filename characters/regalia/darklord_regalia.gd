extends RefCounted
## The Dark Lord's regalia, the emperor of ravens, a house of its own at every rank: the
## errand rider's leather with one feather in the headband (Lv.1-30), the herald's tailored
## coat (40-60), the officer's black steel and first crown (70-90), the champion (100); then
## the raven count (star 50), the night duke in tall collar and lames (100), the crow prince
## under his horned diadem and half mantle (150), the king of night with a burning heart and
## a train (200), the crimson pontiff (divine), the emperor of the abyss (250), the storm
## raven (350), the fallen angel in pearl (500) and Lord Yama's court dress (Chatur).
## The wing slot holds his cape (CapeArt): the back keeps to the collar and the coat tails.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")

const I := Basis.IDENTITY
## The plain tiers: coat, second cloth, metal, steel, gem.
const PLAIN := [
	[Color("5a4230"), Color("7c2f2a"), Color("a98a5c"), Color("6b5a48"), Color("d8c8a8")],
	[Color("4a3a30"), Color("6a2a30"), Color("b4aca0"), Color("6e6a68"), Color("6ab0e8")],
	[Color("343a50"), Color("7a2434"), Color("c2ccdc"), Color("5a647c"), Color("f04858")],
	[Color("1f4238"), Color("7c2030"), Color("d2a24a"), Color("3e5650"), Color("5ae07a")],
	[Color("3c1a22"), Color("a82430"), Color("e0a23c"), Color("4a3038"), Color("ffc030")],
	[Color("33245a"), Color("8a2468"), Color("c8a8f0"), Color("4a3f70"), Color("c878ff")],
	[Color("1c2652"), Color("8c1c40"), Color("b8caf0"), Color("40507e"), Color("6ad0ff")],
	[Color("2e2628"), Color("a82440"), Color("ecc05c"), Color("4a4248"), Color("ff5a98")],
	[Color("34161a"), Color("b43a1c"), Color("ee9a3c"), Color("4c2c2c"), Color("ff5a24")],
	[Color("211826"), Color("a0182e"), Color("f4bc44"), Color("3c3246"), Color("ff2c44")],
]
## The ranks above: coat, second cloth, metal, steel, gem, plume root and tip.
const HOUSES := {
	0: [Color("15403c"), Color("8e1c2e"), Color("f4bc4c"), Color("2e4a4a"), Color("2cf0b0"), Color("102a2a"), Color("2c7a6c")],
	1: [Color("1a2a66"), Color("7a1848"), Color("bcd0ee"), Color("4a5f94"), Color("38b8ff"), Color("141d44"), Color("4868c0")],
	2: [Color("30227c"), Color("a81a3c"), Color("f6c050"), Color("453f78"), Color("58d0ff"), Color("1c1648"), Color("6a52d0")],
	3: [Color("32134c"), Color("9c1450"), Color("f0b046"), Color("3c2a50"), Color("e05aff"), Color("1a0c2a"), Color("7a34b0")],
	8: [Color("86142a"), Color("2a1016"), Color("f6c252"), Color("4a2028"), Color("b054ff"), Color("38080f"), Color("b83040")],
	4: [Color("22123e"), Color("1c5c34"), Color("8f80bc"), Color("3a3050"), Color("66ff3c"), Color("120a22"), Color("35804a")],
	5: [Color("1b3f78"), Color("158a90"), Color("bcd8f2"), Color("4f78a8"), Color("50ffdc"), Color("16305c"), Color("66c4e0")],
	6: [Color("f6f0ea"), Color("1a7e64"), Color("f6c454"), Color("e8dcc8"), Color("6a1cc0"), Color("241a48"), Color("6a56c8")],
	7: [Color("1a141f"), Color("ae1428"), Color("ffc23c"), Color("33283a"), Color("ff2238"), Color("120d17"), Color("9a1626")],
	9: [Color("0e4a40"), Color("14705c"), Color("e8b040"), Color("1f6a58"), Color("4affc0"), Color("0c3a34"), Color("2fc79a")],
}


## The class's colours at a rank: coat (satin), second (brocade), lining, metal, edge, steel,
## gem, plume and sheen, the quill's ramp from root to tip.
static func dress(_p: Dictionary, rank: int) -> Dictionary:
	var row: Array = PLAIN[rank - Regalia.PLAIN] if rank >= Regalia.PLAIN else HOUSES[rank]
	var s := A.stage(rank)
	var q := {"s": s, "rank": rank, "gem": row[4], "metal": GearFinish.metal(row[2]), "steel": GearFinish.metal(row[3])}
	q["edge"] = (q.metal as Color).lightened(0.3)
	q["coat"] = row[0] if s < 3 else GearFinish.satin(row[0])
	q["second"] = row[1] if s < 3 else (GearFinish.satin(row[1]) if s < 7 else GearFinish.brocade(row[1]))
	q["lining"] = row[1] if s < 3 else GearFinish.satin((row[1] as Color).lightened(0.06))
	q["plume"] = GearFinish.feather(row[5] if row.size() > 5 else (row[0] as Color).darkened(0.3))
	q["sheen"] = GearFinish.feather(row[6] if row.size() > 5 else (row[0] as Color).lerp(row[2], 0.3))
	if rank == Regalia.HEAVEN:
		q["coat"] = GearFinish.pearl(row[0])
		q["steel"] = GearFinish.pearl(row[3])
	q["coat2"] = (q.coat as Color).lightened(0.08)
	q["quill"] = [q.plume, (q.plume as Color).lerp(q.sheen, 0.5), q.sheen]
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


# --- The body ----------------------------------------------------------------------------

const MID := Vector3(0, 0, -0.008)


## The waistcoat or breastplate in front, the coat over it, then what the rank puts on.
static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	_shirt(b, q, s >= 6 and s != 14)
	var trims := [[0.006, (q.coat as Color).darkened(0.3)]] if s < 2 else ([[0.006, q.metal]] if s < 10 else [[0.0055, q.metal], [0.012, q.second], [0.004, q.metal]])
	var open := 24.0 if s < 6 else 38.0
	K.coat(b, MID, I, [Vector3(0.09, 0.08, 0.072), Vector3(0.06, 0.128, 0.1), Vector3(0.0, 0.142, 0.118), Vector3(-0.06, 0.137, 0.117), Vector3(-0.1, 0.133, 0.112), Vector3(-0.165, 0.118, 0.1)], open, 360.0 - open, [q.coat2, q.coat, q.coat], trims, {"n": 12 if s >= 10 else 10})
	# The yoke behind, high enough to hide whatever hood, fur or buckled
	# shoulder he wears under it.
	K.coat(b, MID, I, [Vector3(0.132, 0.1, 0.1), Vector3(0.118, 0.148, 0.126), Vector3(0.09, 0.166, 0.138), Vector3(0.045, 0.176, 0.142), Vector3(-0.012, 0.156, 0.13), Vector3(-0.05, 0.138, 0.118)], 98.0, 262.0, [q.coat2, q.coat], [], {"n": 8, "sides": false})
	match int(q.rank):
		0:
			_mantle(b, q, 2, 10, 0.1, 52, 308)
			_cloth_collar(b, q, 0.075, 0.13, 20.0)
			_lapels(b, q, 0.08)
			K.raven(b, Vector3(0, -0.004, 0.122), I, 0.085, [q.metal, q.edge], q.gem, 4)
		1:
			_mantle(b, q, 1, 9, 0.12, 56, 304, q.metal)
			_cloth_collar(b, q, 0.1, 0.205, 16.0)
			_fauld(b, q)
			_star_plate(b, q)
		2:
			_mantle(b, q, 3, 11, 0.112, 42, 318)
			_cloth_collar(b, q, 0.07, 0.12, 24.0)
			_chains(b, q, 2)
			K.raven(b, Vector3(0, -0.02, 0.13), I, 0.08, [q.metal, q.edge], q.gem, 4)
		3:
			_mantle(b, q, 2, 10, 0.112, 56, 304, q.metal)
			_blade_collar(b, q, 0.24, 5)
			_fauld(b, q)
			_heart(b, q, Vector3(0, 0.006, 0.122), 0.036)
		8:
			_pontiff_chest(b, q)
		4:
			_abyss_chest(b, q)
		5:
			_sky_chest(b, q)
		6:
			_fallen_chest(b, q)
		7:
			_yama_chest(b, q)
		_:
			_chest_plain(b, q)


static func _shirt(b: Dictionary, q: Dictionary, plated: bool) -> void:
	var rows := [Vector4(0.076, 0.074, 0.076, 0), Vector4(0.046, 0.116, 0.102, 0), Vector4(0.0, 0.129, 0.111, 0), Vector4(-0.06, 0.127, 0.11, 0), Vector4(-0.155, 0.112, 0.096, 0)]
	if plated:
		var c: Color = q.steel
		H.shell(b, MID, I, rows, [c.lightened(0.14), c.lightened(0.05), c, c.darkened(0.12), c.darkened(0.2)], -58, 58, 10, [[26, 0.018, 20, 0.034, 0.015], [0, -0.07, 14, 0.05, 0.006]])
	else:
		var c: Color = q.second
		H.shell(b, MID, I, rows, [c, c, c, c.darkened(0.1), c.darkened(0.2)], -54, 54, 8)


static func _chest_plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 3:
		# A cowl, a strap across and its buckle.
		H.shell(b, Vector3(0, 0, -0.01), I, [Vector4(0.116, 0.07, 0.066, 0), Vector4(0.11, 0.094, 0.09, 0), Vector4(0.082, 0.126, 0.112, 0), Vector4(0.05, 0.138, 0.122, 0.002), Vector4(0.034, 0.128, 0.116, 0.002)], [q.second, (q.second as Color).lightened(0.12), q.second, (q.second as Color).darkened(0.1), (q.second as Color).darkened(0.35)], -180, 180, 16, [], func(d: float) -> float: return 0.055 * exp(-pow(d / 30.0, 2.0)))
		if s >= 1:
			_strap(b, T.curve([Vector3(-0.1, 0.03, 0.092), Vector3(-0.03, -0.02, 0.124), Vector3(0.06, -0.08, 0.12), Vector3(0.115, -0.12, 0.08)], 3), 0.026, (q.coat as Color).darkened(0.35), q.metal)
		if s >= 2:
			K.stone(b, Vector3(0, 0.02, 0.126), I, Vector3(0.016, 0.018, 0.012), q.gem, q.metal, "drop")
		return
	if s < 6:
		_cloth_collar(b, q, 0.05 + 0.008 * (s - 3), 0.07 + 0.012 * (s - 3), 24.0)
		_lapels(b, q, 0.07)
		for x: float in [-1.0, 1.0]:
			for k in 3:
				A.ball(b, Vector3(x * 0.022, -0.035 - 0.03 * k, 0.106), I, Vector3(0.0085, 0.0085, 0.007), [q.edge], false, 6, 3)
		if s >= 5:
			_mantle(b, q, 1, 9, 0.095)
		return
	# The officer's plate: a keel, a fauld of two lames, a stone in raven wings.
	_cloth_collar(b, q, 0.075, 0.11 + 0.01 * (s - 6), 20.0)
	_fauld(b, q)
	K.raven(b, Vector3(0, 0.012, 0.125), I, 0.062 + 0.004 * (s - 6), [q.metal, q.edge], q.gem, 3)
	if s >= 8:
		_mantle(b, q, 1, 9, 0.105)


## Two lames of steel under the breastplate.
static func _fauld(b: Dictionary, q: Dictionary) -> void:
	for k in 2:
		var y := -0.05 - 0.034 * k
		H.shell(b, Vector3(0, 0, -0.006), I, [Vector4(y, 0.13, 0.114, 0), Vector4(y - 0.028, 0.133, 0.118, 0), Vector4(y - 0.028, 0.135, 0.12, 0), Vector4(y - 0.036, 0.135, 0.12, 0)], [(q.steel as Color).lightened(0.08), (q.steel as Color).darkened(0.2), q.metal, q.metal], -42, 42, 8, [], func(d: float) -> float: return 0.024 * exp(-pow(d / 15.0, 2.0)))


## A leather strap along a line over the chest with a buckle in its middle.
static func _strap(b: Dictionary, line: Array, wide: float, color: Color, metal: Color) -> void:
	var rows := [[], []]
	var tint := [[], []]
	for p in line:
		var out := Vector3((p as Vector3).x, 0, (p as Vector3).z).normalized()
		rows[0].append(p + Vector3(0, wide * 0.5, 0) + out * 0.006)
		rows[1].append(p - Vector3(0, wide * 0.5, 0) + out * 0.006)
		tint[0].append(color.lightened(0.12))
		tint[1].append(color)
	T.sheet(b, rows, tint, Vector3(0, 0, -0.1))
	var c: Vector3 = line[line.size() / 2]
	K.stone(b, c + Vector3(0, 0, 0.008), Basis(Vector3.BACK, -0.75), Vector3(0.013, 0.015, 0.005), metal, metal, "square", 0.5)


## Broad lapels turned out in the second cloth from the shoulders to the waist.
static func _lapels(b: Dictionary, q: Dictionary, wide: float) -> void:
	for x: float in [-1.0, 1.0]:
		K.blade(b, Vector3(x * 0.082, 0.096, 0.052), Vector3(-x * 0.26, -1, 0.62), Vector3(x * 0.4, 0.1, 1), 0.2, wide, [(q.second as Color).lightened(0.1), q.second], q.metal, {"shape": "point", "rows": 4, "ridge": 0.04, "edge": 0.0055, "bend": Vector3(0, 0, -0.34)})


## A mantle of raven feathers over the shoulders, open in front, the row behind longest.
static func _mantle(b: Dictionary, q: Dictionary, rows: int, count: int, long: float, from := 46.0, to := 314.0, rim: Variant = null) -> void:
	for k in rows:
		var far := rows - 1 - k
		for c in count - k:
			var a := deg_to_rad(lerpf(from, to, (c + 0.5) / (count - k)))
			var out := Vector3(sin(a), 0, cos(a))
			K.blade(b, Vector3(sin(a) * (0.104 - 0.008 * k), 0.076 + 0.014 * k, cos(a) * ((0.078 if cos(a) > 0.0 else 0.108) - 0.006 * k) - 0.012), out * 0.78 - Vector3.UP * 0.62, out * 0.62 + Vector3.UP * 0.78, long * (1.0 + 0.28 * far), 0.07, q.quill, rim, {"rows": 4, "bend": Vector3(0, -0.25, 0), "ridge": 0.14, "edge": 0.0035})


## Chains of state from shoulder to shoulder, [param rows] of them.
static func _chains(b: Dictionary, q: Dictionary, rows: int) -> void:
	for k in rows:
		var d := 0.034 * k
		K.chain(b, T.curve([Vector3(-0.108, 0.052 - d, 0.082), Vector3(-0.06, 0.006 - d, 0.124), Vector3(0, -0.012 - d * 1.1, 0.134), Vector3(0.06, 0.006 - d, 0.124), Vector3(0.108, 0.052 - d, 0.082)], 4), 0.007, q.metal)
	for x: float in [-1.0, 1.0]:
		K.stone(b, Vector3(x * 0.106, 0.05, 0.086), Basis(Vector3.UP, x * 0.8), Vector3(0.016, 0.016, 0.012), q.gem, q.metal, "round")


## A standing collar of cloth, [param low] behind the neck and [param tall] beside the jaw.
static func _cloth_collar(b: Dictionary, q: Dictionary, low: float, tall: float, lean: float) -> void:
	K.standing(b, Vector3(0, 0.072, -0.012), I, Vector2(0.092, 0.08), 38, 322, lean, 0.32, func(d: float) -> float:
		return low + (tall - low) * exp(-pow((absf(d - 180.0) - 100.0) / 32.0, 2.0)), [q.coat, q.coat2], q.lining, q.metal, 0.0055, 20 if q.s >= 10 else 14)


## The collar of blades behind the jaw, [param n] raven feathers in one outline.
static func _blade_collar(b: Dictionary, q: Dictionary, tall: float, n: int) -> void:
	K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.094, 0.082), 44, 316, 20, 0.3, func(d: float) -> float:
		var u := (d - 44.0) / 272.0
		var ear := exp(-pow((absf(d - 180.0) - 92.0) / 40.0, 2.0))
		var tooth := 1.0 - absf(fposmod(u * n, 1.0) * 2.0 - 1.0)
		return (tall * (0.4 + 0.6 * ear)) * (0.62 + 0.38 * tooth), [q.coat, q.coat2], q.lining, q.metal, 0.006, n * 4)


## A compass star of silver on the breast, a great stone in it.
static func _star_plate(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, 0.0, 0.122)
	for k in 8:
		var a := TAU * k / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		K.blade(b, at - Vector3(0, 0, 0.006 * absf(d.x)), d - Vector3(0, 0, 0.16 * absf(d.x)), Vector3(0, 0, 1), [0.074, 0.046][k % 2], 0.03, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.4})
	K.stone(b, at + Vector3(0, 0, 0.006), I, Vector3(0.026, 0.028, 0.02), q.gem, q.metal, "oval")


## A heart of fire set in the breast, claws of metal closing round it.
static func _heart(b: Dictionary, q: Dictionary, at: Vector3, r: float) -> void:
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var a := deg_to_rad([38.0, 88.0, 138.0][k])
			var d := Vector3(x * sin(a), cos(a), 0.0)
			K.blade(b, at + d * r * 2.5 - Vector3(0, 0, 0.03 * absf(d.x)), -d + Vector3(0, 0, 0.42 * absf(d.x)), Vector3(d.x * 0.4, 0, 1), r * 2.0, r * 0.8, [q.metal, q.edge], null, {"shape": "fang", "rows": 4, "bend": Vector3(0, 0, -0.12), "ridge": 0.3})
	K.stone(b, at, I, Vector3(r * 0.9, r, r * 0.75), q.gem, q.metal, "drop")


## The crimson pontiff: a closed robe, a stole of black brocade, a round collar of state.
static func _pontiff_chest(b: Dictionary, q: Dictionary) -> void:
	for x: float in [-1.0, 1.0]:
		K.blade(b, Vector3(x * 0.066, 0.1, 0.05), Vector3(-x * 0.06, -1, 0.5), Vector3(x * 0.3, 0.1, 1), 0.235, 0.058, [q.second, q.second], q.metal, {"shape": "", "rows": 4, "ridge": 0.0, "edge": 0.0065, "bend": Vector3(0, 0, -0.3)})
	K.standing(b, Vector3(0, 0.072, -0.012), I, Vector2(0.092, 0.08), 48, 312, 22, 0.35, func(d: float) -> float:
		return 0.12 + 0.05 * exp(-pow((absf(d - 180.0) - 70.0) / 46.0, 2.0)) - 0.05 * exp(-pow((absf(d - 180.0) - 132.0) / 14.0, 2.0)), [q.coat, q.coat2], q.second, q.metal, 0.007, 22)
	_chains(b, q, 1)
	# A sun of gold round the amethyst.
	var at := Vector3(0, -0.012, 0.128)
	for k in 10:
		var a := TAU * k / 10.0
		var d := Vector3(sin(a), cos(a), 0)
		K.blade(b, at - Vector3(0, 0, 0.008 * absf(d.x)), d, Vector3(0, 0, 1), 0.056 if k % 2 == 0 else 0.04, 0.026, [q.metal, q.edge], null, {"shape": "petal" if k % 2 == 1 else "spear", "rows": 3, "ridge": 0.3})
	K.stone(b, at + Vector3(0, 0, 0.007), I, Vector3(0.023, 0.026, 0.018), q.gem, q.metal, "oval")


## The emperor of the abyss: ribs of violet steel over a green fire, a torn collar, chains.
static func _abyss_chest(b: Dictionary, q: Dictionary) -> void:
	K.standing(b, Vector3(0, 0.068, -0.012), I, Vector2(0.096, 0.084), 40, 320, 22, 0.42, func(d: float) -> float:
		var u := absf(d - 180.0)
		var jag := absf(fposmod(d * 0.0335 + 0.31, 1.0) * 2.0 - 1.0)
		return (0.09 + 0.13 * exp(-pow((u - 96.0) / 36.0, 2.0))) * (0.5 + 0.5 * jag), [q.coat, (q.coat as Color).lightened(0.12)], (q.gem as Color).darkened(0.25), q.metal, 0.005, 34)
	K.stone(b, Vector3(0, -0.006, 0.112), I, Vector3(0.046, 0.054, 0.03), q.gem, q.steel, "drop", 0.2)
	for x: float in [-1.0, 1.0]:
		for k in 4:
			var y := 0.052 - 0.036 * k
			var from := Vector3(x * 0.112, y + 0.012, 0.078)
			K.blade(b, from, Vector3(-x * 1.0, -0.22, 0.78), Vector3(0, 0.15, 1), 0.112 - 0.006 * k, 0.026, [q.metal, q.edge], null, {"shape": "fang", "rows": 4, "bend": Vector3(0, 0.04, -0.34), "ridge": 0.5})
	T.horn(b, [Vector3(0, 0.075, 0.106), Vector3(0, 0.03, 0.138), Vector3(0, -0.05, 0.136), Vector3(0, -0.11, 0.122)], [0.006, 0.01, 0.009, 0.004], [q.edge, q.metal], false, 5)
	_mantle(b, q, 2, 9, 0.12, 66, 294)


## The storm raven: silver scrolls of cloud, a breast of crystal, sashes on the wind.
static func _sky_chest(b: Dictionary, q: Dictionary) -> void:
	K.standing(b, Vector3(0, 0.072, -0.012), I, Vector2(0.092, 0.08), 42, 318, 20, 0.4, func(d: float) -> float:
		return 0.075 + 0.085 * exp(-pow((absf(d - 180.0) - 104.0) / 26.0, 2.0)) + 0.012 * cos(deg_to_rad(d) * 9.0), [q.coat, (q.coat as Color).lightened(0.15)], q.lining, q.metal, 0.0065, 28)
	for x: float in [-1.0, 1.0]:
		K.scroll(b, Vector3(x * 0.052, -0.012, 0.118), Vector3(x, 0.35, -0.2).normalized(), Vector3(-x * 0.3, 1, 0).normalized(), 0.028, 1.15, 0.0085, [q.metal, q.edge], 11, 5, 0.05)
		K.scroll(b, Vector3(x * 0.045, -0.07, 0.122), Vector3(x, 0.1, -0.25).normalized(), Vector3(0, -1, 0), 0.018, 1.1, 0.0065, [q.metal, q.edge], 9, 5, 0.04)
	K.stone(b, Vector3(0, -0.004, 0.124), I, Vector3(0.03, 0.044, 0.024), q.gem, q.metal, "kite")
	# Sashes loose from the shoulders, lifted behind him.
	for x: float in [-1.0, 1.0]:
		var line := T.curve([Vector3(x * 0.085, 0.085, -0.085), Vector3(x * 0.17, 0.02, -0.15), Vector3(x * 0.21, -0.12, -0.16), Vector3(x * 0.29, -0.2, -0.2), Vector3(x * 0.33, -0.31, -0.185)], 3)
		K.sash(b, line, 0.075, 0.11, [q.lining, (q.lining as Color).lightened(0.25)], q.metal, Vector3(x * 0.5, 0.0, -1.0), 0.006, 0.05)
	_mantle(b, q, 1, 9, 0.12, 60, 300, q.metal)


## The fallen angel: pearl and gold, a dark heart held in thorns, a collar of white petals.
static func _fallen_chest(b: Dictionary, q: Dictionary) -> void:
	_mantle(b, q, 2, 9, 0.115, 62, 298, q.metal)
	K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.094, 0.082), 44, 316, 20, 0.36, func(d: float) -> float:
		var u := (d - 44.0) / 272.0
		var ear := exp(-pow((absf(d - 180.0) - 92.0) / 44.0, 2.0))
		return (0.09 + 0.115 * ear) * (0.72 + 0.28 * absf(sin(PI * 5.0 * u))), [q.coat, Color(1, 1, 1, (q.coat as Color).a)], q.lining, q.metal, 0.0068, 35)
	_heart(b, q, Vector3(0, -0.002, 0.126), 0.036)
	_chains(b, q, 1)


## Lord Yama: the broad collar of kanok gold (krong so), a sun of flame, the red stone.
static func _yama_chest(b: Dictionary, q: Dictionary) -> void:
	K.standing(b, Vector3(0, 0.07, -0.014), I, Vector2(0.096, 0.084), 46, 314, 18, 0.34, func(d: float) -> float:
		var u := (d - 46.0) / 268.0
		var ear := exp(-pow((absf(d - 180.0) - 88.0) / 42.0, 2.0))
		var tooth := pow(1.0 - absf(fposmod(u * 7.0, 1.0) * 2.0 - 1.0), 1.5)
		return (0.1 + 0.14 * ear) * (0.62 + 0.38 * tooth), [q.coat, q.coat2], q.lining, q.metal, 0.007, 42)
	# The collar of state: three rings, the outermost all flames.
	var at := Vector3(0, 0, -0.01)
	H.shell(b, at, I, [Vector4(0.098, 0.086, 0.086, 0), Vector4(0.092, 0.1, 0.098, 0), Vector4(0.086, 0.108, 0.106, 0), Vector4(0.086, 0.108, 0.105, 0), Vector4(0.064, 0.132, 0.124, 0), Vector4(0.064, 0.132, 0.126, 0), Vector4(0.056, 0.14, 0.131, 0), Vector4(0.05, 0.138, 0.13, 0)], [q.metal, q.edge, q.metal, q.second, q.second, q.metal, q.edge, q.metal], -106, 106, 14, [], func(d: float) -> float: return 0.03 * exp(-pow(d / 34.0, 2.0)))
	for k in 7:
		var deg := lerpf(-96.0, 96.0, k / 6.0)
		var a := deg_to_rad(deg)
		var out := Vector3(sin(a), 0, cos(a))
		var drop := 0.03 * exp(-pow(deg / 34.0, 2.0))
		K.blade(b, at + Vector3(sin(a) * 0.136, 0.056 - drop, cos(a) * 0.128), out * 0.34 - Vector3.UP, out + Vector3.UP * 0.3, 0.062 if k % 2 == 1 else 0.078, 0.06, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "ridge": 0.2})
	K.stone(b, Vector3(0, 0.042, 0.128), Basis(Vector3.RIGHT, -0.35), Vector3(0.02, 0.022, 0.016), q.gem, q.metal, "oval")
	_heart(b, q, Vector3(0, -0.05, 0.122), 0.026)


# --- The waist and the coat's skirts ------------------------------------------------------

## How low each stage's coat hangs (the ground lies 0.3 under the hips).
const HEMS := [-0.02, -0.03, -0.05, -0.09, -0.1, -0.11, -0.13, -0.14, -0.15, -0.175, -0.15, -0.18, -0.15, -0.235, -0.235, -0.17, 0.0, -0.17, -0.225, -0.215]


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	_skirts(b, q)
	_girdle(b, q)
	_waist(b, q)
	if s >= 5:
		_tabard(b, q, -0.09 - 0.007 * minf(s, 13.0), 14.0 if s < 10 else 18.0)
	match int(q.rank):
		0: _hips(b, q, q.quill, 3, 0.15, 0.085)
		1: _hips(b, q, [(q.steel as Color).lightened(0.15), q.steel], 2, 0.145, 0.12, "point")
		2: _hips(b, q, q.quill, 5, 0.19, 0.09)
		3: _hips(b, q, [(q.steel as Color).lightened(0.12), q.steel, (q.steel as Color).darkened(0.15)], 3, 0.19, 0.1)
		4:
			_hips(b, q, [(q.steel as Color).lightened(0.12), q.steel, (q.gem as Color).darkened(0.3)], 3, 0.2, 0.09, "flame")
			for x: float in [-1.0, 1.0]:
				K.chain(b, T.curve([Vector3(x * 0.02, 0.085, 0.13), Vector3(x * 0.09, 0.03, 0.14), Vector3(x * 0.15, 0.075, 0.07)], 5), 0.0075, q.metal)
		5:
			_hips(b, q, [q.coat, q.lining, (q.lining as Color).lightened(0.25)], 3, 0.2, 0.11, "petal")
		6:
			_hips(b, q, q.quill, 4, 0.2, 0.095)
			_hips(b, q, [q.coat, q.coat], 2, 0.135, 0.12, "petal", 0.016)
		7:
			_hips(b, q, [q.coat, q.coat2], 3, 0.21, 0.13, "petal")
			_hips(b, q, [q.second, q.second], 2, 0.13, 0.12, "petal", 0.016)
		8:
			pass
	if s == 9:
		_hips(b, q, q.quill, 2, 0.14, 0.09)


## The coat's skirts: two tails, open in front and behind so he can stride.
static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var hem: float = HEMS[s]
	var trims := [[0.006, (q.coat as Color).darkened(0.3)]] if s < 2 else ([[0.006, q.metal]] if s < 6 else ([[0.0065, q.metal], [0.024, q.second]] if s < 10 else [[0.006, q.metal], [0.024 if s < 13 else 0.03, q.second], [0.0045, q.metal]]))
	# (Under the raven cape the tails part wider behind, clear of its cloth.)
	var gap := 5.0 if s < 9 or s == 14 else 26.0
	var front := 32.0 if s < 10 else (28.0 if s != 14 else 20.0)
	var wide := 0.075 * clampf(-hem / 0.2, 0.0, 1.2)
	var sweep := 0.0 if s < 6 else (0.022 if s != 12 else 0.08)
	var cut := func(back: float) -> float:
		match s:
			15: return 0.06 * absf(fposmod(back * 3.5, 1.0) * 2.0 - 1.0) * (0.4 + 0.6 * back)
			17: return 0.05 * absf(sin(PI * 2.0 * back)) + 0.03 * back
			19: return 0.045 * (1.0 - absf(fposmod(back * 3.0, 1.0) * 2.0 - 1.0)) + 0.01
		return sweep * back
	for k in 2:
		var from := front if k == 0 else 180.0 + gap
		var to := 180.0 - gap if k == 0 else 360.0 - front
		K.coat(b, Vector3(0, 0, -0.004), I, [Vector3(0.1, 0.139, 0.112), Vector3(0.055, 0.158, 0.13), Vector3(lerpf(0.055, hem, 0.5), 0.176 + wide * 0.45, 0.152 + wide * 0.4), Vector3(hem, 0.188 + wide, 0.168 + wide * 0.8)], from, to, [q.coat2, q.coat, q.coat], trims, {"n": 10 if s < 10 else (12 if s < 15 else 18), "folds": 3.0 if s >= 10 else 2.5, "deep": 0.01, "lining": q.lining if s != 15 else (q.gem as Color).darkened(0.35), "hem": func(j: float) -> float: return cut.call(j if k == 0 else 1.0 - j)})


	# The parting behind is closed by a panel of the under-robe, short enough for his heels.
	var low := lerpf(0.055, hem, 0.8)
	var half := gap + (9.0 if gap > 10.0 else 7.0)
	var under: Color = q.coat2 if s < 6 else q.second
	K.coat(b, Vector3(0, 0, -0.004), I, [Vector3(0.1, 0.133, 0.106), Vector3(0.055, 0.15, 0.122), Vector3(lerpf(0.055, hem, 0.5), 0.165 + wide * 0.45, 0.141 + wide * 0.4), Vector3(low, 0.174 + wide * 0.8, 0.154 + wide * 0.64)], 180.0 - half, 180.0 + half, [under.darkened(0.12), under.darkened(0.12), under.darkened(0.2)], [] if s < 2 else [[0.006, q.metal]], {"n": 4 if gap < 10.0 else 6, "folds": 1.0 if gap < 10.0 else 2.0, "deep": 0.004, "sides": false})

	if s >= 5:
		# And its fore part, dark behind the tabard: his thighs keep covered as he strides.
		var dark := under.darkened(0.42)
		K.coat(b, Vector3(0, 0, -0.004), I, [Vector3(0.09, 0.139, 0.112), Vector3(0.03, 0.15, 0.128), Vector3(maxf(low + 0.02, -0.125), 0.163, 0.156)], -front - 5.0, front + 5.0, [dark, dark, dark.darkened(0.1)], [[0.005, q.metal]], {"n": 6, "folds": 2.0, "deep": 0.003, "sides": false})


## A sash and belt with its buckle.
## A broad waist of dark leather over the belt, laced behind (deep enough for the purses and
## straps some carry there).
static func _waist(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var hide := (q.coat as Color).darkened(0.3)
	var edge: Color = q.metal if s >= 3 else (q.coat as Color).lightened(0.12)
	var open := 27.0 if s < 6 else 41.0
	H.shell(b, Vector3(0, 0, -0.004), I, [Vector4(0.18, 0.133, 0.116, -0.003), Vector4(0.176, 0.143, 0.128, -0.006), Vector4(0.169, 0.149, 0.137, -0.009), Vector4(0.169, 0.148, 0.136, -0.009), Vector4(0.146, 0.156, 0.147, -0.011), Vector4(0.12, 0.155, 0.146, -0.01), Vector4(0.106, 0.144, 0.126, -0.004)],
		[edge, edge.lightened(0.15), edge, hide.lightened(0.08), hide, hide, hide], open, 360.0 - open, 18)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			# The lacing.
			var y := 0.162 - 0.018 * k
			K.tube(b, [Vector3(x * 0.022, y, -0.158 - 0.002 * k), Vector3(-x * 0.022, y - 0.018, -0.16 - 0.002 * k)], [0.0042], [edge, edge], 4)
		var a := deg_to_rad(open)
		K.tube(b, [Vector3(x * sin(a) * 0.137, 0.178, cos(a) * 0.119 - 0.008), Vector3(x * sin(a) * 0.158, 0.146, cos(a) * 0.149 - 0.015), Vector3(x * sin(a) * 0.157, 0.12, cos(a) * 0.148 - 0.014)], [0.0065], [edge, edge], 5)


static func _girdle(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var r := Vector2(0.141, 0.114)
	var cz := -0.004
	if s < 3:
		A.band(b, Vector3(0, 0.092, cz), I, r, 0.036, (q.coat as Color).darkened(0.4))
		K.stone(b, Vector3(0, 0.092, 0.118), I, Vector3(0.019, 0.019, 0.008), q.metal, q.metal, "square", 0.5)
		if s >= 1:
			# A pouch on the hip.
			A.ball(b, Vector3(0.142, 0.055, 0.045), Basis(Vector3.UP, 1.2), Vector3(0.034, 0.038, 0.024), [(q.coat as Color).lightened(0.1), (q.coat as Color).darkened(0.25)], false, 7, 4)
			K.blade(b, Vector3(0.156, 0.083, 0.052), Vector3(0.1, -1, 0.03), Vector3(0.9, 0.1, 0.4), 0.036, 0.046, [(q.coat as Color).lightened(0.2)], q.metal, {"shape": "tongue", "rows": 3, "ridge": 0.05, "edge": 0.003})
		return
	H.shell(b, Vector3(0, 0, cz), I, [Vector4(0.125, r.x - 0.002, r.y - 0.002, 0), Vector4(0.118, r.x + 0.01, r.y + 0.01, 0), Vector4(0.111, r.x + 0.005, r.y + 0.005, 0), Vector4(0.111, r.x + 0.004, r.y + 0.004, 0), Vector4(0.076, r.x + 0.006, r.y + 0.006, 0), Vector4(0.076, r.x + 0.007, r.y + 0.007, 0), Vector4(0.069, r.x + 0.013, r.y + 0.013, 0), Vector4(0.062, r.x, r.y, 0)],
		[q.metal, q.edge, q.metal, q.second, q.second, q.metal, q.edge, q.metal], -180, 180, 14)
	var face := Vector3(0, 0.094, 0.126)
	if s < 6:
		K.stone(b, face, I, Vector3(0.021, 0.021, 0.012), q.gem, q.metal, "square", 0.45)
		return
	K.badge(b, face, I, 0.06 + 0.0014 * s, [q.metal, q.edge], q.gem)


## The long panel in front, woven, bordered and drawn to a point.
static func _tabard(b: Dictionary, q: Dictionary, foot: float, half: float) -> void:
	K.coat(b, Vector3(0, 0, -0.004), I, [Vector3(0.09, 0.142, 0.118), Vector3(0.03, 0.15, 0.137), Vector3(foot, 0.165, 0.17)], -half, half, [q.second, q.second, (q.second as Color).darkened(0.12)], [[0.006, q.metal], [0.006, q.coat], [0.004, q.metal]], {"n": 4, "hem": func(j: float) -> float: return 0.045 * (1.0 - absf(j * 2.0 - 1.0))})


## Plates, plumes or petals over the hips, the foremost longest.
static func _hips(b: Dictionary, q: Dictionary, ramp: Array, n: int, long: float, wide: float, shape := "feather", lift := 0.0) -> void:
	for x: float in [-1.0, 1.0]:
		for k in range(n - 1, -1, -1):
			var u := float(k) / (n - 1)
			var a := deg_to_rad(lerpf(44.0, 62.0 + 16.0 * n, u))
			var out := Vector3(x * sin(a), 0, cos(a))
			K.blade(b, Vector3(x * sin(a) * 0.15, 0.09, cos(a) * 0.124 - 0.004) + out * (0.004 * (n - k) + lift), -Vector3.UP + out * 0.62, out + Vector3.UP * 0.5, long * (1.0 - 0.18 * u), wide, ramp, q.metal, {"shape": shape, "rows": 4, "ridge": 0.1, "bend": out * 0.05, "edge": 0.0055})


# --- The shoulders ------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var steel := [(q.steel as Color).lightened(0.2), q.steel, (q.steel as Color).darkened(0.2)]
	match int(q.rank):
		0:
			_arm(b, q, side, 0.052, 0.062)
			_wing_guard(b, q, side, 4, 0.2, 0.082, 8.0, 62.0)
			_lames(b, q, side, 2, 1.32, steel)
		1:
			_arm(b, q, side, 0.052, 0.066)
			_lames(b, q, side, 3, 1.4, steel)
			_petal_guard(b, q, side, steel, 0.17, 0.13, "spear")
		2:
			_arm(b, q, side, 0.052, 0.062)
			_plumage(b, q, side, 2, 0.13)
			_lames(b, q, side, 1, 1.42, steel)
			var look := Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.1)
			var at := Vector3(side * 0.062, 0.08, 0.016)
			A.raven(b, at, look, 0.175, [q.sheen, q.plume, q.plume], q.metal, q.gem, 0)
			for k in 3:
				var x := k - 1.0
				K.blade(b, at + look * Vector3(x * 0.034, 0.045, -0.02), look * Vector3(x * 0.4, 0.45, -1), look * Vector3(x * 0.5, 1, 0.3), 0.125 - 0.03 * absf(x), 0.055, q.quill, q.metal, {"rows": 4, "bend": Vector3(0, 0.3, 0), "ridge": 0.14, "edge": 0.0045})
		3:
			_arm(b, q, side, 0.054, 0.068)
			_wing_guard(b, q, side, 5, 0.255, 0.1, -4.0, 66.0)
			_lames(b, q, side, 3, 1.5, steel)
		8:
			_arm(b, q, side, 0.056, 0.082)
			for k in 3:
				H.dome(b, Vector3(side * (0.022 - 0.014 * k), -0.036 + 0.026 * k, 0), _out(side, -0.35 - 0.1 * k), Vector3(0.124, 0.1, 0.124) * (1.0 - 0.13 * k), 128, 62 if k < 2 else 88, -4, [q.coat2, q.coat], q.metal, 0.0, 0.16, 12, 2, 0.22, 0.0)
			K.stone(b, Vector3(side * 0.055, 0.062, 0), _out(side, -0.95), Vector3(0.018, 0.022, 0.014), q.gem, q.metal, "oval")
		4:
			_arm(b, q, side, 0.052, 0.07)
			_plumage(b, q, side, 1, 0.14)
			_lames(b, q, side, 2, 1.45, steel)
			_skull(b, q, side)
		5:
			_arm(b, q, side, 0.052, 0.07)
			_lames(b, q, side, 2, 1.36, steel)
			var ice := GearFinish.gem(q.gem)
			_wing_guard(b, q.merged({"quill": [q.metal, ice.darkened(0.15), ice.lightened(0.2)]}, true), side, 4, 0.24, 0.085, 6.0, 74.0)
			K.scroll(b, Vector3(side * 0.05, 0.026, 0.088), Vector3(side, 0.2, -0.1).normalized(), Vector3(-side * 0.2, 1, 0).normalized(), 0.032, 1.2, 0.0105, [q.metal, q.edge], 12, 5, 0.06)
		6:
			_arm(b, q, side, 0.054, 0.074)
			_plumage(b, q, side, 1, 0.13)
			_wing_guard(b, q.merged({"quill": [q.coat, q.coat, Color(1, 1, 1, (q.coat as Color).a)]}, true), side, 6, 0.27, 0.1, -14.0, 72.0)
			_lames(b, q, side, 2, 1.42, [Color(1, 1, 1, (q.coat as Color).a), q.coat, q.coat])
		7:
			_arm(b, q, side, 0.054, 0.076)
			_lames(b, q, side, 2, 1.52, steel)
			_inthanu(b, q, side)
		_:
			_pauldron_plain(b, q, side, steel)


static func _pauldron_plain(b: Dictionary, q: Dictionary, side: float, steel: Array) -> void:
	var s: int = q.s
	if s < 3:
		# A cap of leather stitched in two layers, plated at Lv.20.
		_arm(b, q, side, 0.05, 0.056, 0.1)
		H.dome(b, Vector3(side * 0.01, -0.016, 0), _out(side, -0.35), Vector3(0.082, 0.08, 0.082), 124, 60, -10, [q.coat2, q.coat], (q.coat as Color).darkened(0.35), 8.0, 0.1, 10, 2, 0.2)
		H.dome(b, Vector3(side * 0.002, 0.0, 0), _out(side, -0.45), Vector3(0.08, 0.078, 0.08), 126, 88, 14, [q.coat2, q.coat] if s < 2 else [q.edge, q.steel], q.metal if s >= 1 else (q.coat as Color).darkened(0.35), 8.0, 0.08, 10, 2, 0.18)
		return
	_arm(b, q, side, 0.05, 0.058)
	if s < 6:
		# Epaulettes over a row of plumes.
		_plumage(b, q, side, 1, 0.085 + 0.012 * (s - 3))
		H.dome(b, Vector3(side * 0.004, 0.002, 0), _out(side, -0.5), Vector3(0.088, 0.082, 0.088) * (1.0 + 0.04 * (s - 3)), 126, 88, 12, [q.coat2, q.coat], q.metal, 12.0, 0.1, 11, 3, 0.18)
		K.stone(b, Vector3(side * 0.062, 0.052, 0), _out(side, -0.75), Vector3(0.012, 0.015, 0.01), q.gem, q.metal, "round")
		return
	if s < 9:
		_petal_guard(b, q, side, steel, 0.11 + 0.012 * (s - 6), 0.085, "spear", 1 if s < 8 else 2)
	else:
		_wing_guard(b, q, side, 3, 0.18, 0.078, 14.0, 60.0)
	_lames(b, q, side, 2, 1.18 + 0.03 * (s - 6), steel)


static func _out(side: float, tilt: float) -> Basis:
	return Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, tilt)


## The coat's sleeve down to the elbow.
static func _arm(b: Dictionary, q: Dictionary, side: float, r0: float, r1: float, long := 0.135) -> void:
	var s: int = q.s
	K.sleeve(b, side, r0 + 0.006, r1 + 0.01, long, [q.coat2, q.coat], [[0.006, q.metal if s >= 2 else (q.coat as Color).darkened(0.3)]] if s < 10 else [[0.005, q.metal], [0.014, q.second], [0.004, q.metal]], q.lining if s >= 10 else null)


## Plates of steel down the arm, [param n] of them, each coming out from under the last.
static func _lames(b: Dictionary, q: Dictionary, side: float, n: int, k: float, ramp: Array) -> void:
	for i in range(n - 1, 0, -1):
		H.dome(b, Vector3(side * 0.02, -0.036, 0) * i, _out(side, -0.36), Vector3(0.076, 0.07, 0.076) * k * (1.0 - 0.075 * i), 126, 46, -6, ramp, q.metal, 18.0, 0.16, 10, 2, 0.17, 0.05)
	H.dome(b, Vector3(side * 0.006, 0.0, 0), _out(side, -0.46), Vector3(0.076, 0.07, 0.076) * k, 128, 88, 2, ramp, q.metal, 18.0, 0.13, 12, 3, 0.13, 0.08)
	K.stone(b, Vector3(side * 0.006, 0.0, 0) + _out(side, -0.46) * (Vector3(0, 0.36, 0.95) * 0.079 * k), _out(side, -0.82), Vector3(0.015, 0.02, 0.012) * k, q.gem, q.metal, "drop")


## A row of plumes under the plates, all round the arm.
static func _plumage(b: Dictionary, q: Dictionary, side: float, rows: int, long: float) -> void:
	for r in rows:
		for k in 6:
			var a := deg_to_rad(lerpf(-105.0, 105.0, (k + 0.5) / 6.0))
			var out := _out(side, 0.0) * Vector3(sin(a), 0, cos(a))
			K.blade(b, Vector3(side * 0.01, 0.012 + 0.03 * r, 0) + out * (0.062 - 0.012 * r), out * 0.7 - Vector3.UP, out + Vector3.UP * 0.6, long * (1.0 - 0.2 * r), 0.075, q.quill, null, {"rows": 4, "bend": Vector3(side * 0.05, -0.1, 0), "ridge": 0.12})


## A raven's wing rising from the shoulder, [param n] feathers from [param low] to
## [param high] degrees, the longest on top and behind.
static func _wing_guard(b: Dictionary, q: Dictionary, side: float, n: int, long: float, wide: float, low: float, high: float) -> void:
	for k in n:
		var u := float(k) / (n - 1)
		var a := deg_to_rad(lerpf(high, low, u))
		var d := Vector3(side * cos(a), sin(a), -0.5)
		K.blade(b, Vector3(side * (0.02 + 0.035 * u), 0.05 - 0.035 * u, -0.05 + 0.018 * k), d, Vector3(side * 0.3, 0.3, 1), long * (1.0 - 0.42 * u), wide, q.quill, q.metal, {"rows": 5, "bend": Vector3(-side * 0.1, 0.22, 0), "ridge": 0.12, "edge": 0.005})


## Broad plates drawn up to a point over the shoulder, like the leaves of a black rose.
static func _petal_guard(b: Dictionary, q: Dictionary, side: float, ramp: Array, long: float, wide: float, shape: String, n := 2) -> void:
	for k in n:
		var u := float(k)
		for z: float in ([0.0] if k == n - 1 else [-1.0, 1.0]):
			var d := Vector3(side * (0.72 + 0.1 * u), 0.8 - 0.12 * u, z * 0.55)
			K.blade(b, Vector3(side * (0.02 + 0.02 * u), 0.035, z * 0.036), d, Vector3(side, 0.55, z * 0.8) if z != 0.0 else Vector3(side * 0.8, 0.7, 0.0), long * (1.0 if z == 0.0 else 0.78), wide * (1.0 if z == 0.0 else 0.8), [ramp[1], ramp[0]], q.metal, {"shape": shape, "rows": 5, "bend": Vector3(-side * 0.12, 0.26, 0), "ridge": 0.14, "edge": 0.0065})


## The horned skull of an abyssal raven biting the shoulder.
static func _skull(b: Dictionary, q: Dictionary, side: float) -> void:
	var bone := GearFinish.tag(Color("c9c2dc"), 1.0)
	var look := Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, 0.12)
	var at := Vector3(side * 0.066, 0.07, 0.012)
	A.raven(b, at, look, 0.18, [bone, bone, bone.darkened(0.3)], bone.darkened(0.12), q.gem, 0)
	for x: float in [-1.0, 1.0]:
		# (Both swept out from the shoulder: raised arms must not lay one across his face.)
		var root := at + look * Vector3(x * 0.045, 0.045, -0.02)
		var line := T.curve([root, root + Vector3(side * 0.03, 0.045, -0.035), root + Vector3(side * 0.08, 0.075, -0.06), root + Vector3(side * 0.13, 0.125, -0.055)], 3)
		var radii := []
		for k in line.size():
			radii.append(0.021 * pow(1.0 - float(k) / (line.size() - 1), 0.75))
		T.horn(b, line, radii, [bone.darkened(0.2), q.steel, q.metal, q.edge], false, 6)


## Epaulettes of flame sweeping up from the shoulder like a royal inthanu, three to a side,
## the first the greatest, each with a heart of gold.
static func _inthanu(b: Dictionary, q: Dictionary, side: float) -> void:
	for k in 3:
		var u := float(k)
		var a := deg_to_rad(40.0 - 24.0 * u)
		var root := Vector3(side * (0.036 + 0.018 * u), 0.05 - 0.026 * u, -0.03 + 0.03 * k)
		var d := Vector3(side * cos(a), sin(a), -0.12)
		var n := Vector3(side * 0.3, 0.3, 1)
		var long := 0.28 - 0.06 * u
		K.blade(b, root, d, n, long, 0.115 - 0.012 * u, [q.second, q.second], q.metal, {"shape": "flame", "rows": 6, "bend": Vector3(-side * 0.22, 0.42, 0), "ridge": 0.2, "edge": 0.0085, "back": true})
		K.blade(b, root + n.normalized() * 0.018, d, n, long * 0.62, 0.05 - 0.005 * u, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "bend": Vector3(-side * 0.16, 0.26, 0), "ridge": 0.2})


# --- The head -----------------------------------------------------------------------------

const BROW := Vector3(-0.004, 0.268, -0.014)
const HEAD := Vector2(0.158, 0.157)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var lean := Basis(Vector3.RIGHT, -0.14)
	match int(q.rank):
		0:
			_crown(b, q, lean, 0.036, 9, 0.075, 0.13)
			_temple_wings(b, q, lean, 0.2, 4)
		1:
			_crown(b, q, lean, 0.04, 9, 0.05, 0.1)
			_spires(b, q, lean, 5, 0.2, 0.05, 80.0, "spear")
		2:
			_crown(b, q, lean, 0.036, 7, 0.05, 0.08)
			_beak(b, q, lean)
			_temple_wings(b, q, lean, 0.3, 5)
		3:
			_crown(b, q, lean, 0.044, 9, 0.12, 0.22)
			_horns(b, q, lean, 0.27, 0.03)
			_shards(b, q, lean)
		8: _mitre(b, q, lean)
		4: _abyss_crown(b, q, lean)
		5: _storm_crown(b, q, lean)
		6: _fallen_crown(b, q, lean)
		7: _yama_crown(b, q, lean)
		_: _helm_plain(b, q, lean)


static func _helm_plain(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	var s: int = q.s
	if s < 6:
		# A headband, one raven feather in it, then more; a small diadem from Lv.40.
		var at := Vector3(-0.004, 0.214, -0.01)
		var r := Vector2(0.175, 0.176)
		if s < 3:
			A.band(b, at, lean, r, 0.032, q.second, 20, 0.005)
			K.stone(b, at + lean * Vector3(0, 0, r.y + 0.006), lean, Vector3(0.014, 0.014, 0.008), q.metal if s < 2 else q.gem, q.metal, "square", 0.45)
		else:
			A.band(b, at, lean, r, 0.028, q.metal, 20, 0.006)
			for k in 3:
				var a := deg_to_rad(-24.0 + 24.0 * k)
				var out := lean * Vector3(sin(a), 0, cos(a))
				K.blade(b, at + lean * Vector3(sin(a) * (r.x + 0.002), 0.008, cos(a) * (r.y + 0.002)), lean * Vector3.UP + out * 0.1, out, (0.075 if k == 1 else 0.052) + 0.008 * (s - 3), 0.05, [q.metal, q.edge], q.edge, {"shape": "spear", "rows": 4, "ridge": 0.25, "edge": 0.004})
			K.stone(b, at + lean * Vector3(0, 0.012, r.y + 0.01), lean, Vector3(0.016, 0.022, 0.012), q.gem, q.metal, "drop")
		for k in 1 + s / 2:
			var a := 1.05 + 0.26 * k
			var root := at + lean * Vector3(sin(a) * (r.x + 0.008), 0.0, cos(a) * (r.y + 0.008))
			K.blade(b, root, Vector3(0.16 + 0.12 * k, 1, -0.45 - 0.12 * k), Vector3(1, 0, 0.5), 0.2 + 0.008 * s - 0.03 * k, 0.062, q.quill, q.metal if s >= 4 else null, {"rows": 5, "bend": Vector3(0.05, 0.02, -0.2), "ridge": 0.1, "edge": 0.0035})
		return
	_crown(b, q, lean, 0.034, 7, 0.05 + 0.006 * (s - 6), 0.085 + 0.013 * (s - 6))
	if s >= 7:
		_temple_wings(b, q, lean, 0.13 + 0.02 * (s - 7), 3)


## The black crown: a band of steel between two beads of metal, its wall rising in [param n]
## points, [param tall] in front and [param low] behind, a great stone at the brow.
static func _crown(b: Dictionary, q: Dictionary, lean: Basis, band: float, n: int, low: float, tall: float) -> void:
	_circlet(b, q, lean, band)
	var span := 360.0 / n
	K.standing(b, BROW + lean * Vector3(0, band * 0.4, 0), lean, HEAD, -180, 180, 13, 0.1, func(d: float) -> float:
		var front := pow(0.5 + 0.5 * cos(deg_to_rad(d)), 1.6)
		var tooth := 1.0 - absf(fposmod(d / span, 1.0) * 2.0 - 1.0)
		return (low + (tall - low) * front) * (0.3 + 0.7 * pow(1.0 - tooth, 1.35)), [q.steel, (q.steel as Color).lightened(0.1), (q.metal as Color).lerp(q.steel, 0.5)], (q.steel as Color).darkened(0.35), q.metal, 0.0062, n * (4 if q.s >= 10 else 2))
	for k in n:
		# A ridge of metal up every point.
		var d := fposmod(span * k + 180.0, 360.0) - 180.0
		var a := deg_to_rad(d)
		var front := pow(0.5 + 0.5 * cos(a), 1.6)
		if front < 0.12 or k == 0:
			continue
		var out := lean * Vector3(sin(a), 0, cos(a))
		K.blade(b, BROW + lean * Vector3(sin(a) * (HEAD.x + 0.006), band * 0.4, cos(a) * (HEAD.y + 0.006)), lean * Vector3.UP + out * 0.25, out, (low + (tall - low) * front) * 0.72, 0.024, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.35})
	K.stone(b, BROW + lean * Vector3(0, band * 0.5 + tall * 0.2, HEAD.y + 0.012 + tall * 0.03), lean * Basis(Vector3.RIGHT, 0.2), Vector3(0.02, 0.026, 0.017) * (0.86 + tall), q.gem, q.metal, "drop")


## The band alone.
static func _circlet(b: Dictionary, q: Dictionary, lean: Basis, tall: float) -> void:
	var y := tall * 0.5
	var r := HEAD
	H.shell(b, BROW, lean, [Vector4(y + 0.004, r.x, r.y, 0), Vector4(y - 0.002, r.x + 0.011, r.y + 0.011, 0), Vector4(y - 0.01, r.x + 0.005, r.y + 0.005, 0), Vector4(y - 0.01, r.x + 0.004, r.y + 0.004, 0), Vector4(-y + 0.01, r.x + 0.004, r.y + 0.004, 0), Vector4(-y + 0.01, r.x + 0.005, r.y + 0.005, 0), Vector4(-y + 0.002, r.x + 0.012, r.y + 0.012, 0), Vector4(-y - 0.004, r.x - 0.002, r.y - 0.002, 0)],
		[q.metal, q.edge, q.metal, q.second, q.second, q.metal, q.edge, q.metal], -180, 180, 18)


## Leaves of steel standing on the crown over [param span] degrees either side.
static func _spires(b: Dictionary, q: Dictionary, lean: Basis, n: int, tall: float, wide: float, span: float, shape: String, ramp: Array = []) -> void:
	for k in n:
		var x := (k - (n - 1) * 0.5) / ((n - 1) * 0.5)
		var a := deg_to_rad(x * span)
		var out := lean * Vector3(sin(a), 0, cos(a))
		var h := tall * (1.0 - 0.42 * absf(x)) * (1.0 if (k + (n - 1) / 2) % 2 == 0 else 0.72)
		K.blade(b, BROW + lean * Vector3(sin(a) * (HEAD.x + 0.004), 0.01, cos(a) * (HEAD.y + 0.004)), lean * Vector3.UP + out * 0.16, out - lean * Vector3.UP * 0.1, h, wide, ramp if not ramp.is_empty() else [q.steel, (q.steel as Color).lightened(0.12), q.metal], q.metal, {"shape": shape, "rows": 5, "bend": -out * 0.08, "ridge": 0.25, "edge": 0.0055})


## Raven wings swept back from the temples.
static func _temple_wings(b: Dictionary, q: Dictionary, lean: Basis, long: float, n: int, ramp: Array = [], open := 0.62) -> void:
	for x: float in [-1.0, 1.0]:
		var root := BROW + lean * Vector3(x * (HEAD.x + 0.008), 0.0, 0.05)
		for k in n:
			var a := deg_to_rad(lerpf(66.0, 8.0, float(k) / (n - 1)))
			K.blade(b, root + Vector3(x * 0.004 * k, -0.012 * k, 0.004 * k), Vector3(x * open, sin(a), -cos(a) * 0.8), Vector3(x * 0.8, 0.1, 0.62), long * (1.0 - 0.15 * k), long * 0.32, ramp if not ramp.is_empty() else q.quill, q.metal, {"rows": 4 if q.s >= 10 else 3, "bend": Vector3(-x * 0.1, 0.2, 0), "ridge": 0.1, "edge": 0.0045})
		K.stone(b, root + Vector3(x * 0.014, -0.004, 0.018), Basis(Vector3.UP, x * 0.9), Vector3(0.016, 0.016, 0.012), q.gem, q.metal, "round")


## A pair of horns rising in one curve from the crown.
static func _horns(b: Dictionary, q: Dictionary, lean: Basis, h: float, thick: float, path := [Vector2(0.3, 0.12), Vector2(0.44, 0.55), Vector2(0.2, 1.05)], ramp: Array = []) -> void:
	for x: float in [-1.0, 1.0]:
		var root := BROW + lean * Vector3(x * 0.14, 0.02, 0.085)
		var spots := [root]
		for p: Vector2 in path:
			spots.append(root + Vector3(x * p.x, p.y, 0.05) * h)
		var line := T.curve(spots, 4 if path.size() < 5 else 3)
		K.tube(b, line, K.taper(line.size(), thick, 0.62), ramp if not ramp.is_empty() else [q.metal, q.steel, q.steel, q.metal, q.edge], 7, {"ring": 0.09})


## The crow prince's beak over the brow, gold, an eye at either side.
static func _beak(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	var at := BROW + lean * Vector3(0, 0.026, HEAD.y - 0.02)
	A.ball(b, at, lean, Vector3(0.062, 0.05, 0.056), [q.sheen, q.plume], false, 8, 4)
	T.horn(b, T.curve([at + Vector3(0, 0.004, 0.03), at + Vector3(0, 0.006, 0.08), at + Vector3(0, -0.018, 0.115), at + Vector3(0, -0.052, 0.12)], 3), [0.036, 0.036, 0.035, 0.034, 0.031, 0.027, 0.022, 0.016, 0.009, 0.0], [q.metal, q.metal, q.edge], false, 7)
	for x: float in [-1.0, 1.0]:
		K.stone(b, at + Vector3(x * 0.047, 0.014, 0.034), Basis(Vector3.UP, x * 0.95), Vector3(0.015, 0.011, 0.01), q.gem, q.metal, "eye")
	for k in 3:
		var x := k - 1.0
		K.blade(b, at + Vector3(x * 0.026, 0.03, -0.004), Vector3(x * 0.3, 1, -0.25), Vector3(0, 0.2, 1), 0.16 - 0.035 * absf(x), 0.058, q.quill, q.metal, {"rows": 4, "bend": Vector3(0, 0, -0.3), "ridge": 0.14, "edge": 0.004})


## Shards of the king's own star hanging over his crown in an arc.
static func _shards(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	var c := BROW + lean * Vector3(0, 0.12, -0.1)
	for k in 7:
		var a := deg_to_rad(-78.0 + 26.0 * k)
		var d := lean * Vector3(sin(a), cos(a), 0)
		var big := 1.0 - 0.13 * absf(k - 3.0)
		K.blade(b, c + d * 0.2, d, lean * Vector3(0, 0, 1), 0.085 * big, 0.034 * big, [GearFinish.gem(q.gem)], null, {"shape": "spear", "rows": 3, "ridge": 0.45})
		K.blade(b, c + d * 0.2, -d, lean * Vector3(0, 0, 1), 0.035 * big, 0.03 * big, [GearFinish.gem(q.gem)], null, {"shape": "spear", "rows": 3, "ridge": 0.45})


## The pontiff's tiara: a tall leaf of crimson silk and gold over the brow, low behind.
static func _mitre(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	_circlet(b, q, lean, 0.044)
	var foot := BROW + lean * Vector3(0, 0.016, 0)
	# Five rays of silk in one outline, the middle one tallest.
	var tops := [0.235, 0.165, 0.105]
	K.standing(b, foot, lean, HEAD, -180, 180, 9, 0.1, func(d: float) -> float:
		var u := absf(d) / 34.0
		var k := int(round(u))
		if u >= 3.0:
			return 0.03
		var peak: float = tops[mini(k, 2)]
		var rest := lerpf(peak, tops[mini(k + 1, 2)], 0.5) * 0.42 if k < 2 or u < 2.0 else 0.03
		return lerpf(peak, rest, pow(absf(u - k) * 2.0, 0.72)), [q.coat, q.coat2], q.second, q.metal, 0.0075, 64)
	for k in 5:
		var x := k - 2.0
		var a := deg_to_rad(x * 34.0)
		var out := lean * Vector3(sin(a), 0, cos(a))
		K.blade(b, foot + lean * Vector3(sin(a) * (HEAD.x + 0.005), 0.0, cos(a) * (HEAD.y + 0.005)), lean * Vector3.UP + out * 0.19, out, float(tops[int(absf(x))]) * 0.8, 0.034, [q.metal, q.edge], null, {"shape": "spear", "rows": 5, "ridge": 0.3, "bend": out * 0.05})
	K.stone(b, foot + lean * Vector3(0, 0.03, HEAD.y + 0.022), lean * Basis(Vector3.RIGHT, 0.15), Vector3(0.027, 0.036, 0.02), q.gem, q.metal, "drop")
	for x: float in [-1.0, 1.0]:
		# Lappets of brocade falling behind the ears.
		K.sash(b, T.curve([BROW + lean * Vector3(x * 0.12, 0.0, -0.12), BROW + Vector3(x * 0.175, -0.1, -0.15), BROW + Vector3(x * 0.2, -0.27, -0.13)], 3), 0.046, 0.064, [q.second, q.second], q.metal, Vector3(x, 0, -0.9), 0.005, 0.03)


## The abyss: shards of violet steel standing in green fire, a ram's horns round the ears.
static func _abyss_crown(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	_circlet(b, q.merged({"second": q.steel}, true), lean, 0.044)
	_spires(b, q, lean, 9, 0.21, 0.07, 128.0, "fang", [q.steel, (q.steel as Color).lightened(0.12), (q.gem as Color).lerp(q.steel, 0.35)])
	for k in 6:
		var a := deg_to_rad(-75.0 + 30.0 * k)
		var out := lean * Vector3(sin(a), 0, cos(a))
		K.fire(b, BROW + lean * Vector3(sin(a) * (HEAD.x - 0.02), 0.015, cos(a) * (HEAD.y - 0.02)), lean * Vector3.UP, out, 0.12 - 0.02 * absf(k - 2.5), 0.056, q.gem, 0.1 if k % 2 == 0 else -0.1)
	K.stone(b, BROW + lean * Vector3(0, 0.01, HEAD.y + 0.012), lean, Vector3(0.034, 0.026, 0.02), q.gem, q.metal, "eye")
	_horns(b, q, lean, 0.26, 0.042, [Vector2(0.26, 0.2), Vector2(0.62, 0.1), Vector2(0.7, -0.3), Vector2(0.48, -0.52), Vector2(0.44, -0.3)], [q.steel, q.steel, (q.steel as Color).lightened(0.1), q.metal, q.edge])


## The storm raven's tiara: silver cloud, two crystal wings, a stone in the wind's eye.
static func _storm_crown(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	_circlet(b, q, lean, 0.032)
	var ice := GearFinish.gem(q.gem)
	_temple_wings(b, q, lean, 0.31, 5, [q.metal, ice.darkened(0.2), ice.lightened(0.2)], 0.5)
	for x: float in [-1.0, 1.0]:
		var z := lean * Vector3(x * 0.09, 0.012, HEAD.y - 0.012)
		K.scroll(b, BROW + z, lean * Vector3(x, 0.1, -0.35).normalized(), lean * Vector3.UP, 0.03, 1.15, 0.0095, [q.metal, q.edge], 11, 5, 0.075)
	K.blade(b, BROW + lean * Vector3(0, 0.0, HEAD.y + 0.006), lean * Vector3(0, 1, 0.1), lean * Vector3(0, 0, 1), 0.16, 0.05, [q.metal, ice, ice.lightened(0.3)], q.metal, {"shape": "spear", "rows": 5, "ridge": 0.3, "edge": 0.0055})
	K.stone(b, BROW + lean * Vector3(0, 0.02, HEAD.y + 0.018), lean, Vector3(0.022, 0.03, 0.017), q.gem, q.metal, "kite")


## The fallen angel's: a laurel of gold and pearl, a broken halo, black plumes at the temples.
static func _fallen_crown(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	_circlet(b, q, lean, 0.04)
	var white := Color(1, 1, 1, (q.coat as Color).a)
	_spires(b, q, lean, 9, 0.19, 0.062, 118.0, "petal", [q.metal, q.coat, white])
	K.stone(b, BROW + lean * Vector3(0, 0.022, HEAD.y + 0.016), lean, Vector3(0.025, 0.032, 0.02), q.gem, q.metal, "drop")
	_temple_wings(b, q, lean, 0.24, 4)
	# The halo stands behind the crown, broken at the top left.
	var c := BROW + lean * Vector3(0, 0.13, -0.15)
	H.arc(b, c, lean, 0.2, 0.026, 0.009, -10.0, 318.0, q.metal, 26)
	H.arc(b, c, lean, 0.162, 0.008, 0.004, -10.0, 318.0, q.edge, 22)
	for k in 9:
		var a := deg_to_rad(lerpf(8.0, 300.0, k / 8.0))
		if absf(a - PI) < 0.75:
			continue
		var d := lean * Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * 0.21, d, lean * Vector3(0, 0, 1), 0.075, 0.03, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	for k in 2:
		# The shard that broke away.
		var a := deg_to_rad(-22.0 - 13.0 * k)
		var d := lean * Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * (0.21 + 0.02 * k), lean * Vector3(cos(a), -sin(a), 0), lean * Vector3(0, 0, 1), 0.036, 0.024, [q.edge, q.metal], null, {"shape": "fang", "rows": 3, "ridge": 0.3})


## Lord Yama: the buffalo's great horns, the tiered spire of a king, a ring of flames.
static func _yama_crown(b: Dictionary, q: Dictionary, lean: Basis) -> void:
	_circlet(b, q, lean, 0.05)
	# A wall of red flame edged in gold, flames of gold before it.
	K.standing(b, BROW + lean * Vector3(0, 0.02, 0), lean, HEAD, -180, 180, 12, 0.12, func(d: float) -> float:
		var front := 0.5 + 0.5 * cos(deg_to_rad(d))
		var tooth := 1.0 - absf(fposmod(d / 40.0 + 0.5, 1.0) * 2.0 - 1.0)
		return (0.085 + 0.115 * front) * (0.34 + 0.66 * pow(tooth, 1.5)), [q.second, q.second], q.coat, q.metal, 0.0075, 36)
	for k in 5:
		var x := k - 2.0
		var a := deg_to_rad(x * 40.0)
		var out := lean * Vector3(sin(a), 0, cos(a))
		K.blade(b, BROW + lean * Vector3(sin(a) * (HEAD.x + 0.008), 0.018, cos(a) * (HEAD.y + 0.008)), lean * Vector3.UP + out * 0.24, out, 0.135 - 0.024 * absf(x), 0.05, [q.metal, q.edge], null, {"shape": "flame", "rows": 5, "ridge": 0.25})
	# The spire: tiers of black lacquer ringed in gold, drawn out to a point.
	var foot := BROW + lean * Vector3(0, 0.026, -0.014)
	var rows := [[0.28, 0.0, q.edge], [0.205, 0.013, q.metal], [0.165, 0.024, q.metal]]
	for k in 4:
		var y := 0.165 - 0.037 * k
		var r := 0.027 + 0.027 * k
		rows.append_array([[y, r + 0.012, q.edge], [y - 0.01, r + 0.014, q.metal], [y - 0.01, r + 0.006, q.coat], [y - 0.034, r + 0.022, q.coat2]])
	K.lathe(b, foot, lean, rows, 10)
	K.stone(b, BROW + lean * Vector3(0, 0.03, HEAD.y + 0.02), lean, Vector3(0.027, 0.034, 0.022), q.gem, q.metal, "drop")
	_horns(b, q, lean, 0.31, 0.046, [Vector2(0.34, 0.0), Vector2(0.74, 0.22), Vector2(0.76, 0.64), Vector2(0.48, 0.94)], [q.metal, q.steel, q.coat, q.coat, q.metal, q.edge])


# --- The boots ----------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var tall := 0.0 if s < 2 else (0.012 if s < 6 else 0.024)
	H.shell(b, Vector3.ZERO, I, [Vector4(tall, 0.066, 0.07, 0), Vector4(-0.03, 0.064, 0.069, 0), Vector4(-0.075, 0.061, 0.067, 0), Vector4(-0.112, 0.063, 0.07, 0)], [q.coat2, q.coat, q.coat, (q.coat as Color).darkened(0.15)], -180, 180, 12)
	# The turned-over cuff.
	K.coat(b, Vector3.ZERO, I, [Vector3(tall + 0.006, 0.068, 0.072), Vector3(tall - 0.008, 0.082 + 0.0006 * s, 0.085 + 0.0006 * s), Vector3(tall - 0.036, 0.079, 0.083)], 0, 360, [q.second], [[0.0065, q.metal if s >= 1 else (q.coat as Color).darkened(0.3)]], {"n": 12, "sides": false})
	if s < 6:
		if s >= 3:
			K.stone(b, Vector3(0, tall - 0.018, 0.086), I, Vector3(0.013, 0.013, 0.009), q.metal if s < 5 else q.gem, q.metal, "square", 0.45)
		return
	# A greave of steel, its knee drawn up to a point.
	var steel := [(q.steel as Color).lightened(0.16), q.steel, (q.steel as Color).darkened(0.18)]
	H.dome(b, Vector3(0, -0.056, 0.008), I, Vector3(0.072, 0.1, 0.078), 78, 40, -44, steel, q.metal, 10.0, 0.06, 8, 3, 0.16, 0.1)
	var knee := 0.085 + 0.0016 * s
	K.blade(b, Vector3(0, -0.034, 0.08), Vector3(0, 1, 0.3), Vector3(0, -0.1, 1), knee, 0.076, [q.steel, (q.steel as Color).lightened(0.2)], q.metal, {"shape": "petal" if s in [14, 18] else ("flame" if s == 19 else "spear"), "rows": 4, "ridge": 0.25, "edge": 0.006, "bend": Vector3(0, 0, -0.12)})
	K.stone(b, Vector3(0, -0.018, 0.094), I, Vector3(0.015, 0.019, 0.013), q.gem, q.metal, "drop")
	if s >= 10 and s != 14:
		var ramp: Array = q.quill if s != 17 else [q.metal, GearFinish.gem(q.gem)]
		for x: float in [-1.0, 1.0]:
			for k in 3:
				var a := deg_to_rad(64.0 - 30.0 * k)
				K.blade(b, Vector3(x * 0.064, -0.07 - 0.007 * k, -0.01), Vector3(x * 0.5, sin(a), -cos(a)), Vector3(x, 0, 0.4), 0.105 - 0.018 * k, 0.038, ramp, q.metal, {"rows": 3, "bend": Vector3(0, 0.15, 0), "edge": 0.0035})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.014, q.metal, 10, 0.004)
	K.badge(b, Vector3(0, 0, 0.027), I, 0.034, [q.steel, q.metal], q.gem)


## A short chain at the throat, its stone over the coat's emblem.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	K.chain(b, T.curve([Vector3(-0.076, 0.094, 0.06), Vector3(-0.044, 0.066, 0.106), Vector3(0, 0.052, 0.12), Vector3(0.044, 0.066, 0.106), Vector3(0.076, 0.094, 0.06)], 3), 0.005, q.metal)
	K.stone(b, Vector3(0, 0.044, 0.124), Basis(Vector3.RIGHT, -0.2), Vector3(0.013, 0.016, 0.011), q.gem, q.metal, "drop")
