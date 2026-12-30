extends RefCounted
## The wind-up of the Priest's ฝ่ามือสวรรค์: the priest raises an open palm, lines of gold run up
## the arm, and over it a small golden hand opens the same way, the sun in its palm waking; at
## the release it shoots up into the sky, for the great one to come down.

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Palm := preload("res://combat/chatur_ult/_heaven_palm.gd")
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd45a"), "c_edge": Color("c07a1a")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return false
	var id := String(skill.get("id", ""))
	var at := Vector3(caster.global_position.x, 0.0, caster.global_position.z)
	var me := K.open(parent, at, time + 0.45, "StarGodChatur_" + id, at + Vector3.BACK)
	if not me:
		return false
	me.rotation = Vector3.ZERO
	me.bind(caster, id, time + 0.4, time)
	Palm.warm()
	var lean := K.lean()
	var cam := me.toward_camera()
	# Its own sun on the ground, turning.
	me.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 16.0, "p2": 0.9, "gain": 1.1}), Vector3.UP * 0.07, Vector3.ONE * 2.3, K.FLAT, 0.0, time + 0.2,
		{"grow": time * 0.7, "from": 0.2, "spin": Vector3(0, 0.7, 0), "fin": 0.1, "fout": 0.2})
	# Gold runs up the body and the raised arm.
	me.add(K.mesh("helix"), K.GLOW, GOLD.merged({"mode": 16, "p1": 1.5, "gain": 1.25}), Vector3.UP * 0.1, Vector3(0.75, 0.95, 0.75), Vector3.ZERO, time * 0.12, time * 0.95,
		{"spin": Vector3(0, 5.0, 0), "travel": Vector3.UP * 0.9, "tw": Vector2(0.0, time * 0.9), "fin": 0.12, "fout": 0.2})
	# The hand over the hand.
	# A constant is read-only: the material gets a copy of its own.
	var hold: Array = Palm.HOLD.flat
	var lit := time * 0.55
	var turn := Vector3(deg_to_rad(28.0), atan2(cam.x, cam.z) + PI, 0.0)
	me.add(Palm._mesh("hand"), Palm.SKIN, {"ornament": load(Palm.DIR + "ornament.png"), "glass": 0.0, "pose": (hold[0] as Array).duplicate(), "oppose": hold[1], "cloud": Vector2(0.5, 0.95)},
		Vector3.UP * 2.75, Vector3.ONE * 0.82, turn, time * 0.18, time * 0.82 + 0.34,
		{"grow": time * 0.5, "from": 0.05, "travel": Vector3.UP * 15.0, "tw": Vector2(time * 0.78, time * 0.82 + 0.34), "ease": 1, "fin": 0.12, "fout": 0.08, "priority": 1})
	if not lean:
		me.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 14.0, "p2": 0.4, "gain": 0.75}), Vector3.UP * 3.4 - cam * 0.5, Vector3.ONE * 2.1, Vector3(0.0, atan2(cam.x, cam.z), 0.0), lit, time - lit + 0.05,
			{"grow": 0.25, "from": 0.2, "spin": Vector3(0, 0, 0.8), "fin": 0.1, "fout": 0.15})
	# The way it leaves by.
	me.add(K.mesh("column"), K.GLOW, GOLD.merged({"mode": 3, "p1": 3.0, "p2": 0.8, "gain": 0.8}), Vector3.UP * 1.0, Vector3(0.5, 12.0, 0.5), Vector3.ZERO, time - 0.04, 0.4,
		{"fin": 0.03, "fout": 0.3})
	return true
