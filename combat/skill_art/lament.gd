extends RefCounted
## Bard Lv.60: Lament. A great blue violin stands weeping over the foes. On the release its
## bow is drawn across: rolling bands of grief spread over the area, tears as big as a head
## shower down and a blue rosette of mourning lies on the grass. Cosmetic only (the hit is the
## release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "blue", B.BLUE, B.BLUE_HI, B.IVORY, 1.6, t)
		B.bloom(art, B.emblem("tear", B.BLUE, B.BLUE_HI, B.INK_BLUE), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.55, t)
		M.show(art)
	var r := M.radius(skill, 5.2)
	var point := Vector3(aim.x, origin.y, aim.z)
	c.fit = K.frame(parent, point, origin, 5.6, 0.0)
	var area := c.open(point, t, "Violin", null)
	if area:
		S.face_away(area)
		area.rotation.y += PI
		K.put(area, K.SOLID, B.violin("blue", Color("3f78f0"), Color("9cc4ff"), Color("1c3a98")), "LamentViolin", Vector3(0, 2.6, -1.2), Vector3.ONE * 1.15, Vector3(0, 0, 0.45), t, {"initial": 0.2, "grow_time": 0.6, "fade_in": 0.06, "decay": 0.99, "travel": Vector3(0, 0.3, 0)}, B.FLAT)
		K.put(area, K.SOLID, B.bow(), "LamentBow", Vector3(1.5, 2.8, -0.7), Vector3.ONE * 1.5, Vector3(0, 0, 0.45), t, {"initial": 0.2, "grow_time": 0.6, "fade_in": 0.1, "decay": 0.99}, B.BODY)
		K.put(area, K.VEIL, B.rosette("blue", B.BLUE, B.BLUE_HI, B.IVORY, 16), "LamentMark", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, t, {"initial": 0.5, "grow_time": 0.7, "fade_in": 0.15, "spin": 0.6, "decay": 0.98, "priority": -1})
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 5.2)
	var point := Vector3(center.x, origin.y, center.z)
	c.fit = K.frame(parent, point, origin, 5.6, 0.0)
	var area := c.open(point, 1.2, "Weep", null)
	if area:
		S.face_away(area)
		area.rotation.y += PI
		K.put(area, K.SOLID, B.violin("blue", Color("3f78f0"), Color("9cc4ff"), Color("1c3a98")), "LamentViolin", Vector3(0, 2.9, -1.2), Vector3.ONE * 1.15, Vector3(0, 0, 0.45), 1.0, {"initial": 1.0, "fade_in": 0.002, "decay": 0.78, "pulse": true}, B.FLAT)
		K.put(area, K.SOLID, B.bow(), "LamentBow", Vector3(1.5, 2.8, -0.7), Vector3.ONE * 1.5, Vector3(0, 0, 0.45), 0.9, {"initial": 1.0, "fade_in": 0.002, "decay": 0.78, "travel": Vector3(-3.2, -1.5, 0)}, B.BODY)
		K.put(area, K.VEIL, B.rosette("blue", B.BLUE, B.BLUE_HI, B.IVORY, 16), "LamentPrint", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, 1.15, {"initial": 1.0, "fade_in": 0.01, "spin": 0.6, "decay": 0.65, "priority": -1})
		K.put(area, K.SOLID, B.scatter("lament", ["tear", "tear", "note"], [[B.BLUE, B.BLUE_HI], [B.AQUA, B.AQUA_HI]], B.INK_BLUE, 16, 3.0, 6.0, 0.55), "LamentTears", Vector3.UP * 3.0, Vector3.ONE, Vector3.ZERO, 1.0, {"initial": 1.0, "fade_in": 0.01, "cull": 8.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 11.0, "drag": 1.2, "life": 1.0}))
		for k in 2:
			K.put(area, K.VEIL, B.waves("blue_flat", B.BLUE, B.BLUE_HI, B.INK_BLUE, 2, true), "LamentWave%d" % k, Vector3.UP * (0.2 + 0.5 * k), Vector3.ONE * r / c.fit * (1.0 - 0.2 * k), Vector3(-PI / 2, 0, 0), 0.6, {"initial": 0.15, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45, "delay": 0.16 * k})
		M.show(area)
	return true
