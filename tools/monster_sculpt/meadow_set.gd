extends RefCounted
## The sunny starter meadow (a sprouting cyclops jelly, an angry junglefowl, a dart frog, a naughty
## toadstool, a cactus under a sombrero, the mushroom king) and the dark forest (a poison bee, an orc
## in a beast's skull, a ninja of shadow, a violet ghost).
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["green_slime", "wild_chicken", "yellow_frog", "mush_baby", "cactus_hat", "mush_king", "poison_bee", "skull_orc", "shadow_ninja", "ghost"]


# --- shared shapes ---------------------------------------------------------------------------

## A skin from `f`(turn 0..1, row 0..1) -> [point, colour], smooth normals. The rows climb; for a
## skin whose rows run down (or a lining) `flip` turns it outside out.
func _grid(s: T, around: int, rows: int, f: Callable, flip := false) -> void:
	var base := s.verts.size()
	var e := 0.004
	for i in rows + 1:
		var v := float(i) / float(rows)
		for j in around + 1:
			var u := float(j) / float(around)
			var here: Array = f.call(u, v)
			var du: Vector3 = (f.call(u + e, v)[0] as Vector3) - (f.call(u - e, v)[0] as Vector3)
			var dv: Vector3 = (f.call(u, minf(v + e, 1.0))[0] as Vector3) - (f.call(u, maxf(v - e, 0.0))[0] as Vector3)
			var n := du.cross(dv) if flip else dv.cross(du)
			if n.length_squared() < 1e-14:
				n = Vector3.UP if v > 0.5 else Vector3.DOWN
			s.verts.append(here[0])
			s.norms.append(n.normalized())
			s.cols.append(here[1])
	for i in rows:
		for j in around:
			var p := base + i * (around + 1) + j
			s.idx.append_array([p, p + around + 1, p + 1, p + 1, p + around + 1, p + around + 2])


## A lathe: rows of [height, radius, colour] about the upright through `at`, tilted by `turn`. Unlike
## loft() it also lights skins that open upward (a hat's brim) from the right side.
func _lathe(s: T, rows: Array, at: Vector3, turn: Basis, sides: int) -> void:
	var last := rows.size() - 1
	_grid(s, sides, last, func(u: float, v: float) -> Array:
		var k := clampi(int(v * last + 0.0001), 0, last - 1)
		var h := v * last - float(k)
		var a := u * TAU
		var rr := lerpf(rows[k][1], rows[k + 1][1], h)
		return [at + turn * Vector3(cos(a) * rr, lerpf(rows[k][0], rows[k + 1][0], h), sin(a) * rr), (rows[k][2] as Color).lerp(rows[k + 1][2], h)])


## A curved leaf (or petal, or feather): `normal` its face, `fall` where its tip bends.
func _leaf(s: T, root: Vector3, dir: Vector3, fall: Vector3, length: float, width: float, from: Color, to: Color, normal: Vector3, rib := Color.TRANSPARENT, blunt := 0.75, steps := 7) -> void:
	var path := []
	var radii := []
	var tones := []
	var vein := []
	dir = dir.normalized()
	var side := dir.cross(normal).normalized()
	var face := side.cross(dir).normalized()
	for i in steps + 1:
		var h := float(i) / float(steps)
		var p := root + (dir * h + fall * h * h) * length
		path.append(p)
		var w := width * (sin(PI * pow(h, blunt)) * 0.95 + 0.06 * (1.0 - h)) + 0.001
		radii.append(Vector2(w, minf(w * 0.4, width * 0.16)))
		tones.append(from.lerp(to, h))
		if h < 0.9:
			vein.append(p + face * minf(w * 0.4, width * 0.16) * 1.1)
	s.tube(path, radii, tones, 8, face)
	if rib.a > 0.0:
		s.tube(vein, [Vector2.ONE * width * 0.09, Vector2.ONE * width * 0.09, Vector2.ONE * width * 0.07, Vector2.ONE * width * 0.05, Vector2.ONE * width * 0.02], [rib], 4, face)


func _turned(rings: Array, turn: Basis, about: Vector3) -> Array:
	for r: Dictionary in rings:
		r.c = about + turn * ((r.c as Vector3) - about)
		r.u = turn * (r.u as Vector3)
		r.w = turn * (r.w as Vector3)
	return rings


## Round rings [height, radius, colour] about the upright through c.
func _rings(c: Vector3, rows: Array, deep := 1.0) -> Array:
	var out := []
	for k: Array in rows:
		out.append({"c": c + Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * deep), "col": k[2]})
	return out


## A big eye placed by hand (on a bump, in a socket), on the blink bone.
func _eye_at(s: T, parent: String, at: Vector3, n: Vector3, size: float, iris: Color, iris_low: Color, pivot: Vector3, wide := 0.82) -> void:
	s.bone("eyes", parent, pivot)
	s.paint(T.UNLIT, 0.0)
	s.eye(at, n, Vector3.UP, size, iris, iris_low, Color("1a1220"), wide)
	s.paint(T.LIT, 0.0)
	s.bone(parent)


## One great round eye: eye()'s make, with rims smooth enough for its size.
func _big_eye(s: T, parent: String, at: Vector3, n: Vector3, size: float, iris: Color, iris_low: Color) -> void:
	s.bone("eyes", parent, at)
	s.paint(T.UNLIT, 0.0)
	var lash := Color("1a1220")
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x)
	s.dome(at, n, y, size, size * 1.08, size * 0.3, lash, lash, 28, 4)
	s.dome(at + n * size * 0.1 - y * size * 0.05, n, y, size * 0.86, size * 0.92, size * 0.27, iris.darkened(0.45), iris_low, 28, 4)
	s.dome(at + n * size * 0.17 + y * size * 0.04, n, y, size * 0.45, size * 0.54, size * 0.24, lash, iris.darkened(0.4), 20, 3)
	s.dome(at + n * size * 0.26 + y * size * 0.42 + x * size * 0.3, n, y, size * 0.32, size * 0.33, size * 0.2, Color.WHITE, Color.WHITE, 16, 2)
	s.dome(at + n * size * 0.26 - y * size * 0.46 - x * size * 0.3, n, y, size * 0.15, size * 0.16, size * 0.16, Color.WHITE, Color.WHITE, 10, 2)
	s.paint(T.LIT, 0.0)
	s.bone(parent)


## A brow on the ball: from its outer to its inner end, thick in the middle, clear of the skin.
func _brow(s: T, c: Vector3, r: Vector3, yaw: float, pitch: float, outer: Vector2, inner: Vector2, bow: float, width: float, col: Color) -> void:
	var path := []
	var radii := []
	for i in 8:
		var h := float(i) / 7.0
		path.append(s._on(c, r, yaw, pitch, outer.lerp(inner, h) + Vector2(0, sin(PI * h) * bow), width * 0.5)[0])
		radii.append(Vector2.ONE * width * (0.35 + 0.65 * sin(PI * (0.12 + 0.76 * h))))
	s.limb(path, radii, [col], 7, s._on(c, r, yaw, pitch, Vector2.ZERO, 0.0)[1])


func _daisy(s: T, at: Vector3, n: Vector3, size: float, petal: Color, heart: Color, petals := 6) -> void:
	n = n.normalized()
	var x := Vector3.UP.cross(n).normalized()
	var y := n.cross(x)
	for i in petals:
		var a := TAU * float(i) / float(petals) + 0.3
		var out := x * cos(a) + y * sin(a)
		var side := n.cross(out)
		s.blob(at + out * size * 0.55 + n * size * 0.06, out * size * 0.46, n * size * 0.14, side * size * 0.3, petal, petal.darkened(0.12), 6, 3)
	s.blob(at + n * size * 0.12, x * size * 0.3, n * size * 0.2, y * size * 0.3, heart.lightened(0.15), heart, 7, 4)


## A toadstool's cap: `R` wide, `tall` high, standing on `at`, tilted by `turn`: skin, lip and gills.
func _cap(s: T, at: Vector3, R: float, tall: float, turn: Basis, top: Color, low: Color, gill: Color, gill_deep: Color, sides := 32, stalk := 0.5) -> void:
	var rows := []
	for k: Array in [[-0.07, 0.94, 0.0], [-0.02, 1.0, 0.0], [0.08, 1.01, 0.12], [0.22, 0.99, 0.28], [0.38, 0.93, 0.45], [0.54, 0.83, 0.62], [0.7, 0.68, 0.77], [0.84, 0.49, 0.88], [0.94, 0.29, 0.96], [0.985, 0.14, 1.0], [1.0, 0.004, 1.0]]:
		rows.append([float(k[0]) * tall, float(k[1]) * R, low.lerp(top, k[2])])
	s.loft(_turned(_rings(at, rows), turn, at), sides)
	var frills := sides / 2
	_grid(s, frills * 2, 3, func(u: float, v: float) -> Array:
		var a := u * TAU
		var fold := 0.5 + 0.5 * cos(a * float(frills))
		var rr := lerpf(R * 0.95, R * stalk * 0.8, v)
		var y := (-0.07 + 0.16 * v + fold * 0.05 * sin(PI * clampf(v + 0.15, 0.0, 1.0))) * tall
		return [at + turn * Vector3(cos(a) * rr, y, sin(a) * rr), gill_deep.lerp(gill, fold).lerp(gill_deep, v * 0.5)], true)


# --- the meadow ------------------------------------------------------------------------------

func green_slime(s: T) -> void:
	s.rig = "hop"
	s.rim = Color("e8ffb0")
	s.rim_amount = 0.5
	var top := Color("5cc83c")
	var low := Color("14804a")
	s.gloss(0.75)
	var skin := s.tris()
	# A squat bun with a melting hem of soft drips.
	_grid(s, 48, 16, func(u: float, v: float) -> Array:
		var a := u * TAU
		var k := T.sample([[0.0, 0.0, 0.5], [0.1, 0.0, 0.7], [0.2, 0.035, 0.77], [0.3, 0.1, 0.77], [0.4, 0.17, 0.72], [0.5, 0.27, 0.705], [0.6, 0.42, 0.685], [0.7, 0.57, 0.6], [0.8, 0.69, 0.47], [0.9, 0.78, 0.27], [1.0, 0.81, 0.0]], v)
		# Between the drips the hem draws in.
		var drip := pow(0.5 + 0.5 * cos(a * 8.0 + 0.4), 0.7) * smoothstep(0.42, 0.18, v)
		var rr: float = float(k[2]) * (1.0 - 0.13 * smoothstep(0.42, 0.18, v) + drip * 0.17)
		return [Vector3(cos(a) * rr, k[1], sin(a) * rr * 0.92), low.lerp(top, smoothstep(0.12, 0.95, v))])
	s.cling(skin)
	s.gloss(0.0)
	var c := Vector3(0, 0.36, 0)
	var r := Vector3(0.75, 0.46, 0.7)
	for b: Array in [[58, 4, 0.06], [72, -10, 0.04], [-62, -4, 0.06], [-50, 26, 0.035], [150, 10, 0.08], [172, 24, 0.05], [-140, 0, 0.055]]:
		s.patch(c, r, b[0], b[1], T.circle(b[2], -1.0, 12), Color("c2f078"), Color("8cd85c"), 0.006, 2)
	var look: Array = s._on(c, r, 0, 24, Vector2.ZERO, 0.0)
	_big_eye(s, "body", (look[0] as Vector3) + Vector3(0, -0.02, -0.012), Vector3(0, 0.62, 1).normalized(), 0.205, Color("c25a08"), Color("ffc02c"))
	s.cheeks(c, r, 33, 0, 0.12, Color("ff9a8a"))
	s.mouth(c, r, 0, -9, 0.17, 0.19, 2)
	s.cling()
	# The sprout: a stalk, two broad leaves, a bud about to open.
	var root := Vector3(0, 0.78, -0.04)
	s.bone("sway_sprout", "body", root)
	var tip := root + Vector3(0.02, 0.24, -0.02)
	s.tube([root - Vector3(0, 0.06, 0), root + Vector3(-0.02, 0.1, 0), tip], [Vector2.ONE * 0.05, Vector2.ONE * 0.036, Vector2.ONE * 0.032], [Color("3a8a34"), Color("6cb83c")], 8)
	for side: float in [-1.0, 1.0]:
		_leaf(s, tip - Vector3(0, 0.03, 0), Vector3(side, 0.62, 0.12), Vector3(side * 0.1, -0.45, 0.1), 0.5, 0.155, Color("3c9a34"), Color("a4dc4c"), Vector3(side * -0.35, 0.8, 0.65), Color("d8f08c"))
	s.ball(tip + Vector3(0, 0.09, 0), Vector3(0.085, 0.11, 0.085), Color("ff9cc0"), Color("e05a92"), 10, 7)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.4
		_leaf(s, tip + Vector3(0, -0.01, 0), Vector3(cos(a) * 0.8, 1, sin(a) * 0.8), Vector3(-cos(a), 0.2, -sin(a)) * 0.5, 0.14, 0.05, Color("4ca838"), Color("90d048"), Vector3(cos(a), 0, sin(a)), Color.TRANSPARENT, 0.75, 4)


func wild_chicken(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("ffe0a0")
	var rust := Color("b8502a")
	var rust_low := Color("7a2c22")
	var gold := Color("f0a02c")
	var gold_tip := Color("ffd25c")
	var teal := Color("1c6a62")
	var beak := Color("e47c1c")
	var red := Color("e23a34")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.17, 0.26, 0.0)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(0, 0.02, 0), Vector3(0.13, 0.12, 0.14), rust, rust_low, 10, 6)
		s.limb([hip, hip + Vector3(side * 0.02, -0.21, 0.01)], [Vector2.ONE * 0.045], [beak, beak.darkened(0.15)], 8)
		for k in 3:
			var a := (float(k) - 1.0) * 0.6
			s.limb([hip + Vector3(side * 0.02, -0.225, 0.02), hip + Vector3(side * 0.02 + sin(a) * 0.16, -0.23, 0.02 + cos(a) * 0.17)], [Vector2.ONE * 0.042, Vector2.ONE * 0.03], [beak, beak.lightened(0.1)], 7)
		s.limb([hip + Vector3(side * 0.02, -0.225, 0.02), hip + Vector3(side * 0.02, -0.225, -0.1)], [Vector2.ONE * 0.036, Vector2.ONE * 0.022], [beak], 6)
	s.bone("chest", "body", Vector3(0, 0.3, 0))
	var c := Vector3(0, 0.52, -0.04)
	var r := Vector3(0.47, 0.38, 0.46)
	s.ball(c, r, rust, rust_low, 18, 9)
	# Breast feathers: scallops of a paler gold.
	for row in 3:
		for i in 5 - row % 2:
			var yaw := (float(i) - (2.0 if row % 2 == 0 else 1.5)) * 22.0
			s.patch(c, r, yaw, -4 - row * 17, T.circle(0.14, 0.12, 10), Color("e8883a"), Color("c45a2a"), 0.012 + 0.004 * float(3 - row), 1)
	# The tail: arching sickles.
	s.bone("tail", "chest", Vector3(0, 0.62, -0.36))
	for i in 7:
		var t := (float(i) - 3.0) / 3.0
		_leaf(s, Vector3(t * 0.12, 0.6, -0.32), Vector3(t * 0.55, 1.0 - absf(t) * 0.35, -0.62), Vector3(t * 0.25, -0.5, -0.75), 0.66 - absf(t) * 0.12, 0.1, teal.darkened(0.2), Color("2ea07a") if i % 2 == 0 else Color("3a56a0"), Vector3(signf(t) if t != 0.0 else 1.0, 0.25, 0.3), Color.TRANSPARENT, 0.7, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("wing_" + tag, "chest", Vector3(side * 0.36, 0.66, 0.06))
		s.ball(Vector3(side * 0.46, 0.58, 0.02), Vector3(0.075, 0.14, 0.17), Color("d86a30"), rust, 12, 8)
		for k in 4:
			_leaf(s, Vector3(side * 0.48, 0.62 - k * 0.035, 0.08 - k * 0.055), Vector3(side * 0.34, -0.62 - 0.1 * (3 - k), -0.55 - k * 0.1), Vector3(side * 0.3, 0.32, -0.1), 0.36, 0.075, Color("e07a34"), teal if k > 0 else gold, Vector3(side, 0.1, 0.1), Color.TRANSPARENT, 0.8, 5)
	s.bone("head", "chest", Vector3(0, 0.76, 0.04))
	# Golden hackles: two skirts of pointed feathers over the shoulders.
	for row in 2:
		for i in 13:
			var a := TAU * (float(i) + 0.5 * float(row)) / 13.0
			var out := Vector3(cos(a), 0, sin(a))
			s.tuft(Vector3(0, 0.84 + row * 0.07, 0.05) + out * (0.27 - row * 0.02), out * 0.75 + Vector3(0, -0.6, 0), Vector3(0, -0.45, 0), 0.31 - row * 0.04, Vector2(0.085, 0.034), gold if row == 0 else gold.lightened(0.12), Color("d8602a") if row == 0 else gold_tip, out, 3, 6)
	var hc := Vector3(0, 1.0, 0.08)
	var hr := Vector3(0.385, 0.32, 0.36)
	s.ball(hc, hr, gold_tip.darkened(0.06), gold, 22, 12)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 28, 6, T.circle(0.46, 0.44, 16), red.lightened(0.06), red.darkened(0.12), 0.01, 3)
		s.ball(Vector3(side * 0.335, 0.9, 0.18), Vector3(0.045, 0.07, 0.05), Color("d8cdb8"), Color("c0b09c"), 9, 6)
	s.eyes("head", hc, hr, 27, 7, 0.14, Color("8a3a08"), Color("ffc83a"), "angry", red.darkened(0.3))
	s.gloss(0.35)
	s.spike(Vector3(0, 0.95, 0.38), Vector3(0, 0.02, 1), Vector3(0, -0.42, 0), 0.28, 0.115, beak, Color("f8b040"), 5, 10)
	s.gloss(0.0)
	s.bone("jaw", "head", Vector3(0, 0.88, 0.32))
	s.spike(Vector3(0, 0.875, 0.34), Vector3(0, -0.12, 1), Vector3(0, 0.05, 0), 0.15, 0.065, beak.darkened(0.12), beak, 3, 8)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.055, 0.765, 0.43), Vector3(0.062, 0.115, 0.055), red, red.darkened(0.22), 9, 7)
	s.bone("sway_comb", "head", Vector3(0, 1.25, 0.08))
	for k: Array in [[0.3, 1.24, 0.085, 0.1], [0.19, 1.35, 0.1, 0.15], [0.04, 1.38, 0.105, 0.16], [-0.1, 1.33, 0.095, 0.13], [-0.21, 1.22, 0.08, 0.1]]:
		s.ball(Vector3(0, k[1], k[0]), Vector3(0.08, k[3], k[2]), red.lightened(0.12), red.darkened(0.15), 9, 6)


func yellow_frog(s: T) -> void:
	s.rig = "hop"
	s.rim = Color("fff4b0")
	var skin := Color("f2bc1c")
	var shade := Color("cf7a16")
	var ink := Color("2e2348")
	var blue := Color("3c62c8")
	var blue_low := Color("28388c")
	var cream := Color("e8d8a4")
	s.gloss(0.35)
	var c := Vector3(0, 0.38, -0.08)
	var r := Vector3(0.47, 0.38, 0.46)
	s.ball(c, r, skin, shade, 22, 12)
	s.gloss(0.0)
	s.patch(c, r, 0, -4, T.circle(0.62, 0.7, 20), cream, Color("d0b87c"), 0.01, 3)
	s.gloss(0.35)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# Folded hind legs, dipped in blue as a dart frog's.
		var hip := Vector3(side * 0.4, 0.26, -0.14)
		s.bone("leg_" + tag, "body", hip)
		var tc := hip + Vector3(side * 0.05, 0.0, 0.08)
		var tr := Vector3(0.17, 0.235, 0.3)
		s.ball(tc, tr, skin, Color("5a9a78"), 16, 10)
		s.limb([tc + Vector3(side * 0.05, -0.17, -0.18), tc + Vector3(side * 0.08, -0.2, 0.16)], [Vector2(0.075, 0.075), Vector2(0.07, 0.07)], [blue, blue], 10)
		for k in 3:
			var a := (float(k) - 0.7 * side - 1.0) * 0.5 + side * 0.55
			var foot := tc + Vector3(side * 0.08, -0.215, 0.14)
			var toe := foot + Vector3(sin(a) * 0.2, 0.0, cos(a) * 0.2)
			s.limb([foot, toe], [Vector2(0.045, 0.045), Vector2(0.036, 0.036)], [blue, blue], 7)
			s.ball(toe + Vector3(0, 0.003, 0), Vector3(0.056, 0.045, 0.056), blue.lightened(0.18), blue, 8, 5)
		s.gloss(0.0)
		s.patch(tc, tr, side * 80, 38, T.circle(0.34, 0.26, 12), ink, ink, 0.008, 2)
		s.patch(tc, tr, side * 70, -4, T.circle(0.17, 0.2, 10), ink, ink, 0.008, 2)
		s.gloss(0.35)
		var sh := Vector3(side * 0.27, 0.46, 0.2)
		s.bone("arm_" + tag, "body", sh)
		var hand := Vector3(side * 0.24, 0.07, 0.42)
		s.limb([sh, sh + Vector3(side * 0.05, -0.2, 0.12), hand], [Vector2.ONE * 0.105, Vector2.ONE * 0.085, Vector2.ONE * 0.07], [skin, Color("8eb04a"), blue], 10)
		for k in 3:
			var a := (float(k) - 1.0) * 0.75 + side * 0.15
			var toe := hand + Vector3(sin(a) * 0.12, -0.03, cos(a) * 0.12)
			s.limb([hand + Vector3(0, -0.02, 0), toe], [Vector2.ONE * 0.04, Vector2.ONE * 0.03], [blue], 6)
			s.ball(toe, Vector3(0.047, 0.04, 0.047), blue.lightened(0.18), blue, 7, 5)
	s.bone("head", "body", Vector3(0, 0.6, 0.0))
	var first := s.tris()
	var hc := Vector3(0, 0.78, 0.08)
	var hr := Vector3(0.53, 0.33, 0.44)
	s.ball(hc, hr, skin.lightened(0.05), shade.lightened(0.1), 26, 14)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.27, 1.03, 0.14), Vector3(0.2, 0.19, 0.19), skin.lightened(0.08), skin, 16, 10)
	s.gloss(0.0)
	s.cling(first)
	s.patch(hc, hr, 0, 78, T.circle(0.17, 0.3, 14), ink, ink, 0.009, 2)
	s.cling()
	for spot: Array in [[180, 30, 0.26, 0.2], [140, 14, 0.15, 0.13], [-138, 22, 0.17, 0.14], [100, -2, 0.13, 0.12], [-98, 4, 0.12, 0.13]]:
		s.patch(hc, hr, spot[0], spot[1], T.circle(spot[2], spot[3], 12), ink, ink, 0.009, 2)
	for spot: Array in [[180, 20, 0.3, 0.24], [150, -8, 0.16, 0.16], [-148, -4, 0.18, 0.14]]:
		s.patch(c, r, spot[0], spot[1], T.circle(spot[2], spot[3], 12), ink, ink, 0.009, 2)
	for side: float in [-1.0, 1.0]:
		var n := Vector3(side * 0.34, 0.18, 1).normalized()
		_eye_at(s, "head", Vector3(side * 0.27, 1.03, 0.14) + n * 0.165, n, 0.145, Color("7a1c30"), Color("ff6a3c"), Vector3(0, 1.05, 0.32), 0.9)
		s.patch(hc, hr, side * 7, 17, T.circle(0.035, 0.026, 8), shade.darkened(0.5), shade.darkened(0.5), 0.008, 1)
	s.cheeks(hc, hr, 47, -6, 0.13, Color("ff8a70"))
	s.line_on(hc, hr, 0, -8, T.arc(0.6, 0.2, 13), 0.014, Color("6a2a20"))
	s.paint(T.UNLIT)
	var lick := PackedVector2Array()
	for p in T.circle(0.1, 0.12, 12):
		lick.append(p + Vector2(0.1, -0.2))
	s.patch(hc, hr, 0, -8, lick, Color("e85a80"), Color("ff8aa4"), 0.02, 3)
	s.paint(T.LIT)


func mush_baby(s: T) -> void:
	s.rig = "hop"
	s.strike = "spin"
	s.rim = Color("d0ecff")
	var flesh := Color("dcc4a2")
	var flesh_low := Color("b88a68")
	var blue := Color("3a9ae8")
	var navy := Color("2450b8")
	var spot := Color("d4dcec")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.17, 0.14, 0))
		s.ball(Vector3(side * 0.2, 0.075, 0.14), Vector3(0.135, 0.09, 0.2), flesh_low, flesh_low.darkened(0.25), 12, 7)
	s.bone("body")
	var skin := s.tris()
	s.loft(_rings(Vector3.ZERO, [[0.05, 0.05, flesh_low], [0.055, 0.26, flesh_low], [0.1, 0.36, flesh_low], [0.18, 0.405, flesh_low.lerp(flesh, 0.35)], [0.3, 0.4, flesh_low.lerp(flesh, 0.7)], [0.44, 0.365, flesh], [0.58, 0.33, flesh], [0.72, 0.3, flesh], [0.86, 0.26, flesh_low]], 0.95), 24)
	s.cling(skin)
	var c := Vector3(0, 0.36, 0)
	var r := Vector3(0.4, 0.36, 0.39)
	s.eyes("body", c, r, 27, 16, 0.125, Color("1c4a9a"), Color("4cc4f4"))
	s.cheeks(c, r, 47, -8, 0.14)
	# A crooked grin with one tooth, one brow up: he is planning something.
	s.mouth(c, r, 6, -12, 0.24, 0.24, 2)
	_brow(s, c, r, 27, 47, Vector2(0.17, 0.05), Vector2(-0.15, 0.02), 0.06, 0.026, Color("6a3c34"))
	_brow(s, c, r, -27, 45, Vector2(-0.18, 0.08), Vector2(0.17, -0.06), 0.03, 0.026, Color("6a3c34"))
	s.cling()
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 0.36, 0.04)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh - Vector3(side * 0.05, 0, 0), sh + Vector3(side * 0.12, -0.07, 0.05)], [Vector2.ONE * 0.075, Vector2.ONE * 0.085], [flesh, flesh_low.lightened(0.1)], 10, Vector3.BACK)
	s.bone("head", "body", Vector3(0, 0.72, 0))
	var at := Vector3(0, 0.76, -0.02)
	var turn := Basis(Vector3.RIGHT, -0.24) * Basis(Vector3.BACK, 0.07)
	s.gloss(0.3)
	var cap := s.tris()
	_cap(s, at, 0.68, 0.6, turn, blue, navy, Color("e8d0b8"), Color("b08a80"), 32, 0.42)
	s.cling(cap)
	s.gloss(0.0)
	var cc := at + Vector3(0, 0.05, 0)
	var cr := Vector3(0.7, 0.5, 0.7)
	for k: Array in [[-32, 36, 0.16], [4, 62, 0.14], [62, 24, 0.13], [2, 24, 0.12], [-66, 16, 0.1], [100, 40, 0.17], [150, 22, 0.16], [178, 52, 0.15], [-150, 26, 0.18], [-104, 46, 0.16], [122, 12, 0.08], [-122, 8, 0.07]]:
		s.patch(cc, cr, k[0], k[1], T.circle(k[2], float(k[2]) * 0.92, 14), spot.lightened(0.1), spot.darkened(0.08), 0.014, 2)
	# The plaster of last week's prank.
	for a: float in [0.5, -0.75]:
		var path := []
		var lift := 0.012 if a > 0.0 else 0.03
		for h: float in [-0.21, -0.2, -0.17, -0.08, 0.0, 0.08, 0.17, 0.2, 0.21]:
			path.append(s._on(cc, cr, 30, 41, Vector2(h, 0).rotated(a), lift)[0])
		s.tube(path, [Vector2(0.004, 0.002), Vector2(0.034, 0.018), Vector2(0.046, 0.02), Vector2(0.046, 0.02), Vector2(0.046, 0.02), Vector2(0.046, 0.02), Vector2(0.046, 0.02), Vector2(0.034, 0.018), Vector2(0.004, 0.002)], [Color("ecac7c"), Color("ecac7c"), Color("ecac7c"), Color("f6d0a4"), Color("f6d0a4"), Color("f6d0a4"), Color("ecac7c")], 8, s._on(cc, cr, 30, 41, Vector2.ZERO, 0.0)[1])
	s.cling()
	# A little brother on the cap.
	var top := at + turn * Vector3(-0.2, 0.52, -0.02)
	s.bone("sway_bud", "head", top)
	s.limb([top - Vector3(0, 0.05, 0), top + Vector3(-0.03, 0.1, 0)], [Vector2.ONE * 0.05, Vector2.ONE * 0.042], [flesh, flesh], 8)
	_cap(s, top + Vector3(-0.03, 0.12, 0), 0.135, 0.13, Basis(Vector3.BACK, 0.25), Color("ff9a5c"), Color("e0603c"), flesh, flesh_low, 14, 0.4)


func cactus_hat(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("e0ffb0")
	var green := Color("3ea860")
	var deep := Color("1a6a4c")
	var pale := Color("8cd070")
	var straw := Color("ecb04a")
	var straw_low := Color("b8722c")
	var red := Color("e0443c")
	var boot := Color("9a5430")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.17, 0.22, 0))
		s.limb([Vector3(side * 0.17, 0.22, 0), Vector3(side * 0.18, 0.08, 0.0)], [Vector2.ONE * 0.12, Vector2.ONE * 0.105], [boot, boot], 10)
		s.ball(Vector3(side * 0.18, 0.065, 0.07), Vector3(0.115, 0.07, 0.17), boot.lightened(0.08), boot.darkened(0.35), 12, 7)
		s.ring(Vector3(side * 0.17, 0.17, 0), Vector3.UP, 0.115, 0.028, straw, straw_low, 12, 5)
	s.bone("chest", "body", Vector3(0, 0.25, 0))
	var skin := s.tris()
	var ribs := 11.0
	_grid(s, 44, 10, func(u: float, v: float) -> Array:
		var a := u * TAU + PI * 0.5
		var k := T.sample([[0.0, 0.14, 0.02], [0.08, 0.15, 0.24], [0.2, 0.22, 0.36], [0.4, 0.4, 0.425], [0.6, 0.62, 0.42], [0.78, 0.82, 0.37], [0.9, 0.94, 0.26], [1.0, 1.0, 0.0]], v)
		var fold := absf(cos((a - PI * 0.5) * ribs * 0.5))
		var rr: float = float(k[2]) * (0.93 + 0.09 * fold)
		return [Vector3(cos(a) * rr, k[1], sin(a) * rr), deep.lerp(green, smoothstep(0.0, 0.7, v)).lerp(pale, pow(fold, 6.0) * 0.55).lerp(deep, pow(1.0 - fold, 2.0) * 0.5)])
	s.cling(skin)
	var c := Vector3(0, 0.6, 0)
	var r := Vector3(0.42, 0.4, 0.42)
	for k: Array in [[62, 24], [62, -8], [-62, 30], [-62, 2], [95, 10], [-95, -14], [128, 26], [160, 0], [-160, 24], [-128, -4], [180, -26], [130, -28], [-60, -34], [60, -38]]:
		var on: Array = s._on(c, r, k[0], k[1], Vector2.ZERO, 0.0)
		for j in 3:
			var a := TAU * float(j) / 3.0 + 0.5
			s.spike(on[0], (on[1] as Vector3) + Vector3(cos(a) * 0.5, sin(a) * 0.6, 0), Vector3.ZERO, 0.075, 0.011, Color("e8dcb0"), Color("fff8e0"), 1, 4)
	s.eyes("chest", c, r, 25, 6, 0.125, Color("5a2a14"), Color("e88c30"))
	s.cheeks(c, r, 49, -14, 0.12, Color("ff8a7c"))
	s.cling()
	# The moustache.
	for side: float in [-1.0, 1.0]:
		var path := []
		for q: Vector3 in [Vector3(0.0, 0.485, 0.43), Vector3(0.06, 0.478, 0.455), Vector3(0.13, 0.45, 0.45), Vector3(0.2, 0.445, 0.42), Vector3(0.262, 0.48, 0.385), Vector3(0.265, 0.54, 0.37), Vector3(0.23, 0.56, 0.385)]:
			path.append(Vector3(q.x * side, q.y, q.z))
		s.tube(path, [Vector2(0.022, 0.03), Vector2(0.044, 0.04), Vector2(0.04, 0.036), Vector2(0.028, 0.028), Vector2(0.019, 0.019), Vector2(0.013, 0.013), Vector2(0.002, 0.002)], [Color("3a2430"), Color("4c2e34")], 8, Vector3.BACK)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.41, 0.41), Vector3(0.06, 0.045, 0.03), Color("7a1c30"), Color("f07088"), 10, 6)
	s.paint(T.LIT)
	# Bent arms, one high, one low, each with a flower.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 0.44 if side > 0.0 else 0.52, 0.05)
		s.bone("arm_" + tag, "chest", sh)
		var path := [sh, sh + Vector3(side * 0.16, -0.03, 0.02), sh + Vector3(side * 0.265, 0.03, 0.03), sh + Vector3(side * 0.285, 0.13, 0.04), sh + Vector3(side * 0.275, 0.2, 0.05)]
		s.limb(path, [Vector2.ONE * 0.1, Vector2.ONE * 0.105, Vector2.ONE * 0.11, Vector2.ONE * 0.108, Vector2.ONE * 0.095], [deep.lerp(green, 0.6), green, green, green.lerp(pale, 0.3), pale], 12, Vector3.BACK)
		for k: Array in [[0.38, 0.05, 0.06], [0.39, 0.18, 0.05], [0.28, 0.12, 0.14], [0.2, -0.1, 0.09]]:
			s.spike(sh + Vector3(side * k[0], k[1], k[2]), Vector3(side * (float(k[0]) - 0.26), float(k[1]) - 0.1, k[2]), Vector3.ZERO, 0.07, 0.012, Color("e8dcb0"), Color("fff8e0"), 1, 4)
		_daisy(s, sh + Vector3(side * 0.275, 0.285, 0.06), Vector3(side * 0.3, 1, 0.5), 0.1, Color("ff7ab0"), Color("ffd24a"), 5)
	# The great sombrero, pushed back off the face.
	s.bone("head", "chest", Vector3(0, 0.9, 0))
	var at := Vector3(0, 0.94, -0.05)
	var turn := Basis(Vector3.RIGHT, -0.36) * Basis(Vector3.BACK, -0.08)
	var brim := []
	for k: Array in [[-0.06, 0.2, straw_low], [-0.05, 0.4, straw_low], [-0.02, 0.62, straw_low.darkened(0.1)], [0.07, 0.8, straw_low], [0.15, 0.86, red.darkened(0.2)], [0.185, 0.85, red], [0.17, 0.815, red], [0.165, 0.812, straw], [0.1, 0.76, straw.lightened(0.05)], [0.045, 0.62, straw], [0.03, 0.42, straw.darkened(0.12)], [0.05, 0.3, straw_low]]:
		brim.append(k)
	_lathe(s, brim, at, turn, 32)
	var peak := []
	for k: Array in [[0.02, 0.33, red], [0.06, 0.325, red], [0.15, 0.3, red], [0.151, 0.3, Color("2c8c80")], [0.19, 0.29, Color("2c8c80")], [0.191, 0.285, straw], [0.34, 0.23, straw], [0.48, 0.19, straw.lightened(0.06)], [0.56, 0.14, straw.lightened(0.1)], [0.59, 0.07, straw.lightened(0.1)], [0.595, 0.003, straw.lightened(0.1)]]:
		peak.append(k)
	s.loft(_turned(_rings(at, peak), turn, at), 24)
	for i in 14:
		var a := TAU * (float(i) + 0.5) / 14.0
		s.ball(at + turn * Vector3(cos(a) * 0.87, 0.13, sin(a) * 0.87), Vector3.ONE * 0.05, Color("f8e0a0"), Color("d8a860"), 7, 5)
	for i in 10:
		var a := TAU * float(i) / 10.0
		s.ball(at + turn * Vector3(cos(a) * 0.318, 0.1, sin(a) * 0.318), Vector3(0.032, 0.04, 0.032), Color("ffe08c"), Color("e8b84c"), 6, 4)
	_daisy(s, at + turn * Vector3(0.2, 0.15, 0.27), turn * Vector3(0.6, 0.3, 0.8), 0.15, Color("ff7ab0"), Color("ffd24a"), 6)


func mush_king(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ffe0b8")
	s.rim_amount = 0.4
	var flesh := Color("dcc09c")
	var flesh_low := Color("b4805e")
	var red := Color("dc3a3a")
	var wine := Color("8c1c3c")
	var gold := Color("e0a42e")
	var gold_low := Color("9c641c")
	var royal := Color("5a3cb0")
	var royal_low := Color("342068")
	var fur := Color("ccd0e0")
	var fur_low := Color("a0a4c4")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.25, 0.42, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(side * 0.02, -0.27, 0)], [Vector2.ONE * 0.2, Vector2.ONE * 0.17], [royal, royal], 10)
		s.ball(hip + Vector3(side * 0.03, -0.31, 0.09), Vector3(0.19, 0.12, 0.27), Color("b8343c"), wine, 12, 7)
		s.gloss(0.5)
		s.ring(hip + Vector3(side * 0.02, -0.18, 0), Vector3.UP, 0.175, 0.045, gold.lightened(0.1), gold_low, 12, 5)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	# A royal tunic, flared below the belt.
	var tunic := []
	for k: Array in [[0.3, 0.3, 0.0], [0.3, 0.6, 0.0], [0.36, 0.605, 0.1], [0.5, 0.55, 0.3], [0.66, 0.5, 0.45], [0.82, 0.54, 0.7], [0.98, 0.52, 0.9], [1.1, 0.4, 1.0], [1.2, 0.22, 1.0]]:
		tunic.append([k[0], k[1], royal_low.lerp(royal.lightened(0.06), k[2])])
	s.loft(_rings(Vector3.ZERO, tunic, 0.9), 20)
	s.ring(Vector3(0, 0.33, 0), Vector3.UP, 0.6, 0.045, gold, gold_low, 22, 5, 0.9)
	# The tabard with its mushroom crest.
	var tilt := Basis(Vector3.RIGHT, -0.24)
	s.plate(PackedVector2Array([Vector2(-0.17, 0), Vector2(0.17, 0), Vector2(0.2, -0.3), Vector2(0, -0.42), Vector2(-0.2, -0.3)]), Transform3D(tilt, Vector3(0, 0.66, 0.47)), 0.05, Color("dcc090"), Color("c8a068"), gold)
	s.plate(PackedVector2Array([Vector2(-0.1, 0), Vector2(0.1, 0), Vector2(0.085, 0.06), Vector2(0.04, 0.1), Vector2(-0.04, 0.1), Vector2(-0.085, 0.06)]), Transform3D(tilt, Vector3(0, 0.46, 0.545)), 0.04, red, wine, wine)
	s.plate(PackedVector2Array([Vector2(-0.035, 0), Vector2(0.035, 0), Vector2(0.03, -0.08), Vector2(-0.03, -0.08)]), Transform3D(tilt, Vector3(0, 0.46, 0.545)), 0.035, flesh, flesh_low, flesh_low)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.66, 0), Vector3.UP, 0.5, 0.06, gold, gold_low, 22, 5, 0.9)
	s.ball(Vector3(0, 0.66, 0.5), Vector3(0.13, 0.12, 0.06), gold.lightened(0.15), gold_low, 12, 8)
	s.ball(Vector3(0, 0.66, 0.55), Vector3(0.065, 0.06, 0.035), Color("7af0c0"), Color("1c9a7c"), 10, 6)
	s.gloss(0.0)
	# The cape, from the shoulders to the heels, trimmed with ermine.
	s.bone("sway_cape", "chest", Vector3(0, 1.14, -0.2))
	for shell in 2:
		var tight := 1.0 if shell == 0 else 0.955
		var tone := red.darkened(0.12) if shell == 0 else Color("e0a040")
		var tone_low := wine.darkened(0.1) if shell == 0 else Color("a05c2c")
		_grid(s, 18, 5, func(u: float, v: float) -> Array:
			var a := lerpf(PI - 0.06, TAU + 0.06, u)
			var rr := lerpf(0.42, 0.92, pow(v, 0.75)) * tight + 0.03 * sin(u * PI * 9.0) * v
			return [Vector3(cos(a) * rr, lerpf(1.2, 0.13, v), sin(a) * rr * 0.86 - 0.08 * v), tone.lerp(tone_low, v)], shell == 0)
	var hem := []
	for i in 19:
		var a := lerpf(PI - 0.06, TAU + 0.06, float(i) / 18.0)
		hem.append(Vector3(cos(a) * 0.92, 0.13, sin(a) * 0.79 - 0.08))
	s.limb(hem, [Vector2.ONE * 0.075], [fur], 6, Vector3.UP)
	for i in range(1, 19, 2):
		var p: Vector3 = hem[i]
		var out := Vector3(p.x, 0, p.z).normalized()
		s.ball(p + out * 0.06 + Vector3(0, 0.02, 0), Vector3(0.022, 0.04, 0.022), Color("3a2c50"), Color("3a2c50"), 5, 3)
	for side: float in [-1.0, 1.0]:
		var edge := []
		for i in 5:
			var v := float(i) / 4.0
			var a := 0.06
			var rr := lerpf(0.42, 0.92, pow(v, 0.75))
			edge.append(Vector3(side * cos(a) * rr, lerpf(1.2, 0.13, v), sin(a) * rr * 0.86 - 0.08 * v))
		s.limb(edge, [Vector2.ONE * 0.04, Vector2.ONE * 0.06], [fur], 6, Vector3.BACK)
	s.bone("chest")
	for i in 12:
		var a := TAU * float(i) / 12.0
		s.ball(Vector3(cos(a) * 0.45, 1.12, sin(a) * 0.4), Vector3(0.155, 0.12, 0.155), fur.lightened(0.1), fur_low, 7, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.52, 0.98, 0.04)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.28, -0.32, 0.18)
		s.limb([sh - Vector3(side * 0.08, 0, 0), sh + Vector3(side * 0.16, -0.12, 0.05), wrist], [Vector2.ONE * 0.17, Vector2.ONE * 0.16, Vector2.ONE * 0.14], [royal.lightened(0.1), royal, royal_low], 11, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.gloss(0.5)
		s.ring(wrist + Vector3(-side * 0.02, 0.02, -0.01), Vector3(side * 0.6, -0.75, 0.4), 0.145, 0.045, gold.lightened(0.1), gold_low, 12, 5)
		s.gloss(0.0)
		s.ball(wrist + Vector3(side * 0.05, -0.09, 0.05), Vector3(0.16, 0.145, 0.16), flesh, flesh_low, 14, 8)
		s.ball(wrist + Vector3(-side * 0.08, -0.06, 0.12), Vector3(0.06, 0.06, 0.085), flesh, flesh_low, 8, 6)
		if side < 0.0:
			_sceptre(s, wrist + Vector3(-0.06, -0.1, 0.13), gold, gold_low)
	# The head: a face with a great white beard under a great red cap.
	s.bone("head", "chest", Vector3(0, 1.16, 0.02))
	var hc := Vector3(0, 1.44, 0.08)
	var hr := Vector3(0.56, 0.46, 0.48)
	s.ball(hc, hr, flesh.lightened(0.04), flesh_low.lightened(0.1), 22, 11)
	s.eyes("head", hc, hr, 25, 4, 0.16, Color("6a2c10"), Color("f0a030"), "angry", flesh_low.lightened(0.02))
	s.cheeks(hc, hr, 50, -8, 0.13, Color("e87868"))
	s.ball(hc + Vector3(0, -0.09, 0.49), Vector3(0.11, 0.095, 0.09), Color("e8a084"), Color("c87058"), 12, 8)
	s.bone("sway_beard", "head", hc + Vector3(0, -0.16, 0.36))
	for row in 3:
		for i in 6 - row:
			var t := (float(i) - float(5 - row) * 0.5) / 2.6
			s.tuft(hc + Vector3(t * 0.4, -0.2 - row * 0.05 + absf(t) * 0.06, 0.43 - t * t * 0.14 - (2 - row) * 0.035), Vector3(t * 0.4, -1, 0.3), Vector3(-t * 0.35, 0, -0.12), 0.5 - absf(t) * 0.16 - row * 0.1, Vector2(0.095, 0.065), fur.lightened(0.12), fur_low.lightened(0.06 * row), Vector3.BACK, 4, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.tube([hc + Vector3(0, -0.17, 0.51), hc + Vector3(side * 0.13, -0.19, 0.52), hc + Vector3(side * 0.3, -0.21, 0.46), hc + Vector3(side * 0.45, -0.15, 0.38), hc + Vector3(side * 0.53, -0.01, 0.33)], [Vector2.ONE * 0.05, Vector2.ONE * 0.082, Vector2.ONE * 0.072, Vector2.ONE * 0.042, Vector2.ONE * 0.004], [fur.lightened(0.25), fur.lightened(0.2), fur], 9, Vector3.BACK)
		s.tuft(hc + Vector3(side * 0.07, 0.2, 0.47), Vector3(side, 0.45, -0.1), Vector3(0, -0.2, -0.35), 0.33, Vector2(0.06, 0.05), fur.lightened(0.2), fur, Vector3.BACK, 4, 7)
	var at := Vector3(0, 1.74, -0.02)
	var turn := Basis(Vector3.RIGHT, -0.24)
	s.gloss(0.35)
	var cap := s.tris()
	_cap(s, at, 1.06, 0.78, turn, red, wine, Color("ecd0b0"), Color("a8706c"), 32, 0.5)
	s.cling(cap)
	s.gloss(0.0)
	var cc := at + Vector3(0, 0.05, 0)
	var cr := Vector3(1.0, 0.65, 1.0)
	for k: Array in [[-28, 26, 0.15], [24, 34, 0.17], [-2, 12, 0.08], [58, 14, 0.13], [-62, 12, 0.12], [-80, 40, 0.17], [84, 40, 0.15], [148, 34, 0.17], [178, 14, 0.12], [-150, 36, 0.16], [-118, 12, 0.14]]:
		s.patch(cc, cr, k[0], k[1], T.circle(k[2], float(k[2]) * 0.9, 12), Color("f0d8a8"), Color("d8b080"), 0.024, 2)
	s.cling()
	s.bone("sway_crown", "head", at + turn * Vector3(0, 0.74, 0))
	s.crown(at + turn * Vector3(0, 0.735, 0), 0.32, 0.5, gold, gold_low, Color("3cc8a0"), 6)
	s.ball(at + turn * Vector3(0, 0.8, 0), Vector3(0.27, 0.18, 0.27), royal.lightened(0.12), royal_low, 12, 6)
	# Spores drifting round him.
	s.bone("spin_spores", "body", Vector3(0, 1.0, 0))
	s.paint(T.GLOW)
	for i in 5:
		var a := TAU * float(i) / 5.0
		s.ball(Vector3(cos(a) * 1.2, 0.95 + 0.28 * sin(float(i) * 2.3), sin(a) * 1.2), Vector3.ONE * (0.05 + 0.015 * float(i % 2)), Color("fff0a0"), Color("ffb84c"), 6, 4)
	s.paint(T.LIT)


func _sceptre(s: T, at: Vector3, gold: Color, gold_low: Color) -> void:
	var up := Vector3(-0.12, 1, 0.22).normalized()
	s.gloss(0.6)
	s.limb([at - up * 0.5, at + up * 0.62], [Vector2.ONE * 0.042], [gold_low.lightened(0.1), gold], 9)
	for h: float in [-0.5, -0.16, 0.2, 0.56]:
		s.ball(at + up * h, Vector3(0.07, 0.05, 0.07), gold.lightened(0.15), gold_low, 8, 4)
	var top := at + up * 0.66
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.5
		var out := Vector3(cos(a), 0, sin(a))
		s.tube([top, top + out * 0.13 + up * 0.06, top + out * 0.16 + up * 0.2, top + out * 0.1 + up * 0.32], [Vector2.ONE * 0.03, Vector2.ONE * 0.03, Vector2.ONE * 0.022, Vector2.ONE * 0.004], [gold, gold.lightened(0.2)], 6, out.cross(up))
	s.paint(T.GLOW, 0.0)
	s.ball(top + up * 0.16, Vector3(0.105, 0.125, 0.105), Color("a8ffe0"), Color("2cc89c"), 12, 8)
	s.paint(T.LIT)


# --- the dark forest -------------------------------------------------------------------------

func poison_bee(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("f0ffa0")
	s.rim_amount = 0.45
	var yellow := Color("f4b81c")
	var amber := Color("d87c14")
	var dark := Color("48286c")
	var dark_low := Color("2a1848")
	var lime := Color("b8ff3c")
	var fluff := Color("e8d49c")
	# The striped tail, curled under with its dripping sting.
	s.bone("tail", "body", Vector3(0, 0.66, -0.16))
	var path := []
	var radii := []
	var tones := []
	var keys := [[0.0, 0.7, -0.08, 0.2], [0.18, 0.62, -0.24, 0.31], [0.4, 0.46, -0.34, 0.37], [0.62, 0.28, -0.3, 0.33], [0.82, 0.14, -0.14, 0.21], [1.0, 0.08, 0.02, 0.07]]
	var bands := [0.0, 0.2, 0.36, 0.53, 0.69, 0.84, 1.0]
	for b in 6:
		for j in 3:
			var t: float = lerpf(bands[b] + (0.002 if b > 0 else 0.0), bands[b + 1] - 0.002, float(j) / 2.0)
			var k := T.sample(keys, t)
			path.append(Vector3(0, k[1], k[2]))
			var puff := 1.0 + 0.05 * sin(PI * float(j) / 2.0)
			radii.append(Vector2.ONE * float(k[3]) * puff)
			tones.append((yellow if b % 2 == 0 else dark).lerp(amber if b % 2 == 0 else dark_low, t * 0.8))
	s.gloss(0.35)
	s.tube(path, radii, tones, 20)
	s.paint(T.GLOW, 0.0)
	s.spike(Vector3(0, 0.09, -0.01), Vector3(0, -0.35, 1), Vector3(0, 0.25, 0.1), 0.27, 0.075, Color("7ad42c"), Color("eaff9a"), 5, 9)
	s.ball(Vector3(0, -0.02, 0.27), Vector3(0.035, 0.05, 0.035), Color("eaff9a"), lime, 8, 6)
	s.paint(T.LIT)
	s.bone("body")
	s.ball(Vector3(0, 0.72, -0.06), Vector3(0.28, 0.25, 0.27), dark, dark_low, 16, 9)
	# Legs: two little fists, two dangling boots.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.2, 0.64, 0.12)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.09, -0.1, 0.09), sh + Vector3(side * 0.03, -0.13, 0.19)], [Vector2.ONE * 0.05, Vector2.ONE * 0.045, Vector2.ONE * 0.055], [dark, dark, dark.lightened(0.15)], 8, Vector3.BACK)
		var hip := Vector3(side * 0.17, 0.52, 0.02)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip, hip + Vector3(side * 0.1, -0.13, 0.05), hip + Vector3(side * 0.09, -0.25, 0.09)], [Vector2.ONE * 0.05, Vector2.ONE * 0.042, Vector2.ONE * 0.058], [dark, dark, dark.lightened(0.15)], 8, Vector3.BACK)
	# Four wings, a pale violet with darker veins.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := Vector3(side * 0.14, 0.86, -0.2)
		s.bone("buzz_" + tag, "body", root)
		s.gloss(0.3)
		_leaf(s, root, Vector3(side, 0.62, -0.35), Vector3(side * 0.1, -0.12, 0), 0.9, 0.24, Color("a48cdc"), Color("d4ccf4"), Vector3(0.0, 0.35, 1), Color("7a5cc0"), 1.35)
		_leaf(s, root - Vector3(0, 0.04, 0), Vector3(side, -0.02, -0.4), Vector3(0, -0.1, 0), 0.62, 0.175, Color("a48cdc"), Color("d4ccf4"), Vector3(0.0, 0.45, 1), Color("7a5cc0"), 1.35)
		s.gloss(0.0)
	s.bone("head", "body", Vector3(0, 0.84, 0.02))
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), 0, sin(a))
		s.ball(Vector3(0, 0.79, -0.0) + out * 0.23, Vector3(0.105, 0.09, 0.105), fluff, fluff.darkened(0.22), 8, 5)
	var c := Vector3(0, 1.08, 0.1)
	var r := Vector3(0.43, 0.37, 0.39)
	s.ball(c, r, yellow.lightened(0.05), amber.lightened(0.1), 26, 14)
	# A violet hood with a widow's peak.
	s.patch(c, r, 180, 50, T.circle(1.5, 1.35, 26), dark, dark, 0.012, 5)
	s.patch(c, r, 0, 62, PackedVector2Array([Vector2(-0.95, 0.8), Vector2(-0.75, 0.2), Vector2(-0.5, -0.08), Vector2(-0.22, -0.16), Vector2(0, -0.34), Vector2(0.22, -0.16), Vector2(0.5, -0.08), Vector2(0.75, 0.2), Vector2(0.95, 0.8), Vector2(0.4, 1.1), Vector2(-0.4, 1.1)]), dark, dark, 0.016, 5)
	s.eyes("head", c, r, 28, 2, 0.165, Color("6a1c8c"), Color("e070f8"))
	for side: float in [-1.0, 1.0]:
		_brow(s, c, r, side * 28, 30, Vector2(side * 0.2, 0.08), Vector2(-side * 0.22, -0.1), 0.02, 0.03, dark)
	s.cheeks(c, r, 48, -18, 0.12, Color("ff8a5c"))
	s.mouth(c, r, 0, -17, 0.2, 0.22, 2)
	for side: float in [-1.0, 1.0]:
		var root := c + Vector3(side * 0.15, 0.32, 0.06)
		s.bone("sway_antenna_" + ("l" if side > 0.0 else "r"), "head", root)
		var tip := root + Vector3(side * 0.17, 0.27, 0.14)
		s.tube([root - Vector3(0, 0.04, 0), root + Vector3(side * 0.03, 0.17, 0.0), tip], [Vector2.ONE * 0.032, Vector2.ONE * 0.026, Vector2.ONE * 0.024], [dark], 7)
		s.paint(T.GLOW)
		s.ball(tip, Vector3.ONE * 0.068, Color("eaff9a"), lime, 10, 7)
		s.paint(T.LIT)


func skull_orc(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("c8b8ff")
	var skin := Color("8a5478")
	var shade := Color("522c56")
	var bone := Color("d8cdb0")
	var bone_low := Color("a08a74")
	var pelt := Color("3e3048")
	var pelt_tip := Color("6e5a74")
	var cloth := Color("a83a3c")
	var spirit := Color("5cf0e0")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.2, 0.42, -0.02)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.05, -0.16, 0.03), hip + Vector3(side * 0.05, -0.32, 0)], [Vector2.ONE * 0.17, Vector2.ONE * 0.14, Vector2.ONE * 0.115], [skin, skin, shade], 10)
		s.ball(hip + Vector3(side * 0.055, -0.34, 0.06), Vector3(0.135, 0.085, 0.19), skin, shade, 10, 6)
		for k in 3:
			s.spike(hip + Vector3(side * 0.055 + (float(k) - 1.0) * 0.075, -0.36, 0.2), Vector3((float(k) - 1.0) * 0.2, -0.1, 1), Vector3(0, -0.2, 0), 0.09, 0.035, bone, Color("f4ecd4"), 2, 6)
		for k in 3:
			var a := TAU * float(k) / 3.0 + 0.5
			s.tuft(hip + Vector3(side * 0.05 + cos(a) * 0.1, -0.17, sin(a) * 0.1), Vector3(cos(a) * 0.4, -1, sin(a) * 0.4), Vector3.ZERO, 0.17, Vector2(0.12, 0.05), pelt_tip, pelt, Vector3(cos(a), 0, sin(a)), 3, 6)
	# A wedge of a torso: narrow waist, great shoulders.
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	s.loft([{"c": Vector3(0, 0.36, -0.01), "u": Vector3(0.1, 0, 0), "w": Vector3(0, 0, 0.1), "col": shade}, {"c": Vector3(0, 0.38, -0.01), "u": Vector3(0.29, 0, 0), "w": Vector3(0, 0, 0.25), "col": shade}, {"c": Vector3(0, 0.52, 0), "u": Vector3(0.33, 0, 0), "w": Vector3(0, 0, 0.28), "col": shade.lerp(skin, 0.4)},
		{"c": Vector3(0, 0.7, 0.01), "u": Vector3(0.4, 0, 0), "w": Vector3(0, 0, 0.32), "col": skin}, {"c": Vector3(0, 0.88, 0.02), "u": Vector3(0.5, 0, 0), "w": Vector3(0, 0, 0.35), "col": skin}, {"c": Vector3(0, 1.02, 0.02), "u": Vector3(0.48, 0, 0), "w": Vector3(0, 0, 0.33), "col": skin}, {"c": Vector3(0, 1.13, 0.02), "u": Vector3(0.3, 0, 0), "w": Vector3(0, 0, 0.24), "col": skin}, {"c": Vector3(0, 1.17, 0.02), "u": Vector3(0.02, 0, 0), "w": Vector3(0, 0, 0.02), "col": skin}], 18)
	# Rib-bone armour.
	s.gloss(0.2)
	for i in 3:
		for side: float in [-1.0, 1.0]:
			var y := 0.88 - float(i) * 0.115
			var w := 0.33 - float(i) * 0.05
			s.tube([Vector3(side * 0.02, y - 0.02, 0.385 - i * 0.02), Vector3(side * w * 0.6, y + 0.02, 0.36 - i * 0.02), Vector3(side * w, y + 0.03, 0.27 - i * 0.02), Vector3(side * (w + 0.07), y + 0.07, 0.12)], [Vector2.ONE * 0.034, Vector2.ONE * 0.036, Vector2.ONE * 0.028, Vector2.ONE * 0.004], [bone, bone, bone_low], 7, Vector3.UP)
	s.limb([Vector3(0, 0.93, 0.375), Vector3(0, 0.6, 0.325)], [Vector2(0.045, 0.045), Vector2(0.036, 0.036)], [bone, bone_low], 8)
	s.gloss(0.0)
	# Loin cloth, rope.
	for side: float in [1.0, -1.0]:
		var flap := PackedVector2Array([Vector2(-0.17, 0), Vector2(0.17, 0), Vector2(0.19, -0.26), Vector2(0.1, -0.2), Vector2(0.03, -0.33), Vector2(-0.05, -0.22), Vector2(-0.12, -0.3), Vector2(-0.19, -0.2)])
		s.plate(flap, Transform3D(Basis(Vector3.RIGHT, Vector3(0, 1, -0.22 * side).normalized(), Vector3.BACK), Vector3(0, 0.5, side * 0.3)), 0.04, cloth, cloth.darkened(0.4), cloth.darkened(0.2))
	s.ring(Vector3(0, 0.5, 0), Vector3.UP, 0.33, 0.045, Color("b89468"), Color("7a5438"), 18, 5, 0.86)
	for k: Array in [[-0.2, 0.06], [0.2, 0.05]]:
		s.spike(Vector3(k[0], 0.48, 0.25), Vector3(float(k[0]) * 0.4, -1, 0.3), Vector3.ZERO, 0.17, 0.035, bone, bone_low, 3, 6)
	# The pelt over the shoulders.
	for row in 2:
		for i in 12:
			var a := TAU * (float(i) + 0.5 * row) / 12.0
			var out := Vector3(cos(a), 0, sin(a))
			var front := maxf(sin(a), 0.0)
			s.tuft(Vector3(cos(a) * (0.36 - row * 0.05), 1.05 + row * 0.07, sin(a) * 0.26), out * 0.85 + Vector3(0, -0.35, 0), Vector3(0, -0.6, 0), (0.34 - row * 0.04) * (1.0 - front * 0.35), Vector2(0.125, 0.05), pelt.lightened(0.06 * row), pelt_tip, out, 3, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.5, 0.96, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.5, 0.16)
		s.limb([sh - Vector3(side * 0.08, 0, 0), sh + Vector3(side * 0.13, -0.2, 0.02), wrist + Vector3(0, 0.1, -0.02), wrist], [Vector2.ONE * 0.17, Vector2.ONE * 0.135, Vector2.ONE * 0.165, Vector2.ONE * 0.125], [skin, skin, skin, shade], 10, Vector3.BACK)
		for k in 2:
			s.ring(wrist + Vector3(-side * 0.02 * k, 0.04 + k * 0.08, -0.01 - k * 0.016), Vector3(side * 0.25, -1, 0.25), 0.15 + k * 0.007, 0.042, Color("c4b08c"), Color("907858"), 11, 4)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.08, 0.04), Vector3(0.145, 0.13, 0.155), skin, shade, 10, 7)
		s.ball(wrist + Vector3(-side * 0.11, -0.05, 0.11), Vector3(0.055, 0.055, 0.08), skin, shade, 8, 6)
		if side < 0.0:
			_bone_axe(s, wrist + Vector3(-0.02, -0.09, 0.08), bone, bone_low, spirit)
	# The head: an orc's tusked jaw under a horned beast's skull.
	s.bone("head", "chest", Vector3(0, 1.08, 0.08))
	s.ball(Vector3(0, 1.3, 0.08), Vector3(0.36, 0.34, 0.34), skin, shade, 12, 6)
	var jaw := Vector3(0, 1.13, 0.2)
	s.ball(jaw, Vector3(0.32, 0.15, 0.28), skin.lightened(0.08), shade.lightened(0.05), 14, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", Vector3(side * 0.34, 1.24, 0.0))
		_leaf(s, Vector3(side * 0.3, 1.24, 0.02), Vector3(side, 0.08, -0.25), Vector3(0, -0.2, 0), 0.34, 0.1, skin, shade, Vector3(0, 0.3, 1), Color("d88a98"))
		s.bone("head")
		s.gloss(0.25)
		s.spike(jaw + Vector3(side * 0.24, 0.0, 0.17), Vector3(side * 0.45, 1, 0.3), Vector3(-side * 0.25, 0.1, -0.1), 0.24, 0.055, Color("f0e4c0"), Color.WHITE, 5, 8)
		s.gloss(0.0)
	var first := s.tris()
	var c := Vector3(0, 1.45, 0.14)
	var r := Vector3(0.42, 0.33, 0.38)
	s.ball(c, r, bone.lightened(0.05), bone, 20, 10)
	s.ball(Vector3(0, 1.31, 0.42), Vector3(0.235, 0.15, 0.2), bone.lightened(0.03), bone_low.lightened(0.15), 14, 7)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.25, 1.3, 0.3), Vector3(0.12, 0.09, 0.15), bone, bone_low, 10, 5)
	s.cling(first)
	s.paint(T.UNLIT)
	var pit := Color("2a1838")
	for side: float in [-1.0, 1.0]:
		var socket := PackedVector2Array()
		for p in T.circle(0.33, 0.33, 16):
			socket.append(Vector2(p.x, p.y - maxf(p.y, 0.0) * 0.45 * (0.55 - side * -p.x * 1.6)))
		s.patch(c, r, side * 29, 4, socket, pit, Color("402450"), 0.007, 3)
		s.patch(Vector3(0, 1.31, 0.42), Vector3(0.235, 0.15, 0.2), side * 17, 22, PackedVector2Array([Vector2(-side * 0.1, -0.2), Vector2(side * 0.14, -0.12), Vector2(side * 0.1, 0.18), Vector2(-side * 0.04, 0.26)]), pit, pit, 0.008, 1)
	s.bone("eyes", "head", Vector3(0, 1.47, 0.44))
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 28, 2, T.circle(0.17, 0.2, 14), spirit, Color("2ca8e0"), 0.022, 2)
		s.paint(T.UNLIT)
		s.patch(c, r, side * 28 + 2.0, 6, T.circle(0.06, 0.066, 8), Color.WHITE, Color.WHITE, 0.034, 1)
		s.paint(T.GLOW)
	s.bone("head")
	s.paint(T.LIT)
	# War paint and a crack.
	s.patch(c, r, 0, 38, PackedVector2Array([Vector2(0, 0.34), Vector2(0.09, 0.1), Vector2(0, -0.32), Vector2(-0.09, 0.1)]), cloth, cloth, 0.008, 3)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 20, 42, PackedVector2Array([Vector2(0, 0.2), Vector2(0.06, 0.04), Vector2(0, -0.17), Vector2(-0.06, 0.04)]), cloth, cloth, 0.008, 2)
	s.line_on(c, r, 52, 36, PackedVector2Array([Vector2(-0.1, 0.24), Vector2(0.0, 0.1), Vector2(-0.07, 0.02), Vector2(0.06, -0.14)]), 0.012, Color("6a5048"))
	s.cling()
	# Teeth of the skull.
	for i in 6:
		var t := (float(i) - 2.5) / 2.5
		s.spike(Vector3(t * 0.17, 1.22, 0.58 - t * t * 0.09), Vector3(0, -1, 0.05), Vector3.ZERO, 0.1 if absf(t) > 0.9 else 0.065, 0.032, Color("e8dcbc"), Color.WHITE, 2, 6)
	# Great curved horns.
	s.gloss(0.25)
	for side: float in [-1.0, 1.0]:
		var path := [Vector3(0.3, 1.55, 0.06), Vector3(0.47, 1.6, 0.04), Vector3(0.63, 1.7, 0.03), Vector3(0.7, 1.86, 0.04), Vector3(0.66, 2.02, 0.08), Vector3(0.56, 2.12, 0.13)]
		for i in path.size():
			path[i] = Vector3((path[i] as Vector3).x * side, (path[i] as Vector3).y, (path[i] as Vector3).z)
		s.tube(path, [Vector2.ONE * 0.12, Vector2.ONE * 0.11, Vector2.ONE * 0.095, Vector2.ONE * 0.075, Vector2.ONE * 0.045, Vector2.ONE * 0.003], [Color("5a4250"), Color("6e5458"), Color("94786a"), Color("c0a888"), Color("e8dcb8"), Color("fff4d8")], 9, Vector3.BACK)
		s.ring((path[1] as Vector3), Vector3(side, 0.35, 0), 0.115, 0.024, Color("c4b08c"), Color("907858"), 11, 4)
	s.gloss(0.0)
	s.bone("sway_mane", "head", Vector3(0, 1.6, -0.12))
	for i in 6:
		var t := float(i) / 5.0
		s.tuft(Vector3(0, 1.74 - t * 0.5, 0.06 - sin(t * 2.0) * 0.3), Vector3(sin(float(i) * 2.1) * 0.25, 0.75 - t * 0.9, -0.8), Vector3(0, -0.35, -0.15), 0.36 - t * 0.06, Vector2(0.115, 0.09), Color("8a2c40"), Color("e0503c"), Vector3.RIGHT, 4, 6)


func _bone_axe(s: T, at: Vector3, bone: Color, bone_low: Color, spirit: Color) -> void:
	var up := Vector3(-0.05, 0.42, 1).normalized()
	s.gloss(0.2)
	s.limb([at - up * 0.24, at + up * 0.2, at + up * 0.66], [Vector2.ONE * 0.042, Vector2.ONE * 0.036, Vector2.ONE * 0.05], [bone_low, bone, bone], 9)
	for side: float in [-1.0, 1.0]:
		s.ball(at - up * 0.26 + Vector3(side * 0.035, 0, 0), Vector3.ONE * 0.055, bone, bone_low, 8, 6)
	# A blade cut from a shoulder bone.
	var edge := Vector3.UP - up * up.dot(Vector3.UP)
	edge = -edge.normalized()
	var blade := PackedVector2Array([Vector2(0.0, 0.3), Vector2(0.02, 0.68), Vector2(0.14, 0.74), Vector2(0.29, 0.72), Vector2(0.37, 0.58), Vector2(0.38, 0.42), Vector2(0.33, 0.28), Vector2(0.22, 0.2), Vector2(0.17, 0.32)])
	s.plate(blade, Transform3D(Basis(edge, up, edge.cross(up)), at), 0.05, bone.lightened(0.08), bone_low.lightened(0.1), Color("f4ecd4"), 0.025)
	s.spike(at + up * 0.55 - edge * 0.03, -edge, up * 0.2, 0.2, 0.05, bone_low, Color("f4ecd4"), 3, 7)
	s.gloss(0.0)
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.ball(at + up * 0.52 + edge * 0.2 + edge.cross(up) * side * 0.045, Vector3.ONE * 0.034, spirit, spirit.darkened(0.2), 7, 5)
	s.paint(T.LIT)


func shadow_ninja(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("b088ff")
	s.rim_amount = 0.6
	var suit := Color("3c3a80")
	var suit_low := Color("201c4c")
	var wrap := Color("6a66a8")
	var red := Color("e03450")
	var red_low := Color("9a1c40")
	var steel := Color("b4c0dc")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.14, 0.4, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.03, 0), hip + Vector3(side * 0.04, -0.14, 0), hip + Vector3(side * 0.04, -0.2, 0)], [Vector2.ONE * 0.14, Vector2.ONE * 0.155, Vector2.ONE * 0.11], [suit, suit, suit_low], 12)
		s.limb([hip + Vector3(side * 0.04, -0.2, 0), hip + Vector3(side * 0.04, -0.34, 0)], [Vector2.ONE * 0.085, Vector2.ONE * 0.075], [wrap, wrap.darkened(0.2)], 10)
		for k in 2:
			s.ring(hip + Vector3(side * 0.04, -0.25 - k * 0.055, 0), Vector3(0.1, 1, 0), 0.083, 0.016, wrap.lightened(0.2), wrap, 12, 4)
		s.ball(hip + Vector3(side * 0.045, -0.345, 0.05), Vector3(0.095, 0.06, 0.15), suit, suit_low, 12, 7)
	s.bone("chest", "body", Vector3(0, 0.42, 0))
	var c := Vector3(0, 0.58, 0)
	var r := Vector3(0.27, 0.27, 0.22)
	s.ball(c, r, suit.lightened(0.05), suit_low, 18, 11)
	s.tube([Vector3(-0.17, 0.8, 0.1), Vector3(-0.06, 0.68, 0.215), Vector3(0.1, 0.53, 0.225), Vector3(0.17, 0.45, 0.16)], [Vector2(0.03, 0.03)], [wrap], 6, Vector3.BACK)
	s.tube([Vector3(0.17, 0.8, 0.1), Vector3(0.06, 0.69, 0.21), Vector3(0.0, 0.62, 0.222)], [Vector2(0.03, 0.026)], [wrap], 6, Vector3.BACK)
	s.ring(Vector3(0, 0.45, 0), Vector3.UP, 0.235, 0.05, red, red_low, 20, 6, 0.88)
	s.ball(Vector3(0.1, 0.45, 0.22), Vector3(0.055, 0.055, 0.045), red.lightened(0.1), red_low, 9, 6)
	for k in 2:
		_leaf(s, Vector3(0.1, 0.44, 0.23), Vector3(0.12 + k * 0.4, -1, 0.15), Vector3(0.1, 0, 0), 0.23, 0.045, red, red_low, Vector3.BACK, Color.TRANSPARENT, 0.6, 4)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.25, 0.72, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.18, -0.24, 0.13)
		s.limb([sh - Vector3(side * 0.06, 0, 0), sh + Vector3(side * 0.12, -0.1, 0.02), wrist], [Vector2.ONE * 0.1, Vector2.ONE * 0.105, Vector2.ONE * 0.08], [suit, suit, suit_low], 11, Vector3.BACK)
		s.gloss(0.45)
		s.tube([sh + Vector3(side * 0.125, -0.13, 0.05), wrist], [Vector2.ONE * 0.1, Vector2.ONE * 0.088], [steel.darkened(0.25), steel.darkened(0.45)], 10, Vector3.BACK)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.05, 0.04), Vector3(0.09, 0.085, 0.095), wrap, suit, 11, 7)
		if side < 0.0:
			_blade(s, wrist + Vector3(-0.02, -0.055, 0.07), steel, red)
		else:
			# A throwing star, ready between the fingers.
			s.gloss(0.5)
			s.plate(T.star(4, 0.17, 0.055), Transform3D(Basis(Vector3.UP, 0.5), wrist + Vector3(0.05, -0.06, 0.16)), 0.026, steel.lightened(0.15), steel.darkened(0.2), Color("e8f0ff"), 0.02)
			s.gloss(0.0)
	# The sheath across the back.
	s.bone("chest")
	var back := Vector3(0.62, 0.72, 0).normalized()
	s.limb([Vector3(0, 0.62, -0.27) - back * 0.42, Vector3(0, 0.62, -0.27) + back * 0.36], [Vector2.ONE * 0.05], [Color("54305c"), Color("7a3a60")], 9)
	s.gloss(0.5)
	s.ball(Vector3(0, 0.62, -0.27) + back * 0.4, Vector3(0.075, 0.04, 0.075), Color("f0b840"), Color("a86c20"), 10, 5, Basis(Vector3.BACK, -0.7))
	s.gloss(0.0)
	# The scarf: a thick loop and two long tails in the wind.
	s.ring(Vector3(0, 0.83, 0.0), Vector3(0, 1, 0.12), 0.23, 0.085, red.lightened(0.06), red_low, 20, 8)
	_ribbon(s, ["tail", "tail2", "tail3"], [Vector3(0.1, 0.84, -0.22), Vector3(0.2, 0.86, -0.42), Vector3(0.32, 0.8, -0.62), Vector3(0.4, 0.88, -0.82), Vector3(0.52, 0.84, -1.0)], 0.1, red, red_low)
	_ribbon(s, ["sway_scarf"], [Vector3(-0.06, 0.82, -0.22), Vector3(-0.12, 0.76, -0.4), Vector3(-0.22, 0.64, -0.54), Vector3(-0.3, 0.6, -0.72)], 0.085, red.darkened(0.08), red_low)
	# The hood, and only shadow inside it.
	s.bone("head", "chest", Vector3(0, 0.86, 0.02))
	var hc := Vector3(0, 1.16, 0.03)
	var hr := Vector3(0.45, 0.39, 0.42)
	s.ball(hc, hr, suit.lightened(0.06), suit_low.lightened(0.04), 26, 14)
	var slit := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		slit.append(Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.7) * 0.86, signf(sin(a)) * pow(absf(sin(a)), 0.7) * 0.36))
	s.patch(hc, hr, 0, 2, slit, Color("1c1438"), Color("2c1c50"), 0.008, 5)
	s.eyes("head", hc, hr, 25, 1, 0.14, Color("ff2c44"), Color("ffb43c"), "angry", suit_low.lightened(0.05))
	# The browband's steel plate.
	s.gloss(0.55)
	var plate := PackedVector2Array([Vector2(-0.46, -0.12), Vector2(-0.2, -0.16), Vector2(0, -0.2), Vector2(0.2, -0.16), Vector2(0.46, -0.12), Vector2(0.42, 0.14), Vector2(0.2, 0.18), Vector2(0, 0.19), Vector2(-0.2, 0.18), Vector2(-0.42, 0.14)])
	s.patch(hc, hr, 0, 39, plate, steel, steel.darkened(0.25), 0.035, 4)
	s.gloss(0.0)
	var badge := T.on_ball(hc, hr, 0, 38)
	var up: Vector3 = Vector3.RIGHT.cross(badge[1]) * -1.0
	s.plate(T.star(4, 0.085, 0.032), Transform3D(Basis(up.cross(badge[1]), up, badge[1]), (badge[0] as Vector3) + (badge[1] as Vector3) * 0.034), 0.02, red.lightened(0.1), red, red_low, 0.008)
	# The top of the hood goes up in shadow.
	s.bone("sway_smoke", "head", Vector3(0, 1.45, -0.1))
	for k: Array in [[0.0, 0.0, 0.62, 0.2], [0.13, -0.1, 0.4, 0.13], [-0.15, -0.07, 0.46, 0.14], [0.05, -0.22, 0.4, 0.14], [-0.07, 0.1, 0.32, 0.1]]:
		var path := []
		var radii := []
		var tones := []
		for i in 9:
			var h := float(i) / 8.0
			var curl := sin(h * 4.2 + float(k[0]) * 9.0) * 0.1 * h
			path.append(Vector3(float(k[0]) * (1.0 + h * 0.7) + curl, 1.4 - absf(k[0]) * 0.3 + float(k[2]) * h * (1.0 - h * 0.25), -0.08 + float(k[1]) - float(k[2]) * (0.25 * h + 0.55 * h * h)))
			radii.append(Vector2.ONE * float(k[3]) * (1.0 - pow(h, 1.6)) + Vector2.ONE * 0.002)
			tones.append(suit.lightened(0.04).lerp(Color("9a64ff"), smoothstep(0.15, 1.0, h)))
		s.tube(path, radii, tones, 8)


## A flat scarf end on its own bones.
func _ribbon(s: T, names: Array, path: Array, width: float, col: Color, low: Color) -> void:
	var fine := []
	var radii := []
	var tones := []
	var n := (path.size() - 1) * 2
	for i in n + 1:
		var f := float(i) * 0.5
		var k := mini(int(f), path.size() - 2)
		var a: Vector3 = path[maxi(k - 1, 0)]
		var b: Vector3 = path[k]
		var d: Vector3 = path[k + 1]
		var e: Vector3 = path[mini(k + 2, path.size() - 1)]
		fine.append(b.cubic_interpolate(d, a, e, f - float(k)))
		var t := float(i) / float(n)
		radii.append(Vector2(0.022 * (1.0 - t * 0.5), width * (0.75 + 0.5 * t) * (0.02 if i == n else 1.0)))
		tones.append(col.lerp(low, t * 0.6))
	s.flex(names, "chest", fine, radii, tones, 8, Vector3.UP)
	s.bone("chest")


func _blade(s: T, at: Vector3, steel: Color, red: Color) -> void:
	var up := Vector3(-0.1, 0.5, 1).normalized()
	s.limb([at - up * 0.14, at + up * 0.08], [Vector2.ONE * 0.034], [red.darkened(0.3), red.darkened(0.1)], 8)
	s.gloss(0.5)
	s.ball(at + up * 0.1, Vector3(0.075, 0.075, 0.025), Color("f0b840"), Color("a86c20"), 12, 5, Basis.looking_at(up, Vector3.UP))
	var edge := up.cross(Vector3.RIGHT).normalized()
	var blade := PackedVector2Array([Vector2(-0.032, 0.1), Vector2(0.036, 0.1), Vector2(0.05, 0.36), Vector2(0.038, 0.64), Vector2(-0.02, 0.84), Vector2(-0.034, 0.6), Vector2(-0.026, 0.34)])
	s.plate(blade, Transform3D(Basis(edge, up, edge.cross(up)), at), 0.026, steel.lightened(0.25), steel, Color("eef4ff"), 0.01)
	s.gloss(0.0)


func ghost(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("ffc8ff")
	s.rim_amount = 0.6
	var top := Color("9a6ae0")
	var mid := Color("7a48cc")
	var low := Color("4c2496")
	var skin := s.tris()
	# A sheet of shadow: a drooping cowl above, a torn hem that flares below.
	var body := func(u: float, v: float) -> Array:
		var a := u * TAU + PI * 0.5
		var k := T.sample([[0.0, 1.5, 0.0, 0.0, -0.05], [0.07, 1.49, 0.12, 0.0, -0.05], [0.16, 1.44, 0.23, 0.0, -0.04], [0.27, 1.34, 0.34, 0.0, -0.02], [0.4, 1.18, 0.44, 0.0, 0.0], [0.54, 0.97, 0.48, 0.0, 0.0], [0.7, 0.72, 0.46, 0.0, 0.0], [0.86, 0.42, 0.5, 0.0, -0.03], [1.0, 0.16, 0.6, 0.0, -0.08]], v)
		var hem := smoothstep(0.6, 1.0, v)
		var fold := cos(a * 7.0 + 0.4)
		var rr: float = float(k[2]) * (1.0 + 0.1 * fold * hem)
		var tear := hem * hem * (0.13 * fold + 0.05 * cos(a * 3.0))
		return [Vector3(float(k[3]) + cos(a) * rr, float(k[1]) - tear, float(k[4]) + sin(a) * rr * 0.92), top.lightened(0.05).lerp(mid, smoothstep(0.1, 0.6, v)).lerp(low, smoothstep(0.55, 1.0, v))]
	_grid(s, 42, 18, body, true)
	s.cling(skin)
	var c := Vector3(0, 1.0, 0)
	var r := Vector3(0.47, 0.45, 0.43)
	s.eyes("body", c, r, 27, 12, 0.15, Color("c02a94"), Color("ff86d8"))
	s.cheeks(c, r, 48, -9, 0.13, Color("f07ac8"))
	s.mouth(c, r, 0, -12, 0.24, 0.32, 2, Color("2c0c48"), Color("e060b0"))
	s.cling()
	s.ball(Vector3(0, 0.44, -0.03), Vector3(0.42, 0.1, 0.38), Color("2c1458"), Color("2c1458"), 16, 5)
	# The cowl's tip, curled over like a nightcap.
	s.bone("sway_cowl", "body", Vector3(0, 1.4, -0.05))
	s.tube([Vector3(0, 1.35, -0.03), Vector3(-0.01, 1.47, -0.06), Vector3(-0.02, 1.57, -0.11), Vector3(0.0, 1.67, -0.18), Vector3(0.08, 1.74, -0.25), Vector3(0.18, 1.73, -0.29), Vector3(0.24, 1.65, -0.3), Vector3(0.22, 1.575, -0.29), Vector3(0.165, 1.57, -0.27)], [Vector2.ONE * 0.285, Vector2.ONE * 0.2, Vector2.ONE * 0.145, Vector2.ONE * 0.115, Vector2.ONE * 0.09, Vector2.ONE * 0.075, Vector2.ONE * 0.058, Vector2.ONE * 0.038, Vector2.ONE * 0.002], [top.lerp(mid, 0.12), top.lightened(0.03), top.lightened(0.08), top.lightened(0.14), top.lightened(0.2), top.lightened(0.26)], 14)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.4, 0.82, 0.08)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh - Vector3(side * 0.08, 0, 0), sh + Vector3(side * 0.13, -0.01, 0.1), sh + Vector3(side * 0.22, 0.0, 0.22), sh + Vector3(side * 0.24, -0.09, 0.3)], [Vector2.ONE * 0.1, Vector2.ONE * 0.1, Vector2.ONE * 0.105, Vector2.ONE * 0.075], [mid, mid.lerp(top, 0.5), top, top.lightened(0.15)], 11, Vector3.UP)
	# Will-o'-the-wisps circling below the face.
	s.bone("spin_wisps", "body", Vector3(0, 0.5, 0))
	s.paint(T.GLOW)
	for i in 3:
		var a := TAU * float(i) / 3.0
		var at := Vector3(cos(a) * 0.82, 0.42 + 0.08 * float(i % 2), sin(a) * 0.82)
		var path := []
		for h: float in [-0.09, -0.075, -0.03, 0.03, 0.1, 0.18, 0.25, 0.3]:
			path.append(at + Vector3(0, h, 0) + Vector3(sin(a), 0.0, -cos(a)) * maxf(h, 0.0) * maxf(h, 0.0) * 2.2)
		s.tube(path, [Vector2.ONE * 0.004, Vector2.ONE * 0.05, Vector2.ONE * 0.088, Vector2.ONE * 0.092, Vector2.ONE * 0.07, Vector2.ONE * 0.042, Vector2.ONE * 0.018, Vector2.ONE * 0.002], [Color("d8fff8"), Color("d8fff8"), Color("b0fbf4"), Color("78e8f4"), Color("58ccf0"), Color("68a8f4"), Color("8c90ff"), Color("a884ff")], 10)
	s.paint(T.LIT)
