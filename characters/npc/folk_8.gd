extends RefCounted
## A townsman: the old fisherman, grey beard under an oilskin hat hung with floats, a yellow
## slicker without sleeves, his rod in one hand, today's catch standing on
## its head in the bucket.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 0, "body": 0, "npc_paint": {"skin_tone": Color("e2ac86"), "hair_tint": Color("c9ccd2"), "eye_tint": Color("4f86a8"), "acc": 0}}
const CLOTH := {"cloth": Color("3d5a70"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.02
const IDLE := "Idle"
const PALETTE := {"metal": Color("c8ccd4"), "edge": Color("eef2f6"), "cloth": Color("f2b62c"), "gem": Color("e8503a"), "dark": Color("c08414"), "light": Color("fff2c0"),
	"cream": Color("f4ecdc"), "hide": Color("7a4c2c"), "wood": Color("b98a52"), "navy": Color("2f4c68"), "water": Color("58b4d8"), "fish": Color("6fc4d8")}
const PARTS := ["chest", "belt", "helm", "held_r", "held_l"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, _side: float) -> void:
	var oil: Color = p.cloth
	match part:
		"chest":
			G.bodice(b, [p.cream, p.navy, p.cream], {"n": 14, "steps": 2})
			C.robe(b, Vector3.ZERO, I, [Vector4(0.092, 0.086, 0.084, G.CZ), Vector4(0.05, 0.12, 0.112, G.CZ), Vector4(-0.02, 0.132, 0.13, G.CZ), Vector4(-0.13, 0.14, 0.142, G.CZ)], [oil, oil, p.dark], {"from": 16.0, "to": 344.0, "n": 18, "steps": 2, "trim": p.dark, "band": 0.01})
			C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(0.142, 0.092, 0.09, 0), Vector4(0.108, 0.098, 0.094, 0), Vector4(0.07, 0.116, 0.112, 0)], [p.navy, p.navy], {"n": 14, "steps": 1})
			for k in 3:
				var y := 0.02 - 0.05 * k
				G.bough(b, [Vector3(-0.034, y, 0.128 + 0.005 * k), Vector3(0.034, y, 0.128 + 0.005 * k)], 0.0085, 0.0085, [p.hide], 1, 5)
		"belt":
			G.skirt(b, -0.13, 0.195, [oil, oil, p.dark], 15.0, {"n": 20, "steps": 2, "folds": 4.0, "deep": 0.04, "trim": p.dark, "band": 0.012, "grow": 0.01})
			G.belt(b, 0.09, 0.015, p.hide, p.metal, 0.026, 0.012)
			G.pouch(b, 44.0, -0.02, Vector2(0.07, 0.07), p.hide, p.metal, 0.17)
		"helm":
			var at := Vector3(-0.008, 0.222, -0.03)
			var lean := Basis(Vector3.RIGHT, -0.2)
			C.turn(b, at, lean, [Vector2(0.0, 0.154), Vector2(0.09, 0.146), Vector2(0.152, 0.108), Vector2(0.19, 0.03), Vector2(0.194, 0.0)], [oil.lightened(0.08), oil, oil, oil, p.dark], 16)
			C.brim(b, at, lean, Vector2(0.194, 0.19), func(a: float) -> float: return 0.06 + 0.05 * (0.5 - 0.5 * cos(a)), func(a: float) -> float: return -0.05 - 0.03 * (0.5 - 0.5 * cos(a)), oil, p.dark, p.dark, 20)
			C.robe(b, at, lean, [Vector4(0.05, 0.184, 0.184, 0), Vector4(0.014, 0.197, 0.195, 0)], [p.navy, p.navy], {"n": 16, "steps": 1})
			# Floats and a fly stuck in the band.
			for k in 3:
				var a := deg_to_rad(28.0 + 24.0 * k)
				var spot := at + lean * Vector3(sin(a) * 0.2, 0.032, cos(a) * 0.2)
				if k == 1:
					G.leaf(b, spot, lean * Basis(Vector3.UP, a) * Basis(Vector3.BACK, -0.5), 0.08, 0.024, p.water)
				else:
					C.turn(b, spot, lean, [Vector2(0.0, 0.026), Vector2(0.018, 0.01), Vector2(0.018, 0.0), Vector2(0.018, -0.002), Vector2(0.0, -0.024)], [p.gem, p.gem, p.gem, p.cream, p.cream], 7)
			G.beard(b, Color("b9bdc6"), 0.1, Vector3(0.006, 0.012, 0.1), Vector2(0.122, 0.098), 0.07)
		"held_r":
			_rod(b, p)
		"held_l":
			_bucket(b, p)


static func _rod(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Idle", -1.0) * Transform3D(Basis(Vector3.BACK, 0.22) * Basis(Vector3.RIGHT, 0.3), Vector3.ZERO)
	var wood: Color = p.wood
	var line := []
	for v: Vector3 in [Vector3(0, -0.16, 0), Vector3(0, 0.1, 0), Vector3(0, 0.42, 0.004), Vector3(0, 0.68, 0.04), Vector3(0, 0.84, 0.11)]:
		line.append(h * v)
	G.bough(b, line, 0.0125, 0.004, [wood.darkened(0.3), wood, wood.lightened(0.2)], 2, 6)
	C.turn(b, h.origin, h.basis, [Vector2(0.018, 0.06), Vector2(0.018, -0.12), Vector2(0.0, -0.166)], [p.gem, p.gem, p.hide], 7)
	# The reel and the line back down to its float.
	C.turn(b, h * Vector3(0.012, 0.092, 0.026), h.basis * Basis(Vector3.BACK, PI * 0.5), [Vector2(0.0, 0.018), Vector2(0.027, 0.016), Vector2(0.02, 0.006), Vector2(0.02, -0.006), Vector2(0.027, -0.016), Vector2(0.0, -0.018)], [p.metal, p.edge, p.cream, p.cream, p.edge, p.metal], 9)
	var tip: Vector3 = h * Vector3(0, 0.84, 0.11)
	var up := h.basis * Basis(Vector3.RIGHT, -0.3) * Basis(Vector3.BACK, -0.22)
	var low := tip + up * Vector3(-0.02, -0.36, 0.05)
	K.tube(b, [tip, tip.lerp(low, 0.5) + up * Vector3(0, -0.01, -0.012), low], [0.0028], [p.cream, p.cream], 3)
	C.turn(b, low, up, [Vector2(0.0, 0.03), Vector2(0.02, 0.012), Vector2(0.021, 0.0), Vector2(0.021, -0.001), Vector2(0.012, -0.016), Vector2(0.0, -0.034)], [p.gem, p.gem, p.gem, p.cream, p.cream, p.cream], 8)


static func _bucket(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Idle", 1.0)
	var rim := Vector3(0.026, -0.13, 0.02)
	var wood: Color = p.wood
	C.turn(b, h * rim, h.basis, [Vector2(0.0, -0.016), Vector2(0.076, -0.016), Vector2(0.084, 0.0), Vector2(0.09, -0.002), Vector2(0.084, -0.04), Vector2(0.0865, -0.041), Vector2(0.085, -0.054), Vector2(0.0815, -0.055), Vector2(0.072, -0.13), Vector2(0.0, -0.13)], [p.water, p.water, wood.darkened(0.2), wood.lightened(0.1), wood, p.metal, p.metal, wood, wood.darkened(0.15), wood.darkened(0.3)], 12)
	var hoop := []
	for k in 7:
		var a := PI * k / 6.0
		hoop.append(h * (rim + Vector3(0, sin(a) * 0.13, cos(a) * 0.086)))
	K.tube(b, hoop, [0.0065], [p.metal, p.metal], 4)
	# Two fish: one tail up, one looking over the rim.
	for q: Array in [[Vector3(-0.022, 0.026, 0.022), 0.3, p.fish], [Vector3(0.03, 0.012, -0.016), -0.42, p.water]]:
		var turn := h.basis * Basis(Vector3.BACK, q[1])
		var at: Vector3 = h * (rim + (q[0] as Vector3))
		C.robe(b, at, turn, [Vector4(0.074, 0.008, 0.006, 0), Vector4(0.036, 0.024, 0.014, 0), Vector4(-0.036, 0.034, 0.02, 0)], [q[2], (q[2] as Color).lightened(0.25)], {"n": 8, "steps": 1})
		for s: float in [-1.0, 1.0]:
			C.petal(b, at + turn * Vector3(0, 0.066, 0), turn * Basis(Vector3.BACK, s * 0.62), 0.054, 0.024, "leaf", [q[2], (q[2] as Color).darkened(0.15)], null, {"rows": 2, "both": true})
