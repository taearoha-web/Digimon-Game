extends RefCounted
## ลานพฤกษาแสง: the Tree of Light on its terrace, the stream round it, the four pavilions and the gardens inside the ring road.


static func build(t: TownBuild) -> void:
	t.piece("Tree", Vector3.ZERO, 0.0, func(k: TownKit) -> void:
		k.of(TownKit.STONE, func() -> void: k.lathe(Vector3.ZERO, [[7.2, 0.0], [7.0, 0.5], [6.4, 0.7], [0.0, 0.7]], TownKit.MARBLE_LOW, 24, TownKit.MARBLE))
		k.tree(Vector3(0, 0.6, 0), 26.0, Color("ff9ac8"), TownKit.MOON_LEAF, 0.0, 6), {"view": TownBuild.SKYLINE})
	t.solid_round(Vector3.ZERO, TownPlan.TERRACE)
	for p: Vector3 in [TownPlan.ELDER_HOUSE, TownPlan.HEAL_SPRING, TownPlan.VAULT, TownPlan.REWARD_HOUSE]:
		_stand_in(t, p, atan2(-p.x, -p.z), 7.0, "teal")


## Stands in until the real building does.
static func _stand_in(t: TownBuild, p: Vector3, yaw: float, w: float, roof: String) -> void:
	t.piece("House", p, yaw, func(k: TownKit) -> void:
		k.block(Vector3(0, 2.0, 0), Vector3(w, 4.0, w * 0.75), TownKit.IVORY)
		k.gable_wall(Vector3(0, 4.0, 0), w, w * 0.6, w * 0.375, TownKit.CREAM)
		k.gable(Vector3(0, 4.0, 0), w, w * 0.75, w * 0.6, TownKit.ROOFS[roof])
		k.door(Vector3(0, 0, w * 0.375), Basis.IDENTITY, 1.4, 2.3)
		for s in [-1.0, 1.0]:
			k.window(Vector3(s * w * 0.3, 1.4, w * 0.375), Basis.IDENTITY, 0.9, 1.4))
	t.solid(p, Vector3(w, 5.0, w * 0.75), yaw)
