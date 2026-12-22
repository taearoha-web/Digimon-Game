extends RefCounted
## Bard Lv.30: Iron Ballad. Six shields blazoned with a golden clef drop into a ring round the
## Bard and march about them, a greater one standing behind; hearts of the healing verse float
## up out of a blue rosette. Cosmetic only (the buff and the heal are the hero's).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "ward", Color("2f7ae0"), B.AQUA_HI, B.GOLD_HI, 1.5, t)
		B.bloom(art, B.clef_shield("ward", Color("2358c8"), Color("4aa8ff")), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.45, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var art := c.open(origin, 1.3, "Ballad", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.clef_shield("ward", Color("2358c8"), Color("4aa8ff")), "BalladCrest", Vector3(0, 2.5, 1.2), Vector3.ONE * 1.25, Vector3(0, 0, 0), 1.25, {"initial": 0.2, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.82, "face_camera": true, "pulse": true}, B.FLAT)
		K.put(art, K.SOLID, B.shield_wall("ward", Color("2358c8"), Color("4aa8ff"), B.INK, 6, 0.27), "BalladWall", Vector3.UP * 0.55, Vector3.ONE * 1.9, Vector3.ZERO, 1.25, {"initial": 1.0, "fade_in": 0.02, "spin": 1.3, "decay": 0.82}, B.FLAT.merged({"slide": Vector3(0, 1.6, 0), "slide_time": 0.12, "slide_ease": 2.0}))
		K.put(art, K.VEIL, B.rosette("ward", Color("2f7ae0"), B.AQUA_HI, B.GOLD_HI, 16), "BalladPrint", Vector3.UP * 0.05, Vector3.ONE * 2.5, Vector3.ZERO, 1.25, {"initial": 0.5, "grow_time": 0.15, "fade_in": 0.01, "spin": -0.7, "decay": 0.75, "priority": -1})
		K.put(art, K.SOLID, B.scatter("ballad", ["heart", "note"], [[B.ROSE, B.ROSE_HI], [B.GOLD, B.GOLD_HI]], B.INK, 10, 5.0, 1.6, 0.3, 1.2), "BalladHearts", Vector3.UP * 0.8, Vector3.ONE, Vector3.ZERO, 1.2, {"initial": 1.0, "fade_in": 0.01, "cull": 6.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 3.0, "drag": 1.6, "life": 1.2}))
		K.put(art, K.VEIL, B.waves("ward_flat", Color("4aa8ff"), B.AQUA_HI, B.INK_BLUE, 2, true), "BalladBeat", Vector3.UP * 0.09, Vector3.ONE * 4.2, Vector3(-PI / 2, 0, 0), 0.5, {"initial": 0.3, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(art)
	return true
