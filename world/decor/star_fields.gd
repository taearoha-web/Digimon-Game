extends RefCounted
## The decorations of the four star fields: the sacred forest at sunrise (dawn_forest), the
## valley of blue, teal and rose crystal (crystal_valley), the gold and marble city over the
## clouds (sky_citadel) and the castle under the black sun (eclipse_realm).
##
## Each map is dressed the same way, in its own stuff: a paved way with borders, lamps and
## arches; a scene round each of the five camps that tells who lives there; an inlaid court
## for the boss; gates at both portals; and a colossal landmark or two past the rim. `c` is
## the map at hand: the kit, the region's layout and the samples of its ways.

const UP := Vector3.UP
## Nothing on the floor of a camp or a court rises above this: the attack marks lie at 0.04.

# Dawn forest.
const MOSS := Color("5c9440")
const LEAF := Color("7cb84a")
const GOLDLEAF := Color("f3c04a")
const BLUSH := Color("f27a9e")
const IVORY := Color("cdba8a")
const BARK := Color("7a5236")
const SEED := Color("ffdc7e")
# Crystal valley.
const ICE := Color("bfe6f2")
const TEAL := Color("35b9bd")
const AZURE := Color("5b93ea")
const ROSE := Color("ec86bb")
const SLATE := Color("5a7192")
const SILVER := Color("a9b8cc")
# Sky citadel.
const MARBLE := Color("ece2ca")
const MARBLE_DIM := Color("cdbf9f")
const GOLD := Color("dda63a")
const LAPIS := Color("3565b0")
const SKYBLUE := Color("8fc8ea")
const GARDEN := Color("5da355")
# Eclipse realm.
const OBSIDIAN := Color("2f2846")
const DUSK := Color("5d5080")
const PLUM := Color("8a77a8")
const CRIMSON := Color("d0304c")
const EMBER := Color("ff9a4a")
const MOON := Color("c3c8f6")
const BRASS := Color("d9a24c")


static func build(k: DecorKit) -> void:
	var c := _context(k)
	match k.zone_id:
		&"dawn_forest": await _dawn(c)
		&"crystal_valley": await _valley(c)
		&"sky_citadel": await _citadel(c)
		&"eclipse_realm": await _eclipse(c)


# ---------------------------------------------------------------------------
# Finding places
# ---------------------------------------------------------------------------

static func _context(k: DecorKit) -> Dictionary:
	var info := StarRegionArt.layout(k.zone_id)
	var ways: Array = []
	for path in info.paths:
		var way: Array = []
		for i in path.size() - 1:
			var steps := maxi(1, int(round((path[i] as Vector2).distance_to(path[i + 1]))))
			for s in steps + (1 if i == path.size() - 2 else 0):
				way.append((path[i] as Vector2).lerp(path[i + 1], float(s) / steps))
		# [place, heading], a metre apart, the heading eased through the bends.
		var samples: Array = []
		for i in way.size():
			samples.append([way[i], ((way[mini(i + 2, way.size() - 1)] as Vector2) - way[maxi(i - 2, 0)]).normalized()])
		ways.append(samples)
	var solid: Array[Vector3] = []
	var body := k.zone.get_node_or_null("StarRegionArt/StarSceneryCollision")
	if body:
		for shape in body.get_children():
			solid.append(Vector3(shape.position.x, shape.position.z, (shape.shape as CylinderShape3D).radius + 0.8))
	var base := k.blocked.size()
	for s in solid:
		k.claim(s.x, s.y, s.z)
	return {"k": k, "base": base, "info": info, "ways": ways, "solid": solid, "rng": k.rng,
		"boss": Vector2(info.boss_pos.x, info.boss_pos.z), "spawn": Vector2(info.spawn.x, info.spawn.z), "exit": Vector2(info.exit.x, info.exit.z)}


## In the region's rivers, lakes and pools?
static func _wet(c: Dictionary, p: Vector2, r: float) -> bool:
	if c.get("on_ice", false):
		return false
	match c.k.zone_id:
		&"dawn_forest":
			var river := [PackedVector2Array([Vector2(-28, -46), Vector2(-26, -41), Vector2(-23, -36), Vector2(-22, -27), Vector2(-25, -15), Vector2(-16, -3), Vector2(-13, 9), Vector2(-16, 25), Vector2(-7, 43), Vector2(0, 59)])]
			return StarRegionArt._path_distance(p, river) < 1.7 + r or ((p - Vector2(-26, -41)) / Vector2(8.6 + r, 6.4 + r)).length() < 1.0
		&"crystal_valley":
			return ((p - Vector2(-1, 30)) / Vector2(14.6 + r, 8.6 + r)).length() < 1.0 or ((p - Vector2(30, -28)) / Vector2(11.6 + r, 8.6 + r)).length() < 1.0 \
				or StarRegionArt._path_distance(p, [PackedVector2Array([Vector2(-56, -2), Vector2(-39, 3), Vector2(-27, 5), Vector2(-9, 18), Vector2(-1, 30), Vector2(7, 45), Vector2(18, 58)])]) < 1.3 + r
		&"sky_citadel":
			return ((Vector2(absf(p.x), p.y) - Vector2(9.5, -22)) / Vector2(3.7 + r, 7.6 + r)).length() < 1.0
		&"eclipse_realm":
			return ((p - Vector2(-5, -31)) / Vector2(10.6 + r, 6.6 + r)).length() < 1.0
	return false


## Clear for something `r` wide: `way` metres from the ways' middle, `camp` from the camps',
## and out of the boss's court, the portals, the water and the region's own trees.
static func _free(c: Dictionary, p: Vector2, r: float, way := 3.0, camp := 9.6, boss := 12.4) -> bool:
	if p.length() > 53.5 or p.length() < float(c.get("plaza", 0.0)) + r or StarRegionArt._path_distance(p, c.info.paths) < way + r or p.distance_to(c.boss) < boss + r \
			or p.distance_to(c.spawn) < 4.2 + r or p.distance_to(c.exit) < 2.6 + r or p.distance_to(c.spawn + c.spawn.normalized() * 3.5) < 2.6 + r \
			or p.distance_to(c.spawn + Vector2(3.5, -3.5)) < 2.2 + r or _wet(c, p, r):
		return false
	for at in c.info.camp_positions:
		if p.distance_to(at) < camp + r:
			return false
	for s in c.solid:
		if p.distance_to(Vector2(s.x, s.y)) < s.z + r * 0.6:
			return false
	return true


## Places along both edges of the ways, `off` metres from their middle, facing it.
static func _edges(c: Dictionary, every: int, off: float, wobble := 0.0, camp := 9.6, scale := Vector2(1, 1), claim := 0.0) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var k: DecorKit = c.k
	for way in c.ways:
		for i in range(every / 2, way.size(), every):
			for side in [-1.0, 1.0]:
				var t: Vector2 = way[i][1]
				var n: Vector2 = Vector2(-t.y, t.x) * side
				var p: Vector2 = way[i][0] + n * (off + k.rng.randf_range(-wobble, wobble)) + t * k.rng.randf_range(-wobble, wobble)
				var s := k.rng.randf_range(scale.x, scale.y)
				if not _free(c, p, 0.0, off - wobble - 0.35, camp) or claim > 0.0 and not _apart(c, p, claim):
					continue
				if claim > 0.0:
					k.claim(p.x, p.y, claim)
				out.append(Transform3D(Basis(UP, atan2(-n.x, -n.y)).scaled(Vector3.ONE * s), Vector3(p.x, 0, p.y)))
	return out


## Off the pieces already set (not off the ways' own circles, which are wider than they look).
static func _apart(c: Dictionary, p: Vector2, r: float) -> bool:
	var k: DecorKit = c.k
	for i in range(int(c.base), k.blocked.size()):
		if p.distance_to(Vector2(k.blocked[i].x, k.blocked[i].y)) < k.blocked[i].z + r:
			return false
	return true


## The ways' nearest places to `points`, turned so a piece's x lies across the way.
static func _across(c: Dictionary, points: Array) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for want in points:
		var best: Array = []
		for way in c.ways:
			for s in way:
				if best.is_empty() or (s[0] as Vector2).distance_to(want) < (best[0] as Vector2).distance_to(want):
					best = s
		out.append(Transform3D(Basis(UP, atan2(best[1].x, best[1].y)), Vector3(best[0].x, 0, best[0].y)))
	return out


## The angles of a ring round `centre` where a piece `r` wide stands clear.
static func _ring(c: Dictionary, centre: Vector2, radius: float, count: int, r := 0.8, turn := 0.0, way := 2.8, boss := 12.4) -> Array[float]:
	var out: Array[float] = []
	for i in count:
		var a := turn + TAU * float(i) / count
		if _free(c, centre + Vector2(cos(a), sin(a)) * radius, r, way, 8.8, boss):
			out.append(a)
	return out


## Loose clusters: `groups` spots, each with `each` places within `spread` metres.
static func _clusters(c: Dictionary, groups: int, each: int, spread: float, scale: Vector2, r := 0.5, way := 2.6, camp := 9.0) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	var k: DecorKit = c.k
	for g in groups:
		var heart := Vector2.INF
		for attempt in 12:
			var a := k.rng.randf() * TAU
			var d := sqrt(k.rng.randf()) * 50.0
			if _free(c, Vector2(cos(a), sin(a)) * d, 1.2, way, camp):
				heart = Vector2(cos(a), sin(a)) * d
				break
		if heart == Vector2.INF:
			continue
		for i in each:
			var a := k.rng.randf() * TAU
			var p := heart + Vector2(cos(a), sin(a)) * spread * sqrt(k.rng.randf())
			if _free(c, p, r, way, camp):
				out.append(k.put(Vector3(p.x, 0, p.y), k.rng.randf_range(scale.x, scale.y)))
	return out


# ---------------------------------------------------------------------------
# Flat inlays and small turns of the brush
# ---------------------------------------------------------------------------

## Triangles lying flat (three points each, clockwise from above).
static func _sheet(b: DecorKit.Brush, points: PackedVector3Array, color: Color, glow := false, kind := 3) -> void:
	if points.is_empty():
		return
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var normals := PackedVector3Array()
	normals.resize(points.size())
	normals.fill(UP)
	a[Mesh.ARRAY_VERTEX] = points
	a[Mesh.ARRAY_NORMAL] = normals
	a[Mesh.ARRAY_INDEX] = PackedInt32Array(range(points.size()))
	b.add(a, Transform3D.IDENTITY, color, glow, Callable(), kind)


## A flat ring (r0 0: a disc) or a part of one.
static func _plate(b: DecorKit.Brush, at: Vector3, r0: float, r1: float, color: Color, from := 0.0, to := TAU, sides := 32, glow := false, kind := 3) -> void:
	var v := PackedVector3Array()
	for i in sides:
		var a := lerpf(from, to, float(i) / sides)
		var e := lerpf(from, to, float(i + 1) / sides)
		var ua := Vector3(cos(a), 0, sin(a))
		var ue := Vector3(cos(e), 0, sin(e))
		v.append_array([at + ua * r1, at + ue * r1, at + ua * r0])
		if r0 > 0.0:
			v.append_array([at + ua * r0, at + ue * r1, at + ue * r0])
	_sheet(b, v, color, glow, kind)


## Flat rays round `at`: `count` kites from r0 to r1, `w` wide at `belly` of their length.
static func _rays(b: DecorKit.Brush, at: Vector3, count: int, r0: float, r1: float, w: float, color: Color, turn := 0.0, belly := 0.3, glow := false, kind := 0) -> void:
	var v := PackedVector3Array()
	for i in count:
		var a := turn + TAU * float(i) / count
		var u := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-u.z, 0, u.x) * w * 0.5
		var mid := u * lerpf(r0, r1, belly)
		v.append_array([at + u * r0, at + mid - side, at + mid + side, at + mid - side, at + u * r1, at + mid + side])
	_sheet(b, v, color, glow, kind)


## A line inlaid along both edges of every way, `off` from its middle and `w` wide.
static func _lines(c: Dictionary, b: DecorKit.Brush, off: float, w: float, y: float, color: Color, glow := false, dash := 0, court := 10.8, floors := []) -> void:
	var v := PackedVector3Array()
	for way in c.ways:
		for side in [-1.0, 1.0]:
			for i in way.size() - 1:
				if dash > 0 and i % dash == dash - 1:
					continue
				var corners: Array = []
				var skip := false
				for j in [i, i + 1]:
					var p: Vector2 = way[j][0]
					var t: Vector2 = way[j][1]
					var n: Vector2 = Vector2(-t.y, t.x) * side
					skip = skip or StarRegionArt._path_distance(p + n * off, c.info.paths) < off - 0.4 or p.distance_to(c.boss) < court or p.distance_to(c.exit) < 2.4 or p.length() < float(c.get("plaza", 0.0)) or not _outside_floors(c, p, floors) or _wet(c, p + n * off, 0.0)
					for o in [off - w * 0.5, off + w * 0.5]:
						corners.append(Vector3(p.x + n.x * o, y, p.y + n.y * o))
				if skip:
					continue
				if side > 0.0:
					v.append_array([corners[0], corners[2], corners[1], corners[1], corners[2], corners[3]])
				else:
					v.append_array([corners[0], corners[1], corners[2], corners[1], corners[3], corners[2]])
	_sheet(b, v, color, glow)


## Stones laid down the ways: `rows` across, one every metre, `keep` of them set. `holes` are
## the radii about the camps whose own floors take their place.
static func _paving(c: Dictionary, label: String, draw: Callable, tints: Array[Color], rows: int, gap: float, wobble: float, keep := 0.85, turned := true, scale := Vector2(0.8, 1.15), holes := []) -> void:
	var k: DecorKit = c.k
	var at: Array[Transform3D] = []
	var step := 1 if k.q > 0 else 2
	for w in c.ways.size():
		var way: Array = c.ways[w]
		for i in range(0, way.size(), step):
			for r in rows:
				if k.rng.randf() > keep:
					continue
				var t: Vector2 = way[i][1]
				var n: Vector2 = Vector2(-t.y, t.x)
				var p: Vector2 = way[i][0] + n * ((r - (rows - 1) * 0.5) * gap + k.rng.randf_range(-wobble, wobble)) + t * (k.rng.randf_range(-wobble, wobble) + (0.5 if r % 2 else 0.0))
				if p.distance_to(c.boss) < 11.0 or _wet(c, p, 0.0) or w > 0 and StarRegionArt._path_distance(p, c.info.paths.slice(0, w)) < rows * gap * 0.5:
					continue
				var inlaid := false
				for h in holes.size():
					inlaid = inlaid or p.distance_to(c.info.camp_positions[h]) < float(holes[h])
				if inlaid:
					continue
				at.append(Transform3D(Basis(UP, k.rng.randf() * TAU if turned else atan2(t.x, t.y)).scaled(Vector3(k.rng.randf_range(scale.x, scale.y), 1, k.rng.randf_range(scale.x, scale.y))), Vector3(p.x, 0, p.y)))
	_sow(c, label, draw, at, tints, 0.0)


## A flagstone: its worn face, and the darker rim it is set in.
static func _flag(b: DecorKit.Brush, sides: int, r: float, face: Color, rim: Color, turn := 0.0) -> void:
	_plate(b, Vector3(0, 0.014, 0), 0.0, r, rim, turn, TAU + turn, sides, false, 0)
	_plate(b, Vector3(0, 0.022, 0), 0.0, r * 0.86, face, turn, TAU + turn, sides, false, 0)


## A repeated piece of which few are set in all: one MultiMesh for the whole map.
static func _sow(c: Dictionary, label: String, draw: Callable, at: Array[Transform3D], tints: Array[Color] = [], view := 100.0) -> void:
	if at.is_empty():
		return
	var b := DecorKit.Brush.new()
	draw.call(b)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not tints.is_empty()
	mm.mesh = b.mesh()
	if label.ends_with("Arch") or label.ends_with("Gate"):
		DecorKit.see_through(mm.mesh)
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		if mm.use_colors:
			mm.set_instance_color(i, tints[i % tints.size()])
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if view > 0.0:
		node.visibility_range_end = view * GameSettings.view_scale()
	c.k.root.add_child(node)


## Turns the brush to a place on a ring round the piece's middle, facing it.
static func _on(b: DecorKit.Brush, a: float, r: float, s := 1.0, y := 0.0) -> void:
	b.xform = Transform3D(Basis(UP, -a - PI * 0.5).scaled(Vector3.ONE * s), Vector3(cos(a) * r, y, sin(a) * r))


static func _home(b: DecorKit.Brush) -> void:
	b.xform = Transform3D.IDENTITY


## A blossom of leaf petals lying open at `at`.
static func _bloom(b: DecorKit.Brush, at: Vector3, r: float, petals: int, color: Color, heart: Color, lift := 20.0, glow := false) -> void:
	for i in petals:
		b.leaf(at, r * 0.62, r, color if i % 2 == 0 else color.lightened(0.12), Vector3(-lift, 360.0 * i / petals, 0), glow)
	b.shape("crystal", at + Vector3(0, r * 0.08, 0), Vector3(r * 0.42, r * 0.26, r * 0.42), heart, Vector3.ZERO, false, 0)


## A small shrub or canopy tuft: faceted, two tones.
static func _bush(b: DecorKit.Brush, at: Vector3, size: float, color: Color) -> void:
	b.shape("rock", at + Vector3(0, size * 0.32, 0), Vector3(size, size * 0.8, size), color.darkened(0.12), Vector3.ZERO, false, 0)
	b.shape("rock", at + Vector3(size * 0.32, size * 0.42, size * 0.2), Vector3(size * 0.7, size * 0.62, size * 0.7), color, Vector3(0, 70, 0), false, 0)
	b.shape("rock", at + Vector3(-size * 0.28, size * 0.3, size * 0.28), Vector3(size * 0.62, size * 0.5, size * 0.62), color.lightened(0.1), Vector3(0, 160, 0), false, 0)


## Crystals leaning out of one foot: the tall one in the middle.
static func _cluster(b: DecorKit.Brush, at: Vector3, h: float, colors: Array, count := 6, lean := 24.0, slim := 0.17) -> void:
	b.crystal(at, h * slim, h, colors[0])
	for i in count - 1:
		var a := 360.0 * i / (count - 1) + 17.0
		var tall := h * (0.45 + 0.3 * absf(sin(i * 2.4)))
		var foot := Basis(UP, deg_to_rad(a)) * Vector3(0, 0, h * slim * 1.1)
		b.crystal(at + foot, tall * slim * 1.15, tall, colors[(i + 1) % colors.size()], Vector3(lean + 8.0 * sin(i * 1.7), a, 0))


## The gate at both portals: `draw` stands at the portal with its +z to the middle of the map.
static func _gates(c: Dictionary, draw: Callable) -> void:
	var back: Vector2 = c.spawn + c.spawn.normalized() * 3.5
	var at: Array[Transform3D] = []
	for p in [back, c.exit]:
		at.append(Transform3D(Basis(UP, atan2(-p.x, -p.y)), Vector3(p.x, 0, p.y)))
	_sow(c, "PortalGate", draw, at)


## A scene round camp `i`: `draw` gets the brush, whose origin is the camp's middle, and the
## angles that are clear for its ring.
static func _camp(c: Dictionary, i: int, label: String, count: int, r: float, wide: float, draw: Callable) -> void:
	var k: DecorKit = c.k
	var at: Vector2 = c.info.camp_positions[i]
	var ring: Array[float] = []
	for a in _ring(c, at, r, count if k.q > 0 else maxi(4, count / 2), wide, k.rng.randf() * 0.6):
		if _apart(c, at + Vector2(cos(a), sin(a)) * r, wide * 0.6):
			ring.append(a)
	for a in ring:
		k.claim(at.x + cos(a) * r, at.y + sin(a) * r, wide)
	k.site(label, Vector3(at.x, 0, at.y), 0.0, func(b: DecorKit.Brush) -> void: draw.call(b, ring), 130.0)
	await k.pace()


# ---------------------------------------------------------------------------
# dawn_forest: the sacred forest at sunrise
# ---------------------------------------------------------------------------

static func _dawn(c: Dictionary) -> void:
	var k: DecorKit = c.k
	k.site("WorldTree", Vector3(9, 0, -76), 0.0, func(b: DecorKit.Brush) -> void: _world_tree(k, b), 0.0)
	await k.pace()
	k.site("DawnFalls", Vector3(-29, 0, -58), 0.12, func(b: DecorKit.Brush) -> void: _dawn_falls(k, b), 0.0)
	await k.pace()
	# Ancient giants stand all round the rim, but for the north where the world-tree is.
	var giants: Array[Transform3D] = []
	for t in k.rim(14 if k.q > 0 else 7, 13.0, 0.3, 0.5):
		if t.origin.z > -38.0:
			giants.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(0.8, 1.25)))
	k.scatter("ForestGiant", _forest_giant, giants, [Color.WHITE, Color("fff0c8"), Color("e8f6d8")], 0.0, 130.0)
	await k.pace()

	_paving(c, "ForestStone", func(b: DecorKit.Brush) -> void: _flag(b, 6, 0.54, Color("c9b483"), Color("8f8a58")),
		[Color.WHITE, Color("e6d2a4"), Color("cfd0a4"), Color("ffe6c4"), Color("d8c4a4")], 5, 0.98, 0.14, 0.86, true, Vector2(0.8, 1.15), [4.6, 7.6, 0, 7.4, 6.2])
	await k.pace()
	var arches := _across(c, [Vector2(-36, 23), Vector2(-15.5, 11.5), Vector2(21, -5.5)])
	_sow(c, "ElvenArch", _elven_arch, arches)
	for a in arches:
		for side in [-1.0, 1.0]:
			var foot := a * Vector3(side * 4.2, 0, 0)
			k.claim(foot.x, foot.z, 1.2)
	_gates(c, _dawn_gate)
	_sow(c, "SeedLamp", _seed_lamp, _edges(c, 11, 3.7, 0.0, 9.4, Vector2(1.0, 1.15), 1.0))
	await k.pace()
	var tints: Array[Color] = [Color.WHITE, Color("ffd8e2"), Color("ffeab0"), Color("ecd6ff")]
	var beds := _edges(c, 3 if k.q > 0 else 6, 4.7, 0.6, 9.8, Vector2(0.75, 1.2))
	beds.append_array(_clusters(c, k.n(8), 5, 3.2, Vector2(0.8, 1.35), 0.8))
	_sow(c, "FlowerCarpet", _flower_carpet, beds, tints, 0.0)
	_sow(c, "MossTuft", _moss_tuft, _clusters(c, k.n(34), 6, 5.0, Vector2(0.8, 1.6), 0.2, 2.4, 3.0), [Color.WHITE, Color("e6f0b0"), Color("c8e8b8")])
	var glades: Array[Transform3D] = []
	for p in k.spots(k.n(9), 2.0, 6.0, 49.0):
		if not _wet(c, Vector2(p.x, p.z), 1.8):
			glades.append(k.put(p, k.rng.randf_range(0.85, 1.25)))
	_sow(c, "Glade", _glade, glades)
	await k.pace()

	await _camp(c, 0, "PetalShore", 11, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _petal_camp(k, b, ring))
	await _camp(c, 1, "LeafSpirits", 10, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _leaf_camp(k, b, ring))
	await _camp(c, 2, "BatHollow", 10, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _bat_camp(k, b, ring))
	await _camp(c, 3, "HoneyGarden", 11, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _bee_camp(k, b, ring))
	await _camp(c, 4, "BunnyDojo", 11, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _bunny_camp(k, b, ring))
	k.site("DragonCourt", Vector3(c.boss.x, 0, c.boss.y), 0.0, func(b: DecorKit.Brush) -> void: _dragon_court(c, b), 130.0)


static func _world_tree(k: DecorKit, b: DecorKit.Brush) -> void:
	# The rising sun behind it.
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-26, 26, -58))
	b.pool(Vector3.ZERO, 62.0, Color("ffb45e"), 0.55, 28)
	b.pool(Vector3(0, 1, 0), 26.0, Color("fff0b8"), 0.75, 24)
	_home(b)
	# Five stems wound into one trunk, on roots like hills.
	for i in 5:
		var a := TAU * i / 5.0
		var points: Array = []
		for j in 8:
			var t := j / 7.0
			var turn := a + t * 2.3
			points.append(Vector3(cos(turn) * lerpf(6.6, 2.0, pow(t, 0.6)), t * 34.0, sin(turn) * lerpf(5.6, 1.8, pow(t, 0.6))))
		b.limb(points, 3.6, 1.7, BARK.lightened(0.05 * i), false, 8, 1)
	for i in 11:
		var a := TAU * i / 11.0 + 0.2
		var u := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-u.z, 0, u.x)
		var l := 13.0 + 6.0 * absf(sin(i * 2.1))
		b.limb([u * 3.0 + UP * 7.0, u * 7.0 + UP * 3.4, u * l * 0.7 + side * 2.0 + UP * 2.2, u * l + UP * -0.6], 2.3, 0.4, BARK.darkened(0.06), false, 7, 1)
	# The door in its foot, and the lit steps to it.
	for i in 5:
		b.box(Vector3(0, 0.35 + i * 0.5, 13.6 - i * 1.5), Vector3(9.5 - i * 0.9, 0.7, 2.4), IVORY.darkened(0.04 * (i % 2)))
	b.limb([Vector3(-3.4, 2.4, 7.6), Vector3(-3.2, 7.5, 7.4), Vector3(0, 11.6, 6.8), Vector3(3.2, 7.5, 7.4), Vector3(3.4, 2.4, 7.6)], 0.8, 0.8, GOLDLEAF.darkened(0.12), false, 6)
	b.shape("dome", Vector3(0, 2.4, 6.4), Vector3(6.0, 8.2, 2.0), Color("fff0b0"), Vector3.ZERO, true)
	# Boughs, then the canopy: shade below, gold and blossom where the sun strikes.
	var tips: Array = []
	for i in 10:
		var a := TAU * i / 10.0 + 0.15
		var u := Vector3(cos(a), 0, sin(a) * 0.8)
		var reach := 17.0 + 6.0 * sin(i * 1.9)
		var tip := u * reach + UP * (39.0 + 4.0 * sin(i * 2.7))
		b.limb([u * 1.5 + UP * 28.0, u * reach * 0.45 + UP * 33.0, tip], 1.5, 0.45, BARK, false, 6, 1)
		tips.append(tip)
	var gold := [Color("b7bf45"), Color("e2b845"), GOLDLEAF, Color("f7a7a0")]
	for i in tips.size():
		var p: Vector3 = tips[i]
		b.ball(p + UP * 0.6, Vector3(15, 7.0, 13), Color("7d9c3e"))
		b.ball(p + Vector3(0, 3.6, 0), Vector3(12.5, 6.4, 11), gold[i % 3])
		b.ball(p * Vector3(0.62, 1, 0.62) + Vector3(0, 8.6, 0), Vector3(13, 7.5, 12), gold[(i + 1) % 4])
	b.ball(Vector3(0, 46, 0), Vector3(24, 12, 20), Color("a8b742"))
	b.ball(Vector3(1, 54.5, 0), Vector3(16, 9, 14), GOLDLEAF)
	b.ball(Vector3(-5, 52, 3), Vector3(11, 7, 10), Color("ffd977"))
	# Seeds of light hang from it, and the sun falls through.
	for i in 16:
		var a := TAU * i / 16.0
		var r := 11.0 + 9.0 * absf(sin(i * 1.3))
		var top := 36.0 + 2.0 * sin(i * 2.0)
		var drop := 6.0 + 7.0 * absf(sin(i * 2.9))
		b.cyl(Vector3(cos(a) * r, top - drop * 0.5, sin(a) * r), 0.09, drop, Color("8a9a4a"), Vector3.ZERO, 4)
		b.shape("crystal", Vector3(cos(a) * r, top - drop - 0.7, sin(a) * r), Vector3(1.1, 2.0, 1.1), Color(SEED, 0.6), Vector3(180, 0, 0), true)
	for i in (7 if k.q > 0 else 3):
		b.xform = Transform3D(Basis(Vector3.BACK, -0.35), Vector3(-24.0 + i * 8.5, -3.0, 9.0 + 5.0 * sin(i * 2.2)))
		b.shaft(Vector3.ZERO, 3.2 + sin(i * 1.7), 1.2, 52.0, Color("ffd98a"), 0.2)
	_home(b)


static func _dawn_falls(k: DecorKit, b: DecorKit.Brush) -> void:
	# Three mossy terraces, a fall from each to the next, and an elven bridge over the lip.
	var stone := Color("8a9484")
	for tier in 3:
		var y := 8.0 + tier * 8.0
		var z := -2.0 - tier * 7.0
		for i in 7:
			var x := (i - 3) * 6.4 + sin(i * 2.3 + tier) * 1.2
			if absf(x) < 3.6:
				x = 3.6 * signf(x + 0.01)
			var h := y + (absf(i - 3.0) * 0.9 if tier < 2 else -absf(i - 3.0) * 1.2) + sin(i * 1.7 + tier * 2.0) * 1.3
			b.rock(Vector3(x, h * 0.5 - 0.6, z - absf(x) * 0.12), Vector3(8.6, h * 1.12, 9.4), stone.lightened(0.05 * ((i + tier) % 3)), Vector3(0, i * 47 + tier * 30, 0))
			b.shape("rock", Vector3(x, h * 1.0 - 0.7, z - absf(x) * 0.12), Vector3(7.8, 2.4, 8.2), MOSS.lightened(0.08 * ((i + tier) % 3)), Vector3(0, i * 60, 0), false, 0)
		b.box(Vector3(0, y * 0.5 - 0.5, z - 1.6), Vector3(9, y - 0.6, 6.0), stone.darkened(0.15))
	var water := Color("7fd4de")
	for tier in 3:
		var y := 7.6 + tier * 8.0
		var z := 1.6 - tier * 7.0
		b.flow([Vector3(0, y, z - 6.0), Vector3(0, y, z - 0.6), Vector3(0, y - 1.2, z + 0.5), Vector3(0, y - 8.0 if tier else 0.1, z + 1.3)], 6.0 - tier * 0.9, water, 0.55)
		if k.q > 0:
			b.pool(Vector3(0, y - 7.4 if tier else 0.35, z + 2.4), 5.2, Color("e8fbff"), 0.55, 12)
	b.limb([Vector3(-8.5, 25.0, -13), Vector3(-4, 28.6, -12.6), Vector3(0, 29.6, -12.4), Vector3(4, 28.6, -12.6), Vector3(8.5, 25.0, -13)], 0.8, 0.8, IVORY, false, 6)
	for i in 7:
		b.cyl(Vector3((i - 3) * 2.1, 30.0 - absf(i - 3.0) * 0.55, -12.4), 0.16, 1.8, GOLDLEAF, Vector3.ZERO, 5)
	for side in [-1.0, 1.0]:
		b.rock(Vector3(side * 5.6, 0.4, 7.6), Vector3(3.4, 1.7, 2.8), stone, Vector3(0, 40 * side, 0))
		b.shape("rock", Vector3(side * 5.4, 1.1, 7.5), Vector3(2.8, 0.7, 2.3), LEAF, Vector3.ZERO, false, 0)


static func _forest_giant(b: DecorKit.Brush) -> void:
	b.limb([Vector3(0, -0.5, 0), Vector3(0.7, 5, 0.2), Vector3(-0.3, 11, 0), Vector3(0.5, 16.5, 0.3)], 1.9, 0.8, BARK, false, 7, 1)
	for i in 5:
		var u := Vector3(cos(i * 1.257), 0, sin(i * 1.257))
		b.limb([u * 0.6 + UP * 2.6, u * 2.4 + UP * 0.7, u * 4.2 - UP * 0.4], 0.8, 0.16, BARK.darkened(0.08), false, 5, 1)
		b.limb([UP * 10.5 + u * 0.3, u * 3.6 + UP * 13.0, u * 5.2 + UP * 15.6], 0.5, 0.18, BARK, false, 4, 1)
		b.shape("rock", u * 5.0 + UP * (16.4 + 0.8 * sin(i * 2.0)), Vector3(8.0, 4.6, 7.2), MOSS.darkened(0.05 * (i % 2)), Vector3(0, i * 50, 0), false, 0)
		b.shape("rock", u * 3.6 + UP * (19.2 + 0.7 * sin(i * 3.0)), Vector3(6.4, 3.8, 6.0), LEAF.lerp(GOLDLEAF, 0.25 * (i % 3)), Vector3(0, i * 80, 0), false, 0)
	b.shape("rock", Vector3(0, 21.4, 0), Vector3(8.6, 4.6, 8.0), Color("c9c552"), Vector3.ZERO, false, 0)


## Two living stems on ivory feet, meeting over the way with a seed lamp at the crown.
static func _elven_arch(b: DecorKit.Brush) -> void:
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 4.2, 0.22, 0), Vector3(1.3, 0.44, 1.3), Color("9a9a78"), Vector3(0, 45, 0))
		b.cyl(Vector3(side * 4.2, 0.85, 0), 0.46, 0.9, IVORY, Vector3.ZERO, 8)
		b.cyl(Vector3(side * 4.2, 1.35, 0), 0.54, 0.14, GOLDLEAF.darkened(0.08), Vector3.ZERO, 8)
		b.limb([Vector3(side * 4.2, 1.3, 0.1), Vector3(side * 4.35, 3.2, 0.2), Vector3(side * 3.4, 5.0, 0), Vector3(side * 1.6, 6.1, -0.15), Vector3(side * -0.7, 6.5, 0)], 0.3, 0.1, BARK, false, 6, 1)
		b.limb([Vector3(side * 4.2, 1.3, -0.15), Vector3(side * 3.8, 3.0, -0.25), Vector3(side * 3.7, 4.6, 0.2), Vector3(side * 2.2, 5.7, 0.25), Vector3(side * 0.6, 5.9, 0)], 0.2, 0.08, BARK.lightened(0.1), false, 5, 1)
		_bush(b, Vector3(side * 3.75, 4.7, 0), 1.25, LEAF)
		_bush(b, Vector3(side * 2.1, 5.95, 0), 0.95, Color("b9c64c"))
		_bush(b, Vector3(side * 4.7, 0.0, 0.5), 0.9, MOSS)
		_bloom(b, Vector3(side * 3.9, 5.1, 0.75), 0.42, 5, BLUSH, SEED, 35.0)
		_bloom(b, Vector3(side * 4.75, 0.72, 0.75), 0.34, 5, BLUSH, SEED, 30.0)
	b.cyl(Vector3(0, 5.6, 0), 0.03, 0.9, BARK, Vector3.ZERO, 4)
	b.shape("crystal", Vector3(0, 4.9, 0), Vector3(0.42, 0.8, 0.42), Color(SEED, 0.6), Vector3(180, 0, 0), true)


static func _dawn_gate(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.02, 0), 1.5, 2.9, IVORY, 0, TAU, 20)
	_rays(b, Vector3(0, 0.028, 0), 12, 1.6, 2.8, 0.42, MOSS.darkened(0.1))
	for side in [-1.0, 1.0]:
		b.cyl(Vector3(side * 2.5, 0.4, -0.9), 0.5, 0.8, IVORY, Vector3.ZERO, 8)
		b.cyl(Vector3(side * 2.5, 0.85, -0.9), 0.58, 0.14, GOLDLEAF.darkened(0.08), Vector3.ZERO, 8)
		b.limb([Vector3(side * 2.5, 0.8, -0.9), Vector3(side * 3.0, 2.4, -1.0), Vector3(side * 2.4, 4.1, -1.1), Vector3(side * 0.5, 5.2, -1.1), Vector3(side * -0.6, 4.7, -1.0)], 0.3, 0.07, BARK, false, 6, 1)
		_bush(b, Vector3(side * 2.4, 3.9, -1.1), 1.2, LEAF)
		_bush(b, Vector3(side * 1.0, 4.9, -1.1), 0.9, Color("b9c64c"))
		_bloom(b, Vector3(side * 2.2, 4.3, -0.3), 0.4, 5, BLUSH, SEED, 35.0)
		_bush(b, Vector3(side * 3.2, 0, -0.5), 0.9, MOSS)
	b.shape("crystal", Vector3(0, 4.3, -1.1), Vector3(0.4, 0.8, 0.4), Color(SEED, 0.6), Vector3(180, 0, 0), true)


## A curled stem with a glowing seed hanging over the way.
static func _seed_lamp(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.1, 0), Vector3(0.95, 0.4, 0.85), IVORY.darkened(0.12))
	b.shape("rock", Vector3(-0.25, 0.22, -0.1), Vector3(0.7, 0.3, 0.6), MOSS, Vector3.ZERO, false, 0)
	b.limb([Vector3(0, 0.1, 0), Vector3(0.08, 1.0, -0.12), Vector3(0, 1.9, -0.05), Vector3(-0.04, 2.45, 0.4), Vector3(0, 2.35, 0.85), Vector3(0, 2.05, 0.85)], 0.12, 0.035, Color("6f7f3a"), false, 5, 0)
	b.leaf(Vector3(0, 1.2, -0.1), 0.3, 0.7, LEAF, Vector3(-30, 70, 0))
	b.leaf(Vector3(0, 1.6, -0.1), 0.26, 0.6, LEAF.lightened(0.1), Vector3(-30, -80, 0))
	for i in 4:
		b.leaf(Vector3(0, 2.12, 0.85), 0.26, 0.42, GOLDLEAF.darkened(0.1), Vector3(35, i * 90 + 45, 0))
	b.ball(Vector3(0, 1.86, 0.85), Vector3(0.36, 0.46, 0.36), Color(SEED, 0.65), true)
	b.pool(Vector3(0, 0.06, 0.85), 1.9, Color("ffcf70"), 0.42, 12)


static func _flower_carpet(b: DecorKit.Brush) -> void:
	var colors := [Color("f2618e"), Color("fbbd35"), Color("fff0dc"), Color("f2618e"), Color("f0823a"), Color("f7a3bd"), Color("b277e0")]
	for i in 10:
		var a := i * 2.4
		var r := 0.95 * sqrt((i + 0.4) / 10.0)
		var at := Vector3(cos(a) * r, 0.2 + 0.1 * absf(sin(i * 1.9)), sin(a) * r)
		for p in 5:
			b.leaf(at, 0.17, 0.2, colors[i % colors.size()], Vector3(-14, p * 72 + i * 20, 0))
		b.leaf(at + Vector3(0, 0.03, -0.07), 0.14, 0.14, Color("f0a830") if i % 3 else Color("fff2b0"), Vector3(5, 0, 0))
	for i in 9:
		var a := i * 2.05 + 0.6
		var r := 1.05 * sqrt((i + 0.3) / 9.0)
		b.leaf(Vector3(cos(a) * r, 0, sin(a) * r), 0.16, 0.46, MOSS.lightened(0.05 * (i % 4)), Vector3(-48 - 12 * sin(i), i * 100, 0))


static func _moss_tuft(b: DecorKit.Brush) -> void:
	for i in 9:
		b.leaf(Vector3(sin(i * 2.0) * 0.12, 0, cos(i * 2.6) * 0.12), 0.13, 0.5 + 0.12 * sin(i * 3.0), LEAF.darkened(0.06 * (i % 4)), Vector3(-42 - 16 * sin(i * 1.7), i * 41, 0))


## A mossy boulder with ferns, a ring of lit mushrooms and a blossom at its foot.
static func _glade(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.35, 0), Vector3(2.1, 1.3, 1.7), Color("858c7c"))
	b.shape("rock", Vector3(-0.1, 0.85, 0), Vector3(1.8, 0.6, 1.4), MOSS, Vector3(0, 30, 0), false, 0)
	b.rock(Vector3(1.25, 0.15, 0.5), Vector3(1.0, 0.6, 0.9), Color("949a86"), Vector3(0, 80, 0))
	for i in 9:
		b.leaf(Vector3(-0.95, 0.05, 0.5), 0.3, 1.25, LEAF.darkened(0.05 * (i % 4)), Vector3(-38, i * 40, 0))
	for i in 5:
		var at := Vector3(0.1 + 0.5 * i, 0.0, 1.45 + 0.25 * sin(i * 2.5))
		var h := 0.3 + 0.18 * absf(sin(i * 1.9))
		b.box(at + UP * h * 0.5, Vector3(0.09, h, 0.09), Color("f4e6c0"))
		b.shape("crystal", at + UP * h, Vector3(0.4, 0.24, 0.4), Color("ffbf5e", 0.6), Vector3.ZERO, true)
	_bloom(b, Vector3(-0.5, 0.1, 1.35), 0.55, 6, BLUSH, SEED, 28.0)


## Loose petals lying about a floor.
static func _petals(k: DecorKit, b: DecorKit.Brush, count: int, r: float, colors: Array, size := 0.4) -> void:
	for i in count:
		var a := k.rng.randf() * TAU
		var d := r * sqrt(k.rng.randf())
		b.leaf(Vector3(cos(a) * d, 0.015, sin(a) * d), size * 0.6, size, colors[i % colors.size()], Vector3(3, k.rng.randf() * 360.0, 0))


## The petal crabs': fallen blossoms as big as shells round a pink shore.
static func _petal_camp(k: DecorKit, b: DecorKit.Brush, ring: Array[float]) -> void:
	# One great blossom has come down in the grass, its petals drifted to a wreath round it.
	_rays(b, Vector3(0, 0.012, 0), 6, 0.6, 5.4, 3.3, Color("f7a9bf"), 0.0, 0.55)
	_rays(b, Vector3(0, 0.018, 0), 6, 0.6, 4.6, 1.5, Color("fbd0da"), 0.0, 0.5)
	_rays(b, Vector3(0, 0.024, 0), 12, 0.5, 1.9, 0.5, GOLDLEAF, 0.1, 0.6)
	for i in k.n(40):
		var a := TAU * i / float(k.n(40))
		var d := 8.3 + 0.7 * sin(i * 2.3)
		b.leaf(Vector3(cos(a) * d, 0.015, sin(a) * d), 0.55, 0.85, [BLUSH, Color("fbc4d2"), Color("fff0ea")][i % 3], Vector3(2, -rad_to_deg(a) + 25 * sin(i * 1.7), 0))
	for i in ring.size():
		_on(b, ring[i], 10.4, 0.9 + 0.2 * sin(i * 2.0))
		if i % 3 == 1:
			b.shape("rock", Vector3(0, 0.3, 0), Vector3(1.8, 1.0, 1.4), Color("e9cdb4"), Vector3(0, i * 50, 0), false, 3)
			# A scallop shell leaning on its stone.
			for j in 7:
				b.leaf(Vector3(0, 0.15, 0.7), 0.42, 1.15, Color("ffb3a7") if j % 2 else Color("ffe0d2"), Vector3(-55, (j - 3) * 19, 0))
			_bloom(b, Vector3(-1.0, 0.1, 0.5), 0.5, 5, Color("fff0ea"), SEED)
		else:
			_bloom(b, Vector3(0, 0.12, 0), 1.45, 6, BLUSH if i % 2 else Color("ffb7c8"), SEED, 24.0)
			_bloom(b, Vector3(0, 0.3, 0), 0.85, 5, Color("ffdbe4"), GOLDLEAF, 48.0)
			for j in 3:
				b.leaf(Vector3(0, 0.03, 0), 0.9, 1.9, MOSS.lightened(0.06 * j), Vector3(-5, j * 125 + 40, 0))
	_home(b)


## The leaf spirits': mossy standing stones under great leaves, a rune of leaves on the grass.
static func _leaf_camp(k: DecorKit, b: DecorKit.Brush, ring: Array[float]) -> void:
	_rays(b, Vector3(0, 0.014, 0), 8, 1.5, 6.4, 1.9, MOSS.darkened(0.12), 0.0, 0.45)
	_rays(b, Vector3(0, 0.02, 0), 8, 1.2, 4.2, 1.1, Color("a9c94f"), PI / 8.0, 0.45)
	_plate(b, Vector3(0, 0.022, 0), 0.8, 1.2, IVORY, 0, TAU, 20)
	_plate(b, Vector3(0, 0.022, 0), 7.2, 7.6, IVORY, 0, TAU, 40)
	_plate(b, Vector3(0, 0.010, 0), 0.0, 7.3, Color("86a653"), 0, TAU, 40, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		var h := 1.7 + 0.5 * sin(i * 2.2)
		b.shape("taper", Vector3(0, h * 0.5, 0), Vector3(1.25, h, 0.8), Color("747b69"), Vector3(0, 0, 4 * sin(i * 3.0)), false, 3)
		b.shape("rock", Vector3(0, h, 0), Vector3(0.9, 0.5, 0.75), MOSS, Vector3(0, i * 40, 0), false, 0)
		b.shape("crystal", Vector3(0, h * 0.62, 0.33), Vector3(0.2, 0.42, 0.1), Color("c8f078", 0.6), Vector3.ZERO, true)
		for j in 3:
			b.leaf(Vector3(0, h + 0.15, 0), 0.7, 1.5, [LEAF, Color("a8cf50"), GOLDLEAF][j], Vector3(-22, (j - 1) * 62, 0))
		_bush(b, Vector3(0.85, 0, 0.1), 0.8, MOSS)
	_home(b)


## The bats': hollow stumps with a lamp inside, roots reaching in.
static func _bat_camp(k: DecorKit, b: DecorKit.Brush, ring: Array[float]) -> void:
	_petals(k, b, k.n(30), 8.6, [Color("e8b04a"), Color("c9803a"), Color("b9c64c")], 0.5)
	for i in ring.size():
		_on(b, ring[i], 10.5, 0.92 + 0.14 * sin(i * 2.7))
		if i % 2 == 0:
			for j in 6:
				var a := TAU * j / 6.0 + PI / 6.0
				var u := Vector3(cos(a), 0, sin(a))
				b.limb([u * 1.25 - UP * 0.05, u * 0.8 + UP * 0.4, u * 0.66 + UP * (1.7 + 0.5 * sin(j * 2.0 + i))], 0.24, 0.3, BARK.lightened(0.04 * (j % 3)), false, 5, 1)
			b.ball(Vector3(0, 0.75, 0), Vector3(0.7, 0.9, 0.7), Color("ffb84e", 0.5), true)
			b.shape("rock", Vector3(-0.6, 1.9, -0.3), Vector3(1.0, 0.45, 0.9), MOSS, Vector3.ZERO, false, 0)
			for j in 3:
				b.shape("rock", Vector3(0.95 + 0.1 * j, 0.5 + 0.4 * j, 0.2 - 0.2 * j), Vector3(0.6, 0.22, 0.6), Color("e88a4a"), Vector3.ZERO, false, 0)
		else:
			b.limb([Vector3(-1.5, -0.1, 0.4), Vector3(-0.5, 0.7, 0), Vector3(0.5, 0.5, -0.2), Vector3(1.6, -0.1, 0.5)], 0.18, 0.3, BARK.darkened(0.08), false, 5, 1)
			_bush(b, Vector3(0.3, 0, -0.4), 1.1, MOSS)
			b.cyl(Vector3(-0.4, 0.25, 0.6), 0.08, 0.5, IVORY, Vector3.ZERO, 5)
			b.shape("dome", Vector3(-0.4, 0.42, 0.6), Vector3(0.62, 0.32, 0.62), Color("e06a4a"), Vector3.ZERO, false, 0)
	_home(b)


## The bees': straw hives running with honey, sunflowers, and a comb inlaid in the grass.
static func _bee_camp(k: DecorKit, b: DecorKit.Brush, ring: Array[float]) -> void:
	for q in range(-2, 3):
		for r in range(-2, 3):
			if absi(q + r) > 2:
				continue
			var at := Vector3((q + r * 0.5) * 2.9, 0.012, r * 2.51)
			_plate(b, at - UP * 0.003, 0.0, 1.4, Color("d59a3a") if (q + r) % 2 else Color("e2ae4a"), PI / 6.0, TAU + PI / 6.0, 6, false, 0)
			_plate(b, at, 1.28, 1.5, Color("e0982e"), PI / 6.0, TAU + PI / 6.0, 6)
			if (q * 3 + r * 5) % 4 == 0:
				_plate(b, at, 0.0, 1.28, Color("f6c851"), PI / 6.0, TAU + PI / 6.0, 6)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 3 == 0:
			b.cyl(Vector3(0, 0.2, 0), 0.85, 0.4, BARK, Vector3.ZERO, 8)
			for j in 5:
				b.shape("rock", Vector3(0, 0.62 + j * 0.34, 0), Vector3(1.7 - j * j * 0.075, 0.52, 1.7 - j * j * 0.075), Color("e9b44c") if j % 2 else Color("d99a35"), Vector3(0, j * 25, 0), false, 0)
			b.ball(Vector3(0, 0.8, 0.78), Vector3(0.4, 0.45, 0.2), Color("6b3c1c"))
			b.limb([Vector3(0.35, 1.5, 0.62), Vector3(0.42, 0.9, 0.85), Vector3(0.45, 0.3, 0.95)], 0.12, 0.06, Color("ffc23e", 0.8), true, 5)
		else:
			for j in 3:
				var h := 1.5 + 0.45 * sin(i + j * 2.0)
				var x := (j - 1) * 0.75
				b.limb([Vector3(x, 0, 0), Vector3(x + 0.08, h * 0.6, 0), Vector3(x, h, 0.15)], 0.06, 0.04, MOSS.darkened(0.1), false, 4)
				for p in 9:
					b.leaf(Vector3(x, h, 0.2), 0.2, 0.48, GOLDLEAF if p % 2 else Color("ffd95e"), Vector3(-25, p * 40, 0))
				b.shape("dome", Vector3(x, h, 0.2), Vector3(0.36, 0.16, 0.36), Color("7a4420"), Vector3.ZERO, false, 0)
				b.leaf(Vector3(x, h * 0.4, 0), 0.35, 0.6, LEAF, Vector3(-20, j * 120, 0))
			_bush(b, Vector3(0, -0.1, -0.5), 0.9, MOSS)
	_home(b)


## The boxing rabbits': padded posts round a ring of rope, burrows and carrots.
static func _bunny_camp(k: DecorKit, b: DecorKit.Brush, ring: Array[float]) -> void:
	_plate(b, Vector3(0, 0.014, 0), 5.6, 6.0, Color("e8e0c4"), 0, TAU, 36)
	_plate(b, Vector3(0, 0.014, 0), 0.0, 5.6, Color("c99a5c"), 0, TAU, 36, false, 6)
	_rays(b, Vector3(0, 0.022, 0), 4, 0.6, 4.6, 1.5, Color("e2bd82"), PI / 4.0, 0.7)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 3 == 0:
			b.shape("dome", Vector3(0, -0.1, -0.3), Vector3(3.0, 1.5, 2.6), MOSS, Vector3.ZERO, false, 0)
			b.limb([Vector3(-0.6, 0, 0.75), Vector3(-0.55, 0.7, 0.85), Vector3(0, 1.0, 0.85), Vector3(0.55, 0.7, 0.85), Vector3(0.6, 0, 0.75)], 0.17, 0.17, IVORY, false, 5, 3)
			b.ball(Vector3(0, 0.35, 0.72), Vector3(1.05, 1.0, 0.35), Color("4a3020"))
			for j in 4:
				b.shape("rock", Vector3(-1.2 + j * 0.8, 0.75 + 0.35 * sin(j * 1.1), -0.4), Vector3(0.8, 0.4, 0.8), LEAF, Vector3(0, j * 70, 0), false, 0)
		elif i % 3 == 1:
			b.cyl(Vector3(0, 0.85, 0), 0.2, 1.7, BARK, Vector3.ZERO, 6)
			b.cyl(Vector3(0, 1.25, 0), 0.36, 0.7, Color("d8503e"), Vector3.ZERO, 8)
			b.cyl(Vector3(0, 1.25, 0), 0.38, 0.14, Color("f6e7c8"), Vector3.ZERO, 8)
			b.box(Vector3(0, 0.85, 0.3), Vector3(0.12, 0.12, 0.9), BARK.lightened(0.1))
			b.box(Vector3(0.3, 1.65, 0), Vector3(0.9, 0.12, 0.12), BARK.lightened(0.1), Vector3(0, 30, 0))
			b.cyl(Vector3(0, 0.08, 0), 0.6, 0.16, IVORY.darkened(0.1), Vector3.ZERO, 8)
		else:
			for j in 5:
				var at := Vector3((j - 2) * 0.55, 0.2, 0.25 * sin(j * 2.4))
				b.cone(at, 0.17, 0.5, Color("f08a3c"), Vector3(180, 0, 8 * sin(j * 3.0)))
				for l in 3:
					b.leaf(at + UP * 0.24, 0.16, 0.5, LEAF, Vector3(-62, l * 120 + j * 30, 0))
			b.box(Vector3(0, 0.05, 0), Vector3(3.0, 0.1, 0.9), Color("8a5a36"))
	_home(b)


## The forest dragon king's: a sun-tree inlaid in ivory, thorned roots bowing over its edge,
## and the root dragon itself wound round the north side.
static func _dragon_court(c: Dictionary, b: DecorKit.Brush) -> void:
	var k: DecorKit = c.k
	_plate(b, Vector3(0, 0.010, 0), 0.0, 10.6, Color("b3a274"), 0, TAU, 48)
	_plate(b, Vector3(0, 0.016, 0), 9.7, 10.5, MOSS.darkened(0.12), 0, TAU, 48)
	_plate(b, Vector3(0, 0.016, 0), 6.2, 6.5, GOLDLEAF.darkened(0.15), 0, TAU, 40)
	_rays(b, Vector3(0, 0.020, 0), 12, 2.4, 9.5, 1.5, Color("8ba657"), 0.0, 0.35)
	_rays(b, Vector3(0, 0.025, 0), 12, 2.2, 6.1, 0.9, Color("efe0b6"), PI / 12.0, 0.35)
	_plate(b, Vector3(0, 0.026, 0), 0.0, 2.2, GOLDLEAF.darkened(0.1), 0, TAU, 28)
	_rays(b, Vector3(0, 0.030, 0), 8, 0.2, 2.0, 0.6, Color("8a5f2a"), 0.0, 0.4)
	for a in _ring(c, c.boss, 12.4, 16, 0.5, 0.12, 2.9, 11.4):
		var north := sin(a) < -0.25
		_on(b, a, 12.4, 1.35 if north else 0.85)
		b.limb([Vector3(0, -0.2, -0.3), Vector3(0.1, 1.2, -0.7), Vector3(0, 2.5, -0.4), Vector3(-0.1, 3.4, 0.5), Vector3(0, 3.5, 1.3)], 0.42, 0.04, BARK, false, 6, 1)
		for j in 3:
			b.cone(Vector3(0.05, 1.2 + j * 0.85, -0.9 + j * 0.35), 0.1, 0.5, IVORY, Vector3(-70 + j * 30, 0, 0))
		b.rock(Vector3(0, 0.1, 0), Vector3(1.5, 0.7, 1.3), Color("747b69"), Vector3(0, a * 90, 0))
		b.shape("rock", Vector3(0.3, 0.35, 0.1), Vector3(1.1, 0.4, 0.9), MOSS, Vector3.ZERO, false, 0)
	# The root dragon: a body in loops over the ground, horned head on the west.
	_home(b)
	var body: Array = []
	for i in 46:
		var a := lerpf(-PI * 0.95, -PI * 0.1, i / 45.0)
		var wave := i * 0.42 + 0.5
		body.append(Vector3(cos(a) * (16.2 + sin(i * 0.5) * 0.8), 0.35 + 1.75 * sin(wave), sin(a) * (15.4 + sin(i * 0.5) * 0.8)))
	b.limb(body, 1.25, 0.25, Color("c4b04a"), false, 8)
	for i in range(1, 45):
		var p: Vector3 = body[i]
		if p.y < 0.1:
			continue
		var girth := lerpf(1.25, 0.25, i / 45.0)
		var ahead: Vector3 = (body[i + 1] - body[i - 1]).normalized()
		var turn := Vector3(0, rad_to_deg(atan2(ahead.x, ahead.z)), 0)
		b.leaf(p + UP * girth * 0.8 - ahead * 0.5, girth * 1.0, girth * 1.5, Color("e8733a") if i % 2 else Color("f0a24a"), turn + Vector3(-38, 0, 0))
		for side in [-1.0, 1.0]:
			b.leaf(p + ahead.cross(UP) * side * girth * 0.62 + UP * girth * 0.68 - ahead * 0.6, girth * 0.9, 1.3, Color("a5c652") if i % 2 else Color("8bb544"), turn + Vector3(-4, 0, side * -48))
	var neck: Vector3 = body[0]
	b.xform = Transform3D(Basis(UP, PI * 0.42).scaled(Vector3.ONE * 1.25), neck)
	b.limb([Vector3(0, 0, -0.2), Vector3(0, 1.4, -0.5), Vector3(0, 2.5, 0.2), Vector3(0, 2.7, 1.0)], 0.85, 0.6, Color("c4b04a"), false, 7)
	b.shape("rock", Vector3(0, 2.85, 1.3), Vector3(1.6, 1.15, 2.0), Color("d2be58"), Vector3.ZERO, false, 0)
	b.shape("rock", Vector3(0, 2.6, 2.3), Vector3(1.05, 0.7, 1.4), Color("e2d07a"), Vector3.ZERO, false, 0)
	for side in [-1.0, 1.0]:
		b.ball(Vector3(side * 0.55, 3.15, 1.95), Vector3(0.3, 0.24, 0.3), Color(SEED, 0.6), true)
		b.limb([Vector3(side * 0.5, 3.3, 0.9), Vector3(side * 0.9, 4.2, 0.3), Vector3(side * 0.75, 4.9, -0.7), Vector3(side * 1.3, 5.4, -1.2)], 0.2, 0.04, IVORY, false, 5)
		b.limb([Vector3(side * 0.8, 4.0, 0.45), Vector3(side * 1.4, 4.6, 0.6)], 0.12, 0.03, IVORY, false, 4)
		b.limb([Vector3(side * 0.4, 2.6, 2.7), Vector3(side * 1.1, 2.2, 3.1), Vector3(side * 1.6, 2.6, 3.4)], 0.06, 0.02, GOLDLEAF, false, 4)
		for j in 3:
			b.leaf(Vector3(side * 0.6, 2.7 - j * 0.3, 0.8), 0.6, 1.4, LEAF, Vector3(-15, side * (110 + j * 22), 0))
	_home(b)


# ---------------------------------------------------------------------------
# crystal_valley: colossal crystal in teal, azure and rose
# ---------------------------------------------------------------------------

static func _valley(c: Dictionary) -> void:
	var k: DecorKit = c.k
	k.site("CrystalCrown", Vector3(-10, 0, -84), 0.0, func(b: DecorKit.Brush) -> void: _crystal_crown(k, b), 0.0)
	await k.pace()
	k.site("GreatGeode", Vector3(76, 0, -8), -PI * 0.5 - 0.1, func(b: DecorKit.Brush) -> void: _geode(k, b), 0.0)
	await k.pace()
	k.site("CrystalBridge", Vector3(40, 0, -66), -0.62, _crystal_bridge, 0.0)
	await k.pace()
	var walls: Array[Transform3D] = []
	for t in k.rim(15 if k.q > 0 else 9, 14.0, 0.18, 0.2):
		var a := atan2(t.origin.z, t.origin.x)
		if absf(wrapf(a + 0.1, -PI, PI)) > 0.42 and absf(wrapf(a + PI * 0.53, -PI, PI)) > 0.5 and absf(wrapf(a + 1.03, -PI, PI)) > 0.24:
			walls.append(t.scaled_local(Vector3(1, k.rng.randf_range(0.75, 1.25), 1)))
	_sow(c, "CanyonWall", _canyon_wall, walls, [Color.WHITE, Color("dfe6ff"), Color("e2f6f4")], 0.0)
	await k.pace()

	var tiles: Array[Color] = [Color.WHITE, Color("d9ecff"), Color("c4f0ee"), Color("e6dcff"), Color.WHITE, Color("ffd9ec")]
	_paving(c, "IceTile", func(b: DecorKit.Brush) -> void: _flag(b, 6, 0.575, Color("a3c4dc"), Color("5f8fb8")), tiles, 5, 0.87, 0.0, 0.93, false, Vector2.ONE, [8.2, 5.7, 6.0, 6.5, 0])
	await k.pace()
	var arches := _across(c, [Vector2(-35, -23), Vector2(-9.5, -3.5), Vector2(17, 5)])
	_sow(c, "CrystalArch", _crystal_arch, arches)
	for a in arches:
		for side in [-1.0, 1.0]:
			var foot := a * Vector3(side * 4.2, 0, 0)
			k.claim(foot.x, foot.z, 1.2)
	_gates(c, _crystal_gate)
	_sow(c, "CrystalLamp", _crystal_lamp, _edges(c, 11, 3.6, 0.0, 9.4, Vector2(0.95, 1.1), 0.9), [Color.WHITE, Color("ffc9e4"), Color("c4d8ff")])
	var trio: Array[Color] = [Color("7fe3e2"), Color("8fb4ff"), Color("ffa9d4"), Color("d3f1ff")]
	var shards := _edges(c, 2, 3.25, 0.3, 9.4, Vector2(0.6, 1.3))
	shards.append_array(_clusters(c, k.n(30), 5, 3.6, Vector2(0.5, 1.5), 0.3))
	_sow(c, "ShardEdge", _shards, shards, trio)
	await k.pace()
	var beds := _edges(c, 4, 5.0, 0.7, 9.8, Vector2(0.8, 1.2))
	beds.append_array(_clusters(c, k.n(15), 4, 3.0, Vector2(0.8, 1.4), 0.8))
	_sow(c, "FrostBloom", _frost_blooms, beds, [Color.WHITE, Color("d6e4ff"), Color("ffe0f0")], 0.0)
	var lenses: Array[Transform3D] = []
	for p in k.spots(k.n(13), 2.6, 6.0, 49.0):
		if not _wet(c, Vector2(p.x, p.z), 2.4):
			lenses.append(k.put(p, k.rng.randf_range(0.8, 1.25)))
	_sow(c, "FrozenPool", _frozen_pool, lenses)
	# Light the crystals have bent lies in colours over the ways.
	var prisms: Array[Transform3D] = []
	for way in c.ways:
		for i in range(6, way.size(), 13 if k.q > 0 else 26):
			prisms.append(Transform3D(Basis(UP, k.rng.randf() * TAU), Vector3(way[i][0].x, 0, way[i][0].y)))
	_sow(c, "BentLight", _bent_light, prisms)
	await k.pace()

	await _camp(c, 0, "HuskyDen", 10, 10.5, 1.2, func(b: DecorKit.Brush, ring: Array[float]) -> void: _husky_camp(b, ring))
	await _camp(c, 1, "WolfFangs", 13, 10.4, 0.7, func(b: DecorKit.Brush, ring: Array[float]) -> void: _wolf_camp(b, ring))
	await _camp(c, 2, "HornStones", 10, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _bull_camp(b, ring))
	await _camp(c, 3, "MistGlass", 11, 10.4, 0.8, func(b: DecorKit.Brush, ring: Array[float]) -> void: _alpaca_camp(b, ring))
	c["on_ice"] = true
	await _camp(c, 4, "YetiFloe", 11, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _yeti_camp(b, ring))
	c["on_ice"] = false
	k.site("HornCourt", Vector3(c.boss.x, 0, c.boss.y), 0.0, func(b: DecorKit.Brush) -> void: _horn_court(c, b), 130.0)


static func _crystal_crown(k: DecorKit, b: DecorKit.Brush) -> void:
	for i in 9:
		var x := (i - 4) * 8.0
		b.rock(Vector3(x, 1.5 + sin(i * 2.0), 6 - absf(x) * 0.12), Vector3(14, 9 + 3 * sin(i * 1.3), 13), SLATE.lightened(0.06 * (i % 3)), Vector3(0, i * 47, 0))
	# The great spire and its sisters, each with a paler heart showing through.
	for one in [[0, 0, 3.8, 50, TEAL, 0, 0], [-7.5, 2, 3.1, 37, AZURE, 7, 9], [8, 1, 3.2, 40, ROSE, 5, -10], [-15, 3, 2.7, 27, ROSE, 6, 17], [16.5, 3, 2.7, 29, TEAL, 6, -18],
			[-3.5, 7, 2.2, 21, ICE, 14, 5], [5, 8, 2.3, 19, AZURE, 17, -7], [-22, 4, 2.3, 19, AZURE, 8, 26], [24, 4, 2.4, 20, AZURE, 8, -28], [-11, 8, 1.8, 13, TEAL, 22, 14], [13, 9, 1.8, 13, ICE, 22, -15], [-29, 6, 1.8, 11, TEAL, 10, 34], [31, 6, 1.8, 12, ROSE, 10, -36]]:
		b.crystal(Vector3(one[0], 1.0, one[1]), one[2], one[3], one[4], Vector3(one[5], 0, one[6]))
		b.crystal(Vector3(one[0], 1.0, one[1]) + Vector3(one[2] * 0.4, 0, one[2] * 0.75), one[2] * 0.62, float(one[3]) * 0.72, (one[4] as Color).lightened(0.4), Vector3(one[5] + 2, 20, one[6]))
	for i in 9:
		b.crystal(Vector3((i - 4) * 6.0 + 2.0, 3.5, 11.0), 0.7, 3.2 + 1.6 * sin(i * 2.4), Color([TEAL, ROSE, AZURE][i % 3].lightened(0.35), 0.7), Vector3(24, 0, (4 - i) * 6.0), true)
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 27, -8))
	b.pool(Vector3.ZERO, 44.0, Color("9ad8ff"), 0.42, 24)
	b.pool(Vector3(4, 1, 3), 24.0, Color("ffb8de"), 0.4, 20)
	_home(b)
	if k.q > 0:
		for i in 4:
			b.xform = Transform3D(Basis(Vector3.BACK, (i - 1.5) * -0.2), Vector3((i - 1.5) * 10.0, 4, 10))
			b.shaft(Vector3.ZERO, 1.4, 5.5, 46.0, [Color("8ff0ee"), Color("ffb2dc"), Color("a5c4ff"), Color("c8f4ff")][i], 0.26)
	_home(b)


## A hollow stone egg as big as a hall, cracked open: crystal teeth all round a lit heart.
static func _geode(k: DecorKit, b: DecorKit.Brush) -> void:
	b.shape("dome", Vector3(0, 9, -6), Vector3(33, 10, 33), Color("35407e"), Vector3(90, 0, 0), false, 0)
	for i in 15:
		var a := lerpf(-0.42, PI + 0.42, i / 14.0)
		var u := Vector3(cos(a), sin(a), 0)
		b.rock(Vector3(0, 9, 0) + u * 18.0, Vector3(9.5, 9.5, 14.0), SLATE.lightened(0.07 * (i % 3)), Vector3(0, i * 25, rad_to_deg(a)))
		b.rock(Vector3(0, 9, -9) + u * 15.5, Vector3(11, 11, 15), SLATE.darkened(0.12), Vector3(0, i * 40, rad_to_deg(a)))
		for j in 2:
			var h := (4.6 if j == 0 else 3.0) + 2.4 * absf(sin(i * 1.9 + j))
			b.crystal(Vector3(0, 9, 3.5 - j * 5.0) + u * (15.4 - j * 1.0) + Vector3(j, 0, 0), h * 0.2, h, [TEAL, ROSE, AZURE, ICE][(i + j * 2) % 4], Vector3(0, 0, rad_to_deg(a) + 90.0 + 12.0 * sin(i * 2.0)))
	for one in [[0, 2.4, 16, ROSE], [-5, 1.8, 11, AZURE], [5.2, 1.9, 12, TEAL], [-9, 1.4, 7, TEAL], [9.4, 1.4, 7.5, ROSE]]:
		b.crystal(Vector3(one[0], -1, -4), one[1], one[2], one[3], Vector3(6, 0, -float(one[0]) * 1.8))
		b.crystal(Vector3(float(one[0]) + 0.8, -1, -2.6), float(one[1]) * 0.45, float(one[2]) * 0.66, Color((one[3] as Color).lightened(0.45), 0.6), Vector3(10, 0, -float(one[0]) * 1.8), true)
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 9, 1))
	b.pool(Vector3.ZERO, 15.0, Color("ff9fd6"), 0.55, 20)
	_home(b)
	b.pool(Vector3(0, 0.4, 9), 15.0, Color("9fd8ff"), 0.4, 18)
	if k.q > 0:
		b.shaft(Vector3(0, 0, -3), 5.0, 9.0, 30.0, Color("ffb8e0"), 0.2)


## A bridge of ice slabs between two crystal piers, high over the canyon.
static func _crystal_bridge(b: DecorKit.Brush) -> void:
	for side in [-1.0, 1.0]:
		b.rock(Vector3(side * 24, 4, 0), Vector3(14, 16, 13), SLATE, Vector3(0, 40 * side, 0))
		_cluster(b, Vector3(side * 24, 9, 0), 17.0, [AZURE, TEAL, ROSE, ICE], 6, 22.0)
	var deck: Array = []
	for i in 17:
		var t := i / 16.0
		deck.append(Vector3(lerpf(-23, 23, t), 14.0 + 7.0 * sin(t * PI), 0))
	for i in 17:
		var p: Vector3 = deck[i]
		var slope := rad_to_deg(atan2(7.0 * PI * cos(i / 16.0 * PI), 46.0))
		b.box(p, Vector3(3.0, 0.6, 5.0), ICE if i % 2 else Color("93c4e4"), Vector3(0, 0, slope))
		for z in [-2.4, 2.4]:
			b.crystal(p + Vector3(0, 0.2, z), 0.32, 2.4 if i % 4 == 0 else 1.4, [TEAL, ROSE][(i / 4) % 2] if i % 4 == 0 else SILVER)
	b.limb([Vector3(-22, 8, 0), Vector3(-12, 15.6, 0), Vector3(0, 19.4, 0), Vector3(12, 15.6, 0), Vector3(22, 8, 0)], 1.4, 1.4, AZURE, false, 6)


static func _canyon_wall(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 3.6, 0), Vector3(29, 10, 17), SLATE.darkened(0.05))
	b.rock(Vector3(-2, 8.6, -2), Vector3(23, 3.0, 14), Color("8fa6c4"), Vector3(0, 60, 0))
	b.rock(Vector3(1, 12.0, -3), Vector3(20, 8, 12), SLATE.lightened(0.08), Vector3(0, 25, 0))
	b.rock(Vector3(3, 15.8, -3), Vector3(16, 2.4, 10), Color("a4b9d4"), Vector3(0, 80, 0))
	b.rock(Vector3(5, 18.6, -4), Vector3(11, 7, 8), SLATE.lightened(0.14), Vector3(0, 10, 0))
	for i in 7:
		var x := (i - 3) * 3.9
		var h := 8.0 + 3.5 * sin(i * 2.1)
		b.shape("taper", Vector3(x, h * 0.5 - 0.6, 7.2 - absf(x) * 0.22), Vector3(4.4, h, 4.0), SLATE.lightened(0.05 + 0.06 * (i % 3)), Vector3(-4, i * 35, 0), false, 3)
	_cluster(b, Vector3(-9, 6.5, 4), 9.5, [TEAL, AZURE, ICE], 5, 26.0)
	_cluster(b, Vector3(8, 13.5, 1), 11.0, [ROSE, AZURE, TEAL], 5, 22.0)
	_cluster(b, Vector3(1.5, 0, 9.8), 5.0, [AZURE, ROSE, ICE], 4, 30.0)


## Two faceted ribs over the way, bristling, with a lit shard between them.
static func _crystal_arch(b: DecorKit.Brush) -> void:
	for side in [-1.0, 1.0]:
		b.rock(Vector3(side * 4.3, 0.25, 0), Vector3(2.2, 1.1, 1.9), SLATE, Vector3(0, 50 * side, 0))
		b.limb([Vector3(side * 4.4, 0.2, 0), Vector3(side * 4.55, 2.2, 0), Vector3(side * 3.9, 4.2, 0), Vector3(side * 2.3, 5.7, 0), Vector3(side * 0.45, 6.5, 0)], 0.42, 0.14, AZURE if side < 0.0 else TEAL, false, 6)
		for i in 5:
			var t := i / 4.0
			b.crystal(Vector3(side * lerpf(4.6, 1.5, t * t), 1.0 + t * 5.0, 0), 0.17, 1.5 - 0.5 * t, [ROSE, ICE, TEAL][i % 3], Vector3(14 * sin(i * 2.0), 0, -side * (62 - t * 40)))
		_cluster(b, Vector3(side * 4.9, 0.1, 0.5), 1.7, [ROSE, AZURE, ICE], 4, 30.0)
	b.crystal(Vector3(0, 4.6, 0), 0.22, 1.5, Color("ffd0ea", 0.6), Vector3.ZERO, true)
	b.crystal(Vector3(0, 6.2, 0), 0.26, 1.9, ROSE)


static func _crystal_gate(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.02, 0), 1.45, 3.0, Color("7fb4d8"), 0, TAU, 6, false, 0)
	_rays(b, Vector3(0, 0.028, 0), 6, 1.5, 2.9, 0.8, Color("f2b6d8"))
	for i in 7:
		var a := lerpf(-0.15, PI + 0.15, i / 6.0)
		var h := 2.4 + 2.6 * sin(clampf(a, 0, PI))
		var at := Vector3(cos(a) * 2.9, 0, -0.3 - sin(a) * 2.2)
		b.crystal(at, 0.42, h, [TEAL, AZURE, ROSE, ICE][i % 4], Vector3(-12 * sin(a), 0, -cos(a) * 14))
		b.crystal(at + Vector3(0.35, 0, 0.3), 0.24, h * 0.5, Color([TEAL, ROSE, AZURE][i % 3].lightened(0.4), 0.7), Vector3(6, 0, -cos(a) * 24), true)


## A lit shard floating in a silver claw.
static func _crystal_lamp(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.14, 0), 0.44, 0.28, SLATE, Vector3.ZERO, 6)
	b.cyl(Vector3(0, 0.34, 0), 0.3, 0.14, SILVER, Vector3.ZERO, 6)
	b.shape("taper", Vector3(0, 0.95, 0), Vector3(0.3, 1.2, 0.3), SILVER.darkened(0.1), Vector3.ZERO, false, 0)
	for i in 3:
		var u := Basis(UP, TAU * i / 3.0) * Vector3(0, 0, 1)
		b.limb([UP * 1.4 + u * 0.08, UP * 1.6 + u * 0.36, UP * 2.0 + u * 0.38, UP * 2.3 + u * 0.2], 0.06, 0.03, SILVER, false, 4)
	b.crystal(Vector3(0, 1.62, 0), 0.17, 1.0, Color("bff6ff", 0.6), Vector3.ZERO, true)
	b.pool(Vector3(0, 0.06, 0), 1.9, Color("8fe0f4"), 0.4, 12)


static func _shards(b: DecorKit.Brush) -> void:
	b.crystal(Vector3(0, 0, 0), 0.17, 0.95, Color("e8f4fa"), Vector3(6, 0, 8))
	b.crystal(Vector3(0.26, 0, 0.1), 0.13, 0.6, Color("d4e6f2"), Vector3(10, 0, -28))
	b.crystal(Vector3(-0.22, 0, 0.12), 0.12, 0.5, Color("ffffff"), Vector3(24, 0, 26))


## Flowers of frozen petals round lit hearts.
static func _frost_blooms(b: DecorKit.Brush) -> void:
	for i in 5:
		var a := i * 2.4
		var r := 0.95 * sqrt((i + 0.2) / 5.0)
		var at := Vector3(cos(a) * r, 0.05, sin(a) * r)
		var size := 0.52 + 0.14 * sin(i * 2.2)
		var tone: Color = [Color("f49ccb"), Color("7fa9f2"), Color("5fd0d6"), Color("f49ccb"), Color("d2ecfa")][i]
		for p in 6:
			b.leaf(at, size * 0.5, size, tone, Vector3(-22, p * 60 + i * 13, 0))
			b.leaf(at, size * 0.36, size * 0.72, tone.lightened(0.35), Vector3(-52, p * 60 + 30 + i * 13, 0))
		b.crystal(at, 0.07, 0.34, Color("fff2fa"))
	for i in 7:
		b.leaf(Vector3(cos(i * 0.9) * 0.95, 0, sin(i * 0.9) * 0.95), 0.14, 0.45, Color("9fd0dc"), Vector3(-40, i * 77, 0))


## A pan of clear ice in the ground, cracked like a star, with crystal at its lip.
static func _frozen_pool(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.012, 0), 0.0, 2.5, Color("e4f3fa"), 0.2, TAU + 0.2, 9, false, 0)
	_plate(b, Vector3(0, 0.018, 0), 0.0, 2.2, Color("5aa6d2"), 0.2, TAU + 0.2, 9, false, 0)
	_plate(b, Vector3(0.2, 0.023, 0.1), 0.0, 1.4, Color("7cc0e4"), 0.6, TAU + 0.6, 7, false, 0)
	_rays(b, Vector3(0.2, 0.029, 0.1), 7, 0.0, 2.0, 0.09, Color("eefaff"), 0.4, 0.3)
	_cluster(b, Vector3(-1.9, 0, -1.2), 1.7, [TEAL, AZURE, ROSE], 5, 28.0)
	b.rock(Vector3(1.8, 0.15, -1.6), Vector3(1.4, 0.7, 1.1), SLATE)
	b.crystal(Vector3(2.4, 0, -1.0), 0.16, 0.8, ROSE, Vector3(10, 0, -20))
	b.pool(Vector3(0, 0.06, 0), 3.4, Color("9fdcf4"), 0.22, 12)


static func _bent_light(b: DecorKit.Brush) -> void:
	for i in 4:
		b.xform = Transform3D(Basis(UP, (i - 1.5) * 0.22).scaled(Vector3(0.5, 1, 3.2)), Vector3((i - 1.5) * 0.95, 0.034, 0.4 * sin(i * 2.0)))
		b.pool(Vector3.ZERO, 1.0, [Color("5ff0e0"), Color("7fa8ff"), Color("ff8fd0"), Color("ffd98a")][i], 0.4, 10)
	_home(b)


## The huskies': snow dens with blue doorways, and a paw as big as a hall in the ice.
static func _husky_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_plate(b, Vector3(0, 0.010, 0), 0.0, 7.9, Color("5f9fc8"), 0, TAU, 40, false, 0)
	_plate(b, Vector3(0, 0.012, 0), 0.0, 7.5, Color("c3dfee"), 0, TAU, 40, false, 0)
	_plate(b, Vector3(0, 0.014, 1.6), 0.0, 2.5, Color("4f8fce"), 0, TAU, 9, false, 0)
	for i in 4:
		var a := -PI * 0.5 + (i - 1.5) * 0.62
		_plate(b, Vector3(cos(a) * 4.4, 0.014, 1.4 + sin(a) * 4.4), 0.0, 1.05, Color("4f8fce"), 0, TAU, 8, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.5)
		if i % 2 == 0:
			b.shape("dome", Vector3(0, -0.05, -0.2), Vector3(2.9, 1.7, 2.7), Color("dcebf6"), Vector3.ZERO, false, 0)
			for j in 5:
				b.box(Vector3(cos(j * 0.78) * 1.32, 0.42, sin(j * 0.78) * 1.2 - 0.2), Vector3(0.5, 0.42, 0.3), Color("a9cfe8"), Vector3(0, 90 - rad_to_deg(j * 0.78), 0))
			b.limb([Vector3(-0.6, 0, 1.1), Vector3(-0.55, 0.75, 1.15), Vector3(0, 1.05, 1.15), Vector3(0.55, 0.75, 1.15), Vector3(0.6, 0, 1.1)], 0.2, 0.2, Color("8fbce0"), false, 5)
			b.ball(Vector3(0, 0.35, 0.95), Vector3(1.0, 1.0, 0.4), Color("2c4a86"))
		else:
			_cluster(b, Vector3(-0.5, 0, 0), 1.5, [AZURE, ICE, TEAL], 4, 26.0)
			b.limb([Vector3(0.2, 0.12, 0.6), Vector3(1.1, 0.12, 0.35)], 0.09, 0.09, Color("f2ead8"), false, 5)
			for e in [[0.15, 0.5], [0.2, 0.74], [1.1, 0.22], [1.18, 0.46]]:
				b.shape("rock", Vector3(e[0], 0.13, e[1]), Vector3(0.26, 0.24, 0.26), Color("f2ead8"), Vector3.ZERO, false, 0)
	_home(b)


## The wolves': a ring of blue fangs about a crescent moon.
static func _wolf_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_plate(b, Vector3(0, 0.012, 0), 0.0, 5.2, Color("4a6fb4"), 0, TAU, 36, false, 0)
	_plate(b, Vector3(1.5, 0.018, -0.7), 0.0, 4.1, Color("8fb9dc"), 0, TAU, 32, false, 0)
	_plate(b, Vector3(0, 0.02, 0), 5.2, 5.45, Color("e2f1fa"), 0, TAU, 36, false, 0)
	_rays(b, Vector3(2.2, 0.024, -1.0), 4, 0.0, 1.2, 0.5, Color("fdf2ff"), 0.4)
	for i in ring.size():
		_on(b, ring[i], 10.4, 0.85 + 0.3 * absf(sin(i * 1.8)))
		b.rock(Vector3(0, 0.1, -0.1), Vector3(1.4, 0.7, 1.2), SLATE, Vector3(0, i * 50, 0))
		b.limb([Vector3(0, 0, -0.3), Vector3(0, 1.0, -0.5), Vector3(0, 1.9, -0.25), Vector3(0, 2.6, 0.5)], 0.42, 0.03, Color("cfe4f2") if i % 2 else AZURE.lightened(0.15), false, 6)
		b.crystal(Vector3(0.5, 0, 0.1), 0.14, 0.8, ROSE if i % 3 == 0 else TEAL, Vector3(8, 0, -24))
	_home(b)


## The bulls': horned stones over broken ore.
static func _bull_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_plate(b, Vector3(0, 0.012, 0), 0.0, 6.4, Color("56709c"), 0, TAU, 6, false, 0)
	_plate(b, Vector3(0, 0.016, 0), 0.0, 5.9, Color("86a8c8"), 0, TAU, 6, false, 0)
	_rays(b, Vector3(0, 0.022, 0), 6, 1.4, 5.6, 1.5, Color("e79ac6"), PI / 6.0, 0.4)
	_plate(b, Vector3(0, 0.024, 0), 0.0, 1.4, Color("d8ecf6"), 0, TAU, 6, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			b.shape("taper", Vector3(0, 0.95, 0), Vector3(1.5, 1.9, 1.1), SLATE.lightened(0.1), Vector3.ZERO, false, 3)
			b.box(Vector3(0, 1.95, 0), Vector3(1.05, 0.3, 0.8), SILVER)
			for side in [-1.0, 1.0]:
				b.limb([Vector3(side * 0.35, 1.95, 0), Vector3(side * 1.0, 2.0, 0.05), Vector3(side * 1.35, 2.5, 0.15), Vector3(side * 1.15, 3.0, 0.3)], 0.2, 0.03, ROSE if i % 4 == 0 else TEAL, false, 6)
			b.crystal(Vector3(0, 0.85, 0.42), 0.18, 0.7, Color("ffd0ea", 0.6), Vector3(-8, 0, 0), true)
		else:
			for j in 4:
				b.rock(Vector3((j - 1.5) * 0.7, 0.2, 0.3 * sin(j * 2.0)), Vector3(0.95, 0.75, 0.85), SLATE.lightened(0.05 * j), Vector3(0, j * 60, 0))
				b.crystal(Vector3((j - 1.5) * 0.7, 0.35, 0.3 * sin(j * 2.0)), 0.15, 0.75, [ROSE, TEAL, AZURE, ICE][j], Vector3(20 * sin(j * 1.4), 0, 24 * cos(j * 2.0)))
	_home(b)


## The mist alpacas': glass globes on silver stands, wool-white drifts, a swirl in the floor.
static func _alpaca_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	for i in 3:
		_plate(b, Vector3(0, 0.012 + i * 0.004, 0), 5.8 - i * 1.7, 6.3 - i * 1.7, [Color("e6d9f6"), Color("9fd8e4"), Color("f5bfdc")][i], i * 2.1, i * 2.1 + 5.0, 32, false, 0)
	_rays(b, Vector3(0, 0.026, 0), 8, 0.2, 1.8, 0.5, Color("f0f8ff"))
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			for j in 3:
				var u := Basis(UP, TAU * j / 3.0) * Vector3(0, 0, 1)
				b.limb([u * 0.55, u * 0.2 + UP * 0.6, u * 0.36 + UP * 1.0], 0.06, 0.05, SILVER, false, 4)
			b.ball(Vector3(0, 1.38, 0), Vector3(0.95, 0.95, 0.95), [Color("9fe6f0"), Color("ffc2e0"), Color("b9ccff")][(i / 2) % 3])
			b.ball(Vector3(0.12, 1.5, 0.3), Vector3(0.42, 0.42, 0.42), Color("ffffff", 0.7), true)
			b.pool(Vector3(0, 0.06, 0), 1.7, Color("cfe8ff"), 0.35, 10)
		else:
			for j in 4:
				b.shape("rock", Vector3((j - 1.5) * 0.7, 0.18 + 0.1 * (j % 2), 0.25 * sin(j * 2.2)), Vector3(1.05, 0.7, 0.95), Color("eef3fa") if j % 2 else Color("dbe2f4"), Vector3(0, j * 50, 0), false, 0)
			b.crystal(Vector3(0.3, 0.2, 0.3), 0.13, 0.9, ROSE, Vector3(12, 0, -10))
	_home(b)


## The yetis': floes on the frozen lake, snowballs in heaps and icicle palings.
static func _yeti_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	for i in 12:
		var a := i * 2.4
		var r := 7.8 * sqrt((i + 0.3) / 12.0)
		var at := Vector3(cos(a) * r, 0.022, sin(a) * r)
		var size := 1.3 + 0.35 * sin(i * 2.7)
		_plate(b, at, 0.0, size, Color("a9d6ea"), i, TAU + i, 6, false, 0)
		_plate(b, at + UP * 0.005, 0.0, size * 0.84, Color("e6f3fa"), i, TAU + i, 6, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 3 == 0:
			for j in [[-0.6, 0.45, 0, 1.15], [0.55, 0.45, 0.1, 1.1], [0, 0.4, 0.75, 0.9], [0, 1.15, 0.15, 0.95]]:
				b.ball(Vector3(j[0], j[1], j[2]), Vector3.ONE * float(j[3]), Color("e9f1fa"))
		elif i % 3 == 1:
			for j in 5:
				b.crystal(Vector3((j - 2) * 0.5, 0, 0.1 * sin(j * 2.0)), 0.2, 1.3 + 0.7 * absf(sin(j * 1.9 + i)), [ICE, TEAL, ICE, AZURE, ICE][j], Vector3(6, 0, (2 - j) * 7))
		else:
			b.rock(Vector3(0, 0.5, 0), Vector3(2.0, 1.6, 1.6), Color("8fb6d6"), Vector3(0, i * 40, 0))
			b.shape("rock", Vector3(0, 1.15, 0), Vector3(1.7, 0.6, 1.4), Color("f0f6fb"), Vector3(0, i * 60, 0), false, 0)
			b.crystal(Vector3(0.8, 0, 0.5), 0.16, 0.9, ROSE, Vector3(14, 0, -18))
	_home(b)


## The crystal king's: a snow star in blue ice, a crown of shards, and his own two horns
## raised behind it.
static func _horn_court(c: Dictionary, b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.010, 0), 0.0, 10.6, Color("3f6db0"), 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.014, 0), 9.6, 10.3, Color("dcedf8"), 0, TAU, 48, false, 0)
	for i in 6:
		var u := Vector3(cos(TAU * i / 6.0 + PI / 6.0), 0, sin(TAU * i / 6.0 + PI / 6.0))
		_plate(b, u * 7.2 + UP * 0.014, 0.0, 1.9, Color("5fb7cf"), 0, TAU, 6, false, 0)
		_plate(b, u * 7.2 + UP * 0.018, 0.0, 1.3, Color("f0a6cf"), 0, TAU, 6, false, 0)
	_rays(b, Vector3(0, 0.020, 0), 6, 0.0, 9.3, 2.4, Color("a9d8ee"), 0.0, 0.36)
	_rays(b, Vector3(0, 0.025, 0), 6, 0.0, 8.2, 1.0, Color("eef8fd"), 0.0, 0.36)
	_rays(b, Vector3(0, 0.029, 0), 12, 0.0, 2.6, 0.7, Color("ee9ccb"), PI / 12.0, 0.5)
	for a in _ring(c, c.boss, 12.5, 18, 0.5, 0.1, 2.9, 11.4):
		var tall := 2.0 + maxf(0.0, -sin(a)) * 3.4
		_on(b, a, 12.5)
		_cluster(b, Vector3.ZERO, tall, [[TEAL, ICE, AZURE], [ROSE, AZURE, ICE], [AZURE, TEAL, ROSE]][int(a * 3.0) % 3], 5, 26.0)
		b.crystal(Vector3(0.5, 0, 0.7), 0.13, tall * 0.4, Color("d8f6ff", 0.7), Vector3(18, 0, -10), true)
	# Past the rim behind the court, which lies in the map's south-east.
	b.xform = Transform3D(Basis(UP, atan2(-c.boss.x, -c.boss.y)), Vector3(c.boss.x, 0, c.boss.y).normalized() * 4.0)
	for side in [-1.0, 1.0]:
		b.rock(Vector3(side * 5.2, 0.8, -16.4), Vector3(5.0, 3.6, 4.4), SLATE, Vector3(0, 40 * side, 0))
		b.limb([Vector3(side * 5.0, 1.2, -16.4), Vector3(side * 8.4, 3.6, -16.6), Vector3(side * 10.2, 7.2, -16.0), Vector3(side * 9.2, 11.0, -14.8), Vector3(side * 6.6, 13.2, -13.4)], 1.35, 0.06, ICE, false, 7)
		for i in 3:
			var t := 0.25 + i * 0.2
			b.crystal(Vector3(side * (6.6 + i * 1.6), 2.2 + i * 2.2, -16.4), 0.4, 2.6, [ROSE, TEAL, AZURE][i], Vector3(0, 0, -side * (75 - 60 * t)))
	_cluster(b, Vector3(0, 0, -17.2), 7.0, [ROSE, AZURE, TEAL, ICE], 7, 24.0)
	b.pool(Vector3(0, 0.3, -14.5), 7.0, Color("ffb0dc"), 0.3, 14)
	_home(b)


# ---------------------------------------------------------------------------
# sky_citadel: gold and marble over the clouds
# ---------------------------------------------------------------------------

static func _citadel(c: Dictionary) -> void:
	var k: DecorKit = c.k
	k.site("SunPalace", Vector3(0, 0, -76), 0.0, func(b: DecorKit.Brush) -> void: _sun_palace(k, b), 0.0)
	await k.pace()
	k.site("EdgeOfTheSky", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void: _sky_edge(k, b), 0.0)
	await k.pace()
	var colossi: Array[Transform3D] = []
	for at in [Vector2(-37, -56), Vector2(37, -56), Vector2(-64, 26), Vector2(64, 26)]:
		colossi.append(Transform3D(Basis(UP, atan2(-at.x, -at.y)).scaled(Vector3.ONE * (5.2 if at.y < 0.0 else 4.2)), Vector3(at.x, -1.0, at.y)))
	for x in [-5.9, 5.9]:
		for z in [35.0, 11.5, -11.5] if k.q > 0 else [35.0, -11.5]:
			colossi.append(Transform3D(Basis(UP, -PI * 0.5 * signf(x)), Vector3(x, 0, z)))
			k.claim(x, z, 1.3)
	_sow(c, "WingedGuardian", _guardian, colossi, [], 0.0)
	await k.pace()

	c["plaza"] = 9.0
	var floors := [6.1, 6.3, 6.3, 6.3, 6.1]
	# The ways: warm slabs, a lapis border between gold lines, a jewel every few steps.
	k.site("ProcessionalWay", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		_plate(b, Vector3(0, 0.007, 22.6), 0.0, 3.4, Color("d9c08c"), 0, TAU, 12)
		_lines(c, b, 1.35, 2.7, 0.010, Color("d9c08c"), false, 0, 8.8, floors)
		_lines(c, b, 2.85, 0.5, 0.012, LAPIS, false, 0, 8.8, floors)
		_lines(c, b, 3.14, 0.13, 0.016, GOLD, false, 0, 8.8, floors)
		_lines(c, b, 2.55, 0.13, 0.016, GOLD, false, 0, 8.8, floors), 0.0)
	var jewels: Array[Transform3D] = []
	for way in c.ways:
		for i in range(3, way.size(), 4 if k.q > 0 else 8):
			var p: Vector2 = way[i][0]
			if p.length() > 9.9 and p.distance_to(c.boss) > 9.8 and p.distance_to(c.spawn + Vector2(0, 3.5)) > 3.4 and p.distance_to(c.exit) > 3.4 and _outside_floors(c, p, [7.2, 7.4, 7.4, 7.4, 7.2]) \
					and jewels.all(func(t: Transform3D) -> bool: return t.origin.distance_to(Vector3(p.x, 0, p.y)) > 3.3):
				jewels.append(Transform3D(Basis(UP, atan2(way[i][1].x, way[i][1].y)), Vector3(p.x, 0, p.y)))
	_sow(c, "WayJewel", func(b: DecorKit.Brush) -> void:
		_rays(b, Vector3(0, 0.018, 0), 4, 0.0, 1.7, 1.0, GOLD, 0.0, 0.45)
		_rays(b, Vector3(0, 0.024, 0), 4, 0.0, 1.35, 0.7, LAPIS, 0.0, 0.45)
		_rays(b, Vector3(0, 0.026, 0), 4, 0.0, 1.0, 0.5, Color("f4e8cc"), PI / 4.0, 0.45), jewels)
	k.site("SkyCompass", Vector3.ZERO, 0.0, _compass, 130.0)
	_gates(c, _sky_gate)
	await k.pace()
	var banners: Array[Transform3D] = []
	for x in [-5.0, 5.0]:
		for z in [40.0, 30.0, 15.5, -15.5]:
			banners.append(Transform3D(Basis(UP, 0.0 if x < 0.0 else PI), Vector3(x, 0, z)))
			k.claim(x, z, 0.8)
	_sow(c, "LongBanner", _long_banner, banners)
	var lamps := _edges(c, 12, 4.3, 0.0, 9.6, Vector2(1, 1.08), 0.9)
	_sow(c, "SunLamp", _sun_lamp, lamps)
	var fountains: Array[Transform3D] = []
	for p in [Vector2(-14, 6.5), Vector2(14, 6.5), Vector2(-15, 34), Vector2(15, 34)]:
		fountains.append(Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.y)))
		k.claim(p.x, p.y, 4.4)
	_sow(c, "SkyFountain", _fountain, fountains)
	await k.pace()
	_sow(c, "Parterre", _parterre, _edges(c, 7 if k.q > 0 else 13, 5.6, 0.0, 9.8, Vector2(1, 1), 1.7), [Color.WHITE, Color("fff0dc"), Color("f0f4ff")])
	var beds: Array[Transform3D] = []
	for t in _clusters(c, k.n(30), 5, 3.4, Vector2(0.8, 1.4), 0.6):
		# In the lawns, not on the marble.
		if absf(t.origin.x) > 11.0 and t.origin.length() < 38.0:
			beds.append(t)
	_sow(c, "SkyFlowers", _sky_flowers, beds, [Color.WHITE, Color("fff0d0"), Color("e4ecff")], 0.0)
	var urns: Array[Transform3D] = []
	for p in k.spots(k.n(11), 1.5, 14.0, 49.0):
		if not _wet(c, Vector2(p.x, p.z), 1.4):
			urns.append(k.put(p, k.rng.randf_range(0.9, 1.2)))
	_sow(c, "GardenUrn", _garden_urn, urns)
	await k.pace()

	await _camp(c, 0, "PegasusRoost", 10, 10.4, 1.0, func(b: DecorKit.Brush, ring: Array[float]) -> void: _pegasus_camp(b, ring))
	await _camp(c, 1, "CloudFold", 12, 10.4, 0.9, func(b: DecorKit.Brush, ring: Array[float]) -> void: _sheep_camp(b, ring))
	await _camp(c, 2, "WardenYard", 11, 10.4, 0.8, func(b: DecorKit.Brush, ring: Array[float]) -> void: _warden_camp(b, ring))
	await _camp(c, 3, "OracleCircle", 10, 10.4, 0.9, func(b: DecorKit.Brush, ring: Array[float]) -> void: _oracle_camp(b, ring))
	await _camp(c, 4, "WindDance", 11, 10.4, 0.7, func(b: DecorKit.Brush, ring: Array[float]) -> void: _wind_camp(b, ring))
	k.site("SunCourt", Vector3(c.boss.x, 0, c.boss.y), 0.0, func(b: DecorKit.Brush) -> void: _sun_court(c, b), 130.0)


## Off the camps' own inlaid floors, `r[i]` wide.
static func _outside_floors(c: Dictionary, p: Vector2, r: Array) -> bool:
	for i in r.size():
		if p.distance_to(c.info.camp_positions[i]) < float(r[i]):
			return false
	return true


## A spread wing from `at` on `side`: rows of feathers fanned from the shoulder.
static func _wing(b: DecorKit.Brush, at: Vector3, side: float, l: float, color: Color, tip: Color, rows := 7, back := 18.0) -> void:
	for i in rows:
		var t := float(i) / (rows - 1)
		var reach := l * (1.0 - 0.45 * t)
		b.leaf(at + Vector3(side * l * 0.06 * i, l * 0.02 * i, 0), l * 0.27, reach, color.lerp(tip, 0.35 * (i % 2)), Vector3(-lerpf(66.0, -12.0, t), side * (90.0 + back), 0))
		if i % 2 == 0:
			b.leaf(at + Vector3(side * l * 0.05 * i, l * 0.02 * i, l * 0.03), l * 0.22, reach * 0.62, tip, Vector3(-lerpf(62.0, -8.0, t), side * (90.0 + back * 0.6), 0))
	b.limb([at, at + Vector3(side * l * 0.22, l * 0.34, 0), at + Vector3(side * l * 0.36, l * 0.8, -l * 0.08)], l * 0.055, l * 0.02, color, false, 5, 3)


## A marble guardian with folded hands on a tall sword, wings raised (3.4 m with its plinth).
static func _guardian(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.14, 0), Vector3(1.7, 0.28, 1.7), MARBLE_DIM)
	b.box(Vector3(0, 0.52, 0), Vector3(1.3, 0.52, 1.3), MARBLE)
	b.box(Vector3(0, 0.82, 0), Vector3(1.45, 0.12, 1.45), GOLD)
	b.shape("taper", Vector3(0, 1.45, 0), Vector3(0.95, 1.25, 0.8), MARBLE, Vector3.ZERO, false, 3)
	b.shape("taper", Vector3(0, 2.15, 0), Vector3(0.78, 0.75, 0.52), MARBLE, Vector3(180, 0, 0), false, 3)
	b.cyl(Vector3(0, 1.86, 0), 0.27, 0.12, GOLD, Vector3.ZERO, 6)
	b.ball(Vector3(0, 2.74, 0.02), Vector3(0.36, 0.42, 0.38), MARBLE)
	b.shape("dome", Vector3(0, 2.76, -0.02), Vector3(0.44, 0.34, 0.46), GOLD, Vector3.ZERO, false, 0)
	b.leaf(Vector3(0, 2.95, 0.14), 0.12, 0.5, GOLD, Vector3(-80, 0, 0))
	for side in [-1.0, 1.0]:
		b.shape("rock", Vector3(side * 0.4, 2.42, 0), Vector3(0.34, 0.28, 0.36), GOLD, Vector3.ZERO, false, 0)
		b.limb([Vector3(side * 0.42, 2.38, 0), Vector3(side * 0.44, 1.98, 0.24), Vector3(side * 0.06, 1.86, 0.46)], 0.11, 0.08, MARBLE, false, 5, 3)
		_wing(b, Vector3(side * 0.16, 2.2, -0.24), side, 1.7, MARBLE, Color("f3d58a"), 7, 22.0)
	b.box(Vector3(0, 1.36, 0.5), Vector3(0.13, 1.05, 0.05), Color("d9e2ec"))
	b.box(Vector3(0, 1.88, 0.5), Vector3(0.46, 0.08, 0.1), GOLD)
	b.cyl(Vector3(0, 2.02, 0.5), 0.04, 0.24, GOLD, Vector3.ZERO, 5)


static func _sun_palace(k: DecorKit, b: DecorKit.Brush) -> void:
	# The sun wheel behind the dome.
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 34, -12))
	b.pool(Vector3.ZERO, 52.0, Color("ffdf9a"), 0.5, 28)
	_home(b)
	b.ring(Vector3(0, 34, -11), 23.0, 1.5, GOLD, Vector3(90, 0, 0))
	b.ring(Vector3(0, 34, -11), 19.0, 0.6, Color("f7dc94"), Vector3(90, 0, 0))
	for i in 24:
		var a := TAU * i / 24.0
		b.leaf(Vector3(cos(a) * 23.5, 34 + sin(a) * 23.5, -11), 2.6, 9.0 if i % 2 == 0 else 5.0, GOLD if i % 2 == 0 else Color("f2cf7a"), Vector3(-rad_to_deg(a), 90, 0))
	# Terraces and the great stair.
	for i in 3:
		b.box(Vector3(0, 1.2 + i * 1.6, -2 - i * 1.5), Vector3(78 - i * 7, 2.4, 30 - i * 5), MARBLE_DIM.lightened(0.06 * i))
		b.box(Vector3(0, 2.45 + i * 1.6, -2 - i * 1.5), Vector3(78.6 - i * 7, 0.3, 30.6 - i * 5), GOLD)
	for i in 8:
		b.box(Vector3(0, 0.35 + i * 0.68, 17.4 - i * 1.0), Vector3(17 - i * 0.4, 0.7, 1.6), MARBLE if i % 2 else MARBLE_DIM)
	b.box(Vector3(0, 0.75, 17.0), Vector3(4.4, 0.2, 2.6), LAPIS, Vector3(-34, 0, 0))
	# Rotunda, portico and the ribbed dome.
	b.cyl(Vector3(0, 15, -5), 12.5, 20, MARBLE, Vector3.ZERO, 16)
	b.cyl(Vector3(0, 25.4, -5), 13.6, 1.2, GOLD, Vector3.ZERO, 16)
	b.cyl(Vector3(0, 27.4, -5), 11.6, 3.2, MARBLE_DIM, Vector3.ZERO, 16)
	b.shape("dome", Vector3(0, 28.8, -5), Vector3(23.4, 13.0, 23.4), LAPIS.lightened(0.08), Vector3.ZERO, false, 0)
	for i in 8:
		var a := TAU * i / 8.0
		var u := Vector3(cos(a), 0, sin(a))
		b.limb([Vector3(0, 28.8, -5) + u * 11.9, Vector3(0, 35.6, -5) + u * 10.2, Vector3(0, 40.0, -5) + u * 6.0, Vector3(0, 42.0, -5)], 0.42, 0.26, GOLD, false, 4)
	b.cyl(Vector3(0, 43.4, -5), 2.0, 3.0, MARBLE, Vector3.ZERO, 8)
	b.cone(Vector3(0, 47.4, -5), 2.6, 5.2, GOLD)
	b.ball(Vector3(0, 50.8, -5), Vector3(1.8, 1.8, 1.8), Color("ffe9a8", 0.7), true)
	for x in [-8.4, -5.0, -1.9, 1.9, 5.0, 8.4]:
		b.cyl(Vector3(x, 12.2, 9.4), 0.85, 12.6, MARBLE, Vector3.ZERO, 10)
		b.box(Vector3(x, 6.2, 9.4), Vector3(2.3, 0.7, 2.3), GOLD)
		b.box(Vector3(x, 18.6, 9.4), Vector3(2.4, 0.8, 2.4), GOLD)
	b.box(Vector3(0, 19.6, 7.6), Vector3(21.5, 1.5, 6.6), MARBLE)
	b.roof(Vector3(0, 22.6, 7.6), 23.0, 8.0, 4.6, LAPIS, 0.05)
	b.shape("dome", Vector3(0, 6.0, 6.7), Vector3(5.0, 10.0, 1.6), Color("ffeebc", 0.9), Vector3.ZERO, true)
	# Halls either side, and four towers.
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 23, 11.6, -4), Vector3(22, 13, 12), MARBLE)
		b.box(Vector3(side * 23, 18.3, -4), Vector3(23.4, 0.9, 13.4), GOLD)
		b.roof(Vector3(side * 23, 21.2, -4), 25, 15, 5.0, LAPIS, 0.7)
		for j in 5:
			b.cyl(Vector3(side * (14.4 + j * 4.4), 11.4, 3.2), 0.6, 12.4, MARBLE_DIM, Vector3.ZERO, 8)
			if j < 4:
				b.box(Vector3(side * (16.6 + j * 4.4), 11.5, 2.1), Vector3(1.8, 7.0, 0.2), Color("ffe3a0", 0.85), Vector3.ZERO, true)
		for t in [[36.5, 2.0, 27.0, 3.3], [13.6, -9.0, 34.0, 2.9]]:
			var at := Vector3(side * float(t[0]), 0, float(t[1]))
			b.cyl(at + UP * float(t[2]) * 0.5, t[3], t[2], MARBLE, Vector3.ZERO, 10)
			for h in [0.45, 0.72, 1.0]:
				b.cyl(at + UP * float(t[2]) * h, float(t[3]) * 1.16, 0.8, GOLD, Vector3.ZERO, 10)
			b.cone(at + UP * (float(t[2]) + 5.2), float(t[3]) * 1.3, 9.6, LAPIS)
			b.ball(at + UP * (float(t[2]) + 10.4), Vector3(1.1, 1.1, 1.1), GOLD)
			b.box(at + Vector3(0, float(t[2]) * 0.86, float(t[3])), Vector3(1.3, 3.0, 0.3), Color("ffe3a0", 0.85), Vector3.ZERO, true)
		# Long cloths down the halls' fronts.
		b.box(Vector3(side * 30.6, 13.4, 4.1), Vector3(2.4, 9.0, 0.1), LAPIS)
		b.box(Vector3(side * 12.2, 14.4, 8.0), Vector3(2.4, 10.0, 0.1), LAPIS)
	if k.q > 0:
		for i in 4:
			b.shaft(Vector3((i - 1.5) * 15.0, 4, 14), 1.6, 3.6, 40.0, Color("ffe6a8"), 0.16)


## The island's edge: balustrade, spouts of light and water, bridges to the garden isles.
static func _sky_edge(k: DecorKit, b: DecorKit.Brush) -> void:
	var posts := 38 if k.q > 0 else 20
	for i in posts:
		var a := TAU * (i + 0.5) / posts
		var len := TAU * 54.9 / posts
		_on(b, a, 54.9)
		b.cyl(Vector3(-len * 0.5, 0.75, 0), 0.42, 1.5, MARBLE, Vector3.ZERO, 6)
		b.box(Vector3(-len * 0.5, 1.56, 0), Vector3(1.05, 0.16, 1.05), GOLD)
		b.shape("crystal", Vector3(-len * 0.5, 2.0, 0), Vector3(0.62, 0.8, 0.62), Color("f0cb70"), Vector3.ZERO, false, 0)
		b.box(Vector3(0, 1.16, 0), Vector3(len - 0.8, 0.2, 0.5), MARBLE)
		b.box(Vector3(0, 0.3, 0), Vector3(len - 0.8, 0.2, 0.5), MARBLE_DIM)
		for j in 5 if k.q > 0 else 3:
			b.box(Vector3((j - (2 if k.q > 0 else 1)) * len * 0.17, 0.72, 0), Vector3(0.2, 0.7, 0.2), MARBLE_DIM, Vector3(0, 45, 0))
	for i in 9:
		var a := TAU * (i + 0.27) / 9.0
		_on(b, a, 56.6)
		b.limb([Vector3(-1.9, -1.0, 0), Vector3(-1.7, 1.6, 0), Vector3(0, 3.0, 0), Vector3(1.7, 1.6, 0), Vector3(1.9, -1.0, 0)], 0.4, 0.4, MARBLE, false, 5, 3)
		b.ball(Vector3(0, 3.1, 0), Vector3(1.0, 1.0, 1.0), GOLD)
		b.flow([Vector3(0, 0.3, 1.0), Vector3(0, 0.3, -0.4), Vector3(0, -1.4, -1.4), Vector3(0, -34, -2.6)], 2.9, Color("ffe2a0") if i % 2 else Color("9fdcf4"), 0.6)
	_home(b)
	# Little arched bridges to the astrolabe and the hanging garden.
	for one in [[-1.0, -10.0, -3.6], [1.0, 3.0, -1.6]]:
		for i in 7:
			var t := i / 6.0
			b.box(Vector3(float(one[0]) * lerpf(55.5, 63.0, t), lerpf(0.0, one[2], t) + 1.1 * sin(t * PI), one[1]), Vector3(1.5, 0.35, 3.4), MARBLE if i % 2 else MARBLE_DIM)
			for z in [-1.6, 1.6]:
				b.cyl(Vector3(float(one[0]) * lerpf(55.5, 63.0, t), lerpf(0.0, one[2], t) + 1.1 * sin(t * PI) + 0.6, float(one[1]) + z), 0.12, 1.0, GOLD, Vector3.ZERO, 5)
	# Gardens over the isles: lawns, blossom trees, vines down their flanks.
	for isle in [[74, -1.9, 4, 9.4], [-72, -3.9, -14, 11.4]]:
		var at := Vector3(isle[0], isle[1], isle[2])
		_plate(b, at + UP * 0.12, 0.0, isle[3], GARDEN, 0, TAU, 24, false, 0)
		for i in 10:
			var a := TAU * i / 10.0
			var u := Vector3(cos(a), 0, sin(a))
			b.limb([at + u * float(isle[3]), at + u * (float(isle[3]) + 0.8) - UP * 2.0, at + u * (float(isle[3]) + 0.2) - UP * (5.0 + 3.0 * sin(i * 2.2))], 0.4, 0.08, GARDEN.darkened(0.1), false, 4)
			_bush(b, at + u * float(isle[3]) * 0.88, 1.7, [GARDEN, Color("f0b7cc"), Color("86bf5e")][i % 3])


## The compass rose at the crossing.
static func _compass(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.014, 0), 0.0, 9.0, Color("e4d6b0"), 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.018, 0), 8.2, 8.8, LAPIS, 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.020, 0), 8.8, 9.0, GOLD, 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.020, 0), 8.0, 8.2, GOLD, 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.017, 0), 4.6, 5.0, SKYBLUE.darkened(0.12), 0, TAU, 40, false, 0)
	_rays(b, Vector3(0, 0.022, 0), 8, 1.4, 5.6, 1.4, SKYBLUE.darkened(0.25), PI / 8.0, 0.25)
	_rays(b, Vector3(0, 0.025, 0), 4, 0.0, 6.4, 1.9, GOLD, PI / 4.0, 0.28)
	_rays(b, Vector3(0, 0.028, 0), 4, 0.0, 7.8, 2.2, LAPIS, 0.0, 0.26)
	_rays(b, Vector3(0, 0.031, 0), 4, 0.0, 7.0, 1.0, Color("f7e6b4"), 0.0, 0.26)
	_plate(b, Vector3(0, 0.033, 0), 0.0, 0.9, GOLD, 0, TAU, 20, false, 0)


static func _sky_gate(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.018, 0), 1.4, 3.0, Color("e8dab4"), 0, TAU, 28, false, 0)
	_plate(b, Vector3(0, 0.022, 0), 2.7, 2.9, GOLD, 0, TAU, 28, false, 0)
	_rays(b, Vector3(0, 0.026, 0), 12, 1.5, 2.6, 0.45, LAPIS)
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 2.7, 0.25, -1.0), Vector3(1.3, 0.5, 1.3), MARBLE_DIM)
		b.cyl(Vector3(side * 2.7, 2.1, -1.0), 0.38, 3.4, MARBLE, Vector3.ZERO, 10)
		b.cyl(Vector3(side * 2.7, 0.62, -1.0), 0.5, 0.24, GOLD, Vector3.ZERO, 8)
		b.cyl(Vector3(side * 2.7, 3.8, -1.0), 0.54, 0.24, GOLD, Vector3.ZERO, 8)
		b.crystal(Vector3(side * 2.7, 3.95, -1.0), 0.26, 1.1, Color("ffd76a"))
		_wing(b, Vector3(side * 2.4, 3.9, -1.2), side, 2.4, MARBLE, Color("f3d58a"), 6, 14.0)


## A tall cloth from a gold yard, its emblem the sun.
static func _long_banner(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.12, 0), 0.42, 0.24, MARBLE_DIM, Vector3.ZERO, 8)
	b.cyl(Vector3(0, 0.32, 0), 0.26, 0.2, GOLD, Vector3.ZERO, 8)
	b.cyl(Vector3(0, 2.4, 0), 0.075, 4.4, GOLD, Vector3.ZERO, 6)
	b.crystal(Vector3(0, 4.6, 0), 0.13, 0.5, GOLD)
	b.cyl(Vector3(-0.55, 4.3, 0), 0.05, 1.3, GOLD, Vector3(0, 0, 90), 5)
	var hang := JapanKit.hanging_weight(4.3, 3.4)
	b.cloth(Vector3(-0.62, 2.95, 0), Vector3(0.95, 2.7, 0.04), LAPIS, hang)
	b.cloth(Vector3(-0.62, 1.72, 0), Vector3(0.95, 0.22, 0.05), GOLD, hang)
	b.cloth(Vector3(-0.62, 4.12, 0), Vector3(0.95, 0.2, 0.05), GOLD, hang)
	b.cloth(Vector3(-0.62, 3.1, 0), Vector3(0.5, 0.5, 0.14), Color("f7dc94"), hang, Vector3(0, 0, 45))
	b.cloth(Vector3(-0.62, 3.1, 0), Vector3(0.5, 0.5, 0.16), GOLD, hang)


static func _sun_lamp(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.13, 0), Vector3(0.8, 0.26, 0.8), MARBLE_DIM)
	b.cyl(Vector3(0, 0.95, 0), 0.17, 1.5, MARBLE, Vector3.ZERO, 8)
	b.cyl(Vector3(0, 0.36, 0), 0.26, 0.18, GOLD, Vector3.ZERO, 8)
	b.shape("dome", Vector3(0, 1.98, 0), Vector3(0.8, 0.3, 0.8), GOLD, Vector3(180, 0, 0), false, 0)
	b.ball(Vector3(0, 2.14, 0), Vector3(0.44, 0.44, 0.44), Color("ffeaa6", 0.65), true)
	for i in 4:
		b.leaf(Vector3(0, 1.92, 0), 0.24, 0.62, GOLD, Vector3(-52, i * 90 + 45, 0))
	b.pool(Vector3(0, 0.06, 0), 1.8, Color("ffdf92"), 0.36, 12)


## Three basins, falling water, a gold bird of light on top, set in a round bed.
static func _fountain(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.014, 0), 0.0, 4.3, Color("e2d3aa"), 0, TAU, 28, false, 0)
	_plate(b, Vector3(0, 0.020, 0), 3.9, 4.15, GOLD, 0, TAU, 28, false, 0)
	b.cyl(Vector3(0, 0.3, 0), 2.7, 0.6, MARBLE_DIM, Vector3.ZERO, 12)
	b.cyl(Vector3(0, 0.6, 0), 2.85, 0.14, GOLD, Vector3.ZERO, 12)
	_plate(b, Vector3(0, 0.69, 0), 0.0, 2.55, Color("58b4e0"), 0, TAU, 12, false, 0)
	b.cyl(Vector3(0, 1.0, 0), 0.42, 1.1, MARBLE, Vector3.ZERO, 8)
	b.shape("dome", Vector3(0, 1.62, 0), Vector3(2.9, 0.55, 2.9), MARBLE, Vector3(180, 0, 0), false, 3)
	_plate(b, Vector3(0, 1.64, 0), 0.0, 1.32, Color("8fd6f0"), 0, TAU, 12, false, 0)
	b.cyl(Vector3(0, 1.95, 0), 0.2, 0.7, MARBLE, Vector3.ZERO, 8)
	b.shape("dome", Vector3(0, 2.35, 0), Vector3(1.4, 0.32, 1.4), GOLD, Vector3(180, 0, 0), false, 0)
	b.crystal(Vector3(0, 2.32, 0), 0.2, 0.8, Color("c4ecfc"))
	for i in 6:
		var a := TAU * i / 6.0
		var u := Vector3(cos(a), 0, sin(a))
		b.flow([u * 1.38 + UP * 1.66, u * 1.62 + UP * 1.5, u * 1.8 + UP * 0.7], 0.42, Color("a9e2f6"), 0.4, Vector3(-u.z, 0, u.x))
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		_bush(b, Vector3(cos(a) * 3.4, -0.05, sin(a) * 3.4), 0.75, [GARDEN, Color("f3b6cb")][i % 2])


## A low box hedge in marble kerbs, planted with flowers.
static func _parterre(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.16, 0), Vector3(3.1, 0.32, 1.5), MARBLE_DIM)
	b.box(Vector3(0, 0.34, 0), Vector3(2.8, 0.06, 1.2), Color("6b5236"))
	for x in [-1.45, 1.45]:
		b.box(Vector3(x, 0.24, 0), Vector3(0.34, 0.5, 1.66), MARBLE)
		b.ball(Vector3(x, 0.66, 0), Vector3(0.36, 0.36, 0.36), GOLD)
	for i in 6:
		b.shape("rock", Vector3((i - 2.5) * 0.43, 0.45, -0.32), Vector3(0.62, 0.55, 0.55), GARDEN.lightened(0.06 * (i % 2)), Vector3(0, i * 50, 0), false, 0)
	for i in 8:
		var at := Vector3((i - 3.5) * 0.33, 0.52 + 0.05 * (i % 2), 0.24 + 0.16 * (i % 2))
		for p in 5:
			b.leaf(at, 0.18, 0.22, [Color("f27a9e"), Color("ffc23e"), Color("fff0dc"), Color("6f8ff0")][i % 4], Vector3(-16, p * 72 + i * 20, 0))
		b.leaf(at - Vector3(0, 0.1, 0), 0.16, 0.34, GARDEN, Vector3(-10, i * 80, 0))


static func _sky_flowers(b: DecorKit.Brush) -> void:
	var colors := [Color("f27a9e"), Color("fbbd35"), Color("5f86ee"), Color("fff0dc"), Color("f7a3bd")]
	for i in 8:
		var a := i * 2.4
		var r := 0.95 * sqrt((i + 0.4) / 8.0)
		var at := Vector3(cos(a) * r, 0.24 + 0.08 * sin(i * 1.9), sin(a) * r)
		for p in 5:
			b.leaf(at, 0.2, 0.24, colors[i % colors.size()], Vector3(-16, p * 72 + i * 20, 0))
		b.leaf(at + Vector3(0, 0.03, -0.07), 0.14, 0.14, Color("f0a830"), Vector3(5, 0, 0))
	for i in 13:
		var a := i * 2.05 + 0.6
		var r := 1.0 * sqrt((i + 0.3) / 13.0)
		b.leaf(Vector3(cos(a) * r, 0, sin(a) * r), 0.14, 0.45, GARDEN.lightened(0.05 * (i % 4)), Vector3(-46 - 12 * sin(i), i * 100, 0))


## A marble urn brimming over, on its own round kerb.
static func _garden_urn(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.016, 0), 0.0, 1.45, Color("e0d2ab"), 0, TAU, 8, false, 0)
	_plate(b, Vector3(0, 0.022, 0), 1.2, 1.33, GOLD, 0, TAU, 8, false, 0)
	b.box(Vector3(0, 0.2, 0), Vector3(0.9, 0.4, 0.9), MARBLE_DIM)
	b.shape("taper", Vector3(0, 0.85, 0), Vector3(1.25, 0.9, 1.25), MARBLE, Vector3(180, 0, 0), false, 3)
	b.cyl(Vector3(0, 1.3, 0), 0.68, 0.13, GOLD, Vector3.ZERO, 8)
	_bush(b, Vector3(0, 1.22, 0), 1.15, GARDEN)
	for i in 5:
		b.leaf(Vector3(cos(i * 1.257) * 0.6, 1.3, sin(i * 1.257) * 0.6), 0.3, 0.8, GARDEN.lightened(0.1), Vector3(52, 90 - i * 72, 0))
	for i in 9:
		b.leaf(Vector3(cos(i * 0.7) * 0.35, 1.72 + 0.12 * (i % 2), sin(i * 0.7) * 0.35), 0.24, 0.34, [Color("f27a9e"), Color("fff0dc"), Color("ffc23e")][i % 3], Vector3(-15, i * 97, 0))


## The pegasi's: gold perches hung with feathers, nests of straw, a wing in the floor.
static func _pegasus_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.2, Color("8fc0e0"), GOLD)
	for side in [-1.0, 1.0]:
		var v := PackedVector3Array()
		for i in 6:
			var a: float = -PI * 0.5 + side * (0.35 + i * 0.32)
			var l := 5.3 - i * 0.55
			var u := Vector3(cos(a), 0, sin(a))
			var n := Vector3(-u.z, 0, u.x) * 0.5
			v.append_array([Vector3(0, 0.024, 1.6), Vector3(0, 0.024, 1.6) + u * l * 0.6 - n, Vector3(0, 0.024, 1.6) + u * l * 0.6 + n, Vector3(0, 0.024, 1.6) + u * l * 0.6 - n, Vector3(0, 0.024, 1.6) + u * l, Vector3(0, 0.024, 1.6) + u * l * 0.6 + n])
		_sheet(b, v, Color("fbf3dc"), false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			for j in 7:
				var a := TAU * j / 7.0
				b.limb([Vector3(cos(a) * 1.15, 0.25, sin(a) * 1.15), Vector3(cos(a + 0.6) * 1.2, 0.4, sin(a + 0.6) * 1.2), Vector3(cos(a + 1.1) * 1.05, 0.3, sin(a + 1.1) * 1.05)], 0.2, 0.14, Color("d9ae58") if j % 2 else Color("bf8f42"), false, 4)
			_plate(b, Vector3(0, 0.2, 0), 0.0, 1.1, Color("eccd84"), 0, TAU, 8, false, 0)
			b.ball(Vector3(0.2, 0.45, 0), Vector3(0.5, 0.62, 0.5), Color("f4ead2"))
			b.ball(Vector3(-0.35, 0.42, 0.2), Vector3(0.45, 0.55, 0.45), Color("cfe2f4"))
		else:
			b.cyl(Vector3(0, 0.1, 0), 0.5, 0.2, MARBLE_DIM, Vector3.ZERO, 8)
			b.cyl(Vector3(0, 1.1, 0), 0.09, 2.0, GOLD, Vector3.ZERO, 6)
			b.cyl(Vector3(0, 2.1, 0), 0.07, 1.9, GOLD, Vector3(0, 0, 90), 6)
			for j in 5:
				b.leaf(Vector3((j - 2) * 0.4, 2.05, 0), 0.22, 0.7 + 0.2 * (j % 2), Color("f7efdc") if j % 2 else SKYBLUE, Vector3(78, 0, 0))
	_home(b)


## A round court floor: slab, border and a thin line of metal.
static func _floor(b: DecorKit.Brush, r: float, slab: Color, line: Color, rim := Color("f0e6cc")) -> void:
	_plate(b, Vector3(0, 0.013, 0), 0.0, r, rim, 0, TAU, 40, false, 0)
	_plate(b, Vector3(0, 0.017, 0), 0.0, r - 0.5, slab, 0, TAU, 40, false, 0)
	_plate(b, Vector3(0, 0.021, 0), r - 0.95, r - 0.78, line, 0, TAU, 40, false, 0)


## The cloud sheep's: soft drifts behind a low gold fence, a curl of cloud on the floor.
static func _sheep_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.4, Color("a9d3ec"), Color("fdf6e6"))
	for one in [[0, 0, 1.7], [-1.9, 0.5, 1.2], [1.9, 0.4, 1.3], [0.9, -1.0, 1.1], [-0.9, -0.9, 1.0], [3.2, 0.8, 0.7], [-3.1, 0.9, 0.6]]:
		_plate(b, Vector3(one[0], 0.024, one[1]), 0.0, one[2], Color("fbf6ea"), 0, TAU, 14, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			for j in [[-0.8, 0.35, 0, 1.2], [0, 0.5, -0.1, 1.5], [0.85, 0.33, 0.05, 1.15], [0.25, 0.3, 0.6, 0.9]]:
				b.shape("rock", Vector3(j[0], j[1], j[2]), Vector3(j[3], float(j[3]) * 0.72, float(j[3]) * 0.9), Color("f2f1ec") if j[3] > 1.17 else Color("cfe0ee"), Vector3(0, float(j[0]) * 90, 0), false, 0)
			b.shape("rock", Vector3(-0.35, 0.8, 0.1), Vector3(0.8, 0.5, 0.7), Color("ffe9d2"), Vector3.ZERO, false, 0)
		else:
			for x in [-1.1, 0.0, 1.1]:
				b.cyl(Vector3(x, 0.45, 0), 0.08, 0.9, GOLD, Vector3.ZERO, 5)
				b.ball(Vector3(x, 0.98, 0), Vector3(0.24, 0.24, 0.24), MARBLE)
			for y in [0.35, 0.7]:
				b.box(Vector3(0, y, 0), Vector3(2.3, 0.07, 0.07), GOLD)
			b.cyl(Vector3(0.55, 0.28, 0.6), 0.06, 0.3, GOLD, Vector3(0, 0, 0), 5)
			b.cone(Vector3(0.55, 0.2, 0.6), 0.24, 0.36, Color("f0cb70"))
	_home(b)


## The wardens': shields and spears stacked under small pennants, their crest on the floor.
static func _warden_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.4, LAPIS.lightened(0.18), GOLD)
	_rays(b, Vector3(0, 0.024, 0), 8, 1.7, 5.2, 1.0, Color("e6d49c"), 0.0, 0.35)
	_plate(b, Vector3(0, 0.026, 0), 0.0, 1.9, GOLD, 0, TAU, 24, false, 0)
	_rays(b, Vector3(0, 0.030, 0), 4, 0.0, 1.7, 0.8, LAPIS, 0.0, 0.4)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			b.box(Vector3(0, 0.12, 0), Vector3(1.7, 0.24, 0.8), MARBLE_DIM)
			b.cyl(Vector3(0, 0.95, 0.22), 0.66, 0.12, GOLD, Vector3(76, 0, 0), 10)
			b.cyl(Vector3(0, 0.98, 0.3), 0.53, 0.1, LAPIS, Vector3(76, 0, 0), 10)
			b.shape("dome", Vector3(0, 0.99, 0.32), Vector3(0.4, 0.2, 0.4), GOLD, Vector3(76, 0, 0), false, 0)
			for side in [-1.0, 1.0]:
				b.cyl(Vector3(side * 0.35, 1.3, -0.05), 0.045, 2.6, Color("8a6236"), Vector3(0, 0, side * 16), 5)
				b.crystal(Vector3(side * -0.02, 2.5, -0.05), 0.09, 0.5, Color("dfe8f0"), Vector3(0, 0, side * 16))
		else:
			b.cyl(Vector3(0, 1.2, 0), 0.06, 2.4, GOLD, Vector3.ZERO, 5)
			b.cyl(Vector3(0, 0.1, 0), 0.36, 0.2, MARBLE_DIM, Vector3.ZERO, 8)
			b.cloth(Vector3(0.45, 2.0, 0), Vector3(0.8, 0.62, 0.04), LAPIS if i % 4 == 1 else Color("c9484a"), JapanKit.banner_weight(0.05, 2.3, 0.85, 0.7))
			b.crystal(Vector3(0, 2.35, 0), 0.09, 0.35, GOLD)
	_home(b)


## The oracles': a star chart with its constellation, crystal globes in gold rings.
static func _oracle_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.4, Color("2f4a8c"), GOLD)
	_plate(b, Vector3(0, 0.021, 0), 3.3, 3.42, Color("8fb2e8"), 0, TAU, 32, false, 0)
	var stars := [Vector2(-3.6, -2.2), Vector2(-1.6, -3.0), Vector2(0.2, -1.4), Vector2(2.2, -2.4), Vector2(3.9, -0.6), Vector2(2.4, 1.6), Vector2(0.3, 2.8), Vector2(-2.2, 1.6)]
	var v := PackedVector3Array()
	for i in stars.size():
		var p: Vector2 = stars[i]
		var e: Vector2 = stars[(i + 1) % stars.size()] if i != 6 else stars[2]
		var n := (e - p).orthogonal().normalized() * 0.05
		v.append_array([Vector3(p.x + n.x, 0.025, p.y + n.y), Vector3(e.x + n.x, 0.025, e.y + n.y), Vector3(p.x - n.x, 0.025, p.y - n.y), Vector3(p.x - n.x, 0.025, p.y - n.y), Vector3(e.x + n.x, 0.025, e.y + n.y), Vector3(e.x - n.x, 0.025, e.y - n.y)])
		_rays(b, Vector3(p.x, 0.030, p.y), 4, 0.0, 0.62 if i % 3 else 0.95, 0.26, Color("fff0b4"), i * 0.3, 0.25)
	_sheet(b, v, Color("a9c4f0"), false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			b.shape("taper", Vector3(0, 0.5, 0), Vector3(0.95, 1.0, 0.95), MARBLE, Vector3.ZERO, false, 3)
			b.cyl(Vector3(0, 1.02, 0), 0.4, 0.12, GOLD, Vector3.ZERO, 8)
			b.ball(Vector3(0, 1.6, 0), Vector3(0.7, 0.7, 0.7), Color("8fc4ff", 0.65), true)
			b.ring(Vector3(0, 1.6, 0), 0.62, 0.07, GOLD, Vector3(68, 20, 0))
			b.pool(Vector3(0, 0.06, 0), 1.7, Color("9cc4ff"), 0.34, 10)
		else:
			b.box(Vector3(0, 0.12, 0), Vector3(1.9, 0.24, 0.7), MARBLE_DIM)
			for j in 4:
				var h := 0.55 + 0.25 * absf(sin(j * 1.8 + i))
				b.cyl(Vector3((j - 1.5) * 0.45, 0.24 + h * 0.5, 0), 0.11, h, Color("f4e8d2"), Vector3.ZERO, 6)
				b.crystal(Vector3((j - 1.5) * 0.45, 0.24 + h, 0), 0.06, 0.24, Color("ffd878", 0.4), Vector3.ZERO, true)
	_home(b)


## The wind spirits': pinwheels and streamers round a spiral.
static func _wind_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.2, Color("86cfd0"), Color("f7ecd0"))
	for arm in 3:
		var v := PackedVector3Array()
		for i in 14:
			var pts: Array = []
			for j in [i, i + 1]:
				var t: float = j / 14.0
				var a := TAU * arm / 3.0 + t * 3.6
				for o in [-0.42, 0.42]:
					var r := 0.4 + t * 4.6 + float(o) * (1.0 - t)
					pts.append(Vector3(cos(a) * r, 0.025, sin(a) * r))
			v.append_array([pts[0], pts[1], pts[2], pts[1], pts[3], pts[2]])
		_sheet(b, v, [Color("fbf6e4"), LAPIS.lightened(0.25), Color("f3cd6c")][arm], false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		var h := 1.9 + 0.5 * sin(i * 2.1)
		b.cyl(Vector3(0, 0.1, 0), 0.4, 0.2, MARBLE_DIM, Vector3.ZERO, 8)
		b.cyl(Vector3(0, h * 0.5, 0), 0.06, h, MARBLE, Vector3.ZERO, 6)
		for j in 6:
			b.shape("leaf", Vector3(0, h, 0.12), Vector3(0.42, 0.9, 0.9), [Color("f5efe0"), SKYBLUE, GOLD][(i + j) % 3], Vector3(-j * 60, 90, 24), false, 0)
		b.ball(Vector3(0, h, 0.14), Vector3(0.24, 0.24, 0.2), GOLD)
		if i % 2 == 0:
			b.cloth(Vector3(0.75, h * 0.62, 0), Vector3(1.4, 0.16, 0.03), SKYBLUE if i % 4 else Color("f6a8bd"), JapanKit.banner_weight(0.05, h * 0.7, 1.4, 0.3))
			b.cloth(Vector3(0.6, h * 0.45, 0), Vector3(1.1, 0.14, 0.03), GOLD, JapanKit.banner_weight(0.05, h * 0.5, 1.1, 0.3))
	_home(b)


## The sun king's: a sun in gold and lapis before his winged throne.
static func _sun_court(c: Dictionary, b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.022, 0), 0.0, 8.8, Color("e6d5a6"), 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.025, 0), 7.9, 8.6, LAPIS, 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.027, 0), 7.7, 7.9, GOLD, 0, TAU, 48, false, 0)
	_rays(b, Vector3(0, 0.026, 0), 16, 2.2, 7.5, 1.1, Color("d99a34"), 0.0, 0.2)
	_rays(b, Vector3(0, 0.029, 0), 16, 2.2, 5.6, 0.7, Color("fbe7ae"), PI / 16.0, 0.2)
	_plate(b, Vector3(0, 0.030, 0), 0.0, 2.7, GOLD, 0, TAU, 32, false, 0)
	_plate(b, Vector3(0, 0.032, 0), 0.0, 2.2, Color("fff0bc"), 0, TAU, 32, false, 0)
	_rays(b, Vector3(0, 0.034, 0), 8, 0.0, 2.0, 0.7, LAPIS, 0.0, 0.4)
	for a in _ring(c, c.boss, 12.6, 14, 0.5, 0.22, 3.2, 11.4):
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.3:
			continue
		_on(b, a, 12.6)
		b.box(Vector3(0, 0.2, 0), Vector3(1.1, 0.4, 1.1), MARBLE_DIM)
		b.cyl(Vector3(0, 1.3, 0), 0.3, 1.9, MARBLE, Vector3.ZERO, 8)
		b.cyl(Vector3(0, 0.5, 0), 0.4, 0.2, GOLD, Vector3.ZERO, 8)
		b.cyl(Vector3(0, 2.3, 0), 0.44, 0.2, GOLD, Vector3.ZERO, 8)
		b.ball(Vector3(0, 2.75, 0), Vector3(0.6, 0.6, 0.6), Color("ffe49a", 0.6), true)
		for side in [-1.0, 1.0]:
			_wing(b, Vector3(side * 0.12, 2.3, -0.1), side, 1.0, MARBLE, Color("f3d58a"), 5, 10.0)
	# The throne, high over the court on its dais.
	b.xform = Transform3D(Basis.IDENTITY, Vector3(0, 0, -15.6))
	for i in 4:
		b.box(Vector3(0, 0.25 + i * 0.5, 1.9 - i * 0.75), Vector3(11 - i * 1.7, 0.5, 5.6 - i * 0.8), MARBLE if i % 2 else MARBLE_DIM)
	b.box(Vector3(0, 0.62, 3.3), Vector3(2.2, 0.12, 4.2), LAPIS, Vector3(28, 0, 0))
	b.box(Vector3(0, 2.6, -0.4), Vector3(2.6, 1.2, 1.8), MARBLE)
	b.box(Vector3(0, 3.25, -0.3), Vector3(2.2, 0.2, 1.7), LAPIS)
	b.box(Vector3(0, 4.9, -1.2), Vector3(2.6, 4.4, 0.5), MARBLE)
	b.box(Vector3(0, 4.9, -0.92), Vector3(1.7, 3.4, 0.12), LAPIS)
	b.ring(Vector3(0, 7.9, -1.1), 1.7, 0.28, GOLD, Vector3(90, 0, 0))
	b.ball(Vector3(0, 7.9, -1.1), Vector3(1.9, 1.9, 0.6), Color("ffe79c", 0.6), true)
	for i in 12:
		b.leaf(Vector3(cos(TAU * i / 12.0) * 1.8, 7.9 + sin(TAU * i / 12.0) * 1.8, -1.1), 0.5, 1.3 if i % 2 else 0.8, GOLD, Vector3(-rad_to_deg(TAU * i / 12.0), 90, 0))
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 1.45, 3.4, -0.2), Vector3(0.45, 1.0, 1.9), GOLD)
		_wing(b, Vector3(side * 1.3, 4.2, -1.3), side, 7.6, MARBLE, Color("f6d98e"), 9, 12.0)
	b.pool(Vector3(0, 2.3, 1.0), 4.5, Color("ffe6a8"), 0.35, 14)
	_home(b)


# ---------------------------------------------------------------------------
# eclipse_realm: the throne castle under the black sun
# ---------------------------------------------------------------------------

static func _eclipse(c: Dictionary) -> void:
	var k: DecorKit = c.k
	k.site("BlackSun", Vector3(26, 62, -150), 0.0, _black_sun, 0.0)
	k.site("ThroneCastle", Vector3(26, 0, -74), -0.12, func(b: DecorKit.Brush) -> void: _throne_castle(k, b), 0.0)
	await k.pace()
	k.site("ChainedIsles", Vector3.ZERO, 0.0, _chained_isles, 0.0)
	await k.pace()
	var spires: Array[Transform3D] = []
	for t in k.rim(17 if k.q > 0 else 9, 11.0, 0.25, 0.1):
		if t.origin.distance_to(Vector3(26, 0, -74)) > 44.0:
			spires.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(0.7, 1.35)))
	_sow(c, "ObsidianSpire", _obsidian_spire, spires, [Color.WHITE, Color("e8dcff"), Color("d8d8f6")], 0.0)
	await k.pace()

	_paving(c, "DuskFlag", func(b: DecorKit.Brush) -> void: _flag(b, 4, 0.72, Color("7d6c9c"), Color("40345f"), PI * 0.25), [Color.WHITE, Color("dccdf0"), Color("cfc6e6"), Color("f4dce8")],
		5, 1.04, 0.0, 0.95, false, Vector2(0.96, 0.98), [6.0, 6.2, 6.4, 6.2, 0])
	k.site("GildedKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		var floors := [5.9, 6.1, 6.3, 6.1, 0]
		_lines(c, b, 2.95, 0.34, 0.012, OBSIDIAN, false, 0, 10.8, floors)
		_lines(c, b, 2.72, 0.1, 0.016, BRASS, false, 5, 10.8, floors), 0.0)
	await k.pace()
	var arches := _across(c, [Vector2(-37, 24), Vector2(-15.5, 7.4), Vector2(5, 0.9)])
	_sow(c, "NightArch", _night_arch, arches)
	for a in arches:
		for side in [-1.0, 1.0]:
			var foot := a * Vector3(side * 4.2, 0, 0)
			k.claim(foot.x, foot.z, 1.2)
	_gates(c, _eclipse_gate)
	_sow(c, "Torch", _torch, _edges(c, 9, 3.75, 0.0, 9.4, Vector2(0.95, 1.1), 0.8))
	await k.pace()
	var tints: Array[Color] = [Color.WHITE, Color("ffd8e4"), Color("d4dcff")]
	var beds := _edges(c, 3, 4.9, 0.6, 9.8, Vector2(0.8, 1.2))
	beds.append_array(_clusters(c, k.n(18), 5, 3.2, Vector2(0.8, 1.45), 0.8))
	_sow(c, "Moonflower", _moonflowers, beds, tints, 0.0)
	_sow(c, "NightGrass", _night_grass, _clusters(c, k.n(40), 6, 4.6, Vector2(0.8, 1.6), 0.2, 2.4, 3.0), tints)
	var ruins: Array[Transform3D] = []
	for p in k.spots(k.n(10), 1.9, 6.0, 49.0):
		if not _wet(c, Vector2(p.x, p.z), 1.6):
			ruins.append(k.put(p, k.rng.randf_range(0.85, 1.2)))
	_sow(c, "FallenPillar", _fallen_pillar, ruins)
	# Dark mirrors look into the moon pool.
	var mirrors: Array[Transform3D] = []
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var p := Vector2(-5 + cos(a) * 12.4, -31 + sin(a) * 8.6)
		if _free(c, p, 0.7, 3.4):
			mirrors.append(Transform3D(Basis(UP, -a - PI * 0.5), Vector3(p.x, 0, p.y)))
			k.claim(p.x, p.y, 1.0)
	_sow(c, "DarkMirror", _dark_mirror, mirrors)
	await k.pace()

	await _camp(c, 0, "BoneYard", 11, 10.4, 0.9, func(b: DecorKit.Brush, ring: Array[float]) -> void: _bone_camp(b, ring))
	await _camp(c, 1, "ShadowTents", 9, 10.5, 1.2, func(b: DecorKit.Brush, ring: Array[float]) -> void: _rogue_camp(b, ring))
	await _camp(c, 2, "NewMoonCircle", 11, 10.4, 0.8, func(b: DecorKit.Brush, ring: Array[float]) -> void: _mage_camp(b, ring))
	await _camp(c, 3, "NightArmoury", 11, 10.4, 0.8, func(b: DecorKit.Brush, ring: Array[float]) -> void: _knight_camp(b, ring))
	await _camp(c, 4, "SoulWells", 10, 10.4, 0.9, func(b: DecorKit.Brush, ring: Array[float]) -> void: _wraith_camp(b, ring))
	k.site("EclipseCourt", Vector3(c.boss.x, 0, c.boss.y), 0.0, func(b: DecorKit.Brush) -> void: _eclipse_court(c, b), 130.0)


## A black disc in a burning ring, its corona in long tongues.
static func _black_sun(b: DecorKit.Brush) -> void:
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
	b.pool(Vector3(0, -4, 0), 74.0, Color("e04a5e"), 0.55, 32)
	b.pool(Vector3(0, -3, 0), 46.0, Color("ffb060"), 0.8, 32)
	for i in 28:
		var a := TAU * i / 28.0
		var l := 13.0 + 11.0 * absf(sin(i * 1.7)) if i % 2 == 0 else 8.0
		var u := Vector3(cos(a), 0, sin(a))
		b.leaf(u * 20.0 - UP * 2.0, 5.2 if i % 2 == 0 else 3.6, l, Color("ff9a52", 0.6) if i % 2 == 0 else Color("e8506a", 0.6), Vector3(0, 90 - rad_to_deg(a), 0), true)
	_plate(b, Vector3(0, -1.0, 0), 0.0, 23.0, Color("ffe2a4", 0.8), 0, TAU, 40, true)
	_plate(b, Vector3(0.7, 0.5, 0.5), 0.0, 20.8, Color("1a1230"), 0, TAU, 40, true)
	_plate(b, Vector3(0.7, 0.8, 0.5), 17.0, 17.5, Color("4a2c5c"), 0.4, 3.0, 24, true)
	_home(b)


## One gothic tower: shaft, gold bands, lit windows, a needle roof between four pinnacles.
static func _night_tower(b: DecorKit.Brush, at: Vector3, h: float, r: float, color: Color, windows := 2) -> void:
	b.cyl(at + UP * h * 0.5, r, h, color, Vector3.ZERO, 8)
	b.shape("taper", at + UP * h * 0.09, Vector3(r * 3.0, h * 0.18, r * 3.0), color.darkened(0.15), Vector3.ZERO, false, 3)
	b.cyl(at + UP * h * 0.62, r * 1.08, 0.5, BRASS, Vector3.ZERO, 8)
	b.cyl(at + UP * h, r * 1.3, 1.1, color.lightened(0.12), Vector3.ZERO, 8)
	b.cyl(at + UP * (h + 0.7), r * 1.36, 0.35, BRASS, Vector3.ZERO, 8)
	b.cone(at + UP * (h + 0.8 + r * 2.3), r * 1.12, r * 4.6, Color("4a2f5e"))
	b.crystal(at + UP * (h + r * 5.0), r * 0.13, r * 1.0, CRIMSON)
	for i in 4:
		var u := Basis(UP, PI * 0.5 * i + PI * 0.25) * Vector3(0, 0, r * 1.15)
		b.cone(at + u + UP * (h + 1.6 + r * 0.5), r * 0.2, r * 1.5, color.lightened(0.2))
	for i in windows:
		b.box(at + Vector3(0, h * (0.36 + 0.36 * i), r * 0.94), Vector3(r * 0.34, h * 0.12, 0.3), Color("ff7a5a", 0.75), Vector3.ZERO, true)


static func _throne_castle(k: DecorKit, b: DecorKit.Brush) -> void:
	var stone := DUSK.darkened(0.16)
	# The crag it grows from.
	for i in 9:
		b.rock(Vector3((i - 4) * 9.5, 1.0, 3 - 0.35 * absf(i - 4.0)), Vector3(15, 8 + 3 * sin(i * 1.9), 15), OBSIDIAN.lightened(0.05 * (i % 3)), Vector3(0, i * 43, 0))
	# Curtain walls with gilded merlons.
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 23, 8, 6), Vector3(26, 14, 4), stone)
		b.box(Vector3(side * 23, 15.2, 6), Vector3(26.4, 0.5, 4.6), BRASS)
		for j in 7:
			b.box(Vector3(side * (11.5 + j * 3.8), 16.4, 7.4), Vector3(1.9, 2.0, 1.1), stone.lightened(0.14))
		for j in 4:
			b.shape("taper", Vector3(side * (13.5 + j * 6.2), 6.5, 8.6), Vector3(2.4, 13, 3.0), stone.lightened(0.07), Vector3.ZERO, false, 3)
			b.box(Vector3(side * (16.6 + j * 6.2), 9.0, 8.05), Vector3(1.0, 4.4, 0.2), Color("ff7a5a", 0.75), Vector3.ZERO, true)
		_night_tower(b, Vector3(side * 37, 0, 5), 24, 4.2, stone)
		_night_tower(b, Vector3(side * 10.6, 0, 7), 21, 3.0, stone.lightened(0.05))
		_night_tower(b, Vector3(side * 19, 0, -8), 36, 3.6, stone.lightened(0.03), 3)
		# Flying buttresses to the keep.
		for y in [22.0, 30.0]:
			b.limb([Vector3(side * 18, y - 1, -8), Vector3(side * 13, y + 3.2, -9), Vector3(side * 7, y + 4.6, -9.5)], 0.8, 0.6, stone.lightened(0.14), false, 5, 3)
		b.cloth(Vector3(side * 6.4, 11.5, 9.2), Vector3(2.2, 10.0, 0.08), CRIMSON, JapanKit.hanging_weight(17.0, 40.0))
	# The gate, and the keep with the black sun for its rose window.
	b.box(Vector3(0, 11, 5.5), Vector3(17, 18, 5), stone.lightened(0.04))
	b.box(Vector3(0, 20.4, 5.5), Vector3(18, 0.8, 6), BRASS)
	b.limb([Vector3(-3.9, 2, 8.4), Vector3(-3.7, 8.4, 8.4), Vector3(0, 13.6, 8.4), Vector3(3.7, 8.4, 8.4), Vector3(3.9, 2, 8.4)], 0.62, 0.62, BRASS, false, 5)
	b.shape("dome", Vector3(0, 2.0, 7.8), Vector3(7.0, 11.0, 1.2), Color("5a1a34"), Vector3.ZERO, true)
	b.box(Vector3(0, 24, -9), Vector3(17, 44, 13), stone)
	b.box(Vector3(0, 33, -9), Vector3(17.8, 0.8, 13.8), BRASS)
	b.box(Vector3(0, 46.2, -9), Vector3(18.4, 1.0, 14.4), BRASS)
	b.roof(Vector3(0, 54.0, -9), 18, 14, 15, Color("4a2f5e"), 0.12)
	for x in [-8.2, 8.2]:
		_night_tower(b, Vector3(x, 26, -3.4), 24, 1.7, stone.lightened(0.1), 1)
	b.crystal(Vector3(0, 60.5, -9), 0.6, 7.0, CRIMSON)
	b.ring(Vector3(0, 39.0, -2.2), 5.0, 0.7, BRASS, Vector3(90, 0, 0))
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 39, -2.3))
	_plate(b, Vector3.ZERO, 0.0, 4.8, Color("ff9a5c", 0.7), 0, TAU, 24, true)
	_plate(b, Vector3(0, 0.15, 0), 0.0, 3.5, Color("1a1230"), 0, TAU, 24, true)
	_home(b)
	for x in [-4.6, 0.0, 4.6]:
		b.box(Vector3(x, 27.0, -2.3), Vector3(1.5, 7.0, 0.2), Color("ff7a5a", 0.75), Vector3.ZERO, true)
	if k.q > 0:
		b.curtain([Vector3(-46, 0, 16), Vector3(-24, 0, 18), Vector3(0, 0, 19), Vector3(24, 0, 18), Vector3(46, 0, 16)], 15.0, Color("b04a78"), Color("6a4ab0"), 0.3)


## Broken isles hanging over the edge of the realm, each moored by chains.
static func _chained_isles(b: DecorKit.Brush) -> void:
	for one in [[-66, 17, -30, 8.5], [-72, 27, 8, 6.5], [-52, 21, -58, 6.0], [70, 20, 14, 8.0], [58, 29, 44, 6.0], [-22, 25, -78, 6.5], [6, 18, 74, 7.0]]:
		var at := Vector3(one[0], one[1], one[2])
		var r: float = one[3]
		b.xform = Transform3D(Basis(UP, atan2(-at.x, -at.z)), at)
		b.rock(Vector3(0, -r * 0.42, 0), Vector3(r * 2.0, r * 1.3, r * 1.7), OBSIDIAN.lightened(0.08), Vector3(180, 0, 0))
		b.shape("rock", Vector3(0, 0.1, 0), Vector3(r * 1.9, r * 0.3, r * 1.6), Color("6a5c96"), Vector3(0, 30, 0), false, 0)
		for i in 3:
			b.cyl(Vector3((i - 1) * r * 0.5, 1.5 + i, -r * 0.2), 0.5, 3.0 + 2.0 * i, PLUM.darkened(0.15), Vector3(4 * i, 0, 3 - 4 * i), 6)
		b.box(Vector3(r * 0.25, 5.2, -r * 0.2), Vector3(r * 0.75, 0.6, 1.2), BRASS, Vector3(0, 0, 7))
		b.crystal(Vector3(-r * 0.2, 0.6, r * 0.35), 0.5, 3.2, Color("ff6a7c", 0.6), Vector3(4, 0, 8), true)
		_bush(b, Vector3(r * 0.5, 0.6, r * 0.3), r * 0.3, Color("7a6cb4"))
		for side in [-1.0, 1.0]:
			var top := Vector3(side * r * 0.8, -0.4, r * 0.3)
			var foot := Vector3(side * r * 0.95, -at.y - 0.5, 5.0)
			var links := int(top.distance_to(foot) / 1.35)
			for i in links:
				var p := top.lerp(foot, (i + 0.5) / links) - UP * sin((i + 0.5) / links * PI) * 1.4
				b.box(p, Vector3(0.85, 1.5, 0.26) if i % 2 else Vector3(0.26, 1.5, 0.85), Color("63557c"), Vector3(-8, 0, 0))
	_home(b)


## A needle of black glass banded with gold, a red ember held near its point.
static func _obsidian_spire(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.8, 0), Vector3(8.5, 4.4, 7.5), OBSIDIAN.lightened(0.05))
	b.crystal(Vector3(0, 0, 0), 2.1, 23, OBSIDIAN.lightened(0.1))
	b.crystal(Vector3(2.3, 0, 0.8), 1.2, 13, Color("433764"), Vector3(4, 0, -10))
	b.crystal(Vector3(-2.2, 0, 1.0), 1.1, 10, Color("4d3f72"), Vector3(6, 0, 13))
	b.crystal(Vector3(0.6, 0, 2.4), 0.8, 6.5, CRIMSON.darkened(0.12), Vector3(16, 0, -6))
	for y in [5.5, 11.5]:
		b.cyl(Vector3(0, y, 0), 1.75 + y * 0.03, 0.5, BRASS, Vector3.ZERO, 6)
	for i in 3:
		var u := Basis(UP, TAU * i / 3.0) * Vector3(0, 0, 1)
		b.limb([UP * 15.5 + u * 1.9, UP * 17.6 + u * 3.0, UP * 20.5 + u * 2.4, UP * 22.5 + u * 1.2], 0.28, 0.06, BRASS, false, 4)
	b.crystal(Vector3(0, 23.4, 0), 0.7, 3.2, Color("ff5a6c", 0.55), Vector3.ZERO, true)


## A pointed arch of black stone, thorned with gold, the eclipse at its crown.
static func _night_arch(b: DecorKit.Brush) -> void:
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 4.2, 0.25, 0), Vector3(1.5, 0.5, 1.5), OBSIDIAN)
		b.cyl(Vector3(side * 4.2, 1.7, 0), 0.4, 2.6, DUSK, Vector3.ZERO, 6)
		b.cyl(Vector3(side * 4.2, 0.62, 0), 0.52, 0.22, BRASS, Vector3.ZERO, 6)
		b.cyl(Vector3(side * 4.2, 3.05, 0), 0.54, 0.24, BRASS, Vector3.ZERO, 6)
		b.limb([Vector3(side * 4.2, 3.1, 0), Vector3(side * 3.9, 4.4, 0), Vector3(side * 2.6, 5.7, 0), Vector3(0, 6.9, 0)], 0.34, 0.24, DUSK, false, 6, 3)
		b.cone(Vector3(side * 4.2, 4.0, 0), 0.24, 1.7, OBSIDIAN.lightened(0.15))
		for i in 3:
			b.cone(Vector3(side * (3.9 - i * 1.1), 4.8 + i * 0.62, 0), 0.13, 0.75, BRASS, Vector3(0, 0, -side * (55 - i * 12)))
		b.box(Vector3(side * 4.2, 2.1, 0.44), Vector3(0.52, 1.6, 0.05), CRIMSON)
	b.cyl(Vector3(0, 7.0, 0), 0.75, 0.2, BRASS, Vector3(90, 0, 0), 12)
	b.cyl(Vector3(0, 7.0, 0), 0.56, 0.3, OBSIDIAN, Vector3(90, 0, 0), 12)
	for i in 8:
		b.leaf(Vector3(cos(TAU * i / 8.0) * 0.7, 7.0 + sin(TAU * i / 8.0) * 0.7, 0), 0.26, 0.6, EMBER, Vector3(-rad_to_deg(TAU * i / 8.0), 90, 0))


static func _eclipse_gate(b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.018, 0), 1.4, 3.0, Color("453868"), 0, TAU, 28, false, 0)
	_plate(b, Vector3(0, 0.022, 0), 2.65, 2.85, BRASS, 0, TAU, 28, false, 0)
	_rays(b, Vector3(0, 0.026, 0), 12, 1.45, 2.6, 0.4, CRIMSON)
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 2.7, 0.25, -1.0), Vector3(1.2, 0.5, 1.2), OBSIDIAN)
		b.crystal(Vector3(side * 2.7, 0.3, -1.0), 0.42, 4.6, Color("4d3f72"), Vector3(0, 0, side * -4))
		b.cyl(Vector3(side * 2.75, 1.6, -1.0), 0.46, 0.2, BRASS, Vector3.ZERO, 6)
		b.limb([Vector3(side * 3.0, 0.4, -1.3), Vector3(side * 3.8, 2.4, -1.4), Vector3(side * 3.3, 4.6, -1.3), Vector3(side * 1.9, 5.8, -1.1)], 0.3, 0.04, OBSIDIAN.lightened(0.12), false, 6)
		b.crystal(Vector3(side * 2.2, 0, -0.4), 0.16, 0.9, Color("ff6a7c", 0.6), Vector3(12, 0, side * -14), true)


static func _torch(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.14, 0), 0.42, 0.28, OBSIDIAN, Vector3.ZERO, 6)
	b.shape("taper", Vector3(0, 0.95, 0), Vector3(0.34, 1.6, 0.34), DUSK, Vector3.ZERO, false, 3)
	b.cyl(Vector3(0, 0.38, 0), 0.24, 0.12, BRASS, Vector3.ZERO, 6)
	for i in 4:
		b.leaf(Vector3(0, 1.62, 0), 0.26, 0.6, BRASS, Vector3(-52, i * 90, 0))
	b.crystal(Vector3(0, 1.72, 0), 0.2, 0.75, Color("ff8a3e", 0.3), Vector3.ZERO, true)
	b.crystal(Vector3(0.02, 1.74, 0.06), 0.11, 0.48, Color("ffe08a", 0.3), Vector3.ZERO, true)
	b.pool(Vector3(0, 0.06, 0), 2.2, Color("ff9a56"), 0.42, 12)


## Pale flowers that open to the dark sun, each with a lit heart.
static func _moonflowers(b: DecorKit.Brush) -> void:
	for i in 7:
		var a := i * 2.4
		var r := 0.95 * sqrt((i + 0.3) / 7.0)
		var at := Vector3(cos(a) * r, 0.24 + 0.1 * sin(i * 1.9), sin(a) * r)
		var tone: Color = [Color("c9ccff"), Color("f3e6ff"), Color("b79cf0"), Color("e8809c")][i % 4]
		for p in 6:
			b.leaf(at, 0.2, 0.34, tone, Vector3(-18, p * 60 + i * 20, 0))
		b.leaf(at + Vector3(0, 0.05, -0.1), 0.2, 0.2, Color("ffe9a0"), Vector3(5, 0, 0))
	for i in 10:
		var a := i * 2.05 + 0.6
		var r := 1.05 * sqrt((i + 0.3) / 10.0)
		b.leaf(Vector3(cos(a) * r, 0, sin(a) * r), 0.24, 0.5, Color("4f6a94") if i % 2 else Color("5a5a9c"), Vector3(-34 - 12 * sin(i), i * 100, 0))


static func _night_grass(b: DecorKit.Brush) -> void:
	for i in 8:
		b.leaf(Vector3(sin(i * 2.0) * 0.12, 0, cos(i * 2.6) * 0.12), 0.13, 0.52 + 0.12 * sin(i * 3.0), [Color("7a78bc"), Color("9084c8"), Color("6a86b8")][i % 3], Vector3(-42 - 16 * sin(i * 1.7), i * 45, 0))


static func _fallen_pillar(b: DecorKit.Brush) -> void:
	b.box(Vector3(-0.9, 0.18, -0.3), Vector3(1.3, 0.36, 1.3), DUSK, Vector3(0, 12, 0))
	b.cyl(Vector3(-0.9, 0.75, -0.3), 0.42, 0.9, PLUM, Vector3(0, 12, 5), 8)
	b.cyl(Vector3(-0.9, 0.44, -0.3), 0.5, 0.14, BRASS, Vector3(0, 12, 0), 8)
	b.cyl(Vector3(0.75, 0.36, 0.35), 0.4, 1.9, PLUM, Vector3(90, 62, 0), 8)
	b.rock(Vector3(0.1, 0.12, -0.9), Vector3(0.8, 0.5, 0.7), DUSK.lightened(0.05), Vector3(0, 40, 0))
	for i in 7:
		b.leaf(Vector3(-0.3, 0, 0.6), 0.24, 0.8, Color("6f74b8"), Vector3(-36, i * 51, 0))
	b.crystal(Vector3(1.5, 0, -0.5), 0.13, 0.75, CRIMSON, Vector3(10, 0, -16))


## A standing glass in a gothic frame that shows another sky.
static func _dark_mirror(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.14, 0), Vector3(1.6, 0.28, 0.8), OBSIDIAN)
	b.xform = b.xform * Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3(1, 1, 1)), Vector3(0, 1.55, 0))
	var glass := Transform3D(b.xform.basis * Basis.from_scale(Vector3(0.62, 1, 1.0)), b.xform.origin)
	b.xform = glass
	_plate(b, Vector3(0, 0.07, 0), 0.0, 1.16, Color("2a2f78", 0.75), 0, TAU, 18, true)
	_plate(b, Vector3(0.12, 0.085, -0.1), 0.0, 0.7, Color("5a5fc4", 0.65), 0, TAU, 14, true)
	_plate(b, Vector3(0.2, 0.1, -0.3), 0.0, 0.26, Color("e6e4ff", 0.7), 0, TAU, 10, true)
	b.ring(Vector3.ZERO, 1.2, 0.16, BRASS)
	b.xform = Transform3D.IDENTITY
	for side in [-1.0, 1.0]:
		b.limb([Vector3(side * 0.5, 0.2, 0), Vector3(side * 0.95, 1.2, -0.08), Vector3(side * 0.75, 2.4, -0.05), Vector3(side * 0.2, 3.1, 0)], 0.1, 0.03, DUSK, false, 5)
	b.crystal(Vector3(0, 2.75, 0), 0.13, 0.6, CRIMSON)


## The bone soldiers': leaning headstones, ribs breaking the ground, a bone wheel.
static func _bone_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.0, Color("544878"), BRASS, Color("3a2f58"))
	_rays(b, Vector3(0, 0.024, 0), 8, 1.4, 4.8, 0.7, Color("d8cbb8"), 0.0, 0.8)
	_plate(b, Vector3(0, 0.026, 0), 1.0, 1.45, Color("d8cbb8"), 0, TAU, 24, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 3 == 0:
			for side in [-1.0, 1.0]:
				for j in 3:
					b.limb([Vector3(side * 0.25, 0, (j - 1) * 0.6), Vector3(side * 1.0, 0.7, (j - 1) * 0.6), Vector3(side * 0.95, 1.5 - j * 0.15, (j - 1) * 0.55), Vector3(side * 0.3, 2.0 - j * 0.2, (j - 1) * 0.5)], 0.11, 0.04, Color("e6dbc4"), false, 5)
			b.cyl(Vector3(0, 0.1, 0), 0.12, 2.0, Color("cdbfa6"), Vector3(90, 0, 0), 5)
		else:
			var lean := 7.0 * sin(i * 2.4)
			b.box(Vector3(0, 0.1, 0), Vector3(1.3, 0.2, 0.8), OBSIDIAN)
			b.box(Vector3(0, 0.75, 0), Vector3(0.9, 1.15, 0.28), PLUM, Vector3(0, 0, lean))
			b.cyl(Vector3(-0.022 * lean, 1.3, 0), 0.45, 0.28, PLUM, Vector3(90, 0, 0), 10)
			b.cyl(Vector3(0, 0.95, 0.15), 0.2, 0.06, BRASS, Vector3(90, 0, 0), 8)
			b.shape("rock", Vector3(0.6, 0.22, 0.5), Vector3(0.42, 0.42, 0.46), Color("e6dbc4"), Vector3(0, i * 40, 0), false, 0)
			b.crystal(Vector3(-0.55, 0.05, 0.55), 0.07, 0.42, Color("ff8a4a", 0.35), Vector3.ZERO, true)
	_home(b)


## The night thieves': black tents, blades driven into the ground, crossed crescents.
static func _rogue_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.2, Color("3f3764"), CRIMSON, Color("6d5c92"))
	for i in 3:
		var a := TAU * i / 3.0
		var at := Vector3(cos(a) * 2.6, 0.024, sin(a) * 2.6)
		_plate(b, at, 0.0, 1.75, Color("d9d4f2"), 0, TAU, 24, false, 0)
		_plate(b, at + Vector3(cos(a) * 0.65, 0.004, sin(a) * 0.65), 0.0, 1.5, Color("3f3764"), 0, TAU, 24, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.5)
		if i % 2 == 0:
			b.add(DecorKit.shape_arrays("taper"), JapanKit.place(Vector3(0, 1.05, -0.1), Vector3(3.2, 2.1, 2.8), Vector3(0, 30, 0)), Color("4a3e70"), false, Callable(), 0)
			b.cone(Vector3(0, 2.4, -0.1), 0.95, 1.0, CRIMSON.darkened(0.1))
			b.crystal(Vector3(0, 2.7, -0.1), 0.07, 0.6, BRASS)
			b.shape("dome", Vector3(0, 0, 0.95), Vector3(1.1, 1.5, 0.7), Color("ff8a4a", 0.5), Vector3.ZERO, true)
			for side in [-1.0, 1.0]:
				b.limb([Vector3(side * 0.95, 0, 1.35), Vector3(side * 0.6, 1.0, 1.0), Vector3(0, 1.9, 0.7)], 0.1, 0.07, BRASS, false, 4)
		else:
			for j in 3:
				var x := (j - 1) * 0.6
				b.leaf(Vector3(x, 1.25 + 0.2 * (j % 2), 0), 0.24, 1.3, Color("d5d3ea"), Vector3(90 + 8 * (j - 1), 0, 0))
				b.box(Vector3(x, 1.27 + 0.2 * (j % 2), 0), Vector3(0.44, 0.08, 0.12), BRASS)
				b.cyl(Vector3(x, 1.45 + 0.2 * (j % 2), 0), 0.05, 0.32, CRIMSON, Vector3.ZERO, 5)
			b.rock(Vector3(0, 0.1, 0), Vector3(2.0, 0.6, 0.9), OBSIDIAN.lightened(0.1))
	_home(b)


## The new-moon mages': a lit circle, candles, open books and two dark glasses.
static func _mage_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.4, Color("352c5c"), Color("a898f0"), Color("6d5c92"))
	_plate(b, Vector3(0, 0.024, 0), 4.6, 4.72, Color("ff8aa0", 0.7), 0, TAU, 40, true)
	_plate(b, Vector3(0, 0.024, 0), 2.1, 2.2, Color("c4b8ff", 0.7), 0, TAU, 32, true)
	var v := PackedVector3Array()
	for i in 7:
		var p := Vector3(cos(TAU * i / 7.0), 0, sin(TAU * i / 7.0)) * 4.6 + UP * 0.026
		var e := Vector3(cos(TAU * (i + 3) / 7.0), 0, sin(TAU * (i + 3) / 7.0)) * 4.6 + UP * 0.026
		var n := (e - p).cross(UP).normalized() * 0.055
		v.append_array([p + n, p - n, e + n, p - n, e - n, e + n])
	_sheet(b, v, Color("c4b8ff", 0.7), true)
	_plate(b, Vector3(0, 0.028, 0), 0.0, 1.2, Color("e8e2ff"), 0, TAU, 24, false, 0)
	_plate(b, Vector3(0.35, 0.031, -0.2), 0.0, 1.05, Color("352c5c"), 0, TAU, 24, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 3 == 0:
			b.box(Vector3(0, 0.12, 0), Vector3(1.0, 0.24, 0.8), OBSIDIAN)
			b.shape("taper", Vector3(0, 0.7, 0), Vector3(0.5, 1.1, 0.5), DUSK, Vector3.ZERO, false, 3)
			for side in [-1.0, 1.0]:
				b.box(Vector3(side * 0.36, 1.42, 0.05), Vector3(0.74, 0.1, 0.9), Color("f2e8d4"), Vector3(24, 0, side * 12))
				b.box(Vector3(side * 0.37, 1.35, 0.03), Vector3(0.82, 0.06, 0.98), CRIMSON.darkened(0.1), Vector3(24, 0, side * 12))
			b.crystal(Vector3(0, 1.8, 0), 0.13, 0.6, Color("c4b8ff", 0.5), Vector3.ZERO, true)
		else:
			b.rock(Vector3(0, 0.12, 0), Vector3(1.9, 0.5, 1.2), DUSK, Vector3(0, i * 50, 0))
			for j in 5:
				var h := 0.4 + 0.5 * absf(sin(j * 1.7 + i))
				var at := Vector3((j - 2) * 0.36, 0.25, 0.22 * sin(j * 2.6))
				b.cyl(at + UP * h * 0.5, 0.1, h, Color("eadfe6"), Vector3.ZERO, 6)
				b.crystal(at + UP * h, 0.06, 0.3, Color("ff9a5a", 0.3), Vector3.ZERO, true)
	_home(b)


## The dark knights': racks, braziers and shields about a black-sun shield in the floor.
static func _knight_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.2, Color("6a5a8e"), BRASS, Color("3a2f58"))
	_rays(b, Vector3(0, 0.024, 0), 12, 2.2, 4.9, 1.0, CRIMSON, 0.0, 0.25)
	_plate(b, Vector3(0, 0.026, 0), 0.0, 2.5, BRASS, 0, TAU, 28, false, 0)
	_plate(b, Vector3(0, 0.030, 0), 0.0, 2.1, OBSIDIAN, 0, TAU, 28, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		match i % 3:
			0:
				b.box(Vector3(0, 0.1, 0), Vector3(2.1, 0.2, 0.6), OBSIDIAN)
				for x in [-0.95, 0.95]:
					b.cyl(Vector3(x, 0.8, 0), 0.08, 1.5, DUSK, Vector3.ZERO, 5)
				b.box(Vector3(0, 1.35, 0), Vector3(2.2, 0.12, 0.14), BRASS)
				for j in 4:
					var x := (j - 1.5) * 0.45
					b.leaf(Vector3(x, 1.15, 0.12), 0.22, 1.0, Color("cfcfe6"), Vector3(78, 0, 0))
					b.box(Vector3(x, 1.2, 0.12), Vector3(0.34, 0.07, 0.1), BRASS)
					b.cyl(Vector3(x, 1.5, 0.08), 0.045, 0.4, CRIMSON, Vector3.ZERO, 5)
			1:
				b.cyl(Vector3(0, 0.1, 0), 0.5, 0.2, OBSIDIAN, Vector3.ZERO, 8)
				for j in 3:
					var u := Basis(UP, TAU * j / 3.0) * Vector3(0, 0, 1)
					b.limb([u * 0.6, u * 0.25 + UP * 0.6, u * 0.55 + UP * 1.1], 0.08, 0.06, BRASS, false, 4)
				b.shape("dome", Vector3(0, 1.2, 0), Vector3(1.3, 0.55, 1.3), DUSK, Vector3(180, 0, 0), false, 0)
				for j in 3:
					b.crystal(Vector3(0.24 * (j - 1), 1.1, 0.1 * (j % 2)), 0.2, 0.9 - 0.2 * absf(j - 1.0), Color("ff7a3a", 0.3) if j != 1 else Color("ffd070", 0.3), Vector3(0, 0, (1 - j) * 12), true)
				b.pool(Vector3(0, 0.06, 0), 2.3, Color("ff9a56"), 0.36, 12)
			_:
				b.box(Vector3(0, 0.12, 0), Vector3(1.3, 0.24, 0.7), OBSIDIAN)
				b.cyl(Vector3(0, 0.98, 0), 0.72, 0.14, BRASS, Vector3(78, 0, 0), 10)
				b.cyl(Vector3(0, 1.0, 0.07), 0.58, 0.12, CRIMSON, Vector3(78, 0, 0), 10)
				b.crystal(Vector3(0, 0.98, 0.1), 0.17, 0.5, BRASS, Vector3(78, 0, 0))
	_home(b)


## The wraiths': wells of pale fire under broken hoods, a spiral drawn to the middle.
static func _wraith_camp(b: DecorKit.Brush, ring: Array[float]) -> void:
	_floor(b, 6.4, Color("3c4a80"), MOON, Color("6d5c92"))
	for arm in 4:
		var v := PackedVector3Array()
		for i in 12:
			var pts: Array = []
			for j in [i, i + 1]:
				var t: float = j / 12.0
				var a: float = TAU * arm / 4.0 - t * 3.0
				for o in [-0.3, 0.3]:
					var r: float = 0.6 + t * 4.4 + float(o) * sin(t * PI)
					pts.append(Vector3(cos(a) * r, 0.025, sin(a) * r))
			v.append_array([pts[0], pts[1], pts[2], pts[1], pts[3], pts[2]])
		_sheet(b, v, Color("aebcf4") if arm % 2 else Color("e6e4ff"), false, 0)
	_plate(b, Vector3(0, 0.027, 0), 0.0, 0.9, Color("e6e4ff"), 0, TAU, 20, false, 0)
	for i in ring.size():
		_on(b, ring[i], 10.4)
		if i % 2 == 0:
			b.cyl(Vector3(0, 0.35, 0), 0.95, 0.7, DUSK, Vector3.ZERO, 8)
			b.cyl(Vector3(0, 0.72, 0), 1.05, 0.14, PLUM, Vector3.ZERO, 8)
			_plate(b, Vector3(0, 0.81, 0), 0.0, 0.78, Color("a9ecff", 0.6), 0, TAU, 8, true)
			b.crystal(Vector3(0, 0.85, 0), 0.26, 1.2, Color("c8f2ff", 0.3), Vector3.ZERO, true)
			for side in [-1.0, 1.0]:
				b.limb([Vector3(side * 0.95, 0.6, -0.2), Vector3(side * 1.0, 1.7, -0.3), Vector3(side * 0.35, 2.5, -0.2)], 0.13, 0.05, OBSIDIAN.lightened(0.15), false, 5)
			b.pool(Vector3(0, 0.06, 0), 2.3, Color("8fd0ff"), 0.4, 12)
		else:
			b.box(Vector3(0, 0.25, 0), Vector3(1.0, 0.5, 1.9), DUSK, Vector3(0, 70, 0))
			b.box(Vector3(0.2, 0.6, 0.15), Vector3(1.05, 0.16, 1.95), PLUM, Vector3(0, 84, 6))
			b.cyl(Vector3(0.2, 0.7, 0.15), 0.24, 0.06, BRASS, Vector3(0, 0, 6), 8)
			b.crystal(Vector3(-0.95, 0.05, 0.4), 0.08, 0.5, Color("a9ecff", 0.35), Vector3.ZERO, true)
	_home(b)


## The eclipse king's: the black sun and its corona on the floor, a crown of black claws,
## and the throne with the burning ring behind it.
static func _eclipse_court(c: Dictionary, b: DecorKit.Brush) -> void:
	_plate(b, Vector3(0, 0.010, 0), 0.0, 10.7, Color("4a3e70"), 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.014, 0), 9.7, 10.4, OBSIDIAN, 0, TAU, 48, false, 0)
	_plate(b, Vector3(0, 0.017, 0), 9.45, 9.65, BRASS, 0, TAU, 48, false, 0)
	_rays(b, Vector3(0, 0.017, 0), 16, 4.0, 9.2, 1.7, CRIMSON.darkened(0.08), 0.0, 0.2)
	_rays(b, Vector3(0, 0.021, 0), 16, 4.0, 7.6, 1.2, Color("f0a050"), PI / 16.0, 0.2)
	_plate(b, Vector3(0, 0.024, 0), 0.0, 4.7, Color("ffd98a"), 0, TAU, 40, false, 0)
	_plate(b, Vector3(0.12, 0.028, 0.1), 0.0, 4.25, Color("1f1734"), 0, TAU, 40, false, 0)
	_plate(b, Vector3(0.12, 0.031, 0.1), 2.7, 2.82, Color("7a3a5c"), 0, TAU, 32, false, 0)
	_rays(b, Vector3(0.12, 0.032, 0.1), 8, 0.0, 2.2, 0.6, Color("7a3a5c"), 0.0, 0.3)
	for a in _ring(c, c.boss, 12.5, 18, 0.4, 0.1, 3.0, 11.4):
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.34:
			continue
		var north := maxf(0.0, -sin(a))
		_on(b, a, 12.5, 0.75 + north * 0.75)
		b.rock(Vector3(0, 0.1, 0), Vector3(1.6, 0.8, 1.3), OBSIDIAN.lightened(0.06), Vector3(0, a * 90, 0))
		b.limb([Vector3(0, 0, -0.3), Vector3(0, 1.3, -0.65), Vector3(0, 2.6, -0.3), Vector3(0, 3.5, 0.7)], 0.4, 0.03, Color("4d3f72"), false, 6)
		b.cyl(Vector3(0, 0.95, -0.55), 0.42, 0.16, BRASS, Vector3(-14, 0, 0), 6)
		b.crystal(Vector3(0.5, 0, 0.35), 0.13, 0.85, Color("ff6a7c", 0.55), Vector3(14, 0, -18), true)
	b.xform = Transform3D(Basis.IDENTITY, Vector3(0, 0, -16.4))
	for i in 4:
		b.box(Vector3(0, 0.25 + i * 0.5, 1.9 - i * 0.75), Vector3(10.6 - i * 1.7, 0.5, 5.6 - i * 0.8), DUSK.darkened(0.05) if i % 2 else OBSIDIAN)
		b.box(Vector3(0, 0.5 + i * 0.5, 4.62 - i * 1.15), Vector3(10.4 - i * 1.7, 0.08, 0.1), BRASS)
	b.box(Vector3(0, 2.6, -0.4), Vector3(2.6, 1.2, 1.8), OBSIDIAN)
	b.box(Vector3(0, 3.25, -0.3), Vector3(2.2, 0.2, 1.7), CRIMSON)
	b.box(Vector3(0, 5.0, -1.2), Vector3(2.6, 4.6, 0.5), OBSIDIAN.lightened(0.05))
	b.box(Vector3(0, 4.9, -0.92), Vector3(1.6, 3.4, 0.12), CRIMSON)
	b.ring(Vector3(0, 7.6, -1.7), 3.4, 0.4, BRASS, Vector3(90, 0, 0))
	for i in 14:
		var a := TAU * i / 14.0
		b.leaf(Vector3(cos(a) * 3.6, 7.6 + sin(a) * 3.6, -1.7), 0.9, 2.4 if i % 2 else 1.4, Color("ff8a4e", 0.5) if i % 2 else Color("ffd27a", 0.5), Vector3(-rad_to_deg(a), 90, 0), true)
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 1.45, 3.4, -0.2), Vector3(0.45, 1.0, 1.9), BRASS)
		b.cone(Vector3(side * 1.35, 8.2, -1.2), 0.3, 2.2, OBSIDIAN.lightened(0.12))
		b.crystal(Vector3(side * 4.4, 0.4, 0.2), 0.75, 7.0, Color("4d3f72"), Vector3(0, 0, side * -9))
		b.crystal(Vector3(side * 5.6, 0.2, 0.9), 0.5, 4.4, CRIMSON.darkened(0.1), Vector3(6, 0, side * -18))
	b.pool(Vector3(0, 2.3, 1.0), 4.6, Color("ff8a6a"), 0.4, 14)
	_home(b)
