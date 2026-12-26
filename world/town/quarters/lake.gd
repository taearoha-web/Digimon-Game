extends RefCounted
## หมู่บ้านเห็ดริมทะเลสาบ: mushroom cottages round the lake, its pier and boats.


static func build(t: TownBuild) -> void:
	t.piece("Cottage", TownPlan.LAKE + Vector3(-16, 0, 4), PI * 0.5, func(k: TownKit) -> void: k.mushroom(Vector3.ZERO, 5.0, 7.0, Color("ff7a8a")))
