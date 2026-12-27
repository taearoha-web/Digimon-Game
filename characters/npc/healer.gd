extends RefCounted
## ซิสเตอร์เมตตา: the gentle sister who heals for nothing. A white habit under a round cape of
## sky blue, a long sky panel with the gold star of mercy on it, a white veil held by a band
## with a small halo standing on it; an open prayer book, and a staff on which one white
## lily shines.
const P := preload("res://characters/npc/kit_plaza.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const G := preload("res://characters/regalia/gear_finish.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": 0, "hair_tint": Color("ffcdb4"), "eye_tint": Color("4fa4e8"), "acc": 0}}
const CLOTH := {"cloth": Color("f4f8ff"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 0.98
const IDLE := "Unarmed_Idle"
const PALETTE := {"metal": Color("f4c451"), "edge": Color("fff0c0"), "cloth": Color("ffffff"), "gem": Color("5cc4ff"), "dark": Color("3f86c8"), "light": Color("fff6d8"),
	"sky": Color("8fd0f8"), "leaf": Color("8fd08a"), "blush": Color("ffd4e2"), "shade": Color("cfdcf2")}
const PARTS := ["chest", "belt", "pauldron", "helm", "held_r", "held_l"]
const MOTIF := "priest"


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	P.cut_to_body(b)
	match part:
		"chest": _chest(b, p)
		"belt": _habit(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _veil(b, p)
		"held_r": _staff(b, p)
		"held_l": _prayer_book(b, p)


## The star of mercy: a cross of four long rays, four short between them, a blue stone.
static func _star(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, r: float) -> void:
	Weaver.star(b, at, basis, r * 0.62, 8, p.metal, false, 0.34, 0.26, 1.62, 1.0)
	C.gem(b, at + basis.z * r * 0.12, basis, Vector3(r * 0.42, r * 0.42, r * 0.2), p.gem, p.edge)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	var white := G.satin(p.cloth)
	var sky := G.satin(p.sky)
	P.robe(b, Vector3.ZERO, I, [Vector4(0.14, 0.076, 0.07, 0.0), Vector4(0.07, 0.15, 0.098, 0.004), Vector4(-0.04, 0.126, 0.1, 0.002), Vector4(-0.15, 0.13, 0.104, -0.006)], [white, white], {"n": 20, "steps": 3})
	# The cape: round, to the elbows behind, parted a little under the brooch.
	P.robe(b, Vector3.ZERO, I, [Vector4(0.142, 0.082, 0.078, -0.002), Vector4(0.11, 0.128, 0.1, 0.0), Vector4(0.06, 0.18, 0.122, 0.002), Vector4(-0.02, 0.205, 0.142, 0.0)], [sky, sky, sky], {"from": 7.0, "to": 353.0, "n": 30, "steps": 4, "folds": 7.0, "deep": 0.03, "trim": p.metal, "band": 0.007, "side": 0.007, "line": [white, 0.016], "cut": func(_f: float, a: float) -> float: return 0.5 - 0.5 * cos(a), "drop": 0.045})
	# A white collar with rounded points.
	P.robe(b, Vector3(0, 0.002, 0), I, [Vector4(0.146, 0.076, 0.072, 0.0), Vector4(0.13, 0.108, 0.094, 0.002), Vector4(0.1, 0.142, 0.112, 0.004)], [white, white], {"from": 5.0, "to": 355.0, "n": 20, "steps": 2, "trim": p.metal, "band": 0.004, "side": 0.004, "cut": "tails", "drop": 0.03})
	_star(b, p, Vector3(0, 0.086, 0.118), Basis(Vector3.RIGHT, -0.35), 0.036)
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(Vector3(s * 0.012, 0.072, 0.118), Basis(Vector3.BACK, s * 0.12), 0.13, 0.02, s * 0.01, 4), Vector3(0, 0.1, 1), 0.02, [white, white], {"trim": p.metal, "edge": 0.003, "end": "point", "tip": 0.014, "cols": 2})


static func _habit(b: Dictionary, p: Dictionary) -> void:
	var white := G.satin(p.cloth)
	var sky := G.satin(p.sky)
	var rows := [Vector4(0.14, 0.126, 0.1, -0.004), Vector4(0.04, 0.146, 0.122, 0.0), Vector4(-0.08, 0.182, 0.168, 0.008), Vector4(-0.236, 0.222, 0.206, 0.004)]
	P.robe(b, Vector3.ZERO, I, rows, [white, white, white.darkened(0.03)], {"n": 40, "steps": 4, "folds": 10.0, "deep": 0.05, "trim": p.metal, "band": 0.009, "line": [sky, 0.03]})
	# The panel before and behind, the star of mercy on it.
	for deg: float in [0.0, 180.0]:
		var line := C.lay(rows, deg, 0.13, 0.31, 0.017, 6)
		C.strip(b, line, Basis(Vector3.UP, deg_to_rad(deg)) * Vector3(0, 0.25, 1), func(u: float) -> float: return lerpf(0.084, 0.122, u), [sky, sky], {"trim": p.metal, "edge": 0.006, "bulge": 0.05, "end": "point", "tip": 0.024, "cols": 4, "weave": 0.01})
	_star(b, p, Vector3(0, -0.12, 0.214), Basis(Vector3.RIGHT, -0.25), 0.056)
	# A cord of gold, tied at her side.
	C.circlet(b, Vector3(0, 0.116, -0.005), I, Vector2(0.137, 0.111), 0.011, p.metal, white, 24)
	for k in 2:
		var from := Vector3(-0.086, 0.106, 0.1)
		var to := from + Vector3(-0.012 - 0.022 * k, -0.11 - 0.036 * k, 0.034)
		K.piping(b, [from, (from + to) * 0.5 + Vector3(-0.004, 0, 0.012), to], 0.005, p.metal, 4)
		C.tassel(b, to, Basis(Vector3.RIGHT, -0.15), 0.042, sky, p.metal)
	C.ball(b, Vector3(-0.086, 0.11, 0.102), 0.014, p.metal, 7)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var white := G.satin(p.cloth)
	P.robe(b, Vector3(side * 0.004, 0, 0), P.arm(side, 0.4), [Vector4(0.05, 0.028, 0.03, 0), Vector4(0.016, 0.046, 0.048, 0), Vector4(-0.06, 0.053, 0.056, 0.006), Vector4(-0.13, 0.084, 0.092, 0.022)], [white, white], {"n": 18, "steps": 4, "trim": p.metal, "band": 0.006, "line": [G.satin(p.sky), 0.022], "lining": p.shade, "inset": 0.008, "cut": "back", "drop": 0.03})


static func _veil(b: Dictionary, p: Dictionary) -> void:
	var white := G.satin(p.cloth)
	var t := Basis(Vector3.RIGHT, deg_to_rad(-13.0))
	var at := Vector3(-0.012, 0.2, -0.03)
	# The cap over her hair, then the long fall behind.
	P.soft_hat(b, at, t, [[Vector3(0, 0.146, -0.012), 0.004, 0.0, white], [Vector3(0, 0.14, -0.012), 0.07, 0.0, white], [Vector3(0, 0.108, -0.006), 0.142, 0.0, white], [Vector3(0, 0.06, 0), 0.186, 0.0, white], [Vector3(0, 0.0, 0), 0.204, 0.0, white]], 22, 0.9)
	P.robe(b, at, t, [Vector4(0.012, 0.204, 0.186, 0.0), Vector4(-0.1, 0.226, 0.206, -0.024), Vector4(-0.3, 0.226, 0.206, -0.075), Vector4(-0.46, 0.252, 0.236, -0.125)], [white, white, white], {"from": 68.0, "to": 292.0, "n": 26, "steps": 4, "folds": 7.0, "deep": 0.045, "trim": p.metal, "band": 0.007, "side": 0.007, "line": [G.satin(p.sky), 0.02], "lining": p.shade, "cut": "back", "drop": 0.05})
	P.robe(b, at + t * Vector3(0, 0.004, 0), t, [Vector4(0.022, 0.21, 0.192, 0), Vector4(0.0, 0.217, 0.199, 0), Vector4(-0.022, 0.213, 0.195, 0)], [G.satin(p.sky), G.satin(p.sky)], {"n": 26, "steps": 2, "trim": p.metal, "band": 0.005})
	C.circlet(b, at + t * Vector3(0, 0.028, 0), t, Vector2(0.208, 0.19), 0.005, p.metal, null, 26)
	_star(b, p, at + t * Vector3(0, 0.022, 0.206), t, 0.048)
	# The halo: a slim ring of gold standing behind the veil, a star on its crown.
	var hub := at + t * Vector3(0, 0.1, -0.15)
	var back := Basis(Vector3.RIGHT, -0.16)
	R.ring(b, hub, back, 0.212, 0.013, 0.008, p.metal, p.edge, true, 24, -128.0, 128.0)
	Weaver.star(b, hub + back * Vector3(0, 0.234, 0), back, 0.042, 8, p.edge, false, 0.4, 0.3, 1.5)
	for k in 6:
		C.ball(b, hub + back * R.spun([-84.0, -56.0, -28.0, 28.0, 56.0, 84.0][k]) * Vector3(0, 0.224, 0), 0.0125, p.light, 5)
	# Forget-me-nots tucked in the band over her ear.
	for q in [[52.0, 0.034, 0.034], [64.0, 0.012, 0.028], [41.0, 0.004, 0.024]]:
		B.blossom(b, at + t * R.turned(q[0]) * Vector3(0, q[1], 0.222), t * R.turned(q[0]), q[2], [p.blush, p.cloth], p.metal, {"small": true})


static func _staff(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1) * Basis(Vector3.BACK, 0.1)
	var at := P.fist()
	var wood := G.pearl(Color("fbf6ee"))
	var shaft := Tailor.curve([at + up * Vector3(0, -0.42, 0), at + up * Vector3(0.004, -0.1, 0), at + up * Vector3(-0.004, 0.2, 0), at + up * Vector3(0.006, 0.37, 0)], 2)
	R.tube(b, shaft, [0.0095, 0.011, 0.012, 0.012, 0.0125, 0.0125, 0.012], [wood, wood], 7)
	for y: float in [-0.4, -0.05, 0.08, 0.33]:
		R.band(b, at + up * Vector3(0, y, 0), up, Vector2(0.012, 0.012), [[0.014, 0.0], [0.0, 0.007], [-0.014, 0.0]], [p.metal, p.edge, p.metal], 8)
	# The lily: six long petals opening round a light, on two leaves.
	var bud := at + up * Vector3(0.006, 0.37, 0)
	var nod := up * Basis(Vector3.RIGHT, 0.5)
	for k in 6:
		var way := nod * Basis(Vector3.UP, TAU * k / 6.0)
		var low := k % 2 == 0
		C.petal(b, bud + way * Vector3(0, 0, 0.008), way * Basis(Vector3.RIGHT, 0.85 if low else 0.6), 0.14 if low else 0.146, 0.084, "leaf", [p.blush, p.cloth, p.cloth], p.light, {"rows": 4, "bulge": -0.16, "curl": 0.04, "edge": 0.005, "glow": true})
	R.ball(b, bud + nod * Vector3(0, 0.05, 0), 0.03, [p.light, Color("ffe27a")], 8, 5, nod, 1.3, true)
	for k in 5:
		var way := nod * Basis(Vector3.UP, TAU * k / 5.0) * Basis(Vector3.RIGHT, 0.4)
		R.ball(b, bud + way * Vector3(0, 0.1, 0), 0.0085, [Color("ffd24a")], 5, 3, I, 1.0, true)
	for s: float in [-1.0, 1.0]:
		P.leaf(b, at + up * Vector3(0, 0.27, 0), up * Basis(Vector3.BACK, s * 0.75), 0.13, 0.044, [p.leaf, (p.leaf as Color).lightened(0.25)], p.edge, 0.02, -s * 0.03)
	for s: float in [-1.0, 1.0]:
		C.strip(b, [at + up * Vector3(0, 0.33, 0.012), at + up * Vector3(s * 0.03, 0.27, 0.03), at + up * Vector3(s * 0.034, 0.2, 0.026), at + up * Vector3(s * 0.05, 0.13, 0.034)], up.z, func(u: float) -> float: return 0.016 + 0.012 * u, [G.satin(p.sky), G.satin(p.sky)], {"end": "swallow", "tip": 0.012, "bulge": 0.1})


static func _prayer_book(b: Dictionary, p: Dictionary) -> void:
	var up := P.upright(IDLE, 1, true) * Basis(Vector3.UP, -0.2) * Basis(Vector3.RIGHT, 0.42)
	var at := P.fist(true) + up * Vector3(-0.03, 0.05, 0.02)
	P.open_book(b, at, up, 0.092, 0.13, G.satin(p.dark), p.metal, Color("fffaf0"), Color("8aa6c8"))
	C.strip(b, [at + up * Vector3(0.004, 0.018, -0.06), at + up * Vector3(0.004, 0.02, 0.03), at + up * Vector3(0.006, 0.012, 0.078), at + up * Vector3(0.012, -0.03, 0.084)], [up.y, up.y, up.z], 0.013, [p.gem, p.gem], {"bulge": 0.1, "end": "swallow", "tip": 0.008})
