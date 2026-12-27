class_name TownLeaves
extends RefCounted
## Builds the meshes of the town's planting (TownGarden): blades, flowers, crowns of leaves,
## stones and trunks in one vertex list (shaders/town_meadow.gdshader says what UV and UV2 mean).

var v := PackedVector3Array()
var n := PackedVector3Array()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var ix := PackedInt32Array()


func _p(at: Vector3, normal: Vector3, grid: Vector2, kind: float, shade: float) -> int:
	v.append(at)
	n.append(normal)
	uv.append(grid)
	uv2.append(Vector2(kind, shade))
	return v.size() - 1


## A pointed blade leaning out along `turn`.
func blade(foot: Vector3, turn: float, h: float, wide: float, lean: float, shade: float) -> void:
	var out := Vector3(cos(turn), 0, sin(turn))
	var side := Vector3(-out.z, 0, out.x) * wide * 0.5
	var a := _p(foot - side, Vector3.UP, Vector2(0, 0), 0.0, shade)
	_p(foot + side, Vector3.UP, Vector2(1, 0), 0.0, shade)
	_p(foot + out * lean + Vector3(0, h, 0), Vector3.UP, Vector2(0.5, 1), 0.0, shade)
	ix.append_array(PackedInt32Array([a, a + 1, a + 2]))


## A flower on its stem, the head looking up and a little to one side.
func bloom(foot: Vector3, h: float, r: float, turn: float, shade: float, number: float) -> void:
	var out := Vector3(cos(turn), 0, sin(turn))
	var top := foot + out * 0.06 + Vector3(0, h, 0)
	var side := Vector3(-out.z, 0, out.x) * 0.014
	var a := _p(foot - side, Vector3.UP, Vector2(0, 0), 0.0, 0.85)
	_p(foot + side, Vector3.UP, Vector2(1, 0), 0.0, 0.85)
	_p(top, Vector3.UP, Vector2(0.5, 0.4), 0.0, 0.85)
	ix.append_array(PackedInt32Array([a, a + 1, a + 2]))
	_head(top, (Vector3.UP + out * 0.75).normalized(), r, 1.0 + number * 0.4, shade)


func blossom(at: Vector3, way: Vector3, r: float, number: float) -> void:
	_head(at, (way + Vector3(0, 0.3, 0)).normalized(), r, 3.0 + number * 0.4, 1.0)


## A flower's head: a square about `at`, cut to petals by the shader.
func _head(at: Vector3, way: Vector3, r: float, kind: float, shade: float) -> void:
	var x := way.cross(Vector3(0.31, 0.2, 0.93)).normalized() * r
	var y := way.cross(x.normalized()) * r
	var base := v.size()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_p(at + x * c.x + y * c.y, Vector3.UP, c, kind, shade)
	ix.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))


## A cloud of leaves, `dense` of them to a metre, dark below and light above.
func crown(centre: Vector3, size: Vector3, sides: int, rows: int, turn: float, dense: float) -> void:
	var count := Vector2(roundf(size.x * PI * 0.5 * dense), roundf(size.y * 0.8 * dense))
	var base := v.size()
	for r in rows + 1:
		var b := PI * float(r) / rows
		for i in sides + 1:
			var a := turn + TAU * float(i % sides) / sides
			var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
			var swell := 1.0 + 0.10 * sin((a - turn) * 3.0 + turn) * sin(b * 3.0 + turn * 1.7)
			_p(centre + d * size * 0.5 * swell, (d / size).normalized(), Vector2(count.x * float(i) / sides, count.y * float(r) / rows), 2.0, clampf(d.y * 0.6 + 0.5, 0.0, 1.0))
	for r in rows:
		for i in sides:
			var q := base + r * (sides + 1) + i
			if r < rows - 1:
				ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2]))
			if r > 0:
				ix.append_array(PackedInt32Array([q, q + sides + 2, q + 1]))


func stone(centre: Vector3, size: Vector3, turn: float) -> void:
	var base := v.size()
	for r in 4:
		var b := PI * (0.12 + 0.55 * r / 3.0)
		for i in 7:
			var a := turn + TAU * float(i % 6) / 6.0
			var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)) * (1.0 + 0.12 * sin(i % 6 * 2.7 + r))
			_p(centre + d * size * 0.5, d.normalized(), Vector2.ZERO, 4.0, 0.82 + 0.36 * maxf(d.y, 0.0))
	for r in 3:
		for i in 6:
			var q := base + r * 7 + i
			ix.append_array(PackedInt32Array([q, q + 7, q + 8, q, q + 8, q + 1]))
	ix.append_array(PackedInt32Array([base, base + 2, base + 4, base, base + 1, base + 2, base + 2, base + 3, base + 4, base + 4, base + 5, base]))


func trunk(points: Array, radii: Array) -> void:
	var base := v.size()
	var sides := 6
	for j in points.size():
		for i in sides + 1:
			var a := TAU * float(i) / sides
			var d := Vector3(cos(a), 0, sin(a))
			_p((points[j] as Vector3) + d * float(radii[j]), d, Vector2.ZERO, 5.0, float(j) / (points.size() - 1))
	for j in points.size() - 1:
		for i in sides:
			var q := base + j * (sides + 1) + i
			ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2, q, q + sides + 2, q + 1]))


func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out
