extends RefCounted
## A noble lady out for the air: a wide gown of lilac and rose, a bonnet tied with satin, and
## a parasol edged in lace.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 1, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("f5d791"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("ecd4cc"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("e6bf62"), "edge": Color("f8e3a4"), "cloth": Color("c79be0"), "gem": Color("ff8fb0"), "dark": Color("8c62b4"), "light": Color("fff2c0"),
	"cream": Color("fff8f0"), "rose": Color("f7a8c0"), "deep": Color("d9668c"), "leaf": Color("7fbf74")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var lilac := F.satin(p.cloth)
	var rose := F.satin(p.rose)
	match part:
		"chest":
			G.bodice(b, [lilac, lilac, F.satin(p.dark)], {"n": 18, "steps": 2})
			# A stomacher of cream with three bows, lace round the shoulders, a cameo.
			C.strip(b, [Vector3(0, 0.05, 0.106), Vector3(0, -0.03, 0.13), Vector3(0, -0.13, 0.138)], Vector3(0, 0, 1), func(u: float) -> float: return lerpf(0.13, 0.05, u), [p.cream, p.cream], {"cols": 3, "trim": p.metal, "edge": 0.006, "bulge": -0.05})
			for k in 3:
				for s: float in [-1.0, 1.0]:
					C.petal(b, Vector3(0, 0.012 - 0.044 * k, 0.136 + 0.004 * k), Basis(Vector3.BACK, -s * PI * 0.5), 0.038 - 0.006 * k, 0.026, "round", [p.deep, rose], null, {"rows": 2, "bulge": 0.3})
			G.mantle(b, 0.03, 0.152, [p.cream, p.cream], p.metal, {"n": 32, "steps": 2, "cut": "scallop", "teeth": 16.0, "drop": 0.014, "band": 0.005})
			C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.136, 0.074, 0.072, 0), Vector4(0.116, 0.076, 0.074, 0)], [p.deep, p.deep], {"n": 12, "steps": 1})
			C.gem(b, Vector3(0, 0.114, 0.074), Basis(Vector3.RIGHT, -0.2), Vector3(0.026, 0.032, 0.014), p.gem, p.metal, "oval", 6)
		"belt":
			# Three tiers, the uppermost drawn up in swags with a rose at each.
			G.skirt(b, -0.235, 0.27, [rose, rose, F.satin(p.deep)], 0.0, {"n": 32, "steps": 3, "folds": 16.0, "deep": 0.04, "trim": p.cream, "band": 0.018})
			G.skirt(b, -0.13, 0.25, [lilac, lilac, F.satin(p.dark)], 0.0, {"n": 32, "steps": 3, "cut": "scallop", "teeth": 8.0, "drop": 0.045, "trim": p.cream, "band": 0.014, "grow": 0.012})
			for k in 8:
				var a := deg_to_rad(45.0 * k)
				G.daisy(b, Vector3(sin(a) * 0.268, -0.116, cos(a) * 0.258 + G.HZ), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.4), 0.032, p.rose, p.metal)
			C.robe(b, Vector3(0, 0, G.HZ), I, [Vector4(0.126, 0.13, 0.128, 0), Vector4(0.092, 0.146, 0.144, 0)], [p.deep, p.deep], {"n": 16, "steps": 1})
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(0, 0.106, -0.164), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * 1.3), 0.12, 0.076, "round", [p.deep, rose], null, {"rows": 3, "bulge": 0.3})
				C.strip(b, C.fall(Vector3(s * 0.016, 0.1, -0.166), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -s * 0.18), 0.26, 0.13, 0.0, 4), Vector3(0, 0.2, -1), 0.05, [p.deep, rose], {"cols": 1, "end": "swallow", "tip": 0.024})
		"pauldron":
			G.sleeve(b, side, [[0.036, 0.03], [0.014, 0.086], [-0.04, 0.1], [-0.09, 0.076], [-0.106, 0.058]], [lilac, lilac], {"n": 14, "steps": 1})
			G.sleeve(b, side, [[-0.098, 0.06], [-0.124, 0.086], [-0.156, 0.108]], [p.cream, p.cream], {"n": 16, "steps": 1, "trim": p.metal, "band": 0.006, "folds": 7.0, "deep": 0.08})
		"helm":
			var at := Vector3(0.0, 0.23, -0.034)
			var lean := Basis(Vector3.RIGHT, -0.3)
			C.turn(b, at, lean, [Vector2(0.0, 0.136), Vector2(0.1, 0.128), Vector2(0.166, 0.09), Vector2(0.186, 0.03), Vector2(0.19, 0.0)], [p.cream, p.cream, p.cream, p.cream, p.cream], 18)
			C.brim(b, at, lean, Vector2(0.19, 0.19), func(a: float) -> float: return 0.082 + 0.03 * cos(a), func(a: float) -> float: return -0.03 * absf(sin(a)) + 0.03 * maxf(cos(a), 0.0), p.cream, rose, p.metal, 22)
			C.robe(b, at, lean, [Vector4(0.05, 0.184, 0.184, 0), Vector4(0.006, 0.194, 0.194, 0)], [p.cloth, p.cloth], {"n": 18, "steps": 1})
			for k in 5:
				var a := deg_to_rad([18.0, 42.0, 66.0, 30.0, 56.0][k])
				var spot := at + lean * Vector3(sin(a) * 0.196, 0.03 + (0.034 if k > 2 else 0.0), cos(a) * 0.196)
				G.leaf(b, spot, lean * Basis(Vector3.UP, a) * Basis(Vector3.BACK, 1.2 - 0.6 * k), 0.066, 0.034, p.leaf)
				G.daisy(b, spot + lean * Vector3(sin(a), 0, cos(a)) * 0.01, lean * Basis(Vector3.UP, a), 0.044, [p.rose, p.cream, p.gem, p.deep, p.rose][k], p.metal)
		"held_r":
			_parasol(b, p, lilac, rose)


static func _parasol(b: Dictionary, p: Dictionary, lilac: Color, rose: Color) -> void:
	# Leaned out over her right shoulder, clear of the bonnet.
	var h := G.hand(1, "Idle", -1.0) * Transform3D(Basis(Vector3.BACK, 0.34) * Basis(Vector3.RIGHT, -0.06), Vector3.ZERO)
	G.bough(b, [h * Vector3(0, -0.1, 0), h * Vector3(0, 0.62, 0)], 0.0095, 0.0085, [p.metal, p.edge], 1, 6)
	C.ball(b, h * Vector3(0, -0.11, 0), 0.02, p.gem, 7)
	B.parasol(b, h * Vector3(0, 0.44, 0), h.basis, 0.27, 0.15, 10, [lilac, p.cream], p.metal, p.cream, {"across": 2, "rim": 0.1})
	C.turn(b, h * Vector3(0, 0.6, 0), h.basis, [Vector2(0.0, 0.066), Vector2(0.012, 0.03), Vector2(0.022, 0.014), Vector2(0.012, 0.0)], [p.edge, p.metal, p.metal, p.metal], 6)
	for s: float in [-1.0, 1.0]:
		C.petal(b, h * Vector3(0, 0.04, 0.012), h.basis * Basis(Vector3.BACK, s * 1.9), 0.06, 0.036, "round", [p.deep, rose], null, {"rows": 2, "bulge": 0.3})
