extends RefCounted
## สถาบันเวทและยุทธ์: the academy at the end of the west street, its forecourt, the training yard and the library.
## The street comes in from the east through the gate; everything of the school faces it.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const Halls := preload("res://world/town/quarters/academy_halls.gd")
const Yard := preload("res://world/town/quarters/academy_yard.gd")
const A := TownPlan.ACADEMY
const C := TownPlan.ACADEMY_COURT
const EAST := PI * 0.5
const LAMP := Color("bcd0ff")
## Where the main tower stands, and how high its armillary sphere hangs.
const TOWER := Vector3(-96.8, 0, 14.6)
const SPHERE := 28.6
## Between the two statues that flank the way in.
const GUARDS := Vector3(-57.6, 0, 0)
const STONES := C + Vector3(6.9, 0, 7.4)


static func build(t: TownBuild) -> void:
	_school(t)
	await t.pace()
	_court(t)
	await t.pace()
	_houses(t)
	await t.pace()
	_gardens(t)


## What moves: the sphere over the tower turns, the books circle over the rune stones.
static func life(t: TownBuild) -> void:
	var sphere := t.piece("AcademySphere", TOWER + Vector3(0, SPHERE, 0), 0.0, func(k: TownKit) -> void:
		Arcane.armillary(k, Vector3.ZERO, 1.7, Color("8fc4ff")), {"view": TownBuild.SKYLINE, "shadow": false})
	sphere.create_tween().set_loops().tween_property(sphere, "rotation:y", TAU, 36.0).from(0.0)
	var books := t.piece("AcademyBooks", STONES + Vector3(0, 3.0, 0), 0.0, func(k: TownKit) -> void: Yard.flying_books(k), {"view": TownBuild.NEAR, "shadow": false})
	books.create_tween().set_loops().tween_property(books, "rotation:y", TAU, 30.0).from(0.0)


## The school itself, closing the street: everything faces east (its left is south).
static func _school(t: TownBuild) -> void:
	var far := {"view": TownBuild.FAR + 15.0}
	t.piece("AcademyHall", A, EAST, func(k: TownKit) -> void: Halls.hall(k), far)
	t.piece("AcademyWings", A + Vector3(5.2, 0, 0), EAST, func(k: TownKit) -> void:
		k.on(Vector3(-9.0, 0, 0), 0.0, func() -> void: Halls.wing(k, 5.2, 2, Halls.VIOLET))
		k.on(Vector3(9.0, 0, 0), 0.0, func() -> void: Halls.wing(k, 5.2, 2, Halls.VIOLET)), far)
	t.piece("AcademyTower", TOWER, EAST, func(k: TownKit) -> void: Halls.main_tower(k), {"view": TownBuild.SKYLINE})
	t.piece("AcademyTwins", A + Vector3(3.2, 0, -17.0), EAST, func(k: TownKit) -> void: Halls.twin_towers(k), far)
	t.solid(A, Vector3(14.6, 8.0, 13.6))
	t.solid_round(A + Vector3(7.0, 0, 0), 4.4)
	t.solid(A + Vector3(1.8, 0, 0), Vector3(8.2, 6.0, 24.0))
	t.solid_round(TOWER, 4.1, 8.0)
	t.solid_round(A + Vector3(3.2, 0, -13.65), 2.7, 8.0)
	t.solid_round(A + Vector3(2.6, 0, -20.35), 2.2, 6.0)


## The gate, the statues, the circle of magic, the three keepers' places, the two yards.
static func _court(t: TownBuild) -> void:
	var near := {"view": TownBuild.NEAR + 20.0}
	var over := {"view": TownBuild.NEAR + 20.0, "open": true}
	var flat := {"view": TownBuild.NEAR + 10.0, "shadow": false}
	t.piece("AcademyGate", Vector3(-61.5, 0, 0), EAST, func(k: TownKit) -> void: Yard.gate(k), {"view": TownBuild.FAR, "open": true})
	# Out of the way when the camera passes under it.
	t.sign("สถาบันเวทและยุทธ์", Vector3(-61.5 + 0.40, 4.33, 0), EAST, 1.35).visibility_range_begin = 5.5
	for s: float in [-1.0, 1.0]:
		t.solid(Vector3(-61.5, 0, s * 4.35), Vector3(1.8, 5.0, 1.8))
		t.solid(Vector3(-61.5, 0, s * 7.75), Vector3(1.0, 3.0, 1.0))
	t.piece("AcademyStatues", GUARDS, EAST, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			k.on(Vector3(s * 5.3, 0, 0), 0.0, func() -> void:
				Arcane.plinth(k, 1.3, 1.1, Halls.FOOT.lightened(0.35))
				k.on(Vector3(0, 1.3, 0), s * -0.25, func() -> void:
					if s < 0.0:
						Arcane.sword_statue(k)
					else:
						Arcane.mage_statue(k)
				, 1.12)), near)
	for s: float in [-1.0, 1.0]:
		t.solid_round(GUARDS + Vector3(0, 0, s * 5.3), 1.35)
	t.piece("AcademyCircle", C, 0.0, func(k: TownKit) -> void: Yard.circle(k), flat)

	var dojo := C + Vector3(-10.6, 0, -8.3)
	t.piece("AcademyDojo", dojo, EAST, func(k: TownKit) -> void: Yard.dojo(k), near)
	t.piece("AcademyDojoRoof", dojo + Vector3(0, 3.32, 0), EAST, func(k: TownKit) -> void: Yard.dojo_roof(k), over)
	t.solid(dojo, Vector3(3.8, 3.0, 5.2))
	var desk := C + Vector3(-10.4, 0, 8.2)
	t.piece("AcademyLectern", desk, EAST, func(k: TownKit) -> void: Yard.lectern(k), near)
	t.piece("AcademyCanopy", desk + Vector3(0, 3.42, 0), EAST, func(k: TownKit) -> void: Yard.canopy(k), over)
	t.solid_round(desk, 2.6)
	var shrine := C + Vector3(2.6, 0, -13.6)
	t.piece("AcademyShrine", shrine, 0.0, func(k: TownKit) -> void: Yard.star_shrine(k), near)
	t.piece("AcademyShrineDome", shrine + Vector3(0, 3.32, 0), 0.0, func(k: TownKit) -> void:
		Arcane.star_dome(k, Vector3.ZERO, 2.1, 1.6, 26, 18, 5, Color("43419c"), Color("7a84f0")), over)
	t.solid_round(shrine, 2.0)

	var yard := C + Vector3(6.6, 0, -7.6)
	t.piece("AcademyTraining", yard, 0.0, func(k: TownKit) -> void: Yard.training(k), {"view": TownBuild.NEAR, "size": 0.88})
	for i in 3:
		t.solid_round(yard + Vector3(-2.0 + i * 1.9, 0, -0.5 - 0.7 * (i % 2)) * 0.88, 0.45)
	t.solid(yard + Vector3(-0.35, 0, -2.75), Vector3(2.8, 1.4, 0.6))
	t.piece("AcademyStones", STONES, 0.0, func(k: TownKit) -> void: Yard.rune_stones(k), {"view": TownBuild.NEAR})
	t.solid_round(STONES, 0.5)
	for i in 6:
		var a := 0.52 + TAU * i / 6.0
		t.solid_round(STONES + Vector3(sin(a), 0, cos(a)) * 2.35, 0.5)


## The library and the dormitory either side of the court, a cottage by the great tower, and
## two houses on the street.
static func _houses(t: TownBuild) -> void:
	var o := {"view": TownBuild.FAR}
	var library := C + Vector3(10.4, 0, -21.2)
	t.piece("AcademyLibrary", library, 0.0, func(k: TownKit) -> void:
		Halls.house(k, 9.4, 6.4, {"wall_h": 3.3, "roof_h": 4.6, "roof": Halls.VIOLET, "turret": 1.0, "cone": Halls.AZURE, "chimney": -1.0, "dormer": true, "ivy": -1.0})
		Halls.stepping(k, 0.0, 3.9, 8.6)
		Arcane.book_pile(k, Vector3(-1.4, 0, 3.9), 4, 0.62, 0.4, [Color("d8486a"), Color("3f66e6"), Color("e8a83a"), Color("2f9fa6")])
		Arcane.book_pile(k, Vector3(-2.1, 0, 4.2), 2, 0.7, 1.0, [Color("7a4fd0"), Color("63d6c4")])
		k.bench(Vector3(3.4, 0, 5.2), Basis.IDENTITY, 2.0, Color("9a7ad0")), o)
	t.solid(library, Vector3(9.6, 5.0, 6.6))
	var dorm := C + Vector3(10.0, 0, 21.4)
	t.piece("AcademyDorm", dorm, PI, func(k: TownKit) -> void:
		Halls.house(k, 8.6, 6.4, {"wall_h": 3.1, "roof_h": 4.2, "roof": Halls.AZURE, "chimney": 1.0, "dormer": true, "ivy": 1.0, "beam": Color("7a5aa0"), "wall": Color("fff0e4")})
		Halls.stepping(k, 0.0, 3.9, 8.6)
		k.on(Vector3(-6.8, 0, 2.0), 0.35, func() -> void: Yard.washing(k, 3.8))
		k.bench(Vector3(-3.0, 0, 4.9), Basis.IDENTITY, 2.0, Color("9a7ad0"))
		Arcane.open_book(k, Vector3(-3.3, 0.55, 4.9), Basis(Vector3.UP, 0.3), 0.5, Color("d8486a")), o)
	t.solid(dorm, Vector3(8.8, 5.0, 6.6))
	var cottage := C + Vector3(-12.6, 0, 24.6)
	t.piece("AcademyCottage", cottage, PI * 0.72, func(k: TownKit) -> void:
		Halls.house(k, 6.4, 5.4, {"wall_h": 2.8, "roof_h": 3.8, "roof": [Color("e87ab0"), Color("ffc0dc")], "turret": -1.0, "cone": Halls.VIOLET, "chimney": 1.0, "beam": Color("8a5a9a")})
		Halls.stepping(k, 0.0, 3.4, 6.4), o)
	t.solid(cottage, Vector3(6.6, 5.0, 5.6), PI * 0.72)
	var wands := Vector3(-51.0, 0, -12.6)
	t.piece("AcademyWands", wands, 0.0, func(k: TownKit) -> void:
		Halls.house(k, 6.8, 5.6, {"wall_h": 2.8, "roof_h": 4.0, "roof": Halls.AZURE, "turret": -1.0, "cone": Halls.VIOLET, "chimney": 1.0, "ivy": 1.0})
		Halls.stepping(k, 0.0, 3.5, 9.0)
		k.barrel(Vector3(2.2, 0, 3.4), 0.42, 0.9, Color("9a7ad0"))
		for i in 5:
			k.of(TownKit.PAINT, func() -> void: k.post(Vector3(2.2 + 0.12 * (i - 2), 0.5, 3.4), Vector3(2.2 + 0.26 * (i - 2), 1.7 + 0.15 * (i % 2), 3.4 + 0.1 * (i % 3)), 0.03, 0.02, Color("8a5a3c"), 4))
			k.shard(Vector3(2.2 + 0.26 * (i - 2), 1.8 + 0.15 * (i % 2), 3.4 + 0.1 * (i % 3)), 0.07, 0.28, Halls.GLASS[i]), o)
	t.solid(wands, Vector3(7.0, 5.0, 5.8))
	var potions := Vector3(-51.0, 0, 12.6)
	t.piece("AcademyPotions", potions, PI, func(k: TownKit) -> void:
		Halls.house(k, 6.8, 5.6, {"wall_h": 2.8, "roof_h": 3.8, "roof": [Color("3fb0c0"), Color("9cecec")], "turret": 1.0, "cone": Halls.AZURE, "chimney": -1.0, "beam": Color("4f6ab0"), "wall": Color("fff6ea")})
		Halls.stepping(k, 0.0, 3.5, 9.0)
		Yard.cauldron(k, Vector3(-2.6, 0, 4.6)), o)
	t.solid(potions, Vector3(7.0, 5.0, 5.8), PI)


## Beds, flowers, lamps and trees: along the street, and in a broken ring round the court.
static func _gardens(t: TownBuild) -> void:
	var spots: Array[Transform3D] = []
	var arcs := [[-0.92, -0.52], [0.52, 0.88], [1.02, 1.42]]
	t.piece("AcademyBeds", C, 0.0, func(k: TownKit) -> void:
		for a: Array in arcs:
			Arcane.bed_arc(k, 12.9, 14.3, a[0], a[1], Color("f2edff")), {"view": TownBuild.NEAR + 20.0})
	for a: Array in arcs:
		var middle: float = (a[0] + a[1]) * 0.5
		var width: float = (a[1] - a[0]) * 13.6
		t.solid(C + Vector3(cos(middle), 0, sin(middle)) * 13.5, Vector3(1.4, 1.0, width), -middle)
		var n := int(width / 0.62)
		for i in n:
			var b := lerpf(a[0], a[1], (i + 0.5) / n)
			spots.append(TownBuild.put(C.x + cos(b) * (13.35 + 0.5 * (i % 2)), C.z + sin(b) * (13.35 + 0.5 * (i % 2)), 1.0 + 0.2 * sin(i * 2.0), i * 1.7, 0.42))
	t.piece("AcademyStreetBeds", Vector3(-51.0, 0, 0), 0.0, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			Arcane.bed(k, Vector3(6.2, 0, s * 5.0), 4.6, 1.3, Color("f2edff")), {"view": TownBuild.NEAR + 20.0})
	for s: float in [-1.0, 1.0]:
		for b: Array in [[-44.8, 4.6]]:
			t.solid(Vector3(b[0], 0, s * 5.0), Vector3(b[1], 1.0, 1.3))
			var n := int(float(b[1]) / 0.62)
			for i in n:
				spots.append(TownBuild.put(float(b[0]) + ((i + 0.5) / n - 0.5) * float(b[1]), s * (4.78 + 0.44 * (i % 2)), 1.0 + 0.2 * sin(i * 2.0), i * 1.7, 0.42))
	t.scatter("AcademyFlowers", func(k: TownKit) -> void:
		Arcane.tuft(k, [Color("b184ff"), Color("8fb4ff"), Color("fff6ff")], Color("a48cff")), spots)

	var lamps: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		for x: float in [-41.6, -48.2, -53.8]:
			lamps.append(TownBuild.put(x, s * 5.0, 1.0, s))
		for a: float in [0.95, 2.02]:
			lamps.append(TownBuild.put(C.x + cos(a) * 13.6, s * sin(a) * 13.6, 1.0, a))
		# Where the promenade comes into the court.
		for x: float in [-85.8, -77.6]:
			lamps.append(TownBuild.put(x, s * 21.0, 1.0, x))
	t.scatter("AcademyLamps", func(k: TownKit) -> void: k.lamp(Vector3.ZERO, 3.5, LAMP, Color("9c98ec")), lamps, {"view": TownBuild.NEAR + 15.0})
	for p in lamps:
		t.solid_round(p.origin, 0.3)

	var trees: Array[Transform3D] = []
	for p: Array in [[-43.4, -17.5, 1.0], [-58.6, -11.6, 1.1], [-57.0, -19.5, 0.9], [-76.4, -20.2, 1.05], [-87.6, -15.2, 0.95],
			[-43.6, 17.8, 1.05], [-58.8, 12.0, 0.95], [-57.6, 20.0, 1.1], [-75.8, 18.6, 0.95], [-87.0, 17.2, 1.0]]:
		trees.append(TownBuild.put(p[0], p[1], p[2], float(p[0]) * 1.7))
		t.solid_round(Vector3(p[0], 0, p[1]), 0.5)
	t.scatter("AcademyTrees", func(k: TownKit) -> void: Arcane.blossom_tree(k, 7.0, Color("c0a0f6"), Color("f4e0ff")), trees, {"view": TownBuild.FAR - 24.0, "shadow": true})
