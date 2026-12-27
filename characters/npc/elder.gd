extends RefCounted
## ผู้ใหญ่บ้านโชคดี: the village's grandfather, who has a task and a smile for everyone. A cream
## robe under a coat of leaf green, a cape of leaves, a white beard down to his girdle, a tall
## soft hat from whose drooping tip a seedling sprouts, and a crook of living wood that
## cradles a lit leaf of crystal.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 0, "npc_paint": {"skin_tone": 0, "hair_tint": Color("f4f4f2"), "eye_tint": Color("6fae5a"), "acc": 0}}
const CLOTH := {"cloth": Color("8a5f3c"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 0.96
const IDLE := "Idle"
const PALETTE := {"metal": Color("f0b840"), "edge": Color("ffe498"), "cloth": Color("fdf0d2"), "gem": Color("7dff8a"), "dark": Color("2c6a3c"), "light": Color("c8ffb0"),
	"green": Color("5cb04a"), "fresh": Color("9bdc5c"), "wood": Color("8a5a34"), "hair": Color("ffffff"), "shade": Color("c3cde0")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := "archer"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _chest(b, p)
		"belt": _robe(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _head(b, p)
		"held_r": _staff(b, p)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	var cream := G.satin(p.cloth)
	var green := G.satin(p.green)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.082, 0.078, -0.006), Vector4(0.06, 0.142, 0.106, -0.012), Vector4(-0.06, 0.132, 0.106, -0.004), Vector4(-0.15, 0.136, 0.108, -0.002)], [cream, cream], {"from": -60.0, "to": 60.0, "n": 8, "steps": 3})
	# The green coat, open down the breast.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.135, 0.088, 0.086, -0.008), Vector4(0.07, 0.152, 0.116, -0.012), Vector4(-0.06, 0.14, 0.114, -0.004), Vector4(-0.15, 0.143, 0.115, -0.002)], [green, green], {"from": 34.0, "to": 326.0, "n": 18, "steps": 3, "trim": p.metal, "band": 0.004, "side": 0.011})
	# A cape of leaves, two rows, over the shoulders.
	C.ring(b, Vector3(0, 0, -0.012), I, 0.078, Vector2(0.142, 0.106), 11, 0.108, 0.094, "leaf", [G.satin(p.dark), G.satin(p.green)], p.metal, -30.0, 26.0, 334.0, {"rows": 4, "edge": 0.005, "bulge": 0.1}, true)
	C.ring(b, Vector3(0, 0, -0.012), I, 0.118, Vector2(0.102, 0.088), 10, 0.088, 0.078, "leaf", [G.satin(p.green), G.satin(p.fresh)], p.metal, -48.0, 30.0, 330.0, {"rows": 4, "edge": 0.0045, "bulge": 0.1}, true)
	C.circlet(b, Vector3(0, 0.128, -0.008), Basis(Vector3.RIGHT, 0.1), Vector2(0.092, 0.086), 0.009, p.metal, null, 16)


static func _robe(b: Dictionary, p: Dictionary) -> void:
	var cream := G.satin(p.cloth)
	var green := G.satin(p.green)
	# The under robe to the feet, a woven border at its hem.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.13, 0.104, -0.004), Vector4(0.04, 0.142, 0.112, -0.004), Vector4(-0.1, 0.17, 0.15, -0.006), Vector4(-0.232, 0.196, 0.18, -0.008)], [cream, cream, cream.darkened(0.05)], {"n": 30, "steps": 3, "folds": 9.0, "deep": 0.05, "trim": p.metal, "band": 0.01, "line": [G.brocade(p.dark), 0.03]})
	# The coat's skirts, parted over it.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.138, 0.112, -0.004), Vector4(0.04, 0.152, 0.124, -0.004), Vector4(-0.08, 0.184, 0.164, -0.008), Vector4(-0.176, 0.212, 0.2, -0.01)], [green, green, G.satin(p.dark)], {"from": 24.0, "to": 336.0, "n": 28, "steps": 3, "folds": 8.0, "deep": 0.05, "trim": p.metal, "band": 0.012, "side": 0.012, "cut": "back", "drop": 0.03})
	# A rope girdle, its ends hanging with leaves of gold.
	for y: float in [0.118, 0.098]:
		C.circlet(b, Vector3(0, y, -0.004), I, Vector2(0.144, 0.117), 0.0095, G.metal((p.metal as Color).darkened(0.04 if y > 0.1 else 0.12)), null, 22)
	for s: float in [-1.0, 1.0]:
		var from := Vector3(0.05 + s * 0.012, 0.1, 0.122)
		var to := from + Vector3(s * 0.02, -0.12 - 0.02 * s, 0.03)
		K.piping(b, [from, from + Vector3(s * 0.008, -0.05, 0.016), to], 0.0065, p.metal, 5)
		C.petal(b, to, C.down(Basis(Vector3.RIGHT, -0.2)), 0.05, 0.034, "leaf", [p.metal, p.edge], null, {"rows": 3, "bulge": 0.2, "both": true, "back": p.metal})
	C.brooch(b, Vector3(0.05, 0.108, 0.122), Basis(Vector3.UP, 0.35), 0.024, p.metal, p.gem, 8)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var way := P.arm(side, 0.44)
	var at := Vector3(side * 0.004, 0.0, -0.004)
	var cream := G.satin(p.cloth)
	P.robe(b, at, way, [Vector4(0.052, 0.03, 0.036, 0), Vector4(0.02, 0.06, 0.064, 0), Vector4(-0.06, 0.06, 0.066, 0.002), Vector4(-0.12, 0.078, 0.088, 0.012), Vector4(-0.166, 0.092, 0.108, 0.022)], [cream, cream, cream], {"n": 18, "steps": 4, "trim": p.metal, "band": 0.008, "line": [G.satin(p.green), 0.036], "lining": G.satin(p.fresh), "inset": 0.004, "cut": "back", "drop": 0.02})


static func _head(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(-0.012, 0.212, -0.018)
	var t := Basis(Vector3.RIGHT, deg_to_rad(-11.0))
	var green: Color = p.green
	var dark: Color = p.dark
	var fresh: Color = (p.green as Color).lerp(p.fresh, 0.45)
	var hair: Color = p.hair
	var shade: Color = p.shade
	# The hat: tall, creased, its tip nodding over to his left.
	P.soft_hat(b, at, t, [[Vector3(0, 0.0, 0), 0.2, 0.0, dark], [Vector3(0, 0.05, 0), 0.19, 0.0, green], [Vector3(0.004, 0.12, -0.004), 0.158, 0.06, green, 0.03], [Vector3(0.012, 0.19, -0.012), 0.122, 0.12, green, 0.05], [Vector3(0.03, 0.25, -0.02), 0.09, 0.3, green, 0.06], [Vector3(0.068, 0.296, -0.028), 0.062, 0.75, fresh, 0.06], [Vector3(0.118, 0.308, -0.034), 0.038, 1.35, fresh, 0.04], [Vector3(0.158, 0.286, -0.036), 0.014, 2.0, fresh]])
	C.brim(b, at + t * Vector3(0, 0.004, 0), t, Vector2(0.194, 0.187), func(a: float) -> float: return 0.056 + 0.012 * absf(sin(a)), func(a: float) -> float: return 0.03 + 0.012 * cos(a * 2.0), green, dark, p.metal, 26, 0.01)
	C.circlet(b, at + t * Vector3(0, 0.034, 0), t, Vector2(0.19, 0.183), 0.022, p.metal, p.cloth, 24)
	# The seedling on its tip, a sprig in its band.
	var tip := at + t * Vector3(0.164, 0.276, -0.036)
	P.leaf(b, tip, Basis(Vector3.BACK, -2.2) * Basis(Vector3.UP, 0.4), 0.1, 0.064, [p.green, p.fresh], p.edge, 0.02)
	P.leaf(b, tip, Basis(Vector3.BACK, -1.1) * Basis(Vector3.UP, -0.3), 0.08, 0.052, [p.green, p.fresh], p.edge, 0.02)
	var band := at + t * R.turned(-38.0) * Vector3(0, 0.03, 0.196)
	var face := t * R.turned(-38.0, -14.0)
	for k in 3:
		P.leaf(b, band, face * R.spun([-34.0, 4.0, 40.0][k]), [0.1, 0.13, 0.09][k], 0.056, [p.dark, p.fresh], p.edge, 0.012)
	for k in 2:
		C.ball(b, band + face * Vector3(0.012 - 0.026 * k, 0.004, 0.018), 0.013, G.gem(Color("ff6a4a")), 6)
	# Beard, moustache and brows.
	P.beard(b, [[0.014, 0.056, 0.116, 0.092, 0.07], [-0.02, 0.05, 0.13, 0.118, 0.07], [-0.075, 0.036, 0.128, 0.142, 0.06], [-0.14, 0.018, 0.108, 0.156, 0.044], [-0.205, 0.004, 0.078, 0.162, 0.026], [-0.262, -0.01, 0.036, 0.16, 0.01]], hair, shade, 5, 0.045, 30, 0.02, 0.012)
	for s: float in [-1.0, 1.0]:
		P.tress(b, [Vector3(s * 0.002, 0.044, 0.112), Vector3(s * 0.036, 0.036, 0.122), Vector3(s * 0.078, 0.006, 0.116), Vector3(s * 0.112, -0.046, 0.102)], [0.011, 0.022, 0.019, 0.002], hair, shade)
		P.tress(b, [Vector3(s * 0.026, 0.126, 0.142), Vector3(s * 0.062, 0.142, 0.138), Vector3(s * 0.102, 0.128, 0.122), Vector3(s * 0.128, 0.1, 0.104)], [0.007, 0.0145, 0.012, 0.002], hair, hair)


static func _staff(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 0) * Basis(Vector3.BACK, 0.13) * Basis(Vector3.RIGHT, 0.04)
	var at := P.fist()
	var wood: Color = p.wood
	var line := []
	for v: Vector3 in [Vector3(0.004, -0.395, 0), Vector3(-0.006, -0.25, 0.004), Vector3(0.006, -0.1, -0.004), Vector3(-0.002, 0.05, 0), Vector3(0.008, 0.2, 0.004), Vector3(-0.004, 0.34, 0), Vector3(0.012, 0.44, 0), Vector3(-0.012, 0.525, 0), Vector3(-0.08, 0.555, 0), Vector3(-0.128, 0.505, 0), Vector3(-0.108, 0.44, 0), Vector3(-0.062, 0.445, 0)]:
		line.append(at + up * v)
	var radii := []
	var path := Tailor.curve(line, 2)
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append((lerpf(0.0125, 0.0175, u / 0.6) if u < 0.6 else lerpf(0.0175, 0.007, (u - 0.6) / 0.4)) * (1.0 + 0.09 * sin(i * 2.1)))
	R.tube(b, path, radii, [wood.darkened(0.3), wood, wood.lightened(0.1), wood.lightened(0.16)], 7)
	# The lit leaf in the crook's arm.
	var heart := at + up * Vector3(-0.056, 0.488, 0)
	for f: float in [1.0, -1.0]:
		C.petal(b, heart + up * Vector3(-0.006, -0.05, 0), up * Basis(Vector3.UP, 0.0 if f > 0.0 else PI), 0.106, 0.076, "leaf", [p.gem, G.gem(p.light)], null, {"rows": 4, "bulge": 0.3, "glow": true})
	# Leaves and a gold band where it lives on.
	for q in [[Vector3(0.004, 0.36, 0.01), -62.0, 0.09], [Vector3(-0.002, 0.31, 0.008), 58.0, 0.08], [Vector3(-0.03, 0.55, 0.0), 14.0, 0.085]]:
		P.leaf(b, at + up * (q[0] as Vector3), up * Basis(Vector3.BACK, -deg_to_rad(q[1])) * Basis(Vector3.RIGHT, 0.2), q[2], 0.05, [p.green, p.fresh], p.edge, 0.015)
	R.band(b, at + up * Vector3(0.006, 0.235, 0.002), up, Vector2(0.0175, 0.0175), [[0.02, 0.0], [0.012, 0.005], [-0.012, 0.005], [-0.02, 0.0]], [p.metal, p.edge, p.metal, p.metal], 9)
