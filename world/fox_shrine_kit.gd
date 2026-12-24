extends RefCounted
## Builds the shrine's merged meshes (FoxShrineArt): every shape added goes into one vertex
## list, so a hall, an island or a whole side of the map is one draw. Colours are plain sRGB
## (the shaders make them linear). UV.x is what the surface is (MATT ...), UV.y how freely it
## sways; UV2 draws stripes (x runs across them, y is their strength): roof tiles, a rope's
## twist, a lantern's ribs.

const MATT := 0.0
## Lit from inside: paper windows, lantern paper.
const PAPER := 1.0
## Foxfire: blue and quiet while the fox sleeps, blazing red-gold while it is awake.
const FIRE := 2.0
## Polished gold leaf.
const GOLD := 3.0
## A cloud of leaves (`leaf` is set): UV2 counts leaves round it and down it.
const LEAF := 4.0

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var ix := PackedInt32Array()
## Where the next shapes stand, and what they are made of.
var at := Transform3D.IDENTITY
var kind := MATT
var sway := 0.0
var leaf := Vector2.ZERO


func _p(p: Vector3, normal: Vector3, col: Color, stripe := Vector2.ZERO, free := -1.0) -> int:
	v.append(at * p)
	n.append((at.basis * normal).normalized())
	c.append(col)
	uv.append(Vector2(kind, sway if free < 0.0 else free))
	uv2.append(stripe)
	return v.size() - 1


func _face(a: int, b: int, d: int, e: int) -> void:
	ix.append(a)
	ix.append(b)
	ix.append(d)
	ix.append(a)
	ix.append(d)
	ix.append(e)


## A flat four-cornered face, its corners clockwise seen from the front.
func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, low := Color(0, 0, 0, 0), stripe := Vector2.ZERO) -> void:
	var normal := (e - a).cross(b - a)
	if normal.length_squared() < 1e-9:
		normal = (d - a).cross(b - a)
	var foot := col if low.a == 0.0 else low
	_face(_p(a, normal, col), _p(b, normal, col, stripe), _p(d, normal, foot, stripe), _p(e, normal, foot))


func tri(a: Vector3, b: Vector3, d: Vector3, ca: Color, cb: Color, cd: Color) -> void:
	var normal := (d - a).cross(b - a)
	ix.append(_p(a, normal, ca))
	ix.append(_p(b, normal, cb))
	ix.append(_p(d, normal, cd))


## A box round `centre`; its foot is darker by `shade`, its top `taper` as wide.
func box(centre: Vector3, size: Vector3, col: Color, turn := Basis.IDENTITY, shade := 0.22, taper := 1.0) -> void:
	var low := col.darkened(shade)
	var h := size * 0.5
	var q: Array[Vector3] = []
	for y in [-1.0, 1.0]:
		var k: float = 1.0 if y < 0.0 else taper
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(centre + turn * Vector3(corner.x * h.x * k, y * h.y, corner.y * h.z * k))
	for i in 4:
		var j := (i + 1) % 4
		quad(q[j + 4], q[i + 4], q[i], q[j], col, low)
	quad(q[4], q[5], q[6], q[7], col.lightened(0.05))
	quad(q[3], q[2], q[1], q[0], low)


## A turned shape: `profile` [radius, height] from the foot up, smooth round its axis and,
## unless `hard`, along it.
func lathe(centre: Vector3, profile: Array, col: Color, sides := 10, top := Color(0, 0, 0, 0), hard := false, turn := Basis.IDENTITY, stripes := Vector2.ZERO) -> void:
	var rows := profile.size()
	var span := maxf(0.001, float(profile[rows - 1][1]) - float(profile[0][1]))
	for r in rows - 1:
		var r0: float = profile[r][0]
		var y0: float = profile[r][1]
		var r1: float = profile[r + 1][0]
		var y1: float = profile[r + 1][1]
		var na := Vector2(y1 - y0, r0 - r1).normalized()
		var nb := na
		if not hard:
			if r > 0:
				na = (na + Vector2(y0 - float(profile[r - 1][1]), float(profile[r - 1][0]) - r0).normalized()).normalized()
			if r < rows - 2:
				nb = (nb + Vector2(float(profile[r + 2][1]) - y1, r1 - float(profile[r + 2][0])).normalized()).normalized()
		var c0 := col if top.a == 0.0 else col.lerp(top, (y0 - float(profile[0][1])) / span)
		var c1 := col if top.a == 0.0 else col.lerp(top, (y1 - float(profile[0][1])) / span)
		var base := v.size()
		for i in sides + 1:
			var a := TAU * float(i) / float(sides)
			var out := Vector3(cos(a), 0, sin(a))
			_p(centre + turn * (out * r0 + Vector3(0, y0, 0)), turn * (out * na.x + Vector3(0, na.y, 0)), c0, Vector2(y0 * stripes.x, stripes.y))
			_p(centre + turn * (out * r1 + Vector3(0, y1, 0)), turn * (out * nb.x + Vector3(0, nb.y, 0)), c1, Vector2(y1 * stripes.x, stripes.y))
		for i in sides:
			var k := base + i * 2
			if r0 > 0.0:
				ix.append_array(PackedInt32Array([k, k + 2, k + 3]))
			if r1 > 0.0:
				ix.append_array(PackedInt32Array([k, k + 3, k + 1]))


## A post from `a` to `b`.
func post(a: Vector3, b: Vector3, r0: float, r1: float, col: Color, sides := 8, top := Color(0, 0, 0, 0)) -> void:
	tube([a, b], [r0, r1], col, sides, top)


## A bent pipe through `points`; `twist` turns a stripe round it (a rope).
func tube(points: Array, radii: Array, col: Color, sides := 7, top := Color(0, 0, 0, 0), twist := 0.0, strength := 0.0) -> void:
	var count := points.size()
	var side := Vector3.ZERO
	var base := v.size()
	var run := 0.0
	for i in count:
		var p: Vector3 = points[i]
		var ahead: Vector3 = (points[mini(i + 1, count - 1)] as Vector3) - (points[maxi(i - 1, 0)] as Vector3)
		ahead = ahead.normalized()
		if side == Vector3.ZERO:
			side = ahead.cross(Vector3.UP if absf(ahead.y) < 0.9 else Vector3.RIGHT).normalized()
		else:
			side = (side - ahead * side.dot(ahead)).normalized()
			run += p.distance_to(points[i - 1])
		var other := ahead.cross(side)
		var r: float = radii[i]
		var tone := col if top.a == 0.0 else col.lerp(top, float(i) / float(count - 1))
		for k in sides + 1:
			var a := TAU * float(k) / float(sides)
			var out := side * cos(a) + other * sin(a)
			_p(p + out * r, out, tone, Vector2(run * twist + float(k) / float(sides) * 2.0, strength))
	for i in count - 1:
		for k in sides:
			var q := base + i * (sides + 1) + k
			_face(q, q + sides + 1, q + sides + 2, q + 1)


## An egg, `low` at its foot and `col` at its top; `lumps` pushes its skin in and out.
func ball(centre: Vector3, size: Vector3, col: Color, low := Color(0, 0, 0, 0), sides := 9, rows := 6, turn := Basis.IDENTITY, lumps := 0.0, phase := 0.0) -> void:
	var foot := col.darkened(0.22) if low.a == 0.0 else low
	var base := v.size()
	var h := size * 0.5
	for r in rows + 1:
		var b := PI * float(r) / float(rows)
		for k in sides + 1:
			var a := TAU * float(k % sides) / float(sides)
			var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
			var swell := 1.0 + lumps * sin(a * 3.0 + phase) * sin(b * 3.0 + phase * 1.7)
			_p(centre + turn * (d * h * swell), turn * (d / h), foot.lerp(col, clampf(d.y * 0.6 + 0.5, 0.0, 1.0)), Vector2(leaf.x * float(k) / float(sides), leaf.y * float(r) / float(rows)))
	for r in rows:
		for k in sides:
			var q := base + r * (sides + 1) + k
			# Fans at the poles, bands between them.
			if r < rows - 1:
				ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2]))
			if r > 0:
				ix.append_array(PackedInt32Array([q, q + sides + 2, q + 1]))


## A shrine roof `w` x `d` at its eaves: concave slopes, upswept corners, a gold line along
## the eaves, tile rows and a ridge with horned ends. The eaves are at y 0 of `centre`.
func roof(centre: Vector3, w: float, d: float, h: float, col: Color, trim: Color, ridge := 0.4, lift := 0.16, across := 6, up := 4) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var hr := w * ridge * 0.5
	var rise := lift * minf(w, d)
	var thick := 0.045 * minf(w, d)
	var shape := func(s: float, t: float, face: int) -> Vector3:
		# s runs -1..1 along the eave, t 0..1 from the eave to the ridge.
		var y := h * pow(t, 1.45) + rise * pow(absf(s), 3.0) * pow(1.0 - t, 2.2)
		if face < 2:
			var z := lerpf(hd, 0.0, t) * (1.0 if face == 0 else -1.0)
			return Vector3(lerpf(hw, hr, t) * s * (1.0 if face == 0 else -1.0), y, z)
		var x := lerpf(hw, hr, t) * (1.0 if face == 2 else -1.0)
		return Vector3(x, y, lerpf(hd, 0.0, t) * s * (-1.0 if face == 2 else 1.0))
	for face in 4:
		var base := v.size()
		var length := w if face < 2 else d
		for j in up + 1:
			var t := float(j) / float(up)
			for i in across + 1:
				var s := float(i) / float(across) * 2.0 - 1.0
				var p: Vector3 = shape.call(s, t, face)
				var ps: Vector3 = (shape.call(minf(s + 0.05, 1.0), t, face) as Vector3) - (shape.call(maxf(s - 0.05, -1.0), t, face) as Vector3)
				var pt: Vector3 = (shape.call(s, minf(t + 0.05, 1.0), face) as Vector3) - (shape.call(s, maxf(t - 0.05, 0.0), face) as Vector3)
				var normal := ps.cross(pt)
				if normal.length_squared() < 1e-8:
					normal = Vector3.UP
				_p(centre + p, normal, col.lerp(col.lightened(0.16), 1.0 - t), Vector2(s * length * lerpf(0.5, 0.32, t) * 1.5, 0.42))
		for j in up:
			for i in across:
				var q := base + j * (across + 1) + i
				_face(q, q + across + 1, q + across + 2, q + 1)
		# The eave's edge: a gold line and the dark boards under it.
		var was := kind
		for i in across:
			var a: Vector3 = shape.call(float(i) / float(across) * 2.0 - 1.0, 0.0, face)
			var b: Vector3 = shape.call(float(i + 1) / float(across) * 2.0 - 1.0, 0.0, face)
			var drop := Vector3(0, -thick, 0)
			kind = GOLD
			quad(centre + a, centre + b, centre + b + drop, centre + a + drop, trim)
			kind = MATT
			var ia := Vector3(a.x * 0.72, -thick * 0.4, a.z * 0.72)
			var ib := Vector3(b.x * 0.72, -thick * 0.4, b.z * 0.72)
			quad(centre + a + drop, centre + b + drop, centre + ib, centre + ia, Color("7a3448"), Color("d07a48"))
		kind = was
	# The ridge and its horns.
	var top := Vector3(0, h, 0)
	var bar := thick * 1.1
	box(centre + top + Vector3(0, bar * 0.5, 0), Vector3(hr * 2.0 + bar * 2.0, bar * 2.0, bar * 1.6), col.darkened(0.12))
	var old := kind
	kind = GOLD
	for s in [-1.0, 1.0]:
		tube([centre + top + Vector3(s * hr, bar * 0.8, 0), centre + top + Vector3(s * (hr + bar * 1.8), bar * 2.0, 0), centre + top + Vector3(s * (hr + bar * 2.6), bar * 4.6, 0)], [bar * 0.9, bar * 0.7, bar * 0.12], trim, 5)
	kind = old


## The list as one mesh (null when nothing was added).
func mesh() -> ArrayMesh:
	if v.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func triangles() -> int:
	return ix.size() / 3
