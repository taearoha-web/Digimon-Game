extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.76: Sylvan Ray (รังสีแห่งป่า). A sunflower wider than the Summoner opens before
## the staff like the mouth of a cannon and pours out a solid ray of sunlight wound in vines;
## a second giant flower is burnt open behind the foe. The great form of Thorn Shot.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, sunflower(), Vector3(0, 1.35, 0.95), 1.15, Vector3(PI / 2, 0, 0), t, {"initial": 0.12, "grow_time": 0.95, "decay": 0.97, "pop": 0.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.92, "spin": 1.6})
		ink(art, coil("ray"), GOLD_INK, Vector3.UP * 0.1, Vector3(1.4, 2.2, 1.4), Vector3.ZERO, t, {"draw": t * 0.8, "hold": t, "spin": -5.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 0.75, "Mouth", c.caster)
	if art:
		toon(art, sunflower(), Vector3(0, 1.35, 0.95), 1.3, Vector3(PI / 2, 0, 0), 0.6, {"initial": 0.88, "grow_time": 0.15, "decay": 0.5, "pop": 0.0, "spin": 0.0})
		paint(art, seal("gold"), Vector3.UP * 0.04, 2.2, 0.7, {"initial": 0.86, "decay": 0.5, "spin": 1.6})
		throw(art, flurry("grove_sun", [[AMBER, GOLD, Color("7a3a08")], [JADE, LIME, LINE]], 16, 4.5, 3.0, 0.42, "petal"), Vector3(0, 1.3, 1.1), 1.0, 0.75)
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:
	var life := seconds + 0.62
	var art := beat(parent, skill, from, life, "Ray")
	if art == null:
		return null
	var way := lay(from, to)
	ink(art, dash("ray", 0.8), GOLD_INK, Vector3.ZERO, Vector3(1.6, 1.6, float(way[1]) + 0.6), way[0], life, {"draw": seconds, "hold": seconds + 0.24, "wipe": 0.34, "streaks": Vector2(5.0, 6.0), "brush": 1.0})
	for k in 2:
		toon(art, whip(0.9 if k == 0 else -0.9), Vector3.ZERO, Vector3(0.9, 0.9, way[1]), way[0], life, {"draw": seconds, "hold": seconds + 0.24, "wipe": 0.3, "pop": 0.0, "decay": 0.95})
	M.show(art)
	# The ray stands on after it lands; only its bright head is the projectile.
	var head := beat(parent, skill, from, seconds + 0.1, "Flight")
	if head == null:
		return null
	toon(head, pow_star("sun", Color.WHITE, GOLD, AMBER, 10), Vector3.ZERO, 0.8, Vector3(0, yaw_to_eye(head), 0), seconds + 0.1, {"travel": to - from, "pop": 0.0, "decay": 0.95, "spin": 6.0})
	M.show(head)
	return head


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	if not M.contact_ok(String(skill.id), 60):
		return
	var art := beat(parent, skill, at, 1.1, "Bloom")
	if art == null:
		return
	var back := -eye(art) * 0.9
	toon(art, sunflower(), back, 2.3, Vector3(PI / 2 - 0.35, yaw_to_eye(art), 0), 0.95, {"pop": 0.2, "decay": 0.62})
	toon(art, pow_star("sun", Color.WHITE, GOLD, AMBER, 10), eye(art) * 0.6, 1.3, Vector3(-0.35, yaw_to_eye(art), 0.0), 0.2, {"pop": 0.06, "decay": 0.5})
	throw(art, flurry("grove_ray", [[AMBER, GOLD, Color("7a3a08")], [GOLD, CREAM, AMBER], [JADE, LIME, LINE]], 22, 6.5, 5.0, 0.5, "petal"), Vector3.ZERO, 1.0, 1.0)
	paint(art, seal("gold"), Vector3(0, 0.05 - at.y, 0), 2.1, 0.9, {"initial": 0.2, "grow_time": 0.2, "decay": 0.5, "spin": 1.0})
	M.show(art)
