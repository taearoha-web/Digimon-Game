class_name NineTailFox
extends RefCounted
## จิ้งจอกเก้าหาง, the world boss of ศาลเจ้าจิ้งจอกเก้าหาง, sculpted in code the way the mounts
## are (MountSculpt): a white-cream fox with a big noble face painted like a shrine's fox
## mask (vermilion round the eyes and on the cheeks, a gold flame on the brow), long ears
## dipped in vermilion, a deep chest ruff under a red and gold shrine rope with its bell,
## gold claws, and nine gigantic tails that end in flame.
##
## One mesh (vertex colours; a lighter one at quality 0), one draw, one shader
## (shaders/nine_tail_fox.gdshaderinc). It has no Skeleton3D: NineTailFoxVisual works out the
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
## Its fall, burning away into foxfire.
const MELT := preload("res://shaders/nine_tail_fox_melt.gdshader")
## What a mob's height is measured against (the tips of its tall ears are a metre over).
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
const PIVOT: Array[Vector3] = [Vector3(0, 5.5, -2.9), Vector3(0, 5.5, 0.0), Vector3(0, 6.9, 2.2), Vector3(0, 8.75, 3.0), Vector3(0, 7.85, 5.2),
	Vector3(1.72, 11.4, 4.7), Vector3(-1.72, 11.4, 4.7),
	Vector3(1.85, 5.4, 2.3), Vector3(1.85, 2.9, 2.2), Vector3(1.85, 1.0, 2.6), Vector3(-1.85, 5.4, 2.3), Vector3(-1.85, 2.9, 2.2), Vector3(-1.85, 1.0, 2.6),
	Vector3(1.95, 5.3, -2.9), Vector3(1.95, 3.0, -2.5), Vector3(1.95, 1.0, -3.15), Vector3(-1.95, 5.3, -2.9), Vector3(-1.95, 3.0, -2.5), Vector3(-1.95, 1.0, -3.15)]
const PARENT: Array[int] = [-1, HIP, CHEST, NECK, HEAD, HEAD, HEAD, CHEST, FL, FL_LOW, CHEST, FR, FR_LOW, HIP, HL, HL_LOW, HIP, HR, HR_LOW]
const TAIL_ROOT := Vector3(0, 6.2, -4.6)
## The middle of the head, and points the effects start from (all at rest).
const HEAD_AT := Vector3(0, 9.55, 4.1)
## The head is sculpted round HEAD_AT, then grown by this about the nape.
const HEAD_BIG := 1.12
const NAPE := Vector3(0, 8.3, 3.0)
const MOUTH := Vector3(0, 7.9, 9.0)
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
## The ink line: a skin turned inside out, a little larger than what it goes round.
const LINE := 6.0
## What moves a vertex by its CUSTOM1.xyz.
const BLINK := 1.0
const BLAZE := 2.0
## As BLINK, and gone behind the lid once shut.
const BLINK_IN := 3.0

const CREAM := Color("fff4e6")
const CREAM_MID := Color("f7e2d2")
const CREAM_LOW := Color("e4cbd3")
const BLUSH := Color("ffb592")
## The fur in the head's shadow, so that the pale face stands off the pale ruff.
const DUSK := Color("c9a0b4")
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
	[6.7, 2.3, 0.1, 0.1], [6.3, 2.3, 1.0, 1.25], [5.2, 2.3, 1.38, 1.7], [4.0, 2.3, 1.24, 1.42], [2.9, 2.25, 0.98, 1.08],
	[2.0, 2.4, 0.82, 0.9], [1.2, 2.6, 0.84, 0.94], [0.5, 2.75, 0.9, 1.0]]
const LEG_HIND := [
	[7.1, -3.0, 0.1, 0.2], [6.6, -3.0, 1.0, 1.5], [5.2, -2.9, 1.5, 2.1], [4.0, -2.75, 1.45, 1.95], [2.9, -2.7, 1.15, 1.4],
	[2.0, -2.95, 0.86, 0.96], [1.2, -3.15, 0.86, 0.96], [0.5, -3.1, 0.9, 1.0]]
## A tail's half thickness along it.
const BRUSH := [[0.0, 0.42], [1.2, 0.62], [3.4, 1.0], [6.0, 1.42], [8.4, 1.6], [10.2, 1.36], [11.8, 0.92], [13.0, 0.48], [14.0, 0.02]]

const EYE_YAW := 33.5
const EYE_PITCH := 4.0
const EYE_W := 0.95
const EYE_H := 0.68
## How much an eye climbs toward the temple.
const EYE_SLANT := 0.31

static var _meshes := {}
## lite -> a few hundred of the skin's vertices: [places, bones] (NineTailFoxVisual.skin_points).
static var _marks := {}
const MARKS := 420
static var _base: ShaderMaterial


## Whether the lighter mesh is the one to draw (quality 0).
static func light() -> bool:
	return VfxBudget.quality() == 0


## The shared mesh (a lighter one at quality 0).
static func mesh(lite := light()) -> ArrayMesh:
	if not _meshes.has(lite):
		_meshes[lite] = _build(lite)
	return _meshes[lite]


## A fresh material for one fox.
static func material() -> ShaderMaterial:
	if _base == null:
		_base = ShaderMaterial.new()
		_base.shader = SHADER
	return _base.duplicate() as ShaderMaterial


## Vertices scattered over the whole skin: [places at rest, CUSTOM0 of each].
static func marks(lite := light()) -> Array:
	mesh(lite)
	return _marks[lite]


static func body(lite := light()) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "FoxBody"
	mi.mesh = mesh(lite)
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
		var poles := []
		# The whole skin is turned one way (a hollow, like an ear's, faces out as well).
		var vote := 0.0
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
			poles.append(pole)
			verts.append_array(row)
			cols.append_array(tones[i])
			for j in n:
				if pole:
					var far: PackedVector3Array = rows[clampi(i + (1 if i < last / 2 else -1), 0, last)]
					norms.append((row[0] - (far[0] + far[n / 2]) * 0.5).normalized())
					continue
				var a := row[(j + 1) % n if wrap else mini(j + 1, n - 1)] - row[(j + n - 1) % n if wrap else maxi(j - 1, 0)]
				var nn := a.cross(after[j] - before[j]).normalized()
				norms.append(nn)
				vote += nn.dot(row[j] - mid)
		if vote < 0.0:
			for i in last + 1:
				if not poles[i]:
					for j in n:
						norms[base + i * n + j] = -norms[base + i * n + j]
		for i in last:
			for j in (n if wrap else n - 1):
				var a := base + i * n + j
				var b := base + i * n + (j + 1) % n
				idx.append_array([a, a + n, b, b, a + n, b + n])

	## A lock of fur lying on a skin whose outward direction there is `n`: a leaf from
	## `root` along `dir`, its tip bending by `fall`; `size` (half width, half thickness).
	## Its light is part the skin's own (soft fur, not blades). `loose`: how much it sways.
	func lock(root: Vector3, dir: Vector3, n: Vector3, fall: Vector3, length: float, size: Vector2, from: Color, to: Color, loose := 0.0) -> void:
		var steps := [0.0, 0.3, 0.65, 1.0] if lite else [0.0, 0.24, 0.52, 0.8, 1.0]
		var wide := [0.9, 1.0, 0.55, 0.015] if lite else [0.88, 1.0, 0.74, 0.35, 0.012]
		var path := []
		var radii := []
		var tones := []
		for i in steps.size():
			var h: float = steps[i]
			path.append(root + (dir + fall * h) * length * h)
			radii.append(size * wide[i])
			# Shadow only at the root, under the lock above it.
			var tone := from.lerp(to, smoothstep(0.05, 0.75, h))
			tone.a = 1.0 - loose * h * h
			tones.append(tone)
		var base := verts.size()
		strip(path, radii, tones, 4 if lite else 5, n)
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
	_rope(s)
	for side: float in [1.0, -1.0]:
		_leg(s, LEG_FRONT, side, FL if side > 0.0 else FR, true)
		_leg(s, LEG_HIND, side, HL if side > 0.0 else HR, false)
	var skull := s.verts.size()
	_head(s)
	_jaw(s)
	for side: float in [1.0, -1.0]:
		_ear(s, side)
		_eye(s, side)
	for i in range(skull, s.verts.size()):
		s.verts[i] = NAPE + (s.verts[i] - NAPE) * HEAD_BIG
		for k in 3:
			s.shifts[i * 4 + k] *= HEAD_BIG
	_tails(s)
	var places := PackedVector3Array()
	var bones := PackedVector4Array()
	# A step that shares no factor with the skins' own counts.
	var step := maxi(1, s.verts.size() / MARKS) | 1
	for i in range(0, s.verts.size(), step):
		places.append(s.verts[i])
		bones.append(Vector4(s.bones[i * 4], s.bones[i * 4 + 1], s.bones[i * 4 + 2], s.bones[i * 4 + 3]))
	_marks[lite] = [places, bones]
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
			var tone := CREAM_LOW.lerp(CREAM_MID, 0.1 + 0.2 * h + 0.2 * f)
			var dusk := smoothstep(0.25, 0.8, h) * smoothstep(-0.6, 0.3, f)
			s.lock(c + out * r * 0.9 + axis * 0.25, (out * lerpf(0.42, 0.5, h) - axis * 0.9).normalized(), out, -axis * 0.12 - out * 0.36, length, Vector2(0.72 if not s.lite else 0.95, 0.34), tone.lerp(DUSK, dusk), CREAM.lerp(DUSK, dusk * 0.6), 0.35)
		if row < 2:
			s.rig(CHEST, NECK, func(p: Vector3) -> float: return smoothstep(5.6, 8.6, p.y))
		else:
			s.rig(NECK, CHEST, func(p: Vector3) -> float: return smoothstep(7.4, 5.4, p.y) * 0.7)
	# The breast's own tuft, hanging lowest in the middle.
	for k in 3:
		var x := (float(k) - 1.0) * 0.75
		s.lock(Vector3(x, 6.3, 4.0), Vector3(x * 0.1, -0.95, 0.28).normalized(), Vector3(x * 0.2, 0.1, 1).normalized(), Vector3(0, 0, -0.28), 3.0 - absf(x) * 0.7, Vector2(0.72, 0.4), CREAM_LOW, CREAM, 0.4)
	s.rig(CHEST)


## The shrine's rope round its neck: a vermilion and a gold strand twisted, a great gold bell
## at the breast between two red tassels.
static func _rope(s: Sculpt) -> void:
	var c := Vector3(0, 7.15, 2.65)
	var axis := Vector3(0, 0.88, 0.48).normalized()
	var front := X.cross(axis).normalized()
	if front.z < 0.0:
		front = -front
	var steps := 28 if s.lite else 48
	for strand in 2:
		var path := []
		var radii := []
		for i in steps + 1:
			var a := TAU * float(i) / steps
			var out := X * sin(a) + front * cos(a)
			var t := a * 11.0 + PI * strand
			var r := 2.72 + 0.16 * cos(a)
			path.append(c + out * (r + cos(t) * 0.2) + axis * sin(t) * 0.2)
			radii.append(Vector2(0.3, 0.3))
		s.strip(path, radii, [RED if strand == 0 else GILT], 5, axis)
		s.rig(CHEST, NECK, func(_p: Vector3) -> float: return 0.55, FUR if strand == 0 else GOLD)
	var hang := func(_p: Vector3) -> float: return 0.4
	var at := c + front * 3.0
	# The bell: round, a band about it, the slot and its drop below.
	var bell := at + Vector3(0, -1.0, 0.35)
	s.blob(at + Vector3(0, -0.1, 0.2), X * 0.3, UP * 0.34, FWD * 0.3, GILT_HI, GILT, 8, 4)
	s.blob(bell, X * 0.88, UP * 0.84, FWD * 0.84, GILT_HI, GILT.lerp(GILT_DK, 0.35), 10 if s.lite else 16, 6 if s.lite else 10)
	var band := []
	for i in 17:
		var a := TAU * float(i) / 16.0
		band.append(bell + Vector3(cos(a) * 0.9, -0.08, sin(a) * 0.86))
	s.strip(band, [Vector2(0.09, 0.09)], [GILT_HI], 5, UP)
	s.rig(CHEST, NECK, hang, GOLD)
	s.strip([bell + Vector3(0, -0.36, 0.78), bell + Vector3(0, -0.62, 0.58), bell + Vector3(0, -0.8, 0.28)], [Vector2(0.05, 0.05), Vector2(0.09, 0.06), Vector2(0.05, 0.05)], [WINE_DK], 5, X)
	s.blob(bell + Vector3(0, -0.34, 0.78), X * 0.13, UP * 0.13, FWD * 0.08, WINE_DK, WINE_DK, 8, 4)
	s.rig(CHEST, NECK, hang, PLAIN)
	for side: float in [-1.0, 1.0]:
		var a := side * 0.5
		var out := X * sin(a) + front * cos(a)
		var root := c + out * 3.05
		# A tassel: a gold knot, a red skirt of cords.
		s.blob(root + Vector3(0, -0.3, 0.1), X * 0.3, UP * 0.3, FWD * 0.3, GILT_HI, GILT, 8, 4)
		s.rig(CHEST, NECK, hang, GOLD)
		var skirt := []
		for k: Array in [[-0.45, 0.2], [-0.75, 0.34], [-1.5, 0.42], [-2.1, 0.46]]:
			var tone := RED.lerp(RED_DK, clampf(-0.4 - float(k[0]) * 0.4, 0.0, 1.0))
			tone.a = 1.0 + float(k[0]) * 0.22
			skirt.append({"c": root + Vector3(side * 0.05, float(k[0]), 0.12), "u": X * float(k[1]), "w": FWD * float(k[1]) * 0.8, "col": tone})
		s.loft(skirt, 8)
		s.rig(CHEST, NECK, hang)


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
	var rings := 6 if s.lite else 8
	var sides := 12 if s.lite else 16
	var rows := []
	var tones := []
	for i in rings:
		var phi := PI * float(i) / float(rings - 1)
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			var a := TAU * j / float(sides)
			var d := Vector3(cos(a) * sin(phi), cos(phi), sin(a) * sin(phi))
			row.append(c + Vector3(d.x * 1.28, maxf(d.y * 0.96, -0.8), d.z * 1.45))
			tone.append(CREAM.lerp(CREAM_LOW, smoothstep(0.35, -0.8, d.y)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true, c)
	for k in 4:
		var a := (float(k) - 1.5) * 0.52
		s.blob(c + Vector3(sin(a) * 1.12, -0.26, cos(a) * 1.22), X * 0.4, UP * 0.54, FWD * 0.56, CREAM, CREAM_LOW, 7 if s.lite else 9, 4 if s.lite else 5)
	s.rig(bone)
	# Rose pads under the front ones (they show when it rears).
	if bone == FL_PAW or bone == FR_PAW:
		s.dome(c + Vector3(0, -0.8, -0.1), Vector3.DOWN, FWD, 0.62, 0.5, 0.1, ROSE, ROSE, 8 if s.lite else 12, 2)
		for k in 4:
			var a := (float(k) - 1.5) * 0.5
			s.dome(c + Vector3(sin(a) * 1.05, -0.76, cos(a) * 1.05), Vector3(0, -1, 0.1), FWD, 0.24, 0.27, 0.08, ROSE, ROSE, 7, 1)
		s.rig(bone, -1, Callable(), PLAIN, 0.3)
	for k in 4:
		var a := (float(k) - 1.5) * 0.52
		var dir := Vector3(sin(a), 0, cos(a))
		var root := c + Vector3(dir.x * 1.34, -0.3, dir.z * 1.62)
		s.strip([root, root + dir * 0.36 + UP * 0.05, root + dir * 0.72 - UP * 0.26], [Vector2(0.2, 0.2), Vector2(0.15, 0.17), Vector2(0.01, 0.01)], [GILT, GILT_HI, GILT_HI], 5 if s.lite else 6)
	s.rig(bone, -1, Callable(), GOLD)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------

static func _dir(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))


## The skull's skin in direction `d` from its middle: broad at the cheekbones, just under the
## eyes, and falling away fast to a narrow jaw (a fox's V from the front).
static func _head_pt(d: Vector3) -> Vector3:
	var p := d / sqrt(d.x * d.x / 7.8 + d.y * d.y / (5.8 if d.y > 0.0 else 6.4) + d.z * d.z / 6.2)
	p.x *= lerpf(1.0, 0.4, smoothstep(0.1, -2.3, p.y))
	# Under the muzzle there is only the throat, or it would show in the open mouth.
	if p.z > 0.0:
		p.z *= lerpf(1.0, 0.4, smoothstep(-0.9, -1.6, p.y))
	return p


## The muzzle: [metres in front of the head's middle, height of the bridge, half width at the lip].
const SNOUT := [[1.2, 1.05, 0.86], [1.9, 0.8, 0.92], [2.5, 0.4, 0.86], [3.1, -0.02, 0.75], [3.7, -0.36, 0.63], [4.25, -0.58, 0.51], [4.65, -0.72, 0.4], [4.9, -0.92, 0.25], [5.0, -1.18, 0.02]]


## The height of the mouth's line (it climbs toward the cheeks), `z` metres in front of the head's middle.
static func _mouth(z: float) -> float:
	return -1.48 + 0.055 * (z - 4.2) * (z - 4.2)


## The muzzle's skin `z` metres in front of the head's middle: `t` from the bridge (0) to
## the lip (1, or -1 on the right): narrow above, wide below.
static func _snout(z: float, t: float) -> Vector3:
	var k := MountSculpt.sample(SNOUT, z)
	var a := absf(t) * PI * 0.5
	var low := _mouth(z)
	return HEAD_AT + Vector3(signf(t) * float(k[2]) * pow(sin(a), 1.35), low + (float(k[1]) - low) * pow(maxf(cos(a), 0.0), 1.2), z)


static func _face(yaw: float, pitch: float, lift := 0.0) -> Vector3:
	var d := _dir(yaw, pitch)
	return HEAD_AT + _head_pt(d) + d * lift


static func _head(s: Sculpt) -> void:
	var rings := 14 if s.lite else 22
	var sides := 20 if s.lite else 30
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
			var yaw := rad_to_deg(atan2(absf(d.x), d.z))
			var pitch := rad_to_deg(asin(clampf(d.y, -1.0, 1.0)))
			# Warm cheeks beside a white muzzle.
			var cheek := smoothstep(8.0, 34.0, yaw) * smoothstep(120.0, 80.0, yaw) * smoothstep(4.0, -14.0, pitch)
			tone.append(CREAM_MID.lerp(CREAM, smoothstep(-0.6, 0.0, d.y)).lerp(BLUSH, cheek * 0.9).lerp(RED_LT, cheek * smoothstep(-8.0, -40.0, pitch) * 0.5))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true, HEAD_AT)
	# The muzzle, long and slim: a shaded bridge between white sides.
	rows = []
	tones = []
	var along := 9 if s.lite else 13
	var half := 5 if s.lite else 7
	for i in along:
		var u := float(i) / float(along - 1)
		var z := lerpf(1.2, 5.0, 1.0 - pow(1.0 - u, 1.35))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in half * 2 + 1:
			var t := float(j - half) / float(half)
			row.append(_snout(z, t))
			tone.append(CREAM.lerp(BLUSH.lerp(CREAM_LOW, 0.35), smoothstep(0.52, 0.12, absf(t)) * smoothstep(4.7, 3.0, z) * 0.85))
		# Closed underneath, along the lip.
		for k: float in [0.5, -0.5]:
			row.append(Vector3(HEAD_AT.x + float(MountSculpt.sample(SNOUT, z)[2]) * k, HEAD_AT.y + _mouth(z) + 0.02, HEAD_AT.z + z))
			tone.append(CREAM_MID)
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(HEAD)
	# The nose.
	var nose := HEAD_AT + Vector3(0, -0.93, 4.82)
	s.blob(nose, X * 0.32, Vector3(0, 0.22, 0.07), Vector3(0, -0.06, 0.25), INK.lightened(0.12), INK, 8 if s.lite else 12, 5 if s.lite else 7)
	s.rig(HEAD, -1, Callable(), PLAIN)
	s.dome(nose + Vector3(0.1, 0.14, 0.2), Vector3(0.2, 0.7, 1), UP, 0.1, 0.05, 0.02, Color.WHITE, Color.WHITE, 8, 1)
	s.rig(HEAD, -1, Callable(), PLAIN, 1.0)
	# The lip: down from the nose and back along the muzzle, a short line tucked under it.
	for side: float in [-1.0, 1.0]:
		var path := []
		var radii := []
		for k: Array in [[4.99, 0.03], [4.88, 0.045], [4.6, 0.05], [4.2, 0.05], [3.7, 0.05], [3.2, 0.045], [2.8, 0.015]]:
			var z := float(k[0])
			path.append(HEAD_AT + Vector3(side * float(MountSculpt.sample(SNOUT, z)[2]) * 1.01, _mouth(z) + 0.02, z))
			radii.append(Vector2(k[1], k[1]))
		s.strip(path, radii, [INK], 5, UP)
	s.strip([nose + Vector3(0, -0.15, 0.2), HEAD_AT + Vector3(0, _mouth(4.98) + 0.04, 5.0)], [Vector2(0.04, 0.03)], [INK], 5, FWD)
	s.rig(HEAD, -1, Callable(), PLAIN)
	# Two small fangs over it.
	for side: float in [-1.0, 1.0]:
		var z := 4.2
		var root := HEAD_AT + Vector3(side * (float(MountSculpt.sample(SNOUT, z)[2]) - 0.05), _mouth(z), z)
		s.strip([root + Vector3(0, 0.1, 0), root + Vector3(side * 0.02, -0.14, 0.05), root + Vector3(side * 0.01, -0.42, 0.02)], [Vector2(0.14, 0.12), Vector2(0.12, 0.1), Vector2(0.01, 0.01)], [Color.WHITE, CREAM], 6, FWD)
	s.rig(HEAD, -1, Callable(), PLAIN, 0.2)
	_brow_mark(s)
	_fluff(s)


## A tongue of flame standing at (x, y), leaning over as it rises.
static func _tongue(x: float, y: float, tall: float, wide: float, lean: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := 7
	for k in n * 2 - 1:
		var i := k if k < n else 2 * n - 2 - k
		var u := float(i) / float(n - 1)
		var w := wide * pow(sin(PI * lerpf(0.03, 1.0, pow(u, 0.72))), 1.15) * (1.0 if k < n else -1.0)
		out.append(Vector2(x + lean * u * u + w, y + tall * u))
	return out


## The gold flame on the forehead: a tall tongue between two that curl away, edged in red.
static func _brow_mark(s: Sculpt) -> void:
	var shapes: Array[PackedVector2Array] = [_tongue(0, -0.95, 2.5, 0.38, 0.0), _tongue(0.72, -0.5, 1.5, 0.22, 0.42), _tongue(-0.72, -0.5, 1.5, -0.22, -0.42)]
	for layer: Array in [[0.11, 0.05, RED_DK, RED, FUR, 0.35], [0.0, 0.15, GILT_HI, GILT, GOLD, 0.75]]:
		var lift := float(layer[1])
		var on := func(q: Vector2) -> Vector3: return _face(rad_to_deg(q.x / 2.6), 31.0 + rad_to_deg(q.y / 2.7), lift)
		for shape in shapes:
			for poly: PackedVector2Array in ([shape] if float(layer[0]) == 0.0 else Geometry2D.offset_polygon(shape, float(layer[0]), Geometry2D.JOIN_MITER)):
				s.decal(poly, on, HEAD_AT, layer[2], layer[3], 2)
		s.rig(HEAD, -1, Callable(), float(layer[4]), float(layer[5]))


## Cheeks and crest: tufts sweeping out and down from under the eyes, each lower one shorter
## and steeper (the V runs on to the chin), and a flame of hair between the ears.
static func _fluff(s: Sculpt) -> void:
	for side: float in [-1.0, 1.0]:
		# [yaw, pitch, length, half width, out, up]
		var locks := [[84.0, 10.0, 2.0, 0.55, 0.95, 0.16], [84.0, -4.0, 3.0, 0.78, 0.97, -0.14], [80.0, -18.0, 2.5, 0.72, 0.86, -0.46], [70.0, -32.0, 1.7, 0.6, 0.62, -0.78], [54.0, -46.0, 1.1, 0.46, 0.25, -0.96]]
		if s.lite:
			locks = [locks[1], locks[2], locks[3]]
		for k: Array in locks:
			var d := _dir(side * float(k[0]), float(k[1]))
			s.lock(HEAD_AT + _head_pt(d) * 0.8, Vector3(side * float(k[4]), float(k[5]), -0.16).normalized(), Vector3(side * 0.25, 0.25, 0.94).normalized(), Vector3(-side * 0.06, 0.16, -0.16), float(k[2]), Vector2(float(k[3]), 0.36), BLUSH, CREAM, 0.25)
		if not s.lite:
			for k: Array in [[108.0, 2.0, 2.3, 0.7, -0.05], [106.0, -18.0, 2.3, 0.7, -0.4]]:
				var d := _dir(side * float(k[0]), float(k[1]))
				s.lock(HEAD_AT + _head_pt(d) * 0.86, Vector3(side * 0.8, float(k[4]), -0.6).normalized(), Vector3(side * 0.5, 0.4, 0.7).normalized(), Vector3(-side * 0.1, 0.2, -0.2), float(k[2]), Vector2(float(k[3]), 0.42), CREAM_LOW, CREAM_MID, 0.25)
	# Down the back of the head into the ruff.
	for row in 3:
		for side: float in ([0.0] if s.lite else [-1.0, 0.0, 1.0]):
			var d := _dir(180.0 - side * 34.0, [66.0, 40.0, 14.0][row])
			s.lock(HEAD_AT + _head_pt(d) * 0.88, (d * 0.55 + Vector3(0, -0.55 + 0.3 * (2.0 - row) * 0.5, -0.6)).normalized(), d, Vector3(0, -0.22, 0.1), 2.3, Vector2(0.85, 0.4), CREAM_LOW, CREAM, 0.15)
	for k: Array in [[0.0, 2.1, 0.0, 0.5], [-17.0, 1.7, -0.36, 0.45], [17.0, 1.7, 0.36, 0.45], [-9.0, 1.5, -0.2, 0.4], [9.0, 1.5, 0.2, 0.4]]:
		var d := _dir(float(k[0]), 66.0 if absf(float(k[0])) != 9.0 else 84.0)
		s.lock(HEAD_AT + _head_pt(d) * 0.92, Vector3(float(k[2]), 0.86, 0.1).normalized(), Vector3(0, 0.35, 0.94), Vector3(0, 0.0, -0.75), float(k[1]), Vector2(float(k[3]), 0.3), CREAM, RED, 0.3)
	s.rig(HEAD)


## The jaw: a narrow chin, dark within, the tongue on it. Shut, it closes under the muzzle.
static func _jaw(s: Sculpt) -> void:
	var wide := func(z: float) -> float: return float(MountSculpt.sample(SNOUT, z)[2])
	var rings := []
	for k: Array in [[1.0, 0.5, 0.15], [1.6, 0.74, 0.38], [2.3, 0.86, 0.5], [3.0, 0.88, 0.52], [3.6, 0.86, 0.48], [4.1, 0.78, 0.4], [4.45, 0.55, 0.24], [4.58, 0.03, 0.02]]:
		var z := float(k[0])
		rings.append({"c": HEAD_AT + Vector3(0, _mouth(z) - 0.03, z), "u": X * float(wide.call(z)) * float(k[1]), "w": UP * 0.01, "w2": UP * float(k[2]), "top": WINE, "mid": CREAM, "low": CREAM_MID})
	s.loft(rings, 12 if s.lite else 18)
	s.rig(JAW)
	# What shows when it opens: the floor, the palate, the tongue.
	for part in 2:
		var outline := PackedVector2Array()
		for side: float in [1.0, -1.0]:
			for i in 7:
				var z := lerpf(0.95, 4.42, float(i) / 6.0) if side > 0.0 else lerpf(4.42, 0.95, float(i) / 6.0)
				outline.append(Vector2(side * float(wide.call(z)) * (0.72 if part == 0 else 0.92), z))
		var lift := -0.015 if part == 0 else 0.0
		s.decal(outline, func(q: Vector2) -> Vector3: return HEAD_AT + Vector3(q.x, _mouth(q.y) + lift, q.y), HEAD_AT + Vector3(0, -9.0 if part == 0 else 9.0, 2.0), WINE, WINE_DK, 1)
		s.rig(JAW if part == 0 else HEAD, -1, Callable(), MOUTH_IN, 0.3)
	s.blob(HEAD_AT + Vector3(0, _mouth(3.0) + 0.03, 3.0), X * 0.36, UP * 0.13, Vector3(0, -0.1, 1.15), ROSE, ROSE.darkened(0.2), 10, 4)
	s.rig(JAW, -1, Callable(), MOUTH_IN, 1.0)
	# The cheeks inside, from the upper lip to the lower: they stretch as the jaw drops, so
	# nothing but the mouth shows in the mouth.
	var hung := func(p: Vector3) -> float: return 1.0 if p.y > HEAD_AT.y + _mouth(p.z - HEAD_AT.z) - 0.02 else 0.0
	for side: float in [-1.0, 1.0]:
		for face: float in [-1.0, 1.0]:
			var base := s.verts.size()
			for i in 5:
				var z := lerpf(1.15, 2.6, float(i) / 4.0)
				for y: float in [0.0, -0.04]:
					s.verts.append(HEAD_AT + Vector3(side * float(wide.call(z)) * (0.8 + 0.02 * face), _mouth(z) + y, z))
					s.norms.append(Vector3(side * face, 0, 0.0))
					s.cols.append(WINE_DK.lerp(WINE, float(i) / 4.0) if face < 0.0 else RED_DK.lerp(WINE, float(i) / 4.0))
			for i in 4:
				var a := base + i * 2
				s.idx.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
			s.rig(JAW, HEAD, hung, MOUTH_IN if face < 0.0 else PLAIN, 0.3)
	for side: float in [-1.0, 1.0]:
		var root := HEAD_AT + Vector3(side * 0.4, _mouth(3.95) - 0.08, 3.95)
		s.strip([root, root + Vector3(0, 0.2, 0.02), root + Vector3(side * 0.02, 0.36, -0.02)], [Vector2(0.1, 0.09), Vector2(0.07, 0.07), Vector2(0.01, 0.01)], [CREAM, Color.WHITE], 5, FWD)
	s.rig(JAW, -1, Callable(), PLAIN, 0.2)


# ---------------------------------------------------------------------------
# Eyes: painted on the head's skin, so they keep their shape from every side.
# ---------------------------------------------------------------------------

## The head's skin `q` metres from the middle of an eye (x outward).
static func _on_eye(side: float, q: Vector2, lift: float) -> Vector3:
	return _face(side * (EYE_YAW + rad_to_deg(q.x / 2.95)), EYE_PITCH + rad_to_deg(q.y / 2.7), lift)


## The eye's outline at angle `a`: an almond, its inner corner low against the muzzle, the
## upper lid cut straight over the pupil, the outer corner drawn up toward the ear.
static func _lid(a: float, k: float) -> Vector2:
	var c := cos(a)
	var sn := sin(a)
	var q := Vector2(c * EYE_W, sn * EYE_H)
	if sn > 0.0:
		q.y *= lerpf(0.62, 1.0, smoothstep(-0.9, 0.6, c))
	else:
		q.y *= 0.92
	q.x += 0.16 * pow(maxf(c, 0.0), 6.0) - 0.12 * pow(maxf(-c, 0.0), 6.0)
	q.y += q.x * EYE_SLANT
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
			s.cols.append(low.lerp(top, smoothstep(-0.75, 0.75, (q.y - q.x * EYE_SLANT) / EYE_H)))
			# Shut: a proud curve of lash on the painted lid, the rest gone behind it.
			var line := -0.12 + q.x * EYE_SLANT + 0.12 * pow(q.x / EYE_W, 2.0)
			var shut := _on_eye(side, Vector2(q.x, line + (q.y - line) * thin), lift)
			s.shifts.append_array([shut.x - p.x, shut.y - p.y, shut.z - p.z, BLINK if thin > 0.1 else BLINK_IN])
	for ring in 2:
		for j in n:
			var a := base + ring * n + j
			var b := base + ring * n + (j + 1) % n
			if ring > 0:
				s.idx.append_array([a, a + n, b])
			s.idx.append_array([b, a + n, b + n])
	assert(s.shifts.size() - from == (s.verts.size() - base) * 4)


static func _eye(s: Sculpt, side: float) -> void:
	# Vermilion on the lid, sweeping out to the temple in a flame, gold along its edge.
	var line := [Vector2(-1.3, -0.86), Vector2(-1.18, -0.3), Vector2(-0.78, 0.16), Vector2(-0.1, 0.62), Vector2(0.65, 1.04), Vector2(1.4, 1.55), Vector2(2.3, 2.45), Vector2(2.08, 1.5), Vector2(1.65, 0.74), Vector2(1.24, 0.12), Vector2(0.84, -0.3), Vector2(0.3, -0.58), Vector2(-0.3, -0.76), Vector2(-0.85, -0.84)]
	s.decal(PackedVector2Array(line), func(q: Vector2) -> Vector3: return _on_eye(side, q, 0.05), HEAD_AT, RED, RED_LT, 5)
	s.rig(HEAD, -1, Callable(), FUR, 0.3)
	s.stroke(line.slice(0, 10), [0.02, 0.05, 0.06, 0.065, 0.065, 0.06, 0.02, 0.05, 0.06, 0.03], func(q: Vector2) -> Vector3: return _on_eye(side, q, 0.07), HEAD_AT, GILT, GILT)
	s.rig(HEAD, -1, Callable(), GOLD, 0.6)
	_eye_layer(s, side, func(a: float) -> Vector2: return _lid(a, 1.06 + 0.16 * maxf(sin(a), 0.0) + 0.1 * maxf(cos(a), 0.0)), Vector2.ZERO, 0.1, INK, INK, 0.17)
	s.rig(HEAD, -1, Callable(), PLAIN)
	s.stroke([Vector2(0.72, 0.78), Vector2(1.08, 0.78), Vector2(1.42, 0.98), Vector2(1.78, 1.36)], [0.05, 0.13, 0.1, 0.01], func(q: Vector2) -> Vector3: return _on_eye(side, q, 0.105), HEAD_AT, INK, INK)
	s.rig(HEAD, -1, Callable(), PLAIN)
	_eye_layer(s, side, func(a: float) -> Vector2: return _lid(a, 0.95) - Vector2(0, 0.02), Vector2.ZERO, 0.13, Color("cf1f22"), Color("ffb02e"), 0.02)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(cos(a) * 0.56, -0.2 + sin(a) * 0.3 + cos(a) * 0.12), Vector2(0, -0.2), 0.16, Color("ff7a20"), Color("fff08a"), 0.02)
	s.rig(HEAD, -1, Callable(), EYE, 1.0)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(cos(a) * 0.17, 0.0 + sin(a) * 0.45), Vector2.ZERO, 0.18, WINE_DK, WINE, 0.02)
	s.rig(HEAD, -1, Callable(), PLAIN)
	# The light in it, toward the same side in both eyes.
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(side * 0.27 + cos(a) * 0.16, 0.2 + side * 0.09 + sin(a) * 0.15), Vector2(side * 0.27, 0.2 + side * 0.09), 0.21, Color.WHITE, Color.WHITE, 0.02)
	_eye_layer(s, side, func(a: float) -> Vector2: return Vector2(-side * 0.28 + cos(a) * 0.08, -0.26 - side * 0.1 + sin(a) * 0.08), Vector2(-side * 0.28, -0.26 - side * 0.1), 0.21, Color.WHITE, Color.WHITE, 0.02)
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
	var root := HEAD_AT + _head_pt(_dir(side * 75.0, 44.0)) * 0.86
	var up := Vector3(side * 0.5, 0.86, -0.12).normalized()
	var out := Vector3(side * 0.42, 0.0, 1.0)
	out = (out - up * out.dot(up)).normalized()
	var across := up.cross(out).normalized()
	var tall := 5.6
	var shape := [[0.0, 1.2, 0.8], [0.12, 1.6, 0.78], [0.3, 1.72, 0.64], [0.55, 1.34, 0.46], [0.8, 0.7, 0.29], [0.94, 0.25, 0.14], [1.0, 0.015, 0.015]]
	var sides := 12 if s.lite else 20
	var leaf := func(h: float, a: float, grow: float) -> Vector3:
		var k := MountSculpt.sample(shape, h)
		var wide := float(k[1]) + grow
		var deep := float(k[2])
		var sn := sin(a)
		return root + up * tall * h + out * 0.5 * h * h + across * cos(a) * wide + out * (deep * (0.35 * sn - 0.68 * sn * sn) + grow * 0.8 * sn if sn > 0.0 else (deep + grow) * sn)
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
			row.append(leaf.call(h, TAU * j / float(sides), 0.0 if i == 0 else 0.06))
			tone.append(RED_LT.lerp(RED, minf(u * 2.0, 1.0)).lerp(RED_DK, smoothstep(0.5, 1.0, u)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	s.rig(bone)
	# A dark line round it: against the tails behind, every ear keeps its own edge.
	rows = []
	tones = []
	var around := s.verts.size()
	for i in (7 if s.lite else 10):
		var h := lerpf(0.04, 1.0, float(i) / float(6 if s.lite else 9))
		var row := PackedVector3Array()
		var tone := PackedColorArray()
		for j in sides:
			row.append(leaf.call(h, TAU * j / float(sides), 0.17) + up * 0.2 * h)
			tone.append(WINE_DK)
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, true)
	for i in range(around, s.verts.size()):
		s.norms[i] = -s.norms[i]
	s.rig(HEAD, bone, func(p: Vector3) -> float: return smoothstep(0.0, 0.7, (p - root).dot(up)), LINE)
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
			row.append(root + up * tall * h + out * 0.5 * h * h + across * w * float(k[1]) * smoothstep(0.92, 0.6, h) + out * (float(k[2]) * (0.35 * sn - 0.68 * sn * sn) + (0.09 if j % 8 != 0 else 0.0)))
			tone.append(WINE.lerp(ROSE, smoothstep(0.0, 0.35, h)).lerp(RED, smoothstep(0.45, 0.8, h)).lerp(CREAM_LOW, 0.3 * absf(w)))
		rows.append(row)
		tones.append(tone)
	s.skin(rows, tones, false, root + up * tall * 0.4 - out * 9.0)
	s.rig(HEAD, bone, func(p: Vector3) -> float: return smoothstep(0.0, 0.7, (p - root).dot(up)))
	for k in (2 if s.lite else 3):
		var x := (float(k) - (0.5 if s.lite else 1.0)) * 0.6
		s.lock(root + up * 0.1 + across * x + out * 0.25, (up + across * x * 0.3 + out * 0.2).normalized(), out, -out * 0.25, 1.9 - absf(x) * 0.7, Vector2(0.42, 0.24), CREAM_MID, CREAM, 0.2)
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
			s.lock(out * r * 0.84 + FWD * (z + 0.35 * sin(float(k) * 4.3 + z)), (FWD + out * 0.24 + round * 0.24).normalized(), out, out * 0.06 - round * 0.3, float(rings[ring][2]) * (1.05 + 0.24 * stray), Vector2(r * (0.6 if not lite else 0.8), r * 0.26), CREAM_LOW.lerp(CREAM_MID, 0.35), CREAM, 0.2)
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
	for ring: Array in ([[9.6, 5, 2.8], [11.4, 4, 2.9]] if lite else [[8.7, 8, 2.7], [10.3, 6, 3.0], [11.8, 5, 3.0]]):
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
		# Every second tail stands a little in the shade, so the crown reads as nine.
		for c in one.cols:
			s.cols.append(c if t % 2 == 0 else Color(c.r * 0.9, c.g * 0.86, c.b * 0.93, c.a))
		s.paint.append_array(one.paint)
		s.shifts.append_array(one.shifts)
		for i in one.idx:
			s.idx.append(base + i)
