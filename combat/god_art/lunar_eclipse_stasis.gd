extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Ult := preload("res://combat/ascend_ult/lunar_eclipse_stasis.gd")
const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")
const ID := "lunar_eclipse_stasis"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var origin := caster.global_position
	var p := LunarSkillArt.pal(int(skill.get("moon_side", LunarPhase.shown(caster))))
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodLunar_" + ID, origin - (point - origin))
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	LunarSkillArt._sigil(me, Vector3.ZERO, 2.4, p, 0.0, time + 0.35, 8, -1.2, 0.5)
	LunarSkillArt._column(me, Vector3.ZERO, 1.0, 7.0, p.light, 0.1, time * 0.8, 0.4, {"grow": 0.3, "from": 0.3})
	for s in [1.0, -1.0]:
		var look: Dictionary = LunarSkillArt.BLADE[LunarSkillArt.FULL if s > 0.0 else LunarSkillArt.NEW]
		me.add(Meshes.get_mesh("blade"), K.SOLID, look.merged({"motion": 0}), Vector3(s * 0.6, 2.1, 0.3), Vector3.ONE * 0.5, Vector3(0, 0, PI * 0.5), 0.05, time + 0.2,
			{"grow": 0.2, "from": 0.2, "fin": 0.05, "fout": 0.2, "spin": Vector3(0, s * 4.0, 0)})
	for k in (2 if K.lean() else 3):
		var start := time * (0.1 + 0.25 * float(k))
		me.add(K.mesh("quad"), K.GLOW, Ult.GOLD.merged({"mode": 5, "p1": 40.0, "gain": 0.8}), Vector3.UP * (0.07 + 0.005 * k), Vector3.ONE * Ult.REACH, K.FLAT, start, time * 0.45,
			{"to": Vector3.ONE * 0.12, "fin": 0.1, "fout": 0.1, "spin": Vector3(0, -0.8, 0)})
	_rise(parent, caster, time)
	return true


static func _rise(parent: Node3D, caster: Node3D, time: float) -> void:
	var frame := Ult.eclipse_frame(caster, caster is Hero)
	var at: Vector3 = frame[0]
	var s: float = frame[2]
	var c := K.open(parent, at, time + 0.15, "StarGodMoon_" + ID, at)
	if not c:
		return
	c.global_basis = frame[1]
	c.bind(caster, ID, time + 0.15, time)
	var life := time + 0.12
	var ease := {"grow": time * 0.6, "from": 0.3, "fin": 0.25, "fout": 0.05}
	c.add(K.mesh("quad"), K.VEIL, Ult.CLOCK_FACE.merged({"mode": 0, "p1": 0.35, "gain": 0.7}), Vector3(0, 0, 0.1), Vector3.ONE * s * 1.75, Vector3.ZERO, 0.0, life, ease.merged({"priority": -2}))
	c.add(Meshes.get_mesh("moon"), K.SOLID, Ult.BRIGHT_MOON, Vector3(0, -s * 0.5, 0), Vector3.ONE * s * 0.26, Vector3(PI * 0.5, 0, 0), 0.0, life,
		ease.merged({"travel": Vector3(0, s * 0.5, 0), "tw": Vector2(0.0, time * 0.7), "ease": 2}))
	c.add(K.mesh("quad"), K.GLOW, Ult.CLOCK_GOLD.merged({"mode": 18, "p1": Ult.HANDS_FROM, "gain": 1.15}), Vector3(0, 0, -s * 0.3), Vector3.ONE * s * 1.45, Vector3.ZERO, time * 0.3, life - time * 0.3,
		{"grow": time * 0.5, "from": 0.2, "fin": 0.15, "fout": 0.05})


static func wave(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _index: int, _point: Vector3, _source: Vector3) -> bool:
	return true


static func finale(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _point: Vector3, _source: Vector3) -> bool:
	return true
