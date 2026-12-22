extends RefCounted
## Defender Lv.100 "World Bastion" (9 m, stun, taunt): the last fortress. Wind-up: the plan of a
## fortress is drawn over the ground and a colossal shield gathers in the sky. Release: the
## shield is planted behind the defender between two towers, a whole fortress, walls, towers and
## roofs, rises round them and rolls out to the rim, the ground splits to gold.
const T := preload("res://combat/skill_art/_defender_kit.gd")
const K := T.K
const A := T.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 4.5, "gold", T.GOLD, T.LAPIS)
	var r := c.root(T.ground(origin), duration + 0.05, "Sky", T.ground(origin), duration)
	if r:
		T.face(r, _great(), Vector3.UP * 5.6 - r.toward_camera() * 2.2, 1.9, 0.0, duration + 0.02, {"travel": Vector3.UP * 0.8, "tw": Vector2(0, duration), "scale_curve": [0.0, 0.1, duration * 0.8, 1.0], "fout": 0.01}, {}, 0.0, 0.0)
	return true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var r := c.root(T.ground(origin), 1.6, "Fortress", T.ground(origin))
	if not r:
		return true
	var cam := r.toward_camera()
	var side := cam.cross(Vector3.UP)
	var reach := float(skill.get("radius", 9.0))
	var out := reach / 2.6
	T.trail(r, Vector3.UP * 9.0 - cam * 2.3, Vector3.UP * 1.0 - cam * 2.3, 3.0, T.LAPIS.lo, T.GOLD.hi, 0.0, 0.05, 0.24)
	T.face(r, _great(), Vector3.UP * 4.6 - cam * 2.2, 1.9, 0.0, 1.45, {"travel": Vector3.UP * -2.45, "tw": Vector2(0, 0.05), "ease": 1, "scale_curve": [0.0, 1.0, 0.06, 1.1, 0.14, 1.0, 1.15, 1.0, 1.45, 0.1], "fout": 0.05}, {}, 0.0, 0.0)
	for s: float in [-1.0, 1.0]:
		T.show(r, T.bastion(), side * s * 2.5 - cam * 1.9 + Vector3.UP * -3.4, 2.3, Vector3.ZERO, 0.03, 1.4, {"yaw_cam": true, "travel": Vector3.UP * 3.4, "tw": Vector2(0, 0.16), "ease": 1, "scale_curve": [0.0, 1.0, 1.1, 1.0, 1.4, 0.05], "fout": 0.04}, T.BODY)
	T.show(r, T.fortress(0.34), Vector3.ZERO, 2.6, Vector3(0, 0.26, 0), 0.0, 1.25, {"to": Vector3(out, 0.95, out), "scale_curve": [0.0, 0.4, 0.08, 1.0], "travel": Vector3(0, -2.4, 0), "tw": Vector2(0.85, 1.25), "ease": 1, "fout": 0.02}, T.BODY)
	T.printed(r, T.cracks("gold", T.GOLD), reach, 0.0, 1.2, 0.0, {"fout": 0.4, "priority": -2})
	T.printed(r, T.plan("gold", T.GOLD, T.LAPIS), 4.6, 0.0, 1.35, 0.3, {}, Vector3.UP * 0.2, T.upright(r))
	T.shock(r, Vector3.ZERO, reach, T.GOLD, 0.0, 0.6, 1.0)
	T.shock(r, Vector3.UP * 0.01, reach, T.LAPIS, 0.16, 0.6, 0.6)
	T.shock(r, Vector3.UP * 0.02, reach * 0.7, T.IVORY, 0.32, 0.5, 0.5)
	T.flash(r, Vector3.UP * 2.0, 4.5, T.GOLD, 0.0, 0.3)
	var fx := T.bits(c, r)
	fx.wave("rock", Vector3.ZERO, reach * 0.7, 16, T.ROCK, 0.02, 0.65, 0.5, 0.9)
	fx.wave("star", Vector3.UP * 0.3, reach * 0.9, 18, T.GOLD, 0.06, 0.75, 0.6, 0.4)
	fx.flush()
	T.light(r, Vector3.UP * 3.0, Color("ffe08a"), 3.0, 12.0, 0.0, 0.5)
	return true


## The colossal shield: gold towers and the lion on crimson and lapis, a crown on its brow.
static func _great() -> Mesh:
	return T.keep("df_great", func():
		var b := T._new()
		T._shield(b, Transform3D.IDENTITY, T.LAPIS, T.GOLD, "lion")
		b.xf = T.at(0, 0.92, 0, 0.8, 0.1)
		T.sticker(b, T.crown2(0.62, 0.55), T.GOLD, 0.05, 0.05, 0.014, true)
		return b.commit())


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	T.struck(c, at, 1.15, "gold", T.GOLD, T.IVORY, "star")
	var r := c.root(at, 0.62, "Anger", at + Vector3.BACK)
	if r:
		T.face(r, T.anger(), Vector3(0.45, 1.55, 0), 0.85, 0.05, 0.55, {"scale_curve": [0.0, 0.2, 0.1, 1.3, 0.2, 0.9, 0.32, 1.1, 0.42, 1.0, 0.55, 0.0]})
