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
const CLOTH := {"cloth": Color("8b98b4"), "sheen": 0.45, "glow": Color.BLACK}
const SIZE := 1.1
const IDLE := "Chibi_Idle"
const PALETTE := {"metal": Color("c3cfdf"), "edge": Color("ffd873"), "cloth": Color("1f4fc4"), "gem": Color("58c8ff"), "dark": Color("16296e"), "light": Color("e8f2ff"),
	"gold": Color("f0b742"), "fur": Color("f6f1e8"), "furlow": Color("c9bba8"), "wood": Color("6e4526"), "scar": Color("c9736a"), "brow": Color("4a332c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r", "held_l"]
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
		"held_l": _gauntlet(b, p, 1.0)


## A lion's face of gold, small enough for a breastplate and plain enough for a banner.
static func _lion(b: Dictionary, p: Dictionary, at: Vector3, turn: Basis, s: float) -> void:
	C.plaque(b, at, turn, C.star_line(s, 10, 0.72), F.metal(p.gold), null, s * 0.1)
	C.plaque(b, at + turn * Vector3(0, -0.06 * s, s * 0.16), turn, [Vector2(-0.3, 0.52) * s, Vector2(0.3, 0.52) * s, Vector2(0.52, 0.2) * s, Vector2(0.3, -0.36) * s, Vector2(0.0, -0.6) * s, Vector2(-0.3, -0.36) * s, Vector2(-0.52, 0.2) * s], p.edge, null, s * 0.12)
	for k: float in [-1.0, 1.0]:
		C.plaque(b, at + turn * Vector3(k * 0.22 * s, 0.08 * s, s * 0.35), turn, [Vector2(0.0, 0.09) * s, Vector2(0.09, 0.0) * s, Vector2(0.0, -0.07) * s, Vector2(-0.09, 0.0) * s], p.dark, null, s * 0.02)
	C.plaque(b, at + turn * Vector3(0, -0.2 * s, s * 0.38), turn, [Vector2(-0.13, 0.07) * s, Vector2(0.13, 0.07) * s, Vector2(0.0, -0.12) * s], p.dark, null, s * 0.03)


static func _plate(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.112, 0.074, 0.072, -0.004), Vector4(0.08, 0.116, 0.1, -0.002), Vector4(0.01, 0.137, 0.126, 0.002), Vector4(-0.06, 0.13, 0.118, 0.0), Vector4(-0.12, 0.118, 0.1, -0.002)], [steel.lightened(0.14), steel.lightened(0.06), steel, steel.darkened(0.12)], {"n": 18, "steps": 4})
	# A raised keel, gilt along the neck and the arms' openings.
	C.robe(b, Vector3(0, 0, -0.002), I, [Vector4(0.11, 0.08, 0.077, 0), Vector4(0.14, 0.088, 0.086, 0), Vector4(0.158, 0.096, 0.096, 0)], [steel, steel.lightened(0.1)], {"n": 18, "steps": 2, "trim": F.metal(p.gold), "band": 0.01, "lining": p.dark})
	C.strip(b, [Vector3(0, 0.082, 0.102), Vector3(0, 0.03, 0.126), Vector3(0, -0.04, 0.129), Vector3(0, -0.13, 0.112)], [Vector3(0, 0.5, 1), Vector3(0, 0, 1)], func(u: float) -> float: return lerpf(0.13, 0.1, u), [blue, blue.darkened(0.06)], {"trim": F.metal(p.gold), "edge": 0.009, "bulge": 0.12, "cols": 4})
	_lion(b, p, Vector3(0, -0.016, 0.14), Basis(Vector3.RIGHT, 0.04), 0.05)
	for k in 2:
		C.robe(b, Vector3.ZERO, I, [Vector4(-0.1 - 0.024 * k, 0.127 + 0.005 * k, 0.11 + 0.006 * k, 0), Vector4(-0.132 - 0.024 * k, 0.133 + 0.006 * k, 0.117 + 0.007 * k, 0)], [steel.lightened(0.08), steel.darkened(0.1)], {"n": 20, "steps": 1, "trim": F.metal(p.gold), "band": 0.005})


static func _tassets(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.124, 0.104, 0), Vector4(0.02, 0.152, 0.132, 0), Vector4(-0.145, 0.182, 0.172, 0)], [blue, blue, F.satin(p.dark)], {"n": 27, "steps": 2, "folds": 9.0, "deep": 0.06, "trim": F.metal(p.gold), "band": 0.009, "lining": p.dark})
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
	C.robe(b, at, lean, [Vector4(-0.01, 0.188, 0.188, 0), Vector4(-0.1, 0.184, 0.186, 0), Vector4(-0.15, 0.192, 0.206, -0.01)], [steel, steel.darkened(0.04), steel.darkened(0.14)], {"from": 84.0, "to": 276.0, "n": 14, "steps": 4, "trim": gold, "band": 0.009, "side": 0.01, "lining": p.dark, "inset": 0.014})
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
	# The plume: horsehair as blue as his cape, up out of its socket and down to the nape.
	var blue: Color = p.cloth
	var sock := at + lean * Vector3(0, 0.196, -0.02)
	C.turn(b, sock, lean, [Vector2(0.018, 0.07), Vector2(0.03, 0.05), Vector2(0.022, 0.03), Vector2(0.034, 0.0)], [p.edge, gold, gold, gold], 8)
	var fall := [sock + lean * Vector3(0, 0.05, 0), sock + lean * Vector3(0, 0.14, -0.01), sock + lean * Vector3(0, 0.2, -0.07), sock + lean * Vector3(0, 0.18, -0.15), sock + lean * Vector3(0, 0.06, -0.205), sock + lean * Vector3(0, -0.1, -0.212), sock + lean * Vector3(0, -0.24, -0.2)]
	R.tube(b, fall, [Vector2(0.024, 0.024), Vector2(0.058, 0.05), Vector2(0.078, 0.058), Vector2(0.082, 0.058), Vector2(0.074, 0.052), Vector2(0.056, 0.042), Vector2(0.012, 0.012)], [blue.lightened(0.05), blue.lightened(0.12), blue, blue.darkened(0.1)], 7, false, Vector3.RIGHT)
	for k in 9:
		var x := (k % 3 - 1.0)
		var i := 1 + k / 3 * 1
		var from: Vector3 = fall[i]
		var line := [from + Vector3(x * 0.044, 0.03, 0.02)]
		for j in range(i + 1, mini(i + 4, 7)):
			var way: Vector3 = ((fall[j] as Vector3) - from).normalized()
			line.append((fall[j] as Vector3) + Vector3(x * (0.05 + 0.02 * (j - i)), 0, 0) + way.cross(Vector3.RIGHT) * -0.06)
		var tone := blue.lightened(0.1 + 0.1 * (k % 2))
		P.lock(b, line, 0.084, Vector3(x * 0.8, 0.8, -0.3), tone, tone.lerp(p.light, 0.35), {"start": 0.4, "belly": 0.5, "crease": 0.24})
	# Stern brows; the scar.
	for s: float in [-1.0, 1.0]:
		P.tress(b, Vector3(s * 0.02, 0.112, 0.133), Vector3(s, 0.26, -0.12).normalized(), Vector3(s * 0.2, 0.05, 1).normalized(), 0.066, 0.02, p.brow, p.brow, -s * 0.12, 0.0, {"rows": 3})
	C.strip(b, [Vector3(0.05, 0.058, 0.129), Vector3(0.066, 0.036, 0.122), Vector3(0.078, 0.012, 0.11)], Vector3(0.45, 0, 1), 0.007, [p.scar, p.scar], {"bulge": 0.3, "end": "point", "tip": 0.006})


## White fur round the shoulders, and the cape.
static func _cape(b: Dictionary, p: Dictionary) -> void:
	var blue := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.1, 0.092, -0.012), Vector4(0.02, 0.17, 0.142, -0.02), Vector4(-0.2, 0.236, 0.196, -0.036), Vector4(-0.46, 0.312, 0.262, -0.06)], [blue, blue, F.satin((p.cloth as Color).lerp(p.dark, 0.6))], {"from": 98.0, "to": 262.0, "n": 24, "steps": 4, "folds": 6.0, "deep": 0.07, "trim": F.metal(p.gold), "band": 0.012, "side": 0.012, "line": [p.fur, 0.034], "lining": F.satin(p.dark), "inset": 0.0})
	_lion(b, p, Vector3(0, -0.14, -0.232), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12), 0.082)
	# The collar of fur: a thick roll, its locks lying over the steel.
	var ring := func(deg: float, r: float, y: float) -> Vector3:
		var a := deg_to_rad(deg)
		return Vector3(sin(a) * (0.142 + r), y - 0.03 * maxf(cos(a), 0.0), cos(a) * (0.116 + r) - 0.012)
	var roll := []
	for k in 13:
		roll.append(ring.call(lerpf(28.0, 332.0, k / 12.0), 0.0, 0.142))
	R.tube(b, roll, [Vector2(0.012, 0.012), Vector2(0.044, 0.034), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.052, 0.04), Vector2(0.044, 0.034), Vector2(0.012, 0.012)], [p.fur, p.fur], 6, false, Vector3.UP)
	for k in 17:
		var deg := lerpf(32.0, 328.0, k / 16.0)
		var a := deg_to_rad(deg)
		var out := Vector3(sin(a), 0.0, cos(a))
		P.tress(b, ring.call(deg, 0.018, 0.168), (out * 0.8 + Vector3(0.1 * sin(k * 2.4), -0.75, 0)).normalized(), (out * 0.7 + Vector3.UP * 0.7).normalized(), 0.098 + 0.014 * sin(k * 1.7), 0.074, p.fur, (p.furlow as Color).lerp(p.fur, 0.45), 0.14 * sin(k * 2.1), -0.1, {"rows": 2, "crease": 0.26, "start": 0.8})
	for s: float in [-1.0, 1.0]:
		C.brooch(b, Vector3(s * 0.058, 0.108, 0.108), Basis(Vector3.UP, s * 0.45) * Basis(Vector3.RIGHT, -0.25), 0.03, F.metal(p.gold), p.gem, 7)
	R.tube(b, [Vector3(-0.054, 0.1, 0.112), Vector3(0, 0.082, 0.122), Vector3(0.054, 0.1, 0.112)], [0.006, 0.006, 0.006], [p.edge, p.edge], 5)


## The war banner, its foot on the ground beside his boot.
static func _banner(b: Dictionary, p: Dictionary) -> void:
	_gauntlet(b, p, -1.0)
	var at := G.grip(-1.0) + Vector3(0.0, -0.006, 0.03)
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


## A steel glove, gilt at its cuff.
static func _gauntlet(b: Dictionary, p: Dictionary, side: float) -> void:
	var steel: Color = p.metal
	G.glove(b, IDLE, side, steel.darkened(0.12), steel, F.metal(p.gold), 0.082, 0.056, 1.16)
