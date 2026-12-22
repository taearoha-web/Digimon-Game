extends RefCounted
## Mage Lv.100 "Armageddon": the summons of the end. A nine-pointed seal of hellfire burns round the mage, flames
## stand on it and a skull of fire rises over him. ArmageddonSequence owns the giant meteor and its ten
## fragments, painted by _mage_finale.gd.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const F := preload("res://combat/skill_art/_mage_finale.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.FIRE, 9, 2.5, false)
		P.fires(r, P.halo(r, c.n(4, 7, 10), 1.9), A.delays(10, duration * 0.4), 1.25, G.FIRE, duration * 0.15, duration * 0.85)
		P.card(r, G.skull(G.FIRE), r.stage(0.0, -0.9, 3.1), 1.15, 0.0, duration + 0.02, {"face": 2}, {"grow": duration * 0.7, "from": 0.15, "fout": 0.02})
		P.card(r, G.ray(G.FIRE), G.hand(c, r), Vector3(0.7, 9.0, 0.7), duration * 0.7, duration * 0.3 + 0.02, {"sweep": duration * 0.2}, {"fout": 0.05, "priority": 1})
	return true


## The meteor (ArmageddonSequence) draws everything after the wind-up.
static func play(_parent: Node3D, _skill: Dictionary, _center: Vector3, _origin: Vector3, _impact_delay: float) -> bool:
	return true


## Its area's mark on the ground during the cast (SkillInk.telegraph).
static func ground(_skill: Dictionary) -> Mesh:
	return P.zone(G.FIRE, 40)


## The beats its sequence draws, for the rehearsal on a zone load (SkillSignature.rehearse).
static func rehearse(stage: Node3D, at: Vector3) -> void:
	F.doom_sky(stage, at, 11.0, 1.25, 7.0)
	MeteorArt.descent(stage, at, 11.0)
	F.doom_strike(stage, at, 11.0, true)
	F.doom_strike(stage, at, 5.0, false, true)
	F.doom_fragment(stage, at, 5.0, 0.5)
