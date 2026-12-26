extends RefCounted
## ลานประตูมิติ: four great gates on a round square, each its own world: tower, raid, dungeon, maze.


static func build(t: TownBuild) -> void:
	for role in TownPlan.PORTAL_GATES:
		var p: Vector3 = TownPlan.PORTAL_GATES[role]
		var to := TownPlan.PORTALS - p
		t.piece("Gate_" + role, p, atan2(to.x, to.z), func(k: TownKit) -> void: k.arch(Vector3.ZERO, Basis.IDENTITY, 5.0, 6.0, 1.0, TownKit.ROCK, TownKit.STONE))
		t.solid(p, Vector3(7.0, 6.0, 2.0), atan2(to.x, to.z))
