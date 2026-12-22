extends RefCounted
## Bard Lv.90: Aria of Ruin (อาเรียแห่งหายนะ). The highest note there is hangs in the sky over
## the foe, tall as a tower, wheeled round by clefs. On the release it falls like an axe and
## stands in the split ground; then it shatters into a rain of rose, gold and glass.
## Cosmetic only (the hit lands at the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")
const HIGH := 5.2


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.6, t)
		M.show(art)
	var point := Vector3(aim.x, origin.y, aim.z)
	c.fit = K.frame(parent, point, origin, HIGH + 2.0, 0.0)
	var sky := c.open(point, t, "Note", null)
	if sky:
		sky.rotation.y = 0.0
		K.put(sky, K.SOLID, B.emblem("note", B.ROSE, B.ROSE_HI), "AriaNote", Vector3.UP * (HIGH - 0.8), Vector3.ONE * 2.3, Vector3.ZERO, t, {"initial": 0.15, "grow_time": 0.8, "fade_in": 0.08, "decay": 0.99, "face_camera": true, "front": true, "travel": Vector3.UP * 0.8}, B.FLAT)
		K.put(sky, K.SOLID, B.parade("aria", ["note", "star"], [[B.GOLD, B.GOLD_HI], [B.ROSE, B.ROSE_HI]], B.INK, 6, 0.3), "AriaWheel", Vector3.UP * (HIGH + 0.4), Vector3.ONE * 1.9, Vector3(0.15, 0, 0.1), t, {"initial": 1.7, "grow_time": 0.9, "fade_in": 0.2, "spin": 5.0, "decay": 0.98}, B.FLAT)
		K.put(sky, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI), "AriaMark", Vector3.UP * 0.05, Vector3.ONE * 1.8, Vector3.ZERO, t, {"initial": 0.4, "grow_time": 0.8, "fade_in": 0.15, "spin": -2.0, "decay": 0.98, "priority": -1})
		M.show(sky)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var point := Vector3(center.x, origin.y, center.z)
	c.fit = K.frame(parent, point, origin, HIGH + 2.0, 0.0)
	var ruin := c.open(point, 1.15, "Ruin", null)
	if ruin:
		ruin.rotation.y = 0.0
		K.put(ruin, K.SOLID, B.emblem("note", B.ROSE, B.ROSE_HI), "AriaAxe", B.front(ruin, 0.9) + Vector3(0, -0.35, 0), Vector3.ONE * 2.9, Vector3(0, 0, -0.14), 0.62, {"initial": 1.0, "fade_in": 0.005, "decay": 0.72, "face_camera": true}, B.FLAT.merged({"slide": Vector3(0, 1.6, 0), "slide_time": 0.07, "slide_ease": 1.5}))
		K.put(ruin, K.SOLID, B.pop("rose", B.ROSE, B.INK, 13), "AriaPop", Vector3.UP * 0.9 + B.front(ruin, 0.6), Vector3.ONE * 2.6, Vector3.ZERO, 0.32, {"initial": 0.3, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.55, "face_camera": true}, B.FLAT)
		K.put(ruin, K.SOLID, B.scatter("aria", ["note", "star", "pair"], [[B.ROSE, B.ROSE_HI], [B.GOLD, B.GOLD_HI], [B.VIOLET, B.VIOLET_HI]], B.INK, 14, 8.0, 5.0, 0.5), "AriaNotes", Vector3.UP * 0.8 + B.front(ruin, 0.6), Vector3.ONE, Vector3.ZERO, 1.1, {"initial": 1.0, "fade_in": 0.01, "cull": 8.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 13.0, "drag": 1.1, "life": 1.1}))
		K.put(ruin, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI), "AriaPrint", Vector3.UP * 0.05, Vector3.ONE * 3.0, Vector3.ZERO, 1.1, {"initial": 0.35, "grow_time": 0.16, "fade_in": 0.01, "spin": 0.6, "decay": 0.65, "priority": -1})
		K.put(ruin, K.VEIL, M.scar("aria_crack", B.INK, B.GOLD_HI, 9), "AriaCrack", Vector3.UP * 0.07, Vector3.ONE * 3.4, Vector3.ZERO, 1.1, {"initial": 0.5, "grow_time": 0.1, "fade_in": 0.01, "decay": 0.6})
		K.put(ruin, K.VEIL, B.waves("rose_flat", B.ROSE, B.ROSE_HI, B.INK, 2, true), "AriaRing", Vector3.UP * 0.5, Vector3.ONE * 4.2, Vector3(-PI / 2, 0, 0), 0.5, {"initial": 0.2, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(ruin)
	var glass := c.open(point, 1.2, "Shatter", null)
	if glass:
		K.put(glass, K.VEIL, M.glass("aria_glass", [B.ROSE, B.ROSE_HI, B.GOLD, B.ROSE], 26, 6.0, 5.0), "AriaGlass", Vector3.UP * 2.0, Vector3.ONE * 1.1, Vector3.ZERO, 0.8, {"cull": 8.0, "decay": 0.75, "delay": 0.4}, {"burst": 1.0, "gravity": 11.0, "drag": 1.2, "life": 0.8})
		M.show(glass)
	return true
