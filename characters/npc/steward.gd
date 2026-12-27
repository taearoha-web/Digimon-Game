extends RefCounted
## พ่อบ้านกิลด์: the guild hall's butler, who was its knight before his knees objected. A
## black tailcoat with silver lace, one shoulder still in armour, white gloves and a monocle;
## three candles in one hand and in the other a silver tray with supper under its cover.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("d4d9e6"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("4a4656"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 1.05
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("cfd8e6"), "edge": Color("f4f8ff"), "cloth": Color("23202e"), "gem": Color("b8325a"), "dark": Color("15131c"), "light": Color("ffd98a"),
	"white": Color("fbfaff"), "vest": Color("8f98ae"), "wine": Color("8e1f45"), "hair": Color("dfe3ee"), "wax": Color("fff4dc")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _coat(b, p)
		"belt": _tails(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _head(b, p)
		"held_r": _candles(b, p)
		"held_l": _tray(b, p)


static func _coat(b: Dictionary, p: Dictionary) -> void:
	var black := F.satin(p.cloth)
	var white := F.satin(p.white)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.066, 0.064, -0.006), Vector4(0.1, 0.082, 0.078, -0.008), Vector4(0.03, 0.11, 0.09, -0.008), Vector4(-0.03, 0.114, 0.093, -0.008)], [white, white], {"from": -56.0, "to": 56.0, "n": 8, "steps": 3})
	# The waistcoat with its silver chain of buttons.
	C.robe(b, Vector3.ZERO, I, [Vector4(-0.012, 0.114, 0.095, -0.008), Vector4(-0.14, 0.115, 0.095, -0.008)], [F.satin(p.vest), F.satin(p.vest)], {"from": -50.0, "to": 50.0, "n": 8, "steps": 2, "cut": func(_f: float, a: float) -> float: return -0.4 * absf(sin(a)), "drop": 0.0})
	G.buttons(b, [Vector3(0, -0.044, 0.09), Vector3(0, -0.08, 0.091), Vector3(0, -0.116, 0.091)], 0.009, p.edge, 6)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.076, 0.076, -0.014), Vector4(0.1, 0.11, 0.094, -0.01), Vector4(0.02, 0.122, 0.102, -0.008), Vector4(-0.14, 0.121, 0.1, -0.01)], [black, black], {"from": 30.0, "to": 330.0, "n": 22, "steps": 4, "trim": p.metal, "band": 0.004, "side": 0.007})
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.066, 0.13, 0.04), Vector3(s * 0.074, 0.08, 0.078), Vector3(s * 0.066, 0.01, 0.094), Vector3(s * 0.054, -0.07, 0.096)], [Vector3(s * 0.5, 0.4, 1), Vector3(s * 0.35, 0, 1)], func(u: float) -> float: return lerpf(0.05, 0.016, u), [F.satin(p.wine), F.satin(p.wine)], {"trim": p.metal, "edge": 0.0055, "bulge": 0.2, "cols": 2})
		# Knots of silver lace, as on an old uniform.
		for k in 2:
			C.strip(b, [Vector3(s * 0.07, -0.084 - 0.034 * k, 0.089), Vector3(s * 0.108, -0.082 - 0.034 * k, 0.05)], Vector3(s * 0.8, 0, 1), 0.012, [p.metal, p.metal], {"bulge": 0.4})
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.118, 0.082, 0.08, 0), Vector4(0.156, 0.088, 0.088, 0)], [black, black], {"from": 40.0, "to": 320.0, "n": 14, "steps": 1, "trim": p.metal, "band": 0.008, "lining": F.satin(p.wine)})
	# A white wing collar and a bow tie.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.034, 0.112, 0.066), Basis(Vector3.UP, s * 0.5) * Basis(Vector3.RIGHT, -0.1) * Basis(Vector3.BACK, s * 0.25), 0.048, 0.05, "spear", [white, white], null, {"rows": 3, "bulge": 0.1})
	B.bow(b, Vector3(0, 0.1, 0.082), Basis(Vector3.RIGHT, -0.1), 0.036, [F.satin(p.wine), F.satin(p.wine)], F.satin((p.wine as Color).darkened(0.3)), p.metal)
	# A folded kerchief over his heart.
	C.petal(b, Vector3(0.092, -0.012, 0.074), Basis(Vector3.UP, 0.8) * Basis(Vector3.BACK, -0.15), 0.044, 0.04, "spear", [white, white], null, {"rows": 2, "bulge": 0.15})


static func _tails(b: Dictionary, p: Dictionary) -> void:
	var black := F.satin(p.cloth)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.034, 0.135, 0.09), C.down(Basis(Vector3.UP, s * 0.28) * Basis(Vector3.RIGHT, -0.08) * Basis(Vector3.BACK, -s * 0.06)), 0.076, 0.078, "spear", [F.satin(p.vest), F.satin(p.vest)], p.metal, {"rows": 4, "edge": 0.006, "bulge": 0.12})
		var from := 56.0 if s > 0.0 else 183.0
		C.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.124, 0.1, -0.012), Vector4(0.08, 0.136, 0.118, -0.014), Vector4(-0.04, 0.152, 0.146, -0.02)], [black, black, black], {"from": from, "to": from + 121.0, "n": 12, "steps": 6, "folds": 2.0, "deep": 0.04, "trim": p.metal, "band": 0.009, "lining": F.satin(p.wine), "inset": 0.01, "cut": func(_f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 2.0), "drop": 0.23, "bite": 1.4})
		C.gem(b, Vector3(s * 0.034, 0.108, -0.134), Basis(Vector3.UP, PI), Vector3(0.022, 0.022, 0.012), p.metal, null, "oval", 7)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.148, 0.124, 0.101, -0.012), Vector4(0.118, 0.129, 0.107, -0.012)], [F.satin(p.wine), F.satin(p.wine)], {"n": 20, "steps": 1, "trim": p.metal, "band": 0.006})
	# The keys of the hall on their ring.
	var ring := Vector3(-0.106, 0.088, 0.088)
	var out := Basis(Vector3.UP, -0.75)
	C.hoop(b, ring, out, 0.026, 0.0045, p.metal, 0.0, 360.0, 10)
	for k in 3:
		var way := out * Basis(Vector3.BACK, -0.34 + 0.34 * k)
		var foot := ring + way * Vector3(0, -0.026, 0.004 * k)
		R.tube(b, [foot, foot + way * Vector3(0, -0.072 + 0.01 * k, 0)], [0.0055, 0.0055], [p.edge, p.metal], 4)
		C.plaque(b, foot + way * Vector3(0.011, -0.062 + 0.01 * k, 0), way, [Vector2(-0.012, 0.01), Vector2(0.012, 0.01), Vector2(0.012, -0.01), Vector2(-0.012, -0.01)], p.metal, null, 0.004)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var black := F.satin(p.cloth)
	G.sleeve(b, side, [Vector4(0.05, 0.02, 0.024, 0), Vector4(0.028, 0.058, 0.062, 0), Vector4(-0.05, 0.073, 0.077, 0), Vector4(-0.165, 0.064, 0.068, 0)], [black, black], {"steps": 4})
	G.sleeve(b, side, [Vector4(-0.146, 0.069, 0.072, 0), Vector4(-0.196, 0.076, 0.079, 0)], [F.satin(p.wine), F.satin(p.wine)], {"steps": 1, "trim": p.metal, "band": 0.01, "lining": p.dark})
	if side > 0.0:
		# What is left of the armour: a silver shoulder in three lames.
		var steel: Color = p.metal
		for k in 2:
			G.sleeve(b, side, [Vector4(-0.028 - 0.034 * k, 0.078 - 0.002 * k, 0.084 - 0.003 * k, 0), Vector4(-0.066 - 0.034 * k, 0.088 - 0.003 * k, 0.094 - 0.004 * k, 0)], [steel.lightened(0.05), steel.darkened(0.1)], {"steps": 1, "trim": p.edge, "band": 0.005, "lining": p.dark})
		var tilt := Basis(Vector3.BACK, 0.34)
		C.turn(b, Vector3(0.004, -0.008, 0), tilt, [Vector2(0.0, 0.088), Vector2(0.044, 0.08), Vector2(0.078, 0.05), Vector2(0.092, 0.008), Vector2(0.095, -0.016)], [steel.lightened(0.2), steel.lightened(0.12), steel, steel.darkened(0.08), steel.darkened(0.12)], 14)
		C.circlet(b, Vector3(0.004, -0.008, 0) + tilt * Vector3(0, -0.016, 0), tilt, Vector2(0.096, 0.096), 0.007, p.edge, null, 14)
	else:
		C.turn(b, Vector3(-0.02, 0.056, 0), Basis(Vector3.BACK, 0.45), [Vector2(0.0, 0.014), Vector2(0.044, 0.009), Vector2(0.06, 0.0), Vector2(0.056, -0.008)], [p.edge, p.metal, p.edge, p.metal], 10)


static func _head(b: Dictionary, p: Dictionary) -> void:
	var hair: Color = p.hair
	# The monocle and its chain.
	C.hoop(b, Vector3(0.054, 0.084, 0.142), Basis(Vector3.UP, 0.2), 0.046, 0.0065, p.metal, 0.0, 360.0, 16)
	C.gem(b, Vector3(0.099, 0.074, 0.134), Basis(Vector3.UP, 0.4), Vector3(0.014, 0.014, 0.01), p.edge, null, "oval", 6)
	R.tube(b, Tailor.curve([Vector3(0.1, 0.068, 0.134), Vector3(0.118, 0.01, 0.118), Vector3(0.112, -0.05, 0.108)], 3), [0.0035, 0.0035, 0.0035, 0.0035, 0.0035, 0.0035, 0.0035], [p.metal, p.metal], 3)
	# A moustache as trim as the silver, and a small beard.
	for s: float in [-1.0, 1.0]:
		R.tube(b, Tailor.curve([Vector3(s * 0.002, 0.03, 0.128), Vector3(s * 0.03, 0.024, 0.127), Vector3(s * 0.06, 0.018, 0.115), Vector3(s * 0.08, 0.034, 0.106)], 2), [0.007, 0.0105, 0.011, 0.0095, 0.007, 0.004, 0.001], [hair, hair.lightened(0.1)], 5)
	P.tress(b, Vector3(0, -0.006, 0.116), Vector3(0, -1, 0.12), Vector3(0, 0.1, 1), 0.056, 0.036, hair, hair.lightened(0.1), 0.0, 0.05, {"rows": 3})
	# Hair combed back from the brow, tied at the nape.
	for k in 5:
		var x := (k - 2.0) * 0.056
		P.lock(b, Tailor.curve([Vector3(x * 0.8, 0.215, 0.134 - absf(x) * 0.2), Vector3(x * 1.15, 0.31, 0.09 - absf(x) * 0.2), Vector3(x * 1.2, 0.352 - absf(x) * 0.35, -0.03), Vector3(x * 0.9, 0.28 - absf(x) * 0.2, -0.17)], 2), 0.082, Vector3(x * 2.0, 1, 0.3), hair.darkened(0.06 if k % 2 == 0 else 0.0), hair, {"start": 0.5, "belly": 0.4, "crease": 0.2})
	B.bow(b, Vector3(0, 0.07, -0.205), Basis(Vector3.UP, PI), 0.05, [F.satin(p.wine), F.satin(p.wine)], F.satin((p.wine as Color).darkened(0.3)), p.metal)


static func _candles(b: Dictionary, p: Dictionary) -> void:
	G.glove(b, IDLE, -1.0, F.satin(p.white), F.satin(p.white), p.metal, 0.05, 0.044)
	var w := G.hand(IDLE, -1.0)
	var at := G.grip(-1.0)
	var silver: Color = p.metal
	var up := w.y
	C.turn(b, at, w, [Vector2(0.0, 0.16), Vector2(0.02, 0.15), Vector2(0.026, 0.13), Vector2(0.014, 0.11), Vector2(0.022, 0.08), Vector2(0.014, 0.05), Vector2(0.014, -0.05), Vector2(0.026, -0.064), Vector2(0.052, -0.08), Vector2(0.056, -0.09), Vector2(0.0, -0.092)], [silver.lightened(0.2), silver.lightened(0.1), silver, silver.darkened(0.15), silver.lightened(0.1), silver, silver, silver.lightened(0.1), silver, silver.darkened(0.15), silver.darkened(0.2)], 9)
	var out := w * Basis(Vector3.UP, 0.25)
	for k: float in [-1.0, 0.0, 1.0]:
		var foot := at + out * Vector3(k * 0.1, 0.16 + 0.04 * (1.0 - absf(k)), 0)
		if k != 0.0:
			R.tube(b, Tailor.curve([at + out * Vector3(k * 0.01, 0.12, 0), at + out * Vector3(k * 0.05, 0.095, 0), at + out * Vector3(k * 0.094, 0.115, 0), foot], 2), [0.009, 0.009, 0.0085, 0.008, 0.008, 0.008, 0.008], [silver, silver.lightened(0.1)], 5)
		else:
			R.tube(b, [at + up * 0.15, foot], [0.012, 0.01], [silver, silver], 5)
		C.turn(b, foot, w, [Vector2(0.018, 0.02), Vector2(0.036, 0.014), Vector2(0.034, 0.006), Vector2(0.01, -0.004)], [silver.lightened(0.2), silver.lightened(0.1), silver, silver.darkened(0.1)], 8)
		var tall := 0.08 + 0.02 * (1.0 - absf(k)) + 0.012 * k
		C.turn(b, foot, w, [Vector2(0.0, 0.016 + tall), Vector2(0.015, 0.018 + tall), Vector2(0.0155, 0.012)], [p.light, p.wax, (p.wax as Color).darkened(0.08)], 7)
		G.flame(b, foot + up * (0.018 + tall), 0.056)


static func _tray(b: Dictionary, p: Dictionary) -> void:
	G.glove(b, IDLE, 1.0, F.satin(p.white), F.satin(p.white), p.metal, 0.05, 0.044)
	var w := G.hand(IDLE, 1.0)
	var at := G.grip(1.0) + w * Vector3(0.036, 0.05, 0.05)
	var silver: Color = p.metal
	C.turn(b, at, w, [Vector2(0.0, 0.004), Vector2(0.106, 0.004), Vector2(0.122, 0.016), Vector2(0.128, 0.014), Vector2(0.11, -0.006), Vector2(0.0, -0.008)], [silver.darkened(0.12), silver, silver.lightened(0.25), silver.lightened(0.1), silver.darkened(0.15), silver.darkened(0.25)], 16)
	C.turn(b, at, w, [Vector2(0.0, 0.104), Vector2(0.034, 0.099), Vector2(0.066, 0.078), Vector2(0.084, 0.044), Vector2(0.088, 0.016), Vector2(0.094, 0.006)], [silver.lightened(0.3), silver.lightened(0.22), silver.lightened(0.05), silver, silver.darkened(0.12), silver.lightened(0.2)], 14)
	R.ball(b, at + w.y * 0.118, 0.016, [p.edge, silver], 7, 4)
