extends RefCounted
## Vishvakarman's hammer: his own arms file draws it (regalia/arms/hammer_arms.gd).

const NAME := "ค้อนสุริยกรรมวิษณุกรรม"
const ARMS := preload("res://characters/regalia/arms/hammer_arms.gd")


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "hammer":
		return false
	ARMS.draw(b, p, Regalia.CHATUR)
	return true
