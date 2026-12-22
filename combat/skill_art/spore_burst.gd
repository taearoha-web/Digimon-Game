extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.15: Spore Burst. Painted toadstools shove up in two rings round the Summoner, and
## the moment they stand they all puff a rolling cloud of spores out to the rim.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var r := M.radius(skill, 5.0)
	var art := gather(c, duration, 0.05)
	if art:
		toon(art, mushrooms(r), Vector3.ZERO, Vector3(1.0, 0.55, 1.0), Vector3.ZERO, t, {"pop": t * 0.8, "decay": 0.98})
		paint(art, field("rose"), Vector3.UP * 0.05, r, t, {"initial": 0.15, "grow_time": 0.8, "decay": 0.97})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var r := M.radius(skill, 5.0)
	var art := open(c, origin, 1.25, "Spores")
	if art:
		toon(art, mushrooms(r), Vector3.ZERO, 1.0, Vector3.ZERO, 1.1, {"initial": 0.9, "grow_time": 0.12, "pop": 0.0, "decay": 0.72, "sway": 0.02})
		throw(art, puffs("spore", Color("ffe6f4"), Color("e08ad0"), Color("7a2a78"), 15, 5.0, 0.5, r * 0.45), Vector3(0, 0.1, 0), 1.0, 0.8, {"gravity": -0.8, "drag": 2.6})
		paint(art, field("rose"), Vector3.UP * 0.05, r, 1.0, {"initial": 0.98, "decay": 0.5})
		throw(art, flurry("grove_spore", [[GOLD, CREAM, AMBER], [Color("b45cff"), Color("f0d8ff"), Color("5a1a98")]], 26, 3.0, 5.5, 0.24, "round", 0.5, r * 0.8), Vector3.ZERO, 1.0, 1.2, {"gravity": 3.0})
		M.show(art)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	hit(parent, skill, at, 0.75, 60, 3, PETALS, "petal")
