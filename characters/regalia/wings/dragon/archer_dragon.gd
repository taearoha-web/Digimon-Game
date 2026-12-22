extends RefCounted
## The archer's Dragon God pair: the wind dragon. Slim jade horns sweep out from a gold
## claw at the wrist; between them run long feather-blades, notched on the trailing side
## like a dragon's fins, and thin tails stream from the last of them.
const Leaf := preload("res://characters/regalia/wings/dragon/leaf_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const SIZE := 0.8
const BEAT := 18.0
const REAR := Vector3(0, 0, -1)
const INK := Color("053a33")
const DEEP := Color("0a5f4e")
const JADE := Color("18a878")
const WIND := Color("d6ffe9")
const SKY := Color("58d0e8")
const GLOW := Color("8dffdc")
const GOLD := Color("f2c04a")
const HORN := [Color("0a6a52"), Color("2fbf92"), Color("c9ffe6")]
const WRIST := Vector3(0.84, 0.74, -0.09)
## Feather-blades: the way they point (degrees over the horizon), how long, and how far
## towards the shoulder their root sits.
const BLADES := [[37.0, 1.74, 0.0], [21.0, 1.86, 0.0], [4.0, 1.8, 0.0], [-14.0, 1.62, 0.02], [-33.0, 1.4, 0.14], [-52.0, 1.18, 0.34], [-71.0, 0.96, 0.56]]


static func draw(b: Dictionary) -> void:
	var arm := Tailor.curve([Vector3.ZERO, Vector3(0.36, 0.38, -0.05), WRIST], 4)
	for k in BLADES.size():
		var q: Array = BLADES[k]
		var root := Leaf.along(arm, 1.0 - float(q[2])) + REAR * (0.012 * k - 0.04)
		var path := sweep(root, q[0], q[1], 0.2)
		var pale := k % 2 == 1
		_blade(b, path, 0.36, [DEEP, JADE, JADE.lerp(WIND, 0.45), WIND] if not pale else [DEEP, SKY.lerp(JADE, 0.4), SKY.lerp(WIND, 0.5), WIND])
		var line := []
		for u: float in [0.34, 0.5, 0.66, 0.84]:
			line.append(Leaf.along(path, u) + REAR * 0.062)
		Leaf.vein(b, line, 0.017, GLOW)
	# The tails that stream from the trailing blades.
	for k in 3:
		var q: Array = BLADES[4 + k]
		var from := sweep(Leaf.along(arm, 1.0 - float(q[2])) + REAR * 0.02, q[0], q[1], 0.2)
		var at := Leaf.along(from, 0.72)
		var way := deg_to_rad(float(q[0]) - 6.0)
		var d := Vector3(cos(way), sin(way), 0)
		var side := Vector3(-d.y, d.x, 0)
		var path := Tailor.curve([at, at + d * 0.32 - side * 0.05, at + d * 0.62 + side * 0.0, at + d * 0.9 + side * 0.2], 3)
		var half := Cuts.spread([0.07, 0.06, 0.05, 0.05, 0.12, 0.0], path.size(), 1.0)
		Leaf.leaf(b, path, half, half, [JADE, SKY, WIND], GOLD, INK, 0.016, 0.03)
	# Slim jade horns between the blades.
	for q in [[47.0, 1.94, 0.075], [12.5, 2.06, 0.062], [-23.0, 1.72, 0.055]]:
		var path := sweep(WRIST + REAR * 0.12, q[0], q[1], 0.26)
		var horn := Leaf.spar(b, [path[0], Leaf.along(path, 0.33), Leaf.along(path, 0.66), path[-1]], q[2], HORN, 4, 6)
		for u: float in [0.2, 0.42]:
			Leaf.band(b, horn, u, float(q[2]) * 1.35, GOLD)
	# Dragon scales over the arm, two courses.
	for row in 2:
		var n := 7 - row
		for k in n:
			var u := float(k) / (n - 1)
			var a := deg_to_rad(lerpf(30.0, -84.0, u))
			var at := Leaf.along(arm, lerpf(1.0, 0.12, u)) + REAR * (0.1 + 0.05 * row + 0.006 * k)
			var long := lerpf(0.46, 0.36, u) if row == 0 else 0.25
			Leaf.quill(b, at, Vector3(cos(a), sin(a), 0), long, 0.22 if row == 0 else 0.18, [DEEP, JADE, WIND.lerp(JADE, 0.4)] if row == 0 else [GOLD.darkened(0.2), GOLD, Color("fff0b8")], GOLD if row == 0 else Color("fff4cc"), INK if row == 0 else Color("8a5a1c"), 0.0, 4)
	# The arm bone in gold, and the claw at the wrist.
	var bone := Leaf.spar(b, [Vector3(-0.03, -0.05, -0.13), Vector3(0.35, 0.38, -0.2), WRIST + REAR * 0.14, WRIST + Vector3(0.12, 0.08, -0.12)], 0.08, [GOLD.darkened(0.15), GOLD, GOLD.lightened(0.3)], 3, 6, 1.0)
	for u: float in [0.2, 0.5]:
		Leaf.band(b, bone, u, 0.1, JADE)
	var hub := WRIST + REAR * 0.18
	Leaf.spar(b, [hub, hub + Vector3(-0.06, 0.34, 0), hub + Vector3(0.06, 0.68, 0.02), hub + Vector3(0.34, 0.94, 0.05)], 0.075, [GOLD.darkened(0.15), GOLD, Color("fff3c4")], 3, 6)
	Leaf.spar(b, [hub, hub + Vector3(-0.16, 0.14, 0), hub + Vector3(-0.2, 0.36, 0.02)], 0.05, [GOLD.darkened(0.15), GOLD, Color("fff3c4")], 3, 6)
	Tailor.jewel(b, hub + REAR * 0.05, Cuts.facing(180.0), Vector3(0.2, 0.2, 0.09), GLOW, GOLD, "round")


## A way out from [param root] at [param a] degrees, bowed under and swept up at its tip.
static func sweep(root: Vector3, a: float, long: float, bow: float) -> Array:
	var d := Vector3(cos(deg_to_rad(a)), sin(deg_to_rad(a)), 0)
	var side := Vector3(-d.y, d.x, 0)
	return Tailor.curve([root, root + d * long * 0.36 + side * bow * 0.42, root + d * long * 0.72 + side * bow * 0.5, root + d * long + side * bow * 0.05 + Vector3(0, 0, 0.05)], 3)


static func _blade(b: Dictionary, path: Array, width: float, ramp: Array) -> void:
	var n := path.size()
	var lead := Cuts.spread([0.25, 0.6, 0.78, 0.78, 0.7, 0.56, 0.4, 0.2, 0.0], n, width * 0.5)
	var trail := Cuts.spread([0.3, 0.8, 1.05, 1.16, 1.1, 0.8, 0.98, 0.72, 0.36, 0.0], n, width * 0.5)
	Leaf.leaf(b, path, lead, trail, ramp, GOLD, INK, 0.02, 0.045)


static func clasp(b: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var a := deg_to_rad(38.0 - 48.0 * k)
			Leaf.quill(b, Vector3(0.02 * side, 0, -0.09 - 0.012 * k), Vector3(cos(a) * side, sin(a), 0), 0.27 - 0.03 * k, 0.1, [DEEP, JADE, WIND], GOLD, INK, 0.0, 4)
		Leaf.spar(b, [Vector3(0.03 * side, 0.06, -0.13), Vector3(0.13 * side, 0.2, -0.14), Vector3(0.11 * side, 0.38, -0.12)], 0.028, HORN, 2, 5)
	Tailor.jewel(b, Vector3(0, 0, -0.14), Basis(Vector3.UP, PI), Vector3(0.15, 0.17, 0.07), GLOW, GOLD, "round")
