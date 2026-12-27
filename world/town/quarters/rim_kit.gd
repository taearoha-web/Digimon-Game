extends RefCounted
## What the four places of the rim share: where things stand in a place's own measures, one
## MultiMesh a field, and shapes the town's kit has not got (skins stretched over ribs, rows
## of plants along a curve, hearts, stars, ladders, baskets).

const VIOLET := Color("9a6ae6")
const ROSE := Color("ff86b0")
const ROSE_LOW := Color("d2487e")
const SKY_BLUE := Color("6fbcff")
const SKY_DEEP := Color("3c86e0")
const BRASS := Color("f0b64a")
const LEAF := Color("86cf62")
const LEAF_LOW := Color("3f8f52")


## The turn of a place at `p` whose front (+z) looks to the middle of the town: seen from the
## promenade, +x is right and -z leads out of the town.
static func inward(p: Vector3) -> float:
	return atan2(-p.x, -p.z)


## The spot at (x, z) in the measures of a place standing at `base`, turned by `yaw`.
static func spot(base: Vector3, yaw: float, x: float, z: float, y := 0.0) -> Vector3:
	return base + Basis(Vector3.UP, yaw) * Vector3(x, y, z)


## One mesh drawn many times as one draw (a field, an orchard). `places` stand in the
## measures of the place at `base`, turned by `yaw`. Options: "view", "shadow", "open" as in
## TownBuild.piece, "tints" (a colour for each).
static func grow(t: TownBuild, node_name: String, base: Vector3, yaw: float, draw: Callable, places: Array[Transform3D], o := {}) -> void:
	var kit := TownKit.new()
	draw.call(kit)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var tints: Array = o.get("tints", [])
	mm.use_colors = not tints.is_empty()
	mm.mesh = kit.mesh()
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
		if mm.use_colors:
			mm.set_instance_color(i, tints[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.position = base
	mmi.rotation.y = yaw
	if o.get("open", false):
		mmi.material_override = TownKit.material(true)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o.get("shadow", false) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = float(o.get("view", 85.0)) * GameSettings.view_scale()
	t.root.add_child(mmi)


## A skin over `rings` (each a list of as many points): sails, hulls, balloons. `tone` gives
## the colour at (ring, point), `grain` its UV2; `face` is where an open skin looks (zero:
## away from the middle of its rings).
static func skin(k: TownKit, rings: Array, tone: Callable, grain := Callable(), face := Vector3.ZERO, free := Callable()) -> void:
	var rows := rings.size()
	var wide: int = (rings[0] as Array).size()
	var closed := (rings[rows / 2][0] as Vector3).distance_to(rings[rows / 2][wide - 1]) < 0.001
	var base := k.v.size()
	var normals: Array[Vector3] = []
	for r in rows:
		var middle := Vector3.ZERO
		for p: Vector3 in rings[r]:
			middle += p / wide
		for i in wide:
			var p: Vector3 = rings[r][i]
			var before: int = i - 1 if i > 0 else (wide - 2 if closed else 0)
			var after: int = i + 1 if i < wide - 1 else (1 if closed else wide - 1)
			# At a pointed end the ring is one spot: its neighbour says which way it turns.
			var ring := r
			if (rings[r][after] as Vector3).distance_squared_to(rings[r][before]) < 1e-7:
				ring = 1 if r == 0 else rows - 2
			var du: Vector3 = (rings[ring][after] as Vector3) - (rings[ring][before] as Vector3)
			var dv: Vector3 = (rings[mini(r + 1, rows - 1)][i] as Vector3) - (rings[maxi(r - 1, 0)][i] as Vector3)
			var normal := du.cross(dv).normalized()
			var out := face
			if face == Vector3.ZERO:
				out = p - middle if ring == r else (rings[ring][i] as Vector3) - middle
			if normal.dot(out) < 0.0:
				normal = -normal
			normals.append(normal)
			k._p(p, normal, tone.call(r, i), grain.call(r, i) if grain.is_valid() else Vector2.ZERO, free.call(r, i) if free.is_valid() else -1.0)
	for r in rows - 1:
		for i in wide - 1:
			var q := r * wide + i
			var a: Vector3 = rings[r][i]
			var b: Vector3 = rings[r + 1][i + 1]
			var across := ((rings[r + 1][i] as Vector3) - (rings[r][i + 1] as Vector3)).cross(b - a)
			var out := normals[q] + normals[q + wide + 1] + normals[q + 1] + normals[q + wide]
			if across.dot(out) > 0.0:
				k._face(base + q, base + q + 1, base + q + wide + 1, base + q + wide)
			else:
				k._face(base + q, base + q + wide, base + q + wide + 1, base + q + 1)


## A row of plants along `line` (points on the ground): a leafy mound `wide` and `high`, dark
## at its foot.
static func row(k: TownKit, line: Array, wide: float, high: float, low: Color, top: Color, dense := 2.6) -> void:
	var shape := [[-0.5, 0.0], [-0.44, 0.55], [0.0, 1.0], [0.44, 0.55], [0.5, 0.0]]
	var n := line.size()
	var base := k.v.size()
	var run := 0.0
	var was := k.kind
	k.kind = TownKit.LEAF
	for i in n:
		var p: Vector3 = line[i]
		var ahead: Vector3 = ((line[mini(i + 1, n - 1)] as Vector3) - (line[maxi(i - 1, 0)] as Vector3)).normalized()
		var side := Vector3(-ahead.z, 0, ahead.x)
		if i > 0:
			run += p.distance_to(line[i - 1])
		# Both ends slope to the ground, all leaves.
		var last := i == 0 or i == n - 1
		var ends := 0.25 if last else 1.0
		var lump := (1.0 + 0.10 * sin(run * 2.1 + p.x)) * ends
		for j in 5:
			var s: float = shape[j][0]
			var y: float = shape[j][1]
			var normal := (side * s * 1.6 + Vector3(0, 0.25 + y, 0)).normalized()
			k._p(p + side * s * wide * (0.94 + 0.06 * lump) + Vector3(0, y * high * lump, 0), normal, low if y == 0.0 or last else top.darkened(0.2 * (1.0 - y)), Vector2(run * dense, (j * 0.5) * dense * 0.6), y * 0.8)
	for i in n - 1:
		for j in 4:
			var q := base + i * 5 + j
			k._face(q, q + 5, q + 6, q + 1)
	k.kind = was


## Points of an arc round (cx, cz) from angle `a` to `b` (0 along +x, a quarter turn is +z),
## about `step` metres apart.
static func arc(cx: float, cz: float, r: float, a: float, b: float, step := 1.6) -> Array:
	var n := maxi(2, int(absf(b - a) * r / step))
	var out := []
	for i in n + 1:
		var w := lerpf(a, b, float(i) / n)
		out.append(Vector3(cx + cos(w) * r, 0, cz + sin(w) * r))
	return out


## A five-pointed star standing at `centre`, facing `turn`'s +z.
static func star(k: TownKit, centre: Vector3, turn: Basis, r: float, col: Color, kind := TownKit.GOLD, points := 5) -> void:
	k.of(kind, func() -> void:
		for i in points * 2:
			var a := PI * 0.5 + PI * i / points
			var b := PI * 0.5 + PI * (i + 1) / points
			var ra := r if i % 2 == 0 else r * 0.44
			var rb := r * 0.44 if i % 2 == 0 else r
			k.tri(centre + turn * Vector3(0, 0, r * 0.18), centre + turn * Vector3(cos(b) * rb, sin(b) * rb, 0), centre + turn * Vector3(cos(a) * ra, sin(a) * ra, 0), col.lightened(0.15), col, col))


## The outline of a heart `size` high, its point at y 0, from the point round and back.
static func heart_line(size: float, steps := 24) -> Array:
	var out := []
	for i in steps + 1:
		var a := PI + TAU * i / steps
		var x := 16.0 * pow(sin(a), 3.0)
		var y := 13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a)
		out.append(Vector3(x, y + 17.0, 0) * size / 29.0)
	return out


## A ladder from `foot` to `top`.
static func ladder(k: TownKit, foot: Vector3, top: Vector3, wide := 0.5, col := TownKit.TIMBER, rope := false) -> void:
	var ahead := (top - foot).normalized()
	var side := ahead.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var thick := 0.022 if rope else 0.045
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-0.5, 0.5]:
			k.post(foot + side * s * wide, top + side * s * wide * (1.0 if rope else 0.75), thick, thick, col.darkened(0.15), 4)
		var n := int(foot.distance_to(top) / 0.42)
		for i in range(1, n):
			var p := foot.lerp(top, float(i) / n)
			k.box(p, Vector3(wide, 0.05, 0.07), col.lightened(0.1), Basis(side, Vector3.UP, side.cross(Vector3.UP)), 0.0))


## A round basket heaped with fruit (or flowers) of `cols`.
static func basket(k: TownKit, foot: Vector3, r: float, cols: Array, weave := Color("c99a5c")) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(foot, [[r * 0.72, 0.0], [r * 0.95, r * 0.8], [r * 1.06, r * 0.86], [r * 0.9, r * 0.8]], weave.darkened(0.2), 8, weave.lightened(0.1), false, Basis.IDENTITY, Vector2(7.0, 0.3))
		for i in 6:
			var a := i * 1.257
			var out := 0.0 if i == 0 else r * 0.52
			k.ball(foot + Vector3(cos(a) * out, r * (1.12 if i == 0 else 0.86), sin(a) * out), Vector3.ONE * r * 0.68, (cols[i % cols.size()] as Color).lightened(0.12), cols[i % cols.size()], 5, 4))


## A board with a name on it: planks in a gold frame, its middle at `centre`.
static func board(k: TownKit, centre: Vector3, turn: Basis, w: float, h: float, col := TownKit.TIMBER, trim := TownKit.TRIM_GOLD) -> void:
	k.of(TownKit.PAINT, func() -> void: k.box(centre, Vector3(w, h, 0.12), col, turn, 0.1))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.box(centre + turn * Vector3(0, s * h * 0.5, 0.02), Vector3(w + 0.16, 0.09, 0.17), trim, turn, 0.0)
			k.box(centre + turn * Vector3(s * w * 0.5, 0, 0.02), Vector3(0.09, h, 0.17), trim, turn, 0.0)
			k.ball(centre + turn * Vector3(s * (w * 0.5 + 0.12), 0, 0), Vector3(0.24, 0.34, 0.24), trim, Color(0, 0, 0, 0), 6, 4))


## A rose bush climbing through `points`: clouds of leaves with blossoms on the side `out`.
static func roses(k: TownKit, points: Array, size: float, cols: Array, out := Vector3(0, 0, 1), each := 3) -> void:
	var i := 0
	for p: Vector3 in points:
		var s := size * (0.85 + 0.3 * absf(sin(i * 2.3)))
		k.foliage(p, Vector3(s, s * 0.9, s), LEAF, LEAF_LOW, 3.0, i * 1.7, 7, 4)
		for j in each:
			var a := i * 1.3 + TAU * j / each
			var side := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
			var d := (out * 0.8 + (side * cos(a) + side.cross(out) * sin(a)) * 0.75).normalized()
			bloom(k, p + d * s * 0.46, s * 0.21, cols[(i + j) % cols.size()], d)
		i += 1


## A blossom of five round petals looking along `out`, with a bud in its heart.
static func bloom(k: TownKit, centre: Vector3, r: float, col: Color, out := Vector3.UP, kind := TownKit.PAINT) -> void:
	var turn := Basis(Quaternion(Vector3.UP, out)) if out.dot(Vector3.UP) > -0.99 else Basis(Vector3.RIGHT, PI)
	var was := k.kind
	k.kind = kind
	var spin := centre.x * 7.0 + centre.y * 5.0
	var hub := k._p(centre + turn * Vector3(0, r * 0.05, 0), out, col.darkened(0.22))
	for i in 10:
		var a := spin + TAU * i / 10.0
		var d := Vector3(cos(a), 0, sin(a))
		var far := 1.0 if i % 2 else 0.72
		k._p(centre + turn * (d * r * far + Vector3(0, r * (0.32 if i % 2 else 0.2), 0)), out + turn * d * 0.35, col.lightened(0.30) if i % 2 else col)
	var bud := k._p(centre + turn * Vector3(0, r * 0.5, 0), out, col.lightened(0.35))
	for i in 4:
		var a := spin + TAU * i / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		k._p(centre + turn * (d * r * 0.42 + Vector3(0, r * 0.22, 0)), out + turn * d, col.darkened(0.06))
	for i in 10:
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 1 + (i + 1) % 10]))
	for i in 4:
		k.ix.append_array(PackedInt32Array([bud, bud + 1 + i, bud + 1 + (i + 1) % 4]))
	k.kind = was


## A tuft of `n` meadow flowers on thin stems, `h` high.
static func tuft(k: TownKit, foot: Vector3, spread: float, cols: Array, n := 6, h := 0.5, seed_value := 0) -> void:
	for i in n:
		var a := i * 2.4 + seed_value
		var out := Vector3(cos(a), 0, sin(a))
		var top := foot + out * spread * sqrt((i + 0.5) / n) + Vector3(0, h * (0.75 + 0.35 * sin(a * 5.0)), 0)
		var side := Vector3(-out.z, 0, out.x) * 0.035
		var low := foot + out * spread * 0.7 * sqrt((i + 0.5) / n)
		k.of(TownKit.PAINT, func() -> void:
			k.tri(low - side, top, low + side, LEAF_LOW, LEAF, LEAF_LOW)
			k.tri(low, low + out * 0.16 + Vector3(0, h * 0.45, 0) + side, low + out * 0.05 + side * 2.0, LEAF_LOW, LEAF, LEAF_LOW))
		bloom(k, top, 0.15 + 0.04 * cos(a * 3.0), cols[i % cols.size()], (Vector3.UP + out * 0.4).normalized())


## A floor of planks `sx` by `sz` on the ground, the planks lying along x.
static func deck(k: TownKit, centre: Vector3, sx: float, sz: float, col: Color) -> void:
	k.of(TownKit.WOOD, func() -> void:
		var h := Vector3(sx, 0, sz) * 0.5
		var base := k.v.size()
		for z: float in [-1.0, 1.0]:
			for x: float in [-1.0, 1.0]:
				k._p(centre + Vector3(x * h.x, 0, z * h.z), Vector3.UP, col, Vector2((z * h.z + h.z) / 0.42, x * h.x))
		k._face(base, base + 1, base + 3, base + 2))


## A thick rope hanging from a to b.
static func rope(k: TownKit, a: Vector3, b: Vector3, sag := 0.4, r := 0.045, col := Color("e6cf9a")) -> void:
	var pts := []
	var rad := []
	for i in 6:
		var w := i / 5.0
		pts.append(a.lerp(b, w) - Vector3(0, sag * 4.0 * w * (1.0 - w), 0))
		rad.append(r)
	k.of(TownKit.PAINT, func() -> void: k.tube(pts, rad, col, 4, Color(0, 0, 0, 0), 3.0, 0.35))


## A pennant or ribbon flying from `from` along `flow`, `wide` at its root.
static func ribbon(k: TownKit, from: Vector3, flow: Vector3, wide: float, col: Color, tip: Color, loose := 3.0) -> void:
	var rings := []
	for i in 7:
		var w := i / 6.0
		var p := from + flow * w + Vector3(0, 0.22 * sin(w * 7.0) * flow.length() * 0.12, 0) + flow.cross(Vector3.UP).normalized() * sin(w * 6.0) * 0.18 * w * flow.length() * 0.3
		var half := Vector3(0, wide * 0.5 * (1.0 - 0.75 * w), 0)
		rings.append([p + half, p - half])
	k.of(TownKit.PAINT, func() -> void:
		skin(k, rings, func(r: int, _i: int) -> Color: return col.lerp(tip, r / 6.0), Callable(), flow.cross(Vector3.UP), func(r: int, _i: int) -> float: return loose * r / 6.0))
