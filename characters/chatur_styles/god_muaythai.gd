extends RefCounted
## The flame tiger's fists: his own arms file draws them (regalia/arms/wraps_arms.gd).

const NAME := "สนับพยัคฆ์เพลิงกัลป์"
const ARMS := preload("res://characters/regalia/arms/wraps_arms.gd")


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "wraps":
		return false
	ARMS.draw(b, p, Regalia.CHATUR)
	return true
