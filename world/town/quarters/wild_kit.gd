extends RefCounted
## Living things and water for the lake village and the glowing wood: shapes drawn with a
## TownKit `k` (its colours, kinds and `at`), and the water they stand round. Each function
## adds to the piece being drawn; `water` puts up a sheet of town_water.gdshader.

const MOSS := Color("86c95e")
const MOSS_LOW := Color("4f9250")
const STONE_COL := Color("d0c9de")
const STONE_LOW := Color("a49cbc")
const MOON := Color("fff1b4")
const PLANK := Color("c59566")

static var _water: ShaderMaterial


## A number 0..1 that is always the same for the same `i` and `s`.
static func dice(i: float, s := 0.0) -> float:
	return fposmod(sin(i * 12.9898 + s * 78.233) * 43758.5453, 1.0)


# --- Water ------------------------------------------------------------------------------------

## A sheet of water: `draw` gets a TownKit whose shapes become water (see the shader: use
## `disc`, `ring_water`, `fall`, `foam` below).
static func water(t: TownBuild, node_name: String, pos: Vector3, draw: Callable, view := TownBuild.FAR) -> MeshInstance3D:
	if _water == null:
		_water = ShaderMaterial.new()
		_water.shader = load("res://shaders/town_water.gdshader")
	var mi := t.piece(node_name, pos, 0.0, draw, {"shadow": false, "view": view})
	mi.material_override = _water
	return mi


## Flat water between the radii of `rows`: [radius, metres to the shore, colour].
static func ring_water(k: TownKit, centre: Vector3, rows: Array, sides := 48, own := 0.0) -> void:
	k.kind = 0.0
	var base := k.v.size()
	for row in rows:
		for i in sides + 1:
			var a := TAU * i / sides
			k._p(centre + Vector3(cos(a) * float(row[0]), 0, sin(a) * float(row[0])), Vector3.UP, Color(row[2] as Color, own), Vector2.ZERO, float(row[1]))
	for j in rows.size() - 1:
		for i in sides:
			var q := base + j * (sides + 1) + i
			k._face(q, q + sides + 1, q + sides + 2, q + 1)


## Falling water `w` wide along `path` (points from the lip down), whiter toward its foot.
static func fall(k: TownKit, path: Array, w: float, col: Color, side := Vector3.RIGHT) -> void:
	k.kind = 1.0
	var face := side.cross(Vector3.UP)
	var base := k.v.size()
	var run := 0.0
	for j in path.size():
		var p: Vector3 = path[j]
		if j > 0:
			run += p.distance_to(path[j - 1])
		var t := float(j) / (path.size() - 1)
		for i in 5:
			var s := i / 4.0 * 2.0 - 1.0
			var out := face * 0.22 * (1.0 - s * s)
			k._p(p + side * s * w * 0.5 * (1.0 + 0.16 * t) + out, face, Color(col, 0.12), Vector2(s * w * 0.5 + 3.0, run), pow(t, 7.0) * 0.8 + (0.55 if absf(s) > 0.9 else 0.0))
	for j in path.size() - 1:
		for i in 4:
			var q := base + j * 5 + i
			k._face(q, q + 1, q + 6, q + 5)


## Churned foam: a disc, solid in the middle, torn at its edge.
static func foam(k: TownKit, centre: Vector3, r: float, squash := 1.0, sides := 14) -> void:
	k.kind = 2.0
	var hub := k._p(centre, Vector3.UP, Color(0.8, 0.95, 1.0, 0.1), Vector2.ZERO, 0.0)
	for i in sides + 1:
		var a := TAU * i / sides
		k._p(centre + Vector3(cos(a) * r, 0, sin(a) * r * squash), Vector3.UP, Color(0.8, 0.95, 1.0, 0.1), Vector2.ZERO, 1.0)
	for i in sides:
		k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 2 + i]))


# --- Stone ------------------------------------------------------------------------------------

## A chunky boulder in flat facets, moss (`moss` 0..1) on what looks up.
static func rock(k: TownKit, centre: Vector3, size: Vector3, seed_value := 0.0, moss := 0.7, col := STONE_COL, sides := 7, rows := 4) -> void:
	var was := k.kind
	k.kind = TownKit.PAINT
	var pts: Array[Vector3] = []
	for r in rows + 1:
		var b := PI * r / rows
		for i in sides:
			var a := TAU * (i + 0.5 * (r % 2)) / sides
			var id := float(r * sides + i) if r > 0 and r < rows else float(r * 100)
			pts.append(Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)) * (0.82 + 0.36 * dice(id, seed_value)) * size * 0.5)
	for r in rows:
		for i in sides:
			var tl := pts[r * sides + (i + 1) % sides]
			var tr := pts[r * sides + i]
			var br := pts[(r + 1) * sides + i]
			var bl := pts[(r + 1) * sides + (i + 1) % sides]
			var cuts: Array = [[tl, br, bl]] if r == 0 else ([[tl, tr, br]] if r == rows - 1 else [[tl, tr, br], [tl, br, bl]])
			for f in cuts.size():
				var p: Array = cuts[f]
				var normal: Vector3 = ((p[2] as Vector3) - p[0]).cross((p[1] as Vector3) - p[0]).normalized()
				var tone := col.darkened(clampf(0.17 - 0.20 * normal.y + 0.10 * dice(r * 7 + i, seed_value + 2.0 + f), 0.0, 1.0))
				if moss > 0.0 and normal.y > 0.95 - 0.6 * moss:
					tone = MOSS_LOW.lerp(MOSS, clampf(normal.y * 0.8 + 0.3 * dice(i, seed_value), 0.0, 1.0))
				k.tri(centre + p[0], centre + p[1], centre + p[2], tone, tone, tone)
	k.kind = was


## A flat stepping stone.
static func slab(k: TownKit, foot: Vector3, r: float, h: float, col := STONE_COL, seed_value := 0.0) -> void:
	k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[r * 1.02, 0.0], [r * 0.93, h], [0.0, h * 1.08]], col.darkened(0.16), 7, col.lightened(0.10), true, Basis(Vector3.UP, seed_value).scaled(Vector3(1.0, 1.0, 0.86))))


## A crescent moon round `centre`, its hollow toward `turn`'s +x, facing its +z.
static func moon(k: TownKit, centre: Vector3, turn: Basis, r: float, thick: float, col := MOON) -> void:
	var pts := []
	var rad := []
	for i in 15:
		var s := i / 14.0
		var a := deg_to_rad(lerpf(52.0, 308.0, s))
		var fat := sin(s * PI)
		pts.append(centre + turn * Vector3(cos(a) * (r - thick * 0.55 * fat), sin(a) * (r - thick * 0.55 * fat), 0))
		rad.append(maxf(0.02, thick * pow(fat, 0.8)))
	k.of(TownKit.MAGIC, func() -> void: k.tube(pts, rad, col, 9))


## A five-pointed star, thick in its middle, facing `turn`'s +z.
static func star(k: TownKit, centre: Vector3, turn: Basis, r: float, col := MOON, points := 5) -> void:
	k.of(TownKit.MAGIC, func() -> void:
		var last := Vector3.ZERO
		for i in points * 2 + 1:
			var a := PI * i / points + PI * 0.5
			var p := centre + turn * (Vector3(cos(a), sin(a), 0) * r * (1.0 if i % 2 == 0 else 0.45))
			if i > 0:
				for s: float in [-1.0, 1.0]:
					k.tri(centre + turn * Vector3(0, 0, s * r * 0.24), last if s > 0.0 else p, p if s > 0.0 else last, col.lightened(0.3), col, col)
			last = p)


# --- On the water -----------------------------------------------------------------------------

## A round leaf on the water with its notch.
static func lily_pad(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		var hub := k._p(Vector3(0, 0.02, 0), Vector3.UP, Color("7ed67a"))
		for i in 10:
			var a := lerpf(0.25, TAU - 0.25, i / 9.0)
			k._p(Vector3(cos(a) * 0.52, 0.045 + 0.02 * sin(a * 4.0), sin(a) * 0.52), Vector3(cos(a) * 0.2, 1, sin(a) * 0.2), Color("3fa968"))
		for i in 9:
			k.ix.append_array(PackedInt32Array([hub, hub + 1 + i, hub + 2 + i])))


## A lotus open on the water, light in its heart.
static func lotus(k: TownKit, col := Color("ff9fce"), heart := Color("ffe9a0")) -> void:
	k.of(TownKit.CRYSTAL, func() -> void:
		for ring: Array in [[8, 0.50, 0.20, 0.0], [7, 0.38, 0.34, 0.4], [5, 0.22, 0.42, 0.1]]:
			for i in int(ring[0]):
				var a: float = TAU * i / int(ring[0]) + float(ring[3])
				var out := Vector3(cos(a), 0, sin(a))
				var side := Vector3(-sin(a), 0, cos(a)) * float(ring[1]) * 0.36
				var r: float = ring[1]
				var h: float = ring[2]
				var mid := out * r * 0.62 + Vector3(0, h * 0.42, 0)
				var tip := out * r + Vector3(0, h, 0)
				var foot := Vector3(0, 0.05, 0)
				k.tri(foot, mid - side, tip, col.darkened(0.05), col, col.lightened(0.45))
				k.tri(foot, tip, mid + side, col.darkened(0.05), col.lightened(0.45), col))
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(0, 0.2, 0), Vector3(0.2, 0.2, 0.2), heart, heart.darkened(0.1), 6, 4))
	k.light(Vector3(0, 0.3, 0), col.lerp(heart, 0.35), 0.55)


## Reeds and cattails standing in the shallows.
static func reeds(k: TownKit) -> void:
	k.sway = 2.0
	k.of(TownKit.PAINT, func() -> void:
		for i in 11:
			var a := i * 2.4
			var foot := Vector3(cos(a), 0, sin(a)) * 0.10 * sqrt(i + 0.5)
			var h := 1.0 + 0.8 * dice(i, 3.0)
			var tip := foot * 2.6 + Vector3(0, h, 0)
			var side := Vector3(-sin(a), 0, cos(a)) * 0.045
			var mid := foot * 1.4 + Vector3(0, h * 0.55, 0)
			k.quad(mid - side, mid + side, foot + side, foot - side, Color("5fb866"), Color("2f7f58"))
			k.tri(mid - side, tip, mid + side, Color("5fb866"), Color("c6ec86"), Color("5fb866"))
		for i in 3:
			var a := i * 2.1 + 0.6
			var foot := Vector3(cos(a), 0, sin(a)) * 0.16
			var h := 1.45 + 0.3 * i
			k.post(foot, foot * 1.5 + Vector3(0, h, 0), 0.018, 0.014, Color("6fb060"), 3)
			k.ball(foot * 1.5 + Vector3(0, h + 0.02, 0), Vector3(0.11, 0.38, 0.11), Color("a8683e"), Color("7a4630"), 5, 4))
	k.sway = 0.0


## A little rowing boat along z, `trim` round its edge, floating at the height of `at`.
static func boat(k: TownKit, length: float, wide: float, col: Color, trim := TownKit.TRIM_GOLD) -> void:
	var rows := 8
	var shape := func(u: float, side: float, deep: float) -> Vector3:
		# u -1..1 along the keel, side -1..1, deep 0 at the gunwale, 1 at the keel.
		var w := wide * 0.5 * pow(maxf(0.0, 1.0 - pow(absf(u), 2.4)), 0.7)
		var lift := 0.42 + 0.34 * pow(absf(u), 3.0)
		return Vector3(side * w * (1.0 - 0.55 * deep * deep), lerpf(lift, -0.12, deep), u * length * 0.5 * (1.0 - 0.10 * deep))
	k.of(TownKit.PAINT, func() -> void:
		for skin in 2:
			var shrink := 1.0 if skin == 0 else 0.90
			for s: float in [-1.0, 1.0]:
				var base := k.v.size()
				for j in rows + 1:
					var u := j / float(rows) * 2.0 - 1.0
					for d in 3:
						var p: Vector3 = shape.call(u * shrink, s * shrink, d * 0.5)
						if skin == 1:
							# The planking inside keeps clear of the hull, most at the keel.
							p = Vector3(p.x * (1.0 - 0.16 * d), maxf(p.y, 0.10), p.z * (1.0 - 0.07 * d))
						var tone: Color = [col.lightened(0.08), col, col.darkened(0.3)][d] if skin == 0 else PLANK.lightened(0.22 - 0.1 * d)
						k._p(p, Vector3(s * (1.0 if skin == 0 else -1.0), 0.35, 0.3 * u), tone)
				for j in rows:
					for d in 2:
						var q := base + j * 3 + d
						k._face(q, q + 1, q + 4, q + 3)
		k.quad(Vector3(-wide * 0.3, 0.11, -length * 0.36), Vector3(wide * 0.3, 0.11, -length * 0.36), Vector3(wide * 0.3, 0.11, length * 0.36), Vector3(-wide * 0.3, 0.11, length * 0.36), PLANK.lightened(0.05))
		for z: float in [-0.22, 0.24]:
			k.box(Vector3(0, 0.34, z * length), Vector3(wide * 0.70, 0.07, 0.3), PLANK.lightened(0.25)))
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			var pts := []
			var rad := []
			for j in rows + 1:
				pts.append(shape.call(j / float(rows) * 2.0 - 1.0, s, 0.0))
				rad.append(0.045)
			k.tube(pts, rad, trim, 4))


## A duck looking along +z, `size` 1 a grown one.
static func duck(k: TownKit, pos: Vector3, yaw: float, size: float, col: Color, head: Color) -> void:
	k.on(pos, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.ball(Vector3(0, 0.12, 0), Vector3(0.44, 0.38, 0.72), col, col.darkened(0.12), 8, 5)
			k.tri(Vector3(-0.12, 0.2, -0.28), Vector3(0, 0.31, -0.47), Vector3(0.12, 0.2, -0.28), col, col.lightened(0.1), col)
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(s * 0.2, 0.17, -0.06), Vector3(0.12, 0.22, 0.46), col.darkened(0.07), col.darkened(0.16), 6, 4)
				k.ball(Vector3(s * 0.09, 0.56, 0.36), Vector3.ONE * 0.055, Color("2a2036"), Color("2a2036"), 5, 3)
			k.tube([Vector3(0, 0.2, 0.2), Vector3(0, 0.36, 0.3), Vector3(0, 0.5, 0.28)], [0.14, 0.10, 0.10], head, 6)
			k.ball(Vector3(0, 0.54, 0.3), Vector3(0.27, 0.26, 0.28), head, head.darkened(0.1), 8, 5)
			k.ball(Vector3(0, 0.5, 0.47), Vector3(0.14, 0.055, 0.2), Color("ffb03a"), Color("f08a2a"), 6, 3)), size)


# --- Plants -----------------------------------------------------------------------------------

## A tuft of long grass, a few flowers in it.
static func tuft(k: TownKit, low: Color, top: Color, cols: Array, blades := 7) -> void:
	k.sway = 1.3
	k.of(TownKit.PAINT, func() -> void:
		for i in blades:
			var a := i * 2.4
			var out := Vector3(cos(a), 0, sin(a))
			var foot := out * 0.09 * sqrt(float(i))
			var side := Vector3(-sin(a), 0, cos(a)) * 0.05
			k.tri(foot - side, foot + out * (0.10 + 0.14 * dice(i, 1.0)) + Vector3(0, 0.30 + 0.24 * dice(i, 2.0), 0), foot + side, low, top, low))
	for i in cols.size():
		var a := i * 2.2 + 0.5
		var p := Vector3(cos(a) * 0.26, 0.34 + 0.12 * dice(i, 5.0), sin(a) * 0.26)
		k.of(TownKit.PAINT, func() -> void:
			k.tri(Vector3(p.x * 0.6 - 0.015, 0, p.z * 0.6), p, Vector3(p.x * 0.6 + 0.015, 0, p.z * 0.6), low, low, low)
			var col: Color = cols[i]
			for j in 5:
				var b := TAU * j / 5.0
				var d := Vector3(cos(b), 0.25, sin(b)) * 0.13
				var s := Vector3(-sin(b), 0, cos(b)) * 0.06
				k.tri(p, p + d - s, p + d + s, col.darkened(0.1), col.lightened(0.18), col)
			k.ball(p + Vector3(0, 0.03, 0), Vector3.ONE * 0.07, Color("ffe27a"), Color("ffc84a"), 4, 3))
	k.sway = 0.0


## Three small toadstools together.
static func toadstools(k: TownKit, cap: Color, glow := false) -> void:
	for s: Array in [[Vector3(0, 0, 0), 0.30, 0.62], [Vector3(0.36, 0, 0.12), 0.20, 0.40], [Vector3(-0.16, 0, 0.33), 0.15, 0.27]]:
		var foot: Vector3 = s[0]
		var r: float = s[1]
		var h: float = s[2]
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[r * 0.34, 0.0], [r * 0.24, h * 0.75]], TownKit.IVORY.darkened(0.08), 5, TownKit.IVORY))
		k.of(TownKit.CRYSTAL if glow else TownKit.PAINT, func() -> void: k.lathe(foot + Vector3(0, h * 0.72, 0), [[r * 0.2, 0.03], [r, 0.0], [r * 0.82, r * 0.5], [0.0, r * 0.82]], cap.darkened(0.1), 7, cap.lightened(0.16)))
		k.of(TownKit.MAGIC if glow else TownKit.PAINT, func() -> void:
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				k.ball(foot + Vector3(cos(a) * r * 0.66, h * 0.72 + r * 0.56, sin(a) * r * 0.66), Vector3(0.26, 0.16, 0.26) * r, Color("fff6e6"), Color("fff6e6"), 4, 2))
