extends RefCounted
## หุบผาผลึก (crystal_valley) and วิหารฟ้า (sky_citadel): beasts wearing cut crystal, and the
## winged people, pegasi and cloud folk of a marble temple in the sky.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["crystal_husky", "crystal_wolf", "crystal_bull", "crystal_alpaca", "crystal_yeti", "crystal_fang", "crystal_behemoth", "crystal_horn_king",
	"sky_pegasus", "sky_cloud_alpaca", "sky_warden", "sky_oracle", "sky_wind_spirit", "sky_storm_pegasus", "sky_high_warden", "sky_celestial_king"]

const X := Vector3.RIGHT
const UP := Vector3.UP
const FWD := Vector3.BACK

const INK := Color("241a38")
# Cut crystal, root to tip: the valley's azure, rose and violet.
const AZURE := [Color("2a78c8"), Color("54c4e8"), Color("c8f4fa")]
const ROSE := [Color("a8347e"), Color("ea6ca4"), Color("fcc8dc")]
const VIOLET := [Color("4a34a8"), Color("8a6ce0"), Color("d8c8fa")]
const DIAMOND := [Color("7a8cc8"), Color("b4c8ea"), Color("eaf4fa")]
const GOLD := Color("cf922c")
const GOLD_HI := Color("eebc52")
const GOLD_LOW := Color("8e5a1a")


# ---------------------------------------------------------------------------
# Tools of this file
# ---------------------------------------------------------------------------

## A skin through rows of points, smooth, facing away from `mids` (a point inside each row).
func _sheet(s: T, rows: Array, tones: Array, mids: Array, wrap := false) -> void:
	var n: int = (rows[0] as PackedVector3Array).size()
	var last := rows.size() - 1
	var base := s.verts.size()
	for i in last + 1:
		var row: PackedVector3Array = rows[i]
		var before: PackedVector3Array = rows[maxi(i - 1, 0)]
		var after: PackedVector3Array = rows[mini(i + 1, last)]
		var pole := row[0].distance_squared_to(row[n / 2]) < 1e-7 and row[0].distance_squared_to(row[n / 4]) < 1e-7
		for j in n:
			var nn := (row[j] - (mids[i] as Vector3)).normalized()
			if not pole:
				var across := row[(j + 1) % n if wrap else mini(j + 1, n - 1)] - row[(j + n - 1) % n if wrap else maxi(j - 1, 0)]
				var c := across.cross(after[j] - before[j])
				if c.length_squared() > 1e-14:
					c = c.normalized()
					nn = c if c.dot(row[j] - (mids[i] as Vector3)) >= 0.0 else -c
			s.verts.append(row[j])
			s.norms.append(nn)
			s.cols.append(tones[i][j])
	for i in last:
		for j in (n if wrap else n - 1):
			var a := base + i * n + j
			var b := base + i * n + (j + 1) % n
			s.idx.append_array([a, a + n, b, b, a + n, b + n])


static func _dir(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))


## A closed skin round `c`: pt(direction) -> offset, tone(direction) -> Color.
func _skin(s: T, c: Vector3, pt: Callable, tone: Callable, rows := 15, cols := 22) -> void:
	var grid := []
	var tones := []
	var mids := []
	for i in rows + 1:
		var th := PI * float(i) / float(rows)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in cols:
			var a := TAU * float(j) / float(cols)
			var d := Vector3(sin(th) * cos(a), sin(th) * sin(a), cos(th))
			row.append(c + (pt.call(d) as Vector3))
			col.append(tone.call(d))
		grid.append(row)
		tones.append(col)
		mids.append(c)
	_sheet(s, grid, tones, mids, true)


## A muzzled head's skin: an ellipsoid `a` with a snout pushed `out` (its middle `down` the
## face, `wide` round) and full cheeks.
static func _muzzled(a: Vector3, out: float, down := 0.34, wide := 0.12, cheek := 0.05, lift := 0.0) -> Callable:
	return func(d: Vector3) -> Vector3:
		var p := d / sqrt(d.x * d.x / (a.x * a.x) + d.y * d.y / (a.y * a.y) + d.z * d.z / (a.z * a.z))
		var m := exp(-(d - Vector3(0, -down, sqrt(1.0 - down * down))).length_squared() / wide)
		var side := 1.0 if d.x >= 0.0 else -1.0
		var ck := smoothstep(0.0, 0.25, absf(d.x)) * exp(-(d - Vector3(side * 0.74, -0.46, 0.49)).length_squared() / 0.2)
		return p + Vector3(d.x * 0.03, lift * out, out) * m + Vector3(side * cheek, -cheek * 0.4, cheek * 0.2) * ck


## A marking laid on a _skin: `half` its outline from the top of the middle line round one
## side to the bottom (yaw, pitch degrees), mirrored; tone(yaw, pitch) -> Color.
func _mask(s: T, c: Vector3, pt: Callable, half: Array, mid: Vector2, tone: Callable, lift := 0.007, mirrored := true) -> void:
	var line := PackedVector2Array()
	var last := half.size() - 1
	for i in last:
		var a: Vector2 = half[i]
		var b: Vector2 = half[i + 1]
		var pre: Vector2 = half[i - 1] if i > 0 else (half[1] * Vector2(-1, 1) if mirrored else a)
		var post: Vector2 = half[i + 2] if i + 2 <= last else (half[last - 1] * Vector2(-1, 1) if mirrored else b)
		line.append(a)
		line.append(a.cubic_interpolate(b, pre, post, 0.5))
	line.append(half[last])
	if mirrored:
		for i in range(line.size() - 2, 0, -1):
			line.append(line[i] * Vector2(-1, 1))
	var grid := []
	var tones := []
	var mids := []
	for h: float in [1.0, 0.95, 0.8, 0.6, 0.38, 0.0]:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for q in line:
			var at := mid + (q - mid) * h
			var d := _dir(at.x, at.y)
			row.append(c + (pt.call(d) as Vector3) + d * (lift if h < 1.0 else -0.004))
			col.append(tone.call(at.x, at.y))
		grid.append(row)
		tones.append(col)
		mids.append(c)
	_sheet(s, grid, tones, mids, true)


## The barrel of a beast: keys [z, centre height, half width, up, down], rump to breast.
func _barrel(s: T, keys: Array, top: Color, mid: Color, low: Color, sides := 18, rows := 13) -> void:
	var rings := []
	for i in rows + 1:
		var z := lerpf(keys[0][0], keys[keys.size() - 1][0], 0.5 - 0.5 * cos(PI * float(i) / float(rows)))
		var k := T.sample(keys, z)
		rings.append({"c": Vector3(0, k[1], z), "u": X * float(k[2]), "w": UP * float(k[3]), "w2": UP * float(k[4]), "top": top, "mid": mid, "low": low})
	s.loft(rings, sides)


## A point of the barrel's skin at z, angle `a` degrees (0 its left flank, 90 the spine).
static func _on(keys: Array, z: float, a: float, k := 1.0) -> Vector3:
	var r := T.sample(keys, z)
	var sn := sin(deg_to_rad(a))
	return Vector3(float(r[2]) * cos(deg_to_rad(a)) * k, float(r[1]) + float(r[3] if sn >= 0.0 else r[4]) * sn * k, z)


## The same point `lift` off the skin, square to it.
static func _off(keys: Array, z: float, a: float, lift: float) -> Vector3:
	var r := T.sample(keys, z)
	var sn := sin(deg_to_rad(a))
	var n := Vector3(cos(deg_to_rad(a)) / float(r[2]), sn / float(r[3] if sn >= 0.0 else r[4]), 0).normalized()
	var t := (_on(keys, z + 0.01, a) - _on(keys, z - 0.01, a)).normalized()
	return _on(keys, z, a) + (n - t * n.dot(t)).normalized() * lift


## A cloth, belly or plate over the barrel from z0 to z1, angles a0..a1 at each end of the
## way given by edge(h) -> Vector2(a0, a1); lifted by k (1.05: a twentieth of its girth). tone(h, u) -> Color.
func _shell(s: T, keys: Array, z0: float, z1: float, edge: Callable, k: float, tone: Callable, rows := 12, cols := 12) -> void:
	var grid := []
	var tones := []
	var mids := []
	for i in rows + 1:
		var h := float(i) / float(rows)
		var z := lerpf(z0, z1, h)
		var span: Vector2 = edge.call(h)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in cols + 1:
			var u := float(j) / float(cols)
			var rim := i == 0 or i == rows or j == 0 or j == cols
			row.append(_off(keys, z, lerpf(span.x, span.y, u), 0.004 if rim else (k - 1.0) * 0.42))
			col.append(tone.call(h, u))
		grid.append(row)
		tones.append(col)
		mids.append(Vector3(0, T.sample(keys, z)[1], z))
	_sheet(s, grid, tones, mids)


## A leg from inside the body down: keys [below the hip, z, half width, half depth, colour].
func _leg(s: T, tag: String, hip: Vector3, keys: Array, sides := 12, parent := "body") -> void:
	s.bone("leg_" + tag, parent, hip)
	var rings := []
	for k: Array in keys:
		rings.append({"c": hip + Vector3(0, k[0], k[1]), "u": X * float(k[2]), "w": FWD * float(k[3]), "col": k[4]})
	s.loft(rings, sides)


## A soft paw standing at `at` (on the ground): toe lines, `claw` colour for claws.
func _paw(s: T, at: Vector3, r: Vector3, top: Color, low: Color, line: Color, claw := Color.TRANSPARENT) -> void:
	s.ball(at + Vector3(0, r.y * 0.86, 0), r, top, low, 12, 6)
	for side: float in [-1.0, 1.0]:
		var path := []
		for i in 4:
			var e := deg_to_rad(lerpf(50.0, -8.0, float(i) / 3.0))
			path.append(at + Vector3(side * r.x * 0.32, r.y * 0.86 + sin(e) * r.y * 0.97, cos(e) * r.z * 0.96))
		s.tube(path, [Vector2(0.004, 0.004), Vector2(0.009, 0.008), Vector2(0.009, 0.008), Vector2(0.004, 0.004)], [line], 4, FWD)
	if claw.a > 0.0:
		for k in 3:
			var x := (float(k) - 1.0) * r.x * 0.62
			s.spike(at + Vector3(x, r.y * 0.55, r.z * (0.92 - absf(float(k) - 1.0) * 0.12)), Vector3(x * 0.6, -0.25, 1), Vector3(0, -0.4, 0), r.z * 0.5, r.x * 0.2, claw.darkened(0.1), claw.lightened(0.3), 3, 6)


## A hoof on the ground at `at`, r its foot's radius.
func _hoof(s: T, at: Vector3, r: float, tall: float, top: Color, low: Color) -> void:
	var rings := []
	for k: Array in [[1.0, 0.74, top.darkened(0.15)], [0.96, 0.9, top], [0.5, 1.0, top.lerp(low, 0.4)], [0.08, 1.08, low], [0.0, 1.02, low], [0.0, 0.01, low]]:
		rings.append({"c": at + UP * tall * float(k[0]), "u": X * r * float(k[1]), "w": FWD * r * 1.12 * float(k[1]), "col": k[2]})
	s.loft(rings, 12)


## A lock of mane or a flame: a leaf along p0-p1-p2-p3, its flat side to `face`, bright down
## the middle (core) and deeper at its edges.
func _lock(s: T, p: Array, face: Vector3, width: float, thick: float, edge0: Color, edge1: Color, core0: Color, core1: Color, steps := 6, root := 0.5, sides := 6) -> void:
	var a: Vector3 = p[0]
	var b: Vector3 = p[1]
	var c: Vector3 = p[2]
	var d: Vector3 = p[3]
	var rings := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		var t := a.bezier_derivative(b, c, d, clampf(h, 0.02, 0.98)).normalized()
		var w := (face - t * face.dot(t)).normalized()
		var r := (root + (1.0 - root) * sin(minf(h / 0.4, 1.0) * PI * 0.5)) * pow(1.0 - pow(h, 1.9), 0.9) + 0.004
		rings.append({"c": a.bezier_interpolate(b, c, d, h), "u": w.cross(t) * width * r, "w": w * thick * r,
			"top": core0.lerp(core1, h), "mid": edge0.lerp(edge1, h), "low": edge0.lerp(edge1, h).darkened(0.1)})
	s.loft(rings, sides)


## One cut crystal: a prism from `root` along `dir`, its shoulder at `waist`, each facet its
## own tone. ramp: [root, middle, tip] colours.
func _shard(s: T, root: Vector3, dir: Vector3, length: float, radius: float, ramp: Array, sides := 6, turn := 0.3, waist := 0.62) -> void:
	dir = dir.normalized()
	var x := dir.cross(FWD if absf(dir.z) < 0.9 else X).normalized()
	var y := dir.cross(x).normalized()
	var foot := []
	var hip := []
	for j in sides + 1:
		var a := turn + TAU * float(j) / float(sides)
		var out := x * cos(a) + y * sin(a)
		foot.append(root + out * radius * 0.72)
		hip.append(root + dir * length * (waist + 0.07 * sin(a * 2.0 + turn)) + out * radius)
	var tip := root + dir * length + (x * cos(turn) + y * sin(turn)) * radius * 0.25
	var cut := [0.12, -0.1, 0.22, 0.0, -0.16, 0.08, 0.16, -0.06]
	for j in sides:
		var tone: float = cut[j % cut.size()]
		for face: Array in [[foot[j], foot[j + 1], hip[j], hip[j + 1]], [hip[j], hip[j + 1], tip]]:
			var n := ((face[1] as Vector3) - (face[0] as Vector3)).cross((face[2] as Vector3) - (face[0] as Vector3)).normalized()
			if n.dot((face[0] as Vector3) - root - dir * ((face[0] as Vector3) - root).dot(dir)) < 0.0:
				n = -n
			var base := s.verts.size()
			for p: Vector3 in face:
				var h := clampf((p - root).dot(dir) / length, 0.0, 1.0)
				var col: Color = (ramp[0] as Color).lerp(ramp[1], minf(h * 1.7, 1.0)).lerp(ramp[2], smoothstep(0.55, 1.0, h))
				s.verts.append(p)
				s.norms.append(n)
				s.cols.append(col.lightened(tone) if tone >= 0.0 else col.darkened(-tone))
			s.idx.append_array([base, base + 1, base + 2])
			if face.size() == 4:
				s.idx.append_array([base + 1, base + 3, base + 2])


## A tuft of crystals growing out of a skin at `at` along `n`: one tall, `count` leaning round.
func _cluster(s: T, at: Vector3, n: Vector3, size: float, ramp: Array, count := 4, spread := 0.75, turn := 0.4, lean := Vector3.ZERO) -> void:
	n = n.normalized()
	var x := n.cross(FWD if absf(n.z) < 0.9 else X).normalized()
	var y := n.cross(x).normalized()
	_shard(s, at - n * size * 0.15, n + lean, size * 1.15, size * 0.2, ramp, 6, turn)
	for i in count:
		var a := turn + TAU * float(i) / float(count)
		var out := x * cos(a) + y * sin(a)
		var k := 0.62 + 0.2 * sin(float(i) * 2.3 + turn)
		_shard(s, at + out * size * 0.15 - n * size * 0.12, n + out * spread + lean, size * k, size * 0.15, ramp, 5, a)


## A round body cut like a gem: flat facets, each its own tone.
func _gem(s: T, c: Vector3, r: Vector3, top: Color, low: Color, sides := 10, bands := 6, jitter := 0.12, turn := 0.0) -> void:
	var pts := []
	for i in bands + 1:
		var phi := PI * float(i) / float(bands)
		var row := []
		for j in sides + 1:
			var a := TAU * (float(j % sides) + 0.5 * float(i % 2)) / float(sides) + turn
			row.append(Vector3(cos(a) * sin(phi), cos(phi), sin(a) * sin(phi)))
		pts.append(row)
	for i in bands:
		for j in sides:
			var q := [pts[i][j], pts[i][j + 1], pts[i + 1][j], pts[i + 1][j + 1]]
			var tris := [[q[0], q[1], q[2]], [q[1], q[3], q[2]]] if i % 2 == 0 else [[q[0], q[1], q[3]], [q[0], q[3], q[2]]]
			for t in 2:
				var tri: Array = tris[t]
				var m: Vector3 = ((tri[0] as Vector3) + (tri[1] as Vector3) + (tri[2] as Vector3)) / 3.0
				if (tri[0] as Vector3).distance_to(tri[1]) < 0.001 or (tri[1] as Vector3).distance_to(tri[2]) < 0.001 or (tri[0] as Vector3).distance_to(tri[2]) < 0.001:
					continue
				var tone := sin(float(i * 7 + j * 3 + t * 5) * 1.7) * jitter
				var col := low.lerp(top, 0.5 + 0.5 * m.y)
				col = col.lightened(tone) if tone >= 0.0 else col.darkened(-tone)
				var base := s.verts.size()
				var n := ((tri[1] as Vector3) * r - (tri[0] as Vector3) * r).cross((tri[2] as Vector3) * r - (tri[0] as Vector3) * r).normalized()
				if n.dot(m) < 0.0:
					n = -n
				for p: Vector3 in tri:
					s.verts.append(c + p * r)
					s.norms.append(n)
					s.cols.append(col)
				s.idx.append_array([base, base + 1, base + 2])


## A soft cupped ear from `root` along `dir`, its hollow turned to `face`.
func _ear(s: T, root: Vector3, dir: Vector3, face: Vector3, length: float, wide: float, back: Color, tip: Color, inner: Color, inner_low: Color, curl := 0.0) -> void:
	dir = dir.normalized()
	face = (face - dir * face.dot(dir)).normalized()
	var across := face.cross(dir).normalized()
	var rings := []
	var hollow := []
	for k: Array in [[-0.16, 0.6], [0.0, 0.86], [0.22, 1.0], [0.46, 0.92], [0.7, 0.64], [0.88, 0.32], [1.0, 0.02]]:
		var h := float(k[0])
		var r := float(k[1]) * wide
		var c := root + dir * length * h + face * curl * length * h * h
		var tone := back.lerp(tip, smoothstep(0.45, 0.9, h))
		rings.append({"c": c, "u": across * r, "w": face * r * 0.4, "col": tone})
		if h < 0.95:
			hollow.append({"c": c + face * r * 0.26, "u": across * r * 0.66, "w": face * r * 0.2, "col": inner_low.lerp(inner, clampf(h * 1.6, 0.0, 1.0))})
	s.loft(rings, 8)
	hollow.append({"c": root + dir * length * 0.95 + face * (curl * length * 0.9 + wide * 0.03), "u": across * 0.004, "w": face * 0.003, "col": inner})
	s.loft(hollow, 6)


## A bushy tail on bones tail, tail2, tail3 along `path`, locks standing off it.
func _brush(s: T, path: Array, radii: Array, tones: Array, lock: Color, lock_tip: Color, count := 5, parent := "body") -> void:
	var w := []
	for r: float in radii:
		w.append(Vector2(r, r))
	s.flex(["tail", "tail2", "tail3"], parent, path, w, tones, 12)
	var last := path.size() - 1
	for i in range(1, last):
		s.bone(["tail", "tail2", "tail3"][mini(int(float(i) * 3.0 / float(last)), 2)])
		var along := ((path[i + 1] as Vector3) - (path[i - 1] as Vector3)).normalized()
		var u := along.cross(X if absf(along.x) < 0.8 else UP).normalized()
		var v := along.cross(u)
		var r: float = radii[i]
		for n in count:
			var a := TAU * (float(n) + 0.5 * float(i % 2)) / float(count)
			var out := u * cos(a) + v * sin(a)
			s.tuft((path[i] as Vector3) + out * r * 0.6 - along * r * 0.4, (along + out * 0.42).normalized(), -out * 0.18, r * (2.5 + 0.35 * sin(float(n) * 2.7 + float(i))), Vector2(r * 0.66, r * 0.34), lock, lock_tip, out.cross(along), 4, 5)


## A little nose and the smile under it, on the skin sculpted since `first`.
func _nose(s: T, at: Vector3, r: Vector3, col := INK) -> void:
	s.gloss(0.7)
	s.ball(at, r, col.lightened(0.18), col, 12, 7)
	s.gloss(0.0)


func _smile(s: T, c: Vector3, r: Vector3, pitch: float, half: float, drop: float, width: float, col := INK) -> void:
	s.paint(T.UNLIT)
	s.line_on(c, r, 0, pitch, PackedVector2Array([Vector2(0, drop * 1.7), Vector2(0, drop * 0.2)]), width, col, false)
	for side: float in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 7:
			var h := float(i) / 6.0
			pts.append(Vector2(side * half * h, drop * (0.2 - 1.2 * sin(h * PI * 0.72) + 0.9 * h * h)))
		s.line_on(c, r, 0, pitch, pts, width, col)
	s.paint(T.LIT)


static func _flake(size: float) -> PackedVector2Array:
	return T.star(6, size, size * 0.34)


## A crystal horn or claw: a cut tube along `path` running out in a point, ramp as _shard's.
func _cut_horn(s: T, path: Array, radii: Array, ramp: Array, sides := 6, turn := 0.3) -> void:
	var rows := []
	var last := path.size() - 1
	for i in last + 1:
		var t := ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var x := t.cross(FWD if absf(t.z) < 0.9 else X).normalized()
		var y := t.cross(x).normalized()
		var row := []
		for j in sides + 1:
			var a := turn + TAU * float(j) / float(sides)
			row.append((path[i] as Vector3) + (x * cos(a) + y * sin(a)) * maxf(radii[i], 0.001))
		rows.append(row)
	var cut := [0.12, -0.1, 0.22, 0.0, -0.16, 0.08, 0.16, -0.06]
	for i in last:
		var h0 := float(i) / float(last)
		var h1 := float(i + 1) / float(last)
		for j in sides:
			var q := [rows[i][j], rows[i][j + 1], rows[i + 1][j], rows[i + 1][j + 1]]
			var n := ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[2] as Vector3) - (q[0] as Vector3)).normalized()
			if n.dot((q[0] as Vector3) + (q[1] as Vector3) - (path[i] as Vector3) * 2.0) < 0.0:
				n = -n
			var tone: float = cut[(j + i) % cut.size()]
			var base := s.verts.size()
			for k in 4:
				var h := h0 if k < 2 else h1
				var col: Color = (ramp[0] as Color).lerp(ramp[1], minf(h * 1.8, 1.0)).lerp(ramp[2], smoothstep(0.5, 1.0, h))
				s.verts.append(q[k])
				s.norms.append(n)
				s.cols.append(col.lightened(tone) if tone >= 0.0 else col.darkened(-tone))
			s.idx.append_array([base, base + 1, base + 2])
			if i < last - 1:
				s.idx.append_array([base + 1, base + 3, base + 2])


# ---------------------------------------------------------------------------
# crystal_valley
# ---------------------------------------------------------------------------

## A fluffy husky pup in a rose scarf, snow crystals growing out of its back and curled tail.
func crystal_husky(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("d8f0ff")
	var coat := Color("4a5272")
	var dark := Color("2d3250")
	var cream := Color("bcc6dc")
	var cream_low := Color("93a2cc")
	var body := [[-0.56, 0.66, 0.02, 0.02, 0.02], [-0.52, 0.66, 0.15, 0.14, 0.15], [-0.42, 0.65, 0.27, 0.25, 0.25], [-0.25, 0.63, 0.33, 0.31, 0.3], [0.0, 0.63, 0.33, 0.31, 0.29], [0.2, 0.65, 0.34, 0.33, 0.31], [0.36, 0.69, 0.31, 0.33, 0.32], [0.47, 0.72, 0.21, 0.23, 0.22], [0.54, 0.73, 0.02, 0.02, 0.02]]
	_barrel(s, body, dark, coat, cream_low)
	_shell(s, body, -0.52, 0.53, func(h: float) -> Vector2:
		var half := 60.0 + 24.0 * smoothstep(0.7, 1.0, h) + 40.0 * smoothstep(0.2, 0.0, h)
		return Vector2(270.0 - half, 270.0 + half), 1.03, func(_h: float, u: float) -> Color: return cream.lerp(cream_low, absf(u * 2.0 - 1.0) * 0.7), 14, 10)
	for f: Array in [["fl", 0.19, 0.3], ["fr", -0.19, 0.3], ["bl", 0.2, -0.3], ["br", -0.2, -0.3]]:
		var hip := Vector3(f[1], 0.54, f[2])
		var hind := float(f[2]) < 0.0
		var wide := 1.18 if hind else 1.0
		_leg(s, f[0], hip, [[0.16, 0, 0.04, 0.05, coat], [0.1, 0, 0.12 * wide, 0.14 * wide, coat], [-0.06, 0, 0.14 * wide, 0.17 * wide, coat], [-0.2, 0, 0.12, 0.135, coat], [-0.24, 0, 0.115, 0.13, coat], [-0.24, 0, 0.128, 0.143, cream], [-0.36, 0, 0.12, 0.13, cream], [-0.46, 0, 0.115, 0.12, cream_low]])
		_paw(s, hip + Vector3(0, -0.54, 0.05), Vector3(0.145, 0.1, 0.18), cream, cream_low, Color("5a6aa0"))
	# The curled tail, a tip of white, and a sprig of crystal in it.
	_brush(s, [Vector3(0, 0.78, -0.44), Vector3(0, 0.92, -0.62), Vector3(0.0, 1.14, -0.7), Vector3(0.02, 1.34, -0.6), Vector3(0.05, 1.4, -0.4), Vector3(0.09, 1.3, -0.24)], [0.09, 0.15, 0.19, 0.19, 0.14, 0.02], [coat, coat, coat, dark, cream, cream], coat, cream)
	# Snow crystals on the back.
	s.bone("body")
	s.gloss(0.45)
	_cluster(s, Vector3(0, 0.93, -0.08), Vector3(0, 1, -0.15), 0.5, AZURE, 5, 0.85, 0.5)
	_cluster(s, Vector3(0.0, 0.9, -0.36), Vector3(0, 0.9, -0.6), 0.3, AZURE, 4, 0.8, 1.2)
	for side: float in [-1.0, 1.0]:
		_shard(s, _on(body, 0.22, 90.0 - side * 52.0, 0.94), Vector3(side, 1.0, -0.1), 0.34, 0.075, AZURE, 6, 0.4)
		_shard(s, _on(body, 0.12, 90.0 - side * 66.0, 0.94), Vector3(side, 0.55, -0.3), 0.24, 0.06, AZURE, 5, 0.9)
	s.gloss(0.0)
	# Neck, a rose scarf with two tails, a snowflake charm.
	var c := Vector3(0, 1.2, 0.42)
	s.bone("body")
	s.tube([Vector3(0, 0.72, 0.2), Vector3(0, 0.9, 0.3), Vector3(0, 1.1, 0.38)], [Vector2(0.3, 0.3), Vector2(0.27, 0.27), Vector2(0.25, 0.25)], [coat], 16)
	var red := Color("d84a72")
	var red_low := Color("9c2a58")
	s.ring(Vector3(0, 0.88, 0.32), Vector3(0, 1, 0.45), 0.29, 0.085, red, red_low, 18, 6)
	s.ball(Vector3(0.13, 0.82, 0.62), Vector3(0.08, 0.075, 0.06), red, red_low, 10, 6)
	s.bone("sway_scarf", "body", Vector3(0.13, 0.82, 0.62))
	for t: Array in [[0.16, 0.3, 0.12], [-0.1, 0.26, 0.05]]:
		_lock(s, [Vector3(0.13, 0.82, 0.63), Vector3(0.14 + float(t[0]) * 0.3, 0.76, 0.7), Vector3(0.14 + float(t[0]) * 0.7, 0.66, 0.72), Vector3(0.14 + float(t[0]), 0.84 - float(t[1]), 0.72)], FWD, 0.075, 0.025, red_low, red, red, red.lightened(0.15), 4, 0.6)
	# The head.
	s.bone("head", "body", Vector3(0, 0.98, 0.34))
	var a := Vector3(0.47, 0.42, 0.42)
	var pt := _muzzled(a, 0.14, 0.27, 0.11, 0.05)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return cream if d.z > 0.72 and d.y < 0.06 else coat.lerp(dark, smoothstep(0.1, 0.9, d.y - d.z * 0.2)))
	var blush := Color("e08aa4")
	_mask(s, c, pt, [Vector2(0, 4), Vector2(8, 12), Vector2(19, 24), Vector2(33, 25), Vector2(46, 12), Vector2(60, 4), Vector2(74, -10), Vector2(80, -28), Vector2(70, -48), Vector2(45, -66), Vector2(20, -76), Vector2(0, -79)], Vector2(0, -26),
		func(yaw: float, pitch: float) -> Color:
			var k := Vector2((absf(yaw) - 50.0) / 15.0, (pitch + 24.0) / 10.0).length_squared()
			return cream.lerp(cream_low, smoothstep(-30.0, -75.0, pitch)).lerp(blush, 0.85 * exp(-k)))
	s.cling(skin)
	s.eyes("head", c, a, 26, -2, 0.125, Color("1f5fb0"), Color("6fe0f4"))
	s.mouth(c, a, 0, -22, 0.24, 0.24, 2)
	s.paint(T.GLOW)
	s.patch(c, a, 0, 42, _flake(0.21), Color("e8fcff"), Color("9ce8fa"), 0.012, 2)
	s.paint(T.LIT)
	s.cling()
	_nose(s, c + (pt.call(_dir(0, -7)) as Vector3), Vector3(0.066, 0.048, 0.045))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for k: Array in [[84.0, -2.0, 0.26, coat, cream_low, 0.12], [86.0, -20.0, 0.32, cream_low, cream, -0.12], [74.0, -38.0, 0.28, cream_low, cream, -0.45]]:
			var d := _dir(side * float(k[0]), k[1])
			s.tuft(c + (pt.call(d) as Vector3) * 0.86, Vector3(side * 0.9, k[5], -0.35).normalized(), Vector3(0, 0.12, -0.15), k[2], Vector2(0.09, 0.05), k[3], k[4], FWD, 4, 6)
		s.bone("ear_" + tag, "head", c + _dir(side * 42, 55) * 0.4)
		_ear(s, c + _dir(side * 42, 55) * 0.38, Vector3(side * 0.42, 1, -0.05), Vector3(side * 0.35, 0, 1), 0.38, 0.145, coat, dark, Color("e8a0b8"), Color("a85c8c"), 0.08)
		s.bone("head")


## An indigo hunter, lean and low, with long fangs of blue crystal and a crystal mohawk.
func crystal_wolf(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("a8b8ff")
	s.rim_amount = 0.5
	var coat := Color("4640a4")
	var dark := Color("2a2468")
	var pale := Color("8c94e0")
	var pale_low := Color("6a68c4")
	var body := [[-0.72, 0.86, 0.02, 0.02, 0.02], [-0.68, 0.86, 0.13, 0.13, 0.14], [-0.56, 0.85, 0.25, 0.24, 0.25], [-0.36, 0.83, 0.27, 0.26, 0.24], [-0.1, 0.83, 0.25, 0.26, 0.2], [0.14, 0.84, 0.31, 0.32, 0.31], [0.36, 0.87, 0.34, 0.36, 0.36], [0.52, 0.9, 0.27, 0.3, 0.3], [0.62, 0.92, 0.02, 0.02, 0.02]]
	_barrel(s, body, dark, coat, pale_low)
	_shell(s, body, -0.68, 0.6, func(h: float) -> Vector2:
		var half := 42.0 + 34.0 * smoothstep(0.6, 1.0, h) + 30.0 * smoothstep(0.2, 0.0, h)
		return Vector2(270.0 - half, 270.0 + half), 1.03, func(_h: float, _u: float) -> Color: return pale, 12, 8)
	for f: Array in [["fl", 0.2, 0.36], ["fr", -0.2, 0.36], ["bl", 0.2, -0.46], ["br", -0.2, -0.46]]:
		var hip := Vector3(f[1], 0.76, f[2])
		if float(f[2]) > 0.0:
			_leg(s, f[0], hip, [[0.18, 0, 0.04, 0.05, coat], [0.1, 0, 0.12, 0.17, coat], [-0.08, 0, 0.135, 0.18, coat], [-0.28, 0, 0.105, 0.125, coat], [-0.44, 0.01, 0.095, 0.105, dark], [-0.56, 0.02, 0.1, 0.11, dark], [-0.68, 0.02, 0.1, 0.11, dark]])
		else:
			_leg(s, f[0], hip, [[0.2, 0, 0.04, 0.05, coat], [0.12, 0, 0.13, 0.2, coat], [-0.06, 0.02, 0.17, 0.25, coat], [-0.24, 0.03, 0.14, 0.18, coat], [-0.4, -0.06, 0.1, 0.115, dark], [-0.54, -0.07, 0.092, 0.1, dark], [-0.68, -0.01, 0.1, 0.11, dark]])
		_paw(s, hip + Vector3(0, -0.76, 0.06), Vector3(0.13, 0.095, 0.17), dark.lightened(0.08), dark, Color("8c94e0"), AZURE[1])
	_brush(s, [Vector3(0, 0.94, -0.6), Vector3(0, 0.98, -0.82), Vector3(0.05, 0.9, -1.06), Vector3(0.1, 0.84, -1.3), Vector3(0.1, 0.92, -1.52), Vector3(0.08, 1.04, -1.66)], [0.07, 0.12, 0.17, 0.18, 0.12, 0.02], [coat, coat, coat, dark, pale, pale], dark, pale_low)
	var c := Vector3(0, 1.24, 0.86)
	s.bone("body")
	s.tube([Vector3(0, 0.92, 0.3), Vector3(0, 1.06, 0.52), Vector3(0, 1.2, 0.74)], [Vector2(0.31, 0.31), Vector2(0.27, 0.28), Vector2(0.25, 0.25)], [coat], 12)
	for row in 2:
		for n in 8:
			var an := lerpf(-125.0, 125.0, float(n) / 7.0)
			var out := (X * sin(deg_to_rad(an)) + Vector3(0, -0.8, 0.5).normalized() * cos(deg_to_rad(an))).normalized()
			var f := cos(deg_to_rad(an))
			s.tuft(Vector3(0, 1.1, 0.6).lerp(Vector3(0, 0.98, 0.46), row) + out * (0.24 + 0.03 * row), (out * 0.55 + Vector3(0, -0.55, -0.75)).normalized(), out * -0.2, 0.3 + 0.06 * f, Vector2(0.1, 0.045), pale_low if f > 0.5 else coat, pale if f > 0.5 else pale_low, out.cross(Vector3(0, -0.55, -0.75)), 3, 5)
	s.gloss(0.45)
	s.bone("body")
	for k: Array in [[0.3, 0.34, 0.085], [0.06, 0.29, 0.075], [-0.16, 0.24, 0.065], [-0.36, 0.2, 0.055]]:
		var p := _on(body, k[0], 90.0)
		_shard(s, p - UP * 0.05, Vector3(0.0, 1, -0.75), k[1], k[2], AZURE, 6, 0.5)
		for side: float in [-1.0, 1.0]:
			_shard(s, p + Vector3(side * 0.06, -0.06, 0.05), Vector3(side * 0.7, 1, -0.6), float(k[1]) * 0.62, float(k[2]) * 0.75, AZURE, 5, side)
	s.gloss(0.0)
	# The head: a longer muzzle, ears laid back.
	s.bone("head", "body", Vector3(0, 1.12, 0.66))
	var a := Vector3(0.42, 0.36, 0.38)
	var pt := _muzzled(a, 0.26, 0.29, 0.13, 0.045)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return coat.lerp(dark, smoothstep(0.15, 0.9, d.y - d.z * 0.2)), 16, 22)
	_mask(s, c, pt, [Vector2(0, -8), Vector2(12, -10), Vector2(24, -14), Vector2(42, -12), Vector2(62, 2), Vector2(78, -8), Vector2(80, -28), Vector2(68, -48), Vector2(45, -66), Vector2(20, -76), Vector2(0, -79)], Vector2(0, -38),
		func(_y: float, p: float) -> Color: return pale.lerp(pale_low, smoothstep(-35.0, -75.0, p)))
	s.cling(skin)
	s.eyes("head", c, a, 29, 6, 0.112, Color("0c7f9c"), Color("8cfff0"), "angry", dark)
	_smile(s, c, a, -23, 0.42, 0.07, 0.011)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for i in 2:
			s.patch(c, a, side * (60.0 + 9.0 * i), 16.0 - 14.0 * i, T.leaf(0.24, 0.045), AZURE[2], AZURE[1], 0.008, 1)
	s.patch(c, a, 0, 34, PackedVector2Array([Vector2(0, 0.2), Vector2(0.09, 0.02), Vector2(0, -0.2), Vector2(-0.09, 0.02)]), AZURE[2], AZURE[1], 0.012, 1)
	s.paint(T.LIT)
	s.cling()
	_nose(s, c + (pt.call(_dir(0, -8)) as Vector3), Vector3(0.062, 0.048, 0.045))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# The crystal fangs that name it.
		s.gloss(0.5)
		_shard(s, c + (pt.call(_dir(side * 24, -34)) as Vector3) * 0.94, Vector3(side * 0.12, -1, 0.12), 0.34, 0.058, [AZURE[1], AZURE[1], AZURE[2]], 6, 0.2, 0.3)
		s.gloss(0.0)
		for k: Array in [[86.0, 4.0, 0.3, coat, pale_low, 0.2], [86.0, -18.0, 0.34, pale_low, pale, -0.1], [74.0, -38.0, 0.26, pale_low, pale, -0.4]]:
			var d := _dir(side * float(k[0]), k[1])
			s.tuft(c + (pt.call(d) as Vector3) * 0.84, Vector3(side * 0.7, k[5], -0.7).normalized(), Vector3(0, 0.1, -0.1), k[2], Vector2(0.085, 0.05), k[3], k[4], FWD, 4, 6)
		s.bone("ear_" + tag, "head", c + _dir(side * 40, 52) * 0.36)
		_ear(s, c + _dir(side * 42, 52) * 0.35, Vector3(side * 0.55, 0.9, -0.5), Vector3(side * 0.6, 0.1, 1), 0.44, 0.125, coat, dark, Color("7ac0f0"), Color("4a5ac0"), -0.05)
		s.bone("head")
	s.bone("sway_crest", "head", c + Vector3(0, 0.34, 0))
	s.gloss(0.45)
	for k: Array in [[62.0, 0.24, 0.06], [88.0, 0.3, 0.072], [116.0, 0.32, 0.075]]:
		var d := _dir(0, k[0])
		_shard(s, c + d * 0.32, (d + Vector3(0, 0.3, -0.55)).normalized(), k[1], k[2], AZURE, 6, 0.4)
	s.gloss(0.0)


## A heavy plum bull in plates of cut crystal, crystal horns swept forward, a gold nose ring.
func crystal_bull(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("c8f0ff")
	var coat := Color("7a4a78")
	var dark := Color("4c2c5a")
	var pale := Color("a87c9c")
	var body := [[-0.68, 0.84, 0.02, 0.02, 0.02], [-0.63, 0.84, 0.2, 0.19, 0.2], [-0.48, 0.83, 0.35, 0.32, 0.33], [-0.2, 0.84, 0.41, 0.38, 0.35], [0.1, 0.9, 0.48, 0.48, 0.42], [0.34, 0.94, 0.48, 0.52, 0.45], [0.52, 0.93, 0.38, 0.42, 0.38], [0.64, 0.92, 0.2, 0.22, 0.2], [0.69, 0.92, 0.02, 0.02, 0.02]]
	_barrel(s, body, dark, coat, pale)
	for f: Array in [["fl", 0.27, 0.34], ["fr", -0.27, 0.34], ["bl", 0.24, -0.4], ["br", -0.24, -0.4]]:
		var hip := Vector3(f[1], 0.64, f[2])
		_leg(s, f[0], hip, [[0.2, 0, 0.05, 0.06, coat], [0.12, 0, 0.16, 0.19, coat], [-0.06, 0, 0.18, 0.21, coat], [-0.24, 0, 0.145, 0.16, coat], [-0.36, 0, 0.125, 0.135, dark], [-0.52, 0.01, 0.14, 0.15, dark]])
		for n in 7:
			var a := TAU * float(n) / 7.0
			var out := Vector3(cos(a), 0, sin(a))
			s.tuft(hip + Vector3(0, -0.38, 0) + out * 0.1, (out * 0.45 - UP).normalized(), out * -0.1, 0.2, Vector2(0.075, 0.035), dark, coat, out, 3, 5)
		s.gloss(0.5)
		_hoof(s, hip + Vector3(0, -0.64, 0.02), 0.155, 0.13, AZURE[1], AZURE[0])
		s.gloss(0.0)
	# The armour: great cut plates over hump, shoulders and rump, a ridge of crystal.
	s.bone("body")
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		_gem(s, _on(body, 0.3, 90.0 - side * 58.0, 0.96), Vector3(0.17, 0.27, 0.27), AZURE[1], AZURE[0], 8, 5, 0.2, side)
		_gem(s, _on(body, -0.06, 90.0 - side * 50.0, 0.95), Vector3(0.15, 0.2, 0.2), AZURE[1], AZURE[0], 7, 5, 0.2, side * 2.0)
		_gem(s, _on(body, -0.4, 90.0 - side * 48.0, 0.95), Vector3(0.14, 0.17, 0.18), AZURE[1], AZURE[0], 7, 5, 0.2, side * 3.0)
		_shard(s, _on(body, 0.34, 90.0 - side * 50.0, 1.0), Vector3(side * 1.0, 0.75, -0.2), 0.36, 0.09, AZURE, 6, 0.2)
	for k: Array in [[0.42, 0.3, 0.1], [0.2, 0.4, 0.12], [-0.04, 0.32, 0.105], [-0.27, 0.26, 0.09], [-0.48, 0.2, 0.075]]:
		_shard(s, _on(body, k[0], 90.0, 0.94), Vector3(0, 1, -0.55), k[1], k[2], AZURE, 6, 0.4)
	s.gloss(0.0)
	# The tail with a crystal bob.
	s.flex(["tail", "tail2"], "body", [Vector3(0, 1.0, -0.6), Vector3(0, 1.02, -0.74), Vector3(0, 0.84, -0.86), Vector3(0, 0.62, -0.88)], [Vector2(0.06, 0.06), Vector2(0.05, 0.05), Vector2(0.04, 0.04), Vector2(0.035, 0.035)], [dark], 8)
	s.bone("tail2")
	s.gloss(0.5)
	_shard(s, Vector3(0, 0.66, -0.88), Vector3(0, -1, -0.12), 0.3, 0.075, AZURE, 6, 0.4, 0.45)
	s.gloss(0.0)
	# The neck and a shaggy bib.
	var c := Vector3(0, 1.1, 0.84)
	s.bone("body")
	s.tube([Vector3(0, 0.95, 0.3), Vector3(0, 1.0, 0.5), Vector3(0, 1.08, 0.72)], [Vector2(0.42, 0.42), Vector2(0.36, 0.38), Vector2(0.3, 0.3)], [coat], 16)
	for row in 2:
		for n in 7:
			var x := (float(n) / 3.0 - 1.0)
			s.tuft(Vector3(x * 0.27, 0.86 - row * 0.1 + absf(x) * 0.13, 0.76 - absf(x) * 0.13 - row * 0.07), Vector3(x * 0.3, -1, 0.1).normalized(), Vector3(0, 0, -0.2), 0.26 - absf(x) * 0.06, Vector2(0.075, 0.05), dark, coat.lightened(0.05), FWD, 4, 6)
	# The head: broad, a pale soft muzzle.
	s.bone("head", "body", Vector3(0, 1.08, 0.62))
	var a := Vector3(0.44, 0.38, 0.36)
	var pt := _muzzled(a, 0.06, 0.4, 0.3, 0.02)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return coat.lerp(dark, smoothstep(0.1, 0.9, d.y - d.z * 0.2)).lerp(pale, smoothstep(-0.2, -0.8, d.y)), 16, 22)
	s.cling(skin)
	s.eyes("head", c, a, 34, 9, 0.108, Color("b4600c"), Color("ffd860"), "angry", dark)
	s.cling()
	var snout := Vector3(0, 0.93, 1.13)
	var sr := Vector3(0.29, 0.19, 0.19)
	s.ball(snout, sr, Color("d8a8b4"), Color("b07898"), 18, 10)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(snout, sr, side * 26, 14, T.circle(0.2, 0.15, 10), Color("6a3058"), Color("6a3058"), 0.006, 2)
	s.line_on(snout, sr, 0, -20, T.arc(0.55, 0.12), 0.013, Color("6a3058"))
	s.paint(T.LIT, 0.6)
	s.ring(snout + Vector3(0, -0.06, 0.19), Vector3(0, 0.35, 1), 0.075, 0.02, GOLD_HI, GOLD_LOW, 14, 6)
	# The brow plate and the horns in their gold cuffs.
	_gem(s, c + Vector3(0, 0.25, 0.2), Vector3(0.15, 0.17, 0.1), AZURE[1], AZURE[0], 6, 4, 0.2, 0.4)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.27, 0.22, -0.04)
		_cut_horn(s, [root, root + Vector3(side * 0.22, 0.05, 0.0), root + Vector3(side * 0.4, 0.14, 0.08), root + Vector3(side * 0.44, 0.34, 0.16), root + Vector3(side * 0.36, 0.52, 0.22)], [0.115, 0.115, 0.1, 0.07, 0.0], AZURE, 6, 0.3)
		s.ring(root + Vector3(side * 0.14, 0.03, 0.0), Vector3(1, side * 0.2, 0), 0.115, 0.03, GOLD_HI, GOLD_LOW, 12, 6)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.36, 0.08, -0.06))
		_ear(s, c + Vector3(side * 0.35, 0.08, -0.06), Vector3(side, -0.28, -0.12), Vector3(side * 0.1, -0.4, 1), 0.3, 0.1, coat, dark, Color("d890a8"), Color("8c4a78"))
		s.bone("head")
		s.gloss(0.5)
	s.gloss(0.0)
	s.bone("sway_fringe", "head", c + Vector3(0, 0.36, 0.02))
	for k: Array in [[-0.6, 0.24], [0.0, 0.2], [0.6, 0.24]]:
		s.tuft(c + Vector3(float(k[0]) * 0.12, 0.35, 0.04), Vector3(float(k[0]) * 0.8, 0.45, 0.6).normalized(), Vector3(float(k[0]) * 0.2, -0.6, 0.1), k[1], Vector2(0.08, 0.05), dark, coat, FWD, 4, 6)


## A lilac cloud of wool on short legs, a woven blanket, glass globes of mist drifting round it.
func crystal_alpaca(s: T) -> void:
	s.rig = "quad"
	s.strike = "cast"
	s.rim = Color("ffe0f4")
	s.rim_amount = 0.45
	var wool := Color("cbb0de")
	var wool_low := Color("8f74c4")
	var face := Color("ddc6bc")
	var face_low := Color("b898a8")
	var puffs := [[0, 0.8, 0.0, 0.44], [0.2, 0.86, 0.2, 0.27], [-0.2, 0.86, 0.2, 0.27], [0.26, 0.72, 0.0, 0.27], [-0.26, 0.72, 0.0, 0.27], [0.2, 0.84, -0.26, 0.28], [-0.2, 0.84, -0.26, 0.28], [0, 0.94, -0.2, 0.28], [0.17, 0.62, 0.26, 0.24], [-0.17, 0.62, 0.26, 0.24], [0, 0.72, 0.36, 0.27]]
	for p: Array in puffs:
		s.ball(Vector3(p[0], p[1], p[2]), Vector3.ONE * float(p[3]), wool, wool_low, 12 if float(p[3]) > 0.4 else 9, 6 if float(p[3]) > 0.4 else 5)
	for f: Array in [["fl", 0.19, 0.24], ["fr", -0.19, 0.24], ["bl", 0.19, -0.26], ["br", -0.19, -0.26]]:
		var hip := Vector3(f[1], 0.5, f[2])
		_leg(s, f[0], hip, [[0.12, 0, 0.05, 0.05, wool_low], [0.04, 0, 0.14, 0.15, wool_low], [-0.1, 0, 0.12, 0.13, wool_low], [-0.18, 0, 0.09, 0.1, face_low], [-0.4, 0, 0.085, 0.09, face_low]], 8)
		for n in 3:
			var a := TAU * float(n) / 3.0 + 0.5
			s.ball(hip + Vector3(cos(a) * 0.085, -0.31, sin(a) * 0.07), Vector3.ONE * 0.1, wool, wool_low, 7, 4)
		_hoof(s, hip + Vector3(0, -0.5, 0.02), 0.1, 0.13, Color("7a5aa8"), Color("4c3880"))
	s.bone("tail", "body", Vector3(0, 0.9, -0.48))
	s.ball(Vector3(0, 0.92, -0.56), Vector3(0.15, 0.16, 0.15), wool.lightened(0.05), wool_low, 10, 7)
	s.ball(Vector3(0.02, 1.02, -0.62), Vector3(0.09, 0.09, 0.09), wool.lightened(0.05), wool_low, 8, 6)
	# The woven blanket: rose, with bands and a gold fringe.
	s.bone("body")
	var back := [[-0.34, 0.8, 0.49, 0.46, 0.4], [-0.1, 0.8, 0.52, 0.47, 0.4], [0.2, 0.8, 0.5, 0.46, 0.4]]
	var weave := [Color("c03c74"), Color("e8a83c"), Color("3ca0b8"), Color("e8a83c"), Color("c03c74")]
	for i in 5:
		var z0 := -0.24 + 0.077 * float(i)
		_shell(s, back, z0, z0 + 0.077, func(_h: float) -> Vector2: return Vector2(4.0, 176.0), 1.03, func(_h: float, _u: float) -> Color: return weave[i], 1, 12)
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var p := _on(back, -0.2 + 0.076 * float(i), 90.0 - side * 87.0, 1.02)
			s.tuft(p, Vector3(side * 0.15, -1, 0).normalized(), Vector3.ZERO, 0.14, Vector2(0.035, 0.03), GOLD_HI, GOLD, X, 3, 5)
	# The neck: a stack of wool.
	var c := Vector3(0, 1.62, 0.46)
	s.bone("neck", "body", Vector3(0, 0.96, 0.24))
	for k: Array in [[1.0, 0.3, 0.29], [1.18, 0.35, 0.25], [1.34, 0.39, 0.245]]:
		s.ball(Vector3(0, k[0], k[1]), Vector3(k[2], float(k[2]) * 0.8, k[2]), wool, wool_low, 11, 5)
	for n in 4:
		var a := TAU * float(n) / 4.0 + 0.8
		s.ball(Vector3(cos(a) * 0.2, 1.1 + 0.05 * sin(a), 0.33 + sin(a) * 0.19), Vector3.ONE * 0.13, wool, wool_low, 7, 5)
	# A necklace of glass beads.
	s.gloss(0.9)
	for i in 7:
		var a := deg_to_rad(-66.0 + 22.0 * float(i))
		var big := 0.075 if i == 3 else 0.048
		s.ball(Vector3(sin(a) * 0.3, 1.13 - cos(a) * 0.1, 0.36 + cos(a) * 0.27), Vector3.ONE * big, AZURE[2], AZURE[1] if i % 2 == 1 else ROSE[1], 7, 4)
	s.gloss(0.0)
	# The head: a small sweet face under a bonnet of wool.
	s.bone("head", "neck", Vector3(0, 1.42, 0.4))
	var a := Vector3(0.33, 0.3, 0.3)
	var pt := _muzzled(a, 0.12, 0.3, 0.14, 0.03)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return face_low.lerp(face, smoothstep(-0.7, 0.2, d.y + d.z * 0.3)), 11, 16)
	s.cling(skin)
	s.eyes("head", c, a, 33, 2, 0.105, Color("4a3a9c"), Color("b48cf0"))
	s.cheeks(c, a, 48, -24, 0.17, Color("ec90a8"))
	_smile(s, c, a, -22, 0.2, 0.07, 0.009, Color("7a4468"))
	s.cling()
	_nose(s, c + (pt.call(_dir(0, -8)) as Vector3), Vector3(0.05, 0.032, 0.028), Color("7a4468"))
	for k: Array in [[0.0, 0.29, -0.07, 0.25], [0.2, 0.22, -0.1, 0.19], [-0.2, 0.22, -0.1, 0.19], [0.27, 0.04, -0.14, 0.17], [-0.27, 0.04, -0.14, 0.17], [0.0, 0.1, -0.22, 0.24], [0.11, 0.31, 0.1, 0.14], [-0.1, 0.33, 0.1, 0.145], [0.0, 0.46, -0.02, 0.16]]:
		s.ball(c + Vector3(k[0], k[1], k[2]), Vector3.ONE * float(k[3]), wool.lightened(0.05), wool_low, 8, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.24, 0.3, -0.06)
		s.bone("ear_" + tag, "head", root)
		_ear(s, root, Vector3(side * 0.6, 1, -0.1), Vector3(side * 0.3, 0, 1), 0.38, 0.085, face, wool_low, Color("f0a0b4"), Color("c07898"), -0.1)
		s.paint(T.LIT, 0.8)
		s.ball(root + Vector3(side * 0.16, 0.12, 0.05), Vector3.ONE * 0.045, ROSE[2], ROSE[1], 8, 5)
		s.paint(T.LIT, 0.0)
		s.bone("head")
	# Glass globes with mist glowing in them, circling.
	s.bone("spin_glass", "body", Vector3(0, 1.0, 0))
	for i in 3:
		var an := TAU * float(i) / 3.0 + 0.9
		var at := Vector3(cos(an) * 0.86, 0.96 + 0.2 * sin(float(i) * 2.2), sin(an) * 0.86)
		var big := 0.12 - 0.02 * float(i)
		s.gloss(1.0)
		s.ball(at, Vector3.ONE * big, Color("c4f0f4"), Color("4aa8d0"), 10, 6)
		s.gloss(0.0)
		s.paint(T.GLOW)
		s.patch(at, Vector3.ONE * big, 200.0 * i, -20, T.circle(0.45, 0.3, 7), Color("e8ffff"), Color("a0f0f8"), 0.004, 1)
		s.paint(T.LIT)


## A yeti not of snow but of crystal: a cut-gem body, a blue face, rose crystals on its back.
func crystal_yeti(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("e0ffff")
	s.rim_amount = 0.5
	var ice := Color("9fdce8")
	var ice_low := Color("3a80c6")
	var blue := Color("4a68c4")
	var navy := Color("2c3a88")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.24, 0.42, 0)
		s.bone("leg_" + tag, "body", hip)
		s.gloss(0.4)
		_gem(s, hip + Vector3(side * 0.02, -0.1, 0), Vector3(0.22, 0.27, 0.22), ice, ice_low, 8, 5, 0.1, side)
		s.gloss(0.0)
		_paw(s, Vector3(side * 0.27, 0, 0.09), Vector3(0.18, 0.1, 0.23), blue, navy, navy, AZURE[2])
	s.bone("chest", "body", Vector3(0, 0.55, 0))
	s.gloss(0.4)
	_gem(s, Vector3(0, 0.86, 0), Vector3(0.56, 0.52, 0.46), ice, ice_low, 12, 7, 0.1)
	s.gloss(0.0)
	s.ball(Vector3(0, 0.76, 0.14), Vector3(0.36, 0.34, 0.36), Color("cfeaf0"), Color("7ab4dc"), 16, 10)
	# Rose crystals over the shoulders and down the back.
	s.gloss(0.5)
	_cluster(s, Vector3(0, 1.16, -0.3), Vector3(0, 0.75, -1), 0.5, ROSE, 5, 0.75, 0.3)
	_cluster(s, Vector3(0, 0.8, -0.4), Vector3(0, 0.2, -1), 0.36, ROSE, 4, 0.8, 0.9)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.5, 1.12, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.24, -0.46, 0.14)
		_gem(s, sh + Vector3(side * 0.03, 0.0, 0), Vector3(0.24, 0.24, 0.24), ice, ice_low, 8, 5, 0.1, side)
		_gem(s, sh.lerp(wrist, 0.72), Vector3(0.21, 0.31, 0.21), ice, ice_low, 8, 5, 0.1, side * 2.0)
		_shard(s, sh + Vector3(side * 0.08, 0.1, -0.02), Vector3(side * 0.8, 1, -0.15), 0.42, 0.095, ROSE, 6, 0.4)
		_shard(s, sh + Vector3(side * 0.14, 0.04, 0.08), Vector3(side * 1.1, 0.5, 0.2), 0.3, 0.07, ROSE, 5, 0.9)
		_shard(s, sh + Vector3(side * 0.1, 0.06, -0.12), Vector3(side * 0.9, 0.7, -0.6), 0.32, 0.075, ROSE, 5, 0.2)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.gloss(0.0)
		s.ball(wrist + Vector3(side * 0.02, -0.1, 0.03), Vector3(0.19, 0.17, 0.19), blue, navy, 12, 8)
		s.ball(wrist + Vector3(-side * 0.13, -0.06, 0.14), Vector3(0.065, 0.065, 0.09), blue, navy, 8, 6)
		s.gloss(0.5)
		for k in 3:
			_shard(s, wrist + Vector3(side * 0.02 + (float(k) - 1.0) * 0.1, -0.16, 0.17), Vector3((float(k) - 1.0) * 0.25, -0.35, 1), 0.17, 0.045, AZURE, 5, 0.3, 0.4)
	s.gloss(0.0)
	# The head: a hood of cut ice round a blue face.
	s.bone("head", "chest", Vector3(0, 1.2, 0.06))
	var hood := Vector3(0, 1.52, 0.06)
	s.gloss(0.4)
	_gem(s, hood, Vector3(0.5, 0.45, 0.42), ice, ice_low, 12, 7, 0.1, 0.13)
	s.gloss(0.0)
	var c := Vector3(0, 1.48, 0.2)
	var r := Vector3(0.4, 0.34, 0.34)
	s.ball(c, r, blue, blue.lerp(navy, 0.4), 22, 14)
	# Brow shards framing the face.
	s.gloss(0.5)
	for k: Array in [[-58.0, 0.24], [-34.0, 0.27], [-11.0, 0.3], [11.0, 0.3], [34.0, 0.27], [58.0, 0.24]]:
		var an := deg_to_rad(float(k[0]))
		_shard(s, hood + Vector3(sin(an) * 0.4, cos(an) * 0.36 - 0.03, 0.24), Vector3(sin(an) * 0.8, cos(an), 0.32), k[1], 0.085, AZURE, 5, float(k[0]))
	_cluster(s, hood + Vector3(0, 0.38, -0.02), Vector3(0, 1, -0.1), 0.5, AZURE, 5, 0.6, 0.2)
	s.gloss(0.0)
	s.eyes("head", c, r, 25, 9, 0.12, Color("b0306c"), Color("ff9cc0"), "cute", navy)
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, side * 25, 33, PackedVector2Array([Vector2(-0.24, 0.02 + side * 0.07), Vector2(0, 0.05), Vector2(0.24, 0.02 - side * 0.07)]), 0.032, navy)
	s.cheeks(c, r, 47, -14, 0.17, Color("e87ca4"))
	s.mouth(c, r, 0, -14, 0.36, 0.34)
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		_shard(s, c + Vector3(side * 0.12, -0.24, 0.24), Vector3(side * 0.12, 1, 0.12), 0.15, 0.035, DIAMOND, 5, 0.2, 0.3)
	s.gloss(0.0)
	s.ball(c + Vector3(0, -0.02, 0.34), Vector3(0.06, 0.045, 0.04), navy, navy.darkened(0.2), 10, 6)


## The pack's leader: silver, a great double mane over navy, diamond fangs and a diamond crest.
func crystal_fang(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("fff0ff")
	s.rim_amount = 0.5
	var coat := Color("a9b2d2")
	var top := Color("7682b8")
	var low := Color("c2c8dc")
	var navy := Color("2b3272")
	var navy_hi := Color("4a56a8")
	var gem := [Color("5a5ad0"), Color("88c0f4"), Color("fbe4fa")]
	var body := [[-0.76, 0.96, 0.02, 0.02, 0.02], [-0.71, 0.96, 0.15, 0.15, 0.16], [-0.58, 0.95, 0.28, 0.27, 0.27], [-0.36, 0.93, 0.31, 0.3, 0.27], [-0.1, 0.94, 0.3, 0.31, 0.25], [0.16, 0.97, 0.37, 0.39, 0.37], [0.4, 1.02, 0.41, 0.45, 0.42], [0.58, 1.06, 0.31, 0.36, 0.34], [0.68, 1.08, 0.02, 0.02, 0.02]]
	_barrel(s, body, top, coat, low)
	for f: Array in [["fl", 0.25, 0.4], ["fr", -0.25, 0.4], ["bl", 0.23, -0.48], ["br", -0.23, -0.48]]:
		var hip := Vector3(f[1], 0.86, f[2])
		if float(f[2]) > 0.0:
			_leg(s, f[0], hip, [[0.22, 0, 0.05, 0.06, coat], [0.12, 0, 0.16, 0.21, coat], [-0.08, 0, 0.17, 0.21, coat], [-0.28, 0, 0.13, 0.15, coat], [-0.42, 0, 0.115, 0.13, coat], [-0.42, 0, 0.128, 0.143, navy_hi], [-0.6, 0.02, 0.12, 0.13, navy], [-0.78, 0.02, 0.12, 0.13, navy]])
		else:
			_leg(s, f[0], hip, [[0.22, 0, 0.05, 0.06, coat], [0.14, 0, 0.15, 0.23, coat], [-0.06, 0.02, 0.2, 0.28, coat], [-0.26, 0.03, 0.16, 0.2, coat], [-0.42, -0.06, 0.12, 0.135, coat], [-0.42, -0.06, 0.133, 0.148, navy_hi], [-0.62, -0.07, 0.11, 0.12, navy], [-0.78, 0.0, 0.12, 0.13, navy]])
		_paw(s, hip + Vector3(0, -0.86, 0.07), Vector3(0.155, 0.11, 0.2), navy_hi, navy, Color("8c98dc"), Color("bcd4f0"))
		# A diamond greave.
		s.gloss(0.6)
		_shard(s, hip + Vector3(0, -0.62, 0.11 if float(f[2]) > 0.0 else 0.03), Vector3(0, 1, 0.12), 0.24, 0.07, gem, 5, 0.3, 0.5)
		s.gloss(0.0)
	_brush(s, [Vector3(0, 1.08, -0.62), Vector3(0, 1.2, -0.86), Vector3(0.04, 1.18, -1.14), Vector3(0.1, 1.2, -1.42), Vector3(0.12, 1.42, -1.64), Vector3(0.08, 1.7, -1.7)], [0.09, 0.16, 0.23, 0.25, 0.18, 0.02], [top, coat, coat, coat, navy_hi, navy], coat, low, 6)
	s.bone("tail3")
	s.gloss(0.6)
	_cluster(s, Vector3(0.1, 1.5, -1.68), Vector3(-0.1, 1, -0.2), 0.3, gem, 4, 0.6)
	# Diamond pauldrons and a ridge.
	s.bone("body")
	for side: float in [-1.0, 1.0]:
		var at := _on(body, 0.3, 90.0 - side * 62.0, 0.95)
		_gem(s, at, Vector3(0.14, 0.22, 0.22), gem[2], gem[0], 7, 5, 0.13, side)
		for k: Array in [[0.34, 0.09, 0.0, 0.6], [0.28, 0.075, -0.13, 0.3], [0.24, 0.065, 0.13, 0.4]]:
			_shard(s, at + Vector3(side * 0.05, 0.05, k[2]), Vector3(side * 0.9, float(k[3]) + 0.35, -0.45 + float(k[2])), k[0], k[1], gem, 6, k[2])
	for k: Array in [[0.02, 0.3, 0.08], [-0.2, 0.25, 0.07], [-0.4, 0.2, 0.06]]:
		_shard(s, _on(body, k[0], 90.0, 0.95), Vector3(0, 1, -0.7), k[1], k[2], gem, 6, 0.4)
	s.gloss(0.0)
	# The mane: navy beneath, silver above, standing off neck and breast.
	var c := Vector3(0, 1.62, 0.8)
	s.bone("body")
	s.tube([Vector3(0, 1.04, 0.3), Vector3(0, 1.26, 0.5), Vector3(0, 1.52, 0.68)], [Vector2(0.37, 0.37), Vector2(0.34, 0.34), Vector2(0.28, 0.28)], [navy], 16)
	var axis := Vector3(0, 0.77, 0.64).normalized()
	var front := X.cross(axis).normalized()
	front = front if front.z > 0.0 else -front
	for row in 3:
		var count: int = [12, 11, 10][row]
		var at := Vector3(0, 1.14, 0.42).lerp(Vector3(0, 1.5, 0.68), float(row) * 0.5)
		for n in count:
			var an := TAU * (float(n) + 0.5 * float(row % 2)) / float(count)
			var out := X * sin(an) + front * cos(an)
			var f := cos(an)
			var l: float = [0.46, 0.42, 0.36][row] + 0.05 * f + 0.03 * sin(float(n) * 2.3)
			s.tuft(at + out * 0.26, (out * 0.85 - axis * 0.6 + UP * 0.12).normalized(), -axis * 0.3 - out * 0.25, l, Vector2(0.2, 0.07), [navy, top, coat][row], [navy_hi, coat, low][row], out.cross(axis), 4, 5)
	# The head.
	s.bone("head", "body", Vector3(0, 1.44, 0.62))
	var a := Vector3(0.44, 0.38, 0.39)
	var pt := _muzzled(a, 0.21, 0.29, 0.13, 0.05)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return coat.lerp(low, smoothstep(0.0, -0.6, d.y)), 16, 22)
	# The navy mask, wings of it over the eyes.
	_mask(s, c, pt, [Vector2(0, 70), Vector2(22, 62), Vector2(50, 46), Vector2(70, 26), Vector2(62, 10), Vector2(48, -6), Vector2(30, -12), Vector2(14, -2), Vector2(8, -5), Vector2(0, -6)], Vector2(0, 26),
		func(_y: float, p: float) -> Color: return navy_hi.lerp(navy, smoothstep(0.0, 50.0, p)))
	s.cling(skin)
	s.eyes("head", c, a, 28, 5, 0.112, Color("c07810"), Color("ffe680"), "angry", low)
	_smile(s, c, a, -23, 0.4, 0.07, 0.011)
	s.cling()
	_nose(s, c + (pt.call(_dir(0, -8)) as Vector3), Vector3(0.065, 0.05, 0.045))
	s.gloss(0.7)
	for side: float in [-1.0, 1.0]:
		_shard(s, c + (pt.call(_dir(side * 25, -36)) as Vector3) * 0.94, Vector3(side * 0.1, -1, 0.1), 0.32, 0.062, gem, 6, 0.2, 0.3)
	# The crest: a diadem of diamonds on the brow.
	for k: Array in [[0.0, 0.34, 0.085], [-17.0, 0.26, 0.065], [17.0, 0.26, 0.065], [-33.0, 0.2, 0.05], [33.0, 0.2, 0.05]]:
		var d := _dir(k[0], 50.0 - absf(float(k[0])) * 0.2)
		_shard(s, c + (pt.call(d) as Vector3) * 0.94, (d + Vector3(0, 0.9, -0.5)).normalized(), k[1], k[2], gem, 6, 0.3)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c + (pt.call(_dir(0, 36)) as Vector3), Vector3(0.05, 0.065, 0.03), Color("fff0ff"), Color("e88cd0"), 8, 5)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for k: Array in [[84.0, 8.0, 0.32, top, coat, 0.3], [86.0, -12.0, 0.38, coat, low, 0.0], [78.0, -34.0, 0.32, coat, low, -0.4]]:
			var d := _dir(side * float(k[0]), k[1])
			s.tuft(c + (pt.call(d) as Vector3) * 0.84, Vector3(side * 0.85, k[5], -0.45).normalized(), Vector3(0, 0.12, -0.1), k[2], Vector2(0.095, 0.05), k[3], k[4], FWD, 4, 6)
		s.bone("ear_" + tag, "head", c + _dir(side * 44, 52) * 0.38)
		_ear(s, c + _dir(side * 44, 52) * 0.37, Vector3(side * 0.6, 1, -0.2), Vector3(side * 0.45, 0, 1), 0.42, 0.13, coat, navy, Color("a8a0e0"), Color("4a56a8"), 0.0)
		s.gloss(0.0)
		s.bone("head")


## A mountain of a beast: violet hide, a wine mane, rose crystal for horns and spine.
func crystal_behemoth(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("ffb8e8")
	s.rim_amount = 0.5
	var hide := Color("6248a4")
	var dark := Color("3a2870")
	var pale := Color("a890d0")
	var mane := Color("8c2a68")
	var mane_tip := Color("d85c94")
	var body := [[-0.8, 0.78, 0.02, 0.02, 0.02], [-0.74, 0.78, 0.2, 0.19, 0.2], [-0.56, 0.78, 0.36, 0.33, 0.34], [-0.26, 0.86, 0.46, 0.44, 0.38], [0.08, 0.98, 0.58, 0.58, 0.44], [0.36, 1.06, 0.62, 0.64, 0.5], [0.58, 1.06, 0.5, 0.52, 0.44], [0.72, 1.04, 0.28, 0.3, 0.26], [0.78, 1.03, 0.02, 0.02, 0.02]]
	_barrel(s, body, dark, hide, pale)
	for f: Array in [["fl", 0.44, 0.38], ["fr", -0.44, 0.38], ["bl", 0.3, -0.48], ["br", -0.3, -0.48]]:
		var side := signf(f[1])
		var hind := float(f[2]) < 0.0
		var hip := Vector3(f[1], 0.64 if hind else 0.86, f[2])
		var drop := hip.y
		if hind:
			_leg(s, f[0], hip, [[0.18, 0, 0.05, 0.06, hide], [0.1, 0, 0.18, 0.22, hide], [-0.08, 0, 0.21, 0.26, hide], [-0.3, 0, 0.17, 0.19, hide], [-0.54, 0, 0.16, 0.17, dark]])
		else:
			_leg(s, f[0], hip, [[0.24, 0, 0.06, 0.06, hide], [0.14, 0, 0.21, 0.24, hide], [-0.08, 0, 0.25, 0.27, hide], [-0.34, 0.02, 0.21, 0.22, hide], [-0.5, 0.03, 0.22, 0.23, hide], [-0.76, 0.03, 0.2, 0.21, dark]])
			s.gloss(0.5)
			_gem(s, hip + Vector3(side * 0.2, -0.42, 0.08), Vector3(0.1, 0.19, 0.16), ROSE[2], ROSE[0], 7, 5, 0.14, side)
			_shard(s, hip + Vector3(side * 0.22, -0.4, 0.02), Vector3(side * 0.8, 0.8, -0.5), 0.3, 0.07, ROSE, 5, 0.3)
			s.gloss(0.0)
		_paw(s, hip + Vector3(0, -drop, 0.08), Vector3(0.23 if not hind else 0.19, 0.13, 0.27 if not hind else 0.23), hide, dark, dark, ROSE[1])
	# A tail like a mace.
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.86, -0.66), Vector3(0, 0.84, -0.92), Vector3(0.03, 0.72, -1.16), Vector3(0.08, 0.72, -1.38)], [Vector2(0.18, 0.18), Vector2(0.14, 0.14), Vector2(0.11, 0.11), Vector2(0.09, 0.09)], [hide, hide, dark, dark], 12)
	s.bone("tail2")
	s.gloss(0.5)
	_gem(s, Vector3(0.1, 0.74, -1.48), Vector3(0.17, 0.17, 0.17), ROSE[1], ROSE[0], 7, 5, 0.14)
	for d: Vector3 in [Vector3(1, 0.3, -0.2), Vector3(-1, 0.3, -0.2), Vector3(0, 1, -0.2), Vector3(0, 0.1, -1), Vector3(0.6, 0.7, -0.8), Vector3(-0.6, 0.6, -0.8)]:
		_shard(s, Vector3(0.1, 0.74, -1.48) + d.normalized() * 0.1, d, 0.28, 0.07, ROSE, 5, d.x)
	# The mountain on its back.
	s.bone("body")
	for k: Array in [[0.12, 0.0, 0.78, 0.17, -0.35], [-0.16, 0.0, 0.58, 0.14, -0.6], [-0.42, 0.0, 0.4, 0.11, -0.8], [0.2, 0.26, 0.56, 0.13, -0.3], [0.2, -0.26, 0.56, 0.13, -0.3], [-0.08, 0.24, 0.44, 0.11, -0.5], [-0.08, -0.24, 0.44, 0.11, -0.5], [0.34, 0.12, 0.4, 0.1, 0.0], [0.34, -0.14, 0.38, 0.1, 0.0], [-0.34, 0.2, 0.3, 0.08, -0.7], [-0.34, -0.2, 0.3, 0.08, -0.7]]:
		var x := float(k[1])
		var ang := 90.0 - rad_to_deg(asin(clampf(x / 0.58, -1, 1)))
		_shard(s, _on(body, k[0], ang, 0.9), Vector3(x * 2.4, 1, k[4]), k[2], k[3], ROSE if x == 0.0 else (VIOLET if absf(x) > 0.23 else ROSE), 6, x * 3.0 + 0.4)
	s.gloss(0.0)
	# Glowing cracks on the flanks.
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for z: Array in [[[0.02, 12.0], [0.0, -8.0], [0.07, -22.0], [0.02, -40.0]], [[-0.3, 20.0], [-0.27, 0.0], [-0.34, -14.0], [-0.3, -30.0]], [[0.07, -22.0], [0.14, -30.0], [0.13, -44.0]]]:
			var path := []
			for q: Array in z:
				path.append(_on(body, q[0], 90.0 - side * (90.0 - float(q[1])), 1.006))
			s.tube(path, [Vector2(0.006, 0.006), Vector2(0.018, 0.01), Vector2(0.016, 0.01), Vector2(0.003, 0.003)] if path.size() == 4 else [Vector2(0.014, 0.01), Vector2(0.012, 0.008), Vector2(0.002, 0.002)], [ROSE[1], ROSE[2]], 5, X)
	s.paint(T.LIT)
	# The mane round a great low head.
	var c := Vector3(0, 1.2, 1.0)
	s.bone("body")
	s.tube([Vector3(0, 1.06, 0.36), Vector3(0, 1.12, 0.62), Vector3(0, 1.18, 0.86)], [Vector2(0.52, 0.52), Vector2(0.44, 0.46), Vector2(0.36, 0.36)], [mane], 16)
	for row in 2:
		var count: int = [13, 11][row]
		for n in count:
			var an := TAU * (float(n) + 0.5 * float(row)) / float(count)
			var out := Vector3(sin(an), cos(an), 0)
			s.tuft(Vector3(0, 1.12 + 0.04 * row, 0.6 + 0.2 * row) + out * (0.4 - 0.05 * row), (out * 0.9 + Vector3(0, -0.15, -0.5)).normalized(), Vector3(0, -0.2, -0.25), 0.44 - 0.05 * row + 0.05 * sin(float(n) * 2.6), Vector2(0.13, 0.06), mane.darkened(0.25) if row == 0 else mane, mane if row == 0 else mane_tip, out.cross(FWD), 4, 6)
	s.bone("head", "body", Vector3(0, 1.14, 0.78))
	var a := Vector3(0.5, 0.41, 0.42)
	var pt := _muzzled(a, 0.12, 0.3, 0.3, 0.04)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return hide.lerp(dark, smoothstep(0.2, 0.95, d.y)).lerp(pale, smoothstep(0.1, -0.45, d.y) * smoothstep(0.2, 0.7, d.z)), 16, 22)
	s.cling(skin)
	s.eyes("head", c, a, 32, 12, 0.108, Color("c4620a"), Color("ffe25a"), "angry", dark)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, a, side * 12, -8, T.circle(0.055, 0.04, 8), dark.darkened(0.3), dark.darkened(0.3), 0.006, 1)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.patch(c, a, side * 56, -10, PackedVector2Array([Vector2(-0.16, 0.05), Vector2(0.12, 0.1), Vector2(0.14, 0.05), Vector2(-0.14, -0.01)]), ROSE[2], ROSE[1], 0.008, 1)
		s.patch(c, a, side * 58, -22, PackedVector2Array([Vector2(-0.14, 0.05), Vector2(0.1, 0.09), Vector2(0.12, 0.04), Vector2(-0.12, -0.01)]), ROSE[2], ROSE[1], 0.008, 1)
	s.paint(T.LIT)
	s.cling()
	# An underslung jaw with two tusks.
	s.bone("jaw", "head", c + Vector3(0, -0.2, 0.05))
	s.paint(T.UNLIT)
	s.ball(c + Vector3(0, -0.24, 0.27), Vector3(0.29, 0.08, 0.24), Color("8c2448"), Color("4a1030"), 14, 6)
	s.paint(T.LIT)
	s.ball(c + Vector3(0, -0.31, 0.25), Vector3(0.34, 0.12, 0.29), pale, hide, 18, 8)
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		_shard(s, c + Vector3(side * 0.24, -0.27, 0.42), Vector3(side * 0.25, 1, 0.12), 0.27, 0.06, DIAMOND, 6, 0.2, 0.3)
		_shard(s, c + Vector3(side * 0.09, -0.27, 0.49), Vector3(0, 1, 0.1), 0.11, 0.032, DIAMOND, 5, 0.2, 0.3)
	s.bone("head")
	_shard(s, c + (pt.call(_dir(0, 14)) as Vector3) * 0.92, Vector3(0, 0.9, 0.75), 0.3, 0.085, ROSE, 6, 0.3)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.3, 0.26, -0.06)
		_cut_horn(s, [root, root + Vector3(side * 0.26, 0.12, -0.1), root + Vector3(side * 0.5, 0.22, 0.0), root + Vector3(side * 0.6, 0.4, 0.22), root + Vector3(side * 0.52, 0.62, 0.42)], [0.16, 0.16, 0.135, 0.09, 0.0], ROSE, 6, 0.3)
		_shard(s, root + Vector3(side * 0.44, 0.24, -0.04), Vector3(side * 0.5, 1, -0.3), 0.3, 0.07, ROSE, 5, 0.6)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.42, 0.08, -0.08))
		_ear(s, c + Vector3(side * 0.41, 0.08, -0.08), Vector3(side, -0.1, -0.35), Vector3(side * 0.2, -0.2, 1), 0.32, 0.11, hide, dark, Color("d070a0"), Color("7c3070"))
		s.bone("head")
		s.gloss(0.5)
	s.gloss(0.0)


## The valley's king: an azure beast with a mane of frost, a crown between two branching
## horns of crystal, a royal cloth of navy and gold, shards of ice circling it.
func crystal_horn_king(s: T) -> void:
	s.rig = "quad"
	s.strike = "bite"
	s.rim = Color("d0f4ff")
	s.rim_amount = 0.55
	var coat := Color("3458b4")
	var top := Color("223a8c")
	var low := Color("86a8e0")
	var frost := Color("d0dcea")
	var frost_low := Color("7a9ad4")
	var cloth := Color("7a2c94")
	var cloth_low := Color("4a1c70")
	var ice := [Color("2478cc"), Color("5cccf0"), Color("d8faff")]
	var body := [[-0.84, 1.02, 0.02, 0.02, 0.02], [-0.78, 1.02, 0.21, 0.2, 0.21], [-0.62, 1.01, 0.39, 0.36, 0.36], [-0.34, 1.0, 0.43, 0.4, 0.36], [-0.04, 1.03, 0.44, 0.42, 0.36], [0.24, 1.09, 0.52, 0.52, 0.46], [0.48, 1.15, 0.53, 0.56, 0.5], [0.66, 1.18, 0.38, 0.42, 0.38], [0.76, 1.2, 0.02, 0.02, 0.02]]
	_barrel(s, body, top, coat, low)
	for f: Array in [["fl", 0.31, 0.46], ["fr", -0.31, 0.46], ["bl", 0.27, -0.52], ["br", -0.27, -0.52]]:
		var hip := Vector3(f[1], 0.88, f[2])
		var hind := float(f[2]) < 0.0
		if hind:
			_leg(s, f[0], hip, [[0.24, 0, 0.05, 0.06, coat], [0.14, 0, 0.2, 0.27, coat], [-0.08, 0.02, 0.24, 0.32, coat], [-0.3, 0.02, 0.19, 0.22, coat], [-0.46, -0.05, 0.15, 0.165, top], [-0.76, -0.01, 0.15, 0.16, top]])
		else:
			_leg(s, f[0], hip, [[0.24, 0, 0.05, 0.06, coat], [0.14, 0, 0.21, 0.24, coat], [-0.08, 0, 0.22, 0.25, coat], [-0.3, 0, 0.175, 0.19, coat], [-0.46, 0.01, 0.15, 0.16, top], [-0.76, 0.01, 0.15, 0.16, top]])
		var z := -0.03 if hind else 0.01
		for n in 6:
			var an := TAU * float(n) / 6.0
			var out := Vector3(cos(an), 0, sin(an))
			s.tuft(hip + Vector3(0, -0.52, z) + out * 0.11, (out * 0.5 - UP).normalized(), out * -0.05, 0.31, Vector2(0.12, 0.05), frost_low, frost, out, 3, 5)
		s.gloss(0.6)
		_hoof(s, hip + Vector3(0, -0.88, z + 0.03), 0.185, 0.17, ice[1], ice[0])
		s.ring(hip + Vector3(0, -0.47, z), UP, 0.165, 0.038, GOLD_HI, GOLD_LOW, 12, 6)
		s.gloss(0.0)
	# The royal cloth, a wide gold hem and a snowflake on each side.
	s.bone("body")
	var edge := func(h: float) -> Vector2:
		var a := 24.0 - 44.0 * pow(sin(PI * lerpf(0.12, 0.88, h)), 0.7)
		return Vector2(a, 180.0 - a)
	_shell(s, body, -0.62, 0.16, func(h: float) -> Vector2: return (edge.call(h) as Vector2) + Vector2(-7, 7), 1.05, func(_h: float, _u: float) -> Color: return GOLD_HI, 10, 16)
	_shell(s, body, -0.57, 0.11, edge, 1.075, func(_h: float, u: float) -> Color: return cloth_low.lerp(cloth, 1.0 - absf(u * 2.0 - 1.0)), 10, 16)
	s.paint(T.LIT, 0.5)
	for side: float in [-1.0, 1.0]:
		for i in 6:
			var z := lerpf(-0.54, 0.08, float(i) / 5.0)
			var e: Vector2 = edge.call((z + 0.62) / 0.78)
			s.tuft(_on(body, z, 90.0 - side * (90.0 - e.x + 6.0), 1.05), Vector3(side * 0.1, -1, 0).normalized(), Vector3.ZERO, 0.15, Vector2(0.038, 0.03), GOLD_HI, GOLD, X, 3, 5)
		s.plate(_flake(0.17), Transform3D(Basis(FWD * -side, Vector3(side * -0.3, 0.95, 0), Vector3(side * 0.95, 0.3, 0)), _on(body, -0.23, 90.0 - side * 72.0, 1.1)), 0.03, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	# Crystals over the rump and great ones on the shoulders.
	for k: Array in [[-0.68, 0.4, 0.11], [-0.52, 0.34, 0.1]]:
		_shard(s, _on(body, k[0], 90.0, 0.95), Vector3(0, 1, -0.8), k[1], k[2], ice, 6, 0.4)
	for side: float in [-1.0, 1.0]:
		_cluster(s, _on(body, 0.32, 90.0 - side * 58.0, 0.93), Vector3(side, 0.7, -0.45), 0.6, ice, 4, 0.6, side)
	s.gloss(0.0)
	# The tail: a plume of frost.
	s.bone("tail", "body", Vector3(0, 1.18, -0.74))
	s.tube([Vector3(0, 1.12, -0.66), Vector3(0, 1.26, -0.86), Vector3(0, 1.26, -1.0)], [Vector2(0.13, 0.13), Vector2(0.1, 0.1), Vector2(0.07, 0.07)], [top], 8)
	s.bone("tail2", "tail", Vector3(0, 1.27, -0.92))
	for k: Array in [[0.0, 1.0, 0.21], [0.5, 0.86, 0.16], [-0.5, 0.86, 0.16], [0.24, 0.62, 0.13], [-0.24, 0.58, 0.13]]:
		var x := float(k[0])
		var l := float(k[1])
		_lock(s, [Vector3(x * 0.1, 1.24, -0.88), Vector3(x * 0.3, 1.62, -1.2), Vector3(x * 0.6, 1.16 - l * 0.4, -1.36), Vector3(x * 0.44, 1.26 - l, -1.66)], Vector3(x * 0.6, 0.7, -0.7), k[2], 0.08, frost_low.darkened(0.15), frost_low, frost_low.lerp(frost, 0.5), frost, 7, 0.5, 6)
	s.gloss(0.6)
	s.ring(Vector3(0, 1.27, -0.92), Vector3(0, -0.1, 1), 0.105, 0.035, GOLD_HI, GOLD_LOW, 12, 6)
	s.gloss(0.0)
	# The neck and a lion's mane of frost, three rows deep.
	var c := Vector3(0, 1.94, 0.94)
	s.bone("body")
	s.tube([Vector3(0, 1.14, 0.36), Vector3(0, 1.48, 0.58), Vector3(0, 1.82, 0.78)], [Vector2(0.48, 0.48), Vector2(0.44, 0.44), Vector2(0.38, 0.38)], [frost_low.darkened(0.25)], 14)
	var axis := Vector3(0, 0.78, 0.62).normalized()
	var front := Vector3(0, -0.62, 0.78)
	for row in 3:
		var count: int = [11, 11, 11][row]
		var at := Vector3(0, 1.32, 0.5).lerp(Vector3(0, 1.8, 0.78), float(row) * 0.5)
		for n in count:
			var an := TAU * (float(n) + 0.5 * float(row % 2)) / float(count)
			var out := X * sin(an) + front * cos(an)
			var l: float = [0.56, 0.5, 0.44][row] + 0.08 * maxf(cos(an), 0.0) + 0.03 * sin(float(n) * 2.3)
			s.tuft(at + out * [0.32, 0.34, 0.36][row], (out * 0.9 - axis * 0.62).normalized(), -axis * 0.3 - out * 0.25, l, Vector2(0.24, 0.085), [frost_low.darkened(0.25), frost_low.darkened(0.08), frost_low.lerp(frost, 0.45)][row], [frost_low, frost.lerp(frost_low, 0.35), frost][row], out.cross(axis), 4, 6)
	# The breast jewel, over the mane.
	s.gloss(0.6)
	var jewel := Transform3D(Basis(X, Vector3(0, 0.96, 0.28).normalized(), Vector3(0, -0.28, 0.96).normalized()), Vector3(0, 1.24, 1.24))
	s.plate(T.star(4, 0.25, 0.12), jewel, 0.06, GOLD_HI, GOLD, GOLD_LOW, 0.04)
	_gem(s, jewel.origin + jewel.basis.z * 0.07, Vector3(0.095, 0.12, 0.05), ice[2], ice[0], 6, 4, 0.14)
	s.gloss(0.0)
	# The head: broad as a lion's, a pale heavy muzzle.
	s.bone("head", "body", Vector3(0, 1.76, 0.74))
	var a := Vector3(0.54, 0.48, 0.46)
	var pt := _muzzled(a, 0.06, 0.34, 0.28, 0.04)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return coat.lerp(top, smoothstep(0.2, 0.95, d.y)).lerp(low, smoothstep(-0.1, -0.6, d.y)), 16, 22)
	s.cling(skin)
	s.eyes("head", c, a, 33, 7, 0.135, Color("c4780c"), Color("fff08a"), "angry", top)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for i in 2:
			s.patch(c, a, side * (60.0 + 7.0 * i), 4.0 - 16.0 * i, T.leaf(0.28, 0.05), ice[2], ice[1], 0.008, 1)
	s.paint(T.LIT)
	s.cling()
	var snout := c + Vector3(0, -0.17, 0.4)
	var sr := Vector3(0.29, 0.2, 0.22)
	s.ball(snout, sr, frost, frost_low, 18, 10)
	_nose(s, snout + Vector3(0, 0.12, 0.165), Vector3(0.105, 0.065, 0.06), Color("2a2460"))
	s.paint(T.UNLIT)
	s.line_on(snout, sr, 0, 4, PackedVector2Array([Vector2(0, 0.2), Vector2(0, -0.18)]), 0.012, Color("2a2460"), false)
	for side: float in [-1.0, 1.0]:
		s.line_on(snout, sr, 0, 4, PackedVector2Array([Vector2(0, -0.18), Vector2(side * 0.2, -0.32), Vector2(side * 0.45, -0.28), Vector2(side * 0.62, -0.08)]), 0.014, Color("2a2460"))
	s.paint(T.LIT, 0.5)
	for side: float in [-1.0, 1.0]:
		_shard(s, snout + Vector3(side * 0.16, -0.1, 0.13), Vector3(side * 0.08, -1, 0.1), 0.17, 0.04, ice, 5, 0.2, 0.3)
	s.gloss(0.0)
	# The beard.
	s.bone("sway_beard", "head", c + Vector3(0, -0.36, 0.34))
	for k: Array in [[0.0, 0.42, 0.13], [0.15, 0.32, 0.11], [-0.15, 0.32, 0.11]]:
		var x := float(k[0])
		s.tuft(c + Vector3(x, -0.3, 0.38), Vector3(x * 1.2, -1, 0.15).normalized(), Vector3(0, 0, -0.35), k[1], Vector2(k[2], 0.07), frost_low, frost, FWD, 5, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# The horns: thick as trunks, out, up and in again like a second crown.
		s.gloss(0.6)
		var root := c + Vector3(side * 0.29, 0.36, -0.06)
		var path := [root, root + Vector3(side * 0.26, 0.13, -0.08), root + Vector3(side * 0.56, 0.3, -0.08), root + Vector3(side * 0.74, 0.62, 0.02), root + Vector3(side * 0.68, 0.98, 0.14), root + Vector3(side * 0.46, 1.26, 0.22)]
		_cut_horn(s, path, [0.17, 0.175, 0.16, 0.135, 0.1, 0.0], ice, 6, 0.3)
		for k: Array in [[1, Vector3(side * 0.05, 1, 0.1), 0.5, 0.1], [2, Vector3(side * 1, 0.1, 0.25), 0.46, 0.1], [3, Vector3(side * 1, 0.55, 0.0), 0.46, 0.095], [3, Vector3(-side * 0.6, 1, 0.1), 0.36, 0.075]]:
			_shard(s, path[k[0]], k[1], k[2], k[3], ice, 6, float(k[0]))
		s.ring(root + Vector3(side * 0.11, 0.055, -0.03), Vector3(side * 0.9, 0.45, -0.25), 0.175, 0.045, GOLD_HI, GOLD_LOW, 14, 6)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.48, 0.1, -0.08))
		_ear(s, c + Vector3(side * 0.47, 0.1, -0.06), Vector3(side, -0.15, -0.1), Vector3(side * 0.2, -0.1, 1), 0.34, 0.12, coat, top, frost, frost_low)
		s.bone("head")
	s.crown(c + Vector3(0, 0.4, 0.04), 0.24, 0.36, GOLD_HI, GOLD_LOW, Color("e04a9c"), 5)
	# Shards of ice circling, two rings against each other.
	for ring in 2:
		s.bone("spin_%d" % ring, "body", Vector3(0, 1.0, 0))
		s.gloss(0.6)
		for i in 3:
			var an := TAU * (float(i) + 0.5 * ring) / 3.0
			var at := Vector3(cos(an) * (1.62 + 0.12 * ring), 0.45 + 0.5 * ring, sin(an) * (1.62 + 0.12 * ring))
			_shard(s, at, UP, 0.28, 0.09, ice, 6, an, 0.4)
			_shard(s, at + UP * 0.01, -UP, 0.2, 0.09, ice, 6, -an, 0.1)
		s.gloss(0.0)



# ---------------------------------------------------------------------------
# sky_citadel
# ---------------------------------------------------------------------------

## A horse's head, back of the skull to the nose: [along, half width, face side, jaw side,
## the ring's middle toward the face].
const HORSE := [[-0.38, 0.03, 0.03, 0.03, 0.0], [-0.33, 0.185, 0.18, 0.18, 0.0], [-0.2, 0.33, 0.315, 0.305, 0.0], [-0.02, 0.392, 0.365, 0.35, 0.0], [0.12, 0.38, 0.345, 0.335, -0.015], [0.22, 0.325, 0.3, 0.295, -0.035],
	[0.31, 0.25, 0.225, 0.24, -0.075], [0.4, 0.188, 0.16, 0.175, -0.12], [0.48, 0.17, 0.128, 0.148, -0.14], [0.55, 0.15, 0.108, 0.13, -0.145], [0.61, 0.1, 0.07, 0.085, -0.148], [0.64, 0.0002, 0.0002, 0.0002, -0.148]]
const HEAD_DIR := Vector3(0, -0.342, 0.94)
const HEAD_FACE := Vector3(0, 0.94, 0.342)


## A point of a horse's head (skull middle `c`, scale k) `along` it at angle a degrees.
static func _horse_pt(c: Vector3, k: float, along: float, a: float, grow := 1.0) -> Vector3:
	var row := T.sample(HORSE, along)
	var sn := sin(deg_to_rad(a))
	return c + (HEAD_DIR * along + HEAD_FACE * float(row[4]) + (X * float(row[1]) * cos(deg_to_rad(a)) + HEAD_FACE * float(row[2] if sn >= 0.0 else row[3]) * sn) * grow) * k


func _horse_head(s: T, c: Vector3, k: float, top: Color, mid: Color, muzzle: Color) -> void:
	var rings := []
	for i in 23:
		var along := lerpf(-0.38, 0.64, 0.5 - 0.5 * cos(PI * float(i) / 22.0))
		var row := T.sample(HORSE, along)
		var nose := smoothstep(0.3, 0.46, along)
		rings.append({"c": c + (HEAD_DIR * along + HEAD_FACE * float(row[4])) * k, "u": X * float(row[1]) * k, "w": HEAD_FACE * float(row[2]) * k, "w2": HEAD_FACE * float(row[3]) * k,
			"top": top.lerp(muzzle, nose), "mid": mid.lerp(muzzle, nose), "low": mid.lerp(muzzle, maxf(nose, 0.3))})
	s.loft(rings, 20)


## A nursery-white foal of the dawn: rose mane, wings from coral to gold, golden hooves.
func sky_pegasus(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("ffe0b0")
	var coat := Color("d6c4cc")
	var coat_top := Color("dccfc8")
	var coat_low := Color("b294b8")
	var coral := Color("e8667a")
	var body := [[-0.62, 0.8, 0.02, 0.02, 0.02], [-0.58, 0.8, 0.16, 0.15, 0.16], [-0.46, 0.79, 0.29, 0.27, 0.28], [-0.25, 0.77, 0.34, 0.32, 0.31], [0.0, 0.77, 0.33, 0.31, 0.3], [0.22, 0.79, 0.34, 0.33, 0.32], [0.38, 0.82, 0.29, 0.3, 0.3], [0.5, 0.84, 0.17, 0.19, 0.18], [0.55, 0.85, 0.02, 0.02, 0.02]]
	_barrel(s, body, coat_top, coat, coat_low)
	for f: Array in [["fl", 0.19, 0.28], ["fr", -0.19, 0.28], ["bl", 0.2, -0.38], ["br", -0.2, -0.38]]:
		var hip := Vector3(f[1], 0.66, f[2])
		var w := 1.2 if float(f[2]) < 0.0 else 1.0
		_leg(s, f[0], hip, [[0.18, 0, 0.03, 0.04, coat], [0.1, 0, 0.11 * w, 0.13 * w, coat], [-0.06, 0, 0.135 * w, 0.16 * w, coat], [-0.22, 0, 0.115, 0.13, coat], [-0.36, 0, 0.095, 0.1, coat_low], [-0.46, 0, 0.1, 0.105, coat_low], [-0.56, 0.01, 0.11, 0.115, coat_low]])
		s.gloss(0.5)
		_hoof(s, hip + Vector3(0, -0.66, 0.02), 0.135, 0.17, GOLD_HI, GOLD_LOW)
		s.gloss(0.0)
		# A little wing at the heel.
		var side := signf(f[1])
		for i in 2:
			s.tuft(hip + Vector3(side * 0.09, -0.44 - 0.05 * i, -0.05), Vector3(side * 0.35, 0.5 - 0.35 * i, -0.8).normalized(), Vector3(0, 0.15, 0), 0.2, Vector2(0.045, 0.02), coral, Color("ffc878"), X, 4, 6)
	# Tail: a fall of dawn-coloured locks.
	var dawn := [Color("c43a74"), Color("e8667a"), Color("f7a05c"), Color("ffd27a")]
	s.bone("tail", "body", Vector3(0, 0.92, -0.54))
	for k: Array in [[0.0, 0.8, 0.13, 0], [0.45, 0.7, 0.1, 0], [-0.45, 0.7, 0.1, 0], [0.2, 0.56, 0.09, 1], [-0.22, 0.5, 0.09, 1]]:
		var x := float(k[0])
		var l := float(k[1])
		var i := int(k[3])
		_lock(s, [Vector3(x * 0.08, 0.92, -0.5), Vector3(x * 0.25, 1.22 + 0.06 * i, -0.78), Vector3(x * 0.5, 0.86 - l * 0.4 + 0.1 * i, -0.86), Vector3(x * 0.4, 0.9 - l, -1.12 + 0.08 * i)], Vector3(x * 0.6, 0.7, -0.7), k[2], 0.06, dawn[0 + i], dawn[2], dawn[1 + i], dawn[3], 6, 0.5, 6)
	# The neck, a laurel of gold round its foot.
	var c := Vector3(0, 1.52, 0.5)
	s.bone("neck", "body", Vector3(0, 0.98, 0.26))
	var first := s.verts.size()
	s.tube([Vector3(0, 0.82, 0.16), Vector3(0, 1.04, 0.28), Vector3(0, 1.24, 0.36), Vector3(0, 1.46, 0.42)], [Vector2(0.29, 0.27), Vector2(0.23, 0.22), Vector2(0.2, 0.19), Vector2(0.21, 0.2)], [coat], 16)
	s.soften(first, "body", "neck", Vector3(0, 0.82, 0.16), Vector3(0, 1.1, 0.3))
	s.gloss(0.5)
	s.ring(Vector3(0, 1.12, 0.31), Vector3(0, 0.93, 0.38), 0.238, 0.04, GOLD_HI, GOLD_LOW, 16, 5, 0.96)
	s.plate(T.star(8, 0.13, 0.07), Transform3D(Basis(X, Vector3(0, 0.98, 0.2).normalized(), Vector3(0, -0.2, 0.98).normalized()), Vector3(0, 0.96, 0.55)), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.ball(Vector3(0, 0.96, 0.585), Vector3(0.055, 0.055, 0.035), Color("ff9a6a"), Color("d8386a"), 10, 6)
	s.gloss(0.0)
	s.bone("head", "neck", Vector3(0, 1.38, 0.38))
	var skin := s.tris()
	_horse_head(s, c, 1.0, coat_top, coat, Color("d49aa8"))
	s.cling(skin)
	var r := Vector3(0.39, 0.36, 0.38)
	s.eyes("head", c, r, 36, 0, 0.128, Color("8a2a7c"), Color("f79ac0"))
	s.cheeks(c, r, 50, -26, 0.15, Color("ee8a9c"))
	s.cling()
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(_horse_pt(c, 1.0, 0.56, 90.0 - side * 42.0, 0.96), Vector3(0.02, 0.026, 0.02), Color("8a4468"), Color("8a4468"), 8, 5)
		s.tube([_horse_pt(c, 1.0, 0.6, -90, 1.03), _horse_pt(c, 1.0, 0.55, -90.0 + side * 40.0, 1.03), _horse_pt(c, 1.0, 0.47, -90.0 + side * 66.0, 1.03)], [Vector2(0.009, 0.009), Vector2(0.009, 0.009), Vector2(0.003, 0.003)], [Color("8a4468")], 5, FWD)
	s.paint(T.GLOW)
	var brow := _horse_pt(c, 1.0, 0.1, 90, 1.0)
	s.plate(T.star(8, 0.095, 0.045), Transform3D(Basis(X, Vector3(0, 0.94, -0.342), Vector3(0, 0.342, 0.94)).orthonormalized(), brow + Vector3(0, 0.002, 0.01)), 0.02, Color("ffe08a"), Color("ffc04a"), Color("f0962e"), 0.015)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.2, 0.3, -0.06)
		s.bone("ear_" + tag, "head", root)
		_ear(s, root, Vector3(side * 0.45, 1, -0.1), Vector3(side * 0.4, 0, 1), 0.3, 0.095, coat, coat_low, Color("f0a0a8"), Color("c86a90"), 0.05)
		s.bone("head")
	# Forelock and mane.
	s.bone("sway_mane", "head", c + Vector3(0, 0.34, -0.1))
	for k: Array in [[Vector3(0.1, 0.12, 0.1), Vector3(0.25, 0.08, 0.24), Vector3(0.33, -0.1, 0.24), 0.1, 0], [Vector3(-0.08, 0.14, 0.12), Vector3(-0.2, 0.08, 0.28), Vector3(-0.24, -0.08, 0.32), 0.09, 1], [Vector3(0.02, 0.18, 0.05), Vector3(0.08, 0.2, 0.2), Vector3(0.12, 0.06, 0.32), 0.085, 1]]:
		var root := c + Vector3(0, 0.33, -0.04)
		var i := int(k[4])
		_lock(s, [root, root + k[0], root + k[1], root + k[2]], Vector3(0.2, 0.7, 0.7), k[3], 0.045, dawn[i], dawn[2], dawn[1 + i], dawn[3], 5, 0.6, 6)
	s.bone("neck")
	s.tube([Vector3(0, 1.82, 0.36), Vector3(0, 1.7, 0.19), Vector3(0, 1.42, 0.13), Vector3(0, 1.1, 0.02), Vector3(0, 0.98, -0.1)], [Vector2(0.03, 0.03), Vector2(0.1, 0.09), Vector2(0.11, 0.09), Vector2(0.1, 0.09), Vector2(0.01, 0.01)], [dawn[1], dawn[1], dawn[1], dawn[2], dawn[3]], 7)
	for i in 5:
		var h := float(i) / 4.0
		var root := Vector3(0, 1.74, 0.24).lerp(Vector3(0, 1.08, 0.04), h)
		for side: float in [-1.0, 1.0]:
			var l := 0.46 - 0.08 * h
			_lock(s, [root, root + Vector3(side * 0.24, 0.14, -0.1), root + Vector3(side * 0.34, -l * 0.5, -0.06), root + Vector3(side * 0.28, -l, -0.16 - 0.05 * h)], Vector3(side, 0.35, -0.25), 0.165, 0.06, dawn[i % 2], dawn[2], dawn[1 + i % 2], dawn[3], 5, 0.6, 5)
	for side: float in [-1.0, 1.0]:
		_plumes(s, side, Vector3(side * 0.26, 1.02, 0.02), 1.15, 0.9, Color("d8566e"), Color("f08a5c"), Color("ffcf72"))


## A cluster of cloud: [offset, radius] balls, white over a blue-violet shade.
const CLOUD := Color("d8deee")
const CLOUD_LOW := Color("8c9cd8")


func _puffs(s: T, at: Vector3, list: Array, top := CLOUD, low := CLOUD_LOW) -> void:
	for p: Array in list:
		var r := float(p[3])
		var big := r > 0.24
		s.ball(at + Vector3(p[0], p[1], p[2]), Vector3(r, r * 0.92, r), top, low, 12 if big else 9, 7 if big else 5)


## A sheep that is a cloud: puffs for fleece, a dusk-blue face, gold curled horns, a ribbon
## and bell, stubby legs paddling in the air.
func sky_cloud_alpaca(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff0f8")
	s.rim_amount = 0.45
	var face := Color("7488c8")
	var face_low := Color("5260a4")
	_puffs(s, Vector3(0, 0.78, -0.08), [[0, 0, 0, 0.44], [0.27, 0.12, 0.12, 0.26], [-0.27, 0.12, 0.12, 0.26], [0.3, -0.08, -0.12, 0.27], [-0.3, -0.08, -0.12, 0.27], [0.16, 0.26, -0.16, 0.26], [-0.16, 0.26, -0.16, 0.26], [0, 0.1, -0.36, 0.27], [0.2, -0.2, 0.16, 0.25], [-0.2, -0.2, 0.16, 0.25], [0, -0.26, -0.14, 0.27], [0, 0.32, 0.04, 0.24]])
	# A trail of cloud for a tail.
	s.bone("tail", "body", Vector3(0, 0.84, -0.56))
	_puffs(s, Vector3(0, 0.86, -0.62), [[0, 0, 0, 0.19], [0.05, 0.1, -0.17, 0.14]])
	s.bone("tail2", "tail", Vector3(0.05, 0.96, -0.86))
	_puffs(s, Vector3(0.05, 1.0, -0.94), [[0, 0, 0, 0.1], [0.03, 0.09, -0.1, 0.065]])
	for f: Array in [["fl", 0.18, 0.2], ["fr", -0.18, 0.2], ["bl", 0.18, -0.26], ["br", -0.18, -0.26]]:
		var hip := Vector3(f[1], 0.48, f[2])
		s.bone("sway_leg_" + f[0], "body", hip)
		s.limb([hip, hip + Vector3(0, -0.14, -0.02), hip + Vector3(0, -0.22, -0.05)], [Vector2(0.09, 0.09), Vector2(0.08, 0.08), Vector2(0.075, 0.075)], [face, face, face_low], 9)
		s.gloss(0.5)
		s.ball(hip + Vector3(0, -0.27, -0.05), Vector3(0.09, 0.065, 0.1), GOLD_HI, GOLD_LOW, 10, 6)
		s.gloss(0.0)
	# The head.
	s.bone("head", "body", Vector3(0, 0.92, 0.28))
	var c := Vector3(0, 1.06, 0.52)
	var a := Vector3(0.36, 0.32, 0.3)
	var pt := _muzzled(a, 0.09, 0.38, 0.16, 0.03)
	var skin := s.tris()
	_skin(s, c, pt, func(d: Vector3) -> Color: return face_low.lerp(face, smoothstep(-0.6, 0.3, d.y)).lerp(Color("a8b4e0"), smoothstep(0.75, 0.95, d.dot(Vector3(0, -0.38, 0.92)))))
	s.cling(skin)
	s.eyes("head", c, a, 32, 3, 0.115, Color("2a5cb8"), Color("8ce4ff"))
	s.cheeks(c, a, 48, -24, 0.18, Color("f08cb0"))
	s.mouth(c, a, 0, -34, 0.17, 0.22)
	s.cling()
	_nose(s, c + (pt.call(_dir(0, -13)) as Vector3), Vector3(0.05, 0.034, 0.03), Color("38407c"))
	_puffs(s, c, [[0, 0.3, 0.0, 0.2], [0.18, 0.26, -0.04, 0.16], [-0.18, 0.26, -0.04, 0.16], [0.06, 0.36, 0.12, 0.12], [-0.1, 0.34, 0.12, 0.13], [0, 0.46, -0.02, 0.13]])
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# The horn: a ram's curl, gold.
		var path := []
		var radii := []
		var tones := []
		for i in 13:
			var h := float(i) / 12.0
			var an := deg_to_rad(70.0 + 430.0 * h)
			var r := lerpf(0.15, 0.05, h)
			path.append(c + Vector3(side * (0.33 + 0.12 * h), 0.12 + sin(an) * r, -0.1 - cos(an) * r))
			radii.append(Vector2.ONE * (0.065 * (1.0 - h * 0.75)))
			tones.append((GOLD_HI if i % 2 == 0 else GOLD).lerp(Color("f8e0a0"), h * 0.6))
		s.gloss(0.4)
		s.tube(path, radii, tones, 8, X)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.3, 0.0, 0.0))
		_ear(s, c + Vector3(side * 0.31, -0.02, 0.02), Vector3(side, -0.35, 0.0), Vector3(side * 0.1, 0.1, 1), 0.27, 0.085, face, face_low, Color("f0a0bc"), Color("a86c9c"))
		s.bone("head")
	# A coral ribbon and a bell.
	s.bone("body")
	var red := Color("e0607c")
	s.ring(Vector3(0, 0.8, 0.36), Vector3(0, 0.75, 0.66), 0.24, 0.045, red, red.darkened(0.3), 16, 6)
	s.bone("sway_bell", "body", Vector3(0, 0.66, 0.54))
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.11, 0.7, 0.58), Vector3(0.1, 0.07, 0.045), red.lightened(0.08), red.darkened(0.2), 10, 6, Basis(FWD, side * 0.35))
	s.gloss(0.7)
	s.ball(Vector3(0, 0.59, 0.6), Vector3(0.09, 0.09, 0.09), GOLD_HI, GOLD_LOW, 12, 7)
	s.ring(Vector3(0, 0.575, 0.6), UP, 0.09, 0.014, GOLD_HI, GOLD, 12, 5)
	s.gloss(0.0)


# --- people of the temple ---

## A chibi face: a round head drawn in a little toward the chin. Returns the first triangle.
func _face(s: T, c: Vector3, a: Vector3, tone: Color, low: Color) -> int:
	var skin := s.tris()
	_skin(s, c, func(d: Vector3) -> Vector3:
		var p := Vector3(d.x * a.x, d.y * a.y, d.z * a.z)
		var chin := smoothstep(-0.1, -1.0, d.y)
		return Vector3(p.x * (1.0 - 0.22 * chin), p.y, p.z * (1.0 - 0.06 * chin) + 0.03 * chin), func(d: Vector3) -> Color: return low.lerp(tone, smoothstep(-0.9, -0.1, d.y)), 14, 20)
	return skin


## A pleated skirt or robe: keys [y, half width, half depth, centre z, colour], `folds` deep.
func _skirt(s: T, keys: Array, folds: int, deep: float, cols := 28) -> void:
	var grid := []
	var tones := []
	var mids := []
	for i in keys.size():
		var k: Array = keys[i]
		var h := float(i) / float(keys.size() - 1)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in cols:
			var an := TAU * float(j) / float(cols)
			var fold := cos(an * float(folds))
			var r := 1.0 + deep * h * fold
			row.append(Vector3(cos(an) * float(k[1]) * r, k[0], float(k[3]) + sin(an) * float(k[2]) * r))
			var tone: Color = k[4]
			col.append(tone.lightened(0.06 * h * fold) if fold > 0.0 else tone.darkened(-0.16 * h * fold))
		grid.append(row)
		tones.append(col)
		mids.append(Vector3(0, k[0], k[3]))
	_sheet(s, grid, tones, mids, true)


## Feathers in rows along a wing's arm root-wrist-end, on two bones; angles run from a0 at
## the body to a1 at the tip. tones: a colour a row, longest feathers first.
func _wing(s: T, side: float, bone_a: String, bone_b: String, parent: String, root: Vector3, wrist: Vector3, end: Vector3, a0: float, a1: float, l0: float, l1: float, tones: Array, count := 7, fat := 0.09, steps := 4, sides := 6) -> void:
	s.bone(bone_a, parent, root)
	s.bone(bone_b, bone_a, wrist)
	var rows := tones.size()
	for row in rows:
		var tone: Color = tones[row]
		for i in count:
			var t := float(i) / float(count - 1)
			var at := root.lerp(wrist, t / 0.55) if t < 0.55 else wrist.lerp(end, (t - 0.55) / 0.45)
			s.bone(bone_a if t < 0.5 else bone_b)
			var a := deg_to_rad(lerpf(a0, a1, pow(t, 1.2)))
			var dir := Vector3(cos(a) * side, sin(a), -0.1)
			var length: float = lerpf(l0, l1, t) * [1.0, 0.66, 0.38][row]
			s.tuft(at + Vector3(0, 0, 0.008 * float(row)), dir, Vector3(0, -0.1, 0), length, Vector2(fat, fat * [0.22, 0.46, 0.7][row]), tone.darkened(0.12), tone.lightened(0.1), FWD, steps, sides)
	var last: Color = tones[rows - 1]
	s.bone(bone_a)
	s.tube([root, root.lerp(wrist, 0.5) + Vector3(0, 0.04, 0.02), wrist], [Vector2.ONE * fat * 0.95, Vector2.ONE * fat * 0.85, Vector2.ONE * fat * 0.7], [last], 7, FWD)
	s.bone(bone_b)
	s.tube([wrist, end, end + (end - wrist) * 0.45], [Vector2.ONE * fat * 0.7, Vector2.ONE * fat * 0.5, Vector2.ONE * 0.004], [last], 7, FWD)
	s.bone(bone_a)


## A pair's wing in three soft rows, `base` at the arm to `tip` at the ends.
func _plumes(s: T, side: float, root: Vector3, span: float, tall: float, base: Color, mid: Color, tip: Color, parent := "body", count := 7) -> void:
	var tag := "l" if side > 0.0 else "r"
	_wing(s, side, "wing_" + tag, "wing2_" + tag, parent, root, root + Vector3(side * span * 0.42, tall * 0.4, -span * 0.08), root + Vector3(side * span * 0.72, tall * 0.46, -span * 0.16),
		-83.0, 20.0, tall * 0.42, tall * 0.42 + span * 0.42, [tip, mid, base], count, span * 0.088, 3, 5)


## A guard of the temple: marble mail, sky-blue cloth, a winged and crested helmet, halberd.
func sky_warden(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("fff4d8")
	var marble := Color("c4cade")
	var marble_low := Color("8290c4")
	var blue := Color("3a80cc")
	var blue_low := Color("27549c")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.16, 0.44, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(0, -0.16, 0), hip + Vector3(0, -0.32, 0)], [Vector2(0.13, 0.13), Vector2(0.115, 0.115), Vector2(0.115, 0.115)], [blue_low], 7)
		s.gloss(0.4)
		s.tube([hip + Vector3(0, -0.16, 0), hip + Vector3(0, -0.36, 0.0)], [Vector2(0.135, 0.135), Vector2(0.15, 0.15)], [marble, marble_low], 10)
		s.ball(hip + Vector3(0, -0.36, 0.06), Vector3(0.145, 0.095, 0.2), marble, marble_low, 10, 5)
		s.ring(hip + Vector3(0, -0.17, 0), UP, 0.13, 0.03, GOLD_HI, GOLD_LOW, 10, 4)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	_skirt(s, [[0.66, 0.28, 0.25, 0, blue], [0.52, 0.33, 0.3, 0, blue], [0.38, 0.38, 0.35, 0, blue], [0.27, 0.42, 0.38, 0, blue_low], [0.24, 0.42, 0.385, 0, GOLD]], 9, 0.06, 27)
	s.gloss(0.4)
	s.ball(Vector3(0, 0.8, 0), Vector3(0.34, 0.27, 0.28), marble, marble_low, 14, 9)
	s.ring(Vector3(0, 0.63, 0), UP, 0.29, 0.045, GOLD_HI, GOLD_LOW, 14, 5, 0.88)
	# The sun on the breastplate.
	s.plate(T.star(8, 0.13, 0.075), Transform3D(Basis(X, Vector3(0, 0.98, -0.18).normalized(), Vector3(0, 0.18, 0.98).normalized()), Vector3(0, 0.84, 0.27)), 0.03, GOLD_HI, GOLD, GOLD_LOW, 0.025)
	s.ball(Vector3(0, 0.845, 0.3), Vector3(0.05, 0.05, 0.025), Color("a8e4ff"), Color("3a9ae0"), 10, 5)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.34, 0.92, 0)
		var wrist := sh + Vector3(side * 0.19, -0.3, 0.12)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh.lerp(wrist, 0.5) + Vector3(side * 0.03, 0, 0), wrist], [Vector2(0.1, 0.1), Vector2(0.095, 0.095), Vector2(0.09, 0.09)], [blue, blue, blue_low], 8, FWD)
		s.gloss(0.4)
		s.ball(sh + Vector3(side * 0.04, 0.05, 0), Vector3(0.17, 0.13, 0.17), marble, marble_low, 11, 7)
		s.ring(sh + Vector3(side * 0.06, 0.0, 0), Vector3(side * 0.5, 1, 0), 0.155, 0.026, GOLD_HI, GOLD_LOW, 12, 4)
		s.tube([sh.lerp(wrist, 0.52) + Vector3(side * 0.03, 0, 0), wrist], [Vector2(0.11, 0.11), Vector2(0.115, 0.115)], [marble, marble_low], 10, FWD)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.gloss(0.0)
		s.ball(wrist + Vector3(side * 0.01, -0.06, 0.02), Vector3(0.105, 0.1, 0.11), GOLD_HI, GOLD_LOW, 8, 5)
		if side < 0.0:
			_halberd(s, wrist + Vector3(-0.02, -0.07, 0.06))
		else:
			_shield(s, wrist + Vector3(0.1, -0.02, 0.1), Vector3(0.55, 0.12, 0.85))
		_plumes(s, side, Vector3(side * 0.14, 0.92, -0.26), 0.86, 0.72, Color("7ea8dc"), Color("aabfe4"), Color("d0d8ea"), "chest", 6)
	s.bone("head", "chest", Vector3(0, 1.02, 0.02))
	var c := Vector3(0, 1.38, 0.05)
	var a := Vector3(0.4, 0.37, 0.37)
	var skin := _face(s, c, a, Color("e6b89e"), Color("cc9080"))
	s.cling(skin)
	s.eyes("head", c, a, 24, -7, 0.115, Color("1f5fae"), Color("74dcfa"), "cute", Color("8a5a3c"))
	s.cheeks(c, a, 42, -27, 0.13, Color("ec8a88"))
	s.line_on(c, a, 0, -29, T.arc(0.11, 0.1), 0.012, Color("7c3a40"))
	for side: float in [-1.0, 1.0]:
		s.line_on(c, a, side * 25, 15, PackedVector2Array([Vector2(-0.17, -0.02 + side * 0.05), Vector2(0, 0.03), Vector2(0.17, -0.02 - side * 0.05)]), 0.024, Color("a8763c"))
	s.cling()
	# The helmet: a marble dome open at the face, gold rim, cheek plates, wings and a crest.
	s.gloss(0.5)
	var dome := []
	for i in 8:
		var an := deg_to_rad(lerpf(8.0, 89.0, float(i) / 7.0))
		dome.append({"c": c + Vector3(0, 0.05 + sin(an) * 0.4, -0.035), "u": X * 0.45 * cos(an), "w": FWD * 0.43 * cos(an), "col": marble_low.lerp(marble, float(i) / 5.0 if i < 5 else 1.0)})
	s.loft(dome, 18)
	var back := []
	for i in 5:
		var h := float(i) / 4.0
		back.append({"c": c + Vector3(0, lerpf(0.11, -0.27, h), -0.035), "u": X * lerpf(0.45, 0.4, h), "w": FWD * -lerpf(0.43, 0.4, h), "col": marble.lerp(marble_low, h)})
	s.loft(back, 12, deg_to_rad(-22), deg_to_rad(202))
	s.ring(c + Vector3(0, 0.12, -0.035), UP, 0.445, 0.034, GOLD_HI, GOLD_LOW, 18, 5, 0.96)
	s.plate(PackedVector2Array([Vector2(-0.05, 0.1), Vector2(0, 0.2), Vector2(0.05, 0.1), Vector2(0.035, -0.02), Vector2(0, -0.08), Vector2(-0.035, -0.02)]), Transform3D(Basis(), c + Vector3(0, 0.12, 0.42)), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			s.tuft(c + Vector3(side * 0.42, 0.13 - 0.03 * i, 0.02), Vector3(side * 0.42, 0.95 - 0.36 * float(i), -0.6).normalized(), Vector3(0, 0.1, 0), 0.38 - 0.055 * i, Vector2(0.055, 0.025), GOLD, GOLD_HI, X, 3, 5)
		s.ball(c + Vector3(side * 0.44, 0.1, 0.03), Vector3(0.05, 0.08, 0.08), GOLD_HI, GOLD_LOW, 8, 5)
	s.gloss(0.0)
	s.bone("sway_plume", "head", c + Vector3(0, 0.44, -0.05))
	for i in 7:
		var t := float(i) / 6.0
		var an := deg_to_rad(lerpf(62.0, 190.0, t))
		var out := Vector3(0, sin(an), cos(an))
		s.tuft(c + Vector3(0, 0.05, -0.035) + out * 0.4, (out + Vector3(0, 0.25, -0.35)).normalized(), Vector3(0, -0.1, -0.2), 0.3 - 0.04 * absf(t - 0.4), Vector2(0.09, 0.075), blue_low, Color("6cc0f0"), X, 4, 5)


func _halberd(s: T, at: Vector3) -> void:
	var up := Vector3(-0.42, 0.8, 0.45).normalized()
	var out := (Vector3(-1, 0, 0.35) - up * up.dot(Vector3(-1, 0, 0.35))).normalized()
	s.tube([at - up * 0.52, at + up * 0.72], [Vector2(0.028, 0.028)], [Color("4a5cae"), Color("3c4c98")], 7)
	s.gloss(0.6)
	s.ball(at - up * 0.54, Vector3.ONE * 0.05, GOLD_HI, GOLD_LOW, 8, 5)
	s.ring(at + up * 0.66, up, 0.036, 0.02, GOLD_HI, GOLD_LOW, 10, 5)
	var steel := Color("bcd4ea")
	var frame := Transform3D(Basis(out, up, out.cross(up)), at + up * 0.7)
	s.plate(PackedVector2Array([Vector2(0.02, -0.06), Vector2(0.14, -0.16), Vector2(0.28, -0.1), Vector2(0.33, 0.06), Vector2(0.28, 0.22), Vector2(0.16, 0.26), Vector2(0.02, 0.14)]), frame, 0.05, steel, steel.darkened(0.15), GOLD_HI, 0.02)
	s.plate(PackedVector2Array([Vector2(-0.02, 0.12), Vector2(-0.22, 0.08), Vector2(-0.02, -0.04)]), frame, 0.045, GOLD_HI, GOLD, GOLD_LOW, 0.015)
	s.plate(PackedVector2Array([Vector2(-0.05, 0.1), Vector2(-0.06, 0.26), Vector2(0, 0.52), Vector2(0.06, 0.26), Vector2(0.05, 0.1)]), frame, 0.05, steel.lightened(0.2), steel, GOLD, 0.02)
	s.gloss(0.0)


func _shield(s: T, at: Vector3, n: Vector3) -> void:
	n = n.normalized()
	var x := UP.cross(n).normalized()
	var y := n.cross(x)
	s.gloss(0.5)
	s.dome(at, n, y, 0.27, 0.27, 0.08, Color("4a98dc"), Color("2c5cac"), 16, 3)
	s.dome(at + n * 0.002, -n, y, 0.27, 0.27, 0.01, GOLD, GOLD_LOW, 16, 1)
	s.ring(at, n, 0.27, 0.032, GOLD_HI, GOLD_LOW, 18, 5)
	# A pair of wings and a sun on it.
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var an := deg_to_rad(20.0 + 26.0 * i)
			var out := x * cos(an) * side + y * sin(an)
			s.tuft(at + n * 0.075 - y * 0.05 + out * 0.03, (out - n * 0.2).normalized(), Vector3.ZERO, 0.18, Vector2(0.03, 0.012), Color("c8d4ea"), Color("e0e8f4"), n, 3, 5)
	s.ball(at + n * 0.085 - y * 0.03, Vector3.ONE * 0.055, GOLD_HI, GOLD, 10, 6)
	s.gloss(0.0)


## A child seer riding a cloud: cloud-puff hair under a violet hood, a third eye of gold, an
## orb of weather turning between open hands.
func sky_oracle(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("f4d8ff")
	s.rim_amount = 0.45
	var robe := Color("7450b8")
	var robe_low := Color("4c348c")
	var lining := Color("e8a0c0")
	# The cloud it rides.
	_puffs(s, Vector3(0, 0.2, 0), [[0, 0.02, 0, 0.34], [0.34, -0.01, 0.06, 0.22], [-0.34, -0.01, 0.06, 0.22], [0.18, -0.03, 0.28, 0.2], [-0.18, -0.03, 0.28, 0.2], [0.2, 0.0, -0.26, 0.23], [-0.2, 0.0, -0.26, 0.23]])
	s.bone("tail", "body", Vector3(0, 0.2, -0.4))
	_puffs(s, Vector3(0, 0.2, -0.5), [[0, 0, 0, 0.17], [0.05, 0.03, -0.2, 0.12], [0.07, 0.08, -0.36, 0.07]])
	s.bone("chest", "body", Vector3(0, 0.45, 0))
	_skirt(s, [[1.02, 0.2, 0.17, 0, robe], [0.86, 0.27, 0.24, 0, robe], [0.66, 0.33, 0.3, 0, robe], [0.46, 0.4, 0.37, 0, robe], [0.3, 0.46, 0.43, 0, robe_low], [0.25, 0.47, 0.44, 0, GOLD_HI], [0.22, 0.46, 0.43, 0, GOLD]], 8, 0.07, 32)
	# A gold sash with a tail, stars on the robe.
	s.gloss(0.4)
	s.ring(Vector3(0, 0.76, 0), UP, 0.29, 0.04, GOLD_HI, GOLD_LOW, 20, 6, 0.9)
	s.plate(PackedVector2Array([Vector2(-0.06, 0.0), Vector2(0.06, 0.0), Vector2(0.09, -0.34), Vector2(0.0, -0.42), Vector2(-0.09, -0.34)]), Transform3D(Basis(X, Vector3(0, 0.95, 0.32).normalized() * -1.0 * -1.0, Vector3(0, -0.32, 0.95).normalized()), Vector3(0, 0.76, 0.3)), 0.025, lining, Color("c8709c"), GOLD, 0.0)
	for k: Array in [[42.0, 0.5, 0.06], [-46.0, 0.44, 0.07], [74.0, 0.38, 0.05], [-80.0, 0.56, 0.05], [150.0, 0.5, 0.07], [-140.0, 0.42, 0.06]]:
		var an := deg_to_rad(k[0])
		var out := Vector3(sin(an), 0.14, cos(an)).normalized()
		var wide := lerpf(0.42, 0.35, (float(k[1]) - 0.4) / 0.2)
		s.plate(T.star(4, k[2], float(k[2]) * 0.4), Transform3D(Basis(UP.cross(out).normalized(), out.cross(UP.cross(out).normalized()), out), Vector3(sin(an) * wide, k[1], cos(an) * wide * 0.94)), 0.02, GOLD_HI, GOLD, GOLD, 0.01)
	s.gloss(0.0)
	# The shoulder cape.
	_skirt(s, [[1.08, 0.17, 0.15, 0, robe.lightened(0.1)], [1.0, 0.27, 0.24, 0, robe.lightened(0.1)], [0.9, 0.35, 0.3, 0, robe.lightened(0.05)], [0.87, 0.36, 0.31, 0, GOLD_HI], [0.85, 0.35, 0.3, 0, GOLD]], 7, 0.05, 28)
	var skin_tone := Color("e4bcac")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.27, 0.93, 0.02)
		var wrist := sh + Vector3(side * 0.1, -0.2, 0.3)
		s.bone("arm_" + tag, "chest", sh)
		# A wide bell sleeve.
		s.tube([sh, sh.lerp(wrist, 0.45) + Vector3(side * 0.04, -0.03, 0), wrist + Vector3(0, -0.03, 0.0), wrist + Vector3(0, -0.035, 0.02)], [Vector2(0.1, 0.1), Vector2(0.12, 0.14), Vector2(0.14, 0.21), Vector2(0.145, 0.215)], [robe, robe, robe, GOLD_HI], 12)
		s.ball(wrist + Vector3(0, -0.03, 0.005), Vector3(0.135, 0.2, 0.02), lining, Color("a8588c"), 10, 6)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.limb([wrist + Vector3(0, 0, -0.03), wrist + Vector3(0, 0.0, 0.07)], [Vector2(0.06, 0.06), Vector2(0.065, 0.075)], [skin_tone], 9)
		s.ball(wrist + Vector3(-side * 0.055, 0.05, 0.08), Vector3(0.028, 0.05, 0.03), skin_tone, skin_tone, 7, 5)
	# The orb: weather in glass, a gold ring about it.
	s.bone("spin_orb", "chest", Vector3(0, 0.84, 0.52))
	var orb := Vector3(0, 0.84, 0.52)
	s.gloss(1.0)
	s.ball(orb, Vector3.ONE * 0.155, Color("8ce4f8"), Color("3a78d0"), 16, 10)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.patch(orb, Vector3.ONE * 0.155, 20, 8, T.bolt(0.55), Color("fff0a0"), Color("ffd040"), 0.006, 2)
	s.patch(orb, Vector3.ONE * 0.155, 200, 0, T.star(5, 0.55, 0.25), Color("ffffff"), Color("c8f4ff"), 0.006, 2)
	s.paint(T.LIT, 0.6)
	s.ring(orb, Vector3(0.35, 1, 0.1), 0.215, 0.016, GOLD_HI, GOLD_LOW, 22, 5)
	s.gloss(0.0)
	# The head.
	s.bone("head", "chest", Vector3(0, 1.06, 0.02))
	var c := Vector3(0, 1.43, 0.08)
	var a := Vector3(0.38, 0.35, 0.34)
	var first := _face(s, c, a, skin_tone, Color("c8949c"))
	s.cling(first)
	s.eyes("head", c, a, 25, -8, 0.115, Color("8a4ac0"), Color("f4a8f0"), "cute", Color("c4988f"))
	s.cheeks(c, a, 43, -28, 0.14, Color("f08ca8"))
	s.line_on(c, a, 0, -30, T.arc(0.1, 0.09), 0.012, Color("7a3a5c"))
	for side: float in [-1.0, 1.0]:
		s.line_on(c, a, side * 25, 13, T.arc(0.15, -0.06), 0.02, Color("a48cd4"))
	s.cling()
	# Hair of cloud round the brow, puffs at the cheeks, all in a violet hood.
	_puffs(s, c, [[0.0, 0.27, 0.22, 0.13], [0.17, 0.24, 0.2, 0.125], [-0.17, 0.24, 0.2, 0.125], [0.3, 0.13, 0.12, 0.12], [-0.3, 0.13, 0.12, 0.12], [0.35, -0.04, 0.08, 0.12], [-0.35, -0.04, 0.08, 0.12], [0.33, -0.2, 0.08, 0.13], [-0.33, -0.2, 0.08, 0.13], [0.28, -0.35, 0.12, 0.1], [-0.28, -0.35, 0.12, 0.1]], Color("e4d4ea"), Color("a48cd4"))
	var hood := []
	for k: Array in [[-0.34, 0.27, 0.26, -0.06], [-0.2, 0.4, 0.36, -0.08], [0.0, 0.445, 0.4, -0.09], [0.18, 0.42, 0.39, -0.09], [0.32, 0.33, 0.33, -0.1], [0.44, 0.19, 0.22, -0.13], [0.54, 0.07, 0.1, -0.19], [0.58, 0.01, 0.01, -0.22]]:
		hood.append(k)
	# The hood opens to the front: rings from side to side round the back.
	var grid := []
	var tones := []
	var mids := []
	for k: Array in hood:
		var row := PackedVector3Array()
		var col := PackedColorArray()
		var open := 58.0 * smoothstep(0.42, 0.2, float(k[0]))
		for j in 19:
			var u := float(j) / 18.0
			var an := deg_to_rad(lerpf(90.0 + open, 450.0 - open, u))
			row.append(c + Vector3(cos(an) * float(k[1]), k[0], float(k[3]) + sin(an) * float(k[2])))
			col.append(robe.lerp(robe_low, 0.5 - float(k[0])) if absf(u - 0.5) < 0.47 else GOLD_HI)
		grid.append(row)
		tones.append(col)
		mids.append(c + Vector3(0, float(k[0]) * 0.8, float(k[3])))
	_sheet(s, grid, tones, mids)
	# The third eye and a crescent over the brow.
	s.paint(T.LIT, 0.6)
	var gem := c + Vector3(0, 0.4, 0.24)
	s.plate(PackedVector2Array([Vector2(-0.15, 0), Vector2(-0.07, 0.07), Vector2(0, 0.09), Vector2(0.07, 0.07), Vector2(0.15, 0), Vector2(0.07, -0.065), Vector2(0, -0.085), Vector2(-0.07, -0.065)]), Transform3D(Basis(X, Vector3(0, 0.88, -0.47), Vector3(0, 0.47, 0.88)).orthonormalized(), gem), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.paint(T.GLOW)
	s.ball(gem + Vector3(0, 0.018, 0.034), Vector3(0.05, 0.055, 0.03), Color("d8fcff"), Color("58ccf4"), 10, 6)
	s.paint(T.LIT, 0.6)
	var moon := PackedVector2Array()
	for i in 11:
		var an := deg_to_rad(lerpf(200.0, 340.0, float(i) / 10.0))
		moon.append(Vector2(cos(an), sin(an)) * 0.2 + Vector2(0, 0.2))
	for i in range(9, 0, -1):
		var an := deg_to_rad(lerpf(200.0, 340.0, float(i) / 10.0))
		moon.append(Vector2(cos(an) * 0.19, sin(an) * 0.125 + 0.165))
	s.plate(moon, Transform3D(Basis(), c + Vector3(0, 0.53, 0.05)), 0.045, GOLD_HI, GOLD, GOLD_LOW)
	# Embroidered on the hood's back: a crescent, stars over it.
	for k: Array in [[0.0, 0.1, 5, 0.12], [-34.0, 20.0, 4, 0.075], [34.0, 20.0, 4, 0.075], [-20.0, -20.0, 4, 0.06], [22.0, -16.0, 4, 0.06], [2.0, 34.0, 4, 0.06]]:
		var d := _dir(180.0 + float(k[0]), k[1])
		var side := UP.cross(d).normalized()
		s.plate(T.star(k[2], k[3], float(k[3]) * 0.42), Transform3D(Basis(side, d.cross(side), d), c + Vector3(d.x * 0.435, d.y * 0.42 + 0.02, -0.09 + d.z * 0.385)), 0.05, GOLD_HI, GOLD, GOLD, 0.01)
	s.gloss(0.0)


## A sprite of the high wind: a teal drop of air with a curl of gust for hair, its body a
## spinning funnel, feathers and gold bangles caught in it.
func sky_wind_spirit(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("e0fff4")
	s.rim_amount = 0.55
	var teal := Color("44b8c4")
	var deep := Color("1f7ca8")
	var mint := Color("b0ecdc")
	# The funnel: a screw of air that turns.
	s.bone("spin_funnel", "body", Vector3(0, 0.5, 0))
	var grid := []
	var tones := []
	var mids := []
	for i in 17:
		var h := float(i) / 16.0
		var y := lerpf(1.02, 0.0, h)
		var r := lerpf(0.36, 0.03, pow(h, 0.8)) + 0.05 * sin(h * PI)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 20:
			var an := TAU * float(j) / 20.0
			var wave := 0.5 + 0.5 * cos(an * 2.0 + h * 17.0)
			row.append(Vector3(cos(an) * r * (0.9 + 0.26 * wave), y - 0.05 * wave, sin(an) * r * (0.9 + 0.26 * wave)))
			col.append(deep.lerp(teal, 1.0 - h * 0.7).lerp(mint, smoothstep(0.55, 0.95, wave)))
		grid.append(row)
		tones.append(col)
		mids.append(Vector3(0, y, 0))
	_sheet(s, grid, tones, mids, true)
	# Ribbons of wind wheeling round it.
	s.bone("spin_ribbon", "body", Vector3(0, 0.5, 0))
	for k: Array in [[0.0, 0.62, 0.52, 0.13], [2.3, 0.36, 0.4, 0.1], [4.2, 0.8, 0.6, 0.1]]:
		var path := []
		var radii := []
		for i in 12:
			var h := float(i) / 11.0
			var an := float(k[0]) + h * 3.3
			path.append(Vector3(cos(an) * float(k[2]), float(k[1]) + 0.12 * h, sin(an) * float(k[2])))
			radii.append(Vector2(0.016, float(k[3]) * 0.55 * sin(PI * (0.04 + 0.92 * h))))
		s.tube(path, radii, [CLOUD, Color("c4ece8"), mint, teal], 6, UP)
	# The body and face, one big soft drop.
	s.bone("chest", "body", Vector3(0, 0.95, 0))
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 1.05, 0))
	var c := Vector3(0, 1.36, 0.02)
	var a := Vector3(0.48, 0.42, 0.42)
	var skin := s.tris()
	_skin(s, c, func(d: Vector3) -> Vector3:
		var p := Vector3(d.x * a.x, d.y * a.y, d.z * a.z)
		return p * (1.0 + 0.06 * smoothstep(0.0, -0.8, d.y)), func(d: Vector3) -> Color: return deep.lerp(teal, smoothstep(-0.9, 0.1, d.y)).lerp(mint, smoothstep(0.35, 1.0, d.y)), 15, 22)
	_mask(s, c, func(d: Vector3) -> Vector3: return Vector3(d.x * a.x, d.y * a.y, d.z * a.z) * (1.0 + 0.06 * smoothstep(0.0, -0.8, d.y)), [Vector2(0, 14), Vector2(14, 26), Vector2(34, 26), Vector2(50, 8), Vector2(54, -14), Vector2(44, -34), Vector2(22, -46), Vector2(0, -48)], Vector2(0, -12),
		func(_y: float, p: float) -> Color: return Color("d0ece4").lerp(Color("9cd8d8"), smoothstep(-5.0, -45.0, p)), 0.012)
	s.cling(skin)
	s.eyes("head", c, a, 24, 0, 0.13, Color("0c5c94"), Color("5cf0d8"))
	s.cheeks(c, a, 43, -20, 0.13, Color("f098ac"))
	s.mouth(c, a, 0, -21, 0.13, 0.17)
	s.paint(T.LIT)
	s.cling()
	# The hair: a great curl of gust and two side curls.
	s.bone("sway_hair", "head", c + Vector3(0, 0.36, -0.05))
	var curl := []
	var width := []
	var shade := []
	for i in 15:
		var h := float(i) / 14.0
		var an := deg_to_rad(-40.0 + 470.0 * h)
		var r := lerpf(0.34, 0.05, h)
		curl.append(c + Vector3(0.0, 0.56, -0.06) + Vector3(-cos(an) * r * 0.95 + 0.06, sin(an) * r * 0.85, 0.04 * h) if h > 0.0 else c + Vector3(-0.1, 0.24, -0.06))
		width.append(Vector2.ONE * (0.15 * pow(1.0 - h, 0.55) + 0.02))
		shade.append(teal.lerp(mint, h).lerp(CLOUD, h * 0.6))
	s.tube(curl, width, shade, 10, FWD)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.42, 0.12, -0.04))
		for i in 3:
			var d := Vector3(side, 0.55 - 0.5 * i, -0.45).normalized()
			_lock(s, [c + Vector3(side * 0.4, 0.14 - 0.1 * i, -0.04), c + Vector3(side * 0.56, 0.2 - 0.14 * i, -0.08), c + Vector3(side * 0.72, 0.2 - 0.18 * i, -0.18), c + Vector3(side * 0.78, 0.4 - 0.24 * i, -0.26)], Vector3(side * 0.3, 0.3, 1), 0.085 - 0.012 * i, 0.04, teal, mint, mint, CLOUD, 5, 0.7)
		# The arms: gusts that end in a curl, a gold bangle on each.
		var sh := Vector3(side * 0.34, 1.0, 0.04)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.2, -0.1, 0.06), sh + Vector3(side * 0.34, -0.06, 0.16)], [Vector2(0.09, 0.09), Vector2(0.075, 0.075), Vector2(0.085, 0.085)], [teal, teal, mint], 9, FWD)
		s.gloss(0.6)
		s.ring(sh + Vector3(side * 0.24, -0.095, 0.085), Vector3(side, 0.1, 0.5), 0.085, 0.022, GOLD_HI, GOLD_LOW, 12, 6)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, sh + Vector3(side * 0.34, -0.06, 0.16))
		s.ball(sh + Vector3(side * 0.38, -0.04, 0.19), Vector3(0.11, 0.1, 0.1), mint, teal, 10, 7)
		for i in 3:
			s.tuft(sh + Vector3(side * 0.42, -0.04 + 0.05 * (i - 1), 0.2), Vector3(side * 0.9, 0.2 + 0.4 * (i - 1), 0.4).normalized(), Vector3(-side * 0.1, 0.4, 0), 0.15, Vector2(0.036, 0.03), mint, CLOUD, FWD, 3, 5)
	# A gold wind-eye on the brow.
	s.gloss(0.6)
	s.plate(T.star(4, 0.1, 0.045), Transform3D(Basis(X, Vector3(0, 0.75, -0.66).normalized(), Vector3(0, 0.66, 0.75).normalized()), c + Vector3(0, 0.29, 0.3)), 0.03, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.gloss(0.0)


## The golden storm: a steel-blue war pegasus in gold barding, its mane and tail lightning.
func sky_storm_pegasus(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("fff0a8")
	s.rim_amount = 0.5
	var coat := Color("5670b4")
	var top := Color("3a4c90")
	var low := Color("8ca0d0")
	var bolt := [Color("ffb01e"), Color("ffd93c"), Color("fff6b0")]
	var white := Color("ccd2e2")
	var body := [[-0.7, 0.98, 0.02, 0.02, 0.02], [-0.65, 0.98, 0.17, 0.16, 0.17], [-0.52, 0.97, 0.32, 0.3, 0.31], [-0.28, 0.95, 0.37, 0.35, 0.33], [0.0, 0.95, 0.35, 0.34, 0.31], [0.26, 0.98, 0.38, 0.39, 0.37], [0.46, 1.03, 0.34, 0.37, 0.36], [0.6, 1.06, 0.2, 0.23, 0.22], [0.66, 1.07, 0.02, 0.02, 0.02]]
	_barrel(s, body, top, coat, low)
	for f: Array in [["fl", 0.22, 0.36], ["fr", -0.22, 0.36], ["bl", 0.22, -0.42], ["br", -0.22, -0.42]]:
		var hip := Vector3(f[1], 0.84, f[2])
		var w := 1.25 if float(f[2]) < 0.0 else 1.0
		_leg(s, f[0], hip, [[0.2, 0, 0.03, 0.04, coat], [0.1, 0, 0.13 * w, 0.16 * w, coat], [-0.08, 0, 0.15 * w, 0.19 * w, coat], [-0.28, 0, 0.12, 0.14, coat], [-0.44, 0, 0.1, 0.11, top], [-0.58, 0, 0.1, 0.105, top], [-0.72, 0.01, 0.12, 0.125, top]])
		s.gloss(0.6)
		_hoof(s, hip + Vector3(0, -0.84, 0.02), 0.15, 0.17, GOLD_HI, GOLD_LOW)
		# A greave of gold, a storm puff at the heel with a spark in it.
		s.tube([hip + Vector3(0, -0.36, 0.01), hip + Vector3(0, -0.6, 0.01)], [Vector2(0.135, 0.135), Vector2(0.125, 0.125)], [GOLD_HI, GOLD_LOW], 12)
		s.plate(PackedVector2Array([Vector2(-0.07, 0), Vector2(0, 0.16), Vector2(0.07, 0), Vector2(0, -0.1)]), Transform3D(Basis(), hip + Vector3(0, -0.4, 0.14)), 0.03, white, GOLD_HI, GOLD, 0.02)
		s.gloss(0.0)
		_puffs(s, hip + Vector3(0, -0.66, -0.08), [[0.07, 0, 0, 0.085], [-0.07, 0, 0, 0.085], [0, 0.05, -0.05, 0.09]], Color("a4aed4"), Color("5c68ac"))
	# The barding: a skirt of plates behind, a peytral before.
	s.bone("body")
	s.gloss(0.5)
	var edge := func(h: float) -> Vector2:
		var a := 40.0 - 52.0 * pow(sin(PI * lerpf(0.1, 0.9, h)), 0.8)
		return Vector2(a, 180.0 - a)
	_shell(s, body, -0.64, -0.14, func(h: float) -> Vector2: return (edge.call(h) as Vector2) + Vector2(-8, 8), 1.05, func(_h: float, _u: float) -> Color: return GOLD_HI, 9, 16)
	_shell(s, body, -0.6, -0.18, edge, 1.08, func(_h: float, u: float) -> Color: return white.lerp(Color("8494c8"), pow(absf(u * 2.0 - 1.0), 2.0)), 9, 16)
	_shell(s, body, 0.26, 0.63, func(h: float) -> Vector2: return Vector2(208.0 - 30.0 * h, 332.0 + 30.0 * h), 1.07, func(_h: float, u: float) -> Color: return GOLD_HI.lerp(GOLD, absf(u * 2.0 - 1.0)), 7, 14)
	_gem(s, Vector3(0, 1.02, 0.7), Vector3(0.1, 0.12, 0.06), Color("a8f0ff"), Color("2a90d8"), 6, 4, 0.12)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		var at := _on(body, -0.4, 90.0 - side * 66.0, 1.12)
		var out := Vector3(side * 0.9, 0.42, 0).normalized()
		s.plate(T.bolt(0.17), Transform3D(Basis(FWD * -side, out.cross(FWD * -side) * 1.0, out), at), 0.025, bolt[2], bolt[1], bolt[0], 0.0)
	s.paint(T.LIT, 0.0)
	# The tail: a storm of gold thrown up and back, sparks leaping off it.
	var mane := [Color("c47a18"), Color("e8a828"), Color("f4c83c"), Color("ffeea0")]
	s.bone("tail", "body", Vector3(0, 1.12, -0.6))
	for k: Array in [[0.0, 1.0, 0.17], [0.5, 0.82, 0.13], [-0.5, 0.82, 0.13], [0.25, 0.62, 0.12], [-0.25, 0.58, 0.12]]:
		var x := float(k[0])
		var l := float(k[1])
		_lock(s, [Vector3(x * 0.08, 1.1, -0.56), Vector3(x * 0.3, 1.5, -0.8), Vector3(x * 0.7, 1.26 - l * 0.5, -1.0 - 0.2 * l), Vector3(x * 0.6, 1.3 - l * 0.72, -1.0 - 0.6 * l)], Vector3(x * 0.6, 0.8, -0.5), k[2], 0.08, mane[0], mane[1], mane[2], mane[3], 7, 0.5, 6)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		_spark(s, Vector3(side * 0.1, 1.2, -0.76), Vector3(side * 0.75, 0.7, -0.7), Vector3(-side * 0.2, 0.7, 0.7), 0.15, bolt)
	s.paint(T.LIT)
	# The neck, its crinet of plates.
	var c := Vector3(0, 1.84, 0.66)
	s.bone("neck", "body", Vector3(0, 1.2, 0.34))
	var first := s.verts.size()
	s.tube([Vector3(0, 1.0, 0.24), Vector3(0, 1.26, 0.38), Vector3(0, 1.5, 0.48), Vector3(0, 1.76, 0.56)], [Vector2(0.34, 0.32), Vector2(0.27, 0.27), Vector2(0.23, 0.23), Vector2(0.23, 0.22)], [coat], 16)
	s.soften(first, "body", "neck", Vector3(0, 1.0, 0.24), Vector3(0, 1.3, 0.4))
	s.gloss(0.5)
	for i in 3:
		var at := Vector3(0, 1.24, 0.37).lerp(Vector3(0, 1.52, 0.49), float(i) / 2.0)
		s.ring(at, Vector3(0, 0.92, 0.38), 0.302 - 0.02 * i, 0.04, GOLD_HI, GOLD_LOW, 18, 6)
	s.gloss(0.0)
	s.bone("head", "neck", Vector3(0, 1.68, 0.52))
	var skin := s.tris()
	_horse_head(s, c, 1.0, top, coat, low)
	s.cling(skin)
	var r := Vector3(0.39, 0.36, 0.38)
	s.eyes("head", c, r, 36, 1, 0.122, Color("b4680a"), Color("fff07a"), "angry", top)
	s.cling()
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(_horse_pt(c, 1.0, 0.56, 90.0 - side * 42.0, 0.96), Vector3(0.02, 0.026, 0.02), Color("2a3468"), Color("2a3468"), 8, 5)
	# The chanfron: a gold mask down the face with a blade of a horn.
	s.paint(T.LIT, 0.6)
	var face := []
	var tones := []
	var mids := []
	for i in 9:
		var h := float(i) / 8.0
		var along := lerpf(-0.14, 0.47, h)
		var half := lerpf(40.0, 26.0, h) * (1.0 if i < 8 else 0.1) * (0.55 if i == 0 else 1.0)
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 7:
			var u := float(j) / 3.0 - 1.0
			row.append(_horse_pt(c, 1.0, along, 90.0 + u * half, 1.05 if absf(u) < 0.95 else 1.02))
			col.append(GOLD_HI if absf(u) < 0.5 else GOLD)
		face.append(row)
		tones.append(col)
		mids.append(c + HEAD_DIR * along)
	_sheet(s, face, tones, mids)
	var brow := _horse_pt(c, 1.0, 0.06, 90, 1.0)
	_cut_horn(s, [brow, brow + Vector3(0, 0.24, 0.13), brow + Vector3(0, 0.62, 0.28)], [0.075, 0.06, 0.0], [GOLD, Color("ffe08a"), Color("fff8dc")], 5, 0.3)
	_gem(s, brow + Vector3(0, -0.07, 0.12), Vector3(0.05, 0.06, 0.04), Color("a8f0ff"), Color("2a90d8"), 6, 4, 0.12)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.21, 0.3, -0.06)
		s.bone("ear_" + tag, "head", root)
		_ear(s, root, Vector3(side * 0.45, 1, -0.15), Vector3(side * 0.4, 0, 1), 0.33, 0.095, coat, top, Color("a8b4e8"), Color("5a68b0"), 0.05)
	# The mane: swept back like wind-torn flame, two sparks standing in it.
	s.bone("sway_mane", "head", c + Vector3(0, 0.3, -0.1))
	for k: Array in [[0.0, 0.46, 0.12], [0.45, 0.36, 0.1], [-0.45, 0.36, 0.1]]:
		var x := float(k[0])
		var root := c + Vector3(x * 0.16, 0.31, -0.02)
		_lock(s, [root, root + Vector3(x * 0.3, 0.24, 0.12), root + Vector3(x * 0.55, float(k[1]) * 0.8, -0.16), root + Vector3(x * 0.6, float(k[1]) * 0.8, -0.5)], Vector3(x * 1.4, 1, 0.5), k[2], 0.07, mane[0], mane[1], mane[2], mane[3], 5, 0.7, 6)
	s.bone("neck")
	s.tube([Vector3(0, 2.14, 0.5), Vector3(0, 2.02, 0.34), Vector3(0, 1.72, 0.27), Vector3(0, 1.4, 0.14), Vector3(0, 1.26, 0.0)], [Vector2(0.03, 0.03), Vector2(0.11, 0.1), Vector2(0.12, 0.1), Vector2(0.11, 0.09), Vector2(0.01, 0.01)], [mane[2], mane[1], mane[1], mane[2], mane[3]], 7)
	for i in 5:
		var h := float(i) / 4.0
		var root := Vector3(0, 2.06, 0.42).lerp(Vector3(0, 1.36, 0.14), h)
		var l := 0.56 - 0.14 * h
		for side: float in [-1.0, 1.0]:
			_lock(s, [root, root + Vector3(side * 0.22, 0.16, -0.12), root + Vector3(side * 0.34, -0.02, -l * 0.6), root + Vector3(side * 0.3, -0.12, -l)], Vector3(side, 0.7, 0.0), 0.165, 0.06, mane[0], mane[1], mane[2], mane[3], 5, 0.6, 5)
	s.paint(T.GLOW)
	for i in 3:
		var root := Vector3(0, 2.02, 0.28).lerp(Vector3(0, 1.52, 0.1), float(i) * 0.5)
		_spark(s, root, Vector3(0, 0.75 - 0.2 * i, -1), X, 0.2 - 0.02 * i, bolt)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		_plumes(s, side, Vector3(side * 0.3, 1.24, 0.02), 1.5, 1.2, Color("4458a4"), Color("a8b4d8"), Color("e8b448"))
		s.bone("wing_" + ("l" if side > 0.0 else "r"))
		s.gloss(0.5)
		_gem(s, Vector3(side * 0.42, 1.3, 0.06), Vector3(0.14, 0.17, 0.17), GOLD_HI, GOLD_LOW, 8, 5, 0.08, side)
		s.gloss(0.0)


## A bolt of lightning growing from `at` along `dir`, its flat side to `face`, `size` half as
## long as it.
func _spark(s: T, at: Vector3, dir: Vector3, face: Vector3, size: float, ramp: Array) -> void:
	dir = dir.normalized()
	face = (face - dir * face.dot(dir)).normalized()
	s.plate(T.bolt(size), Transform3D(Basis((-dir).cross(face), -dir, face), at + dir * size * 0.86), size * 0.2, ramp[1], ramp[2], ramp[0], size * 0.03)


## A commander of the sun: crimson and gold, hair like fire, a sun behind the head, golden
## wings, a greatsword with an ember for a heart.
func sky_high_warden(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ffd890")
	s.rim_amount = 0.5
	var red := Color("c03444")
	var red_low := Color("7c1c3c")
	var gold := Color("dca03a")
	var gold_low := Color("94581e")
	var ivory := Color("d4c8bc")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.18, 0.6, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(side * 0.01, -0.2, 0), hip + Vector3(side * 0.02, -0.46, 0)], [Vector2(0.14, 0.14), Vector2(0.12, 0.12), Vector2(0.11, 0.11)], [ivory.darkened(0.2)], 10)
		s.gloss(0.5)
		s.tube([hip + Vector3(side * 0.01, -0.2, 0), hip + Vector3(side * 0.02, -0.34, 0), hip + Vector3(side * 0.02, -0.52, 0)], [Vector2(0.15, 0.15), Vector2(0.135, 0.135), Vector2(0.15, 0.15)], [gold.lightened(0.15), gold, gold_low], 12)
		s.ball(hip + Vector3(side * 0.02, -0.51, 0.06), Vector3(0.15, 0.1, 0.21), gold, gold_low, 12, 6)
		s.plate(T.star(6, 0.09, 0.05), Transform3D(Basis(), hip + Vector3(side * 0.01, -0.21, 0.15)), 0.03, gold.lightened(0.25), gold, gold_low, 0.02)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.66, 0))
	# The tabard and tassets.
	_skirt(s, [[0.86, 0.28, 0.25, 0, red], [0.7, 0.34, 0.31, 0, red], [0.54, 0.4, 0.37, 0, red], [0.4, 0.45, 0.42, 0, red_low], [0.36, 0.455, 0.425, 0, gold], [0.34, 0.44, 0.41, 0, gold_low]], 8, 0.07, 32)
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		s.plate(PackedVector2Array([Vector2(-0.12, 0.04), Vector2(0.12, 0.04), Vector2(0.15, -0.2), Vector2(0.0, -0.34), Vector2(-0.15, -0.2)]), Transform3D(Basis(Vector3(0.62, 0, -side * 0.78), Vector3(side * -0.2, 0.96, -0.12).normalized(), Vector3(side * 0.78, 0.22, 0.62)).orthonormalized(), Vector3(side * 0.28, 0.8, 0.22)), 0.045, gold.lightened(0.15), gold, gold_low, 0.02)
	s.ball(Vector3(0, 1.06, 0), Vector3(0.35, 0.29, 0.28), gold.lightened(0.12), gold_low, 18, 10)
	s.ring(Vector3(0, 0.85, 0), UP, 0.29, 0.05, red.lightened(0.1), red_low, 18, 6, 0.88)
	s.plate(T.star(12, 0.18, 0.115), Transform3D(Basis(X, Vector3(0, 0.98, -0.18).normalized(), Vector3(0, 0.18, 0.98).normalized()), Vector3(0, 1.1, 0.27)), 0.035, Color("ffe49a"), gold.lightened(0.2), gold_low, 0.03)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.11, 0.31), Vector3(0.07, 0.07, 0.035), Color("fff0a0"), Color("ff7a28"), 12, 6)
	s.paint(T.LIT, 0.0)
	# The cape.
	s.bone("sway_cape", "chest", Vector3(0, 1.22, -0.24))
	var grid := []
	var tones := []
	var mids := []
	for i in 7:
		var h := float(i) / 6.0
		var row := PackedVector3Array()
		var col := PackedColorArray()
		for j in 13:
			var u := float(j) / 6.0 - 1.0
			var fold := cos(u * 11.0)
			row.append(Vector3(u * lerpf(0.26, 0.52, h), 1.22 - 1.02 * h - (0.05 * (1.0 - absf(u)) if i == 6 else 0.0), -0.24 - 0.26 * sin(h * 1.5) + 0.12 * u * u - 0.03 * h * fold))
			col.append(gold.lightened(0.1) if i == 6 or absf(u) > 0.95 else red.lerp(red_low, h * 0.8).lightened(0.05 * maxf(fold, 0.0)))
		grid.append(row)
		tones.append(col)
		mids.append(Vector3(0, 1.2 - h, 0.6))
	_sheet(s, grid, tones, mids)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.37, 1.2, 0)
		var wrist := sh + Vector3(side * 0.2, -0.36, 0.12)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh.lerp(wrist, 0.5) + Vector3(side * 0.03, 0, 0), wrist], [Vector2(0.11, 0.11), Vector2(0.1, 0.1), Vector2(0.09, 0.09)], [red, red, red_low], 10, FWD)
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.05, 0.06, 0), Vector3(0.21, 0.15, 0.2), gold.lightened(0.15), gold_low, 14, 8)
		for i in 3:
			_lock(s, [sh + Vector3(side * 0.1, 0.1, (i - 1) * 0.09), sh + Vector3(side * 0.2, 0.18, (i - 1) * 0.11), sh + Vector3(side * 0.3, 0.2, (i - 1) * 0.14), sh + Vector3(side * 0.4, 0.34 - 0.05 * absf(i - 1), (i - 1) * 0.2)], Vector3(0, 0.6, 0.8), 0.06, 0.03, gold, gold.lightened(0.3), gold.lightened(0.2), Color("fff0c0"), 4, 0.8)
		s.tube([sh.lerp(wrist, 0.5) + Vector3(side * 0.03, 0, 0), wrist], [Vector2(0.12, 0.12), Vector2(0.125, 0.125)], [gold.lightened(0.1), gold_low], 10, FWD)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.gloss(0.0)
		s.ball(wrist + Vector3(side * 0.01, -0.06, 0.02), Vector3(0.11, 0.105, 0.115), ivory, ivory.darkened(0.3), 10, 7)
		if side < 0.0:
			_sunblade(s, wrist + Vector3(-0.02, -0.07, 0.06), gold, gold_low)
		_plumes(s, side, Vector3(side * 0.16, 1.22, -0.28), 1.32, 1.1, Color("b0503c"), Color("dc9438"), Color("ecc870"), "chest", 7)
	# The head: hair of fire swept back, a sun crown.
	s.bone("head", "chest", Vector3(0, 1.32, 0.02))
	var c := Vector3(0, 1.68, 0.06)
	var a := Vector3(0.39, 0.36, 0.36)
	var skin := _face(s, c, a, Color("e2ae8c"), Color("c88870"))
	s.cling(skin)
	s.eyes("head", c, a, 24, -8, 0.118, Color("b0480c"), Color("ffc83c"))
	s.line_on(c, a, 0, -30, T.arc(0.1, 0.05), 0.012, Color("7c3428"))
	for side: float in [-1.0, 1.0]:
		s.line_on(c, a, side * 25, 12, PackedVector2Array([Vector2(-0.19, side * 0.075 - 0.01), Vector2(0, 0.01), Vector2(0.19, -side * 0.075 - 0.01)]), 0.03, Color("9c3014"))
		s.patch(c, a, side * 46, -22, PackedVector2Array([Vector2(-0.11, 0.03), Vector2(0.1, 0.07), Vector2(0.1, 0.02), Vector2(-0.11, -0.02)]), Color("e8a030"), Color("e8a030"), 0.007, 1)
	s.cling()
	var fire := [Color("b8341c"), Color("e8641c"), Color("f89c2c"), Color("ffd060")]
	s.ball(c + Vector3(0, 0.07, -0.07), Vector3(0.42, 0.37, 0.37), fire[1], fire[0], 16, 9)
	# A fringe under the crown, a lock before each ear, a flame of a forelock over it.
	for k: Array in [[-28.0, 0.2, 0.09], [-9.0, 0.17, 0.08], [10.0, 0.19, 0.08], [28.0, 0.21, 0.09]]:
		var d := _dir(k[0], 34.0)
		s.tuft(c + Vector3(d.x * 0.39, d.y * 0.38, d.z * 0.37), Vector3(d.x * 0.9, -0.75, 0.32).normalized(), Vector3(d.x * 0.2, -0.1, -0.35), k[1], Vector2(k[2], 0.04), fire[1], fire[2], FWD, 4, 6)
	for side: float in [-1.0, 1.0]:
		var root := c + Vector3(side * 0.38, 0.12, 0.08)
		_lock(s, [root, root + Vector3(side * 0.12, -0.08, 0.08), root + Vector3(side * 0.08, -0.3, 0.1), root + Vector3(side * 0.16, -0.5, 0.04)], Vector3(side, 0.1, 0.8), 0.09, 0.05, fire[0], fire[2], fire[1], fire[3], 5, 0.7)
	for k: Array in [[0.0, 0.42, 0.12], [0.5, 0.34, 0.1], [-0.5, 0.34, 0.1]]:
		var x := float(k[0])
		var root := c + Vector3(x * 0.3, 0.34, 0.02)
		_lock(s, [root, root + Vector3(x * 0.3, 0.2, 0.06), root + Vector3(x * 0.6, float(k[1]) * 0.75, -0.12), root + Vector3(x * 0.7, float(k[1]), -0.34)], Vector3(x, 0.6, 0.8), k[2], 0.07, fire[0], fire[2], fire[1], fire[3], 5, 0.8)
	s.bone("sway_hair", "head", c + Vector3(0, 0.1, -0.3))
	for row in 2:
		for n in 6 - row:
			var u := (float(n) + 0.5 * row) / 5.0 * 2.0 - 1.0
			var root := c + Vector3(u * 0.32, 0.2 - 0.12 * row, -0.2 - 0.16 * (1.0 - absf(u)))
			_lock(s, [root, root + Vector3(u * 0.22, 0.04, -0.14), root + Vector3(u * 0.3, -0.34, -0.16), root + Vector3(u * 0.42, -0.62 + 0.14 * absf(u) + 0.12 * row, -0.3)], Vector3(u, 0.2, -0.9), 0.125, 0.06, fire[0], fire[2], fire[1], fire[3], 6, 0.7)
	s.bone("head")
	s.gloss(0.6)
	s.ring(c + Vector3(0, 0.215, -0.02), Vector3(0, 1, 0.12), 0.4, 0.03, gold.lightened(0.2), gold_low, 22, 6, 0.95)
	for k: Array in [[0.0, 0.26, 0.07], [-26.0, 0.17, 0.055], [26.0, 0.17, 0.055], [-52.0, 0.13, 0.045], [52.0, 0.13, 0.045]]:
		var an := deg_to_rad(k[0])
		var out := Vector3(sin(an), 0, cos(an))
		s.spike(c + out * 0.395 + Vector3(0, 0.175 - 0.01 * out.z, -0.02), Vector3(out.x * 0.35, 1, out.z * 0.1), out * 0.1, k[1], k[2], gold.lightened(0.15), Color("fff0b8"), 4, 5)
	s.ball(c + Vector3(0, 0.2, 0.395), Vector3(0.05, 0.065, 0.035), Color("ff9a6a"), Color("d02c30"), 10, 6)
	# The sun disc behind the head.
	_sun(s, c + Vector3(0, 0.16, -0.36), 0.5, 12, 0.24, gold, gold_low)
	s.gloss(0.0)


## A halo like the sun: a gold ring and flames of light round it, facing the front.
func _sun(s: T, at: Vector3, r: float, rays: int, long: float, gold: Color, low: Color) -> void:
	s.ring(at, Vector3(0, 0.1, 1), r, r * 0.055, gold.lightened(0.2), low, 22, 4)
	s.paint(T.GLOW)
	s.ring(at, Vector3(0, 0.1, 1), r * 0.87, r * 0.028, Color("fff2b0"), Color("ffc84a"), 22, 3)
	for i in rays:
		var an := TAU * float(i) / float(rays) + PI * 0.5
		var out := Vector3(cos(an), sin(an), -0.1 * sin(an))
		var l := long * (1.0 if i % 2 == 0 else 0.62)
		s.tuft(at + out * r * 1.04, out, Vector3(-out.y, out.x, 0) * (0.0 if i % 2 == 0 else 0.25), l, Vector2(r * 0.11, r * 0.04), Color("ffb42e"), Color("fff0a0"), FWD, 3, 5)
	s.paint(T.LIT)


func _sunblade(s: T, at: Vector3, gold: Color, low: Color) -> void:
	var up := Vector3(-0.5, 0.72, 0.5).normalized()
	var out := (Vector3(1, 0, 0.35) - up * up.dot(Vector3(1, 0, 0.35))).normalized()
	var frame := Transform3D(Basis(out, up, out.cross(up)), at + up * 0.16)
	s.tube([at - up * 0.2, at + up * 0.16], [Vector2(0.035, 0.035)], [Color("7c1c3c")], 8)
	s.gloss(0.6)
	s.ball(at - up * 0.24, Vector3.ONE * 0.06, gold.lightened(0.2), low, 9, 6)
	s.plate(PackedVector2Array([Vector2(-0.11, 0.0), Vector2(-0.14, 0.4), Vector2(-0.13, 0.78), Vector2(0.0, 1.1), Vector2(0.13, 0.78), Vector2(0.14, 0.4), Vector2(0.11, 0.0)]), frame, 0.035, Color("f0dcb0"), Color("d8b888"), gold.lightened(0.1), 0.03)
	s.plate(T.star(8, 0.19, 0.11), frame, 0.09, gold.lightened(0.2), gold, low, 0.02)
	s.paint(T.GLOW)
	s.plate(PackedVector2Array([Vector2(-0.035, 0.14), Vector2(-0.04, 0.5), Vector2(0.0, 0.86), Vector2(0.04, 0.5), Vector2(0.035, 0.14)]), frame, 0.12, Color("fff2a8"), Color("ff8a28"), Color("ffb43c"))
	s.ball(frame.origin, Vector3.ONE * 0.075, Color("fff0a0"), Color("ff7a28"), 10, 6)
	s.paint(T.LIT, 0.0)


## The king of the sky: six wings, a sun behind his crown, a robe of day and night, a sceptre
## of light; small suns circle him.
func sky_celestial_king(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff0c0")
	s.rim_amount = 0.5
	var ivory := Color("d2cede")
	var ivory_low := Color("9c98cc")
	var royal := Color("2c52a8")
	var royal_low := Color("1e2c74")
	var gold := Color("dca03a")
	var gold_low := Color("94581e")
	s.bone("chest", "body", Vector3(0, 1.0, 0))
	# The robe: ivory under royal blue, gold hems.
	_skirt(s, [[1.5, 0.26, 0.23, 0, ivory], [1.2, 0.33, 0.3, 0, ivory], [0.85, 0.44, 0.41, 0, ivory], [0.5, 0.56, 0.52, -0.02, ivory], [0.2, 0.68, 0.64, -0.05, ivory_low], [0.06, 0.74, 0.7, -0.07, ivory_low], [0.03, 0.745, 0.705, -0.07, gold.lightened(0.15)], [0.0, 0.72, 0.68, -0.07, gold_low]], 10, 0.07, 30)
	# The open royal coat.
	var grid := []
	var tones := []
	var mids := []
	for i in 9:
		var h := float(i) / 8.0
		var y := lerpf(1.56, 0.14, h)
		var wide := lerpf(0.29, 0.8, pow(h, 1.15))
		var row := PackedVector3Array()
		var col := PackedColorArray()
		var open := lerpf(14.0, 40.0, h)
		for j in 23:
			var u := float(j) / 22.0
			var an := deg_to_rad(lerpf(90.0 + open, 450.0 - open, u))
			var fold := cos(an * 9.0)
			var r := 1.0 + 0.045 * h * fold
			row.append(Vector3(cos(an) * wide * r, y, sin(an) * wide * 0.93 * r - 0.08 * h))
			col.append(gold.lightened(0.15) if j == 0 or j == 22 or i == 8 else royal.lerp(royal_low, h * 0.6 + 0.14 * (1.0 - fold)))
		grid.append(row)
		tones.append(col)
		mids.append(Vector3(0, y, -0.08 * h))
	_sheet(s, grid, tones, mids)
	s.gloss(0.5)
	# The breast: gold plate, a sun jewel, a sash with stars.
	s.ball(Vector3(0, 1.52, 0.01), Vector3(0.35, 0.27, 0.28), gold.lightened(0.1), gold_low, 14, 9)
	s.ring(Vector3(0, 1.28, 0), UP, 0.33, 0.045, gold.lightened(0.2), gold_low, 16, 5, 0.9)
	s.plate(T.star(12, 0.17, 0.1), Transform3D(Basis(X, Vector3(0, 0.98, -0.18).normalized(), Vector3(0, 0.18, 0.98).normalized()), Vector3(0, 1.55, 0.27)), 0.035, Color("ffe8a8"), gold.lightened(0.2), gold_low, 0.03)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.56, 0.31), Vector3(0.065, 0.065, 0.035), Color("ffffff"), Color("6cd8ff"), 12, 6)
	s.paint(T.LIT, 0.5)
	s.plate(PackedVector2Array([Vector2(-0.1, 0.0), Vector2(0.1, 0.0), Vector2(0.15, -0.72), Vector2(0.0, -0.86), Vector2(-0.15, -0.72)]), Transform3D(Basis(X, Vector3(0, 0.955, -0.295).normalized(), Vector3(0, 0.295, 0.955).normalized()), Vector3(0, 1.24, 0.31)), 0.03, royal.lightened(0.08), royal_low, gold.lightened(0.15))
	for i in 3:
		var y := 1.06 - 0.2 * i
		s.plate(T.star(4 if i != 1 else 8, 0.07, 0.03), Transform3D(Basis(X, Vector3(0, 0.955, -0.295).normalized(), Vector3(0, 0.295, 0.955).normalized()), Vector3(0, y, 0.335 + (1.24 - y) * 0.309)), 0.02, gold.lightened(0.2), gold, gold_low, 0.012)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.4, 1.62, 0)
		var wrist := sh + Vector3(side * 0.28, -0.4, 0.2)
		s.bone("arm_" + tag, "chest", sh)
		s.tube([sh, sh.lerp(wrist, 0.5) + Vector3(side * 0.04, 0, 0), wrist + Vector3(0, -0.02, 0), wrist + Vector3(side * 0.012, -0.04, 0.012)], [Vector2(0.13, 0.13), Vector2(0.15, 0.16), Vector2(0.2, 0.24), Vector2(0.2, 0.24)], [royal, royal, royal_low, gold.lightened(0.15)], 12, FWD)
		s.ball(wrist + Vector3(0, -0.02, 0), Vector3(0.18, 0.03, 0.18), ivory, ivory_low, 10, 5, Basis(FWD, side * 0.5))
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.05, 0.05, 0), Vector3(0.23, 0.15, 0.21), gold.lightened(0.15), gold_low, 11, 7)
		for i in 3:
			s.tuft(sh + Vector3(side * 0.08, 0.1, (i - 1) * 0.1), Vector3(side * 0.9, 0.55, (i - 1) * 0.4).normalized(), Vector3(side * 0.0, 0.25, 0), 0.4 - 0.06 * absf(i - 1), Vector2(0.06, 0.03), gold, Color("fff0b8"), Vector3(0, 0.6, 0.8), 4, 6)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.limb([wrist + Vector3(-side * 0.01, 0.02, -0.01), wrist + Vector3(side * 0.03, -0.1, 0.05)], [Vector2(0.085, 0.085), Vector2(0.095, 0.095)], [Color("dcb09c")], 9, FWD)
		if side < 0.0:
			_sceptre(s, wrist + Vector3(-0.03, -0.1, 0.09), gold, gold_low)
		else:
			# A small sun held in the open hand.
			s.paint(T.GLOW)
			s.ball(wrist + Vector3(0.05, 0.1, 0.2), Vector3.ONE * 0.12, Color("fff6c0"), Color("ffb83c"), 12, 8)
			for i in 8:
				var an := TAU * float(i) / 8.0
				s.tuft(wrist + Vector3(0.05, 0.1, 0.2) + Vector3(cos(an), sin(an), 0) * 0.12, Vector3(cos(an), sin(an), 0), Vector3.ZERO, 0.12, Vector2(0.03, 0.02), Color("ffc84a"), Color("fff0a0"), FWD, 2, 5)
			s.paint(T.LIT)
	# Six wings: a great pair up and out, two pairs beneath following them.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := Vector3(side * 0.16, 1.66, -0.3)
		_wing(s, side, "wing_" + tag, "wing2_" + tag, "chest", root, root + Vector3(side * 0.62, 0.52, -0.1), root + Vector3(side * 1.12, 0.86, -0.2), -60.0, 62.0, 0.5, 1.02, [Color("e4b65c"), Color("d8d0dc"), Color("7c9ee0")], 7, 0.13, 3, 5)
		_wing(s, side, "sway_mid_" + tag, "sway_mid2_" + tag, "wing_" + tag, root + Vector3(0, -0.12, 0.02), root + Vector3(side * 0.6, -0.1, -0.04), root + Vector3(side * 1.05, -0.02, -0.1), -86.0, -4.0, 0.42, 0.8, [Color("8cb0ec"), Color("d8d0dc")], 6, 0.125, 3, 5)
		_wing(s, side, "sway_low_" + tag, "sway_low2_" + tag, "wing_" + tag, root + Vector3(0, -0.26, 0.04), root + Vector3(side * 0.42, -0.5, 0.0), root + Vector3(side * 0.7, -0.78, -0.04), -98.0, -48.0, 0.4, 0.72, [Color("5078cc"), Color("a8bce8")], 5, 0.12, 3, 5)
	# The head: young and calm, long pale hair, a gold crown.
	s.bone("head", "chest", Vector3(0, 1.76, 0.02))
	var c := Vector3(0, 2.2, 0.09)
	var a := Vector3(0.49, 0.45, 0.44)
	var skin := _face(s, c, a, Color("e6c0ac"), Color("cc9c9c"))
	s.cling(skin)
	s.eyes("head", c, a, 24, -9, 0.148, Color("b8700c"), Color("ffe880"))
	s.line_on(c, a, 0, -31, T.arc(0.1, 0.07), 0.014, Color("8c4448"))
	for side: float in [-1.0, 1.0]:
		s.line_on(c, a, side * 25, 13, PackedVector2Array([Vector2(-0.19, side * 0.06 - 0.01), Vector2(0, 0.015), Vector2(0.19, -side * 0.06 - 0.01)]), 0.026, Color("a898cc"))
	s.paint(T.GLOW)
	s.patch(c, a, 0, 15, PackedVector2Array([Vector2(0, 0.15), Vector2(0.05, 0.0), Vector2(0, -0.11), Vector2(-0.05, 0.0)]), Color("fff4b8"), Color("ffc030"), 0.012, 1)
	s.paint(T.LIT)
	s.cling()
	var hair := [Color("9c90cc"), Color("bcb4dc"), Color("d0cce4"), Color("e4e0ea")]
	s.ball(c + Vector3(0, 0.08, -0.08), Vector3(0.52, 0.47, 0.46), hair[1], hair[0], 14, 8)
	for side: float in [-1.0, 1.0]:
		# The fringe, parted clear of the eyes; long locks behind the cheeks.
		var root := c + Vector3(side * 0.03, 0.4, 0.26)
		_lock(s, [root, root + Vector3(side * 0.14, 0.02, 0.14), root + Vector3(side * 0.32, -0.08, 0.16), root + Vector3(side * 0.45, -0.3, -0.02)], Vector3(side * 0.5, 0.5, 0.9), 0.115, 0.05, hair[0], hair[2], hair[1], hair[3], 6, 0.7)
		var root2 := c + Vector3(side * 0.47, 0.1, 0.02)
		_lock(s, [root2, root2 + Vector3(side * 0.16, -0.2, 0.08), root2 + Vector3(side * 0.04, -0.5, 0.2), root2 + Vector3(side * 0.02, -0.92, 0.2)], Vector3(side, 0.1, 0.8), 0.13, 0.06, hair[0], hair[2], hair[1], hair[3], 6, 0.7)
	s.bone("sway_hair", "head", c + Vector3(0, 0.0, -0.38))
	for n in 5:
		var u := float(n) / 2.0 - 1.0
		var root := c + Vector3(u * 0.34, 0.12, -0.26 - 0.16 * (1.0 - absf(u)))
		_lock(s, [root, root + Vector3(u * 0.18, -0.1, -0.16), root + Vector3(u * 0.12, -0.6, -0.16), root + Vector3(u * 0.24, -1.15 + 0.2 * absf(u), -0.3)], Vector3(u, 0.1, -0.9), 0.18, 0.07, hair[0], hair[2], hair[1], hair[3], 6, 0.7)
	s.bone("head")
	s.crown(c + Vector3(0, 0.33, -0.03), 0.36, 0.42, Color("ecb44a"), gold_low, Color("3a9cf0"), 5)
	s.gloss(0.6)
	_sun(s, c + Vector3(0, 0.2, -0.46), 0.84, 14, 0.38, gold, gold_low)
	s.gloss(0.0)
	# Small suns on their orbit.
	s.bone("spin_suns", "body", Vector3(0, 0.6, 0))
	s.gloss(0.6)
	for i in 4:
		var an := TAU * float(i) / 4.0 + 0.4
		var at := Vector3(cos(an) * 1.12, 0.55 + 0.12 * sin(float(i) * 2.0), sin(an) * 1.12)
		_shard(s, at, UP, 0.2, 0.07, [gold, Color("ffe08a"), Color("fff8dc")], 4, an, 0.35)
		_shard(s, at, -UP, 0.14, 0.07, [gold, Color("ffe08a"), Color("fff8dc")], 4, -an, 0.1)
	s.gloss(0.0)


func _sceptre(s: T, at: Vector3, gold: Color, low: Color) -> void:
	var up := Vector3(-0.26, 0.93, 0.26).normalized()
	s.gloss(0.6)
	s.tube([at - up * 0.86, at + up * 0.86], [Vector2(0.034, 0.034)], [low, gold, gold.lightened(0.2)], 8)
	s.ball(at - up * 0.88, Vector3.ONE * 0.06, gold.lightened(0.2), low, 9, 6)
	for h: float in [0.2, 0.72]:
		s.ring(at + up * h, up, 0.045, 0.022, gold.lightened(0.25), low, 12, 6)
	var hub := at + up * 1.1
	s.ring(hub, Vector3(0, -0.32, 0.93), 0.2, 0.03, gold.lightened(0.25), low, 18, 5)
	for i in 8:
		var an := TAU * float(i) / 8.0 + PI * 0.5
		var out := X * cos(an) + up * sin(an)
		s.spike(hub + out * 0.2, out, Vector3.ZERO, 0.15 if i % 2 == 0 else 0.09, 0.034, gold.lightened(0.15), Color("fff4c8"), 3, 5)
	s.paint(T.GLOW)
	s.ball(hub, Vector3.ONE * 0.115, Color("ffffff"), Color("6cd8ff"), 12, 8)
	s.paint(T.LIT, 0.0)
