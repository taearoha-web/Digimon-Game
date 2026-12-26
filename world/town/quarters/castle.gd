extends RefCounted
## ลานประลองและปราสาทกิลด์: the arena ring and the guild castle with its door.


static func build(t: TownBuild) -> void:
	_stand_in(t, TownPlan.GUILD_HALL, PI * 1.25, 15.0, "wine")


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
