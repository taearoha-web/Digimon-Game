extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.90: Abyss Vortex. The ground turns to a whirlpool of night and becomes a mouth:
## fangs as tall as the foes rise along its rim and close over it. The last form of Smoke
## Bomb.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 7.5)
	var art := gather(c, duration, 0.05)
	if art:
		paint(art, pit(), Vector3.UP * 0.05, r, t, {"initial": 0.08, "grow_time": 0.95, "decay": 0.99, "spin": 3.0})
		toon(art, maw(r), Vector3(0, -0.1, 0), Vector3(1.0, 0.25, 1.0), Vector3.ZERO, t, {"pop": t * 0.8, "decay": 0.98, "delay": t * 0.2})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 7.5)
	var art := open(c, origin, 1.4, "Maw", c.caster)
	if art:
		paint(art, pit(), Vector3.UP * 0.05, r, 1.35, {"initial": 0.95, "decay": 0.62, "spin": 3.0})
		toon(art, maw(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.15, {"initial": 0.9, "grow_time": 0.1, "pop": 0.16, "decay": 0.68})
		ink(art, coil("abyss", 2, 0.9, 0.35, 0.05, 0.0), STREAK, Vector3.UP * 0.1, Vector3(r * 0.8, 3.0, r * 0.8), Vector3.ZERO, 0.95, {"draw": 0.3, "hold": 0.25, "wipe": 0.35, "spin": 4.0})
		throw(art, bats(), Vector3.ZERO, 1.6, 1.3, {"gravity": -0.5, "drag": 1.0})
		throw(art, flurry("shade_abyss", NIGHTS, 24, -3.0, 6.5, 0.5, "fang", 0.28, r * 0.8), Vector3.UP * 0.2, 1.0, 1.1, {"gravity": 7.0})
		M.show(art)
	return true


## The fangs of the abyss along a rim of [param radius] metres, leaning in.
static func maw(radius: float) -> ArrayMesh:
	return mesh("shade_maw_%d" % int(radius * 10), func(b: K.Builder):
		for i in 20:
			var out := ring_dir(i, 20)
			var tall := 2.8 if i % 2 == 0 else 1.7
			var at := out * (radius - 0.35)
			foot(b, at, 0.03 * (i % 4))
			vine(b, [at - Vector3.UP * 0.1, at + Vector3.UP * tall * 0.55 + out * 0.12, at + Vector3.UP * tall - out * tall * 0.42], 0.3 if i % 2 == 0 else 0.2, 0.01, MOONLIT if i % 2 == 0 else LILAC, VIOLET, INKED, 0.045, 5, 6)
		b.phase = 0.0
		foot(b, Vector3.ZERO))


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 1.0, 4)
