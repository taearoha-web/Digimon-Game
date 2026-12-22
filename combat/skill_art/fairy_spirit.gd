extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.84: Fairy Spirit (ภูตแห่งพงไพร). A rosebud grows beside the Summoner and opens on the
## fairy, and wings of painted petals unfold behind her. The last form of Regrowth.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.08
	var spot := M.formation(skill, 0, 1)
	var art := open(c, origin + spot, t, "windup")
	if art:
		toon(art, leaf_cup("bud", 7, 1.25, 0.75, 1.45, 0.42, PETALS), Vector3.ZERO, 0.8, Vector3.ZERO, t, {"pop": t * 0.9, "decay": 0.98})
		paint(art, seal("rose"), Vector3.UP * 0.04, 1.5, t, {"decay": 0.96, "spin": 1.0})
		M.show(art)
	var staff := gather(c, duration, 0.05)
	if staff:
		paint(staff, seal(), Vector3.UP * 0.04, 1.25, t, {"decay": 0.94, "spin": 1.6})
		M.show(staff)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	(VfxBudget.carry(func(): _arrive(c))).call_deferred()
	return true



static func _arrive(c: M.Cast) -> void:
	var found := M.summons(c.parent, c.id, c.origin)
	var fairy: Node3D = found[0] if not found.is_empty() else null
	var at := fairy.global_position if fairy else c.origin + M.formation(c.skill, 0, 1)
	at.y = c.origin.y
	var bloom_root := open(c, at, 1.4, "Bloom")
	if bloom_root:
		toon(bloom_root, rose(), Vector3(0, -0.05, 0), 1.55, Vector3.ZERO, 1.2, {"initial": 0.5, "grow_time": 0.16, "pop": 0.0, "decay": 0.66, "spin": 0.4})
		paint(bloom_root, seal("rose"), Vector3.UP * 0.04, 1.9, 1.3, {"initial": 0.75, "grow_time": 0.15, "decay": 0.6, "spin": 1.0})
		throw(bloom_root, butterflies(), Vector3.ZERO, 0.9, 1.4, {"gravity": -0.4, "drag": 1.2, "decay": 0.95})
		M.show(bloom_root)
	var wing_root := open(c, at, 1.5, "Wings", fairy)
	if wing_root:
		toon(wing_root, wings(), -eye(wing_root) * 0.35 + Vector3.UP * 1.25, 0.8, Vector3(-0.15, yaw_to_eye(wing_root), 0), 1.4, {"pop": 0.28, "decay": 0.72, "delay": 0.05})
		throw(wing_root, hearts(), Vector3.ZERO, 0.9, 1.3, {"gravity": -0.3, "drag": 1.4, "decay": 0.95})
		M.show(wing_root)
