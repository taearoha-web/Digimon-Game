extends RefCounted
## เทวฤๅษีอนันตคุณ: a hermit of the heavens who has forgotten his own age. Robes of white and
## gold with clouds at their hems, silver hair to his waist and a thin beard as long, a
## wheel of golden light turning behind his head, a scarf no wind has ever let lie; a fly
## whisk in one hand, a gourd of jade in the other.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const Swift := preload("res://characters/regalia/swift_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("f2f4fb"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("f3ead6"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 1.02
const IDLE := "Idle"
const PALETTE := {"metal": Color("f3bd45"), "edge": Color("fff0b4"), "cloth": Color("fffdf6"), "gem": Color("4fd6a0"), "dark": Color("c98a2c"), "light": Color("fff4c4"),
	"gold": Color("f7cf6a"), "jade": Color("5fd4a4"), "sky": Color("a9dcf4"), "hair": Color("ffffff"), "shade": Color("b9c4dc"), "red": Color("e2503e"), "wood": Color("7a4a2c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r", "held_l"]
const MOTIF := "dragon_god"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _breast(b, p)
		"belt": _robe(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _head(b, p)
		"back": _scarf(b, p)
		"held_r": _whisk(b, p)
		"held_l": _gourd(b, p)


static func _breast(b: Dictionary, p: Dictionary) -> void:
	var white := G.satin(p.cloth)
	var gold := G.satin(p.gold)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.142, 0.08, 0.074, -0.014), Vector4(0.08, 0.14, 0.106, -0.02), Vector4(-0.04, 0.118, 0.106, -0.006), Vector4(-0.16, 0.13, 0.11, -0.004)], [white, white], {"n": 24, "steps": 4})
	# Two broad borders of gold crossing on his breast, sky blue under them.
	C.strip(b, [Vector3(0, 0.128, 0.046), Vector3(0, 0.08, 0.082), Vector3(0, 0.03, 0.1)], Vector3(0, 0.3, 1), func(u: float) -> float: return lerpf(0.09, 0.03, u), [G.satin(p.sky), G.satin(p.sky)], {"cols": 2, "bulge": 0.1})
	for s: float in [1.0, -1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.076, 0.142, -0.03), Vector3(s * 0.074, 0.13, 0.034), Vector3(s * 0.04, 0.076, 0.092), Vector3(-s * 0.022, -0.02, 0.108 + 0.004 * s), Vector3(-s * 0.06, -0.12, 0.104 + 0.004 * s)], 2), [Vector3(s, 0.6, 0.2), Vector3(s * 0.4, 0.3, 1), Vector3(0, 0.1, 1), Vector3(-s * 0.2, 0, 1)], 0.044, [gold, gold], {"trim": p.edge, "edge": 0.005, "cols": 3, "bulge": 0.12})
	C.strip(b, Tailor.curve([Vector3(-0.076, 0.15, -0.02), Vector3(0, 0.15, -0.088), Vector3(0.076, 0.15, -0.02)], 3), [Vector3(-1, 0.2, -0.2), Vector3(0, 0.2, -1), Vector3(1, 0.2, -0.2)], 0.044, [gold, gold], {"trim": p.edge, "edge": 0.005, "cols": 2})


static func _robe(b: Dictionary, p: Dictionary) -> void:
	var white := G.satin(p.cloth)
	var gold := G.satin(p.gold)
	var rows := [Vector4(0.13, 0.122, 0.108, -0.012), Vector4(0.02, 0.146, 0.134, -0.006), Vector4(-0.12, 0.176, 0.162, 0.0), Vector4(-0.27, 0.212, 0.2, 0.002)]
	P.robe(b, Vector3.ZERO, I, rows, [G.satin((p.sky as Color).lerp(p.cloth, 0.35)), white, white], {"n": 30, "steps": 3, "folds": 9.0, "deep": 0.05, "trim": p.metal, "band": 0.01, "line": [gold, 0.03]})
	# Clouds in relief sailing round the hem.
	for q in [[-52.0, -0.17, 0.05, 1.0], [33.0, -0.18, 0.052, -1.0], [146.0, -0.19, 0.046, 1.0], [205.0, -0.18, 0.052, -1.0]]:
		var a: float = q[0]
		var y: float = q[1]
		var lift := inverse_lerp(-0.12, -0.27, y)
		var rx := lerpf(0.176, 0.212, lift) + 0.014
		var rz := lerpf(0.162, 0.2, lift) + 0.014
		var out := Vector3(sin(deg_to_rad(a)) * rx, y, cos(deg_to_rad(a)) * rz)
		Swift.cloud(b, out, Basis(Vector3.UP, deg_to_rad(a)) * Basis(Vector3.RIGHT, -0.22), q[2], [G.satin(p.sky), p.cloth], p.metal, q[3], 0.0, 9)
	# The girdle and its long front panel.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.134, 0.13, 0.115, -0.01), Vector4(0.1, 0.136, 0.121, -0.009), Vector4(0.066, 0.138, 0.125, -0.008)], [gold, gold], {"n": 24, "steps": 2, "trim": p.edge, "band": 0.007})
	C.strip(b, C.lay(rows, 0.0, 0.08, 0.32, 0.014, 5), Vector3(0, 0.2, 1), func(u: float) -> float: return lerpf(0.07, 0.092, u), [gold, G.satin(p.sky)], {"trim": p.metal, "edge": 0.006, "end": "point", "tip": 0.028, "cols": 4, "bulge": 0.06})
	C.plaque(b, Vector3(0, 0.1, 0.116), I, C.round_line(0.032, 0.032, 12), p.metal, p.gem, 0.01, 0.74)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var white := G.satin(p.cloth)
	P.robe(b, Vector3(side * 0.004, 0, 0.004), P.arm(side, 0.46), [Vector4(0.05, 0.026, 0.03, 0), Vector4(0.018, 0.052, 0.064, 0.004), Vector4(-0.06, 0.064, 0.076, 0.004), Vector4(-0.13, 0.092, 0.1, 0.012), Vector4(-0.2, 0.118, 0.128, 0.016)], [white, white, white], {"n": 16, "steps": 4, "folds": 4.0, "deep": 0.05, "trim": p.metal, "band": 0.008, "line": [G.satin(p.gold), 0.028], "lining": G.satin(p.sky), "cut": "back", "drop": 0.05})


static func _head(b: Dictionary, p: Dictionary) -> void:
	var hair: Color = p.hair
	var shade: Color = p.shade
	# The long fall of silver hair behind.
	var pts := []
	var cols := []
	for i in 6:
		var u := i / 5.0
		var line := []
		var tint := []
		for j in 17:
			var x := j / 16.0 * 2.0 - 1.0
			var lock := absf(sin((x * 0.5 + 0.5) * PI * 5.0))
			var a := x * lerpf(1.4, 0.72, u)
			var r := lerpf(0.15, 0.2, minf(u * 3.0, 1.0)) - 0.012 * (1.0 - lock)
			line.append(Vector3(-0.004 + sin(a) * r, lerpf(0.12, -0.6 + 0.2 * x * x + 0.05 * (1.0 - lock), u), -0.02 - cos(a) * r - 0.05 * u))
			tint.append(hair.lerp(shade, clampf((1.0 - lock) * 0.9 + 0.25 * u, 0.0, 1.0)))
		pts.append(line)
		cols.append(tint)
	R.weave(b, pts, cols, Vector3(0, 0.2, -1))
	# A topknot in a small gold crown, a pin through it.
	var top := Vector3(-0.006, 0.33, -0.03)
	R.ball(b, top + Vector3(0, 0.06, 0), 0.05, [hair, shade, shade], 8, 5, I, 1.1)
	C.turn(b, top, I, [Vector2(0.078, -0.03), Vector2(0.066, 0.0), Vector2(0.046, 0.022), Vector2(0.03, 0.026)], [shade, hair, hair, hair], 12)
	C.circlet(b, top + Vector3(0, 0.022, 0), I, Vector2(0.05, 0.05), 0.012, p.metal, null, 12)
	C.ring(b, top + Vector3(0, 0.03, 0), I, 0.0, Vector2(0.05, 0.05), 6, 0.05, 0.042, "leaf", [p.metal, p.metal], null, -14.0, -180.0, 180.0, {"rows": 3, "bulge": 0.2, "both": true, "back": p.metal})
	R.lathe(b, top + Vector3(0, 0.066, 0), Basis(Vector3.BACK, PI * 0.5 - 0.12), [[0.15, 0.0, p.gem], [0.135, 0.013, p.gem], [0.118, 0.007, p.metal], [-0.12, 0.006, p.metal], [-0.15, 0.0, p.metal]], 6)
	# The wheel of light: two rings, eight lotus rays, a glow between.
	var hub := Vector3(-0.004, 0.2, -0.262)
	var t := Basis(Vector3.RIGHT, -0.06)
	R.ring(b, hub, t, 0.318, 0.015, 0.009, p.metal, null, true, 28)
	C.hoop(b, hub, t, 0.234, 0.006, p.gold, 0.0, 360.0, 22, false, 1.0, true)
	for k in 8:
		C.petal(b, hub + t * R.spun(45.0 * k) * Vector3(0, 0.234, 0), t * R.spun(45.0 * k), 0.17, 0.07, "leaf", [p.metal, p.edge], null, {"rows": 4, "bulge": 0.2, "both": true, "back": p.metal})
	C.hoop(b, hub, t, 0.276, 0.0085, p.light, 0.0, 360.0, 22, false, 1.0, true)
	# Beard, long moustache, long brows, the mark on his brow.
	P.beard(b, [[-0.006, 0.036, 0.08, 0.1, 0.05], [-0.044, 0.032, 0.08, 0.126, 0.05], [-0.12, 0.02, 0.062, 0.146, 0.03], [-0.24, 0.008, 0.05, 0.166, 0.02], [-0.36, 0.0, 0.034, 0.172, 0.01], [-0.47, 0.0, 0.01, 0.166, 0.002]], hair, shade, 4, 0.03, 16, 0.014, 0.03)
	for s: float in [-1.0, 1.0]:
		P.tress(b, [Vector3(s * 0.002, 0.024, 0.128), Vector3(s * 0.036, 0.016, 0.136), Vector3(s * 0.078, -0.036, 0.128), Vector3(s * 0.098, -0.12, 0.14), Vector3(s * 0.088, -0.21, 0.158)], [0.007, 0.0135, 0.011, 0.008, 0.001], hair, shade, 2, 5)
		P.tress(b, [Vector3(s * 0.03, 0.144, 0.136), Vector3(s * 0.066, 0.156, 0.134), Vector3(s * 0.12, 0.128, 0.116), Vector3(s * 0.15, 0.02, 0.1)], [0.004, 0.0095, 0.008, 0.001], hair, shade, 2, 5)
	C.gem(b, Vector3(-0.003, 0.168, 0.146), Basis(Vector3.RIGHT, -0.2), Vector3(0.02, 0.032, 0.012), p.gem, p.metal, "drop", 6)


## The scarf of the heavens: over both shoulders, an arch of it standing behind him.
static func _scarf(b: Dictionary, p: Dictionary) -> void:
	var sky := G.satin(p.sky)
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(0, 0.02, -0.21), Vector3(s * 0.12, 0.06, -0.2), Vector3(s * 0.24, 0.08, -0.13), Vector3(s * 0.31, 0.02, -0.06), Vector3(s * 0.33, -0.1, -0.05), Vector3(s * 0.28, -0.22, -0.1), Vector3(s * 0.31, -0.35, -0.13), Vector3(s * 0.39, -0.45, -0.1)], 2)
		for f: float in [1.0, -1.0]:
			C.strip(b, path, [Vector3(0, 0.35, -1) * f, Vector3(s, 0.4, -0.3) * f, Vector3(s, 0.1, 0.4) * f, Vector3(s * 0.7, 0.2, 0.7) * f, Vector3(s * 0.8, 0.5, 0.5) * f], func(u: float) -> float: return 0.046 + 0.026 * sin(u * PI) + 0.016 * u, [sky, sky, G.satin(p.gold)], {"trim": p.metal, "edge": 0.005, "cols": 2, "end": "point", "tip": 0.03, "bulge": 0.08 * f})


static func _whisk(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 0) * Basis(Vector3.BACK, 0.2) * Basis(Vector3.RIGHT, 0.12)
	var at := P.fist()
	R.lathe(b, at, up, [[0.33, 0.0, p.metal], [0.325, 0.02, p.edge], [0.3, 0.024, p.metal], [0.285, 0.013, p.metal], [0.28, 0.01, p.wood], [0.05, 0.0105, p.wood], [0.05, 0.014, p.metal], [0.036, 0.014, p.metal], [0.036, 0.0115, p.jade], [-0.1, 0.0115, p.jade], [-0.1, 0.016, p.metal], [-0.12, 0.014, p.metal], [-0.135, 0.0, p.metal]], 8)
	# White hair pouring from its head, outward and down.
	var root := at + up * Vector3(0, 0.322, 0)
	for k in 5:
		var x := (k - 2) / 2.0
		var out := Vector3(-0.075 - 0.02 * absf(x), 0.0, x * 0.036)
		P.tress(b, [root, root + up * (out * 0.5 + Vector3(0, 0.05, 0)), root + up * (out + Vector3(-0.01, 0.0, 0)), root + up * (out * 1.25 + Vector3(-0.012, -0.12, 0)), root + up * (out * 1.2 + Vector3(-0.02, -0.25 + 0.03 * absf(x), 0))], [0.012, 0.022, 0.026, 0.023, 0.001], p.hair, p.shade, 2, 5)


static func _gourd(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 0, true)
	var at := P.fist(true) + up * Vector3(0.006, -0.015, 0.02)
	# The cord from his fist, then the gourd hanging on it.
	K.piping(b, [at + up * Vector3(0, 0.02, 0), at + up * Vector3(0, -0.08, 0)], 0.005, p.red, 5)
	var jade := G.gem(p.jade)
	var light := G.gem((p.jade as Color).lightened(0.3))
	C.turn(b, at + up * Vector3(0, -0.2, 0), up, [Vector2(0.0, 0.13), Vector2(0.013, 0.126), Vector2(0.015, 0.1), Vector2(0.04, 0.078), Vector2(0.047, 0.05), Vector2(0.03, 0.022), Vector2(0.056, -0.006), Vector2(0.07, -0.046), Vector2(0.052, -0.088), Vector2(0.0, -0.1)], [p.metal, p.metal, light, light, jade, jade, light, jade, jade, jade], 10, 1)
	C.circlet(b, at + up * Vector3(0, -0.178, 0), up, Vector2(0.034, 0.034), 0.011, p.red, null, 8)
	Weaver.star(b, at + up * Vector3(0, -0.246, 0.07), up, 0.026, 8, p.metal, false, 0.5, 0.2)
	for s: float in [-1.0, 1.0]:
		C.petal(b, at + up * Vector3(0, -0.176, 0.036), up * Basis(Vector3.BACK, -s * 1.25), 0.05, 0.034, "heart", [p.red, (p.red as Color).lightened(0.2)], null, {"rows": 3, "bulge": 0.2, "both": true, "back": p.red})
	C.tassel(b, at + up * Vector3(0.012, -0.18, 0.045), up * Basis(Vector3.BACK, 0.2), 0.09, p.red, p.metal)
