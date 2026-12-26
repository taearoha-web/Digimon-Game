extends RefCounted
## ชุดราชันทองคำ: the emperor (or empress) on coronation day. A slim court coat of ivory
## silk with gold frogs, its tails parted in front; the blue sash and the star of the order;
## an ermine collar under the gold chain of state; bullion epaulettes; the closed crown over
## a cap of crimson velvet. Behind hangs the mantle, which sways (CostumeArt); its cape of
## ermine and the arms of the house are here.
## Crimson, ivory and gold; blue only for the sash and the great stones.

const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")

const PALETTE := {"metal": Color("ffc548"), "edge": Color("ffe9a8"), "cloth": Color("fbf1dc"), "gem": Color("2f6bf0"), "dark": Color("5e0a1e"), "light": Color("ffd766"),
	"velvet": Color("b4132f"), "ivory": Color("fff6e6"), "fur": Color("fffcf6"), "tail": Color("2b1c20"), "sash": Color("2a55c4"), "ruby": Color("ff2f4c")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "royal"

const I := Basis.IDENTITY
const CZ := -0.008
const HZ := -0.018


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	match part:
		"chest": _chest(b, p)
		"belt": _coat(b, p)
		"pauldron": _arm(b, p, side)
		"helm": _crown(b, p)
		"boots": _boots(b, p)
		"shoe": Fort.shoe(b, side, (p.velvet as Color).darkened(0.3), F.satin(p.velvet), p.metal, {"sole": p.dark})
		"back": _back(b, p)


## A lily standing up the basis' +y, [param s] tall.
static func lily(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, both := false) -> void:
	var o := {"both": both, "back": metal, "rows": 4, "edge": s * 0.07, "bulge": 0.3}
	C.petal(b, at + basis * Vector3(0, s * 0.18, 0), basis, s * 0.82, s * 0.36, "leaf", [metal.lightened(0.1), metal], metal.lightened(0.2), o)
	for k: float in [-1.0, 1.0]:
		var q := o.duplicate()
		q["sway"] = k * s * 0.3
		C.petal(b, at + basis * Vector3(k * s * 0.06, s * 0.2, -s * 0.02), basis * Basis(Vector3.BACK, -k * 0.35), s * 0.5, s * 0.24, "leaf", [metal, metal.lightened(0.1)], metal.lightened(0.2), q)
	C.petal(b, at, basis, s * 0.24, s * 0.4, "straight", [metal.darkened(0.08), metal], null, {"both": both, "back": metal, "rows": 2, "bulge": 0.3})


## Fur round the body on the robe of [param rows], with rows of black tails at the heights
## [param at] ([y, how many]).
static func ermine(b: Dictionary, p: Dictionary, rows: Array, from: float, to: float, at: Array, o := {}) -> void:
	var fur: Color = p.fur
	var set := {"from": from, "to": to, "n": 44, "steps": 4, "cut": "petal", "teeth": 15.0, "drop": 0.012, "bite": 4.0, "lining": (p.velvet as Color).darkened(0.2)}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, rows, [fur, fur, fur.darkened(0.05)], set)
	for r in at.size():
		var n: int = at[r][1]
		for k in n:
			var deg := lerpf(from + 7.0, to - 7.0, (k + (0.5 if r % 2 == 0 else 0.0)) / float(n if r % 2 == 0 else n - 1))
			C.strip(b, C.lay(rows, deg, at[r][0], 0.019, 0.004, 2), Basis(Vector3.UP, deg_to_rad(deg)) * Vector3(0, 0.3, 1), func(u: float) -> float: return 0.011 * (1.0 - 0.75 * u), [p.tail, p.tail], {"bulge": 0.5})


# --- The coat --------------------------------------------------------------------------------

static func _chest(b: Dictionary, p: Dictionary) -> void:
	var ivory := F.satin(p.ivory)
	var gold: Color = p.metal
	var velvet := F.satin(p.velvet)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.108, 0.1, CZ), Vector4(-0.02, 0.122, 0.12, CZ), Vector4(-0.075, 0.126, 0.127, CZ), Vector4(-0.13, 0.128, 0.134, CZ)], [ivory, ivory, ivory.darkened(0.04)], {"n": 20, "steps": 4})
	# The front, bordered in gold, and its frogs.
	C.strip(b, [Vector3(0, 0.07, 0.075), Vector3(0, 0.036, 0.1), Vector3(0, -0.03, 0.12), Vector3(0, -0.09, 0.128), Vector3(0, -0.13, 0.13)], Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.06, 0.044, u), [F.brocade(p.velvet), F.brocade(p.velvet)], {"trim": gold, "edge": 0.0055, "bulge": 0.16, "weave": 1.4})
	for k in 4:
		var y := 0.012 - 0.036 * k
		var z := [0.112, 0.124, 0.131, 0.135][k] as float
		C.ball(b, Vector3(0, y, z + 0.004), 0.0085, gold, 6)
		for s: float in [-1.0, 1.0]:
			var x := 0.074 - 0.006 * k
			C.strip(b, [Vector3(s * 0.024, y, z), Vector3(s * x * 0.72, y + 0.004, z - 0.014), Vector3(s * x, y + 0.008, z - 0.032)], [Vector3(0, 0, 1), Vector3(s * 0.6, 0, 1)], 0.0105, [gold, gold], {"bulge": 0.5, "cols": 2})
			C.ball(b, Vector3(s * x, y + 0.008, z - 0.03), 0.0095, gold.lightened(0.1), 6)
	# The sash of the order, over the right shoulder and round behind.
	var line := Tailor.curve([Vector3(-0.108, 0.018, 0.06), Vector3(-0.084, 0.004, 0.096), Vector3(-0.05, -0.01, 0.121), Vector3(-0.012, -0.03, 0.134), Vector3(0.056, -0.088, 0.128), Vector3(0.108, -0.124, 0.082), Vector3(0.132, -0.13, 0.0)], 3)
	C.strip(b, line, [Vector3(-1, 0.2, 0.5), Vector3(-0.6, 0.2, 0.9), Vector3(-0.2, 0.2, 1), Vector3(0.4, 0.1, 1), Vector3(1, 0.1, 0.2)], 0.046, [F.satin(p.sash), F.satin(p.sash)], {"trim": gold, "edge": 0.0055, "bulge": 0.2})
	# The high collar, open before the face.
	C.robe(b, Vector3(0, 0, -0.012), I, [Vector4(0.076, 0.084, 0.082, 0), Vector4(0.11, 0.1, 0.098, 0), Vector4(0.142, 0.134, 0.132, 0)], [velvet, velvet], {"from": 58.0, "to": 302.0, "n": 20, "steps": 3, "trim": gold, "band": 0.009, "cut": "back", "drop": -0.02, "lining": F.satin(p.fur)})
	# Ermine round the shoulders, drawn back from the breast.
	var rows := [Vector4(0.1, 0.082, 0.078, CZ), Vector4(0.076, 0.118, 0.106, CZ), Vector4(0.05, 0.148, 0.132, CZ), Vector4(0.03, 0.158, 0.14, CZ)]
	# It rounds off towards the breast.
	ermine(b, p, rows, 20.0, 340.0, [[0.076, 13], [0.046, 16]], {"drop": 1.0, "bite": 1.5, "cut": func(f: float, _a: float) -> float: return 0.05 * smoothstep(0.0, 0.16, minf(f, 1.0 - f)) + 0.01 * absf(sin(PI * 15.0 * f))})
	# A fall of white silk under the chin, its ruby; the star of the order on the sash.
	for k in 3:
		C.petal(b, Vector3(0, 0.084 - 0.018 * k, 0.09 + 0.017 * k), C.down(Basis(Vector3.RIGHT, -0.55 + 0.12 * k)), 0.062, 0.062 - 0.006 * k, "round", [F.satin(p.fur), F.satin(p.ivory)], F.satin((p.ivory as Color).darkened(0.12)), {"rows": 3, "edge": 0.004, "bulge": 0.3})
	C.gem(b, Vector3(0, 0.077, 0.112), Basis(Vector3.RIGHT, -0.3), Vector3(0.03, 0.03, 0.018), F.gem(p.ruby), gold.lightened(0.1), "oval", 9)
	C.plaque(b, Vector3(0, -0.03, 0.146), I, C.star_line(0.042, 8, 0.62), gold, null, 0.006)
	C.gem(b, Vector3(0, -0.03, 0.152), I, Vector3(0.034, 0.034, 0.018), p.gem, gold.lightened(0.15))


## The coat's tails, cut away in front, and the breeches' sash with its tassels.
static func _coat(b: Dictionary, p: Dictionary) -> void:
	var gold: Color = p.metal
	var ivory := F.satin(p.ivory)
	# The waistcoat's two points under the belt.
	for s: float in [-1.0, 1.0]:
		C.petal(b, Vector3(s * 0.03, 0.08, 0.104), C.down(Basis(Vector3.UP, s * 0.2) * Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, -s * 0.06)), 0.13, 0.082, "spear", [F.satin(p.velvet), F.brocade(p.velvet)], gold, {"rows": 5, "edge": 0.0065, "bulge": 0.12})
	for s: float in [1.0, -1.0]:
		var from := 17.0 if s > 0.0 else 183.0
		C.robe(b, Vector3.ZERO, I, [Vector4(0.12, 0.112, 0.104, HZ), Vector4(0.07, 0.136, 0.124, HZ), Vector4(-0.02, 0.154, 0.144, HZ), Vector4(-0.12, 0.19, 0.186, HZ)], [ivory, ivory, F.brocade(p.ivory)], {"from": from, "to": from + 160.0, "n": 18, "steps": 4, "folds": 2.5, "deep": 0.05, "trim": gold, "band": 0.01, "line": [F.satin(p.velvet), 0.018], "lining": F.satin(p.velvet), "inset": 0.012, "cut": func(_f: float, a: float) -> float: return pow(0.5 - 0.5 * cos(a), 0.7), "drop": 0.13, "bite": 1.7})
		# A pocket's flap of gold work.
		C.petal(b, Vector3(s * 0.112, 0.05, 0.066), C.down(Basis(Vector3.UP, s * 1.0) * Basis(Vector3.RIGHT, -0.2)), 0.06, 0.084, "shield", [F.brocade(p.velvet), F.brocade(p.velvet)], gold, {"rows": 4, "edge": 0.007, "bulge": 0.1})
	C.robe(b, Vector3.ZERO, I, [Vector4(0.118, 0.137, 0.134, HZ + 0.004), Vector4(0.094, 0.145, 0.14, HZ + 0.003), Vector4(0.068, 0.145, 0.138, HZ)], [F.satin(p.velvet), F.satin(p.velvet)], {"n": 26, "steps": 2, "trim": gold, "band": 0.007})
	C.circlet(b, Vector3(0, 0.12, HZ + 0.004), I, Vector2(0.138, 0.135), 0.005, gold, null, 24)
	C.plaque(b, Vector3(0, 0.094, 0.13), I, C.round_line(0.04, 0.034, 14), gold, F.satin(p.velvet), 0.009, 0.78)
	lily(b, Vector3(0, 0.07, 0.142), I, 0.05, gold.lightened(0.1))
	# The sash's knot on the left hip.
	var hip := Vector3(0.136, 0.078, 0.052)
	for k in 2:
		C.strip(b, C.fall(hip, Basis(Vector3.UP, 1.1) * Basis(Vector3.BACK, 0.1 - 0.24 * k), 0.17 - 0.03 * k, 0.045), Vector3(1, 0.1, 0.5), func(u: float) -> float: return lerpf(0.026, 0.05, u), [F.satin(p.sash), F.satin(p.sash)], {"trim": gold, "edge": 0.005, "bulge": 0.16, "fringe": gold, "thread": 0.022})
	C.brooch(b, hip + Vector3(0.012, 0.0, 0.008), Basis(Vector3.UP, 1.1), 0.026, gold, F.gem(p.ruby), 8)


# --- Shoulders and boots ------------------------------------------------------------------------

static func _arm(b: Dictionary, p: Dictionary, side: float) -> void:
	var gold: Color = p.metal
	var along := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.004, 0.004, -0.012)
	C.robe(b, at, along, [Vector4(0.03, 0.04, 0.042, 0), Vector4(-0.01, 0.056, 0.058, 0), Vector4(-0.09, 0.05, 0.053, 0), Vector4(-0.13, 0.054, 0.057, 0)], [F.satin(p.ivory), F.satin(p.ivory)], {"n": 16, "steps": 3, "trim": gold, "band": 0.008, "line": [F.satin(p.velvet), 0.02]})
	# The board of the epaulette, its roll and the bullion.
	var lie := Basis(Vector3.BACK, -side * 0.42)
	var hub := Vector3(side * 0.03, 0.062, -0.006)
	C.turn(b, hub, lie, [Vector2(0.0, 0.026), Vector2(0.03, 0.023), Vector2(0.052, 0.014), Vector2(0.052, 0.016), Vector2(0.066, 0.014), Vector2(0.076, 0.004), Vector2(0.07, -0.008), Vector2(0.05, -0.012)], [F.satin(p.velvet), F.satin(p.velvet), F.satin(p.velvet), gold.lightened(0.15), gold.lightened(0.15), gold, gold.darkened(0.1), gold.darkened(0.2)], 20)
	var up := lie * Vector3(-side, 0, 0)
	var out_of := lie * Vector3.UP
	lily(b, hub + out_of * 0.026 - up * 0.034, Basis(up.cross(out_of), up, out_of), 0.066, gold.lightened(0.1))
	for k in 15:
		var a := lerpf(-1.95, 1.95, k / 14.0)
		var out := Vector3(side * cos(a), 0, sin(a))
		var root := hub + lie * (out * 0.071 + Vector3(0, -0.006, 0))
		var long := 0.062 + 0.012 * cos(a)
		C.turn(b, root, Basis(Vector3(out.z, 0, -out.x), -0.16), [Vector2(0.0078, 0.004), Vector2(0.0092, -long * 0.5), Vector2(0.0104, -long * 0.94), Vector2(0.0, -long)], [gold.darkened(0.06), gold, gold.lightened(0.16), gold], 5)


static func _boots(b: Dictionary, p: Dictionary) -> void:
	var gold: Color = p.metal
	var hide := F.satin((p.velvet as Color).darkened(0.12))
	var mid := Vector3(0, -0.01, -0.004)
	C.robe(b, mid, I, [Vector4(0.04, 0.062, 0.068, 0), Vector4(-0.02, 0.06, 0.066, 0), Vector4(-0.07, 0.053, 0.06, 0)], [hide, hide, hide.darkened(0.16)], {"n": 16, "steps": 3})
	C.robe(b, mid, I, [Vector4(0.026, 0.064, 0.07, 0), Vector4(0.044, 0.067, 0.073, 0), Vector4(0.066, 0.073, 0.079, 0)], [F.satin(p.ivory), F.brocade(p.ivory)], {"n": 20, "steps": 2, "trim": gold, "band": 0.007, "cut": "front", "drop": -0.014, "lining": F.satin(p.velvet)})
	C.circlet(b, mid + Vector3(0, 0.024, 0), I, Vector2(0.064, 0.07), 0.006, gold, null, 16)
	lily(b, mid + Vector3(0, 0.022, 0.076), I, 0.05, gold.lightened(0.08))
	C.tassel(b, mid + Vector3(0, 0.02, 0.076), I, 0.05, gold.lightened(0.1), gold)


# --- The crown -------------------------------------------------------------------------------------

const BROW := Vector3(0, 0.25, -0.012)


## It sits on the crown of the head, tipped back, so the fringe shows under it.
static func _crown(b: Dictionary, p: Dictionary) -> void:
	var gold: Color = p.metal
	var velvet: Color = p.velvet
	var lean := Basis(Vector3.RIGHT, -0.17)
	var on := func(deg: float, y: float, out: float) -> Vector3:
		var a := deg_to_rad(deg)
		return BROW + lean * Vector3(sin(a) * out, y, cos(a) * (out - 0.006))
	C.turn(b, BROW, lean, [Vector2(0.0, 0.128), Vector2(0.05, 0.136), Vector2(0.1, 0.13), Vector2(0.146, 0.1), Vector2(0.166, 0.056), Vector2(0.172, 0.0)], [F.satin(velvet.darkened(0.25)), F.satin(velvet), F.satin(velvet.lightened(0.05)), F.satin(velvet), F.satin(velvet.darkened(0.2))], 24, 2)
	# The band, all gold, its stones in beaded rims.
	C.robe(b, BROW, lean, [Vector4(0.05, 0.189, 0.183, 0), Vector4(0.022, 0.187, 0.181, 0), Vector4(-0.008, 0.189, 0.183, 0)], [gold.lightened(0.08), gold, gold.lightened(0.08)], {"n": 34, "steps": 2, "lining": gold.darkened(0.2)})
	for y: float in [0.05, -0.008]:
		C.circlet(b, BROW + lean * Vector3(0, y, 0), lean, Vector2(0.189, 0.183), 0.0062, gold.lightened(0.2), null, 34)
	for k in 16:
		var deg := 22.5 * k
		var stone: Color = p.gem if k % 4 == 0 else (F.gem(p.ruby) if k % 4 == 2 else F.pearl(p.ivory))
		C.gem(b, on.call(deg, 0.021, 0.189), lean * Basis(Vector3.UP, deg_to_rad(deg)), Vector3(0.036, 0.038, 0.017) if k % 2 == 0 else Vector3(0.019, 0.019, 0.014), stone, gold.lightened(0.22), "oval", 8)
	# Four great lilies, four pearls on points between them.
	for k in 8:
		var deg := 45.0 * k
		var face := lean * Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.RIGHT, 0.1)
		if k % 2 == 0:
			lily(b, on.call(deg, 0.046, 0.186), face, 0.108 if k == 0 else 0.094, gold, true)
		else:
			C.petal(b, on.call(deg, 0.05, 0.186), face, 0.054, 0.07, "leaf", [gold, gold.lightened(0.1)], gold.lightened(0.2), {"both": true, "rows": 3})
			C.ball(b, on.call(deg, 0.113, 0.193), 0.0155, F.pearl(p.ivory), 7)
	# Two arches over the cap, pearls along them, and the orb with its star.
	for k in 4:
		var deg := 90.0 * k
		var arch := Tailor.curve([on.call(deg, 0.07, 0.178), on.call(deg, 0.128, 0.166), on.call(deg, 0.172, 0.112), on.call(deg, 0.178, 0.048), on.call(deg, 0.156, 0.008)], 2)
		var out := lean * Basis(Vector3.UP, deg_to_rad(deg))
		C.strip(b, arch, [out * Vector3(0, 0.1, 1), out * Vector3(0, 0.6, 1), out * Vector3(0, 1, 0.5), out * Vector3(0, 1, 0)], func(u: float) -> float: return lerpf(0.036, 0.024, u), [gold, gold], {"bulge": 0.4, "trim": gold.lightened(0.18), "edge": 0.0045, "both": true})
		for j in 4:
			C.ball(b, (arch[2 + j * 2 - int(j == 3)] as Vector3) + out * Vector3(0, 0.6, 0.6) * 0.01, 0.0112 - 0.0006 * j, F.pearl(p.ivory), 6)
	var top := BROW + lean * Vector3(0, 0.19, 0)
	C.ball(b, top, 0.031, gold.lightened(0.05), 10)
	C.hoop(b, top, lean * Basis(Vector3.RIGHT, PI * 0.5), 0.031, 0.0045, gold.lightened(0.25), 0.0, 360.0, 14)
	C.plaque(b, top + lean * Vector3(0, 0.06, 0), lean, C.star_line(0.04, 4, 0.36), gold.lightened(0.1), null, 0.007, 0.8, true)
	for z: float in [-1.0, 1.0]:
		C.gem(b, top + lean * Vector3(0, 0.06, 0.012 * z), lean * (I if z > 0.0 else Basis(Vector3.UP, PI)), Vector3(0.022, 0.022, 0.012), F.gem(p.ruby), gold, "oval", 6)


# --- The back, without wings -------------------------------------------------------------------------

## The cape of ermine over the mantle, gold cords drawn across it and the arms of the house.
static func _back(b: Dictionary, p: Dictionary) -> void:
	var gold: Color = p.metal
	var rows := [Vector4(0.092, 0.092, 0.1, -0.02), Vector4(0.05, 0.148, 0.15, -0.02), Vector4(-0.03, 0.186, 0.196, -0.022), Vector4(-0.12, 0.218, 0.238, -0.028)]
	ermine(b, p, rows, 78.0, 282.0, [[0.046, 11], [0.006, 14], [-0.034, 15], [-0.074, 18], [-0.112, 17]], {"n": 40, "steps": 5, "teeth": 13.0, "drop": 0.016})
	var at := Vector3(0, -0.016, -0.226)
	var turn := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.18)
	for s: float in [-1.0, 1.0]:
		var cord := Tailor.curve([Vector3(s * 0.134, 0.06, -0.08), Vector3(s * 0.126, 0.006, -0.18), Vector3(s * 0.07, -0.03, -0.226), at], 3)
		C.strip(b, cord, [Vector3(s, 0.3, -0.6), Vector3(s * 0.3, 0.2, -1), Vector3(0, 0.2, -1)], 0.0125, [gold, gold], {"bulge": 0.8})
		C.tassel(b, at + Vector3(s * 0.03, -0.03, -0.012), Basis(Vector3.BACK, s * 0.14) * Basis(Vector3.RIGHT, 0.1), 0.13, F.satin(p.velvet), gold)
	C.plaque(b, at + Vector3(0, 0.004, -0.006), turn, C.shield_line(0.108, 0.128), gold, F.satin(p.velvet), 0.01, 0.8)
	lily(b, at + turn * Vector3(0, -0.044, 0.024), turn, 0.086, gold.lightened(0.1))
	for k in 5:
		C.petal(b, at + turn * Vector3((k - 2) * 0.018, 0.062, 0.006), turn * Basis(Vector3.BACK, -(k - 2) * 0.2), 0.046 - 0.004 * absf(k - 2.0), 0.02, "leaf", [gold, gold.lightened(0.1)], null, {"rows": 3, "bulge": 0.3, "both": true})
		C.ball(b, at + turn * (Vector3((k - 2) * 0.018, 0.062, 0.006) + Basis(Vector3.BACK, -(k - 2) * 0.2) * Vector3(0, 0.048 - 0.004 * absf(k - 2.0), 0)), 0.0065, F.pearl(p.ivory), 5)
