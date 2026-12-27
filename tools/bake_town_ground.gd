extends SceneTree
## Bakes the town's ground from its plan (TownPlan: paths(), squares(), LAKE, DISTRICTS), so
## the town only has to load it. Run again whenever the plan changes:
##   godot --headless --path . --script res://tools/bake_town_ground.gd
##   godot --headless --path . --import
## Writes, under assets/textures/town:
##   ground_mask.png   512 x 512 over TownGround's MASK_HALF either way:
##                     R how far inside the paving (0.5 its edge, +-4 m), G bare sand or soil,
##                     B broad painterly patches of the meadow
##   ground_land.res   one mesh: the meadow with every district's tint, the hills beyond the
##                     walkable ground, the kerb stones along every street, the medallions set
##                     into the streets. Its "off" metadata holds the distance to the paving
##                     every metre (bytes, 0.1 m each), "tints" the meadow's and the flowers'
##                     colour every 6 m (7 bytes each), for what is planted (TownGround).

const HALF := 144.0
const N := 512
## Far edge of the hills.
const FAR := 330.0
const OUT := "res://assets/textures/town/"
const KERB := 0.42

## Meadow greens (sRGB) and what each district lays over them: [grass, stone, flowers].
const GREENS: Array[Color] = [Color("a4cc78"), Color("c3d67c"), Color("8cc08e")]
const LOOKS := {
	"plaza": [Color("aed082"), Color("f2e0c6"), Color("ff9ac2")],
	"market": [Color("bfcf78"), Color("f1d4ae"), Color("ffb347")],
	"academy": [Color("98c6a4"), Color("cfd3ec"), Color("8fa2ff")],
	"temple": [Color("bedab8"), Color("ebe3f3"), Color("d9b8ff")],
	"portals": [Color("8cc8b0"), Color("cdc9ea"), Color("66e0ff")],
	"arena": [Color("bacb80"), Color("ecc6b2"), Color("ff7d86")],
	"lake": [Color("a3ce98"), Color("ecdcb4"), Color("ffffff")],
	"forest": [Color("62aa9c"), Color("b7c7b4"), Color("7ff0e0")],
	"avenue": [Color("b2d286"), Color("f7d9c8"), Color("ff8fc4")],
	"harbour": [Color("a4cfaa"), Color("dcdfe8"), Color("9ad8ff")],
	"lavender": [Color("a9cf8f"), Color("e6d6e6"), Color("c19bff")],
	"orchard": [Color("d3c453"), Color("f3d79c"), Color("ffcf4a")],
	"flowers": [Color("bed68a"), Color("f5d6cf"), Color("ff86b4")],
}

var _groups: Array = []
var _field := PackedFloat32Array()


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	_collect()
	_fill()
	print("field ", Time.get_ticks_msec() - t0, " ms")
	_mask()
	print("mask ", Time.get_ticks_msec() - t0, " ms")
	_land()
	print("done ", Time.get_ticks_msec() - t0, " ms")
	quit()


## The paving's shapes: [a, b, half width] capsules by path, circles, the market's rectangle.
func _collect() -> void:
	for path in TownPlan.paths():
		var list := []
		for i in path.size() - 1:
			list.append([path[i], path[i + 1], TownPlan.STREET_HALF])
		_groups.append(list)
	for s in TownPlan.squares():
		_groups.append([[Vector2(s.x, s.y), Vector2(s.x, s.y), s.z]])


## Distance off the paving (below 0 on it); where two ways meet the corner is swept round.
func _off(p: Vector2) -> float:
	var best := 60.0
	for list: Array in _groups:
		var d := 60.0
		for s: Array in list:
			var a: Vector2 = s[0]
			var ab: Vector2 = s[1] - a
			var l := ab.length_squared()
			var q := p - a
			if l > 0.0:
				q -= ab * clampf(q.dot(ab) / l, 0.0, 1.0)
			d = minf(d, q.length() - float(s[2]))
		best = _join(best, d, 2.6)
	# The market street, paved from booth to booth (TownPlan.off_street).
	var m := Vector2(absf(p.x - 77.0) - 37.0, absf(p.y) - 10.5)
	var box := minf(maxf(m.x, m.y), 0.0) + Vector2(maxf(m.x, 0.0), maxf(m.y, 0.0)).length()
	return _join(best, box, 2.6)


static func _join(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25


func _fill() -> void:
	_field.resize(N * N)
	for y in N:
		for x in N:
			_field[y * N + x] = _off(_at(x, y))


static func _at(x: float, y: float) -> Vector2:
	return Vector2((x + 0.5) / N * 2.0 - 1.0, (y + 0.5) / N * 2.0 - 1.0) * HALF


func _mask() -> void:
	var broad := FastNoiseLite.new()
	broad.seed = 7
	broad.frequency = 0.035
	broad.fractal_octaves = 3
	broad.domain_warp_enabled = true
	broad.domain_warp_amplitude = 14.0
	broad.domain_warp_frequency = 0.03
	var fine := FastNoiseLite.new()
	fine.seed = 21
	fine.frequency = 0.16
	var img := Image.create(N, N, false, Image.FORMAT_RGB8)
	var lake := Vector2(TownPlan.LAKE.x, TownPlan.LAKE.z)
	for y in N:
		for x in N:
			var p := _at(x, y)
			var d := _field[y * N + x]
			var f := fine.get_noise_2dv(p)
			# The shore: sand round the lake, thinning out in tongues.
			var shore := p.distance_to(lake) - TownPlan.LAKE_R
			var sand := 1.0 - smoothstep(2.2, 5.6, shore + f * 2.4)
			# A trodden, bare hem beside the streets, only here and there.
			var hem := (1.0 - smoothstep(0.1, 1.3, d)) * smoothstep(0.15, 0.4, f) * 0.5
			img.set_pixel(x, y, Color(clampf(0.5 - d / 8.0, 0.0, 1.0), clampf(maxf(sand, hem), 0.0, 1.0), clampf(0.5 + broad.get_noise_2dv(p) * 0.75 + f * 0.10, 0.0, 1.0)))
	img.save_png(OUT + "ground_mask.png")


# --- The mesh -----------------------------------------------------------------------------------

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
## x: 0 the land, 1 a kerb stone, 2 a medallion; y: a number of its own.
var _uv2 := PackedVector2Array()
## The stones' tint (8 bits a channel) and the flowers' colour and number (6 bits each), each
## packed into one whole number (a vertex takes few extra attributes in the web's renderer).
var _extra := PackedFloat32Array()
var _ix := PackedInt32Array()
var _wide := FastNoiseLite.new()


func _put(p: Vector3, normal: Vector3, col: Color, uv: Vector2, kind: float, own: float, stone: Color, bloom: Color) -> int:
	_v.append(p)
	_n.append(normal)
	_c.append(col)
	_uv.append(uv)
	_uv2.append(Vector2(kind, own))
	_extra.append(stone.r8 * 65536.0 + stone.g8 * 256.0 + stone.b8)
	_extra.append((((roundf(bloom.r * 63.0) * 64.0) + roundf(bloom.g * 63.0)) * 64.0 + roundf(bloom.b * 63.0)) * 64.0 + roundf(bloom.a * 63.0))
	return _v.size() - 1


func _land() -> void:
	_wide.seed = 5
	_wide.frequency = 0.011
	var axis: Array[float] = []
	for a: float in [330.0, 296.0, 264.0, 236.0, 212.0, 192.0, 176.0, 163.0, 153.0]:
		axis.append(-a)
	for i in 49:
		axis.append(-HALF + 6.0 * i)
	for a: float in [153.0, 163.0, 176.0, 192.0, 212.0, 236.0, 264.0, 296.0, 330.0]:
		axis.append(a)
	var m := axis.size()
	for z in axis:
		for x in axis:
			var p := Vector2(x, z)
			# The corners of the square are drawn in to a round world.
			if p.length() > FAR:
				p = p.normalized() * FAR
			var look := _look(p)
			_put(Vector3(p.x, TownHills.height(p), p.y), TownHills.slope(p), look[0], Vector2.ZERO, 0.0, 0.0, look[1], look[2])
	for i in m - 1:
		for j in m - 1:
			var a := i * m + j
			if _v[a].length() > FAR - 1.0 and _v[a + 1].length() > FAR - 1.0 and _v[a + m].length() > FAR - 1.0 and _v[a + m + 1].length() > FAR - 1.0:
				continue
			_ix.append_array(PackedInt32Array([a, a + 1, a + m + 1, a, a + m + 1, a + m]))
	var land := _ix.size() / 3
	_kerbs()
	var kerbs := _ix.size() / 3 - land
	_medallions()
	print("land %d, kerbs %d, medallions %d triangles, %d vertices" % [land, kerbs, _ix.size() / 3 - land - kerbs, _v.size()])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_NORMAL] = _n
	arrays[Mesh.ARRAY_COLOR] = _c
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_TEX_UV2] = _uv2
	arrays[Mesh.ARRAY_CUSTOM0] = _extra
	arrays[Mesh.ARRAY_INDEX] = _ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var side := int(HALF * 2.0)
	var off := PackedByteArray()
	off.resize(side * side)
	for z in side:
		for x in side:
			var at := Vector2(x + 0.5, z + 0.5) / side * N
			var d := _field[mini(int(at.y), N - 1) * N + mini(int(at.x), N - 1)]
			off[z * side + x] = clampi(int(round(d * 10.0)) + 40, 0, 255)
	mesh.set_meta("off", off)
	var tints := PackedByteArray()
	for z in 49:
		for x in 49:
			var look := _look(Vector2(x, z) * 6.0 - Vector2(HALF, HALF))
			var g: Color = look[0]
			var b: Color = look[2]
			tints.append_array(PackedByteArray([g.r8, g.g8, g.b8, b.r8, b.g8, b.b8, b.a8]))
	mesh.set_meta("tints", tints)
	# What stands on it is another tool's (tools/bake_town_footprint.gd): carried over.
	if ResourceLoader.exists("res://assets/textures/town/ground_land.res"):
		mesh.set_meta("built", load("res://assets/textures/town/ground_land.res").get_meta("built", PackedByteArray()))
	mesh.set_meta("half", HALF)
	ResourceSaver.save(mesh, OUT + "ground_land.res", ResourceSaver.FLAG_COMPRESS)


## [grass, stone, flowers (alpha: how many)] at a spot: the meadow's greens, and over them the
## districts, each fading out past its edge.
func _look(p: Vector2) -> Array:
	var w := _wide.get_noise_2dv(p)
	var grass := GREENS[0].lerp(GREENS[1], smoothstep(-0.05, 0.4, w)).lerp(GREENS[2], smoothstep(0.05, 0.45, -w))
	var stone := Color("f1e0c8")
	var bloom := Color("fff2b8").lerp(Color("ffffff"), smoothstep(-0.2, 0.2, w))
	bloom.a = 0.55 + 0.45 * smoothstep(-0.1, 0.35, _wide.get_noise_2d(p.x * 2.0 + 90.0, p.y * 2.0))
	var past := p.length() - 146.0
	if past > 0.0:
		# The hills: deeper, bluer green with the distance.
		return [grass.lerp(Color("8cc695"), smoothstep(0.0, 90.0, past) * 0.7), stone, bloom]
	for d: Dictionary in TownPlan.DISTRICTS:
		var out := 0.0
		if d.has("radius"):
			out = p.distance_to(d.center) - float(d.radius)
		else:
			var r: Rect2 = d.rect
			var q := (p - r.get_center()).abs() - r.size * 0.5
			out = maxf(q.x, q.y)
		var field: bool = d.id in ["lavender", "orchard", "flowers", "forest"]
		var k := 1.0 - smoothstep(-5.0, 5.0, out)
		var tint: Array = LOOKS[d.id]
		grass = grass.lerp(tint[0], k * (0.9 if field else 0.55))
		stone = stone.lerp(tint[1], 1.0 - smoothstep(-6.0, 6.0, out))
		var many := bloom.a
		bloom = bloom.lerp(tint[2], k)
		bloom.a = lerpf(many, 1.0 if field else 0.8, k)
	return [grass, stone, bloom]


## The laid border: stones along the line where the paving ends (the zero line of the field,
## followed cell by cell and joined), a low rounded ridge KERB wide.
func _kerbs() -> void:
	var links := {}
	for y in N - 1:
		for x in N - 1:
			var f := [_field[y * N + x], _field[y * N + x + 1], _field[(y + 1) * N + x + 1], _field[(y + 1) * N + x]]
			var corner := [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x + 1, y + 1), Vector2i(x, y + 1)]
			var cross := []
			for e in 4:
				var a: float = f[e]
				var b: float = f[(e + 1) % 4]
				if (a < 0.0) != (b < 0.0):
					var ca: Vector2i = corner[e]
					var cb: Vector2i = corner[(e + 1) % 4]
					# One name for the edge from both of its cells.
					var key := Vector3i(mini(ca.x, cb.x), mini(ca.y, cb.y), 0 if ca.y == cb.y else 1)
					var t := a / (a - b)
					cross.append([key, _at(lerpf(ca.x, cb.x, t), lerpf(ca.y, cb.y, t)), a < 0.0])
			for i in range(0, cross.size() - 1, 2):
				for pair in [[cross[i], cross[i + 1]], [cross[i + 1], cross[i]]]:
					if not links.has(pair[0][0]):
						links[pair[0][0]] = [pair[0][1], []]
					links[pair[0][0]][1].append(pair[1][0])
	var seen := {}
	for from_ends in [true, false]:
		for key in links:
			if seen.has(key) or (from_ends and links[key][1].size() != 1):
				continue
			var line := PackedVector2Array()
			var here: Variant = key
			while here != null and not seen.has(here):
				seen[here] = true
				line.append(links[here][0])
				var next: Variant = null
				for k in links[here][1]:
					if not seen.has(k):
						next = k
						break
				here = next
			var closed: bool = not from_ends and line.size() > 3 and line[0].distance_to(line[line.size() - 1]) < 2.0
			if closed:
				line.append(line[0])
			if line.size() > 3:
				_kerb(_tidy(line, closed), closed)


## Every step about 1.6 m along the line (shorter where it turns).
func _tidy(line: PackedVector2Array, _closed: bool) -> PackedVector2Array:
	var out := PackedVector2Array([line[0]])
	var last := 0
	for i in range(1, line.size() - 1):
		var a := line[last]
		var far := a.distance_to(line[i])
		var bend := absf((line[i] - a).angle_to(line[i + 1] - line[i])) if i > last else 0.0
		if far > 2.4 or (far > 0.75 and bend > 0.10):
			out.append(line[i])
			last = i
	out.append(line[line.size() - 1])
	return out


func _kerb(line: PackedVector2Array, closed: bool) -> void:
	var run := 0.0
	var base := -1
	var own := fposmod(line[0].x * 0.37 + line[0].y * 0.61, 1.0)
	var total := 0.0
	for i in line.size() - 1:
		total += line[i].distance_to(line[i + 1])
	# Whole stones on a closed line: 0.62 m each.
	var fit := roundf(total / 0.62) / (total / 0.62) if closed else 1.0
	for i in line.size():
		var before := line[i - 1] if i > 0 else (line[line.size() - 2] if closed else line[0] * 2.0 - line[1])
		var after := line[i + 1] if i < line.size() - 1 else (line[1] if closed else line[i] * 2.0 - line[i - 1])
		var a := (line[i] - before).normalized()
		var b := (after - line[i]).normalized()
		var along := (a + b).normalized()
		var side := along.orthogonal()
		# Always out from the paving.
		if _off(line[i] + side * 0.6) < _off(line[i] - side * 0.6):
			side = -side
		var wide := minf(1.0 / maxf(side.abs().dot(a.orthogonal().abs()), 0.75), 1.3)
		if i > 0:
			run += line[i].distance_to(line[i - 1])
		var look := _look(line[i])
		var here := _v.size()
		for j in 3:
			var s: float = [0.10, -0.16, -0.32][j]
			var p := line[i] + side * s * wide
			var up := Vector3(side.x * [0.75, 0.0, -0.75][j], 1.0, side.y * [0.75, 0.0, -0.75][j]).normalized()
			_put(Vector3(p.x, [-0.01, 0.055, 0.0][j], p.y), up, look[0], Vector2(run * fit / 0.62, j * 0.5), 1.0, own, look[1], look[2])
		if base >= 0:
			for j in 2:
				var q := base + j
				var w := here + j
				# Seen from above whichever way the line runs.
				var cross := (_v[w] - _v[q]).cross(_v[q + 1] - _v[q]).y
				if cross > 0.0:
					_ix.append_array(PackedInt32Array([q, q + 1, w, w, q + 1, w + 1]))
				else:
					_ix.append_array(PackedInt32Array([q, w, q + 1, w, w + 1, q + 1]))
		base = here


## Small mosaics set into the streets, one every 14 m or so, each district's own colours.
func _medallions() -> void:
	var spots: Array[Vector2] = []
	var squares := TownPlan.squares()
	for path in TownPlan.paths():
		var run := 7.0
		for i in path.size() - 1:
			var long := path[i].distance_to(path[i + 1])
			while run < long:
				var p := path[i].lerp(path[i + 1], run / long)
				run += 13.0
				var ok := p.length() < 124.0
				for s in squares:
					ok = ok and p.distance_to(Vector2(s.x, s.y)) > s.z + 2.6
				for q in spots:
					ok = ok and p.distance_to(q) > 9.0
				if ok:
					spots.append(p)
			run -= long
	for i in spots.size():
		var look := _look(spots[i])
		var r := 1.25
		var hub := _put(Vector3(spots[i].x, 0.014, spots[i].y), Vector3.UP, look[2], Vector2.ZERO, 2.0, float(i % 5), look[1], look[2])
		for k in 12:
			var out := Vector2.from_angle(TAU * k / 12.0) * 1.04
			_put(Vector3(spots[i].x + out.x * r, 0.014, spots[i].y + out.y * r), Vector3.UP, look[2], out, 2.0, float(i % 5), look[1], look[2])
			_ix.append_array(PackedInt32Array([hub, hub + 1 + k, hub + 1 + (k + 1) % 12]))
	print("medallions: ", spots.size())
