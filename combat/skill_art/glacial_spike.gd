extends RefCounted
## Priest Lv.60 "Glacial Spike" (6 m round the aim, slows): winter falls as one lance. Wind-up:
## a snowflake as wide as the area is drawn on the grass and a lance of ice grows over its
## middle. Release: the lance drives home, spires of ice burst out ring after ring to the
## rim, shards fly; the spires crumble.
const T := preload("res://combat/skill_art/_priest_kit.gd")
const K := T.K
const A := T.A


const FALL := 0.16


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := T.cast(parent, skill, origin, duration + 0.2, visual)
	T.gather(c, aim, duration, 1.5, "ice", T.ICE, T.GOLD)
	var rad := float(skill.get("radius", 6.0))
	var spot := T.ground(aim)
	var r := c.root(spot, duration + 0.04, "Frost", spot, duration)
	if not r:
		return true
	T.pool(r, rad, T.ICE.lo, T.ICE.hi, 0.0, duration + 0.04, 0.5)
	T.printed(r, T.snowflake(), rad, 0.0, duration + 0.04, 0.35, {"scale_curve": [0.0, 0.05, duration * 0.75, 1.0], "fout": 0.02})
	var top := Vector3(0, 4.3, 0) - r.toward_camera() * 0.4
	var fall := minf(FALL, duration * 0.4)
	T.show(r, T.ice_lance(), top, 1.35, Vector3.ZERO, 0.0, duration + 0.03, {"spin": Vector3(0, 5.0, 0), "travel": -top, "tw": Vector2(duration - fall, duration), "ease": 1, "scale_curve": [0.0, 0.1, duration * 0.6, 1.0], "fout": 0.01})
	var fx := T.bits(c, r)
	fx.gather_in("spark", top + Vector3.UP * 1.5, 2.2, 12, T.ICE, duration * 0.1, duration * 0.7, 0.36)
	fx.flush()
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := T.cast(parent, skill, origin, 1.3)
	var rad := float(skill.get("radius", 6.0))
	var r := c.root(T.ground(center), 1.2, "Spikes", T.ground(origin))
	if not r:
		return true
	T.pool(r, rad, T.ICE.lo, T.ICE.hi, 0.0, 1.1, 0.75)
	T.printed(r, T.snowflake(), rad, 0.0, 1.15, 0.12, {"scale_curve": [0.0, 1.0, 1.0, 1.0]})
	T.show(r, T.ice_cluster(1), Vector3.ZERO, 3.0, Vector3(0, 0.4, 0), 0.0, 1.0, {"pop": 0.07}, {"shadow": Color("1f4fa8")})
	var spots := []
	var late := []
	for ring in [[6, 0.46, 2.2], [9, 0.84, 1.75]]:
		var n := int(ring[0]) if c.hero else int(ring[0]) / 2
		for k in n:
			var a := TAU * (float(k) + 0.35 * K.rand(float(k) + float(ring[1]))) / float(n)
			var out := Vector3(sin(a), 0, cos(a))
			spots.append(Transform3D((Basis(out.cross(Vector3.UP).normalized(), -0.32) * Basis(Vector3.UP, a)).scaled(Vector3.ONE * float(ring[2]) * (0.8 + 0.4 * K.rand(float(k) * 2.7))), out * rad * float(ring[1])))
			late.append(0.05 + 0.09 * float(ring[1]))
	var fx := T.bits(c, r)
	fx.copies(T.ice_cluster(0), spots, late, 1.0, {"motion": 2, "hold": 0.62, "shadow": Color("1f4fa8")}, "ice")
	fx.burst("shard", Vector3.UP * 1.0, 16, T.ICE, 0.0, 10.0, 0.75, 0.5, Vector3.UP, 1.1, 12.0)
	fx.wave("shard", Vector3.ZERO, rad * 0.9, 16, T.ICE, 0.04, 0.6, 0.42, 0.45)
	fx.flush()
	T.shock(r, Vector3.ZERO, rad * 1.02, T.ICE, 0.0, 0.5, 1.0)
	T.flash(r, Vector3.UP * 1.2, 3.4, T.ICE, 0.0, 0.3)
	T.light(r, Vector3.UP * 2.0, Color("9fdcff"), 2.2, 8.0, 0.0, 0.45)
	return true


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := T.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 0.6, "Hit", at + Vector3.BACK)
	T.hit(c, r, Vector3.ZERO, 0.85, "ice", T.ICE, T.PEARL, 0.0, "shard", 6)
