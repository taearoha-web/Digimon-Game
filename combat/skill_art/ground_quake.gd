extends RefCounted
## Defender Lv.20 "Ground Quake" (4.5 m, slow): the shield's edge splits the ground. Wind-up: a
## shield rises over the defender. Release: it is driven into the ground, a star of cracks
## opens to the rim and two rings of slabs jump up out of the grass.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.8, "stone", T.ROCK, T.LAPIS)
	if r:
		T.face(r, T.shield("tower", T.STEEL, T.GOLD, "tower"), Vector3(0, 2.6, 0) - r.toward_camera() * 0.4, 0.75, 0.0, duration + 0.02, {"travel": Vector3(0, 0.6, 0), "tw": Vector2(0, duration), "ease": 2, "scale_curve": [0.0, 0.2, duration * 0.5, 1.0], "fout": 0.01}, {}, 0.0, 0.0)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.25)
	var r := c.root(T.ground(origin), 1.15, "Quake", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var reach := float(skill.get("radius", 4.5))
	T.face(r, T.shield("tower", T.STEEL, T.GOLD, "tower"), Vector3(0, 3.1, 0) - cam * 0.75, 0.85, 0.0, 0.9, {"travel": Vector3(0, -2.2, 0), "tw": Vector2(0, 0.05), "ease": 1, "scale_curve": [0.0, 1.0, 0.06, 1.15, 0.14, 1.0, 0.7, 1.0, 0.9, 0.1], "fout": 0.06}, {}, 0.0, 0.0)
	T.printed(r, T.cracks("stone", T.CLEFT), reach, 0.0, 1.0, 0.0, {"fout": 0.3})
	T.shock(r, Vector3.ZERO, reach, T.ROCK, 0.0, 0.5, 1.0)
	T.shock(r, Vector3.UP * 0.01, reach * 0.75, T.GOLD, 0.1, 0.4, 0.5)
	T.upheaval(c, r, [[8, reach * 0.5, 0.9], [12, reach * 0.92, 1.25]], 0.42)
	var fx := T.bits(c, r)
	fx.wave("rock", Vector3.ZERO, reach * 0.7, 12, T.STONE, 0.02, 0.55, 0.36, 0.8)
	fx.flush()
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 0.8, "stone", T.STONE, T.IVORY, "rock")
