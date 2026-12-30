extends RefCounted
## The wind-up of the Dark Lord's Chatur skill: he lifts the arm his raven sits on, it spreads
## its wings there, and their eyes take light together; black feathers rise round them out of a
## pool of black fire. (combat/chatur_ult/chatur_lord_yama.gd is the rest.)
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/chatur_ult/_raven_fx.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var bird := DarkRaven.of(caster)
	if bird != null and bird.away == DarkRaven.Away.HERE:
		bird.rouse(time + 0.1)
	var id := String(skill.get("id", ""))
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.3, "StarGodChatur_" + id, origin - (point - origin))
	if not me:
		return true
	me.rotation = Vector3.ZERO
	me.bind(caster, id, time + 0.3, time)
	me.add(K.mesh("quad"), K.VEIL, Fx.DARK_FIRE.merged({"mode": 0, "p1": 1.2, "gain": 0.8}), Vector3.UP * 0.05, Vector3.ONE * 3.6, K.FLAT, 0.0, time + 0.25, {"grow": 0.5, "from": 0.2, "fin": 0.05, "fout": 0.2})
	me.add(K.mesh("quad"), K.GLOW, Fx.VIOLET.merged({"mode": 1, "p1": 0.7, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * 4.2, K.FLAT, time * 0.55, 0.6, {"fin": 0.02, "fout": 0.25})
	var visual := MuayThai.visual_of(caster)
	if visual != null:
		# Both pairs of eyes, on the same beat.
		var hand := visual.perch_point() + Vector3.UP * 0.9 - me.global_position
		var head := visual.global_position + Vector3.UP * 1.55 + visual.global_basis.z.normalized() * 0.34 - me.global_position
		for spot: Vector3 in [hand, head]:
			me.add(K.mesh("quad"), K.GLOW, Fx.VIOLET.merged({"mode": 9, "billboard": true, "gain": 1.2}), spot, Vector3.ONE * 0.85, Vector3.ZERO, time * 0.5, time * 0.5, {"grow": 0.2, "from": 0.2, "fin": 0.05, "fout": 0.12, "priority": 2})
	Fx.feathers(parent, origin + Vector3.UP * 0.2, 20, 1.9, 4.2, 0.85, time + 0.5, 0.1, time * 0.4)
	Fx.flames(parent, origin, 12, 2.3, time * 1.15, 1.6, 0.4)
	return true
