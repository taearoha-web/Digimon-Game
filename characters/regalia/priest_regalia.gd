extends RefCounted
## The priest's wardrobe: a saint of the cathedral, every tier cut for itself. A novice's
## linen and wooden cross; a deacon's stole; the curate's double cape and sash; the
## chasuble; then the stars: the bishop's cope, the archbishop's shoulders and fanned
## collar, the cardinal's almond chasuble under a crown of stained glass, the patriarch's
## trained robe; the divine saint in veil and pearls; the Holy Dawn rising from hem to
## crown; the sky's clouds and rainbow glass; the seraph in feathers of mother-of-pearl;
## and Brahma on his lotus, four-faced, before the wheel of light.
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const WHITE := Color("f6efdf")
const GOLD := Color("eeb03a")
const I := Basis.IDENTITY


## How far up the ladder: 0-9 plain, 10-13 the stars, 14 divine, 15 set, 16 sky, 17 heaven,
## 18 chatur.
static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


## white (the vestment), accent (its deep colour), rich (the accent with the motif in gold),
## lining (the dark inside), metal, pale (a second, lighter metal), gem, gem2, glass (the
## windows' panes).
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var q := {"t": t, "white": WHITE, "accent": Color("a8242c"), "lining": Color("3a1420"), "metal": GOLD, "pale": Color("fff0c4"), "gem": Color("ffd85a"), "gem2": Color("fff2c0")}
	if t < 10:
		q.white = [Color("dcc9a2"), Color("e4d5b2"), Color("eee4cc"), Color("f3ead6"), WHITE][mini(t, 4)]
		q.accent = [Color("7a4f30"), Color("5f6b3c"), Color("3f6790"), Color("27744f"), Color("a82a28"), Color("5a3a9c"), Color("26357f"), Color("9a3f86"), Color("7c1f24"), Color("1f56b4")][t]
		q.lining = (q.accent as Color).darkened(0.45)
		q.metal = [Color("8f5f34"), Color("b07a3e"), Color("c3cbd6"), Color("d9a24a"), GOLD][mini(t, 4)]
		q.gem = [Color("e8d8b8"), Color("e8d8b8"), Color("5ab0ff"), Color("52d88a"), Color("ffc83a"), Color("c07aff"), Color("5ac8ff"), Color("ff7ad0"), Color("ff6a3a"), Color("5ad8ff")][t]
	else:
		q.accent = [Color("0f7a55"), Color("1f4fb4"), Color("b81e44"), Color("55209a"), Color("1f8478"), Color("e0662c"), Color("3a8fe0"), Color("17966c"), Color("e39a0e")][t - 10]
		q.lining = [Color("06382a"), Color("0c1f56"), Color("4c0a20"), Color("1c0a38"), Color("0c3a3c"), Color("7a1e3a"), Color("234a9c"), Color("0c4a3c"), Color("4a0c2c")][t - 10]
		q.metal = [Color("e8aa38"), Color("bcd2ea"), Color("f0b440"), Color("d9922e"), Color("dcbc6c"), Color("f2ae34"), Color("e6c274"), Color("eccb80"), Color("e29a1c")][t - 10]
		q.pale = [Color("fff0c0"), Color("f0c662"), Color("fff0d0"), Color("f7d58c"), Color("fff6dc"), Color("fff0b4"), Color("f4fbff"), Color("fffaf0"), Color("ffe48a")][t - 10]
		q.gem = [Color("2ee89c"), Color("3aa8ff"), Color("ff4a7a"), Color("c070ff"), Color("4ae8d8"), Color("58c8ff"), Color("6ae0ff"), Color("2ee0a0"), Color("ffd23a")][t - 10]
		q.gem2 = [Color("fff0b0"), Color("a8e4ff"), Color("ffd27a"), Color("ffb84a"), Color("fff4d0"), Color("ff9a4a"), Color("ff9ad0"), Color("fff0b8"), Color("ff5a4a")][t - 10]
		if t == 18:
			q.white = Color("fff6e0")
	if rank == Regalia.DRAGON:
		q.metal = p.metal
		q.accent = p.dark
		q.gem = p.gem
	return _finish(q)


static func _finish(q: Dictionary) -> Dictionary:
	var t: int = q.t
	q["rich"] = q.accent
	q["plain"] = q.white
	for key in ["metal", "pale"]:
		q[key] = F.metal(q[key])
	for key in ["gem", "gem2"]:
		q[key] = F.gem(q[key])
	if t >= 3:
		q.white = F.satin(q.white)
		q.accent = F.satin(q.accent)
		q.rich = F.brocade(q.rich)
	# The one dark note: a wine red beside Brahma's yellow, the accent itself elsewhere.
	q["ivory"] = F.brocade(Color("fff2d2")) if t == 18 else q.white
	q["dark"] = F.satin(Color("7a1236")) if t == 18 else q.accent
	q["deep"] = (q.accent as Color).darkened(0.3)
	q["pearl"] = F.pearl(Color("fbf4ea"))
	var a: Color = F.gem((q.accent as Color).lightened(0.22))
	q["glass"] = [q.gem, q.gem2, a, q.gem2]
	if t == 16:
		q.glass = [Color("ff5a8a"), Color("ffa63a"), Color("ffe24a"), Color("4ae08a"), Color("3ab8ff"), Color("9a6aff")].map(func(c: Color) -> Color: return F.gem(c))
	elif t == 12:
		q.glass = [Color("ff2f5e"), Color("ffae2a"), Color("3a86ff"), Color("ffae2a")].map(func(c: Color) -> Color: return F.gem(c))
	elif t == 15:
		q.glass = [Color("ffb02e"), Color("ff6a3a"), Color("ffd85a"), Color("f03f5a")].map(func(c: Color) -> Color: return F.gem(c))
	elif t == 18:
		q.glass = [Color("ffca2a"), Color("fff0b0"), Color("ff9a2a"), Color("fff0b0")].map(func(c: Color) -> Color: return F.gem(c))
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


## The bodice every vestment lies on.
static func _bodice(b: Dictionary, ramp: Array) -> void:
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.107, 0.099, CZ), Vector4(-0.02, 0.129, 0.12, CZ), Vector4(-0.075, 0.139, 0.125, CZ), Vector4(-0.108, 0.135, 0.12, CZ), Vector4(-0.135, 0.108, 0.1, CZ)], ramp, {"n": 16, "steps": 4})


## The stole's two bands down the breast, [param w] wide.
static func _stole(b: Dictionary, w: float, ramp: Array, metal: Color, gems: Variant = null, x := 0.055) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * x * 0.98, 0.096, 0.05), Vector3(s * x * 1.12, 0.056, 0.094), Vector3(s * x * 1.05, 0.0, 0.113), Vector3(s * x * 0.95, -0.07, 0.11), Vector3(s * x * 0.92, -0.132, 0.12)], 2)
		var o := {"trim": metal, "edge": w * 0.15, "bulge": 0.12}
		if gems != null:
			o["gems"] = gems
		C.strip(b, path, Vector3(s * 0.25, 0.1, 1), w, ramp, o)


## A round shoulder cape between the neck and [param wide], its foot at [param low].
static func _cape(b: Dictionary, wide: float, low: float, ramp: Array, o: Dictionary, high := 0.106) -> void:
	# (yoke: how far it lies over the shoulders before it falls)
	var yoke: float = o.get("yoke", 1.14)
	C.robe(b, Vector3.ZERO, I, [Vector4(high + 0.006, 0.052, 0.054, CZ), Vector4(high - 0.014, 0.09 * yoke, 0.084 * yoke, CZ), Vector4(lerpf(high - 0.02, low, 0.5), maxf(lerpf(0.09, wide, 0.72), 0.094 * yoke), maxf(lerpf(0.084, wide * 0.86, 0.74), 0.088 * yoke), CZ), Vector4(low, wide, wide * 0.86, CZ)], ramp, o)


## The standing collar: open [param gap] degrees either side of the throat, [param front]
## high there and [param back] behind, leaning out by [param flare].
static func _collar(b: Dictionary, front: float, back: float, flare: float, gap: float, ramp: Array, trim: Variant, lining: Color, o := {}) -> void:
	var y := 0.076
	var r := 0.078
	var set := {"from": gap, "to": 360.0 - gap, "n": 16, "steps": 3, "trim": trim, "band": 0.008, "cut": "back", "drop": -(back - front), "lining": lining, "bite": 1.2}
	set.merge(o, true)
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(y, r, r, 0), Vector4(y + front * 0.55, r + flare * 0.25, r + flare * 0.25, 0), Vector4(y + front, r + flare, r + flare, 0)], ramp, set)


## Two sweeps of a cope behind the shoulders, clear of the wings' roots between them.
## ([param o] full: how early they swell, for skirts that stand out underneath; over: how
## much wider their root is, to lie on a mantle).
static func _cope(b: Dictionary, long: float, wide: float, ramp: Array, o: Dictionary, from := 108.0, to := 166.0) -> void:
	var full: float = o.get("full", 0.7)
	var over: float = o.get("over", 1.0)
	for s: float in [1.0, -1.0]:
		var set := {"from": from if s > 0.0 else 360.0 - to, "to": to if s > 0.0 else 360.0 - from, "n": 10, "folds": 2.5, "deep": 0.05, "steps": 4, "inset": 0.018}
		set.merge(o, true)
		C.robe(b, Vector3.ZERO, I, [Vector4(0.064, 0.118 * over, 0.104 * over, -0.014), Vector4(-0.04, 0.158 * over, 0.15 * over, -0.014), Vector4(-0.04 - long * 0.5, lerpf(0.158, wide, full - 0.02), lerpf(0.15, wide * 1.08, full), -0.014), Vector4(-0.04 - long, wide, wide * 1.1, -0.014)], ramp, set)


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var rich: Color = q.rich
	var metal: Color = q.metal
	var lining: Color = q.lining
	if t < 2:
		_bodice(b, [white, white, white.darkened(0.08)])
		# A cowl of the brothers' cloth, its hood lying back, and a cross on a cord.
		_cape(b, 0.15, 0.022, [accent.darkened(0.2), accent, accent.lightened(0.05)], {"trim": (accent as Color).darkened(0.3), "band": 0.009, "n": 24, "steps": 4, "cut": "front", "drop": 0.03, "folds": 8, "deep": 0.02})
		C.robe(b, Vector3(0, 0.02, 0), I, [Vector4(0.1, 0.066, 0.066, -0.014), Vector4(0.082, 0.098, 0.1, -0.022), Vector4(0.05, 0.1, 0.108, -0.026)], [accent.lightened(0.06), accent, accent.darkened(0.16)], {"n": 18, "steps": 4})
		StarGearArt._line(b, [Vector3(-0.052, 0.09, 0.07), Vector3(-0.03, 0.02, 0.118), Vector3(0, -0.018, 0.128), Vector3(0.03, 0.02, 0.118), Vector3(0.052, 0.09, 0.07)], 0.0042, accent.darkened(0.35))
		C.plaque(b, Vector3(0, -0.045, 0.122), I, C.cross_line(0.026, 1.4), metal, null, 0.006)
		return
	if t < 4:
		_bodice(b, [white, white, white.darkened(0.08)])
		_stole(b, 0.036, [accent, accent], metal)
		_cape(b, 0.156, 0.014 - 0.006 * (t - 2), [accent.darkened(0.14), accent, accent.lightened(0.05)], {"trim": metal, "band": 0.008, "n": 24, "steps": 4, "folds": 8, "deep": 0.018, "cut": "points", "teeth": 8, "drop": 0.014 if t == 3 else 0.0})
		_collar(b, 0.03, 0.045, 0.012, 32.0, [white, white], metal, accent)
		C.brooch(b, Vector3(0, 0.044, 0.108), Basis(Vector3.RIGHT, -0.35), 0.019, metal, q.gem, 6)
		return
	if t < 7:
		# The curate: a double cape, buttoned, under a neat collar.
		_bodice(b, [white, white, white.darkened(0.08)])
		_stole(b, 0.042, [rich, rich], metal)
		_cape(b, 0.186, -0.03, [white.darkened(0.12), white, white], {"trim": metal, "band": 0.009, "n": 28, "steps": 4, "folds": 10, "deep": 0.024, "from": 14.0, "to": 346.0, "lining": lining})
		_cape(b, 0.176, 0.02, [accent.darkened(0.16), accent, accent.lightened(0.06)], {"trim": metal, "band": 0.009, "n": 24, "steps": 3, "cut": "front", "drop": 0.02}, 0.118)
		_collar(b, 0.036, 0.06, 0.016, 30.0, [white, white], metal, accent)
		C.plaque(b, Vector3(0, 0.026, 0.128), Basis(Vector3.RIGHT, -0.3), C.cross_line(0.024 + 0.002 * (t - 4), 1.3), metal, null, 0.006)
		C.gem(b, Vector3(0, 0.028, 0.136), Basis(Vector3.RIGHT, -0.3), Vector3(0.016, 0.016, 0.008), q.gem, metal)
		return
	if t < 10:
		# The dean's chasuble: one great sheet from the shoulders, a cross of orphreys on it.
		_bodice(b, [white, white, white.darkened(0.08)])
		var field: Color = accent if t < 9 else white
		var cross: Color = white if t < 9 else rich
		_cape(b, 0.184, -0.03, [field.darkened(0.14), field, field.lightened(0.04)], {"trim": metal, "band": 0.011, "n": 30, "steps": 5, "cut": "front", "drop": 0.075, "folds": 6, "deep": 0.02, "lining": lining}, 0.11)
		var down := [Vector3(0, 0.082, 0.082), Vector3(0, 0.05, 0.122), Vector3(0, 0.0, 0.158), Vector3(0, -0.06, 0.168), Vector3(0, -0.095, 0.166)]
		C.strip(b, Tailor.curve(down, 2), Vector3(0, 0.25, 1), 0.044, [cross, cross], {"trim": metal, "edge": 0.007, "bulge": 0.1})
		for s: float in [-1.0, 1.0]:
			C.strip(b, Tailor.curve([Vector3(s * 0.012, 0.018, 0.151), Vector3(s * 0.06, 0.036, 0.134), Vector3(s * 0.112, 0.052, 0.09)], 2), [Vector3(0, 0.2, 1), Vector3(s * 0.6, 0.4, 0.9), Vector3(s * 0.9, 0.6, 0.6)], 0.036, [cross, cross], {"trim": metal, "edge": 0.006, "bulge": 0.1, "shift": Vector2(0.5, 0.3)})
		C.brooch(b, Vector3(0, 0.016, 0.162), Basis(Vector3.RIGHT, -0.3), 0.027 + 0.002 * (t - 7), metal, q.gem, 8)
		_collar(b, 0.045, 0.085 + 0.012 * (t - 7), 0.026, 30.0, [cross, cross], metal, field)
		if t == 9:
			_cope(b, 0.25, 0.21, [rich.darkened(0.12), rich, rich], {"trim": metal, "band": 0.012, "lining": lining})
		return
	match t:
		10: _bishop(b, q)
		11: _archbishop(b, q)
		12: _cardinal(b, q)
		13: _patriarch(b, q)
		14: _saint(b, q)
		15: _dawn(b, q)
		16: _sky(b, q)
		17: _seraph(b, q)
		_: _brahma(b, q)


## ★50: the bishop's cope, open over the alb, its broad orphreys clasped by a great morse.
static func _bishop(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var rich: Color = q.rich
	var metal: Color = q.metal
	_bodice(b, [white, white, white.darkened(0.08)])
	_cope(b, 0.3, 0.25, [rich.darkened(0.1), rich, rich], {"trim": metal, "band": 0.012, "line": [q.white, 0.016], "lining": q.lining}, 100.0)
	_cape(b, 0.182, -0.022, [(q.accent as Color).darkened(0.2), rich, rich], {"trim": metal, "band": 0.011, "n": 26, "steps": 4, "from": 17.0, "to": 343.0, "folds": 6, "deep": 0.02, "lining": q.lining}, 0.11)
	_stole(b, 0.054, [white, white], metal, [q.gem, metal, Vector3(0.017, 0.021, 0.008), 3], 0.05)
	_collar(b, 0.05, 0.1, 0.034, 26.0, [rich, rich], metal, q.white)
	C.brooch(b, Vector3(0, 0.036, 0.132), Basis(Vector3.RIGHT, -0.32), 0.036, metal, q.gem, 10, q.accent)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.034, 0.036, 0.122), C.down(Basis(Vector3.RIGHT, -0.32) * Basis(Vector3.BACK, s * 1.35)), 0.045, 0.034, "leaf", [metal, q.pale], null, {"rows": 3})


## ★100: enamelled plates over the cope, and a collar fanned behind the head.
static func _archbishop(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var rich: Color = q.rich
	var metal: Color = q.metal
	var pale: Color = q.pale
	_bodice(b, [white, white, white.darkened(0.08)])
	_cope(b, 0.25, 0.23, [rich, rich, rich], {"trim": metal, "band": 0.012, "lining": q.lining, "cut": "points", "teeth": 2.0, "drop": 0.05})
	# The dalmatic's square front, bordered twice.
	C.petal(b, Vector3(0, 0.026, 0.11), C.down(Basis(Vector3.RIGHT, -0.04)), 0.16, 0.15, "straight", [rich, rich], metal, {"edge": 0.011, "bulge": 0.13, "lean": 0.03})
	# A silver pectoral of scales over the shoulders.
	_cape(b, 0.186, -0.006, [metal.darkened(0.12), metal, metal.lightened(0.08)], {"trim": pale, "band": 0.01, "n": 28, "steps": 4, "cut": "points", "teeth": 8, "drop": 0.03}, 0.112)
	_cape(b, 0.176, 0.036, [(q.accent as Color).darkened(0.1), rich, rich], {"yoke": 1.3, "trim": pale, "band": 0.008, "n": 24, "steps": 3, "cut": "points", "teeth": 8, "drop": 0.016}, 0.118)
	# The fan: broad blades of silver and blue rising behind the neck.
	C.ring(b, Vector3(0, 0, -0.012), I, 0.066, Vector2(0.084, 0.086), 9, 0.155, 0.066, "lancet", [rich, (q.accent as Color).lightened(0.1)], metal, 30.0, 62.0, 298.0, {"both": true, "back": metal, "edge": 0.008, "rows": 5, "tall": func(deg: float) -> float: return 0.6 + 0.4 * (0.5 - 0.5 * cos(deg_to_rad(deg)))})
	_collar(b, 0.04, 0.06, 0.02, 28.0, [white, white], pale, q.accent)
	C.plaque(b, Vector3(0, -0.002, 0.138), Basis(Vector3.RIGHT, -0.1), C.cross_line(0.042, 1.35), metal, q.accent, 0.008)
	C.gem(b, Vector3(0, -0.002, 0.148), Basis(Vector3.RIGHT, -0.1), Vector3(0.028, 0.028, 0.013), q.gem, pale)


## ★150: the almond chasuble in brocade, a half mantle and the window's medallion behind.
static func _cardinal(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var rich: Color = q.rich
	var metal: Color = q.metal
	_bodice(b, [white, white, white.darkened(0.08)])
	_cope(b, 0.34, 0.262, [white, white, white.darkened(0.04)], {"over": 1.2, "trim": metal, "band": 0.012, "line": [q.accent, 0.022], "lining": q.lining, "cut": "slope", "drop": 0.0}, 104.0)
	_cape(b, 0.2, -0.05, [(q.accent as Color).darkened(0.16), rich, rich], {"trim": metal, "band": 0.013, "n": 32, "steps": 5, "cut": func(_f: float, a: float) -> float: return pow(0.5 + 0.5 * cos(a), 2.0) + 0.5 * pow(0.5 - 0.5 * cos(a), 3.0), "drop": 0.12, "lining": q.lining, "folds": 5, "deep": 0.016, "yoke": 1.3}, 0.118)
	# The Y of orphreys.
	var hub := Vector3(0, 0.004, 0.172)
	C.strip(b, Tailor.curve([hub, Vector3(0, -0.06, 0.182), Vector3(0, -0.128, 0.176)], 2), Vector3(0, 0.05, 1), 0.044, [white, white], {"trim": metal, "edge": 0.007, "gems": [q.gem, metal, Vector3(0.018, 0.022, 0.009), 2]})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([hub, Vector3(s * 0.047, 0.052, 0.151), Vector3(s * 0.082, 0.106, 0.096)], 2), [Vector3(0, 0.3, 1), Vector3(s * 0.3, 0.5, 0.9), Vector3(s * 0.6, 0.8, 0.6)], 0.04, [white, white], {"trim": metal, "edge": 0.007, "gems": [q.gem2, metal, Vector3(0.016, 0.016, 0.008), 2]})
	C.brooch(b, hub + Vector3(0, 0.0, 0.004), Basis(Vector3.RIGHT, -0.2), 0.036, metal, q.gem, 10, q.accent)
	_collar(b, 0.06, 0.13, 0.05, 24.0, [rich, rich], metal, q.white, {"cut": "back", "teeth": 5})
	# The rose window on the back, between the mantle's halves.
	var c := Vector3(0, -0.01, -0.15)
	for k in 6:
		C.pane(b, c, Basis(Vector3.UP, PI), 0.022, 0.054, k * 60.0, k * 60.0 + 60.0, q.glass[k % 4], metal, 0.014, 0.006, 0.006, 3, false)
	C.gem(b, c, Basis(Vector3.UP, PI), Vector3(0.038, 0.038, 0.014), q.gem2, metal)


## ★200: the patriarch: a dark robe to the ground, a sun on the breast.
static func _patriarch(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var rich: Color = q.rich
	var metal: Color = q.metal
	_bodice(b, [q.accent, (q.accent as Color).darkened(0.1), (q.accent as Color).darkened(0.2)])
	_cope(b, 0.375, 0.29, [rich.darkened(0.1), rich, rich.darkened(0.1)], {"trim": metal, "band": 0.014, "line": [q.lining, 0.024], "lining": q.lining, "cut": "slope"}, 98.0)
	# Lapels turned back over ivory silk.
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.06, 0.104, 0.03), Vector3(s * 0.088, 0.058, 0.098), Vector3(s * 0.07, -0.02, 0.124), Vector3(s * 0.036, -0.09, 0.122), Vector3(s * 0.02, -0.132, 0.126)], 2), Vector3(s * 0.35, 0.15, 1), func(u: float) -> float: return lerpf(0.05, 0.082, sin(PI * minf(u * 1.3, 1.0))), [white, white], {"trim": metal, "edge": 0.008, "bulge": 0.16})
	_cape(b, 0.188, 0.0, [(q.accent as Color).darkened(0.2), rich, rich], {"trim": metal, "band": 0.012, "n": 28, "steps": 4, "from": 30.0, "to": 330.0, "cut": "points", "teeth": 6, "drop": 0.04, "lining": q.lining}, 0.112)
	# A collar with two sharp wings.
	_collar(b, 0.075, 0.135, 0.06, 26.0, [rich, rich], metal, q.white, {"cut": func(_f: float, a: float) -> float: return 0.35 * pow(absf(cos(a)), 6.0) + 0.65 * pow(0.5 - 0.5 * cos(a), 2.0)})
	_sun(b, Vector3(0, 0.004, 0.134), Basis(Vector3.RIGHT, -0.08), 0.034, q, 12, 0.04)


## A sun with a cross in its heart: the patriarch's and the dawn's emblem.
static func _sun(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, rays: int, long: float) -> void:
	for k in rays:
		var great := k % 2 == 0
		C.beam(b, at - basis.z * 0.002, basis, TAU * k / rays, r * 0.8, long * (1.0 if great else 0.6), r * (0.62 if great else 0.46), q.metal if great else q.pale)
	C.brooch(b, at, basis, r, q.metal, q.gem, 12, q.accent)


## เทพ: the living saint: folded pearl and sea green, ropes of pearls, a veil from the crown.
static func _saint(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var metal: Color = q.metal
	_bodice(b, [q.accent, (q.accent as Color).darkened(0.06), (q.accent as Color).darkened(0.16)])
	_cope(b, 0.34, 0.2, [white, white, (white as Color).lerp(q.accent, 0.35)], {"trim": metal, "band": 0.008, "folds": 3.5, "deep": 0.07, "lining": q.accent}, 112.0)
	# A cowl of soft folds crossing from shoulder to shoulder.
	for k in 4:
		var u := k / 3.0
		C.strip(b, Tailor.curve([Vector3(-0.142 + 0.02 * u, 0.064 + 0.012 * u, 0.036), Vector3(-0.09, 0.05 - 0.026 * (1.0 - u) + 0.03 * u, 0.108 - 0.022 * u), Vector3(0, -0.062 + 0.088 * u, 0.142 - 0.038 * u), Vector3(0.09, 0.05 - 0.026 * (1.0 - u) + 0.03 * u, 0.108 - 0.022 * u), Vector3(0.142 - 0.02 * u, 0.064 + 0.012 * u, 0.036)], 2), Vector3(0, 0.45, 1), 0.044, [white, white], {"bulge": 0.5, "trim": metal if k == 0 else null, "edge": 0.006})
	_cape(b, 0.168, 0.012, [white, white, white], {"trim": metal, "band": 0.008, "n": 24, "steps": 3, "from": 74.0, "to": 286.0, "folds": 6, "deep": 0.03}, 0.11)
	# Two ropes of pearls under the brooch.
	for r in 2:
		for k in 9:
			var x := (k - 4) / 4.0
			C.ball(b, Vector3(x * (0.07 + 0.022 * r), -0.026 - 0.036 * r - 0.03 * (1.0 - x * x) + 0.06 * absf(x), 0.13 - 0.03 * x * x), 0.0066, q.pearl, 6)
	_collar(b, 0.03, 0.05, 0.012, 34.0, [q.accent, q.accent], metal, q.white)
	C.brooch(b, Vector3(0, 0.03, 0.126), Basis(Vector3.RIGHT, -0.35), 0.026, metal, q.gem, 8)


## ★250 Holy Dawn: the sun climbing out of coral cloth.
static func _dawn(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var metal: Color = q.metal
	var accent: Color = q.accent
	var rose: Color = F.satin(Color("e23f58"))
	_bodice(b, [white, white, (white as Color).lerp(accent, 0.3)])
	_cope(b, 0.33, 0.27, [F.satin(Color("ffe2a0")), F.satin(Color("ff9a3c")), rose], {"trim": metal, "band": 0.013, "lining": q.lining, "cut": "points", "teeth": 3.0, "drop": 0.05}, 100.0)
	# Beams over the shoulders like a sunrise, long in front.
	C.ring(b, Vector3(0, 0, CZ), I, 0.082, Vector2(0.092, 0.086), 14, 0.112, 0.056, "spear", [accent, F.satin(Color("ffb648"))], metal, -52.0, -180.0, 180.0, {"edge": 0.008, "bulge": 0.2, "rows": 4, "lean": 0.02, "other": [white, white], "tall": func(deg: float) -> float: return 1.0 + 0.28 * pow(maxf(cos(deg_to_rad(deg)), 0.0), 3.0)}, true)
	_cape(b, 0.118, 0.05, [metal, metal, metal.lightened(0.1)], {"trim": q.pale, "band": 0.008, "n": 24, "steps": 2}, 0.114)
	_collar(b, 0.05, 0.115, 0.05, 28.0, [white, white], metal, accent, {"cut": "back"})
	_sun(b, Vector3(0, 0.0, 0.142), Basis(Vector3.RIGHT, -0.12), 0.034, q, 12, 0.046)


## ★350: white cloud over blue, clasped by a rainbow window.
static func _sky(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var metal: Color = q.metal
	var accent: Color = q.accent
	var cloud: Color = q.pearl
	_bodice(b, [accent.lightened(0.1), accent, accent.darkened(0.1)])
	_cope(b, 0.33, 0.24, [white, F.satin(Color("a8dcff")), accent], {"trim": metal, "band": 0.01, "folds": 3.5, "deep": 0.075, "lining": q.lining, "cut": "scallop", "teeth": 3.0, "drop": 0.035}, 106.0)
	# A collar of clouds: ruyi heads lying over the shoulders.
	for k in 8:
		var a := TAU * k / 8.0
		var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.62)
		var root := Vector3(sin(a) * 0.092, 0.088, cos(a) * 0.082 + CZ)
		_ruyi(b, root, turn, 0.1 if k != 0 else 0.118, cloud, metal, accent if k % 2 == 0 else F.satin(Color("8fd2ff")))
	_cape(b, 0.106, 0.068, [metal, metal], {"n": 24, "steps": 2}, 0.114)
	_collar(b, 0.045, 0.1, 0.04, 30.0, [white, white], metal, accent, {"cut": "back"})
	C.gem(b, Vector3(0, 0.038, 0.126), Basis(Vector3.RIGHT, -0.45), Vector3(0.036, 0.036, 0.016), q.gem2, metal)
	# Sashes of wind floating off the back.
	_sashes(b, [white, F.satin(Color("a8dcff")), accent], metal, 1.0)


## A cloud's curled head hanging from [param at]: two scrolls and a point.
static func _ruyi(b: Dictionary, at: Vector3, basis: Basis, s: float, body: Color, metal: Color, heart: Color) -> void:
	var half := [Vector2(0, 0.1), Vector2(0.24, 0.02), Vector2(0.34, -0.2), Vector2(0.56, -0.22), Vector2(0.62, -0.5), Vector2(0.42, -0.68), Vector2(0.24, -0.66), Vector2(0.14, -0.82), Vector2(0, -1.0)]
	var line := C.K.outline(half)
	for i in line.size():
		line[i] *= s
	C.K.board(b, at, basis, line, [[1.0, 0.0, metal.darkened(0.08)], [0.93, s * 0.05, metal.lightened(0.14)], [0.86, s * 0.04, metal], [0.86, s * 0.04, body.darkened(0.06)], [0.55, s * 0.1, body], [0.55, s * 0.1, heart], [0.0, s * 0.14, heart.lightened(0.2)]], Vector2(0, -0.45 * s))


## Two long sashes curling out from behind the shoulders, past the hips.
static func _sashes(b: Dictionary, ramp: Array, metal: Color, reach: float) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.05, 0.03, -0.135), Vector3(s * 0.16, 0.045, -0.165), Vector3(s * 0.27 * reach, 0.0, -0.17), Vector3(s * 0.3 * reach, -0.12, -0.15), Vector3(s * 0.27 * reach, -0.25, -0.16), Vector3(s * 0.36 * reach, -0.36, -0.2)], 2)
		C.strip(b, path, Vector3(s * 0.55, 0.25, 0.9), func(u: float) -> float: return lerpf(0.03, 0.075, smoothstep(0.0, 0.5, u)), ramp, {"trim": metal, "edge": 0.006, "end": "swallow", "tip": 0.05, "bulge": 0.2, "cols": 2})


## A round window: [param n] panes of the vestment's glass round a stone.
static func _window(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, n: int, q: Dictionary, tip := 0.0, both := false, from := 0.0, to := 360.0, frame := 0.007) -> void:
	var step := (to - from) / n
	for k in n:
		C.pane(b, at, basis, r0, r1, from + step * k, from + step * (k + 1), q.glass[k % (q.glass as Array).size()], q.metal, tip, frame, frame, (4 if n < 7 else 3) if n < 10 else 2, both)
	if from == 0.0 and to == 360.0 and r0 < 0.05:
		C.gem(b, at, basis, Vector3(r0 * 2.4, r0 * 2.4, r0 * 0.9), q.gem2, q.metal)


## ★500: the seraph: capes of feathers in mother-of-pearl, jade and white gold.
static func _seraph(b: Dictionary, q: Dictionary) -> void:
	var pearl: Color = q.pearl
	var metal: Color = q.metal
	var mint := F.pearl(Color("bff0dc"))
	_bodice(b, [q.white, q.white, (q.white as Color).darkened(0.06)])
	_cope(b, 0.36, 0.25, [q.white, q.white, F.satin(Color("a4e4c8"))], {"trim": metal, "band": 0.01, "folds": 3.5, "deep": 0.06, "lining": q.accent, "line": [q.accent, 0.014]}, 104.0)
	C.plumage(b, Vector3.ZERO, I, [[0.022, 0.146, 0.124, 14, 0.105, 0.062], [0.05, 0.124, 0.108, 13, 0.092, 0.058], [0.076, 0.1, 0.092, 12, 0.076, 0.052]], [pearl, pearl], mint, -168.0, 168.0, 34.0, CZ, 0.012)
	_cape(b, 0.108, 0.066, [metal, metal, q.pale], {"trim": metal, "band": 0.006, "n": 24, "steps": 2}, 0.114)
	# The stole in jade, stones down it.
	_stole(b, 0.044, [q.rich, q.rich], metal, [q.gem2, metal, Vector3(0.014, 0.018, 0.007), 3], 0.044)
	C.ring(b, Vector3(0, 0, -0.012), I, 0.078, Vector2(0.082, 0.084), 7, 0.12, 0.07, "lotus", [pearl, pearl], metal, 28.0, 74.0, 286.0, {"both": true, "back": pearl, "edge": 0.006, "rows": 5})
	_collar(b, 0.036, 0.05, 0.014, 32.0, [q.accent, q.accent], metal, q.white)
	C.brooch(b, Vector3(0, 0.03, 0.134), Basis(Vector3.RIGHT, -0.3), 0.032, metal, q.gem, 10, pearl)
	for k in 3:
		C.gem(b, Vector3((k - 1) * 0.026, -0.02 - (0.012 if k == 1 else 0.0), 0.146), I, Vector3(0.013, 0.02, 0.008), q.gem, metal, "drop", 6)


## จตุรเทพ: Brahma: a collar of lotus and flame over ivory, wine and deep gold.
static func _brahma(b: Dictionary, q: Dictionary) -> void:
	var white: Color = q.white
	var rich: Color = q.rich
	var metal: Color = q.metal
	_bodice(b, [q.dark, q.dark, (q.dark as Color).darkened(0.12)])
	_cope(b, 0.36, 0.298, [q.ivory, q.ivory, q.ivory], {"full": 0.76, "trim": metal, "band": 0.014, "line": [q.dark, 0.026], "lining": q.lining, "cut": "points", "teeth": 3.0, "drop": 0.05}, 100.0)
	# The breast cloth crossing to one side, as the gods wear it.
	C.strip(b, Tailor.curve([Vector3(0.1, 0.09, 0.02), Vector3(0.07, 0.03, 0.116), Vector3(-0.01, -0.05, 0.128), Vector3(-0.09, -0.12, 0.092)], 4), Vector3(0, 0.1, 1), 0.062, [white, white], {"trim": metal, "edge": 0.008, "bulge": 0.2})
	# The lotus collar in two rings, then the gold gorget with its stones.
	var petals := [F.pearl(Color("fff4d4")), F.satin(Color("f4b41c"))]
	C.ring(b, Vector3(0, 0, CZ), I, 0.07, Vector2(0.112, 0.1), 12, 0.108, 0.076, "lotus", petals, metal, -44.0, -180.0, 180.0, {"edge": 0.007, "bulge": 0.22, "rows": 4, "lean": 0.03}, true)
	C.ring(b, Vector3(0, 0, CZ), I, 0.088, Vector2(0.092, 0.084), 10, 0.078, 0.066, "lotus", [q.dark, F.satin(Color("c02a50"))], metal, -50.0, -162.0, 198.0, {"edge": 0.007, "bulge": 0.22, "rows": 3, "lean": 0.03}, true)
	_cape(b, 0.11, 0.066, [metal, metal, q.pale], {"trim": metal, "band": 0.007, "n": 24, "steps": 2}, 0.118)
	C.studs(b, Vector3(0, 0.08, CZ + 0.002), I, Vector2(0.104, 0.098), [-50.0, -25.0, 0.0, 25.0, 50.0], Vector3(0.018, 0.018, 0.009), q.gem2, metal)
	for s: float in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.062, 0.09, -0.07), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.28), 0.16, s * -0.28, metal, -s)


## A kranok flame [param h] high, leaning by [param lean] (radians), its tip curling
## towards [param side]: a tongue of gold with a stone's heart.
static func _kranok(b: Dictionary, at: Vector3, basis: Basis, h: float, lean: float, metal: Color, side: float, heart: Variant = null) -> void:
	var turned := basis * Basis(Vector3.BACK, -lean)
	var o := {"both": true, "back": metal, "sway": side * h * 0.34, "bulge": 0.14, "edge": h * 0.05, "rows": 5}
	C.petal(b, at, turned, h, h * 0.44, "leaf", [heart if heart is Color else metal.darkened(0.1), metal], metal, o)
	C.petal(b, at + turned * Vector3(side * h * 0.05, 0, 0.004), turned * Basis(Vector3.BACK, -side * 0.62), h * 0.6, h * 0.28, "leaf", [metal, metal.lightened(0.1)], null, {"both": true, "back": metal, "sway": side * h * 0.2, "rows": 4})
	C.petal(b, at + turned * Vector3(-side * h * 0.04, 0, 0.003), turned * Basis(Vector3.BACK, side * 0.5), h * 0.44, h * 0.22, "leaf", [metal, metal], null, {"both": true, "back": metal, "sway": -side * h * 0.08, "rows": 3})


## The wheel of the law: a gold rim, eight spokes, a stone.
static func _wheel(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, spokes: int) -> void:
	var metal: Color = q.metal
	C.K.board(b, at, basis, C.round_line(r * 0.94, r * 0.94, 16), [[1.0, 0.0, q.accent], [0.0, r * 0.05, q.accent]])
	C.hoop(b, at + basis.z * r * 0.06, basis, r, r * 0.13, metal, 0.0, 360.0, 18)
	for k in spokes:
		C.beam(b, at + basis.z * r * 0.1, basis, TAU * k / spokes, r * 0.2, r * 0.78, r * 0.26, q.pale)
	C.gem(b, at + basis.z * r * 0.1, basis, Vector3(r * 0.62, r * 0.62, r * 0.3), q.gem, metal)


# --- Upper arms: bell sleeves under the shoulders ----------------------------------------

## The sleeve along the arm: [param long] down it, [param wide] at its mouth.
static func _bell(b: Dictionary, side: float, long: float, wide: float, ramp: Array, o := {}, hang := 0.0) -> void:
	var arm := Basis(Vector3.BACK, side * 0.5)
	var set := {"n": 16, "steps": 4, "cut": "back", "drop": hang, "inset": 0.012}
	set.merge(o, true)
	var fit: float = o.get("slim", 1.0)
	C.robe(b, Vector3(side * 0.004, 0.004, -0.02), arm, [Vector4(0.034 * fit, 0.028, 0.032, 0), Vector4(0.012, 0.052 * fit, 0.056 * fit, 0), Vector4(-0.045, 0.06 * fit, 0.064 * fit, 0), Vector4(-long, wide * fit, wide * 1.06 * fit, 0)], ramp, set)


## The shoulder's own frame: +z out of the shoulder, tipped back by [param tilt].
static func _shoulder(side: float, tilt := 0.3) -> Basis:
	return Basis(Vector3.BACK, -side * tilt) * Basis(Vector3.UP, side * PI * 0.5)


## A rounded lame over the shoulder.
static func _lame(b: Dictionary, side: float, r: float, low: float, ramp: Array, trim: Variant, y := 0.0, x := 0.012, o := {}) -> void:
	C.cap(b, Vector3(side * x, y, -0.018), _shoulder(side, o.get("tilt", 0.3)), Vector3(r * 1.02, r * float(o.get("tall", 0.94)), r), float(o.get("lon", 118.0)), 88.0, low, ramp, trim, float(o.get("dip", 14.0)), o)


static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var rich: Color = q.rich
	var metal: Color = q.metal
	var front := Vector3(side * 0.07, 0.03, 0.05)
	var face := Basis(Vector3.UP, side * 0.75)
	if t < 2:
		_bell(b, side, 0.082, 0.07, [white, white, white.darkened(0.08)], {"trim": accent, "band": 0.01, "lining": white.darkened(0.3)}, 0.01)
		return
	if t < 4:
		_bell(b, side, 0.092, 0.078, [white, white, white.darkened(0.06)], {"trim": metal, "band": 0.009, "line": [accent, 0.014], "lining": accent}, 0.02)
		return
	if t < 7:
		_bell(b, side, 0.12, 0.074, [accent.darkened(0.1), accent], {"trim": metal, "band": 0.007, "n": 14, "steps": 3, "slim": 0.86})
		_bell(b, side, 0.1, 0.088, [white, white, white.darkened(0.05)], {"trim": metal, "band": 0.01, "lining": accent, "folds": 5, "deep": 0.05}, 0.024)
		return
	if t < 10:
		_bell(b, side, 0.128, 0.076, [rich.darkened(0.1), rich], {"trim": metal, "band": 0.007, "n": 14, "steps": 3, "slim": 0.86})
		_bell(b, side, 0.104, 0.092, [white, white, white.darkened(0.05)], {"trim": metal, "band": 0.011, "lining": accent, "folds": 5, "deep": 0.05}, 0.03)
		_lame(b, side, 0.092 + 0.003 * (t - 7), 2.0, [accent.lightened(0.05), rich, rich], metal)
		if t >= 8:
			_lame(b, side, 0.088, 26.0, [metal, metal.lightened(0.1)], q.pale, 0.022)
		C.brooch(b, Vector3(side * 0.096, 0.026, 0.028), Basis(Vector3.UP, side * 1.15) * Basis(Vector3.RIGHT, -0.25), 0.02, metal, q.gem, 6)
		return
	match t:
		10:
			_bell(b, side, 0.132, 0.08, [white, white], {"trim": metal, "band": 0.008, "n": 14, "steps": 3, "slim": 0.86})
			_bell(b, side, 0.112, 0.104, [rich, rich, rich], {"trim": metal, "band": 0.012, "lining": q.lining, "folds": 5, "deep": 0.05}, 0.04)
			# One great round cap, a gold cross on it.
			_lame(b, side, 0.112, -6.0, [accent.darkened(0.05), rich, rich], metal, -0.004, 0.014, {"band": 0.18, "dip": 6.0})
			C.plaque(b, Vector3(side * 0.112, 0.03, 0.03), Basis(Vector3.UP, side * 1.2) * Basis(Vector3.RIGHT, -0.3), C.cross_line(0.032, 1.15), metal, null, 0.007)
			C.gem(b, Vector3(side * 0.12, 0.033, 0.033), Basis(Vector3.UP, side * 1.2) * Basis(Vector3.RIGHT, -0.3), Vector3(0.018, 0.018, 0.009), q.gem, metal)
		11:
			_bell(b, side, 0.134, 0.08, [white, white], {"trim": metal, "band": 0.008, "n": 14, "steps": 3, "slim": 0.86})
			_bell(b, side, 0.1, 0.094, [rich, rich], {"trim": metal, "band": 0.012, "lining": q.lining}, 0.03)
			# Two shells of enamel and silver, the upper one drawn out to a point.
			_lame(b, side, 0.12, -22.0, [rich, rich], metal, -0.018, 0.014, {"dip": 22.0, "tall": 0.86})
			_lame(b, side, 0.117, 8.0, [metal.darkened(0.06), metal, metal.lightened(0.08)], q.pale, 0.008, 0.017, {"dip": 20.0, "ridge": 0.05})
			_lame(b, side, 0.109, 36.0, [rich, rich], q.pale, 0.025, 0.017, {"dip": 14.0})
			C.gem(b, Vector3(side * 0.1, 0.05, 0.03), Basis(Vector3.UP, side * 1.2) * Basis(Vector3.RIGHT, -0.5), Vector3(0.026, 0.032, 0.013), q.gem, q.pale)
		12:
			_bell(b, side, 0.13, 0.08, [accent.darkened(0.1), accent], {"trim": metal, "band": 0.008, "n": 14, "steps": 3, "slim": 0.86})
			_bell(b, side, 0.118, 0.112, [white, white, white], {"trim": metal, "band": 0.011, "line": [accent, 0.016], "lining": q.lining, "folds": 5, "deep": 0.06}, 0.05)
			# Petals of brocade falling from a boss of glass.
			for k in 5:
				var a := (k - 2) * 0.62
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.62)
				C.petal(b, Vector3(side * 0.02, 0.066, -0.018) + turn * Vector3(0, 0, 0.03), C.down(turn), 0.142 if k == 2 else 0.128, 0.094, "lotus", [accent, rich], metal, {"lean": -0.045, "edge": 0.009, "bulge": 0.2})
			C.brooch(b, Vector3(side * 0.042, 0.088, -0.014), Basis(Vector3.BACK, -side * 0.55) * Basis(Vector3.RIGHT, -PI * 0.5), 0.042, metal, q.gem, 8, white)
		13:
			_bell(b, side, 0.136, 0.082, [white, white], {"trim": metal, "band": 0.008, "n": 14, "steps": 3, "slim": 0.86})
			_bell(b, side, 0.12, 0.116, [rich, rich, rich.darkened(0.1)], {"trim": metal, "band": 0.012, "line": [q.lining, 0.016], "lining": q.lining, "folds": 4, "deep": 0.05}, 0.055)
			_lame(b, side, 0.126, -10.0, [accent.darkened(0.2), rich, rich], metal, -0.01, 0.014, {"dip": 18.0})
			_lame(b, side, 0.131, 16.0, [metal.darkened(0.08), metal], q.pale, 0.0, 0.018, {"dip": 12.0})
			# A crest of beams rising off the shoulder.
			for k in 5:
				var a := (k - 2) * 0.36
				C.beam(b, Vector3(side * 0.066, 0.05, -0.02), Basis(Vector3.UP, 0.0) , side * (0.95 + a), 0.02, 0.135 - 0.02 * absf(k - 2.0), 0.046, metal if k % 2 == 0 else q.pale)
			C.brooch(b, Vector3(side * 0.082, 0.058, 0.012), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.5), 0.032, metal, q.gem, 8)
			C.tassel(b, Vector3(side * 0.12, -0.012, 0.03), I, 0.07, accent, metal)
		14:
			# Draped silk caught up at the shoulder, falling open below it.
			_bell(b, side, 0.15, 0.13, [white, white, F.satin((q.plain as Color).lerp(q.accent, 0.4))], {"trim": metal, "band": 0.008, "lining": accent, "folds": 6, "deep": 0.08}, 0.075)
			_lame(b, side, 0.092, 0.0, [white, white], metal, 0.0, 0.01, {"dip": 0.0, "band": 0.1})
			for k in 3:
				C.petal(b, Vector3(side * 0.03, 0.076, -0.016), C.down(Basis(Vector3.UP, side * PI * 0.5 + (k - 1) * 0.75) * Basis(Vector3.RIGHT, -0.85)), 0.09, 0.056, "leaf", [metal, q.pale], null, {"lean": -0.03, "rows": 5})
			C.gem(b, Vector3(side * 0.046, 0.086, -0.014), Basis(Vector3.BACK, -side * 0.6) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.036, 0.036, 0.018), q.pearl, metal)
			for k in 4:
				C.ball(b, Vector3(side * (0.098 + 0.004 * k), 0.02 - 0.022 * k, 0.034), 0.0078, q.pearl, 6)
		15:
			_bell(b, side, 0.13, 0.108, [white, F.satin(Color("ffb04a")), F.satin(Color("e2465a"))], {"trim": metal, "band": 0.011, "lining": q.lining, "folds": 5, "deep": 0.05}, 0.05)
			_lame(b, side, 0.106, 4.0, [white, white, white], metal, 0.0, 0.012, {"dip": 8.0})
			_half_sun(b, Vector3(side * 0.05, 0.03, -0.018), side, q)
		16:
			_bell(b, side, 0.13, 0.112, [white, F.satin(Color("a8dcff")), accent], {"trim": metal, "band": 0.009, "lining": q.lining, "folds": 5, "deep": 0.07, "cut": "scallop", "teeth": 5.0, "drop": 0.02})
			_clouds(b, side, q)
		17:
			_bell(b, side, 0.14, 0.1, [q.white, q.white, F.satin(Color("a4e4c8"))], {"trim": metal, "band": 0.008, "lining": accent, "folds": 5, "deep": 0.05}, 0.05)
			var mint := F.pearl(Color("bff0dc"))
			for r in 3:
				var n := 6 - r
				for k in n:
					var a := (k - (n - 1) * 0.5) * 0.5
					var turn := Basis(Vector3.BACK, -side * 0.12) * Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.66 + 0.2 * r)
					C.feather(b, Vector3(side * 0.012, 0.03 + 0.024 * r, -0.018) + turn * Vector3(0, 0, 0.068 - 0.016 * r), turn, 0.112 - 0.014 * r, 0.06, [q.pearl, q.pearl], mint, -0.02)
			_lame(b, side, 0.064, 20.0, [metal, q.pale], metal, 0.05, 0.022, {"dip": 10.0, "n": 10})
			C.gem(b, Vector3(side * 0.07, 0.092, 0.01), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.7), Vector3(0.032, 0.038, 0.016), q.gem, metal, "drop")
		_:
			_bell(b, side, 0.13, 0.104, [q.ivory, q.ivory, q.ivory], {"trim": metal, "band": 0.012, "line": [q.dark, 0.016], "lining": q.lining, "folds": 4, "deep": 0.04}, 0.04)
			var petals := [F.satin(Color("f4b41c")), F.pearl(Color("fff4d4"))]
			for k in 5:
				var a := (k - 2) * 0.62
				var turn := Basis(Vector3.UP, side * PI * 0.5 + a) * Basis(Vector3.RIGHT, -0.7)
				C.petal(b, Vector3(side * 0.016, 0.05, -0.018) + turn * Vector3(0, 0, 0.034), C.down(turn), 0.134, 0.088, "lotus", petals, metal, {"lean": -0.03, "edge": 0.008, "bulge": 0.22})
			_lame(b, side, 0.086, 24.0, [metal.darkened(0.08), metal], q.pale, 0.022, 0.014, {"dip": 12.0})
			# Flames of gold sweeping up and out.
			_kranok(b, Vector3(side * 0.074, 0.05, -0.02), I, 0.19, side * 0.72, metal, -side, q.dark)
			_kranok(b, Vector3(side * 0.09, 0.03, 0.0), Basis(Vector3.UP, side * 0.3), 0.13, side * 1.3, metal, -side, q.dark)
			C.brooch(b, Vector3(side * 0.082, 0.052, 0.024), Basis(Vector3.UP, side * 0.95) * Basis(Vector3.RIGHT, -0.45), 0.03, metal, q.gem, 8)


## Half a sun standing on the shoulder: broad beams, coral and gold.
static func _half_sun(b: Dictionary, at: Vector3, side: float, q: Dictionary) -> void:
	for k in 7:
		var a := -0.15 + k * 0.32
		var great := k % 2 == 0
		C.beam(b, at, I, side * a, 0.05, 0.13 if great else 0.085, 0.056 if great else 0.042, q.metal if great else q.pale, F.metal(Color("f0703a")) if great else null)
	C.brooch(b, at + Vector3(side * 0.012, 0.006, 0.02), Basis(Vector3.UP, side * 0.5) * Basis(Vector3.RIGHT, -0.3), 0.05, q.metal, q.gem, 12, F.satin(Color("e0662c")))


## Banks of cloud round the shoulder, gold-edged curls.
static func _clouds(b: Dictionary, side: float, q: Dictionary) -> void:
	var cloud: Color = q.pearl
	for d in [[0.06, 0.012, 0.03, 0.05], [0.082, -0.004, -0.028, 0.054], [0.03, 0.05, -0.02, 0.06], [0.05, 0.03, -0.074, 0.044], [0.088, 0.03, 0.0, 0.04]]:
		C.ball(b, Vector3(side * d[0], d[1], d[2]), d[3], cloud, 9)
	for e in [[0.112, 0.02, 0.034, 0.05, 1.1], [0.1, 0.068, -0.014, 0.05, 1.57]]:
		var turn := Basis(Vector3.UP, side * float(e[4]))
		var pts := []
		for k in 9:
			var a := 0.6 + k * 0.72
			var r: float = float(e[3]) * (1.0 - 0.098 * k)
			pts.append(Vector2(side * sin(a) * r, cos(a) * r))
		C.scroll(b, Vector3(side * e[0], e[1], e[2]), turn, pts, 0.0066, q.metal, true, 1, 4)


# --- Hips -------------------------------------------------------------------------------

const HZ := -0.018


## The alb (or any skirt) from the waist down to [param low], [param wide] at the hem, open
## in front by [param gap] degrees either side for the legs.
static func _alb(b: Dictionary, low: float, wide: float, ramp: Array, gap: float, o: Dictionary, top := 0.1) -> void:
	# Wide enough in front for a running leg to come out between the edges, not through them.
	var open := gap + 9.0
	var set := {"from": open, "to": 360.0 - open, "n": 28, "steps": 4, "folds": 7, "deep": 0.06}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, _fall_rows(low, wide, o.get("slim", 1.0), top), ramp, set)


static func _fall_rows(low: float, wide: float, fit := 1.0, top := 0.1) -> Array:
	return [Vector4(top + 0.036, 0.1 * fit, 0.092 * fit, HZ), Vector4(top, 0.118 * fit, 0.108 * fit, HZ), Vector4(top - 0.05, 0.142 * fit, 0.132 * fit, HZ), Vector4(lerpf(top - 0.05, low, 0.55), lerpf(0.142 * fit, wide, 0.62), lerpf(0.132 * fit, wide * 0.97, 0.62), HZ), Vector4(low, wide, wide * 0.97, HZ)]


## A sash or an orphrey lying on the skirt [method _alb] cut, [param deg] round.
static func _sash(b: Dictionary, deg: float, long: float, low: float, wide: float, width: float, ramp: Array, o: Dictionary, lift := 0.014) -> void:
	var a := deg_to_rad(deg)
	C.strip(b, C.lay(_fall_rows(low, wide), deg, 0.088, long, lift), Vector3(sin(a), 0.25, cos(a)), width, ramp, o)


## A path down the front from the belt, standing off the knees the lower it hangs (every
## band and orphrey there lies on this one curve).
static func _hang(y: float, z: float, long: float) -> Array:
	return C.fall(Vector3(0, y, z), I, long, 1.95 * long * long)


## A spot on the front band at height [param y], [param lift] over it.
static func _on_front(y: float, lift := 0.012) -> Transform3D:
	var d := 0.085 - y
	return Transform3D(Basis(Vector3.RIGHT, -atan(3.9 * d)), Vector3(0, y, 0.112 + 1.95 * d * d + lift))


## The band between the legs, from the belt down; it ends above the shins.
static func _front(b: Dictionary, long: float, width: Variant, ramp: Array, metal: Color, o := {}, z := 0.112) -> void:
	var set := {"trim": metal, "edge": 0.009, "bulge": 0.12}
	set.merge(o, true)
	C.strip(b, _hang(0.085, z, long * 0.88), Vector3(0, 0.1, 1), width, ramp, set)


## The broad waistband under every belt: it takes in the bodice's hem and whatever a body
## carries at its own waist.
static func _waist(b: Dictionary, ramp: Array) -> void:
	C.robe(b, Vector3.ZERO, I, [Vector4(0.152, 0.131, 0.126, HZ + 0.004), Vector4(0.112, 0.137, 0.133, HZ + 0.002), Vector4(0.064, 0.138, 0.134, HZ)], ramp, {"n": 18, "steps": 2})


## The belt: a wound sash or a jewelled girdle.
static func _girdle(b: Dictionary, q: Dictionary, tall: float, inlay: Color, stones: Array) -> void:
	_waist(b, [q.rich, q.rich])
	C.circlet(b, Vector3(0, 0.09, HZ), I, Vector2(0.139, 0.134), tall, q.metal, inlay)
	if not stones.is_empty():
		C.studs(b, Vector3(0, 0.09, HZ), I, Vector2(0.145, 0.14), stones, Vector3(0.02, 0.026, 0.01), q.gem, q.metal)


static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var rich: Color = q.rich
	var metal: Color = q.metal
	if t < 4:
		var low := -0.085 - 0.02 * t
		_alb(b, low, 0.19 + 0.006 * t, [white, white, white.darkened(0.08)], 20.0, {"trim": metal if t >= 2 else accent, "band": 0.011, "folds": 8, "deep": 0.06, "lining": white.darkened(0.35)})
		_front(b, 0.15 + 0.022 * t, 0.07, [accent, accent], metal if t >= 2 else accent.darkened(0.3), {"fringe": metal if t >= 2 else null})
		var badge := _on_front(-0.016 - 0.012 * t, 0.007)
		C.plaque(b, badge.origin, badge.basis, C.cross_line(0.018, 1.3), metal, null, 0.004)
		if t < 2:
			# A rope for a belt.
			_waist(b, [white.darkened(0.04), white])
			for y: float in [0.1, 0.082]:
				C.circlet(b, Vector3(0, y, HZ), I, Vector2(0.139, 0.134), 0.009, Color("c9a870"), null, 20)
			for k in 2:
				C.strip(b, C.fall(Vector3(0.05 + 0.014 * k, 0.09, 0.125), Basis(Vector3.UP, 0.35), 0.13 + 0.03 * k, 0.05), Vector3(0.3, 0, 1), 0.01, [Color("c9a870"), Color("b08a52")], {"bulge": 0.6, "cols": 2})
				C.ball(b, Vector3(0.068 + 0.014 * k, -0.045 - 0.03 * k, 0.175), 0.011, Color("b08a52"), 6)
		else:
			_waist(b, [white.darkened(0.04), white])
			C.circlet(b, Vector3(0, 0.09, HZ), I, Vector2(0.139, 0.134), 0.022, metal, accent)
			C.gem(b, Vector3(0, 0.09, 0.124), I, Vector3(0.03, 0.03, 0.014), q.gem, metal)
			for s: float in [-1.0, 1.0]:
				_sash(b, s * 36.0, 0.15 + 0.01 * t, low, 0.19 + 0.006 * t, 0.036, [white, white], {"trim": metal, "edge": 0.006, "fringe": metal, "cols": 2})
		return
	if t < 7:
		_alb(b, -0.17, 0.198, [accent.darkened(0.25), accent, accent], 26.0, {"trim": metal, "band": 0.01, "steps": 3, "slim": 0.9})
		_alb(b, -0.125, 0.208, [white, white, white.darkened(0.05)], 19.0, {"trim": metal, "band": 0.012, "lining": q.lining, "cut": "back", "drop": 0.02})
		_front(b, 0.21 + 0.006 * (t - 4), 0.078, [rich, rich], metal, {"fringe": metal})
		# A broad sash, knotted on one hip.
		_waist(b, [rich, rich])
		C.circlet(b, Vector3(0, 0.09, HZ), I, Vector2(0.139, 0.134), 0.028, metal, rich)
		C.brooch(b, Vector3(0, 0.09, 0.126), I, 0.026, metal, q.gem, 8)
		for k in 2:
			_sash(b, 48.0 + 14.0 * k, 0.185 - 0.035 * k, -0.125, 0.208, 0.044, [accent, rich], {"trim": metal, "edge": 0.006, "fringe": metal, "cols": 2})
		C.gem(b, Vector3(0.116, 0.09, 0.072), Basis(Vector3.UP, 0.95), Vector3(0.026, 0.03, 0.014), q.gem, metal)
		return
	if t < 10:
		var field: Color = accent if t < 9 else white
		var cross: Color = white if t < 9 else rich
		_alb(b, -0.19, 0.222, [white, white, white.darkened(0.05)], 22.0, {"trim": metal, "band": 0.014, "line": [accent, 0.018], "lining": q.lining})
		# The chasuble's skirts: a long tongue before and behind, short wings at the hips.
		for s: float in [-1.0, 1.0]:
			C.petal(b, Vector3(s * 0.118, 0.085, 0.0), C.down(Basis(Vector3.UP, s * 1.45) * Basis(Vector3.RIGHT, -0.36)), 0.17, 0.17, "tongue", [field, field], metal, {"edge": 0.01, "lean": 0.02, "bulge": 0.2})
		if t < 9:
			C.petal(b, Vector3(0, 0.09, -0.118), C.down(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.34)), 0.27, 0.23, "tongue", [field, field], metal, {"edge": 0.012, "lean": 0.02, "bulge": 0.16})
		_sash(b, 180.0, 0.22, -0.19, 0.222, 0.05, [cross, cross], {"trim": metal, "edge": 0.007, "end": "point", "tip": 0.02}, 0.03 if t < 9 else 0.014)
		_front(b, 0.245, 0.094, [field, field], metal, {"end": "round", "tip": 0.03})
		_front(b, 0.205, 0.04, [cross, cross], metal, {"edge": 0.006}, 0.12)
		_girdle(b, q, 0.022, accent, [-52.0, 52.0])
		C.brooch(b, Vector3(0, 0.09, 0.127), I, 0.03, metal, q.gem, 8, accent)
		return
	match t:
		10:
			_alb(b, -0.2, 0.235, [white, white, white.darkened(0.05)], 20.0, {"trim": metal, "band": 0.015, "line": [accent, 0.02], "lining": q.lining})
			_front(b, 0.255, 0.092, [rich, rich], metal, {"end": "point", "tip": 0.03})
			var badge := _on_front(-0.055)
			C.plaque(b, badge.origin, badge.basis, C.cross_line(0.026, 1.3), metal, null, 0.006)
			for s: float in [-1.0, 1.0]:
				_sash(b, s * 38.0, 0.23, -0.2, 0.235, 0.056, [white, white], {"trim": metal, "edge": 0.008, "fringe": metal, "gems": [q.gem, metal, Vector3(0.015, 0.019, 0.007), 2]})
			_girdle(b, q, 0.024, accent, [-60.0, -32.0, 32.0, 60.0])
			C.brooch(b, Vector3(0, 0.09, 0.127), I, 0.034, metal, q.gem, 10, accent)
		11:
			_alb(b, -0.2, 0.232, [white, white, white.darkened(0.05)], 22.0, {"trim": metal, "band": 0.014, "deep": 0.035, "lining": q.lining})
			# Square panels of the dalmatic all round, slit between.
			for k in 5:
				var deg := 180.0 + (k - 2) * 56.0
				var a := deg_to_rad(deg)
				C.petal(b, Vector3(sin(a) * 0.121, 0.082, cos(a) * 0.111 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.46)), 0.235 if k == 2 else 0.215, 0.15, "flare", [rich, rich], metal, {"edge": 0.013, "bulge": 0.14, "lean": 0.02})
			_front(b, 0.24, 0.105, [rich, rich], metal, {"edge": 0.013, "fringe": q.pale})
			var badge := _on_front(-0.045)
			C.plaque(b, badge.origin, badge.basis, C.cross_line(0.034, 1.3), metal, accent, 0.007)
			for s: float in [-1.0, 1.0]:
				for k in 2:
					C.petal(b, Vector3(s * (0.094 + 0.034 * k), 0.08, 0.084 - 0.07 * k), C.down(Basis(Vector3.UP, s * (0.75 + 0.7 * k)) * Basis(Vector3.RIGHT, -0.62)), 0.105, 0.088, "shield", [metal, metal.lightened(0.05)], q.pale, {"edge": 0.009, "bulge": 0.2})
			_girdle(b, q, 0.024, accent, [])
			C.gem(b, Vector3(0, 0.09, 0.129), I, Vector3(0.05, 0.04, 0.02), q.gem, q.pale)
		12:
			_alb(b, -0.21, 0.226, [accent.darkened(0.25), accent, accent], 26.0, {"slim": 0.9, "trim": metal, "band": 0.012, "n": 28, "steps": 3})
			_alb(b, -0.15, 0.238, [white, white, white], 21.0, {"trim": metal, "band": 0.012, "line": [accent, 0.016], "n": 32, "cut": "points", "teeth": 8.0, "drop": 0.03, "folds": 8, "steps": 3, "lining": q.lining})
			# The almond's lower half, before and behind, and its glass drops.
			_front(b, 0.265, func(u: float) -> float: return 0.15 * cos(u * 0.9), [rich, rich], metal, {"end": "point", "tip": 0.045, "edge": 0.012, "bulge": 0.16})
			C.petal(b, Vector3(0, 0.09, -0.12), C.down(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.52)), 0.3, 0.25, "spear", [rich, rich], metal, {"edge": 0.013, "bulge": 0.16, "lean": 0.02})
			C.strip(b, _hang(0.08, 0.126, 0.17), Vector3(0, 0.1, 1), 0.042, [white, white], {"trim": metal, "edge": 0.007, "gems": [q.gem, metal, Vector3(0.019, 0.023, 0.009), 2]})
			_girdle(b, q, 0.022, accent, [-38.0, 38.0])
			C.brooch(b, Vector3(0, 0.09, 0.131), I, 0.034, metal, q.gem, 10, white)
			for deg: float in [-108.0, -72.0, 72.0, 108.0]:
				var a := deg_to_rad(deg)
				C.petal(b, Vector3(sin(a) * 0.136, 0.075, cos(a) * 0.126 + HZ), C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.62)), 0.105, 0.05, "lotus", [q.gem, q.gem2], metal, {"edge": 0.009, "bulge": 0.24})
		13:
			# The train behind, a coat open over ivory in front.
			_alb(b, -0.2, 0.23, [white, white, white.darkened(0.05)], 20.0, {"trim": metal, "band": 0.012, "n": 28, "steps": 3})
			C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.124, 0.114, HZ), Vector4(0.04, 0.156, 0.146, HZ), Vector4(-0.08, 0.215, 0.21, HZ - 0.01), Vector4(-0.2, 0.268, 0.285, HZ - 0.02)], [accent.darkened(0.2), rich, rich, rich], {"from": 42.0, "to": 318.0, "n": 28, "steps": 4, "folds": 7, "deep": 0.05, "cut": func(_f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 3.0), "drop": 0.065, "trim": metal, "band": 0.015, "line": [q.lining, 0.026], "lining": q.lining})
			_front(b, 0.255, 0.098, [q.lining, rich.darkened(0.2)], metal, {"end": "point", "tip": 0.035, "edge": 0.011})
			var badge := _on_front(-0.05, 0.014)
			_sun(b, badge.origin, badge.basis, 0.022, q, 8, 0.024)
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(s * 0.112, 0.09, 0.05), C.down(Basis(Vector3.UP, s * 1.05) * Basis(Vector3.RIGHT, -0.42)), 0.14, 0.12, "shield", [metal.darkened(0.06), metal], q.pale, {"edge": 0.009, "bulge": 0.2})
				C.gem(b, Vector3(s * 0.148, 0.03, 0.084), Basis(Vector3.UP, s * 1.05) * Basis(Vector3.RIGHT, -0.3), Vector3(0.026, 0.034, 0.014), q.gem, q.pale, "drop")
				C.tassel(b, Vector3(s * 0.06, 0.082, 0.112), Basis(Vector3.RIGHT, -0.3), 0.12, accent, metal)
			_girdle(b, q, 0.026, q.lining, [-30.0, 30.0])
			C.brooch(b, Vector3(0, 0.09, 0.129), I, 0.038, metal, q.gem, 12, accent)
		14:
			# A fall of fine pleats, sea green at the foot.
			C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.116, 0.106, HZ), Vector4(0.03, 0.142, 0.132, HZ), Vector4(-0.1, 0.176, 0.168, HZ), Vector4(-0.215, 0.216, 0.21, HZ)], [white, white, white, F.satin((q.plain as Color).lerp(q.accent, 0.55))], {"from": 33.0, "to": 327.0, "n": 44, "steps": 3, "folds": 11, "deep": 0.05, "gather": 0.5, "trim": metal, "band": 0.012, "lining": accent, "inset": 0.014})
			_front(b, 0.27, func(u: float) -> float: return lerpf(0.05, 0.1, u), [accent, accent], metal, {"end": "swallow", "tip": 0.03, "edge": 0.008})
			# A swag of silk over the hips, pinned with pearls.
			for s: float in [-1.0, 1.0]:
				for k in 2:
					C.strip(b, Tailor.curve([Vector3(s * 0.04, 0.092 - 0.012 * k, 0.108), Vector3(s * 0.11, 0.028 - 0.03 * k, 0.106 + 0.01 * k), Vector3(s * 0.165, 0.03 - 0.03 * k, 0.02), Vector3(s * 0.128, 0.09, -0.07)], 4), [Vector3(s * 0.3, 0.3, 1), Vector3(s * 0.7, 0.3, 0.9), Vector3(s, 0.3, 0.1), Vector3(s, 0.3, -0.8)], 0.05, [accent, accent], {"bulge": 0.5, "trim": metal if k == 1 else null, "edge": 0.006})
				for k in 5:
					C.ball(b, Vector3(s * (0.05 + 0.006 * k), 0.062 - 0.026 * k, 0.124 + 0.006 * k), 0.0085 - 0.0006 * k, q.pearl, 6)
			_waist(b, [accent, accent])
			C.circlet(b, Vector3(0, 0.1, HZ), I, Vector2(0.138, 0.134), 0.013, metal, null)
			C.circlet(b, Vector3(0, 0.076, HZ), I, Vector2(0.139, 0.135), 0.008, metal, null)
			C.brooch(b, Vector3(0, 0.09, 0.131), I, 0.032, metal, q.gem, 8, q.pearl)
		15:
			var coral := F.satin(Color("f0663a"))
			var rose := F.satin(Color("d83556"))
			var honey := F.satin(Color("ffbe55"))
			# Dawn from the hem up: three rings of broad flames.
			C.ring(b, Vector3(0, 0, HZ), I, 0.08, Vector2(0.124, 0.114), 9, 0.3, 0.17, "spear", [rose, rose, F.satin(Color("8a2050"))], metal, -21.0, 30.0, 330.0, {"edge": 0.01, "bulge": 0.16, "lean": 0.03}, true)
			C.ring(b, Vector3(0, 0, HZ), I, 0.086, Vector2(0.13, 0.12), 8, 0.225, 0.16, "spear", [honey, coral], metal, -26.0, 24.0, 336.0, {"edge": 0.01, "bulge": 0.18, "lean": 0.03}, true)
			C.ring(b, Vector3(0, 0, HZ), I, 0.09, Vector2(0.134, 0.124), 9, 0.14, 0.13, "spear", [white, F.satin(Color("ffe6b0"))], metal, -32.0, 24.0, 336.0, {"edge": 0.009, "bulge": 0.2, "lean": 0.02}, true)
			_front(b, 0.265, func(u: float) -> float: return lerpf(0.085, 0.11, u), [white, F.satin(Color("ffd98a")), coral], metal, {"end": "point", "tip": 0.04, "edge": 0.011})
			var badge := _on_front(-0.04, 0.014)
			_sun(b, badge.origin, badge.basis, 0.022, q, 10, 0.03)
			_girdle(b, q, 0.024, white, [-58.0, -30.0, 30.0, 58.0])
			_sun(b, Vector3(0, 0.09, 0.129), I, 0.034, q, 10, 0.026)
		16:
			_alb(b, -0.205, 0.242, [accent.darkened(0.15), accent, F.satin(Color("2f6fd0"))], 24.0, {"slim": 0.88, "trim": metal, "band": 0.012, "n": 40, "folds": 8, "steps": 3, "deep": 0.06, "cut": "scallop", "teeth": 8.0, "drop": 0.02, "lining": q.lining})
			_alb(b, -0.125, 0.232, [white, F.satin(Color("cdeaff")), F.satin(Color("7cc4f8"))], 22.0, {"slim": 0.96, "trim": metal, "band": 0.01, "n": 40, "folds": 8, "steps": 3, "deep": 0.07, "cut": "scallop", "teeth": 8.0, "drop": 0.03})
			_alb(b, -0.035, 0.206, [white, white], 26.0, {"trim": metal, "band": 0.009, "n": 40, "folds": 8, "steps": 3, "deep": 0.08, "cut": "scallop", "teeth": 8.0, "drop": 0.026})
			_front(b, 0.255, 0.092, [white, F.satin(Color("a8dcff")), accent], metal, {"end": "round", "tip": 0.035})
			var badge := _on_front(-0.045, 0.014)
			_window(b, badge.origin, badge.basis, 0.01, 0.03, 6, q, 0.008)
			_girdle(b, q, 0.022, white, [])
			_window(b, Vector3(0, 0.09, 0.129), I, 0.012, 0.036, 6, q, 0.01)
			for s: float in [-1.0, 1.0]:
				_ruyi(b, Vector3(s * 0.122, 0.1, 0.04), Basis(Vector3.UP, s * 1.15) * Basis(Vector3.RIGHT, -0.35), 0.11, q.pearl, metal, accent)
		17:
			var mint := F.pearl(Color("a8ecd0"))
			_alb(b, -0.21, 0.245, [q.white, q.white, F.satin(Color("9fe0c4"))], 20.0, {"trim": metal, "band": 0.012, "line": [accent, 0.016], "steps": 3, "lining": accent})
			# Three tiers of long feathers over it.
			C.plumage(b, Vector3.ZERO, I, [[0.02, 0.158, 0.148, 13, 0.165, 0.085], [0.055, 0.146, 0.136, 12, 0.135, 0.08], [0.085, 0.13, 0.12, 11, 0.1, 0.074]], [q.pearl, q.pearl], mint, 28.0, 332.0, 21.0, HZ, 0.03)
			_front(b, 0.27, 0.088, [q.rich, q.rich], metal, {"end": "point", "tip": 0.035})
			var badge := _on_front(-0.055)
			C.plaque(b, badge.origin, badge.basis, C.cross_line(0.026, 1.3), metal, null, 0.006)
			for s: float in [-1.0, 1.0]:
				_sash(b, s * 30.0, 0.25, -0.21, 0.245, 0.044, [q.white, q.white], {"trim": metal, "edge": 0.007, "gems": [q.gem, metal, Vector3(0.014, 0.018, 0.007), 2], "fringe": metal}, 0.034)
			_girdle(b, q, 0.024, q.accent, [-62.0, -34.0, 34.0, 62.0])
			C.brooch(b, Vector3(0, 0.09, 0.129), I, 0.036, metal, q.gem, 12, q.pearl)
		_:
			_alb(b, -0.215, 0.25, [q.ivory, q.ivory, q.ivory], 24.0, {"trim": metal, "band": 0.014, "line": [q.dark, 0.024], "steps": 3, "n": 24, "folds": 6, "lining": q.lining})
			# A lotus turned down over the hips, ivory over gold over wine.
			var gold := F.satin(Color("eda612"))
			C.ring(b, Vector3(0, 0, HZ), I, 0.08, Vector2(0.13, 0.12), 9, 0.235, 0.155, "lotus", [gold, F.satin(Color("ffcf4a"))], metal, -24.0, 26.0, 334.0, {"edge": 0.01, "bulge": 0.22, "lean": 0.045, "rows": 5}, true)
			C.ring(b, Vector3(0, 0, HZ), I, 0.088, Vector2(0.136, 0.126), 8, 0.165, 0.14, "lotus", [F.pearl(Color("fff6e4")), F.pearl(Color("fffaf0"))], metal, -32.0, 26.0, 334.0, {"edge": 0.009, "bulge": 0.24, "lean": 0.04, "rows": 4}, true)
			C.ring(b, Vector3(0, 0, HZ), I, 0.094, Vector2(0.138, 0.128), 9, 0.095, 0.1, "lotus", [q.dark, F.satin(Color("c02a50"))], metal, -40.0, 20.0, 340.0, {"edge": 0.008, "bulge": 0.24, "lean": 0.03, "rows": 3}, true)
			_front(b, 0.285, func(u: float) -> float: return lerpf(0.08, 0.12, u), [white, white], metal, {"end": "point", "tip": 0.045, "edge": 0.012})
			C.strip(b, _hang(0.08, 0.126, 0.185), Vector3(0, 0.1, 1), 0.046, [q.dark, q.dark], {"trim": metal, "edge": 0.007, "end": "point", "tip": 0.02, "gems": [q.gem, metal, Vector3(0.018, 0.024, 0.009), 2]})
			_girdle(b, q, 0.028, q.dark, [-66.0, -40.0, 40.0, 66.0])
			for s: float in [-1.0, 1.0]:
				_kranok(b, Vector3(s * 0.03, 0.09, 0.139), Basis(Vector3.RIGHT, 0.05), 0.085, s * 1.35, metal, s)
			_wheel(b, Vector3(0, 0.09, 0.135), I, 0.04, q, 8)


# --- Head --------------------------------------------------------------------------------

## How far down each side (degrees from its top) a halo behind the crown reaches.
const HALO_OPEN := 122.0
const BROW := Vector3(0, 0.2, 0.004)


## A plate standing on the brow band at [param deg]: the mitre's horns, crowns' leaves.
static func _stand(b: Dictionary, deg: float, h: float, w: float, shape: String, ramp: Array, metal: Color, o := {}, lift := 0.012, tip := 0.0, r := Vector2(0.196, 0.186)) -> Transform3D:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var a := deg_to_rad(deg)
	var basis := tilt * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(tip))
	var at := BROW + tilt * Vector3(sin(a) * r.x, lift, cos(a) * r.y)
	var set := {"both": true, "edge": 0.009, "bulge": 0.14}
	set.merge(o, true)
	C.petal(b, at, basis, h, w, shape, ramp, metal, set)
	return Transform3D(basis, at)


static func _band(b: Dictionary, q: Dictionary, tall: float, inlay: Variant, stones: Array, stone_size := 0.02) -> void:
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	# A taller band grows upward: its lower edge stays off the brow.
	var at := BROW + tilt * Vector3(0, tall * 0.5 - 0.005, 0)
	C.circlet(b, at, tilt, Vector2(0.19, 0.18), tall, q.metal, inlay, 24)
	if not stones.is_empty():
		C.studs(b, at, tilt, Vector2(0.196, 0.186), stones, Vector3(stone_size, stone_size * 1.2, stone_size * 0.5), q.gem, q.metal)


## The lappets hanging behind the ears.
static func _lappets(b: Dictionary, q: Dictionary, long: float, width: float, ramp: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, PI - s * 0.95)
		C.strip(b, C.fall(BROW + Vector3(s * 0.158, -0.012, -0.115), turn * Basis(Vector3.BACK, 0.0), long, 0.045), turn * Vector3(0, 0.1, 1), width, ramp, {"trim": q.metal, "edge": 0.006, "fringe": q.metal, "cols": 2})


static func _head(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var rich: Color = q.rich
	var metal: Color = q.metal
	var pale: Color = q.pale
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	# The haloes ride high behind the crown, arches open below (HALO_OPEN down each side): in
	# play the camera is behind the hero, and a whole ring crossed the hair at the nape.
	var halo := Vector3(0, 0.335, -0.2)
	var back := Basis(Vector3.RIGHT, -0.06).scaled(Vector3.ONE * 0.86)
	if t < 2:
		C.robe(b, BROW, tilt, [Vector4(0.018, 0.184, 0.174, 0), Vector4(0.0, 0.194, 0.184, 0), Vector4(-0.018, 0.186, 0.176, 0)], [white, white, white.darkened(0.1)], {"n": 26, "steps": 3})
		C.plaque(b, BROW + tilt * Vector3(0, 0.006, 0.19), tilt, C.cross_line(0.022 + 0.004 * t, 1.25), metal, null, 0.005)
		if t == 1:
			for s: float in [-1.0, 1.0]:
				C.strip(b, C.fall(BROW + Vector3(s * 0.05, -0.02, -0.18), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * -0.2), 0.11, 0.03), Vector3(0, 0.1, -1), 0.028, [white, white.darkened(0.1)], {"cols": 2})
		return
	if t < 4:
		_band(b, q, 0.013, null, [])
		if t == 3:
			_stand(b, -34.0, 0.062, 0.06, "lotus", [metal, pale], metal, {"edge": 0.006})
			_stand(b, 34.0, 0.062, 0.06, "lotus", [metal, pale], metal, {"edge": 0.006})
		C.plaque(b, BROW + tilt * Vector3(0, 0.03, 0.194), tilt, C.cross_line(0.034 + 0.003 * t, 1.1), metal, accent, 0.007)
		C.gem(b, BROW + tilt * Vector3(0, 0.03, 0.202), tilt, Vector3(0.022, 0.022, 0.011), q.gem, metal)
		return
	if t < 7:
		# A low mitre split over the hair, its two horns before and behind.
		_band(b, q, 0.017, accent, [-40.0, 40.0])
		_lappets(b, q, 0.17, 0.042, [rich, rich])
		var h := 0.13 + 0.014 * (t - 4)
		var x := _stand(b, 0.0, h, 0.15, "lancet", [white, white], metal, {"back": white, "lean": -0.02})
		C.strip(b, C.fall(x * Vector3(0, h * 0.84, 0.021), x.basis, h * 0.82, 0.0), x.basis.z, 0.034, [rich, rich], {"trim": metal, "edge": 0.005, "cols": 2})
		C.brooch(b, x * Vector3(0, h * 0.4, 0.024), x.basis, 0.024, metal, q.gem, 8)
		_stand(b, 180.0, h * 0.8, 0.14, "lancet", [accent, accent], metal, {"back": accent}, 0.012, 0.0, Vector2(0.19, 0.186))
		return
	if t < 10:
		# The dean's mitre: a taller horn between two folded wings of gold, a ring of light.
		_band(b, q, 0.019, accent, [-58.0, -30.0, 30.0, 58.0])
		_lappets(b, q, 0.2, 0.046, [rich, rich])
		var h := 0.17 + 0.012 * (t - 7)
		var x := _stand(b, 0.0, h, 0.16, "lancet", [white, white], metal, {"back": white, "lean": -0.03})
		C.plaque(b, x * Vector3(0, h * 0.42, 0.026), x.basis, C.cross_line(0.044, 1.3), metal, accent, 0.008)
		C.gem(b, x * Vector3(0, h * 0.42, 0.036), x.basis, Vector3(0.026, 0.026, 0.013), q.gem, metal)
		for s: float in [-1.0, 1.0]:
			_stand(b, s * 42.0, h * 0.62, 0.11, "leaf", [metal, pale], metal, {"sway": s * 0.03, "edge": 0.007})
			if t >= 8:
				_stand(b, s * 74.0, h * 0.48, 0.1, "leaf", [metal, pale], metal, {"sway": s * 0.03, "edge": 0.007})
		if t == 9:
			C.hoop(b, halo, back, 0.262, 0.008, metal, -HALO_OPEN, HALO_OPEN, 22)
			for k in 12:
				if k in [5, 6, 7]:
					continue
				C.beam(b, halo, back, TAU * k / 12.0, 0.27, (0.075 if k % 2 == 0 else 0.05) * _low(TAU * k / 12.0), 0.044, metal if k % 2 == 0 else pale)
		return
	match t:
		10:
			# The bishop's mitre: one great horn, jewelled, and a plain ring of light.
			_band(b, q, 0.022, accent, [-66.0, -38.0, 38.0, 66.0])
			_lappets(b, q, 0.22, 0.05, [rich, rich])
			var x := _stand(b, 0.0, 0.25, 0.2, "lancet", [rich, rich], metal, {"back": q.accent, "lean": -0.05, "edge": 0.013, "bulge": 0.2, "rows": 8})
			C.strip(b, C.fall(x * Vector3(0, 0.205, 0.0), x.basis, 0.2, 0.0).map(func(p: Vector3) -> Vector3:
				var u: float = clampf((x.affine_inverse() * p).y / 0.25, 0.0, 1.0)
				return p + x.basis * Vector3(0, 0, -0.05 * u * u + 0.2 * 0.2 * sin(PI * minf(0.14 + u * 0.86, 1.0)) + 0.002)), x.basis.z, 0.046, [white, white], {"trim": metal, "edge": 0.007, "cols": 2})
			C.plaque(b, x * Vector3(0, 0.1, 0.042), x.basis, C.cross_line(0.05, 1.3), metal, null, 0.009)
			C.gem(b, x * Vector3(0, 0.1, 0.053), x.basis, Vector3(0.034, 0.034, 0.016), q.gem, metal)
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 50.0, 0.12, 0.12, "lotus", [metal, pale], metal, {"edge": 0.008})
				C.gem(b, _on_stand(s * 50.0, 0.052), _face(s * 50.0), Vector3(0.028, 0.036, 0.014), q.gem, metal, "drop")
			_stand(b, 180.0, 0.17, 0.18, "lancet", [rich, rich], metal, {"back": q.accent, "edge": 0.012}, 0.012, 0.0, Vector2(0.19, 0.186))
			C.hoop(b, halo, back, 0.27, 0.011, metal, -HALO_OPEN, HALO_OPEN, 24)
			C.hoop(b, halo, back, 0.3, 0.004, pale, -HALO_OPEN, HALO_OPEN, 24)
			for k in 8:
				if k in [3, 4, 5]:
					continue
				var a := TAU * k / 8.0
				C.gem(b, halo + back * Vector3(sin(a) * 0.27, cos(a) * 0.27, 0.008), back * Basis(Vector3.BACK, -a), Vector3(0.026, 0.026, 0.012), q.gem if k % 2 == 0 else q.gem2, metal)
		11:
			# Silver wings swept up from the temples round a sapphire.
			_band(b, q, 0.022, accent, [-34.0, 34.0])
			for s: float in [-1.0, 1.0]:
				var out := Basis(Vector3.UP, 0.62 if s > 0.0 else PI - 0.62)
				C.wing(b, Vector3(s * 0.172, 0.212, 0.07), out, 0.25, 5, [metal, metal], pale, 80.0, 22.0, 0.27)
				C.brooch(b, Vector3(s * 0.186, 0.222, 0.086), Basis(Vector3.UP, s * 0.85), 0.034, pale, q.gem, 8, accent)
			var x := _stand(b, 0.0, 0.2, 0.13, "lotus", [rich, rich], metal, {"back": metal, "lean": -0.03, "edge": 0.011})
			C.plaque(b, x * Vector3(0, 0.092, 0.022), x.basis, C.cross_line(0.042, 1.3), pale, null, 0.008)
			C.gem(b, x * Vector3(0, 0.092, 0.032), x.basis, Vector3(0.03, 0.03, 0.015), q.gem, pale)
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 27.0, 0.12, 0.09, "lotus", [metal, metal], pale, {"edge": 0.007})
			_lappets(b, q, 0.2, 0.046, [rich, rich])
		12:
			# The crown of stained glass, open from ear to ear behind the hair in front.
			_band(b, q, 0.02, accent, [-62.0, -40.0, 40.0, 62.0])
			var c := Vector3(0, 0.2, -0.035)
			var lean := Basis(Vector3.RIGHT, -0.16)
			_window(b, c, lean, 0.205, 0.3, 9, q, 0.05, true, -99.0, 99.0, 0.01)
			C.hoop(b, c, lean, 0.203, 0.012, metal, -102.0, 102.0, 24)
			for k in 10:
				var a := deg_to_rad(-99.0 + 22.0 * k)
				C.ball(b, c + lean * Vector3(sin(a) * 0.314, cos(a) * 0.314, 0.0), 0.0125, pale, 6)
			C.plaque(b, c + lean * Vector3(0, 0.395, 0), lean, C.cross_line(0.046, 1.3), metal, null, 0.009, 0.8, true)
			C.gem(b, c + lean * Vector3(0, 0.395, 0.012), lean, Vector3(0.028, 0.028, 0.013), q.gem, metal)
			var x := _stand(b, 0.0, 0.12, 0.13, "lotus", [rich, rich], metal, {"back": metal, "edge": 0.01})
			C.gem(b, x * Vector3(0, 0.054, 0.02), x.basis, Vector3(0.036, 0.046, 0.018), q.gem, metal, "drop")
			_lappets(b, q, 0.23, 0.052, [rich, rich])
		13:
			# Three storeys of gold over violet, and a wheel of beams hung with stones.
			_band(b, q, 0.024, q.lining, [-70.0, -46.0, -23.0, 23.0, 46.0, 70.0])
			var x := _stand(b, 0.0, 0.26, 0.17, "lancet", [q.accent, rich], metal, {"back": q.accent, "lean": -0.05, "edge": 0.013, "bulge": 0.2, "rows": 8})
			_sun(b, x * Vector3(0, 0.12, 0.032), x.basis, 0.028, q, 10, 0.03)
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 40.0, 0.185, 0.13, "lancet", [q.accent, rich], metal, {"back": q.accent, "lean": -0.03, "sway": s * 0.02, "edge": 0.011})
				C.gem(b, _on_stand(s * 40.0, 0.078), _face(s * 40.0), Vector3(0.03, 0.044, 0.015), q.gem, metal, "drop")
				_stand(b, s * 78.0, 0.13, 0.11, "lancet", [q.accent, rich], metal, {"back": q.accent, "sway": s * 0.03, "edge": 0.01})
			_lappets(b, q, 0.24, 0.054, [q.lining, rich])
			C.hoop(b, halo, back, 0.268, 0.012, metal, -HALO_OPEN, HALO_OPEN, 24)
			for k in 16:
				if k in [6, 7, 8, 9, 10]:
					continue
				var great := k % 2 == 0
				C.beam(b, halo, back, TAU * k / 16.0, 0.276, (0.135 if great else 0.08) * _low(TAU * k / 16.0), 0.062 if great else 0.044, metal if great else pale)
			for k in 8:
				if k in [3, 4, 5]:
					continue
				var a := TAU * k / 8.0
				C.gem(b, halo + back * Vector3(sin(a) * 0.268, cos(a) * 0.268, 0.01), back * Basis(Vector3.BACK, -a), Vector3(0.03, 0.03, 0.014), q.gem, metal)
		14:
			# A diadem of three lilies, and a veil drawn over the back of the hair.
			_band(b, q, 0.015, null, [])
			var x := _stand(b, 0.0, 0.17, 0.09, "leaf", [metal, pale], metal, {"edge": 0.007, "lean": -0.02})
			C.gem(b, x * Vector3(0, 0.062, 0.016), x.basis, Vector3(0.034, 0.05, 0.018), q.gem, metal, "drop")
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 17.0, 0.12, 0.07, "leaf", [metal, pale], metal, {"edge": 0.006, "sway": s * 0.035})
				_stand(b, s * 40.0, 0.088, 0.066, "leaf", [metal, pale], metal, {"edge": 0.006, "sway": s * 0.03})
				for k in 4:
					C.ball(b, BROW + tilt * (Basis(Vector3.UP, s * (0.95 + 0.2 * k)) * Vector3(0, 0.022, 0.196)), 0.012, q.pearl, 6)
			C.robe(b, Vector3(0, 0, -0.006), I, [Vector4(0.352, 0.09, 0.09, -0.045), Vector4(0.298, 0.186, 0.176, -0.036), Vector4(0.16, 0.22, 0.212, -0.024), Vector4(0.02, 0.222, 0.206, -0.03), Vector4(-0.13, 0.25, 0.225, -0.05)], [white, white, F.satin((q.plain as Color).lerp(q.accent, 0.25)), F.satin((q.plain as Color).lerp(q.accent, 0.6))], {"from": 100.0, "to": 260.0, "n": 30, "steps": 6, "folds": 7, "deep": 0.05, "gather": 0.1, "trim": metal, "band": 0.009, "cut": "tails", "drop": 0.05})
			C.hoop(b, Vector3(0, 0.33, -0.16), Basis(Vector3.RIGHT, -0.25), 0.19, 0.0095, metal, -124.0, 124.0, 28, true)
			C.hoop(b, Vector3(0, 0.33, -0.16), Basis(Vector3.RIGHT, -0.25), 0.226, 0.006, pale, -114.0, 114.0, 28, true)
			for k in 7:
				var a := deg_to_rad((k - 3) * 30.0)
				C.ball(b, Vector3(0, 0.33, -0.16) + Basis(Vector3.RIGHT, -0.25) * Vector3(sin(a) * 0.226, cos(a) * 0.226, 0), 0.015 if k != 3 else 0.02, q.pearl, 7)
		15:
			# Sunrise: broad beams fanned over the hair out of a half disc of gold.
			_band(b, q, 0.022, white, [-68.0, -44.0, 44.0, 68.0])
			var c := Vector3(0, 0.205, -0.02)
			var lean := Basis(Vector3.RIGHT, -0.12)
			for k in 13:
				var a := deg_to_rad(-96.0 + 16.0 * k)
				var great := k % 2 == 0
				C.beam(b, c, lean, a, 0.2, 0.2 - 0.045 * absf(sin(a)) if great else 0.12, 0.074 if great else 0.054, metal if great else pale, F.metal(Color("f0703a")) if great else null)
			C.hoop(b, c, lean, 0.205, 0.014, metal, -100.0, 100.0, 26)
			for k in 6:
				var a := deg_to_rad(-80.0 + 32.0 * k)
				C.gem(b, c + lean * Vector3(sin(a) * 0.205, cos(a) * 0.205, 0.01), lean * Basis(Vector3.BACK, -a), Vector3(0.026, 0.03, 0.013), q.gem, metal)
			var x := _stand(b, 0.0, 0.05, 0.05, "lotus", [metal, metal], metal, {"edge": 0.005, "rows": 4})
			_sun(b, x * Vector3(0, 0.032, 0.012), x.basis, 0.038, q, 12, 0.036)
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 24.0, 0.085, 0.085, "lotus", [white, white], metal, {"edge": 0.008, "back": metal})
		16:
			# Cloud and crystal round the brow, the rainbow window behind the head.
			_band(b, q, 0.018, white, [])
			for s: float in [-1.0, 1.0]:
				for d in [[0.15, 0.225, 0.115, 0.04], [0.185, 0.225, 0.06, 0.05], [0.196, 0.235, -0.005, 0.042]]:
					C.ball(b, Vector3(s * d[0], d[1], d[2]), d[3], q.pearl, 9)
				var pts := []
				for k in 9:
					var a := 0.4 + k * 0.7
					var r: float = 0.05 * (1.0 - 0.1 * k)
					pts.append(Vector2(s * sin(a) * r, cos(a) * r))
				C.scroll(b, Vector3(s * 0.222, 0.225, 0.08), Basis(Vector3.UP, s * 0.95), pts, 0.0068, metal, true, 1, 4)
			for k in 5:
				var deg := (k - 2) * 21.0
				var high := 0.2 - 0.045 * absf(k - 2.0)
				var x := _stand(b, deg, high, 0.07, "spear", [q.glass[(k + 3) % 6], (q.glass[(k + 3) % 6] as Color).lightened(0.35)], metal, {"edge": 0.007, "bulge": 0.34, "back": metal})
				if k == 2:
					_window(b, x * Vector3(0, 0.03, 0.026), x.basis, 0.011, 0.03, 6, q, 0.008)
			_window(b, halo, back, 0.215, 0.3, 8, q, 0.03, true, -120.0, 120.0, 0.009)
			C.hoop(b, halo, back, 0.21, 0.01, metal, -HALO_OPEN, HALO_OPEN, 22)
			for k in 12:
				if k in [5, 6, 7]:
					continue
				C.beam(b, halo, back, TAU * k / 12.0, 0.305, 0.075 * _low(TAU * k / 12.0), 0.034, metal)
		17:
			# Six small wings of pearl folded round the brow, two rings of light.
			_band(b, q, 0.02, q.accent, [-50.0, 50.0])
			var mint := F.pearl(Color("bff0dc"))
			for s: float in [-1.0, 1.0]:
				var out := Basis(Vector3.UP, 0.55 if s > 0.0 else PI - 0.55)
				C.wing(b, Vector3(s * 0.165, 0.215, 0.085), out, 0.29, 5, [q.pearl, q.pearl], mint, 88.0, 40.0, 0.27)
				C.wing(b, Vector3(s * 0.19, 0.2, 0.02), Basis(Vector3.UP, 0.9 if s > 0.0 else PI - 0.9), 0.2, 4, [q.pearl, q.pearl], mint, 46.0, -8.0, 0.3, false)
				C.brooch(b, Vector3(s * 0.178, 0.222, 0.1), Basis(Vector3.UP, s * 0.85), 0.034, metal, q.gem, 10, q.pearl)
			var x := _stand(b, 0.0, 0.19, 0.12, "lotus", [q.pearl, q.pearl], metal, {"back": metal, "edge": 0.01, "lean": -0.02})
			C.plaque(b, x * Vector3(0, 0.1, 0.02), x.basis, C.cross_line(0.038, 1.35), metal, null, 0.007)
			C.gem(b, x * Vector3(0, 0.1, 0.03), x.basis, Vector3(0.03, 0.03, 0.015), q.gem, metal)
			for s: float in [-1.0, 1.0]:
				_stand(b, s * 25.0, 0.115, 0.08, "lotus", [q.pearl, q.pearl], metal, {"edge": 0.007, "back": metal})
			C.hoop(b, halo, back, 0.25, 0.012, metal, -HALO_OPEN, HALO_OPEN, 24)
			for k in 12:
				if k in [5, 6, 7]:
					continue
				var a := TAU * k / 12.0
				if k % 3 == 0:
					C.gem(b, halo + back * Vector3(sin(a) * 0.25, cos(a) * 0.25, 0.006), back * Basis(Vector3.BACK, -a), Vector3(0.044, 0.056, 0.02), q.gem, metal)
					C.beam(b, halo, back, a, 0.28, 0.11 * _low(a), 0.055, metal)
				else:
					C.petal(b, halo + back * Vector3(sin(a) * 0.256, cos(a) * 0.256, 0), back * Basis(Vector3.BACK, -a), 0.07, 0.056, "lotus", [q.pearl, q.pearl], metal, {"both": true, "back": q.pearl, "rows": 4, "edge": 0.006})
		_:
			_brahma_crown(b, q, halo, back)


## What is left of a halo's beam at [param a] round from the top: short towards the nape.
static func _low(a: float) -> float:
	return lerpf(1.0, 0.36, smoothstep(0.1, 0.8, -cos(a)))


## A spot and a frame on a plate standing at [param deg], [param y] up it.
static func _on_stand(deg: float, y: float) -> Vector3:
	var a := deg_to_rad(deg)
	return BROW + Basis(Vector3.RIGHT, deg_to_rad(-8.0)) * Vector3(sin(a) * 0.212, 0.012 + y, cos(a) * 0.202)


static func _face(deg: float) -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(-8.0)) * Basis(Vector3.UP, deg_to_rad(deg))


## Brahma's crown: storeys of gold lotus under a spire, golden ears, and the wheel of
## light with his other faces looking out of it.
static func _brahma_crown(b: Dictionary, q: Dictionary, halo: Vector3, back: Basis) -> void:
	var metal: Color = q.metal
	var pale: Color = q.pale
	var rich: Color = q.rich
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	_band(b, q, 0.024, q.dark, [-72.0, -48.0, -24.0, 24.0, 48.0, 72.0])
	# The leaves of the brow, tallest in the middle.
	for k in 7:
		var deg := (k - 3) * 25.0
		var h := 0.15 - 0.018 * absf(k - 3.0)
		_stand(b, deg, h, 0.098, "lotus", [q.dark, F.satin(Color("c02a50"))], metal, {"back": metal, "edge": 0.01, "bulge": 0.2, "rows": 5})
		C.gem(b, _on_stand(deg, h * 0.42), _face(deg), Vector3(0.024, 0.034, 0.013), q.gem, metal, "drop", 6)
	# The storeys, narrowing upward behind them.
	var y := 0.285
	for k in 3:
		var r := 0.118 - 0.03 * k
		C.turn(b, Vector3(0, y, -0.02), tilt, [Vector2(r * 0.7, 0.05), Vector2(r * 0.95, 0.026), Vector2(r * 1.08, 0.008), Vector2(r * 1.0, -0.012)], [rich, metal.lightened(0.1), metal, metal.darkened(0.1)], 11)
		C.ring(b, Vector3(0, y + 0.0, -0.02), tilt, 0.004, Vector2(r * 1.02, r * 1.02), 9 - k, 0.05 - 0.007 * k, 0.07 - 0.008 * k, "lotus", [metal.lightened(0.1), F.pearl(Color("ffffff"))], null, 14.0, -180.0, 180.0, {"edge": 0.005, "rows": 3, "bulge": 0.2})
		y += 0.04
	C.turn(b, Vector3(0, y - 0.004, -0.026), tilt, [Vector2(0.0, 0.1), Vector2(0.008, 0.07), Vector2(0.017, 0.044), Vector2(0.013, 0.035), Vector2(0.029, 0.022), Vector2(0.037, 0.008), Vector2(0.028, 0.0)], [pale, metal, metal], 9, 1)
	C.gem(b, Vector3(0, y + 0.018, 0.01), tilt, Vector3(0.026, 0.03, 0.014), q.gem2, metal)
	# Golden flames before the ears.
	for s: float in [-1.0, 1.0]:
		_kranok(b, Vector3(s * 0.2, 0.15, 0.05), Basis(Vector3.UP, s * 0.75), 0.21, s * 0.22, metal, s, q.dark)
		C.tassel(b, Vector3(s * 0.202, 0.145, 0.056), I, 0.085, F.satin(Color("fff2d0")), metal)
	# The wheel: glass, lotus and beams (clear of the wings' upper blades, which cut half of it away).
	halo += Vector3(0, -0.015, -0.07)
	back = back.scaled(Vector3.ONE * 0.88)
	_window(b, halo, back, 0.23, 0.29, 6, q, 0.0, true, -HALO_OPEN, HALO_OPEN, 0.008)
	C.hoop(b, halo, back, 0.227, 0.011, metal, -HALO_OPEN, HALO_OPEN, 24)
	for k in 16:
		if k in [6, 7, 8, 9, 10]:
			continue
		var a := TAU * k / 16.0
		var great := k % 4 == 0
		if k % 2 == 1:
			C.petal(b, halo + back * Vector3(sin(a) * 0.292, cos(a) * 0.292, -0.002), back * Basis(Vector3.BACK, -a), 0.1 * _low(a), 0.092, "lotus", [q.dark, F.satin(Color("c02a50"))], metal, {"both": true, "back": metal, "edge": 0.009, "rows": 4})
		else:
			C.beam(b, halo, back, a, 0.292, (0.14 if great else 0.12) * _low(a), 0.078 if great else 0.06, metal, pale)


# --- Boots, ring, amulet --------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var white: Color = q.white
	var accent: Color = q.accent
	var metal: Color = q.metal
	# Under the long robes the cuffs sit low and close: a raised knee keeps them inside.
	var drop := 0.0 if t < 4 else -0.034
	var mid := Vector3(0, drop, -0.008)
	var wide := 0.063 + 0.0006 * t if t < 4 else 0.0605
	var leg: Color = accent if t != 17 and t != 18 else white
	C.robe(b, mid, I, [Vector4(0.0 - drop * 0.4, 0.056, 0.062, 0), Vector4(-0.035 - drop, 0.058, 0.064, 0), Vector4(-0.076 - drop, 0.052, 0.058, 0)], [leg.darkened(0.12), leg, leg.darkened(0.1)], {"n": 12, "steps": 2})
	if t < 4:
		C.robe(b, mid, I, [Vector4(0.024, wide + 0.006, wide + 0.012, 0), Vector4(0.0, wide, wide + 0.005, 0), Vector4(-0.024, wide - 0.003, wide + 0.003, 0)], [white, white, white.darkened(0.1)], {"n": 12, "steps": 2, "trim": metal if t >= 2 else accent, "band": 0.008})
		return
	# A turned cuff, a pointed greave with a cross, its knee piece.
	C.robe(b, mid, I, [Vector4(-0.02, wide - 0.004, wide + 0.002, 0), Vector4(0.004, wide, wide + 0.005, 0), Vector4(0.024, wide + 0.003, wide + 0.007, 0)], [white, white], {"n": 14, "steps": 2, "trim": metal, "band": 0.008, "lining": accent})
	C.circlet(b, mid + Vector3(0, -0.024, 0), I, Vector2(wide - 0.002, wide + 0.004), 0.007, metal, null, 14)
	if t < 7:
		C.plaque(b, mid + Vector3(0, 0.0, wide + 0.012), I, C.cross_line(0.016, 1.25), metal, null, 0.004)
		return
	var plate: Color = {11: q.metal, 13: q.metal, 16: q.pearl, 17: q.pearl, 18: q.metal}.get(t, white)
	var trim: Color = q.pale if t in [11, 13, 18] else metal
	C.petal(b, mid + Vector3(0, 0.03, wide + 0.006), C.down(Basis(Vector3.RIGHT, 0.06)), 0.092, 0.074, "shield", [plate, plate], trim, {"edge": 0.008, "bulge": 0.3})
	C.gem(b, mid + Vector3(0, 0.004, wide + 0.022), I, Vector3(0.022, 0.028, 0.012), q.gem, metal, "oval", 6)
	if t < 10:
		return
	match t:
		10, 12, 14:
			for s: float in [-1.0, 1.0]:
				C.petal(b, mid + Vector3(s * 0.052, 0.0, 0.034), Basis(Vector3.UP, s * 1.1) * Basis(Vector3.RIGHT, -0.12), 0.05, 0.046, "lotus", [q.rich, q.rich], metal, {"edge": 0.006, "rows": 4})
		11, 17:
			for s: float in [-1.0, 1.0]:
				C.wing(b, mid + Vector3(s * 0.056, -0.012, -0.01), Basis(Vector3.UP, 1.05 if s > 0.0 else PI - 1.05), 0.085, 3, [plate, plate], q.pale if t == 11 else F.pearl(Color("bff0dc")), 70.0, 10.0, 0.36, false)
		13, 15:
			for k in 5:
				C.beam(b, mid + Vector3(0, 0.002, wide + 0.012), I, (k - 2) * 0.5, 0.016, 0.034 - 0.005 * absf(k - 2.0), 0.022, metal if k % 2 == 0 else q.pale)
		16:
			for s: float in [-1.0, 1.0]:
				C.ball(b, mid + Vector3(s * 0.052, 0.006, 0.03), 0.02, q.pearl, 8)
				C.ball(b, mid + Vector3(s * 0.058, 0.004, -0.008), 0.022, q.pearl, 8)
		18:
			for s: float in [-1.0, 1.0]:
				_kranok(b, mid + Vector3(s * 0.056, -0.012, 0.008), Basis(Vector3.UP, s * 1.0), 0.075, s * 0.35, metal, s, q.dark)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	C.hoop(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0048, q.metal, 0.0, 360.0, 12)
	var at := Vector3(0, 0, 0.026)
	if t < 4:
		C.plaque(b, at, I, C.cross_line(0.016 + 0.001 * t, 1.1), q.metal, null, 0.004)
		if t >= 2:
			C.gem(b, at + Vector3(0, 0, 0.005), I, Vector3(0.011, 0.011, 0.006), q.gem, q.metal)
		return
	for k in (0 if t < 7 else 8):
		C.beam(b, at - Vector3(0, 0, 0.001), I, TAU * k / 8.0, 0.014, 0.016 + 0.0006 * t, 0.012, q.metal if k % 2 == 0 else q.pale)
	C.brooch(b, at, I, 0.018 + 0.0004 * t, q.metal, q.gem, 6, q.accent if t >= 7 else null)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	# (The stars' chests bring their cloth further forward.)
	var z := {11: 0.17, 12: 0.196, 7: 0.178, 8: 0.178, 9: 0.178, 15: 0.166, 16: 0.16, 17: 0.158, 18: 0.166, 14: 0.15}.get(t, 0.146 if t >= 10 else 0.138) as float
	var y := -0.05 if t >= 7 else -0.03
	StarGearArt._line(b, [Vector3(-0.07, 0.1, 0.064), Vector3(-0.05, 0.034, z - 0.014), Vector3(0, y + 0.02, z), Vector3(0.05, 0.034, z - 0.014), Vector3(0.07, 0.1, 0.064)], 0.0036, metal)
	var at := Vector3(0, y, z)
	var r := 0.02 + 0.0005 * t
	if t < 4:
		C.plaque(b, at, I, C.cross_line(r, 1.3), metal, null, 0.005)
		if t >= 2:
			C.gem(b, at + Vector3(0, 0, 0.007), I, Vector3(0.013, 0.013, 0.007), q.gem, metal)
		return
	if t >= 13:
		for k in 8:
			C.beam(b, at, I, TAU * k / 8.0, r * 0.9, r * (0.8 if k % 2 == 0 else 0.5), r * 0.5, metal if k % 2 == 0 else q.pale)
	C.brooch(b, at, I, r, metal, q.gem, 8, q.accent if t >= 7 else null)
	C.gem(b, at - Vector3(0, r + 0.013, 0), I, Vector3(0.012, 0.018, 0.008), q.gem2 if t >= 10 else q.gem, metal, "drop", 6)
