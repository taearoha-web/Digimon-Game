extends RefCounted
## ผู้เฝ้าวิหารโลหิต: the captain who leads the great raids. A one-eyed veteran in dark-red
## plate, his horned helmet pushed up from his brow, a cape of dragon scales that he cut
## himself, a dragon's head on his shoulder and a great axe across his back.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 0, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("7a6f76"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("3a2028"), "sheen": 0.08, "glow": Color.BLACK}
const SIZE := 1.12
const IDLE := "Idle"
const PALETTE := {"metal": Color("a01f2a"), "edge": Color("e6b04e"), "cloth": Color("5a1520"), "gem": Color("ff6a2c"), "dark": Color("38161e"), "light": Color("ffb066"),
	"steel": Color("6a6472"), "bone": Color("f0dfc0"), "scale": Color("7e1626"), "hide": Color("4c3028")}
const PARTS := ["chest", "belt", "pauldron", "shoe", "helm", "back"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var steel := F.metal(p.steel)
	match part:
		"chest":
			G.bodice(b, [p.metal, p.metal, (p.metal as Color).darkened(0.25)], {"steps": 3, "n": 18})
			# The breastplate's two raised halves, their gold border, the dragon's eye.
			for s: float in [-1.0, 1.0]:
				H.dome(b, Vector3(s * 0.045, -0.02, 0.03), Basis(Vector3.UP, s * 0.28), Vector3(0.082, 0.098, 0.098), 62.0, 62.0, -52.0, [(p.metal as Color).lightened(0.1), p.metal, (p.metal as Color).darkened(0.2)], p.edge, 0.2, 0.0, 8, 3, 0.13)
			C.robe(b, Vector3(0, 0, -0.01), I, [Vector4(0.07, 0.112, 0.106, 0), Vector4(0.108, 0.098, 0.094, 0), Vector4(0.14, 0.114, 0.108, 0)], [steel, steel], {"n": 18, "steps": 2, "from": 14.0, "to": 346.0, "trim": p.edge, "band": 0.009})
			C.gem(b, Vector3(0, 0.024, 0.138), Basis(Vector3.RIGHT, -0.15), Vector3(0.036, 0.05, 0.02), p.gem, p.edge, "diamond", 6)
			C.strip(b, [Vector3(-0.112, 0.07, 0.03), Vector3(-0.07, 0.056, 0.106), Vector3(0.0, 0.0, 0.134), Vector3(0.076, -0.066, 0.126), Vector3(0.124, -0.118, 0.066)], [Vector3(-1, 0.5, 0.4), Vector3(-0.4, 0.3, 1), Vector3(0, 0.1, 1), Vector3(0.4, 0, 1), Vector3(1, 0, 0.5)], 0.03, [p.hide, p.hide], {"trim": (p.hide as Color).lightened(0.25), "edge": 0.004})
		"belt":
			_belt(b, p, steel)
		"pauldron":
			for k in 3:
				G.shoulder(b, side, Vector3(0.112 - 0.012 * k, 0.1 - 0.008 * k, 0.106 - 0.01 * k), [(p.metal as Color).lightened(0.08 - 0.06 * k), (p.metal as Color).darkened(0.14 + 0.06 * k)], p.edge, {"up": 0.012 - 0.036 * k, "low": -6.0, "n": 14, "lean": 0.32 + 0.1 * k})
			if side > 0.0:
				Drake.dragon(b, Vector3(0.07, 0.112, 0.012), Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, 0.12), 0.066, {"hide": p.scale, "horn": p.bone, "gem": p.gem, "fin": p.edge}, 1)
			else:
				for k in 3:
					Drake.horn(b, [Vector3(-0.05 - 0.034 * k, 0.1 - 0.028 * k, -0.01), Vector3(-0.075 - 0.04 * k, 0.145 - 0.03 * k, -0.014), Vector3(-0.09 - 0.05 * k, 0.19 - 0.036 * k, -0.03)], 0.018, p.bone, 1, 2, 5)
		"shoe":
			G.shoe(b, side, (p.metal as Color).darkened(0.32), p.edge, {"toe": 0.012})
		"helm":
			_helmet(b, p, steel)
		"back":
			_back(b, p, steel)


static func _belt(b: Dictionary, p: Dictionary, steel: Color) -> void:
	G.skirt(b, -0.1, 0.18, [p.cloth, p.cloth, p.dark], 0.0, {"n": 18, "steps": 2})
	# Tassets of three lames either side and behind, a dragon-skin panel before.
	for a: float in [-62.0, 62.0, -118.0, 118.0, 180.0]:
		for k in 2:
			H.leaf(b, a, Vector2(0.142 + 0.018 * k, 0.136 + 0.018 * k), 0.082 - 0.062 * k, 0.098, 0.098 + 0.012 * k, [(p.metal as Color).lightened(0.06), (p.metal as Color).darkened(0.2)], p.edge, "shield", 14.0, 0.0, 0.007, 0.0, 3, G.HZ)
	G.apron(b, 0.27, 0.088, F.scale(p.scale), p.edge, 0.136, {"end": "point", "tip": 0.04})
	G.belt(b, 0.088, 0.02, p.hide, p.edge, 0.0, 0.016)
	Drake.dragon(b, Vector3(0, 0.088, 0.132), Basis(Vector3.RIGHT, 0.5), 0.044, {"hide": p.edge, "horn": p.bone, "gem": p.gem, "fin": p.edge}, 0)
	G.pouch(b, -34.0, 0.03, Vector2(0.05, 0.06), p.hide, p.edge, 0.168)


## The helmet, pushed back off the brow, the patch on the lost eye, the short grey beard.
static func _helmet(b: Dictionary, p: Dictionary, steel: Color) -> void:
	var at := Vector3(-0.005, 0.185, -0.045)
	var lean := Basis(Vector3.RIGHT, -0.42)
	C.turn(b, at, lean, [Vector2(0.0, 0.2), Vector2(0.07, 0.19), Vector2(0.14, 0.15), Vector2(0.186, 0.086), Vector2(0.204, 0.01), Vector2(0.204, -0.03)], [(p.metal as Color).lightened(0.14), p.metal, p.metal, p.metal, (p.metal as Color).darkened(0.15), (p.metal as Color).darkened(0.2)], 18)
	C.circlet(b, at + lean * Vector3(0, -0.012, 0), lean, Vector2(0.21, 0.21), 0.024, p.edge, steel, 20)
	# A crest from the nose guard over the crown, the guard standing up before it.
	var ridge := []
	for k in 6:
		var a := deg_to_rad(lerpf(84.0, -60.0, k / 5.0))
		ridge.append(at + lean * Vector3(0, cos(a) * 0.212, sin(a) * 0.212))
	C.strip(b, ridge, [lean * Vector3(0, 0.1, 1), lean * Vector3(0, 0.5, 1), lean * Vector3(0, 1, 0.5), lean * Vector3(0, 1, 0), lean * Vector3(0, 1, -0.6), lean * Vector3(0, 0.5, -1)], 0.04, [p.edge, p.edge], {"bulge": 0.4})
	C.plaque(b, at + lean * Vector3(0, 0.034, 0.216), lean * Basis(Vector3.RIGHT, -0.16), C.shield_line(0.11, 0.12), p.edge, steel, 0.01, 0.74)
	C.gem(b, at + lean * Vector3(0, 0.04, 0.224), lean, Vector3(0.028, 0.034, 0.016), p.gem, null, "diamond", 6)
	for s: float in [-1.0, 1.0]:
		C.turn(b, at + lean * Vector3(s * 0.196, 0.03, 0.0), lean * Basis(Vector3.BACK, -s * PI * 0.5), [Vector2(0.03, 0.03), Vector2(0.046, 0.014), Vector2(0.05, 0.0)], [p.edge, p.edge, (p.edge as Color).darkened(0.2)], 8)
		Drake.horn(b, [at + lean * Vector3(s * 0.2, 0.03, 0.0), at + lean * Vector3(s * 0.29, 0.05, 0.02), at + lean * Vector3(s * 0.345, 0.14, 0.05), at + lean * Vector3(s * 0.32, 0.25, 0.09)], 0.042, p.bone, 2, 3, 7)
	# The patch and its band.
	C.plaque(b, Vector3(-0.062, 0.092, 0.136), Basis(Vector3.UP, -0.22), C.round_line(0.04, 0.036, 10), p.dark, null, 0.008, 0.8)
	for q: Array in [[Vector3(-0.062, 0.12, 0.136), Vector3(0.03, 0.17, 0.142), Vector3(0.13, 0.19, 0.06)], [Vector3(-0.09, 0.086, 0.128), Vector3(-0.135, 0.08, 0.06), Vector3(-0.15, 0.08, -0.02)]]:
		C.strip(b, Tailor.curve(q, 2), Vector3(signf(q[2].x) * 0.4, 0.1, 1), 0.012, [p.dark, p.dark], {"cols": 1})
	G.beard(b, Color("6e646c"), 0.06, Vector3(0, -0.008, 0.112), Vector2(0.112, 0.1), 0.062)


## The cape of scales, and over it the axe.
static func _back(b: Dictionary, p: Dictionary, steel: Color) -> void:
	G.cloak(b, -0.37, 0.25, [p.dark, p.dark], p.edge, p.cloth, {"n": 18, "steps": 3, "cut": "points", "teeth": 5.0, "drop": 0.05, "folds": 0.0, "gather": 0.0, "half": 84.0})
	var rows := G.cloak_rows(-0.37, 0.25)
	var courses := []
	for k in 7:
		var v: Vector3 = C.lay(rows, 90.0, 0.05 - 0.066 * k, 0.0, 0.005, 1)[0]
		var w: Vector3 = C.lay(rows, 180.0, 0.05 - 0.066 * k, 0.0, 0.005, 1)[0]
		courses.append(Vector4(0.05 - 0.066 * k, v.x + 0.006, -w.z - 0.012, -0.02))
	Drake.mail(b, courses, 9, 0.074, p.scale, (p.metal as Color).lightened(0.12), 99.0, 261.0)
	H.ruff(b, Vector3(0, 0.086, -0.02), Vector2(0.13, 0.118), 15, [0.06, 0.09], 0.07, p.dark, (p.hide as Color).lightened(0.3), 50.0, 1.2, 0.0, 62.0, 298.0)
	# The axe: a shaft from the left hip to over the right shoulder, two broad bits.
	var turn := Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.62)
	var at := Vector3(0, -0.06, -0.245)
	G.bough(b, [at + turn * Vector3(0, -0.34, 0), at + turn * Vector3(0, 0.42, 0)], 0.0165, 0.0165, [p.hide, (p.hide as Color).lightened(0.15), p.hide], 3, 7)
	C.turn(b, at + turn * Vector3(0, -0.34, 0), turn, [Vector2(0.016, 0.02), Vector2(0.03, 0.0), Vector2(0.0, -0.036)], [p.edge, p.edge, p.edge], 7)
	Drake.horn(b, [at + turn * Vector3(0, 0.4, 0), at + turn * Vector3(0, 0.46, 0), at + turn * Vector3(0, 0.52, 0)], 0.018, p.steel, 0, 1, 6)
	for s: float in [-1.0, 1.0]:
		var line := []
		for v: Vector2 in [Vector2(0.0, 0.034), Vector2(0.05, 0.036), Vector2(0.104, 0.112), Vector2(0.152, 0.066), Vector2(0.17, 0.0), Vector2(0.152, -0.072), Vector2(0.096, -0.128), Vector2(0.05, -0.04), Vector2(0.0, -0.034)]:
			line.append(Vector2(v.x * s, v.y))
		if s < 0.0:
			line.reverse()
		C.plaque(b, at + turn * Vector3(0, 0.33, 0), turn, line, F.metal(Color("c9c6d2")), p.metal, 0.016, 0.7, true)
	C.gem(b, at + turn * Vector3(0, 0.33, 0.018), turn, Vector3(0.036, 0.036, 0.016), p.gem, p.edge, "oval", 6)
