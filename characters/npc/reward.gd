extends RefCounted
## ผู้ดูแลรางวัล: the mistress of the reward shop, a circus in candy colours. A pink and white
## striped skirt over a froth of petticoat, a mint tailcoat laced in gold, a lemon ribbon tied
## in a bow bigger than her back, a leaning star-topped hat on bubble-gum hair; a present on
## one hand and a lollipop for a baton.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("ff86c0"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("ff9cc8"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 0.94
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("ffcb3c"), "edge": Color("fff0a4"), "cloth": Color("58dcc4"), "gem": Color("ff4f8f"), "dark": Color("d8286e"), "light": Color("fff2a8"),
	"pink": Color("ff6ea8"), "white": Color("ffffff"), "lemon": Color("ffe04a"), "violet": Color("a47bf0"), "blush": Color("ffc4dc")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l", "back"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _coat(b, p)
		"belt": _skirt(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _hat(b, p)
		"held_r": _lollipop(b, p)
		"held_l": _present(b, p)
		"back": _bow(b, p)


static func _coat(b: Dictionary, p: Dictionary) -> void:
	var mint := G.satin(p.cloth)
	var pink := G.satin(p.pink)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.07, 0.06, -0.012), Vector4(0.07, 0.112, 0.074, -0.016), Vector4(0.0, 0.106, 0.078, -0.012), Vector4(-0.07, 0.108, 0.082, -0.004), Vector4(-0.13, 0.122, 0.094, -0.004)], [mint, mint], {"n": 22, "steps": 4})
	# The striped breast, its gold lacing.
	C.strip(b, [Vector3(0, 0.1, 0.05), Vector3(0, 0.05, 0.063), Vector3(0, -0.02, 0.071), Vector3(0, -0.12, 0.091)], Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.09, 0.046, u), [G.satin(p.white), G.satin(p.white)], {"trim": p.metal, "edge": 0.005, "bulge": 0.16, "cols": 3})
	for k in 4:
		var y := 0.052 - 0.038 * k
		var z: float = [0.072, 0.075, 0.081, 0.088][k]
		var x := 0.034 - 0.005 * k
		K.piping(b, [Vector3(-x - 0.012, y + 0.006, z - 0.008), Vector3(0, y - 0.004, z + 0.004), Vector3(x + 0.012, y + 0.006, z - 0.008)], 0.0048, pink, 4)
		for s: float in [-1.0, 1.0]:
			C.ball(b, Vector3(s * (x + 0.014), y + 0.006, z - 0.006), 0.009, p.metal, 6)
	# A ruff like whipped cream, the ribbon at her throat.
	C.frill(b, Vector3(0, 0.138, -0.012), I, Vector2(0.066, 0.058), 0.066, 0.03, 11, p.white, p.blush, -180.0, 180.0, {"back": false, "deep": 0.16})
	B.bow(b, Vector3(0, 0.094, 0.084), Basis(Vector3.RIGHT, -0.25), 0.062, [G.satin(p.lemon), G.satin(p.lemon)], (p.lemon as Color).darkened(0.25), p.metal, {"low": 0.0, "gem": [p.gem, p.edge]})


static func _skirt(b: Dictionary, p: Dictionary) -> void:
	# A froth of petticoat, then the stripes.
	C.frill(b, Vector3(0, -0.01, 0.01), I, Vector2(0.148, 0.132), 0.062, 0.085, 15, p.white, p.blush, -180.0, 180.0, {"back": false, "deep": 0.1})
	var n := 16
	for k in n:
		var deg := 360.0 * k / n
		var a := deg_to_rad(deg)
		var face := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, deg_to_rad(-33.0))
		var pink := k % 2 == 0
		var ramp := [G.satin(p.dark), G.satin(p.pink), G.satin(p.pink)] if pink else [G.satin((p.white as Color).darkened(0.12)), G.satin(p.white), G.satin(p.white)]
		C.petal(b, Vector3(sin(a) * 0.1, 0.108, cos(a) * 0.09 + 0.008), C.down(face), 0.19, 0.094, "flare", ramp, p.metal, {"rows": 4, "bulge": 0.1, "curl": 0.012, "edge": 0.007})
	# Mint tails over the stripes, cut away in front.
	for s: float in [1.0, -1.0]:
		var from := 62.0 if s > 0.0 else 182.0
		P.robe(b, Vector3(0, 0, 0.008), I, [Vector4(0.12, 0.112, 0.1, 0.0), Vector4(0.06, 0.142, 0.13, 0.0), Vector4(-0.03, 0.19, 0.176, -0.004), Vector4(-0.1, 0.224, 0.212, -0.01)], [G.satin(p.cloth), G.satin(p.cloth)], {"from": from, "to": from + 116.0, "n": 10, "steps": 3, "trim": p.metal, "band": 0.008, "side": 0.008, "lining": G.satin(p.violet), "cut": func(_f: float, w: float) -> float: return pow(0.5 - 0.5 * cos(w), 1.5), "drop": 0.12, "bite": 1.4})
	C.circlet(b, Vector3(0, 0.114, 0.008), I, Vector2(0.116, 0.104), 0.017, p.metal, G.satin(p.violet), 22)
	Weaver.star(b, Vector3(0, 0.114, 0.124), I, 0.036, 5, p.metal, false, 0.5, 0.3)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var way := P.arm(side, 0.42)
	var at := Vector3(side * 0.002, 0, 0.004)
	P.robe(b, at, way, [Vector4(0.042, 0.022, 0.024, 0), Vector4(0.012, 0.058, 0.058, 0), Vector4(-0.04, 0.066, 0.068, 0.004), Vector4(-0.074, 0.044, 0.05, 0.008)], [G.satin(p.cloth), G.satin(p.cloth)], {"n": 20, "steps": 4, "folds": 6.0, "deep": 0.05})
	C.circlet(b, at + way * Vector3(0, -0.076, 0.008), way, Vector2(0.045, 0.05), 0.009, p.metal, G.satin(p.pink), 14)
	# An epaulette: a star on a fringe of gold.
	var lie := Basis(Vector3.BACK, -side * 0.5)
	for k in 9:
		var a := lerpf(-1.7, 1.7, k / 8.0)
		var out := Vector3(side * cos(a), 0, sin(a))
		C.turn(b, Vector3(side * 0.016, 0.036, 0) + lie * (out * 0.054), Basis(Vector3(out.z, 0, -out.x), -0.2), [Vector2(0.0075, 0.004), Vector2(0.0085, -0.032), Vector2(0.0, -0.038)], [p.metal, p.edge, p.metal], 5)
	C.turn(b, Vector3(side * 0.016, 0.036, 0), lie, [Vector2(0.0, 0.018), Vector2(0.036, 0.014), Vector2(0.056, 0.002), Vector2(0.052, -0.006)], [G.satin(p.pink), G.satin(p.pink), p.metal, p.metal], 12)


static func _hat(b: Dictionary, p: Dictionary) -> void:
	# A little ring-master's hat, striped like a sweet, leaning over her left brow.
	var t := Basis(Vector3.BACK, -0.26) * Basis(Vector3.RIGHT, 0.06)
	var at := Vector3(0.062, 0.318, 0.026)
	C.brim(b, at, t, Vector2(0.098, 0.096), func(_a: float) -> float: return 0.06, func(a: float) -> float: return 0.01 + 0.022 * absf(sin(a)), G.satin(p.violet), p.pink, p.metal, 22, 0.008)
	var stripes := 12
	for k in stripes:
		var a0 := 360.0 * k / stripes
		var c: Color = G.satin(p.pink) if k % 2 == 0 else G.satin(p.white)
		P.robe(b, at, t, [Vector4(0.146, 0.118, 0.116, 0), Vector4(0.08, 0.102, 0.1, 0), Vector4(0.0, 0.1, 0.098, 0)], [c, c], {"from": a0, "to": a0 + 360.0 / stripes, "n": 2, "steps": 2})
	C.turn(b, at + t * Vector3(0, 0.146, 0), t, [Vector2(0.0, 0.016), Vector2(0.08, 0.01), Vector2(0.118, 0.0)], [G.satin(p.violet), G.satin(p.violet)], 18)
	C.circlet(b, at + t * Vector3(0, 0.146, 0), t, Vector2(0.117, 0.115), 0.007, p.metal, null, 20)
	P.robe(b, at, t, [Vector4(0.046, 0.103, 0.101, 0), Vector4(0.026, 0.107, 0.105, 0), Vector4(0.004, 0.107, 0.105, 0)], [G.satin(p.cloth), G.satin(p.cloth)], {"n": 20, "steps": 2, "trim": p.metal, "band": 0.005})
	# The great star on it, smaller ones on springs.
	var brow := at + t * R.turned(-14.0) * Vector3(0, 0.062, 0.12)
	Weaver.star(b, brow, t * R.turned(-14.0) * R.spun(-8.0), 0.074, 5, p.lemon, false, 0.52, 0.3)
	for q in [[-0.04, 0.27, 0.0, 0.034], [0.036, 0.3, 0.02, 0.042], [0.08, 0.246, -0.02, 0.03]]:
		var tip := at + t * Vector3(q[0], q[1], q[2])
		K.piping(b, [at + t * Vector3(float(q[0]) * 0.4, 0.15, 0), at + t * Vector3(float(q[0]) * 0.9, 0.2, float(q[2])), tip], 0.0042, p.metal, 4)
		Weaver.star(b, tip, t * R.spun(float(q[0]) * 300.0), q[3], 5, [p.lemon, p.pink, p.cloth][int(float(q[3]) * 100.0) % 3], false, 0.5, 0.3)
	# A sweet's ribbon by the other ear.
	B.bow(b, Vector3(-0.176, 0.17, 0.09), Basis(Vector3.UP, -0.95) * Basis(Vector3.BACK, 0.3), 0.066, [G.satin(p.lemon), G.satin(p.lemon)], (p.lemon as Color).darkened(0.25), p.metal, {"low": 0.0, "tails": 0.1, "wide": 0.028, "gem": [p.gem, p.edge]})


static func _lollipop(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1) * Basis(Vector3.BACK, 0.34) * Basis(Vector3.RIGHT, 0.12)
	var at := P.fist()
	R.lathe(b, at, up, [[0.2, 0.0075, p.white], [0.1, 0.0085, p.white], [0.1, 0.0085, p.pink], [0.04, 0.0085, p.pink], [0.04, 0.0085, p.white], [-0.04, 0.0085, p.white], [-0.04, 0.0085, p.pink], [-0.1, 0.0085, p.pink], [-0.1, 0.012, p.metal], [-0.12, 0.012, p.metal], [-0.13, 0.0, p.metal]], 7)
	# The sweet: a disc whose colours wind into its middle, the same on both faces.
	var hub := at + up * Vector3(0, 0.272, 0)
	var r := 0.09
	var tones: Array = [p.pink, p.white, p.lemon, p.white, p.cloth, p.white]
	for f: float in [1.0, -1.0]:
		var face := up if f > 0.0 else up * Basis(Vector3.UP, PI)
		for k in tones.size():
			var pts := []
			var cols := []
			for i in 6:
				var u := i / 5.0
				var line := []
				var tint := []
				for j in 4:
					var a := TAU * (k + j / 3.0) / tones.size() + (1.0 - u) * 2.6
					line.append(hub + face * Vector3(sin(a) * r * u, cos(a) * r * u, 0.024 * sqrt(1.0 - u * u * 0.98)))
					tint.append(tones[k])
				pts.append(line)
				cols.append(tint)
			C.sheet(b, pts, cols, face.z)
	B.bow(b, at + up * Vector3(0, 0.178, 0.012), up, 0.05, [G.satin(p.cloth), G.satin(p.cloth)], (p.cloth as Color).darkened(0.3), p.metal, {"low": 0.0, "tails": 0.08, "wide": 0.024})


static func _present(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1, true) * Basis(Vector3.UP, 0.32)
	var s := 0.054
	var at := P.fist(true) + up * Vector3(0.012, 0.008 + s, 0.02)
	for f in 5:
		var face := up * (Basis(Vector3.UP, PI * 0.5 * f) if f < 4 else Basis(Vector3.RIGHT, -PI * 0.5))
		if f < 4:
			C.tablet(b, at + face * Vector3(0, 0, s), face, s * 2.0, s * 2.0, 0.0, [[0.0, 0.0, G.satin(p.violet)]])
			C.tablet(b, at + face * Vector3(0, 0, s + 0.003), face, s * 0.42, s * 2.0, 0.0, [[0.0, 0.0, G.satin(p.lemon)]])
			C.tablet(b, at + face * Vector3(0, s * 1.16, s * 1.12), face, s * 2.24, s * 0.5, 0.0, [[0.0, -0.002, p.metal], [0.004, 0.002, G.satin(p.pink)]])
			C.tablet(b, at + face * Vector3(0, s * 1.16, s * 1.12 + 0.005), face, s * 0.46, s * 0.5, 0.0, [[0.0, 0.0, G.satin(p.lemon)]])
		else:
			C.tablet(b, at + face * Vector3(0, 0, s * 1.41), face, s * 2.24, s * 2.24, 0.0, [[0.0, 0.0, G.satin(p.pink)]])
			C.tablet(b, at + face * Vector3(0, 0, s * 1.41 + 0.003), face, s * 0.46, s * 2.24, 0.0, [[0.0, 0.0, G.satin(p.lemon)]])
			C.tablet(b, at + face * Vector3(0, 0, s * 1.41 + 0.0035), face, s * 2.24, s * 0.46, 0.0, [[0.0, 0.0, G.satin(p.lemon)]])
	B.bow(b, at + up * Vector3(0, s * 1.66, 0), up * Basis(Vector3.RIGHT, -0.35), 0.064, [G.satin(p.lemon), G.satin(p.lemon)], (p.lemon as Color).darkened(0.25), p.metal, {"low": 0.0, "rise": 0.5})


## The great bow at the back of her waist.
static func _bow(b: Dictionary, p: Dictionary) -> void:
	B.bow(b, Vector3(0, -0.075, -0.104), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12), 0.168, [G.satin(p.lemon), G.satin(p.lemon)], G.satin((p.lemon as Color).darkened(0.24)), p.metal, {"tails": 0.27, "wide": 0.072, "kick": 0.13, "low": 0.66, "gem": [p.gem, p.edge]})
