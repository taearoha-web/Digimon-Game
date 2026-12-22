extends RefCounted
## Priest Ascension buff (★500): แสงฟื้นต่อเนื่อง. The class's support star art under the
## Ascension's crown (AscendSkillArt); cosmetic only.
const ID := "halo_of_eternity"

const GOLD := {"primary": Color("ffc22e"), "accent": Color("fff6c8"), "shade": Color("8a5a10")}

const HOLD := 2.2
const REACH := 9.0


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	return AscendSkillArt.buff_telegraph(art, caster, skill, point, time)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	AscendSkillArt.buff_strike(art, parent, skill, point, index, source)
	if index != 0 or GodSkillArt.extra_roots(1) < 1:
		return true
	var bond := AscendSkillArt._root(parent, point, HOLD, "StarAscendBond_" + ID, source, art)
	if bond:
		bond.add("god_halo", GOLD, Vector3.UP * 0.12, Vector3.ONE * REACH, Vector3.ZERO, 1.4, {"initial": 0.08, "grow_time": 0.8, "fade_in": 0.02, "spin": 0.9, "decay": 0.5, "opacity": 0.6, "veil": 0.5, "priority": -2})
		bond.add("aureole", GOLD, Vector3(0, 2.75, -0.55), Vector3.ONE * 2.7, Vector3.ZERO, HOLD, {"initial": 0.15, "grow_time": 0.22, "fade_in": 0.03, "decay": 0.75, "face_camera": true, "pulse": true, "opacity": 0.8, "veil": 0.3, "priority": -1})
		bond.add("feathers", GOLD, Vector3.UP * 0.4, Vector3(2.4, 3.2, 2.4), Vector3.ZERO, HOLD, {"initial": 0.6, "travel": Vector3.UP * 1.3, "decay": 0.7, "veil": 0.45})
		bond._draw()
	return true
