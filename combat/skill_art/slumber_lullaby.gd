extends RefCounted
## Bard Lv.40: Slumber Lullaby. A sleeping crescent moon is let down over the foes like a
## cradle's mobile, stars and notes swinging on their threads. On the release it rocks: big
## blue letters of sleep drift up, stardust falls and a soft wreath of cloud rolls round the
## area. Cosmetic only (the hit is the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "night", Color("3a58d8"), B.BLUE_HI, B.GOLD_HI, 1.5, t)
		B.bloom(art, B.emblem("star", B.GOLD, B.GOLD_HI, B.INK_BLUE), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.5, t)
		M.show(art)
	var r := M.radius(skill, 5.5)
	var point := Vector3(aim.x, origin.y, aim.z)
	c.fit = K.frame(parent, point, origin, 5.6, 0.8)
	var area := c.open(point, t, "Mobile", null)
	if area:
		S.face_away(area)
		K.put(area, K.SOLID, B.sleeping_moon(), "LullabyMoon", Vector3(0, 4.1, 0.8), Vector3.ONE * 1.5, Vector3(0, PI, 0.12), t, {"initial": 0.7, "grow_time": 0.6, "fade_in": 0.08, "decay": 0.99}, B.FLAT.merged({"slide": Vector3(0, 2.4, 0), "slide_time": t, "slide_ease": -2.0}))
		K.put(area, K.VEIL, B.rosette("night", Color("3a58d8"), B.BLUE_HI, B.GOLD_HI, 16), "LullabyMark", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, t, {"initial": 0.5, "grow_time": 0.7, "fade_in": 0.15, "spin": 0.5, "decay": 0.98, "priority": -1})
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 5.5)
	var point := Vector3(center.x, origin.y, center.z)
	c.fit = K.frame(parent, point, origin, 5.6, 0.8)
	var area := c.open(point, 1.35, "Sleep", null)
	if area:
		S.face_away(area)
		K.put(area, K.SOLID, B.sleeping_moon(), "LullabyMoon", Vector3(0, 4.1, 0.8), Vector3.ONE * 1.5, Vector3(0, PI, 0.12), 1.25, {"initial": 1.0, "fade_in": 0.002, "decay": 0.8, "flap": 0.1, "flap_rate": 6.0}, B.FLAT)
		K.put(area, K.VEIL, B.rosette("night", Color("3a58d8"), B.BLUE_HI, B.GOLD_HI, 16), "LullabyPrint", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, 1.25, {"initial": 1.0, "fade_in": 0.01, "spin": 0.5, "decay": 0.7, "priority": -1})
		for side: float in [-1.0, 1.0]:
			K.put(area, K.SOLID, B.zeds(), "LullabyZ%d" % int(side), Vector3(2.2 * side, 1.6, 0.4 * side), Vector3.ONE * 1.25, Vector3.ZERO, 1.1, {"initial": 0.2, "grow_time": 0.2, "fade_in": 0.02, "decay": 0.7, "delay": 0.05 + 0.08 * (side + 1.0), "travel": Vector3(0, 1.0, 0), "face_camera": true}, B.FLAT)
		K.put(area, K.SOLID, S.cloud_ring("lullaby", Color("f4f7ff"), Color("8fa8ee"), 20, 0.13), "LullabyCloud", Vector3.UP * 0.05, Vector3.ONE * r / c.fit * 0.94, Vector3.ZERO, 1.2, {"initial": 0.35, "grow_time": 0.3, "fade_in": 0.02, "spin": 0.4, "decay": 0.65}, B.BODY)
		K.put(area, K.SOLID, B.scatter("lullaby", ["star", "note", "star"], [[B.GOLD, B.GOLD_HI], [B.BLUE, B.BLUE_HI], [B.ROSE, B.ROSE_HI]], B.INK_BLUE, 16, 1.5, 6.0, 0.3), "LullabyDust", Vector3.UP * 3.2, Vector3.ONE, Vector3.ZERO, 1.2, {"initial": 1.0, "fade_in": 0.01, "cull": 8.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 5.0, "drag": 1.6, "life": 1.2}))
		M.show(area)
	return true
