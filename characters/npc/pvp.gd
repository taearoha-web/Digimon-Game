extends RefCounted
## ผู้จัดการลีกจัดอันดับ: the sharp young lady who runs the ranked league. A black blazer
## dress piped in gold, a white collar and a wine-red tie, rank medals over her heart, a cord
## on her shoulder, golden laurel in her hair, and the season's cup in her hand.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 1, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": 0, "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("d6c4c0"), "sheen": 0.0, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("f0b83a"), "edge": Color("ffe28c"), "cloth": Color("25222f"), "gem": Color("5fc8ff"), "dark": Color("15131d"), "light": Color("fff0b8"),
	"cream": Color("fdf8ee"), "wine": Color("b01e3a"), "silver": Color("d5dcea"), "bronze": Color("c98048")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var black := F.satin(p.cloth)
	var dark := F.satin(p.dark)
	match part:
		"chest":
			_blazer(b, p, black, dark)
		"belt":
			_skirt(b, p, black, dark)
		"pauldron":
			G.sleeve(b, side, [[0.036, 0.03], [0.014, 0.07], [-0.04, 0.078], [-0.12, 0.066], [-0.15, 0.064]], [black, black], {"n": 14, "steps": 2, "trim": p.metal, "band": 0.01})
			# An epaulette: a golden board, its fringe over the arm.
			G.shoulder(b, side, Vector3(0.086, 0.074, 0.074), [p.metal, p.metal, (p.metal as Color).darkened(0.12)], p.edge, {"up": 0.022, "low": 18.0, "lon": 90.0, "n": 12, "rows": 2})
			for k in 9:
				var a := deg_to_rad(-76.0 + 19.0 * k)
				var out := Vector3(side * cos(a) * 0.09, 0, sin(a) * 0.08)
				C.strip(b, [Vector3(side * 0.012, 0.038, -0.016) + out * 0.98, Vector3(side * 0.012, 0.016, -0.016) + out * 1.08, Vector3(side * 0.012, -0.024, -0.016) + out * 1.06], out.normalized(), 0.018, [p.edge, p.metal], {"cols": 1, "bulge": 0.5})
		"helm":
			_laurel(b, p)
		"boots":
			G.cuff(b, 0.034, -0.1, 0.05, [black, black], null)
			G.cuff(b, 0.044, 0.012, 0.059, [black, black], p.metal, {"steps": 1, "cut": "front", "drop": 0.02})
			C.ball(b, Vector3(0, 0.014, 0.068), 0.011, p.metal, 6)
		"held_r":
			_cup(b, p)


static func _blazer(b: Dictionary, p: Dictionary, black: Color, dark: Color) -> void:
	G.bodice(b, [p.cream, p.cream], {"n": 12, "steps": 2})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.094, 0.082, 0.08, G.CZ), Vector4(0.05, 0.116, 0.108, G.CZ), Vector4(-0.02, 0.126, 0.124, G.CZ), Vector4(-0.13, 0.132, 0.134, G.CZ)], [black, black, black], {"from": 5.0, "to": 355.0, "n": 22, "steps": 3})
	# The shirt in the opening, its tie, the lapels folded back over it.
	C.strip(b, [Vector3(0, 0.1, 0.07), Vector3(0, 0.05, 0.112), Vector3(0, -0.03, 0.126)], Vector3(0, 0.2, 1), func(u: float) -> float: return lerpf(0.09, 0.012, u), [p.cream, p.cream], {"cols": 2})
	C.strip(b, [Vector3(0, 0.084, 0.098), Vector3(0, 0.04, 0.128), Vector3(0, -0.03, 0.138), Vector3(0, -0.056, 0.138)], Vector3(0, 0.2, 1), func(u: float) -> float: return lerpf(0.018, 0.036, u), [p.wine, p.wine, (p.wine as Color).lightened(0.1)], {"end": "point", "tip": 0.018, "bulge": 0.3})
	C.ball(b, Vector3(0, 0.084, 0.102), 0.015, p.wine, 6)
	for s: float in [-1.0, 1.0]:
		C.strip(b, Tailor.curve([Vector3(s * 0.014, 0.12, -0.082), Vector3(s * 0.074, 0.116, -0.03), Vector3(s * 0.078, 0.09, 0.05), Vector3(s * 0.058, 0.04, 0.114), Vector3(s * 0.008, -0.052, 0.134)], 2), Tailor.curve([Vector3(0, 0.4, -1), Vector3(s, 0.6, 0), Vector3(s * 0.7, 0.5, 0.8), Vector3(s * 0.3, 0.2, 1), Vector3(0, 0, 1)], 2), func(u: float) -> float: return lerpf(0.03, 0.05, sin(PI * minf(u * 1.1, 1.0))), [dark, dark], {"trim": p.metal, "edge": 0.0055, "bulge": 0.12})
		C.petal(b, Vector3(s * 0.03, 0.108, 0.082), C.down(Basis(Vector3.UP, s * 0.3) * Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, s * 0.5)), 0.056, 0.056, "leaf", [p.cream, p.cream], null, {"rows": 2, "bulge": 0.1})
		for k in 2:
			C.ball(b, Vector3(s * 0.036, -0.066 - 0.036 * k, 0.13), 0.0095, p.metal, 6)
	# The rank medals, gold, silver and bronze, each on its ribbon.
	for k in 3:
		var x := 0.062 + 0.03 * k
		var face := Basis(Vector3.UP, 0.4 + 0.16 * k)
		var at := Vector3(x, 0.006 - 0.004 * k, 0.118 - 0.017 * k)
		C.strip(b, [at + face * Vector3(0, 0.03, 0.002), at + face * Vector3(0, 0.0, 0.006)], face.z, 0.021, [[p.wine, p.gem, p.cream][k]], {"cols": 1})
		C.plaque(b, at + face * Vector3(0, -0.014, 0.006), face, C.star_line(0.02, 8, 0.82), [p.metal, p.silver, p.bronze][k], null, 0.006, 0.6)
	# The gold cord from her right shoulder.
	for k in 2:
		var cord := Tailor.curve([Vector3(-0.108, 0.07, 0.03), Vector3(-0.1, 0.0 - 0.02 * k, 0.106), Vector3(-0.066, -0.014 - 0.024 * k, 0.13), Vector3(-0.042, 0.03, 0.128)], 3)
		K.tube(b, cord, [0.0055], [p.edge, p.metal], 4)


static func _skirt(b: Dictionary, p: Dictionary, black: Color, dark: Color) -> void:
	# A pleated skirt with a golden line, a white one a hand's breadth below, the coat's tails.
	G.skirt(b, -0.135, 0.19, [p.cream, p.cream], 0.0, {"n": 26, "steps": 1, "folds": 13.0, "deep": 0.05})
	G.skirt(b, -0.115, 0.2, [black, black, black], 0.0, {"n": 39, "steps": 2, "folds": 13.0, "deep": 0.07, "line": [p.metal, 0.02], "grow": 0.004})
	for q: Array in [[24.0, 172.0], [188.0, 336.0]]:
		var mid: float = (float(q[0]) + float(q[1])) * 0.5
		G.skirt(b, -0.12, 0.215, [black, black, dark], 0.0, {"from": q[0], "to": q[1], "n": 12, "steps": 3, "folds": 0.0, "grow": 0.014, "trim": p.metal, "band": 0.009, "lining": p.wine, "cut": func(f: float, _a: float) -> float: return smoothstep(0.0, 1.0, f if mid < 180.0 else 1.0 - f), "drop": 0.09})
	G.belt(b, 0.1, 0.014, p.wine, p.metal, 0.0, 0.004)
	C.plaque(b, Vector3(0, 0.1, 0.124), I, C.shield_line(0.056, 0.064), p.metal, p.wine, 0.009, 0.72)
	C.plaque(b, Vector3(0, 0.1, 0.13), I, C.star_line(0.017, 5, 0.46), p.edge, null, 0.006, 0.5)


## Golden laurel over the ears, meeting in a stone above the brow.
static func _laurel(b: Dictionary, p: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var stem := []
		for k in 8:
			var a := s * deg_to_rad(12.0 + 17.0 * k)
			var at := Vector3(sin(a) * 0.196, 0.226 - 0.016 * k, cos(a) * 0.182 - 0.012)
			stem.append(at)
			var out := Vector3(sin(a), 0.1, cos(a)).normalized()
			var way := Vector3(cos(a) * s, 0.0, -sin(a) * s) * -1.0
			for up: float in [-1.0, 1.0]:
				var y := (way * 0.9 + Vector3(0, up * 0.75 + 0.1, 0)).normalized()
				var x := y.cross(out).normalized()
				C.petal(b, at, Basis(x, y, x.cross(y)), 0.058, 0.028, "leaf", [p.metal, p.edge], null, {"rows": 2, "lean": 0.012})
		K.tube(b, stem, [0.006], [p.metal, p.metal], 4)
	C.gem(b, Vector3(0, 0.236, 0.178), Basis(Vector3.RIGHT, -0.4), Vector3(0.036, 0.044, 0.02), p.wine, p.metal, "oval", 6)
	# Pearl drops at the ears.
	for s: float in [-1.0, 1.0]:
		C.gem(b, Vector3(s * 0.2, 0.02, 0.086), Basis(Vector3.UP, s * 0.8), Vector3(0.022, 0.034, 0.014), p.gem, p.metal, "drop", 6)


## The cup of the season: two handles, a star, laurels of ribbon.
static func _cup(b: Dictionary, p: Dictionary) -> void:
	var h := G.hand(1, "Idle", -1.0) * Transform3D(Basis(Vector3.BACK, 0.06), Vector3(-0.014, 0.0, 0.012))
	C.turn(b, h.origin, h.basis, [Vector2(0.0, 0.176), Vector2(0.066, 0.192), Vector2(0.08, 0.204), Vector2(0.084, 0.196), Vector2(0.08, 0.15), Vector2(0.062, 0.1), Vector2(0.028, 0.07), Vector2(0.015, 0.05), Vector2(0.014, -0.02), Vector2(0.024, -0.034), Vector2(0.05, -0.05), Vector2(0.05, -0.062)], [(p.metal as Color).darkened(0.35), p.metal, p.edge, p.edge, p.metal, p.metal, p.metal, p.edge, p.metal, p.metal, p.metal, p.metal], 14)
	C.turn(b, h.origin, h.basis, [Vector2(0.05, -0.062), Vector2(0.058, -0.066), Vector2(0.058, -0.106), Vector2(0.0, -0.106)], [p.dark, p.cloth, p.cloth, p.dark], 4, false)
	for s: float in [-1.0, 1.0]:
		var ear := []
		for v: Vector3 in [Vector3(0.076, 0.18, 0), Vector3(0.122, 0.186, 0), Vector3(0.128, 0.14, 0), Vector3(0.09, 0.104, 0), Vector3(0.056, 0.098, 0)]:
			ear.append(h * Vector3(v.x * s, v.y, v.z))
		K.tube(b, Tailor.curve(ear, 2), [0.0095], [p.edge, p.metal], 5)
		C.strip(b, [h * Vector3(0, 0.05, 0.016), h * Vector3(s * 0.04, 0.01, 0.036), h * Vector3(s * 0.032, -0.08, 0.05)], h.basis.z, 0.026, [p.wine, p.wine], {"cols": 1, "end": "swallow", "tip": 0.018})
	C.plaque(b, h * Vector3(0, 0.146, 0.076), h.basis * Basis(Vector3.RIGHT, 0.2), C.star_line(0.04, 5, 0.46), p.edge, p.gem, 0.012, 0.55)
