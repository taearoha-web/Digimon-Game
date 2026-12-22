extends RefCounted
## The shaman's book of pacts, held against the left arm (the hand at the origin, the cover
## to +Z): hide boards and a paw at first, gilt corners and clasps, a moon and an eye, then
## horns, glowing leaves and a spirit flame rising from the pages.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Shaman := preload("res://characters/regalia/summoner_regalia.gd")
const FACE := Basis.IDENTITY


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Shaman.dress(p, rank)
	if rank == Regalia.DRAGON:
		q.main = (p.dark as Color).lightened(0.06)
		q.fire = p.glow
	var g: int = q.g
	var w := 0.4 + 0.008 * g
	var h := 0.52 + 0.01 * g
	var c := Vector3(0, 0.05, 0.075)
	var cover: Color = q.main if g not in [3, 10] else q.pale
	# Two boards round a block of leaves, the spine a roll with raised bands.
	for z: float in [-0.066, 0.066]:
		_board(b, c + Vector3(0, 0, z), w, h, 0.016, cover, q.metal if g > 0 else (cover as Color).darkened(0.25))
	StarGearArt._part(b, MeshKit.box(), Color("fff2d8") if g < 6 else (q.fire as Color).lerp(Color.WHITE, 0.55), c + Vector3(0.008, 0, 0), Vector3(w - 0.03, h - 0.045, 0.104), Vector3.ZERO, g >= 6)
	Tailor.turn(b, c + Vector3(-w * 0.5, 0, 0), FACE, [Vector2(0.055, h * 0.5 + 0.004), Vector2(0.079, h * 0.5 - 0.01), Vector2(0.079, -h * 0.5 + 0.01), Vector2(0.055, -h * 0.5 - 0.004)], [cover.darkened(0.1), cover.darkened(0.2)], 9)
	for k in 3:
		Tailor.turn(b, c + Vector3(-w * 0.5, (k - 1) * h * 0.32, 0), FACE, [Vector2(0.079, 0.018), Vector2(0.089, 0.01), Vector2(0.089, -0.01), Vector2(0.079, -0.018)], [q.edge, q.metal], 9)
	var front := c + Vector3(0.012, 0, 0.086)
	# Corners.
	if g > 0:
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				var turn := Basis(Vector3.BACK, PI - atan2(x * w * 0.5, y * h * 0.5))
				Tailor.panel(b, front + Vector3(x * w * 0.45, y * h * 0.46, 0.0), Basis(Vector3.BACK, -turn.get_euler().z * 0.0) * Basis(Vector3.BACK, atan2(-x, y)), 0.11 + 0.004 * g, 0.11, [q.metal, q.edge], null, "point", 0.0, 0.14, 0.004, 0.0, 0.0, false, 3)
	# The seal: a paw, then the moon's ring with an eye.
	if g < 2:
		Tailor.panel(b, front + Vector3(0, 0.03, 0.002), FACE, 0.11, 0.14, [q.metal, q.metal], null, "round", 0.0, 0.1, 0.0, 0.0, 0.0, false, 4)
		for k in 3:
			Weaver.orb(b, front + Vector3((k - 1) * 0.062, 0.08 - 0.022 * absf(k - 1.0), 0.0), 0.024, q.metal, false, 6)
	else:
		var r := 0.105 + 0.003 * g
		Weaver.ring(b, front + Vector3(0, 0, 0.006), FACE, r, 0.013, q.metal, false, 0.0, 360.0, 22)
		Weaver.moon(b, front + Vector3(0, 0, 0.012), FACE, r * 0.88, 0.32, q.edge, false, 100.0, 0.16)
		Tailor.jewel(b, front + Vector3(0, 0.005, 0.01), FACE, Vector3(0.075, 0.075, 0.034), q.fire, q.metal, "oval")
		for k in (4 if g < 6 else 8):
			var a := TAU * k / (4.0 if g < 6 else 8.0) + PI * 0.25
			if g < 8:
				Tailor.jewel(b, front + Vector3(sin(a) * r * 1.35, cos(a) * r * 1.35, 0.002), Basis(Vector3.BACK, -a), Vector3(0.022, 0.03, 0.012), q.gem, q.metal, "drop")
			else:
				Tailor.panel(b, front + Vector3(sin(a), cos(a), 0) * r * 1.05 + Vector3(0, 0, 0.004), Basis(Vector3.BACK, PI - a), 0.085, 0.045, [q.metal, q.edge], null, "flame", 0.0, 0.2, 0.004, 0.0, 0.0, false, 4)
	# Clasps over the fore edge.
	if g >= 1:
		for y: float in ([0.0] if g < 4 else [-0.13, 0.13]):
			StarGearArt._part(b, MeshKit.box(), q.metal, c + Vector3(w * 0.5 - 0.005, y, 0), Vector3(0.05, 0.055, 0.17))
			Weaver.orb(b, c + Vector3(w * 0.5 + 0.02, y, 0.0), 0.024, q.fire, true, 7)
	# A ribbon marking the page.
	Weaver.ribbon(b, Tailor.curve([c + Vector3(0.06, -h * 0.5, 0.0), c + Vector3(0.075, -h * 0.5 - 0.08, 0.01), c + Vector3(0.06, -h * 0.5 - 0.17 - 0.006 * g, 0.0)], 3), Vector3.RIGHT, 0.036, 0.05, [q.fire if g >= 6 else q.metal, q.main], q.metal if g >= 3 else null)
	if g >= 7:
		# Horns from the upper corners and fire from the leaves.
		for s: float in [-1.0, 1.0]:
			var root := c + Vector3(s * w * 0.4, h * 0.5, 0)
			Tailor.horn(b, Tailor.curve([root, root + Vector3(s * 0.08, 0.05, 0), root + Vector3(s * 0.1, 0.17, 0.01)], 3), [0.028, 0.027, 0.025, 0.021, 0.015, 0.008, 0.001], [q.metal, q.bone], false, 7)
		for k in 3:
			Weaver.flame(b, c + Vector3((k - 1) * 0.085, h * 0.5 - 0.02, 0), Basis(Vector3.BACK, -(k - 1) * 0.25), 0.2 if k == 1 else 0.14, 0.085, [q.fire, (q.fire as Color).lightened(0.3), (q.fire as Color).lightened(0.65)], 0.015 * (k - 1))
	if rank == Regalia.DRAGON:
		DragonGearArt._dragon(b, p, "tome")
	elif g >= 10:
		Weaver.orbit(b, front + Vector3(0, 0, 0.03), Basis(Vector3.RIGHT, PI * 0.5 - 0.25), 0.27, 0.009, q.metal, [q.fire, q.edge, q.gem], 0.028, 30.0, false)


## A cover board with bevelled edges in [param rim].
static func _board(b: Dictionary, at: Vector3, w: float, h: float, thick: float, color: Color, rim: Color) -> void:
	StarGearArt._part(b, MeshKit.box(), rim, at, Vector3(w + 0.012, h + 0.012, thick * 1.2))
	StarGearArt._part(b, MeshKit.box(), color, at, Vector3(w - 0.022, h - 0.022, thick * 2.0))
