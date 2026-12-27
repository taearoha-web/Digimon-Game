extends RefCounted
## ผู้เฝ้าเขาวงกต: the masked harlequin of the labyrinth, in lozenges of rose, black and
## gold. A ruff, a half mask, a little hat worn askew between her buns, a staff that winds up
## into a spiral, and the ball of golden thread that finds the way out.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 1, "body": 3, "npc_paint": {"skin_tone": 0, "hair_tint": Color("c45a8e"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("b06b42"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("f0bb4c"), "edge": Color("ffe39a"), "cloth": Color("e23d78"), "gem": Color("ff5fa0"), "dark": Color("241a2e"), "light": Color("ffd76a"),
	"cream": Color("fff3e2"), "deep": Color("a81f56")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "held_r", "held_l"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var rose := F.satin(p.cloth)
	var black := F.satin(p.dark)
	var tones := [rose, black, p.metal]
	match part:
		"chest":
			C.robe(b, Vector3.ZERO, I, [Vector4(0.094, 0.066, 0.064, G.CZ), Vector4(0.05, 0.1, 0.092, G.CZ), Vector4(-0.13, 0.118, 0.118, G.CZ)], [black, black], {"n": 10, "steps": 1})
			var rows := [Vector4(0.094, 0.072, 0.07, G.CZ), Vector4(0.05, 0.108, 0.1, G.CZ), Vector4(-0.02, 0.12, 0.116, G.CZ), Vector4(-0.13, 0.128, 0.128, G.CZ)]
			G.lozenges(b, G.on_robe(rows, 0.086, -0.13, 0.0, 360.0, 0.009), 9, 5, tones)
			# The ruff: two whorls of pleats, gold at the hem.
			for k in 2:
				C.ring(b, Vector3(0, 0.1 - 0.014 * k, -0.01), I, 0.0, Vector2(0.074, 0.07), [15, 13][k], [0.07, 0.092][k], 0.05, "round", [p.cream, p.cream], p.metal, [-1.0, -1.4][k], -180.0, 180.0, {"rows": 2, "cols": 1})
			C.ball(b, Vector3(0, 0.05, 0.16), 0.02, p.metal, 7)
		"belt":
			# A bell of a skirt cut in points, a gold bell on each, black tulle beneath.
			G.skirt(b, -0.115, 0.175, [black, black], 0.0, {"n": 18, "steps": 2, "cut": "points", "teeth": 9.0, "drop": 0.03})
			var rows := [Vector4(0.13, 0.12, 0.114, G.HZ), Vector4(0.06, 0.16, 0.154, G.HZ), Vector4(-0.03, 0.21, 0.205, G.HZ), Vector4(-0.075, 0.228, 0.224, G.HZ)]
			G.lozenges(b, G.on_robe(rows, 0.13, -0.075, 0.0, 360.0, 0.0), 9, 4, tones)
			for k in 9:
				var spot: Vector3 = C.lay(rows, 40.0 * (k + 0.0), -0.075, 0.0, 0.004, 1)[0]
				C.ball(b, spot + Vector3(0, -0.012, 0), 0.0135, p.metal, 6)
			G.belt(b, 0.112, 0.014, p.dark, p.metal, 0.0, 0.004)
			C.gem(b, Vector3(0, 0.11, 0.126), I, Vector3(0.034, 0.042, 0.018), p.gem, p.metal, "diamond", 6)
		"pauldron":
			# One sleeve rose, the other black: a harlequin's halves.
			var one: Color = rose if side > 0.0 else black
			var two: Color = black if side > 0.0 else rose
			var line := [[0.036, 0.03], [0.012, 0.074], [-0.035, 0.092], [-0.085, 0.074], [-0.1, 0.05]]
			G.sleeve(b, side, line, [one, one], {"n": 14, "steps": 1})
			G.lozenges(b, G.on_sleeve(side, line, 0.02, -0.088, 0.004), 5, 2, [p.metal, two])
			G.sleeve(b, side, [[-0.092, 0.05], [-0.1, 0.066], [-0.118, 0.084]], [p.cream, p.cream], {"n": 14, "steps": 1, "trim": p.metal, "band": 0.007, "folds": 7.0, "deep": 0.12})
		"helm":
			_head(b, p, rose, black)
		"boots":
			# Stockings of one colour each, a crown of points and a bell at the knee.
			var one: Color = black if side > 0.0 else rose
			G.cuff(b, 0.0, -0.09, 0.055, [one, one], null)
			G.cuff(b, -0.03, 0.03, 0.062, [p.metal, one], p.metal, {"cut": "points", "teeth": 6.0, "drop": -0.02, "n": 18})
			C.ball(b, Vector3(0, 0.03, 0.07), 0.016, p.metal, 6)
		"held_r":
			_staff(b, p, rose)
		"held_l":
			_thread(b, p)


static func _head(b: Dictionary, p: Dictionary, rose: Color, black: Color) -> void:
	# The half mask: rose on one side, black on the other, gold round the eyes.
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, s * 0.34) * Basis(Vector3.RIGHT, -0.04)
		var at := Vector3(s * 0.062, 0.094, 0.128)
		var inner: PackedVector3Array = []
		var outer: PackedVector3Array = []
		var rim: PackedVector3Array = []
		var tone: Color = rose if s > 0.0 else black
		var shape := [Vector2(0.0, 0.052), Vector2(0.034, 0.058), Vector2(0.07, 0.072), Vector2(0.104, 0.088), Vector2(0.09, 0.03), Vector2(0.076, -0.012), Vector2(0.044, -0.046), Vector2(0.006, -0.05), Vector2(-0.032, -0.038), Vector2(-0.056, -0.012), Vector2(-0.056, 0.026), Vector2(-0.034, 0.044), Vector2(0.0, 0.052)]
		var eye := [Vector2(0.0, 0.03), Vector2(0.018, 0.031), Vector2(0.034, 0.03), Vector2(0.044, 0.024), Vector2(0.043, 0.006), Vector2(0.036, -0.012), Vector2(0.018, -0.026), Vector2(0.0, -0.028), Vector2(-0.02, -0.022), Vector2(-0.032, -0.006), Vector2(-0.03, 0.012), Vector2(-0.016, 0.026), Vector2(0.0, 0.03)]
		for k in shape.size():
			var q: Vector2 = shape[k]
			var e: Vector2 = eye[k]
			outer.append(at + turn * Vector3(q.x * s, q.y, -0.10 * maxf(q.x, 0.0) - q.y * q.y * 1.5))
			inner.append(at + turn * Vector3(e.x * s, e.y, 0.006))
			rim.append(at + turn * Vector3(e.x * 1.16 * s, e.y * 1.18, 0.009))
		var paint := func(c: Color) -> PackedColorArray:
			var out: PackedColorArray = []
			out.resize(shape.size())
			out.fill(c)
			return out
		C.sheet(b, [inner, rim], [paint.call(p.metal), paint.call(p.edge)], turn.z)
		C.sheet(b, [rim, outer], [paint.call(tone), paint.call(tone)], turn.z)
		K.piping(b, Array(outer), 0.004, p.metal, 4)
		# A lozenge of tears on the cheek, a feather of gold at the temple.
		C.plaque(b, at + turn * Vector3(s * 0.02, -0.064, 0.0), turn, C.star_line(0.013, 2, 0.6), p.metal, null, 0.004)
	# The hat, askew: a small cone rolled like a snail's shell, bells and a band of rose.
	var lean := Basis(Vector3.BACK, 0.34) * Basis(Vector3.RIGHT, -0.1)
	var at := Vector3(-0.058, 0.3, 0.03)
	C.turn(b, at, lean, [Vector2(0.0, 0.112), Vector2(0.066, 0.108), Vector2(0.074, 0.1), Vector2(0.058, 0.03), Vector2(0.058, 0.0)], [black, black, p.metal, black, black], 12)
	C.brim(b, at, lean, Vector2(0.058, 0.058), func(_a: float) -> float: return 0.05, func(a: float) -> float: return 0.02 * absf(sin(a)), black, rose, p.metal, 14)
	C.turn(b, at, lean, [Vector2(0.0615, 0.034), Vector2(0.061, 0.006)], [rose, rose], 12)
	C.gem(b, at + lean * Vector3(0, 0.024, 0.062), lean, Vector3(0.026, 0.032, 0.014), p.light, p.metal, "diamond", 6)
	for k in 3:
		C.petal(b, at + lean * Vector3(0.05, 0.02, -0.01), lean * Basis(Vector3.BACK, -0.5 - 0.35 * k), 0.13 - 0.02 * k, 0.04, "leaf", [[rose, rose.lightened(0.2)], [p.metal, p.edge], [black, black.lightened(0.2)]][k], null, {"rows": 3, "sway": 0.02, "both": true})


## The staff: black and rose winding round each other, up into a golden spiral.
static func _staff(b: Dictionary, p: Dictionary, rose: Color) -> void:
	var h := G.hand(1, "Idle", -1.0)
	var foot := Vector3(-0.02, -0.35, 0.03)
	var neck := Vector3(-0.03, 0.36, 0.05)
	G.bough(b, [h * foot, h * neck], 0.014, 0.014, [p.dark, p.dark], 1, 6)
	var wind := []
	for k in 25:
		var u := k / 24.0
		var a := u * TAU * 4.0
		wind.append(h * (foot.lerp(neck, u) + Vector3(sin(a), 0, cos(a)) * 0.0135))
	K.tube(b, wind, [0.0075], [rose, rose], 3)
	# The spiral itself: the maze seen from above.
	var coil := []
	var hub := neck + Vector3(-0.012, 0.15, 0.0)
	for k in 34:
		var u := k / 33.0
		var a := -PI * 0.5 - u * TAU * 2.3
		var r := lerpf(0.136, 0.014, pow(u, 0.85))
		coil.append(h * (hub + Vector3(cos(a) * r, sin(a) * r, 0.0)))
	var thick := []
	for k in 34:
		thick.append(lerpf(0.0155, 0.007, k / 33.0))
	K.tube(b, coil, thick, [p.metal, p.edge, p.metal], 5)
	C.ball(b, h * hub, 0.024, p.gem, 8)
	C.turn(b, h * neck, h.basis, [Vector2(0.0, 0.03), Vector2(0.024, 0.02), Vector2(0.03, 0.0), Vector2(0.024, -0.02), Vector2(0.014, -0.03)], [p.metal, p.edge, p.metal, p.metal, p.metal], 8)
	C.turn(b, h * foot, h.basis, [Vector2(0.02, 0.02), Vector2(0.02, 0.0), Vector2(0.0, -0.016)], [p.metal, p.metal, p.metal], 6)
	for s: float in [-1.0, 1.0]:
		C.strip(b, [h * (neck + Vector3(0, -0.02, 0.014)), h * (neck + Vector3(s * 0.05, -0.08, 0.03)), h * (neck + Vector3(s * 0.04, -0.19, 0.03))], h.basis.z, 0.024, [rose, rose], {"cols": 1, "end": "swallow", "tip": 0.02})


## The ball of golden thread in the open hand, its end running away down to the ground.
static func _thread(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(1, "Idle", 1.0)
	var at := Vector3(0.018, -0.03, 0.03)
	C.ball(b, h * at, 0.056, (p.metal as Color).darkened(0.1), 10)
	for k in 6:
		C.hoop(b, h * at, h.basis * Basis(Vector3(1, 0.4 * (k % 3), 0.7 * (k % 2)).normalized(), 0.55 * k), 0.056, 0.0065, [p.edge, p.light, p.metal][k % 3], 0.0, 360.0, 14)
	var line := []
	for k in 9:
		var u := k / 8.0
		line.append(h * (at + Vector3(0.05 + 0.03 * sin(u * 7.0), -0.02 - 0.3 * u, 0.02 + 0.04 * u + 0.02 * cos(u * 6.0))))
	K.tube(b, line, [0.0045], [p.light, p.light], 3, {"glow": true})
