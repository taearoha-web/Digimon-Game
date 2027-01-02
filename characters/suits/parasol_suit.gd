extends RefCounted
## The parasol mage's Chatur set (ClassSuit): Manimekhala, goddess of the sea, in coral, sea
## turquoise and pearl. He: a prince's coat with long tails, epaulettes, a sash over the hip,
## a coronet of waves. She: a shell dress, a pearl tiara, a bow at the back of her waist.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")

const PALETTE := {"metal": Color("f0bd5c"), "edge": Color("ffe2a0"), "cloth": Color("ff7a66"), "gem": Color("27b5b5"),
	"dark": Color("1c3b5a"), "glow": Color("ffd4c0"), "sea": Color("27b5b5"), "pearl": Color("fff3e6"), "deep": Color("d9483f")}
const PARTS := {"armor": ["belt", "pauldron"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _tiara(b, p) if girl else _coronet(b, p)
		"pauldron":
			if not girl:
				_epaulette(b, p, side)
		"belt": _bow(b, p) if girl else _sash(b, p)


## A band round the head from [param from] to [param to] degrees, dipping to the brow.
static func _band(b: Dictionary, p: Dictionary, from: float, to: float, y: float, dip: float, r: float) -> void:
	var line := []
	for k in 25:
		var deg := lerpf(from, to, k / 24.0)
		line.append(ClassSuit.skull(deg, y - dip * maxf(0.0, cos(deg_to_rad(deg))), 0.004))
	K.tube(b, line, K.taper(line.size(), r, 0.0, r), [p.metal, p.edge, p.metal], 6)


static func _coronet(b: Dictionary, p: Dictionary) -> void:
	# Waves rising along the band, the tallest over the brow.
	_band(b, p, -128.0, 128.0, 0.218, 0.02, 0.0065)
	for k in 7:
		var j := absf(k - 3.0)
		var deg := (k - 3) * 21.0
		var out := Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))
		var tall := 0.086 - 0.015 * j
		K.kanok(b, ClassSuit.skull(deg, 0.2 + 0.0035 * j, 0.004), (Vector3.UP + out * 0.1).normalized(), out, tall, tall * 0.72, [p.metal, p.edge], p.edge, 0.25 * signf(k - 3.0), p.sea if k % 2 == 1 else p.cloth)
	K.stone(b, ClassSuit.skull(0, 0.198, 0.012), Basis.IDENTITY, Vector3(0.015, 0.02, 0.012), p.cloth, p.metal, "drop")


static func _tiara(b: Dictionary, p: Dictionary) -> void:
	_band(b, p, -104.0, 104.0, 0.222, 0.02, 0.0052)
	for k in 11:
		if k != 5:
			C.ball(b, ClassSuit.skull((k - 5) * 13.0, 0.226 - 0.014 * cos((k - 5) * 0.22), 0.007), 0.0105 - 0.0007 * absf(k - 5.0), GearFinish.pearl(p.pearl))
	# The shell on her brow.
	var at := ClassSuit.skull(0, 0.2, 0.008)
	for k in 7:
		var a := deg_to_rad((k - 3) * 24.0)
		K.blade(b, at, Vector3(sin(a), cos(a), 0.05), Vector3(0, 0.1, 1), 0.066 - 0.004 * absf(k - 3.0), 0.022, [p.cloth, p.pearl], p.metal, {"shape": "petal", "edge": 0.0026, "ridge": 0.3, "rows": 4})
	K.stone(b, at + Vector3(0, 0.002, 0.014), Basis.IDENTITY, Vector3(0.014, 0.014, 0.012), p.sea, p.metal, "round")
	# Pearls let down beside her face.
	for s in [1.0, -1.0]:
		for k in 4:
			C.ball(b, ClassSuit.skull(s * 72.0, 0.2 - k * 0.02, 0.008), 0.0068 - 0.0006 * k, GearFinish.pearl(p.pearl), false, 6)
		K.stone(b, ClassSuit.skull(s * 72.0, 0.116, 0.008), Basis(Vector3.UP, s * 1.2), Vector3(0.008, 0.012, 0.008), p.sea, p.metal, "drop")


static func _epaulette(b: Dictionary, p: Dictionary, side: float) -> void:
	# A shell on the point of the shoulder, a short gold fringe under its rim.
	var up := Basis(Vector3.BACK, side * -0.62)
	var at := Vector3(side * 0.03, 0.02, 0.004)
	T.plate(b, at, up * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.05, 0.054, 0.03), 180.0, 90.0, 10.0, [p.metal, p.edge, p.metal], p.edge, 0.0, 0.0, 0.12, 0.0, false, 16, 3)
	for k in 17:
		var a := deg_to_rad(-62.0 + k * 19.0)
		var out := up * Vector3(side * cos(a) * 0.05, 0, sin(a) * 0.054)
		T.horn(b, [at + out * 0.98, at + out * 1.02 + Vector3(0, -0.02, 0)], [0.0046, 0.004], [p.edge, p.metal], false, 5)
	K.stone(b, at + up * Vector3(0, 0.03, 0), up * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.013, 0.013, 0.01), p.sea, p.metal, "round")


## The sash knotted on his left hip, and the coat's long tails behind.
static func _sash(b: Dictionary, p: Dictionary) -> void:
	var hip := Vector3(0.112, 0.125, 0.03)
	var out := Vector3(0.94, 0, 0.34)
	for k in 2:
		var lean := Vector3(0.0, 0.0, 0.05 if k == 0 else -0.05)
		K.sash(b, [hip, hip + Vector3(0.016, -0.05, 0) + lean * 0.4, hip + Vector3(0.012, -0.11 - 0.03 * k, 0) + lean], 0.03, 0.042, [p.sea, (p.sea as Color).darkened(0.18)], p.metal, out, 0.004, 0.02)
	C.ball(b, hip + out * 0.008, 0.017, p.sea)
	K.stone(b, hip + out * 0.024, Basis.looking_at(-out), Vector3(0.011, 0.013, 0.01), p.cloth, p.metal, "round")
	for s in [1.0, -1.0]:
		var root := Vector3(s * 0.045, 0.118, -0.064)
		for face in [1.0, -1.0]:
			K.sash(b, [root, root + Vector3(s * 0.008, -0.07, -0.018), root + Vector3(s * 0.018, -0.15, -0.042), root + Vector3(s * 0.026, -0.225, -0.058)], 0.1, 0.086, [p.cloth, p.cloth, p.deep] if face < 0.0 else [p.sea, (p.sea as Color).darkened(0.25)], p.metal, Vector3(s * 0.25, 0, -1) * -face, 0.004, 0.045)


static func _bow(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.182, -0.095)
	for s in [1.0, -1.0]:
		K.blade(b, at, Vector3(s, 0.42, -0.25), Vector3(0, 0.2, -1), 0.082, 0.056, [(p.sea as Color).darkened(0.15), p.sea], p.metal, {"shape": "petal", "back": true, "edge": 0.0035})
		K.sash(b, [at, at + Vector3(s * 0.03, -0.06, -0.018), at + Vector3(s * 0.05, -0.15, -0.012)], 0.022, 0.044, [p.sea, (p.sea as Color).lightened(0.2)], p.metal, Vector3(0, 0, -1), 0.0035, 0.02)
	K.stone(b, at + Vector3(0, 0, -0.01), Basis(Vector3.UP, PI), Vector3(0.016, 0.016, 0.014), p.cloth, p.metal, "round")
