extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.70: Alpha Wolves (ฝูงหมาป่าจ่าฝูง). The hunters' moon climbs behind the Summoner and
## the alpha's head throws itself back before it; three wolves whirl up out of moonlit paws.
## The second form of Wolf Pack.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.08
	var art := gather(c, duration, 0.08)
	if art:
		toon(art, moon(), -eye(art) * 1.7 + Vector3.UP * 3.0, 1.45, Vector3(0.1, yaw_to_eye(art), 0), t, {"initial": 0.6, "grow_time": 0.9, "pop": 0.0, "decay": 0.98, "slide": Vector3(0, -1.6, 0), "slide_time": t, "slide_ease": -2.0})
		toon(art, wolf(), -eye(art) * 1.0 + Vector3.UP * 2.9, 1.2, Vector3(0.1, yaw_to_eye(art), 0), t, {"pop": t * 0.7, "delay": t * 0.3, "decay": 0.98})
		M.show(art)
	var marks := open(c, origin, t, "Paws", c.caster)
	if marks:
		marks.rotation = Vector3.ZERO
		var n := int(skill.get("summon", {}).get("count", 3))
		for i in mini(n, 3):
			paint(marks, seal("moon"), M.formation(skill, i, n) + Vector3.UP * 0.05, 1.3, t, {"decay": 0.96, "delay": 0.04 * i, "angles": Vector3(0, atan2(c.forward.x, c.forward.z), 0)})
		M.show(marks)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.3, "Howl", c.caster)
	if art:
		toon(art, moon(), -eye(art) * 1.7 + Vector3.UP * 3.0, 1.75, Vector3(0.1, yaw_to_eye(art), 0), 1.15, {"initial": 0.83, "grow_time": 0.15, "pop": 0.0, "decay": 0.68})
		toon(art, wolf(), -eye(art) * 1.0 + Vector3.UP * 2.9, 1.45, Vector3(-0.35, yaw_to_eye(art), 0), 1.1, {"initial": 0.83, "grow_time": 0.12, "pop": 0.0, "decay": 0.66})
		throw(art, flurry("grove_fur", [[STEEL, FROST, NAVY], [FROST, Color.WHITE, STEEL]], 14, 3.4, 3.4, 0.42, "fang", 0.3), Vector3.UP * 2.8 - eye(art) * 0.8, 1.2, 0.9)
		M.show(art)
	(VfxBudget.carry(func(): _arrive(c))).call_deferred()
	return true



static func _arrive(c: M.Cast) -> void:
	var pack := M.summons(c.parent, c.id, c.origin)
	for i in mini(pack.size(), 3):
		var who: Node3D = pack[i]
		var at := open(c, who.global_position * Vector3(1, 0, 1) + Vector3.UP * c.origin.y, 1.2, "Wolf%d" % i)
		if at == null:
			return
		ink(at, coil("wolf", 3, 0.8, 0.8, 0.09), FROST_INK, Vector3.UP * 0.05, Vector3(1.05, 2.1, 1.05), Vector3.ZERO, 0.7, {"draw": 0.18, "hold": 0.14, "wipe": 0.32, "spin": 5.0})
		paint(at, seal("moon"), Vector3.UP * 0.05, 1.6, 1.15, {"initial": 0.8, "grow_time": 0.15, "decay": 0.5})
		throw(at, flurry("grove_fur", [[STEEL, FROST, NAVY], [FROST, Color.WHITE, STEEL]], 14, 3.4, 3.4, 0.42, "fang", 0.3), Vector3.UP * 0.4, 1.0, 0.8)
		M.show(at)
