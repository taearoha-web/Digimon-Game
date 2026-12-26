extends RefCounted
## ถนนประตูเมือง: the flower avenue from the plaza to the great gate, homes along it, and the hedge and wall round the town.


static func build(t: TownBuild) -> void:
	t.piece("Gate", TownPlan.GATE, 0.0, func(k: TownKit) -> void: k.arch(Vector3.ZERO, Basis.IDENTITY, 9.0, 9.0, 1.6, TownKit.MARBLE, TownKit.STONE), {"view": TownBuild.SKYLINE, "open": true})
	for s in [-1.0, 1.0]:
		t.solid_round(TownPlan.GATE + Vector3(s * 5.3, 0, 0), 1.0)
