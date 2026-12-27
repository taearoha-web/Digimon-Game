extends RefCounted
## A wandering musician: a plumed hat, a short cape of plum over a doublet slashed with
## gold, long fair hair, and the lute that has paid for every supper.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const LOOK := {"gender": 0, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("d99a4a"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("5c3a74"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("e8b84a"), "edge": Color("f7dc90"), "cloth": Color("7d3f98"), "gem": Color("4fd0c0"), "dark": Color("4d2766"), "light": Color("fff2c0"),
	"cream": Color("fbf1dc"), "teal": Color("1f9c94"), "wood": Color("c9803c"), "red": Color("e0566a")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_l"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var plum: Color = p.cloth
	match part:
		"chest":
			G.bodice(b, [p.teal, p.teal, (p.teal as Color).darkened(0.25)], {"n": 16, "steps": 2})
			for k in 3:
				C.ball(b, Vector3(0, 0.02 - 0.045 * k, 0.12 + 0.006 * k), 0.011, p.metal, 6)
			for s: float in [-1.0, 1.0]:
				C.strip(b, [Vector3(s * 0.05, 0.05, 0.106), Vector3(s * 0.058, -0.03, 0.124), Vector3(s * 0.05, -0.12, 0.13)], Vector3(s * 0.4, 0, 1), 0.018, [p.metal, p.metal], {"cols": 1})
			# The cape, thrown back over both shoulders, and a white collar.
			C.robe(b, Vector3(0, 0, -0.014), I, [Vector4(0.106, 0.09, 0.084, 0), Vector4(0.074, 0.146, 0.13, 0), Vector4(-0.02, 0.178, 0.17, 0), Vector4(-0.15, 0.2, 0.2, 0), Vector4(-0.24, 0.214, 0.214, 0)], [plum, plum, plum, p.dark], {"from": 88.0, "to": 272.0, "n": 20, "steps": 3, "trim": p.metal, "band": 0.012, "lining": p.red})
			G.mantle(b, 0.052, 0.128, [p.cream, p.cream], p.metal, {"n": 18, "steps": 1, "cut": "points", "teeth": 9.0, "drop": 0.02, "band": 0.005})
		"belt":
			G.skirt(b, -0.085, 0.185, [p.teal, p.teal], 0.0, {"n": 24, "steps": 2, "cut": "points", "teeth": 8.0, "drop": 0.03, "trim": p.metal, "band": 0.01, "grow": 0.006})
			G.belt(b, 0.09, 0.015, p.dark, p.metal, 0.026, 0.008)
			G.pouch(b, -58.0, 0.03, Vector2(0.06, 0.07), p.red, p.metal, 0.162)
			C.strip(b, C.fall(Vector3(0.07, 0.07, 0.136), Basis(Vector3.UP, 0.4), 0.19, 0.05, 0.0, 3), Vector3(0.3, 0, 1), 0.044, [p.red, p.red], {"cols": 1, "end": "swallow", "tip": 0.02})
		"pauldron":
			# A puffed sleeve, its slashes gold.
			var line := [[0.036, 0.03], [0.012, 0.08], [-0.04, 0.094], [-0.086, 0.076], [-0.104, 0.054]]
			G.sleeve(b, side, line, [plum, plum], {"n": 14, "steps": 1})
			G.lozenges(b, G.on_sleeve(side, line, 0.012, -0.09, 0.004), 7, 2, [plum, p.metal])
		"helm":
			var at := Vector3(-0.004, 0.232, -0.03)
			var lean := Basis(Vector3.BACK, 0.2) * Basis(Vector3.RIGHT, -0.16)
			C.turn(b, at, lean, [Vector2(0.0, 0.118), Vector2(0.09, 0.124), Vector2(0.168, 0.1), Vector2(0.176, 0.05), Vector2(0.174, 0.0)], [plum, plum.lightened(0.05), plum, plum, p.dark], 18)
			C.brim(b, at, lean, Vector2(0.174, 0.174), func(a: float) -> float: return 0.07 + 0.024 * cos(a), func(a: float) -> float: return 0.056 * pow(absf(sin(a)), 1.6) - 0.006, plum, p.dark, p.metal, 20)
			C.robe(b, at, lean, [Vector4(0.044, 0.178, 0.178, 0), Vector4(0.008, 0.178, 0.178, 0)], [p.metal, p.metal], {"n": 18, "steps": 1})
			# The plume, sweeping back from a jewel.
			var root := at + lean * Vector3(0.15, 0.03, 0.09)
			for k in 2:
				var y := Vector3(0.3 + 0.16 * k, 0.8 - 0.3 * k, -0.6).normalized()
				var x := y.cross(Vector3(1, 0, 0.35)).normalized()
				C.petal(b, root, lean * Basis(x, y, x.cross(y)), 0.34 - 0.06 * k, 0.1, "leaf", [[p.cream, Color.WHITE], [p.red, (p.red as Color).lightened(0.2)]][k], null, {"rows": 5, "sway": 0.1, "bulge": 0.1, "both": true})
			C.gem(b, root, lean * Basis(Vector3.UP, 1.0), Vector3(0.036, 0.036, 0.02), p.gem, p.metal, "oval", 6)
		"held_l":
			_lute(b, p)


## The lute, across the belly: its neck in the left hand, its rose under the right.
static func _lute(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Unarmed_Idle", 1.0)
	var wood: Color = p.wood
	# The instrument's own frame: +y along the neck, +z its strings.
	var turn := h.basis * Basis(Vector3.UP, 0.16) * Basis(Vector3.BACK, -1.2)
	var mid := h * Vector3(-0.225, -0.085, 0.0)
	var pear := [Vector2(0.0, 0.17), Vector2(0.026, 0.15), Vector2(0.052, 0.1), Vector2(0.085, 0.04), Vector2(0.1, -0.02), Vector2(0.09, -0.072), Vector2(0.054, -0.106), Vector2(0.0, -0.116)]
	# Round behind, flat in front.
	var bowl := []
	var face := [PackedVector3Array(), PackedVector3Array()]
	var tint := [PackedColorArray(), PackedColorArray()]
	for q: Vector2 in pear:
		bowl.append(Vector4(q.y, q.x, q.x * 0.72, 0))
		face[0].append(mid + turn * Vector3(-q.x, q.y, 0))
		face[1].append(mid + turn * Vector3(q.x, q.y, 0))
		tint[0].append(Color("f3cf8e"))
		tint[1].append(Color("f0c67e"))
	C.robe(b, mid, turn, bowl, [wood, wood.darkened(0.1)], {"from": 90.0, "to": 270.0, "n": 8, "steps": 1, "smooth": false})
	C.sheet(b, face, tint, turn.z)
	C.hoop(b, mid + turn * Vector3(0, 0.02, 0.002), turn, 0.03, 0.006, p.metal, 0.0, 360.0, 12, false, 0.4)
	C.plaque(b, mid + turn * Vector3(0, 0.02, 0.0), turn, C.round_line(0.028, 0.028, 10), Color("5a3018"), null, 0.001, 0.5)
	C.strip(b, [mid + turn * Vector3(-0.034, -0.062, 0.004), mid + turn * Vector3(0.034, -0.062, 0.004)], turn.z, 0.014, [p.dark, p.dark], {"cols": 1, "bulge": 0.4})
	# The neck, its bent peg box, the pegs, four strings.
	C.robe(b, mid, turn, [Vector4(0.36, 0.015, 0.012, -0.003), Vector4(0.14, 0.02, 0.014, -0.003)], [wood.darkened(0.45), wood.darkened(0.45)], {"n": 6, "steps": 1})
	var bend := turn * Basis(Vector3.RIGHT, -1.0)
	var nut := mid + turn * Vector3(0, 0.356, -0.002)
	C.robe(b, nut, bend, [Vector4(0.09, 0.012, 0.008, 0), Vector4(0.0, 0.02, 0.012, 0)], [wood, wood], {"n": 6, "steps": 1})
	for k in 4:
		var s := -1.0 if k % 2 else 1.0
		C.ball(b, nut + bend * Vector3(s * 0.03, 0.026 + 0.02 * k, 0), 0.011, p.metal, 5)
		var x := (k - 1.5) * 0.0078
		C.strip(b, [mid + turn * Vector3(x * 1.5, -0.06, 0.013), mid + turn * Vector3(x, 0.355, 0.012)], turn.z, 0.003, [p.cream, p.cream], {"cols": 1})
	C.strip(b, C.fall(nut + bend * Vector3(0, 0.05, 0.01), h.basis, 0.14, 0.02, 0.02, 3), h.basis.z, 0.024, [p.red, p.red], {"cols": 1, "end": "swallow", "tip": 0.016})
