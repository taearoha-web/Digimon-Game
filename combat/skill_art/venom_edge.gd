extends "res://combat/skill_art/_shade.gd"
## Assassin Lv.5: Venom Edge. Venom coils up the blade, and where it strikes a great viper lunges
## over the foe with its jaws wide and bites.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := gather(c, duration, 0.05)
	if art:
		ink(art, coil("venom", 2, 1.2, 0.6, 0.07), VENOM_CUT.merged({"beam": 1.0}), Vector3.UP * 0.1, Vector3(0.95, 1.9, 0.95), Vector3.ZERO, t, {"draw": t * 0.7, "hold": t, "spin": -5.0})
		toon(art, knife(), c.local(art, c.hand()) + Vector3(0, 0.2, 0.9), 1.0, Vector3.ZERO, t, {"pop": t * 0.7, "decay": 0.97, "glow_color": VENOM, "glow": 0.35})
		paint(art, seal(), Vector3.UP * 0.04, 1.1, t, {"decay": 0.92, "spin": 4.0})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, center, 0.95, "Viper")
	if art:
		var back := -eye(art)
		toon(art, viper(), back * 0.85 + Vector3.UP * 2.3, 1.5, Vector3(0.0, yaw_to_eye(art), 0), 0.9, {"pop": 0.1, "decay": 0.66, "slide": back * 0.6 + Vector3.UP * 0.5, "slide_time": 0.12, "slide_ease": -2.0})
		slash(art, VENOM_CUT, Vector3.UP * 1.0 - back * 0.55, 1.4, 0.7, 0.75, {})
		throw(art, flurry("shade_venom", [[VENOM, TOXIC, BOG], [MOSS, VENOM, BOG]], 16, 4.6, 4.4, 0.3, "round", 0.42, 0.3), Vector3.UP * 1.0, 1.0, 0.9, {"gravity": 9.0})
		paint(art, venom_pool(), Vector3.UP * 0.04, 1.35, 0.95, {"initial": 0.2, "grow_time": 0.2, "decay": 0.6})
		M.show(art)
	return true


## A splash of venom on the ground, thick lobes with an ink edge.
static func venom_pool() -> ArrayMesh:
	return flat_mesh("shade_venom_pool", func(b: K.Builder):
		for pass_ in 3:
			var pts := [Vector3.UP * 0.005 * pass_]
			for i in 49:
				var a := TAU * i / 48.0
				var r := 0.72 + 0.2 * sin(a * 7.0) + 0.08 * sin(a * 11.0 + 1.0)
				r *= [1.0, 0.9, 0.5][pass_]
				pts.append(Vector3(sin(a) * r, 0.005 * pass_, cos(a) * r))
			var col: Color = [BOG, VENOM, TOXIC][pass_]
			b.fan(pts, col, Color(col, 0.95)))
