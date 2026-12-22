extends RefCounted
## Mage Lv.60 "Dead Ray": the ray no one survives. A shaft of violet death as thick as a man leaps from the
## circle to the foe and holds; the ghost's skull laughs out of the burst.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.VOID, 5, 1.8, true)
		P.card(r, G.skull(G.VOID), r.stage(0.0, -0.9, 3.0), 0.6, 0.0, duration + 0.02, {"face": 2}, {"grow": duration, "from": 0.2, "fout": 0.02})
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 0.7)
	var r := G.root(c, origin, center, 0.6, "Release")
	if not r:
		return true
	G.release(c, r, G.VOID, 1.4)
	return true


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var c := A.cast(parent, skill, from, seconds + 0.6, null, false)
	P.thrown_from = from
	var r := c.root(from, seconds + 0.42, "Flight", from - (to - from))
	if not r:
		return null
	var path := r.to_local(to)
	# The ray grows out of the staff and is there, whole, when the hit lands.
	var body := P.card(r, G.ray(G.VOID), Vector3.ZERO, Vector3(0.95 * size, path.length(), 0.95 * size), 0.0, seconds + 0.4, {"sweep": seconds}, {"scale_curve": [0.0, 1.0, seconds, 1.0, seconds + 0.06, 1.12, seconds + 0.4, 0.9], "fout": 0.16, "priority": 2}, A.along(path))
	return A.essential(r, body)


static func contact(parent: Node3D, skill: Dictionary, at: Vector3, _crit: bool) -> void:
	var c := A.cast(parent, skill, at, 0.0, null, false)
	var r := c.root(at, 1.0, "Hit", at + Vector3.BACK)
	if not r:
		return
	# The ray holds a moment between the staff and the foe.
	var staff := r.to_local(P.thrown_from)
	if staff.length() < 16.0:
		P.card(r, G.ray(G.VOID), staff, Vector3(0.95, staff.length(), 0.95), 0.0, 0.34, {}, {"scale_curve": [0.0, 1.0, 0.05, 1.0], "fout": 0.16, "priority": 2}, A.along(-staff))
	P.hit(r, Vector3.ZERO, 1.5, G.VOID, 0.0, c.n(3, 8, 12))
	P.card(r, G.skull(G.VOID), Vector3(0, 2.3, 0), 1.0, 0.08, 0.7, {"face": 2, "near": 0.5}, {"scale_curve": [0.0, 0.4, 0.1, 1.2, 0.2, 1.0, 0.3, 1.1, 0.42, 1.0], "travel": Vector3(0, 0.5, 0), "fout": 0.25, "priority": 2})
	P.shock(r, Vector3(0, -1.0, 0), 2.3, G.VOID, 0.0, 0.5, 0.08, 14, 0.24, 0.3)
	P.fires(r, P.circle(c.n(3, 5, 6), 0.8, -1.0), A.delays(6, 0.08), 1.25, G.VOID, 0.02, 0.65)
