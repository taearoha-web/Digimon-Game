extends RefCounted
## A child of the town: the flower girl, a wreath on her head, her basket full to the brim.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const LOOK := {"gender": 1, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("b06b42"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 0.8
const IDLE := "Idle"
const PALETTE := {"metal": Color("e0b04c"), "edge": Color("f2d78c"), "cloth": Color("ffc93c"), "gem": Color("ff7fae"), "dark": Color("e89a24"), "light": Color("fff2c0"),
	"cream": Color("fffaf0"), "leaf": Color("4faa4a"), "wicker": Color("c08a4a"), "red": Color("f05a5a"), "blue": Color("6aa8f0"), "lilac": Color("b48af0")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var blooms := [p.gem, p.cream, p.red, p.lilac, p.blue]
	match part:
		"chest":
			G.bodice(b, [p.cloth, p.cloth], {"n": 14, "steps": 2})
			# A round white collar and a bow.
			G.mantle(b, 0.034, 0.142, [p.cream, p.cream], p.gem, {"n": 20, "steps": 2, "cut": "scallop", "teeth": 8.0, "drop": 0.016, "band": 0.006})
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(0, 0.052, 0.124), Basis(Vector3.BACK, -s * 1.4), 0.064, 0.044, "round", [p.gem, p.gem], null, {"rows": 3, "bulge": 0.3})
				C.strip(b, C.fall(Vector3(s * 0.004, 0.05, 0.124), Basis(Vector3.BACK, s * 0.24), 0.09, 0.012, 0.0, 2), Vector3(0, 0, 1), 0.022, [p.gem, p.gem], {"cols": 1, "end": "swallow", "tip": 0.012})
			C.ball(b, Vector3(0, 0.052, 0.13), 0.014, p.gem, 6)
		"belt":
			G.skirt(b, -0.12, 0.2, [p.cream, p.cream], 0.0, {"n": 24, "steps": 1, "cut": "scallop", "teeth": 12.0, "drop": 0.02})
			G.skirt(b, -0.1, 0.215, [p.cloth, p.cloth, p.dark], 0.0, {"n": 30, "steps": 3, "folds": 10.0, "deep": 0.06, "trim": p.cream, "band": 0.014, "grow": 0.004})
			G.apron(b, 0.17, 0.15, p.cream, p.gem, 0.146)
			C.robe(b, Vector3(0, 0, G.HZ), I, [Vector4(0.126, 0.138, 0.136, 0), Vector4(0.092, 0.146, 0.144, 0)], [p.gem, p.gem], {"n": 14, "steps": 1})
			for k in 3:
				G.daisy(b, Vector3(-0.036 + 0.036 * k, -0.026 - 0.012 * (k % 2), 0.19), Basis(Vector3.RIGHT, -0.24), 0.018, blooms[k * 2 % 5], p.metal)
		"pauldron":
			G.sleeve(b, side, [[0.036, 0.03], [0.008, 0.08], [-0.05, 0.088], [-0.082, 0.062], [-0.1, 0.07]], [p.cloth, p.cloth], {"n": 12, "steps": 1, "trim": p.cream, "band": 0.012})
		"helm":
			# The wreath: a green ring thick with flowers.
			var at := Vector3(-0.006, 0.2, -0.03)
			var lean := Basis(Vector3.RIGHT, -0.24)
			C.robe(b, at, lean, [Vector4(0.014, 0.172, 0.172, 0), Vector4(0.0, 0.188, 0.186, 0), Vector4(-0.014, 0.176, 0.174, 0)], [p.leaf, p.leaf], {"n": 18, "steps": 1})
			for k in 13:
				var a := deg_to_rad(-138.0 + 23.0 * k)
				var face := lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.35)
				var spot := at + lean * Vector3(sin(a) * 0.188, 0.004, cos(a) * 0.186)
				if k % 2 == 0:
					G.daisy(b, spot, face, 0.046 if k % 4 == 2 else 0.038, blooms[k / 2 % 5], p.metal if blooms[k / 2 % 5] != p.cloth else p.dark)
				else:
					G.leaf(b, spot, face * Basis(Vector3.BACK, 0.7 if k % 4 == 1 else -0.7), 0.052, 0.03, p.leaf)
		"held_r":
			var h := G.hand(1, "Idle", -1.0)
			var rim := Vector3(-0.034, -0.142, 0.03)
			G.basket(b, h * rim, h.basis * Basis(Vector3.UP, 0.5), 0.104, 0.1, p.wicker, 0.142)
			C.turn(b, h * (rim + Vector3(0, -0.012, 0)), h.basis, [Vector2(0.0, 0.05), Vector2(0.07, 0.03), Vector2(0.098, 0.0)], [p.leaf, p.leaf, (p.leaf as Color).darkened(0.25)], 9)
			for k in 11:
				var a := TAU * k / 8.0
				var out := 0.082 if k < 8 else 0.034
				var tip := rim + Vector3(sin(a) * out, 0.03 + (0.034 if k >= 8 else 0.012 * (k % 2)), cos(a) * out)
				G.daisy(b, h * tip, h.basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.85), 0.038, blooms[k % 5], p.metal)
