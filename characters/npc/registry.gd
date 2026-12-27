extends RefCounted
## นายทะเบียนเกม: the registrar, who has written down every hero of the land and lost none. A
## navy tailcoat with two rows of gold buttons over a cream waistcoat, a scribe's cap with
## his second-best quill in it, a pince-nez on its chain, the register unrolling to his
## knees and the best quill of all in his right hand.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("2c3e72"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 0.98
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("f4c04a"), "edge": Color("ffe7a6"), "cloth": Color("24386e"), "gem": Color("e2324a"), "dark": Color("162349"), "light": Color("9fc4ff"),
	"cream": Color("fff1d6"), "paper": Color("fff6df"), "ink": Color("5a4a6a"), "plume": Color("f8fbff"), "sky": Color("7fb2ee")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := ""
const CZ := 0.008


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _chest(b, p)
		"belt": _tails(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _cap(b, p)
		"held_r": _pen(b, p)
		"held_l": _register(b, p)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	var navy := F.satin(p.cloth)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.066, 0.06, CZ), Vector4(0.03, 0.102, 0.088, CZ), Vector4(-0.13, 0.108, 0.092, CZ)], [p.cream, p.cream], {"from": -56.0, "to": 56.0, "n": 6, "steps": 3})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.07, 0.072, -0.006), Vector4(0.1, 0.112, 0.104, -0.01), Vector4(0.02, 0.117, 0.104, -0.001), Vector4(-0.135, 0.118, 0.101, 0.004)], [navy, navy], {"from": 22.0, "to": 338.0, "n": 22, "steps": 4, "trim": p.metal, "band": 0.004, "side": 0.007})
	# Lapels faced with the sky's blue, two rows of buttons.
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.064, 0.108, 0.058), Vector3(s * 0.066, 0.062, 0.088), Vector3(s * 0.054, 0.0, 0.103), Vector3(s * 0.045, -0.05, 0.107)], [Vector3(s * 0.5, 0.3, 1), Vector3(s * 0.3, 0, 1)], func(u: float) -> float: return lerpf(0.05, 0.018, u), [F.satin(p.sky), F.satin(p.sky)], {"trim": p.metal, "edge": 0.005, "bulge": 0.2, "cols": 2})
		G.buttons(b, [Vector3(s * 0.066, -0.052, 0.1), Vector3(s * 0.063, -0.085, 0.102), Vector3(s * 0.06, -0.118, 0.103)], 0.0105, p.metal, 6)
		G.buttons(b, [Vector3(s * 0.016, -0.02 - 0.03 * (s + 1.0), 0.103)], 0.007, p.metal, 5)
	# The high collar, and a jabot of lace with a ruby on it.
	C.robe(b, Vector3(0, 0, CZ), I, [Vector4(0.1, 0.075, 0.068, 0), Vector4(0.15, 0.082, 0.078, 0)], [navy, navy], {"from": 34.0, "to": 326.0, "n": 14, "steps": 1, "trim": p.metal, "band": 0.008, "lining": p.cream})
	C.robe(b, Vector3(0, 0, CZ), I, [Vector4(0.142, 0.062, 0.062, 0), Vector4(0.092, 0.066, 0.064, 0)], [p.cream, p.cream], {"from": -60.0, "to": 60.0, "n": 6, "steps": 1})
	for k in 3:
		C.petal(b, Vector3(0, 0.098 - 0.03 * k, 0.074 + 0.012 * k), C.down(Basis(Vector3.RIGHT, -0.4 + 0.12 * k)), 0.058, 0.076 - 0.009 * k, "round", [F.satin(p.plume), F.satin(p.plume)], F.satin(p.cream), {"rows": 3, "edge": 0.005, "bulge": 0.3})
	C.gem(b, Vector3(0, 0.098, 0.096), Basis(Vector3.RIGHT, -0.2), Vector3(0.026, 0.026, 0.016), p.gem, p.metal, "oval", 8)


## The coat cut away over the hips, two long tails behind, and the seal at his belt.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	var navy := F.satin(p.cloth)
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.036, 0.125, 0.098), C.down(Basis(Vector3.UP, s * 0.28) * Basis(Vector3.RIGHT, -0.1) * Basis(Vector3.BACK, -s * 0.08)), 0.082, 0.082, "spear", [p.cream, (p.cream as Color).darkened(0.05)], p.metal, {"rows": 4, "edge": 0.006, "bulge": 0.12})
		var from := 34.0 if s > 0.0 else 183.0
		C.robe(b, Vector3.ZERO, I, [Vector4(0.135, 0.118, 0.1, 0.002), Vector4(0.08, 0.136, 0.12, 0), Vector4(-0.02, 0.152, 0.144, -0.004), Vector4(-0.05, 0.158, 0.152, -0.006)], [navy, navy, navy.darkened(0.08)], {"from": from, "to": from + 143.0, "n": 12, "steps": 5, "folds": 2.0, "deep": 0.04, "trim": p.metal, "band": 0.009, "lining": F.satin(p.sky), "inset": 0.01, "cut": func(_f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 2.6), "drop": 0.15, "bite": 1.5})
		C.petal(b, Vector3(s * 0.12, 0.075, 0.066), C.down(Basis(Vector3.UP, s * 1.05) * Basis(Vector3.RIGHT, -0.2)), 0.036, 0.074, "shield", [navy.lightened(0.05), navy], p.metal, {"rows": 3, "edge": 0.006, "bulge": 0.1})
	for deg: float in [-1.0, 1.0]:
		C.gem(b, Vector3(deg * 0.034, 0.1, -0.128), Basis(Vector3.UP, PI), Vector3(0.022, 0.022, 0.012), p.metal, null, "oval", 7)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.142, 0.124, 0.106, 0.003), Vector4(0.112, 0.133, 0.117, 0.002)], [F.satin(p.gem), F.satin(p.gem)], {"n": 20, "steps": 1, "trim": p.metal, "band": 0.006})
	# A watch chain from pocket to button, its fob a seal.
	C.scroll(b, Vector3(0, 0, 0), I, [Vector3(0.012, 0.128, 0.118), Vector3(0.04, 0.09, 0.122), Vector3(0.082, 0.112, 0.1)], 0.005, p.metal, false, 3, 4)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var navy := F.satin(p.cloth)
	G.sleeve(b, side, [Vector4(0.058, 0.018, 0.022, -0.004), Vector4(0.032, 0.058, 0.068, -0.006), Vector4(-0.05, 0.075, 0.082, -0.004), Vector4(-0.16, 0.063, 0.066, 0)], [navy, navy], {"steps": 4})
	G.sleeve(b, side, [Vector4(-0.14, 0.067, 0.07, 0), Vector4(-0.195, 0.074, 0.076, 0)], [F.satin(p.sky), F.satin(p.sky)], {"steps": 1, "trim": p.metal, "band": 0.01, "lining": p.dark})
	var way := Basis(Vector3.BACK, side * G.ARM)
	C.turn(b, Vector3(side * 0.022, 0.058, 0), Basis(Vector3.BACK, -side * 0.45), [Vector2(0.0, 0.012), Vector2(0.04, 0.008), Vector2(0.056, 0.0), Vector2(0.054, -0.008)], [p.edge, p.metal, p.edge, p.metal], 10)
	for k in 3:
		C.gem(b, way * Vector3(side * 0.03, -0.158, 0.062 - 0.024 * absf(k - 1.0)) + way * Vector3(side * 0.024 * (k - 1), 0, 0), way * Basis(Vector3.UP, side * (0.4 + 0.4 * (k - 1))), Vector3(0.015, 0.015, 0.01), p.metal, null, "oval", 6)


## A soft round cap set a little to one side on his curls, the pince-nez below it.
static func _cap(b: Dictionary, p: Dictionary) -> void:
	var navy := F.satin(p.cloth)
	var lean := Basis(Vector3.BACK, -0.1) * Basis(Vector3.RIGHT, -0.16)
	var at := Vector3(-0.004, 0.254, -0.016)
	R.band(b, at, lean, Vector2(0.152, 0.152), [[0.032, 0.006], [0.0, 0.014], [-0.03, 0.01]], [F.satin(p.sky), F.satin(p.sky), F.satin((p.sky as Color).darkened(0.12))], 18)
	for y: float in [0.03, -0.03]:
		C.circlet(b, at + lean.y * y, lean, Vector2(0.162, 0.162), 0.0065, p.metal, null, 18)
	C.turn(b, at + Vector3(0.012, 0, 0), lean, [Vector2(0.0, 0.098), Vector2(0.06, 0.1), Vector2(0.14, 0.096), Vector2(0.19, 0.078), Vector2(0.192, 0.062), Vector2(0.158, 0.034)], [navy.lightened(0.1), navy.lightened(0.06), navy, navy.lightened(0.06), navy.darkened(0.1), navy.darkened(0.25)], 18)
	R.ball(b, at + lean * Vector3(0.012, 0.104, 0), 0.019, [p.edge, p.metal], 7, 4)
	# The spare quill in its band, a brooch at its foot.
	var foot := at + lean * Vector3(0.12, -0.01, 0.112)
	G.quill(b, foot, (lean * Vector3(0.42, 1.0, -0.42)).normalized(), lean * Vector3(0.75, 0.0, 0.65), 0.34, 0.1, [p.plume, p.plume, p.sky], p.metal, 0.22)
	C.brooch(b, foot + lean * Vector3(0.004, 0.012, 0.012), lean * Basis(Vector3.UP, 0.8), 0.03, p.metal, p.gem, 7)
	# Pince-nez: two rims, a bridge, a chain to the ear.
	for s: float in [-1.0, 1.0]:
		C.hoop(b, Vector3(s * 0.063, 0.088, 0.148), Basis(Vector3.UP, s * 0.2), 0.047, 0.0052, p.metal, 0.0, 360.0, 14)
	R.tube(b, [Vector3(-0.017, 0.09, 0.153), Vector3(0, 0.1, 0.157), Vector3(0.017, 0.09, 0.153)], [0.005, 0.005, 0.005], [p.metal, p.metal], 4)
	R.tube(b, Tailor.curve([Vector3(0.109, 0.082, 0.14), Vector3(0.142, 0.03, 0.13), Vector3(0.158, 0.05, 0.03)], 3), [0.0032, 0.0032, 0.0032, 0.0032, 0.0032, 0.0032, 0.0032], [p.metal, p.metal], 3)


static func _pen(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, -1.0)
	var at := G.grip(-1.0) + w * Vector3(0.004, 0.012, 0.03)
	G.quill(b, at + w * Vector3(0.024, -0.075, 0.05), w * Vector3(-0.3, 1.0, -0.42), w * Vector3(0.9, 0.1, -0.5), 0.34, 0.088, [p.plume, p.plume, p.sky], p.metal, -0.14)


## The register: the roll in his fist, the sheet hanging from it, its writing and its seal.
static func _register(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, 1.0)
	var turn := w * Basis(Vector3.UP, 0.1)
	var at := G.grip(1.0) + turn * Vector3(0.0, 0.012, 0.03)
	var wide := 0.2
	G.bolt(b, at, turn.x, wide + 0.012, 0.03, p.paper, (p.paper as Color).darkened(0.12), null, [], 8)
	for s: float in [-1.0, 1.0]:
		var end := at + turn.x * s * (wide * 0.5 + 0.004)
		C.turn(b, end, turn * Basis(Vector3.BACK, -s * PI * 0.5), [Vector2(0.0, 0.044), Vector2(0.014, 0.036), Vector2(0.018, 0.024), Vector2(0.009, 0.016), Vector2(0.012, 0.0)], [p.edge, p.metal, p.edge, p.metal, p.metal], 7)
	# [how far down, how far out]
	var fall := [Vector2(0.0, 0.03), Vector2(-0.06, 0.036), Vector2(-0.16, 0.04), Vector2(-0.27, 0.05), Vector2(-0.345, 0.068), Vector2(-0.372, 0.1), Vector2(-0.352, 0.122), Vector2(-0.33, 0.108)]
	var spot := func(k: int, x: float, lift: float) -> Vector3:
		return at + turn * Vector3(x * wide * 0.5, (fall[k] as Vector2).x, (fall[k] as Vector2).y + lift + 0.006 * x * x)
	for face: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		for k in fall.size():
			pts.append([spot.call(k, -1.0, face * 0.0012), spot.call(k, 0.0, face * 0.0012), spot.call(k, 1.0, face * 0.0012)])
			var tone: Color = (p.paper as Color).darkened(0.1 if k > 4 else 0.0) if face > 0.0 else (p.paper as Color).darkened(0.12)
			cols.append([tone, tone, tone])
		C.sheet(b, pts, cols, turn.z * face)
	var line := func(y: float, x0: float, x1: float, h: float, tone: Color) -> void:
		var z := lerpf(0.036, 0.052, clampf(-y / 0.27, 0.0, 1.0)) + 0.006
		C.sheet(b, [[at + turn * Vector3(x0, y + h, z), at + turn * Vector3(x1, y + h, z)], [at + turn * Vector3(x0, y - h, z), at + turn * Vector3(x1, y - h, z)]], [[tone, tone], [tone, tone]], turn.z)
	line.call(-0.062, -0.05, 0.05, 0.009, p.gem)
	for k in 7:
		line.call(-0.096 - 0.024 * k, -0.074, [0.07, 0.05, 0.074, 0.03, 0.066, 0.07, 0.012][k], 0.0042, p.ink)
	G.seal(b, at + turn * Vector3(0.056, -0.262, 0.056), turn * Basis(Vector3.RIGHT, -0.12), 0.026, F.satin(p.gem))
	for s: float in [-1.0, 1.0]:
		C.strip(b, [at + turn * Vector3(0.056, -0.27, 0.055), at + turn * Vector3(0.056 + s * 0.012, -0.325, 0.074)], turn.z, 0.016, [F.satin(p.gem), F.satin(p.gem)], {"end": "swallow", "tip": 0.008})
