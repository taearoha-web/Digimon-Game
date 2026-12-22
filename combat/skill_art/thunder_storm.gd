extends RefCounted
## Mage Lv.50 "Thunder Storm": the wind-up of the storm. A thunder star is written at the mage's feet and a bolt
## climbs from his staff into the sky. ThunderStormSequence owns the storm: its clouds, its beats and its hits;
## every strike of it draws the painted bolt of _mage_kit.gd (storm_strike).
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.STORM, 6, 2.0, true)
		P.card(r, P.bolt(G.STORM, 1, 2), G.hand(c, r), Vector3(6.5, 8.0, 6.5), duration * 0.6, duration * 0.4 + 0.02, {"face": 1, "sweep": duration * 0.15}, {"fout": 0.05, "priority": 2})
		P.card(r, P.bolt(G.STORM, 0, 1), G.hand(c, r) + Vector3(-0.5, -0.6, 0), Vector3(1.8, 1.6, 1.8), duration * 0.2, 0.16, {"face": 1}, {"fout": 0.06, "priority": 2})
		P.card(r, P.bolt(G.STORM, 2, 1), G.hand(c, r) + Vector3(0.5, -0.4, 0), Vector3(1.8, 1.6, 1.8), duration * 0.42, 0.16, {"face": 1}, {"fout": 0.06, "priority": 2})
	return true


## The storm (ThunderStormSequence) draws everything after the wind-up.
static func play(_parent: Node3D, _skill: Dictionary, _center: Vector3, _origin: Vector3, _impact_delay: float) -> bool:
	return true


## Its area's mark on the ground during the cast (SkillInk.telegraph).
static func ground(_skill: Dictionary) -> Mesh:
	return P.zone(G.STORM, 30)


## The beats its sequence draws, for the rehearsal on a zone load (SkillSignature.rehearse).
static func rehearse(stage: Node3D, at: Vector3) -> void:
	G.storm_open(stage, at, 8.0, 2.0)
	for i in 3:
		G.storm_strike(stage, at, i)
