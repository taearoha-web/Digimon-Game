extends RefCounted
## The special stages' decorations (MapDecor): the garden coliseum (arena), the star summit
## (tower), the ranked coliseum (pvp), the blood temple (raid), the dragon's tomb (dungeon),
## the eclipse court and the celestial court (story) and the maze's temple gardens. Their
## inlaid floors are SpecialStageArt.floor_disc. The fighting floor stays open: everything
## tall stands past the rim, only kerbs, flowers and candles come near it. The stages' light
## is strongly coloured, so the stones are toned against it.

const MASONRY := SurfaceKit.KIND_MASONRY
const PLAIN := SurfaceKit.KIND_NONE


static func build(k: DecorKit) -> void:
	match k.zone_id:
		&"arena": await _arena(k)
		&"tower": await _tower(k)
		&"pvp": await _pvp(k)
		&"raid": await _raid(k)
		&"dungeon": await _tomb(k)
		&"story":
			if bool(k.data.get("ascend_trial", false)):
				await _trial(k)
			else:
				await _throne(k)
		&"maze": await _maze(k)


# --- Pieces -------------------------------------------------------------------------

static func _bx(b: DecorKit.Brush, pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO, kind := MASONRY) -> void:
	b.add(JapanKit.arrays("box"), JapanKit.place(pos, size, rot), color, false, Callable(), kind)


static func _cy(b: DecorKit.Brush, pos: Vector3, r: float, h: float, color: Color, sides := 8, rot := Vector3.ZERO, kind := MASONRY) -> void:
	b.add(JapanKit.arrays("cyl%d" % sides), JapanKit.place(pos, Vector3(r * 2.0, h, r * 2.0), rot), color, false, Callable(), kind)


static func _tp(b: DecorKit.Brush, pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO, kind := MASONRY) -> void:
	b.shape("taper", pos, size, color, rot, false, kind)


## Draws `what` with the brush moved to `pos`, turned by `yaw` and scaled.
static func _sub(b: DecorKit.Brush, pos: Vector3, yaw: float, s: float, what: Callable) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), pos)
	what.call()
	b.xform = was


## A profile of points (radius, height) swept round the origin from angle a0 to a1: stands,
## kerbs, bowls, domes. A face looks to the left of the profile's direction: upwards when it
## runs outwards, inwards when it climbs, outwards when it falls.
static func _sweep(b: DecorKit.Brush, prof: Array, a0: float, a1: float, steps: int, color: Color, kind := MASONRY, glow := false) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in steps:
		var a := lerpf(a0, a1, float(i) / steps)
		var c := lerpf(a0, a1, float(i + 1) / steps)
		var da := Vector3(cos(a), 0, sin(a))
		var dc := Vector3(cos(c), 0, sin(c))
		var dm := (da + dc).normalized()
		for j in prof.size() - 1:
			var p: Vector2 = prof[j]
			var q: Vector2 = prof[j + 1]
			var along := (q - p).normalized()
			var normal := dm * -along.y + Vector3.UP * along.x
			var at := v.size()
			var p0 := da * p.x + Vector3.UP * p.y
			var p1 := dc * p.x + Vector3.UP * p.y
			var q0 := da * q.x + Vector3.UP * q.y
			var q1 := dc * q.x + Vector3.UP * q.y
			for one in [p0, p1, q1, q0]:
				v.append(one)
				n.append(normal)
			var flat := (p1 - p0).cross(q1 - p0) if p.x > 0.01 else (q1 - p0).cross(q0 - p0)
			if flat.dot(normal) > 0.0:
				idx.append_array([at, at + 2, at + 1, at, at + 3, at + 2])
			else:
				idx.append_array([at, at + 1, at + 2, at, at + 2, at + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	b.add(arr, Transform3D.IDENTITY, color, glow, Callable(), kind)


## A turned piece (top to bottom) standing at `at`.
static func _lathe(b: DecorKit.Brush, at: Vector3, prof: Array, color: Color, sides := 10, kind := MASONRY, glow := false) -> void:
	_sub(b, at, 0.0, 1.0, func() -> void: _sweep(b, prof, 0.0, TAU, sides, color, kind, glow))


static func _column(b: DecorKit.Brush, at: Vector3, r: float, h: float, stone: Color, trim: Color, sides := 8) -> void:
	_bx(b, at + Vector3(0, r * 0.35, 0), Vector3(r * 3.0, r * 0.7, r * 3.0), stone.darkened(0.12))
	_cy(b, at + Vector3(0, r * 0.95, 0), r * 1.25, r * 0.5, trim, sides)
	_cy(b, at + Vector3(0, h * 0.5, 0), r, h - r, stone, sides)
	_cy(b, at + Vector3(0, h * 0.80, 0), r * 1.1, r * 0.35, trim, sides)
	_cy(b, at + Vector3(0, h - r * 0.45, 0), r * 1.3, r * 0.5, trim, sides)
	_bx(b, at + Vector3(0, h, 0), Vector3(r * 3.0, r * 0.55, r * 3.0), stone.lightened(0.10))


## A hanging banner: rod at `top`, cloth with a pointed tail and a lozenge.
static func _banner(b: DecorKit.Brush, top: Vector3, w: float, h: float, cloth: Color, trim: Color) -> void:
	_bx(b, top, Vector3(w * 1.25, 0.16, 0.16), trim, Vector3.ZERO, PLAIN)
	var loose := JapanKit.hanging_weight(top.y, h * 1.4)
	b.cloth(top - Vector3(0, h * 0.5, 0), Vector3(w, h, 0.05), cloth, loose)
	b.cloth(top - Vector3(0, h, 0), Vector3(w * 0.707, w * 0.707, 0.045), cloth, loose, Vector3(0, 0, 45))
	b.cloth(top + Vector3(0, -h * 0.5, 0.05), Vector3(w * 0.42, w * 0.42, 0.04), trim, loose, Vector3(0, 0, 45))
	b.cloth(top + Vector3(0, -0.28, 0.04), Vector3(w, 0.22, 0.04), trim, loose)


static func _flame(b: DecorKit.Brush, at: Vector3, s: float, hot: Color, core: Color) -> void:
	b.crystal(at, 0.42 * s, 1.7 * s, Color(hot, 0.5), Vector3(0, 20, 6), true)
	b.crystal(at + Vector3(0.24, 0, 0.1) * s, 0.26 * s, 1.1 * s, Color(hot, 0.4), Vector3(8, 0, -16), true)
	b.crystal(at + Vector3(-0.05, 0.02, 0.22) * s, 0.24 * s, 1.0 * s, Color(core, 0.6), Vector3(10, 0, 4), true)


static func _brazier(b: DecorKit.Brush, at: Vector3, s: float, stone: Color, metal: Color, hot: Color, core: Color) -> void:
	_lathe(b, at, [Vector2(0.02, 1.25) * s, Vector2(0.85, 1.35) * s, Vector2(1.05, 1.5) * s, Vector2(1.12, 1.4) * s, Vector2(0.55, 0.85) * s, Vector2(0.25, 0.7) * s, Vector2(0.28, 0.3) * s, Vector2(0.7, 0.0)], metal, 8, PLAIN)
	_cy(b, at + Vector3(0, 0.1 * s, 0), 0.8 * s, 0.2 * s, stone, 8)
	_flame(b, at + Vector3(0, 1.25 * s, 0), s, hot, core)


## A chain sagging from one point to another: flat links turned by turns.
static func _chain(b: DecorKit.Brush, from: Vector3, to: Vector3, sag: float, links: int, size: float, color: Color) -> void:
	for i in links:
		var t := (float(i) + 0.5) / links
		var at := from.lerp(to, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var ahead := (to - from) - Vector3(0, sag * 4.0 * (1.0 - 2.0 * t), 0)
		var turn := Basis.looking_at(ahead.normalized(), Vector3.UP if absf(ahead.normalized().y) < 0.95 else Vector3.RIGHT)
		var long := ahead.length() / links * 1.25
		var one := Vector3(size, size * 0.34, long) if i % 2 == 0 else Vector3(size * 0.34, size, long)
		b.add(JapanKit.arrays("box"), Transform3D(turn * Basis.from_scale(one), at), color, false, Callable(), PLAIN)


## A stone warrior ten units tall, looking along +z. Pose 0 rests both hands on a planted
## sword, 1 raises the sword to the sky with a shield on the other arm, 2 holds a spear.
static func _warrior(b: DecorKit.Brush, stone: Color, dark: Color, metal: Color, pose := 0) -> void:
	for s in [-1.0, 1.0]:
		_bx(b, Vector3(0.95 * s, 0.4, 0.35), Vector3(1.2, 0.8, 2.0), dark)
		_cy(b, Vector3(0.95 * s, 2.0, 0), 0.62, 3.0, stone, 6)
		_bx(b, Vector3(0.95 * s, 2.7, 0.45), Vector3(0.9, 0.9, 0.5), metal, Vector3(0, 0, 45), PLAIN)
		b.ball(Vector3(2.15 * s, 7.75, 0), Vector3(2.0, 1.6, 2.1), metal)
		b.ball(Vector3(2.35 * s, 7.35, 0), Vector3(1.6, 1.5, 1.7), dark)
	_tp(b, Vector3(0, 4.2, 0), Vector3(5.2, 2.8, 4.0), stone)
	_cy(b, Vector3(0, 5.35, 0), 1.35, 0.5, metal, 6, Vector3.ZERO, PLAIN)
	_tp(b, Vector3(0, 6.7, 0), Vector3(5.2, 3.0, 3.4), stone.lightened(0.05), Vector3(180, 30, 0))
	_bx(b, Vector3(0, 6.9, 1.12), Vector3(1.1, 1.1, 0.3), metal, Vector3(0, 0, 45), PLAIN)
	b.ball(Vector3(0, 9.2, 0.05), Vector3(1.7, 2.1, 1.8), stone)
	b.shape("dome", Vector3(0, 9.35, -0.05), Vector3(2.0, 1.5, 2.1), dark, Vector3.ZERO)
	_bx(b, Vector3(0, 9.4, 1.0), Vector3(0.28, 1.0, 0.16), metal, Vector3.ZERO, PLAIN)
	b.limb([Vector3(0, 10.0, 0.9), Vector3(0, 11.2, 0.1), Vector3(0, 10.6, -1.2), Vector3(0, 9.2, -1.7)], 0.16, 0.42, metal)
	# The cloak.
	_tp(b, Vector3(0, 4.6, -1.35), Vector3(7.4, 7.0, 1.5), dark, Vector3(4, 0, 0), PLAIN)
	if pose == 0:
		for s in [-1.0, 1.0]:
			b.limb([Vector3(2.3 * s, 7.4, 0), Vector3(2.2 * s, 5.9, 1.2), Vector3(0.2 * s, 5.5, 2.3)], 0.62, 0.45, stone, false, 6, MASONRY)
		_sword(b, Vector3(0, 5.9, 2.3), 5.7, metal, stone.lightened(0.2), 180.0)
	elif pose == 1:
		b.limb([Vector3(2.3, 7.5, 0), Vector3(3.9, 8.6, 0.6), Vector3(3.5, 10.8, 0.9)], 0.65, 0.45, stone, false, 6, MASONRY)
		_sword(b, Vector3(3.5, 10.7, 0.9), 6.4, metal, stone.lightened(0.25), 0.0)
		b.limb([Vector3(-2.3, 7.4, 0), Vector3(-3.0, 5.7, 0.8), Vector3(-2.4, 5.0, 2.0)], 0.62, 0.45, stone, false, 6, MASONRY)
		_shield(b, Vector3(-2.5, 4.6, 2.5), 2.0, dark, metal)
	else:
		b.limb([Vector3(2.3, 7.4, 0), Vector3(3.3, 6.2, 0.9), Vector3(3.3, 6.6, 2.0)], 0.62, 0.45, stone, false, 6, MASONRY)
		_cy(b, Vector3(3.3, 6.0, 2.1), 0.17, 12.0, dark, 5)
		b.crystal(Vector3(3.3, 11.8, 2.1), 0.5, 2.6, metal)
		b.limb([Vector3(-2.3, 7.4, 0), Vector3(-2.9, 5.7, 0.4), Vector3(-2.2, 4.9, 1.6)], 0.62, 0.45, stone, false, 6, MASONRY)
		_shield(b, Vector3(-2.4, 4.4, 2.1), 1.9, dark, metal)


static func _shield(b: DecorKit.Brush, at: Vector3, s: float, dark: Color, metal: Color) -> void:
	_cy(b, at, s, 0.3, metal, 12, Vector3(90, 0, 0), PLAIN)
	_cy(b, at + Vector3(0, 0, 0.06), s * 0.84, 0.32, dark, 12, Vector3(90, 0, 0), PLAIN)
	for i in 4:
		b.leaf(at + Vector3(0, 0, 0.24), s * 0.5, s * 0.75, metal, _petal_turn(i * 90.0))
	b.ball(at + Vector3(0, 0, 0.25), Vector3.ONE * s * 0.45, metal)


## A sword whose grip is at `hand`; `turn` 0 points it up, 180 down.
static func _sword(b: DecorKit.Brush, hand: Vector3, long: float, metal: Color, blade: Color, turn: float) -> void:
	var up := 1.0 if turn < 90.0 else -1.0
	_bx(b, hand + Vector3(0, up * 0.65, 0), Vector3(2.0, 0.36, 0.5), metal, Vector3.ZERO, PLAIN)
	_cy(b, hand, 0.2, 1.2, metal.darkened(0.3), 6, Vector3.ZERO, PLAIN)
	b.ball(hand - Vector3(0, up * 0.75, 0), Vector3.ONE * 0.6, metal)
	b.shape("crystal", hand + Vector3(0, up * (0.7 + long * 0.5), 0), Vector3(1.0, long, 0.34), blade, Vector3(0, 0, 0.0 if up > 0.0 else 180.0))


## A round fountain, `s` metres to its rim: basin, stem and bowls, falling water.
static func _fountain(b: DecorKit.Brush, s: float, stone: Color, metal: Color, water: Color) -> void:
	_lathe(b, Vector3.ZERO, [Vector2(0.84 * s, 0.35), Vector2(0.86 * s, 0.95), Vector2(1.0 * s, 0.95), Vector2(1.03 * s, 0.75), Vector2(0.95 * s, 0.2), Vector2(1.08 * s, 0.0)], stone, 14)
	_sweep(b, [Vector2(0.01, 0.62), Vector2(0.86 * s, 0.62)], 0.0, TAU, 14, water, PLAIN)
	_lathe(b, Vector3.ZERO, [Vector2(0.02, 2.5), Vector2(0.44 * s, 2.7), Vector2(0.48 * s, 2.55), Vector2(0.16 * s, 1.9), Vector2(0.11 * s, 1.2), Vector2(0.2 * s, 0.5)], stone.lightened(0.05), 10)
	_lathe(b, Vector3(0, 2.4, 0), [Vector2(0.02, 1.7), Vector2(0.24 * s, 1.85), Vector2(0.26 * s, 1.72), Vector2(0.09 * s, 1.2), Vector2(0.07 * s, 0.0)], metal, 8, PLAIN)
	b.crystal(Vector3(0, 4.2, 0), 0.10 * s, 0.4 * s, metal)
	for i in 6:
		var a := TAU * i / 6.0
		var o := Vector3(cos(a), 0, sin(a))
		b.flow([o * 0.46 * s + Vector3(0, 2.66, 0), o * 0.58 * s + Vector3(0, 2.3, 0), o * 0.66 * s + Vector3(0, 0.65, 0)], 0.20 * s, water.lightened(0.25), 0.5, Vector3(-o.z, 0, o.x))


## A triumphal gate looking along +z: two towers, an arch, a golden lattice and a crown.
static func _great_gate(b: DecorKit.Brush, stone: Color, trim: Color, metal: Color, cloth: Color, lit: Color) -> void:
	for s in [-1.0, 1.0]:
		var x: float = 7.4 * s
		_bx(b, Vector3(x, 0.7, 0), Vector3(6.4, 1.4, 6.4), stone.darkened(0.15))
		_bx(b, Vector3(x, 7.0, 0), Vector3(5.0, 12.0, 5.0), stone)
		_bx(b, Vector3(x, 1.8, 0), Vector3(5.6, 0.8, 5.6), trim)
		_bx(b, Vector3(x, 10.6, 0), Vector3(5.5, 0.5, 5.5), metal, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(x, 13.3, 0), Vector3(6.4, 0.9, 6.4), trim)
		_bx(b, Vector3(x, 14.6, 0), Vector3(4.2, 2.0, 4.2), stone)
		_lathe(b, Vector3(x, 15.6, 0), [Vector2(0.0, 5.0), Vector2(0.25, 3.8), Vector2(1.7, 2.6), Vector2(2.5, 1.0), Vector2(2.2, 0.0)], metal, 10, PLAIN)
		for z in [2.65]:
			for e in [-1.0, 1.0]:
				_cy(b, Vector3(x + 2.1 * e, 6.6, z), 0.42, 8.8, trim, 8)
		_banner(b, Vector3(x, 10.0, 2.95), 2.6, 5.6, cloth, metal)
	# The arch: wedge stones round an opening, the wall over it and its cornice.
	for i in 9:
		var a := PI * float(i) / 8.0
		_bx(b, Vector3(cos(a) * 4.6, 6.2 + sin(a) * 4.6, 0), Vector3(1.5, 2.05, 4.2), trim if i % 2 else stone.lightened(0.08), Vector3(0, 0, rad_to_deg(a) - 90.0))
	for s in [-1.0, 1.0]:
		_bx(b, Vector3(4.4 * s, 3.2, 0), Vector3(1.3, 6.2, 4.0), trim)
	_bx(b, Vector3(0, 12.6, 0), Vector3(10.0, 2.0, 3.8), stone)
	_bx(b, Vector3(0, 13.9, 0), Vector3(11.0, 0.7, 4.8), metal, Vector3.ZERO, PLAIN)
	_tp(b, Vector3(0, 15.4, 0), Vector3(12.0, 2.6, 4.0), stone, Vector3(0, 0, 0))
	# A sunburst for a crown.
	for i in 9:
		var a := deg_to_rad(-20.0 + 27.5 * i)
		b.crystal(Vector3(cos(a) * 1.6, 17.6 + sin(a) * 1.6, 0.4), 0.28, 2.6 if i % 2 else 3.6, metal, Vector3(0, 0, rad_to_deg(a) - 90.0))
	b.ball(Vector3(0, 17.6, 0.5), Vector3(3.0, 3.0, 1.2), Color(lit, 0.85), true)
	# The gate leaf: a lattice.
	for i in 7:
		_bx(b, Vector3(-3.6 + 1.2 * i, 5.0, -0.6), Vector3(0.18, 10.0 - absf(i - 3.0) * 0.9, 0.18), metal, Vector3.ZERO, PLAIN)
	for i in 3:
		_bx(b, Vector3(0, 1.6 + 2.6 * i, -0.55), Vector3(7.8, 0.22, 0.14), metal, Vector3.ZERO, PLAIN)


## Where `r` metres out at angle `a` is, and the turn whose +z looks at the middle.
static func _spot(a: float, r: float, y := 0.0) -> Vector3:
	return Vector3(cos(a) * r, y, sin(a) * r)


static func _inward(a: float) -> float:
	return -a - PI * 0.5


## Places round a ring, `jitter` metres loose, away from the gaps [angle, half width].
static func _ring(k: DecorKit, count: int, r: float, jitter: float, s0: float, s1: float, gaps: Array = [], turn := INF) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for i in count:
		var a := TAU * (float(i) + k.rng.randf_range(-0.3, 0.3) * signf(jitter)) / count
		var skip := false
		for g in gaps:
			if absf(angle_difference(a, float(g[0]))) < float(g[1]):
				skip = true
		var yaw := k.rng.randf() * TAU if turn == INF else _inward(a) + turn
		var s := k.rng.randf_range(s0, s1)
		var at := _spot(a, r + k.rng.randf_range(-jitter, jitter))
		if not skip:
			out.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), at))
	return out


## A tall piece near the rim: the camera (15 m behind the hero, turned any way) can come right
## behind it when the hero fights at the edge, so it fades out while it stands in between.
## Only for compact pieces, for the camera goes by the box round the whole mesh.
static func _fades(node: MeshInstance3D) -> void:
	if node != null:
		node.add_to_group(ThirdPersonCamera.FADE_GROUP)


## One mesh set down at each of `at`, every copy fading on its own (see [method _fades]).
static func _fading(k: DecorKit, label: String, draw: Callable, at: Array[Transform3D]) -> void:
	var first: MeshInstance3D = null
	for i in at.size():
		var node := first
		if first == null:
			first = k.site(label, Vector3.ZERO, 0.0, draw, 0.0)
			node = first
		else:
			node = first.duplicate() as MeshInstance3D
			node.name = "%s%d" % [label, i]
			k.root.add_child(node)
		node.transform = at[i]
		_fades(node)


## The zone's own coves, trees and rocks keep off the ring the stage builds on.
static func _claim_rim(k: DecorKit, from := 42.0, to := 78.0) -> void:
	for i in 40:
		var at := _spot(TAU * i / 40.0, (from + to) * 0.5)
		k.claim(at.x, at.z, (to - from) * 0.5)


static func _flower_clump(b: DecorKit.Brush, green: Color) -> void:
	for i in 6:
		b.leaf(Vector3.ZERO, 0.22, 0.75, green, Vector3(-32.0 - 9.0 * (i % 3), i * 60.0 + 12.0, 0))
	for i in 4:
		var a := i * 1.7
		var at := Vector3(cos(a) * 0.28, 0.42 + 0.12 * (i % 3), sin(a) * 0.28)
		for j in 5:
			b.leaf(at, 0.17, 0.24, Color.WHITE, Vector3(-22, j * 72.0 + i * 20.0, 0))


# --- Arena: the garden coliseum -------------------------------------------------------

static func _arena(k: DecorKit) -> void:
	var stone := Color("d0b98f")
	var dark := Color("9c8769")
	var gold := Color("d9a637")
	var green := Color("5d8a45")
	var blue := Color("3f6fae")
	_claim_rim(k)
	# Four wings of stands: a parapet, five seats, clipped hedges, a wall of pilasters.
	for q in 4:
		var mid := PI * 0.25 + PI * 0.5 * q
		var a0 := mid - 0.44
		var a1 := mid + 0.44
		k.site("GardenStands%d" % q, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			_sweep(b, [Vector2(57.0, 0), Vector2(57.0, 1.9), Vector2(56.7, 1.9), Vector2(56.7, 2.35), Vector2(58.0, 2.35), Vector2(58.0, 1.9)], a0, a1, 10, stone)
			for i in 5:
				var r := 58.0 + 2.6 * i
				var y := 1.9 + 1.55 * i
				_sweep(b, [Vector2(r, y - 1.55), Vector2(r, y), Vector2(r + 2.6, y)], a0, a1, 10, stone.darkened(0.05) if i % 2 == 0 else dark.lightened(0.18))
				if i in [1, 3]:
					_sweep(b, [Vector2(r + 1.5, y), Vector2(r + 1.4, y + 0.95), Vector2(r + 2.3, y + 1.05), Vector2(r + 2.4, y)], a0 + 0.02, a1 - 0.02, 14, green.darkened(0.06 * (i % 2)), PLAIN)
			_sweep(b, [Vector2(71.0, 8.0), Vector2(71.0, 13.2), Vector2(70.5, 13.2), Vector2(70.5, 14.0), Vector2(72.6, 14.0), Vector2(72.6, 0)], a0, a1, 10, stone)
			_sweep(b, [Vector2(70.42, 13.25), Vector2(70.42, 13.6), Vector2(70.6, 13.6)], a0, a1, 10, gold, PLAIN)
			# Stairs between the seats, pilasters and banners on the wall.
			for i in 3:
				var a := lerpf(a0, a1, (i + 0.5) / 3.0)
				_sub(b, _spot(a, 64.0), _inward(a), 1.0, func() -> void:
					for s in 9:
						_bx(b, Vector3(0, 0.55 + 0.80 * s, 5.4 - 1.42 * s), Vector3(1.9, 1.5, 1.46), stone.lightened(0.08))
					_banner(b, Vector3(0, 12.8, -6.6), 2.6, 3.6, blue if (i + q) % 2 else Color("b8503e"), gold))
			for i in 7:
				var a := lerpf(a0, a1, (i + 0.5) / 7.0)
				_sub(b, _spot(a, 70.8), _inward(a), 1.0, func() -> void:
					_bx(b, Vector3(0, 10.6, 0), Vector3(1.0, 5.2, 0.7), stone.lightened(0.06))
					for n in [-1.9, 1.9]:
						_bx(b, Vector3(n, 9.7, 0.02), Vector3(1.5, 3.0, 0.3), Color("6e7f8c"), Vector3.ZERO, PLAIN)
						_cy(b, Vector3(n, 11.2, 0.02), 0.75, 0.3, Color("6e7f8c"), 8, Vector3(90, 0, 0), PLAIN)
					_lathe(b, Vector3(0, 14.0, -0.9), [Vector2(0.02, 1.7), Vector2(0.55, 1.35), Vector2(0.75, 0.8), Vector2(0.3, 0.25), Vector2(0.5, 0.0)], gold, 6, PLAIN))
			# The ends: stepped piers with flower urns.
			for e in [a0 - 0.028, a1 + 0.028]:
				_sub(b, _spot(e, 64.6), _inward(e), 1.0, func() -> void:
					_bx(b, Vector3(0, 1.7, 5.6), Vector3(3.4, 3.4, 5.2), stone)
					_bx(b, Vector3(0, 3.6, 5.6), Vector3(3.9, 0.5, 5.7), dark.lightened(0.1))
					_bx(b, Vector3(0, 3.6, 0.6), Vector3(3.4, 7.2, 5.0), stone)
					_bx(b, Vector3(0, 7.4, 0.6), Vector3(3.9, 0.5, 5.4), dark.lightened(0.1))
					_bx(b, Vector3(0, 7.0, -4.8), Vector3(3.6, 14.0, 6.0), stone.darkened(0.03))
					_bx(b, Vector3(0, 14.3, -4.8), Vector3(4.4, 0.7, 6.8), gold, Vector3.ZERO, PLAIN)
					_lathe(b, Vector3(0, 3.85, 6.2), [Vector2(0.02, 1.3), Vector2(1.1, 1.5), Vector2(1.2, 1.35), Vector2(0.45, 0.4), Vector2(0.7, 0.0)], stone.lightened(0.1), 8)
					b.ball(Vector3(0, 5.6, 6.2), Vector3(2.4, 1.6, 2.4), green)
					b.shape("dome", Vector3(0, 14.6, -4.8), Vector3(3.0, 2.4, 3.0), gold)),
			0.0)
		await k.pace()
	# The champion of the garden, over a cascade.
	k.site("ChampionStatue", Vector3(0, 0, -72.0), 0.0, func(b: DecorKit.Brush) -> void:
		for i in 3:
			_lathe(b, Vector3.ZERO, [Vector2(0.02, 1.4 + 1.8 * i), Vector2(9.4 - 2.0 * i, 1.4 + 1.8 * i), Vector2(9.4 - 2.0 * i, 1.0 + 1.8 * i), Vector2(9.0 - 2.0 * i, 0.9 + 1.8 * i), Vector2(9.0 - 2.0 * i, 0.0)], stone if i % 2 == 0 else dark.lightened(0.12), 12)
		_bx(b, Vector3(0, 6.6, 0), Vector3(7.4, 3.6, 6.4), stone)
		_bx(b, Vector3(0, 8.5, 0), Vector3(8.2, 0.6, 7.2), gold, Vector3.ZERO, PLAIN)
		_sub(b, Vector3(0, 8.8, 0), 0.0, 1.9, func() -> void: _warrior(b, Color("e6dfd0"), Color("b0a48e"), gold, 1))
		# The cascade down the steps into a pool.
		b.flow([Vector3(0, 5.2, 5.0), Vector3(0, 5.0, 5.6), Vector3(0, 3.3, 5.8), Vector3(0, 3.2, 7.3), Vector3(0, 1.5, 7.6), Vector3(0, 1.4, 9.2), Vector3(0, 0.3, 9.8)], 3.4, Color("8fd0e6"), 0.45)
		_sub(b, Vector3(0, 0, 11.5), 0.0, 1.0, func() -> void:
			_sweep(b, [Vector2(4.9, 0.3), Vector2(5.0, 0.9), Vector2(5.8, 0.9), Vector2(6.0, 0.0)], -0.35, PI + 0.35, 12, stone.lightened(0.06))
			_sweep(b, [Vector2(0.02, 0.5), Vector2(5.0, 0.5)], 0.0, TAU, 14, Color("6fbcd8"), PLAIN)
			for i in 5:
				b.ball(Vector3(-3.0 + 1.5 * i, 0.55, 1.4 + (i % 2) * 1.4), Vector3(1.0, 0.12, 1.0), green)
				b.crystal(Vector3(-3.0 + 1.5 * i, 0.55, 1.4 + (i % 2) * 1.4), 0.24, 0.6, Color("f0b8cc")))
		for s in [-1.0, 1.0]:
			_brazier(b, Vector3(8.0 * s, 1.4, 5.0), 1.6, stone, gold, Color("ffb050"), Color("fff0b0")),
		0.0)
	await k.pace()
	# The golden gates east and west, and a fountain garden in the south.
	for s in [0.0, PI]:
		_fades(k.site("GoldenGate%d" % int(s), _spot(s, 64.0), _inward(s), func(b: DecorKit.Brush) -> void:
			_great_gate(b, stone, dark.lightened(0.25), gold, blue, Color("ffd980"))
			for x in [-1.0, 1.0]:
				_sub(b, Vector3(13.0 * x, 0, 4.6), 0.0, 1.0, func() -> void:
					_bx(b, Vector3(0, 0.9, 0), Vector3(3.4, 1.8, 3.4), stone)
					_bx(b, Vector3(0, 1.9, 0), Vector3(3.8, 0.3, 3.8), gold, Vector3.ZERO, PLAIN)
					_sub(b, Vector3(0, 2.0, 0), 0.0, 0.52, func() -> void: _warrior(b, Color("e6dfd0"), Color("b0a48e"), gold, 0))),
			0.0))
	_fades(k.site("FountainGarden", Vector3(0, 0, 64.0), PI, func(b: DecorKit.Brush) -> void:
		_fountain(b, 5.6, stone, gold, Color("6fbcd8"))
		for s in [-1.0, 1.0]:
			_sub(b, Vector3(13.0 * s, 0, 1.0), 0.0, 1.0, func() -> void: _fountain(b, 3.4, stone, gold, Color("6fbcd8")))
			for i in 5:
				_column(b, Vector3((3.0 + 4.0 * i) * s, 0, -7.5), 0.55, 6.4, stone, gold)
		_bx(b, Vector3(0, 6.7, -7.5), Vector3(40.0, 0.6, 1.6), stone.lightened(0.05))
		_bx(b, Vector3(0, 7.1, -7.5), Vector3(41.0, 0.24, 2.0), gold, Vector3.ZERO, PLAIN)
		for i in 9:
			b.ball(Vector3(-18.0 + 4.5 * i, 7.3, -7.5), Vector3(4.2, 1.5, 2.6), green.darkened(0.08 * (i % 2)))
			b.limb([Vector3(-18.0 + 4.5 * i, 7.0, -6.6), Vector3(-17.7 + 4.5 * i, 5.6, -6.4), Vector3(-18.1 + 4.5 * i, 4.0 + (i % 3) * 0.6, -6.5)], 0.34, 0.06, Color("e2a4bc") if i % 2 else Color("e9c9d6"), false, 5),
		0.0))
	await k.pace()
	# The kerb of the floor: a clipped hedge and stone urns, flowers all along it.
	var gaps := [[0.0, 0.10], [PI, 0.13]]
	k.site("ArenaKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for h in 2:
			var a0 := 0.10 + PI * h
			var a1 := PI - 0.13 + PI * h
			_sweep(b, [Vector2(53.7, 0), Vector2(53.7, 0.42), Vector2(54.3, 0.42), Vector2(54.3, 0.3)], a0, a1, 44, stone)
			_sweep(b, [Vector2(54.5, 0.2), Vector2(54.4, 1.0), Vector2(54.7, 1.15), Vector2(55.4, 1.15), Vector2(55.6, 0)], a0 + 0.02, a1 - 0.02, 44, green, PLAIN)
			for i in 9:
				var a := lerpf(a0, a1, float(i) / 8.0)
				_sub(b, _spot(a, 54.6), _inward(a), 1.0, func() -> void:
					_bx(b, Vector3(0, 0.6, 0), Vector3(1.5, 1.2, 1.5), stone)
					_bx(b, Vector3(0, 1.26, 0), Vector3(1.75, 0.18, 1.75), gold, Vector3.ZERO, PLAIN)
					_lathe(b, Vector3(0, 1.3, 0), [Vector2(0.02, 0.8), Vector2(0.62, 0.9), Vector2(0.68, 0.8), Vector2(0.26, 0.25), Vector2(0.4, 0.0)], stone.lightened(0.1), 7)
					b.ball(Vector3(0, 2.35, 0), Vector3(1.25, 0.9, 1.25), Color("e8b9c8") if i % 2 else Color("f0d58c"))),
		0.0)
	var petals: Array[Color] = [Color("f2c1d0"), Color("fff2c8"), Color("e9a3a0"), Color("cfd8ff")]
	var beds: Array[Transform3D] = _ring(k, k.n(120), 53.2, 0.35, 0.8, 1.3, gaps)
	# Drifts of flowers on the lawn, thick in places, bare between.
	for i in k.n(22):
		var a := k.rng.randf() * TAU
		if absf(angle_difference(a, 0.0)) < 0.2 or absf(angle_difference(a, PI)) < 0.28:
			continue
		var mid := _spot(a, k.rng.randf_range(49.0, 51.5))
		for j in 8:
			var off := Vector3(k.rng.randfn(0.0, 1.3), 0, k.rng.randfn(0.0, 1.3))
			if (mid + off).length() < 53.2:
				beds.append(k.put(mid + off, k.rng.randf_range(0.7, 1.15)))
	k.scatter("GardenFlowers", _flower_clump.bind(Color("6f9a4a")), beds, petals, 60.0, 60.0)
	# The people of the garden on the bare seats.
	var folk: Array[Transform3D] = []
	for i in k.n(170, 50):
		var a := PI * 0.25 + PI * 0.5 * (i % 4) + k.rng.randf_range(-0.40, 0.40)
		if absf(fposmod((a - PI * 0.25) + 0.44, PI * 0.5) - 0.44) < 0.40:
			var seat: int = [0, 2, 2, 4][k.rng.randi() % 4]
			folk.append(Transform3D(Basis(Vector3.UP, _inward(a)).scaled(Vector3.ONE * k.rng.randf_range(1.0, 1.25)), _spot(a, 58.9 + 2.6 * seat, 1.9 + 1.55 * seat)))
	k.scatter("GardenFolk", func(b: DecorKit.Brush) -> void:
		_sweep(b, [Vector2(0.10, 1.15), Vector2(0.34, 0.95), Vector2(0.48, 0.0)], 0.0, TAU, 6, Color.WHITE, PLAIN)
		_sweep(b, [Vector2(0.02, 1.75), Vector2(0.24, 1.62), Vector2(0.27, 1.38), Vector2(0.12, 1.12)], 0.0, TAU, 6, Color("ffdcbc"), PLAIN),
		folk, [Color("e88a78"), Color("7ea6e0"), Color("f2cf72"), Color("9cc890"), Color("e8e2d8"), Color("c69adc")], 0.0, 200.0)
	# Cypresses and round trees behind the stands, topiary by the gates.
	k.scatter("Cypress", func(b: DecorKit.Brush) -> void:
		_cy(b, Vector3(0, 0.8, 0), 0.28, 1.6, Color("7a5a40"), 5)
		b.shape("crystal", Vector3(0, 6.6, 0), Vector3(3.0, 11.0, 3.0), Color("41693c"))
		b.shape("crystal", Vector3(0.1, 5.4, 0.1), Vector3(3.5, 7.4, 3.4), Color("50793f"), Vector3(0, 30, 0)),
		_ring(k, k.n(44, 14), 76.0, 1.6, 1.1, 1.9), [], 0.0, 200.0)
	k.scatter("Topiary", func(b: DecorKit.Brush) -> void:
		_bx(b, Vector3(0, 0.45, 0), Vector3(1.5, 0.9, 1.5), stone)
		_cy(b, Vector3(0, 1.4, 0), 0.12, 1.2, Color("7a5a40"), 5)
		b.ball(Vector3(0, 2.4, 0), Vector3(1.9, 1.8, 1.9), Color("5d8a45"))
		b.ball(Vector3(0, 3.7, 0), Vector3(1.2, 1.1, 1.2), Color("6b9a4e")),
		_topiary_spots(), [], 0.0, 200.0)


static func _topiary_spots() -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for c in [0.0, PI * 0.5, PI, PI * 1.5]:
		for o in [-0.30, -0.22, 0.22, 0.30]:
			out.append(Transform3D(Basis(), _spot(c + o, 57.6)))
	return out


# --- Tower: the star summit -----------------------------------------------------------

static func _rubble(b: DecorKit.Brush, stone: Color) -> void:
	_bx(b, Vector3(0, 0, 0), Vector3(3.0, 0.7, 2.2), stone)
	_bx(b, Vector3(0.2, 0.42, 0.1), Vector3(2.5, 0.16, 1.8), stone.lightened(0.14))
	b.rock(Vector3(-0.2, -0.8, 0), Vector3(2.4, 1.6, 1.8), stone.darkened(0.2))


## A tall window of coloured light: clustered shafts, a pointed arch, leaded panes, a rose.
static func _window(b: DecorKit.Brush, stone: Color, trim: Color, metal: Color, panes: Array) -> void:
	_bx(b, Vector3(0, 0.5, 0), Vector3(11.0, 1.0, 3.2), stone.darkened(0.15))
	for s in [-1.0, 1.0]:
		_cy(b, Vector3(4.2 * s, 6.0, 0), 0.75, 11.0, stone, 6)
		_cy(b, Vector3(3.35 * s, 6.0, 0.45), 0.32, 10.6, trim, 6)
		_cy(b, Vector3(4.2 * s, 1.5, 0), 1.1, 1.0, trim, 6)
		_cy(b, Vector3(4.2 * s, 11.6, 0), 1.15, 0.7, metal, 6, Vector3.ZERO, PLAIN)
		b.limb([Vector3(4.2 * s, 11.8, 0), Vector3(3.9 * s, 14.2, 0), Vector3(2.4 * s, 16.7, 0), Vector3(0, 18.6, 0)], 0.75, 0.6, stone, false, 5, MASONRY)
		b.limb([Vector3(3.35 * s, 11.6, 0.4), Vector3(3.1 * s, 13.8, 0.4), Vector3(1.9 * s, 15.9, 0.4), Vector3(0, 17.4, 0.4)], 0.26, 0.24, metal, false, 4)
		b.crystal(Vector3(4.2 * s, 12.6, 0), 0.42, 3.0, trim)
	b.crystal(Vector3(0, 18.4, 0), 0.5, 3.2, metal)
	for x in 4:
		for y in 6:
			var c: Color = panes[(x * 2 + y * 3 + (x * y) % 3) % panes.size()]
			b.box(Vector3(-2.4 + 1.6 * x, 2.1 + 1.7 * y, 0), Vector3(1.38, 1.5, 0.12), Color(c.lightened(0.03 * y), 0.85), Vector3.ZERO, true)
	for i in 8:
		b.leaf(Vector3(0, 13.9, 0), 0.9, 2.1, Color(panes[i % panes.size()], 0.85), _petal_turn(i * 45.0), true)
	b.ring(Vector3(0, 13.9, 0), 2.25, 0.3, metal, Vector3(90, 0, 0))


## A leaf laid in the plane facing z, pointing `deg` from straight up.
static func _petal_turn(deg: float) -> Vector3:
	var q := Basis(Vector3.BACK, deg_to_rad(deg)) * Basis(Vector3.RIGHT, -PI * 0.5)
	return q.get_euler() * 180.0 / PI


## A standing ring-gate of stone `r` metres to the middle of its band, its foot at the origin.
static func _ring_gate(b: DecorKit.Brush, r: float, stone: Color, metal: Color, lit: Color) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, r, 0))
	var w := r * 0.12
	_sweep(b, [Vector2(r - w, w * 0.6), Vector2(r + w, w * 0.6), Vector2(r + w, -w * 0.6), Vector2(r - w, -w * 0.6), Vector2(r - w, w * 0.6)], 0.0, TAU, 28, stone)
	_sweep(b, [Vector2(r - w * 0.45, w * 0.68), Vector2(r + w * 0.45, w * 0.68)], 0.0, TAU, 28, metal, PLAIN)
	for i in 16:
		var a := TAU * i / 16.0
		var at := _spot(a, r, w * 0.75)
		if i % 4 == 0:
			b.shape("crystal", _spot(a, r + w * 1.7), Vector3(w * 1.0, w * 3.4, w * 1.0), metal, Vector3(90, 90 - rad_to_deg(a), 0))
		b.box(at, Vector3(w * 0.5, 0.12, w * 0.5), Color(lit, 0.6), Vector3(0, -rad_to_deg(a) + 45.0, 0), true)
	b.pool(Vector3.ZERO, r * 0.95, lit, 0.30, 24)
	b.xform = was


## A globe of coloured bands with a tilted ring.
static func _planet(b: DecorKit.Brush, at: Vector3, r: float, bands: Array, ring: Color) -> void:
	var was := b.xform
	b.xform = was * Transform3D(Basis.from_euler(Vector3(0.35, 0.0, -0.4)), at)
	var n := bands.size() * 2
	for j in n:
		var t0 := PI * j / n
		var t1 := PI * (j + 1) / n
		var tm := (t0 + t1) * 0.5
		_sweep(b, [Vector2(sin(t0) * r, cos(t0) * r), Vector2(sin(tm) * r, cos(tm) * r), Vector2(sin(t1) * r, cos(t1) * r)], 0.0, TAU, 20, bands[mini(j, n - 1 - j) if j % 2 else j / 2], PLAIN)
	if ring.a > 0.0:
		_sweep(b, [Vector2(r * 1.35, 0), Vector2(r * 1.75, 0.1)], 0.0, TAU, 32, ring, PLAIN)
		_sweep(b, [Vector2(r * 1.82, 0), Vector2(r * 2.05, 0.1)], 0.0, TAU, 32, ring.darkened(0.25), PLAIN)
	b.xform = was


## Broken stairs winding up round a leaning pillar.
static func _spiral(b: DecorKit.Brush, steps: int, r: float, stone: Color, trim: Color, metal: Color, lit: Color) -> void:
	_cy(b, Vector3(0, steps * 0.36, 0), r * 0.24, steps * 0.72, stone, 8)
	for i in 4:
		_cy(b, Vector3(0, steps * 0.72 * (i + 0.5) / 4.0, 0), r * 0.32, 0.7, trim, 8)
	for i in steps:
		if i % 13 in [9, 10]:
			continue
		var a := 0.30 * i
		_bx(b, _spot(a, r * 0.62, 0.5 + 0.76 * i), Vector3(r * 0.82, 0.5, r * 0.36), stone.lightened(0.05 + 0.05 * (i % 3)), Vector3(0, -rad_to_deg(a), 0))
		if i % 5 == 0:
			_cy(b, _spot(a, r * 0.98, 1.5 + 0.76 * i), 0.16, 1.7, metal, 5, Vector3.ZERO, PLAIN)
			b.crystal(_spot(a, r * 0.98, 2.3 + 0.76 * i), 0.28, 0.9, Color(lit, 0.6), Vector3.ZERO, true)
	_lathe(b, Vector3(0, steps * 0.72, 0), [Vector2(0.02, 0.6), Vector2(r * 0.5, 0.6), Vector2(r * 0.42, -0.4), Vector2(r * 0.24, -1.4)], trim, 8)
	b.crystal(Vector3(0, steps * 0.72 + 1.0, 0), 1.0, 4.2, Color(lit, 0.6), Vector3.ZERO, true)


static func _tower(k: DecorKit) -> void:
	var stone := Color("8f9aa0")
	var trim := Color("b9c4bd")
	var metal := Color("eef27c")
	var lit := Color("9fd8ff")
	_claim_rim(k)
	# The broken kerb, star posts and the low chains between them.
	k.site("SummitKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for i in 16:
			var a := TAU * i / 16.0
			var c := a + TAU / 16.0
			if i % 5 != 2:
				_sweep(b, [Vector2(53.8, 0), Vector2(53.8, 0.5), Vector2(55.2, 0.5), Vector2(55.4, 0.0)], a + 0.02, c - (0.02 if i % 3 else 0.12), 5, stone)
				_sweep(b, [Vector2(54.2, 0.53), Vector2(54.6, 0.53)], a + 0.03, c - (0.03 if i % 3 else 0.13), 5, metal, PLAIN)
			_sub(b, _spot(a, 54.6), _inward(a), 1.0, func() -> void:
				_bx(b, Vector3(0, 0.35, 0), Vector3(1.7, 0.7, 1.7), stone.darkened(0.1))
				_tp(b, Vector3(0, 1.5, 0), Vector3(1.6, 2.0, 1.6), trim, Vector3(0, 30, 0))
				_cy(b, Vector3(0, 2.5, 0), 0.55, 0.22, metal, 6, Vector3.ZERO, PLAIN)
				b.crystal(Vector3(0, 2.6, 0), 0.34, 1.2, Color(lit, 0.6), Vector3.ZERO, true))
			_chain(b, _spot(a, 54.6, 2.3), _spot(c, 54.6, 2.3), 1.1, 18 if k.q > 0 else 9, 0.34, metal.darkened(0.25)),
		0.0)
	await k.pace()
	# Eight great pillars with burning capitals, chained to one another.
	var tall := func(i: int) -> float: return 15.0 + 3.0 * (((i % 8) * 3) % 4)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var h: float = tall.call(i)
		_fades(k.site("SummitPillar%d" % i, _spot(a, 63.0), 0.0, func(b: DecorKit.Brush) -> void:
			_column(b, Vector3.ZERO, 1.5, h, stone, metal)
			for j in 4:
				b.crystal(_spot(a + PI * 0.5 * j + 0.78, 1.5, h + 0.2), 0.35, 2.4, metal, Vector3.ZERO)
			b.crystal(Vector3(0, h + 0.8, 0), 1.0, 4.4, Color(lit, 0.6), Vector3.ZERO, true),
			0.0))
	for i in 8:
		_fades(k.site("SummitChain%d" % i, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			var from := _spot(TAU * (i + 0.5) / 8.0, 63.0, float(tall.call(i)) * 0.9)
			var to := _spot(TAU * (i + 1.5) / 8.0, 63.0, float(tall.call(i + 1)) * 0.9)
			_chain(b, from, to, 3.4, 30 if k.q > 0 else 14, 0.7, Color("5c6470")),
			0.0))
	# Windows of coloured light between them.
	var panes := [Color("58c8dc"), Color("c86aa8"), Color("e8c060"), Color("7a78e0"), Color("4a90d8")]
	var frames: Array[Transform3D] = []
	for i in 8:
		var a := TAU * i / 8.0
		if i in [0, 4, 6]:
			continue
		frames.append(Transform3D(Basis(Vector3.UP, _inward(a)).scaled(Vector3.ONE * (1.25 if i % 2 == 0 else 1.0)), _spot(a, 66.0)))
	_fading(k, "StarWindow", _window.bind(stone, trim, metal, panes), frames)
	await k.pace()
	# The great orrery in the north, floating over a broken isle.
	k.site("Orrery", Vector3(0, 0, -96.0), 0.0, func(b: DecorKit.Brush) -> void:
		b.rock(Vector3(0, 0.0, 0), Vector3(40, 12, 22), Color("5c6670"))
		_bx(b, Vector3(0, 5.6, 0), Vector3(20, 1.6, 9), stone)
		_bx(b, Vector3(0, 6.8, 0), Vector3(16, 1.2, 7), trim)
		_sub(b, Vector3(0, 7.4, 0), 0.0, 1.0, func() -> void: _ring_gate(b, 19.0, stone, metal, lit))
		for t in [Vector3(62, 24, 0), Vector3(20, 0, 58), Vector3(100, -40, 20)]:
			b.ring(Vector3(0, 26.4, 0.5), 14.5 if t.x > 50.0 and t.x < 90.0 else 11.0 if t.x < 50.0 else 8.0, 0.5, metal, t)
		_planet(b, Vector3(0, 26.4, 0.5), 3.4, [Color("ffe9a8"), Color("ffd070"), Color("ffc050")], Color(0, 0, 0, 0))
		b.ball(Vector3(12.0, 32.0, 6.0), Vector3.ONE * 2.6, Color("7ab4e0"))
		b.ball(Vector3(-9.0, 19.0, 6.0), Vector3.ONE * 1.9, Color("d890b8"))
		b.shaft(Vector3(0, 7.5, 0), 3.0, 9.0, 60.0, lit, 0.22),
		0.0)
	# Two smaller gates, two winding stairs into the void, a ringed world.
	for p in [[-2.35, 9.0], [-0.80, 9.0], [1.2, 8.0], [2.2, 8.0]]:
		var a := float(p[0])
		k.site("RingGate", _spot(a, 82.0, 5.0 + k.rng.randf() * 3.0), _inward(a), func(b: DecorKit.Brush) -> void:
			b.rock(Vector3(0, -2.0, 0), Vector3(16, 6, 9), Color("5c6670"))
			_ring_gate(b, float(p[1]), stone, metal, Color("c0a0ff") if a < 0.0 else lit),
			0.0)
	await k.pace()
	for p in [[-1.98, 52], [-1.10, 40], [0.35, 34], [2.75, 44]]:
		var a := float(p[0])
		k.site("VoidStairs", _spot(a, 86.0), a, func(b: DecorKit.Brush) -> void: _spiral(b, int(p[1]), 7.0, stone, trim, metal, lit), 0.0)
	k.site("RingedWorld", Vector3(-86, 62, -120), 0.0, func(b: DecorKit.Brush) -> void:
		_planet(b, Vector3.ZERO, 19.0, [Color("6a86c8"), Color("88a8dc"), Color("b0c4e4"), Color("7a7ec8")], Color("e6d58c")),
		0.0)
	# Pieces of the floor adrift past the edge.
	var adrift: Array[Transform3D] = []
	for i in k.n(46, 16):
		var a := k.rng.randf() * TAU
		var d := k.rng.randf_range(57.5, 78.0)
		var turn := Basis.from_euler(Vector3(k.rng.randf_range(-0.35, 0.35), a, k.rng.randf_range(-0.35, 0.35)))
		adrift.append(Transform3D(turn.scaled(Vector3.ONE * k.rng.randf_range(0.5, 1.5)), _spot(a, d, k.rng.randf_range(0.4, 1.0) + maxf(0.0, d - 60.0) * k.rng.randf_range(0.1, 0.7))))
	k.scatter("FloorAdrift", _rubble.bind(stone), adrift, [], 0.0, 90.0)


# --- PvP: the ranked coliseum ---------------------------------------------------------

## A swag of silk between two points, `drop` deep at its middle.
static func _swag(b: DecorKit.Brush, p0: Vector3, p1: Vector3, sag: float, drop: float, color: Color) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	var face := (p1 - p0).cross(Vector3.UP).normalized()
	for i in 9:
		var t := i / 8.0
		var top := p0.lerp(p1, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var deep := drop * (0.25 + 0.75 * 4.0 * t * (1.0 - t))
		v.append_array([top, top - Vector3(0, deep, 0) + face * 0.25 * sin(t * PI)])
		n.append_array([face, face])
		if i > 0:
			var k := i * 2
			idx.append_array([k - 2, k, k - 1, k, k + 1, k - 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	var middle := (p0.y + p1.y) * 0.5
	b.add(arr, Transform3D.IDENTITY, color, false, func(q: Vector3) -> float: return clampf((middle - q.y) / (sag + drop), 0.0, 1.0) * 0.6)


## A crouching dragon: its body in loops, looking along +z, ten metres long, eight tall.
static func _dragon(b: DecorKit.Brush, scale: Color, belly: Color, metal: Color, eye: Color) -> void:
	var spine := [Vector3(5.0, 0.7, -3.0), Vector3(3.6, 1.0, -4.6), Vector3(0.4, 1.3, -4.6), Vector3(-2.8, 1.5, -3.2), Vector3(-3.2, 1.7, -0.6), Vector3(-1.2, 2.1, 1.0), Vector3(1.4, 2.9, 0.6), Vector3(2.2, 4.4, -0.8), Vector3(1.0, 6.2, -1.2), Vector3(-0.2, 7.4, 0.2), Vector3(0, 7.7, 1.6)]
	b.limb(spine.slice(0, 5), 0.3, 1.15, scale, false, 7)
	b.limb(spine.slice(4), 1.15, 0.85, scale, false, 7)
	for i in range(1, spine.size() - 1):
		b.crystal(spine[i] + Vector3(0, 0.7, 0), 0.32, 1.3, metal, Vector3(-18, 0, 0))
	# Head: skull, snout, jaw, horns, whiskers, mane.
	b.ball(Vector3(0, 8.0, 1.9), Vector3(2.2, 1.9, 2.4), scale)
	_tp(b, Vector3(0, 7.8, 3.5), Vector3(1.9, 2.4, 1.3), scale.lightened(0.06), Vector3(90, 0, 0), PLAIN)
	_bx(b, Vector3(0, 7.05, 3.2), Vector3(1.1, 0.35, 2.2), belly, Vector3(14, 0, 0), PLAIN)
	for s in [-1.0, 1.0]:
		b.limb([Vector3(0.6 * s, 8.7, 1.4), Vector3(1.2 * s, 9.8, 0.6), Vector3(1.0 * s, 11.0, -0.6)], 0.3, 0.05, metal, false, 5)
		b.limb([Vector3(0.7 * s, 7.6, 4.2), Vector3(1.9 * s, 7.9, 4.6), Vector3(2.5 * s, 7.0, 4.0)], 0.1, 0.03, metal, false, 4)
		b.ball(Vector3(0.72 * s, 8.35, 2.85), Vector3(0.45, 0.4, 0.3), Color(eye, 0.8), true)
		b.cone(Vector3(0.42 * s, 7.25, 4.3), 0.13, 0.7, belly, Vector3(180, 0, 0))
		b.limb([Vector3(1.4 * s, 3.0, 0.8), Vector3(2.6 * s, 2.0, 2.0), Vector3(2.3 * s, 0.4, 3.0)], 0.6, 0.4, scale, false, 6)
		for c in 3:
			b.cone(Vector3((2.0 + 0.32 * c) * s, 0.3, 3.6), 0.14, 0.7, belly, Vector3(70, 0, 0))
	for i in 7:
		b.leaf(Vector3(0, 8.2, 1.0), 1.0, 2.6, metal, Vector3(-28, 180.0 + (i - 3) * 32.0, 0))


## A seated tiger looking along +z, eight tall.
static func _tiger(b: DecorKit.Brush, fur: Color, stripe: Color, metal: Color, eye: Color) -> void:
	_tp(b, Vector3(0, 2.6, -0.6), Vector3(5.2, 5.2, 5.6), fur, Vector3.ZERO, PLAIN)
	b.ball(Vector3(0, 4.4, 0.5), Vector3(3.4, 3.8, 3.2), fur.lightened(0.08))
	b.ball(Vector3(0, 6.7, 1.0), Vector3(3.0, 2.6, 2.7), fur)
	_bx(b, Vector3(0, 6.2, 2.3), Vector3(1.3, 0.9, 0.9), fur.lightened(0.16), Vector3.ZERO, PLAIN)
	_bx(b, Vector3(0, 6.6, 2.75), Vector3(0.5, 0.3, 0.2), stripe, Vector3.ZERO, PLAIN)
	_cy(b, Vector3(0, 5.35, 0.8), 1.35, 0.5, metal, 10, Vector3(12, 0, 0), PLAIN)
	b.ball(Vector3(0, 4.9, 2.1), Vector3.ONE * 0.8, metal)
	for s in [-1.0, 1.0]:
		b.ball(Vector3(1.1 * s, 7.9, 0.7), Vector3(0.9, 1.0, 0.5), fur)
		b.ball(Vector3(0.65 * s, 6.95, 2.12), Vector3(0.5, 0.35, 0.3), Color(eye, 0.8), true)
		b.cone(Vector3(0.4 * s, 5.6, 2.5), 0.12, 0.5, Color("fff8e8"), Vector3(180, 0, 0))
		b.limb([Vector3(1.2 * s, 4.2, 1.2), Vector3(1.25 * s, 2.2, 2.0), Vector3(1.25 * s, 0.4, 2.3)], 0.75, 0.55, fur, false, 7)
		b.ball(Vector3(1.25 * s, 0.4, 2.7), Vector3(1.3, 0.8, 1.6), fur.lightened(0.08))
		b.ball(Vector3(2.3 * s, 1.3, -0.2), Vector3(2.0, 2.6, 3.4), fur)
		for i in 3:
			_bx(b, Vector3((1.45 - 0.14 * i) * s, 4.9 - 1.1 * i, -1.1 - 0.2 * i), Vector3(1.7, 0.28, 1.6), stripe, Vector3(0, 0, -24 * s), PLAIN)
			_bx(b, Vector3(0.9 * s, 7.5 - 0.42 * i, 1.75 + 0.08 * i), Vector3(0.8, 0.14, 0.5), stripe, Vector3(0, 0, 18 * s), PLAIN)
	b.limb([Vector3(1.6, 0.6, -2.8), Vector3(3.8, 0.7, -2.4), Vector3(4.4, 2.0, -1.2), Vector3(3.8, 3.6, -1.0)], 0.42, 0.26, fur, false, 6)
	b.ball(Vector3(3.8, 3.9, -1.0), Vector3(0.7, 1.0, 0.7), stripe)


static func _pvp(k: DecorKit) -> void:
	var stone := Color("cbb99c")
	var gold := Color("dfae3c")
	var red := Color("b8353a")
	var blue := Color("3258a8")
	var silks: Array[Color] = [red, blue, Color("e0b040"), Color("7a44b0")]
	# The torch pillars, banners and silks on the front wall.
	k.site("FrontPillars", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for i in 16:
			var a := TAU * (i + 0.5) / 16.0
			if absf(sin(a)) < 0.2:
				continue
			_sub(b, _spot(a, PvpArena.PILLAR_R), _inward(a), 1.0, func() -> void:
				_column(b, Vector3.ZERO, 0.62, 6.6, stone, gold)
				_lathe(b, Vector3(0, 6.6, 0), [Vector2(0.02, 1.0), Vector2(0.75, 1.15), Vector2(0.98, 1.3), Vector2(1.04, 1.15), Vector2(0.5, 0.45), Vector2(0.62, 0.2)], Color("4a3f4c"), 8, PLAIN)
				_flame(b, Vector3(0, 7.5, 0), 1.0, Color("ff9a3a"), Color("ffe08a"))),
		0.0, true)
	for i in 16:
		var a := TAU * (i + 0.5) / 16.0
		var c := TAU * (i + 1.5) / 16.0
		if absf(sin(a)) < 0.2 or absf(sin(c)) < 0.2:
			continue
		_fades(k.site("WallSilks%d" % i, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			_swag(b, _spot(a, 35.7, 6.2), _spot(c, 35.7, 6.2), 0.9, 1.5, silks[i % 4])
			_swag(b, _spot(a, 35.6, 6.35), _spot(c, 35.6, 6.35), 0.75, 0.35, gold)
			var m := TAU * (i + 1.0) / 16.0
			if i != 11:
				_sub(b, _spot(m, 36.5), _inward(m), 1.0, func() -> void: _banner(b, Vector3(0, 9.6, 0), 2.3, 4.2, silks[(i + 2) % 4], gold)),
			0.0))
	await k.pace()
	# The royal box in the north: a gilded double-roofed pavilion over the seats.
	_fades(k.site("RoyalBox", Vector3(0, 0, -43.0), 0.0, func(b: DecorKit.Brush) -> void:
		_bx(b, Vector3(0, 3.0, 0), Vector3(19.0, 6.0, 13.0), stone)
		_bx(b, Vector3(0, 5.6, 6.6), Vector3(19.6, 1.2, 0.6), gold, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 6.2, 0), Vector3(20.0, 0.5, 14.0), stone.lightened(0.12))
		for x in [-1.0, 1.0]:
			for z in [5.6, -4.6]:
				_column(b, Vector3(8.4 * x, 6.4, z), 0.55, 7.6, red, gold)
			_column(b, Vector3(3.6 * x, 6.4, 5.6), 0.5, 7.6, red, gold)
			b.cloth(Vector3(7.0 * x, 10.4, 5.7), Vector3(1.8, 6.4, 0.08), red, JapanKit.hanging_weight(13.6, 14.0))
			b.cloth(Vector3(4.9 * x, 10.9, 5.7), Vector3(1.4, 5.4, 0.08), red.lightened(0.10), JapanKit.hanging_weight(13.6, 14.0))
			_sub(b, Vector3(7.6 * x, 6.4, 7.6), 0.0, 1.0, func() -> void: _brazier(b, Vector3(1.0 * x, 0, 0.4), 1.0, stone, gold, Color("ff9a3a"), Color("ffe08a")))
			_banner(b, Vector3(6.4 * x, 5.4, 6.95), 2.4, 4.0, blue, gold)
		_swag(b, Vector3(-8.0, 13.9, 5.9), Vector3(0, 13.9, 5.9), 0.9, 1.4, gold)
		_swag(b, Vector3(0, 13.9, 5.9), Vector3(8.0, 13.9, 5.9), 0.9, 1.4, gold)
		_banner(b, Vector3(0, 5.4, 6.95), 4.6, 4.4, red, gold)
		for i in 3:
			_bx(b, Vector3(0, 6.6 + 0.35 * i, -1.4 - 0.6 * i), Vector3(8.0 - 1.4 * i, 0.4, 6.0 - 1.2 * i), red if i == 1 else stone.lightened(0.1), Vector3.ZERO, PLAIN)
		# The throne.
		_bx(b, Vector3(0, 8.3, -2.8), Vector3(2.6, 1.2, 2.2), gold, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 9.0, -2.6), Vector3(2.1, 0.3, 1.8), red, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 10.6, -3.8), Vector3(2.8, 4.0, 0.5), gold, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 10.3, -3.5), Vector3(2.0, 3.0, 0.2), red, Vector3.ZERO, PLAIN)
		for i in 7:
			b.crystal(Vector3(0, 12.4, -3.8), 0.22, 2.0 - 0.2 * absf(i - 3.0), gold, Vector3(0, 0, (i - 3) * 24.0))
		_bx(b, Vector3(0, 10.4, -5.2), Vector3(17.0, 7.6, 0.4), Color("5a2a34"), Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 14.3, 0.4), Vector3(18.6, 0.7, 12.0), gold, Vector3.ZERO, PLAIN)
		b.roof(Vector3(0, 16.0, 0.4), 23.0, 16.0, 3.2, Color("2f5a94"), 0.55)
		_bx(b, Vector3(0, 17.8, 0.4), Vector3(11.0, 1.6, 5.0), red, Vector3.ZERO, PLAIN)
		_bx(b, Vector3(0, 18.7, 0.4), Vector3(12.0, 0.4, 6.0), gold, Vector3.ZERO, PLAIN)
		b.roof(Vector3(0, 20.3, 0.4), 15.0, 9.5, 3.0, Color("2f5a94"), 0.5)
		_bx(b, Vector3(0, 21.9, 0.4), Vector3(8.0, 0.5, 0.6), gold, Vector3.ZERO, PLAIN)
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				b.limb([Vector3(10.6 * x, 14.7, 0.4 + 7.2 * z), Vector3(12.0 * x, 15.2, 0.4 + 8.4 * z), Vector3(12.5 * x, 16.6, 0.4 + 8.8 * z)], 0.3, 0.06, gold, false, 5)
			b.limb([Vector3(3.6 * x, 21.9, 0.4), Vector3(4.6 * x, 22.6, 0.4), Vector3(4.4 * x, 24.2, 0.4)], 0.35, 0.08, gold, false, 5)
		_lathe(b, Vector3(0, 22.0, 0.4), [Vector2(0.0, 3.6), Vector2(0.15, 2.4), Vector2(0.7, 1.7), Vector2(0.85, 1.0), Vector2(0.4, 0.5), Vector2(0.7, 0.0)], gold, 8, PLAIN),
		0.0))
	await k.pace()
	# The outer wall's crown: a cornice, arcades with lamps, braziers and pennants.
	k.site("CrownWall", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		_sweep(b, [Vector2(51.2, 14.2), Vector2(51.0, 15.4), Vector2(57.9, 15.4), Vector2(57.9, 14.2)], 0.0, TAU, 40, stone.lightened(0.05))
		_sweep(b, [Vector2(50.92, 14.7), Vector2(50.92, 15.15)], 0.0, TAU, 40, gold, PLAIN)
		for i in 40:
			var a := TAU * (i + 0.5) / 40.0
			_sub(b, _spot(a, 51.3), _inward(a), 1.0, func() -> void:
				_bx(b, Vector3(0, 12.0, 0.1), Vector3(2.8, 3.6, 0.4), Color("5a4658"), Vector3.ZERO, PLAIN)
				_cy(b, Vector3(0, 13.6, 0.1), 1.4, 0.4, Color("5a4658"), 10, Vector3(90, 0, 0), PLAIN)
				_bx(b, Vector3(3.95, 12.2, 0.35), Vector3(0.9, 5.4, 0.6), stone)
				if i % 2 == 0 and k.q > 0:
					b.ball(Vector3(0, 12.6, 0.5), Vector3(0.9, 1.1, 0.9), Color(Color("ffc060"), 0.7), true))
		for i in 60:
			var a := TAU * (i + 0.5) / 60.0
			_bx(b, _spot(a, 57.2, 16.1), Vector3(3.0, 1.5, 1.1), stone, Vector3(0, -rad_to_deg(a) - 90.0, 0))
			if i % 2 == 0:
				_bx(b, _spot(a, 51.5, 15.75), Vector3(2.6, 0.7, 0.8), stone, Vector3(0, -rad_to_deg(a) - 90.0, 0))
		_sweep(b, [Vector2(52.4, 15.44), Vector2(52.9, 15.44)], 0.0, TAU, 40, red.lerp(stone, 0.25), PLAIN)
		_sweep(b, [Vector2(55.6, 15.44), Vector2(56.1, 15.44)], 0.0, TAU, 40, red.lerp(stone, 0.25), PLAIN)
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			_sub(b, _spot(a, 54.0, 15.4), _inward(a), 1.0, func() -> void:
				if i in [7, 10]:
					return
				if i % 2 == 0:
					_bx(b, Vector3(0, 0.6, 0), Vector3(3.4, 1.2, 3.4), stone)
					_brazier(b, Vector3(0, 1.2, 0), 1.7, stone, gold, Color("ff9a3a"), Color("ffe08a"))
				else:
					_cy(b, Vector3(0, 5.0, 0), 0.2, 10.0, gold, 6, Vector3.ZERO, PLAIN)
					b.cloth(Vector3(2.4, 8.4, 0), Vector3(4.8, 2.6, 0.06), silks[(i / 2) % 4], JapanKit.banner_weight(0.0, 9.7, 4.8, 2.6))
					b.ball(Vector3(0, 10.2, 0), Vector3.ONE * 0.8, gold)),
		0.0)
	# The two guardians over the wall: the azure dragon and the white tiger.
	for p in [[0, -PI * 0.5 - 0.785], [1, -PI * 0.5 + 0.785]]:
		var a := float(p[1])
		k.site("Guardian%d" % int(p[0]), _spot(a, 54.0, 15.4), _inward(a), func(b: DecorKit.Brush) -> void:
			_bx(b, Vector3(0, 0.8, 0), Vector3(12.0, 1.6, 10.0), stone)
			_bx(b, Vector3(0, 1.8, 0), Vector3(12.8, 0.5, 10.8), gold, Vector3.ZERO, PLAIN)
			_sub(b, Vector3(0, 2.0, 0), 0.0, 1.35, func() -> void:
				if int(p[0]) == 0:
					_dragon(b, Color("3f8a9c"), Color("f0e2c0"), gold, Color("ffd860"))
				else:
					_tiger(b, Color("f0ece2"), Color("4c4a58"), gold, Color("6fc8ff"))),
			0.0)
	await k.pace()
	# Guardian lions of gold at both gates, inside the wall's line.
	k.site("GateLions", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for g in [0.0, PI]:
			for o in [-0.205, 0.205]:
				_sub(b, _spot(g + o, 36.2), _inward(g), 1.0, func() -> void:
					_bx(b, Vector3(0, 0.7, 0), Vector3(2.4, 1.4, 2.4), stone)
					_bx(b, Vector3(0, 1.5, 0), Vector3(2.7, 0.25, 2.7), gold, Vector3.ZERO, PLAIN)
					_sub(b, Vector3(0, 1.6, 0), 0.0, 0.36, func() -> void: _tiger(b, gold.lightened(0.1), gold.darkened(0.3), Color("8a2a30"), Color("fff0c0")))),
		0.0, true)


# --- Raid: the blood temple -----------------------------------------------------------

## The demon the temple serves, seated behind its altar, thirty metres tall, facing +z.
static func _idol(b: DecorKit.Brush, stone: Color, metal: Color, lit: Color, hot: Color) -> void:
	var dark := stone.darkened(0.35)
	for i in 3:
		_bx(b, Vector3(0, 0.9 + 1.8 * i, 1.0 - i), Vector3(34 - 5 * i, 1.8, 20 - 3 * i), dark.lightened(0.06 * i))
		_bx(b, Vector3(0, 1.9 + 1.8 * i, 1.0 - i), Vector3(34.4 - 5 * i, 0.3, 20.4 - 3 * i), metal, Vector3.ZERO, PLAIN)
	# Crossed legs, belly, chest.
	for s in [-1.0, 1.0]:
		b.limb([Vector3(3.0 * s, 7.6, -1.0), Vector3(9.5 * s, 7.4, 2.6), Vector3(4.0 * s, 6.9, 6.4), Vector3(-1.5 * s, 6.7, 6.6)], 2.7, 1.5, stone, false, 7, MASONRY)
		b.ball(Vector3(9.4 * s, 7.6, 2.6), Vector3(5.0, 4.4, 5.0), metal)
	b.ball(Vector3(0, 9.6, 0.4), Vector3(11.5, 9.0, 9.5), stone)
	_tp(b, Vector3(0, 14.6, -0.6), Vector3(17.0, 10.0, 11.0), stone.lightened(0.04), Vector3(180, 30, 0))
	_cy(b, Vector3(0, 10.4, 0.3), 5.6, 1.2, metal, 12, Vector3.ZERO, PLAIN)
	for i in 5:
		b.ball(Vector3(-3.6 + 1.8 * i, 15.6 - 1.4 * (1.0 - absf(i - 2.0) * 0.45), 4.1 - absf(i - 2.0) * 0.35), Vector3(1.7, 1.9, 1.6), Color("d8dccc"))
	# Four arms: two hold bowls of fire, two raise blades.
	for s in [-1.0, 1.0]:
		b.ball(Vector3(8.2 * s, 17.6, -0.8), Vector3(5.6, 5.0, 5.6), metal)
		b.limb([Vector3(8.0 * s, 17.0, 0), Vector3(12.0 * s, 13.0, 2.0), Vector3(9.4 * s, 11.6, 7.0)], 1.9, 1.1, stone, false, 7, MASONRY)
		_brazier(b, Vector3(9.2 * s, 11.8, 7.8), 2.3, stone, metal, hot, Color("ffd890"))
		b.limb([Vector3(7.6 * s, 18.4, -1.6), Vector3(14.0 * s, 20.6, -1.6), Vector3(15.0 * s, 26.0, -0.4)], 1.8, 0.9, stone.darkened(0.08), false, 7, MASONRY)
		_cy(b, Vector3(14.0 * s, 20.8, -1.6), 1.9, 1.4, metal, 8, Vector3(0, 0, 90), PLAIN)
		_bx(b, Vector3(15.1 * s, 28.0, -0.2), Vector3(4.6, 0.7, 1.0), metal, Vector3.ZERO, PLAIN)
		b.shape("crystal", Vector3(15.1 * s, 34.0, -0.2), Vector3(2.6, 12.0, 0.8), Color("aab8b4"), Vector3(0, 0, -5.0 * s))
	# The head: jaw, brow, tusks, horns, three eyes, a crown of flames.
	_cy(b, Vector3(0, 19.6, 0), 2.6, 3.0, stone, 8)
	b.ball(Vector3(0, 23.6, 0.6), Vector3(9.6, 9.4, 9.0), stone)
	_bx(b, Vector3(0, 21.0, 3.2), Vector3(6.2, 2.4, 4.0), dark, Vector3(-8, 0, 0))
	b.box(Vector3(0, 21.8, 4.7), Vector3(4.6, 0.8, 1.2), Color(hot, 0.6), Vector3.ZERO, true)
	_bx(b, Vector3(0, 23.4, 5.0), Vector3(1.8, 2.0, 1.6), stone.lightened(0.05), Vector3(-15, 0, 0))
	for s in [-1.0, 1.0]:
		b.limb([Vector3(1.0 * s, 24.7, 5.3), Vector3(3.2 * s, 25.8, 4.6), Vector3(4.9 * s, 26.9, 2.6)], 0.75, 0.3, metal, false, 6)
		b.ball(Vector3(2.1 * s, 24.3, 4.7), Vector3(1.8, 1.1, 1.0), Color(lit, 0.6), true)
		b.limb([Vector3(2.4 * s, 20.8, 4.8), Vector3(3.1 * s, 22.0, 5.7), Vector3(2.7 * s, 23.8, 5.9)], 0.5, 0.06, Color("e4e8d8"), false, 5)
		b.limb([Vector3(3.6 * s, 26.4, 0.6), Vector3(7.4 * s, 28.4, 0.2), Vector3(8.8 * s, 32.4, 1.0), Vector3(7.2 * s, 36.6, 2.2)], 1.5, 0.12, Color("c8ccba"), false, 7)
		b.ball(Vector3(5.0 * s, 22.4, 0.4), Vector3(1.4, 3.2, 1.8), metal)
		for i in 3:
			b.cone(Vector3((0.6 + 0.75 * i) * s, 21.3, 5.35 - 0.12 * i), 0.26, 1.0, Color("e4e8d8"))
	b.crystal(Vector3(0, 25.6, 4.9), 0.55, 2.0, Color(lit, 0.6), Vector3.ZERO, true)
	_cy(b, Vector3(0, 27.4, 0.4), 3.9, 1.0, metal, 10, Vector3.ZERO, PLAIN)
	for i in 9:
		var a := TAU * i / 9.0 + PI * 0.5
		b.crystal(Vector3(cos(a) * 3.6, 27.6, 0.4 + sin(a) * 3.6), 0.6, 4.2 if i % 2 == 0 else 3.0, metal, Vector3(sin(a) * 14, 0, -cos(a) * 14))


static func _candles(b: DecorKit.Brush, wax: Color, hot: Color) -> void:
	for p in [[0.0, 0.0, 0.75], [0.42, 0.12, 0.45], [-0.36, 0.2, 0.55], [0.1, -0.4, 0.35], [-0.25, -0.3, 0.6]]:
		_cy(b, Vector3(p[0], float(p[2]) * 0.5, p[1]), 0.13, p[2], wax, 5, Vector3.ZERO, PLAIN)
		b.crystal(Vector3(p[0], p[2], p[1]), 0.07, 0.3, Color(hot, 0.4), Vector3.ZERO, true)
	_cy(b, Vector3(0, 0.03, 0), 0.66, 0.06, wax.darkened(0.12), 7, Vector3.ZERO, PLAIN)


## One obelisk of the raid's ring with its burning cap, `top` high ([RaidArenaArt] sets them).
static func obelisk(b: DecorKit.Brush, top: float, color: Color, trim: Color, ember: Color) -> void:
	var h := top - 2.0
	_bx(b, Vector3(0, 0.5, 0), Vector3(5.0, 1.0, 5.0), color.darkened(0.2))
	_bx(b, Vector3(0, 1.3, 0), Vector3(3.6, 0.6, 3.6), trim.darkened(0.2), Vector3.ZERO, PLAIN)
	_tp(b, Vector3(0, 1.0 + h * 0.5, 0), Vector3(3.0, h, 3.0), color, Vector3(0, 45, 0))
	_bx(b, Vector3(0, h + 1.2, 0), Vector3(2.4, 0.5, 2.4), trim, Vector3.ZERO, PLAIN)
	b.crystal(Vector3(0, h + 1.45, 0), 0.9, 2.6, Color(ember, 0.6), Vector3.ZERO, true)


static func _raid(k: DecorKit) -> void:
	var stone := Color("63767a")
	var dark := Color("3a4649")
	var metal := Color("c4b468")
	var hot := Color("ff8a3a")
	var lit := Color("ffd060")
	_claim_rim(k)
	_fades(k.site("DemonIdol", Vector3(0, 0, -75.0), 0.0, func(b: DecorKit.Brush) -> void: _idol(b, stone, metal, lit, hot), 0.0))
	await k.pace()
	# The altar before it, steps down to the floor, offering bowls and falls of blood.
	k.site("BloodAltar", Vector3(0, 0, -58.5), 0.0, func(b: DecorKit.Brush) -> void:
		for i in 3:
			_bx(b, Vector3(0, 0.25 + 0.5 * i, 1.6 - 1.1 * i), Vector3(17.0 - 2.4 * i, 0.5, 5.4 - 1.0 * i), dark.lightened(0.05 * i))
		_bx(b, Vector3(0, 2.4, -0.8), Vector3(7.0, 1.8, 2.4), stone)
		_bx(b, Vector3(0, 3.4, -0.8), Vector3(8.0, 0.4, 3.0), metal, Vector3.ZERO, PLAIN)
		b.ball(Vector3(0, 4.4, -0.8), Vector3(1.7, 1.9, 1.7), Color("e4e8d8"))
		for s in [-1.0, 1.0]:
			b.ball(Vector3(0.36 * s, 4.5, 0.0), Vector3(0.4, 0.45, 0.3), Color(hot, 0.5), true)
			_brazier(b, Vector3(6.6 * s, 1.0, 1.0), 1.3, dark, metal, hot, Color("ffd890"))
			for i in 3:
				_sub(b, Vector3((1.8 + 0.7 * i) * s, 3.6, -0.8 + 0.3 * (i % 2)), 0.0, 1.3, func() -> void: _candles(b, Color("d8d2b8"), Color("ffcf70"))),
		0.0)
	_fades(k.site("BloodFalls", Vector3(0, 0, -72.0), 0.0, func(b: DecorKit.Brush) -> void:
		var blood := Color("c4202c")
		for s in [-1.0, 1.0]:
			var x: float = 27.0 * s
			_bx(b, Vector3(x, 11.0, -4.0), Vector3(11.0, 22.0, 6.0), dark)
			_bx(b, Vector3(x, 22.4, -3.6), Vector3(12.4, 1.2, 7.4), metal, Vector3.ZERO, PLAIN)
			for e in [-1.0, 1.0]:
				_column(b, Vector3(x + 4.6 * e, 0, -0.4), 1.0, 21.6, stone, metal)
			# A beast's mouth it pours from.
			b.ball(Vector3(x, 18.4, -0.6), Vector3(6.0, 5.0, 4.6), stone)
			for t in [-1.0, 1.0]:
				b.ball(Vector3(x + 1.5 * t, 19.5, 1.4), Vector3(1.0, 0.7, 0.5), Color(lit, 0.6), true)
				b.limb([Vector3(x + 2.2 * t, 20.4, -0.4), Vector3(x + 3.8 * t, 22.6, 0.0), Vector3(x + 3.2 * t, 25.0, 0.6)], 0.6, 0.08, Color("c8ccba"), false, 5)
				b.cone(Vector3(x + 1.6 * t, 16.6, 1.8), 0.32, 1.8, Color("e4e8d8"), Vector3(180, 0, 0))
			b.flow([Vector3(x, 17.0, 1.0), Vector3(x, 16.6, 2.0), Vector3(x, 14.0, 2.7), Vector3(x, 0.6, 3.2)], 4.0, blood, 0.45)
			_sub(b, Vector3(x, 0, 4.6), 0.0, 1.0, func() -> void:
				_lathe(b, Vector3.ZERO, [Vector2(5.0, 0.4), Vector2(5.1, 1.2), Vector2(6.0, 1.2), Vector2(6.3, 0.0)], stone, 12)
				b.flow([Vector3(0, 0.62, -4.6), Vector3(0, 0.62, 4.6)], 7.0, blood.darkened(0.1), 0.08)),
		0.0))
	await k.pace()
	# Gibbet chains from obelisk to obelisk (RaidArenaArt), spikes and a kerb round the floor.
	k.site("TempleKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		_sweep(b, [Vector2(53.8, 0), Vector2(53.8, 0.45), Vector2(55.4, 0.45), Vector2(55.6, 0.0)], 0.0, TAU, 72, stone.darkened(0.1))
		_sweep(b, [Vector2(54.3, 0.48), Vector2(54.8, 0.48)], 0.0, TAU, 72, metal, PLAIN)
		for i in 24:
			var a := TAU * (i + 0.5) / 24.0
			if absf(angle_difference(a, -PI * 0.5)) < 0.2:
				continue
			_sub(b, _spot(a, 56.6), _inward(a), 1.0, func() -> void:
				for t in 3:
					b.limb([Vector3(-1.4 + 1.4 * t, 0, 0), Vector3(-1.5 + 1.5 * t, 1.8 + 0.8 * (t % 2), -0.2), Vector3(-1.3 + 1.3 * t, 3.4 + 1.4 * (t % 2), 0.7)], 0.42, 0.04, Color("8c9a94") if t % 2 else dark, false, 5)),
		0.0)
	var tops := RaidArenaArt.obelisks()
	for i in tops.size():
		var p: Vector3 = tops[i]
		var n: Vector3 = tops[(i + 1) % tops.size()]
		_fades(k.site("GibbetChain%d" % i, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			_chain(b, p * Vector3(1, 0.86, 1), n * Vector3(1, 0.86, 1), 3.0, 30 if k.q > 0 else 14, 0.8, Color("6f7d80"))
			# What hangs from the middle of each: a cage lamp.
			var m := (p + n) * 0.5
			var y := (p.y + n.y) * 0.43 - 3.0
			_chain(b, Vector3(m.x, y, m.z), Vector3(m.x, y - 2.4, m.z), 0.0, 5, 0.4, Color("6f7d80"))
			_cy(b, Vector3(m.x, y - 2.5, m.z), 0.95, 0.3, metal, 6, Vector3.ZERO, PLAIN)
			_cy(b, Vector3(m.x, y - 4.5, m.z), 0.95, 0.3, metal, 6, Vector3.ZERO, PLAIN)
			for j in 6:
				_bx(b, Vector3(m.x, y - 3.5, m.z) + _spot(TAU * j / 6.0, 0.85), Vector3(0.12, 2.0, 0.12), dark, Vector3.ZERO, PLAIN)
			b.crystal(Vector3(m.x, y - 4.3, m.z), 0.45, 1.6, Color(hot, 0.5), Vector3.ZERO, true),
			0.0))
	await k.pace()
	var fields: Array[Transform3D] = _ring(k, k.n(60, 20), 53.0, 0.5, 0.8, 1.5)
	for i in k.n(26, 8):
		var x := k.rng.randf_range(5.0, 17.0) * (1.0 if i % 2 else -1.0)
		fields.append(k.put(Vector3(x, 0, -53.0 - k.rng.randf() * 3.0), k.rng.randf_range(1.0, 1.7)))
	k.scatter("CandleFields", _candles.bind(Color("d8d2b8"), Color("ffcf70")), fields, [], 70.0, 60.0)


# --- Dungeon: the dragon's tomb -------------------------------------------------------

static func _treasure(b: DecorKit.Brush, gold: Color, seed_at: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 77 + seed_at
	b.shape("dome", Vector3(0, -0.2, 0), Vector3(8.0, 2.6, 6.0), gold.darkened(0.30), Vector3.ZERO, false, MASONRY)
	b.shape("dome", Vector3(1.6, -0.2, 1.0), Vector3(5.6, 1.8, 4.6), gold.darkened(0.18), Vector3.ZERO, false, MASONRY)
	b.shape("dome", Vector3(-2.2, -0.2, 0.8), Vector3(4.6, 1.5, 4.0), gold.darkened(0.12), Vector3.ZERO, false, MASONRY)
	for i in 46:
		var a := dice.randf() * TAU
		var d := sqrt(dice.randf()) * 4.6
		var y := maxf(0.06, 2.2 * (1.0 - pow(d / 3.9, 2.0)) * 0.95)
		_cy(b, Vector3(cos(a) * d, y, sin(a) * d * 0.75), 0.27, 0.08, gold.lightened(0.35 * dice.randf()), 6, Vector3(dice.randf_range(-40, 40), 0, dice.randf_range(-40, 40)), PLAIN)
	var gems := [Color("6fe0c0"), Color("ff8a9a"), Color("8ab8ff"), Color("ffe28a")]
	for i in 5:
		var a := dice.randf() * TAU
		b.crystal(Vector3(cos(a) * 2.6, 0.9, sin(a) * 1.9), 0.24, 0.6, Color(gems[i % 4], 0.6), Vector3(30, i * 60, 20), true)
	# A chest, a goblet, a crown and a blade standing in the heap.
	_bx(b, Vector3(-1.4, 2.1, -0.4), Vector3(1.9, 1.0, 1.2), Color("7a5236"), Vector3(8, 24, -10), PLAIN)
	_cy(b, Vector3(-1.45, 2.65, -0.45), 0.62, 1.86, Color("8a6040"), 8, Vector3(0, 24, 80), PLAIN)
	_bx(b, Vector3(-1.4, 2.2, -0.4), Vector3(0.24, 1.3, 1.34), gold.lightened(0.2), Vector3(8, 24, -10), PLAIN)
	_lathe(b, Vector3(1.9, 1.7, 0.9), [Vector2(0.02, 0.6), Vector2(0.36, 0.95), Vector2(0.40, 0.9), Vector2(0.1, 0.4), Vector2(0.3, 0.0)], gold.lightened(0.25), 8, PLAIN)
	for i in 6:
		b.crystal(Vector3(0.6, 2.35, 0.4) + _spot(TAU * i / 6.0, 0.42), 0.12, 0.6, gold.lightened(0.25))
	_cy(b, Vector3(0.6, 2.35, 0.4), 0.48, 0.26, gold.lightened(0.15), 8, Vector3.ZERO, PLAIN)
	b.shape("crystal", Vector3(0.9, 3.6, -0.9), Vector3(0.42, 3.4, 0.16), Color("d8dcd4"), Vector3(-8, 10, 172))
	_bx(b, Vector3(0.75, 4.9, -0.8), Vector3(1.3, 0.2, 0.26), gold, Vector3(-8, 10, -8), PLAIN)


static func _shroom(b: DecorKit.Brush, cap: Color, lit: Color) -> void:
	for p in [[0.0, 0.0, 1.5, 1.0], [0.75, 0.2, 0.9, 0.62], [-0.55, 0.45, 0.7, 0.5], [0.15, -0.6, 0.5, 0.4]]:
		var h := float(p[2])
		var w := float(p[3])
		b.limb([Vector3(p[0], 0, p[1]), Vector3(p[0], h, p[1])], 0.14 * w + 0.05, 0.10 * w + 0.03, Color("e8d0c0"), false, 5)
		_sub(b, Vector3(p[0], h, p[1]), 0.0, w, func() -> void:
			_sweep(b, [Vector2(0.02, 0.52), Vector2(0.38, 0.40), Vector2(0.66, 0.0)], 0.0, TAU, 7, cap, PLAIN)
			_sweep(b, [Vector2(0.66, 0.0), Vector2(0.08, 0.06)], 0.0, TAU, 7, Color(lit, 0.6), PLAIN, true)
			for i in 3:
				b.crystal(_spot(i * 2.1, 0.32, 0.36), 0.07, 0.10, Color(lit, 0.6), Vector3.ZERO, true))


static func _coffin(b: DecorKit.Brush, stone: Color, moss: Color, metal: Color, lit: Color) -> void:
	_bx(b, Vector3(0, 0.25, 0), Vector3(3.6, 0.5, 6.6), stone.darkened(0.2))
	_bx(b, Vector3(0, 1.1, 0), Vector3(2.8, 1.3, 5.6), stone)
	for i in 3:
		for s in [-1.0, 1.0]:
			_bx(b, Vector3(1.44 * s, 1.1, -1.8 + 1.8 * i), Vector3(0.12, 0.8, 1.2), stone.darkened(0.25))
	# The lid slid aside, a stone dragon-knight carved on it, light inside.
	b.box(Vector3(0.2, 1.72, 0), Vector3(2.0, 0.06, 4.8), Color(lit, 0.5), Vector3.ZERO, true)
	_bx(b, Vector3(-0.8, 2.0, 0.2), Vector3(3.0, 0.4, 5.8), stone.lightened(0.08), Vector3(0, 9, 10))
	b.ball(Vector3(-0.7, 2.5, -1.8), Vector3(0.9, 0.7, 0.9), stone.lightened(0.14))
	_tp(b, Vector3(-0.8, 2.4, 0.3), Vector3(1.8, 3.6, 0.8), stone.lightened(0.14), Vector3(90, 9, 0))
	_bx(b, Vector3(-0.7, 2.85, 0.1), Vector3(0.18, 0.18, 3.0), metal, Vector3(0, 9, 0), PLAIN)
	_bx(b, Vector3(-0.7, 2.85, -0.9), Vector3(1.0, 0.18, 0.2), metal, Vector3(0, 9, 0), PLAIN)
	# The headstone.
	_bx(b, Vector3(0, 2.6, -3.7), Vector3(3.4, 5.2, 0.8), stone)
	_cy(b, Vector3(0, 5.2, -3.7), 1.7, 0.8, stone, 12, Vector3(90, 0, 0))
	b.ring(Vector3(0, 4.6, -3.25), 0.9, 0.16, metal, Vector3(90, 0, 0))
	b.crystal(Vector3(0, 4.1, -3.2), 0.2, 1.0, Color(lit, 0.6), Vector3.ZERO, true)
	b.shape("dome", Vector3(1.2, 0.3, 2.8), Vector3(2.2, 0.7, 1.6), moss)
	b.shape("dome", Vector3(-1.2, 6.6, -3.7), Vector3(1.8, 0.7, 1.1), moss)


## The dragon king's skull, twenty metres long, facing +z, its jaw on the ground.
static func _dragon_skull(b: DecorKit.Brush, bone: Color, dark: Color, eye: Color) -> void:
	b.ball(Vector3(0, 9.4, -4.0), Vector3(13.0, 9.0, 12.0), bone)
	_tp(b, Vector3(0, 7.8, 6.0), Vector3(11.0, 15.0, 7.4), bone.lightened(0.04), Vector3(94, 0, 0))
	_bx(b, Vector3(0, 10.4, 4.0), Vector3(1.6, 1.6, 13.0), bone.lightened(0.1), Vector3(11, 0, 0))
	b.shape("rock", Vector3(0, 7.3, 12.4), Vector3(6.2, 3.8, 5.6), bone.lightened(0.06))
	b.crystal(Vector3(0, 8.6, 13.0), 0.7, 3.2, bone.darkened(0.14), Vector3(24, 0, 0))
	# The lower jaw, dropped open.
	for s in [-1.0, 1.0]:
		b.limb([Vector3(5.2 * s, 6.6, -4.5), Vector3(5.0 * s, 2.4, -1.0), Vector3(3.6 * s, 1.2, 6.0), Vector3(1.2 * s, 1.4, 13.0)], 1.5, 0.9, bone.darkened(0.08), false, 6)
		# Sockets, brow horns, great horns, nostrils, teeth.
		b.ball(Vector3(4.3 * s, 10.0, 1.2), Vector3(3.4, 3.0, 3.4), dark)
		b.ball(Vector3(4.7 * s, 10.0, 2.0), Vector3(2.0, 1.5, 2.0), Color(eye, 0.6), true)
		b.limb([Vector3(2.4 * s, 12.2, 3.4), Vector3(4.8 * s, 12.6, 2.2), Vector3(6.6 * s, 13.6, -0.8), Vector3(7.4 * s, 15.2, -3.4)], 1.0, 0.2, bone.lightened(0.08), false, 6)
		b.limb([Vector3(4.0 * s, 13.0, -6.0), Vector3(7.6 * s, 17.4, -9.5), Vector3(10.8 * s, 22.0, -9.0), Vector3(11.6 * s, 27.0, -4.6)], 1.7, 0.15, bone.darkened(0.14), false, 7)
		b.limb([Vector3(5.6 * s, 9.0, -7.0), Vector3(9.0 * s, 10.0, -10.0), Vector3(11.4 * s, 13.0, -11.4)], 1.1, 0.12, bone.darkened(0.1), false, 6)
		b.shape("crystal", Vector3(1.5 * s, 8.3, 14.3), Vector3(0.6, 1.9, 0.8), dark, Vector3(0, 0, 58 * s))
		_bx(b, Vector3(4.6 * s, 11.7, 2.4), Vector3(4.2, 1.1, 2.6), bone.lightened(0.05), Vector3(18, 24 * s, 22 * s))
		for i in 6:
			var z := 2.6 + 2.1 * i
			var x : float = (4.6 - 0.44 * i) * s
			b.cone(Vector3(x, 4.9 - 0.02 * i, z), 0.5, 2.6 if i != 4 else 3.8, Color("f4ecd8"), Vector3(180, 0, 0))
			if i > 0:
				b.cone(Vector3((4.2 - 0.52 * i) * s, 2.9, z - 0.8), 0.38, 1.9, Color("f4ecd8"))


const BONE := Color("ffd6c4")


## The dragon's skeleton is the arena itself, so [DragonTombArt] sets it down: the skull in
## the north, its body once round the rim (spine, ribs, a tail that comes back) in 3 parts.
static func skeleton(k: DecorKit) -> void:
	_fades(k.site("DragonKingSkull", Vector3(0, 0, -71.0), 0.0, func(b: DecorKit.Brush) -> void:
		_sub(b, Vector3.ZERO, 0.0, 1.2, func() -> void: _dragon_skull(b, BONE, Color("5a474a"), Color("ffc24a"))),
		0.0))
	# The nearer the skull the bigger the bones, set close together all the way.
	var bones: Array = []
	var t := 0.0
	while t < 1.0:
		var size := lerpf(1.75, 0.30, pow(t, 0.9)) * minf(1.0, 0.7 + t * 6.0)
		bones.append([t, size])
		t += size * (2.5 if k.q > 0 else 4.0) / 374.0
	for part in 3:
		k.site("DragonSpine%d" % part, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			for i in range(bones.size() * part / 3, bones.size() * (part + 1) / 3):
				_joint(b, float(bones[i][0]), float(bones[i][1]), i, 2 if k.q > 0 else 3),
			0.0)


## Joint `i` of the dragon's back, `u` of the way from the neck to the tail's end; every
## `step`th carries a pair of ribs down to the ground.
static func _joint(b: DecorKit.Brush, u: float, size: float, i: int, step: int) -> void:
	var a := -PI * 0.5 + 0.17 + u * 5.75
	var y := (9.6 + sin(u * 19.0) * 3.0) * (1.0 - u * 0.88) + 0.5
	var at := _spot(a, 66.0 + sin(u * 11.0) * 2.0, y)
	var turn := -rad_to_deg(a) - 90.0
	b.shape("rock", at, Vector3(2.7, 2.3, 2.1) * size, BONE if i % 2 else BONE.darkened(0.10), Vector3(0, turn, 0))
	b.shape("crystal", at + Vector3(0, 1.75 * size, 0), Vector3(0.9, 2.8, 0.35) * size, BONE.darkened(0.14), Vector3(0, turn, 16))
	if u <= 0.03 or u >= 0.62 or i % step != 0:
		return
	var girth := sin(clampf(u / 0.64, 0.0, 1.0) * PI) * 3.6 + 2.6
	for s in [-1.0, 1.0]:
		var out := _spot(a, s * girth)
		b.limb([
			at + out * 0.2, at + out * 0.85 + Vector3(0, 0.7 * size, 0), at + out * 1.25 + Vector3(0, -y * 0.30, 0),
			at + out * 1.1 + Vector3(0, -y * 0.72, 0), at + out * 0.5 + Vector3(0, -y * 0.99, 0),
		], 0.42 * size, 0.12, BONE.darkened(0.05), false, 5)


static func _tomb(k: DecorKit) -> void:
	var stone := Color("93787a")
	var dark := Color("5a474a")
	var gold := Color("ff9e42")
	var moss := Color("6e6c38")
	var lit := Color("86f0c8")
	_claim_rim(k)
	# Kerb of the crypt, treasure, coffins with something still alight in them, mushrooms.
	k.site("CryptKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for i in 12:
			var a := TAU * i / 12.0
			_sweep(b, [Vector2(53.8, 0), Vector2(53.8, 0.5), Vector2(55.3, 0.5), Vector2(55.5, 0.0)], a + 0.03, a + TAU / 12.0 - (0.03 if i % 3 else 0.10), 5, stone if i % 2 else stone.darkened(0.08))
			if i % 2 == 0:
				_sweep(b, [Vector2(53.7, 0.44), Vector2(54.2, 0.60), Vector2(55.0, 0.58), Vector2(55.4, 0.3)], a + 0.10, a + 0.36, 4, moss, PLAIN),
		0.0)
	for i in 5:
		var a: float = [-PI * 0.5 - 0.24, -PI * 0.5 + 0.24, -0.75, 0.62, 2.55][i]
		k.site("Treasure%d" % i, _spot(a, 58.8), _inward(a), func(b: DecorKit.Brush) -> void:
			_treasure(b, gold, i)
			b.pool(Vector3(0, 0.12, 1.0), 6.5, Color("ffd070"), 0.22),
			0.0)
	var graves: Array[Transform3D] = []
	for i in 9:
		var a: float = [-2.2, -2.62, 2.95, 2.15, 1.8, 1.32, 1.0, 0.28, -0.38][i]
		graves.append(Transform3D(Basis(Vector3.UP, _inward(a) + k.rng.randf_range(-0.15, 0.15)), _spot(a, 58.6)))
	k.scatter("CoffinStones", _coffin.bind(stone, moss, gold, lit), graves, [], 0.0, 200.0)
	await k.pace()
	var heaps := [[-PI * 0.5 - 0.24, 0.09], [-PI * 0.5 + 0.24, 0.09], [-0.75, 0.09], [0.62, 0.09], [2.55, 0.09]]
	var caps: Array[Transform3D] = _ring(k, k.n(60, 18), 57.0, 1.0, 0.7, 1.7, heaps)
	caps.append_array(_ring(k, k.n(22, 7), 52.8, 0.4, 0.45, 0.8))
	k.scatter("GlowShrooms", _shroom.bind(Color("b868b8"), lit), caps, [], 0.0, 90.0)
	# Crypt towers against the sky, thin mist between the bones.
	k.site("CryptTowers", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for i in 9:
			var a := -2.9 + i * 0.72
			if i == 2:
				continue  # the skull's own sky
			_sub(b, _spot(a, 86.0), _inward(a), 1.0 + 0.18 * (i % 3), func() -> void:
				_bx(b, Vector3(0, 9.0, 0), Vector3(9.0, 18.0, 7.0), dark)
				_bx(b, Vector3(0, 18.3, 0), Vector3(10.4, 1.0, 8.4), stone)
				b.roof(Vector3(0, 21.0, 0), 10.4, 8.4, 4.6, dark.darkened(0.15), 0.2)
				for s in [-1.0, 1.0]:
					_column(b, Vector3(3.6 * s, 0, 3.8), 0.8, 17.6, stone, dark, 6)
				_bx(b, Vector3(0, 6.0, 3.6), Vector3(3.4, 9.0, 0.3), Color("26302a"), Vector3.ZERO, PLAIN)
				b.crystal(Vector3(0, 11.6, 3.8), 0.5, 2.4, Color(lit, 0.6), Vector3.ZERO, true))
		if k.q > 0:
			for h in 4:
				var pts: Array = []
				for j in 9:
					pts.append(_spot(TAU * (h + j / 8.0 * 0.8) / 4.0, 60.5 + sin(j * 1.9) * 1.8, 0.1))
				b.curtain(pts, 5.0, Color("7fe0b0"), Color("4aa888"), 0.10),
		0.0)


# --- Story: the eclipse court ---------------------------------------------------------

## The shadow throne on its dais, facing +z. [StoryChapter2Art] sets it down.
static func throne(b: DecorKit.Brush) -> void:
	var stone := Color("67727e")
	var dark := Color("343a4e")
	var silver := Color("a9bab0")
	var gold := Color("e8d088")
	var lit := Color("b99aff")
	for i in 5:
		_lathe(b, Vector3.ZERO, [Vector2(0.02, 0.7 * (i + 1)), Vector2(10.0 - 1.35 * i, 0.7 * (i + 1)), Vector2(10.0 - 1.35 * i, 0.7 * (i + 1) - 0.25), Vector2(9.8 - 1.35 * i, 0.0)], stone if i % 2 else dark.lightened(0.12), 16)
	_bx(b, Vector3(0, 1.75, 5.9), Vector3(3.6, 0.4, 7.6), Color("5a3fa0"), Vector3(27, 0, 0), PLAIN)
	_bx(b, Vector3(0, 4.7, 0), Vector3(5.0, 2.4, 4.0), dark)
	_bx(b, Vector3(0, 6.0, 0.3), Vector3(4.0, 0.5, 3.4), Color("6a4ab8"), Vector3.ZERO, PLAIN)
	_bx(b, Vector3(0, 9.6, -1.9), Vector3(4.6, 8.4, 0.9), dark)
	_bx(b, Vector3(0, 9.0, -1.4), Vector3(3.4, 6.4, 0.3), Color("6a4ab8"), Vector3.ZERO, PLAIN)
	for s in [-1.0, 1.0]:
		_bx(b, Vector3(2.5 * s, 6.9, 0.2), Vector3(0.9, 1.6, 3.6), stone)
		b.ball(Vector3(2.5 * s, 7.9, 1.9), Vector3.ONE * 1.1, gold)
		b.limb([Vector3(2.4 * s, 12.6, -1.9), Vector3(4.6 * s, 15.0, -2.0), Vector3(4.4 * s, 18.4, -1.7)], 0.7, 0.05, silver, false, 6)
	for i in 9:
		b.crystal(Vector3(0, 12.8, -1.9), 0.42, 7.0 - 0.9 * absf(i - 4.0), silver if i % 2 else dark.lightened(0.2), Vector3(0, 0, (i - 4) * 17.0))
	b.crystal(Vector3(0, 13.0, -1.3), 0.5, 1.8, Color(lit, 0.6), Vector3.ZERO, true)
	for s in [-1.0, 1.0]:
		_brazier(b, Vector3(7.0 * s, 2.1, 4.0), 1.5, dark, silver, Color("9a6aff"), Color("e8dcff"))


static func _throne(k: DecorKit) -> void:
	var stone := Color("67727e")
	var dark := Color("343a4e")
	var silver := Color("a9bab0")
	var lit := Color("b99aff")
	_claim_rim(k)
	# The black sun rises behind the throne (StoryChapter2Art.throne_court).
	var suns := [[Vector3(98, 27, 0), -PI * 0.5, 15.0], [Vector3(-14, 44, -128), 0.0, 24.0]]
	for i in 2:
		k.site("BlackSun%d" % i, suns[i][0], suns[i][1], func(b: DecorKit.Brush) -> void:
			var r := float(suns[i][2])
			_cy(b, Vector3(0, 0, 0.4), r, 0.6, Color("0c0a16"), 12, Vector3(90, 0, 0), PLAIN)
			_cy(b, Vector3(0, 0, 0.42), r, 0.6, Color("0c0a16"), 12, Vector3(90, 0, 15), PLAIN)
			b.ring(Vector3.ZERO, r * 1.02, r * 0.045, Color("fff0d0"), Vector3(90, 0, 0), true)
			var was := b.xform
			b.xform = was * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -0.6))
			b.pool(Vector3.ZERO, r * 2.1, Color("a884ff"), 0.75, 28)
			b.pool(Vector3(0, 0.1, 0), r * 1.45, Color("ffd9a0"), 0.65, 28)
			b.xform = was
			for j in 20:
				var a := TAU * j / 20.0
				b.shape("crystal", Vector3(cos(a), sin(a), 0) * r * (1.22 if j % 2 else 1.32) - Vector3(0, 0, 0.5), Vector3(r * 0.06, r * (0.24 if j % 2 else 0.44), 0.2), Color(Color("ffdca8"), 0.7), Vector3(0, 0, rad_to_deg(a) - 90.0), true),
			0.0)
	await k.pace()
	# A colonnade with crescent capitals and dark banners; the west gate stays open.
	k.site("EclipseKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		_sweep(b, [Vector2(53.8, 0), Vector2(53.8, 0.5), Vector2(55.4, 0.5), Vector2(55.6, 0.0)], 0.0, TAU, 72, stone)
		_sweep(b, [Vector2(54.3, 0.53), Vector2(54.8, 0.53)], 0.0, TAU, 72, silver, PLAIN),
		0.0)
	for i in 18:
		var a := TAU * (i + 0.5) / 18.0
		if absf(angle_difference(a, 0.0)) < 0.25:
			continue
		_fades(k.site("CrescentColumn%d" % i, Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
			var h := 12.0 + 2.0 * (i % 2)
			_sub(b, _spot(a, 60.5), _inward(a), 1.0, func() -> void:
				_column(b, Vector3.ZERO, 1.05, h, stone, silver)
				b.limb([
					Vector3(-0.3, h + 4.4, 0), Vector3(-1.5, h + 3.4, 0), Vector3(-1.6, h + 1.9, 0),
					Vector3(-0.7, h + 0.8, 0), Vector3(0.8, h + 0.7, 0), Vector3(1.8, h + 1.6, 0),
				], 0.12, 0.42, silver, false, 5)
				b.crystal(Vector3(0.3, h + 1.7, 0), 0.42, 1.8, Color(lit, 0.6), Vector3.ZERO, true)
				_banner(b, Vector3(0, h * 0.74, 1.3), 1.7, 5.0, Color("4a3490"), silver))
			var c := TAU * (i + 1.5) / 18.0
			if i % 3 != 1 and absf(angle_difference(c, 0.0)) > 0.25 and absf(angle_difference((a + c) * 0.5, PI)) > 0.1:
				var h2 := 12.0 + 2.0 * ((i + 1) % 2)
				var top := _spot((a + c) * 0.5, 60.5, (h + h2) * 0.5 + 0.9)
				b.limb([_spot(a, 60.5, h + 0.5), top, _spot(c, 60.5, h2 + 0.5)], 0.8, 0.8, dark.lightened(0.1), false, 4, MASONRY),
			0.0))
	await k.pace()
	# Knights of the shadow keep watch north and south.
	var guard: Array[Transform3D] = []
	for c in [-PI * 0.5, PI * 0.5]:
		for o in [-0.52, -0.175, 0.175, 0.52]:
			guard.append(Transform3D(Basis(Vector3.UP, _inward(c + o)).scaled(Vector3.ONE * 0.95), _spot(c + o, 58.0, 1.3)))
	_fading(k, "ShadowKnight", func(b: DecorKit.Brush) -> void:
		_bx(b, Vector3(0, -0.8, 0), Vector3(5.4, 1.2, 5.4), dark.lightened(0.1))
		_bx(b, Vector3(0, -0.1, 0), Vector3(5.8, 0.25, 5.8), silver, Vector3.ZERO, PLAIN)
		_warrior(b, stone.darkened(0.1), dark, silver, 0)
		for s in [-1.0, 1.0]:
			b.ball(Vector3(0.36 * s, 9.35, 0.92), Vector3(0.36, 0.2, 0.2), Color(lit, 0.6), true),
		guard)
	var shards: Array[Transform3D] = _ring(k, k.n(30, 10), 57.0, 0.9, 0.6, 1.3, [[0.0, 0.25], [PI, 0.14]])
	shards.append_array(_ring(k, k.n(26, 8), 71.0, 4.0, 1.6, 3.4, [[0.0, 0.3]]))
	k.scatter("NightCrystals", func(b: DecorKit.Brush) -> void:
		b.crystal(Vector3.ZERO, 0.42, 2.2, Color("8a78d8"), Vector3(6, 0, 8))
		b.crystal(Vector3(0.6, 0, 0.1), 0.28, 1.3, Color("a898e8"), Vector3(0, 0, -22))
		b.crystal(Vector3(-0.5, 0, 0.3), 0.25, 1.1, Color(lit, 0.6), Vector3(20, 0, 20), true)
		b.rock(Vector3(0, 0.1, 0), Vector3(2.0, 0.8, 1.6), dark.lightened(0.1)),
		shards, [], 0.0, 90.0)


# --- Story: the celestial court (the ascension trial) ---------------------------------

static func _wings(b: DecorKit.Brush, color: Color, tip: Color) -> void:
	for s in [-1.0, 1.0]:
		for i in 7:
			var lift := 62.0 - i * 17.0
			b.leaf(Vector3(0.7 * s, 7.6 - 0.25 * i, -1.5), 1.9, 7.6 - 0.55 * i, color if i % 2 else tip, Vector3(-lift, 90.0 * s + 14.0 * s, 0))


static func _cloud(b: DecorKit.Brush) -> void:
	b.add(JapanKit.arrays("ball"), JapanKit.place(Vector3(0, 0.6, 0), Vector3(6.0, 2.6, 3.8), Vector3.ZERO), Color("d8cae6"), false, Callable(), PLAIN)
	b.add(JapanKit.arrays("ball"), JapanKit.place(Vector3(-2.6, 0.2, 0.5), Vector3(4.4, 2.0, 3.2), Vector3.ZERO), Color("bcaed8"), false, Callable(), PLAIN)
	b.add(JapanKit.arrays("ball"), JapanKit.place(Vector3(2.7, 0.3, 0.3), Vector3(4.8, 2.2, 3.2), Vector3.ZERO), Color("c9bbe0"), false, Callable(), PLAIN)
	b.add(JapanKit.arrays("ball"), JapanKit.place(Vector3(0.8, 1.7, -0.3), Vector3(3.6, 2.4, 2.8), Vector3.ZERO), Color("efe0ec"), false, Callable(), PLAIN)


static func _trial(k: DecorKit) -> void:
	var stone := Color("a596bf")
	var warm := Color("cdb094")
	var gold := Color("dfa93c")
	var blue := Color("5f86cc")
	_claim_rim(k)
	# A balustrade round the court.
	k.site("CourtKerb", Vector3.ZERO, 0.0, func(b: DecorKit.Brush) -> void:
		for h in 2:
			var a0 := PI * h + (0.10 if h == 0 else 0.10)
			var a1 := PI * (h + 1) - 0.10
			_sweep(b, [Vector2(53.8, 0), Vector2(53.8, 0.4), Vector2(55.4, 0.4), Vector2(55.6, 0.0)], a0, a1, 40, warm)
			_sweep(b, [Vector2(54.2, 1.25), Vector2(54.1, 1.5), Vector2(55.1, 1.5), Vector2(55.0, 1.25)], a0, a1, 40, warm.lightened(0.1))
			_sweep(b, [Vector2(54.35, 1.52), Vector2(54.85, 1.52)], a0, a1, 40, gold, PLAIN)
			for i in 72:
				_cy(b, _spot(lerpf(a0, a1, (i + 0.5) / 72.0), 54.6, 0.82), 0.2, 0.9, stone, 5)
			for i in 11:
				_sub(b, _spot(lerpf(a0, a1, i / 10.0), 54.6), 0.0, 1.0, func() -> void:
					_bx(b, Vector3(0, 0.95, 0), Vector3(1.3, 1.9, 1.3), warm)
					_bx(b, Vector3(0, 1.95, 0), Vector3(1.6, 0.2, 1.6), gold, Vector3.ZERO, PLAIN)
					for p in 6:
						b.leaf(Vector3(0, 2.0, 0), 0.6, 0.95, Color("f0b8cc") if i % 2 else Color("bcd0f4"), Vector3(-50, p * 60.0, 0))
					b.ball(Vector3(0, 2.3, 0), Vector3.ONE * 0.4, gold)),
		0.0)
	await k.pace()
	# Lotus bases and capitals for the altar's own plain pillars (AscendCelebration.altar).
	k.site("AltarLotus", AscendTrial.ALTAR, 0.0, func(b: DecorKit.Brush) -> void:
		for i in AscendCelebration.PILLARS:
			var a := TAU * float(i) / AscendCelebration.PILLARS
			_sub(b, Vector3(sin(a), 0, cos(a)) * AscendCelebration.ALTAR_RADIUS, a, 1.0, func() -> void:
				_lathe(b, Vector3.ZERO, [Vector2(0.72, 1.0), Vector2(0.95, 0.8), Vector2(1.0, 0.5), Vector2(1.3, 0.35), Vector2(1.35, 0.0)], warm, 8)
				for y in [1.05, 3.6, 6.3]:
					_cy(b, Vector3(0, y, 0), 0.74, 0.22, gold, 10, Vector3.ZERO, PLAIN)
				for p in 6:
					b.leaf(Vector3(0, 6.6, 0), 0.9, 1.5, Color("eeb2c8"), Vector3(-40, p * 60.0, 0))
				_bx(b, Vector3(0, 4.9, 0.72), Vector3(0.5, 0.5, 0.12), blue, Vector3(0, 0, 45), PLAIN)),
		60.0)
	# Lotus-crowned pillars, and the seas of cloud they stand in.
	for tier in 2:
		var h := 13.0 + 3.0 * tier
		var feet: Array[Transform3D] = []
		for i in range(tier, 14, 2):
			var a := TAU * (i + 0.5) / 14.0
			if absf(angle_difference(a, -PI * 0.5)) > 0.3 and absf(angle_difference(a, 0.0)) > 0.25:
				feet.append(Transform3D(Basis(Vector3.UP, _inward(a)), _spot(a, 61.0)))
		_fading(k, "LotusPillar%d_" % tier, func(b: DecorKit.Brush) -> void:
			_column(b, Vector3.ZERO, 1.2, h, warm, gold)
			for p in 8:
				b.leaf(Vector3(0, h + 0.2, 0), 1.7, 2.6, Color("f2c4d4"), Vector3(-34, p * 45.0, 0))
				b.leaf(Vector3(0, h + 0.3, 0), 1.3, 2.3, Color("fae2e8"), Vector3(-62, p * 45.0 + 22.0, 0))
			b.ball(Vector3(0, h + 1.7, 0), Vector3.ONE * 1.5, Color(Color("ffd880"), 0.8), true)
			_banner(b, Vector3(0, h * 0.76, 1.5), 1.8, 5.2, blue, gold),
			feet)
	var sea: Array[Transform3D] = _ring(k, k.n(46, 22), 63.0, 4.0, 1.0, 1.9, [[-PI * 0.5, 0.14], [0.0, 0.12]], 0.0)
	sea.append_array(_ring(k, k.n(34, 14), 78.0, 5.0, 2.0, 3.4, [], 0.0))
	k.scatter("CloudSea", _cloud, sea, [], 0.0, 90.0)
	await k.pace()
	# The gate of heaven in the north between winged guardians; the sun lotus behind the altar.
	_fades(k.site("HeavenGate", Vector3(0, 1.0, -70.0), 0.0, func(b: DecorKit.Brush) -> void:
		for i in 4:
			_bx(b, Vector3(0, -0.6 + 0.7 * i, 6.0 - 1.6 * i), Vector3(34.0 - 2.0 * i, 0.7, 16.0 - 1.6 * i), stone.lightened(0.05 * (i % 2)))
		_sub(b, Vector3(0, 2.0, 0), 0.0, 1.45, func() -> void: _great_gate(b, warm, stone, gold, blue, Color("fff0c0")))
		for s in [-1.0, 1.0]:
			_sub(b, Vector3(23.0 * s, 0, 3.0), 0.0, 1.0, func() -> void:
				_bx(b, Vector3(0, 1.6, 0), Vector3(7.0, 5.0, 7.0), warm)
				_bx(b, Vector3(0, 4.3, 0), Vector3(7.8, 0.5, 7.8), gold, Vector3.ZERO, PLAIN)
				_sub(b, Vector3(0, 4.5, 0), 0.0, 1.35, func() -> void:
					_warrior(b, Color("efe6da"), blue.lightened(0.25), gold, 2)
					_wings(b, Color("fffaf0"), Color("d8e2f8"))
					b.ring(Vector3(0, 10.6, -0.9), 1.9, 0.16, Color(Color("ffe08a"), 0.8), Vector3(90, 0, 0), true))),
		0.0))
	_fades(k.site("SunLotus", _spot(0.0, 68.0), _inward(0.0), func(b: DecorKit.Brush) -> void:
		for i in 3:
			_lathe(b, Vector3.ZERO, [Vector2(0.02, 1.0 * (i + 1)), Vector2(11.0 - 2.0 * i, 1.0 * (i + 1)), Vector2(11.0 - 2.0 * i, 1.0 * (i + 1) - 0.3), Vector2(10.7 - 2.0 * i, 0.0)], warm if i % 2 == 0 else stone, 16)
		for i in 12:
			b.leaf(Vector3(0, 2.8, 0), 4.4, 8.6, Color("f0b8cc"), Vector3(-28, i * 30.0, 0))
			b.leaf(Vector3(0, 3.0, 0), 3.8, 8.0, Color("f8d6e0"), Vector3(-52, i * 30.0 + 15.0, 0))
		for i in 8:
			b.leaf(Vector3(0, 3.2, 0), 3.0, 7.0, Color("fff0ec"), Vector3(-74, i * 45.0, 0))
		var was := b.xform
		b.xform = was * Transform3D(Basis(), Vector3(0, 17.0, -1.0))
		b.ball(Vector3.ZERO, Vector3(7.0, 7.0, 7.0), Color(Color("ffe6a0"), 0.85), true)
		b.ring(Vector3.ZERO, 6.4, 0.5, gold, Vector3(90, 0, 0))
		b.ring(Vector3.ZERO, 9.4, 0.7, gold, Vector3(90, 0, 0))
		for i in 16:
			var a := TAU * i / 16.0
			b.shape("crystal", Vector3(cos(a), sin(a), 0) * (11.6 if i % 2 else 12.6), Vector3(1.1, 3.4 if i % 2 else 5.4, 0.5), gold, Vector3(0, 0, rad_to_deg(a) - 90.0))
			_bx(b, Vector3(cos(a), sin(a), 0) * 7.9, Vector3(0.3, 3.0, 0.3), gold, Vector3(0, 0, rad_to_deg(a) - 90.0), PLAIN)
		b.xform = was,
		0.0))


# --- Maze: the temple gardens ---------------------------------------------------------

## A small beast for the corner pillars of a quadrant's plaza.
static func _maze_beast(b: DecorKit.Brush, q: int, stone: Color, metal: Color, lit: Color) -> void:
	_bx(b, Vector3(0, 0.15, 0), Vector3(2.0, 0.3, 2.0), metal, Vector3.ZERO, PLAIN)
	if q == 0 or q == 3:
		_sub(b, Vector3(0, 0.3, 0), 0.0, 0.34, func() -> void: _tiger(b, stone, metal, metal.lightened(0.2), lit))
	else:
		_sub(b, Vector3(0, 0.3, 0), 0.0, 0.30, func() -> void: _dragon(b, stone, stone.lightened(0.3), metal, lit))


static func _maze(k: DecorKit) -> void:
	MazeLayout.ensure()
	var flowers := [Color("ffb0cc"), Color("ffc860"), Color("cfeaff"), Color("fff0b0")]
	var leaves := [Color("4d8a40"), Color("8a6a34"), Color("4f8a86"), Color("7f8a34")]
	var clump: Array[Transform3D] = []
	var tints: Array[Color] = []
	for q in 4:
		var th: Dictionary = MazeArena.THEMES[q]
		var at := MazeLayout.plaza_center(q + 1)
		var half := float(MazeLayout.PLAZAS[q + 1][2]) * MazeLayout.CELL * 0.5
		var top := MazeLayout.WALL_H + 1.32
		# Beds along the plaza's walls (its gates are in the middle of each side) but by the
		# corner of the warp crystal (Zone._build_maze), a beast on each corner pillar.
		var warp := Vector3(-signf(at.x), 0, -signf(at.z)) * (half - 3.5)
		var free := func(side: int, s: float) -> bool:
			var bed := Basis(Vector3.UP, PI * 0.5 * side) * Vector3(s * (half - 7.0), 0, -half + 1.7)
			return bed.distance_to(warp) > 8.0
		k.site("PlazaGarden%d" % q, at, 0.0, func(b: DecorKit.Brush) -> void:
			for side in 4:
				_sub(b, Vector3.ZERO, PI * 0.5 * side, 1.0, func() -> void:
					for s in [-1.0, 1.0]:
						if not free.call(side, s):
							continue
						var x: float = s * (half - 7.0)
						var z := -half + 1.7
						_bx(b, Vector3(x, 0.16, z), Vector3(6.4, 0.32, 1.5), th.dark)
						_bx(b, Vector3(x, 0.32, z), Vector3(6.6, 0.12, 1.7), th.trim)
						_bx(b, Vector3(x, 0.37, z), Vector3(5.9, 0.10, 1.1), Color("5a4632"), Vector3.ZERO, PLAIN)
						for i in 3:
							b.ball(Vector3(x - 2.0 + 2.0 * i, 0.62, z - 0.15), Vector3(1.5, 0.8, 0.95), (leaves[q] as Color).lightened(0.06 * (i % 2)))
						_bx(b, Vector3(x + 3.5 * s, 0.4, z), Vector3(0.55, 0.8, 0.55), th.stone)
						b.crystal(Vector3(x + 3.5 * s, 0.8, z), 0.17, 0.6, Color(th.glow, 0.7), Vector3.ZERO, true)),
			90.0)
		var posts: Array[Transform3D] = []
		for side in 4:
			var turn := Basis(Vector3.UP, PI * 0.5 * side)
			posts.append(Transform3D(turn * Basis(Vector3.UP, PI * 0.25), at + turn * Vector3(-half, top, -half)))
		_fading(k, "PlazaBeast%d_" % q, _maze_beast.bind(q, (th.stone as Color).lightened(0.25), th.metal, th.glow), posts)
		for side in 4:
			var turn := Basis(Vector3.UP, PI * 0.5 * side)
			for s in [-1.0, 1.0]:
				if not free.call(side, s):
					continue
				for i in 4:
					var p := at + turn * Vector3(s * (half - 7.0) - 2.4 + 1.6 * i, 0.4, -half + 1.95)
					clump.append(k.put(p, k.rng.randf_range(0.75, 1.0)))
					tints.append((flowers[q] as Color).lightened(k.rng.randf() * 0.3))
		await k.pace()
	# Overgrown wall tops: each quadrant's own plant, here and there along the walls.
	if k.q > 0:
		var runs := MazeLayout.segments()
		for i in k.n(170):
			var s: Array = runs[k.rng.randi() % runs.size()]
			var a: Vector3 = s[0]
			var e: Vector3 = s[1]
			var p := a.lerp(e, k.rng.randf_range(0.1, 0.9))
			clump.append(k.put(Vector3(p.x, MazeLayout.WALL_H + 0.24, p.z), k.rng.randf_range(0.9, 1.5)))
			tints.append((flowers[int(s[2])] as Color).lightened(k.rng.randf() * 0.3))
	k.scatter("MazeBlossom", _flower_clump.bind(Color("5f8f46")), clump, tints, 55.0, 54.0)
	await k.pace()
	# Garlands and flower stands at the shrines' four posts.
	var stands: Array[Transform3D] = []
	for i in MazeLayout.safe_count():
		var at := MazeLayout.safe_center(i)
		for j in 4:
			var a := PI * 0.25 + PI * 0.5 * j
			stands.append(Transform3D(Basis(Vector3.UP, _inward(a)), at + _spot(a, 6.6)))
	k.scatter("ShrineOffering", func(b: DecorKit.Brush) -> void:
		_lathe(b, Vector3.ZERO, [Vector2(0.02, 0.62), Vector2(0.5, 0.72), Vector2(0.56, 0.62), Vector2(0.22, 0.25), Vector2(0.4, 0.0)], Color("e8dcc0"), 8)
		for p in 7:
			b.leaf(Vector3(0, 0.62, 0), 0.32, 0.6, Color("ffc4d8") if p % 2 else Color("fff4f0"), Vector3(-42, p * 51.4, 0))
		b.ball(Vector3(0, 0.82, 0), Vector3.ONE * 0.24, Color(Color("ffe9a0"), 0.8), true),
		stands, [], 50.0, 54.0)
