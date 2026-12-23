extends RefCounted
## The bard's divine lute, after the uploaded model: a pearl-white drop ribbed with gold,
## framed in a victor's laurel, a sun of gold and pink crystal opening under it, the
## crystal blossom over the sound hole in its ring of light, and two haloes with their
## notes about the crowned head. DivineGearArt asks here first. Its hand closes on the
## neck between y 0.0 and 0.28, the rosette lies where WeaponKit.LUTE_ROSETTE has it.
const Lutes := preload("res://characters/regalia/arms/lute_arms.gd")
const Dress := preload("res://characters/regalia/bard_regalia.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY
const FACE := Lutes.FACE
const ROSE := Lutes.ROSE
const LIGHT := Color("ffc4ee")


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "lute":
		return false
	var key := "arms_divine_bard_lute"
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = "bard"
		var q := Dress.dress(DivineOutfitArt.palette("bard"), Regalia.DIVINE)
		q.merge({"metal": F.metal(Color("f6c24a")), "pale": F.metal(Color("fff0bc")), "gem": F.gem(Color("ff7cd0")), "ice": F.gem(Color("ffc8ee")), "light": Color("fff4fb"), "white": F.satin(Color("fffaf2")), "leaf": F.metal(Color("eeb53c")), "leaf2": F.metal(Color("ffe08a"))}, true)
		_lute(b, q)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	var art := root.get_child(-1) as Node3D
	art.scale = Vector3.ONE * float(WeaponKit.MODELS.lute.scale) / 1.5
	art.set_meta("divine_gear", true)
	art.set_meta("polished", true)
	return true


static func _lute(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var pale: Color = q.pale
	var pink: Color = q.gem
	var line := C.K.outline(Lutes.PEAR, 2)
	# The sun under the bowl: broad flames of gold, crystal petals between.
	for k in 11:
		var at := Lutes._edge(line, 0.21 + 0.058 * k)
		var great := k % 2 == 0
		C.petal(b, (at[0] as Vector3) * 0.97 + Vector3(0, -0.008, -0.014 if great else -0.004), Basis(Vector3.BACK, -float(at[1])), 0.118 if great else 0.09, 0.096 if great else 0.07, "lotus", [gold, q.leaf2] if great else [pink, q.ice], pale if great else gold, {"both": true, "back": gold if great else pink, "rows": 3, "edge": 0.007, "bulge": 0.24})
	_laurel(b, q)
	Lutes._bowl(b, line, q.white, pale, 3)
	Lutes._board(b, q, line, q.white, F.brocade(q.plain))
	_sun(b, q)
	Lutes._neck(b, q, q.rich)
	_rose(b, q)
	Lutes._strings(b, q)
	# A star of crystal on the foot of the board.
	C.plaque(b, Vector3(0, -0.507, FACE + 0.012), I, C.star_line(0.036, 8, 0.45), gold, null, 0.008)
	C.gem(b, Vector3(0, -0.507, FACE + 0.02), I, Vector3(0.032, 0.032, 0.016), pink, pale)
	_crown(b, q)
	_haloes(b, q)
	for s: float in [-1.0, 1.0]:
		C.strip(b, C.fall(Vector3(s * 0.014, 0.335, -0.036), Basis(Vector3.BACK, s * 0.4 + 0.3), 0.24, 0.05, s * 0.05, 4), Vector3(0, 0, 1), 0.052, [q.second, q.second] if s > 0.0 else [q.rich, q.rich], {"trim": gold, "edge": 0.006, "end": "swallow", "tip": 0.03, "bulge": 0.2})


## The victor's laurel: two branches from under the bowl up to its shoulders, every
## station a great leaf outward and a lesser one along.
static func _laurel(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.13, -0.545, -0.03), Vector3(s * 0.222, -0.47, -0.026), Vector3(s * 0.262, -0.36, -0.02), Vector3(s * 0.252, -0.24, -0.014), Vector3(s * 0.21, -0.145, -0.01), Vector3(s * 0.17, -0.08, -0.01)], 2)
		var n := path.size()
		var thin := []
		for i in n:
			thin.append(lerpf(0.013, 0.006, float(i) / (n - 1)))
		Tailor.horn(b, path, thin, [gold, q.pale], false, 4)
		for k in 7:
			var u := (k + 0.9) / 7.0
			var i := clampi(int(u * (n - 1)), 0, n - 2)
			var at := (path[i] as Vector3).lerp(path[i + 1], u * (n - 1) - i)
			var way: Vector3 = path[i + 1] - path[i]
			var up := atan2(way.x, way.y)
			var h := lerpf(0.118, 0.094, u)
			C.petal(b, at + Vector3(0, 0, 0.006), Basis(Vector3.BACK, -(up + s * 0.92)) * Basis(Vector3.RIGHT, 0.12), h, 0.06, "leaf", [gold, q.leaf2], null, {"both": true, "back": q.leaf, "rows": 3, "bulge": 0.26})
			if k % 2 == 1:
				C.gem(b, at + Vector3(0, 0, 0.018), I, Vector3(0.026, 0.026, 0.02), q.gem, null, "oval", 6)
		C.petal(b, path[-1], Basis(Vector3.BACK, s * 0.35), 0.1, 0.056, "leaf", [gold, q.leaf2], null, {"both": true, "back": q.leaf, "rows": 3, "bulge": 0.26})


## Rays engraved in gold on the soundboard round the rosette.
static func _sun(b: Dictionary, q: Dictionary) -> void:
	C.hoop(b, Vector3(0, ROSE.y, FACE + 0.011), I, 0.106, 0.0042, q.metal, 0.0, 360.0, 22)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		C.K.board(b, Vector3(0, ROSE.y, FACE + 0.008) + Vector3(sin(a), cos(a), 0) * 0.106, Basis(Vector3.BACK, -a), [Vector2(-0.011, 0.0), Vector2(0, 0.036), Vector2(0.011, 0.0)], [[1.0, 0.0, q.metal], [0.0, 0.004, q.pale]])


## The crystal blossom over the sound hole, light running round it.
static func _rose(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	C.K.board(b, ROSE - Vector3(0, 0, 0.0005), I, C.round_line(0.062, 0.062, 16), [[1.0, 0.0, Color("4a1030")], [0.0, 0.0, Color("2a0a1e")]])
	C.hoop(b, ROSE, I, 0.062, 0.008, gold, 0.0, 360.0, 18)
	C.hoop(b, ROSE + Vector3(0, 0, 0.002), I, 0.084, 0.006, LIGHT, 0.0, 360.0, 24, false, 1.0, true)
	for k in 8:
		var a := TAU * k / 8.0
		C.petal(b, ROSE + Vector3(sin(a), cos(a), 0) * 0.008 + Vector3(0, 0, 0.001), Basis(Vector3.BACK, -a), 0.052, 0.036, "lotus", [q.gem, q.ice], null, {"rows": 3, "bulge": 0.3})
	C.gem(b, ROSE + Vector3(0, 0, 0.004), I, Vector3(0.03, 0.03, 0.016), q.ice, gold)


## A little crown on the head, a pearl of crystal on every point.
static func _crown(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, 0.5, -0.045)
	var lean := Basis(Vector3.RIGHT, 0.12)
	C.circlet(b, at, lean, Vector2(0.05, 0.045), 0.02, q.metal, F.satin(q.plain), 12)
	for k in 6:
		var a := TAU * k / 6.0
		var out := lean * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.3)
		var foot := at + lean * Vector3(sin(a) * 0.05, 0.01, cos(a) * 0.045)
		C.petal(b, foot, out, 0.074, 0.05, "spear", [q.metal, q.leaf2], null, {"both": true, "back": q.metal, "rows": 3, "bulge": 0.2})
		C.gem(b, foot + out * Vector3(0, 0.078, 0), out, Vector3(0.022, 0.026, 0.011), q.gem, null, "drop", 5)
		C.gem(b, foot + out * Vector3(0, 0.078, 0), out * Basis(Vector3.UP, PI), Vector3(0.022, 0.026, 0.011), q.gem, null, "drop", 5)


## The haloes: the great one upright behind the head with its notes, the lesser one of
## light tipped through it.
static func _haloes(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var at := Vector3(0, 0.585, -0.075)
	C.hoop(b, at, I, 0.138, 0.0095, gold, 0.0, 360.0, 26)
	C.hoop(b, at, Basis(Vector3.RIGHT, 0.95), 0.108, 0.0075, LIGHT, 0.0, 360.0, 24, false, 1.0, true)
	for k in 5:
		var a := (k - 2) * 0.86
		var out := Vector3(sin(a), cos(a), 0)
		if k % 2 == 0:
			for face in 2:
				C.gem(b, at + out * 0.14, Basis(Vector3.BACK, -a) * Basis(Vector3.UP, PI * face), Vector3(0.034, 0.044, 0.018), q.gem, q.pale, "drop", 6)
		else:
			_note(b, at + out * 0.15, Basis(Vector3.BACK, -a * 0.3), 0.1, gold)
	for face in 2:
		C.K.board(b, at + Vector3(0, 0.178, 0), Basis(Vector3.UP, PI * face), C.star_line(0.034, 4, 0.36), [[1.0, 0.0, gold], [0.0, 0.014, q.pale]])


## A bold note of gold, seen from both sides.
static func _note(b: Dictionary, at: Vector3, basis: Basis, s: float, gold: Color) -> void:
	for face in 2:
		C.K.board(b, at, basis * Basis(Vector3.BACK, 0.42) * Basis(Vector3.UP, PI * face), C.round_line(s * 0.27, s * 0.2, 8), [[1.0, 0.0, gold], [0.0, s * 0.12, gold.lightened(0.14)]])
	var stem := at + basis * Vector3(s * 0.2, s * 0.04, 0)
	Tailor.horn(b, [stem, stem + basis.y * s * 0.8], [s * 0.05, s * 0.045], [gold, gold], false, 3)
	C.petal(b, stem + basis * Vector3(-s * 0.03, s * 0.84, 0), basis * Basis(Vector3.BACK, -2.2), s * 0.56, s * 0.3, "leaf", [gold, gold.lightened(0.12)], null, {"both": true, "back": gold, "sway": s * 0.2, "rows": 3})
