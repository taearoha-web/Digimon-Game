extends RefCounted
## Gunslinger Ascension buff (★500): ลูกโม่นิรันดร์. The Ascension's crown over the
## shooter (AscendSkillArt) and its own beat: six spectral pistols twirl round it while the
## six chambers of its cylinder light up for good (GunslingerSkillArt). Cosmetic only.
const ID := "eternal_chamber"


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	return AscendSkillArt.buff_telegraph(art, caster, skill, point, time)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	if index == 0 and is_instance_valid(parent):
		GunslingerSkillArt.chamber_crown(parent, point)
	return AscendSkillArt.buff_strike(art, parent, skill, point, index, source)
