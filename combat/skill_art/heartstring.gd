extends RefCounted
## Bard Lv.60: Heartstring. The lute's string draws back a golden arrow with a heart for its
## head and two notes for its feathers. It runs the foe through: a great heart leaps out of
## the foe, bound round in golden string (the slow), and bursts in little hearts.
## Cosmetic only (the projectile's own flight carries the hit).
const K := preload("res://combat/god_art/_kit_arcane.gd")
const S := preload("res://combat/star_art/_kit_star_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const B := preload("res://combat/skill_art/_bard_kit.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := M.windup(parent, skill, origin, aim, visual)
	var t := maxf(duration, 0.12) + 0.05
	var art := c.open(origin, t, "Windup", c.caster)
	if art:
		B.gather(art, "rose", B.ROSE, B.ROSE_HI, B.GOLD_HI, 1.5, t)
		K.put(art, K.SOLID, B.string_arrow(), "HeartArrow", art.to_local(c.hand()) + Vector3(0, 0.2, 1.45), Vector3.ONE * 0.62, Vector3.ZERO, t, {"initial": 0.3, "grow_time": 0.5, "fade_in": 0.05, "travel": Vector3(0, 0, -0.35), "decay": 0.97, "front": true}, B.FLAT)
		K.put(art, K.VEIL, B.waves("rose_arc", B.ROSE, B.ROSE_HI), "HeartString", art.to_local(c.hand()) + Vector3(0, 0.15, 0.3), Vector3(0.9, 0.9, 0.9), Vector3(0, -PI / 2, PI / 2), t, {"initial": 0.5, "grow_time": 0.6, "fade_in": 0.1, "decay": 0.95})
		M.show(art)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := M.release(parent, skill, center, origin)
	var art := c.open(origin, 0.35, "Twang", c.caster)
	if art:
		K.put(art, K.VEIL, B.waves("rose_ring", B.ROSE, B.ROSE_HI, B.INK, 2, true), "HeartTwang", art.to_local(c.hand()) + Vector3(0, 0.1, 0.4), Vector3.ONE * 1.1, Vector3.ZERO, 0.3, {"initial": 0.2, "grow_time": 0.8, "fade_in": 0.01, "decay": 0.5})
		M.show(art)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, _size: float) -> Node3D:

	var c := M.beat(parent, skill, from)
	var art := c.open(from, seconds + 0.05, "Arrow", null)
	if art == null: return null
	art.rotation.y = 0.0
	var go := {"initial": 1.0, "travel": to - from, "fade_in": 0.02, "decay": 0.97}
	K.put(art, K.SOLID, B.string_arrow(), "BardCarrier", Vector3.ZERO, Vector3.ONE * 1.1, M.toward(to - from), seconds, go.merged({"front": true, "initial": 0.35, "grow_time": 0.6}, true), B.FLAT)
	K.put(art, K.VEIL, B.wake("wake_rose", B.ROSE_HI), "HeartWake", Vector3.ZERO, Vector3(1.0, 1.0, 2.6), M.toward(from - to) + Vector3(0, 0, 0.35), seconds, go.merged({"initial": 0.3, "grow_time": 0.6}, true))
	M.show(art)
	return art



static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:

	var c := M.beat(parent, skill, at)
	var art := c.open(Vector3(at.x, 0.0, at.z), 1.15, "Heart", null)
	if art == null: return
	art.rotation.y = 0.0
	K.put(art, K.SOLID, B.struck_heart(), "HeartBound", Vector3.UP * (at.y + 0.15) + B.front(art, 1.0), Vector3.ONE * 1.25, Vector3.ZERO, 1.05, {"initial": 0.25, "grow_time": 0.13, "fade_in": 0.01, "decay": 0.82, "face_camera": true, "pulse": true, "travel": Vector3.UP * 1.5, "accelerate": true}, B.FLAT)
	K.put(art, K.SOLID, B.pop("rose", B.ROSE), "HeartPop", Vector3.UP * at.y + B.front(art, 0.9), Vector3.ONE * 1.75, Vector3.ZERO, 0.28, {"initial": 0.35, "grow_time": 0.4, "fade_in": 0.01, "decay": 0.6, "face_camera": true}, B.FLAT)
	K.put(art, K.SOLID, B.scatter("hearts", ["heart", "note"], [[B.ROSE, B.ROSE_HI], [B.GOLD, B.GOLD_HI]], B.INK, 10, 5.5, 3.6), "HeartBits", Vector3.UP * at.y + B.front(art, 0.6), Vector3.ONE, Vector3.ZERO, 0.9, {"initial": 1.0, "fade_in": 0.01, "cull": 5.0, "decay": 0.8, "face_camera": true}, B.FLAT.merged({"burst": 1.0, "gravity": 10.0, "drag": 1.2, "life": 0.9}))
	K.put(art, K.VEIL, B.rosette("rose", B.ROSE, B.ROSE_HI, B.GOLD_HI), "HeartPrint", Vector3.UP * 0.05, Vector3.ONE * 1.7, Vector3.ZERO, 1.0, {"initial": 0.3, "grow_time": 0.2, "fade_in": 0.02, "spin": 1.5, "decay": 0.65, "priority": -1})
	K.put(art, K.VEIL, B.waves("rose_ring", B.ROSE, B.ROSE_HI, B.INK, 2, true), "HeartRing", Vector3.UP * at.y + B.front(art, 0.6), Vector3.ONE * 2.2, Vector3.ZERO, 0.45, {"initial": 0.3, "grow_time": 0.8, "fade_in": 0.01, "decay": 0.45, "face_camera": true})
	M.show(art)
