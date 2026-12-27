extends RefCounted
## A child of the town: a boy who is a knight today, in a paper helmet and a tablecloth cape,
## with a wooden sword.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const LOOK := {"gender": 0, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("e07a34"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("d4a878"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 0.78
const IDLE := "Idle"
const PALETTE := {"metal": Color("e0b04c"), "edge": Color("f2d78c"), "cloth": Color("e23b3b"), "gem": Color("ffd23e"), "dark": Color("a8242c"), "light": Color("fff2c0"),
	"cream": Color("fffaf0"), "wood": Color("c98f52"), "blue": Color("3f86d0"), "ink": Color("a8b4c4")}
const PARTS := ["chest", "belt", "helm", "back", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, _side: float) -> void:
	match part:
		"chest":
			# A striped jersey, and the cape's knot at the neck.
			var rows := []
			for k in 9:
				rows.append(p.blue if k % 2 == 0 else p.cream)
			var line := [Vector4(0.094, 0.078, 0.076, G.CZ), Vector4(0.05, 0.112, 0.104, G.CZ), Vector4(-0.02, 0.124, 0.12, G.CZ), Vector4(-0.13, 0.132, 0.132, G.CZ)]
			C.robe(b, Vector3.ZERO, I, line, [p.cream, p.cream], {"n": 14, "steps": 2})
			for k in 4:
				var y := 0.05 - 0.05 * k
				var band := []
				for v: float in [y, y - 0.024]:
					var at: Vector3 = C.lay(line, 90.0, v, 0.0, 0.004, 1)[0]
					var ahead: Vector3 = C.lay(line, 0.0, v, 0.0, 0.004, 1)[0]
					band.append(Vector4(v, at.x, ahead.z - G.CZ, G.CZ))
				C.robe(b, Vector3.ZERO, I, band, [p.blue, p.blue], {"n": 14, "steps": 1})
			C.ball(b, Vector3(0, 0.074, 0.106), 0.022, p.cloth, 7)
			for s: float in [-1.0, 1.0]:
				G.leaf(b, Vector3(0, 0.072, 0.108), C.down(Basis(Vector3.BACK, s * 0.6)), 0.07, 0.034, p.cloth)
				C.strip(b, [Vector3(s * 0.006, 0.076, 0.104), Vector3(s * 0.07, 0.106, 0.056), Vector3(s * 0.1, 0.1, -0.02)], [Vector3(0, 0.4, 1), Vector3(s * 0.4, 0.8, 0.5), Vector3(s * 0.4, 1, 0)], 0.034, [p.cloth, p.cloth], {"cols": 1})
		"belt":
			C.robe(b, Vector3(0, 0, G.HZ), I, [Vector4(0.132, 0.13, 0.126, 0), Vector4(0.06, 0.146, 0.14, 0), Vector4(0.03, 0.158, 0.152, 0)], [p.blue, p.cream, p.blue], {"n": 16, "steps": 1})
			C.circlet(b, Vector3(0, 0.078, G.HZ), I, Vector2(0.148, 0.143), 0.012, p.wood, null, 14)
			C.plaque(b, Vector3(0, 0.078, 0.134), I, C.star_line(0.034, 5, 0.5), p.gem, null, 0.008, 0.6)
		"helm":
			_paper(b, p)
		"back":
			G.cloak(b, -0.27, 0.2, [p.cloth, p.cloth, p.dark], p.gem, p.dark, {"n": 20, "steps": 3, "half": 78.0, "band": 0.013})
			var rows := G.cloak_rows(-0.27, 0.2)
			var at: Vector3 = C.lay(rows, 180.0, -0.08, 0.0, 0.012, 1)[0]
			C.plaque(b, at, Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.1), C.star_line(0.07, 5, 0.5), p.gem, null, 0.008, 0.7)
		"held_r":
			_sword(b, p)


## A boat folded from a newspaper, a cock's feather in it.
static func _paper(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(-0.004, 0.23, -0.014)
	var lean := Basis(Vector3.BACK, -0.1) * Basis(Vector3.RIGHT, -0.12)
	for s: float in [-1.0, 1.0]:
		# One leaf of the fold before, one behind: a peak in the middle, low at the ends.
		var foot := [Vector3(-0.235, 0.05, 0), Vector3(-0.13, 0.0, s * 0.15), Vector3(0, -0.012, s * 0.198), Vector3(0.13, 0.0, s * 0.15), Vector3(0.235, 0.05, 0)]
		var peak := [Vector3(-0.235, 0.052, 0), Vector3(-0.11, 0.135, s * 0.05), Vector3(0, 0.215, s * 0.006), Vector3(0.11, 0.135, s * 0.05), Vector3(0.235, 0.052, 0)]
		var cuff := []
		var lip := []
		for k in 5:
			cuff.append(at + lean * (foot[k] as Vector3).lerp(peak[k], 0.36) + lean * Vector3(0, 0, s * 0.012))
			lip.append(at + lean * (foot[k] as Vector3) + lean * Vector3(0, 0, s * 0.012))
			foot[k] = at + lean * (foot[k] as Vector3)
			peak[k] = at + lean * (peak[k] as Vector3)
		var white := [p.cream, p.cream, p.cream, p.cream, p.cream]
		var grey := [Color("e2e2dc"), Color("eeeee8"), Color("f4f2ea"), Color("eeeee8"), Color("e2e2dc")]
		C.sheet(b, [peak, foot], [grey, grey], lean * Vector3(0, 0.3, s))
		C.sheet(b, [cuff, lip], [white, white], lean * Vector3(0, 0.2, s))
		for k in 3:
			C.strip(b, [cuff[1].lerp(lip[1], 0.28 + 0.24 * k) + lean * Vector3(0.02, 0, s * 0.004), cuff[2].lerp(lip[2], 0.28 + 0.24 * k) + lean * Vector3(0, 0, s * 0.004), cuff[3].lerp(lip[3], 0.28 + 0.24 * k) + lean * Vector3(-0.02, 0, s * 0.004)], lean * Vector3(0, 0.2, s), 0.0065, [p.ink, p.ink], {"cols": 1})
	C.petal(b, at + lean * Vector3(0.09, 0.08, 0.075), lean * Basis(Vector3.BACK, -0.5) * Basis(Vector3.RIGHT, -0.12), 0.19, 0.05, "leaf", [p.cloth, p.gem], null, {"rows": 3, "sway": 0.03, "both": true})


static func _sword(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Idle", -1.0) * Transform3D(Basis(Vector3.BACK, 0.42) * Basis(Vector3.RIGHT, 0.5), Vector3.ZERO)
	var wood: Color = p.wood
	C.robe(b, h.origin, h.basis, [Vector4(0.36, 0.002, 0.002, 0), Vector4(0.31, 0.026, 0.009, 0), Vector4(0.06, 0.03, 0.011, 0)], [wood.lightened(0.3), wood.lightened(0.16), wood], {"n": 8, "steps": 1})
	C.robe(b, h * Vector3(0, 0.054, 0), h.basis, [Vector4(0.017, 0.07, 0.012, 0), Vector4(0.013, 0.076, 0.017, 0), Vector4(-0.013, 0.076, 0.017, 0), Vector4(-0.017, 0.07, 0.012, 0)], [wood.darkened(0.15), wood.darkened(0.15)], {"n": 8, "steps": 1})
	C.turn(b, h.origin, h.basis, [Vector2(0.013, 0.05), Vector2(0.014, -0.06), Vector2(0.022, -0.074), Vector2(0.0, -0.092)], [p.cloth, p.cloth, wood, wood], 7)
