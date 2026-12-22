extends RefCounted
## Bard Lv.70: Shattering Rhapsody. The rhapsody strikes in time: great violet thunderbolts
## cut like cards stand over the area, then stab down one after another round a snapped note,
## notes and glass flying off each stroke. Cosmetic only (the hit is the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")
const SPOTS := [Vector3(0, 0, 0), Vector3(2.6, 0, 1.2), Vector3(-2.7, 0, 0.8), Vector3(0.6, 0, -3.0), Vector3(-1.0, 0, 3.2)]
const SPOTS_B := [Vector3(3.6, 0, -2.2), Vector3(-3.5, 0, -2.0), Vector3(3.0, 0, 3.4)]


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 1.7, t)
		M.show(art)
	var r := M.radius(skill, 6.0)
	var area := c.open(Vector3(aim.x, origin.y, aim.z), t, "Storm", null)
	if area:
		S.face_away(area)
		K.put(area, K.SOLID, B.emblem("pair", B.VIOLET, B.VIOLET_HI, B.INK_VIOLET), "RhapsodyNote", Vector3.UP * 2.6, Vector3.ONE * 1.25, Vector3.ZERO, t, {"initial": 0.15, "grow_time": 0.7, "fade_in": 0.08, "decay": 0.98, "face_camera": true, "pulse": true}, B.FLAT)
		K.put(area, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 18), "RhapsodyMark", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, t, {"initial": 0.5, "grow_time": 0.7, "fade_in": 0.15, "spin": 0.8, "decay": 0.98, "priority": -1})
		K.put(area, K.SOLID, B.parade("rhapsody", ["bolt", "note"], [[B.GOLD, B.GOLD_HI], [B.VIOLET, B.VIOLET_HI]], B.INK_VIOLET, 8, 0.2), "RhapsodyWheel", Vector3.UP * 3.2, Vector3.ONE * 2.2, Vector3(0.1, 0, 0.06), t, {"initial": 0.5, "grow_time": 0.8, "fade_in": 0.15, "spin": -4.0, "decay": 0.98}, B.FLAT)
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 6.0)
	var point := Vector3(center.x, origin.y, center.z)
	var storm := c.open(point, 1.1, "Strike", null)
	if storm:
		S.face_away(storm)
		var fall := {"slide": Vector3(0, 5.0, 0), "slide_time": 0.06, "slide_ease": 1.5}
		K.put(storm, K.SOLID, B.bolts("rhapsody_a", B.GOLD, B.GOLD_HI, SPOTS), "RhapsodyBolts", Vector3.ZERO, Vector3.ONE * r / 6.0, Vector3.ZERO, 0.42, {"initial": 1.0, "fade_in": 0.005, "decay": 0.6, "cull": 6.0}, B.FLAT.merged(fall))
		K.put(storm, K.SOLID, B.bolts("rhapsody_b", B.GOLD, B.GOLD_HI, SPOTS_B), "RhapsodyBoltsB", Vector3.ZERO, Vector3.ONE * r / 6.0, Vector3.ZERO, 0.42, {"initial": 1.0, "fade_in": 0.005, "decay": 0.6, "delay": 0.14, "cull": 6.0}, B.FLAT.merged(fall))
		K.put(storm, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 18), "RhapsodyPrint", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, 1.05, {"initial": 1.0, "fade_in": 0.01, "spin": 0.8, "decay": 0.6, "priority": -1})
		K.put(storm, K.VEIL, M.scar("disso_split", B.INK_VIOLET, B.VIOLET_HI, 11), "RhapsodyCrack", Vector3.UP * 0.07, Vector3.ONE * r * 0.95, Vector3.ZERO, 1.05, {"initial": 0.4, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.6})
		K.put(storm, K.VEIL, B.waves("violet_flat", B.VIOLET, B.VIOLET_HI, B.INK_VIOLET, 3, true), "RhapsodyWave", Vector3.UP * 0.4, Vector3.ONE * r, Vector3(-PI / 2, 0, 0), 0.55, {"initial": 0.15, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45})
		M.show(storm)
	var bits := c.open(point, 1.15, "Bits", null)
	if bits:
		K.put(bits, K.SOLID, B.snapped("violet", B.VIOLET, B.VIOLET_HI), "RhapsodySnap", Vector3.UP * 2.0, Vector3.ONE * 1.25, Vector3.ZERO, 0.5, {"initial": 1.15, "grow_time": 0.2, "fade_in": 0.01, "decay": 0.6, "face_camera": true, "turn": Vector3(0, 0, 0.4)}, B.FLAT)
		K.put(bits, K.SOLID, B.scatter("rhapsody", ["bolt", "note", "pair"], [[B.VIOLET, B.VIOLET_HI], [B.GOLD, B.GOLD_HI], [Color("6a3ad8"), B.VIOLET_HI]], B.INK_VIOLET, 14, 7.5, 7.0, 0.5), "RhapsodyBits", Vector3.UP * 0.8, Vector3.ONE, Vector3.ZERO, 1.05, {"initial": 1.0, "fade_in": 0.01, "cull": 9.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 12.0, "drag": 1.1, "life": 1.05}))
		M.show(bits)
	return true
