extends RefCounted
## Bard Lv.50: Grand Finale. The stage is set round the foes: a proscenium of crimson drapes
## and gold rises behind them and the Bard's great lute comes down over the boards. On the
## release it lands its last chord: a star of rose and gold bursts, bands of sound roll out to
## the very edge of the area, stars and notes rain like confetti. Cosmetic only (the hit is the
## release).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.15) + 0.05
	var r := M.radius(skill, 9.5)
	var point := Vector3(aim.x, origin.y, aim.z)
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.7, t)
		M.show(art)
	var stage := c.open(point + M.away(parent) * r * 0.5, t, "Stage", null)
	if stage:
		S.face_away(stage)
		stage.rotation.y += PI
		K.put(stage, K.SOLID, B.proscenium(), "FinaleCurtain", Vector3.ZERO, Vector3(1.25, 0.94, 1.0), Vector3.ZERO, t, {"initial": 1.0, "fade_in": 0.02, "decay": 0.995, "cull": 4.0}, B.FLAT.merged({"slide": Vector3(0, -5.6, 0), "slide_time": t * 0.6, "slide_ease": -2.2}))
		M.show(stage)
	c.fit = K.frame(parent, point, origin, 6.5, 0.0)
	var area := c.open(point, t, "Lute", null)
	if area:
		S.face_away(area)
		area.rotation.y += PI
		K.put(area, K.SOLID, B.lute("finale", Color("e02868"), Color("8a1450")), "FinaleLute", Vector3(0, 4.4, -0.5), Vector3.ONE * 1.6, Vector3(0, 0, 0.35), t, {"initial": 0.2, "grow_time": 0.6, "fade_in": 0.06, "decay": 0.99, "delay": t * 0.25, "travel": Vector3(0, 0.6, 0)}, B.BODY)
		K.put(area, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 26), "FinaleMark", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, t, {"initial": 0.4, "grow_time": 0.6, "fade_in": 0.15, "spin": 0.4, "decay": 0.98, "priority": -1})
		M.show(area)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var r := M.radius(skill, 9.5)
	var point := Vector3(center.x, origin.y, center.z)
	var stage := c.open(point + M.away(parent) * r * 0.5, 1.35, "Stage", null)
	if stage:
		S.face_away(stage)
		stage.rotation.y += PI
		K.put(stage, K.SOLID, B.proscenium(), "FinaleCurtain", Vector3.ZERO, Vector3(1.25, 0.94, 1.0), Vector3.ZERO, 1.3, {"initial": 1.05, "grow_time": 0.1, "fade_in": 0.002, "decay": 0.75, "cull": 4.0}, B.FLAT)
		M.show(stage)
	c.fit = K.frame(parent, point, origin, 6.5, 0.0)
	var chord := c.open(point, 1.35, "Chord", null)
	if chord:
		S.face_away(chord)
		chord.rotation.y += PI
		K.put(chord, K.SOLID, B.lute("finale", Color("e02868"), Color("8a1450")), "FinaleLute", Vector3(0, 2.2, -0.5), Vector3.ONE * 1.9, Vector3(0, 0, 0.35), 0.9, {"initial": 1.0, "fade_in": 0.002, "decay": 0.72, "pulse": true}, B.BODY.merged({"slide": Vector3(0, 1.6, 0), "slide_time": 0.08, "slide_ease": 1.6}))
		K.put(chord, K.SOLID, B.pop("rose", B.ROSE, B.INK, 15), "FinalePop", Vector3.UP * 1.6, Vector3.ONE * 3.6, Vector3.ZERO, 0.34, {"initial": 0.3, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.55, "face_camera": true}, B.FLAT)
		K.put(chord, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 26), "FinalePrint", Vector3.UP * 0.05, Vector3.ONE * r / c.fit, Vector3.ZERO, 1.3, {"initial": 1.0, "fade_in": 0.01, "spin": 0.4, "decay": 0.65, "priority": -1})
		for k in 2:
			K.put(chord, K.VEIL, B.waves(["rose_flat", "gold_flat"][k], [B.ROSE, B.GOLD][k], [B.ROSE_HI, B.GOLD_HI][k], B.INK, 3, true), "FinaleWave%d" % k, Vector3.UP * (0.2 + 0.4 * k), Vector3.ONE * r / c.fit * (1.0 - 0.2 * k), Vector3(-PI / 2, 0, 0), 0.65, {"initial": 0.15, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.45, "delay": 0.14 * k})
		M.show(chord)
	var rain := c.open(point, 1.4, "Confetti", null)
	if rain:
		K.put(rain, K.SOLID, B.scatter("finale", ["star", "note", "heart", "pair"], [[B.GOLD, B.GOLD_HI], [B.ROSE, B.ROSE_HI], [B.AQUA, B.AQUA_HI], [B.VIOLET, B.VIOLET_HI]], B.INK, 26, 10.0, 10.0, 0.5), "FinaleConfetti", Vector3.UP * 1.5, Vector3.ONE, Vector3.ZERO, 1.35, {"initial": 1.0, "fade_in": 0.01, "cull": 10.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 12.0, "drag": 1.1, "life": 1.35}))
		M.show(rain)
	return true
