extends RefCounted
## The archer's divine bow, after the uploaded model: living jade wood in spring. Each limb is
## two boughs that part and meet again, drops of light hanging in the gaps and white blossoms
## where they are bound; jade and gold leaves run up its back, a lotus of golden petals opens
## before the hand round a green heart within its halo, and a golden flower stands at either
## end. Held and strung like every other bow (bow_arms.gd). DivineGearArt asks here first.
const Bow := preload("res://characters/regalia/arms/bow_arms.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Wear := preload("res://characters/regalia/archer_regalia.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const TALL := 0.77
const LIGHT := Color("b4ffd2")


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "bow":
		return false
	const KEY := "arms_divine_archer_bow"
	if not StarGearArt._cache.has(KEY):
		var b := StarGearArt._builder()
		b["motif"] = "archer"
		var flat := StarGearArt._builder()
		_bow(flat, Wear.dress(DivineOutfitArt.palette("archer"), Regalia.DIVINE))
		Bow.take(b, flat)
		Bow.cord(b, Vector3(-0.03, -Bow.LOWER * TALL, 0), Vector3(-0.03, Bow.UPPER * TALL, 0), Color("fff0a8"), true)
		StarGearArt._store(KEY, b)
	StarGearArt._attach(root, KEY)
	var art := root.get_child(-1)
	art.set_meta("divine_gear", true)
	art.set_meta("polished", true)
	return true


static func _bow(b: Dictionary, q: Dictionary) -> void:
	var gold := F.metal(Color("f4bf48"))
	var pale := F.metal(Color("fff0b4"))
	var petal := [F.metal(Color("ffe69a")), F.metal(Color("f7c850")), F.metal(Color("e2a030"))]
	var wood := [F.satin(Color("0c5a3a")), F.satin(Color("16865a")), F.satin(Color("3fbf86"))]
	var jade := [F.satin(Color("0f6e48")), F.satin(Color("2fa870")), F.satin(Color("b6f0c4"))]
	var white := [F.satin(Color("d8ecc8")), F.satin(Color("fffdf6")), F.satin(Color("ffffff"))]
	var gem := F.gem(Color("25c98a"))
	for side: float in [-1.0, 1.0]:
		var path := Tailor.curve(Bow.limb(side, TALL, 0.19), 4)
		var last := path.size() - 1
		var boughs := [[], []]
		var thick := []
		for i in path.size():
			var u := float(i) / last
			var spot := Bow._on_limb(path, side, u)
			var apart := sin(u * 3.0 * PI) * lerpf(0.11, 0.0, u)
			for k in 2:
				var s := 1.0 - 2.0 * k
				boughs[k].append((path[i] as Vector3) + (spot[2] as Vector3) * apart * s + Vector3(0, 0, cos(u * 3.0 * PI) * 0.022 * s))
			thick.append(lerpf(0.05, 0.017, u))
		for k in 2:
			Tailor.horn(b, boughs[k], thick, wood if k == 0 else [gold, pale], false, 5)
		# Leaves up the back, jade behind and gold before.
		Bow._grow(b, path, side, 5, 0.41, 0.175, jade, gold, {"from": 0.36, "to": 0.9, "sweep": 0.8, "off": 0.05, "z": -0.02, "band": 0.012, "curl": 0.2, "vein": pale})
		Bow._grow(b, path, side, 3, 0.24, 0.115, petal, pale, {"from": 0.44, "to": 0.8, "sweep": 1.15, "off": 0.05, "z": 0.045, "cut": "ogee"})
		# Light in the gaps, a blossom where the boughs meet.
		for k in 2:
			var at := Bow._at(path, (k + 0.5) / 3.0)
			var r: float = [0.038, 0.034][k]
			Cuts.orb(b, at, r, LIGHT)
			for face: float in [1.0, -1.0]:
				Tailor.sheet(b, [[at + Vector3(0, r * 2.4, 0), at + Vector3(r * 0.5, 0, face * 0.004)], [at + Vector3(-r * 0.5, 0, face * 0.004), at - Vector3(0, r * 2.4, 0)]], [[LIGHT, LIGHT], [LIGHT, LIGHT]], at - Vector3(0, 0, face), true)
		for k in 2:
			var i := roundi((k + 1) / 3.0 * last)
			Bow._bind(b, path, i, 0.05 - 0.012 * k, gold, pale)
			for face: float in ([1.0, -1.0] if k == 0 else [1.0]):
				_blossom(b, (path[i] as Vector3) + Vector3(0, 0, face * 0.055), ID if face > 0.0 else Basis(Vector3.UP, PI), 0.105 - 0.02 * k, white, gem)
		# The flower at the nock.
		var tip: Vector3 = path[-1]
		var ahead: Vector3 = (tip - (path[-3] as Vector3)).normalized()
		for k in 5:
			var x := (k - 2.0) * 0.62
			S.petal(b, tip - ahead * 0.02 + Vector3(0, 0, 0.012 * (1.0 - absf(x))), S.aim(ahead + Vector3(x, 0, 0) + Vector3(0, -side * 0.12 * x * x, 0)), ([0.17, 0.23, 0.3, 0.23, 0.17][k] as float) * (1.0 if side > 0.0 else 0.72), 0.1, petal if k % 2 == 0 else jade, pale if k % 2 == 0 else gold, {"cut": "leaf", "sway": -(k - 2.0) * 0.03, "rows": 4, "band": 0.009})
		S.stone(b, tip + Vector3(0, 0, 0.03), ID, Vector3(0.05, 0.075, 0.035), gem, pale, "drop")
		# The lotus before the hand: four golden petals a side, jade between them.
		for k in 2:
			S.petal(b, Vector3(-0.05, side * (0.07 + 0.05 * k), -0.014), S.aim(Vector3(-1.0, side * (0.34 + 0.5 * k), 0)), 0.56 - 0.06 * k, 0.16, jade, gold, {"cut": "ogee", "sway": side * 0.06, "band": 0.012, "vein": pale})
		for k in 4:
			S.petal(b, Vector3(-0.04, side * (0.03 + 0.035 * k), 0.012 + 0.002 * k), S.aim(Vector3(-1.0, side * (0.1 + 0.46 * k), 0)), [0.5, 0.48, 0.42, 0.33][k], 0.155, petal, pale, {"cut": "leaf", "sway": side * 0.05, "band": 0.012, "round": 0.24, "rows": 4})
	# The grip in jade satin between gold collars, its halo, and the green heart.
	var wrap := F.satin(Color("0d5236"))
	Tailor.turn(b, Vector3.ZERO, ID, [Vector2(0.036, 0.215), Vector2(0.07, 0.195), Vector2(0.074, 0.172), Vector2(0.054, 0.15), Vector2(0.054, 0.12), Vector2(0.056, 0.05), Vector2(0.047, 0.0), Vector2(0.056, -0.05), Vector2(0.054, -0.12), Vector2(0.054, -0.15), Vector2(0.074, -0.172), Vector2(0.07, -0.195), Vector2(0.036, -0.215)],
		[gold, pale, gold, gold, wrap, wrap.lightened(0.12), wrap, wrap.lightened(0.12), wrap, gold, gold, pale, gold], 8)
	var hub := Vector3(-0.17, 0, 0)
	for face: float in [1.0, -1.0]:
		var turn := ID if face > 0.0 else Basis(Vector3.UP, PI)
		K.arc(b, hub + Vector3(0, 0, face * 0.03), turn, 0.165, 0.026, 0.018, 0.0, 360.0, pale, 20)
		for k in (8 if face > 0.0 else 0):
			var d := Vector3(cos(TAU * k / 8.0), sin(TAU * k / 8.0), 0)
			S.petal(b, hub + d * 0.05 + Vector3(0, 0, face * 0.045), S.aim(d), 0.1, 0.065, white, null, {"cut": "leaf", "rows": 3, "round": 0.24})
		S.stone(b, hub + Vector3(0, 0, face * 0.05), turn, Vector3(0.105, 0.14, 0.06), gem, gold, "oval")
	Couture.tassel(b, Vector3(0.02, -0.21, 0.05), Basis(Vector3.BACK, 0.12), 0.3, Color("2f9a68"), gold)


## Five white petals round a green heart, facing the basis' +z.
static func _blossom(b: Dictionary, at: Vector3, basis: Basis, r: float, white: Array, gem: Color) -> void:
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		var d := basis * Vector3(sin(a), cos(a), 0.18)
		S.petal(b, at + d * r * 0.16, S.aim(d, basis.z), r, r * 0.95, white, null, {"cut": "ogee", "rows": 3, "round": 0.24})
	S.stud(b, at + basis.z * 0.008, basis, r * 0.3, gem, 0.8, 6)
