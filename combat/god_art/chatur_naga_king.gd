extends RefCounted
## The wind-up of อัญเชิญจิ้งจอกเก้าหาง (cosmetic): nine foxfires light beside the summoner and paint
## a small shrine gate full of light; at the release the fox leaps out of it
## (combat/chatur_ult/chatur_naga_king.gd).

const ULT := preload("res://combat/chatur_ult/chatur_naga_king.gd")
const Fx := preload("res://combat/fox_summon_fx.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var gate := ULT.gate_for(caster, point)
	caster.set_meta(ULT.GATE_META, [gate[0], gate[1], GameClock.msec()])
	# A cast broken off takes its gate with it.
	var me := K.open(parent, gate[0], time + 1.0, "StarGodChatur_" + String(skill.get("id", "")), gate[0])
	if me == null:
		return true
	me.rotation = Vector3.ZERO
	me.bind(caster, String(skill.get("id", "")), time, time)
	var own := caster is Hero
	var tier := 1
	if own:
		tier = 2 if VfxBudget.quality() > 0 and MemoryGuard.pressure == 0 else 1
	Fx.gate(me, gate[0], gate[1], lerpf(1.0, ULT.size_of(caster, skill), 0.5), time * 0.9, time, tier)
	return true
