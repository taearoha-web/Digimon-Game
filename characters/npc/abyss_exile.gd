extends RefCounted
## นาวิน ผู้ลี้ภัยทะเลเงา: a scholar of the drowned court, driven out with the only book he
## could save. Skin the colour of moonlit water, fins where a man has ears, a long coat of
## deep-sea teal worn to rags at its foot, a cape of net and shell, and the light of a small
## pearl lamp at his belt: brother of the merfolk, dressed for dry land.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 0, "body": 0, "npc_paint": {"skin_tone": Color("c4e6ea"), "hair_tint": Color("1f8f9a"), "eye_tint": Color("5ff0dc"), "acc": 0}}
const CLOTH := {"cloth": Color("1f4654"), "sheen": 0.08, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("d8b46a"), "edge": Color("f2dda4"), "cloth": Color("14586c"), "gem": Color("5ff5e0"), "dark": Color("0c3444"), "light": Color("a8fff2"),
	"foam": Color("d9efe6"), "coral": Color("ff7f6e"), "sea": Color("2aa7a4"), "hide": Color("5a4238"), "net": Color("a9b58c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var teal := F.satin(p.cloth)
	var deep := F.satin(p.dark)
	match part:
		"chest":
			G.bodice(b, [p.foam, p.foam, p.foam], {"steps": 2, "n": 14})
			C.robe(b, Vector3.ZERO, I, [Vector4(0.092, 0.084, 0.082, G.CZ), Vector4(0.05, 0.118, 0.11, G.CZ), Vector4(-0.02, 0.13, 0.128, G.CZ), Vector4(-0.13, 0.137, 0.138, G.CZ)], [teal, teal, deep], {"from": 20.0, "to": 340.0, "n": 20, "steps": 3, "trim": p.metal, "band": 0.008})
			G.Gown._collar(b, 0.12, 0.024, 34.0, [teal, F.satin(p.sea)], p.metal, p.dark, {"n": 16, "steps": 2})
			# The shell that clasps it, on a cord of small pearls.
			_shell(b, Vector3(0, 0.044, 0.134), Basis(Vector3.RIGHT, -0.25), 0.05, F.pearl(p.coral), p.edge)
			for k in 9:
				var x := (k - 4) / 4.0
				C.ball(b, Vector3(x * 0.088, 0.058 - 0.052 * (1.0 - x * x), 0.112 + 0.026 * (1.0 - x * x)), 0.0088, F.pearl(p.foam), 5)
			for k in 2:
				C.strip(b, [Vector3(-0.036, -0.04 - 0.045 * k, 0.126), Vector3(0, -0.044 - 0.045 * k, 0.137), Vector3(0.036, -0.04 - 0.045 * k, 0.126)], Vector3(0, 0, 1), 0.011, [p.metal, p.metal], {"cols": 1, "bulge": 0.4})
		"belt":
			_coat(b, p, teal, deep)
		"pauldron":
			G.sleeve(b, side, [[0.034, 0.03], [0.008, 0.07], [-0.06, 0.074], [-0.15, 0.094]], [teal, teal, deep], {"n": 16, "trim": p.metal, "band": 0.01, "lining": F.satin(p.sea)})
			for k in 3:
				G.shoulder(b, side, Vector3(0.1 - 0.012 * k, 0.09, 0.092 - 0.01 * k), [F.scale(p.sea), F.scale(p.cloth)], p.metal, {"up": 0.012 - 0.03 * k, "low": 4.0, "n": 10, "rows": 2, "lean": 0.34 + 0.08 * k})
		"helm":
			_fins(b, p)
		"back":
			_cape(b, p, teal, deep)


## A fluted shell facing +z, [param r] wide.
static func _shell(b: Dictionary, at: Vector3, face: Basis, r: float, color: Color, rim: Color) -> void:
	var ribs := 7
	var pts := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var cols := [PackedColorArray(), PackedColorArray(), PackedColorArray()]
	for k in ribs * 2 + 1:
		var a := lerpf(-1.95, 1.95, k / (ribs * 2.0))
		var high := 1.0 if k % 2 else 0.0
		for q in 3:
			var u: float = [0.0, 0.62, 1.0][q]
			pts[q].append(at + face * Vector3(sin(a) * r * u * 0.92, (cos(a) * u * 0.92 - 0.42) * r, r * (0.1 + 0.34 * sin(PI * minf(u * 0.86 + 0.12, 1.0)) + 0.1 * high * u)))
			cols[q].append(color.darkened(0.25 - 0.1 * q) if high == 0.0 else color.lightened(0.1 * q))
	C.sheet(b, pts, cols, face.z)
	C.ball(b, at + face * Vector3(0, -0.44 * r, r * 0.14), r * 0.2, rim, 6)


## The coat's skirt, worn to rags at the foot, foam showing beneath; the belt, the book and
## the pearl lamp.
static func _coat(b: Dictionary, p: Dictionary, teal: Color, deep: Color) -> void:
	var rags := func(f: float, _a: float) -> float: return absf(sin(f * 21.0)) * 0.55 + absf(sin(f * 47.0 + 1.0)) * 0.45
	G.skirt(b, -0.2, 0.165, [p.foam, p.foam, F.satin(p.sea)], 0.0, {"n": 24, "steps": 2, "cut": rags, "drop": 0.04, "folds": 8.0})
	G.skirt(b, -0.2, 0.205, [teal, teal, deep, deep], 21.0, {"n": 40, "steps": 3, "grow": 0.013, "cut": rags, "drop": 0.075, "bite": 2.0, "trim": p.metal, "band": 0.006, "lining": F.satin(p.sea)})
	# Waves stitched in gold thread along the coat.
	var rows := G.fall(-0.2, 0.205, 0.132, 0.013)
	for turn in 2:
		var line := []
		for k in 25:
			var deg := lerpf(30.0, 330.0, k / 24.0)
			line.append(C.lay(rows, deg, -0.1 - 0.03 * turn + 0.011 * sin(k * PI * 0.5 + turn * 1.6), 0.0, 0.006, 1)[0])
		K.tube(b, line, [0.0042], [p.gem if turn == 0 else p.metal, p.sea if turn == 0 else p.metal], 3)
	G.belt(b, 0.09, 0.017, p.hide, p.metal, 0.027, 0.012)
	# The book in its strap.
	var a := deg_to_rad(52.0)
	var turn := Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.12)
	var at := Vector3(sin(a) * 0.176, 0.0, cos(a) * 0.17 + G.HZ)
	for z: float in [-1.0, 1.0]:
		C.plaque(b, at + turn * Vector3(0, 0, 0.017 * z), turn if z > 0.0 else turn * Basis(Vector3.UP, PI), [Vector2(-0.044, 0.056), Vector2(0.044, 0.056), Vector2(0.044, -0.056), Vector2(-0.044, -0.056)], p.metal, F.satin(p.coral).darkened(0.25), 0.005, 0.86)
	C.robe(b, at, turn, [Vector4(0.052, 0.05, 0.016, 0), Vector4(-0.052, 0.05, 0.016, 0)], [p.foam, p.foam], {"n": 4, "steps": 1})
	_shell(b, at + turn * Vector3(0, -0.002, 0.022), turn, 0.024, F.pearl(p.foam), p.edge)
	C.strip(b, [at + turn * Vector3(0, 0.05, 0.022), at + turn * Vector3(0, 0.076, 0.0), Vector3(sin(a) * 0.15, 0.092, cos(a) * 0.145 + G.HZ)], turn.z, 0.018, [p.hide, p.hide], {"cols": 1})
	# The lamp: a pearl alight in a cage of gold.
	G.lantern(b, Vector3(-0.142, 0.088, 0.108), Basis(Vector3.UP, -0.6), 0.082, p.metal, p.gem, false)
	Tailor.turn(b, Vector3(-0.142, 0.007, 0.108), I, [Vector2(0, 0.021), Vector2(0.017, 0.012), Vector2(0.021, 0), Vector2(0.017, -0.012), Vector2(0, -0.021)], [Color.WHITE, p.light, p.light, p.gem, p.gem], 7, true)


## Fins for ears, a comb of coral in the hair, a scholar's round glass on one eye.
static func _fins(b: Dictionary, p: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var ribs := []
		for k in 5:
			var t := lerpf(1.15, -0.5, k / 4.0)
			ribs.append([Vector3(s * cos(t) * 0.86, sin(t) * 0.92, -0.42).normalized(), [0.12, 0.15, 0.146, 0.118, 0.08][k]])
		Drake.web(b, Vector3(s * 0.142, 0.07, -0.006), Vector3(-s * 0.3, 0.0, 1.0).normalized(), ribs, F.satin(p.sea), p.coral, p.gem, {"sag": 0.24, "r": 0.0055, "claw": 0.08, "band": 0.2})
	# The coral comb, up on the left.
	var root := Vector3(0.112, 0.268, 0.066)
	for q: Array in [[Vector3(0.03, 0.09, 0.01), 0.011], [Vector3(0.074, 0.066, 0.02), 0.0095], [Vector3(-0.022, 0.066, 0.022), 0.009]]:
		var tip: Vector3 = root + q[0]
		G.bough(b, [root, root.lerp(tip, 0.55) + Vector3(0.008, 0, 0.004), tip], q[1], 0.0045, [p.coral, (p.coral as Color).lightened(0.25)], 2, 5)
		G.bough(b, [root.lerp(tip, 0.6), root.lerp(tip, 0.75) + Vector3(-0.022, 0.012, 0.006)], 0.006, 0.0035, [p.coral, (p.coral as Color).lightened(0.25)], 1, 4)
	_shell(b, root + Vector3(0.002, -0.004, 0.018), Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, -0.4), 0.036, F.pearl(p.foam), p.edge)
	# The eyeglass on its chain.
	C.hoop(b, Vector3(0.05, 0.088, 0.128), Basis(Vector3.UP, 0.18), 0.037, 0.0048, p.metal, 0.0, 360.0, 16)
	K.tube(b, Tailor.curve([Vector3(0.086, 0.076, 0.122), Vector3(0.118, 0.02, 0.092), Vector3(0.13, 0.036, 0.03)], 2), [0.0032], [p.edge, p.metal], 3)


## The cape: a fishing net over dark water, hung with shells and floats.
static func _cape(b: Dictionary, p: Dictionary, teal: Color, deep: Color) -> void:
	var rags := func(f: float, _a: float) -> float: return absf(sin(f * 17.0 + 0.6)) * 0.6 + absf(sin(f * 39.0)) * 0.4
	G.cloak(b, -0.3, 0.21, [F.satin(p.sea), teal, deep], null, F.satin(p.sea), {"half": 78.0, "n": 30, "steps": 4, "cut": rags, "drop": 0.09, "bite": 2.0})
	var rows := G.cloak_rows(-0.3, 0.21)
	var spot := func(u: float, v: float) -> Vector3: return C.lay(rows, 180.0 + u * 74.0, 0.07 - 0.25 * v, 0.0, 0.008 + 0.012 * v, 1)[0]
	for way: float in [-1.0, 1.0]:
		for k in 7:
			var from := -1.0 + k / 3.0
			var line := []
			for j in 7:
				var u := from + way * j / 6.0 * 0.85
				if absf(u) <= 1.02:
					line.append(spot.call(u, j / 6.0))
			if line.size() > 2:
				K.tube(b, line, [0.0042], [p.net, p.net], 3)
	for k in 5:
		var at: Vector3 = spot.call(-0.8 + 0.4 * k, 1.0 + 0.06 * (k % 2))
		if k % 2 == 0:
			C.ball(b, at, 0.021, p.coral, 7)
		else:
			_shell(b, at, Basis(Vector3.UP, atan2(at.x, at.z)), 0.042, F.pearl(p.foam), p.edge)
