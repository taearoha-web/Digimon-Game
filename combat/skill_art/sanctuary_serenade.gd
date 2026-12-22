extends RefCounted
## Bard Lv.64: Sanctuary Serenade. The Bard's own lute, tall as a door, stands behind them in
## a chapel of aqua light; eight shields of the clef keep the wall, hearts and notes rise
## inside, and the ward rolls out to the party. Cosmetic only (buff and heal are the hero's).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "ward", Color("2f7ae0"), B.AQUA_HI, B.GOLD_HI, 1.9, t)
		B.bloom(art, B.emblem("heart", B.AQUA, B.AQUA_HI, B.INK_BLUE), art.to_local(c.hand()) + Vector3.UP * 0.25, 0.55, t)
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	c.fit = K.frame(parent, origin, origin, 4.6, 1.2)
	var art := c.open(origin, 1.6, "Chapel", c.caster)
	if art:
		S.face_away(art)
		K.put(art, K.SOLID, B.lute("serenade", Color("1f8ad0"), Color("164a9a"), B.INK_BLUE), "SerenadeLute", Vector3(0, 2.0, 1.4), Vector3.ONE * 1.3, Vector3(0, PI, -0.3), 1.55, {"initial": 0.2, "grow_time": 0.12, "fade_in": 0.01, "decay": 0.84, "pulse": true}, B.BODY)
		K.put(art, K.VEIL, M.dome("serenade_ink", Color("1e9ad8"), Color(0.35, 0.82, 1.0, 0.2), 12), "SerenadeDome", Vector3.ZERO, Vector3(2.7, 3.2, 2.7), Vector3.ZERO, 1.5, {"initial": 0.4, "grow_time": 0.18, "fade_in": 0.02, "spin": 0.5, "decay": 0.75})
		K.put(art, K.SOLID, B.shield_wall("ward8", Color("2358c8"), Color("4aa8ff"), B.INK_BLUE, 8, 0.2), "SerenadeWall", Vector3.UP * 0.6, Vector3.ONE * 2.7, Vector3.ZERO, 1.5, {"initial": 1.0, "fade_in": 0.02, "spin": 1.0, "decay": 0.82}, B.FLAT.merged({"slide": Vector3(0, 1.5, 0), "slide_time": 0.14, "slide_ease": 2.0}))
		K.put(art, K.VEIL, B.rosette("ward", Color("2f7ae0"), B.AQUA_HI, B.GOLD_HI, 16), "SerenadePrint", Vector3.UP * 0.05, Vector3.ONE * 3.3, Vector3.ZERO, 1.5, {"initial": 0.5, "grow_time": 0.15, "fade_in": 0.01, "spin": -0.6, "decay": 0.75, "priority": -1})
		K.put(art, K.SOLID, B.scatter("serenade", ["heart", "note"], [[B.ROSE, B.ROSE_HI], [B.AQUA, B.AQUA_HI], [B.GOLD, B.GOLD_HI]], B.INK_BLUE, 12, 5.5, 1.8, 0.32, 1.4), "SerenadeHearts", Vector3.UP * 0.8, Vector3.ONE, Vector3.ZERO, 1.4, {"initial": 1.0, "fade_in": 0.01, "cull": 6.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 2.5, "drag": 1.6, "life": 1.4}))
		K.put(art, K.VEIL, B.waves("ward_flat", Color("4aa8ff"), B.AQUA_HI, B.INK_BLUE, 2, true), "SerenadeBeat", Vector3.UP * 0.09, Vector3.ONE * 6.0, Vector3(-PI / 2, 0, 0), 0.6, {"initial": 0.3, "grow_time": 0.9, "fade_in": 0.01, "decay": 0.4})
		M.show(art)
	return true
