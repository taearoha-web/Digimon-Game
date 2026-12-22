extends RefCounted
## Mage Lv.90 "Judgment Ray": the caster's side of the judgement. A golden eight-pointed seal opens under the mage
## and a star lights on his staff. JudgmentRaySequence owns the lock, the ray and the hit; its
## painted column is JudgmentRayArt's and _mage_finale.gd's.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const F := preload("res://combat/skill_art/_mage_finale.gd")
const P := G.P
const A := G.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := G.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		G.chant(c, r, duration, G.HOLY, 8, 2.2, true)
		P.card(r, P.glint(G.HOLY), G.hand(c, r), 1.2, duration * 0.5, duration * 0.5, {"face": 2, "pop": 0.1, "roll": 1.5, "life": 1.0}, {"priority": 3})
	return true


## The ray (JudgmentRaySequence) draws everything after the wind-up.
static func play(_parent: Node3D, _skill: Dictionary, _center: Vector3, _origin: Vector3, _impact_delay: float) -> bool:
	return true


## The beats its sequence draws, for the rehearsal on a zone load (SkillSignature.rehearse).
static func rehearse(stage: Node3D, at: Vector3) -> void:
	var art := JudgmentRayArt.new()
	stage.add_child(art)
	art.global_position = at
	F.verdict_strike(stage, at)
