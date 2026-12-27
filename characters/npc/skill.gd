extends RefCounted
## ปรมาจารย์สกิล: the sorceress from whom every spell of the land was learnt. A great hat full
## of night, crystals growing out of its band and a moon on its bent tip; a gown that begins
## in indigo and ends in dawn; her book open in the air above one hand, turning its own
## pages, and a small captive star over the other.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": Color("ffe6d8"), "hair_tint": Color("9a6cf0"), "eye_tint": Color("9a5ae0"), "acc": 0}}
const CLOTH := {"cloth": Color("5a3fae"), "sheen": 0.15, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("f4c866"), "edge": Color("ffeeb0"), "cloth": Color("4b2fa8"), "gem": Color("7fe8ff"), "dark": Color("2a1a6a"), "light": Color("e6c8ff"),
	"violet": Color("8a4fd8"), "dawn": Color("ef8fd0"), "lilac": Color("d9c2ff"), "rose": Color("ff6fc0"), "paper": Color("fff3dd")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _bodice(b, p)
		"belt": _gown(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _hat(b, p)
		"held_r": _star(b, p)
		"held_l": _book(b, p)


static func _bodice(b: Dictionary, p: Dictionary) -> void:
	var night := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.075, 0.086, 0.084, -0.004), Vector4(0.03, 0.112, 0.098, -0.004), Vector4(-0.05, 0.119, 0.101, -0.006), Vector4(-0.135, 0.117, 0.1, -0.01)], [night, night, F.satin((p.cloth as Color).lerp(p.violet, 0.4))], {"n": 20, "steps": 3})
	# The stomacher, laced in gold, and the neckline's border.
	C.petal(b, Vector3(0, -0.14, 0.092), I, 0.196, 0.13, "flare", [F.satin(p.violet), F.satin(p.lilac)], p.metal, {"rows": 4, "edge": 0.007, "bulge": 0.09, "lean": -0.004})
	for k in 3:
		var y := -0.1 + 0.042 * k
		for s: float in [-1.0, 1.0]:
			C.strip(b, [Vector3(-s * 0.03, y - 0.012, 0.108), Vector3(0, y, 0.113), Vector3(s * 0.034, y + 0.014, 0.108)], Vector3(0, 0, 1), 0.0065, [p.metal, p.metal], {"bulge": 0.6})
	# A collar standing like petals, and the capelet of night sky behind it.
	C.ring(b, Vector3(0, 0, -0.012), I, 0.07, Vector2(0.09, 0.086), 7, 0.11, 0.074, "lotus", [night, F.satin(p.violet)], p.metal, 24.0, 62.0, 298.0, {"rows": 4, "edge": 0.006, "both": true, "back": F.satin(p.lilac), "tall": func(d: float) -> float: return 0.72 + 0.28 * cos(deg_to_rad(d - 180.0))})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.082, 0.096, 0.092, -0.006), Vector4(0.03, 0.146, 0.122, -0.008), Vector4(-0.05, 0.17, 0.144, -0.014)], [F.satin(p.dark), night, F.satin(p.violet)], {"from": 58.0, "to": 302.0, "n": 20, "steps": 3, "trim": p.metal, "band": 0.007, "cut": "points", "teeth": 6.0, "drop": 0.03, "lining": F.satin(p.lilac)})
	C.gem(b, Vector3(0, 0.064, 0.092), Basis(Vector3.RIGHT, -0.3), Vector3(0.036, 0.048, 0.024), p.gem, p.metal, "drop", 8)
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.09, 0.074, 0.02), Vector3(s * 0.064, 0.074, 0.07), Vector3(s * 0.01, 0.072, 0.09)], [Vector3(s, 0.4, 0.3), Vector3(0, 0.3, 1)], 0.013, [p.metal, p.metal], {"bulge": 0.5})


## Three gowns, one over another, each a later hour of the night.
static func _gown(b: Dictionary, p: Dictionary) -> void:
	var night := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.122, 0.1, -0.012), Vector4(0.03, 0.15, 0.136, -0.012), Vector4(-0.1, 0.186, 0.18, -0.01), Vector4(-0.262, 0.236, 0.238, 0.0)], [F.satin(p.violet), F.satin(p.dawn), F.satin((p.dawn as Color).lightened(0.35))], {"n": 32, "steps": 4, "folds": 8.0, "deep": 0.05, "trim": p.metal, "band": 0.01, "lining": F.satin(p.violet)})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.136, 0.126, 0.104, -0.012), Vector4(0.03, 0.156, 0.142, -0.012), Vector4(-0.08, 0.192, 0.184, -0.01), Vector4(-0.176, 0.228, 0.224, -0.006)], [night, F.satin((p.cloth as Color).lerp(p.violet, 0.5)), F.satin(p.violet)], {"from": 26.0, "to": 334.0, "n": 32, "steps": 4, "folds": 7.0, "deep": 0.05, "trim": p.metal, "band": 0.009, "cut": "points", "teeth": 8.0, "drop": 0.036, "lining": F.satin(p.lilac), "inset": 0.008})
	# A girdle of stars.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.144, 0.123, 0.103, -0.012), Vector4(0.108, 0.133, 0.112, -0.012)], [F.satin(p.dark), F.satin(p.dark)], {"n": 20, "steps": 1, "trim": p.metal, "band": 0.007})
	C.circlet(b, Vector3(0, 0.145, -0.012), I, Vector2(0.123, 0.103), 0.006, p.metal, null, 20)
	C.plaque(b, Vector3(0, 0.12, 0.102), I, C.star_line(0.05, 5, 0.5), p.metal, null, 0.01)
	C.gem(b, Vector3(0, 0.12, 0.112), I, Vector3(0.026, 0.026, 0.016), p.gem, null, "oval", 7)
	for s: float in [-1.0, 1.0]:
		C.plaque(b, Vector3(s * 0.094, 0.064, 0.094), Basis(Vector3.UP, s * 0.7), C.star_line(0.022, 5, 0.46), p.edge, null, 0.006)
		C.plaque(b, Vector3(s * 0.128, -0.02, 0.12), Basis(Vector3.UP, s * 0.75) * Basis(Vector3.RIGHT, -0.25), C.star_line(0.026, 4, 0.36), p.edge, null, 0.006)
		C.plaque(b, Vector3(s * 0.112, -0.094, 0.166), Basis(Vector3.UP, s * 0.58) * Basis(Vector3.RIGHT, -0.3), C.star_line(0.018, 4, 0.36), p.edge, null, 0.005)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var night := F.satin(p.cloth)
	G.sleeve(b, side, [Vector4(0.04, 0.03, 0.034, 0), Vector4(0.014, 0.062, 0.064, 0), Vector4(-0.036, 0.07, 0.072, 0), Vector4(-0.066, 0.044, 0.046, 0)], [night.lightened(0.05), night, F.satin(p.violet)], {"n": 14, "steps": 4, "folds": 7.0, "deep": 0.06})
	G.sleeve(b, side, [Vector4(-0.062, 0.045, 0.047, 0), Vector4(-0.1, 0.062, 0.068, 0), Vector4(-0.15, 0.094, 0.11, 0)], [F.satin(p.violet), F.satin(p.dawn)], {"n": 14, "steps": 3, "trim": p.metal, "band": 0.008, "lining": F.satin(p.lilac), "inset": 0.007, "cut": "back", "drop": 0.07})
	var way := Basis(Vector3.BACK, side * G.ARM)
	C.circlet(b, way * Vector3(0, -0.064, 0), way, Vector2(0.046, 0.048), 0.007, p.metal, null, 12)


static func _hat(b: Dictionary, p: Dictionary) -> void:
	var night := F.satin(p.cloth)
	var lean := Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, -0.08)
	var at := Vector3(-0.012, 0.232, -0.03)
	var reach := func(a: float) -> float: return 0.176 + 0.022 * cos(a * 2.0) + 0.012 * sin(a * 3.0)
	var lift := func(a: float) -> float: return -0.03 + 0.032 * cos(a) + 0.018 * sin(a * 3.0 + 0.6)
	C.brim(b, at, lean, Vector2(0.184, 0.184), reach, lift, night, F.satin(p.violet), p.metal, 28, 0.013)
	# The cone, folding over on itself.
	var spine := [at + lean * Vector3(0, -0.012, 0), at + lean * Vector3(0, 0.07, 0), at + lean * Vector3(0.004, 0.16, -0.02), at + lean * Vector3(0.024, 0.25, -0.05), at + lean * Vector3(0.076, 0.32, -0.09), at + lean * Vector3(0.144, 0.336, -0.12), at + lean * Vector3(0.196, 0.3, -0.13)]
	R.tube(b, spine, [0.192, 0.178, 0.138, 0.094, 0.058, 0.032, 0.008], [F.satin(p.dark), night, night, F.satin((p.cloth as Color).lerp(p.violet, 0.6)), F.satin(p.violet)], 14)
	R.band(b, at + lean.y * 0.034, lean, Vector2(0.183, 0.183), [[0.03, -0.006], [0.0, 0.008], [-0.03, 0.006]], [F.satin(p.violet), F.satin((p.violet as Color).lightened(0.1)), F.satin(p.violet)], 20)
	for y: float in [0.064, 0.004]:
		C.circlet(b, at + lean.y * y, lean, Vector2(0.186 if y < 0.03 else 0.177, 0.186 if y < 0.03 else 0.177), 0.006, p.metal, null, 20)
	# Crystals grown out of the band over her left brow, a star at their root.
	var root := at + lean * Vector3(0.118, 0.034, 0.142)
	var out := lean * Basis(Vector3.UP, 0.7)
	for q in [[Vector3(0, 1, 0.3), 0.16, 0.046, p.gem], [Vector3(-0.5, 0.8, 0.35), 0.108, 0.036, F.gem(p.rose)], [Vector3(0.55, 0.8, 0.3), 0.116, 0.038, F.gem(p.lilac)], [Vector3(-0.9, 0.25, 0.4), 0.07, 0.028, p.gem], [Vector3(0.95, 0.3, 0.35), 0.074, 0.028, F.gem(p.rose)]]:
		K.crystal(b, root, (out * (q[0] as Vector3)).normalized(), q[1], q[2], q[3], 0.4, 6)
	C.plaque(b, root + out.z * 0.022, out, C.star_line(0.05, 5, 0.5), p.metal, null, 0.011)
	C.gem(b, root + out.z * 0.034, out, Vector3(0.026, 0.026, 0.016), F.gem(p.rose), p.edge, "oval", 7)
	# Stars on the cone, the moon at its tip.
	for q in [[-0.09, 0.13, 0.116, 0.028], [0.02, 0.2, 0.09, 0.022], [-0.135, 0.075, 0.115, 0.018]]:
		var v := Vector3(q[0], q[1], q[2])
		C.plaque(b, at + lean * v, lean * Basis(Vector3.UP, atan2(v.x, v.z)) * Basis(Vector3.RIGHT, -0.45), C.star_line(q[3], 5, 0.46), p.edge, null, 0.006)
	var tip: Vector3 = spine[-1]
	R.tube(b, [tip, tip + Vector3(0.012, -0.05, 0)], [0.003, 0.003], [p.metal, p.metal], 3)
	B.moon(b, tip + Vector3(0.014, -0.094, 0), Basis(Vector3.BACK, 1.2), 0.048, p.metal, 0.3)


static func _star(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, -1.0)
	var at := G.grip(-1.0) + w * Vector3(-0.01, 0.108, 0.02)
	R.ball(b, at, 0.042, [Color("ffffff"), Color("d8f6ff"), p.gem], 10, 6, w, 1.0, true)
	for k in 4:
		C.beam(b, at, w * Basis(Vector3.UP, 0.3), PI * 0.5 * k, 0.03, 0.055, 0.032, F.gem(p.gem))
	C.hoop(b, at, w * Basis(Vector3.RIGHT, 1.15) * Basis(Vector3.UP, 0.4), 0.074, 0.005, p.metal, 0.0, 360.0, 18)
	R.ball(b, at + w * Basis(Vector3.RIGHT, 1.15) * Basis(Vector3.UP, 0.4) * Vector3(0.074, 0, 0), 0.012, [p.rose], 6, 4, I, 1.0, true)


static func _book(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, 1.0)
	var at := G.grip(1.0) + w * Vector3(0.012, 0.074, 0.05)
	var lie := w * Basis(Vector3.UP, 0.22) * Basis(Vector3.RIGHT, 0.5)
	G.book(b, at, lie, 0.25, 0.165, F.satin(p.dark), p.paper, Color("8a5fc8"), p.metal, F.satin(p.rose))
	# What she was reading rises off the page.
	for q in [[Vector3(-0.05, 0.07, 0.0), 0.024, p.gem], [Vector3(0.036, 0.1, -0.02), 0.019, p.edge], [Vector3(-0.004, 0.145, -0.01), 0.015, p.rose]]:
		for f: float in [0.0, PI]:
			C.K.board(b, at + w * (q[0] as Vector3), w * Basis(Vector3.UP, f + 0.2), C.star_line(q[1], 4, 0.32), [[1.0, 0.0, Color(q[2], 1.0)], [0.0, 0.004, Color.WHITE]], Vector2.ZERO, true)
