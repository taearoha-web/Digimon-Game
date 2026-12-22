extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.80: World Tree (ต้นไม้โลก). A sapling breaks the ground behind the foes and on the
## release grows into the World Tree itself; its golden fruit falls on the whole wreath under
## it and where it lands a meadow of flowers bursts open.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 8.5)
	var art := open(c, c.point, t, "windup")
	if art:
		var back := -eye(art) * 3.6
		toon(art, tree(), back, 0.36, Vector3.ZERO, t, {"initial": 0.1, "grow_time": 0.95, "pop": 0.0, "decay": 0.98, "sway": 0.03})
		paint(art, field("root"), Vector3.UP * 0.05, r, t, {"initial": 0.1, "grow_time": 0.8, "decay": 0.98, "spin": 0.2})
		M.show(art)
	var staff := gather(c, duration, 0.05)
	if staff:
		paint(staff, seal("gold"), Vector3.UP * 0.04, 1.6, t, {"decay": 0.94, "spin": 1.6})
		ink(staff, coil("staff"), GOLD_INK, Vector3.UP * 0.1, Vector3(1.1, 2.2, 1.1), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(staff)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 8.5)
	var land := maxf(impact_delay, 0.05)
	var art := open(c, center, land + 1.35, "Tree")
	if art:
		var back := -eye(art) * 3.6
		toon(art, tree(), back, 1.15, Vector3.ZERO, land + 1.25, {"initial": 0.31, "grow_time": 0.3, "pop": 0.0, "decay": 0.78, "sway": 0.02})
		paint(art, field("root"), Vector3.UP * 0.05, r, land + 1.2, {"initial": 0.98, "decay": 0.66, "spin": 0.2})
		toon(art, fruit_rain(r, 17, 0.12), Vector3.ZERO, 1.0, Vector3.ZERO, land + 0.16, {"fall": Vector3(0, 6.5, 0), "fall_time": maxf(land - 0.12, 0.05), "pop": 0.0, "decay": 0.92})
		M.show(art)
	var burst := open(c, center, land + 1.4, "Meadow") if not c.lite else null
	if burst:
		toon(burst, meadow(r, 30, 0.72), Vector3.ZERO, 1.0, Vector3.ZERO, 1.15, {"delay": land, "pop": 0.18, "decay": 0.66})
		throw(burst, flurry("grove_tree", MIXED, 30, 5.5, 8.0, 0.6, "leaf", 0.26, r * 0.6), Vector3.ZERO, 1.0, 1.1, {"delay": land, "gravity": 9.0})
		M.show(burst)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.9, 60, 4, PETALS, "petal")
