extends RefCounted
## เจ้าของคลัง: the portly keeper of the vault. An emerald waistcoat that holds his belly in
## with gold coins for buttons, white sleeves in gold armlets, a plum cravat, tails behind; a
## small top hat on his curls, round spectacles and a waxed moustache; in one hand the ledger,
## in the other a ring of golden keys as big as his hat.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("5a4a66"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("f6bd3a"), "edge": Color("ffe79a"), "cloth": Color("18a06a"), "gem": Color("ff5a6e"), "dark": Color("0b5a42"), "light": Color("ffe9a0"),
	"shirt": Color("fffdf6"), "plum": Color("8a3f8e"), "leather": Color("8c2f3c"), "page": Color("fff4d8"), "hair": Color("2a201c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := "royal"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _waistcoat(b, p)
		"belt": _tails(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _head(b, p)
		"held_r": _keys(b, p)
		"held_l": _ledger(b, p)


## A gold coin facing the basis' +z, a star struck on it.
static func _coin(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, r: float) -> void:
	C.plaque(b, at, basis, C.round_line(r, r, 12), p.metal, G.metal((p.metal as Color).darkened(0.1)), r * 0.3, 0.78)
	C.plaque(b, at + basis.z * r * 0.32, basis, C.star_line(r * 0.52, 5, 0.46), p.edge, null, r * 0.1)


static func _waistcoat(b: Dictionary, p: Dictionary) -> void:
	var green := G.satin(p.cloth)
	var white := G.satin(p.shirt)
	# The shirt, and over it the waistcoat round his belly.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.066, 0.062, 0.0), Vector4(0.09, 0.118, 0.082, -0.008), Vector4(0.02, 0.118, 0.094, 0.0), Vector4(-0.06, 0.122, 0.1, 0.002)], [white, white], {"n": 18, "steps": 3})
	var belly := [Vector4(0.1, 0.12, 0.088, -0.008), Vector4(0.03, 0.127, 0.104, 0.002), Vector4(-0.06, 0.143, 0.128, 0.018), Vector4(-0.13, 0.148, 0.134, 0.022), Vector4(-0.185, 0.136, 0.118, 0.014)]
	P.robe(b, Vector3.ZERO, I, belly, [green, green, green], {"from": 3.0, "to": 357.0, "n": 26, "steps": 5, "trim": p.metal, "band": 0.006, "side": 0.006, "cut": func(f: float, _a: float) -> float: return maxf(0.0, 1.0 - minf(f, 1.0 - f) * 9.0), "drop": 0.026})
	P.robe(b, Vector3.ZERO, I, [Vector4(0.142, 0.07, 0.066, -0.004), Vector4(0.12, 0.104, 0.082, -0.008), Vector4(0.094, 0.122, 0.09, -0.008)], [green, green], {"from": 44.0, "to": 316.0, "n": 14, "steps": 2})
	# The shirt front in the waistcoat's opening, its lapels.
	C.strip(b, [Vector3(0, 0.118, 0.062), Vector3(0, 0.07, 0.092), Vector3(0, 0.022, 0.111)], Vector3(0, 0.2, 1), func(u: float) -> float: return lerpf(0.1, 0.012, u), [white, white], {"cols": 4, "bulge": 0.1})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.076, 0.132, 0.03), Vector3(s * 0.066, 0.09, 0.083), Vector3(s * 0.038, 0.046, 0.111), Vector3(s * 0.006, 0.006, 0.12)], 2), [Vector3(s * 0.7, 0.3, 1), Vector3(s * 0.2, 0.2, 1)], func(u: float) -> float: return lerpf(0.03, 0.044, sin(u * PI)) * (1.0 - 0.4 * u), [G.satin(p.dark), G.satin(p.dark)], {"trim": p.metal, "edge": 0.004, "bulge": 0.12})
	# Coins for buttons, the watch's chain.
	for k in 4:
		var y := -0.02 - 0.042 * k
		var z: float = [0.13, 0.147, 0.157, 0.149][k]
		_coin(b, p, Vector3(0, y, z), Basis(Vector3.RIGHT, [-0.22, -0.1, 0.06, 0.3][k]), 0.0165)
	for s: float in [-1.0, 1.0]:
		C.tablet(b, Vector3(s * 0.082, -0.098, 0.133), Basis(Vector3.UP, s * 0.6) * Basis(Vector3.BACK, -s * 0.1), 0.05, 0.014, 0.004, [[0.0, 0.0, p.metal], [0.0035, 0.004, p.metal], [0.0035, 0.004, G.satin(p.dark)]])
	K.piping(b, Tailor.curve([Vector3(0.006, -0.062, 0.152), Vector3(0.036, -0.108, 0.158), Vector3(0.08, -0.098, 0.138)], 4), 0.0042, p.edge, 4)
	# The cravat and its red stone.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.006, 0.108, 0.084), Basis(Vector3.BACK, -s * 1.42) * Basis(Vector3.RIGHT, 0.2), 0.074, 0.062, "heart", [G.satin(p.plum), G.satin((p.plum as Color).lightened(0.16))], p.metal, {"rows": 4, "bulge": 0.3, "edge": 0.004})
	for k in 2:
		C.petal(b, Vector3(0, 0.1 - 0.014 * k, 0.09 + 0.008 * k), C.down(Basis(Vector3.RIGHT, -0.45)), 0.066 - 0.012 * k, 0.05, "tongue", [G.satin(p.plum), G.satin((p.plum as Color).lightened(0.16))], p.metal, {"rows": 3, "bulge": 0.2, "edge": 0.004})
	C.gem(b, Vector3(0, 0.108, 0.1), Basis(Vector3.RIGHT, -0.2), Vector3(0.024, 0.024, 0.014), p.gem, p.metal)
	P.robe(b, Vector3(0, 0, -0.004), I, [Vector4(0.128, 0.076, 0.07, 0), Vector4(0.166, 0.084, 0.078, 0)], [white, white], {"from": 26.0, "to": 334.0, "n": 14, "steps": 1})


static func _tails(b: Dictionary, p: Dictionary) -> void:
	var green := G.satin(p.cloth)
	var dark := G.satin(p.dark)
	# Two rounded tails of the coat behind, plum inside.
	for s: float in [1.0, -1.0]:
		var from := 66.0 if s > 0.0 else 182.0
		P.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.13, 0.112, -0.004), Vector4(0.02, 0.146, 0.124, -0.008), Vector4(-0.1, 0.172, 0.152, -0.018), Vector4(-0.16, 0.18, 0.166, -0.022)], [green, green, dark], {"from": from, "to": from + 112.0, "n": 12, "steps": 4, "trim": p.metal, "band": 0.007, "side": 0.007, "lining": G.satin(p.plum), "cut": func(_f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 1.6), "drop": 0.1, "bite": 1.6})
	# A sash of plum under the belly, a purse of coins on it.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.13, 0.112, 0.006), Vector4(0.06, 0.136, 0.116, 0.004), Vector4(0.034, 0.132, 0.108, 0.0)], [G.satin(p.plum), G.satin(p.plum)], {"n": 24, "steps": 2, "trim": p.metal, "band": 0.005})
	C.circlet(b, Vector3(0, 0.085, 0.006), I, Vector2(0.13, 0.112), 0.005, p.metal, null, 24)
	var hip := Vector3(-0.112, 0.03, 0.092)
	var turn := Basis(Vector3.UP, -0.8)
	C.turn(b, hip, turn, [Vector2(0.02, 0.034), Vector2(0.026, 0.026), Vector2(0.013, 0.016), Vector2(0.034, -0.004), Vector2(0.044, -0.036), Vector2(0.03, -0.062), Vector2(0.0, -0.068)], [p.leather, p.leather, p.leather, (p.leather as Color).lightened(0.12), p.leather], 10, 1)
	C.circlet(b, hip + Vector3(0, 0.016, 0), turn, Vector2(0.015, 0.015), 0.005, p.metal, null, 8)
	_coin(b, p, hip + turn * Vector3(0, -0.034, 0.043), turn, 0.02)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var white := G.satin(p.shirt)
	var way := P.arm(side, 0.4)
	P.robe(b, Vector3.ZERO, way, [Vector4(0.054, 0.026, 0.028, 0), Vector4(0.02, 0.06, 0.066, 0), Vector4(-0.05, 0.078, 0.082, -0.002), Vector4(-0.12, 0.092, 0.09, 0.002), Vector4(-0.17, 0.068, 0.076, 0.012)], [white, white, white.darkened(0.05)], {"n": 16, "steps": 5, "folds": 5.0, "deep": 0.04})
	C.circlet(b, way * Vector3(0, -0.044, -0.002), way, Vector2(0.079, 0.083), 0.0085, p.metal, G.satin(p.cloth), 14)
	C.circlet(b, way * Vector3(0, -0.17, 0.012), way, Vector2(0.068, 0.076), 0.01, p.metal, G.satin(p.plum), 14)


static func _head(b: Dictionary, p: Dictionary) -> void:
	# The top hat, small, set jauntily on the curls.
	var t := Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, -0.14)
	var at := Vector3(0.03, 0.305, -0.004)
	var green: Color = p.cloth
	C.brim(b, at, t, Vector2(0.104, 0.1), func(_a: float) -> float: return 0.054, func(a: float) -> float: return 0.012 + 0.018 * absf(sin(a)), green, G.satin(p.plum), p.metal, 18, 0.008)
	C.turn(b, at, t, [Vector2(0.0, 0.162), Vector2(0.112, 0.162), Vector2(0.119, 0.156), Vector2(0.116, 0.15), Vector2(0.104, 0.08), Vector2(0.106, 0.0)], [green.lightened(0.05), green.lightened(0.05), p.metal, green, green, green.darkened(0.12)], 16)
	P.robe(b, at, t, [Vector4(0.052, 0.107, 0.107, 0), Vector4(0.028, 0.111, 0.111, 0), Vector4(0.004, 0.111, 0.111, 0)], [G.satin(p.plum), G.satin(p.plum)], {"n": 16, "steps": 2, "trim": p.metal, "band": 0.005})
	_coin(b, p, at + t * R.turned(24.0) * Vector3(0, 0.032, 0.112), t * R.turned(24.0), 0.03)
	P.glasses(b, 0.088, 0.072, 0.148, 0.05, 0.0052, p.metal, 0.2, Vector3(0.158, 0.075, 0.02))
	# The moustache, waxed to two curls.
	for s: float in [-1.0, 1.0]:
		P.tress(b, [Vector3(s * 0.002, 0.026, 0.146), Vector3(s * 0.034, 0.022, 0.15), Vector3(s * 0.07, 0.014, 0.138), Vector3(s * 0.098, 0.03, 0.124), Vector3(s * 0.096, 0.054, 0.12), Vector3(s * 0.08, 0.05, 0.128)], [0.008, 0.015, 0.012, 0.007, 0.005, 0.003], p.hair, (p.hair as Color).lightened(0.12), 2, 6)


static func _key(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, s: float, kind: int) -> void:
	var gold: Color = p.metal if kind % 2 == 0 else p.edge
	# The bow (a ring, a heart, a clover), the shank, two wards.
	if kind % 3 == 1:
		for k in 3:
			C.hoop(b, at + basis * (R.spun(120.0 * k) * Vector3(0, s * 0.15, 0)), basis, s * 0.13, s * 0.045, gold, 0.0, 360.0, 6)
	else:
		C.hoop(b, at, basis, s * 0.24, s * 0.06, gold, 0.0, 360.0, 10)
		C.ball(b, at, s * 0.1, p.gem if kind == 0 else gold, 5)
	R.lathe(b, at, basis, [[-s * 0.22, s * 0.075, gold], [-s * 0.3, s * 0.1, gold], [-s * 0.36, s * 0.055, gold], [-s * 1.16, s * 0.05, gold]], 5)
	for w in [[-0.78, 0.2], [-1.0, 0.26]]:
		C.tablet(b, at + basis * Vector3(s * float(w[1]) * 0.5, s * float(w[0]), 0.006), basis, s * float(w[1]), s * 0.13, 0.0, [[0.0, -0.012, gold.darkened(0.1)], [0.0, 0.0, gold.lightened(0.1)]])
		C.tablet(b, at + basis * Vector3(s * float(w[1]) * 0.5, s * float(w[0]), -0.006), basis * Basis(Vector3.UP, PI), s * float(w[1]), s * 0.13, 0.0, [[0.0, 0.0, gold.lightened(0.1)]])


static func _keys(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 0) * Basis(Vector3.UP, -0.35)
	var hub := P.fist() + up * Vector3(-0.012, -0.076, 0.012)
	C.hoop(b, hub, up, 0.084, 0.009, p.metal, 0.0, 360.0, 22)
	var spread := [-54.0, -26.0, 0.0, 27.0, 56.0]
	for k in 5:
		var deg: float = spread[k]
		var a := deg_to_rad(180.0 - deg)
		var way := up * Basis(Vector3.BACK, deg_to_rad(deg) * 0.62) * Basis(Vector3.UP, [0.5, -0.3, 0.2, -0.4, 0.3][k])
		var s: float = [0.1, 0.118, 0.138, 0.12, 0.1][k]
		_key(b, p, hub + up * Vector3(sin(a) * 0.084, cos(a) * 0.084, 0) - way.y * s * 0.16 + way.z * 0.006 * (k % 2), way, s, k)


static func _ledger(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 0, true) * Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, -0.3) * Basis(Vector3.BACK, 0.14)
	var at := P.fist(true) + up * Vector3(-0.012, 0.062, 0.03)
	P.book(b, at, up, Vector3(0.136, 0.178, 0.042), p.leather, p.metal, p.page)
	_coin(b, p, at + up * Vector3(0, 0.012, 0.024), up, 0.036)
	C.strip(b, [at + up * Vector3(0.03, -0.084, 0.0), at + up * Vector3(0.032, -0.12, 0.004), at + up * Vector3(0.036, -0.14, 0.004)], up.z, 0.014, [G.satin(p.cloth), G.satin(p.cloth)], {"end": "swallow", "tip": 0.008, "bulge": 0.1})
