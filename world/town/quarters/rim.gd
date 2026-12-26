extends RefCounted
## The rim: ท่าเรือเหาะ, ทุ่งลาเวนเดอร์, สวนผลไม้ทองคำ, ทุ่งดอกไม้สายรุ้ง, and what stands between the quarters.


static func build(t: TownBuild) -> void:
	t.piece("Mast", TownPlan.HARBOUR, 0.0, func(k: TownKit) -> void: k.lamp(Vector3.ZERO, 8.0), {"view": TownBuild.SKYLINE})
