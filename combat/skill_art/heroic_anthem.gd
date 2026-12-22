extends RefCounted
## Bard Lv.60: Heroic Anthem. Two heralds' trumpets hung with rose banners cross behind the
## Bard and sound the call: bold bands of sound burst from their bells, a golden star stands
## over the head, confetti of notes and stars showers the party. Cosmetic only.
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.7, t)
		B.bloom(art, B.emblem("star", B.GOLD, B.GOLD_HI), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.6, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	c.fit = K.frame(parent, origin, origin, 4.6, 1.0)
	var art := c.open(origin, 1.45, "Anthem", c.caster)
	if art:
		S.face_away(art)
		var pop := {"initial": 0.15, "grow_time": 0.1, "fade_in": 0.01, "decay": 0.84}
		for side: float in [-1.0, 1.0]:
			K.put(art, K.SOLID, B.trumpet("rose", B.ROSE, Color("ff8ac8")), "AnthemTrumpet%d" % int(side), Vector3(0.45 * side, 1.55, 1.2), Vector3.ONE * 1.1, Vector3(0, 0.0 if side > 0 else PI, 0.6), 1.4, pop.merged({"flap": 0.03, "flap_rate": 14.0}), B.BODY.merged({"flap": 1.0, "flap_rate": 9.0}))
		K.put(art, K.SOLID, B.emblem("star", B.GOLD, B.GOLD_HI), "AnthemStar", Vector3(0, 3.35, 0.9), Vector3.ONE * 0.75, Vector3.ZERO, 1.4, pop.merged({"pulse": true, "face_camera": true}), B.FLAT)
		K.put(art, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 18), "AnthemPrint", Vector3.UP * 0.05, Vector3.ONE * 2.9, Vector3.ZERO, 1.4, {"initial": 0.5, "grow_time": 0.15, "fade_in": 0.01, "spin": 0.8, "decay": 0.75, "priority": -1})
		for side: float in [-1.0, 1.0]:
			K.put(art, K.VEIL, B.waves("gold_arc", B.GOLD, B.GOLD_HI), "AnthemCall%d" % int(side), Vector3(2.3 * side, 3.0, 1.0), Vector3.ONE * 1.5, Vector3(0, 0.0 if side > 0 else PI, 0.6), 0.7, {"initial": 0.4, "grow_time": 0.6, "fade_in": 0.02, "decay": 0.6, "delay": 0.06, "travel": Vector3(0.5 * side, 0.5, 0)})
		M.show(art)
	var song := c.open(origin, 1.35, "Song", c.caster)
	if song:
		K.put(song, K.SOLID, B.scatter("anthem", ["star", "note", "pair"], [[B.GOLD, B.GOLD_HI], [B.ROSE, B.ROSE_HI], [B.AQUA, B.AQUA_HI]], B.INK, 12, 9.0, 3.4, 0.32, 1.3), "AnthemConfetti", Vector3.UP * 1.0, Vector3.ONE, Vector3.ZERO, 1.3, {"initial": 1.0, "fade_in": 0.01, "cull": 8.0, "decay": 0.85, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 11.0, "drag": 1.3, "life": 1.3}))
		K.put(song, K.VEIL, B.waves("rose_flat", B.ROSE, B.ROSE_HI, B.INK, 2, true), "AnthemBeat", Vector3.UP * 0.08, Vector3.ONE * 5.5, Vector3(-PI / 2, 0, 0), 0.6, {"initial": 0.3, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(song)
	return true
