extends RefCounted
## The wind-up of หมื่นร่มพิทักษ์สวรรค์ (★500; combat/ascend_ult/myriad_parasol_heaven.gd plays the
## rest): the caster's own umbrella opens over the head and calls the others into the sky.
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const Fx := S.Fx
const ID := "myriad_parasol_heaven"


static func telegraph(art: StarSkillArt, caster: Node3D, _skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var me := S.root(parent, caster.global_position, time + 0.4, "StarGodParasol_" + ID)
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	S.printed(me, Vector3.ZERO, 3.0, S.RAINBOW_SILK, 0.0, time + 0.35, time * 0.7, 0.8)
	S.umbrellas(me, [[S.aim(Vector3.UP * 2.6, Vector3.UP, 1.25), 0.0, 7.0, 0]], S.RED_PAPER, [0.0, 0.0, time * 0.7, 1.0], 0.0, time + 0.2, {"grow": 0.2, "from": 0.4, "fout": 0.12, "travel": Vector3.UP * 0.9, "tw": Vector2(time * 0.5, time)}, "parasol")
	me.add(S.P.get_mesh("spiral"), S.P.SILK, {"mode": 0, "prism": 1.0, "p1": 0.6, "life": time * 1.6}, Vector3.ZERO, Vector3(1.6, 3.0, 1.6), Vector3.ZERO, 0.0, time + 0.3, {"spin": Vector3(0, 4.0, 0), "fin": 0.05, "fout": 0.25})
	var fx := Fx.new(me)
	fx.petal_whirl(2.4, 1.2, 28, Fx.PINK, 0.0, time + 0.2, 0.32, 6.0, 2.2, Vector2(1.0, 0.4))
	fx.flush()
	return true


static func wave(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _index: int, _point: Vector3, _source: Vector3) -> bool:
	return true


static func finale(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _point: Vector3, _source: Vector3) -> bool:
	return true
