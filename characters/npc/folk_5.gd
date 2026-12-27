extends RefCounted
## A townsman: the gardener, under a broad straw hat with a daisy in its band, his apron's
## pocket full of cuttings, the watering can in his hand.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const LOOK := {"gender": 0, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("a65a32"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("d9b25a"), "edge": Color("f2d78c"), "cloth": Color("3f8f4a"), "gem": Color("ffffff"), "dark": Color("2a6638"), "light": Color("fff2c0"),
	"cream": Color("f7ecd4"), "straw": Color("ecc873"), "can": Color("5f9fb4"), "leaf": Color("6cc04e"), "red": Color("e8604a"), "hide": Color("7a4c2c"), "check": Color("e9a13c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var green: Color = p.cloth
	match part:
		"chest":
			# An ochre shirt, the bib and braces of his green dungarees, a red neckerchief.
			G.bodice(b, [p.check, p.check], {"n": 14, "steps": 2})
			C.robe(b, Vector3.ZERO, I, [Vector4(-0.03, 0.13, 0.126, G.CZ), Vector4(-0.13, 0.138, 0.138, G.CZ)], [green, green], {"n": 16, "steps": 1})
			C.strip(b, [Vector3(0, 0.042, 0.116), Vector3(0, -0.02, 0.134), Vector3(0, -0.1, 0.14)], Vector3(0, 0, 1), 0.14, [green, green], {"cols": 4, "trim": p.dark, "edge": 0.007, "bulge": -0.12})
			C.strip(b, [Vector3(0, -0.02, 0.14), Vector3(0, -0.076, 0.146)], Vector3(0, 0, 1), 0.08, [green.lightened(0.1), green.lightened(0.1)], {"cols": 2, "trim": p.dark, "edge": 0.005, "bulge": 0.1})
			for s: float in [-1.0, 1.0]:
				C.strip(b, Tailor.curve([Vector3(s * 0.056, 0.036, 0.122), Vector3(s * 0.08, 0.1, 0.036), Vector3(s * 0.056, 0.06, -0.116), Vector3(s * 0.03, -0.06, -0.142)], 2), Tailor.curve([Vector3(0, 0.3, 1), Vector3(s * 0.4, 1, 0), Vector3(0, 0.4, -1), Vector3(0, 0, -1)], 2), 0.034, [green, green], {"cols": 1})
				C.ball(b, Vector3(s * 0.056, 0.03, 0.13), 0.012, p.metal, 6)
			C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.122, 0.08, 0.078, 0), Vector4(0.098, 0.106, 0.1, 0), Vector4(0.074, 0.108, 0.106, 0)], [p.red, p.red], {"n": 14, "steps": 1})
			for s: float in [-1.0, 1.0]:
				G.leaf(b, Vector3(0, 0.08, 0.108), C.down(Basis(Vector3.BACK, s * 0.55)), 0.058, 0.034, p.red)
			# Cuttings in the pocket.
			for k in 3:
				G.leaf(b, Vector3(-0.022 + 0.022 * k, -0.024, 0.148), Basis(Vector3.BACK, 0.4 - 0.4 * k) * Basis(Vector3.RIGHT, 0.2), 0.056, 0.03, p.leaf)
			G.daisy(b, Vector3(0.02, 0.018, 0.16), I, 0.026, p.gem, p.metal)
		"belt":
			G.skirt(b, -0.16, 0.212, [green, green, p.dark], 0.0, {"n": 18, "steps": 2, "folds": 4.0, "deep": 0.04, "grow": 0.022})
			G.apron(b, 0.22, 0.2, p.cream, p.hide, 0.162)
			C.strip(b, [Vector3(0, -0.004, 0.196), Vector3(0, -0.076, 0.216)], Vector3(0, 0.1, 1), 0.12, [p.cream, p.cream], {"cols": 2, "trim": p.hide, "edge": 0.005, "bulge": 0.12})
			G.belt(b, 0.096, 0.013, p.hide, p.metal, 0.024, 0.026)
			# A trowel and a pair of gloves out of the apron's pocket.
			G.bough(b, [Vector3(-0.034, -0.02, 0.208), Vector3(-0.044, 0.05, 0.202)], 0.0095, 0.0115, [p.red], 1, 6)
			for k in 3:
				G.leaf(b, Vector3(0.02 + 0.014 * k, -0.012, 0.206), Basis(Vector3.BACK, 0.2 - 0.24 * k), 0.042, 0.018, p.hide)
		"pauldron":
			G.sleeve(b, side, [[0.04, 0.03], [0.014, 0.084], [-0.06, 0.092], [-0.12, 0.084]], [p.check, p.check], {"n": 12, "steps": 1})
			G.sleeve(b, side, [[-0.1, 0.086], [-0.115, 0.094], [-0.136, 0.088]], [p.cream, p.cream], {"n": 12, "steps": 1})
		"helm":
			var at := Vector3(-0.008, 0.226, -0.034)
			var lean := Basis(Vector3.RIGHT, -0.2) * Basis(Vector3.BACK, 0.05)
			var straw: Color = p.straw
			C.turn(b, at, lean, [Vector2(0.0, 0.15), Vector2(0.09, 0.142), Vector2(0.15, 0.11), Vector2(0.172, 0.05), Vector2(0.182, 0.0)], [straw.lightened(0.1), straw, straw, straw.darkened(0.06), straw.darkened(0.1)], 18)
			C.brim(b, at, lean, Vector2(0.182, 0.182), func(a: float) -> float: return 0.128 + 0.012 * sin(a * 5.0), func(a: float) -> float: return -0.026 + 0.018 * sin(a * 2.0 + 0.6), straw, straw.darkened(0.25), straw.darkened(0.2), 24)
			C.robe(b, at, lean, [Vector4(0.052, 0.176, 0.176, 0), Vector4(0.008, 0.186, 0.186, 0)], [p.red, p.red], {"n": 20, "steps": 1})
			var spot := at + lean * Vector3(0.12, 0.036, 0.146)
			for s: float in [-1.0, 1.0]:
				G.leaf(b, spot, lean * Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, s * 1.2), 0.07, 0.034, p.leaf)
			G.daisy(b, spot + lean * Vector3(0.006, 0, 0.008), lean * Basis(Vector3.UP, 0.7), 0.054, p.gem, p.metal, 6)
		"held_r":
			_can(b, p)


## The watering can: hung by its hoop from the hand, the spout ahead.
static func _can(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Idle", -1.0)
	var can: Color = p.can
	var mid := Vector3(-0.024, -0.15, 0.03)
	C.turn(b, h * mid, h.basis, [Vector2(0.0, 0.052), Vector2(0.056, 0.05), Vector2(0.074, 0.034), Vector2(0.078, 0.03), Vector2(0.08, -0.06), Vector2(0.084, -0.064), Vector2(0.082, -0.076), Vector2(0.0, -0.076)], [Color("2f5f78"), can, can.lightened(0.2), can, can, can.lightened(0.2), can.darkened(0.15), can.darkened(0.3)], 14)
	G.bough(b, [h * (mid + Vector3(0, -0.04, 0.07)), h * (mid + Vector3(0, -0.01, 0.125)), h * (mid + Vector3(0, 0.066, 0.178))], 0.02, 0.0125, [can.darkened(0.1), can, can], 2, 7)
	C.turn(b, h * (mid + Vector3(0, 0.07, 0.182)), h.basis * Basis(Vector3.RIGHT, 0.85), [Vector2(0.0, 0.024), Vector2(0.034, 0.02), Vector2(0.036, 0.012), Vector2(0.012, -0.012)], [can.lightened(0.3), can.lightened(0.2), can, can], 9)
	var hoop := []
	for v: Vector3 in [Vector3(0, 0.04, 0.056), Vector3(0, 0.12, 0.05), Vector3(0, 0.152, 0.0), Vector3(0, 0.12, -0.06), Vector3(0, 0.02, -0.11), Vector3(0, -0.05, -0.08)]:
		hoop.append(h * (mid + v))
	G.bough(b, hoop, 0.0095, 0.0095, [can.lightened(0.1), can], 3, 5)
	G.daisy(b, h * (mid + Vector3(-0.081, -0.014, 0)), h.basis * Basis(Vector3.UP, -PI * 0.5), 0.034, p.gem, p.metal)
