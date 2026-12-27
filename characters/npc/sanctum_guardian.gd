extends RefCounted
## เทพพิทักษ์หยกวารี: the maiden who keeps the sanctum of the lotus and the star. Ivory silk
## under petals of jade, a lotus for a crown and a ring of light behind it, a ribbon that no
## wind explains floating round her arms, and a sceptre with an open lotus at its head.
const G := preload("res://characters/npc/kit_gate.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": Color("ffe9de"), "hair_tint": Color("bfeee0"), "eye_tint": Color("22b98c"), "acc": 0}}
const CLOTH := {"cloth": Color("e8f2ea"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 1.06
const IDLE := "Idle"
const PALETTE := {"metal": Color("eec25e"), "edge": Color("ffeab0"), "cloth": Color("fbf7ec"), "gem": Color("35d6a4"), "dark": Color("1c8f74"), "light": Color("b8ffe6"),
	"jade": Color("3fc7a0"), "mist": Color("c8f3e4"), "pink": Color("ffb3cf"), "rose": Color("f4719f")}
const PARTS := ["chest", "belt", "pauldron", "helm", "shoe", "back", "held_r"]
const MOTIF := ""
const I := Basis.IDENTITY


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var ivory := F.satin(p.cloth)
	var jade := F.satin(p.jade)
	match part:
		"chest":
			G.bodice(b, [ivory, ivory, F.satin(p.mist)], {"steps": 3, "n": 16})
			# Two crossed borders of jade, petals over the bosom, the collar of gold.
			G.Gown._wrap(b, [[[jade, jade], p.metal]], 0.034)
			C.ring(b, Vector3(0, 0, G.CZ), I, 0.082, Vector2(0.098, 0.092), 11, 0.07, 0.062, "lotus", [F.satin(p.dark), jade, F.satin(p.mist)], p.metal, -0.95, -180.0, 180.0, {"rows": 3, "edge": 0.006}, true)
			C.circlet(b, Vector3(0, 0.096, G.CZ), I, Vector2(0.09, 0.086), 0.014, p.metal, p.dark, 18)
			C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.05, 0.134, 0.124, 0), Vector4(0.1, 0.122, 0.116, 0), Vector4(0.158, 0.136, 0.13, 0)], [ivory, F.satin(p.mist)], {"from": 36.0, "to": 324.0, "n": 16, "steps": 2, "trim": p.metal, "band": 0.007, "lining": jade, "inset": 0.012})
			C.gem(b, Vector3(0, 0.03, 0.142), Basis(Vector3.RIGHT, -0.2), Vector3(0.034, 0.05, 0.02), p.gem, p.metal, "drop", 8)
		"belt":
			_gown(b, p, ivory, jade)
		"pauldron":
			# A bell sleeve of ivory with a jade mouth, petals over the shoulder.
			G.sleeve(b, side, [[0.038, 0.03], [0.012, 0.074], [-0.05, 0.086], [-0.1, 0.092], [-0.16, 0.12]], [ivory, ivory, F.satin(p.mist)], {"n": 18, "trim": p.metal, "band": 0.008, "line": [jade, 0.016], "lining": F.satin(p.mist), "inset": 0.012})
			for k in 3:
				var a := PI * 0.5 + (k - 1) * 0.85
				var face := Basis(Vector3.UP, side * a) * Basis(Vector3.RIGHT, -0.5)
				C.petal(b, Vector3(side * 0.012 + side * sin(a) * 0.05, 0.05, cos(a) * 0.05 - 0.012), C.down(face), 0.105, 0.084, "lotus", [F.satin(p.dark), jade, F.satin(p.mist)], p.metal, {"rows": 3, "bulge": 0.24, "edge": 0.006})
		"helm":
			_crown(b, p, jade)
		"shoe":
			G.shoe(b, side, F.satin(p.cloth), p.metal, {"sole": p.jade, "toe": 0.012})
		"back":
			_ribbon(b, p, jade)
		"held_r":
			_sceptre(b, p, jade)


static func _gown(b: Dictionary, p: Dictionary, ivory: Color, jade: Color) -> void:
	G.skirt(b, -0.24, 0.215, [ivory, ivory, F.satin(p.mist), F.satin(p.jade)], 0.0, {"n": 30, "steps": 4, "folds": 10.0, "deep": 0.05, "trim": p.metal, "band": 0.009})
	# The skirt of the lotus: long petals of jade, shorter ones of blush over them.
	C.ring(b, Vector3(0, 0, G.HZ), I, 0.092, Vector2(0.15, 0.144), 9, 0.2, 0.112, "lotus", [F.satin(p.dark), jade, F.satin(p.mist)], p.metal, -0.4, -160.0, 200.0, {"rows": 4, "bulge": 0.2, "edge": 0.007}, true)
	C.ring(b, Vector3(0, 0, G.HZ), I, 0.1, Vector2(0.158, 0.152), 9, 0.115, 0.084, "lotus", [F.satin(p.cloth), F.satin(p.pink), F.satin(p.rose)], p.metal, -0.62, -180.0, 180.0, {"rows": 3, "bulge": 0.24, "edge": 0.006}, true)
	G.belt(b, 0.1, 0.018, jade, p.metal, 0.0, 0.024)
	B.blossom(b, Vector3(0, 0.1, 0.152), I, 0.042, [F.satin(p.rose), F.satin(p.pink), F.satin(p.cloth)], p.metal, {"n": 6, "small": true})
	# Two sashes before, a string of jade beads between.
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(Vector3(s * 0.03, 0.08, 0.166), Basis(Vector3.BACK, s * 0.08), 0.26, 0.084, s * 0.01, 5), Vector3(0, 0.1, 1), 0.034, [jade, F.satin(p.mist)], {"trim": p.metal, "edge": 0.005, "end": "point", "tip": 0.02})


## The lotus of the crown, its circlet, and the ring of light behind.
static func _crown(b: Dictionary, p: Dictionary, jade: Color) -> void:
	var lean := Basis(Vector3.RIGHT, -0.12)
	var at := Vector3(-0.017, 0.218, -0.022)
	C.circlet(b, at + Vector3(0, -0.012, 0), lean, Vector2(0.19, 0.182), 0.011, p.metal, p.dark, 20)
	var top := at + lean * Vector3(0.004, 0.104, 0.05)
	for ring in 2:
		C.ring(b, top, lean, [0.0, 0.004][ring], Vector2.ONE * [0.066, 0.034][ring], [9, 6][ring], [0.098, 0.108][ring], [0.062, 0.056][ring], "lotus", [[p.cloth, p.pink, p.rose], [p.cloth, p.cloth, p.pink]][ring], p.metal, [-0.72, -0.24][ring], -180.0, 180.0, {"rows": 3, "bulge": 0.3, "edge": 0.005, "both": true})
	C.ball(b, top + lean * Vector3(0, 0.052, 0), 0.028, p.gem, 8)
	for k in 5:
		var a := deg_to_rad(-50.0 + 25.0 * k)
		C.petal(b, at + lean * Vector3(sin(a) * 0.194, -0.002, cos(a) * 0.186), lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.12), 0.066 - 0.008 * absf(k - 2.0), 0.044, "lotus", [F.satin(p.dark), jade, F.satin(p.mist)], p.metal, {"rows": 3, "edge": 0.005})
	C.gem(b, at + lean * Vector3(0, -0.01, 0.196), lean, Vector3(0.026, 0.036, 0.016), p.gem, p.metal, "drop", 6)
	# The halo: a ring of light between two of gold, eight petals on it.
	var mid := Vector3(0, 0.2, -0.225)
	var face := Basis(Vector3.RIGHT, -0.06)
	C.hoop(b, mid, face, 0.27, 0.007, p.metal, 0.0, 360.0, 23, true)
	C.hoop(b, mid, face, 0.247, 0.0085, p.light, 0.0, 360.0, 23, true, 0.7, true)
	for k in 12:
		var a := TAU * k / 12.0
		if absf(wrapf(a - PI, -PI, PI)) < 0.8:
			continue
		C.petal(b, mid + face * Vector3(sin(a) * 0.268, cos(a) * 0.268, 0), face * Basis(Vector3.BACK, -a), 0.058 if k % 3 else 0.09, 0.036 if k % 3 else 0.05, "lotus", [jade, F.satin(p.mist)] if k % 3 else [p.pink, p.cloth], p.metal, {"rows": 2, "edge": 0.005, "both": true})


## The floating ribbon: over the arms, in a high arch behind the head.
static func _ribbon(b: Dictionary, p: Dictionary, jade: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(0, 0.2, -0.33), Vector3(s * 0.19, 0.19, -0.31), Vector3(s * 0.33, 0.07, -0.22), Vector3(s * 0.35, -0.08, -0.12), Vector3(s * 0.31, -0.2, -0.13), Vector3(s * 0.38, -0.31, -0.17), Vector3(s * 0.46, -0.36, -0.15)], 4)
		var outs := []
		for k in path.size():
			var u := float(k) / (path.size() - 1)
			outs.append(Vector3(s * 0.7 * u, 0.5 * (1.0 - u) + 0.1, lerpf(1.0, 0.75, u)))
		C.strip(b, path, outs, func(u: float) -> float: return lerpf(0.07, 0.056, u), [F.satin(p.mist), jade, F.satin(p.pink)], {"cols": 2, "trim": p.metal, "edge": 0.0055, "end": "swallow", "tip": 0.035})
	# A short cape of mist from the shoulders, its foot in petals.
	G.cloak(b, -0.3, 0.2, [F.satin(p.mist), F.satin(p.cloth), jade], p.metal, F.satin(p.mist), {"half": 62.0, "n": 20, "steps": 3, "cut": "scallop", "teeth": 5.0, "drop": 0.035})


static func _sceptre(b: Dictionary, p: Dictionary, jade: Color) -> void:
	var h := G.hand(1, "Idle", -1.0)
	G.bough(b, [h * Vector3(-0.02, -0.36, 0.03), h * Vector3(0, 0, 0), h * Vector3(-0.045, 0.36, 0.05)], 0.0125, 0.0125, [p.metal, p.edge, p.metal], 3, 7)
	var top := h * Vector3(-0.05, 0.38, 0.053)
	for y: float in [0.09, 0.3]:
		C.turn(b, h * Vector3(-0.045 * y / 0.36, y, 0.05 * y / 0.36), h.basis, [Vector2(0.013, 0.018), Vector2(0.024, 0.0), Vector2(0.013, -0.018)], [p.gem, p.light, p.gem], 7)
	for ring in 2:
		C.ring(b, top, h.basis, [0.0, 0.01][ring], Vector2.ONE * [0.03, 0.02][ring], [8, 6][ring], [0.1, 0.098][ring], [0.06, 0.05][ring], "lotus", [[F.satin(p.dark), jade, F.satin(p.mist)], [p.cloth, p.pink, p.rose]][ring], p.metal, [-0.98, -0.5][ring], -180.0, 180.0, {"rows": 3, "bulge": 0.28, "edge": 0.005, "both": true})
	Tailor.turn(b, top + h.basis.y * 0.07, h.basis, [Vector2(0, 0.034), Vector2(0.026, 0.022), Vector2(0.035, 0.0), Vector2(0.026, -0.022), Vector2(0, -0.034)], [p.light, p.light, p.gem, p.gem, p.gem], 8, true)
	C.turn(b, h * Vector3(-0.02, -0.355, 0.03), h.basis, [Vector2(0.018, 0.024), Vector2(0.02, 0.0), Vector2(0.0, -0.014)], [p.metal, p.edge, p.metal], 7)
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(top + h.basis * Vector3(s * 0.02, -0.02, 0.01), h.basis * Basis(Vector3.BACK, s * 0.24), 0.19, 0.03, s * 0.02, 4), h.basis.z, 0.024, [jade, F.satin(p.mist)], {"cols": 1, "end": "swallow", "tip": 0.018})
