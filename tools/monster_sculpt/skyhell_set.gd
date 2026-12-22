extends RefCounted
## The sky city (golds, blues and roses over pale cloud) and the deepest hell (ember, ivory,
## black and gold over purple ground), each with its dragon.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["gold_birb", "fallen_angel", "sun_dino", "sky_hound", "sky_priest", "gold_dragon", "hell_orc", "abyss_ghost", "demon_ninja", "hell_dino", "hell_wizard", "abyss_dragon"]


# --- helpers -------------------------------------------------------------------------------

static func _tag(side: float) -> String:
	return "l" if side > 0.0 else "r"


## `n` + 1 points of a smooth line through `keys`: each key a Vector3 and then any numbers.
static func _smooth(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var f := float(i) / float(n) * float(last)
		var k := mini(int(f), last - 1)
		var u := f - float(k)
		var a: Array = keys[maxi(k - 1, 0)]
		var b: Array = keys[k]
		var c: Array = keys[k + 1]
		var d: Array = keys[mini(k + 2, last)]
		var row := [(b[0] as Vector3).cubic_interpolate(c[0], a[0], d[0], u)]
		for j in range(1, b.size()):
			row.append(lerpf(b[j], c[j], u) if not (b[j] is Vector3) else (b[j] as Vector3).lerp(c[j], u))
		out.append(row)
	return out


## A soft bent tube through `points` (horns, feelers, whiskers), closing to a point:
## `radii` floats and `tones` along it.
static func _curl(s: T, points: Array, radii: Array, tones: Array, steps := 8, sides := 7, ref := Vector3.BACK) -> void:
	var keys := []
	for i in points.size():
		var c: Color = tones[mini(i, tones.size() - 1)]
		keys.append([points[i], float(radii[i]), Vector3(c.r, c.g, c.b)])
	var path := []
	var w := []
	var cols := []
	for row: Array in _smooth(keys, steps):
		path.append(row[0])
		w.append(Vector2.ONE * float(row[1]))
		var c: Vector3 = row[2]
		cols.append(Color(c.x, c.y, c.z))
	s.tube(path, w, cols, sides, ref)


## Heaps of cloud: [centre, radius] each, one soft tone over another.
static func _puffs(s: T, list: Array, top: Color, low: Color, sides := 10, bands := 7) -> void:
	for p: Array in list:
		var r: float = p[1]
		s.ball(p[0], Vector3(r, r * 0.88, r), top, low, sides, bands)


## Part of a ring round `c` in the plane of x and z, its ends drawn to points.
static func _shard(s: T, c: Vector3, x: Vector3, z: Vector3, R: float, thick: float, a0: float, a1: float, col: Color, steps := 12) -> void:
	var path := []
	var radii := []
	for i in steps + 1:
		var t := float(i) / float(steps)
		var a := lerpf(a0, a1, t)
		path.append(c + (x * cos(a) + z * sin(a)) * R)
		var w := thick * minf(1.0, minf(t, 1.0 - t) * float(steps) * 0.5 + 0.12)
		radii.append(Vector2(w, w))
	s.tube(path, radii, [col], 7, x.cross(z).normalized())


## A pointed ray: a slim kite standing on its foot.
static func _ray(length: float, width: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-width * 0.7, 0), Vector2(-width, length * 0.3), Vector2(0, length), Vector2(width, length * 0.3), Vector2(width * 0.7, 0)])


## Rays standing round `c`, in the plane x / y, on a circle R; every second one short.
static func _rays(s: T, c: Vector3, x: Vector3, y: Vector3, R: float, n: int, long: float, short: float, width: float, tip: Color, root: Color, tip2: Color, root2: Color, from := 0.0, to := TAU, thick := 0.05) -> void:
	var z := x.cross(y).normalized()
	for i in n:
		var a := lerpf(from, to, float(i) / float(n if to - from > 6.2 else n - 1))
		var out := x * cos(a) + y * sin(a)
		var odd := i % 2 == 1
		var at := Transform3D(Basis(out.cross(z).normalized(), out, z), c + out * R - z * (0.02 if odd else 0.0))
		s.plate(_ray(short if odd else long, width), at, thick, tip2 if odd else tip, root2 if odd else root, root2.darkened(0.15) if odd else root.darkened(0.1), thick * 0.7)


## A three-toed bird's or dragon's paw.
static func _claws(s: T, at: Vector3, dir: Vector3, spread: float, length: float, radius: float, col: Color, n := 3) -> void:
	var x := Vector3.UP.cross(dir).normalized()
	for k in n:
		var t := float(k) / float(n - 1) * 2.0 - 1.0
		s.spike(at + x * t * spread, dir + x * t * 0.25, Vector3(0, -0.25, 0), length, radius, col, col.lightened(0.5), 3, 6)


# --- the sky -------------------------------------------------------------------------------

func gold_birb(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("fff0b0")
	var gold := Color("e2900e")
	var deep := Color("a8520c")
	var pale := Color("f0cc78")
	var ruby := Color("c42450")
	var teal := Color("14847e")
	var leg := Color("c8502c")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.18, 0.3, 0.0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.ball(hip + Vector3(0, 0.0, 0), Vector3(0.16, 0.15, 0.17), gold, deep, 10, 6)
		s.limb([hip + Vector3(0, -0.08, 0), hip + Vector3(0, -0.24, 0.02)], [Vector2(0.05, 0.05)], [leg], 6)
		for k in 3:
			var a := (float(k) - 1.0) * 0.55
			s.limb([hip + Vector3(0, -0.255, 0.02), hip + Vector3(sin(a) * 0.17, -0.262, 0.02 + cos(a) * 0.18)], [Vector2(0.045, 0.04), Vector2(0.036, 0.034)], [leg, leg.lightened(0.15)], 5)
		s.limb([hip + Vector3(0, -0.255, 0.02), hip + Vector3(0, -0.262, -0.1)], [Vector2(0.04, 0.036), Vector2(0.03, 0.03)], [leg], 5)
	# A fan of long plumes, each with a jewelled eye.
	s.bone("tail", "body", Vector3(0, 0.5, -0.3))
	for i in 5:
		var a := (float(i) - 2.0) * 0.46
		var dir := Vector3(sin(a) * 0.95, cos(a) * 0.9 + 0.12, -0.55).normalized()
		var z := Vector3(-sin(a) * 0.2, 0.5, 1.0).normalized()
		var x := dir.cross(z).normalized()
		var length := 1.16 - absf(float(i) - 2.0) * 0.08
		var at := Transform3D(Basis(x, dir, x.cross(dir).normalized()), Vector3(sin(a) * 0.08, 0.46, -0.32 - absf(float(i) - 2.0) * 0.012))
		s.plate(T.leaf(length, 0.2, 7), at, 0.04, gold.lightened(0.1), deep, deep, 0.02)
		for d: Array in [[0.13, 0.05, ruby], [0.085, 0.068, teal]]:
			var w: float = d[0]
			s.ball(at * Vector3(0, length * 0.68, 0.0), Vector3(w, w * 1.15, d[1]), d[2], (d[2] as Color).darkened(0.1), 10, 4, at.basis)
	s.bone("chest", "body", Vector3(0, 0.36, 0))
	var c := Vector3(0, 0.62, 0)
	var r := Vector3(0.45, 0.43, 0.43)
	s.ball(c, r, gold, deep, 20, 12)
	s.patch(c, r, 0, -12, T.circle(0.7, 0.72, 18), pale, pale.lerp(gold, 0.55), 0.01, 3)
	for row in 3:
		for i in 4 - row % 2:
			var yaw := (float(i) - (1.5 if row % 2 == 0 else 1.0)) * 21.0
			s.patch(c, r, yaw, 8.0 - row * 17.0, T.arc(0.13, 0.13, 5), gold.lerp(deep, 0.25), gold.lerp(deep, 0.25), 0.02, 1)
	for side: float in [-1.0, 1.0]:
		_wing_folded(s, side, Vector3(side * 0.4, 0.78, 0.02), 0.5, [deep, gold, gold.lightened(0.12)], ruby)
	# A royal collar.
	s.gloss(0.6)
	s.ring(Vector3(0, 0.93, 0.03), Vector3(0, 1, 0.18), 0.32, 0.045, Color("f6cc4c"), Color("a8621a"), 22, 5)
	s.ball(Vector3(0, 0.82, 0.38), Vector3(0.075, 0.09, 0.05), ruby.lightened(0.3), ruby, 12, 8)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.15, 0.86, 0.34), Vector3.ONE * 0.04, teal.lightened(0.3), teal, 9, 6)
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 0.94, 0.02))
	var hc := Vector3(0, 1.2, 0.06)
	var hr := Vector3(0.42, 0.37, 0.38)
	s.ball(hc, hr, gold.lightened(0.08), gold.lerp(deep, 0.5), 22, 12)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 27, 0, T.circle(0.42, 0.52, 14), pale, pale.lerp(gold, 0.4), 0.008, 2)
		for k in 3:
			s.tuft(hc + Vector3(side * 0.37, 0.02 - k * 0.09, -0.04), Vector3(side * 0.8, 0.25 - k * 0.3, -0.5), Vector3(0, 0.15, -0.1), 0.24 - k * 0.03, Vector2(0.03, 0.075), gold, ruby if k == 0 else gold.lightened(0.15), Vector3.UP, 4, 6)
	s.eyes("head", hc, hr, 28, 4, 0.125, Color("7a1c2c"), Color("f0683c"))
	s.cheeks(hc, hr, 46, -20, 0.12, Color("ee6a5c"))
	var beak := Color("d8562a")
	s.gloss(0.3)
	s.spike(hc + Vector3(0, -0.06, 0.33), Vector3(0, 0.05, 1), Vector3(0, -0.55, -0.1), 0.25, 0.115, beak, beak.lightened(0.2), 6, 10)
	s.gloss(0.0)
	s.bone("jaw", "head", hc + Vector3(0, -0.14, 0.3))
	s.spike(hc + Vector3(0, -0.14, 0.31), Vector3(0, -0.1, 1), Vector3(0, -0.1, 0), 0.13, 0.075, beak.darkened(0.2), beak.darkened(0.05), 4, 8)
	# Three jewelled plumes.
	s.bone("sway_crest", "head", hc + Vector3(0, 0.33, -0.02))
	for i in 3:
		var a := (float(i) - 1.0) * 0.5
		var root := hc + Vector3(sin(a) * 0.1, 0.33, -0.02 - absf(a) * 0.06)
		var dir := Vector3(sin(a) * 1.0, 1.0, -0.1)
		var fall := Vector3(sin(a) * 0.35, 0.0, -0.45)
		var length := 0.36 if i == 1 else 0.3
		s.tuft(root, dir, fall, length, Vector2(0.05, 0.05), deep, gold, Vector3.RIGHT, 5, 7)
		s.ball(root + dir * length + fall * length, Vector3(0.075, 0.09, 0.06), ruby.lightened(0.15), ruby, 10, 7)


## A wing held against the flank: rows of feathers fanning back, on the wing bone.
static func _wing_folded(s: T, side: float, root: Vector3, length: float, tones: Array, tip: Color) -> void:
	var was: String = "chest"
	s.bone("wing_" + _tag(side), was, root)
	for row in 2:
		for i in 5 - row:
			var t := float(i) / float(4 - row)
			var dir := Vector3(side * lerpf(0.42, 0.75, t), lerpf(-1.0, -0.1, t), lerpf(-0.1, -0.7, t)).normalized()
			var out := Vector3(side, 0.25, 0.1).normalized()
			var from: Color = tones[row]
			s.tuft(root + out * (0.03 + row * 0.035), dir, Vector3(side * 0.12, 0.12, 0), length * (1.0 - 0.35 * row), Vector2(0.1, 0.03), from, tip if row == 0 else (tones[row] as Color).lightened(0.12), out, 4, 5)
	s.ball(root + Vector3(side * 0.02, 0.0, 0.0), Vector3(0.11, 0.17, 0.17), tones[2], tones[1], 12, 8)
	s.bone(was)


func fallen_angel(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffc0d8")
	s.rim_amount = 0.45
	var night := Color("3a3060")
	var ink := Color("221c40")
	var rose := Color("c23a74")
	var gold := Color("e0a02c")
	var skin := Color("e0b4a8")
	for side: float in [-1.0, 1.0]:
		s.bone("leg_" + _tag(side), "body", Vector3(side * 0.12, 0.42, 0))
		s.limb([Vector3(side * 0.12, 0.44, 0), Vector3(side * 0.125, 0.16, 0.0)], [Vector2(0.075, 0.075), Vector2(0.065, 0.065)], [skin, skin.darkened(0.08)], 7)
		s.ball(Vector3(side * 0.13, 0.075, 0.045), Vector3(0.085, 0.075, 0.125), night, ink, 10, 6)
		s.ring(Vector3(side * 0.125, 0.17, 0.0), Vector3.UP, 0.07, 0.022, gold, gold.darkened(0.35), 12, 5)
	s.bone("chest", "body", Vector3(0, 0.6, 0))
	# The torn gown.
	var gown := []
	for k: Array in [[0.98, 0.12], [0.92, 0.19], [0.8, 0.235], [0.68, 0.225], [0.56, 0.28], [0.42, 0.37], [0.3, 0.43], [0.27, 0.4], [0.3, 0.3]]:
		gown.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.9), "col": night.lerp(ink, clampf((0.95 - float(k[0])) * 1.4, 0.0, 1.0))})
	s.loft(gown, 18)
	for i in 14:
		var a := TAU * float(i) / 14.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(out.x * 0.4, 0.33, out.z * 0.36), Vector3(out.x * 0.25, -1, out.z * 0.25), Vector3.ZERO, 0.24 if i % 3 == 0 else 0.15, Vector2(0.09, 0.03), ink, rose, out, 3, 6)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.68, 0), Vector3.UP, 0.232, 0.032, gold, gold.darkened(0.35), 19, 5, 0.9)
	s.ball(Vector3(0, 0.68, 0.225), Vector3(0.06, 0.06, 0.035), rose.lightened(0.35), rose, 10, 6)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.19, 0.89, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.22, 0.12)
		s.limb([sh, sh.lerp(wrist, 0.5) + Vector3(side * 0.03, 0, 0), wrist], [Vector2(0.085, 0.085), Vector2(0.09, 0.09), Vector2(0.12, 0.12)], [night, night, ink], 9, Vector3.BACK)
		s.ring(wrist, wrist - sh, 0.115, 0.022, gold, gold.darkened(0.35), 11, 4)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + (wrist - sh).normalized() * 0.09, Vector3(0.075, 0.075, 0.08), skin, skin.darkened(0.1), 9, 6)
		s.bone("chest")
		s.wing_feather(side, Vector3(side * 0.1, 0.86, -0.17), 0.86, 1.12, night.lightened(0.12), night, rose.darkened(0.15), "chest", 6)
	s.bone("chest")
	s.ring(Vector3(0, 0.945, 0.0), Vector3.UP, 0.14, 0.04, gold, gold.darkened(0.35), 18, 6)
	# The head: a sulky little face under ink-blue hair.
	s.bone("head", "chest", Vector3(0, 0.98, 0))
	var c := Vector3(0, 1.3, 0.04)
	var r := Vector3(0.4, 0.36, 0.37)
	s.ball(c, r, skin, skin.darkened(0.06), 18, 10)
	var hair := Color("4a3a80")
	s.ball(c + Vector3(0, 0.075, -0.1), Vector3(0.435, 0.395, 0.39), hair.lightened(0.08), ink, 18, 10)
	for i in 6:
		var a := (float(i) - 2.5) * 0.3
		var root := c + Vector3(sin(a) * 0.3, 0.32 - absf(a) * 0.05, 0.2 - absf(a) * 0.06)
		s.tuft(root, Vector3(sin(a) * 0.55 + 0.12, -0.15, 0.9), Vector3(0, -0.85, -0.3), 0.27 - absf(a) * 0.07, Vector2(0.105, 0.05), hair, hair.lightened(0.18), Vector3(sin(a) * 0.5, 0.5, 1).normalized(), 4, 6)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_lock_" + _tag(side), "head", c + Vector3(side * 0.38, 0.05, 0))
		s.tuft(c + Vector3(side * 0.37, 0.14, 0.08), Vector3(side * 0.22, -1, 0.05), Vector3(-side * 0.1, -0.1, 0.1), 0.5, Vector2(0.085, 0.07), hair, rose, Vector3.BACK, 5, 6)
		s.tuft(c + Vector3(side * 0.33, 0.1, -0.12), Vector3(side * 0.35, -1, -0.15), Vector3(side * 0.25, 0.1, 0), 0.56, Vector2(0.11, 0.09), hair.darkened(0.15), rose, Vector3.BACK, 5, 6)
	s.bone("head")
	s.eyes("head", c, r, 25, -7, 0.125, Color("6a1848"), Color("ff5a92"), "angry", Color("5c4488"))
	s.cheeks(c, r, 44, -26, 0.11, Color("ec7c86"))
	s.line_on(c, r, 0, -32, T.arc(0.1, -0.07), 0.014, Color("8a3048"))
	s.paint(T.UNLIT)
	s.patch(c, r, 25, -29, PackedVector2Array([Vector2(0, 0.06), Vector2(-0.035, -0.02), Vector2(0, -0.09), Vector2(0.035, -0.02)]), rose, rose, 0.01, 1)
	# The cracked halo, one splinter adrift.
	s.bone("spin_halo", "head", Vector3(0, 1.86, 0))
	s.paint(T.GLOW)
	var h := Vector3(0, 1.86, 0)
	_shard(s, h, Vector3.RIGHT, Vector3.BACK, 0.27, 0.036, 0.35, 3.5, Color("ffb428"), 14)
	_shard(s, h + Vector3(0.0, 0.0, -0.02), Vector3.RIGHT, Vector3(0, 0.12, 1).normalized(), 0.27, 0.036, 3.75, 5.3, Color("ffb428"), 8)
	_shard(s, h + Vector3(0.07, 0.07, -0.03), Vector3.RIGHT, Vector3(0, -0.3, 1).normalized(), 0.28, 0.032, 5.6, 6.35, Color("ffb428"), 5)
	s.paint(T.LIT)


func sun_dino(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("ffe08a")
	s.rim_amount = 0.45
	var coral := Color("e87034")
	var deep := Color("b03a2a")
	var cream := Color("f0cc88")
	var cream_low := Color("d89a50")
	var sun := Color("f8b820")
	var ember := Color("e0601c")
	var c := Vector3(0, 0.56, -0.14)
	var r := Vector3(0.42, 0.38, 0.5)
	s.ball(c, r, coral, deep, 22, 13)
	s.patch(c, r, 0, -30, T.circle(0.62, 0.75, 18), cream, cream_low, 0.01, 4)
	for k: Array in [["fl", 1, 0.2], ["fr", -1, 0.2], ["bl", 1, -0.42], ["br", -1, -0.42]]:
		var side := float(k[1])
		var hip := Vector3(side * 0.27, 0.42, k[2])
		s.bone("leg_" + String(k[0]), "body", hip)
		s.limb([hip + Vector3(-side * 0.03, 0.04, 0), hip + Vector3(side * 0.02, -0.18, 0.01), hip + Vector3(side * 0.03, -0.3, 0.03)], [Vector2(0.17, 0.17), Vector2(0.145, 0.145), Vector2(0.125, 0.125)], [coral, coral.lerp(deep, 0.4), deep], 12)
		s.ball(hip + Vector3(side * 0.03, -0.32, 0.07), Vector3(0.145, 0.1, 0.18), coral.lerp(deep, 0.3), deep, 12, 7)
		_claws(s, hip + Vector3(side * 0.03, -0.35, 0.2), Vector3.BACK, 0.08, 0.1, 0.038, Color("f4deb0"))
	# The tail carries a small sun.
	var path := [Vector3(0, 0.58, -0.52), Vector3(0.02, 0.56, -0.78), Vector3(0.08, 0.64, -1.0), Vector3(0.14, 0.82, -1.14), Vector3(0.16, 1.02, -1.16)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.25, 0.25), Vector2(0.17, 0.17), Vector2(0.115, 0.115), Vector2(0.08, 0.08), Vector2(0.055, 0.055)], [coral, coral, coral.lerp(deep, 0.3), deep, deep], 12)
	s.bone("tail3")
	var tip := Vector3(0.16, 1.16, -1.15)
	_rays(s, tip, Vector3.RIGHT, Vector3.UP, 0.09, 10, 0.17, 0.11, 0.055, sun, ember, sun.lerp(ember, 0.4), ember, 0.0, TAU, 0.05)
	s.paint(T.GLOW)
	s.ball(tip, Vector3(0.125, 0.125, 0.1), Color("ffe068"), Color("ffa820"), 14, 9)
	s.paint(T.LIT)
	s.bone("body")
	for i in 3:
		s.spike(Vector3(0, 0.93 - i * 0.03 - i * i * 0.035, -0.12 - i * 0.2), Vector3(0, 1, -0.5), Vector3(0, 0, -0.25), 0.2 - i * 0.02, 0.085, ember, sun, 4)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[70, 22, 0.13], [98, 4, 0.1], [112, 30, 0.09]]:
			s.patch(c, r, side * float(k[0]), k[1], T.circle(k[2], -1.0, 12), sun, sun.lerp(ember, 0.3), 0.008, 2)
		s.wing_skin(side, Vector3(side * 0.24, 0.84, -0.2), 0.78, 0.62, sun, ember, deep, "body", 4)
	# The head in its corona.
	s.bone("head", "body", Vector3(0, 0.82, 0.2))
	var hc := Vector3(0, 1.1, 0.36)
	var hr := Vector3(0.46, 0.41, 0.42)
	var tilt := Vector3(0, 0.95, -0.3).normalized()
	_rays(s, hc + Vector3(0, 0.0, -0.13), Vector3.RIGHT, tilt, 0.38, 16, 0.38, 0.25, 0.115, sun, ember, ember.lightened(0.1), deep, PI * 0.5, PI * 2.5, 0.06)
	s.ball(hc, hr, coral.lightened(0.06), coral.lerp(deep, 0.6), 24, 14)
	var sc := hc + Vector3(0, -0.13, 0.33)
	s.ball(sc, Vector3(0.27, 0.17, 0.22), cream, cream.lerp(coral, 0.35), 18, 10)
	s.bone("jaw", "head", hc + Vector3(0, -0.2, 0.14))
	s.ball(sc + Vector3(0, -0.105, -0.035), Vector3(0.225, 0.095, 0.2), cream, cream_low, 16, 8)
	s.paint(T.UNLIT)
	s.ball(sc + Vector3(0, -0.075, -0.02), Vector3(0.21, 0.07, 0.195), Color("a02c40"), Color("6a1a2c"), 14, 6)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.09, 0.09, 0.165), Vector3(0.024, 0.018, 0.016), Color("7a3020"), Color("7a3020"), 7, 5)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.13, -0.09, 0.14), Vector3(0, -1, 0.1), Vector3.ZERO, 0.09, 0.03, Color("fff0d0"), Color.WHITE, 3)
		s.spike(hc + Vector3(side * 0.2, 0.31, 0.06), Vector3(side * 0.35, 1, -0.1), Vector3(side * 0.05, 0, -0.35), 0.26, 0.07, Color("c87c3c"), Color("fff0cc"), 5, 8)
	s.paint(T.GLOW)
	s.patch(hc, hr, 0, 40, T.star(8, 0.2, 0.11), Color("ffe068"), Color("ffb428"), 0.014, 2)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 30, 6, 0.135, Color("14508c"), Color("4cc0f0"))
	s.cheeks(hc, hr, 50, -14, 0.12, Color("f04a50"))


func sky_hound(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("f0f4ff")
	s.rim_amount = 0.45
	var blue := Color("6a90dc")
	var deep := Color("5a5cb4")
	var cloud := Color("c0cce8")
	var cloud_low := Color("8496cc")
	var gold := Color("e0a030")
	var c := Vector3(0, 0.7, -0.1)
	var r := Vector3(0.33, 0.29, 0.43)
	s.ball(c, r, blue, deep, 16, 9)
	for k: Array in [["fl", 1, 0.16], ["fr", -1, 0.16], ["bl", 1, -0.36], ["br", -1, -0.36]]:
		var side := float(k[1])
		var hip := Vector3(side * 0.17, 0.62, k[2])
		s.bone("leg_" + String(k[0]), "body", hip)
		s.limb([hip, hip + Vector3(side * 0.02, -0.26, 0.0), hip + Vector3(side * 0.02, -0.5, 0.01)], [Vector2(0.14, 0.14), Vector2(0.1, 0.1), Vector2(0.08, 0.08)], [blue.lerp(deep, 0.4), deep, deep], 7)
		s.ball(hip + Vector3(side * 0.02, -0.565, 0.03), Vector3(0.09, 0.07, 0.11), gold, gold.darkened(0.4), 8, 4)
		for i in 4:
			var a := TAU * (float(i) + 0.3) / 4.0
			s.ball(hip + Vector3(side * 0.02 + cos(a) * 0.075, -0.46 + 0.02 * sin(a * 2.0), 0.01 + sin(a) * 0.075), Vector3.ONE * 0.085, cloud, cloud_low, 6, 4)
	# A cloud lies along the back and trails off as a tail.
	s.bone("body")
	_puffs(s, [[Vector3(0, 0.93, -0.2), 0.19], [Vector3(0.14, 0.9, -0.06), 0.13], [Vector3(-0.15, 0.89, -0.1), 0.14], [Vector3(0.12, 0.88, -0.34), 0.13], [Vector3(-0.11, 0.87, -0.36), 0.12]], cloud, cloud_low, 9, 6)
	s.bone("tail", "body", Vector3(0, 0.82, -0.48))
	_puffs(s, [[Vector3(0, 0.86, -0.54), 0.14], [Vector3(0.02, 0.97, -0.66), 0.125], [Vector3(-0.02, 1.09, -0.7), 0.085], [Vector3(0.02, 1.17, -0.66), 0.05]], cloud, cloud_low, 9, 6)
	s.bone("body")
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[78, -2, 0.1], [105, -14, 0.08], [128, 2, 0.09]]:
			s.patch(c, r, side * float(k[0]), k[1], T.star(4, float(k[2]) * 2.3, float(k[2]) * 0.8), Color("f4e4a0"), Color("f4e4a0"), 0.008, 1)
	s.paint(T.LIT)
	s.bone("neck", "body", Vector3(0, 0.84, 0.16))
	s.limb([Vector3(0, 0.8, 0.18), Vector3(0, 1.0, 0.24), Vector3(0, 1.18, 0.28)], [Vector2(0.19, 0.19), Vector2(0.16, 0.16), Vector2(0.17, 0.17)], [blue], 12)
	_puffs(s, [[Vector3(0, 0.88, 0.36), 0.17], [Vector3(0.16, 0.95, 0.27), 0.14], [Vector3(-0.16, 0.95, 0.27), 0.14], [Vector3(0.13, 0.99, 0.1), 0.13], [Vector3(-0.13, 0.99, 0.1), 0.13], [Vector3(0, 1.0, 0.04), 0.13], [Vector3(0, 0.74, 0.32), 0.11]], cloud, cloud_low, 9, 6)
	s.bone("head", "neck", Vector3(0, 1.14, 0.26))
	var hc := Vector3(0, 1.38, 0.32)
	var hr := Vector3(0.39, 0.345, 0.36)
	s.ball(hc, hr, blue.lightened(0.05), blue.lerp(deep, 0.6), 20, 11)
	var sc := hc + Vector3(0, -0.13, 0.31)
	s.ball(sc, Vector3(0.18, 0.135, 0.16), cloud, cloud.lerp(cloud_low, 0.5), 14, 8)
	s.gloss(0.6)
	s.ball(sc + Vector3(0, 0.07, 0.13), Vector3(0.06, 0.045, 0.04), Color("d04878"), Color("8c2a5c"), 9, 6)
	s.gloss(0.0)
	s.line_on(sc, Vector3(0.18, 0.135, 0.16), 0, -14, T.arc(0.28, 0.2), 0.011, Color("4a3a80"))
	for side: float in [-1.0, 1.0]:
		s.bone("ear_" + _tag(side), "head", hc + Vector3(side * 0.29, 0.14, -0.04))
		var at := Transform3D(Basis(Vector3(0, side, 0.0), Vector3(side, 0.35, -0.15).normalized(), Vector3(0.1 * side, -0.1, 1).normalized()), hc + Vector3(side * 0.27, 0.12, -0.05))
		s.plate(T.leaf(0.36, 0.115), at, 0.06, blue.lightened(0.08), deep, deep, 0.035)
		s.plate(T.leaf(0.25, 0.065), at.translated_local(Vector3(0, 0.05, 0.05)), 0.02, Color("eea0b8"), Color("c86890"), Color("c86890"), 0.012)
		s.bone("head")
		# Antlers that end in wisps of cloud.
		var a0 := hc + Vector3(side * 0.13, 0.27, -0.02)
		var a1 := a0 + Vector3(side * 0.1, 0.13, -0.04)
		var a2 := a1 + Vector3(side * 0.13, 0.11, -0.02)
		var a3 := a2 + Vector3(side * 0.01, 0.12, 0.02)
		s.gloss(0.4)
		s.limb([a0, a1, a2, a3], [Vector2(0.056, 0.056), Vector2(0.052, 0.052), Vector2(0.046, 0.046), Vector2(0.034, 0.034)], [gold.darkened(0.25), gold, gold, gold.lightened(0.2)], 6, Vector3.BACK)
		s.limb([a1, a1 + Vector3(-side * 0.03, 0.12, 0.06)], [Vector2(0.042, 0.042), Vector2(0.03, 0.03)], [gold, gold.lightened(0.2)], 5, Vector3.BACK)
		s.limb([a2, a2 + Vector3(side * 0.13, 0.05, 0.02)], [Vector2(0.04, 0.04), Vector2(0.03, 0.03)], [gold, gold.lightened(0.2)], 5, Vector3.BACK)
		s.gloss(0.0)
		_puffs(s, [[a3 + Vector3(0, 0.03, 0), 0.095], [a3 + Vector3(-side * 0.08, -0.01, 0.01), 0.065], [a1 + Vector3(-side * 0.03, 0.15, 0.06), 0.07], [a2 + Vector3(side * 0.17, 0.07, 0.02), 0.08]], cloud, cloud_low, 6, 4)
	_puffs(s, [[hc + Vector3(0, 0.31, 0.08), 0.11], [hc + Vector3(0.09, 0.29, 0.02), 0.085], [hc + Vector3(-0.09, 0.29, 0.02), 0.085], [hc + Vector3(0, 0.27, -0.14), 0.11]], cloud, cloud_low, 9, 6)
	s.eyes("head", hc, hr, 31, 4, 0.138, Color("2c2a80"), Color("7c78f0"))
	s.cheeks(hc, hr, 50, -18, 0.12, Color("e88ab8"))


func sky_priest(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffe0a0")
	s.rim_amount = 0.4
	var navy := Color("2e4088")
	var dark := Color("1c2454")
	var gold := Color("e0a02c")
	var gold_low := Color("9a5e1a")
	var cloud := Color("aab4dc")
	var cloud_low := Color("6a70b0")
	# The thundercloud it rides.
	var ring := []
	for i in 9:
		var a := TAU * float(i) / 9.0
		ring.append([Vector3(cos(a) * 0.44, 0.2 + 0.05 * sin(a * 3.0), sin(a) * 0.4), 0.2 + 0.03 * cos(a * 4.0)])
	_puffs(s, ring, cloud, cloud_low)
	_puffs(s, [[Vector3(0.1, 0.12, 0.1), 0.2], [Vector3(-0.2, 0.14, 0.0), 0.2]], cloud, cloud_low)
	s.bone("tail", "body", Vector3(0.1, 0.2, -0.45))
	_puffs(s, [[Vector3(0.12, 0.2, -0.56), 0.15], [Vector3(0.24, 0.24, -0.7), 0.11], [Vector3(0.36, 0.32, -0.78), 0.07]], cloud, cloud_low, 8, 6)
	s.bone("chest", "body", Vector3(0, 0.4, 0))
	var robe := []
	for k: Array in [[1.0, 0.16], [0.92, 0.24], [0.78, 0.29], [0.6, 0.32], [0.42, 0.37], [0.28, 0.42], [0.2, 0.42]]:
		robe.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.9), "col": navy.lerp(dark, clampf((0.9 - float(k[0])) * 1.5, 0.0, 1.0))})
	var skin := s.tris()
	s.loft(robe, 24)
	# The stole, a sun on each end.
	s.cling(skin)
	var rc := Vector3(0, 0.6, 0)
	var rr := Vector3(0.34, 0.42, 0.31)
	for side: float in [-1.0, 1.0]:
		s.patch(rc, rr, side * 20, 0, PackedVector2Array([Vector2(-0.16, 0.62), Vector2(0.16, 0.62), Vector2(0.17, 0.3), Vector2(0.18, 0.0), Vector2(0.19, -0.3), Vector2(0.2, -0.56), Vector2(0.0, -0.68), Vector2(-0.2, -0.56), Vector2(-0.19, -0.3), Vector2(-0.18, 0.0), Vector2(-0.17, 0.3)]), gold, gold_low, 0.014, 2)
		s.patch(rc, rr, side * 20, 0, T.circle(0.095, -1.0, 10), Color("c83c5c"), Color("8c2450"), 0.03, 1)
	s.patch(rc, rr, 180, 2, T.star(8, 0.42, 0.24), gold, gold_low, 0.016, 2)
	s.patch(rc, rr, 180, 2, T.circle(0.17, -1.0, 14), Color("c83c5c"), Color("8c2450"), 0.024, 1)
	s.cling()
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.24, 0.9, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		var wrist := sh + Vector3(side * 0.24, -0.24, 0.16)
		s.limb([sh, sh.lerp(wrist, 0.5) + Vector3(side * 0.03, 0.0, 0), wrist], [Vector2(0.1, 0.1), Vector2(0.115, 0.115), Vector2(0.15, 0.15)], [navy, navy, dark], 12, Vector3.BACK)
		s.ring(wrist, wrist - sh, 0.15, 0.024, gold, gold_low, 16, 5)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + (wrist - sh).normalized() * 0.13, Vector3(0.08, 0.08, 0.08), Color("8a78b8"), Color("5a4a8c"), 10, 7)
		if side < 0.0:
			_sun_staff(s, wrist + (wrist - sh).normalized() * 0.15 + Vector3(0, 0, 0.03), gold, gold_low)
	s.bone("head", "chest", Vector3(0, 0.98, 0))
	var c := Vector3(0, 1.32, 0.0)
	s.ball(c + Vector3(0, 0.0, -0.06), Vector3(0.47, 0.43, 0.42), navy.lightened(0.06), dark, 22, 12)
	# A cowl falling over the shoulders.
	s.loft([{"c": Vector3(0, 1.12, -0.03), "u": Vector3(0.38, 0, 0), "w": Vector3(0, 0, 0.33), "col": navy}, {"c": Vector3(0, 1.0, -0.01), "u": Vector3(0.38, 0, 0), "w": Vector3(0, 0, 0.32), "col": navy},
		{"c": Vector3(0, 0.9, 0.0), "u": Vector3(0.42, 0, 0), "w": Vector3(0, 0, 0.36), "col": dark}, {"c": Vector3(0, 0.86, 0.0), "u": Vector3(0.4, 0, 0), "w": Vector3(0, 0, 0.34), "col": dark}, {"c": Vector3(0, 0.9, 0.0), "u": Vector3(0.24, 0, 0), "w": Vector3(0, 0, 0.2), "col": dark}], 22)
	s.ring(Vector3(0, 0.875, 0), Vector3.UP, 0.412, 0.022, gold, gold_low, 28, 5, 0.86)
	var fc := c + Vector3(0, -0.03, 0.1)
	var fr := Vector3(0.36, 0.32, 0.33)
	s.ball(fc, fr, Color("2c1f48"), Color("4a3474"), 18, 10)
	s.ring(c + Vector3(0, -0.02, 0.2), Vector3(0, 0.1, 1), 0.37, 0.05, gold, gold_low, 28, 7, 0.9)
	s.eyes("head", fc, fr, 24, 2, 0.115, Color("f09a18"), Color("fff08a"), "angry", Color("1c1236"))
	s.paint(T.GLOW)
	s.line_on(fc, fr, 0, -24, T.arc(0.13, 0.12), 0.014, Color("ffc848"))
	s.ball(c + Vector3(0, 0.36, 0.23), Vector3(0.05, 0.065, 0.04), Color("8ce4ff"), Color("3aa8f0"), 10, 7)
	s.paint(T.LIT)
	s.bone("sway_hood", "head", c + Vector3(0, 0.36, -0.12))
	s.tube([c + Vector3(0, 0.26, -0.12), c + Vector3(0, 0.46, -0.16), c + Vector3(0.02, 0.62, -0.28), c + Vector3(0.05, 0.66, -0.44), c + Vector3(0.08, 0.58, -0.56)], [Vector2(0.3, 0.33), Vector2(0.17, 0.19), Vector2(0.1, 0.1), Vector2(0.06, 0.06), Vector2(0.02, 0.02)], [navy.lightened(0.04), navy, navy, dark, dark], 14)
	s.ball(c + Vector3(0.08, 0.55, -0.57), Vector3.ONE * 0.065, gold.lightened(0.2), gold_low, 10, 7)


static func _sun_staff(s: T, grip: Vector3, gold: Color, gold_low: Color) -> void:
	var up := Vector3(-0.12, 1, 0.1).normalized()
	s.gloss(0.5)
	s.tube([grip - up * 0.42, grip - up * 0.4, grip + up * 0.55], [Vector2(0.02, 0.02), Vector2(0.032, 0.032), Vector2(0.03, 0.03)], [Color("6a3c50"), Color("8a4a5c")], 8)
	s.ball(grip - up * 0.42, Vector3.ONE * 0.05, gold, gold_low, 8, 6)
	var c := grip + up * 0.76
	_shard(s, c, Vector3.RIGHT, up, 0.17, 0.04, PI * 0.62, PI * 2.38, gold, 14)
	_rays(s, c, Vector3.RIGHT, up, 0.185, 9, 0.12, 0.08, 0.035, gold.lightened(0.2), gold, gold.lightened(0.1), gold_low, PI * 0.72, PI * 2.28, 0.035)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(c, Vector3(0.085, 0.085, 0.085), Color("a8ecff"), Color("48b0ff"), 12, 8)
	s.paint(T.LIT)


## A serpent's length: a scaled tube on `names` with a paler, ribbed belly along `front`
## (keys: [point, radius, belly's direction]). Returns the smooth line it follows.
static func _serpent(s: T, names: Array, parent: String, keys: Array, steps: int, top: Color, end: Color, belly: Color, belly_low: Color, sides := 14) -> Array:
	var line := _smooth(keys, steps)
	var path := []
	var radii := []
	var tones := []
	var front := []
	var ribs := []
	var pale := []
	for i in line.size():
		var row: Array = line[i]
		var p: Vector3 = row[0]
		var w: float = row[1]
		var t := float(i) / float(line.size() - 1)
		path.append(p)
		radii.append(Vector2(w, w))
		tones.append(top.lerp(end, t))
		front.append(p + (row[2] as Vector3).normalized() * w * 0.47)
		var rib := w * (0.66 if i % 2 == 0 else 0.6)
		ribs.append(Vector2(rib, rib))
		pale.append(belly.lerp(belly_low, t * 0.6) if i % 2 == 0 else belly_low)
	s.flex(names, parent, path, radii, tones, sides, Vector3(0.2, 0.3, 1).normalized())
	# Deeper along the back, with a shimmer of scales.
	var skin: int = s.verts.size() - path.size() * (sides + 1)
	for i in path.size():
		var row: Array = line[i]
		for j in sides + 1:
			var v := skin + i * (sides + 1) + j
			var back := clampf(-(s.verts[v] - (row[0] as Vector3)).normalized().dot((row[2] as Vector3).normalized()), 0.0, 1.0)
			var tone: Color = s.cols[v]
			tone = tone.lerp(end.darkened(0.12), back * 0.75)
			s.cols[v] = tone.lightened(0.09) if (i + j % sides) % 2 == 0 else tone
	var first: int = s.verts.size()
	s.tube(front, ribs, pale, 10, Vector3(0.2, 0.3, 1).normalized())
	s._stamp()
	for i in path.size():
		var f := float(i) * float(names.size()) / float(path.size() - 1) - 0.5
		var k := clampi(int(floor(f)), 0, names.size() - 1)
		for j in 11:
			s._ba[first + i * 11 + j] = s._index[names[k]]
			s._bb[first + i * 11 + j] = s._index[names[mini(k + 1, names.size() - 1)]]
			s._bw[first + i * 11 + j] = clampf(f - float(k), 0.0, 1.0)
	return line


func gold_dragon(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff2b8")
	s.rim_amount = 0.5
	var gold := Color("e0920e")
	var deep := Color("a04c0c")
	var cream := Color("f2d48c")
	var cream_low := Color("d49a48")
	var crimson := Color("c02838")
	var flame := Color("f07a30")
	var horn := Color("dcb878")
	s.gloss(0.25)
	# The trunk, then the long coil that sweeps round to the plumed tail.
	var line := _serpent(s, ["chest"], "body", [[Vector3(0, 0.66, -0.04), 0.3, Vector3(0, -0.4, 1)], [Vector3(0, 0.95, -0.12), 0.43, Vector3(0, 0, 1)], [Vector3(0, 1.35, -0.12), 0.44, Vector3(0, 0, 1)], [Vector3(0, 1.72, -0.02), 0.36, Vector3(0, 0, 1)], [Vector3(0, 2.05, 0.08), 0.31, Vector3(0, -0.1, 1)]], 12, gold, deep, cream, cream_low, 16)
	var coil := _serpent(s, ["seg1", "seg2", "seg3", "seg4", "seg5"], "body", [[Vector3(0, 0.8, -0.08), 0.4, Vector3(0, -0.2, 1)], [Vector3(0.16, 0.44, 0.1), 0.39, Vector3(-0.25, -0.35, 1)], [Vector3(0.7, 0.36, 0.1), 0.34, Vector3(0.2, -0.5, 1)], [Vector3(1.0, 0.42, -0.4), 0.3, Vector3(1, -0.55, 0.2)], [Vector3(0.55, 0.5, -0.88), 0.27, Vector3(0.3, -0.6, -1)], [Vector3(-0.2, 0.52, -0.95), 0.235, Vector3(-0.2, -0.6, -1)], [Vector3(-0.85, 0.58, -0.62), 0.2, Vector3(-1, -0.5, -0.4)], [Vector3(-1.12, 0.92, -0.18), 0.155, Vector3(-1, -0.4, 0)], [Vector3(-1.02, 1.35, 0.0), 0.11, Vector3(-1, 0, 0)], [Vector3(-0.98, 1.62, -0.08), 0.06, Vector3(-1, 0, 0)]], 30, gold, gold.lerp(deep, 0.6), cream, cream_low, 12)
	s.gloss(0.0)
	# The mane down the spine.
	for i in range(1, 11):
		var row: Array = coil[i * 3 - 1]
		s.bone("seg%d" % clampi(int(float(i * 3 - 1) / 30.0 * 5.0) + 1, 1, 5))
		var out := -(row[2] as Vector3).normalized()
		s.tuft((row[0] as Vector3) + out * float(row[1]) * 0.8, out, Vector3(-0.2, 0.2, -0.2), 0.36 - i * 0.012, Vector2(0.13, 0.05), crimson, flame, Vector3(0.6, 0, 0.8), 4, 6)
	s.bone("seg5")
	for i in 7:
		var a := (float(i) - 3.0) * 0.36
		s.tuft(Vector3(-0.98, 1.55, -0.07), Vector3(sin(a), cos(a), -0.1), Vector3(-0.15, 0.15, 0), 0.62 - absf(a) * 0.16, Vector2(0.1, 0.05), crimson, flame if i % 2 == 0 else Color("ffc44a"), Vector3.BACK, 5, 6)
	s.bone("chest")
	for i in 4:
		var row: Array = line[2 + i * 2]
		s.tuft((row[0] as Vector3) + Vector3(0, 0, -float(row[1]) * 0.85), Vector3(0, 0.6, -1), Vector3(0, 0.1, 0), 0.4, Vector2(0.1, 0.13), crimson, flame, Vector3.RIGHT, 4, 6)
	# The sun it was crowned with.
	s.bone("sway_sun", "chest", Vector3(0, 1.7, -0.35))
	var hub := Vector3(0, 2.3, -0.5)
	s.gloss(0.5)
	s.ring(hub, Vector3.BACK, 0.82, 0.06, Color("f0b030"), deep, 32, 5)
	s.gloss(0.0)
	_rays(s, hub, Vector3.RIGHT, Vector3.UP, 0.85, 20, 0.42, 0.24, 0.1, Color("ffd050"), Color("e88a1c"), flame, crimson, PI * 0.5, PI * 2.5, 0.05)
	s.paint(T.GLOW)
	s.ring(hub, Vector3.BACK, 0.7, 0.026, Color("ffc848"), Color("ff9a28"), 32, 4)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.36, 1.55, 0.02)
		s.bone("arm_" + _tag(side), "chest", sh)
		var el := sh + Vector3(side * 0.32, -0.22, 0.02)
		var wrist := el + Vector3(side * 0.06, 0.1 if side > 0.0 else -0.12, 0.34)
		s.limb([sh, el, wrist], [Vector2(0.19, 0.19), Vector2(0.14, 0.14), Vector2(0.12, 0.12)], [gold, gold, gold.lerp(deep, 0.35)], 12, Vector3.UP)
		for k in 3:
			s.tuft(el + Vector3(side * 0.02, 0.03 - k * 0.04, -0.06 + k * 0.05), Vector3(side * 0.8, 0.5 - k * 0.3, -0.7), Vector3(0, 0.2, 0), 0.3, Vector2(0.05, 0.07), crimson, flame, Vector3.UP, 4, 6)
		s.gloss(0.6)
		s.ring(el.lerp(wrist, 0.62), wrist - el, 0.135, 0.035, Color("f8cc50"), deep, 12, 5)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(0, 0, 0.06), Vector3(0.14, 0.11, 0.14), gold, deep, 10, 6)
		if side > 0.0:
			for k in 4:
				var a := (float(k) - 1.5) * 0.85
				s.spike(wrist + Vector3(sin(a) * 0.12, 0.03, 0.08 + cos(a) * 0.1), Vector3(sin(a) * 0.6, 0.5, cos(a) * 0.6), Vector3(-sin(a) * 0.4, 0.5, -cos(a) * 0.4), 0.17, 0.045, gold, horn, 4, 6)
			s.paint(T.GLOW)
			s.ball(wrist + Vector3(0, 0.26, 0.08), Vector3.ONE * 0.17, Color("c8f4ff"), Color("44b4f4"), 14, 8)
			s.paint(T.LIT)
		else:
			_claws(s, wrist + Vector3(0, -0.02, 0.15), Vector3(0, -0.45, 1).normalized(), 0.09, 0.18, 0.045, horn, 4)
	# The head.
	s.bone("head", "chest", Vector3(0, 2.02, 0.06))
	var hc := Vector3(0, 2.4, 0.18)
	var hr := Vector3(0.52, 0.44, 0.47)
	s.gloss(0.2)
	s.ball(hc, hr, gold.lightened(0.08), gold.lerp(deep, 0.45), 22, 12)
	var sc := hc + Vector3(0, -0.14, 0.42)
	s.ball(sc, Vector3(0.33, 0.19, 0.34), gold.lightened(0.1), gold, 20, 10)
	for side: float in [-1.0, 1.0]:
		s.ball(sc + Vector3(side * 0.13, 0.08, 0.26), Vector3(0.1, 0.08, 0.09), gold.lightened(0.16), gold, 10, 6)
	s.gloss(0.0)
	s.bone("jaw", "head", hc + Vector3(0, -0.24, 0.14))
	s.ball(sc + Vector3(0, -0.14, -0.04), Vector3(0.28, 0.11, 0.31), cream, cream_low, 16, 7)
	s.paint(T.UNLIT)
	s.ball(sc + Vector3(0, -0.09, -0.02), Vector3(0.265, 0.07, 0.3), Color("a02c40"), Color("5a1428"), 12, 5)
	s.paint(T.LIT)
	for i in 5:
		var a := (float(i) - 2.0) * 0.55
		s.tuft(sc + Vector3(sin(a) * 0.16, -0.2, 0.02 + cos(a) * 0.12), Vector3(sin(a) * 0.4, -1, 0.3), Vector3(0, 0.1, 0.25), 0.36 - absf(a) * 0.08, Vector2(0.07, 0.06), crimson, flame, Vector3.RIGHT, 5, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.135, 0.09, 0.335), Vector3(0.035, 0.026, 0.02), Color("6a2a14"), Color("6a2a14"), 8, 5)
		s.paint(T.LIT)
		s.spike(sc + Vector3(side * 0.21, -0.1, 0.2), Vector3(side * 0.08, -1, 0.1), Vector3.ZERO, 0.17, 0.045, horn, Color.WHITE, 3)
		s.spike(sc + Vector3(side * 0.09, -0.13, 0.28), Vector3(0, -1, 0.1), Vector3.ZERO, 0.09, 0.03, horn, Color.WHITE, 2)
		# Stag's horns.
		var a0 := hc + Vector3(side * 0.2, 0.34, -0.08)
		var a1 := a0 + Vector3(side * 0.16, 0.3, -0.1)
		var a2 := a1 + Vector3(side * 0.22, 0.26, -0.02)
		s.limb([a0, a1, a2, a2 + Vector3(-side * 0.02, 0.24, 0.02)], [Vector2(0.085, 0.085), Vector2(0.07, 0.07), Vector2(0.055, 0.055), Vector2(0.015, 0.015)], [deep, horn.darkened(0.15), horn, Color.WHITE], 9, Vector3.BACK)
		s.spike(a1, Vector3(-side * 0.1, 1, 0.3), Vector3(0, 0, -0.1), 0.3, 0.055, horn.darkened(0.1), Color.WHITE, 4)
		s.spike(a2, Vector3(side, 0.35, 0.1), Vector3(0, 0.4, 0), 0.24, 0.048, horn, Color.WHITE, 4)
		s.bone("ear_" + _tag(side), "head", hc + Vector3(side * 0.44, 0.12, -0.08))
		var at := Transform3D(Basis(Vector3(0, side, 0.0), Vector3(side, 0.3, -0.3).normalized(), Vector3(0.3 * side, 0, 1).normalized()), hc + Vector3(side * 0.4, 0.1, -0.06))
		s.plate(T.leaf(0.36, 0.11), at, 0.05, gold.lightened(0.1), deep, deep, 0.03)
		s.bone("sway_mane_" + _tag(side), "head", hc + Vector3(side * 0.36, 0, -0.2))
		for i in 6:
			var t := float(i) / 5.0
			s.tuft(hc + Vector3(side * lerpf(0.2, 0.42, minf(t * 1.6, 1.0)), lerpf(0.34, -0.26, t), -0.2), Vector3(side * lerpf(0.5, 1.0, t), lerpf(0.8, -0.65, t), -0.5), Vector3(side * 0.1, 0.35, 0), 0.52, Vector2(0.1, 0.14), crimson, flame if i % 2 == 0 else Color("ffc44a"), Vector3(0, -side, 0.3).normalized(), 5, 6)
		s.bone("sway_whisker_" + _tag(side), "head", sc + Vector3(side * 0.2, 0.06, 0.26))
		var w := sc + Vector3(side * 0.2, 0.04, 0.27)
		_curl(s, [w, w + Vector3(side * 0.24, 0.12, 0.12), w + Vector3(side * 0.52, 0.0, 0.1), w + Vector3(side * 0.7, -0.26, 0.02), w + Vector3(side * 0.9, -0.32, 0.0), w + Vector3(side * 1.02, -0.14, 0.02)], [0.046, 0.042, 0.036, 0.03, 0.022, 0.002], [flame, flame, crimson, crimson], 14, 6, Vector3.BACK)
		s.bone("head")
		for i in 3:
			s.tuft(hc + Vector3(side * (0.15 + i * 0.08), 0.27 + i * 0.01, 0.34 - i * 0.05), Vector3(side * 0.7, 0.75, 0.05), Vector3(0, 0.2, -0.3), 0.24, Vector2(0.05, 0.05), crimson, flame, Vector3.BACK, 4, 6)
	for i in 5:
		var a := (float(i) - 2.0) * 0.5
		s.tuft(hc + Vector3(sin(a) * 0.3, 0.16 - i % 2 * 0.2, -0.34), Vector3(sin(a) * 0.9, 0.5 - i % 2 * 0.7, -1), Vector3(0, 0.1, 0), 0.5, Vector2(0.16, 0.08), crimson, flame if i % 2 == 0 else Color("ffc44a"), Vector3(0, 0.5, -1).normalized(), 4, 6)
	s.eyes("head", hc, hr, 31, 5, 0.16, Color("0c5c7c"), Color("4ce0e8"), "angry", gold.lerp(deep, 0.55))
	s.paint(T.GLOW)
	s.ball(hc + Vector3(0, 0.27, 0.39), Vector3(0.075, 0.095, 0.05), Color("c8f4ff"), Color("44b4f4"), 10, 6)
	s.paint(T.LIT)


# --- the deepest hell ----------------------------------------------------------------------

## Tongues of fire standing round `at`.
static func _fire(s: T, at: Vector3, size: float, lean := Vector3(0, 0, -0.2), n := 6) -> void:
	s.paint(T.GLOW)
	for i in n + 1:
		var core := i == n
		var a := TAU * float(i) / float(n)
		var out := Vector3.ZERO if core else Vector3(cos(a), 0, sin(a))
		s.tuft(at + out * size * 0.17, Vector3(0, 1, 0) + lean + out * 0.42, Vector3(0, 0.25, 0) + lean * 0.4 - out * 0.3, size * (1.25 if core else 0.72), Vector2.ONE * size * (0.24 if core else 0.17), Color("ffb52e") if core else Color("ff5a1c"), Color("fff2a4") if core else Color("ffb43c"), Vector3.RIGHT, 4, 6 if core else 5)
	s.paint(T.LIT)


func hell_orc(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ff9a50")
	s.rim_amount = 0.5
	var skin := Color("5c5478")
	var shade := Color("352e50")
	var gold := Color("e8a432")
	var gold_low := Color("8c4a1c")
	var ivory := Color("e8dcc0")
	var cloth := Color("c8382c")
	var cloth_low := Color("801c2c")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.22, 0.36, -0.02)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.05, 0), hip + Vector3(side * 0.02, -0.15, 0.01), hip + Vector3(side * 0.03, -0.26, 0.02)], [Vector2(0.17, 0.17), Vector2(0.14, 0.14), Vector2(0.12, 0.12)], [skin, shade, shade], 8)
		s.ball(hip + Vector3(side * 0.03, -0.27, 0.07), Vector3(0.15, 0.1, 0.19), skin, shade, 9, 5)
		_claws(s, hip + Vector3(side * 0.03, -0.31, 0.21), Vector3.BACK, 0.09, 0.1, 0.04, ivory)
		s.gloss(0.5)
		s.ring(hip + Vector3(side * 0.03, -0.17, 0.01), Vector3.UP, 0.13, 0.035, gold, gold_low, 11, 4)
		s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	var c := Vector3(0, 0.8, -0.03)
	var r := Vector3(0.54, 0.42, 0.4)
	s.ball(Vector3(0, 0.52, 0), Vector3(0.36, 0.26, 0.32), skin, shade, 9, 5)
	s.ball(c, r, skin.lightened(0.05), shade, 18, 9)
	# Embers under the skin: forked cracks over the belly and down the back.
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		for k: Array in [[30, -14, [Vector2(0.42, 0.34), Vector2(0.3, 0.2), Vector2(0.22, 0.17), Vector2(0.1, 0.0), Vector2(0.0, -0.04), Vector2(-0.1, -0.2)]], [30, -14, [Vector2(0.22, 0.17), Vector2(0.2, 0.0), Vector2(0.27, -0.12)]], [152, 10, [Vector2(0.4, 0.3), Vector2(0.24, 0.16), Vector2(0.14, 0.14), Vector2(0.0, -0.04), Vector2(-0.1, -0.24), Vector2(-0.08, -0.44)]], [152, 10, [Vector2(0.14, 0.14), Vector2(0.12, -0.08), Vector2(0.2, -0.24)]]]:
			var crack := PackedVector2Array()
			for q: Vector2 in k[2]:
				crack.append(Vector2(q.x * side, q.y))
			s.line_on(c, r, float(k[0]) * side, k[1], crack, 0.021, Color("ff6a1c"))
	s.paint(T.LIT)
	var kilt := []
	for k: Array in [[0.5, 0.345], [0.42, 0.37], [0.3, 0.41], [0.22, 0.42]]:
		kilt.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.88), "col": cloth.lerp(cloth_low, (0.5 - float(k[0])) * 3.4)})
	s.loft(kilt, 18)
	for i in 9:
		var a := TAU * (float(i) + 0.5) / 9.0
		s.tuft(Vector3(cos(a) * 0.4, 0.25, sin(a) * 0.35), Vector3(cos(a) * 0.2, -1, sin(a) * 0.2), Vector3.ZERO, 0.14, Vector2(0.11, 0.03), cloth, cloth_low, Vector3(cos(a), 0, sin(a)), 3, 6)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.5, 0), Vector3.UP, 0.36, 0.05, gold, gold_low, 16, 4, 0.9)
	s.ball(Vector3(0, 0.49, 0.34), Vector3(0.12, 0.12, 0.05), gold.lightened(0.15), gold_low, 10, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.49, 0.385), Vector3(0.06, 0.06, 0.03), Color("ffe080"), Color("ff7a24"), 9, 6)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.52, 0.93, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.46, 0.14)
		s.limb([sh + Vector3(-side * 0.08, 0.02, 0), sh + Vector3(side * 0.12, -0.17, 0.02), wrist], [Vector2(0.18, 0.18), Vector2(0.17, 0.17), Vector2(0.15, 0.15)], [skin, skin, shade], 8, Vector3.BACK)
		s.gloss(0.5)
		var elbow := sh + Vector3(side * 0.13, -0.2, 0.03)
		s.tube([elbow.lerp(wrist, 0.3), elbow.lerp(wrist, 0.35), elbow.lerp(wrist, 0.95), wrist], [Vector2(0.15, 0.15), Vector2(0.19, 0.19), Vector2(0.18, 0.18), Vector2(0.14, 0.14)], [gold_low, gold, gold, gold_low], 9, Vector3.BACK)
		# Shoulder plates in two tiers, horned.
		s.ball(sh + Vector3(side * 0.03, 0.08, 0), Vector3(0.25, 0.17, 0.25), gold.lightened(0.1), gold_low, 11, 5)
		s.ball(sh + Vector3(side * 0.09, -0.02, 0), Vector3(0.23, 0.13, 0.23), gold, gold_low, 11, 5)
		s.gloss(0.0)
		s.spike(sh + Vector3(side * 0.12, 0.18, 0), Vector3(side * 0.5, 0.8, 0), Vector3(-side * 0.25, 0.3, 0), 0.26, 0.07, Color("3a2c40"), ivory, 4, 6)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.09, 0.04), Vector3(0.16, 0.14, 0.17), skin, shade, 9, 6)
		s.ball(wrist + Vector3(-side * 0.12, -0.06, 0.12), Vector3(0.06, 0.06, 0.08), skin, shade, 7, 4)
		if side < 0.0:
			_hell_axe(s, wrist + Vector3(-0.02, -0.1, 0.1))
	# The head sits low between the shoulders.
	s.bone("head", "chest", Vector3(0, 1.04, 0.12))
	var hc := Vector3(0, 1.27, 0.2)
	var hr := Vector3(0.43, 0.35, 0.37)
	s.ball(hc, hr, skin.lightened(0.1), shade.lightened(0.08), 20, 10)
	var jaw := hc + Vector3(0, -0.18, 0.1)
	var jr := Vector3(0.38, 0.19, 0.32)
	s.ball(jaw, jr, skin.lightened(0.05), shade, 14, 6)
	for side: float in [-1.0, 1.0]:
		# Bull's horns, banded with gold.
		var root := hc + Vector3(side * 0.3, 0.2, -0.04)
		var path := [root, root + Vector3(side * 0.22, 0.07, 0.0), root + Vector3(side * 0.38, 0.25, 0.04), root + Vector3(side * 0.36, 0.47, 0.12), root + Vector3(side * 0.27, 0.6, 0.18)]
		s.gloss(0.2)
		_curl(s, path, [0.13, 0.115, 0.09, 0.055, 0.003], [Color("3a2c40"), Color("6a5058"), ivory.darkened(0.12), ivory, Color.WHITE], 9, 9)
		s.gloss(0.5)
		s.ring(root.lerp(path[1], 0.75), (path[1] as Vector3) - root, 0.115, 0.03, gold, gold_low, 11, 4)
		s.gloss(0.0)
		s.bone("ear_" + _tag(side), "head", hc + Vector3(side * 0.38, 0.02, -0.04))
		var at := Transform3D(Basis(Vector3(0, side, 0.0), Vector3(side, -0.05, -0.3).normalized(), Vector3(0.3 * side, 0, 1).normalized()), hc + Vector3(side * 0.35, 0.0, -0.03))
		s.plate(T.leaf(0.3, 0.085), at, 0.05, skin.lightened(0.1), shade, shade, 0.03)
		s.bone("head")
		s.gloss(0.3)
		s.spike(jaw + Vector3(side * 0.2, 0.04, 0.27), Vector3(side * 0.4, 1, 0.12), Vector3(-side * 0.1, 0, -0.1), 0.17, 0.052, ivory, Color.WHITE, 4)
		s.gloss(0.0)
	s.ball(hc + Vector3(0, -0.06, 0.38), Vector3(0.11, 0.075, 0.07), skin.lightened(0.18), skin, 10, 6)
	s.eyes("head", hc, hr, 20, 4, 0.12, Color("d8480c"), Color("ffd84a"), "angry", shade)
	s.line_on(jaw, jr, 0, 14, T.arc(0.42, -0.1), 0.022, Color("1e1830"))
	s.bone("sway_mane", "head", hc + Vector3(0, 0.3, -0.05))
	_fire(s, hc + Vector3(0, 0.27, 0.02), 0.36, Vector3(0, 0, -0.25), 5)
	_fire(s, hc + Vector3(0, 0.14, -0.26), 0.34, Vector3(0, -0.1, -0.7), 4)
	_fire(s, hc + Vector3(0, -0.1, -0.36), 0.3, Vector3(0, -0.3, -0.9), 4)


static func _hell_axe(s: T, at: Vector3) -> void:
	var up := Vector3(-0.12, 0.55, 1).normalized()
	var wood := Color("4c2c34")
	s.tube([at - up * 0.3, at - up * 0.29, at + up * 0.72, at + up * 0.75], [Vector2(0.01, 0.01), Vector2(0.045, 0.045), Vector2(0.045, 0.045), Vector2(0.01, 0.01)], [wood, wood, wood.lightened(0.1), wood], 9)
	s.gloss(0.6)
	s.ball(at - up * 0.3, Vector3.ONE * 0.065, Color("e8a432"), Color("8c4a1c"), 9, 6)
	var side := Vector3(1, 0.1, 0).normalized()
	side = (side - up * side.dot(up)).normalized()
	var face := side.cross(up).normalized()
	# Two crescent blades, back to back; the plane of the blades holds the haft.
	for k: float in [1.0, -1.0]:
		var blade := PackedVector2Array()
		for i in 9:
			var a := lerpf(-1.15, 1.15, float(i) / 8.0)
			blade.append(Vector2(0.06 + cos(a) * 0.26, sin(a) * 0.34))
		blade.append(Vector2(0.07, 0.11))
		blade.append(Vector2(0.02, 0.0))
		blade.append(Vector2(0.07, -0.11))
		var x := face * k
		s.plate(blade, Transform3D(Basis(x, up, x.cross(up).normalized()), at + up * 0.52), 0.05, Color("a8a4bc"), Color("8a849e"), Color("f0ecf4"), 0.02)
	s.ball(at + up * 0.52, Vector3(0.09, 0.09, 0.09), Color("e8a432"), Color("8c4a1c"), 9, 6)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(at + up * 0.52 + side * 0.07, Vector3.ONE * 0.045, Color("ffe080"), Color("ff7a24"), 8, 5)
	s.ball(at + up * 0.52 - side * 0.07, Vector3.ONE * 0.045, Color("ffe080"), Color("ff7a24"), 8, 5)
	s.paint(T.LIT)


func abyss_ghost(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffb890")
	s.rim_amount = 0.5
	var pale := Color("ccb8d2")
	var mid := Color("b06898")
	var blood := Color("b8243a")
	var ember := Color("ff8a2c")
	var iron := Color("463c56")
	var gold := Color("e8a432")
	# A soul drawn out of its body: a great head, shoulders, and a wisp that burns away.
	var c := Vector3(0, 1.2, 0)
	var r := Vector3(0.5, 0.44, 0.46)
	var rings := []
	for k: Array in [[1.645, 0.02, 0.0], [1.62, 0.15, 0.0], [1.55, 0.28, 0.0], [1.42, 0.42, 0.0], [1.26, 0.495, 0.0], [1.1, 0.485, 0.08], [0.95, 0.41, 0.2], [0.85, 0.34, 0.3], [0.75, 0.33, 0.4], [0.62, 0.35, 0.55], [0.5, 0.33, 0.7]]:
		var t: float = k[2]
		rings.append({"c": Vector3(0, k[0], -0.05 * t), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.92), "col": pale.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(blood, t * 2.0 - 1.0)})
	var skin := s.tris()
	s.loft(rings, 24)
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.56, -0.03), Vector3(-0.03, 0.36, -0.04), Vector3(-0.04, 0.17, -0.06), Vector3(0.03, 0.0, -0.08), Vector3(0.2, -0.13, -0.1), Vector3(0.42, -0.14, -0.08), Vector3(0.6, 0.04, -0.04)], [Vector2(0.33, 0.31), Vector2(0.29, 0.27), Vector2(0.23, 0.22), Vector2(0.17, 0.17), Vector2(0.115, 0.115), Vector2(0.065, 0.065), Vector2(0.002, 0.002)], [mid.lerp(blood, 0.6), blood, blood, blood.lerp(ember, 0.35), blood.lerp(ember, 0.8), ember, Color("ffd050")], 14)
	s.bone("body")
	# Rags of flame round the hips.
	for i in 10:
		var a := TAU * float(i) / 10.0
		var out := Vector3(cos(a), 0, sin(a))
		s.bone(["sway_hem_a", "sway_hem_b"][i % 2], "body", Vector3(0, 0.6, 0))
		s.tuft(Vector3(out.x * 0.27, 0.6, out.z * 0.25 - 0.03), out * 0.75 + Vector3(0, -1, -0.1), Vector3(0, 0.3, 0), 0.36 if i % 2 == 0 else 0.25, Vector2(0.12, 0.05), blood, ember, out, 4, 6)
	# Sparks torn off the wisp.
	for k: Array in [["tail", Vector3(-0.2, 0.2, 0.0), Vector3(-0.8, -0.7, 0.2), 0.24], ["tail", Vector3(0.12, 0.2, 0.08), Vector3(0.7, -0.3, 0.6), 0.2], ["tail", Vector3(-0.06, 0.02, 0.05), Vector3(-0.5, -0.9, 0.4), 0.22], ["tail2", Vector3(0.18, -0.16, -0.08), Vector3(0.1, -1, 0), 0.18], ["tail2", Vector3(0.36, -0.1, -0.08), Vector3(0.4, 0.9, 0), 0.2]]:
		s.bone(k[0])
		s.tuft(k[1], (k[2] as Vector3).normalized(), Vector3(0.2, 0.35, 0), k[3], Vector2(0.075, 0.05), blood.lerp(ember, 0.4), Color("ffc040"), Vector3.BACK, 4, 6)
	s.bone("body")
	s.cling(skin)
	# Its face: hollow sockets with an ember in each, a wailing mouth full of fire.
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 27, 4, PackedVector2Array([Vector2(-0.33 * side, 0.14), Vector2(-0.3 * side, -0.16), Vector2(-0.12 * side, -0.35), Vector2(0.14 * side, -0.34), Vector2(0.31 * side, -0.14), Vector2(0.36 * side, 0.14), Vector2(0.3 * side, 0.4), Vector2(0.06 * side, 0.36), Vector2(-0.18 * side, 0.26)]), Color("241232"), Color("4a1838"), 0.012, 3)
	s.patch(c, r, 0, -28, T.circle(0.2, 0.2, 14), Color("4a1028"), Color("4a1028"), 0.012, 3)
	s.paint(T.GLOW)
	s.patch(c, r, 0, -31, PackedVector2Array([Vector2(-0.14, -0.06), Vector2(0.0, -0.13), Vector2(0.14, -0.06), Vector2(0.1, 0.08), Vector2(0.045, 0.0), Vector2(0.0, 0.14), Vector2(-0.05, 0.01), Vector2(-0.1, 0.1)]), Color("ffd850"), Color("ff6a20"), 0.02, 1)
	s.line_on(c, r, 0, 38, PackedVector2Array([Vector2(0.02, 0.24), Vector2(-0.05, 0.08), Vector2(0.05, -0.02), Vector2(-0.02, -0.2)]), 0.02, Color("ff6a1c"))
	s.line_on(c, r, 0, 38, PackedVector2Array([Vector2(0.04, -0.02), Vector2(0.17, 0.05), Vector2(0.24, -0.02)]), 0.016, Color("ff6a1c"))
	s.paint(T.LIT)
	s.eyes("body", c, r, 27, 4, 0.115, Color("f0480c"), Color("ffe25c"))
	s.cling()
	# The iron collar it was dragged down with.
	s.gloss(0.5)
	s.ring(Vector3(0, 0.83, -0.01), Vector3.UP, 0.35, 0.06, iron.lightened(0.25), iron, 24, 6, 0.92)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		s.spike(Vector3(cos(a) * 0.39, 0.83, sin(a) * 0.36 - 0.01), Vector3(cos(a), 0.05, sin(a)), Vector3.ZERO, 0.12, 0.042, iron, Color("e8dcc8"), 2, 6)
	s.ball(Vector3(0, 0.72, 0.36), Vector3(0.09, 0.1, 0.045), gold.lightened(0.1), Color("96521c"), 10, 6)
	s.gloss(0.0)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.715, 0.4), Vector3(0.022, 0.035, 0.012), Color("3a1828"), Color("3a1828"), 6, 4)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var h := Vector3(side * 0.29, 1.52, 0.02)
		_curl(s, [h + Vector3(-side * 0.05, -0.08, 0), h + Vector3(side * 0.13, 0.09, 0.0), h + Vector3(side * 0.22, 0.26, 0.03), h + Vector3(side * 0.17, 0.45, 0.08)], [0.115, 0.095, 0.06, 0.003], [Color("33243e"), Color("4a2c44"), gold.darkened(0.2), Color("ffd870")], 8, 8)
		var sh := Vector3(side * 0.3, 0.72, 0.04)
		s.bone("arm_" + _tag(side), "body", sh)
		var wrist := sh + Vector3(side * 0.34, 0.02, 0.22)
		s.limb([sh + Vector3(-side * 0.08, 0, 0), sh.lerp(wrist, 0.55) + Vector3(0, -0.05, 0), wrist], [Vector2(0.095, 0.095), Vector2(0.09, 0.09), Vector2(0.1, 0.1)], [mid, mid.lerp(pale, 0.6), pale], 10, Vector3.UP)
		s.gloss(0.5)
		s.ring(sh.lerp(wrist, 0.8), wrist - sh, 0.11, 0.045, iron.lightened(0.25), iron, 14, 6)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + (wrist - sh).normalized() * 0.08, Vector3(0.13, 0.11, 0.12), pale, mid.lerp(pale, 0.5), 11, 7)
		for k in 4:
			var u := float(k) - 1.5
			s.spike(wrist + Vector3(side * 0.09 + u * 0.05, 0.0, 0.13 - absf(u) * 0.02), Vector3(side * 0.35 + u * 0.3, -0.1, 1), Vector3(0, -0.7, 0), 0.17, 0.045, pale, blood, 4, 6)
		s.bone("sway_chain_" + _tag(side), "arm_" + _tag(side), sh.lerp(wrist, 0.8) + Vector3(0, -0.12, 0))
		s.gloss(0.5)
		var from := sh.lerp(wrist, 0.8) + Vector3(0, -0.18, 0)
		for k in 4 if side > 0.0 else 3:
			s.ring(from + Vector3(side * 0.01 * k, -0.1 * k, 0), Vector3.RIGHT if k % 2 == 0 else Vector3.BACK, 0.055, 0.02, iron.lightened(0.3), iron, 9, 4)
		s.gloss(0.0)
	# Hair of fire, streaming back.
	s.bone("sway_fire", "body", Vector3(0, 1.55, 0))
	_fire(s, Vector3(0, 1.55, 0.02), 0.4, Vector3(0, 0, -0.25))
	_fire(s, Vector3(0, 1.42, -0.26), 0.38, Vector3(0, -0.1, -0.7), 5)
	_fire(s, Vector3(0, 1.18, -0.42), 0.32, Vector3(0, -0.3, -0.9), 4)


func demon_ninja(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("ffb080")
	s.rim_amount = 0.45
	var skin := Color("d04a38")
	var shade := Color("8c2438")
	var ivory := Color("e4d8bc")
	var ivory_low := Color("bca280")
	var black := Color("342a40")
	var gold := Color("eaa82e")
	var gold_low := Color("96521c")
	var leaf := Color("ffa828")
	var red := Color("a82038")
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.16, 0.4, 0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.02, -0.18, 0.02), hip + Vector3(side * 0.02, -0.32, 0)], [Vector2(0.125, 0.125), Vector2(0.1, 0.1), Vector2(0.09, 0.09)], [skin, skin, shade], 8)
		s.ball(hip + Vector3(side * 0.02, -0.33, 0.05), Vector3(0.1, 0.07, 0.15), skin, shade, 10, 6)
		_claws(s, hip + Vector3(side * 0.02, -0.355, 0.17), Vector3.BACK, 0.06, 0.07, 0.028, ivory)
		for i in 6:
			var a := TAU * float(i) / 6.0
			s.tuft(hip + Vector3(side * 0.02 + cos(a) * 0.08, -0.14, 0.01 + sin(a) * 0.08), Vector3(cos(a) * 0.5, -1, sin(a) * 0.5), Vector3.ZERO, 0.17, Vector2(0.06, 0.02), red, leaf, Vector3(cos(a), 0, sin(a)), 2, 5)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	var c := Vector3(0, 0.66, 0)
	var r := Vector3(0.3, 0.32, 0.25)
	s.ball(c, r, skin, shade, 16, 9)
	s.paint(T.UNLIT)
	for i in 3:
		s.patch(c, r, 0, 12 - i * 22, PackedVector2Array([Vector2(-0.42, 0.13), Vector2(0, -0.02), Vector2(0.42, 0.13), Vector2(0.42, 0.04), Vector2(0, -0.12), Vector2(-0.42, 0.04)]), ivory, ivory, 0.008, 1)
	s.paint(T.LIT)
	# A skirt of black and gold feathers.
	for row in 2:
		for i in 11:
			var a := TAU * (float(i) + 0.5 * row) / 11.0
			var out := Vector3(cos(a), 0, sin(a))
			s.tuft(Vector3(out.x * 0.25, 0.5, out.z * 0.22), out * (0.62 - row * 0.08) + Vector3(0, -1, 0), Vector3.ZERO, 0.31 - row * 0.11, Vector2(0.09, 0.025), red if row == 0 else black, leaf if row == 0 else black.lightened(0.12), out, 3, 5)
	s.ring(Vector3(0, 0.51, 0), Vector3.UP, 0.265, 0.045, gold, gold_low, 19, 5, 0.88)
	for i in 7:
		var a := lerpf(0.35, PI - 0.35, float(i) / 6.0)
		s.spike(Vector3(cos(a) * 0.27, 0.88, sin(a) * 0.19 + 0.02), Vector3(cos(a) * 0.4, -0.8, sin(a) * 0.7), Vector3.ZERO, 0.12, 0.034, ivory, Color.WHITE, 3, 6)
	s.ring(Vector3(0, 0.9, 0.0), Vector3.UP, 0.22, 0.03, black, black.darkened(0.2), 18, 5)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.28, 0.84, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.26, 0.16)
		s.limb([sh + Vector3(-side * 0.04, 0, 0), sh + Vector3(side * 0.12, -0.12, 0.03), wrist], [Vector2(0.105, 0.105), Vector2(0.095, 0.095), Vector2(0.085, 0.085)], [skin, skin, shade], 8, Vector3.BACK)
		for i in 5:
			var a := TAU * float(i) / 5.0
			var out := Vector3(side * 0.9, cos(a) * 0.5 + 0.35, sin(a) * 0.6)
			s.tuft(sh + Vector3(side * 0.03, 0.05, 0), out, Vector3(side * 0.1, -0.5, 0), 0.22, Vector2(0.055, 0.03), red, leaf, Vector3.UP, 3, 5)
		s.gloss(0.5)
		s.ring(sh + Vector3(side * 0.15, -0.17, 0.06), wrist - sh, 0.1, 0.032, gold, gold_low, 11, 4)
		s.gloss(0.0)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.03, 0.05), Vector3(0.1, 0.09, 0.11), skin, shade, 9, 6)
		if side < 0.0:
			_tribal_spear(s, wrist + Vector3(-0.01, -0.03, 0.07), ivory, gold, black)
		else:
			# A round hide shield with a sun of teeth.
			var n := Vector3(0.45, 0.1, 1).normalized()
			var at := wrist + n * 0.16
			var x := Vector3.UP.cross(n).normalized()
			var y := n.cross(x)
			s.blob(at, x * 0.29, n * 0.075, y * 0.29, black, black.darkened(0.2), 16, 5)
			s.ring(at, n, 0.28, 0.035, gold, gold_low, 19, 5)
			for i in 6:
				var a := TAU * float(i) / 6.0 + 0.52
				s.spike(at + n * 0.055 + (x * cos(a) + y * sin(a)) * 0.1, x * cos(a) + y * sin(a), Vector3.ZERO, 0.13, 0.036, ivory, Color.WHITE, 2, 5)
			s.ball(at + n * 0.06, Vector3(0.085, 0.085, 0.085), gold.lightened(0.15), gold_low, 9, 6)
	# The great mask.
	s.bone("head", "chest", Vector3(0, 0.94, 0.02))
	var hc := Vector3(0, 1.27, 0.0)
	s.ball(hc, Vector3(0.35, 0.36, 0.33), skin, shade, 14, 8)
	var mc := Vector3(0, 1.25, 0.05)
	var mr := Vector3(0.4, 0.43, 0.36)
	var mask := []
	for k: Array in [[-0.98, 0.1], [-0.9, 0.42], [-0.72, 0.68], [-0.45, 0.86], [-0.1, 0.97], [0.25, 1.0], [0.55, 0.95], [0.78, 0.8], [0.92, 0.5], [0.96, 0.1]]:
		var h: float = k[0]
		var w: float = k[1]
		mask.append({"c": mc + Vector3(0, h * mr.y, 0.0), "u": Vector3(w * mr.x, 0, 0), "w": Vector3(0, 0, sqrt(maxf(1.0 - h * h * 0.95, 0.02)) * mr.z), "w2": Vector3(0, 0, 0.02), "col": ivory_low.lerp(ivory, clampf(h * 0.8 + 0.6, 0.0, 1.0))})
	var first := s.tris()
	s.loft(mask, 22)
	s.cling(first)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(mc, mr, side * 27, 8, T.circle(0.29, 0.33, 16), Color("2a1830"), Color("4c1c34"), 0.01, 2)
		# War paint.
		s.patch(mc, mr, side * 46, -16, PackedVector2Array([Vector2(-0.14, 0.09), Vector2(0.18, 0.18), Vector2(0.18, 0.08), Vector2(-0.14, -0.01)]), skin, skin, 0.01, 1)
		s.patch(mc, mr, side * 46, -30, PackedVector2Array([Vector2(-0.14, 0.09), Vector2(0.16, 0.18), Vector2(0.16, 0.08), Vector2(-0.14, -0.01)]), skin, skin, 0.01, 1)
	s.patch(mc, mr, 0, 40, PackedVector2Array([Vector2(0, 0.26), Vector2(-0.16, 0.04), Vector2(0, -0.2), Vector2(0.16, 0.04)]), skin, shade, 0.012, 1)
	# A grin of teeth.
	s.patch(mc, mr, 0, -32, PackedVector2Array([Vector2(-0.42, 0.2), Vector2(-0.18, 0.09), Vector2(0.18, 0.09), Vector2(0.42, 0.2), Vector2(0.3, -0.07), Vector2(0, -0.18), Vector2(-0.3, -0.07)]), Color("4a1428"), Color("4a1428"), 0.01, 2)
	for i in 5:
		var t := (float(i) - 2.0) * 0.14
		s.patch(mc, mr, 0, -32, PackedVector2Array([Vector2(t - 0.065, 0.085 + absf(t) * 0.2), Vector2(t + 0.065, 0.085 + absf(t) * 0.2), Vector2(t, -0.08 + absf(t) * 0.36)]), Color.WHITE, Color("f4ecd8"), 0.02, 1)
	s.paint(T.LIT)
	s.eyes("head", mc, mr, 27, 8, 0.115, Color("d8380c"), Color("ffd23c"), "angry", Color("4c1c34"))
	s.cling()
	for side: float in [-1.0, 1.0]:
		s.spike(mc + Vector3(side * 0.28, 0.3, 0.08), Vector3(side * 0.9, 0.35, 0.1), Vector3(-side * 0.25, 0.75, 0), 0.36, 0.085, black, gold, 6, 7)
		s.gloss(0.5)
		s.ring(mc + Vector3(side * 0.4, -0.16, -0.02), Vector3(1, 0, 0.2 * side), 0.075, 0.022, gold, gold_low, 11, 4)
		s.gloss(0.0)
	# The headdress.
	s.bone("sway_crest", "head", mc + Vector3(0, 0.34, -0.06))
	for row in 2:
		var n := 7 if row == 0 else 6
		for i in n:
			var t := float(i) / float(n - 1) * 2.0 - 1.0
			var a := t * 1.25
			var dir := Vector3(sin(a), cos(a), -0.12 - 0.12 * (1 - row))
			var length := (0.62 if row == 0 else 0.4) * (1.0 - 0.28 * t * t)
			s.tuft(mc + Vector3(sin(a) * 0.2, 0.24 + cos(a) * 0.12, -0.08 + row * 0.05), dir, Vector3(sin(a) * 0.12, -0.05, -0.12), length, Vector2(0.085, 0.024), [red if i % 2 == 0 else Color("e8501c"), black][row], [Color("ffb428") if i % 2 == 0 else Color("ff8a24"), ivory][row], Vector3.BACK, 4, 5)
	s.ring(mc + Vector3(0, 0.29, -0.05), Vector3(0, 1, 0.25), 0.29, 0.045, gold, gold_low, 19, 5, 0.95)


static func _tribal_spear(s: T, at: Vector3, ivory: Color, gold: Color, black: Color) -> void:
	var up := Vector3(-0.42, 0.8, 0.42).normalized()
	s.tube([at - up * 0.44, at - up * 0.42, at + up * 0.72], [Vector2(0.01, 0.01), Vector2(0.034, 0.034), Vector2(0.032, 0.032)], [Color("6a3a2c"), Color("6a3a2c"), Color("9a5c38")], 8)
	var x := up.cross(Vector3.RIGHT).normalized()
	s.gloss(0.4)
	s.plate(PackedVector2Array([Vector2(-0.05, 0), Vector2(-0.15, 0.13), Vector2(-0.09, 0.22), Vector2(0, 0.46), Vector2(0.09, 0.22), Vector2(0.15, 0.13), Vector2(0.05, 0)]), Transform3D(Basis(up.cross(x), up, up.cross(x).cross(up)), at + up * 0.7), 0.045, ivory, ivory.darkened(0.15), ivory.lightened(0.3), 0.025)
	s.ring(at + up * 0.7, up, 0.045, 0.026, gold, gold.darkened(0.4), 12, 5)
	s.gloss(0.0)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var out := x * cos(a) + x.cross(up) * sin(a)
		s.tuft(at + up * 0.64 + out * 0.03, out * 0.7 - up * 0.7, Vector3(0, -0.4, 0), 0.2, Vector2(0.04, 0.02), black if i % 2 == 0 else Color("d8421c"), gold, out, 4, 5)


func hell_dino(s: T) -> void:
	s.rig = "quad"
	s.strike = "spin"
	s.rim = Color("ffb070")
	s.rim_amount = 0.5
	var skin := Color("ea6a30")
	var low := Color("b03028")
	var shell := Color("46365c")
	var shell_low := Color("2a2040")
	var ivory := Color("f0e2c0")
	var belly := Color("f0c078")
	var c := Vector3(0, 0.72, -0.12)
	var r := Vector3(0.62, 0.52, 0.62)
	s.ball(c + Vector3(0, -0.12, 0.02), Vector3(0.52, 0.42, 0.54), skin, low, 14, 7)
	# A domed shell in plates, with fire between them.
	s.paint(T.GLOW)
	s.ball(c, r * 0.955, Color("ffb038"), Color("ff6a20"), 16, 8)
	s.paint(T.LIT)
	s.gloss(0.35)
	for row in 4:
		var n := [1, 6, 10, 12][row] as int
		for i in n:
			var pitch := [90.0, 56.0, 26.0, -3.0][row] as float
			var yaw := 360.0 * (float(i) + 0.5 * float(row % 2)) / float(n) + 180.0
			var face := absf(wrapf(yaw, -180.0, 180.0))
			if row == 3 and face < 46.0:
				continue
			var at := T.on_ball(c, r, yaw, pitch)
			var nn: Vector3 = at[1]
			var x := Vector3.UP.cross(nn)
			x = Vector3.RIGHT if x.length_squared() < 0.01 else x.normalized()
			var y := nn.cross(x)
			var w := [0.27, 0.245, 0.17, 0.155][row] as float
			var p: Vector3 = at[0]
			s.blob(p - nn * 0.05, x * w, nn * 0.1, y * [0.27, 0.19, 0.165, 0.15][row], shell.lightened(0.06), shell_low, 8, 4)
			var long := [0.5, 0.44, 0.36, 0.26][row] as float
			if row == 2 and face < 40.0:
				long = 0.2
			s.spike(p + nn * 0.02, nn + Vector3(0, 0.12, -0.15), Vector3(0, 0.05, -0.12), long, w * 0.42, Color("e8622a"), ivory, 3, 6)
	s.gloss(0.0)
	for k: Array in [["fl", 1, 0.22], ["fr", -1, 0.22], ["bl", 1, -0.42], ["br", -1, -0.42]]:
		var side := float(k[1])
		var hip := Vector3(side * 0.36, 0.4, k[2])
		s.bone("leg_" + String(k[0]), "body", hip)
		s.limb([hip + Vector3(-side * 0.04, 0.04, 0), hip + Vector3(side * 0.03, -0.18, 0.02), hip + Vector3(side * 0.04, -0.28, 0.02)], [Vector2(0.18, 0.18), Vector2(0.155, 0.155), Vector2(0.14, 0.14)], [skin, skin.lerp(low, 0.5), low], 8)
		s.ball(hip + Vector3(side * 0.04, -0.3, 0.06), Vector3(0.16, 0.1, 0.18), skin.lerp(low, 0.4), low, 10, 5)
		_claws(s, hip + Vector3(side * 0.04, -0.33, 0.19), Vector3.BACK, 0.09, 0.12, 0.046, ivory)
	# A mace of a tail.
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.55, -0.6), Vector3(0, 0.44, -0.86), Vector3(0.05, 0.46, -1.08), Vector3(0.1, 0.58, -1.24)], [Vector2(0.22, 0.22), Vector2(0.15, 0.15), Vector2(0.11, 0.11), Vector2(0.09, 0.09)], [skin, skin, low, low], 10)
	s.bone("tail2")
	var mace := Vector3(0.11, 0.66, -1.32)
	s.ball(mace, Vector3.ONE * 0.16, shell, shell_low, 11, 7)
	for k: Vector3 in [Vector3(1, 0.2, 0), Vector3(-1, 0.2, 0), Vector3(0, 1, 0), Vector3(0, 0.3, -1), Vector3(0.1, -0.8, -0.5)]:
		s.spike(mace + k.normalized() * 0.12, k, Vector3.ZERO, 0.17, 0.06, Color("e8622a"), ivory, 3, 6)
	# The face: all grin.
	s.bone("head", "body", Vector3(0, 0.62, 0.3))
	var hc := Vector3(0, 0.72, 0.52)
	var hr := Vector3(0.44, 0.36, 0.36)
	s.ball(hc, hr, skin.lightened(0.06), skin.lerp(low, 0.4), 22, 12)
	s.bone("jaw", "head", hc + Vector3(0, -0.12, 0.0))
	var jc := hc + Vector3(0, -0.21, 0.08)
	s.ball(jc, Vector3(0.42, 0.19, 0.36), belly, belly.lerp(low, 0.45), 18, 8)
	s.paint(T.UNLIT)
	s.ball(jc + Vector3(0, 0.075, 0.005), Vector3(0.395, 0.115, 0.34), Color("8a1c34"), Color("4a1028"), 16, 6)
	s.paint(T.LIT, 0.3)
	for i in 6:
		var a := (float(i) - 2.5) * 0.36
		var big := i == 0 or i == 5
		s.spike(jc + Vector3(sin(a) * 0.39, 0.09, cos(a) * 0.325), Vector3(sin(a) * 0.25, 1, cos(a) * 0.12), Vector3.ZERO, 0.2 if big else 0.115, 0.055 if big else 0.042, ivory, Color.WHITE, 3)
	s.bone("head")
	s.spike(hc + Vector3(0, 0.1, 0.33), Vector3(0, 0.55, 1), Vector3(0, 0.7, -0.2), 0.2, 0.07, shell, ivory, 5, 8)
	for side: float in [-1.0, 1.0]:
		s.spike(hc + Vector3(side * 0.31, 0.2, 0.02), Vector3(side, 0.35, 0.25), Vector3(-side * 0.25, 0.6, 0.35), 0.4, 0.1, shell, ivory, 7, 9)
	s.gloss(0.0)
	s.eyes("head", hc, hr, 31, 14, 0.12, Color("a83c08"), Color("ffe04a"), "angry", low)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 60, -4, PackedVector2Array([Vector2(-0.12, 0.06), Vector2(0.14, 0.1), Vector2(0.14, 0.02), Vector2(-0.12, -0.02)]), shell, shell, 0.008, 1)


func hell_wizard(s: T) -> void:
	s.rig = "biped"
	s.strike = "cast"
	s.rim = Color("ffc0b0")
	s.rim_amount = 0.45
	var rose := Color("cc3450")
	var deep := Color("701844")
	var cream := Color("f0c4a4")
	var black := Color("33283f")
	var black_low := Color("1e1628")
	var gold := Color("eaa82e")
	var gold_low := Color("96521c")
	# A skirt of tentacles, half of them on each leg.
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		var side := 1.0 if out.x > 0.0 else -1.0
		s.bone("leg_" + _tag(side), "body", Vector3(side * 0.12, 0.42, 0))
		var turn := Vector3(-out.z, 0, out.x) * (0.1 if i % 2 == 0 else -0.1)
		var path := [out * 0.14 + Vector3(0, 0.46, 0), out * 0.27 + Vector3(0, 0.26, 0), out * 0.4 + Vector3(0, 0.09, 0), out * 0.56 + turn * 0.6 + Vector3(0, 0.065, 0), out * 0.68 + turn * 1.6 + Vector3(0, 0.13, 0), out * 0.66 + turn * 2.4 + Vector3(0, 0.2, 0)]
		_curl(s, path, [0.14, 0.125, 0.105, 0.078, 0.055, 0.008], [deep, deep, rose, rose, rose.lightened(0.12), cream], 9, 7, Vector3(-out.z, 0, out.x))
		for k: Array in [[1.5, 0.042], [2.4, 0.036], [3.3, 0.03]]:
			var f: float = k[0]
			var p: Vector3 = (path[int(f)] as Vector3).lerp(path[int(f) + 1], f - floorf(f))
			var w: float = lerpf(0.105, 0.06, (f - 1.5) / 1.8)
			var up := (out * (0.8 if f < 2.0 else 0.25) + Vector3(0, 0.6, 0) + turn * 4.0).normalized()
			s.ball(p + up * w * 0.86, Vector3.ONE * float(k[1]), cream, cream.darkened(0.1), 6, 3)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	var robe := []
	for k: Array in [[1.0, 0.18], [0.92, 0.25], [0.78, 0.27], [0.64, 0.25], [0.52, 0.29], [0.42, 0.36], [0.34, 0.4], [0.32, 0.37], [0.36, 0.25]]:
		robe.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.9), "col": black.lerp(black_low, clampf((0.8 - float(k[0])) * 1.8, 0.0, 1.0))})
	s.loft(robe, 20)
	s.ring(Vector3(0, 0.34, 0), Vector3.UP, 0.39, 0.025, gold, gold_low, 20, 4, 0.9)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.63, 0), Vector3.UP, 0.255, 0.04, gold, gold_low, 19, 5, 0.9)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 0.63, 0.25), Vector3(0.06, 0.075, 0.035), Color("ffe080"), Color("ff6a24"), 9, 6)
	s.paint(T.LIT)
	# A high collar, open in front.
	for side: float in [-1.0, 1.0]:
		var collar := PackedVector2Array([Vector2(-0.15, 0), Vector2(-0.22, 0.2), Vector2(-0.12, 0.42), Vector2(0.02, 0.3), Vector2(0.14, 0.34), Vector2(0.17, 0.0)])
		var out := Vector3(side * 0.9, 0.0, -0.45).normalized()
		var x := Vector3.UP.cross(out).normalized()
		s.plate(collar, Transform3D(Basis(x, (Vector3.UP + out * 0.75).normalized(), x.cross((Vector3.UP + out * 0.75).normalized())), Vector3(side * 0.2, 0.88, -0.08)), 0.045, Color("c8302c"), black, gold, 0.0)
	for side: float in [-1.0, 1.0]:
		# Arms that end in a curl.
		var sh := Vector3(side * 0.24, 0.86, 0)
		s.bone("arm_" + _tag(side), "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.13, -0.09, 0.03)], [Vector2(0.115, 0.115), Vector2(0.15, 0.15)], [black, black_low], 11, Vector3.BACK)
		s.ring(sh + Vector3(side * 0.18, -0.125, 0.04), Vector3(side * 0.13, -0.09, 0.03), 0.125, 0.026, gold, gold_low, 11, 4)
		var w := sh + Vector3(side * 0.36, -0.16, 0.24)
		_curl(s, [sh + Vector3(side * 0.14, -0.1, 0.03), sh + Vector3(side * 0.29, -0.2, 0.12), w, w + Vector3(side * 0.03, 0.15, 0.1), w + Vector3(-side * 0.07, 0.25, 0.08), w + Vector3(-side * 0.13, 0.17, 0.05)], [0.105, 0.105, 0.088, 0.068, 0.052, 0.012], [deep, rose, rose, rose.lightened(0.1), rose.lightened(0.2), cream], 10, 7, Vector3(side, 0, -0.6).normalized())
		for k: Vector3 in [Vector3(-0.02, 0.0, 0.085), Vector3(0.035, 0.09, 0.13), Vector3(-0.02, 0.2, 0.135)]:
			s.ball(w + Vector3(side * k.x, k.y, k.z), Vector3.ONE * 0.034, cream, cream.darkened(0.1), 6, 3)
	# The great soft head, heavy at the back.
	s.bone("head", "chest", Vector3(0, 0.98, 0))
	var hc := Vector3(0, 1.33, 0.04)
	var hr := Vector3(0.46, 0.4, 0.41)
	s.gloss(0.35)
	s.ball(hc + Vector3(0, 0.2, -0.17), Vector3(0.44, 0.42, 0.44), rose.lightened(0.08), deep, 18, 9)
	s.ball(hc, hr, rose.lightened(0.08), rose.lerp(deep, 0.4), 20, 11)
	s.gloss(0.0)
	for k: Array in [[62, 40, 0.13], [40, 58, 0.09], [-55, 48, 0.12], [-75, 28, 0.09], [84, 16, 0.08]]:
		s.patch(hc, hr, k[0], k[1], T.circle(k[2], -1.0, 12), cream.lerp(rose, 0.45), cream.lerp(rose, 0.45), 0.012, 2)
	# Its beard of feelers.
	for i in 5:
		var t := float(i) - 2.0
		s.bone("sway_beard_%d" % i, "head", hc + Vector3(t * 0.12, -0.24, 0.32))
		var root := hc + Vector3(t * 0.125, -0.21, 0.31 - absf(t) * 0.05)
		var curl := 1.0 if t >= 0.0 else -1.0
		var long := 1.0 - absf(t) * 0.14
		_curl(s, [root, root + Vector3(t * 0.03, -0.14, 0.09) * long, root + Vector3(t * 0.06, -0.3, 0.08) * long, root + Vector3(t * 0.08 + curl * 0.05, -0.38, 0.13) * long, root + Vector3(t * 0.08 + curl * 0.11, -0.32, 0.17) * long], [0.09, 0.08, 0.062, 0.046, 0.008], [rose, rose, rose.lightened(0.1), cream.lerp(rose, 0.4), cream], 9, 7)
	for side: float in [-1.0, 1.0]:
		s.spike(hc + Vector3(side * 0.33, 0.24, 0.02), Vector3(side * 0.8, 0.7, 0.1), Vector3(-side * 0.3, 0.55, -0.1), 0.5, 0.11, black, gold, 7, 8)
		s.ring(hc + Vector3(side * 0.4, 0.305, 0.03), Vector3(side * 0.8, 0.75, 0.1), 0.095, 0.026, gold, gold_low, 11, 4)
		# Fins for ears.
		s.bone("ear_" + _tag(side), "head", hc + Vector3(side * 0.42, 0.0, -0.05))
		for k in 3:
			s.tuft(hc + Vector3(side * 0.41, 0.06 - k * 0.09, -0.06), Vector3(side, 0.45 - k * 0.45, -0.3), Vector3(0, 0.1, 0), 0.25 - 0.03 * k, Vector2(0.03, 0.07), deep, cream, Vector3.UP, 4, 6)
		s.bone("head")
	s.eyes("head", hc, hr, 29, 0, 0.135, Color("b8480c"), Color("ffe45a"), "angry", deep.lightened(0.05))
	# The third eye, where its beam is born.
	s.gloss(0.5)
	s.ring(hc + Vector3(0, 0.255, 0.335), Vector3(0, 0.62, 0.8), 0.085, 0.03, gold, gold_low, 16, 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(hc + Vector3(0, 0.255, 0.33), Vector3(0.075, 0.075, 0.05), Color("fff0a0"), Color("ff5a2c"), 9, 6)
	s.paint(T.LIT)


## A dragon's wing, ripped along its edge, on the wing bones.
static func _wing_torn(s: T, side: float, root: Vector3, span: float, tall: float, top: Color, low: Color, edge_col: Color, bone_col: Color, claw: Color, parent: String) -> void:
	var tag := _tag(side)
	var wrist := root + Vector3(side * span * 0.4, tall * 0.66, -span * 0.1)
	s.bone("wing_" + tag, parent, root)
	s.tube([root, root.lerp(wrist, 0.5) + Vector3(0, tall * 0.08, 0), wrist], [Vector2.ONE * span * 0.06, Vector2.ONE * span * 0.048, Vector2.ONE * span * 0.05], [bone_col], 8, Vector3.BACK)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	s.spike(wrist, Vector3(side * 0.1, 1, 0.1), Vector3(side * 0.35, 0, 0), tall * 0.3, span * 0.05, bone_col, claw, 5, 7)
	var tips := []
	for f in 5:
		var t := float(f) / 4.0
		var tip := root + Vector3(side * span * lerpf(1.0, 0.24, t), lerpf(tall * 0.62, -tall * 0.55, pow(t, 0.85)), -span * lerpf(0.2, 0.08, t))
		tips.append(tip)
		s.tube([wrist, wrist.lerp(tip, 0.5) + Vector3(0, tall * 0.09 * (1.0 - t), 0), tip], [Vector2.ONE * span * 0.034, Vector2.ONE * span * 0.022, Vector2.ONE * 0.004], [bone_col, bone_col, claw], 6, Vector3.BACK)
	tips.append(root + Vector3(side * span * 0.03, -tall * 0.3, -span * 0.02))
	s._stamp()
	var first: int = s.verts.size()
	var rips := [0.0, 0.2, 0.1, 0.42, 0.16, 0.3, 0.09, 0.0]
	for f in tips.size() - 1:
		var a: Vector3 = tips[f]
		var b: Vector3 = tips[f + 1]
		var base: int = s.verts.size()
		var steps := rips.size() - 1
		for i in steps + 1:
			var u := float(i) / float(steps)
			var rip: float = rips[i if f % 2 == 0 else steps - i]
			var edge := a.lerp(b, u).lerp(wrist, 0.14 * sin(PI * u) + rip * 0.75)
			for k in 4:
				var v := float(k) / 3.0
				var p := wrist.lerp(edge, v)
				p.z -= sin(PI * u) * sin(PI * v) * span * 0.05
				s.verts.append(p)
				s.norms.append(Vector3(0, 0.15, 1).normalized())
				s.cols.append(top.lerp(low, v * 1.4) if k < 3 else edge_col)
		for i in steps:
			for k in 3:
				var p := base + i * 4 + k
				s.idx.append_array([p, p + 4, p + 1, p + 1, p + 4, p + 5])
	s.soften(first, "wing_" + tag, "wing2_" + tag, Vector3(root.x, 0, 0), Vector3(wrist.x, 0, 0))
	s.bone(parent)


func abyss_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("ff7a50")
	s.rim_amount = 0.6
	var hide := Color("41334e")
	var dark := Color("1e1428")
	var ember := Color("f0561e")
	var crimson := Color("c02434")
	var bone := Color("e6d8ba")
	var gold := Color("eaa630")
	var gold_low := Color("8c481c")
	var plate := Color("8c2434")
	var c := Vector3(0, 1.22, -0.05)
	var r := Vector3(0.56, 0.62, 0.5)
	s.bone("chest", "body", Vector3(0, 0.8, 0))
	s.ball(c, r, hide, dark, 22, 12)
	s.patch(c, r, 0, -4, T.circle(0.62, 0.95, 22), plate, plate.darkened(0.3), 0.014, 4)
	for i in 4:
		s.line_on(c, r, 0, -8 - i * 15, T.arc(0.5 - i * 0.05, 0.06), 0.014, dark)
	# The burning heart and the cracks that run from it.
	var heart := T.on_ball(c, r, 0, 22)
	s.gloss(0.5)
	s.ring((heart[0] as Vector3) + (heart[1] as Vector3) * 0.01, heart[1], 0.215, 0.04, Color("6a2436"), dark, 20, 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.dome((heart[0] as Vector3) - (heart[1] as Vector3) * 0.02, heart[1], Vector3.UP, 0.2, 0.2, 0.1, Color("ff7a18"), Color("ff3a0c"), 16, 3)
	s.dome((heart[0] as Vector3) + (heart[1] as Vector3) * 0.03, heart[1], Vector3.UP, 0.12, 0.12, 0.09, Color("fff0a0"), Color("ffb030"), 14, 2)
	for k: Array in [[Vector2(-0.38, 0.05), Vector2(-0.52, 0.16), Vector2(-0.6, 0.08), Vector2(-0.78, 0.2)], [Vector2(0.38, 0.05), Vector2(0.52, 0.16), Vector2(0.6, 0.08), Vector2(0.78, 0.2)], [Vector2(-0.3, -0.26), Vector2(-0.4, -0.42), Vector2(-0.56, -0.44), Vector2(-0.62, -0.62)], [Vector2(0.3, -0.26), Vector2(0.4, -0.42), Vector2(0.56, -0.44), Vector2(0.62, -0.62)]]:
		s.line_on(c, r, 0, 22, PackedVector2Array(k), 0.022, Color("ff8a2c"))
	s.paint(T.LIT)
	# Tail with a barbed blade.
	var path := [Vector3(0, 0.88, -0.36), Vector3(0, 0.66, -0.7), Vector3(-0.08, 0.5, -1.06), Vector3(-0.26, 0.5, -1.4), Vector3(-0.44, 0.7, -1.66), Vector3(-0.52, 1.0, -1.78)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.34, 0.34), Vector2(0.27, 0.27), Vector2(0.2, 0.2), Vector2(0.145, 0.145), Vector2(0.1, 0.1), Vector2(0.06, 0.06)], [hide, hide, hide.lerp(dark, 0.4), dark, dark, dark], 14)
	for i in 5:
		var p: Vector3 = path[i]
		s.bone(["tail", "tail", "tail2", "tail2", "tail3"][i])
		s.spike(p + Vector3(0, [0.3, 0.24, 0.17, 0.12, 0.08][i], 0), Vector3(0, 1, -0.5), Vector3(0, 0, -0.2), 0.27 - i * 0.03, 0.09 - i * 0.01, crimson, bone, 4)
	s.bone("tail3")
	s.plate(PackedVector2Array([Vector2(-0.05, -0.1), Vector2(-0.26, -0.02), Vector2(-0.2, 0.2), Vector2(0, 0.62), Vector2(0.2, 0.2), Vector2(0.26, -0.02), Vector2(0.05, -0.1)]), Transform3D(Basis(Vector3.RIGHT, Vector3(-0.15, 1, -0.2).normalized(), Vector3(0, 0.2, 1).normalized()), Vector3(-0.52, 1.02, -1.78)), 0.07, bone, crimson, gold, 0.04)
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.4, 0.82, 0.0)
		s.bone("leg_" + _tag(side), "body", hip)
		s.ball(hip + Vector3(side * 0.06, -0.06, 0.03), Vector3(0.25, 0.3, 0.29), hide, dark, 12, 8)
		s.limb([hip + Vector3(side * 0.1, -0.22, 0.06), hip + Vector3(side * 0.12, -0.44, 0.02)], [Vector2(0.15, 0.15), Vector2(0.12, 0.12)], [hide, dark], 10)
		s.gloss(0.5)
		s.ring(hip + Vector3(side * 0.12, -0.4, 0.03), Vector3.UP, 0.13, 0.036, gold, gold_low, 12, 4)
		s.gloss(0.0)
		s.ball(hip + Vector3(side * 0.12, -0.5, 0.12), Vector3(0.18, 0.11, 0.25), hide, dark, 10, 6)
		_claws(s, hip + Vector3(side * 0.12, -0.53, 0.33), Vector3.BACK, 0.12, 0.17, 0.055, gold)
		var sh := Vector3(side * 0.5, 1.5, 0.08)
		s.bone("arm_" + _tag(side), "chest", sh)
		var el := sh + Vector3(side * 0.28, -0.26, 0.02)
		var wrist := el + Vector3(side * 0.04, -0.14, 0.32)
		s.limb([sh, el, wrist], [Vector2(0.18, 0.18), Vector2(0.15, 0.15), Vector2(0.13, 0.13)], [hide, hide, dark], 11, Vector3.UP)
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.06, 0.08, 0), Vector3(0.24, 0.17, 0.24), gold.lightened(0.08), gold_low, 10, 6)
		s.tube([el.lerp(wrist, 0.15), el.lerp(wrist, 0.2), el.lerp(wrist, 0.85), el.lerp(wrist, 0.9)], [Vector2(0.12, 0.12), Vector2(0.18, 0.18), Vector2(0.165, 0.165), Vector2(0.11, 0.11)], [gold_low, gold, gold, gold_low], 12, Vector3.UP)
		s.gloss(0.0)
		for k in 3:
			s.spike(sh + Vector3(side * (0.02 + k * 0.08), 0.22 - k * 0.05, 0), Vector3(side * (0.2 + k * 0.35), 1, -0.1), Vector3(side * 0.1, 0, 0), 0.26 - k * 0.04, 0.055, dark, bone, 4, 7)
		s.bone("hand_" + _tag(side), "arm_" + _tag(side), wrist)
		s.ball(wrist + Vector3(0, 0, 0.06), Vector3(0.15, 0.12, 0.15), hide, dark, 9, 6)
		_claws(s, wrist + Vector3(0, -0.03, 0.16), Vector3(0, -0.4, 1).normalized(), 0.1, 0.2, 0.05, gold, 4)
		_wing_torn(s, side, Vector3(side * 0.28, 1.62, -0.38), 1.95, 1.65, crimson, Color("6e1838"), ember, dark, bone, "chest")
	s.bone("chest")
	for i in 3:
		s.spike(Vector3(0, 1.7 - i * 0.28, -0.44 - i * 0.07), Vector3(0, 0.7, -1), Vector3(0, 0.1, -0.1), 0.34, 0.11, crimson, bone, 4)
	# The neck and the crowned head.
	s.bone("neck", "chest", Vector3(0, 1.66, 0.04))
	s.tube([Vector3(0, 1.5, 0.0), Vector3(0, 1.78, 0.1), Vector3(0, 2.02, 0.18)], [Vector2(0.38, 0.38), Vector2(0.3, 0.3), Vector2(0.3, 0.3)], [hide], 14)
	s.bone("head", "neck", Vector3(0, 1.94, 0.14))
	var hc := Vector3(0, 2.24, 0.24)
	var hr := Vector3(0.52, 0.43, 0.47)
	s.ball(hc, hr, hide.lightened(0.08), dark.lightened(0.05), 22, 12)
	var sc := hc + Vector3(0, -0.12, 0.38)
	s.ball(sc, Vector3(0.35, 0.2, 0.36), hide.lightened(0.12), hide, 20, 10)
	# Horns down the nose and brows of bone.
	s.gloss(0.2)
	s.spike(sc + Vector3(0, 0.13, 0.24), Vector3(0, 0.8, 0.6), Vector3(0, 0.3, -0.45), 0.3, 0.085, dark, bone, 6, 8)
	s.spike(sc + Vector3(0, 0.17, 0.04), Vector3(0, 0.9, 0.4), Vector3(0, 0.2, -0.4), 0.19, 0.07, dark, bone, 5, 7)
	for side: float in [-1.0, 1.0]:
		_curl(s, [hc + Vector3(side * 0.06, 0.18, 0.45), hc + Vector3(side * 0.23, 0.27, 0.38), hc + Vector3(side * 0.42, 0.33, 0.22), hc + Vector3(side * 0.6, 0.47, 0.06)], [0.03, 0.055, 0.052, 0.003], [bone, bone, bone.darkened(0.2), bone.lightened(0.2)], 8, 7)
	s.gloss(0.0)
	s.bone("jaw", "head", hc + Vector3(0, -0.22, 0.12))
	s.ball(sc + Vector3(0, -0.16, -0.05), Vector3(0.31, 0.12, 0.34), plate.lightened(0.05), dark, 18, 8)
	s.paint(T.GLOW)
	s.ball(sc + Vector3(0, -0.1, -0.03), Vector3(0.29, 0.07, 0.32), Color("ffb02c"), Color("ff5a1c"), 14, 6)
	s.paint(T.LIT)
	for i in 4:
		var a := (float(i) - 1.5) * 0.62
		s.spike(sc + Vector3(sin(a) * 0.27, -0.1, -0.03 + cos(a) * 0.28), Vector3(sin(a) * 0.2, 1, 0.05), Vector3.ZERO, 0.12, 0.036, bone, Color.WHITE, 2, 6)
	for i in 3:
		s.spike(sc + Vector3((float(i) - 1.0) * 0.13, -0.24, 0.12), Vector3((float(i) - 1.0) * 0.3, -1, 0.35), Vector3(0, 0, 0.2), 0.24 if i == 1 else 0.17, 0.055, dark, bone, 4, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.GLOW)
		s.ball(sc + Vector3(side * 0.14, 0.1, 0.29), Vector3(0.04, 0.026, 0.024), Color("ff9a30"), Color("ff5a1c"), 8, 5)
		s.paint(T.LIT, 0.3)
		s.spike(sc + Vector3(side * 0.24, -0.09, 0.2), Vector3(side * 0.08, -1, 0.1), Vector3.ZERO, 0.23, 0.052, bone, Color.WHITE, 3)
		s.spike(sc + Vector3(side * 0.1, -0.13, 0.31), Vector3(0, -1, 0.1), Vector3.ZERO, 0.13, 0.036, bone, Color.WHITE, 2)
		# A crown of horns: two great ones, two pairs beneath.
		_curl(s, [hc + Vector3(side * 0.24, 0.26, -0.1), hc + Vector3(side * 0.46, 0.5, -0.22), hc + Vector3(side * 0.7, 0.76, -0.26), hc + Vector3(side * 0.72, 1.06, -0.16), hc + Vector3(side * 0.58, 1.32, -0.04)], [0.16, 0.13, 0.1, 0.06, 0.003], [dark, Color("6a4448"), bone.darkened(0.12), bone, Color.WHITE], 10, 9)
		s.spike(hc + Vector3(side * 0.4, 0.12, -0.12), Vector3(side, 0.35, -0.5), Vector3(0, 0.5, 0), 0.5, 0.1, dark, bone, 6, 8)
		s.spike(hc + Vector3(side * 0.42, -0.08, -0.06), Vector3(side, -0.05, -0.5), Vector3(0, 0.3, 0), 0.36, 0.08, dark, bone, 5, 7)
		s.gloss(0.0)
	s.crown(hc + Vector3(0, 0.32, -0.06), 0.27, 0.42, gold, gold_low, Color("ff4a2c"), 5)
	s.eyes("head", hc, hr, 31, 5, 0.135, Color("e0380c"), Color("ffe04a"), "angry", dark)
	s.bone("sway_mane", "neck", Vector3(0, 2.1, -0.2))
	for i in 7:
		var a := lerpf(-1.3, 1.3, float(i) / 6.0)
		s.paint(T.GLOW)
		s.tuft(hc + Vector3(sin(a) * 0.36, cos(a) * 0.22 - 0.1, -0.3), Vector3(sin(a) * 0.7, 0.35 + cos(a) * 0.3, -1), Vector3(0, 0.4, 0), 0.6, Vector2(0.13, 0.13), Color("ff4a1c"), Color("ffc83c"), Vector3.RIGHT, 5, 6)
	s.paint(T.LIT)
