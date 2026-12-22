extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.50: Wolf Pack. Moonlit paw prints press into the ground where the wolves will
## stand; the head of the wolf spirit rises behind the Summoner and howls the pack in.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.08
	var art := gather(c, duration, 0.08)
	if art:
		toon(art, wolf(), -eye(art) * 1.0 + Vector3.UP * 3.05, 1.25, Vector3(0.1, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.3, 0), "slide_time": t, "slide_ease": -2.0})
		M.show(art)
	var marks := open(c, origin, t, "Paws", c.caster)
	if marks:
		marks.rotation = Vector3.ZERO
		var n := int(skill.get("summon", {}).get("count", 2))
		for i in mini(n, 3):
			paint(marks, seal("moon"), M.formation(skill, i, n) + Vector3.UP * 0.05, 1.15, t, {"decay": 0.96, "delay": 0.04 * i, "angles": Vector3(0, atan2(c.forward.x, c.forward.z), 0)})
		M.show(marks)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.15, "Howl", c.caster)
	if art:
		toon(art, wolf(), -eye(art) * 1.0 + Vector3.UP * 3.05, 1.45, Vector3(-0.35, yaw_to_eye(art), 0), 1.0, {"initial": 0.87, "grow_time": 0.15, "pop": 0.0, "decay": 0.66})
		throw(art, flurry("grove_fur", [[STEEL, FROST, NAVY], [FROST, Color.WHITE, STEEL]], 14, 3.4, 3.4, 0.42, "fang", 0.3), Vector3.UP * 2.9 - eye(art) * 0.8, 1.0, 0.9)
		M.show(art)
	(VfxBudget.carry(func(): _arrive(c))).call_deferred()
	return true



static func _arrive(c: M.Cast) -> void:
	var pack := M.summons(c.parent, c.id, c.origin)
	for i in mini(pack.size(), 3):
		var who: Node3D = pack[i]
		var at := open(c, who.global_position * Vector3(1, 0, 1) + Vector3.UP * c.origin.y, 1.1, "Wolf%d" % i)
		if at == null:
			return
		ink(at, coil("wolf", 3, 0.8, 0.8, 0.09), FROST_INK, Vector3.UP * 0.05, Vector3(0.95, 1.9, 0.95), Vector3.ZERO, 0.7, {"draw": 0.18, "hold": 0.14, "wipe": 0.32, "spin": 5.0})
		paint(at, seal("moon"), Vector3.UP * 0.05, 1.45, 1.05, {"initial": 0.8, "grow_time": 0.15, "decay": 0.5})
		throw(at, flurry("grove_fur", [[STEEL, FROST, NAVY], [FROST, Color.WHITE, STEEL]], 14, 3.4, 3.4, 0.42, "fang", 0.3), Vector3.UP * 0.4, 0.9, 0.8)
		M.show(at)
