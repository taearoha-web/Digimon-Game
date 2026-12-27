extends RefCounted
## ผู้บัญชาการสงครามกิลด์: the commander of the guild wars. Polished steel on royal blue, a
## tall plume on an open helm, shoulders in white fur and a cape that has crossed every field
## of the land; a scar on his cheek he does not talk about, and the war banner, which has not
## yet been taken.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("5a4038"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("4a5878"), "sheen": 0.25, "glow": Color.BLACK}
const SIZE := 1.1
const IDLE := "Chibi_Idle"
const PALETTE := {"metal": Color("c3cfdf"), "edge": Color("ffd873"), "cloth": Color("1f4fc4"), "gem": Color("58c8ff"), "dark": Color("16296e"), "light": Color("e8f2ff"),
	"gold": Color("f0b742"), "fur": Color("f6f1e8"), "furlow": Color("c9bba8"), "wood": Color("6e4526"), "scar": Color("c9736a"), "brow": Color("4a332c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r", "boots"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _plate(b, p)
		"belt": _tassets(b, p)
		"pauldron": _shoulder(b, p, side)
		"helm": _helm(b, p)
		"back": _cape(b, p)
		"held_r": _banner(b, p)
		"boots": _greave(b, p, side)


## A lion's face of gold, small enough for a breastplate and plain enough for a banner.
static func _lion(b: Dictionary, p: Dictionary, at: Vector3, turn: Basis, s: float) -> void:
	C.plaque(b, at, turn, C.star_line(s, 11, 0.74), F.metal(p.gold), null, s * 0.1)
	C.plaque(b, at + turn * Vector3(0, -0.06 * s, s * 0.16), turn, C.shield_line(s * 1.02, s * 1.16), p.edge, null, s * 0.12)
	for k: float in [-1.0, 1.0]:
		C.plaque(b, at + turn * Vector3(k * 0.2 * s, 0.1 * s, s * 0.36), turn * Basis(Vector3.BACK, k * 0.5), C.round_line(s * 0.14, s * 0.07, 6), p.dark, null, s * 0.02)
	C.plaque(b, at + turn * Vector3(0, -0.2 * s, s * 0.38), turn * Basis(Vector3.BACK, PI), C.star_line(s * 0.14, 3, 0.6), p.dark, null, s * 0.03)


static func _plate(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.112, 0.074, 0.072, -0.004), Vector4(0.08, 0.116, 0.1, -0.002), Vector4(0.01, 0.137, 0.126, 0.002), Vector4(-0.06, 0.13, 0.118, 0.0), Vector4(-0.12, 0.118, 0.1, -0.002)], [steel.lightened(0.14), steel.lightened(0.06), steel, steel.darkened(0.12)], {"n": 22, "steps": 5})
	# A raised keel, gilt along the neck and the arms' openings.
	C.robe(b, Vector3(0, 0, -0.002), I, [Vector4(0.11, 0.08, 0.077, 0), Vector4(0.14, 0.088, 0.086, 0), Vector4(0.158, 0.096, 0.096, 0)], [steel, steel.lightened(0.1)], {"n": 18, "steps": 2, "trim": F.metal(p.gold), "band": 0.01, "lining": p.dark})
	C.petal(b, Vector3(0, -0.132, 0.107), I, 0.21, 0.15, "shield", [blue.darkened(0.08), blue], F.metal(p.gold), {"rows": 5, "edge": 0.009, "bulge": 0.12, "lean": 0.02, "curl": -0.03})
	_lion(b, p, Vector3(0, -0.018, 0.138), Basis(Vector3.RIGHT, 0.04), 0.05)
	for k in 2:
		C.robe(b, Vector3.ZERO, I, [Vector4(-0.1 - 0.024 * k, 0.127 + 0.005 * k, 0.11 + 0.006 * k, 0), Vector4(-0.132 - 0.024 * k, 0.133 + 0.006 * k, 0.117 + 0.007 * k, 0)], [steel.lightened(0.08), steel.darkened(0.1)], {"n": 20, "steps": 1, "trim": F.metal(p.gold), "band": 0.005})


static func _tassets(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.124, 0.104, 0), Vector4(0.02, 0.152, 0.132, 0), Vector4(-0.11, 0.176, 0.164, 0)], [blue, blue, F.satin(p.dark)], {"n": 32, "steps": 3, "folds": 9.0, "deep": 0.06, "trim": F.metal(p.gold), "band": 0.009, "lining": p.dark})
	for deg: float in [38.0, 92.0, 146.0, 214.0, 268.0, 322.0]:
		var a := deg_to_rad(deg)
		var out := Basis(Vector3.UP, a)
		C.petal(b, Vector3(sin(a) * 0.133, 0.105, cos(a) * 0.116), C.down(out * Basis(Vector3.RIGHT, -0.24)), 0.13, 0.112, "shield", [steel.lightened(0.12), steel, steel.darkened(0.08)], F.metal(p.gold), {"rows": 4, "edge": 0.008, "bulge": 0.16})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.122, 0.134, 0.117, 0), Vector4(0.088, 0.138, 0.121, 0)], [p.dark, p.dark], {"n": 20, "steps": 1, "trim": F.metal(p.gold), "band": 0.007})
	C.circlet(b, Vector3(0, 0.122, 0), I, Vector2(0.135, 0.118), 0.007, F.metal(p.gold), null, 20)
	# The tabard's end, and the buckle over it.
	C.strip(b, C.lay([Vector4(0.1, 0.13, 0.124, 0), Vector4(-0.02, 0.15, 0.146, 0), Vector4(-0.2, 0.18, 0.19, 0)], 0.0, 0.092, 0.26, 0.006, 4), Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.082, 0.1, u), [blue, F.satin(p.dark)], {"trim": F.metal(p.gold), "edge": 0.009, "bulge": 0.08, "end": "point", "tip": 0.03})
	C.plaque(b, Vector3(0, 0.104, 0.126), I, C.round_line(0.036, 0.036, 10), F.metal(p.gold), null, 0.01)
	C.gem(b, Vector3(0, 0.104, 0.142), I, Vector3(0.034, 0.034, 0.018), p.gem, p.edge, "oval", 8)
	C.plaque(b, Vector3(0, -0.05, 0.166), Basis(Vector3.RIGHT, -0.2), C.cross_line(0.034), F.metal(p.gold), null, 0.007)


## Three lames of steel over a sleeve of mail.
static func _shoulder(b: Dictionary, p: Dictionary, side: float) -> void:
	var steel: Color = p.metal
	var way := Basis(Vector3.BACK, side * G.ARM)
	G.sleeve(b, side, [Vector4(-0.06, 0.066, 0.07, 0), Vector4(-0.17, 0.062, 0.065, 0)], [(steel as Color).darkened(0.45), (steel as Color).darkened(0.4)], {"steps": 2})
	for k in 2:
		G.sleeve(b, side, [Vector4(-0.036 - 0.036 * k, 0.082 - 0.005 * k, 0.092 - 0.006 * k, 0), Vector4(-0.078 - 0.036 * k, 0.09 - 0.006 * k, 0.1 - 0.007 * k, 0)], [steel.lightened(0.05), steel.darkened(0.08)], {"steps": 1, "n": 12, "trim": F.metal(p.gold), "band": 0.006, "lining": p.dark})
	var tilt := Basis(Vector3.BACK, side * 0.3)
	C.turn(b, Vector3(side * 0.006, -0.012, 0), tilt, [Vector2(0.0, 0.098), Vector2(0.046, 0.09), Vector2(0.084, 0.058), Vector2(0.102, 0.012), Vector2(0.105, -0.016)], [steel.lightened(0.22), steel.lightened(0.14), steel, steel.darkened(0.06), steel.darkened(0.1)], 14)
	C.circlet(b, Vector3(side * 0.006, -0.012, 0) + tilt * Vector3(0, -0.016, 0), tilt, Vector2(0.106, 0.106), 0.0085, F.metal(p.gold), null, 14)
	C.plaque(b, way * Vector3(side * 0.082, 0.0, 0.0) + Vector3(side * 0.018, 0.012, 0), Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.4), C.star_line(0.036, 4, 0.45), F.metal(p.gold), null, 0.01)


static func _helm(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var gold := F.metal(p.gold)
	var at := Vector3(0, 0.206, -0.022)
	var lean := Basis(Vector3.RIGHT, -0.16)
	# The skull, a brow band, a neck guard that leaves the face free.
	C.turn(b, at, lean, [Vector2(0.0, 0.196), Vector2(0.07, 0.184), Vector2(0.14, 0.13), Vector2(0.18, 0.05), Vector2(0.186, -0.012)], [steel.lightened(0.26), steel.lightened(0.18), steel.lightened(0.06), steel, steel.darkened(0.08)], 18)
	R.band(b, at, lean, Vector2(0.187, 0.187), [[0.03, 0.0], [0.008, 0.009], [-0.016, 0.006]], [gold, (gold as Color).lightened(0.12), gold], 22)
	C.robe(b, at, lean, [Vector4(-0.01, 0.188, 0.188, 0), Vector4(-0.11, 0.186, 0.186, 0), Vector4(-0.2, 0.182, 0.196, -0.006), Vector4(-0.235, 0.194, 0.216, -0.014)], [steel, steel.darkened(0.06), steel.darkened(0.02), steel.darkened(0.14)], {"from": 84.0, "to": 276.0, "n": 14, "steps": 4, "trim": gold, "band": 0.009, "side": 0.01, "lining": p.dark})
	for s: float in [-1.0, 1.0]:
		C.petal(b, at + lean * Vector3(s * 0.184, -0.004, 0.034), C.down(lean * Basis(Vector3.UP, s * 1.12) * Basis(Vector3.RIGHT, 0.1)), 0.2, 0.082, "tongue", [steel.lightened(0.06), steel, steel.darkened(0.08)], gold, {"rows": 5, "edge": 0.008, "bulge": 0.12, "curl": -0.03})
		C.gem(b, at + lean * Vector3(s * 0.188, 0.012, 0.062), Basis(Vector3.UP, s * 1.2), Vector3(0.036, 0.036, 0.018), p.gem, gold, "oval", 8)
	# The brow's crest, and the comb the plume stands in.
	C.petal(b, at + lean * Vector3(0, -0.022, 0.194), lean * Basis(Vector3.RIGHT, -0.28), 0.12, 0.086, "leaf", [gold, p.edge], p.edge, {"rows": 4, "edge": 0.006, "bulge": 0.2})
	C.gem(b, at + lean * Vector3(0, 0.026, 0.202), lean * Basis(Vector3.RIGHT, -0.3), Vector3(0.032, 0.046, 0.02), p.gem, p.edge, "drop", 8)
	var comb := []
	for k in 6:
		var a := deg_to_rad(lerpf(38.0, -56.0, k / 5.0))
		comb.append(at + lean * Vector3(0, cos(a) * 0.196, sin(a) * 0.19))
	R.tube(b, comb, [0.01, 0.018, 0.02, 0.02, 0.018, 0.01], [gold, gold], 5)
	# The plume itself: a tall crest of blue falling to white at the nape.
	var blue: Color = p.cloth
	for k in 11:
		var u := k / 10.0
		var a := deg_to_rad(lerpf(34.0, -72.0, u))
		var root := at + lean * Vector3(0, cos(a) * 0.196, sin(a) * 0.19)
		var dir := (lean * Vector3(0, cos(a * 0.8), sin(a * 0.8) - 0.22 - 0.5 * u)).normalized()
		var tone := blue.lightened(0.06 if k % 2 == 0 else 0.16)
		for s: float in [-1.0, 1.0]:
			P.tress(b, root + Vector3(s * 0.008, 0, 0), dir, Vector3(s, 0.0, 0.12).normalized(), 0.23 + 0.05 * sin(u * PI) + 0.08 * u, 0.085, tone, tone.lerp(p.light, 0.3), 0.2 * s, 0.05, {"rows": 3, "crease": 0.24})
	# Stern brows; the scar.
	for s: float in [-1.0, 1.0]:
		P.tress(b, Vector3(s * 0.02, 0.118, 0.132), Vector3(s, 0.34, -0.12).normalized(), Vector3(s * 0.2, 0.05, 1).normalized(), 0.066, 0.02, p.brow, p.brow, -s * 0.12, 0.0, {"rows": 3})
	C.strip(b, [Vector3(0.05, 0.058, 0.129), Vector3(0.066, 0.036, 0.122), Vector3(0.078, 0.012, 0.11)], Vector3(0.45, 0, 1), 0.007, [p.scar, p.scar], {"bulge": 0.3, "end": "point", "tip": 0.006})


## White fur round the shoulders, and the cape.
static func _cape(b: Dictionary, p: Dictionary) -> void:
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.1, 0.092, -0.012), Vector4(0.02, 0.17, 0.142, -0.02), Vector4(-0.2, 0.236, 0.196, -0.036), Vector4(-0.46, 0.312, 0.262, -0.06)], [blue, blue, F.satin((p.cloth as Color).lerp(p.dark, 0.6))], {"from": 98.0, "to": 262.0, "n": 26, "steps": 6, "folds": 6.0, "deep": 0.07, "trim": F.metal(p.gold), "band": 0.012, "side": 0.012, "line": [p.fur, 0.034], "lining": F.satin(p.dark), "inset": 0.0})
	_lion(b, p, Vector3(0, -0.14, -0.232), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12), 0.082)
	# The collar of fur, two rows deep.
	R.fur(b, Vector3(0, 0.13, -0.006), Vector2(0.088, 0.084), 17, 30.0, 330.0, 62.0, 0.12, 0.066, p.furlow, p.fur)
	R.fur(b, Vector3(0, 0.146, -0.004), Vector2(0.08, 0.076), 13, 34.0, 326.0, 74.0, 0.088, 0.06, p.furlow, p.fur, 0.0, 2.0)
	for s: float in [-1.0, 1.0]:
		C.brooch(b, Vector3(s * 0.062, 0.108, 0.098), Basis(Vector3.UP, s * 0.45) * Basis(Vector3.RIGHT, -0.25), 0.03, F.metal(p.gold), p.gem, 7)
	R.tube(b, [Vector3(-0.056, 0.1, 0.1), Vector3(0, 0.076, 0.118), Vector3(0.056, 0.1, 0.1)], [0.006, 0.006, 0.006], [p.edge, p.edge], 5)


## The war banner, its foot on the ground beside his boot.
static func _banner(b: Dictionary, p: Dictionary) -> void:
	var at := G.grip(-1.0) + Vector3(-0.004, 0, 0.0)
	var gold := F.metal(p.gold)
	var blue := F.satin(p.cloth)
	R.lathe(b, at, I, [[0.83, 0.012, p.wood], [0.08, 0.0145, p.wood], [0.08, 0.018, p.dark], [-0.09, 0.018, p.dark], [-0.09, 0.0145, p.wood], [-0.33, 0.0145, p.wood], [-0.33, 0.02, gold], [-0.365, 0.0, gold]], 7)
	# A spear's leaf over a ball.
	R.ball(b, at + Vector3(0, 0.84, 0), 0.026, [p.edge, gold], 8, 4)
	C.turn(b, at + Vector3(0, 0.86, 0), Basis(Vector3.UP, 0.0) * Basis.from_scale(Vector3(1, 1, 0.42)), [Vector2(0.0, 0.16), Vector2(0.024, 0.09), Vector2(0.036, 0.045), Vector2(0.012, 0.0)], [(p.metal as Color).lightened(0.3), (p.metal as Color).lightened(0.1), p.metal, gold], 6)
	var bar := at + Vector3(-0.15, 0.77, 0.018)
	R.tube(b, [bar - Vector3(0.18, 0, 0), bar + Vector3(0.18, 0, 0)], [0.011, 0.011], [gold, gold], 6)
	for s: float in [-1.0, 1.0]:
		R.ball(b, bar + Vector3(s * 0.186, 0, 0), 0.019, [p.edge, gold], 7, 4)
	for f: float in [0.0, PI]:
		var turn := Basis(Vector3.UP, f)
		var z := turn.z * 0.004
		C.strip(b, [bar + z + Vector3(0, -0.004, 0), bar + z * 2.0 + Vector3(0, -0.12, 0.014), bar + z + Vector3(0, -0.25, -0.006), bar + z * 2.0 + Vector3(0, -0.38, 0.016), bar + z + Vector3(0, -0.46, 0.01)], turn.z, 0.3, [blue.lightened(0.04), blue, F.satin((p.cloth as Color).lerp(p.dark, 0.5))], {"trim": gold, "edge": 0.014, "bulge": 0.03, "end": "swallow", "tip": 0.1, "cols": 4})
		_lion(b, p, bar + turn.z * 0.02 + Vector3(0, -0.2, 0.004), turn, 0.088)
	for s: float in [-1.0, 1.0]:
		R.tassel(b, bar + Vector3(s * 0.186, -0.014, 0), 0.1, p.fur, gold)


static func _greave(b: Dictionary, p: Dictionary, side: float) -> void:
	var steel: Color = p.metal
	var gold := F.metal(p.gold)
	C.robe(b, Vector3(0, 0, 0.0), I, [Vector4(0.012, 0.062, 0.066, 0.004), Vector4(-0.05, 0.066, 0.07, 0.0), Vector4(-0.106, 0.062, 0.066, -0.002)], [steel.lightened(0.1), steel, steel.darkened(0.12)], {"n": 12, "steps": 2, "trim": gold, "band": 0.007, "lining": p.dark})
	C.petal(b, Vector3(side * 0.004, -0.036, 0.066), Basis(Vector3.UP, side * 0.12) * Basis(Vector3.RIGHT, 0.06), 0.1, 0.092, "shield", [steel, steel.lightened(0.16)], gold, {"rows": 4, "edge": 0.007, "bulge": 0.28})
