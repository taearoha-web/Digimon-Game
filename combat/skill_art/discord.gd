extends RefCounted
## Bard Lv.10: Discord. Two great cymbals swing up on either side of the foes and draw apart.
## On the release they crash together: a violet star bursts between them, jagged notes snap in
## two and fly, and the ground cracks (the broken armour). Cosmetic only (the hit is the release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 1.3, t)
		B.bloom(art, B.snapped("violet", B.VIOLET, B.VIOLET_HI), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.5, t)
		M.show(art)
	var r := M.radius(skill, 4.2)
	var area := c.open(Vector3(aim.x, origin.y, aim.z), t, "Cymbals", null)
	if area:
		S.face_away(area)
		for side: float in [-1.0, 1.0]:
			K.put(area, K.SOLID, B.cymbal("disso", B.GOLD, B.GOLD_DK, B.VIOLET), "DiscordCymbal%d" % int(side), Vector3(1.5 * side, 2.0, 0.0), Vector3.ONE * 1.35, Vector3(0.1, side * (-1.05), 0), t, {"initial": 0.2, "grow_time": 0.5, "fade_in": 0.06, "decay": 0.98, "travel": Vector3(1.3 * side, 0.2, 0)}, B.BODY)
		K.put(area, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 16), "DiscordMark", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, t, {"initial": 0.5, "grow_time": 0.7, "fade_in": 0.15, "spin": 0.8, "decay": 0.98, "priority": -1})
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 4.2)
	var area := c.open(Vector3(center.x, origin.y, center.z), 1.0, "Crash", null)
	if area:
		S.face_away(area)
		for side: float in [-1.0, 1.0]:
			K.put(area, K.SOLID, B.cymbal("disso", B.GOLD, B.GOLD_DK, B.VIOLET), "DiscordCymbal%d" % int(side), Vector3(0.3 * side, 2.0, 0.0), Vector3.ONE * 1.35, Vector3(0.1, side * (-1.05), 0), 0.6, {"initial": 1.0, "fade_in": 0.005, "decay": 0.7, "travel": Vector3(1.6 * side, 0.4, 0), "turn": Vector3(0, 0, 0.5 * side)}, B.BODY)
		K.put(area, K.SOLID, B.pop("violet", B.VIOLET, B.INK_VIOLET, 13), "DiscordPop", Vector3(0, 1.9, -0.3), Vector3.ONE * 2.3, Vector3.ZERO, 0.3, {"initial": 0.3, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.55, "face_camera": true}, B.FLAT)
		K.put(area, K.VEIL, B.rosette("violet", B.VIOLET, B.VIOLET_HI, B.GOLD_HI, 16), "DiscordPrint", Vector3.UP * 0.05, Vector3.ONE * r, Vector3.ZERO, 0.95, {"initial": 1.0, "fade_in": 0.01, "spin": 0.8, "decay": 0.6, "priority": -1})
		K.put(area, K.VEIL, M.scar("disso_split", B.INK_VIOLET, B.VIOLET_HI, 11), "DiscordCrack", Vector3.UP * 0.07, Vector3.ONE * r * 0.95, Vector3.ZERO, 0.95, {"initial": 0.4, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.6})
		K.put(area, K.VEIL, B.waves("violet_flat", B.VIOLET, B.VIOLET_HI, B.INK_VIOLET, 3, true), "DiscordWave", Vector3.UP * 0.9, Vector3.ONE * r, Vector3(-PI / 2, 0, 0), 0.5, {"initial": 0.15, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45})
		M.show(area)
	var bits := c.open(Vector3(center.x, origin.y, center.z), 1.0, "Bits", null)
	if bits:
		K.put(bits, K.SOLID, B.scatter("disso", ["bolt", "note"], [[B.VIOLET, B.VIOLET_HI], [B.GOLD, B.GOLD_HI], [Color("6a3ad8"), B.VIOLET_HI]], B.INK_VIOLET, 11, 6.5, 5.0), "DiscordBits", Vector3.UP * 1.6, Vector3.ONE, Vector3.ZERO, 0.95, {"initial": 1.0, "fade_in": 0.01, "cull": 7.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 12.0, "drag": 1.2, "life": 0.95}))
		M.show(bits)
	return true
