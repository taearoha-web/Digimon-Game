extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.90: Primal Legion (กองทัพบรรพกาล). The horned mask of the first beast looms up behind
## the Summoner; where each of its children will stand the ground is raked open by four golden
## claws, and they shoulder up through leaf and rock.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.08
	var art := gather(c, duration, 0.08)
	if art:
		toon(art, beast(), -eye(art) * 1.2 + Vector3.UP * 2.9, 1.35, Vector3(0.1, yaw_to_eye(art), 0), t, {"initial": 0.7, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -1.6, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("root"), Vector3.UP * 0.04, 1.9, t, {"decay": 0.95, "spin": 1.0})
		M.show(art)
	var marks := open(c, origin, t, "Rakes", c.caster)
	if marks:
		marks.rotation = Vector3.ZERO
		var n := int(skill.get("summon", {}).get("count", 3))
		for i in mini(n, 3):
			paint(marks, rake(), M.formation(skill, i, n) + Vector3.UP * 0.05, 1.5, t, {"decay": 0.96, "delay": 0.05 * i, "initial": 0.3, "grow_time": 0.3, "angles": Vector3(0, atan2(c.forward.x, c.forward.z), 0)})
		M.show(marks)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	var art := open(c, origin, 1.3, "Roar", c.caster)
	if art:
		toon(art, beast(), -eye(art) * 1.2 + Vector3.UP * 2.9, 1.65, Vector3(-0.1, yaw_to_eye(art), 0), 1.15, {"initial": 0.82, "grow_time": 0.12, "pop": 0.0, "decay": 0.68})
		paint(art, seal("root"), Vector3.UP * 0.04, 2.3, 1.2, {"initial": 0.83, "grow_time": 0.15, "decay": 0.6, "spin": 1.0})
		throw(art, flurry("grove_primal", LEAVES, 18, 4.2, 5.0, 0.46), Vector3.UP * 1.2, 1.0, 1.0)
		M.show(art)
	(VfxBudget.carry(func(): _arrive(c))).call_deferred()
	return true



static func _arrive(c: M.Cast) -> void:
	var pack := M.summons(c.parent, c.id, c.origin)
	for i in mini(pack.size(), 3):
		var who: Node3D = pack[i]
		var at := open(c, who.global_position * Vector3(1, 0, 1) + Vector3.UP * c.origin.y, 1.2, "Beast%d" % i)
		if at == null:
			return
		toon(at, leaf_cup("primal", 9, 0.55, -0.5, 1.0, 0.26, LEAVES, 0.9), Vector3.ZERO, 1.3, Vector3(0, i, 0), 1.0, {"pop": 0.14, "decay": 0.62})
		paint(at, rake(), Vector3.UP * 0.05, 1.8, 1.15, {"initial": 0.85, "grow_time": 0.12, "decay": 0.55})
		throw(at, flurry("grove_primal", LEAVES, 18, 4.2, 5.0, 0.46), Vector3.UP * 0.4, 0.9, 0.9)
		M.show(at)
