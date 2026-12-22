extends RefCounted
## Bard Lv.90: Grand Dissonance (มหาเสียงไม่ประสาน). A great organ of brass pipes in a violet
## case heaves up out of the ground behind the foes, its keyboard a row of teeth. On the
## release every pipe shrieks at once: walls of sound roll over the whole area, notes snap,
## the ground splits; then it sinks back. Cosmetic only (the hit is the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 1.9, t)
		M.show(art)
	var r := M.radius(skill, 7.0)
	var point := Vector3(aim.x, origin.y, aim.z)
	var away := M.away(parent)
	var stage := c.open(point + away * r * 0.62, t, "Organ", null)
	if stage:
		S.face_away(stage)
		stage.rotation.y += PI
		K.put(stage, K.SOLID, B.organ(), "OrganRise", Vector3.ZERO, Vector3(0.98, 0.8, 0.9), Vector3.ZERO, t, {"initial": 1.0, "fade_in": 0.02, "decay": 0.995, "cull": 4.0}, B.BODY.merged({"slide": Vector3(0, -5.6, 0), "slide_time": t * 0.8, "slide_ease": -2.2}))
		M.show(stage)
	var area := c.open(point, t, "Mark", null)
	if area:
		K.put(area, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 20), "OrganMark", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, t, {"initial": 0.5, "grow_time": 0.7, "fade_in": 0.15, "spin": 0.6, "decay": 0.98, "priority": -1})
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 7.0)
	var point := Vector3(center.x, origin.y, center.z)
	var stage := c.open(point + M.away(parent) * r * 0.62, 1.25, "Organ", null)
	if stage:
		S.face_away(stage)
		stage.rotation.y += PI
		K.put(stage, K.SOLID, B.organ(), "OrganRoar", Vector3.ZERO, Vector3(0.98, 0.8, 0.9), Vector3.ZERO, 1.1, {"initial": 1.12, "grow_time": 0.2, "fade_in": 0.002, "decay": 0.72, "cull": 4.0, "travel": Vector3(0, -2.0, 0), "accelerate": true, "flap": 0.02, "flap_rate": 40.0}, B.BODY)
		for side: float in [-1.0, 1.0]:
			K.put(stage, K.SOLID, B.snapped("violet", B.VIOLET, B.VIOLET_HI), "OrganNote%d" % int(side), Vector3(2.0 * side, 2.7, 1.0), Vector3.ONE * 1.1, Vector3(0, 0, 0.2 * side), 0.8, {"initial": 0.2, "grow_time": 0.2, "fade_in": 0.01, "decay": 0.7, "delay": 0.04 + 0.05 * (side + 1.0), "travel": Vector3(1.0 * side, 0.6, 3.5), "turn": Vector3(0, 0, 0.6 * side), "face_camera": true}, B.FLAT)
		M.show(stage)
	var crack := c.open(point, 1.2, "Break", null)
	if crack:
		S.face_away(crack)
		K.put(crack, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 20), "OrganPrint", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, 1.15, {"initial": 1.0, "fade_in": 0.01, "spin": 0.6, "decay": 0.6, "priority": -1})
		for k in 2:
			K.put(crack, K.VEIL, B.waves("violet_flat", B.VIOLET, B.VIOLET_HI, B.INK_VIOLET, 3, true), "OrganWave%d" % k, Vector3(0, 0.25 + 0.5 * k, 0), Vector3.ONE * r * (1.0 - 0.2 * k), Vector3(-PI / 2 + 0.05 * k, 0, 0), 0.6, {"initial": 0.15, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45, "delay": 0.14 * k})
		K.put(crack, K.VEIL, M.scar("disso_split", B.INK_VIOLET, B.VIOLET_HI, 13), "OrganCrack", Vector3.UP * 0.07, Vector3.ONE * r * 0.95, Vector3.ZERO, 1.15, {"initial": 0.4, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.6})
		K.put(crack, K.SOLID, B.scatter("dissonance", ["bolt", "note", "pair"], [[B.VIOLET, B.VIOLET_HI], [B.GOLD, B.GOLD_HI], [Color("6a3ad8"), B.VIOLET_HI]], B.INK_VIOLET, 12, 8.0, 8.0, 0.5, 1.5), "OrganBits", Vector3.UP * 0.8, Vector3.ONE, Vector3.ZERO, 1.15, {"initial": 1.0, "fade_in": 0.01, "cull": 9.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 13.0, "drag": 1.1, "life": 1.15}))
		M.show(crack)
	return true
