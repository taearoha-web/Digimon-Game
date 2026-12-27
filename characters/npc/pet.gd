extends RefCounted
## ผู้ดูแลสัตว์เลี้ยง: the keeper of every small beast in town. Leaf-green overalls over a shirt
## striped in cream and sun, a wide straw hat through which a fox's ears seem to have grown,
## a sack of treats, a biscuit held out, and on her shoulder a very small fox kit who has
## already had three.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("9a6a40"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 0.95
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("f4be45"), "edge": Color("ffeaa6"), "cloth": Color("5cb04c"), "gem": Color("ff8a4a"), "dark": Color("33783a"), "light": Color("fff2cc"),
	"cream": Color("fff4dc"), "sun": Color("ffc83e"), "straw": Color("f3cf7a"), "weave": Color("d9a54c"), "leather": Color("a5693a"), "fox": Color("f5893c"), "snow": Color("fff6ea"), "night": Color("3a2622"), "coral": Color("ff6f5e")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := "summoner"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _bib(b, p)
		"belt": _overalls(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _hat(b, p)
		"held_r": _biscuit(b, p)
		"held_l": _treats(b, p)


## A paw's print facing the basis' +z.
static func _paw(b: Dictionary, at: Vector3, basis: Basis, r: float, ink: Color) -> void:
	C.plaque(b, at + basis * Vector3(0, -r * 0.3, 0), basis, C.round_line(r * 0.56, r * 0.46, 8), ink, null, r * 0.16)
	for k in 4:
		var a := (k - 1.5) * 0.62
		C.plaque(b, at + basis * Vector3(sin(a) * r * 0.86, cos(a) * r * 0.72 - r * 0.08, 0), basis * Basis(Vector3.BACK, -a * 0.6), C.round_line(r * 0.2, r * 0.27, 6), ink, null, r * 0.16)


static func _bib(b: Dictionary, p: Dictionary) -> void:
	var green := G.satin(p.cloth)
	# The shirt, striped round.
	var rows := [[0.14, 0.078, 0.07, -0.008], [0.1, 0.118, 0.096, -0.014], [0.06, 0.138, 0.12, -0.024], [0.02, 0.131, 0.119, -0.024], [-0.02, 0.124, 0.112, -0.018], [-0.06, 0.12, 0.103, -0.008], [-0.1, 0.122, 0.1, -0.004], [-0.15, 0.126, 0.102, -0.002]]
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var c: Array = rows[i + 1]
		var tone: Color = p.cream if i % 2 == 0 else p.sun
		P.robe(b, Vector3.ZERO, I, [Vector4(a[0], a[1], a[2], a[3]), Vector4(c[0], c[1], c[2], c[3])], [tone, tone], {"n": 20, "steps": 1})
	# The bib and its braces, buttoned.
	C.strip(b, [Vector3(0, 0.05, 0.103), Vector3(0, 0.0, 0.107), Vector3(0, -0.07, 0.108), Vector3(0, -0.15, 0.112)], Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.124, 0.17, u), [green, green], {"trim": p.edge, "edge": 0.005, "bulge": 0.18, "cols": 5})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.05, 0.036, 0.108), Vector3(s * 0.066, 0.1, 0.082), Vector3(s * 0.076, 0.136, 0.018), Vector3(s * 0.064, 0.11, -0.112), Vector3(s * 0.034, 0.02, -0.146), Vector3(s * 0.014, -0.12, -0.112)], 2), [Vector3(0, 0.3, 1), Vector3(s * 0.2, 0.7, 0.7), Vector3(0, 1, 0), Vector3(0, 0.4, -1), Vector3(0, 0, -1), Vector3(0, 0, -1)], 0.032, [green, green], {"trim": p.edge, "edge": 0.003, "cols": 2, "bulge": 0.1})
		C.plaque(b, Vector3(s * 0.05, 0.032, 0.118), I, C.round_line(0.016, 0.016, 8), p.metal, null, 0.006)
	C.strip(b, [Vector3(0, -0.028, 0.121), Vector3(0, -0.096, 0.122)], Vector3(0, 0, 1), 0.084, [G.satin(p.dark), G.satin(p.dark)], {"trim": p.edge, "edge": 0.004, "end": "round", "tip": 0.016, "cols": 3, "bulge": 0.1})
	_paw(b, Vector3(0, -0.064, 0.129), I, 0.024, p.cream)
	# A coral kerchief at her throat.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.15, 0.076, 0.07, -0.006), Vector4(0.122, 0.096, 0.086, -0.006), Vector4(0.098, 0.106, 0.096, -0.006)], [p.coral, p.coral], {"n": 18, "steps": 2, "cut": "front", "drop": 0.05})
	C.ball(b, Vector3(0, 0.106, 0.092), 0.014, p.sun, 6)
	_kit(b, p, Vector3(-0.15, 0.106, 0.012))


## The fox kit, sitting on [param at]: round, white-chested, its brush over her shoulder.
static func _kit(b: Dictionary, p: Dictionary, at: Vector3) -> void:
	var face := Basis(Vector3.UP, -0.25)
	var fox: Color = p.fox
	var snow: Color = p.snow
	R.ball(b, at + Vector3(0, 0.032, -0.004), 0.038, [fox, fox, fox.darkened(0.1)], 8, 5, face, 1.12)
	C.petal(b, at + face * Vector3(0, 0.004, 0.034), face * Basis(Vector3.RIGHT, -0.15), 0.052, 0.046, "round", [snow, snow], null, {"rows": 3, "bulge": 0.3})
	var head := at + face * Vector3(0, 0.092, 0.012)
	R.ball(b, head, 0.042, [fox, fox, snow, snow], 10, 6, face, 0.86)
	R.ball(b, head + face * Vector3(0, -0.012, 0.036), 0.017, [snow, snow], 6, 4, face, 0.8)
	C.ball(b, head + face * Vector3(0, -0.006, 0.053), 0.0058, p.night, 5)
	for s: float in [-1.0, 1.0]:
		C.plaque(b, head + face * Vector3(s * 0.019, 0.005, 0.0385), face * Basis(Vector3.UP, s * 0.42), C.round_line(0.0068, 0.0098, 7), p.night, null, 0.002)
		_ear(b, head + face * Vector3(s * 0.024, 0.022, 0.0), face * Basis(Vector3.BACK, -s * 0.34), 0.046, 0.036, fox, p.night, snow)
		C.ball(b, at + face * Vector3(s * 0.018, 0.002, 0.03), 0.0115, p.night, 5)
	R.tail(b, [at + face * Vector3(0.0, 0.01, -0.034), at + face * Vector3(-0.045, 0.004, -0.06), at + face * Vector3(-0.076, 0.044, -0.05), at + face * Vector3(-0.064, 0.09, -0.044), at + face * Vector3(-0.034, 0.112, -0.05)], 0.026, fox, snow, 6, 2)


## A fox's ear standing on [param at]: [param fur] with a dark tip, pale inside.
static func _ear(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, fur: Color, tip: Color, inner: Color) -> void:
	C.petal(b, at, basis * Basis(Vector3.UP, PI), h, w, "flame", [fur, fur, tip], null, {"rows": 4, "bulge": 0.34})
	C.petal(b, at, basis, h, w, "flame", [fur, fur, tip], null, {"rows": 4, "bulge": -0.2})
	C.petal(b, at + basis * Vector3(0, h * 0.04, h * 0.02), basis, h * 0.7, w * 0.6, "flame", [inner, inner], null, {"rows": 3, "bulge": -0.16})


static func _overalls(b: Dictionary, p: Dictionary) -> void:
	var green := G.satin(p.cloth)
	# Full short breeches, a belt with loops, pockets that never quite empty.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.126, 0.104, 0.002), Vector4(0.07, 0.146, 0.122, 0.004), Vector4(0.0, 0.164, 0.128, 0.0), Vector4(-0.05, 0.13, 0.096, -0.002)], [green, green, green], {"n": 26, "steps": 3})
	for s: float in [-1.0, 1.0]:
		var leg := Vector3(s * 0.082, -0.02, -0.004)
		var way := Basis(Vector3.BACK, s * 0.12)
		P.robe(b, leg, way, [Vector4(0.05, 0.062, 0.084, 0), Vector4(-0.03, 0.086, 0.108, 0), Vector4(-0.1, 0.09, 0.106, -0.002), Vector4(-0.13, 0.078, 0.092, -0.002)], [G.satin((p.cloth as Color).darkened(0.1)), green, green], {"n": 18, "steps": 4, "folds": 5.0, "deep": 0.05})
		P.robe(b, leg, way, [Vector4(-0.108, 0.084, 0.098, -0.002), Vector4(-0.124, 0.09, 0.104, -0.002), Vector4(-0.152, 0.088, 0.102, -0.002)], [p.cream, p.cream], {"n": 18, "steps": 2, "trim": p.coral, "band": 0.006})
	C.circlet(b, Vector3(0, 0.108, 0.004), I, Vector2(0.136, 0.115), 0.014, (p.leather as Color).darkened(0.2), p.leather, 22)
	C.plaque(b, Vector3(0, 0.108, 0.12), I, C.round_line(0.026, 0.024, 10), p.metal, p.edge, 0.007, 0.7)
	for s: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, s * 0.72) * Basis(Vector3.RIGHT, -0.24)
		var at := Vector3(s * 0.118, 0.024, 0.114)
		C.strip(b, [at + face * Vector3(0, 0.04, 0), at + face * Vector3(0, -0.044, 0.004)], face.z, 0.08, [G.satin(p.dark), G.satin(p.dark)], {"trim": p.edge, "edge": 0.004, "end": "round", "tip": 0.02, "cols": 3, "bulge": 0.16})
		if s < 0.0:
			_paw(b, at + face * Vector3(0, -0.004, 0.012), face, 0.022, p.cream)
		else:
			_bone(b, p, at + face * Vector3(0.006, 0.042, 0.0), face * Basis(Vector3.BACK, -0.3), 0.056)


## A biscuit in the shape of a bone, along the basis' y, [param h] long.
static func _bone(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, h: float) -> void:
	var bake: Color = p.weave
	var line := []
	for q: Vector2 in [Vector2(0.0, 0.4), Vector2(0.12, 0.5), Vector2(0.26, 0.42), Vector2(0.24, 0.27), Vector2(0.11, 0.22), Vector2(0.11, -0.22), Vector2(0.24, -0.27), Vector2(0.26, -0.42), Vector2(0.12, -0.5), Vector2(0.0, -0.4), Vector2(-0.12, -0.5), Vector2(-0.26, -0.42), Vector2(-0.24, -0.27), Vector2(-0.11, -0.22), Vector2(-0.11, 0.22), Vector2(-0.24, 0.27), Vector2(-0.26, 0.42), Vector2(-0.12, 0.5), Vector2(0.0, 0.4)]:
		line.append(q * h)
	C.plaque(b, at, basis, line, bake, null, h * 0.12, 0.7, true)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var way := P.arm(side, 0.44)
	var rows := [[0.05, 0.028, 0.032, 0.0], [0.016, 0.056, 0.062, 0.006], [-0.024, 0.072, 0.078, 0.002], [-0.064, 0.078, 0.082, 0.0], [-0.1, 0.071, 0.077, 0.002]]
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var c: Array = rows[i + 1]
		var tone: Color = p.cream if i % 2 == 0 else p.sun
		P.robe(b, Vector3(side * 0.002, 0, 0), way, [Vector4(a[0], a[1], a[2], a[3]), Vector4(c[0], c[1], c[2], c[3])], [tone, tone], {"n": 16, "steps": 1})
	P.robe(b, Vector3(side * 0.002, 0, 0), way, [Vector4(-0.092, 0.074, 0.08, 0.003), Vector4(-0.108, 0.077, 0.083, 0.004), Vector4(-0.126, 0.072, 0.078, 0.005)], [p.cream, p.cream], {"n": 16, "steps": 2, "trim": p.coral, "band": 0.005})


static func _hat(b: Dictionary, p: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, -0.06)
	var at := Vector3(0.008, 0.302, -0.028)
	var straw: Color = p.straw
	var weave: Color = p.weave
	# The brim, lifting over the buns, and the round crown, plaited.
	C.brim(b, at, t, Vector2(0.142, 0.14), func(a: float) -> float: return 0.148 + 0.01 * sin(a * 9.0), func(a: float) -> float: return 0.014 + 0.05 * sin(a) * sin(a) - 0.01 * cos(a), straw.lightened(0.15), straw, weave, 30, 0.02)
	P.soft_hat(b, at, t, [[Vector3(0, 0.118, 0), 0.003, 0.0, straw], [Vector3(0, 0.114, 0), 0.066, 0.0, weave], [Vector3(0, 0.1, 0), 0.108, 0.0, straw], [Vector3(0, 0.074, 0), 0.134, 0.0, weave], [Vector3(0, 0.044, 0), 0.144, 0.0, straw], [Vector3(0, 0.0, 0), 0.146, 0.0, weave]], 20, 0.98)
	P.robe(b, at, t, [Vector4(0.046, 0.147, 0.145, 0), Vector4(0.024, 0.152, 0.15, 0), Vector4(0.002, 0.152, 0.15, 0)], [G.satin(p.cloth), G.satin(p.cloth)], {"n": 22, "steps": 2, "trim": p.edge, "band": 0.004})
	# A fox's ears through the crown.
	for s: float in [-1.0, 1.0]:
		_ear(b, at + t * Vector3(s * 0.082, 0.082, 0.01), t * Basis(Vector3.BACK, -s * 0.36) * Basis(Vector3.UP, s * 0.2), 0.15, 0.116, p.fox, p.night, p.snow)
	# Clover and a daisy in the band.
	var spot := t * R.turned(-32.0)
	for k in 3:
		P.leaf(b, at + spot * Vector3(0, 0.026, 0.152), spot * R.spun([-70.0, 0.0, 62.0][k]), 0.06, 0.044, [p.dark, p.cloth], p.edge, 0.014)
	B.blossom(b, at + spot * Vector3(0, 0.026, 0.164), spot, 0.042, [p.cream, p.snow], p.sun, {"small": true})


static func _biscuit(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1) * Basis(Vector3.BACK, 0.35) * Basis(Vector3.UP, 0.3)
	_bone(b, p, P.fist() + up * Vector3(0, 0.03, 0.0), up, 0.15)


static func _treats(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1, true) * Basis(Vector3.UP, 0.1)
	var at := P.fist(true) + up * Vector3(0.0, -0.066, 0.036)
	var sack: Color = p.leather
	C.turn(b, at, up, [Vector2(0.066, 0.094), Vector2(0.054, 0.088), Vector2(0.036, 0.06), Vector2(0.062, 0.034), Vector2(0.086, -0.016), Vector2(0.078, -0.062), Vector2(0.044, -0.086), Vector2(0.0, -0.09)], [sack.lightened(0.2), sack.lightened(0.2), sack, sack.lightened(0.12), sack.lightened(0.06), sack, sack.darkened(0.12), sack.darkened(0.2)], 14)
	C.circlet(b, at + up * Vector3(0, 0.06, 0), up, Vector2(0.038, 0.038), 0.008, p.sun, null, 12)
	_paw(b, at + up * Vector3(0, -0.026, 0.087), up * Basis(Vector3.RIGHT, 0.12), 0.036, p.cream)
	for q in [[-0.028, 0.104, 0.4], [0.02, 0.112, -0.24], [0.002, 0.1, 0.02]]:
		_bone(b, p, at + up * Vector3(q[0], q[1], 0.0 if float(q[2]) != 0.02 else 0.03), up * Basis(Vector3.BACK, q[2]), 0.07)
