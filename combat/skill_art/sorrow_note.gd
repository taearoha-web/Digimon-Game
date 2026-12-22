extends RefCounted
## Bard Lv.15: Sorrow Note. A great blue tear swells on the lute and drifts to the foe; it
## bursts in a splash of little tears, and a sorry rain cloud is left weeping over the foe's
## head (the weakness). Cosmetic only (the projectile's own flight carries the hit).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "blue", B.BLUE, B.BLUE_HI, B.IVORY, 1.2, t)
		B.bloom(art, B.emblem("tear", B.BLUE, B.BLUE_HI, B.INK_BLUE), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.5, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	M.release(parent, skill, center, origin)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:

	var art := B.fly(parent, skill, from, to, seconds, B.emblem("tear", B.BLUE, B.BLUE_HI, B.INK_BLUE), 0.95, B.BLUE_HI, B.INK_BLUE)
	M.show(art)
	return art



static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:

	var art := B.struck(parent, skill, at, "blue", B.BLUE, B.BLUE_HI, B.INK_BLUE, B.scatter("tears", ["tear"], [[B.BLUE, B.BLUE_HI], [B.AQUA, B.AQUA_HI]], B.INK_BLUE, 9, 5.5, 3.0, 0.34), 1.15)
	if art == null: return
	art.lifetime = 1.15
	K.put(art, K.SOLID, B.sad_cloud(), "SorrowCloud", Vector3.UP * (at.y + 1.75), Vector3.ONE * 0.95, Vector3.ZERO, 1.05, {"initial": 0.2, "grow_time": 0.2, "fade_in": 0.02, "decay": 0.8, "delay": 0.08, "face_camera": true, "pulse": true}, B.FLAT)
	K.put(art, K.VEIL, B.rosette("blue", B.BLUE, B.BLUE_HI, B.IVORY), "SorrowPuddle", Vector3.UP * 0.05, Vector3.ONE * 1.35, Vector3.ZERO, 1.05, {"initial": 0.3, "grow_time": 0.25, "fade_in": 0.02, "decay": 0.65, "priority": -1})
	M.show(art)
