extends RefCounted
## ผู้เฝ้าสุสานมังกร: the scout who knows every tunnel of the dragons' graveyard. Emerald
## leathers over a cream shirt, a miner's cap with a lamp, a pack with a coil of rope, a
## pickaxe and her map tube, and a torch that never goes out.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 1, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("a86e4c"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("e0a848"), "edge": Color("f4d58c"), "cloth": Color("12835c"), "gem": Color("ffd257"), "dark": Color("0b4f3b"), "light": Color("fff0b0"),
	"cream": Color("f4e6c8"), "hide": Color("7a4a28"), "steel": Color("b8bcc8"), "bone": Color("efe2c4"), "rope": Color("d9b77c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var green: Color = p.cloth
	var hide: Color = p.hide
	match part:
		"chest":
			G.bodice(b, [p.cream, p.cream, p.cream], {"steps": 2, "n": 14})
			# The leather jerkin, laced over the shirt, its collar turned up.
			C.robe(b, Vector3.ZERO, I, [Vector4(0.088, 0.09, 0.086, G.CZ), Vector4(0.05, 0.118, 0.11, G.CZ), Vector4(-0.02, 0.13, 0.126, G.CZ), Vector4(-0.13, 0.138, 0.138, G.CZ)], [green.lightened(0.06), green, p.dark], {"from": 17.0, "to": 343.0, "n": 20, "steps": 3, "trim": p.metal, "band": 0.008})
			G.Gown._collar(b, 0.09, 0.016, 30.0, [green, green.lightened(0.08)], p.metal, p.dark, {"n": 14, "steps": 2})
			for k in 3:
				var y := 0.018 - 0.048 * k
				C.strip(b, [Vector3(-0.05, y, 0.112 + 0.004 * k), Vector3(0, y - 0.012, 0.13 + 0.004 * k), Vector3(0.05, y, 0.112 + 0.004 * k)], Vector3(0, 0, 1), 0.012, [hide, hide], {"cols": 1})
				C.ball(b, Vector3(-0.048, y, 0.12 + 0.004 * k), 0.009, p.metal, 5)
				C.ball(b, Vector3(0.048, y, 0.12 + 0.004 * k), 0.009, p.metal, 5)
			# A dragon's tooth on a cord.
			Drake.horn(b, [Vector3(0, 0.046, 0.118), Vector3(0.004, 0.02, 0.134), Vector3(-0.006, -0.008, 0.136)], 0.012, p.bone, 0, 2, 5)
		"belt":
			_belt(b, p, green, hide)
		"pauldron":
			G.shoulder(b, side, Vector3(0.1, 0.092, 0.096), [green.lightened(0.1), green, p.dark], p.metal, {"up": 0.008, "low": -8.0, "n": 12, "rows": 3})
			G.sleeve(b, side, [[-0.02, 0.06], [-0.1, 0.066], [-0.135, 0.056]], [p.cream, p.cream], {"n": 12, "steps": 2, "trim": hide, "band": 0.012})
		"helm":
			_cap(b, p, green, hide)
		"back":
			_pack(b, p, green, hide)
		"held_r":
			_torch(b, p, hide)


static func _belt(b: Dictionary, p: Dictionary, green: Color, hide: Color) -> void:
	# The jerkin's four tails over shorts, two belts, the pouches.
	for q: Array in [[14.0, 82.0], [98.0, 176.0], [184.0, 262.0], [278.0, 346.0]]:
		G.skirt(b, -0.1, 0.19, [green, green, p.dark], 0.0, {"from": q[0], "to": q[1], "n": 7, "steps": 3, "folds": 0.0, "trim": p.metal, "band": 0.009, "cut": "round", "drop": 0.02, "grow": 0.012})
	G.belt(b, 0.092, 0.017, hide, p.metal, 0.028, 0.012)
	C.robe(b, Vector3(0, 0.03, G.HZ), Basis(Vector3.BACK, -0.2), [Vector4(0.016, 0.152, 0.146, 0), Vector4(0.0, 0.158, 0.152, 0), Vector4(-0.016, 0.16, 0.154, 0)], [hide.lightened(0.1), hide], {"n": 20, "steps": 1})
	G.pouch(b, 62.0, -0.03, Vector2(0.076, 0.085), hide, p.metal, 0.172)
	G.pouch(b, -52.0, 0.03, Vector2(0.056, 0.066), hide.darkened(0.12), p.metal, 0.162)
	# Two vials of light: for the dark places.
	for k in 2:
		var a := deg_to_rad(-88.0 - 18.0 * k)
		C.turn(b, Vector3(sin(a) * 0.166, 0.02, cos(a) * 0.16 + G.HZ), I, [Vector2(0.0, 0.034), Vector2(0.007, 0.032), Vector2(0.007, 0.018), Vector2(0.015, 0.006), Vector2(0.014, -0.022), Vector2(0.0, -0.026)], [hide, hide, p.gem, p.gem, p.gem, p.gem], 6)


## The miner's cap: emerald felt with a leather band, ear flaps turned up, the lamp in front.
static func _cap(b: Dictionary, p: Dictionary, green: Color, hide: Color) -> void:
	var at := Vector3(-0.012, 0.196, -0.018)
	var lean := Basis(Vector3.RIGHT, -0.14)
	C.turn(b, at, lean, [Vector2(0.0, 0.186), Vector2(0.075, 0.176), Vector2(0.15, 0.136), Vector2(0.2, 0.066), Vector2(0.214, -0.012)], [green.lightened(0.1), green.lightened(0.04), green, green, p.dark], 18)
	C.circlet(b, at + lean * Vector3(0, -0.006, 0), lean, Vector2(0.221, 0.221), 0.022, p.metal, hide, 20)
	for a: float in [0.0, PI * 0.5]:
		var seam := []
		for k in 7:
			var t := lerpf(-1.4, 1.4, k / 6.0)
			seam.append(at + lean * (Basis(Vector3.UP, a) * Vector3(0, cos(t) * 0.186 + 0.004, sin(t) * 0.214)))
		C.strip(b, seam, seam.map(func(v: Vector3) -> Vector3: return v - at), 0.016, [hide, hide], {"cols": 1})
	# The lamp: a brass drum with its glass, a light in it.
	var lamp := at + lean * Vector3(0, 0.05, 0.206)
	var face := lean * Basis(Vector3.RIGHT, PI * 0.5 - 0.12)
	C.turn(b, lamp, face, [Vector2(0.0, 0.052), Vector2(0.042, 0.048)], [p.light, p.gem], 12)
	C.turn(b, lamp, face, [Vector2(0.044, 0.046), Vector2(0.06, 0.058), Vector2(0.063, 0.048), Vector2(0.05, 0.02), Vector2(0.044, -0.02)], [p.metal, p.edge, p.metal, p.metal, (p.metal as Color).darkened(0.2)], 14)
	Tailor.turn(b, lamp, face, [Vector2(0.0, 0.056), Vector2(0.03, 0.053), Vector2(0.042, 0.049)], [Color("fffbe0"), p.light, p.gem], 12, true)


## The pack: a leather bag, the rolled blanket, the rope, the pickaxe and the map tube.
static func _pack(b: Dictionary, p: Dictionary, green: Color, hide: Color) -> void:
	var at := Vector3(0, -0.05, -0.19)
	C.robe(b, at, I, [Vector4(0.13, 0.02, 0.01, 0), Vector4(0.12, 0.088, 0.052, 0), Vector4(0.0, 0.106, 0.074, 0), Vector4(-0.1, 0.1, 0.07, 0), Vector4(-0.13, 0.03, 0.02, 0)], [hide.lightened(0.08), hide, hide.darkened(0.12), hide.darkened(0.3)], {"n": 14, "steps": 1})
	C.strip(b, [at + Vector3(0, 0.126, 0.03), at + Vector3(0, 0.128, -0.05), at + Vector3(0, 0.04, -0.082), at + Vector3(0, -0.02, -0.084)], [Vector3(0, 1, 0), Vector3(0, 1, -0.6), Vector3(0, 0, -1), Vector3(0, 0, -1)], 0.17, [green, green, p.dark], {"cols": 3, "trim": p.metal, "edge": 0.007, "end": "round", "tip": 0.03})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([at + Vector3(s * 0.07, 0.11, 0.03), Vector3(s * 0.08, 0.112, -0.04), Vector3(s * 0.092, 0.088, 0.06), Vector3(s * 0.104, 0.02, 0.112), Vector3(s * 0.124, -0.06, 0.07), Vector3(s * 0.12, -0.1, -0.06)], 2), Tailor.curve([Vector3(0, 1, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(s * 0.4, 0, 1), Vector3(s, 0, 0.5), Vector3(s, 0, 0)], 2), 0.028, [hide.lightened(0.06), hide], {"cols": 1})
	# The blanket roll on top.
	var roll := Basis(Vector3.BACK, PI * 0.5)
	C.turn(b, at + Vector3(0, 0.16, -0.01), roll, [Vector2(0.0, 0.125), Vector2(0.036, 0.125), Vector2(0.04, 0.12), Vector2(0.04, -0.12), Vector2(0.036, -0.125), Vector2(0.0, -0.125)], [p.dark, p.cream, p.cream, p.cream, p.cream, p.dark], 10, false)
	for s: float in [-1.0, 1.0]:
		C.turn(b, at + Vector3(s * 0.066, 0.16, -0.01), roll, [Vector2(0.044, 0.01), Vector2(0.044, -0.01)], [hide, hide], 10)
	G.coil(b, at + Vector3(-0.112, 0.06, -0.03), Basis(Vector3.UP, -PI * 0.62), 0.062, 3, 0.012, p.rope)
	# The pickaxe, its head over the right shoulder.
	var turn := Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.42)
	var mid := at + Vector3(0, 0.05, -0.1)
	G.bough(b, [mid + turn * Vector3(0, -0.26, 0), mid + turn * Vector3(0, 0.29, 0)], 0.013, 0.015, [hide.lightened(0.24), hide.lightened(0.3)], 1, 6)
	for s: float in [-1.0, 1.0]:
		K.tube(b, Tailor.curve([mid + turn * Vector3(0, 0.27, 0), mid + turn * Vector3(s * 0.08, 0.266, 0), mid + turn * Vector3(s * 0.168, 0.215, 0)], 2), [0.024, 0.021, 0.004], [p.steel, p.steel, Color.WHITE], 5)
	C.turn(b, mid + turn * Vector3(0, 0.27, 0), turn, [Vector2(0.0, 0.034), Vector2(0.026, 0.03), Vector2(0.026, -0.03), Vector2(0.018, -0.034)], [p.metal, p.metal, p.metal, p.metal], 6)
	# The map tube on the other side, a map's corner out of it.
	var tube := Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, 0.08)
	var foot := at + Vector3(0.122, 0.0, -0.03)
	C.turn(b, foot, tube, [Vector2(0.0, 0.2), Vector2(0.024, 0.2), Vector2(0.026, 0.15), Vector2(0.034, 0.15), Vector2(0.034, 0.122), Vector2(0.03, 0.12), Vector2(0.03, -0.11), Vector2(0.034, -0.112), Vector2(0.034, -0.14), Vector2(0.0, -0.145)], [p.bone, p.bone, p.bone, p.metal, p.metal, hide, hide, p.metal, p.metal, p.metal], 9)


static func _torch(b: Dictionary, p: Dictionary, hide: Color) -> void:
	var h := G.hand(1, "Idle", -1.0)
	h = h * Transform3D(Basis(Vector3.BACK, 0.14) * Basis(Vector3.RIGHT, 0.16), Vector3.ZERO)
	G.bough(b, [h * Vector3(0, -0.13, 0), h * Vector3(0, 0.17, 0)], 0.013, 0.021, [hide.lightened(0.2), hide.lightened(0.1)], 1, 7)
	C.turn(b, h.origin, h.basis, [Vector2(0.0, 0.235), Vector2(0.044, 0.23), Vector2(0.05, 0.2), Vector2(0.036, 0.166), Vector2(0.024, 0.156)], [Color("ff9a3a"), Color("5a3a2a"), Color("5a3a2a"), p.metal, p.metal], 8)
	for k in 3:
		var a := TAU * k / 3.0
		K.tube(b, [h * Vector3(sin(a) * 0.022, 0.156, cos(a) * 0.022), h * Vector3(sin(a) * 0.056, 0.2, cos(a) * 0.056), h * Vector3(sin(a) * 0.05, 0.25, cos(a) * 0.05)], [0.006], [p.metal, p.metal], 4)
	G.flame(b, h * Vector3(0, 0.205, 0), h.basis, 0.2, Color("ff8a2a"))
	G.flame(b, h * Vector3(0.022, 0.21, 0.01), h.basis * Basis(Vector3.BACK, -0.3), 0.11, Color("ffb040"))
	G.flame(b, h * Vector3(-0.022, 0.21, -0.008), h.basis * Basis(Vector3.BACK, 0.34), 0.095, Color("ffb040"))
