extends RefCounted
## The wind-up of ป้อมปราการเดินได้: the mechanic slams his hammer down, and the plan of the
## fortress draws itself in light, first on the ground, then standing in the air round him
## (_fort_rig.gd, which the ult builds the real thing in).

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Rig := preload("res://combat/chatur_ult/_fort_rig.gd")
const LINE := {"c_core": Color("f0fdff"), "c_mid": Color("bfeeff"), "c_edge": Color("4ab4e8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffc552"), "c_edge": Color("a05a14")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster) or caster.get_parent() != parent:
		return false
	var id := String(skill.get("id", ""))
	var at := caster.global_position
	var g := K.open(parent, at, time + 0.7, "StarGodChatur_" + id, at)
	if g:
		g.rotation = Vector3.ZERO
		g.bind(caster, id, time + 0.4, time)
		var slam := time * 0.3
		g.add(K.mesh("quad"), K.VEIL, {"mode": 0, "p1": 1.3, "gain": 0.7, "c_core": Color("1c5f9a"), "c_mid": Color("17508a"), "c_edge": Color("12386a")}, Vector3.UP * 0.12, Vector3.ONE * 4.8, K.FLAT, slam, time + 0.5 - slam,
			{"grow": 0.3, "from": 0.2, "fin": 0.1, "fout": 0.35, "priority": -2})
		g.add(K.mesh("quad"), K.VEIL, LINE.merged({"mode": 17, "p1": 14.0, "p2": 0.16, "gain": 1.0}), Vector3.UP * 0.14, Vector3.ONE * 4.1, K.FLAT, slam + 0.05, time + 0.45 - slam,
			{"grow": 0.35, "from": 0.3, "spin": Vector3(0, 0.35, 0), "fin": 0.05, "fout": 0.3})
		g.add(K.mesh("quad"), K.VEIL, LINE.merged({"mode": 17, "p1": 8.0, "p2": 0.2, "gain": 1.0}), Vector3.UP * 0.15, Vector3.ONE * 2.3, K.FLAT, slam + 0.12, time + 0.38 - slam,
			{"grow": 0.3, "from": 0.3, "spin": Vector3(0, -0.6, 0), "fin": 0.05, "fout": 0.3})
		# The hammer's blow: a ring, a flash of sparks.
		g.add(K.mesh("quad"), K.VEIL, GOLD.merged({"mode": 1, "p1": 0.7, "gain": 1.0}), Vector3.UP * 0.16, Vector3.ONE * 4.6, K.FLAT, slam, 0.5, {"fin": 0.01, "fout": 0.25})
		var front := Vector3(sin(_yaw(caster)), 0, cos(_yaw(caster))) * 0.9
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.3}), front + Vector3.UP * 0.3, Vector3.ONE * 1.5, Vector3.ZERO, slam, 0.3, {"fin": 0.01, "fout": 0.2})
	var own := caster is Hero
	if own or not K.lean():
		var rig := Rig.new()
		parent.add_child(rig)
		rig.setup(own, true)
		rig.stand(at, _yaw(caster))
		rig.plan(caster, time)
		caster.set_meta(WalkingFort.PLAN, weakref(rig))
	return true


static func _yaw(caster: Node3D) -> float:
	return WalkingFort.yaw_of(caster)
