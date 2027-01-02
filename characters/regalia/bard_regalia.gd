extends RefCounted
## The bard's wardrobe: a star of the royal stage, every tier in another costume. A road
## minstrel in a pointed cap; the inn's player in two colours; the court's in tricorne,
## jabot and tails; the captain of the band, braided, under a cavalier's plumes; then the
## stars: the maestro of spring, the winter ball's hussar under a bicorne, the flamenco
## prince in flounces with a lyre for a crown, the phantom of the opera; the divine singer
## in laurel; the northern lights standing up like a curtain; the wind's organ of crystal;
## the celestial opera before a halo of piano keys; and the Gandharva in his spired crown.
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const CREAM := Color("f7ecd8")
const GOLD := Color("eeb03a")
const I := Basis.IDENTITY


## How far up the ladder: 0-9 plain, 10-13 the stars, 14 divine, 15 set, 16 sky, 17 heaven,
## 18 chatur.
static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


## coat (its cloth), rich (the same with the lyre in gold thread), second (the other
## cloth: capes, lapels, sashes), cream (shirt and frills), lining (the dark inside),
## metal, pale, gem, gem2, plume (two feathers' colours), light (strings).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var q := {"t": t, "cream": CREAM, "pale": Color("fff0c4"), "light": Color("fff2c0")}
	if t < 10:
		q.coat = [Color("5d7a3f"), Color("8a5a30"), Color("3f6d9a"), Color("23765a"), Color("a82a30"), Color("55359c"), Color("26398f"), Color("a02c68"), Color("7c1f2a"), Color("f4ead6")][t]
		q.second = [Color("c98a45"), Color("4a7a56"), Color("d9a24a"), Color("d8486a"), Color("e8b04a"), Color("e07aa8"), Color("d8a43e"), Color("2f9c9c"), Color("e0a03e"), Color("c02468")][t]
		q.metal = [Color("8f6236"), Color("b07c42"), Color("c6ced8"), Color("d9a24a"), GOLD][mini(t, 4)]
		q.cream = [Color("dfcfa8"), Color("e6d8b6"), Color("eee4cc"), CREAM][mini(t, 3)]
		q.gem = [Color("d8c090"), Color("7ac06a"), Color("5ab0ff"), Color("ff6a9a"), Color("ff5a5a"), Color("c07aff"), Color("5ac8ff"), Color("4ae8d0"), Color("ffc83a"), Color("6ae8ff")][t]
		q.gem2 = q.gem
		q.plume = [[Color("d8a860"), Color("b87838")], [Color("e8dcb8"), Color("c05838")], [Color("f4ead0"), Color("e8b04a")], [Color("ffe0e4"), Color("e86a8a")], [Color("fff0d0"), Color("f0c050")], [Color("f8dcf0"), Color("c88ae0")], [Color("fff4d8"), Color("e8b84a")], [Color("e0fff4"), Color("4ac0b8")], [Color("fff0d0"), Color("e8a040")], [Color("ffe4f0"), Color("e0488a")]][t]
		q.lining = (q.coat as Color).darkened(0.5)
		if t == 9:
			q.lining = Color("5a1034")
	else:
		var k := t - 10
		q.coat = [Color("0f7a55"), Color("2350b8"), Color("b81a3c"), Color("4a1f92"), Color("8a1f56"), Color("a02a86"), Color("7a66dc"), Color("fbf0de"), Color("ff7cc0")][k]
		q.second = [Color("e8567e"), Color("dfeaf6"), Color("2a0a14"), Color("c2287c"), Color("a8e6f2"), Color("4adcc8"), Color("a8e4ff"), Color("f28ab4"), Color("fff0dc")][k]
		q.lining = [Color("4a0c2a"), Color("0c1f56"), Color("4c0a1c"), Color("1a0a34"), Color("3a0c28"), Color("2a1040"), Color("33308c"), Color("0c5a48"), Color("5a1040")][k]
		q.metal = [Color("e8aa38"), Color("bcd2ea"), Color("f0b440"), Color("d9922e"), Color("e0be70"), Color("f0b89a"), Color("e6c274"), Color("ecc97c"), Color("e8a62c")][k]
		q.pale = [Color("fff0c0"), Color("f0c662"), Color("fff0d0"), Color("f7d58c"), Color("fff6dc"), Color("fff0f6"), Color("f4fbff"), Color("fffaf0"), Color("ffe9a0")][k]
		q.gem = [Color("2ee89c"), Color("3aa8ff"), Color("ff4a6a"), Color("c070ff"), Color("8affea"), Color("5affe0"), Color("6ae0ff"), Color("2ee0a0"), Color("5ae8ff")][k]
		q.gem2 = [Color("ff8aa8"), Color("c8ecff"), Color("ffb83a"), Color("ff5ab0"), Color("ff8ac8"), Color("ff7ae0"), Color("ff9ae0"), Color("ff8ab8"), Color("ff5aa8")][k]
		q.plume = [[Color("fff4d8"), Color("f07a9a")], [Color("ffffff"), Color("7ab8f4")], [Color("ffd84a"), Color("f0382a")], [Color("f090d0"), Color("6a2ac0")], [Color("ffffff"), Color("9ae0ee")], [Color("7affd8"), Color("c85af0")], [Color("ffffff"), Color("a0d0ff")], [Color("ffffff"), Color("ffc0d8")], [Color("fff4fa"), Color("ff8ac8")]][k]
		q.light = [Color("fff0b0"), Color("c8f0ff"), Color("ffe08a"), Color("ff9ae8"), Color("d0fff8"), Color("8affea"), Color("d8f4ff"), Color("fff6d0"), Color("b8f6ff")][k]
	if rank == Regalia.DRAGON:
		q.metal = p.metal
		q.coat = p.dark
		q.second = p.cloth
		q.gem = p.gem
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var t: int = q.t
	q["plain"] = q.coat
	for key in ["metal", "pale"]:
		q[key] = F.metal(q[key])
	for key in ["gem", "gem2"]:
		q[key] = F.gem(q[key])
	q.plume = (q.plume as Array).map(func(c: Color) -> Color: return F.feather(c))
	q["rich"] = q.coat
	q["rose"] = q.second
	if t >= 3:
		q.rich = F.brocade(q.coat)
		q.coat = F.satin(q.coat)
		q.rose = F.brocade(q.second)
		q.second = F.satin(q.second)
	q["pearl"] = F.pearl(Color("fbf4ea"))
	q["fur"] = F.feather(Color("fbfaf6"))
	q["aurora"] = [F.satin(Color("e83aa8")), F.satin(Color("8a4af0")), F.satin(Color("35c8d8")), F.satin(Color("6affb0"))]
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


# --- Chest -------------------------------------------------------------------------------

const CZ := -0.008


## The shirt or waistcoat under everything.
static func _bodice(b: Dictionary, ramp: Array, o := {}) -> void:
	var set := {"n": 16, "steps": 4}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.107, 0.099, CZ), Vector4(-0.02, 0.12, 0.118, CZ), Vector4(-0.08, 0.124, 0.121, CZ), Vector4(-0.13, 0.124, 0.114, CZ)], ramp, set)


## The coat's body over it, open [param gap] degrees either side of the buttons.
static func _coat(b: Dictionary, gap: float, ramp: Array, o: Dictionary, low := -0.135) -> void:
	var set := {"from": gap, "to": 360.0 - gap, "n": 20, "steps": 4}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.116, 0.062, 0.07, CZ), Vector4(0.094, 0.118, 0.112, CZ), Vector4(0.04, 0.146, 0.129, CZ), Vector4(-0.02, 0.138, 0.13, CZ), Vector4(-0.08, 0.133, 0.128, CZ), Vector4(low, 0.133, 0.122, CZ)], ramp, set)


## Lapels turned back from the collar to the waist: [param wide] at the breast, their
## peaks standing out by [param peak].
static func _lapels(b: Dictionary, wide: float, ramp: Array, trim: Color, low := -0.11, spread := 0.03, stones := []) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.066, 0.108, 0.02), Vector3(s * 0.092, 0.066, 0.09), Vector3(s * (0.07 + spread * 0.5), 0.0, 0.126), Vector3(s * (0.04 + spread * 0.4), -0.06, 0.13), Vector3(s * spread * 0.6, low, 0.128)], 2)
		C.strip(b, path, Vector3(s * 0.34, 0.15, 1), func(u: float) -> float: return wide * (lerpf(0.55, 1.0, smoothstep(0.0, 0.42, u)) if u < 0.42 else lerpf(1.0, 0.24, pow((u - 0.42) / 0.58, 0.8))), ramp, {"trim": trim, "edge": 0.008, "bulge": 0.16})
		if not stones.is_empty():
			C.gem(b, Vector3(s * 0.094, 0.012, 0.128), Basis(Vector3.UP, s * 0.35), stones[1], stones[0], trim)


## A jabot: [param n] frills falling from the throat, each wider than the one above.
static func _jabot(b: Dictionary, q: Dictionary, n: int, wide: float, trim: Variant = null, y := 0.07, step := 0.042) -> void:
	for k in range(n - 1, -1, -1):
		var w := wide * (0.62 + 0.38 * float(k) / maxi(n - 1, 1))
		C.frill(b, Vector3(0, y - step * k, 0.098 + 0.008 * minf(k, 2)), Basis(Vector3.RIGHT, -0.06), Vector2(w * 0.26, 0.012), w * 0.42, step * 1.55, 4, q.cream, trim, -92.0, 92.0, {"back": false, "deep": 0.2, "bite": 1.0, "cut": "middle", "drop": step * 0.35, "n": 14})


## The standing collar: open [param gap] degrees either side of the throat, [param front]
## high there and [param back] behind, leaning out by [param flare].
static func _collar(b: Dictionary, front: float, back: float, flare: float, gap: float, ramp: Array, trim: Variant, lining: Color, o := {}) -> void:
	var y := 0.076
	var r := 0.08
	var set := {"from": gap, "to": 360.0 - gap, "n": 16, "steps": 3, "trim": trim, "band": 0.008, "cut": "back", "drop": -(back - front), "lining": lining, "inset": 0.01, "bite": 1.2}
	set.merge(o, true)
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(y, r, r, 0), Vector4(y + front * 0.55, r + flare * 0.25, r + flare * 0.25, 0), Vector4(y + front, r + flare, r + flare, 0)], ramp, set)


## A cape between two angles round the back (0 in front, the hero's left positive).
static func _cape(b: Dictionary, from: float, to: float, long: float, wide: float, ramp: Array, o: Dictionary, high := 0.07) -> void:
	var set := {"from": from, "to": to, "n": 12, "folds": 3.0, "deep": 0.06, "steps": 4, "inset": 0.018}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(high + 0.06, 0.074, 0.08, -0.014), Vector4(high + 0.044, 0.14, 0.142, -0.014), Vector4(high - 0.01, 0.178, 0.176, -0.014), Vector4(-0.05, 0.188, 0.182, -0.014), Vector4(-0.05 - long * 0.5, lerpf(0.18, wide, 0.6), lerpf(0.17, wide * 1.08, 0.62), -0.014), Vector4(-0.05 - long, wide, wide * 1.1, -0.014)], ramp, set)
	_yoke(b, maxf(from, 72.0) - 2.0, minf(to, 288.0) + 2.0, [ramp[0], ramp[0]], o.get("trim"))


## The yoke a cape hangs from: it rounds the shoulder blade, over the straps and buckles a
## body wears of its own.
static func _yoke(b: Dictionary, from: float, to: float, ramp: Array, trim: Variant) -> void:
	C.robe(b, Vector3.ZERO, I, [Vector4(0.15, 0.08, 0.084, CZ), Vector4(0.144, 0.114, 0.116, CZ), Vector4(0.13, 0.142, 0.142, CZ), Vector4(0.1, 0.17, 0.168, CZ), Vector4(0.062, 0.184, 0.182, CZ)], ramp, {"from": from, "to": to, "n": maxi(6, int((to - from) / 14.0)), "steps": 4, "trim": trim, "band": 0.009})


## The one cape swung from the left shoulder, its cord and clasp.
static func _swing(b: Dictionary, q: Dictionary, long: float, wide: float, ramp: Array, lining: Color, o := {}) -> void:
	var set := {"trim": q.metal, "band": 0.012, "lining": lining, "cut": "slope", "drop": 0.05}
	set.merge(o, true)
	_cape(b, 46.0, 164.0, long, wide, ramp, set)
	_yoke(b, 164.0, 292.0, [ramp[0], ramp[0]], q.metal)
	StarGearArt._line(b, [Vector3(0.112, 0.056, 0.078), Vector3(0.05, 0.026, 0.13), Vector3(-0.04, 0.034, 0.128), Vector3(-0.1, 0.07, 0.07)], 0.0052, q.metal)
	C.brooch(b, Vector3(0.108, 0.05, 0.084), Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, -0.2), 0.024, q.metal, q.gem, 8)


## Hussar's braid: [param n] bars across the breast with loops and buttons.
static func _frogs(b: Dictionary, n: int, wide: float, metal: Color, pale: Color, y := 0.03, step := 0.042, tall := 0.017) -> void:
	for k in n:
		var w := wide * (1.0 - 0.13 * k)
		var h := y - step * k
		C.strip(b, Tailor.curve([Vector3(-w, h + 0.014, 0.094), Vector3(-w * 0.5, h + 0.002, 0.128), Vector3(0, h - 0.006, 0.138), Vector3(w * 0.5, h + 0.002, 0.128), Vector3(w, h + 0.014, 0.094)], 2), [Vector3(-0.7, 0, 0.8), Vector3(0, 0, 1), Vector3(0.7, 0, 0.8)], tall, [metal, metal], {"bulge": 0.5})
		for x: float in [-1.0, 0.0, 1.0]:
			C.ball(b, Vector3(x * w * 0.97, h + (0.014 if x != 0.0 else -0.006), 0.098 if x != 0.0 else 0.142), 0.0115, pale, 6)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var cream: Color = q.cream
	var coat: Color = q.coat
	var rich: Color = q.rich
	var second: Color = q.second
	var metal: Color = q.metal
	if t < 2:
		# The road: a laced jerkin over a wide shirt, a scarf knotted at the throat.
		_bodice(b, [cream, cream, cream.darkened(0.08)])
		_coat(b, 20.0, [coat.lightened(0.05), coat, coat.darkened(0.12)], {"trim": coat.darkened(0.32), "band": 0.009})
		for k in 3:
			for s: float in [-1.0, 1.0]:
				StarGearArt._line(b, [Vector3(s * 0.042, 0.022 - 0.036 * k, 0.122), Vector3(-s * 0.042, -0.012 - 0.036 * k, 0.124)], 0.0042, second.lightened(0.1))
		_yoke(b, 66.0, 294.0, [coat, coat.darkened(0.06)], coat.darkened(0.32))
		C.robe(b, Vector3(0, 0.014, 0), Basis(Vector3.BACK, 0.05), [Vector4(0.114, 0.066, 0.068, -0.012), Vector4(0.1, 0.108, 0.106, -0.01), Vector4(0.074, 0.134, 0.128, -0.008), Vector4(0.056, 0.126, 0.12, -0.008)], [second.lightened(0.08), second, second.darkened(0.14)], {"n": 18, "steps": 4, "folds": 5, "deep": 0.04, "gather": 0.6})
		C.ball(b, Vector3(0.052, 0.072, 0.114), 0.021, second, 7)
		for k in 2:
			C.petal(b, Vector3(0.052, 0.07, 0.122), C.down(Basis(Vector3.UP, 0.3) * Basis(Vector3.BACK, 0.35 - 0.6 * k)), 0.085 - 0.012 * k, 0.05, "spear", [second, second.darkened(0.1)], null, {"rows": 4, "lean": 0.015})
		return
	if t < 4:
		# The inn's player, in two colours down the middle, a scalloped capelet.
		C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.109, 0.101, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.13, 0.126, 0.116, CZ)], [coat, coat, coat.darkened(0.1)], {"from": 0.0, "to": 180.0, "n": 10, "steps": 4})
		C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.109, 0.101, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.13, 0.126, 0.116, CZ)], [second, second, second.darkened(0.1)], {"from": 180.0, "to": 360.0, "n": 10, "steps": 4})
		C.strip(b, Tailor.curve([Vector3(0, 0.09, 0.066), Vector3(0, 0.045, 0.096), Vector3(0, -0.02, 0.114), Vector3(0, -0.13, 0.111)], 2), Vector3(0, 0.1, 1), 0.02, [metal, metal], {"bulge": 0.3})
		for k in 3:
			C.gem(b, Vector3(0, 0.012 - 0.044 * k, 0.119), I, Vector3(0.018, 0.018, 0.01), q.gem, metal)
		for s: float in [-1.0, 1.0]:
			C.robe(b, Vector3.ZERO, I, [Vector4(0.15, 0.072, 0.076, CZ), Vector4(0.144, 0.112, 0.114, CZ), Vector4(0.126, 0.143, 0.14, CZ), Vector4(0.092, 0.168, 0.16, CZ), Vector4(0.028, 0.188, 0.17, CZ)], [second.darkened(0.12), second] if s > 0.0 else [coat.darkened(0.12), coat], {"from": 6.0 if s > 0.0 else 180.0, "to": 180.0 if s > 0.0 else 354.0, "n": 12, "steps": 5, "cut": "scallop", "teeth": 4.0, "drop": 0.022, "trim": metal, "band": 0.008, "side": 0.0})
		C.frill(b, Vector3(0, 0.138, -0.012), I, Vector2(0.07, 0.07), 0.034, 0.022, 9, cream)
		return
	if t < 7:
		# The court's player: lapels and jabot, a short cape on the left shoulder.
		_bodice(b, [cream, cream, cream.darkened(0.08)])
		_coat(b, 22.0, [coat, coat, coat.darkened(0.12)], {"trim": metal, "band": 0.007})
		_jabot(b, q, 2, 0.085)
		_lapels(b, 0.058, [second, second.darkened(0.08)], metal, -0.115, 0.036)
		_collar(b, 0.035, 0.06, 0.016, 34.0, [coat, coat], metal, second)
		_swing(b, q, 0.17 + 0.014 * (t - 4), 0.228, [second.darkened(0.1), second, second], q.lining, {"drop": 0.03})
		C.gem(b, Vector3(0, 0.072, 0.108), Basis(Vector3.RIGHT, -0.3), Vector3(0.028, 0.03, 0.014), q.gem, metal)
		return
	if t < 10:
		# The captain of the band: braid across the breast, a pelisse hung on one shoulder.
		_bodice(b, [rich, rich, coat.darkened(0.12)])
		_frogs(b, 3, 0.098, metal, q.pale)
		_swing(b, q, 0.2 + 0.016 * (t - 7), 0.25, [second.darkened(0.08), q.rose, q.rose], q.lining, {"line": [cream, 0.014]})
		C.robe(b, Vector3.ZERO, I, [Vector4(0.092, 0.092, 0.084, -0.012), Vector4(0.066, 0.126, 0.112, -0.012), Vector4(0.046, 0.128, 0.114, -0.012)], [q.fur, q.fur, (q.fur as Color).darkened(0.1)], {"from": 40.0, "to": 320.0, "n": 20, "steps": 3, "folds": 10, "deep": 0.02, "gather": 0.6})
		_jabot(b, q, 1, 0.075, null, 0.082, 0.032)
		_collar(b, 0.05, 0.08 + 0.01 * (t - 7), 0.02, 30.0, [rich, rich], metal, second)
		C.brooch(b, Vector3(0, 0.074, 0.106), Basis(Vector3.RIGHT, -0.35), 0.024 + 0.002 * (t - 7), metal, q.gem, 8)
		return
	match t:
		10: _maestro(b, q)
		11: _hussar(b, q)
		12: _flamenco(b, q)
		13: _phantom(b, q)
		14: _apollo(b, q)
		15: _aurora(b, q)
		16: _wind(b, q)
		17: _opera(b, q)
		_: _gandharva(b, q)


## ★50: the maestro of spring: great rose lapels, a frilled jabot, one long brocade cape.
static func _maestro(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.cream, q.cream, (q.cream as Color).darkened(0.06)])
	_coat(b, 26.0, [q.rich, q.rich, q.coat], {"trim": q.metal, "band": 0.009})
	_jabot(b, q, 3, 0.115, q.metal, 0.066, 0.038)
	_lapels(b, 0.082, [q.second, (q.second as Color).darkened(0.06)], q.metal, -0.125, 0.06, [q.gem2, Vector3(0.02, 0.026, 0.01)])
	_swing(b, q, 0.31, 0.275, [(q.coat as Color).darkened(0.12), q.rich, q.rich], q.second, {"n": 14, "folds": 3.5})
	_collar(b, 0.05, 0.105, 0.036, 34.0, [q.rich, q.rich], q.metal, q.second)
	C.brooch(b, Vector3(0, 0.064, 0.116), Basis(Vector3.RIGHT, -0.32), 0.032, q.metal, q.gem, 10, q.coat)


## ★100: the winter ball: silver frogging on sapphire, a white pelisse with its fur.
static func _hussar(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.rich, q.rich, q.coat])
	_frogs(b, 3, 0.106, q.metal, q.pale, 0.02, 0.046, 0.024)
	# Two half mantles of white, edged in fur.
	for s: float in [1.0, -1.0]:
		var o := {"trim": q.metal, "band": 0.012, "lining": q.lining, "cut": "slope" if s > 0.0 else "rise", "drop": 0.06, "line": [q.coat, 0.018]}
		if s > 0.0:
			_cape(b, 50.0, 164.0, 0.24, 0.255, [q.second, q.rose, q.rose], o)
		else:
			_cape(b, 196.0, 310.0, 0.16, 0.24, [q.second, q.rose, q.rose], o)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.094, 0.086, -0.012), Vector4(0.074, 0.138, 0.122, -0.012), Vector4(0.042, 0.142, 0.126, -0.012), Vector4(0.03, 0.126, 0.112, -0.012)], [q.fur, q.fur, q.fur, (q.fur as Color).darkened(0.14)], {"from": 34.0, "to": 326.0, "n": 24, "steps": 4, "folds": 11, "deep": 0.03, "gather": 0.7})
	# The collar: a tall fan of blue and silver.
	C.ring(b, Vector3(0, 0, -0.012), I, 0.07, Vector2(0.084, 0.086), 7, 0.15, 0.082, "spear", [q.rich, q.rich], q.metal, 26.0, 68.0, 292.0, {"both": true, "back": q.metal, "edge": 0.008, "rows": 4, "tall": func(deg: float) -> float: return 0.66 + 0.34 * (0.5 - 0.5 * cos(deg_to_rad(deg)))})
	_collar(b, 0.045, 0.06, 0.014, 28.0, [q.second, q.second], q.metal, q.coat)
	StarGearArt._line(b, [Vector3(0.118, 0.05, 0.08), Vector3(0.05, 0.022, 0.142), Vector3(-0.05, 0.022, 0.142), Vector3(-0.118, 0.05, 0.08)], 0.006, q.pale)
	C.plaque(b, Vector3(0, 0.05, 0.13), Basis(Vector3.RIGHT, -0.35), C.star_line(0.04, 8, 0.6), q.pale, q.coat, 0.007)
	C.gem(b, Vector3(0, 0.052, 0.138), Basis(Vector3.RIGHT, -0.35), Vector3(0.028, 0.028, 0.013), q.gem, q.metal)


## ★150: the prince of the dance: a short black bolero stiff with gold, a ruff like a
## sunrise, flounces behind.
static func _flamenco(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.cream, q.cream, (q.cream as Color).darkened(0.06)])
	_cape(b, 62.0, 298.0, 0.25, 0.25, [(q.coat as Color).darkened(0.1), q.rich, q.rich], {"trim": q.metal, "band": 0.012, "line": [q.second, 0.02], "lining": q.lining, "n": 22, "folds": 5, "cut": func(_f: float, a: float) -> float: return pow(absf(cos(a * 0.5)), 2.0), "drop": -0.1})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.09, 0.08, 0.078, CZ), Vector4(0.05, 0.12, 0.112, CZ), Vector4(-0.02, 0.138, 0.134, CZ), Vector4(-0.052, 0.14, 0.136, CZ)], [q.second, q.rose, q.rose], {"from": 28.0, "to": 332.0, "n": 22, "steps": 3, "trim": q.metal, "band": 0.013, "cut": "front", "drop": 0.05, "lining": q.lining})
	for s: float in [-1.0, 1.0]:
		C.scroll(b, Vector3(s * 0.094, 0.0, 0.126), Basis(Vector3.UP, s * 0.6), [Vector2(s * -0.008, -0.05), Vector2(s * 0.02, -0.02), Vector2(s * 0.012, 0.022), Vector2(s * -0.014, 0.02), Vector2(s * -0.01, 0.0)], 0.0075, q.metal, true, 2, 4)
	_jabot(b, q, 3, 0.11, null, 0.06, 0.04)
	# The ruff: broad pleats of cream and gold standing round the head's back.
	C.ring(b, Vector3(0, 0, -0.014), I, 0.076, Vector2(0.084, 0.086), 9, 0.135, 0.09, "round", [q.cream, q.cream], q.metal, 42.0, 52.0, 308.0, {"both": true, "back": q.cream, "edge": 0.007, "rows": 4, "bulge": 0.3, "tall": func(deg: float) -> float: return 0.62 + 0.38 * (0.5 - 0.5 * cos(deg_to_rad(deg)))})
	_collar(b, 0.045, 0.075, 0.024, 32.0, [q.rich, q.rich], q.metal, q.second)
	C.brooch(b, Vector3(0, 0.056, 0.12), Basis(Vector3.RIGHT, -0.32), 0.034, q.metal, q.gem, 10, q.second)


## ★200: the phantom of the opera: a double-breasted coat, a cape to the ground.
static func _phantom(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.second, q.rose, q.second])
	_coat(b, 16.0, [q.rich, q.rich, (q.coat as Color).darkened(0.1)], {"trim": q.metal, "band": 0.008})
	for s: float in [1.0, -1.0]:
		_cape(b, 60.0 if s > 0.0 else 196.0, 164.0 if s > 0.0 else 300.0, 0.39, 0.305, [(q.coat as Color).darkened(0.25), q.rich, q.rich], {"trim": q.metal, "band": 0.014, "line": [q.second, 0.024], "lining": q.second, "cut": "slope" if s > 0.0 else "rise", "drop": 0.0, "n": 13, "deep": 0.07})
	_lapels(b, 0.086, [q.second, q.second], q.metal, -0.06, 0.085)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			C.gem(b, Vector3(s * (0.058 - 0.006 * k), -0.03 - 0.036 * k, 0.127), Basis(Vector3.UP, s * 0.4), Vector3(0.02, 0.02, 0.011), q.gem, q.metal)
	_jabot(b, q, 2, 0.1, q.metal, 0.074, 0.04)
	# The great pointed collar.
	_collar(b, 0.09, 0.15, 0.075, 30.0, [q.rich, q.rich], q.metal, q.second, {"cut": func(_f: float, a: float) -> float: return 0.55 * pow(absf(cos(a)), 5.0) + 0.45 * pow(0.5 - 0.5 * cos(a), 2.0), "band": 0.01})
	C.gem(b, Vector3(0, 0.066, 0.118), Basis(Vector3.RIGHT, -0.32), Vector3(0.038, 0.046, 0.018), q.gem, q.pale, "drop")
	C.clef(b, Vector3(0, -0.02, -0.142), Basis(Vector3.UP, PI), 0.075, q.metal, q.gem)


## เทพ: the singer of the gods: a mantle of ice silk thrown over wine, strings of light.
static func _apollo(b: Dictionary, q: Dictionary) -> void:
	_bodice(b, [q.rich, q.rich, q.coat])
	_cape(b, 60.0, 164.0, 0.36, 0.28, [q.second, q.second, (q.second as Color).lerp(q.coat, 0.4)], {"trim": q.metal, "band": 0.01, "folds": 4, "deep": 0.075, "lining": q.coat})
	_cape(b, 196.0, 300.0, 0.3, 0.27, [q.second, q.second, (q.second as Color).lerp(q.coat, 0.4)], {"trim": q.metal, "band": 0.01, "folds": 4, "deep": 0.075, "lining": q.coat})
	# Folds from the left shoulder across to the right hip.
	for k in 4:
		var u := k / 3.0
		C.strip(b, Tailor.curve([Vector3(0.118 - 0.02 * u, 0.076 + 0.012 * u, 0.03), Vector3(0.09 - 0.05 * u, 0.04 + 0.026 * u, 0.104), Vector3(0.0 - 0.05 * u, -0.044 + 0.05 * u, 0.13), Vector3(-0.088 - 0.022 * u, -0.12 + 0.06 * u, 0.098 - 0.02 * u), Vector3(-0.128, -0.13 + 0.07 * u, 0.02)], 2), [Vector3(0.6, 0.5, 0.7), Vector3(0, 0.3, 1), Vector3(-1, 0.2, 0.4)], 0.05, [q.second, q.second, (q.second as Color).darkened(0.05)], {"bulge": 0.5, "trim": q.metal if k in [0, 3] else null, "edge": 0.006})
	_collar(b, 0.035, 0.06, 0.018, 34.0, [q.rich, q.rich], q.metal, q.second)
	C.lyre(b, Vector3(0.092, 0.05, 0.106), Basis(Vector3.UP, 0.55) * Basis(Vector3.RIGHT, -0.2), 0.075, q.metal, q.gem, q.light, 3, 0.07)


## ★250 Aurora Song: folds of light from rose through violet to green, night underneath.
static func _aurora(b: Dictionary, q: Dictionary) -> void:
	var lights: Array = q.aurora
	_bodice(b, [q.lining, F.satin(Color("3c1658")), F.satin(Color("2a1040"))])
	for s: float in [1.0, -1.0]:
		_cape(b, 58.0 if s > 0.0 else 196.0, 164.0 if s > 0.0 else 302.0, 0.36, 0.3, lights, {"trim": q.metal, "band": 0.011, "folds": 4, "deep": 0.09, "n": 16, "lining": q.lining, "cut": "scallop", "teeth": 2.0, "drop": 0.04})
	_coat(b, 30.0, [q.rich, q.rich, F.satin(Color("8a4af0"))], {"trim": q.metal, "band": 0.009})
	_lapels(b, 0.08, [lights[3], lights[2], lights[1]], q.metal, -0.12, 0.07)
	_jabot(b, q, 3, 0.105, q.metal, 0.062, 0.036)
	_collar(b, 0.06, 0.13, 0.055, 32.0, [lights[1], lights[0]], q.metal, lights[2])
	_star(b, Vector3(0, 0.054, 0.126), Basis(Vector3.RIGHT, -0.3), 0.05, q)


## The pole star: eight long points round a stone.
static func _star(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, points := 8) -> void:
	for k in points:
		C.beam(b, at, basis, TAU * k / points, s * 0.18, s * (0.86 if k % 2 == 0 else 0.5), s * 0.36, q.metal if k % 2 == 0 else q.pale)
	C.gem(b, at + basis * Vector3(0, 0, s * 0.05), basis, Vector3(s * 0.56, s * 0.56, s * 0.26), q.gem, q.metal)


## ★350: the wind's own player: swallow tails of sky, cloud at the throat, sashes afloat.
static func _wind(b: Dictionary, q: Dictionary) -> void:
	var white := F.satin(Color("f6f8ff"))
	_bodice(b, [white, white, q.second])
	_coat(b, 28.0, [q.rich, q.rich, F.satin(Color("6a9cf0"))], {"trim": q.metal, "band": 0.009})
	_cape(b, 58.0, 164.0, 0.34, 0.235, [white, q.second, q.coat], {"trim": q.metal, "band": 0.01, "folds": 3.5, "deep": 0.08, "lining": q.lining, "cut": "scallop", "teeth": 2.0, "drop": 0.04})
	_cape(b, 196.0, 302.0, 0.34, 0.235, [white, q.second, q.coat], {"trim": q.metal, "band": 0.01, "folds": 3.5, "deep": 0.08, "lining": q.lining, "cut": "scallop", "teeth": 2.0, "drop": 0.04})
	# A ruff of cloud.
	for k in 9:
		var a := deg_to_rad(-128.0 + 32.0 * k)
		C.ball(b, Vector3(sin(a) * 0.104, 0.078 + 0.006 * (k % 2), cos(a) * 0.1 - 0.012), 0.034 - 0.004 * (k % 2), q.pearl, 8)
	_lapels(b, 0.07, [q.second, q.second], q.metal, -0.12, 0.06)
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.08, 0.082, 0.082, 0), Vector4(0.125, 0.09, 0.09, 0), Vector4(0.15, 0.115, 0.115, 0)], [white, q.second], {"from": 60.0, "to": 300.0, "n": 16, "steps": 3, "trim": q.metal, "band": 0.007, "cut": "scallop", "teeth": 4.0, "drop": -0.02, "lining": q.coat, "inset": 0.014})
	C.gem(b, Vector3(0, 0.05, 0.13), Basis(Vector3.RIGHT, -0.3), Vector3(0.036, 0.046, 0.018), q.gem, q.metal, "drop")
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.02, 0.046, 0.124), Basis(Vector3.RIGHT, -0.3) * Basis(Vector3.BACK, -s * 1.5), 0.07, 0.034, "leaf", [q.metal, q.pale], null, {"rows": 4, "sway": s * 0.014})
		C.strip(b, Tailor.curve([Vector3(s * 0.05, 0.03, -0.135), Vector3(s * 0.17, 0.05, -0.17), Vector3(s * 0.28, 0.0, -0.17), Vector3(s * 0.3, -0.13, -0.15), Vector3(s * 0.26, -0.25, -0.17), Vector3(s * 0.35, -0.37, -0.21)], 2), Vector3(s * 0.55, 0.25, 0.9), func(u: float) -> float: return lerpf(0.03, 0.07, smoothstep(0.0, 0.5, u)), [white, q.second, q.coat], {"trim": q.metal, "edge": 0.006, "end": "swallow", "tip": 0.05, "bulge": 0.2})


## ★500: the celestial opera: a tailcoat of ivory and gold under feathers of pearl.
static func _opera(b: Dictionary, q: Dictionary) -> void:
	var blush := F.pearl(Color("ffd8e6"))
	_bodice(b, [q.second, q.rose, q.second])
	_coat(b, 24.0, [q.rich, q.rich, q.rich], {"trim": q.metal, "band": 0.01})
	for s: float in [1.0, -1.0]:
		_cape(b, 62.0 if s > 0.0 else 196.0, 164.0 if s > 0.0 else 298.0, 0.37, 0.282, [q.coat, q.rich, q.rich], {"trim": q.metal, "band": 0.012, "line": [q.second, 0.02], "lining": q.second, "cut": "slope" if s > 0.0 else "rise", "drop": 0.02, "n": 13})
	C.plumage(b, Vector3.ZERO, I, [[0.044, 0.172, 0.166, 11, 0.1, 0.074], [0.088, 0.14, 0.132, 9, 0.082, 0.07]], [q.pearl, q.pearl], blush, 46.0, 314.0, 36.0, CZ, 0.012)
	_lapels(b, 0.076, [q.pearl, q.pearl], q.metal, -0.125, 0.06, [q.gem, Vector3(0.02, 0.026, 0.01)])
	_jabot(b, q, 3, 0.115, q.metal, 0.064, 0.038)
	_collar(b, 0.05, 0.12, 0.045, 34.0, [q.rich, q.rich], q.metal, q.second)
	C.brooch(b, Vector3(0, 0.06, 0.12), Basis(Vector3.RIGHT, -0.32), 0.034, q.metal, q.gem, 10, q.pearl)


## A kranok flame [param h] high, leaning by [param lean] (radians), its tip curling
## towards [param side].
static func _kranok(b: Dictionary, at: Vector3, basis: Basis, h: float, lean: float, metal: Color, side: float, heart: Variant = null) -> void:
	var turned := basis * Basis(Vector3.BACK, -lean)
	C.petal(b, at, turned, h, h * 0.42, "leaf", [heart if heart is Color else metal.darkened(0.1), metal], metal, {"both": true, "back": metal, "sway": side * h * 0.36, "bulge": 0.14, "edge": h * 0.05, "rows": 5})
	C.petal(b, at + turned * Vector3(side * h * 0.05, 0, 0.004), turned * Basis(Vector3.BACK, -side * 0.62), h * 0.6, h * 0.28, "leaf", [metal, metal.lightened(0.1)], null, {"both": true, "back": metal, "sway": side * h * 0.2, "rows": 4})


## จตุรเทพ: the Gandharva: a dancer's gold collar and crossed chains over rose silk.
static func _gandharva(b: Dictionary, q: Dictionary) -> void:
	var plum := F.satin(q.lining)
	_bodice(b, [q.rich, q.rich, q.coat])
	for s: float in [1.0, -1.0]:
		_cape(b, 66.0 if s > 0.0 else 196.0, 164.0 if s > 0.0 else 294.0, 0.15, 0.232, [plum, q.coat, F.satin(Color("ffc0e2"))], {"trim": q.metal, "band": 0.012, "folds": 3.5, "deep": 0.06, "lining": plum, "inset": 0.024, "cut": "points", "teeth": 2.0, "drop": 0.05})
	# The sabai across the breast, the chains crossed over it.
	C.strip(b, Tailor.curve([Vector3(0.112, 0.09, 0.02), Vector3(0.078, 0.034, 0.112), Vector3(-0.005, -0.05, 0.13), Vector3(-0.09, -0.12, 0.094)], 4), Vector3(0, 0.1, 1), 0.07, [q.rose, q.rose], {"trim": q.metal, "edge": 0.009, "bulge": 0.2})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.108, 0.02, 0.09), Vector3(s * 0.06, -0.03, 0.132), Vector3(0, -0.07, 0.14)], 3), Vector3(s * 0.2, 0, 1), 0.013, [q.metal, q.metal], {"bulge": 0.5})
	C.brooch(b, Vector3(0, -0.074, 0.142), I, 0.026, q.metal, q.gem, 8)
	# The collar: kranok points hung round a gorget of plum and gold.
	C.ring(b, Vector3(0, 0, CZ), I, 0.09, Vector2(0.142, 0.13), 13, 0.09, 0.076, "leaf", [q.metal, q.pale], q.metal, -58.0, -180.0, 180.0, {"edge": 0.007, "bulge": 0.22, "rows": 4, "lean": 0.02, "other": [plum, F.satin(Color("a0206a"))]}, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.128, 0.058, 0.062, CZ), Vector4(0.112, 0.104, 0.098, CZ), Vector4(0.078, 0.15, 0.134, CZ)], [q.metal, plum, plum], {"n": 24, "steps": 2, "trim": q.metal, "band": 0.012, "line": [q.coat, 0.01]})
	C.studs(b, Vector3(0, 0.1, CZ + 0.002), I, Vector2(0.127, 0.116), [-56.0, -28.0, 0.0, 28.0, 56.0], Vector3(0.02, 0.026, 0.01), q.gem, q.metal, "drop")
	for s: float in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.064, 0.09, -0.07), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.28), 0.15, s * -0.3, q.metal, -s, plum)


# --- Upper arms --------------------------------------------------------------------------

## The shoulder's own frame: +z out of the shoulder, tipped back by [param tilt].
static func _shoulder(side: float, tilt := 0.3) -> Basis:
	return Basis(Vector3.BACK, -side * tilt) * Basis(Vector3.UP, side * PI * 0.5)


## A rounded lame over the shoulder.
static func _lame(b: Dictionary, side: float, r: float, low: float, ramp: Array, trim: Variant, y := 0.0, x := 0.012, o := {}) -> void:
	C.cap(b, Vector3(side * x, y, -0.018), _shoulder(side, o.get("tilt", 0.3)), Vector3(r * 1.02, r * float(o.get("tall", 0.94)), r), float(o.get("lon", 136.0)), 88.0, low, ramp, trim, float(o.get("dip", 14.0)), o)


## Cloth along the arm through [param rows], [y, radius] from the shoulder down.
static func _sleeve(b: Dictionary, side: float, rows: Array, ramp: Array, o := {}) -> void:
	var set := {"n": 16, "steps": 4}
	set.merge(o, true)
	var line := []
	for r in rows:
		line.append(Vector4(r[0], r[1], float(r[1]) * 1.05, 0))
	C.robe(b, Vector3(side * 0.004, 0.004, -0.02), Basis(Vector3.BACK, side * 0.5), line, ramp, set)


## A slashed puff: the coat's cloth in broad bands, the shirt swelling between them.
static func _puff(b: Dictionary, side: float, r: float, long: float, ramp: Array, slash: Color, metal: Color, bands := 7) -> void:
	_sleeve(b, side, [[0.03, 0.03], [0.004, r * 0.95], [-long * 0.55, r * 1.0], [-long, 0.05]], [slash, slash, slash.darkened(0.08)], {"n": 14, "steps": 3})
	_sleeve(b, side, [[0.036, 0.028], [0.012, r * 0.86], [-long * 0.4, r * 1.03], [-long * 0.8, r * 0.88], [-long, 0.051]], ramp, {"n": bands * 4, "folds": bands, "deep": 0.09, "gather": 0.8, "shade": 0.08})
	var arm := Basis(Vector3.BACK, side * 0.5)
	C.circlet(b, Vector3(side * 0.004, 0.004, -0.02) + arm * Vector3(0, -long - 0.002, 0), arm, Vector2(0.05, 0.053), 0.009, metal, null, 14)


## Frills at the elbow, [param y] down the arm.
static func _cuff(b: Dictionary, side: float, y: float, r: float, out: float, fall: float, waves: int, cloth: Color, trim: Variant = null) -> void:
	var arm := Basis(Vector3.BACK, side * 0.5)
	C.frill(b, Vector3(side * 0.004, 0.004, -0.02) + arm * Vector3(0, -y, 0), arm, Vector2(r, r * 1.05), out, fall, waves, cloth, trim)


## A dress epaulette: a crested gold disc with its fringe.
static func _epaulette(b: Dictionary, side: float, r: float, field: Color, metal: Color, pale: Color, gem: Color, fringe := 0.045) -> void:
	var tilt := Basis(Vector3.BACK, -side * 0.4)
	var top := Vector3(side * 0.016, 0.022, -0.018)
	C.robe(b, top, tilt, [Vector4(0.004, r * 0.92, r * 0.92, 0), Vector4(-0.012, r * 1.04, r * 1.04, 0), Vector4(-0.012 - fringe, r * 1.1, r * 1.1, 0)], [metal.darkened(0.1), metal, metal.lightened(0.1)], {"n": 32, "steps": 2, "folds": 16, "deep": 0.045, "gather": 0.4, "shade": 0.35})
	C.turn(b, top, tilt, [Vector2(0.0, 0.034), Vector2(r * 0.5, 0.03), Vector2(r * 0.72, 0.022), Vector2(r * 0.72, 0.028), Vector2(r * 0.94, 0.018), Vector2(r * 1.06, 0.002), Vector2(r * 1.0, -0.012)], [field, field, field, metal.lightened(0.12), metal, metal, metal.darkened(0.12)], 16)
	C.gem(b, top + tilt * Vector3(side * r * 0.2, 0.032, r * 0.1), tilt * Basis(Vector3.RIGHT, -PI * 0.5 + 0.3), Vector3(0.03, 0.03, 0.014), gem, pale)


static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var cream: Color = q.cream
	var coat: Color = q.coat
	var rich: Color = q.rich
	var second: Color = q.second
	var metal: Color = q.metal
	if t < 2:
		_sleeve(b, side, [[0.034, 0.03], [0.01, 0.056], [-0.05, 0.066], [-0.096, 0.076], [-0.124, 0.048]], [cream, cream, cream.darkened(0.1)], {"n": 20, "folds": 6, "deep": 0.05, "gather": 0.5})
		_lame(b, side, 0.074, 14.0, [coat, coat.darkened(0.1)], coat.darkened(0.32), 0.0, 0.006, {"dip": 6.0, "n": 10, "rows": 3})
		return
	if t < 4:
		var ramp := [second, second, second.darkened(0.1)] if side > 0.0 else [coat, coat, coat.darkened(0.1)]
		_puff(b, side, 0.072, 0.082, ramp, cream, metal)
		_cuff(b, side, 0.084, 0.05, 0.026, 0.034, 6, cream)
		return
	if t < 7:
		_puff(b, side, 0.078, 0.088, [coat, coat, coat.darkened(0.1)], cream, metal)
		_cuff(b, side, 0.09, 0.05, 0.036, 0.042, 6, cream)
		_lame(b, side, 0.086, 26.0, [coat.darkened(0.05), rich], metal, 0.008, 0.01, {"dip": 8.0, "rows": 3})
		return
	if t < 10:
		_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.062], [-0.1, 0.066]], [rich, rich, coat.darkened(0.1)], {"n": 14})
		_sleeve(b, side, [[-0.072, 0.066], [-0.1, 0.074], [-0.112, 0.082]], [second, second], {"n": 14, "steps": 2, "trim": metal, "band": 0.009, "lining": q.lining})
		_cuff(b, side, 0.106, 0.052, 0.034, 0.036, 6, cream)
		_epaulette(b, side, 0.082 + 0.004 * (t - 7), rich, metal, q.pale, q.gem)
		return
	match t:
		10:
			# Great melons of cream caught in petals of brocade.
			_sleeve(b, side, [[0.034, 0.03], [0.004, 0.084], [-0.05, 0.09], [-0.1, 0.056]], [cream, cream, cream.darkened(0.08)], {"n": 15, "folds": 5, "deep": 0.05, "gather": 0.7})
			for k in 5:
				var turn := Basis(Vector3.BACK, side * 0.5) * Basis(Vector3.UP, TAU * k / 5.0 + (0.0 if side > 0.0 else PI))
				C.strip(b, Tailor.curve([turn * Vector3(0, 0.044, 0.024), turn * Vector3(0, 0.016, 0.08), turn * Vector3(0, -0.04, 0.1), turn * Vector3(0, -0.104, 0.062)], 2).map(func(v: Vector3) -> Vector3: return v + Vector3(side * 0.004, 0.004, -0.02)), [turn * Vector3(0, 1, 0.4), turn.z, turn * Vector3(0, -0.4, 1)], 0.064, [rich, rich], {"trim": metal, "edge": 0.007, "bulge": 0.15, "cols": 2})
			var arm := Basis(Vector3.BACK, side * 0.5)
			C.circlet(b, Vector3(side * 0.004, 0.004, -0.02) + arm * Vector3(0, -0.106, 0), arm, Vector2(0.056, 0.059), 0.012, metal, second, 14)
			_cuff(b, side, 0.114, 0.05, 0.046, 0.05, 7, cream, metal)
			# A rose pinned on the shoulder.
			_rose(b, Vector3(side * 0.05, 0.068, 0.012), Basis(Vector3.BACK, -side * 0.5) * Basis(Vector3.RIGHT, -0.95), 0.046, q)
		11:
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.062], [-0.118, 0.07]], [rich, rich, coat], {"n": 14, "steps": 3})
			_sleeve(b, side, [[-0.082, 0.078], [-0.1, 0.092], [-0.118, 0.09], [-0.128, 0.076]], [q.fur, q.fur, (q.fur as Color).darkened(0.12)], {"n": 18, "steps": 3, "folds": 9, "deep": 0.04, "gather": 0.8})
			_lame(b, side, 0.118, -18.0, [second, q.rose, q.rose], metal, -0.014, 0.014, {"dip": 20.0, "tall": 0.88})
			_lame(b, side, 0.111, 10.0, [metal.darkened(0.06), metal, metal.lightened(0.08)], q.pale, 0.006, 0.016, {"dip": 18.0, "ridge": 0.05})
			_lame(b, side, 0.112, 40.0, [rich, rich], q.pale, 0.017, 0.016, {"dip": 12.0, "tall": 0.96, "rows": 3})
			C.plaque(b, Vector3(side * 0.09, 0.08, 0.022), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.7), C.star_line(0.032, 8, 0.6), q.pale, null, 0.006)
			C.gem(b, Vector3(side * 0.094, 0.086, 0.025), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.7), Vector3(0.024, 0.024, 0.012), q.gem, metal)
		12:
			# Three flounces to the elbow under a stiff gold cap.
			for k in 3:
				_cuff(b, side, 0.02 + 0.036 * k, 0.056, 0.044 + 0.008 * k, 0.05, 7, [rich, cream, rich][k], metal)
			_lame(b, side, 0.112, 6.0, [second, q.rose, q.rose], metal, 0.0, 0.016, {"dip": 14.0, "band": 0.2})
			for k in 5:
				var a := (k - 2) * 0.5
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a)
				C.tassel(b, Vector3(side * 0.014, 0.0 - 0.012 * (1.0 - absf(k - 2.0) * 0.5), -0.018) + turn * Vector3(0, 0, 0.114), I, 0.052, metal, q.pale)
			C.brooch(b, Vector3(side * 0.094, 0.066, 0.004), Basis(Vector3.UP, side * 1.2) * Basis(Vector3.RIGHT, -0.65), 0.034, metal, q.gem, 10, coat)
		13:
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.066], [-0.13, 0.108]], [rich, rich, coat], {"trim": metal, "band": 0.012, "line": [second, 0.016], "lining": second, "cut": "back", "drop": 0.05, "folds": 4, "deep": 0.05})
			_cuff(b, side, 0.09, 0.052, 0.034, 0.05, 6, cream)
			# A capelet in two pointed tiers, a gold clef on the lower.
			_lame(b, side, 0.128, -16.0, [coat.darkened(0.2), rich, rich], metal, -0.012, 0.014, {"dip": 26.0, "tall": 0.9})
			_lame(b, side, 0.119, 24.0, [second, q.rose, q.rose], metal, 0.014, 0.018, {"dip": 20.0, "ridge": 0.06})
			C.gem(b, Vector3(side * 0.098, 0.082, 0.02), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.7), Vector3(0.036, 0.046, 0.018), q.gem, q.pale, "drop")
			C.clef(b, Vector3(side * 0.132, 0.008, 0.022), Basis(Vector3.UP, side * 1.2) * Basis(Vector3.RIGHT, -0.16), 0.036, q.pale)
		14:
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.07], [-0.14, 0.116]], [second, second, (second as Color).lerp(coat, 0.35)], {"trim": metal, "band": 0.009, "lining": coat, "folds": 6, "deep": 0.08, "cut": "back", "drop": 0.06, "n": 24})
			_lame(b, side, 0.092, 4.0, [rich, rich], metal, 0.0, 0.01, {"dip": 6.0})
			# Laurel lying over the shoulder.
			for k in 6:
				var a := (k - 2.5) * 0.44
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.75)
				C.petal(b, Vector3(side * 0.02, 0.07, -0.018) + turn * Vector3(0, 0, 0.012), C.down(turn), 0.1, 0.046, "leaf", [metal, q.pale], null, {"lean": -0.03, "rows": 4, "bulge": 0.3})
			C.gem(b, Vector3(side * 0.042, 0.092, -0.012), Basis(Vector3.BACK, -side * 0.6) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.036, 0.036, 0.018), q.gem, metal)
		15:
			var lights: Array = q.aurora
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.066], [-0.134, 0.114]], lights, {"trim": metal, "band": 0.01, "lining": q.lining, "folds": 6, "deep": 0.09, "cut": "scallop", "teeth": 6.0, "drop": 0.02, "n": 24})
			_cuff(b, side, 0.086, 0.05, 0.034, 0.05, 6, cream)
			# A curtain of light standing up off the shoulder.
			for k in 5:
				var a := -0.12 + 0.3 * k
				C.petal(b, Vector3(side * 0.036, 0.05, -0.03), Basis(Vector3.BACK, -side * a) * Basis(Vector3.RIGHT, -0.12), [0.13, 0.165, 0.18, 0.16, 0.125][k], 0.074, "tongue", [lights[0], lights[1], lights[2], lights[3]], metal, {"both": true, "back": lights, "edge": 0.007, "rows": 4, "bulge": 0.22})
			_lame(b, side, 0.1, 14.0, [q.lining, rich], metal, 0.004, 0.014, {"dip": 12.0})
			_star(b, Vector3(side * 0.082, 0.062, 0.03), Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.5), 0.042, q)
		16:
			var white := F.satin(Color("f6f8ff"))
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.066], [-0.13, 0.11]], [white, second, coat], {"trim": metal, "band": 0.009, "lining": q.lining, "folds": 5, "deep": 0.07, "cut": "scallop", "teeth": 5.0, "drop": 0.02, "n": 20})
			for d in [[0.05, 0.014, 0.036, 0.05], [0.078, 0.0, -0.02, 0.054], [0.036, 0.046, -0.024, 0.056]]:
				C.ball(b, Vector3(side * d[0], d[1], d[2]), d[3], q.pearl, 9)
			# Blades of crystal blown back off the shoulder.
			for k in 4:
				C.beam(b, Vector3(side * 0.07, 0.04, -0.03), Basis(Vector3.UP, side * 0.45), side * (0.35 + 0.34 * k), 0.02, [0.13, 0.17, 0.155, 0.12][k], 0.052, [q.gem, F.gem(Color("ffffff")), q.gem2, q.gem][k])
			C.gem(b, Vector3(side * 0.084, 0.044, 0.034), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.3), Vector3(0.034, 0.034, 0.016), q.gem, metal)
		17:
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.06], [-0.05, 0.064], [-0.12, 0.078]], [rich, rich, coat], {"trim": metal, "band": 0.01, "line": [second, 0.014], "lining": second, "n": 14})
			_cuff(b, side, 0.112, 0.052, 0.046, 0.05, 7, cream, metal)
			# A great shell of pearl over plumes.
			for r in 2:
				var n := 5 - r
				for k in n:
					var a := (k - (n - 1) * 0.5) * 0.56
					var turn := Basis(Vector3.BACK, -side * 0.1) * Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.72 + 0.2 * r)
					C.feather(b, Vector3(side * 0.012, 0.02 + 0.024 * r, -0.018) + turn * Vector3(0, 0, 0.07 - 0.016 * r), turn, 0.124 - 0.016 * r, 0.072, [q.pearl, q.pearl], F.pearl(Color("ffd0e2")), -0.02)
			for k in 7:
				var a := (k - 3) * 0.4
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.95 + 0.06 * absf(k - 3.0))
				C.petal(b, Vector3(side * 0.018, 0.072, -0.018), C.down(turn), 0.104, 0.052, "round", [q.pearl, q.pearl], metal, {"lean": -0.03, "edge": 0.005, "bulge": 0.4, "rows": 4})
			C.gem(b, Vector3(side * 0.03, 0.094, -0.012), Basis(Vector3.BACK, -side * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.3), Vector3(0.036, 0.036, 0.018), q.gem, metal)
		_:
			var plum := F.satin(q.lining)
			_sleeve(b, side, [[0.03, 0.03], [0.004, 0.058], [-0.05, 0.06], [-0.11, 0.06]], [rich, rich, coat], {"trim": metal, "band": 0.012, "line": [plum, 0.012], "n": 14, "steps": 3})
			_sleeve(b, side, [[-0.1, 0.06], [-0.125, 0.08], [-0.15, 0.096]], [plum, F.satin(Color("a0206a"))], {"trim": metal, "band": 0.009, "n": 20, "steps": 2, "cut": "points", "teeth": 5.0, "drop": 0.03, "lining": coat})
			for k in 5:
				var a := (k - 2) * 0.62
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.7)
				C.petal(b, Vector3(side * 0.016, 0.046, -0.018) + turn * Vector3(0, 0, 0.034), C.down(turn), 0.12, 0.086, "leaf", [q.rose, coat], metal, {"lean": -0.03, "edge": 0.008, "bulge": 0.22, "rows": 5})
			# The dancer's shoulder: a gold wing curling up, a smaller one in it.
			var sweep := Basis(Vector3.UP, side * 0.25)
			C.strip(b, Tailor.curve([Vector3(-side * 0.03, 0.07, -0.02), Vector3(side * 0.06, 0.066, -0.016), Vector3(side * 0.15, 0.09, -0.02), Vector3(side * 0.205, 0.165, -0.03), Vector3(side * 0.19, 0.225, -0.036)], 3), [Vector3(0, 1, 0.8), Vector3(-side * 0.5, 0.8, 0.8), Vector3(-side, 0.1, 0.6)], func(u: float) -> float: return 0.12 * (1.0 - pow(u, 1.8)) + 0.004, [metal, q.pale, metal], {"bulge": 0.2, "trim": q.pale, "edge": 0.008, "lined": true})
			_kranok(b, Vector3(side * 0.09, 0.066, 0.012), sweep, 0.13, side * 0.86, metal, -side, plum)
			C.brooch(b, Vector3(side * 0.072, 0.07, 0.034), Basis(Vector3.UP, side * 0.75) * Basis(Vector3.RIGHT, -0.5), 0.032, metal, q.gem, 8, coat)


## A silk rose: three rounds of petals about a gold heart.
static func _rose(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary) -> void:
	var tones := [(q.second as Color).darkened(0.12), q.second, (q.second as Color).lightened(0.12)]
	for ring in 2:
		var n := 6 - ring
		for k in n:
			var turn := basis * Basis(Vector3.BACK, TAU * (k + 0.5 * ring) / n) * Basis(Vector3.RIGHT, 0.35 + 0.4 * ring)
			C.petal(b, at + basis * Vector3(0, 0, r * 0.12 * ring), turn, r * (1.0 - 0.26 * ring), r * (0.95 - 0.2 * ring), "round", [tones[ring], tones[ring + 1]], null, {"rows": 3, "bulge": -0.2})
	C.ball(b, at + basis * Vector3(0, 0, r * 0.26), r * 0.24, q.metal, 6)


# --- Hips --------------------------------------------------------------------------------

const HZ := -0.018


static func _fall_rows(low: float, wide: float, fit := 1.0, top := 0.1) -> Array:
	return [Vector4(top + 0.055, 0.106 * fit, 0.098 * fit, HZ), Vector4(top, 0.12 * fit, 0.11 * fit, HZ), Vector4(top - 0.05, 0.142 * fit, 0.132 * fit, HZ), Vector4(lerpf(top - 0.05, low, 0.55), lerpf(0.142 * fit, wide, 0.62), lerpf(0.132 * fit, wide * 0.97, 0.62), HZ), Vector4(low, wide, wide * 0.97, HZ)]


## A skirt from the waist to [param low], open [param gap] degrees either side in front.
static func _skirt(b: Dictionary, low: float, wide: float, ramp: Array, gap: float, o: Dictionary) -> void:
	var set := {"from": gap, "to": 360.0 - gap, "n": 28, "steps": 4, "folds": 7, "deep": 0.06, "inset": 0.012}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, _fall_rows(low, wide, o.get("slim", 1.0)), ramp, set)


## The tailcoat: cut away in front at [param high], two long tails behind to [param low],
## split up the middle.
static func _tails(b: Dictionary, gap: float, high: float, low: float, wide: float, ramp: Array, o: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var set := {"from": gap if s > 0.0 else 183.0, "to": 177.0 if s > 0.0 else 360.0 - gap, "n": 14, "steps": 4, "folds": 2.5, "deep": 0.05, "bite": 1.5, "inset": 0.012, "drop": high - low, "cut": func(_f: float, a: float) -> float: return smoothstep(-0.35, 1.0, -cos(a)) * (1.0 - 0.16 * smoothstep(0.92, 1.0, -cos(a)))}
		set.merge(o, true)
		var rows := _fall_rows(high, wide, o.get("slim", 1.0))
		rows[2] = Vector4(0.05, 0.156, 0.146, HZ)
		C.robe(b, Vector3.ZERO, I, rows, ramp, set)


## The two points of the waistcoat under the belt.
static func _points(b: Dictionary, long: float, wide: float, ramp: Array, metal: Color) -> void:
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * wide * 0.42, 0.095, 0.098), C.down(Basis(Vector3.UP, s * 0.3) * Basis(Vector3.RIGHT, -0.34)), long, wide, "spear", ramp, metal, {"rows": 4, "lean": 0.01, "sway": -s * wide * 0.1})


## The band between the legs, from the belt down.
static func _front(b: Dictionary, long: float, width: Variant, ramp: Array, metal: Color, o := {}, z := 0.112) -> void:
	var set := {"trim": metal, "edge": 0.009, "bulge": 0.12}
	set.merge(o, true)
	C.strip(b, C.fall(Vector3(0, 0.085, z), I, long, 0.108), Vector3(0, 0.1, 1), width, ramp, set)


## The sash wound round the waist and its ends at the hero's right hip.
static func _sash(b: Dictionary, q: Dictionary, ramp: Array, metal: Color, tall: float, ends: int, long: float) -> void:
	C.robe(b, Vector3.ZERO, I, [Vector4(0.09 + tall, 0.12, 0.111, HZ), Vector4(0.09, 0.131, 0.121, HZ), Vector4(0.09 - tall, 0.13, 0.12, HZ)], ramp, {"n": 20, "steps": 2, "folds": 4, "deep": 0.012, "gather": 1.0})
	for k in ends:
		C.petal(b, Vector3(-0.102 + 0.014 * k, 0.088, 0.066 + 0.012 * k), C.down(Basis(Vector3.UP, -0.95 + 0.28 * k) * Basis(Vector3.RIGHT, -0.34) * Basis(Vector3.BACK, 0.12 - 0.2 * k)), long * (1.0 - 0.18 * k), 0.062, "flare", ramp, metal, {"rows": 3, "edge": 0.007, "bulge": 0.2})


static func _belt(b: Dictionary, q: Dictionary, tall: float, inlay: Color, stones: Array) -> void:
	C.circlet(b, Vector3(0, 0.09, HZ), I, Vector2(0.127, 0.117), tall, q.metal, inlay)
	if not stones.is_empty():
		C.studs(b, Vector3(0, 0.09, HZ), I, Vector2(0.133, 0.123), stones, Vector3(0.02, 0.026, 0.01), q.gem, q.metal)


static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var cream: Color = q.cream
	var coat: Color = q.coat
	var rich: Color = q.rich
	var second: Color = q.second
	var metal: Color = q.metal
	if t < 2:
		_skirt(b, 0.0, 0.138, [cream, cream.darkened(0.1)], 16.0, {"slim": 0.86, "n": 24, "steps": 2, "folds": 8})
		_skirt(b, -0.03 - 0.012 * t, 0.186, [coat, coat, coat.darkened(0.1)], 24.0, {"trim": coat.darkened(0.32), "band": 0.011, "cut": "points", "teeth": 6.0, "drop": 0.03, "folds": 6, "lining": coat.darkened(0.45)})
		_sash(b, q, [second.lightened(0.05), second, second.darkened(0.12)], second.darkened(0.25), 0.024, 2, 0.15)
		C.ball(b, Vector3(-0.1, 0.09, 0.07), 0.022, second, 7)
		return
	if t < 4:
		# Tabs in two colours, turn about.
		_skirt(b, 0.0, 0.17, [cream, cream.darkened(0.12)], 10.0, {"slim": 0.94, "n": 24, "steps": 2, "folds": 8})
		C.ring(b, Vector3(0, 0, HZ), I, 0.086, Vector2(0.128, 0.118), 10, 0.135 + 0.01 * (t - 2), 0.094, "tongue", [coat, coat], metal, -28.0, 18.0, 342.0, {"edge": 0.008, "bulge": 0.18, "rows": 4, "other": [second, second]}, true)
		_belt(b, q, 0.022, coat.darkened(0.3), [])
		C.gem(b, Vector3(0, 0.09, 0.108), I, Vector3(0.036, 0.034, 0.015), q.gem, metal, "square")
		return
	if t < 7:
		_tails(b, 34.0, 0.0, -0.13 - 0.016 * (t - 4), 0.2, [coat, coat, coat.darkened(0.06)], {"trim": metal, "band": 0.011, "lining": second})
		_points(b, 0.1, 0.092, [second.darkened(0.06), second], metal)
		_sash(b, q, [second.lightened(0.04), second, second.darkened(0.1)], metal, 0.02, 2, 0.17)
		C.brooch(b, Vector3(-0.098, 0.09, 0.07), Basis(Vector3.UP, -0.95), 0.028, metal, q.gem, 8)
		return
	if t < 10:
		_skirt(b, -0.05, 0.14, [cream, cream, cream.darkened(0.08)], 40.0, {"slim": 0.82, "n": 36, "steps": 2, "folds": 11, "deep": 0.05, "trim": metal, "band": 0.008, "side": 0.0})
		_tails(b, 30.0, 0.0, -0.18 - 0.012 * (t - 7), 0.212, [rich, rich, coat], {"trim": metal, "band": 0.012, "lining": second, "line": [second, 0.016]})
		_points(b, 0.105, 0.096, [second.darkened(0.06), q.rose], metal)
		_belt(b, q, 0.024, coat.darkened(0.35), [-44.0, 44.0])
		C.tablet(b, Vector3(0, 0.09, 0.108), I, 0.06, 0.046, 0.012, [[0.0, 0.0, metal.darkened(0.1)], [0.005, 0.008, metal.lightened(0.12)], [0.01, 0.005, rich]])
		C.gem(b, Vector3(0, 0.09, 0.113), I, Vector3(0.026, 0.026, 0.013), q.gem, metal)
		# The sabretache on its straps.
		var hang := Basis(Vector3.UP, -1.05) * Basis(Vector3.RIGHT, -0.3)
		C.petal(b, Vector3(-0.142, 0.03, 0.056), C.down(hang), 0.13, 0.105, "shield", [rich, rich], metal, {"edge": 0.009, "bulge": 0.16, "rows": 5})
		C.lyre(b, Vector3(-0.162, -0.026, 0.074), hang, 0.062, metal, q.gem, metal, 0, 0.08)
		return
	match t:
		10:
			_skirt(b, -0.09, 0.146, [cream, cream, cream.darkened(0.06)], 40.0, {"slim": 0.82, "n": 40, "steps": 2, "folds": 11, "deep": 0.055, "trim": metal, "band": 0.009, "side": 0.0})
			_tails(b, 30.0, 0.0, -0.225, 0.226, [rich, rich, rich], {"trim": metal, "band": 0.014, "lining": second, "line": [second, 0.02]})
			# The coat's corners buttoned back to show the rose silk.
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(s * 0.098, 0.082, 0.07), C.down(Basis(Vector3.UP, s * 0.95) * Basis(Vector3.RIGHT, -0.42)), 0.17, 0.12, "spear", [second, q.rose], metal, {"edge": 0.01, "bulge": 0.2, "rows": 5})
				C.gem(b, Vector3(s * 0.158, -0.012, 0.118), Basis(Vector3.UP, s * 0.95) * Basis(Vector3.RIGHT, -0.4), Vector3(0.024, 0.03, 0.012), q.gem, metal, "drop")
			_points(b, 0.115, 0.1, [cream, cream], metal)
			_belt(b, q, 0.026, second, [-40.0, 40.0])
			_rose(b, Vector3(0, 0.09, 0.11), I, 0.044, q)
		11:
			_skirt(b, -0.15, 0.208, [q.rose, q.rose, q.rose], 34.0, {"slim": 0.88, "trim": metal, "band": 0.01, "line": [coat, 0.018], "lining": q.lining, "folds": 7, "deep": 0.06})
			# Fur round the hem.
			C.robe(b, Vector3.ZERO, I, [Vector4(-0.132, 0.206, 0.2, HZ), Vector4(-0.146, 0.228, 0.221, HZ), Vector4(-0.166, 0.228, 0.221, HZ), Vector4(-0.178, 0.206, 0.2, HZ)], [q.fur, q.fur, (q.fur as Color).darkened(0.12)], {"from": 34.0, "to": 326.0, "n": 36, "steps": 3, "folds": 18, "deep": 0.025, "gather": 1.0, "shade": 0.1})
			_tails(b, 40.0, 0.0, -0.1, 0.218, [rich, rich, rich], {"trim": metal, "band": 0.013, "lining": q.lining})
			_points(b, 0.12, 0.1, [rich, rich], metal)
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(s * 0.114, 0.086, 0.046), C.down(Basis(Vector3.UP, s * 1.15) * Basis(Vector3.RIGHT, -0.44)), 0.13, 0.12, "shield", [metal.darkened(0.04), metal], q.pale, {"edge": 0.009, "bulge": 0.2})
				C.gem(b, Vector3(s * 0.158, 0.03, 0.07), Basis(Vector3.UP, s * 1.15) * Basis(Vector3.RIGHT, -0.35), Vector3(0.026, 0.034, 0.014), q.gem, q.pale, "drop")
			_belt(b, q, 0.026, coat, [])
			C.plaque(b, Vector3(0, 0.09, 0.11), I, C.star_line(0.042, 8, 0.62), q.pale, coat, 0.007)
			C.gem(b, Vector3(0, 0.09, 0.118), I, Vector3(0.03, 0.03, 0.015), q.gem, metal)
		12:
			# Flounces falling behind like a dancer's train.
			for k in range(3, -1, -1):
				var y := 0.05 - 0.066 * k
				C.frill(b, Vector3(0, y, HZ - 0.006 * k), I, Vector2(0.132 + 0.026 * k, 0.122 + 0.028 * k), 0.052 + 0.004 * k, 0.082, 9, [cream, rich, cream, rich][k], metal, 40.0 + 7.0 * k, 320.0 - 7.0 * k, {"cut": "back", "drop": 0.012 * k, "bite": 1.0, "n": 27})
			_points(b, 0.1, 0.1, [second, q.rose], metal)
			_sash(b, q, [second, second, second.lightened(0.04)], metal, 0.036, 2, 0.22)
			C.circlet(b, Vector3(0, 0.124, HZ), I, Vector2(0.119, 0.11), 0.007, metal, null)
			C.circlet(b, Vector3(0, 0.056, HZ), I, Vector2(0.132, 0.122), 0.007, metal, null)
			C.brooch(b, Vector3(0, 0.09, 0.112), I, 0.04, metal, q.gem, 10, coat)
			C.brooch(b, Vector3(-0.1, 0.088, 0.072), Basis(Vector3.UP, -0.95), 0.028, metal, q.gem2, 8)
		13:
			_skirt(b, -0.16, 0.205, [q.rose, second, second.darkened(0.1)], 34.0, {"slim": 0.92, "n": 24, "steps": 3, "trim": metal, "band": 0.01})
			_tails(b, 34.0, -0.09, -0.262, 0.248, [coat.darkened(0.15), rich, rich, rich], {"trim": metal, "band": 0.015, "lining": second, "n": 14, "bite": 1.2})
			_front(b, 0.2, 0.082, [coat.darkened(0.3), rich], metal, {"end": "point", "tip": 0.03})
			C.note(b, Vector3(0.0, -0.05, 0.168), Basis(Vector3.RIGHT, -0.62), 0.062, metal)
			for s: float in [-1.0, 1.0]:
				C.gem(b, Vector3(s * 0.116, 0.044, 0.09), Basis(Vector3.UP, s * 0.9) * Basis(Vector3.RIGHT, -0.32), Vector3(0.03, 0.04, 0.015), q.gem, q.pale, "drop")
				C.tassel(b, Vector3(s * 0.06, 0.082, 0.112), Basis(Vector3.RIGHT, -0.3), 0.11, second, metal)
			_belt(b, q, 0.026, q.lining, [-30.0, 30.0])
			C.brooch(b, Vector3(0, 0.09, 0.112), I, 0.038, metal, q.gem, 10, second)
		14:
			_skirt(b, -0.19, 0.222, [rich, rich, rich], 30.0, {"slim": 0.96, "trim": metal, "band": 0.013, "line": [second, 0.018], "lining": q.lining})
			# The mantle's end wound across the hips and down the left side.
			for k in 3:
				C.strip(b, Tailor.curve([Vector3(-0.128, 0.09 - 0.014 * k, 0.0), Vector3(-0.09, 0.066 - 0.02 * k, 0.094), Vector3(0.0, 0.03 - 0.03 * k, 0.134 + 0.004 * k), Vector3(0.1, 0.02 - 0.034 * k, 0.104 + 0.006 * k), Vector3(0.166, 0.03 - 0.034 * k, -0.004), Vector3(0.136, 0.042 - 0.032 * k, -0.104)], 2), [Vector3(-1, 0.3, 0.3), Vector3(0, 0.3, 1), Vector3(1, 0.3, 0.2), Vector3(0.8, 0.3, -0.7)], 0.054, [second, second], {"bulge": 0.45, "trim": metal if k == 2 else null, "edge": 0.007})
			_front(b, 0.26, func(u: float) -> float: return lerpf(0.07, 0.092, u), [rich, rich], metal, {"end": "swallow", "tip": 0.03}, 0.11)
			C.circlet(b, Vector3(0, 0.1, HZ), I, Vector2(0.125, 0.115), 0.012, metal, null)
			C.lyre(b, Vector3(0, 0.092, 0.122), I, 0.09, metal, q.gem, q.light, 3, 0.07)
		15:
			var lights: Array = q.aurora
			# Two curtains of light over the night.
			_skirt(b, -0.205, 0.226, lights, 28.0, {"slim": 0.86, "n": 40, "steps": 3, "folds": 9, "deep": 0.09, "trim": metal, "band": 0.011, "cut": "scallop", "teeth": 9.0, "drop": 0.02, "lining": q.lining})
			# (Fold on fold and in close rows: laid over the lap in the saddle, the lower one came through.)
			_skirt(b, -0.09, 0.236, [rich, lights[0], lights[1]], 28.0, {"slim": 1.03, "n": 36, "steps": 5, "folds": 9, "deep": 0.09, "trim": metal, "band": 0.01, "cut": func(_f: float, a: float) -> float: return 0.5 + 0.5 * sin(a), "drop": 0.05})
			_front(b, 0.25, func(u: float) -> float: return lerpf(0.08, 0.108, u), [q.lining, F.satin(Color("3c1658"))], metal, {"end": "point", "tip": 0.035})
			_star(b, Vector3(0, -0.058, 0.174), Basis(Vector3.RIGHT, -0.5), 0.034, q)
			for s: float in [-1.0, 1.0]:
				C.strip(b, C.lay(_fall_rows(-0.09, 0.224), s * 34.0, 0.088, 0.25, 0.03), Vector3(s * 0.55, 0.25, 0.8), 0.05, [lights[3], lights[2], lights[1]], {"trim": metal, "edge": 0.007, "end": "swallow", "tip": 0.024})
			_belt(b, q, 0.024, q.lining, [-60.0, -32.0, 32.0, 60.0])
			_star(b, Vector3(0, 0.09, 0.114), I, 0.052, q)
		16:
			var white := F.satin(Color("f6f8ff"))
			_skirt(b, -0.12, 0.212, [white, second, second], 34.0, {"slim": 0.93, "n": 36, "steps": 3, "folds": 8, "deep": 0.08, "trim": metal, "band": 0.01, "cut": "scallop", "teeth": 8.0, "drop": 0.03, "lining": q.lining})
			# Swallow tails: long feathers of sky.
			for s: float in [-1.0, 1.0]:
				for k in 3:
					var a: float = PI + s * (0.24 + 0.46 * k)
					C.petal(b, Vector3(sin(a) * 0.128, 0.088, cos(a) * 0.118 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.33)), [0.36, 0.29, 0.22][k], 0.13, "lancet", [rich, coat, second] if k != 1 else [second, white], metal, {"edge": 0.01, "bulge": 0.16, "both": true, "back": q.lining, "rows": 5})
			_tails(b, 38.0, 0.02, -0.04, 0.19, [rich, rich], {"trim": metal, "band": 0.011, "n": 12, "steps": 3})
			_front(b, 0.23, 0.076, [white, second, coat], metal, {"end": "round", "tip": 0.03})
			for k in 5:
				var a := deg_to_rad(-64.0 + 32.0 * k)
				C.ball(b, Vector3(sin(a) * 0.136, 0.064, cos(a) * 0.126 + HZ), 0.028 - 0.004 * (k % 2), q.pearl, 8)
			_belt(b, q, 0.022, coat, [])
			C.gem(b, Vector3(0, 0.09, 0.114), I, Vector3(0.05, 0.044, 0.02), q.gem, metal, "diamond")
		17:
			_skirt(b, -0.15, 0.186, [q.second, q.rose, q.rose], 34.0, {"slim": 0.86, "n": 28, "steps": 3, "trim": metal, "band": 0.011, "lining": q.lining})
			# Swans' feathers trailing under the ivory tails.
			C.plumage(b, Vector3(0, 0, -0.012), I, [[0.0, 0.16, 0.156, 5, 0.25, 0.1], [0.045, 0.146, 0.138, 4, 0.19, 0.094]], [q.pearl, q.pearl], F.pearl(Color("ffd0e2")), 138.0, 222.0, 20.0, HZ, 0.04)
			_tails(b, 32.0, 0.0, -0.17, 0.218, [coat, rich, rich], {"trim": metal, "band": 0.013, "lining": second, "line": [second, 0.018]})
			_points(b, 0.11, 0.096, [q.pearl, q.pearl], metal)
			_front(b, 0.24, 0.066, [second, q.rose], metal, {"end": "point", "tip": 0.03}, 0.106)
			C.note(b, Vector3(0.0, -0.064, 0.171), Basis(Vector3.RIGHT, -0.52), 0.056, metal, true)
			_belt(b, q, 0.024, q.lining, [-62.0, -36.0, 36.0, 62.0])
			C.brooch(b, Vector3(0, 0.09, 0.112), I, 0.038, metal, q.gem, 10, q.pearl)
		_:
			var plum := F.satin(q.lining)
			_skirt(b, -0.19, 0.22, [q.rose, q.rose, q.rose], 32.0, {"slim": 0.95, "trim": metal, "band": 0.013, "line": [plum, 0.02], "lining": plum, "n": 26, "steps": 3, "folds": 6})
			# The bird's tail: long plumes of rose curling up behind the hips.
			for s: float in [-1.0, 1.0]:
				for k in 3:
					var a: float = PI - s * (0.35 + 0.5 * k)
					var out := Vector3(sin(a), 0, cos(a))
					var root := Vector3(sin(a) * 0.13, 0.07, cos(a) * 0.12 + HZ)
					var reach: float = [1.0, 0.94, 0.8][k]
					C.strip(b, Tailor.curve([root, root + out * 0.07 * reach + Vector3(0, -0.09 * reach, 0), root + out * 0.15 * reach + Vector3(0, -0.19 * reach, 0), root + out * 0.24 * reach + Vector3(0, -0.23 * reach, 0), root + out * 0.3 * reach + Vector3(0, -0.17 * reach, 0)], 2), [out + Vector3(0, 0.6, 0), Vector3(0, 1, 0) + out * 0.4, Vector3(0, 1, 0) - out * 0.4], func(u: float) -> float: return 0.1 * (0.6 + 0.4 * sin(PI * u)) * sqrt(1.0 - 0.94 * pow(u, 3.0)), [plum, coat, F.satin(Color("ffe0f0"))] if k != 1 else [q.rose, q.rose], {"trim": metal, "edge": 0.008, "bulge": 0.2})
			C.ring(b, Vector3(0, 0, HZ), I, 0.088, Vector2(0.134, 0.124), 9, 0.13, 0.11, "leaf", [plum, F.satin(Color("a0206a"))], metal, -36.0, 26.0, 334.0, {"edge": 0.009, "bulge": 0.22, "lean": 0.03, "rows": 4, "other": [coat, q.rose]}, true)
			_front(b, 0.275, func(u: float) -> float: return lerpf(0.076, 0.112, u), [plum, plum], metal, {"end": "point", "tip": 0.045, "edge": 0.012})
			C.strip(b, C.fall(Vector3(0, 0.08, 0.13), I, 0.21, 0.064), Vector3(0, 0.1, 1), 0.044, [q.rose, q.rose], {"trim": metal, "edge": 0.007, "end": "point", "tip": 0.02, "gems": [q.gem, metal, Vector3(0.018, 0.024, 0.009), 2]})
			_belt(b, q, 0.028, plum, [-66.0, -40.0, 40.0, 66.0])
			for s: float in [-1.0, 1.0]:
				_kranok(b, Vector3(s * 0.03, 0.09, 0.122), Basis(Vector3.RIGHT, 0.05), 0.085, s * 1.35, metal, s)
			C.brooch(b, Vector3(0, 0.09, 0.118), I, 0.038, metal, q.gem, 10, coat)


# --- Head --------------------------------------------------------------------------------

const BROW := Vector3(0, 0.2, 0.004)
## Where the hats sit, tipped over the right ear.
const SEAT := Vector3(-0.022, 0.262, -0.03)


static func _tip(roll := 0.2, back := -0.24) -> Basis:
	return Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, back)


## A plume from [param root] towards [param way], [param long] long, rising first and
## drooping at its tip; its broad side looks along [param flat].
static func _plume(b: Dictionary, root: Vector3, way: Vector3, long: float, wide: float, tones: Array, flat: Vector3, shaft: Variant = null, rise := 0.55) -> void:
	var side := way.normalized()
	var path := Tailor.curve([root, root + side * long * 0.2 + Vector3(0, long * rise * 0.62, 0), root + side * long * 0.52 + Vector3(0, long * rise, 0), root + side * long * 0.84 + Vector3(0, long * rise * 0.82, 0), root + side * long * 1.0 + Vector3(0, long * rise * 0.36, 0)], 3)
	Couture.plume(b, path, wide, tones, flat, shaft)


## A circlet on the brow, stones in it. A tall one grows upwards: the brows stay clear.
static func _band(b: Dictionary, q: Dictionary, tall: float, inlay: Variant, stones: Array, size := 0.02) -> void:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := BROW + Vector3(0, maxf(0.0, tall - 0.011), 0)
	C.circlet(b, at, tilt, Vector2(0.19, 0.18), tall, q.metal, inlay, 24)
	if not stones.is_empty():
		C.studs(b, at, tilt, Vector2(0.196, 0.186), stones, Vector3(size, size * 1.2, size * 0.5), q.gem, q.metal)


## A leaf standing on the circlet at [param deg].
static func _stand(b: Dictionary, deg: float, h: float, w: float, shape: String, ramp: Array, metal: Variant, o := {}, tip := 0.0) -> void:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var a := deg_to_rad(deg)
	var set := {"both": true, "edge": 0.009, "bulge": 0.14, "rows": 5}
	set.merge(o, true)
	C.petal(b, BROW + tilt * Vector3(sin(a) * 0.196, 0.012, cos(a) * 0.186), tilt * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(tip)), h, w, shape, ramp, metal, set)


static func _on(deg: float, y: float, out := 0.212) -> Vector3:
	var a := deg_to_rad(deg)
	return BROW + Basis(Vector3.RIGHT, deg_to_rad(-8.0)) * Vector3(sin(a) * out, 0.012 + y, cos(a) * (out - 0.01))


static func _face(deg: float) -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(-8.0)) * Basis(Vector3.UP, deg_to_rad(deg))


static func _head(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	if t < 2:
		_minstrel(b, q)
	elif t < 4:
		_beret(b, q)
	elif t < 7:
		_tricorne(b, q)
	elif t < 10:
		_shako(b, q)
	else:
		match t:
			10: _cavalier(b, q)
			11: _bicorne(b, q)
			12: _lyre_crown(b, q)
			13: _top_hat(b, q)
			14: _laurel(b, q)
			15: _curtain(b, q)
			16: _organ(b, q)
			17: _keys(b, q)
			_: _chada(b, q)


## The road: a pointed cap turned up behind, one long feather.
static func _minstrel(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var lean := _tip(0.16, -0.2)
	C.robe(b, SEAT, lean, [Vector4(0.13, 0.004, 0.006, -0.02), Vector4(0.122, 0.05, 0.1, -0.012), Vector4(0.07, 0.142, 0.158, -0.004), Vector4(0.0, 0.178, 0.18, 0)], [coat.lightened(0.08), coat, coat.darkened(0.1)], {"n": 20, "steps": 4})
	C.brim(b, SEAT, lean, Vector2(0.176, 0.178), func(a: float) -> float: return 0.026 + 0.13 * pow(maxf(cos(a), 0.0), 4.0), func(a: float) -> float: return 0.07 * (0.5 - 0.5 * cos(a)) + 0.012, coat, q.second, coat.darkened(0.3), 24, 0.008, 1.2)
	C.robe(b, SEAT, lean, [Vector4(0.03, 0.172, 0.174, 0), Vector4(0.004, 0.182, 0.184, 0)], [q.second, q.second], {"n": 20, "steps": 1})
	var root := SEAT + lean * Vector3(0.15, 0.03, 0.09)
	_plume(b, root, Vector3(0.5, 0.0, -1.0), 0.24 + 0.03 * int(q.t), 0.07, q.plume, Vector3(0.7, 0.3, 0.6), (q.plume[1] as Color).darkened(0.3), 0.7)
	C.brooch(b, root + Vector3(0.012, -0.004, 0.012), Basis(Vector3.UP, 0.9), 0.022, q.metal, q.gem, 6)


## The inn: a full soft crown pulled down over one ear, a ribbon and two feathers.
static func _beret(b: Dictionary, q: Dictionary) -> void:
	var coat: Color = q.coat
	var lean := _tip(0.16, -0.22)
	var slump := _tip(0.36, -0.3)
	C.robe(b, SEAT + Vector3(-0.016, 0, -0.012), slump, [Vector4(0.12, 0.004, 0.004, 0), Vector4(0.112, 0.1, 0.1, 0), Vector4(0.08, 0.19, 0.19, 0), Vector4(0.042, 0.226, 0.224, 0), Vector4(0.01, 0.182, 0.182, 0)], [coat.lightened(0.08), coat, coat, coat.darkened(0.2)], {"n": 36, "steps": 5, "folds": 9, "deep": 0.03, "gather": 0.6})
	C.circlet(b, SEAT, lean, Vector2(0.176, 0.176), 0.026, q.metal, q.second, 22)
	C.ball(b, SEAT + slump * Vector3(-0.016, 0.126, -0.012), 0.018, q.metal, 7)
	var root := SEAT + lean * Vector3(0.148, 0.03, 0.104)
	for k in 2:
		_plume(b, root, Vector3(0.4 + 0.5 * k, 0, -1.0), 0.28 - 0.05 * k, 0.09, [q.plume[k], q.plume[1 - k]], Vector3(0.7, 0.35, 0.6), q.metal, 0.62 - 0.14 * k)
	C.brooch(b, root + Vector3(0.012, 0, 0.012), Basis(Vector3.UP, 0.9), 0.027, q.metal, q.gem, 8)


## The court: a tricorne laced in gold, a cockade and a plume lying along its edge.
static func _tricorne(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var coat: Color = q.coat
	var lean := _tip(0.12, -0.2)
	C.robe(b, SEAT, lean, [Vector4(0.12, 0.004, 0.004, 0), Vector4(0.108, 0.09, 0.09, 0), Vector4(0.06, 0.156, 0.156, 0), Vector4(0.0, 0.178, 0.178, 0)], [coat.lightened(0.06), coat, coat.darkened(0.12)], {"n": 20, "steps": 4})
	C.brim(b, SEAT, lean, Vector2(0.176, 0.176), func(a: float) -> float: return 0.05 + 0.105 * pow(0.5 + 0.5 * cos(3.0 * a), 1.5), func(a: float) -> float: return 0.012 + (0.112 + 0.004 * (t - 4)) * pow(0.5 - 0.5 * cos(3.0 * a), 0.8), coat, q.rich, q.metal, 36, 0.013, 1.3)
	var root := SEAT + lean * Vector3(0.15, 0.04, 0.116)
	for k in 2:
		_plume(b, root, Vector3(0.62 + 0.4 * k, 0, -1.0), 0.32 - 0.06 * k, 0.105, [q.plume[k], q.plume[1 - k]], Vector3(0.7, 0.45, 0.6), q.metal, 0.5 - 0.16 * k)
	C.brooch(b, root + Vector3(0.014, 0.0, 0.016), Basis(Vector3.UP, 0.85) * Basis(Vector3.RIGHT, -0.15), 0.034, q.metal, q.gem, 10, q.second)


## The captain of the band: a tall shako with cords, a lyre and a fountain of plumes.
static func _shako(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var coat: Color = q.coat
	var rich: Color = q.rich
	var metal: Color = q.metal
	var lean := _tip(0.06, -0.14)
	var at := SEAT + Vector3(0.016, -0.004, 0.004)
	var tall := 0.145 + 0.01 * (t - 7)
	C.robe(b, at, lean, [Vector4(tall + 0.004, 0.004, 0.004, 0), Vector4(tall + 0.002, 0.1, 0.1, 0), Vector4(tall, 0.186, 0.182, 0)], [coat, coat], {"n": 22, "steps": 2})
	C.robe(b, at, lean, [Vector4(tall, 0.188, 0.184, 0), Vector4(tall * 0.5, 0.17, 0.168, 0), Vector4(0.0, 0.176, 0.176, 0)], [rich, rich, coat], {"n": 24, "steps": 3})
	C.circlet(b, at + lean * Vector3(0, tall - 0.004, 0), lean, Vector2(0.184, 0.18), 0.018, metal, q.second, 18)
	C.circlet(b, at + lean * Vector3(0, 0.012, 0), lean, Vector2(0.174, 0.174), 0.018, metal, q.second, 18)
	# The peak over the brow.
	C.brim(b, at, lean, Vector2(0.174, 0.174), func(a: float) -> float: return 0.002 + 0.066 * pow(maxf(cos(a), 0.0), 0.7), func(a: float) -> float: return -0.012 * maxf(cos(a), 0.0), coat.darkened(0.45), coat.darkened(0.5), metal, 24, 0.008, 1.0)
	# Cords looped across the front.
	for k in 2:
		var line := []
		for j in 7:
			var a := deg_to_rad(-78.0 + 26.0 * j)
			line.append(at + lean * Vector3(sin(a) * 0.19, tall * 0.82 - (0.056 + 0.026 * k) * cos(a * 1.15), cos(a) * 0.188))
		C.strip(b, line, [lean * Vector3(-1, 0, 0.2), lean * Vector3(0, 0, 1), lean * Vector3(1, 0, 0.2)], 0.013, [metal, q.pale], {"bulge": 0.5})
	C.lyre(b, at + lean * Vector3(0, tall * 0.62, 0.196), lean, 0.11, q.pale, q.gem, q.pale, 2, 0.07)
	for k in 3:
		_plume(b, at + lean * Vector3(0.0, tall + 0.004, 0.12), Vector3([0.0, 0.8, -0.8][k], 0, -0.7), 0.26 + 0.016 * (t - 7), 0.12, [q.plume[0 if k == 0 else 1], q.plume[1 if k == 0 else 0]], Vector3([0.0, 0.3, -0.3][k], 0.5, 1.0), metal, 0.9 if k == 0 else 0.72)
	C.brooch(b, at + lean * Vector3(0, tall + 0.008, 0.176), lean * Basis(Vector3.RIGHT, -0.4), 0.026, metal, q.gem, 8)
	for s: float in [-1.0, 1.0]:
		C.tassel(b, at + lean * Vector3(s * 0.188, tall * 0.76, 0.03), I, 0.09, metal, q.pale)


## ★50: a cavalier's wide brim swept up over roses, three great plumes.
static func _cavalier(b: Dictionary, q: Dictionary) -> void:
	var lean := _tip(0.2, -0.24)
	var coat: Color = q.coat
	C.robe(b, SEAT, lean, [Vector4(0.112, 0.004, 0.004, 0), Vector4(0.118, 0.07, 0.066, 0), Vector4(0.1, 0.132, 0.128, 0), Vector4(0.05, 0.16, 0.158, 0), Vector4(0.0, 0.178, 0.178, 0)], [q.rich, q.rich, coat.darkened(0.12)], {"n": 22, "steps": 5})
	C.circlet(b, SEAT + lean * Vector3(0, 0.028, 0), lean, Vector2(0.168, 0.166), 0.022, q.metal, q.second, 24)
	C.brim(b, SEAT, lean, Vector2(0.176, 0.176), func(a: float) -> float: return 0.15 - 0.05 * pow(maxf(cos(a), 0.0), 2.0) - 0.055 * pow(maxf(sin(a - 0.2), 0.0), 2.0), func(a: float) -> float: return 0.024 + 0.15 * pow(maxf(sin(a - 0.2), 0.0), 2.0) + 0.02 * pow(maxf(cos(a), 0.0), 2.0), coat, q.second, q.metal, 36, 0.014, 1.7)
	var root := SEAT + lean * Vector3(0.13, 0.05, 0.13)
	for k in 3:
		_plume(b, root, Vector3([0.5, 1.0, -0.1][k], 0, -1.0), [0.42, 0.36, 0.36][k], 0.15, [q.plume[[0, 1, 1][k]], q.plume[[1, 0, 0][k]]], Vector3(0.6, 0.5, 0.7), q.metal, [0.56, 0.34, 0.62][k])
	_rose(b, root + Vector3(0.022, -0.004, 0.024), Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, -0.1), 0.052, q)
	_rose(b, root + Vector3(-0.04, -0.012, 0.034), Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, -0.1), 0.036, q)
	for s: float in [-1.0, 1.0]:
		C.petal(b, root + Vector3(0.03 + s * 0.02, 0.0, 0.016), Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, -s * 1.3 - 0.2), 0.075, 0.036, "leaf", [q.metal, q.pale], null, {"rows": 3})


## ★100: the bicorne of the winter ball, laced in silver, white plumes along its crest.
static func _bicorne(b: Dictionary, q: Dictionary) -> void:
	var lean := _tip(0.0, -0.16)
	var at := SEAT + Vector3(0.022, -0.012, 0.006)
	C.robe(b, at, lean, [Vector4(0.12, 0.004, 0.004, 0), Vector4(0.106, 0.09, 0.08, 0), Vector4(0.05, 0.16, 0.15, 0), Vector4(0.0, 0.178, 0.176, 0)], [q.coat, q.coat], {"n": 18, "steps": 3})
	C.brim(b, at, lean, Vector2(0.176, 0.174), func(a: float) -> float: return 0.014 + 0.17 * pow(absf(sin(a)), 2.4), func(a: float) -> float: return 0.05 + 0.15 * pow(absf(cos(a)), 1.3), q.coat, q.rich, q.metal, 40, 0.016, 1.2)
	# A star at the front, plumes folded along the crest.
	var face := lean * Basis(Vector3.RIGHT, -0.06)
	C.plaque(b, at + lean * Vector3(0, 0.104, 0.196), face, C.star_line(0.062, 8, 0.6), q.pale, q.coat, 0.008)
	C.gem(b, at + lean * Vector3(0, 0.104, 0.206), face, Vector3(0.044, 0.044, 0.02), q.gem, q.metal)
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([at + lean * Vector3(s * 0.05, 0.1, 0.198), at + lean * Vector3(s * 0.12, 0.074, 0.176), at + lean * Vector3(s * 0.2, 0.07, 0.11), at + lean * Vector3(s * 0.262, 0.074, 0.03)], 2), [Vector3(s * 0.1, 0.1, 1), Vector3(s * 0.8, 0.1, 0.8)], 0.02, [q.pale, q.pale], {"bulge": 0.4})
		for k in 2:
			_plume(b, at + lean * Vector3(s * 0.02, 0.15, 0.03 - 0.05 * k), Vector3(s, 0, -0.16 - 0.3 * k), 0.3 - 0.03 * k, 0.13, [q.plume[k], q.plume[1 - k]], Vector3(0, 0.55, 1.0), q.metal, 0.44 + 0.22 * k)
		C.tassel(b, at + lean * Vector3(s * 0.33, 0.056, 0.0), I, 0.1, q.metal, q.pale)


## ★150: a great golden lyre standing on the crown between plumes of flame.
static func _lyre_crown(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.022, q.rich, [-66.0, -44.0, 44.0, 66.0])
	for k in 5:
		var deg := (k - 2) * 30.0
		_stand(b, deg, 0.084 if k == 2 else 0.066, 0.08, "lotus", [q.rich, q.coat], q.metal, {"back": q.metal, "bulge": 0.2})
	C.gem(b, _on(0, 0.036), _face(0), Vector3(0.03, 0.04, 0.016), q.gem2, q.pale, "drop")
	for s: float in [-1.0, 1.0]:
		for k in 3:
			_plume(b, Vector3(s * (0.06 + 0.045 * k), 0.29 - 0.04 * k, -0.07), Vector3(s, 0, -0.22), 0.21 + 0.045 * k, 0.14, [q.plume[1 if k % 2 == 0 else 0], q.plume[0 if k % 2 == 0 else 1]], Vector3(s * 0.15, 0.4, 1.0), q.metal, 1.3 - 0.46 * k)
	C.lyre(b, Vector3(0, 0.44, -0.04), Basis(Vector3.RIGHT, -0.12), 0.29, q.metal, q.gem, q.light, 5, 0.052)


## ★200: the phantom's opera hat, a jewelled band, a clef and dark plumes.
static func _top_hat(b: Dictionary, q: Dictionary) -> void:
	var lean := _tip(0.17, -0.18)
	var coat: Color = q.coat
	C.robe(b, SEAT, lean, [Vector4(0.212, 0.004, 0.004, 0), Vector4(0.212, 0.12, 0.118, 0), Vector4(0.208, 0.172, 0.17, 0)], [q.rich, q.rich], {"n": 22, "steps": 2})
	C.robe(b, SEAT, lean, [Vector4(0.21, 0.174, 0.172, 0), Vector4(0.15, 0.154, 0.152, 0), Vector4(0.07, 0.152, 0.15, 0), Vector4(0.0, 0.176, 0.176, 0)], [coat.lightened(0.04), q.rich, q.rich, coat.darkened(0.2)], {"n": 26, "steps": 4})
	C.circlet(b, SEAT + lean * Vector3(0, 0.208, 0), lean, Vector2(0.17, 0.168), 0.009, q.metal, null, 26)
	C.circlet(b, SEAT + lean * Vector3(0, 0.046, 0), lean, Vector2(0.157, 0.155), 0.03, q.metal, q.second, 26)
	C.brim(b, SEAT, lean, Vector2(0.176, 0.176), func(a: float) -> float: return 0.09 - 0.02 * absf(cos(a)), func(a: float) -> float: return 0.012 + 0.062 * pow(absf(sin(a)), 3.0), coat, q.second, q.metal, 36, 0.013, 1.8)
	# The clef on the front, the buckle, the plumes behind the band.
	C.clef(b, SEAT + lean * Vector3(0.024, 0.128, 0.166), lean * Basis(Vector3.UP, 0.15), 0.062, q.pale, q.gem)
	C.tablet(b, SEAT + lean * Vector3(-0.07, 0.046, 0.148), lean * Basis(Vector3.UP, -0.46), 0.058, 0.066, 0.012, [[0.0, 0.0, (q.metal as Color).darkened(0.1)], [0.006, 0.009, (q.pale as Color)], [0.012, 0.004, q.gem], [0.02, 0.012, (q.gem as Color).lightened(0.15)]])
	var root := SEAT + lean * Vector3(0.146, 0.05, 0.05)
	for k in 3:
		_plume(b, root, Vector3([0.55, 1.0, 0.1][k], 0, -1.0), [0.44, 0.36, 0.4][k], 0.15, [q.plume[[1, 0, 1][k]], q.plume[[0, 1, 0][k]]], Vector3(0.6, 0.5, 0.7), q.metal, [0.5, 0.3, 0.72][k])
	C.brooch(b, root + Vector3(0.016, 0.0, 0.016), Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, -0.1), 0.04, q.metal, q.gem, 10, q.second)


## เทพ: Apollo's laurel, a ring of music standing behind it.
static func _laurel(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.011, null, [])
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	for s: float in [-1.0, 1.0]:
		for k in 6:
			var deg := s * (20.0 + 25.0 * k)
			var a := deg_to_rad(deg)
			var root := BROW + tilt * Vector3(sin(a) * 0.196, 0.004, cos(a) * 0.186)
			for r in 2:
				C.petal(b, root, tilt * Basis(Vector3.UP, a) * Basis(Vector3.BACK, s * (0.62 - 1.5 * r)) * Basis(Vector3.RIGHT, 0.32), 0.104 - 0.004 * k - 0.026 * r, 0.05, "leaf", [q.metal, q.pale], null, {"both": true, "back": q.metal, "rows": 3, "bulge": 0.25})
	_stand(b, 0, 0.115, 0.075, "lancet", [q.second, F.satin(Color("f0fdff"))], q.metal, {"back": q.metal})
	C.gem(b, _on(0, 0.036), _face(0), Vector3(0.036, 0.05, 0.018), q.gem, q.metal, "drop")
	var c := Vector3(0, 0.32, -0.18)
	C.hoop(b, c, I, 0.206, 0.013, q.metal, 0.0, 360.0, 26)
	C.hoop(b, c, I, 0.24, 0.009, q.pale, 0.0, 360.0, 26)
	for k in 5:
		var a := deg_to_rad(-88.0 + 44.0 * k)
		C.note(b, c + Vector3(sin(a) * 0.262, cos(a) * 0.262, 0), Basis(Vector3.BACK, -a), 0.14, q.metal, k == 2)


## ★250: the northern lights rising like the stage's curtain behind a star.
static func _curtain(b: Dictionary, q: Dictionary) -> void:
	var lights: Array = q.aurora
	_band(b, q, 0.018, q.lining, [-60.0, -40.0, 40.0, 60.0])
	var c := Vector3(0, 0.15, -0.12)
	for row in 2:
		var n := 9 if row == 0 else 6
		for k in n:
			var u := (k - (n - 1) * 0.5) / (n * 0.5)
			var deg := u * (104.0 if row == 0 else 80.0)
			var turned := Basis(Vector3.RIGHT, -0.1 + 0.06 * row) * Basis(Vector3.BACK, -deg_to_rad(deg))
			var h: float = (0.33 if row == 0 else 0.215) * (1.0 - 0.36 * u * u)
			var tones := [lights[0], lights[1], lights[2], lights[3]] if (k + row) % 2 == 0 else [lights[1], lights[2], lights[3], F.satin(Color("d8fff0"))]
			C.petal(b, c + turned * Vector3(0, 0.15, 0.03 * row), turned, h, 0.13 if row == 0 else 0.115, "lancet", tones, q.metal, {"both": true, "back": tones, "edge": 0.009, "bulge": 0.24, "rows": 5})
			if row == 0 and k % 2 == 0:
				C.gem(b, c + turned * Vector3(0, 0.15 + h * 1.0, 0.01), turned, Vector3(0.03, 0.044, 0.018), q.gem, q.pale, "diamond")
	for k in 5:
		if k != 2:
			_stand(b, (k - 2) * 27.0, 0.078, 0.066, "leaf", [q.metal, q.pale], null, {"back": q.metal})
	_star(b, _on(0, 0.06, 0.218), _face(0), 0.09, q)


## ★350: blades of crystal blown back from the temples like a wing of organ pipes, cloud at
## their foot, ribbons of wind.
static func _organ(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.018, q.coat, [])
	var tones := [q.gem, F.gem(Color("9a8aff")), F.gem(Color("ffffff")), F.gem(Color("ff9ae0")), F.gem(Color("7ab8ff"))]
	for s: float in [-1.0, 1.0]:
		for k in 5:
			# From the brow back over the ear, the third the longest.
			var h: float = [0.2, 0.29, 0.36, 0.3, 0.22][k]
			var lean := Basis(Vector3.BACK, -s * (0.12 + 0.26 * k)) * Basis(Vector3.RIGHT, -0.3 - 0.06 * k)
			var root := Vector3(s * (0.15 + 0.018 * k), 0.236 - 0.014 * k, 0.07 - 0.042 * k)
			_crystal(b, root, lean, h, 0.031, tones[k], q.metal)
	for k in 4:
		var deg: float = [-40.0, -21.0, 21.0, 40.0][k]
		var a := deg_to_rad(deg)
		_crystal(b, BROW + Vector3(sin(a) * 0.196, 0.019, cos(a) * 0.19 - 0.002), _face(deg), 0.09 if absf(deg) < 30.0 else 0.12, 0.02, tones[k], q.metal)
	C.gem(b, _on(0, 0.058, 0.226), _face(0), Vector3(0.056, 0.084, 0.026), q.gem, q.metal, "diamond")
	for s: float in [-1.0, 1.0]:
		for d in [[0.2, 0.196, -0.03, 0.05], [0.186, 0.19, 0.05, 0.04], [0.176, 0.2, -0.1, 0.052], [0.218, 0.17, 0.014, 0.034]]:
			C.ball(b, Vector3(s * d[0], d[1], d[2]), d[3], q.pearl, 9)
		C.scroll(b, Vector3(s * 0.234, 0.196, 0.0), Basis(Vector3.UP, s * 1.1), [Vector2(-0.05, -0.03), Vector2(-0.02, 0.036), Vector2(0.03, 0.034), Vector2(0.036, -0.008), Vector2(0.006, -0.018), Vector2(0.0, 0.006)], 0.0075, q.metal, true, 2, 4)
		for k in 2:
			C.strip(b, Tailor.curve([Vector3(s * 0.15, 0.2 - 0.03 * k, -0.12), Vector3(s * 0.24, 0.235 - 0.07 * k, -0.18), Vector3(s * 0.33, 0.2 - 0.12 * k, -0.21), Vector3(s * 0.41, 0.17 - 0.18 * k, -0.23), Vector3(s * 0.49, 0.215 - 0.2 * k, -0.25)], 3), Vector3(0, 0.5, 1), func(u: float) -> float: return lerpf(0.03, 0.085, sin(PI * minf(u, 0.7) / 0.7 * 0.5)), [F.satin(Color("f6f8ff")), q.second] if k == 0 else [q.second, q.coat], {"trim": q.metal, "edge": 0.005, "end": "swallow", "tip": 0.05, "bulge": 0.2})


## A cut crystal standing on [param at] in a gold collar.
static func _crystal(b: Dictionary, at: Vector3, basis: Basis, h: float, r: float, tone: Color, metal: Color) -> void:
	C.turn(b, at, basis, [Vector2(0.0, h), Vector2(r * 0.86, h * 0.78), Vector2(r, h * 0.5), Vector2(r * 0.6, 0.02), Vector2(r * 1.0, 0.018), Vector2(r * 0.94, 0.0)], [tone.lightened(0.3), tone.lightened(0.1), tone, tone.darkened(0.08), metal, metal], 6)


## ★500: a halo of ivory keys, swans' plumes and pearls.
static func _keys(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, 0.02, q.lining, [-66.0, -44.0, 44.0, 66.0])
	for k in 5:
		var deg := (k - 2) * 27.0
		_stand(b, deg, [0.07, 0.095, 0.14, 0.095, 0.07][k], 0.082, "lotus", [q.pearl, q.pearl], q.metal, {"back": q.metal, "bulge": 0.2})
		C.gem(b, _on(deg, [0.03, 0.04, 0.056, 0.04, 0.03][k]), _face(deg), Vector3(0.024, 0.034, 0.013) * (1.4 if k == 2 else 1.0), q.gem if k == 2 else q.gem2, q.metal, "drop")
	for s: float in [-1.0, 1.0]:
		for k in 2:
			_plume(b, Vector3(s * 0.172, 0.21 - 0.03 * k, -0.02), Vector3(s, 0, -0.7), 0.3 - 0.04 * k, 0.14, [q.plume[k], q.plume[1 - k]], Vector3(s * 0.4, 0.3, 1.0), q.metal, 0.72 - 0.42 * k)
		C.brooch(b, Vector3(s * 0.198, 0.206, 0.02), Basis(Vector3.UP, s * 1.15), 0.034, q.metal, q.gem, 8, q.pearl)
		C.gem(b, Vector3(s * 0.21, 0.15, 0.03), Basis(Vector3.UP, s * 0.9), Vector3(0.024, 0.04, 0.012), q.gem2, q.metal, "drop")
	var c := Vector3(0, 0.32, -0.18)
	C.keys(b, c, I, 0.212, 0.29, -122.0, 122.0, 15, Color("fff8ec"), q.lining, q.metal, 1)
	for k in 7:
		var a := deg_to_rad(-105.0 + 35.0 * k)
		C.beam(b, c, I, a, 0.292, 0.12 if k != 3 else 0.17, 0.056, q.metal, q.pale)


## จตุรเทพ: the Gandharva's spired crown, gold flames at the ears, a pointed aureole.
static func _chada(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var pale: Color = q.pale
	var plum := F.satin(q.lining)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	_band(b, q, 0.024, plum, [-72.0, -48.0, -24.0, 24.0, 48.0, 72.0])
	for k in 7:
		var deg := (k - 3) * 24.0
		var h := 0.13 - 0.016 * absf(k - 3.0)
		_stand(b, deg, h, 0.092, "leaf", [q.coat, F.satin(Color("ffd0ea"))] if k % 2 == 1 else [plum, F.satin(Color("a0206a"))], metal, {"back": metal, "edge": 0.01, "bulge": 0.2})
	C.gem(b, _on(0, 0.05), _face(0), Vector3(0.036, 0.052, 0.018), q.gem, pale, "drop")
	# The spire: bell upon bell, ringed with lotus.
	C.turn(b, Vector3(0, 0.29, -0.02), tilt, [Vector2(0.0, 0.225), Vector2(0.008, 0.18), Vector2(0.017, 0.146), Vector2(0.031, 0.124), Vector2(0.021, 0.116), Vector2(0.044, 0.095), Vector2(0.058, 0.083), Vector2(0.042, 0.075), Vector2(0.071, 0.052), Vector2(0.093, 0.037), Vector2(0.077, 0.03), Vector2(0.107, 0.006), Vector2(0.13, -0.02)], [pale, metal, metal, metal, q.coat, metal, metal, plum, metal, metal, plum, metal, metal], 14)
	C.ring(b, Vector3(0, 0.29, -0.02), tilt, 0.032, Vector2(0.09, 0.09), 9, 0.056, 0.066, "lotus", [q.coat, F.pearl(Color("fff0f8"))], metal, 12.0, -180.0, 180.0, {"edge": 0.006, "rows": 3, "bulge": 0.2})
	C.ring(b, Vector3(0, 0.29, -0.02), tilt, 0.078, Vector2(0.056, 0.056), 7, 0.042, 0.054, "lotus", [plum, F.satin(Color("a0206a"))], metal, 12.0, -180.0, 180.0, {"edge": 0.005, "rows": 3, "bulge": 0.2})
	C.gem(b, Vector3(0, 0.398, 0.02), tilt, Vector3(0.028, 0.036, 0.014), q.gem, pale)
	for s: float in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.202, 0.13, 0.05), Basis(Vector3.UP, s * 0.75), 0.25, s * 0.16, metal, s, q.coat)
		C.petal(b, Vector3(s * 0.208, 0.15, 0.052), C.down(Basis(Vector3.UP, s * 0.75)), 0.09, 0.03, "leaf", [q.gem, F.gem(Color("ffffff"))], metal, {"edge": 0.006, "rows": 4})
		_plume(b, Vector3(s * 0.17, 0.2, -0.06), Vector3(s, 0, -0.5), 0.3, 0.13, [q.plume[1], q.plume[0]], Vector3(s * 0.3, 0.3, 1.0), metal, 0.7)
	# The aureole: a pointed arch of gold and rose with flames along it.
	var c := Vector3(0, 0.275, -0.18)
	var arch := []
	for q2 in [Vector2(-0.15, -0.135), Vector2(-0.225, -0.06), Vector2(-0.245, 0.045), Vector2(-0.19, 0.145), Vector2(-0.085, 0.205), Vector2(0, 0.27)]:
		arch.append(c + Vector3(q2.x, q2.y, 0))
	for k in range(arch.size() - 2, -1, -1):
		arch.append(Vector3(-arch[k].x, arch[k].y, arch[k].z))
	for face: float in [1.0, -1.0]:
		C.strip(b, Tailor.curve(arch.slice(0, 6), 2), Vector3(0, 0, face), 0.05, [plum, q.coat, plum], {"trim": metal, "edge": 0.011, "bulge": 0.16})
		C.strip(b, Tailor.curve(arch.slice(5), 2), Vector3(0, 0, face), 0.05, [plum, q.coat, plum], {"trim": metal, "edge": 0.011, "bulge": 0.16})
	for s: float in [-1.0, 1.0]:
		for k in 5:
			var p: Vector3 = arch[k]
			var angle: float = [2.1, 1.65, 1.2, 0.75, 0.4][k]
			var h: float = [0.09, 0.125, 0.145, 0.135, 0.11][k]
			C.petal(b, Vector3(absf(p.x) * s, p.y, p.z), Basis(Vector3.BACK, -s * angle), h, h * 0.52, "leaf", [q.coat if k % 2 == 1 else plum, F.satin(Color("ffd0ea")) if k % 2 == 1 else F.satin(Color("a0206a"))], metal, {"both": true, "back": metal, "sway": -s * h * 0.34, "edge": 0.009, "rows": 4, "bulge": 0.16})
	C.beam(b, c + Vector3(0, 0.26, 0), I, 0.0, 0.0, 0.11, 0.064, metal, pale)


# --- Boots, ring, amulet ------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var coat: Color = q.coat
	var second: Color = q.second
	var metal: Color = q.metal
	# Under the long skirts the cuffs sit low and close: a raised knee keeps them inside.
	var drop := 0.0 if t < 7 else -0.034
	var fall := Vector3(0, drop, 0)
	var mid := Vector3(0, drop, -0.008)
	var wide := 0.063 + 0.0006 * t if t < 7 else 0.0605
	var leg: Color = coat.darkened(0.25) if t < 4 else {9: second, 17: second, 18: F.satin(q.lining), 11: q.rose, 12: second, 13: coat.darkened(0.2), 15: F.satin(q.lining)}.get(t, coat)
	C.robe(b, mid, I, [Vector4(-drop * 0.4, 0.056, 0.062, 0), Vector4(-0.035 - drop, 0.058, 0.064, 0), Vector4(-0.076 - drop, 0.052, 0.058, 0)], [leg.darkened(0.08), leg, leg.darkened(0.12)], {"n": 12, "steps": 2})
	if t < 4:
		# Soft boots with their tops folded down in points.
		C.robe(b, mid, I, [Vector4(0.004, 0.006, 0.006, 0), Vector4(0.038, wide - 0.004, wide + 0.002, 0), Vector4(0.028, wide + 0.006, wide + 0.012, 0), Vector4(-0.01, wide + 0.008, wide + 0.014, 0)], [second.darkened(0.3), second, second, second.darkened(0.08)], {"n": 20, "steps": 3, "cut": "points", "teeth": 5.0, "drop": 0.02, "trim": metal if t >= 2 else second.darkened(0.25), "band": 0.007})
		return
	# The bucket top over its frill.
	C.frill(b, mid + Vector3(0, 0.03, 0), I, Vector2(0.05, 0.055), 0.028 if t < 7 else 0.018, 0.026 if t < 7 else 0.018, 7, q.cream if t != 13 else second, metal if t in [10, 12, 17] else null, -180.0, 180.0, {"n": 21, "back": false})
	var cuff: Color = second if t < 10 else {10: q.rich, 11: q.fur, 12: q.rose, 13: q.rich, 14: second, 15: (q.aurora as Array)[1], 16: F.satin(Color("f6f8ff")), 17: q.rich, 18: q.rose}[t]
	C.robe(b, mid, I, [Vector4(-0.026, wide - 0.004, wide + 0.002, 0), Vector4(0.0, wide + 0.002, wide + 0.007, 0), Vector4(0.024, wide + (0.01 if t < 7 else 0.004), wide + (0.015 if t < 7 else 0.009), 0)], [cuff, cuff], {"n": 16, "steps": 2, "trim": metal, "band": 0.009, "lining": coat.darkened(0.3)})
	# (closed inside: the bent knee leaves the cuff open to the eye)
	C.robe(b, mid, I, [Vector4(-0.01, 0.006, 0.006, 0), Vector4(0.022, wide + (0.008 if t < 7 else 0.002), wide + (0.013 if t < 7 else 0.007), 0)], [coat.darkened(0.45), coat.darkened(0.35)], {"n": 12, "steps": 1})
	C.circlet(b, mid + Vector3(0, -0.03, 0), I, Vector2(wide - 0.003, wide + 0.003), 0.007, metal, null, 14)
	if t < 7:
		C.gem(b, Vector3(0, -0.002, wide + 0.008), I, Vector3(0.022, 0.022, 0.012), q.gem, metal, "square")
		return
	var plate: Color = {11: q.metal, 12: q.rich, 13: q.metal, 14: q.rich, 16: q.pearl, 17: q.pearl, 18: q.metal}.get(t, q.rich)
	var trim: Color = q.pale if t in [11, 13, 18] else metal
	C.petal(b, mid + Vector3(0, 0.034, wide + 0.006), C.down(Basis(Vector3.RIGHT, 0.06)), 0.096, 0.078, "shield", [plate, plate], trim, {"edge": 0.008, "bulge": 0.3})
	C.gem(b, mid + Vector3(0, 0.006, wide + 0.024), I, Vector3(0.022, 0.028, 0.012), q.gem, metal, "oval", 6)
	if t < 10:
		return
	match t:
		10:
			for s: float in [-1.0, 1.0]:
				C.petal(b, fall + Vector3(s * 0.012, -0.03, wide + 0.012), Basis(Vector3.BACK, -s * 1.35), 0.05, 0.036, "round", [second, second], metal, {"rows": 3, "edge": 0.005})
		11, 13:
			for s: float in [-1.0, 1.0]:
				C.petal(b, fall + Vector3(s * 0.052, 0.012, 0.028), Basis(Vector3.UP, s * 1.1) * Basis(Vector3.RIGHT, -0.25), 0.08, 0.05, "spear", [q.rich, q.rich], trim, {"edge": 0.006, "rows": 4})
		12:
			C.tassel(b, fall + Vector3(0, -0.012, wide + 0.02), I, 0.05, metal, q.pale)
		14:
			for s: float in [-1.0, 1.0]:
				for k in 2:
					C.petal(b, fall + Vector3(s * 0.054, 0.006, 0.024), Basis(Vector3.UP, s * 0.9) * Basis(Vector3.BACK, -s * (0.35 + 0.6 * k)), 0.075, 0.034, "leaf", [metal, q.pale], null, {"rows": 3, "both": true, "back": metal})
		15, 16:
			for s: float in [-1.0, 1.0]:
				for k in 2:
					C.beam(b, fall + Vector3(s * 0.052, 0.004, 0.016), Basis(Vector3.UP, s * 0.7), s * (0.3 + 0.45 * k), 0.008, 0.058 - 0.01 * k, 0.026, [q.gem, q.gem2][k])
		17:
			for s: float in [-1.0, 1.0]:
				C.wing(b, fall + Vector3(s * 0.056, -0.012, -0.024), Basis(Vector3.UP, 1.05 if s > 0.0 else PI - 1.05), 0.075, 3, [q.pearl, q.pearl], F.pearl(Color("ffd0e2")), 70.0, 10.0, 0.36, false)
		18:
			for s: float in [-1.0, 1.0]:
				_kranok(b, fall + Vector3(s * 0.054, -0.006, 0.012), Basis(Vector3.UP, s * 0.8), 0.07, s * 0.35, metal, s, q.coat)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	C.hoop(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0048, q.metal, 0.0, 360.0, 9)
	var at := Vector3(0, 0, 0.026)
	if t < 4:
		C.gem(b, at, I, Vector3(0.018, 0.018, 0.009), q.gem, q.metal)
		return
	if t >= 10:
		# Two small wings of notes' flags either side of the stone.
		for s: float in [-1.0, 1.0]:
			C.petal(b, at + Vector3(s * 0.01, 0.0, 0), Basis(Vector3.BACK, -s * 1.1), 0.036, 0.018, "leaf", [q.metal, q.pale], null, {"rows": 3, "sway": s * 0.006})
	C.brooch(b, at, I, 0.018 + 0.0004 * t, q.metal, q.gem, 6, q.coat if t >= 7 else null)


## A small gold lyre on its chain.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var z := {10: 0.166, 11: 0.158, 12: 0.164, 13: 0.156, 14: 0.158, 15: 0.164, 16: 0.15, 17: 0.164, 18: 0.168}.get(t, 0.148 if t >= 4 else 0.134) as float
	var y := -0.05 if t >= 4 else -0.03
	StarGearArt._line(b, [Vector3(-0.07, 0.1, 0.064), Vector3(-0.05, 0.034, z - 0.018), Vector3(0, y + 0.024, z - 0.002), Vector3(0.05, 0.034, z - 0.018), Vector3(0.07, 0.1, 0.064)], 0.0036, metal)
	if t < 2:
		C.note(b, Vector3(-0.004, y - 0.024, z), I, 0.042, metal)
		return
	C.lyre(b, Vector3(0, y - 0.004, z), I, 0.054 + 0.0016 * t, metal, q.gem, q.light, 0 if t < 10 else 3, 0.075)
