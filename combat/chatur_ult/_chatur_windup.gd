extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd45a"), "c_edge": Color("8a5a1a")}


static func palette(skill: Dictionary) -> Array:
	var colors: Array = ChaturSkillData.COLORS.get(String(skill.get("id", "")), ["ffd45a", "fffbe6", "3a2a10"])
	var main := Color(colors[0])
	var core := Color(colors[1])
	var shade := Color(colors[2])
	return [{"c_core": core, "c_mid": main, "c_edge": shade.lerp(main, 0.35)}, {"c_core": Color.WHITE, "c_mid": core, "c_edge": main}]


static func open(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> GodRangedKit:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return null
	var id := String(skill.get("id", ""))
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodChatur_" + id, origin - (point - origin))
	if not me:
		return null
	me.rotation = Vector3.ZERO
	me.bind(caster, id, time + 0.4, time)
	var pal := palette(skill)
	var main: Dictionary = pal[0]
	var core: Dictionary = pal[1]
	me.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 8.0, "p2": 1.0, "gain": 1.1}), Vector3.UP * 0.06, Vector3.ONE * 3.2, K.FLAT, 0.0, time + 0.35,
		{"spin": Vector3(0, 0.5, 0), "fin": 0.05, "fout": 0.2})
	me.add(K.mesh("quad"), K.GLOW, main.merged({"mode": 17, "p1": 16.0, "p2": 0.8, "gain": 1.0}), Vector3.UP * 0.08, Vector3.ONE * 2.0, K.FLAT, 0.05, time + 0.3,
		{"spin": Vector3(0, -0.9, 0), "fin": 0.05, "fout": 0.2})
	me.add(K.mesh("column"), K.GLOW, main.merged({"mode": 3, "p1": 2.6, "p2": 0.6, "gain": 0.6}), Vector3.ZERO, Vector3(0.9, 6.5, 0.9), Vector3.ZERO, time * 0.25, time * 0.8,
		{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.3})
	var fall := time * 0.45
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * float(k)
		var quarter := Vector3(sin(a), 0, cos(a)) * 3.4
		me.add(K.mesh("quad"), K.GLOW, (GOLD if k % 2 == 0 else main).merged({"mode": 10, "billboard": true, "gain": 1.2}), quarter + Vector3.UP * 8.0, Vector3.ONE * 1.3, Vector3.ZERO,
			0.05 * float(k), fall, {"travel": Vector3.DOWN * 7.4, "tw": Vector2(0.0, fall), "ease": 1, "fin": 0.05, "fout": 0.05})
		me.add(K.mesh("quad"), K.GLOW, core.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 1.1}), quarter + Vector3.UP * 0.6, Vector3.ONE * 0.9, Vector3.ZERO,
			fall + 0.05 * float(k), time - fall, {"travel": -quarter + Vector3.UP * 0.6, "tw": Vector2(0.15, time - fall), "ease": 1, "fin": 0.05, "fout": 0.1})
		me.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.7, "gain": 0.9}), quarter + Vector3.UP * 0.07, Vector3.ONE * 1.6, K.FLAT, fall + 0.05 * float(k), 0.45,
			{"fin": 0.01, "fout": 0.2})
	for k in (5 if K.lean() else 10):
		var a := TAU * float(k) / (5.0 if K.lean() else 10.0)
		var from := Vector3(sin(a) * 2.6, 0.6 + 2.2 * K.rand(float(k) + 1.3), cos(a) * 2.6)
		me.add(K.mesh("quad"), K.GLOW, core.merged({"mode": 9, "billboard": true, "gain": 1.2}), from, Vector3.ONE * 0.45, Vector3.ZERO, time * 0.3 + 0.03 * float(k), time * 0.55,
			{"travel": Vector3(0, 1.2, 0) - from, "ease": 1, "fin": 0.05, "fout": 0.1})
	return me


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	open(art, caster, skill, point, time)
	return true
