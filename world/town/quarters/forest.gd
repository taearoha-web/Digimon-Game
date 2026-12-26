extends RefCounted
## ป่าเรืองแสง: the glowing wood, its crystal spring and tree houses, round the pet pen (PetPen).


static func build(t: TownBuild) -> void:
	t.piece("Spring", TownPlan.SPRING, 0.0, func(k: TownKit) -> void: k.crystal(Vector3.ZERO, 1.2, 5.0, Color("5ae0c8")))
