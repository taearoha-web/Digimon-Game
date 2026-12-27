extends RefCounted
## A townswoman: the grandmother of half the street, white hair in a bun, round spectacles,
## a fringed shawl of her own knitting and a walking stick.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": Color("f6d2bc"), "hair_tint": Color("f1eff4"), "eye_tint": Color("6f8fb0"), "acc": 0}}
const CLOTH := {"cloth": Color("8a6f94"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 0.9
const IDLE := "Idle"
const PALETTE := {"metal": Color("d9b25a"), "edge": Color("f2d78c"), "cloth": Color("7a5c8e"), "gem": Color("e08aa8"), "dark": Color("57406a"), "light": Color("fff2c0"),
	"cream": Color("fbf3e6"), "shawl": Color("c9506e"), "rose": Color("f0a0b4"), "wood": Color("7a4c2c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	match part:
		"chest":
			G.bodice(b, [p.cloth, p.cloth], {"n": 14, "steps": 2})
			# The shawl: a deep triangle over the back, its ends crossed and pinned before.
			C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.13, 0.09, 0.086, 0), Vector4(0.088, 0.136, 0.124, 0), Vector4(0.03, 0.172, 0.156, 0), Vector4(-0.05, 0.19, 0.178, 0)], [p.shawl, p.shawl, p.shawl], {"n": 24, "steps": 4, "cut": "back", "drop": 0.12, "bite": 1.6, "line": [p.rose, 0.018], "trim": p.cream, "band": 0.012})
			for k in 15:
				var a := deg_to_rad(68.0 + 16.0 * k)
				var u := pow(0.5 - 0.5 * cos(a), 1.6)
				var at := Vector3(sin(a) * 0.194, -0.052 - 0.12 * u, cos(a) * 0.184 - 0.012)
				C.strip(b, [at, at + Vector3(sin(a) * 0.008, -0.04, cos(a) * 0.008)], Vector3(sin(a), 0, cos(a)), 0.014, [p.cream, p.rose], {"cols": 1, "end": "point", "tip": 0.012})
			for s: float in [-1.0, 1.0]:
				C.strip(b, Tailor.curve([Vector3(s * 0.13, 0.092, 0.046), Vector3(s * 0.086, 0.056, 0.138), Vector3(-s * 0.012, -0.016, 0.172 + 0.005 * s), Vector3(-s * 0.052, -0.1, 0.18)], 2), Vector3(0, 0.2, 1), 0.074, [p.shawl, p.shawl], {"cols": 2, "trim": p.cream, "edge": 0.008, "end": "swallow", "tip": 0.02, "bulge": 0.16})
			C.brooch(b, Vector3(0, -0.004, 0.186), I, 0.026, p.metal, p.gem, 5)
			C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.142, 0.072, 0.07, 0), Vector4(0.1, 0.08, 0.078, 0)], [p.cream, p.cream], {"n": 12, "steps": 1})
		"belt":
			G.skirt(b, -0.235, 0.215, [p.cloth, p.cloth, p.dark], 0.0, {"n": 28, "steps": 3, "folds": 9.0, "deep": 0.05, "trim": p.dark, "band": 0.012, "line": [p.rose, 0.03]})
			G.apron(b, 0.27, 0.19, p.cream, p.rose, 0.142)
			C.plaque(b, Vector3(0.028, -0.036, 0.2), Basis(Vector3.RIGHT, -0.2), [Vector2(-0.036, 0.03), Vector2(0.036, 0.03), Vector2(0.03, -0.034), Vector2(-0.03, -0.034)], p.rose, p.cream, 0.004, 0.84)
		"pauldron":
			G.sleeve(b, side, [[0.03, 0.03], [0.0, 0.07], [-0.08, 0.072], [-0.15, 0.066]], [p.cloth, p.cloth], {"n": 12, "steps": 1, "trim": p.cream, "band": 0.014})
		"helm":
			# The bun behind, a ribbon and two needles through it, the spectacles.
			var at := Vector3(-0.012, 0.27, -0.185)
			var white := Color("f4f2f6")
			C.ball(b, at, 0.092, white, 10)
			for k in 3:
				C.hoop(b, at, Basis(Vector3(0.4, 0.2, 1).normalized(), 1.1 * k) * Basis(Vector3.UP, 0.6), 0.088, 0.012, Color("d9d6e2"), 0.0, 360.0, 12, false, 0.9)
			C.hoop(b, at + Vector3(0, -0.012, 0.054), Basis(Vector3.RIGHT, 0.5), 0.076, 0.016, p.shawl, 0.0, 360.0, 14)
			for s: float in [-1.0, 1.0]:
				G.bough(b, [at + Vector3(-s * 0.09, -0.05, -0.02), at + Vector3(s * 0.13, 0.085, -0.02)], 0.007, 0.007, [p.wood], 1, 5)
				C.ball(b, at + Vector3(s * 0.134, 0.088, -0.02), 0.016, p.gem, 6)
			G.spectacles(b, Vector3(0.06, 0.088, 0.128), 0.041, p.metal)
		"held_r":
			var h := G.hand(1, "Idle", -1.0)
			G.bough(b, [h * Vector3(-0.02, -0.355, 0.05), h * Vector3(-0.004, -0.14, 0.012), h * Vector3(0, 0.03, 0), h * Vector3(0.0, 0.075, 0.004), h * Vector3(-0.004, 0.1, 0.034), h * Vector3(-0.006, 0.09, 0.076)], 0.014, 0.016, [(p.wood as Color).darkened(0.15), p.wood, (p.wood as Color).lightened(0.15)], 3, 7)
			C.turn(b, h * Vector3(-0.02, -0.35, 0.05), h.basis, [Vector2(0.017, 0.02), Vector2(0.018, 0.0), Vector2(0.0, -0.008)], [p.metal, p.metal, p.metal], 6)
