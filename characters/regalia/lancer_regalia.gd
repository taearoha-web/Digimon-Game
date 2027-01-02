extends RefCounted
## The lancer's outfits: the dragon knight. A scout's hide, one guard and a marigold scarf
## grow into a coat of dragon scale under swept plate, a dragon's skull worn over the brow
## with the face and the hair free, finned shoulders and long pennon tails. Every star is
## another dragon: the green wyvern with its wing on either shoulder, the frost serpent's
## fans, the golden sun dragon, the night dragon under a cloak of wings; the gods' naga
## under his hood, the Thunder Dragon forged of bolts, the sky's antlered cloud dragon,
## heaven's pearl one in its halo, and Indra's own knight among the claws of the vajra.
## Drawn by Regalia for every tier, in ChibiGear's bone frames.
## The outfit has shoes of its own (the part "shoe"), worn on the Foot bones.
const SHOES := true
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")

const TEAL := Color("127684")
const YELLOW := Color("dc981c")
const LEATHER := Color("7a4c2c")


## The rank's colours: plate and low (the two metals), trim, scale (the mail), web (the
## fins' skin), tail (the pennons) and shade (their far end), coat and deep (the second
## cloth and the lining), gem (the light), jewel (the set stones), and the dragon's own
## hide, belly, horn, fin and tip.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var g := K.grade(rank)
	var q := {"g": g, "plate": Color("9aa8b8"), "low": Color("2a5a6c"), "trim": Color("cf8a30"), "scale": TEAL, "web": Color("e09a24"), "tail": YELLOW, "shade": Color("b4541c"), "coat": Color("17404e"), "deep": Color("0c2630"), "gem": Color("ffd84a"), "jewel": Color("ffb43a"), "dark": Color("26303c"), "bolt": false}
	if rank >= Regalia.PLAIN:
		q.plate = [Color("8a6038"), Color("7d848e"), Color("858f9c"), Color("8f9bab"), Color("97a5b6"), Color("9aaabd"), Color("8ea4c8"), Color("a6b2c0"), Color("40607a"), Color("a9b8ca")][g]
		q.trim = [Color("9a6a34"), Color("9a6a34"), Color("a8702e"), Color("b87c2e"), Color("cf8a30"), Color("cf8a30"), Color("cf8a30"), Color("cf8a30"), Color("d48a34"), Color("d48e34")][g]
		q.scale = [Color("4f7470"), Color("3c7274"), Color("22707a"), TEAL, TEAL, TEAL, Color("17709a"), Color("127c8c"), Color("0e5c6c"), Color("1486a0")][g]
	match rank:
		Regalia.STAR + 0:
			q.plate = Color("1e7a58"); q.low = Color("cc8a32"); q.trim = Color("cf8c34"); q.scale = Color("22946a"); q.web = Color("46c88c"); q.tail = Color("e09a22"); q.shade = Color("1a7a56"); q.coat = Color("0f4a3a"); q.deep = Color("072a22"); q.gem = Color("7dffc0"); q.jewel = Color("1fd68c")
		Regalia.STAR + 1:
			q.plate = Color("a9bcd2"); q.low = Color("2c78b8"); q.trim = Color("e2edf8"); q.scale = Color("3a92cc"); q.web = Color("8edcf4"); q.tail = Color("eef5fb"); q.shade = Color("3a8ed0"); q.coat = Color("1c4a80"); q.deep = Color("0c2448"); q.gem = Color("8ff0ff"); q.jewel = Color("36c8ff")
		Regalia.STAR + 2:
			q.plate = Color("d08e34"); q.low = Color("254a9c"); q.trim = Color("d28e34"); q.scale = Color("2850ac"); q.web = Color("dc5420"); q.tail = Color("d8441c"); q.shade = Color("8c1c1c"); q.coat = Color("16306e"); q.deep = Color("0a1636"); q.gem = Color("ffe07a"); q.jewel = Color("4fd0ff")
		Regalia.STAR + 3:
			q.plate = Color("332a56"); q.low = Color("6a36a4"); q.trim = Color("cc8a36"); q.scale = Color("5636a0"); q.web = Color("b03cc4"); q.tail = Color("c03aa8"); q.shade = Color("35186c"); q.coat = Color("211842"); q.deep = Color("150a30"); q.gem = Color("f29cff"); q.jewel = Color("e070ff"); q.dark = Color("16102a")
		Regalia.DIVINE:
			q.plate = Color("e2ddd2"); q.low = Color("a8243a"); q.trim = Color("d8983a"); q.scale = Color("b02c40"); q.web = Color("d8983a"); q.tail = Color("9c1c30"); q.shade = Color("5c0e20"); q.coat = Color("efe8da"); q.deep = Color("4a0c1a"); q.gem = Color("ffd880"); q.jewel = Color("ff4a5c")
		Regalia.SET:
			q.plate = Color("27408c"); q.low = Color("39539c"); q.trim = Color("e8ac24"); q.scale = Color("2244ac"); q.web = Color("f0c02c"); q.tail = Color("eeb01c"); q.shade = Color("1c3690"); q.coat = Color("142258"); q.deep = Color("0a1030"); q.gem = Color("fff27a"); q.jewel = Color("ffe04a"); q.dark = Color("10183a"); q.bolt = true
		Regalia.SKY:
			q.plate = Color("e6eef4"); q.low = Color("2a88cc"); q.trim = Color("d29638"); q.scale = Color("46a4e0"); q.web = Color("a4e4f0"); q.tail = Color("eaf6fc"); q.shade = Color("36a8d8"); q.coat = Color("2a80c4"); q.deep = Color("124a80"); q.gem = Color("8ff8e4"); q.jewel = Color("2fd4c0"); q.dark = Color("143a5c")
		Regalia.HEAVEN:
			q.plate = Color("f6f0e6"); q.low = Color("1c9474"); q.trim = Color("dca444"); q.scale = Color("f2ead8"); q.web = Color("bff0dc"); q.tail = Color("fff8ea"); q.shade = Color("2fae8c"); q.coat = Color("1a8468"); q.deep = Color("0d5444"); q.gem = Color("7cf6d0"); q.jewel = Color("20c090"); q.dark = Color("12483c")
		Regalia.CHATUR:
			q.plate = Color("2a62e8"); q.low = Color("17369a"); q.trim = Color("dc9a36"); q.scale = Color("2052cc"); q.web = Color("9cc8ff"); q.tail = Color("2a5cdc"); q.shade = Color("0e1c60"); q.coat = Color("eef2fa"); q.deep = Color("0c1a50"); q.gem = Color("c8eeff"); q.jewel = Color("8ad8ff"); q.dark = Color("0e1840")
	for key in ["plate", "low", "trim"]:
		q[key] = GearFinish.metal(q[key])
	q["horn"] = GearFinish.metal(Color("e2b45a")) if g != 11 else GearFinish.metal(Color("dfeefa"))
	q["hide"] = {10: q.plate, 11: q.plate, 12: q.plate, 13: q.low, 14: q.trim, 15: q.low, 17: q.low, 18: GearFinish.pearl(q.plate), 19: q.low}.get(g, q.plate)
	q["belly"] = {10: q.low, 12: q.trim}.get(g, q.trim)
	if g == 18:
		q.plate = GearFinish.pearl(q.plate)
	q["fin"] = GearFinish.feather((q.web as Color).darkened(0.12))
	q["tip"] = GearFinish.feather((q.web as Color).lightened(0.2))
	q.scale = GearFinish.scale(q.scale)
	q.web = GearFinish.satin(q.web)
	q.jewel = GearFinish.gem(q.jewel)
	if g >= 4:
		q.tail = GearFinish.tag(q.tail, GearFinish.BROCADE if g >= 9 else GearFinish.SATIN)
		q.shade = GearFinish.tag(q.shade, GearFinish.BROCADE if g >= 9 else GearFinish.SATIN)
		q.coat = GearFinish.satin(q.coat)
		q.deep = GearFinish.satin(q.deep)
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _pauldron(b, q, side)
		"belt": _belt(b, q)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": _shoe(b, q, side)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- The chest -------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var scale: Color = q.scale
	_tails(b, q)
	if g < 2:
		# A scout's jerkin with a bib of scales.
		var hide := LEATHER.lightened(0.04)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.092, 0.096, 0.086, -0.004), Vector4(0.06, 0.125, 0.107, -0.006), Vector4(0.02, 0.131, 0.113, -0.007), Vector4(-0.04, 0.126, 0.109, -0.007), Vector4(-0.1, 0.131, 0.113, -0.007)], [hide.lightened(0.1), hide.lightened(0.04), hide, hide.darkened(0.08), hide.darkened(0.25)], -180.0, 180.0, 16)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.074, 0.112, 0.1, -0.005), Vector4(0.05, 0.134, 0.117, -0.007), Vector4(-0.03, 0.137, 0.12, -0.007), Vector4(-0.05, 0.136, 0.119, -0.007)], [scale.lightened(0.12), scale, scale.darkened(0.12), LEATHER.darkened(0.3)], -58.0, 58.0, 10, [], func(d: float) -> float: return 0.03 * (1.0 - absf(d) / 58.0))
	else:
		# The coat of scale, its hem under the belt.
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.094, 0.094, 0.083, -0.005), Vector4(0.07, 0.126, 0.108, -0.007), Vector4(0.03, 0.139, 0.12, -0.008), Vector4(-0.02, 0.138, 0.119, -0.008), Vector4(-0.06, 0.13, 0.112, -0.008), Vector4(-0.15, 0.139, 0.12, -0.008)], [scale.lightened(0.1), scale.lightened(0.05), scale, scale.darkened(0.04), scale.darkened(0.12), scale.darkened(0.25)], -180.0, 180.0, 18, [[34.0, 0.02, 24.0, 0.04, 0.005]])
	_scarf(b, q)
	if g < 3:
		# A strap for the spear across it.
		var pts := []
		var cols := []
		var strap := LEATHER.darkened(0.3)
		for i in 8:
			var a: float = deg_to_rad(lerpf(58.0, -58.0, i / 7.0))
			var y := lerpf(0.078, -0.09, i / 7.0)
			var out := Vector3(sin(a), 0, cos(a) * 0.88)
			var way := Vector3(0.01, 0.014, 0)
			pts.append([out * 0.144 - way + Vector3(0, y, -0.007), out * 0.149 + Vector3(0, y, -0.007), out * 0.144 + way + Vector3(0, y, -0.007)])
			cols.append([strap.darkened(0.1), strap.lightened(0.14), strap])
		K.grid(b, pts, cols, Vector3(0, 0, 1))
		K.boss(b, Vector3(0, -0.006, 0.124), Basis.IDENTITY, 0.02, 0.012, trim, 8)
		return
	_breast(b, q)


## The breastplate: a dragon's breastbone swept to a point, a second course under it, and
## each dragon's own mark in the middle.
static func _breast(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var ground := P.wrap(Vector2(0.14, 0.122), 0.0)
	var over := P.wrap(Vector2(0.146, 0.128), 0.0)
	var wing := K.outline([Vector2(0, 0.052), Vector2(0.05, 0.066), Vector2(0.124, 0.058), Vector2(0.13, 0.036), Vector2(0.1, 0.004), Vector2(0.056, -0.034), Vector2(0, -0.09)])
	if g >= 7:
		P.framed(b, ground, P.sized(wing, Vector2(1.1, 1.12)) if g < 9 else P.sized(wing, Vector2(1.14, 1.16)), 0.007, 0.004, trim, q.low, Vector2.ZERO, 0.2)
	P.framed(b, over if g >= 7 else ground, wing if g < 9 else P.sized(wing, Vector2(0.94, 0.86)), 0.0075, 0.007, trim, q.plate if g != 14 else trim.darkened(0.1), Vector2.ZERO, 0.3)
	if g < 9:
		D.mark(b, over.call(Vector3(0, 0.0, 0.012)), Basis(Vector3.RIGHT, -0.04), 0.036 + 0.001 * g, trim.lightened(0.08), q.gem)
		return
	var hub: Vector3 = over.call(Vector3(0, 0.004, 0.012))
	match g:
		15:
			# A great bolt, two at its sides.
			D.strike(b, over.call(Vector3(-0.004, 0.056, 0.016)), Vector3(0, -1, 0), Vector3(0, 0, 1), 0.128, trim, q.gem, 0.07)
			for side in [-1.0, 1.0]:
				D.strike(b, over.call(Vector3(side * 0.06, 0.046, 0.012)), Vector3(side * 0.24, -1, 0.0), over.call(Vector3(side * 0.06, 0, 1)) - over.call(Vector3(side * 0.06, 0, 0)), 0.078, trim, q.gem, 0.07)
		19:
			_cross(b, q, hub, Basis.IDENTITY, 0.07, 1)
		18:
			for side in [-1.0, 1.0]:
				for k in 4:
					P.tress(b, hub + Vector3(side * 0.02, 0.016 - 0.008 * k, -0.002), Vector3(side, 0.5 - 0.34 * k, -0.34).normalized(), Vector3(side * 0.3, 0.1, 1).normalized(), 0.1 - 0.012 * k, 0.034, q.plate, q.plate, 0.2 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.22})
			K.boss(b, hub, Basis.IDENTITY, 0.028, 0.022, GearFinish.pearl(Color("fff6e8")), 12)
			K.arc(b, hub, Basis.IDENTITY, 0.033, 0.008, 0.008, -180.0, 180.0, trim, 16)
			P.stone(b, P.on(hub + Vector3(0, -0.05, -0.002), Basis.IDENTITY), Vector2.ZERO, Vector3(0.012, 0.018, 0.014), q.jewel, trim, "drop")
		14:
			# The gold collar of the old kings, a stone at every point.
			for k in 7:
				var x := (k - 3) * 0.032
				var at := Vector2(x, 0.03 + 0.16 * absf(x) - 0.0)
				P.stone(b, over, at - Vector2(0, 0.018), Vector3(0.011, 0.015, 0.014), q.jewel if k % 2 == 1 else trim, trim, "drop")
			P.stone(b, over, Vector2(0, -0.034), Vector3(0.018, 0.026, 0.024), q.jewel, trim, "kite")
		_:
			# The dragon looks out of the plate, his wings spread to the shoulders.
			for side in [-1.0, 1.0]:
				for k in 2:
					P.tress(b, hub + Vector3(side * 0.02, 0.016 - 0.02 * k, -0.004), Vector3(side, 0.5 - 0.5 * k, -0.34).normalized(), Vector3(side * 0.3, 0.1, 1).normalized(), 0.1 - 0.02 * k, 0.046, q.fin, q.tip, 0.22 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.22})
			P.dragon(b, hub + Vector3(0, 0.0, 0.0), Basis(Vector3.RIGHT, 0.55), 0.044, q, {"grand": 0})


## A crossed vajra: four short claws of gold round a lit stone.
static func _cross(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, s: float, faces := 2) -> void:
	var trim: Color = q.trim
	for k in 4:
		var turn := basis * Basis(Vector3.BACK, PI * 0.5 * k)
		for face in ([1.0] if faces == 1 else [1.0, -1.0]):
			for side in [-1.0, 1.0]:
				P.lock(b, Tailor.curve([at + turn * Vector3(side * 0.08, 0.16, 0.02 * face) * s, at + turn * Vector3(side * 0.25, 0.44, 0.05 * face) * s, at + turn * Vector3(side * 0.22, 0.74, 0.04 * face) * s, at + turn * Vector3(side * 0.03, 1.06, 0.02 * face) * s], 1), 0.17 * s, basis * Vector3(0, 0, face), trim.darkened(0.06), trim.lightened(0.2), {"start": 0.8})
			P.tress(b, at + turn * Vector3(0, 0.1, 0.02 * face) * s, turn.y, basis * Vector3(0, 0, face), 1.2 * s, 0.2 * s, (q.gem as Color).lightened(0.4), q.gem, 0.0, 0.0, {"rows": 3, "glow": true, "belly": 0.4})
	for face in ([0.0] if faces == 1 else [0.0, PI]):
		var ground := P.on(at, basis * Basis(Vector3.UP, face))
		P.stone(b, ground, Vector2.ZERO, Vector3(0.24, 0.24, 0.26) * s, q.jewel, trim)


## The dragon-rider's scarf, wound twice; its ends are the pennons behind. From Lv.70 on
## webbed fins stand up behind the neck.
static func _scarf(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var c: Color = q.tail if g != 18 else q.coat
	if g < 9:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.13, 0.074, 0.07, -0.002), Vector4(0.122, 0.094, 0.089, 0.0), Vector4(0.104, 0.102, 0.097, 0.0), Vector4(0.096, 0.094, 0.089, 0.0), Vector4(0.086, 0.114, 0.107, 0.0), Vector4(0.064, 0.106, 0.1, 0.0)], [c.darkened(0.12), c.lightened(0.14), c, c.darkened(0.3), c.lightened(0.06), c.darkened(0.2)], -180.0, 180.0, 16, [], func(d: float) -> float: return 0.026 * maxf(0.0, 1.0 - absf(d) / 50.0))
	else:
		# A gorget of plate over silk.
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.136, 0.09, 0.084, -0.004), Vector4(0.114, 0.08, 0.075, -0.004), Vector4(0.114, 0.088, 0.083, -0.004), Vector4(0.106, 0.093, 0.087, -0.004), Vector4(0.106, 0.09, 0.084, -0.004), Vector4(0.084, 0.108, 0.097, -0.004), Vector4(0.084, 0.112, 0.101, -0.004), Vector4(0.076, 0.118, 0.106, -0.005), Vector4(0.068, 0.114, 0.102, -0.006)],
			[c, c.darkened(0.25), trim, trim.lightened(0.14), (q.low as Color).lightened(0.08), q.low, trim, trim.lightened(0.14), trim.darkened(0.15)], -180.0, 180.0, 16, [], func(d: float) -> float: return 0.02 * maxf(0.0, 1.0 - absf(d) / 40.0))
	if g < 7:
		return
	var n: int = K.step(g, [[7, 2], [9, 3], [13, 4]])
	var long: float = K.step(g, [[7, 0.12], [9, 0.15], [10, 0.16], [11, 0.19], [12, 0.18], [13, 0.23], [14, 0.0], [15, 0.0], [17, 0.17], [18, 0.0], [19, 0.0]])
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.078, 0.094, -0.074)
		var facing := Vector3(side * -0.45, 0.24, 0.86).normalized()
		if long > 0.0:
			var ribs := []
			for k in n:
				var a := deg_to_rad(lerpf(82.0, 14.0, float(k) / (n - 1)))
				ribs.append([Vector3(side * cos(a), sin(a), -0.42 - 0.12 * cos(a)), long * (1.0 - 0.14 * k)])
			D.web(b, at, facing, ribs, q.web, trim, q.horn, {"r": 0.007, "sag": 0.24})
			continue
		match g:
			14, 18:
				# Leaves of gold flame, or of pearl.
				for k in 4:
					var a := deg_to_rad(76.0 - 25.0 * k)
					P.tress(b, at + Vector3(side * 0.012 * k, 0, 0), Vector3(side * cos(a), sin(a), -0.44).normalized(), facing, 0.19 - 0.022 * k, 0.062, q.low if g == 14 else q.plate, q.low if g == 14 else q.plate, -0.14 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.22, "crease": 0.18})
			15:
				for k in 3:
					var a := deg_to_rad(74.0 - 32.0 * k)
					D.strike(b, at + Vector3(side * 0.02 * k, 0.0, 0), Vector3(side * cos(a), sin(a), -0.4), facing, 0.2 - 0.03 * k, trim, q.gem, 0.05)
			19:
				for k in 3:
					var a := deg_to_rad(74.0 - 30.0 * k)
					P.tress(b, at + Vector3(side * 0.014 * k, 0, 0), Vector3(side * cos(a), sin(a), -0.44).normalized(), facing, 0.24 - 0.034 * k, 0.074, q.plate, q.plate, -0.16 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.2, "crease": 0.2, "taper": 1.0})


## What streams behind: the scarf's ends at first, then long split pennons, a second pair
## spread wider, and for some a wing of leather or a train.
static func _tails(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var tail: Color = q.tail
	var trim: Color = q.trim if g >= 4 else tail.darkened(0.3)
	var ramp := [tail.darkened(0.05), tail, tail.lerp(q.shade, 0.55), q.shade]
	if g == 11 or g == 17 or g == 18:
		ramp = [tail, tail, tail.lerp(q.shade, 0.35), q.shade]
	var lie := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.06)
	var long: float = K.step(g, [[0, 0.2], [1, 0.24], [2, 0.27], [3, 0.3], [4, 0.35], [7, 0.38], [9, 0.42], [11, 0.44], [13, 0.46], [18, 0.47]])
	var wide: float = K.step(g, [[0, 0.08], [2, 0.1], [4, 0.125], [7, 0.14], [9, 0.155], [12, 0.165], [18, 0.175]])
	var pull: float = 0.1 + 0.004 * g
	if g >= 9:
		# The second pair, wider, in the coat's cloth.
		for side in [-1.0, 1.0]:
			var low := [(q.coat as Color).lightened(0.05), q.coat, (q.coat as Color).darkened(0.1)]
			match g:
				13:
					# The night dragon's wings folded for a cloak.
					var ribs := []
					for k in 4:
						var a := deg_to_rad(-88.0 + 24.0 * k)
						ribs.append([Vector3(side * cos(a), sin(a), -0.2 - 0.12 * k), [0.44, 0.44, 0.38, 0.3][k]])
					D.web(b, Vector3(side * 0.1, 0.1, -0.13), Vector3(side * 0.2, 0.1, -1).normalized(), ribs, q.web.darkened(0.45), trim, q.trim, {"r": 0.009, "sag": 0.22, "cup": 0.1, "claw": 0.08, "tip": (q.web as Color).darkened(0.1)})
				12:
					var ribs := []
					for k in 3:
						var a := deg_to_rad(-78.0 + 30.0 * k)
						ribs.append([Vector3(side * cos(a), sin(a), -0.26 - 0.1 * k), [0.36, 0.34, 0.26][k]])
					D.web(b, Vector3(side * 0.1, 0.1, -0.13), Vector3(side * 0.2, 0.1, -1).normalized(), ribs, (q.web as Color).darkened(0.12), trim, q.trim, {"r": 0.009, "sag": 0.2, "cup": 0.1})
				_:
					P.cloth(b, Vector3(side * 0.126, 0.1, -0.104), lie * Basis(Vector3.UP, -side * 0.42) * Basis(Vector3.BACK, -side * 0.24), long * 0.78, 0.07, 0.13, low, trim, {"folds": 1.0, "back": 0.1, "band": 0.011, "line": false, "deep": 0.008, "cut": "point" if g != 18 else "round", "points": 1.0, "cols": 4, "rows": 2, "sway": -0.02 * side})
	for side in ([1.0] if g < 1 else [-1.0, 1.0]):
		var turn := lie * Basis(Vector3.BACK, -side * (0.1 + 0.004 * g))
		P.cloth(b, Vector3(side * (0.05 + 0.001 * g), 0.09, -0.144), turn, long * (1.0 if side > 0.0 or g >= 4 else 0.8), 0.07 + 0.002 * g, wide, ramp, trim, {"folds": 2.0 if g >= 4 else 1.0, "back": pull, "band": 0.009 + 0.0003 * g, "line": g >= 10, "deep": 0.011, "cut": "swallow" if g not in [15, 18] else ("points" if g == 15 else "petal"), "points": 2.0 if g == 15 else 1.0, "cols": 6, "rows": 4 if g >= 10 else 3, "sway": 0.03 * side, "lining": q.deep if g >= 4 else tail.darkened(0.4)})
	if g >= 9 and g not in [14, 19]:
		# Fins down the spine between them.
		for k in 3:
			for side in [-1.0, 1.0]:
				P.tress(b, Vector3(0.0, 0.074 - 0.05 * k, -0.138), Vector3(0, 0.1 - 0.12 * k, -1).normalized(), Vector3(side, 0.0, 0.0), 0.074 - 0.01 * k, 0.05, q.fin, q.tip, -0.4 * side, 0.0, {"rows": 2, "taper": 0.9})
	if g >= 4:
		var ground := P.on(Vector3(0, 0.098, -0.146), Basis(Vector3.UP, PI))
		P.stone(b, ground, Vector2.ZERO, Vector3(0.018, 0.022, 0.018), q.jewel, trim, "drop")
	if g == 17:
		for side in [-1.0, 1.0]:
			P.sash(b, Tailor.curve([Vector3(side * 0.12, 0.12, -0.12), Vector3(side * 0.28, 0.17, -0.2), Vector3(side * 0.4, 0.02, -0.18), Vector3(side * 0.36, -0.16, -0.24), Vector3(side * 0.48, -0.3, -0.2)], 2), [0.04, 0.084, 0.076, 0.06, 0.004], Vector3(side * 0.5, 0.3, 1).normalized(), [Color("f4fbff"), Color("8fd4f4"), Color("e8f8ff")], q.trim, 0.14)


# --- The shoulders ---------------------------------------------------------------

## How the guard with the spear turns an upper arm, undone: the world's right, up and front
## in the bone's own frame.
static func _guard(side: float) -> Basis:
	if side > 0.0:
		return Basis(Vector3(0.56, 0.62, -0.55), Vector3(0.27, 0.48, 0.83), Vector3(0.78, -0.62, 0.1)).orthonormalized()
	return Basis(Vector3(0.32, -0.69, 0.64), Vector3(0.39, 0.72, 0.58), Vector3(-0.86, 0.07, 0.5)).orthonormalized()


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	if g == 0 and side > 0.0:
		return  # the scout wears one shoulder guard, on the spear arm
	var plate: Color = q.plate
	var trim: Color = q.trim
	var scale: Color = q.scale
	# Both hands on the spear carry the arms in across the chest and turn the shoulders with
	# them: the plates are set most of the way back, to stand upright in that guard.
	var rest := Basis(Vector3.RIGHT, -0.36)
	var lean := rest.slerp(_guard(side), 0.62)
	var size: float = K.step(g, [[0, 0.86], [2, 0.96], [4, 1.02], [7, 1.08], [9, 1.12], [10, 1.16], [12, 1.2], [18, 1.24], [19, 1.28]])
	var at := Vector3(side * 0.012, 0.0, 0.0)
	var spot := func(x: float, y: float, z: float) -> Vector3: return at + lean * Vector3(side * x, y, z) * size
	var way := func(x: float, y: float, z: float) -> Vector3: return (lean * Vector3(side * x, y, z)).normalized()
	# Courses of scale down the arm, each cut to points.
	var count: int = K.step(g, [[0, 1], [2, 1], [4, 2], [12, 3]])
	for k in range(count - 1, -1, -1):
		var r := Vector3(0.086 - 0.005 * k, 0.08, 0.088 - 0.005 * k) * size
		var hang := rest.slerp(_guard(side), 0.5 - 0.14 * k)
		P.lame(b, at + hang * Vector3(0, -0.016 - 0.028 * k, 0) * size, hang * Basis(Vector3.UP, side * PI * 0.38), r, 122.0, 36.0, -14.0, [scale.darkened(0.28), scale, scale.lightened(0.06)], trim if g >= 4 else LEATHER.darkened(0.2), {"flare": 0.16, "band": 0.15, "n": 12 if k == count - 1 and g >= 10 else 9, "rows": 2, "cut": "points" if k == count - 1 else "", "points": 3.0, "drop": 12.0 if k == count - 1 else 0.0})
	# The cap: plate swept back to a point over the shoulder.
	P.lame(b, spot.call(0.004, 0.0, 0.0), lean * Basis(Vector3.UP, side * PI * 0.42), Vector3(0.09, 0.08, 0.093) * size, 150.0, 89.0, 12.0, [plate.lightened(0.14), plate.lightened(0.04), plate.darkened(0.1)], trim, {"flare": 0.12, "lift": 0.1 if g >= 4 else 0.0, "band": 0.15, "line": g >= 12, "n": 12, "rows": 3, "cut": "point", "points": 1.0, "drop": 12.0, "ridge": 0.06 if g >= 2 else 0.0})
	if g < 2:
		K.boss(b, spot.call(0.062, 0.052, 0.02), lean * Basis(Vector3.UP, side * 1.1) * Basis(Vector3.RIGHT, -0.7), 0.016, 0.012, trim, 8)
		return
	if g < 7:
		# Fins swept back off the plate.
		for k in K.step(g, [[2, 1], [4, 2], [6, 3]]):
			P.tress(b, spot.call(0.044 + 0.014 * k, 0.05 - 0.016 * k, -0.028), way.call(0.4 + 0.26 * k, 0.9 - 0.4 * k, -0.62), way.call(0.6, 0.2, 0.7), (0.12 + 0.009 * g - 0.02 * k) * size, 0.054 * size, plate, plate.lightened(0.1), -0.2 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.24, "crease": 0.2})
		if g >= 4:
			D.mark(b, spot.call(0.074, 0.03, 0.024), lean * Basis(Vector3.UP, side * 1.0) * Basis(Vector3.RIGHT, -0.4), 0.03 * size, trim.lightened(0.05), q.gem)
		return
	var root: Vector3 = spot.call(0.052, 0.05, -0.034)
	var fan := func(degs: Array, longs: Array, back: float, normal: Vector3, o: Dictionary) -> void:
		var ribs := []
		for k in degs.size():
			var a := deg_to_rad(float(degs[k]))
			ribs.append([lean * Vector3(side * cos(a), sin(a), back), float(longs[k]) * size])
		D.web(b, root, normal, ribs, q.web, trim, q.horn, o)
	match g:
		7, 8:
			fan.call([70.0, 36.0, 4.0], [0.15, 0.15, 0.12], -0.6, way.call(0.4, 0.2, 1.0), {"r": 0.008})
			_head(b, q, spot, lean, side, size, 0.05, 0)
		9:
			fan.call([78.0, 42.0, 8.0], [0.19, 0.19, 0.15], -0.6, way.call(0.4, 0.2, 1.0), {"r": 0.009})
			_head(b, q, spot, lean, side, size, 0.058, 0)
		10:
			# The green wyvern's wing raised over the shoulder.
			fan.call([92.0, 62.0, 30.0, -2.0], [0.27, 0.27, 0.23, 0.16], -0.5, way.call(0.32, 0.16, 1.0), {"r": 0.011, "cup": 0.12, "sag": 0.24, "claw": 0.16})
			D.horn(b, [spot.call(0.04, 0.05, 0.03), spot.call(0.09, 0.1, 0.02), spot.call(0.12, 0.17, -0.02)], 0.02 * size, q.horn, 2, 2)
			P.stone(b, P.on(spot.call(0.066, 0.05, 0.036), lean * Basis(Vector3.UP, side * 0.9) * Basis(Vector3.RIGHT, -0.5)), Vector2.ZERO, Vector3(0.02, 0.026, 0.02) * size, q.jewel, trim, "drop")
		11:
			# The frost serpent's fan, standing like a shell.
			fan.call([96.0, 73.0, 50.0, 27.0, 4.0], [0.16, 0.2, 0.22, 0.21, 0.17], -0.55, way.call(0.26, 0.1, 1.0), {"r": 0.009, "cup": 0.14, "sag": 0.14, "claw": 0.12})
			for k in 3:
				K.boss(b, spot.call(0.056 + 0.022 * k, 0.062 - 0.02 * k, 0.012), lean * Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.4), (0.024 - 0.004 * k) * size, 0.022 * size, GearFinish.pearl(Color("f2f9ff")), 10)
		12:
			# The golden dragon himself, roaring outward, a fire of fins behind him.
			for k in 4:
				var a := deg_to_rad(84.0 - 27.0 * k)
				P.tress(b, spot.call(0.05 + 0.012 * k, 0.05 - 0.012 * k, -0.04), way.call(cos(a), sin(a), -0.44), way.call(0.3, 0.15, 1.0), [0.2, 0.22, 0.19, 0.14][k] * size, 0.074 * size, q.fin, q.tip, -0.26 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.2, "taper": 1.05})
			_head(b, q, spot, lean, side, size, 0.076, 2)
		13:
			# Wings of night, a claw at each crown.
			fan.call([100.0, 74.0, 46.0, 16.0], [0.33, 0.29, 0.25, 0.2], -0.46, way.call(0.3, 0.14, 1.0), {"r": 0.012, "cup": 0.14, "sag": 0.32, "claw": 0.14})
			D.horn(b, [spot.call(0.06, 0.036, 0.034), spot.call(0.118, 0.056, 0.034), spot.call(0.158, 0.104, 0.008), spot.call(0.158, 0.156, -0.03)], 0.023 * size, q.horn, 3, 2)
			P.stone(b, P.on(spot.call(0.07, 0.044, 0.04), lean * Basis(Vector3.UP, side * 0.86) * Basis(Vector3.RIGHT, -0.4)), Vector2.ZERO, Vector3(0.024, 0.024, 0.026) * size, q.jewel, trim)
		14:
			_naga(b, q, spot, lean, side, size)
		15:
			# Three thunderbolts for a wing, leaping outward, clear of the cheek.
			for k in 3:
				var a := deg_to_rad(60.0 - 31.0 * k)
				D.strike(b, spot.call(0.044 + 0.022 * k, 0.05 - 0.016 * k, -0.03 - 0.008 * k), way.call(cos(a), sin(a), -0.6), way.call(0.34, 0.16, 1.0), [0.26, 0.29, 0.23][k] * size, trim, q.gem, 0.07)
			_head(b, q, spot, lean, side, size, 0.066, 1)
		17:
			_head(b, q, spot, lean, side, size, 0.076, 2)
			for k in 2:
				var turn := lean * Basis(Vector3.UP, side * (0.3 + 1.9 * k)) * Basis(Vector3.RIGHT, -0.3)
				F.cloud(b, P.on(spot.call(0.02, 0.0, 0.0) + turn * Vector3(0, 0.01, 0.112) * size, turn, 0.2), 0.076 * size, Color("eef6fc"), Color("9fd0ec"), side * (1.0 if k == 0 else -1.0))
			for k in 3:
				var a := deg_to_rad(72.0 - 30.0 * k)
				P.tress(b, spot.call(0.06, 0.046 - 0.01 * k, -0.046), way.call(cos(a), sin(a), -0.6), way.call(0.3, 0.15, 1.0), (0.2 - 0.02 * k) * size, 0.07 * size, GearFinish.feather(Color("f6fbff")), GearFinish.feather(Color("9fd8f4")), -0.4 * side, 0.06, {"rows": 4, "taper": 0.9})
		18:
			# Wings of pearl feathers from a jade heart.
			for k in 5:
				var a := deg_to_rad(94.0 - 25.0 * k)
				P.tress(b, spot.call(0.05 + 0.008 * k, 0.05 - 0.01 * k, -0.036), way.call(cos(a), sin(a), -0.4), way.call(0.28, 0.15, 1.0), [0.21, 0.25, 0.25, 0.21, 0.16][k] * size, 0.078 * size, q.plate, q.plate, -0.18 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 0.7, "crease": 0.16})
			for k in 3:
				var a := deg_to_rad(82.0 - 34.0 * k)
				P.tress(b, spot.call(0.054 + 0.008 * k, 0.046 - 0.01 * k, -0.022), way.call(cos(a), sin(a), -0.34), way.call(0.28, 0.15, 1.0), 0.13 * size, 0.06 * size, q.low, (q.low as Color).lightened(0.16), -0.16 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.22})
			P.stone(b, P.on(spot.call(0.066, 0.046, 0.034), lean * Basis(Vector3.UP, side * 0.86) * Basis(Vector3.RIGHT, -0.44)), Vector2.ZERO, Vector3(0.03, 0.036, 0.03) * size, q.jewel, trim, "drop")
		19:
			# The vajra stands on the shoulder, lightning in its claws, great blades behind.
			for k in 4:
				var a := deg_to_rad(88.0 - 30.0 * k)
				P.tress(b, spot.call(0.054 + 0.014 * k, 0.05 - 0.014 * k, -0.05), way.call(cos(a), sin(a), -0.36), way.call(0.26, 0.15, 1.0), [0.26, 0.3, 0.26, 0.18][k] * size, 0.09 * size, q.plate if k % 2 == 0 else q.low, q.plate if k % 2 == 0 else q.low, -0.2 * side, -0.05, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 1.0, "crease": 0.22})
			var stand := lean * Basis(Vector3.BACK, -side * 1.02) * Basis(Vector3.RIGHT, -0.2)
			D.vajra(b, spot.call(0.076, 0.056, -0.012), stand, 0.145 * size, trim, q.plate, q.gem)


## A dragon's head on the shoulder, looking out and forward.
static func _head(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float, s: float, grand: int) -> void:
	var look := lean * Basis(Vector3.UP, side * 1.02) * Basis(Vector3.RIGHT, 0.02)
	P.dragon(b, spot.call(0.06, 0.056, 0.012), look, s * size, q, {"grand": grand, "glow": bool(q.bolt), "jaw": 0.46})


## The gods' naga: his gold head comes over the shoulder's edge, seven leaves of flame
## rising behind it for a hood.
static func _naga(b: Dictionary, q: Dictionary, spot: Callable, lean: Basis, side: float, size: float) -> void:
	var trim: Color = q.trim
	for k in 5:
		var a := deg_to_rad(98.0 - 27.0 * k)
		var dir := (lean * Vector3(side * cos(a), sin(a), -0.4)).normalized()
		var facing := (lean * Vector3(side * 0.28, 0.15, 1.0)).normalized()
		var tone: Color = q.low if k % 2 == 0 else trim
		P.tress(b, spot.call(0.046 + 0.01 * k, 0.05 - 0.01 * k, -0.034), dir, facing, [0.2, 0.25, 0.26, 0.21, 0.15][k] * size, [0.074, 0.084, 0.086, 0.078, 0.064][k] * size, tone, tone, (0.34 if k < 2 else -0.3) * side, 0.0, {"rows": 4, "rim": trim if k % 2 == 0 else trim.lightened(0.16), "edge": 0.2, "taper": 0.9, "crease": 0.2})
	P.dragon(b, spot.call(0.056, 0.06, 0.026), lean * Basis(Vector3.UP, side * 0.8) * Basis(Vector3.RIGHT, 0.1), 0.068 * size, {"hide": trim, "belly": trim.lightened(0.12), "horn": q.horn, "fin": GearFinish.metal(Color("b02c40")), "tip": trim, "gem": q.gem}, {"grand": 1, "jaw": 0.4})


# --- The belt --------------------------------------------------------------------

static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var scale: Color = q.scale
	var coat: Color = q.coat if g >= 4 else LEATHER.darkened(0.05)
	var r0 := Vector2(0.133, 0.108)
	# The coat, split in front: short for riding, long for the great ones.
	var tail: float = K.step(g, [[0, 0.085], [2, 0.11], [4, 0.16], [7, 0.18], [9, 0.2], [12, 0.24], [13, 0.31], [14, 0.29], [15, 0.24], [18, 0.31], [19, 0.29]])
	var wide: float = K.step(g, [[0, 0.168], [4, 0.196], [9, 0.212], [12, 0.226], [13, 0.27], [14, 0.21], [15, 0.24], [18, 0.27], [19, 0.262]])
	P.skirt(b, 34.0, 326.0, 0.084, tail, r0, Vector2(wide, wide * 0.9), [coat.darkened(0.2), coat, coat.lightened(0.04)], trim if g >= 2 else coat.darkened(0.35), {"folds": 8.0 if g != 14 else 18.0, "deep": 0.009, "band": 0.01 if g >= 2 else 0.006, "cut": "points" if g in [10, 13, 15] else ("petal" if g == 18 else "round"), "points": 8.0, "cols": 18 if g != 14 else 32, "behind": 0.1 if g < 11 else 0.0, "train": K.step(g, [[0, 0.02], [4, 0.04], [11, 0.075], [14, 0.11], [15, 0.08]]), "rows": 3})
	if g < 12:
		# A girdle of quilted cloth up under the back plate: he bends, and nothing of the shirt shows.
		var quilt: Color = coat.lightened(0.05) if g >= 2 else scale.darkened(0.12)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.19, 0.104, 0.088, -0.012), Vector4(0.162, 0.114, 0.097, -0.012), Vector4(0.15, 0.113, 0.096, -0.012), Vector4(0.126, 0.124, 0.105, -0.011), Vector4(0.114, 0.125, 0.105, -0.01), Vector4(0.08, 0.135, 0.111, -0.008)], [quilt.darkened(0.2), quilt, quilt.darkened(0.2), quilt, quilt.darkened(0.2), quilt.darkened(0.1)], 48.0, 312.0, 20, [])
	# The scale skirt over it, its hem cut to points.
	var hem := func(d: float) -> float: return 0.024 * (1.0 - absf(fposmod((d - 26.0) / 22.0, 1.0) - 0.5) * 2.0)
	var mail: float = K.step(g, [[0, 0.05], [2, 0.07], [4, 0.1], [9, 0.118]])
	if g not in [14]:
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.08, 0.139, 0.114, -0.008), Vector4(0.08 - mail * 0.5, 0.154, 0.128, -0.008), Vector4(0.08 - mail, 0.17, 0.143, -0.008), Vector4(0.08 - mail, 0.173, 0.146, -0.008), Vector4(0.074 - mail, 0.176, 0.149, -0.008), Vector4(0.068 - mail, 0.172, 0.145, -0.008)], [scale.darkened(0.25), scale, scale.lightened(0.06), trim if g >= 2 else LEATHER.darkened(0.2), trim.lightened(0.14) if g >= 2 else LEATHER.darkened(0.1), trim.darkened(0.16) if g >= 2 else LEATHER.darkened(0.3)], 26.0, 334.0, 28, [], hem)
	_hips(b, q)
	# The front: a pennon between two leaves.
	var hang := Basis(Vector3.RIGHT, -0.06)
	var bib: float = K.step(g, [[0, 0.1], [2, 0.13], [4, 0.18], [9, 0.215], [13, 0.235]])
	if g >= 10:
		for side in [-1.0, 1.0]:
			P.cloth(b, Vector3(side * 0.076, 0.078, 0.102), Basis(Vector3.UP, side * 0.54) * hang, bib * 0.82, 0.05, 0.074, [coat, coat.lightened(0.05)], trim, {"folds": 1.0, "deep": 0.003, "back": 0.034, "band": 0.009, "line": false, "cut": "point", "points": 1.0, "cols": 4, "rows": 2})
	P.cloth(b, Vector3(0, 0.08, 0.126), hang, bib, 0.076 if g < 9 else 0.09, 0.094 if g < 9 else 0.112, [(q.tail as Color).darkened(0.05), q.tail, (q.tail as Color).lerp(q.shade, 0.75)], trim if g >= 2 else (q.tail as Color).darkened(0.35), {"folds": 1.0, "deep": 0.003, "back": 0.036, "band": 0.008 if g < 4 else 0.01, "line": g >= 10, "cut": "swallow" if g not in [14, 18] else "point", "points": 1.0, "cols": 6 if g not in [14, 18] else 4, "rows": 3})
	if g == 14:
		# The gold plaques of the court down the front.
		for k in 3:
			P.stone(b, P.on(Vector3(0, 0.022 - 0.056 * k, 0.138 + 0.009 * k), hang), Vector2.ZERO, Vector3(0.018, 0.022, 0.014), q.jewel, trim, "kite")
	elif g >= 4:
		D.mark(b, Vector3(0, 0.08 - bib * 0.5, 0.142 + bib * 0.03), hang * Basis(Vector3.RIGHT, -0.16), 0.028 if g < 9 else 0.034, trim.lightened(0.05), q.gem)
	# The war belt and the dragon that clasps it.
	var strap := LEATHER.darkened(0.25) if g < 9 else GearFinish.tag(q.dark, GearFinish.CLOTH)
	var tall: float = K.step(g, [[0, 0.0], [4, 0.004], [9, 0.009]])
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.112 + tall * 0.4, 0.139, 0.114, -0.008), Vector4(0.106 + tall * 0.4, 0.15, 0.125, -0.008), Vector4(0.1 + tall * 0.3, 0.147, 0.122, -0.008), Vector4(0.1 + tall * 0.3, 0.147, 0.122, -0.008), Vector4(0.072 - tall * 0.5, 0.149, 0.124, -0.008), Vector4(0.072 - tall * 0.5, 0.149, 0.124, -0.008), Vector4(0.066 - tall * 0.6, 0.154, 0.129, -0.008), Vector4(0.058 - tall * 0.6, 0.146, 0.121, -0.008)],
		[trim, trim.lightened(0.12), trim.darkened(0.1), strap.lightened(0.06), strap.darkened(0.1), trim.darkened(0.05), trim.lightened(0.1), trim.darkened(0.2)] if g >= 4 else [strap.darkened(0.1), strap.lightened(0.14), strap, strap, strap, strap, strap.lightened(0.1), strap.darkened(0.25)], -180.0, 180.0, 16)
	if g >= 9:
		for deg in [44.0, 76.0]:
			for side in [-1.0, 1.0]:
				var a: float = deg_to_rad(deg) * side
				P.stone(b, P.on(Vector3(sin(a) * 0.15, 0.086, cos(a) * 0.125 - 0.008), Basis(Vector3.UP, a)), Vector2.ZERO, Vector3(0.011, 0.014, 0.012), q.jewel, trim, "drop")
	if g < 7:
		var ground := P.on(Vector3(0, 0.086, 0.117), Basis.IDENTITY)
		P.framed(b, ground, P.sized(K.outline([Vector2(0, 0.032), Vector2(0.026, 0.026), Vector2(0.044, 0.0), Vector2(0.026, -0.026), Vector2(0, -0.034)]), 0.82 + 0.05 * g), 0.008, 0.009, trim, plate)
		if g >= 3:
			P.stone(b, ground, Vector2.ZERO, Vector3(0.012, 0.017, 0.018), q.jewel, trim, "drop")
	elif g == 19:
		_cross(b, q, Vector3(0, 0.088, 0.13), Basis.IDENTITY, 0.056, 1)
	else:
		for side in [-1.0, 1.0]:
			P.tress(b, Vector3(side * 0.02, 0.09, 0.126), Vector3(side, 0.18, -0.34).normalized(), Vector3(side * 0.3, 0, 1).normalized(), 0.07, 0.036, trim, trim.lightened(0.14), 0.3 * side, 0.0, {"rows": 3})
		P.dragon(b, Vector3(0, 0.088, 0.124), Basis(Vector3.RIGHT, 0.5), 0.032 + 0.0004 * g, q, {"grand": 0})


## Over the hips every dragon hangs his own plates.
static func _hips(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var plate: Color = q.plate
	var low: Color = q.low
	if g < 3:
		return
	var maps := func(degs: Array, y: float, r: float, tip: float) -> Array:
		var out := []
		for deg in degs:
			for side in [-1.0, 1.0]:
				var a: float = deg_to_rad(deg) * side
				out.append(P.on(Vector3(sin(a) * r, y, cos(a) * r * 0.84 - 0.008), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -tip), 0.09))
		return out
	match g:
		3: D.plates(b, maps.call([72.0], 0.074, 0.146, 0.24), 0.04, 0.13, plate, trim)
		4, 5, 6: D.plates(b, maps.call([56.0, 100.0], 0.074, 0.148, 0.26), 0.042, 0.15, plate, trim)
		7, 8: D.plates(b, maps.call([52.0, 88.0, 124.0], 0.074, 0.15, 0.28), 0.042, 0.16, plate, trim)
		11:
			# A sea dragon's fins, webbed, over silver scales.
			for side in [-1.0, 1.0]:
				var a: float = side * 1.5
				var ribs := []
				for k in 4:
					var t := deg_to_rad(-120.0 + 30.0 * k)
					ribs.append([Vector3(sin(a) * 0.5, sin(t), 0.5 * cos(t) * 2.0 - 0.1), [0.19, 0.21, 0.2, 0.16][k]])
				D.web(b, Vector3(sin(a) * 0.156, 0.066, 0.02), Vector3(side, 0.3, 0.1).normalized(), ribs, q.web, trim, q.horn, {"r": 0.008, "sag": 0.16, "cup": 0.1})
			D.plates(b, maps.call([42.0, 138.0], 0.074, 0.15, 0.3), 0.04, 0.16, plate, trim, "fin")
		12:
			D.plates(b, maps.call([68.0, 108.0], 0.05, 0.158, 0.34), 0.046, 0.17, low, trim)
			D.plates(b, maps.call([48.0, 88.0, 128.0], 0.072, 0.152, 0.38), 0.044, 0.13, plate, trim)
		13:
			for side in [-1.0, 1.0]:
				D.horn(b, [Vector3(side * 0.146, 0.08, 0.0), Vector3(side * 0.21, 0.09, -0.02), Vector3(side * 0.24, 0.15, -0.05)], 0.02, q.horn, 2, 2)
			D.plates(b, maps.call([50.0, 82.0, 114.0, 146.0], 0.072, 0.152, 0.32), 0.04, 0.19, plate, trim, "fin")
		14:
			# The court's sashes: stiff gold-edged leaves over the pleats.
			D.plates(b, maps.call([50.0, 130.0], 0.074, 0.142, 0.3), 0.044, 0.23, low, trim, "feather")
			D.plates(b, maps.call([72.0, 90.0, 108.0], 0.076, 0.148, 0.4), 0.032, 0.12, trim, trim.lightened(0.1), "feather")
		15:
			D.plates(b, maps.call([46.0, 82.0, 118.0], 0.074, 0.152, 0.36), 0.044, 0.2, plate, trim, "bolt")
			for map in maps.call([64.0, 100.0], 0.06, 0.168, 0.4):
				var top: Vector3 = map.call(Vector3(0, -0.02, 0.012))
				D.strike(b, top, (map.call(Vector3(0, -1, 0)) as Vector3) - (map.call(Vector3.ZERO) as Vector3), (map.call(Vector3(0, 0, 1)) as Vector3) - (map.call(Vector3.ZERO) as Vector3), 0.11, trim, q.gem, 0.06)
		17:
			D.plates(b, maps.call([64.0, 100.0, 136.0], 0.05, 0.158, 0.36), 0.044, 0.17, low, trim)
			D.plates(b, maps.call([46.0, 82.0, 118.0], 0.072, 0.152, 0.4), 0.042, 0.13, plate, trim)
			for side in [-1.0, 1.0]:
				F.cloud(b, P.on(Vector3(side * 0.186, -0.03, 0.08), Basis(Vector3.UP, side * 1.1), 0.2), 0.074, Color("eef6fc"), Color("9fd0ec"), side)
		18:
			D.plates(b, maps.call([62.0, 90.0, 118.0, 146.0], 0.05, 0.158, 0.38), 0.036, 0.2, low, trim, "feather")
			D.plates(b, maps.call([48.0, 76.0, 104.0, 132.0], 0.072, 0.152, 0.44), 0.036, 0.15, plate, trim, "feather")
		19:
			D.plates(b, maps.call([64.0, 104.0, 144.0], 0.05, 0.158, 0.32), 0.042, 0.22, low, trim, "prong")
			D.plates(b, maps.call([44.0, 84.0, 124.0], 0.072, 0.152, 0.4), 0.044, 0.16, plate, trim, "prong")
			for map in maps.call([64.0], 0.072, 0.17, 0.4):
				P.stone(b, map, Vector2(0, -0.02), Vector3(0.018, 0.024, 0.02), q.jewel, trim, "drop")
		_:
			D.plates(b, maps.call([66.0, 104.0], 0.05, 0.158, 0.32), 0.044, 0.18, low, trim)
			D.plates(b, maps.call([46.0, 86.0, 126.0], 0.072, 0.152, 0.36), 0.044, 0.15, plate, trim)


# --- The head --------------------------------------------------------------------

static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-6.0))
	var at := Vector3(0, 0.206, -0.012)
	var ring := func(deg: float, y: float, w := 0.196) -> Vector3: return at + tilt * Vector3(sin(deg_to_rad(deg)) * w, y, cos(deg_to_rad(deg)) * (w - 0.006))
	if g < 2:
		# A scout's teal headband, feathers over the ear.
		var c := Color("2c7078") if g == 0 else TEAL
		K.shell(b, at, tilt, [Vector4(0.022, 0.184, 0.178, 0), Vector4(0.01, 0.194, 0.189, 0), Vector4(-0.012, 0.195, 0.19, 0), Vector4(-0.024, 0.186, 0.181, 0)], [c.darkened(0.1), c.lightened(0.12), c, c.darkened(0.28)], -180.0, 180.0, 22)
		for k in 2 + g:
			P.tress(b, ring.call(-84.0 - 8.0 * k, 0.0, 0.2), Vector3(-0.42 + 0.06 * k, 1.0 - 0.26 * k, -0.6).normalized(), Vector3(-0.9, 0.1, 0.5).normalized(), 0.17 - 0.024 * k, 0.05, GearFinish.feather(q.tail), GearFinish.feather((q.tail as Color).lightened(0.3)), 0.2, 0.0, {"rows": 4, "taper": 0.7})
		K.boss(b, ring.call(-86.0, -0.002, 0.202), tilt * Basis(Vector3.UP, -1.5), 0.022, 0.014, trim, 8)
		if g == 1:
			P.framed(b, P.on(ring.call(0.0, 0.004, 0.2), tilt, 0.19), K.outline([Vector2(0, 0.03), Vector2(0.03, 0.016), Vector2(0.026, -0.01), Vector2(0, -0.034)]), 0.007, 0.006, trim, plate)
		return
	# A narrow band, dipping to a beak at the brow.
	var tall: float = K.step(g, [[2, 0.014], [9, 0.016]])
	P.circlet(b, at, tilt, Vector2(0.19, 0.184), func(deg: float) -> float: return -0.014 - 0.012 * pow(maxf(0.0, cos(deg_to_rad(deg))), 12.0), func(deg: float) -> float: return tall + 0.014 * pow(absf(sin(deg_to_rad(deg))), 8.0), trim, plate if g < 9 or g == 18 else q.low, 0.0065, 18 if g < 10 else 22)
	var hub := at + tilt * Vector3(0, -0.045, 0.0)
	if g >= 4 and g not in [14, 19]:
		D.skull(b, hub, tilt, 0.2, q, {"plate": q.hide, "wide": 0.9 if g < 9 else 1.0})
	elif g < 4:
		P.framed(b, P.on(ring.call(0.0, 0.016, 0.198), tilt, 0.19), K.outline([Vector2(0, 0.05), Vector2(0.026, 0.02), Vector2(0.03, -0.01), Vector2(0, -0.04)]), 0.007, 0.007, trim, plate)
		P.stone(b, P.on(ring.call(0.0, 0.01, 0.2), tilt), Vector2.ZERO, Vector3(0.011, 0.016, 0.018), q.jewel, trim, "drop")
	# Behind each ear: fins, a webbed ear, or what the great dragons wear.
	for side in [-1.0, 1.0]:
		var root: Vector3 = ring.call(side * 92.0, 0.004, 0.2)
		var facing := Vector3(side * 0.92, 0.0, 0.4).normalized()
		var ear := func(degs: Array, longs: Array) -> void:
			var ribs := []
			for k in degs.size():
				var a := deg_to_rad(float(degs[k]))
				ribs.append([tilt * Vector3(side * 0.34, sin(a), -cos(a)), longs[k]])
			D.web(b, root, facing, ribs, q.web, trim, q.horn, {"r": 0.008, "cup": 0.08 * side, "sag": 0.2})
		match g:
			2, 3:
				for k in g - 1:
					P.tress(b, root, tilt * Vector3(side * 0.3, 0.9 - 0.5 * k, -0.7).normalized(), facing, 0.13 - 0.02 * k, 0.05, plate, plate.lightened(0.1), 0.2 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.24})
			4, 5, 6: ear.call([68.0, 30.0, -6.0], [0.14, 0.14, 0.11])
			7, 8, 9: ear.call([72.0, 38.0, 4.0, -26.0], [0.17, 0.18, 0.15, 0.11])
			10: ear.call([64.0, 28.0, -8.0], [0.19, 0.19, 0.14])
			11: ear.call([96.0, 66.0, 36.0, 6.0, -24.0], [0.2, 0.25, 0.25, 0.21, 0.15])
			12: ear.call([44.0, 14.0, -18.0], [0.19, 0.18, 0.13])
			13: ear.call([70.0, 40.0, 8.0], [0.27, 0.25, 0.18])
			17:
				for k in 3:
					P.tress(b, root - tilt * Vector3(0, 0.01 * k, 0), tilt * Vector3(side * 0.36, 0.5 - 0.42 * k, -0.9).normalized(), facing, 0.24 - 0.03 * k, 0.064, GearFinish.feather(Color("f6fbff")), GearFinish.feather(Color("9fd8f4")), 0.34 * side, 0.1, {"rows": 4, "taper": 0.9})
			18:
				for k in 4:
					P.tress(b, root - tilt * Vector3(0, 0.006 * k, 0), tilt * Vector3(side * 0.42, 1.0 - 0.42 * k, -0.62).normalized(), facing, [0.24, 0.23, 0.19, 0.14][k], 0.062, q.plate, q.plate, 0.24 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.2, "taper": 0.7, "crease": 0.16})
			19:
				for k in 3:
					P.tress(b, root, tilt * Vector3(side * 0.42, 0.9 - 0.5 * k, -0.66).normalized(), facing, 0.2 - 0.03 * k, 0.062, q.plate, q.plate, 0.24 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.22, "crease": 0.2})
		if g >= 4:
			P.stone(b, P.on(root, tilt * Basis(Vector3.UP, side * 1.4)), Vector2.ZERO, Vector3(0.018, 0.022, 0.018), q.jewel, trim, "drop")
	_horns(b, q, hub, tilt)
	# The sail or the mane along the crown.
	match g:
		4, 5, 6: D.sail(b, hub, tilt, 0.2, 58.0, 150.0, 4, func(u: float) -> float: return 0.06 + 0.05 * sin(PI * u), 0.5, q.web, trim, q.horn, 2)
		7, 8: D.sail(b, hub, tilt, 0.2, 58.0, 158.0, 5, func(u: float) -> float: return 0.07 + 0.07 * sin(PI * u), 0.5, q.web, trim, q.horn, 2)
		9, 10: D.sail(b, hub, tilt, 0.2, 58.0, 164.0, 5, func(u: float) -> float: return 0.08 + 0.09 * sin(PI * (0.1 + 0.8 * u)), 0.55, q.web, trim, q.horn)
		11: D.sail(b, hub, tilt, 0.2, 58.0, 170.0, 6, func(u: float) -> float: return 0.09 + 0.12 * sin(PI * (0.1 + 0.8 * u)), 0.42, q.web, trim, q.horn)
		13: D.sail(b, hub, tilt, 0.2, 62.0, 166.0, 5, func(u: float) -> float: return 0.1 + 0.1 * sin(PI * (0.1 + 0.8 * u)), 0.6, q.web, trim, q.horn)
		12, 17:
			# A mane of fire, or of cloud.
			var fire := g == 12
			for k in 5:
				var a := deg_to_rad(66.0 + 24.0 * k)
				var out := tilt * Vector3(0, sin(a), cos(a))
				var back := tilt * Vector3(0, cos(a), -sin(a))
				for side in [-1.0, 1.0]:
					P.tress(b, hub + out * 0.198 + Vector3(side * 0.01, 0, 0), (out * 0.7 + back * -0.7 * -1.0 + Vector3(side * 0.24, 0, 0)).normalized(), (Vector3(side, 0, 0) + out * 0.4).normalized(), 0.12 + 0.08 * sin(PI * (k + 0.6) / 5.4), 0.076, q.fin if fire else GearFinish.feather(Color("f8fcff")), q.tip if fire else GearFinish.feather(Color("a4d8f4")), 0.3 * side, 0.08, {"rows": 3, "taper": 1.0})
		15:
			for k in 4:
				var a := deg_to_rad(66.0 + 28.0 * k)
				D.strike(b, hub + tilt * Vector3(0, sin(a), cos(a)) * 0.196, tilt * Vector3(0, sin(a + 0.5), cos(a + 0.5)), Vector3.RIGHT, 0.15 + 0.05 * sin(PI * (k + 0.5) / 4.0), trim, q.gem, 0.07)
	match g:
		14: _hood(b, q, at, tilt, ring)
		18: _halo(b, q, at, tilt)
		19: _mitre(b, q, at, tilt, ring)


## The horns: every dragon's own pair.
static func _horns(b: Dictionary, q: Dictionary, hub: Vector3, tilt: Basis) -> void:
	var g: int = q.g
	var c: Color = q.horn
	for side in [-1.0, 1.0]:
		var pt := func(x: float, y: float, z: float) -> Vector3: return hub + tilt * Vector3(side * x, y, z)
		match g:
			7, 8, 9: D.horn(b, [pt.call(0.07, 0.17, 0.08), pt.call(0.1, 0.23, 0.02), pt.call(0.12, 0.27, -0.08), pt.call(0.12, 0.34, -0.15)], 0.018, c)
			10: D.horn(b, [pt.call(0.074, 0.17, 0.08), pt.call(0.11, 0.25, 0.02), pt.call(0.13, 0.3, -0.1), pt.call(0.13, 0.41, -0.18)], 0.022, c, 4)
			12:
				D.horn(b, [pt.call(0.076, 0.17, 0.08), pt.call(0.14, 0.24, 0.06), pt.call(0.17, 0.34, 0.0), pt.call(0.13, 0.46, -0.05)], 0.026, c, 4)
				D.horn(b, [pt.call(0.04, 0.2, 0.06), pt.call(0.055, 0.28, 0.04), pt.call(0.065, 0.36, -0.02)], 0.016, c, 2, 2)
			13:
				# Ram's horns, wound round the temples.
				var pts := []
				for k in 7:
					var a := deg_to_rad(70.0 + 56.0 * k)
					var r := 0.085 - 0.0085 * k
					pts.append(pt.call(0.17 + 0.012 * k, 0.12 + sin(a) * r, -0.01 + cos(a) * r))
				D.horn(b, [pt.call(0.08, 0.17, 0.08), pt.call(0.13, 0.2, 0.05)] + pts, 0.03, c, 7, 2)
			15:
				for k in 2:
					D.strike(b, pt.call(0.078 + 0.016 * k, 0.17 - 0.03 * k, 0.07 - 0.03 * k), tilt * Vector3(side * (0.5 + 0.5 * k), 1.0 - 0.3 * k, -0.4), tilt * Vector3(side * 0.3, 0.3, 1), 0.27 - 0.07 * k, q.trim, q.gem, 0.07)
			17:
				# Antlers, three tines to a side.
				var stem := [pt.call(0.07, 0.18, 0.06), pt.call(0.12, 0.27, 0.0), pt.call(0.17, 0.33, -0.06), pt.call(0.17, 0.46, -0.1)]
				D.horn(b, stem, 0.02, c, 2)
				D.horn(b, [stem[1], pt.call(0.13, 0.33, 0.04), pt.call(0.115, 0.4, 0.06)], 0.013, c, 0, 2, 5)
				D.horn(b, [stem[2], pt.call(0.23, 0.36, -0.06), pt.call(0.27, 0.43, -0.07)], 0.012, c, 0, 2, 5)
			18:
				D.horn(b, [pt.call(0.07, 0.17, 0.08), pt.call(0.1, 0.24, 0.03), pt.call(0.12, 0.29, -0.06), pt.call(0.1, 0.37, -0.1)], 0.019, c)


## The naga's hood behind the gods' knight: seven heads of gold flame, a stone in each, and
## a tiara of leaves at the brow.
static func _hood(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis, ring: Callable) -> void:
	var trim: Color = q.trim
	var hub := at + tilt * Vector3(0, 0.03, -0.15)
	for k in 7:
		var i := absi(k - 3)
		var a := deg_to_rad(27.0 * (k - 3))
		var turn := tilt * Basis(Vector3.BACK, -a) * Basis(Vector3.RIGHT, 0.06)
		var s: float = [1.0, 0.92, 0.82, 0.7][i]
		var line := P.sized(K.outline([Vector2(0, 0.18), Vector2(0.022, 0.128), Vector2(0.05, 0.1), Vector2(0.058, 0.05), Vector2(0.046, 0.0), Vector2(0.026, -0.1), Vector2(0, -0.1)]), s)
		for face in [0.0, PI]:
			var ground := P.on(hub + turn * Vector3(0, 0.19 - 0.012 * i, 0.012 * (3 - i)), turn * Basis(Vector3.UP, face))
			P.framed(b, ground, line, 0.009, 0.008, trim, q.low, Vector2(0, 0.03))
			P.stone(b, ground, Vector2(0, 0.056) * s, Vector3(0.017, 0.022, 0.018) * s, q.jewel, trim, "drop")
			if face == 0.0:
				for side in [-1.0, 1.0]:
					P.tress(b, ground.call(Vector3(side * 0.02, 0.092, 0.008) * s), (turn * Vector3(side * 0.6, 1, 0)).normalized(), turn.z, 0.03 * s, 0.016 * s, q.gem, (q.gem as Color).lightened(0.4), 0.0, 0.0, {"rows": 2, "glow": true})
	for k in 5:
		for side in ([1.0] if k == 0 else [-1.0, 1.0]):
			var deg: float = side * 17.0 * k
			var a := deg_to_rad(deg)
			var out := tilt * Vector3(sin(a), 0, cos(a))
			P.tress(b, ring.call(deg, 0.004, 0.199), (Vector3.UP - out * 0.1).normalized(), out, [0.12, 0.086, 0.074, 0.062, 0.05][k], [0.052, 0.042, 0.04, 0.036, 0.032][k], trim.darkened(0.05), trim.lightened(0.16), 0.0, 0.0, {"rows": 3, "crease": 0.2})
	P.stone(b, P.on(ring.call(0.0, 0.028, 0.206), tilt), Vector2.ZERO, Vector3(0.014, 0.022, 0.018), q.jewel, trim, "drop")


## Heaven's halo: a gold ring of pearl scales behind the crown.
static func _halo(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis) -> void:
	var trim: Color = q.trim
	# Open below: a whole ring lay across the hair from behind.
	var hub := at + tilt * Vector3(0, 0.155, -0.18)
	K.arc(b, hub, tilt, 0.19, 0.018, 0.01, -126.0, 126.0, trim, 22)
	K.arc(b, hub, tilt, 0.168, 0.01, 0.006, -126.0, 126.0, q.gem, 20, false, true)
	for k in 12:
		if k in [5, 6, 7]:
			continue
		var a := TAU * k / 12.0
		var dir := tilt * Vector3(sin(a), cos(a), 0)
		var big := k % 3 == 0
		for face in [1.0, -1.0]:
			P.tress(b, hub + dir * 0.192, dir, tilt * Vector3(0, 0, face), 0.12 if big else 0.07, 0.056 if big else 0.044, q.low if big else q.plate, q.low if big else q.plate, 0.0, 0.0, {"rows": 2, "rim": trim, "edge": 0.22, "taper": 0.9})


## Indra's crown: a tall gold mitre whose claws close over the lightning, the crossed vajra
## behind it.
static func _mitre(b: Dictionary, q: Dictionary, at: Vector3, tilt: Basis, ring: Callable) -> void:
	var trim: Color = q.trim
	for k in 5:
		for side in ([1.0] if k == 0 else [-1.0, 1.0]):
			var deg: float = side * 20.0 * k
			var a := deg_to_rad(deg)
			var out := tilt * Vector3(sin(a), 0, cos(a))
			P.tress(b, ring.call(deg, 0.006, 0.2), (Vector3.UP - out * 0.14).normalized(), out, [0.17, 0.115, 0.1, 0.08, 0.064][k], [0.074, 0.054, 0.05, 0.044, 0.038][k], q.plate, q.plate, 0.0, 0.0, {"rows": 3, "rim": trim, "edge": 0.24, "crease": 0.2, "taper": 1.0})
	P.stone(b, P.on(ring.call(0.0, 0.034, 0.21), tilt), Vector2.ZERO, Vector3(0.018, 0.028, 0.022), q.jewel, trim, "drop")
	Tailor.turn(b, at + Vector3(0, 0.1, -0.02), tilt, [Vector2(0.036, 0.1), Vector2(0.052, 0.094), Vector2(0.046, 0.082), Vector2(0.046, 0.082), Vector2(0.064, 0.058), Vector2(0.079, 0.051), Vector2(0.076, 0.038), Vector2(0.076, 0.038), Vector2(0.106, 0.013), Vector2(0.122, 0.006), Vector2(0.114, -0.006)], [trim, trim.lightened(0.18), trim.darkened(0.12), q.plate, q.plate, trim.lightened(0.18), trim.darkened(0.12), q.low, q.low, trim.lightened(0.18), trim.darkened(0.15)], 12)
	D.vajra(b, at + Vector3(0, 0.205, -0.03), tilt, 0.15, trim, q.plate, q.gem, 4, 6)
	# The crossed vajra stands over the crown, not on the back of the hair.
	_cross(b, q, at + tilt * Vector3(0, 0.165, -0.175), tilt * Basis(Vector3.BACK, PI * 0.25), 0.205)
	K.arc(b, at + tilt * Vector3(0, 0.165, -0.175), tilt, 0.123, 0.016, 0.01, -180.0, 180.0, trim, 24)


# --- The legs --------------------------------------------------------------------

## Scaled greaves with a keel down the shin, a pointed knee, fins at the calf and the
## dragon's own claws at the toe.
static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var plate: Color = q.plate
	var trim: Color = q.trim
	var scale: Color = q.scale
	if g < 2:
		var hide := LEATHER.lightened(0.05)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.006, 0.064, 0.068, 0), Vector4(-0.012, 0.072, 0.076, 0), Vector4(-0.036, 0.066, 0.07, 0), Vector4(-0.1, 0.06, 0.066, 0.002)], [hide.lightened(0.14), hide.lightened(0.05), hide.darkened(0.2), hide.darkened(0.1)], -180.0, 180.0, 12)
		# (a round heel inside the shoe, so it never gapes behind when the foot bends)
		K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.094, 0.057, 0.063, 0.002), Vector4(-0.12, 0.056, 0.062, 0.0), Vector4(-0.142, 0.044, 0.05, -0.002), Vector4(-0.156, 0.022, 0.026, -0.002), Vector4(-0.16, 0.001, 0.001, -0.002)], [hide.darkened(0.12), hide.darkened(0.16), hide.darkened(0.2), hide.darkened(0.24), hide.darkened(0.24)])
		if g == 1:
			K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(-0.03, 0.07, 0.077, 0.002), Vector4(-0.09, 0.066, 0.074, 0.002)], [scale.lightened(0.05), scale.darkened(0.1)], -80.0, 80.0, 8)
		return
	var big: float = K.step(g, [[2, 0.0], [4, 0.004], [9, 0.008]])
	var full := 180.0 if g >= 9 else 145.0
	K.shell(b, Vector3.ZERO, Basis.IDENTITY, [Vector4(0.014, 0.071 + big, 0.077 + big, 0.002), Vector4(-0.004, 0.075 + big, 0.081 + big, 0.002), Vector4(-0.01, 0.07 + big, 0.076 + big, 0.002), Vector4(-0.01, 0.068 + big, 0.074 + big, 0.002), Vector4(-0.05, 0.071 + big, 0.074 + big, 0.0), Vector4(-0.092, 0.073 + big, 0.075 + big, 0.0), Vector4(-0.092, 0.075 + big, 0.078 + big, 0.0), Vector4(-0.101, 0.078 + big, 0.082 + big, 0.0), Vector4(-0.112, 0.074 + big, 0.078 + big, 0.0)],
		[trim, trim.lightened(0.12), trim.darkened(0.14), scale.lightened(0.05), scale, scale.darkened(0.12), trim, trim.lightened(0.12), trim.darkened(0.18)], -full, full, 12)
	# The knee and the keel under it, one long pointed plate.
	var shin := P.on(Vector3(0, 0.004, 0.08 + big), Basis(Vector3.RIGHT, -0.06), 0.075)
	var line := K.outline([Vector2(0, 0.062), Vector2(0.022, 0.04), Vector2(0.042, 0.03), Vector2(0.036, -0.006), Vector2(0.02, -0.036), Vector2(0, -0.09)])
	if g in [15, 19]:
		line = K.outline([Vector2(0, 0.088), Vector2(0.018, 0.044), Vector2(0.048, 0.05), Vector2(0.034, 0.004), Vector2(0.04, -0.014), Vector2(0.016, -0.04), Vector2(0, -0.094)])
	P.framed(b, shin, P.sized(line, 0.9 if g < 4 else 1.0), 0.007, 0.01, trim, plate, Vector2(0, 0.002))
	if g < 4:
		return
	P.stone(b, shin, Vector2(0, 0.012), Vector3(0.0115, 0.016, 0.02), q.jewel, trim, "drop")
	for side in [-1.0, 1.0]:
		var root := Vector3(side * (0.066 + big), -0.004, -0.004)
		var facing := Vector3(side * 0.9, 0.0, 0.45).normalized()
		match g:
			4, 5, 6, 7, 8, 9, 14:
				P.tress(b, root, Vector3(side * 0.5, 0.8, -0.7).normalized(), facing, 0.09, 0.042, trim, trim.lightened(0.15), 0.24 * side, 0.0, {"rows": 3})
			15:
				D.strike(b, root, Vector3(side * 0.6, 0.8, -0.6), facing, 0.15, trim, q.gem, 0.06)
			17, 18, 19:
				for k in 2:
					P.tress(b, root - Vector3(0, 0.026 * k, 0), Vector3(side * 0.56, 0.8 - 0.36 * k, -0.7).normalized(), facing, 0.12 - 0.018 * k, 0.048, q.plate, q.plate, 0.28 * side, 0.0, {"rows": 3, "rim": trim, "edge": 0.24})
			_:
				var ribs := []
				for k in 3:
					var a := deg_to_rad(66.0 - 40.0 * k)
					ribs.append([Vector3(side * 0.5, sin(a), -cos(a)), [0.12, 0.12, 0.09][k] + 0.002 * (g - 7)])
				D.web(b, root, facing, ribs, q.web, trim, q.horn, {"r": 0.006, "sag": 0.2})


## The shoe on the foot (the Foot bone's frame): leather, then a dragon's foot of plate with
## its claws over the toes.
static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	if g < 4:
		var hide := LEATHER.lightened(0.05)
		F.shoe(b, side, hide, q.plate, hide.darkened(0.3) if g < 2 else q.trim, {"lite": g < 2})
		return
	F.shoe(b, side, q.plate, (q.plate as Color).lightened(0.08) if g < 9 else q.low, q.trim, {"sole": (q.dark as Color).lerp(LEATHER, 0.3)})
	D.talons(b, Vector3(0.012 * side, -0.04, 0.128), 0.036 if g < 9 else 0.04, q.horn)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	K.finger_ring(b, 0.022, 0.005, q.trim)
	var ground := P.on(Vector3(0, 0, 0.024), Basis.IDENTITY)
	if int(q.g) >= 7:
		for side in [-1.0, 1.0]:
			for k in 2:
				P.tress(b, Vector3(side * 0.006, 0.004 - 0.006 * k, 0.026), Vector3(side * 0.8, 0.8 - 1.2 * k, 0.1).normalized(), Vector3(0, 0, 1), 0.021, 0.011, q.trim, (q.trim as Color).lightened(0.2), 0.3 * side, 0.0, {"rows": 2})
	P.stone(b, ground, Vector2.ZERO, Vector3(0.0085, 0.0115, 0.012), q.jewel, q.trim, "drop")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var trim: Color = q.trim
	var z := 0.012 if g < 4 else 0.02
	var y := 0.0 if g < 4 else 0.022
	var chain := Tailor.curve([Vector3(-0.08, 0.094 + y * 0.3, 0.07 + z), Vector3(-0.044, 0.06 + y * 0.7, 0.11 + z), Vector3(0, 0.046 + y, 0.122 + z), Vector3(0.044, 0.06 + y * 0.7, 0.11 + z), Vector3(0.08, 0.094 + y * 0.3, 0.07 + z)], 2)
	Tailor.horn(b, chain, [0.0054, 0.0046, 0.0054, 0.0046, 0.0054, 0.0046, 0.0054, 0.0046, 0.0054], [trim.lightened(0.1), trim], false, 5)
	for side in [-1.0, 1.0]:
		P.tress(b, Vector3(side * 0.006, 0.044 + y, 0.124 + z), Vector3(side * 0.7, -1, 0.02).normalized(), Vector3(0, 0, 1), 0.034, 0.014, q.horn, (q.horn as Color).lightened(0.2), 0.5 * -side, 0.0, {"rows": 3, "start": 0.8})
	P.stone(b, P.on(Vector3(0, 0.038 + y, 0.124 + z), Basis.IDENTITY), Vector2.ZERO, Vector3(0.0105, 0.015, 0.012) * (1.0 + 0.01 * g), q.jewel, trim, "drop")
