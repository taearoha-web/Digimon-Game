extends RefCounted
## Bard Lv.92: Thunder Crescendo. Six thunder drums stand up in a ring round the Bard, their
## sticks beating faster and faster. On the release they are struck as one: toon thunderbolts
## spring out all round the area, a great violet beat rolls over the whole field and the
## ground cracks. Cosmetic only (the hit is the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")
const SPOTS := [Vector3(0.78, 0, 0.1), Vector3(-0.76, 0, 0.16), Vector3(0.42, 0, 0.7), Vector3(-0.48, 0, 0.66), Vector3(0.5, 0, -0.62), Vector3(-0.42, 0, -0.7)]


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.05
	var r := M.radius(skill, 8.0)
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.drum_ring("thunder", B.VIOLET, B.INK_VIOLET, 6, 0.24), "ThunderDrums", Vector3.ZERO, Vector3.ONE * 2.6, Vector3.ZERO, t, {"initial": 1.0, "fade_in": 0.02, "decay": 0.99, "spin": 0.6, "cull": 3.0}, B.BODY.merged({"slide": Vector3(0, -0.7, 0), "slide_time": t * 0.7, "slide_ease": -2.0}))
		K.put(art, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 22), "ThunderMark", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, t, {"initial": 0.35, "grow_time": 0.8, "fade_in": 0.15, "spin": 0.6, "decay": 0.98, "priority": -1})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 8.0)
	var art := c.open(origin, 1.25, "Drums", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.drum_ring("thunder", B.VIOLET, B.INK_VIOLET, 6, 0.24), "ThunderDrums", Vector3.ZERO, Vector3.ONE * 2.6, Vector3(0, 0.25, 0), 1.1, {"initial": 1.18, "grow_time": 0.12, "fade_in": 0.002, "decay": 0.78, "spin": 0.6, "cull": 3.0}, B.BODY)
		K.put(art, K.SOLID, B.bolts("crescendo", B.GOLD, B.GOLD_HI, SPOTS.map(func(p: Vector3): return p * 8.0)), "ThunderBolts", Vector3.ZERO, Vector3.ONE * r / 8.0, Vector3.ZERO, 0.45, {"initial": 1.0, "fade_in": 0.005, "decay": 0.6, "cull": 6.0}, B.FLAT.merged({"slide": Vector3(0, 5.0, 0), "slide_time": 0.06, "slide_ease": 1.5}))
		K.put(art, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 22), "ThunderPrint", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, 1.2, {"initial": 1.0, "fade_in": 0.01, "spin": 0.6, "decay": 0.6, "priority": -1})
		for k in 2:
			K.put(art, K.VEIL, B.waves("violet_flat", B.VIOLET, B.VIOLET_HI, B.INK_VIOLET, 3, true), "ThunderBeat%d" % k, Vector3.UP * (0.15 + 0.3 * k), Vector3.ONE * r * (1.0 - 0.25 * k), Vector3(-PI / 2, 0, 0), 0.6, {"initial": 0.2, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45, "delay": 0.15 * k})
		K.put(art, K.VEIL, M.scar("disso_split", B.INK_VIOLET, B.VIOLET_HI, 13), "ThunderCrack", Vector3.UP * 0.07, Vector3.ONE * r * 0.95, Vector3.ZERO, 1.2, {"initial": 0.4, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.6})
		M.show(art)
	var bits := c.open(origin, 1.2, "Notes", null)
	if bits:
		K.put(bits, K.SOLID, B.scatter("crescendo", ["bolt", "star", "note"], [[B.GOLD, B.GOLD_HI], [B.VIOLET, B.VIOLET_HI]], B.INK_VIOLET, 16, 8.0, 7.0, 0.42, 2.2), "ThunderBits", Vector3.UP * 0.8, Vector3.ONE, Vector3.ZERO, 1.15, {"initial": 1.0, "fade_in": 0.01, "cull": 9.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 13.0, "drag": 1.1, "life": 1.15}))
		M.show(bits)
	return true
