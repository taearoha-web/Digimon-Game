extends RefCounted
## Bard Lv.1: Staccato Shot. Three short notes, rose, gold and aqua, plucked off the lute one
## behind the other: they fly on a wake of staff lines and pop on the foe like a comic star.
## Cosmetic only (the projectile's own flight carries the hit).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.15, t)
		B.bloom(art, B.emblem("note", B.ROSE, B.ROSE_HI), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.55, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var art := c.open(origin, 0.3, "Pluck", c.caster)
	if art:
		K.put(art, K.SOLID, B.pop("rose", B.ROSE), "BardPluck", art.to_local(c.hand()) + Vector3.UP * 0.1, Vector3.ONE * 0.55, Vector3.ZERO, 0.2, {"initial": 0.3, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.6, "face_camera": true}, B.FLAT)
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:

	var art := B.fly(parent, skill, from, to, seconds, B.trio(), 1.25, B.GOLD_HI)
	M.show(art)
	return art



static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:

	M.show(B.struck(parent, skill, at, "rose", B.ROSE, B.ROSE_HI, B.INK, B.scatter("staccato", ["note"], [[B.ROSE, B.ROSE_HI], [B.GOLD, B.GOLD_HI], [B.AQUA, B.AQUA_HI]], B.INK, 6), 1.15))
