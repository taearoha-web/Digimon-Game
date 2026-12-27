extends RefCounted
## ผู้เฝ้าหอคอยห้วงวิบัติ: the keeper of the tower that never ends. A young face under white
## hair, deep in a hood of blue-violet; a robe that closes with a moon, a cloak whose inside is
## the night sky; an hourglass at the belt, and on a crooked staff a lantern of blue flame.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 0, "body": 0, "npc_paint": {"skin_tone": Color("f4dcd6"), "hair_tint": Color("e4e6fa"), "eye_tint": Color("4fc0ff"), "acc": 0}}
const CLOTH := {"cloth": Color("2c2560"), "sheen": 0.12, "glow": Color.BLACK}
const SIZE := 1.04
const IDLE := "Idle"
const PALETTE := {"metal": Color("cfd8f4"), "edge": Color("f2f6ff"), "cloth": Color("4636b4"), "gem": Color("5fd0ff"), "dark": Color("1d1850"), "light": Color("8fe4ff"),
	"night": Color("2a2186"), "violet": Color("7a5ce6"), "wood": Color("6b4a52"), "gold": Color("eebf5c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var cloth := F.satin(p.cloth)
	var night := F.satin(p.night)
	var violet := F.satin(p.violet)
	match part:
		"chest":
			G.bodice(b, [night, night], {"steps": 2})
			# A cape collar with its points, closed by the moon.
			G.mantle(b, -0.03, 0.2, [cloth, cloth, night], p.metal, {"cut": "points", "teeth": 9.0, "drop": 0.032, "n": 36, "band": 0.008})
			C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.1, 0.084, 0.08, 0), Vector4(0.128, 0.108, 0.1, 0), Vector4(0.142, 0.122, 0.114, 0)], [night, violet], {"n": 18, "steps": 2, "from": 24.0, "to": 336.0, "trim": p.metal, "band": 0.006})
			R.crescent(b, Vector3(0, 0.052, 0.126), Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.BACK, 0.5), 0.036, 0.42, 96.0, 0.007, p.metal, null, true, 10)
			C.gem(b, Vector3(0, 0.054, 0.128), Basis(Vector3.RIGHT, -0.35), Vector3(0.024, 0.024, 0.014), p.gem, null, "oval", 6)
			for k in 5:
				var a := deg_to_rad([-128.0, -52.0, 40.0, 84.0, 150.0][k])
				G.spark(b, Vector3(sin(a) * 0.184, 0.002, cos(a) * 0.162 - 0.01), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.5), 0.016, p.edge)
		"belt":
			_robe(b, p, cloth, night, violet)
		"pauldron":
			G.sleeve(b, side, [[0.03, 0.04], [-0.02, 0.064], [-0.09, 0.066], [-0.165, 0.112]], [cloth, cloth, night], {"n": 18, "trim": p.metal, "band": 0.009, "lining": violet, "cut": func(_f: float, a: float) -> float: return pow(0.5 + 0.5 * cos(a - side * 2.4), 1.5), "drop": 0.06, "line": [violet, 0.012]})
		"helm":
			G.hood(b, [F.satin(p.cloth), night], violet, p.metal, {"tip": Vector3(0, 0.25, -0.37), "size": 1.03})
			for k in 7:
				var x := (k - 3) / 3.0
				var a := x * 1.75
				if k == 3:
					continue
				G.spark(b, Vector3(sin(a) * 0.224, 0.13 + cos(a) * 0.236, 0.112), Basis(Vector3.BACK, -a) * Basis(Vector3.RIGHT, -0.7), 0.013, p.edge)
			C.gem(b, Vector3(0, 0.392, 0.15), Basis(Vector3.RIGHT, -0.3), Vector3(0.026, 0.04, 0.016), p.gem, p.metal, "drop", 6)
		"back":
			_cloak(b, p, cloth, night, violet)
		"held_r":
			_staff(b, p)


## The long robe, parted over a lighter one, stars along its foot, the belt and the hourglass.
static func _robe(b: Dictionary, p: Dictionary, cloth: Color, night: Color, violet: Color) -> void:
	G.skirt(b, -0.25, 0.17, [violet, violet, F.satin((p.violet as Color).darkened(0.3))], 0.0, {"n": 18, "steps": 2, "folds": 9.0, "trim": p.metal, "band": 0.007})
	G.skirt(b, -0.24, 0.2, [cloth, cloth, night], 20.0, {"grow": 0.012, "n": 26, "trim": p.metal, "band": 0.009, "folds": 6.0, "line": [violet, 0.014]})
	for k in 7:
		var a := deg_to_rad(40.0 + 40.0 * k)
		var y: float = -0.15 + 0.026 * (k % 2)
		var r := 0.196 + 0.01 * (k % 2)
		G.spark(b, Vector3(sin(a) * r, y, cos(a) * r * 0.95 - 0.014), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.22), 0.021 - 0.005 * (k % 2), p.edge)
	G.belt(b, 0.09, 0.013, p.dark, p.metal, 0.026, 0.012)
	# The hourglass on its two cords.
	var at := Vector3(0.082, 0.0, 0.142)
	var turn := Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.08)
	for s: float in [-1.0, 1.0]:
		C.strip(b, [at + turn * Vector3(s * 0.022, 0.05, 0), Vector3(0.082 + s * 0.012, 0.085, 0.124)], turn.z, 0.006, [p.gold, p.gold], {"cols": 1})
		C.turn(b, at + turn * Vector3(0, s * 0.046, 0), turn, [Vector2(0.0, 0.007), Vector2(0.034, 0.006), Vector2(0.034, -0.006), Vector2(0.0, -0.007)], [p.gold, p.edge, p.gold, p.gold], 8)
		for z: float in [-1.0, 1.0]:
			C.strip(b, [at + turn * Vector3(s * 0.026, 0.044, 0.014 * z), at + turn * Vector3(s * 0.026, -0.044, 0.014 * z)], turn * Vector3(s, 0, z), 0.007, [p.gold, p.gold], {"cols": 1, "bulge": 0.4})
	C.turn(b, at, turn, [Vector2(0.02, 0.042), Vector2(0.024, 0.026), Vector2(0.005, 0.0), Vector2(0.024, -0.026), Vector2(0.02, -0.042)], [F.gem(Color("d8f2ff")), F.gem(Color("a8dcff")), p.gem, p.gem, F.gem(Color("38a8ff"))], 8)


## The cloak: night without, and within it the sky the tower climbs through.
static func _cloak(b: Dictionary, p: Dictionary, cloth: Color, night: Color, violet: Color) -> void:
	G.cloak(b, -0.41, 0.265, [night, cloth, night], p.metal, violet, {"half": 96.0, "n": 28, "cut": "points", "teeth": 7.0, "drop": 0.05, "bite": 3.0})
	var rows := G.cloak_rows(-0.41, 0.265)
	# A constellation climbing the back, its stars joined by a thread of silver.
	var line := []
	for q: Vector2 in [Vector2(152, -0.33), Vector2(168, -0.25), Vector2(158, -0.16), Vector2(182, -0.12), Vector2(198, -0.2), Vector2(212, -0.13)]:
		var spot: Vector3 = C.lay(rows, q.x, q.y, 0.001, 0.02, 1)[0]
		line.append(spot)
	for k in line.size():
		var v: Vector3 = line[k]
		G.spark(b, v, Basis(Vector3.UP, atan2(v.x, v.z)) * Basis(Vector3.RIGHT, -0.2), 0.03 if k in [0, 3, 5] else 0.02, p.light)
		if k > 0:
			C.strip(b, [line[k - 1], v], Vector3(0, 0.1, -1), 0.0045, [p.metal, p.metal], {"cols": 1})
	for s: float in [-1.0, 1.0]:
		for k in 4:
			var spot: Vector3 = C.lay(rows, 180.0 + s * (90.0 - 9.0 * (k % 2)), -0.12 - 0.075 * k, 0.001, -0.008, 1)[0]
			G.spark(b, spot, Basis(Vector3.UP, -s * 0.35), 0.017, p.edge)


static func _staff(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(0, "Idle", -1.0)
	var line := []
	for v: Vector3 in [Vector3(-0.03, -0.345, 0.03), Vector3(-0.012, -0.16, 0.02), Vector3(0.0, 0.0, 0.0), Vector3(-0.04, 0.2, 0.03), Vector3(-0.05, 0.4, 0.05), Vector3(-0.075, 0.57, 0.06), Vector3(-0.16, 0.62, 0.08), Vector3(-0.22, 0.55, 0.095), Vector3(-0.185, 0.49, 0.1)]:
		line.append(h * v)
	G.bough(b, line, 0.019, 0.011, [(p.wood as Color).darkened(0.2), p.wood, (p.wood as Color).lightened(0.15)], 4, 7)
	# A knot in the wood, a twig off it, silver where the hand holds.
	G.bough(b, [h * Vector3(-0.05, 0.36, 0.045), h * Vector3(-0.092, 0.42, 0.04), h * Vector3(-0.09, 0.47, 0.03)], 0.011, 0.003, [p.wood], 2, 5)
	C.turn(b, h * Vector3(-0.034, 0.17, 0.026), h.basis, [Vector2(0.021, 0.016), Vector2(0.027, 0.006), Vector2(0.027, -0.006), Vector2(0.021, -0.016)], [p.metal, p.edge, p.metal, p.metal], 8)
	C.turn(b, h * Vector3(-0.03, -0.335, 0.03), h.basis, [Vector2(0.024, 0.03), Vector2(0.025, 0.0), Vector2(0.0, -0.014)], [p.metal, p.edge, p.metal], 7)
	G.lantern(b, h * Vector3(-0.22, 0.56, 0.096), h.basis, 0.175, p.metal, p.gem)
