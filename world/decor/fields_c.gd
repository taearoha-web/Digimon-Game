extends RefCounted
## The decorations of the last three hunting fields (see [MapDecor] and [DecorKit]):
##   sky    the fallen city of clouds: marble, azure and gold on a sage and gold ground;
##   abyss  the hell fortress: black iron and bone on basalt split by ember cracks;
##   void   the cosmic ruin: indigo stone, silver and gold inlay, cyan star light.
## Each map has its colossal landmarks past the rim, a dressed way, a court at its spawn and
## its boss, and one scene (one mesh) per camp that tells the camp's name. Tall pieces stand
## on the north side of ways and camps, where the game's camera never has them in front of
## the hero; the south side stays low.

const MARBLE := Color("f4eddc")
const MARBLE_SHADE := Color("c9c4bb")
const AZURE := Color("3c78cc")
const AZURE_DEEP := Color("274c94")
const GOLD := Color("e2a936")
const CLOUD := Color("f6fbff")
const CLOUD_SHADE := Color("b7d0ea")

const BASALT := Color("3b323a")
const BASALT_LIGHT := Color("5d4f58")
const IRON := Color("2a262d")
const BONE := Color("e3d3b4")
const BONE_SHADE := Color("b59f82")
const BLOOD := Color("b3202b")
const EMBER := Color("ff8a2e")
const LAVA := Color("ff7424")
const SOUL := Color("7fe8d8")

const NIGHT := Color("2f2f5e")
const NIGHT_LIGHT := Color("5b5a96")
const SILVER := Color("b9bce0")
const STAR_GOLD := Color("ffc03a")
const CYAN := Color("6fe6ff")
const FLESH := Color("6d3b8e")
const FLESH_LIGHT := Color("b06cc4")

## The field's ways (the zone's own lines, see Zone._build_field): the trail first.
static var _ways: Array[PackedVector2Array] = []


static func build(k: DecorKit) -> void:
	_lay_ways(k)
	# The two warp pads beside the spawn and the far portal.
	k.claim(-62.5, -5.0, 2.6)
	k.claim(64.0, -6.0, 2.6)
	match k.zone_id:
		&"sky":
			await _sky(k)
		&"abyss":
			await _abyss(k)
		&"void":
			await _void(k)


# ---------------------------------------------------------------- places

static func _lay_ways(k: DecorKit) -> void:
	var r := k.radius
	var trail := PackedVector2Array([Vector2(-r, 0), Vector2(-20, 4), Vector2(0, -2), Vector2(26, 6), Vector2(r, 0)])
	_ways = [trail]
	for camp in k.data.get("camps", []):
		if not camp.get("outer", false):
			continue
		var to := Vector2(camp.pos)
		var from := trail[0]
		for p in trail:
			if p.distance_to(to) < from.distance_to(to):
				from = p
		_ways.append(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(3, -3), to]))


static func _way_distance(p: Vector2) -> float:
	var best := INF
	for line in _ways:
		for i in line.size() - 1:
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])))
	return best


## True when a circle is off every way, brook, camp and set piece; `own` is the middle of the
## camp being dressed, whose own clearing does not count.
static func _free(k: DecorKit, x: float, z: float, r: float, own := Vector2.INF) -> bool:
	var p := Vector2(x, z)
	if p.length() > k.radius - 0.5 or _way_distance(p) < r + 2.5:
		return false
	for c in k.water:
		if p.distance_to(Vector2(c.x, c.y)) < r + c.z:
			return false
	for c in k.blocked:
		if own.is_finite() and own.distance_squared_to(Vector2(c.x, c.y)) < 0.01:
			continue
		if p.distance_to(Vector2(c.x, c.y)) < r + c.z:
			return false
	return true


## A free place `out` metres past the edge of the clearing (x, z, r), claimed, relative to its
## middle; INF when something is there. 270 degrees is north, 90 south. The lowest quality
## goes without the pieces on the south side.
static func _by(k: DecorKit, c: Vector3, deg: float, out: float, foot: float) -> Vector3:
	if k.q == 0 and deg > 0.0 and deg < 180.0:
		return Vector3.INF
	var a := deg_to_rad(deg)
	var p := Vector3(cos(a), 0, sin(a)) * (c.z + out)
	if not _free(k, c.x + p.x, c.y + p.z, foot, Vector2(c.x, c.y)):
		return Vector3.INF
	k.claim(c.x + p.x, c.y + p.z, foot)
	return p


## The turn (degrees) that makes a piece's +z look at its clearing's middle from `p`.
static func _face(p: Vector3) -> float:
	return rad_to_deg(atan2(-p.x, -p.z))


## Points every `step` metres along a way: [point, unit direction].
static func _along(line: PackedVector2Array, step: float, start := 0.0) -> Array:
	var out := []
	var left := start
	for i in line.size() - 1:
		var length := line[i].distance_to(line[i + 1])
		var d := (line[i + 1] - line[i]) / length
		while left < length:
			out.append([line[i] + d * left, d])
			left += step
		left -= length
	return out


## Transforms of an edge piece down both sides of the ways (its +x runs along the way, its +z
## points away from it), broken by gaps, off the other ways, the camps and the brook.
static func _edges(k: DecorKit, step: float, off: float, keep: float, main_only := false) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for w in _ways.size():
		if main_only and w > 0:
			break
		for spot in _along(_ways[w], step, step * 0.5):
			for side in [-1.0, 1.0]:
				if k.rng.randf() > (keep if k.q > 0 else keep * 0.55):
					continue
				var d: Vector2 = spot[1]
				var n: Vector2 = Vector2(-d.y, d.x) * float(side)
				var p: Vector2 = spot[0] + n * (off + k.rng.randf_range(-0.12, 0.12))
				if _way_distance(p) < off - 0.3 or p.length() > k.radius - 2.0 or not _open(k, p):
					continue
				if out.any(func(t): return Vector2(t.origin.x, t.origin.z).distance_to(p) < step * 0.8):
					continue
				var yaw := -atan2(d.y, d.x) + (PI if side < 0.0 else 0.0) + k.rng.randf_range(-0.05, 0.05)
				out.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0, p.y)))
	return out


## Keeps the zone's trees (planted after this) from standing between the camera and the
## clearings, which it sees from the south. Call last.
static func _aprons(k: DecorKit) -> void:
	for at in [Vector3(21, 36, 4), Vector3(30, 40, 5), Vector3(-66, 10, 4), Vector3(-58, 10, 4), Vector3(-72, 9, 4), Vector3(66, 10, 4), Vector3(58, 9, 4)]:
		k.claim(at.x, at.y, at.z)
	for c in k.data.camps:
		for x in [-5.0, 3.0]:
			k.claim(c.pos.x + x, c.pos.y + float(c.radius) + 4.0, 3.6)


## Off the brook, the camps, the portals and the boss's court (whatever is wider than a way).
static func _open(k: DecorKit, p: Vector2, r := 0.6) -> bool:
	for c in k.blocked:
		if c.z > 2.3 and p.distance_to(Vector2(c.x, c.y)) < c.z + r:
			return false
	for c in k.water:
		if p.distance_to(Vector2(c.x, c.y)) < c.z + r - 0.8:
			return false
	return true


## Lamp and post places: every `step` metres of the trail, on its north side (and its south
## side when `both`), `off` metres from its middle.
static func _posts(k: DecorKit, step: float, off: float, start: float, both := false) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for spot in _along(_ways[0], step, start):
		for side in [-1.0, 1.0] if both else [-1.0]:
			var d: Vector2 = spot[1]
			var p: Vector2 = spot[0] + Vector2(-d.y, d.x) * side * off
			if _free(k, p.x, p.y, 0.5):
				k.claim(p.x, p.y, 0.9)
				out.append(Vector3(p.x, 0, p.y))
	return out


## A backdrop place: `deg` round the rim (0 east, 270 north), `out` metres past the edge.
static func _past(k: DecorKit, deg: float, out: float) -> Vector3:
	var a := deg_to_rad(deg)
	return Vector3(cos(a), 0, sin(a)) * (k.radius + out)


static func _rim_yaw(deg: float) -> float:
	return -deg_to_rad(deg) - PI * 0.5


## Recolours the field's floor, and leans its light: the zone's own are one flat hue.
static func _floor(k: DecorKit, looks: Dictionary, ambient: Color, sun: Color, fog: Color, below := Color(0, 0, 0, 0)) -> void:
	var ground := k.zone.get_node_or_null("Ground") as MeshInstance3D
	if ground and ground.material_override is ShaderMaterial:
		for key in looks:
			(ground.material_override as ShaderMaterial).set_shader_parameter(key, looks[key])
	for child in k.zone.get_children():
		if child is WorldEnvironment and child.environment:
			child.environment.ambient_light_color = ambient
			child.environment.fog_light_color = fog
			if below.a > 0.0 and child.environment.sky and child.environment.sky.sky_material is ProceduralSkyMaterial:
				child.environment.sky.sky_material.ground_bottom_color = below
				child.environment.sky.sky_material.ground_horizon_color = below
		elif child is DirectionalLight3D and child.is_in_group("sun"):
			child.light_color = sun


## Puts away the zone's plain far shapes (cones and slabs, added later in its build) where
## this map's own landmarks take their place.
static func _own_skyline(k: DecorKit) -> void:
	k.zone.child_entered_tree.connect(func(node: Node):
		if node is Node3D and String(node.name).begins_with("Silhouettes"):
			node.visible = false)


## The brook and the coves in this map's own colours; the theme's return with the next map.
static func _brook(k: DecorKit, theme: StringName, deep: Color, shallow: Color, glow: float) -> void:
	RegionArt._water_mats.erase(theme)
	var water := RegionArt._water_material(theme)
	water.set_shader_parameter("deep_color", deep)
	water.set_shader_parameter("shallow_color", shallow)
	water.set_shader_parameter("glow", glow)
	k.root.tree_exiting.connect(func():
		if RegionArt._water_mats.get(theme) == water:
			RegionArt._water_mats.erase(theme))


# ---------------------------------------------------------------- shapes

static func _mesh(b: DecorKit.Brush, v: PackedVector3Array, idx: PackedInt32Array, normal: Vector3, color: Color, glow: bool) -> void:
	var n := PackedVector3Array()
	n.resize(v.size())
	n.fill(normal)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_INDEX] = idx
	b.add(a, Transform3D.IDENTITY, color, glow, Callable(), SurfaceKit.KIND_NONE)


## A flat ring lying on the ground, from `r0` to `r1`, over the arc `a0`..`a1` (degrees).
static func _band(b: DecorKit.Brush, pos: Vector3, r0: float, r1: float, color: Color, a0 := 0.0, a1 := 360.0, glow := false, segments := 40) -> void:
	var count := maxi(2, int(segments * absf(a1 - a0) / 360.0))
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in count + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / count))
		var o := Vector3(cos(a), 0, sin(a))
		v.append(pos + o * r0)
		v.append(pos + o * r1)
		if i > 0:
			var j := i * 2
			idx.append_array([j - 2, j - 1, j, j, j - 1, j + 1])
	_mesh(b, v, idx, Vector3.UP, color, glow)


## A flat ring worn through: arcs of it are missing.
static func _worn(k: DecorKit, b: DecorKit.Brush, pos: Vector3, r0: float, r1: float, color: Color, pieces: int, keep := 0.8, glow := false) -> void:
	for i in pieces:
		if k.rng.randf() < keep:
			var a := 360.0 * i / pieces
			_band(b, pos, r0, r1, color, a + 1.0, a + 360.0 / pieces - 1.0 - k.rng.randf() * 4.0, glow, 48)


## A flat polygon (a fan about its first point's side); normal as given.
static func _poly(b: DecorKit.Brush, points: Array, color: Color, glow := false, normal := Vector3.UP) -> void:
	var v := PackedVector3Array(points)
	var idx := PackedInt32Array()
	for i in range(1, points.size() - 1):
		idx.append_array([0, i, i + 1])
	_mesh(b, v, idx, normal, color, glow)


## A flat star of `tips` points on the ground.
static func _star(b: DecorKit.Brush, pos: Vector3, r: float, inner: float, tips: int, color: Color, glow := false, turn := 0.0) -> void:
	var v := PackedVector3Array([pos])
	var idx := PackedInt32Array()
	for i in tips * 2:
		var a := deg_to_rad(turn) + PI * i / tips
		v.append(pos + Vector3(cos(a), 0, sin(a)) * (r if i % 2 == 0 else inner))
		idx.append_array([0, i + 1, (i + 1) % (tips * 2) + 1])
	_mesh(b, v, idx, Vector3.UP, color, glow)


## A flat ribbon on the ground through `points`, `w` wide in its middle and thin at its ends.
static func _vein(b: DecorKit.Brush, points: Array, w: float, color: Color, glow := false, even := false) -> void:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	var last := points.size() - 1
	for i in points.size():
		var d: Vector3 = (points[mini(i + 1, last)] - points[maxi(i - 1, 0)]).normalized()
		var s := Vector3(-d.z, 0, d.x) * w * 0.5 * (1.0 if even else maxf(0.08, sin(PI * float(i) / last)))
		v.append(points[i] - s)
		v.append(points[i] + s)
		if i > 0:
			var j := i * 2
			idx.append_array([j - 2, j - 1, j, j, j - 1, j + 1])
	_mesh(b, v, idx, Vector3.UP, color, glow)


## A petal or feather from `pos` along `dir`, its broad side to `face`.
static func _petal(b: DecorKit.Brush, pos: Vector3, dir: Vector3, w: float, l: float, color: Color, face := Vector3.BACK, glow := false) -> void:
	var z := dir.normalized()
	var x := face.cross(z).normalized()
	var y := z.cross(x)
	b.add(DecorKit.shape_arrays("leaf"), Transform3D(Basis(x * w, y * l, z * l), pos), color, glow, Callable(), SurfaceKit.KIND_NONE)


## A plain painted ball (no surface texture).
static func _orb(b: DecorKit.Brush, pos: Vector3, size: Vector3, color: Color) -> void:
	b.add(JapanKit.arrays("ball"), JapanKit.place(pos, size, Vector3.ZERO), color, false, Callable(), SurfaceKit.KIND_NONE)


## A chain from `from` to `to`, sagging: links turned a quarter each.
static func _chain(b: DecorKit.Brush, from: Vector3, to: Vector3, link: float, sag: float, color: Color) -> void:
	var count := maxi(3, int(from.distance_to(to) / link))
	var before := from
	for i in range(1, count + 1):
		var t := float(i) / count
		var p := from.lerp(to, t) - Vector3(0, sin(t * PI) * sag, 0)
		var d := (p - before).normalized()
		var x := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
		var y := d.cross(x)
		var wide := i % 2 == 0
		b.add(JapanKit.arrays("box"), Transform3D(Basis(x * link * (0.7 if wide else 0.2), y * link * (0.2 if wide else 0.7), d * link * 1.15), (p + before) * 0.5), color, false, Callable(), 0)
		before = p


## A hanging cloth on a pole with a crossbar: `h` the pole's height, facing +z before `yaw`.
static func _banner(b: DecorKit.Brush, pos: Vector3, yaw: float, h: float, w: float, color: Color, trim: Color, pole: Color) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	var drop := h * 0.62
	b.cyl(pos + Vector3(0, h * 0.5, 0), 0.07 * h / 3.0, h, pole, Vector3.ZERO, 6)
	b.cyl(pos + Vector3(0, 0.12, 0), 0.24 * h / 3.0, 0.24, pole, Vector3.ZERO, 6)
	b.box(pos + Vector3(0, h - 0.12, 0) + turn * Vector3(0, 0, 0.1), Vector3(w * 1.25, 0.1, 0.1), trim, Vector3(0, yaw, 0))
	b.crystal(pos + Vector3(0, h - 0.05, 0), 0.12 * h / 3.0, 0.4, trim)
	var top := pos.y + h - 0.15
	var sway := func(p: Vector3) -> float: return clampf((top - p.y) / drop, 0.0, 1.0)
	b.cloth(Vector3(pos.x, top - drop * 0.5, pos.z) + turn * Vector3(0, 0, 0.12), Vector3(w, drop, 0.03), color, sway, Vector3(0, yaw, 0))
	b.cloth(Vector3(pos.x, top - drop * 0.96, pos.z) + turn * Vector3(0, 0, 0.13), Vector3(w * 1.02, drop * 0.1, 0.04), trim, sway, Vector3(0, yaw, 0))
	b.cloth(Vector3(pos.x, top - drop * 0.42, pos.z) + turn * Vector3(0, 0, 0.14), Vector3(w * 0.34, w * 0.34, 0.04), trim, sway, Vector3(0, yaw, 45))


# ---------------------------------------------------------------- sky

static func _sky(k: DecorKit) -> void:
	_floor(k, {"ground_shadow": Color("6b9088"), "ground_sun": Color("97b487"), "accent_color": Color("cdb765"),
		"accent_amount": 0.4, "soil_color": Color("d6c08c"), "ground_detail": 0.36},
		Color(0.80, 0.87, 0.96), Color(1.0, 0.95, 0.80), Color("c3dcee"), Color("b4cde0"))
	_own_skyline(k)
	_brook(k, &"sky", Color("3f93cf"), Color("a9dcf2"), 0.0)
	# Past the rim: the fallen palace, the sun-dial, the winged wardens, the stair, clouds.
	k.site("FallenPalace", _past(k, -17, 25), _rim_yaw(-17), func(b): _sky_palace(k, b), 0.0)
	await k.pace()
	k.site("SunDial", _past(k, 262, 17), _rim_yaw(262), func(b): _sky_dial(b), 0.0)
	if k.q > 0:
		k.site("WardenNorth", _past(k, 297, 13), _rim_yaw(297), func(b): _sky_angel(b, 2.3, true), 0.0)
	k.site("WardenEast", _past(k, 17, 15), _rim_yaw(17), func(b): _sky_angel(b, 2.5, false), 0.0)
	await k.pace()
	k.site("HeavenStair", _past(k, 196, 12), _rim_yaw(196), func(b): _sky_stair(k, b), 0.0)
	k.site("HangingGardens", _past(k, 92, 15), _rim_yaw(92), func(b): _sky_gardens(k, b), 0.0)
	if k.q > 0:
		k.site("LostGardens", _past(k, 229, 18), _rim_yaw(229), func(b): _sky_gardens(k, b), 0.0)
		k.site("FarGardens", _past(k, 143, 24), _rim_yaw(143), func(b): _sky_gardens(k, b), 0.0)
	var banks: Array[Transform3D] = []
	for t in k.rim(k.n(19, 9), 9.0, 0.3):
		if absf(t.origin.z) > 20.0:
			banks.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(0.8, 1.7)))
	k.scatter("CloudBank", func(b): _cloud(b, Vector3.ZERO, 3.0), banks, [], 0.0, 400.0)
	await k.pace()
	# The way.
	k.scatter("MosaicKerb", func(b): _sky_kerb(b), _edges(k, 3.1, 3.15, 0.8), [], 60.0, 75.0)
	var seals: Array[Transform3D] = []
	for spot in _along(_ways[0], 17.0, 21.0):
		seals.append(Transform3D(Basis(), Vector3(spot[0].x, 0, spot[0].y)))
	k.scatter("WaySeal", func(b): _sky_seal(b, 1.7), seals, [], 60.0, 75.0)
	for x in [-47.0, 47.0]:
		for side in [-1.0, 1.0]:
			k.claim(_on_way(x).x, _on_way(x).z + side * 5.0, 1.4)
	k.scatter("WayLamp", func(b): _sky_lamp(b), _stand(k, _posts(k, 16.0, 4.4, 14.0, k.q > 0)), [], 60.0, 75.0)
	k.scatter("WayBanner", func(b): _banner(b, Vector3.ZERO, 0.0, 3.4, 1.05, AZURE, GOLD, MARBLE_SHADE), _stand(k, _posts(k, 16.0, 5.2, 22.0)), [], 60.0, 75.0)
	for x in [-47.0, 47.0]:
		DecorKit.see_through(k.site("WayArch", _on_way(x), _way_yaw(x), func(b): _sky_arch(b, x < 0.0)).mesh)
	await k.pace()
	k.site("SpawnCourt", Vector3(-66, 0, 0), 0.0, func(b): _sky_court(k, b, Vector3(-66, 0, 5.6)))
	k.site("GateCourt", Vector3(66, 0, 0), 0.0, func(b): _sky_court(k, b, Vector3(66, 0, 5.6)))
	k.site("BossCourt", Vector3(30, 0, 26), 0.0, func(b): _sky_boss(k, b))
	await k.pace()
	for i in k.data.camps.size():
		var c: Dictionary = k.data.camps[i]
		k.site("Camp%d" % i, Vector3(c.pos.x, 0, c.pos.y), 0.0, func(b): _sky_camp(k, b, i, Vector3(c.pos.x, c.pos.y, c.radius)), 52.0)
		await k.pace()
	# Between them: a few clusters, and calm ground.
	var ruins: Array[Transform3D] = []
	_aprons(k)
	for p in k.spots(k.n(9, 4), 2.4, 20.0):
		if _way_distance(Vector2(p.x, p.z)) > 5.0:
			ruins.append(k.put(p, k.rng.randf_range(0.85, 1.2)))
	k.scatter("FallenColumn", func(b): _sky_ruin(b), ruins, [], 60.0, 75.0)
	if k.q > 0:
		var beds: Array[Transform3D] = []
		for p in k.spots(k.n(14), 1.6, 12.0):
			if _way_distance(Vector2(p.x, p.z)) > 4.0:
				beds.append(k.put(p, k.rng.randf_range(0.8, 1.25)))
		k.scatter("AzureBed", func(b): _sky_bed(k, b, Vector3.ZERO, 1.2), beds, [], 50.0, 75.0)


static func _stand(k: DecorKit, at: Array[Vector3], turn := 0.0) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for p in at:
		out.append(k.put(p, 1.0, turn))
	return out


static func _on_way(x: float) -> Vector3:
	var line := _ways[0]
	for i in line.size() - 1:
		if x <= line[i + 1].x:
			var p := line[i].lerp(line[i + 1], (x - line[i].x) / (line[i + 1].x - line[i].x))
			return Vector3(p.x, 0, p.y)
	return Vector3(x, 0, 0)


static func _way_yaw(x: float) -> float:
	var d := _on_way(x + 1.0) - _on_way(x - 1.0)
	return -atan2(d.z, d.x)


static func _column(b: DecorKit.Brush, p: Vector3, r: float, h: float, whole := true, color := MARBLE, trim := GOLD) -> void:
	b.box(p + Vector3(0, r * 0.25, 0), Vector3(r * 3.0, r * 0.5, r * 3.0), color.darkened(0.12))
	b.cyl(p + Vector3(0, r * 0.7, 0), r * 1.25, r * 0.45, trim, Vector3.ZERO, 10)
	b.cyl(p + Vector3(0, h * 0.5 + r * 0.5, 0), r, h - r, color, Vector3.ZERO, 10)
	b.cyl(p + Vector3(0, h * 0.72, 0), r * 1.09, r * 0.35, trim, Vector3.ZERO, 10)
	if whole:
		b.shape("taper", p + Vector3(0, h - r * 0.1, 0), Vector3(r * 3.4, r * 1.3, r * 3.4), trim, Vector3(180, 0, 0))
		b.box(p + Vector3(0, h + r * 0.75, 0), Vector3(r * 3.2, r * 0.5, r * 3.2), color)
	else:
		b.rock(p + Vector3(0, h, 0), Vector3(r * 2.0, r * 1.5, r * 2.0), color.darkened(0.1), Vector3(12, 30, 9))


static func _cloud(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	for spec in [[-1.5, 0.35, 0.2, 1.7], [-0.4, 0.65, -0.2, 2.3], [0.9, 0.5, 0.1, 2.0], [1.9, 0.25, 0.3, 1.4], [0.2, 0.25, 0.8, 1.6]]:
		var w := float(spec[3]) * s
		_orb(b, p + Vector3(spec[0], spec[1], spec[2]) * s, Vector3(w, w * 0.72, w * 0.86), CLOUD)
	_orb(b, p + Vector3(0.1, 0.12, 0.15) * s, Vector3(4.3, 1.1, 2.5) * s, CLOUD_SHADE)


## A floating island: turf on a hanging rock, `w` across.
static func _isle(b: DecorKit.Brush, p: Vector3, w: float, turf: Color, stone: Color) -> void:
	b.shape("rock", p - Vector3(0, w * 0.16, 0), Vector3(w * 1.04, w * 0.4, w * 0.98), stone, Vector3(0, 20, 180), false, SurfaceKit.KIND_STONE)
	b.shape("rock", p - Vector3(w * 0.05, w * 0.42, 0), Vector3(w * 0.6, w * 0.62, w * 0.56), stone.darkened(0.14), Vector3(0, 70, 180), false, SurfaceKit.KIND_STONE)
	b.cone(p - Vector3(-w * 0.16, w * 0.62, w * 0.06), w * 0.14, w * 0.6, stone.darkened(0.22), Vector3(180, 0, 0))
	b.shape("dome", p - Vector3(0, w * 0.01, 0), Vector3(w * 1.02, w * 0.15, w * 0.96), turf, Vector3.ZERO, false, 0)


static func _tree(b: DecorKit.Brush, p: Vector3, h: float, leaf: Color) -> void:
	b.limb([p, p + Vector3(0.08, 0.32, 0) * h, p + Vector3(-0.03, 0.6, 0.02) * h], h * 0.06, h * 0.035, Color("8a7466"))
	b.limb([p + Vector3(0.06, 0.34, 0) * h, p + Vector3(0.26, 0.6, 0.05) * h], h * 0.03, h * 0.015, Color("8a7466"), false, 5)
	for spec in [[0.0, 0.76, 0.0, 0.52], [0.27, 0.64, 0.05, 0.36], [-0.24, 0.6, 0.04, 0.38], [0.04, 0.62, 0.22, 0.34]]:
		_orb(b, p + Vector3(spec[0], spec[1], spec[2]) * h, Vector3(1.0, 0.72, 1.0) * h * float(spec[3]), leaf if spec[3] < 0.5 else leaf.lightened(0.18))


static func _sky_palace(k: DecorKit, b: DecorKit.Brush) -> void:
	b.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(3), 0, deg_to_rad(-6))), Vector3(0, 1, 0))
	b.rock(Vector3(0, -1, -2), Vector3(52, 15, 34), Color("a9a08e"), Vector3(0, 12, 0))
	b.rock(Vector3(-19, 0, 5), Vector3(16, 11, 15), Color("968e80"), Vector3(0, 50, 8))
	for tier in [[19.0, 6.0, 2.4], [16.0, 8.0, 2.0], [13.5, 9.8, 1.8]]:
		b.cyl(Vector3(0, tier[1], 0), tier[0], tier[2], MARBLE_SHADE, Vector3.ZERO, 20)
		b.cyl(Vector3(0, tier[1] + tier[2] * 0.5 - 0.5, 0), tier[0] + 0.25, 0.5, GOLD, Vector3.ZERO, 20)
		_band(b, Vector3(0, tier[1] + tier[2] * 0.5 + 0.03, 0), tier[0] - 1.3, tier[0] - 0.7, AZURE)
	var heights := [19.0, 21.0, 21.0, 21.0, 12.0, 21.0, 21.0, 8.0, 21.0, 21.0, 13.0]
	var before := Vector3.INF
	for i in heights.size():
		var a := deg_to_rad(170.0 + 20.0 * i)
		var p := Vector3(cos(a) * 14.5, 8.5, sin(a) * 14.5)
		var whole: bool = heights[i] > 20.0
		_column(b, p, 1.15, heights[i], whole)
		if whole and before.is_finite():
			var mid := (p + before) * 0.5
			var yaw := -rad_to_deg(atan2(p.z - before.z, p.x - before.x))
			b.box(mid + Vector3(0, 22.6, 0), Vector3(p.distance_to(before) + 2.4, 1.7, 3.0), MARBLE, Vector3(0, yaw, 0))
			b.box(mid + Vector3(0, 23.7, 0), Vector3(p.distance_to(before) + 2.9, 0.5, 3.6), GOLD, Vector3(0, yaw, 0))
		before = p if whole else Vector3.INF
	# The rotunda: an azure dome with gold ribs over six columns.
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		_column(b, Vector3(cos(a) * 6.2, 10.6, sin(a) * 6.2), 0.8, 13.0, true)
	b.cyl(Vector3(0, 25.0, 0), 7.9, 1.6, MARBLE, Vector3.ZERO, 18)
	b.cyl(Vector3(0, 26.0, 0), 8.2, 0.5, GOLD, Vector3.ZERO, 18)
	b.shape("dome", Vector3(0, 26.0, 0), Vector3(15, 17, 15), AZURE, Vector3.ZERO, false, 0)
	for i in 8:
		var a := TAU * i / 8.0
		var o := Vector3(cos(a), 0, sin(a))
		b.limb([Vector3(0, 26, 0) + o * 7.6, Vector3(0, 30.6, 0) + o * 6.5, Vector3(0, 33.4, 0) + o * 3.8, Vector3(0, 34.6, 0)], 0.34, 0.2, GOLD, false, 4)
	b.cyl(Vector3(0, 35.0, 0), 1.3, 1.2, GOLD)
	b.crystal(Vector3(0, 35.4, 0), 0.9, 6.0, GOLD)
	# A tower that broke in two, its top lying at the foot.
	b.cyl(Vector3(-20, 11, -4), 3.4, 20, MARBLE_SHADE, Vector3.ZERO, 12)
	b.cyl(Vector3(-20, 12, -4), 3.7, 0.8, GOLD, Vector3.ZERO, 12)
	b.cyl(Vector3(-20, 18, -4), 3.7, 0.8, AZURE, Vector3.ZERO, 12)
	b.rock(Vector3(-20, 21.5, -4), Vector3(7, 6, 7), MARBLE_SHADE, Vector3(14, 0, 10))
	b.cyl(Vector3(-24, 3.4, 12), 3.0, 13, MARBLE, Vector3(82, 40, 0), 12)
	b.cone(Vector3(-17.5, 3.6, 19.5), 3.7, 7, AZURE, Vector3(82, 40, 0))
	for i in 5:
		b.cyl(Vector3(k.rng.randf_range(8, 24), 1.2, 17 + k.rng.randf_range(-2, 4)), 1.2, 2.6, MARBLE, Vector3(90, k.rng.randf() * 180.0, 0), 10)
	for x in [-8.0, 9.5]:
		b.flow([Vector3(x, 7.4, 16.6), Vector3(x, 7.0, 19.4), Vector3(x, 2.0, 21.2), Vector3(x, -2.5, 21.8)], 4.2, Color("9fdcff"), 0.55)
	b.shaft(Vector3(0, 20, 0), 6.0, 11.0, 46.0, Color("ffe2a0"), 0.2)
	for p in [Vector3(-27, 0, 15), Vector3(25, 0, 14), Vector3(2, -1, 24), Vector3(-12, -1, 25), Vector3(17, 0, 22)]:
		_cloud(b, p, 3.2)


static func _sky_dial(b: DecorKit.Brush) -> void:
	b.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(56), 0, deg_to_rad(14)), EULER_ORDER_ZXY), Vector3(0, 8.6, 0))
	b.cyl(Vector3.ZERO, 15, 2.2, MARBLE_SHADE, Vector3.ZERO, 28)
	b.cyl(Vector3(0, 0.7, 0), 15.4, 0.7, GOLD, Vector3.ZERO, 28)
	b.cyl(Vector3(0, 1.0, 0), 13.6, 0.6, AZURE_DEEP, Vector3.ZERO, 28)
	_band(b, Vector3(0, 1.4, 0), 12.2, 12.8, GOLD)
	_band(b, Vector3(0, 1.4, 0), 8.0, 8.5, GOLD)
	_star(b, Vector3(0, 1.42, 0), 7.2, 2.6, 8, MARBLE)
	_star(b, Vector3(0, 1.5, 0), 5.0, 1.7, 8, GOLD, false, 22.5)
	for i in 12:
		var a := TAU * i / 12.0
		b.box(Vector3(cos(a) * 10.3, 1.6, sin(a) * 10.3), Vector3(2.8, 0.7, 0.7 if i % 3 else 1.4), MARBLE if i % 3 else GOLD, Vector3(0, -rad_to_deg(a), 0))
	_poly(b, [Vector3(0, 1.4, 5.0), Vector3(0, 1.4, -6.5), Vector3(0, 10.5, -8.0)], GOLD, false, Vector3.RIGHT)
	b.limb([Vector3(0, 1.4, 5.2), Vector3(0, 10.8, -8.2)], 0.45, 0.25, GOLD.lightened(0.2), false, 5)
	b.limb([Vector3(0, 1.4, -6.8), Vector3(0, 10.8, -8.2)], 0.35, 0.25, GOLD, false, 5)
	# A crack through the face, and the pieces that came off.
	_vein(b, [Vector3(14, 1.44, 3), Vector3(9, 1.44, 5.4), Vector3(6.4, 1.44, 4.2), Vector3(2.4, 1.44, 8.4), Vector3(-1, 1.44, 14.6)], 1.0, Color("43506a"), false, true)
	b.xform = Transform3D.IDENTITY
	b.rock(Vector3(0, 0.5, -2), Vector3(32, 7, 16), Color("a9a08e"), Vector3(0, 30, 0))
	b.rock(Vector3(13, 1.4, 6), Vector3(6, 3.6, 5), MARBLE_SHADE, Vector3(10, 20, 20))
	b.rock(Vector3(-14, 1.0, 5), Vector3(5, 3, 4), MARBLE_SHADE, Vector3(0, 60, 10))
	_column(b, Vector3(-19, 0, -3), 1.3, 13, true)
	_column(b, Vector3(19.5, 0, -5), 1.3, 8, false)
	for p in [Vector3(-10, 0, 8), Vector3(9, 0, 9.5), Vector3(20, 0, 2), Vector3(-22, 0, 2)]:
		_cloud(b, p, 2.4)


## A robed, winged warden leaning on a sword, about 10 m a scale; `broken` lost a wing.
static func _sky_angel(b: DecorKit.Brush, s: float, broken: bool) -> void:
	b.xform = Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(7.0 if broken else 0.0))).scaled(Vector3.ONE * s), Vector3.ZERO)
	b.box(Vector3(0, 0.6, 0), Vector3(5.2, 1.4, 5.2), MARBLE_SHADE)
	b.box(Vector3(0, 1.5, 0), Vector3(4.4, 0.4, 4.4), GOLD)
	b.box(Vector3(0, 2.0, 0), Vector3(3.9, 0.7, 3.9), MARBLE_SHADE)
	b.box(Vector3(0, 0.75, 2.62), Vector3(2.2, 0.8, 0.1), AZURE)
	_statue(b, Vector3(0, 2.3, 0), broken)
	if broken:
		for i in 3:
			_petal(b, Vector3(3.2 + i * 0.4, 0.3 + i * 0.25, 1.6 + i * 0.5), Vector3(0.8, 0.15, 0.5 - i * 0.4), 1.0, 3.4, MARBLE, Vector3.UP)
	b.xform = Transform3D.IDENTITY
	for p in [Vector3(-6, 0, 5), Vector3(7, 0, 4), Vector3(1, -0.6, 8)]:
		_cloud(b, p, 1.8)


static func _statue(b: DecorKit.Brush, o: Vector3, broken: bool) -> void:
	b.shape("taper", o + Vector3(0, 2.4, 0), Vector3(3.4, 4.8, 3.0), MARBLE)
	for i in 6:
		var x := -1.25 + i * 0.5
		b.limb([o + Vector3(x * 1.05, 0.1, 1.42 - absf(x) * 0.35), o + Vector3(x * 0.52, 4.2, 0.75 - absf(x) * 0.2)], 0.2, 0.09, MARBLE_SHADE if i % 2 else MARBLE, false, 5)
	b.shape("dome", o + Vector3(0, 0, 0), Vector3(3.7, 0.7, 3.3), GOLD, Vector3.ZERO, false, 0)
	b.cyl(o + Vector3(0, 4.55, 0), 0.92, 0.32, GOLD, Vector3.ZERO, 10)
	b.shape("taper", o + Vector3(0, 5.4, 0), Vector3(2.5, 1.9, 1.6), MARBLE, Vector3(180, 0, 0))
	_orb(b, o + Vector3(0, 6.2, 0), Vector3(2.5, 0.9, 1.5), MARBLE)
	b.cyl(o + Vector3(0, 6.6, 0.02), 0.3, 0.6, MARBLE)
	_orb(b, o + Vector3(0, 7.35, 0.05), Vector3(1.1, 1.3, 1.15), MARBLE)
	_orb(b, o + Vector3(0, 7.5, -0.16), Vector3(1.32, 1.4, 1.2), GOLD)
	b.ring(o + Vector3(0, 7.8, -0.55), 1.15, 0.12, GOLD.lightened(0.15), Vector3(80, 0, 0))
	for side in [-1.0, 1.0]:
		b.limb([o + Vector3(side * 1.12, 6.1, 0), o + Vector3(side * 1.35, 5.0, 0.7), o + Vector3(side * 0.16, 4.5, 1.45)], 0.34, 0.22, MARBLE)
		if broken and side > 0.0:
			_petal(b, o + Vector3(0.6, 5.9, -0.6), Vector3(0.9, 0.7, -0.2), 1.0, 1.8, MARBLE_SHADE)
			continue
		b.limb([o + Vector3(side * 0.5, 5.7, -0.6), o + Vector3(side * 2.0, 7.4, -0.95), o + Vector3(side * 3.3, 7.7, -1.0)], 0.34, 0.16, MARBLE)
		for i in 9:
			var t := i / 8.0
			var root := o + Vector3(side * lerpf(0.6, 3.3, t), lerpf(5.9, 7.7, sin(t * PI * 0.5)), -0.98)
			_petal(b, root, Vector3(side * lerpf(0.12, 0.85, t), lerpf(-1.0, -0.35 + t * 0.6, t), -0.05), 0.95, lerpf(3.0, 4.1, sin(t * PI * 0.7)), MARBLE if i % 2 else Color("dfe8f2"))
			_petal(b, root + Vector3(0, 0.05, 0.12), Vector3(side * lerpf(0.12, 0.8, t), lerpf(-1.0, -0.2 + t * 0.5, t), 0), 0.75, 1.6, GOLD if i % 2 else AZURE)
	b.box(o + Vector3(0, 2.3, 1.62), Vector3(0.42, 4.2, 0.14), Color("cfdcea"))
	b.box(o + Vector3(0, 4.35, 1.62), Vector3(1.5, 0.2, 0.26), GOLD)
	b.cyl(o + Vector3(0, 4.8, 1.62), 0.1, 0.8, AZURE_DEEP)


static func _sky_stair(k: DecorKit, b: DecorKit.Brush) -> void:
	for i in 13:
		var p := Vector3(sin(i * 0.32) * 4.0, 1.0 + i * 1.55, -i * 2.3)
		if i in [5, 9]:
			p += Vector3(1.6, -0.8, 0)
		var tilt := Vector3(k.rng.randf_range(-3, 3), k.rng.randf_range(-5, 5), k.rng.randf_range(-5, 5))
		b.box(p, Vector3(7.0, 0.8, 2.5), MARBLE, tilt)
		b.box(p + Vector3(0, 0.3, 1.2), Vector3(7.2, 0.3, 0.3), GOLD, tilt)
		b.rock(p - Vector3(0, 0.9, 0), Vector3(4.6, 1.8, 2.0), MARBLE_SHADE, tilt)
	var top := Vector3(sin(13 * 0.32) * 4.0, 20.6, -33)
	_isle(b, top, 20.0, Color("8fb27c"), Color("a99f8d"))
	for side in [-1.0, 1.0]:
		_column(b, top + Vector3(side * 4.6, 0.8, 0), 1.0, 10.0)
		_cloud(b, top + Vector3(side * 10, -4, 3), 2.2)
		_tree(b, top + Vector3(side * 8, 0.6, -1), 6.0, Color("e8bf5a"))
	var arc := []
	for i in 9:
		var a := PI * i / 8.0
		arc.append(top + Vector3(cos(a) * 4.6, 11.6 + sin(a) * 4.2, 0))
	b.limb(arc, 0.8, 0.8, MARBLE)
	b.limb(arc.map(func(p): return p + Vector3(0, 0.75, 0)), 0.28, 0.28, GOLD, false, 5)
	b.crystal(top + Vector3(0, 16.2, 0), 0.9, 3.4, GOLD)
	b.curtain([top + Vector3(-3.8, 0.8, 0), top + Vector3(-1.9, 0.8, 0.3), top + Vector3(1.9, 0.8, -0.3), top + Vector3(3.8, 0.8, 0)], 13.0, Color("a8e4ff"), Color("ffe9b0"), 0.75)
	b.flow([top + Vector3(-5, 0.7, 7.0), top + Vector3(-5, 0.1, 9.4), top + Vector3(-5, -8, 10.4), top + Vector3(-5, -19, 10.8)], 2.6, Color("a5e0ff"), 0.6)


static func _sky_gardens(k: DecorKit, b: DecorKit.Brush) -> void:
	for spec in [[-24.0, 9.0, -6.0, 17.0], [2.0, 15.0, -12.0, 21.0], [25.0, 7.0, -3.0, 14.0]]:
		var p := Vector3(spec[0], spec[1], spec[2])
		var w: float = spec[3]
		_isle(b, p, w, Color("93b87c"), Color("a99f8d"))
		_tree(b, p + Vector3(-w * 0.2, w * 0.05, -w * 0.1), w * 0.45, Color("e8bf5a"))
		_tree(b, p + Vector3(w * 0.26, w * 0.05, 0), w * 0.32, Color("f0d98c"))
		_column(b, p + Vector3(0, w * 0.06, -w * 0.2), w * 0.035, w * 0.42)
		_column(b, p + Vector3(w * 0.14, w * 0.06, -w * 0.24), w * 0.035, w * 0.24, false)
		b.flow([p + Vector3(w * 0.02, w * 0.08, w * 0.36), p + Vector3(w * 0.02, 0, w * 0.5), p + Vector3(w * 0.02, -p.y * 0.6, w * 0.54), p + Vector3(w * 0.02, -p.y, w * 0.55)], w * 0.14, Color("a5e0ff"), 0.6)
		_cloud(b, Vector3(p.x + 2, 0, p.z + w * 0.55), 2.2)
		for i in 5:
			var a := k.rng.randf_range(0.2, PI - 0.2)
			var e := p + Vector3(cos(a) * w * 0.48, -w * 0.02, sin(a) * w * 0.45)
			b.limb([e, e + Vector3(cos(a) * 0.5, -w * 0.12, 0.6), e + Vector3(cos(a) * 0.2, -w * 0.3, 0.5)], 0.32, 0.08, Color("6f9a5e"), false, 5)


static func _sky_kerb(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.08, 0), Vector3(2.7, 0.2, 0.62), MARBLE)
	b.box(Vector3(0, 0.15, -0.02), Vector3(2.45, 0.1, 0.3), AZURE)
	for x in [-0.8, 0.0, 0.8]:
		b.box(Vector3(x, 0.17, -0.02), Vector3(0.2, 0.1, 0.2), GOLD, Vector3(0, 45, 0))
	b.box(Vector3(1.25, 0.14, 0), Vector3(0.24, 0.3, 0.72), GOLD)


## An inlaid seal, `r` across its half: walked over.
static func _sky_seal(b: DecorKit.Brush, r: float) -> void:
	_band(b, Vector3(0, 0.025, 0), 0.0, r, MARBLE, 0, 360, false, 28)
	_band(b, Vector3(0, 0.035, 0), r * 0.8, r * 0.93, AZURE, 0, 360, false, 28)
	_star(b, Vector3(0, 0.04, 0), r * 0.76, r * 0.3, 8, AZURE_DEEP)
	_star(b, Vector3(0, 0.05, 0), r * 0.56, r * 0.2, 8, GOLD, false, 22.5)


static func _sky_lamp(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.15, 0), Vector3(0.75, 0.3, 0.75), MARBLE_SHADE)
	b.cyl(Vector3(0, 0.36, 0), 0.28, 0.16, GOLD)
	b.cyl(Vector3(0, 1.15, 0), 0.14, 1.6, MARBLE)
	b.shape("taper", Vector3(0, 2.0, 0), Vector3(0.95, 0.4, 0.95), GOLD, Vector3(180, 0, 0))
	b.ball(Vector3(0, 2.36, 0), Vector3(0.46, 0.5, 0.46), Color(Color("bdefff"), 0.7), true)
	b.ring(Vector3(0, 2.36, 0), 0.42, 0.06, GOLD, Vector3(70, 30, 0))


## A broken marble arch over the way (which runs along x): its north half still reaches to
## the middle, the south is a stump, so the camera always sees who passes under it.
static func _sky_arch(b: DecorKit.Brush, tall: bool) -> void:
	_column(b, Vector3(0, 0, -5.0), 0.5, 4.4)
	_column(b, Vector3(0, 0, 5.0), 0.5, 3.6 if tall else 2.4, tall)
	var arc := []
	for i in 8:
		var a := lerpf(PI, PI * (0.53 if tall else 0.62), i / 7.0)
		arc.append(Vector3(0, 4.7 + sin(a) * 2.9, cos(a) * 5.0))
	b.limb(arc, 0.46, 0.4, MARBLE, false, 6)
	b.limb(arc.map(func(p): return p + Vector3(0, 0.44, 0)), 0.17, 0.15, GOLD, false, 5)
	b.rock(arc[7], Vector3(0.95, 0.95, 0.7), MARBLE_SHADE, Vector3(20, 0, 10))
	for i in [2, 4]:
		b.box(arc[i], Vector3(1.0, 1.05, 0.5), AZURE, Vector3(-65.0 + i * 11.0, 0, 0))
	b.ring(Vector3(0, 5.9, -5.0), 0.75, 0.13, GOLD, Vector3(0, 0, 90))
	b.crystal(Vector3(0, 5.3, -5.0), 0.28, 1.25, Color("9fe6ff"), Vector3.ZERO, true)
	b.box(Vector3(1.7, 0.3, 4.7), Vector3(1.4, 0.6, 0.9), MARBLE, Vector3(8, 30, 12))
	b.box(Vector3(-1.5, 0.25, 5.4), Vector3(1.0, 0.5, 0.8), MARBLE_SHADE, Vector3(0, 60, -9))
	b.box(Vector3(2.8, 0.2, 5.6), Vector3(0.8, 0.4, 0.6), GOLD, Vector3(0, 15, 0))


## The court of a portal, (x, z, r): a mosaic round the pads, two wardens and banners north.
static func _sky_court(k: DecorKit, b: DecorKit.Brush, c: Vector3) -> void:
	_worn(k, b, Vector3(0, 0.02, 0), 4.7, 5.5, MARBLE, 10, 0.9)
	_worn(k, b, Vector3(0, 0.03, 0), 4.0, 4.6, AZURE, 8, 0.85)
	_worn(k, b, Vector3(0, 0.03, 0), 3.8, 3.96, GOLD, 8, 0.9)
	_star(b, Vector3(0, 0.03, 0), 3.4, 1.3, 8, MARBLE)
	_star(b, Vector3(0, 0.04, 0), 2.4, 0.8, 8, GOLD, false, 22.5)
	for deg in [232.0, 258.0, 60.0, 120.0, 90.0]:
		var p := _by(k, c, deg, 1.8, 0.8)
		if p.is_finite():
			if deg > 180.0:
				_warden(b, p, _face(p), 0.42)
			else:
				_sky_bed(k, b, p, 0.9)


## A small statue on its plinth, turned.
static func _warden(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	b.box(Vector3(0, 0.6, 0), Vector3(3.6, 1.2, 3.6), MARBLE_SHADE)
	b.box(Vector3(0, 1.25, 0), Vector3(3.9, 0.3, 3.9), GOLD)
	_statue(b, Vector3(0, 1.4, 0), false)
	b.xform = keep


## A round marble planter of azure and gold flowers.
static func _sky_bed(k: DecorKit, b: DecorKit.Brush, p: Vector3, r: float) -> void:
	b.cyl(p + Vector3(0, 0.14, 0), r, 0.28, MARBLE, Vector3.ZERO, 12)
	b.cyl(p + Vector3(0, 0.27, 0), r * 0.86, 0.1, Color("7ba06a"), Vector3.ZERO, 12)
	for i in 9:
		var a := TAU * i / 9.0 + k.rng.randf() * 0.4
		var d := r * k.rng.randf_range(0.25, 0.7)
		var h := k.rng.randf_range(0.42, 0.72)
		var at := p + Vector3(cos(a) * d, h, sin(a) * d)
		_petal(b, p + Vector3(cos(a) * d * 0.8, 0.28, sin(a) * d * 0.8), Vector3(cos(a), 0.9, sin(a)), 0.2, 0.55, Color("5f9060"), Vector3.UP)
		b.crystal(at - Vector3(0, 0.12, 0), 0.15, 0.24, AZURE if i % 3 else Color("ffd45e"), Vector3(180, 0, 0))
		b.crystal(at + Vector3(0, 0.08, 0), 0.13, 0.13, AZURE.lightened(0.35) if i % 3 else Color("fff0b8"))


static func _sky_ruin(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.12, 0), Vector3(1.7, 0.24, 1.7), MARBLE_SHADE, Vector3(0, 12, 0))
	b.cyl(Vector3(0, 0.6, 0), 0.55, 0.8, MARBLE, Vector3.ZERO, 10)
	b.rock(Vector3(0, 1.05, 0), Vector3(1.1, 0.7, 1.1), MARBLE, Vector3(8, 0, 12))
	for i in 3:
		b.cyl(Vector3(1.5 + i * 1.15, 0.46, 0.3 + i * 0.24), 0.52, 1.05, MARBLE if i != 1 else MARBLE_SHADE, Vector3(90, 78 + i * 6, 0), 10)
	b.cyl(Vector3(0.98, 0.46, 0.2), 0.58, 0.16, GOLD, Vector3(90, 78, 0), 10)
	b.shape("taper", Vector3(4.9, 0.5, 1.1), Vector3(1.5, 0.6, 1.5), GOLD, Vector3(80, 80, 0))
	for x in [0.9, 2.3, 3.6]:
		_petal(b, Vector3(x, 0.05, 1.1), Vector3(0.3, 0.9, 0.3), 0.3, 0.6, Color("6f9a5e"))


static func _bird(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	b.rock(Vector3(0, 0.75, 0), Vector3(0.8, 1.2, 1.0), GOLD, Vector3(20, 0, 0))
	_orb(b, Vector3(0, 1.5, 0.3), Vector3(0.6, 0.6, 0.62), GOLD.lightened(0.12))
	b.cone(Vector3(0, 1.46, 0.72), 0.12, 0.42, MARBLE, Vector3(90, 0, 0))
	for side in [-1.0, 1.0]:
		for i in 4:
			_petal(b, Vector3(side * 0.3, 1.0, -0.05), Vector3(side, 1.2 - i * 0.5, -0.35), 0.42, 1.7 - i * 0.2, GOLD.lightened(0.05 * i))
		b.cyl(Vector3(side * 0.18, 0.12, 0.05), 0.05, 0.3, AZURE_DEEP)
	for x in [-0.25, 0.0, 0.25]:
		_petal(b, Vector3(0, 0.5, -0.35), Vector3(x, -0.25, -1), 0.35, 1.2, AZURE, Vector3.UP)
	b.xform = keep


static func _fountain(b: DecorKit.Brush, p: Vector3, r: float) -> void:
	b.cyl(p + Vector3(0, 0.25, 0), r, 0.5, MARBLE, Vector3.ZERO, 16)
	b.cyl(p + Vector3(0, 0.46, 0), r * 1.04, 0.12, GOLD, Vector3.ZERO, 16)
	b.cyl(p + Vector3(0, 0.5, 0), r * 0.86, 0.1, Color("5fb4e0"), Vector3.ZERO, 16)
	b.cyl(p + Vector3(0, 0.9, 0), r * 0.16, 1.2, MARBLE)
	b.shape("taper", p + Vector3(0, 1.5, 0), Vector3(r * 1.1, 0.4, r * 1.1), MARBLE, Vector3(180, 0, 0))
	b.crystal(p + Vector3(0, 1.6, 0), 0.18, 0.8, GOLD)
	for i in 4:
		var a := PI * 0.5 * i + 0.4
		var o := Vector3(cos(a), 0, sin(a))
		b.flow([p + Vector3(0, 1.66, 0) + o * r * 0.35, p + Vector3(0, 1.6, 0) + o * r * 0.56, p + Vector3(0, 0.55, 0) + o * r * 0.68], r * 0.3, Color("bfeaff"), 0.5, Vector3(-o.z, 0, o.x))


static func _antlers(b: DecorKit.Brush, p: Vector3, s: float, color: Color) -> void:
	for side in [-1.0, 1.0]:
		var stem := [p, p + Vector3(side * 0.7, 0.9, 0) * s, p + Vector3(side * 1.15, 2.0, 0.1) * s, p + Vector3(side * 0.9, 3.1, 0.3) * s]
		b.limb(stem, 0.17 * s, 0.05 * s, color, false, 5)
		b.limb([stem[1], stem[1] + Vector3(side * 0.7, 0.5, 0.25) * s], 0.1 * s, 0.02 * s, color, false, 4)
		b.limb([stem[2], stem[2] + Vector3(side * 0.75, 0.75, -0.1) * s], 0.09 * s, 0.02 * s, color, false, 4)
		b.limb([stem[2], stem[2] + Vector3(-side * 0.5, 0.7, 0.2) * s], 0.08 * s, 0.02 * s, color, false, 4)


static func _deer(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	b.box(Vector3(0, 0.25, 0), Vector3(1.3, 0.5, 2.6), MARBLE_SHADE)
	b.box(Vector3(0, 0.52, 0), Vector3(1.4, 0.12, 2.7), GOLD)
	_orb(b, Vector3(0, 1.9, -0.05), Vector3(0.95, 0.95, 1.9), MARBLE)
	b.limb([Vector3(0, 2.0, 0.7), Vector3(0, 2.7, 1.05), Vector3(0, 3.15, 1.15)], 0.36, 0.2, MARBLE)
	b.rock(Vector3(0, 3.25, 1.35), Vector3(0.42, 0.45, 0.85), MARBLE, Vector3(12, 0, 0))
	for x in [-0.28, 0.28]:
		for z in [-0.6, 0.55]:
			b.limb([Vector3(x, 1.7, z), Vector3(x, 1.1, z + 0.08), Vector3(x, 0.55, z)], 0.16, 0.08, MARBLE, false, 5)
	_antlers(b, Vector3(0, 3.4, 1.1), 0.55, GOLD)
	b.xform = keep


static func _sun_disc(b: DecorKit.Brush, p: Vector3, yaw: float, r: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, PI * 0.5), p)
	b.cyl(Vector3.ZERO, r, 0.4, GOLD, Vector3.ZERO, 18)
	b.cyl(Vector3(0, 0.1, 0), r * 0.8, 0.4, AZURE_DEEP, Vector3.ZERO, 18)
	b.cyl(Vector3(0, 0.2, 0), r * 0.5, 0.4, GOLD.lightened(0.2), Vector3.ZERO, 14)
	for i in 12:
		var a := TAU * i / 12.0
		var d := Vector3(cos(a), 0, sin(a))
		_petal(b, d * r * 0.95, d, r * 0.34, r * (0.75 if i % 2 else 0.5), GOLD if i % 2 else MARBLE, Vector3.UP)
	b.xform = keep


static func _sky_camp(k: DecorKit, b: DecorKit.Brush, i: int, c: Vector3) -> void:
	var r := c.z
	var p: Vector3
	# Every camp's floor carries a worn mosaic ring of its own.
	_worn(k, b, Vector3(0, 0.02, 0), r - 0.9, r - 0.35, MARBLE, 14, 0.62)
	_worn(k, b, Vector3(0, 0.03, 0), r - 1.35, r - 1.0, AZURE if i % 2 == 0 else GOLD, 11, 0.6)
	match i:
		0, 5: # Golden birds: perches, a nest with its eggs, feathers in the floor.
			for j in 6:
				_petal(b, Vector3(cos(j * TAU / 6.0), 0.02, sin(j * TAU / 6.0)) * 1.0, Vector3(cos(j * TAU / 6.0), 0, sin(j * TAU / 6.0)), 0.8, 2.6, GOLD if j % 2 else AZURE, Vector3.UP)
			for deg in ([205.0, 238.0, 302.0, 335.0, 25.0, 150.0] if i == 0 else [195.0, 225.0, 315.0, 345.0, 120.0]):
				p = _by(k, c, deg, 1.6, 0.9)
				if p.is_finite():
					var h := 2.2 if deg > 180.0 else 0.9
					_column(b, p, 0.42, h)
					_bird(b, p + Vector3(0, h + 0.55, 0), _face(p), 0.95)
			p = _by(k, c, 270.0, 3.0, 2.2)
			if p.is_finite():
				b.shape("dome", p + Vector3(0, 0, 0), Vector3(3.6, 0.7, 3.6), Color("8a6632"), Vector3.ZERO, false, 0)
				for j in 18:
					var a := TAU * j / 18.0
					b.limb([p + Vector3(cos(a) * 1.9, 0.2 + j % 3 * 0.22, sin(a) * 1.9), p + Vector3(cos(a + 0.8) * 2.0, 0.62 + j % 2 * 0.2, sin(a + 0.8) * 2.0)], 0.2, 0.09, Color("a8803e") if j % 2 else Color("c79a4e"), false, 5)
				for j in 3:
					_orb(b, p + Vector3(cos(j * 2.1 + 0.5) * 0.72, 0.85, sin(j * 2.1 + 0.5) * 0.72), Vector3(0.95, 1.2, 0.95), GOLD.lightened(0.15))
				if i == 5:
					_sun_disc(b, p + Vector3(0, 3.0, -2.2), _face(p), 1.4)
			if i == 5:
				_balustrade(k, b, c, 238.0, 302.0, 1.4)
		1: # The fallen angels' garden: a warden with one wing, a dry fountain, beds, feathers.
			p = _by(k, c, 90.0, 3.4, 2.2)
			if p.is_finite():
				_warden(b, p, 180.0, 0.4)
			p = _by(k, c, 318.0, 2.6, 2.0)
			if p.is_finite():
				_fountain(b, p, 1.8)
			for deg in [20.0, 55.0, 125.0, 160.0, 215.0]:
				p = _by(k, c, deg, 1.4, 1.2)
				if p.is_finite():
					_sky_bed(k, b, p, 1.15)
			for j in 9:
				var a := k.rng.randf() * TAU
				var d := k.rng.randf_range(1.5, r - 1.8)
				_petal(b, Vector3(cos(a) * d, 0.03, sin(a) * d), Vector3(k.rng.randf_range(-1, 1), 0, k.rng.randf_range(-1, 1)), 0.45, 1.3, CLOUD if j % 3 else AZURE.lightened(0.2), Vector3.UP)
		2, 7: # The sun: a great disc north, its rays laid in the floor; deer beside it at 7.
			for j in 12:
				var a := TAU * j / 12.0
				var d := Vector3(cos(a), 0, sin(a))
				_petal(b, d * 2.0 + Vector3(0, 0.02, 0), d, 0.7, 2.4 if j % 2 else 1.6, GOLD if j % 2 else MARBLE, Vector3.UP)
			_band(b, Vector3(0, 0.03, 0), 1.3, 1.75, GOLD)
			p = _by(k, c, 270.0, 3.2, 2.2)
			if p.is_finite():
				b.box(p + Vector3(0, 0.25, 0), Vector3(4.6, 0.5, 2.2), MARBLE_SHADE)
				b.box(p + Vector3(0, 0.55, 0), Vector3(3.8, 0.3, 1.7), MARBLE)
				_sun_disc(b, p + Vector3(0, 2.7, 0), 0.0, 1.5)
				for x in [-2.0, 2.0]:
					b.cyl(p + Vector3(x, 1.5, 0), 0.24, 2.4, MARBLE)
					b.ball(p + Vector3(x, 2.9, 0), Vector3.ONE * 0.5, Color("ffdf8a"), true)
			for deg in [228.0, 312.0]:
				p = _by(k, c, deg, 2.0, 1.4)
				if p.is_finite():
					if i == 7:
						_deer(b, p, _face(p), 0.95)
					else:
						_tree(b, p, 4.4, Color("eebb48"))
			for deg in [15.0, 60.0, 120.0, 165.0]:
				p = _by(k, c, deg, 1.3, 1.0)
				if p.is_finite():
					if i == 2:
						for j in 3:
							_orb(b, p + Vector3(j * 0.75 - 0.7, 0.42, j % 2 * 0.6), Vector3(0.7, 0.95, 0.7), Color("f0c050") if j % 2 else Color("f7e3a8"))
						b.rock(p + Vector3(0, 0.1, 0.3), Vector3(2.4, 0.45, 1.8), MARBLE_SHADE)
					else:
						_sky_bed(k, b, p, 1.0)
		3: # The cloud deer's meadow: cloud puffs, an antler gate, a pool and tall blue grass.
			p = _by(k, c, 296.0, 2.4, 1.8)
			if p.is_finite():
				b.rock(p + Vector3(0, 0.3, 0), Vector3(3.0, 0.9, 2.0), MARBLE_SHADE)
				_antlers(b, p + Vector3(0, 0.5, 0), 1.25, GOLD)
			for deg in [205.0, 245.0, 330.0, 100.0, 60.0, 150.0]:
				p = _by(k, c, deg, 1.9, 1.5)
				if p.is_finite():
					_cloud(b, p - Vector3(0, 0.1, 0), 0.75 if deg > 180.0 else 0.55)
			for j in 11:
				var a := TAU * j / 11.0 + k.rng.randf() * 0.3
				var at := Vector3(cos(a), 0, sin(a)) * k.rng.randf_range(r - 0.4, r + 0.8)
				for m in 7:
					var o := Vector3(cos(m * 0.9), 0, sin(m * 0.9))
					_petal(b, at + o * 0.12, o * 0.55 + Vector3.UP, 0.24, 0.75 + m % 3 * 0.22, AZURE.lightened(0.12 * (m % 3)) if j % 3 else Color("e2c860"), o)
		4: # The dark priests' choir: organ pipes, pews in rows, candles on a night-blue floor.
			_band(b, Vector3(0, 0.02, 0), 0.0, 4.4, AZURE_DEEP.darkened(0.25))
			_band(b, Vector3(0, 0.03, 0), 3.8, 4.1, GOLD)
			_star(b, Vector3(0, 0.035, 0), 3.4, 1.2, 8, Color("5b6fae"))
			_star(b, Vector3(0, 0.045, 0), 1.7, 0.6, 8, GOLD, false, 22.5)
			p = _by(k, c, 270.0, 3.2, 2.6)
			if p.is_finite():
				b.box(p + Vector3(0, 0.6, 0), Vector3(6.6, 1.2, 1.8), AZURE_DEEP.darkened(0.2))
				b.box(p + Vector3(0, 1.25, 0.05), Vector3(6.9, 0.16, 2.0), GOLD)
				for j in 11:
					var h := 4.6 - absf(j - 5) * 0.42
					b.cyl(p + Vector3((j - 5) * 0.56, 1.3 + h * 0.5, 0), 0.23, h, Color("cdb26a") if j % 2 else MARBLE_SHADE)
					b.cone(p + Vector3((j - 5) * 0.56, 1.45 + h, 0), 0.25, 0.4, AZURE)
				b.ring(p + Vector3(0, 6.7, 0), 0.85, 0.16, GOLD, Vector3(90, 0, 0))
				b.ball(p + Vector3(0, 6.7, 0), Vector3(0.7, 0.7, 0.2), Color("9fdcff"), true)
			for deg in [222.0, 318.0, 200.0, 340.0]:
				p = _by(k, c, deg, 1.8, 1.4)
				if p.is_finite():
					_pew(b, p, _face(p))
			for deg in [30.0, 65.0, 115.0, 150.0]:
				p = _by(k, c, deg, 1.3, 0.8)
				if p.is_finite():
					_candles(b, p)
		6: # The forsaken hanging garden: planters adrift, vines and little falls.
			for deg in [215.0, 270.0, 325.0]:
				p = _by(k, c, deg, 3.0, 2.0)
				if p.is_finite():
					var top := p + Vector3(0, 2.6 if deg != 270.0 else 3.4, 0)
					_isle(b, top, 3.8, Color("8fb27c"), Color("a99f8d"))
					_tree(b, top + Vector3(-0.4, 0.2, -0.3), 2.6, Color("eebb48") if deg != 270.0 else Color("f3d2da"))
					b.flow([top + Vector3(0.6, 0.22, 1.2), top + Vector3(0.6, 0, 1.85), top + Vector3(0.6, -top.y + 0.1, 2.1)], 0.7, Color("a5e0ff"), 0.45)
					b.cyl(p + Vector3(0.5, 0.06, 2.2), 1.2, 0.14, MARBLE_SHADE, Vector3.ZERO, 12)
					b.cyl(p + Vector3(0.5, 0.12, 2.2), 1.0, 0.08, Color("6bbce4"), Vector3.ZERO, 12)
			for deg in [20.0, 70.0, 110.0, 160.0]:
				p = _by(k, c, deg, 1.4, 1.2)
				if p.is_finite():
					_sky_bed(k, b, p, 1.1)
		8: # The cloud belfry: a frame with its great bell, and the bell that fell.
			p = _by(k, c, 268.0, 3.4, 2.6)
			if p.is_finite():
				for x in [-2.2, 2.2]:
					_column(b, p + Vector3(x, 0, 0), 0.45, 4.8)
				b.box(p + Vector3(0, 5.5, 0), Vector3(6.2, 0.55, 1.3), MARBLE)
				b.roof(p + Vector3(0, 6.4, 0), 6.8, 2.4, 1.3, AZURE)
				_bell(b, p + Vector3(0, 3.4, 0), 1.25, Vector3.ZERO)
				b.box(p + Vector3(0, 0.2, 0), Vector3(3.2, 0.4, 2.2), MARBLE_SHADE)
			p = _by(k, c, 35.0, 1.8, 1.6)
			if p.is_finite():
				_bell(b, p + Vector3(0, 0.75, 0), 1.0, Vector3(74, 30, 0))
			for deg in [215.0, 320.0, 110.0, 150.0]:
				p = _by(k, c, deg, 1.9, 1.5)
				if p.is_finite():
					_cloud(b, p, 0.7 if deg > 180.0 else 0.5)


static func _balustrade(k: DecorKit, b: DecorKit.Brush, c: Vector3, a0: float, a1: float, out: float) -> void:
	var count := int((a1 - a0) / 5.0)
	for j in count + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(j) / count))
		var p := Vector3(cos(a), 0, sin(a)) * (c.z + out)
		b.cyl(p + Vector3(0, 0.45, 0), 0.13, 0.7, MARBLE, Vector3.ZERO, 6)
		if j < count and k.rng.randf() < 0.85:
			var e := deg_to_rad(lerpf(a0, a1, (j + 0.5) / count))
			var m := Vector3(cos(e), 0, sin(e)) * (c.z + out)
			var yaw := -rad_to_deg(e) + 90.0
			b.box(m + Vector3(0, 0.88, 0), Vector3(1.0, 0.18, 0.4), MARBLE, Vector3(0, yaw, 0))
			b.box(m + Vector3(0, 0.08, 0), Vector3(1.0, 0.16, 0.45), AZURE, Vector3(0, yaw, 0))


static func _pew(b: DecorKit.Brush, p: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	for z in [-0.55, 0.65]:
		b.box(p + turn * Vector3(0, 0.42, z), Vector3(2.4, 0.14, 0.55), Color("6b4a3a"), Vector3(0, yaw, 0))
		b.box(p + turn * Vector3(0, 0.8, z - 0.3), Vector3(2.4, 0.75, 0.1), AZURE_DEEP, Vector3(0, yaw, 0))
		b.box(p + turn * Vector3(0, 1.2, z - 0.3), Vector3(2.5, 0.1, 0.16), GOLD, Vector3(0, yaw, 0))
		for x in [-1.15, 1.15]:
			b.box(p + turn * Vector3(x, 0.35, z - 0.05), Vector3(0.12, 0.7, 0.7), Color("5a3d32"), Vector3(0, yaw, 0))


static func _candles(b: DecorKit.Brush, p: Vector3) -> void:
	b.cyl(p + Vector3(0, 0.1, 0), 0.75, 0.2, AZURE_DEEP, Vector3.ZERO, 10)
	b.cyl(p + Vector3(0, 0.2, 0), 0.6, 0.06, GOLD, Vector3.ZERO, 10)
	for j in 4:
		var h: float = [0.9, 0.55, 0.7, 0.4][j]
		var at := p + Vector3(cos(j * 1.6) * 0.33, 0.22, sin(j * 1.6) * 0.33)
		b.cyl(at + Vector3(0, h * 0.5, 0), 0.1, h, MARBLE, Vector3.ZERO, 6)
		b.crystal(at + Vector3(0, h, 0), 0.08, 0.28, Color(Color("ffe19a"), 0.5), Vector3.ZERO, true)


static func _bell(b: DecorKit.Brush, p: Vector3, s: float, rot: Vector3) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis.from_euler(rot * PI / 180.0).scaled(Vector3.ONE * s), p)
	b.shape("dome", Vector3(0, 0.35, 0), Vector3(1.5, 1.5, 1.5), GOLD, Vector3.ZERO, false, 0)
	b.shape("taper", Vector3(0, -0.15, 0), Vector3(2.5, 1.1, 2.5), GOLD.darkened(0.06))
	b.cyl(Vector3(0, -0.68, 0), 1.3, 0.2, GOLD.lightened(0.15), Vector3.ZERO, 12)
	b.cyl(Vector3(0, 0.3, 0), 0.82, 0.14, AZURE, Vector3.ZERO, 12)
	b.cyl(Vector3(0, 1.25, 0), 0.14, 0.4, GOLD)
	_orb(b, Vector3(0, -0.85, 0), Vector3(0.4, 0.4, 0.4), Color("7a5a2c"))
	b.xform = keep


static func _sky_boss(k: DecorKit, b: DecorKit.Brush) -> void:
	var c := Vector3(30, 26, 9)
	_band(b, Vector3(0, 0.02, 0), 0.0, 3.2, AZURE_DEEP)
	_worn(k, b, Vector3(0, 0.02, 0), 7.6, 8.9, MARBLE, 16, 0.9)
	_worn(k, b, Vector3(0, 0.03, 0), 6.9, 7.45, AZURE, 12, 0.85)
	_worn(k, b, Vector3(0, 0.03, 0), 6.55, 6.8, GOLD, 9, 0.9)
	_star(b, Vector3(0, 0.03, 0), 6.3, 2.6, 12, MARBLE)
	_star(b, Vector3(0, 0.04, 0), 4.6, 1.9, 12, GOLD, false, 15.0)
	_band(b, Vector3(0, 0.05, 0), 0.0, 1.9, AZURE_DEEP)
	# The gold dragon's eye in the middle.
	_poly(b, [Vector3(-1.6, 0.06, 0), Vector3(0, 0.06, -0.8), Vector3(1.6, 0.06, 0), Vector3(0, 0.06, 0.8)], GOLD)
	_poly(b, [Vector3(-0.22, 0.07, 0), Vector3(0, 0.07, -0.75), Vector3(0.22, 0.07, 0), Vector3(0, 0.07, 0.75)], AZURE_DEEP)
	for deg in [200.0, 235.0, 270.0, 305.0, 340.0]:
		var p := _by(k, c, deg, 1.6, 1.0)
		if p.is_finite():
			_column(b, p, 0.48, 3.4)
			b.shape("taper", p + Vector3(0, 4.2, 0), Vector3(1.6, 0.6, 1.6), GOLD, Vector3(180, 0, 0))
			b.crystal(p + Vector3(0, 4.3, 0), 0.4, 1.5, Color(Color("ffd36a"), 0.5), Vector3.ZERO, true)
	for deg in [217.0, 323.0]:
		var p := _by(k, c, deg, 2.0, 0.7)
		if p.is_finite():
			_banner(b, p, _face(p), 4.2, 1.4, AZURE, GOLD, MARBLE_SHADE)
	# The hoard round the court: heaps of coin with cups and gems.
	for deg in [20.0, 75.0, 130.0, 160.0]:
		var p := _by(k, c, deg, 1.6, 1.4)
		if p.is_finite():
			_hoard(k, b, p)


## A heap of coins with a cup, a gem and a little chest in it.
static func _hoard(k: DecorKit, b: DecorKit.Brush, p: Vector3) -> void:
	for heap in [[0.0, 0.0, 1.25, 0.95], [1.05, 0.6, 0.8, 0.5]]:
		var at := p + Vector3(heap[0], 0, heap[1])
		b.shape("dome", at, Vector3(heap[2] * 1.9, heap[3], heap[2] * 1.7), Color("a8741f"), Vector3.ZERO, false, 0)
		for j in int(26 * heap[2]):
			var a := j * 2.4
			var t := sqrt((j + 0.5) / (26.0 * heap[2]))
			var h: float = heap[3] * 0.95 * sqrt(maxf(0.0, 1.0 - t * t))
			b.cyl(at + Vector3(cos(a) * t * heap[2], h + 0.06, sin(a) * t * heap[2] * 0.9), 0.24, 0.07, GOLD if j % 3 else Color("ffe08a"),
				Vector3(sin(a) * t * 50.0, 0, -cos(a) * t * 50.0), 7)
	b.crystal(p + Vector3(0.3, 0.8, 0.35), 0.2, 0.5, Color("49a0ff"), Vector3(20, 0, 15), true)
	b.shape("taper", p + Vector3(-0.5, 1.0, 0.2), Vector3(0.5, 0.55, 0.5), Color("ffe08a"), Vector3(160, 0, 25))
	b.box(p + Vector3(-1.25, 0.35, 0.75), Vector3(1.0, 0.6, 0.7), AZURE_DEEP, Vector3(0, 35, 0))
	b.box(p + Vector3(-1.25, 0.72, 0.75), Vector3(1.1, 0.16, 0.8), GOLD, Vector3(0, 35, 0))
	b.box(p + Vector3(-1.25, 0.35, 0.75), Vector3(0.2, 0.64, 0.76), GOLD, Vector3(0, 35, 0))


# ---------------------------------------------------------------- abyss

static func _abyss(k: DecorKit) -> void:
	# Cooled basalt whose hot patches split into breathing cracks, an ash trail.
	_floor(k, {"ground_shadow": Color("3d353b"), "ground_sun": Color("6c6065"), "accent_color": Color("ff5a1c"),
		"accent_amount": 0.1, "accent_glow": 0.75, "soil_color": Color("9f8f84"), "surface_kind": 3},
		Color(0.72, 0.70, 0.80), Color(1.0, 0.86, 0.76), Color("6c4450"))
	_own_skyline(k)
	_brook(k, &"abyss", Color("b8300f"), Color("ff9a36"), 0.7)
	k.site("HornedGate", _past(k, -16, 25), _rim_yaw(-16), func(b): _hell_gate(b), 0.0)
	await k.pace()
	k.site("DemonCliff", _past(k, 264, 20), _rim_yaw(264), func(b): _hell_face(b), 0.0)
	if k.q > 0:
		k.site("BoneHand", _past(k, 24, 14), _rim_yaw(24), func(b): _hell_hand(b), 0.0)
	await k.pace()
	k.site("BlackKeep", _past(k, 192, 20), _rim_yaw(192), func(b): _hell_keep(b), 0.0)
	if k.q > 0:
		k.site("GreatBeast", _past(k, 98, 13), _rim_yaw(98), func(b): _hell_beast(b, 3.6), 0.0)
	var teeth: Array[Transform3D] = []
	for t in k.rim(k.n(26, 12), 4.5, 0.35):
		if absf(t.origin.z) > 9.0:
			teeth.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(0.8, 1.8)))
	k.scatter("RimSpikes", func(b): _hell_spikes(b), teeth, [], 0.0, 400.0)
	await k.pace()
	k.scatter("TeethKerb", func(b): _hell_kerb(b), _edges(k, 3.0, 3.2, 0.8), [], 60.0, 75.0)
	for x in [-47.0, 47.0]:
		var at := _on_way(x)
		k.claim(at.x - 4.9, at.z - 5.3, 1.6)
		for side in [-1.0, 1.0]:
			k.claim(at.x, at.z + side * 5.4, 2.6)
	k.scatter("Gallows", func(b): _hell_lamp(b), _stand(k, _posts(k, 16.0, 4.4, 14.0, k.q > 0)), [], 60.0, 75.0)
	k.scatter("WayBanner", func(b): _banner(b, Vector3.ZERO, 0.0, 3.5, 1.1, BLOOD, BONE, IRON), _stand(k, _posts(k, 16.0, 5.2, 22.0)), [], 60.0, 75.0)
	for x in [-47.0, 47.0]:
		DecorKit.see_through(k.site("RibWay", _on_way(x), _way_yaw(x), func(b): _hell_ribs(b)).mesh)
	await k.pace()
	k.site("SpawnCourt", Vector3(-66, 0, 0), 0.0, func(b): _hell_court(k, b, Vector3(-66, 0, 5.6)))
	k.site("GateCourt", Vector3(66, 0, 0), 0.0, func(b): _hell_court(k, b, Vector3(66, 0, 5.6)))
	k.site("BossCourt", Vector3(30, 0, 26), 0.0, func(b): _hell_boss(k, b))
	await k.pace()
	for i in k.data.camps.size():
		var c: Dictionary = k.data.camps[i]
		k.site("Camp%d" % i, Vector3(c.pos.x, 0, c.pos.y), 0.0, func(b): _hell_camp(k, b, i, Vector3(c.pos.x, c.pos.y, c.radius)), 52.0)
		await k.pace()
	_aprons(k)
	var heaps: Array[Transform3D] = []
	for p in k.spots(k.n(9, 4), 1.9, 18.0):
		if _way_distance(Vector2(p.x, p.z)) > 4.6:
			heaps.append(k.put(p, k.rng.randf_range(0.9, 1.3)))
	k.scatter("BoneHeap", func(b): _bones(k, b, Vector3.ZERO, 1.0), heaps, [], 60.0, 75.0)
	if k.q > 0:
		var rifts: Array[Transform3D] = []
		for p in k.spots(k.n(10), 2.2, 14.0):
			if _way_distance(Vector2(p.x, p.z)) > 4.6:
				rifts.append(k.put(p, k.rng.randf_range(0.9, 1.3)))
		k.scatter("EmberRift", func(b): _hell_rift(k, b), rifts, [], 55.0, 75.0)


static func _flame(b: DecorKit.Brush, p: Vector3, s: float, hot := EMBER, core := Color("ffc44e")) -> void:
	b.crystal(p - Vector3(0, 0.05, 0) * s, 0.2 * s, 1.55 * s, Color(core, 0.35), Vector3(3, 0, -4), true)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		b.crystal(p + Vector3(cos(a) * 0.2, -0.05, sin(a) * 0.2) * s, 0.14 * s, (0.85 + i % 2 * 0.35) * s, Color(hot, 0.35), Vector3(sin(a) * 17.0, 0, -cos(a) * 17.0), true)


static func _brazier(b: DecorKit.Brush, p: Vector3, s: float, hot := EMBER, core := Color("ffc44e")) -> void:
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var o := Vector3(cos(a), 0, sin(a)) * s
		b.limb([p + o * 0.62, p + o * 0.3 + Vector3(0, 0.6, 0) * s, p + o * 0.5 + Vector3(0, 1.15, 0) * s], 0.09 * s, 0.07 * s, IRON, false, 4)
	b.shape("taper", p + Vector3(0, 0.95, 0) * s, Vector3(1.5, 0.6, 1.5) * s, IRON, Vector3(180, 0, 0))
	b.cyl(p + Vector3(0, 1.25, 0) * s, 0.78 * s, 0.12 * s, BASALT_LIGHT, Vector3.ZERO, 8)
	b.cyl(p + Vector3(0, 1.29, 0) * s, 0.62 * s, 0.1 * s, Color("6e1f14"), Vector3.ZERO, 8)
	_flame(b, p + Vector3(0, 1.25, 0) * s, s, hot, core)


static func _skull(b: DecorKit.Brush, p: Vector3, yaw: float, s: float, horns := false, tilt := 0.0) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis.from_euler(Vector3(deg_to_rad(tilt), deg_to_rad(yaw), 0)).scaled(Vector3.ONE * s), p)
	_orb(b, Vector3(0, 0.62, -0.08), Vector3(1.0, 0.92, 1.15), BONE)
	b.rock(Vector3(0, 0.3, 0.36), Vector3(0.66, 0.6, 0.6), BONE_SHADE)
	b.box(Vector3(0, 0.72, 0.42), Vector3(0.78, 0.14, 0.24), BONE)
	for side in [-1.0, 1.0]:
		_orb(b, Vector3(side * 0.22, 0.55, 0.43), Vector3(0.28, 0.27, 0.22), Color("1c1217"))
		if horns:
			b.limb([Vector3(side * 0.38, 0.85, 0), Vector3(side * 0.85, 1.05, 0.05), Vector3(side * 1.05, 1.5, 0.25), Vector3(side * 0.9, 1.9, 0.5)], 0.17, 0.03, Color("574a46"), false, 5)
	_poly(b, [Vector3(-0.07, 0.3, 0.68), Vector3(0.07, 0.3, 0.68), Vector3(0, 0.46, 0.66)], Color("1c1217"), false, Vector3.BACK)
	for i in 4:
		b.box(Vector3(-0.2 + i * 0.133, 0.08, 0.56), Vector3(0.1, 0.18, 0.08), BONE)
	b.xform = keep


static func _bones(k: DecorKit, b: DecorKit.Brush, p: Vector3, s: float) -> void:
	b.rock(p + Vector3(0, 0.08, 0) * s, Vector3(2.7, 0.5, 2.3) * s, Color("5a4a48"))
	for i in 9:
		var a := k.rng.randf() * TAU
		var o := Vector3(cos(a), 0, sin(a))
		var mid := p + (o * k.rng.randf_range(0.2, 0.9) + Vector3(0, k.rng.randf_range(0.25, 0.5), 0)) * s
		var turn := k.rng.randf() * TAU
		var d := Vector3(cos(turn), k.rng.randf_range(-0.25, 0.35), sin(turn)) * 0.55 * s
		b.limb([mid - d, mid + d], 0.07 * s, 0.07 * s, BONE if i % 2 else BONE_SHADE, false, 5)
		_orb(b, mid + d, Vector3.ONE * 0.22 * s, BONE)
	_skull(b, p + Vector3(0.15, 0.32, 0.35) * s, 15.0, 0.62 * s, true, -8.0)
	_skull(b, p + Vector3(-0.75, 0.1, 0.55) * s, -40.0, 0.5 * s)
	_skull(b, p + Vector3(0.95, 0.08, -0.1) * s, 70.0, 0.48 * s)


## A jagged crack in the ground from `from`, black at its lips and molten inside.
static func _crack(k: DecorKit, b: DecorKit.Brush, from: Vector3, angle: float, length: float, w: float, hot := LAVA) -> void:
	var points := []
	var p := Vector3(from.x, 0.022, from.z)
	for i in 6:
		points.append(p)
		var a := angle + (0.55 if i % 2 else -0.55) * k.rng.randf_range(0.5, 1.2)
		p += Vector3(cos(a), 0, sin(a)) * length / 5.0
	_vein(b, points, w, Color("1d151a"))
	_vein(b, points.map(func(q): return q + Vector3(0, 0.012, 0)), w * 0.42, Color(hot, 0.45), true)


static func _hell_rift(k: DecorKit, b: DecorKit.Brush) -> void:
	for i in 4:
		_crack(k, b, Vector3.ZERO, TAU * i / 4.0 + k.rng.randf() * 0.8, k.rng.randf_range(2.0, 3.4), 0.5)
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		b.crystal(Vector3(cos(a), -0.05, sin(a)) * 0.9, 0.24, k.rng.randf_range(0.5, 1.2), BASALT_LIGHT if i % 2 else BASALT, Vector3(sin(a) * 24.0, 0, -cos(a) * 24.0))


static func _hell_kerb(b: DecorKit.Brush) -> void:
	for spec in [[-1.15, 0.24, 0.55, -8.0], [-0.62, 0.3, 0.85, 6.0], [-0.02, 0.25, 0.5, -4.0], [0.55, 0.32, 0.95, 9.0], [1.12, 0.22, 0.6, -10.0]]:
		b.crystal(Vector3(spec[0], -0.08, 0.05), spec[1], spec[2], BASALT if spec[2] < 0.8 else BASALT_LIGHT, Vector3(16, 0, spec[3]))
	b.box(Vector3(0, 0.05, -0.02), Vector3(2.7, 0.16, 0.5), BASALT)
	_poly(b, [Vector3(-1.2, 0.14, -0.2), Vector3(-0.3, 0.14, -0.13), Vector3(1.2, 0.14, -0.21), Vector3(0.2, 0.14, -0.26)], Color(LAVA, 0.5), true)


## An iron gallows with a fire basket on a chain, its arm towards the way.
static func _hell_lamp(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0.15, 0), Vector3(0.95, 0.5, 0.95), BASALT)
	b.cyl(Vector3(0, 1.4, 0), 0.08, 2.7, IRON, Vector3.ZERO, 6)
	b.crystal(Vector3(0, 2.65, 0), 0.14, 0.7, IRON)
	b.limb([Vector3(0, 2.6, 0), Vector3(0.55, 2.85, 0), Vector3(1.0, 2.62, 0)], 0.08, 0.05, IRON, false, 5)
	b.limb([Vector3(0, 2.0, 0), Vector3(0.35, 2.5, 0)], 0.05, 0.05, IRON, false, 4)
	_chain(b, Vector3(1.0, 2.62, 0), Vector3(1.0, 2.0, 0), 0.16, 0.0, BASALT_LIGHT)
	b.shape("taper", Vector3(1.0, 1.72, 0), Vector3(0.75, 0.4, 0.75), IRON, Vector3(180, 0, 0))
	b.cyl(Vector3(1.0, 1.92, 0), 0.4, 0.08, BASALT_LIGHT)
	_flame(b, Vector3(1.0, 1.88, 0), 0.62)


## Giant ribs over the way: thin, open at the top, a beast long dead.
static func _hell_ribs(b: DecorKit.Brush) -> void:
	for i in 4:
		var x := -2.7 + i * 1.8
		var h := 5.4 - absf(i - 1.3) * 0.5
		for side in [-1.0, 1.0]:
			if i == 2 and side > 0.0:
				b.limb([Vector3(x, -0.2, 5.0), Vector3(x + 0.1, 1.0, 5.4), Vector3(x + 0.2, 1.9, 5.3)], 0.32, 0.22, BONE_SHADE)
				continue
			b.limb([Vector3(x, -0.3, side * 4.5), Vector3(x + 0.1, h * 0.35, side * 5.4), Vector3(x + 0.25, h * 0.72, side * 4.6), Vector3(x + 0.35, h * 0.95, side * 3.0), Vector3(x + 0.4, h, side * 1.5)], 0.32, 0.08, BONE if i % 2 else BONE.darkened(0.07))
			b.rock(Vector3(x, 0.05, side * 4.6), Vector3(1.1, 0.5, 1.1), BASALT)
	_skull(b, Vector3(-4.9, 0.0, -5.3), 60.0, 1.7, true)


static func _hell_ring(k: DecorKit, b: DecorKit.Brush, r: float, pieces: int, keep: float) -> void:
	_worn(k, b, Vector3(0, 0.02, 0), r - 1.0, r - 0.3, Color("2b2228"), pieces, keep)
	_worn(k, b, Vector3(0, 0.032, 0), r - 0.72, r - 0.6, Color(LAVA, 0.6), pieces, keep * 0.8, true)


## A star of molten lines cut in the floor.
static func _hell_star(b: DecorKit.Brush, r: float, tips: int, jump: int, w: float) -> void:
	for i in tips:
		var a := TAU * i / tips - PI * 0.5
		var c := TAU * (i + jump) / tips - PI * 0.5
		var from := Vector3(cos(a) * r, 0.025, sin(a) * r)
		var to := Vector3(cos(c) * r, 0.025, sin(c) * r)
		_vein(b, [from, to], w * 2.6, Color("241a20"), false, true)
		_vein(b, [from + Vector3(0, 0.012, 0), to + Vector3(0, 0.012, 0)], w, Color(LAVA, 0.6), true, true)


static func _hell_court(k: DecorKit, b: DecorKit.Brush, c: Vector3) -> void:
	_hell_ring(k, b, 5.8, 9, 0.95)
	_hell_star(b, 4.7, 7, 3, 0.1)
	for deg in [232.0, 262.0]:
		var p := _by(k, c, deg, 2.0, 0.9)
		if p.is_finite():
			_hell_pillar(b, p, _face(p), 3.0)
	for deg in [60.0, 120.0]:
		var p := _by(k, c, deg, 1.8, 1.0)
		if p.is_finite():
			_brazier(b, p, 0.9)
	var heap := _by(k, c, 90.0, 2.0, 1.4)
	if heap.is_finite():
		_bones(k, b, heap, 0.9)


## A black pillar bound in iron, a horned skull on its face, fire on its head.
static func _hell_pillar(b: DecorKit.Brush, p: Vector3, yaw: float, h: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.25, 0), Vector3(1.7, 0.5, 1.7), BASALT, Vector3(0, yaw, 0))
	b.shape("taper", p + Vector3(0, h * 0.75, 0), Vector3(1.7, h * 1.5, 1.7), BASALT_LIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, h * 0.42, 0), Vector3(1.3, 0.2, 1.3), IRON, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, h * 0.95, 0), Vector3(1.1, 0.22, 1.1), IRON, Vector3(0, yaw, 0))
	_skull(b, p + turn * Vector3(0, h * 0.5, 0.42), yaw, 0.85, true)
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		var o := turn * Vector3(cos(a), 0, sin(a))
		b.limb([p + o * 0.45 + Vector3(0, h * 0.98, 0), p + o * 0.95 + Vector3(0, h * 1.1, 0), p + o * 0.85 + Vector3(0, h * 1.35, 0)], 0.15, 0.03, IRON, false, 4)
	_flame(b, p + Vector3(0, h * 1.02, 0), 0.9)


static func _tentacle(b: DecorKit.Brush, p: Vector3, yaw: float, h: float, r: float, color: Color, sucker: Color, curl := 1.0) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	var points := []
	for i in 9:
		var t := i / 8.0
		points.append(p + turn * Vector3(sin(t * 4.2) * h * 0.16 * curl, h * (sin(t * 2.2) / 0.9) * 0.82, h * (0.05 + t * t * 0.52 * curl)))
	b.limb(points, r, r * 0.12, color, false, 7)
	for i in range(1, 8):
		var d: Vector3 = (points[i + 1] - points[i - 1]).normalized()
		var under := (turn * Vector3(0, -1, 0.5)).slide(d).normalized()
		var w := lerpf(r, r * 0.12, i / 8.0)
		_orb(b, points[i] + under * w * 0.85, Vector3.ONE * w * 0.85, sucker)
	_orb(b, p, Vector3(r * 3.4, r * 1.2, r * 3.4), color.darkened(0.25))


static func _cage(b: DecorKit.Brush, p: Vector3, h: float) -> void:
	b.cyl(p + Vector3(0, 0.12, 0), h * 0.38, 0.24, IRON, Vector3.ZERO, 8)
	b.cyl(p + Vector3(0, h * 0.8, 0), h * 0.38, 0.12, IRON, Vector3.ZERO, 8)
	for i in 8:
		var a := TAU * i / 8.0
		var o := Vector3(cos(a), 0, sin(a)) * h * 0.35
		b.limb([p + o + Vector3(0, 0.2, 0), p + o + Vector3(0, h * 0.8, 0), p + Vector3(0, h * 1.04, 0)], 0.05, 0.04, BASALT_LIGHT, false, 4)
	b.crystal(p + Vector3(0, h * 1.0, 0), 0.12, 0.4, IRON)
	_skull(b, p + Vector3(0.1, 0.24, 0.1), 30.0, 0.55)


static func _great_blade(b: DecorKit.Brush, p: Vector3, yaw: float, h: float, tilt: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(yaw), deg_to_rad(tilt))), p)
	_poly(b, [Vector3(-0.3, h * 0.72, 0.03), Vector3(-0.42, h * 0.3, 0.03), Vector3(-0.16, -0.2, 0.03), Vector3(0.3, -0.2, 0.03), Vector3(0.3, h * 0.72, 0.03)], Color("8d8790"), false, Vector3.BACK)
	b.box(Vector3(0.02, h * 0.3, 0), Vector3(0.34, h * 0.84, 0.1), Color("5f5a66"))
	b.box(Vector3(0.02, h * 0.35, 0.06), Vector3(0.07, h * 0.6, 0.04), Color(LAVA, 0.6), Vector3.ZERO, true)
	b.box(Vector3(0, h * 0.74, 0), Vector3(1.0, 0.16, 0.24), IRON)
	for side in [-1.0, 1.0]:
		b.crystal(Vector3(side * 0.45, h * 0.74, 0), 0.1, 0.45, IRON, Vector3(0, 0, -side * 60.0))
	b.cyl(Vector3(0, h * 0.87, 0), 0.07, h * 0.24, BLOOD, Vector3.ZERO, 6)
	_orb(b, Vector3(0, h, 0), Vector3.ONE * 0.24, BONE)
	b.xform = keep
	b.rock(p, Vector3(1.3, 0.4, 1.1), BASALT)


static func _hell_tower(b: DecorKit.Brush, p: Vector3, r: float, h: float) -> void:
	b.shape("taper", p + Vector3(0, h * 0.25, 0), Vector3(r * 3.4, h * 0.6, r * 3.4), BASALT)
	b.cyl(p + Vector3(0, h * 0.5, 0), r, h, BASALT_LIGHT, Vector3.ZERO, 8)
	for t in [0.42, 0.72, 0.98]:
		b.cyl(p + Vector3(0, h * t, 0), r * 1.12, h * 0.035, IRON, Vector3.ZERO, 8)
	for i in 6:
		var a := TAU * i / 6.0
		var o := Vector3(cos(a), 0, sin(a)) * r
		b.limb([p + o * 0.9 + Vector3(0, h * 0.94, 0), p + o * 1.6 + Vector3(0, h * 1.04, 0), p + o * 1.45 + Vector3(0, h * 1.24, 0)], r * 0.24, r * 0.04, IRON, false, 5)
		if i % 2 == 0:
			b.box(p + o * 1.0 + Vector3(0, h * 0.6, 0), Vector3(r * 0.12, h * 0.11, r * 0.26), Color(EMBER, 0.6), Vector3(0, -rad_to_deg(a), 0), true)


## A lidless eye, slit upright, looking along +z before `yaw`.
static func _eye(b: DecorKit.Brush, p: Vector3, yaw: float, s: float, iris: Color, lid: Color) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	_orb(b, Vector3.ZERO, Vector3(2.0, 1.7, 1.7), lid)
	b.ball(Vector3(0, 0, 0.26), Vector3(1.55, 1.2, 1.35), Color(iris, 0.7), true)
	_orb(b, Vector3(0, 0, 0.72), Vector3(0.3, 0.95, 0.5), Color("150a12"))
	for side in [-1.0, 1.0]:
		b.limb([Vector3(-1.05, 0, 0.5), Vector3(-0.5, side * 0.62, 0.78), Vector3(0.5, side * 0.62, 0.78), Vector3(1.05, 0, 0.5)], 0.17, 0.17, lid.lightened(0.12), false, 5)
	b.xform = keep


static func _hell_camp(k: DecorKit, b: DecorKit.Brush, i: int, c: Vector3) -> void:
	var r := c.z
	var p: Vector3
	if i != 7:
		_hell_ring(k, b, r, 12, 0.55)
	for j in 3:
		var a := k.rng.randf() * TAU
		_crack(k, b, Vector3(cos(a), 0, sin(a)) * (r + 0.5), a + PI + k.rng.randf_range(-0.6, 0.6), k.rng.randf_range(3.0, 5.0), 0.42)
	match i:
		0: # The orcs' war camp: hide tents, a palisade, the drum, a spit over the fire.
			for deg in [232.0, 300.0]:
				p = _by(k, c, deg, 3.0, 2.4)
				if p.is_finite():
					_tent(b, p, _face(p), 1.0)
			p = _by(k, c, 268.0, 2.6, 1.6)
			if p.is_finite():
				_drum(b, p, _face(p))
			_palisade(k, b, c, 196.0, 344.0, 1.2, 1.7)
			_palisade(k, b, c, 20.0, 70.0, 1.2, 0.9)
			for deg in [110.0, 150.0]:
				p = _by(k, c, deg, 1.5, 1.2)
				if p.is_finite():
					_brazier(b, p, 0.85)
			p = _by(k, c, 85.0, 2.0, 1.5)
			if p.is_finite():
				_bones(k, b, p, 0.9)
		1, 6: # The ghosts: graves and soul fire at 1, a stream of spirit flame at 6.
			if i == 6:
				var bend := []
				for j in 25:
					var t := j / 24.0
					bend.append(Vector3(lerpf(-r + 0.6, r - 0.6, t), 0.022, sin(t * 8.5) * 1.5 + 1.2))
				_vein(b, bend, 1.7, Color("1d151a"), false, true)
				_vein(b, bend.map(func(q): return q + Vector3(0, 0.012, 0)), 1.15, Color("1f6f72"), false, true)
				_vein(b, bend.map(func(q): return q + Vector3(0, 0.022, sin(q.x * 2.0) * 0.12)), 0.5, Color(SOUL, 0.5), true)
				for j in range(1, 24, 2):
					var side := 1.0 if j % 4 == 1 else -1.0
					b.rock(bend[j] + Vector3(0, 0.03, side * 1.0), Vector3(0.7, 0.34, 0.5), BASALT_LIGHT if j % 3 else BASALT, Vector3(0, j * 40, 0))
			for deg in ([205.0, 230.0, 255.0, 285.0, 312.0, 338.0] if i == 1 else [215.0, 270.0, 325.0]):
				p = _by(k, c, deg, 1.9, 1.0)
				if p.is_finite():
					_grave(b, p, _face(p), k.rng.randf_range(0.9, 1.25), k.rng.randf_range(-7, 7))
			for deg in [217.0, 298.0, 35.0, 145.0]:
				p = _by(k, c, deg, 1.4, 0.8)
				if p.is_finite():
					_brazier(b, p, 0.75, SOUL, Color("d6fff4"))
			for deg in [70.0, 112.0]:
				p = _by(k, c, deg, 1.8, 1.4)
				if p.is_finite():
					_bones(k, b, p, 0.9)
		2: # The demon warriors: a black gate, blades driven in the ground, banners.
			p = _by(k, c, 270.0, 3.0, 2.2)
			if p.is_finite():
				for side in [-1.0, 1.0]:
					b.shape("taper", p + Vector3(side * 2.4, 2.6, 0), Vector3(0.95, 5.2, 0.95), BLOOD.darkened(0.25))
					b.box(p + Vector3(side * 2.4, 0.3, 0), Vector3(1.1, 0.6, 1.1), BASALT)
				b.limb([p + Vector3(-4.0, 5.6, 0), p + Vector3(-2.0, 5.0, 0), p + Vector3(2.0, 5.0, 0), p + Vector3(4.0, 5.6, 0)], 0.34, 0.34, IRON)
				b.box(p + Vector3(0, 4.0, 0), Vector3(5.4, 0.34, 0.4), BLOOD.darkened(0.25))
				_skull(b, p + Vector3(0, 4.2, 0.35), 0.0, 1.0, true)
			for deg in [215.0, 240.0, 300.0, 325.0]:
				p = _by(k, c, deg, 1.9, 0.9)
				if p.is_finite():
					_great_blade(b, p, _face(p), 3.0, k.rng.randf_range(-14, 14))
			for deg in [198.0, 343.0]:
				p = _by(k, c, deg, 2.0, 0.6)
				if p.is_finite():
					_banner(b, p, _face(p), 3.4, 1.1, BLOOD, BONE, IRON)
			for deg in [40.0, 90.0, 140.0]:
				p = _by(k, c, deg, 1.4, 1.0)
				if p.is_finite():
					_brazier(b, p, 0.8)
		3: # The hell beasts' field: a huge carcass, cages, gnawed heaps.
			p = _by(k, c, 285.0, 3.0, 2.4)
			if p.is_finite():
				var keep := b.xform
				b.xform = Transform3D(Basis(Vector3.UP, 0.25), p)
				_hell_beast(b, 0.8)
				b.xform = keep
			for deg in [215.0, 335.0, 30.0]:
				p = _by(k, c, deg, 1.7, 1.2)
				if p.is_finite():
					_cage(b, p, 2.3 if deg > 180.0 else 1.6)
			for deg in [70.0, 105.0, 145.0]:
				p = _by(k, c, deg, 1.6, 1.3)
				if p.is_finite():
					_bones(k, b, p, 0.95)
			for j in 3:
				_vein(b, [Vector3(-2.0 + j * 0.9, 0.025, 1.8), Vector3(-1.2 + j * 0.9, 0.025, 0.2), Vector3(-0.9 + j * 0.9, 0.025, -1.9)], 0.34, Color("231a1f"))
		4, 8: # The tentacled towers: a black tower in their grip, the eye on top.
			p = _by(k, c, 270.0, 3.6, 2.6)
			if p.is_finite():
				_hell_tower(b, p, 1.25, 6.0 if i == 4 else 7.5)
				_eye(b, p + Vector3(0, 7.6 if i == 4 else 9.2, 0.2), 0.0, 1.0, Color("ffb13c"), Color("5a2438"))
				for side in [-1.0, 1.0]:
					_tentacle(b, p + Vector3(side * 2.2, 0, 0.8), side * 30.0, 3.8, 0.45, Color("7a2c4a"), Color("d58a94"))
			for deg in [218.0, 322.0]:
				p = _by(k, c, deg, 2.2, 1.2)
				if p.is_finite():
					_tentacle(b, p, _face(p), 3.0, 0.4, Color("7a2c4a"), Color("d58a94"))
			for deg in [30.0, 75.0, 110.0, 150.0]:
				p = _by(k, c, deg, 1.5, 1.0)
				if p.is_finite():
					if deg in [75.0, 110.0]:
						_tentacle(b, p, _face(p) + 40.0, 1.3, 0.24, Color("7a2c4a"), Color("d58a94"))
					else:
						_brazier(b, p, 0.8)
			if i == 4:
				_hell_star(b, 5.0, 8, 3, 0.1)
		5: # The outer gate of hell: a broken gatehouse with its portcullis down.
			p = _by(k, c, 275.0, 3.4, 2.6)
			if p.is_finite():
				for side in [-1.0, 1.0]:
					_hell_tower(b, p + Vector3(side * 2.9, 0, 0), 0.8, 4.4 if side < 0.0 else 3.4)
				b.box(p + Vector3(0, 3.6, 0), Vector3(5.0, 0.8, 1.0), BASALT)
				_skull(b, p + Vector3(0, 3.7, 0.45), 0.0, 1.2, true)
				for j in 6:
					b.box(p + Vector3(-1.6 + j * 0.64, 1.7, 0), Vector3(0.14, 3.2, 0.14), IRON)
				for j in 3:
					b.box(p + Vector3(0, 0.8 + j * 0.9, 0), Vector3(4.2, 0.12, 0.12), IRON)
			_palisade(k, b, c, 196.0, 240.0, 1.2, 1.7)
			_palisade(k, b, c, 310.0, 345.0, 1.2, 1.7)
			for deg in [40.0, 140.0, 215.0]:
				p = _by(k, c, deg, 2.2, 1.0)
				if p.is_finite():
					_brazier(b, p, 0.9)
			p = _by(k, c, 90.0, 2.0, 1.5)
			if p.is_finite():
				_bones(k, b, p, 1.0)
		7: # The demons' arena: a floor of dried blood, posts and chains, a stand of steps.
			for j in 12:
				_band(b, Vector3(0, 0.015, 0), 2.2, r - 0.4, Color("56363a") if j % 2 else Color("482c32"), j * 30.0, j * 30.0 + 30.0)
				_band(b, Vector3(0, 0.02, 0), 5.0, 5.18, Color("2b2228"), j * 30.0 + 3.0, j * 30.0 + 27.0)
			_band(b, Vector3(0, 0.015, 0), 0.0, 2.2, Color("482c32"))
			_band(b, Vector3(0, 0.022, 0), r - 1.0, r - 0.3, Color("2b2228"))
			_band(b, Vector3(0, 0.025, 0), 2.0, 2.4, Color("2b2228"))
			_star(b, Vector3(0, 0.024, 0), 1.9, 0.7, 4, BLOOD)
			var before := Vector3.INF
			for deg in [180.0, 204.0, 228.0, 252.0, 276.0, 300.0, 324.0, 348.0, 12.0]:
				p = _by(k, c, deg, 0.9, 0.4)
				if p.is_finite():
					b.cyl(p + Vector3(0, 0.9, 0), 0.16, 1.8, IRON, Vector3.ZERO, 6)
					b.crystal(p + Vector3(0, 1.7, 0), 0.2, 0.7, IRON)
					b.cyl(p + Vector3(0, 1.4, 0), 0.22, 0.16, BLOOD)
					if before.is_finite() and p.distance_to(before) < 5.0:
						_chain(b, before + Vector3(0, 1.4, 0), p + Vector3(0, 1.4, 0), 0.34, 0.5, BASALT_LIGHT)
				before = p
			p = _by(k, c, 270.0, 3.6, 2.4)
			if p.is_finite():
				for j in 3:
					b.box(p + Vector3(0, 0.3 + j * 0.5, 0.8 - j * 0.9), Vector3(7.0 - j * 0.6, 0.6 + j * 1.0, 0.9), BASALT if j % 2 else BASALT_LIGHT)
				_skull(b, p + Vector3(0, 1.8, -1.0), 0.0, 1.3, true)
			for deg in [240.0, 300.0]:
				p = _by(k, c, deg, 2.6, 0.7)
				if p.is_finite():
					_banner(b, p, _face(p), 3.8, 1.2, BLOOD, BONE, IRON)
			for deg in [45.0, 135.0]:
				p = _by(k, c, deg, 1.6, 1.0)
				if p.is_finite():
					_brazier(b, p, 0.9)


static func _tent(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)).scaled(Vector3.ONE * s), p)
	b.cone(Vector3(0, 1.35, 0), 2.0, 2.7, Color("8a5a48"))
	b.cyl(Vector3(0, 0.55, 0), 1.72, 0.22, BLOOD.darkened(0.2), Vector3.ZERO, 8)
	_poly(b, [Vector3(-0.55, 0, 1.92), Vector3(0.55, 0, 1.92), Vector3(0, 1.6, 0.82)], Color("20161a"), false, Vector3.BACK)
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		var o := Vector3(cos(a), 0, sin(a))
		b.limb([o * 2.05, Vector3(0, 2.6, 0), -o * 0.45 + Vector3(0, 3.3, 0)], 0.09, 0.05, Color("4d3a34"), false, 4)
	for side in [-1.0, 1.0]:
		b.limb([Vector3(side * 0.95, 0, 1.95), Vector3(side * 1.15, 0.9, 2.1), Vector3(side * 0.75, 1.7, 1.9)], 0.15, 0.03, BONE, false, 5)
	_skull(b, Vector3(0, 1.55, 0.86), 0.0, 0.55, true)
	b.xform = keep


static func _drum(b: DecorKit.Brush, p: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.25, 0), Vector3(2.4, 0.3, 1.5), Color("4d3a34"), Vector3(0, yaw, 0))
	b.cyl(p + Vector3(0, 1.5, 0), 1.1, 1.3, BLOOD.darkened(0.15), Vector3(90, yaw, 0), 12)
	b.cyl(p + Vector3(0, 1.5, 0) + turn * Vector3(0, 0, 0.62), 1.0, 0.1, BONE, Vector3(90, yaw, 0), 12)
	b.cyl(p + Vector3(0, 1.5, 0) + turn * Vector3(0, 0, 0.55), 1.18, 0.14, IRON, Vector3(90, yaw, 0), 12)
	b.cyl(p + Vector3(0, 1.5, 0) - turn * Vector3(0, 0, 0.55), 1.18, 0.14, IRON, Vector3(90, yaw, 0), 12)
	for side in [-1.0, 1.0]:
		b.limb([p + turn * Vector3(side * 1.2, 0.2, 0), p + turn * Vector3(side * 1.5, 1.6, 0), p + turn * Vector3(side * 1.15, 3.0, 0.2)], 0.16, 0.04, BONE, false, 5)


## Sharpened stakes round a clearing from `a0` to `a1` degrees, where nothing else stands.
static func _palisade(k: DecorKit, b: DecorKit.Brush, c: Vector3, a0: float, a1: float, out: float, h: float) -> void:
	for j in int((a1 - a0) / 3.6):
		var deg := a0 + j * 3.6
		var a := deg_to_rad(deg)
		var p := Vector3(cos(a), 0, sin(a)) * (c.z + out)
		if k.rng.randf() < 0.18 or not _free(k, c.x + p.x, c.y + p.z, 0.3, Vector2(c.x, c.y)):
			continue
		var hh := h * k.rng.randf_range(0.8, 1.25)
		var lean := Vector3(sin(a) * 14.0, 0, -cos(a) * 14.0)
		b.cyl(p + Vector3(0, hh * 0.4, 0), 0.15, hh, Color("5a4038"), lean, 5)
		b.cone(p + Vector3(cos(a) * 0.24 * hh, hh * 1.06, sin(a) * 0.24 * hh) * 1.0, 0.16, 0.5, BONE_SHADE, lean)


static func _grave(b: DecorKit.Brush, p: Vector3, yaw: float, s: float, lean: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.14, 0), Vector3(1.5, 0.28, 0.9) * s, BASALT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 0.95 * s, 0), Vector3(1.0, 1.5, 0.3) * s, Color("85777c"), Vector3(0, yaw, lean))
	b.cyl(p + Vector3(0, 1.7 * s, 0) + turn * Vector3(-sin(deg_to_rad(lean)) * 0.75 * s, 0, 0), 0.5 * s, 0.3 * s, Color("85777c"), Vector3(90, yaw, 0), 10)
	b.crystal(p + Vector3(0, 1.05 * s, 0) + turn * Vector3(0, 0, 0.18 * s), 0.1 * s, 0.6 * s, Color(SOUL, 0.5), Vector3.ZERO, true)
	b.box(p + turn * Vector3(0, 0.04, 1.2 * s), Vector3(1.0, 0.14, 1.5) * s, Color("4a3c42"), Vector3(0, yaw, 0))


static func _hell_boss(k: DecorKit, b: DecorKit.Brush) -> void:
	var c := Vector3(30, 26, 9)
	_band(b, Vector3(0, 0.014, 0), 0.0, 8.9, Color("35292f"))
	_worn(k, b, Vector3(0, 0.024, 0), 7.7, 8.8, Color("5b4a50"), 16, 0.9)
	_band(b, Vector3(0, 0.03, 0), 7.25, 7.45, Color(LAVA, 0.6), 0, 360, true, 56)
	_band(b, Vector3(0, 0.03, 0), 3.0, 3.15, Color(LAVA, 0.6), 0, 360, true, 36)
	_hell_star(b, 7.2, 7, 3, 0.13)
	# The dragon's slit eye.
	_poly(b, [Vector3(-2.4, 0.045, 0), Vector3(0, 0.045, -1.4), Vector3(2.4, 0.045, 0), Vector3(0, 0.045, 1.4)], Color("7d1a1e"))
	_poly(b, [Vector3(-0.3, 0.055, 0), Vector3(0, 0.055, -1.3), Vector3(0.3, 0.055, 0), Vector3(0, 0.055, 1.3)], Color(Color("ffb13c"), 0.6), true)
	for j in 7:
		var a := TAU * j / 7.0 + 0.3
		_crack(k, b, Vector3(cos(a), 0, sin(a)) * 8.8, a, k.rng.randf_range(2.5, 4.5), 0.55)
	var before := Vector3.INF
	for deg in [196.0, 226.0, 256.0, 286.0, 316.0, 346.0]:
		var p := _by(k, c, deg, 1.7, 1.0)
		if p.is_finite():
			_hell_pillar(b, p, _face(p), 3.8)
			if before.is_finite() and p.distance_to(before) < 7.0:
				_chain(b, before + Vector3(0, 3.4, 0), p + Vector3(0, 3.4, 0), 0.4, 1.0, IRON)
		before = p
	for deg in [25.0, 100.0, 155.0]:
		var p := _by(k, c, deg, 1.8, 1.4)
		if p.is_finite():
			_bones(k, b, p, 1.15)
	for deg in [75.0, 130.0]:
		var p := _by(k, c, deg, 1.6, 1.0)
		if p.is_finite():
			_brazier(b, p, 1.0)


# Past the rim.

static func _hell_spikes(b: DecorKit.Brush) -> void:
	for spec in [[0.0, 0.0, 1.0, 5.6, 6.0, -4.0], [1.5, 0.5, 0.75, 3.8, 10.0, -16.0], [-1.4, 0.3, 0.8, 4.4, 8.0, 14.0], [0.6, 1.5, 0.55, 2.4, 26.0, -8.0], [-0.8, 1.4, 0.5, 1.9, 24.0, 12.0], [2.7, -0.3, 0.55, 2.5, 0.0, -24.0]]:
		b.crystal(Vector3(spec[0], -0.4, spec[1]), spec[2], spec[3], BASALT if spec[3] > 4.0 else BASALT_LIGHT, Vector3(spec[4], 0, spec[5]))
	b.rock(Vector3(0.3, 0.1, 0.4), Vector3(5.4, 1.5, 3.6), BASALT)
	_vein(b, [Vector3(-2.6, 0.06, 2.4), Vector3(-1.0, 0.06, 3.0), Vector3(0.4, 0.06, 2.4), Vector3(2.2, 0.06, 2.9), Vector3(3.4, 0.06, 2.2)], 0.4, Color(LAVA, 0.5), true)


static func _hell_gate(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, -1, -8), Vector3(64, 12, 26), BASALT)
	for side in [-1.0, 1.0]:
		var x: float = side * 16.0
		b.shape("taper", Vector3(x, 10, 0), Vector3(20, 24, 18), BASALT)
		b.cyl(Vector3(x, 15, 0), 5.6, 30, BASALT_LIGHT, Vector3.ZERO, 8)
		for y in [9.0, 19.0, 29.5]:
			b.cyl(Vector3(x, y, 0), 6.2, 1.1, IRON, Vector3.ZERO, 8)
		for i in 7:
			var a := TAU * i / 7.0
			var o := Vector3(cos(a), 0, sin(a))
			b.limb([Vector3(x, 28.5, 0) + o * 5.4, Vector3(x, 31.5, 0) + o * 8.2, Vector3(x, 37, 0) + o * 7.2], 1.1, 0.12, IRON, false, 5)
		for y in [12.5, 23.0]:
			b.box(Vector3(x, y, 5.5), Vector3(1.5, 4.2, 0.6), Color(EMBER, 0.7), Vector3.ZERO, true)
			b.box(Vector3(x, y - 2.4, 5.7), Vector3(2.6, 0.5, 1.0), IRON)
		# Outer buttress and the wall that runs into the hills.
		b.box(Vector3(side * 29, 6, -4), Vector3(16, 14, 5), BASALT)
		for i in 5:
			b.crystal(Vector3(side * (23 + i * 3.2), 12.4, -3.5), 1.2, 5.0 + i % 2 * 2.0, IRON)
		# A cloth of blood red down each tower.
		var top := 27.0
		b.cloth(Vector3(x - side * 3.6, 20, 6.1), Vector3(3.6, 13, 0.16), BLOOD, func(q: Vector3) -> float: return clampf((top - q.y) / 40.0, 0.0, 1.0), Vector3(0, -side * 14, 0))
		b.cloth(Vector3(x - side * 3.6, 19, 6.25), Vector3(1.4, 1.4, 0.16), BONE, func(q: Vector3) -> float: return clampf((top - q.y) / 40.0, 0.0, 1.0), Vector3(0, -side * 14, 45))
		# Horns of the lintel.
		b.limb([Vector3(side * 7, 31, 2), Vector3(side * 12, 36, 3), Vector3(side * 15.5, 43, 4), Vector3(side * 13.5, 51, 7), Vector3(side * 9.5, 55, 9)], 2.7, 0.25, BONE_SHADE, false, 8)
		for i in 3:
			b.cyl(Vector3(side * (9.2 + i * 2.6), 33.2 + i * 3.6, 2.4 + i * 0.5), 2.75 - i * 0.42, 0.7, IRON, Vector3(0, 0, -side * (48 - i * 12)), 8)
		_chain(b, Vector3(side * 10.8, 24, 5.6), Vector3(side * 24, 1, 21), 1.7, 3.0, IRON)
	# The face over the arch.
	b.rock(Vector3(0, 26, 0), Vector3(25, 15, 13), BASALT_LIGHT)
	b.rock(Vector3(0, 32, 0.5), Vector3(18, 8, 11), BASALT)
	b.rock(Vector3(0, 23.4, 5.6), Vector3(5, 5, 4), BASALT_LIGHT, Vector3(0, 0, 180))
	for side in [-1.0, 1.0]:
		b.limb([Vector3(side * 1.4, 26.6, 7.2), Vector3(side * 5.0, 29.6, 7.0), Vector3(side * 9.0, 31.4, 4.6)], 1.3, 0.6, IRON, false, 6)
		_poly(b, [Vector3(side * 2.0, 25.6, 6.9), Vector3(side * 5.0, 28.0, 6.6), Vector3(side * 8.0, 28.4, 5.6), Vector3(side * 5.6, 25.2, 6.8)], Color(Color("ffb13c"), 0.7), true, Vector3.BACK)
		_poly(b, [Vector3(side * 4.7, 25.4, 7.0), Vector3(side * 5.0, 27.9, 6.8), Vector3(side * 5.5, 25.3, 7.0)], Color("2a0d10"), false, Vector3.BACK)
	b.limb([Vector3(-10.5, 13, 4), Vector3(-9.5, 17.5, 5), Vector3(-5, 20.4, 5.6), Vector3(0, 21, 5.8), Vector3(5, 20.4, 5.6), Vector3(9.5, 17.5, 5), Vector3(10.5, 13, 4)], 1.1, 1.1, IRON)
	for i in 9:
		var t := (i - 4) / 4.0
		b.cone(Vector3(t * 9.0, 18.6 - t * t * 2.6, 5.6), 0.85, 4.4 if i % 2 == 0 else 3.0, BONE, Vector3(180, 0, 0))
	# Its throat: a lava fall in the dark, and the pool at its foot.
	b.box(Vector3(0, 9, -1.5), Vector3(21, 20, 1), Color("1a0d11"))
	for x in [-5.4, 0.0, 5.4]:
		b.flow([Vector3(x, 19, 0.4), Vector3(x, 8, 1.2), Vector3(x, 2.2, 2.0), Vector3(x, 1.2, 8), Vector3(x * 1.4, 0.6, 18)], 5.6 if x == 0.0 else 3.6, LAVA if x == 0.0 else Color("e0401a"), 0.22)
	_band(b, Vector3(0, 0.5, 19), 0.0, 13.0, Color(Color("ff6a22"), 0.7), 0, 360, true, 24)
	for i in 7:
		var a := TAU * i / 7.0
		b.rock(Vector3(cos(a) * 12.5, 0.6, 19 + sin(a) * 6.0), Vector3(6, 3, 5), BASALT, Vector3(0, i * 40, 0))
	b.pool(Vector3(0, 1.0, 19), 20.0, Color("ff6a22"), 0.35)
	b.shaft(Vector3(0, 0, 4), 10.0, 16.0, 34.0, Color("ff5a28"), 0.3)


static func _hell_face(b: DecorKit.Brush) -> void:
	for spec in [[0, 10, -8, 34, 34, 20, 0], [-19, 7, -9, 24, 24, 18, 40], [20, 6, -10, 26, 21, 18, 80], [-34, 3, -10, 22, 14, 16, 20], [35, 3, -11, 24, 13, 16, 60]]:
		b.rock(Vector3(spec[0], spec[1], spec[2]), Vector3(spec[3], spec[4], spec[5]), BASALT if spec[6] % 40 else BASALT_LIGHT, Vector3(0, spec[6], 0))
	b.rock(Vector3(0, 17.5, 0.5), Vector3(20, 14, 9), BASALT_LIGHT, Vector3(0, 26, 0))
	b.rock(Vector3(0, 3.4, 2.4), Vector3(17, 9, 8), BASALT_LIGHT, Vector3(0, 10, 0))
	b.rock(Vector3(0, 14.2, 5.2), Vector3(4.6, 6.5, 4.4), BASALT_LIGHT, Vector3(0, 0, 0))
	for side in [-1.0, 1.0]:
		b.limb([Vector3(side * 0.8, 17.0, 6.6), Vector3(side * 4.8, 20.4, 5.6), Vector3(side * 9.0, 21.4, 2.6)], 1.7, 0.8, BASALT, false, 6)
		_orb(b, Vector3(side * 4.7, 16.8, 4.4), Vector3(5.2, 3.6, 2.6), Color("1f0d10"))
		b.ball(Vector3(side * 4.7, 16.8, 5.3), Vector3(3.0, 1.9, 1.4), Color(Color("ffb13c"), 0.7), true)
		b.flow([Vector3(side * 4.9, 16.2, 6.0), Vector3(side * 5.2, 13.0, 6.4), Vector3(side * 5.8, 6.0, 7.2), Vector3(side * 6.4, 0.6, 9.0)], 1.7, LAVA, 0.2)
		b.limb([Vector3(side * 7.5, 22, -1), Vector3(side * 13, 26, 0), Vector3(side * 17, 33, 2), Vector3(side * 15, 41, 5)], 2.6, 0.2, BONE_SHADE, false, 7)
		b.limb([Vector3(side * 10.0, 13.5, 0), Vector3(side * 14, 14.6, 1), Vector3(side * 17.5, 18, 0)], 1.8, 0.2, BASALT_LIGHT, false, 6)
		b.crystal(Vector3(side * 3.0, 5.4, 6.6), 0.8, 5.6, BONE)
	_orb(b, Vector3(0, 8.2, 4.6), Vector3(12.5, 6.0, 4.0), Color("1a0a0d"))
	for i in 7:
		b.cone(Vector3((i - 3) * 1.6, 10.0 - absf(i - 3) * 0.35, 6.2), 0.6, 2.6, BONE, Vector3(180, 0, 0))
	b.flow([Vector3(0, 7.4, 6.4), Vector3(0, 5.6, 7.4), Vector3(0, 0.8, 8.6), Vector3(0, 0.5, 14)], 5.0, LAVA, 0.24)
	_band(b, Vector3(0, 0.45, 12), 0.0, 9.5, Color(Color("ff6a22"), 0.7), 0, 360, true, 24)
	for i in 8:
		var a := TAU * i / 8.0
		b.rock(Vector3(cos(a) * 9.6, 0.4, 12 + sin(a) * 6.4), Vector3(4.6, 2.2, 3.6), BASALT, Vector3(0, i * 50, 0))
	b.pool(Vector3(0, 1.0, 12), 16.0, Color("ff6a22"), 0.35)


static func _hell_hand(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0, 0), Vector3(22, 6, 16), BASALT)
	b.limb([Vector3(-0.8, -1, -1), Vector3(-0.6, 7, -0.4), Vector3(0, 11, 0)], 1.7, 1.5, BONE_SHADE)
	b.limb([Vector3(1.6, -1, -1), Vector3(1.4, 7, -0.4), Vector3(1.2, 11, 0)], 1.2, 1.1, BONE)
	b.cyl(Vector3(0.2, 6.2, -0.5), 3.4, 1.6, IRON, Vector3(4, 0, 5), 10)
	b.cyl(Vector3(0.2, 6.2, -0.5), 3.7, 0.5, BASALT_LIGHT, Vector3(4, 0, 5), 10)
	b.rock(Vector3(0.4, 13.0, 0), Vector3(7.6, 6.0, 3.2), BONE_SHADE)
	for i in 4:
		var x := -2.9 + i * 2.1
		var tall: float = [8.0, 10.5, 10.0, 7.4][i]
		var points := [Vector3(x, 14, 0), Vector3(x * 1.35, 14 + tall * 0.5, 0.6), Vector3(x * 1.5, 14 + tall * 0.85, 2.6), Vector3(x * 1.42, 14 + tall * 0.9, 5.6)]
		for j in 3:
			b.limb([points[j], points[j].lerp(points[j + 1], 0.5), points[j + 1]], 0.8 - j * 0.13, 0.62 - j * 0.12, BONE if j % 2 == 0 else BONE.darkened(0.06))
			_orb(b, points[j + 1], Vector3.ONE * (1.9 - j * 0.3), BONE_SHADE)
		b.limb([points[3], points[3] + Vector3(0, -0.6, 2.0), points[3] + Vector3(0, -2.4, 2.6)], 0.6, 0.05, Color("463a3a"), false, 5)
	b.limb([Vector3(-3.2, 12, 0), Vector3(-7.0, 14.2, 1.4), Vector3(-8.4, 17.4, 3.4)], 0.95, 0.6, BONE)
	b.limb([Vector3(-8.4, 17.4, 3.4), Vector3(-8.0, 18.2, 5.6), Vector3(-7.2, 16.8, 7.0)], 0.6, 0.05, Color("463a3a"), false, 5)
	for side in [-1.0, 1.0]:
		_chain(b, Vector3(side * 3.4, 6.2, 0), Vector3(side * 15, 0.4, 9), 1.5, 2.0, IRON)
		b.rock(Vector3(side * 15, 0.3, 9), Vector3(4, 2.6, 3.6), BASALT_LIGHT)
	_vein(b, [Vector3(-12, 0.3, 9), Vector3(-5, 0.3, 11), Vector3(0, 0.3, 9), Vector3(6, 0.3, 12), Vector3(12, 0.3, 10)], 1.8, Color(LAVA, 0.6), true)


static func _hell_keep(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0, -4), Vector3(56, 12, 26), BASALT)
	for spec in [[-19.0, 4.0, 22.0, -3.0], [19.0, 4.0, 19.0, -3.0], [-7.5, 3.6, 30.0, -8.0], [8.0, 4.4, 37.0, -9.0]]:
		_hell_tower(b, Vector3(spec[0], 0, spec[3]), spec[1], spec[2])
		b.cone(Vector3(spec[0], spec[2] + 3.4, spec[3]), spec[1] * 1.05, 8.0, BLOOD.darkened(0.45))
	b.box(Vector3(0, 8, -3), Vector3(34, 15, 5), BASALT)
	for i in 9:
		b.crystal(Vector3(-16 + i * 4.0, 15.2, -2), 1.1, 4.0, IRON)
	b.box(Vector3(0, 6.5, -0.4), Vector3(7, 11, 0.8), Color("170c10"))
	b.box(Vector3(0, 5.5, 0.1), Vector3(5.2, 9, 0.3), Color(Color("c23a18"), 0.6), Vector3.ZERO, true)
	for i in 5:
		b.box(Vector3(-2.4 + i * 1.2, 6, 0.4), Vector3(0.3, 11, 0.3), IRON)
	for x in [-10.0, 10.0]:
		b.cloth(Vector3(x, 9.5, 0), Vector3(3.6, 10, 0.16), BLOOD, func(q: Vector3) -> float: return clampf((14.5 - q.y) / 30.0, 0.0, 1.0))
		b.cloth(Vector3(x, 9.5, 0.14), Vector3(1.5, 1.5, 0.16), BONE, func(q: Vector3) -> float: return clampf((14.5 - q.y) / 30.0, 0.0, 1.0), Vector3(0, 0, 45))
	_skull(b, Vector3(0, 12.4, 0.2), 0.0, 4.6, true)


## A beast's carcass: skull, spine and ribs, about 9 m long at scale 1, its head to -x.
static func _hell_beast(b: DecorKit.Brush, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO)
	var spine := []
	for i in 9:
		var t := i / 8.0
		spine.append(Vector3(lerpf(-2.6, 5.2, t), 0.3 + sin(t * 2.7) * 2.5, sin(t * 3.0) * 0.4))
	b.limb(spine, 0.34, 0.12, BONE_SHADE)
	for i in 8:
		_orb(b, spine[i], Vector3(0.62, 0.75, 0.7) * (1.0 - i * 0.05), BONE)
		b.crystal(spine[i] + Vector3(0, 0.2, 0), 0.16, 0.75, BONE)
	for i in range(1, 6):
		var o: Vector3 = spine[i]
		var w := 1.5 + sin(i * 0.6) * 0.5
		for side in [-1.0, 1.0]:
			b.limb([o, o + Vector3(0.1, -0.1, side * w * 0.8), o + Vector3(0.0, -o.y * 0.55, side * w * 1.15), o + Vector3(-0.2, -o.y - 0.1, side * w * 0.75)], 0.17, 0.06, BONE if i % 2 else BONE_SHADE, false, 5)
	_skull(b, Vector3(-3.5, 0.0, 0.5), -50.0, 1.9, true)
	b.rock(Vector3(1.0, -0.1, 0), Vector3(9.0, 0.7, 4.6), BASALT)
	b.xform = keep


# ---------------------------------------------------------------- void

static func _void(k: DecorKit) -> void:
	# Night-blue stone with silver ways; the rune circles in the floor turn cyan.
	_floor(k, {"ground_shadow": Color("2c2d5c"), "ground_sun": Color("4d4f8c"), "accent_color": Color("4a9fd8"),
		"accent_amount": 0.16, "accent_glow": 0.0, "soil_color": Color("9c9cc8")},
		Color(0.72, 0.72, 0.98), Color(0.92, 0.84, 1.0), Color("5f63a0"))
	_brook(k, &"void", Color("1c2a78"), Color("62c4ee"), 0.35)
	k.site("ShatteredPlanet", _past(k, -17, 34), _rim_yaw(-17), func(b): _void_planet(k, b), 0.0)
	await k.pace()
	k.site("BlackHole", _past(k, 262, 34), _rim_yaw(262), func(b): _void_hole(b), 0.0)
	if k.q > 0:
		k.site("DriftingSteps", _past(k, 20, 14), _rim_yaw(20), func(b): _void_platforms(k, b), 0.0)
	await k.pace()
	k.site("StarForge", _past(k, 188, 26), _rim_yaw(188), func(b): _void_forge(b, 3.4), 0.0)
	if k.q > 0:
		k.site("Astrolabe", _past(k, 96, 15), _rim_yaw(96), func(b): _void_astrolabe(b), 0.0)
		k.site("Nebula", Vector3.ZERO, 0.0, func(b): _void_nebula(k, b), 0.0)
	var slabs: Array[Transform3D] = []
	for t in k.rim(k.n(24, 11), 5.5, 0.35):
		if absf(t.origin.z) > 9.0:
			slabs.append(t.scaled_local(Vector3.ONE * k.rng.randf_range(0.8, 1.6)))
	k.scatter("RimMonolith", func(b): _void_rim(b), slabs, [], 0.0, 400.0)
	await k.pace()
	k.scatter("StarKerb", func(b): _void_kerb(b), _edges(k, 3.1, 3.2, 0.78), [], 60.0, 75.0)
	for x in [-47.0, 47.0]:
		for side in [-1.0, 1.0]:
			k.claim(_on_way(x).x, _on_way(x).z + side * 4.9, 1.5)
	k.scatter("Orrery", func(b): _void_lamp(b), _stand(k, _posts(k, 16.0, 4.4, 14.0, k.q > 0)), [], 60.0, 75.0)
	k.scatter("Obelisk", func(b): _obelisk(b, Vector3.ZERO, 0.0, 3.0), _stand(k, _posts(k, 16.0, 5.3, 22.0)), [], 60.0, 75.0)
	k.site("WayStars", Vector3.ZERO, 0.0, func(b): _void_way(k, b), 0.0)
	for x in [-47.0, 47.0]:
		DecorKit.see_through(k.site("StarGate", _on_way(x), _way_yaw(x), func(b): _void_arch(b, x < 0.0)).mesh)
	await k.pace()
	k.site("SpawnCourt", Vector3(-66, 0, 0), 0.0, func(b): _void_court(k, b, Vector3(-66, 0, 5.6)))
	k.site("GateCourt", Vector3(66, 0, 0), 0.0, func(b): _void_court(k, b, Vector3(66, 0, 5.6)))
	k.site("BossCourt", Vector3(30, 0, 26), 0.0, func(b): _void_boss(k, b))
	await k.pace()
	for i in k.data.camps.size():
		var c: Dictionary = k.data.camps[i]
		k.site("Camp%d" % i, Vector3(c.pos.x, 0, c.pos.y), 0.0, func(b): _void_camp(k, b, i, Vector3(c.pos.x, c.pos.y, c.radius)), 52.0)
		await k.pace()
	_aprons(k)
	var stars: Array[Transform3D] = []
	for p in k.spots(k.n(10, 4), 1.9, 16.0):
		if _way_distance(Vector2(p.x, p.z)) > 4.6:
			stars.append(k.put(p, k.rng.randf_range(0.9, 1.3)))
	k.scatter("FallenStar", func(b): _fallen_star(b, Vector3.ZERO, 1.0), stars, [], 58.0, 75.0)


static func _rune(b: DecorKit.Brush, p: Vector3, yaw: float, h: float, color: Color) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	for spec in [[0.0, 0.4, 0.15, 0.15, 45.0], [0.0, 0.0, 0.07, 0.5, 0.0], [0.08, 0.14, 0.24, 0.06, 35.0], [-0.08, -0.04, 0.24, 0.06, 35.0], [0.0, -0.4, 0.2, 0.06, 0.0]]:
		b.box(p + turn * (Vector3(spec[0], spec[1], 0) * h), Vector3(spec[2] * h, spec[3] * h, 0.05), Color(color, 0.6), Vector3(0, yaw, spec[4]), true)


## A runic monolith capped with gold, its runes lit.
static func _obelisk(b: DecorKit.Brush, p: Vector3, yaw: float, h: float, glow := CYAN) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.14, 0), Vector3(h * 0.46, 0.28, h * 0.4), NIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 0.34, 0), Vector3(h * 0.38, 0.14, h * 0.32), STAR_GOLD.darkened(0.2), Vector3(0, yaw, 0))
	b.box(p + Vector3(0, h * 0.5, 0), Vector3(h * 0.28, h * 0.86, h * 0.2), NIGHT_LIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, h * 0.9, 0), Vector3(h * 0.31, h * 0.05, h * 0.23), STAR_GOLD.darkened(0.2), Vector3(0, yaw, 0))
	b.roof(p + Vector3(0, h * 1.0, 0), h * 0.28, h * 0.2, h * 0.16, SILVER, 0.05, yaw)
	_rune(b, p + Vector3(0, h * 0.52, 0) + turn * Vector3(0, 0, h * 0.108), yaw, h * 0.55, glow)


static func _void_rim(b: DecorKit.Brush) -> void:
	_obelisk(b, Vector3(0, 0, 0), 8.0, 7.0)
	b.box(Vector3(2.6, 1.9, 0.5), Vector3(1.5, 4.6, 1.1), NIGHT_LIGHT, Vector3(6, 20, -9))
	b.box(Vector3(-2.7, 1.1, 0.8), Vector3(1.6, 3.0, 1.2), NIGHT, Vector3(0, -24, 12))
	b.rock(Vector3(0, 0, 0.6), Vector3(7.4, 1.8, 4.2), NIGHT)
	b.crystal(Vector3(1.4, 0.2, 2.2), 0.42, 2.0, Color(CYAN, 0.7), Vector3(12, 0, -16), true)
	b.crystal(Vector3(0.8, 0.2, 2.4), 0.28, 1.2, Color(CYAN, 0.7), Vector3(20, 0, 10), true)
	b.rock(Vector3(-0.6, 9.8, 0.2), Vector3(1.8, 1.4, 1.6), NIGHT_LIGHT, Vector3(20, 30, 0))
	b.rock(Vector3(1.6, 8.6, 0.6), Vector3(1.0, 0.8, 0.9), NIGHT, Vector3(0, 60, 20))


static func _void_kerb(b: DecorKit.Brush) -> void:
	b.box(Vector3(0, 0.07, 0), Vector3(2.7, 0.18, 0.55), NIGHT)
	b.box(Vector3(0, 0.15, 0), Vector3(2.5, 0.06, 0.34), SILVER)
	for x in [-0.85, 0.0, 0.85]:
		_star(b, Vector3(x, 0.19, 0), 0.17, 0.06, 4, STAR_GOLD.darkened(0.1))
	b.crystal(Vector3(1.32, 0.0, 0), 0.18, 0.62, Color(CYAN, 0.7), Vector3.ZERO, true)
	b.box(Vector3(1.32, 0.12, 0), Vector3(0.5, 0.24, 0.66), NIGHT_LIGHT)


## A little orrery on a slim post: a lit star in two crossed rings.
static func _void_lamp(b: DecorKit.Brush) -> void:
	b.cyl(Vector3(0, 0.14, 0), 0.42, 0.28, NIGHT, Vector3.ZERO, 6)
	b.cyl(Vector3(0, 0.32, 0), 0.3, 0.1, STAR_GOLD.darkened(0.2), Vector3.ZERO, 6)
	b.limb([Vector3(0, 0.3, 0), Vector3(0, 1.7, 0)], 0.13, 0.07, SILVER, false, 6)
	b.shape("taper", Vector3(0, 1.72, 0), Vector3(0.5, 0.26, 0.5), STAR_GOLD.darkened(0.2), Vector3(180, 0, 0))
	b.crystal(Vector3(0, 1.98, 0), 0.2, 0.6, Color(CYAN, 0.6), Vector3.ZERO, true)
	b.ring(Vector3(0, 2.28, 0), 0.5, 0.07, STAR_GOLD.darkened(0.12), Vector3(64, 20, 0))
	b.ring(Vector3(0, 2.28, 0), 0.4, 0.05, SILVER, Vector3(-40, 70, 0))


## Constellations inlaid beside and across the trail: gold stars joined by thin cyan lines.
static func _void_way(k: DecorKit, b: DecorKit.Brush) -> void:
	for start in [-57.0, -36.0, -18.0, 10.0, 34.0, 53.0]:
		var before := Vector3.INF
		for i in 5:
			var x: float = start + (i - 2) * k.rng.randf_range(2.0, 2.6)
			var at := _on_way(x) + Vector3(0, 0.03, (1.5 if i % 2 else -1.4) * k.rng.randf_range(0.4, 1.0))
			_star(b, at + Vector3(0, 0.015, 0), 0.55 if i % 2 else 0.8, 0.16 if i % 2 else 0.24, 4 if i % 2 else 8, STAR_GOLD, false, 12.0 * i)
			if before.is_finite():
				_vein(b, [before, at], 0.09, Color(CYAN, 0.75), true, true)
			before = at


## A standing ring of runes over the way, broken where the camera looks through it.
static func _void_arch(b: DecorKit.Brush, tall: bool) -> void:
	for part in [[PI * (0.53 if tall else 0.6), PI + 0.2, 10], [-0.2, PI * (0.2 if tall else 0.1), 5]]:
		var arc := []
		for i in part[2]:
			var a := lerpf(part[0], part[1], i / (part[2] - 1.0))
			arc.append(Vector3(0, 1.2 + sin(a) * 4.8, cos(a) * 4.9))
		b.limb(arc, 0.42, 0.42, NIGHT_LIGHT, false, 6)
		b.limb(arc.map(func(p): return Vector3(0, 1.2 + (p.y - 1.2) * 1.09, p.z * 1.09)), 0.14, 0.14, STAR_GOLD.darkened(0.12), false, 5)
		for i in range(1, arc.size() - 1, 2):
			var p: Vector3 = arc[i]
			var turn := Vector3(rad_to_deg(-atan2(p.y - 1.2, p.z)), 0, 0)
			b.box(p, Vector3(0.95, 0.34, 0.34), SILVER, turn)
			b.box(p, Vector3(1.0, 0.16, 0.16), Color(CYAN, 0.6), turn, true)
		for tip in [arc[0], arc[arc.size() - 1]]:
			if tip.y > 2.0:
				b.crystal(tip - Vector3(0, 0.5, 0), 0.36, 1.1, Color(CYAN, 0.6), Vector3(20, 0, 15), true)
	for side in [-1.0, 1.0]:
		b.rock(Vector3(0, 0.2, side * 4.9), Vector3(2.0, 1.0, 1.7), NIGHT)
	for spec in [[1.0, 5.4, -3.2, 0.7], [-0.9, 6.3, -1.8, 0.5], [0.8, 3.4, 5.0, 0.6]]:
		b.box(Vector3(spec[0], spec[1], spec[2]), Vector3(1.0, 1.4, 0.9) * float(spec[3]), NIGHT_LIGHT, Vector3(spec[1] * 20.0, spec[2] * 30.0, 20))


static func _zodiac(k: DecorKit, b: DecorKit.Brush, r: float, tips: int) -> void:
	_worn(k, b, Vector3(0, 0.02, 0), r * 0.9, r, SILVER, 12, 0.85)
	_band(b, Vector3(0, 0.028, 0), r * 0.82, r * 0.84, Color(CYAN, 0.75), 0, 360, true, 48)
	for i in tips:
		var a := TAU * i / tips
		var c := TAU * (i + 2) / tips
		_star(b, Vector3(cos(a) * r * 0.83, 0.045, sin(a) * r * 0.83), r * 0.075, r * 0.025, 4, STAR_GOLD, false, rad_to_deg(a))
		_vein(b, [Vector3(cos(a), 0, sin(a)) * r * 0.82 + Vector3(0, 0.024, 0), Vector3(cos(c), 0, sin(c)) * r * 0.82 + Vector3(0, 0.024, 0)], 0.07, SILVER, false, true)


static func _void_court(k: DecorKit, b: DecorKit.Brush, c: Vector3) -> void:
	_zodiac(k, b, 5.5, 7)
	_star(b, Vector3(0, 0.035, 0), 2.2, 0.7, 8, STAR_GOLD)
	for deg in [232.0, 262.0]:
		var p := _by(k, c, deg, 1.9, 0.9)
		if p.is_finite():
			_obelisk(b, p, _face(p), 3.6)
	for deg in [60.0, 90.0, 120.0]:
		var p := _by(k, c, deg, 1.8, 1.0)
		if p.is_finite():
			_shards(k, b, p, 0.9)


static func _shards(k: DecorKit, b: DecorKit.Brush, p: Vector3, s: float, color := CYAN) -> void:
	b.rock(p + Vector3(0, 0.1, 0) * s, Vector3(2.0, 0.6, 1.7) * s, NIGHT)
	for i in 5:
		var a := TAU * i / 5.0 + k.rng.randf()
		b.crystal(p + Vector3(cos(a) * 0.45, 0.05, sin(a) * 0.45) * s, 0.2 * s, k.rng.randf_range(0.7, 1.5) * s, Color(color, 0.75) if i % 2 else NIGHT_LIGHT.lightened(0.15), Vector3(sin(a) * 22.0, 0, -cos(a) * 22.0), i % 2 == 1)


## A star that fell: a dim cracked globe in its crater, embers of light in the cracks.
static func _fallen_star(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	for i in 7:
		var a := TAU * i / 7.0
		b.rock(p + Vector3(cos(a) * 1.35, 0.06, sin(a) * 1.35) * s, Vector3(1.0, 0.5, 0.7) * s, NIGHT if i % 2 else NIGHT_LIGHT, Vector3(0, -rad_to_deg(a) + 90.0, 0))
	_band(b, p + Vector3(0, 0.025, 0), 0.0, 1.3 * s, Color("191a3c"), 0, 360, false, 16)
	b.ball(p + Vector3(0, 0.42, 0) * s, Vector3.ONE * 1.12 * s, Color(STAR_GOLD, 0.5), true)
	for spec in [[0.35, 0.75, 0.1, 0.85], [-0.38, 0.6, 0.25, 0.8], [0.05, 0.5, -0.4, 0.95], [0.1, 0.35, 0.48, 0.7], [-0.1, 0.9, -0.1, 0.62]]:
		b.rock(p + Vector3(spec[0], spec[1], spec[2]) * s, Vector3(0.86, 0.6, 0.8) * spec[3] * s, Color("7f7bb8"), Vector3(spec[0] * 90.0, spec[2] * 200.0, spec[1] * 40.0))


## A tear in space, facing +z before `yaw`: a black heart, a lit edge, shards round it.
static func _tear(b: DecorKit.Brush, p: Vector3, yaw: float, h: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	var edge := func(w: float, t: float, z: float) -> Array:
		var out := [p + turn * Vector3(0, h * t + 0.2, z)]
		for spec in [[0.17, 0.78], [0.12, 0.62], [0.24, 0.42], [0.13, 0.25], [0.02, 0.0], [-0.1, 0.2], [-0.22, 0.38], [-0.13, 0.56], [-0.2, 0.74]]:
			out.append(p + turn * Vector3(spec[0] * h * w, h * (0.5 + (float(spec[1]) - 0.5) * t) + 0.2, z))
		return out
	_poly(b, edge.call(1.25, 1.1, 0.0), Color(CYAN, 0.45), true, turn * Vector3.BACK)
	_poly(b, edge.call(1.0, 1.0, 0.04), Color("d9c4ff"), true, turn * Vector3.BACK)
	_poly(b, edge.call(0.78, 0.9, 0.08), Color("0d0a24"), true, turn * Vector3.BACK)
	_poly(b, edge.call(1.0, 1.0, -0.06), Color("0d0a24"), true, turn * Vector3.FORWARD)
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		b.crystal(p + turn * Vector3(cos(a) * h * 0.36, h * 0.52 + sin(a) * h * 0.46, 0.2), h * 0.035, h * 0.13, SILVER, Vector3(i * 40, i * 70, i * 25))


static func _void_forge(b: DecorKit.Brush, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO)
	b.cyl(Vector3(0, 0.25, 0), 2.7, 0.5, NIGHT, Vector3.ZERO, 8)
	b.cyl(Vector3(0, 0.55, 0), 2.4, 0.16, STAR_GOLD.darkened(0.2), Vector3.ZERO, 8)
	b.shape("taper", Vector3(0, 2.1, -0.2), Vector3(4.0, 3.2, 3.6), NIGHT_LIGHT)
	b.cyl(Vector3(0, 3.7, -0.2), 1.15, 0.3, STAR_GOLD.darkened(0.2), Vector3.ZERO, 8)
	b.shape("taper", Vector3(0, 4.3, -0.2), Vector3(1.4, 1.2, 1.4), NIGHT, Vector3(180, 0, 0))
	b.box(Vector3(0, 1.45, 1.18), Vector3(1.9, 1.8, 0.6), NIGHT, Vector3(-14, 0, 0))
	b.box(Vector3(0, 1.4, 1.42), Vector3(1.35, 1.25, 0.3), Color(Color("ffb23e"), 0.5), Vector3(-14, 0, 0), true)
	b.box(Vector3(0, 1.3, 1.52), Vector3(0.8, 0.7, 0.24), Color(Color("fff0b8"), 0.5), Vector3(-14, 0, 0), true)
	for side in [-1.0, 1.0]:
		b.limb([Vector3(side * 1.9, 0.5, 0.3), Vector3(side * 2.3, 2.4, 0), Vector3(side * 1.5, 4.4, -0.2), Vector3(side * 0.5, 5.2, -0.2)], 0.2, 0.1, SILVER, false, 6)
		b.box(Vector3(side * 1.05, 1.5, 1.4), Vector3(0.24, 1.9, 0.6), STAR_GOLD.darkened(0.2), Vector3(-14, 0, 0))
	b.box(Vector3(0, 2.46, 1.1), Vector3(2.4, 0.26, 0.7), STAR_GOLD.darkened(0.2), Vector3(-14, 0, 0))
	b.ball(Vector3(0, 5.4, -0.2), Vector3.ONE * 1.3, Color(Color("ffd977"), 0.5), true)
	b.ring(Vector3(0, 5.4, -0.2), 1.25, 0.12, SILVER, Vector3(24, 0, 12))
	b.ring(Vector3(0, 5.4, -0.2), 1.05, 0.09, STAR_GOLD.darkened(0.12), Vector3(78, 30, 0))
	b.shaft(Vector3(0, 5.0, -0.2), 0.6, 1.6, 6.0, Color("ffc860"), 0.3)
	b.pool(Vector3(0, 0.7, 2.4), 2.6, Color("ffb23e"), 0.4, 12)
	b.xform = keep


static func _anvil(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.cyl(p + Vector3(0, 0.25, 0) * s, 0.6 * s, 0.5 * s, NIGHT, Vector3.ZERO, 8)
	b.box(p + Vector3(0, 0.72, 0) * s, Vector3(0.6, 0.5, 0.45) * s, NIGHT_LIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 1.05, 0) * s, Vector3(1.5, 0.26, 0.6) * s, SILVER, Vector3(0, yaw, 0))
	b.cone(p + turn * Vector3(1.0, 1.05, 0) * s, 0.2 * s, 0.6 * s, SILVER, Vector3(0, yaw, -90))
	b.box(p + Vector3(0, 1.24, 0) * s, Vector3(0.7, 0.12, 0.2) * s, Color(Color("ffc04a"), 0.5), Vector3(0, yaw, 0), true)


static func _void_camp(k: DecorKit, b: DecorKit.Brush, i: int, c: Vector3) -> void:
	var r := c.z
	var p: Vector3
	_worn(k, b, Vector3(0, 0.02, 0), r - 0.8, r - 0.35, SILVER, 14, 0.6)
	_worn(k, b, Vector3(0, 0.03, 0), r - 1.08, r - 0.98, Color(CYAN, 0.75), 9, 0.6, true)
	match i:
		0: # The hollow giants' court: a ring of rune stones, a golem's head and hand in the ground.
			for deg in [200.0, 222.0, 318.0, 340.0]:
				p = _by(k, c, deg, 1.9, 1.1)
				if p.is_finite():
					_obelisk(b, p, _face(p), 3.3)
			for deg in [231.0, 309.0]:
				p = Vector3(cos(deg_to_rad(deg)), 0, sin(deg_to_rad(deg))) * (r + 1.9)
				b.box(p + Vector3(0, 0.2, 0), Vector3(2.4, 0.5, 0.9), NIGHT_LIGHT, Vector3(4, -deg + 90.0, 3))
			p = _by(k, c, 270.0, 3.2, 2.4)
			if p.is_finite():
				_golem_head(b, p, 0.0, 1.25)
			for deg in [35.0, 90.0, 150.0]:
				p = _by(k, c, deg, 1.5, 1.2)
				if p.is_finite():
					_shards(k, b, p, 0.95)
			_star(b, Vector3(0, 0.03, 0), 3.2, 1.1, 4, NIGHT_LIGHT.lightened(0.1))
			_star(b, Vector3(0, 0.04, 0), 2.0, 0.6, 4, SILVER, false, 45.0)
		1: # The cemetery of dead stars: a dim globe on every grave.
			for deg in [202.0, 226.0, 250.0, 290.0, 314.0, 338.0]:
				p = _by(k, c, deg, 1.9, 1.0)
				if p.is_finite():
					_star_grave(b, p, _face(p), k.rng.randf_range(0.9, 1.15))
			for deg in [270.0, 40.0, 90.0, 140.0]:
				p = _by(k, c, deg, 2.2 if deg == 270.0 else 1.7, 1.6)
				if p.is_finite():
					_fallen_star(b, p, 1.3 if deg == 270.0 else 0.85)
		2, 6: # The rifts: tears in the air; at 6 the way itself is in pieces.
			for deg in ([270.0, 218.0, 325.0] if i == 2 else [270.0]):
				p = _by(k, c, deg, 2.4, 1.6)
				if p.is_finite():
					_tear(b, p, _face(p), 5.0 if deg == 270.0 else 3.4)
			for j in 5:
				var a := TAU * j / 5.0 + 0.4
				_crack(k, b, Vector3(cos(a), 0, sin(a)) * 2.2, a, 4.6, 0.4, CYAN)
			if i == 6:
				for j in 7:
					var a := deg_to_rad(196.0 + j * 9.0)
					var at := Vector3(cos(a), 0, sin(a)) * (r + 2.2) + Vector3(0, 0.3 + j * 0.42, 0)
					if _free(k, c.x + at.x, c.y + at.z, 1.0, Vector2(c.x, c.y)):
						b.box(at, Vector3(2.1, 0.32, 1.2), SILVER, Vector3(j % 3 * 4.0, -rad_to_deg(a), j % 2 * 7.0 - 3.0))
						b.rock(at - Vector3(0, 0.35, 0), Vector3(1.6, 0.7, 0.9), NIGHT_LIGHT)
				p = _by(k, c, 322.0, 2.4, 1.4)
				if p.is_finite():
					_door(b, p, _face(p))
			for deg in [30.0, 75.0, 120.0, 155.0]:
				p = _by(k, c, deg, 1.5, 1.1)
				if p.is_finite():
					_shards(k, b, p, 0.9, CYAN if deg < 100.0 else Color("c79bff"))
		3, 7: # The endless tentacles: a nest with its eggs, and the pit they climb from.
			for deg in [205.0, 236.0, 268.0, 300.0, 332.0]:
				p = _by(k, c, deg, 1.9, 1.1)
				if p.is_finite():
					_tentacle(b, p, _face(p) + k.rng.randf_range(-30, 30), k.rng.randf_range(2.8, 4.4), 0.45, FLESH, FLESH_LIGHT)
			for deg in [20.0, 55.0, 95.0, 130.0, 160.0]:
				p = _by(k, c, deg, 1.5, 1.0)
				if p.is_finite():
					if int(deg) % 2 == 0:
						_eggs(b, p, 0.9)
					else:
						_tentacle(b, p, _face(p) + 60.0, 1.3, 0.26, FLESH, FLESH_LIGHT)
			if i == 7:
				_band(b, Vector3(0, 0.02, 0), 0.0, 3.4, Color("12122e"))
				_worn(k, b, Vector3(0, 0.03, 0), 3.4, 3.9, SILVER, 9, 0.85)
				_band(b, Vector3(0, 0.03, 0), 1.5, 1.62, Color(CYAN, 0.6), 0, 360, true, 24)
				_eye_flat(b, 1.3)
			else:
				for j in 6:
					var a := TAU * j / 6.0
					var root := []
					for m in 12:
						var turn := a + sin(m * 0.75 + j) * 0.22 + m * 0.05
						root.append(Vector3(cos(turn), 0, sin(turn)) * (7.6 - m * 0.42) + Vector3(0, 0.02, 0))
					b.limb(root, 0.2, 0.03, FLESH.darkened(0.2), false, 5)
		4: # The supernova forge: the furnace, anvils, ingots of star metal.
			p = _by(k, c, 270.0, 3.6, 2.8)
			if p.is_finite():
				b.xform = Transform3D(Basis(), p)
				_void_forge(b, 1.0)
				b.xform = Transform3D.IDENTITY
			for deg in [222.0, 318.0]:
				p = _by(k, c, deg, 1.8, 1.1)
				if p.is_finite():
					_anvil(b, p, _face(p), 1.25)
			for deg in [198.0, 342.0, 45.0, 135.0]:
				p = _by(k, c, deg, 1.5, 1.0)
				if p.is_finite():
					for j in 6:
						var row := 0 if j < 3 else (1 if j < 5 else 2)
						b.box(p + Vector3([-0.6, 0.0, 0.6, -0.3, 0.3, 0.0][j], 0.2 + row * 0.32, 0), Vector3(0.5, 0.3, 1.2), STAR_GOLD.darkened(0.08 * (j % 3)), Vector3(0, 6.0 * (j % 2), 0))
					b.box(p + Vector3(0, 0.03, 0), Vector3(2.2, 0.1, 1.6), NIGHT)
			_band(b, Vector3(0, 0.02, 0), 2.6, 3.0, STAR_GOLD.darkened(0.15))
			_star(b, Vector3(0, 0.03, 0), 2.5, 0.9, 12, STAR_GOLD)
			_star(b, Vector3(0, 0.04, 0), 1.3, 0.5, 8, Color("fff3cf"))
		5: # Star fragments adrift over their craters.
			for deg in [205.0, 238.0, 272.0, 306.0, 338.0]:
				p = _by(k, c, deg, 2.0, 1.3)
				if p.is_finite():
					b.crystal(p + Vector3(0, 1.3, 0), 0.6, 2.4, Color(STAR_GOLD, 0.6) if int(deg) % 4 == 0 else Color(CYAN, 0.6), Vector3(14, 0, 10), true)
					b.rock(p + Vector3(0.9, 2.6, 0.2), Vector3(0.8, 0.6, 0.7), NIGHT_LIGHT, Vector3(20, 40, 0))
					b.rock(p + Vector3(-0.8, 1.7, 0.3), Vector3(0.6, 0.5, 0.6), SILVER, Vector3(50, 10, 0))
					for j in 6:
						var a := TAU * j / 6.0
						b.rock(p + Vector3(cos(a) * 1.0, 0.05, sin(a) * 1.0), Vector3(0.85, 0.4, 0.6), NIGHT, Vector3(0, -rad_to_deg(a) + 90.0, 0))
			for deg in [30.0, 80.0, 115.0, 155.0]:
				p = _by(k, c, deg, 1.6, 1.3)
				if p.is_finite():
					_fallen_star(b, p, 0.75)
		8: # The supernova's core: a burst held by three rings, its rays burnt into the floor.
			for j in 16:
				var a := TAU * j / 16.0
				var d := Vector3(cos(a), 0, sin(a))
				_petal(b, d * 1.6 + Vector3(0, 0.02, 0), d, 0.5, 4.2 if j % 2 else 2.6, STAR_GOLD if j % 2 else SILVER, Vector3.UP)
			p = _by(k, c, 270.0, 3.4, 2.4)
			if p.is_finite():
				b.cyl(p + Vector3(0, 0.3, 0), 2.0, 0.6, NIGHT, Vector3.ZERO, 8)
				b.cyl(p + Vector3(0, 0.66, 0), 1.7, 0.14, STAR_GOLD.darkened(0.2), Vector3.ZERO, 8)
				var core := p + Vector3(0, 3.2, 0)
				b.ball(core, Vector3.ONE * 1.7, Color(Color("fff0bd"), 0.4), true)
				for j in 10:
					var a := TAU * j / 10.0
					b.crystal(core + Vector3(cos(a), sin(a), 0) * 0.7, 0.2, 1.5 if j % 2 else 1.0, Color(STAR_GOLD, 0.4), Vector3(0, 0, rad_to_deg(a) - 90.0), true)
				b.ring(core, 2.2, 0.12, SILVER, Vector3(70, 0, 14))
				b.ring(core, 1.9, 0.1, STAR_GOLD.darkened(0.12), Vector3(16, 0, -20))
				for side in [-1.0, 1.0]:
					b.limb([p + Vector3(side * 1.6, 0.5, 0), p + Vector3(side * 2.7, 2.2, 0), p + Vector3(side * 2.4, 4.4, 0)], 0.3, 0.08, NIGHT_LIGHT)
			for deg in [215.0, 325.0]:
				p = _by(k, c, deg, 2.0, 1.1)
				if p.is_finite():
					_obelisk(b, p, _face(p), 3.2, STAR_GOLD)
			for deg in [35.0, 90.0, 145.0]:
				p = _by(k, c, deg, 1.5, 1.1)
				if p.is_finite():
					_shards(k, b, p, 0.95, STAR_GOLD)


static func _golem_head(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var keep := b.xform
	b.xform = keep * Transform3D(Basis.from_euler(Vector3(-0.12, deg_to_rad(yaw), 0.12)).scaled(Vector3.ONE * s), p)
	b.box(Vector3(0, 1.0, -0.2), Vector3(2.4, 2.2, 1.9), NIGHT_LIGHT)
	b.box(Vector3(0, 2.2, -0.2), Vector3(2.0, 0.5, 1.6), NIGHT_LIGHT.lightened(0.1))
	b.box(Vector3(0, 1.62, 0.85), Vector3(2.5, 0.42, 0.5), SILVER)
	b.box(Vector3(0, 0.95, 0.95), Vector3(0.42, 0.9, 0.42), SILVER.darkened(0.1))
	b.box(Vector3(0, 0.25, 0.85), Vector3(1.7, 0.5, 0.5), NIGHT)
	for side in [-1.0, 1.0]:
		b.box(Vector3(side * 0.6, 1.22, 0.8), Vector3(0.6, 0.26, 0.12), Color(CYAN, 0.55), Vector3.ZERO, true)
		b.box(Vector3(side * 1.3, 0.9, -0.2), Vector3(0.4, 1.0, 1.0), STAR_GOLD.darkened(0.2))
	_rune(b, Vector3(0, 2.0, 0.63), 0.0, 0.6, CYAN)
	b.xform = keep
	b.rock(p + Vector3(0, 0.05, 0.2), Vector3(4.6, 0.8, 3.4) * s, NIGHT)
	# The hand beside it, fingers up.
	var h := p + Vector3(3.0, 0, 1.0) * s
	b.box(h + Vector3(0, 0.35, 0) * s, Vector3(1.4, 0.9, 0.7) * s, NIGHT_LIGHT, Vector3(-10, 14, 0))
	for j in 4:
		b.box(h + Vector3(-0.52 + j * 0.35, 1.15 + (0.12 if j in [1, 2] else 0.0), 0.08) * s, Vector3(0.28, 0.95, 0.36) * s, NIGHT_LIGHT.lightened(0.08), Vector3(14, 14, 0))


static func _star_grave(b: DecorKit.Brush, p: Vector3, yaw: float, s: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.15, 0), Vector3(1.5, 0.3, 1.0) * s, NIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 0.95 * s, 0), Vector3(1.05, 1.4, 0.34) * s, NIGHT_LIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 1.68 * s, 0), Vector3(1.25, 0.16, 0.5) * s, STAR_GOLD.darkened(0.2), Vector3(0, yaw, 0))
	_orb(b, p + Vector3(0, 2.15 * s, 0), Vector3.ONE * 0.75 * s, Color("8f8cc4"))
	b.ring(p + Vector3(0, 2.15 * s, 0), 0.6 * s, 0.06 * s, SILVER, Vector3(24, yaw, 14))
	_rune(b, p + Vector3(0, 0.95 * s, 0) + turn * Vector3(0, 0, 0.2 * s), yaw, 0.95 * s, CYAN)
	b.box(p + turn * Vector3(0, 0.05, 1.3 * s), Vector3(1.0, 0.14, 1.5) * s, NIGHT, Vector3(0, yaw, 0))


static func _door(b: DecorKit.Brush, p: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	b.box(p + Vector3(0, 0.15, 0), Vector3(3.0, 0.3, 1.6), NIGHT, Vector3(0, yaw, 0))
	for side in [-1.0, 1.0]:
		b.box(p + turn * Vector3(side * 1.1, 1.8, 0), Vector3(0.44, 3.3, 0.6), NIGHT_LIGHT, Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 3.6, 0), Vector3(3.0, 0.5, 0.8), STAR_GOLD.darkened(0.2), Vector3(0, yaw, 0))
	b.box(p + Vector3(0, 1.75, 0), Vector3(1.8, 3.1, 0.12), Color("15103a"), Vector3(0, yaw, 0), true)
	for j in 6:
		_petal(b, p + turn * Vector3(sin(j * 2.3) * 0.6, 0.7 + j * 0.42, 0.1), Vector3.UP, 0.12, 0.3, CYAN if j % 2 else STAR_GOLD, turn * Vector3.BACK, true)


static func _eggs(b: DecorKit.Brush, p: Vector3, s: float) -> void:
	b.rock(p + Vector3(0, 0.05, 0), Vector3(2.4, 0.5, 2.0) * s, FLESH.darkened(0.3))
	for spec in [[0.0, 0.0, 1.0], [0.7, 0.35, 0.72], [-0.65, 0.3, 0.8], [0.15, 0.75, 0.6]]:
		var e := p + Vector3(spec[0], 0.55 * spec[2], spec[1]) * s
		_orb(b, e, Vector3(0.95, 1.25, 0.95) * spec[2] * s, Color("9a86d6"))
		b.crystal(e + Vector3(0, 0.1, 0.38 * spec[2]) * s, 0.12 * spec[2] * s, 0.5 * spec[2] * s, Color(CYAN, 0.3), Vector3(-10, 0, 0), true)


static func _eye_flat(b: DecorKit.Brush, r: float) -> void:
	_poly(b, [Vector3(-r * 1.5, 0.04, 0), Vector3(-r * 0.6, 0.04, -r * 0.75), Vector3(r * 0.6, 0.04, -r * 0.75), Vector3(r * 1.5, 0.04, 0), Vector3(r * 0.6, 0.04, r * 0.75), Vector3(-r * 0.6, 0.04, r * 0.75)], FLESH_LIGHT)
	_band(b, Vector3(0, 0.05, 0), 0.0, r * 0.62, Color(STAR_GOLD, 0.6), 0, 360, true, 20)
	_poly(b, [Vector3(-r * 0.16, 0.06, 0), Vector3(0, 0.06, -r * 0.55), Vector3(r * 0.16, 0.06, 0), Vector3(0, 0.06, r * 0.55)], Color("12122e"))


static func _void_boss(k: DecorKit, b: DecorKit.Brush) -> void:
	var c := Vector3(30, 26, 9)
	_band(b, Vector3(0, 0.014, 0), 0.0, 8.9, Color("1d1e45"))
	_zodiac(k, b, 8.8, 12)
	_worn(k, b, Vector3(0, 0.03, 0), 5.0, 5.3, STAR_GOLD.darkened(0.1), 8, 0.9)
	_star(b, Vector3(0, 0.032, 0), 4.7, 1.7, 8, NIGHT_LIGHT.lightened(0.12))
	_star(b, Vector3(0, 0.042, 0), 3.3, 1.2, 8, STAR_GOLD, false, 22.5)
	_band(b, Vector3(0, 0.05, 0), 0.0, 1.35, Color("0d0c26"))
	_band(b, Vector3(0, 0.055, 0), 1.35, 1.5, Color(CYAN, 0.6), 0, 360, true, 28)
	# Pylons of the emperor: a caught star on each.
	for deg in [200.0, 235.0, 270.0, 305.0, 340.0]:
		var p := _by(k, c, deg, 1.7, 1.0)
		if p.is_finite():
			_obelisk(b, p, _face(p), 4.2)
			b.crystal(p + Vector3(0, 5.0, 0), 0.34, 1.3, Color(STAR_GOLD if deg == 270.0 else CYAN, 0.5), Vector3.ZERO, true)
			b.ring(p + Vector3(0, 5.6, 0), 0.75, 0.08, STAR_GOLD.darkened(0.12), Vector3(20, 0, deg))
	for deg in [20.0, 75.0, 110.0, 160.0]:
		var p := _by(k, c, deg, 1.7, 1.3)
		if p.is_finite():
			if deg in [75.0, 160.0]:
				_fallen_star(b, p, 0.95)
			else:
				_shards(k, b, p, 1.1)


# Past the rim.

static func _void_planet(k: DecorKit, b: DecorKit.Brush) -> void:
	var at := Vector3(0, 34, 0)
	b.ball(at, Vector3.ONE * 19.0, Color(Color("ffc25a"), 0.8), true)
	b.ball(at + Vector3(3.4, 2.6, 3.4), Vector3.ONE * 13.0, Color(Color("fff2c4"), 0.8), true)
	# The crust in plates over the molten core; those of the wound drift off.
	for i in 34:
		var y := 1.0 - 2.0 * (i + 0.5) / 34.0
		var a := i * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var wound := maxf(0.0, d.dot(Vector3(0.62, 0.42, 0.66)) - 0.45)
		var size := 12.0 if wound == 0.0 else 5.6
		var out := 9.2 + wound * 26.0
		var tone := NIGHT_LIGHT.lerp(Color("8f8bd0"), k.rng.randf()) if i % 5 else Color("a9b4e8")
		b.rock(at + d * out, Vector3(size, size * 0.62, size * k.rng.randf_range(0.85, 1.05)), tone, Vector3(rad_to_deg(acos(clampf(d.y, -1, 1))), rad_to_deg(atan2(d.x, d.z)), 0))
	# Its ring, tilted, with a bite out of it.
	b.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(20), 0, deg_to_rad(-17))), at)
	_band(b, Vector3.ZERO, 18.5, 21.5, SILVER, 30, 338)
	_band(b, Vector3(0, 0.1, 0), 22.2, 25.5, Color("8a86cc"), 24, 344)
	_band(b, Vector3(0, 0.2, 0), 26.0, 26.7, STAR_GOLD, 20, 350)
	_band(b, Vector3(0, 0.15, 0), 21.6, 22.0, Color(CYAN, 0.8), 30, 338, true)
	for i in 9:
		var a := deg_to_rad(-14.0 + i * 5.0)
		b.rock(Vector3(cos(a), 0, sin(a)) * k.rng.randf_range(20, 27) + Vector3(0, k.rng.randf_range(-1.5, 1.5), 0), Vector3.ONE * k.rng.randf_range(1.2, 3.0), SILVER, Vector3(i * 40, i * 70, 0))
	b.xform = Transform3D.IDENTITY
	b.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at + Vector3(4, 3, 12))
	b.pool(Vector3.ZERO, 30.0, Color("ffb85a"), 0.24, 20)
	b.xform = Transform3D.IDENTITY
	# What has fallen of it, down to the ground.
	for spec in [[-9, 12, 4, 5.0], [6, 8, 7, 3.6], [-2, 3, 8, 6.5], [11, 1.5, 6, 7.5], [-13, 1.5, 5, 8.0], [15, 14, 2, 3.0]]:
		b.rock(Vector3(spec[0], spec[1], spec[2]), Vector3(1.0, 0.75, 0.9) * float(spec[3]), NIGHT_LIGHT, Vector3(spec[0] * 9.0, spec[2] * 30.0, 0))
		b.crystal(Vector3(spec[0], float(spec[1]) + 0.5, spec[2]), float(spec[3]) * 0.12, float(spec[3]) * 0.7, Color(CYAN, 0.7), Vector3(10, 0, spec[0] * 2.0), true)


static func _void_hole(b: DecorKit.Brush) -> void:
	var at := Vector3(0, 40, 0)
	var big := Vector3.ONE * 1.3
	b.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(28), 0, deg_to_rad(16)), EULER_ORDER_ZXY).scaled(big), at)
	b.pool(Vector3(0, -0.2, 0), 44.0, Color("ff9a4a"), 0.42, 28)
	b.pool(Vector3(0, 0.3, 0), 28.0, Color("ffd98a"), 0.5, 28)
	for spec in [[12.5, 14.6, "fff3cf"], [14.9, 17.4, "ffd173"], [17.9, 20.4, "ff9f4d"], [21.2, 22.4, "d9663f"], [24.0, 24.7, "a24a78"]]:
		_band(b, Vector3.ZERO, spec[0], spec[1], Color(Color(String(spec[2])), 0.8), spec[0] * 11.0, spec[0] * 11.0 + 345.0 - spec[0] * 3.0, true, 64)
	for i in 14:
		var a := TAU * i / 14.0
		b.rock(Vector3(cos(a), 0.02 * i, sin(a)) * (26.0 + i % 4 * 2.2), Vector3.ONE * (1.0 + i % 3 * 0.8), NIGHT_LIGHT, Vector3(i * 40, i * 60, 0))
	b.xform = Transform3D(Basis().scaled(big), at)
	b.shape("ring3", Vector3(0, 0, 0), Vector3.ONE * 21.6, Color(Color("fff3cf"), 0.8), Vector3(90, 0, 0), true)
	b.ball(Vector3.ZERO, Vector3.ONE * 19.4, Color("05040f"), true)
	b.xform = Transform3D.IDENTITY
	# The ground under it lifts: slabs drawn up in a spiral.
	for i in 16:
		var a := i * 0.62
		var r := 15.0 - i * 0.62
		b.box(Vector3(cos(a) * r, 0.8 + i * 1.35, sin(a) * r * 0.7), Vector3(4.6 - i * 0.18, 1.1, 3.2 - i * 0.1), NIGHT_LIGHT if i % 2 else SILVER, Vector3(i * 5, i * 38, i * 4))
	b.rock(Vector3(0, 0, 0), Vector3(36, 5, 20), NIGHT)


static func _void_platforms(k: DecorKit, b: DecorKit.Brush) -> void:
	for spec in [[-15.0, 6.0, 0.0, 12.0], [1.0, 12.0, -7.0, 15.0], [18.0, 19.0, -12.0, 13.0]]:
		var p := Vector3(spec[0], spec[1], spec[2])
		var w: float = spec[3]
		_isle(b, p, w, NIGHT_LIGHT, NIGHT_LIGHT.darkened(0.15))
		b.cyl(p + Vector3(0, w * 0.06, 0), w * 0.44, 0.8, SILVER, Vector3.ZERO, 12)
		b.cyl(p + Vector3(0, w * 0.06 - 0.25, 0), w * 0.46, 0.4, STAR_GOLD.darkened(0.15), Vector3.ZERO, 12)
		for i in 4:
			var a := TAU * i / 4.0 + 0.6
			var h := w * (0.42 if i != 1 else 0.2)
			_column(b, p + Vector3(cos(a) * w * 0.34, w * 0.07, sin(a) * w * 0.34), w * 0.035, h, i != 1, SILVER, STAR_GOLD.darkened(0.15))
		b.crystal(p + Vector3(0, w * 0.16, 0), w * 0.07, w * 0.36, Color(CYAN, 0.6), Vector3.ZERO, true)
		b.crystal(p - Vector3(0, w * 0.75, 0), w * 0.06, w * 0.24, Color(CYAN, 0.6), Vector3(180, 0, 0), true)
	for i in 9:
		b.box(Vector3(-24 + i * 1.6, 0.6 + i * 0.6, 6.5 - i * 0.5), Vector3(2.4, 0.5, 3.4), SILVER, Vector3(0, 12, k.rng.randf_range(-8, 8)))
	for i in 5:
		b.box(Vector3(-8.0 + i * 1.8, 7.4 + i * 1.0, -1.5 - i * 0.8), Vector3(1.8, 0.45, 3.0), SILVER, Vector3(0, 10, k.rng.randf_range(-10, 10)))
		b.box(Vector3(8.0 + i * 1.8, 13.8 + i * 1.1, -8.5 - i * 0.6), Vector3(1.8, 0.45, 3.0), SILVER, Vector3(0, 10, k.rng.randf_range(-10, 10)))


static func _void_astrolabe(b: DecorKit.Brush) -> void:
	b.rock(Vector3(0, 0, 0), Vector3(26, 5, 16), NIGHT)
	b.cyl(Vector3(0, 3.0, 0), 6.0, 2.4, NIGHT_LIGHT, Vector3.ZERO, 12)
	b.cyl(Vector3(0, 4.3, 0), 6.3, 0.5, STAR_GOLD.darkened(0.15), Vector3.ZERO, 12)
	b.shape("taper", Vector3(0, 7.2, 0), Vector3(5, 6, 5), SILVER)
	var at := Vector3(0, 20, 0)
	b.ring(at, 12.0, 0.9, STAR_GOLD.darkened(0.12), Vector3(78, 12, 0))
	b.ring(at, 10.0, 0.7, SILVER, Vector3(30, 0, 24))
	b.ring(at, 8.0, 0.6, NIGHT_LIGHT.lightened(0.2), Vector3(-50, 40, 0))
	b.ball(at, Vector3.ONE * 5.2, Color(CYAN, 0.6), true)
	b.limb([Vector3(0, 9, 0), at + Vector3(0, -2.4, 0)], 0.9, 0.3, STAR_GOLD.darkened(0.15))
	for spec in [[10.8, 4.6, 2.0, 2.2, "ffcf6a"], [-7.8, -5.6, 3.0, 2.8, "b9bce0"], [3.0, 7.0, 2.0, 1.8, "b06cc4"]]:
		_orb(b, at + Vector3(spec[0], spec[1], spec[2]), Vector3.ONE * float(spec[3]), Color(String(spec[4])))
	for side in [-1.0, 1.0]:
		_obelisk(b, Vector3(side * 11, 1.2, 3), 0.0, 9.0)


static func _void_nebula(k: DecorKit, b: DecorKit.Brush) -> void:
	for spec in [[300.0, 58.0, "5cc8ff", "8a5cff", 11.0], [212.0, 50.0, "c070ff", "4a8cff", 14.0], [55.0, 62.0, "4fd8e8", "a05cff", 12.0], [140.0, 46.0, "ff8ac8", "6a5cff", 13.0]]:
		var points := []
		for i in 11:
			var a := deg_to_rad(float(spec[0]) + (i / 10.0 - 0.5) * float(spec[1]))
			var r := k.radius + 38.0 + sin(i * 1.5) * 6.0
			points.append(Vector3(cos(a) * r, float(spec[4]) + sin(i * 0.9) * 3.0, sin(a) * r))
		# Three widths over each other, so its ends fade instead of being cut.
		for cut in 4:
			b.curtain(points.slice(cut, 11 - cut), 40.0, Color(String(spec[2])), Color(String(spec[3])), 0.12)
