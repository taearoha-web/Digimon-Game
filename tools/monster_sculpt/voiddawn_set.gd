extends RefCounted
## ห้วงจักรวาลวิบัติ (void) and ป่าแสงอรุณ (dawn_forest), with the rare prism dragon: stones,
## dead stars and tentacles of the cosmos; petals, leaves and blossoms of the first light.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["void_golem", "star_wraith", "rift_stalker", "tentacle_horror", "nova_drake", "void_emperor", "prism_dragon",
	"dawn_fox", "dawn_deer", "dawn_stag", "dawn_alpaca", "dawn_bunny", "dawn_thornhart", "dawn_spirit_fox", "dawn_ancient_stag"]

const ONE := Vector3.ONE
const UP := Vector3.UP


# --- shared shapes -----------------------------------------------------------------------

## A closed skin round `c`: `reach`(direction) is how far it goes that way. `tone`(direction,
## height 0..1) may paint it, else `low` to `top`. The poles lie on axis.y.
func _form(s: T, c: Vector3, reach: Callable, top: Color, low: Color, sides := 20, bands := 12, axis := Basis(), tone := Callable()) -> void:
	var base := s.verts.size()
	var dirs := []
	var lo := INF
	var hi := -INF
	for b in bands + 1:
		var phi := PI * float(b) / float(bands)
		for j in sides + 1:
			var a := TAU * float(j % sides) / float(sides)
			var d := (axis * Vector3(sin(phi) * cos(a), cos(phi), sin(phi) * sin(a))).normalized()
			dirs.append(d)
			var p: Vector3 = d * float(reach.call(d))
			lo = minf(lo, p.y)
			hi = maxf(hi, p.y)
			var x := d.cross(Vector3.RIGHT if absf(d.x) < 0.7 else UP).normalized()
			var y := d.cross(x)
			var e := 0.035
			var ends := []
			for q: Vector3 in [x, -x, y, -y]:
				var dd := (d + q * e).normalized()
				ends.append(dd * float(reach.call(dd)))
			var n: Vector3 = ((ends[0] as Vector3) - (ends[1] as Vector3)).cross((ends[2] as Vector3) - (ends[3] as Vector3)).normalized()
			if n.dot(d) < 0.0:
				n = -n
			s.verts.append(c + p)
			s.norms.append(n)
			s.cols.append(low)
	for i in dirs.size():
		var h := clampf((s.verts[base + i].y - c.y - lo) / maxf(hi - lo, 0.001), 0.0, 1.0)
		s.cols[base + i] = tone.call(dirs[i], h) if tone.is_valid() else low.lerp(top, h)
	for b in bands:
		for j in sides:
			var p := base + b * (sides + 1) + j
			var q := p + sides + 1
			s.idx.append_array([p, q, p + 1, p + 1, q, q + 1])


## A boulder with soft-edged facets. `hard` sharpens the edges.
func _stone(s: T, c: Vector3, r: Vector3, top: Color, low: Color, key := 1, sides := 18, bands := 11, hard := 15.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = key * 7919 + 13
	var planes := []
	var count := 13
	for i in count:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / float(count)
		var a := float(i) * 2.39996 + rng.randf_range(-0.35, 0.35)
		var q := sqrt(1.0 - y * y)
		planes.append((Vector3(cos(a) * q, y + rng.randf_range(-0.12, 0.12), sin(a) * q)).normalized() / rng.randf_range(0.8, 0.98))
	var reach := func(d: Vector3) -> float:
		var u := d / r
		var l := u.length()
		u /= l
		var sum := 0.0
		for n: Vector3 in planes:
			sum += pow(maxf(n.dot(u), 0.0), hard)
		return pow(sum, -1.0 / hard) / l
	_form(s, c, reach, top, low, sides, bands)


## A cut crystal: a six-sided stick that widens, then comes to a point; every facet its own light.
func _crystal(s: T, root: Vector3, dir: Vector3, length: float, radius: float, top: Color, low: Color, sides := 6, waist := 0.62) -> void:
	dir = dir.normalized()
	var x := dir.cross(Vector3.BACK if absf(dir.z) < 0.8 else UP).normalized()
	var y := dir.cross(x)
	var tip := root + dir * length
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		var o0 := x * cos(a0) + y * sin(a0)
		var o1 := x * cos(a1) + y * sin(a1)
		var face := (o0 + o1).normalized()
		var light := 0.16 if j % 2 == 0 else -0.06
		var pts := [root + o0 * radius * 0.62, root + o1 * radius * 0.62, root + dir * length * waist + o0 * radius, root + dir * length * waist + o1 * radius, tip]
		var tones := [low, low, low.lerp(top, 0.7), low.lerp(top, 0.7), top.lightened(0.15)]
		var base := s.verts.size()
		for i in 5:
			s.verts.append(pts[i])
			var out: Vector3 = o0 if i in [0, 2] else (o1 if i in [1, 3] else face)
			s.norms.append((face * 0.65 + out * 0.35 + dir * (0.45 if i == 4 else 0.0)).normalized())
			var tone: Color = tones[i]
			s.cols.append(tone.lightened(light) if light > 0.0 else tone.darkened(-light * 2.0))
		s.idx.append_array([base, base + 2, base + 1, base + 1, base + 2, base + 3, base + 2, base + 4, base + 3])


## A cloth: `at`(u -1..1, v 0..1) its points, `turn` +1 or -1 the side that is the outside.
func _cloth(s: T, at: Callable, across: int, down: int, outside: Callable, inside: Callable, turn := 1.0, thick := 0.02) -> void:
	for side: float in [1.0, -1.0]:
		var base := s.verts.size()
		for i in down + 1:
			for j in across + 1:
				var u := float(j) / float(across) * 2.0 - 1.0
				var v := float(i) / float(down)
				var du: Vector3 = (at.call(minf(u + 0.03, 1.0), v) as Vector3) - (at.call(maxf(u - 0.03, -1.0), v) as Vector3)
				var dv: Vector3 = (at.call(u, minf(v + 0.02, 1.0)) as Vector3) - (at.call(u, maxf(v - 0.02, 0.0)) as Vector3)
				var n := du.cross(dv).normalized() * turn * side
				s.verts.append((at.call(u, v) as Vector3) + n * thick * 0.5)
				s.norms.append(n)
				s.cols.append((outside if side > 0.0 else inside).call(u, v))
		for i in down:
			for j in across:
				var p := base + i * (across + 1) + j
				var q := p + across + 1
				s.idx.append_array([p, q, p + 1, p + 1, q, q + 1])


## Little shining stars set flat on whatever lies there.
func _twinkle(s: T, at: Vector3, n: Vector3, size: float, col: Color, points := 4) -> void:
	n = n.normalized()
	var x := UP.cross(n)
	x = Vector3.RIGHT if x.length_squared() < 0.001 else x.normalized()
	s.plate(T.star(points, size, size * 0.4), Transform3D(Basis(x, n.cross(x), n), at), size * 0.25, col, col, col, size * 0.12)


## A leaf or petal: from `root` along `dir`, its face toward `face`, bending by `fall`.
func _leaf(s: T, root: Vector3, dir: Vector3, face: Vector3, length: float, wide: float, from: Color, to: Color, fall := Vector3.ZERO, steps := 4, sides := 4) -> void:
	s.tuft(root, dir.normalized(), fall, length, Vector2(wide, wide * 0.24), from, to, face, steps, sides)


## A blossom facing `n`: `cup` 0 flat .. 1 a bud.
func _blossom(s: T, at: Vector3, n: Vector3, size: float, inner: Color, outer: Color, heart: Color, petals := 5, cup := 0.35, steps := 3, sides := 4, turn := 0.0) -> void:
	n = n.normalized()
	var x := n.cross(Vector3.BACK if absf(n.z) < 0.8 else UP).normalized()
	var y := n.cross(x)
	for i in petals:
		var a := TAU * float(i) / float(petals) + turn
		var out := x * cos(a) + y * sin(a)
		var dir := (out * (1.0 - cup * 0.8) + n * (0.12 + cup)).normalized()
		_leaf(s, at + out * size * 0.06, dir, (n - out * cup).normalized(), size, size * 0.5 * (5.0 / float(petals) if petals > 5 else 1.0), inner, outer, (out * 0.2 - n * 0.12), steps, sides)
	s.ball(at + n * size * 0.14, ONE * size * 0.2, heart.lightened(0.2), heart, 6, 4)


## `keys` (points, radii or colours) run through smoothly in `n` + 1 steps.
static func _smooth(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var f := float(i) / float(n) * float(last)
		var k := mini(int(f), last - 1)
		if keys[0] is Vector3:
			out.append((keys[k] as Vector3).cubic_interpolate(keys[k + 1], keys[maxi(k - 1, 0)], keys[mini(k + 2, last)], f - float(k)))
		else:
			out.append(lerp(keys[k], keys[k + 1], f - float(k)))
	return out


# --- ห้วงจักรวาลวิบัติ ---------------------------------------------------------------------

## Loose boulders held together by the star that burns in its chest.
func void_golem(s: T) -> void:
	s.rig = "biped"
	s.strike = "spin"
	s.rim = Color("c8b8ff")
	s.rim_amount = 0.55
	var top := Color("aea8de")
	var low := Color("4d4690")
	var gold := Color("ffce4a")
	var pink := Color("f07ae0")
	var plum := Color("8a2fa8")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.24, 0.42, 0))
		_stone(s, Vector3(side * 0.27, 0.17, 0.05), Vector3(0.23, 0.19, 0.28), top, low, 3 + int(side), 16, 10)
		s.paint(T.GLOW)
		s.ball(Vector3(side * 0.25, 0.385, 0.0), ONE * 0.085, gold, Color("ff9a3a"), 10, 6)
		s.paint(T.LIT)
	_stone(s, Vector3(0, 0.55, 0), Vector3(0.36, 0.17, 0.3), top.darkened(0.12), low.darkened(0.1), 8, 16, 9)
	s.bone("chest", "body", Vector3(0, 0.6, 0))
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.71, 0), Vector3(0.2, 0.1, 0.18), gold, Color("ff9a3a"), 12, 6)
	s.paint(T.LIT)
	var c := Vector3(0, 1.04, 0)
	var r := Vector3(0.58, 0.4, 0.44)
	var skin := s.tris()
	_stone(s, c, r, top, low, 21, 26, 15)
	s.cling(skin)
	# The star core in its dark hollow, light creeping out along the cracks.
	var core: Array = s._on(c, r, 0, -6, Vector2.ZERO, 0.0)
	var front := Vector3(0, 0.04, 1).normalized()
	s.ring((core[0] as Vector3) - front * 0.01, front, 0.225, 0.045, top.lightened(0.12), low, 22, 6)
	s.paint(T.UNLIT)
	s.dome((core[0] as Vector3) - front * 0.02, front, UP, 0.225, 0.225, 0.05, Color("2c1c58"), Color("4a2a80"), 18, 3)
	s.paint(T.GLOW)
	s.plate(T.star(5, 0.2, 0.1), Transform3D(Basis(Vector3.RIGHT, UP, front), (core[0] as Vector3) + front * 0.05), 0.03, Color("fff2b0"), Color("ffb02e"), Color("ff8a2a"), 0.05)
	for k: Array in [[[0.4, 0.3], [0.62, 0.5], [0.76, 0.36], [1.05, 0.56]], [[-0.4, 0.3], [-0.62, 0.52], [-0.78, 0.4], [-1.04, 0.62]], [[0.4, -0.3], [0.66, -0.36], [0.8, -0.6]], [[-0.4, -0.3], [-0.68, -0.32], [-0.82, -0.56]]]:
		var pts := PackedVector2Array()
		for q: Array in k:
			pts.append(Vector2(q[0], q[1]))
		s.line_on(c, r, 0, -4, pts, 0.03, Color("ffc24a"))
	s.paint(T.LIT)
	s.cling()
	# Crystals grown out of its back and shoulders.
	s.gloss(0.5)
	for k: Array in [[0.0, 1.32, -0.24, 0.0, 1.0, -0.55, 0.52, 0.12], [0.24, 1.26, -0.26, 0.5, 1.0, -0.6, 0.4, 0.095], [-0.26, 1.26, -0.24, -0.6, 1.0, -0.5, 0.36, 0.09], [0.08, 1.06, -0.36, 0.2, 0.45, -1.0, 0.36, 0.1], [-0.16, 0.94, -0.36, -0.4, 0.2, -1.0, 0.28, 0.08]]:
		_crystal(s, Vector3(k[0], k[1], k[2]), Vector3(k[3], k[4], k[5]), k[6], k[7], pink, plum)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.66, 1.24, 0)
		s.bone("arm_" + tag, "chest", Vector3(side * 0.56, 1.2, 0))
		_stone(s, sh + Vector3(side * 0.04, 0.02, 0), Vector3(0.25, 0.22, 0.24), top.lightened(0.06), low, 30 + int(side) * 4, 16, 10)
		s.gloss(0.5)
		_crystal(s, sh + Vector3(side * 0.08, 0.14, -0.04), Vector3(side * 0.5, 1, -0.1), 0.3, 0.075, pink, plum)
		_crystal(s, sh + Vector3(side * 0.18, 0.08, 0.04), Vector3(side * 1.0, 0.6, 0.1), 0.2, 0.055, pink, plum)
		s.gloss(0.0)
		s.paint(T.GLOW)
		s.ball(sh + Vector3(side * 0.09, -0.24, 0.05), ONE * 0.1, gold, Color("ff9a3a"), 10, 6)
		s.paint(T.LIT)
		s.bone("hand_" + tag, "arm_" + tag, sh + Vector3(side * 0.09, -0.28, 0.06))
		var fc := sh + Vector3(side * 0.13, -0.56, 0.12)
		var fr := Vector3(0.28, 0.31, 0.3)
		var fist := s.tris()
		_stone(s, fc, fr, top, low.darkened(0.08), 44 + int(side) * 5, 20, 12)
		s.cling(fist)
		s.paint(T.GLOW)
		s.line_on(fc, fr, side * 20, 14, PackedVector2Array([Vector2(0, 0.5), Vector2(0.34, 0.0), Vector2(0, -0.5), Vector2(-0.34, 0.0), Vector2(0, 0.5)]), 0.024, gold, false)
		s.paint(T.LIT)
		s.cling()
	# The head: a round boulder with a brow of stone and a crystal crest.
	s.bone("head", "chest", Vector3(0, 1.42, 0.06))
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.43, 0.06), Vector3(0.16, 0.08, 0.14), gold, Color("ff9a3a"), 10, 6)
	s.paint(T.LIT)
	var hc := Vector3(0, 1.75, 0.12)
	var hr := Vector3(0.45, 0.35, 0.38)
	var face := s.tris()
	_stone(s, hc, hr, top.lightened(0.1), low.lightened(0.08), 63, 26, 15, 9.0)
	s.cling(face)
	s.eyes("head", hc, hr, 25, -3, 0.125, Color("a8480a"), Color("ffd04a"), "angry", low.lightened(0.05))
	s.line_on(hc, hr, 0, -30, T.arc(0.26, 0.12), 0.018, Color("2c1c58"))
	s.cling()
	s.gloss(0.5)
	for k: Array in [[0.0, 2.02, 0.06, 0.0, 1.0, -0.15, 0.36, 0.1], [0.17, 1.99, 0.02, 0.45, 1.0, -0.2, 0.26, 0.08], [-0.17, 1.99, 0.02, -0.45, 1.0, -0.2, 0.26, 0.08]]:
		_crystal(s, Vector3(k[0], k[1], k[2]), Vector3(k[3], k[4], k[5]), k[6], k[7], pink, plum)
	s.gloss(0.0)
	# Chips of a shattered moon circling it.
	s.bone("spin_stones", "body", Vector3(0, 0.9, 0))
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.5
		var p := Vector3(cos(a) * 1.18, 0.78 + 0.2 * sin(float(i) * 2.3), sin(a) * 1.18)
		if i % 2 == 0:
			_stone(s, p, Vector3(0.12, 0.09, 0.11), top, low, 70 + i, 10, 6)
		else:
			_crystal(s, p - Vector3(0, 0.12, 0), Vector3(0.2, 1, 0.1), 0.26, 0.07, pink, plum)


## The ghost of a star that burnt out: an ashen star with embers in its cracks.
func star_wraith(s: T) -> void:
	s.rig = "float"
	s.rim = Color("bfe8ff")
	s.rim_amount = 0.6
	var ash := Color("bcb8dc")
	var ash_low := Color("6c66a8")
	var robe := Color("3f49b4")
	var hem := Color("7fdcf4")
	var ember := Color("ffb04a")
	# A robe that thins into a wisp.
	var rings := []
	for k: Array in [[1.08, 0.16, 0.0], [1.0, 0.27, 0.0], [0.88, 0.335, 0.1], [0.74, 0.36, 0.25], [0.6, 0.365, 0.4], [0.47, 0.34, 0.55], [0.37, 0.28, 0.7]]:
		rings.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.88), "col": robe.lerp(hem, k[2])})
	s.loft(rings, 22)
	s.flex(["tail", "tail2", "tail3"], "body", [Vector3(0, 0.44, 0), Vector3(0.01, 0.28, -0.03), Vector3(0.05, 0.12, -0.12), Vector3(0.13, -0.02, -0.26), Vector3(0.24, -0.1, -0.42), Vector3(0.36, -0.08, -0.54), Vector3(0.42, 0.04, -0.58), Vector3(0.38, 0.12, -0.54)],
		[Vector2(0.31, 0.28), Vector2(0.27, 0.25), Vector2(0.21, 0.2), Vector2(0.155, 0.15), Vector2(0.11, 0.11), Vector2(0.075, 0.075), Vector2(0.045, 0.045), Vector2(0.012, 0.012)], [robe.lerp(hem, 0.55), robe.lerp(hem, 0.7), robe.lerp(hem, 0.8), hem, hem, hem.lightened(0.2), hem.lightened(0.3), Color.WHITE], 14)
	s.bone("body")
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(out.x * 0.33, 0.52, out.z * 0.29), out * 0.42 + Vector3(0, -1, -0.12), out * 0.16, 0.34 + 0.09 * sin(float(i) * 2.7), Vector2(0.1, 0.03), robe.lerp(hem, 0.45), hem.lightened(0.15), out, 4, 6)
	s.paint(T.GLOW)
	for k: Array in [[40, 0.74, 0.05], [-52, 0.66, 0.04], [150, 0.78, 0.05], [-140, 0.62, 0.045], [84, 0.6, 0.035], [18, 0.6, 0.03], [-96, 0.8, 0.035], [-170, 0.88, 0.035]]:
		var a := deg_to_rad(float(k[0]))
		var out := Vector3(sin(a), 0.1, cos(a) * 0.9)
		_twinkle(s, Vector3(out.x * 0.365, k[1], out.z * 0.36), out, k[2], Color("fff0b8"))
	s.paint(T.LIT)
	# A ragged collar.
	for i in 11:
		var a := TAU * float(i) / 11.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(out.x * 0.13, 1.06, out.z * 0.13), out + Vector3(0, -0.5, 0), Vector3(0, -0.35, 0), 0.3, Vector2(0.095, 0.035), Color("5c3fb0"), Color("a878f0"), out.cross(UP).cross(out), 4, 6)
	# Wide sleeves, ember light cupped in the hands.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.24, 0.94, 0.02)
		s.bone("arm_" + tag, "body", sh)
		var end := sh + Vector3(side * 0.27, -0.16, 0.2)
		s.tube([sh - Vector3(side * 0.06, 0, 0.02), sh.lerp(end, 0.4) + Vector3(0, 0.02, 0), end, end + (end - sh) * 0.1], [Vector2(0.09, 0.09), Vector2(0.11, 0.11), Vector2(0.17, 0.15), Vector2(0.19, 0.165)], [robe, robe.lerp(hem, 0.2), robe.lerp(hem, 0.65), hem], 14, UP)
		s.ball(end + (end - sh) * 0.02, Vector3(0.14, 0.13, 0.12), Color("2a2470"), Color("1c1650"), 10, 6)
		s.bone("hand_" + tag, "arm_" + tag, end)
		s.ball(end + Vector3(side * 0.08, -0.01, 0.08), Vector3(0.085, 0.075, 0.085), ash, ash_low, 10, 7)
		s.paint(T.GLOW)
		_twinkle(s, end + Vector3(side * 0.13, 0.13, 0.15), Vector3(side * 0.4, 0.2, 1), 0.1, ember, 5)
		s.paint(T.LIT)
	# The star itself; one point has broken away.
	s.bone("head", "body", Vector3(0, 1.1, 0))
	var c := Vector3(0, 1.52, 0.04)
	var cut := Vector3(sin(TAU * 0.2), cos(TAU * 0.2), 0)
	var reach := func(d: Vector3) -> float:
		var q := sqrt(d.x * d.x + d.y * d.y)
		var t := absf(fposmod(atan2(d.x, d.y) / TAU * 5.0 + 0.5, 1.0) - 0.5) * 2.0
		var rr := lerpf(0.42, 0.68, pow(0.5 + 0.5 * cos(PI * t), 1.25))
		var out := 1.0 / sqrt(pow(q / rr, 2.0) + pow(d.z / 0.33, 2.0))
		var over := d.dot(cut)
		return minf(out, 0.5 / over) if over > 0.6 else out
	var skin := s.tris()
	_form(s, c, reach, ash.lightened(0.08), ash_low, 45, 12, Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
	s.cling(skin)
	var r := Vector3(0.42, 0.42, 0.33)
	s.eyes("head", c, r, 26, -6, 0.16, Color("5a2478"), Color("ff9a5a"), "cute")
	# Brows that slope like a sigh.
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, side * 26, 21, PackedVector2Array([Vector2(-side * 0.16, 0.07), Vector2(0, 0.045), Vector2(side * 0.17, -0.07)]), 0.026, Color("4a3a80"))
	s.paint(T.UNLIT)
	s.line_on(c, r, 0, -29, T.arc(0.1, -0.09), 0.022, Color("3a1c58"))
	s.paint(T.LIT)
	s.cheeks(c, r, 50, -27, 0.11, Color("b08ad8"))
	s.paint(T.GLOW)
	for k: Array in [[[1.2, 0.5], [1.05, 0.42], [0.98, 0.54]], [[-0.2, 1.0], [-0.12, 0.84], [-0.24, 0.7], [-0.16, 0.56]], [[-1.32, 0.3], [-1.16, 0.36], [-1.04, 0.24]]]:
		var pts := PackedVector2Array()
		for q: Array in k:
			pts.append(Vector2(q[0], q[1]))
		s.line_on(c, r, 0, 0, pts, 0.026, ember)
	s.dome(c + cut * 0.498, cut, Vector3.BACK, 0.17, 0.2, 0.07, Color("ffd878"), Color("ff7a34"), 14, 3)
	s.paint(T.LIT)
	s.cling()
	_stone(s, c + cut * 0.68 + Vector3(0.0, 0.05, 0), Vector3(0.085, 0.085, 0.09), ash, ash_low, 5, 10, 6)
	_stone(s, c + cut * 0.78 + Vector3(-0.06, 0.2, 0.02), Vector3(0.05, 0.05, 0.05), ash, ash_low, 6, 8, 5)
	# The little worlds it still holds in its pull.
	s.bone("spin_worlds", "body", Vector3(0, 0.7, 0))
	s.gloss(0.4)
	s.ring(Vector3(0, 0.7, 0), Vector3(0.22, 1, 0.12), 0.68, 0.014, Color("ffe49a"), Color("c89038"), 40, 5)
	var x := Vector3(0.22, 1, 0.12).normalized().cross(Vector3.BACK).normalized()
	var z := x.cross(Vector3(0.22, 1, 0.12).normalized())
	for k: Array in [[0.3, 0.1, "f28ab8", "a83a80"], [2.5, 0.075, "8af0d8", "2f9aa8"], [4.4, 0.09, "ffc860", "d8782a"]]:
		s.ball(Vector3(0, 0.7, 0) + (x * cos(k[0]) + z * sin(k[0])) * 0.68, ONE * float(k[1]), Color(k[2]), Color(k[3]), 12, 8)


## A sleek hunter that steps out of rifts, with scythes for arms.
func rift_stalker(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("b0fff4")
	s.rim_amount = 0.5
	var aqua := Color("4fcfd0")
	var teal := Color("1f7f9c")
	var navy := Color("3a3a82")
	var night := Color("23225a")
	var pink := Color("ff5ac0")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.2, 0.62, -0.06)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.05, -0.06, 0.03), Vector3(0.17, 0.24, 0.21), aqua, teal, 12, 7)
		s.limb([hip + Vector3(side * 0.06, -0.22, 0.1), hip + Vector3(side * 0.07, -0.38, -0.08), hip + Vector3(side * 0.08, -0.54, 0.02)], [Vector2(0.105, 0.105), Vector2(0.085, 0.085), Vector2(0.09, 0.09)], [navy, navy, night], 8)
		s.ball(hip + Vector3(side * 0.08, -0.55, 0.1), Vector3(0.13, 0.075, 0.18), navy, night, 12, 7)
		for k in 2:
			s.spike(hip + Vector3(side * 0.08 + (float(k) - 0.5) * 0.12, -0.565, 0.22), Vector3((float(k) - 0.5) * 0.4, -0.1, 1), Vector3(0, -0.15, 0), 0.16, 0.05, aqua, Color("e8fffc"), 3)
		s.spike(hip + Vector3(side * 0.08, 0.02, 0.2), Vector3(side * 0.2, 0.7, 0.8), Vector3(0, 0.3, 0), 0.16, 0.06, aqua, Color("d8fffa"), 3)
	s.bone("chest", "body", Vector3(0, 0.62, 0))
	var c := Vector3(0, 0.84, 0.0)
	var r := Vector3(0.32, 0.36, 0.3)
	s.ball(c, r, navy, night, 16, 10)
	# Plates down the back, a rift in the chest.
	for i in 4:
		var y := 1.08 - 0.15 * float(i)
		s.ball(Vector3(0, y, -0.17 - 0.03 * sin(float(i))), Vector3(0.27 - 0.025 * float(i), 0.13, 0.17), aqua.lerp(teal, float(i) * 0.2), teal, 14, 7)
		s.spike(Vector3(0, y + 0.04, -0.3), Vector3(0, 0.8, -1), Vector3(0, 0.15, 0), 0.17, 0.05, aqua, Color("d8fffa"), 3)
	s.paint(T.GLOW)
	s.patch(c, r, 0, -2, PackedVector2Array([Vector2(0, 0.52), Vector2(0.14, 0.1), Vector2(0.2, 0.0), Vector2(0.14, -0.1), Vector2(0, -0.52), Vector2(-0.14, -0.1), Vector2(-0.2, 0), Vector2(-0.14, 0.1)]), Color("ff9ade"), pink, 0.012, 2)
	s.paint(T.LIT)
	# Tail with a blade of rift light.
	var path := [Vector3(0, 0.62, -0.2), Vector3(0, 0.5, -0.42), Vector3(0.02, 0.42, -0.66), Vector3(0.06, 0.44, -0.9), Vector3(0.12, 0.56, -1.1), Vector3(0.16, 0.74, -1.2)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.19, 0.19), Vector2(0.15, 0.15), Vector2(0.115, 0.115), Vector2(0.09, 0.09), Vector2(0.065, 0.065), Vector2(0.045, 0.045)], [navy, navy, navy, navy.lerp(teal, 0.5), teal, aqua], 12)
	s.bone("tail3")
	_blade(s, Transform3D(Basis(Vector3(0, 0.2, -1).normalized(), Vector3(0.1, 1, 0.2).normalized(), Vector3.RIGHT), Vector3(0.16, 0.7, -1.2)), 0.52, aqua, pink)
	# Arms, folded like a mantis's, each a long crescent.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.32, 1.06, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		s.ball(sh + Vector3(side * 0.05, 0.02, 0), Vector3(0.17, 0.15, 0.17), aqua, teal, 12, 7)
		s.spike(sh + Vector3(side * 0.12, 0.08, -0.03), Vector3(side, 0.7, -0.4), Vector3(0, 0.2, 0), 0.2, 0.06, aqua, Color("d8fffa"), 3)
		var elbow := sh + Vector3(side * 0.2, -0.24, -0.04)
		var wrist := elbow + Vector3(side * 0.04, 0.0, 0.26)
		s.limb([sh, elbow, wrist], [Vector2(0.1, 0.1), Vector2(0.085, 0.085), Vector2(0.09, 0.09)], [navy, navy, night], 10, Vector3.RIGHT)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist, Vector3(0.115, 0.115, 0.13), aqua, teal, 12, 8)
		var out := Vector3(side * 0.85, 0.3, 0.6).normalized()
		var edge := Vector3(side * 0.12, -0.75, 0.6)
		edge = (edge - out * edge.dot(out)).normalized()
		_blade(s, Transform3D(Basis(edge, out, edge.cross(out)), wrist + Vector3(0, 0.02, 0.0)), 0.92, aqua, pink)
		_blade(s, Transform3D(Basis(edge, -out, edge.cross(-out)), wrist + Vector3(0, 0.02, 0.0)), 0.3, aqua, pink)
	# The head: a dark visor under a swept helm.
	s.bone("head", "chest", Vector3(0, 1.16, 0.06))
	var hc := Vector3(0, 1.5, 0.12)
	var hr := Vector3(0.43, 0.36, 0.42)
	s.ball(hc, hr, aqua.lightened(0.08), teal, 22, 12)
	s.ball(hc + Vector3(0, -0.2, 0.12), Vector3(0.28, 0.16, 0.3), navy, night, 16, 8)
	s.patch(hc, hr, 0, -4, PackedVector2Array([Vector2(-1.0, 0.3), Vector2(-0.8, 0.42), Vector2(-0.45, 0.42), Vector2(-0.16, 0.3), Vector2(0, 0.2), Vector2(0.16, 0.3), Vector2(0.45, 0.42), Vector2(0.8, 0.42), Vector2(1.0, 0.3), Vector2(0.94, 0.0), Vector2(0.75, -0.3), Vector2(0.36, -0.48), Vector2(0, -0.52), Vector2(-0.36, -0.48), Vector2(-0.75, -0.3), Vector2(-0.94, 0.0)]), Color("302e74"), Color("1e1c50"), 0.02, 5)
	s.eyes("head", hc, hr, 25, -2, 0.145, Color("c0207a"), Color("ffa0e0"), "angry", Color("35337c"))
	s.line_on(hc, hr, 0, -25, PackedVector2Array([Vector2(-0.16, 0.0), Vector2(-0.08, -0.05), Vector2(0, 0.0), Vector2(0.08, -0.05), Vector2(0.16, 0.0)]), 0.02, Color("9adcf0"))
	s.gloss(0.3)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", hc + Vector3(side * 0.28, 0.2, -0.1))
		s.spike(hc + Vector3(side * 0.27, 0.18, -0.08), Vector3(side * 0.6, 0.75, -0.75), Vector3(-side * 0.05, 0.3, -0.2), 0.56, 0.12, teal, Color("d8fffa"), 6, 7)
		s.spike(hc + Vector3(side * 0.36, 0.0, -0.1), Vector3(side * 0.8, 0.25, -0.8), Vector3(0, 0.15, -0.2), 0.34, 0.085, teal, Color("d8fffa"), 4, 6)
	s.bone("head")
	for i in 3:
		s.spike(hc + Vector3(0, 0.33 - 0.05 * float(i * i), 0.1 - 0.19 * float(i)), Vector3(0, 1, -0.7 - 0.3 * float(i)), Vector3(0, 0.1, -0.2), 0.27, 0.075, pink.darkened(0.2), Color("ffb8ec"), 4)
	s.gloss(0.0)
	# A scarf that never settles.
	s.bone("chest")
	s.ring(Vector3(0, 1.17, 0.02), Vector3(0, 1, 0.12), 0.24, 0.075, Color("e83a9c"), Color("8c1c74"), 18, 6)
	for k in 2:
		s.bone("sway_scarf%d" % k, "chest", Vector3(0.1 - 0.2 * k, 1.16, -0.2))
		var side := 1.0 - 2.0 * float(k)
		s.tube([Vector3(side * 0.08, 1.18, -0.2), Vector3(side * 0.18, 1.16, -0.42), Vector3(side * 0.28, 1.04, -0.62), Vector3(side * 0.4, 1.02, -0.82), Vector3(side * 0.46, 0.92, -1.0)], [Vector2(0.06, 0.03), Vector2(0.09, 0.022), Vector2(0.11, 0.02), Vector2(0.12, 0.018), Vector2(0.004, 0.004)], [Color("e83a9c"), Color("e83a9c"), Color("c82c90"), Color("a82488"), Color("8c1c74")], 8, Vector3.RIGHT)


## A crescent blade standing on `at` (y along it, x toward its edge), the edge alight.
func _blade(s: T, at: Transform3D, length: float, back: Color, edge: Color) -> void:
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var glow := PackedVector2Array()
	for i in 9:
		var t := float(i) / 8.0
		var spine := Vector2(-0.16 * sin(PI * t * 0.9) + 0.3 * t * t, t) * length
		var w := length * 0.29 * pow(1.0 - t, 0.6) * (0.55 + 0.45 * sin(PI * minf(t * 1.6 + 0.2, 1.0)))
		inner.append(spine - Vector2(0.05 * length * (1.0 - t), 0))
		outer.append(spine + Vector2(w * 0.72, 0))
		glow.append(spine + Vector2(w + 0.004, 0))
	var blade := PackedVector2Array(inner)
	for i in range(outer.size() - 2, -1, -1):
		blade.append(outer[i])
	s.gloss(0.5)
	_strip(s, at, inner, outer, 0.05 * length + 0.014, back.lerp(Color("d8f8ff"), 0.45), back)
	s.gloss(0.0)
	s.paint(T.GLOW)
	_strip(s, at, outer, glow, 0.02 * length + 0.008, edge.lightened(0.35), edge)
	s.paint(T.LIT)


## A long flat body between two lines in the plane of `at`, sharp along the second.
func _strip(s: T, at: Transform3D, a: PackedVector2Array, b: PackedVector2Array, thick: float, tip: Color, root: Color) -> void:
	var n := a.size()
	for side: float in [1.0, -1.0]:
		var base := s.verts.size()
		for i in n:
			var t := float(i) / float(n - 1)
			var h := thick * (1.0 - t * 0.85) * 0.5 * side
			for k in 3:
				var q := a[i].lerp(b[i], float(k) * 0.5)
				s.verts.append(at * Vector3(q.x, q.y, h * [0.35, 1.0, 0.1][k]))
				s.norms.append((at.basis * Vector3([-0.8, 0.0, 0.5][k], 0, side)).normalized())
				s.cols.append(root.lerp(tip, t).darkened(0.12 if k == 0 else 0.0))
		for i in n - 1:
			for k in 2:
				var p := base + i * 3 + k
				s.idx.append_array([p, p + 3, p + 1, p + 1, p + 3, p + 4])
	# The back of the blade, closed.
	var spine := s.verts.size()
	for i in n:
		var h := thick * (1.0 - float(i) / float(n - 1) * 0.85) * 0.5 * 0.35
		for side: float in [1.0, -1.0]:
			s.verts.append(at * Vector3(a[i].x, a[i].y, h * side))
			s.norms.append((at.basis * Vector3(-1, 0, 0)).normalized())
			s.cols.append(root.darkened(0.12))
	for i in n - 1:
		var p := spine + i * 2
		s.idx.append_array([p, p + 1, p + 2, p + 2, p + 1, p + 3])


## Arms without end: a wide-eyed octopus from between the stars.
func tentacle_horror(s: T) -> void:
	s.rig = "hop"
	s.strike = "cast"
	s.rim = Color("ffc0ff")
	s.rim_amount = 0.5
	var top := Color("dc7ae6")
	var low := Color("7e36b4")
	var under := Color("f6b8dc")
	var c := Vector3(0, 0.98, 0)
	var r := Vector3(0.66, 0.6, 0.6)
	# The mantle: a tall soft dome that droops back.
	var reach := func(d: Vector3) -> float:
		var up := maxf(d.y, 0.0)
		var q := Vector3(d.x / (0.66 + 0.05 * up), d.y / (0.58 + 0.16 * up), (d.z + 0.3 * up * up) / 0.6)
		return 1.0 / q.length()
	var skin := s.tris()
	s.gloss(0.45)
	_form(s, c, reach, top, low, 30, 18)
	s.gloss(0.0)
	s.cling(skin)
	for k: Array in [[62, 40, 0.13], [80, 22, 0.08], [-70, 34, 0.11], [-52, 56, 0.08], [150, 30, 0.17], [-160, 48, 0.12], [-130, 14, 0.13], [110, 52, 0.1], [178, 4, 0.12]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], float(k[2]) * 0.86, 12), low.lerp(top, 0.45), low.lerp(top, 0.3), 0.007, 2)
	s.eyes("body", c, r, 25, -2, 0.175, Color("0e5a78"), Color("6af4d8"), "cute")
	# Three small eyes more, awake on its brow.
	s.paint(T.GLOW)
	for k: Array in [[0, 34, 0.062], [-16, 29, 0.046], [16, 29, 0.046]]:
		s.patch(c, r, k[0], k[1], T.leaf(float(k[2]) * 3.4, float(k[2]) * 1.5), Color("fff3a8"), Color("ffc040"), 0.02, 2)
	s.paint(T.UNLIT)
	for k: Array in [[0, 39, 0.028], [-16, 33, 0.02], [16, 33, 0.02]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], float(k[2]) * 2.2, 8), Color("3a1050"), Color("3a1050"), 0.032, 1)
	s.paint(T.LIT)
	s.mouth(c, r, 0, -13, 0.2, 0.24, 2, Color("3a0c44"))
	s.cheeks(c, r, 49, -20, 0.12, Color("ff8ac0"))
	s.cling()
	# Ear fins.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := Vector3(side * 0.56, 1.24, -0.08)
		s.bone("ear_" + tag, "body", root)
		var fin := PackedVector2Array([Vector2(0, -0.14), Vector2(0.22, -0.2), Vector2(0.24, -0.08), Vector2(0.42, -0.06), Vector2(0.38, 0.06), Vector2(0.54, 0.16), Vector2(0.4, 0.22), Vector2(0.44, 0.38), Vector2(0.2, 0.3), Vector2(0, 0.16)])
		var at := Transform3D(Basis(Vector3(side, 0.25, -0.35).normalized(), Vector3(-side * 0.25, 1, 0).normalized(), Vector3(side, 0.25, -0.35).normalized().cross(Vector3(-side * 0.25, 1, 0).normalized())), root - Vector3(side * 0.05, 0, 0))
		s.plate(fin, at, 0.045, Color("8af0e4"), top, low, 0.03)
	# Eight arms on the ground, curling at the ends...
	for i in 6:
		var a: float = deg_to_rad([32.0, -32.0, 90.0, -90.0, 148.0, -148.0][i])
		var out := Vector3(sin(a), 0, cos(a))
		var along := Vector3(cos(a), 0, -sin(a)) * (1.0 if i % 2 == 0 else -1.0)
		var path := []
		for k: Array in [[0.3, 0.62, 0.0], [0.5, 0.36, 0.0], [0.68, 0.17, 0.03], [0.88, 0.1, 0.1], [1.06, 0.12, 0.2], [1.17, 0.23, 0.28], [1.14, 0.36, 0.32], [1.02, 0.39, 0.33], [0.96, 0.31, 0.33]]:
			path.append(out * float(k[0]) + along * float(k[2]) + Vector3(0, k[1], 0))
		_tentacle(s, ["sway_t%d" % i, "sway_t%db" % i], "body", path, 0.2, top, low, under, out, 0.0)
	# ...and two that reach.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var path := []
		for k: Array in [[0.44, 0.7, 0.22], [0.66, 0.6, 0.4], [0.88, 0.66, 0.5], [1.02, 0.84, 0.52], [1.04, 1.04, 0.5], [0.94, 1.19, 0.5], [0.8, 1.2, 0.52], [0.75, 1.08, 0.54], [0.82, 1.01, 0.55]]:
			path.append(Vector3(side * (float(k[0]) * 1.12 + 0.03), k[1], float(k[2]) - 0.05))
		_tentacle(s, ["arm_" + tag, "sway_a" + tag], "body", path, 0.17, top, low, under, Vector3(0, 0, 1), 1.0)


## One tentacle with its row of suckers toward `face` (or, `reach` 0, under its curl).
func _tentacle(s: T, names: Array, parent: String, path: Array, thick: float, top: Color, low: Color, under: Color, face: Vector3, reach: float) -> void:
	path = _smooth(path, 13)
	var radii := []
	var tones := []
	var last := path.size() - 1
	for i in path.size():
		var t := float(i) / float(last)
		radii.append(Vector2.ONE * thick * (1.0 - 0.78 * t) * (0.55 if i == last else 1.0))
		tones.append(low.lerp(top, 0.25 + 0.65 * t))
	s.flex(names, parent, path, radii, tones, 9, face if reach > 0.0 else UP.cross(face))
	for i in range(3, last + 1):
		var t := float(i) / float(last)
		s.bone(names[0] if t < 0.45 else names[1])
		var tan: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[i - 1] as Vector3)).normalized()
		var hub: Vector3 = ((path[last] as Vector3) + (path[last - 5] as Vector3)) * 0.5
		var n := face if reach > 0.0 else (hub - (path[i] as Vector3))
		n = (n - tan * n.dot(tan)).normalized()
		if reach == 0.0 and i < 6:
			continue
		var w: float = (radii[i] as Vector2).x
		s.dome((path[i] as Vector3) + n * w * 0.9, n, tan, w * 0.58, w * 0.58, w * 0.35, under, under.darkened(0.12), 8, 1)


## A baby dragon with a star going off behind its ears.
func nova_drake(s: T) -> void:
	s.rig = "quad"
	s.strike = "bite"
	s.rim = Color("ffd08a")
	s.rim_amount = 0.55
	var red := Color("e2446e")
	var plum := Color("7a2a9c")
	var gold := Color("ffbe48")
	var cream := Color("f0c070")
	var cream_low := Color("dc7a50")
	var c := Vector3(0, 0.6, -0.12)
	var r := Vector3(0.42, 0.4, 0.54)
	s.ball(c, r, red, plum, 20, 12)
	s.ball(Vector3(0, 0.6, 0.2), Vector3(0.28, 0.31, 0.29), cream, cream_low, 14, 8)
	for i in 3:
		s.line_on(Vector3(0, 0.6, 0.2), Vector3(0.28, 0.31, 0.29), 0, 6 - i * 24, T.arc(0.5, 0.06), 0.018, cream_low.darkened(0.12))
	for side: float in [-1.0, 1.0]:
		for front: bool in [true, false]:
			var tag := ("f" if front else "b") + ("l" if side > 0.0 else "r")
			var hip := Vector3(side * 0.28, 0.44, 0.16 if front else -0.42)
			s.bone("leg_" + tag, "body", hip)
			s.ball(hip + Vector3(side * 0.04, 0.0, 0), Vector3(0.18, 0.23, 0.2) * (1.0 if front else 1.15), red.lerp(plum, 0.2), plum, 12, 7)
			s.limb([hip + Vector3(side * 0.04, -0.12, 0), hip + Vector3(side * 0.05, -0.32, 0.03)], [Vector2(0.13, 0.13), Vector2(0.125, 0.125)], [plum.lerp(red, 0.25), plum], 8)
			s.ball(hip + Vector3(side * 0.05, -0.355, 0.08), Vector3(0.15, 0.09, 0.18), plum.lightened(0.06), plum.darkened(0.15), 10, 5)
			for k in 3:
				s.spike(hip + Vector3(side * 0.05 + (float(k) - 1.0) * 0.085, -0.38, 0.21), Vector3((float(k) - 1.0) * 0.2, -0.15, 1), Vector3(0, -0.15, 0), 0.1, 0.038, gold, Color("fff0c0"), 2, 5)
	# Tail with a small sun on it.
	var path := [Vector3(0, 0.62, -0.5), Vector3(0.02, 0.56, -0.74), Vector3(0.08, 0.56, -0.96), Vector3(0.18, 0.66, -1.14), Vector3(0.26, 0.84, -1.22), Vector3(0.26, 1.0, -1.2)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.24, 0.24), Vector2(0.185, 0.185), Vector2(0.14, 0.14), Vector2(0.105, 0.105), Vector2(0.075, 0.075), Vector2(0.05, 0.05)], [red.lerp(plum, 0.3), red.lerp(plum, 0.3), red.lerp(plum, 0.4), red.lerp(plum, 0.55), plum, plum], 12)
	s.bone("tail3")
	_nova(s, Vector3(0.26, 1.06, -1.19), 0.17)
	for i in 3:
		s.bone(["tail", "tail2", "tail2"][i])
		s.spike((path[i] as Vector3) + Vector3(0, 0.22 - 0.05 * i, 0), Vector3(0, 1, -0.5), Vector3(0, 0, -0.2), 0.2 - i * 0.03, 0.07 - i * 0.01, gold, Color("fff0b0"), 3)
	s.bone("body")
	for i in 3:
		s.spike(Vector3(0, 0.98 - 0.03 * float(i), -0.1 - 0.2 * float(i)), Vector3(0, 1, -0.5), Vector3(0, 0, -0.2), 0.22, 0.08, gold, Color("fff0b0"), 3)
	for side: float in [-1.0, 1.0]:
		s.wing_skin(side, Vector3(side * 0.24, 0.92, -0.2), 0.98, 0.78, gold, Color("e8407a"), plum)
	s.bone("body")
	# The head, all eyes and cheeks.
	s.bone("neck", "body", Vector3(0, 0.78, 0.16))
	s.tube([Vector3(0, 0.7, 0.08), Vector3(0, 0.92, 0.2), Vector3(0, 1.1, 0.28)], [Vector2(0.3, 0.3), Vector2(0.26, 0.26), Vector2(0.27, 0.27)], [red], 10)
	s.bone("head", "neck", Vector3(0, 1.0, 0.24))
	var hc := Vector3(0, 1.36, 0.36)
	var hr := Vector3(0.53, 0.46, 0.47)
	# The burst: rays standing round the back of the head.
	s.bone("sway_nova", "head", hc + Vector3(0, 0, -0.2))
	s.paint(T.GLOW)
	for i in 12:
		var a := PI * 0.5 + TAU * float(i) / 12.0
		var out := Vector3(cos(a), sin(a) * 0.95, -0.28)
		var big := i % 2 == 0
		s.tuft(hc + Vector3(0, 0, -0.2) + out * 0.34, out.normalized(), Vector3(0, 0.0, -0.12), 0.52 if big else 0.36, Vector2(0.1, 0.05), Color("ff8a2a") if big else Color("ff5a80"), Color("fff0a0") if big else Color("ffc85a"), Vector3.BACK, 4, 5)
	s.paint(T.LIT)
	s.bone("head")
	for i in 2:
		s.spike(hc + Vector3(0, 0.1 - 0.24 * float(i), -0.4 - 0.02 * float(i)), Vector3(0, 0.6, -1), Vector3(0, 0.1, 0), 0.24, 0.085, gold, Color("fff0b0"), 3)
	s.ball(hc, hr, red.lightened(0.08), red.lerp(plum, 0.45), 20, 12)
	var sc := hc + Vector3(0, -0.13, 0.35)
	var sr := Vector3(0.27, 0.165, 0.24)
	s.ball(sc, sr, red.lightened(0.16), red, 16, 8)
	s.bone("jaw", "head", hc + Vector3(0, -0.2, 0.16))
	s.ball(hc + Vector3(0, -0.245, 0.31), Vector3(0.235, 0.1, 0.24), cream, cream_low, 16, 8)
	s.paint(T.UNLIT)
	s.ball(hc + Vector3(0, -0.2, 0.33), Vector3(0.21, 0.055, 0.215), Color("a02c50"), Color("5a1434"), 12, 4)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.09, 0.075, 0.195), Vector3(0.026, 0.02, 0.02), Color("6a1440"), Color("6a1440"), 7, 5)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.15, -0.08, 0.16), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.1, 0.032, Color("fff0d8"), Color.WHITE, 3, 6)
		s.gloss(0.3)
		s.spike(hc + Vector3(side * 0.24, 0.34, 0.0), Vector3(side * 0.5, 1, -0.3), Vector3(-side * 0.2, 0.1, -0.2), 0.36, 0.085, gold.darkened(0.12), Color("fff4d0"), 6, 8)
		s.gloss(0.0)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.46, 0.08, -0.04))
		_leaf(s, hc + Vector3(side * 0.44, 0.08, -0.04), Vector3(side, 0.28, -0.35), Vector3(side * -0.3, 0.2, 1), 0.38, 0.115, red, gold, Vector3(0, 0.12, 0))
		s.bone("head")
	s.eyes("head", hc, hr, 28, 3, 0.15, Color("16508c"), Color("6af0f4"), "cute")
	s.cheeks(hc, hr, 56, -14, 0.11, Color("ffa05a"))
	s.paint(T.GLOW)
	s.patch(hc, hr, 0, 34, T.star(5, 0.2, 0.09), Color("fff2b0"), gold, 0.02, 2)
	for k: Array in [[70, 50, 0.1], [-80, 30, 0.12], [115, 24, 0.09], [-125, 46, 0.1], [-60, 58, 0.07], [98, 6, 0.07]]:
		s.patch(c, r, k[0], k[1], T.star(4, k[2], float(k[2]) * 0.4), Color("fff0b0"), Color("ffd070"), 0.012, 1)
	s.paint(T.LIT)


## A little sun: a core and its rays.
func _nova(s: T, c: Vector3, size: float) -> void:
	s.paint(T.GLOW)
	s.ball(c, ONE * size * 0.62, Color("fff6c8"), Color("ffc040"), 12, 8)
	for i in 10:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / 10.0
		var a := float(i) * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		s.spike(c + d * size * 0.4, d, Vector3.ZERO, size * 0.95, size * 0.27, Color("ffa03a"), Color("ff6a8a"), 2, 5)
	s.paint(T.LIT)


## He who swallowed the stars: horned and crowned, night for a cape, an eclipse at his head.
func void_emperor(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("d0b0ff")
	s.rim_amount = 0.6
	var robe := Color("6a48cc")
	var robe_low := Color("35267e")
	var plate := Color("4a3aa4")
	var plate_low := Color("2a2064")
	var gold := Color("e8ae3a")
	var gold_low := Color("9a5e20")
	var pale := Color("cfc0ea")
	var pale_low := Color("9880c8")
	var rose := Color("e04aa8")
	var wine := Color("7c1e7c")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.24, 0.62, 0.04)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(0, -0.42, 0.06)], [Vector2(0.17, 0.17), Vector2(0.15, 0.15)], [plate], 10)
		s.gloss(0.4)
		s.ball(hip + Vector3(side * 0.02, -0.52, 0.22), Vector3(0.2, 0.13, 0.32), plate.lightened(0.08), plate_low, 10, 6)
		s.spike(hip + Vector3(side * 0.02, -0.52, 0.48), Vector3(0, 0.25, 1), Vector3(0, 0.4, 0), 0.2, 0.085, gold, Color("ffe49a"), 4)
		s.gloss(0.0)
	# The robe: a bell with a hem of gold.
	s.bone("body")
	var bell := []
	for k: Array in [[1.3, 0.38, 0.3, 0.0], [1.14, 0.41, 0.33, 0.1], [0.95, 0.5, 0.41, 0.3], [0.7, 0.63, 0.53, 0.55], [0.45, 0.74, 0.64, 0.8], [0.27, 0.81, 0.71, 1.0]]:
		bell.append({"c": Vector3(0, k[0], -0.02), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": robe.lerp(robe_low, k[3])})
	var skirt := s.tris()
	s.loft(bell, 24)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.27, -0.02), UP, 0.81, 0.05, gold, gold_low, 24, 5, 0.875)
	s.gloss(0.0)
	var rc := Vector3(0, 0.72, -0.02)
	var rr := Vector3(0.63, 0.5, 0.53)
	s.cling(skirt)
	# A stole of rose silk down the front, edged with gold.
	var stole := func(u: float, v: float) -> Vector3:
		var row := T.sample([[1.24, 0.385, 0.315], [1.14, 0.41, 0.33], [0.95, 0.5, 0.41], [0.7, 0.63, 0.53], [0.45, 0.74, 0.64], [0.2, 0.83, 0.73]], lerpf(1.24, 0.2, v))
		var a := u * lerpf(0.42, 0.36, v)
		return Vector3(sin(a) * float(row[1]), row[0], cos(a) * float(row[2]) - 0.02 + 0.035)
	var silk := func(u: float, v: float) -> Color:
		return gold if absf(u) > 0.8 or v > 0.94 else rose.lerp(wine, v)
	_cloth(s, stole, 8, 9, silk, silk, -1.0, 0.03)
	s.paint(T.GLOW)
	_twinkle(s, Vector3(0, 0.62, 0.62), Vector3(0, 0.35, 1), 0.13, Color("ffe08a"), 8)
	_twinkle(s, Vector3(0, 0.88, 0.49), Vector3(0, 0.4, 1), 0.06, Color("ffe08a"))
	_twinkle(s, Vector3(0, 0.39, 0.7), Vector3(0, 0.2, 1), 0.06, Color("ffe08a"))
	for k: Array in [[52, 14, 0.06], [66, -12, 0.08], [44, -26, 0.05], [84, 6, 0.05], [-50, 8, 0.07], [-66, -20, 0.06], [-80, 12, 0.05], [-42, -28, 0.05]]:
		s.patch(rc, rr, k[0], k[1], T.star(4, k[2], float(k[2]) * 0.38), Color("fff0c8"), Color("d8c8ff"), 0.012, 1)
	s.paint(T.LIT)
	s.cling()
	# The breastplate, a dying star in it.
	s.bone("chest", "body", Vector3(0, 1.2, 0))
	var c := Vector3(0, 1.52, 0)
	var r := Vector3(0.48, 0.42, 0.36)
	s.gloss(0.35)
	s.ball(c, r, plate.lightened(0.1), plate_low, 16, 9)
	s.ring(Vector3(0, 1.24, 0), UP, 0.4, 0.06, gold, gold_low, 18, 5, 0.82)
	s.ball(Vector3(0, 1.24, 0.34), Vector3(0.12, 0.12, 0.05), gold.lightened(0.15), gold_low, 12, 7)
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, 0, 6, PackedVector2Array([Vector2(side * 0.12, -0.52), Vector2(side * 0.34, -0.2), Vector2(side * 0.36, 0.14), Vector2(side * 0.74, 0.52)]), 0.026, gold, false)
	s.gloss(0.0)
	s.paint(T.UNLIT)
	s.patch(c, r, 0, 4, T.circle(0.27, 0.3, 16), Color("1c1040"), Color("2c1458"), 0.02, 2)
	s.paint(T.GLOW)
	s.patch(c, r, 0, 4, T.star(4, 0.25, 0.09), Color("ffe0ff"), Color("ff7ae0"), 0.05, 2)
	s.ball(Vector3(0, 1.24, 0.385), Vector3(0.055, 0.055, 0.03), Color("ffc8f4"), Color("ff5ac8"), 10, 6)
	s.paint(T.LIT)
	_cape(s)
	s.bone("chest")
	# Shoulders of gold and dark glass.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.52, 1.74, 0.0)
		s.bone("arm_" + tag, "chest", sh)
		var elbow := sh + Vector3(side * 0.2, -0.32, 0.02)
		var wrist := sh + Vector3(side * 0.26, -0.56, 0.2)
		s.limb([sh, elbow, wrist], [Vector2(0.17, 0.17), Vector2(0.15, 0.15), Vector2(0.12, 0.12)], [robe, robe, robe_low], 8, Vector3.BACK)
		s.tube([elbow.lerp(wrist, 0.05), elbow.lerp(wrist, 0.6), wrist + Vector3(side * 0.01, -0.03, 0.02)], [Vector2(0.17, 0.17), Vector2(0.18, 0.18), Vector2(0.23, 0.23)], [robe, robe.lerp(rose, 0.3), rose], 12, Vector3.RIGHT)
		s.gloss(0.5)
		s.ring(wrist + Vector3(side * 0.01, -0.03, 0.02), (wrist - elbow).normalized(), 0.225, 0.03, gold, gold_low, 14, 5)
		for k in 3:
			var q := sh + Vector3(side * (0.02 + 0.09 * float(k)), 0.13 - 0.1 * float(k), 0)
			s.ball(q, Vector3(0.27 - 0.02 * float(k), 0.15, 0.29 - 0.02 * float(k)), plate.lightened(0.16) if k != 1 else gold, plate_low if k != 1 else gold_low, 10, 5, Basis(Vector3.BACK, -side * (0.35 + 0.3 * float(k))))
		_crystal(s, sh + Vector3(side * 0.06, 0.2, -0.02), Vector3(side * 0.55, 1, -0.1), 0.5, 0.1, Color("f8a0f0"), Color("8a2fb0"))
		_crystal(s, sh + Vector3(side * 0.18, 0.14, 0.06), Vector3(side * 1.0, 0.75, 0.1), 0.34, 0.075, Color("f8a0f0"), Color("8a2fb0"))
		_crystal(s, sh + Vector3(side * 0.16, 0.15, -0.13), Vector3(side * 0.9, 0.8, -0.5), 0.32, 0.075, Color("f8a0f0"), Color("8a2fb0"))
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.1, 0.06), Vector3(0.125, 0.12, 0.14), pale, pale_low, 10, 6)
		s.ball(wrist + Vector3(-side * 0.09, -0.08, 0.13), Vector3(0.045, 0.05, 0.07), pale, pale_low, 7, 5)
		if side < 0.0:
			_sceptre(s, wrist + Vector3(-0.02, -0.11, 0.14), gold, gold_low)
		else:
			# A black hole, tame, above his palm.
			var hole := wrist + Vector3(0.1, 0.16, 0.36)
			s.paint(T.UNLIT)
			s.ball(hole, ONE * 0.15, Color("2a1450"), Color("0e0624"), 12, 7)
			s.bone("spin_hole", "hand_" + tag, hole)
			s.paint(T.GLOW)
			s.ring(hole, Vector3(0.25, 1, 0.2), 0.235, 0.028, Color("fff0b0"), Color("ff8a4a"), 20, 4)
			s.ring(hole, Vector3(0.25, 1, 0.2), 0.3, 0.014, Color("ff9ae8"), Color("c84af0"), 20, 3)
			s.paint(T.LIT)
	_emperor_head(s, pale, pale_low, gold, gold_low)
	# What is left of the worlds he broke.
	s.bone("spin_stones", "body", Vector3(0, 0.9, 0))
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.3
		var p := Vector3(cos(a) * 1.6, 0.4 + 0.12 * sin(float(i) * 2.1), sin(a) * 1.6)
		if i % 2 == 0:
			_stone(s, p, Vector3(0.14, 0.1, 0.12), Color("a49ed2"), Color("575094"), 80 + i, 8, 5)
			_crystal(s, p + Vector3(0, 0.04, 0), Vector3(0.2, 1, 0), 0.2, 0.05, Color("f8a0f0"), Color("8a2fb0"), 5)
		else:
			_crystal(s, p - Vector3(0, 0.16, 0), UP, 0.34, 0.08, Color("f8a0f0"), Color("8a2fb0"), 6, 0.55)


## The night itself, pinned at his shoulders: stars outside, a rose lining within.
func _cape(s: T) -> void:
	var first := s.verts.size()
	var at := func(u: float, v: float) -> Vector3:
		var a := u * lerpf(1.25, 1.5, v)
		var wide := lerpf(0.56, 1.2, pow(v, 0.8))
		var deep := lerpf(0.34, 0.86, pow(v, 0.85))
		var fold := 1.0 + 0.055 * v * sin(u * 16.0)
		var hem := -0.12 * v * v * absf(sin(u * 7.85)) if v > 0.5 else 0.0
		return Vector3(sin(a) * wide * fold, lerpf(1.84, 0.1, v) - hem + 0.08 * v * v * absf(u), -cos(a) * deep * fold + 0.03)
	var night := Color("3a2c94")
	var out := func(u: float, v: float) -> Color:
		if v > 0.93 or absf(u) > 0.95:
			return Color("e8ae3a")
		return Color("4a3ab0").lerp(Color("2c2070"), v).lerp(Color("7a4ae0"), 0.3 * (0.5 + 0.5 * sin(u * 16.0)))
	var inn := func(u: float, v: float) -> Color:
		if v > 0.93 or absf(u) > 0.95:
			return Color("e8ae3a")
		return Color("c83a9c").lerp(Color("6a1c7c"), v * 0.9).lerp(Color("f06ac0"), 0.25 * (0.5 + 0.5 * sin(u * 16.0)))
	s.bone("sway_cape", "chest", Vector3(0, 1.8, -0.3))
	s.bone("chest")
	first = s.verts.size()
	_cloth(s, at, 20, 8, out, inn, 1.0, 0.03)
	s.soften(first, "chest", "sway_cape", Vector3(0, 1.6, 0), Vector3(0, 0.6, 0))
	s.bone("sway_cape")
	s.paint(T.GLOW)
	for k: Array in [[-0.6, 0.45, 0.07], [-0.3, 0.3, 0.05], [-0.12, 0.58, 0.09], [0.22, 0.42, 0.06], [0.42, 0.66, 0.08], [0.62, 0.36, 0.05], [0.05, 0.78, 0.06], [-0.42, 0.76, 0.06], [0.74, 0.78, 0.05], [-0.78, 0.68, 0.05], [0.08, 0.22, 0.05]]:
		var p: Vector3 = at.call(k[0], k[1])
		_twinkle(s, p + Vector3(p.x, 0, p.z).normalized() * 0.03, Vector3(p.x, 0.2, p.z), k[2], Color("ffeeb8"))
	s.paint(T.LIT)
	# The high collar.
	s.bone("chest")
	var collar := func(u: float, v: float) -> Vector3:
		var a := u * 2.05
		var wide := lerpf(0.36, 0.62, v)
		return Vector3(sin(a) * wide, 1.76 + v * (0.52 - 0.3 * u * u), -cos(a) * lerpf(0.26, 0.42, v) - 0.02)
	var trim := func(u: float, v: float) -> Color:
		return Color("e8ae3a") if v > 0.86 or absf(u) > 0.94 else night.lightened(0.08)
	var lining := func(u: float, v: float) -> Color:
		return Color("e8ae3a") if v > 0.86 or absf(u) > 0.94 else Color("d8459f").lerp(Color("7c1e7c"), 1.0 - v)
	_cloth(s, collar, 12, 5, trim, lining, -1.0, 0.04)


func _sceptre(s: T, at: Vector3, gold: Color, gold_low: Color) -> void:
	var up := Vector3(-0.12, 0.62, 1).normalized()
	s.gloss(0.5)
	s.limb([at - up * 0.5, at + up * 0.2, at + up * 0.72], [Vector2(0.04, 0.04), Vector2(0.045, 0.045), Vector2(0.05, 0.05)], [Color("4a3aa4"), Color("4a3aa4"), gold], 6)
	s.ball(at - up * 0.54, ONE * 0.075, gold, gold_low, 10, 6)
	s.ring(at + up * 0.24, up, 0.06, 0.03, gold, gold_low, 12, 5)
	s.ring(at + up * 0.72, up, 0.075, 0.04, gold, gold_low, 14, 6)
	var x := up.cross(Vector3.RIGHT).normalized()
	for i in 4:
		var a := TAU * float(i) / 4.0
		var out := Vector3.RIGHT * cos(a) + x * sin(a)
		s.spike(at + up * 0.72 + out * 0.05, out * 0.9 + up * 0.7, up * 0.55 - out * 0.6, 0.42, 0.055, gold, Color("ffe49a"), 5, 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	_crystal(s, at + up * 0.78, up, 0.5, 0.13, Color("ffd8ff"), Color("f050d0"))
	s.paint(T.LIT)


func _emperor_head(s: T, pale: Color, pale_low: Color, gold: Color, gold_low: Color) -> void:
	s.bone("head", "chest", Vector3(0, 1.88, 0.02))
	var c := Vector3(0, 2.27, 0.08)
	var r := Vector3(0.52, 0.46, 0.45)
	# The eclipse behind him.
	s.paint(T.GLOW)
	s.ring(c + Vector3(0, 0.12, -0.46), Vector3(0, 0.08, 1), 0.74, 0.032, Color("fff0b0"), Color("ff9a4a"), 26, 4)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), sin(a), -0.08)
		s.spike(c + Vector3(0, 0.12, -0.46) + out * 0.75, out, Vector3.ZERO, 0.24 if i % 2 == 0 else 0.13, 0.04, Color("ffb04a"), Color("ff6ad0"), 2, 5)
	s.paint(T.LIT)
	s.ball(c, r, pale, pale_low, 20, 11)
	# Hair like the tail of a comet.
	var dark := Color("5a3ac0")
	var tip := Color("8ae8ff")
	s.ball(c + Vector3(0, 0.07, -0.07), Vector3(0.545, 0.455, 0.445), dark.lightened(0.1), dark, 15, 8)
	for k: Array in [[8, 30, -6], [-14, 24, 6], [32, 20, -10], [-36, 16, 10], [56, 2, -4], [-58, 0, 4]]:
		var lock := []
		var wide := []
		for i in 6:
			var h := float(i) / 5.0
			lock.append(T.on_ball(c, r * lerpf(1.03, 1.1, sin(PI * h)), float(k[0]) + float(k[2]) * h * h, lerpf(72.0, k[1], h))[0])
			wide.append(Vector2(0.105, 0.05) * (sin(PI * (0.3 + 0.7 * h)) + 0.02))
		s.tube(lock, wide, [dark, dark.lightened(0.08), dark.lerp(tip, 0.15), dark.lerp(tip, 0.3), dark.lerp(tip, 0.5), tip], 6, Vector3(sin(deg_to_rad(float(k[0]))), 0.4, cos(deg_to_rad(float(k[0])))))
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.42, 0.08, 0.1), Vector3(side * 0.25, -1, 0.15), Vector3(-side * 0.25, 0, 0.1), 0.62, Vector2(0.1, 0.08), dark, tip, Vector3.BACK, 6, 7)
	s.bone("sway_hair", "head", c + Vector3(0, 0.1, -0.36))
	for i in 7:
		var u := float(i) / 6.0 * 2.0 - 1.0
		s.tuft(c + Vector3(u * 0.36, 0.1 - 0.1 * absf(u), -0.32 + 0.12 * absf(u)), Vector3(u * 0.5, -0.75, -0.75), Vector3(u * 0.2, -0.25, 0.1), 0.85 - 0.12 * absf(u), Vector2(0.14, 0.1), dark, tip, Vector3.BACK, 5, 6)
	s.bone("head")
	s.eyes("head", c, r, 25, -8, 0.15, Color("8a1c5c"), Color("ffc24a"), "angry", pale_low.darkened(0.12))
	s.line_on(c, r, 0, -34, T.arc(0.24, -0.09), 0.016, Color("4a1c5c"))
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 5.5, -34, PackedVector2Array([Vector2(-0.03, 0.02), Vector2(0.03, 0.02), Vector2(0, -0.09)]), Color.WHITE, Color.WHITE, 0.012, 1)
		# Marks of power under the eyes, long ears, great horns.
		s.patch(c, r, side * 40, -30, PackedVector2Array([Vector2(-0.1, 0.06), Vector2(0.12, 0.12), Vector2(0.0, -0.12)]), Color("b04ae0"), Color("7a2ac0"), 0.008, 1)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.44, -0.06, 0))
		s.spike(c + Vector3(side * 0.42, -0.06, 0.02), Vector3(side, 0.18, -0.25), Vector3(0, 0.2, 0), 0.34, 0.09, pale, pale_low, 4, 8)
		s.bone("head")
		s.gloss(0.35)
		s.spike(c + Vector3(side * 0.34, 0.26, -0.02), Vector3(side * 1.2, 0.35, -0.1), Vector3(-side * 0.55, 0.85, 0.12), 0.66, 0.14, Color("3a2c80"), Color("ffd070"), 7, 7)
		s.gloss(0.0)
	s.crown(c + Vector3(0, 0.36, 0.0), 0.3, 0.42, gold, gold_low, Color("e040c0"), 5)
	s.gloss(0.5)
	_crystal(s, c + Vector3(0, 0.42, -0.02), UP, 0.56, 0.12, Color("ffc0f8"), Color("9a34c8"))
	s.gloss(0.0)


const JEWELS := ["f2486a", "ff9a3c", "ffd84a", "5ce08a", "48dcf0", "5a8cff", "b06af4"]


## The rainbow's jewel at `t` 0..1.
static func _hue(t: float) -> Color:
	var f := clampf(t, 0.0, 1.0) * 6.0
	var i := mini(int(f), 5)
	return Color(JEWELS[i]).lerp(Color(JEWELS[i + 1]), f - float(i))


## A dragon of living glass: a pearl body, and the whole rainbow in its wings.
func prism_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("ffffff")
	s.rim_amount = 0.7
	var pearl := Color("a4b0ee")
	var lilac := Color("6a5ecc")
	var ice := Color("8fe4f0")
	var ice_low := Color("4a9ed4")
	var c := Vector3(0, 1.08, -0.04)
	var r := Vector3(0.44, 0.52, 0.44)
	s.gloss(0.7)
	s.ball(c, r, pearl, lilac, 24, 14)
	s.gloss(0.4)
	# A breastplate of overlapping scales, cool to warm.
	for i in 5:
		var y := 1.4 - 0.17 * float(i)
		var w := [0.2, 0.27, 0.3, 0.28, 0.21][i] as float
		var z := [0.3, 0.37, 0.38, 0.33, 0.24][i] as float
		s.ball(Vector3(0, y, z - 0.03), Vector3(w, 0.115, 0.1), ice.lerp(Color("f4b8f0"), float(i) / 4.0), ice_low.lerp(Color("a86ad8"), float(i) / 4.0), 14, 7)
	s.paint(T.GLOW)
	_crystal(s, Vector3(0, 1.2, 0.43), Vector3(0, 1, 0.1), 0.24, 0.085, Color("ffffff"), Color("ffc8f4"), 4, 0.5)
	s.paint(T.LIT)
	# Tail, a spine of the seven colours, a fan at the end.
	var path := [Vector3(0, 0.78, -0.3), Vector3(0, 0.6, -0.56), Vector3(0.05, 0.46, -0.84), Vector3(0.14, 0.42, -1.12), Vector3(0.28, 0.52, -1.36), Vector3(0.4, 0.72, -1.5), Vector3(0.44, 0.94, -1.52)]
	s.gloss(0.7)
	s.flex(["tail", "tail2", "tail3", "tail4"], "body", path, [Vector2(0.27, 0.27), Vector2(0.21, 0.21), Vector2(0.165, 0.165), Vector2(0.13, 0.13), Vector2(0.1, 0.1), Vector2(0.075, 0.075), Vector2(0.05, 0.05)], [lilac.lerp(pearl, 0.5), lilac.lerp(pearl, 0.6), pearl, pearl, pearl, ice, ice], 14)
	for i in 6:
		var p: Vector3 = path[i]
		s.bone(["tail", "tail", "tail2", "tail3", "tail3", "tail4"][i])
		_crystal(s, p + Vector3(0, [0.22, 0.16, 0.12, 0.09, 0.06, 0.03][i], 0), Vector3(0, 1, -0.6 + 0.12 * i), 0.3 - 0.025 * i, 0.075 - 0.006 * i, _hue(float(i) / 5.0).lightened(0.18), _hue(float(i) / 5.0).darkened(0.1))
	s.bone("tail4")
	for i in 7:
		var a := (float(i) - 3.0) * 0.42
		_crystal(s, Vector3(0.44, 0.92, -1.52), Vector3(sin(a), cos(a), -0.1), 0.54 - 0.05 * absf(float(i) - 3.0), 0.085, _hue(float(i) / 6.0).lightened(0.18), _hue(float(i) / 6.0).darkened(0.1))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.3, 0.76, 0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.05, -0.05, 0.04), Vector3(0.18, 0.25, 0.22), pearl, lilac, 14, 9)
		s.ball(hip + Vector3(side * 0.08, -0.3, 0.16), Vector3(0.12, 0.09, 0.2), pearl, lilac, 12, 7)
		for k in 3:
			_crystal(s, hip + Vector3(side * 0.08 + (float(k) - 1.0) * 0.075, -0.31, 0.29), Vector3((float(k) - 1.0) * 0.25, -0.35, 1), 0.17, 0.04, Color("e8fcff"), ice_low, 5)
		var sh := Vector3(side * 0.37, 1.28, 0.14)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.15, -0.16, 0.08), sh + Vector3(side * 0.12, -0.2, 0.3)], [Vector2(0.115, 0.115), Vector2(0.095, 0.095), Vector2(0.085, 0.085)], [pearl, pearl, lilac], 10, Vector3.BACK)
		for k in 3:
			_crystal(s, sh + Vector3(side * 0.12 + (float(k) - 1.0) * 0.06, -0.21, 0.34), Vector3((float(k) - 1.0) * 0.35, -0.3, 1), 0.16, 0.036, Color("e8fcff"), ice_low, 5)
		_crystal(s, sh + Vector3(side * 0.08, 0.06, -0.02), Vector3(side, 0.7, -0.3), 0.24, 0.07, Color("ffe0fa"), Color("c86ae0"))
		_prism_wing(s, side, pearl, lilac)
	# A swan's neck, a fine head, and a mane of splinters.
	s.bone("neck", "body", Vector3(0, 1.44, 0.04))
	s.gloss(0.7)
	s.tube([Vector3(0, 1.34, 0.0), Vector3(0, 1.58, 0.08), Vector3(0, 1.8, 0.13), Vector3(0, 1.98, 0.2)], [Vector2(0.32, 0.32), Vector2(0.24, 0.24), Vector2(0.21, 0.21), Vector2(0.24, 0.24)], [pearl], 16)
	for i in 3:
		_crystal(s, Vector3(0, 1.5 + 0.17 * i, -0.16 + 0.05 * i), Vector3(0, 0.65, -1), 0.32, 0.08, _hue(0.9 - 0.2 * i).lightened(0.18), _hue(0.9 - 0.2 * i).darkened(0.1))
	s.bone("head", "neck", Vector3(0, 1.92, 0.16))
	var hc := Vector3(0, 2.18, 0.24)
	var hr := Vector3(0.44, 0.38, 0.41)
	s.ball(hc, hr, pearl.lightened(0.12), lilac.lightened(0.12), 26, 15)
	var sc := hc + Vector3(0, -0.13, 0.33)
	var sr := Vector3(0.23, 0.15, 0.27)
	s.ball(sc, sr, pearl.lightened(0.16), pearl, 18, 9)
	s.bone("jaw", "head", hc + Vector3(0, -0.18, 0.12))
	s.gloss(0.2)
	s.ball(hc + Vector3(0, -0.235, 0.29), Vector3(0.2, 0.085, 0.24), ice, ice_low, 16, 7)
	s.paint(T.UNLIT)
	s.ball(hc + Vector3(0, -0.195, 0.31), Vector3(0.18, 0.05, 0.21), Color("c05a9a"), Color("6a2c70"), 14, 5)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.075, 0.07, 0.225), Vector3(0.022, 0.017, 0.018), Color("5a4a9a"), Color("5a4a9a"), 7, 5)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.13, -0.08, 0.17), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.09, 0.028, Color("eef6ff"), Color.WHITE, 3, 6)
		s.gloss(0.5)
		# Horns, then splinters fanning round the cheeks through all the colours.
		_crystal(s, hc + Vector3(side * 0.2, 0.28, -0.08), Vector3(side * 0.42, 1, -0.45), 0.66, 0.095, Color("fff6c8"), Color("f0a03c"))
		for i in 4:
			var t := float(i) / 3.0
			var a := lerpf(0.75, -0.55, t)
			_crystal(s, hc + Vector3(side * 0.34, 0.2 * sin(a), -0.12), Vector3(side * cos(a), sin(a), -0.75), 0.46 - 0.05 * i, 0.08, _hue(0.35 + 0.62 * t).lightened(0.18), _hue(0.35 + 0.62 * t).darkened(0.1))
	_crystal(s, hc + Vector3(0, 0.34, 0.06), Vector3(0, 1, -0.35), 0.42, 0.09, Color("ffc0d0"), Color("e83a6a"))
	_crystal(s, hc + Vector3(0, 0.3, -0.16), Vector3(0, 0.9, -0.8), 0.46, 0.09, Color("f0c0ff"), Color("a04ae0"))
	s.gloss(0.0)
	s.eyes("head", hc, hr, 29, 4, 0.14, Color("4a2ca8"), Color("7af0ff"), "angry", lilac.lightened(0.05))
	s.paint(T.GLOW)
	s.patch(hc, hr, 0, 30, PackedVector2Array([Vector2(0, 0.24), Vector2(0.1, 0.05), Vector2(0, -0.14), Vector2(-0.1, 0.05)]), Color("ffffff"), Color("a8f4ff"), 0.03, 2)
	s.paint(T.LIT)
	# Splinters adrift around it.
	s.bone("spin_shards", "body", Vector3(0, 1.0, 0))
	s.gloss(0.5)
	for i in 7:
		var a := TAU * float(i) / 7.0
		_crystal(s, Vector3(cos(a) * 1.0, 0.62 + 0.14 * sin(float(i) * 2.2), sin(a) * 1.0), UP, 0.26, 0.06, _hue(float(i) / 6.0).lightened(0.2), _hue(float(i) / 6.0), 4, 0.5)
	s.gloss(0.0)


## A wing of long crystals, ruby at the leading edge to amethyst by the body.
func _prism_wing(s: T, side: float, pearl: Color, lilac: Color) -> void:
	var tag := "l" if side > 0.0 else "r"
	var root := Vector3(side * 0.22, 1.42, -0.3)
	var wrist := root + Vector3(side * 0.56, 0.5, -0.12)
	s.bone("wing_" + tag, "body", root)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	s.bone("wing_" + tag)
	s.gloss(0.7)
	s.limb([root, root.lerp(wrist, 0.5) + Vector3(0, 0.07, 0), wrist], [Vector2(0.1, 0.1), Vector2(0.08, 0.08), Vector2(0.085, 0.085)], [lilac, pearl, pearl], 9, Vector3.BACK)
	s.gloss(0.5)
	for i in 8:
		var t := float(i) / 7.0
		s.bone(("wing2_" if t < 0.6 else "wing_") + tag)
		var a := lerpf(1.02, -1.5, t)
		var from := wrist.lerp(root, clampf((t - 0.5) * 1.7, 0.0, 0.9)) + Vector3(0, 0, -0.012 * i)
		var tone := _hue(t)
		var length := lerpf(1.18, 0.66, pow(t, 1.2)) * (1.0 - 0.1 * float(i % 2))
		_crystal(s, from, Vector3(side * cos(a), sin(a), -0.16), length, 0.135, tone.lightened(0.2), tone.darkened(0.12), 4, 0.6)
	s.bone("wing2_" + tag)
	_crystal(s, wrist, Vector3(side * 0.1, 1, 0.1), 0.26, 0.07, Color("ffffff"), Color("a8c8f8"))
	s.gloss(0.0)


# --- ป่าแสงอรุณ ----------------------------------------------------------------------------

## A crab that carries a whole blossom, with buds for claws.
func dawn_fox(s: T) -> void:
	s.rig = "quad"
	s.strike = "smash"
	s.rim = Color("ffe0c8")
	s.rim_amount = 0.45
	var coral := Color("f0705c")
	var red := Color("b83450")
	var pink := Color("f79ab8")
	var rose := Color("dc4c84")
	var cream := Color("f0c49a")
	var c := Vector3(0, 0.46, 0.02)
	var r := Vector3(0.6, 0.34, 0.48)
	s.gloss(0.25)
	s.ball(c, r, coral, red, 24, 12)
	s.gloss(0.0)
	s.ball(c + Vector3(0, -0.12, 0.04), Vector3(0.52, 0.22, 0.42), cream, Color("c88a6a"), 18, 7)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for k in 3:
			var z := 0.24 - 0.24 * float(k)
			s.bone("leg_" + ("b" if k == 1 else "f") + tag, "body", Vector3(side * 0.42, 0.36, 0))
			var knee := Vector3(side * (0.74 + 0.05 * float(k % 2)), 0.36, z * 1.5)
			s.limb([Vector3(side * 0.42, 0.34, z), knee], [Vector2(0.085, 0.085), Vector2(0.08, 0.08)], [red, coral], 8, UP)
			s.spike(knee + Vector3(0, 0.03, 0), Vector3(side * 0.35, -1, z * 0.3), Vector3(-side * 0.06, 0, 0), 0.39, 0.088, coral, Color("8c2440"), 4, 8)
		# Claws: tulips that pinch.
		var sh := Vector3(side * 0.5, 0.5, 0.24)
		s.bone("arm_" + tag, "body", sh)
		var wrist := Vector3(side * 0.82, 0.62, 0.42)
		s.limb([sh, Vector3(side * 0.72, 0.46, 0.38), wrist], [Vector2(0.09, 0.09), Vector2(0.09, 0.09), Vector2(0.1, 0.1)], [red, coral, coral], 9, UP)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var claw := wrist + Vector3(side * 0.04, 0.2, 0.05)
		for k in 3:
			var a := TAU * float(k) / 3.0 + 0.4
			_leaf(s, wrist + Vector3(0, 0.05, 0), Vector3(cos(a) * 0.9, 0.35, sin(a) * 0.9), UP, 0.24, 0.07, Color("4f8a3c"), Color("9ccc5a"), Vector3(0, -0.5, 0), 4, 6)
		s.gloss(0.25)
		s.ball(claw, Vector3(0.2, 0.2, 0.17), pink, rose, 14, 9)
		s.tuft(claw + Vector3(side * 0.05, 0.04, 0), Vector3(side * 0.42, 1, 0.05), Vector3(-side * 0.42, 0, 0), 0.38, Vector2(0.15, 0.13), rose, Color("ffd0dc"), Vector3.BACK, 5, 7)
		s.tuft(claw + Vector3(-side * 0.08, 0.02, 0), Vector3(-side * 0.42, 1, 0.05), Vector3(side * 0.42, 0, 0), 0.31, Vector2(0.11, 0.12), rose, Color("ffd0dc"), Vector3.BACK, 5, 7)
		s.gloss(0.0)
	# The blossom on its back: three rows of petals and a golden heart.
	s.bone("sway_bloom", "body", Vector3(0, 0.72, -0.1))
	var hub := Vector3(0, 0.78, -0.2)
	for row in 3:
		var count: int = [9, 7, 5][row]
		for i in count:
			var a := TAU * (float(i) + 0.5 * float(row)) / float(count)
			var out := Vector3(cos(a), 0, sin(a))
			var rise: float = [0.5, 1.15, 2.2][row]
			var size: float = [0.52, 0.5, 0.42][row] * (1.0 - 0.42 * maxf(out.z, 0.0))
			_leaf(s, hub + out * [0.2, 0.14, 0.08][row] + Vector3(0, 0.02 * row - 0.04, 0), out + Vector3(0, rise, 0), Vector3(0, 1, 0) - out * rise, size, 0.18 - 0.02 * row, [rose, Color("ee6e9c"), pink][row], [pink, Color("ffb8cc"), Color("ffdce0")][row], Vector3(0, -0.12, 0) + out * 0.12, 5, 5)
	s.ball(hub + Vector3(0, 0.2, 0), Vector3(0.12, 0.12, 0.12), Color("ffd860"), Color("e8962c"), 10, 7)
	s.bone("body")
	for side: float in [-1.0, 1.0]:
		s.limb([Vector3(side * 0.2, 0.66, 0.32), Vector3(side * 0.215, 0.82, 0.37)], [Vector2(0.075, 0.075), Vector2(0.075, 0.075)], [red, coral], 9)
		var ec := Vector3(side * 0.225, 0.9, 0.38)
		var er := Vector3(0.175, 0.17, 0.155)
		s.ball(ec, er, coral.lightened(0.06), red.lightened(0.05), 16, 10)
		s.eyes("body", ec, er, 0, 2, 0.143, Color("8a2c14"), Color("ffb040"), "cute", red, 0.86)
	s.mouth(c, r, 0, 12, 0.17, 0.27)
	s.cheeks(c, r, 33, 8, 0.12, Color("ff9a9a"))
	s.paint(T.UNLIT)
	for k: Array in [[62, 28, 0.045], [74, 14, 0.035], [-62, 28, 0.045], [-74, 14, 0.035]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], -1.0, 10), Color("ffb89a"), Color("ffb89a"), 0.008, 1)
	s.paint(T.LIT)


## A leafy sprite with horns that never stopped being branches.
func dawn_deer(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("f4ffb0")
	s.rim_amount = 0.45
	var skin := Color("e0b080")
	var skin_low := Color("b87c56")
	var lime := Color("b4d24a")
	var green := Color("5c9438")
	var deep := Color("38702f")
	var bark := Color("7c4e34")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.16, 0.3, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.05, 0), hip + Vector3(side * 0.02, -0.17, 0.01)], [Vector2(0.12, 0.12), Vector2(0.115, 0.115)], [skin, skin_low], 10)
		s.ball(hip + Vector3(side * 0.02, -0.21, 0.06), Vector3(0.135, 0.09, 0.18), bark.lightened(0.1), bark.darkened(0.15), 12, 7)
		_leaf(s, hip + Vector3(side * 0.02, -0.16, 0.18), Vector3(side * 0.2, 0.4, 1), Vector3(0, 1, -0.4), 0.17, 0.06, green, lime, Vector3(0, 0.2, 0), 4)
	s.bone("chest", "body", Vector3(0, 0.36, 0))
	s.ball(Vector3(0, 0.54, 0), Vector3(0.31, 0.3, 0.27), skin, skin_low, 18, 11)
	# A skirt and a collar of leaves.
	for row in 2:
		for i in 9:
			var a := TAU * (float(i) + 0.5 * float(row)) / 9.0
			var out := Vector3(sin(a), 0, cos(a) * 0.9)
			_leaf(s, Vector3(out.x * 0.27, 0.56 - 0.1 * float(row), out.z * 0.25), out * 0.6 + Vector3(0, -1, 0), out + Vector3(0, 0.5, 0), 0.32, 0.115, green if row == 0 else deep, Color("d8d44e") if row == 0 else green, out * 0.25, 4)
	for i in 9:
		var a := TAU * float(i) / 9.0
		var out := Vector3(sin(a), 0, cos(a) * 0.9)
		_leaf(s, Vector3(out.x * 0.16, 0.82, out.z * 0.15), out + Vector3(0, -0.5, 0), UP + out * 0.4, 0.3, 0.1, deep, lime.lerp(green, 0.35), Vector3(0, -0.3, 0), 4)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.28, 0.7, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.13, -0.13, 0.04), sh + Vector3(side * 0.16, -0.25, 0.12)], [Vector2(0.085, 0.085), Vector2(0.08, 0.08), Vector2(0.095, 0.095)], [skin, skin, skin_low], 9, Vector3.BACK)
		_leaf(s, sh + Vector3(-side * 0.02, 0.07, 0), Vector3(side, -0.35, 0.1), Vector3(side * 0.5, 1, 0), 0.26, 0.11, green, lime, Vector3(0, -0.2, 0), 4)
	# A great round head under a cap of leaves.
	s.bone("head", "chest", Vector3(0, 0.82, 0.02))
	var c := Vector3(0, 1.22, 0.06)
	var r := Vector3(0.52, 0.45, 0.45)
	s.ball(c, r, skin.lightened(0.08), skin_low.lightened(0.08), 24, 13)
	s.ball(c + Vector3(0, 0.1, -0.09), Vector3(0.53, 0.43, 0.43), green, deep, 16, 9)
	for row in 4:
		var count: int = [11, 10, 8, 5][row]
		var pitch: float = [4.0, 26.0, 48.0, 70.0][row]
		for i in count:
			var yaw := 360.0 * (float(i) + 0.5 * float(row % 2)) / float(count)
			var y := wrapf(yaw, -180.0, 180.0)
			if row == 0 and absf(y) < 68.0:
				continue
			if row == 1 and absf(y) < 32.0:
				continue
			var at := T.on_ball(c + Vector3(0, 0.07, -0.06), Vector3(0.52, 0.42, 0.44), y, pitch)
			var n: Vector3 = at[1]
			var down := (Vector3(0, -1, 0) - n * -n.y).normalized()
			if row == 3:
				down = Vector3(n.x, 0, n.z).normalized()
			var short := 0.8 if absf(y) < 60.0 else 1.0
			_leaf(s, (at[0] as Vector3) - n * 0.01, down + n * 0.35, n, 0.36 * short, 0.14, [deep, green, green.lerp(lime, 0.3), green.lerp(lime, 0.5)][row], [lime.lerp(green, 0.6), lime, Color("dcd850"), Color("f4c84e")][row], n * 0.12 - down * 0.02, 4)
	# The sprout on top.
	s.bone("sway_sprout", "head", c + Vector3(0, 0.46, -0.02))
	s.limb([c + Vector3(0, 0.44, -0.02), c + Vector3(0.02, 0.56, 0.0)], [Vector2(0.026, 0.026), Vector2(0.022, 0.022)], [green], 6)
	for side: float in [-1.0, 1.0]:
		_leaf(s, c + Vector3(0.02, 0.57, 0), Vector3(side, 0.55, 0.15), Vector3(-side * 0.5, 1, 0.3), 0.26, 0.09, green.lightened(0.1), lime.lightened(0.2), Vector3(0, -0.25, 0), 5)
	# Branch horns, leafing.
	for side: float in [-1.0, 1.0]:
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.4, 0.2, -0.04))
		var h := [c + Vector3(side * 0.36, 0.18, -0.04), c + Vector3(side * 0.58, 0.26, -0.04), c + Vector3(side * 0.74, 0.44, -0.02), c + Vector3(side * 0.74, 0.68, 0.02)]
		s.limb(h, [Vector2(0.1, 0.1), Vector2(0.085, 0.085), Vector2(0.065, 0.065), Vector2(0.04, 0.04)], [bark, bark.lightened(0.08), bark.lightened(0.14), bark.lightened(0.2)], 9, Vector3.BACK)
		s.limb([c + Vector3(side * 0.62, 0.3, -0.04), c + Vector3(side * 0.84, 0.3, 0.02)], [Vector2(0.05, 0.05), Vector2(0.028, 0.028)], [bark, bark.lightened(0.15)], 7, UP)
		_leaf(s, c + Vector3(side * 0.74, 0.68, 0.02), Vector3(side * 0.35, 1, 0), Vector3(0, 0.15, 1), 0.34, 0.13, green, lime.lightened(0.1), Vector3(-side * 0.3, 0, 0), 5)
		_leaf(s, c + Vector3(side * 0.73, 0.6, 0.02), Vector3(-side * 0.8, 0.7, 0), Vector3(0, 0.15, 1), 0.24, 0.09, green, lime, Vector3(0, -0.2, 0), 4)
		_leaf(s, c + Vector3(side * 0.85, 0.3, 0.02), Vector3(side, 0.3, 0), Vector3(0, 0.4, 1), 0.26, 0.1, green, lime, Vector3(0, -0.25, 0), 4)
	s.bone("head")
	_blossom(s, c + Vector3(0.34, 0.33, 0.27), Vector3(0.5, 0.55, 0.65), 0.17, Color("e8508c"), Color("ffb4cc"), Color("ffc83c"), 5, 0.25, 4, 6)
	s.eyes("head", c, r, 26, -6, 0.145, Color("2c5a1c"), Color("b8e84a"), "cute")
	s.mouth(c, r, 0, -23, 0.12, 0.13)
	s.cheeks(c, r, 48, -22, 0.12, Color("f08a6a"))
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 46, -14, T.leaf(0.09, 0.03, 4), Color("5c9438"), Color("5c9438"), 0.01, 1)
	s.paint(T.LIT)


## A round little bat whose wings hold the whole sunrise.
func dawn_stag(s: T) -> void:
	s.rig = "fly"
	s.strike = "bite"
	s.rim = Color("ffd8a0")
	s.rim_amount = 0.5
	var fur := Color("b85a86")
	var fur_low := Color("7a3268")
	var peach := Color("f4bc90")
	var peach_low := Color("dc8c74")
	var gold := Color("ffc23e")
	s.bone("head", "body", Vector3(0, 0.78, 0))
	var c := Vector3(0, 1.0, 0)
	var r := Vector3(0.55, 0.5, 0.48)
	s.ball(c, r, fur, fur_low, 28, 16)
	# A heart of a face.
	var heart := PackedVector2Array()
	for i in 26:
		var a := TAU * float(i) / 26.0
		heart.append(Vector2(1.02 * pow(sin(a), 3.0), (13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a)) / 17.0 * 0.86 - 0.02))
	s.patch(c, r, 0, -3, heart, peach, peach_low, 0.004, 5)
	s.eyes("head", c, r, 26, 1, 0.155, Color("7a2410"), Color("ffb42e"), "cute")
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -12, PackedVector2Array([Vector2(-0.07, 0.04), Vector2(0.07, 0.04), Vector2(0, -0.05)]), Color("8a2c4c"), Color("8a2c4c"), 0.03, 2)
	s.paint(T.LIT)
	s.mouth(c, r, 0, -18, 0.19, 0.2, 2)
	s.cheeks(c, r, 47, -16, 0.11, Color("ff8a7a"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := c + Vector3(side * 0.3, 0.32, -0.03)
		s.bone("ear_" + tag, "head", root)
		var x := Vector3(1, -side * 0.4, 0).normalized()
		var y := Vector3(side * 0.4, 1, -0.12).normalized()
		var at := Transform3D(Basis(x, y, x.cross(y).normalized()), root + Vector3(0, -0.04, 0))
		s.plate(T.leaf(0.62, 0.2, 7), at, 0.1, fur.lightened(0.06), fur_low, fur_low, 0.03)
		s.plate(T.leaf(0.48, 0.125, 7), at.translated_local(Vector3(0, 0.05, 0.075)), 0.03, gold, Color("f0707a"), Color("f0707a"), 0.01)
		s.bone("head")
		for k in 2:
			s.tuft(c + Vector3(side * 0.48, -0.06 - 0.12 * k, 0.12), Vector3(side, -0.25 - 0.3 * k, 0.1), Vector3(0, 0.2, 0), 0.22, Vector2(0.07, 0.05), fur, fur.lightened(0.2), Vector3.BACK, 4, 6)
	# The sun coming up over its brow.
	s.paint(T.GLOW)
	var sun := T.on_ball(c, r, 0, 47)
	s.dome((sun[0] as Vector3) - (sun[1] as Vector3) * 0.02, sun[1], UP, 0.13, 0.13, 0.06, Color("fff0a8"), gold, 14, 3)
	for i in 7:
		var a := PI * float(i) / 6.0
		var up: Vector3 = (UP - (sun[1] as Vector3) * (sun[1] as Vector3).y).normalized()
		var out := Vector3(cos(a), 0, 0) + up * sin(a)
		s.spike((sun[0] as Vector3) + out * 0.13, out + (sun[1] as Vector3) * 0.25, Vector3.ZERO, 0.17 if i % 2 == 1 else 0.12, 0.036, Color("ffb02e"), Color("ff7a4a"), 2, 5)
	s.paint(T.LIT)
	# A ruff like morning cloud, small feet, wings.
	s.bone("body")
	s.ball(Vector3(0, 0.62, -0.01), Vector3(0.3, 0.24, 0.27), peach, peach_low, 16, 9)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(sin(a), 0, cos(a) * 0.9)
		s.ball(Vector3(out.x * 0.33, 0.6 + 0.025 * float(i % 2), out.z * 0.32), ONE * (0.105 + 0.02 * float(i % 2)), Color("ecd2bc"), Color("e09a8c"), 9, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.13, 0.46, 0.03))
		s.ball(Vector3(side * 0.14, 0.4, 0.08), Vector3(0.09, 0.085, 0.12), fur, fur_low, 10, 7)
		for k in 3:
			s.spike(Vector3(side * 0.14 + (float(k) - 1.0) * 0.05, 0.37, 0.17), Vector3((float(k) - 1.0) * 0.25, -0.5, 1), Vector3(0, -0.2, 0), 0.08, 0.026, Color("ffe8c0"), Color.WHITE, 2, 5)
		s.wing_skin(side, Vector3(side * 0.36, 0.88, -0.12), 1.25, 0.95, Color("ffc04a"), Color("d8486e"), Color("6a3a9c"))


## A bee grown so fond of flowers that it wears one.
func dawn_alpaca(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("fff0b0")
	s.rim_amount = 0.45
	var honey := Color("f2b438")
	var amber := Color("d07c24")
	var cocoa := Color("6a3a34")
	var pink := Color("f488ae")
	var rose := Color("d43e7e")
	# The tail end, banded, tipping down behind.
	var rings := []
	var axis := Vector3(0, -0.42, -1).normalized()
	var across := Vector3(0, 1, -0.42).normalized()
	for k: Array in [[-0.1, 0.24, 0], [0.04, 0.32, 0], [0.16, 0.365, 0], [0.17, 0.375, 1], [0.32, 0.385, 1], [0.33, 0.385, 0], [0.48, 0.355, 0], [0.49, 0.355, 1], [0.62, 0.29, 1], [0.63, 0.285, 0], [0.74, 0.2, 0], [0.82, 0.1, 0], [0.85, 0.01, 0]]:
		rings.append({"c": Vector3(0, 0.84, 0.0) + axis * float(k[0]), "u": Vector3(k[1], 0, 0), "w": across * float(k[1]), "top": honey if k[2] == 0 else cocoa.lightened(0.1), "mid": honey.lerp(amber, 0.3) if k[2] == 0 else cocoa, "low": amber if k[2] == 0 else cocoa.darkened(0.15)})
	s.loft(rings, 22)
	s.spike(Vector3(0, 0.84, 0) + axis * 0.8, axis, Vector3(0, -0.2, 0), 0.2, 0.055, cocoa, Color("fff0d0"), 4, 7)
	# Fluff between body and flower.
	for i in 14:
		var a := TAU * float(i) / 14.0
		var out := Vector3(cos(a), sin(a), 0)
		s.tuft(Vector3(0, 0.88, 0.08) + out * 0.24, out + Vector3(0, 0, -0.75), out * 0.1, 0.25, Vector2(0.09, 0.07), Color("f0d8a8"), Color("d8b488"), Vector3.BACK, 4, 6)
	s.bone("head", "body", Vector3(0, 0.9, 0.1))
	var c := Vector3(0, 0.98, 0.3)
	var r := Vector3(0.43, 0.4, 0.36)
	# Petals about the face, two rows, the front row small.
	for row in 2:
		var count := 11
		for i in count:
			var a := TAU * (float(i) + 0.5 * float(row)) / float(count) + PI * 0.5
			var out := Vector3(cos(a), sin(a) * 0.96, 0)
			_leaf(s, c + out * 0.3 + Vector3(0, 0, -0.1 + 0.06 * row), out + Vector3(0, 0, 0.05 - 0.12 * (1 - row)), Vector3(0, 0, 1) - out * 0.1, 0.4 - 0.07 * row, 0.135, rose if row == 0 else rose.lerp(pink, 0.4), pink.darkened(0.06) if row == 0 else Color("fcb4c6"), Vector3(0, 0, 0.1), 5, 5)
	s.ball(c, r, honey.lightened(0.12), honey.lerp(amber, 0.6), 26, 15)
	s.eyes("head", c, r, 28, 0, 0.145, Color("5a2414"), Color("f09034"), "cute")
	s.mouth(c, r, 0, -15, 0.15, 0.17)
	s.cheeks(c, r, 49, -19, 0.13, Color("ff8a70"))
	s.paint(T.UNLIT)
	for k: Array in [[-10, 38, 0.04], [6, 44, 0.05], [18, 34, 0.035]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], -1.0, 8), Color("fff0b4"), Color("fff0b4"), 0.01, 1)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("sway_feeler_" + tag, "head", c + Vector3(side * 0.14, 0.34, 0.06))
		s.limb([c + Vector3(side * 0.14, 0.32, 0.08), c + Vector3(side * 0.2, 0.54, 0.16), c + Vector3(side * 0.32, 0.66, 0.26)], [Vector2(0.026, 0.026), Vector2(0.024, 0.024), Vector2(0.022, 0.022)], [cocoa], 6)
		s.paint(T.GLOW)
		s.ball(c + Vector3(side * 0.34, 0.68, 0.28), ONE * 0.07, Color("fff0a0"), Color("ffc040"), 10, 7)
		s.paint(T.LIT)
		# Wings, two a side, like cut petals of sky.
		s.bone("buzz_" + tag, "body", Vector3(side * 0.12, 1.12, -0.12))
		for k in 2:
			var dir := Vector3(side, 0.75 - 0.62 * float(k), -0.55 - 0.15 * float(k)).normalized()
			var x := dir.cross(Vector3(0, 0.25, 1)).normalized()
			s.plate(T.leaf(0.82 - 0.24 * float(k), 0.2 - 0.03 * float(k), 7), Transform3D(Basis(x, dir, x.cross(dir)), Vector3(side * 0.12, 1.1 - 0.05 * float(k), -0.14)), 0.018, Color("c8e4f0"), Color("e8b8d8"), Color("a8a0d0"), 0.012)
		# Little arms round a ball of pollen, and pollen boots.
		s.bone("arm_" + tag, "body", Vector3(side * 0.24, 0.7, 0.16))
		s.limb([Vector3(side * 0.24, 0.7, 0.14), Vector3(side * 0.28, 0.54, 0.28), Vector3(side * 0.2, 0.46, 0.42)], [Vector2(0.06, 0.06), Vector2(0.055, 0.055), Vector2(0.06, 0.06)], [cocoa.lightened(0.08), cocoa, cocoa], 8, Vector3.RIGHT)
		s.bone("leg_" + tag, "body", Vector3(side * 0.18, 0.58, -0.1))
		s.limb([Vector3(side * 0.18, 0.6, -0.1), Vector3(side * 0.24, 0.42, -0.08)], [Vector2(0.06, 0.06), Vector2(0.055, 0.055)], [cocoa], 8)
		s.ball(Vector3(side * 0.25, 0.34, -0.06), Vector3(0.1, 0.11, 0.11), Color("ffd45c"), Color("e89a34"), 10, 7)
	s.bone("body")
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.48, 0.46), ONE * 0.145, Color("fff0a0"), Color("ffb83c"), 14, 9)
	s.paint(T.LIT)


## The boxing champion of the morning woods.
func dawn_bunny(s: T) -> void:
	s.rig = "biped"
	s.strike = "punch"
	s.rim = Color("ffe8d0")
	var fur := Color("d98a58")
	var fur_low := Color("a85640")
	var cream := Color("f0d8b8")
	var cream_low := Color("d8ac8c")
	var red := Color("e03a40")
	var wine := Color("9c1c3c")
	var blue := Color("3a7cd0")
	var navy := Color("2a4a94")
	var gold := Color("ffc840")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.18, 0.36, 0)
		s.bone("leg_" + tag, "body", hip)
		s.tube([hip + Vector3(0, 0.1, 0), hip + Vector3(side * 0.03, -0.02, 0), hip + Vector3(side * 0.05, -0.12, 0)], [Vector2(0.16, 0.17), Vector2(0.18, 0.19), Vector2(0.195, 0.2)], [blue, blue, navy], 12)
		s.ring(hip + Vector3(side * 0.05, -0.12, 0), UP, 0.19, 0.022, gold, Color("d08a28"), 12, 4)
		s.limb([hip + Vector3(side * 0.03, -0.06, 0), hip + Vector3(side * 0.05, -0.24, 0)], [Vector2(0.115, 0.115), Vector2(0.1, 0.1)], [fur, fur_low], 10)
		s.ball(hip + Vector3(side * 0.05, -0.275, 0.1), Vector3(0.14, 0.09, 0.24), cream, cream_low, 12, 7)
	s.bone("chest", "body", Vector3(0, 0.42, 0))
	var c := Vector3(0, 0.64, 0)
	var r := Vector3(0.32, 0.31, 0.28)
	s.ball(c, r, fur, fur_low, 18, 10)
	s.patch(c, r, 0, 4, T.circle(0.62, 0.72, 18), cream, cream_low, 0.012, 3)
	# Trunks and the champion's belt.
	s.loft([{"c": Vector3(0, 0.53, 0), "u": Vector3(0.315, 0, 0), "w": Vector3(0, 0, 0.28), "col": blue}, {"c": Vector3(0, 0.42, 0), "u": Vector3(0.34, 0, 0), "w": Vector3(0, 0, 0.3), "col": blue}, {"c": Vector3(0, 0.32, 0), "u": Vector3(0.3, 0, 0), "w": Vector3(0, 0, 0.26), "col": navy}, {"c": Vector3(0, 0.27, 0), "u": Vector3(0.12, 0, 0), "w": Vector3(0, 0, 0.12), "col": navy}], 20)
	s.ring(Vector3(0, 0.53, 0), UP, 0.31, 0.045, red, wine, 20, 5, 0.88)
	s.gloss(0.6)
	s.ball(Vector3(0, 0.53, 0.29), Vector3(0.13, 0.11, 0.05), gold.lightened(0.15), Color("d08a28"), 12, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	_twinkle(s, Vector3(0, 0.53, 0.34), Vector3(0, 0, 1), 0.075, Color("fff4c0"), 5)
	s.paint(T.LIT)
	s.bone("tail", "body", Vector3(0, 0.42, -0.26))
	s.ball(Vector3(0, 0.44, -0.33), ONE * 0.12, cream, cream_low, 9, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.28, 0.8, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.17, -0.2, 0.2)
		s.limb([sh, sh + Vector3(side * 0.15, -0.14, 0.04), wrist], [Vector2(0.095, 0.095), Vector2(0.085, 0.085), Vector2(0.08, 0.08)], [fur, fur, fur_low], 10, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ring(wrist + Vector3(0, 0.0, 0.03), Vector3(0, -0.35, 1), 0.095, 0.05, cream, cream_low, 14, 5)
		s.gloss(0.55)
		s.ball(wrist + Vector3(side * 0.01, 0.01, 0.2), Vector3(0.2, 0.19, 0.21), red, wine, 16, 10)
		s.limb([wrist + Vector3(-side * 0.13, 0.02, 0.13), wrist + Vector3(-side * 0.15, 0.08, 0.28)], [Vector2(0.075, 0.075), Vector2(0.065, 0.065)], [red, wine.lerp(red, 0.5)], 9)
		s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 0.92, 0.02))
	var hc := Vector3(0, 1.26, 0.06)
	var hr := Vector3(0.48, 0.42, 0.42)
	s.ball(hc, hr, fur.lightened(0.05), fur_low.lightened(0.08), 24, 13)
	s.ball(hc + Vector3(0, -0.15, 0.27), Vector3(0.23, 0.155, 0.18), cream, cream_low, 16, 8)
	for side: float in [-1.0, 1.0]:
		s.tuft(hc + Vector3(side * 0.44, -0.14, 0.04), Vector3(side, -0.2, 0.1), Vector3(0, 0.25, 0), 0.2, Vector2(0.09, 0.06), fur, cream, Vector3.BACK, 4, 6)
		s.tuft(hc + Vector3(side * 0.4, -0.24, 0.06), Vector3(side, -0.5, 0.1), Vector3(0, 0.25, 0), 0.17, Vector2(0.08, 0.06), fur, cream, Vector3.BACK, 4, 6)
	s.paint(T.UNLIT)
	s.ball(hc + Vector3(0, -0.075, 0.445), Vector3(0.05, 0.036, 0.03), Color("e05a7a"), Color("c03a60"), 10, 6)
	s.paint(T.LIT)
	var mc := hc + Vector3(0, -0.15, 0.27)
	var mr := Vector3(0.23, 0.155, 0.18)
	s.mouth(mc, mr, 0, 0, 0.36, 0.5, 0)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(mc, mr, 0, 0, PackedVector2Array([Vector2(side * 0.02, 0.0), Vector2(side * 0.15, 0.0), Vector2(side * 0.14, -0.24), Vector2(side * 0.03, -0.24)]), Color("f8f2e8"), Color.WHITE, 0.03, 1)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 28, 0, 0.13, Color("20408c"), Color("5ab8f0"), "angry", fur.lerp(fur_low, 0.45))
	s.cheeks(hc, hr, 52, -17, 0.12, Color("f07a6a"))
	# A plaster over the nose bridge, a headband that flies behind.
	s.patch(hc, hr, 0, 13, PackedVector2Array([Vector2(-0.15, 0.05), Vector2(0.13, 0.09), Vector2(0.15, 0.02), Vector2(-0.13, -0.02)]), Color("f4dcb8"), Color("e8c090"), 0.012, 1)
	s.ring(hc + Vector3(0, 0.2, -0.01), Vector3(0, 1, -0.16), 0.425, 0.05, blue, navy, 26, 5, 0.89)
	s.bone("sway_band", "head", hc + Vector3(0, 0.2, -0.38))
	s.ball(hc + Vector3(0, 0.16, -0.4), ONE * 0.075, blue, navy, 9, 6)
	for side: float in [-1.0, 1.0]:
		s.tube([hc + Vector3(side * 0.02, 0.16, -0.4), hc + Vector3(side * 0.12, 0.1, -0.56), hc + Vector3(side * 0.2, -0.04, -0.68), hc + Vector3(side * 0.27, -0.12, -0.82)], [Vector2(0.03, 0.02), Vector2(0.06, 0.018), Vector2(0.075, 0.016), Vector2(0.06, 0.01)], [blue, blue, navy, navy], 7, Vector3.RIGHT)
	# One ear up, one ear bent.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := hc + Vector3(side * 0.19, 0.34, -0.04)
		s.bone("ear_" + tag, "head", root)
		var path := [root - Vector3(0, 0.06, 0), root + Vector3(side * 0.05, 0.2, -0.02), root + Vector3(side * 0.1, 0.42, -0.03), root + Vector3(side * 0.12, 0.62, -0.02)]
		if side > 0.0:
			path = [root - Vector3(0, 0.06, 0), root + Vector3(0.07, 0.2, -0.02), root + Vector3(0.18, 0.36, 0.0), root + Vector3(0.38, 0.34, 0.06), root + Vector3(0.46, 0.18, 0.1)]
		var front := []
		for p: Vector3 in path:
			front.append(p + Vector3(0, 0.0 if side < 0.0 else 0.012, 0.04))
		var fat := [Vector2(0.1, 0.055), Vector2(0.135, 0.06), Vector2(0.135, 0.06), Vector2(0.09, 0.05), Vector2(0.06, 0.045)]
		s.limb(_smooth(path, 7), _smooth(fat.slice(0, path.size()), 7), [fur], 9, Vector3.BACK)
		var thin := []
		for w: Vector2 in fat:
			thin.append(Vector2(w.x * 0.62, 0.03))
		s.limb(_smooth(front.slice(1), 6), _smooth(thin.slice(1, front.size()), 6), [Color("f0989c"), Color("f0989c"), Color("f4b0a8")], 6, Vector3.BACK)
	s.bone("head")
	_blossom(s, hc + Vector3(-0.3, 0.32, 0.2), Vector3(-0.5, 0.6, 0.6), 0.14, Color("ff9a5a"), Color("ffe0b0"), Color("e8542c"), 5, 0.2, 3, 6)


## The old guardian of the thicket: bone, moss and thorn, and still it flowers.
func dawn_thornhart(s: T) -> void:
	s.rig = "quad"
	s.strike = "bite"
	s.rim = Color("e8ffb0")
	s.rim_amount = 0.5
	var bone_top := Color("dccdb0")
	var bone_low := Color("a08a78")
	var moss := Color("6f9e34")
	var moss_low := Color("38622e")
	var vine := Color("4c6a34")
	var bark := Color("7a4c38")
	var bark_low := Color("4c2e2c")
	var night := Color("241a30")
	# A body of knotted roots.
	var bc := Vector3(0, 0.62, -0.28)
	s.ball(bc, Vector3(0.38, 0.34, 0.42), bark, bark_low, 14, 8)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var path := []
		for k in 7:
			var t := float(k) / 6.0
			var b := a + t * 2.4
			path.append(bc + Vector3(cos(b) * 0.38 * sin(PI * lerpf(0.12, 0.9, t)), sin(b) * 0.34 * sin(PI * lerpf(0.12, 0.9, t)), lerpf(0.4, -0.42, t)))
		s.tube(path, [Vector2(0.06, 0.06)], [bark.lightened(0.08), bark, bark, vine, vine, bark, bark_low], 5, Vector3.UP)
	for side: float in [-1.0, 1.0]:
		for front: bool in [true, false]:
			var hip := Vector3(side * 0.28, 0.52, 0.02 if front else -0.52)
			s.bone("leg_" + ("f" if front else "b") + ("l" if side > 0.0 else "r"), "body", hip)
			s.limb([hip, hip + Vector3(side * 0.08, -0.2, 0.05), hip + Vector3(side * 0.07, -0.4, 0.0)], [Vector2(0.16, 0.16), Vector2(0.13, 0.13), Vector2(0.14, 0.14)], [bark, bark, bark_low], 8)
			for k in 3:
				var a := (float(k) - 1.0) * 0.8 + side * 0.25
				s.spike(hip + Vector3(side * 0.07 + sin(a) * 0.05, -0.43, cos(a) * 0.05), Vector3(sin(a), -0.1, cos(a)), Vector3(0, -0.1, 0), 0.26, 0.07, bark, bark_low, 3, 5)
			s.ball(hip + Vector3(side * 0.07, -0.02, 0.02), Vector3(0.17, 0.12, 0.17), moss, moss_low, 9, 5)
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.66, -0.62), Vector3(0, 0.72, -0.84), Vector3(0.04, 0.86, -1.0), Vector3(0.08, 1.04, -1.06), Vector3(0.06, 1.18, -1.0)], [Vector2(0.1, 0.1), Vector2(0.075, 0.075), Vector2(0.06, 0.06), Vector2(0.045, 0.045), Vector2(0.03, 0.03)], [bark, vine, vine, vine, moss], 8)
	s.bone("tail2")
	_blossom(s, Vector3(0.06, 1.17, -1.0), Vector3(0, 1, 0.1), 0.2, Color("d84888"), Color("ffb0c8"), Color("ffd050"), 5, 0.4, 4, 6)
	# The skull.
	s.bone("head", "body", Vector3(0, 0.86, -0.02))
	var c := Vector3(0, 1.32, 0.12)
	var r := Vector3(0.66, 0.56, 0.6)
	var skin := s.tris()
	var reach := func(d: Vector3) -> float:
		var q := d / r
		var out := 1.0 / q.length()
		# Hollow temples, heavy brows, a snout that runs out low in front.
		out *= 1.0 - 0.1 * smoothstep(0.6, 0.95, absf(d.x)) * (1.0 - smoothstep(0.0, 0.5, absf(d.y + 0.15)))
		out *= 1.0 + 0.2 * smoothstep(0.55, 0.95, Vector3(d.x * 0.8, d.y + 0.52, d.z).normalized().z) * smoothstep(0.1, -0.5, d.y) * smoothstep(0.1, 0.7, d.z)
		return out
	_form(s, c, reach, bone_top, bone_low, 26, 16)
	s.cling(skin)
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.patch(c, r, side * 28, -3, PackedVector2Array([Vector2(-0.26, 0.12), Vector2(-0.18, 0.26), Vector2(0.0, 0.31), Vector2(0.19, 0.26), Vector2(0.28, 0.1), Vector2(0.26, -0.12), Vector2(0.12, -0.27), Vector2(-0.08, -0.29), Vector2(-0.23, -0.12)]), night, Color("3c2444"), 0.012, 4)
		s.patch(c, r, side * 4.6, -23, PackedVector2Array([Vector2(-side * 0.055, 0.1), Vector2(side * 0.03, 0.04), Vector2(side * 0.075, -0.05), Vector2(side * 0.03, -0.1), Vector2(-side * 0.04, -0.06)]), night, night, 0.02, 2)
		s.paint(T.LIT)
	s.eyes("head", c, r, 27, -4, 0.16, Color("2c6a1c"), Color("d8ff5a"), "cute", bone_low, 0.9)
	s.paint(T.UNLIT)
	for k: Array in [[[-0.1, 0.62], [-0.16, 0.46], [-0.08, 0.38], [-0.14, 0.26]], [[0.5, 0.5], [0.42, 0.4], [0.5, 0.32]]]:
		var pts := PackedVector2Array()
		for q: Array in k:
			pts.append(Vector2(q[0], q[1]))
		s.line_on(c, r, 0, 0, pts, 0.011, Color("6a5058"))
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		# Brows of bone.
		s.line_on(c, r, side * 28, 15, PackedVector2Array([Vector2(-side * 0.3, -0.1), Vector2(-side * 0.1, 0.02), Vector2(side * 0.12, 0.07), Vector2(side * 0.3, 0.02)]), 0.055, bone_top.lightened(0.05))
	# Teeth above, and a jaw below.
	for i in 6:
		var a := (float(i) - 2.5) * 12.5
		var at: Array = s._on(c, r, a, -41, Vector2.ZERO, 0.0)
		s.ball((at[0] as Vector3) + Vector3(0, -0.03, 0), Vector3(0.06, 0.085, 0.045), Color("f2e8d0"), Color("d0bca0"), 7, 5)
	s.cling()
	s.bone("jaw", "head", Vector3(0, 0.92, 0.1))
	s.ball(Vector3(0, 0.82, 0.3), Vector3(0.3, 0.1, 0.3), bone_top.darkened(0.06), bone_low.darkened(0.1), 14, 7)
	for i in 4:
		var a := (float(i) - 1.5) * 0.42
		s.spike(Vector3(sin(a) * 0.26, 0.86, 0.28 + cos(a) * 0.27), Vector3(sin(a) * 0.1, 1, 0.1), Vector3.ZERO, 0.12, 0.045, Color("d0bca0"), Color("f2e8d0"), 2, 6)
	s.bone("head")
	# A cap of moss spilling over the crown.
	var cap := func(d: Vector3) -> float:
		var a := atan2(d.x, d.z)
		var edge := 0.5 + 0.1 * sin(a * 5.0 + 0.6) + 0.07 * sin(a * 9.0) - 0.62 * smoothstep(1.2, 2.6, absf(a))
		return 1.0 / (d / r).length() * lerpf(0.94, 1.055, smoothstep(edge - 0.08, edge + 0.1, d.y))
	_form(s, c + Vector3(0, 0.01, -0.02), cap, moss, moss_low, 26, 9)
	for k: Array in [[-24, 40, 0.0], [20, 44, 0.0], [70, 26, 0.0], [-75, 22, 0.0], [120, 14, 0.0], [-128, 10, 0.0], [165, 6, 0.0], [48, 36, 0.0]]:
		var at := T.on_ball(c, r * 1.05, k[0], k[1])
		var n: Vector3 = at[1]
		_leaf(s, at[0], Vector3(0, -1, 0) + n * 0.9, n, 0.24, 0.085, moss_low, moss.lightened(0.15), Vector3(0, -0.2, 0), 4)
	# Briars wound about it.
	for k: Array in [[Vector3(0.35, 1, -0.12), 0.02, 1.07], [Vector3(-0.4, 1, 0.1), -0.02, 1.075]]:
		var axis: Vector3 = (k[0] as Vector3).normalized()
		var x := axis.cross(Vector3.BACK).normalized()
		var z := x.cross(axis)
		var path := []
		var n := 20
		for i in n + 1:
			# (Open in front, clear of the eyes.)
			var a := lerpf(1.45, TAU - 1.45, float(i) / float(n)) + PI * 0.5
			var d := (x * cos(a) + z * sin(a) + axis * (0.34 + 0.05 * sin(a * 5.0))).normalized()
			path.append(c + d / (d / r).length() * float(k[2]))
		s.tube(path, [Vector2(0.036, 0.036)], [vine.lightened(0.1), vine], 5, axis)
		for i in range(1, n, 2):
			var p: Vector3 = path[i]
			var out := (p - c).normalized()
			s.spike(p, out + axis * (0.7 if i % 4 == 1 else -0.7), Vector3.ZERO, 0.13, 0.034, vine, Color("e8c090"), 2, 5)
	# Antlers, in flower.
	for side: float in [-1.0, 1.0]:
		_antler(s, side, "head", c + Vector3(side * 0.34, 0.4, -0.08), 0.8, bark, Color("a87a58"), 0.085, [[0.98, 0.25], [2.0, 0.2]], Color("d84888"), Color("ffb8cc"))
	s.bone("head")
	_blossom(s, c + Vector3(0.42, 0.42, 0.26), Vector3(0.6, 0.6, 0.6), 0.2, Color("d84888"), Color("ffb8cc"), Color("ffd050"), 6, 0.2, 4, 6)
	_blossom(s, c + Vector3(0.24, 0.54, 0.24), Vector3(0.3, 0.9, 0.5), 0.14, Color("e8884a"), Color("ffe0a8"), Color("e8542c"), 5, 0.25, 3, 6)


## A branching antler on an ear bone. `blooms`: [how far along the beam (2 = the first
## tine's end, 3 the second's), size].
func _antler(s: T, side: float, parent: String, root: Vector3, size: float, from: Color, to: Color, thick: float, blooms: Array, inner: Color, outer: Color, bone_name := "ear_") -> void:
	s.bone(bone_name + ("l" if side > 0.0 else "r"), parent, root)
	var beam := [Vector3(0, -0.06, 0), Vector3(0.24, 0.22, -0.06), Vector3(0.52, 0.4, -0.08), Vector3(0.68, 0.68, -0.04), Vector3(0.66, 0.98, 0.04)]
	var path := []
	for p: Vector3 in beam:
		path.append(root + Vector3(p.x * side, p.y, p.z) * size)
	s.limb(path, [Vector2.ONE * thick, Vector2.ONE * thick * 0.86, Vector2.ONE * thick * 0.72, Vector2.ONE * thick * 0.55, Vector2.ONE * thick * 0.34], [from, from, from.lerp(to, 0.4), from.lerp(to, 0.7), to], 7, Vector3.BACK)
	var tines := [[1, Vector3(-0.04, 0.44, 0.12)], [2, Vector3(0.4, 0.08, 0.1)], [3, Vector3(-0.28, 0.24, 0.06)]]
	var ends := []
	for t: Array in tines:
		var p: Vector3 = path[t[0]]
		var d: Vector3 = t[1]
		var e := p + Vector3(d.x * side, d.y, d.z) * size
		s.limb([p, p.lerp(e, 0.5) + Vector3(side * 0.02, -0.02, 0) * size, e], [Vector2.ONE * thick * 0.62, Vector2.ONE * thick * 0.5, Vector2.ONE * thick * 0.28], [from.lerp(to, 0.3), from.lerp(to, 0.6), to], 5, Vector3.BACK)
		ends.append(e)
	for b: Array in blooms:
		var at := float(b[0])
		var p: Vector3
		if at >= 2.0:
			p = ends[int(at) - 2]
		else:
			var f := at * float(path.size() - 1)
			var i := mini(int(f), path.size() - 2)
			p = (path[i] as Vector3).lerp(path[i + 1], f - float(i))
		_blossom(s, p + Vector3(0, 0.02, 0.05) * size, Vector3(side * 0.25, 0.7, 0.75), b[1], inner, outer, Color("ffd050"), 5, 0.22, 3, 5, at * 3.0)
		_leaf(s, p, Vector3(side, 0.15, -0.1), Vector3(0, 1, 0.4), float(b[1]) * 1.2, float(b[1]) * 0.4, Color("5c9438"), Color("b4d24a"), Vector3(0, -0.25, 0), 3, 5)


## The spirit of first light, poured into a slime: dusk at its hem, noon at its tips.
func dawn_spirit_fox(s: T) -> void:
	s.rig = "hop"
	s.strike = "cast"
	s.rim = Color("fff0b0")
	s.rim_amount = 0.6
	var dusk := Color("9c4a9c")
	var coral := Color("ee6e6c")
	var gold := Color("ffc458")
	s.gloss(0.7)
	var rings := []
	for k: Array in [[0.0, 0.34], [0.0, 0.56], [0.03, 0.66], [0.1, 0.715], [0.2, 0.72], [0.34, 0.69], [0.48, 0.64], [0.62, 0.57], [0.76, 0.48], [0.88, 0.37], [0.97, 0.25], [1.03, 0.1], [1.04, 0.01]]:
		var t := float(k[0])
		rings.append({"c": Vector3(0, t, 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.94), "col": dusk.lerp(coral, smoothstep(0.0, 0.42, t)).lerp(gold, smoothstep(0.4, 1.0, t))})
	var skin := s.tris()
	s.loft(rings, 32)
	var c := Vector3(0, 0.5, 0)
	var r := Vector3(0.64, 0.52, 0.6)
	s.cling(skin)
	s.gloss(0.0)
	s.eyes("body", c, r, 27, 12, 0.16, Color("a03a2c"), Color("ffe06a"), "cute")
	s.mouth(c, r, 0, 0, 0.13, 0.15)
	s.cheeks(c, r, 46, -7, 0.12, Color("ffb09a"))
	# The sun inside it, and its mark.
	s.paint(T.GLOW)
	s.paint(T.UNLIT)
	s.patch(c, r, 0, 38, T.star(9, 0.2, 0.11), Color("e8603c"), Color("d8405a"), 0.012, 2)
	s.paint(T.GLOW)
	s.patch(c, r, 0, 38, T.circle(0.08, -1.0, 12), Color("fffbe0"), Color("ffe48a"), 0.03, 2)
	for k: Array in [[74, -8, 0.05], [96, 10, 0.07], [-78, -4, 0.06], [-104, 14, 0.05], [140, -6, 0.07], [-150, 2, 0.06], [180, 20, 0.05], [60, -28, 0.05], [50, -36, 0.035], [-58, -30, 0.055], [-46, -38, 0.035]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], -1.0, 10), Color("ffe8a8"), Color("ffd080"), 0.01, 1)
	s.paint(T.LIT)
	s.cling()
	# Flames of light for a crest; two great ones stand like a fox's ears.
	s.gloss(0.5)
	for k: Array in [["sway_a", 0.0, 0.86, 0.0, 1.0, 0.66, 0.2], ["ear_l", 0.3, 0.7, -0.02, 1.0, 0.8, 0.21], ["ear_r", -0.3, 0.7, -0.02, -1.0, 0.8, 0.21], ["sway_b", 0.13, 0.76, -0.3, 1.0, 0.56, 0.17], ["sway_b", -0.15, 0.76, -0.3, -1.0, 0.5, 0.16]]:
		var at := Vector3(k[1], k[2], k[3])
		s.bone(k[0], "body", at)
		# A lick of flame: fat at the root, an S to its tip.
		var line := []
		var fat := []
		var glow := []
		for q: Array in [[0.0, 0.0, 1.0], [0.12, 0.26, 0.98], [0.2, 0.5, 0.74], [0.14, 0.74, 0.42], [0.2, 1.0, 0.04]]:
			line.append(at + Vector3(float(q[0]) * float(k[4]) * (1.7 if absf(k[1]) > 0.2 else 0.8), q[1], -0.12 * float(q[1])) * float(k[5]))
			fat.append(Vector2(1.0, 0.82) * float(k[6]) * float(q[2]))
			glow.append(gold.lerp(coral, 0.35 * float(q[1])).lerp(Color("e0486a"), pow(float(q[1]), 1.5)))
		s.tube(_smooth(line, 9), _smooth(fat, 9), _smooth(glow, 9), 9, Vector3.BACK)
	# Small hands of light.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.58, 0.4, 0.14)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.15, 0.03, 0.08), sh + Vector3(side * 0.24, 0.14, 0.12)], [Vector2(0.12, 0.12), Vector2(0.09, 0.09), Vector2(0.075, 0.075)], [coral, coral.lerp(gold, 0.5), gold], 9, UP)
		s.gloss(0.0)
		s.paint(T.GLOW)
		var orb := sh + Vector3(side * 0.28, 0.34, 0.14)
		s.tuft(orb - Vector3(0, 0.1, 0), UP, Vector3(side * 0.25, 0, 0), 0.34, Vector2(0.105, 0.105), Color("ff8a4a"), Color("ff5a7a"), Vector3.BACK, 6, 8)
		s.ball(orb + Vector3(-side * 0.01, -0.04, 0.075), ONE * 0.06, Color("fffbe0"), Color("ffe070"), 9, 6)
		s.paint(T.LIT)
		s.gloss(0.5)
	s.gloss(0.0)
	# The rising sun behind it.
	s.bone("sway_halo", "body", Vector3(0, 0.7, -0.5))
	s.paint(T.GLOW)
	var hub := Vector3(0, 0.84, -0.42)
	s.ring(hub, Vector3(0, 0.1, 1), 0.82, 0.032, Color("ffd45a"), Color("ff9a3a"), 40, 5)
	for i in 12:
		var a := TAU * (float(i) + 0.5) / 12.0
		if sin(a) < -0.75:
			continue
		var out := Vector3(cos(a), sin(a), -0.1)
		s.spike(hub + out * 0.85, out, Vector3.ZERO, 0.25 if i % 2 == 0 else 0.15, 0.06, Color("ffb83a"), Color("ff6a5a"), 2, 5)
	s.paint(T.LIT)
	s.bone("spin_petals", "body", Vector3(0, 0.5, 0))
	for i in 5:
		var a := TAU * float(i) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		_leaf(s, out * 1.02 + Vector3(0, 0.14 + 0.1 * sin(float(i) * 2.5), 0), out.cross(UP) + Vector3(0, 0.4, 0), out + UP, 0.24, 0.09, Color("e8588e"), Color("ffc8d8"), out * 0.3, 4)


## Arun Sila, the dragon king of the wood: an old mountain of bark and moss, his antlers two
## trees in flower, the dawn stone at his breast.
func dawn_ancient_stag(s: T) -> void:
	s.rig = "quad"
	s.strike = "bite"
	s.rim = Color("ffe0a0")
	s.rim_amount = 0.5
	var bark := Color("8c5236")
	var bark_low := Color("4c2a2c")
	var moss := Color("7fa838")
	var moss_low := Color("3c6a34")
	var lime := Color("d4d850")
	var cream := Color("ecc888")
	var cream_low := Color("b8804e")
	var rose := Color("d8447e")
	var pink := Color("fba6c0")
	var gold := Color("e8ac38")
	var c := Vector3(0, 0.94, -0.2)
	var r := Vector3(0.6, 0.52, 0.8)
	s.ball(c, r, bark, bark_low, 16, 9)
	s.ball(Vector3(0, 0.96, 0.24), Vector3(0.44, 0.48, 0.47), cream, cream_low, 14, 8)
	for i in 2:
		s.line_on(Vector3(0, 0.96, 0.24), Vector3(0.44, 0.48, 0.47), 0, 2 - i * 21, T.arc(0.62, 0.08), 0.024, cream_low.darkened(0.12))
	# The moss on his back, with the leaves and flowers that seeded there.
	var mantle := func(d: Vector3) -> float:
		var a := atan2(d.x, d.z)
		var edge := 0.24 + 0.14 * sin(a * 6.0) + 0.05 * sin(a * 11.0 + 1.0)
		return 1.0 / (d / r).length() * lerpf(0.93, 1.07, smoothstep(edge - 0.1, edge + 0.12, d.y))
	_form(s, c, mantle, moss.lightened(0.08), moss_low, 24, 8)
	for i in 4:
		var z := 0.1 - 0.26 * float(i)
		var y := c.y + r.y * sqrt(maxf(1.0 - pow((z - c.z) / r.z, 2.0), 0.0))
		_leaf(s, Vector3(0, y - 0.03, z), Vector3(0, 1, -0.75), Vector3(0, 0.6, 1), 0.52 - 0.05 * absf(float(i) - 1.0), 0.17, moss_low, lime, Vector3(0, 0, -0.25))
	for k: Array in [[74, 26, 0.26], [-72, 30, 0.25], [150, 34, 0.24]]:
		var at := T.on_ball(c, r * 1.06, k[0], k[1])
		_blossom(s, at[0], at[1], k[2], rose, pink, Color("ffd050"), 5, 0.2, 3, 4, float(k[0]))
	# Legs like old trunks, plated at the shoulder.
	for side: float in [-1.0, 1.0]:
		for front: bool in [true, false]:
			var hip := Vector3(side * 0.44, 0.74, 0.28 if front else -0.66)
			s.bone("leg_" + ("f" if front else "b") + ("l" if side > 0.0 else "r"), "body", hip)
			s.ball(hip + Vector3(side * 0.04, 0.0, 0), Vector3(0.27, 0.32, 0.3), bark, bark_low, 10, 6)
			s.limb([hip + Vector3(side * 0.06, -0.14, 0), hip + Vector3(side * 0.07, -0.38, 0.02), hip + Vector3(side * 0.08, -0.58, 0.02)], [Vector2(0.21, 0.21), Vector2(0.185, 0.185), Vector2(0.22, 0.22)], [bark, bark.lerp(bark_low, 0.4), bark_low], 7)
			s.ball(hip + Vector3(side * 0.08, -0.62, 0.1), Vector3(0.23, 0.12, 0.27), bark.lerp(bark_low, 0.35), bark_low, 9, 4)
			for k in (3 if front else 2):
				_leaf(s, hip + Vector3(side * 0.24, 0.2 - 0.13 * float(k), 0.12 - 0.02 * float(k)), Vector3(side * 0.35, -1, -0.15), Vector3(side, 0.3, 0.2), 0.36, 0.17, moss_low, moss.lerp(lime, 0.25 * float(k)), Vector3(side * 0.1, 0, 0), 3)
			for k in 3:
				s.spike(hip + Vector3(side * 0.08 + (float(k) - 1.0) * 0.13, -0.65, 0.29), Vector3((float(k) - 1.0) * 0.25, -0.1, 1), Vector3(0, -0.12, 0), 0.2, 0.065, gold, Color("fff0c0"), 2, 5)
	# The tail, a ridge of leaves, and a great flower for a mace.
	var path := _smooth([Vector3(0, 0.94, -0.86), Vector3(0, 0.8, -1.22), Vector3(0.08, 0.72, -1.56), Vector3(0.24, 0.84, -1.86), Vector3(0.4, 1.18, -1.98)], 8)
	s.flex(["tail", "tail2", "tail3"], "body", path, _smooth([Vector2(0.38, 0.38), Vector2(0.28, 0.28), Vector2(0.2, 0.2), Vector2(0.14, 0.14), Vector2(0.08, 0.08)], 8), _smooth([bark, bark, bark, bark.lerp(bark_low, 0.4), moss_low], 8), 9)
	for i in 6:
		s.bone(["tail", "tail", "tail", "tail2", "tail2", "tail3"][i])
		_leaf(s, (path[i] as Vector3) + Vector3(0, [0.33, 0.28, 0.23, 0.19, 0.15, 0.11][i], 0), Vector3(0, 1, -0.7), Vector3(0, 0.6, 1), 0.42 - 0.035 * i, 0.14 - 0.01 * i, moss_low, lime, Vector3(0, 0, -0.2), 3)
	s.bone("tail3")
	_blossom(s, Vector3(0.4, 1.16, -1.98), Vector3(0.1, 1, 0), 0.4, rose, pink, Color("ffd050"), 5, 0.45, 4, 4)
	for side: float in [-1.0, 1.0]:
		_leaf_wing(s, side, Vector3(side * 0.28, 1.36, -0.2), bark)
	# Neck, and a mane of leaves with the dawn on their tips.
	s.bone("neck", "body", Vector3(0, 1.2, 0.3))
	s.tube([Vector3(0, 1.0, 0.18), Vector3(0, 1.4, 0.38), Vector3(0, 1.78, 0.5)], [Vector2(0.44, 0.44), Vector2(0.36, 0.36), Vector2(0.34, 0.34)], [bark], 11)
	for i in 7:
		var a := (float(i) - 3.0) * 0.44
		var out := Vector3(sin(a), -0.25 * cos(a), cos(a))
		_leaf(s, Vector3(0, 1.5, 0.38) + out * 0.3, out + Vector3(0, -0.75, 0), out + Vector3(0, 0.6, 0), 0.44, 0.19, moss_low, moss, Vector3(0, -0.3, 0))
	# The dawn stone at his breast.
	s.gloss(0.5)
	s.ball(Vector3(0, 1.17, 0.95), Vector3(0.17, 0.18, 0.09), gold.lightened(0.1), Color("9a5e20"), 11, 4)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.17, 1.01), Vector3(0.115, 0.125, 0.06), Color("ffc850"), Color("f0502e"), 10, 5)
	s.paint(T.LIT)
	s.bone("head", "neck", Vector3(0, 1.74, 0.46))
	var hc := Vector3(0, 2.1, 0.62)
	var hr := Vector3(0.55, 0.47, 0.5)
	for row in 2:
		for i in 10:
			var a := PI * 0.5 + (float(i) - 4.5) * 0.5 + 0.25 * float(row)
			var out := Vector3(cos(a), sin(a), -0.3 - 0.25 * float(row))
			_leaf(s, hc + Vector3(0, -0.02, -0.12 - 0.14 * float(row)) + out * 0.36, out, Vector3(0, 0, 1) + out * 0.25, 0.56 + 0.06 * float(row), 0.21, [moss_low, Color("9a4a3a")][row], [lime, Color("f59a50")][row], Vector3(0, -0.12, -0.1), 3)
	s.ball(hc, hr, bark.lightened(0.08), bark_low.lightened(0.1), 18, 10)
	# A helm of moss and bark coming to a point between the eyes.
	var helm := func(d: Vector3) -> float:
		var a := absf(atan2(d.x, d.z))
		var edge := lerpf(0.28, 0.62, smoothstep(0.0, 0.55, a)) - 0.45 * smoothstep(0.75, 1.5, a)
		return 1.0 / (d / hr).length() * lerpf(0.93, 1.06, smoothstep(edge - 0.07, edge + 0.07, d.y))
	_form(s, hc, helm, moss, moss_low, 20, 6)
	var sc := hc + Vector3(0, -0.13, 0.42)
	var sr := Vector3(0.29, 0.18, 0.35)
	s.ball(sc, sr, bark.lightened(0.2), bark, 14, 7)
	s.spike(sc + Vector3(0, 0.14, 0.2), Vector3(0, 1, 0.45), Vector3(0, 0.1, -0.35), 0.24, 0.075, gold, Color("fff0c0"), 4, 7)
	s.bone("jaw", "head", hc + Vector3(0, -0.2, 0.16))
	s.ball(hc + Vector3(0, -0.265, 0.37), Vector3(0.255, 0.105, 0.34), cream, cream_low, 12, 6)
	s.paint(T.UNLIT)
	s.ball(hc + Vector3(0, -0.215, 0.4), Vector3(0.225, 0.06, 0.31), Color("a03a48"), Color("5a1a2c"), 10, 4)
	s.paint(T.LIT)
	for i in 3:
		var u := float(i) - 1.0
		_leaf(s, hc + Vector3(u * 0.22, -0.33, 0.52 - 0.1 * absf(u)), Vector3(u * 0.5, -1, 0.2), Vector3(0, 0.1, 1), 0.4 - 0.09 * absf(u), 0.1, moss_low, lime, Vector3(0, 0, -0.2), 3)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.1, 0.085, 0.29), Vector3(0.03, 0.022, 0.022), Color("3c2028"), Color("3c2028"), 6, 4)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.17, -0.08, 0.22), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.17, 0.048, Color("fff0d0"), Color.WHITE, 2, 5)
		s.spike(sc + Vector3(side * 0.07, -0.11, 0.31), Vector3(0, -1, 0.1), Vector3.ZERO, 0.1, 0.034, Color("fff0d0"), Color.WHITE, 2, 5)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.48, -0.02, 0.0))
		_leaf(s, hc + Vector3(side * 0.45, 0.02, 0.02), Vector3(side, 0.15, -0.3), Vector3(0, 0.4, 1), 0.52, 0.14, bark, Color("f0b84a"), Vector3(0, -0.15, 0), 4, 6)
		s.bone("head")
		for k in 2:
			s.spike(hc + Vector3(side * (0.42 - 0.06 * k), -0.16 - 0.1 * k, 0.12), Vector3(side, -0.35 - 0.3 * k, -0.35), Vector3(0, 0.15, -0.1), 0.26 - 0.05 * k, 0.08, bark, cream, 3, 6)
		_bloom_antler(s, side, hc + Vector3(side * 0.25, 0.34, -0.06), bark_low.lightened(0.08), Color("b87c50"), rose, pink)
	s.bone("head")
	s.eyes("head", hc, hr, 27, 1, 0.155, Color("a84a08"), Color("ffe04a"), "angry", moss_low)
	s.crown(hc + Vector3(0, 0.41, 0.08), 0.22, 0.32, gold, Color("9a5e20"), Color("ff7a4a"), 5)


## An antler that is a cherry tree: a bough, two branches, clouds of blossom.
func _bloom_antler(s: T, side: float, root: Vector3, from: Color, to: Color, rose: Color, pink: Color) -> void:
	s.bone("sway_antler_" + ("l" if side > 0.0 else "r"), "head", root)
	var at := func(x: float, y: float, z: float) -> Vector3: return root + Vector3(x * side, y, z)
	s.limb(_smooth([at.call(0.0, -0.08, 0.0), at.call(0.2, 0.2, -0.08), at.call(0.46, 0.38, -0.1), at.call(0.6, 0.72, -0.04)], 6), _smooth([Vector2(0.095, 0.095), Vector2(0.085, 0.085), Vector2(0.065, 0.065), Vector2(0.04, 0.04)], 6), _smooth([from, from, from.lerp(to, 0.6), to], 6), 6, Vector3.BACK)
	s.limb([at.call(0.2, 0.2, -0.08), at.call(0.18, 0.44, 0.0), at.call(0.24, 0.62, 0.06)], [Vector2(0.06, 0.06), Vector2(0.045, 0.045), Vector2(0.03, 0.03)], [from, from.lerp(to, 0.5), to], 6, Vector3.BACK)
	s.limb([at.call(0.44, 0.36, -0.1), at.call(0.68, 0.38, -0.02), at.call(0.84, 0.48, 0.04)], [Vector2(0.055, 0.055), Vector2(0.045, 0.045), Vector2(0.03, 0.03)], [from.lerp(to, 0.3), from.lerp(to, 0.6), to], 6, Vector3.BACK)
	for k: Array in [[0.62, 0.8, -0.05, 0.27, 1.0], [0.24, 0.68, 0.06, 0.16, 2.0], [0.9, 0.5, 0.04, 0.2, 3.0]]:
		var p: Vector3 = at.call(k[0], k[1], k[2])
		var size: float = k[3]
		var key: float = k[4]
		var puff := func(d: Vector3) -> float:
			return size * (1.0 + 0.16 * sin(d.x * 5.0 + key) * sin(d.y * 5.0 + key * 2.0) + 0.12 * sin(d.z * 6.0 + key * 3.0)) * (0.82 if d.y < 0.0 else 1.0)
		_form(s, p, puff, pink.lightened(0.12), rose.lerp(pink, 0.35), 9, 6)
		if key == 1.0:
			_blossom(s, p + Vector3(side * 0.03, size * 0.4, size * 0.75), Vector3(side * 0.25, 0.5, 1), size * 0.72, Color("f0d8d0"), Color("f8dce4"), Color("ffc040"), 5, 0.15, 3, 4, key)


func _leaf_wing(s: T, side: float, root: Vector3, bark: Color) -> void:
	var tag := "l" if side > 0.0 else "r"
	var wrist := root + Vector3(side * 0.56, 0.62, -0.18)
	s.bone("wing_" + tag, "body", root)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	s.bone("wing_" + tag)
	s.limb([root, root.lerp(wrist, 0.5) + Vector3(0, 0.1, 0), wrist], [Vector2(0.12, 0.12), Vector2(0.095, 0.095), Vector2(0.085, 0.085)], [bark, bark, bark.lightened(0.1)], 6, Vector3.BACK)
	for i in 7:
		var t := float(i) / 6.0
		s.bone(("wing2_" if t < 0.55 else "wing_") + tag)
		var a := lerpf(1.05, -1.25, t)
		var from := wrist.lerp(root, clampf((t - 0.42) * 1.6, 0.0, 0.85)) + Vector3(0, 0, -0.014 * i)
		var dir := Vector3(side * cos(a), sin(a), -0.22)
		var length := lerpf(1.3, 0.72, t)
		var tip: Color = [Color("f27a6a"), Color("f59a50"), Color("f7b848"), Color("eccb48"), Color("d8d84c"), Color("b4cc48"), Color("94b840")][i]
		_leaf(s, from, dir, Vector3(0, 0.2, 1), length, 0.235, Color("3c6a34"), tip, Vector3(0, -0.14, 0), 6)
		s.tube([from, from + dir.normalized() * length * 0.45 + Vector3(0, -0.028, 0.062), from + dir.normalized() * length * 0.86 + Vector3(0, -0.1, 0.04)], [Vector2(0.024, 0.024), Vector2(0.015, 0.015), Vector2(0.004, 0.004)], [Color("f0e090")], 3, Vector3.BACK)
	s.bone("wing2_" + tag)
	_blossom(s, wrist + Vector3(0, 0.03, 0.07), Vector3(0, 0.4, 1), 0.24, Color("d8447e"), Color("fba6c0"), Color("ffd050"), 5, 0.2, 3, 4)
