extends RefCounted
## Bard Lv.5: Valor March. A marching band's crest springs up behind the Bard: a lacquered
## drum with its sticks crossed and two rose pennants flying, notes parading round, a drum
## beat running out over the grass to the party. Cosmetic only (the buff is the hero's).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.35, t)
		B.bloom(art, B.emblem("pair", B.GOLD, B.GOLD_HI), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.5, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var art := c.open(origin, 1.25, "March", c.caster)
	if art:
		S.face_away(art)
		var pop := {"initial": 0.15, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.82}
		K.put(art, K.SOLID, B.drum("rose", B.ROSE, B.INK), "MarchDrum", Vector3(0, 2.15, 1.35), Vector3(0.85, 0.7, 0.85), Vector3(-1.15, 0, 0), 1.2, pop, B.BODY)
		K.put(art, K.SOLID, B.crossed_sticks(), "MarchSticks", Vector3(0, 2.75, 0.75), Vector3.ONE * 1.0, Vector3.ZERO, 1.2, pop.merged({"pulse": true}), B.BODY)
		for side: float in [-1.0, 1.0]:
			K.put(art, K.SOLID, B.pennant("rose", B.ROSE, Color("ff8ac8")), "MarchPennant%d" % int(side), Vector3(0.55 * side, 0.6, 1.5), Vector3(1.35, 1.45, 1.35), Vector3(0, 0.0 if side > 0 else PI, -0.35 if side > 0 else -0.35), 1.2, pop.merged({"flap": 0.03, "flap_rate": 9.0}), B.BODY.merged({"flap": 1.0, "flap_rate": 9.0}))
		K.put(art, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI), "MarchPrint", Vector3.UP * 0.05, Vector3.ONE * 2.2, Vector3.ZERO, 1.2, {"initial": 0.5, "grow_time": 0.15, "fade_in": 0.01, "spin": 0.9, "decay": 0.75, "priority": -1})
		K.put(art, K.SOLID, B.parade("march", ["note", "pair"], [[B.ROSE, B.ROSE_HI], [B.GOLD, B.GOLD_HI]], B.INK, 6, 0.34), "MarchNotes", Vector3.UP * 0.35, Vector3.ONE * 1.75, Vector3.ZERO, 1.2, {"initial": 0.4, "grow_time": 0.2, "fade_in": 0.02, "spin": 2.6, "decay": 0.8}, B.FLAT)
		M.show(art)
	var beat := c.open(origin, 0.6, "Beat", c.caster)
	if beat:
		K.put(beat, K.VEIL, B.waves("rose_flat", B.ROSE, B.ROSE_HI, B.INK, 2, true), "MarchBeat", Vector3.UP * 0.08, Vector3.ONE * 4.0, Vector3(-PI / 2, 0, 0), 0.5, {"initial": 0.3, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(beat)
	return true
