extends RefCounted
## Two maps. ภูเขาไฟ: a bat of flame, a coal spirit, a lava orc, a baby dragon in its lava egg,
## a mage under a volcano hat and the dragon that carries a volcano. สุสาน: a skeleton knight,
## a vampire bat, a sheet ghost, an undead patchwork cat, a witch on her broom and the
## skeleton king.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["flame_bee", "ember_ghost", "fire_orc", "lava_dino", "magma_wizard", "magma_dragon",
	"bone_knight", "blood_bat", "grave_ghost", "ghoul_hound", "grave_witch", "bone_lord"]

const LAVA := Color("f2561a")
const LAVA_HOT := Color("ffb234")
const ROCK := Color("473843")
const ROCK_LOW := Color("231a28")
const BONE := Color("d6c9b4")
const BONE_LOW := Color("9a8698")
const INK := Color("2a1a30")


# --- shared parts --------------------------------------------------------------------------

## A turned shape standing on `at`: keys [height, radius, colour, (shift x, shift z)], `deep`
## its depth against its width.
func _lathe(s: T, at: Vector3, keys: Array, sides := 20, deep := 1.0, turn := Basis()) -> void:
	var rings := []
	for k: Array in keys:
		var off := Vector3(float(k[3]) if k.size() > 3 else 0.0, k[0], float(k[4]) if k.size() > 4 else 0.0)
		rings.append({"c": at + turn * off, "u": turn.x * maxf(k[1], 0.0006), "w": turn.z * maxf(float(k[1]) * deep, 0.0006), "col": k[2]})
	s.loft(rings, sides)


## Cuts everything since `mark` (= _mark(s), same bone) into flat facets, each corner moved a
## little: rock, coal, obsidian.
func _mark(s: T) -> Vector2i:
	return Vector2i(s.verts.size(), s.idx.size())


func _facet(s: T, mark: Vector2i, rough := 0.0, shade := 0.1) -> void:
	var pts := []
	for i in range(mark.y, s.idx.size()):
		var k := s.idx[i]
		pts.append([_jolt(s.verts[k], rough), s.norms[k], s.cols[k]])
	s.verts.resize(mark.x)
	s.norms.resize(mark.x)
	s.cols.resize(mark.x)
	s.idx.resize(mark.y)
	for i in range(0, pts.size(), 3):
		var a: Vector3 = pts[i][0]
		var b: Vector3 = pts[i + 1][0]
		var c: Vector3 = pts[i + 2][0]
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1e-14:
			continue
		n = n.normalized()
		if n.dot((pts[i][1] as Vector3) + (pts[i + 1][1] as Vector3) + (pts[i + 2][1] as Vector3)) < 0.0:
			n = -n
		var dark := absf(sin(a.x * 91.0 + b.y * 57.0 + c.z * 73.0)) * shade
		for k in 3:
			s.idx.append(s.verts.size())
			s.verts.append(pts[i + k][0])
			s.norms.append(n)
			s.cols.append((pts[i + k][2] as Color).darkened(dark))


func _jolt(p: Vector3, amount: float) -> Vector3:
	if amount <= 0.0:
		return p
	var q := Vector3(roundf(p.x * 83.0 + 0.31), roundf(p.y * 83.0 + 0.31), roundf(p.z * 83.0 + 0.31))
	return p + Vector3(sin(q.dot(Vector3(12.9, 78.2, 37.7))), sin(q.dot(Vector3(39.3, 11.1, 83.1))), sin(q.dot(Vector3(73.1, 52.2, 9.7)))) * amount


## A chunk of rock with flat faces.
func _rock(s: T, c: Vector3, r: Vector3, top := ROCK, low := ROCK_LOW, turn := Basis(), sides := 6, bands := 4) -> void:
	var m := _mark(s)
	s.ball(c, r, top, low, sides, bands, turn)
	_facet(s, m, minf(r.x, minf(r.y, r.z)) * 0.16, 0.16)


## A basis whose y runs along `n`.
static func _along(n: Vector3, twist := 0.0) -> Basis:
	n = n.normalized()
	var x := n.cross(Vector3.BACK if absf(n.z) < 0.9 else Vector3.UP).normalized()
	return Basis(x, n, x.cross(n)).orthonormalized() * Basis(Vector3.UP, twist)


## A living flame: a red-orange skirt of tongues round a hot heart.
func _flame(s: T, at: Vector3, size: float, lean := Vector3(0, 0, -0.15), tongues := 6) -> void:
	var was := s._paint
	s.paint(T.GLOW)
	for i in tongues:
		var a := TAU * (float(i) + 0.25) / float(tongues)
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(at + out * size * 0.17, Vector3(0, 0.85, 0) + out * 0.5 + lean, Vector3(0, 0.3, 0) - out * 0.45 + lean, size * (0.72 + 0.16 * sin(float(i) * 2.6)), Vector2.ONE * size * 0.18, Color("d8330f"), Color("ff8a1e"), Vector3.RIGHT, 4, 6)
	s.tuft(at, Vector3(0, 1, 0) + lean, Vector3(0, 0.2, 0) + lean, size * 1.2, Vector2.ONE * size * 0.22, Color("ff9420"), Color("ffe48c"), Vector3.RIGHT, 5, 7)
	s.paint(was)


## A jagged glowing crack on an ellipsoid (or, clinging, on the real skin).
func _crack(s: T, c: Vector3, r: Vector3, yaw: float, pitch: float, length: float, angle: float, width := 0.014, col := Color("ff7a1e")) -> void:
	var was := s._paint
	s.paint(T.GLOW)
	var d := Vector2.from_angle(deg_to_rad(angle))
	var q := d.orthogonal()
	var pts := PackedVector2Array()
	for i in 6:
		var t := float(i) / 5.0
		pts.append(d * (t - 0.5) * length + q * length * [0.0, 0.12, -0.08, 0.13, -0.05, 0.02][i])
	s.line_on(c, r, yaw, pitch, pts, width, col)
	s.line_on(c, r, yaw, pitch, PackedVector2Array([pts[3], pts[3] + (d * 0.2 + q * 0.25) * length, pts[3] + (d * 0.42 + q * 0.27) * length]), width * 0.7, col)
	s.paint(was)


## A piece of eggshell or a helmet: the ellipsoid's cap from its pole (turn.y) down to the
## latitude `edge` in degrees, with `teeth` jags of `jag` degrees.
func _shell(s: T, c: Vector3, r: Vector3, turn: Basis, edge: float, teeth: int, jag: float, top: Color, low: Color, inner: Color, thick := 0.03, rows := 5) -> void:
	var n := teeth * 4
	var base := s.verts.size()
	for j in n + 1:
		var a := TAU * float(j % n) / float(n)
		var zig: float = [0.0, 0.5, 1.0, 0.5][j % 4]
		var e := edge + jag * (zig * (0.75 + 0.35 * sin(float((j % n) / 4) * 2.4)) - 0.5)
		for k in rows + 3:
			var lat := deg_to_rad(lerpf(89.0, e, minf(float(k) / float(rows), 1.0)))
			var d := Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat))
			var shrink := 1.0 if k <= rows else 0.0
			var p := d * (r - Vector3.ONE * thick * (1.0 - shrink))
			if k == rows + 2:
				lat = deg_to_rad(minf(e + 26.0, 88.0))
				p = Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat)) * (r - Vector3.ONE * thick)
			s.verts.append(c + turn * p)
			s.norms.append((turn * ((d / r).normalized() * (1.0 if k <= rows else -1.0))).normalized())
			s.cols.append(top.lerp(low, float(k) / float(rows)) if k <= rows else inner)
	var row := rows + 3
	for j in n:
		for k in row - 1:
			var p := base + j * row + k
			s.idx.append_array([p, p + row, p + 1, p + 1, p + row, p + row + 1])


## Cloth: a grid of points (rows top to hem), lit from the side `out` points to.
func _cloth(s: T, rows: Array, tones: Array, out: Vector3) -> void:
	var base := s.verts.size()
	var n: int = rows[0].size()
	var last := rows.size() - 1
	for i in rows.size():
		for j in n:
			var tu: Vector3 = rows[i][mini(j + 1, n - 1)] - rows[i][maxi(j - 1, 0)]
			var tv: Vector3 = rows[mini(i + 1, last)][j] - rows[maxi(i - 1, 0)][j]
			var nn := tu.cross(tv).normalized()
			s.verts.append(rows[i][j])
			s.norms.append(nn if nn.dot(out) >= 0.0 else -nn)
			s.cols.append(tones[mini(i, tones.size() - 1)])
	for i in last:
		for j in n - 1:
			var p := base + i * n + j
			s.idx.append_array([p, p + n, p + 1, p + 1, p + n, p + n + 1])


## Eyes of a spirit: dark sockets with a burning iris. mood "angry" lays a brow over them.
func _soul_eyes(s: T, parent: String, c: Vector3, r: Vector3, yaw: float, pitch: float, size: float, socket: Color, fire: Color, core: Color, mood := "cute", lid := BONE, wide := 0.9, iris := 0.62) -> void:
	var was := s._paint
	var was_bone: String = s.bones[s._cur][0]
	s.bone("eyes", parent, s._on(c, r, 0.0, pitch, Vector2.ZERO, 0.0)[0])
	for side: float in [-1.0, 1.0]:
		var at := s._on(c, r, yaw * side, pitch, Vector2.ZERO, 0.0)
		var n: Vector3 = at[1]
		var p: Vector3 = at[0] - n * size * size / (2.0 * minf(r.x, r.y)) * 0.55
		var x := Vector3.UP.cross(n).normalized()
		var y := n.cross(x)
		s.paint(T.UNLIT)
		s.dome(p, n, y, size * wide * 1.08, size * 1.08, size * 0.3, socket, socket.lightened(0.06), 16, 3)
		s.paint(T.GLOW)
		var e := p + n * size * 0.1 - x * side * size * 0.08
		s.dome(e, n, y, size * wide * iris, size * iris * 1.12, size * 0.28, fire, fire.lightened(0.15), 14, 3)
		s.dome(e + n * size * 0.06 - y * size * 0.06, n, y, size * wide * iris * 0.56, size * iris * 0.62, size * 0.27, core, core.lightened(0.3), 12, 2)
		s.paint(T.UNLIT)
		s.dome(e + n * size * 0.19 + y * size * 0.27 + x * size * 0.18, n, y, size * 0.15, size * 0.15, size * 0.12, Color.WHITE, Color.WHITE, 10, 2)
		if mood != "cute":
			s.paint(T.LIT)
			s._lid(p, n, size, wide, side, mood, lid)
	s.bone(was_bone)
	s.paint(was)


## A row of skull teeth: a dark smile ruled into teeth.
func _teeth(s: T, c: Vector3, r: Vector3, pitch: float, half: float, count: int, tall: float, bend := 0.08) -> void:
	var was := s._paint
	s.paint(T.UNLIT)
	s.line_on(c, r, 0, pitch, T.arc(half, bend, 9), tall * r.y * 0.13, INK)
	for i in count:
		var t := (float(i) + 0.5) / float(count) * 2.0 - 1.0
		var y := bend * (t * t - 0.5)
		s.line_on(c, r, 0, pitch, PackedVector2Array([Vector2(t * half, y + tall * 0.5), Vector2(t * half, y), Vector2(t * half, y - tall * 0.5)]), tall * r.y * 0.1, INK)
	s.paint(was)


## A small ornamental skull looking along `turn`.z.
func _little_skull(s: T, c: Vector3, size: float, turn := Basis(), glow := Color("2a1a30"), top := BONE, low := BONE_LOW) -> void:
	s.ball(c, Vector3(1.0, 0.86, 0.92) * size, top, low, 10, 6, turn)
	s.ball(c + turn * Vector3(0, -0.62, 0.22) * size, Vector3(0.6, 0.42, 0.6) * size, top.lerp(low, 0.4), low, 8, 4, turn)
	var was := s._paint
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(c + turn * Vector3(side * 0.4, -0.08, 0.76) * size, Vector3(0.27, 0.3, 0.16) * size, INK, INK, 7, 4, turn)
		if glow != INK:
			s.paint(T.GLOW)
			s.ball(c + turn * Vector3(side * 0.4, -0.08, 0.88) * size, Vector3(0.14, 0.15, 0.1) * size, glow, glow, 6, 3, turn)
			s.paint(T.UNLIT)
	s.ball(c + turn * Vector3(0, -0.4, 0.86) * size, Vector3(0.09, 0.12, 0.08) * size, INK, INK, 5, 3, turn)
	s.paint(was)


## A long bone: a shaft with knuckles; `ends` 1 at a, 2 at b, 3 both (none where armour hides it).
func _bone(s: T, a: Vector3, b: Vector3, thick: float, top := BONE, low := BONE_LOW, ref := Vector3.BACK, ends := 3) -> void:
	s.tube([a, a.lerp(b, 0.25), a.lerp(b, 0.75), b], [Vector2.ONE * thick * 1.15, Vector2.ONE * thick * 0.82, Vector2.ONE * thick * 0.82, Vector2.ONE * thick * 1.15], [top, top, top.lerp(low, 0.5), low], 7, ref)
	if ends & 1:
		s.ball(a, Vector3.ONE * thick * 1.45, top, top.lerp(low, 0.4), 8, 5)
	if ends & 2:
		s.ball(b, Vector3.ONE * thick * 1.45, top.lerp(low, 0.3), low, 8, 5)


# --- ภูเขาไฟ --------------------------------------------------------------------------------

func flame_bee(s: T) -> void:
	s.rig = "fly"
	s.rim = Color("ffa050")
	s.rim_amount = 0.5
	var fur := Color("6a3440")
	var fur_low := Color("3a1c2c")
	var gold := Color("f0a040")
	var bc := Vector3(0, 0.46, -0.02)
	var br := Vector3(0.27, 0.31, 0.25)
	s.ball(bc, br, fur, fur_low, 18, 11)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.13, 0.22, 0.04))
		s.ball(Vector3(side * 0.14, 0.17, 0.08), Vector3(0.075, 0.07, 0.1), fur, fur_low, 10, 6)
		for k in 3:
			s.spike(Vector3(side * 0.14 + (float(k) - 1.0) * 0.045, 0.14, 0.15), Vector3((float(k) - 1.0) * 0.3, -0.7, 1), Vector3.ZERO, 0.08, 0.024, gold, Color("ffe0a0"), 2, 5)
	# The wings: bat's fingers with fire stretched between them, burning at the hem.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var root := Vector3(side * 0.18, 0.6, -0.1)
		var span := 1.02
		var tall := 0.92
		s.paint(T.GLOW)
		s.wing_skin(side, root, span, tall, Color("ffb52e"), Color("e0420f"), Color("5a1a24"))
		var wrist := root + Vector3(side * span * 0.42, tall * 0.62, -span * 0.12)
		for f in 4:
			var t := float(f) / 3.0
			var tip := root + Vector3(side * span * lerpf(1.0, 0.3, t), lerpf(tall * 0.42, -tall * 0.52, pow(t, 0.8)), -span * lerpf(0.2, 0.1, t))
			var dir := (tip - wrist).normalized()
			s.bone("wing2_" + tag)
			s.tuft(tip - dir * 0.1, dir + Vector3(0, 0.1, 0), Vector3(0, 0.5 - 0.42 * t, 0), 0.3 - 0.08 * t, Vector2(0.05, 0.035), Color("ff8a1e"), Color("ffe48c"), Vector3.BACK, 4, 6)
		s.paint(T.LIT)
	# A devil's tail with a flame for its spade.
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.3, -0.2), Vector3(0, 0.2, -0.36), Vector3(0.03, 0.17, -0.52), Vector3(0.08, 0.26, -0.64), Vector3(0.1, 0.36, -0.66)], [Vector2(0.06, 0.06), Vector2(0.045, 0.045), Vector2(0.035, 0.035), Vector2(0.03, 0.03)], [fur, fur_low], 8)
	s.bone("tail2")
	_flame(s, Vector3(0.1, 0.33, -0.66), 0.2, Vector3(0, 0, 0), 5)
	s.bone("head", "body", Vector3(0, 0.68, 0.0))
	var c := Vector3(0, 0.98, 0.05)
	var r := Vector3(0.43, 0.37, 0.38)
	s.ball(c, r, fur.lightened(0.04), fur_low.lightened(0.08), 24, 14)
	# A ruff of fire under the chin.
	s.paint(T.GLOW)
	for i in 9:
		var a := PI * (0.5 + (float(i) / 8.0 - 0.5) * 1.15)
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(0, 0.74, 0.02) + out * Vector3(0.24, 0, 0.22), out * 0.75 + Vector3(0, -0.8, 0), Vector3(0, 0.2, 0) + out * 0.3, 0.2 + 0.05 * float((i + 1) % 2), Vector2(0.065, 0.05), Color("f2661a"), Color("ffcf52"), Vector3.UP, 4, 6)
	s.paint(T.LIT)
	# The face: a warm mask, a small muzzle.
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 25, 0, T.circle(0.42, 0.44, 18), gold, Color("d8703a"), 0.01)
	var mz := Vector3(0, 0.89, 0.37)
	var mr := Vector3(0.15, 0.105, 0.1)
	s.ball(mz, mr, Color("f6c078"), Color("e08a4a"), 16, 9)
	s.ball(mz + Vector3(0, 0.065, 0.075), Vector3(0.05, 0.034, 0.034), Color("7a2030"), Color("4a1424"), 10, 6)
	s.mouth(mz, mr, 0, -8, 0.58, 0.62, 2)
	s.eyes("head", c, r, 27, 6, 0.135, Color("a82a10"), Color("ffc02c"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", Vector3(side * 0.25, 1.24, 0.0))
		var up := Vector3(side * 0.52, 1, -0.12).normalized()
		var at := Transform3D(Basis(up.cross(Vector3(side * 0.2, 0, 1)).normalized(), up, Vector3(side * 0.2, 0.1, 1).normalized()), Vector3(side * 0.24, 1.2, 0.0))
		s.plate(T.leaf(0.52, 0.17), at, 0.05, Color("f07a28"), fur, fur_low, 0.03)
		s.paint(T.GLOW)
		s.plate(T.leaf(0.36, 0.095), at.translated_local(Vector3(0, 0.05, 0.045)), 0.02, Color("ffc23c"), Color("c8401a"), Color("d8501a"), 0.008)
		s.paint(T.LIT)
	s.bone("sway_flame", "head", Vector3(0, 1.3, 0))
	_flame(s, Vector3(0, 1.28, 0.02), 0.27)


func ember_ghost(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ff9a50")
	s.rim_amount = 0.5
	var c := Vector3(0, 0.86, 0)
	var r := Vector3(0.45, 0.42, 0.41)
	# The fire inside, its trailing wisp, and coal all round but for the face.
	s.paint(T.UNLIT)
	s.ball(c, r, Color("ffa436"), Color("e2481a"), 26, 16)
	s.paint(T.GLOW)
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.62, 0), Vector3(0, 0.38, -0.02), Vector3(0.05, 0.17, -0.06), Vector3(0.14, 0.0, -0.13), Vector3(0.1, -0.16, -0.22)], [Vector2(0.3, 0.28), Vector2(0.23, 0.21), Vector2(0.16, 0.15), Vector2(0.09, 0.085), Vector2(0.004, 0.004)], [Color("d8360f"), Color("f2661a"), Color("ff8a1e"), Color("ffb234"), Color("ffe48c")], 12)
	s.bone("tail")
	for i in 5:
		var a := TAU * (float(i) + 0.4) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(0, 0.5, 0) + out * 0.2, out * 0.4 + Vector3(0, -0.9, 0), out * 0.35 + Vector3(0, 0.25, 0), 0.26, Vector2(0.075, 0.075), Color("d8360f"), Color("ffb234"), Vector3.RIGHT, 4, 6)
	s.paint(T.LIT)
	s.bone("body")
	var n := 40
	for i in n:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / float(n)
		var a := float(i) * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		if d.dot(Vector3(0, -0.06, 1).normalized()) > 0.62 or d.y > 0.93:
			continue
		var big := 0.125 + 0.022 * sin(float(i) * 3.7)
		_rock(s, c + d * r * 1.0, Vector3(big, 0.1, big), Color("4e3e4a"), ROCK_LOW, _along(d, float(i)), 6, 4)
	s.eyes("body", c, r, 25, 1, 0.135, Color("6a1414"), Color("f0601c"))
	s.mouth(c, r, 0, -19, 0.2, 0.24, 0, Color("6a1414"), Color("ffd060"))
	s.cheeks(c, r, 42, -20, 0.12, Color("e8501e"))
	# Two brows of coal.
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, r, side * 25, 32)
		_rock(s, at[0] + at[1] * 0.03, Vector3(0.105, 0.045, 0.06), Color("4e3e4a"), ROCK_LOW, Basis(Vector3.BACK, side * -0.12), 6, 4)
	s.bone("sway_flame", "body", Vector3(0, 1.2, 0))
	_flame(s, Vector3(0, 1.16, 0), 0.52, Vector3(0, 0, -0.12), 7)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.44, 0.8, 0.08)
		s.bone("arm_" + tag, "body", sh)
		var h := sh + Vector3(side * 0.2, -0.18, 0.16)
		s.paint(T.GLOW)
		s.limb([sh + Vector3(side * -0.06, 0, -0.02), sh.lerp(h, 0.5) + Vector3(side * 0.03, 0, 0), h], [Vector2(0.05, 0.05), Vector2(0.04, 0.04), Vector2(0.06, 0.06)], [Color("d8360f"), LAVA, LAVA_HOT], 8, Vector3.BACK)
		s.paint(T.LIT)
		_rock(s, h + Vector3(side * 0.01, -0.02, 0.02), Vector3(0.115, 0.1, 0.12), Color("4e3e4a"), ROCK_LOW, Basis(), 8, 5)
		for k in 3:
			_rock(s, h + Vector3(side * 0.01 + (float(k) - 1.0) * 0.08, 0.0, 0.13), Vector3(0.04, 0.045, 0.06), Color("4e3e4a"), ROCK_LOW, Basis(), 5, 3)


func fire_orc(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ffa060")
	s.rim_amount = 0.45
	var skin := Color("c85a3e")
	var shade := Color("7e2c30")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.24, 0.4, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.03, -0.17, 0), hip + Vector3(side * 0.04, -0.28, 0.02)], [Vector2(0.18, 0.18), Vector2(0.16, 0.16), Vector2(0.15, 0.15)], [skin, shade, shade], 10)
		_rock(s, hip + Vector3(side * 0.04, -0.28, 0.07), Vector3(0.2, 0.13, 0.25), ROCK, ROCK_LOW, Basis(), 7, 4)
		for k in 3:
			_rock(s, hip + Vector3(side * 0.04 + (float(k) - 1.0) * 0.12, -0.33, 0.28), Vector3(0.06, 0.07, 0.08), ROCK, ROCK_LOW, Basis(), 5, 3)
	s.bone("chest", "body", Vector3(0, 0.42, 0))
	var tc := Vector3(0, 0.76, 0)
	var tr := Vector3(0.52, 0.43, 0.4)
	s.ball(tc, tr, skin, shade, 18, 10)
	# The fire within shows through a cracked belly.
	_crack(s, tc, tr, -22, -18, 0.6, 62, 0.022)
	_crack(s, tc, tr, 24, -14, 0.6, 118, 0.022)
	_crack(s, tc, tr, 150, 15, 0.7, 70, 0.022)
	_crack(s, tc, tr, -150, 5, 0.7, 115, 0.022)
	# A belt of basalt, a cloth before and behind.
	var cloth := Color("5a3050")
	for back: float in [1.0, -1.0]:
		var rows := []
		for i in 5:
			var t := float(i) / 4.0
			var row := []
			for j in 7:
				var u := float(j) / 3.0 - 1.0
				row.append(Vector3(u * (0.25 + 0.03 * t), 0.5 - t * (0.34 + (0.07 if j % 2 == 0 else 0.0)), back * (0.38 + 0.08 * t - 0.09 * u * u + 0.015 * sin(float(j) * 2.0))))
			rows.append(row)
		_cloth(s, rows, [cloth.lightened(0.1), cloth, cloth, cloth.darkened(0.2), Color("e08a2e")], Vector3(0, 0, back))
	for i in 10:
		var a := TAU * (float(i) + 0.5) / 10.0
		_rock(s, Vector3(cos(a) * 0.47, 0.5, sin(a) * 0.37), Vector3(0.12, 0.085, 0.07), ROCK, ROCK_LOW, Basis(Vector3.UP, PI * 0.5 - a), 6, 3)
	s.gloss(0.5)
	s.ball(Vector3(0, 0.5, 0.43), Vector3(0.11, 0.1, 0.05), Color("e0a42e"), Color("8a4a1c"), 12, 7)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.5, 0.47), Vector3(0.055, 0.055, 0.03), LAVA_HOT, LAVA, 8, 5)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.5, 0.96, 0.0)
		var wrist := sh + Vector3(side * 0.24, -0.38, 0.12)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh + Vector3(-side * 0.08, 0.0, 0), sh + Vector3(side * 0.13, -0.14, 0.02), wrist], [Vector2(0.17, 0.17), Vector2(0.15, 0.15), Vector2(0.14, 0.14)], [skin, skin, shade], 10, Vector3.BACK)
		# A crag on each shoulder, lava in its seams.
		s.paint(T.GLOW)
		s.ball(sh + Vector3(side * 0.03, 0.1, 0), Vector3(0.2, 0.15, 0.21), LAVA_HOT, LAVA, 10, 6)
		s.paint(T.LIT)
		for k: Array in [[0.02, 0.2, 0.0, 0.14, 0.12], [0.15, 0.08, 0.1, 0.12, 0.1], [0.15, 0.08, -0.11, 0.12, 0.1], [-0.08, 0.16, 0.14, 0.1, 0.09], [-0.08, 0.16, -0.14, 0.1, 0.09], [0.2, 0.16, 0.0, 0.09, 0.09]]:
			_rock(s, sh + Vector3(side * float(k[0]), k[1], k[2]), Vector3(k[3], k[4], k[3]), ROCK, ROCK_LOW, _along(Vector3(side * float(k[0]), k[1], k[2])), 6, 3)
		s.spike(sh + Vector3(side * 0.08, 0.26, 0), Vector3(side * 0.4, 1, -0.1), Vector3(-side * 0.1, 0, 0), 0.24, 0.075, ROCK, Color("ff6a14"), 4, 6)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		# The right hand is a boulder; the left an orc's fist.
		var big := 1.0 if side < 0.0 else 0.68
		var h := wrist + Vector3(side * 0.03, -0.1 * big, 0.05)
		s.paint(T.GLOW)
		s.ball(h, Vector3(0.21, 0.2, 0.21) * big, LAVA_HOT, LAVA, 12, 7)
		s.paint(T.LIT)
		for k: Array in [[0.0, 0.12, 0.0, 0.19, 0.12, 0.19], [0.13, -0.03, 0.02, 0.12, 0.15, 0.17], [-0.12, -0.05, -0.03, 0.12, 0.14, 0.16], [0.0, -0.05, -0.14, 0.14, 0.16, 0.1]]:
			_rock(s, h + Vector3(side * float(k[0]), k[1], k[2]) * big, Vector3(k[3], k[4], k[5]) * big, ROCK, ROCK_LOW, Basis(), 7, 4)
		for k in 4:
			_rock(s, h + Vector3((float(k) - 1.5) * 0.1, -0.05, 0.17) * big, Vector3(0.06, 0.1, 0.085) * big, ROCK.lightened(0.06), ROCK_LOW, Basis(), 5, 3)
		_rock(s, h + Vector3(-side * 0.17, 0.04, 0.12) * big, Vector3(0.06, 0.06, 0.1) * big, ROCK.lightened(0.06), ROCK_LOW, Basis(), 5, 3)
	s.bone("head", "chest", Vector3(0, 1.0, 0.1))
	var c := Vector3(0, 1.28, 0.13)
	var r := Vector3(0.37, 0.33, 0.33)
	s.ball(c, r, skin.lightened(0.06), shade.lightened(0.06), 20, 12)
	var jaw := Vector3(0, 1.12, 0.22)
	var jr := Vector3(0.34, 0.17, 0.27)
	s.ball(jaw, jr, skin, shade.lightened(0.04), 16, 8)
	# The beard: lava running off the jaw.
	s.bone("sway_beard", "head", Vector3(0, 1.08, 0.34))
	s.paint(T.GLOW)
	for i in 9:
		var a := (float(i) / 8.0 - 0.5) * 2.3
		var out := Vector3(sin(a), 0, cos(a))
		s.tuft(jaw + Vector3(0, -0.06, -0.02) + out * Vector3(0.29, 0, 0.21), out * 0.35 + Vector3(0, -1, 0), Vector3(-sin(a) * 0.35, 0, 0.12), 0.34 - 0.13 * absf(a) + 0.05 * float(i % 2), Vector2(0.085, 0.06), Color("d8360f") if i % 2 == 0 else Color("f2701a"), Color("ffc23c"), Vector3.UP, 3, 6)
	s.paint(T.LIT)
	s.bone("head")
	s.gloss(0.3)
	for side: float in [-1.0, 1.0]:
		s.spike(jaw + Vector3(side * 0.2, 0.02, 0.2), Vector3(side * 0.75, 0.8, 0.35), Vector3(-side * 0.1, 0.1, -0.1), 0.125, 0.045, Color("ead8b8"), Color.WHITE, 4)
	s.gloss(0.0)
	s.line_on(jaw, jr, 0, 14, T.arc(0.42, -0.06), 0.018, Color("4a141c"))
	s.ball(c + Vector3(0, -0.07, 0.33), Vector3(0.1, 0.07, 0.07), skin.lightened(0.12), skin, 12, 8)
	s.eyes("head", c, r, 25, 9, 0.12, Color("b03a08"), Color("ffd23c"), "angry", shade.darkened(0.25))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# A brow of stone and a mane of basalt thorns.
		_rock(s, c + Vector3(side * 0.15, 0.225, 0.235), Vector3(0.17, 0.055, 0.085), ROCK, ROCK_LOW, Basis(Vector3.BACK, side * 0.3), 7, 4)
		s.bone("ear_" + tag, "head", Vector3(side * 0.33, 1.28, 0.08))
		var at := Transform3D(Basis(Vector3(0, side, 0.0), Vector3(side, 0.2, -0.3).normalized(), Vector3(0.1 * side, 0, 1).normalized()), Vector3(side * 0.3, 1.27, 0.09))
		s.plate(T.leaf(0.28, 0.1), at, 0.05, skin.lightened(0.05), shade, shade, 0.03)
		s.bone("head")
	for i in 5:
		var t := float(i) / 6.0
		var p := c + Vector3(0, 0.3 - t * t * 0.24, 0.12 - t * 0.44)
		s.spike(p, Vector3(0, 1.0 - t * 0.7, 0.1 - t * 0.9), Vector3(0, 0, -0.2), 0.3 - 0.05 * absf(t - 0.35) * 4.0, 0.09, ROCK, Color("ff6a14"), 4, 6)
		for side: float in [-1.0, 1.0]:
			if i < 3:
				s.spike(p + Vector3(side * 0.12, -0.05, -0.02), Vector3(side * 0.45, 1.0 - t * 0.7, 0.05 - t * 0.9), Vector3(0, 0, -0.2), 0.2, 0.07, ROCK_LOW.lightened(0.06), Color("ff5a10"), 3, 5)


func lava_dino(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("ffd080")
	s.rim_amount = 0.45
	var skin := Color("e87826")
	var shade := Color("ac381e")
	var cream := Color("f6d48c")
	var cream_low := Color("e0a050")
	var egg := Color("4c3c4c")
	var egg_low := Color("271d2e")
	var c := Vector3(0, 0.56, 0)
	var r := Vector3(0.38, 0.42, 0.36)
	s.ball(c, r, skin, shade, 20, 12)
	s.patch(c, r, 0, 4, T.circle(0.62, 0.86, 18), cream, cream_low, 0.012, 4)
	for i in 3:
		s.line_on(c, r, 0, 34 - i * 17, T.arc(0.4, 0.05), 0.011, cream_low.darkened(0.12))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.22, 0.3, 0.04)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.04, -0.14, 0.03)], [Vector2(0.16, 0.16), Vector2(0.14, 0.14)], [skin, shade], 12)
		s.ball(hip + Vector3(side * 0.05, -0.21, 0.09), Vector3(0.15, 0.095, 0.2), skin, shade, 12, 7)
		for k in 3:
			s.spike(hip + Vector3(side * 0.05 + (float(k) - 1.0) * 0.085, -0.24, 0.24), Vector3((float(k) - 1.0) * 0.2, -0.15, 1), Vector3.ZERO, 0.1, 0.038, egg, egg_low, 2, 6)
	s.bone("body")
	# Still sitting in half its egg: basalt shell with lava in the cracks.
	var ec := Vector3(0, 0.52, -0.01)
	var er := Vector3(0.47, 0.42, 0.45)
	_shell(s, ec, er, Basis(Vector3.RIGHT, PI), -7.0, 9, 27.0, egg_low, egg, Color("ff6a14"), 0.045, 4)
	for k: Array in [[-32, -20], [40, -22], [108, -12], [-100, -14], [-155, -20]]:
		_crack(s, ec, er, k[0], k[1], 0.46, 60 + float(k[0]) * 0.4, 0.016)
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.42, -0.36), Vector3(0, 0.3, -0.58), Vector3(0.04, 0.28, -0.8), Vector3(0.12, 0.38, -0.98), Vector3(0.16, 0.5, -1.04)], [Vector2(0.2, 0.2), Vector2(0.16, 0.16), Vector2(0.11, 0.11), Vector2(0.07, 0.07), Vector2(0.04, 0.04)], [skin, skin, shade], 12)
	for i in 3:
		s.bone(["tail", "tail", "tail2"][i])
		var p: Vector3 = [Vector3(0, 0.5, -0.5), Vector3(0.01, 0.42, -0.68), Vector3(0.05, 0.4, -0.86)][i]
		s.spike(p, Vector3(0, 1, -0.45), Vector3.ZERO, 0.17 - i * 0.03, 0.07 - i * 0.012, egg, LAVA_HOT, 3, 6)
	s.bone("tail2")
	_flame(s, Vector3(0.16, 0.48, -1.04), 0.25, Vector3(0, 0, -0.1), 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.33, 0.78, 0.08)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh + Vector3(-side * 0.04, 0, 0), sh + Vector3(side * 0.12, -0.08, 0.1), sh + Vector3(side * 0.12, -0.08, 0.22)], [Vector2(0.1, 0.1), Vector2(0.085, 0.085), Vector2(0.09, 0.09)], [skin, skin, shade], 10, Vector3.UP)
		for k in 3:
			s.spike(sh + Vector3(side * 0.12 + (float(k) - 1.0) * 0.05, -0.09, 0.28), Vector3((float(k) - 1.0) * 0.3, -0.3, 1), Vector3.ZERO, 0.075, 0.027, egg, egg_low, 2, 5)
		s.wing_skin(side, Vector3(side * 0.16, 0.86, -0.28), 0.56, 0.52, Color("ffc850"), Color("e8601e"), shade.darkened(0.15), "body", 3)
	s.bone("head", "body", Vector3(0, 0.9, 0.04))
	s.tube([Vector3(0, 0.8, 0), Vector3(0, 1.05, 0.05)], [Vector2(0.24, 0.24), Vector2(0.24, 0.24)], [skin], 14)
	var hc := Vector3(0, 1.26, 0.08)
	var hr := Vector3(0.46, 0.39, 0.41)
	s.ball(hc, hr, skin.lightened(0.05), shade.lightened(0.12), 20, 12)
	var sc := Vector3(0, 1.115, 0.38)
	var sr := Vector3(0.25, 0.14, 0.21)
	s.ball(sc, sr, skin.lightened(0.1), skin, 16, 8)
	s.bone("jaw", "head", Vector3(0, 1.09, 0.24))
	s.ball(Vector3(0, 1.03, 0.35), Vector3(0.215, 0.09, 0.2), cream, cream_low, 16, 8)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.07, 0.365), Vector3(0.19, 0.055, 0.185), Color("e8607a"), Color("7a1c30"), 14, 6)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.075, 0.085, 0.155), Vector3(0.025, 0.018, 0.016), Color("8a2a18"), Color("8a2a18"), 8, 5)
		s.paint(T.LIT, 0.2)
		s.spike(sc + Vector3(side * 0.15, -0.09, 0.12), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.09, 0.034, Color("fff0d0"), Color.WHITE, 2, 6)
		s.gloss(0.0)
		for k in 3:
			s.spike(hc + Vector3(side * 0.41, 0.06 - k * 0.12, -0.08), Vector3(side, 0.3 - k * 0.3, -0.45), Vector3(0, 0.12, -0.1), 0.24 - k * 0.03, 0.07, shade, LAVA_HOT, 3, 6)
	s.eyes("head", hc, hr, 30, 9, 0.14, Color("9a2410"), Color("ffb428"))
	s.cheeks(hc, hr, 50, -17, 0.13, Color("f0603a"))
	# The other half of the egg is its hat.
	var turn := Basis(Vector3.RIGHT, -0.24) * Basis(Vector3.BACK, -0.16)
	_shell(s, hc + Vector3(0, 0.02, -0.02), hr + Vector3(0.055, 0.075, 0.06), turn, 36.0, 8, 24.0, egg.lightened(0.06), egg_low.lightened(0.04), Color("ff6a14"), 0.04, 4)
	for k: Array in [[-30, 58, 50], [70, 60, 120], [170, 56, 80], [-120, 60, 100]]:
		_crack(s, hc + Vector3(0, 0.02, -0.02), hr + Vector3(0.055, 0.078, 0.06), k[0], k[1], 0.42, k[2], 0.016)


func magma_wizard(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffa860")
	s.rim_amount = 0.45
	var robe := Color("b02c40")
	var robe_low := Color("5a1638")
	var gold := Color("e8a838")
	# The robe, its hem running off as lava.
	var folds := []
	for k: Array in [[0.98, 0.13, 0.0], [0.93, 0.26, 0.05], [0.84, 0.31, 0.12], [0.68, 0.33, 0.3], [0.5, 0.38, 0.55], [0.34, 0.45, 0.8], [0.24, 0.5, 1.0]]:
		folds.append([k[0], k[1], robe.lerp(robe_low, k[2])])
	_lathe(s, Vector3.ZERO, folds, 22, 0.9)
	s.paint(T.GLOW)
	s.ring(Vector3(0, 0.25, 0), Vector3.UP, 0.49, 0.035, LAVA_HOT, LAVA, 26, 6, 0.9)
	s.bone("sway_hem", "body", Vector3(0, 0.27, 0))
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), 0, sin(a) * 0.9)
		s.tuft(Vector3(0, 0.27, 0) + out * 0.46, Vector3(0, -1, 0) + out * 0.12, out * -0.25, 0.2 + 0.1 * float((i * 5) % 3), Vector2(0.105, 0.05), Color("d8360f"), Color("ffb234"), Vector3(cos(a), 0, sin(a)), 3, 6)
	s.paint(T.LIT)
	s.bone("body")
	# A short mantle, gold at its hem.
	var plum := Color("4a2040")
	_lathe(s, Vector3.ZERO, [[1.0, 0.1, plum], [0.95, 0.25, plum.lightened(0.06)], [0.87, 0.335, plum], [0.77, 0.385, plum.darkened(0.15)]], 20, 0.9)
	s.gloss(0.4)
	s.ring(Vector3(0, 0.77, 0), Vector3.UP, 0.385, 0.024, gold, gold.darkened(0.35), 22, 5, 0.9)
	s.gloss(0.0)
	# The mark of the volcano on its back.
	s.paint(T.GLOW)
	for k: Array in [[-0.09, 0.5, 0.0, 0.7], [0.09, 0.5, 0.0, 0.7], [0.0, 0.56, 0.0, 1.1]]:
		var at := Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.16), Vector3(k[0], k[1], -0.325 - (0.62 - float(k[1])) * 0.22))
		s.plate(T.leaf(0.2 * float(k[3]), 0.05 * float(k[3])), at.translated_local(Vector3(0, -0.1, 0)), 0.03, LAVA_HOT, LAVA, LAVA, 0.01)
	s.paint(T.LIT)
	# A stole of gold down the front with runes on it.
	var rows := []
	for i in 6:
		var t := float(i) / 5.0
		var y := lerpf(0.8, 0.27, t)
		var z := lerpf(0.3, 0.45, t * t) + 0.02
		rows.append([Vector3(-0.09, y, z - 0.015), Vector3(0, y, z + 0.012), Vector3(0.09, y, z - 0.015)])
	_cloth(s, rows, [Color("4a2038"), Color("3a1a34")], Vector3.BACK)
	s.paint(T.GLOW)
	for i in 2:
		var at := Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0, 0.44 - i * 0.12, 0.44 + i * 0.032))
		s.plate(PackedVector2Array([Vector2(0, 0.045), Vector2(0.035, 0), Vector2(0, -0.045), Vector2(-0.035, 0)]), at, 0.02, LAVA_HOT, LAVA, LAVA, 0.01)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.25, 0.86, 0.02)
		var wrist := Vector3(side * 0.55, 0.62, 0.22)
		s.bone("arm_" + tag, "body", sh)
		s.tube([sh + Vector3(-side * 0.06, 0.02, 0), sh.lerp(wrist, 0.4) + Vector3(0, 0.02, 0), wrist], [Vector2(0.1, 0.1), Vector2(0.115, 0.115), Vector2(0.17, 0.17)], [robe, robe, robe_low.lightened(0.08)], 14, Vector3.UP)
		s.gloss(0.4)
		var d := (wrist - sh).normalized()
		s.ring(wrist, d, 0.165, 0.024, gold, gold.darkened(0.35), 16, 6)
		s.gloss(0.0)
		s.paint(T.UNLIT)
		s.ball(wrist - d * 0.01, Vector3(0.155, 0.155, 0.02), Color("3a1028"), Color("3a1028"), 14, 4, Basis(d.cross(Vector3.UP).normalized(), d.cross(d.cross(Vector3.UP)).normalized(), d))
		s.paint(T.LIT)
		s.ball(wrist + d * 0.06, Vector3(0.095, 0.085, 0.095), Color("4a3444"), Color("2c1c2c"), 12, 8)
		if side > 0.0:
			# A flame dances over the open palm.
			_flame(s, wrist + d * 0.1 + Vector3(0, 0.08, 0.02), 0.2, Vector3.ZERO, 5)
		else:
			_magma_staff(s, wrist + d * 0.1)
	s.bone("head", "body", Vector3(0, 0.94, 0.02))
	var c := Vector3(0, 1.18, 0.05)
	var r := Vector3(0.43, 0.36, 0.39)
	s.ball(c, r, Color("4a3040"), Color("2c1a2c"), 20, 11)
	s.eyes("head", c, r, 25, 0, 0.14, Color("d8480c"), Color("ffd03a"))
	# A beard of ash, moustache and brows.
	var ash := Color("a89aa4")
	var pale := Color("cdc0c4")
	s.bone("sway_beard", "head", Vector3(0, 1.02, 0.3))
	for row in 2:
		for i in 7 - row:
			var a := (float(i) / float(6 - row) - 0.5) * (2.5 - row * 0.7)
			var out := Vector3(sin(a), 0, cos(a))
			s.tuft(Vector3(0, 1.03, 0.03 + row * 0.03) + out * Vector3(0.36, 0, 0.32), out * 0.25 + Vector3(0, -1, 0.05), Vector3(-sin(a) * 0.7, 0, 0.1), 0.45 - 0.1 * absf(a) - row * 0.08, Vector2(0.1, 0.075), ash.lerp(pale, row * 0.6), pale, Vector3.UP, 4, 5)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.02, -0.15, 0.375), Vector3(side, -0.12, 0.05), Vector3(0, -0.25, -0.35), 0.36, Vector2(0.07, 0.065), pale, ash.lightened(0.1), Vector3.UP, 4, 5)
	s.ball(c + Vector3(0, -0.095, 0.395), Vector3(0.065, 0.055, 0.055), Color("6a4454"), Color("4a3040"), 10, 7)
	# The hat is a volcano: a wide skirt of basalt, lava over the crater's lip.
	var hat := c + Vector3(0, 0.19, -0.05)
	var turn := Basis(Vector3.RIGHT, -0.24)
	var m := _mark(s)
	_lathe(s, hat, [[-0.02, 0.36, ROCK_LOW], [-0.03, 0.58, ROCK_LOW], [0.01, 0.6, ROCK], [0.06, 0.48, ROCK], [0.15, 0.37, ROCK], [0.28, 0.275, ROCK.lightened(0.06)], [0.42, 0.205, ROCK.lightened(0.1)], [0.52, 0.17, ROCK.lightened(0.16)], [0.52, 0.12, LAVA], [0.47, 0.0, LAVA]], 14, 0.96, turn)
	_facet(s, m, 0.014, 0.14)
	s.paint(T.GLOW)
	s.ring(hat + turn * Vector3(0, 0.1, 0), turn.y, 0.44, 0.032, LAVA_HOT, LAVA, 22, 6, 0.96)
	s.ball(hat + turn * Vector3(0, 0.51, 0), Vector3(0.16, 0.05, 0.155), LAVA_HOT, LAVA, 12, 6, turn)
	for i in 6:
		var a := TAU * (float(i) + 0.2) / 6.0
		var out := Vector3(cos(a), 0, sin(a))
		var far: float = [0.36, 0.2, 0.3, 0.18, 0.33, 0.24][i]
		var p0 := Vector3(0, 0.53, 0) + out * 0.13
		var p1 := Vector3(0, 0.42, 0) + out * 0.215
		var p2 := Vector3(0, 0.52 - far, 0) + out * (0.185 + (far - 0.1) * 0.62)
		s.limb([hat + turn * p0, hat + turn * p1, hat + turn * (p1.lerp(p2, 0.5) - out * 0.004), hat + turn * p2], [Vector2(0.032, 0.042), Vector2(0.028, 0.044), Vector2(0.026, 0.038), Vector2(0.034, 0.052)], [LAVA_HOT, Color("ff8a1e"), LAVA, LAVA], 6, turn * Vector3(-out.z, 0, out.x))
	s.bone("sway_plume", "head", hat + turn * Vector3(0, 0.5, 0))
	_flame(s, hat + turn * Vector3(0, 0.48, 0), 0.3, Vector3(0, 0, -0.14), 5)
	s.paint(T.LIT)


func _magma_staff(s: T, at: Vector3) -> void:
	var up := Vector3(-0.1, 1, 0.1).normalized()
	var wood := Color("4a3038")
	s.tube([at - up * 0.46, at - up * 0.2, at + up * 0.1, at + up * 0.42, at + up * 0.52], [Vector2(0.022, 0.022), Vector2(0.032, 0.032), Vector2(0.034, 0.034), Vector2(0.036, 0.036), Vector2(0.05, 0.05)], [wood.darkened(0.3), wood, wood.lightened(0.1), wood], 8)
	var o := at + up * 0.68
	for i in 4:
		var a := TAU * (float(i) + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tube([at + up * 0.46, o + out * 0.13 - up * 0.09, o + out * 0.155 + up * 0.03, o + out * 0.09 + up * 0.17], [Vector2(0.034, 0.034), Vector2(0.036, 0.036), Vector2(0.028, 0.028), Vector2(0.003, 0.003)], [ROCK_LOW, ROCK, ROCK, ROCK.lightened(0.1)], 6, Vector3(-out.z, 0, out.x))
	s.paint(T.GLOW)
	s.ball(o, Vector3.ONE * 0.12, Color("ff9a2a"), Color("c8280c"), 14, 9)
	s.paint(T.LIT)


func magma_dragon(s: T) -> void:
	s.rig = "fly"
	s.rim = Color("ff8a4a")
	s.rim_amount = 0.6
	var hide := Color("50303e")
	var hide_low := Color("2a1424")
	var glass := Color("4a4258")
	var glass_low := Color("1e1828")
	var horn := Color("4e3e48")
	var first := s.tris()
	s.limb([Vector3(0, 0.8, -0.72), Vector3(0, 0.92, -0.38), Vector3(0, 1.02, 0.02), Vector3(0, 1.1, 0.34)], [Vector2(0.38, 0.4), Vector2(0.55, 0.58), Vector2(0.58, 0.62), Vector2(0.44, 0.48)], [hide], 20)
	# The furnace in its breast, barred with obsidian.
	var fc := Vector3(0, 1.0, 0.1)
	var fr := Vector3(0.6, 0.6, 0.7)
	s.cling(first)
	s.paint(T.GLOW)
	s.patch(fc, fr, 0, -14, T.circle(0.5, 0.7, 18), Color("ffb030"), Color("d8360f"), 0.012, 5)
	s.paint(T.LIT)
	for i in 5:
		s.line_on(fc, fr, 0, 18 - i * 16, T.arc(0.56 - absf(float(i) - 1.8) * 0.05, 0.1), 0.02, glass_low.lightened(0.08))
	for k: Array in [[78, -8, 70], [-78, -8, 110], [112, -20, 60], [-112, -20, 120]]:
		_crack(s, fc, fr, k[0], k[1], 0.5, k[2], 0.022)
	s.cling()
	# Tail, armoured, ending in a molten boulder.
	var path := [Vector3(0, 0.82, -0.8), Vector3(0, 0.62, -1.15), Vector3(0.08, 0.5, -1.5), Vector3(0.24, 0.52, -1.82), Vector3(0.4, 0.7, -2.04), Vector3(0.46, 0.92, -2.12)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.37, 0.37), Vector2(0.29, 0.29), Vector2(0.22, 0.22), Vector2(0.16, 0.16), Vector2(0.11, 0.11), Vector2(0.08, 0.08)], [hide, hide, hide_low], 12)
	s.gloss(0.5)
	for i in 5:
		s.bone(["tail", "tail", "tail2", "tail2", "tail3"][i])
		var p: Vector3 = path[i]
		var w: float = [0.36, 0.28, 0.21, 0.155, 0.11][i]
		_rock(s, p + Vector3(0, w * 0.55, 0), Vector3(w * 0.8, w * 0.6, w * 0.85), glass, glass_low, Basis(Vector3.RIGHT, 0.4 - i * 0.1), 8, 4)
		s.spike(p + Vector3(0, w * 0.9, 0), Vector3(0, 1, -0.6), Vector3(0, 0, -0.2), w * 1.0, w * 0.34, glass, Color("ff8a2a"), 3, 5)
	s.bone("tail3")
	s.gloss(0.0)
	var mace := Vector3(0.47, 1.0, -2.14)
	s.paint(T.GLOW)
	s.ball(mace, Vector3.ONE * 0.19, LAVA_HOT, LAVA, 9, 5)
	s.paint(T.LIT)
	for i in 9:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / 9.0
		var a := float(i) * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		s.spike(mace + d * 0.12, d, Vector3.ZERO, 0.24, 0.1, ROCK_LOW, ROCK.lightened(0.15), 2, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.42, 0.74, -0.42)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.04, -0.06, 0), Vector3(0.25, 0.33, 0.32), hide, hide_low, 11, 6)
		s.limb([hip + Vector3(side * 0.07, -0.24, 0.06), hip + Vector3(side * 0.08, -0.46, -0.02)], [Vector2(0.17, 0.17), Vector2(0.13, 0.13)], [hide, hide_low], 10)
		s.ball(hip + Vector3(side * 0.08, -0.56, 0.08), Vector3(0.19, 0.12, 0.25), hide, hide_low, 12, 6)
		_talons(s, hip + Vector3(side * 0.08, -0.59, 0.28), 0.11, 0.15)
		var sh := Vector3(side * 0.44, 1.02, 0.3)
		s.bone("arm_" + tag, "body", sh)
		s.ball(sh + Vector3(side * 0.03, -0.04, 0), Vector3(0.23, 0.28, 0.25), hide, hide_low, 11, 6)
		s.limb([sh + Vector3(side * 0.08, -0.16, 0.04), sh + Vector3(side * 0.13, -0.4, 0.14), sh + Vector3(side * 0.12, -0.54, 0.26)], [Vector2(0.17, 0.17), Vector2(0.135, 0.135), Vector2(0.13, 0.13)], [hide, hide, hide_low], 10)
		s.ball(sh + Vector3(side * 0.12, -0.6, 0.32), Vector3(0.17, 0.12, 0.2), hide, hide_low, 12, 6)
		_talons(s, sh + Vector3(side * 0.12, -0.63, 0.47), 0.1, 0.15)
		s.gloss(0.55)
		_rock(s, sh + Vector3(side * 0.13, 0.1, 0.02), Vector3(0.23, 0.16, 0.25), glass, glass_low, Basis(Vector3.BACK, side * -0.6), 8, 4)
		_rock(s, sh + Vector3(side * 0.21, -0.12, 0.05), Vector3(0.13, 0.18, 0.2), glass, glass_low, Basis(Vector3.BACK, side * 0.1), 7, 4)
		s.spike(sh + Vector3(side * 0.2, 0.2, 0), Vector3(side, 0.8, -0.2), Vector3(0, 0.2, 0), 0.3, 0.09, glass, Color("ff8a2a"), 4, 6)
		_rock(s, sh + Vector3(side * 0.15, -0.36, 0.17), Vector3(0.14, 0.15, 0.13), glass, glass_low, Basis(), 7, 4)
		s.gloss(0.0)
		# Wings: black at the bone, burning at the hem.
		s.paint(T.GLOW)
		s.wing_skin(side, Vector3(side * 0.42, 1.36, -0.14), 1.7, 1.35, Color("4a1c2c"), Color("ff7a1e"), Color("2c2034"), "body", 5)
		s.paint(T.LIT, 0.5)
		var wrist := Vector3(side * (0.42 + 1.7 * 0.42), 1.36 + 1.35 * 0.62, -0.14 - 1.7 * 0.12)
		s.bone("wing2_" + tag)
		for k in 3:
			s.spike(wrist + Vector3(side * 0.02, 0, 0), Vector3(side * (0.9 - k * 0.7), 1.0, 0.25 - k * 0.2), Vector3.ZERO, 0.34 - 0.06 * absf(k - 1.0), 0.085, glass, Color("ff8a2a"), 3, 5)
		s.gloss(0.0)
	_back_volcano(s)
	_magma_head(s, hide, hide_low, glass, glass_low, horn)


func _talons(s: T, at: Vector3, spread: float, length: float) -> void:
	s.gloss(0.4)
	for k in 3:
		s.spike(at + Vector3((float(k) - 1.0) * spread, 0, -0.02 * absf(k - 1.0)), Vector3((float(k) - 1.0) * 0.25, -0.25, 1), Vector3(0, -0.25, 0), length, 0.05, Color("4a3a48"), Color("ffb45a"), 3, 6)
	s.gloss(0.0)


## The volcano on the dragon's back: crags, a boiling crater, rivers of lava, flying stones.
func _back_volcano(s: T) -> void:
	s.bone("body")
	var at := Vector3(0, 1.26, -0.42)
	var m := _mark(s)
	_lathe(s, at, [[0.0, 0.64, ROCK_LOW], [0.16, 0.57, ROCK_LOW.lerp(ROCK, 0.4)], [0.4, 0.46, ROCK], [0.68, 0.36, ROCK.lightened(0.05)], [0.96, 0.29, ROCK.lightened(0.1)], [1.16, 0.265, ROCK.lightened(0.18)], [1.15, 0.2, Color("8a2c20")], [1.06, 0.0, LAVA]], 14, 1.05)
	_facet(s, m, 0.03, 0.2)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		_rock(s, at + out * 0.56 + Vector3(0, 0.06 + 0.05 * float(i % 3), 0), Vector3(0.17, 0.2, 0.17), ROCK, ROCK_LOW, _along(out + Vector3(0, 1.2, 0)), 7, 4)
	s.paint(T.GLOW)
	s.ball(at + Vector3(0, 1.12, 0), Vector3(0.22, 0.06, 0.23), Color("ffd050"), LAVA, 14, 6)
	for i in 7:
		var a := TAU * (float(i) + 0.25) / 7.0
		var out := Vector3(cos(a), 0, sin(a) * 1.05)
		var low: float = [0.2, 0.5, 0.3, 0.55, 0.16, 0.44, 0.34][i]
		var pts := [[1.17, 0.24], [0.96, 0.31], [0.68, 0.38], [0.4, 0.48], [0.16, 0.6]]
		var line := [at + Vector3(0, 1.18, 0) + out * 0.22]
		for p: Array in pts:
			if float(p[0]) > low:
				line.append(at + Vector3(0, p[0], 0) + out * float(p[1]))
		s.limb(line, [Vector2(0.034, 0.06), Vector2(0.034, 0.06), Vector2(0.034, 0.055), Vector2(0.036, 0.06), Vector2(0.04, 0.07)], [LAVA_HOT, Color("ff9a26"), Color("f8701c"), LAVA], 6, Vector3(-out.z, 0, out.x).normalized())
	s.paint(T.LIT)
	s.bone("sway_plume", "body", at + Vector3(0, 1.1, 0))
	_flame(s, at + Vector3(0, 1.08, 0), 0.6, Vector3(0, 0, -0.12), 6)
	s.bone("spin_stones", "body", at + Vector3(0, 1.3, 0))
	for i in 4:
		var a := TAU * float(i) / 4.0
		var p := at + Vector3(cos(a) * 0.5, 1.4 + 0.14 * sin(float(i) * 2.2), sin(a) * 0.5)
		_rock(s, p, Vector3.ONE * (0.075 + 0.02 * float(i % 2)), ROCK.lightened(0.05), LAVA, _along(Vector3(cos(a), 0.5, 0.3)), 6, 4)


func _magma_head(s: T, hide: Color, hide_low: Color, glass: Color, glass_low: Color, horn: Color) -> void:
	s.bone("neck", "body", Vector3(0, 1.24, 0.42))
	s.tube([Vector3(0, 1.12, 0.26), Vector3(0, 1.36, 0.56), Vector3(0, 1.62, 0.78), Vector3(0, 1.74, 0.88)], [Vector2(0.42, 0.42), Vector2(0.34, 0.34), Vector2(0.29, 0.29), Vector2(0.27, 0.27)], [hide], 16)
	s.gloss(0.55)
	for i in 3:
		_rock(s, Vector3(0, 1.62 + i * 0.13, 0.4 + i * 0.12), Vector3(0.24 - i * 0.03, 0.09, 0.17), glass, glass_low, Basis(Vector3.RIGHT, -0.7), 8, 4)
	s.gloss(0.0)
	s.bone("head", "neck", Vector3(0, 1.7, 0.86))
	var hc := Vector3(0, 1.88, 0.98)
	var hr := Vector3(0.44, 0.37, 0.41)
	s.ball(hc, hr, hide.lightened(0.05), hide_low.lightened(0.06), 20, 12)
	var sc := Vector3(0, 1.75, 1.32)
	var sr := Vector3(0.3, 0.18, 0.33)
	s.ball(sc, sr, hide.lightened(0.1), hide, 16, 8)
	s.bone("jaw", "head", Vector3(0, 1.68, 1.1))
	s.ball(Vector3(0, 1.6, 1.27), Vector3(0.28, 0.12, 0.32), glass, glass_low, 12, 7)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.665, 1.3), Vector3(0.24, 0.06, 0.285), LAVA_HOT, LAVA, 14, 6)
	s.paint(T.LIT, 0.3)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			s.spike(Vector3(side * (0.2 - k * 0.07), 1.66, 1.42 + k * 0.1), Vector3(side * 0.2, 1, 0.1), Vector3.ZERO, 0.11, 0.035, Color("ead8c0"), Color.WHITE, 2, 6)
	# A beard of molten drips under the jaw.
	s.gloss(0.0)
	s.spike(Vector3(0, 1.52, 1.44), Vector3(0, -1, 0.35), Vector3(0, 0, 0.2), 0.24, 0.075, glass, Color("ff8a2a"), 3, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.GLOW)
		s.ball(sc + Vector3(side * 0.11, 0.1, 0.26), Vector3(0.036, 0.026, 0.024), LAVA_HOT, LAVA, 8, 5)
		s.paint(T.LIT, 0.3)
		s.spike(sc + Vector3(side * 0.19, -0.1, 0.2), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.16, 0.045, Color("ead8c0"), Color.WHITE, 3, 6)
		s.spike(sc + Vector3(side * 0.08, -0.12, 0.27), Vector3(0, -1, 0.1), Vector3.ZERO, 0.09, 0.03, Color("ead8c0"), Color.WHITE, 2, 6)
		# Ram's horns: back, round and forward again, their tips alight.
		var h0 := hc + Vector3(side * 0.26, 0.24, -0.1)
		s.gloss(0.35)
		s.tube([h0, h0 + Vector3(side * 0.14, 0.13, -0.17), h0 + Vector3(side * 0.34, 0.12, -0.26), h0 + Vector3(side * 0.51, -0.06, -0.16), h0 + Vector3(side * 0.52, -0.25, 0.06), h0 + Vector3(side * 0.45, -0.27, 0.3)], [Vector2(0.13, 0.13), Vector2(0.125, 0.125), Vector2(0.11, 0.11), Vector2(0.09, 0.09), Vector2(0.06, 0.06), Vector2(0.003, 0.003)], [glass_low.lightened(0.06), glass, horn, horn.lightened(0.06), Color("d8501a"), Color("ffc050")], 10, Vector3.BACK)
		s.gloss(0.55)
		for k in 3:
			s.spike(hc + Vector3(side * 0.39, 0.0 - k * 0.11, -0.05), Vector3(side, 0.1 - k * 0.35, -0.5), Vector3(0, 0.1, -0.2), 0.3 - k * 0.05, 0.075, glass, Color("ff8a2a"), 3, 6)
		_rock(s, hc + Vector3(side * 0.19, 0.27, 0.23), Vector3(0.17, 0.055, 0.12), glass, glass_low, Basis(Vector3.BACK, side * 0.35), 7, 4)
		s.gloss(0.0)
	s.eyes("head", hc, hr, 30, 3, 0.15, Color("d8480c"), Color("ffe03c"), "angry", hide_low)
	# Obsidian down the brow and the bridge of the nose.
	s.gloss(0.6)
	_rock(s, hc + Vector3(0, 0.27, 0.22), Vector3(0.13, 0.08, 0.22), glass, glass_low, Basis(Vector3.RIGHT, 0.55), 7, 4)
	_rock(s, sc + Vector3(0, 0.145, 0.02), Vector3(0.12, 0.05, 0.2), glass, glass_low, Basis(Vector3.RIGHT, 0.1), 7, 4)
	s.spike(sc + Vector3(0, 0.15, 0.18), Vector3(0, 1, 0.35), Vector3(0, 0, -0.35), 0.24, 0.075, glass, Color("ff8a2a"), 4, 6)
	s.spike(hc + Vector3(0, 0.32, 0.04), Vector3(0, 1, -0.3), Vector3(0, 0, -0.2), 0.36, 0.1, glass, Color("ff8a2a"), 4, 6)
	s.gloss(0.0)


# --- สุสาน ----------------------------------------------------------------------------------

## A skeleton's face on bone "head": round brainpan, cheekbones, teeth, a jaw that opens.
func _skull(s: T, c: Vector3, r: Vector3, top: Color, low: Color, fire: Color, core: Color, mood := "cute") -> void:
	s.ball(c, r, top, low.lerp(top, 0.35), 20, 11)
	var mc := c + Vector3(0, -r.y * 0.62, r.z * 0.3)
	var mr := Vector3(r.x * 0.66, r.y * 0.4, r.z * 0.72)
	s.ball(mc, mr, top, low.lerp(top, 0.4), 14, 7)
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * r.x * 0.62, -r.y * 0.38, r.z * 0.58), Vector3(r.x * 0.26, r.y * 0.17, r.z * 0.26), top.lightened(0.05), low.lerp(top, 0.5), 9, 5)
	_teeth(s, mc, mr, -14, 0.62, 6, 0.42, 0.1)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 4.5, -17, PackedVector2Array([Vector2(-side * 0.055, 0.0), Vector2(side * 0.01, 0.1), Vector2(side * 0.06, -0.02), Vector2(side * 0.01, -0.06)]), INK, INK, 0.012, 1)
	s.paint(T.LIT)
	_soul_eyes(s, "head", c, r, 27, 1, r.y * 0.36, Color("35203c"), fire, core, mood, low.lerp(top, 0.45), 0.94, 0.66)
	s.bone("jaw", "head", c + Vector3(0, -r.y * 0.72, r.z * 0.05))
	s.ball(mc + Vector3(0, -r.y * 0.36, -r.z * 0.02), Vector3(r.x * 0.54, r.y * 0.2, r.z * 0.62), top.lerp(low, 0.25), low, 14, 6)
	s.bone("head")


## Ribs, spine and pelvis on the current bone: `c` the middle of the chest.
func _ribs(s: T, c: Vector3, w: float, tall: float, top: Color, low: Color, dark: Color, count := 3) -> void:
	s.ball(c, Vector3(w * 0.84, tall * 0.56, w * 0.66), dark, dark.darkened(0.3), 10, 6)
	for i in count:
		var t := float(i) / float(count - 1)
		var y := c.y + tall * (0.34 - 0.66 * t)
		var wide := w * (1.0 - 0.18 * absf(t - 0.35) * 2.0)
		s.ring(Vector3(c.x, y, c.z), Vector3(0, 1, 0.16), wide * 0.92, tall * 0.115, top, low, 14, 5, 0.8)
	s.limb([c + Vector3(0, tall * 0.36, w * 0.72), c + Vector3(0, -tall * 0.24, w * 0.76)], [Vector2(w * 0.13, w * 0.1), Vector2(w * 0.1, w * 0.08)], [top.lightened(0.05), low.lerp(top, 0.5)], 6)


func bone_knight(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("bcd0ff")
	s.rim_amount = 0.45
	var steel := Color("5c6a94")
	var steel_low := Color("2e3560")
	var gold := Color("d8a03c")
	var teal := Color("2a9a9c")
	var teal_low := Color("17556e")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.16, 0.42, 0)
		s.bone("leg_" + tag, "body", hip)
		_bone(s, hip, hip + Vector3(side * 0.03, -0.2, 0), 0.062, BONE, BONE_LOW, Vector3.BACK, 1)
		s.gloss(0.5)
		_lathe(s, Vector3(side * 0.2, 0, 0.0), [[0.05, 0.11, steel_low], [0.12, 0.115, steel], [0.22, 0.13, steel.lightened(0.08)], [0.25, 0.145, gold], [0.27, 0.13, gold.darkened(0.3)], [0.21, 0.07, steel_low]], 10)
		s.ball(Vector3(side * 0.2, 0.07, 0.08), Vector3(0.12, 0.085, 0.19), steel, steel_low, 10, 6)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	s.ball(Vector3(0, 0.45, 0), Vector3(0.2, 0.1, 0.15), BONE, BONE_LOW, 12, 6)
	_bone(s, Vector3(0, 0.46, -0.03), Vector3(0, 0.72, -0.03), 0.07, BONE, BONE_LOW, Vector3.BACK, 0)
	_ribs(s, Vector3(0, 0.74, 0), 0.31, 0.38, BONE, BONE_LOW, Color("3a2c50"))
	# A belt with a torn tabard before and behind.
	for back: float in [1.0, -1.0]:
		var rows := []
		for i in 5:
			var t := float(i) / 4.0
			var row := []
			for j in 7:
				var u := float(j) / 3.0 - 1.0
				row.append(Vector3(u * (0.16 + 0.05 * t), 0.48 - t * (0.27 + (0.075 if j % 2 == 0 else -0.01)), back * (0.2 + 0.07 * t - 0.06 * u * u + 0.012 * sin(float(j) * 2.0))))
			rows.append(row)
		_cloth(s, rows, [teal.lightened(0.05), teal, teal, teal_low.lerp(teal, 0.4), teal_low], Vector3(0, 0, back))
	s.gloss(0.5)
	s.ring(Vector3(0, 0.48, 0), Vector3.UP, 0.215, 0.045, steel, steel_low, 16, 5, 0.88)
	s.ball(Vector3(0, 0.48, 0.22), Vector3(0.07, 0.065, 0.035), gold.lightened(0.15), gold.darkened(0.3), 10, 5)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 0.88, 0)
		var elbow := sh + Vector3(side * 0.13, -0.17, 0.0)
		var wrist := sh + Vector3(side * 0.17, -0.34, 0.16)
		s.bone("arm_" + tag, "chest", sh)
		_bone(s, sh, elbow, 0.055, BONE, BONE_LOW, Vector3.BACK, 2)
		_bone(s, elbow, wrist, 0.052, BONE, BONE_LOW, Vector3.RIGHT, 0)
		s.gloss(0.55)
		# Pauldrons in two plates, gold on the edge.
		s.ball(sh + Vector3(side * 0.05, 0.05, 0), Vector3(0.18, 0.14, 0.18), steel.lightened(0.12), steel_low, 11, 6)
		s.ring(sh + Vector3(side * 0.07, -0.0, 0), Vector3(side * 0.35, 1, 0), 0.17, 0.026, gold, gold.darkened(0.35), 14, 5)
		s.spike(sh + Vector3(side * 0.1, 0.14, 0), Vector3(side * 0.7, 1, 0), Vector3(0, 0.1, 0), 0.17, 0.05, gold.darkened(0.2), gold.lightened(0.3), 3, 6)
		s.tube([elbow.lerp(wrist, 0.25), elbow.lerp(wrist, 0.9)], [Vector2(0.085, 0.085), Vector2(0.1, 0.1)], [steel, steel_low.lightened(0.1)], 9, Vector3.RIGHT)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.03, 0.05), Vector3(0.09, 0.085, 0.095), BONE, BONE_LOW, 8, 5)
		for k in 3:
			s.ball(wrist + Vector3(side * 0.01 + (float(k) - 1.0) * 0.05, -0.02, 0.13), Vector3(0.03, 0.05, 0.035), BONE.lightened(0.04), BONE_LOW, 6, 4)
	s.bone("hand_r")
	_knight_sword(s, Vector3(-0.54, 0.51, 0.24), steel, gold)
	s.bone("hand_l")
	_knight_shield(s, Vector3(0.57, 0.52, 0.34), steel, steel_low, gold, teal, teal_low)
	s.bone("head", "chest", Vector3(0, 0.98, 0.02))
	var c := Vector3(0, 1.28, 0.05)
	var r := Vector3(0.41, 0.36, 0.38)
	_skull(s, c, r, BONE, BONE_LOW, Color("28c8e0"), Color("b0fff4"))
	# The helm: an open bowl of steel, a brow band, cheek guards, a teal plume.
	s.gloss(0.6)
	_shell(s, c + Vector3(0, 0.015, -0.015), r + Vector3(0.045, 0.05, 0.045), Basis(Vector3.RIGHT, -0.42), 8.0, 5, 0.0, steel.lightened(0.14), steel, steel_low, 0.03, 5)
	s.ring(c + Vector3(0, 0.07, -0.045), Basis(Vector3.RIGHT, -0.42) * Vector3.UP, 0.452, 0.034, gold.lightened(0.1), gold.darkened(0.35), 20, 5, 0.94)
	s.spike(c + Vector3(0, 0.23, 0.355), Vector3(0, -1, 0.35), Vector3(0, 0, -0.1), 0.15, 0.05, gold, gold.lightened(0.1), 3, 6)
	for side: float in [-1.0, 1.0]:
		var at := Transform3D(Basis(Vector3(-side * 0.25, 0, 1).normalized(), Vector3.UP, Vector3(side, 0, side * side * 0.25).normalized()), c + Vector3(side * 0.42, -0.24, 0.02))
		s.plate(PackedVector2Array([Vector2(-0.16, 0.24), Vector2(0.12, 0.24), Vector2(0.13, 0.06), Vector2(0.02, -0.1), Vector2(-0.12, 0.0)]), at, 0.05, steel, steel_low, gold, 0.015)
		s.ball(c + Vector3(side * 0.47, 0.03, 0.0), Vector3(0.03, 0.06, 0.06), gold.lightened(0.2), gold.darkened(0.3), 10, 6)
	s.gloss(0.0)
	s.bone("sway_plume", "head", c + Vector3(0, 0.4, -0.05))
	s.ball(c + Vector3(0, 0.42, -0.02), Vector3(0.05, 0.05, 0.07), gold, gold.darkened(0.3), 10, 6)
	for i in 6:
		var t := float(i) / 5.0
		s.tuft(c + Vector3(0, 0.41 - t * t * 0.1, 0.1 - t * 0.36), Vector3(0.05 * sin(float(i) * 3.0), 1.0 - t * 0.85, 0.05 - t * 0.9), Vector3(0, -0.35, -0.5), 0.38 + 0.12 * sin(PI * t), Vector2(0.09, 0.06), teal, Color("7ae0cc"), Vector3.RIGHT, 4, 5)


func _knight_sword(s: T, at: Vector3, steel: Color, gold: Color) -> void:
	var up := Vector3(-0.62, 0.74, 0.3).normalized()
	var z := Vector3(-0.1, 0.0, 1.0)
	z = (z - up * z.dot(up)).normalized()
	var b := Basis(up.cross(z).normalized(), up, z)
	s.tube([at - up * 0.12, at + up * 0.12], [Vector2(0.03, 0.03)], [Color("4a2a48")], 8, Vector3.RIGHT)
	s.gloss(0.6)
	s.ball(at - up * 0.14, Vector3.ONE * 0.045, gold.lightened(0.1), gold.darkened(0.3), 10, 6)
	s.limb([at + up * 0.13 - b.x * 0.15, at + up * 0.11, at + up * 0.13 + b.x * 0.15], [Vector2(0.032, 0.032), Vector2(0.045, 0.045), Vector2(0.032, 0.032)], [gold], 8, b.z)
	s.plate(PackedVector2Array([Vector2(-0.065, 0), Vector2(0.065, 0), Vector2(0.085, 0.48), Vector2(0.0, 0.66), Vector2(-0.085, 0.48)]), Transform3D(b, at + up * 0.13), 0.03, Color("b4c0de"), Color("8492bc"), steel, 0.02)
	s.gloss(0.0)


func _knight_shield(s: T, at: Vector3, steel: Color, steel_low: Color, gold: Color, teal: Color, teal_low: Color) -> void:
	var z := Vector3(0.05, 0.06, 1).normalized()
	var x := Vector3.UP.cross(z).normalized()
	var b := Basis(x, z.cross(x), z)
	var shape := PackedVector2Array()
	for p: Array in [[-0.24, 0.24], [-0.12, 0.27], [0.0, 0.3], [0.12, 0.27], [0.24, 0.24], [0.245, 0.05], [0.19, -0.12], [0.1, -0.25], [0.0, -0.34], [-0.1, -0.25], [-0.19, -0.12], [-0.245, 0.05]]:
		shape.append(Vector2(p[0], p[1]))
	s.gloss(0.5)
	s.plate(shape, Transform3D(b, at), 0.05, gold.lightened(0.1), gold.darkened(0.25), gold.darkened(0.35), 0.03)
	var small := PackedVector2Array()
	for p in shape:
		small.append(p * 0.84)
	s.plate(small, Transform3D(b, at + z * 0.022), 0.05, teal, teal_low, steel_low, 0.045)
	s.gloss(0.0)
	_little_skull(s, at + z * 0.085 + b.y * 0.03, 0.095, b)
	for side: float in [-1.0, 1.0]:
		s.limb([at + z * 0.06 + b * Vector3(-0.11 * side, -0.07, 0), at + z * 0.075 + b * Vector3(0, -0.12, 0), at + z * 0.055 + b * Vector3(0.11 * side, -0.175, 0)], [Vector2(0.02, 0.02)], [BONE], 5, z)


func blood_bat(s: T) -> void:
	s.rig = "fly"
	s.rim = Color("ffb0c4")
	s.rim_amount = 0.45
	var red := Color("cc3044")
	var red_low := Color("701838")
	var night := Color("3c2048")
	var c := Vector3(0, 0.62, 0)
	var r := Vector3(0.5, 0.47, 0.45)
	s.ball(c, r, red, red_low, 24, 14)
	# A heart-shaped face with its widow's peak.
	var heart := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		heart.append(Vector2(sin(a) * sin(a) * sin(a) * 0.95, (13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a)) * 0.056 - 0.03))
	s.patch(c, r, 0, -4, heart, Color("ecc0c0"), Color("d898ac"), 0.012, 5)
	s.eyes("body", c, r, 23, 5, 0.135, Color("8a1030"), Color("ff4a68"))
	s.cheeks(c, r, 38, -16, 0.1, Color("f0607e"))
	s.mouth(c, r + Vector3.ONE * 0.012, 0, -13, 0.2, 0.2, 0)
	s.gloss(0.3)
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, r, side * 7.5, -13.5)
		s.spike(at[0] - at[1] * 0.01, Vector3(0, -1, 0.12), Vector3.ZERO, 0.1, 0.03, Color("f4ecec"), Color.WHITE, 3, 7)
	s.gloss(0.0)
	s.ball(c + Vector3(0, -0.02, 0.455), Vector3(0.04, 0.028, 0.025), Color("8a2444"), Color("8a2444"), 9, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		# Short round ears.
		s.bone("ear_" + tag, "body", Vector3(side * 0.28, 1.0, 0))
		var up := Vector3(side * 0.5, 1, 0).normalized()
		var fwd := Vector3(side * 0.25, 0.0, 1).normalized()
		var at := Transform3D(Basis(up.cross(fwd).normalized(), up, up.cross(fwd).normalized().cross(up)), Vector3(side * 0.27, 0.9, 0.0))
		var ear := PackedVector2Array()
		var lobe := PackedVector2Array()
		for p: Array in [[-0.19, 0.0], [-0.21, 0.16], [-0.14, 0.33], [0.06, 0.5], [0.13, 0.32], [0.17, 0.16], [0.16, 0.0]]:
			ear.append(Vector2(float(p[0]) * side, p[1]))
			lobe.append(Vector2(float(p[0]) * side * 0.64, 0.05 + float(p[1]) * 0.76))
		s.plate(ear, at, 0.07, red, red_low, red_low, 0.03)
		s.plate(lobe, at.translated_local(Vector3(0, 0.0, 0.055)), 0.02, Color("f090a4"), Color("b84868"), Color("b84868"), 0.01)
		s.wing_skin(side, Vector3(side * 0.38, 0.72, -0.12), 0.86, 0.72, Color("8c2450"), night, night.darkened(0.2), "body", 4)
		s.bone("leg_" + tag, "body", Vector3(side * 0.16, 0.22, 0.04))
		s.ball(Vector3(side * 0.17, 0.16, 0.08), Vector3(0.09, 0.07, 0.12), night.lightened(0.08), night, 12, 7)
	# The count's cape, black without and wine within, and a bow with a ruby.
	s.bone("sway_cape", "body", Vector3(0, 0.5, -0.36))
	var outer := []
	var inner := []
	for i in 6:
		var t := float(i) / 5.0
		var ro := []
		var ri := []
		for j in 21:
			var u := float(j) / 20.0
			var a := deg_to_rad(lerpf(92.0, 268.0, u))
			var dip := absf(sin(u * PI * 5.0))
			var rad := lerpf(0.47, 0.74, t) + 0.035 * t * cos(u * TAU * 5.0)
			var p := Vector3(sin(a) * rad, lerpf(0.5, 0.0, t) - 0.13 * t * t * (1.0 - dip) + 0.1 * t * absf(u - 0.5), cos(a) * rad * 0.94)
			ro.append(p)
			ri.append(p - Vector3(sin(a), 0, cos(a)) * 0.014)
		outer.append(ro)
		inner.append(ri)
	_cloth(s, outer, [night.lightened(0.1), night.lightened(0.05), night, night, night.darkened(0.1), night.darkened(0.2)], Vector3(0, 0.3, -1))
	_cloth(s, inner, [Color("4a1030"), Color("641438"), Color("80203f")], Vector3(0, -0.3, 1))
	s.bone("body")
	var bow := Vector3(0, 0.27, 0.36)
	for side: float in [-1.0, 1.0]:
		s.tuft(bow, Vector3(side, 0.12, -0.12), Vector3(0, -0.05, -0.12), 0.23, Vector2(0.09, 0.05), night, night.lightened(0.12), Vector3.BACK, 4, 7)
	s.gloss(0.7)
	s.ball(bow + Vector3(0, 0, 0.03), Vector3(0.06, 0.065, 0.045), Color("ff6a80"), Color("b81434"), 12, 8)
	s.gloss(0.0)


## A sheet hanging from its crown: keys [height, radius, colour, dx, dz] turned with `folds`
## that deepen toward a scalloped hem.
func _sheet(s: T, at: Vector3, keys: Array, folds: int, depth: float, hem: float, deep := 0.94) -> void:
	var n := folds * 5
	var rows := []
	var tones := []
	for i in keys.size():
		var k: Array = keys[i]
		var t := pow(float(i) / float(keys.size() - 1), 1.7)
		var row := []
		for j in n + 1:
			var a := TAU * float(j % n) / float(n)
			var w := cos(a * float(folds))
			var rad := float(k[1]) * (1.0 + depth * t * w)
			row.append(at + Vector3(sin(a) * rad + float(k[3]), float(k[0]) + hem * t * t * (w * 0.5 + 0.35 * sin(a * 2.0 + 0.6)), cos(a) * rad * deep + float(k[4])))
		rows.append(row)
		tones.append(k[2])
	var base := s.verts.size()
	var last := rows.size() - 1
	for i in rows.size():
		for j in n + 1:
			var tu: Vector3 = rows[i][(j + 1) % n] - rows[i][(j - 1 + n) % n]
			var tv: Vector3 = rows[mini(i + 1, last)][j] - rows[maxi(i - 1, 0)][j]
			var nn := tu.cross(tv).normalized()
			var out: Vector3 = rows[i][j] - (at + Vector3(keys[i][3], float(keys[i][0]) - 0.1, keys[i][4]))
			s.verts.append(rows[i][j])
			s.norms.append(Vector3.UP if i == 0 else (nn if nn.dot(out) >= 0.0 else -nn))
			s.cols.append(tones[i])
	for i in last:
		for j in n:
			var p := base + i * (n + 1) + j
			s.idx.append_array([p, p + n + 1, p + 1, p + 1, p + n + 1, p + n + 2])


func grave_ghost(s: T) -> void:
	s.rig = "float"
	s.rim = Color("d8e4ff")
	s.rim_amount = 0.5
	var top := Color("b4c0e0")
	var mid := Color("96a2d4")
	var low := Color("5a5ca8")
	var c := Vector3(0, 1.0, 0)
	var r := Vector3(0.46, 0.43, 0.43)
	var first := s.tris()
	var keys := []
	for k: Array in [[1.43, 0.004, 0.0, 0, 0], [1.42, 0.1, 0.0, 0, 0], [1.37, 0.22, 0.0, 0, 0], [1.27, 0.345, 0.03, 0, 0], [1.13, 0.43, 0.08, 0, 0], [0.96, 0.46, 0.16, 0, 0], [0.78, 0.45, 0.28, 0, 0], [0.6, 0.45, 0.42, 0, -0.01], [0.42, 0.47, 0.6, 0.01, -0.03], [0.26, 0.5, 0.8, 0.02, -0.06], [0.14, 0.53, 1.0, 0.03, -0.09]]:
		var t := float(k[2])
		keys.append([k[0], k[1], top.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(low, t * 2.0 - 1.0), k[3], k[4]])
	_sheet(s, Vector3.ZERO, keys, 8, 0.15, 0.2)
	# (Inside it is night.)
	s.paint(T.UNLIT)
	_lathe(s, Vector3(0, 0, -0.03), [[0.62, 0.3, Color("30285c")], [0.36, 0.32, Color("30285c")], [0.24, 0.0, Color("241c48")]], 16)
	s.paint(T.LIT)
	s.cling(first)
	s.eyes("body", c, r, 24, 2, 0.15, Color("1e1840"), Color("4a4ac0"), "cute", INK, 0.78)
	s.cheeks(c, r, 41, -16, 0.11, Color("e09ac8"))
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -17, T.circle(0.075, 0.105, 14), Color("2a1c4c"), Color("5a3470"), 0.012, 2)
	s.paint(T.LIT)
	# Mended with a patch, torn elsewhere.
	s.patch(c, r, -52, 26, PackedVector2Array([Vector2(-0.17, -0.15), Vector2(0.15, -0.18), Vector2(0.18, 0.14), Vector2(-0.14, 0.17)]), Color("8a6ab8"), Color("6a4a9c"), 0.014, 3)
	for k: Array in [[-0.17, 0.0, 0], [0.17, 0.0, 0], [0.0, 0.16, 1], [0.0, -0.17, 1]]:
		for q: float in [-0.08, 0.06]:
			var p := Vector2(k[0], k[1]) + (Vector2(q, 0) if int(k[2]) == 1 else Vector2(0, q))
			var d := Vector2(0, 0.045) if int(k[2]) == 1 else Vector2(0.045, 0)
			s.line_on(c, r, -52, 26, PackedVector2Array([p - d, p, p + d]), 0.011, Color("3a2a66"))
	s.patch(c, r, 160, 6, PackedVector2Array([Vector2(-0.22, -0.2), Vector2(0.24, -0.23), Vector2(0.2, 0.22), Vector2(-0.21, 0.2)]), Color("6a8ac8"), Color("4a68ac"), 0.014, 3)
	s.cling()
	# A grave candle melting on its crown.
	s.bone("sway_candle", "body", Vector3(0, 1.4, 0))
	var wax := Color("d8c4a4")
	var wax_low := Color("b08a70")
	_lathe(s, Vector3(0, 1.36, 0), [[0.0, 0.19, wax_low], [0.045, 0.17, wax], [0.075, 0.11, wax], [0.12, 0.09, wax], [0.32, 0.08, wax.lightened(0.1)], [0.345, 0.06, wax.lightened(0.2)], [0.33, 0.0, wax_low]], 14)
	for i in 5:
		var a := TAU * (float(i) + 0.3) / 5.0
		var out := Vector3(cos(a), 0, sin(a))
		var drop := 0.09 + 0.05 * float((i * 2) % 3)
		s.limb([Vector3(0, 1.69, 0) + out * 0.07, Vector3(0, 1.69 - drop, 0) + out * 0.09], [Vector2(0.022, 0.022), Vector2(0.03, 0.03)], [wax.lightened(0.15), wax], 7)
		s.limb([Vector3(0, 1.41, 0) + out * 0.13, Vector3(0, 1.36, 0) + out * 0.2, Vector3(0, 1.36 - drop, 0) + out * (0.235 + drop * 0.55)], [Vector2(0.03, 0.03), Vector2(0.034, 0.034), Vector2(0.044, 0.04)], [wax, wax, wax_low.lerp(wax, 0.5)], 7, Vector3(-out.z, 0, out.x))
	s.paint(T.GLOW)
	s.tuft(Vector3(0, 1.68, 0), Vector3.UP, Vector3(0.05, 0, 0), 0.3, Vector2(0.075, 0.075), Color("4a7aff"), Color("c8f4ff"), Vector3.RIGHT, 6, 8)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.4, 0.8, 0.08)
		var h := sh + Vector3(side * 0.2, -0.1, 0.2)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh + Vector3(-side * 0.08, 0, -0.03), sh.lerp(h, 0.5) + Vector3(0, 0.02, 0), h], [Vector2(0.13, 0.13), Vector2(0.115, 0.115), Vector2(0.1, 0.1)], [mid, mid.lerp(top, 0.5), top], 12, Vector3.UP)
		for k in 3:
			s.tuft(sh.lerp(h, 0.45) + Vector3(side * 0.02, -0.05, (float(k) - 1.0) * 0.08), Vector3(side * 0.1, -1, 0), Vector3(0, 0, -0.1), 0.2, Vector2(0.06, 0.05), mid, low, Vector3.BACK, 3, 6)
		if side < 0.0:
			_grave_lantern(s, h + Vector3(-0.02, -0.06, 0.05), "arm_r")


func _grave_lantern(s: T, at: Vector3, parent: String) -> void:
	var iron := Color("4a3c5c")
	var iron_low := Color("2a2040")
	s.bone("sway_lamp", parent, at)
	s.ring(at + Vector3(0, -0.03, 0), Vector3.BACK, 0.07, 0.016, iron, iron_low, 14, 5)
	var b := at + Vector3(0, -0.36, 0)
	s.gloss(0.4)
	_lathe(s, b, [[-0.03, 0.09, iron_low], [0.0, 0.135, iron], [0.035, 0.13, iron], [0.04, 0.1, iron_low]], 6)
	_lathe(s, b, [[0.2, 0.1, iron_low], [0.205, 0.155, iron], [0.225, 0.15, iron.lightened(0.1)], [0.29, 0.05, iron], [0.31, 0.03, iron]], 6)
	for i in 6:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), 0, sin(a)) * 0.115
		s.tube([b + out + Vector3(0, 0.02, 0), b + out + Vector3(0, 0.21, 0)], [Vector2(0.013, 0.013)], [iron], 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(b + Vector3(0, 0.12, 0), Vector3(0.09, 0.095, 0.09), Color("ffe68a"), Color("ff9a30"), 10, 7)
	s.paint(T.LIT)


func ghoul_hound(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("c8ffd8")
	s.rim_amount = 0.4
	var fur := Color("7cab8e")
	var shade := Color("436c70")
	var plum := Color("8a5aa8")
	var plum_low := Color("5a3a80")
	var pale := Color("b4c4b0")
	var bc := Vector3(0, 0.5, -0.14)
	var br := Vector3(0.27, 0.25, 0.4)
	s.ball(bc, br, fur, shade, 18, 11)
	# A window on its ribs, a patch on its rump, stitches along the back.
	s.patch(bc, br, -82, -2, T.circle(0.42, 0.44, 16), Color("3a2448"), Color("2a1838"), 0.012, 4)
	for i in 3:
		s.line_on(bc, br, -82, -2, PackedVector2Array([Vector2(-0.24 + i * 0.24, 0.33), Vector2(-0.2 + i * 0.24, 0.0), Vector2(-0.26 + i * 0.24, -0.33)]), 0.034, BONE)
	s.patch(bc, br, 112, 14, PackedVector2Array([Vector2(-0.4, -0.38), Vector2(0.36, -0.42), Vector2(0.42, 0.36), Vector2(-0.34, 0.42)]), plum, plum_low, 0.012, 4)
	_stitches(s, bc, br, 112, 14, PackedVector2Array([Vector2(0.38, -0.4), Vector2(0.42, 0.36), Vector2(-0.34, 0.42), Vector2(-0.4, -0.38)]), 0.013)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		for front: float in [1.0, -1.0]:
			var hip := Vector3(side * 0.15, 0.42, 0.13 if front > 0.0 else -0.4)
			var joint := "leg_%s%s" % ["f" if front > 0.0 else "b", tag]
			s.bone(joint, "body", hip)
			var tone := plum if side > 0.0 and front > 0.0 else fur
			var dark := plum_low if side > 0.0 and front > 0.0 else shade
			if front < 0.0:
				s.ball(hip + Vector3(side * 0.03, -0.04, 0.02), Vector3(0.12, 0.17, 0.17), fur, shade, 12, 8)
			s.limb([hip, hip + Vector3(side * 0.02, -0.2, 0.0), hip + Vector3(side * 0.02, -0.33, 0.02)], [Vector2(0.1, 0.1), Vector2(0.08, 0.08), Vector2(0.08, 0.08)], [tone, tone, dark], 11)
			s.ball(hip + Vector3(side * 0.02, -0.355, 0.05), Vector3(0.095, 0.065, 0.125), pale if tone == fur else tone, dark, 12, 7)
			for k in 3:
				s.spike(hip + Vector3(side * 0.02 + (float(k) - 1.0) * 0.05, -0.37, 0.15), Vector3((float(k) - 1.0) * 0.2, -0.2, 1), Vector3(0, -0.2, 0), 0.055, 0.018, Color("e4dcc8"), Color.WHITE, 2, 5)
			if tone == plum:
				s.ring(hip + Vector3(side * 0.02, -0.2, 0.0), Vector3.UP, 0.083, 0.011, INK, INK, 12, 4)
	# The tail lost its fur at the end.
	var path := [Vector3(0, 0.56, -0.48), Vector3(0, 0.66, -0.66), Vector3(0.03, 0.86, -0.76), Vector3(0.09, 1.04, -0.74)]
	s.flex(["tail", "tail2"], "body", path, [Vector2(0.075, 0.075), Vector2(0.072, 0.072), Vector2(0.075, 0.075), Vector2(0.085, 0.085)], [fur, fur, shade.lerp(fur, 0.4), shade], 10)
	s.bone("tail2")
	for i in 7:
		var a := TAU * float(i) / 7.0
		s.tuft(Vector3(0.09, 1.02, -0.74) + Vector3(cos(a), 0, sin(a)) * 0.06, Vector3(0.25 + cos(a) * 0.5, 1, 0.1 + sin(a) * 0.5), Vector3.ZERO, 0.12, Vector2(0.035, 0.03), shade, fur, Vector3.RIGHT, 3, 5)
	for i in 3:
		var p := Vector3(0.12 + i * 0.035, 1.12 + i * 0.075, -0.72 + i * 0.03)
		s.ball(p, Vector3(0.052 - i * 0.008, 0.042, 0.052 - i * 0.008), BONE, BONE_LOW, 9, 6, Basis(Vector3.BACK, -0.35))
	s.spike(Vector3(0.21, 1.31, -0.64), Vector3(0.35, 1, 0.25), Vector3.ZERO, 0.11, 0.035, BONE, BONE.lightened(0.2), 3, 6)
	# Collar with a skull for a tag.
	s.bone("body")
	s.ring(Vector3(0, 0.63, 0.09), Vector3(0, 1, 0.7), 0.21, 0.036, Color("a8324c"), Color("5c1834"), 20, 6)
	_little_skull(s, Vector3(0, 0.47, 0.29), 0.06)
	s.bone("head", "body", Vector3(0, 0.68, 0.18))
	var c := Vector3(0, 0.93, 0.27)
	var r := Vector3(0.43, 0.35, 0.36)
	s.ball(c, r, fur.lightened(0.05), shade.lerp(fur, 0.35), 22, 12)
	# The patchwork face: a plum eye patch, a pale muzzle, a seam over the brow.
	var pp := T.circle(0.42, 0.46, 18)
	s.patch(c, r, 30, 12, pp, plum, plum_low.lerp(plum, 0.4), 0.01, 4)
	_stitches(s, c, r, 30, 12, PackedVector2Array([Vector2(-0.36, -0.22), Vector2(-0.42, 0.05), Vector2(-0.33, 0.3), Vector2(-0.1, 0.45), Vector2(0.15, 0.42)]), 0.014)
	for i in 3:
		s.patch(c, r, -46 - i * 4, 40 - i * 17, PackedVector2Array([Vector2(-0.2, 0.06), Vector2(0.12, 0.03), Vector2(0.12, -0.03), Vector2(-0.2, -0.06)]), shade, shade, 0.008, 1)
	var mz := Vector3(0, 0.83, 0.55)
	var mr := Vector3(0.18, 0.115, 0.115)
	s.ball(mz, mr, pale, shade.lerp(pale, 0.6), 18, 10)
	s.ball(mz + Vector3(0, 0.075, 0.085), Vector3(0.05, 0.034, 0.035), Color("e87a94"), Color("a83a64"), 10, 6)
	s.mouth(mz, mr, 0, -6, 0.52, 0.6, 2, Color("3a1438"), Color("a8d85a"))
	for side: float in [-1.0, 1.0]:
		for k in 2:
			s.spike(mz + Vector3(side * 0.13, 0.01 - k * 0.05, 0.05), Vector3(side, 0.12 - k * 0.3, 0.1), Vector3(0, -0.1, 0), 0.24, 0.009, INK, INK, 3, 4)
		# Cheek fur.
		for k in 3:
			s.tuft(c + Vector3(side * 0.37, -0.08 - k * 0.07, -0.02), Vector3(side, -0.25 - k * 0.3, -0.1), Vector3(0, 0.1, -0.1), 0.18 - k * 0.02, Vector2(0.06, 0.05), fur, shade.lerp(fur, 0.5), Vector3.BACK, 3, 6)
	# One eye burns yellow, the other, larger, green.
	s.bone("eyes", "head", s._on(c, r, 0.0, 4, Vector2.ZERO, 0.0)[0])
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(c, r, side * 28, 4)
		var size := 0.135 if side < 0.0 else 0.115
		if side < 0.0:
			s.eye(at[0] - at[1] * 0.012, at[1], Vector3.UP, size, Color("3a7a1c"), Color("c8f43c"), Color("1a1220"), 0.86)
		else:
			s.eye(at[0] - at[1] * 0.006, at[1], Vector3.UP, size, Color("c0641c"), Color("ffe050"), Color("1a1220"), 0.9)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", Vector3(side * 0.25, 1.2, 0.22))
		var up := Vector3(side * 0.38, 1, -0.05).normalized()
		var fwd := Vector3(side * 0.3, 0, 1).normalized()
		var x := up.cross(fwd).normalized()
		var at := Transform3D(Basis(x, up, x.cross(up)), Vector3(side * 0.25, 1.14, 0.22))
		var ear := PackedVector2Array([Vector2(-0.16, 0), Vector2(-0.13, 0.17), Vector2(0.0, 0.36), Vector2(0.13, 0.17), Vector2(0.16, 0)])
		var in_ear := PackedVector2Array([Vector2(-0.1, 0.03), Vector2(-0.08, 0.15), Vector2(0.0, 0.27), Vector2(0.08, 0.15), Vector2(0.1, 0.03)])
		if side < 0.0:
			# Something once bit this one.
			ear = PackedVector2Array([Vector2(-0.16, 0), Vector2(-0.145, 0.1), Vector2(-0.07, 0.14), Vector2(-0.105, 0.21), Vector2(-0.03, 0.24), Vector2(0.0, 0.36), Vector2(0.13, 0.17), Vector2(0.16, 0)])
			in_ear = PackedVector2Array([Vector2(-0.09, 0.03), Vector2(-0.03, 0.13), Vector2(0.02, 0.26), Vector2(0.08, 0.15), Vector2(0.1, 0.03)])
		s.plate(ear, at, 0.06, fur if side < 0.0 else plum, shade if side < 0.0 else plum_low, shade if side < 0.0 else plum_low, 0.0)
		s.plate(in_ear, at.translated_local(Vector3(0, 0, 0.032)), 0.01, Color("d87a9c"), Color("9c4474"), Color("9c4474"), 0.0)
	s.bone("sway_tuft", "head", Vector3(0, 1.26, 0.25))
	for i in 5:
		var t := float(i) / 4.0
		s.tuft(Vector3(0.02, 1.25 - t * 0.02, 0.36 - t * 0.3), Vector3(sin(float(i) * 2.2) * 0.35, 1, 0.1 - t * 0.5), Vector3(0, -0.1, -0.3), 0.19, Vector2(0.05, 0.05), shade, fur.lightened(0.1), Vector3.RIGHT, 4, 6)


## Black stitches across a line on an ellipsoid.
func _stitches(s: T, c: Vector3, r: Vector3, yaw: float, pitch: float, line: PackedVector2Array, width: float) -> void:
	s.line_on(c, r, yaw, pitch, line, width * 0.7, INK, false)
	for i in line.size() - 1:
		var d := line[i + 1] - line[i]
		var q := d.orthogonal().normalized() * 0.075
		var steps := maxi(int(d.length() / 0.2), 1)
		for k in steps:
			var p := line[i] + d * (float(k) + 0.5) / float(steps)
			s.line_on(c, r, yaw, pitch, PackedVector2Array([p - q, p, p + q]), width, INK)


func grave_witch(s: T) -> void:
	s.rig = "float"
	s.rim = Color("e0c0ff")
	s.rim_amount = 0.45
	var dress := Color("6c3c9c")
	var dress_low := Color("381c5c")
	var skin := Color("d0c0cc")
	var skin_low := Color("a08ab0")
	var hair := Color("6cc4a0")
	var hair_low := Color("2c7c80")
	var gold := Color("e0a838")
	# The broom she rides.
	var wood := Color("8a5a3c")
	s.tube([Vector3(0, 0.44, -0.62), Vector3(0, 0.46, -0.1), Vector3(0, 0.49, 0.4), Vector3(0, 0.54, 0.85), Vector3(0, 0.57, 1.02)], [Vector2(0.04, 0.04), Vector2(0.042, 0.042), Vector2(0.04, 0.04), Vector2(0.036, 0.036), Vector2(0.04, 0.04)], [wood.darkened(0.2), wood, wood.lightened(0.1)], 9)
	s.ball(Vector3(0, 0.575, 1.03), Vector3.ONE * 0.05, wood.lightened(0.1), wood, 9, 6)
	s.bone("tail", "body", Vector3(0, 0.44, -0.6))
	var straw := Color("d8a850")
	var straw_low := Color("8a5a34")
	for ring in 2:
		for i in 7:
			var a := TAU * (float(i) + 0.5 * ring) / 7.0
			var out := Vector3(cos(a), sin(a), 0)
			s.tuft(Vector3(0, 0.44, -0.56) + out * (0.05 - ring * 0.02), out * (0.42 - ring * 0.2) + Vector3(0, 0, -1), -out * 0.3 + Vector3(0, 0.05, 0), 0.5 + 0.06 * sin(float(i) * 2.6), Vector2(0.075, 0.075), straw_low, straw, Vector3.RIGHT, 4, 4)
	s.ring(Vector3(0, 0.44, -0.6), Vector3.BACK, 0.075, 0.03, Color("a83a7c"), Color("5a1c54"), 12, 5)
	s.ring(Vector3(0, 0.44, -0.67), Vector3.BACK, 0.1, 0.028, Color("a83a7c"), Color("5a1c54"), 12, 5)
	# Legs in striped stockings.
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.13, 0.5, 0.08)
		s.bone("leg_" + tag, "body", hip)
		var line := [hip, hip + Vector3(side * 0.07, -0.03, 0.18), hip + Vector3(side * 0.09, -0.13, 0.24), hip + Vector3(side * 0.09, -0.2, 0.22), hip + Vector3(side * 0.09, -0.27, 0.2), hip + Vector3(side * 0.09, -0.34, 0.18)]
		for i in 5:
			var tone := Color("cc5a9c") if i % 2 == 0 else Color("d8c4d8")
			s.tube([line[i], line[i + 1]], [Vector2(0.066, 0.066), Vector2(0.066, 0.066)], [tone, tone.darkened(0.08)], 7)
		s.ball(line[1], Vector3.ONE * 0.068, Color("d8c4d8"), Color("d8c4d8"), 7, 4)
		s.ball(line[2], Vector3.ONE * 0.067, Color("cc5a9c"), Color("cc5a9c"), 7, 4)
		var f: Vector3 = line[5]
		s.ring(f + Vector3(0, 0.01, 0), Vector3.UP, 0.075, 0.03, dress, dress_low, 12, 6)
		s.limb([f + Vector3(0, -0.04, -0.01), f + Vector3(0, -0.07, 0.08), f + Vector3(0, -0.05, 0.19), f + Vector3(0, 0.03, 0.26)], [Vector2(0.075, 0.075), Vector2(0.07, 0.07), Vector2(0.045, 0.045), Vector2(0.015, 0.015)], [dress_low.lightened(0.1), dress_low, dress_low, gold], 9)
	s.bone("body")
	# Her dress over the broomstick, a ragged hem.
	var keys := []
	for k: Array in [[0.96, 0.12, 0.0], [0.92, 0.19, 0.0], [0.82, 0.215, 0.1], [0.7, 0.2, 0.2], [0.62, 0.25, 0.35], [0.52, 0.34, 0.6], [0.43, 0.4, 0.85], [0.37, 0.43, 1.0]]:
		keys.append([k[0], k[1], dress.lerp(dress_low, k[2]), 0.0, 0.0])
	_sheet(s, Vector3.ZERO, keys, 7, 0.14, 0.12, 0.92)
	s.ring(Vector3(0, 0.7, 0), Vector3.UP, 0.2, 0.03, Color("a83a7c"), Color("5a1c54"), 16, 5)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.7, 0.215), Vector3.BACK, 0.045, 0.014, gold.lightened(0.15), gold.darkened(0.2), 12, 5)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.18, 0.87, 0.02)
		var wrist := Vector3(-0.36, 0.6, 0.27) if side < 0.0 else Vector3(0.5, 0.74, 0.22)
		s.bone("arm_" + tag, "body", sh)
		var mid := sh.lerp(wrist, 0.5) + Vector3(side * 0.08, -0.03, 0)
		s.tube([sh + Vector3(-side * 0.04, 0.0, 0), mid, wrist], [Vector2(0.08, 0.08), Vector2(0.085, 0.085), Vector2(0.13, 0.13)], [dress, dress, dress_low.lightened(0.05)], 12, Vector3.UP)
		s.ball(wrist + (wrist - mid).normalized() * 0.03, Vector3(0.068, 0.066, 0.07), skin, skin_low, 10, 7)
		if side > 0.0:
			# A skull full of witch-fire above her palm.
			s.bone("sway_orb", "arm_l", wrist + Vector3(0.02, 0.1, 0.06))
			var o := wrist + Vector3(0.05, 0.2, 0.06)
			s.paint(T.GLOW)
			for i in 6:
				var a := TAU * float(i) / 6.0
				s.tuft(o + Vector3(cos(a) * 0.06, 0.03, sin(a) * 0.06 - 0.05), Vector3(cos(a) * 0.5, 0.9, sin(a) * 0.4 - 0.25), Vector3(-cos(a) * 0.45, 0.3, 0), 0.2 + 0.05 * float(i % 2), Vector2(0.045, 0.045), Color("22b070"), Color("c0ff70"), Vector3.RIGHT, 4, 6)
			s.paint(T.LIT)
			_little_skull(s, o, 0.115, Basis(Vector3.UP, 0.3), Color("a0ff60"))
	s.bone("head", "body", Vector3(0, 0.95, 0.0))
	var c := Vector3(0, 1.2, 0.03)
	var r := Vector3(0.36, 0.32, 0.33)
	# Hair behind.
	s.bone("sway_hair", "head", Vector3(0, 1.3, -0.12))
	s.ball(Vector3(0, 1.18, -0.08), Vector3(0.4, 0.36, 0.32), hair, hair_low, 14, 8)
	for i in 9:
		var a := deg_to_rad(lerpf(88.0, 272.0, float(i) / 8.0))
		var out := Vector3(sin(a), 0, cos(a))
		s.tuft(Vector3(0, 1.08, -0.08) + out * Vector3(0.32, 0, 0.25), out * 0.3 + Vector3(0, -1, 0), out * 0.35, 0.44 + 0.06 * float(i % 2), Vector2(0.11, 0.085), hair, hair_low, Vector3(out.z, 0, -out.x), 4, 5)
	s.bone("head")
	s.ball(c, r, skin, skin_low, 20, 12)
	s.eyes("head", c, r, 25, -1, 0.125, Color("2c6a30"), Color("a4f048"), "cute", INK, 0.86)
	s.cheeks(c, r, 43, -19, 0.12, Color("d878a8"))
	s.line_on(c, r, 0, -22, T.arc(0.15, 0.11), 0.013, Color("5a2050"))
	s.ball(c + Vector3(0, -0.06, 0.33), Vector3(0.028, 0.024, 0.025), skin.lightened(0.05), skin_low, 8, 5)
	s.paint(T.UNLIT)
	s.patch(c, r, 7, -24, PackedVector2Array([Vector2(-0.03, 0.02), Vector2(0.03, 0.03), Vector2(0.0, -0.06)]), Color.WHITE, Color.WHITE, 0.012, 1)
	s.paint(T.LIT)
	# A fringe and two long locks before the ears.
	for i in 6:
		var a := deg_to_rad(-50.0 + 20.0 * float(i))
		var out := Vector3(sin(a), 0, cos(a))
		s.tuft(c + Vector3(0, 0.25, 0) + out * Vector3(0.24, 0, 0.23), out * 0.75 + Vector3(-0.12, -0.75, 0), Vector3(0, -0.3, -0.15) - out * 0.35, 0.19 + (0.05 if i in [0, 5] else 0.0), Vector2(0.075, 0.045), hair, hair.lightened(0.08), out, 4, 5)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_lock_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.33, 0.1, 0.06))
		s.tuft(c + Vector3(side * 0.32, 0.12, 0.08), Vector3(side * 0.22, -1, 0.12), Vector3(-side * 0.1, 0, 0.12), 0.56, Vector2(0.085, 0.075), hair.lightened(0.05), hair_low, Vector3.BACK, 5, 6)
		s.ring(c + Vector3(side * 0.41, -0.22, 0.14), Vector3(side * 0.1, 1, 0), 0.055, 0.02, gold, gold.darkened(0.3), 10, 5)
	# The hat: a sagging brim, a bent crown with a star on its tip and a moon on its band.
	s.bone("head")
	var tilt := Basis(Vector3.BACK, 0.1) * Basis(Vector3.RIGHT, -0.12)
	var h := Vector3(0, 1.4, -0.02)
	var rings := []
	for k: Array in [[-0.01, 0.3, 0.9], [-0.035, 0.58, 0.9], [-0.02, 0.6, 0.35], [0.02, 0.5, 0.25], [0.05, 0.35, 0.3], [0.13, 0.31, 0.15], [0.25, 0.255, 0.05]]:
		rings.append({"c": h + tilt * Vector3(0, k[0], 0), "u": tilt * Vector3(k[1], 0, 0), "w": tilt * Vector3(0, 0, float(k[1]) * 0.96), "col": dress.lerp(dress_low, k[2])})
	s.loft(rings, 18)
	s.ring(h + tilt * Vector3(0, 0.1, 0), tilt * Vector3.UP, 0.325, 0.045, Color("b8408a"), Color("6a2060"), 20, 5, 0.96)
	s.gloss(0.5)
	var moon := PackedVector2Array()
	for i in 9:
		var a := lerpf(0.9, TAU - 0.9, float(i) / 8.0)
		moon.append(Vector2(cos(a), sin(a)) * 0.095)
	for i in range(7, 0, -1):
		var a := lerpf(0.9, TAU - 0.9, float(i) / 8.0)
		moon.append(Vector2(cos(a) * 0.07 + 0.035, sin(a) * 0.075))
	s.plate(moon, Transform3D(tilt, h + tilt * Vector3(0.0, 0.11, 0.36)), 0.035, gold.lightened(0.2), gold, gold.darkened(0.25))
	s.gloss(0.0)
	s.bone("sway_hat", "head", h + tilt * Vector3(0, 0.22, 0))
	s.limb([h + tilt * Vector3(0, 0.2, 0), h + tilt * Vector3(0.0, 0.36, -0.01), h + tilt * Vector3(-0.05, 0.5, -0.05), h + tilt * Vector3(-0.17, 0.58, -0.1), h + tilt * Vector3(-0.3, 0.52, -0.13)], [Vector2(0.27, 0.27), Vector2(0.19, 0.19), Vector2(0.13, 0.13), Vector2(0.08, 0.08), Vector2(0.03, 0.03)], [dress, dress.lightened(0.04), dress.lightened(0.08), dress, dress_low], 12, Vector3.BACK)
	s.paint(T.GLOW)
	s.plate(T.star(5, 0.085, 0.042), Transform3D(Basis(Vector3.BACK, 0.2), h + tilt * Vector3(-0.33, 0.44, -0.12)), 0.04, Color("ffe070"), Color("e09a28"), Color("c87820"), 0.02)
	s.paint(T.LIT)


func bone_lord(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ff9aa8")
	s.rim_amount = 0.5
	var bone := Color("d4bfa8")
	var bone_low := Color("8e6272")
	var iron := Color("4a3c54")
	var iron_low := Color("221a30")
	var gold := Color("d89a34")
	var blood := Color("b02038")
	var blood_low := Color("560f2c")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.21, 0.6, 0)
		s.bone("leg_" + tag, "body", hip)
		_bone(s, hip + Vector3(0, 0.02, 0), hip + Vector3(side * 0.05, -0.24, 0.02), 0.085, bone, bone_low, Vector3.BACK, 1)
		s.gloss(0.5)
		_lathe(s, Vector3(side * 0.27, 0, 0.0), [[0.06, 0.15, iron_low], [0.16, 0.145, iron], [0.32, 0.17, iron.lightened(0.1)], [0.35, 0.19, gold], [0.38, 0.17, gold.darkened(0.3)], [0.3, 0.08, iron_low]], 12)
		s.ball(Vector3(side * 0.27, 0.09, 0.1), Vector3(0.16, 0.11, 0.25), iron, iron_low, 12, 6)
		s.spike(Vector3(side * 0.27, 0.33, 0.12), Vector3(0, 0.7, 1), Vector3(0, 0.3, 0), 0.17, 0.06, gold.darkened(0.2), gold.lightened(0.3), 3, 6)
		for k in 3:
			s.spike(Vector3(side * 0.27 + (float(k) - 1.0) * 0.09, 0.06, 0.29), Vector3((float(k) - 1.0) * 0.2, 0, 1), Vector3(0, -0.1, 0), 0.12, 0.045, bone, bone.lightened(0.2), 2, 6)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.62, 0))
	s.ball(Vector3(0, 0.62, 0), Vector3(0.28, 0.13, 0.2), bone, bone_low, 12, 6)
	_bone(s, Vector3(0, 0.62, -0.04), Vector3(0, 0.95, -0.04), 0.1, bone, bone_low, Vector3.BACK, 0)
	# Ribs about a burning heart.
	var tc := Vector3(0, 1.0, 0)
	s.paint(T.UNLIT)
	s.ball(tc + Vector3(0, 0, -0.03), Vector3(0.4, 0.31, 0.28), Color("4a1028"), Color("260a1c"), 12, 7)
	s.paint(T.GLOW)
	s.ball(tc + Vector3(0.0, 0.0, 0.17), Vector3(0.15, 0.17, 0.13), Color("ff5a5a"), Color("c8102c"), 14, 9)
	s.paint(T.LIT)
	for i in 4:
		var y := 1.2 - i * 0.125
		var wide: float = [0.4, 0.45, 0.43, 0.36][i]
		for side: float in [-1.0, 1.0]:
			var line := []
			for k in 7:
				var a := deg_to_rad(lerpf(176.0, 21.0, float(k) / 6.0)) * side
				line.append(Vector3(sin(a) * wide, y - 0.06 * float(k) / 6.0, cos(a) * wide * 0.76))
			s.tube(line, [Vector2(0.036, 0.046), Vector2(0.036, 0.046), Vector2(0.036, 0.046), Vector2(0.036, 0.046), Vector2(0.036, 0.046), Vector2(0.034, 0.042), Vector2(0.004, 0.004)], [bone_low, bone_low.lerp(bone, 0.5), bone, bone, bone.lightened(0.05), bone.lightened(0.05)], 6, Vector3.UP)
	s.limb([Vector3(0, 1.22, 0.3), Vector3(0, 1.1, 0.33)], [Vector2(0.075, 0.05), Vector2(0.03, 0.03)], [bone.lightened(0.05), bone], 8)
	# War skirt: iron tassets over blood-red cloth, a skull for a buckle.
	for back: float in [1.0, -1.0]:
		var rows := []
		for i in 6:
			var t := float(i) / 5.0
			var row := []
			for j in 9:
				var u := float(j) / 4.0 - 1.0
				row.append(Vector3(u * (0.2 + 0.07 * t), 0.68 - t * (0.42 + (0.1 if j % 2 == 0 else -0.02)), back * (0.27 + 0.1 * t - 0.07 * u * u + 0.018 * sin(float(j) * 1.9))))
			rows.append(row)
		_cloth(s, rows, [blood, blood, blood, blood.lerp(blood_low, 0.5), blood_low, blood_low], Vector3(0, 0, back))
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var a := deg_to_rad(62.0 + k * 52.0) * side
			var out := Vector3(sin(a), 0.18, cos(a)).normalized()
			var x := Vector3.UP.cross(out).normalized()
			s.plate(PackedVector2Array([Vector2(-0.13, 0), Vector2(0.13, 0), Vector2(0.17, -0.2), Vector2(0.0, -0.32), Vector2(-0.17, -0.2)]), Transform3D(Basis(x, out.cross(x), out), Vector3(sin(a) * 0.3, 0.68, cos(a) * 0.26)), 0.035, iron.lightened(0.1), iron_low, gold, 0.025)
	s.ring(Vector3(0, 0.69, 0), Vector3.UP, 0.29, 0.06, iron, iron_low, 18, 6, 0.86)
	s.gloss(0.0)
	_little_skull(s, Vector3(0, 0.69, 0.29), 0.105, Basis(), Color("ff3a48"), bone, bone_low)
	# Mantle of dark fur, and the torn cape under it.
	var cape := []
	for i in 9:
		var t := float(i) / 8.0
		var row := []
		for j in 15:
			var u := float(j) / 7.0 - 1.0
			var jag := (0.13 if j % 2 == 0 else 0.0) + 0.09 * sin(float(j) * 2.3)
			row.append(Vector3(u * (0.44 + 0.5 * t), 1.3 - t * (1.08 + jag - 0.1 * u * u), -0.37 - 0.26 * t - 0.08 * sin(PI * t) + 0.3 * u * u * (1.0 - 0.35 * t) + 0.035 * t * sin(float(j) * 1.7)))
		cape.append(row)
	s.bone("sway_cape", "chest", Vector3(0, 1.28, -0.22))
	_cloth(s, cape, [blood, blood, blood, blood, blood.lerp(blood_low, 0.3), blood.lerp(blood_low, 0.6), blood_low, blood_low, blood_low.darkened(0.2)], Vector3(0, 0.2, -1))
	s.bone("chest")
	for i in 11:
		var a := deg_to_rad(lerpf(65.0, 295.0, float(i) / 10.0))
		var out := Vector3(sin(a), 0, cos(a))
		s.tuft(Vector3(0, 1.32, -0.04) + out * Vector3(0.3, 0, 0.2), out * 0.9 + Vector3(0, 0.1, 0), Vector3(0, -0.7, 0), 0.26, Vector2(0.09, 0.07), Color("3c2c40"), Color("6a5468"), Vector3.UP, 4, 5)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.5, 1.2, 0)
		var elbow := sh + Vector3(side * 0.17, -0.25, 0.0)
		var wrist := sh + Vector3(side * 0.22, -0.5, 0.2)
		s.bone("arm_" + tag, "chest", sh)
		_bone(s, sh, elbow, 0.08, bone, bone_low, Vector3.BACK, 2)
		_bone(s, elbow, wrist, 0.075, bone, bone_low, Vector3.RIGHT, 0)
		s.gloss(0.5)
		s.tube([elbow.lerp(wrist, 0.2), elbow.lerp(wrist, 0.92)], [Vector2(0.12, 0.12), Vector2(0.145, 0.145)], [iron.lightened(0.08), iron_low.lightened(0.06)], 12, Vector3.RIGHT)
		s.ring(elbow.lerp(wrist, 0.9), wrist - elbow, 0.145, 0.022, gold, gold.darkened(0.35), 12, 5)
		# Pauldrons: iron, a skull on each, thorns of bone.
		s.ball(sh + Vector3(side * 0.05, 0.08, 0), Vector3(0.25, 0.19, 0.25), iron.lightened(0.12), iron_low, 14, 7)
		s.ring(sh + Vector3(side * 0.08, 0.0, 0), Vector3(side * 0.4, 1, 0), 0.24, 0.032, gold, gold.darkened(0.35), 16, 5)
		for k: Array in [[0.02, -0.16], [0.14, -0.02], [0.02, 0.14]]:
			s.spike(sh + Vector3(side * (0.06 + float(k[0])), 0.2, k[1]), Vector3(side * 0.6, 1, float(k[1]) * 2.0), Vector3(-side * 0.1, 0.2, 0), 0.3, 0.06, bone_low, bone.lightened(0.15), 3, 6)
		s.gloss(0.0)
		_little_skull(s, sh + Vector3(side * 0.12, 0.05, 0.22), 0.1, Basis(Vector3.UP, side * 0.35), Color("ff3a48"), bone, bone_low)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.05, 0.05), Vector3(0.12, 0.11, 0.13), bone, bone_low, 10, 6)
		for k in 4:
			var f := wrist + Vector3(side * 0.01 + (float(k) - 1.5) * 0.058, -0.05, 0.15)
			s.ball(f + Vector3(0, -0.02, 0), Vector3(0.036, 0.07, 0.045), bone, bone_low, 6, 4)
	s.bone("hand_r")
	_king_sword(s, Vector3(-0.72, 0.63, 0.32), bone, bone_low, iron, gold)
	s.bone("head", "chest", Vector3(0, 1.36, 0.06))
	var c := Vector3(0, 1.68, 0.1)
	var r := Vector3(0.45, 0.39, 0.41)
	_skull(s, c, r, bone.lightened(0.04), bone_low, Color("f01c38"), Color("ffc060"), "angry")
	_crack_dark(s, c, r)
	# The crown of bones: a band of iron and gold, ribs rising from it, rubies between.
	var k0 := c + Vector3(0, 0.25, -0.05)
	s.gloss(0.6)
	_lathe(s, k0, [[-0.05, 0.38, gold.darkened(0.4)], [-0.03, 0.41, gold], [0.03, 0.415, iron], [0.09, 0.415, iron], [0.14, 0.41, gold], [0.16, 0.37, gold.darkened(0.4)]], 20, 0.93)
	for i in 9:
		var a := PI * 0.5 + TAU * float(i) / 9.0
		var out := Vector3(cos(a), 0, sin(a) * 0.93)
		var tall: float = 0.56 if i == 0 else (0.4 if i % 2 == 0 else 0.48)
		s.spike(k0 + out * 0.39 + Vector3(0, 0.06, 0), Vector3(0, 1, 0) + out * 0.42, -out * 0.34, tall, 0.075, bone_low.lerp(bone, 0.4), bone.lightened(0.2), 5, 6)
		s.ball(k0 + out * 0.42 + Vector3(0, 0.045, 0), Vector3(0.05, 0.05, 0.05), Color("ff5a68"), Color("a80c2c"), 7, 4)
	s.ball(k0 + Vector3(0, 0.06, 0.41), Vector3(0.085, 0.1, 0.05), Color("ff6a70"), Color("b00c2c"), 12, 8)
	s.gloss(0.0)


func _crack_dark(s: T, c: Vector3, r: Vector3) -> void:
	s.line_on(c, r, -56, 20, PackedVector2Array([Vector2(-0.05, 0.22), Vector2(0.04, 0.1), Vector2(-0.04, 0.0), Vector2(0.05, -0.12)]), 0.014, INK)
	s.line_on(c, r, -56, 20, PackedVector2Array([Vector2(-0.04, 0.0), Vector2(-0.14, -0.05), Vector2(-0.17, -0.13)]), 0.011, INK)


## The king's great sword: a blade of black iron, its fuller running with blood light.
func _king_sword(s: T, at: Vector3, bone: Color, bone_low: Color, iron: Color, gold: Color) -> void:
	var up := Vector3(-0.62, 0.72, 0.34).normalized()
	var z := Vector3(-0.1, 0.0, 1.0)
	z = (z - up * z.dot(up)).normalized()
	var b := Basis(up.cross(z).normalized(), up, z)
	s.tube([at - up * 0.24, at + up * 0.18], [Vector2(0.045, 0.045)], [Color("5a1830")], 8, Vector3.RIGHT)
	_little_skull(s, at - up * 0.3, 0.08, Basis(b.x, b.y, b.z), Color("ff3a48"), bone, bone_low)
	s.gloss(0.5)
	for side: float in [-1.0, 1.0]:
		s.spike(at + up * 0.2, b.x * side + up * 0.1, up * 0.3, 0.34, 0.07, gold.darkened(0.2), bone.lightened(0.15), 5, 7)
	var edge := PackedVector2Array([Vector2(-0.13, 0.0), Vector2(0.13, 0.0), Vector2(0.12, 0.22), Vector2(0.165, 0.32), Vector2(0.14, 0.5), Vector2(0.185, 0.62), Vector2(0.17, 0.84), Vector2(0.0, 1.12), Vector2(-0.17, 0.84), Vector2(-0.185, 0.62), Vector2(-0.14, 0.5), Vector2(-0.165, 0.32), Vector2(-0.12, 0.22)])
	s.plate(edge, Transform3D(b, at + up * 0.2), 0.055, iron.lightened(0.3), iron, Color("c8b8c8"))
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.plate(PackedVector2Array([Vector2(-0.04, 0.05), Vector2(0.04, 0.05), Vector2(0.055, 0.7), Vector2(0.0, 0.92), Vector2(-0.055, 0.7)]), Transform3D(b, at + up * 0.2), 0.085, Color("ff5060"), Color("b80c2c"), Color("8c0a24"))
	s.paint(T.LIT)
	s.gloss(0.5)
	s.ball(at + up * 0.2, Vector3(0.085, 0.085, 0.07), Color("ff6a70"), Color("a80c2c"), 12, 7, b)
	s.gloss(0.0)
