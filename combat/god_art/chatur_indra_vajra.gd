extends RefCounted
## The Lancer's ร่างเทพสงครามสี่กร, up to its release (GodSkillArt.telegraph; the change
## itself and the giant are combat/chatur_ult/chatur_indra_vajra.gd): a spear of gold is
## driven into the ground before the lancer, the earth cracks with light, chips of armour
## lift out of it and four small lights (fire, ice, lightning, light) circle in. Cosmetic.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/chatur_ult/_war_god_fx.gd")


static func warm(slicer: SceneTree = null) -> void:
	await Fx.warm(slicer)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var id := String(skill.get("id", ""))
	var origin := caster.global_position
	var way := point - origin
	way.y = 0.0
	var me := K.open(parent, origin, time + 0.35, "StarGodChatur_" + id, origin - (way if way.length() > 0.1 else Vector3.BACK))
	if not me:
		return true
	me.bind(caster, id, time + 0.35, time)
	var down := time * 0.42
	var ahead := Vector3(0, 0, 0.95)
	# The spear comes down point first and stays in the ground.
	me.add(Fx.mesh("lance"), K.SOLID, {"rim": 0.5, "whole": 1.0, "glow": Color("fff2c0"), "shadow": Color("8a4a10")}, ahead + Vector3.UP * 5.2, Vector3.ONE * 1.5, Vector3(0.12, 0, 0.05), 0.0, time + 0.3,
		{"travel": Vector3.DOWN * 5.65, "tw": Vector2(down * 0.35, down), "ease": 1, "fin": 0.08, "fout": 0.25})
	me.add(Fx.mesh("disc"), Fx.WAVE, {"kind": 4, "arc": 3.2, "span": 4.0, "seed": 6.0}, ahead + Vector3.UP * 0.07, Vector3.ONE * 3.4, Vector3.ZERO, down, time - down + 0.3, {"fin": 0.01, "fout": 0.15})
	me.add(Fx.mesh("disc"), Fx.WAVE, {"kind": 6, "arc": 3.2, "seed": 2.0}, Vector3.UP * 0.06, Vector3.ONE * 5.0, Vector3.ZERO, down * 0.6, time - down * 0.6 + 0.3, {"fin": 0.15, "fout": 0.2})
	if not K.lean():
		Fx.flakes(me, 14, 2.6, 0.2, 3.4, down, time - down + 0.3, true)
	# Four lights circle in, one of each element.
	for el in 4:
		var a := TAU * el / 4.0 + 0.6
		me.add(K.mesh("quad"), K.VEIL, (Fx.HITS[el] as Dictionary).merged({"mode": 10, "billboard": true, "gain": 1.3, "life": (time + 0.3) * 1.25}), Vector3(sin(a) * 2.3, 0.7 + 0.35 * el, cos(a) * 2.3), Vector3.ONE * 1.05, Vector3.ZERO, 0.06 * el, time + 0.25 - 0.06 * el,
			{"travel": Vector3(-sin(a) * 1.7, 1.5, -cos(a) * 1.7), "ease": 1, "fin": 0.1, "fout": 0.12})
	return true
