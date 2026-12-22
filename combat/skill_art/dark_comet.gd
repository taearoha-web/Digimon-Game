extends "res://combat/skill_art/_lord.gd"
## Dark Lord Lv.80: Dark Comet. A black star horned with violet and red flame hangs in a torn sky, then
## comes down whole on the seal under the foes and stands crags of obsidian round its crater.
## The last form of Fire Burst.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 6.0)
	var art := open(c, c.point, t, "windup")
	if art:
		toon(art, comet(), -eye(art) * 2.6 + Vector3.UP * 4.0, 0.95, Vector3(0.3, 0, 0), t, {"initial": 0.1, "grow_time": 0.95, "pop": 0.0, "decay": 0.99, "spin": 1.5})
		paint(art, field(), Vector3.UP * 0.05, r, t, {"initial": 0.12, "grow_time": 0.7, "decay": 0.99, "spin": 0.5})
		M.show(art)
	var feet := gather(c, duration, 0.05)
	if feet:
		paint(feet, seal(), Vector3.UP * 0.04, 1.7, t, {"decay": 0.94, "spin": 1.5})
		ink(feet, coil("staff"), DARK_INK, Vector3.UP * 0.1, Vector3(1.0, 2.2, 1.0), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(feet)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 6.0)
	var land := maxf(impact_delay, 0.05)
	var art := open(c, center, land + 1.4, "Comet")
	if art:
		var start := -eye(art) * 2.6 + Vector3.UP * 4.0
		toon(art, comet(), Vector3.UP * 0.7, 1.5, Vector3(0.12, 0, 0), land + 0.16, {"initial": 0.64, "grow_time": 0.6, "pop": 0.0, "decay": 0.92, "spin": 1.5, "slide": start - Vector3.UP * 0.7, "slide_time": land, "slide_ease": 3.0})
		paint(art, field(), Vector3.UP * 0.05, r, land + 1.3, {"initial": 0.98, "decay": 0.72, "spin": 0.5})
		toon(art, crags(r, 13, 2.1), Vector3.ZERO, 1.0, Vector3.ZERO, 1.2, {"delay": land, "pop": 0.13, "decay": 0.7})
		M.show(art)
	var burst := open(c, center, land + 1.3, "Burst") if not c.lite else null
	if burst:
		toon(burst, fires(r * 0.62, 11, 2.6, true, false), Vector3.ZERO, 1.0, Vector3.ZERO, 0.95, {"delay": land, "pop": 0.14, "decay": 0.6, "sway": 0.05})
		throw(burst, flurry("lord_comet", ROYAL, 28, 6.4, 8.0, 0.5, "fang", 0.34, 1.0), Vector3.ZERO, 1.0, 1.1, {"delay": land, "gravity": 11.0})
		ink(burst, arc("comet", -0.3, 5.6, 0.22), DARK_CUT, Vector3.UP * 0.4, r, Vector3.ZERO, 0.65, {"delay": land, "initial": 0.3, "grow_time": 0.35, "draw": 0.1, "hold": 0.2, "wipe": 0.3})
		M.show(burst)
	return true
