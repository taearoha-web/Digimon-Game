extends RefCounted
## Priest Lv.50 "Summon Muspell": heaven's gate. Wind-up: a seal of lapis is written where the
## guardian will stand. Release: a gothic gate of gold rises behind the spot, its white doors
## thrown open on another sky, stars and light pour out round the spirit; the gate sinks away.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const M := preload("res://combat/skill_art/_mystic.gd")


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	var r := T.gather(c, aim, duration, 1.3)
	var spot := T.ground(origin) + M.formation(skill, 0, 1)
	var g := c.root(spot, duration + 0.2, "Spot", spot, duration)
	T.printed(g, T.seal(), 2.0, 0.0, duration + 0.18, 1.5, {"scale_curve": [0.0, 0.1, duration, 1.0], "fout": 0.1}, Vector3.ZERO, T.upright(g))
	return r != null or true


static func play(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.7)
	var spot := T.ground(origin) + M.formation(skill, 0, 1)
	var r := c.root(spot, 1.6, "Gate", spot)
	if not r:
		return true
	var cam := r.toward_camera()
	T.show(r, T.gate(), -cam * 1.3 - Vector3.UP * 0.1, 0.95, Vector3.ZERO, 0.0, 1.45, {"yaw_cam": true, "scale_curve": [0.0, 0.2, 0.16, 1.06, 0.26, 1.0, 1.15, 1.0, 1.45, 0.1], "fout": 0.15})
	T.printed(r, T.seal(), 2.5, 0.0, 1.5, 0.5, {}, Vector3.ZERO, T.upright(r))
	T.pool(r, 3.0, T.LAPIS.lo, T.ICE.lo, 0.0, 1.4, 0.55)
	T.shock(r, Vector3.ZERO, 3.4, T.GOLD, 0.05, 0.55)
	T.flash(r, Vector3.UP * 1.8 - cam * 1.0, 3.4, T.ICE, 0.0, 0.4, 0.5)
	var fx := T.bits(c, r)
	fx.burst("star", Vector3.UP * 1.6 - cam, 14, T.GOLD, 0.05, 7.0, 0.8, 0.34, cam + Vector3.UP, 0.9, 3.0)
	fx.float_up("spark", Vector3.ZERO, 2.0, 10, T.ICE, 0.2, 1.0, 0.32, 1.6, 0.3, 1.0)
	fx.flush()
	return true
