extends RefCounted
## ช่างตีเหล็กหนวดแดง: the smith, as broad as his own anvil. A beard like the fire he works
## at, plaited in two and ringed with brass, moustaches curled with the tongs; goggles pushed
## up on his brow, sleeves torn off at the shoulder, a scorched leather apron, gloves up to
## the elbows and his great hammer.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 0, "npc_paint": {"skin_tone": Color("e6a67c"), "hair_tint": Color("c23c1c"), "eye_tint": Color("5a8f3c"), "acc": 0}}
const CLOTH := {"cloth": Color("5a4a48"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.12
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("d99a3c"), "edge": Color("ffd98a"), "cloth": Color("e9dcc4"), "gem": Color("4fd0e8"), "dark": Color("4a2a18"), "light": Color("ffb35a"),
	"skin": Color("e6a67c"), "beard": Color("cf3f1a"), "tip": Color("f2742c"), "apron": Color("8a4f28"), "glove": Color("6b3a1e"), "steel": Color("aeb9c8"), "wood": Color("a8703c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _chest(b, p)
		"belt": _belt(b, p)
		"pauldron": _arm(b, p, side)
		"helm": _head(b, p)
		"held_r": _hammer(b, p)
		"held_l": G.glove(b, IDLE, 1.0, p.glove, p.apron, p.dark, 0.1, 0.07, 1.4)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	# A barrel of a chest under linen.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.08, 0.07, 0), Vector4(0.066, 0.13, 0.1, 0), Vector4(0.0, 0.152, 0.122, 0.002), Vector4(-0.08, 0.152, 0.126, 0.004), Vector4(-0.15, 0.145, 0.12, 0.002)], [p.cloth, p.cloth, (p.cloth as Color).darkened(0.06)], {"n": 18, "steps": 4})
	# The apron's bib, its straps over the shoulders and crossed behind.
	var bib := [Vector4(0.03, 0.158, 0.13, 0.002), Vector4(-0.08, 0.161, 0.136, 0.004), Vector4(-0.155, 0.156, 0.132, 0.002)]
	C.robe(b, Vector3.ZERO, I, bib, [(p.apron as Color).lightened(0.05), p.apron], {"from": -48.0, "to": 48.0, "n": 8, "steps": 3, "trim": p.dark, "band": 0.004, "side": 0.012})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.036, 0.158, 0.13, 0.002), Vector4(0.016, 0.163, 0.135, 0.002)], [p.dark, p.dark], {"from": -48.0, "to": 48.0, "n": 8, "steps": 1})
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.092, 0.024, 0.112), Vector3(s * 0.09, 0.076, 0.09), Vector3(s * 0.082, 0.11, 0.03), Vector3(s * 0.074, 0.106, -0.05), Vector3(s * 0.03, 0.03, -0.124), Vector3(s * -0.05, -0.08, -0.13), Vector3(s * -0.09, -0.15, -0.106)], [Vector3(s * 0.3, 0.2, 1), Vector3(s * 0.2, 0.7, 0.7), Vector3(0, 1, 0), Vector3(0, 0.6, -0.8), Vector3(0, 0, -1), Vector3(0, 0, -1)], 0.036, [p.dark, p.dark], {"bulge": 0.25})
		C.gem(b, Vector3(s * 0.093, 0.03, 0.122), Basis(Vector3.UP, s * 0.5), Vector3(0.03, 0.03, 0.014), p.metal, null, "oval", 7)
	# A pocket with a rule and a pencil in it.
	C.petal(b, Vector3(0.05, -0.05, 0.138), C.down(Basis(Vector3.UP, 0.35)), 0.074, 0.08, "tongue", [(p.apron as Color).lightened(0.12), (p.apron as Color).lightened(0.06)], p.dark, {"rows": 3, "edge": 0.006, "bulge": 0.12})


static func _belt(b: Dictionary, p: Dictionary) -> void:
	# The linen's hem, the apron to the shins, slit where he strides.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.142, 0.118, 0), Vector4(0.05, 0.156, 0.134, 0), Vector4(-0.03, 0.172, 0.15, 0)], [p.cloth, (p.cloth as Color).darkened(0.08)], {"from": 42.0, "to": 318.0, "n": 16, "steps": 2, "folds": 6.0, "deep": 0.04, "lining": (p.cloth as Color).darkened(0.35)})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.152, 0.128, 0.002), Vector4(0.03, 0.166, 0.15, 0.002), Vector4(-0.08, 0.176, 0.168, 0.004), Vector4(-0.165, 0.182, 0.184, 0.006)], [p.apron, p.apron, (p.apron as Color).darkened(0.12)], {"from": -56.0, "to": 56.0, "n": 12, "steps": 4, "folds": 5.0, "deep": 0.03, "trim": p.dark, "band": 0.012, "lining": (p.apron as Color).darkened(0.4), "cut": "middle", "drop": 0.03})
	# Two broad pockets, hot metal's burns between them.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.082, 0.035, 0.143), C.down(Basis(Vector3.UP, s * 0.5) * Basis(Vector3.RIGHT, -0.2)), 0.1, 0.09, "tongue", [(p.apron as Color).lightened(0.14), (p.apron as Color).lightened(0.05)], p.dark, {"rows": 3, "edge": 0.007, "bulge": 0.14})
	# The belt, its plate, and the tongs in it.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.132, 0.156, 0.133, 0.002), Vector4(0.108, 0.161, 0.138, 0.002), Vector4(0.084, 0.158, 0.135, 0.002)], [p.dark, (p.dark as Color).lightened(0.12), p.dark], {"n": 20, "steps": 2})
	C.plaque(b, Vector3(0, 0.108, 0.141), I, C.round_line(0.044, 0.038, 12), p.metal, (p.steel as Color), 0.012, 0.72)
	C.plaque(b, Vector3(0, 0.108, 0.152), I, C.star_line(0.02, 4, 0.5), p.edge, null, 0.005)
	for s: float in [-1.0, 1.0]:
		R.tube(b, [Vector3(0.15 + s * 0.012, 0.18, 0.05), Vector3(0.158 - s * 0.004, 0.1, 0.06), Vector3(0.17 - s * 0.022, -0.02, 0.066), Vector3(0.176 - s * 0.004, -0.06, 0.068)], [0.009, 0.0095, 0.008, 0.006], [F.metal((p.steel as Color).darkened(0.35)), F.metal((p.steel as Color).darkened(0.25))], 4)


## A bare arm that has swung a hammer for thirty years, the sleeve torn off above it.
static func _arm(b: Dictionary, p: Dictionary, side: float) -> void:
	var skin: Color = p.skin
	G.sleeve(b, side, [Vector4(0.056, 0.02, 0.024, 0), Vector4(0.03, 0.064, 0.07, 0), Vector4(-0.02, 0.083, 0.087, 0), Vector4(-0.07, 0.082, 0.086, 0.001), Vector4(-0.11, 0.068, 0.072, 0.001), Vector4(-0.15, 0.064, 0.066, 0)], [skin.lightened(0.05), skin.lightened(0.05), skin, skin.darkened(0.05)], {"n": 12, "steps": 6})
	G.sleeve(b, side, [Vector4(0.062, 0.02, 0.024, 0), Vector4(0.036, 0.069, 0.075, 0), Vector4(-0.008, 0.093, 0.098, 0)], [p.cloth, (p.cloth as Color).darkened(0.05)], {"n": 12, "steps": 2, "cut": "points", "teeth": 5.0, "drop": 0.02, "lining": (p.cloth as Color).darkened(0.35)})
	# A band of brass round the muscle.
	C.circlet(b, Basis(Vector3.BACK, side * G.ARM) * Vector3(0, -0.092, 0.002), Basis(Vector3.BACK, side * G.ARM), Vector2(0.077, 0.081), 0.009, p.metal, null, 12)


static func _head(b: Dictionary, p: Dictionary) -> void:
	var fire: Color = p.beard
	var tip: Color = p.tip
	# The beard: one great apron of hair from ear to ear, locks over it.
	var spot := func(deg: float, u: float, lift: float) -> Vector3:
		var a := deg_to_rad(deg)
		var x := absf(deg) / 84.0
		var top := lerpf(0.014, 0.08, pow(x, 3.0))
		var low := lerpf(-0.25, -0.02, pow(x, 1.5))
		var bulge := sin(PI * minf(u * 0.9 + 0.08, 1.0))
		var rx := lerpf(0.132, 0.05, u) + 0.05 * bulge
		var rz := lerpf(0.1, 0.112, u) + 0.06 * bulge
		return Vector3(sin(a) * (rx + lift), lerpf(top, low, u), cos(a) * (rz + lift) + 0.0)
	var pts := []
	var cols := []
	var outs := []
	for i in 6:
		var u := i / 5.0
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for j in 15:
			var deg := lerpf(-84.0, 84.0, j / 14.0)
			line.append(spot.call(deg, u, 0.007 if j % 2 == 1 else -0.004))
			tint.append(fire.lerp(tip, 0.55 * u).darkened(0.0 if j % 2 == 1 else 0.16))
			out.append(Vector3(sin(deg_to_rad(deg)), -0.2, cos(deg_to_rad(deg))))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)
	for q in [[-52.0, 0.13, -0.2], [-27.0, 0.14, -0.12], [0.0, 0.13, 0.05], [27.0, 0.14, 0.12], [52.0, 0.13, 0.2]]:
		var out := Vector3(sin(deg_to_rad(q[0])), 0, cos(deg_to_rad(q[0])))
		P.tress(b, spot.call(q[0], 0.06, -0.004), (Vector3(out.x * 0.2, -1, 0.16)).normalized(), out, q[1], 0.06, fire.darkened(0.04), fire.lerp(tip, 0.35), q[2], 0.1, {"rows": 3, "crease": 0.2})
	for q in [[-62.0, 0.1, -0.3], [-40.0, 0.12, -0.24], [-20.0, 0.13, -0.1], [20.0, 0.13, 0.1], [40.0, 0.12, 0.24], [62.0, 0.1, 0.3], [0.0, 0.12, 0.0]]:
		var deg: float = q[0]
		var out := Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))
		P.tress(b, spot.call(deg, 0.52, 0.0), (Vector3(-out.x * 0.35, -1, 0.05)).normalized(), out, q[1], 0.062, fire.lerp(tip, 0.15), tip, q[2], 0.12, {"rows": 3, "crease": 0.22})
	for s: float in [-1.0, 1.0]:
		G.braid(b, [Vector3(s * 0.04, -0.1, 0.15), Vector3(s * 0.052, -0.19, 0.176), Vector3(s * 0.056, -0.285, 0.18)], 4.0, 0.03, 0.022, fire.lerp(tip, 0.4), p.metal, Vector3.BACK, 0.05)
		# The moustache, waxed to a curl.
		var line := Tailor.curve([Vector3(s * 0.003, 0.034, 0.122), Vector3(s * 0.05, 0.022, 0.13), Vector3(s * 0.098, 0.0, 0.114), Vector3(s * 0.144, 0.022, 0.096), Vector3(s * 0.142, 0.06, 0.104)], 2)
		R.tube(b, line, [0.008, 0.0135, 0.018, 0.0195, 0.0185, 0.015, 0.011, 0.007, 0.002], [tip, tip.lightened(0.05), fire], 6)
		P.tress(b, Vector3(s * 0.022, 0.128, 0.139), Vector3(s, 0.22, -0.14).normalized(), Vector3(s * 0.2, 0.1, 1).normalized(), 0.066, 0.028, fire, fire, s * 0.2, 0.0, {"rows": 3})
	_goggles(b, p)


static func _goggles(b: Dictionary, p: Dictionary) -> void:
	var lean := Basis(Vector3.RIGHT, -0.24)
	var at := Vector3(-0.01, 0.208, -0.02)
	R.band(b, at, lean, Vector2(0.186, 0.184), [[0.02, 0.0], [0.0, 0.006], [-0.02, 0.0]], [p.dark, (p.dark as Color).lightened(0.15), p.dark], 22)
	for s: float in [-1.0, 1.0]:
		var way := lean * Basis(Vector3.UP, s * 0.34)
		var eye := at + lean * Vector3(s * 0.062, 0.006, 0.18)
		C.turn(b, eye, way * Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.034, 0.046), Vector2(0.046, 0.046), Vector2(0.052, 0.036), Vector2(0.05, 0.0), Vector2(0.058, -0.01)], [p.metal, p.edge, p.metal, p.metal, p.dark], 10)
		C.gem(b, eye + way.z * 0.034, way, Vector3(0.076, 0.076, 0.022), p.gem, null, "oval", 8)
	R.tube(b, [at + lean * Vector3(-0.024, 0.008, 0.21), at + lean * Vector3(0.024, 0.008, 0.21)], [0.009, 0.009], [p.metal, p.metal], 5)


## The hammer over his shoulder, and the glove that holds it.
static func _hammer(b: Dictionary, p: Dictionary) -> void:
	G.glove(b, IDLE, -1.0, p.glove, p.apron, p.dark, 0.1, 0.07, 1.4)
	var w := G.hand(IDLE, -1.0)
	var at := G.grip(-1.0)
	var up := (w * Vector3(-0.2, 0.86, -0.46)).normalized()
	var out := (w * Vector3(-1.0, -0.2, 0.0)).normalized()
	out = (out - up * out.dot(up)).normalized()
	var turn := Basis(out, up, out.cross(up)).orthonormalized()
	var steel := F.metal(p.steel)
	R.lathe(b, at, turn, [[0.42, 0.018, p.wood], [0.1, 0.0175, p.wood], [0.1, 0.021, p.dark], [-0.07, 0.021, p.dark], [-0.07, 0.024, p.metal], [-0.1, 0.027, p.metal], [-0.115, 0.012, p.metal]], 7)
	var top := at + up * 0.43
	var lie := turn * Basis(Vector3.BACK, PI * 0.5)
	G.hull(b, top, lie, [Vector4(0.13, 0.0, 0.0, 0), Vector4(0.13, 0.058, 0.058, 0), Vector4(0.118, 0.07, 0.07, 0), Vector4(0.07, 0.07, 0.07, 0), Vector4(0.056, 0.056, 0.056, 0), Vector4(-0.056, 0.056, 0.056, 0), Vector4(-0.07, 0.07, 0.07, 0), Vector4(-0.118, 0.07, 0.07, 0), Vector4(-0.13, 0.058, 0.058, 0), Vector4(-0.13, 0.0, 0.0, 0)], [steel.lightened(0.2), steel, steel, steel.darkened(0.1), steel.darkened(0.25), steel.darkened(0.25), steel.darkened(0.1), steel, steel, steel.lightened(0.2)], 0.5, 12)
	for s: float in [-1.0, 1.0]:
		C.circlet(b, top + lie.y * s * 0.05, lie, Vector2(0.056, 0.056), 0.01, p.metal, null, 12)
	C.turn(b, top + up * 0.06, turn, [Vector2(0.0, 0.03), Vector2(0.018, 0.022), Vector2(0.026, 0.0)], [p.edge, p.metal, p.metal], 7)
	C.gem(b, top + turn.z * 0.056, turn, Vector3(0.05, 0.05, 0.018), F.gem(Color("ff8a2a")), p.metal, "diamond")
