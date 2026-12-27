extends RefCounted
## ครูฝึกใจดี: the friendly tutor every newcomer meets first. A sky-blue explorer's jacket with
## a sunny neckerchief, a cream pleated skirt, a satchel full of rolled maps, a soft beret
## with a white feather; one hand waves hello, the other holds the little flag that points
## the way.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": 0, "hair_tint": Color("c47a42"), "eye_tint": Color("5aa860"), "acc": 0}}
const CLOTH := {"cloth": Color("b07b4a"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 0.96
const IDLE := "Chibi_Wave"
const PALETTE := {"metal": Color("f4bd42"), "edge": Color("fff0b0"), "cloth": Color("56bdf2"), "gem": Color("ff7a4a"), "dark": Color("2f7fc4"), "light": Color("e6f8ff"),
	"cream": Color("fff6e0"), "sun": Color("ffd24a"), "leather": Color("9a6236"), "paper": Color("f8e4b4"), "coral": Color("ff7f5c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r"]
const MOTIF := "mage"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _jacket(b, p)
		"belt": _skirt(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _beret(b, p)
		"held_r": _flag(b, p)


static func _jacket(b: Dictionary, p: Dictionary) -> void:
	var sky := G.satin(p.cloth)
	var cream := G.satin(p.cream)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.08, 0.072, -0.008), Vector4(0.07, 0.128, 0.09, -0.006), Vector4(-0.06, 0.116, 0.094, 0.002), Vector4(-0.13, 0.12, 0.098, 0.0)], [cream, cream], {"from": -50.0, "to": 50.0, "n": 6, "steps": 3})
	P.robe(b, Vector3.ZERO, I, [Vector4(0.134, 0.084, 0.08, -0.01), Vector4(0.08, 0.146, 0.102, -0.006), Vector4(0.0, 0.134, 0.102, 0.0), Vector4(-0.08, 0.126, 0.104, 0.002), Vector4(-0.16, 0.148, 0.126, 0.0)], [sky, sky, sky], {"from": 13.0, "to": 347.0, "n": 26, "steps": 5, "trim": p.metal, "band": 0.006, "side": 0.007, "line": [G.satin(p.cream), 0.016]})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			C.ball(b, Vector3(s * 0.046, 0.026 - 0.05 * k, 0.103), 0.0115, p.metal, 6)
	# A sailor's collar, square behind, and the neckerchief knotted before.
	P.robe(b, Vector3(0, 0.003, 0), I, [Vector4(0.142, 0.082, 0.076, -0.008), Vector4(0.1, 0.134, 0.104, -0.008), Vector4(0.066, 0.156, 0.114, -0.008)], [cream, cream], {"from": 22.0, "to": 338.0, "n": 20, "steps": 2, "trim": p.dark, "band": 0.006, "side": 0.006, "cut": "back", "drop": 0.05})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.078, 0.134, 0.034), Vector3(s * 0.05, 0.104, 0.082), Vector3(s * 0.006, 0.07, 0.106)], 2), [Vector3(s * 0.7, 0.4, 1), Vector3(0, 0.3, 1)], 0.036, [G.satin(p.sun), G.satin(p.sun)], {"bulge": 0.2, "cols": 3})
		C.petal(b, Vector3(s * 0.006, 0.066, 0.11), C.down(Basis(Vector3.BACK, s * 0.42) * Basis(Vector3.RIGHT, -0.12)), 0.094, 0.05, "leaf", [G.satin(p.sun), G.satin(p.sun)], p.coral, {"rows": 3, "bulge": 0.14, "edge": 0.005})
	C.ball(b, Vector3(0, 0.068, 0.114), 0.017, G.satin(p.coral), 8)
	# The satchel's strap, from her right shoulder to her left hip.
	C.strip(b, Tailor.curve([Vector3(-0.104, 0.128, -0.03), Vector3(-0.1, 0.112, 0.074), Vector3(-0.03, 0.01, 0.112), Vector3(0.06, -0.09, 0.108), Vector3(0.13, -0.15, 0.076)], 2), [Vector3(-0.2, 1, 0.1), Vector3(-0.3, 0.3, 1), Vector3(0, 0, 1), Vector3(0.5, 0, 1)], 0.022, [p.leather, p.leather], {"trim": (p.leather as Color).darkened(0.3), "edge": 0.003, "cols": 2})
	C.strip(b, Tailor.curve([Vector3(-0.104, 0.128, -0.03), Vector3(-0.09, 0.09, -0.106), Vector3(0.0, 0.0, -0.118), Vector3(0.13, -0.15, -0.09)], 2), [Vector3(-0.2, 1, -0.3), Vector3(0, 0.1, -1), Vector3(0.4, 0, -1)], 0.022, [p.leather, p.leather], {"cols": 1})


static func _skirt(b: Dictionary, p: Dictionary) -> void:
	var cream := G.satin(p.cream)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.13, 0.108, -0.006), Vector4(0.04, 0.152, 0.13, -0.01), Vector4(-0.04, 0.184, 0.162, -0.012), Vector4(-0.1, 0.206, 0.186, -0.014)], [cream, cream, cream], {"n": 48, "steps": 3, "folds": 12.0, "deep": 0.075, "trim": p.metal, "band": 0.007, "line": [G.satin(p.cloth), 0.022], "lining": p.dark})
	C.circlet(b, Vector3(0, 0.082, -0.006), I, Vector2(0.142, 0.12), 0.014, (p.leather as Color).darkened(0.25), p.leather, 22)
	C.plaque(b, Vector3(0, 0.082, 0.117), I, C.round_line(0.026, 0.026, 12), p.metal, G.gem(p.light), 0.008, 0.76)
	Weaver.star(b, Vector3(0, 0.082, 0.126), I, 0.019, 4, p.coral, false, 0.34, 0.3, 1.0, 1.3)
	# The satchel on her left hip, two maps in it.
	var turn := Basis(Vector3.UP, 1.05) * Basis(Vector3.RIGHT, -0.2)
	var bag := Vector3(0.176, 0.0, 0.07)
	var hide: Color = p.leather
	var rows := []
	for q in [[0.052, 0.92, 0.75], [0.046, 1.0, 1.0], [-0.03, 1.0, 1.1], [-0.054, 0.9, 0.85]]:
		var line := []
		for c: Vector2 in [Vector2(1, 0.7), Vector2(0.86, 1), Vector2(-0.86, 1), Vector2(-1, 0.7), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 0.7)]:
			line.append(bag + turn * Vector3(c.x * 0.062 * float(q[1]), q[0], c.y * 0.026 * float(q[2])))
		rows.append(line)
	rows.push_front([bag + turn * Vector3(0, 0.052, 0)])
	rows.append([bag + turn * Vector3(0, -0.058, 0)])
	for i in [0, rows.size() - 1]:
		var one: Vector3 = rows[i][0]
		rows[i] = range(7).map(func(_k: int) -> Vector3: return one)
	var hub := bag
	C.sheet(b, rows, rows.map(func(line: Array) -> Array: return line.map(func(v: Vector3) -> Color: return hide.lerp(hide.darkened(0.35), clampf(0.5 - (v - hub).y * 9.0, 0.0, 1.0)))), Vector3.UP)
	C.strip(b, [bag + turn * Vector3(0, 0.055, -0.018), bag + turn * Vector3(0, 0.058, 0.024), bag + turn * Vector3(0, 0.02, 0.034), bag + turn * Vector3(0, -0.018, 0.036)], [turn.y, turn.z, turn.z], 0.122, [hide.lightened(0.12), hide.lightened(0.06)], {"trim": p.metal, "edge": 0.005, "end": "round", "tip": 0.03, "cols": 4})
	C.ball(b, bag + turn * Vector3(0, -0.026, 0.04), 0.012, p.metal, 6)
	P.rolled(b, bag + turn * Vector3(-0.024, 0.09, -0.006), turn * Basis(Vector3.BACK, 0.22), 0.15, 0.02, p.paper, p.coral)
	P.rolled(b, bag + turn * Vector3(0.022, 0.076, -0.004), turn * Basis(Vector3.BACK, -0.2), 0.13, 0.018, (p.paper as Color).lightened(0.3), p.dark)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var way := P.arm(side, 0.46)
	var sky := G.satin(p.cloth)
	P.robe(b, Vector3(side * 0.004, 0, 0), way, [Vector4(0.05, 0.026, 0.03, 0), Vector4(0.018, 0.056, 0.058, 0), Vector4(-0.04, 0.056, 0.058, 0.004), Vector4(-0.078, 0.056, 0.06, 0.006)], [sky, sky], {"n": 16, "steps": 4})
	P.robe(b, Vector3(side * 0.004, 0, 0), way, [Vector4(-0.062, 0.059, 0.062, 0.005), Vector4(-0.078, 0.063, 0.067, 0.006), Vector4(-0.1, 0.06, 0.064, 0.008)], [G.satin(p.cream), G.satin(p.cream)], {"n": 16, "steps": 2, "trim": p.metal, "band": 0.006})
	# A compass star on the shoulder.
	var patch := Basis(Vector3.UP, side * 1.25) * Basis(Vector3.RIGHT, -0.5)
	Weaver.star(b, Vector3(side * 0.004, 0, 0) + way * Vector3(side * 0.056, -0.02, 0.022), patch, 0.026, 4, p.sun, false, 0.36, 0.26, 1.0, 1.3)


static func _beret(b: Dictionary, p: Dictionary) -> void:
	var t := Basis(Vector3.BACK, -0.2) * Basis(Vector3.RIGHT, -0.24)
	var at := Vector3(-0.004, 0.236, -0.03)
	var sky: Color = p.cloth
	var deep: Color = p.dark
	P.soft_hat(b, at, t, [[Vector3(0.03, 0.128, -0.02), 0.002, 0.0, sky], [Vector3(0.03, 0.126, -0.02), 0.08, 0.0, sky], [Vector3(0.026, 0.11, -0.014), 0.17, 0.0, sky, 0.012], [Vector3(0.02, 0.076, -0.008), 0.226, 0.0, sky, 0.014], [Vector3(0.012, 0.044, -0.004), 0.232, 0.0, sky, 0.012], [Vector3(0.004, 0.014, 0), 0.196, 0.0, deep], [Vector3(0, -0.004, 0), 0.178, 0.0, deep]], 24, 0.96)
	C.circlet(b, at + t * Vector3(0, -0.004, 0), t, Vector2(0.18, 0.173), 0.017, p.metal, p.cream, 24)
	R.tube(b, [at + t * Vector3(0.03, 0.124, -0.02), at + t * Vector3(0.034, 0.146, -0.02), at + t * Vector3(0.05, 0.158, -0.02)], [0.009, 0.007, 0.004], [deep, deep], 5)
	# The compass brooch over her brow, the feather in it.
	var face := t * R.turned(34.0)
	var spot := at + face * Vector3(0, 0.014, 0.188)
	for q in [[Vector3(0.05, 0.1, 0.012), Vector3(0.13, 0.19, -0.012), Vector3(0.235, 0.215, -0.05), 0.07, p.cream, Color.WHITE, 0.004], [Vector3(0.05, 0.05, 0.022), Vector3(0.1, 0.085, 0.01), Vector3(0.165, 0.09, -0.016), 0.044, p.coral, p.sun, 0.012]]:
		var quill := Tailor.curve([spot + face * Vector3(0, 0, q[6]), spot + face * (q[0] as Vector3), spot + face * (q[1] as Vector3), spot + face * (q[2] as Vector3)], 3)
		var wide: float = q[3]
		for back: float in [1.0, -1.0]:
			C.strip(b, quill, face.z * back, func(u: float) -> float: return wide * (0.14 + 0.86 * pow(sin(PI * pow(clampf(u, 0.0, 1.0), 0.75)), 0.7)), [q[4], q[5], q[5]], {"cols": 2, "bulge": 0.16 * back})
		R.tube(b, quill.map(func(v: Vector3) -> Vector3: return v + face.z * wide * 0.1), [0.0055, 0.0045, 0.004, 0.0035, 0.003, 0.0025, 0.002, 0.002, 0.0015, 0.001], [p.metal, p.metal], 3)
	C.plaque(b, spot + face * Vector3(0, 0, 0.008), face, C.round_line(0.036, 0.036, 12), p.metal, G.gem(p.light), 0.01, 0.78)
	Weaver.star(b, spot + face * Vector3(0, 0, 0.021), face, 0.028, 4, p.coral, false, 0.34, 0.3, 1.0, 1.4)


static func _flag(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1) * Basis(Vector3.BACK, 0.13) * Basis(Vector3.RIGHT, 0.05)
	var at := P.fist()
	R.lathe(b, at, up, [[0.6, 0.0, p.metal], [0.58, 0.009, p.metal], [0.565, 0.018, p.edge], [0.545, 0.018, p.metal], [0.53, 0.0085, p.metal], [0.53, 0.0085, p.cream], [0.12, 0.0095, p.cream], [0.12, 0.013, p.metal], [0.09, 0.013, p.metal], [0.09, 0.011, p.leather], [-0.09, 0.011, p.leather], [-0.09, 0.0095, p.cream], [-0.36, 0.0095, p.cream], [-0.36, 0.013, p.metal], [-0.4, 0.0, p.metal]], 7)
	# The pennant, blowing outward to where one should go, an arrow on it.
	var pts := []
	var cols := []
	var n := 9
	for i in n + 1:
		var u := float(i) / n
		var half := lerpf(0.086, 0.0, pow(u, 1.15))
		var wave := 0.022 * sin(u * 5.2) * u
		var mid := at + up * Vector3(-0.008 - 0.27 * u, 0.435 - 0.02 * u, wave)
		var line := []
		var tint := []
		for v: float in [1.0, 0.76, 0.0, -0.76, -1.0]:
			line.append(mid + up * Vector3(0, v * half, 0))
			tint.append(p.sun if absf(v) > 0.9 else p.coral)
		pts.append(line)
		cols.append(tint)
	C.sheet(b, pts, cols, up.z)
	for f: float in [1.0, -1.0]:
		var arrow := []
		for v: Vector2 in [Vector2(-0.034, 0.016), Vector2(-0.1, 0.016), Vector2(-0.1, 0.036), Vector2(-0.15, 0.0), Vector2(-0.1, -0.036), Vector2(-0.1, -0.016), Vector2(-0.034, -0.016)]:
			var u := (-v.x - 0.008) / 0.27
			arrow.append(at + up * Vector3(v.x, 0.435 - 0.02 * u + v.y, 0.022 * sin(u * 5.2) * u + f * 0.004))
		var top := [arrow[0], arrow[1], arrow[2], arrow[3]]
		var low := [arrow[6], arrow[5], arrow[4], arrow[3]]
		C.sheet(b, [top, low], [top.map(func(_v: Vector3) -> Color: return p.cream), low.map(func(_v: Vector3) -> Color: return p.cream)], up.z * f)
	for y: float in [0.51, 0.36]:
		R.band(b, at + up * Vector3(0, y, 0), up, Vector2(0.01, 0.01), [[0.012, 0.0], [0.0, 0.006], [-0.012, 0.0]], [p.metal, p.edge, p.metal], 7)
