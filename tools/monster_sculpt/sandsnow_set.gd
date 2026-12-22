extends RefCounted
## The golden desert (hoopoe, jackal wolf, cactus brute, mummy dino, carpet wizard, pharaoh
## serpent) and the snow field (carrot bunny, ice bee, ushanka pigeon, ice fish, yeti, king).
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["sand_birb", "sand_wolf", "giant_cactus", "sand_dino", "desert_wizard", "sand_dragon",
	"snow_bunny", "ice_bee", "snow_pigeon", "ice_fish", "yeti", "yeti_king"]

const GOLD := Color("dc9a28")
const GOLD_LOW := Color("96581a")
const LAPIS := Color("2c4cae")
const TURQ := Color("1fa8a4")
const LINEN := Color("dccba6")
const LINEN_LOW := Color("a98d64")


# --- helpers -------------------------------------------------------------------------------

## A feather with crisp bars: bands [[from 0..1, colour]...], broad near a rounded tip.
func _quill(s: T, root: Vector3, dir: Vector3, fall: Vector3, length: float, size: Vector2, bands: Array, ref := Vector3.BACK, sides := 6) -> void:
	var ts := [0.0, 1.0, 0.96]
	for t: float in [0.3, 0.62, 0.85]:
		var free := true
		for b: Array in bands:
			free = free and absf(float(b[0]) - t) > 0.1
		if free:
			ts.append(t)
	for i in range(1, bands.size()):
		ts.append(float(bands[i][0]) - 0.004)
		ts.append(float(bands[i][0]) + 0.004)
	ts.sort()
	var path := []
	var radii := []
	var tones := []
	dir = dir.normalized()
	for t: float in ts:
		path.append(root + dir * length * t + fall * length * t * t)
		var w := 0.4 + 0.6 * sin(PI * 0.5 * minf(t / 0.62, 1.0))
		if t > 0.62:
			w *= sqrt(maxf(1.0 - pow((t - 0.62) / 0.38, 2.0), 0.0))
		radii.append(size * (w + 0.015))
		var tone: Color = bands[0][1]
		for b: Array in bands:
			if t >= float(b[0]):
				tone = b[1]
		tones.append(tone)
	s.tube(path, radii, tones, sides, ref)


## A skin of crisp stripes: rows [y, half width, half depth, z, colour from here on].
func _stripes(s: T, rows: Array, sides := 20) -> void:
	var rings := []
	for i in rows.size():
		var k: Array = rows[i]
		var ring := {"c": Vector3(0, k[0], k[3]), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": k[4]}
		if i > 0 and k[4] != rows[i - 1][4]:
			var before := ring.duplicate()
			before.col = rows[i - 1][4]
			before.c = (ring.c as Vector3).lerp(Vector3(0, rows[i - 1][0], rows[i - 1][3]), 0.01)
			rings.append(before)
		rings.append(ring)
	s.loft(rings, sides)


## A cloth band wound round a limb or belly: half axes u, v, `wide` along their normal.
func _band(s: T, c: Vector3, u: Vector3, v: Vector3, wide: float, col: Color, low: Color, sides := 18, taper := 1.0) -> void:
	var axis := u.cross(v).normalized() * wide * 0.5
	if axis.y < 0.0:
		axis = -axis
	s.loft([{"c": c - axis, "u": u * 0.93, "w": v * 0.93, "col": low}, {"c": c - axis, "u": u, "w": v, "col": col.lerp(low, 0.5)}, {"c": c + axis, "u": u * taper, "w": v * taper, "col": col}, {"c": c + axis, "u": u * 0.93 * taper, "w": v * 0.93 * taper, "col": low}], sides)


## A bandage lying on the ball (c, r) between heights y0 and y1, dipping by `tilt` toward
## the angle `phase`, `out` times the ball's size.
func _wrap(s: T, c: Vector3, r: Vector3, y0: float, y1: float, tilt: float, phase: float, out: float, col: Color) -> void:
	var sides := 18
	var base := s.verts.size()
	for k: Array in [[0.0, 0.985, LINEN_LOW], [0.0, out, LINEN_LOW], [0.12, out + 0.01, col], [0.88, out + 0.01, col], [1.0, out, col], [1.0, 0.985, LINEN_LOW]]:
		for j in sides + 1:
			var a := TAU * float(j % sides) / float(sides)
			var y := lerpf(y0, y1, k[0]) + tilt * cos(a - phase)
			var w := sqrt(maxf(1.0 - pow(y / r.y, 2.0), 0.0))
			var d := Vector3(cos(a) * w, y / r.y, sin(a) * w)
			s.verts.append(c + d * r * float(k[1]))
			s.norms.append((d / r).normalized())
			s.cols.append(k[2])
	for i in 5:
		for j in sides:
			var p := base + i * (sides + 1) + j
			s.idx.append_array([p, p + sides + 1, p + 1, p + 1, p + sides + 1, p + sides + 2])


## A cut crystal: flat facets, light and dark by turns.
func _ice(s: T, root: Vector3, dir: Vector3, length: float, radius: float, from: Color, to: Color, sides := 6, waist := 0.62) -> void:
	dir = dir.normalized()
	var x := dir.cross(Vector3.BACK if absf(dir.z) < 0.8 else Vector3.UP).normalized()
	var z := x.cross(dir).normalized()
	var tip := root + dir * length
	for i in sides:
		var a := TAU * float(i) / float(sides)
		var b := TAU * float(i + 1) / float(sides)
		var oa := x * cos(a) + z * sin(a)
		var ob := x * cos(b) + z * sin(b)
		var n := (oa + ob).normalized()
		var k := 0.1 if i % 2 == 0 else -0.06
		var c0 := _shade(from, k)
		var c1 := _shade(from.lerp(to, 0.6), k)
		var c2 := _shade(to, k)
		var base := s.verts.size()
		for q: Array in [[root + oa * radius * 0.72, c0], [root + ob * radius * 0.72, c0], [root + dir * length * waist + oa * radius, c1], [root + dir * length * waist + ob * radius, c1]]:
			s.verts.append(q[0]); s.norms.append(n); s.cols.append(q[1])
		s.idx.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
		var up := (n + dir * 0.6).normalized()
		for q: Array in [[root + dir * length * waist + oa * radius, c1], [root + dir * length * waist + ob * radius, c1], [tip, c2]]:
			s.verts.append(q[0]); s.norms.append(up); s.cols.append(_shade(q[1], 0.08))
		s.idx.append_array([base + 4, base + 5, base + 6])


func _shade(c: Color, k: float) -> Color:
	return c.lightened(k) if k >= 0.0 else c.darkened(-k)


## Locks of fur round a body: a ring of tufts at height c.y, falling and standing out.
func _furs(s: T, c: Vector3, rx: float, rz: float, count: int, length: float, size: Vector2, from: Color, to: Color, out := 0.45, shift := 0.0, a0 := 0.0, a1 := TAU) -> void:
	for i in count:
		var a := lerpf(a0, a1, (float(i) + shift) / float(count))
		var o := Vector3(cos(a), 0, sin(a))
		s.tuft(c + Vector3(o.x * rx, 0, o.z * rz), Vector3(o.x * out, -1, o.z * out), Vector3(o.x, 0.1, o.z) * 0.12, length * (1.0 + 0.16 * sin(float(i) * 2.4)), size, from, to, o, 3, 4)


func _flower(s: T, at: Vector3, n: Vector3, size: float, petal: Color, deep: Color, heart: Color, petals := 7) -> void:
	n = n.normalized()
	var x := n.cross(Vector3.BACK if absf(n.z) < 0.8 else Vector3.UP).normalized()
	var y := x.cross(n).normalized()
	for i in petals:
		var a := TAU * float(i) / float(petals)
		var o := x * cos(a) + y * sin(a)
		_quill(s, at + o * size * 0.1, o + n * 0.45, -n * 0.12, size, Vector2(size * 0.34, size * 0.09), [[0.0, deep], [0.42, petal]], n, 5)
	s.ball(at + n * size * 0.14, Vector3.ONE * size * 0.27, heart.lightened(0.2), heart, 8, 5)


## Three soft toes or fingertips round a paw.
func _toes(s: T, c: Vector3, spread: float, r: Vector3, top: Color, low: Color) -> void:
	for k in 3:
		s.ball(c + Vector3((float(k) - 1.0) * spread, 0, -absf(float(k) - 1.0) * r.z * 0.35), r, top, low, 7, 4)


# --- the desert ----------------------------------------------------------------------------

## A hoopoe: barred crest and wings, a great curved bill, a pharaoh's collar.
func sand_birb(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("ffe0a0")
	var coat := Color("e0803a")
	var low := Color("b04e26")
	var ink := Color("3a2636")
	var pale := Color("ead6b0")
	var bill := Color("e8a030")
	var bill_low := Color("a85a1e")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.17, 0.32, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.06, 0), hip + Vector3(0, -0.06, 0)], [Vector2.ONE * 0.12, Vector2.ONE * 0.085], [coat, low], 10)
		s.limb([hip + Vector3(0, -0.08, 0), hip + Vector3(side * 0.01, -0.26, 0.02)], [Vector2.ONE * 0.048], [bill, bill_low], 8)
		for k in 3:
			var a := (float(k) - 1.0) * 0.55
			s.limb([hip + Vector3(0, -0.275, 0.02), hip + Vector3(sin(a) * 0.17, -0.285, 0.02 + cos(a) * 0.19)], [Vector2.ONE * 0.048, Vector2.ONE * 0.035], [bill, bill_low], 7)
		s.limb([hip + Vector3(0, -0.275, 0.0), hip + Vector3(0, -0.285, -0.11)], [Vector2.ONE * 0.04, Vector2.ONE * 0.03], [bill, bill_low], 7)
	s.bone("chest", "body", Vector3(0, 0.36, 0))
	var c := Vector3(0, 0.58, -0.02)
	var r := Vector3(0.37, 0.34, 0.38)
	s.ball(c, r, coat, low, 18, 10)
	s.patch(c, r, 0, -18, T.circle(0.62, 0.66, 18), pale, Color("d0a878"), 0.01)
	s.bone("tail", "chest", Vector3(0, 0.56, -0.32))
	for i in 5:
		var a := (float(i) - 2.0) * 0.3
		_quill(s, Vector3(sin(a) * 0.07, 0.56 - absf(a) * 0.03, -0.3), Vector3(sin(a) * 2.3, 1.5, -cos(a) * 0.8), Vector3(0, 0.1, 0), 0.5, Vector2(0.1, 0.028), [[0.0, ink], [0.5, pale], [0.66, ink]], Vector3(0, 0.5, 1).normalized())
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.33, 0.72, -0.02)
		s.bone("wing_" + tag, "chest", sh)
		for i in 5:
			var t := float(i) / 4.0
			_quill(s, sh + Vector3(side * 0.03, -0.02 - t * 0.02, 0.1 - t * 0.17), Vector3(side * (0.42 + 0.1 * t), -1.0 + t * 0.35, -0.12 - t * 0.55), Vector3(side * 0.1, 0.12, -0.05), 0.46 + t * 0.1, Vector2(0.095, 0.03), [[0.0, ink], [0.32, pale], [0.45, ink], [0.62, pale], [0.76, ink]], Vector3(side, 0.3, 0))
		s.ball(sh + Vector3(side * 0.035, -0.04, 0), Vector3(0.1, 0.14, 0.17), coat.lightened(0.08), low, 12, 8)
	# The collar of a pharaoh's bird.
	s.bone("chest")
	s.gloss(0.35)
	_stripes(s, [[0.91, 0.24, 0.24, 0.02, GOLD], [0.875, 0.31, 0.32, 0.02, LAPIS], [0.825, 0.36, 0.38, 0.02, TURQ], [0.775, 0.385, 0.405, 0.02, GOLD], [0.745, 0.392, 0.412, 0.02, GOLD_LOW], [0.73, 0.35, 0.37, 0.02, GOLD_LOW]], 24)
	s.ball(Vector3(0, 0.78, 0.435), Vector3(0.05, 0.06, 0.03), Color("ff6a4a"), Color("b82434"), 10, 6)
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 0.88, 0.02))
	var hc := Vector3(0, 1.16, 0.05)
	var hr := Vector3(0.47, 0.4, 0.4)
	s.ball(hc, hr, coat.lightened(0.08), coat.lerp(low, 0.4), 20, 12)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 36, -8, T.circle(0.44, 0.42, 14), pale, Color("d8b488"), 0.006)
	s.eyes("head", hc, hr * 1.01, 35, 4, 0.142, Color("7a3410"), Color("ffb428"), "angry", low)
	# The bill, and its lower half on the jaw.
	s.gloss(0.35)
	s.spike(Vector3(0, 1.08, 0.36), Vector3(0, 0.02, 1), Vector3(0, -0.34, 0), 0.5, 0.115, bill, ink, 7, 10)
	s.bone("jaw", "head", Vector3(0, 1.02, 0.36))
	s.spike(Vector3(0, 1.015, 0.35), Vector3(0, -0.1, 1), Vector3(0, -0.24, 0), 0.36, 0.08, bill_low, ink, 5, 8)
	s.gloss(0.0)
	s.bone("sway_crest", "head", Vector3(0, 1.42, -0.02))
	for i in 7:
		var a := (float(i) - 3.0) * 0.37
		_quill(s, Vector3(sin(a) * 0.17, 1.38 + cos(a) * 0.05, -0.02 - absf(a) * 0.05), Vector3(sin(a) * 1.05, cos(a) * 0.92 + 0.1, -0.24), Vector3(0, 0, -0.2), 0.54 - absf(a) * 0.1, Vector2(0.105, 0.03), [[0.0, coat], [0.62, pale], [0.74, ink]])


## A jackal of the dunes: great dark ears, kohl round its eyes, a crimson kerchief.
func sand_wolf(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("ffe6b0")
	var coat := Color("bc7232")
	var low := Color("8a4626")
	var dark := Color("4c2c30")
	var cream := Color("e4cda2")
	var red := Color("c02c3c")
	var red_low := Color("7e1a34")
	var c := Vector3(0, 0.5, -0.14)
	var r := Vector3(0.25, 0.25, 0.4)
	s.bone("chest", "body", Vector3(0, 0.48, -0.1))
	s.ball(c, r, coat, low, 16, 10)
	s.ball(Vector3(0, 0.52, 0.12), Vector3(0.265, 0.27, 0.24), coat, cream.darkened(0.1), 14, 9)
	# A dark saddle of longer fur down the spine.
	for i in 6:
		var t := float(i) / 5.0
		s.tuft(Vector3(0, 0.7 - absf(t - 0.4) * 0.06, 0.1 - t * 0.56), Vector3(0, 0.55, -1), Vector3(0, -0.35, 0), 0.27, Vector2(0.09, 0.17 - t * 0.03), dark, dark.lightened(0.12), Vector3.RIGHT, 4, 6)
	for front: bool in [true, false]:
		for side: float in [-1.0, 1.0]:
			var tag := ("f" if front else "b") + ("l" if side > 0.0 else "r")
			var hip := Vector3(side * 0.17, 0.42, 0.14 if front else -0.38)
			s.bone("leg_" + tag, "body", hip)
			if not front:
				s.ball(hip + Vector3(side * 0.03, 0.0, 0.03), Vector3(0.13, 0.18, 0.17), coat, low, 10, 7)
			s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.01, -0.16, 0.0 if front else -0.03), hip + Vector3(side * 0.01, -0.3, 0.01)], [Vector2.ONE * 0.115, Vector2.ONE * 0.088, Vector2.ONE * 0.08], [coat, low, dark], 10)
			s.ball(hip + Vector3(side * 0.01, -0.345, 0.045), Vector3(0.1, 0.075, 0.125), dark.lightened(0.08), dark, 12, 7)
			_toes(s, hip + Vector3(side * 0.01, -0.36, 0.14), 0.055, Vector3(0.036, 0.036, 0.04), dark.lightened(0.2), dark)
	# The brush.
	var tp := [Vector3(0, 0.56, -0.46), Vector3(0, 0.66, -0.64), Vector3(0, 0.82, -0.8), Vector3(0, 1.0, -0.86), Vector3(0, 1.15, -0.8), Vector3(0, 1.32, -0.64)]
	s.flex(["tail", "tail2"], "chest", tp, [Vector2.ONE * 0.075, Vector2.ONE * 0.13, Vector2.ONE * 0.175, Vector2.ONE * 0.165, Vector2.ONE * 0.105, Vector2.ONE * 0.01], [low, coat, coat, dark, dark, dark], 11)
	s.bone("neck", "chest", Vector3(0, 0.66, 0.16))
	s.tube([Vector3(0, 0.56, 0.12), Vector3(0, 0.84, 0.24)], [Vector2.ONE * 0.2, Vector2.ONE * 0.19], [coat], 14)
	s.ring(Vector3(0, 0.67, 0.19), Vector3(0, 1, 0.35), 0.21, 0.075, red, red_low, 16, 7)
	s.bone("sway_scarf", "neck", Vector3(0, 0.62, 0.38))
	s.plate(PackedVector2Array([Vector2(-0.2, 0.06), Vector2(-0.1, 0.1), Vector2(0.1, 0.1), Vector2(0.2, 0.06), Vector2(0.09, -0.13), Vector2(0, -0.23), Vector2(-0.09, -0.13)]), Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.58, 0.41)), 0.03, red.lightened(0.05), red_low, GOLD, 0.03)
	s.gloss(0.5)
	s.ball(Vector3(0, 0.55, 0.465), Vector3(0.05, 0.05, 0.025), GOLD.lightened(0.25), GOLD_LOW, 10, 6)
	s.gloss(0.0)
	s.bone("head", "neck", Vector3(0, 0.8, 0.22))
	var hc := Vector3(0, 1.03, 0.28)
	var hr := Vector3(0.39, 0.33, 0.33)
	s.ball(hc, hr, coat.lightened(0.05), coat, 20, 12)
	s.patch(hc, hr * 1.004, 0, 62, T.leaf(0.7, 0.2, 5), dark.lerp(coat, 0.35), dark.lerp(coat, 0.1), 0.01, 2)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.patch(hc, hr, side * 32, -26, T.circle(0.44, 0.34, 16), cream, cream, 0.007)
		s.patch(hc, hr, side * 20, 38, T.circle(0.1, 0.075, 12), cream, cream, 0.008, 2)
		for k in 3:
			s.tuft(hc + Vector3(side * 0.31, -0.06 - 0.075 * float(k), 0.02), Vector3(side, -0.35 - 0.25 * float(k), -0.2), Vector3(0, 0.1, -0.2), 0.25 - 0.03 * float(k), Vector2(0.08, 0.06), coat, cream, Vector3.BACK, 4, 6)
		s.bone("ear_" + tag, "head", hc + Vector3(side * 0.2, 0.24, -0.04))
		var lean := Vector3(side * 0.42, 1, -0.12).normalized()
		var x := lean.cross(Vector3(side * 0.35, 0, 1).normalized()).normalized()
		var at := Transform3D(Basis(x, lean, x.cross(lean)), hc + Vector3(side * 0.2, 0.18, -0.04))
		s.plate(T.leaf(0.56, 0.155, 8), at, 0.07, dark, coat, dark, 0.045)
		s.plate(T.leaf(0.4, 0.092, 7), at.translated_local(Vector3(0, 0.06, 0.062)), 0.02, Color("d88878"), Color("b05c5c"), dark, 0.012)
		s.bone("head")
	s.gloss(0.5)
	s.ring(hc + Vector3(0.42, 0.4, 0.0), Vector3(1, 0.2, 0.3), 0.055, 0.016, GOLD.lightened(0.2), GOLD_LOW, 12, 5)
	s.gloss(0.0)
	s.ball(Vector3(0, 0.945, 0.58), Vector3(0.165, 0.115, 0.18), cream, cream.darkened(0.06), 16, 9)
	s.ball(Vector3(0, 1.0, 0.72), Vector3(0.07, 0.05, 0.05), Color("5a3440"), Color("2a1620"), 12, 7)
	s.bone("jaw", "head", Vector3(0, 0.9, 0.46))
	s.ball(Vector3(0, 0.865, 0.56), Vector3(0.125, 0.055, 0.15), cream.darkened(0.08), cream.darkened(0.18), 14, 7)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.895, 0.565), Vector3(0.115, 0.03, 0.14), Color("c84c60"), Color("5a1428"), 12, 5)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.spike(Vector3(side * 0.1, 0.9, 0.67), Vector3(0, -1, 0.05), Vector3.ZERO, 0.09, 0.027, Color("f4ead4"), Color.WHITE, 3, 6)
	s.eyes("head", hc, hr, 32, 6, 0.13, Color("a8480c"), Color("ffc638"), "angry", low)


## A burly cactus: ribbed barrel, mitts like boulders, flowers in its hair. It whirls and
## its thorns fly.
func giant_cactus(s: T) -> void:
	s.rig = "biped"
	s.strike = "spin"
	s.rim = Color("d8ffb0")
	var top := Color("4aa04c")
	var low := Color("1f6a4c")
	var thorn := Color("f0d890")
	var pink := Color("e83c8c")
	var pink_low := Color("a01c68")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.28, 0.36, 0)
		s.bone("leg_" + tag, "body", hip)
		_ribbed(s, [[hip + Vector3(0, 0.12, 0), 0.2], [hip + Vector3(side * 0.01, -0.04, 0), 0.235], [hip + Vector3(side * 0.02, -0.22, 0.02), 0.24], [hip + Vector3(side * 0.02, -0.33, 0.02), 0.2], [hip + Vector3(side * 0.02, -0.36, 0.02), 0.02]], 7, 0.1, top, low)
		_toes(s, hip + Vector3(side * 0.03, -0.29, 0.22), 0.12, Vector3(0.075, 0.07, 0.08), top.lightened(0.1), low)
	s.bone("chest", "body", Vector3(0, 0.42, 0))
	var body := s.tris()
	var rows := []
	for k: Array in [[0.24, 0.1], [0.26, 0.34], [0.34, 0.5], [0.5, 0.6], [0.7, 0.63], [0.92, 0.61], [1.12, 0.585], [1.32, 0.56], [1.5, 0.5], [1.64, 0.4], [1.73, 0.26], [1.77, 0.05]]:
		rows.append([Vector3(0, k[0], 0), k[1]])
	_ribbed(s, rows, 13, 0.085, top, low, true)
	var c := Vector3(0, 1.16, 0)
	var r := Vector3(0.58, 0.55, 0.55)
	s.cling(body)
	s.eyes("chest", c, r, 25, 12, 0.165, Color("7a4a08"), Color("ffd23c"), "angry", low.darkened(0.1))
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, side * 25, 35, PackedVector2Array([Vector2(-0.24 * side, -0.1), Vector2(0.0, 0.02), Vector2(0.28 * side, 0.12)]), 0.055, Color("174a3c"))
	s.cheeks(c, r, 46, -12, 0.13, Color("e87a7a"))
	# A wide grin with two lower teeth.
	s.paint(T.UNLIT)
	var grin := PackedVector2Array()
	for i in 9:
		var t := float(i) / 8.0 * 2.0 - 1.0
		grin.append(Vector2(t * 0.34, 0.06 * t * t))
	for i in range(8, -1, -1):
		var t := float(i) / 8.0 * 2.0 - 1.0
		grin.append(Vector2(t * 0.34, 0.06 * t * t - 0.21 * sqrt(maxf(1.0 - t * t, 0.0))))
	s.patch(c, r, 0, -14, grin, Color("5a1830"), Color("a03048"), 0.012)
	for k: Array in [[-0.17, 1.0], [0.17, 1.0]]:
		s.patch(c, r, 0, -14, PackedVector2Array([Vector2(float(k[0]) - 0.065, -0.15), Vector2(float(k[0]) + 0.065, -0.15), Vector2(float(k[0]) + 0.02, 0.03), Vector2(float(k[0]) - 0.02, 0.03)]), Color("fff8e4"), Color("f0e2c0"), 0.03, 1)
	s.paint(T.LIT)
	s.cling()
	# Thorns down the ribs.
	for i in 13:
		var a := TAU * float(i) / 13.0 + PI * 0.5
		for k: Array in [[0.44, 0.585], [0.86, 0.64], [1.3, 0.575]]:
			var o := Vector3(cos(a), 0, sin(a))
			if o.z > 0.55 and float(k[0]) > 0.6:
				continue
			_thorn(s, Vector3(o.x * float(k[1]), float(k[0]) + 0.05 * float(i % 2), o.z * float(k[1])), o, 0.15, thorn)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.56, 0.98, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.34, -0.3, 0.14)
		_ribbed(s, [[sh + Vector3(-side * 0.12, 0.05, 0), 0.12], [sh + Vector3(side * 0.02, 0.03, 0), 0.19], [sh + Vector3(side * 0.18, -0.08, 0.04), 0.19], [wrist, 0.17]], 7, 0.09, top, low.lerp(top, 0.4))
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var hand := wrist + Vector3(side * 0.05, -0.14, 0.06)
		_ribbed(s, [[hand + Vector3(0, 0.27, 0), 0.03], [hand + Vector3(0, 0.23, 0), 0.16], [hand + Vector3(0, 0.08, 0), 0.265], [hand + Vector3(0, -0.08, 0), 0.265], [hand + Vector3(0, -0.21, 0), 0.17], [hand + Vector3(0, -0.25, 0), 0.02]], 8, 0.09, top.lightened(0.06), low.lerp(top, 0.25))
		s.ball(hand + Vector3(-side * 0.2, 0.06, 0.12), Vector3(0.1, 0.15, 0.11), top.lightened(0.1), low, 8, 6)
		for i in 9:
			var a := TAU * float(i) / 9.0
			var o := Vector3(cos(a), 0, sin(a))
			if o.x * side > -0.4:
				_thorn(s, hand + o * 0.255 + Vector3(0, 0.03 if i % 2 == 0 else -0.1, 0), o + Vector3(0, -0.1, 0), 0.13, thorn)
		if side > 0.0:
			s.bone("arm_" + tag)
			_flower(s, sh + Vector3(side * 0.1, 0.17, 0.06), Vector3(side * 0.4, 1, 0.4), 0.17, pink, pink_low, Color("ffc830"), 6)
	# The hair: a great bloom between two young shoots.
	s.bone("sway_bloom", "chest", Vector3(0, 1.72, 0))
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 0.34, 1.6, -0.02)
		_ribbed(s, [[at + Vector3(-side * 0.1, -0.1, 0), 0.09], [at + Vector3(side * 0.06, -0.01, 0), 0.11], [at + Vector3(side * 0.12, 0.13, 0), 0.115], [at + Vector3(side * 0.12, 0.25, 0), 0.08], [at + Vector3(side * 0.12, 0.29, 0), 0.01]], 5, 0.1, top.lightened(0.12), top)
	_flower(s, Vector3(0, 1.75, 0.02), Vector3(0, 1, 0.42), 0.36, pink, pink_low, Color("ffc830"), 8)
	_flower(s, Vector3(0.46, 1.86, 0.0), Vector3(0.1, 1, 0.3), 0.13, Color("ffb038"), Color("e06a1c"), Color("fff0a0"), 5)


## One spine and two short ones beside it.
func _thorn(s: T, at: Vector3, out: Vector3, length: float, col: Color) -> void:
	s.spike(at, out, Vector3.ZERO, length, 0.024, col.darkened(0.15), Color("fff6d8"), 1, 4)
	var side := out.cross(Vector3.UP).normalized()
	for k: float in [-1.0, 1.0]:
		s.spike(at, out + side * k * 0.8 + Vector3(0, 0.3, 0), Vector3.ZERO, length * 0.6, 0.018, col.darkened(0.15), Color("fff6d8"), 1, 4)


## A cactus's skin over rows [centre, radius]: `ribs` round folds, `depth` of the radius
## deep, darker in the folds. With `face`, smooth in front where the face lies.
func _ribbed(s: T, rows: Array, ribs: int, depth: float, top: Color, low: Color, face := false) -> void:
	var sides := ribs * 4
	var first := s.verts.size()
	var rings := []
	var lo := INF
	var hi := -INF
	for k: Array in rows:
		lo = minf(lo, (k[0] as Vector3).y)
		hi = maxf(hi, (k[0] as Vector3).y)
	for i in rows.size():
		var at: Vector3 = rows[i][0]
		var along := ((rows[mini(i + 1, rows.size() - 1)][0] as Vector3) - (rows[maxi(i - 1, 0)][0] as Vector3)).normalized()
		var u := along.cross(Vector3.BACK).normalized() * float(rows[i][1])
		var w := u.cross(along).normalized() * float(rows[i][1])
		rings.append({"c": at, "u": u, "w": w, "col": low.lerp(top, (at.y - lo) / maxf(hi - lo, 0.001))})
	s.loft(rings, sides)
	for i in rows.size():
		var at: Vector3 = rows[i][0]
		for j in sides + 1:
			var v := first + i * (sides + 1) + j
			var out := s.verts[v] - at
			var wave := cos(TAU * float(j % sides) / 4.0)
			var keep := 1.0
			if face:
				keep = 1.0 - smoothstep(0.35, 0.72, out.normalized().z) * smoothstep(0.55, 0.8, at.y) * (1.0 - smoothstep(1.48, 1.62, at.y))
			var fold := (1.0 - wave) * 0.5 * keep
			s.verts[v] = at + out * (1.0 - depth * fold * 1.6)
			s.cols[v] = s.cols[v].darkened(0.34 * fold).lightened(0.1 * (1.0 - fold) * keep)


## A mummy dinosaur: linen round its brow, arm and tail, turquoise plates, a scarab.
func sand_dino(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("ffd8a0")
	var coat := Color("c4683a")
	var low := Color("8a3c30")
	var cream := Color("e6c890")
	var cream_low := Color("c08c54")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.27, 0.46, -0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.03, -0.02, 0.02), Vector3(0.21, 0.27, 0.26), coat, low, 12, 8)
		s.limb([hip + Vector3(side * 0.04, -0.14, 0.0), hip + Vector3(side * 0.04, -0.3, 0.02)], [Vector2.ONE * 0.14, Vector2.ONE * 0.125], [coat, low], 10)
		s.ball(hip + Vector3(side * 0.04, -0.375, 0.1), Vector3(0.17, 0.095, 0.24), coat, low, 12, 6)
		for k in 3:
			s.spike(hip + Vector3(side * 0.04 + (float(k) - 1.0) * 0.1, -0.4, 0.27), Vector3((float(k) - 1.0) * 0.25, -0.1, 1), Vector3(0, -0.1, 0), 0.12, 0.05, Color("f0e0bc"), Color.WHITE, 3, 7)
		if side < 0.0:
			_band(s, hip + Vector3(side * 0.04, -0.2, 0.01), Vector3(0.165, 0.02, 0), Vector3(0, 0.02, 0.17), 0.075, LINEN, LINEN_LOW, 11)
			_band(s, hip + Vector3(side * 0.04, -0.27, 0.02), Vector3(0.16, -0.02, 0), Vector3(0, 0.01, 0.165), 0.07, LINEN.darkened(0.05), LINEN_LOW, 11)
	s.bone("chest", "body", Vector3(0, 0.46, 0))
	var c := Vector3(0, 0.76, 0)
	var r := Vector3(0.44, 0.47, 0.42)
	s.ball(c, r, coat, low, 20, 11)
	s.patch(c, r, 0, -8, T.circle(0.66, 0.84, 20), cream, cream_low, 0.012, 4)
	for i in 3:
		s.line_on(c, r, 0, 2 - i * 20, T.arc(0.5 - absf(float(i) - 0.6) * 0.07, 0.05), 0.012, cream_low.darkened(0.15))
	# Stripes on the flanks.
	for side: float in [-1.0, 1.0]:
		for k: Array in [[86, 26], [98, 2], [88, -22]]:
			s.patch(c, r, side * float(k[0]), k[1], PackedVector2Array([Vector2(-0.24 * side, 0.02), Vector2(0.0, 0.1), Vector2(0.3 * side, 0.08), Vector2(0.3 * side, -0.05), Vector2(0.0, -0.03)]), low.darkened(0.12), low.darkened(0.12), 0.008, 2)
	# The tail, half unwrapped.
	var tp := [Vector3(0, 0.6, -0.28), Vector3(0, 0.44, -0.55), Vector3(0.02, 0.32, -0.82), Vector3(0.1, 0.3, -1.08), Vector3(0.2, 0.4, -1.28), Vector3(0.26, 0.54, -1.36)]
	s.flex(["tail", "tail2", "tail3"], "chest", tp, [Vector2.ONE * 0.31, Vector2.ONE * 0.24, Vector2.ONE * 0.175, Vector2.ONE * 0.12, Vector2.ONE * 0.075, Vector2.ONE * 0.012], [coat, coat, coat.lerp(low, 0.3), coat.lerp(low, 0.5), low, low], 11)
	s.bone("tail3")
	_band(s, Vector3(0.09, 0.305, -1.05), Vector3(0.14, 0.02, 0.03), Vector3(0, 0.145, 0), 0.08, LINEN, LINEN_LOW, 12)
	_band(s, Vector3(0.135, 0.33, -1.15), Vector3(0.115, -0.02, 0.05), Vector3(0.0, 0.12, 0.02), 0.07, LINEN.darkened(0.06), LINEN_LOW, 12)
	# Turquoise plates, two by two sizes, from the nape to the tail.
	for k: Array in [["chest", Vector3(0, 1.1, -0.27), 0.26, 0.5], ["chest", Vector3(0, 0.88, -0.4), 0.3, 0.9], ["tail", Vector3(0, 0.74, -0.52), 0.26, 0.75], ["tail2", Vector3(0.01, 0.52, -0.78), 0.21, 0.6], ["tail3", Vector3(0.08, 0.4, -1.0), 0.15, 0.4]]:
		s.bone(k[0])
		_plate_back(s, k[1], k[2], k[3])
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.37, 0.94, 0.16)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.11, -0.11, 0.08), sh + Vector3(side * 0.08, -0.17, 0.24)], [Vector2.ONE * 0.105, Vector2.ONE * 0.09, Vector2.ONE * 0.08], [coat, coat, low], 10, Vector3.BACK)
		if side > 0.0:
			_band(s, sh + Vector3(side * 0.1, -0.135, 0.13), Vector3(0.105, 0, 0.0), Vector3(0, 0.1, 0.055), 0.09, LINEN, LINEN_LOW, 12)
		for k in 2:
			s.spike(sh + Vector3(side * 0.08 + (float(k) - 0.5) * 0.08, -0.18, 0.3), Vector3((float(k) - 0.5) * 0.4, -0.5, 1), Vector3(0, -0.3, 0), 0.11, 0.035, Color("f0e0bc"), Color.WHITE, 3, 6)
	# The scarab.
	s.bone("chest")
	s.gloss(0.5)
	s.ring(Vector3(0, 1.08, 0.07), Vector3(0, 1, 0.42), 0.35, 0.03, GOLD.lightened(0.1), GOLD_LOW, 18, 5)
	s.ball(Vector3(0, 0.93, 0.41), Vector3(0.075, 0.085, 0.045), TURQ.lightened(0.25), TURQ.darkened(0.2), 12, 7)
	for side: float in [-1.0, 1.0]:
		_quill(s, Vector3(side * 0.05, 0.92, 0.41), Vector3(side, 0.32, -0.12), Vector3(0, 0.1, -0.1), 0.17, Vector2(0.05, 0.016), [[0.0, GOLD], [0.6, LAPIS]])
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 1.12, 0.06))
	s.tube([Vector3(0, 1.0, 0.0), Vector3(0, 1.3, 0.08)], [Vector2.ONE * 0.3, Vector2.ONE * 0.29], [coat], 16)
	var hc := Vector3(0, 1.48, 0.12)
	var hr := Vector3(0.45, 0.4, 0.41)
	s.ball(hc, hr, coat.lightened(0.06), coat, 20, 12)
	var sc := Vector3(0, 1.36, 0.45)
	s.ball(sc, Vector3(0.33, 0.205, 0.32), coat.lightened(0.08), coat, 18, 10)
	s.bone("jaw", "head", Vector3(0, 1.28, 0.24))
	s.ball(Vector3(0, 1.225, 0.41), Vector3(0.29, 0.12, 0.31), cream, cream_low, 18, 8)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.285, 0.43), Vector3(0.26, 0.06, 0.28), Color("b83c50"), Color("5a1428"), 14, 6)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		s.spike(Vector3(side * 0.2, 1.27, 0.61), Vector3(side * 0.15, 1, 0.12), Vector3.ZERO, 0.11, 0.036, Color("f4ead4"), Color.WHITE, 3, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.12, 0.1, 0.25), Vector3(0.032, 0.024, 0.02), Color("5a2420"), Color("5a2420"), 8, 5)
		s.paint(T.LIT)
		for k: Array in [[0.09, 0.31, 0.1], [0.22, 0.2, 0.08]]:
			s.spike(sc + Vector3(side * float(k[0]), -0.11, float(k[1])), Vector3(0, -1, 0.05), Vector3.ZERO, k[2], 0.032, Color("f4ead4"), Color.WHITE, 2, 6)
		s.patch(hc, hr, side * 62, -14, T.circle(0.16, 0.1, 12), Color("e8866a"), Color("e8866a"), 0.008, 2)
	s.eyes("head", hc, hr, 33, 5, 0.148, Color("0c5a5c"), Color("38d8c0"), "angry", low)
	# Linen across the brow, its end flying loose.
	_wrap(s, hc, hr, 0.15, 0.25, 0.035, 0.4, 1.035, LINEN)
	_wrap(s, hc, hr, 0.215, 0.305, -0.04, 1.2, 1.05, LINEN.darkened(0.07))
	_wrap(s, hc, hr, 0.29, 0.355, 0.022, 0.2, 1.04, LINEN.lightened(0.05))
	s.bone("sway_linen", "head", hc + Vector3(0.3, 0.24, -0.26))
	for k: Array in [[Vector3(0.5, 0.1, -1), 0.46], [Vector3(0.9, -0.35, -0.7), 0.34]]:
		_quill(s, hc + Vector3(0.24, 0.2, -0.24), k[0], Vector3(0, -0.5, 0), k[1], Vector2(0.07, 0.018), [[0.0, LINEN], [0.5, LINEN.darkened(0.08)]], Vector3(0.5, 0, 1).normalized())
	s.bone("head")
	for i in 3:
		_plate_back(s, hc + Vector3(0, 0.36 - 0.13 * float(i * i) * 0.5, -0.02 - 0.17 * float(i)), 0.27 - 0.02 * float(i), 0.12 + 0.36 * float(i))


## A turquoise plate on the spine at `at`, leaning back by `lean`.
func _plate_back(s: T, at: Vector3, size: float, lean: float) -> void:
	var y := Vector3(0, cos(lean), -sin(lean))
	var shape := PackedVector2Array([Vector2(-0.42, -0.2), Vector2(0.42, -0.2), Vector2(0.5, 0.25), Vector2(0.24, 0.72), Vector2(0, 1.0), Vector2(-0.24, 0.72), Vector2(-0.5, 0.25)])
	for i in shape.size():
		shape[i] *= size
	s.plate(shape, Transform3D(Basis(y.cross(Vector3.RIGHT), y, Vector3.RIGHT), at), size * 0.28, TURQ.lightened(0.12), TURQ.darkened(0.3), TURQ.darkened(0.15), size * 0.16)


## A little old wizard on a flying carpet above a whirl of sand.
func desert_wizard(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("ffe0b0")
	var robe := Color("6a3fa8")
	var robe_low := Color("3a2470")
	var skin := Color("bc7a4c")
	var skin_low := Color("94552f")
	var white := Color("d6d2dc")
	var white_low := Color("a49cb8")
	var sand := Color("c8843a")
	# The whirl.
	s.bone("spin_sand", "body", Vector3.ZERO)
	# A small twister: a leaning funnel in rolls, light over dark, two gusts round it.
	var rolls := []
	for i in 17:
		var t := float(i) / 16.0
		var bulge := absf(sin(PI * t * 4.0))
		var R := (0.07 + 0.36 * pow(t, 1.2)) * (0.84 + 0.2 * bulge)
		rolls.append({"c": Vector3(0.05 * sin(t * 7.0), 0.6 * t, 0.05 * cos(t * 6.0)), "u": Vector3(R, 0, 0), "w": Vector3(0, 0, R), "col": sand.darkened(0.38).lerp(sand.lightened(0.16), bulge)})
	s.loft(rolls, 11)
	for k: Array in [[0.12, 0.3, 0.3], [0.36, 0.44, 3.4]]:
		var path := []
		var radii := []
		for i in 9:
			var t := float(i) / 8.0
			var a := float(k[2]) + TAU * 0.5 * t
			path.append(Vector3(cos(a) * float(k[1]), float(k[0]) + 0.08 * t, sin(a) * float(k[1])))
			var w := 0.032 * sin(PI * clampf(t * 0.94 + 0.03, 0.0, 1.0))
			radii.append(Vector2(w, w))
		s.tube(path, radii, [sand.lightened(0.3)], 5, Vector3.UP)
	for i in 5:
		var a := TAU * float(i) / 5.0
		s.ball(Vector3(cos(a) * (0.42 + 0.12 * float(i % 2)), 0.1 + 0.07 * float(i % 3), sin(a) * (0.42 + 0.12 * float(i % 2))), Vector3.ONE * (0.04 + 0.014 * float(i % 2)), sand.lightened(0.1), sand.darkened(0.25), 6, 4)
	s.bone("body")
	var above := s.verts.size()
	_carpet(s)
	# The body sits cross-legged.
	s.bone("chest", "body", Vector3(0, 0.56, 0))
	_stripes(s, [[0.5, 0.36, 0.33, 0.0, robe_low], [0.58, 0.385, 0.35, 0.0, robe_low], [0.7, 0.34, 0.31, 0.0, robe], [0.86, 0.28, 0.25, 0.0, robe], [1.0, 0.2, 0.18, 0.01, robe], [1.06, 0.1, 0.1, 0.02, robe]], 14)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.27, 0.57, 0.17), Vector3(0.2, 0.11, 0.17), robe, robe_low, 10, 6, Basis(Vector3.UP, side * -0.5))
		s.ball(Vector3(-side * 0.1, 0.55, 0.36), Vector3(0.12, 0.07, 0.08), Color("d88a28"), Color("a0541c"), 8, 4)
		s.spike(Vector3(-side * 0.18, 0.56, 0.37), Vector3(-side, 0.35, 0.15), Vector3(side * 0.35, 0.6, 0), 0.15, 0.045, Color("d88a28"), GOLD.lightened(0.3), 4, 6)
	s.ring(Vector3(0, 0.72, 0.0), Vector3.UP, 0.32, 0.05, Color("d8a030"), GOLD_LOW, 16, 6, 0.92)
	s.gloss(0.5)
	s.ball(Vector3(0, 0.72, 0.33), Vector3(0.07, 0.065, 0.04), Color("48e0c8"), TURQ.darkened(0.2), 10, 6)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.24, 0.93, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.31, -0.16, 0.16)
		s.limb([sh + Vector3(-side * 0.03, 0, 0), sh.lerp(wrist, 0.5) + Vector3(side * 0.03, -0.02, 0)], [Vector2.ONE * 0.115, Vector2.ONE * 0.12], [robe], 10, Vector3.BACK)
		s.tube([sh.lerp(wrist, 0.4) + Vector3(side * 0.02, -0.02, 0), wrist], [Vector2.ONE * 0.11, Vector2.ONE * 0.16], [robe, robe.darkened(0.1)], 11, Vector3.BACK)
		s.tube([wrist - (wrist - sh).normalized() * 0.02, wrist + (wrist - sh).normalized() * 0.025], [Vector2.ONE * 0.168], [GOLD], 11, Vector3.BACK)
		s.tube([wrist + (wrist - sh).normalized() * 0.02, wrist], [Vector2.ONE * 0.165, Vector2.ONE * 0.01], [robe_low.darkened(0.3)], 11, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.03, -0.02, 0.05), Vector3(0.085, 0.08, 0.085), skin, skin_low, 9, 5)
		s.ball(wrist + Vector3(side * 0.0, 0.06, 0.08), Vector3(0.035, 0.05, 0.035), skin, skin_low, 7, 4)
		if side < 0.0:
			_hourglass(s, wrist + Vector3(-0.04, -0.02, 0.1))
	# The head.
	s.bone("head", "chest", Vector3(0, 1.02, 0.03))
	var hc := Vector3(0, 1.26, 0.06)
	var hr := Vector3(0.35, 0.3, 0.31)
	s.ball(hc, hr, skin.lightened(0.05), skin, 17, 10)
	for side: float in [-1.0, 1.0]:
		s.ball(hc + Vector3(side * 0.35, -0.02, -0.02), Vector3(0.05, 0.085, 0.06), skin, skin_low, 7, 4)
		s.gloss(0.5)
		s.ball(hc + Vector3(side * 0.37, -0.12, 0.0), Vector3.ONE * 0.032, GOLD.lightened(0.3), GOLD_LOW, 6, 4)
		s.gloss(0.0)
	s.eyes("head", hc, hr, 29, 4, 0.112, Color("4a1c7a"), Color("c070ff"))
	s.cheeks(hc, hr, 48, -16, 0.14, Color("e07858"))
	# Moustache and beard.
	s.bone("sway_beard", "head", hc + Vector3(0, -0.14, 0.24))
	for k: Array in [[0.0, 0.52, 0.12, 0.3], [-0.12, 0.4, 0.1, 0.27], [0.12, 0.4, 0.1, 0.27], [-0.22, 0.28, 0.085, 0.2], [0.22, 0.28, 0.085, 0.2]]:
		s.tuft(hc + Vector3(k[0], -0.13, k[3]), Vector3(float(k[0]) * 0.4, -1, 0.3), Vector3(0, 0.0, 0.18), k[1], Vector2(k[2], 0.085), white, white_low, Vector3.BACK, 5, 6)
	s.bone("head")
	s.ball(hc + Vector3(0, -0.055, 0.33), Vector3(0.08, 0.07, 0.075), skin.lightened(0.16), skin, 10, 6)
	for side: float in [-1.0, 1.0]:
		s.limb([hc + Vector3(side * 0.03, -0.12, 0.33), hc + Vector3(side * 0.15, -0.17, 0.32), hc + Vector3(side * 0.28, -0.14, 0.27), hc + Vector3(side * 0.34, -0.04, 0.24)], [Vector2.ONE * 0.05, Vector2.ONE * 0.048, Vector2.ONE * 0.03, Vector2.ONE * 0.014], [white.lightened(0.1), white], 6, Vector3.BACK)
		s.limb([hc + Vector3(side * 0.07, 0.125, 0.315), hc + Vector3(side * 0.18, 0.16, 0.285), hc + Vector3(side * 0.29, 0.13, 0.22)], [Vector2.ONE * 0.028, Vector2.ONE * 0.036, Vector2.ONE * 0.018], [white.lightened(0.1)], 5, Vector3.BACK)
	_turban(s, hc + Vector3(0, 0.22, -0.03))
	# All of it rides high over the wind.
	for i in range(above, s.verts.size()):
		s.verts[i].y += 0.2
	for b: Array in s.bones:
		if b[0] != "body" and b[0] != "spin_sand":
			b[2] = (b[2] as Vector3) + Vector3(0, 0.2, 0)


func _turban(s: T, c: Vector3) -> void:
	var a := Color("22a09a")
	var b := Color("176a7c")
	s.ball(c + Vector3(0, 0.13, 0), Vector3(0.4, 0.25, 0.37), a, b, 14, 6)
	for k: Array in [[0.02, 0.0, 0.33, 0.1], [0.1, 0.34, 0.34, 0.095], [0.1, -0.34, 0.34, 0.095], [0.24, 0.16, 0.25, 0.09]]:
		s.ring(c + Vector3(0, k[0], 0), Vector3(float(k[1]), 1, 0.12), k[2], k[3], a.lightened(0.14), b, 15, 5, 0.92)
	s.gloss(0.55)
	s.spike(c + Vector3(0, 0.3, 0), Vector3.UP, Vector3(0, 0, -0.1), 0.2, 0.1, GOLD, GOLD.lightened(0.3), 3, 8)
	s.ball(c + Vector3(0, 0.12, 0.42), Vector3(0.09, 0.1, 0.05), GOLD.lightened(0.15), GOLD_LOW, 10, 5)
	s.ball(c + Vector3(0, 0.12, 0.45), Vector3(0.058, 0.068, 0.045), Color("ff6070"), Color("b01c40"), 10, 6)
	s.gloss(0.0)
	s.bone("sway_plume", "head", c + Vector3(0, 0.2, 0.4))
	for k: Array in [[0.0, 0.5, 0.075], [-0.2, 0.36, 0.055], [0.2, 0.36, 0.055]]:
		_quill(s, c + Vector3(0, 0.17, 0.4), Vector3(k[0], 1, -0.08), Vector3(float(k[0]) * 0.8, -0.1, -0.35), k[1], Vector2(k[2], 0.022), [[0.0, Color("e8a83c")], [0.45, Color("d83c50")], [0.8, Color("e8a83c")]])
	s.bone("head")


## The staff: gold, an hourglass of burning sand at its top.
func _hourglass(s: T, at: Vector3) -> void:
	var wood := Color("7a4428")
	var top := at + Vector3(0, 0.52, 0.02)
	s.limb([at + Vector3(0, -0.3, -0.02), top + Vector3(0, -0.12, 0)], [Vector2.ONE * 0.03], [wood, wood.lightened(0.15)], 8)
	s.gloss(0.5)
	for y: float in [-0.13, 0.17]:
		s.loft([{"c": top + Vector3(0, y - 0.025, 0), "u": Vector3(0.02, 0, 0), "w": Vector3(0, 0, 0.02), "col": GOLD_LOW}, {"c": top + Vector3(0, y - 0.025, 0), "u": Vector3(0.13, 0, 0), "w": Vector3(0, 0, 0.13), "col": GOLD_LOW}, {"c": top + Vector3(0, y + 0.025, 0), "u": Vector3(0.13, 0, 0), "w": Vector3(0, 0, 0.13), "col": GOLD.lightened(0.1)}, {"c": top + Vector3(0, y + 0.025, 0), "u": Vector3(0.02, 0, 0), "w": Vector3(0, 0, 0.02), "col": GOLD.lightened(0.1)}], 9)
	for i in 3:
		var a := TAU * (float(i) + 0.25) / 3.0
		s.tube([top + Vector3(cos(a) * 0.11, -0.12, sin(a) * 0.11), top + Vector3(cos(a) * 0.11, 0.16, sin(a) * 0.11)], [Vector2.ONE * 0.014], [GOLD], 5)
	s.spike(top + Vector3(0, 0.18, 0), Vector3.UP, Vector3.ZERO, 0.1, 0.045, GOLD, GOLD.lightened(0.4), 2, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.loft([{"c": top + Vector3(0, -0.105, 0), "u": Vector3(0.085, 0, 0), "w": Vector3(0, 0, 0.085), "col": Color("ff9420")}, {"c": top + Vector3(0, -0.05, 0), "u": Vector3(0.08, 0, 0), "w": Vector3(0, 0, 0.08), "col": Color("ffb030")}, {"c": top + Vector3(0, 0.02, 0), "u": Vector3(0.018, 0, 0), "w": Vector3(0, 0, 0.018), "col": Color("ffe880")}, {"c": top + Vector3(0, 0.09, 0), "u": Vector3(0.08, 0, 0), "w": Vector3(0, 0, 0.08), "col": Color("ffb030")}, {"c": top + Vector3(0, 0.145, 0), "u": Vector3(0.085, 0, 0), "w": Vector3(0, 0, 0.085), "col": Color("ff9420")}], 8)
	s.paint(T.LIT)


## A kilim woven cell by cell, its corners curling up.
func _carpet(s: T) -> void:
	var nx := 13
	var nz := 10
	var half := Vector2(0.72, 0.54)
	var red := Color("b8283c")
	var navy := Color("2a2c6c")
	var at := func(u: float, v: float) -> Vector3:
		var e := maxf(absf(u), absf(v))
		return Vector3(u * half.x, 0.5 + 0.035 * sin(u * 4.4 + 0.6) + 0.13 * pow(absf(u * v), 1.6) + 0.03 * pow(e, 6.0), v * half.y)
	for i in nx:
		for j in nz:
			var ex := mini(i, nx - 1 - i)
			var ez := mini(j, nz - 1 - j)
			var e := mini(ex, ez)
			var col := red
			if e == 0:
				col = GOLD
			elif e == 1:
				col = navy if (i + j) % 2 == 0 else TURQ
			elif e == 2:
				col = Color("e2b45c")
			elif (ex + ez) % 3 == 0:
				col = Color("e07a34")
			for under in 2:
				var base := s.verts.size()
				for k: Array in [[i, j], [i + 1, j], [i, j + 1], [i + 1, j + 1]]:
					var u := float(k[0]) / float(nx) * 2.0 - 1.0
					var v := float(k[1]) / float(nz) * 2.0 - 1.0
					var p: Vector3 = at.call(u, v)
					var du: Vector3 = (at.call(u + 0.01, v) as Vector3) - p
					var dv: Vector3 = (at.call(u, v + 0.01) as Vector3) - p
					var n := dv.cross(du).normalized()
					s.verts.append(p + n * (0.022 if under == 0 else -0.022))
					s.norms.append(n if under == 0 else -n)
					s.cols.append(col if under == 0 else Color("7a1c38"))
				s.idx.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
	# A cord closes the hem.
	var hem := []
	for k in 21:
		var t := float(k % 20) / 5.0
		var f := fposmod(t, 1.0) * 2.0 - 1.0
		var uv: Vector2 = [Vector2(f, -1), Vector2(1, f), Vector2(-f, 1), Vector2(-1, -f)][int(t) % 4]
		hem.append(at.call(uv.x, uv.y))
	s.tube(hem, [Vector2.ONE * 0.034], [GOLD.lightened(0.1)], 5, Vector3.UP)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_fringe_" + ("l" if side > 0.0 else "r"), "body", Vector3(side * 0.7, 0.46, 0))
		for k in 6:
			var v := float(k) / 2.5 - 1.0
			var p: Vector3 = at.call(side, v)
			s.tuft(p, Vector3(side * 0.7, -0.7, 0), Vector3(-side * 0.1, -0.3, 0), 0.16, Vector2(0.036, 0.036), GOLD, Color("f0c868"), Vector3.BACK, 2, 5)
	s.bone("body")


## The boss: a winged serpent of the pharaohs, the sun between its horns.
func sand_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("ffe08a")
	s.rim_amount = 0.5
	var gold := Color("d8922a")
	var deep := Color("8e4a1c")
	var belly := Color("f0d49a")
	var belly_low := Color("c88c48")
	# The rising body.
	s.bone("chest", "body", Vector3(0, 1.0, -0.05))
	var rings := []
	for k: Array in [[0.62, 0.27, -0.2], [0.78, 0.31, -0.1], [1.0, 0.36, 0.0], [1.25, 0.41, 0.06], [1.5, 0.42, 0.06], [1.72, 0.36, 0.03], [1.95, 0.28, 0.02], [2.2, 0.24, 0.06], [2.4, 0.23, 0.12]]:
		rings.append({"c": Vector3(0, k[0], k[2]), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.92), "top": belly, "mid": gold, "low": deep})
	s.loft(rings, 18)
	for i in 7:
		var t := float(i) / 6.0
		var y := lerpf(0.72, 1.62, t)
		var row := T.sample([[0.62, 0.27, -0.2], [0.78, 0.31, -0.1], [1.0, 0.36, 0.0], [1.25, 0.41, 0.06], [1.5, 0.42, 0.06], [1.72, 0.36, 0.03], [1.95, 0.28, 0.02]], y)
		var path := []
		var R: float = row[1]
		for j in 5:
			var a := (float(j) / 4.0 * 2.0 - 1.0) * 0.86
			path.append(Vector3(sin(a) * R, y - 0.04 * cos(a * 1.6), float(row[2]) + cos(a) * R * 0.92 + 0.004))
		s.tube(path, [Vector2(0.004, 0.004), Vector2(0.018, 0.018), Vector2(0.018, 0.018), Vector2(0.018, 0.018), Vector2(0.004, 0.004)], [belly_low], 4, Vector3.UP)
	# The coil under it, banded with lapis and turquoise.
	var tp := []
	var tr := []
	var tt := []
	for i in 23:
		var t := float(i) / 22.0
		var a := -PI * 0.5 + TAU * 0.8 * t
		var R := 0.42 + 0.4 * sin(PI * 0.5 * minf(t * 2.2, 1.0)) + 0.42 * pow(t, 5.0)
		var p := Vector3(cos(a) * R, 0.42 - 0.2 * sin(PI * minf(t * 1.2, 1.0)) + 0.75 * pow(t, 5.0), sin(a) * R * 0.86)
		if t < 0.16:
			p = Vector3(0, 0.74, -0.16).lerp(p, smoothstep(0.0, 0.16, t))
		tp.append(p)
		var w := lerpf(0.29, 0.05, pow(t, 1.5))
		tr.append(Vector2(w, w))
		tt.append(gold.lerp(deep, 0.25 + 0.3 * t))
	s.flex(["tail", "tail2", "tail3", "tail4"], "body", tp, tr, tt, 12, Vector3.UP)
	s.gloss(0.4)
	for k: Array in [[8, LAPIS], [12, TURQ], [16, LAPIS]]:
		var i: int = k[0]
		s.bone(["tail", "tail2", "tail3", "tail4"][clampi(int(float(i) * 4.0 / 22.0 - 0.1), 0, 3)])
		var along := ((tp[i + 1] as Vector3) - (tp[i - 1] as Vector3)).normalized()
		var u := along.cross(Vector3.UP).normalized()
		var v := u.cross(along).normalized()
		var w := float(tr[i].x) * 1.07
		_band(s, tp[i], u * w, v * w, 0.13, k[1], (k[1] as Color).darkened(0.25), 12)
		_band(s, (tp[i] as Vector3) + along * 0.085, u * w * 1.02, v * w * 1.02, 0.04, GOLD.lightened(0.15), GOLD_LOW, 12)
		_band(s, (tp[i] as Vector3) - along * 0.085, u * w * 1.02, v * w * 1.02, 0.04, GOLD.lightened(0.15), GOLD_LOW, 12)
	s.bone("tail4")
	var tip: Vector3 = tp[22]
	for k: Array in [[-0.7, 0.3], [0.0, 0.46], [0.7, 0.3]]:
		_quill(s, tip - Vector3(0, 0.06, 0), Vector3(k[0], 1, 0.1), Vector3(-float(k[0]) * 0.4, 0, 0), k[1], Vector2(0.09, 0.03), [[0.0, TURQ], [0.4, LAPIS], [0.78, GOLD.lightened(0.15)]])
	s.gloss(0.0)
	# The collar.
	s.bone("chest")
	s.gloss(0.4)
	_stripes(s, [[2.02, 0.3, 0.29, 0.03, GOLD.lightened(0.1)], [1.96, 0.37, 0.36, 0.04, LAPIS], [1.86, 0.45, 0.44, 0.05, GOLD.lightened(0.1)], [1.825, 0.465, 0.46, 0.05, TURQ], [1.74, 0.49, 0.485, 0.05, GOLD.lightened(0.1)], [1.69, 0.495, 0.49, 0.05, GOLD_LOW], [1.68, 0.4, 0.4, 0.05, GOLD_LOW]], 20)
	for i in 9:
		var a := PI * (0.08 + 0.84 * float(i) / 8.0)
		s.ball(Vector3(cos(a) * 0.49, 1.65, 0.05 + sin(a) * 0.485), Vector3(0.04, 0.062, 0.04), Color("f0603c") if i % 2 == 0 else TURQ.lightened(0.15), Color("a82834") if i % 2 == 0 else TURQ.darkened(0.2), 6, 4)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.4, 1.52, 0.12)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.26, 0.26)
		s.limb([sh + Vector3(-side * 0.04, 0, 0), sh + Vector3(side * 0.17, -0.16, 0.06), wrist], [Vector2.ONE * 0.13, Vector2.ONE * 0.11, Vector2.ONE * 0.095], [gold, gold, deep.lerp(gold, 0.4)], 11, Vector3.BACK)
		s.gloss(0.5)
		_band(s, sh.lerp(wrist, 0.78) + Vector3(side * 0.035, -0.015, -0.02), Vector3(0.12, 0.03, -0.05), Vector3(0, 0.1, 0.075), 0.11, LAPIS, GOLD, 12)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(0, -0.02, 0.04), Vector3(0.12, 0.1, 0.12), gold, deep, 10, 6)
		for k in 3:
			s.spike(wrist + Vector3((float(k) - 1.0) * 0.07, -0.04, 0.12), Vector3((float(k) - 1.0) * 0.35, -0.45, 1), Vector3(0, -0.35, 0), 0.15, 0.04, Color("fff0cc"), Color.WHITE, 3, 6)
		_isis_wing(s, side, Vector3(side * 0.26, 1.72, -0.24))
	# The hood: a cobra's, striped like the pharaohs' headcloth.
	s.bone("neck", "chest", Vector3(0, 2.0, 0.02))
	s.gloss(0.25)
	var hood := []
	var stripes := 13
	for i in stripes + 1:
		var t := float(i) / float(stripes)
		var y := lerpf(3.14, 1.86, t)
		var w := T.sample([[0.0, 0.16], [0.07, 0.36], [0.2, 0.58], [0.42, 0.76], [0.62, 0.77], [0.82, 0.6], [1.0, 0.3]], t)
		hood.append([y, w[1], 0.1 + 0.05 * sin(PI * t), -0.1 - 0.08 * sin(PI * t), GOLD.lightened(0.08) if i % 2 == 0 else LAPIS])
	_stripes(s, hood, 16)
	s.gloss(0.0)
	# The head.
	s.bone("head", "neck", Vector3(0, 2.34, 0.1))
	var hc := Vector3(0, 2.62, 0.2)
	var hr := Vector3(0.5, 0.41, 0.42)
	s.ball(hc, hr, gold.lightened(0.1), gold, 20, 12)
	var sc := Vector3(0, 2.5, 0.52)
	s.ball(sc, Vector3(0.31, 0.18, 0.34), gold.lightened(0.14), gold, 16, 9)
	s.bone("jaw", "head", Vector3(0, 2.44, 0.3))
	s.ball(Vector3(0, 2.375, 0.48), Vector3(0.245, 0.1, 0.3), belly, belly_low, 14, 6)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 2.425, 0.5), Vector3(0.22, 0.055, 0.27), Color("a02c40"), Color("5a1428"), 14, 6)
	s.paint(T.LIT, 0.4)
	# The false beard.
	var beard := [[0.0, 0.075, LAPIS], [0.12, 0.08, GOLD.lightened(0.1)], [0.16, 0.08, LAPIS], [0.26, 0.085, GOLD.lightened(0.1)], [0.3, 0.085, LAPIS], [0.4, 0.09, GOLD.lightened(0.1)], [0.46, 0.09, GOLD_LOW]]
	var bpath := []
	var bradii := []
	var btones := []
	for i in beard.size():
		var k: Array = beard[i]
		var p := Vector3(0, 2.31 - float(k[0]), 0.66 + 0.25 * float(k[0]) * float(k[0]))
		if i > 0:
			bpath.append(p + Vector3(0, 0.003, 0)); bradii.append(Vector2.ONE * float(k[1])); btones.append(beard[i - 1][2])
		bpath.append(p); bradii.append(Vector2.ONE * float(k[1])); btones.append(k[2])
	s.limb(bpath, bradii, btones, 10)
	s.gloss(0.0)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.1, 0.085, 0.27), Vector3(0.03, 0.022, 0.02), Color("5a2814"), Color("5a2814"), 8, 5)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.16, -0.08, 0.22), Vector3(side * 0.05, -1, 0.08), Vector3.ZERO, 0.17, 0.042, Color("fff0cc"), Color.WHITE, 3, 7)
		# Kohl, and the falcon's tear below.
		s.line_on(hc, hr * 1.01, side * 33, 4, PackedVector2Array([Vector2(side * 0.2, 0.05), Vector2(side * 0.42, 0.08), Vector2(side * 0.64, 0.02)]), 0.034, LAPIS.darkened(0.35))
		s.line_on(hc, hr * 1.01, side * 33, 4, PackedVector2Array([Vector2(side * 0.12, -0.28), Vector2(side * 0.2, -0.46), Vector2(side * 0.4, -0.54)]), 0.028, LAPIS.darkened(0.35))
		s.gloss(0.35)
		s.spike(hc + Vector3(side * 0.18, 0.3, -0.04), Vector3(side, 0.55, -0.1), Vector3(side * -0.75, 0.75, 0), 0.62, 0.09, deep, Color("fff0cc"), 8, 8)
		s.gloss(0.0)
	s.eyes("head", hc, hr, 32, 5, 0.152, Color("08626c"), Color("3cf0d8"), "angry", deep.lerp(gold, 0.35))
	# The brow band with its little cobra, and the sun.
	s.gloss(0.55)
	_band(s, hc + Vector3(0, 0.235, -0.01), Vector3(0.435, 0, 0), Vector3(0, 0.05, 0.37), 0.1, GOLD.lightened(0.18), GOLD_LOW, 20)
	s.limb([hc + Vector3(0, 0.24, 0.35), hc + Vector3(0, 0.34, 0.43), hc + Vector3(0, 0.45, 0.4), hc + Vector3(0, 0.52, 0.45)], [Vector2(0.04, 0.05), Vector2(0.04, 0.075), Vector2(0.035, 0.055), Vector2(0.03, 0.035)], [LAPIS, TURQ, GOLD.lightened(0.2), GOLD.lightened(0.2)], 8)
	s.gloss(0.0)
	s.bone("sway_sun", "head", hc + Vector3(0, 0.62, -0.06))
	s.paint(T.GLOW)
	s.ball(hc + Vector3(0, 0.68, -0.06), Vector3(0.26, 0.26, 0.09), Color("ffb43c"), Color("ff5a20"), 18, 6)
	s.paint(T.LIT, 0.5)
	s.ring(hc + Vector3(0, 0.68, -0.06), Vector3.BACK, 0.27, 0.035, GOLD.lightened(0.25), GOLD_LOW, 20, 5)
	s.gloss(0.0)


## A wing as the temple walls paint it: rows of lapis, turquoise and gold.
func _isis_wing(s: T, side: float, root: Vector3) -> void:
	var tag := "l" if side > 0.0 else "r"
	var wrist := root + Vector3(side * 0.72, 0.5, -0.14)
	var end := wrist + Vector3(side * 0.62, 0.02, -0.12)
	s.bone("wing_" + tag, "chest", root)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	for row in 2:
		var count := 8 if row == 0 else 6
		for i in count:
			var t := float(i) / float(count - 1)
			var on := root.lerp(wrist, t / 0.5) if t < 0.5 else wrist.lerp(end, (t - 0.5) / 0.5)
			s.bone("wing_" + tag if t < 0.5 else "wing2_" + tag)
			var a := lerpf(-1.5, 0.12, pow(t, 1.4))
			var dir := Vector3(cos(a) * side, sin(a), -0.1)
			var length := (0.78 + 0.34 * t) if row == 0 else (0.42 + 0.16 * t)
			var bands := [[0.0, TURQ], [0.55, LAPIS], [0.84, GOLD.lightened(0.15)]] if row == 0 else [[0.0, GOLD], [0.45, Color("d8503a")], [0.75, GOLD.lightened(0.2)]]
			_quill(s, on + Vector3(0, 0, 0.045 * float(row)), dir, Vector3(0, -0.1, -0.04), length, Vector2(0.132 if row == 0 else 0.13, 0.028), bands, Vector3.BACK, 5)
	s.gloss(0.35)
	s.bone("wing_" + tag)
	s.limb([root, root.lerp(wrist, 0.55) + Vector3(0, 0.07, 0.03), wrist + Vector3(0, 0, 0.03)], [Vector2.ONE * 0.12, Vector2.ONE * 0.1, Vector2.ONE * 0.095], [GOLD, GOLD.lightened(0.1)], 9, Vector3.BACK)
	s.bone("wing2_" + tag)
	s.limb([wrist + Vector3(0, 0, 0.03), end + Vector3(0, 0, 0.02)], [Vector2.ONE * 0.095, Vector2.ONE * 0.05], [GOLD.lightened(0.1), GOLD], 9, Vector3.BACK)
	s.ball(wrist + Vector3(0, 0.02, 0.09), Vector3(0.09, 0.09, 0.06), LAPIS.lightened(0.2), LAPIS.darkened(0.2), 10, 7)
	s.gloss(0.0)


# --- the snow ------------------------------------------------------------------------------

## A snow rabbit in a bobble hat and scarf, its carrot at the ready.
func snow_bunny(s: T) -> void:
	s.rig = "hop"
	s.strike = "smash"
	s.rim = Color("e0ecff")
	s.rim_amount = 0.5
	var fur := Color("9cb0e2")
	var low := Color("6a7cc0")
	var white := Color("ccd6ee")
	var red := Color("d8384c")
	var red_low := Color("8e1f42")
	var pink := Color("f088a4")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.2, 0.24, -0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.04, 0.0, 0.0), Vector3(0.18, 0.2, 0.22), fur, low, 12, 8)
		s.ball(hip + Vector3(side * 0.05, -0.155, 0.14), Vector3(0.13, 0.085, 0.24), white, low, 12, 6)
		for k in 3:
			s.ball(hip + Vector3(side * 0.05 + (float(k) - 1.0) * 0.07, -0.13, 0.345), Vector3(0.035, 0.04, 0.025), pink, pink.darkened(0.1), 8, 5)
	s.bone("chest", "body", Vector3(0, 0.26, 0))
	var c := Vector3(0, 0.46, 0)
	var r := Vector3(0.36, 0.35, 0.34)
	s.ball(c, r, fur, low, 18, 10)
	s.patch(c, r, 0, -10, T.circle(0.66, 0.7, 18), white, white.darkened(0.06), 0.01)
	s.bone("tail", "chest", Vector3(0, 0.34, -0.3))
	s.ball(Vector3(0, 0.36, -0.38), Vector3(0.15, 0.15, 0.13), white, fur, 12, 8)
	for i in 6:
		var a := TAU * float(i) / 6.0
		s.tuft(Vector3(cos(a) * 0.07, 0.36 + sin(a) * 0.07, -0.42), Vector3(cos(a) * 0.8, sin(a) * 0.8, -0.7), Vector3.ZERO, 0.14, Vector2(0.06, 0.06), white, white, Vector3(0.3, 0.2, 1).normalized(), 3, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.3, 0.64, 0.06)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.13, -0.16, 0.14)
		s.limb([sh + Vector3(-side * 0.04, 0, 0), wrist], [Vector2.ONE * 0.105, Vector2.ONE * 0.095], [fur, low], 10, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.03, 0.03), Vector3(0.105, 0.1, 0.11), white, fur, 12, 8)
		if side < 0.0:
			_carrot(s, wrist + Vector3(-0.02, -0.02, 0.08))
	# The scarf.
	s.bone("chest")
	s.ring(Vector3(0, 0.76, 0.02), Vector3(0, 1, 0.1), 0.27, 0.1, red, red_low, 22, 8, 0.95)
	s.bone("sway_scarf", "chest", Vector3(0.18, 0.72, 0.28))
	_quill(s, Vector3(0.17, 0.74, 0.3), Vector3(0.22, -1, 0.22), Vector3(0.05, 0, 0.0), 0.4, Vector2(0.1, 0.035), [[0.0, red], [0.55, Color("f0d8c8")], [0.66, red], [0.76, Color("f0d8c8")], [0.87, red]], Vector3.BACK, 8)
	s.bone("head", "chest", Vector3(0, 0.78, 0.02))
	var hc := Vector3(0, 1.06, 0.06)
	var hr := Vector3(0.46, 0.39, 0.4)
	s.ball(hc, hr, fur.lightened(0.08), fur, 20, 12)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			s.tuft(hc + Vector3(side * 0.39, -0.12 - 0.08 * float(k), 0.06), Vector3(side, -0.4 - 0.3 * float(k), -0.1), Vector3(0, 0.1, 0), 0.19, Vector2(0.07, 0.06), fur, white, Vector3.BACK, 4, 6)
		s.ball(hc + Vector3(side * 0.09, -0.13, 0.34), Vector3(0.13, 0.095, 0.1), white, white.darkened(0.05), 14, 8)
	s.paint(T.UNLIT)
	s.patch(hc + Vector3(0, -0.23, 0.33), Vector3(0.1, 0.08, 0.1), 0, 0, PackedVector2Array([Vector2(-0.42, 0.5), Vector2(0.42, 0.5), Vector2(0.36, -0.55), Vector2(-0.36, -0.55)]), Color.WHITE, Color("e4e8f4"), 0.01, 2)
	s.ball(hc + Vector3(0, -0.055, 0.42), Vector3(0.05, 0.036, 0.03), Color("f0688c"), Color("c83c68"), 10, 6)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 32, 3, 0.15, Color("1c3c9c"), Color("58b8ff"))
	s.cheeks(hc, hr, 52, -18, 0.13, Color("f08ca8"))
	# One ear up, one folded at the tip, both dipped in ice blue.
	var tipc := Color("5a7ad8")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := hc + Vector3(side * 0.25, 0.27, -0.04)
		s.bone("ear_" + tag, "head", root)
		var path := [root + Vector3(0, -0.06, 0), root + Vector3(side * 0.06, 0.16, 0), root + Vector3(side * 0.11, 0.34, -0.01), root + Vector3(side * 0.14, 0.5, -0.02), root + Vector3(side * 0.15, 0.62, -0.02)]
		if side > 0.0:
			path = [root + Vector3(0, -0.06, 0), root + Vector3(0.06, 0.15, 0), root + Vector3(0.14, 0.3, 0.02), root + Vector3(0.28, 0.34, 0.07), root + Vector3(0.38, 0.22, 0.12)]
		s.limb(path, [Vector2(0.09, 0.06), Vector2(0.125, 0.065), Vector2(0.13, 0.065), Vector2(0.115, 0.06), Vector2(0.07, 0.045)], [fur, fur, fur, tipc.lerp(fur, 0.3), tipc], 10, Vector3.BACK)
		var inner := []
		for i in 4:
			var p: Vector3 = path[i + 1] if i > 0 else (path[0] as Vector3).lerp(path[1], 0.6)
			inner.append(p + Vector3(0, 0, 0.05) + (Vector3(0, 0.02, 0.012) if side > 0.0 and i > 1 else Vector3.ZERO))
		s.limb(inner, [Vector2(0.05, 0.02), Vector2(0.075, 0.024), Vector2(0.075, 0.024), Vector2(0.05, 0.02)], [pink, pink, pink.lightened(0.1)], 8, Vector3.BACK)
	# The bobble hat between them.
	s.bone("head")
	var at := hc + Vector3(0, 0.33, 0.0)
	s.ring(at + Vector3(0, 0.0, 0.02), Vector3(0, 1, 0.12), 0.175, 0.06, Color("f0dcd0"), Color("c8a8a8"), 20, 7)
	_stripes(s, [[at.y, 0.18, 0.18, at.z + 0.01, red], [at.y + 0.08, 0.17, 0.17, at.z, Color("f0d8c8")], [at.y + 0.115, 0.15, 0.15, at.z, red], [at.y + 0.17, 0.1, 0.1, at.z - 0.01, red], [at.y + 0.2, 0.02, 0.02, at.z - 0.01, red]], 16)
	s.ball(at + Vector3(0, 0.25, -0.01), Vector3.ONE * 0.09, Color("f4e4dc"), Color("d0b4bc"), 12, 8)


func _carrot(s: T, at: Vector3) -> void:
	var up := Vector3(-0.12, 0.75, 0.65).normalized()
	s.limb([at - up * 0.16, at + up * 0.06, at + up * 0.24, at + up * 0.35], [Vector2.ONE * 0.018, Vector2.ONE * 0.065, Vector2.ONE * 0.095, Vector2.ONE * 0.075], [Color("e8621c"), Color("f07c24"), Color("ff9434")], 10)
	for k: Vector3 in [Vector3(0, 0, 0), Vector3(-0.5, 0, 0.1), Vector3(0.5, 0, 0.1), Vector3(0, 0, -0.55)]:
		s.tuft(at + up * 0.4, up + k, Vector3(0, -0.1, 0) + k * 0.3, 0.25, Vector2(0.05, 0.03), Color("2f8a44"), Color("6cc860"), Vector3.RIGHT, 4, 6)


## A bee of the glaciers: fur collar, blades of ice for wings, a crystal lance for a sting.
func ice_bee(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("c0f0ff")
	s.rim_amount = 0.5
	var ice := Color("58b4ec")
	var ice_low := Color("3a78d0")
	var navy := Color("2c3a8c")
	var white := Color("c4d4f0")
	var pale := Color("a8e4ff")
	# The abdomen hangs behind and below, striped.
	s.bone("tail", "body", Vector3(0, 0.62, -0.16))
	s.gloss(0.3)
	var rings := []
	var axis := Vector3(0, -0.84, -0.54).normalized()
	var out := axis.cross(Vector3.RIGHT).normalized()
	var at0 := Vector3(0, 0.68, -0.1)
	var last := navy
	for k: Array in [[0.0, 0.18, navy], [0.07, 0.27, navy], [0.16, 0.335, ice], [0.29, 0.36, navy], [0.41, 0.33, ice], [0.53, 0.25, navy], [0.62, 0.14, navy], [0.67, 0.04, navy]]:
		var p := at0 + axis * float(k[0])
		var w: float = k[1]
		if k[2] != last:
			rings.append({"c": p - axis * 0.004, "u": Vector3(w, 0, 0), "w": out * w, "col": last})
		rings.append({"c": p, "u": Vector3(w, 0, 0), "w": out * w, "col": k[2]})
		last = k[2]
	s.loft(rings, 22)
	s.gloss(0.6)
	_ice(s, at0 + axis * 0.6, axis + Vector3(0, -0.1, 0.55), 0.46, 0.1, Color("3c98ec"), Color("b8f0ff"), 6, 0.3)
	for k: Array in [[-0.09, 0.2, 0.13], [0.08, 0.26, 0.16], [0.0, 0.42, 0.13]]:
		_ice(s, at0 + axis * float(k[1]) - out * 0.28 * signf(out.y) * -1.0 + Vector3(k[0], 0, 0), Vector3(float(k[0]) * 2.0, 0.8, -0.7), float(k[2]) * 1.9, 0.055, ice, Color("e0faff"))
	s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.66, 0))
	s.ball(Vector3(0, 0.68, 0.0), Vector3(0.24, 0.23, 0.22), navy, navy.darkened(0.2), 16, 10)
	# A collar of white fur.
	for row in 2:
		for i in 13:
			var a := TAU * (float(i) + 0.5 * float(row)) / 13.0
			var o := Vector3(cos(a), sin(a) * 0.9, 0)
			s.tuft(Vector3(0, 0.76 - 0.06 * float(row), 0.12 - 0.13 * float(row)) + o * 0.22, o + Vector3(0, 0, -0.15), Vector3(0, -0.2, -0.1), 0.24, Vector2(0.095, 0.07), white.darkened(0.12), white.lightened(0.1), Vector3.BACK, 3, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for k: Array in [[0.56, 0.12, 0.0], [0.5, 0.0, 0.12]]:
			var p := Vector3(side * 0.16, k[0], k[1])
			s.limb([p, p + Vector3(side * 0.1, -0.1, 0.06), p + Vector3(side * 0.08, -0.22, 0.1)], [Vector2.ONE * 0.04, Vector2.ONE * 0.035, Vector2.ONE * 0.04], [navy, navy, navy.lightened(0.1)], 7, Vector3.BACK)
		# Four panes of ice.
		s.bone("buzz_" + tag, "chest", Vector3(side * 0.12, 0.88, -0.14))
		s.gloss(0.5)
		for k: Array in [[0.86, 0.25, 0.88, 0.2], [0.58, 0.19, 0.12, 0.4]]:
			var dir := Vector3(side * cos(k[2]), sin(k[2]), -float(k[3])).normalized()
			var x := dir.cross(Vector3(side * 0.25, 0.1, 1).normalized()).normalized()
			var t := Transform3D(Basis(x, dir, x.cross(dir)), Vector3(side * 0.1, 0.87, -0.14))
			s.plate(_blade(k[0], k[1]), t, 0.024, Color("a4e4ff"), Color("4aa4ec"), Color("2c6cd0"), 0.012)
			s.tube([t * Vector3(0, 0.03, 0.026), t * Vector3(0, float(k[0]) * 0.86, 0.016)], [Vector2.ONE * 0.012, Vector2.ONE * 0.003], [Color("2c6cd0")], 5, Vector3.BACK)
		s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 0.8, 0.06))
	var hc := Vector3(0, 1.02, 0.2)
	var hr := Vector3(0.43, 0.37, 0.37)
	s.gloss(0.3)
	s.ball(hc, hr, navy.lightened(0.1), navy, 22, 13)
	s.gloss(0.0)
	s.patch(hc, hr, 0, -3, T.circle(0.88, 0.76, 24), pale.darkened(0.08), ice, 0.012, 5)
	s.eyes("head", hc, hr * 1.02, 29, 9, 0.145, Color("20206c"), Color("58d0ff"), "angry", navy)
	s.cheeks(hc, hr * 1.012, 45, -20, 0.12, Color("f08cc0"))
	s.mouth(hc, hr * 1.012, 0, -16, 0.17, 0.17, 2)
	s.gloss(0.5)
	s.patch(hc, hr * 1.01, 0, 50, T.star(6, 0.2, 0.09), Color("ffffff"), Color("a0e8ff"), 0.014, 2)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_feeler_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.16, 0.32, 0.02))
		s.tube([hc + Vector3(side * 0.15, 0.3, 0.02), hc + Vector3(side * 0.24, 0.5, 0.06), hc + Vector3(side * 0.34, 0.58, 0.16)], [Vector2.ONE * 0.032, Vector2.ONE * 0.026, Vector2.ONE * 0.024], [navy], 7, Vector3.BACK)
		s.paint(T.GLOW)
		_ice(s, hc + Vector3(side * 0.3, 0.52, 0.12), Vector3(side * 0.5, 0.7, 0.4), 0.2, 0.065, Color("48b8ff"), Color("d8fbff"), 6, 0.5)
		s.paint(T.LIT)


static func _blade(length: float, width: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-0.12 * width, 0), Vector2(0.12 * width, 0), Vector2(0.8 * width, length * 0.42), Vector2(width, length * 0.7), Vector2(0.55 * width, length * 0.92), Vector2(0, length), Vector2(-0.62 * width, length * 0.86), Vector2(-0.8 * width, length * 0.6), Vector2(-0.6 * width, length * 0.3)])


## A plump town pigeon in a fur hat, with snow to throw.
func snow_pigeon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("e0ecff")
	s.rim_amount = 0.45
	var slate := Color("6a7ec4")
	var white := Color("c8d2ea")
	var ink := Color("363e78")
	var orange := Color("f08a30")
	var hat := Color("9c3848")
	var hat_low := Color("5e2038")
	var fluff := Color("e8d8c4")
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	var c := Vector3(0, 0.5, -0.04)
	var r := Vector3(0.4, 0.38, 0.42)
	s.ball(c, r, slate, white, 18, 11)
	s.patch(c, r, 0, -20, T.circle(0.74, 0.62, 20), white, white.lightened(0.15), 0.01)
	# The shimmering throat.
	_stripes(s, [[0.96, 0.27, 0.25, 0.06, Color("3aa08c")], [0.84, 0.32, 0.31, 0.05, Color("3aa08c")], [0.74, 0.365, 0.365, 0.03, Color("8a58c0")], [0.66, 0.385, 0.395, 0.0, Color("8a58c0")], [0.655, 0.3, 0.3, 0.0, Color("8a58c0")]], 22)
	s.bone("tail", "chest", Vector3(0, 0.48, -0.38))
	for i in 5:
		var a := (float(i) - 2.0) * 0.27
		_quill(s, Vector3(sin(a) * 0.1, 0.5, -0.34), Vector3(sin(a) * 2.5, 1.4, -cos(a) * 0.9), Vector3(0, 0.1, 0), 0.46, Vector2(0.095, 0.026), [[0.0, slate], [0.62, ink], [0.82, white]], Vector3(0, 0.5, 1).normalized(), 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.15, 0.2, 0.06)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.05, 0), hip + Vector3(0, -0.1, 0.03)], [Vector2.ONE * 0.04], [Color("e8606c"), Color("c0405c")], 7)
		for k in 3:
			var a := (float(k) - 1.0) * 0.6
			s.limb([hip + Vector3(0, -0.11, 0.03), hip + Vector3(sin(a) * 0.11, -0.15, 0.03 + cos(a) * 0.12)], [Vector2.ONE * 0.034, Vector2.ONE * 0.024], [Color("e8606c"), Color("c0405c")], 6)
		# The wing: slate with two dark bars.
		var root := Vector3(side * 0.33, 0.62, -0.04)
		var wrist := root + Vector3(side * 0.3, 0.16, -0.05)
		var end := wrist + Vector3(side * 0.26, 0.0, -0.08)
		s.bone("wing_" + tag, "chest", root)
		s.bone("wing2_" + tag, "wing_" + tag, wrist)
		for row in 2:
			var count := 7 if row == 0 else 5
			for i in count:
				var t := float(i) / float(count - 1)
				var on := root.lerp(wrist, t / 0.5) if t < 0.5 else wrist.lerp(end, (t - 0.5) / 0.5)
				s.bone("wing_" + tag if t < 0.5 else "wing2_" + tag)
				var a := lerpf(-1.5, 0.1, pow(t, 1.35))
				_quill(s, on + Vector3(0, 0, 0.03 * float(row)), Vector3(cos(a) * side, sin(a), -0.12), Vector3(0, -0.1, 0), (0.36 + 0.16 * t) if row == 0 else (0.2 + 0.07 * t), Vector2(0.082, 0.02), [[0.0, slate], [0.55, ink], [0.72, slate], [0.85, ink]] if row == 0 else [[0.0, white], [0.7, slate]], Vector3.BACK, 5)
		s.bone("wing_" + tag)
		s.limb([root, wrist + Vector3(0, 0, 0.02)], [Vector2.ONE * 0.1, Vector2.ONE * 0.075], [slate, slate], 8, Vector3.BACK)
		s.bone("wing2_" + tag)
		s.limb([wrist + Vector3(0, 0, 0.02), end], [Vector2.ONE * 0.075, Vector2.ONE * 0.035], [slate, slate], 8, Vector3.BACK)
	s.bone("head", "chest", Vector3(0, 0.84, 0.04))
	var hc := Vector3(0, 1.1, 0.1)
	var hr := Vector3(0.41, 0.36, 0.37)
	s.ball(hc, hr, slate.lightened(0.08), slate, 20, 12)
	s.eyes("head", hc, hr, 35, 0, 0.14, Color("a83408"), Color("ffb030"))
	s.cheeks(hc, hr, 52, -22, 0.12, Color("f08ca0"))
	s.gloss(0.3)
	s.ball(hc + Vector3(0, -0.05, 0.36), Vector3(0.11, 0.065, 0.07), Color("d8e0f4"), white, 12, 7)
	s.spike(hc + Vector3(0, -0.09, 0.33), Vector3(0, -0.12, 1), Vector3(0, -0.3, 0), 0.24, 0.085, orange, Color("b85418"), 5, 9)
	s.bone("jaw", "head", hc + Vector3(0, -0.13, 0.32))
	s.spike(hc + Vector3(0, -0.14, 0.31), Vector3(0, -0.25, 1), Vector3(0, -0.2, 0), 0.17, 0.055, Color("c86420"), Color("a04818"), 4, 8)
	s.gloss(0.0)
	# The ushanka.
	s.bone("head")
	var at := hc + Vector3(0, 0.2, -0.03)
	s.ball(at + Vector3(0, 0.06, 0), Vector3(0.36, 0.25, 0.34), hat, hat_low, 16, 8)
	for i in 12:
		var a := TAU * float(i) / 12.0
		s.ball(at + Vector3(cos(a) * 0.35, 0.03 + 0.05 * maxf(sin(a), 0.0), sin(a) * 0.335), Vector3(0.115, 0.1, 0.095), fluff, fluff.darkened(0.16), 7, 5)
	s.gloss(0.5)
	s.patch(at + Vector3(0, 0.06, 0), Vector3(0.37, 0.26, 0.35), 0, 42, T.star(5, 0.2, 0.09), Color("ffe078"), GOLD, 0.02, 2)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_flap_" + ("l" if side > 0.0 else "r"), "head", at + Vector3(side * 0.36, 0.0, -0.04))
		_quill(s, at + Vector3(side * 0.38, 0.03, -0.05), Vector3(side * 0.28, -1, 0), Vector3(side * 0.05, 0, 0), 0.4, Vector2(0.12, 0.05), [[0.0, hat], [0.6, fluff]], Vector3.RIGHT, 8)


## A round fish of the ice lakes, swimming through the air on sails for fins, two bubbles
## of frost for company.
func ice_fish(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("c0f4ff")
	s.rim_amount = 0.55
	var top := Color("2452b8")
	var mid := Color("2f96e0")
	var white := Color("c4e4f4")
	var pink := Color("d070d4")
	var violet := Color("5a3cb4")
	s.bone("chest", "body", Vector3(0, 0.62, -0.1))
	# The body: a blunt round brow running back to a slim stalk, dark above, pale below.
	var skin := s.tris()
	s.gloss(0.45)
	var rings := []
	for k: Array in [[0.562, 0.002, 0.0], [0.548, 0.12, 0.0], [0.5, 0.25, 0.0], [0.4, 0.37, 0.005], [0.26, 0.45, 0.01], [0.1, 0.485, 0.02], [-0.08, 0.47, 0.03], [-0.26, 0.4, 0.045], [-0.42, 0.295, 0.06], [-0.56, 0.19, 0.075]]:
		var w: float = k[1]
		rings.append({"c": Vector3(0, 0.62 + float(k[2]), k[0]), "u": Vector3(w * 0.98, 0, 0), "w": Vector3(0, w, 0), "top": top, "mid": mid, "low": white})
	s.loft(rings, 24)
	s.gloss(0.0)
	var c := Vector3(0, 0.62, 0.06)
	var r := Vector3(0.48, 0.48, 0.5)
	s.cling(skin)
	# Bars of pale ice down the flanks, a frost flower on the brow.
	for side: float in [-1.0, 1.0]:
		for k: Array in [[88, 0.42, 0.055], [112, 0.34, 0.05], [134, 0.24, 0.045]]:
			var bar := PackedVector2Array()
			for i in 7:
				var v := float(i) / 6.0 * 2.0 - 1.0
				bar.append(Vector2(side * (0.1 * (1.0 - v * v) + float(k[2]) * sqrt(1.0 - v * v * 0.98)), v * float(k[1])))
			for i in range(5, 0, -1):
				var v := float(i) / 6.0 * 2.0 - 1.0
				bar.append(Vector2(side * (0.1 * (1.0 - v * v) - float(k[2]) * sqrt(1.0 - v * v * 0.98)), v * float(k[1])))
			s.patch(c, r, side * float(k[0]), 12, bar, Color("8cdcff"), Color("b8ecff"), 0.008, 2)
	s.patch(c, r, 0, 42, T.star(6, 0.17, 0.07), Color("e4fbff"), Color("9ce4ff"), 0.012, 2)
	s.eyes("chest", c, r, 37, 9, 0.165, Color("2a1c78"), Color("5ce0ff"))
	s.cheeks(c, r, 46, -17, 0.12, Color("f48cc4"))
	s.cling()
	# A small round mouth, always about to blow.
	s.bone("jaw", "chest", Vector3(0, 0.5, 0.4))
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.5, 0.535), Vector3(0.075, 0.055, 0.045), Color("5a1848"), Color("8a2c54"), 10, 6)
	s.paint(T.LIT)
	s.ring(Vector3(0, 0.5, 0.555), Vector3(0, -0.12, 1), 0.072, 0.028, Color("f0a0d4"), Color("c868b4"), 16, 6, 0.75)
	# Dorsal: a ridge of crystals.
	s.bone("sway_dorsal", "chest", Vector3(0, 1.0, 0.0))
	s.gloss(0.6)
	for k: Array in [[0.3, 1.0, 0.2, 0.06, 0.5], [0.18, 1.06, 0.36, 0.085, 0.15], [0.02, 1.08, 0.52, 0.105, -0.25], [-0.15, 1.04, 0.42, 0.09, -0.55], [-0.3, 0.96, 0.3, 0.07, -0.8]]:
		_ice(s, Vector3(0, k[1], k[0]), Vector3(0, 1, k[4]), k[2], k[3], Color("4aa8f0"), Color("c0f0ff"))
	for side: float in [-1.0, 1.0]:
		_ice(s, Vector3(side * 0.12, 1.04, 0.0), Vector3(side * 0.5, 1, -0.3), 0.3, 0.075, Color("3a90e4"), Color("b0e8ff"))
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := Vector3(side * 0.43, 0.56, 0.02)
		s.bone("wing_" + tag, "chest", root)
		_sail(s, root - Vector3(side * 0.04, 0, 0), Vector3(side, 0.62, -0.35), Vector3(side * 0.6, -0.85, -0.3), 0.74, 5, mid, pink, violet, Vector3(side * 0.25, 0.1, 1))
		s.bone("chest")
		_sail(s, Vector3(side * 0.17, 0.24, 0.02), Vector3(side * 0.75, -0.7, 0.2), Vector3(side * 0.35, -0.7, -0.8), 0.32, 3, mid, pink, violet, Vector3(side, -0.2, 0.7))
	# The tail: a stalk and two great veils.
	s.gloss(0.45)
	var tp := [Vector3(0, 0.68, -0.44), Vector3(0, 0.7, -0.58), Vector3(0, 0.72, -0.7), Vector3(0, 0.74, -0.8)]
	s.flex(["tail", "tail2"], "chest", tp, [Vector2.ONE * 0.25, Vector2.ONE * 0.165, Vector2.ONE * 0.115, Vector2.ONE * 0.08], [mid, mid, mid, top], 12)
	s.gloss(0.0)
	s.bone("tail2")
	_sail(s, Vector3(0, 0.73, -0.7), Vector3(0.3, 1, -0.45), Vector3(0.0, 0.12, -1), 0.78, 4, top, pink, violet, Vector3(1, 0, 0.35))
	_sail(s, Vector3(0, 0.73, -0.7), Vector3(0.0, 0.0, -1), Vector3(-0.2, -0.85, -0.5), 0.62, 4, top, pink, violet, Vector3(1, 0, 0.35))
	# Bubbles of frost circling.
	s.bone("spin_bubbles", "body", Vector3(0, 0.6, 0))
	s.gloss(0.9)
	for k: Array in [[0.3, 1.22, 0.075], [2.5, 0.06, 0.095], [4.5, 1.36, 0.06]]:
		s.ball(Vector3(cos(k[0]) * 0.74, k[1], sin(k[0]) * 0.74), Vector3.ONE * float(k[2]), Color("b4ecff"), Color("5ab4f4"), 10, 7)
	s.gloss(0.0)


## A fin of `rays` painted ribs fanned from `a` to `b` round `root`, its edge scalloped,
## both faces drawn.
func _sail(s: T, root: Vector3, a: Vector3, b: Vector3, length: float, rays: int, from: Color, to: Color, rib: Color, n: Vector3) -> void:
	a = a.normalized()
	b = b.normalized()
	n = n.normalized()
	var per := 6
	var steps := (rays - 1) * per
	for face: float in [1.0, -1.0]:
		var base := s.verts.size()
		for i in steps + 1:
			var u := float(i) / float(steps)
			var dir := a.slerp(b, u)
			var f := float(i % per) / float(per)
			var on_rib := i % per == 0
			var L := length * (0.86 + 0.14 * pow(absf(cos(PI * f)), 1.5)) * (0.84 + 0.16 * cos(TAU * (u - 0.3)))
			for k in 5:
				var v := float(k) / 4.0
				var thick := lerpf(0.045, 0.012, v) + (0.014 * (1.0 - v) if on_rib else 0.0)
				s.verts.append(root + dir * L * v + n * (face * thick))
				s.norms.append((n * face + dir * 0.15).normalized())
				var col := from.lerp(to, pow(v, 1.2))
				if on_rib:
					col = rib.lerp(to, v * 0.5)
				s.cols.append(col.lightened(0.35) if k == 4 else col)
		for i in steps:
			for k in 4:
				var p := base + i * 5 + k
				s.idx.append_array([p, p + 5, p + 1, p + 1, p + 5, p + 6])


## A cuddly thief of a yeti, the village's supper in the sack on its back.
func yeti(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("e4f0ff")
	s.rim_amount = 0.5
	var fur := Color("98a8d8")
	var low := Color("6476b4")
	var tip := Color("c8d4ee")
	var skin := Color("3f7fc4")
	var skin_low := Color("2c569c")
	var burlap := Color("b8824a")
	var burlap_low := Color("7e5230")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.29, 0.44, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.05, 0), hip + Vector3(side * 0.02, -0.2, 0)], [Vector2.ONE * 0.25, Vector2.ONE * 0.225], [fur, low], 9)
		_furs(s, hip + Vector3(side * 0.02, -0.2, 0), 0.19, 0.19, 7, 0.17, Vector2(0.09, 0.05), low, fur, 0.3)
		s.ball(hip + Vector3(side * 0.03, -0.34, 0.08), Vector3(0.21, 0.1, 0.27), skin, skin_low, 10, 5)
		_toes(s, hip + Vector3(side * 0.03, -0.345, 0.32), 0.125, Vector3(0.075, 0.075, 0.075), skin.lightened(0.12), skin_low)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	var c := Vector3(0, 0.94, 0)
	var r := Vector3(0.66, 0.6, 0.55)
	s.ball(c, r, fur, low, 17, 10)
	s.patch(c, r, 0, -12, T.circle(0.6, 0.64, 16), tip.lightened(0.1), tip, 0.012, 3)
	s.line_on(c, r * 1.01, 0, -22, PackedVector2Array([Vector2(-0.05, 0.05), Vector2(0.05, -0.05)]), 0.018, low)
	s.line_on(c, r * 1.01, 0, -22, PackedVector2Array([Vector2(-0.05, -0.05), Vector2(0.05, 0.05)]), 0.018, low)
	_furs(s, Vector3(0, 0.62, 0), 0.53, 0.44, 13, 0.22, Vector2(0.12, 0.06), low.lerp(fur, 0.5), fur, 0.35)
	_furs(s, Vector3(0, 1.36, 0), 0.4, 0.34, 12, 0.24, Vector2(0.12, 0.06), fur, tip, 0.75, 0.5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.56, 1.22, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.3, -0.52, 0.14)
		s.limb([sh + Vector3(-side * 0.08, 0.02, 0), sh + Vector3(side * 0.14, -0.2, 0.03), wrist], [Vector2.ONE * 0.22, Vector2.ONE * 0.215, Vector2.ONE * 0.2], [fur, fur, low], 9, Vector3.BACK)
		_furs(s, wrist + Vector3(side * -0.02, 0.06, 0), 0.17, 0.17, 7, 0.17, Vector2(0.09, 0.05), low.lerp(fur, 0.4), tip, 0.45)
		_furs(s, sh + Vector3(side * 0.12, -0.04, 0.02), 0.16, 0.17, 6, 0.2, Vector2(0.1, 0.05), fur, tip, 0.6, 0.3)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.03, -0.13, 0.04), Vector3(0.19, 0.17, 0.19), skin, skin_low, 10, 6)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.03 + (float(k) - 1.0) * 0.11, -0.25, 0.1), Vector3(0.07, 0.085, 0.08), skin.lightened(0.08), skin_low, 6, 4)
		s.ball(wrist + Vector3(-side * 0.13, -0.1, 0.15), Vector3(0.07, 0.08, 0.09), skin.lightened(0.08), skin_low, 7, 4)
	# The sack: a strap, a full belly of burlap and a fish that did not fit.
	s.bone("chest")
	var sp := []
	for i in 13:
		# A belt lying on the belly's ball, over the left shoulder and round to the sack.
		var a := TAU * float(i) / 12.0
		var d := Vector3(0.62, 0.78, 0) * cos(a) + Vector3(0, 0, 1) * sin(a)
		sp.append(c + Vector3(0, -0.02, 0) + d.normalized() * r * 1.045)
	s.tube(sp, [Vector2(0.035, 0.065)], [Color("8a4a34")], 5, Vector3(-0.78, 0.62, 0))
	s.bone("sway_sack", "chest", Vector3(0.1, 1.4, -0.45))
	s.ball(Vector3(0.05, 1.0, -0.68), Vector3(0.44, 0.45, 0.36), burlap, burlap_low, 12, 8)
	s.patch(Vector3(0.05, 1.0, -0.68), Vector3(0.44, 0.45, 0.36), 196, -8, PackedVector2Array([Vector2(-0.24, 0.24), Vector2(0.22, 0.28), Vector2(0.26, -0.2), Vector2(-0.2, -0.24)]), Color("4c8a7c"), Color("386a68"), 0.014, 2)
	s.loft([{"c": Vector3(0.09, 1.36, -0.62), "u": Vector3(0.2, 0, 0), "w": Vector3(0, 0, 0.18), "col": burlap_low}, {"c": Vector3(0.1, 1.43, -0.61), "u": Vector3(0.13, 0, 0), "w": Vector3(0, 0, 0.12), "col": burlap_low}, {"c": Vector3(0.11, 1.55, -0.6), "u": Vector3(0.23, 0, 0), "w": Vector3(0, 0, 0.2), "col": burlap.lightened(0.12)}, {"c": Vector3(0.11, 1.5, -0.6), "u": Vector3(0.05, 0, 0), "w": Vector3(0, 0, 0.05), "col": burlap_low}], 10)
	s.ring(Vector3(0.1, 1.43, -0.61), Vector3.UP, 0.13, 0.03, Color("c0384c"), Color("80243c"), 14, 6)
	s.limb([Vector3(0.12, 1.45, -0.6), Vector3(0.2, 1.68, -0.62), Vector3(0.25, 1.82, -0.62)], [Vector2(0.1, 0.05), Vector2(0.08, 0.04), Vector2(0.035, 0.02)], [Color("e8805c"), Color("e8805c")], 9, Vector3.BACK)
	s.plate(PackedVector2Array([Vector2(-0.05, 0), Vector2(0.05, 0), Vector2(0.17, 0.2), Vector2(0, 0.12), Vector2(-0.17, 0.2)]), Transform3D(Basis(Vector3.BACK, -0.3), Vector3(0.25, 1.82, -0.62)), 0.03, Color("f0a070"), Color("d86848"), Color("c05840"), 0.01)
	# The head.
	s.bone("head", "chest", Vector3(0, 1.42, 0.06))
	var hc := Vector3(0, 1.76, 0.12)
	var hr := Vector3(0.56, 0.48, 0.47)
	s.ball(hc, hr, fur.lightened(0.08), fur, 17, 10)
	s.patch(hc, hr, 0, -10, _mask(0.86, 0.72, 22), skin.lightened(0.06), skin, 0.02, 4)
	var on := hr * 1.03
	s.eyes("head", hc, on, 26, 1, 0.145, Color("4a2410"), Color("e8963c"))
	s.cheeks(hc, on, 42, -20, 0.12, Color("e87ca0"))
	s.ball(hc + Vector3(0, -0.075, 0.485), Vector3(0.085, 0.06, 0.05), Color("2a3f7c"), Color("1e2c5c"), 12, 7)
	s.mouth(hc, on, 0, -23, 0.26, 0.17)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.spike(hc + Vector3(side * 0.12, -0.26, 0.445), Vector3(side * 0.1, 1, 0.12), Vector3.ZERO, 0.11, 0.035, Color("f4f0e4"), Color.WHITE, 3, 6)
		for k in 3:
			s.tuft(hc + Vector3(side * 0.48, 0.0 - 0.12 * float(k), 0.0), Vector3(side * 1.0, -0.55 - 0.2 * float(k), -0.2), Vector3(0, -0.1, 0), 0.24, Vector2(0.11, 0.07), fur, tip, Vector3.BACK, 3, 6)
		s.bone("ear_" + tag, "head", hc + Vector3(side * 0.5, 0.14, -0.04))
		s.ball(hc + Vector3(side * 0.58, 0.15, -0.04), Vector3(0.12, 0.12, 0.06), fur, low, 8, 4)
		s.ball(hc + Vector3(side * 0.585, 0.145, 0.0), Vector3(0.075, 0.075, 0.045), skin.lightened(0.15), skin, 8, 4)
		s.bone("head")
		s.gloss(0.3)
		s.spike(hc + Vector3(side * 0.31, 0.32, -0.02), Vector3(side * 0.9, 0.55, 0), Vector3(side * -0.35, 0.55, 0), 0.34, 0.1, Color("6a5a78"), Color("f4ead8"), 5, 7)
		s.gloss(0.0)
	# A mop of a fringe.
	s.bone("sway_mop", "head", hc + Vector3(0, 0.42, 0.04))
	for k: Array in [[0.0, 0.34, 0.15], [-0.16, 0.3, 0.13], [0.16, 0.3, 0.13], [-0.3, 0.26, 0.12], [0.3, 0.26, 0.12]]:
		var x: float = k[0]
		s.tuft(hc + Vector3(x, 0.44 - x * x * 1.4, 0.06), Vector3(x * 0.9, 0.3, 1.0), Vector3(0, -0.95, -0.15), k[1], Vector2(k[2], 0.075), fur, tip.lightened(0.1), Vector3.RIGHT, 4, 6)
	for k: Array in [[-0.1, 0.24], [0.12, 0.28], [0.0, 0.34]]:
		s.tuft(hc + Vector3(k[0], 0.42, -0.02), Vector3(float(k[0]) * 3.0, 1, -0.1), Vector3(float(k[0]) * 2.0, -0.3, -0.3), k[1], Vector2(0.09, 0.08), fur, tip, Vector3.RIGHT, 4, 7)


## The bare face of a yeti: two round brows, a round chin.
static func _mask(w: float, h: float, n := 28) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		var y := sin(a) * h
		if y > 0.0:
			y *= 1.0 - 0.24 * exp(-pow(cos(a) / 0.28, 2.0))
		out.append(Vector2(cos(a) * w, y))
	return out


## The boss: king of the snow giants, crowned in ice, mantled in ermine.
func yeti_king(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("b8f0ff")
	s.rim_amount = 0.55
	var fur := Color("5a78cc")
	var low := Color("36468e")
	var tip := Color("8cacec")
	var skin := Color("2c3a7c")
	var skin_low := Color("1e2658")
	var white := Color("c6d4f0")
	var white_low := Color("93a6d8")
	var red := Color("b02450")
	var red_low := Color("6a1444")
	var ice := Color("3a9ce8")
	var frost := Color("b4ecff")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.33, 0.5, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.06, 0), hip + Vector3(side * 0.03, -0.22, 0)], [Vector2.ONE * 0.27, Vector2.ONE * 0.24], [fur, low], 10)
		_furs(s, hip + Vector3(side * 0.03, -0.22, 0), 0.2, 0.2, 8, 0.2, Vector2(0.1, 0.05), low, fur, 0.35)
		s.ball(hip + Vector3(side * 0.05, -0.4, 0.09), Vector3(0.23, 0.11, 0.3), skin, skin_low, 12, 6)
		for k in 3:
			s.spike(hip + Vector3(side * 0.05 + (float(k) - 1.0) * 0.13, -0.41, 0.33), Vector3((float(k) - 1.0) * 0.2, -0.05, 1), Vector3(0, -0.15, 0), 0.14, 0.06, ice, frost, 3, 7)
	s.bone("chest", "body", Vector3(0, 0.6, 0))
	s.ball(Vector3(0, 0.88, 0.02), Vector3(0.62, 0.5, 0.5), fur, low, 18, 9)
	var c := Vector3(0, 1.32, 0)
	var r := Vector3(0.78, 0.56, 0.54)
	s.ball(c, r, fur.lightened(0.05), fur, 18, 11)
	_furs(s, Vector3(0, 0.6, 0.02), 0.5, 0.4, 12, 0.24, Vector2(0.13, 0.06), low, fur, 0.35)
	# The belt: gold, a great cut stone, a tabard.
	s.gloss(0.5)
	s.ring(Vector3(0, 0.8, 0.02), Vector3.UP, 0.6, 0.065, GOLD.lightened(0.1), GOLD_LOW, 24, 6, 0.82)
	s.ball(Vector3(0, 0.8, 0.53), Vector3(0.17, 0.15, 0.06), GOLD.lightened(0.2), GOLD_LOW, 12, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.8, 0.565), Vector3(0.1, 0.09, 0.055), Color("a8f4ff"), Color("30a8f0"), 10, 6)
	s.paint(T.LIT)
	s.bone("sway_tabard", "chest", Vector3(0, 0.74, 0.5))
	s.plate(PackedVector2Array([Vector2(-0.19, 0.04), Vector2(0.19, 0.04), Vector2(0.22, -0.36), Vector2(0, -0.5), Vector2(-0.22, -0.36)]), Transform3D(Basis(Vector3.RIGHT, -0.08), Vector3(0, 0.72, 0.52)), 0.04, red, red_low, GOLD.lightened(0.1), 0.02)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.72, 1.5, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.34, -0.66, 0.18)
		s.limb([sh + Vector3(-side * 0.1, 0.0, 0), sh + Vector3(side * 0.2, -0.24, 0.04), wrist], [Vector2.ONE * 0.27, Vector2.ONE * 0.26, Vector2.ONE * 0.235], [fur, fur, low], 11, Vector3.BACK)
		_furs(s, sh.lerp(wrist, 0.45) + Vector3(side * 0.04, 0, 0), 0.22, 0.22, 7, 0.24, Vector2(0.12, 0.06), fur, tip, 0.45, 0.4)
		s.gloss(0.5)
		var along := (wrist - sh).normalized()
		var u := along.cross(Vector3.BACK).normalized()
		_band(s, wrist - along * 0.02, u * 0.265, u.cross(along) * 0.265, 0.17, GOLD.lightened(0.08), GOLD_LOW, 18)
		_ice(s, wrist + Vector3(side * 0.22, 0.0, 0.08), Vector3(side, 0.7, 0.2), 0.26, 0.08, ice, frost)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.03, -0.17, 0.05), Vector3(0.23, 0.2, 0.23), skin, skin_low, 12, 7)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.03 + (float(k) - 1.0) * 0.13, -0.27, 0.17), Vector3(0.085, 0.09, 0.1), skin.lightened(0.1), skin_low, 7, 4)
		s.ball(wrist + Vector3(-side * 0.17, -0.12, 0.18), Vector3(0.08, 0.09, 0.1), skin.lightened(0.1), skin_low, 7, 4)
		if side < 0.0:
			_mace(s, wrist + Vector3(-0.0, -0.2, 0.17), ice, frost)
		# Peaks of ice on the shoulders.
		s.bone("arm_" + tag)
		s.gloss(0.5)
		for k: Array in [[0.02, 0.0, 0.46, 0.12], [0.16, 0.12, 0.36, 0.1], [0.17, -0.13, 0.34, 0.1], [-0.08, -0.12, 0.3, 0.09]]:
			_ice(s, sh + Vector3(side * float(k[0]), 0.17, k[1]), Vector3(side * (0.35 + float(k[0]) * 2.0), 1, float(k[1]) * 1.6), k[2], k[3], ice.darkened(0.1), frost)
		s.gloss(0.0)
	# The mantle, open in front, hemmed with ermine.
	_mantle(s, red, red_low, white)
	s.bone("chest")
	for row in 2:
		_furs(s, Vector3(0, 1.75 - 0.06 * float(row), 0.0), 0.42 + 0.16 * float(row), 0.36 + 0.1 * float(row), 15, 0.32, Vector2(0.15, 0.08), white_low, white, 0.9 - 0.15 * float(row), 0.5 * float(row))
	# The head.
	s.bone("head", "chest", Vector3(0, 1.72, 0.1))
	var hc := Vector3(0, 2.1, 0.18)
	var hr := Vector3(0.55, 0.47, 0.47)
	s.ball(hc, hr, fur.lightened(0.1), fur, 18, 11)
	s.patch(hc, hr, 0, -8, _mask(0.86, 0.68, 22), skin.lightened(0.1), skin, 0.02, 4)
	var on := hr * 1.03
	s.eyes("head", hc, on, 25, 3, 0.145, Color("1068c0"), Color("90ffff"), "angry", low.darkened(0.1))
	s.ball(hc + Vector3(0, -0.06, 0.49), Vector3(0.1, 0.075, 0.06), skin.lightened(0.2), skin_low, 12, 7)
	# The beard.
	s.bone("jaw", "head", hc + Vector3(0, -0.18, 0.2))
	for k: Array in [[0.0, 0.62, 0.17, 0.4], [-0.17, 0.5, 0.15, 0.37], [0.17, 0.5, 0.15, 0.37], [-0.33, 0.38, 0.13, 0.27], [0.33, 0.38, 0.13, 0.27], [-0.44, 0.28, 0.11, 0.12], [0.44, 0.28, 0.11, 0.12]]:
		s.tuft(hc + Vector3(k[0], -0.2 + 0.3 * absf(float(k[0])) * absf(float(k[0])), k[3]), Vector3(float(k[0]) * 0.5, -1, 0.25), Vector3(-float(k[0]) * 0.3, 0, 0.05), k[1], Vector2(k[2], 0.1), white, white_low, Vector3.BACK, 5, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.limb([hc + Vector3(side * 0.03, -0.15, 0.48), hc + Vector3(side * 0.2, -0.21, 0.46), hc + Vector3(side * 0.38, -0.3, 0.34), hc + Vector3(side * 0.48, -0.44, 0.26)], [Vector2.ONE * 0.07, Vector2.ONE * 0.075, Vector2.ONE * 0.055, Vector2.ONE * 0.015], [white.lightened(0.15), white.lightened(0.05)], 7, Vector3.BACK)
		s.gloss(0.35)
		s.spike(hc + Vector3(side * 0.16, -0.23, 0.46), Vector3(side * 0.3, 1, 0.2), Vector3(-side * 0.1, 0, 0), 0.17, 0.05, Color("f0e8d8"), Color.WHITE, 4, 7)
		# Ram's horns, banded with gold.
		s.spike(hc + Vector3(side * 0.42, 0.18, -0.08), Vector3(side * 1.1, 0.35, -0.25), Vector3(side * -0.25, 0.75, 0.35), 0.72, 0.16, Color("40304e"), Color("e8dcc8"), 8, 8)
		s.gloss(0.0)
		s.limb([hc + Vector3(side * 0.08, 0.15, 0.475), hc + Vector3(side * 0.22, 0.2, 0.44), hc + Vector3(side * 0.37, 0.24, 0.35)], [Vector2.ONE * 0.04, Vector2.ONE * 0.055, Vector2.ONE * 0.02], [white, white], 6, Vector3.BACK)
	# A mane down the nape.
	for k: Array in [[0.0, 0.12], [-0.24, 0.06], [0.24, 0.06], [-0.13, -0.12], [0.13, -0.12], [-0.36, -0.12], [0.36, -0.12]]:
		var x: float = k[0]
		s.tuft(hc + Vector3(x, k[1], -0.44 + x * x * 1.1), Vector3(x * 0.8, -0.8, -0.6), Vector3(0, -0.2, 0.25), 0.42, Vector2(0.14, 0.09), fur, tip, Vector3.BACK, 3, 6)
	_ice_crown(s, hc + Vector3(0, 0.34, -0.03), ice, frost)


func _ice_crown(s: T, c: Vector3, ice: Color, frost: Color) -> void:
	s.gloss(0.6)
	_stripes(s, [[c.y - 0.05, 0.36, 0.33, c.z, GOLD_LOW], [c.y - 0.045, 0.4, 0.37, c.z, GOLD.lightened(0.12)], [c.y + 0.1, 0.42, 0.385, c.z, GOLD_LOW], [c.y + 0.11, 0.34, 0.31, c.z, GOLD_LOW]], 18)
	for i in 9:
		var a := PI * 0.5 + TAU * float(i) / 9.0
		var o := Vector3(cos(a), 0, sin(a))
		var h: float = 0.62 if i == 0 else [0.3, 0.44][i % 2]
		_ice(s, c + Vector3(o.x * 0.36, 0.03, o.z * 0.33), Vector3(o.x * 0.28, 1, o.z * 0.28), h, 0.11 if i == 0 else 0.085, ice, frost)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c + Vector3(0, 0.03, 0.39), Vector3(0.075, 0.065, 0.045), Color("ffa0c0"), Color("f02c6c"), 10, 6)
	s.paint(T.LIT)


func _mace(s: T, at: Vector3, ice: Color, frost: Color) -> void:
	var up := Vector3(-0.3, 0.12, 1).normalized()
	s.gloss(0.4)
	s.limb([at - up * 0.42, at + up * 0.66], [Vector2.ONE * 0.06], [Color("3a3468"), Color("5a4c90")], 10)
	s.ball(at - up * 0.46, Vector3.ONE * 0.09, GOLD.lightened(0.15), GOLD_LOW, 10, 7)
	var x := up.cross(Vector3.RIGHT).normalized()
	var z := x.cross(up).normalized()
	for k: float in [0.42, 0.62]:
		_band(s, at + up * k, x * 0.09, z * 0.09, 0.07, GOLD.lightened(0.15), GOLD_LOW, 12)
	var c := at + up * 0.88
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c, Vector3.ONE * 0.2, Color("70e4ff"), Color("2c90f0"), 12, 8)
	s.paint(T.LIT, 0.55)
	_ice(s, c + up * 0.08, up, 0.44, 0.15, ice, frost, 6, 0.45)
	for row in 2:
		for i in 6:
			var a := TAU * (float(i) + 0.5 * float(row)) / 6.0
			var o := (x * cos(a) + z * sin(a)).normalized()
			_ice(s, c + o * 0.1 + up * (0.08 - 0.16 * float(row)), o + up * (0.45 - 0.75 * float(row)), 0.32, 0.105, ice, frost, 6, 0.4)
	s.gloss(0.0)


## The cloak: a skin from shoulder to shoulder behind, folds at the hem, a fur border.
func _mantle(s: T, col: Color, low: Color, white: Color) -> void:
	s.bone("sway_cape", "chest", Vector3(0, 1.62, -0.3))
	var across := 20
	var down := 6
	var hem := []
	for face: float in [1.0, -1.0]:
		var base := s.verts.size()
		for i in down + 1:
			var t := float(i) / float(down)
			for j in across + 1:
				var u := float(j) / float(across)
				var a := lerpf(-0.12, PI + 0.12, u)
				var fold := cos(u * TAU * 5.0) * 0.045 * t
				var rx := lerpf(0.56, 0.98, pow(t, 0.7)) + fold
				var rz := lerpf(0.4, 0.86, pow(t, 0.8)) + fold
				var p := Vector3(cos(a) * rx, lerpf(1.66, 0.14, t), -sin(a) * rz)
				var n := Vector3(cos(a), 0.15, -sin(a)).normalized()
				s.verts.append(p + n * 0.02 * face)
				s.norms.append(n * face)
				s.cols.append((col.lerp(low, t) if face > 0.0 else low.darkened(0.25)).darkened(maxf(-fold * 5.0, 0.0)))
				if i == down and face > 0.0:
					hem.append(p)
		for i in down:
			for j in across:
				var p := base + i * (across + 1) + j
				s.idx.append_array([p, p + 1, p + across + 1, p + 1, p + across + 2, p + across + 1])
	s.limb(hem, [Vector2.ONE * 0.085], [white], 6, Vector3.UP)
	for j in 6:
		var p: Vector3 = hem[mini(2 + j * 3, hem.size() - 1)]
		s.ball(p + Vector3(p.x, 0, p.z).normalized() * 0.075, Vector3(0.028, 0.05, 0.028), Color("2a2c50"), Color("2a2c50"), 6, 4)
