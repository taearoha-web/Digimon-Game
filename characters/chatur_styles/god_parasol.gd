extends RefCounted
## มณีเมขลา, the goddess of the sea and the rain who plays with her jewel before the thunder:
## a pearl-white shaft, waves breaking to either side over the hand, a fish's tail for a
## pommel and, over the silk, her great jewel in a scallop shell. The silk itself (three
## storeys) and its pearl strings are GearedUmbrella's.

const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const NAME := "ฉัตรมณีเมขลา"

const SEA := Color("0d5a80")
const LAGOON := Color("18b4ac")


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != GearedUmbrella.KIND:
		return false
	b.motif = GearedUmbrella.MOTIF
	var s := GearedUmbrella.spec("chatur_umbrella_parasol")
	var q := GearedUmbrella.palette("chatur_umbrella_parasol")
	q.merge({"foam": F.pearl(Color("f4fffb")), "sea": F.satin(SEA), "lagoon": F.satin(LAGOON), "coral": F.gem(Color("ff7088"))})
	UmbrellaFrame.shaft(b, q, float(s.tip) - 0.5)
	_tail(b, q)
	_wave(b, q)
	_jewel(b, q, float(s.tip))
	return true


## The fish's tail: scales, two great fins, a drop of coral between them.
static func _tail(b: Dictionary, q: Dictionary) -> void:
	C.turn(b, Vector3(0, -0.16, 0), Basis.IDENTITY, [Vector2(0.036, 0.0), Vector2(0.056, -0.05), Vector2(0.044, -0.12), Vector2(0.02, -0.18)], [q.metal, F.scale(SEA), F.scale(LAGOON), q.metal], 8)
	for side: float in [-1.0, 1.0]:
		C.petal(b, Vector3(side * 0.008, -0.31, 0), C.down(Basis(Vector3.BACK, side * 0.85)), 0.22, 0.105, "leaf", [q.sea, q.lagoon, q.foam], q.metal, {"rows": 5, "both": true, "back": [q.sea, q.lagoon], "sway": -side * 0.05, "edge": 0.009})
	C.turn(b, Vector3(0, -0.33, 0), Basis.IDENTITY, [Vector2(0.024, 0.02), Vector2(0.03, -0.03), Vector2(0.0, -0.1)], [q.metal, q.coral, q.coral], 7)


## The guard: a wave breaking to each side, foam of pearl on its back, her stone in the
## middle.
static func _wave(b: Dictionary, q: Dictionary) -> void:
	var y := 0.24
	UmbrellaFrame._knop(b, q, y - 0.03, 0.066, 0.06, 10)
	for side: float in [-1.0, 1.0]:
		for z: float in [1.0, -1.0]:
			var turned := Basis.IDENTITY if z > 0.0 else Basis(Vector3.UP, PI)
			B.wave(b, Vector3(side * 0.15, y + 0.05, z * 0.012), turned, 0.27, side * z, [q.sea, q.lagoon, q.foam] if z > 0.0 else [q.sea, q.foam], q.metal, q.foam if z > 0.0 else null)
	for z: float in [1.0, -1.0]:
		var turned := Basis.IDENTITY if z > 0.0 else Basis(Vector3.UP, PI)
		C.brooch(b, Vector3(0, y + 0.02, z * 0.05), turned, 0.062, q.metal, q.gem, 8, q.lagoon)


## Her jewel: a great cut stone before a scallop of gold and pearl, coral at its foot.
static func _jewel(b: Dictionary, q: Dictionary, tip: float) -> void:
	var c := Vector3(0, tip - 0.27, 0)
	UmbrellaFrame._knop(b, q, c.y - 0.24, 0.085, 0.07, 10)
	C.ring(b, c + Vector3(0, -0.21, 0), Basis.IDENTITY, 0.0, Vector2(0.03, 0.03), 7, 0.19, 0.1, "lotus", [q.lagoon, q.foam], q.metal, -52.0, -180.0, 180.0, {"rows": 3, "both": true, "back": q.lagoon, "edge": 0.008})
	for k in 7:
		var a := deg_to_rad((k - 3) * 27.0)
		var h := 0.33 - 0.022 * absf(k - 3.0)
		C.petal(b, c + Vector3(0, -0.12, -0.012 - 0.002 * absf(k - 3.0)), Basis(Vector3.BACK, -a), h, 0.13, "heart", [q.sea, q.lagoon, q.foam] if k % 2 == 1 else [q.lagoon, q.foam, q.foam], q.metal, {"rows": 4, "both": true, "back": [q.sea, q.lagoon, q.foam] if k % 2 == 1 else [q.lagoon, q.foam, q.foam], "edge": 0.009, "bulge": 0.2})
	_stone(b, c + Vector3(0, -0.01, 0), 0.12, 0.15, q.gem)
	for z: float in [1.0, -1.0]:
		C.hoop(b, c + Vector3(0, -0.01, 0), Basis(Vector3.RIGHT, PI * 0.5 + 0.3 * z) * Basis(Vector3.UP, 0.3 * z), 0.155, 0.008, q.metal if z > 0.0 else q.pale, 0.0, 360.0, 18)
	C.turn(b, c + Vector3(0, 0.17, 0), Basis.IDENTITY, [Vector2(0.0, 0.12), Vector2(0.01, 0.06), Vector2(0.026, 0.03), Vector2(0.0, -0.02)], [q.pale, q.metal, q.coral], 6)
	ChaturGearArt._star4(b, c + Vector3(0, 0.27, 0), 0.08, Color("f4fffa"), true, 0.5, 0.02)


## A cut stone: eight sides, a flat crown and a pointed foot, each facet its own shade.
static func _stone(b: Dictionary, c: Vector3, r: float, h: float, color: Color) -> void:
	var rows := [[-1.0, 0.0], [0.15, 1.0], [0.6, 0.72], [0.8, 0.0]]
	var n := 8
	for row in rows.size() - 1:
		for k in n:
			var a0 := TAU * float(k) / n
			var a1 := TAU * float(k + 1) / n
			var up: Array = rows[row + 1]
			var low: Array = rows[row]
			var lit := [0.0, 0.5, 0.2, 0.62, 0.1, 0.4, -0.2, 0.3][(k + row * 3) % 8] as float
			var shade := color.lerp(Color(1, 1, 1, color.a), lit) if lit >= 0.0 else color.darkened(-lit)
			var line := func(at: Array) -> Array: return [c + Vector3(cos(a0) * r * float(at[1]), h * float(at[0]), sin(a0) * r * float(at[1])), c + Vector3(cos(a1) * r * float(at[1]), h * float(at[0]), sin(a1) * r * float(at[1]))]
			var mid := (a0 + a1) * 0.5
			C.sheet(b, [line.call(up), line.call(low)], [[shade, shade], [shade, shade]], Vector3(cos(mid), [-0.6, 0.5, 1.2][row], sin(mid)))
