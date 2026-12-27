extends RefCounted
## ปรมาจารย์ผู้เปลี่ยนชะตา: the grand master, before whom a novice kneels and a champion rises.
## A robe of crimson over black, a golden dragon climbing its breast; shoulders like temple
## eaves; long black hair with one white lock under a golden crown-pin; his beads round his
## neck and in his hand, and across his back the two swords he no longer needs to draw.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("2e2a38"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("3a2a34"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 1.06
const IDLE := "Chibi_Idle"
const PALETTE := {"metal": Color("f0b53c"), "edge": Color("ffe39a"), "cloth": Color("b01a28"), "gem": Color("38d08a"), "dark": Color("241a24"), "light": Color("ffcf6a"),
	"deep": Color("6e0d1c"), "hair": Color("2a2632"), "white": Color("f4f2fa"), "bead": Color("c9762e"), "steel": Color("c8d2e0")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _chest(b, p)
		"belt": _robe(b, p)
		"pauldron": _shoulder(b, p, side)
		"helm": _head(b, p)
		"back": _swords(b, p)
		"held_r": _beads(b, p)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	var red := F.satin(p.cloth)
	var black := F.satin(p.dark)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.072, 0.074, -0.01), Vector4(0.1, 0.108, 0.092, -0.008), Vector4(0.03, 0.122, 0.1, -0.006), Vector4(-0.14, 0.122, 0.098, -0.01)], [red, red, red.darkened(0.06)], {"n": 20, "steps": 4})
	# Crossed over the breast, left over right, bordered broadly in black and gold.
	C.strip(b, [Vector3(-0.07, 0.126, 0.05), Vector3(-0.05, 0.08, 0.084), Vector3(-0.006, 0.015, 0.099), Vector3(0.03, -0.04, 0.1)], [Vector3(-0.4, 0.4, 1), Vector3(0, 0, 1)], 0.05, [black, black], {"trim": p.metal, "edge": 0.006, "bulge": 0.12})
	C.strip(b, [Vector3(0.07, 0.126, 0.05), Vector3(0.052, 0.08, 0.087), Vector3(0.006, 0.01, 0.104), Vector3(-0.05, -0.07, 0.1), Vector3(-0.09, -0.14, 0.076)], [Vector3(0.4, 0.4, 1), Vector3(0, 0, 1), Vector3(-0.5, 0, 1)], 0.054, [black, black], {"trim": p.metal, "edge": 0.006, "bulge": 0.12})
	# A standing collar, open at the throat.
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.11, 0.08, 0.078, 0), Vector4(0.15, 0.09, 0.09, 0), Vector4(0.184, 0.112, 0.114, -0.004)], [black, red], {"from": 48.0, "to": 312.0, "n": 16, "steps": 2, "trim": p.metal, "band": 0.009, "lining": F.satin(p.deep)})
	_dragon(b, p)
	# Beads of agate, every fifth one of jade, down to the belt.
	G.necklace(b, [Vector3(-0.076, 0.146, 0.03), Vector3(-0.084, 0.09, 0.088), Vector3(-0.058, 0.01, 0.118), Vector3(0, -0.034, 0.126), Vector3(0.058, 0.01, 0.118), Vector3(0.084, 0.09, 0.088), Vector3(0.076, 0.146, 0.03)], 17, 0.0135, [p.bead, p.bead, p.gem, p.bead], 0, 6)
	R.ball(b, Vector3(0, -0.048, 0.13), 0.021, [(p.gem as Color).lightened(0.2), p.gem, p.gem], 8, 5)
	R.tassel(b, Vector3(0, -0.076, 0.126), 0.06, red, p.metal)


## The dragon: gold thread as thick as a finger, from the hip up over the heart.
static func _dragon(b: Dictionary, p: Dictionary) -> void:
	var coil := Tailor.curve([Vector3(0.05, -0.135, 0.103), Vector3(0.094, -0.11, 0.083), Vector3(0.1, -0.066, 0.08), Vector3(0.06, -0.05, 0.103), Vector3(0.048, -0.016, 0.108), Vector3(0.082, 0.006, 0.098), Vector3(0.108, 0.036, 0.076)], 2)
	var radii := []
	for i in coil.size():
		var u := float(i) / (coil.size() - 1)
		radii.append(lerpf(0.004, 0.0135, smoothstep(0.0, 0.5, u)))
	R.tube(b, coil, radii, [p.metal, p.edge, p.metal], 5)
	for i in range(2, coil.size() - 1, 2):
		var along: Vector3 = ((coil[i + 1] as Vector3) - coil[i - 1]).normalized()
		var out: Vector3 = Vector3((coil[i] as Vector3).x, 0.0, 0.1).normalized()
		P.tress(b, coil[i], (along.cross(out) - along * 0.5).normalized(), out, 0.036, 0.018, p.metal, p.edge, 0.2, 0.0, {"rows": 2})


## Skirts to the ground, slit before; the wide girdle and the long panel hanging from it.
static func _robe(b: Dictionary, p: Dictionary) -> void:
	var red := F.satin(p.cloth)
	var black := F.satin(p.dark)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.118, 0.09, -0.02), Vector4(0.0, 0.142, 0.13, -0.022), Vector4(-0.255, 0.196, 0.182, -0.014)], [black, black], {"from": -50.0, "to": 50.0, "n": 8, "steps": 2, "folds": 6.0, "deep": 0.03})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.126, 0.1, -0.02), Vector4(0.06, 0.142, 0.122, -0.022), Vector4(-0.08, 0.17, 0.156, -0.024), Vector4(-0.262, 0.224, 0.212, -0.026)], [red, red, F.satin((p.cloth as Color).lerp(p.deep, 0.6))], {"from": 20.0, "to": 340.0, "n": 30, "steps": 4, "folds": 8.0, "deep": 0.05, "trim": p.metal, "band": 0.012, "side": 0.012, "line": [black, 0.03], "lining": F.satin(p.deep), "inset": 0.008})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.148, 0.129, 0.103, -0.02), Vector4(0.115, 0.135, 0.111, -0.02), Vector4(0.082, 0.136, 0.114, -0.02)], [black, black], {"n": 22, "steps": 2, "trim": p.metal, "band": 0.007})
	C.circlet(b, Vector3(0, 0.148, -0.02), I, Vector2(0.129, 0.103), 0.007, p.metal, null, 22)
	# The panel, a cloud of gold and a flame worked on it.
	C.strip(b, C.lay([Vector4(0.12, 0.13, 0.108, -0.02), Vector4(0.0, 0.142, 0.14, -0.02), Vector4(-0.25, 0.2, 0.2, -0.014)], 0.0, 0.1, 0.33, 0.01, 6), Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.074, 0.1, u), [red, F.satin(p.deep)], {"trim": p.metal, "edge": 0.008, "bulge": 0.08, "end": "point", "tip": 0.03})
	for k in 2:
		var y := -0.02 - 0.1 * k
		var z := 0.142 + 0.028 * k
		var turn := Basis(Vector3.RIGHT, -0.16)
		for s: float in [-1.0, 1.0]:
			R.scroll(b, Vector3(s * 0.017, y, z), turn, 0.017, 1.1, 0.0045, 0.005, p.metal, null, 180.0, s, false, 8)
		C.petal(b, Vector3(0, y + 0.012, z + 0.002), turn, 0.05, 0.026, "leaf", [p.edge, p.metal], null, {"rows": 3, "bulge": 0.3})
	# The buckle: jade between two dragons' whiskers.
	C.plaque(b, Vector3(0, 0.114, 0.094), I, C.round_line(0.046, 0.04, 12), p.metal, black, 0.01, 0.78)
	C.gem(b, Vector3(0, 0.114, 0.104), I, Vector3(0.042, 0.042, 0.022), p.gem, p.edge, "oval", 9)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.036, 0.114, 0.09), Basis(Vector3.UP, s * 0.35) * Basis(Vector3.BACK, -s * 1.35), 0.074, 0.03, "leaf", [p.metal, p.edge], null, {"rows": 4, "bulge": 0.3, "sway": s * 0.02})


## Two eaves of black lacquer edged in gold, turned up at the tip, over a wide sleeve.
static func _shoulder(b: Dictionary, p: Dictionary, side: float) -> void:
	var red := F.satin(p.cloth)
	var black := F.satin(p.dark)
	G.sleeve(b, side, [Vector4(0.054, 0.02, 0.026, 0), Vector4(0.026, 0.06, 0.064, 0), Vector4(-0.07, 0.07, 0.076, 0), Vector4(-0.17, 0.082, 0.1, 0), Vector4(-0.235, 0.096, 0.126, 0)], [red, red, red.darkened(0.08)], {"n": 14, "steps": 4, "trim": p.metal, "band": 0.01, "line": [black, 0.024], "lining": F.satin(p.deep), "inset": 0.007, "cut": "back", "drop": 0.03})
	for k in 2:
		var way := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.42 + 0.34 * k)
		C.petal(b, Vector3(side * (-0.02 + 0.006 * k), 0.066 - 0.03 * k, -0.002), way * Basis(Vector3.RIGHT, PI * 0.5 - 0.1), 0.142 - 0.006 * k, 0.17 - 0.012 * k, "spear", [black, black.lightened(0.06)] if k == 0 else [red, red.darkened(0.1)], p.metal, {"rows": 5, "edge": 0.011, "bulge": 0.17, "lean": 0.02, "curl": 0.05 - 0.03 * k, "both": true, "back": F.satin(p.deep)})
	C.gem(b, Vector3(side * 0.045, 0.086, 0), Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -1.0), Vector3(0.034, 0.046, 0.02), p.gem, p.metal, "drop", 8)


## The crown-pin round his topknot, the white lock, the hair down his back.
static func _head(b: Dictionary, p: Dictionary) -> void:
	var hair: Color = p.hair
	var knot := Vector3(0, 0.352, -0.05)
	C.turn(b, knot, Basis(Vector3.RIGHT, -0.2), [Vector2(0.0, 0.088), Vector2(0.034, 0.076), Vector2(0.05, 0.044), Vector2(0.038, 0.006), Vector2(0.056, -0.034)], [hair.lightened(0.12), hair.lightened(0.05), hair, hair, hair], 10)
	var lean := Basis(Vector3.RIGHT, -0.2)
	C.circlet(b, knot + lean.y * 0.012, lean, Vector2(0.045, 0.045), 0.012, p.metal, null, 12)
	for k in 5:
		var deg := -76.0 + 38.0 * k
		var a := deg_to_rad(deg)
		C.petal(b, knot + lean * Vector3(sin(a) * 0.05, 0.016, cos(a) * 0.05), lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.12), 0.1 - 0.018 * absf(k - 2.0), 0.044, "leaf", [p.metal, p.edge], p.edge, {"rows": 3, "both": true, "edge": 0.005})
	C.gem(b, knot + lean * Vector3(0, 0.03, 0.062), lean, Vector3(0.024, 0.032, 0.016), Color(F.gem(Color("ff4038"))), p.metal, "drop", 7)
	R.tube(b, [knot + Vector3(-0.13, 0.044, 0.0), knot + Vector3(0, 0.034, 0.004), knot + Vector3(0.13, 0.044, 0.0)], [0.005, 0.008, 0.005], [p.metal, p.edge, p.metal], 5)
	for s: float in [-1.0, 1.0]:
		R.ball(b, knot + Vector3(s * 0.134, 0.044, 0), 0.014, [p.edge, p.metal], 6, 4)
	# White as the snow he meditated in: one lock, from the parting to the jaw.
	var white: Color = p.white
	P.lock(b, Tailor.curve([Vector3(0.012, 0.29, 0.092), Vector3(0.07, 0.275, 0.128), Vector3(0.132, 0.2, 0.126), Vector3(0.156, 0.11, 0.09), Vector3(0.15, 0.02, 0.075), Vector3(0.128, -0.06, 0.082)], 2), 0.05, Vector3(0.5, 0.35, 0.8), white.darkened(0.08), white, {"start": 0.3, "belly": 0.5, "crease": 0.2})
	P.lock(b, Tailor.curve([Vector3(0.012, 0.296, 0.08), Vector3(0.026, 0.335, 0.0), Vector3(0.012, 0.36, -0.04)], 2), 0.034, Vector3(0.2, 1, 0.2), white, white.darkened(0.05), {"start": 0.6, "belly": 0.4, "taper": 0.4, "crease": 0.2})
	# The fall of his hair.
	for k in 5:
		var x := (k - 2.0) * 0.052
		P.tress(b, Vector3(x, 0.16, -0.19 + 0.05 * absf(x) / 0.1), Vector3(x * 1.2, -1.0, -0.12).normalized(), Vector3(x * 3.0, 0.1, -1).normalized(), 0.56 - 0.05 * absf(k - 2.0), 0.092, hair, hair.lightened(0.1), 0.05 * (k - 2.0), 0.02, {"rows": 5, "belly": 0.5, "crease": 0.26, "taper": 0.6})
	# A short beard under the lip.
	P.tress(b, Vector3(0, -0.004, 0.128), Vector3(0, -1, 0.1), Vector3(0, 0.1, 1), 0.075, 0.034, hair, hair.lightened(0.08), 0.0, 0.1, {"rows": 3})


static func _swords(b: Dictionary, p: Dictionary) -> void:
	var red := F.satin(p.cloth)
	var black := F.satin(p.dark)
	for s: float in [-1.0, 1.0]:
		var top := Vector3(s * 0.215, 0.31, -0.168 - 0.02 * s)
		var foot := Vector3(-s * 0.2, -0.33, -0.2 - 0.02 * s)
		var up := (top - foot).normalized()
		var x := up.cross(Vector3.BACK).normalized()
		var turn := Basis(x, up, x.cross(up)).orthonormalized()
		var neck := top - up * 0.13
		var long := foot.distance_to(neck)
		G.hull(b, neck, turn, [Vector4(0.0, 0.024, 0.014, 0), Vector4(-long * 0.92, 0.021, 0.012, 0), Vector4(-long, 0.0, 0.004, 0)], [red, red.darkened(0.15), p.deep], 0.8, 8)
		for f: float in [0.03, 0.42, 0.86]:
			C.circlet(b, neck - up * long * f, turn, Vector2(0.024, 0.015), 0.012, p.metal, null, 8)
		C.turn(b, neck + up * 0.012, turn, [Vector2(0.02, 0.012), Vector2(0.046, 0.008), Vector2(0.05, 0.0), Vector2(0.04, -0.008), Vector2(0.016, -0.01)], [p.metal, p.edge, p.metal, p.metal, p.metal], 8)
		R.tube(b, [neck + up * 0.02, neck + up * 0.09, neck + up * 0.15], [0.0155, 0.0145, 0.0155], [black, black.lightened(0.06), black], 6)
		R.ball(b, neck + up * 0.162, 0.022, [p.edge, p.metal, p.metal], 7, 4)
		R.tassel(b, neck + up * 0.158 + Vector3(s * 0.022, -0.012, 0), 0.085, red, p.metal, Basis(Vector3.BACK, s * 0.12))
	# The cords that carry them.
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.09, 0.128, -0.03), Vector3(s * 0.075, 0.09, -0.1), Vector3(0, 0.0, -0.135)], [Vector3(0, 1, -0.4), Vector3(0, 0.2, -1)], 0.028, [black, black], {"trim": p.metal, "edge": 0.005})


## The short string he counts by, looped over his fingers.
static func _beads(b: Dictionary, p: Dictionary) -> void:
	var at := G.grip(-1.0)
	G.necklace(b, [at + Vector3(0.012, -0.01, 0.042), at + Vector3(0.028, -0.07, 0.044), at + Vector3(0.0, -0.13, 0.034), at + Vector3(-0.03, -0.07, 0.02), at + Vector3(-0.022, -0.01, 0.03)], 13, 0.0135, [p.bead, p.bead, p.bead, p.gem], 0, 6)
	R.tassel(b, at + Vector3(0.0, -0.152, 0.034), 0.075, F.satin(p.cloth), p.metal)
