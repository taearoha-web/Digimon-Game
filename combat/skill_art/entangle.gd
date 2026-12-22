extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.10: Entangle. The ground's wreath prints itself under the foes and stirs with
## shoots; then a ring of thorned vines bursts up along its rim and closes on them like a hand.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 4.8)
	var art := open(c, c.point, t, "windup")
	if art:
		paint(art, field("root"), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.7, "decay": 0.97, "spin": 0.25})
		toon(art, claws("grip", r, 11, 1.95), Vector3(0, -0.12, 0), Vector3(1.0, 0.45, 1.0), Vector3(0, 0.25 * t, 0), t, {"draw": t * 2.6, "pop": 0.0, "sway": 0.05, "decay": 0.97, "delay": t * 0.25})
		M.show(art)
	var staff := gather(c, duration, 0.05)
	if staff:
		paint(staff, seal(), Vector3.UP * 0.04, 1.2, t, {"decay": 0.92, "spin": 2.0})
		ink(staff, coil("staff"), VINE_INK, Vector3.UP * 0.1, Vector3(0.95, 2.0, 0.95), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(staff)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 4.8)
	var art := open(c, center, 1.3, "Grip")
	if art:
		toon(art, claws("grip", r, 11, 1.95), Vector3.ZERO, 1.0, Vector3(0, 0.2, 0), 1.15, {"draw": 0.15, "hold": 0.62, "wipe": 0.4, "pop": 0.0, "decay": 0.97})
		paint(art, field("root"), Vector3.UP * 0.05, r, 1.2, {"initial": 0.97, "decay": 0.55, "spin": 0.25})
		throw(art, flurry("grove_grip", LEAVES, 22, 4.0, 6.0, 0.5, "leaf", 0.24, r * 0.7), Vector3.ZERO, 1.0, 1.1, {"gravity": 8.0})
		toon(art, claws("fist", r * 0.45, 5, 1.2, 0.13), Vector3.ZERO, 1.0, Vector3.ZERO, 1.0, {"draw": 0.13, "hold": 0.55, "wipe": 0.35, "pop": 0.0, "decay": 0.97, "delay": 0.05})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.8, 60, 3, LEAVES, "leaf")
