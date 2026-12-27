extends RefCounted
## ผู้ดูแลสนามประลอง: the old champion who keeps the ring. Curly hair behind a headband, a
## red-and-gold ring robe open over his bare chest, the champion's belt with its great gold
## plate, a towel round his neck and the mallet of the gong in his hand.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 0, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("a65a32"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.07
const IDLE := "Idle"
const PALETTE := {"metal": Color("f2b93c"), "edge": Color("ffe08a"), "cloth": Color("d3202c"), "gem": Color("3fb0ff"), "dark": Color("8c1220"), "light": Color("ffe9a8"),
	"skin": Color("a4562f"), "cream": Color("fff6e6"), "wood": Color("7c4a2a")}
const PARTS := ["chest", "belt", "pauldron", "helm", "shoe", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var red := F.satin(p.cloth)
	var dark := F.satin(p.dark)
	var skin: Color = p.skin
	match part:
		"chest":
			_chest(b, p, red, dark, skin)
		"belt":
			_belt(b, p, red, dark, skin)
		"pauldron":
			G.sleeve(b, side, [[0.036, 0.03], [0.012, 0.074], [-0.05, 0.084], [-0.13, 0.098]], [red, red, red], {"n": 16, "trim": p.metal, "band": 0.018, "lining": p.metal})
		"helm":
			_band(b, p, red)
		"shoe":
			G.shoe(b, side, Color("b3141f"), p.metal, {"sole": p.cream})
		"held_r":
			_mallet(b, p, red)


static func _chest(b: Dictionary, p: Dictionary, red: Color, dark: Color, skin: Color) -> void:
	# The bare chest: its two broad muscles and three rows on the belly.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.064, 0.06, -0.01), Vector4(0.09, 0.078, 0.076, G.CZ), Vector4(0.05, 0.11, 0.108, G.CZ), Vector4(-0.02, 0.122, 0.124, G.CZ), Vector4(-0.13, 0.13, 0.13, G.CZ)], [skin, skin], {"n": 14, "steps": 2, "from": -100.0, "to": 100.0})
	for s: float in [-1.0, 1.0]:
		H.dome(b, Vector3(s * 0.044, 0.014, 0.064), Basis(Vector3.UP, s * 0.24) * Basis(Vector3.BACK, s * 0.1), Vector3(0.056, 0.05, 0.07), 88.0, 78.0, -70.0, [skin.lightened(0.07), skin.lightened(0.04), skin.darkened(0.16)], null, 0.0, 0.0, 9, 4)
		for k in 2:
			H.dome(b, Vector3(s * 0.027, -0.056 - 0.04 * k, 0.098), Basis(Vector3.UP, s * 0.16), Vector3(0.027, 0.02, 0.03), 80.0, 76.0, -66.0, [skin.lightened(0.05), skin, skin.darkened(0.14)], null, 0.0, 0.0, 6, 3)
	# The robe, its broad golden facings running down from the neck.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.104, 0.086, 0.084, -0.014), Vector4(0.06, 0.124, 0.114, -0.014), Vector4(-0.03, 0.142, 0.136, -0.014), Vector4(-0.13, 0.152, 0.15, -0.014)], [red, red, red], {"from": 47.0, "to": 313.0, "n": 18, "steps": 3, "lining": dark})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.02, 0.134, -0.098), Vector3(s * 0.086, 0.126, -0.036), Vector3(s * 0.092, 0.092, 0.052), Vector3(s * 0.098, 0.03, 0.104), Vector3(s * 0.102, -0.05, 0.116), Vector3(s * 0.104, -0.13, 0.12)], 2), Tailor.curve([Vector3(0, 0.4, -1), Vector3(s, 0.6, 0), Vector3(s * 0.5, 0.5, 0.8), Vector3(s * 0.4, 0.1, 1), Vector3(s * 0.5, 0, 1), Vector3(s * 0.5, 0, 1)], 2), 0.05, [p.metal, p.metal], {"trim": p.edge, "edge": 0.006, "bulge": 0.1})
		# The towel over it.
		C.strip(b, Tailor.curve([Vector3(s * 0.01, 0.152, -0.112), Vector3(s * 0.092, 0.142, -0.05), Vector3(s * 0.104, 0.106, 0.05), Vector3(s * 0.098, 0.05, 0.118), Vector3(s * 0.096, -0.03 - 0.03 * s, 0.136), Vector3(s * 0.098, -0.09 - 0.03 * s, 0.14)], 2), Tailor.curve([Vector3(0, 0.5, -1), Vector3(s, 0.8, 0), Vector3(s * 0.5, 0.8, 0.8), Vector3(s * 0.3, 0.2, 1), Vector3(s * 0.3, 0, 1), Vector3(s * 0.3, 0, 1)], 2), 0.066, [p.cream, p.cream, p.cream, p.cream], {"bulge": 0.22, "cols": 3})
		for k in 2:
			C.strip(b, [Vector3(s * 0.098 - 0.034, -0.062 - 0.03 * s - 0.014 * k, 0.142), Vector3(s * 0.098, -0.062 - 0.03 * s - 0.014 * k, 0.152), Vector3(s * 0.098 + 0.034, -0.062 - 0.03 * s - 0.014 * k, 0.142)], Vector3(0, 0, 1), 0.007, [p.cloth, p.cloth], {"cols": 1})
	# On the back, the ring's sign: a star in a laurel.
	var back := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.06)
	C.plaque(b, Vector3(0, -0.03, -0.155), back, C.star_line(0.062, 5, 0.46), p.metal, p.cream, 0.008, 0.7)
	for s: float in [-1.0, 1.0]:
		for k in 5:
			var a := 0.5 + 0.44 * k
			C.petal(b, Vector3(s * sin(a) * 0.088, -0.03 - cos(a) * 0.088, -0.152 + 0.012 * absf(sin(a))), back * Basis(Vector3.BACK, s * (a - PI * 0.5 + 0.5)), 0.048, 0.022, "leaf", [p.metal, p.edge], null, {"rows": 2})


static func _belt(b: Dictionary, p: Dictionary, red: Color, dark: Color, skin: Color) -> void:
	# The robe's skirt, its lining dark, the white trunks before.
	G.skirt(b, -0.215, 0.2, [red, red, red], 27.0, {"n": 26, "grow": 0.016, "trim": p.metal, "band": 0.022, "lining": dark, "folds": 6.0})
	G.skirt(b, -0.13, 0.17, [p.cream, p.cream, p.cream], 0.0, {"from": -62.0, "to": 62.0, "n": 14, "steps": 2, "folds": 3.0, "trim": p.metal, "band": 0.018})
	C.strip(b, C.fall(Vector3(0, 0.05, 0.142), I, 0.17, 0.034, 0.0, 3), Vector3(0, 0, 1), 0.022, [p.cloth, p.cloth], {"cols": 1})
	# The champion's belt: white leather, side plates, the great plate with its star.
	C.circlet(b, Vector3(0, 0.09, G.HZ), I, Vector2(0.158, 0.152), 0.03, p.metal, p.dark, 22)
	for a: float in [-54.0, 54.0, -98.0, 98.0]:
		var r := deg_to_rad(a)
		C.plaque(b, Vector3(sin(r) * 0.162, 0.09, cos(r) * 0.156 + G.HZ), Basis(Vector3.UP, r), C.round_line(0.034, 0.036, 8), p.metal, p.cloth, 0.008, 0.66)
	var face := Basis(Vector3.RIGHT, -0.06)
	C.plaque(b, Vector3(0, 0.092, 0.146), face, C.star_line(0.094, 12, 0.88), p.metal, p.edge, 0.014, 0.78)
	C.plaque(b, Vector3(0, 0.092, 0.162), face, C.round_line(0.058, 0.058, 14), p.edge, p.cloth, 0.006, 0.84)
	C.plaque(b, Vector3(0, 0.092, 0.168), face, C.star_line(0.046, 5, 0.46), p.edge, null, 0.01, 0.5)
	for k in 4:
		var r := PI * 0.25 + PI * 0.5 * k
		C.gem(b, Vector3(sin(r) * 0.074, 0.092 + cos(r) * 0.074, 0.16), face, Vector3(0.016, 0.016, 0.01), p.gem, null, "oval", 5)


## The headband, knotted behind.
static func _band(b: Dictionary, p: Dictionary, red: Color) -> void:
	var lean := Basis(Vector3.RIGHT, -0.16)
	var at := Vector3(-0.008, 0.176, -0.018)
	C.robe(b, at, lean, [Vector4(0.026, 0.182, 0.184, 0), Vector4(0.0, 0.19, 0.19, 0), Vector4(-0.026, 0.186, 0.186, 0)], [red, red, red], {"n": 24, "steps": 1})
	for y: float in [0.024, -0.024]:
		C.robe(b, at, lean, [Vector4(y + 0.005, 0.187, 0.188, 0), Vector4(y - 0.005, 0.189, 0.19, 0)], [p.metal, p.metal], {"n": 24, "steps": 1})
	C.plaque(b, at + lean * Vector3(0, 0, 0.192), lean, C.star_line(0.036, 5, 0.46), p.metal, null, 0.01, 0.5)
	var knot := at + lean * Vector3(0.03, 0, -0.194)
	C.ball(b, knot, 0.022, red, 7)
	for s: float in [-1.0, 1.0]:
		C.strip(b, [knot, knot + Vector3(s * 0.05 + 0.02, -0.06, -0.05), knot + Vector3(s * 0.07 + 0.03, -0.16, -0.05), knot + Vector3(s * 0.085 + 0.05, -0.24, -0.085)], Vector3(0, 0.2, -1), 0.042, [red, p.cloth], {"cols": 2, "end": "swallow", "tip": 0.025, "trim": p.metal, "edge": 0.005})


static func _mallet(b: Dictionary, p: Dictionary, red: Color) -> void:
	var h := G.hand(0, "Idle", -1.0) * Transform3D(Basis(Vector3.BACK, 0.3) * Basis(Vector3.RIGHT, 0.5), Vector3.ZERO)
	G.bough(b, [h * Vector3(0, -0.14, 0), h * Vector3(0, 0.24, 0)], 0.014, 0.0115, [p.wood, (p.wood as Color).lightened(0.2)], 1, 7)
	C.ball(b, h * Vector3(0, -0.145, 0), 0.02, p.metal, 6)
	# The padded head: white felt bound in red and gold.
	C.turn(b, h * Vector3(0, 0.28, 0), h.basis, [Vector2(0.0, 0.066), Vector2(0.034, 0.06), Vector2(0.062, 0.036), Vector2(0.07, 0.0), Vector2(0.062, -0.036), Vector2(0.034, -0.06), Vector2(0.014, -0.066)], [red, red, p.cream, p.cream, p.cream, red, red], 12)
	C.turn(b, h * Vector3(0, 0.28, 0), h.basis, [Vector2(0.0695, 0.012), Vector2(0.074, 0.0), Vector2(0.0695, -0.012)], [p.metal, p.edge, p.metal], 12)
	C.turn(b, h * Vector3(0, 0.216, 0), h.basis, [Vector2(0.014, 0.012), Vector2(0.022, 0.0), Vector2(0.014, -0.012)], [p.metal, p.edge, p.metal], 7)
