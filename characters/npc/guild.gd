extends RefCounted
## นายทะเบียนกิลด์: the lady who enters guilds in the great book, and has never yet let a
## crooked one past her desk. A cream court jacket with a ruby capelet and pleated skirt, the
## guilds' own sash across it, a little tricorne tipped over brown hair; the guild book with
## its wax seal on her arm and the golden stamp ready in her other hand.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("d99a86"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("a8203a"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 0.97
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("f3bd48"), "edge": Color("ffe6a2"), "cloth": Color("c02440"), "gem": Color("ff4a5e"), "dark": Color("7c1230"), "light": Color("ffd9c8"),
	"cream": Color("fff3dd"), "sash": Color("2f7a5c"), "paper": Color("fff6df"), "wax": Color("d8202e"), "rose": Color("ee7a86")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := ""
## The middle of her chest lies a little behind the bone.
const CZ := -0.02


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _jacket(b, p)
		"belt": _skirt(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _tricorne(b, p)
		"held_r": _stamp(b, p)
		"held_l": _book(b, p)


static func _jacket(b: Dictionary, p: Dictionary) -> void:
	var cream := F.satin(p.cream)
	var ruby := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.076, 0.066, CZ), Vector4(0.05, 0.112, 0.088, CZ), Vector4(-0.05, 0.117, 0.094, CZ), Vector4(-0.14, 0.113, 0.092, CZ)], [cream, cream], {"n": 20, "steps": 3})
	# Two rows of buttons on a ruby plastron.
	C.strip(b, [Vector3(0, 0.082, 0.05), Vector3(0, 0.03, 0.074), Vector3(0, -0.05, 0.079), Vector3(0, -0.14, 0.076)], Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.1, 0.062, u), [ruby, ruby], {"trim": p.metal, "edge": 0.006, "bulge": 0.1})
	for s: float in [-1.0, 1.0]:
		G.buttons(b, [Vector3(s * 0.03, -0.04, 0.083), Vector3(s * 0.026, -0.076, 0.083), Vector3(s * 0.022, -0.112, 0.082)], 0.0085, p.metal, 5)
	# The capelet, open before, and a high collar with a lace bow.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.104, 0.082, 0.074, CZ), Vector4(0.074, 0.122, 0.104, CZ), Vector4(0.0, 0.158, 0.134, CZ - 0.004), Vector4(-0.068, 0.174, 0.15, CZ - 0.01)], [ruby.lightened(0.05), ruby, ruby.darkened(0.08)], {"from": 40.0, "to": 320.0, "n": 24, "steps": 4, "trim": p.metal, "band": 0.009, "line": [F.satin(p.cream), 0.018], "lining": F.satin(p.dark), "cut": "back", "drop": 0.03})
	C.robe(b, Vector3(0, 0, CZ), I, [Vector4(0.092, 0.08, 0.072, 0), Vector4(0.128, 0.078, 0.072, 0), Vector4(0.146, 0.086, 0.082, 0)], [ruby, ruby], {"from": 26.0, "to": 334.0, "n": 16, "steps": 2, "trim": p.metal, "band": 0.007, "lining": cream})
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.006, 0.09, 0.066), Basis(Vector3.UP, s * 0.2) * Basis(Vector3.BACK, -s * 1.75), 0.068, 0.05, "round", [cream.darkened(0.06), cream], F.satin(p.rose), {"rows": 3, "edge": 0.004, "bulge": 0.35})
		C.petal(b, Vector3(s * 0.008, 0.084, 0.066), C.down(Basis(Vector3.BACK, -s * 0.3) * Basis(Vector3.RIGHT, -0.2)), 0.066, 0.036, "tongue", [cream.darkened(0.04), cream], F.satin(p.rose), {"rows": 3, "edge": 0.004, "bulge": 0.2})
	C.gem(b, Vector3(0, 0.09, 0.078), Basis(Vector3.RIGHT, -0.15), Vector3(0.03, 0.034, 0.018), p.gem, p.metal, "oval", 8)
	# The guilds' sash, right shoulder to left hip, and the pin of a banner on it.
	var sash := F.satin(p.sash)
	C.strip(b, [Vector3(-0.09, 0.098, 0.022), Vector3(-0.086, 0.06, 0.066), Vector3(-0.03, 0.0, 0.086), Vector3(0.034, -0.06, 0.09), Vector3(0.09, -0.12, 0.07), Vector3(0.112, -0.14, 0.04)], [Vector3(-0.4, 0.8, 0.6), Vector3(-0.3, 0.3, 1), Vector3(0, 0, 1), Vector3(0.1, 0, 1), Vector3(0.6, 0, 0.9), Vector3(1, 0, 0.5)], 0.042, [sash, sash], {"trim": p.metal, "edge": 0.006, "bulge": 0.16})
	_pin(b, p, Vector3(0.082, 0.012, 0.108))


## A brooch like a guild's banner: a bar, a swallow-tailed field, a star.
static func _pin(b: Dictionary, p: Dictionary, at: Vector3) -> void:
	var turn := Basis(Vector3.UP, 0.62) * Basis(Vector3.RIGHT, -0.3)
	var line := [Vector2(-0.024, 0.026), Vector2(0.024, 0.026), Vector2(0.024, -0.034), Vector2(0.0, -0.018), Vector2(-0.024, -0.034)]
	C.plaque(b, at, turn, line, p.metal, p.sash, 0.008, 0.76)
	C.plaque(b, at + turn.z * 0.009, turn, C.star_line(0.014, 5, 0.48), p.edge, null, 0.004)
	R.tube(b, [at + turn * Vector3(-0.034, 0.028, 0.004), at + turn * Vector3(0.034, 0.028, 0.004)], [0.006, 0.006], [p.edge, p.edge], 5)


static func _skirt(b: Dictionary, p: Dictionary) -> void:
	var ruby := F.satin(p.cloth)
	var cream := F.satin(p.cream)
	# The pleats, a cream border and gold; jacket tails over them.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.138, 0.114, 0.094, -0.014), Vector4(0.06, 0.146, 0.13, -0.014), Vector4(-0.06, 0.184, 0.172, -0.012), Vector4(-0.17, 0.214, 0.206, -0.01)], [ruby.lightened(0.04), ruby, ruby.darkened(0.06)], {"n": 40, "steps": 4, "folds": 10.0, "deep": 0.07, "trim": p.metal, "band": 0.01, "line": [cream, 0.022], "inset": 0.012, "lining": F.satin(p.dark)})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.142, 0.122, 0.103, -0.014), Vector4(0.09, 0.152, 0.137, -0.014), Vector4(0.03, 0.18, 0.168, -0.014)], [cream, cream], {"from": 26.0, "to": 334.0, "n": 24, "steps": 3, "trim": p.metal, "band": 0.008, "lining": F.satin(p.rose), "cut": "back", "drop": 0.05})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.15, 0.124, 0.106, -0.014), Vector4(0.12, 0.137, 0.121, -0.014)], [F.satin(p.dark), F.satin(p.dark)], {"n": 20, "steps": 1, "trim": p.metal, "band": 0.006})
	C.circlet(b, Vector3(0, 0.15, -0.014), I, Vector2(0.125, 0.107), 0.006, p.metal, null, 20)
	C.plaque(b, Vector3(0, 0.135, 0.1), I, C.shield_line(0.056, 0.062), p.metal, p.cloth, 0.009, 0.74)
	C.plaque(b, Vector3(0, 0.137, 0.11), I, C.star_line(0.014, 5, 0.48), p.edge, null, 0.004)
	# The sash's knot on her left hip and its two ends.
	var sash := F.satin(p.sash)
	var hip := Vector3(0.12, 0.12, 0.052)
	for k in 2:
		C.strip(b, C.fall(hip, Basis(Vector3.UP, 1.0) * Basis(Vector3.BACK, -0.08 + 0.26 * k) * Basis(Vector3.RIGHT, -0.16), 0.19 - 0.04 * k, 0.03, 0.0, 4), Vector3(0.85, 0.1, 0.6), func(u: float) -> float: return lerpf(0.028, 0.052, u), [sash, sash], {"trim": p.metal, "edge": 0.006, "bulge": 0.14, "end": "swallow", "tip": 0.022})
	R.ball(b, hip + Vector3(0.004, 0, 0.004), 0.022, [sash.lightened(0.1), sash, sash], 7, 4)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var cream := F.satin(p.cream)
	G.sleeve(b, side, [Vector4(0.046, 0.024, 0.028, 0), Vector4(0.024, 0.058, 0.06, 0), Vector4(-0.04, 0.072, 0.074, 0), Vector4(-0.12, 0.066, 0.07, 0), Vector4(-0.16, 0.05, 0.052, 0)], [cream, cream], {"n": 14, "steps": 4, "folds": 7.0, "deep": 0.05})
	G.sleeve(b, side, [Vector4(-0.146, 0.054, 0.056, 0), Vector4(-0.19, 0.068, 0.072, 0)], [F.satin(p.cloth), F.satin(p.cloth)], {"steps": 1, "trim": p.metal, "band": 0.009, "lining": F.satin(p.dark), "cut": "back", "drop": 0.018})


## The tricorne: three corners, three flaps turned up, a feather curling over the back.
static func _tricorne(b: Dictionary, p: Dictionary) -> void:
	var ruby := F.satin(p.cloth)
	var lean := Basis(Vector3.BACK, 0.14) * Basis(Vector3.RIGHT, -0.12)
	var at := Vector3(-0.022, 0.285, -0.01)
	C.turn(b, at, lean, [Vector2(0.0, 0.098), Vector2(0.07, 0.092), Vector2(0.118, 0.066), Vector2(0.138, 0.0), Vector2(0.14, -0.03)], [ruby.lightened(0.06), ruby, ruby, ruby.darkened(0.1), ruby.darkened(0.2)], 14)
	# 1 at a corner, 0 in the middle of a flap.
	var corner := func(a: float) -> float: return pow(0.5 + 0.5 * cos(a * 3.0), 1.3)
	C.brim(b, at, lean, Vector2(0.138, 0.138), func(a: float) -> float: return lerpf(0.022, 0.118, corner.call(a)), func(a: float) -> float: return lerpf(0.094, 0.03, corner.call(a)), F.satin(p.dark), ruby, p.metal, 30, 0.013, 1.3)
	# The feather, and a cockade with a ruby.
	var foot := at + lean * Vector3(0.112, 0.045, 0.098)
	var out := lean * Basis(Vector3.UP, 0.86)
	var path := Tailor.curve([foot, foot + lean * Vector3(0.05, 0.1, -0.05), foot + lean * Vector3(0.07, 0.15, -0.16), foot + lean * Vector3(0.04, 0.12, -0.28), foot + lean * Vector3(-0.0, 0.04, -0.34)], 2)
	S.plume(b, path, 0.13, [F.satin(p.rose), p.cream, p.cream, p.cream], lean * Vector3(0.7, 0.5, 0.2), p.metal, 20.0)
	C.plaque(b, foot + out.z * 0.004, out, C.star_line(0.04, 8, 0.74), p.metal, p.sash, 0.009, 0.74)
	C.gem(b, foot + out.z * 0.014, out, Vector3(0.026, 0.026, 0.016), p.gem, p.edge, "oval", 8)


## The great stamp of the guild hall: a turned handle, a golden die.
static func _stamp(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, -1.0)
	G.glove(b, IDLE, -1.0, F.satin(p.cream), F.satin(p.cream), p.metal, 0.034, 0.045, 1.14)
	var at := G.grip(-1.0)
	var turn := w * Basis(Vector3.RIGHT, 0.2) * Basis(Vector3.BACK, -0.12)
	C.turn(b, at, turn, [Vector2(0.0, 0.156), Vector2(0.024, 0.148), Vector2(0.033, 0.124), Vector2(0.018, 0.1), Vector2(0.026, 0.09), Vector2(0.015, 0.078), Vector2(0.015, -0.056), Vector2(0.026, -0.064), Vector2(0.018, -0.074)], [F.satin(p.rose), F.satin(p.cloth), F.satin(p.cloth), p.metal, p.edge, F.satin(p.dark), F.satin(p.dark), p.edge, p.metal], 9)
	C.turn(b, at, turn, [Vector2(0.018, -0.07), Vector2(0.03, -0.084), Vector2(0.06, -0.09), Vector2(0.062, -0.106), Vector2(0.056, -0.107), Vector2(0.054, -0.12), Vector2(0.0, -0.12)], [p.metal, p.edge, p.edge, p.metal, p.wax, p.wax, p.wax], 12)


## The guild book held against her, its crest to the world, its seal on a ribbon.
static func _book(b: Dictionary, p: Dictionary) -> void:
	G.glove(b, IDLE, 1.0, F.satin(p.cream), F.satin(p.cream), p.metal, 0.034, 0.045, 1.14)
	var w := G.hand(IDLE, 1.0)
	var turn := w * Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, -0.14) * Basis(Vector3.BACK, -0.1)
	var at := G.grip(1.0) + turn * Vector3(0.012, 0.055, 0.058)
	var cover := F.satin(p.dark)
	var wide := 0.18
	var high := 0.236
	for f: float in [1.0, -1.0]:
		var face := turn * Basis(Vector3.UP, 0.0 if f > 0.0 else PI)
		C.tablet(b, at + turn.z * f * 0.021, face, wide, high, 0.016, [[0.0, 0.0, p.metal], [0.0, 0.007, p.metal], [0.009, 0.008, p.edge], [0.01, 0.007, F.satin(p.cloth)], [0.06, 0.008, F.satin(p.cloth)]])
		C.tablet(b, at + turn.z * f * 0.021, turn * Basis(Vector3.UP, PI if f > 0.0 else 0.0), wide, high, 0.016, [[0.0, 0.0, cover], [0.07, 0.0, cover]])
	G.hull(b, at, turn * Basis(Vector3.BACK, 0.0), [Vector4(high * 0.47, 0.0, 0.0, 0), Vector4(high * 0.47, wide * 0.46, 0.021, 0), Vector4(-high * 0.47, wide * 0.46, 0.021, 0), Vector4(-high * 0.47, 0.0, 0.0, 0)], [p.paper, p.paper, (p.paper as Color).darkened(0.08), p.paper], 0.1, 4)
	var front := at + turn.z * 0.03
	C.plaque(b, front + turn.y * 0.018, turn, C.shield_line(0.094, 0.112), p.metal, p.sash, 0.008, 0.8)
	C.plaque(b, front + turn.y * 0.022 + turn.z * 0.009, turn, C.star_line(0.03, 5, 0.48), p.edge, null, 0.006)
	# A strap closing it, and the wax on its ribbon.
	C.strip(b, [front + turn * Vector3(-0.088, -0.068, 0.0), front + turn * Vector3(0, -0.068, 0.004), front + turn * Vector3(0.088, -0.068, 0.0)], turn.z, 0.018, [p.metal, p.metal], {"bulge": 0.3})
	G.seal(b, front + turn * Vector3(0.03, -0.068, 0.006), turn, 0.03, F.satin(p.wax))
	for s: float in [-1.0, 1.0]:
		C.strip(b, [front + turn * Vector3(0.03, -0.08, 0.004), front + turn * Vector3(0.03 + s * 0.012, -0.14, 0.006), front + turn * Vector3(0.03 + s * 0.02, -0.18, 0.0)], turn.z, 0.018, [F.satin(p.wax), F.satin(p.wax)], {"end": "swallow", "tip": 0.01})
