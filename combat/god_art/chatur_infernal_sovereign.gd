extends RefCounted
## The wind-up of หงส์เพลิงหมื่นดาบ (combat/chatur_ult/chatur_infernal_sovereign.gd): the hero drives
## a sword of fire into the ground and the earth splits from it in the shape of two wings, the
## phoenix's own, in which it will rise. Cosmetic only.

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Stage := preload("res://combat/chatur_ult/_phoenix_stage.gd")
## When the sword strikes the ground, of the whole wind-up.
const STRUCK := 0.42


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var origin := caster.global_position
	origin.y = 0.0
	var id := String(skill.get("id", ""))
	var me := K.open(parent, origin, time + 0.3, "StarGodPhoenix_" + id, origin)
	if not me:
		return true
	me.bind(caster, id, time, time)
	var camera := caster.get_viewport().get_camera_3d()
	var to := camera.global_position - origin if camera else Vector3.BACK
	var yaw := atan2(to.x, to.z)
	me.rotation = Vector3(0, yaw, 0)
	# The skill goes on from here (its stage_open).
	me.set_meta(&"phoenix_of", caster.get_instance_id())
	var strike := time * STRUCK
	var whole := time + 0.3
	if caster is Hero:
		me.add(Stage.mesh("card"), Stage.CUT, {"dusk": true}, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, strike, whole - strike, {"fin": time - strike, "fout": 0.02, "priority": -13})
	me.add(Stage.mesh("ground"), Stage.FIRE, {"mode": Stage.GROUND, "ring": Vector4(0, 0, 6.0, 0.5)}, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, strike, whole - strike, {"fin": time - strike, "fout": 0.02, "priority": -8})
	me.add(Stage.mesh("cracks"), Stage.FIRE, {"mode": Stage.CRACK}, Stage.SPLIT, Vector3.ONE, Vector3.ZERO, strike, whole - strike,
		{"fin": 0.02, "fout": 0.02, "priority": -7, "curves": {"lit": [0.0, 0.6, (time - strike) * 0.85, 10.0], "clock": [0.0, 0.0, whole, whole]}})
	var pose := Transform3D(Stage._blade(Vector3(0.1, 1.0, 0.02), Vector3(0.0, 0.1, 1.0)) * Basis.from_scale(Vector3.ONE * 1.08), Vector3.DOWN * 0.45)
	var drop := strike * 0.45
	me.swarm(Stage.mesh("sword"), Stage.STEEL, {}, [pose], [Color(0.0, 0.55, 0.3, 0.0)], strike - drop, whole - strike + drop,
		{"at": Stage.PLANTED + Vector3.UP * 5.0, "travel": Vector3.DOWN * 5.0, "tw": Vector2(0.0, drop), "ease": 1, "fin": 0.02, "fout": 0.02, "priority": -3})
	me.swarm(Stage.mesh("card"), Stage.FIRE, {"mode": Stage.CARD}, [Transform3D.IDENTITY], [Color(0.0, 99.0, 0.4, 2.2)], strike, whole - strike,
		{"at": Stage.PLANTED, "fin": 0.01, "fout": 0.02, "priority": -1, "curves": {"clock": [0.0, 0.0, whole, whole]}})
	return true
