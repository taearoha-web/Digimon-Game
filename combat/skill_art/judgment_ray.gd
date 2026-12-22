extends RefCounted
## Mage Lv.90 "Judgment Ray": the caster's side of the judgement. A golden eight-pointed seal opens under the mage
## and a shaft of light runs up from his staff. JudgmentRaySequence owns the lock, the ray and the hit; as it
## lands it draws the painted column of _mage_kit.gd (judgment_strike).
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.HOLY, 8, 2.2, true)
		P.card(r, G.ray(G.HOLY), G.hand(c, r), Vector3(0.5, 9.0, 0.5), duration * 0.7, duration * 0.3 + 0.02, {"sweep": duration * 0.2}, {"fout": 0.05, "priority": 1})
		P.card(r, P.glint(G.HOLY), G.hand(c, r), 1.2, duration * 0.5, duration * 0.5, {"face": 2, "pop": 0.1, "roll": 1.5, "life": 1.0}, {"priority": 3})
	return true


## The ray (JudgmentRaySequence) draws everything after the wind-up.
static func play(_parent: Node3D, _skill: Dictionary, _center: Vector3, _origin: Vector3, _impact_delay: float) -> bool:
	return true
