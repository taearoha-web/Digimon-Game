extends RefCounted
## ถนนตลาดโคมรุ้ง: the six shops, a booth behind every stall spot, strings of lanterns.


static func build(t: TownBuild) -> void:
	for p: Vector3 in [TownPlan.SHOP, TownPlan.FORGE, TownPlan.ALCHEMY]:
		_stand_in(t, p, 0.0, 8.0, "rose")
	for p: Vector3 in [TownPlan.REGISTRY, TownPlan.INN, TownPlan.SWEETS]:
		_stand_in(t, p, PI, 8.0, "amber")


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
