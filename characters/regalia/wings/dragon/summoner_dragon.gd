extends RefCounted
## The summoner's Dragon God pair: the forest spirit dragon. Its head sits at the wrist
## under a stag's rack of bone antlers with spirit fire cradled in the forks; the skin
## between the antler spars is cut in great leaves, and petals and leaves lie over the arm.
const Leaf := preload("res://characters/regalia/wings/dragon/leaf_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const SIZE := 0.8
const BEAT := 15.0
const REAR := Vector3(0, 0, -1)
const INK := Color("08323c")
const DEEP := Color("0e5a62")
const TEAL := Color("1fa596")
const MINT := Color("9cf5d6")
const FIRE := Color("5affd0")
const GOLD := Color("f2c25c")
const PLUM := Color("6a3f9c")
const LILAC := Color("e9d2ff")
const HORN := [Color("a9793e"), Color("e9cf98"), Color("fff6dd")]
const WRIST := Vector3(0.8, 0.96, -0.08)


static func draw(b: Dictionary) -> void:
	var w := WRIST
	# Bone spars, and the leaves of skin between them.
	var spars := [
		[w, Vector3(1.28, 1.36, -0.1), Vector3(1.84, 1.5, -0.08), Vector3(2.36, 1.36, -0.02)],
		[w, Vector3(1.36, 1.08, -0.1), Vector3(1.86, 0.86, -0.07), Vector3(2.2, 0.42, 0.0)],
		[w, Vector3(1.22, 0.62, -0.09), Vector3(1.52, 0.2, -0.05), Vector3(1.64, -0.32, 0.02)],
		[w, Vector3(0.9, 0.46, -0.07), Vector3(0.98, 0.0, -0.03), Vector3(0.94, -0.52, 0.03)],
	]
	var ways := []
	for k in spars.size():
		var way := Tailor.curve(spars[k].map(func(v: Vector3) -> Vector3: return v + REAR * 0.03), 3)
		ways.append(way)
		# The leading spar runs its whole length; the rest end as claws where the leaves part.
		var reach := 1.0 if k == 0 else 0.76
		Leaf.spar(b, [way[0], Leaf.along(way, reach * 0.33), Leaf.along(way, reach * 0.66), Leaf.along(way, reach)], 0.056 - 0.004 * k, HORN, 3, 5)
	ways.append(Tailor.curve([w, Vector3(0.52, 0.5, -0.04), Vector3(0.3, 0.06, 0.0), Vector3(0.2, -0.3, 0.03)], 3))
	for k in 4:
		var one: Array = ways[k]
		var two: Array = ways[k + 1]
		Leaf.petal(b, one, two, [DEEP, TEAL, MINT.lerp(TEAL, 0.1)], GOLD, INK, [0.56, 0.54, 0.54, 0.5][k], [1.12, 1.12, 1.14, 1.08][k])
		var rib := []
		for u: float in [0.28, 0.5, 0.74, 0.98]:
			rib.append(Leaf.along(one, u).lerp(Leaf.along(two, u), 0.52) + REAR * 0.07)
		Leaf.vein(b, rib, 0.02, FIRE)
	# A tine on each of the two long spars, as an antler branches.
	Leaf.spar(b, [Vector3(1.55, 1.44, -0.11), Vector3(1.76, 1.68, -0.12), Vector3(2.04, 1.8, -0.1)], 0.036, HORN, 3, 5)
	Leaf.spar(b, [Vector3(1.98, 1.48, -0.1), Vector3(2.16, 1.6, -0.1), Vector3(2.38, 1.64, -0.08)], 0.028, HORN, 2, 5)
	# The arm: leaves falling from it, petals over them, a bone in gold bands on top.
	var arm := Tailor.curve([Vector3.ZERO, Vector3(0.34, 0.4, -0.05), w], 4)
	for k in 6:
		var u := k / 5.0
		var a := deg_to_rad(lerpf(-8.0, -92.0, u))
		Leaf.quill(b, Leaf.along(arm, lerpf(1.0, 0.2, u)) + REAR * (0.07 + 0.008 * k), Vector3(cos(a), sin(a), 0), lerpf(0.66, 0.5, u), 0.26, [DEEP, TEAL, MINT], GOLD, INK, -0.05)
	for k in 6:
		var u := k / 5.0
		var a := deg_to_rad(lerpf(4.0, -84.0, u))
		Leaf.quill(b, Leaf.along(arm, lerpf(0.98, 0.12, u)) + REAR * (0.13 + 0.008 * k), Vector3(cos(a), sin(a), 0), lerpf(0.4, 0.32, u), 0.2, [PLUM, LILAC, Color("fff8ff")], Color("fffaf0"), PLUM.darkened(0.3), 0.0, 4)
	var bone := Leaf.spar(b, [Vector3(-0.04, -0.06, -0.12), Vector3(0.32, 0.4, -0.17), w + REAR * 0.12, w + Vector3(0.12, 0.14, -0.1)], 0.085, [HORN[1], HORN[2], HORN[1]], 3, 6, 1.0)
	for u: float in [0.14, 0.44, 0.66]:
		Leaf.band(b, bone, u, 0.105, GOLD)
	# The spirit dragon's head at the wrist and the rack that grows from its brow.
	var look := Basis(Vector3.BACK, deg_to_rad(-8.0)) * Basis(Vector3.UP, deg_to_rad(112.0))
	Drake.dragon(b, w + Vector3(0.05, 0.02, -0.2), look, 0.34, {"hide": TEAL.darkened(0.1), "horn": GOLD, "gem": Color("fff2a0"), "fin": MINT}, 1)
	var crown := w + Vector3(-0.02, 0.1, -0.14)
	var beam := [crown, Vector3(0.7, 1.42, -0.16), Vector3(0.88, 1.86, -0.13), Vector3(1.34, 2.16, -0.08)]
	var rack := Leaf.spar(b, beam, 0.066, HORN, 4, 6)
	Leaf.spar(b, [Leaf.along(rack, 0.26), Vector3(0.56, 1.56, -0.15), Vector3(0.46, 1.84, -0.12)], 0.044, HORN, 3, 5)
	Leaf.spar(b, [Leaf.along(rack, 0.42), Vector3(1.04, 1.68, -0.16), Vector3(1.36, 1.8, -0.14)], 0.044, HORN, 3, 5)
	Leaf.spar(b, [Leaf.along(rack, 0.66), Vector3(0.88, 2.12, -0.13), Vector3(0.96, 2.36, -0.1)], 0.038, HORN, 3, 5)
	# Spirit fire cradled in the rack's forks.
	for q in [[Vector3(1.16, 2.26, -0.12), 0.115], [Vector3(0.67, 1.76, -0.15), 0.09], [Vector3(1.12, 1.88, -0.15), 0.08]]:
		var at: Vector3 = q[0]
		var r: float = q[1]
		Weaver.flame(b, at - Vector3(0, r * 0.7, 0), Basis(Vector3.UP, PI), r * 3.9, r * 2.3, [TEAL, FIRE, Color("e4fff6")], 0.05, true)
		Weaver.orb(b, at + Vector3(0, -r * 0.45, -r * 0.2), r * 0.98, Color("dffff2"), true, 8)


static func clasp(b: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var a := deg_to_rad(40.0 - 72.0 * k)
			Leaf.quill(b, Vector3(0.02 * side, 0, -0.1 - 0.01 * k), Vector3(cos(a) * side, sin(a), 0), 0.24, 0.13, [DEEP, TEAL, MINT], GOLD, INK, 0.0, 4)
		Leaf.spar(b, [Vector3(0.03 * side, 0.08, -0.13), Vector3(0.12 * side, 0.22, -0.13), Vector3(0.1 * side, 0.36, -0.12)], 0.028, HORN, 2, 5)
	Tailor.jewel(b, Vector3(0, 0, -0.14), Basis(Vector3.UP, PI), Vector3(0.14, 0.19, 0.07), FIRE, GOLD, "drop")
