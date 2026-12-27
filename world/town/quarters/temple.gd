extends RefCounted
## วิหารดวงดาว: the star temple under its golden ring, the stair of crystal behind it, the moon garden.
## The way comes in from the south between two pools that hold the night sky, through the
## moon gate, over the great compass of the court.

const Arcane := preload("res://world/town/quarters/arcane_shapes.gd")
const Halls := preload("res://world/town/quarters/academy_halls.gd")
const Temple := preload("res://world/town/quarters/temple_halls.gd")
const Yard := preload("res://world/town/quarters/temple_yard.gd")
const T := TownPlan.TEMPLE
const C := TownPlan.TEMPLE_COURT
## The star-ring over the dome, and the orrery opposite the scholar.
const RING := Vector3(0, 23.6, -111.5)
const ORRERY := C + Vector3(8.3, 0, -8.6)
const GATE_Z := -70.6
## The pools' middles are this far either side of the way.
const POOL := Vector3(6.9, 0, -58.8)


static func build(t: TownBuild) -> void:
	_temple(t)
	await t.pace()
	_court(t)
	await t.pace()
	_way(t)
	await t.pace()
	_gardens(t)


## What moves: the star-ring over the dome, the orrery's planets.
static func life(t: TownBuild) -> void:
	var ring := t.piece("TempleRing", RING, 0.0, func(k: TownKit) -> void: Temple.star_ring(k, 4.6), {"view": TownBuild.SKYLINE, "shadow": false})
	ring.create_tween().set_loops().tween_property(ring, "rotation:y", TAU, 48.0).from(0.0)
	var planets := t.piece("TemplePlanets", ORRERY + Vector3(0, 2.6, 0), 0.0, func(k: TownKit) -> void: Yard.planets(k), {"view": TownBuild.NEAR, "shadow": false})
	planets.create_tween().set_loops().tween_property(planets, "rotation:y", -TAU, 40.0).from(0.0)


## The temple, its wings, and the stair of crystal behind it.
static func _temple(t: TownBuild) -> void:
	t.piece("TempleHouse", T, 0.0, func(k: TownKit) -> void: Temple.house(k), {"view": TownBuild.SKYLINE})
	t.piece("TempleWings", T, 0.0, func(k: TownKit) -> void: Temple.wings(k), {"view": TownBuild.FAR + 15.0})
	t.piece("TempleStair", T, 0.0, func(k: TownKit) -> void: Temple.sky_stair(k), {"view": TownBuild.SKYLINE, "shadow": false})
	t.solid(T + Vector3(0, 0, -2.0), Vector3(24.0, 8.0, 19.0))
	t.solid(T + Vector3(0, 0, 9.5), Vector3(15.6, 1.4, 4.0))
	for s: float in [-1.0, 1.0]:
		t.solid(T + Vector3(s * 8.7, 0, 9.4), Vector3(2.0, 3.0, 4.4))
		t.solid(T + Vector3(s * 14.5, 0, 0.9), Vector3(9.0, 5.0, 5.4))
		t.solid_round(T + Vector3(s * 20.9, 0, 2.2), 2.9)
	t.solid_round(T + Temple.stair_at(0.0), 1.4)


## The moon gate, the compass, the scholar's telescope and chart, the orrery.
static func _court(t: TownBuild) -> void:
	var near := {"view": TownBuild.NEAR + 20.0}
	t.piece("TempleGate", Vector3(0, 0, GATE_Z), 0.0, func(k: TownKit) -> void: Yard.moon_gate(k), {"view": TownBuild.FAR, "open": true})
	# Out of the way when the camera passes under it.
	t.sign("วิหารดวงดาว", Vector3(0, 4.98, GATE_Z + 0.31), 0.0, 1.3).visibility_range_begin = 5.5
	for s: float in [-1.0, 1.0]:
		t.solid(Vector3(s * 4.2, 0, GATE_Z), Vector3(1.9, 4.0, 1.9))
	t.piece("TempleCompass", C + Vector3(0, 0, 1.0), 0.0, func(k: TownKit) -> void: Yard.compass(k), {"view": TownBuild.NEAR + 10.0, "shadow": false})
	var glass := C + Vector3(-9.1, 0, -8.9)
	var table := C + Vector3(-5.2, 0, -8.1)
	t.piece("TempleTelescope", glass, 0.0, func(k: TownKit) -> void:
		Yard.telescope(k)
		k.on(table - glass, 0.0, func() -> void: Yard.chart_table(k)), near)
	t.solid_round(glass, 1.75)
	t.solid_round(table, 1.15, 1.2)
	t.piece("TempleOrrery", ORRERY, 0.0, func(k: TownKit) -> void: Yard.orrery_stand(k), near)
	t.solid_round(ORRERY, 1.9)


## The street: the pools, the pylons, the moon houses.
static func _way(t: TownBuild) -> void:
	t.piece("TemplePools", Vector3(0, 0, POOL.z), 0.0, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			k.on(Vector3(s * POOL.x, 0, 0), 0.0, func() -> void: Yard.star_pool(k, 4.4, 19.0, 0 if s < 0.0 else 3)), {"view": TownBuild.NEAR + 20.0, "shadow": false})
	for s: float in [-1.0, 1.0]:
		t.solid(Vector3(s * POOL.x, 0, POOL.z), Vector3(4.4, 1.0, 19.0))
	t.piece("TemplePylons", Vector3(0, 0, -45.2), 0.0, func(k: TownKit) -> void:
		for s: float in [-1.0, 1.0]:
			Yard.pylon(k, Vector3(s * 5.6, 0, 0), s > 0.0)
			k.on(Vector3(s * 5.6, 0, 2.7), 0.0, func() -> void:
				k.of(TownKit.PAINT, func() -> void: k.lathe(Vector3.ZERO, [[1.35, 0.0], [1.35, 0.34], [1.16, 0.38], [1.1, 0.26]], Color("ded7ee"), 18, Temple.MARBLE))
				k.of(TownKit.GOLD, func() -> void: Arcane.ring(k, Vector3(0, 0.34, 0), Arcane.FLOOR, 1.35, 0.045, Temple.GOLD, 20, 4))
				k.foliage(Vector3(0, 0.26, 0), Vector3(2.2, 0.5, 2.2), Color("a4e082"), Color("5fae6c"), 5.0, 0.0, 10, 4)), {"view": TownBuild.NEAR + 20.0})
	for s: float in [-1.0, 1.0]:
		t.solid(Vector3(s * 5.6, 0, -45.2), Vector3(1.2, 5.0, 1.2))
		t.solid_round(Vector3(s * 5.6, 0, -42.5), 1.35, 1.0)
	var o := {"view": TownBuild.FAR}
	var west := Vector3(-16.0, 0, -47.0)
	t.piece("TempleObservatory", west, PI * 0.5, func(k: TownKit) -> void:
		Temple.moon_house(k, 1.0, true, Temple.ROOF, Color("c8a8ff"))
		Halls.stepping(k, 0.0, 4.0, 11.6), o)
	var east := Vector3(16.0, 0, -47.0)
	t.piece("TempleCandles", east, -PI * 0.5, func(k: TownKit) -> void:
		Temple.moon_house(k, -1.0, false, Temple.PLUM, Color("ffb0d8"))
		Halls.stepping(k, 0.0, 4.0, 11.6)
		for i in 5:
			Yard.candle(k, Vector3(-1.7 - 0.45 * (i % 3), 0.02, 3.6 + 0.4 * (i / 3))), o)
	for h: Array in [[west, 1.0], [east, -1.0]]:
		var at: Vector3 = h[0]
		t.solid_round(at, 3.2)
		t.solid(at + Vector3(-0.5 * float(h[1]), 0, -4.3), Vector3(5.0, 4.0, 4.6))


## Lamps, cypresses, moon cherries and flower beds.
static func _gardens(t: TownBuild) -> void:
	var spots: Array[Transform3D] = []
	var arcs := [[0.42, 0.78], [0.94, 1.22], [PI - 1.22, PI - 0.94], [PI - 0.78, PI - 0.42]]
	t.piece("TempleBeds", C, 0.0, func(k: TownKit) -> void:
		for a: Array in arcs:
			Arcane.bed_arc(k, 12.3, 13.7, a[0], a[1], Temple.MARBLE)
		for s: float in [-1.0, 1.0]:
			k.on(Vector3(s * 13.6, 0, -11.4), 0.0, func() -> void: Arcane.bed(k, Vector3.ZERO, 8.0, 1.5, Temple.MARBLE)), {"view": TownBuild.NEAR + 20.0})
	for a: Array in arcs:
		var middle: float = (a[0] + a[1]) * 0.5
		var width: float = (a[1] - a[0]) * 13.0
		t.solid(C + Vector3(cos(middle), 0, sin(middle)) * 13.0, Vector3(1.4, 1.0, width), -middle)
		var n := int(width / 0.62)
		for i in n:
			var b := lerpf(a[0], a[1], (i + 0.5) / n)
			spots.append(TownBuild.put(C.x + cos(b) * (12.75 + 0.5 * (i % 2)), C.z + sin(b) * (12.75 + 0.5 * (i % 2)), 1.0 + 0.2 * sin(i * 2.0), i * 1.7, 0.42))
	for s: float in [-1.0, 1.0]:
		t.solid(C + Vector3(s * 13.6, 0, -11.4), Vector3(8.0, 1.0, 1.5))
		for i in 13:
			spots.append(TownBuild.put(s * 13.6 + (i - 6.0) * 0.6, C.z - 11.65 + 0.5 * (i % 2), 1.0 + 0.2 * sin(i * 2.0), i * 1.7, 0.42))
	for s: float in [-1.0, 1.0]:
		for i in 7:
			var a := i * TAU / 6.0
			var r := 0.72 if i < 6 else 0.0
			spots.append(TownBuild.put(s * 5.6 + cos(a) * r, -42.5 + sin(a) * r, 1.15, i * 1.7, 0.40))
	t.scatter("TempleFlowers", func(k: TownKit) -> void:
		Arcane.tuft(k, [Color("ffffff"), Color("a8c8ff"), Color("ffd8f0")], Color("a8b0ff")), spots)

	var lamps: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		for z: float in [-50.0, -56.0, -62.0, -68.0]:
			lamps.append(TownBuild.put(s * 4.05, z, 1.0, PI if s > 0.0 else 0.0))
		lamps.append(TownBuild.put(s * 10.4, C.z + 8.0, 1.0, PI if s > 0.0 else 0.0))
		lamps.append(TownBuild.put(s * 11.6, C.z - 8.6, 1.0, PI if s > 0.0 else 0.0))
	t.scatter("TempleLamps", func(k: TownKit) -> void: Arcane.moon_lamp(k, Vector3.ZERO, 3.4), lamps, {"view": TownBuild.NEAR + 15.0})
	for p in lamps:
		t.solid_round(p.origin, 0.3)

	var tall: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		for i in 4:
			tall.append(TownBuild.put(s * (10.9 + 0.3 * (i % 2)), -52.6 - i * 5.2, 1.0 + 0.12 * ((i * 2) % 3), i * 1.3 + s))
		for p: Array in [[16.6, -75.0, 1.15], [20.4, -79.0, 0.95], [16.5, -93.6, 0.9], [24.6, -101.5, 1.25], [22.6, -95.0, 1.05]]:
			tall.append(TownBuild.put(s * float(p[0]), p[1], p[2], float(p[1])))
	for p in tall:
		t.solid_round(p.origin, 0.6)
	t.scatter("TempleCypress", func(k: TownKit) -> void: Arcane.cypress(k, Vector3.ZERO, 6.4, 1.05, Color("4fae9c"), Color("b4f0c8")), tall, {"view": TownBuild.FAR - 24.0, "shadow": true})

	var trees: Array[Transform3D] = []
	for p: Array in [[-15.4, -57.6, 1.0], [-16.8, -66.0, 0.9], [-21.8, -71.4, 1.05], [15.2, -58.0, 0.92], [17.4, -65.4, 1.05], [21.6, -72.0, 0.95]]:
		trees.append(TownBuild.put(p[0], p[1], p[2], float(p[0]) * 1.7))
		t.solid_round(Vector3(p[0], 0, p[1]), 0.5)
	t.scatter("TempleTrees", func(k: TownKit) -> void: Arcane.blossom_tree(k, 6.4, Color("ffc4e4"), Color("fff0fa"), Color("a890b4")), trees, {"view": TownBuild.FAR - 24.0, "shadow": true})
