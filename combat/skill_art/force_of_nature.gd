extends RefCounted
## Archer Lv.80 "Force of Nature": the wild stands up. Flowering vines climb out of the ground in a ring round
## the archer, and a thicket opens where each spirit of the wood takes its place.
const N := preload("res://combat/skill_art/_archer_kit.gd")
const P := N.P
const A := N.A


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, duration: float, aim: Vector3, visual: HeroVisual) -> bool:
	var c := A.cast(parent, skill, origin, duration + 0.2, visual)
	var r := N.root(c, origin, aim, duration + 0.1, "Windup", duration)
	if r:
		P.card(r, P.ring(N.LEAF, 0.05, 8, 0.34, 0.3, true, 0.4), Vector3.UP * 0.05, 2.1, 0.0, duration + 0.02, {}, {"grow": duration, "from": 0.2, "fout": 0.02, "spin": Vector3(0, 1.0, 0)})
		P.gather(r, Vector3(0, 1.2, 0), 2.4, N.LEAF, 0.0, duration, c.n(4, 8, 12), 0.26)
	return true


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _impact_delay: float) -> bool:
	var c := A.cast(parent, skill, origin, 1.6)
	var r := N.root(c, origin, center, 1.5, "Wild")
	if not r:
		return true
	P.card(r, P.ring(N.LEAF, 0.05, 8, 0.34, 0.3, true, 0.45), Vector3.UP * 0.05, 2.1, 0.0, 1.3, {}, {"spin": Vector3(0, 0.6, 0), "fout": 0.35})
	N.vines(r, P.halo(r, c.n(4, 7, 9), 1.75), Vector3.ZERO, 2.2, 0.0, 1.3, false, true, 0.12)
	N.plumage(r, Vector3.UP * 1.2, 2.0, N.LEAF, 0.05, c.n(0, 6, 9), true, 1.1)
	N.plumage(r, Vector3.UP * 1.4, 1.7, N.BLOOM, 0.1, c.n(0, 5, 8), true, 1.1)
	P.gates(c, 1.2, func(g: P.K, k: int) -> void:
		P.card(g, P.ring(N.LEAF, 0.06, 10, 0.24, 0.3, true, 0.5), Vector3.UP * 0.06, 1.7, 0.0, 1.0, {}, {"grow": 0.12, "from": 0.3, "fout": 0.3})
		N.vines(g, P.circle(c.n(3, 5, 6), 1.35, 0.0, float(k)), Vector3.ZERO, 1.3, 0.0, 1.05, false, k % 2 == 0))
	return true
