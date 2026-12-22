extends RefCounted
## The extra decoration of the village, the castle siege's field and the guild halls
## (MapDecor). What belongs to the Christmas festival alone is in [ChristmasTown].
##
## A set piece here is one surface ([method JapanVillage.one_mesh]) plus one for its soft
## light, so a whole district's dressing costs two draws.


static func build(k: DecorKit) -> void:
	match k.zone_id:
		&"town":
			await _town(k)
		&"guildwar":
			await _siege(k)
		&"hall":
			await _hall(k)


## [method DecorKit.site] with the solid, lit and cloth parts as one surface (`at` the
## zone's origin: everything is drawn in the map's own coordinates).
static func _site(k: DecorKit, label: String, draw: Callable, view := 90.0) -> MeshInstance3D:
	var b := DecorKit.Brush.new()
	draw.call(b)
	if b.is_empty():
		return null
	var mesh := JapanVillage.one_mesh(b)
	var soft := DecorKit.Brush.new()
	soft._veil = b._veil
	soft._run = b._run
	var extra := soft.mesh()
	for i in extra.get_surface_count():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, extra.surface_get_arrays(i))
		mesh.surface_set_material(mesh.get_surface_count() - 1, extra.surface_get_material(i))
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if view > 0.0:
		node.visibility_range_end = view * GameSettings.view_scale()
		node.visibility_range_end_margin = 4.0
	k.root.add_child(node)
	return node


# ---------------------------------------------------------------------------
# The village
# ---------------------------------------------------------------------------

const SNOW := Color("e4eefc")
const WARM := Color("ffb04a")
const FLOWERS: Array[Color] = [Color("f06a94"), Color("fff2f6"), Color("f9b8d0"), Color("a86ad8"), Color("ffd24a")]


## True while the festival's snow lies thick: the lamps, beds and pond wear winter.
static func _winter() -> bool:
	return Christmas.snow_cover() > 0.5


static func _town(k: DecorKit) -> void:
	var winter := _winter()
	_site(k, "TownHeart", func(b): _town_heart(k, b, winter), 95.0)
	await k.pace()
	_site(k, "TownAvenue", func(b): _town_avenue(k, b, winter), 80.0)
	await k.pace()
	_site(k, "TownShrine", func(b): _town_shrine(k, b, winter), 85.0)
	await k.pace()
	_site(k, "TownEast", func(b): _town_east(k, b, winter), 80.0)
	await k.pace()
	_site(k, "TownWest", func(b): _town_west(k, b, winter), 80.0)
	await k.pace()
	_site(k, "TempleHill", func(b): _temple_hill(k, b, winter), 0.0)


## A way lamp at `p`: in winter a snow lantern (a drum of packed snow, an amber glow in its
## open waist, a round snow cap), otherwise a paper floor lamp under a tiled cap. A warm pool
## of light on the street's side of it (`face`).
static func _way_lamp(b: DecorKit.Brush, p: Vector3, face: Vector3, winter: bool) -> void:
	if winter:
		b.cyl(p + Vector3(0, 0.12, 0), 0.4, 0.26, SNOW, Vector3.ZERO, 6)
		b.add(JapanKit.arrays("cyl5"), JapanKit.place(p + Vector3(0, 0.47, 0), Vector3(0.52, 0.5, 0.52), Vector3.ZERO), Color("ffc04a"), true)
		for i in 3:
			var a := TAU * (float(i) + 0.25) / 3.0
			b.box(p + Vector3(cos(a) * 0.29, 0.46, sin(a) * 0.29), Vector3(0.09, 0.48, 0.09), SNOW, Vector3(0, -rad_to_deg(a), 0))
		b.add(JapanVillage.low_ball(true), JapanKit.place(p + Vector3(0, 0.78, 0), Vector3(0.94, 0.44, 0.94), Vector3.ZERO), SNOW, false, Callable(), 0)
		b.shape("rock", p + Vector3(0, 1.02, 0), Vector3.ONE * 0.16, Color("e0283c"), Vector3.ZERO, false, 0)
	else:
		b.box(p + Vector3(0, 0.07, 0), Vector3(0.44, 0.14, 0.44), Color("5a5650"))
		b.box(p + Vector3(0, 0.39, 0), Vector3(0.27, 0.5, 0.27), Color("ffdf9a"), Vector3.ZERO, true)
		b.box(p + Vector3(0, 0.39, 0), Vector3(0.31, 0.05, 0.31), JapanKit.WOOD_DARK)
		b.roof(p + Vector3(0, 0.74, 0), 0.6, 0.6, 0.2, JapanKit.TILE_DARK, 0.0)
	b.pool(p + face * 0.45 + Vector3(0, 0.06, 0), 1.7, WARM, 0.42 if winter else 0.26, 10)


## Way lamps along both sides of a street from a to b, `half` off its middle.
static func _lamp_row(k: DecorKit, b: DecorKit.Brush, from: Vector3, to: Vector3, half: float, step: float, winter: bool, skip := Callable()) -> void:
	var dir := (to - from).normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	var count := maxi(1, int(from.distance_to(to) / (step if k.q > 0 else step * 2.0)))
	for i in count + 1:
		var mid := from.lerp(to, float(i) / float(count))
		for s in [-1.0, 1.0]:
			var p: Vector3 = mid + side * (float(s) * half)
			if skip.is_valid() and skip.call(p):
				continue
			_way_lamp(b, p, -side * float(s), winter)


## One flower standing at `p`: a red star of leaves in winter (poinsettia), else a bloom.
static func _flower(k: DecorKit, b: DecorKit.Brush, p: Vector3, color: Color, winter: bool) -> void:
	var s := k.rng.randf_range(0.85, 1.2)
	b.shape("rock", p + Vector3(0, 0.12, 0), Vector3(0.44, 0.3, 0.44) * s, Color("3f7a3c") if not winter else Color("2c6238"), Vector3(0, k.rng.randf() * 90.0, 0), false, 0)
	if winter:
		# Two squares of red leaves laid crosswise, a yellow heart. (Lit: the snow stays off.)
		var turn := k.rng.randf() * 90.0
		b.box(p + Vector3(0, 0.27 * s, 0), Vector3(0.36, 0.05, 0.36) * s, Color("c8182e"), Vector3(4, turn, 5), true)
		b.box(p + Vector3(0, 0.3 * s, 0), Vector3(0.26, 0.05, 0.26) * s, Color("e8364a"), Vector3(-4, turn + 45.0, 0), true)
		b.box(p + Vector3(0, 0.34 * s, 0), Vector3(0.08, 0.05, 0.08) * s, Color("ffd84a"), Vector3(0, turn, 0), true)
	else:
		b.shape("rock", p + Vector3(0, 0.34 * s, 0), Vector3(0.24, 0.2, 0.24) * s, color, Vector3(0, k.rng.randf() * 90.0, 0), false, 0)


## The plaza: four crescent flower beds inside the kerb, a low ring of blooms on the great
## tree's lower step, way lamps round the ring; the avenue's first stretch.
static func _town_heart(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	for quarter in 4:
		var mid := TAU * (float(quarter) + 0.5) / 4.0
		var steps := 9 if k.q > 0 else 5
		for i in steps:
			var a := mid + deg_to_rad(lerpf(-12.5, 12.5, float(i) / float(steps - 1)))
			var out := Vector3(cos(a), 0, sin(a))
			var yaw := -rad_to_deg(a)
			var w := 25.0 / float(steps - 1) * 0.2269 + 0.06
			b.box(out * 12.35 + Vector3(0, 0.19, 0), Vector3(0.24, 0.38, w), Color("8f8b84"), Vector3(0, yaw, 0))
			b.box(out * 13.05 + Vector3(0, 0.15, 0), Vector3(1.25, 0.3, w + 0.05), Color("4c6a3a") if not winter else Color("5a4a3a"), Vector3(0, yaw, 0))
			for row in 2:
				var at := Vector3(cos(a + 0.012 * float(row)), 0, sin(a + 0.012 * float(row))) * (12.72 + 0.55 * float(row))
				_flower(k, b, at + Vector3(0, 0.3, 0), FLOWERS[(i / 2 + row * 2 + quarter) % FLOWERS.size()], winter)
		# A lamp at each end of the bed.
		for e in [-1.0, 1.0]:
			var a: float = mid + deg_to_rad(16.5) * float(e)
			var out := Vector3(cos(a), 0, sin(a))
			_way_lamp(b, out * 12.7, -out, winter)
	if not Christmas.decor_on():
		# Azaleas round the great sakura's terrace.
		for i in (26 if k.q > 0 else 13):
			var a := TAU * float(i) / (26.0 if k.q > 0 else 13.0)
			_flower(k, b, Vector3(cos(a) * 3.82, 0.5, sin(a) * 3.82), [Color("f06a94"), Color("ffe3ec"), Color("e84a78")][i % 3], false)
	# Warm light under the eight stone lanterns.
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		b.pool(Vector3(cos(a) * 7.0, 0.05, sin(a) * 7.0), 2.1, WARM, 0.3, 12)
	_lamp_row(k, b, Vector3(0, 0, 18.4), Vector3(0, 0, 33.4), 2.95, 3.0, winter)
	_lamp_row(k, b, Vector3(16.5, 0, 0), Vector3(23.0, 0, 0), 2.95, 3.2, winter)
	_lamp_row(k, b, Vector3(-16.5, 0, 0), Vector3(-23.0, 0, 0), 2.95, 3.2, winter)
	_lamp_row(k, b, Vector3(0, 0, -16.5), Vector3(0, 0, -20.0), 2.95, 3.2, winter)
	# Two stone foxes keep the grand torii.
	for s in [-1.0, 1.0]:
		_fox(b, Vector3(s * 5.3, 0, -23.4), 0.0, s)


## A stone fox (kitsune) in a red bib on a plinth, looking along `yaw` (0: south).
static func _fox(b: DecorKit.Brush, p: Vector3, yaw: float, side: float) -> void:
	b.xform = Transform3D(Basis(Vector3.UP, yaw), p)
	var stone := Color("ece8e0")
	b.box(Vector3(0, 0.2, 0), Vector3(1.3, 0.4, 1.5), Color("77736c"))
	b.box(Vector3(0, 0.62, 0), Vector3(0.96, 0.5, 1.16), Color("8f8b84"))
	b.box(Vector3(0, 0.92, 0), Vector3(1.14, 0.12, 1.34), Color("a39f97"))
	# Sitting: haunches, chest, forelegs, head, ears, a brushed-up tail.
	b.shape("rock", Vector3(0, 1.26, -0.18), Vector3(0.62, 0.66, 0.78), stone, Vector3.ZERO, false, 0)
	b.limb([Vector3(0, 1.2, -0.1), Vector3(0, 1.62, 0.1), Vector3(0, 1.98, 0.2)], 0.28, 0.17, stone, false, 7)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(s * 0.13, 1.6, 0.24), Vector3(s * 0.14, 1.2, 0.34), Vector3(s * 0.14, 0.99, 0.38)], 0.08, 0.075, stone, false, 5)
		b.cone(Vector3(s * 0.13, 2.4, 0.17), 0.09, 0.34, stone, Vector3(-6, 0, -s * 9.0))
	b.shape("rock", Vector3(0, 2.12, 0.26), Vector3(0.44, 0.4, 0.44), stone, Vector3.ZERO, false, 0)
	b.cone(Vector3(0, 2.05, 0.54), 0.13, 0.42, stone, Vector3(97, 0, 0))
	b.shape("rock", Vector3(0, 2.06, 0.74), Vector3.ONE * 0.08, Color("2a2224"))
	b.limb([Vector3(side * 0.1, 1.12, -0.5), Vector3(side * 0.24, 1.5, -0.78), Vector3(side * 0.2, 1.95, -0.72), Vector3(side * 0.06, 2.3, -0.5)], 0.13, 0.2, stone, false, 6)
	b.cone(Vector3(side * 0.0, 2.52, -0.42), 0.2, 0.42, Color("e8553a"), Vector3(14, 0, 6))
	b.shape("dome", Vector3(0, 1.5, 0.17), Vector3(0.6, 0.62, 0.56), Color("d3202f"), Vector3(24, 0, 0), false, 0)
	b.shape("rock", Vector3(0, 1.66, 0.42), Vector3.ONE * 0.14, JapanKit.GOLD)
	b.xform = Transform3D.IDENTITY


## The avenue from the cross street to the great gate, its foxes, and the road past it.
static func _town_avenue(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	_lamp_row(k, b, Vector3(0, 0, 46.6), Vector3(0, 0, 64.6), 2.95, 3.0, winter)
	for s in [-1.0, 1.0]:
		_fox(b, Vector3(s * 7.6, 0, 74.2), 0.0, s)
		# Flower barrows either side of the crossing.
		_barrow(k, b, Vector3(s * 6.6, 0, 46.8), -s * 0.7, winter)
	# The road past the gate: beds of flowers in long stripes, lamps between them.
	for s in [-1.0, 1.0]:
		for i in (4 if k.q > 0 else 2):
			var x: float = s * (6.5 + 2.4 * float(i))
			b.box(Vector3(x, 0.1, 83.5), Vector3(1.6, 0.2, 9.0), Color("4c7a3a"))
			for j in 9:
				_flower(k, b, Vector3(x + k.rng.randf_range(-0.4, 0.4), 0.18, 79.8 + 0.95 * float(j)), FLOWERS[i % FLOWERS.size()], winter)
	_lamp_row(k, b, Vector3(0, 0, 78.0), Vector3(0, 0, 88.0), 3.6, 5.0, winter)


## A two-wheeled flower barrow.
static func _barrow(k: DecorKit, b: DecorKit.Brush, p: Vector3, yaw: float, winter: bool) -> void:
	var turn := Basis(Vector3.UP, yaw)
	b.xform = Transform3D(turn, p)
	b.box(Vector3(0, 0.66, 0), Vector3(1.0, 0.34, 1.7), Color("a86a3c"))
	b.box(Vector3(0, 0.84, 0), Vector3(1.12, 0.08, 1.82), Color("6b4430"))
	for s in [-1.0, 1.0]:
		b.ring(Vector3(s * 0.6, 0.46, 0.1), 0.4, 0.07, Color("4a3024"), Vector3(0, 0, 90))
		b.box(Vector3(s * 0.6, 0.46, 0.1), Vector3(0.05, 0.74, 0.06), Color("8a5a38"))
		b.box(Vector3(s * 0.6, 0.46, 0.1), Vector3(0.05, 0.06, 0.74), Color("8a5a38"))
		b.limb([Vector3(s * 0.42, 0.62, -0.8), Vector3(s * 0.42, 0.5, -1.5)], 0.045, 0.045, Color("6b4430"), false, 4)
	for i in 3:
		for j in 5:
			_flower(k, b, Vector3(-0.32 + 0.32 * float(i), 0.8, -0.66 + 0.33 * float(j)), FLOWERS[(i + j) % FLOWERS.size()], winter)
	b.xform = Transform3D.IDENTITY


## The shrine's approach: way lamps up to the steps, light under the stone lanterns, a
## sacred rope across the grand torii, bonfires before the hall.
static func _town_shrine(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	_lamp_row(k, b, Vector3(0, 0, -25.5), Vector3(0, 0, -53.5), 2.75, 4.0, winter)
	for z in [-27.0, -31.0, -39.0, -43.0, -51.0, -55.0]:
		for x in [-4.4, 4.4]:
			b.pool(Vector3(x, 0.06, z), 1.8, WARM, 0.26, 10)
	# The rope of the grand torii: twisted straw, tassels and paper lightning.
	var rope: Array = []
	for i in 13:
		var t := float(i) / 12.0
		rope.append(Vector3(lerpf(-3.1, 3.1, t), 6.35 - 0.55 * sin(t * PI), -21.75))
	for i in 12:
		var fat := 0.1 + 0.12 * sin((float(i) + 0.5) / 12.0 * PI)
		b.limb([rope[i], rope[i + 1]], fat, fat * 1.05, Color("e8cf8a") if i % 2 else Color("d6b866"), false, 5)
	for i in [2, 4, 6, 8, 10]:
		var p: Vector3 = rope[i]
		b.cone(p - Vector3(0, 0.44, 0), 0.13, 0.5, Color("e2c67c"))
		if i < 10:
			var m: Vector3 = (rope[i] + rope[i + 1]) * 0.5 - Vector3(0, 0.3, 0)
			b.box(m, Vector3(0.18, 0.26, 0.02), Color("fdfbf4"), Vector3(0, 0, 18))
			b.box(m - Vector3(-0.07, 0.24, 0), Vector3(0.18, 0.26, 0.02), Color("fdfbf4"), Vector3(0, 0, -14))
	# Fire baskets before the shrine's steps.
	for s in [-1.0, 1.0]:
		_fire_basket(b, Vector3(s * 4.6, 0, -53.6), 1.0)
		_fox(b, Vector3(s * 3.4, 0, -55.6), 0.0, s)


## An iron fire basket on three legs.
static func _fire_basket(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	var iron := Color("2c2a2e")
	for i in 3:
		var a := TAU * float(i) / 3.0
		b.limb([p + Vector3(cos(a) * 0.52, 0, sin(a) * 0.52) * s, p + Vector3(cos(a + 0.5) * 0.1, 0.62, sin(a + 0.5) * 0.1) * s, p + Vector3(cos(a + 1.0) * 0.42, 1.36, sin(a + 1.0) * 0.42) * s], 0.045 * s, 0.045 * s, iron, false, 4)
	b.ring(p + Vector3(0, 1.0, 0) * s, 0.34 * s, 0.07 * s, iron)
	b.ring(p + Vector3(0, 1.32, 0) * s, 0.44 * s, 0.08 * s, iron)
	b.cyl(p + Vector3(0, 0.96, 0) * s, 0.3 * s, 0.1 * s, iron)
	_flame(b, p + Vector3(0, 1.05, 0) * s, s)
	b.pool(p + Vector3(0, 0.07, 0), 2.7 * s, Color("ff8a34"), 0.42, 12)


## A cartoon flame standing on `p`: five orange tongues leaning out round a tall yellow heart
## (it reads from above as well as from the side).
static func _flame(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.4
		var out := Vector3(cos(a), 0, sin(a))
		var tall := 0.62 + 0.2 * float(i * 2 % 3)
		b.limb([p + out * 0.1 * s, p + (out * 0.3 + Vector3(0, tall * 0.42, 0)) * s, p + (out * 0.2 + Vector3(0, tall, 0)) * s], 0.17 * s, 0.01, Color("ff6a1e") if i % 2 else Color("ff8a2a"), true, 5)
	b.limb([p, p + Vector3(0.05, 0.5, 0) * s, p + Vector3(-0.04, 1.15, 0.03) * s], 0.22 * s, 0.01, Color("ffd257"), true, 5)
	b.shape("rock", p + Vector3(0, 0.22, 0) * s, Vector3(0.5, 0.36, 0.5) * s, Color("fff0a8"), Vector3.ZERO, true)


## The market street and the arena quarter: way lamps by the shop fronts, big standing
## parasols, sacks and pots of the shops; light under the cross street's lanterns.
static func _town_east(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	_lamp_row(k, b, Vector3(21.0, 0, 40), Vector3(54.0, 0, 40), 2.95, 4.2, winter)
	_lamp_row(k, b, Vector3(27.0, 0, 0), Vector3(63.0, 0, 0), 2.7, 6.0, winter)
	for spec in [[Vector3(20.6, 0, -9.6), Color("d8303a")], [Vector3(48.4, 0, -9.9), Color("2f7a8a")], [Vector3(20.6, 0, 9.8), Color("e8a030")], [Vector3(47.6, 0, 10.0), Color("d8508a")]]:
		_parasol(b, spec[0], spec[1], 1.0)
	# The ring's festival: fire baskets at its two far corners.
	for x in [-1.0, 1.0]:
		_fire_basket(b, Vector3(40.0 + x * 8.9, 0, 59.6), 0.9)
	# The guild keep's stairs: two great pots of flowers.
	for s in [-1.0, 1.0]:
		_pot(k, b, Vector3(40.0 + s * 7.4, 0, 36.6), winter)


## A great paper parasol standing open on a stone foot: ribs, a painted ring, a gold tip.
static func _parasol(b: DecorKit.Brush, p: Vector3, color: Color, s: float) -> void:
	b.cyl(p + Vector3(0, 0.14, 0) * s, 0.42 * s, 0.28 * s, Color("7f7d76"), Vector3.ZERO, 8)
	b.cyl(p + Vector3(0, 1.4, 0) * s, 0.05 * s, 2.6 * s, JapanKit.WOOD_DARK, Vector3.ZERO, 5)
	b.cone(p + Vector3(0, 2.72, 0) * s, 1.62 * s, 0.62 * s, color)
	b.cone(p + Vector3(0, 2.79, 0) * s, 1.12 * s, 0.5 * s, Color("fdf3dc"))
	b.cone(p + Vector3(0, 2.85, 0) * s, 0.82 * s, 0.42 * s, color)
	b.shape("rock", p + Vector3(0, 3.1, 0) * s, Vector3.ONE * 0.18 * s, JapanKit.GOLD)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		b.shape("rock", p + Vector3(cos(a) * 1.5, 2.36, sin(a) * 1.5) * s, Vector3(0.07, 0.22, 0.07) * s, JapanKit.GOLD)


## A tall glazed pot heaped with flowers.
static func _pot(k: DecorKit, b: DecorKit.Brush, p: Vector3, winter: bool) -> void:
	b.cyl(p + Vector3(0, 0.12, 0), 0.46, 0.24, Color("5c5a58"))
	b.shape("rock", p + Vector3(0, 0.62, 0), Vector3(1.1, 1.0, 1.1), Color("2f5f9a"), Vector3.ZERO, false, 0)
	b.ring(p + Vector3(0, 0.98, 0), 0.4, 0.1, JapanKit.GOLD)
	for i in 7:
		var a := TAU * float(i) / 6.0
		var r := 0.0 if i == 6 else 0.36
		_flower(k, b, p + Vector3(cos(a) * r, 0.98 + (0.16 if i == 6 else 0.0), sin(a) * r), FLOWERS[i % FLOWERS.size()], winter)


## The training quarter, the homes and the koi pond: way lamps, fire baskets before the
## dojo, lotus and floating lanterns on the water, irises on the bank.
static func _town_west(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	_lamp_row(k, b, Vector3(-27.0, 0, 0), Vector3(-54.0, 0, 0), 2.95, 4.5, winter)
	_lamp_row(k, b, Vector3(-21.0, 0, 40), Vector3(-54.0, 0, 40), 2.95, 4.2, winter,
		func(p: Vector3) -> bool: return p.z > 41.0 and absf(p.x + 30.0) < 3.4)
	_lamp_row(k, b, Vector3(-30, 0, 43.8), Vector3(-30, 0, 46.8), 2.8, 3.0, winter)
	for s in [-1.0, 1.0]:
		_fire_basket(b, Vector3(-32.0 + s * 9.6, 0, -4.9), 1.0)
	var c := JapanVillage.POND
	for i in (13 if k.q > 0 else 6):
		var a := TAU * (float(i) + k.rng.randf_range(-0.3, 0.3)) / 13.0
		if absf(sin(a)) > 0.93:
			continue
		var u := k.rng.randf_range(0.5, 0.84)
		var p := c + Vector3(cos(a) * 7.0 * u, 0.2, sin(a) * 5.2 * u)
		if i % 3 == 0:
			# A lantern afloat: a lit box on a little raft.
			b.box(p, Vector3(0.62, 0.07, 0.62), Color("8a5a38"))
			b.box(p + Vector3(0, 0.26, 0), Vector3(0.38, 0.44, 0.38), Color("ffcf7a"), Vector3(0, 15.0 * i, 0), true)
			b.box(p + Vector3(0, 0.5, 0), Vector3(0.44, 0.05, 0.44), Color("c8302a"), Vector3(0, 15.0 * i, 0))
			b.pool(p + Vector3(0, 0.02, 0), 1.6, Color("ffb050"), 0.4, 10)
		else:
			for j in 3:
				var q := p + Vector3(k.rng.randf_range(-0.6, 0.6), 0.005 * j, k.rng.randf_range(-0.5, 0.5))
				b.cyl(q, k.rng.randf_range(0.26, 0.42), 0.03, [Color("4a8a4a"), Color("5f9f52"), Color("3f7a48")][j], Vector3.ZERO, 8)
			if i % 2 == 0:
				_lotus(b, p + Vector3(0, 0.05, 0), 0.42, Color("f58ab4"))
	for i in (12 if k.q > 0 else 5):
		var a := TAU * (float(i) + 0.5) / 12.0
		if absf(sin(a)) > 0.86:
			continue
		var p := c + Vector3(cos(a) * 9.0, 0, sin(a) * 6.9)
		for j in 5:
			var lean := Vector3(k.rng.randf_range(-0.22, 0.22), 0, k.rng.randf_range(-0.22, 0.22))
			b.limb([p + lean, p + lean * 1.7 + Vector3(0, 0.75, 0)], 0.035, 0.012, Color("4a8a46"), false, 3)
			if j % 2 == 0:
				b.shape("rock", p + lean * 1.75 + Vector3(0, 0.82, 0), Vector3(0.2, 0.26, 0.2), Color("7a5ad0") if j else Color("f2ecff"))
	_parasol(b, Vector3(-41.5, 0, 53.2), Color("d8303a"), 0.9)


## An open lotus on `p`, `s` across half.
static func _lotus(b: DecorKit.Brush, p: Vector3, s: float, color: Color) -> void:
	for ring in 2:
		for i in 6:
			var a := 60.0 * float(i) + 30.0 * float(ring)
			b.leaf(p + Vector3(0, 0.02 + 0.05 * ring, 0), 0.5 * s, s * (1.0 - 0.25 * ring), color.lerp(Color.WHITE, 0.45 * ring), Vector3(-24.0 - 28.0 * ring, a, 0))
	b.shape("rock", p + Vector3(0, 0.2 * s + 0.06, 0), Vector3.ONE * 0.34 * s, Color("ffd84a"))


# --- The temple hill behind the shrine ---------------------------------------------------------

## The hill's height over (x, z): terraces climbing north of the shrine, highest at the
## west and the east, a saddle in the middle where the shrine's own roof stands before it.
static func _hill_y(x: float, z: float) -> float:
	var back := clampf((-z - 86.0) / 34.0, 0.0, 1.0)
	var edge := clampf((74.0 - absf(x)) / 26.0, 0.0, 1.0)
	var crest := 15.0 + 9.0 * exp(-pow((x + 36.0) / 17.0, 2.0)) + 8.0 * exp(-pow((x - 40.0) / 16.0, 2.0)) - 3.0 * exp(-pow(x / 12.0, 2.0))
	var y := pow(back, 0.85) * crest * smoothstep(0.0, 1.0, edge) + 0.6 * sin(x * 0.31) * back
	var step := 4.4
	var level := floorf(y / step)
	return lerpf(y, (level + smoothstep(0.35, 0.75, y / step - level)) * step, 0.75)


## A green hill of terraces past the hedge: a stair of vermilion torii winding up to a golden
## temple, a waterfall beside it, a pagoda over the pines and clouds of sakura.
static func _temple_hill(k: DecorKit, b: DecorKit.Brush, winter: bool) -> void:
	# The ground, flat-shaded: moss on the levels, rock on the steps.
	var grass := [Color("6f9a4e"), Color("8fb662")] if not winter else [Color("d4e1f4"), Color("eaf2fd")]
	var stone := [Color("6f7a58"), Color("5f6656")] if not winter else [Color("8c9dc4"), Color("7a8cb8")]
	var nx := 34 if k.q > 0 else 20
	var nz := 12 if k.q > 0 else 8
	for i in nx:
		for j in nz:
			var x0 := lerpf(-76.0, 76.0, float(i) / nx)
			var x1 := lerpf(-76.0, 76.0, float(i + 1) / nx)
			var z0 := lerpf(-84.0, -126.0, float(j) / nz)
			var z1 := lerpf(-84.0, -126.0, float(j + 1) / nz)
			var p := [Vector3(x0, _hill_y(x0, z0), z0), Vector3(x1, _hill_y(x1, z0), z0), Vector3(x1, _hill_y(x1, z1), z1), Vector3(x0, _hill_y(x0, z1), z1)]
			for f in [[0, 1, 2], [0, 2, 3]]:
				_face(b, p[f[0]], p[f[1]], p[f[2]], grass[0].lerp(grass[1], k.rng.randf()), stone[0].lerp(stone[1], k.rng.randf()))
	# The torii stair: S-bends up the western shoulder.
	var way: Array = []
	for i in 40:
		var t := float(i) / 39.0
		var z := lerpf(-85.0, -113.0, t)
		var x := -34.0 + 15.0 * sin(t * PI * 2.2) * (1.0 - 0.35 * t)
		way.append(Vector3(x, _hill_y(x, z), z))
	for i in way.size():
		var p: Vector3 = way[i]
		var ahead: Vector3 = way[mini(i + 1, 39)] - way[maxi(i - 1, 0)]
		var yaw := rad_to_deg(atan2(ahead.x, ahead.z))
		b.box(p + Vector3(0, 0.15, 0), Vector3(2.6, 0.5, 1.5), Color("b9b2a6"), Vector3(0, yaw, 0))
		if i % 2 == 0 or k.q > 0:
			_mini_torii(b, p, yaw, 1.25)
	# The golden temple at the stair's head, on its stone terrace.
	var top := Vector3(-34.0, _hill_y(-34.0, -119.0), -120.0)
	_golden_temple(b, top)
	# The eastern pagoda.
	b.xform = Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 1.15), Vector3(57.0, _hill_y(57.0, -112.0) - 0.4, -112.0))
	JapanKit.pagoda(b)
	b.xform = Transform3D.IDENTITY
	# The waterfall: two leaps between boulders into a pool with a red bridge.
	var fx := 35.0
	var lip := _hill_y(fx, -118.0) + 1.0
	for s in [-1.0, 1.0]:
		for i in 7:
			var t := float(i) / 6.0
			b.rock(Vector3(fx + s * (4.4 + 1.5 * t + k.rng.randf_range(-0.4, 0.8)), lerpf(lip - 0.5, 0.6, t), lerpf(-111.0, -92.0, t)), Vector3(k.rng.randf_range(4.0, 6.5), k.rng.randf_range(4.0, 6.5), k.rng.randf_range(4.0, 6.0)), Color("77708a").lerp(Color("8d8698"), k.rng.randf()), Vector3(0, k.rng.randf() * 90.0, k.rng.randf_range(-14.0, 14.0)))
	b.box(Vector3(fx, lip * 0.5 - 1.0, -112.0), Vector3(9.5, lip, 6.0), Color("5c566c"))
	b.box(Vector3(fx, lip * 0.25 - 0.8, -104.0), Vector3(10.0, lip * 0.5, 12.0), Color("665f78"))
	b.flow([Vector3(fx, lip + 0.2, -114.0), Vector3(fx, lip, -109.4), Vector3(fx, lip * 0.75, -108.6), Vector3(fx, lip * 0.48, -108.4), Vector3(fx, lip * 0.45, -98.2)], 6.4, Color("bfe6fa"), 0.7)
	b.flow([Vector3(fx, lip * 0.45, -98.2), Vector3(fx, lip * 0.3, -97.3), Vector3(fx, 0.5, -97.0)], 7.4, Color("d4f0ff"), 0.9)
	b.shape("dome", Vector3(fx, 0.0, -92.5), Vector3(21.0, 0.7, 13.0), Color("4a9ac0"), Vector3.ZERO, false, 0)
	b.pool(Vector3(fx, 1.0, -95.2), 5.5, Color("e8f8ff"), 0.5)
	b.shaft(Vector3(fx, 0.5, -96.0), 4.6, 6.0, 7.0, Color("dff4ff"), 0.22)
	# Sakura clouds and pines on the terraces (off the stair, the temple and the water).
	var trees := k.n(74, 24)
	for i in trees:
		var x := k.rng.randf_range(-70.0, 70.0)
		var z := k.rng.randf_range(-88.0, -122.0) if i > trees / 3 else k.rng.randf_range(-84.5, -87.0)
		if absf(x - fx) < 10.5 or (Vector2(x + 34.0, z + 120.0).length() < 12.0) or Vector2(x - 57.0, z + 112.0).length() < 6.5:
			continue
		var near := false
		for p in way:
			near = near or Vector2(p.x - x, p.z - z).length() < 3.2
		if near:
			continue
		var foot := Vector3(x, _hill_y(x, z) - 0.2, z)
		var s := k.rng.randf_range(0.85, 1.35)
		if i % (2 if winter else 3) == 0:
			for j in 3:
				b.cone(foot + Vector3(0, (1.9 + 1.5 * float(j)) * s, 0), (1.9 - 0.45 * float(j)) * s, 2.5 * s, Color("2c6248").lerp(Color("3f7a56"), 0.4 * j))
		else:
			var pink := Color("f59ac0").lerp(Color("ffd0e0"), k.rng.randf())
			b.limb([foot, foot + Vector3(0.3, 1.6, 0) * s, foot + Vector3(0.1, 2.8, 0.2) * s], 0.3 * s, 0.16 * s, Color("5a3c34"), false, 5)
			b.shape("rock", foot + Vector3(0, 3.7, 0) * s, Vector3(4.6, 2.9, 4.4) * s, pink, Vector3(0, i * 40.0, 4), false, 0)
			b.shape("rock", foot + Vector3(1.5, 3.0, 0.7) * s, Vector3(2.8, 2.0, 2.7) * s, pink.darkened(0.08), Vector3(0, i * 70.0, 0), false, 0)
			b.shape("rock", foot + Vector3(-1.3, 3.2, -0.3) * s, Vector3(2.9, 2.1, 2.8) * s, pink.lightened(0.15), Vector3(0, i * 25.0, 0), false, 0)


## One flat triangle: `flat` paint where it lies level, `steep` where it stands.
static func _face(b: DecorKit.Brush, p0: Vector3, p1: Vector3, p2: Vector3, flat: Color, steep: Color) -> void:
	var n := (p2 - p0).cross(p1 - p0).normalized()
	if n.y < 0.0:
		# Wound the way it faces: a back face would be lit from below.
		n = -n
		var last := p2
		p2 = p1
		p1 = last
	var c := SurfaceKit.tag(steep.lerp(flat, smoothstep(0.42, 0.7, n.y)), SurfaceKit.KIND_NONE)
	n = (n + Vector3(0, 0.15, 0.2)).normalized()
	var base := b._verts.size()
	for p in [p0, p1, p2]:
		b._verts.append(p)
		b._normals.append(n)
		b._colors.append(c)
		b._uvs.append(Vector2.ZERO)
	b._indices.append_array(PackedInt32Array([base, base + 1, base + 2]))


static func _mini_torii(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	b.xform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	var red := Color("e2472c")
	for x in [-1.05, 1.05]:
		b.box(Vector3(x, 1.35, 0), Vector3(0.24, 2.7, 0.24), red)
	b.box(Vector3(0, 2.2, 0), Vector3(2.5, 0.18, 0.2), red)
	b.box(Vector3(0, 2.72, 0), Vector3(3.0, 0.22, 0.3), red)
	b.box(Vector3(0, 2.88, 0), Vector3(3.3, 0.12, 0.4), Color("2c2430"))
	b.xform = Transform3D.IDENTITY


## A two-storeyed golden hall under sweeping dark roofs, on a stone terrace.
static func _golden_temple(b: DecorKit.Brush, p: Vector3) -> void:
	b.xform = Transform3D(Basis.from_scale(Vector3.ONE * 1.25), p)
	var gold := Color("f0c044")
	b.box(Vector3(0, 0.3, 0), Vector3(15.0, 3.4, 10.5), Color("8f8a92"))
	b.box(Vector3(0, 2.05, 0), Vector3(15.6, 0.3, 11.1), Color("b6b0a8"))
	for i in 5:
		b.box(Vector3(0, 0.4 * float(i), 7.3 - 0.45 * float(i)), Vector3(3.6, 0.42, 0.6), Color("b6b0a8"))
	b.box(Vector3(0, 4.0, 0), Vector3(9.6, 3.6, 6.4), gold)
	for x in [-5.0, -3.0, -1.0, 1.0, 3.0, 5.0]:
		b.cyl(Vector3(x, 4.0, 4.0), 0.2, 3.7, Color("d8452e"), Vector3.ZERO, 6)
	for x in [-3.0, 0.0, 3.0]:
		b.box(Vector3(x, 3.9, 3.24), Vector3(1.5, 2.2, 0.08), Color("ffe6a0"), Vector3.ZERO, true)
		b.box(Vector3(x, 3.9, 3.3), Vector3(0.08, 2.2, 0.08), Color("6b3a24"))
	b.box(Vector3(0, 5.95, 0), Vector3(11.6, 0.3, 8.8), Color("c8402c"))
	b.roof(Vector3(0, 6.9, 0), 15.2, 11.6, 1.7, Color("3a4a5c"), 0.62)
	b.box(Vector3(0, 8.4, 0), Vector3(6.6, 2.4, 4.4), gold)
	for x in [-1.9, 0.0, 1.9]:
		b.box(Vector3(x, 8.4, 2.24), Vector3(1.0, 1.4, 0.08), Color("ffe6a0"), Vector3.ZERO, true)
	b.box(Vector3(0, 7.6, 2.9), Vector3(7.8, 0.14, 0.14), Color("d8452e"))
	b.roof(Vector3(0, 10.5, 0), 10.8, 8.6, 2.0, Color("3a4a5c"), 0.45)
	b.box(Vector3(0, 11.6, 0), Vector3(5.6, 0.36, 0.5), gold)
	for e in [-1.0, 1.0]:
		b.cone(Vector3(e * 2.7, 12.2, 0), 0.32, 1.1, gold, Vector3(0, 0, e * 18.0))
		for z in [-1.0, 1.0]:
			b.shape("rock", Vector3(e * 7.4, 6.25, z * 5.6), Vector3.ONE * 0.5, gold)
			b.shape("rock", Vector3(e * 5.2, 9.7, z * 4.1), Vector3.ONE * 0.44, gold)
	b.xform = Transform3D.IDENTITY


# ---------------------------------------------------------------------------
# The castle siege
# ---------------------------------------------------------------------------

## The siege's dressing: each camp's own war gear outside its curtain, the wreckage of old
## assaults off the roads, fire bowls round the plaza, lotus and floating lanterns on the
## moat, arms and firelight in the castle's yards, and the town burning beyond the walls.
static func _siege(k: DecorKit) -> void:
	var colors := GuildWarMatch.arena_colors()
	var camps := clampi(colors.size(), 2, SiegeArena.CAMPS.size())
	for team in camps:
		var color: Color = colors[team] if colors[team] is Color else Color.WHITE
		_site(k, "WarCamp%d" % team, func(b): _war_camp(k, b, team, color), 120.0)
		await k.pace()
	_site(k, "SiegeField", func(b): _siege_field(k, b), 0.0)
	await k.pace()
	_site(k, "SiegeMoat", func(b): _siege_moat(k, b), 0.0)
	await k.pace()
	_site(k, "SiegeYards", func(b): _siege_yards(k, b), 130.0)
	await k.pace()
	_site(k, "BurningTown", func(b): _burning_town(k, b), 0.0)


## A guild's gear outside the curtain (its rows and road stay free): war drums and fires by
## the opening, three great standards behind, sharpened stakes down both flanks, straw,
## crates and barrels, a rug of the guild's colour before each tent.
static func _war_camp(k: DecorKit, b: DecorKit.Brush, team: int, color: Color) -> void:
	var c := SiegeArena.camp(team)
	var fwd := SiegeArena.camp_forward(team)
	# Local frame: +z to the war, x across.
	b.xform = Transform3D(Basis(Vector3.UP, atan2(fwd.x, fwd.z)), c)
	for s in [-1.0, 1.0]:
		_drum(b, Vector3(s * 14.6, 0, 18.0), -s * 0.5, color)
		_fire_basket(b, Vector3(s * 11.2, 0, 22.4), 1.35)
		for i in 4:
			_stakes(b, Vector3(s * (22.4 - 1.1 * absf(float(i) - 1.5)), 0, 8.5 - 6.2 * float(i)), s * (0.24 * (1.5 - float(i))) + s * PI * 0.5, 4.4)
		for i in 3:
			# The rugs before the tents, their fringe of white.
			var at := Vector3(s * 11.4, 0.05, 2.0 - 6.0 * float(i))
			_slab(b, at, Vector3(1.9, 0.04, 2.6), color.darkened(0.35))
			_slab(b, at + Vector3(0, 0.02, 0), Vector3(1.5, 0.04, 2.2), color)
			_slab(b, at + Vector3(0, 0.03, 0), Vector3(0.7, 0.04, 0.7), Color("fff2d0"), Vector3(0, 45, 0))
		# Stores behind the curtain.
		_stores(k, b, Vector3(s * 9.0, 0, -22.6))
	for i in 3:
		_standard(b, Vector3((float(i) - 1.0) * 5.2, 0, -23.6), color, 9.4 if i == 1 else 7.6)
	b.pool(Vector3(0, 0.1, 21.0), 6.5, Color("ffb060"), 0.16)
	b.xform = Transform3D.IDENTITY


## A flat piece of cloth or paint: `color` without any grain.
static func _slab(b: DecorKit.Brush, pos: Vector3, size: Vector3, color: Color, turn := Vector3.ZERO, glow := false) -> void:
	b.add(JapanKit.arrays("box"), JapanKit.place(pos, size, turn), color, glow, Callable(), SurfaceKit.KIND_NONE)


## A great war drum on its trestle, its skins facing along `yaw`.
static func _drum(b: DecorKit.Brush, p: Vector3, yaw: float, color: Color) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis(Vector3.UP, yaw), p)
	var wood := Color("5a3524")
	_slab(b, Vector3(0, 0.12, 0), Vector3(3.6, 0.24, 3.0), Color("7a4e34"))
	for z in [-0.8, 0.8]:
		b.box(Vector3(-0.75, 0.95, z), Vector3(0.18, 1.9, 0.18), wood, Vector3(0, 0, -24))
		b.box(Vector3(0.75, 0.95, z), Vector3(0.18, 1.9, 0.18), wood, Vector3(0, 0, 24))
		b.box(Vector3(0, 0.55, z), Vector3(1.8, 0.14, 0.14), wood)
	b.cyl(Vector3(0, 1.95, 0), 1.12, 1.5, Color("a8281f"), Vector3(90, 0, 0), 14)
	b.cyl(Vector3(0, 1.95, 0), 1.18, 0.34, color, Vector3(90, 0, 0), 14)
	for z in [-1.0, 1.0]:
		b.cyl(Vector3(0, 1.95, z * 0.76), 1.06, 0.1, Color("e8c050"), Vector3(90, 0, 0), 14)
		b.cyl(Vector3(0, 1.95, z * 0.8), 0.94, 0.1, Color("f3e6c8"), Vector3(90, 0, 0), 14)
		b.cyl(Vector3(0, 1.95, z * 0.83), 0.34, 0.1, color.darkened(0.2), Vector3(90, 0, 0), 10)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(s * 1.5, 0.3, 1.0), Vector3(s * 1.25, 1.3, 1.0)], 0.06, 0.06, Color("e2c08a"), false, 5)
	b.xform = was


## Sharpened stakes crossed on a log, `length` long, the points along `yaw`.
static func _stakes(b: DecorKit.Brush, p: Vector3, yaw: float, length: float) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis(Vector3.UP, yaw), p)
	b.limb([Vector3(-length * 0.5, 0.62, 0), Vector3(length * 0.5, 0.62, 0)], 0.12, 0.12, Color("6b4a30"), false, 5)
	for i in 7:
		var x := lerpf(-length * 0.45, length * 0.45, float(i) / 6.0)
		var d := 1.0 if i % 2 == 0 else -1.0
		b.limb([Vector3(x, 0.0, -d * 0.75), Vector3(x, 1.2, d * 0.7), Vector3(x, 1.5, d * 1.0)], 0.09, 0.012, Color("a57a4c") if i % 2 else Color("8d6540"), false, 5)
	b.xform = was


## Straw, crates, barrels and a rack of spears.
static func _stores(k: DecorKit, b: DecorKit.Brush, p: Vector3) -> void:
	for i in 3:
		b.cyl(p + Vector3(-1.4 + 1.3 * float(i), 0.5, 0.4), 0.5, 1.0, Color("dcb85a"), Vector3(0, 0, 90), 10)
	b.cyl(p + Vector3(-0.75, 1.3, 0.4), 0.48, 1.0, Color("e8c86c"), Vector3(0, 0, 90), 10)
	for i in 2:
		b.box(p + Vector3(2.4 + 1.1 * float(i), 0.5, 0.2 * float(i)), Vector3(1.0, 1.0, 1.0), Color("8f6440"), Vector3(0, k.rng.randf_range(-15.0, 15.0), 0))
		b.box(p + Vector3(2.4 + 1.1 * float(i), 0.96, 0.2 * float(i)), Vector3(1.08, 0.12, 1.08), Color("5c3f28"), Vector3(0, k.rng.randf_range(-15.0, 15.0), 0))
		b.cyl(p + Vector3(-3.0 - 1.0 * float(i), 0.55, 0.3), 0.44, 1.1, Color("7a4e34"), Vector3.ZERO, 8)
		b.cyl(p + Vector3(-3.0 - 1.0 * float(i), 0.8, 0.3), 0.47, 0.12, Color("3a3638"), Vector3.ZERO, 8)


## A guild's great standard: a tall lacquered pole, a long hanging in its colour with a white
## band and crest, gold finial and tassels.
static func _standard(b: DecorKit.Brush, p: Vector3, color: Color, h: float) -> void:
	b.cyl(p + Vector3(0, 0.25, 0), 0.6, 0.5, Color("77736c"), Vector3.ZERO, 8)
	b.cyl(p + Vector3(0, h * 0.5, 0), 0.11, h, Color("2f2426"), Vector3.ZERO, 6)
	b.shape("crystal", p + Vector3(0, h + 0.4, 0), Vector3(0.5, 1.1, 0.5), Color("f2c23a"))
	b.limb([p + Vector3(-1.3, h - 0.3, 0.14), p + Vector3(0, h - 0.12, 0.14), p + Vector3(1.3, h - 0.3, 0.14)], 0.07, 0.07, Color("e8c050"), false, 5)
	var mid := p + Vector3(0, h * 0.62, 0.2)
	var tall := h * 0.62
	b.cloth(mid, Vector3(2.1, tall, 0.05), color, JapanKit.hanging_weight(mid.y + tall * 0.5, tall))
	b.cloth(mid + Vector3(0, -tall * 0.36, 0.02), Vector3(2.1, 0.28, 0.07), Color("fff6e0"), JapanKit.hanging_weight(mid.y + tall * 0.5, tall))
	b.cloth(mid + Vector3(0, tall * 0.1, 0.03), Vector3(1.0, 1.0, 0.07), Color("fff6e0"), JapanKit.hanging_weight(mid.y + tall * 0.5, tall), Vector3(0, 0, 45))
	b.cloth(mid + Vector3(0, tall * 0.1, 0.05), Vector3(0.56, 0.56, 0.07), color.darkened(0.35), JapanKit.hanging_weight(mid.y + tall * 0.5, tall), Vector3(0, 0, 45))
	for s in [-1.0, 1.0]:
		b.cone(p + Vector3(s * 1.3, h - 0.75, 0.14), 0.13, 0.6, Color("d8202f"))


## How far `p` lies from the nearest camp's road (the bent one the ground shows).
static func _road_gap(p: Vector2) -> float:
	var gap := INF
	for c in SiegeArena.CAMPS:
		var lane := -SiegeArena.LANE_X if c.x < 0.0 else SiegeArena.LANE_X
		var mid := Vector2(c.x * 0.45 + lane * 0.55, c.z * 0.35 + SiegeArena.PLAZA.z * 0.65)
		gap = minf(gap, SiegeArena._seg_dist(p, Vector2(c.x, c.z), mid))
		gap = minf(gap, SiegeArena._seg_dist(p, mid, Vector2(lane, SiegeArena.MOAT_SOUTH)))
	return gap


## The open field: fire bowls by the plaza, wrecks of old assaults beside the
## roads (never on them), light under the lanterns.
static func _siege_field(k: DecorKit, b: DecorKit.Brush) -> void:
	var P := SiegeArena.PLAZA
	for i in 12:
		var a := TAU * (float(i) + 0.5) / 12.0
		if absf(a - PI * 1.5) >= 0.6:
			b.pool(P + Vector3(cos(a) * 15.0, 0.13, sin(a) * 15.0), 3.0, Color("ffb45a"), 0.34)
	# A sixteen-rayed sun let into the plaza's paving, gold on red.
	for i in 16:
		var a := TAU * float(i) / 16.0
		var out := Vector3(cos(a), 0, sin(a))
		var from := P + out * 7.4
		_ray(b, from + Vector3(0, 0.14, 0), out, 2.6 if i % 2 == 0 else 1.8, 0.62, Color("e8bc4a") if i % 2 == 0 else Color("b8352c"))
	b.ring(P + Vector3(0, 0.12, 0), 12.6, 0.3, Color("d9aa38"))
	# Two great fire bowls south of the plaza (the bridge's lanes on its north side stay bare).
	for i in 2:
		var a := TAU * (float(i) + 0.5) / 4.0
		var at := P + Vector3(cos(a) * 18.4, 0, sin(a) * 18.4)
		b.cyl(at + Vector3(0, 0.2, 0), 1.5, 0.4, JapanKit.STONE, Vector3.ZERO, 8)
		b.cyl(at + Vector3(0, 0.42, 0), 1.2, 0.1, SiegeArena.GOLD_DEEP, Vector3.ZERO, 8)
		b.cyl(at + Vector3(0, 0.45, 0), 1.0, 0.1, JapanKit.STONE_DARK, Vector3.ZERO, 8)
		_fire_basket(b, at + Vector3(0, 0.45, 0), 1.6)
	# Wrecks: beside each road, where neither another road nor the avenue passes.
	var kind := 0
	for t in SiegeArena.CAMPS.size():
		var c := SiegeArena.CAMPS[t]
		var from := Vector2(c.x, c.z)
		var to := Vector2(SiegeArena.APPROACH.x, SiegeArena.APPROACH.z)
		var dir := (to - from).normalized()
		var side := Vector2(-dir.y, dir.x)
		for f in [0.33, 0.47, 0.6, 0.72]:
			for s in [-1.0, 1.0]:
				var spot: Vector2 = from.lerp(to, f) + side * (9.2 * float(s))
				if _road_gap(spot) < 7.6 or spot.distance_to(Vector2(P.x, P.z)) < 22.0 or absf(spot.x) < 11.0 or spot.y < 4.0:
					continue
				b.xform = Transform3D(Basis(Vector3.UP, k.rng.randf() * TAU), Vector3(spot.x, 0, spot.y))
				match kind % 4:
					0: _wreck_engine(k, b)
					1: _arms(k, b, 9)
					2: _wreck_wagon(k, b)
					3: _crater(k, b)
				b.xform = Transform3D.IDENTITY
				kind += 1
				if k.q == 0 and kind >= 5:
					return


## A long flat triangle from `at` out along `out`.
static func _ray(b: DecorKit.Brush, at: Vector3, out: Vector3, length: float, half: float, color: Color) -> void:
	var side := Vector3(out.z, 0, -out.x)
	var base := b._verts.size()
	for v in [at + side * half, at + out * length, at - side * half]:
		b._verts.append(b.xform * v)
		b._normals.append(Vector3.UP)
		b._colors.append(SurfaceKit.tag(color, SurfaceKit.KIND_NONE))
		b._uvs.append(Vector2.ZERO)
	b._indices.append_array(PackedInt32Array([base, base + 1, base + 2]))


## A broken stone thrower: its frame splayed, the arm fallen across it, a wheel off, shot by it.
static func _wreck_engine(k: DecorKit, b: DecorKit.Brush) -> void:
	var wood := Color("7a5236")
	var burnt := Color("3e2e28")
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * 1.1, 0.35, 0), Vector3(0.3, 0.3, 4.4), wood, Vector3(0, s * 3.0, 0))
		b.box(Vector3(s * 1.1, 1.2, -0.6), Vector3(0.24, 2.3, 0.24), burnt, Vector3(24, 0, s * 6.0))
		b.box(Vector3(s * 1.1, 1.1, 0.7), Vector3(0.24, 2.2, 0.24), wood, Vector3(-28, 0, s * 4.0))
	b.box(Vector3(0, 0.4, 1.8), Vector3(2.6, 0.24, 0.24), wood)
	b.box(Vector3(0, 2.0, 0), Vector3(2.7, 0.2, 0.2), Color("8a8c94"))
	b.limb([Vector3(-0.9, 0.3, 3.2), Vector3(0.1, 1.5, 0.2), Vector3(0.7, 2.3, -2.0)], 0.17, 0.1, burnt, false, 6)
	b.box(Vector3(-0.9, 0.5, 3.0), Vector3(0.9, 0.8, 0.8), Color("6a6e78"), Vector3(12, 30, 0))
	_wheel(b, Vector3(2.4, 0.12, 1.4), Vector3(8, 0, 6))
	for i in 5:
		b.rock(Vector3(-2.2 + k.rng.randf_range(-0.6, 0.6), 0.22, k.rng.randf_range(-1.2, 1.2)), Vector3.ONE * k.rng.randf_range(0.42, 0.62), Color("6f7078"))


static func _wheel(b: DecorKit.Brush, p: Vector3, turn: Vector3) -> void:
	b.ring(p, 0.78, 0.14, Color("5a3a28"), turn)
	for i in 3:
		b.box(p, Vector3(1.4, 0.08, 0.1), Color("8d6540"), turn + Vector3(0, 60.0 * float(i), 0))
	b.cyl(p, 0.16, 0.22, Color("3a3638"), turn, 6)


## Swords, spears and broken shields left standing in the ground.
static func _arms(k: DecorKit, b: DecorKit.Brush, count: int) -> void:
	for i in count:
		var a := TAU * float(i) / float(count)
		var r := k.rng.randf_range(0.5, 2.2)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		var lean := Vector3(k.rng.randf_range(-0.4, 0.4), 1.0, k.rng.randf_range(-0.4, 0.4)).normalized()
		if i % 3 == 0:
			b.limb([p, p + lean * 2.1], 0.05, 0.05, Color("8d6540"), false, 5)
			b.shape("crystal", p + lean * 2.25, Vector3(0.18, 0.6, 0.1), Color("c8d0dc"), Vector3(rad_to_deg(asin(lean.z)), 0, -rad_to_deg(asin(lean.x))))
			_slab(b, p + lean * 1.75 + Vector3(0.24, 0, 0), Vector3(0.5, 0.42, 0.03), Color("c03028"))
		elif i % 3 == 1:
			b.limb([p, p + lean * 0.95], 0.02, 0.08, Color("cdd4e0"), false, 4)
			b.limb([p + lean * 0.95, p + lean * 1.3], 0.05, 0.05, Color("5a3524"), false, 4)
			b.box(p + lean * 0.95, Vector3(0.42, 0.08, 0.12), Color("e0b040"), Vector3(0, k.rng.randf() * 180.0, 0))
		else:
			var tone: Color = [Color("a83a34"), Color("3a5a8a"), Color("8a7a3a")][(i / 3) % 3]
			var turn := Vector3(k.rng.randf_range(-20.0, 20.0), 0, k.rng.randf_range(-20.0, 20.0))
			b.cyl(p + Vector3(0, 0.16, 0), 0.6, 0.1, Color("c9a24a"), turn, 10)
			b.cyl(p + Vector3(0, 0.19, 0), 0.5, 0.1, tone, turn, 10)
			b.cyl(p + Vector3(0, 0.23, 0), 0.16, 0.12, Color("e8c050"), turn, 6)


## A burnt siege wagon on its side: ribs, planks, embers still glowing.
static func _wreck_wagon(k: DecorKit, b: DecorKit.Brush) -> void:
	var burnt := Color("3b2d28")
	b.box(Vector3(0, 0.75, 0), Vector3(3.6, 0.16, 1.9), Color("6b4a34"), Vector3(0, 0, 14))
	b.box(Vector3(0.2, 1.2, 0.95), Vector3(3.4, 0.7, 0.12), burnt, Vector3(-10, 0, 14))
	for i in 4:
		b.limb([Vector3(-1.4 + 0.95 * float(i), 0.7 + 0.2 * float(i), -0.9), Vector3(-1.4 + 0.95 * float(i), 1.7 + 0.15 * float(i), -0.7), Vector3(-1.35 + 0.95 * float(i), 2.1 + 0.05 * float(i), 0.1)], 0.07, 0.03, burnt, false, 4)
	_wheel(b, Vector3(-1.3, 0.75, 1.15), Vector3(90, 0, 0))
	_wheel(b, Vector3(1.9, 0.1, -1.7), Vector3(4, 0, 4))
	for i in 5:
		b.shape("rock", Vector3(k.rng.randf_range(-1.2, 1.2), 0.2, k.rng.randf_range(-0.8, 0.8)), Vector3.ONE * 0.3, Color("ff7a28") if i % 2 else Color("ffb040"), Vector3.ZERO, true)
	_flame(b, Vector3(0.7, 0.7, 0.1), 0.9)
	b.pool(Vector3(0, 0.08, 0), 3.2, Color("ff7a28"), 0.36)


## A shot's crater: burnt earth, a rim of thrown clods, the stone ball in its heart.
static func _crater(k: DecorKit, b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.03, 0), 2.1, 0.06, Color("6b5842"), Vector3.ZERO, 12)
	b.cyl(Vector3(0, 0.05, 0), 1.5, 0.06, Color("453a30"), Vector3.ZERO, 12)
	for i in 11:
		var a := TAU * (float(i) + k.rng.randf_range(-0.3, 0.3)) / 11.0
		b.rock(Vector3(cos(a) * 1.95, 0.12, sin(a) * 1.95), Vector3(0.7, 0.42, 0.6) * k.rng.randf_range(0.7, 1.3), Color("7d684c").lerp(Color("5d4d3a"), k.rng.randf()), Vector3(0, k.rng.randf() * 180.0, 0))
	b.shape("rock", Vector3(0.2, 0.42, 0), Vector3.ONE * 1.1, Color("5c5f68"), Vector3(20, 30, 0), false, SurfaceKit.KIND_STONE)
	_arms(k, b, 3)


## The moat: rafts of lotus with open blooms, paper lanterns afloat, warm light on the water.
static func _siege_moat(k: DecorKit, b: DecorKit.Brush) -> void:
	for s in [-1.0, 1.0]:
		for i in k.n(9, 5):
			var x: float = s * (26.0 + 11.0 * float(i) + k.rng.randf_range(-2.5, 2.5))
			var z := k.rng.randf_range(-12.0, -8.2)
			for j in 5:
				var a := TAU * float(j) / 5.0
				b.cyl(Vector3(x + cos(a) * 1.3, 0.09 + 0.004 * float(j), z + sin(a) * 0.9), k.rng.randf_range(0.5, 0.8), 0.04, Color("4f8f4c").lerp(Color("76b25c"), k.rng.randf()), Vector3.ZERO, 8)
			_lotus(b, Vector3(x, 0.12, z), 0.75, Color("f27aa8"))
			if i % 2 == 0:
				_lotus(b, Vector3(x + 1.6, 0.12, z - 0.7), 0.5, Color("fbd2e2"))
			var at := Vector3(x + 5.0, 0.12, -19.6 - z)
			b.box(at, Vector3(0.9, 0.1, 0.9), Color("6b4430"))
			b.box(at + Vector3(0, 0.42, 0), Vector3(0.6, 0.7, 0.6), Color("ffc46a"), Vector3(0, 20.0 * i, 0), true)
			b.box(at + Vector3(0, 0.8, 0), Vector3(0.7, 0.08, 0.7), Color("a8281f"), Vector3(0, 20.0 * i, 0))
			b.pool(at + Vector3(0, 0.02, 0), 2.6, Color("ffa84a"), 0.5, 12)
	# Light of the bridge's great lanterns on the water and the stone.
	for x in [-22.4, 22.4]:
		for z in [-3.4, -16.6]:
			b.pool(Vector3(x, 0.14, z), 4.2, Color("ffb45a"), 0.4)


## The castle's yards and throne court: firelight under the lanterns, arms stacked along the
## walls, a gold sun round each medallion; the lanes, gates and the court's floor stay bare.
static func _siege_yards(k: DecorKit, b: DecorKit.Brush) -> void:
	var S := SiegeArena
	for y in 2:
		var heart := Vector3(0, 0.13, S.GATE_Z[y] - S.GATE_GAP * 0.5)
		for i in 12:
			var a := TAU * float(i) / 12.0
			var out := Vector3(cos(a), 0, sin(a))
			_ray(b, heart + out * 4.7, out, 1.9 if i % 3 == 0 else 1.1, 0.42, Color("d9aa38") if i % 3 == 0 else Color("a8342a"))
		b.ring(heart, 6.9, 0.16, Color("d9aa38"))
		for f in [0.15, 0.38, 0.62, 0.85]:
			for s in [-1.0, 1.0]:
				b.pool(Vector3(s * (S.HALL_HALF - 3.4), 0.12, S.GATE_Z[y] - S.GATE_GAP * f), 3.8, Color("ffb05a"), 0.4)
		# Stacks along the side walls, between the lanterns.
		for i in 3:
			for s in [-1.0, 1.0]:
				b.xform = Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (S.HALL_HALF - 1.9), 0, S.GATE_Z[y] - S.GATE_GAP * [0.21, 0.44, 0.76][i]))
				if (i + y) % 2 == 0:
					_shield_wall(b)
				else:
					_powder(b)
				b.xform = Transform3D.IDENTITY
	# Arrows shot over the walls, standing in the first yard's paving off the lanes.
	for i in k.n(26, 8):
		var x := k.rng.randf_range(16.5, 22.0) * (1.0 if i % 2 else -1.0) if i % 3 else k.rng.randf_range(-5.5, 5.5)
		var z := k.rng.randf_range(-24.0, -49.0)
		var p := Vector3(x, 0.05, z)
		var lean := Vector3(k.rng.randf_range(-0.25, 0.25), 0.9, 0.55).normalized()
		b.limb([p, p + lean * 0.8], 0.025, 0.025, Color("a57a4c"), false, 3)
		b.box(p + lean * 0.76, Vector3(0.16, 0.2, 0.16), Color("e8463a") if i % 2 else Color("f3ead6"), Vector3(30, 45, 0))
	# The court: light round the altar's fire bowls and down the pillars.
	var up := Vector3(0, S.COURT_H + 0.14, 0)
	for s in [-1.0, 1.0]:
		b.pool(S.ALTAR + up + Vector3(s * (S.ALTAR_RADIUS + 5.5), 0, -1.0), 5.0, Color("ffa04a"), 0.5)
		for i in 5:
			b.pool(up + Vector3(s * S.THRONE_HALF * 0.62, 0, S.STAIR_Z1 - 5.0 - 6.4 * float(i)), 3.4, Color("ffb05a"), 0.34)
	for i in 16:
		var a := TAU * float(i) / 16.0
		var out := Vector3(cos(a), 0, sin(a))
		_ray(b, S.ALTAR + up + out * (S.ALTAR_RADIUS + 3.6), out, 2.4 if i % 2 == 0 else 1.4, 0.5, Color("d9aa38") if i % 2 == 0 else Color("a8342a"))


## Three round shields leaning on a wall, spears over them (facing +z).
static func _shield_wall(b: DecorKit.Brush) -> void:
	for i in 3:
		var x := -1.3 + 1.3 * float(i)
		var tone: Color = [Color("a83a34"), Color("d9aa38"), Color("a83a34")][i]
		b.cyl(Vector3(x, 0.75, 0.25), 0.68, 0.1, Color("8a8f9a"), Vector3(74, 0, 0), 12)
		b.cyl(Vector3(x, 0.75, 0.3), 0.56, 0.1, tone, Vector3(74, 0, 0), 12)
		b.cyl(Vector3(x, 0.77, 0.36), 0.2, 0.12, Color("f0d070"), Vector3(74, 0, 0), 8)
	for i in 4:
		var x := -1.5 + 1.0 * float(i)
		b.limb([Vector3(x, 0, 0.35), Vector3(x + 0.1, 2.7, -0.2)], 0.045, 0.045, Color("7a5236"), false, 5)
		b.shape("crystal", Vector3(x + 0.12, 2.95, -0.24), Vector3(0.2, 0.62, 0.1), Color("d0d6e0"))


## Barrels, a pyramid of shot and sandbags against a wall.
static func _powder(b: DecorKit.Brush) -> void:
	for i in 3:
		b.cyl(Vector3(-1.4 + 0.95 * float(i % 2), 0.55 + 1.05 * float(i / 2), 0.1), 0.45, 1.05, Color("7a4e34"), Vector3.ZERO, 8)
		b.cyl(Vector3(-1.4 + 0.95 * float(i % 2), 0.85 + 1.05 * float(i / 2), 0.1), 0.48, 0.1, Color("c9a24a"), Vector3.ZERO, 8)
	for j in 6:
		var at: Vector3 = [Vector3(0.8, 0.24, 0), Vector3(1.3, 0.24, 0), Vector3(1.8, 0.24, 0), Vector3(1.05, 0.62, 0), Vector3(1.55, 0.62, 0), Vector3(1.3, 1.0, 0)][j]
		b.shape("rock", at + Vector3(0, 0, 0.3), Vector3.ONE * 0.5, Color("33363e"), Vector3.ZERO, false, 0)


## The castle town alight beyond the walls: fires on its terraces under leaning plumes of
## smoke, their glow on the haze.
static func _burning_town(k: DecorKit, b: DecorKit.Brush) -> void:
	var fires: Array = [[Vector3(74, 7.5, -44), 5.0], [Vector3(-88, 7.5, -52), 6.0], [Vector3(118, 7.5, -40), 5.5], [Vector3(-138, 7.5, -44), 5.0],
		[Vector3(92, 12.0, -96), 6.5], [Vector3(-70, 12.0, -100), 6.0], [Vector3(-124, 12.0, -120), 7.0], [Vector3(66, 12.0, -150), 6.5], [Vector3(-52, 17.0, -196), 8.0], [Vector3(112, 17.0, -200), 8.0]]
	for i in fires.size():
		if k.q == 0 and i % 2 == 1:
			continue
		var p: Vector3 = fires[i][0]
		var s: float = fires[i][1]
		for j in 3:
			_flame(b, p + Vector3((float(j) - 1.0) * s * 0.55, -1.0, k.rng.randf_range(-1.5, 1.5)), s * (0.75 if j == 1 else 0.5))
		b.shaft(p - Vector3(0, 2.0, 0), s * 1.2, s * 2.3, s * 3.2, Color("ff8a3a"), 0.4)
		# The plume: rolling lumps, dark and red below, pale and wide above, leaning east.
		for j in 7:
			var t := float(j) / 6.0
			var at := p + Vector3(t * t * s * 3.4 + k.rng.randf_range(-0.4, 0.4) * s, s * (0.9 + 4.6 * t), k.rng.randf_range(-0.4, 0.4) * s)
			var tone := Color("6a4a48").lerp(Color("8d8a98"), minf(t * 1.8, 1.0)).lerp(Color("b9bccb"), t * t)
			b.shape("rock", at, Vector3(1.5, 1.2, 1.4) * s * (0.6 + 0.85 * t), tone, Vector3(k.rng.randf() * 60.0, k.rng.randf() * 180.0, 0), false, 0)


# ---------------------------------------------------------------------------
# The guild halls
# ---------------------------------------------------------------------------

const GILT := Color("e8bc4a")


## A guild's hall in state: chandeliers down the aisle, swags of its colour from column to
## column, tapestries and crossed arms on the walls, suits of armour and braziers by the
## dais, firelight on the boards. All of it off the aisle, the mates' spots and the signs.
static func _hall(k: DecorKit) -> void:
	var g := GuildHallData.guild_of(StringName(k.zone.get("zone_id")))
	var color: Color = WorldPlayers.GUILD_COLORS.get(g, Color.WHITE)
	var tone := GuildHall.deep(g)
	_site(k, "HallHangings", func(b): _hall_hangings(k, b, color, tone), 0.0)
	await k.pace()
	_site(k, "HallState", func(b): _hall_state(k, b, color, tone), 0.0)


static func _hall_hangings(k: DecorKit, b: DecorKit.Brush, color: Color, tone: Color) -> void:
	for z in [-12.0, 0.0, 12.0]:
		_chandelier(b, Vector3(0, 6.05, z), tone)
		b.pool(Vector3(0, 0.12, z), 4.4, Color("ffc878"), 0.26, 20)
	# Swags of cloth from column to column along the aisle, a rosette on every column.
	for x in [-9.0, 9.0]:
		var inward := -signf(x)
		for i in 4:
			var z0 := -16.0 + 8.0 * float(i)
			for layer in 2:
				var points: Array = []
				for j in 9:
					var t := float(j) / 8.0
					points.append(Vector3(x + inward * (0.5 + 0.08 * layer), 6.35 - (0.5 + 0.55 * layer) * sin(t * PI) - 0.16 * layer, z0 + 8.0 * t))
				b.limb(points, 0.17 - 0.05 * layer, 0.17 - 0.05 * layer, color if layer == 0 else tone, false, 5)
		for z in [-16.0, -8.0, 0.0, 8.0, 16.0]:
			var at := Vector3(x, 0, z)
			b.cyl(at + Vector3(0, 1.0, 0), 0.47, 0.2, GILT, Vector3.ZERO, 8)
			b.cyl(at + Vector3(0, 0.62, 0), 0.5, 0.5, tone, Vector3.ZERO, 8)
			b.cyl(at + Vector3(0, 5.9, 0), 0.48, 0.26, GILT, Vector3.ZERO, 8)
			b.cyl(at + Vector3(inward * 0.5, 6.35, 0), 0.34, 0.16, GILT, Vector3(0, 0, 90), 10)
			b.cyl(at + Vector3(inward * 0.58, 6.35, 0), 0.22, 0.16, color, Vector3(0, 0, 90), 10)
			b.pool(at + Vector3(inward * 1.5, 0.1, 0.9), 2.6, Color("ffc070"), 0.26, 12)
	# Long tapestries between the posts of the north wall and along the free walls.
	for x in [-15.0, -9.6, 9.6, 15.0]:
		_tapestry(b, Vector3(x, 3.75, -GuildHall.HALF_D + 0.5), 0.0, color, tone)
	for z in [3.0, 9.0]:
		_tapestry(b, Vector3(GuildHall.HALF_W - 0.6, 2.75, z), -90.0, color, tone, 3.0)
	for z in [3.0]:
		_tapestry(b, Vector3(-GuildHall.HALF_W + 0.6, 2.75, z), 90.0, color, tone, 3.0)
	# Sunlight through the high windows, slanting to the floor.
	for z in [-15.0, -9.0, -3.0, 3.0, 9.0, 15.0]:
		b.pool(Vector3(-13.6, 0.1, z + 0.4), 1.9, Color("fff0c8"), 0.2, 8)
		b.pool(Vector3(13.6, 0.1, z + 0.4), 1.9, Color("fff0c8"), 0.2, 8)


## A gilt wheel of candles on chains, a lower ring and a tassel under it.
static func _chandelier(b: DecorKit.Brush, p: Vector3, tone: Color) -> void:
	b.cyl(p + Vector3(0, 0.7, 0), 0.06, 1.0, Color("3a3034"), Vector3.ZERO, 5)
	b.ring(p, 1.75, 0.16, GILT)
	b.ring(p + Vector3(0, -0.1, 0), 1.75, 0.1, tone)
	b.ring(p + Vector3(0, -0.34, 0), 0.85, 0.12, GILT)
	b.shape("rock", p + Vector3(0, -0.4, 0), Vector3(0.5, 0.5, 0.5), GILT)
	b.cone(p + Vector3(0, -0.8, 0), 0.14, 0.4, tone, Vector3(180, 0, 0))
	for i in 4:
		b.box(p, Vector3(3.5, 0.07, 0.07), GILT.darkened(0.15), Vector3(0, 45.0 * float(i), 0))
	for i in 10:
		var a := TAU * float(i) / 10.0
		var at := p + Vector3(cos(a) * 1.75, 0, sin(a) * 1.75)
		b.cyl(at + Vector3(0, 0.14, 0), 0.13, 0.1, GILT, Vector3.ZERO, 6)
		b.cyl(at + Vector3(0, 0.32, 0), 0.07, 0.3, Color("fff4dc"), Vector3.ZERO, 5)
		b.shape("crystal", at + Vector3(0, 0.6, 0), Vector3(0.17, 0.34, 0.17), Color("ffd070"), Vector3.ZERO, true)
		if i % 2 == 0:
			b.limb([at, p + Vector3(0, 0.95, 0)], 0.022, 0.022, Color("3a3034"), false, 3)
	b.shaft(p + Vector3(0, -5.9, 0), 3.0, 1.6, 5.8, Color("ffd690"), 0.07, 12)


## A long hanging on a gilt rod: the guild's deep tone in a border of its colour, a gold
## diamond crest, a pointed foot with tassels.
static func _tapestry(b: DecorKit.Brush, p: Vector3, yaw: float, color: Color, tone: Color, h := 4.2) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), p)
	b.limb([Vector3(-1.35, h * 0.5, 0.08), Vector3(1.35, h * 0.5, 0.08)], 0.07, 0.07, GILT, false, 6)
	for s in [-1.0, 1.0]:
		b.shape("rock", Vector3(s * 1.42, h * 0.5, 0.08), Vector3.ONE * 0.24, GILT)
	_slab(b, Vector3(0, 0, 0), Vector3(2.2, h, 0.05), color)
	_slab(b, Vector3(0, 0.04, 0.02), Vector3(1.86, h - 0.2, 0.05), tone)
	_slab(b, Vector3(0, -h * 0.5, 0.0), Vector3(1.55, 1.55, 0.045), color, Vector3(0, 0, 45))
	_slab(b, Vector3(0, -h * 0.5 + 0.06, 0.02), Vector3(1.3, 1.3, 0.045), tone, Vector3(0, 0, 45))
	_slab(b, Vector3(0, h * 0.14, 0.05), Vector3(1.0, 1.0, 0.05), GILT, Vector3(0, 0, 45))
	_slab(b, Vector3(0, h * 0.14, 0.07), Vector3(0.78, 0.78, 0.05), tone.darkened(0.25), Vector3(0, 0, 45))
	_slab(b, Vector3(0, h * 0.14, 0.09), Vector3(0.36, 0.36, 0.05), color, Vector3(0, 0, 45))
	for s in [-1.0, 1.0]:
		_slab(b, Vector3(s * 0.62, h * 0.14, 0.05), Vector3(0.1, h * 0.62, 0.04), color)
	_slab(b, Vector3(0, -h * 0.24, 0.05), Vector3(1.86, 0.12, 0.05), GILT)
	b.cone(Vector3(0, -h * 0.5 - 1.2, 0), 0.12, 0.4, GILT)
	b.xform = was


static func _hall_state(k: DecorKit, b: DecorKit.Brush, color: Color, tone: Color) -> void:
	# Braziers and suits of armour either side of the dais.
	for s in [-1.0, 1.0]:
		_fire_basket(b, Vector3(s * 6.7, 0, -20.4), 1.15)
		_armour(b, Vector3(s * 8.6, 0, -22.2), color, tone)
		_armour(b, Vector3(s * 12.2, 0, -22.2), color, tone)
		# Flower urns by the door.
		_pot(k, b, Vector3(s * 5.0, 0, 22.4), false)
	# Crossed swords over a shield, high on the walls.
	for spec in [[Vector3(-GuildHall.HALF_W + 0.5, 2.9, 6.6), 90.0], [Vector3(GuildHall.HALF_W - 0.5, 2.9, 6.0), -90.0], [Vector3(GuildHall.HALF_W - 0.5, 2.9, 0.4), -90.0], [Vector3(-GuildHall.HALF_W + 0.5, 2.9, 0.2), 90.0],
			[Vector3(-12.3, 3.2, GuildHall.HALF_D - 0.5), 180.0], [Vector3(12.3, 3.2, GuildHall.HALF_D - 0.5), 180.0]]:
		_trophy_arms(b, spec[0], spec[1], color, tone)
	# Runners down both side aisles, bordered in gold.
	for x in [-13.4, 13.4]:
		_slab(b, Vector3(x, 0.05, -10.0), Vector3(2.4, 0.03, 17.0), GILT)
		_slab(b, Vector3(x, 0.06, -10.0), Vector3(2.16, 0.03, 16.76), tone)
		for i in 7:
			_slab(b, Vector3(x, 0.07, -17.2 + 2.4 * float(i)), Vector3(0.7, 0.03, 0.7), color, Vector3(0, 45, 0))
	# Gold edging on the dais, a low rail of lanterns before it.
	b.box(GuildHall.DAIS + Vector3(0, 0.46, 2.2), Vector3(11.1, 0.1, 0.12), GILT)
	for x in [-5.3, 5.3]:
		b.box(GuildHall.DAIS + Vector3(x, 0.9, 1.9), Vector3(0.3, 0.8, 0.3), JapanKit.WOOD_DARK)
		b.box(GuildHall.DAIS + Vector3(x, 1.5, 1.9), Vector3(0.36, 0.5, 0.36), Color("ffd890"), Vector3.ZERO, true)
		b.roof(GuildHall.DAIS + Vector3(x, 1.86, 1.9), 0.7, 0.7, 0.24, JapanKit.TILE_DARK, 0.0)
	b.pool(GuildHall.DAIS + Vector3(0, 0.6, 0.3), 4.6, Color("ffcf80"), 0.3, 18)


## A suit of armour on its stand: lacquered plates in the guild's tones, gold crescent horns.
static func _armour(b: DecorKit.Brush, p: Vector3, color: Color, tone: Color) -> void:
	b.xform = Transform3D(Basis(), p)
	b.box(Vector3(0, 0.2, 0), Vector3(1.3, 0.4, 1.0), JapanKit.WOOD_DARK)
	b.box(Vector3(0, 0.42, 0), Vector3(1.4, 0.06, 1.1), GILT)
	b.cyl(Vector3(0, 0.8, 0), 0.07, 0.8, JapanKit.WOOD_DARK, Vector3.ZERO, 5)
	for i in 3:
		# The skirt of plates, then the breast.
		b.shape("taper", Vector3(0, 0.86 + 0.17 * float(i), 0), Vector3(1.16 - 0.13 * float(i), 0.22, 0.86 - 0.1 * float(i)), color if i % 2 else tone, Vector3.ZERO, false, 0)
	b.shape("rock", Vector3(0, 1.58, 0), Vector3(1.0, 0.86, 0.72), tone, Vector3.ZERO, false, 0)
	_slab(b, Vector3(0, 1.66, 0.33), Vector3(0.6, 0.34, 0.1), color)
	_slab(b, Vector3(0, 1.36, 0.33), Vector3(0.66, 0.08, 0.1), GILT)
	for s in [-1.0, 1.0]:
		for i in 3:
			_slab(b, Vector3(s * (0.62 + 0.03 * float(i)), 1.8 - 0.2 * float(i), 0), Vector3(0.12, 0.2, 0.56), color if i % 2 == 0 else tone, Vector3(0, 0, s * 14.0))
		b.limb([Vector3(s * 0.1, 2.5, 0.28), Vector3(s * 0.36, 2.72, 0.3), Vector3(s * 0.46, 3.08, 0.24)], 0.07, 0.015, GILT, false, 5)
	b.shape("rock", Vector3(0, 2.14, 0.03), Vector3(0.44, 0.42, 0.44), Color("2a2226"), Vector3.ZERO, false, 0)
	b.shape("dome", Vector3(0, 2.24, 0), Vector3(0.7, 0.7, 0.74), tone.darkened(0.2), Vector3.ZERO, false, 0)
	b.shape("taper", Vector3(0, 2.22, -0.04), Vector3(1.0, 0.24, 0.96), color, Vector3.ZERO, false, 0)
	b.shape("rock", Vector3(0, 2.44, 0.33), Vector3.ONE * 0.18, GILT)
	b.xform = Transform3D.IDENTITY


## Two crossed swords over a round shield, hung on a wall facing `yaw`.
static func _trophy_arms(b: DecorKit.Brush, p: Vector3, yaw: float, color: Color, tone: Color) -> void:
	b.xform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), p)
	for s in [-1.0, 1.0]:
		var dir := Vector3(s * 0.7, 0.72, 0)
		b.limb([dir * -0.5 + Vector3(0, 0, 0.1), dir * 1.55 + Vector3(0, 0, 0.1)], 0.09, 0.05, Color("d4dae6"), false, 4)
		b.box(dir * -0.55 + Vector3(0, 0, 0.1), Vector3(0.5, 0.1, 0.14), GILT, Vector3(0, 0, -s * 44.0))
		b.limb([dir * -0.6 + Vector3(0, 0, 0.1), dir * -1.0 + Vector3(0, 0, 0.1)], 0.06, 0.06, Color("5a3524"), false, 5)
	b.cyl(Vector3(0, 0.12, 0.14), 0.72, 0.1, GILT, Vector3(90, 0, 0), 14)
	b.cyl(Vector3(0, 0.12, 0.2), 0.6, 0.1, tone, Vector3(90, 0, 0), 14)
	_slab(b, Vector3(0, 0.12, 0.27), Vector3(0.5, 0.5, 0.05), color, Vector3(0, 0, 45))
	b.xform = Transform3D.IDENTITY
