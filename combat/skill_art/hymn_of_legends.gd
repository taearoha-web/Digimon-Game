extends RefCounted
## Bard Lv.96: Hymn of Legends (บทเพลงแห่งตำนาน), the Bard's greatest song. A golden harp
## rises behind the Bard under a crown of light, two trumpets lifted beside it; a great gold
## rosette opens under the party, notes parade in two rings and leap in a fountain, and a
## beat of gold runs out to every ally the song reaches. Cosmetic only (the buff is the hero's).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.08
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "gold", Color("f08a1e"), B.GOLD_HI, B.IVORY, 2.2, t)
		K.put(art, K.SOLID, B.emblem("clef", B.GOLD, B.GOLD_HI), "HymnClef", Vector3.UP * 3.0, Vector3.ONE * 0.7, Vector3.ZERO, t, {"initial": 0.15, "grow_time": 0.8, "fade_in": 0.1, "decay": 0.97, "face_camera": true}, B.FLAT)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	c.fit = K.frame(parent, origin, origin, 5.2, 1.6)
	var choir := c.open(origin, 1.9, "Choir", c.caster)
	if choir:
		S.face_away(choir)
		var pop := {"initial": 0.2, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.82}
		K.put(choir, K.SOLID, M.DS.harp_mesh(), "HymnHarp", Vector3(0, 0, 1.9), Vector3.ONE * 0.85, Vector3.ZERO, 1.85, pop.merged({"cull": 6.0}), B.BODY)
		K.put(choir, K.VEIL, B.rosette("gold", Color("f08a1e"), B.GOLD_HI, B.IVORY, 20), "HymnPrint", Vector3.UP * 0.05, Vector3.ONE * 3.6, Vector3.ZERO, 1.8, {"initial": 0.5, "grow_time": 0.15, "fade_in": 0.01, "spin": 0.6, "decay": 0.75, "priority": -1})
		for side: float in [-1.0, 1.0]:
			K.put(choir, K.SOLID, B.trumpet("gold", Color("f0862a"), B.GOLD), "HymnTrumpet%d" % int(side), Vector3(1.0 * side, 1.3, 1.5), Vector3.ONE * 1.05, Vector3(0, 0.0 if side > 0 else PI, 0.6), 1.8, pop.merged({"flap": 0.03, "flap_rate": 12.0}), B.BODY.merged({"flap": 1.0, "flap_rate": 9.0}))
		K.put(choir, K.SOLID, B.parade("hymn", ["note", "star", "pair", "star"], [[B.GOLD, B.GOLD_HI], [B.ROSE, B.ROSE_HI], [B.AQUA, B.AQUA_HI]], B.INK, 9, 0.22), "HymnParade", Vector3.UP * 0.4, Vector3.ONE * 2.4, Vector3.ZERO, 1.8, {"initial": 0.4, "grow_time": 0.2, "fade_in": 0.02, "spin": 2.0, "decay": 0.8}, B.FLAT)
		K.put(choir, K.VEIL, K.column("hymn_pillar", [Color(1.0, 0.8, 0.3, 0.5), Color(1.0, 0.86, 0.45, 0.3), Color(1.0, 0.9, 0.6, 0.12), Color(1.0, 0.95, 0.8, 0.0)], 0.9, 18), "HymnPillar", Vector3.ZERO, Vector3(3.4, 2.6, 3.4), Vector3.ZERO, 0.9, {"initial": 0.5, "grow_time": 0.2, "fade_in": 0.01, "decay": 0.35}, {"opacity": 0.7, "noise_amt": 0.4, "noise_scale": Vector2(8.0, 1.5), "flow": Vector2(0.0, -3.0), "bias": 0.3, "taper": 0.5})
		M.show(choir)
	var song := c.open(origin, 1.8, "Song", c.caster)
	if song:
		K.put(song, K.SOLID, B.scatter("hymn", ["note", "star", "pair", "heart"], [[B.GOLD, B.GOLD_HI], [B.ROSE, B.ROSE_HI], [B.AQUA, B.AQUA_HI]], B.INK, 14, 9.5, 3.6, 0.32, 1.5), "HymnFountain", Vector3.UP * 1.2, Vector3.ONE, Vector3.ZERO, 1.6, {"initial": 1.0, "fade_in": 0.01, "cull": 9.0, "decay": 0.85, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 10.0, "drag": 1.2, "life": 1.6}))
		K.put(song, K.VEIL, B.waves("gold_flat", B.GOLD, B.GOLD_HI, B.GOLD_DK, 3, true), "HymnBeat", Vector3.UP * 0.08, Vector3.ONE * 7.0, Vector3(-PI / 2, 0, 0), 0.7, {"initial": 0.25, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(song)
	var team := M.allies(c, 12.0, [1, 2, 4][c.q])
	if not team.is_empty():
		var marks := c.open(origin, 1.2, "Chorus", null)
		if marks:
			marks.rotation.y = 0.0
			for i in team.size():
				var at: Vector3 = marks.to_local((team[i] as Node3D).global_position)
				K.put(marks, K.VEIL, B.rosette("gold", Color("f08a1e"), B.GOLD_HI, B.IVORY), "HymnChorus%d" % i, at + Vector3.UP * 0.06, Vector3.ONE * 1.4, Vector3.ZERO, 0.9, {"initial": 0.2, "grow_time": 0.4, "decay": 0.5, "delay": 0.12 + 0.05 * i, "spin": 1.5})
			M.show(marks)
	return true
