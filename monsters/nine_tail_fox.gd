class_name NineTailFox
extends RefCounted
## จิ้งจอกเก้าหาง, the world boss of ศาลเจ้าจิ้งจอกเก้าหาง, sculpted in code the way the mounts
## are (MountSculpt): a white-cream fox with a big noble face painted like a shrine's fox
## mask (vermilion round the eyes and on the cheeks, a gold flame on the brow), long ears
## dipped in vermilion, a deep chest ruff under a red and gold shrine rope with its bell,
## gold claws, and nine gigantic tails that end in flame.
##
## One mesh (vertex colours; a lighter one at quality 0), one draw, one shader
## (shaders/nine_tail_fox.gdshader). It has no Skeleton3D: NineTailFoxVisual works out the
## bones' transforms and the nine tails' curves each frame and hands them to the shader as
## two small arrays, so what the script knows (where the mouth and the tails' tips are) is
## exactly what is drawn. The tails are sculpted straight, along +Z, and laid on their
## curves by the shader.
##
## Mesh metres are world metres at the template's height (15 m to the ear tips): +Z is the
## front, its left is +X, the paws stand on y = 0. Tail 0 is the one on -X, tail 8 on +X:
## the order FoxMoves lays the strips of the "tails" move in.
##
## Per vertex: CUSTOM0 = (bone, second bone, its share, tail + 1 or 0), CUSTOM1 = (a shift,
## which morph drives it), UV2 = (kind of paint, own light), COLOR.a: 1 = still, 0 = sways.

const SHADER := preload("res://shaders/nine_tail_fox.gdshader")
const HEIGHT := 15.0
const TAILS := 9
## Points on each tail's curve, root to tip.
const TAIL_PTS := 7
const TAIL_LEN := 14.0
const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

enum { HIP, CHEST, NECK, HEAD, JAW, EAR_L, EAR_R, FL, FL_LOW, FL_PAW, FR, FR_LOW, FR_PAW, HL, HL_LOW, HL_PAW, HR, HR_LOW, HR_PAW, BONES }
## Where each bone turns, at rest, and the bone it hangs on (the legs are placed by the
## paws: NineTailFoxVisual._limb).
const PIVOT: Array[Vector3] = [Vector3(0, 5.5, -2.9), Vector3(0, 5.5, 0.0), Vector3(0, 6.9, 2.2), Vector3(0, 8.7, 3.0), Vector3(0, 7.85, 4.9),
	Vector3(1.55, 11.3, 4.2), Vector3(-1.55, 11.3, 4.2),
	Vector3(1.85, 5.4, 2.3), Vector3(1.85, 2.9, 2.2), Vector3(1.85, 1.0, 2.6), Vector3(-1.85, 5.4, 2.3), Vector3(-1.85, 2.9, 2.2), Vector3(-1.85, 1.0, 2.6),
	Vector3(1.95, 5.3, -2.9), Vector3(1.95, 3.0, -2.5), Vector3(1.95, 1.0, -3.15), Vector3(-1.95, 5.3, -2.9), Vector3(-1.95, 3.0, -2.5), Vector3(-1.95, 1.0, -3.15)]
const PARENT: Array[int] = [-1, HIP, CHEST, NECK, HEAD, HEAD, HEAD, CHEST, FL, FL_LOW, CHEST, FR, FR_LOW, HIP, HL, HL_LOW, HIP, HR, HR_LOW]
const TAIL_ROOT := Vector3(0, 6.2, -4.6)
## The middle of the head, and points the effects start from (all at rest).
const HEAD_AT := Vector3(0, 9.55, 4.1)
const MOUTH := Vector3(0, 7.7, 8.3)
const CHEST_AT := Vector3(0, 5.8, 4.6)
## Everything the poses reach.
const BOX := AABB(Vector3(-24, -1.5, -24), Vector3(48, 36, 52))

## What a vertex is painted as (UV2.x).
const FUR := 0.0
const GOLD := 1.0
const EYE := 2.0
const FLAME := 3.0
const MOUTH_IN := 4.0
const PLAIN := 5.0
## What moves a vertex by its CUSTOM1.xyz.
const BLINK := 1.0
const BLAZE := 2.0

const CREAM := Color("fff4e6")
const CREAM_MID := Color("f7e2d2")
const CREAM_LOW := Color("dcbfc9")
const BLUSH := Color("ffb39a")
const RED := Color("e63a26")
const RED_DK := Color("a81c28")
const RED_LT := Color("ff7446")
const WINE := Color("5a1026")
const WINE_DK := Color("2e0818")
const INK := Color("33101c")
const ROSE := Color("e2707a")
const AMBER := Color("ff9a2a")
const GILT := Color("ffc93e")
const GILT_HI := Color("ffeeb0")
const GILT_DK := Color("b8701c")
const HOT := Color("fff6cc")

## The barrel, rump to breast: [z, centre height, half width, up, down].
const BODY := [
	[-5.3, 5.7, 0.04, 0.04, 0.04], [-5.1, 5.7, 1.0, 0.9, 1.0], [-4.4, 5.65, 1.9, 1.75, 1.8], [-3.2, 5.6, 2.4, 2.2, 2.2],
	[-1.6, 5.5, 2.3, 2.1, 1.95], [0.2, 5.5, 2.25, 2.1, 1.95], [1.8, 5.7, 2.35, 2.35, 2.25], [3.0, 6.0, 2.15, 2.35, 2.3],
	[3.8, 6.2, 1.5, 1.7, 1.8], [4.2, 6.3, 0.8, 0.9, 1.0], [4.35, 6.3, 0.04, 0.04, 0.04]]
## The legs: [height, z, half width, half depth].
const LEG_FRONT := [
	[6.7, 2.3, 0.1, 0.1], [6.3, 2.3, 0.95, 1.2], [5.2, 2.3, 1.3, 1.6], [4.0, 2.3, 1.22, 1.4], [2.9, 2.25, 1.05, 1.15],
	[2.0, 2.4, 0.96, 1.05], [1.2, 2.6, 0.98, 1.08], [0.5, 2.75, 0.95, 1.05]]
const LEG_HIND := [
	[7.1, -3.0, 0.1, 0.2], [6.6, -3.0, 1.0, 1.5], [5.2, -2.9, 1.5, 2.1], [4.0, -2.75, 1.45, 1.95], [2.9, -2.7, 1.15, 1.4],
	[2.0, -2.95, 0.98, 1.08], [1.2, -3.15, 0.98, 1.06], [0.5, -3.1, 0.95, 1.05]]
## A tail's half thickness along it.
const BRUSH := [[0.0, 0.42], [1.2, 0.62], [3.4, 1.0], [6.0, 1.42], [8.4, 1.6], [10.2, 1.36], [11.8, 0.92], [13.0, 0.48], [14.0, 0.02]]

const EYE_YAW := 31.0
const EYE_PITCH := 1.0
const EYE_W := 1.02
const EYE_H := 0.98
const MOUTH_Y := -1.62

static var _meshes := {}
static var _base: ShaderMaterial


## The shared mesh (a lighter one at quality 0).
static func mesh() -> ArrayMesh:
	var lite := VfxBudget.quality() == 0
	if not _meshes.has(lite):
		_meshes[lite] = _build(lite)
	return _meshes[lite]


## A fresh material for one fox.
static func material() -> ShaderMaterial:
	if _base == null:
		_base = ShaderMaterial.new()
		_base.shader = SHADER
	return _base.duplicate() as ShaderMaterial


static func body() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "FoxBody"
	mi.mesh = mesh()
	mi.material_override = material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ---------------------------------------------------------------------------
# The tool: MountSculpt with a rig.
# ---------------------------------------------------------------------------
class Sculpt extends MountSculpt:
	var lite := false
	var bones := PackedFloat32Array()
	var shifts := PackedFloat32Array()
	var paint := PackedVector2Array()

	## Everything drawn since the last call belongs to `bone` (blending into `other` by
	## `share`(rest position) -> 0..1) and is painted as `kind`, `light` of it its own.
	func rig(bone: int, other := -1, share := Callable(), kind := FUR, light := 0.0) -> void:
		for i in range(paint.size(), verts.size()):
			var k := 0.0 if other < 0 else clampf(float(share.call(verts[i])), 0.0, 1.0)
			bones.append_array([float(bone), float(maxi(other, 0)), k, 0.0])
			paint.append(Vector2(kind, light))
		for i in range(shifts.size() / 4, verts.size()):
			shifts.append_array([0.0, 0.0, 0.0, 0.0])

	## A skin through a grid of points; `wrap` joins each row's ends. Its outside is away
	## from `hub` (each row's own middle when null).
	func skin(rows: Array, tones: Array, wrap: bool, hub: Variant = null) -> void:
		var n: int = rows[0].size()
		var last := rows.size() - 1
		var base := verts.size()
		for i in last + 1:
			var row: PackedVector3Array = rows[i]
			var before: PackedVector3Array = rows[maxi(i - 1, 0)]
			var after: PackedVector3Array = rows[mini(i + 1, last)]
			var mid := Vector3.ZERO
			if hub != null:
				mid = hub
			else:
				for p in row:
					mid += p / float(n)
			var pole := row[0].distance_squared_to(row[n / 2]) < 0.0004
			verts.append_array(row)
			cols.append_array(tones[i])
			for j in n:
				if pole:
					var far: PackedVector3Array = rows[clampi(i + (1 if i < last / 2 else -1), 0, last)]
					norms.append((row[0] - (far[0] + far[n / 2]) * 0.5).normalized())
					continue
				var a := row[(j + 1) % n if wrap else mini(j + 1, n - 1)] - row[(j + n - 1) % n if wrap else maxi(j - 1, 0)]
				var nn := a.cross(after[j] - before[j]).normalized()
				norms.append(-nn if nn.dot(row[j] - mid) < 0.0 else nn)
		for i in last:
			for j in (n if wrap else n - 1):
				var a := base + i * n + j
				var b := base + i * n + (j + 1) % n
				idx.append_array([a, a + n, b, b, a + n, b + n])

	## A lock of fur lying on a skin whose outward direction there is `n`: a leaf from
	## `root` along `dir`, its tip bending by `fall`; `size` (half width, half thickness).
	## Its light is part the skin's own (soft fur, not blades). `loose`: how much it sways.
	func lock(root: Vector3, dir: Vector3, n: Vector3, fall: Vector3, length: float, size: Vector2, from: Color, to: Color, loose := 0.0) -> void:
		var steps := [0.0, 0.3, 0.65, 1.0] if lite else [0.0, 0.2, 0.46, 0.75, 1.0]
		var wide := [0.8, 1.0, 0.62, 0.015] if lite else [0.75, 1.0, 0.86, 0.48, 0.015]
		var path := []
		var radii := []
		var tones := []
		for i in steps.size():
			var h: float = steps[i]
			path.append(root + (dir + fall * h) * length * h)
			radii.append(size * wide[i])
			var tone := from.lerp(to, h)
			tone.a = 1.0 - loose * h * h
			tones.append(tone)
		var base := verts.size()
		strip(path, radii, tones, 4 if lite else 6, n)
		for i in range(base, verts.size()):
			norms[i] = (norms[i] * 0.62 + n * 0.5).normalized()

	## A tube along `path`, its radii (across `ref`, along `ref`).
	func strip(path: Array, radii: Array, tones: Array, sides := 6, ref := Vector3.UP) -> void:
		var rings := []
		var last := path.size() - 1
		for i in last + 1:
			var t: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
			var u := t.cross(ref)
			if u.length_squared() < 0.0001:
				u = t.cross(Vector3.RIGHT)
			u = u.normalized()
			var r: Vector2 = radii[mini(i, radii.size() - 1)]
			rings.append({"c": path[i], "u": u.cross(t).normalized() * maxf(r.y, 0.004), "w": u * maxf(r.x, 0.004), "col": tones[mini(i, tones.size() - 1)]})
		loft(rings, sides)

	## Paint laid on a skin: `poly` cut into small triangles, every corner put on the skin by
	## `place`(Vector2) -> Vector3; `hub` is inside the skin. Tone from `low` up to `top`.
	func decal(poly: PackedVector2Array, place: Callable, hub: Vector3, top: Color, low: Color, cuts := 3) -> void:
		if lite:
			cuts = maxi(cuts - 1, 1)
		var box := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			box = box.expand(p)
		var tri := Geometry2D.triangulate_polygon(poly)
		for t in range(0, tri.size(), 3):
			var a := poly[tri[t]]
			var b := poly[tri[t + 1]]
			var c := poly[tri[t + 2]]
			var base := verts.size()
			for i in cuts + 1:
				for j in cuts + 1 - i:
					var q := a + (b - a) * (float(i) / cuts) + (c - a) * (float(j) / cuts)
					var p: Vector3 = place.call(q)
					verts.append(p)
					norms.append((p - hub).normalized())
					cols.append(low.lerp(top, (q.y - box.position.y) / maxf(box.size.y, 0.001)))
			var at := base
			for i in cuts:
				var wide := cuts + 1 - i
				for j in wide - 1:
					idx.append_array([at + j, at + wide + j, at + j + 1])
					if j < wide - 2:
						idx.append_array([at + j + 1, at + wide + j, at + wide + j + 1])
				at += wide

	## A brush stroke on a skin along `path` (2D, placed like a decal's), `widths` half wide.
	func stroke(path: Array, widths: Array, place: Callable, hub: Vector3, from: Color, to: Color) -> void:
		var base := verts.size()
		var last := path.size() - 1
		for i in last + 1:
			var h := float(i) / last
			var t: Vector2 = ((path[mini(i + 1, last)] as Vector2) - (path[maxi(i - 1, 0)] as Vector2)).normalized()
			var side := Vector2(-t.y, t.x) * float(widths[mini(i, widths.size() - 1)])
			for j in 3:
				var p: Vector3 = place.call((path[i] as Vector2) + side * float(j - 1))
				verts.append(p)
				norms.append((p - hub).normalized())
				cols.append(from.lerp(to, h))
		for i in last:
			for j in 2:
				var a := base + i * 3 + j
				idx.append_array([a, a + 3, a + 1, a + 1, a + 3, a + 4])

	func bake(box: AABB) -> ArrayMesh:
		_face_out()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_COLOR] = cols
		arrays[Mesh.ARRAY_TEX_UV2] = paint
		arrays[Mesh.ARRAY_INDEX] = idx
		arrays[Mesh.ARRAY_CUSTOM0] = bones
		arrays[Mesh.ARRAY_CUSTOM1] = shifts
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			(Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		out.custom_aabb = box
		return out


static func _build(lite: bool) -> ArrayMesh:
	var s := Sculpt.new()
	s.lite = lite
	_barrel(s)
	_ruff(s)
	for side: float in [1.0, -1.0]:
		_leg(s, LEG_FRONT, side, FL if side > 0.0 else FR, true)
		_leg(s, LEG_HIND, side, HL if side > 0.0 else HR, false)
	_head(s)
	_jaw(s)
	for side: float in [1.0, -1.0]:
		_ear(s, side)
		_eye(s, side)
	_tails(s)
	return s.bake(BOX)


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------

static func _spine(p: Vector3) -> float:
	return smoothstep(-1.8, 1.6, p.z)


static func _barrel(s: Sculpt) -> void:
	var rings := 14 if s.lite else 22
	var sides := 14 if s.lite else 22
	var rows := []
	var tones := []
	for i in rings:
		var h := float(i) / float(rings - 1)
		var r := MountSculpt.sample(BODY, lerpf(-5.3, 4.35, h - 0.09 * sin(h * TAU)))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * j / float(sides)
			var sn := sin(a)
			row.append(Vector3(float(r[2]) * cos(a), float(r[1]) + (float(r[3]) if sn > 0.0 else float(r[4])) * sn, float(r[0])))
			tone.append(CREAM_MID.lerp(CREAM, smoothstep(-0.2, 0.7, sn)).lerp(CREAM_LOW, smoothstep(-0.1, -0.9, sn)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(HIP, CHEST, _spine)
	# Fur along the back, lying toward the tails, and over the rump.
	var n := 5 if s.lite else 7
	for k in n:
		var z := lerpf(1.2, -4.2, float(k) / float(n - 1))
		for m in ([0.0] if s.lite else [-0.5, 0.5] if k % 2 == 0 else [-1.0, 0.0, 1.0]):
			var a := PI * 0.5 + float(m) * 0.42
			var r := MountSculpt.sample(BODY, z)
			var out := Vector3(cos(a), sin(a), 0)
			s.lock(Vector3(float(r[2]) * cos(a) * 0.95, float(r[1]) + float(r[3]) * sin(a) * 0.93, z), (Vector3(0, 0.12, -1) + out * 0.2).normalized(), out, -out * 0.25, 1.7, Vector2(0.52, 0.24), CREAM_MID, CREAM)
	s.rig(HIP, CHEST, _spine)


## The neck and the ruff: rows of fur flowing down from under the cheeks, short at the
## withers, long on the breast, where it hangs almost to the paws' tops.
static func _ruff(s: Sculpt) -> void:
	var from := Vector3(0, 6.3, 2.0)
	var to := Vector3(0, 9.0, 3.6)
	var axis := (to - from).normalized()
	var front := X.cross(axis).normalized()
	if front.z < 0.0:
		front = -front
	var rings := []
	for step: Array in [[0.0, 2.25], [0.35, 2.2], [0.7, 2.0], [1.0, 1.7]]:
		var r := float(step[1])
		rings.append({"c": from.lerp(to, float(step[0])), "u": X * r, "w": -front * r, "top": CREAM_MID, "mid": CREAM_MID, "low": CREAM_LOW})
	s.loft(rings, 12 if s.lite else 18)
	s.rig(CHEST, NECK, func(p: Vector3) -> float: return smoothstep(6.4, 7.9, p.y))
	var counts := [9, 10, 9] if s.lite else [13, 14, 13, 12]
	for row in counts.size():
		var h := float(row) / float(counts.size() - 1)
		var c := from.lerp(to, lerpf(0.12, 0.78, h))
		var r := lerpf(2.25, 1.95, h)
		var count: int = counts[row]
		for k in count:
			var stray := sin(float(k) * 2.4 + float(row) * 1.9)
			var a := TAU * (float(k) + 0.5 * float(row % 2) + 0.12 * stray) / float(count)
			var out := X * sin(a) + front * cos(a)
			var f := cos(a)
			var length := lerpf(1.7, 3.5, smoothstep(-0.5, 0.75, f)) * (1.0 + 0.13 * stray)
			var tone := CREAM_LOW.lerp(CREAM_MID, 0.25 + 0.4 * h + 0.25 * f)
			s.lock(c + out * r * 0.9 + axis * 0.25, (out * lerpf(0.42, 0.5, h) - axis * 0.9).normalized(), out, -axis * 0.12 - out * 0.36, length, Vector2(0.72 if not s.lite else 0.95, 0.34), tone, CREAM, 0.35)
		if row < 2:
			s.rig(CHEST, NECK, func(p: Vector3) -> float: return smoothstep(5.6, 8.6, p.y))
		else:
			s.rig(NECK, CHEST, func(p: Vector3) -> float: return smoothstep(7.4, 5.4, p.y) * 0.7)
	# The breast's own tuft, hanging lowest in the middle.
	for k in 3:
		var x := (float(k) - 1.0) * 0.75
		s.lock(Vector3(x, 6.3, 4.0), Vector3(x * 0.1, -0.95, 0.28).normalized(), Vector3(x * 0.2, 0.1, 1).normalized(), Vector3(0, 0, -0.28), 3.0 - absf(x) * 0.7, Vector2(0.72, 0.4), CREAM_MID, CREAM, 0.4)
	s.rig(CHEST)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------

static func _leg_pt(keys: Array, x: float, y: float, a: float, grow := 0.0) -> Vector3:
	var k := MountSculpt.sample(keys, y)
	return Vector3(x + (float(k[2]) + grow) * cos(a), y, float(k[1]) + (float(k[3]) + grow) * sin(a))


## Gives what was drawn to the leg's three bones by height.
static func _rig_leg(s: Sculpt, bone: int, kind := FUR, light := 0.0) -> void:
	var knee := PIVOT[bone + 1].y
	var from := s.paint.size()
	s.rig(bone, bone + 1, func(p: Vector3) -> float: return smoothstep(knee + 0.75, knee - 0.75, p.y), kind, light)
	# Under the shin's middle the second pair takes over: the shin and the paw.
	for i in range(from, s.verts.size()):
		if s.verts[i].y < (knee + 1.0) * 0.5:
			s.bones[i * 4] = float(bone + 1)
			s.bones[i * 4 + 1] = float(bone + 2)
			s.bones[i * 4 + 2] = smoothstep(1.7, 0.7, s.verts[i].y)


static func _leg(s: Sculpt, keys: Array, side: float, bone: int, front: bool) -> void:
	var x := PIVOT[bone].x
	var sides := 10 if s.lite else 16
	var count := 10 if s.lite else 15
	var top := float(keys[0][0])
	var rows := []
	var tones := []
	for i in count:
		var y := lerpf(top, 0.5, pow(float(i) / float(count - 1), 1.1))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * j / float(sides)
			row.append(_leg_pt(keys, x, y, a))
			var inner := maxf(-cos(a) * side, 0.0)
			tone.append(CREAM.lerp(CREAM_LOW, 0.75 * inner + 0.25 * smoothstep(3.6, 1.6, y)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	_rig_leg(s, bone)
	# The flame band over the paw: gold under vermilion, both torn like fire at the top.
	for layer in 2:
		rows = []
		tones = []
		var teeth := 16 if s.lite else 24
		for i in 4:
			var row := PackedVector3Array()
			var tone := PackedColorArray()
			for j in teeth:
				var a := TAU * j / float(teeth)
				var jag := (0.62 if j % 4 == 0 else (0.0 if j % 4 == 2 else 0.24)) * (1.15 if j % 8 == 0 else 0.8)
				var y := lerpf(1.95 + jag + (0.2 if layer == 0 else 0.0), 1.0, float(i) / 3.0)
				row.append(_leg_pt(keys, x, y, a, (0.03 if layer == 0 else 0.06) if i == 0 else (0.05 if layer == 0 else 0.1)))
				tone.append(GILT if layer == 0 else RED_LT.lerp(RED, float(i) / 1.5).lerp(RED_DK, clampf(float(i) - 1.5, 0.0, 1.0) * 0.6))
			rows.append(row)
			tones.append(tone)
		s.skin(rows, tones, true)
		_rig_leg(s, bone, GOLD if layer == 0 else FUR)
	_paw(s, Vector3(x, 0.82, PIVOT[bone + 2].z + 0.55), bone + 2)
	# Long fur: behind the elbow, or down the back of the thigh.
	for k in (2 if s.lite else 4):
		var y := (4.9 if front else 5.2) - 0.75 * float(k)
		var kk := MountSculpt.sample(keys, y)
		var dx := (float(k % 2) - 0.5) * 0.9
		s.lock(Vector3(x + dx, y, float(kk[1]) - float(kk[3]) * 0.82), Vector3(side * 0.1, -0.72, -0.7).normalized(), Vector3(dx * 0.4, 0.3, -1).normalized(), Vector3(0, -0.2, 0.32), 1.9 if front else 2.3, Vector2(0.62, 0.34), CREAM_MID, CREAM, 0.15)
	_rig_leg(s, bone)
	_swirl(s, keys, x, side, 5.35 if front else 5.2, 0.95 if front else 1.3, front)
	_rig_leg(s, bone, FUR, 0.15)


## The flame sign on the shoulder and the haunch: a comma of fire curling in on itself.
static func _swirl(s: Sculpt, keys: Array, x: float, side: float, y0: float, size: float, front: bool) -> void:
	var place := func(q: Vector2, lift: float) -> Vector3:
		var k := MountSculpt.sample(keys, q.y)
		var across := clampf(q.x / (float(k[3]) + lift), -0.94, 0.94)
		return Vector3(x + side * (float(k[2]) + lift) * sqrt(1.0 - across * across), q.y, float(k[1]) + q.x)
	var hub := Vector3(x - side * 0.6, y0, float(keys[2][1]))
	var steps := 9 if s.lite else 16
	for layer in 2:
		var path := []
		var widths := []
		for i in steps + 1:
			var u := float(i) / steps
			var a := lerpf(-0.6, 5.2, u)
			var r := size * lerpf(0.2, 1.0, pow(u, 0.8))
			path.append(Vector2(sin(a) * r * 1.05, y0 + cos(a) * r))
			widths.append(size * (0.05 + 0.27 * sin(PI * pow(1.0 - u, 0.75) * 0.93)) * (1.0 if layer == 1 else 1.0) + (0.075 if layer == 0 else 0.0))
		s.stroke(path, widths, func(q: Vector2) -> Vector3: return place.call(q, 0.05 if layer == 0 else 0.09), hub, GILT if layer == 0 else RED, GILT if layer == 0 else RED_LT)


## A great soft paw: four toes, gold claws.
static func _paw(s: Sculpt, c: Vector3, bone: int) -> void:
	var rings := 7 if s.lite else 10
	var sides := 14 if s.lite else 22
	var rows := []
	var tones := []
	for i in rings:
		var phi := PI * float(i) / float(rings - 1)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * j / float(sides)
			var d := Vector3(cos(a) * sin(phi), cos(phi), sin(a) * sin(phi))
			var toe := maxf(d.z, 0.0) * (0.5 - 0.5 * cos(atan2(d.x, maxf(d.z, 0.001)) * 6.0)) * sin(phi)
			var p := Vector3(d.x * (1.24 + 0.1 * toe), d.y * 0.92, d.z * (1.5 + 0.3 * toe))
			p.y = maxf(p.y, -0.8)
			row.append(c + p)
			tone.append(CREAM.lerp(CREAM_LOW, smoothstep(0.35, -0.8, d.y)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true, c)
	s.rig(bone)
	for k in 4:
		var a := (float(k) - 1.5) * 0.52
		var dir := Vector3(sin(a), 0, cos(a))
		var root := c + Vector3(dir.x * 1.18, -0.28, dir.z * 1.5)
		s.strip([root, root + dir * 0.36 + UP * 0.05, root + dir * 0.72 - UP * 0.26], [Vector2(0.2, 0.2), Vector2(0.15, 0.17), Vector2(0.01, 0.01)], [GILT, GILT_HI, GILT_HI], 5 if s.lite else 6)
	s.rig(bone, -1, Callable(), GOLD)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

static func _dir(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))


## The head's skin in direction `d` from its middle: a wide skull, full cheeks, a short
## pointed muzzle whose underside is cut flat (the palate, over the jaw).
static func _head_pt(d: Vector3) -> Vector3:
	var p := d / sqrt(d.x * d.x / 9.6 + d.y * d.y / 6.9 + d.z * d.z / 7.0)
	var side := 1.0 if d.x >= 0.0 else -1.0
	var muzzle := exp(-(d - Vector3(0, -0.33, 0.944)).length_squared() / 0.115)
	var cheek := smoothstep(0.0, 0.25, absf(d.x)) * exp(-(d - Vector3(side * 0.76, -0.45, 0.47)).length_squared() / 0.2)
	p += Vector3(d.x * 0.2, -0.05, 1.75) * muzzle + Vector3(side * 0.42, -0.2, 0.1) * cheek
	p.y = lerpf(p.y, maxf(p.y, MOUTH_Y), smoothstep(0.1, 0.35, muzzle))
	return p


static func _face(yaw: float, pitch: float, lift := 0.0) -> Vector3:
	var d := _dir(yaw, pitch)
	return HEAD_AT + _head_pt(d) + d * lift


static func _head(s: Sculpt) -> void:
	var rings := 16 if s.lite else 26
	var sides := 20 if s.lite else 32
	var rows := []
	var tones := []
	for i in rings:
		var th := PI * (1.0 - float(i) / float(rings - 1))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * (float(j) + 0.5) / float(sides)
			var d := Vector3(sin(th) * cos(a), sin(th) * sin(a), cos(th))
			row.append(HEAD_AT + _head_pt(d))
			var blush := exp(-(d - _dir(52.0 * signf(d.x), -20.0)).length_squared() / 0.05)
			tone.append(CREAM_MID.lerp(CREAM, smoothstep(-0.6, 0.0, d.y)).lerp(CREAM_LOW, smoothstep(-0.45, -0.95, d.y)).lerp(BLUSH, blush * 0.75))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true, HEAD_AT)
	s.rig(HEAD)
	# The palate, under the muzzle.
	var on := func(q: Vector2) -> Vector3: return _face(q.x, q.y, 0.035)
	# The nose.
	var nose := _face(0, -14.0)
	s.blob(nose + Vector3(0, -0.02, 0.04), X * 0.42, Vector3(0, 0.27, 0.08), Vector3(0, -0.06, 0.26), INK.lightened(0.12), INK, 8 if s.lite else 12, 5 if s.lite else 7)
	s.rig(HEAD, -1, Callable(), PLAIN)
	s.dome(nose + Vector3(0.12, 0.17, 0.22), Vector3(0.2, 0.7, 1), UP, 0.12, 0.06, 0.02, Color.WHITE, Color.WHITE, 8, 1)
	s.rig(HEAD, -1, Callable(), PLAIN, 1.0)
	# The lip: down from the nose and back into the cheeks, a faint proud smile.
	for side: float in [-1.0, 1.0]:
		var lip := []
		for i in 9:
			var h := float(i) / 8.0
			lip.append(Vector2(side * 44.0 * h, -27.5 + 2.5 * sin(h * PI) + 9.0 * h * h * h))
		s.stroke(lip, [1.0, 1.0, 1.0, 1.0, 0.95, 0.9, 0.8, 0.6, 0.2], on, HEAD_AT, INK, WINE)
		# Fangs over it.
		var root := _face(side * 13.0, -26.0, -0.05)
		s.strip([root, root + Vector3(side * 0.03, -0.3, 0.02), root + Vector3(side * 0.02, -0.68, -0.06)], [Vector2(0.19, 0.15), Vector2(0.14, 0.12), Vector2(0.01, 0.01)], [Color.WHITE, CREAM], 6, FWD)
	s.rig(HEAD, -1, Callable(), PLAIN, 0.2)
	# The mask's paint: two flames on each cheek, a dot over each eye.
	for side: float in [-1.0, 1.0]:
		for mark: Array in [[Vector2(72, -6), Vector2(58, -13), Vector2(43, -14), 3.0], [Vector2(70, -22), Vector2(58, -26), Vector2(45, -24), 2.6]]:
			var path := []
			var widths := []
			for i in 8:
				var h := float(i) / 7.0
				var q := (mark[0] as Vector2).lerp(mark[1], h).lerp((mark[1] as Vector2).lerp(mark[2], h), h)
				path.append(Vector2(q.x * side, q.y))
				widths.append(float(mark[3]) * (1.0 - h) * (0.35 + 0.65 * smoothstep(0.0, 0.25, h)) + 0.05)
			s.stroke(path, widths, on, HEAD_AT, RED, RED_LT)
		s.decal(_oval(Vector2(side * 21.0, 33.5), Vector2(4.6, 3.0), side * 0.3), on, HEAD_AT, RED, RED_DK, 2)
	s.rig(HEAD, -1, Callable(), FUR, 0.2)
	_brow_mark(s)
	_fluff(s)


static func _oval(c: Vector2, r: Vector2, turn := 0.0, n := 12) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		out.append(c + (Vector2(cos(TAU * i / n), sin(TAU * i / n)) * r).rotated(turn))
	return out


## The gold flame on the forehead: a tall tongue between two curling ones, edged in red.
static func _brow_mark(s: Sculpt) -> void:
	var tall := PackedVector2Array([Vector2(0, 1.25), Vector2(0.2, 0.72), Vector2(0.34, 0.2), Vector2(0.3, -0.22), Vector2(0, -0.62), Vector2(-0.3, -0.22), Vector2(-0.34, 0.2), Vector2(-0.2, 0.72)])
	var curl := PackedVector2Array([Vector2(0.4, -0.42), Vector2(0.78, -0.22), Vector2(0.98, 0.18), Vector2(0.92, 0.72), Vector2(0.72, 0.42), Vector2(0.55, 0.12), Vector2(0.42, -0.08)])
	var other := PackedVector2Array()
	for p in curl:
		other.append(Vector2(-p.x, p.y))
	other.reverse()
	for layer: Array in [[0.12, 0.05, RED_DK, RED, FUR, 0.3], [0.0, 0.1, GILT_HI, GILT, GOLD, 0.7]]:
		var lift := float(layer[1])
		var on := func(q: Vector2) -> Vector3: return _face(rad_to_deg(q.x / 2.6), 30.0 + rad_to_deg(q.y / 2.7), lift)
		for shape: PackedVector2Array in [tall, curl, other]:
			var polys: Array = [shape] if float(layer[0]) == 0.0 else Geometry2D.offset_polygon(shape, float(layer[0]), Geometry2D.JOIN_ROUND)
			for poly: PackedVector2Array in polys:
				if poly.size() > 16:
					var thin := PackedVector2Array()
					for i in range(0, poly.size(), 2):
						thin.append(poly[i])
					poly = thin
				s.decal(poly, on, HEAD_AT, layer[2], layer[3], 2)
		s.rig(HEAD, -1, Callable(), float(layer[4]), float(layer[5]))


## Cheeks and crest: big locks sweeping out and back, and a flame of hair between the ears.
static func _fluff(s: Sculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var locks := [[92.0, 14.0, 1.7, 0.6, 0.34], [94.0, -4.0, 2.5, 0.8, 0.1], [90.0, -22.0, 2.7, 0.85, -0.2], [80.0, -38.0, 2.3, 0.78, -0.55], [62.0, -52.0, 1.8, 0.7, -0.95]]
		if s.lite:
			locks = [locks[1], locks[2], locks[3]]
		for k: Array in locks:
			var d := _dir(side * float(k[0]), float(k[1]))
			s.lock(HEAD_AT + _head_pt(d) * 0.84, Vector3(side * 0.92, float(k[4]), -0.3).normalized(), Vector3(side * 0.25, 0.25, 0.94).normalized(), Vector3(0, 0.22, -0.2), float(k[2]), Vector2(float(k[3]), 0.42), CREAM_MID, CREAM, 0.25)
		if not s.lite:
			for k: Array in [[108.0, 6.0, 2.2, 0.75, 0.25], [108.0, -14.0, 2.5, 0.8, -0.05], [104.0, -34.0, 2.2, 0.75, -0.4]]:
				var d := _dir(side * float(k[0]), float(k[1]))
				s.lock(HEAD_AT + _head_pt(d) * 0.86, Vector3(side * 0.8, float(k[4]), -0.62).normalized(), Vector3(side * 0.5, 0.4, 0.7).normalized(), Vector3(0, 0.18, -0.2), float(k[2]), Vector2(float(k[3]), 0.42), CREAM_LOW, CREAM_MID, 0.25)
	for k: Array in [[0.0, 2.1, 0.0, 0.5], [-17.0, 1.7, -0.36, 0.45], [17.0, 1.7, 0.36, 0.45], [-9.0, 1.5, -0.2, 0.4], [9.0, 1.5, 0.2, 0.4]]:
		var d := _dir(float(k[0]), 66.0 if absf(float(k[0])) != 9.0 else 84.0)
		s.lock(HEAD_AT + _head_pt(d) * 0.92, Vector3(float(k[2]), 0.86, 0.1).normalized(), Vector3(0, 0.35, 0.94), Vector3(0, 0.0, -0.75), float(k[1]), Vector2(float(k[3]), 0.3), CREAM, RED, 0.3)
	s.rig(HEAD)


## The jaw: cream under, dark within, the tongue on it.
static func _jaw(s: Sculpt) -> void:
	var rings := []
	for k: Array in [[0.7, 0.9, 0.05], [1.0, 1.35, 0.5], [1.9, 1.24, 0.62], [2.8, 0.92, 0.55], [3.45, 0.62, 0.42], [3.8, 0.34, 0.26], [3.92, 0.02, 0.03]]:
		rings.append({"c": HEAD_AT + Vector3(0, MOUTH_Y - 0.03, float(k[0])), "u": X * float(k[1]), "w": UP * 0.02, "w2": UP * float(k[2]), "top": WINE, "mid": CREAM, "low": CREAM_LOW})
	s.loft(rings, 10 if s.lite else 16)
	s.rig(JAW)
	var at := HEAD_AT + Vector3(0, MOUTH_Y, 0)
	var flat := func(q: Vector2) -> Vector3: return at + Vector3(q.x, 0.03, q.y)
	s.decal(PackedVector2Array([Vector2(-1.15, 1.0), Vector2(-1.05, 1.9), Vector2(-0.75, 2.8), Vector2(-0.45, 3.45), Vector2(0, 3.7), Vector2(0.45, 3.45), Vector2(0.75, 2.8), Vector2(1.05, 1.9), Vector2(1.15, 1.0)]), flat, at - UP * 9.0, WINE, WINE_DK, 1)
	s.rig(JAW, -1, Callable(), MOUTH_IN, 0.3)
	s.blob(at + Vector3(0, 0.0, 2.3), X * 0.6, UP * 0.16, FWD * 1.1, ROSE, ROSE.darkened(0.25), 10, 4)
	s.rig(JAW, -1, Callable(), PLAIN, 0.25)
	for side: float in [-1.0, 1.0]:
		var root := at + Vector3(side * 0.42, -0.02, 3.3)
		s.strip([root, root + Vector3(0, 0.22, 0.02), root + Vector3(side * 0.02, 0.42, -0.02)], [Vector2(0.11, 0.1), Vector2(0.08, 0.08), Vector2(0.01, 0.01)], [CREAM, Color.WHITE], 5, FWD)
	s.rig(JAW, -1, Callable(), PLAIN, 0.2)
	# The palate and the throat, part of the head.
	var roof := func(q: Vector2) -> Vector3: return at + Vector3(q.x, 0.0, q.y)
	s.decal(PackedVector2Array([Vector2(-1.3, 0.9), Vector2(-1.1, 1.9), Vector2(-0.85, 2.8), Vector2(-0.55, 3.5), Vector2(0, 3.8), Vector2(0.55, 3.5), Vector2(0.85, 2.8), Vector2(1.1, 1.9), Vector2(1.3, 0.9)]), roof, at + UP * 9.0, WINE, WINE_DK, 1)
	s.blob(at + Vector3(0, -0.35, 0.95), X * 1.15, UP * 0.7, FWD * 0.35, WINE_DK, WINE_DK, 10, 5)
	s.rig(HEAD, JAW, func(p: Vector3) -> float: return smoothstep(at.y - 0.05, at.y - 0.9, p.y) * 0.7, MOUTH_IN, 0.3)


# ---------------------------------------------------------------------------
# Eyes: painted on the head's skin, so they keep their shape from every side.
# ---------------------------------------------------------------------------

## The head's skin `q` metres from the middle of an eye (x outward).
static func _on_eye(side: float, q: Vector2, lift: float) -> Vector3:
	return _face(side * (EYE_YAW + rad_to_deg(q.x / 2.95)), EYE_PITCH + rad_to_deg(q.y / 2.7), lift)


## The eye's outline at angle `a`: round below, the upper lid cut low toward the nose and
## swept up to the outer corner (noble, a little stern).
static func _lid(a: float, k: float) -> Vector2:
	var c := cos(a)
	var sn := sin(a)
	var q := Vector2(c * EYE_W, sn * EYE_H)
	if sn > 0.0:
		q.y *= lerpf(0.6, 0.96, smoothstep(-0.9, 0.7, c))
	else:
		q.y *= 0.94
	q.x += 0.13 * pow(maxf(c, 0.0), 6.0)
	q.y += q.x * 0.17
	return q * k


## One layer of an eye, filled from its middle; it shuts to a line (BLINK).
static func _eye_layer(s: Sculpt, side: float, shape: Callable, mid: Vector2, lift: float, top: Color, low: Color, thin: float) -> void:
	var n := 16 if s.lite else 26
	var base := s.verts.size()
	var from := s.shifts.size()
	for ring in 3:
		for j in n:
			var edge: Vector2 = shape.call(TAU * j / float(n))
			var q := mid + (edge - mid) * (float(ring) / 2.0)
			var p := _on_eye(side, q, lift)
			s.verts.append(p)
			s.norms.append((p - HEAD_AT).normalized())
			s.cols.append(low.lerp(top, smoothstep(-0.75, 0.75, q.y / EYE_H)))
			# Shut: a proud downward curve.
			var line := -0.2 + q.x * 0.17 + 0.2 * pow(q.x / EYE_W, 2.0)
			var shut := _on_eye(side, Vector2(q.x, line + (q.y - line) * thin), lift)
			s.shifts.append_array([shut.x - p.x, shut.y - p.y, shut.z - p.z, BLINK])
	for ring in 2:
		for j in n:
			var a := base + ring * n + j
			var b := base + ring * n + (j + 1) % n
			if ring > 0:
				s.idx.append_array([a, a + n, b])
			s.idx.append_array([b, a + n, b + n])
	assert(s.shifts.size() - from == (s.verts.size() - base) * 4)


static func _eye(s: Sculpt, side: float) -> void:
	# Vermilion round the eye, sweeping out to the temple in a flame, a gold line under it.
	for layer: Array in [[0.13, 0.03, GILT, GILT_DK, GOLD, 0.3], [0.0, 0.05, RED, RED_DK, FUR, 0.25]]:
		var shadow := PackedVector2Array([Vector2(-1.42, -0.55), Vector2(-1.2, 0.18), Vector2(-0.62, 0.72), Vector2(0.15, 1.05), Vector2(0.95, 1.25), Vector2(1.75, 1.75), Vector2(2.45, 2.55), Vector2(2.2, 1.55), Vector2(1.72, 0.72), Vector2(1.3, 0.05), Vector2(0.9, -0.6), Vector2(0.3, -0.98), Vector2(-0.5, -1.02)])
		if float(layer[0]) > 0.0:
			shadow = Geometry2D.offset_polygon(shadow, float(layer[0]), Geometry2D.JOIN_MITER)[0]
		var lift := float(layer[1])
		s.decal(shadow, func(q: Vector2) -> Vector3: return _on_eye(side, q, lift), HEAD_AT, layer[2], layer[3], 3)
		s.rig(HEAD, -1, Callable(), float(layer[4]), float(layer[5]))
	_eye_layer(s, side, func(a: float) -> Vector2: return _lid(a, 1.12), Vector2.ZERO, 0.09, INK, INK, 0.13)
	s.rig(HEAD, -1, Callable(), PLAIN)
	_eye_layer(s, side, func(a: float) -> Vector2: return _lid(a, 0.92) - Vector2(0, 0.035), Vector2.ZERO, 0.12, Color("b3121c"), Color("ffb02e"), 0.02)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(cos(a) * 0.68, -0.34 + sin(a) * 0.42), Vector2(0, -0.34), 0.15, Color("ff7a20"), Color("fff08a"), 0.02)
	s.rig(HEAD, -1, Callable(), EYE, 1.0)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(cos(a) * 0.27, 0.0 + sin(a) * 0.55), Vector2.ZERO, 0.18, WINE_DK, WINE, 0.02)
	s.rig(HEAD, -1, Callable(), PLAIN)
	# The light in it, toward the same side in both eyes.
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(side * 0.33 + cos(a) * 0.25, 0.27 + sin(a) * 0.24), Vector2(side * 0.33, 0.27), 0.21, Color.WHITE, Color.WHITE, 0.02)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(-side * 0.36 + cos(a) * 0.12, -0.42 + sin(a) * 0.12), Vector2(-side * 0.36, -0.42), 0.21, Color.WHITE, Color.WHITE, 0.02)
	s.rig(HEAD, -1, Callable(), PLAIN, 1.0)
	# The fire that streams from the corner when the eyes blaze (nothing at rest).
	for k: Array in [[Vector2(0.95, 0.35), Vector3(0.75, 0.62, -0.35), 3.4, 0.42], [Vector2(0.7, 0.65), Vector3(0.45, 0.85, -0.3), 2.5, 0.34], [Vector2(1.0, 0.0), Vector3(0.95, 0.25, -0.35), 2.2, 0.3]]:
		var root := _on_eye(side, k[0], 0.1)
		var dir := (k[1] as Vector3) * Vector3(side, 1, 1)
		var base := s.verts.size()
		s.lock(root, dir.normalized(), Vector3(side * 0.35, 0.1, 0.93), Vector3(0, 0.35, -0.25), float(k[2]), Vector2(float(k[3]), 0.12), HOT, RED, 1.0)
		for i in range(base, s.verts.size()):
			var shift := root - s.verts[i]
			s.shifts.append_array([shift.x, shift.y, shift.z, BLAZE])
	s.rig(HEAD, -1, Callable(), FLAME, 1.0)


# ---------------------------------------------------------------------------
# Ears
# ---------------------------------------------------------------------------

## A long proud ear: a cupped leaf, rose within, its upper third dipped in vermilion.
static func _ear(s: Sculpt, side: float) -> void:
	var bone := EAR_L if side > 0.0 else EAR_R
	var root := HEAD_AT + _head_pt(_dir(side * 42.0, 52.0)) * 0.84
	var up := Vector3(side * 0.36, 0.92, -0.1).normalized()
	var out := Vector3(side * 0.42, 0.0, 1.0)
	out = (out - up * out.dot(up)).normalized()
	var across := up.cross(out).normalized()
	var tall := 4.5
	var shape := [[0.0, 1.0, 0.75], [0.12, 1.32, 0.72], [0.3, 1.4, 0.58], [0.55, 1.08, 0.42], [0.8, 0.56, 0.27], [0.94, 0.2, 0.13], [1.0, 0.015, 0.015]]
	var sides := 12 if s.lite else 20
	var leaf := func(h: float, a: float, grow: float) -> Vector3:
		var k := MountSculpt.sample(shape, h)
		var wide := float(k[1]) + grow
		var deep := float(k[2])
		var sn := sin(a)
		return root + up * tall * h + out * 0.5 * h * h + across * cos(a) * wide + out * (deep * (0.35 * sn - 0.68 * sn * sn) if sn > 0.0 else (deep + grow) * sn)
	var rows := []
	var tones := []
	var count := 8 if s.lite else 12
	for i in count:
		var h := 0.72 * float(i) / float(count - 1)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			row.append(leaf.call(h, TAU * j / float(sides), 0.0))
			tone.append(CREAM_MID.lerp(CREAM, h * 1.4))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(HEAD, bone, func(p: Vector3) -> float: return smoothstep(0.0, 0.7, (p - root).dot(up)))
	# The dipped tip.
	rows = []
	tones = []
	for i in (6 if s.lite else 8):
		var u := float(i) / float(5 if s.lite else 7)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var h := lerpf(0.55 + (0.07 if j % 4 == 0 else (-0.05 if j % 4 == 2 else 0.0)), 1.0, u)
			row.append(leaf.call(h, TAU * j / float(sides), 0.0 if i == 0 else 0.045))
			tone.append(RED_LT.lerp(RED, minf(u * 2.0, 1.0)).lerp(RED_DK, smoothstep(0.5, 1.0, u)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(bone)
	# Within: wine at the root, rose, the tip's red.
	rows = []
	tones = []
	for i in (6 if s.lite else 9):
		var h := lerpf(0.03, 0.84, float(i) / float(5 if s.lite else 8))
		var k := MountSculpt.sample(shape, h)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in 9:
			var w := (1.0 - float(j) / 4.0) * 0.74
			var sn := sqrt(1.0 - w * w)
			row.append(root + up * tall * h + out * 0.5 * h * h + across * w * float(k[1]) * smoothstep(0.92, 0.6, h) + out * (float(k[2]) * (0.35 * sn - 0.68 * sn * sn) + (0.05 if j % 8 != 0 else 0.0)))
			tone.append(WINE.lerp(ROSE, smoothstep(0.0, 0.35, h)).lerp(RED, smoothstep(0.45, 0.8, h)).lerp(CREAM_LOW, 0.3 * absf(w)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, false, root + up * tall * 0.4 - out * 9.0)
	s.rig(HEAD, bone, func(p: Vector3) -> float: return smoothstep(0.0, 0.7, (p - root).dot(up)))
	for k in (2 if s.lite else 4):
		var x := (float(k) - (0.5 if s.lite else 1.5)) * 0.55
		s.lock(root + up * 0.25 + across * x + out * 0.28, (up + across * x * 0.35 + out * 0.22).normalized(), out, -out * 0.25, 2.2 - absf(x) * 0.6, Vector2(0.4, 0.2), CREAM_MID, CREAM, 0.2)
	s.rig(HEAD, bone, func(p: Vector3) -> float: return smoothstep(0.0, 0.7, (p - root).dot(up)))


# ---------------------------------------------------------------------------
# Tails
# ---------------------------------------------------------------------------

## One tail, straight along +Z from its root: a great soft brush whose locks overlap
## toward the tip, the tip dipped in vermilion and burning.
static func _brush(s: Sculpt) -> void:
	var lite := s.lite
	var sides := 8 if lite else 14
	var swell := func(z: float, a: float) -> float: return 0.93 + 0.12 * absf(sin(a * 3.0 + z * 0.32))
	var rows := []
	var tones := []
	var count := 9 if lite else 15
	for i in count:
		var z := 10.6 * float(i) / float(count - 1)
		var r := float(MountSculpt.sample(BRUSH, z)[1])
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * j / float(sides)
			var k: float = swell.call(z, a)
			row.append(Vector3(cos(a) * r * k, sin(a) * r * k, z))
			tone.append(CREAM_LOW.lerp(CREAM_MID, smoothstep(0.0, 3.0, z)).lerp(CREAM, smoothstep(2.0, 6.0, z) * 0.7).lerp(CREAM_LOW, 0.5 * (1.05 - k) / 0.12))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	var rings := [[2.2, 5, 2.6], [4.6, 6, 3.0], [7.0, 6, 3.0]] if lite else [[1.6, 6, 2.3], [3.3, 7, 2.7], [5.0, 8, 3.0], [6.7, 8, 3.0]]
	for ring in rings.size():
		var z: float = rings[ring][0]
		var n: int = rings[ring][1]
		var r := float(MountSculpt.sample(BRUSH, z)[1])
		for k in n:
			var stray := sin(float(k) * 2.7 + float(ring) * 4.1)
			var a := TAU * (float(k) + 0.5 * float(ring % 2) + 0.14 * stray) / float(n)
			var out := Vector3(cos(a), sin(a), 0)
			var round := Vector3(-sin(a), cos(a), 0)
			s.lock(out * r * 0.84 + FWD * z, (FWD + out * 0.36 + round * 0.22).normalized(), out, -(out * 0.9 + round * 0.6) * 0.26, float(rings[ring][2]) * (1.0 + 0.16 * stray), Vector2(r * (0.62 if not lite else 0.8), r * 0.26), CREAM_MID, CREAM, 0.2)
	s.rig(HIP)
	# The dipped end: a torn edge, red into gold into white heat.
	rows = []
	tones = []
	count = 6 if lite else 9
	var teeth := 8 if lite else 16
	for i in count:
		var u := float(i) / float(count - 1)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in teeth:
			var a := TAU * j / float(teeth)
			var z := lerpf(9.0 + (0.8 if j % 4 == 0 else (-0.7 if j % 4 == 2 else 0.0)), TAIL_LEN, u)
			var r := float(MountSculpt.sample(BRUSH, z)[1]) * float(swell.call(z, a)) * (1.0 if i == 0 else 1.07)
			row.append(Vector3(cos(a) * r, sin(a) * r, z))
			tone.append(_burn(z))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(HIP, -1, Callable(), FLAME, 0.55)
	# Tongues of fire standing off it.
	for ring: Array in ([[9.6, 5, 2.8], [11.4, 4, 2.9]] if lite else [[8.7, 8, 2.7], [10.3, 7, 2.9], [11.8, 5, 2.9]]):
		var z := float(ring[0])
		var n := int(ring[1])
		var r := float(MountSculpt.sample(BRUSH, z)[1])
		for k in n:
			var stray := sin(float(k) * 3.1 + z)
			var a := TAU * (float(k) + 0.2 * stray + z * 0.3) / float(n)
			var out := Vector3(cos(a), sin(a), 0)
			var long := float(ring[2]) * (1.0 + 0.2 * stray)
			s.lock(out * r * 0.8 + FWD * z, (FWD + out * 0.42).normalized(), out, -out * 0.42 + Vector3(-sin(a), cos(a), 0) * 0.16, long, Vector2(r * 0.55, r * 0.28), _burn(z), _burn(z + long * 1.1), 0.8)
	s.rig(HIP, -1, Callable(), FLAME, 0.7)


## The burning end's colour, `z` metres along the tail.
static func _burn(z: float) -> Color:
	return RED_DK.lerp(RED, smoothstep(8.0, 9.6, z)).lerp(RED_LT, smoothstep(9.8, 11.2, z)).lerp(GILT, smoothstep(11.0, 12.8, z)).lerp(HOT, smoothstep(12.6, 14.6, z))


## Nine copies of the brush, each turned a little differently.
static func _tails(s: Sculpt) -> void:
	var one := Sculpt.new()
	one.lite = s.lite
	_brush(one)
	var n := one.verts.size()
	for t in TAILS:
		var turn := Basis(FWD, float(t) * 2.4)
		var base := s.verts.size()
		for i in n:
			s.verts.append(turn * one.verts[i])
			s.norms.append(turn * one.norms[i])
			s.bones.append_array([0.0, 0.0, 0.0, float(t + 1)])
		s.cols.append_array(one.cols)
		s.paint.append_array(one.paint)
		s.shifts.append_array(one.shifts)
		for i in one.idx:
			s.idx.append(base + i)
