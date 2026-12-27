extends RefCounted
## นักปราชญ์ปิ่นดารา: the scholar of the stars before the temple. A robe of midnight blue strewn
## with gold stars over a violet one, wide sleeves, a short starry cape; the half moon she is
## named for stands in her hair with a star hung in its horns; round spectacles, a telescope
## of brass and a chart of the sky unrolled from her other hand.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 2, "npc_paint": {"skin_tone": 0, "hair_tint": Color("8a78d8"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("4a3f8c"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 0.97
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("f2c04a"), "edge": Color("ffeeb0"), "cloth": Color("2b3a8c"), "gem": Color("8fd6ff"), "dark": Color("1b2260"), "light": Color("fff3c0"),
	"violet": Color("9d86ea"), "brass": Color("d99a3a"), "paper": Color("fbeecb"), "ink": Color("34479c"), "white": Color("f6f2ff")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := "celestial"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _cape(b, p)
		"belt": _robe(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _head(b, p)
		"held_r": _telescope(b, p)
		"held_l": _chart(b, p)


static func _cape(b: Dictionary, p: Dictionary) -> void:
	var night := G.brocade(p.cloth)
	var violet := G.satin(p.violet)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.082, 0.07, -0.01), Vector4(0.06, 0.128, 0.1, -0.014), Vector4(-0.06, 0.126, 0.104, -0.006), Vector4(-0.17, 0.132, 0.106, -0.006)], [G.satin(p.cloth), G.satin(p.cloth)], {"n": 20, "steps": 3})
	# The violet breast, white where it crosses at the throat.
	C.strip(b, [Vector3(0, 0.112, 0.064), Vector3(0, 0.04, 0.094), Vector3(0, -0.05, 0.104), Vector3(0, -0.15, 0.106)], Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.1, 0.066, u), [violet, violet], {"trim": p.metal, "edge": 0.006, "bulge": 0.14, "cols": 4})
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.066, 0.146, 0.026), Vector3(s * 0.044, 0.112, 0.074), Vector3(-s * 0.008, 0.06, 0.102 + 0.003 * s)], 2), [Vector3(s * 0.8, 0.3, 1), Vector3(0, 0.3, 1)], 0.026, [G.satin(p.white), G.satin(p.white)], {"trim": p.metal, "edge": 0.003, "cols": 2, "bulge": 0.1})
	# The cape, its hem cut to points, a star hung from every one.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.146, 0.086, 0.08, -0.012), Vector4(0.1, 0.142, 0.112, -0.016), Vector4(0.04, 0.186, 0.142, -0.016), Vector4(0.0, 0.198, 0.156, -0.016)], [night, night, night], {"from": 30.0, "to": 330.0, "n": 32, "steps": 4, "trim": p.metal, "band": 0.006, "side": 0.008, "cut": "points", "teeth": 8, "drop": 0.034})
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.082, 0.078, -0.01), Vector4(0.162, 0.094, 0.09, -0.018)], [G.satin(p.violet), G.satin(p.violet)], {"from": 34.0, "to": 326.0, "n": 16, "steps": 2, "trim": p.metal, "band": 0.006, "side": 0.006})
	Weaver.star(b, Vector3(0, 0.048, 0.116), Basis(Vector3.RIGHT, -0.1), 0.032, 8, p.metal, false, 0.36, 0.3, 1.5)
	C.gem(b, Vector3(0, 0.048, 0.124), Basis(Vector3.RIGHT, -0.1), Vector3(0.022, 0.022, 0.012), p.gem)


static func _robe(b: Dictionary, p: Dictionary) -> void:
	var night := G.brocade(p.cloth)
	var violet := G.satin(p.violet)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.12, 0.1, -0.004), Vector4(0.02, 0.142, 0.12, -0.002), Vector4(-0.14, 0.17, 0.148, 0.0), Vector4(-0.29, 0.196, 0.178, 0.0)], [G.satin((p.violet as Color).darkened(0.12)), violet, violet], {"n": 32, "steps": 3, "folds": 9.0, "deep": 0.05, "trim": p.metal, "band": 0.009, "line": [G.satin(p.white), 0.022]})
	P.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.128, 0.108, -0.004), Vector4(0.02, 0.154, 0.134, -0.004), Vector4(-0.12, 0.192, 0.174, -0.008), Vector4(-0.24, 0.218, 0.204, -0.012)], [G.brocade(p.dark), night, night], {"from": 25.0, "to": 335.0, "n": 34, "steps": 4, "folds": 8.0, "deep": 0.045, "trim": p.metal, "band": 0.012, "side": 0.012, "lining": G.satin((p.violet as Color).darkened(0.1)), "cut": "back", "drop": 0.03})
	P.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.13, 0.108, -0.004), Vector4(0.112, 0.136, 0.115, -0.004), Vector4(0.082, 0.138, 0.118, -0.004)], [violet, violet], {"n": 24, "steps": 2, "trim": p.metal, "band": 0.006})
	# A disc of the moon's phases on the girdle, two ribbons under it.
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.014, 0.09, 0.118), Vector3(s * 0.024, 0.01, 0.142), Vector3(s * 0.03, -0.08, 0.166), Vector3(s * 0.036, -0.17, 0.186)], Vector3(s * 0.1, 0.2, 1), func(u: float) -> float: return 0.026 + 0.012 * u, [G.satin(p.cloth), G.satin(p.cloth)], {"trim": p.metal, "edge": 0.004, "end": "point", "tip": 0.02, "bulge": 0.1})
	C.plaque(b, Vector3(0, 0.112, 0.114), I, C.round_line(0.034, 0.034, 14), p.metal, G.gem(p.ink), 0.009, 0.82)
	Weaver.moon(b, Vector3(0, 0.112, 0.127), R.spun(60.0), 0.02, 0.36, p.edge)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var night := G.brocade(p.cloth)
	P.robe(b, Vector3(side * 0.004, 0, 0.004), P.arm(side, 0.42), [Vector4(0.046, 0.024, 0.028, 0), Vector4(0.014, 0.048, 0.056, 0.004), Vector4(-0.06, 0.056, 0.064, 0.008), Vector4(-0.12, 0.078, 0.086, 0.014), Vector4(-0.17, 0.098, 0.108, 0.02)], [night, night, night], {"n": 18, "steps": 4, "folds": 5.0, "deep": 0.04, "trim": p.metal, "band": 0.007, "line": [G.satin(p.violet), 0.026], "lining": G.satin(p.violet), "cut": "back", "drop": 0.034})


static func _head(b: Dictionary, p: Dictionary) -> void:
	P.glasses(b, 0.082, 0.066, 0.148, 0.046, 0.0045, p.metal, 0.2, Vector3(0.15, 0.08, 0.03))
	# The half moon standing in her hair, a star in its horns, stars hung from it.
	var t := Basis(Vector3.BACK, -0.14) * Basis(Vector3.RIGHT, -0.12)
	var hub := Vector3(0.03, 0.418, -0.05)
	Weaver.moon(b, hub, t * R.spun(38.0), 0.142, 0.42, p.metal, false, 96.0, 0.12, p.edge, 18)
	Weaver.star(b, hub + t * Vector3(0.036, 0.05, 0.0), t * R.spun(8.0), 0.05, 8, p.light, true, 0.4, 0.26, 1.5)
	for q in [[Vector3(-0.03, 0.098, 0.0), 0.016], [Vector3(0.094, 0.062, 0.0), 0.014]]:
		Weaver.star(b, hub + t * (q[0] as Vector3), t, q[1], 4, p.light, true, 0.34, 0.3, 1.0, 1.3)
	# The comb it stands on: a band of violet and gold round her crown.
	var band := Basis(Vector3.RIGHT, 0.24)
	C.circlet(b, Vector3(-0.014, 0.262, 0.0), band, Vector2(0.168, 0.186), 0.012, p.metal, G.satin(p.cloth), 24, -100.0, 100.0)
	for k in 5:
		var way := band * R.turned((k - 2) * 26.0)
		Weaver.star(b, Vector3(-0.014, 0.262, 0.0) + band * R.turned((k - 2) * 26.0) * Vector3(0, 0, 0.0) + band * Vector3(sin(deg_to_rad((k - 2) * 26.0)) * 0.173, 0, cos(deg_to_rad((k - 2) * 26.0)) * 0.193), way, 0.026 if k == 2 else 0.018, 4, p.edge, false, 0.36, 0.34, 1.0, 1.25)
	# Pins with drops of starlight over each ear.
	for s: float in [-1.0, 1.0]:
		var at := Vector3(-0.014 + s * 0.186, 0.196, 0.018)
		var face := Basis(Vector3.UP, s * 0.9)
		C.plaque(b, at, face, C.star_line(0.034, 5, 0.5), p.metal, null, 0.008)
		for k in 3:
			var x := (k - 1) * 0.016
			var low := at + face * Vector3(x, -0.05 - 0.022 * (1 - absi(k - 1)), 0.008)
			K.piping(b, [at + face * Vector3(x * 0.6, -0.01, 0.006), low], 0.0024, p.metal, 3)
			C.gem(b, low, face, Vector3(0.012, 0.02, 0.01), p.gem, null, "drop", 5)


static func _telescope(b: Dictionary, p: Dictionary) -> void:
	# Held as a lecturer holds her pointer: up and out over her shoulder.
	var up := P.upright(IDLE, 1) * Basis(Vector3.BACK, 0.5) * Basis(Vector3.RIGHT, 0.32)
	var at := P.fist()
	var brass: Color = G.metal(p.brass)
	var hide := G.satin(p.ink)
	R.lathe(b, at, up, [[0.356, 0.0, G.gem(p.gem)], [0.352, 0.026, G.gem(p.gem)], [0.352, 0.031, p.edge], [0.366, 0.036, p.metal], [0.36, 0.04, p.metal], [0.33, 0.04, p.metal], [0.325, 0.034, brass], [0.18, 0.032, hide], [0.17, 0.036, p.metal], [0.155, 0.036, p.metal], [0.15, 0.027, brass], [0.03, 0.025, brass], [0.024, 0.029, p.metal], [0.008, 0.029, p.metal], [0.004, 0.0195, brass], [-0.1, 0.0185, brass], [-0.106, 0.026, p.metal], [-0.126, 0.026, p.metal], [-0.13, 0.0, p.dark]], 12)
	for k in 3:
		var way := up * Basis(Vector3.UP, TAU * k / 3.0 + 0.4)
		Weaver.star(b, at + way * Vector3(0, 0.25, 0.034), way, 0.02, 5, p.edge, false, 0.45, 0.3)


static func _chart(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1, true) * Basis(Vector3.UP, 0.16) * Basis(Vector3.RIGHT, -0.1)
	var at := P.fist(true) + up * Vector3(0.0, 0.012, 0.03)
	var half := 0.092
	var paper: Color = p.paper
	# The two rollers, the sheet between them bowed a little.
	var long := 0.25
	var line := func(u: float) -> Vector3: return up * Vector3(0.012 * sin(u * 4.0), -long * u, 0.012 + 0.018 * sin(u * PI))
	for f: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		for i in 7:
			var u := i / 6.0
			var mid: Vector3 = at + (line.call(u) as Vector3)
			pts.append([mid - up.x * half, mid - up.x * half * 0.86, mid + up.x * half * 0.86, mid + up.x * half])
			cols.append([p.metal, paper, paper, p.metal])
		C.sheet(b, pts, cols, up.z * f)
	for u: float in [0.0, 1.0]:
		var hub: Vector3 = at + (line.call(u) as Vector3) + up * Vector3(0, 0, -0.004)
		R.lathe(b, hub, up * Basis(Vector3.BACK, PI * 0.5), [[half + 0.026, 0.0, p.metal], [half + 0.018, 0.012, p.edge], [half + 0.006, 0.008, p.metal], [half + 0.004, 0.0145, p.ink], [-half - 0.004, 0.0145, p.ink], [-half - 0.006, 0.008, p.metal], [-half - 0.018, 0.012, p.edge], [-half - 0.026, 0.0, p.metal]], 7)
	# The sky on it: a ring of the year, a constellation inside.
	var on := func(x: float, y: float) -> Vector3: return at + (line.call(0.5 - y / long) as Vector3) + up * Vector3(x, 0, 0.003)
	var hoop := []
	for k in 17:
		var a := TAU * k / 16.0
		hoop.append(on.call(sin(a) * 0.066, cos(a) * 0.066))
	C.strip(b, hoop, up.z, 0.0055, [p.ink, p.ink], {"cols": 1})
	var stars := [Vector2(-0.044, 0.018), Vector2(-0.018, 0.036), Vector2(0.004, 0.008), Vector2(0.034, 0.024), Vector2(0.022, -0.026), Vector2(-0.016, -0.034)]
	C.strip(b, stars.map(func(v: Vector2) -> Vector3: return on.call(v.x, v.y)), up.z, 0.0032, [p.violet, p.violet], {"cols": 1})
	for k in stars.size():
		Weaver.star(b, on.call(stars[k].x, stars[k].y), up, 0.015 if k % 2 == 0 else 0.011, 4, p.metal if k % 2 == 0 else p.ink, false, 0.36, 0.2)
	for y: float in [0.094, -0.094]:
		C.strip(b, [on.call(-0.05, y), on.call(0.05, y)], up.z, 0.007, [p.ink, p.ink], {"cols": 1})
