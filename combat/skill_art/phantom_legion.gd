extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.90: Phantom Legion. A legion of shades steps out of the Assassin's shadow in a ring,
## blades drawn, and every one of them flies at a foe. The last form of Fan of Knives.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, legion(), Vector3.ZERO, 1.0, Vector3.ZERO, t, {"initial": 0.6, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98})
		paint(art, seal(), Vector3.UP * 0.04, 2.6, t, {"decay": 0.95, "spin": 3.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.8, "Legion", c.caster) if not c.lite else null
	if art:
		toon(art, legion(), Vector3.ZERO, 1.0, Vector3.ZERO, 0.4, {"pop": 0.0, "decay": 0.25})
		paint(art, seal(), Vector3.UP * 0.04, 3.0, 0.75, {"initial": 0.86, "decay": 0.5, "spin": 3.0})
		throw(art, bats(), Vector3.ZERO, 1.3, 0.8, {"gravity": -0.5, "drag": 1.0})
		M.show(art)
	return true


## Eight shades in a ring round the caster, facing out.
static func legion() -> ArrayMesh:
	return mesh("shade_legion", func(b: K.Builder):
		for i in 7:
			var out := ring_dir(i + 0.5, 7)
			var side := Vector3.UP.cross(out)
			var before := Transform3D(Basis(side, Vector3.UP, out).rotated(side, -0.2), out * 3.1 + Vector3.UP * 1.05)
			foot(b, out * 1.4, 0.0)
			place(b, phantom(), before))


## Copies a cached mesh of this kit into the one being built.
static func place(b: K.Builder, from: ArrayMesh, xf: Transform3D) -> void:
	var data := from.surface_get_arrays(0)
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var uv2: PackedVector2Array = data[Mesh.ARRAY_TEX_UV2]
	var ix: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var base := b.v.size()
	var emit := b.emit
	b.xf = xf
	for i in points.size():
		b.emit = uv2[i].x
		b.pt(points[i], normals[i], colors[i], uv[i])
	b.emit = emit
	b.xf = Transform3D.IDENTITY
	for i in range(0, ix.size(), 3):
		b.tri(base + ix[i], base + ix[i + 1], base + ix[i + 2])


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	if not fly_ok(skill): return parent
	var art := beat(parent, skill, from, seconds + linger(0.24), "Flight")
	if art == null:
		return null
	var way := lay(from, to)
	toon(art, phantom(), Vector3.ZERO, 1.05, way[0], seconds + 0.04, {"travel": to - from, "decay": 0.96, "pop": 0.0})
	ink(art, dash("legion", 1.3), STREAK, Vector3.ZERO, Vector3(0.6, 0.6, way[1]), way[0], seconds + 0.22, {"draw": seconds, "hold": 0.06, "wipe": seconds + 0.12})
	M.show(art)
	return art


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60, 5 if VfxBudget.for_hero() else 1):
		return
	var art := beat(parent, skill, at, 0.6, "Hit")
	if art == null:
		return
	slash(art, CUT, eye(art) * 0.5, 1.25, 0.8 if int(at.x * 3.0) % 2 == 0 else -0.8, 0.5, {})
	throw(art, shards(), Vector3.ZERO, 0.85, 0.6, {"gravity": 8.0})
	M.show(art)
