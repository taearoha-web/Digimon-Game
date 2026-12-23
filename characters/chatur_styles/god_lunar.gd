extends RefCounted
## The Moon Goddess's crescents: the class's own arms file draws them
## (regalia/arms/crescent_arms.gd).

const NAME := "ใบจันทร์แก้วจันทรกานต์"


static func build(b: Dictionary, _p: Dictionary, kind: String) -> bool:
	if kind != "crescent":
		return false
	TwinCrescents.draw_look(b, "chatur_crescent_lunar")
	return true
