extends RefCounted
## The Muay Thai fighter's regalia, the warrior-king in the royal dress of the khon stage, a
## cut of its own at every rank. A country boxer's hemp and checked sash (Lv.1-30), the ring
## fighter's satin (40-60), the palace guard with broad collar and first inthanu (70-90), the
## champion under his garland (100); then the lotus champion (star 50), the silver swan
## (100), the naga captain (150), the warrior-king in his chada (200), the courtier in his
## gown and tall white lomphok (divine), the king of blazing mantras (250), the thunder fist
## of the clouds (350), the thep in mother-of-pearl (500) and the flame tiger (Chatur).
## The parts carry their Thai names: krong so (broad collar), sangwan (crossed sashes), thap
## suang (breast jewel), inthanu (upswept epaulettes), prajiad (armbands), mongkhon
## (headband), chai khraeng (hanging panels), chada (spired crown).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")

const I := Basis.IDENTITY
const MID := Vector3(0, 0, -0.008)
## The headband's middle and half axes on the head bone, and its lean.
const MON := Vector3(-0.004, 0.222, -0.011)
const HEAD := Vector2(0.176, 0.177)
const LEAN := Basis(Vector3(1, 0, 0), Vector3(0, 0.98723, -0.15932), Vector3(0, 0.15932, 0.98723))
## The plain tiers: silk, second silk, metal, gem.
const PLAIN := [
	[Color("8a4a2c"), Color("e2d2a8"), Color("9c8460"), Color("e8dcc0")],
	[Color("a8382a"), Color("ecdcb4"), Color("b4aa98"), Color("7cc8ff")],
	[Color("24549c"), Color("eef0f4"), Color("c8d2de"), Color("ff5a4a")],
	[Color("1a7450"), Color("f0dca8"), Color("d8a248"), Color("7cf59a")],
	[Color("bc2418"), Color("ffe2aa"), Color("eab040"), Color("ffd040")],
	[Color("582a9e"), Color("f0b8d0"), Color("eebc5c"), Color("d27cff")],
	[Color("1a2f8a"), Color("e85a24"), Color("f6c050"), Color("6cd8ff")],
	[Color("b8221c"), Color("f6e6c8"), Color("f6c458"), Color("ff7ab8")],
	[Color("6c140e"), Color("f07a1e"), Color("f6a838"), Color("ff6a24")],
	[Color("c01c10"), Color("ffe6b4"), Color("ffc548"), Color("ff4a24")],
]
## The ranks above: silk, second silk, metal, gem, bloom (flowers, fire, feather tips), lining.
const HOUSES := {
	0: [Color("0d6248"), Color("c42a1a"), Color("f6b83c"), Color("3cf0b0"), Color("ffae22"), Color("7a160e")],
	1: [Color("1c40ae"), Color("eef4ff"), Color("c4d6ee"), Color("48c0ff"), Color("8cc8f8"), Color("101f5c")],
	2: [Color("b41e14"), Color("1a2668"), Color("f8bc3c"), Color("58d8ff"), Color("1f8a78"), Color("101844")],
	3: [Color("541680"), Color("ffe6cc"), Color("f6b840"), Color("ff62d0"), Color("ff8ad8"), Color("2a0a48")],
	8: [Color("941a14"), Color("fff4e2"), Color("f8c04c"), Color("ffa03c"), Color("ffd890"), Color("4a0c0a")],
	4: [Color("2c0e0a"), Color("d8380c"), Color("ff9c30"), Color("ffd83a"), Color("ff6a1a"), Color("ff7a1a")],
	5: [Color("1c74c4"), Color("eef8ff"), Color("d6e2f2"), Color("6affe8"), Color("ffe27a"), Color("0e3c80")],
	6: [Color("f8f4ea"), Color("128a6c"), Color("fac850"), Color("22e6a0"), Color("ffe6c0"), Color("c98a3c")],
	7: [Color("f4700e"), Color("1c110d"), Color("ffc42e"), Color("ff3c1a"), Color("fff0d4"), Color("8a1c08")],
	9: [Color("0e6a56"), Color("0a3f3a"), Color("f6c24a"), Color("ff5a3a"), Color("8af5d2"), Color("0a3f3a")],
}
## How low the trunks hang at a stage (the ground lies 0.3 under the hips), then the front panel.
const HEMS := [-0.045, -0.05, -0.055, -0.06, -0.062, -0.064, -0.066, -0.068, -0.07, -0.072, -0.074, -0.076, -0.076, -0.08, -0.08, -0.076, 0.0, -0.076, -0.08, -0.08]
const FALLS := [0.0, 0.0, -0.05, -0.08, -0.09, -0.1, -0.115, -0.125, -0.135, -0.15, -0.16, -0.165, -0.17, -0.195, -0.195, -0.17, 0.0, -0.17, -0.19, -0.185]


static func dress(_p: Dictionary, rank: int) -> Dictionary:
	var row: Array = PLAIN[rank - Regalia.PLAIN] if rank >= Regalia.PLAIN else HOUSES[rank]
	var s := A.stage(rank)
	var q := {"s": s, "rank": rank, "metal": GearFinish.metal(row[2]), "gem": row[3]}
	q["edge"] = (q.metal as Color).lightened(0.28)
	q["silk"] = row[0] if s < 3 else GearFinish.satin(row[0])
	q["second"] = row[1] if s < 3 else (GearFinish.satin(row[1]) if s < 6 else GearFinish.brocade(row[1]))
	q["bloom"] = GearFinish.feather(row[4] if row.size() > 4 else Color("ffa426"))
	q["lining"] = row[5] if row.size() > 5 else (row[0] as Color).darkened(0.45)
	if rank == Regalia.HEAVEN:
		q["silk"] = GearFinish.pearl(row[0])
	if rank == Regalia.DRAGON:
		q["silk"] = GearFinish.scale(row[0])
	if rank == Regalia.CHATUR:
		q["second"] = GearFinish.satin(row[1])
	q["silk2"] = (q.silk as Color).lightened(0.1)
	q["deep"] = (q.silk as Color).darkened(0.25)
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


## The trims of a cloth's hem at a stage, from the edge inward.
static func _border(q: Dictionary, field: String, wide := 1.0) -> Array:
	var s: int = q.s
	if s < 2:
		return [[0.012, q.second if field == "silk" else q.silk]]
	if s < 6:
		return [[0.006, q.metal], [0.012, q.second if field == "silk" else q.silk]]
	return [[0.0065, q.metal], [0.016 * wide, q.second if field == "silk" else q.silk], [0.0045, q.metal]]


# --- The body -----------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	# The fighter's sleeveless jacket, bare on the breast until he is somebody.
	var open := 30.0 if s < 3 else 0.0
	for k in 2:
		K.coat(b, MID, I, [Vector3(0.088, 0.08, 0.072), Vector3(0.056, 0.123, 0.097), Vector3(0.0, 0.135, 0.111), Vector3(-0.06, 0.131, 0.111), Vector3(-0.115, 0.134, 0.113), Vector3(-0.165, 0.129, 0.109)], [open, 246.0 if q.rank != 8 else 312.0][k], [114.0 if q.rank != 8 else 48.0, 360.0 - open][k], [q.silk2, q.silk, q.silk, q.deep], [[0.01, q.second]] if s < 3 else [[0.006, q.metal]], {"n": 6 if q.rank != 8 else 3, "sides": s < 3})
	_back(b, q)
	match int(q.rank):
		0:
			_sangwan(b, q)
			_krongso(b, q, 9, 0.062, "petal", [q.second, q.second], q.metal)
			_garland(b, q)
		1:
			_standing(b, q, 0.1, 0.16, 7)
			_krongso(b, q, 9, 0.084, "feather", [q.bloom, q.second], q.metal)
			_thapsuang(b, q, Vector3(0, -0.026, 0.128), 0.062)
		2:
			_hood(b, q)
			_mail(b, q)
			_sangwan(b, q)
			_krongso(b, q, 9, 0.058, "flame", [q.second, q.second], q.metal)
			_thapsuang(b, q, Vector3(0, -0.03, 0.134), 0.056)
		3:
			_standing(b, q, 0.1, 0.18, 9)
			_sangwan(b, q)
			_krongso(b, q, 9, 0.08, "flame", [q.silk, q.silk], q.metal)
			_thapsuang(b, q, Vector3(0, -0.03, 0.134), 0.076)
		8:
			_gown(b, q)
		4:
			_blaze(b, q)
		5:
			_cloud_chest(b, q)
		6:
			_standing(b, q, 0.1, 0.17, 7)
			_krongso(b, q, 9, 0.072, "petal", [q.silk, Color(1, 1, 1, (q.silk as Color).a)], q.metal)
			_sangwan(b, q)
			_thapsuang(b, q, Vector3(0, -0.032, 0.134), 0.078)
		7:
			_mane(b, q)
			_tiger_chest(b, q)
		_:
			_chest_plain(b, q)


## The back of the jacket, cut wide enough over the shoulder blades for whatever hood, blouse,
## buckled shoulder or bedroll he wears under it.
static func _back(b: Dictionary, q: Dictionary) -> void:
	var skin: Array = [q.silk2, q.silk, q.silk, q.deep] if q.rank != 8 else [q.second, q.second]
	K.coat(b, MID, I, [Vector3(0.13, 0.096, 0.094), Vector3(0.116, 0.146, 0.122), Vector3(0.09, 0.164, 0.135), Vector3(0.045, 0.174, 0.139), Vector3(-0.012, 0.156, 0.13), Vector3(-0.05, 0.148, 0.127), Vector3(-0.08, 0.142, 0.121), Vector3(-0.112, 0.137, 0.115), Vector3(-0.165, 0.126, 0.104), Vector3(-0.225, 0.118, 0.096)], 98.0, 262.0, skin, [], {"n": 8, "sides": false})


## How much wider what lies on the shoulders must go round behind, over the yoke.
static func _behind(deg: float) -> Vector2:
	return Vector2(0.038, 0.022) * smoothstep(84.0, 118.0, absf(deg if deg <= 180.0 else deg - 360.0))


static func _chest_plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 3:
		# Hemp cord across the breast; a leather guard from Lv.20.
		if s >= 1:
			K.sash(b, T.curve([Vector3(0.09, 0.078, 0.066), Vector3(0.056, 0.03, 0.106), Vector3(-0.02, -0.04, 0.118), Vector3(-0.1, -0.1, 0.092)], 3), 0.024, 0.024, [(q.silk as Color).darkened(0.35)], (q.silk as Color).darkened(0.15), null, 0.003)
			K.stone(b, Vector3(0.012, -0.012, 0.122), Basis(Vector3.BACK, 0.8), Vector3(0.014, 0.014, 0.007), q.metal, q.metal, "square", 0.5)
		return
	if s < 6:
		# The ring jacket: a turned collar, sangwan of cord from Lv.50.
		K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.09, 0.08), 28, 332, 40, 0.3, func(d: float) -> float: return 0.05 + 0.012 * exp(-pow((absf(d - 180.0) - 140.0) / 14.0, 2.0)), [q.second], q.second, q.metal, 0.0055, 16, 1)
		if s >= 4:
			_sangwan(b, q)
			K.stone(b, Vector3(0, -0.02, 0.134), I, Vector3(0.018, 0.022, 0.014), q.gem, q.metal, "drop")
		return
	_sangwan(b, q)
	_krongso(b, q, 7 if s < 9 else 9, 0.044 + 0.005 * (s - 6), "flame", [q.second, q.second], q.metal)
	if s < 9:
		_thapsuang(b, q, Vector3(0, -0.028, 0.132), 0.048 + 0.004 * (s - 6))
	else:
		_garland(b, q)


## The broad collar (krong so): rings of gold and brocade, [param n] leaves hanging from it.
static func _krongso(b: Dictionary, q: Dictionary, n: int, drop: float, shape: String, ramp: Array, rim: Variant) -> void:
	var at := Vector3(0, 0, -0.01)
	var all := n + 2 if n > 7 else n
	for k in all:
		var deg := (k - (all - 1) / 2.0) * 264.0 / (n - 1)
		var a := deg_to_rad(deg)
		var out := Vector3(sin(a), 0, cos(a))
		var dip := 0.026 * exp(-pow(deg / 34.0, 2.0))
		var wide := _behind(deg)
		K.blade(b, at + Vector3(sin(a) * (0.128 + wide.x), 0.062 - dip, cos(a) * (0.12 + wide.y)), out * 0.42 - Vector3.UP, out + Vector3.UP * 0.35, drop * (1.0 + 0.3 * exp(-pow(deg / 30.0, 2.0))), minf(0.074, 0.62 / n), ramp, rim, {"shape": shape, "rows": 4, "ridge": 0.16, "edge": 0.005, "bend": out * 0.05})
	var belt: Color = q.silk if q.rank not in [1, 7] else q.second
	H.shell(b, at, I, [Vector4(0.1, 0.084, 0.084, 0), Vector4(0.094, 0.099, 0.097, 0), Vector4(0.087, 0.107, 0.104, 0), Vector4(0.087, 0.106, 0.103, 0), Vector4(0.067, 0.13, 0.121, 0), Vector4(0.067, 0.131, 0.123, 0), Vector4(0.058, 0.14, 0.131, 0), Vector4(0.052, 0.136, 0.127, 0)], [q.metal, q.edge, q.metal, belt, belt, q.metal, q.edge, q.metal], -104, 104, 12, [], func(d: float) -> float: return 0.026 * exp(-pow(d / 34.0, 2.0)))
	# Behind, the ring lies on the back of the jacket.
	belt = q.second if q.rank != 1 else q.silk
	H.shell(b, at, I, [Vector4(0.115, 0.147, 0.122, 0), Vector4(0.109, 0.158, 0.133, 0), Vector4(0.102, 0.163, 0.137, 0), Vector4(0.102, 0.162, 0.136, 0), Vector4(0.076, 0.176, 0.147, 0), Vector4(0.076, 0.177, 0.148, 0), Vector4(0.067, 0.185, 0.156, 0), Vector4(0.06, 0.172, 0.14, 0)], [q.metal, q.edge, q.metal, belt, belt, q.metal, q.edge, q.metal], 104, 256, 8)


## The crossed sashes (sangwan), studded at the hips.
static func _sangwan(b: Dictionary, q: Dictionary) -> void:
	for x: float in [-1.0, 1.0]:
		var z := 0.0 if x < 0.0 else 0.003
		K.sash(b, T.curve([Vector3(x * 0.092, 0.07, 0.068 + z), Vector3(x * 0.058, 0.022, 0.113 + z), Vector3(0, -0.028, 0.124 + z), Vector3(-x * 0.07, -0.08, 0.114 + z), Vector3(-x * 0.126, -0.12, 0.056 + z)], 2), 0.024, 0.024, [q.second], q.metal, null, 0.0055)


## The breast jewel (thap suang): four leaves of gold and four of silk round a great stone.
static func _thapsuang(b: Dictionary, q: Dictionary, at: Vector3, s: float) -> void:
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		K.blade(b, at - Vector3(0, 0, 0.006), Vector3(sin(a), cos(a), -0.12), Vector3(sin(a) * 0.3, 0, 1), s * 0.82, s * 0.5, [q.second, q.second], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.12, "edge": 0.004})
	for k in 4:
		var a := TAU * k / 4.0
		var long: float = [0.95, 0.9, 1.5, 0.9][k]
		K.blade(b, at, Vector3(sin(a), cos(a), -0.1 * absf(sin(a))), Vector3(sin(a) * 0.2, 0, 1), s * long, s * 0.46, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "ridge": 0.24})
	K.stone(b, at + Vector3(0, 0, s * 0.1), I, Vector3(0.3, 0.37, 0.24) * s, q.gem, q.metal, "oval")


## The winner's garland: jasmine bound with marigold, a tassel at its foot.
static func _garland(b: Dictionary, q: Dictionary) -> void:
	var white := GearFinish.feather(Color("fff8e4"))
	var path := T.curve([Vector3(-0.07, 0.1, -0.05), Vector3(-0.108, 0.082, 0.02), Vector3(-0.092, 0.024, 0.098), Vector3(-0.042, -0.05, 0.146), Vector3(0, -0.076, 0.156), Vector3(0.042, -0.05, 0.146), Vector3(0.092, 0.024, 0.098), Vector3(0.108, 0.082, 0.02), Vector3(0.07, 0.1, -0.05)], 3)
	var radii := []
	var skin := []
	for k in path.size():
		var bloom := k % 4 in [0, 1]
		radii.append(0.0235 if bloom else 0.0185)
		skin.append(q.bloom if bloom else white)
	K.tube(b, path, radii, skin, 7)
	A.ball(b, Vector3(0, -0.086, 0.162), I, Vector3.ONE * 0.026, [(q.bloom as Color).lightened(0.15), q.bloom, (q.bloom as Color).darkened(0.12)], false, 8, 5)
	for x: float in [-1.0, 0.0, 1.0]:
		K.blade(b, Vector3(x * 0.013, -0.1, 0.162), Vector3(x * 0.2, -1, 0.02), Vector3(0, 0, 1), 0.07 if x == 0.0 else 0.056, 0.022, [white, q.bloom, GearFinish.feather(Color("c81e3c"))], null, {"shape": "tongue", "rows": 4, "ridge": 0.4})


## A collar standing behind the neck in one outline of [param n] flames.
static func _standing(b: Dictionary, q: Dictionary, low: float, tall: float, n: int) -> void:
	K.standing(b, Vector3(0, 0.068, -0.012), I, Vector2(0.096, 0.084), 58, 302, 20, 0.34, func(d: float) -> float:
		var u := (d - 58.0) / 244.0
		var ear := exp(-pow((absf(d - 180.0) - 84.0) / 34.0, 2.0))
		var tooth := 1.0 - absf(fposmod(u * n, 1.0) * 2.0 - 1.0)
		return (low + (tall - low) * ear) * (0.6 + 0.4 * pow(tooth, 1.3)), [q.silk, q.silk2] if q.rank != 1 else [q.second, q.second], q.lining, q.metal, 0.0065, n * 4, 1)


## The naga's hood spread behind the neck, in scales, its ribs of gold.
static func _hood(b: Dictionary, q: Dictionary) -> void:
	var hide := GearFinish.scale(Color("1c7a6a"))
	K.standing(b, Vector3(0, 0.068, -0.012), I, Vector2(0.098, 0.086), 80, 280, 24, 0.4, func(d: float) -> float:
		var u := absf(d - 180.0) / 100.0
		return (0.115 + 0.065 * exp(-pow((u - 0.6) / 0.28, 2.0)) + 0.012 * cos(u * PI * 7.0)) * (0.3 + 0.7 * smoothstep(1.0, 0.82, u)), [hide, hide.lightened(0.12)], q.second, q.metal, 0.0075, 22, 1)


## Courses of naga scales over the breast.
static func _mail(b: Dictionary, q: Dictionary) -> void:
	var hide := GearFinish.scale(Color("1c7a6a"))
	H.shell(b, MID, I, [Vector4(0.03, 0.131, 0.108, 0), Vector4(-0.02, 0.138, 0.117, 0), Vector4(-0.07, 0.136, 0.117, 0), Vector4(-0.07, 0.138, 0.119, 0), Vector4(-0.082, 0.14, 0.121, 0), Vector4(-0.09, 0.137, 0.117, 0)], [hide, hide, hide.darkened(0.15), q.metal, q.edge, q.metal], -80, 80, 12, [], func(d: float) -> float: return 0.05 * exp(-pow(d / 26.0, 2.0)))


## The courtier's gown (khrui): sheer white over crimson, broad borders of gold brocade.
static func _gown(b: Dictionary, q: Dictionary) -> void:
	K.coat(b, MID, I, [Vector3(0.094, 0.084, 0.076), Vector3(0.062, 0.13, 0.104), Vector3(0.0, 0.144, 0.121), Vector3(-0.06, 0.139, 0.121), Vector3(-0.112, 0.133, 0.112), Vector3(-0.165, 0.123, 0.102), Vector3(-0.235, 0.112, 0.09)], 36, 324, [q.second, q.second], [[0.0065, q.metal], [0.02, q.silk], [0.005, q.metal]], {"n": 14})
	K.standing(b, Vector3(0, 0.072, -0.012), I, Vector2(0.092, 0.08), 46, 314, 14, 0.3, func(d: float) -> float: return 0.055 + 0.03 * exp(-pow((absf(d - 180.0) - 88.0) / 40.0, 2.0)), [q.silk], q.silk, q.metal, 0.0065, 20, 1)
	_sangwan(b, q)
	_thapsuang(b, q, Vector3(0, -0.026, 0.134), 0.062)


## The king of blazing mantras: a breastplate of black iron split by fire, a molten heart.
static func _blaze(b: Dictionary, q: Dictionary) -> void:
	K.standing(b, Vector3(0, 0.068, -0.012), I, Vector2(0.096, 0.084), 76, 284, 22, 0.4, func(d: float) -> float:
		var ear := exp(-pow((absf(d - 180.0) - 92.0) / 34.0, 2.0))
		var tooth := 1.0 - absf(fposmod((d - 76.0) / 208.0 * 7.0, 1.0) * 2.0 - 1.0)
		return (0.085 + 0.1 * ear) * (0.5 + 0.5 * pow(tooth, 1.4)), [q.silk, q.second], q.lining, q.metal, 0.006, 28)
	var iron := GearFinish.metal(Color("4a2016"))
	H.shell(b, MID, I, [Vector4(0.06, 0.12, 0.104, 0), Vector4(0.0, 0.14, 0.12, 0), Vector4(-0.06, 0.136, 0.119, 0), Vector4(-0.084, 0.137, 0.12, 0), Vector4(-0.084, 0.139, 0.122, 0), Vector4(-0.096, 0.139, 0.122, 0)], [iron.lightened(0.12), iron, iron.darkened(0.2), iron.darkened(0.2), q.metal, q.metal], -84, 84, 12, [[27, 0.014, 20, 0.034, 0.014]], func(d: float) -> float: return 0.04 * exp(-pow(d / 24.0, 2.0)))
	for x: float in [-1.0, 1.0]:
		for k in 3:
			# Ribs of flame closing on the heart.
			var a := deg_to_rad([44.0, 92.0, 138.0][k])
			var d := Vector3(x * sin(a), cos(a), 0)
			K.blade(b, Vector3(0, -0.012, 0.126) + d * 0.026 - Vector3(0, 0, 0.01 * absf(d.x)), d + Vector3(0, 0, -0.42 * absf(d.x)), Vector3(d.x * 0.5, 0, 1), [0.092, 0.1, 0.082][k], 0.036, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "bend": Vector3(0, 0.3, -0.1), "ridge": 0.24})
	K.fire(b, Vector3(0, -0.04, 0.136), Vector3.UP, Vector3(0, 0, 1), 0.085, 0.046, q.bloom)
	K.stone(b, Vector3(0, -0.018, 0.132), I, Vector3(0.03, 0.033, 0.024), q.gem, q.metal, "round")
	_krongso(b, q, 7, 0.05, "flame", [q.second, q.second], q.metal)


## The thunder fist: a white collar of cloud, a bolt of crystal, sashes adrift.
static func _cloud_chest(b: Dictionary, q: Dictionary) -> void:
	K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.094, 0.082), 44, 316, 20, 0.4, func(d: float) -> float:
		return 0.066 + 0.056 * exp(-pow((absf(d - 180.0) - 92.0) / 30.0, 2.0)) + 0.014 * absf(sin(deg_to_rad(d) * 4.0)), [q.second, q.second], q.silk, q.metal, 0.0065, 36)
	for x: float in [-1.0, 1.0]:
		K.scroll(b, Vector3(x * 0.048, 0.0, 0.12), Vector3(x, 0.3, -0.2).normalized(), Vector3(-x * 0.3, 1, 0).normalized(), 0.03, 1.2, 0.0095, [q.metal, q.edge], 12, 5, 0.05)
		K.scroll(b, Vector3(x * 0.042, -0.062, 0.122), Vector3(x, 0.05, -0.25).normalized(), Vector3(0, -1, 0), 0.02, 1.1, 0.0075, [q.metal, q.edge], 9, 5, 0.04)
		K.sash(b, T.curve([Vector3(x * 0.09, 0.08, -0.08), Vector3(x * 0.18, 0.05, -0.15), Vector3(x * 0.25, -0.06, -0.16), Vector3(x * 0.32, -0.12, -0.2), Vector3(x * 0.4, -0.25, -0.18)], 3), 0.07, 0.11, [q.second, q.second], q.metal, Vector3(x * 0.5, 0, -1), 0.006, 0.05)
	D.bolt(b, Vector3(0, -0.012, 0.13), I, 0.078, q.metal, (q.bloom as Color).lightened(0.2))
	K.stone(b, Vector3(0, 0.052, 0.124), Basis(Vector3.RIGHT, -0.35), Vector3(0.02, 0.026, 0.017), q.gem, q.metal, "kite")


## The tiger's mane over his shoulders: fur in two rows, dark at the root.
static func _mane(b: Dictionary, q: Dictionary) -> void:
	var fur := GearFinish.feather(Color("f4700e"))
	for r in 2:
		var n := 12 - r
		for k in n:
			var a := deg_to_rad(lerpf(28.0, 332.0, (k + 0.5) / n))
			var out := Vector3(sin(a), 0, cos(a))
			var wide := _behind(rad_to_deg(a))
			K.blade(b, Vector3(sin(a) * (0.108 - 0.01 * r + wide.x), 0.062 + 0.026 * r, cos(a) * (0.09 - 0.008 * r + wide.y) - 0.012), out * 0.95 - Vector3.UP * 0.45, out * 0.5 + Vector3.UP * 0.85, 0.105 - 0.012 * r, 0.074, [GearFinish.feather(Color("3a1508")), fur, q.bloom] if r == 0 else [fur, fur, q.bloom], null, {"shape": "flame", "rows": 4, "bend": Vector3(0, -0.22, 0), "ridge": 0.16, "wave": 0.08 * (1 if k % 2 == 0 else -1)})
	K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.092, 0.08), 60, 300, 22, 0.36, func(d: float) -> float:
		var tooth := 1.0 - absf(fposmod((d - 60.0) / 240.0 * 7.0, 1.0) * 2.0 - 1.0)
		return (0.075 + 0.075 * exp(-pow((absf(d - 180.0) - 84.0) / 36.0, 2.0))) * (0.55 + 0.45 * pow(tooth, 1.3)), [q.second, q.second], q.lining, q.metal, 0.0065, 28)


## Black lacquer over the tiger's silk, stripes closing on a jewel between two fangs.
static func _tiger_chest(b: Dictionary, q: Dictionary) -> void:
	_stripes(b, [Vector3(0.0, 0.005, 0.0), Vector3(0.0, -0.045, 0.0), Vector3(0.0, -0.095, 0.0)], 0.137, 0.116, q.second, 0.1)
	var at := Vector3(0, -0.022, 0.13)
	for x: float in [-1.0, 1.0]:
		K.tube(b, T.curve([at + Vector3(x * 0.052, 0.034, -0.012), at + Vector3(x * 0.056, -0.01, 0.0), at + Vector3(x * 0.032, -0.056, 0.006)], 3), K.taper(7, 0.014, 0.6), [q.metal, Color("fff4dc"), Color("fffaf0")], 6)
	_thapsuang(b, q, at, 0.062)


## Tiger stripes tapering in from the sides at each of [param at] (y), on the radii given.
static func _stripes(b: Dictionary, at: Array, rx: float, rz: float, dark: Color, long: float, from := 74.0) -> void:
	for p: Vector3 in at:
		for x: float in [-1.0, 1.0]:
			var pts := []
			for u: float in [0.0, 0.4, 0.75, 1.0]:
				var a := deg_to_rad(from - u * (from - 14.0))
				var half := 0.013 * (1.0 - u) + 0.0004
				var y := p.y - 0.022 * u
				pts.append([Vector3(x * sin(a) * rx, y + half, cos(a) * rz - 0.004), Vector3(x * sin(a) * (rx + 0.002), y, cos(a) * (rz + 0.002) - 0.004), Vector3(x * sin(a) * rx, y - half, cos(a) * rz - 0.004)])
			H.grid(b, pts, [[dark, dark, dark], [dark, dark, dark], [dark, dark, dark], [dark, dark, dark]], Vector3(x * 0.5, 0, 1))


# --- The waist and the hanging silks ---------------------------------------------------------

## The half axes of the hanging silks at a height, [param lift] over the trunks.
static func _at(y: float, lift: float) -> Vector3:
	var u := (0.1 - y)
	var out := 0.42 * minf(u, 0.05) + 0.3 * clampf(u - 0.05, 0.0, 0.12) + 0.14 * maxf(0.0, u - 0.17)
	return Vector3(y, 0.139 + out + lift, 0.113 + out + lift)


## A panel of silk (chai khraeng) hanging round [param deg], [param half] degrees each way,
## down to [param foot], drawn to a point.
static func _fall(b: Dictionary, q: Dictionary, deg: float, half: float, foot: float, lift: float, field: Color, border: Array, point := 0.04, lining: Variant = null) -> void:
	var kick := 0.028 if deg == 0.0 else 0.0  # (room for the knee of a runner)
	var o := {"n": 4 if deg == 0.0 else 2, "hem": func(j: float) -> float: return point * pow(1.0 - absf(j * 2.0 - 1.0), 1.25)}
	if lining is Color:
		o["lining"] = lining
	K.coat(b, Vector3(0, 0, -0.004), I, [_at(0.092, lift), _at(0.045, lift + kick * 0.3), _at(lerpf(0.045, foot, 0.5), lift + kick), _at(foot, lift + 0.012 + kick * 1.3)], deg - half, deg + half, [field, field, field.darkened(0.12)], border if half > 15.5 and deg == 0.0 or q.s < 6 else border.slice(0, 2), o)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var rank: int = q.rank
	_trunks(b, q)
	var foot: float = FALLS[s]
	var gold := _border(q, "second")
	if s >= 2:
		_fall(b, q, 0.0, 17.0 if s < 10 else 20.0, foot, 0.012, q.second if rank != 7 else q.silk, _border(q, "second" if rank != 7 else "silk"), 0.03 if s < 6 else 0.045, q.lining if s >= 10 else null)
		if s >= 6:
			# A narrow tongue of gold cloth over it.
			_fall(b, q, 0.0, 7.0, lerpf(0.05, foot, 0.62), 0.021, q.silk if rank != 7 else q.second, [[0.006, q.metal]], 0.03)
	if s >= 5 and rank != 8:
		for x: float in [-1.0, 1.0]:
			_fall(b, q, x * 86.0, 18.0, foot + 0.05, 0.02, q.second if rank != 7 else q.silk, gold, 0.035)
	match rank:
		0:
			_leaves(b, q, [q.second, q.second], 4, 0.125, 0.105, "petal")
		1:
			_leaves(b, q, [q.bloom, q.second], 5, 0.155, 0.096, "feather")
			_rear(b, q, 0.012)
		2:
			_leaves(b, q, [GearFinish.scale(Color("1c7a6a")), GearFinish.scale(Color("2a9a84"))], 4, 0.115, 0.11, "petal")
			_rear(b, q, 0.012)
			_tails(b, q, 0.16)
		3:
			for x: float in [-1.0, 1.0]:
				_fall(b, q, x * 47.0, 16.0, foot + 0.012, 0.016, q.silk, _border(q, "silk"), 0.045, q.lining)
			_rear(b, q, 0.012, -0.21)
			_tails(b, q, 0.2)
		4:
			for x: float in [-1.0, 1.0]:
				K.fire(b, Vector3(x * 0.15, 0.07, 0.07), Vector3(x * 0.7, -1, 0.3), Vector3(x, 0.3, 0.6), 0.14, 0.075, q.bloom)
			_leaves(b, q, [q.silk, q.second], 4, 0.15, 0.1, "flame")
			_rear(b, q, 0.012)
			_tails(b, q, 0.19)
		5:
			_leaves(b, q, [q.second, q.second], 4, 0.105, 0.115, "petal")
			for x: float in [-1.0, 1.0]:
				K.sash(b, T.curve([Vector3(x * 0.13, 0.08, -0.03), Vector3(x * 0.2, 0.0, -0.06), Vector3(x * 0.24, -0.1, -0.03), Vector3(x * 0.31, -0.2, -0.07)], 3), 0.05, 0.085, [q.silk2, q.silk], q.metal, Vector3(x, 0.1, 0.4), 0.0055, 0.05)
				K.scroll(b, Vector3(x * 0.12, 0.075, 0.09), Vector3(x * 0.8, 0.1, -0.5).normalized(), Vector3(0, 1, 0), 0.026, 1.15, 0.009, [q.metal, q.edge], 10, 5, 0.06)
		6:
			_leaves(b, q, [q.bloom, q.silk, Color(1, 1, 1, (q.silk as Color).a)], 5, 0.135, 0.11, "petal")
			_rear(b, q, 0.012, -0.21)
			_tails(b, q, 0.2)
		7:
			_leaves(b, q, [GearFinish.feather(Color("f4700e")), q.bloom], 5, 0.125, 0.105, "flame")
			_rear(b, q, 0.012)
			_tails(b, q, 0.2)
		8:
			_gown_skirts(b, q)
	if s == 9:
		_tails(b, q, 0.12)
	_girdle(b, q)
	_knot(b, q)


## The boxer's trunks: a leg each side, slit at the hip.
static func _trunks(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var hem: float = HEMS[s]
	for x: float in [-1.0, 1.0]:
		var from := 5.0 if x > 0.0 else 178.5
		K.coat(b, Vector3(0, 0, -0.004), I, [_at(0.1, 0.0), _at(0.05, 0.0), _at(lerpf(0.05, hem, 0.5), 0.0), _at(hem, 0.002)], from, from + 176.5, [q.silk2, q.silk, q.silk, q.deep], _border(q, "silk"), {"n": 10, "sides": s < 6, "folds": 4.0, "deep": 0.005, "lining": q.lining, "hem": func(j: float) -> float: return -0.03 * exp(-pow((j - 0.5) / 0.14, 2.0))})


## Leaves hanging in a ring under the belt, open where the front panel falls.
static func _leaves(b: Dictionary, q: Dictionary, ramp: Array, n: int, long: float, wide: float, shape: String, lift := 0.0) -> void:
	for x: float in [-1.0, 1.0]:
		for k in range(n - 1, -1, -1):
			var u := float(k) / (n - 1)
			var a := deg_to_rad(lerpf(33.0, 150.0, u))
			var out := Vector3(x * sin(a), 0, cos(a))
			K.blade(b, Vector3(x * sin(a) * (0.15 + lift), 0.09, cos(a) * (0.124 + lift) - 0.004), -Vector3.UP + out * 0.6, out + Vector3.UP * 0.5, long * (1.0 - 0.1 * u), wide, ramp, q.metal, {"shape": shape, "rows": 3 if shape == "feather" else 4, "ridge": 0.1, "bend": out * 0.06, "edge": 0.0055})


## Two long silks behind the hips, clear of the robe on his back.
static func _rear(b: Dictionary, q: Dictionary, lift: float, foot := -0.15) -> void:
	for x: float in [-1.0, 1.0]:
		var field: Color = q.silk if q.rank != 1 else q.second
		_fall(b, q, x * 128.0, 21.0, foot, lift, field, _border(q, "silk" if q.rank != 1 else "second"), 0.05, q.lining)


## Flames of gold curling up from the hips.
static func _tails(b: Dictionary, q: Dictionary, long: float) -> void:
	for x: float in [-1.0, 1.0]:
		K.flare(b, Vector3(x * 0.145, 0.085, 0.02), Vector3(x, -0.42, 0.05), Vector3(x * 0.35, 0.3, 1), long, 0.075, [q.second if q.rank != 7 else q.silk], q.metal, q.metal, Vector3(-x * 0.1, 0.78, 0), x, 2)


static func _gown_skirts(b: Dictionary, q: Dictionary) -> void:
	for k in 2:
		var from := 30.0 if k == 0 else 186.0
		K.coat(b, Vector3(0, 0, -0.004), I, [Vector3(0.15, 0.14, 0.114), _at(0.1, 0.012), _at(0.045, 0.014) + Vector3(0, 0, 0.008), _at(-0.08, 0.022) + Vector3(0, 0, 0.03), _at(-0.225, 0.03) + Vector3(0, 0, 0.05)], from, from + 144.0, [q.second, q.second], [[0.0065, q.metal], [0.03, q.silk], [0.005, q.metal]], {"n": 12, "folds": 3.0, "deep": 0.011, "lining": q.bloom.darkened(0.25)})


## The belt and its buckle, a knotted checked sash before that.
## The sash's broad fold behind, over the belt, knotted in the small of the back (and deep
## enough for the bedroll some carry there); a lotus folded of cloth for the great houses.
static func _knot(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var field: Color = q.second if q.rank not in [7, 8] else q.silk
	var edge: Color = q.metal if s >= 3 else field.darkened(0.3)
	var dark := field.darkened(0.16)
	H.shell(b, Vector3(0, 0, -0.004), I, [Vector4(0.176, 0.126, 0.112, 0), Vector4(0.17, 0.142, 0.136, 0), Vector4(0.162, 0.15, 0.148, 0), Vector4(0.162, 0.151, 0.149, 0), Vector4(0.142, 0.16, 0.157, 0), Vector4(0.139, 0.157, 0.154, 0), Vector4(0.118, 0.161, 0.158, 0), Vector4(0.102, 0.157, 0.153, 0), Vector4(0.092, 0.142, 0.124, 0)],
		[edge, edge.lightened(0.15), edge, field, field, dark, field, field, dark], 104, 256, 12)
	for x: float in [-1.0, 1.0]:
		# (Its ends caught in a clasp under the arms.)
		var a := deg_to_rad(104.0)
		K.tube(b, [Vector3(x * sin(a) * 0.136, 0.176, cos(a) * 0.12 - 0.004), Vector3(x * sin(a) * 0.162, 0.14, cos(a) * 0.158 - 0.004), Vector3(x * sin(a) * 0.162, 0.116, cos(a) * 0.158 - 0.004), Vector3(x * sin(a) * 0.144, 0.09, cos(a) * 0.126 - 0.004)], [0.0085], [edge, edge], 5)
	var at := Vector3(0, 0.13, -0.166)
	if s >= 6:
		for k in [-2, 2, -1, 1, 0]:
			var a := deg_to_rad(34.0 * k)
			K.blade(b, at + Vector3(0, -0.012, 0.006), Vector3(sin(a), cos(a), 0.2 * cos(a)), Vector3(0, 0.1, -1), 0.082 - 0.006 * absi(k), 0.05, [q.silk if q.rank not in [7, 8] else q.second, field], edge, {"shape": "petal", "rows": 4, "ridge": 0.12, "edge": 0.005})
	else:
		for x: float in [-1.0, 1.0]:
			K.blade(b, at, Vector3(x, 0.22, 0.1), Vector3(x * 0.2, 0.1, -1), 0.07, 0.052, [field, dark], edge, {"shape": "petal", "rows": 4, "ridge": 0.3, "edge": 0.004})
	A.ball(b, at + Vector3(0, -0.006, -0.006), I, Vector3(0.018, 0.02, 0.014), [edge if s >= 3 else field], false, 7, 4)


static func _girdle(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var cz := -0.004
	if s < 3:
		# The checked cloth (pha khao ma) wound round the waist and knotted.
		var pts := []
		var cols := []
		var outs := []
		for i in 6:
			var line := []
			var tint := []
			var out := []
			for k in 25:
				var a := TAU * k / 24.0
				var u := i / 5.0
				line.append(Vector3(sin(a) * (0.146 + 0.008 * sin(PI * u)), 0.122 - 0.058 * u, cos(a) * (0.119 + 0.008 * sin(PI * u)) + cz))
				tint.append(q.second if (i / 2 + k / 2) % 2 == 0 else (q.silk if s > 0 else Color("7a3a24")))
				out.append(Vector3(sin(a), 0, cos(a)))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		H.grid(b, pts, cols, outs)
		var face := Vector3(0.03, 0.093, 0.124)
		A.ball(b, face, I, Vector3(0.024, 0.021, 0.016), [q.second, q.second, (q.second as Color).darkened(0.2)], false, 7, 4)
		for x: float in [-1.0, 1.0]:
			K.sash(b, [face, face + Vector3(x * 0.016, -0.035, 0.014), face + Vector3(x * 0.03, -0.085, 0.022), face + Vector3(x * 0.034, -0.12, 0.028)], 0.03, 0.044, [q.second, q.second], q.silk if s > 0 else Color("7a3a24"), Vector3(x * 0.2, 0.1, 1), 0.008)
		return
	var r := Vector2(0.142, 0.118)
	H.shell(b, Vector3(0, 0, cz), I, [Vector4(0.126, r.x - 0.002, r.y - 0.002, 0), Vector4(0.119, r.x + 0.011, r.y + 0.011, 0), Vector4(0.111, r.x + 0.006, r.y + 0.006, 0), Vector4(0.111, r.x + 0.005, r.y + 0.005, 0), Vector4(0.077, r.x + 0.008, r.y + 0.008, 0), Vector4(0.077, r.x + 0.009, r.y + 0.009, 0), Vector4(0.069, r.x + 0.015, r.y + 0.015, 0), Vector4(0.062, r.x, r.y, 0)],
		[q.metal, q.edge, q.metal, q.second, q.second, q.metal, q.edge, q.metal], -180, 180, 14)
	var face := Vector3(0, 0.094, 0.129)
	if s < 6:
		K.stone(b, face, I, Vector3(0.026, 0.022, 0.014), q.gem, q.metal, "oval", 0.4)
		return
	K.badge(b, face, I, 0.058 + 0.0014 * s, [q.metal, q.edge], q.gem, 3, "oval")


# --- The shoulders ---------------------------------------------------------------------------

static func _out(side: float, tilt: float) -> Basis:
	return Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, tilt)


## The armband (prajiad) knotted round the arm, its tails flying; a gold armlet over it.
static func _armband(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var along := Basis(Vector3(0.866, 0.5 * side, 0), Vector3(-0.5 * side, 0.866, 0), Vector3.BACK)
	var cuff := Vector3(side * 0.041, -0.078, 0.004)
	var band: Color = q.silk if q.rank not in [6, 7] else q.second
	if s < 3 or s >= 10:
		band = q.second if q.rank not in [7] else q.silk
	A.band(b, cuff, along, Vector2(0.05, 0.053), 0.028, band, 12, 0.006)
	if s >= 3:
		A.band(b, cuff + along.y * 0.021, along, Vector2(0.052, 0.055), 0.012, q.metal, 12, 0.006)
	var knot := cuff + Vector3(side * 0.05, 0.02, -0.012)
	var long := 0.7 if s < 3 else (0.85 if s < 10 else 1.0)
	for k in 2:
		K.sash(b, T.curve([knot, knot + Vector3(side * 0.034, 0.004 + 0.014 * k, -0.026) * long, knot + Vector3(side * (0.068 + 0.02 * k), -0.05, -0.046) * long, knot + Vector3(side * (0.088 + 0.034 * k), -0.115 + 0.02 * k, -0.05) * long], 2), 0.024, 0.038, [band, band], q.metal if s >= 3 else (band.darkened(0.25)), Vector3(side, 0.2, 0.35), 0.004, 0.02)
	A.ball(b, knot, I, Vector3.ONE * 0.013, [q.metal if s >= 3 else band], false, 6, 4)


## Two caps of plate over the shoulder, the lower peering out from under the upper.
static func _cap(b: Dictionary, q: Dictionary, side: float, k: float, over: Array, under: Array, lower := 1) -> void:
	for i in range(lower, 0, -1):
		H.dome(b, Vector3(side * 0.018, -0.032, 0) * i, _out(side, -0.36), Vector3(0.078, 0.072, 0.078) * k * (1.0 - 0.06 * i), 126, 46, -6, under, q.metal, 14.0, 0.16, 11, 2, 0.17, 0.0)
	H.dome(b, Vector3(side * 0.004, 0.0, 0), _out(side, -0.46), Vector3(0.076, 0.071, 0.076) * k, 128, 88, 4, over, q.metal, 14.0, 0.12, 12, 3, 0.14, 0.06)
	K.stone(b, Vector3(side * 0.004, 0, 0) + _out(side, -0.46) * (Vector3(0, 0.4, 0.93) * 0.079 * k), _out(side, -0.86), Vector3(0.014, 0.019, 0.012) * k, q.gem, q.metal, "drop")


## The upswept epaulettes (inthanu), [param n] flames of silk in gold, the inmost greatest.
static func _inthanu(b: Dictionary, q: Dictionary, side: float, n: int, long: float, wide: float, ramp: Array, heart: Variant, buds := 1) -> void:
	for k in n:
		var a := deg_to_rad(44.0 - 27.0 * k)
		K.flare(b, Vector3(side * (0.026 + 0.022 * k), 0.052 - 0.024 * k, -0.026 + 0.026 * k), Vector3(side * cos(a), sin(a), -0.14), Vector3(side * 0.34, 0.28, 1), long * (1.0 - 0.2 * k), wide * (1.0 - 0.1 * k), ramp, q.metal, heart, Vector3(-side * 0.26, 0.46 + 0.1 * k, 0), side, buds if k == 0 else 0, 0.008, true)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var gold := [q.edge, q.metal, (q.metal as Color).darkened(0.16)]
	var cloth := [q.silk2, q.silk, q.deep]
	_armband(b, q, side)
	match int(q.rank):
		0:
			_cap(b, q, side, 1.34, gold, [q.second, q.second], 1)
			_inthanu(b, q, side, 3, 0.235, 0.1, cloth, q.metal)
		1:
			for k in 6:
				# A swan's folded wing down the arm.
				var a := deg_to_rad(lerpf(-100.0, 100.0, (k + 0.5) / 6.0))
				var out := _out(side, 0.0) * Vector3(sin(a), 0, cos(a))
				K.blade(b, Vector3(side * 0.014, 0.004, 0) + out * 0.064, out * 0.66 - Vector3.UP, out + Vector3.UP * 0.6, 0.12, 0.08, [q.bloom, q.second], q.metal, {"rows": 4, "bend": Vector3(side * 0.05, -0.1, 0), "ridge": 0.12})
			_cap(b, q, side, 1.36, [q.silk2, q.silk], [], 0)
			for k in 4:
				var u := k / 3.0
				var a := deg_to_rad(lerpf(70.0, 4.0, u))
				K.blade(b, Vector3(side * (0.02 + 0.035 * u), 0.054 - 0.035 * u, -0.04 + 0.018 * k), Vector3(side * cos(a), sin(a), -0.2), Vector3(side * 0.3, 0.3, 1), 0.25 * (1.0 - 0.4 * u), 0.09, [q.bloom, q.second, q.second], q.metal, {"rows": 5, "bend": Vector3(-side * 0.12, 0.26, 0), "ridge": 0.18, "edge": 0.007, "back": true})
		2:
			var hide := GearFinish.scale(Color("1c7a6a"))
			_cap(b, q, side, 1.36, [hide.lightened(0.14), hide, hide.darkened(0.1)], [q.silk, q.silk], 1)
			_naga(b, q, side)
		3:
			_cap(b, q, side, 1.46, gold, cloth, 2)
			_inthanu(b, q, side, 3, 0.29, 0.115, [q.second, q.second], q.metal, 2)
			K.flare(b, Vector3(side * 0.03, 0.06, -0.06), Vector3(side * 0.42, 1, -0.4), Vector3(side * 0.4, 0.2, 1), 0.23, 0.09, cloth, q.metal, null, Vector3(-side * 0.16, 0.12, -0.1), side, 1, 0.007, true)
		8:
			K.sleeve(b, side, 0.058, 0.098, 0.15, [q.second, q.second], [[0.0065, q.metal], [0.024, q.silk], [0.005, q.metal]], q.lining)
			_cap(b, q, side, 1.3, gold, [q.silk, q.silk], 1)
			for k in 9:
				# A fringe of bullion.
				var a := deg_to_rad(lerpf(-100.0, 100.0, (k + 0.5) / 9.0))
				var out := _out(side, 0.0) * Vector3(sin(a), 0, cos(a))
				K.blade(b, Vector3(side * 0.02, -0.022, 0) + out * 0.092, out * 0.25 - Vector3.UP, out, 0.052, 0.024, [q.metal, q.edge], null, {"shape": "tongue", "rows": 3, "ridge": 0.5})
		4:
			var iron := GearFinish.metal(Color("4a2016"))
			_cap(b, q, side, 1.44, [iron.lightened(0.2), iron, iron.darkened(0.2)], [iron, iron.darkened(0.2)], 1)
			for k in 2:
				K.fire(b, Vector3(side * (0.05 + 0.03 * k), 0.05 - 0.02 * k, -0.035), Vector3(side * (0.55 + 0.3 * k), 1, -0.1), Vector3(side * 0.3, 0.1, 1), 0.25 - 0.05 * k, 0.1, q.bloom, 0.1)
			_inthanu(b, q, side, 3, 0.27, 0.105, [q.silk, q.silk, q.second], q.second)
		5:
			_cap(b, q, side, 1.3, [q.silk2, q.silk], [q.second, q.second], 1)
			for k in 3:
				# Cloud rolling up off the shoulder.
				var r: float = [0.062, 0.046, 0.034][k]
				var a := deg_to_rad([62.0, 24.0, -8.0][k])
				K.scroll(b, Vector3(side * (0.02 + 0.02 * k), 0.05 - 0.022 * k, -0.01 + 0.03 * k), Vector3(side * cos(a), sin(a), 0.1).normalized(), Vector3(-side * sin(a), cos(a), 0).normalized(), r, 1.25, r * 0.36, [q.metal, q.second, q.edge], 13, 6, r * 1.3)
			K.flare(b, Vector3(side * 0.03, 0.055, -0.05), Vector3(side * 0.7, 0.8, -0.3), Vector3(side * 0.4, 0.2, 1), 0.26, 0.1, [GearFinish.gem(q.gem).darkened(0.25), GearFinish.gem(q.gem)], q.metal, null, Vector3(-side * 0.2, 0.36, 0), side, 1, 0.007, true)
		6:
			var white := Color(1, 1, 1, (q.silk as Color).a)
			for k in 5:
				# Lotus petals closing over the arm.
				var a := deg_to_rad(lerpf(-84.0, 60.0, k / 4.0)) * side
				var out := _out(side, 0.0) * Vector3(sin(a), 0, cos(a))
				K.blade(b, Vector3(side * 0.01, 0.016, 0) + out * 0.058, out * 0.95 - Vector3.UP * 0.6, out * 0.6 + Vector3.UP, 0.125, 0.112, [q.bloom, q.silk, white], q.metal, {"shape": "petal", "rows": 5, "bend": Vector3(side * 0.04, -0.24, 0), "ridge": 0.12, "edge": 0.0055})
			_cap(b, q, side, 1.14, [q.second, q.second], [], 0)
			_inthanu(b, q, side, 2, 0.29, 0.115, [q.silk, white], q.metal, 1)
		7:
			_tiger_guard(b, q, side)
		_:
			_pauldron_plain(b, q, side, gold, cloth)


static func _pauldron_plain(b: Dictionary, q: Dictionary, side: float, gold: Array, cloth: Array) -> void:
	var s: int = q.s
	if s < 2:
		return
	if s < 6:
		# A padded cap of satin edged in metal, a tassel of cord over the arm.
		H.dome(b, Vector3(side * 0.004, 0.0, 0), _out(side, -0.5), Vector3(0.084, 0.078, 0.084) * (1.0 + 0.035 * (s - 2)), 126, 88, 10, cloth, q.metal if s >= 3 else q.second, 12.0, 0.1, 11, 3, 0.18)
		if s >= 4:
			K.stone(b, Vector3(side * 0.066, 0.052, 0), _out(side, -0.75), Vector3(0.014, 0.018, 0.012), q.gem, q.metal, "drop")
		if s >= 5:
			K.flare(b, Vector3(side * 0.03, 0.055, 0.0), Vector3(side * 0.8, 0.62, -0.1), Vector3(side * 0.34, 0.3, 1), 0.12, 0.07, [q.metal, q.edge], null, null, Vector3(-side * 0.2, 0.42, 0), side, 0)
		return
	_cap(b, q, side, 1.14 + 0.03 * (s - 6), gold, cloth, 1)
	_inthanu(b, q, side, 1 if s < 8 else 2, 0.15 + 0.014 * (s - 6), 0.084, cloth, q.metal if s >= 8 else null)


## A naga reared on the shoulder, its crest over his ear.
static func _naga(b: Dictionary, q: Dictionary, side: float) -> void:
	var hide := GearFinish.scale(Color("1f8a78"))
	var path := T.curve([Vector3(side * 0.1, -0.03, -0.085), Vector3(side * 0.035, 0.05, -0.085), Vector3(side * 0.07, 0.105, -0.055), Vector3(side * 0.118, 0.11, -0.012)], 3)
	var look := Basis(Vector3.UP, side * 0.72) * Basis(Vector3.RIGHT, 0.1)
	K.serpent(b, path, [0.022, 0.03, 0.035, 0.038, 0.039, 0.039, 0.038, 0.037, 0.036, 0.035], [hide.darkened(0.2), hide, hide], q.metal, q.metal, func(i: int) -> Vector3: return Vector3(side * 0.6, -1.0, 0.2) if i < 4 else Vector3(side * 0.3, -0.6, 0.7), 0, 1.3, 7)
	K.naga(b, (path[-1] as Vector3) + look * Vector3(0, 0.012, 0.03), look, 0.152, {"hide": hide, "belly": q.metal, "crest": q.silk, "rim": q.metal, "gem": q.gem})


## The tiger biting down on the shoulder, flames of gold behind its ears.
static func _tiger_guard(b: Dictionary, q: Dictionary, side: float) -> void:
	_cap(b, q, side, 1.3, [q.second, q.second], [q.silk, q.silk], 1)
	K.flare(b, Vector3(side * 0.03, 0.05, -0.055), Vector3(side * 0.62, 0.9, -0.3), Vector3(side * 0.4, 0.2, 1), 0.3, 0.12, [q.second, q.second], q.metal, q.metal, Vector3(-side * 0.22, 0.34, 0), side, 2, 0.008, true)
	K.tiger(b, Vector3(side * 0.092, 0.05, 0.03), Basis(Vector3.UP, side * 0.72) * Basis(Vector3.RIGHT, -0.05), 0.215, _cat(q))


static func _cat(q: Dictionary) -> Dictionary:
	return {"fur": GearFinish.feather(Color("f8780f")), "stripe": q.second, "cream": q.bloom, "gem": Color("7dff5a"), "rim": q.metal}


# --- The head --------------------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	match int(q.rank):
		0:
			_mongkhon(b, q)
			_kabang(b, q, 0.16, 7, 112.0)
			_earwing(b, q, 0.2, 2)
			_flowers(b, q)
		1:
			_mongkhon(b, q)
			for k in 9:
				# A swan's tail fanned over the crown.
				var x := (k - 4) / 4.0
				var a := x * 0.98
				K.blade(b, MON + LEAN * Vector3(x * 0.075, 0.085 - 0.02 * absf(x), -0.03 - 0.02 * absf(x)), LEAN * Vector3(sin(a), cos(a), -0.12), Vector3(x * 0.2, 0.1, 1), 0.25 - 0.075 * absf(x), 0.066, [q.bloom, q.second, q.second], q.metal, {"rows": 5, "ridge": 0.14, "edge": 0.0055})
			_kabang(b, q, 0.12, 5, 104.0)
			_earwing(b, q, 0.2, 2, [q.bloom, q.second])
		2:
			_mongkhon(b, q)
			_kabang(b, q, 0.14, 7, 112.0)
			_naga_crown(b, q)
			_earwing(b, q, 0.17, 1)
		3:
			_mongkhon(b, q)
			_kabang(b, q, 0.17, 7, 116.0)
			_chada(b, q, 4, 0.32, [q.silk, q.silk])
			_earwing(b, q, 0.26, 2)
			_aureole(b, q, 0.145)
		8:
			_lomphok(b, q)
		4:
			_fire_crown(b, q)
		5:
			_cloud_crown(b, q)
		6:
			_mongkhon(b, q)
			_lotus(b, q)
			_chada(b, q, 5, 0.36, [q.silk, q.silk])
			_earwing(b, q, 0.27, 2, [q.silk, Color(1, 1, 1, (q.silk as Color).a)])
			_halo(b, q)
		7:
			_tiger_crown(b, q)
		_:
			_mongkhon(b, q)
			if s in [3, 4, 5]:
				_flowers(b, q, s == 5)
				if s >= 4:
					K.blade(b, MON + LEAN * Vector3(0, 0.004, HEAD.y + 0.012), LEAN * Vector3(0, 1, 0.1), LEAN * Vector3(0, 0, 1), 0.075 + 0.02 * (s - 4), 0.06, [q.silk, q.silk], q.metal, {"shape": "flame", "rows": 5, "ridge": 0.2})
					K.stone(b, MON + LEAN * Vector3(0, 0.014, HEAD.y + 0.02), LEAN, Vector3(0.014, 0.018, 0.012), q.gem, q.metal, "drop")
			elif s >= 6:
				_kabang(b, q, 0.085 + 0.012 * (s - 6), 5, 84.0 if s < 9 else 104.0)
				_earwing(b, q, 0.12 + 0.012 * (s - 6), 1 if s < 8 else 2)
				if s == 9:
					_flowers(b, q)


## The headband (mongkhon): a ring of twisted cord, its tail hanging behind.
static func _mongkhon(b: Dictionary, q: Dictionary) -> void:
	# (Deep behind: it holds every head of hair, the curls too.)
	var s: int = q.s
	var deep := MON - LEAN * Vector3(0, 0, 0.024)
	var r := Vector2(0.189, 0.201)
	if s < 10:
		var one: Color = q.second if s < 6 else q.metal
		var two: Color = (q.silk as Color) if s >= 1 else (q.second as Color).darkened(0.2)
		var thick := 0.0125 + 0.0008 * minf(s, 6.0)
		A.rope(b, A.loop(deep, LEAN, r + Vector2(0.004, 0.004), 30), thick, one, two if s < 6 else (q.metal as Color).darkened(0.18), 5)
	else:
		H.shell(b, deep, LEAN, [Vector4(0.026, r.x, r.y, 0), Vector4(0.02, r.x + 0.013, r.y + 0.013, 0), Vector4(0.012, r.x + 0.007, r.y + 0.007, 0), Vector4(0.012, r.x + 0.006, r.y + 0.006, 0), Vector4(-0.012, r.x + 0.006, r.y + 0.006, 0), Vector4(-0.012, r.x + 0.007, r.y + 0.007, 0), Vector4(-0.02, r.x + 0.013, r.y + 0.013, 0), Vector4(-0.026, r.x, r.y, 0)],
			[q.metal, q.edge, q.metal, q.silk if q.rank != 6 else q.second, q.silk if q.rank != 6 else q.second, q.metal, q.edge, q.metal], -180, 180, 18)
	var nape := deep + LEAN * Vector3(0, 0, -r.y - 0.006)
	K.tube(b, T.curve([nape, nape + Vector3(0, 0.022, -0.03), nape + Vector3(0, -0.04, -0.05), nape + Vector3(0, -0.11, -0.042)], 2), [0.012], [q.second if s < 6 else q.metal], 5)
	K.blade(b, nape + Vector3(0, -0.1, -0.042), Vector3(0, -1, 0.05), Vector3(0, 0, -1), 0.075, 0.034, [q.metal if s >= 3 else q.second, q.silk, q.silk], null, {"shape": "tongue", "rows": 3, "ridge": 0.3})


## The front of a crown (kabang): a wall of [param n] flames over [param span] degrees each
## way, tallest at the brow, a stone set in it.
static func _kabang(b: Dictionary, q: Dictionary, tall: float, n: int, span: float, ramp := []) -> void:
	var at := MON + LEAN * Vector3(0, 0.012 if q.s < 10 else 0.02, 0)
	var step := span * 2.0 / n
	var iron := not ramp.is_empty()
	var skin: Array = ramp if iron else [(q.metal as Color).darkened(0.1), q.metal]
	var wall := HEAD + Vector2(0.002, 0.002)
	K.standing(b, at, LEAN, wall, -span, span, 9, 0.1, func(d: float) -> float:
		var near := 1.0 - absf(fposmod(d / step + 0.5, 1.0) * 2.0 - 1.0)
		return tall * (0.42 + 0.58 * pow(cos(deg_to_rad(d * 90.0 / (span * 1.12))), 1.2)) * (0.26 + 0.74 * pow(near, 1.6)), skin, q.lining, q.metal if iron else q.edge, 0.006, n * 4, 1)
	for k in n:
		var x := k - (n - 1) * 0.5
		var a := deg_to_rad(x * step)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		var l := tall * (0.42 + 0.58 * pow(maxf(cos(a * 90.0 / (span * 1.12)), 0.0), 1.2))
		K.blade(b, at + LEAN * Vector3(sin(a) * (HEAD.x + 0.006), 0.002, cos(a) * (HEAD.y + 0.006)), LEAN * Vector3.UP + out * 0.2, out, l * 0.8, minf(l * 0.42, 0.06), [q.metal, q.edge] if iron else [q.silk, q.silk2], null if iron else q.edge, {"shape": "flame", "rows": 4, "ridge": 0.2, "edge": 0.0045})
	K.stone(b, at + LEAN * Vector3(0, tall * 0.13, HEAD.y + 0.02), LEAN, Vector3(0.12, 0.155, 0.1) * minf(tall, 0.16) + Vector3(0.006, 0.008, 0.004), q.gem, q.metal, "drop")


## The ear flames of a crown (kanchiak chon), swept up and back like wings.
static func _earwing(b: Dictionary, q: Dictionary, long: float, n: int, ramp := []) -> void:
	var skin: Array = ramp if not ramp.is_empty() else [q.second if q.rank != 7 else q.silk]
	for x: float in [-1.0, 1.0]:
		var root := MON + LEAN * Vector3(x * (HEAD.x + 0.012), 0.004, 0.022)
		for k in range(n - 1, -1, -1):
			K.flare(b, root + LEAN * Vector3(x * 0.002 * (n - k), 0.0, -0.03 * k), Vector3(x * (0.36 + 0.16 * k), 0.95 - 0.3 * k, -0.42 - 0.24 * k), Vector3(x * 0.72, 0.1, 0.72), long * (1.0 - 0.17 * k), 0.084 - 0.006 * k, skin if k % 2 == 0 else [q.silk, q.silk], q.metal, q.metal if k == 0 else null, Vector3(-x * 0.05, 0.12, -0.2), x, 1 if k == 0 else 0, 0.0058)
		K.stone(b, root + Vector3(x * 0.008, 0.002, 0.012), Basis(Vector3.UP, x * 0.8), Vector3(0.019, 0.019, 0.014), q.gem, q.metal, "round")


## Flowers over the ear and their tassel; [param both] sides, or his left alone.
static func _flowers(b: Dictionary, q: Dictionary, both := true) -> void:
	var white := GearFinish.feather(Color("fff8e4"))
	for x: float in [-1.0, 1.0] if both else [1.0]:
		var face := Basis(Vector3.UP, x * 1.05)
		var ear := MON + LEAN * Vector3(x * (HEAD.x + 0.01), -0.016, 0.06)
		for k in 3:
			A.ball(b, ear + face * Vector3([-0.02, 0.02, 0.0][k], [0.006, 0.006, -0.018][k], 0.004), face, Vector3(0.021, 0.021, 0.015), [(q.bloom as Color).lightened(0.2), q.bloom] if k < 2 else [white], false, 7, 4)
		K.blade(b, ear + face * Vector3(0, -0.028, 0.004), Vector3(x * 0.06, -1, 0.0), face * Vector3(0, 0, 1), 0.085, 0.026, [white, q.bloom, GearFinish.feather(Color("c81e3c"))], null, {"shape": "tongue", "rows": 4, "ridge": 0.4})


## The spire (chada): [param n] tiers drawn up into a point [param tall] over the crown.
static func _chada(b: Dictionary, q: Dictionary, n: int, tall: float, cloth: Array) -> void:
	var foot := MON + LEAN * Vector3(0, 0.075, -0.012)
	var rows := [[tall, 0.0, q.edge], [tall * 0.8, 0.008, q.metal], [tall * 0.64, 0.016, q.metal]]
	for k in n:
		var u := (k + 1.0) / n
		var y := tall * 0.64 * (1.0 - u * u * 0.4 - u * 0.6) + 0.002
		var top := tall * 0.64 * (1.0 - pow(float(k) / n, 2.0) * 0.4 - float(k) / n * 0.6)
		var r := 0.022 + 0.108 * pow(u, 1.25)
		rows.append_array([[top, r * 0.62 + 0.004, cloth[0]], [y + 0.016, r * 0.93, cloth[-1]], [y + 0.016, r + 0.002, q.metal], [y + 0.007, r + 0.012, q.edge], [y, r, q.metal]])
	K.lathe(b, foot, LEAN, rows, 10)
	K.stone(b, foot + LEAN * Vector3(0, tall * 0.16, 0.098), LEAN * Basis(Vector3.RIGHT, -0.45), Vector3(0.017, 0.022, 0.014), q.gem, q.metal, "drop")


## Flames of light in a ring behind the king's spire.
static func _aureole(b: Dictionary, q: Dictionary, r: float) -> void:
	var c := MON + LEAN * Vector3(0, 0.215, -0.1)
	H.arc(b, c, LEAN, r, 0.018, 0.008, -138.0, 138.0, q.metal, 22)
	for k in 9:
		var a := deg_to_rad(-120.0 + 30.0 * k)
		var d := LEAN * Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * (r + 0.004), d, LEAN * Vector3(0, 0, 1), 0.085 if k % 2 == 0 else 0.06, 0.044, [q.second, q.second] if k % 2 == 0 else [q.metal, q.edge], q.metal if k % 2 == 0 else null, {"shape": "flame", "rows": 4, "ridge": 0.2, "edge": 0.0045})


## The naga reared out of the crown, its hood spread behind its head.
static func _naga_crown(b: Dictionary, q: Dictionary) -> void:
	var hide := GearFinish.scale(Color("1f8a78"))
	var neck := MON + LEAN * Vector3(0, 0.205, -0.03)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var a := x * deg_to_rad(22.0 + 34.0 * k)
			K.blade(b, neck + LEAN * Vector3(x * 0.012, 0.0 - 0.016 * k, -0.016 - 0.008 * k), LEAN * Vector3(sin(a), cos(a), -0.12), LEAN * Vector3(-x * 0.2, 0, 1), 0.2 - 0.034 * k, 0.1, [hide.darkened(0.15), hide, hide.lightened(0.12)], q.metal, {"shape": "petal", "rows": 5, "ridge": -0.12, "edge": 0.006})
	var path := T.curve([MON + LEAN * Vector3(0, 0.09, -0.11), MON + LEAN * Vector3(0, 0.17, -0.05), MON + LEAN * Vector3(0, 0.235, 0.0), MON + LEAN * Vector3(0, 0.262, 0.045)], 3)
	K.serpent(b, path, [0.03, 0.036, 0.04, 0.042, 0.043, 0.043, 0.042, 0.041, 0.04, 0.038], [hide.darkened(0.2), hide, hide], q.metal, q.metal, func(_i: int) -> Vector3: return LEAN * Vector3(0, -0.7, 0.7), 0, 1.3, 8)
	K.naga(b, (path[-1] as Vector3) + LEAN * Vector3(0, 0.012, 0.03), LEAN * Basis(Vector3.RIGHT, 0.2), 0.178, {"hide": hide, "belly": q.metal, "crest": q.silk, "rim": q.metal, "gem": q.gem})


## The courtier's tall white hat (lomphok), gold leaf round its foot, a tier for each honour.
static func _lomphok(b: Dictionary, q: Dictionary) -> void:
	# (Deep behind, to hold a head of curls.)
	var at := MON - LEAN * Vector3(0, 0, 0.026)
	var foot := MON - LEAN * Vector3(0, 0, 0.008)
	var r := Vector2(0.194, 0.207)
	var rows := [[0.45, 0.0, q.edge], [0.4, 0.011, q.metal], [0.38, 0.021, q.edge], [0.37, 0.016, q.metal]]
	for k in 3:
		var y := 0.37 - 0.098 * k
		var wide := 0.018 + 0.034 * k
		rows.append_array([[y, wide, q.second], [y - 0.05, wide + 0.015, q.second], [y - 0.079, wide + 0.03, q.second], [y - 0.079, wide + 0.032, q.metal], [y - 0.09, wide + 0.041, q.edge], [y - 0.098, wide + 0.034, q.metal]])
	K.lathe(b, foot, LEAN, rows, 14)
	H.shell(b, at, LEAN, [Vector4(0.092, 0.112, 0.118, 0), Vector4(0.086, 0.158, 0.168, 0), Vector4(0.06, r.x - 0.005, r.y - 0.005, 0), Vector4(0.026, r.x, r.y, 0), Vector4(0.026, r.x + 0.008, r.y + 0.008, 0), Vector4(0.018, r.x + 0.002, r.y + 0.002, 0), Vector4(0.018, r.x + 0.001, r.y + 0.001, 0), Vector4(-0.012, r.x + 0.001, r.y + 0.001, 0), Vector4(-0.012, r.x + 0.002, r.y + 0.002, 0), Vector4(-0.02, r.x + 0.009, r.y + 0.009, 0), Vector4(-0.026, r.x - 0.004, r.y - 0.004, 0)],
		[q.second, q.second, q.second, q.second, q.edge, q.metal, q.silk, q.silk, q.metal, q.edge, q.metal], -180, 180, 18)
	for k in 9:
		var x := k - 4.0
		var a := deg_to_rad(x * 40.0)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		K.blade(b, at + LEAN * Vector3(sin(a) * (r.x + 0.002), 0.016, cos(a) * (r.y + 0.002)), LEAN * Vector3.UP - out * 0.18, out, 0.13 if k == 4 else 0.085, 0.07 if k == 4 else 0.055, [q.metal, q.edge], null, {"shape": "petal", "rows": 4, "ridge": 0.2, "bend": out * 0.12})
	K.stone(b, at + LEAN * Vector3(0, 0.03, r.y + 0.018), LEAN, Vector3(0.024, 0.03, 0.018), q.gem, q.metal, "drop")
	_flowers(b, q, false)


## A crown of black iron on fire: tongues of flame behind its teeth, swept like hair.
static func _fire_crown(b: Dictionary, q: Dictionary) -> void:
	_mongkhon(b, q)
	for k in 7:
		var x := (k - 3) / 3.0
		var a := x * 0.72
		K.fire(b, MON + LEAN * Vector3(x * 0.12, 0.05 - 0.02 * absf(x), -0.02 - 0.05 * (1.0 - absf(x))), LEAN * Vector3(sin(a), cos(a), -0.4 + 0.1 * absf(x)), Vector3(x * 0.2, 0.2, 1), 0.33 - 0.1 * absf(x), 0.13, q.bloom, 0.12 * (1.0 if k % 2 == 0 else -1.0))
	_kabang(b, q, 0.17, 5, 112.0, [q.silk, q.silk, q.second])
	for x: float in [-1.0, 1.0]:
		K.flare(b, MON + LEAN * Vector3(x * (HEAD.x + 0.012), 0.004, 0.02), Vector3(x * 0.62, 0.85, -0.25), Vector3(x * 0.6, 0.1, 0.8), 0.27, 0.1, [q.silk, q.silk, q.second], q.metal, q.metal, Vector3(-x * 0.2, 0.3, -0.1), x, 2, 0.0065)
		K.stone(b, MON + LEAN * Vector3(x * (HEAD.x + 0.02), 0.004, 0.034), Basis(Vector3.UP, x * 0.8), Vector3(0.019, 0.019, 0.014), q.gem, q.metal, "round")


## The thunder's crown: white cloud curling from the brow, a crystal, bolts for ear flames.
static func _cloud_crown(b: Dictionary, q: Dictionary) -> void:
	_mongkhon(b, q)
	K.standing(b, MON + LEAN * Vector3(0, 0.02, 0), LEAN, HEAD + Vector2(0.002, 0.002), -150, 150, 9, 0.1, func(d: float) -> float:
		return 0.022 + (0.062 * pow(maxf(0.0, cos(deg_to_rad(d * 0.62))), 2.0) + 0.02) * (0.3 + 0.7 * pow(absf(cos(deg_to_rad(d * 4.5))), 0.55)), [q.silk, q.silk2], q.second, q.edge, 0.0065, 40, 1)
	var brow := MON + LEAN * Vector3(0, 0.02, HEAD.y + 0.006)
	for x: float in [-1.0, 1.0]:
		K.scroll(b, brow + LEAN * Vector3(x * 0.052, 0.008, -0.01), LEAN * Vector3(x, 0.12, -0.32).normalized(), LEAN * Vector3(0, 1, 0), 0.04, 1.25, 0.013, [q.metal, q.second, q.edge], 13, 6, 0.04)
		K.scroll(b, brow + LEAN * Vector3(x * 0.128, 0.004, -0.075), LEAN * Vector3(x * 0.62, 0.12, -0.8).normalized(), LEAN * Vector3(0, 1, 0), 0.03, 1.2, 0.011, [q.metal, q.second, q.edge], 11, 5, 0.03)
		K.flare(b, MON + LEAN * Vector3(x * (HEAD.x + 0.012), 0.0, 0.01), Vector3(x * 0.42, 0.95, -0.42), Vector3(x * 0.72, 0.1, 0.72), 0.25, 0.088, [q.second, GearFinish.brocade(Color("bfe4ff"))], q.metal, GearFinish.gem(q.gem), Vector3(-x * 0.05, 0.12, -0.2), x, 2, 0.006)
	K.crystal(b, brow + LEAN * Vector3(0, -0.012, 0.012), LEAN * Vector3(0, 1, 0.06), 0.25, 0.075, q.gem, 0.38)
	K.badge(b, brow + LEAN * Vector3(0, 0.01, 0.018), LEAN, 0.055, [q.metal, q.edge], q.gem, 2, "kite")


## Lotus petals of pearl standing round the thep's crown.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	var white := Color(1, 1, 1, (q.silk as Color).a)
	for r in 2:
		for k in 7:
			var a := deg_to_rad((k - 3.0 + 0.5 * r) * 40.0)
			if r == 1 and k == 6:
				continue
			var out := LEAN * Vector3(sin(a), 0, cos(a))
			var tall := (0.15 if r == 0 else 0.12) - 0.045 * absf(sin(a * 0.5))
			K.blade(b, MON + LEAN * Vector3(sin(a) * (HEAD.x + 0.006 - 0.01 * r), 0.016, cos(a) * (HEAD.y + 0.006 - 0.01 * r)), LEAN * Vector3.UP + out * 0.22, out, tall, 0.1, [q.bloom, q.silk, white] if r == 0 else [q.second, q.second], q.metal, {"shape": "petal", "rows": 5, "ridge": 0.14, "bend": out * 0.12, "edge": 0.0055})
	K.stone(b, MON + LEAN * Vector3(0, 0.034, HEAD.y + 0.026), LEAN, Vector3(0.024, 0.031, 0.02), q.gem, q.metal, "drop")


## The thep's halo: a disc of rays behind the head, white gold and pearl.
static func _halo(b: Dictionary, q: Dictionary) -> void:
	var c := MON + LEAN * Vector3(0, 0.14, -0.15)
	var white := Color(1, 1, 1, (q.silk as Color).a)
	H.arc(b, c, LEAN, 0.215, 0.026, 0.01, -132.0, 132.0, q.metal, 26)
	for k in 9:
		var a := deg_to_rad(-120.0 + 30.0 * k)
		var d := LEAN * Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * 0.222, d, LEAN * Vector3(0, 0, 1), 0.1 if k % 2 == 1 else 0.066, 0.046, [q.silk, white] if k % 2 == 1 else [q.metal, q.edge], q.metal if k % 2 == 1 else null, {"shape": "petal" if k % 2 == 1 else "flame", "rows": 4, "ridge": 0.18, "edge": 0.0045})


## The tiger's own head for a crown, over a band of gold and black, fire behind its ears.
static func _tiger_crown(b: Dictionary, q: Dictionary) -> void:
	_mongkhon(b, q)
	var fur := GearFinish.feather(Color("f8780f"))
	for k in 9:
		# The mane falling back over the hair.
		var x := (k - 4) / 4.0
		var a := x * 1.75
		var out := LEAN * Vector3(sin(a), 0.0, -cos(a))
		K.blade(b, MON + LEAN * Vector3(sin(a) * 0.1, 0.165, -cos(a) * 0.09), out - Vector3.UP * 0.62, Vector3.UP + out * 0.9, 0.24, 0.125, [fur, fur, q.second], null, {"shape": "flame", "rows": 5, "bend": out * 0.16, "ridge": 0.16})
	K.tiger(b, MON + LEAN * Vector3(0, 0.122, 0.055), LEAN * Basis(Vector3.RIGHT, 0.1), 0.31, _cat(q), false)
	for x: float in [-1.0, 1.0]:
		for k in 2:
			K.flare(b, MON + LEAN * Vector3(x * (HEAD.x + 0.01), 0.004, 0.016 - 0.04 * k), Vector3(x * (0.5 + 0.22 * k), 0.9 - 0.3 * k, -0.35 - 0.2 * k), Vector3(x * 0.7, 0.1, 0.75), 0.26 - 0.05 * k, 0.1, [q.second, q.second] if k == 0 else [q.silk, q.silk], q.metal, q.metal if k == 0 else null, Vector3(-x * 0.12, 0.2, -0.1), x, 2 - k, 0.0065)
		K.stone(b, MON + LEAN * Vector3(x * (HEAD.x + 0.02), 0.004, 0.034), Basis(Vector3.UP, x * 0.8), Vector3(0.02, 0.02, 0.015), q.gem, q.metal, "round")


# --- The legs ---------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	# The shins bound in cloth.
	var wrap: Color = q.second if q.rank != 7 else q.silk
	H.shell(b, Vector3.ZERO, I, [Vector4(-0.004, 0.06, 0.063, 0), Vector4(-0.024, 0.065, 0.069, 0), Vector4(-0.044, 0.059, 0.064, 0), Vector4(-0.064, 0.063, 0.068, 0), Vector4(-0.086, 0.057, 0.064, 0), Vector4(-0.112, 0.06, 0.068, 0)], [wrap, wrap, wrap.darkened(0.14), wrap, wrap.darkened(0.14), wrap], -180, 180, 11)
	if s < 3:
		A.band(b, Vector3(0, -0.004, 0), I, Vector2(0.061, 0.064), 0.02, q.silk, 11, 0.006)
		if s >= 1:
			A.band(b, Vector3(0, -0.104, 0.002), I, Vector2(0.061, 0.068), 0.012, q.metal if s >= 2 else q.silk, 11, 0.006)
		return
	# The hem of the breeches, its points turned up (choeng ngon), and the anklets.
	K.coat(b, Vector3.ZERO, I, [Vector3(0.03, 0.066, 0.07), Vector3(-0.018, 0.083, 0.088)], 0, 360, [q.silk, q.silk], [[0.0065, q.metal], [0.012, q.second]] if s >= 6 else [[0.0065, q.metal]], {"n": 11, "sides": false})
	var y := -0.092 if s < 6 else -0.08
	H.shell(b, Vector3(0, 0, 0.002), I, [Vector4(y, 0.06, 0.066, 0), Vector4(y - 0.008, 0.07, 0.076, 0), Vector4(-0.101, 0.068, 0.075, 0), Vector4(-0.116, 0.061, 0.068, 0)], [q.metal, q.edge, q.metal, (q.metal as Color).darkened(0.1)], -180, 180, 11)
	if s < 6:
		return
	var gold := [q.edge, q.metal, (q.metal as Color).darkened(0.16)]
	H.dome(b, Vector3(0, -0.05, 0.006), I, Vector3(0.07, 0.092, 0.077), 66, 40, -40, gold if q.rank != 4 else [GearFinish.metal(Color("6a3020")), GearFinish.metal(Color("4a2016"))], q.metal, 12.0, 0.06, 6, 2, 0.16, 0.12)
	K.blade(b, Vector3(0, -0.03, 0.086), Vector3(0, 1, 0.12), Vector3(0, -0.1, 1), 0.086 + 0.0016 * s, 0.07, [q.silk, q.silk2] if q.rank != 7 else [q.second, q.second], q.metal, {"shape": "petal" if q.rank == 6 else "flame", "rows": 4, "ridge": 0.2, "edge": 0.006, "bend": Vector3(0, 0, -0.1)})
	K.stone(b, Vector3(0, -0.014, 0.097), I, Vector3(0.014, 0.018, 0.012), q.gem, q.metal, "drop")
	if s >= 9:
		for x: float in [-1.0, 1.0]:
			# Flames turned up at the hem, before and behind.
			K.blade(b, Vector3(x * 0.052, -0.012, 0.064), Vector3(x * 0.75, -0.18, 0.62), Vector3(x * 0.4, 0.5, 0.8), 0.075 + 0.0014 * s, 0.05, [q.metal, q.edge], null, {"shape": "flame", "rows": 3, "bend": Vector3(-x * 0.35, 0.8, 0), "ridge": 0.2})
			if s >= 11:
				K.blade(b, Vector3(x * 0.052, -0.07, -0.03), Vector3(x * 0.45, 0.5, -0.9), Vector3(x, 0, 0.4), 0.09 + 0.001 * s, 0.046, [q.second if q.rank != 7 else q.silk], q.metal, {"shape": "flame", "rows": 3, "bend": Vector3(0, 0.4, 0), "edge": 0.0045})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.015, q.metal, 10, 0.004)
	for x: float in [-1.0, 1.0]:
		K.blade(b, Vector3(x * 0.006, 0, 0.026), Vector3(x, 0.55, 0), Vector3(0, 0, 1), 0.032, 0.017, [q.metal, q.edge], null, {"shape": "flame", "rows": 3, "bend": Vector3(0, 0.3, 0), "ridge": 0.25})
	K.stone(b, Vector3(0, 0, 0.028), I, Vector3(0.012, 0.015, 0.011), q.gem, q.metal, "drop")


## A charm in a gold case on its cord.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	K.chain(b, T.curve([Vector3(-0.07, 0.094, 0.066), Vector3(-0.042, 0.062, 0.11), Vector3(0, 0.044, 0.124), Vector3(0.042, 0.062, 0.11), Vector3(0.07, 0.094, 0.066)], 3), 0.005, q.metal)
	K.blade(b, Vector3(0, 0.052, 0.126), Vector3(0, -1, 0.12), Vector3(0, 0, 1), 0.042, 0.03, [q.metal, q.edge], null, {"shape": "petal", "rows": 4, "ridge": 0.2})
	K.stone(b, Vector3(0, 0.032, 0.133), I, Vector3(0.009, 0.012, 0.008), q.gem, q.metal, "oval")
