extends RefCounted
## The realm of the black sun (bone, night steel, gold coronas) and the lotus sanctum (jade,
## petals, gilded stone): two maps, fifteen bodies.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["eclipse_minion", "eclipse_rogue", "eclipse_mage", "eclipse_warrior", "eclipse_wraith", "eclipse_reaper", "eclipse_dreadknight", "eclipse_sovereign",
	"lotus_sprite", "jade_qilin", "lotus_frog", "jade_monk", "gold_bee", "temple_guardian", "lotus_seraph"]

const BONE := Color("d2c6d6")
const BONE_LOW := Color("9480ac")
const GOLD := Color("e8ac3a")
const GOLD_LOW := Color("a0601e")
const CORONA := Color("ffc24a")
const CORONA_TIP := Color("fff0b0")
const DISC := Color("1c1030")


# --- shared parts --------------------------------------------------------------------------

## A tapering crescent lying in the plane x / y, open toward +y: `gap` degrees open.
func _moon(s: T, c: Vector3, x: Vector3, y: Vector3, R: float, wide: float, thick: float, gap: float, col: Color, tip: Color, steps := 14, sides := 6) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		var a := deg_to_rad(90.0 + gap * 0.5 + (360.0 - gap) * h)
		var k := pow(sin(PI * h), 0.75) + 0.01
		path.append(c + (x * cos(a) + y * sin(a)) * (R - wide * k * 0.6))
		radii.append(Vector2(wide * k, thick * k))
		tones.append(tip.lerp(col, k))
	s.tube(path, radii, tones, sides, x.cross(y).normalized())


## A blade with a ridge: along `up`, its flat side toward `face`, bending by `bend`.
func _blade(s: T, root: Vector3, up: Vector3, face: Vector3, length: float, wide: float, thick: float, from: Color, to: Color, bend := Vector3.ZERO, belly := 0.0, steps := 6) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		path.append(root + up.normalized() * length * h + bend * length * h * h)
		var w := (1.0 + belly * sin(PI * h * 0.9)) * (1.0 if h < 0.78 else sqrt(maxf(1.0 - pow((h - 0.78) / 0.22, 1.6), 0.0))) + 0.01
		radii.append(Vector2(wide * w, thick * w))
		tones.append(from.lerp(to, h))
	s.tube(path, radii, tones, 4, face)


## A broad pointed petal or feather, its flat side toward `face`.
func _petal(s: T, root: Vector3, dir: Vector3, curl: Vector3, face: Vector3, length: float, wide: float, from: Color, to: Color, thick := 0.16, steps := 6, sides := 6) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var h := float(i) / float(steps)
		path.append(root + dir.normalized() * length * h + curl * length * h * h)
		var w := wide * (sin(PI * (0.15 + 0.85 * pow(h, 0.86))) + 0.015)
		radii.append(Vector2(w, maxf(w * thick, 0.004)))
		tones.append(from.lerp(to, pow(h, 0.8)))
	s.tube(path, radii, tones, sides, face)


## Cloth with two faces: rows of points (each row the same count), outer side away from `centre`.
func _cloth(s: T, rows: Array, centre: Vector3, thick: float, top: Color, low: Color, inner: Color, hem := Color(0, 0, 0, 0)) -> void:
	var m := rows.size()
	var n: int = rows[0].size()
	var nn := []
	var sign_sum := 0.0
	for i in m:
		for j in n:
			var du: Vector3 = (rows[i][mini(j + 1, n - 1)] as Vector3) - (rows[i][maxi(j - 1, 0)] as Vector3)
			var dv: Vector3 = (rows[mini(i + 1, m - 1)][j] as Vector3) - (rows[maxi(i - 1, 0)][j] as Vector3)
			var q := du.cross(dv).normalized()
			nn.append(q)
			sign_sum += q.dot((rows[i][j] as Vector3) - centre)
	var flip := 1.0 if sign_sum >= 0.0 else -1.0
	for side: float in [1.0, -1.0]:
		var base := s.verts.size()
		for i in m:
			for j in n:
				var q: Vector3 = nn[i * n + j] * flip * side
				s.verts.append((rows[i][j] as Vector3) + q * thick * 0.5)
				s.norms.append(q)
				var c := top.lerp(low, float(i) / float(m - 1)) if side > 0.0 else inner.lerp(inner.darkened(0.25), 1.0 - float(i) / float(m - 1))
				if hem.a > 0.0 and i == m - 1:
					c = hem
				s.cols.append(c)
		for i in m - 1:
			for j in n - 1:
				var p := base + i * n + j
				s.idx.append_array([p, p + n, p + 1, p + 1, p + n, p + n + 1])
	# The border closes the two faces.
	var loop := []
	for j in n:
		loop.append([0, j])
	for i in range(1, m):
		loop.append([i, n - 1])
	for j in range(n - 2, -1, -1):
		loop.append([m - 1, j])
	for i in range(m - 2, -1, -1):
		loop.append([i, 0])
	var mid: Vector3 = rows[m / 2][n / 2]
	var edge := s.verts.size()
	for l: Array in loop:
		var p: Vector3 = rows[l[0]][l[1]]
		var q: Vector3 = nn[int(l[0]) * n + int(l[1])] * thick * 0.5
		for side: float in [1.0, -1.0]:
			s.verts.append(p + q * side)
			s.norms.append((p - mid).normalized())
			s.cols.append(hem if hem.a > 0.0 else top.lerp(low, float(l[0]) / float(m - 1)).lightened(0.12))
	for k in loop.size() - 1:
		var p := edge + k * 2
		s.idx.append_array([p, p + 1, p + 2, p + 2, p + 1, p + 3])


## A gown or hood, ring by ring: rows [y, rx, rz, cz, wave depth, hem drop, colour], waves round it.
func _robe(s: T, rows: Array, sides: int, waves: int, phase := 0.0, cx := 0.0) -> void:
	var base := s.verts.size()
	var n := sides + 1
	for r: Array in rows:
		for j in n:
			var a := TAU * float(j) / float(sides)
			var w := cos(a * float(waves) + phase)
			var k := 1.0 + float(r[4]) * w
			s.verts.append(Vector3(cx + cos(a) * float(r[1]) * k, float(r[0]) - float(r[5]) * (0.5 + 0.5 * w), float(r[3]) + sin(a) * float(r[2]) * k))
			s.cols.append((r[6] as Color).lightened(maxf(float(r[4]) * w, 0.0) * 0.5) if float(r[4]) > 0.0 else r[6])
	for i in rows.size():
		for j in n:
			var jn := (j + 1) % sides
			var jp := (j - 1 + sides) % sides
			var ta := s.verts[base + i * n + jn] - s.verts[base + i * n + jp]
			var ts := s.verts[base + mini(i + 1, rows.size() - 1) * n + j] - s.verts[base + maxi(i - 1, 0) * n + j]
			var q := ts.cross(ta).normalized()
			var p := s.verts[base + i * n + j]
			if q.dot(p - Vector3(cx, p.y, float(rows[i][3]))) < 0.0:
				q = -q
			s.norms.append(q)
	for i in rows.size() - 1:
		for j in sides:
			var p := base + i * n + j
			s.idx.append_array([p, p + n, p + 1, p + 1, p + n, p + n + 1])


## Part of an ellipsoid's shell from yaw a0 to a1 (degrees from the front, + its left), a
## crescent when the poles close it; `turn` tips the poles.
func _lune(s: T, c: Vector3, r: Vector3, a0: float, a1: float, top: Color, low: Color, turn := Basis(), steps := 6, bands := 14) -> void:
	var base := s.verts.size()
	for i in bands + 1:
		var p := deg_to_rad(90.0 - 180.0 * float(i) / float(bands))
		for j in steps + 1:
			var t := float(j) / float(steps)
			var y := deg_to_rad(lerpf(a0, a1, t))
			var d := turn * Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))
			var k := 0.985 + 0.035 * sqrt(sin(PI * t)) * minf(cos(p) * 3.0, 1.0)
			s.verts.append(c + d * r * k)
			s.norms.append((d / r).normalized())
			s.cols.append(top.lerp(low, float(i) / float(bands)))
	for i in bands:
		for j in steps:
			var q := base + i * (steps + 1) + j
			s.idx.append_array([q, q + steps + 1, q + 1, q + 1, q + steps + 1, q + steps + 2])


## The black sun standing upright and facing front: a dark disc, a glowing corona, its rays.
func _black_sun(s: T, c: Vector3, R: float, rays: int, long: float, short: float, thick := 0.05, disc := true, col := CORONA, tip := CORONA_TIP, start := 0.0) -> void:
	if disc:
		s.paint(T.LIT, 0.0)
		s.ball(c, Vector3(R, R, thick * 0.7), Color("3a2460"), DISC, 20, 4)
	s.paint(T.GLOW, 0.0)
	if disc and R > 0.4:
		s.ring(c, Vector3.BACK, R * 0.84, thick * 0.5, Color("ff8ccc"), Color("d840a4"), 28, 4)
		s.plate(T.star(8, R * 0.5, R * 0.2), Transform3D(Basis(), c), thick * 2.4, tip, col, col)
	s.ring(c, Vector3.BACK, R, thick, tip, col, 28, 5)
	for i in rays:
		var a := PI * 0.5 + start + TAU * float(i) / float(rays)
		var out := Vector3(cos(a), sin(a), 0)
		var l := long if i % 2 == 0 else short
		s.spike(c + out * (R + thick * 0.4), out, Vector3(-out.y, out.x, 0) * 0.12, l, thick * (1.25 if i % 2 == 0 else 0.9), col, tip, 3, 5)
	s.paint(T.LIT)


## A small black sun as a badge on the ellipsoid (c, r) at yaw / pitch.
func _badge(s: T, c: Vector3, r: Vector3, yaw: float, pitch: float, size: float, gold := CORONA, dark := DISC) -> void:
	s.paint(T.UNLIT)
	s.patch(c, r, yaw, pitch, T.star(8, size, size * 0.66), gold.lightened(0.2), gold, 0.012, 2)
	s.patch(c, r, yaw, pitch, T.circle(size * 0.5, -1.0, 12), dark.lightened(0.12), dark, 0.02, 2)
	s.paint(T.LIT)


## A lotus flower on `c`, opening along turn.y: layers of [petals, lean 0 (shut) .. 1 (flat), length, width].
func _lotus(s: T, c: Vector3, turn: Basis, layers: Array, from: Color, to: Color, thick := 0.16, steps := 4) -> void:
	for l in layers.size():
		var row: Array = layers[l]
		var count: int = row[0]
		for i in count:
			var a := TAU * (float(i) + 0.5 * float(l % 2)) / float(count)
			var out := turn * Vector3(cos(a), 0, sin(a))
			var up := turn.y
			var lean: float = row[1]
			var dir := (up * (1.0 - lean) + out * (0.25 + lean)).normalized()
			_petal(s, c + out * float(row[3]) * 0.45, dir, up * 0.3 - out * 0.16, (up * (0.25 + lean) - out * (1.0 - lean)).normalized(), row[2], row[3], from.lightened(0.05 * l), to, thick, steps, 6)


## A path of keys made smooth: `n` points along a curve through all of them.
static func _curve(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var f := float(i) / float(n) * float(last)
		var k := mini(int(f), last - 1)
		out.append((keys[k] as Vector3).cubic_interpolate(keys[k + 1], keys[maxi(k - 1, 0)], keys[mini(k + 2, last)], f - float(k)))
	return out


## A smooth tapering horn, antler or whisker through `keys`: from radius r0 to a point.
func _horn(s: T, keys: Array, r0: float, from: Color, to: Color, n := 9, sides := 8, blunt := 0.8) -> void:
	var path := _curve(keys, n)
	var radii := []
	var tones := []
	for i in n + 1:
		var h := float(i) / float(n)
		var w := r0 * pow(1.0 - h, blunt) + 0.002
		radii.append(Vector2(w, w))
		tones.append(from.lerp(to, h))
	s.tube(path, radii, tones, sides, Vector3.BACK)


## A flat lock of hair (or a petal) lying on the ellipsoid: keys [yaw, pitch, lift], `wide` at its middle.
func _lock(s: T, c: Vector3, r: Vector3, keys: Array, wide: float, thick: float, from: Color, to: Color, n := 6, root := 0.45) -> void:
	var pts := []
	var up := Vector3.ZERO
	for k: Array in keys:
		var at := T.on_ball(c, r, k[0], k[1])
		pts.append((at[0] as Vector3) + (at[1] as Vector3) * float(k[2]))
		up += at[1]
	var path := _curve(pts, n)
	var radii := []
	var tones := []
	for i in n + 1:
		var h := float(i) / float(n)
		var w := wide * maxf(sin(PI * (root * 0.5 + (1.0 - root * 0.5) * pow(h, 0.9))), 0.0) + 0.003
		radii.append(Vector2(w, thick * minf(w / wide * 1.6, 1.0) + 0.002))
		tones.append(from.lerp(to, h))
	s.tube(path, radii, tones, 6, up.normalized())


## A rounded block of stone.
func _slab(s: T, c: Vector3, half: Vector3, top: Color, low: Color, turn := Basis(), hard := 0.42, sides := 20, bands := 10) -> void:
	var base := s.verts.size()
	for i in bands + 1:
		var p := PI * float(i) / float(bands)
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var d := Vector3(cos(a) * sin(p), cos(p), sin(a) * sin(p))
			var q := Vector3(signf(d.x) * pow(absf(d.x), hard), signf(d.y) * pow(absf(d.y), hard), signf(d.z) * pow(absf(d.z), hard))
			# (The block's own gradient, softened, is its normal.)
			var g := Vector3(signf(d.x) * pow(absf(d.x), 1.3), signf(d.y) * pow(absf(d.y), 1.3), signf(d.z) * pow(absf(d.z), 1.3)) / half
			s.verts.append(c + turn * (q * half))
			s.norms.append((turn * g).normalized())
			s.cols.append(top.lerp(low, 0.5 - 0.5 * q.y))
	for i in bands:
		for j in sides:
			var q := base + i * (sides + 1) + j
			s.idx.append_array([q, q + sides + 1, q + 1, q + 1, q + sides + 1, q + sides + 2])


func _tag(side: float) -> String:
	return "l" if side > 0.0 else "r"


# --- the eclipse realm -----------------------------------------------------------------------

## ทหารกระดูกคราส: a little bone soldier, a kettle helm with a sun crest, a sabre and a round shield.
func eclipse_minion(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("e8c8ff")
	var cloth := Color("c0367e")
	var cloth_low := Color("74205e")
	var steel := Color("7468b4")
	var steel_low := Color("41367c")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.16, 0.4, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.03, 0), hip + Vector3(side * 0.01, -0.3, 0.01)], [Vector2(0.066, 0.066)], [BONE, BONE_LOW], 8)
		s.ball(hip + Vector3(side * 0.005, -0.13, 0.02), Vector3(0.088, 0.08, 0.088), BONE, BONE_LOW, 9, 5)
		s.gloss(0.4)
		s.ball(hip + Vector3(side * 0.02, -0.31, 0.06), Vector3(0.135, 0.095, 0.19), steel, steel_low, 10, 6)
		s.ring(hip + Vector3(side * 0.012, -0.235, 0.01), Vector3.UP, 0.1, 0.032, GOLD, GOLD_LOW, 10, 4)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	# The ribs over the dark inside, a spine, a tabard.
	s.ball(Vector3(0, 0.72, -0.01), Vector3(0.24, 0.24, 0.18), Color("4a2c66"), Color("2e1a48"), 12, 7)
	for i in 3:
		var y := 0.83 - 0.09 * float(i)
		s.ring(Vector3(0, y, 0), Vector3(0, 1, 0.16), [0.225, 0.255, 0.235][i], 0.036, BONE, BONE_LOW, 15, 5, 0.8)
	s.ball(Vector3(0, 0.76, 0.2), Vector3(0.045, 0.13, 0.03), BONE, BONE_LOW, 7, 5)
	_robe(s, [[0.58, 0.2, 0.17, 0, 0.0, 0.0, cloth], [0.5, 0.25, 0.21, 0, 0.02, 0.0, cloth], [0.36, 0.31, 0.27, 0, 0.06, 0.02, cloth.lerp(cloth_low, 0.5)], [0.25, 0.35, 0.31, 0, 0.09, 0.08, cloth_low]], 24, 6)
	s.ring(Vector3(0, 0.55, 0), Vector3.UP, 0.225, 0.04, GOLD, GOLD_LOW, 15, 5, 0.86)
	_badge(s, Vector3(0, 0.55, 0), Vector3(0.27, 0.2, 0.24), 0, 0, 0.42)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.3, 0.88, 0)
		var wrist := sh + Vector3(side * 0.15, -0.3, 0.1)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.08, 0.02, 0), sh + Vector3(side * 0.07, -0.14, 0.02), wrist], [Vector2(0.06, 0.06)], [BONE, BONE, BONE_LOW], 8, Vector3.BACK)
		s.ball(sh + Vector3(side * 0.075, -0.15, 0.02), Vector3(0.075, 0.075, 0.075), BONE, BONE_LOW, 7, 5)
		s.gloss(0.45)
		s.ball(sh + Vector3(side * 0.03, 0.03, 0), Vector3(0.15, 0.115, 0.15), steel.lightened(0.12), steel_low, 10, 6)
		s.ring(sh + Vector3(side * 0.035, -0.015, 0), Vector3(side * 0.25, 1, 0), 0.142, 0.022, GOLD, GOLD_LOW, 12, 4)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(0, -0.04, 0.02), Vector3(0.085, 0.08, 0.09), BONE, BONE_LOW, 9, 6)
		if side < 0.0:
			var up := Vector3(-0.12, 0.62, 0.78).normalized()
			var at := wrist + Vector3(0, -0.04, 0.05)
			s.limb([at - up * 0.12, at + up * 0.08], [Vector2(0.032, 0.032)], [Color("5a2c50")], 7)
			s.gloss(0.5)
			s.ball(at + up * 0.1, Vector3(0.1, 0.035, 0.075), GOLD, GOLD_LOW, 10, 5, Basis(Vector3.RIGHT, up, Vector3.RIGHT.cross(up)))
			_blade(s, at + up * 0.1, up, Vector3(1, 0.25, 0.5).normalized(), 0.74, 0.085, 0.026, Color("8e8ac8"), Color("cfe2f6"), Vector3(0, 0.22, -0.24), 0.5, 7)
			s.gloss(0.0)
		else:
			var c := wrist + Vector3(0.1, 0.0, 0.1)
			var turn := Basis(Vector3.UP, 0.62)
			s.gloss(0.45)
			s.ball(c, Vector3(0.27, 0.27, 0.06), steel.lightened(0.06), steel_low, 15, 4, turn)
			s.ring(c + turn.z * 0.0, turn.z, 0.26, 0.036, GOLD, GOLD_LOW, 19, 5)
			s.gloss(0.0)
			s.paint(T.UNLIT)
			s.plate(T.star(8, 0.19, 0.115), Transform3D(turn, c + turn.z * 0.055), 0.02, CORONA_TIP, CORONA, CORONA)
			s.paint(T.LIT, 0.5)
			s.ball(c + turn.z * 0.06, Vector3(0.095, 0.095, 0.035), Color("3c2260"), DISC, 12, 5, turn)
			s.gloss(0.0)
	# The skull.
	s.bone("head", "chest", Vector3(0, 1.0, 0.02))
	var c := Vector3(0, 1.3, 0.03)
	var r := Vector3(0.44, 0.39, 0.4)
	s.bone("jaw", "head", Vector3(0, 1.12, 0.05))
	s.ball(Vector3(0, 1.035, 0.13), Vector3(0.25, 0.115, 0.22), BONE, BONE_LOW, 14, 7)
	s.bone("head")
	s.ball(c, r, BONE.lightened(0.05), BONE_LOW.lightened(0.12), 19, 9)
	s.ball(Vector3(0, 1.11, 0.17), Vector3(0.29, 0.13, 0.22), BONE, BONE_LOW.lightened(0.08), 15, 7)
	s.paint(T.UNLIT)
	for i in 4:
		s.ball(Vector3((float(i) - 1.5) * 0.085, 1.035, 0.355 - absf(float(i) - 1.5) * 0.028), Vector3(0.034, 0.045, 0.016), Color("efe6f0"), Color("cfc0dc"), 7, 5)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 27, -5, T.circle(0.36, 0.38, 18), Color("52306e"), Color("35194e"), 0.004, 2)
		s.ball(Vector3(side * 0.024, 1.165, 0.4), Vector3(0.018, 0.03, 0.012), Color("4a2a62"), Color("35194e"), 6, 5)
	s.paint(T.LIT)
	s.eyes("head", c, r, 27, -5, 0.128, Color("a01468"), Color("ff6cc0"))
	# The kettle helm: bowl, brim, a corona of gold in front and a brush of magenta.
	s.gloss(0.5)
	var bowl := []
	for k: Array in [[1.44, 0.53, 0.5], [1.475, 0.56, 0.53], [1.5, 0.45, 0.42], [1.58, 0.425, 0.395], [1.67, 0.35, 0.325], [1.735, 0.24, 0.22], [1.765, 0.12, 0.11], [1.775, 0.01, 0.01]]:
		bowl.append({"c": Vector3(0, k[0], 0.0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": steel_low.lerp(steel.lightened(0.12), (float(k[0]) - 1.42) / 0.34)})
	s.loft(bowl, 22)
	s.ring(Vector3(0, 1.455, 0), Vector3.UP, 0.545, 0.028, GOLD, GOLD_LOW, 21, 4, 0.945)
	_moon(s, Vector3(0, 1.66, 0.42), Vector3.RIGHT, Vector3.UP, 0.13, 0.036, 0.022, 110.0, GOLD, CORONA_TIP, 10, 6)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.68, 0.415), Vector3(0.05, 0.05, 0.03), Color("ff7cc8"), Color("e0409a"), 9, 5)
	s.paint(T.LIT, 0.0)
	s.bone("sway_plume", "head", Vector3(0, 1.74, 0))
	for i in 6:
		var t := float(i) / 5.0
		s.tuft(Vector3(0, 1.74 - t * t * 0.12, 0.1 - t * 0.36), Vector3(0, 1.0 - t * 0.7, 0.05 - t * 0.7), Vector3(0, 0.0, -0.3), 0.26, Vector2(0.075, 0.055), cloth, Color("ff8ac0"), Vector3.RIGHT, 4, 6)


## เงามีดราตรี: a shadow in a long-tipped hood, half its face a crescent mask, two moon knives.
func eclipse_rogue(s: T) -> void:
	s.rig = "biped"
	s.strike = "spin"
	s.rim = Color("b8a0ff")
	s.rim_amount = 0.5
	var hood := Color("7a50b4")
	var hood_low := Color("48307e")
	var suit := Color("51408a")
	var suit_low := Color("33265e")
	var scarf := Color("e8408c")
	var scarf_low := Color("98246c")
	var shade := Color("2c1c4c")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.15, 0.42, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.03, 0), hip + Vector3(side * 0.03, -0.15, 0.02), hip + Vector3(side * 0.03, -0.31, 0)], [Vector2(0.125, 0.125), Vector2(0.11, 0.11), Vector2(0.075, 0.075)], [suit, suit, suit_low], 10)
		for k in 3:
			s.ring(hip + Vector3(side * 0.03, -0.2 - 0.05 * float(k), 0.005), Vector3(0.1, 1, 0.1 * (1 - k)), 0.094 - 0.006 * float(k), 0.024, BONE, BONE_LOW, 11, 5)
		s.spike(hip + Vector3(side * 0.03, -0.35, 0.1), Vector3(0, 0.05, 1), Vector3(0, 0.5, 0), 0.2, 0.075, scarf, scarf.lightened(0.2), 4, 8)
		s.ball(hip + Vector3(side * 0.03, -0.345, 0.05), Vector3(0.105, 0.075, 0.15), scarf, scarf_low, 11, 7)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	s.ball(Vector3(0, 0.66, 0), Vector3(0.25, 0.28, 0.21), suit, suit_low, 15, 10)
	s.ring(Vector3(0, 0.53, 0), Vector3(0.12, 1, 0), 0.24, 0.042, scarf, scarf_low, 17, 6, 0.86)
	s.ball(Vector3(0.1, 0.52, 0.2), Vector3(0.06, 0.055, 0.045), GOLD, GOLD_LOW, 10, 6)
	s.tuft(Vector3(0.13, 0.51, 0.2), Vector3(0.35, -1, 0.25), Vector3(0.1, 0, 0.1), 0.24, Vector2(0.055, 0.02), scarf, scarf_low, Vector3.BACK, 4, 6)
	s.tuft(Vector3(0.08, 0.51, 0.2), Vector3(-0.05, -1, 0.3), Vector3(0, 0, 0.1), 0.2, Vector2(0.05, 0.02), scarf, scarf_low, Vector3.BACK, 4, 6)
	# The capelet.
	_robe(s, [[1.0, 0.14, 0.13, 0, 0, 0, hood], [0.94, 0.27, 0.23, 0, 0.01, 0, hood], [0.84, 0.36, 0.29, -0.01, 0.03, 0.0, hood.lerp(hood_low, 0.4)], [0.72, 0.41, 0.33, -0.02, 0.07, 0.08, hood_low]], 24, 7, PI * 0.5)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.27, 0.84, 0)
		var wrist := sh + Vector3(side * 0.2, -0.28, 0.12)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.12, -0.13, 0.03), wrist], [Vector2(0.09, 0.09), Vector2(0.085, 0.085), Vector2(0.07, 0.07)], [suit, suit, suit_low], 10, Vector3.BACK)
		for k in 2:
			s.ring(sh.lerp(wrist, 0.66 + 0.2 * float(k)) + Vector3(side * 0.02, 0, 0), Vector3(side * 0.3, -1, 0.3), 0.08, 0.025, BONE, BONE_LOW, 11, 5)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.045, 0.03), Vector3(0.09, 0.085, 0.095), scarf, scarf_low, 10, 7)
		# A crescent knife, its horns forward.
		var at := wrist + Vector3(side * 0.03, -0.05, 0.06)
		s.gloss(0.6)
		var fore := Vector3(side * 0.35, 0.25, 1).normalized()
		var flat := Vector3(side, 0.1, 0) - fore * Vector3(side, 0.1, 0).dot(fore)
		flat = flat.normalized()
		var tall := flat.cross(fore).normalized()
		if tall.y < 0.0:
			tall = -tall
		s.limb([at - tall * 0.11, at + tall * 0.11], [Vector2(0.03, 0.03)], [GOLD, GOLD_LOW], 7)
		_moon(s, at + fore * -0.02, tall, -fore, 0.29, 0.075, 0.024, 130.0, Color("7fc8e8"), Color("e4fbff"), 14, 4)
		s.gloss(0.0)
	# The scarf round the neck, its two long ends flying behind.
	s.ring(Vector3(0, 0.985, 0.02), Vector3(0, 1, 0.12), 0.21, 0.085, scarf, scarf_low, 19, 8)
	s.bone("sway_scarf", "chest", Vector3(0, 0.98, -0.2))
	for k: Array in [[0.16, 0.66, 0.02], [-0.06, 0.5, -0.02]]:
		var rows := []
		for i in 6:
			var t := float(i) / 5.0
			var p := Vector3(k[0] * (0.5 + t * 1.6), 0.98 - 0.12 * t - 0.16 * t * t + 0.05 * sin(t * 5.0), -0.16 - float(k[1]) * t)
			rows.append([p + Vector3(0, 0.055 + 0.03 * t, 0.0), p + Vector3(0.02, 0, 0), p - Vector3(0, 0.055 + 0.04 * t, 0.0)])
		_cloth(s, rows, Vector3(-3, 1, -0.5), 0.03, scarf, scarf_low, scarf_low, Color("ff9ac8"))
	# The hood: its tip curls back; the face within is night, half of it a bone moon.
	s.bone("head", "chest", Vector3(0, 1.0, 0.02))
	var c := Vector3(0, 1.32, 0.03)
	var r := Vector3(0.44, 0.4, 0.4)
	s.ball(c, r, hood.lightened(0.05), hood_low, 23, 12)
	var face := T.circle(1.02, 0.82, 26)
	s.patch(c, r, 0, -7, face, shade.lightened(0.05), shade, 0.012, 4)
	var rim_path := PackedVector2Array()
	for i in 27:
		rim_path.append(Vector2(cos(TAU * i / 26.0) * 1.05, sin(TAU * i / 26.0) * 0.85))
	s.line_on(c, r, 0, -7, rim_path, 0.05, hood.lightened(0.16), false)
	var half := PackedVector2Array()
	for i in 13:
		var a := PI * (0.5 + float(i) / 12.0)
		half.append(Vector2(cos(a) * 0.97, sin(a) * 0.77))
	for i in range(1, 8):
		var a := PI * (1.5 - float(i) / 8.0)
		half.append(Vector2(cos(a) * 0.12, sin(a) * 0.77))
	s.patch(c, r, 0, -7, half, BONE.lightened(0.08), BONE_LOW.lightened(0.15), 0.03, 4)
	s.eyes("head", c, r * 1.03, 26, -5, 0.14, Color("1878a8"), Color("6cf4ff"))
	s.paint(T.UNLIT)
	s.patch(c, r, -29, -31, PackedVector2Array([Vector2(-0.06, 0.1), Vector2(0.06, 0.1), Vector2(0.0, -0.13)]), scarf, scarf, 0.036, 1)
	s.patch(c, r, -26, 19, T.star(4, 0.14, 0.05), scarf, scarf, 0.036, 1)
	for side: float in [-1.0, 1.0]:
		var brow := PackedVector2Array([Vector2(-0.24, 0.1), Vector2(0.0, 0.05), Vector2(0.2, -0.09), Vector2(0.02, 0.12), Vector2(-0.2, 0.2)])
		if side > 0.0:
			for i in brow.size():
				brow[i].x *= -1.0
		s.patch(c, r, side * 25, 15, brow, hood_low if side < 0.0 else BONE, hood_low if side < 0.0 else BONE_LOW, 0.05, 1)
	s.paint(T.LIT)
	s.bone("sway_tip", "head", c + Vector3(0, 0.3, -0.12))
	s.limb([c + Vector3(0, 0.26, -0.08), c + Vector3(0.02, 0.42, -0.2), c + Vector3(0.06, 0.47, -0.38), c + Vector3(0.1, 0.4, -0.54), c + Vector3(0.12, 0.28, -0.62)], [Vector2(0.26, 0.26), Vector2(0.17, 0.17), Vector2(0.115, 0.115), Vector2(0.07, 0.07), Vector2(0.03, 0.03)], [hood.lightened(0.05), hood.lightened(0.05), hood, hood, hood_low], 12)
	s.gloss(0.5)
	_moon(s, c + Vector3(0.12, 0.14, -0.63), Vector3.BACK, Vector3(0.0, 0.3, 1).normalized() * 0.0 + Vector3.UP, 0.1, 0.034, 0.026, 110.0, GOLD, CORONA_TIP, 10, 6)
	s.gloss(0.0)


## จอมเวทจันทร์ดับ: its head is the dark of the moon, one bright edge left, moons turning round it.
func eclipse_mage(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("c8b0ff")
	s.rim_amount = 0.45
	var robe := Color("6c4ec0")
	var robe_low := Color("3f2a86")
	var lining := Color("c83c90")
	var night := Color("4a3a92")
	var night_low := Color("2a1f60")
	var moon := Color("f0dca0")
	var moon_low := Color("c89a58")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.16, 0.36, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip, hip + Vector3(0, -0.24, 0)], [Vector2(0.09, 0.09)], [night, night_low], 8)
		s.ball(hip + Vector3(side * 0.01, -0.28, 0.12), Vector3(0.12, 0.085, 0.2), lining, lining.darkened(0.35), 10, 6)
		s.spike(hip + Vector3(side * 0.01, -0.27, 0.27), Vector3(0, 0.3, 1), Vector3(0, 0.8, -0.3), 0.13, 0.055, lining, moon, 4, 7)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	var skin := s.tris()
	_robe(s, [[0.98, 0.14, 0.14, 0, 0, 0, robe.lightened(0.08)], [0.9, 0.25, 0.21, 0, 0, 0, robe.lightened(0.05)], [0.74, 0.31, 0.27, 0, 0.0, 0, robe], [0.56, 0.34, 0.3, 0, 0.01, 0, robe], [0.36, 0.42, 0.38, 0, 0.04, 0.0, robe.lerp(robe_low, 0.6)], [0.17, 0.51, 0.47, 0, 0.07, 0.04, robe_low]], 26, 8)
	_robe(s, [[0.215, 0.485, 0.445, 0, 0.065, 0.035, GOLD_LOW], [0.18, 0.52, 0.48, 0, 0.07, 0.04, GOLD], [0.13, 0.525, 0.485, 0, 0.07, 0.04, GOLD], [0.115, 0.49, 0.45, 0, 0.07, 0.04, GOLD_LOW]], 26, 8)
	s.cling(skin)
	s.paint(T.UNLIT)
	for k: Array in [[34, -22, 0.2], [-34, -26, 0.16], [-62, -10, 0.18], [66, -12, 0.14], [110, -20, 0.2], [-105, -24, 0.17], [165, -22, 0.2], [-150, -8, 0.15]]:
		s.patch(Vector3(0, 0.62, 0), Vector3(0.34, 0.34, 0.34), k[0], k[1], T.star(4, k[2], float(k[2]) * 0.34), moon, moon_low, 0.012, 2)
	s.paint(T.LIT)
	s.cling()
	s.ring(Vector3(0, 0.6, 0), Vector3.UP, 0.33, 0.04, GOLD, GOLD_LOW, 21, 5, 0.88)
	_badge(s, Vector3(0, 0.6, 0), Vector3(0.36, 0.3, 0.32), 0, 0, 0.36)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.27, 0.86, 0)
		var wrist := sh + Vector3(side * 0.24, -0.24, 0.16)
		s.bone("arm_" + _tag(side), "chest", sh)
		# A bell sleeve, magenta within.
		s.limb([sh + Vector3(-side * 0.05, 0.02, 0), sh + Vector3(side * 0.09, -0.08, 0.05), wrist + Vector3(-side * 0.03, 0.03, -0.02)], [Vector2(0.12, 0.12), Vector2(0.12, 0.12), Vector2(0.1, 0.1)], [robe.lightened(0.06), robe, robe], 12, Vector3.BACK)
		s.tube([sh + Vector3(side * 0.06, -0.06, 0.03), wrist, wrist + Vector3(side * 0.05, -0.05, 0.04), wrist + Vector3(side * 0.045, -0.045, 0.035)], [Vector2(0.115, 0.115), Vector2(0.165, 0.19), Vector2(0.18, 0.21), Vector2(0.14, 0.165)], [robe, robe_low, GOLD, lining], 14, Vector3.BACK)
		s.ball(wrist + Vector3(side * 0.035, -0.035, 0.03), Vector3(0.14, 0.05, 0.16), lining, lining.darkened(0.3), 10, 5, Basis(Vector3.BACK, side * 0.75))
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.07, -0.09, 0.07), Vector3(0.085, 0.08, 0.09), night.lightened(0.1), night_low, 9, 6)
		for k in 3:
			s.ball(wrist + Vector3(side * (0.09 + 0.02 * float(k)), -0.13 + 0.03 * absf(float(k) - 1.0), 0.09 + 0.05 * (float(k) - 1.0)), Vector3(0.032, 0.045, 0.032), night.lightened(0.1), night_low, 7, 5)
	# The tall collar behind the moon.
	var rows := []
	for i in 4:
		var t := float(i) / 3.0
		var row := []
		for j in 13:
			var a := deg_to_rad(-200.0 + 220.0 * float(j) / 12.0)
			var up := pow(sin(PI * float(j) / 12.0), 0.5)
			var R := 0.2 + 0.32 * t
			row.append(Vector3(cos(a) * R, 0.92 + (0.12 + 0.24 * up) * t + 0.06 * t * t, sin(a) * R * 0.95 + 0.03))
		rows.append(row)
	_cloth(s, rows, Vector3(0, 1.5, 0.3), 0.035, robe_low, robe, lining, GOLD)
	s.bone("head", "chest", Vector3(0, 1.0, 0.02))
	var c := Vector3(0, 1.38, 0.03)
	var r := Vector3(0.45, 0.44, 0.43)
	s.gloss(0.35)
	s.ball(c, r, night, night_low, 19, 10)
	var tip := Basis(Vector3.BACK, 0.32)
	_lune(s, c, r * 1.035, -140.0, -50.0, moon, moon_low, tip, 6, 13)
	s.gloss(0.0)
	for k: Array in [[-72, 12, 0.12], [-86, -20, 0.16], [-104, 14, 0.13], [-62, -28, 0.07]]:
		s.patch(c, r * 1.045, k[0], k[1], T.circle(k[2], float(k[2]) * 0.9, 12), moon_low.darkened(0.06), moon_low.lightened(0.1), 0.01, 2)
	for k: Array in [[30, 38, 0.1], [64, -16, 0.12], [78, 22, 0.15], [140, 10, 0.2], [-170, -20, 0.16]]:
		s.patch(c, r, k[0], k[1], T.circle(k[2], float(k[2]) * 0.9, 12), night_low, night.lightened(0.08), 0.008, 2)
	s.eyes("head", c, r, 25, 1, 0.135, Color("b8640c"), Color("ffd84c"))
	s.cheeks(c, r, 41, -17, 0.1, Color("c04c9c"))
	s.line_on(c, r, 0, -19, T.arc(0.12, 0.12), 0.016, moon)
	# A gold circlet with a star, a small hooked cap of night.
	s.gloss(0.5)
	s.ring(c + Vector3(0, 0.25, -0.02), Vector3(0, 1, -0.12), 0.375, 0.03, GOLD, GOLD_LOW, 22, 5, 0.96)
	s.paint(T.GLOW)
	s.plate(T.star(4, 0.12, 0.045), Transform3D(Basis(Vector3.RIGHT, -0.4), c + Vector3(0, 0.29, 0.375)), 0.03, CORONA_TIP, CORONA, CORONA, 0.03)
	s.paint(T.LIT, 0.0)
	s.bone("sway_cap", "head", c + Vector3(0, 0.34, -0.04))
	s.limb([c + Vector3(0, 0.27, -0.04), c + Vector3(0, 0.44, -0.09), c + Vector3(0.05, 0.62, -0.16), c + Vector3(0.14, 0.7, -0.28), c + Vector3(0.24, 0.66, -0.37)], [Vector2(0.33, 0.32), Vector2(0.25, 0.24), Vector2(0.15, 0.15), Vector2(0.09, 0.09), Vector2(0.035, 0.035)], [robe_low, robe, robe, robe.lightened(0.05), robe.lightened(0.1)], 14)
	s.paint(T.GLOW)
	s.ball(c + Vector3(0.27, 0.6, -0.4), Vector3(0.07, 0.07, 0.07), CORONA_TIP, CORONA, 9, 6)
	s.paint(T.LIT)
	# The phases of the moon, circling its waist.
	s.bone("spin_moons", "body", Vector3(0, 0.7, 0))
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.5
		var out := Vector3(cos(a), 0, sin(a))
		var p := Vector3(0, 0.72 + 0.05 * float(i % 2), 0) + out * 0.92
		s.gloss(0.3)
		s.ball(p, Vector3.ONE * 0.105, moon.lightened(0.1), moon_low, 10, 6)
		var shift: float = [0.02, 0.05, 0.08, 0.05][i]
		if i != 2:
			s.ball(p + Vector3(-out.z, 0.1, out.x) * shift, Vector3.ONE * (0.105 - shift * 0.12), night.lightened(0.05), night_low, 10, 6)
		s.gloss(0.0)


## อัศวินเกราะราตรี: a round knight in night-blue plate, the moon for a crest, moon on its shield.
func eclipse_warrior(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("b8d8ff")
	var steel := Color("4a5ab4")
	var steel_low := Color("282c74")
	var trim := Color("c4cfe6")
	var trim_low := Color("7c86b8")
	var dark := Color("2a2656")
	var cape := Color("b83a90")
	var cape_low := Color("6a1f70")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.19, 0.42, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.02, -0.2, 0)], [Vector2(0.14, 0.14), Vector2(0.125, 0.125)], [dark.lightened(0.1), dark], 10)
		s.gloss(0.5)
		s.tube([hip + Vector3(side * 0.02, -0.13, 0), hip + Vector3(side * 0.02, -0.17, 0), hip + Vector3(side * 0.025, -0.34, 0.01)], [Vector2(0.12, 0.12), Vector2(0.155, 0.155), Vector2(0.16, 0.16)], [steel_low, steel, steel_low], 12)
		s.ball(hip + Vector3(side * 0.02, -0.13, 0.11), Vector3(0.095, 0.09, 0.07), trim, trim_low, 8, 5)
		s.ball(hip + Vector3(side * 0.03, -0.33, 0.09), Vector3(0.155, 0.1, 0.22), steel, steel_low, 12, 7)
		s.ring(hip + Vector3(side * 0.025, -0.27, 0.01), Vector3.UP, 0.158, 0.026, trim, trim_low, 12, 4)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.46, 0))
	var cc := Vector3(0, 0.7, 0)
	var cr := Vector3(0.36, 0.33, 0.31)
	s.gloss(0.5)
	s.ball(cc, cr, steel.lightened(0.06), steel_low, 15, 8)
	s.gloss(0.0)
	# Plates of the skirt.
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		s.gloss(0.4)
		s.plate(PackedVector2Array([Vector2(-0.12, 0.0), Vector2(0.12, 0.0), Vector2(0.16, -0.2), Vector2(0.0, -0.28), Vector2(-0.16, -0.2)]), Transform3D(Basis(Vector3(-out.z, 0, out.x) * -1.0, Vector3(0, 0.95, 0) - out * 0.35, out + Vector3(0, 0.35, 0)).orthonormalized(), Vector3(out.x * 0.31, 0.55, out.z * 0.27)), 0.045, steel, steel_low, trim, 0.02)
	s.ring(Vector3(0, 0.54, 0), Vector3.UP, 0.325, 0.045, trim, trim_low, 17, 4, 0.86)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.54, 0.3), Vector3(0.06, 0.06, 0.035), Color("a8f4ff"), Color("38c4f0"), 8, 5)
	s.paint(T.LIT, 0.4)
	_moon(s, cc + Vector3(0, 0.07, 0.31), Vector3(1, 0, 0), Vector3(0, 1, -0.3).normalized(), 0.14, 0.04, 0.026, 100.0, trim, Color("e8f0ff"), 12, 6)
	s.gloss(0.0)
	# The cape.
	s.bone("sway_cape", "chest", Vector3(0, 0.96, -0.24))
	var rows := []
	for i in 6:
		var t := float(i) / 5.0
		var row := []
		for j in 11:
			var u := float(j) / 5.0 - 1.0
			var wide := 0.26 + 0.24 * t
			row.append(Vector3(u * wide, 0.97 - 0.84 * t + 0.05 * absf(cos(u * PI * 1.5)) * t, -0.33 - 0.24 * t + u * u * (0.2 - 0.06 * t) + 0.045 * cos(u * PI * 2.0) * t))
		rows.append(row)
	_cloth(s, rows, Vector3(0, 0.6, 1.0), 0.035, cape, cape_low, Color("e078c0"), trim)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.38, 0.88, 0)
		var wrist := sh + Vector3(side * 0.19, -0.32, 0.12)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.08, 0.02, 0), sh + Vector3(side * 0.09, -0.12, 0.02), wrist], [Vector2(0.11, 0.11), Vector2(0.105, 0.105), Vector2(0.1, 0.1)], [dark.lightened(0.1), dark.lightened(0.1), dark], 10, Vector3.BACK)
		s.gloss(0.5)
		s.tube([sh + Vector3(side * 0.11, -0.16, 0.04), sh + Vector3(side * 0.12, -0.19, 0.045), wrist + Vector3(0, 0.02, 0)], [Vector2(0.1, 0.1), Vector2(0.13, 0.13), Vector2(0.115, 0.115)], [trim_low, steel, steel_low], 12, Vector3.BACK)
		for k in 2:
			var p := sh + Vector3(side * (0.03 + 0.035 * float(k)), 0.06 - 0.085 * float(k), 0)
			s.ball(p, Vector3(0.19 - 0.015 * float(k), 0.12, 0.19 - 0.01 * float(k)), steel.lightened(0.14 - 0.08 * float(k)), steel_low, 10, 6, Basis(Vector3.BACK, -side * 0.35))
		s.ring(sh + Vector3(side * 0.035, 0.035, 0), Vector3(side * 0.35, 1, 0), 0.186, 0.024, trim, trim_low, 12, 4)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.06, 0.03), Vector3(0.115, 0.1, 0.12), steel, steel_low, 10, 7)
		if side < 0.0:
			var up := Vector3(-0.1, 0.7, 0.7).normalized()
			var at := wrist + Vector3(0, -0.06, 0.08)
			s.limb([at - up * 0.15, at + up * 0.1], [Vector2(0.036, 0.036)], [cape_low], 8)
			s.ball(at - up * 0.19, Vector3.ONE * 0.055, trim, trim_low, 8, 5)
			_moon(s, at + up * 0.27, Vector3.RIGHT, up, 0.17, 0.045, 0.034, 130.0, trim, Color("f0f4ff"), 12, 6)
			_blade(s, at + up * 0.1, up, Vector3(0.3, 0, 1).normalized().cross(up).cross(up) * -1.0, 1.0, 0.095, 0.03, Color("8fa4dc"), Color("d4e4f8"), Vector3.ZERO, 0.0, 6)
			s.paint(T.GLOW)
			_blade(s, at + up * 0.16, up, Vector3(0.3, 0, 1).normalized().cross(up).cross(up) * -1.0, 0.66, 0.026, 0.04, Color("48d4ff"), Color("b4f6ff"), Vector3.ZERO, 0.0, 3)
			s.paint(T.LIT)
		else:
			_shield(s, wrist + Vector3(0.12, 0.02, 0.14), Basis(Vector3.UP, 0.55), steel, steel_low, trim, trim_low)
		s.gloss(0.0)
	# The helm.
	s.bone("head", "chest", Vector3(0, 1.0, 0.02))
	var c := Vector3(0, 1.32, 0.03)
	var r := Vector3(0.42, 0.4, 0.4)
	s.gloss(0.55)
	s.ball(c, r, steel.lightened(0.12), steel_low, 18, 10)
	s.gloss(0.3)
	s.ring(c + Vector3(0, -0.31, 0), Vector3.UP, 0.29, 0.06, trim, trim_low, 17, 5, 0.96)
	s.gloss(0.0)
	var visor := PackedVector2Array()
	for i in 26:
		var a := TAU * float(i) / 26.0
		visor.append(Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.75) * 0.74, signf(sin(a)) * pow(absf(sin(a)), 0.8) * 0.36))
	s.patch(c, r, 0, -4, visor, Color("231c48"), Color("171232"), 0.01, 4)
	var frame := PackedVector2Array(visor)
	frame.append(visor[0])
	s.line_on(c, r, 0, -4, frame, 0.034, trim, false)
	s.eyes("head", c, r, 23, -4, 0.12, Color("1c70c0"), Color("74f0ff"), "angry", steel_low)
	s.gloss(0.4)
	s.tube([c + Vector3(0, 0.13, 0.4), c + Vector3(0, 0.3, 0.29), c + Vector3(0, 0.42, 0.05), c + Vector3(0, 0.36, -0.24), c + Vector3(0, 0.12, -0.41)], [Vector2(0.03, 0.045), Vector2(0.035, 0.05), Vector2(0.04, 0.055), Vector2(0.035, 0.05), Vector2(0.03, 0.045)], [trim, trim, trim, trim_low], 7)
	for i in 3:
		for side: float in [-1.0, 1.0]:
			var p := T.on_ball(c, r, side * (9.0 + 11.0 * float(i)), -35.0)
			s.paint(T.UNLIT)
			s.ball(p[0], Vector3(0.018, 0.034, 0.018), Color("171232"), Color("171232"), 6, 5)
	s.paint(T.LIT, 0.55)
	# The moon it is sworn to.
	_moon(s, c + Vector3(0, 0.56, 0.17), Vector3.RIGHT, Vector3(0, 1, -0.1).normalized(), 0.34, 0.085, 0.05, 120.0, Color("d8dcf0"), Color("f4f6ff"), 16, 7)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c + Vector3(0, 0.45, 0.26), Vector3(0.06, 0.06, 0.05), Color("b4f6ff"), Color("38c4f0"), 8, 6)
	s.paint(T.LIT)
	s.bone("sway_plume", "head", c + Vector3(0, 0.38, -0.12))
	for i in 5:
		var t := float(i) / 4.0
		s.tuft(c + Vector3(0, 0.4 - t * 0.1, -0.08 - t * 0.22), Vector3((float(i % 2) - 0.5) * 0.14, 0.5 - t * 0.5, -1), Vector3(0, -0.75, -0.1), 0.42 - 0.05 * t, Vector2(0.09, 0.07), cape, Color("ff8ccc"), Vector3.RIGHT, 5, 7)


func _shield(s: T, c: Vector3, turn: Basis, steel: Color, steel_low: Color, trim: Color, trim_low: Color) -> void:
	var out := PackedVector2Array([Vector2(0, 0.27), Vector2(-0.13, 0.25), Vector2(-0.24, 0.21), Vector2(-0.25, 0.04), Vector2(-0.2, -0.14), Vector2(-0.1, -0.29), Vector2(0, -0.39), Vector2(0.1, -0.29), Vector2(0.2, -0.14), Vector2(0.25, 0.04), Vector2(0.24, 0.21), Vector2(0.13, 0.25)])
	s.plate(out, Transform3D(turn, c), 0.05, trim, trim_low, trim, 0.02)
	var small := PackedVector2Array()
	for p in out:
		small.append(p * 0.84)
	s.plate(small, Transform3D(turn, c + turn.z * 0.02), 0.06, steel, steel_low, trim_low, 0.05)
	_moon(s, c + turn.z * 0.095 + turn.y * 0.02, turn.x, (turn.y * 0.8 - turn.x * 0.6).normalized(), 0.125, 0.045, 0.02, 95.0, trim.lightened(0.1), Color("f4f6ff"), 12, 6)
	s.paint(T.GLOW)
	s.plate(T.star(4, 0.07, 0.026), Transform3D(turn, c + turn.z * 0.1 + turn.y * 0.04 - turn.x * 0.03), 0.02, Color("d4fbff"), Color("58d8f8"), Color("58d8f8"), 0.01)
	s.paint(T.LIT, 0.5)


## วิญญาณกะโหลกคราส: a skull with eclipses for eyes and the black sun behind it, a rag of night below.
func eclipse_wraith(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffb8f0")
	s.rim_amount = 0.5
	var veil := Color("a83c9c")
	var veil_low := Color("5a2a92")
	var c := Vector3(0, 1.36, 0.06)
	var r := Vector3(0.47, 0.42, 0.42)
	# The trailing rag: a bell of cloth, a curling tail.
	s.bone("chest", "body", Vector3(0, 0.95, 0))
	_robe(s, [[1.12, 0.12, 0.12, 0, 0, 0, veil_low], [1.03, 0.3, 0.26, 0, 0.02, 0, veil.lightened(0.05)], [0.88, 0.36, 0.31, -0.01, 0.05, 0, veil], [0.7, 0.36, 0.32, -0.04, 0.1, 0.08, veil.lerp(veil_low, 0.4)], [0.52, 0.37, 0.33, -0.07, 0.16, 0.2, veil_low]], 28, 7)
	s.flex(["tail", "tail2", "tail3"], "chest", _curve([Vector3(0, 0.86, -0.02), Vector3(0, 0.62, -0.04), Vector3(0.03, 0.4, -0.02), Vector3(0.16, 0.2, 0.04), Vector3(0.38, 0.1, 0.08), Vector3(0.58, 0.2, 0.06), Vector3(0.62, 0.4, 0.02), Vector3(0.5, 0.46, 0.0)], 11), [Vector2(0.27, 0.27), Vector2(0.27, 0.27), Vector2(0.25, 0.25), Vector2(0.22, 0.22), Vector2(0.185, 0.185), Vector2(0.155, 0.155), Vector2(0.125, 0.125), Vector2(0.1, 0.1), Vector2(0.078, 0.078), Vector2(0.056, 0.056), Vector2(0.034, 0.034), Vector2(0.004, 0.004)], [veil_low, veil_low, veil_low, Color("5a34a0"), Color("5a44b8"), Color("4e5cc4"), Color("4878d0"), Color("4c90d8"), Color("58b8e8"), Color("7cd8f4"), Color("a0f0ff")], 11, Vector3.BACK)
	s.bone("chest")
	# A ruff of torn points and a pin.
	for i in 11:
		var a := TAU * float(i) / 11.0
		var out := Vector3(cos(a), 0, sin(a))
		_petal(s, Vector3(out.x * 0.17, 1.07, out.z * 0.15), out + Vector3(0, -0.3, 0), Vector3(0, -0.35, 0), Vector3(0, 1, 0) + out * 0.4, 0.34, 0.1, veil.lightened(0.15), Color("ff90d0"), 0.2, 4, 6)
	s.gloss(0.5)
	s.ball(Vector3(0, 0.93, 0.35), Vector3(0.085, 0.085, 0.045), GOLD, GOLD_LOW, 12, 7)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.93, 0.385), Vector3(0.05, 0.05, 0.03), Color("d0fbff"), Color("48d0f8"), 10, 6)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.3, 0.92, 0.04)
		var wrist := sh + Vector3(side * 0.24, -0.04, 0.2)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.tube([sh + Vector3(-side * 0.1, 0, 0), sh + Vector3(side * 0.08, -0.02, 0.06), wrist, wrist + Vector3(side * 0.04, 0.0, 0.03)], [Vector2(0.1, 0.1), Vector2(0.1, 0.1), Vector2(0.14, 0.13), Vector2(0.09, 0.09)], [veil, veil, Color("ff90d0"), veil_low], 10, Vector3.UP)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.05, -0.01, 0.05), Vector3(0.085, 0.06, 0.085), BONE, BONE_LOW, 10, 6)
		for k in 4:
			var f := (float(k) - 1.2) * 0.5
			var dir := Vector3(side * (0.45 + f * 0.7), -0.15, 1.0 - absf(f) * 0.4)
			s.limb([wrist + Vector3(side * 0.05, -0.01, 0.06) + dir.normalized() * 0.06, wrist + Vector3(side * 0.05, -0.01, 0.06) + dir.normalized() * 0.15, wrist + Vector3(side * 0.05, -0.06, 0.06) + dir.normalized() * 0.21], [Vector2(0.03, 0.03), Vector2(0.027, 0.027), Vector2(0.018, 0.018)], [BONE, BONE, BONE_LOW], 6, Vector3.UP)
	# The skull.
	s.bone("head", "chest", Vector3(0, 1.08, 0.0))
	s.bone("jaw", "head", Vector3(0, 1.17, 0.05))
	s.ball(Vector3(0, 1.055, 0.17), Vector3(0.25, 0.1, 0.24), BONE, BONE_LOW, 16, 7)
	s.paint(T.UNLIT)
	for i in 5:
		s.ball(Vector3((float(i) - 2.0) * 0.08, 1.115, 0.385 - absf(float(i) - 2.0) * 0.03), Vector3(0.03, 0.045, 0.02), Color("f2eaf4"), Color("cfc0dc"), 7, 5)
	s.ball(Vector3(0, 1.12, 0.2), Vector3(0.22, 0.05, 0.19), Color("5a1c5c"), Color("5a1c5c"), 12, 5)
	s.paint(T.LIT)
	s.bone("head")
	s.ball(c, r, BONE.lightened(0.05), BONE_LOW.lightened(0.15), 24, 13)
	s.ball(Vector3(0, 1.19, 0.22), Vector3(0.3, 0.12, 0.23), BONE.lightened(0.02), BONE_LOW.lightened(0.12), 18, 8)
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * 0.33, -0.2, 0.17), Vector3(0.1, 0.07, 0.12), BONE.lightened(0.04), BONE_LOW.lightened(0.15), 10, 6)
	s.paint(T.UNLIT)
	for i in 4:
		s.ball(Vector3((float(i) - 1.5) * 0.085, 1.115, 0.43 - absf(float(i) - 1.5) * 0.025), Vector3(0.036, 0.05, 0.02), Color("f2eaf4"), Color("d8cce2"), 7, 5)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 27, -1, T.circle(0.46, 0.5, 20), Color("5a2c78"), Color("3a1a58"), 0.022, 2)
		s.ball(Vector3(side * 0.027, 1.24, 0.462), Vector3(0.019, 0.036, 0.012), Color("4a2462"), Color("33164e"), 6, 5)
	s.paint(T.LIT)
	s.eyes("head", c, r * 1.035, 27, -1, 0.14, Color("157898"), Color("70f4ff"), "cute", BONE, 0.9)
	s.line_on(c, r, 14, 38, PackedVector2Array([Vector2(0.0, 0.3), Vector2(0.06, 0.16), Vector2(-0.03, 0.06), Vector2(0.05, -0.08)]), 0.016, Color("6a4886"))
	# The eclipse behind.
	_black_sun(s, c + Vector3(0, 0.12, -0.4), 0.62, 14, 0.3, 0.15, 0.045)


## ผู้เก็บเกี่ยวแสงดาว: the reaper of starlight, a deep hood over a bone mask, a crescent scythe, a caught star in a lantern.
func eclipse_reaper(s: T) -> void:
	s.rig = "float"
	s.strike = "smash"
	s.rim = Color("a8c8ff")
	s.rim_amount = 0.5
	var robe := Color("3f4fa8")
	var robe_low := Color("2a2468")
	var lining := Color("b03a98")
	var star := Color("ffe79a")
	var light := Color("a4f2ff")
	s.bone("chest", "body", Vector3(0, 0.7, 0))
	var skin := s.tris()
	_robe(s, [[1.3, 0.14, 0.14, 0, 0, 0, robe], [1.2, 0.3, 0.25, 0, 0, 0, robe.lightened(0.05)], [1.0, 0.36, 0.31, 0, 0.0, 0, robe], [0.76, 0.35, 0.31, 0, 0.02, 0, robe], [0.5, 0.44, 0.4, -0.02, 0.06, 0.0, robe.lerp(robe_low, 0.5)], [0.3, 0.53, 0.49, -0.04, 0.1, 0.06, robe_low], [0.17, 0.59, 0.55, -0.06, 0.13, 0.17, Color("8a3aa8")]], 32, 8, PI * 0.5)
	s.cling(skin)
	s.paint(T.GLOW)
	for k: Array in [[18, -34, 0.13], [-28, -20, 0.1], [-52, -38, 0.14], [52, -22, 0.1], [84, -40, 0.13], [-92, -22, 0.11], [130, -32, 0.14], [-140, -38, 0.12], [172, -14, 0.13], [-168, 4, 0.09], [-10, -44, 0.08]]:
		s.patch(Vector3(0, 0.85, 0), Vector3(0.4, 0.4, 0.4), k[0], k[1], T.star(4, k[2], float(k[2]) * 0.36), star, star, 0.012, 1)
	s.paint(T.LIT, 0.4)
	s.cling()
	s.ring(Vector3(0, 0.79, 0), Vector3(0, 1, 0.05), 0.35, 0.04, GOLD, GOLD_LOW, 22, 4, 0.88)
	_moon(s, Vector3(0, 0.76, 0.34), Vector3.RIGHT, Vector3.UP, 0.1, 0.034, 0.024, 100.0, GOLD, CORONA_TIP, 10, 6)
	s.gloss(0.0)
	# A mantle of dark feathers tipped with light.
	for row in 2:
		for i in 13:
			var a := TAU * (float(i) + 0.5 * float(row)) / 13.0
			var out := Vector3(cos(a), 0, sin(a) * 0.86)
			_petal(s, Vector3(0, 1.27 + 0.03 * float(row), 0) + out * (0.24 - 0.06 * float(row)), out + Vector3(0, -0.75 + 0.3 * float(row), 0), Vector3(0, -0.35, 0), Vector3(0, 0.8, 0) + out, 0.36 - 0.07 * float(row), 0.095, robe.lightened(0.08 * float(row)), Color("84a4f0") if row == 0 else Color("f0c860"), 0.22, 4, 6)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.32, 1.12, 0.02)
		var wrist := sh + Vector3(side * 0.26, -0.22, 0.24)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.06, 0.02, 0), sh + Vector3(side * 0.12, -0.08, 0.07), wrist], [Vector2(0.12, 0.12), Vector2(0.115, 0.115), Vector2(0.08, 0.08)], [robe, robe, robe_low], 10, Vector3.BACK)
		# A long torn sleeve.
		s.tube([sh + Vector3(side * 0.07, -0.05, 0.04), wrist + Vector3(-side * 0.05, 0.0, -0.05), wrist + Vector3(-side * 0.01, -0.03, 0.01), wrist + Vector3(-side * 0.02, -0.02, -0.01)], [Vector2(0.115, 0.115), Vector2(0.15, 0.19), Vector2(0.165, 0.23), Vector2(0.12, 0.18)], [robe, robe, Color("8a3aa8"), lining], 12, Vector3.RIGHT)
		for k in 3:
			s.tuft(wrist + Vector3(-side * (0.06 + 0.04 * float(k)), -0.13 - 0.02 * float(k), -0.02 - 0.05 * float(k)), Vector3(0, -1, -0.1), Vector3(0, 0, -0.2), 0.24 - 0.05 * float(k), Vector2(0.055, 0.03), Color("8a3aa8"), lining, Vector3.BACK, 4, 5)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		var palm := wrist + Vector3(side * 0.05, -0.04, 0.07)
		s.ball(palm, Vector3(0.085, 0.08, 0.085), BONE, BONE_LOW, 9, 6)
		if side < 0.0:
			_scythe(s, palm + Vector3(0, 0, 0.05), light)
		else:
			_lantern(s, palm + Vector3(0.02, -0.06, 0.05), star)
		for k in 4:
			var y := 0.05 - 0.035 * float(k)
			s.limb([palm + Vector3(side * 0.06, y, 0.02), palm + Vector3(side * 0.05, y, 0.11), palm + Vector3(-side * 0.04, y, 0.115)], [Vector2(0.026, 0.026), Vector2(0.026, 0.026), Vector2(0.018, 0.018)], [BONE, BONE, BONE_LOW], 6, Vector3.UP)
	# The hood and the mask.
	s.bone("head", "chest", Vector3(0, 1.3, 0.02))
	var c := Vector3(0, 1.66, 0.04)
	var r := Vector3(0.45, 0.43, 0.42)
	s.ball(c, r, robe.lightened(0.08), robe_low, 23, 12)
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -8, T.circle(0.98, 0.94, 28), Color("241a50"), Color("1a1140"), 0.01, 4)
	s.paint(T.LIT)
	var edge := []
	var wide := []
	for i in 27:
		var a := TAU * float(i) / 26.0 + PI * 0.5
		var at: Array = s._on(c, r, 0, -8, Vector2(cos(a) * 1.0, sin(a) * 0.97), 0.02)
		edge.append((at[0] as Vector3) + Vector3(0, 0, 0.07 * maxf(sin(a), 0.0)))
		wide.append(Vector2(0.06, 0.06))
	s.tube(edge, wide, [robe.lightened(0.16)], 7, Vector3.BACK)
	var mc := c + Vector3(0, -0.06, 0.1)
	var mr := Vector3(0.315, 0.33, 0.345)
	s.ball(mc, mr, BONE.lightened(0.1), BONE_LOW.lightened(0.18), 20, 11)
	s.ball(mc + Vector3(0, -0.25, 0.12), Vector3(0.17, 0.13, 0.2), BONE.lightened(0.02), BONE_LOW.lightened(0.1), 13, 6)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(mc, mr, side * 28, 2, T.circle(0.44, 0.46, 18), Color("35206a"), Color("201248"), 0.005, 2)
		s.ball(mc + Vector3(side * 0.02, -0.12, 0.33), Vector3(0.014, 0.03, 0.014), Color("35206a"), Color("201248"), 6, 5)
		s.patch(mc, mr, side * 35, -34, PackedVector2Array([Vector2(-0.05, 0.16), Vector2(0.05, 0.16), Vector2(0.0, -0.2)]), Color("6a3ac0"), Color("6a3ac0"), 0.012, 2)
	for i in 5:
		s.ball(mc + Vector3((float(i) - 2.0) * 0.05, -0.235, 0.322 - absf(float(i) - 2.0) * 0.012), Vector3(0.007, 0.05, 0.012), Color("5a3a7a"), Color("5a3a7a"), 5, 4)
	s.paint(T.LIT)
	s.eyes("head", mc, mr, 28, 2, 0.112, Color("b06a10"), Color("ffe060"), "angry", BONE_LOW.lightened(0.3))
	s.paint(T.GLOW)
	s.plate(T.star(5, 0.115, 0.05), Transform3D(Basis(Vector3.RIGHT, -0.25), c + Vector3(0, 0.36, 0.42)), 0.03, CORONA_TIP, CORONA, CORONA, 0.03)
	s.paint(T.LIT)
	s.bone("sway_hood", "head", c + Vector3(0, 0.3, -0.14))
	s.limb([c + Vector3(0, 0.2, -0.08), c + Vector3(0, 0.4, -0.22), c + Vector3(0, 0.46, -0.42), c + Vector3(0, 0.38, -0.6), c + Vector3(0, 0.24, -0.7)], [Vector2(0.3, 0.3), Vector2(0.19, 0.19), Vector2(0.12, 0.12), Vector2(0.07, 0.07), Vector2(0.03, 0.03)], [robe.lightened(0.08), robe.lightened(0.05), robe, robe, robe_low], 12)
	# Stars already reaped, following it.
	s.bone("spin_stars", "body", Vector3(0, 0.9, 0))
	s.paint(T.GLOW)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		s.plate(T.star(5, 0.085 + 0.03 * float(i % 2), 0.036 + 0.013 * float(i % 2)), Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(0, 0.55 + 0.13 * float(i * 2 % 5), 0) + out * 0.92), 0.03, light if i % 2 == 0 else CORONA_TIP, light.darkened(0.2) if i % 2 == 0 else CORONA, CORONA, 0.035)
	s.paint(T.LIT)


func _scythe(s: T, at: Vector3, light: Color) -> void:
	var up := Vector3(-0.1, 0.95, 0.16).normalized()
	var wood := Color("6a3a78")
	s.limb([at - up * 0.82, at - up * 0.3 + Vector3(0, 0, 0.02), at + up * 0.4 + Vector3(0, 0, 0.02), at + up * 1.22], [Vector2(0.034, 0.034), Vector2(0.036, 0.036), Vector2(0.036, 0.036), Vector2(0.04, 0.04)], [wood.darkened(0.2), wood, wood, wood.lightened(0.1)], 8)
	s.gloss(0.6)
	for h: float in [-0.76, 0.3, 1.0]:
		s.limb([at + up * h, at + up * (h + 0.07)], [Vector2(0.05, 0.05)], [GOLD, GOLD_LOW], 8)
	var head := at + up * 1.2
	var out := Vector3(-0.86, 0.0, 0.5).normalized()
	var flat := out.cross(up).normalized()
	# The blade: a great crescent sprung from the pole's head.
	var path := []
	var glow := []
	var radii := []
	var thin := []
	var tones := []
	for i in 10:
		var h := float(i) / 9.0
		var p := head + out * (sin(h * 1.75) * 0.92 - 0.16 * (1.0 - h)) + up * (0.12 * sin(h * PI) - 0.62 * h * h)
		var w := 0.15 * pow(1.0 - h, 0.62) + 0.004
		path.append(p)
		radii.append(Vector2(w, 0.03 * (1.0 - h) + 0.004))
		tones.append(Color("7c8ce0").lerp(Color("e2f4ff"), h))
		if i < 9:
			glow.append(p - up * w * 0.1)
			thin.append(Vector2(w * 0.24, 0.045 * (1.0 - h) + 0.006))
	s.tube(path, radii, tones, 6, flat)
	s.paint(T.GLOW, 0.0)
	s.tube(glow, thin, [light, Color("e8fdff")], 5, flat)
	s.paint(T.LIT, 0.6)
	_moon(s, head - out * 0.14 + up * 0.02, up, -out, 0.17, 0.05, 0.035, 130.0, GOLD, CORONA_TIP, 10, 6)
	s.paint(T.GLOW, 0.0)
	s.plate(T.star(5, 0.13, 0.056), Transform3D(Basis(up.cross(flat).normalized(), up, flat), head), 0.09, CORONA_TIP, CORONA, CORONA, 0.03)
	s.paint(T.LIT)


func _lantern(s: T, at: Vector3, star: Color) -> void:
	s.gloss(0.5)
	s.ring(at + Vector3(0, -0.05, 0), Vector3.RIGHT, 0.06, 0.014, GOLD, GOLD_LOW, 12, 5)
	s.spike(at + Vector3(0, -0.2, 0), Vector3.UP, Vector3.ZERO, 0.12, 0.13, GOLD, GOLD_LOW, 2, 8)
	s.ball(at + Vector3(0, -0.47, 0), Vector3(0.125, 0.04, 0.125), GOLD, GOLD_LOW, 10, 5)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tube([at + Vector3(0, -0.2, 0) + out * 0.1, at + Vector3(0, -0.33, 0) + out * 0.145, at + Vector3(0, -0.47, 0) + out * 0.105], [Vector2(0.012, 0.012)], [GOLD], 5, Vector3(-out.z, 0, out.x))
	s.paint(T.GLOW, 0.0)
	s.plate(T.star(5, 0.115, 0.055), Transform3D(Basis(), at + Vector3(0, -0.335, 0)), 0.05, Color("fffbe0"), star, star, 0.05)
	s.paint(T.LIT)


## ขุนพลเกราะคราส: the black sun's general, all shoulders and horns, a corona burning in its chest.
func eclipse_dreadknight(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ffb0c8")
	s.rim_amount = 0.5
	var plate := Color("5c5672")
	var plate_low := Color("2e2842")
	var dark := Color("2a1a34")
	var fire := Color("ff4c8c")
	var fire_tip := Color("ffc0d0")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.27, 0.5, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.06, 0), hip + Vector3(side * 0.04, -0.22, 0)], [Vector2(0.18, 0.18)], [dark.lightened(0.12), dark], 10)
		s.gloss(0.45)
		s.tube([hip + Vector3(side * 0.03, -0.12, 0), hip + Vector3(side * 0.04, -0.17, 0), hip + Vector3(side * 0.05, -0.41, 0.01)], [Vector2(0.15, 0.15), Vector2(0.2, 0.2), Vector2(0.215, 0.215)], [plate_low, plate, plate_low], 12)
		s.ball(hip + Vector3(side * 0.055, -0.4, 0.11), Vector3(0.2, 0.12, 0.27), plate, plate_low, 12, 6)
		s.ring(hip + Vector3(side * 0.045, -0.32, 0.01), Vector3.UP, 0.212, 0.03, GOLD, GOLD_LOW, 12, 4)
		s.spike(hip + Vector3(side * 0.05, -0.12, 0.17), Vector3(side * 0.1, 0.8, 0.6), Vector3(0, 0.2, 0), 0.2, 0.08, GOLD, CORONA_TIP, 3, 6)
		for k in 3:
			s.spike(hip + Vector3(side * 0.055 + (float(k) - 1.0) * 0.12, -0.42, 0.32), Vector3((float(k) - 1.0) * 0.3, 0, 1), Vector3(0, -0.2, 0), 0.13, 0.05, GOLD, CORONA_TIP, 3, 6)
	s.bone("chest", "body", Vector3(0, 0.56, 0))
	var cc := Vector3(0, 0.98, 0)
	var cr := Vector3(0.54, 0.45, 0.43)
	s.gloss(0.45)
	s.ball(Vector3(0, 0.66, 0), Vector3(0.38, 0.24, 0.33), dark.lightened(0.14), dark, 13, 6)
	s.ball(cc, cr, plate.lightened(0.05), plate_low, 17, 8)
	s.gloss(0.4)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		s.plate(PackedVector2Array([Vector2(-0.15, 0.0), Vector2(0.15, 0.0), Vector2(0.18, -0.24), Vector2(0.0, -0.38), Vector2(-0.18, -0.24)]), Transform3D(Basis(Vector3(-out.z, 0, out.x) * -1.0, Vector3(0, 0.93, 0) - out * 0.4, out + Vector3(0, 0.4, 0)).orthonormalized(), Vector3(out.x * 0.38, 0.62, out.z * 0.33)), 0.05, plate, plate_low, GOLD, 0.02)
	s.ring(Vector3(0, 0.62, 0), Vector3.UP, 0.4, 0.05, GOLD, GOLD_LOW, 18, 5, 0.86)
	s.gloss(0.0)
	_black_sun(s, cc + Vector3(0, 0.05, 0.405), 0.14, 10, 0.13, 0.075, 0.03)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.line_on(cc, cr, side * 42, 8, PackedVector2Array([Vector2(-side * 0.22, 0.02), Vector2(-side * 0.05, 0.1), Vector2(side * 0.04, -0.03), Vector2(side * 0.26, 0.08)]), 0.02, fire)
		s.line_on(cc, cr, side * 34, -22, PackedVector2Array([Vector2(-side * 0.2, 0.08), Vector2(0, -0.02), Vector2(side * 0.08, 0.06), Vector2(side * 0.26, -0.05)]), 0.018, fire)
	s.paint(T.LIT)
	# A torn cape.
	s.bone("sway_cape", "chest", Vector3(0, 1.3, -0.3))
	var rows := []
	for i in 7:
		var t := float(i) / 6.0
		var row := []
		for j in 13:
			var u := float(j) / 6.0 - 1.0
			var w := 0.36 + 0.36 * t
			var tear := (0.16 if j % 2 == 1 else 0.0) * pow(t, 6.0)
			row.append(Vector3(u * w, 1.32 - 1.12 * t + tear, -0.42 - 0.32 * t + u * u * (0.2 - 0.04 * t) + 0.05 * cos(u * PI * 3.0) * t))
		rows.append(row)
	_cloth(s, rows, Vector3(0, 0.8, 1.0), 0.04, Color("c02a5c"), Color("5c1650"), Color("e8588c"))
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.56, 1.2, 0)
		var wrist := sh + Vector3(side * 0.24, -0.5, 0.16)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.12, 0, 0), sh + Vector3(side * 0.13, -0.2, 0.03), wrist], [Vector2(0.16, 0.16), Vector2(0.15, 0.15), Vector2(0.14, 0.14)], [dark.lightened(0.12), dark.lightened(0.12), dark], 10, Vector3.BACK)
		s.gloss(0.5)
		s.tube([sh + Vector3(side * 0.14, -0.21, 0.05), sh + Vector3(side * 0.155, -0.25, 0.06), wrist + Vector3(0, 0.02, 0)], [Vector2(0.14, 0.14), Vector2(0.2, 0.2), Vector2(0.165, 0.165)], [GOLD, plate, plate_low], 12, Vector3.BACK)
		s.spike(sh + Vector3(side * 0.28, -0.28, -0.03), Vector3(side, 0.5, -0.5), Vector3(0, 0.4, 0), 0.24, 0.07, GOLD, CORONA_TIP, 4, 6)
		# Pauldrons like bat wings, two horns on each.
		var tip := Basis(Vector3.BACK, -side * 0.3)
		s.ball(sh + Vector3(side * 0.05, -0.04, 0), Vector3(0.31, 0.17, 0.29), plate_low.lightened(0.1), plate_low, 10, 4, tip)
		s.ball(sh + Vector3(side * 0.05, 0.08, 0), Vector3(0.33, 0.21, 0.31), plate.lightened(0.12), plate_low, 12, 6, tip)
		s.ring(sh + Vector3(side * 0.05, 0.05, 0), tip.y, 0.322, 0.035, GOLD, GOLD_LOW, 17, 4, 0.94)
		for k: Array in [[0.12, 0.24, 0.02, 0.44], [0.27, 0.14, 0.02, 0.32]]:
			s.spike(sh + Vector3(side * float(k[0]), k[1], k[2]), Vector3(side * (0.35 + float(k[0]) * 1.6), 1, 0), Vector3(-side * 0.25, 0.2, 0), k[3], 0.085, plate_low.lightened(0.1), CORONA_TIP, 5, 7)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.09, 0.03), Vector3(0.165, 0.145, 0.17), plate, plate_low, 10, 7)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.02 + (float(k) - 1.0) * 0.095, -0.11, 0.17), Vector3(0.055, 0.075, 0.06), plate.lightened(0.08), plate_low, 7, 5)
		s.gloss(0.0)
		if side < 0.0:
			_greatsword(s, wrist + Vector3(0, -0.09, 0.14), Vector3(-0.42, 0.6, 0.68).normalized(), fire, fire_tip)
	# The helm: horns that rise and close like a corona, a burning glare.
	s.bone("head", "chest", Vector3(0, 1.34, 0.06))
	var c := Vector3(0, 1.66, 0.12)
	var r := Vector3(0.42, 0.4, 0.4)
	s.gloss(0.5)
	s.ball(c, r, plate.lightened(0.14), plate_low, 18, 10)
	s.ring(c + Vector3(0, -0.3, -0.02), Vector3.UP, 0.31, 0.07, GOLD, GOLD_LOW, 17, 5)
	s.gloss(0.0)
	var visor := PackedVector2Array([Vector2(-0.82, 0.3), Vector2(-0.4, 0.27), Vector2(0, 0.12), Vector2(0.4, 0.27), Vector2(0.82, 0.3), Vector2(0.78, -0.12), Vector2(0.42, -0.34), Vector2(0.16, -0.4), Vector2(0.12, -0.72), Vector2(-0.12, -0.72), Vector2(-0.16, -0.4), Vector2(-0.42, -0.34), Vector2(-0.78, -0.12)])
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -4, visor, Color("24102e"), Color("180a22"), 0.012, 5)
	s.paint(T.LIT)
	var frame := PackedVector2Array(visor)
	frame.append(visor[0])
	s.line_on(c, r, 0, -4, frame, 0.034, GOLD, false)
	s.eyes("head", c, r, 25, -4, 0.135, Color("d01c58"), Color("ff9cc0"), "angry", plate_low, 0.95)
	s.gloss(0.4)
	s.tube([c + Vector3(0, 0.02, 0.41), c + Vector3(0, 0.2, 0.38), c + Vector3(0, 0.36, 0.24), c + Vector3(0, 0.45, 0.0), c + Vector3(0, 0.36, -0.26), c + Vector3(0, 0.1, -0.42)], [Vector2(0.012, 0.02), Vector2(0.04, 0.05), Vector2(0.055, 0.06), Vector2(0.06, 0.065), Vector2(0.05, 0.06), Vector2(0.03, 0.04)], [GOLD, GOLD, GOLD, GOLD_LOW], 7)
	for side: float in [-1.0, 1.0]:
		var root := c + Vector3(side * 0.33, 0.16, -0.03)
		s.ball(root, Vector3(0.12, 0.13, 0.12), GOLD, GOLD_LOW, 8, 6)
		_horn(s, [root, root + Vector3(side * 0.26, 0.06, 0), root + Vector3(side * 0.42, 0.32, 0.03), root + Vector3(side * 0.34, 0.6, 0.06), root + Vector3(side * 0.16, 0.8, 0.08)], 0.12, Color("4a2440"), CORONA_TIP, 11, 9, 0.6)
		for k in 2:
			s.ring(root + Vector3(side * (0.15 + 0.13 * float(k)), 0.02 + 0.07 * float(k), 0), Vector3(1, side * (0.2 + 0.7 * float(k)), 0), 0.118 - 0.008 * float(k), 0.02, GOLD, GOLD_LOW, 10, 4)
		s.spike(c + Vector3(side * 0.36, -0.12, 0.08), Vector3(side, -0.25, 0.1), Vector3(0, 0.4, 0), 0.22, 0.065, GOLD, CORONA_TIP, 4, 6)
	s.gloss(0.0)
	_black_sun(s, c + Vector3(0, 0.33, 0.34), 0.06, 6, 0.09, 0.055, 0.022)


func _greatsword(s: T, at: Vector3, up: Vector3, fire: Color, fire_tip: Color) -> void:
	var side := Vector3(0.5, 0, 0.6).normalized()
	side = (side - up * side.dot(up)).normalized()
	var flat := side.cross(up).normalized()
	s.limb([at - up * 0.26, at + up * 0.2], [Vector2(0.045, 0.045)], [Color("7a2048")], 8)
	s.gloss(0.5)
	s.ball(at - up * 0.32, Vector3.ONE * 0.08, GOLD, GOLD_LOW, 10, 6)
	var root := at + up * 0.3
	_blade(s, root, up, flat, 1.4, 0.15, 0.05, Color("5a4684"), Color("a89cd0"), Vector3.ZERO, 0.0, 7)
	for k: float in [-1.0, 1.0]:
		s.spike(root - side * k * 0.02, side * k + up * 0.15, up * 0.35, 0.36, 0.075, GOLD, CORONA_TIP, 4, 6)
	s.paint(T.GLOW, 0.0)
	_blade(s, root + up * 0.16, up, flat, 0.98, 0.04, 0.055, fire, fire_tip, Vector3.ZERO, 0.0, 4)
	s.paint(T.LIT, 0.4)
	s.ball(root, Vector3(0.13, 0.13, 0.075), Color("3a2050"), DISC, 14, 6, Basis(side, up, flat * -1.0))
	s.paint(T.GLOW, 0.0)
	s.ring(root, flat, 0.13, 0.03, CORONA_TIP, CORONA, 18, 5)
	s.paint(T.LIT)


## น็อกซ์ออเรล: the king of the eclipse. A pale young face under a corona crown, the black sun its halo.
func eclipse_sovereign(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ffd8a0")
	s.rim_amount = 0.5
	var skin := Color("dcc0c8")
	var skin_low := Color("b088b4")
	var black := Color("4a3478")
	var black_low := Color("251644")
	var royal := Color("7a2c94")
	var royal_low := Color("3f1a68")
	var hair := Color("ccd2ec")
	var hair_low := Color("8088cc")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.22, 0.56, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.08, 0), hip + Vector3(side * 0.02, -0.26, 0)], [Vector2(0.15, 0.15), Vector2(0.13, 0.13)], [black, black_low], 8)
		s.gloss(0.5)
		s.tube([hip + Vector3(side * 0.02, -0.14, 0), hip + Vector3(side * 0.02, -0.19, 0), hip + Vector3(side * 0.03, -0.46, 0.01)], [Vector2(0.12, 0.12), Vector2(0.17, 0.17), Vector2(0.17, 0.17)], [GOLD, black, black_low], 10)
		s.ball(hip + Vector3(side * 0.035, -0.46, 0.09), Vector3(0.165, 0.11, 0.24), black, black_low, 11, 6)
		s.spike(hip + Vector3(side * 0.035, -0.46, 0.28), Vector3(0, 0.1, 1), Vector3(0, 0.5, 0), 0.16, 0.08, GOLD, CORONA_TIP, 4, 6)
		s.spike(hip + Vector3(side * 0.02, -0.15, 0.13), Vector3(0, 0.9, 0.4), Vector3.ZERO, 0.17, 0.075, GOLD, CORONA_TIP, 3, 6)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.62, 0))
	var cc := Vector3(0, 1.02, 0)
	var cr := Vector3(0.4, 0.4, 0.33)
	s.gloss(0.45)
	s.ball(cc, cr, black.lightened(0.08), black_low, 16, 8)
	s.gloss(0.0)
	# The coat's skirts, open in front over a gold tabard.
	var rows := []
	for i in 6:
		var t := float(i) / 5.0
		var row := []
		for j in 17:
			var u := float(j) / 16.0
			var a := deg_to_rad(lerpf(-62.0, 242.0, u))
			var R := 0.35 + 0.3 * t
			row.append(Vector3(cos(a) * R * (1.0 + 0.05 * t * cos(a * 9.0)), 0.8 - 0.6 * t - 0.05 * t * sin(a * 9.0), -sin(a) * R * 0.9))
		rows.append(row)
	_cloth(s, rows, Vector3(0, 0.6, 0), 0.035, royal, royal_low, Color("d04890"), GOLD)
	s.plate(PackedVector2Array([Vector2(-0.14, 0), Vector2(0.14, 0), Vector2(0.17, -0.42), Vector2(0, -0.56), Vector2(-0.17, -0.42)]), Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.8, 0.34)), 0.03, Color("d04890"), Color("8a2470"), GOLD, 0.01)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.79, 0), Vector3.UP, 0.355, 0.05, GOLD, GOLD_LOW, 20, 5, 0.88)
	s.gloss(0.0)
	_black_sun(s, Vector3(0, 0.79, 0.335), 0.07, 8, 0.075, 0.045, 0.022)
	# Gold on the breast.
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		s.line_on(cc, cr, side * 24, 14, PackedVector2Array([Vector2(-side * 0.42, -0.42), Vector2(-side * 0.1, -0.16), Vector2(side * 0.22, 0.0), Vector2(side * 0.42, 0.34)]), 0.034, GOLD)
		s.line_on(cc, cr, side * 24, -4, PackedVector2Array([Vector2(-side * 0.42, -0.36), Vector2(-side * 0.1, -0.16), Vector2(side * 0.24, -0.04), Vector2(side * 0.5, 0.2)]), 0.026, GOLD_LOW.lightened(0.15))
	s.ball(Vector3(0, 1.12, 0.32), Vector3(0.1, 0.115, 0.06), GOLD, GOLD_LOW, 10, 6)
	s.paint(T.GLOW, 0.0)
	s.ball(Vector3(0, 1.12, 0.365), Vector3(0.06, 0.075, 0.04), Color("ffc0e8"), Color("ff3c9c"), 9, 6)
	s.paint(T.LIT)
	# The cape of night, gold at its hem, magenta within.
	s.bone("sway_cape", "chest", Vector3(0, 1.36, -0.22))
	rows = []
	for i in 9:
		var t := float(i) / 8.0
		var row := []
		for j in 15:
			var u := float(j) / 7.0 - 1.0
			var w := 0.4 + 0.52 * pow(t, 0.8)
			row.append(Vector3(u * w, 1.4 - 1.37 * t + 0.06 * absf(sin(u * PI * 2.5)) * t, -0.36 - 0.58 * t * t - 0.14 * t + u * u * (0.24 + 0.1 * t) + 0.055 * cos(u * PI * 4.0) * t))
		rows.append(row)
	var cape := s.tris()
	_cloth(s, rows, Vector3(0, 0.8, 2.0), 0.045, Color("5a3098"), Color("2f1a60"), Color("d04890"), GOLD)
	s.cling(cape)
	s.paint(T.GLOW)
	for k: Array in [[180, 8, 0.12], [158, -12, 0.08], [-155, -4, 0.09], [170, -30, 0.09], [-162, -30, 0.12], [196, -48, 0.07], [150, -40, 0.08]]:
		s.patch(Vector3(0, 0.95, 0), Vector3(0.6, 0.6, 0.6), k[0], k[1], T.star(4, k[2], float(k[2]) * 0.34), CORONA_TIP, CORONA, 0.02, 1)
	s.paint(T.LIT)
	s.cling()
	s.bone("chest")
	# The high collar.
	rows = []
	for i in 4:
		var t := float(i) / 3.0
		var row := []
		for j in 15:
			var u := float(j) / 14.0
			var a := deg_to_rad(lerpf(-28.0, 208.0, u))
			var R := 0.24 + 0.3 * t
			var peak := pow(absf(u * 2.0 - 1.0), 2.0) * 0.12
			row.append(Vector3(cos(a) * R, 1.3 + (0.26 + peak) * t, -sin(a) * R * 0.85 + 0.02))
		rows.append(row)
	_cloth(s, rows, Vector3(0, 1.8, 0.1), 0.04, royal_low, royal, Color("d04890"), GOLD)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.42, 1.24, 0)
		var wrist := sh + Vector3(side * 0.22, -0.42, 0.16)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.1, 0, 0), sh + Vector3(side * 0.12, -0.17, 0.03), wrist], [Vector2(0.125, 0.125), Vector2(0.115, 0.115), Vector2(0.1, 0.1)], [black, black, black_low], 8, Vector3.BACK)
		s.gloss(0.55)
		s.tube([sh + Vector3(side * 0.13, -0.2, 0.045), sh + Vector3(side * 0.14, -0.24, 0.055), wrist + Vector3(0, 0.02, 0)], [Vector2(0.1, 0.1), Vector2(0.155, 0.155), Vector2(0.125, 0.125)], [GOLD_LOW, GOLD, black], 10, Vector3.BACK)
		# Pauldrons: a dawn of golden feathers.
		s.ball(sh + Vector3(side * 0.04, 0.05, 0), Vector3(0.24, 0.17, 0.23), black.lightened(0.12), black_low, 11, 6, Basis(Vector3.BACK, -side * 0.3))
		for k in 5:
			var a := (float(k) - 2.0) * 0.52
			var out := Vector3(side * cos(a), 0.0, sin(a))
			_petal(s, sh + Vector3(side * 0.04, 0.1, 0) + out * 0.13, out + Vector3(0, 0.55, 0), Vector3(0, 0.3, 0), Vector3(0, 1, 0) - out * 0.4, 0.38 - 0.05 * absf(float(k) - 2.0), 0.085, GOLD_LOW, CORONA_TIP, 0.35, 4, 6)
		s.ring(sh + Vector3(side * 0.045, 0.03, 0), Vector3(side * 0.3, 1, 0), 0.235, 0.03, GOLD, GOLD_LOW, 14, 4)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.07, 0.03), Vector3(0.12, 0.11, 0.125), black.lightened(0.05), black_low, 10, 6)
		s.gloss(0.0)
		if side < 0.0:
			_sun_sword(s, wrist + Vector3(0, -0.07, 0.1), Vector3(-0.62, 0.62, 0.5).normalized())
		else:
			# An eclipse held in the open hand.
			var o := wrist + Vector3(0.1, 0.12, 0.16)
			s.gloss(0.6)
			s.ball(o, Vector3.ONE * 0.125, Color("4a2c78"), DISC, 11, 7)
			s.paint(T.GLOW, 0.0)
			s.ring(o, Vector3(0.25, 0.55, 1), 0.19, 0.022, CORONA_TIP, CORONA, 18, 4)
			s.paint(T.LIT)
	# The head.
	s.bone("head", "chest", Vector3(0, 1.36, 0.02))
	var c := Vector3(0, 1.74, 0.06)
	var r := Vector3(0.44, 0.41, 0.4)
	s.tube([Vector3(0, 1.28, 0), Vector3(0, 1.5, 0.03)], [Vector2(0.13, 0.13)], [skin_low], 8)
	s.ball(c, r, skin, skin_low, 18, 9)
	for side: float in [-1.0, 1.0]:
		_petal(s, c + Vector3(side * 0.4, -0.05, 0.02), Vector3(side, 0.35, -0.35), Vector3(0, 0.1, -0.1), Vector3(-side * 0.3, 0, 1), 0.3, 0.075, skin, skin_low, 0.4, 4, 6)
	s.eyes("head", c, r, 24, -5, 0.13, Color("a85408"), Color("ffd048"), "angry", Color("6c4c94"))
	s.line_on(c, r, 0, -26, T.arc(0.1, -0.03), 0.013, Color("5a2468"))
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 26, -24, PackedVector2Array([Vector2(-0.05, 0.07), Vector2(0.05, 0.07), Vector2(0.0, -0.14)]), Color("e0307c"), Color("e0307c"), 0.01, 1)
	s.paint(T.LIT)
	# Silver hair: a cap, swept locks framing the face, a long fall behind.
	var cap := []
	for k: Array in [[-0.1, 0.4], [0.02, 0.455], [0.14, 0.45], [0.26, 0.385], [0.36, 0.27], [0.43, 0.14], [0.455, 0.01]]:
		cap.append({"c": c + Vector3(0, k[0], -0.05 - 0.02 * float(k[0])), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.92), "w2": Vector3(0, 0, float(k[1]) * 0.98), "col": hair_low.lerp(hair, clampf(float(k[0]) * 2.4, 0.0, 1.0))})
	s.loft(cap.slice(2), 22)
	s.loft(cap.slice(0, 3), 14, PI * 1.0, PI * 2.0)
	for k: Array in [[-1.0, 0.1], [1.0, 0.085]]:
		var o: float = k[0]
		_lock(s, c, r, [[o * -6.0, 62, 0.03], [o * 12.0, 40, 0.06], [o * 34.0, 24, 0.06], [o * 56.0, 2, 0.04]], k[1], 0.045, hair, hair_low.lightened(0.15))
		_lock(s, c, r, [[o * 14.0, 62, 0.04], [o * 34.0, 42, 0.07], [o * 54.0, 24, 0.07], [o * 70.0, -4, 0.05]], 0.11, 0.045, hair, hair_low)
	_lock(s, c, r, [[4, 60, 0.04], [-4, 40, 0.07], [-10, 24, 0.06], [-5, 10, 0.05]], 0.07, 0.04, hair, hair_low.lightened(0.1))
	for side: float in [-1.0, 1.0]:
		s.bone("sway_lock_" + _tag(side), "head", c + Vector3(side * 0.38, 0.14, 0.06))
		s.tuft(c + Vector3(side * 0.36, 0.2, 0.1), Vector3(side * 0.26, -1, 0.12), Vector3(-side * 0.16, 0, 0.1), 0.72, Vector2(0.1, 0.075), hair, hair_low, Vector3.BACK, 5, 6)
	s.bone("sway_hair", "head", c + Vector3(0, 0.05, -0.36))
	for i in 7:
		var u := float(i) / 3.0 - 1.0
		s.tuft(c + Vector3(u * 0.33, 0.12 - absf(u) * 0.05, -0.32 + u * u * 0.16), Vector3(u * 0.22, -1, -0.42), Vector3(u * 0.05, 0, 0.2), 0.98 - 0.18 * absf(u), Vector2(0.14, 0.1), hair, hair_low, Vector3.BACK, 4, 6)
	s.bone("head")
	# The corona crown.
	s.gloss(0.6)
	var ring := c + Vector3(0, 0.27, -0.03)
	s.loft([{"c": ring + Vector3(0, -0.05, 0), "u": Vector3(0.4, 0, 0), "w": Vector3(0, 0, 0.375), "col": GOLD_LOW}, {"c": ring + Vector3(0, -0.02, 0), "u": Vector3(0.43, 0, 0), "w": Vector3(0, 0, 0.4), "col": GOLD}, {"c": ring + Vector3(0, 0.06, 0), "u": Vector3(0.425, 0, 0), "w": Vector3(0, 0, 0.395), "col": GOLD}, {"c": ring + Vector3(0, 0.08, 0), "u": Vector3(0.36, 0, 0), "w": Vector3(0, 0, 0.33), "col": GOLD_LOW}], 24)
	for i in 9:
		var a := PI * 0.5 + TAU * float(i) / 9.0
		var out := Vector3(cos(a), 0, sin(a) * 0.93)
		var l: float = 0.46 if i == 0 else [0.24, 0.34][i % 2]
		s.spike(ring + out * 0.4 + Vector3(0, 0.03, 0), Vector3(0, 1, 0) + out * 0.28, Vector3(0, 0.12, 0) - out * 0.14, l, 0.075, GOLD, CORONA_TIP, 4, 6)
	s.paint(T.LIT, 0.5)
	s.ball(ring + Vector3(0, 0.03, 0.41), Vector3(0.085, 0.085, 0.05), Color("4a2c78"), DISC, 10, 6)
	s.paint(T.GLOW, 0.0)
	s.ring(ring + Vector3(0, 0.03, 0.42), Vector3.BACK, 0.085, 0.02, CORONA_TIP, CORONA, 13, 4)
	s.paint(T.LIT)
	# The halo: the black sun itself.
	s.bone("sway_halo", "chest", Vector3(0, 1.8, -0.5))
	_black_sun(s, Vector3(0, 1.92, -0.52), 0.78, 20, 0.42, 0.2, 0.055)
	s.paint(T.GLOW)
	s.ring(Vector3(0, 1.92, -0.5), Vector3.BACK, 0.66, 0.012, Color("ff7cc0"), Color("d040a0"), 27, 4)
	s.paint(T.LIT)


func _sun_sword(s: T, at: Vector3, up: Vector3) -> void:
	var side := Vector3(0.6, 0, 0.5).normalized()
	side = (side - up * side.dot(up)).normalized()
	var flat := side.cross(up).normalized()
	s.limb([at - up * 0.2, at + up * 0.14], [Vector2(0.036, 0.036)], [Color("8a2470")], 8)
	s.gloss(0.6)
	s.ball(at - up * 0.24, Vector3.ONE * 0.06, GOLD, GOLD_LOW, 10, 6)
	var root := at + up * 0.24
	_blade(s, root, up, flat, 1.45, 0.125, 0.04, Color("54408c"), Color("a898dc"), Vector3.ZERO, 0.25, 8)
	for k: float in [-1.0, 1.0]:
		for i in 3:
			var a := 0.15 + 0.5 * float(i)
			s.spike(root, side * k * cos(a) + up * sin(a) * 0.8, up * 0.1, [0.32, 0.26, 0.2][i], 0.05, GOLD, CORONA_TIP, 3, 5)
	s.paint(T.GLOW, 0.0)
	_blade(s, root + up * 0.1, up, flat, 1.1, 0.036, 0.052, CORONA, CORONA_TIP, Vector3.ZERO, 0.0, 4)
	s.ring(root, flat, 0.1, 0.024, CORONA_TIP, CORONA, 16, 5)
	s.paint(T.LIT, 0.4)
	s.ball(root, Vector3(0.1, 0.1, 0.06), Color("4a2c78"), DISC, 12, 6, Basis(side, up, flat * -1.0))
	s.gloss(0.0)


# --- the lotus sanctum ---------------------------------------------------------------------

const PETAL := Color("f090b8")
const PETAL_TIP := Color("d8447e")
const PETAL_PALE := Color("f0c4d0")
const JADE := Color("3fb890")
const JADE_LOW := Color("1c7468")
const LEAF := Color("58b85c")
const LEAF_LOW := Color("2a7a50")


## ภูตบัวประกายดาว: a fairy riding an open lotus, a petal cap on its head, a star on its wand.
func lotus_sprite(s: T) -> void:
	s.rig = "float"
	s.rim = Color("fff0c8")
	s.rim_amount = 0.45
	var skin := Color("ecc4ac")
	var skin_low := Color("d4908c")
	# The flower it rides: petals in two rows, sepals under, a trailing stem.
	s.ball(Vector3(0, 0.4, 0), Vector3(0.3, 0.2, 0.3), Color("f0d070"), LEAF_LOW, 14, 6)
	_lotus(s, Vector3(0, 0.33, 0), Basis(), [[9, 0.86, 0.62, 0.17], [8, 0.5, 0.52, 0.165]], PETAL_PALE, PETAL_TIP, 0.2, 5)
	_lotus(s, Vector3(0, 0.27, 0), Basis(), [[6, 1.12, 0.42, 0.14]], LEAF_LOW, LEAF, 0.2, 4)
	s.paint(T.UNLIT)
	for i in 6:
		var a := TAU * float(i) / 6.0
		s.limb([Vector3(cos(a) * 0.24, 0.42, sin(a) * 0.24), Vector3(cos(a) * 0.31, 0.6, sin(a) * 0.31)], [Vector2(0.012, 0.012), Vector2(0.028, 0.028)], [Color("f0b840"), Color("ffe88c")], 5)
	s.paint(T.LIT)
	s.flex(["tail", "tail2"], "body", _curve([Vector3(0, 0.3, 0), Vector3(0, 0.1, -0.04), Vector3(0.1, -0.06, -0.12), Vector3(0.24, -0.1, -0.12), Vector3(0.26, 0.0, -0.08), Vector3(0.17, 0.02, -0.06)], 10), [Vector2(0.12, 0.12), Vector2(0.09, 0.09), Vector2(0.07, 0.07), Vector2(0.06, 0.06), Vector2(0.05, 0.05), Vector2(0.045, 0.045), Vector2(0.04, 0.04), Vector2(0.032, 0.032), Vector2(0.026, 0.026), Vector2(0.018, 0.018), Vector2(0.004, 0.004)], [LEAF_LOW, LEAF], 8, Vector3.BACK)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	_robe(s, [[0.94, 0.08, 0.08, 0, 0, 0, JADE.lightened(0.2)], [0.86, 0.17, 0.15, 0, 0, 0, JADE.lightened(0.15)], [0.7, 0.19, 0.17, 0, 0, 0, JADE], [0.56, 0.21, 0.19, 0, 0.03, 0, JADE], [0.44, 0.24, 0.22, 0, 0.04, 0, JADE_LOW]], 20, 7)
	s.ring(Vector3(0, 0.68, 0), Vector3.UP, 0.19, 0.03, GOLD, GOLD_LOW, 14, 4, 0.9)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		_petal(s, Vector3(0, 0.92, 0) + out * 0.08, out + Vector3(0, -0.45, 0), Vector3(0, -0.2, 0), Vector3(0, 1, 0) + out * 0.5, 0.21, 0.07, PETAL_PALE, PETAL, 0.25, 4, 6)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.17, 0.83, 0.02)
		var wrist := sh + Vector3(side * 0.2, -0.1, 0.14)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.1, -0.08, 0.05), wrist], [Vector2(0.06, 0.06), Vector2(0.055, 0.055), Vector2(0.045, 0.045)], [skin, skin, skin_low], 7, Vector3.BACK)
		s.ball(sh + Vector3(side * 0.03, 0.0, 0), Vector3(0.085, 0.075, 0.085), PETAL, PETAL_TIP, 9, 5)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.01, 0.02), Vector3(0.062, 0.055, 0.06), skin, skin_low, 8, 5)
		if side < 0.0:
			var up := Vector3(-0.35, 0.75, 0.45).normalized()
			var at := wrist + Vector3(-0.02, -0.01, 0.05)
			s.limb([at - up * 0.12, at + up * 0.34], [Vector2(0.018, 0.018)], [LEAF_LOW, LEAF], 6)
			s.paint(T.GLOW)
			s.plate(T.star(5, 0.15, 0.068), Transform3D(Basis(Vector3.UP, -0.3), at + up * 0.42), 0.05, CORONA_TIP, CORONA, CORONA, 0.05)
			s.paint(T.LIT)
		# Four leaf-veined wings.
		s.bone("buzz_" + _tag(side), "chest", Vector3(side * 0.08, 0.84, -0.12))
		var root := Vector3(side * 0.08, 0.84, -0.13)
		_petal(s, root, Vector3(side, 0.5, -0.25), Vector3(0, 0.12, -0.05), Vector3(side * 0.25, 0, 1), 0.95, 0.22, Color("8fe0d0"), Color("d4ecf4"), 0.07, 4, 6)
		_petal(s, root, Vector3(side, -0.12, -0.25), Vector3(0, -0.1, -0.05), Vector3(side * 0.25, 0, 1), 0.66, 0.16, Color("8fe0d0"), Color("f0c8dc"), 0.07, 4, 6)
		s.tube([root, root + Vector3(side * 0.4, 0.21, -0.1), root + Vector3(side * 0.72, 0.4, -0.2)], [Vector2(0.016, 0.024), Vector2(0.012, 0.022), Vector2(0.004, 0.012)], [GOLD], 5, Vector3.BACK)
	# The head, its hair and the petal cap.
	s.bone("head", "chest", Vector3(0, 0.94, 0.0))
	var c := Vector3(0, 1.27, 0.03)
	var r := Vector3(0.42, 0.385, 0.38)
	s.ball(c, r, skin, skin_low.lightened(0.12), 21, 11)
	for side: float in [-1.0, 1.0]:
		_petal(s, c + Vector3(side * 0.37, -0.05, 0.02), Vector3(side, 0.3, -0.3), Vector3(0, 0.12, -0.05), Vector3(-side * 0.3, 0, 1), 0.3, 0.075, skin, skin_low, 0.4, 4, 6)
	s.eyes("head", c, r, 26, -7, 0.145, Color("1c7a5c"), Color("7cf0b8"))
	s.cheeks(c, r, 43, -23, 0.11, Color("f07c90"))
	s.mouth(c, r, 0, -21, 0.085, 0.1)
	# Hair of deep pink under the cap.
	for k: Array in [[-1.0, 24.0, 58.0], [1.0, 24.0, 58.0], [-1.0, 60.0, 78.0], [1.0, 60.0, 78.0], [-1.0, 95.0, 100.0], [1.0, 95.0, 100.0], [-1.0, 130.0, 128.0], [1.0, 130.0, 128.0], [1.0, 170.0, 165.0], [-1.0, 170.0, 165.0]]:
		var o: float = k[0]
		var down: float = 4.0 if float(k[1]) < 30.0 else (-32.0 if float(k[1]) < 70.0 else -46.0)
		_lock(s, c, r, [[o * float(k[1]) * 0.6, 62, 0.0], [o * lerpf(k[1], k[2], 0.4), 30, 0.03], [o * float(k[2]), down, 0.05]], 0.14, 0.045, PETAL_TIP, Color("e8709c"), 6, 0.7)
	for i in 9:
		var y := 180.0 + 40.0 * float(i)
		var front := maxf(cos(deg_to_rad(y)), 0.0)
		_lock(s, c, r, [[y, 86, 0.05], [y, 62, 0.07], [y, 36.0 + 8.0 * front, 0.09], [y, 14.0 + 18.0 * front, 0.2]], 0.17, 0.035, PETAL, PETAL_PALE, 6, 0.6)
	for i in 6:
		var y := 30.0 + 60.0 * float(i)
		_lock(s, c, r, [[y, 88, 0.08], [y, 70, 0.1], [y, 52, 0.13], [y, 40, 0.22]], 0.12, 0.03, LEAF_LOW, LEAF, 5, 0.6)
	s.bone("sway_bud", "head", c + Vector3(0, 0.44, 0))
	s.limb(_curve([c + Vector3(0, 0.42, 0), c + Vector3(0.02, 0.56, -0.02), c + Vector3(0.1, 0.66, 0.02), c + Vector3(0.18, 0.66, 0.06)], 5), [Vector2(0.035, 0.035), Vector2(0.026, 0.026)], [LEAF_LOW, LEAF], 6)
	s.ball(c + Vector3(0.23, 0.62, 0.08), Vector3(0.07, 0.085, 0.07), PETAL_PALE, PETAL_TIP, 9, 6)
	# Sparks of starlight round the flower.
	s.bone("spin_sparks", "body", Vector3(0, 0.6, 0))
	s.paint(T.GLOW)
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.4
		s.plate(T.star(4, 0.08, 0.026), Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 0.74, 0.62 + 0.14 * float(i % 2), sin(a) * 0.74)), 0.03, CORONA_TIP, CORONA, CORONA, 0.025)
	s.paint(T.LIT)


## มังกรหยกเทวะ: a jade qilin with golden antlers and mane, a lotus on its breast.
func jade_qilin(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("d8ffe0")
	s.rim_amount = 0.45
	var jade := Color("46b684")
	var low := Color("1c7258")
	var cream := Color("e4d4a0")
	var cream_low := Color("c09c60")
	var c := Vector3(0, 0.8, -0.08)
	var r := Vector3(0.36, 0.35, 0.54)
	s.gloss(0.3)
	s.ball(c, r, jade, low, 14, 8, Basis())
	s.gloss(0.0)
	# Scales on the flanks, a golden ridge.
	for side: float in [-1.0, 1.0]:
		for k: Array in [[70, 28], [100, 30], [130, 26], [88, 10]]:
			s.line_on(c, r, side * float(k[0]), k[1], T.arc(0.15, 0.13, 5), 0.018, low.lightened(0.06) if int(k[1]) > 0 else jade.lightened(0.18))
	for side: float in [-1.0, 1.0]:
		for front in 2:
			var z := 0.24 if front == 1 else -0.42
			var hip := Vector3(side * 0.23, 0.66, z)
			s.bone("leg_" + ("f" if front == 1 else "b") + _tag(side), "body", hip)
			s.ball(hip + Vector3(side * 0.03, -0.03, 0), Vector3(0.16, 0.22, 0.19), jade, low.lightened(0.1), 9, 5)
			s.limb([hip + Vector3(side * 0.02, -0.14, 0), hip + Vector3(side * 0.02, -0.34, 0.02), hip + Vector3(side * 0.02, -0.54, 0.0)], [Vector2(0.115, 0.115), Vector2(0.09, 0.09), Vector2(0.1, 0.1)], [jade, jade.lerp(low, 0.5), low], 8)
			s.gloss(0.5)
			s.tube([hip + Vector3(side * 0.02, -0.535, 0.01), hip + Vector3(side * 0.02, -0.55, 0.01), hip + Vector3(side * 0.02, -0.655, 0.025), hip + Vector3(side * 0.02, -0.66, 0.025)], [Vector2(0.09, 0.09), Vector2(0.118, 0.118), Vector2(0.135, 0.135), Vector2(0.01, 0.01)], [GOLD, GOLD, GOLD_LOW], 10)
			s.gloss(0.0)
			# Clouds of gold at the heels.
			for k in 2:
				s.tuft(hip + Vector3(side * (0.06 + 0.02 * float(k)), -0.46 + 0.04 * float(k), -0.06 + 0.04 * float(k)), Vector3(side * 0.75, 0.5 + 0.2 * float(k), -0.8 + 0.3 * float(k)), Vector3(0, 0.35, 0), 0.2, Vector2(0.06, 0.05), GOLD, Color("f8dc88"), Vector3.UP, 4, 6)
	# Neck: jade above, plated cream in front.
	s.bone("neck", "body", Vector3(0, 0.98, 0.24))
	var neck := _curve([Vector3(0, 0.8, 0.14), Vector3(0, 1.0, 0.3), Vector3(0, 1.22, 0.38), Vector3(0, 1.4, 0.42)], 6)
	s.tube(neck, [Vector2(0.32, 0.29), Vector2(0.3, 0.27), Vector2(0.27, 0.25), Vector2(0.24, 0.22), Vector2(0.22, 0.21), Vector2(0.21, 0.2)], [jade], 12)
	for i in 5:
		var t := float(i) / 4.0
		s.ball(Vector3(0, 0.74 + 0.4 * t, 0.49 + 0.12 * t - 0.2 * absf(t - 0.35)), Vector3(0.235 - 0.05 * t, 0.085, 0.14), cream, cream_low, 9, 4)
	# The lotus and bells of its collar.
	s.gloss(0.5)
	s.ring(Vector3(0, 1.06, 0.36), Vector3(0, 0.86, 0.5), 0.275, 0.04, GOLD, GOLD_LOW, 14, 4)
	s.gloss(0.0)
	_lotus(s, Vector3(0, 0.93, 0.64), Basis(Vector3.RIGHT, 1.15), [[8, 0.85, 0.2, 0.062], [6, 0.4, 0.16, 0.055]], PETAL_PALE, PETAL_TIP, 0.25, 4)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.955, 0.7), Vector3(0.05, 0.05, 0.05), CORONA_TIP, CORONA, 7, 5)
	s.paint(T.LIT)
	# Head.
	s.bone("head", "neck", Vector3(0, 1.36, 0.42))
	var hc := Vector3(0, 1.55, 0.5)
	var hr := Vector3(0.39, 0.35, 0.36)
	s.ball(hc, hr, jade.lightened(0.08), low.lightened(0.18), 18, 9)
	var sc := Vector3(0, 1.45, 0.79)
	var sr := Vector3(0.24, 0.155, 0.22)
	s.ball(sc, sr, jade.lightened(0.14), jade, 14, 6)
	s.bone("jaw", "head", Vector3(0, 1.38, 0.6))
	s.ball(Vector3(0, 1.345, 0.74), Vector3(0.2, 0.085, 0.21), cream, cream_low, 10, 4)
	for k in 3:
		s.tuft(Vector3((float(k) - 1.0) * 0.07, 1.3, 0.78), Vector3((float(k) - 1.0) * 0.4, -1, 0.35), Vector3(0, 0.15, 0.25), 0.22 if k == 1 else 0.16, Vector2(0.05, 0.04), GOLD, Color("f8dc88"), Vector3.RIGHT, 4, 6)
	s.bone("head")
	s.line_on(sc, sr, 0, -20, T.arc(0.8, 0.16), 0.012, Color("14504c"))
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.085, 0.07, 0.175), Vector3(0.026, 0.02, 0.02), Color("14504c"), Color("14504c"), 7, 5)
		s.paint(T.LIT)
		_horn(s, [sc + Vector3(side * 0.17, 0.02, 0.12), sc + Vector3(side * 0.34, 0.08, 0.16), sc + Vector3(side * 0.46, -0.04, 0.1), sc + Vector3(side * 0.6, -0.02, 0.04), sc + Vector3(side * 0.66, 0.1, 0.0)], 0.026, GOLD, Color("ffe8a0"), 8, 5, 0.6)
		_petal(s, hc + Vector3(side * 0.34, 0.06, -0.06), Vector3(side, 0.35, -0.45), Vector3(0, 0.05, -0.1), Vector3(-side * 0.3, 0.2, 1), 0.32, 0.085, jade.lightened(0.1), low, 0.35, 4, 6)
		# Antlers.
		s.gloss(0.45)
		var root := hc + Vector3(side * 0.17, 0.28, -0.02)
		_horn(s, [root, root + Vector3(side * 0.13, 0.18, -0.03), root + Vector3(side * 0.18, 0.36, -0.08), root + Vector3(side * 0.12, 0.56, -0.08)], 0.06, GOLD_LOW.lightened(0.15), CORONA_TIP, 6, 6, 0.6)
		_horn(s, [root + Vector3(side * 0.12, 0.16, -0.03), root + Vector3(side * 0.28, 0.24, 0.02), root + Vector3(side * 0.33, 0.38, 0.03)], 0.042, GOLD, CORONA_TIP, 5, 6, 0.6)
		_horn(s, [root + Vector3(side * 0.17, 0.32, -0.06), root + Vector3(side * 0.28, 0.44, -0.12), root + Vector3(side * 0.28, 0.56, -0.14)], 0.034, GOLD, CORONA_TIP, 4, 6, 0.6)
		s.gloss(0.0)
	s.eyes("head", hc, hr, 30, 6, 0.13, Color("b0560c"), Color("ffd04c"))
	for side: float in [-1.0, 1.0]:
		s.tuft(hc + Vector3(side * 0.12, 0.225, 0.29), Vector3(side, 0.5, -0.1), Vector3(0, 0.2, -0.2), 0.24, Vector2(0.04, 0.035), GOLD, Color("f8dc88"), Vector3.UP, 4, 6)
	s.paint(T.GLOW)
	s.ball(hc + Vector3(0, 0.22, 0.31), Vector3(0.055, 0.06, 0.04), Color("ffd8ec"), Color("ff70a8"), 7, 4)
	s.paint(T.LIT)
	# The mane: soft flames of gold from brow to back.
	s.bone("sway_mane", "head", hc + Vector3(0, 0.26, -0.18))
	for i in 6:
		var t := float(i) / 5.0
		for k: float in ([0.0] if i == 0 else [-1.0, 1.0]):
			s.tuft(hc + Vector3(k * 0.13, 0.32 - 0.38 * t * t, -0.12 - 0.26 * t), Vector3(k * 0.5, 0.55 - 1.0 * t, -0.9), Vector3(0, 0.25, -0.1), 0.42 - 0.06 * t, Vector2(0.1, 0.09), GOLD, Color("f8dc88"), Vector3.UP, 4, 6)
	s.bone("neck")
	for i in 3:
		s.tuft(Vector3(0, 1.28 - 0.14 * float(i), 0.18 - 0.1 * float(i)), Vector3(0, 0.4, -1), Vector3(0, 0.25, 0), 0.34, Vector2(0.09, 0.12), GOLD, Color("f8dc88"), Vector3.UP, 4, 6)
	s.bone("body")
	for i in 4:
		var z := -0.06 - 0.15 * float(i)
		s.spike(Vector3(0, 1.12 - 0.035 * float(i * i) * 0.5, z), Vector3(0, 1, -0.7), Vector3(0, 0.1, -0.2), 0.17, 0.07, GOLD, CORONA_TIP, 3, 6)
	# The tail: a jade root, a great plume.
	s.flex(["tail", "tail2"], "body", _curve([Vector3(0, 0.86, -0.5), Vector3(0, 0.98, -0.72), Vector3(0, 1.18, -0.82)], 5), [Vector2(0.14, 0.14), Vector2(0.11, 0.11), Vector2(0.09, 0.09), Vector2(0.08, 0.08), Vector2(0.08, 0.08), Vector2(0.06, 0.06)], [jade, jade.lerp(low, 0.3)], 10)
	s.bone("tail2")
	for i in 7:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 6 else 1.0)
		s.tuft(Vector3(0, 1.12, -0.82) + out * 0.03, Vector3(0, 1, -0.35) + out * 0.55, Vector3(0, 0.1, 0.25) - out * 0.35, 0.72 if i == 6 else 0.55, Vector2(0.115, 0.115), GOLD, Color("f8dc88") if i < 6 else PETAL_PALE, Vector3.RIGHT, 4, 6)


## กบทองบัวทิพย์: a golden frog of good fortune under a lily pad and its lotus.
func lotus_frog(s: T) -> void:
	s.rig = "hop"
	s.rim = Color("fff0b0")
	var gold := Color("e8b43c")
	var low := Color("b8701c")
	var belly := Color("ecd8a4")
	var belly_low := Color("d4a860")
	var c := Vector3(0, 0.56, 0)
	var r := Vector3(0.64, 0.5, 0.56)
	s.gloss(0.55)
	s.ball(c, r, gold, low, 23, 12)
	s.gloss(0.0)
	s.patch(c, r, 0, -40, T.circle(0.72, 0.62, 22), belly, belly_low, 0.008, 4)
	s.gloss(0.4)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[72, 26, 0.13], [92, 4, 0.1], [118, 32, 0.15], [140, 0, 0.12], [165, 22, 0.13], [105, -14, 0.07]]:
			s.patch(c, r, side * float(k[0]), k[1], T.circle(k[2], float(k[2]) * 0.86, 12), Color("5cc89c"), Color("2f9c80"), 0.02, 2)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.5, 0.3, -0.14)
		s.bone("leg_" + _tag(side), "body", hip)
		s.gloss(0.4)
		s.ball(hip + Vector3(side * 0.08, 0.0, 0.02), Vector3(0.2, 0.25, 0.32), gold.lightened(0.05), low, 11, 7, Basis(Vector3.RIGHT, -0.35))
		s.gloss(0.0)
		_webbed(s, hip + Vector3(side * 0.16, -0.25, 0.26), side * 0.4, gold, low, 0.15)
		var sh := Vector3(side * 0.34, 0.26, 0.38)
		s.bone("arm_" + _tag(side), "body", sh)
		s.limb([sh, sh + Vector3(side * 0.05, -0.11, 0.08), sh + Vector3(side * 0.04, -0.2, 0.1)], [Vector2(0.11, 0.11), Vector2(0.085, 0.085), Vector2(0.075, 0.075)], [gold, gold, low], 8)
		_webbed(s, sh + Vector3(side * 0.04, -0.21, 0.14), side * 0.15, gold, low, 0.105)
	# Eyes on their domes, a wide pleased mouth.
	s.bone("eyes", "body", Vector3(0, 0.99, 0.3))
	s.bone("body")
	var at := []
	for side: float in [-1.0, 1.0]:
		var e := Vector3(side * 0.31, 0.98, 0.2)
		s.gloss(0.5)
		s.ball(e, Vector3(0.205, 0.2, 0.2), gold.lightened(0.06), gold.lerp(low, 0.4), 13, 7)
		s.gloss(0.0)
		at.append([e, side])
	s.bone("eyes")
	s.paint(T.UNLIT)
	for k: Array in at:
		var n := Vector3(float(k[1]) * 0.3, 0.1, 1).normalized()
		s.eye((k[0] as Vector3) + n * 0.155, n, Vector3.UP, 0.15, Color("1c6a58"), Color("6cf0b4"), Color("1a1220"), 0.9)
	s.bone("body")
	s.paint(T.LIT)
	s.line_on(c, r, 0, 12, T.arc(0.6, 0.26, 13), 0.017, Color("7a3c14"))
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.patch(c, r, side * 6, 24, T.circle(0.022, 0.016, 8), Color("7a3c14"), Color("7a3c14"), 0.006, 1)
		s.paint(T.LIT)
	s.cheeks(c, r, 47, 6, 0.13, Color("f08c6c"))
	# A coin of jade on a red cord.
	s.tube(_curve([Vector3(-0.66, 0.62, -0.05), Vector3(-0.57, 0.53, 0.24), Vector3(-0.31, 0.41, 0.485), Vector3(0, 0.36, 0.55), Vector3(0.31, 0.41, 0.485), Vector3(0.57, 0.53, 0.24), Vector3(0.66, 0.62, -0.05)], 14), [Vector2(0.02, 0.02)], [Color("d83c4c")], 6, Vector3.UP)
	s.gloss(0.6)
	s.ring(Vector3(0, 0.25, 0.545), Vector3(0, -0.2, 1), 0.07, 0.036, Color("6cdcb0"), Color("2a9478"), 13, 5)
	s.gloss(0.0)
	# The lily pad, tipped like a hat, and the flower on it.
	s.bone("sway_lotus", "body", Vector3(0, 1.02, -0.08))
	var turn := Basis(Vector3.RIGHT, -0.16)
	var pc := Vector3(0, 1.09, -0.08)
	var pad := []
	for i in 3:
		var row := []
		for j in 25:
			var a := deg_to_rad(lerpf(-78.0, 258.0, float(j) / 24.0))
			var R: float = [0.02, 0.24, 0.43][i]
			row.append(pc + turn * Vector3(cos(a) * R, (0.05 * float(i) * float(i) * 0.5) + (0.02 * cos(a * 5.0) if i == 2 else 0.0), sin(a) * -R))
		pad.append(row)
	_cloth(s, pad, pc + Vector3(0, -1, 0), 0.045, Color("4aa860"), Color("6cc868"), LEAF_LOW, Color("a4dc80"))
	_lotus(s, pc + turn * Vector3(0, 0.06, 0), turn, [[9, 0.95, 0.36, 0.105], [8, 0.62, 0.36, 0.105], [6, 0.28, 0.3, 0.09]], PETAL_PALE, PETAL_TIP, 0.2, 5)
	s.paint(T.GLOW)
	s.ball(pc + turn * Vector3(0, 0.16, 0), Vector3(0.085, 0.07, 0.085), CORONA_TIP, CORONA, 10, 6)
	s.paint(T.LIT)


func _webbed(s: T, at: Vector3, yaw: float, gold: Color, low: Color, size: float) -> void:
	s.ball(at, Vector3(size, 0.05, size * 1.1), gold, low, 12, 4)
	for k in 3:
		var a := yaw + (float(k) - 1.0) * 0.55
		var dir := Vector3(sin(a), 0, cos(a))
		s.limb([at, at + dir * size * 1.25], [Vector2(size * 0.24, size * 0.24)], [gold, low], 5)
		s.ball(at + dir * size * 1.4, Vector3(size * 0.32, size * 0.28, size * 0.32), Color("6cdcb0"), Color("2a9478"), 7, 4)


## นักพรตวานรหยก: an old jade monkey in saffron, beads round its neck, its staff on its back, a palm that shines.
func jade_monk(s: T) -> void:
	s.rig = "biped"
	s.strike = "punch"
	s.rim = Color("d8ffd8")
	var fur := Color("50b47c")
	var fur_low := Color("22745a")
	var face := Color("ecc8a0")
	var face_low := Color("d09870")
	var robe := Color("e88a2c")
	var robe_low := Color("b04c1c")
	var white := Color("d4dcdc")
	var white_low := Color("98b4b8")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.18, 0.42, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.03, 0), hip + Vector3(side * 0.03, -0.16, 0.02), hip + Vector3(side * 0.04, -0.31, 0)], [Vector2(0.13, 0.13), Vector2(0.115, 0.115), Vector2(0.095, 0.095)], [fur, fur, fur_low], 8)
		for k in 1:
			s.ring(hip + Vector3(side * 0.035, -0.16 - 0.055 * float(k), 0.012), Vector3(0.1 * (float(k) - 1.0), 1, 0), 0.115 - 0.006 * float(k), 0.026, white, white_low, 8, 4)
		s.ball(hip + Vector3(side * 0.05, -0.345, 0.07), Vector3(0.125, 0.075, 0.19), face, face_low, 8, 4)
		s.ball(hip + Vector3(side * 0.05, -0.395, 0.07), Vector3(0.14, 0.03, 0.205), Color("8a4a2c"), Color("5a2c1c"), 8, 4)
		s.tube([hip + Vector3(side * 0.16, -0.36, 0.06), hip + Vector3(side * 0.06, -0.25, 0.14), hip + Vector3(-side * 0.06, -0.36, 0.1)], [Vector2(0.018, 0.034)], [Color("8a4a2c")], 5, Vector3.BACK)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	s.ball(Vector3(0, 0.68, 0), Vector3(0.34, 0.33, 0.29), fur, fur_low, 13, 7)
	s.patch(Vector3(0, 0.68, 0), Vector3(0.34, 0.33, 0.29), -14, 22, T.circle(0.5, 0.5, 14), face, face_low, 0.006, 2)
	# The robe: a skirt, and a sash over the left shoulder.
	_robe(s, [[0.66, 0.345, 0.3, 0, 0, 0, robe], [0.52, 0.36, 0.315, 0, 0.01, 0, robe], [0.36, 0.4, 0.35, 0, 0.04, 0, robe.lerp(robe_low, 0.4)], [0.2, 0.45, 0.4, 0, 0.07, 0.03, robe_low]], 22, 8)
	var rows := []
	for i in 13:
		var t := float(i) / 12.0
		var a := lerpf(-0.55, TAU - 0.55 - 0.001, t) * 1.0
		# A tilted hoop: high on the left shoulder, low at the right hip.
		var x := cos(a)
		var z := sin(a)
		var low_p := Vector3(x * 0.375, 0.68 + x * 0.12, z * 0.325)
		var high_p := Vector3(x * 0.3 + 0.03, 0.86 + x * 0.16 - maxf(-x, 0.0) * 0.08, z * 0.255)
		rows.append([low_p + Vector3(0, -0.1, 0), low_p, low_p.lerp(high_p, 0.55) + Vector3(x, 0, z) * 0.03, high_p])
	_cloth(s, rows, Vector3(0, 0.7, 0), 0.03, robe.lightened(0.05), robe.lightened(0.05), robe_low)
	s.ring(Vector3(0, 0.54, 0), Vector3(0.05, 1, 0), 0.355, 0.045, Color("c8343c"), Color("7c1c2c"), 16, 4, 0.88)
	s.gloss(0.5)
	s.ring(Vector3(0.13, 0.53, 0.325), Vector3(0.3, 0, 1), 0.06, 0.026, Color("8cecc4"), Color("2a9478"), 10, 4)
	s.gloss(0.0)
	s.tuft(Vector3(0.15, 0.48, 0.34), Vector3(0.15, -1, 0.2), Vector3(0, 0, 0.1), 0.24, Vector2(0.05, 0.02), Color("c8343c"), Color("7c1c2c"), Vector3.BACK, 4, 6)
	# Tail.
	var tail := _curve([Vector3(0, 0.46, -0.24), Vector3(0.04, 0.4, -0.52), Vector3(0.18, 0.5, -0.74), Vector3(0.3, 0.76, -0.78), Vector3(0.26, 0.98, -0.66), Vector3(0.12, 0.98, -0.6), Vector3(0.12, 0.84, -0.66)], 13)
	s.flex(["tail", "tail2", "tail3"], "body", tail, [Vector2(0.075, 0.075)], [fur_low, fur_low, fur_low, fur, fur, fur, fur, fur, fur, fur.lightened(0.15)], 7)
	s.bone("tail3")
	s.ball(tail[13], Vector3(0.095, 0.095, 0.095), fur.lightened(0.25), fur, 7, 4)
	# The staff across the back.
	s.bone("chest")
	var a0 := Vector3(-0.62, 0.28, -0.34)
	var a1 := Vector3(0.56, 1.5, -0.42)
	s.gloss(0.45)
	s.limb([a0, a0.lerp(a1, 0.5), a1], [Vector2(0.042, 0.042)], [Color("a83840"), Color("c8484c"), Color("a83840")], 7)
	for k: float in [0.0, 0.93]:
		s.limb([a0.lerp(a1, k), a0.lerp(a1, k + 0.09)], [Vector2(0.062, 0.062)], [GOLD, GOLD_LOW], 8)
	s.ball(a1 + (a1 - a0).normalized() * 0.1, Vector3.ONE * 0.09, Color("8cecc4"), Color("2a9478"), 8, 5)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.32, 0.86, 0)
		var wrist := sh + Vector3(side * 0.22, -0.32, 0.14)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh + Vector3(-side * 0.06, 0.02, 0), sh + Vector3(side * 0.12, -0.13, 0.03), wrist], [Vector2(0.115, 0.115), Vector2(0.1, 0.1), Vector2(0.09, 0.09)], [fur, fur, fur_low], 9, Vector3.BACK)
		if side > 0.0:
			s.tube([sh + Vector3(-0.05, 0.08, 0), sh + Vector3(0.05, 0.02, 0), sh + Vector3(0.15, -0.13, 0.03), sh + Vector3(0.14, -0.12, 0.03)], [Vector2(0.09, 0.09), Vector2(0.145, 0.145), Vector2(0.17, 0.17), Vector2(0.12, 0.12)], [robe.lightened(0.05), robe, robe_low], 10, Vector3.BACK)
		s.gloss(0.4)
		for k in 6:
			var b := TAU * float(k) / 6.0
			s.ball(wrist + Vector3(-side * 0.02, 0.03, -0.01) + Vector3(cos(b) * 0.1, side * cos(b) * 0.05, sin(b) * 0.1), Vector3.ONE * 0.042, Color("b04038"), Color("6c2028"), 5, 3)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.06, 0.03), Vector3(0.115, 0.1, 0.12), fur, fur_low, 8, 5)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.03 + (float(k) - 1.0) * 0.065, -0.1, 0.12), Vector3(0.04, 0.045, 0.06), face, face_low, 7, 5)
		s.ball(wrist + Vector3(-side * 0.08, -0.04, 0.09), Vector3(0.04, 0.04, 0.055), face, face_low, 7, 5)
	s.bone("hand_r")
	s.paint(T.GLOW)
	s.ball(Vector3(-0.56, 0.47, 0.36), Vector3.ONE * 0.085, Color("d8ffe8"), Color("4ce8a8"), 9, 6)
	s.ring(Vector3(-0.56, 0.47, 0.36), Vector3(0.3, 1, 0.3), 0.125, 0.014, Color("d8ffe8"), Color("4ce8a8"), 13, 4)
	s.paint(T.LIT)
	# Head: a heart of a face, round ears, long white brows and a sage's beard.
	s.bone("head", "chest", Vector3(0, 0.98, 0.02))
	var c := Vector3(0, 1.3, 0.04)
	var r := Vector3(0.43, 0.39, 0.39)
	s.ball(c, r, fur.lightened(0.08), fur_low.lightened(0.1), 17, 9)
	for side: float in [-1.0, 1.0]:
		s.bone("ear_" + _tag(side), "head", c + Vector3(side * 0.38, 0.03, -0.02))
		s.ball(c + Vector3(side * 0.47, 0.05, -0.03), Vector3(0.16, 0.17, 0.07), fur.lightened(0.05), fur_low, 10, 5, Basis(Vector3.UP, side * 0.35))
		s.ball(c + Vector3(side * 0.485, 0.045, 0.005), Vector3(0.11, 0.12, 0.055), face, Color("e08878"), 8, 4, Basis(Vector3.UP, side * 0.35))
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 21, 3, T.circle(0.43, 0.46, 18), face, face, 0.012, 3)
	s.patch(c, r, 0, -20, T.circle(0.62, 0.42, 18), face, face_low, 0.014, 3)
	var mc := c + Vector3(0, -0.15, 0.27)
	var mr := Vector3(0.2, 0.13, 0.16)
	s.ball(mc, mr, face.lightened(0.05), face_low, 11, 6)
	s.eyes("head", c, r * 1.02, 24, 3, 0.13, Color("8a4410"), Color("f8b840"))
	s.paint(T.UNLIT)
	s.ball(mc + Vector3(0, 0.075, 0.13), Vector3(0.04, 0.025, 0.025), Color("9c5a48"), Color("9c5a48"), 7, 4)
	s.paint(T.LIT)
	s.line_on(mc, mr, 0, -14, T.arc(0.5, 0.24), 0.013, Color("7a3828"))
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.09, 0.185, 0.355), Vector3(side, 0.32, 0.06), Vector3(side * 0.1, -0.85, -0.18), 0.34, Vector2(0.042, 0.036), white, white_low, Vector3.BACK, 5, 6)
	for k in 3:
		s.tuft(mc + Vector3((float(k) - 1.0) * 0.07, -0.09, 0.07), Vector3((float(k) - 1.0) * 0.35, -1, 0.25), Vector3(0, 0, 0.15), 0.26 if k == 1 else 0.19, Vector2(0.055, 0.045), white, white_low, Vector3.RIGHT, 4, 6)
	for i in 5:
		var t := float(i) / 4.0
		s.tuft(c + Vector3((t - 0.5) * 0.24, 0.36, -0.02), Vector3((t - 0.5) * 1.4, 1, -0.3), Vector3(0, -0.1, -0.35), 0.24 - 0.12 * absf(t - 0.5), Vector2(0.07, 0.06), fur, fur.lightened(0.25), Vector3.RIGHT, 4, 6)
	s.gloss(0.5)
	s.ring(c + Vector3(0, 0.225, 0), Vector3(0, 1, -0.1), 0.355, 0.032, GOLD, GOLD_LOW, 18, 4, 0.95)
	s.gloss(0.0)
	_lotus(s, c + Vector3(0, 0.25, 0.35), Basis(Vector3.RIGHT, 0.95), [[6, 0.8, 0.13, 0.05], [4, 0.35, 0.11, 0.045]], PETAL_PALE, PETAL_TIP, 0.3, 3)
	# The great beads.
	s.bone("chest")
	s.gloss(0.45)
	for i in 14:
		var a := TAU * float(i) / 14.0 + PI * 0.5
		var big := 0.075 if i == 0 else 0.056
		var p := Vector3(cos(a) * 0.29, 0.915 - 0.17 * maxf(sin(a), 0.0), sin(a) * 0.29 + 0.05)
		s.ball(p, Vector3.ONE * big, Color("8cecc4") if i == 0 else (GOLD if i % 5 == 0 else Color("b04038")), Color("2a9478") if i == 0 else (GOLD_LOW if i % 5 == 0 else Color("6c2028")), 7, 4)
	s.gloss(0.0)


## ผึ้งเกสรทองคำ: the queen's own bee, crowned and ruffed, lotus buds for feelers, pollen in its arms.
func gold_bee(s: T) -> void:
	s.rig = "fly"
	s.rim = Color("fff0b8")
	var gold := Color("f0b434")
	var gold_low := Color("c87c1c")
	var band := Color("7a3a2c")
	var fluff := Color("e8d8b4")
	var fluff_low := Color("c8a070")
	# The abdomen: honey and amber bands, tucked under, a lance at its end.
	s.bone("tail", "body", Vector3(0, 0.82, -0.16))
	var path := _curve([Vector3(0, 0.9, -0.06), Vector3(0, 0.76, -0.3), Vector3(0, 0.52, -0.48), Vector3(0, 0.28, -0.5), Vector3(0, 0.1, -0.4)], 16)
	var radii := []
	var tones := []
	for i in 17:
		var h := float(i) / 16.0
		var w := 0.36 * pow(maxf(sin(PI * (0.24 + 0.74 * h)), 0.0), 0.75) + 0.012
		radii.append(Vector2(w, w * 1.05))
		tones.append(band if i in [4, 5, 8, 9, 12, 13] else gold.lerp(gold_low, h * 0.7))
	s.gloss(0.35)
	s.tube(path, radii, tones, 18)
	s.gloss(0.6)
	s.spike(Vector3(0, 0.13, -0.42), Vector3(0, -0.75, 0.55), Vector3(0, 0.05, 0.25), 0.3, 0.06, CORONA, CORONA_TIP, 4, 7)
	s.ring(Vector3(0, 0.12, -0.41), Vector3(0, -0.75, 0.6), 0.07, 0.024, GOLD, GOLD_LOW, 11, 4)
	s.gloss(0.0)
	s.bone("body")
	s.ball(Vector3(0, 0.92, 0), Vector3(0.3, 0.29, 0.28), fluff, fluff_low, 14, 9)
	# The royal ruff, two rows.
	for row in 2:
		for i in 13:
			var a := TAU * (float(i) + 0.5 * float(row)) / 13.0
			var out := Vector3(cos(a), 0, sin(a))
			_petal(s, Vector3(0, 1.06 - 0.05 * float(row), 0.04) + out * 0.14, out + Vector3(0, -0.12 - 0.5 * float(row), 0), Vector3(0, -0.25, 0), Vector3(0, 1, 0) + out * 0.3, 0.33, 0.1, fluff if row == 1 else PETAL_PALE, fluff.lightened(0.1) if row == 1 else PETAL, 0.3, 4, 6)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.22, 0.86, 0.14)
		s.bone("arm_" + _tag(side), "body", sh)
		s.tube(_curve([sh, sh + Vector3(side * 0.11, -0.07, 0.09), sh + Vector3(side * 0.06, -0.12, 0.22), sh + Vector3(-side * 0.08, -0.12, 0.28)], 6), [Vector2(0.05, 0.05)], [band.lightened(0.1), band], 7, Vector3.UP)
		s.ball(sh + Vector3(-side * 0.08, -0.12, 0.28), Vector3(0.07, 0.065, 0.065), GOLD, GOLD_LOW, 8, 5)
		var hip := Vector3(side * 0.16, 0.7, 0.04)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip, hip + Vector3(side * 0.08, -0.16, 0.06), hip + Vector3(side * 0.07, -0.3, 0.02)], [Vector2(0.055, 0.055), Vector2(0.05, 0.05), Vector2(0.04, 0.04)], [band.lightened(0.1), band, band.darkened(0.1)], 8)
		s.ball(hip + Vector3(side * 0.09, -0.27, 0.03), Vector3(0.095, 0.105, 0.095), Color("f8a0b8"), Color("e0608c"), 9, 6)
		# Wings of petal glass, veined with gold.
		var root := Vector3(side * 0.12, 1.06, -0.2)
		s.bone("buzz_" + _tag(side), "body", root)
		for k: Array in [[0.75, 1.0, 0.25], [0.02, 0.72, 0.18]]:
			var dir := Vector3(side, k[0], -0.35).normalized()
			_petal(s, root, dir, Vector3(0, 0.06, -0.05), Vector3(side * 0.35, 0, 1), k[1], k[2], Color("a4dce0"), Color("dce8f0"), 0.06, 7, 6)
			for v: float in [-0.35, 0.0, 0.35]:
				var up := dir.cross(Vector3(side * 0.35, 0, 1).normalized()).normalized()
				s.tube([root, root + dir * float(k[1]) * 0.42 + up * v * float(k[2]) * 1.3 + Vector3(0, 0.01, -0.01), root + dir * float(k[1]) * 0.8 + up * v * float(k[2]) * 1.5 + Vector3(0, 0.035, -0.03)], [Vector2(0.012, 0.024), Vector2(0.01, 0.024), Vector2(0.003, 0.012)], [GOLD], 5, Vector3.BACK)
	# The ball of golden pollen it carries.
	s.bone("body")
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.74, 0.42), Vector3(0.125, 0.125, 0.125), CORONA_TIP, CORONA, 11, 7)
	s.paint(T.LIT)
	for i in 6:
		var a := TAU * float(i) / 6.0
		_petal(s, Vector3(0, 0.64, 0.42) + Vector3(cos(a), 0, sin(a)) * 0.04, Vector3(cos(a), 0.55, sin(a)), Vector3(-cos(a) * 0.3, 0.45, -sin(a) * 0.3), Vector3(-cos(a) * 0.5, 1, -sin(a) * 0.5), 0.2, 0.075, PETAL_TIP, PETAL_PALE, 0.25, 4, 6)
	s.bone("head", "body", Vector3(0, 1.08, 0.06))
	var c := Vector3(0, 1.4, 0.12)
	var r := Vector3(0.45, 0.4, 0.4)
	s.ball(c, r, gold.lightened(0.06), gold_low.lightened(0.1), 22, 12)
	s.patch(c, r, 0, -12, PackedVector2Array([Vector2(0, 0.3), Vector2(-0.3, 0.52), Vector2(-0.66, 0.44), Vector2(-0.82, 0.08), Vector2(-0.68, -0.32), Vector2(-0.34, -0.55), Vector2(0, -0.62), Vector2(0.34, -0.55), Vector2(0.68, -0.32), Vector2(0.82, 0.08), Vector2(0.66, 0.44), Vector2(0.3, 0.52)]), fluff.lightened(0.05), fluff_low.lightened(0.15), 0.01, 4)
	s.eyes("head", c, r * 1.01, 27, -5, 0.15, Color("8a3a14"), Color("ffb03c"))
	s.cheeks(c, r * 1.01, 45, -22, 0.12, Color("f08890"))
	s.mouth(c, r * 1.01, 0, -21, 0.1, 0.12)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_feeler_" + _tag(side), "head", c + Vector3(side * 0.2, 0.32, 0.12))
		var tip := c + Vector3(side * 0.5, 0.66, 0.26)
		s.tube(_curve([c + Vector3(side * 0.2, 0.3, 0.12), c + Vector3(side * 0.3, 0.52, 0.18), c + Vector3(side * 0.42, 0.63, 0.24), tip], 6), [Vector2(0.026, 0.026)], [band], 6)
		s.ball(tip + Vector3(side * 0.05, 0.02, 0.02), Vector3(0.07, 0.07, 0.07), PETAL, PETAL_TIP, 9, 5)
		for k in 5:
			var a := TAU * float(k) / 5.0
			_petal(s, tip + Vector3(side * 0.03, 0, 0.01), Vector3(side * 0.8, 0.5 + cos(a) * 0.55, sin(a) * 0.6 + 0.2), Vector3(0, 0.1, 0), Vector3(side * 0.4, cos(a), sin(a)), 0.15, 0.042, PETAL, PETAL_PALE, 0.35, 3, 5)
	s.bone("head")
	s.crown(c + Vector3(0, 0.33, -0.02), 0.225, 0.3, GOLD, GOLD_LOW, Color("e83c78"), 5)


## โกเลมพิทักษ์วิหาร: a temple that woke up. Tiered jade roofs for a helm, a lit shrine in its chest, fists of stone.
func temple_guardian(s: T) -> void:
	s.rig = "float"
	s.strike = "slam"
	s.rim = Color("fff0c0")
	var stone := Color("c4b08c")
	var stone_low := Color("84705c")
	var pale := Color("d8c8a4")
	var tile := Color("34a074")
	var tile_low := Color("1a6450")
	var light := Color("8cffd8")
	# The plinth: a lotus base upside down, light pouring under it.
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), 0, sin(a) * 0.88)
		_petal(s, Vector3(0, 0.56, 0) + out * 0.28, out + Vector3(0, -0.75, 0), Vector3(0, 0.3, 0) + out * 0.1, out + Vector3(0, 0.8, 0), 0.36, 0.115, GOLD if i % 2 == 0 else pale, GOLD_LOW if i % 2 == 0 else PETAL, 0.35, 4, 6)
	s.gloss(0.3)
	s.ring(Vector3(0, 0.58, 0), Vector3.UP, 0.36, 0.06, GOLD, GOLD_LOW, 18, 4, 0.88)
	s.gloss(0.0)
	s.ball(Vector3(0, 0.44, 0), Vector3(0.3, 0.2, 0.27), stone, stone_low, 11, 5)
	s.paint(T.GLOW)
	s.spike(Vector3(0, 0.34, 0), Vector3.DOWN, Vector3.ZERO, 0.3, 0.17, light, Color("38d8a4"), 4, 9)
	s.paint(T.LIT)
	s.bone("spin_stones", "body", Vector3(0, 0.2, 0))
	for i in 5:
		var a := TAU * float(i) / 5.0
		_slab(s, Vector3(cos(a) * 0.5, 0.2 + 0.09 * float(i % 2), sin(a) * 0.5), Vector3(0.085, 0.07, 0.075) * (1.0 + 0.3 * float(i % 3)), stone, stone_low, Basis(Vector3(0.5, 1, 0.2).normalized(), a * 2.0), 0.5, 8, 4)
	# The body of the shrine.
	s.bone("chest", "body", Vector3(0, 0.62, 0))
	_slab(s, Vector3(0, 0.96, 0), Vector3(0.52, 0.4, 0.38), stone, stone_low, Basis(), 0.4, 19, 9)
	_slab(s, Vector3(0, 1.3, 0), Vector3(0.6, 0.09, 0.44), pale, stone_low, Basis(), 0.3, 16, 6)
	s.gloss(0.4)
	_slab(s, Vector3(0, 1.21, 0), Vector3(0.545, 0.035, 0.405), GOLD, GOLD_LOW, Basis(), 0.3, 16, 4)
	_slab(s, Vector3(0, 0.65, 0), Vector3(0.5, 0.045, 0.37), GOLD, GOLD_LOW, Basis(), 0.3, 16, 4)
	# The lit doorway: a pointed arch with a lotus in it.
	var arch := PackedVector2Array([Vector2(-0.2, -0.24), Vector2(0.2, -0.24), Vector2(0.21, 0.02), Vector2(0.15, 0.13), Vector2(0.06, 0.2), Vector2(0, 0.3), Vector2(-0.06, 0.2), Vector2(-0.15, 0.13), Vector2(-0.21, 0.02)])
	s.plate(arch, Transform3D(Basis(), Vector3(0, 0.92, 0.385)), 0.07, GOLD.lightened(0.1), GOLD_LOW, GOLD)
	s.gloss(0.0)
	var inner := PackedVector2Array()
	for p in arch:
		inner.append(p * 0.76)
	s.paint(T.GLOW)
	s.plate(inner, Transform3D(Basis(), Vector3(0, 0.915, 0.392)), 0.07, Color("2c9c80"), Color("8cffd8"), light)
	s.paint(T.LIT)
	for k: Array in [[0.0, 0.2, 0.05], [-0.6, 0.17, 0.045], [0.6, 0.17, 0.045], [-1.15, 0.14, 0.04], [1.15, 0.14, 0.04]]:
		_petal(s, Vector3(0, 0.79, 0.44), Vector3(sin(k[0]), cos(k[0]), 0.1), Vector3(0, 0.1, 0), Vector3.BACK, k[1], k[2], PETAL, PETAL_PALE, 0.4, 4, 6)
	for side: float in [-1.0, 1.0]:
		# Carved bands and moss on the flanks.
		_slab(s, Vector3(side * 0.37, 0.94, 0.355), Vector3(0.05, 0.27, 0.045), pale, stone, Basis(), 0.35, 10, 4)
		s.gloss(0.4)
		s.ball(Vector3(side * 0.37, 1.23, 0.4), Vector3(0.07, 0.05, 0.05), GOLD, GOLD_LOW, 7, 4)
		s.gloss(0.0)
		var sh := Vector3(side * 0.62, 1.2, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.paint(T.GLOW)
		s.ball(sh + Vector3(side * 0.08, -0.06, 0), Vector3.ONE * 0.13, light, Color("38d8a4"), 8, 5)
		s.ball(sh + Vector3(side * 0.24, -0.38, 0.08), Vector3.ONE * 0.1, light, Color("38d8a4"), 8, 5)
		s.paint(T.LIT)
		_slab(s, sh + Vector3(side * 0.14, 0.04, 0), Vector3(0.23, 0.15, 0.23), stone.lightened(0.05), stone_low, Basis(Vector3.BACK, -side * 0.22), 0.42, 14, 6)
		_roof(s, sh + Vector3(side * 0.155, 0.17, 0), Basis(Vector3.BACK, -side * 0.22), 0.27, 0.19, 0.07, tile, tile_low, 2)
		_slab(s, sh + Vector3(side * 0.21, -0.23, 0.05), Vector3(0.13, 0.1, 0.13), stone, stone_low, Basis(Vector3.BACK, side * 0.15), 0.5, 10, 4)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), sh + Vector3(side * 0.25, -0.38, 0.08))
		var fist := sh + Vector3(side * 0.28, -0.62, 0.12)
		_slab(s, fist, Vector3(0.23, 0.2, 0.23), stone.lightened(0.04), stone_low, Basis(Vector3.UP, side * 0.1), 0.45, 14, 7)
		s.gloss(0.4)
		_slab(s, fist + Vector3(0, 0.17, 0), Vector3(0.235, 0.045, 0.235), GOLD, GOLD_LOW, Basis(Vector3.UP, side * 0.1), 0.35, 13, 4)
		s.gloss(0.0)
		for k in 3:
			_slab(s, fist + Vector3((float(k) - 1.0) * 0.145, -0.04, 0.21), Vector3(0.068, 0.11, 0.065), pale, stone_low, Basis(), 0.5, 8, 4)
		_slab(s, fist + Vector3(-side * 0.22, -0.02, 0.13), Vector3(0.06, 0.08, 0.09), pale, stone_low, Basis(), 0.5, 8, 4)
	# The head under its roofs.
	s.bone("head", "chest", Vector3(0, 1.36, 0.02))
	var c := Vector3(0, 1.68, 0.06)
	_slab(s, Vector3(0, 1.4, 0.02), Vector3(0.27, 0.09, 0.24), stone, stone_low, Basis(), 0.5, 11, 4)
	_slab(s, c, Vector3(0.43, 0.31, 0.35), pale, stone, Basis(), 0.45, 18, 9)
	s.paint(T.UNLIT)
	_slab(s, c + Vector3(0, 0.0, 0.31), Vector3(0.345, 0.195, 0.055), Color("2c4c4c"), Color("1c3438"), Basis(), 0.45, 16, 6)
	s.paint(T.LIT)
	s.eyes("head", c + Vector3(0, 0.0, -0.34), Vector3(0.72, 0.72, 0.715), 12.5, 0, 0.15, Color("c8740c"), Color("ffe070"), "cute", stone, 0.92)
	s.gloss(0.4)
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.01, -0.225, 0.37), Vector3(side, -0.45, 0.05), Vector3(0, 0.7, 0), 0.32, Vector2(0.045, 0.04), GOLD, CORONA_TIP, Vector3.BACK, 6, 6)
		_slab(s, c + Vector3(side * 0.45, -0.02, 0), Vector3(0.05, 0.15, 0.1), GOLD, GOLD_LOW, Basis(), 0.5, 10, 4)
	s.gloss(0.0)
	_roof(s, c + Vector3(0, 0.31, -0.03), Basis(), 0.55, 0.26, 0.18, tile, tile_low, 1)
	_slab(s, c + Vector3(0, 0.53, -0.03), Vector3(0.27, 0.07, 0.25), pale, stone, Basis(), 0.4, 13, 4)
	_roof(s, c + Vector3(0, 0.57, -0.03), Basis(), 0.38, 0.2, 0.12, tile.lightened(0.05), tile_low, 1)
	s.gloss(0.5)
	s.loft([{"c": c + Vector3(0, 0.71, -0.03), "u": Vector3(0.15, 0, 0), "w": Vector3(0, 0, 0.15), "col": GOLD_LOW}, {"c": c + Vector3(0, 0.76, -0.03), "u": Vector3(0.16, 0, 0), "w": Vector3(0, 0, 0.16), "col": GOLD}, {"c": c + Vector3(0, 0.81, -0.03), "u": Vector3(0.09, 0, 0), "w": Vector3(0, 0, 0.09), "col": GOLD}, {"c": c + Vector3(0, 0.86, -0.03), "u": Vector3(0.12, 0, 0), "w": Vector3(0, 0, 0.12), "col": GOLD}, {"c": c + Vector3(0, 0.93, -0.03), "u": Vector3(0.05, 0, 0), "w": Vector3(0, 0, 0.05), "col": GOLD}, {"c": c + Vector3(0, 1.13, -0.03), "u": Vector3(0.004, 0, 0), "w": Vector3(0, 0, 0.004), "col": CORONA_TIP}], 12)
	s.gloss(0.0)
	# A lotus that took root on its shoulder.
	s.bone("chest")
	s.ball(Vector3(0.36, 1.36, 0.22), Vector3(0.18, 0.05, 0.14), LEAF, LEAF_LOW, 10, 4)
	_lotus(s, Vector3(0.37, 1.39, 0.25), Basis(Vector3.RIGHT, 0.35), [[7, 0.85, 0.17, 0.055], [5, 0.4, 0.15, 0.05]], PETAL_PALE, PETAL_TIP, 0.25, 4)


## A tiled temple roof on `c`: square, its corners sweeping up, a gilded eave and finials.
func _roof(s: T, c: Vector3, turn: Basis, half: float, rise: float, flare: float, tile: Color, low: Color, fine: int) -> void:
	var sides := 24 if fine == 1 else 16
	var rows := [[0.9, -0.05, low.darkened(0.3)], [1.0, -0.035, GOLD_LOW], [1.03, 0.0, GOLD], [0.97, 0.025, GOLD], [0.93, 0.02, low], [0.74, 0.22, tile], [0.54, 0.55, tile], [0.4, 0.9, tile.lightened(0.1)], [0.38, 1.0, GOLD], [0.02, 1.02, GOLD]]
	var base := s.verts.size()
	for r: Array in rows:
		var k: float = r[0]
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var sq := 1.0 / maxf(maxf(absf(cos(a)), absf(sin(a))), 0.01)
			var corner := pow(clampf((sq - 1.0) / 0.4142, 0.0, 1.0), 1.6)
			var reach := pow(clampf((k - 0.38) / 0.62, 0.0, 1.0), 1.5)
			var R := half * k * (lerpf(1.0, sq, 0.86) + corner * 0.1 * reach)
			var y := (float(r[1]) * rise if float(r[1]) > 0.03 else float(r[1])) + corner * flare * reach
			s.verts.append(c + turn * Vector3(cos(a) * R, y, sin(a) * R))
			var rib := 0.1 if j % 2 == 0 and float(r[1]) > 0.02 and float(r[1]) < 0.95 else 0.0
			s.cols.append((r[2] as Color).lightened(rib))
	var n := sides + 1
	for i in rows.size():
		for j in n:
			var ta := s.verts[base + i * n + (j + 1) % sides] - s.verts[base + i * n + (j - 1 + sides) % sides]
			var ts := s.verts[base + mini(i + 1, rows.size() - 1) * n + j] - s.verts[base + maxi(i - 1, 0) * n + j]
			var q := ts.cross(ta).normalized()
			if q.dot(s.verts[base + i * n + j] - (c + turn * Vector3(0, -0.3 if i > 1 else 0.4, 0))) < 0.0:
				q = -q
			s.norms.append(q)
	for i in rows.size() - 1:
		for j in sides:
			var p := base + i * n + j
			s.idx.append_array([p, p + n, p + 1, p + 1, p + n, p + n + 1])
	s.gloss(0.5)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * float(i)
		var out := Vector3(cos(a), 0, sin(a))
		s.spike(c + turn * (out * half * 1.4 + Vector3(0, flare * 0.95, 0)), turn * (out + Vector3(0, 0.45, 0)), turn * (Vector3(0, 0.9, 0) - out * 0.3), half * 0.4, half * 0.085, GOLD, CORONA_TIP, 4, 6)
	s.gloss(0.0)


## ออเรเลีย: the winged queen of the star lotus. Six wings of petals, a star for a halo, a face at peace.
func lotus_seraph(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff0d0")
	s.rim_amount = 0.45
	var skin := Color("ecc8b4")
	var skin_low := Color("d49c98")
	var gown := Color("d8d4cc")
	var gown_low := Color("a4b8c4")
	var hair := Color("6e68cc")
	var hair_low := Color("4640a0")
	# The gown: a long bell that opens into a hanging lotus.
	s.bone("chest", "body", Vector3(0, 1.05, 0))
	s.bone("body")
	var first := s.verts.size()
	_robe(s, [[1.52, 0.13, 0.12, 0, 0, 0, gown], [1.44, 0.24, 0.19, 0, 0, 0, gown], [1.28, 0.27, 0.22, 0, 0, 0, gown], [1.1, 0.21, 0.18, 0, 0, 0, gown], [0.98, 0.25, 0.22, 0, 0.01, 0, gown], [0.76, 0.36, 0.32, -0.01, 0.03, 0, gown], [0.5, 0.42, 0.38, -0.02, 0.05, 0, gown.lerp(gown_low, 0.6)], [0.3, 0.4, 0.36, -0.03, 0.08, 0, gown_low]], 28, 8)
	s.soften(first, "body", "chest", Vector3(0, 0.98, 0), Vector3(0, 1.16, 0))
	for i in 9:
		var a := TAU * (float(i) + 0.5) / 9.0
		var out := Vector3(cos(a), 0, sin(a))
		_petal(s, Vector3(0, 0.62, -0.02) + out * 0.26, out * 0.75 + Vector3(0, -0.85, 0), out * 0.28 + Vector3(0, 0.1, 0), out + Vector3(0, 0.5, 0), 0.66, 0.2, PETAL_PALE, PETAL_TIP, 0.16, 4, 6)
	for i in 9:
		var a := TAU * float(i) / 9.0
		var out := Vector3(cos(a), 0, sin(a))
		_petal(s, Vector3(0, 0.98, 0) + out * 0.17, out * 0.55 + Vector3(0, -0.9, 0), out * 0.2, out + Vector3(0, 0.3, 0), 0.5, 0.13, JADE.lightened(0.15), JADE_LOW.lightened(0.1), 0.18, 4, 6)
	s.paint(T.GLOW)
	s.spike(Vector3(0, 0.36, -0.02), Vector3.DOWN, Vector3.ZERO, 0.5, 0.2, CORONA_TIP, CORONA, 5, 10)
	s.paint(T.LIT, 0.5)
	s.ring(Vector3(0, 1.02, 0), Vector3.UP, 0.225, 0.04, GOLD, GOLD_LOW, 16, 4, 0.88)
	s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 1.05, 0))
	_lotus(s, Vector3(0, 1.03, 0.2), Basis(Vector3.RIGHT, 1.35), [[7, 0.85, 0.15, 0.055], [5, 0.4, 0.12, 0.042]], PETAL_PALE, PETAL_TIP, 0.25, 4)
	# A collar of gold petals, a rose-coloured heart-stone.
	for i in 11:
		var a := TAU * float(i) / 11.0 + PI * 0.5
		var out := Vector3(cos(a), 0, sin(a) * 0.85)
		_petal(s, Vector3(0, 1.5, 0) + out * 0.1, out + Vector3(0, -0.5, 0), Vector3(0, -0.15, 0), Vector3(0, 1, 0) + out * 0.5, 0.25, 0.07, GOLD_LOW.lightened(0.1), CORONA_TIP, 0.25, 4, 6)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.34, 0.215), Vector3(0.05, 0.065, 0.035), Color("ffd8ec"), Color("ff5c9c"), 8, 5)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.24, 1.42, 0.01)
		var elbow := sh + Vector3(side * 0.2, -0.2, 0.04)
		var wrist := sh + Vector3(side * 0.42, -0.12, 0.26)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh, elbow, wrist], [Vector2(0.08, 0.08), Vector2(0.07, 0.07), Vector2(0.05, 0.05)], [skin, skin, skin_low], 8, Vector3.UP)
		s.ball(sh + Vector3(side * 0.03, 0.0, 0), Vector3(0.12, 0.1, 0.11), GOLD, GOLD_LOW, 10, 5)
		# A sash of jade silk trailing from the elbow.
		s.tuft(elbow + Vector3(0, 0.02, -0.02), Vector3(side * 0.35, -1, -0.15), Vector3(side * 0.35, 0.25, -0.1), 0.95, Vector2(0.085, 0.02), JADE.lightened(0.2), JADE_LOW.lightened(0.15), Vector3(-side * 0.3, 0, 1), 7, 6)
		s.ring(elbow, Vector3(side * 0.6, -0.2, 0.7), 0.08, 0.034, JADE.lightened(0.25), JADE, 10, 4)
		s.gloss(0.5)
		s.ring(elbow.lerp(wrist, 0.9), wrist - elbow, 0.062, 0.022, GOLD, GOLD_LOW, 10, 4)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.03, 0, 0.04), Vector3(0.065, 0.045, 0.07), skin, skin_low, 8, 4)
		for k in 3:
			var f := float(k) - 1.0
			s.limb([wrist + Vector3(side * 0.05, 0.0, 0.07), wrist + Vector3(side * (0.09 + f * 0.05), 0.02, 0.15 - absf(f) * 0.02)], [Vector2(0.022, 0.022), Vector2(0.016, 0.016)], [skin, skin_low], 6, Vector3.UP)
		# A star-lotus floating over each palm.
		_lotus(s, wrist + Vector3(side * 0.07, 0.1, 0.1), Basis(), [[6, 0.75, 0.16, 0.055]], PETAL_PALE, PETAL_TIP, 0.25, 4)
		s.paint(T.GLOW)
		s.plate(T.star(4, 0.12, 0.04), Transform3D(Basis(), wrist + Vector3(side * 0.07, 0.25, 0.1)), 0.04, CORONA_TIP, CORONA, CORONA, 0.03)
		s.paint(T.LIT)
		# Six wings: three great fans a side.
		for w in 3:
			var joint: String = ["wing_", "wing2_", "sway_wing_"][w] + _tag(side)
			var root := Vector3(side * 0.1, [1.4, 1.26, 1.12][w], [-0.2, -0.26, -0.2][w])
			s.bone(joint, "chest", root)
			var from: float = [84.0, 24.0, -34.0][w]
			var to: float = [43.0, -13.0, -66.0][w]
			var long: float = [1.5, 1.4, 0.95][w]
			for i in 4:
				var t := float(i) / 3.0
				var a := deg_to_rad(lerpf(from, to, t))
				var dir := Vector3(side * cos(a), sin(a), -0.28 - 0.05 * float(i % 2))
				_petal(s, root + dir * 0.05, dir, Vector3(side * 0.05, -0.05, 0.06), Vector3(side * 0.2, 0, 1), long * (0.78 + 0.22 * sin(PI * (0.25 + 0.6 * t))), 0.23 if w < 2 else 0.16, [PETAL_PALE, Color("f0dca8"), PETAL_PALE][w], [PETAL_TIP, Color("f07cae"), Color("c0408c")][w], 0.09, 6, 6)
			for i in 3:
				var t := (float(i) + 0.5) / 3.0
				var a := deg_to_rad(lerpf(from, to, t))
				var dir := Vector3(side * cos(a), sin(a), -0.2)
				_petal(s, root + Vector3(0, 0, 0.05) + dir * 0.03, dir, Vector3(0, 0, 0.05), Vector3(side * 0.2, 0, 1), long * 0.55, 0.13, GOLD, Color("f8e4b0"), 0.14, 4, 6)
	# Long hair behind.
	s.bone("head", "chest", Vector3(0, 1.52, 0.0))
	var c := Vector3(0, 1.86, 0.04)
	var r := Vector3(0.4, 0.385, 0.37)
	s.tube([Vector3(0, 1.44, 0), Vector3(0, 1.62, 0.02)], [Vector2(0.085, 0.085)], [skin_low], 8)
	s.bone("sway_hair", "head", c + Vector3(0, 0, -0.3))
	for i in 7:
		var u := float(i) / 3.0 - 1.0
		s.tuft(c + Vector3(u * 0.3, 0.26 - absf(u) * 0.08, -0.24 + u * u * 0.14), Vector3(u * 0.3, -1, -0.38), Vector3(-u * 0.1, 0, 0.18), 1.15 - 0.25 * absf(u), Vector2(0.14, 0.1), hair, Color("e890cc"), Vector3.BACK, 7, 6)
	s.bone("head")
	s.ball(c, r, skin, skin_low.lightened(0.15), 18, 10)
	_lune(s, c + Vector3(0, 0.01, -0.02), r * 1.07, 62.0, 298.0, hair, hair_low, Basis(), 12, 7)
	for o: float in [-1.0, 1.0]:
		_lock(s, c, r, [[o * -3.0, 74, 0.04], [o * 20.0, 48, 0.05], [o * 44.0, 28, 0.05], [o * 60.0, 0, 0.045]], 0.12, 0.04, hair, hair_low.lightened(0.15), 7, 0.7)
		_lock(s, c, r, [[o * 20.0, 80, 0.05], [o * 50.0, 50, 0.06], [o * 68.0, 20, 0.06], [o * 76.0, -20, 0.05]], 0.14, 0.045, hair, hair_low, 7, 0.7)
		s.bone("sway_lock_" + _tag(o), "head", c + Vector3(o * 0.36, 0, 0.08))
		s.tuft(c + Vector3(o * 0.36, 0.04, 0.09), Vector3(o * 0.22, -1, 0.12), Vector3(-o * 0.12, 0, 0.14), 0.78, Vector2(0.085, 0.065), hair, Color("e890cc"), Vector3.BACK, 5, 6)
		s.bone("head")
	s.eyes("head", c, r, 25, -9, 0.132, Color("985a14"), Color("ffd880"), "cute", skin, 0.86)
	s.cheeks(c, r, 43, -25, 0.1, Color("f08c98"))
	s.line_on(c, r, 0, -29, T.arc(0.09, 0.07), 0.012, Color("b04860"))
	for o: float in [-1.0, 1.0]:
		s.line_on(c, r, o * 25, 11, PackedVector2Array([Vector2(-0.16, 0.0 if o > 0.0 else -0.05), Vector2(-0.05, 0.035), Vector2(0.06, 0.035), Vector2(0.16, -0.05 if o > 0.0 else 0.0)]), 0.013, hair_low.darkened(0.15))
	# Tiara: a lotus of gold, a star on the brow.
	s.gloss(0.5)
	s.ring(c + Vector3(0, 0.235, -0.02), Vector3(0, 1, -0.22), 0.355, 0.026, GOLD, GOLD_LOW, 18, 4, 0.95)
	for k: Array in [[0.0, 0.34, 0.075], [0.38, 0.27, 0.062], [-0.38, 0.27, 0.062], [0.76, 0.2, 0.052], [-0.76, 0.2, 0.052]]:
		_petal(s, c + Vector3(sin(k[0]) * 0.34, 0.29 - absf(k[0]) * 0.03, cos(k[0]) * 0.31), Vector3(sin(k[0]) * 0.55, 1, 0.22), Vector3(0, 0, -0.15), Vector3(sin(k[0]), 0.2, cos(k[0])), k[1], k[2], GOLD_LOW.lightened(0.1), CORONA_TIP, 0.35, 4, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c + Vector3(0, 0.3, 0.36), Vector3(0.05, 0.06, 0.04), Color("ffd8ec"), Color("ff5c9c"), 8, 5)
	# The halo: a ring, a great star behind it.
	s.bone("sway_halo", "chest", Vector3(0, 1.9, -0.4))
	var h := Vector3(0, 2.02, -0.42)
	s.ring(h, Vector3.BACK, 0.62, 0.03, CORONA_TIP, CORONA, 25, 4)
	s.ring(h, Vector3.BACK, 0.5, 0.012, Color("ffc0dc"), Color("ff7cb0"), 18, 4)
	for i in 8:
		var a := PI * 0.5 + TAU * float(i) / 8.0
		var out := Vector3(cos(a), sin(a), 0)
		var l := 0.36 if i % 2 == 0 else 0.2
		s.plate(PackedVector2Array([Vector2(-0.075, 0), Vector2(0, -0.07), Vector2(0.075, 0), Vector2(0, l)]), Transform3D(Basis(out.cross(Vector3.BACK), out, Vector3.BACK), h + out * 0.64), 0.04, CORONA_TIP, CORONA, CORONA, 0.02)
	# Little stars in orbit.
	s.bone("spin_stars", "body", Vector3(0, 0.7, 0))
	for i in 3:
		var a := TAU * float(i) / 3.0
		s.plate(T.star(5, 0.1, 0.044), Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 0.95, 0.55 + 0.12 * float(i % 2), sin(a) * 0.95)), 0.04, CORONA_TIP, CORONA, CORONA, 0.035)
	s.paint(T.LIT)
