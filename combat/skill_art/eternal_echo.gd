extends RefCounted
## Bard Lv.80: Eternal Echo (เสียงก้องนิรันดร์). A golden bell banded in aqua hangs over the
## Bard. On the release it swings and tolls: a great band of its sound rolls out, and the echo
## skips from foe to foe (the real chain's links) on wide ribbons of staff lines, ringing
## again on each in bold bands. Cosmetic only.
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	c.fit = K.frame(parent, origin, origin, 5.0, 0.0)
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.bell(), "EchoBell", Vector3(0, 4.7, 0.5), Vector3.ONE * 0.66, Vector3(0, 0, -0.1), t, {"initial": 0.2, "grow_time": 0.6, "fade_in": 0.06, "decay": 0.99, "turn": Vector3(0, 0, 0.5)}, B.FLAT)
		B.gather(art, "aqua", B.AQUA, B.AQUA_HI, B.IVORY, 1.9, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	c.fit = K.frame(parent, origin, origin, 5.0, 0.0)
	var art := c.open(origin, 1.0, "Toll", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.bell(), "EchoToll", Vector3(0, 4.7, 0.5), Vector3.ONE * 0.66, Vector3(0, 0, 0.4), 0.95, {"initial": 1.0, "fade_in": 0.002, "decay": 0.8, "turn": Vector3(0, 0, -0.8)}, B.FLAT)
		K.put(art, K.VEIL, B.waves("aqua_ring", B.AQUA, B.AQUA_HI, B.INK_BLUE, 3, true), "EchoTollRing", Vector3(0, 3.7, 0.9), Vector3.ONE * 1.7, Vector3.ZERO, 0.6, {"initial": 0.3, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45, "face_camera": true})
		K.put(art, K.VEIL, B.rosette("aqua", B.AQUA, B.AQUA_HI, B.IVORY), "EchoPrint", Vector3.UP * 0.05, Vector3.ONE * 2.0, Vector3.ZERO, 0.9, {"initial": 1.0, "fade_in": 0.01, "spin": 1.6, "decay": 0.6, "priority": -1})
		K.put(art, K.VEIL, B.waves("aqua_flat", B.AQUA, B.AQUA_HI, B.INK_BLUE, 2, true), "EchoRoll", Vector3.UP * 0.1, Vector3.ONE * 5.0, Vector3(-PI / 2, 0, 0), 0.6, {"initial": 0.2, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(art)
	return true


## One leap of the chain.
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:

	var c := M.beat(parent, skill, from)
	var art := c.open(from, 0.5, "Leap", null)
	if art == null: return
	art.rotation.y = 0.0
	M.span(art, K.VEIL, B.wake("wake_aqua", B.AQUA_HI, B.INK_BLUE), "EchoWake", to, from, 1.5, 0.45, {"initial": 1.0, "fade_in": 0.02, "decay": 0.5})
	K.put(art, K.SOLID, B.emblem("note", B.AQUA, B.AQUA_HI, B.INK_BLUE), "EchoRider", Vector3.DOWN * 0.4, Vector3.ONE * 1.05, Vector3.ZERO, 0.16, {"initial": 1.0, "travel": to - from, "fade_in": 0.01, "decay": 0.95, "face_camera": true, "front": true}, B.FLAT)
	M.show(art)



static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:

	if not M.contact_ok(String(skill.id), 80, 6 if VfxBudget.for_hero() else 2):
		return
	var c := M.beat(parent, skill, at)
	var art := c.open(Vector3(at.x, 0.0, at.z), 0.9, "Ring", null)
	if art == null: return
	art.rotation.y = 0.0
	K.put(art, K.SOLID, B.pop("aqua", B.AQUA, B.INK_BLUE), "EchoPop", Vector3.UP * at.y + B.front(art), Vector3.ONE * 1.2, Vector3.ZERO, 0.26, {"initial": 0.35, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.6, "face_camera": true}, B.FLAT)
	K.put(art, K.VEIL, B.waves("aqua_ring", B.AQUA, B.AQUA_HI, B.INK_BLUE, 3, true), "EchoRing", Vector3.UP * at.y + B.front(art, 0.6), Vector3.ONE * 1.8, Vector3.ZERO, 0.6, {"initial": 0.2, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.5, "face_camera": true})
	K.put(art, K.SOLID, B.emblem("pair", B.GOLD, B.GOLD_HI), "EchoNote", Vector3.UP * (at.y + 0.5) + B.front(art, 0.6), Vector3.ONE * 0.6, Vector3.ZERO, 0.85, {"initial": 0.3, "grow_time": 0.2, "fade_in": 0.01, "decay": 0.65, "face_camera": true, "travel": Vector3.UP * 1.2, "delay": 0.05}, B.FLAT)
	M.show(art)
