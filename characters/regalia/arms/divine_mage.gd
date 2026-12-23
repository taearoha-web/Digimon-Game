extends RefCounted
## เทพ: the mage's divine staff, drawn in the finish of today's outfits after the model it was
## born as: the violet orb held by four prongs, blue rings turning about it, silver wings, a
## halo and stars, on a shaft of braided indigo; now in the temple's white, night blue and
## gold, its wings risen as if to take the light up. (The hand at the origin, +Y up the shaft.)

const R := preload("res://characters/regalia/robe_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const KEY := "arms_divine_staff_mage"
const TOP := Vector3(0, 2.03, 0)
const FACE := Basis.IDENTITY
## Carried, the staff's side is turned to whoever stands before the mage: the head is set
## round the shaft, its wings open to the front and to the back.
const TURN := -76.0


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "staff":
		return false
	if not StarGearArt._cache.has(KEY):
		var own := StarGearArt._builder()
		own["motif"] = "mage"
		_staff(own)
		var b := StarGearArt._builder()
		b["motif"] = "mage"
		R.K.add(b, own, Transform3D(Basis(Vector3.UP, deg_to_rad(TURN)), Vector3.ZERO))
		StarGearArt._store(KEY, b)
	StarGearArt._attach(root, KEY)
	root.set_meta("star_gear", true)
	return true


static func _staff(b: Dictionary) -> void:
	var gold := GearFinish.metal(Color("ecc060"))
	var silver := GearFinish.metal(Color("d9e4f6"))
	var indigo := GearFinish.satin(Color("3a20a8"))
	var night := GearFinish.satin(Color("27338c"))
	var white := GearFinish.pearl(Color("fbfaff"))
	var orb := GearFinish.gem(Color("d23cff"))
	var sky := GearFinish.gem(Color("35d2ff"))
	_shaft(b, gold, indigo, night, white, orb)
	# The neck: a cup of white and blue leaves, four prongs of silver rising from it.
	for ring in 2:
		R.petals(b, Vector3(0, 1.45 + 0.05 * ring, 0), Vector2(0.05, 0.05), 6, 30.0 * ring, 360.0 + 30.0 * ring, 122.0 + 26.0 * ring, 0.25 - 0.03 * ring, 0.17 - 0.03 * ring, "leaf", gold, [night, night] if ring == 0 else [white, white], 0.05, 0.2, 0.0, 2, 0.16, night if ring == 0 else white)
	for k in 4:
		var turn := R.turned(90.0 * k + 45.0)
		var path := Tailor.curve([Vector3(0, 1.48, 0.05), Vector3(0, 1.62, 0.25), Vector3(0, 1.86, 0.33), Vector3(0, 2.12, 0.27), Vector3(0, 2.25, 0.33)], 2)
		var outs := []
		for i in path.size():
			path[i] = turn * (path[i] as Vector3)
			outs.append(turn * Vector3(0, 0.1, 1))
		R.strap(b, path, outs, [0.03, 0.042, 0.048, 0.046, 0.04, 0.033, 0.026, 0.016, 0.003], 0.03, silver, null, true)
	# The orb, a star of gold about it, light within.
	R.ball(b, TOP, 0.235, [GearFinish.gem(Color("f08cff")), orb, GearFinish.gem(Color("8a22e8"))], 13, 7)
	R.ring(b, TOP, Basis(Vector3.RIGHT, PI * 0.5), 0.24, 0.02, 0.02, gold, null, false, 12)
	R.ring(b, TOP, Basis(Vector3.RIGHT, -PI * 0.5), 0.24, 0.02, 0.02, gold, null, false, 12)
	for face in 2:
		var turn := Basis(Vector3.UP, PI * face)
		Weaver.star(b, TOP + turn.z * 0.215, turn, 0.15, 8, gold, false, 0.3, 0.2, 1.4, 1.35)
		Weaver.star(b, TOP + turn.z * 0.25, turn, 0.075, 4, Color("fbe2ff"), true, 0.22, 0.16, 1.0, 1.5)
	# The rings that turn about it: one graved and set with sky, one tilted, its small orbs.
	for face in 2:
		R.ring(b, TOP, Basis(Vector3.UP, PI * face), 0.43, 0.05, 0.04, gold, sky, false, 20)
	var tilt := Basis.from_euler(Vector3(1.2, 0.0, 0.42))
	Weaver.ring(b, TOP, tilt, 0.52, 0.014, Color("6fe6ff"), true, 0.0, 360.0, 20)
	for k in 4:
		var a := TAU * k / 4.0 + 0.5
		R.ball(b, TOP + tilt * Vector3(sin(a), cos(a), 0) * 0.52, [0.052, 0.04][k % 2], [GearFinish.gem(Color("ff6cf0")), orb], 6, 4)
	for s: float in [-1.0, 1.0]:
		_wing(b, s, TOP + Vector3(s * 0.4, -0.2, -0.015), gold, white, night, sky)
	_crest(b, gold, white, orb)
	# Silk of the temple at the neck.
	for s: float in [-1.0, 1.0]:
		var knot := Vector3(s * 0.05, 1.38, 0.02)
		R.sash(b, Tailor.curve([knot, knot + Vector3(s * 0.17, -0.16, 0.03), knot + Vector3(s * 0.13, -0.42, -0.02), knot + Vector3(s * 0.25, -0.72, 0.02)], 2), Vector3(1, 0, 0.35 * s), 0.1, [white, white, GearFinish.satin(Color("9fb2f0"))], gold, 1.4, Vector3(0, 0, 1))


## A braid of two indigo cords and a thread of gold between turned rings, the grip bound in
## white silk; a drop of the orb's stone below.
static func _shaft(b: Dictionary, gold: Color, indigo: Color, night: Color, white: Color, orb: Color) -> void:
	for part in [[-0.62, -0.23, 1.0], [0.23, 1.36, 2.9]]:
		var low: float = part[0]
		var high: float = part[1]
		var n := int(6.5 * float(part[2])) + 1
		for strand in 3:
			var thread := strand == 2
			var path := []
			var radii := []
			for i in n + 1:
				var u := float(i) / n
				var a := TAU * (float(part[2]) * u + (0.5 * strand if not thread else 0.25))
				path.append(Vector3(sin(a), 0, cos(a)) * (0.03 if not thread else 0.05) + Vector3(0, lerpf(low, high, u), 0))
				radii.append(0.036 if not thread else 0.013)
			R.tube(b, path, radii, [gold, gold] if thread else ([indigo, indigo] if strand == 0 else [night, night]), 3 if thread else 5)
	var w := 0.062
	R.lathe(b, Vector3.ZERO, FACE, [[0.26, w * 0.9, gold], [0.24, w * 1.5, gold], [0.2, w * 1.5, gold], [0.17, w * 1.1, gold], [0.17, w * 0.98, white], [0.06, w * 1.12, white], [-0.06, w * 0.98, white], [-0.17, w * 1.06, white], [-0.17, w * 1.1, gold], [-0.2, w * 1.5, gold], [-0.24, w * 1.5, gold], [-0.26, w * 0.9, gold]], 8)
	R.lathe(b, Vector3(0, 0.8, 0), FACE, [[0.045, w * 1.05, gold], [0.02, w * 1.45, gold], [-0.02, w * 1.45, gold], [-0.045, w * 1.05, gold]], 8)
	R.lathe(b, Vector3(0, 1.4, 0), FACE, [[0.11, 0.07, gold], [0.08, 0.1, gold], [0.05, 0.075, gold], [0.0, 0.105, gold], [-0.03, 0.105, gold], [-0.06, 0.07, gold]], 8)
	R.lathe(b, Vector3(0, -0.64, 0), FACE, [[0.05, 0.06, gold], [0.02, 0.098, gold], [-0.02, 0.098, gold], [-0.08, 0.05, gold]], 7)
	Weaver.crystal(b, Vector3(0, -0.69, 0), Basis(Vector3.BACK, PI), 0.11, 0.19, orb, false, 6, 0.3)


## A wing risen: five long quills of silver white dipped in sky blue, shorter ones of night
## blue over them, a scroll of gold at its bend.
static func _wing(b: Dictionary, s: float, root: Vector3, gold: Color, white: Color, night: Color, sky: Color) -> void:
	var quill := GearFinish.feather(Color("f6f9ff"))
	var tip := GearFinish.feather(Color("7fd4ff"))
	for k in 5:
		var turn := R.spun(s * lerpf(6.0, 80.0, k / 4.0))
		var long: float = [0.74, 0.75, 0.66, 0.53, 0.38][k]
		R.leaf(b, root + turn.y * 0.04 + Vector3(0, 0, -0.008 * k), turn, long, 0.155, "leaf", GearFinish.metal(Color("cfdcf4")), [quill, quill, tip], -0.05, 0.12, s * 0.07, 0.01, 4, 0.12, quill)
	for face in 2:
		# The coverts lie on both sides: the mage is mostly seen from behind.
		var near := 0.022 if face == 0 else -0.058
		var side := Basis(Vector3.UP, PI * face)
		var hand := s if face == 0 else -s
		for k in 3:
			var turn := side * R.spun(hand * lerpf(12.0, 68.0, k / 2.0))
			R.leaf(b, root + Vector3(0, 0, near), turn, [0.42, 0.4, 0.28][k], 0.135, "leaf", gold, [night, GearFinish.satin(Color("5b7cf0"))], 0.0, 0.14, hand * 0.03, 0.008, 2, 0.16)
		R.scroll(b, root + Vector3(s * 0.02, 0.0, near * 1.7), side, 0.1, 1.3, 0.024, 0.026, gold, null, 150.0, hand, false, 9)
		R.stone(b, root + Vector3(s * 0.02, 0.0, near * 1.9), side, Vector3(0.07, 0.07, 0.035), sky, gold)


## Over the ring a point of gold, the halo floating round it, and the pole star.
static func _crest(b: Dictionary, gold: Color, white: Color, orb: Color) -> void:
	R.lathe(b, TOP + Vector3(0, 0.44, 0), FACE, [[0.34, 0.006, gold], [0.2, 0.026, gold], [0.17, 0.05, gold], [0.13, 0.028, gold], [0.05, 0.055, gold], [0.0, 0.09, gold], [-0.03, 0.05, gold]], 7)
	for face in 2:
		var turn := Basis(Vector3.UP, PI * face)
		R.stone(b, TOP + Vector3(0, 0.45, 0) + turn.z * 0.055, turn, Vector3(0.09, 0.12, 0.045), orb, gold, "drop")
	for s: float in [-1.0, 1.0]:
		R.leaf(b, TOP + Vector3(s * 0.05, 0.42, 0), R.spun(s * 46.0), 0.24, 0.1, "flame", gold, [white, white], 0.0, 0.2, -s * 0.05, 0.008, 4, 0.22, gold)
	var halo := TOP + Vector3(0, 0.66, 0)
	var flat := Basis(Vector3.RIGHT, deg_to_rad(76.0))
	R.ring(b, halo, flat, 0.2, 0.02, 0.018, gold, null, true, 16)
	Weaver.ring(b, halo, flat, 0.165, 0.012, Color("8ff0ff"), true, 0.0, 360.0, 12)
	Weaver.star(b, TOP + Vector3(0, 0.82, 0), FACE, 0.1, 4, gold, false, 0.34, 0.34, 1.0, 1.5)
	for s: float in [-1.0, 1.0]:
		Weaver.star(b, TOP + Vector3(s * 0.3, 0.6, 0), FACE, 0.06, 4, Color("fff0b8"), true, 0.3, 0.2, 1.0, 1.4)
