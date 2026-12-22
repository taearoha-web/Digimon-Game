extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Ult := preload("res://combat/ascend_ult/iron_titan_judgment.gd")
const Fx := preload("res://combat/mechanic_art/mech_fx.gd")
const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")
const ID := "iron_titan_judgment"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodMech_" + ID, origin - (point - origin))
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	MechanicSkillArt._seal(me, Vector3.ZERO, 2.4, Ult.GOLD, MechanicSkillArt.GOLD_LOOK, 0.0, time + 0.35, -1.2, 0.45)
	me.add(K.mesh("column"), K.GLOW, Ult.FIRE.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.4}), Vector3.ZERO, Vector3(1.0, 6.5, 1.0), Vector3.ZERO, 0.1, time * 0.8,
		{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.3})
	MechanicSkillArt._hammer(me, Vector3(0.35, 1.3, 0.1), 0.6, MechanicSkillArt.GOLD_LOOK, 0.0, [0.0, -0.2, time, -0.35], 0.05, time + 0.2,
		{"grow": 0.2, "from": 0.3, "fout": 0.2})
	for k in (2 if K.lean() else 3):
		var start := time * (0.1 + 0.25 * float(k))
		me.add(K.mesh("quad"), K.GLOW, Ult.GOLD.merged({"mode": 5, "p1": 40.0, "gain": 0.8}), Vector3.UP * (0.07 + 0.005 * k), Vector3.ONE * Ult.REACH, K.FLAT, start, time * 0.45,
			{"to": Vector3.ONE * 0.12, "fin": 0.1, "fout": 0.1, "spin": Vector3(0, 0.8, 0)})
	var fx := Fx.new(me)
	fx.gather(Vector3(0.35, 3.0, 0.1), 2.0, 14, Ult.SPARK, 0.0, time)
	fx.steam(Vector3(0, 1.5, -0.45), 4, 0.0, 0.9, 0.6, 1.6, 0.3)
	fx.flush()
	_parts(parent, caster, point, time)
	return true


static func _parts(parent: Node3D, caster: Node3D, point: Vector3, time: float) -> void:
	if GodSkillArt.extra_roots(1) < 1:
		return
	var at := Vector3(point.x, 0, point.z)
	var p := K.open(parent, at, time + 0.2, "StarGodParts_" + ID, at)
	if not p:
		return
	p.rotation = Vector3.ZERO
	p.bind(caster, ID, time + 0.2, time)
	var n := 6 if K.lean() else 9
	var meet := Vector3.UP * 3.2
	for k in n:
		var a := TAU * float(k) / float(n)
		var ring := meet + Vector3(sin(a), 0, cos(a)) * 1.6
		var from := ring + Vector3(sin(a) * 4.0, 7.0 + 2.0 * K.rand(float(k)), cos(a) * 4.0)
		var kind: String = ["plate", "gear", "nut"][k % 3]
		var size: float = [0.9, 0.7, 0.3][k % 3]
		var start := time * 0.08 * float(k % 4)
		p.add(Meshes.get_mesh(kind), K.SOLID, MechanicSkillArt.STEEL_LOOK if k % 3 != 1 else MechanicSkillArt.BRASS_LOOK, from, Vector3.ONE * size, Vector3(0, a, 0), start, time + 0.12 - start,
			{"travel": ring - from, "tw": Vector2(start, start + time * 0.6), "ease": 2, "fin": 0.05, "fout": 0.08, "spin": Vector3(1.5, 2.0, 0)})
	p.add(K.mesh("quad"), K.GLOW, Ult.GOLD.merged({"mode": 5, "p1": 24.0, "gain": 0.9}), meet, Vector3.ONE * 2.0, K.FLAT, time * 0.5, time * 0.5 + 0.1,
		{"grow": time * 0.4, "from": 0.2, "fin": 0.05, "fout": 0.08, "spin": Vector3(0, 2.0, 0)})
	var fx := Fx.new(p)
	fx.steam(Vector3.ZERO, 5, time * 0.3, 1.0, 1.0, 1.4, 1.2)
	fx.flush()


static func wave(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _index: int, _point: Vector3, _source: Vector3) -> bool:
	return true


static func finale(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _point: Vector3, _source: Vector3) -> bool:
	return true
