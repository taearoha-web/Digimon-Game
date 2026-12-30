extends RefCounted
## The wind-up of มังกรขดพิทักษ์: the Defender plants a great jade shield, a seal opens round
## it on the ground, the marks of its four guardians light up one by one to a heartbeat, and
## the light in it grows until the dragon breaks out (chatur_four_guardians.gd).

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const Dragon := preload("res://combat/chatur_ult/_coil_dragon.gd")
const Windup := preload("res://combat/chatur_ult/_chatur_windup.gd")
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd45a"), "c_edge": Color("8a5a1a")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var at := Kit.flat(caster.global_position)
	var ahead := Kit.facing(caster)
	var g := K.open(parent, at + ahead * 1.1, time + 0.1, "StarGodChatur_" + String(skill.get("id", "")), at)
	if g == null:
		return true
	g.bind(caster, String(skill.get("id", "")), time + 0.1, time)
	var jade: Dictionary = Windup.palette(skill)[0]
	var lands := time * 0.24
	# The shield comes down before the caster, point first, and stands.
	var stands := time + 0.04 - lands * 0.35
	var beats := [lands, 0.0]
	var marks := [lands, 0.0]
	for i in 4:
		var t := lerpf(lands + 0.08, time * 0.88, float(i) / 3.0)
		beats.append_array([t, 0.12 * float(i), t + 0.07, 0.75, t + 0.2, 0.1 + 0.14 * float(i)])
		marks.append_array([t, float(i), t + 0.08, float(i + 1)])
	beats.append_array([time, 1.0])
	# (Its face to the camera: it is where the marks light up.)
	var cam := g.toward_camera()
	g.add(Dragon.great_shield(), Dragon.SHIELD, {}, Vector3(0, 4.6, 0), Vector3.ONE * 1.6, Vector3(-0.12, atan2(cam.x, cam.z), 0), lands * 0.35, stands,
		{"grow": 0.12, "from": 0.6, "travel": Vector3.DOWN * 4.8, "tw": Vector2(0.0, lands * 0.65), "ease": 1, "fin": 0.04, "fout": 0.03, "curves": {"beat": beats, "marks": marks}})
	g.add(K.mesh("quad"), K.VEIL, jade.merged({"mode": 17, "p1": 4.0, "p2": 3.2, "gain": 2.4}), Vector3.UP * 0.2, Vector3.ONE * 5.0, K.FLAT, lands, time - lands + 0.08,
		{"spin": Vector3(0, 0.35, 0), "fin": 0.02, "fout": 0.1})
	g.add(K.mesh("quad"), K.VEIL, jade.merged({"mode": 0, "p1": 1.1, "gain": 0.55}), Vector3.UP * 0.19, Vector3.ONE * 5.0, K.FLAT, lands, time - lands + 0.08,
		{"grow": 0.3, "from": 0.2, "fin": 0.08, "fout": 0.1, "priority": -1})
	g.add(K.mesh("quad"), K.VEIL, GOLD.merged({"mode": 5, "p1": 24.0, "gain": 1.6}), Vector3.UP * 0.21, Vector3.ONE * 5.6, K.FLAT, lands, time - lands + 0.08,
		{"grow": 0.25, "from": 0.2, "fin": 0.05, "fout": 0.1})
	g.add(K.mesh("quad"), K.VEIL, GOLD.merged({"mode": 1, "p1": 0.9, "gain": 0.8}), Vector3.UP * 0.22, Vector3.ONE * 5.0, K.FLAT, lands, 0.45, {"fin": 0.01, "fout": 0.2})
	# The heartbeat runs out over the ground.
	for i in 4:
		var t := lerpf(lands + 0.08, time * 0.88, float(i) / 3.0)
		g.add(K.mesh("quad"), K.VEIL, jade.merged({"mode": 1, "p1": 0.7, "gain": 0.5 + 0.12 * float(i)}), Vector3.UP * 0.23, Vector3.ONE * (4.6 + 1.3 * float(i)), K.FLAT, t, 0.5, {"fin": 0.01, "fout": 0.25})
	var own := Kit.own(caster)
	var ref: WeakRef = weakref(g)
	for i in 4:
		var t := lerpf(lands + 0.08, time * 0.88, float(i) / 3.0)
		var beat := g.create_tween()
		beat.tween_interval(t)
		beat.tween_callback(func():
			if is_instance_valid(ref.get_ref()):
				Kit.sound(own, at, &"heart", -4.0 + float(i)))
	var thud := g.create_tween()
	thud.tween_interval(lands)
	thud.tween_callback(func(): Kit.sound(own, at, &"shield_quake", -8.0))
	return true
