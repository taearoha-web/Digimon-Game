extends MountSculpt
## The sculpting tool of the game's cartoon monsters: MountSculpt's skins, tubes, blobs and
## domes, plus bones, soft joints, paint finishes and ready-made cute parts (eyes, mouths,
## horns, wings, claws, crowns). A monster faces +Z with its feet on y = 0; its left is +X.
## bake.gd turns a sculpt into assets/models/monsters/toon/<id>.res, which is all the game
## loads: nothing in this folder ships.
##
##   s.bone("head", "body", Vector3(0, 1.2, 0))   # shapes after this line belong to "head"
##   s.blob(...)                                   # any MountSculpt shape
##   s.paint(UNLIT); ...; s.paint(LIT)             # finish of the shapes after it
##
## Finishes: LIT toon paint, UNLIT a steady flat paint (eyes, mouths, teeth), GLOW a
## bright slow pulse (embers, magic, crystals' cores).

const LIT := 1.0
const UNLIT := 0.5
const GLOW := 0.0

## [name, parent index, pivot in the monster's own space]
var bones: Array = []
var rig := "biped"
## How a blow looks: "" picks by rig, or smash / punch / bite / cast / slam / spin.
var strike := ""
var rim := Color(1.0, 0.95, 0.85)
var rim_amount := 0.35

var _index := {}
var _ba := PackedInt32Array()
var _bb := PackedInt32Array()
var _bw := PackedFloat32Array()
var _fin := PackedVector2Array()
var _cur := 0
var _paint := LIT
var _gloss := 0.0


func _init() -> void:
	bones.append(["body", -1, Vector3.ZERO])
	_index["body"] = 0


## Everything sculpted from here on hangs on bone `bone_name` (made on first use, turning
## about `at`, child of `parent`). Names the animator knows are listed in README.md.
func bone(bone_name: String, parent := "body", at := Vector3.ZERO) -> void:
	_stamp()
	if not _index.has(bone_name):
		assert(_index.has(parent), "no bone " + parent)
		_index[bone_name] = bones.size()
		bones.append([bone_name, _index[parent], at])
	_cur = _index[bone_name]


func paint(finish: float, gloss := -1.0) -> void:
	_stamp()
	_paint = finish
	if gloss >= 0.0:
		_gloss = gloss


## A wet or polished highlight on the shapes after it, 0..1 (jelly 0.8, metal 0.6, skin 0).
func gloss(amount: float) -> void:
	_stamp()
	_gloss = amount


func _stamp() -> void:
	for i in range(_ba.size(), verts.size()):
		_ba.append(_cur)
		_bb.append(_cur)
		_bw.append(0.0)
		_fin.append(Vector2(_paint, _gloss))


## Softens a joint: of the vertices from `first` (take `var first := s.verts.size()` before
## the shape) on, those at `from` follow bone `a`, those at `to` bone `b`, blending between.
func soften(first: int, a: String, b: String, from: Vector3, to: Vector3) -> void:
	_stamp()
	var axis := to - from
	for i in range(first, verts.size()):
		var t := clampf((verts[i] - from).dot(axis) / axis.length_squared(), 0.0, 1.0)
		_ba[i] = _index[a]
		_bb[i] = _index[b]
		_bw[i] = t * t * (3.0 - 2.0 * t)


## A bending tube (tail, neck, tentacle, snake, arm): `names` are bones spread along `path`
## (made here, each the child of the one before, the first the child of `parent`).
## radii / tones run along the path as in tube().
func flex(names: Array, parent: String, path: Array, radii: Array, tones: Array, sides := 8, ref := Vector3.RIGHT) -> void:
	var up := parent
	var last := path.size() - 1
	for k in names.size():
		var i := int(round(float(k) * float(last) / float(names.size())))
		bone(names[k], up, path[i])
		up = names[k]
	_stamp()
	var first := verts.size()
	tube(path, radii, tones, sides, ref)
	_stamp()
	var row := sides + 1
	for i in path.size():
		var f := float(i) * float(names.size()) / float(maxi(last, 1)) - 0.5
		var k := clampi(int(floor(f)), 0, names.size() - 1)
		var k2 := mini(k + 1, names.size() - 1)
		for j in row:
			_ba[first + i * row + j] = _index[names[k]]
			_bb[first + i * row + j] = _index[names[k2]]
			_bw[first + i * row + j] = clampf(f - float(k), 0.0, 1.0)


# --- laying things on a rounded body -------------------------------------------------------

## The point and normal on the ellipsoid (centre c, half sizes r) at `yaw` degrees from the
## front toward the monster's left (+X) and `pitch` degrees up: [point, normal].
static func on_ball(c: Vector3, r: Vector3, yaw: float, pitch: float) -> Array:
	var d := Vector3(sin(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)), sin(deg_to_rad(pitch)), cos(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)))
	return [c + d * r, (d / r).normalized()]


var _cling_from := -1
var _cling_to := -1


## Markings and faces from here on hug the real skin sculpted since triangle `first`
## (`var first := s.tris()` before the shape) instead of the ellipsoid, which then only aims
## them: for drops, caps, snouts and any body that is not a plain ball. cling() ends it.
func cling(first := -1) -> void:
	_cling_from = first * 3
	_cling_to = idx.size()


func _on(c: Vector3, r: Vector3, yaw: float, pitch: float, uv: Vector2, lift: float) -> Array:
	var d := Vector3(sin(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)), sin(deg_to_rad(pitch)), cos(deg_to_rad(yaw)) * cos(deg_to_rad(pitch)))
	var x := Vector3.UP.cross(d)
	x = Vector3.RIGHT if x.length_squared() < 0.0001 else x.normalized()
	var y := d.cross(x)
	var at := (d + x * uv.x + y * uv.y).normalized()
	var n := (at / r).normalized()
	if _cling_from >= 0:
		var ray := (at * r).normalized()
		var best := -1.0
		for i in range(_cling_from, _cling_to, 3):
			var a := verts[idx[i]]
			var b := verts[idx[i + 1]]
			var d2 := verts[idx[i + 2]]
			var hit: Variant = Geometry3D.ray_intersects_triangle(c, ray, a, b, d2)
			if hit != null and (hit as Vector3).distance_to(c) > best:
				best = (hit as Vector3).distance_to(c)
				var bary := Geometry3D.get_triangle_barycentric_coords(hit, a, b, d2)
				n = (norms[idx[i]] * bary.x + norms[idx[i + 1]] * bary.y + norms[idx[i + 2]] * bary.z).normalized()
		if best > 0.0:
			return [c + ray * best + n * lift, n]
	return [c + at * r + n * lift, n]


## A marking hugging the ellipsoid (belly, mask, spot, blush, mouth): `outline` in units of
## the ball's radius around (yaw, pitch), counter-clockwise or not; see circle(), star()...
func patch(c: Vector3, r: Vector3, yaw: float, pitch: float, outline: PackedVector2Array, top: Color, low: Color, lift := 0.006, rings := 3) -> void:
	var n := outline.size()
	var mid := Vector2.ZERO
	var lo := INF
	var hi := -INF
	for p in outline:
		mid += p / float(n)
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	var base := verts.size()
	var at := _on(c, r, yaw, pitch, mid, lift)
	verts.append(at[0]); norms.append(at[1]); cols.append(low.lerp(top, (mid.y - lo) / maxf(hi - lo, 0.0001)))
	for k in range(1, rings + 1):
		for p in outline:
			var q := mid.lerp(p, float(k) / float(rings))
			at = _on(c, r, yaw, pitch, q, lift if k < rings else lift * 0.2)
			verts.append(at[0]); norms.append(at[1]); cols.append(low.lerp(top, clampf((q.y - lo) / maxf(hi - lo, 0.0001), 0.0, 1.0)))
	for j in n:
		idx.append_array([base, base + 1 + j, base + 1 + (j + 1) % n])
	for k in rings - 1:
		for j in n:
			var p := base + 1 + k * n + j
			var q := base + 1 + k * n + (j + 1) % n
			idx.append_array([p, p + n, q, q, p + n, q + n])


## A raised line along the ellipsoid (a smile, a brow, a scar, a vein): points as patch's.
func line_on(c: Vector3, r: Vector3, yaw: float, pitch: float, points: PackedVector2Array, width: float, col: Color, taper := true) -> void:
	var path := []
	var radii := []
	for i in points.size():
		var at := _on(c, r, yaw, pitch, points[i], width * 0.25)
		path.append(at[0])
		var t := float(i) / float(points.size() - 1) * 2.0 - 1.0
		var w := width * (sqrt(maxf(1.0 - t * t, 0.04)) if taper else 1.0)
		radii.append(Vector2(w, w))
	tube(path, radii, [col], 6, _on(c, r, yaw, pitch, Vector2.ZERO, 0.0)[1])


static func circle(rx: float, ry := -1.0, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		out.append(Vector2(cos(TAU * i / n) * rx, sin(TAU * i / n) * (rx if ry < 0.0 else ry)))
	return out


static func star(points: int, outer: float, inner: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points * 2:
		var a := PI * 0.5 + PI * float(i) / float(points)
		out.append(Vector2(cos(a), sin(a)) * (outer if i % 2 == 0 else inner))
	return out


static func bolt(size: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-0.1, 1.0) * size, Vector2(-0.62, -0.14) * size, Vector2(-0.1, -0.14) * size, Vector2(-0.34, -1.0) * size, Vector2(0.62, 0.26) * size, Vector2(0.1, 0.26) * size, Vector2(0.52, 1.0) * size])


static func leaf(length: float, width: float, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var t := float(i) / float(n)
		out.append(Vector2(sin(PI * pow(t, 0.8)) * width, t * length))
	for i in range(n - 1, 0, -1):
		var t := float(i) / float(n)
		out.append(Vector2(-sin(PI * pow(t, 0.8)) * width, t * length))
	return out


## An arc of a smile (k > 0) or a frown (k < 0), `half` wide each way.
static func arc(half: float, k: float, n := 9) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var t := float(i) / float(n - 1) * 2.0 - 1.0
		out.append(Vector2(t * half, k * (t * t - 0.5)))
	return out


# --- faces -------------------------------------------------------------------------------

## Two big glossy eyes on the ellipsoid at +-yaw, `pitch`, with their blink bone. mood:
## "cute", "angry" (a lid slants in over the top), "sleepy" (a lid across). `lid` is the
## skin's colour for the lids. iris_low is the bright lower half. One eye: yaw 0.
func eyes(parent: String, c: Vector3, r: Vector3, yaw: float, pitch: float, size: float, iris: Color, iris_low: Color, mood := "cute", lid := Color("3a2c44"), wide := 0.82) -> void:
	var was := _paint
	var was_gloss := _gloss
	var was_bone: String = bones[_cur][0]
	bone("eyes", parent, _on(c, r, 0.0, pitch, Vector2.ZERO, 0.0)[0])
	for side: float in ([0.0] if yaw == 0.0 else [-1.0, 1.0]):
		var at := _on(c, r, yaw * side, pitch, Vector2.ZERO, 0.0)
		var sink := size * size / (2.0 * minf(r.x, r.y)) * 0.55
		var p: Vector3 = at[0] - at[1] * sink
		paint(UNLIT, 0.0)
		eye(p, at[1], Vector3.UP, size, iris, iris_low, Color("1a1220"), wide)
		if mood != "cute":
			paint(LIT, 0.0)
			_lid(p, at[1], size, wide, side, mood, lid)
	bone(was_bone)
	paint(was, was_gloss)


func _lid(c: Vector3, n: Vector3, size: float, wide: float, side: float, mood: String, col: Color) -> void:
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x).normalized()
	var slant := (0.42 if mood == "angry" else 0.0) * side
	var level := 0.42 if mood == "angry" else 0.3
	if side == 0.0:
		slant = 0.0
	var rows := []
	for i in 9:
		var t := float(i) / 8.0 * 2.0 - 1.0
		var px := t * size * wide * 1.22
		var edge := (level + slant * t) * size
		var crown := sqrt(maxf(1.0 - t * t, 0.0)) * size * 1.26
		rows.append([px, minf(edge, crown), maxf(crown, minf(edge, crown) + 0.001)])
	var base := verts.size()
	for row: Array in rows:
		for k in 4:
			var h := lerpf(row[1], row[2], float(k) / 3.0)
			var q := Vector2(float(row[0]) / (size * wide * 1.22), h / (size * 1.26))
			var out := size * (0.62 * sqrt(maxf(1.0 - q.length_squared() * 0.92, 0.0)) + 0.02)
			verts.append(c + x * float(row[0]) + y * h + n * out)
			norms.append((n + x * q.x * 0.6 + y * q.y * 0.6).normalized())
			cols.append(col.darkened(0.25) if k == 0 else col)
	for i in 8:
		for k in 3:
			var a := base + i * 4 + k
			idx.append_array([a, a + 4, a + 1, a + 1, a + 4, a + 5])


## A happy open mouth: dark inside, a tongue, `fangs` little teeth along the top (or the
## two outer ones, with 2). w, h as patch's units.
func mouth(c: Vector3, r: Vector3, yaw: float, pitch: float, w: float, h: float, fangs := 0, inside := Color("4a1428"), tongue := Color("e8607a")) -> void:
	var was := _paint
	var was_gloss := _gloss
	paint(UNLIT, 0.0)
	var shape := PackedVector2Array()
	for i in 11:
		var a := PI + PI * float(i) / 10.0
		shape.append(Vector2(cos(a) * w, sin(a) * h))
	for i in range(1, 6):
		var t := 1.0 - 2.0 * float(i) / 6.0
		shape.append(Vector2(t * w, (1.0 - t * t) * -h * 0.12))
	patch(c, r, yaw, pitch, shape, inside, inside.lightened(0.08), 0.008)
	var lick := PackedVector2Array()
	for p in circle(w * 0.55, h * 0.36, 12):
		lick.append(p + Vector2(0, -h * 0.66))
	patch(c, r, yaw, pitch, lick, tongue, tongue.lightened(0.12), 0.014, 2)
	for i in fangs:
		var t := (float(i) / float(maxi(fangs - 1, 1)) * 2.0 - 1.0) * 0.66
		var tooth := PackedVector2Array([Vector2(t * w - w * 0.13, -h * 0.02), Vector2(t * w + w * 0.13, -h * 0.02), Vector2(t * w, -h * (0.42 if fangs <= 2 else 0.32))])
		patch(c, r, yaw, pitch, tooth, Color("f6f0e2"), Color.WHITE, 0.02, 1)
	paint(was, was_gloss)


## Rosy cheeks at +-yaw.
func cheeks(c: Vector3, r: Vector3, yaw: float, pitch: float, size: float, col := Color("f08098")) -> void:
	for side: float in [-1.0, 1.0]:
		patch(c, r, yaw * side, pitch, circle(size, size * 0.62, 12), col, col, 0.008, 2)


# --- parts -------------------------------------------------------------------------------

## A smooth ball, `top` over `low`.
func ball(c: Vector3, r: Vector3, top: Color, low: Color, sides := 14, bands := 9, turn := Basis()) -> void:
	blob(c, turn.x * r.x, turn.y * r.y, turn.z * r.z, top, low, sides, bands)


## An arm, leg, finger or sausage: a tube whose ends are round (tube()'s ends are open).
func limb(path: Array, radii: Array, tones: Array, sides := 12, ref := Vector3.RIGHT) -> void:
	var p := []
	var w := []
	var c := []
	var last := path.size() - 1
	var head: Vector3 = ((path[0] as Vector3) - (path[1] as Vector3)).normalized()
	var foot: Vector3 = ((path[last] as Vector3) - (path[last - 1] as Vector3)).normalized()
	var r0: Vector2 = radii[0]
	var r1: Vector2 = radii[mini(last, radii.size() - 1)]
	for k: float in [1.0, 0.86, 0.5]:
		p.append((path[0] as Vector3) + head * r0.x * k); w.append(r0 * sqrt(1.0 - k * k)); c.append(tones[0])
	for i in path.size():
		p.append(path[i]); w.append(radii[mini(i, radii.size() - 1)]); c.append(tones[mini(i, tones.size() - 1)])
	for k: float in [0.5, 0.86, 1.0]:
		p.append((path[last] as Vector3) + foot * r1.x * k); w.append(r1 * sqrt(1.0 - k * k)); c.append(tones[mini(last, tones.size() - 1)])
	tube(p, w, c, sides, ref)


## A horn, claw, tusk or thorn: from `root` along `dir`, curving toward `curl`.
func spike(root: Vector3, dir: Vector3, curl: Vector3, length: float, radius: float, from: Color, to: Color, steps := 5, sides := 7) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		path.append(root + dir.normalized() * length * h + curl * length * h * h)
		var w := radius * pow(1.0 - h, 0.8) + 0.0006
		radii.append(Vector2(w, w))
		tones.append(from.lerp(to, h))
	tube(path, radii, tones, sides, Vector3.RIGHT if absf(dir.normalized().x) < 0.8 else Vector3.BACK)


## A ring (bracelet, belt, halo): turning about `axis`, radius R (Rz squeezes it), thick.
func ring(c: Vector3, axis: Vector3, R: float, thick: float, top: Color, low: Color, around := 20, sides := 6, squeeze := 1.0) -> void:
	axis = axis.normalized()
	var x := axis.cross(Vector3.BACK)
	x = Vector3.RIGHT if x.length_squared() < 0.001 else x.normalized()
	var z := x.cross(axis).normalized()
	var base := verts.size()
	for i in around + 1:
		var a := TAU * float(i) / float(around)
		var out := x * cos(a) + z * sin(a) * squeeze
		var on := out.normalized()
		for j in sides + 1:
			var b := TAU * float(j) / float(sides)
			var n := (on * cos(b) + axis * sin(b)).normalized()
			verts.append(c + out * R + n * thick)
			norms.append(n)
			cols.append(low.lerp(top, 0.5 + 0.5 * sin(b)))
	for i in around:
		for j in sides:
			var p := base + i * (sides + 1) + j
			idx.append_array([p, p + sides + 1, p + 1, p + 1, p + sides + 1, p + sides + 2])


## A flat shape with body (a leaf, star, blade, fin, crown tooth): `outline` in the plane of
## `at`.basis x / y (z its front), `thick` deep, puffed out in the middle by `puff`.
func plate(outline: PackedVector2Array, at: Transform3D, thick: float, top: Color, low: Color, edge: Color, puff := 0.0) -> void:
	var n := outline.size()
	var mid := Vector2.ZERO
	var lo := INF
	var hi := -INF
	for p in outline:
		mid += p / float(n)
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	var tris := Geometry2D.triangulate_polygon(outline)
	for side: float in [1.0, -1.0]:
		var base := verts.size()
		for p in outline:
			verts.append(at * Vector3(p.x, p.y, side * thick * 0.5))
			norms.append((at.basis * Vector3((p.x - mid.x) * 0.4, (p.y - mid.y) * 0.4, side * maxf(hi - lo, 0.01) * 0.5)).normalized())
			cols.append(low.lerp(top, (p.y - lo) / maxf(hi - lo, 0.0001)))
		if puff > 0.0:
			verts.append(at * Vector3(mid.x, mid.y, side * (thick * 0.5 + puff)))
			norms.append((at.basis * Vector3(0, 0, side)).normalized())
			cols.append(low.lerp(top, (mid.y - lo) / maxf(hi - lo, 0.0001)).lightened(0.12))
			for j in n:
				idx.append_array([base + n, base + j, base + (j + 1) % n])
		else:
			for t in tris:
				idx.append(base + t)
	var rim_base := verts.size()
	for j in n + 1:
		var p := outline[j % n]
		var out := (at.basis * Vector3(p.x - mid.x, p.y - mid.y, 0)).normalized()
		for side: float in [1.0, -1.0]:
			verts.append(at * Vector3(p.x, p.y, side * thick * 0.5))
			norms.append(out)
			cols.append(edge)
	for j in n:
		var p := rim_base + j * 2
		idx.append_array([p, p + 1, p + 2, p + 2, p + 1, p + 3])


## A royal crown standing on c: band, `teeth` points with pearls, a gem in front.
func crown(c: Vector3, R: float, tall: float, gold := Color("e0a42e"), deep := Color("9c641c"), gem := Color("e2304e"), teeth := 5) -> void:
	var was_gloss := _gloss
	gloss(0.6)
	var rings := [{"c": c, "u": Vector3(R, 0, 0), "w": Vector3(0, 0, R), "col": deep}, {"c": c + Vector3(0, tall * 0.12, 0), "u": Vector3(R * 1.06, 0, 0), "w": Vector3(0, 0, R * 1.06), "col": gold},
		{"c": c + Vector3(0, tall * 0.36, 0), "u": Vector3(R * 1.04, 0, 0), "w": Vector3(0, 0, R * 1.04), "col": gold}, {"c": c + Vector3(0, tall * 0.42, 0), "u": Vector3(R * 0.9, 0, 0), "w": Vector3(0, 0, R * 0.9), "col": deep}]
	loft(rings, 20)
	for i in teeth:
		var a := PI * 0.5 + TAU * float(i) / float(teeth)
		var out := Vector3(cos(a), 0, sin(a))
		var h := tall * (1.0 if i == 0 else 0.86)
		spike(c + out * R * 0.98 + Vector3(0, tall * 0.26, 0), Vector3.UP, out * 0.18, h * 0.72, R * 0.3, gold, gold.lightened(0.25), 3, 6)
		ball(c + out * (R * 0.98 + h * 0.13) + Vector3(0, tall * 0.28 + h * 0.72, 0), Vector3.ONE * R * 0.13, gem.lightened(0.3), gem, 8, 5)
	ball(c + Vector3(0, tall * 0.24, R * 1.04), Vector3(R * 0.2, tall * 0.17, R * 0.1), gem.lightened(0.35), gem, 10, 6)
	gloss(was_gloss)


## A bat or dragon wing on bones wing_<l|r> and wing2_<l|r>: `side` +1 left, from `root`,
## `span` out and `tall` high, swept back. Fingers in `bone_col`, skin `top` to `low`.
func wing_skin(side: float, root: Vector3, span: float, tall: float, top: Color, low: Color, bone_col: Color, parent := "body", fingers := 4) -> void:
	var tag := "l" if side > 0.0 else "r"
	var wrist := root + Vector3(side * span * 0.42, tall * 0.62, -span * 0.12)
	bone("wing_" + tag, parent, root)
	var arm := verts.size()
	tube([root, root.lerp(wrist, 0.5) + Vector3(0, tall * 0.07, 0), wrist], [Vector2.ONE * span * 0.05, Vector2.ONE * span * 0.042, Vector2.ONE * span * 0.045], [bone_col], 7, Vector3.BACK)
	bone("wing2_" + tag, "wing_" + tag, wrist)
	spike(wrist, Vector3(side * 0.2, 1, 0.1), Vector3(side * 0.3, 0, 0), tall * 0.2, span * 0.04, bone_col.lightened(0.3), bone_col.lightened(0.6), 3, 6)
	var tips := []
	for f in fingers:
		var t := float(f) / float(fingers - 1)
		var tip := root + Vector3(side * span * lerpf(1.0, 0.3, t), lerpf(tall * 0.42, -tall * 0.52, pow(t, 0.8)), -span * lerpf(0.2, 0.1, t))
		tips.append(tip)
		tube([wrist, wrist.lerp(tip, 0.5) + Vector3(0, tall * 0.08 * (1.0 - t), 0), tip], [Vector2.ONE * span * 0.03, Vector2.ONE * span * 0.02, Vector2.ONE * 0.003], [bone_col], 5, Vector3.BACK)
	tips.append(root + Vector3(side * span * 0.04, -tall * 0.34, -span * 0.02))
	_stamp()
	# The skin between the fingers, scalloped along the trailing edge.
	var first := verts.size()
	for f in tips.size() - 1:
		var a: Vector3 = tips[f]
		var b: Vector3 = tips[f + 1]
		var hub := wrist if f < tips.size() - 2 else wrist
		var steps := 5
		var base := verts.size()
		for i in steps + 1:
			var u := float(i) / float(steps)
			var edge := a.lerp(b, u).lerp(hub, 0.24 * sin(PI * u))
			for k in 4:
				var v := float(k) / 3.0
				var p := hub.lerp(edge, v)
				p.z -= sin(PI * u) * sin(PI * v) * span * 0.04
				verts.append(p)
				norms.append(Vector3(0, 0.15, 1).normalized())
				cols.append(top.lerp(low, v))
		for i in steps:
			for k in 3:
				var p := base + i * 4 + k
				idx.append_array([p, p + 4, p + 1, p + 1, p + 4, p + 5])
	soften(first, "wing_" + tag, "wing2_" + tag, Vector3(root.x, 0, 0), Vector3(wrist.x, 0, 0))
	bone("wing_" + tag)


## A feathered wing on the same bones: three rows of soft feathers.
func wing_feather(side: float, root: Vector3, span: float, tall: float, base_col: Color, mid_col: Color, tip_col: Color, parent := "body", count := 7) -> void:
	var tag := "l" if side > 0.0 else "r"
	var wrist := root + Vector3(side * span * 0.42, tall * 0.4, -span * 0.08)
	var end := root + Vector3(side * span * 0.72, tall * 0.46, -span * 0.16)
	bone("wing_" + tag, parent, root)
	bone("wing2_" + tag, "wing_" + tag, wrist)
	for row in 3:
		var tone: Color = [tip_col, mid_col, base_col][row]
		for i in count:
			var t := float(i) / float(count - 1)
			var at := root.lerp(wrist, t / 0.55) if t < 0.55 else wrist.lerp(end, (t - 0.55) / 0.45)
			bone("wing_" + tag if t < 0.5 else "wing2_" + tag)
			var a := lerpf(-1.45, 0.35, pow(t, 1.25))
			var dir := Vector3(cos(a) * side, sin(a), -0.12)
			var length: float = (tall * 0.42 + span * 0.42 * t) * [1.0, 0.68, 0.4][row]
			tuft(at + Vector3(0, 0, 0.018 * float(row) * span), dir, Vector3(0, -0.12, 0), length, Vector2(span * 0.075, span * 0.018), tone.darkened(0.12), tone.lightened(0.12), Vector3.BACK, 4, 6)
	bone("wing_" + tag)
	tube([root, root.lerp(wrist, 0.55) + Vector3(0, tall * 0.05, 0), wrist], [Vector2.ONE * span * 0.07, Vector2.ONE * span * 0.06, Vector2.ONE * span * 0.05], [base_col], 7, Vector3.BACK)
	bone("wing2_" + tag)
	tube([wrist, end], [Vector2.ONE * span * 0.05, Vector2.ONE * span * 0.025], [base_col], 7, Vector3.BACK)
	bone("wing_" + tag)


## The finished mesh with all the game needs to move it in its metadata.
func bake_mesh() -> ArrayMesh:
	_stamp()
	_face_out()
	var low := INF
	var high := -INF
	for v in verts:
		low = minf(low, v.y)
		high = maxf(high, v.y)
	var bone_ids := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in verts.size():
		var c := cols[i]
		c.a = _fin[i].x
		cols[i] = c
		bone_ids.append_array([_ba[i], _bb[i], 0, 0])
		weights.append_array([1.0 - _bw[i], _bw[i], 0.0, 0.0])
	var uv := PackedVector2Array()
	for f in _fin:
		uv.append(Vector2(f.y, 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_BONES] = bone_ids
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var names := PackedStringArray()
	var parents := PackedInt32Array()
	var rests := PackedVector3Array()
	for b: Array in bones:
		names.append(b[0])
		parents.append(b[1])
		rests.append((b[2] as Vector3) - ((bones[b[1]][2] as Vector3) if int(b[1]) >= 0 else Vector3.ZERO))
	out.set_meta("toon", {"bones": names, "parents": parents, "rests": rests, "low": low, "high": high,
		"rig": rig, "strike": strike, "rim": rim, "rim_amount": rim_amount})
	return out
