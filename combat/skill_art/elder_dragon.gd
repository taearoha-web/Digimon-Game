extends "res://combat/skill_art/_grove.gd"
## Summoner Lv.100: Elder Dragon (มังกรบรรพกาล). A golden seal as wide as the dragon burns into the
## ground, the Elder's own head and burning wings unfold over it, and the living dragon steps
## through them in a gust of golden scales.


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.08
	var spot := M.formation(skill, 0, 1)
	var art := open(c, origin + spot, t, "windup")
	if art:
		toon(art, dragon(), -eye(art) * 1.0 + Vector3.UP * 3.0, 1.4, Vector3(0.12, yaw_to_eye(art), 0), t, {"initial": 0.6, "grow_time": 0.9, "pop": t * 0.8, "decay": 0.98, "slide": Vector3(0, -2.4, 0), "slide_time": t, "slide_ease": -2.0})
		paint(art, seal("gold"), Vector3.UP * 0.05, 3.0, t, {"decay": 0.98, "spin": 0.8, "initial": 0.15, "grow_time": 0.8})
		M.show(art)
	var staff := gather(c, duration, 0.05)
	if staff:
		paint(staff, seal("gold"), Vector3.UP * 0.04, 1.4, t, {"decay": 0.94, "spin": 1.6})
		ink(staff, coil("staff"), GOLD_INK, Vector3.UP * 0.1, Vector3(1.0, 2.2, 1.0), Vector3.ZERO, t, {"draw": t * 0.6, "hold": t, "spin": -3.0})
		M.show(staff)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := release(parent, skill, center, origin)
	(VfxBudget.carry(func(): _arrive(c))).call_deferred()
	return true



static func _arrive(c: M.Cast) -> void:
	var found := M.summons(c.parent, c.id, c.origin)
	var at := (found[0] as Node3D).global_position if not found.is_empty() else c.origin + M.formation(c.skill, 0, 1)
	at.y = c.origin.y
	var art := open(c, at, 1.6, "Gate")
	if art == null:
		return
	var back := -eye(art)
	toon(art, dragon_wings(), back * 1.5 + Vector3.UP * 1.9, 1.1, Vector3(0.05, yaw_to_eye(art), 0), 1.4, {"pop": 0.24, "decay": 0.7})
	toon(art, dragon(), back * 1.3 + Vector3.UP * 3.35, 1.45, Vector3(0.05, yaw_to_eye(art), 0), 1.3, {"initial": 0.95, "grow_time": 0.12, "pop": 0.0, "decay": 0.68})
	paint(art, seal("gold"), Vector3.UP * 0.05, 3.8, 1.5, {"initial": 0.8, "grow_time": 0.15, "decay": 0.6, "spin": 0.8})
	throw(art, flurry("grove_scales", [[AMBER, GOLD, Color("7a3a08")], [Color("d8321e"), GOLD, Color("5a1808")], [GOLD, CREAM, AMBER]], 26, 5.5, 7.0, 0.4, "round", 0.4), Vector3.UP * 0.8, 1.0, 1.3)
	ink(art, coil("dragon", 3, 0.9, 0.75, 0.03), GOLD_INK, Vector3.UP * 0.1, Vector3(2.0, 3.6, 2.0), Vector3.ZERO, 0.95, {"draw": 0.25, "hold": 0.25, "wipe": 0.4, "spin": 3.0})
	M.show(art)
