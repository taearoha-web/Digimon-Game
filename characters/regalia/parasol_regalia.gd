extends RefCounted
## The umbrella mage's wardrobe, a blossom opening tier by tier: the umbrella maker's
## apprentice with a paper pinwheel; the tea house's dancer under her straw hat; the silk
## kimono of the rainy season with a great bow and a fan in the hair; the court dancer with a
## parasol on her head. Then the regalia, each with a shape of its own: the plum maiden in a
## skirt of five petals; the moon lady under a silver fan; the peacock empress; the festival
## queen with gold pins like rays; the sun's shrine maiden; the weeping cherry; the sky's
## dancer inside her flying ribbon; the lotus garden of heaven; Manimekhala of the sea.
## Cut with court_kit, trimmed with bloom_kit, coloured by GearFinish.

const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PEARL := Color("fff6ec")
const GOLD := Color("eeb03a")
const I := Basis.IDENTITY
## Manimekhala's scales, from the edge in.
const CORAL := Color("ff9a82")
const CORAL_DEEP := Color("d8503e")


## How far up the ladder: 0-9 plain, 10-13 the stars, 14 divine, 15 set, 16 sky, 17 heaven,
## 18 chatur.
static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


## silk (the gown), rich (the same embroidered with cherry blossom), second (sash and
## capelet), rose (second embroidered), light (the under-silk), blush (the hems' colour),
## lining (the dark inside), metal, pale, gem, gem2, bloom (a flower's ramp), bloom2.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var q := {"t": t, "light": PEARL, "pale": Color("fff0c4"), "metal": GOLD, "gem": p.get("gem", Color("8af0ff")), "gem2": Color("ff9ac4")}
	if t < 10:
		q.silk = [Color("4f7f78"), Color("b8683a"), Color("3f74a4"), Color("2f8a66"), Color("c62f3c"), Color("6a48b8"), Color("2560b0"), Color("b82a6e"), Color("7e2234"), Color("ffe4ec")][t]
		q.second = [Color("b4603a"), Color("5f8a5a"), Color("e09a4a"), Color("f0a0b4"), Color("f7d28e"), Color("ff9ec0"), Color("ffcf72"), Color("23a094"), Color("f6deb4"), Color("e03a74")][t]
		q.blush = [Color("e8cfa0"), Color("f0d8a0"), Color("cfe6ee"), Color("d8f0c0"), Color("ffb48a"), Color("f0c0f0"), Color("a8dcff"), Color("ffc0d8"), Color("e85a6e"), Color("ff8fb4")][t]
		q.light = [Color("e9dcc0"), Color("f0e4c8"), Color("f4ecdc"), PEARL][mini(t, 3)]
		q.metal = [Color("a8743c"), Color("b98548"), Color("c89a58"), Color("dba648"), GOLD][mini(t, 4)]
		q.lining = (q.silk as Color).darkened(0.55) if t < 9 else Color("8a1c48")
		q.bloom = [Color("ffd9a0"), Color("fff4e2")] if t < 2 else ([Color("ff8fb0"), Color("fff0f4")] if t != 9 else [Color("e83a78"), Color("ffb4d0")])
		q.bloom2 = [q.second, (q.second as Color).lightened(0.45)]
		q.gem = [Color("e8a050"), Color("6ad0a0"), Color("5ac8f0"), Color("ff8ab0"), Color("ffb04a"), Color("ff8ad8"), Color("6ae0ff"), Color("ffe07a"), Color("ff6a5a"), Color("5adcf0")][t]
	else:
		var look: Array = {
			10: ["e04478", "2c9458", "ffd0e0", "1c5a38", "eeb03a", "8affb8", "ff5a90", "fff2f6", "f0b0c8", "fffdf4"],
			11: ["2a5cd0", "dfeaff", "b8dcff", "14245e", "c4d8f0", "7ae0ff", "7ab4ff", "ffffff", "ff9ac4", "fff0f6"],
			12: ["6a30b4", "12a0ac", "6ae8d8", "2a1058", "f2b440", "ffe27a", "a86af0", "f0e0ff", "18b0b0", "c0fff0"],
			13: ["a8142c", "1e1022", "ff8a3a", "160a16", "f0a838", "ffd24a", "ff5a3a", "ffd890", "d81f3c", "ffb0a0"],
			14: ["fff4ee", "d42c44", "ffc0c8", "a01c34", "f0b43c", "7ae0ff", "ff6a84", "fff4f6", "e83a54", "ffc4cc"],
			15: ["c42a48", "ff8cae", "ffc4d4", "4a1226", "eebc5c", "7ae0ff", "ff6a98", "fff0f5", "e03a68", "ffb8d0"],
			16: ["5ab4f4", "b48cf4", "ffc0e4", "3a4a9c", "f0d088", "7af0ff", "ffa0d4", "ffffff", "a88cff", "f0e4ff"],
			17: ["fff8f2", "2fae88", "ffc4d8", "1c6a54", "ecc470", "3ee0a0", "ff9ec0", "fff8fa", "7ae0bc", "f2fff8"],
			18: ["ff7a68", "1f5a96", "ffd0bc", "16386a", "f0b83c", "5ceaf4", "ff7a68", "ffe2d4", "4fd8e6", "f0fffc"]}[t]
		q.silk = Color(look[0])
		q.second = Color(look[1])
		q.blush = Color(look[2])
		q.lining = Color(look[3])
		q.metal = Color(look[4])
		q.gem = Color(look[5])
		q.bloom = [Color(look[6]), Color(look[7])]
		q.bloom2 = [Color(look[8]), Color(look[9])]
		q.gem2 = Color(look[8])
		if t == 11:
			q.pale = Color("ffffff")
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var t: int = q.t
	for key in ["metal", "pale"]:
		q[key] = F.metal(q[key])
	for key in ["gem", "gem2"]:
		q[key] = F.gem(q[key])
	q["rich"] = q.silk
	q["rose"] = q.second
	if t >= 3:
		q.rich = F.brocade(q.silk)
		q.silk = F.satin(q.silk)
		q.rose = F.brocade(q.second)
		q.second = F.satin(q.second)
		q.blush = F.satin(q.blush)
	if t >= 14:
		q.light = F.satin(q.light)
	q["pearl"] = F.pearl(Color("fdf5ee"))
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _arm(b, q, side)
		"belt": _skirts(b, q)
		"helm": _head(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- Chest: the wrapped gown, its collars, mantles and scarves ----------------------------

const CZ := -0.008


static func _bodice(b: Dictionary, ramp: Array, o := {}) -> void:
	var set := {"n": 18, "steps": 4}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.108, 0.1, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.075, 0.127, 0.127, CZ), Vector4(-0.1, 0.131, 0.139, CZ), Vector4(-0.13, 0.131, 0.137, CZ)], ramp, set)


## The crossed collars, the innermost first: [param layers] of [ramp, trim]. Each runs from
## behind the neck over a shoulder to the far side of the waist, left over right.
static func _wrap(b: Dictionary, layers: Array, wide := 0.03, step := 0.021) -> void:
	for k in layers.size():
		var layer: Array = layers[k]
		var d := step * k
		for s: float in [-1.0, 1.0]:
			var lift := 0.0022 * k + (0.0026 if s > 0.0 else 0.0)
			var path := Tailor.curve([Vector3(s * 0.012, 0.13 - d * 0.35, -0.086 - d * 0.5), Vector3(s * (0.066 + d * 0.4), 0.124 - d * 0.3, -0.036), Vector3(s * (0.074 + d * 0.7), 0.092 - d * 0.1, 0.05 + lift), Vector3(s * (0.046 + d * 0.8), 0.036 - d * 0.2, 0.104 + lift), Vector3(s * (0.0 + d), -0.026, 0.125 + lift), Vector3(-s * (0.056 - d), -0.09, 0.133 + lift)], 2)
			C.strip(b, path, [Vector3(s * 0.4, 0.3, -1), Vector3(s, 0.5, 0.1), Vector3(s * 0.7, 0.4, 0.8), Vector3(s * 0.3, 0.2, 1), Vector3(0, 0, 1), Vector3(-s * 0.3, 0, 1)], wide, layer[0], {"trim": layer[1], "edge": 0.005, "bulge": 0.14} if layer[1] is Color else {"bulge": 0.14})


## A soft under-collar that closes round the neck.
static func _nape(b: Dictionary, cloth: Color) -> void:
	C.robe(b, Vector3(0, 0, -0.01), I, [Vector4(0.07, 0.108, 0.102, 0), Vector4(0.112, 0.1, 0.098, 0), Vector4(0.14, 0.108, 0.106, 0)], [cloth.darkened(0.05), cloth], {"from": 66.0, "to": 294.0, "n": 12, "steps": 2, "cut": "back", "drop": 0.0})


## A standing collar round the back of the neck, open [param gap] degrees either side in front.
static func _collar(b: Dictionary, tall: float, flare: float, gap: float, ramp: Array, trim: Variant, lining: Color, o := {}) -> void:
	var set := {"from": gap, "to": 360.0 - gap, "n": 18, "steps": 3, "trim": trim, "band": 0.009, "cut": "back", "drop": tall * 0.6, "lining": lining, "bite": 1.2}
	set.merge(o, true)
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.074, 0.082, 0.08, 0), Vector4(0.074 + tall * 0.25, 0.082 + flare * 0.35, 0.08 + flare * 0.35, 0), Vector4(0.074 + tall * 0.45, 0.082 + flare, 0.08 + flare, 0)], ramp, set)


## A mantle between two angles round the back (0 in front, the hero's left positive).
static func _mantle(b: Dictionary, from: float, to: float, long: float, wide: float, ramp: Array, o := {}) -> void:
	var set := {"from": from, "to": to, "n": 14, "folds": 3.0, "deep": 0.06, "steps": 4, "inset": 0.014}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.074, 0.1, 0.092, -0.014), Vector4(0.046, 0.152, 0.126, -0.014), Vector4(-0.05, 0.174, 0.16, -0.014), Vector4(-0.05 - long * 0.5, lerpf(0.174, wide, 0.6), lerpf(0.16, wide * 1.06, 0.62), -0.014), Vector4(-0.05 - long, wide, wide * 1.08, -0.014)], ramp, set)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var silk: Color = q.silk
	var rich: Color = q.rich
	var second: Color = q.second
	var light: Color = q.light
	var metal: Color = q.metal
	if t < 2:
		# The workshop: a wrap coat, its sleeves tied up with a cord crossed behind.
		_bodice(b, [silk.lightened(0.05), silk, silk.darkened(0.1)])
		_wrap(b, [[[light, light], null], [[second, second], null]], 0.03, 0.022)
		for s: float in [-1.0, 1.0]:
			C.strip(b, Tailor.curve([Vector3(s * 0.098, 0.052, 0.07), Vector3(s * 0.106, 0.086, 0.0), Vector3(s * 0.06, 0.05, -0.108), Vector3(-s * 0.05, -0.03, -0.134), Vector3(-s * 0.112, -0.09, -0.07)], 2), [Vector3(s * 0.6, 0.5, 1), Vector3(s, 1, 0), Vector3(0, 0.2, -1), Vector3(0, 0, -1), Vector3(-s, 0, -0.6)], 0.018, [light, light.darkened(0.08)], {"bulge": 0.4})
		return
	if t < 4:
		# The tea house: two silks down the middle, a small scalloped cape.
		_bodice(b, [silk.lightened(0.04), silk, silk.darkened(0.1)])
		_wrap(b, [[[light, light], null], [[second, second], metal]], 0.032, 0.022)
		C.robe(b, Vector3.ZERO, I, [Vector4(0.088, 0.094, 0.088, CZ), Vector4(0.056, 0.138, 0.118, CZ), Vector4(0.022, 0.156, 0.132, CZ)], [q.blush, q.blush, second], {"from": 52.0, "to": 308.0, "n": 26, "steps": 3, "cut": "scallop", "teeth": 6.0, "drop": 0.024, "trim": metal, "band": 0.007, "side": 0.007})
		return
	_nape(b, light if t < 10 else (silk if t in [11, 13] else second))
	if t < 7:
		# The rainy season's kimono: three collars, one inside the other.
		_bodice(b, [rich, rich, silk.darkened(0.1)])
		_wrap(b, [[[light, light], null], [[q.blush, q.blush], null], [[second, second], metal]], 0.03, 0.019)
		C.robe(b, Vector3.ZERO, I, [Vector4(0.09, 0.096, 0.09, CZ), Vector4(0.062, 0.138, 0.12, CZ), Vector4(0.02, 0.158, 0.138, CZ)], [silk, rich, rich], {"from": 58.0, "to": 302.0, "n": 18, "steps": 3, "trim": metal, "band": 0.008, "cut": "back", "drop": 0.03})
		return
	if t < 10:
		# The court's dancer: a capelet of petals under a standing collar.
		_bodice(b, [rich, rich, silk.darkened(0.08)])
		C.ring(b, Vector3(0, 0, CZ), I, 0.07, Vector2(0.112, 0.1), 9, 0.102, 0.098, "round", [q.blush, light], metal, -46.0, 46.0, 314.0, {"edge": 0.007, "rows": 4, "bulge": 0.2, "other": [second.darkened(0.08), second]}, true)
		_wrap(b, [[[light, light], null], [[q.blush, q.blush], null], [[second, second], metal]], 0.031, 0.019)
		_collar(b, 0.075 + 0.012 * (t - 7), 0.034, 58.0, [silk, rich], metal, second)
		B.blossom(b, Vector3(0.07, 0.03, 0.122), Basis(Vector3.UP, 0.5), 0.032 + 0.002 * (t - 7), q.bloom, metal, {"trim": metal})
		return
	match t:
		10: _plum(b, q)
		11: _moon(b, q)
		12: _peacock(b, q)
		13: _festival(b, q)
		14: _shrine(b, q)
		15: _cherry(b, q)
		16: _dancer(b, q)
		17: _garden(b, q)
		_: _sea(b, q)


## ★50: the plum maiden: a collar of leaves round a flower's throat.
static func _plum(b: Dictionary, q: Dictionary) -> void:
	var green: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	C.ring(b, Vector3(0, 0, CZ), I, 0.074, Vector2(0.108, 0.098), 9, 0.118, 0.084, "leaf", [green.darkened(0.12), green, green.lightened(0.2)], q.metal, -44.0, 40.0, 320.0, {"edge": 0.007, "rows": 4, "bulge": 0.22, "lean": 0.02}, true)
	_wrap(b, [[[q.light, q.light], null], [[q.blush, q.blush], null], [[green, green], q.metal]], 0.031, 0.019)
	_collar(b, 0.085, 0.04, 62.0, [q.blush, q.light], q.metal, q.silk, {"cut": "petal", "teeth": 5.0, "n": 20, "drop": 0.05})
	B.blossom(b, Vector3(0.078, 0.022, 0.124), Basis(Vector3.UP, 0.5), 0.042, q.bloom, q.metal, {"trim": q.metal})


## ★100: the moon lady: a cloud collar in two tiers of silver and blue.
static func _moon(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.second
	_bodice(b, [white, white, white.darkened(0.06)])
	var at := Vector3(0, 0, CZ)
	C.ring(b, at, I, 0.058, Vector2(0.128, 0.112), 8, 0.112, 0.124, "heart", [q.silk, q.rich, q.rich], q.metal, -40.0, -157.5, 157.5, {"edge": 0.009, "rows": 5, "bulge": 0.16}, true)
	C.ring(b, at, I, 0.084, Vector2(0.092, 0.084), 8, 0.072, 0.084, "heart", [white, F.brocade(Color("f4f8ff"))], q.metal, -56.0, -180.0, 180.0, {"edge": 0.007, "rows": 4, "bulge": 0.16}, true)
	C.strip(b, C.fall(Vector3(0, 0.02, 0.128), I, 0.14, 0.004), Vector3(0, 0.05, 1), 0.05, [q.rich, q.rich], {"trim": q.metal, "edge": 0.007, "bulge": 0.2})
	_collar(b, 0.15, 0.046, 26.0, [q.rich, q.rich], q.metal, white, {"drop": 0.05, "band": 0.011})
	B.moon(b, Vector3(0, 0.052, 0.134), Basis(Vector3.RIGHT, -0.16), 0.044, q.metal, 0.17)
	C.gem(b, Vector3(0, 0.054, 0.136), Basis(Vector3.RIGHT, -0.16), Vector3(0.028, 0.028, 0.014), q.gem, q.pale)


## ★150: the peacock empress: a yoke of feathers, a mantle on one shoulder.
static func _peacock(b: Dictionary, q: Dictionary) -> void:
	var teal: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	_mantle(b, 58.0, 168.0, 0.3, 0.27, [F.satin(Color("0a6a80")), q.rose, q.rose], {"trim": q.metal, "band": 0.012, "line": [q.lining, 0.014], "lining": q.lining, "cut": "slope", "drop": 0.05})
	C.ring(b, Vector3(0, 0, CZ), I, 0.056, Vector2(0.126, 0.11), 11, 0.1, 0.082, "heart", [q.silk, teal, q.blush], q.metal, -42.0, -180.0, 180.0, {"edge": 0.006, "rows": 4, "bulge": 0.2}, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.104, 0.07, 0.07, CZ), Vector4(0.084, 0.104, 0.095, CZ), Vector4(0.048, 0.138, 0.122, CZ)], [q.metal, q.rich, q.rich], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.01, "cut": "scallop", "teeth": 8.0, "drop": 0.014})
	_collar(b, 0.17, 0.062, 48.0, [q.rich, teal], q.metal, F.satin(Color("0a6a80")), {"cut": "points", "teeth": 5.0, "n": 20, "drop": 0.05})
	C.brooch(b, Vector3(0, 0.036, 0.142), Basis(Vector3.RIGHT, -0.12), 0.036, q.metal, q.gem, 10, teal)


## ★200: the festival queen: four collars drawn wide off the neck, a black coat over all.
static func _festival(b: Dictionary, q: Dictionary) -> void:
	var black: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	_wrap(b, [[[q.light, q.light], null], [[q.blush, q.blush], null], [[q.silk, q.silk], q.metal]], 0.032, 0.02)
	for s: float in [1.0, -1.0]:
		_mantle(b, 52.0 if s > 0.0 else 181.0, 179.0 if s > 0.0 else 308.0, 0.42, 0.326, [black, q.rose, q.rose], {"trim": q.metal, "band": 0.013, "line": [q.blush, 0.02], "lining": q.silk, "n": 14, "cut": "points", "teeth": 2.0, "drop": 0.035})
	# The great shawl collar, standing away behind.
	C.robe(b, Vector3(0, 0, -0.02), I, [Vector4(0.056, 0.114, 0.106, 0), Vector4(0.094, 0.128, 0.122, 0), Vector4(0.13, 0.158, 0.156, 0)], [black, q.rose], {"from": 44.0, "to": 316.0, "n": 22, "steps": 3, "trim": q.metal, "band": 0.011, "line": [q.silk, 0.014], "cut": "back", "drop": 0.05, "lining": q.silk})
	C.brooch(b, Vector3(0.0, 0.02, 0.142), I, 0.034, q.metal, F.gem(Color("1a0c18")), 12, q.gem2)


## Divine: the sun's shrine maiden: white silk laced in red, a scarf of light.
static func _shrine(b: Dictionary, q: Dictionary) -> void:
	var red: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	C.robe(b, Vector3.ZERO, I, [Vector4(0.088, 0.098, 0.09, CZ), Vector4(0.054, 0.142, 0.122, CZ), Vector4(-0.02, 0.17, 0.146, CZ)], [q.rich, q.rich, q.silk], {"from": 50.0, "to": 310.0, "n": 22, "steps": 3, "trim": q.metal, "band": 0.01, "line": [red, 0.012], "cut": "points", "teeth": 4.0, "drop": 0.03})
	_wrap(b, [[[q.light, q.light], null], [[red, red], q.metal]], 0.034, 0.024)
	_collar(b, 0.13, 0.05, 54.0, [q.rich, q.rich], q.metal, red)
	for s: float in [-1.0, 1.0]:
		C.tassel(b, Vector3(s * 0.084, 0.006, 0.128), Basis(Vector3.BACK, s * 0.06), 0.1, red, q.metal)
		C.ball(b, Vector3(s * 0.084, 0.01, 0.128), 0.013, q.metal, 7)
	C.brooch(b, Vector3(0, 0.026, 0.14), Basis(Vector3.RIGHT, -0.12), 0.034, q.metal, q.gem, 12, red)
	_scarf(b, q, [q.light, F.satin(Color("ffd0d8")), red], 1.0)


## A long scarf floating off the shoulders and out past the hips.
static func _scarf(b: Dictionary, q: Dictionary, ramp: Array, reach: float, wide := 0.085) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.02, 0.01, -0.15), Vector3(s * 0.14, 0.076, -0.16), Vector3(s * 0.26 * reach, 0.1, -0.18), Vector3(s * 0.345 * reach, 0.01, -0.19), Vector3(s * 0.32 * reach, -0.13, -0.17), Vector3(s * 0.37 * reach, -0.26, -0.18), Vector3(s * 0.47 * reach, -0.33, -0.23)], 3)
		C.strip(b, path, [Vector3(0, 0.3, -1), Vector3(s * 0.2, 0.8, -0.6), Vector3(s * 0.8, 0.6, 0.2), Vector3(s, 0, 0.5), Vector3(s * 0.8, 0.2, 0.7), Vector3(s * 0.5, 0.8, 0.4)], func(u: float) -> float: return wide * lerpf(0.4, 1.0, smoothstep(0.0, 0.4, u)), ramp, {"trim": q.metal, "edge": 0.008, "bulge": 0.2, "end": "swallow", "tip": 0.05})


## ★250 Blossom Rain: petals upon petals, crimson to snow, tears of crystal on them.
static func _cherry(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.rich, q.rich, q.silk])
	var at := Vector3(0, 0, CZ)
	C.ring(b, at, I, 0.05, Vector2(0.134, 0.118), 9, 0.106, 0.11, "heart", [q.second, q.blush, q.light], q.metal, -36.0, 26.0, 334.0, {"edge": 0.006, "rows": 4, "bulge": 0.22}, true)
	C.ring(b, at, I, 0.078, Vector2(0.104, 0.094), 8, 0.082, 0.092, "heart", [q.silk, q.rich], q.metal, -46.0, 30.0, 330.0, {"edge": 0.006, "rows": 4, "bulge": 0.22}, true)
	_wrap(b, [[[q.light, q.light], null], [[q.blush, q.blush], null], [[q.silk, q.silk], q.metal]], 0.031, 0.019)
	_collar(b, 0.16, 0.062, 50.0, [q.second, q.light], q.metal, q.silk, {"cut": "petal", "teeth": 5.0, "n": 25, "drop": 0.06})
	B.blossom(b, Vector3(0, 0.016, 0.144), Basis(Vector3.RIGHT, -0.08), 0.05, q.bloom, q.metal, {"trim": q.metal})
	C.gem(b, Vector3(0, -0.056, 0.146), I, Vector3(0.024, 0.04, 0.016), q.gem, q.pale, "drop")


## ★350: the sky's dancer inside the great ring of her ribbon.
static func _dancer(b: Dictionary, q: Dictionary) -> void:
	var white := F.satin(Color("f8fbff"))
	_bodice(b, [q.rich, q.rich, q.silk])
	C.ring(b, Vector3(0, 0, CZ), I, 0.056, Vector2(0.128, 0.112), 9, 0.1, 0.1, "round", [q.second, q.blush, white], q.metal, -40.0, 30.0, 330.0, {"edge": 0.006, "rows": 4, "bulge": 0.2}, true)
	_wrap(b, [[[white, white], null], [[q.blush, q.blush], q.metal]], 0.034, 0.024)
	for k in 9:
		var a := deg_to_rad(50.0 + 32.5 * k)
		C.ball(b, Vector3(sin(a) * 0.104, 0.088 + (0.008 if k % 2 == 0 else 0.0), cos(a) * 0.1 - 0.012), 0.029 if k % 2 == 0 else 0.022, q.pearl, 7)
	C.gem(b, Vector3(0, 0.02, 0.142), I, Vector3(0.036, 0.052, 0.02), q.gem, q.metal, "drop")
	# Up behind the shoulders, over the head and down again.
	var path := []
	for k in 17:
		var u := k / 16.0
		var a := lerpf(-2.5, 2.5, u)
		path.append(Vector3(sin(a) * (0.44 + 0.02 * cos(a * 2.0)), 0.2 + cos(a) * 0.45, -0.2 - 0.035 * sin(u * TAU * 1.5)))
	path.push_front(Vector3(-0.12, -0.1, -0.17))
	path.append(Vector3(0.12, -0.1, -0.17))
	var ways := []
	for k in 9:
		var a := lerpf(-2.5, 2.5, k / 8.0)
		ways.append(Vector3(sin(a) * 0.75, cos(a) * 0.75, 0.9 if k % 2 == 0 else 0.35))
	C.strip(b, Tailor.curve(path, 2), ways, func(u: float) -> float: return 0.115 * lerpf(0.45, 1.0, sin(PI * u)), [q.second, q.silk, q.blush, white, q.blush, q.silk, q.second], {"trim": q.metal, "edge": 0.008, "bulge": 0.12})
	for s: float in [-1.0, 1.0]:
		var tail := Tailor.curve([Vector3(s * 0.1, -0.08, -0.17), Vector3(s * 0.22, -0.16, -0.2), Vector3(s * 0.31, -0.13, -0.21), Vector3(s * 0.38, -0.24, -0.2), Vector3(s * 0.5, -0.27, -0.25)], 3)
		C.strip(b, tail, [Vector3(0, 0.6, -1), Vector3(s * 0.4, 1, 0.3), Vector3(s, 0.4, 0.6)], func(u: float) -> float: return lerpf(0.045, 0.086, smoothstep(0.0, 0.5, u)), [q.second, q.blush, white], {"trim": q.metal, "edge": 0.007, "bulge": 0.2, "end": "swallow", "tip": 0.05})


## ★500: the garden of heaven: a lotus of pearl opened round the shoulders.
static func _garden(b: Dictionary, q: Dictionary) -> void:
	var jade: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	for s: float in [1.0, -1.0]:
		_mantle(b, 74.0 if s > 0.0 else 182.0, 178.0 if s > 0.0 else 286.0, 0.4, 0.29, [q.rich, q.rich, F.brocade(Color("ffdfe8"))], {"trim": q.metal, "band": 0.012, "line": [jade, 0.02], "lining": jade, "n": 12, "cut": "back", "drop": 0.03})
	var at := Vector3(0, 0, CZ)
	C.ring(b, at, I, 0.056, Vector2(0.132, 0.116), 11, 0.112, 0.094, "lotus", [F.pearl(Color("ffc8da")), q.pearl], q.metal, -38.0, -180.0, 180.0, {"edge": 0.006, "rows": 4, "bulge": 0.24, "lean": 0.022}, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.108, 0.066, 0.066, CZ), Vector4(0.088, 0.1, 0.092, CZ), Vector4(0.05, 0.138, 0.122, CZ)], [q.metal, q.rose, q.rose], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.011, "cut": "scallop", "teeth": 10.0, "drop": 0.012})
	_collar(b, 0.14, 0.055, 46.0, [q.pearl, q.pearl], q.metal, jade, {"cut": "petal", "teeth": 7.0, "n": 28, "drop": 0.06})
	C.brooch(b, Vector3(0, 0.032, 0.14), Basis(Vector3.RIGHT, -0.12), 0.036, q.metal, q.gem, 8, q.pearl)
	C.strip(b, C.fall(Vector3(0, 0.0, 0.132), I, 0.12, 0.0), Vector3(0, 0, 1), 0.04, [q.rose, q.rose], {"trim": q.metal, "edge": 0.006, "bulge": 0.2, "end": "point", "tip": 0.02})


## Chatur, Manimekhala of the sea: waves for a yoke, pearls strung across the breast.
static func _sea(b: Dictionary, q: Dictionary) -> void:
	var deep: Color = q.second
	_bodice(b, [q.rich, q.rich, q.silk])
	for s: float in [1.0, -1.0]:
		_mantle(b, 70.0 if s > 0.0 else 190.0, 170.0 if s > 0.0 else 290.0, 0.36, 0.27, [F.satin(CORAL_DEEP), q.silk, q.blush], {"trim": q.metal, "band": 0.012, "lining": deep, "inset": 0.022, "folds": 4.0, "deep": 0.08, "cut": "scallop", "teeth": 3.0, "drop": 0.04, "n": 16})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.112, 0.058, 0.06, CZ), Vector4(0.092, 0.096, 0.09, CZ), Vector4(0.046, 0.142, 0.126, CZ)], [q.metal, F.scale(CORAL), F.scale(CORAL_DEEP)], {"n": 30, "steps": 3, "trim": q.metal, "band": 0.013, "line": [F.pearl(Color("f4fffb")), 0.012], "cut": "scallop", "teeth": 10.0, "drop": 0.018, "bite": 1.2})
	for k in 7:
		var a := deg_to_rad(-66.0 + 22.0 * k)
		C.gem(b, Vector3(sin(a) * 0.146, 0.012 - 0.012 * cos(a), cos(a) * 0.132 + CZ), Basis(Vector3.UP, a), Vector3(0.02, 0.03 + 0.01 * cos(a), 0.014), q.pearl if k % 2 == 0 else q.gem, q.metal, "drop", 6)
	C.brooch(b, Vector3(0, 0.05, 0.128), Basis(Vector3.RIGHT, -0.3), 0.036, q.metal, q.gem, 10, F.gem(Color("5ceaf4")))
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.112, 0.0, 0.092), Vector3(s * 0.062, -0.046, 0.136), Vector3(0, -0.078, 0.144)], 3), Vector3(s * 0.2, 0, 1), 0.015, [q.metal, q.metal], {"bulge": 0.5})
	C.gem(b, Vector3(0, -0.08, 0.15), I, Vector3(0.026, 0.034, 0.016), F.gem(Color("5ceaf4")), q.metal, "drop")


# --- Upper arms: the great sleeves and what blooms on the shoulders ---------------------------

static func _shoulder(side: float, tilt := 0.3) -> Basis:
	return Basis(Vector3.BACK, -side * tilt) * Basis(Vector3.UP, side * PI * 0.5)


static func _lame(b: Dictionary, side: float, r: float, low: float, ramp: Array, trim: Variant, y := 0.0, x := 0.012, o := {}) -> void:
	o = o.duplicate()
	o.merge({"band": 0.1})
	C.cap(b, Vector3(side * x, y, -0.018), _shoulder(side, o.get("tilt", 0.3)), Vector3(r * 1.02, r * float(o.get("tall", 0.94)), r), float(o.get("lon", 118.0)), 88.0, low, ramp, trim, float(o.get("dip", 14.0)), o)


## Cloth along the arm through [param rows], [y, radius] from the shoulder down.
static func _sleeve(b: Dictionary, side: float, rows: Array, ramp: Array, o := {}) -> void:
	var set := {"n": 18, "steps": 4}
	set.merge(o, true)
	var line := []
	for r in rows:
		line.append(Vector4(r[0], r[1], float(r[1]) * 1.05, 0))
	C.robe(b, Vector3(side * 0.004, 0.004, -0.02), Basis(Vector3.BACK, side * 0.5), line, ramp, set)


## The swinging sleeve: [param r] wide at its mouth, [param hang] longer at the back.
static func _swing(b: Dictionary, side: float, r: float, long: float, hang: float, ramp: Array, trim: Variant, lining: Color, o := {}) -> void:
	var set := {"n": 20, "folds": 5.0, "deep": 0.05, "trim": trim, "band": 0.011, "lining": lining, "bite": 1.3, "drop": hang, "cut": func(_f: float, a: float) -> float: return pow(0.5 + 0.5 * cos(a - side * 2.5), 1.5)}
	set.merge(o, true)
	# The under-sleeve (n 16) keeps clear inside the one over it.
	var under := 0.01 if o.get("n", 20) == 16 else 0.0
	_sleeve(b, side, [[0.036 - under, 0.028], [0.012 - under, 0.06 - under], [-0.05, 0.072 - under], [-long, r - under]], ramp, set)


## The frame a flower on the shoulder faces: out, up and a little forward.
static func _out(side: float, up := 0.6, ahead := 0.35) -> Basis:
	return Basis(Vector3.UP, side * (PI * 0.5 - ahead)) * Basis(Vector3.RIGHT, -up)


static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var silk: Color = q.silk
	var rich: Color = q.rich
	var second: Color = q.second
	var metal: Color = q.metal
	var light: Color = q.light
	if t < 2:
		# Short work sleeves tied up over the under-sleeve.
		_sleeve(b, side, [[0.02, 0.05], [-0.06, 0.052], [-0.13, 0.05]], [light, light.darkened(0.08)], {"n": 12, "steps": 2})
		_sleeve(b, side, [[0.036, 0.028], [0.012, 0.058], [-0.04, 0.072], [-0.088, 0.082]], [silk.lightened(0.05), silk, silk.darkened(0.06)], {"folds": 5, "deep": 0.05, "trim": second, "band": 0.012, "lining": silk.darkened(0.4)})
		return
	if t < 4:
		_swing(b, side, 0.092, 0.125, 0.03, [light, q.blush], second, light.darkened(0.2), {"n": 16, "steps": 3})
		_swing(b, side, 0.088, 0.095, 0.04, [silk, rich, rich], metal, q.lining, {"steps": 3, "line": [second, 0.01]})
		return
	if t < 7:
		_swing(b, side, 0.102, 0.15, 0.055 + 0.01 * (t - 4), [light, q.blush], second, light, {"n": 16, "steps": 3})
		_swing(b, side, 0.1, 0.122, 0.075 + 0.01 * (t - 4), [silk, rich, rich], metal, q.blush, {"line": [second, 0.012]})
		B.blossom(b, Vector3(side * 0.066, 0.02, 0.026), _out(side, 0.5, 0.6), 0.034, q.bloom, metal, {"trim": metal})
		return
	if t < 10:
		_swing(b, side, 0.108, 0.155, 0.08, [light, q.blush], second, light, {"n": 16, "steps": 3})
		_swing(b, side, 0.104, 0.128, 0.09 + 0.012 * (t - 7), [silk, rich, rich], metal, q.blush, {"line": [second, 0.014]})
		for k in 2:
			_lame(b, side, 0.112 - 0.016 * k, -14.0 + 24.0 * k, [second.darkened(0.08), second] if k == 0 else [q.blush, light], metal, 0.012 * k, 0.012, {"rows": 3, "n": 10})
		B.blossom(b, Vector3(side * 0.09, 0.07, 0.022), _out(side, 0.85), 0.05, q.bloom, metal, {"trim": metal})
		return
	match t:
		10:
			# A flower turned over on the shoulder, its green cup on top.
			_swing(b, side, 0.112, 0.152, 0.11, [light, q.blush], q.second, light, {"n": 16, "steps": 3})
			_swing(b, side, 0.108, 0.128, 0.12, [silk, rich, rich], metal, q.blush, {"line": [second, 0.016]})
			var cap := Vector3(side * 0.02, 0.014, -0.016)
			var tilt := Basis(Vector3.BACK, -side * 0.5)
			C.ring(b, cap, tilt, 0.05, Vector2(0.034, 0.034), 6, 0.135, 0.118, "heart", [q.silk, q.blush, light], metal, -62.0, -180.0, 180.0, {"edge": 0.006, "rows": 4, "bulge": 0.2, "lean": -0.045}, true)
			C.ring(b, cap, tilt, 0.062, Vector2(0.02, 0.02), 5, 0.09, 0.052, "leaf", [second.darkened(0.1), second.lightened(0.2)], metal, -70.0, -150.0, 210.0, {"edge": 0.005, "rows": 3, "bulge": 0.2, "lean": -0.03}, true)
			C.ball(b, cap + tilt * Vector3(0, 0.07, 0), 0.019, metal, 7)
		11:
			_swing(b, side, 0.118, 0.156, 0.13, [q.second, q.second], q.metal, silk, {"n": 16, "steps": 3})
			_swing(b, side, 0.112, 0.13, 0.13, [silk, rich, rich], metal, q.second, {"line": [q.second, 0.018]})
			_lame(b, side, 0.13, -20.0, [silk, rich, rich], metal, -0.004, 0.014, {"dip": 26.0, "rows": 3})
			_lame(b, side, 0.112, 16.0, [q.second, F.brocade(Color("f4f8ff"))], metal, 0.014, 0.02, {"dip": 22.0, "rows": 3})
			B.moon(b, Vector3(side * 0.112, 0.082, 0.03), _out(side, 0.7), 0.056, metal, 0.18)
			C.gem(b, Vector3(side * 0.112, 0.086, 0.03), _out(side, 0.7), Vector3(0.032, 0.032, 0.018), q.gem, q.pale)
			C.tassel(b, Vector3(side * 0.122, 0.03, 0.05), I, 0.1, q.second, metal)
		12:
			_swing(b, side, 0.116, 0.156, 0.13, [q.blush, second], metal, q.lining, {"n": 16, "steps": 3})
			_swing(b, side, 0.112, 0.128, 0.13, [silk, rich, rich], metal, second, {"line": [second, 0.018], "cut": "points", "teeth": 5.0, "drop": 0.05})
			_lame(b, side, 0.122, -12.0, [silk, rich], metal, 0.0, 0.014, {"dip": 20.0, "rows": 3})
			for k in 4:
				var turn := Basis(Vector3.UP, side * (PI * 0.5 + 0.62 - 0.42 * k)) * Basis(Vector3.RIGHT, 0.95)
				B.eye(b, Vector3(side * 0.06, 0.07 + 0.004 * k, -0.05 + 0.03 * k), turn, 0.18 - 0.012 * absf(k - 1.5), 0.092, [silk, second, q.blush], metal, q.gem, F.gem(Color("3a1a9a")), {"lean": -0.05, "rows": 4})
			C.brooch(b, Vector3(side * 0.082, 0.082, 0.034), _out(side, 0.85), 0.032, metal, q.gem, 8, silk)
		13:
			_swing(b, side, 0.12, 0.158, 0.15, [q.blush, q.silk], metal, light, {"n": 16, "steps": 3})
			_swing(b, side, 0.115, 0.132, 0.16, [second, q.rose, q.rose], metal, silk, {"line": [silk, 0.024], "band": 0.012})
			_lame(b, side, 0.134, -22.0, [silk, rich, rich], metal, -0.01, 0.014, {"dip": 26.0, "rows": 3})
			_lame(b, side, 0.116, 14.0, [second, q.rose, q.rose], metal, 0.014, 0.018, {"dip": 22.0, "rows": 3})
			for k in 3:
				C.petal(b, Vector3(side * (0.052 + 0.03 * k), 0.096 - 0.016 * k, -0.03), Basis(Vector3.BACK, -side * (0.34 + 0.4 * k)) * Basis(Vector3.UP, side * 0.35), 0.13 - 0.014 * k, 0.062, "leaf", [silk, q.blush, q.gem], metal, {"both": true, "back": metal, "sway": side * 0.03, "edge": 0.007, "rows": 4})
			B.blossom(b, Vector3(side * 0.09, 0.076, 0.034), _out(side, 0.85), 0.048, [metal, q.pale], q.gem, {"n": 8, "inner": [q.bloom2[0], q.bloom2[1]]})
		14:
			_swing(b, side, 0.116, 0.158, 0.13, [second, second], metal, light, {"n": 16, "steps": 3})
			_swing(b, side, 0.112, 0.134, 0.15, [silk, rich, rich], metal, second, {"line": [second, 0.012]})
			_lame(b, side, 0.128, -18.0, [silk, rich, rich], metal, 0.0, 0.014, {"dip": 22.0, "rows": 3})
			_lame(b, side, 0.09, 34.0, [second, second], metal, 0.03, 0.016, {"dip": 16.0, "rows": 3})
			C.brooch(b, Vector3(side * 0.094, 0.082, 0.026), _out(side, 0.85), 0.04, metal, q.gem, 12, second)
			for k in 2:
				C.tassel(b, Vector3(side * (0.116 - 0.02 * k), 0.038, 0.05 + 0.022 * k), I, 0.095, second, metal)
		15:
			# One great cherry blossom, rain on its petals.
			_swing(b, side, 0.12, 0.16, 0.14, [light, q.blush], metal, light, {"n": 16, "steps": 3})
			_swing(b, side, 0.115, 0.132, 0.14, [silk, rich, q.second], metal, q.blush, {"line": [q.blush, 0.016], "cut": "petal", "teeth": 5.0, "drop": 0.045})
			_lame(b, side, 0.116, -6.0, [silk, rich], metal, 0.0, 0.012, {"dip": 18.0, "rows": 3})
			var face := _out(side, 0.95, 0.25)
			var at := Vector3(side * 0.07, 0.074, -0.012)
			for k in 5:
				C.petal(b, at, face * Basis(Vector3.BACK, TAU * k / 5.0) * Basis(Vector3.RIGHT, 0.22), 0.142, 0.13, "heart", [q.bloom[0], q.blush, light], metal, {"rows": 4, "bulge": -0.14, "edge": 0.006, "both": true, "back": [q.second, q.blush], "notch": 0.1})
			B.blossom(b, at + face.z * 0.02, face, 0.056, [q.silk, q.second], metal, {"turn": 0.63})
			for k in 3:
				C.gem(b, at + face * (Basis(Vector3.BACK, TAU * (k + 2.5) / 5.0) * Vector3(0, 0.088, 0.052)), face, Vector3(0.017, 0.025, 0.012), q.gem, null, "drop", 6)
		16:
			_swing(b, side, 0.12, 0.158, 0.15, [F.satin(Color("f8fbff")), q.blush], metal, q.blush, {"n": 16, "steps": 3})
			_swing(b, side, 0.112, 0.128, 0.13, [q.silk, q.second, q.blush], metal, q.lining, {"cut": "scallop", "teeth": 5.0, "drop": 0.045})
			for k in 6:
				var a := deg_to_rad([20.0, 62.0, 104.0, 146.0, 60.0, 120.0][k])
				var high := k >= 4
				C.ball(b, Vector3(side * (0.03 + sin(a) * (0.082 if not high else 0.04)), 0.04 + (0.05 if high else 0.0), cos(a) * 0.08 - 0.016), 0.046 if not high else 0.052, q.pearl, 8)
			for k in 3:
				C.petal(b, Vector3(side * 0.07, 0.09, -0.03), Basis(Vector3.BACK, -side * (0.3 + 0.42 * k)) * Basis(Vector3.UP, side * 0.3), 0.15 - 0.018 * k, 0.046, "leaf", [[q.gem, q.gem2, F.gem(Color("c0a8ff"))][k], F.gem(Color("ffffff"))], metal, {"both": true, "back": [q.gem, q.gem2, F.gem(Color("c0a8ff"))][k], "edge": 0.005, "rows": 4, "sway": side * 0.02})
		17:
			_swing(b, side, 0.12, 0.16, 0.14, [q.blush, light], metal, q.blush, {"n": 16, "steps": 3})
			_swing(b, side, 0.114, 0.13, 0.14, [q.pearl, q.pearl, F.pearl(Color("ffd0e0"))], metal, second, {"cut": "petal", "teeth": 6.0, "drop": 0.05, "n": 24})
			var turn := Basis(Vector3.BACK, -side * 0.5)
			C.ring(b, Vector3(side * 0.02, 0.0, -0.016), turn, 0.04, Vector2(0.05, 0.05), 8, 0.12, 0.078, "lotus", [F.pearl(Color("ffb8d0")), q.pearl], metal, -52.0, -180.0, 180.0, {"edge": 0.006, "rows": 4, "bulge": 0.2, "lean": -0.03}, true)
			C.ring(b, Vector3(side * 0.02, 0.0, -0.016), turn, 0.066, Vector2(0.03, 0.03), 6, 0.078, 0.058, "lotus", [second, second.lightened(0.3)], metal, -64.0, -150.0, 210.0, {"edge": 0.005, "rows": 3, "bulge": 0.2, "lean": -0.02}, true)
			C.gem(b, Vector3(side * 0.058, 0.082, -0.012), _out(side, 1.1), Vector3(0.036, 0.036, 0.022), q.gem, metal)
		_:
			# A wave breaking off each shoulder, pearls for its foam.
			_swing(b, side, 0.118, 0.158, 0.13, [q.blush, F.pearl(Color("f0fffa"))], metal, second, {"n": 16, "steps": 3})
			_swing(b, side, 0.112, 0.128, 0.12, [second, q.silk, q.blush], metal, second, {"cut": "scallop", "teeth": 5.0, "drop": 0.05})
			_lame(b, side, 0.124, -14.0, [F.scale(CORAL_DEEP), F.scale(CORAL)], metal, 0.0, 0.014, {"dip": 20.0, "rows": 3})
			B.wave(b, Vector3(side * 0.112, 0.09, -0.004), Basis(Vector3.UP, side * 0.25), 0.16, side, [second, F.satin(Color("2f9fd0")), F.pearl(Color("eafff8"))], metal, F.pearl(Color("f6fffc")))
			C.gem(b, Vector3(side * 0.07, 0.05, 0.088), Basis(Vector3.UP, side * 0.5), Vector3(0.034, 0.046, 0.02), F.gem(Color("5ceaf4")), metal, "drop")


# --- Hips: sash and bow, skirts of petals, trains ---------------------------------------------

const HZ := -0.018


static func _fall_rows(low: float, wide: float, fit := 1.0, top := 0.1) -> Array:
	return [Vector4(top + 0.055, 0.106 * fit, 0.098 * fit, HZ), Vector4(top, 0.12 * fit, 0.11 * fit, HZ), Vector4(top - 0.05, 0.142 * fit, 0.132 * fit, HZ), Vector4(lerpf(top - 0.05, low, 0.55), lerpf(0.142 * fit, wide, 0.62), lerpf(0.132 * fit, wide * 0.97, 0.62), HZ), Vector4(low, wide, wide * 0.97, HZ)]


## A skirt from the waist to [param low], open [param gap] degrees either side in front.
static func _skirt(b: Dictionary, low: float, wide: float, ramp: Array, gap: float, o := {}) -> void:
	var set := {"from": gap, "to": 360.0 - gap, "n": 28, "steps": 4, "folds": 7, "deep": 0.06, "inset": 0.014}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, _fall_rows(low, wide, o.get("slim", 1.0)), ramp, set)


## A ring of petals hung from the waist, [param r] out, [param tilt] degrees off the plumb.
static func _petals(b: Dictionary, n: int, r: float, y: float, long: float, wide: float, shape: String, ramp: Array, trim: Variant, tilt: float, from := 24.0, to := 336.0, o := {}) -> void:
	var set := {"edge": 0.008, "rows": 5, "bulge": 0.2}
	set.merge(o, true)
	C.ring(b, Vector3(0, 0, HZ), I, y, Vector2(r, r * 0.93), n, long, wide, shape, ramp, trim, -tilt, from, to, set, true)


## The broad sash, its cord and the flower on it.
static func _obi(b: Dictionary, q: Dictionary, tall: float, ramp: Array, trim: Variant, cord: Variant = null) -> void:
	C.robe(b, Vector3.ZERO, I, [Vector4(0.092 + tall, 0.133, 0.137, HZ + 0.004), Vector4(0.092, 0.14, 0.14, HZ + 0.002), Vector4(0.092 - tall * 0.9, 0.14, 0.137, HZ)], ramp, {"n": 22, "steps": 2, "trim": trim, "band": 0.008})
	if trim is Color:
		C.circlet(b, Vector3(0, 0.09 + tall, HZ + 0.004), I, Vector2(0.133, 0.137), 0.006, trim, null, 18)
	if cord is Color:
		C.circlet(b, Vector3(0, 0.092, HZ + 0.002), I, Vector2(0.14, 0.14), 0.01, cord, null, 18)


## The band between the legs, from the sash down: hung off the knees, ending above the shins.
static func _front(b: Dictionary, long: float, width: Variant, ramp: Array, metal: Color, o := {}, z := 0.114) -> void:
	var set := {"trim": metal, "edge": 0.009, "bulge": 0.12}
	set.merge(o, true)
	C.strip(b, C.fall(Vector3(0, 0.07, z), I, long * 0.9, 1.6 * long * long), Vector3(0, 0.1, 1), width, ramp, set)


static func _bow(b: Dictionary, q: Dictionary, s: float, ramp: Array, inside: Color, o := {}) -> void:
	B.bow(b, Vector3(0, 0.1, -0.158), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.1), s, ramp, inside.lerp(ramp[0], 0.62) if (ramp[0] as Color).get_luminance() > inside.get_luminance() else inside, q.metal, o)


static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var silk: Color = q.silk
	var rich: Color = q.rich
	var second: Color = q.second
	var blush: Color = q.blush
	var light: Color = q.light
	var metal: Color = q.metal
	if t < 2:
		# A short wrapped skirt and the workshop's apron, a roll of paper at the hip.
		_skirt(b, -0.14, 0.2, [light.darkened(0.1), light], 30.0, {"slim": 0.95, "steps": 3, "n": 20})
		_skirt(b, -0.1, 0.205, [silk, silk, silk.darkened(0.08)], 34.0, {"trim": second, "band": 0.013, "n": 22})
		C.petal(b, Vector3(0, 0.09, 0.106), C.down(Basis(Vector3.RIGHT, -0.3)), 0.21, 0.15, "tongue", [light, light, light.darkened(0.06)], second, {"rows": 5, "edge": 0.011, "bulge": 0.08})
		C.robe(b, Vector3.ZERO, I, [Vector4(0.128, 0.122, 0.114, HZ), Vector4(0.092, 0.132, 0.122, HZ), Vector4(0.054, 0.131, 0.121, HZ)], [second.lightened(0.06), second, second.darkened(0.1)], {"n": 20, "steps": 2, "folds": 4, "deep": 0.012, "gather": 1.0})
		B.bow(b, Vector3(0, 0.09, -0.146), Basis(Vector3.UP, PI), 0.08, [second, second.lightened(0.1)], second.darkened(0.16), light, {"tails": 0.13, "low": 0.0, "rise": 0.12})
		var roll := Basis(Vector3.BACK, 0.35) * Basis(Vector3.RIGHT, 0.2)
		C.turn(b, Vector3(-0.158, 0.02, 0.03), roll, [Vector2(0.0, 0.1), Vector2(0.024, 0.098), Vector2(0.026, 0.05), Vector2(0.026, -0.06), Vector2(0.0, -0.062)], [light.lightened(0.2), light, light, second, light.darkened(0.2)], 8)
		if t == 1:
			B.blossom(b, Vector3(0.06, 0.092, 0.118), Basis(Vector3.UP, 0.4), 0.026, q.bloom, metal)
		return
	if t < 4:
		# The dancer's skirt: scallops over scallops, a bow with long ends.
		_skirt(b, -0.2, 0.23, [light, blush], 26.0, {"slim": 0.95, "steps": 3, "trim": second, "band": 0.01})
		_skirt(b, -0.115, 0.226, [silk, rich, rich], 30.0, {"cut": "scallop", "teeth": 7.0, "folds": 7, "drop": 0.036, "trim": metal, "band": 0.011, "line": [second, 0.012]})
		_front(b, 0.22, 0.075, [light, blush], second, {"end": "round", "tip": 0.02}, 0.108)
		_obi(b, q, 0.04, [second, q.rose, second.darkened(0.08)], metal, light)
		B.blossom(b, Vector3(0.0, 0.094, 0.126), I, 0.03, q.bloom, metal)
		_bow(b, q, 0.115 + 0.01 * (t - 2), [second, second.lightened(0.12)], q.lining, {"tails": 0.2, "tail": [second, q.rose]})
		return
	if t < 7:
		# The long kimono, lapped in front, its lining turned out at the hem.
		_skirt(b, -0.262, 0.226, [blush, light], 25.0, {"slim": 0.94, "steps": 3, "folds": 5, "trim": second, "band": 0.011})
		_skirt(b, -0.225, 0.238, [silk, rich, rich], 30.0, {"folds": 5, "deep": 0.045, "trim": metal, "band": 0.011, "line": [second, 0.022], "lining": blush, "cut": "back", "drop": 0.03})
		_front(b, 0.29, func(u: float) -> float: return lerpf(0.09, 0.12, u), [q.rose, q.rose], metal, {"end": "round", "tip": 0.015})
		_obi(b, q, 0.05, [second, q.rose, second.darkened(0.06)], metal, F.satin(q.bloom[0]))
		B.blossom(b, Vector3(0.0, 0.094, 0.126), I, 0.038, q.bloom, metal, {"trim": metal})
		C.tassel(b, Vector3(0.05, 0.08, 0.128), Basis(Vector3.BACK, 0.1), 0.1, F.satin(q.bloom[0]), metal)
		_bow(b, q, 0.152 + 0.008 * (t - 4), [second, q.rose], q.lining, {"tails": 0.24 + 0.01 * (t - 4), "tail": [second, q.rose]})
		return
	if t < 10:
		# Petals over petals, a dancer's skirt that opens as she turns.
		var long := 0.2 + 0.012 * (t - 7)
		_skirt(b, -0.262, 0.228, [light, blush], 25.0, {"slim": 0.94, "steps": 3, "folds": 6, "trim": metal, "band": 0.01})
		_petals(b, 7, 0.126, 0.074, long + 0.075, 0.156, "round", [q.lining if t != 9 else second, second, second.lightened(0.15)], metal, 27.0)
		_petals(b, 8, 0.132, 0.078, long, 0.142, "round", [silk, rich, rich], metal, 36.0, 34.0, 326.0)
		_front(b, 0.3, 0.095, [q.rose, q.rose], metal, {"end": "point", "tip": 0.03})
		_obi(b, q, 0.05, [second, q.rose, second.darkened(0.06)], metal, light)
		C.brooch(b, Vector3(0, 0.094, 0.133), I, 0.032, metal, q.gem, 8, silk)
		for s: float in [-1.0, 1.0]:
			C.tassel(b, Vector3(s * 0.092, 0.07, 0.102), Basis(Vector3.BACK, s * 0.12), 0.12, light if t != 9 else second, metal)
		_bow(b, q, 0.17 + 0.008 * (t - 7), [second, q.rose], q.lining, {"tails": 0.27, "tail": [second, q.rose], "gem": [q.gem, metal]})
		return
	match t:
		10:
			# A plum blossom upside down: five great petals out of a green cup.
			_skirt(b, -0.268, 0.226, [q.lining, second], 25.0, {"slim": 0.92, "steps": 3, "folds": 6, "trim": metal, "band": 0.011})
			for k in 5:
				var a := deg_to_rad(52.0 + 64.0 * k)
				C.petal(b, Vector3(sin(a) * 0.12, 0.08, cos(a) * 0.112 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.42)), 0.345, 0.3, "heart", [silk, rich, blush, light], metal, {"rows": 6, "edge": 0.01, "bulge": 0.13, "notch": 0.07, "lean": 0.03, "curl": 0.02})
			_petals(b, 5, 0.134, 0.074, 0.17, 0.09, "leaf", [second.darkened(0.12), second, second.lightened(0.18)], metal, 38.0, 84.0, 276.0, {"lean": -0.02})
			_front(b, 0.31, 0.1, [q.rose, q.rose], metal, {"end": "point", "tip": 0.035})
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(s * 0.05, 0.075, 0.112), C.down(Basis(Vector3.UP, s * 0.4) * Basis(Vector3.RIGHT, -0.36)), 0.15, 0.074, "leaf", [second, second.lightened(0.18)], metal, {"rows": 4, "edge": 0.007, "sway": -s * 0.02})
			_obi(b, q, 0.046, [second, q.rose, second.darkened(0.06)], metal, blush)
			B.blossom(b, Vector3(0, 0.094, 0.139), I, 0.044, q.bloom, metal, {"trim": metal})
			_bow(b, q, 0.19, [second, q.rose, second.lightened(0.12)], q.lining, {"tails": 0.3, "tail": [second, q.rose], "gem": [q.gem2, metal]})
		11:
			# Long and slim: moonlit white under a parted blue coat, straight sashes.
			_skirt(b, -0.274, 0.236, [q.second, F.brocade(Color("f2f7ff")), F.brocade(Color("f2f7ff"))], 25.0, {"slim": 0.95, "steps": 4, "folds": 6, "trim": metal, "band": 0.012, "line": [silk, 0.02]})
			for s: float in [1.0, -1.0]:
				_skirt(b, -0.25, 0.268, [silk, rich, rich], 46.0, {"from": 46.0 if s > 0.0 else 194.0, "to": 166.0 if s > 0.0 else 314.0, "n": 14, "folds": 3, "slim": 1.03, "trim": metal, "band": 0.012, "line": [q.second, 0.018], "lining": q.second, "cut": "slope" if s > 0.0 else "rise", "drop": 0.025})
			_front(b, 0.32, func(u: float) -> float: return lerpf(0.085, 0.12, u), [F.brocade(Color("f2f7ff")), F.brocade(Color("f2f7ff"))], metal, {}, 0.108)
			for s: float in [-1.0, 1.0]:
				C.strip(b, C.fall(Vector3(s * 0.062, 0.06, 0.124), Basis(Vector3.UP, s * 0.12) * Basis(Vector3.BACK, s * 0.05), 0.3, 0.13), Vector3(0, 0.1, 1), 0.052, [silk, rich], {"trim": metal, "edge": 0.007, "end": "point", "tip": 0.03, "bulge": 0.16})
			_petals(b, 7, 0.136, 0.07, 0.1, 0.112, "heart", [q.second, F.brocade(Color("f4f8ff"))], metal, 32.0, 62.0, 298.0, {"rows": 4})
			_obi(b, q, 0.046, [silk, rich, silk], metal, q.second)
			B.moon(b, Vector3(0, 0.094, 0.147), I, 0.054, metal, 0.17)
			B.blossom(b, Vector3(0, 0.096, 0.146), I, 0.03, q.bloom2, metal)
			_bow(b, q, 0.17, [q.second, F.brocade(Color("f4f8ff"))], silk, {"tails": 0.34, "tail": [silk, rich], "end": "point", "low": 0.0, "rise": 0.42, "wide": 0.075, "gem": [q.gem, metal]})
			C.tassel(b, Vector3(0.09, 0.05, 0.112), I, 0.15, q.second, metal)
		12:
			# The peacock's train.
			_skirt(b, -0.27, 0.23, [q.lining, silk], 25.0, {"slim": 0.92, "steps": 3, "folds": 6, "trim": metal, "band": 0.011})
			for row in 3:
				var n: int = [7, 6, 3][row]
				for k in n:
					var u := (k + 0.5) / n
					var a := deg_to_rad(lerpf([66.0, 82.0, 122.0][row], [294.0, 278.0, 238.0][row], u))
					var back := 0.5 - 0.5 * cos(a)
					var face := C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.32 - 0.14 * row - 0.1 * back))
					B.eye(b, Vector3(sin(a) * 0.13, 0.08, cos(a) * 0.12 + HZ), face, [0.34, 0.27, 0.19][row] + 0.03 * back, [0.142, 0.13, 0.116][row], [silk, second, blush] if row != 1 else [q.lining, silk, second], metal, q.gem, F.gem(Color("3a1a9a")), {"both": false, "lean": -0.03, "rows": 4})
			_front(b, 0.31, 0.105, [rich, rich], metal, {"end": "point", "tip": 0.035, "gems": [q.gem, metal, Vector3(0.024, 0.032, 0.012), 3]})
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(s * 0.074, 0.075, 0.104), C.down(Basis(Vector3.UP, s * 0.55) * Basis(Vector3.RIGHT, -0.34)), 0.26, 0.105, "spear", [q.rose, q.rose], metal, {"rows": 4})
			_obi(b, q, 0.048, [silk, rich, silk], metal, second)
			C.brooch(b, Vector3(0, 0.094, 0.139), I, 0.042, metal, q.gem, 10, second)
			_bow(b, q, 0.165, [second, q.rose], q.lining, {"tails": 0.0, "low": 0.7, "gem": [q.gem, metal]})
		13:
			# The great sash tied in front; behind, the gown trails.
			_skirt(b, -0.285, 0.24, [blush, light], 25.0, {"slim": 0.92, "steps": 3, "folds": 6, "trim": metal, "band": 0.011, "cut": "back", "drop": 0.02})
			_skirt(b, -0.256, 0.25, [silk, rich, rich], 30.0, {"trim": metal, "band": 0.012, "line": [second, 0.026], "folds": 6, "lining": blush})
			_obi(b, q, 0.05, [second, q.rose, second], metal, F.satin(Color("ffb060")))
			_front(b, 0.32, func(u: float) -> float: return lerpf(0.1, 0.15, u), [q.rose, q.rose], metal, {"end": "point", "tip": 0.03, "edge": 0.011, "gems": [q.gem2, metal, Vector3(0.026, 0.03, 0.012), 2]}, 0.124)
			B.bow(b, Vector3(0, 0.082, 0.146), Basis(Vector3.RIGHT, 0.06), 0.132, [F.satin(Color("f0a030")), F.brocade(Color("e88a26"))], F.satin(Color("c8701e")), metal, {"low": 0.86, "rise": 0.22, "gem": [q.gem2, q.pale]})
			for s: float in [-1.0, 1.0]:
				C.tassel(b, Vector3(s * 0.1, 0.05, 0.112), Basis(Vector3.BACK, s * 0.12), 0.15, silk, metal)
		14:
			# Red pleats under a long white apron of silk.
			_skirt(b, -0.278, 0.244, [second.darkened(0.1), second, second], 25.0, {"slim": 0.95, "folds": 14, "deep": 0.05, "n": 42, "steps": 3, "trim": metal, "band": 0.011})
			for k in 3:
				var a := deg_to_rad(112.0 + 68.0 * k)
				C.petal(b, Vector3(sin(a) * 0.132, 0.08, cos(a) * 0.122 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.4)), 0.35 if k == 1 else 0.3, 0.23, "tongue", [silk, rich, rich], metal, {"rows": 5, "edge": 0.011, "bulge": 0.12})
			_front(b, 0.32, func(u: float) -> float: return lerpf(0.1, 0.13, u), [rich, rich], metal, {"end": "straight", "edge": 0.011, "gems": [q.gem2, metal, Vector3(0.024, 0.028, 0.012), 2]}, 0.12)
			for s: float in [-1.0, 1.0]:
				# Folded paper streamers.
				for k in 4:
					C.tablet(b, Vector3(s * (0.112 + (0.018 if k % 2 == 0 else -0.004)), 0.03 - 0.046 * k, 0.112 + 0.012 * k), Basis(Vector3.UP, s * 0.45) * Basis(Vector3.BACK, s * 0.12), 0.05, 0.052, 0.002, [[0.0, 0.0, F.CLOTH], [0.0, 0.004, F.CLOTH]].map(func(r: Array) -> Array: return [r[0], r[1], Color("fffaf4") if k % 2 == 0 else Color("f0e4e0")]))
			_obi(b, q, 0.046, [second, q.rose, second], metal, light)
			C.brooch(b, Vector3(0, 0.094, 0.139), I, 0.04, metal, q.gem, 12, second)
			_bow(b, q, 0.17, [silk, rich], second, {"tails": 0.33, "tail": [second, q.rose], "low": 0.7, "gem": [q.gem2, metal]})
		15:
			# Three falls of petals, from crimson down to snow, rain at their tips.
			_skirt(b, -0.276, 0.232, [blush, light], 25.0, {"slim": 0.92, "steps": 3, "folds": 6, "trim": metal, "band": 0.01})
			_petals(b, 8, 0.124, 0.062, 0.33, 0.16, "heart", [q.bloom[0], blush, light], metal, 26.0, 22.0, 338.0, {"notch": 0.05, "rows": 4})
			_petals(b, 7, 0.13, 0.07, 0.245, 0.155, "heart", [silk, second, blush], metal, 33.0, 32.0, 328.0, {"notch": 0.05, "rows": 4})
			_petals(b, 8, 0.134, 0.076, 0.155, 0.13, "heart", [silk, rich, silk], metal, 40.0, 28.0, 332.0, {"notch": 0.05, "rows": 4})
			_front(b, 0.32, 0.085, [rich, rich], metal, {"end": "point", "tip": 0.03, "gems": [q.gem, metal, Vector3(0.022, 0.034, 0.012), 3]})
			for k in 6:
				var a := deg_to_rad(52.0 + 51.2 * k)
				C.gem(b, Vector3(sin(a) * 0.246, -0.158, cos(a) * 0.236 + HZ), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.4), Vector3(0.024, 0.04, 0.016), q.gem, q.pale, "drop", 6)
			_obi(b, q, 0.048, [q.second, q.rose, q.second], metal, silk)
			B.blossom(b, Vector3(0, 0.094, 0.139), I, 0.048, q.bloom, metal, {"trim": metal})
			_bow(b, q, 0.2, [q.second, F.satin(Color("ffc4d4")), light], silk, {"tails": 0.31, "tail": [silk, q.second, blush], "gem": [q.gem, metal]})
		16:
			# Layers of evening sky, cloud at the hem.
			var white := F.satin(Color("f8fbff"))
			_skirt(b, -0.276, 0.244, [q.second, blush, white], 25.0, {"slim": 0.93, "folds": 8, "deep": 0.08, "steps": 3, "trim": metal, "band": 0.01})
			_skirt(b, -0.175, 0.25, [silk, q.second, blush], 26.0, {"folds": 7, "cut": "scallop", "teeth": 7.0, "drop": 0.05, "trim": metal, "band": 0.01, "deep": 0.08})
			_petals(b, 8, 0.134, 0.074, 0.14, 0.12, "round", [q.lining, silk, rich], metal, 36.0, 40.0, 320.0, {"rows": 4})
			_front(b, 0.31, func(u: float) -> float: return lerpf(0.085, 0.12, u), [silk, q.second, blush], metal, {"end": "swallow", "tip": 0.04})
			for s: float in [-1.0, 1.0]:
				C.strip(b, C.fall(Vector3(s * 0.08, 0.07, 0.11), Basis(Vector3.UP, s * 0.5) * Basis(Vector3.BACK, s * 0.16), 0.3, 0.09, s * 0.04), Vector3(s * 0.4, 0.1, 1), func(u: float) -> float: return lerpf(0.035, 0.075, u), [blush, white], {"trim": metal, "edge": 0.007, "end": "swallow", "tip": 0.04})
			for k in 8:
				var a := deg_to_rad(48.0 + 37.7 * k)
				C.ball(b, Vector3(sin(a) * 0.236, -0.262, cos(a) * 0.228 + HZ), 0.042 if k % 2 == 0 else 0.034, q.pearl, 7)
			_obi(b, q, 0.042, [silk, rich, silk], metal, white)
			C.gem(b, Vector3(0, 0.094, 0.143), I, Vector3(0.052, 0.052, 0.026), q.gem, metal, "diamond")
			_bow(b, q, 0.18, [blush, white], q.second, {"tails": 0.34, "tail": [silk, q.second, blush], "rise": 0.5, "low": 0.7, "gem": [q.gem2, metal]})
		17:
			# A lotus hung from the waist, jade under pearl.
			_skirt(b, -0.28, 0.236, [blush, light], 25.0, {"slim": 0.92, "steps": 3, "folds": 6, "trim": metal, "band": 0.011})
			_petals(b, 9, 0.124, 0.066, 0.335, 0.142, "lotus", [q.lining, second, F.satin(Color("8ae8c4"))], metal, 21.0, 22.0, 338.0, {"rows": 5})
			_petals(b, 8, 0.13, 0.072, 0.275, 0.146, "lotus", [F.pearl(Color("ffb4cc")), q.pearl, q.pearl], metal, 24.0, 34.0, 326.0, {"rows": 5})
			_petals(b, 9, 0.136, 0.076, 0.155, 0.11, "lotus", [q.pearl, F.pearl(Color("ffd8e4"))], metal, 31.0, 30.0, 330.0, {"rows": 4, "edge": 0.007})
			_front(b, 0.32, 0.09, [q.rose, q.rose], metal, {"end": "point", "tip": 0.035, "gems": [q.gem, metal, Vector3(0.024, 0.032, 0.012), 3]}, 0.12)
			_obi(b, q, 0.044, [second, q.rose, second], metal, q.pearl)
			B.blossom(b, Vector3(0, 0.094, 0.141), I, 0.05, [F.pearl(Color("ff9ec0")), q.pearl], metal, {"n": 8, "trim": metal, "inner": [F.pearl(Color("ffc0d4")), q.pearl]})
			for s: float in [-1.0, 1.0]:
				C.strip(b, C.fall(Vector3(s * 0.066, 0.06, 0.118), Basis(Vector3.UP, s * 0.35) * Basis(Vector3.BACK, s * 0.1), 0.29, 0.13), Vector3(s * 0.3, 0.1, 1), 0.042, [blush, light], {"trim": metal, "edge": 0.006, "end": "point", "tip": 0.025})
		_:
			# The sea drawn up round her: waves under scales, a fish's tail behind.
			var foam := F.pearl(Color("f4fffb"))
			_skirt(b, -0.276, 0.226, [second, second, second.lightened(0.12)], 25.0, {"slim": 0.92, "steps": 3, "folds": 7, "deep": 0.015, "trim": metal, "band": 0.011})
			for s: float in [1.0, -1.0]:
				_skirt(b, -0.24, 0.262, [F.satin(CORAL_DEEP), silk, blush, foam], 40.0, {"from": 40.0 if s > 0.0 else 186.0, "to": 174.0 if s > 0.0 else 320.0, "n": 21, "folds": 3.5, "deep": 0.09, "cut": "scallop", "teeth": 3.5, "drop": 0.05, "trim": metal, "band": 0.012, "slim": 1.0, "lining": second, "inset": 0.024})
			_petals(b, 9, 0.136, 0.076, 0.14, 0.112, "round", [F.scale(CORAL_DEEP), F.scale(CORAL)], metal, 36.0, 40.0, 320.0, {"rows": 4})
			for s: float in [-1.0, 1.0]:
				# The tail's two fins, sweeping out and back.
				C.petal(b, Vector3(s * 0.05, 0.03, -0.176), C.down(Basis(Vector3.UP, PI - s * 0.34) * Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.BACK, -s * 0.3)), 0.4, 0.15, "leaf", [silk, blush, foam], metal, {"rows": 6, "edge": 0.009, "bulge": 0.16, "sway": -s * 0.08, "both": true, "back": [second, second]})
				C.petal(b, Vector3(s * 0.076, 0.075, 0.106), C.down(Basis(Vector3.UP, s * 0.5) * Basis(Vector3.RIGHT, -0.34)), 0.27, 0.11, "leaf", [q.rose, q.rose], metal, {"rows": 5, "edge": 0.009, "sway": -s * 0.03})
			_front(b, 0.33, func(u: float) -> float: return lerpf(0.075, 0.105, u), [rich, rich], metal, {"end": "point", "tip": 0.04, "edge": 0.01, "gems": [q.gem, metal, Vector3(0.026, 0.034, 0.014), 3]}, 0.122)
			_obi(b, q, 0.036, [second, F.scale(CORAL), second], metal)
			C.studs(b, Vector3(0, 0.092, HZ), I, Vector2(0.145, 0.145), [-70.0, -44.0, 44.0, 70.0], Vector3(0.028, 0.028, 0.018), foam, metal)
			C.brooch(b, Vector3(0, 0.09, 0.145), I, 0.042, metal, F.gem(Color("5ceaf4")), 10, q.pearl)


# --- Head --------------------------------------------------------------------------------

const BROW := Vector3(0, 0.2, 0.004)


static func _lean() -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(-8.0))


## A circlet on the brow, stones in it. A tall one grows upwards: the brows stay clear.
static func _band(b: Dictionary, q: Dictionary, tall: float, inlay: Variant, stones := [], size := 0.02) -> void:
	var at := BROW + Vector3(0, maxf(0.0, tall - 0.011), 0)
	C.circlet(b, at, _lean(), Vector2(0.19, 0.18), tall, q.metal, inlay, 24)
	if not stones.is_empty():
		C.studs(b, at, _lean(), Vector2(0.196, 0.186), stones, Vector3(size, size * 1.2, size * 0.5), q.gem, q.metal)


static func _on(deg: float, y: float, out := 0.212) -> Vector3:
	var a := deg_to_rad(deg)
	return BROW + _lean() * Vector3(sin(a) * out, 0.012 + y, cos(a) * (out - 0.01))


static func _face(deg: float, up := 0.0) -> Basis:
	return _lean() * Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.RIGHT, -up)


## A leaf standing on the circlet at [param deg].
static func _stand(b: Dictionary, deg: float, h: float, w: float, shape: String, ramp: Array, metal: Variant, o := {}, tip := 0.0) -> void:
	var a := deg_to_rad(deg)
	var set := {"both": true, "edge": 0.009, "bulge": 0.14, "rows": 5}
	set.merge(o, true)
	C.petal(b, BROW + _lean() * Vector3(sin(a) * 0.196, 0.012, cos(a) * 0.186), _lean() * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(tip)), h, w, shape, ramp, metal, set)


## A long hairpin from [param at], [param deg] degrees off upright, a jewel at its end.
static func _pin(b: Dictionary, at: Vector3, basis: Basis, deg: float, long: float, wide: float, metal: Color, end: Color, hang: Variant = null) -> void:
	var a := deg_to_rad(deg)
	C.beam(b, at, basis, a, 0.0, long, wide, metal)
	var tip := at + basis * Vector3(sin(a), cos(a), 0) * long * 0.97
	C.ball(b, tip, wide * 0.62, end, 7)
	if hang is Color:
		C.tassel(b, tip - Vector3(0, wide * 0.4, 0), I, 0.1, hang, metal)


static func _head(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	if t < 2: _kerchief(b, q)
	elif t < 4: _straw(b, q)
	elif t < 7: _fan_pin(b, q)
	elif t < 10: _little_parasol(b, q)
	else:
		match t:
			10: _peony(b, q)
			11: _moon_fan(b, q)
			12: _peacock_crown(b, q)
			13: _pins(b, q)
			14: _sun(b, q)
			15: _weeping(b, q)
			16: _rainbow(b, q)
			17: _lotus(b, q)
			_: _shell(b, q)


## A twisted kerchief and a paper pinwheel.
static func _kerchief(b: Dictionary, q: Dictionary) -> void:
	var cloth: Color = q.second
	C.robe(b, BROW, _lean(), [Vector4(0.024, 0.186, 0.176, 0), Vector4(0.008, 0.2, 0.19, 0), Vector4(-0.012, 0.2, 0.19, 0), Vector4(-0.024, 0.188, 0.178, 0)], [cloth.lightened(0.1), cloth, cloth.darkened(0.12)], {"n": 26, "steps": 3, "folds": 13, "deep": 0.012, "gather": 1.0})
	var knot := _on(-62.0, 0.0, 0.206)
	C.ball(b, knot, 0.026, cloth, 7)
	for k in 2:
		C.petal(b, knot, _face(-62.0) * Basis(Vector3.BACK, 0.5 + 0.9 * k), 0.085, 0.056, "leaf", [cloth, cloth.lightened(0.12)], null, {"rows": 3, "both": true})
	for k in q.t + 1:
		_pinwheel(b, _on(52.0 - 24.0 * k, 0.05 + 0.036 * k, 0.216 - 0.02 * k), _face(52.0 - 24.0 * k, 0.2), 0.078 - 0.018 * k, [q.silk, q.light] if k == 0 else [cloth, q.light], q.metal)


## Eight folded paper sails round a pin.
static func _pinwheel(b: Dictionary, at: Vector3, basis: Basis, r: float, papers: Array, pin: Color) -> void:
	for k in 8:
		var turn := basis * Basis(Vector3.BACK, TAU * k / 8.0)
		var paper: Color = papers[k % 2]
		C.sheet(b, [[at, at + turn * Vector3(-0.24, 0.62, 0.2) * r], [at + turn * Vector3(0.36, 0.5, 0.02) * r, at + turn * Vector3(0.1, 1.0, 0.04) * r]], [[paper.darkened(0.1), paper], [paper.darkened(0.16), paper.lightened(0.05)]], basis.z)
	C.ball(b, at + basis.z * r * 0.2, r * 0.17, pin, 6)


## The tea house's straw hat, worn well back.
static func _straw(b: Dictionary, q: Dictionary) -> void:
	var straw := Color("e4bf74")
	var at := Vector3(0, 0.234, -0.05)
	var turn := Basis(Vector3.BACK, 0.1) * Basis(Vector3.RIGHT, -0.34)
	C.turn(b, at, turn, [Vector2(0.0, 0.146), Vector2(0.034, 0.132), Vector2(0.13, 0.072), Vector2(0.13, 0.076), Vector2(0.2, 0.034), Vector2(0.2, 0.038), Vector2(0.262, 0.004), Vector2(0.266, -0.006), Vector2(0.17, 0.03), Vector2(0.06, 0.08)], [straw.darkened(0.2), straw, straw, straw.lightened(0.12), straw, straw.lightened(0.12), straw, q.second, straw.darkened(0.35), straw.darkened(0.45)], 22)
	C.robe(b, at, turn, [Vector4(0.074, 0.13, 0.13, 0), Vector4(0.05, 0.176, 0.176, 0)], [q.second, q.second], {"n": 22, "steps": 1, "trim": q.metal, "band": 0.006})
	var side := turn * Basis(Vector3.UP, 0.72) * Basis(Vector3.RIGHT, -0.3)
	B.bow(b, at + turn * Vector3(0.172, 0.0, 0.196), side, 0.08, [q.second, (q.second as Color).lightened(0.15)], q.silk, q.metal, {"low": 0.0, "rise": 0.2})
	B.blossom(b, at + turn * Vector3(0.178, 0.002, 0.203), side, 0.052, q.bloom, q.metal, {"inner": [q.bloom[0], q.bloom[1]]} if q.t == 3 else {})
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(Vector3(s * 0.07, 0.23, -0.196), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * 0.14), 0.24, 0.06, s * 0.03), Vector3(0, 0, -1), 0.046, [q.second, q.rose], {"trim": q.metal, "edge": 0.005, "end": "swallow", "tip": 0.03})


## A folded fan standing in the hair, a peony at its foot, flowers hanging by the cheek.
static func _fan_pin(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	C.robe(b, BROW, _lean(), [Vector4(0.014, 0.189, 0.179, 0), Vector4(0.0, 0.196, 0.186, 0), Vector4(-0.014, 0.19, 0.18, 0)], [q.second, q.rose, q.second], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.006})
	var face := Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.12)
	var root := Vector3(0.142, 0.268, 0.03)
	B.fan(b, root + Vector3(0.01, 0.0, -0.03), face * Basis(Vector3.BACK, -0.5), 0.07, 0.205 + 0.012 * (t - 4), -74.0, 74.0, 10, [[q.silk, q.rich, q.second], [q.lining, q.silk, q.blush]], q.metal, q.metal, {"fold": 0.022, "sticks": 0.02})
	B.blossom(b, root, face, 0.078, q.bloom, q.metal, {"inner": q.bloom, "n": 6})
	B.blossom(b, root + face * Vector3(-0.082, 0.022, -0.004), face, 0.04, q.bloom2, q.metal)
	for k in 2:
		C.petal(b, root + face * Vector3(0.02, -0.02, -0.01), face * Basis(Vector3.BACK, -1.75 - 0.7 * k), 0.1, 0.05, "leaf", [Color("3a8a4a"), Color("8ad07a")], null, {"rows": 3, "both": true})
	for k in 1 + int(t == 6):
		B.strand(b, Vector3(0.2 - 0.004 * k, 0.215, 0.06 - 0.034 * k), I, 0.17 - 0.03 * k, 3, 0.028, [q.bloom, q.bloom2], q.metal, q.gem)
	_pin(b, Vector3(-0.13, 0.29, -0.02), Basis(Vector3.UP, -0.3), -52.0, 0.17, 0.028, q.metal, q.gem, q.second)


## The class's own hat: a painted parasol tipped over the left ear, a garland under it.
static func _little_parasol(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	_band(b, q, 0.014, q.second)
	for k in 7:
		var deg := lerpf(-66.0, 40.0, k / 6.0)
		B.blossom(b, _on(deg, 0.022 + 0.014 * (k % 2)), _face(deg, 0.2), 0.044 if k % 2 == 0 else 0.034, q.bloom if k % 2 == 0 else q.bloom2, q.metal)
	var turn := Basis(Vector3.BACK, -0.46) * Basis(Vector3.RIGHT, -0.24)
	var at := Vector3(0.075, 0.325, -0.03)
	var r := 0.205 + 0.008 * (t - 7)
	B.parasol(b, at, turn, r, 0.115, 8, [q.rich, F.brocade(q.light) if t != 9 else q.rose], q.metal, q.metal, {"rim": 0.12, "beads": q.pale})
	C.turn(b, at + turn * Vector3(0, 0.11, 0), turn, [Vector2(0.0, 0.092), Vector2(0.01, 0.05), Vector2(0.026, 0.034), Vector2(0.014, 0.02), Vector2(0.03, 0.0)], [q.pale, q.metal], 7)
	for k in 2:
		var a := deg_to_rad(72.0 + 52.0 * k)
		B.strand(b, at + turn * Vector3(sin(a) * r, -0.004, cos(a) * r), I, 0.15 - 0.02 * k, 2, 0.028, [q.bloom, q.bloom2], q.metal, q.gem)
	if t == 9:
		for k in 5:
			_stand(b, (k - 2) * 20.0, 0.085 - 0.014 * absf(k - 2.0), 0.056, "lotus", [q.silk, q.blush], q.metal, {"rows": 4, "edge": 0.007})
		C.gem(b, _on(0, 0.02, 0.222), _face(0), Vector3(0.03, 0.04, 0.016), q.gem, q.metal, "drop")


## ★50: a flower as large as the face, a garland running from it, a gold butterfly.
static func _peony(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.013, q.second)
	var face := Basis(Vector3.UP, 0.55) * Basis(Vector3.RIGHT, -0.5)
	var root := Vector3(0.128, 0.315, 0.045)
	for k in 6:
		C.petal(b, root - face.z * 0.012, face * Basis(Vector3.BACK, [-0.5, -1.35, -2.2, 0.55, 1.4, 2.6][k]), [0.25, 0.27, 0.23, 0.24, 0.2, 0.17][k], 0.105, "leaf", [(q.second as Color).darkened(0.15), q.second, (q.second as Color).lightened(0.25)], q.metal, {"both": true, "back": q.second, "rows": 5, "edge": 0.007, "curl": -0.02})
	B.peony(b, root, face, 0.168, [q.bloom[0], F.satin(Color("ff9abc")), q.bloom[1]], q.metal, q.metal)
	for k in 8:
		var deg := lerpf(-104.0, 26.0, k / 7.0)
		B.blossom(b, _on(deg, 0.02 + 0.016 * (k % 2)), _face(deg, 0.2), 0.05 if k % 2 == 0 else 0.036, q.bloom if k % 2 == 1 else q.bloom2, q.metal)
	for k in 3:
		B.strand(b, Vector3(0.208 - 0.006 * k, 0.22, 0.05 - 0.036 * k), I, 0.21 - 0.035 * k, 4, 0.027, [q.bloom2, q.bloom], q.metal, q.gem)
	# The butterfly.
	var fly := Vector3(-0.125, 0.33, 0.06)
	var wing := Basis(Vector3.UP, -0.5) * Basis(Vector3.BACK, 0.35)
	for s: float in [-1.0, 1.0]:
		C.petal(b, fly, wing * Basis(Vector3.UP, s * 0.5) * Basis(Vector3.BACK, -s * 0.85), 0.115, 0.086, "heart", [q.pale, F.gem(Color("ffd070"))], q.metal, {"both": true, "edge": 0.007, "rows": 4})
		C.petal(b, fly, wing * Basis(Vector3.UP, s * 0.5) * Basis(Vector3.BACK, -s * 2.0), 0.075, 0.056, "round", [q.gem2, F.gem(Color("ffc0d8"))], q.metal, {"both": true, "edge": 0.006, "rows": 3})
	C.ball(b, fly + wing.z * 0.01, 0.016, q.metal, 6)
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(Vector3(s * 0.08, 0.2, -0.2), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * 0.14), 0.27, 0.06, s * 0.03), Vector3(0, 0, -1), 0.054, [q.second, q.blush], {"trim": q.metal, "edge": 0.006, "end": "swallow", "tip": 0.035})


## ★100: a silver fan open behind the head, a crescent moon on the brow.
static func _moon_fan(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.018, q.silk, [-60.0, -36.0, 36.0, 60.0])
	B.fan(b, Vector3(0, 0.25, -0.12), Basis(Vector3.RIGHT, -0.1), 0.18, 0.38, -86.0, 86.0, 16, [[q.silk, q.rich, F.satin(Color("7ab4ff"))], [q.second, F.satin(Color("f6faff")), F.satin(Color("ffffff"))]], q.metal, q.metal, {"fold": 0.03, "sticks": 0.12, "beads": q.gem, "rim": 0.03})
	B.moon(b, _on(0, 0.096, 0.216), _face(0, -0.1), 0.094, q.pale, 0.19)
	C.gem(b, _on(0, 0.1, 0.22), _face(0, -0.1), Vector3(0.056, 0.056, 0.03), q.gem, q.metal)
	for s: float in [-1.0, 1.0]:
		for k in 2:
			_stand(b, s * (28.0 + 22.0 * k), 0.1 - 0.024 * k, 0.05, "leaf", [q.gem, F.gem(Color("e8faff"))], q.metal, {"rows": 4, "edge": 0.007}, 4.0)
		B.blossom(b, _on(s * 74.0, 0.03, 0.216), _face(s * 74.0, 0.15), 0.062, q.bloom, q.metal, {"trim": q.metal, "inner": q.bloom2})
		B.strand(b, _on(s * 80.0, -0.005, 0.214), I, 0.2, 3, 0.022, [q.bloom, q.bloom2], q.metal, q.gem)
		C.tassel(b, _on(s * 98.0, 0.0, 0.212), I, 0.2, q.silk, q.metal)


## ★150: a golden peacock over the brow, its feathers spread behind.
static func _peacock_crown(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	_band(b, q, 0.02, q.silk, [-66.0, -44.0, 44.0, 66.0])
	var c := Vector3(0, 0.26, -0.12)
	for k in 9:
		var a := deg_to_rad((k - 4) * 20.0)
		var turn := Basis(Vector3.RIGHT, -0.12) * Basis(Vector3.BACK, -a)
		B.eye(b, c + turn * Vector3(0, 0.13, 0.004 * (k % 2)), turn, 0.31 if k % 2 == 0 else 0.25, 0.128, [q.silk, q.second, q.blush] if k % 2 == 0 else [q.lining, q.silk, F.satin(Color("b48aff"))], metal, q.gem, F.gem(Color("3a1a9a")), {"rows": 5, "back": [q.silk, q.second]})
	for s: float in [-1.0, 1.0]:
		C.wing(b, _on(s * 20.0, 0.024, 0.206), _lean() * Basis(Vector3.UP, 0.62 if s > 0.0 else PI - 0.62), 0.2, 4, [metal, metal], q.pale, 74.0, 6.0, 0.34, true)
		B.strand(b, _on(s * 86.0, 0.0, 0.214), I, 0.2, 3, 0.026, [q.bloom2, q.bloom], metal, q.gem)
	# The bird: breast, neck, head and crest.
	var brow := _on(0, 0.03, 0.212)
	C.gem(b, brow, _face(0), Vector3(0.056, 0.066, 0.034), F.gem(Color("18b8c0")), metal, "drop")
	C.scroll(b, brow, _face(0), [Vector3(0, 0.02, 0.004), Vector3(0, 0.075, -0.012), Vector3(0, 0.125, 0.012), Vector3(0, 0.146, 0.036)], 0.019, metal, false)
	C.ball(b, brow + _lean() * Vector3(0, 0.15, 0.038), 0.021, metal, 8)
	C.turn(b, brow + _lean() * Vector3(0, 0.146, 0.054), _lean() * Basis(Vector3.RIGHT, 1.9), [Vector2(0.0, 0.03), Vector2(0.01, 0.0)], [q.pale, metal], 5)
	for k in 3:
		C.petal(b, brow + _lean() * Vector3(0, 0.162, 0.03), _lean() * Basis(Vector3.BACK, (k - 1) * 0.55) * Basis(Vector3.RIGHT, -0.2), 0.06, 0.026, "leaf", [q.second, q.gem], null, {"rows": 3, "both": true})


## ★200: two lacquer combs and eight broad gold pins like rays.
static func _pins(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	_band(b, q, 0.017, q.silk, [-50.0, -25.0, 25.0, 50.0])
	var back := Vector3(0, 0.27, -0.03)
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var deg: float = s * (28.0 + 25.0 * k)
			var a := deg_to_rad(deg)
			var turn := Basis(Vector3.UP, s * 0.2)
			var long: float = [0.33, 0.36, 0.34, 0.29][k]
			var root := back + turn * Vector3(sin(a), cos(a), 0) * 0.1 + Vector3(0, 0, -0.018 * k)
			C.petal(b, root, turn * Basis(Vector3.BACK, -a), long, 0.044, "flare", [metal.darkened(0.1), metal, q.pale], null, {"both": true, "back": metal, "rows": 2, "bulge": 0.3})
			var tip := root + turn * Vector3(sin(a), cos(a), 0) * long
			B.blossom(b, tip + Vector3(0, 0, 0.014), turn, 0.05, [q.silk, F.satin(q.blush)] if k % 2 == 0 else [metal, q.pale], q.gem, {"trim": metal})
			if k >= 2:
				C.tassel(b, tip - Vector3(0, 0.03, 0), I, 0.12, q.silk, metal)
	for k in 2:
		C.plaque(b, Vector3(0, 0.272 + 0.055 * k, 0.142 - 0.058 * k), Basis(Vector3.RIGHT, -0.42 - 0.12 * k), _comb(0.142 - 0.022 * k), metal, F.satin(q.silk) if k == 0 else q.second, 0.012, 0.8, true)
	# The black sun, ringed in fire, over the combs.
	var sun := Vector3(0, 0.425, -0.02)
	for k in 10:
		C.beam(b, sun, I, TAU * k / 10.0, 0.06, 0.075 if k % 2 == 0 else 0.05, 0.034, metal if k % 2 == 0 else q.gem2)
	C.plaque(b, sun, I, C.round_line(0.078, 0.078, 16), metal, F.gem(Color("1a0c18")), 0.014, 0.76, true)
	for s: float in [-1.0, 1.0]:
		B.blossom(b, _on(s * 72.0, 0.03, 0.212), _face(s * 72.0, 0.2), 0.07, q.bloom2, metal, {"trim": metal, "n": 6, "inner": [q.silk, F.satin(q.blush)]})
		for k in 2:
			B.strand(b, _on(s * (76.0 + 16.0 * k), 0.0, 0.214), I, 0.21 - 0.05 * k, 3, 0.024, [[metal, q.pale], q.bloom2], metal, q.gem2)


## A comb's half moon, flat below.
static func _comb(r: float) -> Array:
	var out := [Vector2(-r, -r * 0.16), Vector2(r, -r * 0.16)]
	for k in 11:
		var a := PI * k / 10.0
		out.append(Vector2(cos(a) * r, sin(a) * r * 0.62))
	return out


## Divine: the sun itself behind the head, red cords and paper streamers.
static func _sun(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var red: Color = q.second
	_band(b, q, 0.019, red, [-56.0, -30.0, 30.0, 56.0])
	var c := Vector3(0, 0.34, -0.17)
	C.hoop(b, c, I, 0.19, 0.015, metal, 0.0, 360.0, 26)
	C.hoop(b, c, I, 0.232, 0.008, red, 0.0, 360.0, 26)
	for k in 16:
		var long := k % 2 == 0
		# (short towards the nape, off the wings' roots)
		var near := lerpf(1.0, 0.5, smoothstep(0.1, 0.8, -cos(TAU * k / 16.0)))
		C.petal(b, c + Basis(Vector3.BACK, TAU * k / 16.0) * Vector3(0, 0.2, 0), Basis(Vector3.BACK, TAU * k / 16.0), (0.15 if long else 0.1) * near, 0.06 if long else 0.05, "leaf", [metal, q.pale] if long else [red, F.satin(Color("ff8a94"))], metal, {"both": true, "back": metal, "rows": 4, "edge": 0.007})
	for k in 3:
		_stand(b, (k - 1) * 26.0, 0.13 if k == 1 else 0.085, 0.085 if k == 1 else 0.062, "lotus", [q.silk, q.light], metal, {"rows": 5, "bulge": 0.2})
	C.gem(b, _on(0, 0.05, 0.222), _face(0), Vector3(0.036, 0.05, 0.02), q.gem, q.pale, "drop")
	for s: float in [-1.0, 1.0]:
		B.blossom(b, _on(s * 66.0, 0.026, 0.214), _face(s * 66.0, 0.15), 0.06, q.bloom, metal, {"trim": metal, "inner": q.bloom2})
		C.tassel(b, _on(s * 72.0, -0.012, 0.216), I, 0.19, red, metal)
		for k in 4:
			C.tablet(b, Vector3(s * (0.212 + (0.017 if k % 2 == 0 else -0.004)), 0.17 - 0.044 * k, 0.012 - 0.006 * k), Basis(Vector3.UP, s * 0.95), 0.048, 0.05, 0.002, [[0.0, 0.0, Color("fffaf4") if k % 2 == 0 else Color("efe2de")], [0.0, 0.004, Color("fffaf4") if k % 2 == 0 else Color("efe2de")]])


## ★250: a weeping cherry of a parasol, two storeys of petals with flowers raining from it.
static func _weeping(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	_band(b, q, 0.015, q.silk)
	for k in 5:
		var deg := (k - 2) * 22.0
		B.blossom(b, _on(deg, 0.022), _face(deg, 0.15), 0.048 - 0.006 * absf(k - 2.0), q.bloom if k % 2 == 0 else q.bloom2, metal, {"trim": metal} if k == 2 else {})
	var lean := Basis(Vector3.RIGHT, -0.26)
	var at := Vector3(0, 0.33, -0.05)
	var r := 0.27
	B.parasol(b, at, lean, r, 0.13, 10, [q.rich, F.brocade(Color("ff9cb8"))], metal, metal, {"rim": 0.14, "band": 0.1, "beads": q.gem})
	B.parasol(b, at + lean * Vector3(0, 0.1, 0), lean, r * 0.6, 0.095, 10, [q.blush, q.light], metal, metal, {"rim": 0.18, "band": 0.12, "across": 2, "rib": 0.009})
	C.turn(b, at + lean * Vector3(0, 0.185, 0), lean, [Vector2(0.0, 0.125), Vector2(0.012, 0.075), Vector2(0.03, 0.05), Vector2(0.034, 0.032), Vector2(0.018, 0.018), Vector2(0.036, 0.0)], [F.gem(Color("e8fcff")), q.gem, q.gem, q.gem, metal, metal], 8)
	for k in 8:
		# Round the sides and the back; the face stays clear.
		var deg: float = [70.0, 102.0, 134.0, 164.0, 196.0, 226.0, 258.0, 290.0][k]
		var a := deg_to_rad(deg)
		var long: float = [0.2, 0.27, 0.23, 0.17, 0.17, 0.23, 0.27, 0.2][k]
		B.strand(b, at + lean * Vector3(sin(a) * r * 1.03, -0.004, cos(a) * r * 1.03), I, long, 3 if long > 0.2 else 2, 0.036, [q.bloom, q.bloom2, [q.blush, q.light]], metal, q.gem)
	var face := Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, -0.85)
	B.blossom(b, at + lean * Vector3(0.12, 0.078, 0.16), face, 0.09, q.bloom, metal, {"trim": metal, "n": 6, "inner": q.bloom2})
	B.blossom(b, at + lean * Vector3(0.03, 0.08, 0.2), Basis(Vector3.RIGHT, -0.8), 0.054, q.bloom2, metal, {"trim": metal})
	B.blossom(b, at + lean * Vector3(0.205, 0.05, 0.08), Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, -0.85), 0.05, q.bloom, metal)


## ★350: a rainbow for a crown, its feet in cloud, crystals under it.
static func _rainbow(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var white := F.satin(Color("f8fbff"))
	_band(b, q, 0.017, q.second, [-60.0, -40.0, -20.0, 20.0, 40.0, 60.0])
	var c := Vector3(0, 0.27, -0.03)
	var tints := [Color("ff7a9c"), Color("ffc85a"), Color("7ae8a8"), Color("5ac0ff"), Color("a884ff")]
	var turn := Basis(Vector3.RIGHT, -0.12)
	for k in tints.size():
		for face: float in [1.0, -1.0]:
			var rows := [[], []]
			var dye := [[], []]
			for j in 17:
				var a := lerpf(-PI * 0.5, PI * 0.5, j / 16.0)
				for e in 2:
					rows[e].append(c + turn * Vector3(sin(a) * (0.262 - 0.021 * (k + e)), cos(a) * (0.262 - 0.021 * (k + e)), face * 0.012))
					dye[e].append(F.gem(tints[k]) if e == 0 else F.gem(tints[k].lightened(0.18)))
			C.sheet(b, rows, dye, turn * Vector3(0, 0, face))
	C.hoop(b, c, turn, 0.268, 0.011, metal, -90.0, 90.0, 18)
	C.hoop(b, c, turn, 0.154, 0.007, metal, -90.0, 90.0, 14)
	# A star of crystal hung under the arch.
	for k in 8:
		C.beam(b, c + turn * Vector3(0, 0.268, 0.004), turn, TAU * k / 8.0, 0.0, 0.074 if k % 2 == 0 else 0.042, 0.034, q.pale if k % 2 == 0 else metal)
	C.gem(b, c + turn * Vector3(0, 0.268, 0.014), turn, Vector3(0.044, 0.044, 0.024), q.gem, metal, "diamond")
	for s: float in [-1.0, 1.0]:
		for k in 6:
			C.ball(b, Vector3(s * [0.2, 0.262, 0.232, 0.29, 0.165, 0.225][k], [0.252, 0.262, 0.302, 0.232, 0.285, 0.24][k], [0.02, -0.03, -0.03, -0.045, 0.05, -0.085][k]), [0.05, 0.056, 0.046, 0.036, 0.036, 0.044][k], q.pearl, 8)
		B.strand(b, _on(s * 84.0, -0.01, 0.22), I, 0.19, 3, 0.026, [q.bloom, q.bloom2], metal, q.gem)
		C.strip(b, Tailor.curve([Vector3(s * 0.2, 0.24, -0.08), Vector3(s * 0.29, 0.21, -0.14), Vector3(s * 0.34, 0.1, -0.16), Vector3(s * 0.43, 0.06, -0.2)], 3), [Vector3(0, 1, 0.4), Vector3(s, 0.6, 0.5), Vector3(s * 0.5, 0.8, 0.5)], 0.06, [q.second, q.blush, white], {"trim": metal, "edge": 0.006, "end": "swallow", "tip": 0.04})
	for k in 7:
		var tall: float = [0.06, 0.082, 0.1, 0.15, 0.1, 0.082, 0.06][k]
		_stand(b, (k - 3) * 17.0, tall, 0.05, "leaf", [q.gem, F.gem(Color("f0fcff"))] if k % 2 == 1 else [q.gem2, F.gem(Color("fff0fa"))], metal, {"rows": 4, "edge": 0.006})
	C.gem(b, _on(0, 0.02, 0.222), _face(0), Vector3(0.032, 0.042, 0.018), q.gem2, metal, "drop")


## ★500: a wheel of pearl petals, a lotus crown and the royal parasol in three storeys.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var rosy := F.pearl(Color("ffb8d0"))
	_band(b, q, 0.02, q.second, [-72.0, -48.0, -24.0, 24.0, 48.0, 72.0])
	for k in 9:
		var deg := (k - 4) * 21.0
		_stand(b, deg, 0.135 - 0.017 * absf(k - 4.0), 0.078, "lotus", [rosy, q.pearl] if k % 2 == 0 else [q.second, F.satin(Color("9af0cc"))], metal, {"rows": 5, "bulge": 0.24, "back": q.pearl}, 8.0)
	C.gem(b, _on(0, 0.046, 0.226), _face(0), Vector3(0.04, 0.056, 0.022), q.gem, q.pale, "drop")
	var c := Vector3(0, 0.33, -0.17)
	C.hoop(b, c, I, 0.2, 0.012, metal, 0.0, 360.0, 28)
	for k in 12:
		if k in [5, 6, 7]:
			continue
		var turn := Basis(Vector3.BACK, TAU * k / 12.0)
		C.petal(b, c + turn * Vector3(0, 0.204, 0), turn, 0.15 if k not in [4, 8] else 0.105, 0.104, "lotus", [rosy, q.pearl, q.pearl], metal, {"both": true, "back": [rosy, q.pearl], "rows": 5, "edge": 0.007, "bulge": 0.14})
		C.gem(b, c + turn * Vector3(0, 0.2, 0.012), turn, Vector3(0.024, 0.03, 0.014), q.gem if k % 2 == 0 else q.gem2, metal, "oval", 6)
	var lean := Basis(Vector3.RIGHT, -0.12)
	var at := Vector3(0, 0.322, -0.03)
	C.turn(b, at, lean, [Vector2(0.012, 0.21), Vector2(0.012, 0.0), Vector2(0.06, -0.03)], [metal, metal, metal], 8)
	for k in 3:
		B.parasol(b, at + lean * Vector3(0, 0.082 * k, 0), lean, [0.13, 0.092, 0.058][k], 0.062, 8, [q.pearl, rosy if k != 1 else q.second], metal, metal, {"rim": 0.0, "up": 0.12, "across": 2, "band": 0.16, "rib": 0.006})
	C.turn(b, at + lean * Vector3(0, 0.21, 0), lean, [Vector2(0.0, 0.17), Vector2(0.008, 0.08), Vector2(0.02, 0.052), Vector2(0.012, 0.03), Vector2(0.024, 0.0)], [q.pale, metal], 8)
	for s: float in [-1.0, 1.0]:
		B.blossom(b, _on(s * 78.0, 0.014, 0.216), _face(s * 78.0, 0.1), 0.056, [rosy, q.pearl], metal, {"n": 8, "trim": metal, "inner": [rosy, q.pearl]})
		B.strand(b, _on(s * 80.0, -0.012, 0.22), I, 0.21, 3, 0.026, [[rosy, q.pearl]], metal, q.gem)


## Chatur: a scallop shell behind a tall sea crown, her crystal ball held over the brow.
static func _shell(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var pale: Color = q.pale
	var deep: Color = q.second
	var foam := F.pearl(Color("f4fffb"))
	var coral := F.gem(Color("5ceaf4"))
	var tilt := _lean()
	_band(b, q, 0.023, deep, [-72.0, -48.0, 48.0, 72.0])
	# The shell: broad flutes, gold between them.
	var c := Vector3(0, 0.215, -0.15)
	for k in 9:
		var a := deg_to_rad((k - 4) * 21.0)
		var turn := Basis(Vector3.RIGHT, -0.08) * Basis(Vector3.BACK, -a)
		var h: float = [0.235, 0.255, 0.275, 0.29, 0.295, 0.29, 0.275, 0.255, 0.235][k]
		C.petal(b, c + turn * Vector3(0, 0.07, -0.004 * absf(k - 4.0)), turn, h, h * 0.5, "heart", [F.satin(CORAL_DEEP), q.silk, q.blush] if k % 2 == 1 else [q.blush, foam, foam], metal, {"both": true, "back": [deep, F.satin(Color("2f9fd0"))] if k % 2 == 1 else [q.silk, q.blush, foam], "rows": 5, "edge": 0.011, "bulge": 0.22})
		C.ball(b, c + turn * Vector3(0, 0.09 + h, 0.004), 0.021, foam if k % 2 == 0 else coral, 7)
	# The crown: waves for its leaves, then ring on ring up to the needle.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var deg := s * (22.0 + 25.0 * k)
			B.wave(b, _on(deg, 0.05 - 0.008 * k, 0.21), _face(deg), 0.105 - 0.012 * k, s, [q.silk, foam] if k == 0 else [[deep, q.silk][k - 1]], metal)
	C.turn(b, Vector3(0, 0.29, -0.02), tilt, [Vector2(0.0, 0.22), Vector2(0.008, 0.175), Vector2(0.016, 0.142), Vector2(0.031, 0.124), Vector2(0.02, 0.115), Vector2(0.042, 0.096), Vector2(0.058, 0.084), Vector2(0.041, 0.075), Vector2(0.069, 0.053), Vector2(0.093, 0.038), Vector2(0.073, 0.031), Vector2(0.107, 0.008), Vector2(0.13, -0.02)], [pale, metal, metal, metal, q.silk, metal, metal, deep, metal, metal, q.silk, metal, metal], 14)
	C.ring(b, Vector3(0, 0.29, -0.02), tilt, 0.033, Vector2(0.09, 0.09), 8, 0.056, 0.07, "round", [q.silk, foam], metal, 14.0, -180.0, 180.0, {"edge": 0.006, "rows": 3, "bulge": 0.2})
	C.ring(b, Vector3(0, 0.29, -0.02), tilt, 0.08, Vector2(0.056, 0.056), 6, 0.043, 0.058, "round", [deep, q.blush], metal, 14.0, -180.0, 180.0, {"edge": 0.005, "rows": 3, "bulge": 0.2})
	# The jewel the thunder never caught.
	var ball := _on(0, 0.085, 0.226)
	for s: float in [-1.0, 1.0]:
		C.petal(b, ball + tilt * Vector3(s * 0.006, -0.066, 0), tilt * Basis(Vector3.BACK, -s * 0.72), 0.12, 0.058, "leaf", [metal, pale], metal, {"both": true, "rows": 4, "sway": -s * 0.05, "edge": 0.006})
	C.ball(b, ball, 0.046, F.gem(Color("8afff0")), 10)
	C.hoop(b, ball, tilt * Basis(Vector3.RIGHT, 1.1), 0.062, 0.0045, pale, 0.0, 360.0, 14)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.205, 0.13, 0.05), Basis(Vector3.UP, s * 0.75) * Basis(Vector3.BACK, -s * 0.35), 0.24, 0.1, "leaf", [F.satin(CORAL_DEEP), q.silk, foam], metal, {"both": true, "back": metal, "rows": 5, "sway": s * 0.05, "edge": 0.009})
		B.strand(b, Vector3(s * 0.212, 0.14, 0.056), I, 0.13, 2, 0.024, [[coral, F.gem(Color("e0fdff"))]], metal, q.gem)


# --- Boots, ring, amulet ------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var silk: Color = q.silk
	var second: Color = q.second
	var metal: Color = q.metal
	var light: Color = q.light
	# Under the long gowns the cuffs sit low and close: a raised knee keeps them inside.
	var mid := Vector3(0, 0.0 if t < 4 else -0.034, -0.008)
	var wide := 0.062 + 0.0006 * t if t < 4 else 0.0605
	var leg: Color = light if t < 7 else {9: second, 11: silk, 12: silk, 13: second, 14: second, 15: silk, 16: silk, 17: F.satin(Color("fff4ee")), 18: second}.get(t, silk)
	C.robe(b, mid, I, [Vector4(0.012, 0.054, 0.06, 0), Vector4(-0.035, 0.058, 0.064, 0), Vector4(-0.076, 0.052, 0.058, 0)], [leg.darkened(0.06), leg, leg.darkened(0.1)], {"n": 12, "steps": 2})
	if t < 4:
		# Leggings bound with cords.
		C.robe(b, mid, I, [Vector4(0.036, 0.05, 0.056, 0), Vector4(0.024, wide, wide + 0.006, 0), Vector4(-0.004, wide + 0.002, wide + 0.008, 0)], [silk, silk, silk.darkened(0.08)], {"n": 12, "steps": 2, "trim": second, "band": 0.008})
		for s: float in [-1.0, 1.0]:
			C.strip(b, Tailor.curve([Vector3(-s * 0.052, -0.006, 0.036), Vector3(0, -0.032, 0.062), Vector3(s * 0.05, -0.062, 0.03)], 2), [Vector3(-s, 0, 0.6), Vector3(0, 0, 1), Vector3(s, 0, 0.6)], 0.011, [second, second], {"bulge": 0.5})
		if t >= 2:
			B.blossom(b, Vector3(0, 0.012, wide + 0.004), I, 0.024, q.bloom, metal)
		return
	# A close cuff of brocade, its edge cut like petals, a tongue of plate with a stone.
	var cuff: Array = {9: [q.rose, q.rose], 10: [silk, q.blush], 11: [q.second, F.brocade(Color("f4f8ff"))], 12: [second, q.blush], 13: [q.rose, q.rose], 14: [silk, q.rich], 15: [q.second, light], 16: [q.second, q.blush], 17: [F.pearl(Color("ffb8d0")), q.pearl], 18: [silk, F.pearl(Color("eafff8"))]}.get(t, [silk, q.rich])
	C.robe(b, mid, I, [Vector4(-0.036, wide - 0.001, wide + 0.005, 0), Vector4(-0.008, wide + 0.002, wide + 0.007, 0), Vector4(0.014, wide + 0.003, wide + 0.008, 0)], cuff, {"n": 24, "steps": 2, "trim": metal, "band": 0.008, "lining": leg, "cut": "scallop" if t >= 7 else "", "teeth": 6.0, "drop": 0.012 if t >= 7 else 0.0})
	C.robe(b, mid, I, [Vector4(0.03, 0.05, 0.056, 0), Vector4(0.0, wide, wide + 0.005, 0)], [leg.darkened(0.1), leg], {"n": 12, "steps": 1})
	C.circlet(b, mid + Vector3(0, -0.038, 0), I, Vector2(wide, wide + 0.006), 0.008, metal, null, 14)
	if t < 7:
		B.blossom(b, mid + Vector3(0, -0.012, wide + 0.01), I, 0.03, q.bloom, metal)
		return
	var plate: Array = {10: [second, second.lightened(0.15)], 12: [q.silk, q.rich], 13: [silk, q.rich], 14: [metal, metal], 15: [silk, q.rich], 16: [q.gem, F.gem(Color("f0fcff"))], 17: [q.pearl, q.pearl], 18: [F.scale(CORAL_DEEP), F.scale(CORAL)]}.get(t, [second, second])
	C.petal(b, mid + Vector3(0, 0.02, wide + 0.006), C.down(Basis(Vector3.RIGHT, 0.06)), 0.084, 0.07, "shield" if t != 10 else "leaf", plate, metal, {"edge": 0.007, "bulge": 0.3})
	if t in [10, 15]:
		B.blossom(b, mid + Vector3(0, -0.004, wide + 0.022), I, 0.03, q.bloom, metal, {"trim": metal})
	else:
		C.gem(b, mid + Vector3(0, -0.004, wide + 0.02), I, Vector3(0.022, 0.028, 0.013), q.gem, metal, "oval", 6)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	C.hoop(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0048, q.metal, 0.0, 360.0, 9)
	var at := Vector3(0, 0, 0.026)
	if t < 4:
		B.blossom(b, at, I, 0.019 + 0.001 * t, q.bloom, q.metal)
		return
	if t >= 10:
		for s: float in [-1.0, 1.0]:
			C.petal(b, at + Vector3(s * 0.01, 0, 0), Basis(Vector3.BACK, -s * 1.1), 0.038, 0.02, "leaf", [q.metal, q.pale], null, {"rows": 3, "sway": s * 0.006})
	B.blossom(b, at, I, 0.022 + 0.0005 * t, q.bloom, q.metal, {"trim": q.metal})
	C.gem(b, at + Vector3(0, 0, 0.008), I, Vector3(0.013, 0.013, 0.008), q.gem, q.metal, "oval", 6)


## A flower and a drop of rain on their chain.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var z := {10: 0.158, 11: 0.154, 12: 0.156, 13: 0.156, 14: 0.156, 15: 0.164, 16: 0.158, 17: 0.156, 18: 0.166}.get(t, 0.146 if t >= 4 else 0.136) as float
	var y := -0.046
	# From ★100 the collars cover the neck: the flower is pinned to the breast instead.
	if t < 11:
		StarGearArt._line(b, [Vector3(-0.07, 0.1, 0.066), Vector3(-0.05, 0.034, z - 0.018), Vector3(0, y + 0.02, z - 0.002), Vector3(0.05, 0.034, z - 0.018), Vector3(0.07, 0.1, 0.066)], 0.0036, metal)
	var at := Vector3(0, y, z)
	var drop := 0.044 + 0.0008 * t
	if t >= 11:
		C.hoop(b, at + Vector3(0, 0.042, 0), I, 0.009, 0.0036, metal, 0.0, 360.0, 8)
	match t:
		11:
			B.moon(b, at, I, 0.042, metal, 0.17)
			C.gem(b, at + Vector3(0, 0.002, 0.002), I, Vector3(0.026, 0.026, 0.014), q.gem, q.pale)
		12:
			C.petal(b, at + Vector3(0, -0.04, -0.004), I, 0.084, 0.06, "round", [q.silk, q.second], metal, {"rows": 4, "edge": 0.006})
			C.gem(b, at + Vector3(0, 0.006, 0.006), I, Vector3(0.034, 0.042, 0.016), q.gem, metal, "oval")
		13, 14:
			C.brooch(b, at, I, 0.036, metal, q.gem, 12 if t == 13 else 8, q.gem2 if t == 13 else q.second)
		16:
			for k in 3:
				C.ball(b, at + Vector3(0.022 * (k - 1), 0.004 if k == 1 else -0.006, 0), 0.02 if k == 1 else 0.015, q.pearl, 7)
		17:
			B.blossom(b, at, I, 0.038, [F.pearl(Color("ff9ec0")), q.pearl], metal, {"n": 8, "trim": metal, "small": true})
		18:
			# A pearl in its scallop shell.
			for k in 5:
				C.petal(b, at + Vector3(0, -0.024, -0.002 * absf(k - 2.0)), Basis(Vector3.BACK, 0.5 * (2 - k)), 0.062, 0.03, "round", [F.pearl(Color("ff8a98")), F.pearl(Color("fff0ea"))], metal, {"rows": 3, "edge": 0.005})
			C.ball(b, at + Vector3(0, -0.014, 0.012), 0.015, q.pearl, 8)
		_:
			B.blossom(b, at, I, 0.026 + 0.0006 * t, q.bloom, metal, {"trim": metal, "small": true} if t >= 2 else {})
	C.gem(b, at + Vector3(0, -drop, 0), I, Vector3(0.018, 0.028, 0.012), q.gem, metal, "drop", 6)
