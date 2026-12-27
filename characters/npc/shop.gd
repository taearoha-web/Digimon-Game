extends RefCounted
## พ่อค้าเก่งกาจ: the travelling merchant who has settled, more or less, behind the counter of
## the general store. A long coat in stripes of orange and teal, a great turban with a jewel
## and a feather; on his back everything he ever bought cheaply: a pack as wide as he is,
## bedding, maps, a copper pan and a lantern on its crook. A fat purse in one hand, the coin
## he is about to earn in the other.
const G := preload("res://characters/npc/kit_guildfolk.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY

const LOOK := {"gender": 0, "body": 1, "npc_paint": {"skin_tone": 0, "hair_tint": Color("d9a95c"), "eye_tint": 0, "acc": 0}}
const CLOTH := {"cloth": Color("e6bd84"), "sheen": 0.05, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "2H_Melee_Idle"
const PALETTE := {"metal": Color("f6bf45"), "edge": Color("ffe6a0"), "cloth": Color("f0832a"), "teal": Color("148a94"), "gem": Color("ff3f5a"), "cream": Color("fff0d0"),
	"dark": Color("0c5560"), "leather": Color("9a5a2c"), "strap": Color("5f3218"), "canvas": Color("d8a765"), "copper": Color("e07b46"), "purse": Color("a8283c"), "paper": Color("fff3d6"), "light": Color("ffc23d"), "beard": Color("d8a04e")}
const PARTS := ["chest", "belt", "pauldron", "helm", "back", "held_r", "held_l"]
const MOTIF := ""


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	G.fitted(b)
	match part:
		"chest": _chest(b, p)
		"belt": _belt(b, p)
		"pauldron": _sleeve(b, p, side)
		"helm": _turban(b, p)
		"back": _pack(b, p)
		"held_r": _purse(b, p)
		"held_l": _coin(b, p)


static func _chest(b: Dictionary, p: Dictionary) -> void:
	var orange := F.satin(p.cloth)
	var teal := F.satin(p.teal)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.1, 0.07, 0.074, -0.004), Vector4(0.03, 0.112, 0.094, -0.004), Vector4(-0.14, 0.118, 0.098, -0.004)], [p.cream, p.cream], {"from": -50.0, "to": 50.0, "n": 6, "steps": 3})
	G.buttons(b, [Vector3(0, 0.02, 0.095), Vector3(0, -0.024, 0.097), Vector3(0, -0.068, 0.098)], 0.0095, p.metal, 5)
	var rows := [Vector4(0.128, 0.074, 0.07, -0.006), Vector4(0.1, 0.108, 0.09, -0.006), Vector4(0.03, 0.127, 0.106, -0.006), Vector4(-0.14, 0.128, 0.108, -0.006)]
	G.striped(b, Vector3.ZERO, I, rows, [orange, teal], {"from": 24.0, "to": 336.0, "stripes": 13, "steps": 4})
	# Broad lapels, and a shawl of orange silk round the neck.
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.06, 0.112, 0.07), Vector3(s * 0.062, 0.06, 0.097), Vector3(s * 0.055, -0.03, 0.106), Vector3(s * 0.048, -0.145, 0.108)], [Vector3(s * 0.4, 0.3, 1), Vector3(s * 0.4, 0, 1)], func(u: float) -> float: return lerpf(0.05, 0.03, u), [teal, teal], {"trim": p.metal, "edge": 0.006, "bulge": 0.2, "cols": 2})
	S.roll(b, Vector3(0, 0.133, -0.004), Vector2(0.074, 0.07), 0.028, [orange.darkened(0.12), orange, orange.lightened(0.08)], 0.25, 0.022, 14, 6)
	C.gem(b, Vector3(0, 0.098, 0.1), Basis(Vector3.RIGHT, -0.2), Vector3(0.034, 0.04, 0.02), p.gem, p.metal, "oval", 8)


static func _belt(b: Dictionary, p: Dictionary) -> void:
	var orange := F.satin(p.cloth)
	var teal := F.satin(p.teal)
	G.striped(b, Vector3.ZERO, I, [Vector4(0.13, 0.124, 0.106, -0.006), Vector4(0.05, 0.15, 0.13, -0.006), Vector4(-0.05, 0.176, 0.156, -0.008), Vector4(-0.13, 0.205, 0.185, -0.012)], [orange, teal], {"from": 26.0, "to": 334.0, "stripes": 13, "steps": 4, "deep": 0.05, "lining": p.cream})
	var hem := {"from": 26.0, "to": 334.0, "n": 26, "steps": 1}
	C.robe(b, Vector3.ZERO, I, [Vector4(-0.112, 0.206, 0.186, -0.012), Vector4(-0.134, 0.213, 0.193, -0.012)], [p.metal, p.metal], hem)
	# A sash wound twice, its ends on the left hip.
	for k in 2:
		S.roll(b, Vector3(0, 0.135 - 0.03 * k, -0.006), Vector2(0.121, 0.104), 0.021, [teal.lightened(0.06), teal, teal.darkened(0.12)], 0.1, 0.012 * (1 - 2 * k), 16, 5)
	var hip := Vector3(0.082, 0.11, 0.112)
	for k in 2:
		C.strip(b, C.fall(hip, Basis(Vector3.UP, 0.6) * Basis(Vector3.BACK, 0.05 + 0.24 * k), 0.17 - 0.035 * k, 0.05, 0.0, 4), Vector3(0.5, 0.1, 1), func(u: float) -> float: return lerpf(0.026, 0.05, u), [teal, teal], {"trim": p.metal, "edge": 0.006, "bulge": 0.16, "fringe": p.cloth, "thread": 0.022})
	R.ball(b, hip + Vector3(0, 0, 0.004), 0.024, [teal.lightened(0.12), teal, teal.darkened(0.1)], 7, 4)


static func _sleeve(b: Dictionary, p: Dictionary, side: float) -> void:
	var way := Basis(Vector3.BACK, side * G.ARM)
	G.striped(b, Vector3.ZERO, way, [Vector4(0.05, 0.022, 0.026, 0), Vector4(0.024, 0.06, 0.062, 0), Vector4(-0.06, 0.082, 0.082, 0), Vector4(-0.13, 0.07, 0.07, 0), Vector4(-0.158, 0.056, 0.056, 0)], [F.satin(p.cloth), F.satin(p.teal)], {"stripes": 10, "steps": 5, "deep": 0.04})
	C.robe(b, Vector3.ZERO, way, [Vector4(-0.146, 0.058, 0.058, 0), Vector4(-0.166, 0.064, 0.064, 0), Vector4(-0.186, 0.07, 0.07, 0)], [F.satin(p.teal), F.satin(p.teal)], {"n": 12, "steps": 1, "trim": p.metal, "band": 0.012, "lining": p.dark})


## The turban: three rolls of silk crossing over the brow, the jewel, the feather.
static func _turban(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.225, -0.022)
	var lean := Basis(Vector3.RIGHT, -0.2)
	var teal := F.satin(p.teal)
	var orange := F.satin(p.cloth)
	C.turn(b, at, lean, [Vector2(0.0, 0.176), Vector2(0.09, 0.168), Vector2(0.155, 0.12), Vector2(0.19, 0.04), Vector2(0.186, -0.03)], [orange.lightened(0.05), orange, orange, orange.darkened(0.1), orange.darkened(0.2)], 14)
	var coils := [[0.03, 0.188, 0.048, 0.27, 0.012, teal], [0.03, 0.188, 0.048, -0.27, 0.012, teal.lightened(0.08)], [0.1, 0.152, 0.042, 0.2, -0.004, orange], [0.104, 0.146, 0.04, -0.24, -0.006, teal.lightened(0.05)]]
	for q in coils:
		var turn := lean * Basis(Vector3.BACK, float(q[3]))
		var path := []
		var radii := []
		for k in 17:
			var a := TAU * k / 16.0 + PI
			var r: float = q[1]
			path.append(at + turn * Vector3(sin(a) * r, float(q[0]), cos(a) * r * 1.01 + float(q[4])))
			radii.append(Vector2(float(q[2]) * 1.05, float(q[2]) * 0.8))
		R.tube(b, path, radii, [q[5], (q[5] as Color).lightened(0.05), q[5]], 6, false, lean.y)
	var brow := at + lean * Vector3(0, 0.05, 0.236)
	var face := lean * Basis(Vector3.RIGHT, -0.12)
	var path := []
	for v: Vector3 in Tailor.curve([Vector3(0, 0.02, -0.012), Vector3(0.02, 0.15, -0.012), Vector3(0.05, 0.27, -0.06), Vector3(0.1, 0.33, -0.15)], 2):
		path.append(brow + face * v)
	S.plume(b, path, 0.13, [p.cream, p.cream, p.cloth, p.cloth], Vector3.RIGHT, p.metal, 12.0)
	C.plaque(b, brow - face.z * 0.012, face, C.star_line(0.056, 8, 0.74), p.metal, null, 0.008)
	C.gem(b, brow + face.z * 0.002, face, Vector3(0.052, 0.064, 0.034), p.gem, p.edge, "oval", 9)
	# A moustache twirled at both ends, and a beard kept to a point.
	for s: float in [-1.0, 1.0]:
		R.tube(b, Tailor.curve([Vector3(s * 0.002, 0.03, 0.123), Vector3(s * 0.03, 0.023, 0.122), Vector3(s * 0.062, 0.02, 0.112), Vector3(s * 0.076, 0.042, 0.108)], 2), [0.005, 0.0085, 0.0095, 0.008, 0.006, 0.004, 0.001], [p.beard, (p.beard as Color).lightened(0.12)], 5)
	P.tress(b, Vector3(0, 0.0, 0.108), Vector3(0, -1, 0.3).normalized(), Vector3(0, 0.3, 1).normalized(), 0.07, 0.044, p.beard, (p.beard as Color).lightened(0.12), 0.0, 0.05, {"rows": 3})


## Everything he owns, on two straps.
static func _pack(b: Dictionary, p: Dictionary) -> void:
	var hide: Color = p.leather
	for s: float in [-1.0, 1.0]:
		C.strip(b, [Vector3(s * 0.088, -0.09, -0.11), Vector3(s * 0.1, 0.06, -0.112), Vector3(s * 0.092, 0.138, -0.03), Vector3(s * 0.088, 0.112, 0.074), Vector3(s * 0.096, 0.04, 0.108), Vector3(s * 0.114, -0.06, 0.092), Vector3(s * 0.126, -0.12, 0.0)], [Vector3(0, 0.2, -1), Vector3(0, 0.8, -0.6), Vector3(0, 1, 0.3), Vector3(0, 0.3, 1), Vector3(s * 0.4, 0, 1), Vector3(s, 0, 0.4)], 0.03, [p.strap, p.strap], {"bulge": 0.3})
	var bag := Vector3(0, 0, -0.222)
	G.hull(b, bag, I, [Vector4(0.12, 0.0, 0.0, 0), Vector4(0.118, 0.12, 0.07, 0), Vector4(0.08, 0.158, 0.1, 0), Vector4(-0.04, 0.172, 0.112, -0.006), Vector4(-0.14, 0.16, 0.104, -0.004), Vector4(-0.18, 0.12, 0.078, 0), Vector4(-0.182, 0.0, 0.0, 0)], [p.canvas, p.canvas, p.canvas, (p.canvas as Color).lightened(0.05), (p.canvas as Color).darkened(0.06), hide.darkened(0.1), hide.darkened(0.2)], 0.55, 16)
	# The flap with its two buckles, and a pocket on either side.
	C.petal(b, bag + Vector3(0, 0.115, -0.085), C.down(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12)), 0.17, 0.3, "tongue", [hide.lightened(0.06), hide], p.strap, {"rows": 4, "edge": 0.012, "bulge": 0.09})
	for s: float in [-1.0, 1.0]:
		C.strip(b, [bag + Vector3(s * 0.07, 0.12, -0.075), bag + Vector3(s * 0.07, 0.05, -0.122), bag + Vector3(s * 0.07, -0.07, -0.132)], Vector3(0, 0.2, -1), 0.024, [p.strap, p.strap], {"bulge": 0.3})
		C.plaque(b, bag + Vector3(s * 0.07, -0.035, -0.134), Basis(Vector3.UP, PI), C.round_line(0.02, 0.02, 8), p.metal, p.strap, 0.007, 0.6)
		G.hull(b, bag + Vector3(s * 0.172, -0.09, 0.0), I, [Vector4(0.056, 0.0, 0.0, 0), Vector4(0.054, 0.03, 0.05, 0), Vector4(0.0, 0.045, 0.068, 0), Vector4(-0.055, 0.036, 0.054, 0), Vector4(-0.06, 0.0, 0.0, 0)], [hide.lightened(0.1), hide.lightened(0.05), hide, hide.darkened(0.1)], 0.6, 10)
	# Bedding on top, and maps beside it in a quiver.
	G.bolt(b, bag + Vector3(0, 0.178, 0.004), Vector3.RIGHT, 0.37, 0.062, F.satin(p.teal), p.cream, p.strap, [-0.55, 0.55], 9)
	var quiver := bag + Vector3(0.18, 0.03, -0.01)
	C.turn(b, quiver, Basis(Vector3.BACK, -0.14), [Vector2(0.0, 0.1), Vector2(0.046, 0.1), Vector2(0.05, 0.11), Vector2(0.052, 0.09), Vector2(0.042, -0.06)], [p.strap, p.strap, p.metal, hide, hide.darkened(0.1)], 8)
	for q in [[Vector3(0.012, 0.16, 0.014), Vector3(0.2, 1, 0.06), 0.26, p.paper, p.purse], [Vector3(-0.012, 0.13, 0.0), Vector3(0.02, 1, -0.1), 0.22, p.canvas, p.teal], [Vector3(0.02, 0.14, -0.02), Vector3(0.34, 1, -0.2), 0.2, (p.paper as Color).darkened(0.08), p.cloth]]:
		G.bolt(b, quiver + (q[0] as Vector3), q[1], q[2], 0.021, q[3], (q[3] as Color).lightened(0.1), q[4], [0.35], 6)
	# The crook with its lantern looks over his right shoulder.
	var crook := Tailor.curve([bag + Vector3(-0.13, 0.02, 0.02), bag + Vector3(-0.15, 0.3, 0.03), bag + Vector3(-0.17, 0.47, 0.07), bag + Vector3(-0.24, 0.53, 0.13), bag + Vector3(-0.29, 0.49, 0.17)], 3)
	R.tube(b, crook, [0.011, 0.011, 0.011, 0.011, 0.011, 0.011, 0.0105, 0.01, 0.01, 0.0095, 0.009, 0.0085, 0.008], [p.strap, hide, hide], 5)
	G.lantern(b, crook[-1] + Vector3(0, -0.006, 0), 0.17, p.metal, p.light)
	# A copper pan on its hook.
	var pan := Basis(Vector3.UP, 1.25) * Basis(Vector3.BACK, 0.12)
	var hook := bag + Vector3(0.232, -0.035, -0.04)
	C.turn(b, hook + pan * Vector3(0, -0.06, 0), pan * Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.0, 0.012), Vector2(0.056, 0.012), Vector2(0.066, 0.004), Vector2(0.074, -0.022), Vector2(0.066, -0.02), Vector2(0.056, -0.004), Vector2(0.0, -0.004)], [F.metal(p.copper), F.metal(p.copper), F.metal(p.copper), F.metal((p.copper as Color).lightened(0.2)), p.strap, p.strap, p.strap], 10)
	R.tube(b, [hook + pan * Vector3(0, 0.005, 0.006), hook + pan * Vector3(0, 0.1, 0.008)], [0.01, 0.0075], [p.strap, p.strap], 4)


static func _purse(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, -1.0)
	var at := G.grip(-1.0)
	var low := at + w * Vector3(-0.004, -0.092, 0.012)
	var velvet := F.satin(p.purse)
	G.hull(b, low, w, [Vector4(0.06, 0.026, 0.026, 0), Vector4(0.044, 0.02, 0.02, 0), Vector4(0.02, 0.044, 0.044, 0), Vector4(-0.022, 0.062, 0.058, 0), Vector4(-0.056, 0.046, 0.044, 0), Vector4(-0.066, 0.0, 0.0, 0)], [velvet.lightened(0.1), velvet.darkened(0.15), velvet, velvet.lightened(0.04), velvet.darkened(0.08), velvet.darkened(0.15)], 0.95, 10)
	C.circlet(b, low + w * Vector3(0, 0.043, 0), w, Vector2(0.02, 0.02), 0.006, p.metal, null, 8)
	C.plaque(b, low + w * Vector3(0, -0.016, 0.056), w * Basis(Vector3.RIGHT, 0.08), C.round_line(0.028, 0.028, 10), p.metal, p.metal, 0.006, 0.7)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [low + w * Vector3(s * 0.012, 0.045, 0), at + w * Vector3(s * 0.01, 0.0, 0.0)], [0.005, 0.005], [p.metal, p.metal], false, 4)


static func _coin(b: Dictionary, p: Dictionary) -> void:
	var w := G.hand(IDLE, 1.0)
	var at := G.grip(1.0) + w * Vector3(0.0, 0.052, 0.03)
	var face := w * Basis(Vector3.UP, -0.25)
	C.plaque(b, at, face, C.round_line(0.05, 0.05, 14), p.metal, p.edge, 0.007, 0.78, true)
	for f: Basis in [face, face * Basis(Vector3.UP, PI)]:
		C.plaque(b, at + f.z * 0.007, f, C.star_line(0.026, 5, 0.5), p.metal, null, 0.004)
