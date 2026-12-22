extends RefCounted
## ห้วงสมุทรอสูร (the drowned abyss) and ยมโลก (the Thai hell): fifteen bodies, two bosses.
## Down in the dark, so bright paint, glowing cores, and one plain story to each.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["abyss_angler", "reef_crab", "tide_squid", "drown_jelly", "abyss_merman", "trench_horror", "leviathan_whelp", "tidal_tyrant",
	"hell_reaper", "hungry_preta", "hell_hound", "bone_warden", "lava_spirit", "soul_wisp", "ox_guard", "horse_guard", "judge_king"]

const FIRE := [Color("ff5a1c"), Color("ffc23c"), Color("ffb02e"), Color("fff0a0")]
const SOUL := [Color("1fa8b4"), Color("7ff0e0"), Color("58dcd4"), Color("e6fff6")]
const GOLD := Color("e0a63a")
const GOLD_LOW := Color("96601e")
const GOLD_HI := Color("f6d684")


# --- helpers -----------------------------------------------------------------------------

## A smooth path through `keys`, `n` steps long.
static func _path(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var t := float(i) / float(n) * float(last)
		var k := mini(int(t), last - 1)
		out.append((keys[k] as Vector3).cubic_interpolate(keys[k + 1], keys[maxi(k - 1, 0)], keys[mini(k + 2, last)], t - float(k)))
	return out


static func _widths(keys: Array, n: int, flat := 1.0) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var t := float(i) / float(n) * float(last)
		var k := mini(int(t), last - 1)
		var w := lerpf(keys[k], keys[k + 1], t - float(k))
		out.append(Vector2(w, w * flat))
	return out


static func _tones(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		if last == 0:
			out.append(keys[0])
			continue
		var t := float(i) / float(n) * float(last)
		var k := mini(int(t), last - 1)
		out.append((keys[k] as Color).lerp(keys[k + 1], t - float(k)))
	return out


## A smooth tube through a few keys: radii and tones are keys of their own.
func _vine(s: T, keys: Array, radii: Array, tones: Array, n := 8, sides := 8, flat := 1.0, ref := Vector3.RIGHT) -> void:
	s.tube(_path(keys, n), _widths(radii, n, flat), _tones(tones, n), sides, ref)


## The same on a chain of bones.
func _bend(s: T, names: Array, parent: String, keys: Array, radii: Array, tones: Array, n := 9, sides := 8, ref := Vector3.RIGHT) -> void:
	s.flex(names, parent, _path(keys, n), _widths(radii, n), _tones(tones, n), sides, ref)


## A lock of hair, beard or cloth ribbon along keys: `wide` along `ref`, `thick` across.
func _lock(s: T, keys: Array, wide: float, thick: float, from: Color, to: Color, ref := Vector3.RIGHT, n := 7, sides := 6) -> void:
	var radii := []
	for i in n + 1:
		var h := float(i) / float(n)
		var w := sin(PI * (0.25 + 0.75 * h)) + 0.02
		radii.append(Vector2(thick, wide) * w)
	s.tube(_path(keys, n), radii, _tones([from, to], n), sides, ref)


## A twig with a round tip.
func _twig(s: T, keys: Array, r0: float, r1: float, from: Color, to: Color, sides := 6, n := 3) -> void:
	var p := _path(keys, n)
	var w := _widths([r0, r1], n)
	var c := _tones([from, to], n)
	var d: Vector3 = ((p[n] as Vector3) - (p[n - 1] as Vector3)).normalized()
	p.append((p[n] as Vector3) + d * r1 * 0.7); w.append(Vector2.ONE * r1 * 0.72); c.append(to)
	p.append((p[n] as Vector3) + d * r1); w.append(Vector2.ONE * 0.001); c.append(to)
	s.tube(p, w, c, sides, Vector3.RIGHT if absf(d.x) < 0.7 else Vector3.BACK)


## A branching coral growing from `root` along `dir`, its branches spread along `side`.
func _coral(s: T, root: Vector3, dir: Vector3, side: Vector3, size: float, from: Color, to: Color, sides := 6, n := 3) -> void:
	dir = dir.normalized()
	side = (side - dir * side.dot(dir)).normalized()
	var r := size * 0.105
	var top := root + dir * size + side * size * 0.08
	_twig(s, [root - dir * size * 0.1, root + dir * size * 0.5 - side * size * 0.05, top], r * 1.25, r * 0.72, from, to, sides, n)
	for b: Array in [[0.36, 1.0, 0.5], [0.56, -1.0, 0.44], [0.7, 0.75, 0.26]]:
		var at := root + dir * size * float(b[0])
		var out := side * float(b[1])
		_twig(s, [at, at + (out * 0.62 + dir * 0.22) * size * float(b[2]), at + (out * 0.75 + dir * 0.95) * size * float(b[2])], r * 0.9, r * 0.62, from.lerp(to, float(b[0]) * 0.6), to, sides, n)


static func _frame(at: Vector3, up: Vector3, front: Vector3) -> Transform3D:
	var y := up.normalized()
	var x := y.cross(front).normalized()
	return Transform3D(Basis(x, y, x.cross(y).normalized()), at)


## A fin: a scalloped fan spread about `at`'s y, with its rays.
func _fan(s: T, at: Transform3D, length: float, spread: float, rays: int, root: Color, tip: Color, ray: Color, thick := 0.03, dip := 0.17, taper := 0.3) -> void:
	var out := PackedVector2Array([Vector2(-length * 0.07, 0)])
	var half := deg_to_rad(spread * 0.5)
	var lines := []
	for i in rays:
		var t := float(i) / float(rays - 1) * 2.0 - 1.0
		var a := t * half
		var l := length * (1.0 - taper * t * t)
		if i > 0:
			var tm := t - 1.0 / float(rays - 1)
			var am := tm * half
			var lm := length * (1.0 - taper * tm * tm) * (1.0 - dip)
			out.append(Vector2(sin(am), cos(am)) * lm)
		var w := half / float(rays - 1) * 0.42
		if i > 0:
			out.append(Vector2(sin(a - w), cos(a - w)) * l * 0.965)
		out.append(Vector2(sin(a), cos(a)) * l)
		if i < rays - 1:
			out.append(Vector2(sin(a + w), cos(a + w)) * l * 0.965)
		lines.append(Vector2(sin(a), cos(a)) * l * 0.95)
	out.append(Vector2(length * 0.07, 0))
	s.plate(out, at, thick, tip, root, tip.lightened(0.15))
	for p: Vector2 in lines:
		s.tube([at.origin, at * Vector3(p.x * 0.6, p.y * 0.6, 0), at * Vector3(p.x, p.y, 0)], [Vector2.ONE * thick * 1.25, Vector2.ONE * thick * 0.95, Vector2.ONE * thick * 0.3], [ray, ray, ray.lerp(tip, 0.5)], 5, at.basis.z)


## Flame: `n` tongues round a hot core.
func _flame(s: T, at: Vector3, size: float, tone: Array, n := 6, lean := Vector3(0, 0, -0.2), sides := 6) -> void:
	s.paint(T.GLOW)
	for i in n + 1:
		var core := i == n
		var a := TAU * float(i) / float(n) + 0.4
		var out := Vector3.ZERO if core else Vector3(cos(a), 0, sin(a))
		s.tuft(at + out * size * 0.16, Vector3(0, 1, 0) + lean + out * 0.42, Vector3(0, 0.25, 0) + lean * 0.5 - out * 0.3, size * (1.25 if core else 0.72 + 0.12 * float(i % 2)), Vector2.ONE * size * (0.24 if core else 0.17), tone[2] if core else tone[0], tone[3] if core else tone[1], Vector3.RIGHT, 5, sides)
	s.paint(T.LIT)


## Links of chain along keys.
func _chain(s: T, keys: Array, links: int, R: float, col: Color, low: Color) -> void:
	var p := _path(keys, links)
	for i in links:
		var a: Vector3 = p[i]
		var b: Vector3 = p[i + 1]
		var t := (b - a).normalized()
		var side := t.cross(Vector3.BACK)
		side = Vector3.RIGHT if side.length_squared() < 0.01 else side.normalized()
		var axis := side if i % 2 == 0 else t.cross(side).normalized()
		s.ring((a + b) * 0.5, axis, maxf(R, (b - a).length() * 0.55), R * 0.38, col, low, 8, 3)


## A turned shape: rows of [height, radius, colour] about the upright axis through c.
func _lathe(s: T, c: Vector3, rows: Array, sides := 20, flat := 1.0) -> void:
	var rings := []
	for k: Array in rows:
		rings.append({"c": c + Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * flat), "col": k[2]})
	s.loft(rings, sides)


## The same about any axis.
func _lathe_on(s: T, c: Vector3, axis: Vector3, x: Vector3, rows: Array, sides: int) -> void:
	var rings := []
	for k: Array in rows:
		rings.append({"c": c + axis * float(k[0]), "u": x * float(k[1]), "w": x.cross(axis) * float(k[1]), "col": k[2]})
	s.loft(rings, sides)


## A cloth: a grid of points, `tone.call(row 0..1, column 0..1)`, its face away from `aim.call(p)`.
func _sheet(s: T, rows: Array, tone: Callable, aim: Callable, closed := false) -> void:
	var base := s.verts.size()
	var h := rows.size()
	var w := (rows[0] as Array).size()
	for i in h:
		for j in w:
			var p: Vector3 = rows[i][j]
			var jn := j + 1 if j < w - 1 else (1 if closed else j)
			var jp := j - 1 if j > 0 else (w - 2 if closed else j)
			var a: Vector3 = (rows[i][jn] as Vector3) - (rows[i][jp] as Vector3)
			var b: Vector3 = (rows[mini(i + 1, h - 1)][j] as Vector3) - (rows[maxi(i - 1, 0)][j] as Vector3)
			var n := a.cross(b).normalized()
			if n.dot(p - (aim.call(p) as Vector3)) < 0.0:
				n = -n
			s.verts.append(p)
			s.norms.append(n)
			s.cols.append(tone.call(float(i) / float(h - 1), float(j) / float(w - 1)))
	for i in h - 1:
		for j in w - 1:
			var q := base + i * w + j
			s.idx.append_array([q, q + w, q + 1, q + 1, q + w, q + w + 1])


## A robe or skirt round the upright axis: rows of [height, half width, half depth, colour,
## depth of the folds]; the last row's hem dips with the folds by `hem`.
func _robe(s: T, c: Vector3, prof: Array, sides: int, folds: int, hem := 0.0) -> void:
	var rows := []
	for i in prof.size():
		var k: Array = prof[i]
		var row := []
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var f := cos(a * float(folds) - PI * 0.5 * float(folds))
			var m := 1.0 + float(k[4]) * f
			row.append(c + Vector3(cos(a) * float(k[1]) * m, float(k[0]) - (hem * f if i == prof.size() - 1 else 0.0), sin(a) * float(k[2]) * m))
		rows.append(row)
	var last := float(prof.size() - 1)
	_sheet(s, rows, func(v: float, _u: float) -> Color: return prof[int(round(v * last))][3], func(p: Vector3) -> Vector3: return Vector3(c.x, p.y, c.z), true)


## A Thai flame leaf (กนก): a plump leaf whose tip curls to +x of its plane.
static func _kanok(length: float, width: float, curl: float, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var t := float(i) / float(n)
		out.append(Vector2(curl * t * t * length + sin(PI * pow(t, 0.62)) * width, t * length))
	for i in range(n - 1, 0, -1):
		var t := float(i) / float(n)
		out.append(Vector2(curl * t * t * length - sin(PI * pow(t, 0.62)) * width, t * length))
	return out


## Moves all sculpted since vertex `first`.
func _move(s: T, first: int, xf: Transform3D) -> void:
	var nb := xf.basis.inverse().transposed()
	for i in range(first, s.verts.size()):
		s.verts[i] = xf * s.verts[i]
		s.norms[i] = (nb * s.norms[i]).normalized()


## Eyes of light in a dark face, on the blink bone; `slant` tips them into a frown.
func _lamps(s: T, parent: String, c: Vector3, r: Vector3, yaw: float, pitch: float, size: float, col: Color, hot: Color, slant := 0.3, wide := 0.8, bone := "eyes") -> void:
	var mid: Vector3 = T.on_ball(c, r, 0.0, pitch)[0]
	s.bone(bone, parent, mid)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, r, yaw * side, pitch)
		var n: Vector3 = at[1]
		var up := Vector3.UP.rotated(n, slant * side)
		s.dome(at[0], n, up, size * wide, size, size * 0.24, col.lightened(0.1), col, 16, 3)
		s.dome((at[0] as Vector3) + n * size * 0.1 - up * size * 0.12, n, up, size * wide * 0.5, size * 0.5, size * 0.22, hot, hot, 12, 2)
	s.paint(T.LIT)


## A Thai crown (ชฎา): the band, stepped tiers and a tall spire, a jewel before it.
func _chada(s: T, c: Vector3, R: float, tall: float, gem: Color, sides := 18) -> void:
	s.gloss(0.55)
	var h := tall
	var deep := GOLD_LOW.darkened(0.25)
	_lathe(s, c, [[0.0, R * 0.98, deep], [h * 0.02, R * 1.1, GOLD_LOW], [h * 0.1, R * 1.1, GOLD_HI], [h * 0.11, R * 0.95, deep], [h * 0.19, R * 0.82, GOLD_LOW],
		[h * 0.2, R * 0.92, GOLD], [h * 0.245, R * 0.9, GOLD_HI], [h * 0.25, R * 0.72, deep], [h * 0.33, R * 0.56, GOLD_LOW], [h * 0.34, R * 0.66, GOLD], [h * 0.38, R * 0.63, GOLD_HI], [h * 0.385, R * 0.44, deep],
		[h * 0.47, R * 0.31, GOLD_LOW], [h * 0.48, R * 0.38, GOLD], [h * 0.51, R * 0.36, GOLD_HI], [h * 0.52, R * 0.2, deep], [h * 0.62, R * 0.19, GOLD], [h, R * 0.012, GOLD_HI]], sides)
	s.ball(c + Vector3(0, h * 0.13, R * 1.02), Vector3(R * 0.17, h * 0.08, R * 0.1), gem.lightened(0.4), gem, 10, 6)
	s.gloss(0.0)


# --- ห้วงสมุทรอสูร --------------------------------------------------------------------------

func abyss_angler(s: T) -> void:
	s.rig = "float"
	s.rim = Color("c0c8ff")
	s.rim_amount = 0.45
	var top := Color("6660d8")
	var low := Color("40309c")
	var fin := Color("e85c40")
	var fin_tip := Color("ffa850")
	var c := Vector3(0, 0.88, 0)
	var r := Vector3(0.62, 0.55, 0.6)
	s.gloss(0.35)
	_bend(s, ["tail", "tail2"], "body", [Vector3(0, 0.84, -0.3), Vector3(0, 0.82, -0.62), Vector3(0.04, 0.86, -0.86), Vector3(0.08, 0.95, -1.02)], [0.42, 0.25, 0.14, 0.09], [top, low], 7, 14)
	s.bone("tail2")
	s.gloss(0.0)
	_fan(s, _frame(Vector3(0.07, 0.92, -0.96), Vector3(0.05, 0.4, -1), Vector3.RIGHT), 0.5, 150, 6, fin, fin_tip, fin.darkened(0.2))
	s.bone("body")
	s.gloss(0.35)
	s.ball(c, r, top, low, 26, 14)
	s.gloss(0.0)
	_fan(s, _frame(Vector3(0, 1.26, -0.24), Vector3(0, 1, -0.75), Vector3.RIGHT), 0.42, 120, 6, fin, fin_tip, fin.darkened(0.2))
	# Lights along its flanks.
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[72, 24, 0.07], [84, 6, 0.055], [98, 26, 0.06], [112, 8, 0.05], [128, 24, 0.045]]:
			s.patch(c, r, side * float(k[0]), k[1], T.circle(k[2], -1.0, 10), Color("8ff4ff"), Color("48c8f0"), 0.008, 1)
	s.paint(T.LIT)
	s.eyes("body", c, r, 31, 15, 0.175, Color("a83a14"), Color("ffc838"), "angry", low.darkened(0.1))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("arm_" + tag, "body", Vector3(side * 0.52, 0.74, -0.12))
		_fan(s, _frame(Vector3(side * 0.5, 0.74, -0.12), Vector3(side, -0.12, -0.35), Vector3(-side * 0.3, 0.3, 1)), 0.52, 110, 5, fin, fin_tip, fin.darkened(0.2))
	# The great underbite.
	s.bone("jaw", "body", Vector3(0, 0.62, -0.06))
	s.ball(Vector3(0, 0.5, 0.1), Vector3(0.58, 0.32, 0.63), Color("aaa6e4"), Color("7a70c4"), 24, 10)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.63, 0.13), Vector3(0.52, 0.15, 0.55), Color("6a1c4a"), Color("3a0f30"), 20, 6)
	s.ball(Vector3(0, 0.69, 0.32), Vector3(0.2, 0.09, 0.26), Color("f07a94"), Color("d05074"), 12, 6)
	s.paint(T.LIT, 0.2)
	for i in 7:
		var a := deg_to_rad(-69.0 + 23.0 * float(i))
		var big := i == 1 or i == 5
		s.spike(Vector3(sin(a) * 0.52, 0.64, 0.12 + cos(a) * 0.555), Vector3(sin(a) * 0.1, 1, cos(a) * 0.14), Vector3.ZERO, 0.23 if big else 0.16, 0.066 if big else 0.052, Color("e6dcc0"), Color("fffaf0"), 3, 7)
	s.gloss(0.0)
	# The lantern that gives it its name.
	s.bone("sway_lure", "body", Vector3(0, 1.36, 0.0))
	_vine(s, [Vector3(0, 1.34, -0.04), Vector3(0, 1.78, -0.02), Vector3(0, 2.1, 0.28), Vector3(0, 2.06, 0.64), Vector3(0, 1.93, 0.74)], [0.075, 0.05, 0.036, 0.03, 0.026], [top, top, Color("8a84e8")], 10, 7)
	var l := Vector3(0, 1.75, 0.74)
	s.gloss(0.5)
	_lathe(s, l, [[0.21, 0.02, GOLD], [0.17, 0.06, GOLD_HI], [0.12, 0.15, GOLD], [0.1, 0.15, GOLD_LOW]], 12)
	_lathe(s, l, [[-0.1, 0.13, GOLD_LOW], [-0.13, 0.12, GOLD], [-0.17, 0.05, GOLD_LOW]], 12)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(l, Vector3(0.155, 0.125, 0.155), Color("fff6b0"), Color("ffc22e"), 14, 8)
	s.paint(T.LIT)
	for i in 3:
		_lock(s, [l + Vector3((float(i) - 1.0) * 0.04, -0.16, 0), l + Vector3((float(i) - 1.0) * 0.06, -0.24, 0.0), l + Vector3((float(i) - 1.0) * 0.08, -0.31, 0.0)], 0.035, 0.02, fin, fin_tip, Vector3.RIGHT, 3, 5)


func reef_crab(s: T) -> void:
	s.rig = "quad"
	s.strike = "slam"
	s.rim = Color("ffd0c0")
	var red := Color("d43c44")
	var deep := Color("861c3a")
	var cream := Color("e8c0a4")
	var c := Vector3(0, 0.6, 0)
	var r := Vector3(0.72, 0.44, 0.58)
	s.gloss(0.35)
	s.ball(c, r, red, deep, 24, 12)
	s.gloss(0.0)
	s.patch(c, r, 0, -40, T.circle(0.62, 0.34, 20), cream, cream.darkened(0.18), 0.008)
	s.eyes("body", c, r, 21, 14, 0.165, Color("8a2a10"), Color("ffb42e"), "angry", deep)
	s.mouth(c, r, 0, -8, 0.15, 0.16, 2)
	s.cheeks(c, r, 44, -4, 0.1, Color("ff8a80"))
	# The armour of living coral.
	var shell := Color("e0606c")
	var sc := Vector3(0, 0.82, -0.17)
	var sr := Vector3(0.75, 0.38, 0.57)
	var first := s.tris()
	s.ball(sc, sr, shell, Color("a02c58"), 24, 11)
	s.cling(first)
	for i in 9:
		var a := deg_to_rad(-88.0 + 22.0 * float(i))
		s.ball(sc + Vector3(sin(a) * 0.73, 0.02 + cos(a) * 0.1, cos(a) * 0.545), Vector3(0.105, 0.085, 0.09), Color("ffb088"), Color("d8505c"), 8, 5)
	for k: Array in [[40, 44, 0.1], [-46, 40, 0.12], [140, 42, 0.12], [-150, 48, 0.1], [100, 30, 0.1], [-104, 26, 0.09]]:
		s.patch(sc, sr, k[0], k[1], T.circle(k[2], -1.0, 12), Color("ffb48c"), Color("f08a70"), 0.012, 2)
	s.cling()
	var pink := Color("b8164a")
	var amber := Color("f09a3a")
	_coral(s, Vector3(-0.06, 1.12, -0.26), Vector3(-0.1, 1, -0.1), Vector3.RIGHT, 0.78, pink, Color("ff6a7c"), 7)
	_coral(s, Vector3(0.36, 1.06, -0.2), Vector3(0.55, 1, 0.0), Vector3(1, 0, 0.5), 0.52, amber, Color("ffd060"))
	_coral(s, Vector3(-0.44, 1.02, -0.16), Vector3(-0.75, 1, 0.05), Vector3(1, 0, -0.6), 0.5, amber, Color("ffd060"))
	_coral(s, Vector3(0.12, 1.02, -0.52), Vector3(0.25, 1, -0.7), Vector3(1, 0, 0.3), 0.5, Color("9a3ab8"), Color("e08cf0"))
	for k: Array in [[Vector3(0.24, 1.2, 0.0), 0.085], [Vector3(-0.26, 1.18, 0.04), 0.065], [Vector3(0.6, 0.98, -0.3), 0.07]]:
		s.gloss(0.9)
		s.ball(k[0], Vector3.ONE * float(k[1]), Color("dce4f0"), Color("a8b4d4"), 10, 7)
		s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_f" + tag, "body", Vector3(side * 0.5, 0.44, 0.14))
		_leg_crab(s, side, 0.16, 0.26, red, deep)
		s.bone("leg_b" + tag, "body", Vector3(side * 0.5, 0.44, -0.2))
		_leg_crab(s, side, -0.08, -0.1, red, deep)
		_leg_crab(s, side, -0.32, -0.5, red, deep)
		# The pincers, the right one a hammer.
		var k := 1.28 if side < 0.0 else 0.98
		var sh := Vector3(side * 0.6, 0.56, 0.24)
		s.bone("arm_" + tag, "body", sh)
		var wrist := Vector3(side * 0.96, 0.5, 0.52)
		s.limb([sh, Vector3(side * 0.86, 0.42, 0.4), wrist], [Vector2.ONE * 0.12, Vector2.ONE * 0.1, Vector2.ONE * 0.11], [deep, red, red], 9, Vector3.UP)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var h := wrist + Vector3(side * 0.03, 0.17 * k, 0.07)
		var v0 := s.verts.size()
		s.gloss(0.35)
		s.ball(h, Vector3(0.21, 0.23, 0.17) * k, red.lightened(0.08), deep, 14, 9)
		_vine(s, [h + Vector3(side * 0.09, 0.06, 0) * k, h + Vector3(side * 0.22, 0.28, 0.02) * k, h + Vector3(side * 0.14, 0.5, 0.05) * k, h + Vector3(-side * 0.02, 0.6, 0.06) * k], [0.15 * k, 0.13 * k, 0.075 * k, 0.004], [red, red, cream], 6, 8)
		_vine(s, [h + Vector3(-side * 0.08, 0.08, 0.02) * k, h + Vector3(-side * 0.17, 0.27, 0.05) * k, h + Vector3(-side * 0.1, 0.44, 0.07) * k], [0.1 * k, 0.08 * k, 0.004], [red, red, cream], 5, 8)
		s.gloss(0.0)
		for b: Array in [[0.18, 0.05, 0.06], [0.2, -0.07, 0.05]]:
			s.ball(h + Vector3(side * float(b[0]), b[1], 0.07) * k, Vector3.ONE * float(b[2]) * k, Color("ffb088"), Color("e06058"), 6, 4)
		_move(s, v0, Transform3D(Basis(), wrist) * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3.ZERO) * Transform3D(Basis(), -wrist))


func _leg_crab(s: T, side: float, z0: float, z1: float, red: Color, deep: Color) -> void:
	_vine(s, [Vector3(side * 0.48, 0.46, z0), Vector3(side * 0.84, 0.44, lerpf(z0, z1, 0.6)), Vector3(side * 0.98, 0.2, z1), Vector3(side * 1.0, 0.0, z1 * 1.12)], [0.1, 0.085, 0.07, 0.012], [deep, red, red, Color("f0c8a0")], 6, 7, 1.0, Vector3.BACK)


func tide_squid(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffc0f4")
	s.rim_amount = 0.45
	var top := Color("cc3c98")
	var low := Color("7a2a98")
	var foam := Color("c8d8f0")
	var c := Vector3(0, 0.92, 0)
	var r := Vector3(0.54, 0.44, 0.5)
	# A mantle that breaks like a wave.
	s.gloss(0.4)
	_vine(s, [Vector3(0, 1.08, -0.04), Vector3(0, 1.28, -0.07), Vector3(0, 1.52, -0.18), Vector3(0, 1.78, -0.32), Vector3(0, 2.06, -0.24), Vector3(0, 2.16, 0.08), Vector3(0, 1.96, 0.27), Vector3(0, 1.84, 0.16)], [0.42, 0.5, 0.45, 0.34, 0.24, 0.17, 0.1, 0.02], [low.lerp(top, 0.4), top, top, top, top.lightened(0.15), foam, foam], 16, 20)
	s.ball(c, r, top, low, 24, 13)
	s.gloss(0.0)
	for i in 11:
		var a := TAU * (float(i) + 0.5) / 11.0
		s.ball(Vector3(sin(a) * 0.44, 1.2 - cos(a) * 0.015, -0.05 + cos(a) * 0.42), Vector3(0.12, 0.07, 0.1), foam, Color("9a90d8"), 8, 5)
	for side: float in [-1.0, 1.0]:
		_fan(s, _frame(Vector3(side * 0.24, 1.6, -0.24), Vector3(side, 0.45, -0.1), Vector3(0, 0, 1)), 0.6, 130, 6, top, foam, low, 0.03, 0.14)
	var mc := Vector3(0, 1.45, -0.1)
	var mr := Vector3(0.48, 0.5, 0.48)
	s.paint(T.GLOW)
	for k: Array in [[0, 14, 0.13], [30, 2, 0.085], [-30, 2, 0.085], [26, 30, 0.07], [-26, 30, 0.07], [70, 8, 0.1], [-70, 8, 0.1], [120, 10, 0.1], [-120, 10, 0.1], [180, 6, 0.13]]:
		s.patch(mc, mr, k[0], k[1], T.circle(k[2], float(k[2]) * 1.25, 12), Color("9ffcff"), Color("3cc8f4"), 0.012, 1)
	s.paint(T.LIT)
	s.eyes("body", c, r, 28, -3, 0.195, Color("0a5a8a"), Color("5cf0ff"), "angry", low)
	s.line_on(c, r, 0, -22, T.arc(0.16, -0.07), 0.018, Color("48104e"))
	s.cheeks(c, r, 50, -20, 0.1, Color("ff8ac0"))
	for i in 6:
		var a := TAU * (float(i) + 0.5) / 6.0
		var d := Vector3(sin(a), 0, cos(a) * 0.9)
		var g := "sway_t%d" % i
		var tw := 0.5 if i % 2 == 0 else -0.5
		_bend(s, [g, g + "b"], "body", [d * 0.24 + Vector3(0, 0.72, 0), d * 0.42 + Vector3(0, 0.46, 0), d * 0.46 + Vector3(0, 0.2, 0), d.rotated(Vector3.UP, tw * 0.4) * 0.62 + Vector3(0, 0.04, 0), d.rotated(Vector3.UP, tw * 0.7) * 0.76 + Vector3(0, 0.12, 0)], [0.15, 0.12, 0.09, 0.06, 0.02], [low, top, top.lightened(0.12), Color("8cf0ff")], 9, 8, d.cross(Vector3.UP).normalized())
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		_bend(s, ["arm_" + tag, "hand_" + tag], "body", [Vector3(side * 0.36, 0.74, 0.1), Vector3(side * 0.66, 0.5, 0.2), Vector3(side * 0.9, 0.66, 0.26), Vector3(side * 0.92, 0.98, 0.28)], [0.12, 0.085, 0.07, 0.07], [low, top, top], 8, 8, Vector3.BACK)
		s.bone("hand_" + tag)
		var h := Vector3(side * 0.92, 1.13, 0.28)
		s.ball(h, Vector3(0.14, 0.24, 0.09), top.lightened(0.1), top, 12, 8)
		s.paint(T.GLOW)
		for k in 3:
			s.ball(h + Vector3(0, -0.11 + 0.11 * float(k), 0.075), Vector3(0.05, 0.04, 0.025), Color("9ffcff"), Color("4cd8f8"), 8, 5)
		s.paint(T.LIT)


func drown_jelly(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffffff")
	s.rim_amount = 0.5
	var top := Color("84c4dc")
	var low := Color("6a86d8")
	var lilac := Color("b49ce6")
	var c := Vector3(0, 1.12, 0)
	var r := Vector3(0.66, 0.46, 0.64)
	s.gloss(0.7)
	var skin := s.tris()
	_lathe(s, Vector3.ZERO, [[0.9, 0.3, Color("5a68b8")], [0.84, 0.56, low.darkened(0.15)], [0.8, 0.66, low], [0.88, 0.71, low], [1.02, 0.7, low.lerp(top, 0.4)], [1.18, 0.655, top], [1.34, 0.55, top], [1.48, 0.39, top.lightened(0.1)], [1.57, 0.2, top.lightened(0.15)], [1.6, 0.01, top.lightened(0.15)]], 28)
	s.gloss(0.0)
	s.cling(skin)
	s.eyes("body", c, r, 27, 0, 0.165, Color("2a3a9c"), Color("6fe0ff"), "sleepy", low.darkened(0.05))
	s.cheeks(c, r, 50, -14, 0.11, Color("f49ac4"))
	s.mouth(c, r, 0, -13, 0.075, 0.12, 0, Color("3a2a6c"), Color("c07ad0"))
	for k: Array in [[-34, 44, 0.09], [-14, 54, 0.06], [150, 30, 0.12], [-160, 36, 0.09], [104, 34, 0.1]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], -1.0, 12), Color("b4e8f4"), Color("a0dcf0"), 0.008, 1)
	s.cling()
	# Tears that never leave it.
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, Vector3(0.71, 0.5, 0.71), 31 * side, -20)
		s.tuft(at[0] - Vector3(0, 0.055, 0), Vector3.UP, Vector3.ZERO, 0.15, Vector2(0.036, 0.036), Color("7ff4ff"), Color("e8ffff"), Vector3.RIGHT, 4, 6)
	s.paint(T.LIT)
	for i in 12:
		var a := TAU * float(i) / 12.0
		if i % 2 == 0:
			s.ball(Vector3(sin(a) * 0.67, 0.8, cos(a) * 0.67), Vector3(0.14, 0.09, 0.09), low.lightened(0.12), lilac, 9, 6)
		else:
			s.paint(T.GLOW)
			s.ball(Vector3(sin(a) * 0.7, 0.77, cos(a) * 0.7), Vector3.ONE * 0.062, Color("f0ffff"), Color("6fe8f8"), 9, 6)
			s.paint(T.LIT)
	# A starfish it wears like a hair clip, and the drowned soul's own flame.
	var clip := T.on_ball(c, Vector3(0.68, 0.5, 0.68), -38, 44)
	s.plate(T.star(5, 0.2, 0.095), _frame((clip[0] as Vector3) + (clip[1] as Vector3) * 0.03, Vector3(0.3, 1, -0.2) - (clip[1] as Vector3) * Vector3(0.3, 1, -0.2).dot(clip[1]), clip[1]), 0.05, Color("ffa25a"), Color("f0684c"), Color("d85040"), 0.03)
	s.bone("sway_soul", "body", Vector3(0, 1.58, 0))
	_flame(s, Vector3(0, 1.58, 0), 0.24, [Color("4ab8f0"), Color("b0f4ff"), Color("8ce8ff"), Color("ffffff")], 5, Vector3.ZERO)
	s.bone("body")
	for i in 4:
		var a := TAU * (float(i) + 0.5) / 4.0
		var d := Vector3(sin(a), 0, cos(a))
		_lock(s, [d * 0.18 + Vector3(0, 0.94, 0), d * 0.24 + Vector3(0, 0.66, 0), d * 0.16 + Vector3(0, 0.42, 0), d * 0.24 + Vector3(0, 0.18, 0)], 0.17, 0.11, Color("c090e4"), Color("f0a0cc"), d.cross(Vector3.UP), 9, 8)
	for i in 5:
		var a := TAU * (float(i) + 0.5) / 5.0
		var d := Vector3(sin(a), 0, cos(a))
		var g := "sway_r%d" % i
		var q := d.cross(Vector3.UP) * 0.07
		_bend(s, [g, g + "b"], "body", [d * 0.5 + Vector3(0, 0.84, 0), d * 0.54 + q + Vector3(0, 0.6, 0), d * 0.5 - q + Vector3(0, 0.36, 0), d * 0.56 + q + Vector3(0, 0.14, 0), d * 0.62 + Vector3(0, -0.08, 0)], [0.085, 0.08, 0.07, 0.055, 0.012], [low, lilac, Color("f098d0")], 12, 7, d)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.44, 0.84, 0.32)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.12, -0.14, 0.12), sh + Vector3(side * 0.1, -0.2, 0.28)], [Vector2.ONE * 0.08, Vector2.ONE * 0.085, Vector2.ONE * 0.11], [low, top, top.lightened(0.1)], 9, Vector3.BACK)


func abyss_merman(s: T) -> void:
	s.rig = "slither"
	s.strike = "smash"
	s.rim = Color("b0d8ff")
	var skin := Color("86a8e0")
	var shade := Color("5a6cc0")
	var plate := Color("5a4488")
	var plate_low := Color("342659")
	var fin := Color("e4506c")
	var fin_tip := Color("ffa88c")
	# The tail, folded under him and swept to one side.
	var tail := [Vector3(0, 0.86, -0.02), Vector3(-0.03, 0.54, 0.06), Vector3(0.06, 0.25, 0.12), Vector3(0.42, 0.16, 0.06), Vector3(0.8, 0.2, -0.14), Vector3(1.02, 0.42, -0.34), Vector3(1.06, 0.68, -0.44)]
	s.gloss(0.35)
	_bend(s, ["seg1", "seg2", "seg3"], "body", tail, [0.27, 0.32, 0.29, 0.24, 0.17, 0.1, 0.06], [Color("5a48c4"), Color("6a54d4"), Color("7e64e4"), Color("a07cf0")], 14, 13, Vector3(0.5, 0, 1).normalized())
	s.gloss(0.0)
	s.bone("seg3")
	for a: float in [-0.75, 0.75]:
		_fan(s, _frame(Vector3(1.06, 0.62, -0.42), Vector3(0.1 + a, 0.85, -0.2), Vector3(-0.1, 0, 1)), 0.56, 76, 5, fin, fin_tip, fin.darkened(0.2))
	s.bone("seg2")
	_fan(s, _frame(Vector3(0.52, 0.34, 0.02), Vector3(0.3, 1, -0.1), Vector3(0.2, 0, 1)), 0.26, 110, 4, fin, fin_tip, fin.darkened(0.2))
	s.bone("chest", "body", Vector3(0, 0.76, 0))
	s.ball(Vector3(0, 1.02, 0), Vector3(0.36, 0.34, 0.28), skin, shade, 15, 9)
	# A cuirass of dark shell with a pearl at its heart; scales at the hip.
	s.gloss(0.5)
	s.ball(Vector3(0, 1.06, 0.015), Vector3(0.385, 0.28, 0.305), plate, plate_low, 15, 7)
	s.ring(Vector3(0, 0.84, 0.0), Vector3.UP, 0.31, 0.045, GOLD_HI, GOLD_LOW, 17, 5, 0.86)
	s.ball(Vector3(0, 1.06, 0.32), Vector3(0.1, 0.1, 0.05), Color("8cf4ff"), Color("30b0e0"), 10, 6)
	s.ring(Vector3(0, 1.06, 0.31), Vector3(0, 0.1, 1), 0.105, 0.024, GOLD_HI, GOLD_LOW, 11, 5)
	for i in 9:
		var a := TAU * float(i) / 9.0
		var d := Vector3(sin(a), 0, cos(a) * 0.86)
		s.plate(T.leaf(0.27, 0.12, 4), _frame(d * 0.3 + Vector3(0, 0.84, 0), Vector3(d.x * 0.32, -1, d.z * 0.32), d), 0.035, plate_low, plate, GOLD, 0.02)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 1.2, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * (0.3 if side < 0.0 else 0.2), -0.3, 0.2 if side < 0.0 else 0.1)
		s.limb([sh + Vector3(-side * 0.04, 0, 0), sh + Vector3(side * 0.13, -0.13, 0.04), wrist], [Vector2.ONE * 0.12, Vector2.ONE * 0.11, Vector2.ONE * 0.1], [skin, skin, shade], 8, Vector3.BACK)
		_fan(s, _frame(sh + Vector3(side * 0.17, -0.2, 0.0), Vector3(side, 0.35, -0.5), Vector3(0, 0, 1)), 0.26, 90, 4, fin, fin_tip, fin.darkened(0.2), 0.022)
		s.gloss(0.5)
		# A ribbed shell on each shoulder.
		s.ball(sh + Vector3(side * 0.05, 0.06, 0), Vector3(0.2, 0.15, 0.2), plate.lightened(0.12), plate_low, 12, 6)
		for k in 3:
			s.spike(sh + Vector3(side * (0.02 + 0.08 * float(k)), 0.18 - 0.05 * float(k), 0), Vector3(side * (0.2 + 0.4 * float(k)), 1, 0), Vector3(side * 0.2, 0, 0), 0.17, 0.045, GOLD, GOLD_HI, 3, 6)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.06, 0.04), Vector3(0.115, 0.11, 0.12), skin, shade, 10, 6)
		s.ring(wrist, Vector3(side * 0.3, -1, 0.3), 0.1, 0.03, GOLD_HI, GOLD_LOW, 9, 5)
		if side < 0.0:
			_trident(s, wrist + Vector3(-0.02, -0.06, 0.08), Vector3(-0.2, 0.9, 0.34).normalized(), 0.82, 0.8, 0.042, Color("b04a78"), 0.36)
	s.bone("head", "chest", Vector3(0, 1.3, 0.02))
	var c := Vector3(0, 1.62, 0.05)
	var r := Vector3(0.42, 0.37, 0.38)
	s.ball(c, r, skin.lightened(0.05), shade.lightened(0.05), 15, 9)
	s.eyes("head", c, r, 27, -6, 0.158, Color("b86a10"), Color("ffd63c"), "angry", shade)
	s.mouth(c, r, 0, -30, 0.2, 0.13, 4, Color("2a1440"))
	# The dark helm: a shell cap with a gold brow and a blade of a fin.
	s.gloss(0.5)
	var cap := []
	for k: Array in [[-0.02, 1.0], [0.09, 1.02], [0.2, 0.94], [0.32, 0.74], [0.42, 0.42], [0.46, 0.02]]:
		cap.append({"c": c + Vector3(0, float(k[0]) + 0.13, -0.06 + float(k[0]) * -0.1), "u": Vector3(0.45 * float(k[1]), 0, 0), "w": Vector3(0, 0.1 * float(k[1]), 0.38 * float(k[1])), "col": plate_low.lerp(plate.lightened(0.1), float(k[0]) * 2.4 + 0.05)})
	s.loft(cap, 20)
	s.gloss(0.4)
	_vine(s, [c + Vector3(-0.44, 0.13, 0.02), c + Vector3(-0.27, 0.22, 0.29), c + Vector3(0, 0.17, 0.4), c + Vector3(0.27, 0.22, 0.29), c + Vector3(0.44, 0.13, 0.02)], [0.03, 0.036, 0.05, 0.036, 0.03], [GOLD], 12, 6, 1.0, Vector3.UP)
	s.ball(c + Vector3(0, 0.21, 0.41), Vector3(0.055, 0.08, 0.035), Color("8cf4ff"), Color("30b0e0"), 8, 5)
	s.gloss(0.0)
	s.bone("sway_crest", "head", c + Vector3(0, 0.38, -0.05))
	_fan(s, _frame(c + Vector3(0, 0.42, -0.08), Vector3(0, 1, -0.3), Vector3.BACK), 0.5, 130, 7, fin, fin_tip, fin.darkened(0.2), 0.035, 0.2, 0.2)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.38, 0.0, -0.04))
		_fan(s, _frame(c + Vector3(side * 0.37, 0.0, -0.04), Vector3(side, 0.3, -0.35), Vector3(0, 0, 1)), 0.36, 100, 5, fin, fin_tip, fin.darkened(0.2))


## A trident through `grip` along `up`: `above` and `below` of shaft, the fork `w` wide.
func _trident(s: T, grip: Vector3, up: Vector3, above: float, below: float, rad: float, shaft: Color, w: float, glow := false) -> void:
	var head := grip + up * above
	var x := (Vector3.RIGHT - up * up.x).normalized()
	s.tube([grip - up * below, grip - up * (below - 0.02), head], [Vector2.ONE * 0.004, Vector2.ONE * rad, Vector2.ONE * rad], [shaft.darkened(0.3), shaft.darkened(0.2), shaft], 8, x)
	s.gloss(0.6)
	s.ball(grip - up * below, Vector3.ONE * rad * 1.7, GOLD_HI, GOLD_LOW, 8, 5)
	s.ball(head, Vector3(rad * 2.1, rad * 1.7, rad * 2.1), GOLD_HI, GOLD_LOW, 8, 5)
	for side: float in [-1.0, 1.0]:
		_vine(s, [head, head + x * side * w * 0.42 + up * w * 0.12, head + x * side * w * 0.52 + up * w * 0.55, head + x * side * w * 0.44 + up * w * 1.15], [rad * 1.1, rad * 1.1, rad * 0.95, 0.003], [GOLD, GOLD, GOLD_HI, Color("fff4c8")], 8, 7, 1.0, x.cross(up))
		s.spike(head + x * side * w * 0.47 + up * w * 0.95, x * side * 0.6 - up, Vector3.ZERO, w * 0.24, rad * 0.8, GOLD, GOLD_HI, 2, 5)
	_vine(s, [head, head + up * w * 0.7, head + up * w * 0.95, head + up * w * 1.55], [rad * 1.1, rad * 1.0, rad * 2.0, 0.003], [GOLD, GOLD, GOLD_HI, Color("fff4c8")], 9, 7, 1.0, x)
	if glow:
		s.paint(T.GLOW)
	s.ball(head + (x.cross(up)) * rad * 1.8, Vector3.ONE * rad * 1.1, Color("b8ffff"), Color("38c4f0"), 8, 5)
	s.paint(T.LIT, 0.0)


func trench_horror(s: T) -> void:
	s.rig = "slither"
	s.strike = "cast"
	s.rim = Color("e8ffb0")
	var top := Color("8cc24a")
	var low := Color("3e8458")
	var under := Color("b05a9c")
	var sucker := Color("f0a4c8")
	var c := Vector3(0, 1.2, 0)
	var r := Vector3(0.76, 0.74, 0.7)
	for i in 6:
		var a := TAU * (float(i) + 0.5) / 6.0
		var d := Vector3(sin(a), 0, cos(a))
		var e := d.rotated(Vector3.UP, 0.5 if i % 2 == 0 else -0.45)
		var g := "sway_t%d" % i
		var keys := [d * 0.3 + Vector3(0, 0.62, 0), d * 0.62 + Vector3(0, 0.36, 0), d.lerp(e, 0.4) * 0.96 + Vector3(0, 0.15, 0), e * 1.2 + Vector3(0, 0.14, 0), e * 1.36 + Vector3(0, 0.34, 0), e * 1.22 + Vector3(0, 0.5, 0), e * 1.1 + Vector3(0, 0.42, 0)]
		s.gloss(0.35)
		_bend(s, [g, g + "b"], "body", keys, [0.3, 0.25, 0.2, 0.16, 0.12, 0.08, 0.035], [low, low.lerp(top, 0.5), top, top.lightened(0.1)], 12, 9, d.cross(Vector3.UP).normalized())
		s.gloss(0.0)
		s.bone(g + "b")
		# Suckers inside the curl.
		var p := _path(keys, 12)
		for k: int in [7, 9]:
			var at: Vector3 = p[k]
			var out := (at - (e * 1.16 + Vector3(0, 0.36, 0))).normalized()
			s.ball(at - out * (0.1 - 0.006 * float(k)) + d.cross(Vector3.UP) * 0.0, Vector3.ONE * (0.085 - 0.004 * float(k)), sucker, under, 7, 5)
	s.bone("body")
	# The skull of the deep: a dome sagging into a skirt of webs.
	s.gloss(0.45)
	s.bone("head", "body", Vector3(0, 0.86, 0.0))
	s.ball(c, r, top, low, 26, 14)
	s.bone("body")
	_lathe(s, Vector3.ZERO, [[1.0, 0.7, low.lerp(top, 0.3)], [0.8, 0.7, low.lerp(top, 0.2)], [0.62, 0.68, low], [0.46, 0.64, low.darkened(0.1)], [0.4, 0.3, low.darkened(0.3)]], 24, 0.95)
	s.gloss(0.0)
	s.bone("head")
	for k: Array in [[50, 34, 0.13], [-60, 30, 0.15], [72, 10, 0.09], [-80, 4, 0.1], [130, 30, 0.17], [-136, 24, 0.15], [176, 44, 0.13], [168, 6, 0.1], [104, -8, 0.09], [16, 50, 0.08]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], -1.0, 14), under.lightened(0.06), under, 0.012, 2)
		s.patch(c, r, k[0], k[1], T.circle(float(k[2]) * 0.5, -1.0, 10), Color("d88ac4"), Color("d88ac4"), 0.022, 1)
	s.eyes("head", c, r, 28, 1, 0.215, Color("a03208"), Color("ffd030"), "angry", low.darkened(0.12))
	# Horned brows and frilled gills.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.gloss(0.3)
		s.spike(c + Vector3(side * 0.44, 0.46, 0.34), Vector3(side * 0.8, 0.7, 0.2), Vector3(-side * 0.1, 0.5, -0.1), 0.42, 0.12, low.darkened(0.2), Color("f0e0b0"), 6, 8)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.7, 0.05, -0.12))
		_fan(s, _frame(c + Vector3(side * 0.68, 0.04, -0.14), Vector3(side, 0.35, -0.3), Vector3(0, 0, 1)), 0.5, 120, 6, under, sucker, under.darkened(0.25), 0.035)
	# The beard of feelers over its beak.
	s.bone("jaw", "head", Vector3(0, 0.92, 0.36))
	for i in 5:
		var t := float(i) - 2.0
		var x := t * 0.155
		_vine(s, [Vector3(x, 0.95 - absf(t) * 0.01, 0.58 - absf(t) * 0.035), Vector3(x * 1.12, 0.77, 0.78 - absf(t) * 0.05), Vector3(x * 1.3, 0.58 + absf(t) * 0.05, 0.8 - absf(t) * 0.05), Vector3(x * 1.5 + 0.03 * signf(t + 0.1), 0.45 + absf(t) * 0.07, 0.88 - absf(t) * 0.05), Vector3(x * 1.55 + 0.05 * signf(t + 0.1), 0.52 + absf(t) * 0.07, 0.96 - absf(t) * 0.05)], [0.11, 0.1, 0.075, 0.05, 0.02], [top, top.lightened(0.08), Color("c8e47a")], 9, 8)
	# Two raised arms, one swinging a drowned ship's anchor.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var keys := [Vector3(side * 0.5, 0.8, 0.12), Vector3(side * 0.94, 0.7, 0.2), Vector3(side * 1.24, 0.96, 0.26), Vector3(side * 1.22, 1.34, 0.3), Vector3(side * 1.0, 1.5, 0.34), Vector3(side * 0.9, 1.36, 0.38)]
		s.gloss(0.35)
		_bend(s, ["arm_" + tag, "hand_" + tag], "body", keys, [0.22, 0.18, 0.145, 0.11, 0.075, 0.03], [low, top, top, top.lightened(0.12)], 13, 10, Vector3.BACK)
		s.gloss(0.0)
		var p := _path(keys, 13)
		for k: int in [5, 6, 7, 8, 9, 10]:
			s.bone("arm_" + tag if k < 6 else "hand_" + tag)
			var at: Vector3 = p[k]
			var w := lerpf(0.15, 0.06, float(k - 5) / 6.0)
			s.ball(at + ((Vector3(side * 0.95, 1.1, 0.5) - at).normalized()) * w * 0.86, Vector3.ONE * w * 0.52, sucker, under, 7, 5)
		if side < 0.0:
			s.bone("hand_r")
			_anchor(s, Vector3(-1.04, 1.53, 0.36))


func _anchor(s: T, at: Vector3) -> void:
	var iron := Color("8890b0")
	var rust := Color("b0704a")
	s.gloss(0.4)
	s.ring(at + Vector3(0, 0.08, 0), Vector3(0, 0, 1), 0.1, 0.032, iron.lightened(0.2), iron.darkened(0.2), 14, 5)
	s.limb([at + Vector3(0, -0.02, 0), at + Vector3(0, -0.72, 0)], [Vector2.ONE * 0.05, Vector2.ONE * 0.06], [iron, rust], 8)
	s.limb([at + Vector3(-0.2, -0.14, 0), at + Vector3(0.2, -0.14, 0)], [Vector2.ONE * 0.036], [iron], 7, Vector3.UP)
	_vine(s, [at + Vector3(-0.36, -0.42, 0), at + Vector3(-0.24, -0.66, 0), at + Vector3(0, -0.76, 0), at + Vector3(0.24, -0.66, 0), at + Vector3(0.36, -0.42, 0)], [0.03, 0.055, 0.075, 0.055, 0.03], [iron, rust, iron], 10, 7, 1.0, Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		s.plate(PackedVector2Array([Vector2(-0.12, -0.02), Vector2(0.12, -0.02), Vector2(0, 0.2)]), _frame(at + Vector3(side * 0.35, -0.46, 0), Vector3(side * 0.35, 1, 0), Vector3(0, 0, 1)), 0.06, iron.lightened(0.25), iron, iron.darkened(0.2))
	s.gloss(0.0)


func leviathan_whelp(s: T) -> void:
	s.rig = "fly"
	s.strike = "bite"
	s.rim = Color("c8f4ff")
	s.rim_amount = 0.45
	var blue := Color("2f8ce4")
	var deep := Color("2450b0")
	var cream := Color("e8cc94")
	var cream_low := Color("c89454")
	var fin := Color("3cc8c0")
	var fin_tip := Color("d0fff0")
	var tail := [Vector3(0, 0.72, 0.02), Vector3(0, 0.42, -0.12), Vector3(0.08, 0.24, -0.48), Vector3(0.44, 0.22, -0.76), Vector3(0.86, 0.36, -0.66), Vector3(1.06, 0.66, -0.4), Vector3(1.0, 0.94, -0.24)]
	s.gloss(0.35)
	_bend(s, ["tail", "tail2", "tail3", "tail4"], "body", tail, [0.42, 0.4, 0.33, 0.25, 0.18, 0.11, 0.055], [blue, blue, deep.lerp(blue, 0.5), blue], 16, 13, Vector3(1, 0.9, -1).normalized())
	s.gloss(0.0)
	s.bone("tail4")
	for a: float in [-0.8, 0.8]:
		_fan(s, _frame(Vector3(1.01, 0.88, -0.26), Vector3(-0.2 + a, 0.9, 0.25), Vector3(0.2, 0, 1)), 0.52, 78, 5, fin, fin_tip, deep)
	var p := _path(tail, 16)
	for i: int in [4, 6, 8, 10, 12]:
		s.bone(["tail", "tail2", "tail2", "tail3", "tail3"][i / 2 - 2])
		var w: float = [0.36, 0.3, 0.24, 0.19, 0.13][i / 2 - 2]
		s.plate(_kanok(w * 1.0 + 0.06, w * 0.34, -0.3, 4), _frame((p[i] as Vector3) + Vector3(0, w * 0.75, 0), Vector3(0, 1, 0), ((p[i + 1] as Vector3) - (p[i - 1] as Vector3)).cross(Vector3.UP)), 0.05, fin_tip, fin, fin, 0.02)
		s.paint(T.GLOW)
		s.ball((p[i] as Vector3) + ((p[i + 1] as Vector3) - (p[i - 1] as Vector3)).cross(Vector3.UP).normalized() * w * 0.96, Vector3.ONE * w * 0.2, Color("d0ffff"), Color("58e0f8"), 8, 5)
		s.paint(T.LIT)
	s.bone("body")
	var c := Vector3(0, 0.9, 0.08)
	var r := Vector3(0.46, 0.5, 0.42)
	s.gloss(0.35)
	s.ball(c, r, blue, deep, 24, 13)
	s.gloss(0.0)
	s.patch(c, r, 0, -4, T.circle(0.58, 0.86, 22), cream, cream_low, 0.012, 4)
	for i in 4:
		s.line_on(c, r, 0, 24 - i * 19, T.arc(0.4 - absf(float(i) - 1.3) * 0.05, 0.05), 0.012, cream_low.darkened(0.2))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.34, 1.02, -0.1)
		s.bone("wing_" + tag, "body", sh)
		_fan(s, _frame(sh, Vector3(side, 0.42, -0.3), Vector3(0, 0, 1)), 1.12, 86, 6, deep.lerp(fin, 0.4), fin_tip, deep, 0.045, 0.2, 0.35)
		s.ball(sh, Vector3(0.15, 0.15, 0.13), blue, deep, 10, 7)
		var hip := Vector3(side * 0.34, 0.66, 0.24)
		s.bone("arm_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(side * 0.16, -0.12, 0.1), hip + Vector3(side * 0.14, -0.2, 0.26)], [Vector2.ONE * 0.11, Vector2.ONE * 0.09, Vector2.ONE * 0.09], [blue, blue, deep], 9, Vector3.BACK)
		for k in 3:
			s.spike(hip + Vector3(side * 0.14 + (float(k) - 1.0) * 0.06, -0.22, 0.32), Vector3((float(k) - 1.0) * 0.3, -0.4, 1), Vector3(0, -0.3, 0), 0.1, 0.034, cream, Color("fff8e4"), 2, 6)
	s.bone("neck", "body", Vector3(0, 1.22, 0.02))
	s.tube([Vector3(0, 1.1, 0.03), Vector3(0, 1.32, 0.05), Vector3(0, 1.5, 0.08)], [Vector2.ONE * 0.36, Vector2.ONE * 0.3, Vector2.ONE * 0.3], [blue], 16)
	s.bone("head", "neck", Vector3(0, 1.4, 0.06))
	var hc := Vector3(0, 1.66, 0.12)
	var hr := Vector3(0.49, 0.42, 0.44)
	s.gloss(0.3)
	s.ball(hc, hr, blue.lightened(0.06), deep.lerp(blue, 0.4), 26, 14)
	var sc := Vector3(0, 1.53, 0.46)
	var sr := Vector3(0.33, 0.19, 0.33)
	s.ball(sc, sr, blue.lightened(0.12), blue, 20, 10)
	s.gloss(0.0)
	s.bone("jaw", "head", Vector3(0, 1.46, 0.22))
	s.ball(Vector3(0, 1.395, 0.42), Vector3(0.29, 0.115, 0.32), cream, cream_low, 18, 8)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.45, 0.44), Vector3(0.26, 0.06, 0.29), Color("a02c50"), Color("5a1430"), 14, 6)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.11, 0.1, 0.265), Vector3(0.032, 0.022, 0.02), Color("123070"), Color("123070"), 8, 5)
		s.paint(T.LIT, 0.3)
		s.spike(sc + Vector3(side * 0.2, -0.1, 0.2), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.16, 0.045, Color("f0e4c4"), Color("fffaf0"), 3)
		s.spike(sc + Vector3(side * 0.08, -0.12, 0.28), Vector3(0, -1, 0.1), Vector3.ZERO, 0.09, 0.03, Color("f0e4c4"), Color("fffaf0"), 2)
		# Horns of old gold, swept back.
		s.spike(hc + Vector3(side * 0.25, 0.3, -0.06), Vector3(side * 0.55, 0.8, -0.5), Vector3(side * 0.1, 0.4, 0.1), 0.52, 0.1, GOLD_LOW, GOLD_HI, 7, 8)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", hc + Vector3(side * 0.44, 0.0, -0.08))
		_fan(s, _frame(hc + Vector3(side * 0.42, 0.0, -0.08), Vector3(side, 0.32, -0.4), Vector3(0, 0, 1)), 0.46, 104, 5, fin, fin_tip, deep, 0.035)
		s.bone("sway_w" + tag, "head", sc + Vector3(side * 0.24, 0.0, 0.18))
		_vine(s, [sc + Vector3(side * 0.24, 0.0, 0.18), sc + Vector3(side * 0.48, -0.04, 0.26), sc + Vector3(side * 0.6, -0.26, 0.24), sc + Vector3(side * 0.74, -0.34, 0.2)], [0.035, 0.028, 0.02, 0.006], [fin, fin_tip], 7, 6, 1.0, Vector3.BACK)
		s.bone("head")
	s.eyes("head", hc, hr, 32, 5, 0.15, Color("8a5a08"), Color("ffe24a"), "angry", deep)
	s.plate(_kanok(0.4, 0.13, 0.0, 5), _frame(hc + Vector3(0, 0.36, 0.06), Vector3(0, 1, -0.5), Vector3.RIGHT), 0.05, fin_tip, fin, fin, 0.03)
	s.bone("body")
	for i in 3:
		s.plate(_kanok(0.32 - 0.03 * i, 0.11, 0.0, 4), _frame(Vector3(0, 1.42 - i * 0.26, -0.26 - (0.09 if i > 0 else 0.0)), Vector3(0, 0.7, -1), Vector3.RIGHT), 0.05, fin_tip, fin, fin, 0.03)


## A curling breaker: rises from `at` leaning along `out`, its lip white with foam.
func _breaker(s: T, at: Vector3, out: Vector3, size: float, wide: float, sea: Color, crest: Color, foam: Color) -> void:
	var side := out.cross(Vector3.UP).normalized()
	var u := Vector3.UP
	var keys := [at - u * size * 0.1, at + (u * 0.36 + out * 0.06) * size, at + (u * 0.78 + out * 0.26) * size, at + (u * 0.98 + out * 0.6) * size, at + (u * 0.8 + out * 0.86) * size, at + (u * 0.62 + out * 0.74) * size]
	var n := 8
	var radii := []
	for i in n + 1:
		var h := float(i) / float(n)
		radii.append(Vector2(size * lerpf(0.26, 0.05, pow(h, 0.7)), wide * lerpf(1.0, 0.34, h)))
	s.tube(_path(keys, n), radii, _tones([sea, sea, crest, foam, foam], n), 8, side)


func tidal_tyrant(s: T) -> void:
	s.rig = "biped"
	s.strike = "cast"
	s.rim = Color("d0f4ff")
	s.rim_amount = 0.45
	var skin := Color("4fa8c8")
	var shade := Color("2f6eae")
	var sea := Color("2452b4")
	var sea_hi := Color("3c94e0")
	var foam := Color("a4c0e4")
	var foam_low := Color("5474c4")
	var coral := Color("d42848")
	# He rises out of the sea he wears: a robe that breaks into waves.
	_robe(s, Vector3.ZERO, [[1.12, 0.42, 0.34, sea_hi, 0.0], [0.9, 0.46, 0.38, sea, 0.02], [0.62, 0.56, 0.48, sea, 0.05], [0.34, 0.68, 0.6, sea.lerp(sea_hi, 0.4), 0.07], [0.1, 0.8, 0.72, sea_hi, 0.07], [0.0, 0.86, 0.78, foam, 0.07]], 32, 6)
	for i in 7:
		var a := TAU * float(i) / 7.0
		var d := Vector3(sin(a), 0, cos(a) * 0.92)
		var big := 0.7 if i % 2 == 1 else 0.56
		s.gloss(0.4)
		_breaker(s, d * 0.66 + Vector3(0, 0.02, 0), d.rotated(Vector3.UP, 0.3).normalized(), big, 0.34, sea, sea_hi, foam)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 1.06, 0))
	var tc := Vector3(0, 1.42, 0)
	var tr := Vector3(0.53, 0.46, 0.38)
	s.ball(tc, tr, skin, shade, 20, 9)
	# Gold at the waist, a scaled breastplate, a jewel of the deep.
	s.gloss(0.55)
	_lathe(s, Vector3(0, 1.06, 0), [[-0.08, 0.43, GOLD_LOW], [-0.06, 0.48, GOLD], [0.06, 0.49, GOLD_HI], [0.1, 0.45, GOLD_LOW]], 24, 0.82)
	s.ball(Vector3(0, 1.07, 0.4), Vector3(0.13, 0.13, 0.07), Color("8cf4ff"), Color("2aa4e0"), 12, 7)
	s.ring(Vector3(0, 1.07, 0.39), Vector3.BACK, 0.14, 0.032, GOLD_HI, GOLD_LOW, 16, 5)
	for side: float in [-1.0, 1.0]:
		s.plate(_kanok(0.52, 0.15, -side * 0.22), _frame(Vector3(side * 0.2, 1.02, 0.42), Vector3(side * 0.2, -1, 0.24), Vector3(side * 0.2, 0, 1)), 0.04, sea, GOLD, GOLD_HI, 0.03)
	s.plate(T.leaf(0.62, 0.15), _frame(Vector3(0, 1.0, 0.43), Vector3(0, -1, 0.24), Vector3(0, 0, 1)), 0.05, coral.darkened(0.3), coral, GOLD_HI, 0.03)
	s.gloss(0.0)
	s.bone("body")
	s.gloss(0.4)
	for side: float in [-1.0, 1.0]:
		_breaker(s, Vector3(side * 0.6, 0.0, -0.42), Vector3(side, 0, 0.12).normalized(), 1.55, 0.36, sea, sea_hi, foam)
		_breaker(s, Vector3(side * 0.86, 0.0, -0.1), Vector3(side, 0, 0.3).normalized(), 0.95, 0.3, sea, sea_hi, foam)
	s.gloss(0.0)
	# The cape: a wave drawn up behind him, white along its edge.
	s.bone("sway_cape", "chest", Vector3(0, 1.78, -0.2))
	var rows := []
	for i in 9:
		var v := float(i) / 8.0
		var row := []
		for j in 17:
			var u := float(j) / 16.0 * 2.0 - 1.0
			var w := lerpf(0.52, 1.18, pow(v, 0.8))
			var y := 1.84 - v * 1.7 + (0.1 * absf(sin(u * PI * 2.5)) if i == 8 else 0.0)
			row.append(Vector3(u * w, y, -0.24 - 0.62 * pow(v, 0.75) + 0.34 * u * u * (0.7 + v * 0.3) + 0.07 * v * cos(u * PI * 5.0)))
		rows.append(row)
	_sheet(s, rows, func(v: float, u: float) -> Color: return foam if v > 0.95 or absf(u - 0.5) > 0.47 else (sea if int(round(v * 8.0)) % 3 != 1 else sea_hi), func(p: Vector3) -> Vector3: return Vector3(p.x * 0.5, p.y, 1.0))
	# Arms: the right plants the trident, the left calls the water.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.54, 1.62, 0)
		var wrist: Vector3
		if side > 0.0:
			s.bone("arm_l", "chest", sh)
			wrist = sh + Vector3(0.34, -0.36, 0.3)
			s.limb([sh, sh + Vector3(0.22, -0.26, 0.06), wrist], [Vector2.ONE * 0.18, Vector2.ONE * 0.165, Vector2.ONE * 0.135], [skin, skin, shade.lerp(skin, 0.5)], 12, Vector3.BACK)
		else:
			s.bone("chest")
			wrist = sh + Vector3(-0.42, -0.14, 0.42)
			s.limb([sh, sh + Vector3(-0.28, -0.24, 0.12), wrist], [Vector2.ONE * 0.18, Vector2.ONE * 0.165, Vector2.ONE * 0.135], [skin, skin, shade.lerp(skin, 0.5)], 12, Vector3.BACK)
		var fore := (wrist - sh).normalized()
		s.gloss(0.55)
		s.tube([sh.lerp(wrist, 0.62) + Vector3(side * 0.03, -0.05, 0), wrist], [Vector2.ONE * 0.185, Vector2.ONE * 0.165], [GOLD_LOW, GOLD_HI], 12, Vector3.BACK)
		# Shoulders of ribbed shell with a sprig of coral.
		s.ball(sh + Vector3(side * 0.05, 0.08, 0), Vector3(0.31, 0.24, 0.3), sea_hi, sea.darkened(0.2), 14, 7)
		s.ring(sh + Vector3(side * 0.07, 0.02, 0), Vector3(side * 0.45, 1, 0), 0.29, 0.045, GOLD_HI, GOLD_LOW, 14, 4)
		s.ball(sh + Vector3(side * 0.24, 0.13, 0.17), Vector3.ONE * 0.07, Color("dcecff"), Color("a0b8e0"), 8, 5)
		s.gloss(0.0)
		_coral(s, sh + Vector3(side * 0.12, 0.24, -0.06), Vector3(side * 0.5, 1, -0.2), Vector3(1, 0, 0.3), 0.42, coral, Color("ff7a70"), 5, 2)
		if side > 0.0:
			s.bone("hand_l", "arm_l", wrist)
		s.ball(wrist + fore * 0.09, Vector3(0.15, 0.14, 0.15), skin.lightened(0.05), shade, 10, 6)
		if side > 0.0:
			var o := wrist + Vector3(0.06, 0.3, 0.16)
			for k in 3:
				s.limb([wrist + fore * 0.12 + Vector3(-0.08 + 0.08 * k, 0.04, 0.05), wrist + fore * 0.14 + Vector3(-0.1 + 0.1 * k, 0.12, 0.14)], [Vector2.ONE * 0.045], [skin], 6)
			s.paint(T.GLOW)
			s.ball(o, Vector3.ONE * 0.17, Color("c8ffff"), Color("38b4f4"), 12, 7)
			s.ring(o, Vector3(0.4, 1, 0.2), 0.24, 0.024, Color("e8ffff"), Color("80e0ff"), 20, 5)
			s.paint(T.LIT)
		else:
			_trident(s, wrist + fore * 0.12, Vector3(-0.07, 1, 0.0).normalized(), 1.16, 1.52, 0.062, Color("8c2c60"), 0.66, true)
	# The head: a king under coral, a beard of foam.
	s.bone("head", "chest", Vector3(0, 1.86, 0.04))
	s.tube([Vector3(0, 1.7, 0), Vector3(0, 1.98, 0.06)], [Vector2.ONE * 0.22], [shade], 12)
	var c := Vector3(0, 2.2, 0.1)
	var r := Vector3(0.45, 0.41, 0.41)
	s.ball(c, r, skin.lightened(0.08), skin.lerp(shade, 0.6), 18, 9)
	s.eyes("head", c, r, 25, 1, 0.14, Color("9a4a08"), Color("ffdc3c"), "angry", shade.darkened(0.15))
	s.ball(c + Vector3(0, -0.07, 0.42), Vector3(0.085, 0.075, 0.075), skin.lightened(0.15), skin, 10, 7)
	for side: float in [-1.0, 1.0]:
		# Brows, moustache, fins for ears.
		_lock(s, [c + Vector3(side * 0.06, 0.13, 0.43), c + Vector3(side * 0.2, 0.2, 0.4), c + Vector3(side * 0.4, 0.27, 0.27)], 0.05, 0.04, foam, foam, Vector3.UP, 5, 6)
		_lock(s, [c + Vector3(side * 0.02, -0.15, 0.44), c + Vector3(side * 0.18, -0.17, 0.46), c + Vector3(side * 0.34, -0.26, 0.38), c + Vector3(side * 0.48, -0.16, 0.34)], 0.075, 0.06, foam, foam, Vector3.UP, 7, 7)
		_fan(s, _frame(c + Vector3(side * 0.42, 0.02, -0.02), Vector3(side, 0.35, -0.3), Vector3(0, 0, 1)), 0.32, 96, 4, shade, Color("a8f0f0"), shade.darkened(0.2))
	s.bone("sway_beard", "head", c + Vector3(0, -0.2, 0.26))
	for i in 7:
		var t := (float(i) - 3.0) / 3.0
		var a := t * 1.35
		var root := c + Vector3(sin(a) * 0.4, -0.16 - 0.06 * cos(a), 0.03 + cos(a) * 0.35)
		var far := 0.86 - 0.42 * absf(t)
		var bow := 0.09 * (1.0 if i % 2 == 0 else -1.0)
		_lock(s, [root + Vector3(0, 0.06, -0.03), root + Vector3(sin(a) * 0.08 + bow, -far * 0.32, cos(a) * 0.12), root + Vector3(sin(a) * 0.02 - bow, -far * 0.68, cos(a) * 0.14 + 0.02), root + Vector3(sin(a) * 0.06 + bow * 1.4, -far, cos(a) * 0.16 + 0.06)], 0.155, 0.095, foam, foam_low, Vector3(cos(a), 0, -sin(a)), 7, 6)
	s.bone("sway_hair", "head", c + Vector3(0, 0.1, -0.3))
	for i in 7:
		var t := (float(i) - 3.0) / 3.0
		var a := PI + t * 1.75
		var root := c + Vector3(sin(a) * 0.38, 0.12, cos(a) * 0.34)
		var bow := 0.1 * (1.0 if i % 2 == 0 else -1.0)
		_lock(s, [root + Vector3(0, 0.12, 0), root + Vector3(sin(a) * 0.2 + bow, -0.28, cos(a) * 0.2), root + Vector3(sin(a) * 0.22 - bow, -0.62, cos(a) * 0.24), root + Vector3(sin(a) * 0.42 + bow, -0.92, cos(a) * 0.36)], 0.2, 0.11, foam, foam_low, Vector3(cos(a), 0, -sin(a)), 7, 6)
	s.bone("head")
	s.ball(c + Vector3(0, 0.1, -0.1), Vector3(0.46, 0.36, 0.38), foam, foam_low, 14, 7)
	var k := c + Vector3(0, 0.27, 0.0)
	s.gloss(0.6)
	_lathe(s, k, [[-0.04, 0.37, GOLD_LOW], [-0.02, 0.43, GOLD], [0.1, 0.44, GOLD_HI], [0.13, 0.39, GOLD_LOW], [0.12, 0.3, GOLD_LOW]], 24, 0.94)
	for i in 7:
		var a := TAU * float(i) / 7.0
		s.ball(k + Vector3(sin(a) * 0.435, 0.04, cos(a) * 0.41), Vector3.ONE * (0.075 if i == 0 else 0.048), Color("dcecff"), Color("a0b8e0"), 6, 4)
	s.gloss(0.2)
	for i in 7:
		var a := TAU * float(i) / 7.0
		var d := Vector3(sin(a), 0, cos(a) * 0.94)
		_coral(s, k + d * 0.37 + Vector3(0, 0.08, 0), Vector3(d.x * 0.42, 1, d.z * 0.42), Vector3(cos(a), 0, -sin(a)), 0.62 if i == 0 else (0.5 if i % 2 == 0 else 0.42), coral, Color("ff7a70"), 5, 2)
	s.gloss(0.0)


# --- ยมโลก --------------------------------------------------------------------------------

func hell_reaper(s: T) -> void:
	s.rig = "float"
	s.strike = "smash"
	s.rim = Color("a8fff0")
	s.rim_amount = 0.5
	var robe := Color("5a56b4")
	var deep := Color("342e78")
	var teal := Color("3cc8c0")
	# The robe, torn at the hem, soul light licking through it.
	_robe(s, Vector3.ZERO, [[1.3, 0.2, 0.18, robe, 0.0], [1.16, 0.34, 0.27, robe, 0.0], [0.94, 0.38, 0.32, robe, 0.02], [0.7, 0.42, 0.37, robe.lerp(deep, 0.3), 0.05], [0.46, 0.5, 0.45, robe.lerp(deep, 0.6), 0.08], [0.3, 0.55, 0.5, deep, 0.09]], 28, 7)
	for i in 14:
		var a := TAU * float(i) / 14.0
		var d := Vector3(sin(a), 0, cos(a) * 0.9)
		s.tuft(d * 0.48 + Vector3(0, 0.38, 0), Vector3(d.x * 0.3, -1, d.z * 0.3), Vector3(0.12 * sin(a * 3.0), 0, -0.12), 0.36 if i % 2 == 0 else 0.26, Vector2(0.05, 0.14), deep, deep.darkened(0.15), Vector3(cos(a), 0, -sin(a)), 4, 6)
	s.bone("sway_soul", "body", Vector3(0, 0.45, 0))
	s.paint(T.GLOW)
	for i in 7:
		var a := TAU * (float(i) + 0.5) / 7.0
		var d := Vector3(sin(a), 0, cos(a))
		s.tuft(d * 0.26 + Vector3(0, 0.36, 0), Vector3(d.x * 0.25, -1, d.z * 0.25), Vector3(0.1, 0, -0.2), 0.42, Vector2(0.09, 0.1), SOUL[1], SOUL[0], Vector3(cos(a), 0, -sin(a)), 4, 6)
	s.paint(T.LIT)
	s.bone("chest", "body", Vector3(0, 0.9, 0))
	# A gold collar and a long yellow writ down his front.
	s.gloss(0.55)
	_lathe(s, Vector3(0, 1.08, 0), [[0.0, 0.42, GOLD_LOW], [0.03, 0.44, GOLD], [0.12, 0.36, GOLD_HI], [0.2, 0.26, GOLD], [0.24, 0.2, GOLD_LOW]], 24, 0.84)
	for i in 9:
		var a := deg_to_rad(-100.0 + 25.0 * float(i))
		s.plate(_kanok(0.15, 0.055, 0.0, 4), _frame(Vector3(sin(a) * 0.41, 1.13, cos(a) * 0.345), Vector3(sin(a) * 0.5, -1, cos(a) * 0.5), Vector3(sin(a), 0.3, cos(a))), 0.03, GOLD, GOLD_HI, GOLD_LOW, 0.015)
	s.ball(Vector3(0, 1.17, 0.35), Vector3(0.065, 0.075, 0.04), Color("ff8a6a"), Color("d82a3c"), 10, 6)
	_lathe(s, Vector3(0, 0.74, 0), [[-0.045, 0.415, GOLD_LOW], [0.0, 0.435, GOLD_HI], [0.045, 0.405, GOLD_LOW]], 24, 0.87)
	s.gloss(0.0)
	s.plate(PackedVector2Array([Vector2(-0.1, 0), Vector2(0.1, 0), Vector2(0.1, 0.46), Vector2(0, 0.4), Vector2(-0.1, 0.46)]), _frame(Vector3(0, 0.75, 0.385), Vector3(0, -1, 0.26), Vector3(0, 0, 1)), 0.03, Color("e8c060"), Color("f0d890"), Color("b88430"))
	s.paint(T.UNLIT)
	for k: Array in [[0.12, 0.05], [0.2, 0.035], [0.28, 0.05]]:
		s.ball(Vector3(0, 0.75 - float(k[0]), 0.41 + float(k[0]) * 0.27), Vector3(k[1], 0.02, 0.012), Color("c02c34"), Color("c02c34"), 7, 4)
	s.paint(T.LIT)
	# The hood: a deep peak over a face of nothing.
	s.bone("head", "chest", Vector3(0, 1.3, 0))
	var c := Vector3(0, 1.62, 0.0)
	var r := Vector3(0.52, 0.48, 0.48)
	s.ball(c, r, robe.lightened(0.05), deep.lightened(0.05), 26, 14)
	var hole := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		hole.append(Vector2(cos(a) * 0.92 * (1.0 - 0.34 * maxf(sin(a), 0.0)), sin(a) * (0.98 if sin(a) > 0.0 else 0.74)))
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -4, hole, Color("1c1436"), Color("120c26"), 0.012, 4)
	s.paint(T.LIT)
	var brim := []
	for i in 25:
		var a := TAU * float(i) / 24.0
		var at := s._on(c, r, 0, -4, hole[i % 24] * 1.03, 0.015)
		brim.append((at[0] as Vector3) + Vector3(0, 0.02 * maxf(sin(a), 0.0), 0.02 + 0.1 * maxf(sin(a), 0.0)))
	s.tube(brim, [Vector2(0.04, 0.05)], [robe.lightened(0.1)], 7, Vector3.BACK)
	var trim := []
	for p: Vector3 in brim:
		trim.append(p + (p - c - Vector3(0, 0, 0.3)).normalized() * 0.022 + Vector3(0, 0, 0.036))
	s.tube(trim, [Vector2(0.018, 0.018)], [teal], 5, Vector3.BACK)
	_lamps(s, "head", c, r * 1.02, 27, -6, 0.165, Color("2cc4c4"), Color("b8fff0"), 0.42, 0.8)
	s.bone("sway_hood", "head", c + Vector3(0, 0.38, -0.14))
	_vine(s, [c + Vector3(0, 0.26, -0.08), c + Vector3(0, 0.54, -0.22), c + Vector3(0, 0.62, -0.46), c + Vector3(0, 0.44, -0.66)], [0.36, 0.2, 0.1, 0.012], [robe.lightened(0.05), robe, deep], 8, 12)
	# Sleeves, the sickle and the lantern.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.3, 1.14, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.4, -0.24, 0.2)
		s.tube([sh + Vector3(-side * 0.06, 0.04, 0), sh + Vector3(side * 0.08, 0.0, 0.03), sh.lerp(wrist, 0.55), wrist], [Vector2.ONE * 0.1, Vector2.ONE * 0.14, Vector2.ONE * 0.17, Vector2.ONE * 0.23], [robe, robe, robe, deep], 12, Vector3.BACK)
		s.tube([wrist - (wrist - sh).normalized() * 0.03, wrist + (wrist - sh).normalized() * 0.015], [Vector2.ONE * 0.225, Vector2.ONE * 0.24], [teal], 12, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist, Vector3(0.2, 0.16, 0.2), Color("1c1436"), Color("120c26"), 10, 6)
		var h := wrist + (wrist - sh).normalized() * 0.1
		s.ball(h, Vector3(0.115, 0.105, 0.12), Color("d8d0bc"), Color("a89c98"), 11, 7)
		for k in 3:
			s.limb([h + Vector3((float(k) - 1.0) * 0.055, 0.05, 0.08), h + Vector3((float(k) - 1.0) * 0.06, -0.04, 0.13)], [Vector2.ONE * 0.032], [Color("e0d8c4")], 6)
		if side < 0.0:
			_sickle(s, h + Vector3(0, 0, 0.05))
		else:
			_lantern(s, h + Vector3(0.0, -0.08, 0.06))


func _sickle(s: T, at: Vector3) -> void:
	var up := Vector3(-0.34, 0.86, 0.42).normalized()
	s.limb([at - up * 0.34, at + up * 0.7], [Vector2.ONE * 0.04, Vector2.ONE * 0.046], [Color("5a3448"), Color("8a5468")], 8)
	var fwd := (Vector3(0.62, 0, 0.8) - up * up.dot(Vector3(0.62, 0, 0.8))).normalized()
	var head := at + up * 0.7
	s.gloss(0.6)
	s.ball(head, Vector3(0.075, 0.075, 0.075), GOLD_HI, GOLD_LOW, 9, 6)
	var out := PackedVector2Array()
	for i in 10:
		var t := float(i) / 9.0
		var a := lerpf(-0.1, 2.35, t)
		out.append(Vector2(sin(a) * 0.66 - 0.02, cos(a) * 0.58 - 0.5))
	for i in range(8, -1, -1):
		var t := float(i) / 9.0
		var a := lerpf(-0.1, 2.35, t)
		var k := 1.0 - 0.36 * pow(1.0 - t, 0.5) * sin(PI * (0.3 + 0.7 * (1.0 - t))) - 0.1
		out.append(Vector2(sin(a) * 0.66 * k - 0.02, cos(a) * 0.58 * k - 0.5))
	# (The blade's plane holds the shaft; its edge looks down at the enemy.)
	var b := Basis(fwd, up, fwd.cross(up))
	s.plate(out, Transform3D(b, head + up * 0.03), 0.045, Color("a8f4ec"), Color("5cb8c8"), Color("e8fffa"))
	s.gloss(0.3)
	var butt := at - up * 0.36
	s.bone("sway_chain", "hand_r", butt)
	_chain(s, [butt, butt + Vector3(-0.08, -0.16, 0.05), butt + Vector3(-0.02, -0.34, 0.12), butt + Vector3(0.0, -0.44, 0.1)], 6, 0.05, Color("c0c4dc"), Color("6c6c94"))
	s.ball(butt + Vector3(0.0, -0.52, 0.1), Vector3(0.075, 0.1, 0.075), Color("b0b4d0"), Color("5c5c84"), 8, 6)
	s.gloss(0.0)
	s.bone("hand_r")


func _lantern(s: T, at: Vector3) -> void:
	s.bone("sway_lamp", "hand_l", at)
	s.gloss(0.5)
	_chain(s, [at, at + Vector3(0, -0.16, 0)], 2, 0.05, GOLD_HI, GOLD_LOW)
	var l := at + Vector3(0, -0.4, 0)
	_lathe(s, l, [[0.25, 0.012, GOLD_HI], [0.2, 0.04, GOLD], [0.17, 0.12, GOLD], [0.13, 0.2, GOLD_HI], [0.11, 0.18, GOLD_LOW]], 6)
	_lathe(s, l, [[-0.12, 0.16, GOLD_LOW], [-0.15, 0.19, GOLD_HI], [-0.18, 0.17, GOLD], [-0.24, 0.02, GOLD_LOW]], 6)
	for i in 6:
		var a := TAU * float(i) / 6.0
		s.tube([l + Vector3(cos(a) * 0.155, -0.13, sin(a) * 0.155), l + Vector3(cos(a) * 0.155, 0.12, sin(a) * 0.155)], [Vector2.ONE * 0.014], [GOLD], 4)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(l, Vector3(0.125, 0.13, 0.125), Color("d0fff4"), Color("3cd0c8"), 12, 8)
	s.paint(T.LIT)
	s.bone("hand_l")


func hungry_preta(s: T) -> void:
	s.rig = "biped"
	s.strike = "cast"
	s.rim = Color("d8ffe0")
	s.rim_amount = 0.45
	var skin := Color("8cb49c")
	var shade := Color("46747c")
	var rag := Color("b04434")
	var rag_low := Color("6c2434")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.17, 1.12, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.06, 0), hip + Vector3(side * 0.05, -0.46, 0.04), hip + Vector3(side * 0.05, -0.56, 0.05), hip + Vector3(side * 0.06, -1.0, 0.0)], [Vector2.ONE * 0.105, Vector2.ONE * 0.075, Vector2.ONE * 0.09, Vector2.ONE * 0.065], [skin, skin, skin.lightened(0.06), shade], 8)
		s.ball(hip + Vector3(side * 0.06, -1.05, 0.1), Vector3(0.115, 0.075, 0.2), skin, shade, 10, 6)
		for k in 3:
			s.ball(hip + Vector3(side * 0.06 + (float(k) - 1.0) * 0.07, -1.065, 0.29), Vector3(0.042, 0.045, 0.06), skin.lightened(0.05), shade, 7, 5)
	# The belly that is never filled.
	var bc := Vector3(0, 1.4, 0.1)
	var br := Vector3(0.44, 0.39, 0.43)
	s.ball(bc, br, skin.lightened(0.05), shade, 18, 9)
	s.line_on(bc, br, 0, -10, T.arc(0.09, 0.03), 0.016, shade.darkened(0.25))
	_robe(s, Vector3.ZERO, [[1.2, 0.36, 0.34, rag, 0.0], [1.08, 0.35, 0.32, rag, 0.03], [0.9, 0.39, 0.36, rag_low, 0.08]], 20, 5)
	for i in 10:
		var a := TAU * float(i) / 10.0
		s.tuft(Vector3(sin(a) * 0.37, 0.93, cos(a) * 0.34), Vector3(sin(a) * 0.14, -1, cos(a) * 0.14), Vector3.ZERO, 0.2 if i % 3 == 0 else 0.13, Vector2(0.03, 0.09), rag_low, rag_low.darkened(0.15), Vector3(cos(a), 0, -sin(a)), 3, 6)
	s.ring(Vector3(0, 1.17, 0.02), Vector3(0, 1, 0.1), 0.365, 0.038, Color("d8a848"), Color("8c5c2c"), 17, 5, 0.95)
	s.bone("chest", "body", Vector3(0, 1.58, 0))
	var tc := Vector3(0, 1.86, 0)
	var tr := Vector3(0.24, 0.32, 0.18)
	s.ball(tc, tr, skin, shade.lerp(skin, 0.4), 15, 9)
	for i in 3:
		for side: float in [-1.0, 1.0]:
			s.line_on(tc, tr, side * 40, 14 - i * 22, PackedVector2Array([Vector2(-0.46 * side, 0.1), Vector2(-0.2 * side, 0.06), Vector2(0.1 * side, 0.0), Vector2(0.5 * side, -0.12)]), 0.034, skin.lightened(0.16))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.27, 2.04, 0)
		s.bone("arm_" + tag, "chest", sh)
		var elbow := sh + Vector3(side * 0.24, -0.46, 0.02)
		var wrist := sh + Vector3(side * 0.3, -0.92, 0.22)
		s.limb([sh + Vector3(-side * 0.06, 0, 0), sh + Vector3(side * 0.07, -0.04, 0), elbow, elbow + Vector3(side * 0.01, -0.06, 0.02), wrist], [Vector2.ONE * 0.07, Vector2.ONE * 0.08, Vector2.ONE * 0.05, Vector2.ONE * 0.066, Vector2.ONE * 0.046], [skin, skin, skin, skin, shade.lerp(skin, 0.5)], 8, Vector3.BACK)
		# Hands as broad as palm fans, asking.
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var h := wrist + Vector3(side * 0.03, -0.17, 0.06)
		s.ball(h, Vector3(0.2, 0.21, 0.09), skin.lightened(0.05), shade.lerp(skin, 0.5), 10, 6)
		for k in 4:
			var a := (float(k) - 1.5) * 0.3
			var root := h + Vector3(sin(a) * 0.19, -cos(a) * 0.15, 0.01)
			_twig(s, [root, root + Vector3(sin(a) * 0.13, -0.15, 0.03), root + Vector3(sin(a) * 0.18, -0.32, 0.12)], 0.054, 0.044, skin.lightened(0.04), skin.lerp(shade, 0.35), 7, 3)
		_twig(s, [h + Vector3(-side * 0.13, 0.03, 0.02), h + Vector3(-side * 0.24, -0.04, 0.07), h + Vector3(-side * 0.26, -0.14, 0.12)], 0.045, 0.036, skin.lightened(0.04), skin.lerp(shade, 0.35), 7, 3)
	# A neck like a stalk, a great sad head.
	s.bone("neck", "chest", Vector3(0, 2.12, 0))
	_vine(s, [Vector3(0, 2.06, 0), Vector3(0, 2.26, -0.02), Vector3(0, 2.46, 0.05)], [0.11, 0.062, 0.085], [skin.lerp(shade, 0.4), skin.lerp(shade, 0.6), skin], 6, 10)
	s.bone("head", "neck", Vector3(0, 2.46, 0.04))
	var c := Vector3(0, 2.76, 0.07)
	var r := Vector3(0.42, 0.4, 0.38)
	var first := s.tris()
	var rings := []
	for k: Array in [[0.42, 0.01], [0.39, 0.16], [0.3, 0.3], [0.16, 0.4], [0.0, 0.43], [-0.14, 0.39], [-0.26, 0.29], [-0.35, 0.18], [-0.4, 0.09], [-0.41, 0.01]]:
		rings.append({"c": c + Vector3(0, k[0], maxf(-float(k[0]), 0.0) * 0.18), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.92), "col": shade.lerp(skin.lightened(0.08), smoothstep(-0.45, 0.2, float(k[0])))})
	s.loft(rings, 26)
	s.cling(first)
	s.patch(c, r, -27, -3, T.circle(0.47, 0.5, 16), shade.lerp(skin, 0.35), shade, 0.004, 2)
	s.patch(c, r, 27, -3, T.circle(0.47, 0.5, 16), shade.lerp(skin, 0.35), shade, 0.004, 2)
	s.eyes("head", c, r, 27, -3, 0.165, Color("1a5a6c"), Color("8cf4e4"), "cute", shade)
	for side: float in [-1.0, 1.0]:
		# Brows that beg.
		s.line_on(c, r, side * 26, 26, PackedVector2Array([Vector2(-0.24 * side, 0.12), Vector2(-0.04 * side, 0.06), Vector2(0.2 * side, -0.08)]), 0.032, Color("3c4850"))
	s.cheeks(c, r, 42, -25, 0.09, Color("d88c98"))
	# The mouth: a bud with a hole no wider than a needle's.
	var lips := s._on(c, r, 0, -36, Vector2.ZERO, 0.004)
	s.ring(lips[0], lips[1], 0.036, 0.021, Color("e8a0a0"), Color("b06078"), 12, 5)
	s.paint(T.UNLIT)
	s.ball(lips[0], Vector3.ONE * 0.026, Color("30182c"), Color("30182c"), 8, 5)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		var at := s._on(c, r, side * 33, -27, Vector2.ZERO, 0.012)
		s.tuft((at[0] as Vector3) - Vector3(0, 0.06, 0), Vector3.UP, Vector3.ZERO, 0.17, Vector2(0.036, 0.036), Color("58e8e0"), Color("e8fffc"), Vector3.RIGHT, 4, 6)
	s.paint(T.LIT)
	s.cling()
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.4, 0.02, -0.03))
		s.ball(c + Vector3(side * 0.44, -0.02, -0.03), Vector3(0.07, 0.13, 0.05), skin.lightened(0.05), shade, 8, 6)
		s.ball(c + Vector3(side * 0.46, -0.17, -0.02), Vector3(0.045, 0.1, 0.04), skin, shade, 8, 5)
		s.ring(c + Vector3(side * 0.46, -0.27, -0.02), Vector3(1, 0, 0.3), 0.045, 0.014, GOLD_HI, GOLD_LOW, 10, 5)
	# A soul light at his throat, an empty bowl at his hip.
	s.bone("chest")
	_vine(s, [Vector3(-0.2, 2.1, 0.08), Vector3(-0.1, 1.98, 0.19), Vector3(0, 1.94, 0.21), Vector3(0.1, 1.98, 0.19), Vector3(0.2, 2.1, 0.08)], [0.016], [Color("8c5c2c")], 8, 5, 1.0, Vector3.UP)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.89, 0.22), Vector3(0.05, 0.065, 0.04), Color("d8fff4"), Color("38ccc4"), 8, 5)
	s.paint(T.LIT)
	s.bone("sway_bowl", "body", Vector3(-0.36, 1.18, 0.16))
	_lathe(s, Vector3(-0.46, 0.94, 0.2), [[-0.1, 0.02, Color("7a4430")], [-0.09, 0.08, Color("7a4430")], [0.0, 0.17, Color("b8683c")], [0.08, 0.19, Color("dc9450")], [0.085, 0.16, Color("8a4c34")], [0.0, 0.1, Color("4a2430")], [-0.03, 0.01, Color("4a2430")]], 14)
	for q: float in [-1.0, 1.0]:
		s.tube([Vector3(-0.35, 1.18, 0.17), Vector3(-0.46 + q * 0.17, 1.02, 0.2)], [Vector2.ONE * 0.012], [Color("d8a848")], 4)
	# A few poor hairs in a knot.
	s.bone("sway_hair", "head", c + Vector3(0, 0.38, -0.04))
	var ink := Color("3c4058")
	s.ball(c + Vector3(0, 0.44, -0.05), Vector3(0.1, 0.09, 0.1), ink.lightened(0.15), ink, 8, 6)
	s.ring(c + Vector3(0, 0.5, -0.09), Vector3(0, 1, -0.5), 0.07, 0.03, Color("e0584c"), Color("98303c"), 10, 5)
	for i in 3:
		var t := float(i) - 1.0
		_lock(s, [c + Vector3(t * 0.02, 0.47, -0.08), c + Vector3(t * 0.08, 0.68, -0.18), c + Vector3(t * 0.17, 0.56, -0.42), c + Vector3(t * 0.21, 0.2, -0.52), c + Vector3(t * 0.24, -0.16 - 0.14 * (1.0 - absf(t)), -0.46)], 0.15, 0.075, ink.lightened(0.1), ink.lightened(0.24), Vector3.RIGHT, 8, 7)


## The shared eye with fewer triangles, for the third pair and the fifth.
func _eye_small(s: T, c: Vector3, n: Vector3, size: float, iris: Color, low: Color, wide: float, sides: int) -> void:
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x).normalized()
	var b := size * 0.3
	var lash := Color("1a1220")
	s.dome(c, n, y, size * wide * 1.1, size * 1.08, b, lash, lash, sides, 2)
	s.dome(c + n * size * 0.05 - y * size * 0.04, n, y, size * wide * 0.96, size * 0.96, b, iris.darkened(0.45), low, sides, 2)
	s.dome(c + n * size * 0.1 + y * size * 0.06, n, y, size * wide * 0.5, size * 0.56, b * 0.95, lash, iris.darkened(0.35), 10, 2)
	s.dome(c + n * size * 0.2 + y * size * 0.42 + x * size * wide * 0.3, n, y, size * wide * 0.36, size * 0.34, b * 0.7, Color.WHITE, Color.WHITE, 8, 1)
	s.dome(c + n * size * 0.2 - y * size * 0.46 - x * size * wide * 0.3, n, y, size * wide * 0.17, size * 0.16, b * 0.6, Color.WHITE, Color.WHITE, 6, 1)


## One head of the hound, sculpted about the origin (its skull's middle), looking +Z.
func _hound_head(s: T, bone: String, eye_bone: String, jaw_bone: String, xf: Transform3D, red: Color, deep: Color, cream: Color, ink: Color, lead: bool) -> void:
	s.bone(bone)
	var v0 := s.verts.size()
	var c := Vector3.ZERO
	var r := Vector3(0.37, 0.33, 0.33)
	s.ball(c, r, red.lightened(0.05), deep, 18 if lead else 15, 9)
	s.ball(Vector3(0, -0.09, 0.32), Vector3(0.195, 0.13, 0.26), cream, cream.darkened(0.12), 12, 7)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, -0.02, 0.56), Vector3(0.075, 0.055, 0.045), ink.lightened(0.2), ink, 8, 5)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 24, 34, T.circle(0.13, 0.1, 10), Color("ffc84a"), Color("ff9a30"), 0.012, 1)
		# Fangs of flame.
		s.paint(T.GLOW)
		s.spike(Vector3(side * 0.12, -0.12, 0.47), Vector3(side * 0.12, -1, 0.12), Vector3(0, 0, 0.05), 0.21, 0.05, Color("ff7a1c"), Color("fff0a0"), 3, 6)
		s.paint(T.LIT)
		var ear := _frame(Vector3(side * 0.22, 0.22, -0.04), Vector3(side * 0.42, 1, -0.12), Vector3(side * 0.25, 0, 1))
		s.plate(T.leaf(0.46, 0.13, 5), ear, 0.07, ink, red, ink, 0.02)
		s.plate(T.leaf(0.32, 0.07, 5), ear.translated_local(Vector3(0, 0.03, 0.045)), 0.02, Color("ff9a4a"), Color("d8503a"), Color("d8503a"))
	if jaw_bone != "":
		s.bone(jaw_bone, bone, xf * Vector3(0, -0.14, 0.12))
	s.ball(Vector3(0, -0.2, 0.27), Vector3(0.155, 0.075, 0.23), cream.darkened(0.1), cream.darkened(0.25), 10, 5)
	s.paint(T.UNLIT)
	if lead:
		s.ball(Vector3(0, -0.165, 0.3), Vector3(0.13, 0.045, 0.2), Color("c23850"), Color("6a1428"), 9, 4)
	s.paint(T.LIT)
	s.bone(eye_bone, bone, xf * Vector3(0, 0.05, 0.3))
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, r, 30.0 * side, 9.0)
		var p: Vector3 = at[0] - at[1] * 0.014
		s.paint(T.UNLIT, 0.0)
		_eye_small(s, p, at[1], 0.12, Color("a83208"), Color("ffd23c"), 0.84, 16 if lead else 12)
		s.paint(T.LIT, 0.0)
		s._lid(p, at[1], 0.12, 0.84, side, "angry", deep.darkened(0.15))
	s.bone(bone)
	_move(s, v0, xf)


func hell_hound(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("ffb870")
	s.rim_amount = 0.5
	var red := Color("c4453a")
	var deep := Color("7c2438")
	var cream := Color("ecc48c")
	var ink := Color("3a2234")
	s.ball(Vector3(0, 0.72, -0.32), Vector3(0.36, 0.34, 0.46), red, deep, 13, 8)
	s.ball(Vector3(0, 0.76, 0.1), Vector3(0.44, 0.42, 0.38), red, deep, 13, 8)
	s.ball(Vector3(0, 0.7, 0.24), Vector3(0.3, 0.32, 0.28), cream, cream.darkened(0.2), 10, 5)
	# Embers in the coat.
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[70, 26, -0.26], [96, 8, -0.32], [118, 30, -0.36]]:
			s.patch(Vector3(0, 0.72, -0.32), Vector3(0.36, 0.34, 0.46), side * float(k[0]), k[1], PackedVector2Array([Vector2(-0.05, 0.2), Vector2(0.05, 0.12), Vector2(0.02, -0.02), Vector2(0.07, -0.16), Vector2(-0.05, -0.04), Vector2(-0.02, 0.08)]), Color("ffd040"), Color("ff7a24"), 0.012, 1)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for fore: bool in [true, false]:
			var hip := Vector3(side * 0.27, 0.58, 0.18) if fore else Vector3(side * 0.24, 0.6, -0.56)
			s.bone(("leg_f" if fore else "leg_b") + tag, "body", hip)
			if not fore:
				s.ball(hip + Vector3(side * 0.04, 0.0, 0.0), Vector3(0.17, 0.24, 0.22), red, deep, 9, 5)
			s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.03, -0.24, -0.02), hip + Vector3(side * 0.03, -0.45, 0.02)], [Vector2.ONE * 0.15, Vector2.ONE * 0.12, Vector2.ONE * 0.115], [red, deep, ink], 7)
			s.ball(hip + Vector3(side * 0.03, -0.49 - (0.0 if fore else 0.02), 0.08), Vector3(0.14, 0.09, 0.18), ink.lightened(0.12), ink, 9, 5)
			for k in 3:
				s.spike(hip + Vector3(side * 0.03 + (float(k) - 1.0) * 0.075, -0.51, 0.21), Vector3((float(k) - 1.0) * 0.2, -0.15, 1), Vector3(0, -0.25, 0), 0.1, 0.034, cream, Color("fff4dc"), 2, 5)
	_bend(s, ["tail", "tail2"], "body", [Vector3(0, 0.84, -0.68), Vector3(0, 1.0, -0.92), Vector3(0.03, 1.2, -1.0)], [0.12, 0.095, 0.08], [red, deep, ink], 5, 9)
	s.bone("tail2")
	_flame(s, Vector3(0.03, 1.18, -1.0), 0.36, FIRE, 5, Vector3(0, 0, -0.2), 5)
	# Three heads on one stout neck, the leader in the middle.
	s.bone("neck", "body", Vector3(0, 0.88, 0.14))
	s.ball(Vector3(0, 0.98, 0.16), Vector3(0.44, 0.3, 0.3), red, deep, 11, 6)
	for i in 7:
		var a := deg_to_rad(-75.0 + 25.0 * float(i))
		s.gloss(0.5)
		s.spike(Vector3(sin(a) * 0.42, 0.82, 0.12 + cos(a) * 0.36), Vector3(sin(a), -0.15, cos(a)), Vector3.ZERO, 0.14, 0.05, Color("d8d4e4"), Color("ffffff"), 2, 6)
	s.ring(Vector3(0, 0.84, 0.12), Vector3(0, 1, 0.25), 0.41, 0.055, Color("5a4a6c"), Color("2e2440"), 15, 4, 0.86)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		_hound_head(s, "neck", "eyes2", "", Transform3D(Basis(Vector3.UP, side * 0.62).rotated(Vector3.BACK, -side * 0.16).scaled(Vector3.ONE * 0.8), Vector3(side * 0.5, 1.06, 0.26)), red, deep, cream, ink, false)
	s.bone("head", "neck", Vector3(0, 1.14, 0.2))
	s.ball(Vector3(0, 1.1, 0.2), Vector3(0.24, 0.24, 0.22), red, deep, 9, 4)
	_hound_head(s, "head", "eyes", "jaw", Transform3D(Basis(), Vector3(0, 1.4, 0.36)), red, deep, cream, ink, true)
	s.bone("sway_mane", "neck", Vector3(0, 1.1, -0.04))
	s.paint(T.GLOW)
	for i in 9:
		var t := float(i)
		var a := deg_to_rad(-100.0 + 25.0 * t)
		s.tuft(Vector3(sin(a) * 0.34, 1.02 + cos(a) * 0.22, -0.02), Vector3(sin(a) * 0.9, cos(a) * 0.8 + 0.25, -0.75), Vector3(0, 0.35, -0.1), 0.42 if i % 2 == 0 else 0.33, Vector2(0.11, 0.11), FIRE[0], FIRE[1], Vector3.RIGHT, 4, 6)
	for i in 3:
		s.tuft(Vector3(0, 1.06 - 0.03 * i, -0.2 - 0.2 * i), Vector3(0, 0.8, -0.8), Vector3(0, 0.3, 0), 0.3 - 0.05 * i, Vector2(0.09, 0.09), FIRE[0], FIRE[1], Vector3.RIGHT, 4, 6)
	s.paint(T.LIT)


func bone_warden(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ffd8a0")
	var bone := Color("dccdb0")
	var bone_low := Color("a08a86")
	var iron := Color("7078a0")
	var iron_low := Color("3c3c64")
	var rag := Color("b0343c")
	var rag_low := Color("681c38")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.19, 0.62, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.02, -0.28, 0.02), hip + Vector3(side * 0.03, -0.42, 0.0)], [Vector2.ONE * 0.1, Vector2.ONE * 0.075, Vector2.ONE * 0.09], [bone, bone, bone_low], 7)
		s.gloss(0.45)
		_lathe(s, hip + Vector3(side * 0.03, -0.62, 0.0), [[0.0, 0.17, iron_low], [0.1, 0.165, iron], [0.26, 0.135, iron], [0.3, 0.17, iron.lightened(0.25)], [0.34, 0.15, iron_low], [0.32, 0.05, iron_low]], 14)
		s.ball(hip + Vector3(side * 0.04, -0.54, 0.12), Vector3(0.16, 0.1, 0.21), iron, iron_low, 9, 5)
		s.spike(hip + Vector3(side * 0.04, -0.53, 0.28), Vector3(0, 0.5, 1), Vector3(0, 0.6, 0), 0.16, 0.06, iron, Color("d8dcf0"), 3, 6)
		s.gloss(0.0)
	_robe(s, Vector3.ZERO, [[0.78, 0.3, 0.25, rag, 0.0], [0.64, 0.34, 0.29, rag, 0.03], [0.46, 0.4, 0.35, rag_low, 0.08]], 24, 6)
	for i in 10:
		var a := TAU * float(i) / 10.0
		s.tuft(Vector3(sin(a) * 0.38, 0.49, cos(a) * 0.33), Vector3(sin(a) * 0.2, -1, cos(a) * 0.2), Vector3.ZERO, 0.17 if i % 2 == 0 else 0.11, Vector2(0.03, 0.1), rag_low, rag_low.darkened(0.15), Vector3(cos(a), 0, -sin(a)), 3, 5)
	s.gloss(0.4)
	s.ring(Vector3(0, 0.78, 0), Vector3.UP, 0.31, 0.05, Color("8a5a3c"), Color("4c2c2c"), 15, 4, 0.86)
	s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.8, 0))
	# Ribs: a hollow barrel of bone about a dark heart with one ember.
	s.limb([Vector3(0, 0.74, -0.06), Vector3(0, 1.3, -0.06)], [Vector2.ONE * 0.075], [bone_low], 5)
	s.ball(Vector3(0, 1.08, 0.0), Vector3(0.25, 0.23, 0.18), Color("3c2444"), Color("281838"), 10, 5)
	for i in 4:
		var y := 1.24 - 0.1 * i
		var w: float = [0.27, 0.32, 0.31, 0.26][i]
		s.ring(Vector3(0, y, 0.0), Vector3(0, 1, 0.12), w, 0.038, bone.lightened(0.05), bone_low, 15, 4, 0.8)
	s.limb([Vector3(0, 1.28, 0.24), Vector3(0, 0.98, 0.29)], [Vector2.ONE * 0.06, Vector2.ONE * 0.045], [bone.lightened(0.06), bone], 5)
	# The chain of his office, locked over the breast.
	s.gloss(0.5)
	_chain(s, [Vector3(0.3, 1.32, 0.06), Vector3(0.22, 1.2, 0.27), Vector3(0.0, 1.02, 0.36), Vector3(-0.22, 0.88, 0.3), Vector3(-0.33, 0.8, 0.08)], 8, 0.064, iron.lightened(0.35), iron)
	_chain(s, [Vector3(0.3, 1.32, 0.0), Vector3(0.2, 1.2, -0.22), Vector3(0.0, 1.02, -0.32), Vector3(-0.22, 0.88, -0.28), Vector3(-0.33, 0.8, -0.04)], 5, 0.075, iron.lightened(0.35), iron)
	s.ball(Vector3(0.0, 0.98, 0.4), Vector3(0.115, 0.1, 0.055), GOLD_HI, GOLD_LOW, 9, 5)
	s.ring(Vector3(0.0, 1.07, 0.39), Vector3.BACK, 0.065, 0.022, iron.lightened(0.3), iron, 9, 4)
	s.gloss(0.0)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.99, 0.45), Vector3(0.026, 0.03, 0.012), Color("3a1c20"), Color("3a1c20"), 6, 4)
	s.ball(Vector3(0, 0.955, 0.45), Vector3(0.013, 0.03, 0.012), Color("3a1c20"), Color("3a1c20"), 6, 4)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 1.26, 0)
		s.bone("arm_" + tag, "chest", sh)
		var elbow := sh + Vector3(side * 0.14, -0.26, 0.02)
		var wrist := sh + Vector3(side * 0.17, -0.48, 0.18)
		s.limb([sh + Vector3(-side * 0.06, 0.02, 0), sh + Vector3(side * 0.02, 0, 0), elbow, wrist], [Vector2.ONE * 0.085, Vector2.ONE * 0.09, Vector2.ONE * 0.06, Vector2.ONE * 0.065], [bone, bone, bone, bone_low], 7, Vector3.BACK)
		s.ball(elbow, Vector3.ONE * 0.085, bone.lightened(0.05), bone_low, 7, 4)
		s.gloss(0.45)
		s.ball(sh + Vector3(side * 0.04, 0.05, 0), Vector3(0.18, 0.13, 0.18), iron.lightened(0.15), iron_low, 10, 5)
		s.ring(sh + Vector3(side * 0.05, 0.0, 0), Vector3(side * 0.4, 1, 0), 0.175, 0.026, GOLD_HI, GOLD_LOW, 10, 4)
		s.spike(sh + Vector3(side * 0.07, 0.14, 0), Vector3(side * 0.45, 1, 0), Vector3.ZERO, 0.17, 0.05, iron, Color("e0e4f4"), 2, 6)
		# Broken shackles: he was a prisoner himself.
		s.tube([elbow.lerp(wrist, 0.5), wrist], [Vector2.ONE * 0.105, Vector2.ONE * 0.11], [iron_low, iron.lightened(0.15)], 8, Vector3.BACK)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var h := wrist + Vector3(side * 0.01, -0.09, 0.05)
		s.ball(h, Vector3(0.1, 0.09, 0.1), bone, bone_low, 7, 5)
		for k in 3:
			_twig(s, [h + Vector3((float(k) - 1.0) * 0.06, 0.03, 0.06), h + Vector3((float(k) - 1.0) * 0.062, -0.06, 0.09), h + Vector3((float(k) - 1.0) * 0.05, -0.1, 0.03)], 0.036, 0.032, bone.lightened(0.05), bone_low, 6, 2)
		if side < 0.0:
			_great_key(s, h + Vector3(0, -0.02, 0.06))
		else:
			s.bone("sway_ball", "hand_l", h + Vector3(0, -0.08, 0.02))
			s.gloss(0.45)
			_chain(s, [h + Vector3(0, -0.06, 0.03), h + Vector3(0.02, -0.18, 0.05), h + Vector3(0.05, -0.32, 0.05)], 4, 0.055, iron.lightened(0.35), iron)
			var b := h + Vector3(0.06, -0.47, 0.05)
			s.ball(b, Vector3.ONE * 0.165, iron, iron_low, 10, 6)
			for q: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(0, -1, 0)]:
				s.spike(b + q * 0.14, q, Vector3.ZERO, 0.1, 0.045, iron.lightened(0.2), Color("e0e4f4"), 2, 6)
			s.gloss(0.0)
	# Keys at the belt.
	s.bone("sway_keys", "body", Vector3(0.24, 0.76, 0.2))
	s.gloss(0.5)
	s.ring(Vector3(0.25, 0.68, 0.27), Vector3(0.6, 0, 1), 0.085, 0.017, GOLD_HI, GOLD_LOW, 10, 4)
	for k: Array in [[-0.05, -0.1], [0.03, -0.14], [0.09, -0.08]]:
		var at := Vector3(0.25 + float(k[0]) * 0.8, 0.62, 0.29 - float(k[0]) * 0.4)
		s.tube([at, at + Vector3(float(k[0]) * 0.6, float(k[1]) * 1.3, 0.02)], [Vector2.ONE * 0.017], [GOLD_HI], 5)
		s.ball(at + Vector3(float(k[0]) * 0.6 + 0.02, float(k[1]) * 1.25, 0.02), Vector3(0.035, 0.022, 0.012), GOLD, GOLD_LOW, 6, 4)
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 1.36, 0.0))
	var c := Vector3(0, 1.7, 0.05)
	var r := Vector3(0.45, 0.4, 0.41)
	s.ball(c, r, bone.lightened(0.06), bone_low.lerp(bone, 0.5), 17, 10)
	s.ball(c + Vector3(0, -0.27, 0.14), Vector3(0.3, 0.17, 0.28), bone, bone_low.lerp(bone, 0.3), 10, 5)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 27, -2, T.circle(0.34, 0.36, 18), Color("3a1c3c"), Color("26102c"), 0.01, 2)
	s.patch(c, r, 0, -18, PackedVector2Array([Vector2(-0.09, -0.08), Vector2(0, -0.03), Vector2(0.09, -0.08), Vector2(0, 0.12)]), Color("3a1c3c"), Color("3a1c3c"), 0.012, 1)
	s.paint(T.LIT)
	_lamps(s, "head", c, r * 1.03, 27, -3, 0.095, Color("ff8a2c"), Color("fff0a0"), 0.0, 0.95)
	s.bone("jaw", "head", c + Vector3(0, -0.3, 0.04))
	s.ball(c + Vector3(0, -0.4, 0.15), Vector3(0.24, 0.1, 0.24), bone, bone_low, 10, 5)
	s.bone("head")
	for i in 5:
		var a := deg_to_rad(-44.0 + 22.0 * float(i))
		s.ball(c + Vector3(sin(a) * 0.25, -0.36, 0.16 + cos(a) * 0.245), Vector3(0.05, 0.062, 0.03), Color("f0e8d4"), Color("d0c0a8"), 6, 3)
	for side: float in [-1.0, 1.0]:
		s._lid(T.on_ball(c, r, 27 * side, 1)[0], T.on_ball(c, r, 27 * side, 1)[1], 0.155, 0.95, side, "angry", bone.lerp(bone_low, 0.25))
	# The gaoler's pointed iron cap.
	s.gloss(0.5)
	var k := c + Vector3(0, 0.2, -0.03)
	_lathe(s, k, [[-0.02, 0.44, iron_low], [0.0, 0.52, iron], [0.03, 0.53, iron.lightened(0.2)], [0.06, 0.42, iron], [0.16, 0.36, iron], [0.26, 0.23, iron.lightened(0.1)], [0.32, 0.1, iron], [0.34, 0.1, GOLD_HI], [0.38, 0.09, GOLD], [0.42, 0.04, GOLD_LOW], [0.62, 0.004, GOLD_HI]], 18)
	s.ring(k + Vector3(0, 0.08, 0), Vector3.UP, 0.415, 0.028, GOLD_HI, GOLD_LOW, 15, 4)
	s.gloss(0.0)
	s.bone("sway_plume", "head", k + Vector3(0, 0.4, 0))
	for i in 3:
		_lock(s, [k + Vector3(0, 0.38, 0), k + Vector3((float(i) - 1.0) * 0.14, 0.46, -0.2), k + Vector3((float(i) - 1.0) * 0.22, 0.26, -0.42), k + Vector3((float(i) - 1.0) * 0.26, 0.02, -0.5)], 0.075, 0.05, rag, rag.lightened(0.12), Vector3.RIGHT, 6, 6)


func _great_key(s: T, at: Vector3) -> void:
	var up := Vector3(-0.4, 0.85, 0.34).normalized()
	var x := (Vector3(-0.35, 0, 1) - up * up.dot(Vector3(-0.35, 0, 1))).normalized()
	s.gloss(0.55)
	s.limb([at - up * 0.16, at + up * 0.84], [Vector2.ONE * 0.05], [GOLD_LOW, GOLD], 7)
	s.ring(at - up * 0.33, x, 0.16, 0.046, GOLD_HI, GOLD_LOW, 10, 4)
	for q: float in [0.02, 0.88]:
		s.ring(at + up * (0.12 + q * 0.7), up, 0.06, 0.028, GOLD_HI, GOLD_LOW, 9, 4)
	var b := Basis(up, x.cross(up).normalized() * (1.0 if x.cross(up).x < 0.0 else -1.0), x)
	s.plate(PackedVector2Array([Vector2(0.0, 0), Vector2(0.0, 0.3), Vector2(0.1, 0.3), Vector2(0.1, 0.17), Vector2(0.16, 0.17), Vector2(0.16, 0.34), Vector2(0.27, 0.34), Vector2(0.27, 0)]), Transform3D(b, at + up * 0.52), 0.09, GOLD_HI, GOLD, GOLD_LOW)
	s.gloss(0.0)


func lava_spirit(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffd060")
	s.rim_amount = 0.55
	var copper := Color("b8683c")
	var copper_low := Color("6c3038")
	var hot := Color("ff9a2c")
	var mid := Color("ec5a24")
	var crust := Color("5c3848")
	var crust_low := Color("38202f")
	# The copper cauldron of the sinners, and what boils in it.
	s.gloss(0.5)
	_lathe(s, Vector3.ZERO, [[0.06, 0.02, copper_low], [0.07, 0.24, copper_low], [0.15, 0.44, copper_low.lerp(copper, 0.4)], [0.3, 0.6, copper], [0.46, 0.66, copper], [0.58, 0.63, copper], [0.62, 0.7, copper.lightened(0.25)], [0.68, 0.72, copper.lightened(0.35)], [0.71, 0.68, copper], [0.68, 0.58, copper_low]], 28)
	for i in 3:
		var a := TAU * (float(i) + 0.5) / 3.0
		s.limb([Vector3(sin(a) * 0.36, 0.16, cos(a) * 0.36), Vector3(sin(a) * 0.5, 0.02, cos(a) * 0.5), Vector3(sin(a) * 0.46, -0.06, cos(a) * 0.46)], [Vector2.ONE * 0.08, Vector2.ONE * 0.06, Vector2.ONE * 0.07], [copper, copper_low], 7)
	for i in 10:
		var a := TAU * (float(i) + 0.5) / 10.0
		s.ball(Vector3(sin(a) * 0.655, 0.52, cos(a) * 0.655), Vector3.ONE * 0.04, GOLD_HI, GOLD_LOW, 6, 4)
	for side: float in [-1.0, 1.0]:
		s.ring(Vector3(side * 0.74, 0.46, 0), Vector3(0, 0, 1), 0.12, 0.034, GOLD_HI, GOLD_LOW, 14, 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.66, 0), Vector3(0.62, 0.07, 0.62), Color("ffd040"), Color("ff7a1c"), 24, 5)
	for k: Array in [[0.5, 0.3, 0.09], [2.2, 0.42, 0.12], [3.6, 0.44, 0.08], [5.4, 0.45, 0.11]]:
		s.ball(Vector3(sin(k[0]) * float(k[1]) * 1.15, 0.72, cos(k[0]) * float(k[1]) * 1.15), Vector3.ONE * float(k[2]), Color("fff08c"), Color("ff9a28"), 9, 6)
	# Boiling over the rim.
	for k: Array in [[0.55, 0.36], [0.95, 0.2], [-0.35, 0.24], [2.6, 0.4], [3.9, 0.3], [-1.3, 0.3]]:
		var d := Vector3(sin(k[0]), 0, cos(k[0]))
		var l: float = k[1]
		_vine(s, [d * 0.56 + Vector3(0, 0.7, 0), d * 0.715 + Vector3(0, 0.71, 0), d * 0.72 + Vector3(0, 0.7 - l * 0.5, 0), d * 0.7 + Vector3(0, 0.7 - l, 0), d * 0.68 + Vector3(0, 0.66 - l, 0)], [0.07, 0.085, 0.06, 0.085, 0.01], [Color("ffc838"), Color("ff8a24"), Color("ff6a1c")], 7, 7, 1.0, d.cross(Vector3.UP))
	s.paint(T.LIT)
	# The spirit itself, risen to the waist.
	s.bone("chest", "body", Vector3(0, 0.7, 0))
	s.gloss(0.35)
	var c := Vector3(0, 1.3, 0.02)
	var r := Vector3(0.52, 0.46, 0.48)
	var skin := s.tris()
	var v0 := s.verts.size()
	_lathe(s, Vector3.ZERO, [[0.62, 0.5, Color("ffc030")], [0.72, 0.43, hot], [0.84, 0.4, hot], [0.96, 0.45, mid.lerp(hot, 0.7)], [1.1, 0.52, mid.lerp(hot, 0.5)], [1.26, 0.55, mid.lerp(hot, 0.3)], [1.42, 0.52, mid], [1.56, 0.43, mid], [1.68, 0.28, mid], [1.75, 0.1, mid], [1.76, 0.01, mid]], 26, 0.92)
	s.bone("head", "chest", Vector3(0, 0.98, 0))
	s.soften(v0, "chest", "head", Vector3(0, 0.76, 0), Vector3(0, 1.08, 0))
	s.gloss(0.0)
	s.cling(skin)
	s.eyes("head", c, r, 27, -3, 0.165, Color("d8481c"), Color("ffcc40"), "angry", crust)
	s.mouth(c, r, 0, -20, 0.25, 0.24, 4, Color("7a1410"), Color("ffc43a"))
	s.cling()
	# Its crust: a broken helm of black rock, molten in the seams.
	for k: Array in [[0, 58, 0.26, 0.2], [52, 44, 0.24, 0.2], [-52, 44, 0.24, 0.2], [100, 26, 0.26, 0.24], [-100, 26, 0.26, 0.24], [150, 34, 0.28, 0.24], [-150, 34, 0.28, 0.24], [180, 4, 0.26, 0.22], [124, -8, 0.2, 0.18], [-124, -8, 0.2, 0.18]]:
		var at := T.on_ball(Vector3(0, 1.27, 0), Vector3(0.53, 0.47, 0.49), k[0], k[1])
		var n: Vector3 = at[1]
		s.dome((at[0] as Vector3) - n * 0.02, n, Vector3.UP if absf(n.y) < 0.9 else Vector3.FORWARD, k[2], k[3], 0.11, crust.lightened(0.12), crust_low, 7, 2)
	for side: float in [-1.0, 1.0]:
		s.gloss(0.4)
		s.spike(Vector3(side * 0.36, 1.58, -0.02), Vector3(side * 0.9, 0.7, 0.0), Vector3(-side * 0.35, 0.75, 0.05), 0.42, 0.12, crust_low, Color("a87888"), 6, 7)
		s.gloss(0.0)
	s.bone("sway_flame", "head", Vector3(0, 1.68, -0.04))
	_flame(s, Vector3(0, 1.66, -0.06), 0.46, FIRE, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.44, 1.02, 0.08)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.36, -0.06, 0.28)
		s.limb([sh, sh + Vector3(side * 0.2, -0.12, 0.08), wrist], [Vector2.ONE * 0.12, Vector2.ONE * 0.1, Vector2.ONE * 0.11], [mid, hot, Color("ffc030")], 9, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.06, 0.02, 0.07), Vector3(0.18, 0.17, 0.18), crust.lightened(0.1), crust_low, 8, 6)
		s.paint(T.GLOW)
		s.ring(wrist + Vector3(side * 0.06, 0.02, 0.07), Vector3(side * 0.5, 0.7, 0.4), 0.172, 0.022, Color("ffc83a"), Color("ff7a1c"), 14, 4)
		s.paint(T.LIT)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.06 + (float(k) - 1.0) * 0.1, -0.02, 0.23), Vector3(0.062, 0.07, 0.06), crust.lightened(0.18), crust_low, 6, 5)


func soul_wisp(s: T) -> void:
	s.rig = "float"
	s.rim = Color("e8fff8")
	s.rim_amount = 0.6
	var top := Color("8cdcd4")
	var low := Color("3c98b8")
	var c := Vector3(0, 0.86, 0)
	var r := Vector3(0.5, 0.46, 0.46)
	s.gloss(0.45)
	_bend(s, ["tail", "tail2"], "body", [Vector3(0, 0.66, 0), Vector3(0, 0.36, 0.0), Vector3(-0.04, 0.02, 0.04), Vector3(0.06, -0.28, 0.02), Vector3(0.3, -0.36, 0.0), Vector3(0.44, -0.22, 0.02), Vector3(0.36, -0.1, 0.04)], [0.44, 0.36, 0.26, 0.17, 0.11, 0.06, 0.012], [top.lerp(low, 0.35), low, low.darkened(0.1), low, SOUL[1]], 13, 16)
	s.bone("head", "body", Vector3(0, 0.56, 0))
	s.ball(c, r, top.lightened(0.06), top.lerp(low, 0.4), 26, 14)
	s.gloss(0.0)
	s.eyes("head", c, r, 27, -2, 0.16, Color("1c4a78"), Color("8cf8f0"), "cute", low)
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, side * 27, 24, PackedVector2Array([Vector2(-0.18 * side, 0.1), Vector2(0.0, 0.05), Vector2(0.17 * side, -0.06)]), 0.026, Color("20607c"))
		s.paint(T.GLOW)
		var at := T.on_ball(c, r, side * 36, -24)
		s.tuft((at[0] as Vector3) - Vector3(0, 0.05, -0.01), Vector3.UP, Vector3.ZERO, 0.16, Vector2(0.036, 0.036), Color("70f0f0"), Color("f0ffff"), Vector3.RIGHT, 4, 6)
		s.paint(T.LIT)
	s.cheeks(c, r, 48, -18, 0.09, Color("f4a0b4"))
	s.line_on(c, r, 0, -21, PackedVector2Array([Vector2(-0.13, -0.03), Vector2(-0.065, 0.03), Vector2(0, -0.02), Vector2(0.065, 0.03), Vector2(0.13, -0.03)]), 0.018, Color("1c4a68"))
	# Its flame of hair.
	s.bone("sway_flame", "head", c + Vector3(0, 0.36, -0.04))
	_vine(s, [c + Vector3(0, 0.3, -0.02), c + Vector3(-0.05, 0.56, -0.06), c + Vector3(0.05, 0.78, -0.12), c + Vector3(0.2, 0.86, -0.12)], [0.3, 0.19, 0.09, 0.01], [top.lightened(0.06), SOUL[1].lerp(top, 0.4), SOUL[3]], 8, 12)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.34, 0.24, -0.06), Vector3(side * 0.7, 0.8, -0.1), Vector3(-side * 0.2, 0.4, 0), 0.34, Vector2(0.1, 0.1), SOUL[2], SOUL[3], Vector3.BACK, 5, 7)
	s.paint(T.LIT)
	# The cangue of the condemned, its writ, and the chain it dragged off.
	s.bone("body")
	var wood := Color("a8683c")
	var board := _frame(Vector3(0, 0.47, 0.03), Vector3(0, 0.12, -1), Vector3(0, 1, 0.12))
	s.plate(PackedVector2Array([Vector2(-0.6, -0.46), Vector2(0.6, -0.46), Vector2(0.64, -0.4), Vector2(0.64, 0.4), Vector2(0.6, 0.46), Vector2(-0.6, 0.46), Vector2(-0.64, 0.4), Vector2(-0.64, -0.4)]), board, 0.11, wood.lightened(0.12), wood, wood.darkened(0.25))
	s.gloss(0.45)
	for side: float in [-1.0, 1.0]:
		s.tube([board * Vector3(side * 0.42, -0.465, 0.062), board * Vector3(side * 0.42, 0.465, 0.062)], [Vector2(0.012, 0.045)], [Color("8088a8")], 5, board.basis.x)
		s.tube([board * Vector3(side * 0.42, -0.475, 0.06), board * Vector3(side * 0.42, -0.475, -0.06)], [Vector2(0.045, 0.014)], [Color("8088a8")], 5, Vector3.BACK)
	s.gloss(0.0)
	s.plate(PackedVector2Array([Vector2(-0.12, 0), Vector2(0.12, 0), Vector2(0.12, 0.36), Vector2(0, 0.31), Vector2(-0.12, 0.36)]), _frame(board * Vector3(0, -0.475, 0.04), Vector3(0, -1, 0.1), Vector3(0, 0, 1)), 0.025, Color("ecc868"), Color("f4dc94"), Color("b88838"))
	s.paint(T.UNLIT)
	for k: Array in [[0.09, 0.06], [0.16, 0.04], [0.23, 0.06]]:
		s.ball(board * Vector3(0, -0.475, 0.04) + Vector3(0, -float(k[0]), float(k[0]) * 0.1 + 0.018), Vector3(k[1], 0.018, 0.01), Color("c42c38"), Color("c42c38"), 7, 4)
	s.paint(T.LIT, 0.45)
	for side: float in [-1.0, 1.0]:
		var at := board * Vector3(side * 0.56, -0.2, -0.05)
		s.bone("sway_c" + ("l" if side > 0.0 else "r"), "body", at)
		_chain(s, [at, at + Vector3(side * 0.03, -0.15, 0.02), at + Vector3(side * 0.02, -0.3, 0.0)], 3 if side > 0.0 else 4, 0.055, Color("a8b0d0"), Color("5c6088"))
	# Little ghost hands that beg from under the board.
	s.gloss(0.4)
	for side: float in [-1.0, 1.0]:
		s.bone("arm_" + ("l" if side > 0.0 else "r"), "body", Vector3(side * 0.36, 0.4, 0.4))
		s.limb([Vector3(side * 0.3, 0.38, 0.28), Vector3(side * 0.36, 0.28, 0.46), Vector3(side * 0.38, 0.22, 0.56)], [Vector2.ONE * 0.06, Vector2.ONE * 0.07, Vector2.ONE * 0.085], [low, top, top.lightened(0.15)], 8)
		s.ball(Vector3(side * 0.31, 0.25, 0.58), Vector3(0.035, 0.05, 0.035), top.lightened(0.15), top, 6, 4)
	s.gloss(0.0)
	s.bone("body")


## A greaved leg with an up-curled Thai shoe.
func _guard_leg(s: T, side: float, hip: Vector3, w: float, cloth: Color, cloth_low: Color, metal: Color, metal_low: Color) -> void:
	s.bone("leg_" + ("l" if side > 0.0 else "r"), "body", hip)
	var foot := Vector3(hip.x + side * 0.04, 0, 0)
	s.limb([hip + Vector3(0, 0.05, 0), Vector3(foot.x, hip.y * 0.62, 0.02), Vector3(foot.x, hip.y * 0.45, 0.0)], [Vector2.ONE * w, Vector2.ONE * w * 0.95, Vector2.ONE * w * 0.75], [cloth, cloth_low], 7)
	s.gloss(0.5)
	_lathe(s, foot, [[0.05, w * 0.86, metal_low], [hip.y * 0.2, w * 0.86, metal], [hip.y * 0.46, w * 1.02, metal], [hip.y * 0.52, w * 1.14, metal.lightened(0.25)], [hip.y * 0.56, w * 0.9, metal_low]], 14)
	s.plate(_kanok(hip.y * 0.36, w * 0.4, 0.0, 4), _frame(foot + Vector3(0, hip.y * 0.42, w * 0.92), Vector3(0, 1, 0.12), Vector3.BACK), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.03)
	s.ball(foot + Vector3(0, 0.08, w * 0.6), Vector3(w * 1.0, 0.09, w * 1.45), metal, metal_low, 9, 5)
	_vine(s, [foot + Vector3(0, 0.07, w * 1.5), foot + Vector3(0, 0.1, w * 2.25), foot + Vector3(0, 0.2, w * 2.4), foot + Vector3(0, 0.26, w * 2.15)], [w * 0.5, w * 0.34, w * 0.2, 0.004], [metal_low.lerp(metal, 0.5), GOLD, GOLD_HI], 6, 7)
	s.gloss(0.0)


## Flame-tipped shoulder boards (อินทรธนู).
func _guard_shoulder(s: T, side: float, sh: Vector3, size: float, metal: Color, metal_low: Color) -> void:
	s.gloss(0.5)
	s.ball(sh + Vector3(side * size * 0.1, size * 0.2, 0), Vector3(size * 0.75, size * 0.55, size * 0.75), metal, metal_low, 10, 5)
	s.ring(sh + Vector3(side * size * 0.12, size * 0.08, 0), Vector3(side * 0.4, 1, 0), size * 0.74, size * 0.1, GOLD_HI, GOLD_LOW, 12, 4)
	for k in 3:
		var z := (float(k) - 1.0) * size * 0.42
		s.spike(sh + Vector3(side * size * 0.45, size * 0.36, z), Vector3(side, 0.35, z * 0.8), Vector3(-side * 0.25, 0.65, 0), size * (1.0 if k == 1 else 0.75), size * 0.19, GOLD, GOLD_HI, 3, 6)
	s.gloss(0.0)


func ox_guard(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ffd8a0")
	var fur := Color("b87a4c")
	var fur_low := Color("7a4438")
	var cream := Color("e8cca0")
	var lac := Color("b83038")
	var lac_low := Color("6c1a34")
	var horn := Color("e8dcc0")
	for side: float in [-1.0, 1.0]:
		_guard_leg(s, side, Vector3(side * 0.27, 0.52, 0), 0.175, Color("4a3a6c"), Color("342850"), lac, lac_low)
	# A barrel of a body under lacquered lames.
	_robe(s, Vector3.ZERO, [[0.74, 0.52, 0.45, Color("4a3a6c"), 0.0], [0.5, 0.56, 0.49, Color("4a3a6c"), 0.04], [0.34, 0.6, 0.53, Color("342850"), 0.07]], 24, 6)
	s.bone("chest", "body", Vector3(0, 0.66, 0))
	var tc := Vector3(0, 1.0, 0)
	var tr := Vector3(0.6, 0.5, 0.48)
	s.ball(tc, tr, fur, fur_low, 16, 9)
	s.gloss(0.4)
	s.ball(tc + Vector3(0, -0.02, 0.015), Vector3(0.625, 0.4, 0.505), lac, lac_low, 16, 8)
	for i in 3:
		var y: float = [1.12, 0.98, 0.84][i]
		var k := sqrt(1.0 - pow((y - 0.98) / 0.4, 2.0))
		s.ring(Vector3(0, y, 0.015), Vector3.UP, 0.625 * k, 0.026, GOLD_HI, GOLD_LOW, 20, 4, 0.81)
	# The mirror that guards the heart.
	s.dome(Vector3(0, 0.96, 0.505), Vector3(0, 0.0, 1), Vector3.UP, 0.18, 0.18, 0.06, GOLD_HI, GOLD, 18, 3)
	s.ring(Vector3(0, 0.96, 0.515), Vector3(0, 0.0, 1), 0.185, 0.033, GOLD_HI, GOLD_LOW, 15, 4)
	s.ball(Vector3(0, 0.96, 0.56), Vector3(0.08, 0.08, 0.045), Color("80f0e0"), Color("28a0a8"), 9, 5)
	_lathe(s, Vector3(0, 0.7, 0), [[-0.08, 0.5, GOLD_LOW], [-0.05, 0.56, GOLD], [0.05, 0.57, GOLD_HI], [0.08, 0.52, GOLD_LOW]], 24, 0.86)
	for i in 6:
		var a := deg_to_rad([-128.0, -78.0, -36.0, 36.0, 78.0, 128.0][i])
		var d := Vector3(sin(a), 0, cos(a) * 0.87)
		for q in 2:
			s.plate(PackedVector2Array([Vector2(-0.14, 0), Vector2(0.14, 0), Vector2(0.155, 0.17), Vector2(0, 0.23), Vector2(-0.155, 0.17)]), _frame(d * (0.565 + 0.05 * q) + Vector3(0, 0.68 - 0.16 * q, 0), Vector3(d.x * 0.28, -1, d.z * 0.28), d), 0.05, lac_low if q == 0 else lac.darkened(0.12), lac, GOLD, 0.02)
	s.plate(_kanok(0.5, 0.16, 0.0), _frame(Vector3(0, 0.7, 0.52), Vector3(0, -1, 0.16), Vector3.BACK), 0.05, GOLD, Color("4a3a6c"), GOLD_HI, 0.03)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.6, 1.22, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.24, -0.46, 0.16)
		s.limb([sh + Vector3(-side * 0.08, 0, 0), sh + Vector3(side * 0.14, -0.18, 0.03), wrist], [Vector2.ONE * 0.2, Vector2.ONE * 0.18, Vector2.ONE * 0.15], [fur, fur, fur_low], 9, Vector3.BACK)
		s.gloss(0.5)
		s.tube([sh.lerp(wrist, 0.58) + Vector3(side * 0.03, 0, 0), wrist], [Vector2.ONE * 0.19, Vector2.ONE * 0.185], [lac_low, lac], 10, Vector3.BACK)
		s.ring(wrist, wrist - sh, 0.175, 0.034, GOLD_HI, GOLD_LOW, 10, 4)
		s.gloss(0.0)
		_guard_shoulder(s, side, sh, 0.34, lac.lightened(0.05), lac_low)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.11, 0.05), Vector3(0.17, 0.155, 0.18), fur, fur_low, 9, 5)
		s.ball(wrist + Vector3(-side * 0.12, -0.08, 0.13), Vector3(0.065, 0.065, 0.09), fur, fur_low, 7, 4)
		if side < 0.0:
			_kanabo(s, wrist + Vector3(-0.02, -0.11, 0.12))
	s.bone("head", "chest", Vector3(0, 1.36, 0.06))
	var c := Vector3(0, 1.68, 0.14)
	var r := Vector3(0.46, 0.41, 0.42)
	s.ball(c, r, fur.lightened(0.05), fur_low.lerp(fur, 0.4), 20, 11)
	var mz := c + Vector3(0, -0.2, 0.32)
	var mr := Vector3(0.32, 0.215, 0.235)
	s.ball(mz, mr, cream, cream.darkened(0.2), 13, 8)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(mz, mr, side * 26, 22, T.circle(0.16, 0.13, 10), Color("5a2430"), Color("5a2430"), 0.008, 1)
	s.paint(T.LIT)
	s.line_on(mz, mr, 0, -24, T.arc(0.42, -0.14), 0.02, Color("6a3034"))
	s.gloss(0.6)
	s.ring(mz + Vector3(0, -0.05, 0.245), Vector3(0, 0.45, 1), 0.088, 0.026, GOLD_HI, GOLD_LOW, 12, 4)
	s.gloss(0.0)
	s.eyes("head", c, r, 29, 12, 0.125, Color("9a2410"), Color("ffc030"), "angry", fur_low.darkened(0.05))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.gloss(0.35)
		_vine(s, [c + Vector3(side * 0.3, 0.26, -0.04), c + Vector3(side * 0.58, 0.36, -0.06), c + Vector3(side * 0.78, 0.58, -0.02), c + Vector3(side * 0.7, 0.92, 0.06)], [0.15, 0.135, 0.09, 0.004], [horn.darkened(0.25), horn, horn, Color("fffaf0")], 10, 11, 1.0, Vector3.BACK)
		s.ring(c + Vector3(side * 0.44, 0.31, -0.05), Vector3(1, side * 0.35, 0), 0.148, 0.032, GOLD_HI, GOLD_LOW, 10, 4)
		s.ring(c + Vector3(side * 0.775, 0.57, -0.02), Vector3(-side * 0.1, 1, 0.1), 0.095, 0.024, GOLD_HI, GOLD_LOW, 10, 4)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.42, 0.1, -0.1))
		var ear := _frame(c + Vector3(side * 0.4, 0.1, -0.1), Vector3(side, -0.12, -0.25), Vector3(side * 0.2, 0.3, 1))
		s.plate(T.leaf(0.34, 0.12), ear, 0.06, fur, fur_low, fur_low, 0.03)
		s.plate(T.leaf(0.23, 0.065), ear.translated_local(Vector3(0, 0.05, 0.055)), 0.02, Color("eca898"), Color("c87878"), Color("c87878"))
		s.bone("head")
	# A gold frontlet with its flame, and a shock of dark mane.
	s.gloss(0.55)
	_vine(s, [c + Vector3(-0.4, 0.24, 0.1), c + Vector3(-0.22, 0.31, 0.3), c + Vector3(0, 0.3, 0.37), c + Vector3(0.22, 0.31, 0.3), c + Vector3(0.4, 0.24, 0.1)], [0.036, 0.042, 0.05, 0.042, 0.036], [GOLD], 12, 6, 1.0, Vector3.UP)
	for k in 3:
		s.plate(_kanok([0.22, 0.34, 0.22][k], [0.06, 0.085, 0.06][k], [-0.3, 0.0, 0.3][k], 5), _frame(c + Vector3((float(k) - 1.0) * 0.14, 0.33, 0.34 - 0.03 * absf(float(k) - 1.0)), Vector3((float(k) - 1.0) * 0.3, 1, -0.25), Vector3.BACK), 0.045, GOLD_HI, GOLD, GOLD_LOW, 0.025)
	s.ball(c + Vector3(0, 0.36, 0.38), Vector3(0.05, 0.06, 0.035), Color("ff8a6a"), Color("d82a3c"), 7, 4)
	s.gloss(0.0)
	s.bone("sway_mane", "head", c + Vector3(0, 0.36, -0.1))
	for i in 6:
		var t := float(i) / 5.0
		s.tuft(c + Vector3(0, 0.38 - t * t * 0.44, 0.08 - t * 0.44), Vector3(sin(float(i) * 2.4) * 0.3, 0.9 - t * 0.9, -0.5 - t * 0.3), Vector3(0, -0.25, -0.2), 0.36, Vector2(0.11, 0.13), Color("3c2440"), Color("7a4458"), Vector3.RIGHT, 5, 7)


func _kanabo(s: T, at: Vector3) -> void:
	var up := Vector3(-0.42, 0.84, 0.34).normalized()
	var x := (Vector3.RIGHT - up * up.x).normalized()
	var y := up.cross(x)
	var iron := Color("7c80a4")
	s.gloss(0.5)
	s.tube([at - up * 0.24, at - up * 0.2, at + up * 0.14, at + up * 0.2, at + up * 0.86, at + up * 0.93, at + up * 0.95], [Vector2.ONE * 0.07, Vector2.ONE * 0.05, Vector2.ONE * 0.055, Vector2.ONE * 0.1, Vector2.ONE * 0.165, Vector2.ONE * 0.14, Vector2.ONE * 0.004], [GOLD, Color("6a3048"), Color("8a4050"), iron.darkened(0.3), iron, iron.lightened(0.15), iron.lightened(0.2)], 8, x)
	for q: float in [0.2, 0.9]:
		s.ring(at + up * q, up, 0.1 + 0.07 * q, 0.03, GOLD_HI, GOLD_LOW, 10, 4)
	for row in 3:
		for i in 6:
			var a := TAU * (float(i) + 0.5 * float(row % 2)) / 6.0
			var out := x * cos(a) + y * sin(a)
			s.spike(at + up * (0.36 + 0.19 * float(row)) + out * (0.11 + 0.02 * float(row)), out, Vector3.ZERO, 0.12, 0.048, GOLD_HI, Color("fff4d0"), 2, 5)
	s.gloss(0.0)


func horse_guard(s: T) -> void:
	s.rig = "biped"
	s.strike = "spin"
	s.rim = Color("c8f8ff")
	s.rim_amount = 0.45
	var coat := Color("b4b8d4")
	var coat_low := Color("7c7cac")
	var steel := Color("3c4c9c")
	var steel_low := Color("242a64")
	var cloth := Color("8c2c5c")
	var cloth_low := Color("561c44")
	for side: float in [-1.0, 1.0]:
		_guard_leg(s, side, Vector3(side * 0.2, 0.74, 0), 0.14, cloth, cloth_low, steel, steel_low)
	_robe(s, Vector3.ZERO, [[1.0, 0.34, 0.28, cloth, 0.0], [0.8, 0.38, 0.32, cloth, 0.03], [0.56, 0.45, 0.39, cloth_low, 0.08]], 24, 6)
	s.bone("chest", "body", Vector3(0, 0.96, 0))
	var tc := Vector3(0, 1.28, 0)
	s.ball(tc, Vector3(0.42, 0.42, 0.33), coat, coat_low, 18, 9)
	s.gloss(0.45)
	s.ball(tc + Vector3(0, 0.02, 0.01), Vector3(0.45, 0.35, 0.36), steel, steel_low, 20, 9)
	# A breastplate edged with gold flames, a moonstone in it.
	for side: float in [-1.0, 1.0]:
		s.plate(_kanok(0.34, 0.085, side * 0.35, 5), _frame(tc + Vector3(side * 0.06, -0.1, 0.36), Vector3(side * 0.75, 0.8, -0.32), Vector3(side * 0.35, 0.1, 1)), 0.05, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.ball(tc + Vector3(0, -0.05, 0.37), Vector3(0.085, 0.11, 0.055), Color("a0fff0"), Color("30a8b8"), 10, 6)
	s.ring(tc + Vector3(0, -0.05, 0.36), Vector3.BACK, 0.105, 0.026, GOLD_HI, GOLD_LOW, 11, 5)
	_lathe(s, Vector3(0, 0.97, 0), [[-0.07, 0.34, GOLD_LOW], [-0.05, 0.39, GOLD], [0.04, 0.4, GOLD_HI], [0.07, 0.36, GOLD_LOW]], 22, 0.84)
	for i in 6:
		var a := deg_to_rad([-130.0, -82.0, -38.0, 38.0, 82.0, 130.0][i])
		var d := Vector3(sin(a), 0, cos(a) * 0.85)
		s.plate(T.leaf(0.4, 0.15, 5), _frame(d * 0.385 + Vector3(0, 0.97, 0), Vector3(d.x * 0.3, -1, d.z * 0.3), d), 0.045, steel_low, steel, GOLD, 0.03)
	s.plate(_kanok(0.56, 0.12, 0.0), _frame(Vector3(0, 0.95, 0.36), Vector3(0, -1, 0.16), Vector3.BACK), 0.045, GOLD, cloth, GOLD_HI, 0.03)
	s.gloss(0.0)
	s.bone("sway_sash", "body", Vector3(0, 0.98, -0.3))
	for side: float in [-1.0, 1.0]:
		_lock(s, [Vector3(side * 0.06, 0.99, -0.32), Vector3(side * 0.2, 0.8, -0.52), Vector3(side * 0.26, 0.48, -0.6), Vector3(side * 0.42, 0.2, -0.78)], 0.1, 0.03, Color("d83a5c"), Color("ff8a7a"), Vector3.RIGHT, 7, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.44, 1.48, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * (0.34 if side < 0.0 else 0.24), -0.42, 0.2)
		s.limb([sh + Vector3(-side * 0.06, 0, 0), sh + Vector3(side * 0.14, -0.2, 0.05), wrist], [Vector2.ONE * 0.14, Vector2.ONE * 0.125, Vector2.ONE * 0.11], [coat, coat, coat_low], 8, Vector3.BACK)
		s.gloss(0.5)
		s.tube([sh.lerp(wrist, 0.56) + Vector3(side * 0.03, 0, 0), wrist], [Vector2.ONE * 0.14, Vector2.ONE * 0.14], [steel_low, steel.lightened(0.1)], 10, Vector3.BACK)
		s.ring(wrist, wrist - sh, 0.13, 0.028, GOLD_HI, GOLD_LOW, 11, 5)
		s.gloss(0.0)
		_guard_shoulder(s, side, sh, 0.27, steel.lightened(0.1), steel_low)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.07, 0.05), Vector3(0.13, 0.12, 0.135), coat.lightened(0.05), coat_low, 10, 6)
		if side < 0.0:
			_flame_spear(s, wrist + Vector3(-0.01, -0.07, 0.13))
	# The horse: an arched neck, a long gentle face behind a gold chamfron.
	s.bone("neck", "chest", Vector3(0, 1.56, 0))
	s.tube([Vector3(0, 1.48, -0.02), Vector3(0, 1.7, 0.0), Vector3(0, 1.92, 0.06)], [Vector2(0.23, 0.2), Vector2(0.21, 0.18), Vector2(0.24, 0.21)], [coat_low, coat], 10)
	s.bone("head", "neck", Vector3(0, 1.8, 0.04))
	var c := Vector3(0, 2.1, 0.1)
	var r := Vector3(0.39, 0.37, 0.38)
	s.ball(c, r, coat.lightened(0.06), coat_low.lerp(coat, 0.5), 20, 11)
	_vine(s, [c + Vector3(0, -0.02, 0.16), c + Vector3(0, -0.16, 0.42), c + Vector3(0, -0.27, 0.62)], [0.3, 0.225, 0.2], [coat.lightened(0.05), coat.lightened(0.02), coat_low.lerp(coat, 0.4)], 6, 16)
	var mz := c + Vector3(0, -0.28, 0.63)
	var mr := Vector3(0.215, 0.185, 0.17)
	s.ball(mz, mr, Color("9490b8"), Color("6c6498"), 12, 7)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(mz, mr, side * 32, 14, T.circle(0.17, 0.2, 10), Color("30204c"), Color("30204c"), 0.008, 1)
	s.paint(T.LIT)
	s.line_on(mz, mr, 0, -26, T.arc(0.4, -0.1), 0.016, Color("3c2c5c"))
	s.eyes("head", c, r, 40, 6, 0.135, Color("0c6c7c"), Color("70ffe8"), "angry", coat_low)
	s.gloss(0.6)
	s.plate(PackedVector2Array([Vector2(0, 0), Vector2(0.075, 0.1), Vector2(0.06, 0.34), Vector2(0.13, 0.5), Vector2(0.0, 0.66), Vector2(-0.13, 0.5), Vector2(-0.06, 0.34), Vector2(-0.075, 0.1)]), _frame(c + Vector3(0, -0.09, 0.6), Vector3(0, 0.62, -0.62), Vector3(0, 0.7, 0.7)), 0.05, GOLD_HI, GOLD, GOLD_LOW, 0.03)
	s.ball(c + Vector3(0, 0.27, 0.32), Vector3(0.05, 0.06, 0.05), Color("ff8a8a"), Color("d8305c"), 8, 5)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.2, 0.32, -0.04))
		var ear := _frame(c + Vector3(side * 0.2, 0.28, -0.04), Vector3(side * 0.28, 1, -0.05), Vector3(side * 0.35, 0, 1))
		s.plate(T.leaf(0.4, 0.1), ear, 0.06, coat, coat.lightened(0.05), coat_low, 0.025)
		s.plate(T.leaf(0.28, 0.055), ear.translated_local(Vector3(0, 0.04, 0.05)), 0.02, Color("e8a8c0"), Color("b87098"), Color("b87098"))
	# A mane of soul fire.
	s.bone("sway_mane", "head", c + Vector3(0, 0.3, -0.15))
	s.paint(T.GLOW)
	for i in 8:
		var t := float(i) / 7.0
		var at := c + Vector3(0, 0.36 - t * t * 0.72, 0.1 - sin(t * 1.9) * 0.46)
		for side: float in ([-1.0, 1.0] if i > 0 else [0.3]):
			s.tuft(at + Vector3(side * 0.05, -0.04, 0.04), Vector3(side * 0.34, 0.95 - t * 1.15, -0.45 - 0.55 * sin(t * 2.2)), Vector3(side * 0.05, 0.3 - 0.5 * t, -0.25), 0.46 - 0.04 * absf(float(i) - 3.0), Vector2(0.1, 0.11), SOUL[0], SOUL[1], Vector3.RIGHT, 5, 6)
	s.paint(T.LIT)
	s.bone("body")


func _flame_spear(s: T, at: Vector3) -> void:
	var up := Vector3(-0.17, 1, -0.02).normalized()
	s.tube([at - up * 0.93, at - up * 0.9, at + up * 1.12], [Vector2.ONE * 0.004, Vector2.ONE * 0.036, Vector2.ONE * 0.036], [Color("5a2440"), Color("7a3450"), Color("a04c64")], 7)
	s.gloss(0.6)
	var head := at + up * 1.12
	s.ball(at - up * 0.9, Vector3.ONE * 0.06, GOLD_HI, GOLD_LOW, 8, 5)
	_lathe(s, head, [[-0.1, 0.04, GOLD_LOW], [-0.06, 0.08, GOLD], [0.02, 0.09, GOLD_HI], [0.07, 0.05, GOLD_LOW], [0.1, 0.03, GOLD_LOW]], 12)
	for side: float in [-1.0, 1.0]:
		s.plate(_kanok(0.3, 0.05, side * 0.3, 5), _frame(head + Vector3(side * 0.03, 0.02, 0), Vector3(side * 0.75, 0.8, 0), Vector3.BACK), 0.045, GOLD_HI, GOLD, GOLD_LOW, 0.01)
	var out := PackedVector2Array()
	for k: Vector2 in [Vector2(0.05, 0.0), Vector2(0.13, 0.14), Vector2(0.09, 0.27), Vector2(0.115, 0.38), Vector2(0.06, 0.52), Vector2(0.0, 0.72), Vector2(-0.06, 0.52), Vector2(-0.115, 0.38), Vector2(-0.09, 0.27), Vector2(-0.13, 0.14), Vector2(-0.05, 0.0)]:
		out.append(k)
	s.plate(out, _frame(head + up * 0.08, up, Vector3.BACK), 0.04, Color("e0ecff"), Color("90a8d8"), Color("ffffff"), 0.025)
	s.gloss(0.0)
	s.bone("sway_tassel", "hand_r", head - up * 0.08)
	for i in 5:
		var a := TAU * float(i) / 5.0
		s.tuft(head - up * 0.07 + Vector3(sin(a), 0, cos(a)) * 0.04, Vector3(sin(a) * 0.5, -1, cos(a) * 0.5), Vector3(0, -0.2, 0), 0.24, Vector2(0.045, 0.045), Color("d83a5c"), Color("ff9080"), Vector3.RIGHT, 4, 6)
	s.bone("hand_r")


func judge_king(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ffd890")
	s.rim_amount = 0.45
	var red := Color("d8433a")
	var red_low := Color("8c2038")
	var robe := Color("4a3a94")
	var robe_low := Color("2a1f60")
	var wine := Color("9c2448")
	var wine_low := Color("5c1438")
	var ink := Color("32203c")
	# The robe of judgment: night-blue silk, gold at the hem.
	_robe(s, Vector3.ZERO, [[1.3, 0.46, 0.38, robe, 0.0], [1.06, 0.5, 0.42, robe, 0.015], [0.74, 0.6, 0.51, robe, 0.035], [0.42, 0.72, 0.62, robe.lerp(robe_low, 0.4), 0.05], [0.18, 0.83, 0.72, robe_low, 0.06], [0.16, 0.85, 0.74, GOLD, 0.06], [0.04, 0.9, 0.78, GOLD_HI, 0.06], [0.02, 0.86, 0.74, GOLD_LOW, 0.06]], 30, 10)
	for side: float in [-1.0, 1.0]:
		s.gloss(0.4)
		s.ball(Vector3(side * 0.3, 0.09, 0.78), Vector3(0.17, 0.1, 0.24), wine, wine_low, 9, 5)
		_vine(s, [Vector3(side * 0.3, 0.09, 0.96), Vector3(side * 0.31, 0.13, 1.1), Vector3(side * 0.31, 0.27, 1.12), Vector3(side * 0.31, 0.33, 1.04)], [0.09, 0.06, 0.035, 0.004], [GOLD, GOLD_HI], 5, 5)
		s.gloss(0.0)
	# Hanging fronts edged in flame (ชายไหวชายแครง).
	s.gloss(0.45)
	for k: Array in [[-0.36, 0.84, 0.17, 0.12, wine], [0.36, 0.84, 0.17, -0.12, wine], [-0.62, 0.68, 0.15, 0.2, robe_low], [0.62, 0.68, 0.15, -0.2, robe_low]]:
		var a: float = float(k[0]) * 1.35
		var d := Vector3(sin(a), 0, cos(a) * 0.84)
		s.plate(_kanok(float(k[1]) * 1.12, float(k[2]) * 1.22, float(k[3]) * 1.0), _frame(d * 0.5 + Vector3(0, 1.24, 0), Vector3(d.x * 0.3, -1, d.z * 0.32), d), 0.03, GOLD_HI, GOLD, GOLD_LOW, 0.015)
		s.plate(_kanok(float(k[1]), k[2], k[3]), _frame(d * 0.53 + Vector3(0, 1.24, 0), Vector3(d.x * 0.3, -1, d.z * 0.32), d), 0.04, (k[4] as Color).darkened(0.1), k[4], GOLD, 0.03)
	s.plate(_kanok(1.12, 0.2, 0.0), _frame(Vector3(0, 1.26, 0.44), Vector3(0, -1, 0.29), Vector3.BACK), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.plate(_kanok(0.98, 0.145, 0.0), _frame(Vector3(0, 1.26, 0.475), Vector3(0, -1, 0.29), Vector3.BACK), 0.04, wine_low, wine, GOLD_LOW, 0.03)
	for i in 3:
		s.dome(Vector3(0, 1.0 - 0.2 * i, 0.565 + 0.06 * i), Vector3(0, 0.29, 1), Vector3.UP, 0.05, 0.068, 0.035, Color("8cf8e8"), Color("28a8b0"), 10, 2)
	s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 1.26, 0))
	var tc := Vector3(0, 1.64, 0)
	var tr := Vector3(0.6, 0.5, 0.42)
	s.ball(tc, tr, red, red_low, 13, 8)
	s.gloss(0.55)
	_lathe(s, Vector3(0, 1.3, 0), [[-0.1, 0.46, GOLD_LOW], [-0.07, 0.53, GOLD], [0.07, 0.54, GOLD_HI], [0.1, 0.5, GOLD_LOW]], 18, 0.84)
	# The belt's guardian: a little gold skull with soul-lit eyes.
	s.ball(Vector3(0, 1.33, 0.47), Vector3(0.14, 0.13, 0.08), GOLD_HI, GOLD, 9, 5)
	s.ball(Vector3(0, 1.23, 0.48), Vector3(0.09, 0.06, 0.06), GOLD, GOLD_LOW, 7, 4)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.dome(Vector3(side * 0.055, 1.33, 0.54), Vector3(side * 0.3, 0, 1), Vector3.UP, 0.036, 0.042, 0.02, Color("d0fff4"), Color("3cd8cc"), 8, 1)
	s.paint(T.LIT, 0.55)
	# Crossed sashes (สังวาล) and the collar (กรองศอ).
	for side: float in [-1.0, 1.0]:
		_vine(s, [Vector3(side * 0.44, 1.9, 0.12), Vector3(side * 0.3, 1.74, 0.36), Vector3(0, 1.55, 0.445), Vector3(-side * 0.32, 1.42, 0.37), Vector3(-side * 0.48, 1.34, 0.16)], [0.036], [GOLD_HI, GOLD], 9, 5, 1.0, Vector3.UP)
	s.ball(Vector3(0, 1.56, 0.46), Vector3(0.1, 0.11, 0.05), Color("8cf8e8"), Color("28a8b0"), 9, 5)
	s.ring(Vector3(0, 1.56, 0.45), Vector3.BACK, 0.115, 0.03, GOLD_HI, GOLD_LOW, 10, 4)
	_lathe(s, Vector3(0, 1.8, 0), [[0.0, 0.52, GOLD_LOW], [0.03, 0.54, GOLD_HI], [0.09, 0.46, GOLD], [0.11, 0.45, wine], [0.17, 0.36, wine], [0.19, 0.35, GOLD_HI], [0.25, 0.26, GOLD], [0.28, 0.2, GOLD_LOW]], 17, 0.82)
	for i in 9:
		var a := deg_to_rad(-88.0 + 22.0 * float(i))
		s.plate(_kanok(0.17, 0.06, 0.0, 4), _frame(Vector3(sin(a) * 0.52, 1.83, cos(a) * 0.43), Vector3(sin(a) * 0.35, -1, cos(a) * 0.35), Vector3(sin(a), 0.3, cos(a))), 0.035, GOLD, GOLD_HI, GOLD_LOW, 0.02)
	s.gloss(0.0)
	# The wheel of flame that turns the living and the dead.
	s.bone("sway_wheel", "chest", Vector3(0, 2.1, -0.5))
	var w := Vector3(0, 2.2, -0.52)
	s.gloss(0.5)
	s.ring(w, Vector3.BACK, 1.02, 0.075, GOLD_HI, GOLD_LOW, 26, 4)
	s.ring(w, Vector3.BACK, 0.8, 0.036, GOLD, GOLD_LOW, 18, 3)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		s.tube([w + d * 0.3, w + d * 1.0], [Vector2(0.03, 0.045)], [GOLD, GOLD_HI], 6, Vector3.BACK)
		for f: float in [-1.0, 1.0]:
			s.dome(w + d * 0.91 + Vector3(0, 0, f * 0.035), Vector3(0, 0, f), Vector3.UP, 0.08, 0.08, 0.04, Color("ff8a6a"), Color("d82a3c"), 8, 1)
	s.gloss(0.0)
	s.paint(T.GLOW)
	for i in 16:
		var a := TAU * float(i) / 16.0
		var d := Vector3(sin(a), cos(a), 0)
		var side := Vector3(cos(a), -sin(a), 0)
		var tall := i % 2 == 0
		var long := 0.62 if tall else 0.42
		s.plate(_kanok(long, 0.19 if tall else 0.15, 0.42, 5), Transform3D(Basis(side, d, side.cross(d)), w + d * 0.98), 0.05, Color("ff9a24"), Color("e83c10"), Color("e84c14"))
		if tall:
			s.plate(_kanok(long * 0.62, 0.09, 0.42, 4), Transform3D(Basis(side, d, side.cross(d)), w + d * 1.0), 0.1, Color("ffe47c"), Color("ffa828"), Color("ffb030"))
	s.paint(T.LIT)
	# A mantle of wine silk down his back.
	s.bone("sway_cape", "chest", Vector3(0, 1.9, -0.24))
	var rows := []
	for i in 7:
		var v := float(i) / 6.0
		var row := []
		for j in 11:
			var u := float(j) / 10.0 * 2.0 - 1.0
			row.append(Vector3(u * lerpf(0.5, 1.0, pow(v, 0.8)), 1.94 - v * 1.84, -0.3 - 0.62 * pow(v, 0.8) + 0.26 * u * u + 0.06 * v * cos(u * PI * 4.0)))
		rows.append(row)
	_sheet(s, rows, func(v: float, u: float) -> Color: return GOLD if v > 0.93 or absf(u - 0.5) > 0.46 else wine.lerp(wine_low, v), func(p: Vector3) -> Vector3: return Vector3(p.x * 0.5, p.y, 1.0))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.62, 1.84, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + (Vector3(-0.3, -0.5, 0.24) if side < 0.0 else Vector3(0.36, -0.36, 0.36))
		s.limb([sh + Vector3(-side * 0.08, 0, 0), sh + Vector3(side * 0.2, -0.26, 0.05), wrist], [Vector2.ONE * 0.2, Vector2.ONE * 0.185, Vector2.ONE * 0.14], [red, red, red_low.lerp(red, 0.4)], 9, Vector3.BACK)
		var fore := (wrist - (sh + Vector3(side * 0.2, -0.26, 0.05))).normalized()
		s.gloss(0.55)
		s.ring(sh + Vector3(side * 0.15, -0.18, 0.03), Vector3(side * 0.6, -0.9, 0.1), 0.2, 0.034, GOLD_HI, GOLD_LOW, 12, 4)
		s.tube([wrist - fore * 0.17, wrist - fore * 0.02], [Vector2.ONE * 0.175, Vector2.ONE * 0.165], [GOLD_LOW, GOLD_HI], 10, Vector3.BACK)
		s.gloss(0.0)
		_guard_shoulder(s, side, sh + Vector3(side * 0.02, 0.02, 0), 0.33, wine, wine_low)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + fore * 0.1, Vector3(0.165, 0.155, 0.17), red.lightened(0.05), red_low, 9, 5)
		s.ball(wrist + fore * 0.1 + Vector3(-side * 0.12, 0.05, 0.08), Vector3(0.06, 0.06, 0.085), red, red_low, 7, 4)
		if side < 0.0:
			_judge_mace(s, wrist + fore * 0.12 + Vector3(0, 0, 0.06))
		else:
			_judge_scroll(s, wrist + fore * 0.14 + Vector3(0.02, 0.06, 0.08))
	s.bone("head", "chest", Vector3(0, 2.0, 0.04))
	s.tube([Vector3(0, 1.86, 0), Vector3(0, 2.14, 0.06)], [Vector2.ONE * 0.23], [red_low], 10)
	var c := Vector3(0, 2.38, 0.12)
	var r := Vector3(0.49, 0.43, 0.43)
	s.ball(c, r, red.lightened(0.05), red_low.lerp(red, 0.5), 16, 9)
	s.ball(c + Vector3(0, -0.22, 0.12), Vector3(0.37, 0.2, 0.32), red, red_low.lerp(red, 0.4), 13, 6)
	s.eyes("head", c, r, 25, 3, 0.135, Color("a03408"), Color("ffd638"), "angry", red_low)
	s.ball(c + Vector3(0, -0.07, 0.44), Vector3(0.11, 0.08, 0.08), red.lightened(0.14), red, 9, 5)
	var jc := c + Vector3(0, -0.22, 0.12)
	var jr := Vector3(0.37, 0.2, 0.32)
	s.mouth(jc, jr, 0, 6, 0.42, 0.36, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.gloss(0.3)
		s.spike(jc + Vector3(side * 0.17, -0.02, 0.28), Vector3(side * 0.35, 1, 0.12), Vector3(0, 0, -0.1), 0.18, 0.042, Color("f0e4c8"), Color("fffaf0"), 4)
		s.gloss(0.0)
		# Brows of fire, a moustache like two sickles.
		s.paint(T.GLOW)
		_lock(s, [c + Vector3(side * 0.07, 0.13, 0.44), c + Vector3(side * 0.22, 0.2, 0.41), c + Vector3(side * 0.38, 0.33, 0.29), c + Vector3(side * 0.5, 0.46, 0.2)], 0.05, 0.04, Color("ff7a1c"), Color("ffe070"), Vector3.UP, 6, 6)
		s.paint(T.LIT)
		_lock(s, [c + Vector3(side * 0.03, -0.15, 0.47), c + Vector3(side * 0.2, -0.16, 0.48), c + Vector3(side * 0.38, -0.26, 0.4), c + Vector3(side * 0.58, -0.14, 0.36)], 0.055, 0.045, ink, ink.lightened(0.1), Vector3.UP, 7, 6)
		s.gloss(0.55)
		s.ball(c + Vector3(side * 0.49, -0.06, -0.02), Vector3(0.07, 0.13, 0.08), red, red_low, 7, 4)
		s.ball(c + Vector3(side * 0.51, -0.24, 0.0), Vector3(0.05, 0.1, 0.05), GOLD_HI, GOLD_LOW, 7, 4)
		# กรรเจียกจร: flames of gold rising behind the ears.
		s.plate(_kanok(0.58, 0.11, side * 0.3), _frame(c + Vector3(side * 0.47, 0.0, -0.04), Vector3(side * 0.6, 1, -0.1), Vector3(side * 0.2, 0, 1)), 0.05, GOLD_HI, GOLD, GOLD_LOW, 0.02)
		s.plate(_kanok(0.34, 0.075, side * 0.4, 5), _frame(c + Vector3(side * 0.49, -0.02, -0.02), Vector3(side * 1.0, 0.5, -0.1), Vector3(0, 0, 1)), 0.05, GOLD_HI, GOLD, GOLD_LOW, 0.02)
		s.gloss(0.0)
	s.bone("sway_beard", "head", jc + Vector3(0, -0.12, 0.16))
	for i in 5:
		var t := (float(i) - 2.0) / 2.0
		var root := jc + Vector3(t * 0.25, -0.11 + absf(t) * 0.05, 0.22 - absf(t) * 0.08)
		var far := 0.52 - 0.2 * absf(t)
		_lock(s, [root + Vector3(0, 0.06, -0.04), root + Vector3(t * 0.05, -far * 0.4, 0.1), root + Vector3(t * 0.02, -far * 0.8, 0.1), root + Vector3(t * 0.07, -far, 0.17)], 0.11, 0.08, ink, ink.lightened(0.12), Vector3.RIGHT, 5, 6)
	s.bone("head")
	# Black hair falling behind under the crown.
	s.ball(c + Vector3(0, 0.06, -0.09), Vector3(0.485, 0.38, 0.4), ink.lightened(0.05), ink, 13, 6)
	s.bone("sway_hair", "head", c + Vector3(0, 0, -0.3))
	for i in 3:
		var t := float(i) - 1.0
		_lock(s, [c + Vector3(t * 0.34, 0.0, -0.32 + absf(t) * 0.12), c + Vector3(t * 0.44, -0.3, -0.42 + absf(t) * 0.1), c + Vector3(t * 0.46, -0.66, -0.38 + absf(t) * 0.06)], 0.26, 0.1, ink, ink.lightened(0.1), Vector3.RIGHT, 5, 6)
	s.bone("head")
	_chada(s, c + Vector3(0, 0.22, -0.01), 0.44, 1.35, Color("28c8b8"), 17)
	s.gloss(0.55)
	for i in 5:
		var a := deg_to_rad(-80.0 + 40.0 * float(i))
		var big := 0.38 if i == 2 else 0.27
		s.plate(_kanok(big, big * 0.34, 0.0, 4), _frame(c + Vector3(sin(a) * 0.46, 0.31, -0.01 + cos(a) * 0.46), Vector3(sin(a) * 0.22, 1, cos(a) * 0.22), Vector3(sin(a), 0, cos(a))), 0.04, GOLD_HI, GOLD, GOLD_LOW, 0.02)
	s.gloss(0.0)
	# Three judged souls circle him.
	s.bone("spin_souls", "body", Vector3(0, 0.9, 0))
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.5
		var p := Vector3(sin(a) * 1.3, 0.86 + 0.1 * float(i), cos(a) * 1.3)
		s.paint(T.GLOW)
		_vine(s, [p + Vector3(0, -0.12, 0), p + Vector3(0, -0.1, 0), p, p + Vector3(0, 0.14, 0), p + Vector3(0.03, 0.3, 0)], [0.004, 0.07, 0.125, 0.07, 0.004], [SOUL[3], SOUL[2], SOUL[1]], 7, 7)
		s.paint(T.UNLIT)
		var d := Vector3(sin(a), 0, cos(a))
		var q := d.cross(Vector3.UP)
		for side: float in [-1.0, 1.0]:
			s.dome(p + d * 0.122 + q * side * 0.045, d, Vector3.UP, 0.024, 0.036, 0.012, Color("10505c"), Color("10505c"), 8, 1)
		s.paint(T.LIT)


func _judge_mace(s: T, at: Vector3) -> void:
	var up := Vector3(-0.42, 0.84, 0.36).normalized()
	var x := (Vector3.RIGHT - up * up.x).normalized()
	var y := up.cross(x)
	s.gloss(0.55)
	s.limb([at - up * 0.42, at + up * 0.62], [Vector2.ONE * 0.045, Vector2.ONE * 0.055], [Color("6c1c3c"), Color("a03050")], 9, x)
	s.ball(at - up * 0.46, Vector3.ONE * 0.085, GOLD_HI, GOLD_LOW, 7, 4)
	for q: float in [0.2, 0.46]:
		s.ring(at + up * q, up, 0.06, 0.026, GOLD_HI, GOLD_LOW, 9, 4)
	# The head: a ribbed gold gourd that burns at its crown.
	var h := at + up * 0.8
	s.ball(h, Vector3(0.21, 0.2, 0.21), GOLD_HI, GOLD_LOW, 12, 7, Basis(x, up, x.cross(up)))
	s.ring(h, up, 0.21, 0.036, Color("e0485c"), Color("7c1c3c"), 14, 4)
	for i in 6:
		var a := TAU * float(i) / 6.0
		var out := x * cos(a) + y * sin(a)
		s.spike(h + out * 0.19, out + up * 0.2, up * 0.35, 0.17, 0.06, GOLD, GOLD_HI, 2, 5)
	_lathe_on(s, h, up, x, [[0.17, 0.1, GOLD_LOW], [0.22, 0.14, GOLD_HI], [0.26, 0.11, GOLD]], 10)
	s.gloss(0.0)
	_flame(s, h + up * 0.22, 0.34, FIRE, 4, up * 0.4 - Vector3(0, 0.4, 0), 5)


## The roll of deeds, open across his palm, its lines alight.
func _judge_scroll(s: T, at: Vector3) -> void:
	var paper := Color("e4cc98")
	s.gloss(0.4)
	for q: float in [-1.0, 1.0]:
		var p := at + Vector3(0, 0.02 + (0.62 if q > 0.0 else 0.0), 0.04 + (0.1 if q < 0.0 else -0.06))
		s.limb([p + Vector3(-0.3, 0, 0), p + Vector3(0.3, 0, 0)], [Vector2.ONE * 0.05], [Color("a03050")], 5, Vector3.UP)
		for e: float in [-1.0, 1.0]:
			s.ball(p + Vector3(e * 0.36, 0, 0), Vector3(0.05, 0.065, 0.065), GOLD_HI, GOLD_LOW, 7, 4)
	s.gloss(0.0)
	var top := at + Vector3(0, 0.64, -0.02)
	var low := at + Vector3(0, 0.02, 0.14)
	var up := (top - low).normalized()
	s.plate(PackedVector2Array([Vector2(-0.25, 0), Vector2(0.25, 0), Vector2(0.25, 0.62), Vector2(-0.25, 0.62)]), _frame(low, up, Vector3.BACK), 0.035, paper.lightened(0.1), paper, paper.darkened(0.25))
	s.paint(T.GLOW)
	var n := Vector3.RIGHT.cross(up)
	for i in 4:
		var l: float = [0.17, 0.12, 0.18, 0.1][i]
		s.tube([low + up * (0.5 - 0.125 * i) + n * 0.024 + Vector3(-0.18, 0, 0), low + up * (0.5 - 0.125 * i) + n * 0.024 + Vector3(-0.18 + l * 2.0, 0, 0)], [Vector2(0.026, 0.014)], [Color("28b8b0")], 5, n)
	s.paint(T.LIT)
