class_name TownLeaves
extends RefCounted
## Builds the meshes of the town's planting (TownGarden): cards of grass, crowns of leaves,
## stones and trunks (shaders/town_leaves.gdshader says what UV and UV2 mean).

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


## A picture standing on the ground across `turn`, its top leaning over by `lean`; `half` of
## the two there are of every plant (its UV from the upper left corner).
func card(foot: Vector3, turn: float, wide: float, tall: float, lean: Vector2, half: int, mirrored: bool) -> void:
	var side := Vector3(cos(turn), 0, sin(turn)) * wide * 0.5
	var top := foot + Vector3(lean.x, tall, lean.y)
	var l := half * 0.5 + (0.5 if mirrored else 0.0)
	var r := half * 0.5 + (0.0 if mirrored else 0.5)
	var a := _p(foot - side, Vector3.UP, Vector2(l, 1.0), 0.0, 1.0)
	_p(foot + side, Vector3.UP, Vector2(r, 1.0), 0.0, 1.0)
	_p(top + side, Vector3.UP, Vector2(r, 0.0), 0.0, 1.0)
	_p(top - side, Vector3.UP, Vector2(l, 0.0), 0.0, 1.0)
	ix.append_array(PackedInt32Array([a, a + 1, a + 2, a, a + 2, a + 3]))


## A cloud of leaves, `dense` of them to a metre, dark below and light above; only its upper
## part is there (`part` of the way from its top to its bottom).
func crown(centre: Vector3, size: Vector3, sides: int, rows: int, turn: float, dense: float, part: float) -> void:
	# (An even number round: the blossom takes two leaves.)
	var count := Vector2(roundf(size.x * PI * 0.25 * dense) * 2.0, roundf(size.y * 0.8 * dense * part))
	var base := v.size()
	for r in rows + 1:
		var b := PI * part * float(r) / rows
		for i in sides + 1:
			var a := turn + TAU * float(i % sides) / sides
			var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
			var swell := 1.0 + 0.10 * sin((a - turn) * 3.0 + turn) * sin(b * 3.0 + turn * 1.7)
			_p(centre + d * size * 0.5 * swell, (d / size).normalized(), Vector2(count.x * float(i) / sides, count.y * float(r) / rows), 2.0, clampf(d.y * 0.6 + 0.5, 0.0, 1.0))
	for r in rows:
		for i in sides:
			var q := base + r * (sides + 1) + i
			ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2]))
			if r > 0:
				ix.append_array(PackedInt32Array([q, q + sides + 2, q + 1]))


## A stone with its foot in the grass.
func stone(centre: Vector3, size: Vector3, turn: float) -> void:
	var base := v.size()
	for r in 3:
		var b: float = PI * [0.0, 0.26, 0.62][r]
		for i in 6:
			var a := turn + TAU * float(i % 5) / 5.0
			var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)) * (1.0 + 0.14 * sin(i % 5 * 2.7 + r))
			_p(centre + d * size * 0.5, d.normalized(), Vector2.ZERO, 4.0, 0.82 + 0.36 * maxf(d.y, 0.0))
	for r in 2:
		for i in 5:
			var q := base + r * 6 + i
			ix.append_array(PackedInt32Array([q, q + 6, q + 7]))
			if r > 0:
				ix.append_array(PackedInt32Array([q, q + 7, q + 1]))


func trunk(points: Array, radii: Array, sides: int) -> void:
	var base := v.size()
	for j in points.size():
		for i in sides + 1:
			var a := TAU * float(i) / sides
			var d := Vector3(cos(a), 0, sin(a))
			_p((points[j] as Vector3) + d * float(radii[j]), d, Vector2.ZERO, 5.0, float(j) / (points.size() - 1))
	for j in points.size() - 1:
		for i in sides:
			var q := base + j * (sides + 1) + i
			ix.append_array(PackedInt32Array([q, q + sides + 2, q + sides + 1, q, q + 1, q + sides + 2]))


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
