extends RefCounted
## A townswoman: the baker, floury and rosy, in a tall white cap, with a tray of warm buns.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const LOOK := {"gender": 1, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("94502c"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("a86e4c"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 0.98
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("e0b04c"), "edge": Color("f2d78c"), "cloth": Color("4f9fd4"), "gem": Color("d8433c"), "dark": Color("2f6f9f"), "light": Color("fff2c0"),
	"cream": Color("fffaf0"), "crust": Color("d98b3a"), "wood": Color("a9713f"), "red": Color("d8433c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_l"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	match part:
		"chest":
			G.bodice(b, [p.cloth, p.cloth], {"n": 14, "steps": 2})
			# The apron's bib and its straps, a checked scarf knotted at the neck.
			C.strip(b, [Vector3(0, 0.05, 0.106), Vector3(0, -0.02, 0.128), Vector3(0, -0.13, 0.136)], Vector3(0, 0, 1), 0.15, [p.cream, p.cream], {"cols": 4, "trim": p.red, "edge": 0.007, "bulge": -0.12})
			for s: float in [-1.0, 1.0]:
				C.strip(b, Tailor.curve([Vector3(s * 0.064, 0.05, 0.106), Vector3(s * 0.08, 0.098, 0.03), Vector3(s * 0.06, 0.06, -0.11), Vector3(s * 0.04, -0.12, -0.144)], 2), Tailor.curve([Vector3(0, 0.3, 1), Vector3(s * 0.4, 1, 0), Vector3(0, 0.4, -1), Vector3(0, 0, -1)], 2), 0.03, [p.cream, p.cream], {"cols": 1})
			C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.118, 0.084, 0.082, 0), Vector4(0.096, 0.104, 0.1, 0), Vector4(0.066, 0.112, 0.112, 0)], [p.red, p.red], {"n": 14, "steps": 1})
			for s: float in [-1.0, 1.0]:
				G.leaf(b, Vector3(0, 0.07, 0.112), C.down(Basis(Vector3.BACK, s * 0.5)), 0.062, 0.036, p.red)
		"belt":
			G.skirt(b, -0.19, 0.225, [p.cloth, p.cloth, p.dark], 0.0, {"grow": 0.026, "n": 22, "steps": 3, "trim": p.cream, "band": 0.02})
			G.apron(b, 0.25, 0.2, p.cream, p.red, 0.172, {"cols": 4})
			C.robe(b, Vector3(0, 0, G.HZ), I, [Vector4(0.124, 0.156, 0.154, 0), Vector4(0.086, 0.17, 0.168, 0)], [p.cream, p.cream], {"n": 16, "steps": 1})
			# The apron's bow behind.
			for s: float in [-1.0, 1.0]:
				C.petal(b, Vector3(0, 0.106, -0.186), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * 1.35), 0.085, 0.052, "round", [p.cream, p.cream], null, {"rows": 3, "bulge": 0.3})
				C.strip(b, C.fall(Vector3(s * 0.012, 0.1, -0.184), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -s * 0.2), 0.17, 0.07, 0.0, 3), Vector3(0, 0, -1), 0.036, [p.cream, p.cream], {"cols": 1, "end": "slant", "tip": 0.016})
		"pauldron":
			G.sleeve(b, side, [[0.036, 0.03], [0.01, 0.076], [-0.05, 0.088], [-0.1, 0.074], [-0.13, 0.066]], [p.cloth, p.cloth], {"n": 12, "steps": 1, "trim": p.cream, "band": 0.014})
		"helm":
			# The cap: a band, and over it the great soft crown in its pleats.
			var at := Vector3(-0.014, 0.236, -0.018)
			var lean := Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, -0.06)
			C.robe(b, at, lean, [Vector4(0.072, 0.176, 0.176, 0), Vector4(-0.02, 0.196, 0.198, 0)], [p.cream, p.cream], {"n": 20, "steps": 1, "trim": p.red, "band": 0.013})
			C.turn(b, at, lean, [Vector2(0.0, 0.214), Vector2(0.13, 0.212), Vector2(0.21, 0.186), Vector2(0.236, 0.14), Vector2(0.222, 0.092), Vector2(0.17, 0.056)], [p.cream, Color.WHITE, Color.WHITE, p.cream, p.cream, Color("d8ccba")], 20)
			for k in 10:
				var a := TAU * k / 10.0
				var out := Vector3(sin(a), 0, cos(a))
				C.strip(b, [at + lean * (out * 0.178 + Vector3(0, 0.058, 0)), at + lean * (out * 0.23 + Vector3(0, 0.1, 0)), at + lean * (out * 0.238 + Vector3(0, 0.146, 0)), at + lean * (out * 0.2 + Vector3(0, 0.192, 0))], lean * out, 0.012, [Color("d8ccba"), p.cream], {"cols": 1})
			# Flour on a cheek.
			C.plaque(b, Vector3(0.096, 0.036, 0.122), Basis(Vector3.UP, 0.62), C.round_line(0.018, 0.012, 7), Color("fff8f0"), null, 0.0015, 0.7)
		"held_l":
			_tray(b, p)


static func _tray(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(1, "Unarmed_Idle", 1.0)
	var mid := Vector3(-0.148, -0.004, 0.03)
	C.turn(b, h * mid, h.basis, [Vector2(0.0, 0.006), Vector2(0.158, 0.006), Vector2(0.176, 0.026), Vector2(0.184, 0.022), Vector2(0.168, -0.008), Vector2(0.0, -0.01)], [p.wood, p.wood, (p.wood as Color).lightened(0.2), p.wood, (p.wood as Color).darkened(0.25), (p.wood as Color).darkened(0.25)], 16)
	C.turn(b, h * (mid + Vector3(0, 0.009, 0)), h.basis, [Vector2(0.0, 0.002), Vector2(0.148, 0.0)], [p.cream, p.cream], 4)
	for k in 7:
		var a := TAU * k / 6.0
		var at := mid + (Vector3(sin(a) * 0.098, 0.012, cos(a) * 0.098) if k < 6 else Vector3(0, 0.03, 0))
		var turn := h.basis * Basis(Vector3.UP, a)
		C.turn(b, h * at, turn, [Vector2(0.0, 0.05), Vector2(0.026, 0.044), Vector2(0.045, 0.022), Vector2(0.044, 0.004), Vector2(0.034, -0.002)], [Color("a85a1e"), p.crust, Color("e8a552"), Color("f4cf8c"), Color("f4cf8c")], 8)
		for s: float in [-1.0, 1.0]:
			C.strip(b, [h * at + turn * Vector3(s * 0.018 - 0.014, 0.047, 0.014), h * at + turn * Vector3(s * 0.018, 0.05, 0), h * at + turn * Vector3(s * 0.018 + 0.014, 0.042, -0.014)], h.basis.y, 0.008, [p.light, p.light], {"cols": 1})
