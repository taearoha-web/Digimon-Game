extends RefCounted
## The poison swamp (หนองน้ำพิษมรณะ) and the thunder peaks (ภูผาสายฟ้าคำราม).
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["toxic_frog", "plague_bee", "venom_mush", "swamp_dino", "mud_fish", "toad_king",
	"volt_bunny", "volt_pigeon", "storm_ninja", "thunder_golem", "storm_wizard", "storm_dragon"]


# --- shared here -------------------------------------------------------------------------

## A place for a plate: standing at p, its y along `up`, its front toward `front`.
static func _at(p: Vector3, up: Vector3, front: Vector3) -> Transform3D:
	var y := up.normalized()
	var x := y.cross(front).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), p)


## Eyes at any places (bulging ones): each spot is [point, normal, side].
func _eyes_at(s: T, parent: String, spots: Array, size: float, iris: Color, iris_low: Color, mood := "cute", lid := Color("3a2c44"), wide := 0.86) -> void:
	var mid := Vector3.ZERO
	for e: Array in spots:
		mid += (e[0] as Vector3) / float(spots.size())
	s.bone("eyes", parent, mid)
	for e: Array in spots:
		var n: Vector3 = (e[1] as Vector3).normalized()
		s.paint(T.UNLIT, 0.0)
		s.eye(e[0], n, Vector3.UP, size, iris, iris_low, Color("1a1220"), wide)
		if mood != "cute":
			s.paint(T.LIT, 0.0)
			s._lid(e[0], n, size, wide, e[2], mood, lid)
	s.paint(T.LIT, 0.0)
	s.bone(parent)


## A round socket for a bulging eye, flat enough that the eye sits proud: gives its spot.
func _socket(s: T, b: Vector3, R: float, n: Vector3, side: float, top: Color, low: Color) -> Array:
	n = n.normalized()
	var x := Vector3.UP.cross(n).normalized()
	s.ball(b, Vector3(R, R * 0.96, R * 0.74), top, low, 16, 9, Basis(x, n.cross(x), n))
	return [b + n * R * 0.56, n, side]


## Balls that melt into one cloud, clump of moss or fur collar: [centre, radius].
func _puffs(s: T, list: Array, top: Color, low: Color, sides := 12, bands := 8) -> void:
	for p: Array in list:
		s.ball(p[0], Vector3(1.0, 0.92, 1.0) * float(p[1]), top, low, sides, bands)


## A drip of goo hanging from p.
func _drip(s: T, p: Vector3, length: float, r: float, top: Color, low: Color) -> void:
	s.limb([p, p + Vector3(0, -length * 0.55, 0), p + Vector3(0, -length, 0)], [Vector2(r, r) * 1.15, Vector2(r, r) * 0.6, Vector2(r, r) * 0.95], [top, top.lerp(low, 0.5), low], 8)


## A slice of the ellipsoid (c, r, turned) from t0 to t1 of its way down its own y.
func _slice(s: T, c: Vector3, turn: Basis, r: Vector3, t0: float, t1: float, top: Color, low: Color, sides := 18, steps := 4) -> void:
	var rings := []
	for i in steps + 1:
		var t := lerpf(t0, t1, float(i) / float(steps))
		var w := sin(PI * t) * (0.96 if i == 0 or i == steps else 1.0)
		rings.append({"c": c + turn.y * r.y * cos(PI * t), "u": turn.x * r.x * w, "w": turn.z * r.z * w, "col": top.lerp(low, float(i) / float(steps))})
	s.loft(rings, sides)


## A frog's foot: a flat palm and three toes with round pads, pointing along `yaw`.
func _webbed(s: T, at: Vector3, yaw: float, size: float, skin: Color, low: Color, pad: Color) -> void:
	var web := PackedVector2Array([Vector2(-0.35, 0), Vector2(0.35, 0), Vector2(0.72, 0.86), Vector2(0.3, 0.74), Vector2(0, 1.02), Vector2(-0.3, 0.74), Vector2(-0.72, 0.86)])
	for i in web.size():
		web[i] *= size
	var f := Vector3(sin(yaw), 0, cos(yaw))
	s.plate(web, _at(at + Vector3(0, size * 0.1, 0) - f * size * 0.1, f, Vector3.UP), size * 0.12, skin, low, low, size * 0.05)
	for k in 3:
		var a := yaw + (float(k) - 1.0) * 0.66
		var d := Vector3(sin(a), 0, cos(a))
		var reach := size * (1.05 if k == 1 else 1.0)
		s.tube([at + Vector3(0, size * 0.16, 0), at + d * reach * 0.6 + Vector3(0, size * 0.15, 0), at + d * reach + Vector3(0, size * 0.13, 0)], [Vector2.ONE * size * 0.17, Vector2.ONE * size * 0.11, Vector2.ONE * size * 0.1], [skin, skin, low], 6)
		s.ball(at + d * reach * 1.06 + Vector3(0, size * 0.15, 0), Vector3(1, 0.86, 1) * size * 0.2, pad.lightened(0.12), pad, 8, 5)


# --- the swamp ---------------------------------------------------------------------------

## กบพิษมรณะ: a poison dart frog, sun yellow with ink blotches and blue stockings, a skull on its back.
func toxic_frog(s: T) -> void:
	s.rig = "hop"
	s.rim = Color("fff0a0")
	s.rim_amount = 0.4
	var gold := Color("f2b01c")
	var amber := Color("d87a12")
	var ink := Color("2c2450")
	var blue := Color("3a7ce0")
	var navy := Color("2446a4")
	var bc := Vector3(0, 0.44, -0.12)
	var br := Vector3(0.47, 0.42, 0.48)
	s.gloss(0.35)
	s.ball(bc, br, gold, amber, 20, 12)
	s.gloss(0.0)
	s.patch(bc, br, 0, -4, T.circle(0.66, 0.8, 18), Color("bfd4ea"), Color("7fa4d4"), 0.008)
	for b: Array in [[168, 22, 0.2, 0.17], [-146, 4, 0.2, 0.2], [142, -8, 0.17, 0.2], [180, -26, 0.15, 0.12], [-116, 30, 0.14, 0.12]]:
		s.patch(bc, br, b[0], b[1], _blotch(b[2], b[3], float(b[0])), ink, ink, 0.007, 2)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.36, 0.34, -0.2)
		s.bone("leg_" + tag, "body", hip)
		s.gloss(0.35)
		var th := Vector3(side * 0.46, 0.32, -0.1)
		var tr := Vector3(0.2, 0.27, 0.33)
		s.ball(th, tr, blue.lightened(0.08), navy, 14, 9)
		s.limb([Vector3(side * 0.5, 0.2, -0.34), Vector3(side * 0.55, 0.12, -0.12), Vector3(side * 0.54, 0.08, 0.1)], [Vector2(0.12, 0.12), Vector2(0.1, 0.1), Vector2(0.09, 0.08)], [navy, blue, blue], 9)
		s.gloss(0.0)
		s.patch(th, tr, side * 70, 26, T.circle(0.3, 0.24, 10), ink, ink, 0.006, 2)
		s.patch(th, tr, side * 100, -4, T.circle(0.2, 0.2, 10), ink, ink, 0.006, 2)
		s.patch(th, tr, side * 36, 12, T.circle(0.18, 0.2, 10), ink, ink, 0.006, 2)
		_webbed(s, Vector3(side * 0.54, 0.0, 0.12), side * 0.42, 0.27, blue, navy, Color("f2a01c"))
		var sh := Vector3(side * 0.27, 0.46, 0.2)
		s.bone("arm_" + tag, "body", sh)
		s.gloss(0.35)
		s.limb([sh, sh + Vector3(side * 0.08, -0.2, 0.08), sh + Vector3(side * 0.04, -0.37, 0.16)], [Vector2(0.12, 0.12), Vector2(0.1, 0.1), Vector2(0.085, 0.085)], [blue.lightened(0.06), blue, navy], 9, Vector3.BACK)
		s.gloss(0.0)
		_webbed(s, sh + Vector3(side * 0.04, -0.46, 0.18), side * 0.25, 0.2, blue, navy, Color("f2a01c"))
	s.bone("head", "body", Vector3(0, 0.66, -0.05))
	var c := Vector3(0, 0.92, 0.06)
	var r := Vector3(0.62, 0.42, 0.52)
	s.gloss(0.35)
	var skin := s.tris()
	s.ball(c, r, gold.lightened(0.06), amber, 26, 15)
	var spots := []
	for side: float in [-1.0, 1.0]:
		spots.append(_socket(s, Vector3(side * 0.34, 1.25, 0.2), 0.25, Vector3(side * 0.3, 0.12, 1), side, gold.lightened(0.1), gold))
	s.gloss(0.0)
	s.cling(skin)
	# Ink blotches, none in the face.
	for b: Array in [[70, 22, 0.2, 0.17], [-74, 18, 0.21, 0.18], [102, 0, 0.19, 0.17], [-106, -4, 0.19, 0.17], [60, -8, 0.09, 0.09], [-57, -4, 0.08, 0.09], [6, 58, 0.2, 0.14], [130, 34, 0.15, 0.13], [-132, 34, 0.15, 0.13]]:
		s.patch(c, r, b[0], b[1], _blotch(b[2], b[3], float(b[0])), ink, ink, 0.006, 3)
	# The skull that warns whoever is behind it.
	s.patch(c, r, 180, 14, _skull(0.46), ink, ink, 0.007, 4)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, 180 + side * 11, 19, T.circle(0.125, 0.15, 10), gold.lightened(0.15), gold, 0.013, 2)
	s.patch(c, r, 180, 7.5, PackedVector2Array([Vector2(0, 0.06), Vector2(0.045, -0.03), Vector2(-0.045, -0.03)]), gold.lightened(0.1), gold, 0.013, 1)
	s.cling()
	s.line_on(c, r, 0, -10, PackedVector2Array([Vector2(-0.62, 0.2), Vector2(-0.5, 0.05), Vector2(-0.28, -0.03), Vector2(0, 0.0), Vector2(0.28, -0.03), Vector2(0.5, 0.05), Vector2(0.62, 0.2)]), 0.022, Color("5a2410"))
	s.cheeks(c, r, 42, -14, 0.12, Color("f2643c"))
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		var nose: Array = T.on_ball(c, r, side * 7, 14)
		s.ball(nose[0], Vector3(0.018, 0.014, 0.014), Color("6a2c10"), Color("6a2c10"), 6, 4)
		s.paint(T.LIT)
	# A drop of venom at the lip.
	s.paint(T.GLOW)
	var lip: Array = T.on_ball(c, r, 24, -15)
	_drip(s, (lip[0] as Vector3) + Vector3(0, 0.02, 0.01), 0.15, 0.036, Color("8af03c"), Color("5ad820"))
	s.paint(T.LIT)
	_eyes_at(s, "head", spots, 0.19, Color("a81c2c"), Color("ff7a3c"), "angry", ink.lightened(0.08), 0.92)


static func _blotch(rx: float, ry: float, seed_angle: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 14:
		var a := TAU * float(i) / 14.0
		var k := 1.0 + 0.2 * sin(a * 3.0 + seed_angle) + 0.1 * sin(a * 2.0 - seed_angle * 1.7)
		out.append(Vector2(cos(a) * rx, sin(a) * ry) * k)
	return out


static func _skull(size: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 13:
		var a := deg_to_rad(lerpf(-32.0, 212.0, float(i) / 12.0))
		out.append(Vector2(cos(a), sin(a) * 0.86 + 0.12) * size)
	for p: Vector2 in [Vector2(-0.52, -0.5), Vector2(-0.5, -0.9), Vector2(-0.2, -0.84), Vector2(0, -0.92), Vector2(0.2, -0.84), Vector2(0.5, -0.9), Vector2(0.52, -0.5)]:
		out.append(p * size)
	return out


## แมลงโรคระบาด: a fat blowfly dressed as a plague doctor: hat, goggles, a beak of bone, a belly of glowing sickness.
func plague_bee(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("c0ffe8")
	s.rim_amount = 0.45
	var teal := Color("1c9c9c")
	var deep := Color("145a72")
	var hat := Color("4a3270")
	var hat_low := Color("2e2050")
	var bone_c := Color("e0d2b0")
	var bone_low := Color("b09468")
	var lime := Color("b4f23c")
	# The belly: sickness glowing between plates.
	s.bone("tail", "body", Vector3(0, 0.56, -0.18))
	var turn := Basis(Vector3.RIGHT, 0.85)
	var tc := Vector3(0, 0.4, -0.4)
	var tr := Vector3(0.3, 0.42, 0.3)
	s.paint(T.GLOW)
	s.ball(tc, tr * 0.97, lime, Color("6ad82a"), 18, 12, turn)
	s.paint(T.LIT, 0.5)
	for k: Array in [[0.03, 0.3], [0.38, 0.52], [0.6, 0.73], [0.82, 0.97]]:
		_slice(s, tc, turn, tr * 1.05, k[0], k[1], teal, deep)
	s.gloss(0.0)
	s.spike(tc - turn.y * 0.4, -turn.y, Vector3(0, -0.3, 0.1), 0.2, 0.06, hat, hat_low, 4)
	s.bone("body")
	s.gloss(0.4)
	s.ball(Vector3(0, 0.64, -0.06), Vector3(0.25, 0.24, 0.26), teal, deep, 14, 9)
	s.gloss(0.0)
	# A ruff of dark fluff.
	for i in 11:
		var a := TAU * float(i) / 11.0
		var o := Vector3(cos(a), 0, sin(a))
		s.tuft(Vector3(0, 0.77, 0.0) + o * 0.13, o + Vector3(0, -0.45, 0), Vector3(0, -0.4, 0), 0.2, Vector2(0.075, 0.05), Color("8a62c0"), Color("5a3c94"), o.cross(Vector3.UP), 4, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.12, 0.46, 0.02))
		for k in 2:
			var h := Vector3(side * (0.13 + 0.04 * k), 0.48, 0.06 - 0.14 * k)
			s.limb([h, h + Vector3(side * 0.12, -0.12, 0.05), h + Vector3(side * 0.09, -0.28, 0.06)], [Vector2(0.04, 0.04), Vector2(0.034, 0.034), Vector2(0.026, 0.026)], [deep], 6, Vector3.BACK)
			s.ball(h + Vector3(side * 0.09, -0.3, 0.075), Vector3(0.045, 0.034, 0.06), hat, hat_low, 8, 5)
		var sh := Vector3(side * 0.2, 0.68, 0.06)
		s.bone("arm_" + tag, "body", sh)
		var hand := sh + Vector3(side * 0.18, -0.12, 0.2)
		s.limb([sh, sh + Vector3(side * 0.15, -0.12, 0.06), hand], [Vector2(0.05, 0.05), Vector2(0.044, 0.044), Vector2(0.036, 0.036)], [deep], 8, Vector3.UP)
		s.ball(hand, Vector3.ONE * 0.06, hat.lightened(0.1), hat_low, 9, 6)
		if side < 0.0:
			# The doctor's cure.
			s.paint(T.GLOW)
			s.ball(hand + Vector3(0, 0.09, 0.05), Vector3(0.095, 0.095, 0.095), lime, Color("58cc22"), 11, 7)
			s.paint(T.LIT)
			s.tube([hand + Vector3(0, 0.16, 0.05), hand + Vector3(0, 0.23, 0.05)], [Vector2.ONE * 0.036, Vector2.ONE * 0.042], [Color("9ec8d0")], 9)
			s.ball(hand + Vector3(0, 0.25, 0.05), Vector3(0.042, 0.04, 0.042), Color("b0743c"), Color("7a4a24"), 8, 5)
		# Four wings, a hard one over a soft one.
		s.bone("buzz_" + tag, "body", Vector3(side * 0.1, 0.8, -0.16))
		var root := Vector3(side * 0.1, 0.8, -0.18)
		var out := Vector3(side * 1.0, 0.62, -0.35)
		var face := Vector3(-side * 0.35, 0.5, 0.85)
		s.plate(_wing(0.72, 0.19), _at(root, out, face), 0.014, Color("cfe6f4"), Color("86b4dc"), Color("5a80b8"), 0.0)
		s.plate(_wing(0.48, 0.14), _at(root + Vector3(0, -0.06, -0.02), Vector3(side, -0.12, -0.4), face), 0.014, Color("b8d4ee"), Color("7ca4d4"), Color("5a80b8"), 0.0)
		for v: Vector3 in [Vector3(0.05, 0.6, 0), Vector3(-0.06, 0.55, 0)]:
			var w := _at(root, out, face)
			for f: float in [0.011, -0.011]:
				s.tube([w * Vector3(0, 0.03, f), w * Vector3(v.x * 1.2, v.y * 0.5, f), w * Vector3(v.x, v.y, f)], [Vector2(0.012, 0.004), Vector2(0.009, 0.004), Vector2(0.003, 0.002)], [Color("6088c0")], 5, w.basis.z)
	s.bone("head", "body", Vector3(0, 0.82, 0.02))
	var c := Vector3(0, 1.04, 0.08)
	var r := Vector3(0.4, 0.35, 0.35)
	s.gloss(0.4)
	s.ball(c, r, teal.lightened(0.05), deep, 22, 13)
	s.gloss(0.0)
	# The mask of bone.
	s.patch(c, r * 1.02, 0, -14, PackedVector2Array([Vector2(0.62, 0.3), Vector2(0.3, 0.42), Vector2(0, 0.62), Vector2(-0.3, 0.42), Vector2(-0.62, 0.3), Vector2(-0.6, -0.2), Vector2(-0.36, -0.55), Vector2(0, -0.66), Vector2(0.36, -0.55), Vector2(0.6, -0.2)]), bone_c, bone_low, 0.02, 4)
	var beak := []
	var fat := []
	for k: Array in [[0.0, 0.36, 0.15], [-0.02, 0.46, 0.14], [-0.065, 0.58, 0.108], [-0.135, 0.7, 0.07], [-0.23, 0.78, 0.034], [-0.28, 0.8, 0.004]]:
		beak.append(Vector3(0, 0.98 + float(k[0]), float(k[1])))
		fat.append(Vector2(float(k[2]), float(k[2]) * 0.92))
	s.tube(beak, fat, [bone_c, bone_c, bone_c, bone_c.lerp(bone_low, 0.5), bone_low, bone_low.darkened(0.2)], 14)
	s.ring(beak[1], (beak[1] as Vector3) - (beak[0] as Vector3), 0.143, 0.014, Color("9a5ac8"), Color("62349a"), 16, 5)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			s.ball((beak[2] as Vector3) + Vector3(side * (0.1 - 0.02 * k), 0.02 - 0.03 * k, 0.05 * k), Vector3.ONE * 0.014, Color("6a4a34"), Color("6a4a34"), 6, 4)
		# Goggles.
		var g: Array = T.on_ball(c, r, side * 36, 7)
		s.gloss(0.5)
		s.ring((g[0] as Vector3) + (g[1] as Vector3) * 0.008, g[1], 0.158, 0.03, Color("f0b43c"), Color("a8681c"), 18, 5)
		s.gloss(0.0)
	s.eyes("head", c, r, 36, 7, 0.15, Color("4a7a10"), Color("d8f040"), "cute", hat, 0.96)
	# The hat, worn back, and feelers from under it.
	for side: float in [-1.0, 1.0]:
		s.bone("sway_feeler_" + ("l" if side > 0.0 else "r"), "head", Vector3(side * 0.14, 1.32, 0.12))
		s.tube([Vector3(side * 0.14, 1.3, 0.14), Vector3(side * 0.3, 1.52, 0.26), Vector3(side * 0.46, 1.6, 0.34)], [Vector2.ONE * 0.022, Vector2.ONE * 0.016, Vector2.ONE * 0.012], [deep], 6, Vector3.BACK)
		s.paint(T.GLOW)
		s.ball(Vector3(side * 0.47, 1.61, 0.35), Vector3.ONE * 0.045, lime, Color("6ad82a"), 9, 6)
		s.paint(T.LIT)
	s.bone("head")
	var tilt := Basis(Vector3.RIGHT, -0.28) * Basis(Vector3.BACK, 0.12)
	var hatc := Vector3(0, 1.31, -0.02)
	var rows := []
	for k: Array in [[-0.02, 0.0], [-0.03, 0.38], [0.0, 0.405], [0.025, 0.37], [0.045, 0.22], [0.1, 0.2], [0.24, 0.185], [0.31, 0.175], [0.335, 0.13], [0.33, 0.0]]:
		rows.append({"c": hatc + tilt.y * float(k[0]), "u": tilt.x * maxf(k[1], 0.001), "w": tilt.z * maxf(k[1], 0.001), "col": hat_low.lerp(hat, clampf(float(k[0]) * 4.0 + 0.35, 0.0, 1.0))})
	s.loft(rows, 22)
	s.ring(hatc + tilt.y * 0.09, tilt.y, 0.2, 0.03, Color("e0508c"), Color("a02c62"), 18, 5)
	s.gloss(0.5)
	s.ring(hatc + tilt.y * 0.09 + tilt.z * 0.225, tilt.z, 0.042, 0.014, Color("ffd860"), Color("b8801e"), 4, 5)


static func _wing(length: float, width: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		var y := 0.5 - 0.5 * cos(a)
		out.append(Vector2(sin(a) * width * (0.35 + 0.75 * y), y * length))
	return out


## เห็ดพิษร้าย: a wicked toadstool under a crooked witch's cap that drips venom.
func venom_mush(s: T) -> void:
	s.rig = "hop"
	s.strike = "spin"
	s.rim = Color("ffc0f0")
	s.rim_amount = 0.4
	var flesh := Color("c4b4d8")
	var flesh_low := Color("8a70ac")
	var cap := Color("d02c8c")
	var cap_low := Color("7c1c78")
	var wart := Color("f4d23c")
	var goo := Color("9af03a")
	var skin := s.tris()
	var rings := []
	for k: Array in [[0.02, 0.0], [0.02, 0.3], [0.07, 0.42], [0.16, 0.485], [0.3, 0.5], [0.44, 0.475], [0.58, 0.42], [0.72, 0.36], [0.86, 0.33]]:
		rings.append({"c": Vector3(0, k[0], 0), "u": Vector3(maxf(k[1], 0.001), 0, 0), "w": Vector3(0, 0, maxf(k[1], 0.001) * 0.94), "col": flesh_low.lerp(flesh, clampf(float(k[0]) * 1.9, 0.0, 1.0))})
	s.loft(rings, 26)
	var c := Vector3(0, 0.42, 0)
	var r := Vector3(0.48, 0.42, 0.45)
	s.cling(skin)
	s.eyes("body", c, r, 27, 9, 0.142, Color("5a9410"), Color("d6f43a"), "angry", cap_low.lightened(0.05))
	_grin(s, c, r, -15, 0.44, 0.24)
	for b: Array in [[74, -22, 0.09], [92, -6, 0.06], [-80, -24, 0.08], [-98, -8, 0.06], [150, -14, 0.1], [178, -26, 0.07], [-150, -10, 0.08]]:
		s.patch(c, r, b[0], b[1], T.circle(b[2], float(b[2]) * 0.8, 10), Color("9a6cc0"), Color("8a5cb4"), 0.006, 2)
	s.cling()
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.22, 0.14, 0.04))
		s.ball(Vector3(side * 0.24, 0.07, 0.16), Vector3(0.16, 0.09, 0.22), flesh, flesh_low, 14, 8)
		var sh := Vector3(side * 0.4, 0.42, 0.06)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.16, -0.06, 0.05), sh + Vector3(side * 0.24, -0.14, 0.13)], [Vector2(0.085, 0.085), Vector2(0.065, 0.065), Vector2(0.06, 0.06)], [flesh, flesh, flesh_low], 9, Vector3.BACK)
		for k in 3:
			s.spike(sh + Vector3(side * 0.25, -0.16, 0.14), Vector3(side * (0.7 - 0.2 * k), -0.5 - 0.2 * k, 0.1 + 0.5 * k), Vector3(0, -0.2, 0.1), 0.15, 0.036, cap, cap_low, 3, 6)
	# Little ones at its foot.
	s.bone("sway_child", "body", Vector3(-0.42, 0.06, 0.2))
	_shroom(s, Vector3(-0.46, 0.0, 0.2), Vector3(-0.25, 1, 0.1), 0.25, wart, Color("c8781c"), flesh)
	s.bone("sway_child2", "body", Vector3(0.42, 0.06, -0.24))
	_shroom(s, Vector3(0.44, 0.0, -0.26), Vector3(0.3, 1, -0.1), 0.32, wart, Color("c8781c"), flesh)
	_shroom(s, Vector3(0.24, 0.0, -0.46), Vector3(0.1, 1, -0.3), 0.2, wart, Color("c8781c"), flesh)
	# The cap: gills below, a bent peak above, the brim lifted off the face.
	s.bone("head", "body", Vector3(0, 0.8, 0))
	s.gloss(0.5)
	var path := []
	for k: Array in [[0.8, 0.3, 0.0, 0.0], [0.82, 0.5, 0.0, 0.0], [0.775, 0.74, 0.0, 0.0], [0.8, 0.8, 0.0, 0.1], [0.87, 0.79, 0.0, 0.25], [0.97, 0.68, 0.0, 0.5], [1.08, 0.54, 0.01, 0.72], [1.2, 0.4, 0.03, 0.88], [1.34, 0.28, 0.02, 1.0], [1.47, 0.195, -0.04, 1.0], [1.58, 0.14, -0.13, 1.0], [1.63, 0.1, -0.24, 1.0], [1.6, 0.065, -0.33, 1.0], [1.55, 0.02, -0.38, 1.0]]:
		path.append(k)
	rings = []
	for i in path.size():
		var k: Array = path[i]
		var next: Array = path[mini(i + 1, path.size() - 1)]
		var prev: Array = path[maxi(i - 1, 0)]
		var up := Vector3.UP
		if i > 7:
			up = Vector3(float(next[2]) - float(prev[2]), float(next[0]) - float(prev[0]), 0).normalized()
		var x := up.cross(Vector3.BACK).normalized()
		var brim := smoothstep(0.35, 0.8, float(k[1]))
		var col := cap_low.lerp(cap, float(k[3]))
		if i < 2:
			col = Color("5a3080")
		elif i == 2:
			col = Color("a070c8")
		rings.append({"c": Vector3(k[2], k[0], -float(k[3]) * 0.04), "u": x * float(k[1]), "w": Vector3(0, 0.12 * brim, float(k[1])), "col": col})
	var top := s.tris()
	s.loft(rings, 34)
	s.gloss(0.0)
	s.cling(top)
	var hc := Vector3(0, 0.86, 0)
	var hr := Vector3(0.7, 0.62, 0.7)
	for b: Array in [[18, 30, 0.16], [-32, 24, 0.12], [68, 24, 0.13], [-78, 34, 0.17], [112, 34, 0.15], [150, 20, 0.12], [-126, 22, 0.13], [-168, 38, 0.15], [44, 48, 0.08], [-30, 52, 0.09], [-8, 13, 0.08], [98, 10, 0.07], [40, 12, 0.07], [8, 50, 0.07]]:
		s.patch(hc, hr, b[0], b[1], T.circle(float(b[2]) * 1.15, b[2], 14), wart.lightened(0.12), Color("e0a424"), 0.03, 3)
	s.cling()
	s.paint(T.GLOW)
	s.ball(Vector3(-0.38, 1.54, -0.04), Vector3.ONE * 0.075, goo, Color("5ed024"), 12, 8)
	for d: Array in [[62, 0.16, 0.04], [80, 0.27, 0.05], [104, 0.14, 0.036], [-64, 0.2, 0.045], [-86, 0.12, 0.034], [-120, 0.24, 0.046], [160, 0.2, 0.046], [186, 0.12, 0.034]]:
		var a := deg_to_rad(d[0])
		_drip(s, Vector3(sin(a) * 0.765, 0.81 + cos(a) * 0.115, cos(a) * 0.765), d[1], d[2], goo, Color("5ed024"))
	s.paint(T.LIT)


## A wide wicked grin with a saw of teeth, drawn on the ball.
func _grin(s: T, c: Vector3, r: Vector3, pitch: float, w: float, h: float) -> void:
	s.paint(T.UNLIT)
	var shape := PackedVector2Array()
	for i in 13:
		var t := float(i) / 12.0 * 2.0 - 1.0
		shape.append(Vector2(t * w, h * (0.75 * t * t - 0.72) + 0.02))
	for i in range(11, 0, -1):
		var t := float(i) / 12.0 * 2.0 - 1.0
		shape.append(Vector2(t * w, h * (0.62 * t * t - 0.02)))
	s.patch(c, r, 0, pitch, shape, Color("3a1030"), Color("5a1840"), 0.008)
	for i in 6:
		var t := (float(i) + 0.5) / 6.0 * 2.0 - 1.0
		var x := t * w * 0.88
		var y := h * (0.62 * t * t - 0.03)
		s.patch(c, r, 0, pitch, PackedVector2Array([Vector2(x - w * 0.11, y + h * (0.16 * absf(t - 0.12))), Vector2(x + w * 0.11, y + h * 0.16 * absf(t + 0.12)), Vector2(x, y - h * 0.4 * (1.0 - 0.45 * absf(t)))]), Color("f4ecd8"), Color.WHITE, 0.018, 1)
	s.paint(T.LIT)


func _shroom(s: T, p: Vector3, up: Vector3, tall: float, top: Color, low: Color, stem: Color) -> void:
	up = up.normalized()
	s.tube([p, p + up * tall * 0.75], [Vector2.ONE * tall * 0.2, Vector2.ONE * tall * 0.15], [stem.darkened(0.15), stem], 8, Vector3.BACK)
	var x := up.cross(Vector3.BACK).normalized()
	var rows := []
	for k: Array in [[0.55, 0.1], [0.52, 0.44], [0.58, 0.48], [0.74, 0.42], [0.92, 0.24], [1.0, 0.02]]:
		rows.append({"c": p + up * tall * float(k[0]), "u": x * tall * float(k[1]), "w": x.cross(up) * tall * float(k[1]), "col": low.lerp(top, clampf((float(k[0]) - 0.5) * 2.4, 0.0, 1.0))})
	s.loft(rows, 10)


## อสุรกายหนอง: the bog itself got up: bark and roots under a mantle of moss, a lily pad for a hat.
func swamp_dino(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("f0ffb0")
	s.rim_amount = 0.3
	var bark := Color("8a5c48")
	var bark_low := Color("4a2c34")
	var moss := Color("c2d838")
	var moss_low := Color("4c8a30")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.25, 0.44, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.06, 0), hip + Vector3(side * 0.03, -0.18, 0.01), hip + Vector3(side * 0.04, -0.34, 0.02)], [Vector2(0.18, 0.18), Vector2(0.15, 0.15), Vector2(0.18, 0.18)], [bark, bark, bark_low], 9)
		for k in 4:
			var a: float = [-0.5, 0.35, 1.15, 2.6][k] * side
			var d := Vector3(sin(a), 0, cos(a))
			var f := hip + Vector3(side * 0.04, -0.33, 0.02)
			s.tube([f + d * 0.06, f + d * 0.2 + Vector3(0, -0.02, 0), f + d * 0.31 + Vector3(0, -0.06, 0), f + d * 0.35 + Vector3(0, -0.075, 0)], [Vector2.ONE * 0.095, Vector2.ONE * 0.07, Vector2.ONE * 0.04, Vector2.ONE * 0.002], [bark.lerp(bark_low, 0.4), bark, bark_low, bark_low], 7, Vector3.UP)
		s.ring(hip + Vector3(side * 0.03, -0.16, 0.01), Vector3(side * 0.2, 1, 0.2), 0.155, 0.03, Color("3aa884"), Color("1c6c64"), 14, 5)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	var bc := Vector3(0, 0.8, -0.02)
	var br := Vector3(0.5, 0.46, 0.42)
	s.ball(bc, br, bark, bark_low, 14, 8)
	# Ribs of root across the belly, a knot-hole where the bog glows.
	for i in 4:
		s.line_on(bc, br, 0, 4 - i * 17, T.arc(0.62 - 0.07 * absf(float(i) - 1.0), 0.16), 0.026, bark.lightened(0.14))
	s.paint(T.GLOW)
	s.patch(bc, br, 4, -18, _blotch(0.2, 0.25, 1.0), Color("ffe04a"), Color("ff9a1c"), 0.01)
	s.paint(T.LIT)
	var hole: Array = T.on_ball(bc, br, 4, -18)
	s.ring(hole[0], hole[1], 0.108, 0.032, bark.lightened(0.1), bark_low, 10, 5, 1.2)
	# The mantle.
	for row in 3:
		var count: int = [14, 11, 8][row]
		for i in count:
			var a := TAU * (float(i) + 0.5 * float(row % 2)) / float(count)
			var o := Vector3(cos(a), 0, sin(a))
			var ring_r: float = [0.42, 0.36, 0.24][row]
			var y: float = [0.98, 1.09, 1.18][row]
			if row == 0 and o.z > 0.72:
				continue
			var len: float = [0.36, 0.3, 0.26][row] * (1.0 + 0.16 * sin(float(i) * 2.7))
			s.tuft(Vector3(o.x * ring_r * 1.16, y, o.z * ring_r - 0.03), o * 0.62 + Vector3(0, -0.25, 0), Vector3(0, -0.75, 0) - o * 0.1, len, Vector2(0.17, 0.075), moss_low.lerp(moss, 0.2 + 0.24 * row), moss.lerp(moss_low, 0.45 - 0.2 * row), o.cross(Vector3.UP), 3, 5)
	_puffs(s, [[Vector3(0, 1.16, -0.12), 0.3]], moss, moss_low)
	s.bone("sway_shrooms", "chest", Vector3(0.42, 1.18, -0.14))
	_shroom(s, Vector3(0.42, 1.1, -0.12), Vector3(0.4, 1, 0), 0.26, Color("f4782c"), Color("c23c24"), Color("e4d2b4"))
	_shroom(s, Vector3(0.52, 1.02, 0.02), Vector3(0.8, 0.8, 0.2), 0.18, Color("f4782c"), Color("c23c24"), Color("e4d2b4"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.48, 0.98, 0)
		s.bone("arm_" + tag, "chest", sh)
		var elbow := sh + Vector3(side * 0.2, -0.26, 0.04)
		var wrist := sh + Vector3(side * 0.24, -0.5, 0.16)
		s.limb([sh + Vector3(-side * 0.06, 0.02, 0), elbow, wrist], [Vector2(0.13, 0.13), Vector2(0.125, 0.125), Vector2(0.165, 0.165)], [bark, bark, bark_low.lerp(bark, 0.4)], 9, Vector3.BACK)
		# A vine wound around, moss at the elbow.
		var vine := []
		for i in 11:
			var t := float(i) / 10.0
			var p := sh.lerp(elbow, t * 2.0) if t < 0.5 else elbow.lerp(wrist, t * 2.0 - 1.0)
			var a := t * TAU * 1.7
			vine.append(p + Vector3(cos(a), 0, sin(a)) * (0.145 + 0.035 * t))
		s.tube(vine, [Vector2.ONE * 0.026], [Color("3aa884")], 5, Vector3.UP)
		for k in 4:
			var a := TAU * float(k) / 4.0 + 0.4
			var o := Vector3(cos(a), 0, sin(a))
			s.tuft(sh + Vector3(side * 0.04, 0.1, 0) + o * 0.06, o * 0.8 + Vector3(side * 0.5, 0.1, 0), Vector3(0, -0.8, 0), 0.26, Vector2(0.14, 0.06), moss, moss_low, o.cross(Vector3.UP), 3, 5)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.07, 0.03), Vector3(0.165, 0.15, 0.17), bark, bark_low, 10, 6)
		for k in 4:
			var a: float = [-0.75, 0.0, 0.75, 2.1][k]
			var d := Vector3(sin(a) * 0.55, -0.7, cos(a) * 0.7)
			s.tube([wrist + Vector3(0, -0.1, 0.03) + d * 0.06, wrist + Vector3(0, -0.1, 0.04) + d * 0.22, wrist + Vector3(0, -0.11, 0.07) + d * 0.31, wrist + Vector3(0, -0.11, 0.08) + d * 0.35], [Vector2.ONE * 0.068, Vector2.ONE * 0.052, Vector2.ONE * 0.03, Vector2.ONE * 0.002], [bark, bark, bark_low, bark_low], 6, Vector3.RIGHT)
	s.bone("head", "chest", Vector3(0, 1.16, 0.1))
	var c := Vector3(0, 1.36, 0.2)
	var r := Vector3(0.44, 0.37, 0.36)
	s.ball(c, r, bark.lightened(0.05), bark_low.lightened(0.05), 16, 10)
	# A stump of a nose, a long mouth with odd teeth.
	s.ball(c + Vector3(0, -0.06, 0.36), Vector3(0.1, 0.075, 0.085), bark.lightened(0.18), bark, 8, 7)
	s.paint(T.UNLIT)
	s.patch(c, r, 0, -24, PackedVector2Array([Vector2(-0.5, 0.14), Vector2(-0.25, 0.05), Vector2(0, 0.03), Vector2(0.25, 0.05), Vector2(0.5, 0.14), Vector2(0.38, -0.08), Vector2(0.15, -0.17), Vector2(-0.15, -0.17), Vector2(-0.38, -0.08)]), Color("341424"), Color("4a1c2c"), 0.008)
	for k: Array in [[-0.3, -0.09, 0.075, 0.17], [0.32, -0.08, 0.075, 0.17], [-0.06, -0.15, 0.06, 0.11], [0.12, -0.15, 0.05, 0.09]]:
		s.patch(c, r, 0, -24, PackedVector2Array([Vector2(k[0] - k[2], k[1]), Vector2(k[0], float(k[1]) + float(k[3])), Vector2(k[0] + k[2], k[1])]), Color("f0e2b4"), Color("e0c890"), 0.02, 1)
	s.paint(T.LIT)
	s.eyes("head", c, r, 29, 6, 0.142, Color("b84c0c"), Color("ffd23a"), "angry", bark_low.lightened(0.08), 0.88)
	for side: float in [-1.0, 1.0]:
		# Brows and a beard of moss, antlers of root.
		for k in 3:
			var b: Array = T.on_ball(c, r, side * (16.0 + 15.0 * k), 33 + 4 * k)
			s.tuft(b[0], Vector3(side * 0.9, 0.35 - 0.1 * k, 0.45), Vector3(0, -0.35, 0), 0.2, Vector2(0.07, 0.055), moss, moss_low.lerp(moss, 0.4), Vector3.UP, 3, 5)
		for k in 3:
			var b: Array = T.on_ball(c, r, side * (62.0 + 20.0 * k), -14 - 4 * k)
			s.tuft(b[0], Vector3(side * 0.4, -0.7, 0.2), Vector3(0, -0.3, 0), 0.3 - 0.03 * k, Vector2(0.09, 0.055), moss.lerp(moss_low, 0.3), moss_low.lerp(moss, 0.4), Vector3.BACK, 3, 5)
		var a0 := c + Vector3(side * 0.3, 0.22, -0.06)
		var a1 := a0 + Vector3(side * 0.24, 0.16, -0.02)
		var a2 := a1 + Vector3(side * 0.12, 0.28, 0.02)
		s.limb([a0, a1, a1.lerp(a2, 0.5) + Vector3(side * 0.04, 0, 0), a2], [Vector2.ONE * 0.075, Vector2.ONE * 0.058, Vector2.ONE * 0.042, Vector2.ONE * 0.016], [bark_low.lerp(bark, 0.5), bark, bark.lightened(0.12), bark.lightened(0.22)], 8, Vector3.BACK)
		s.spike(a1 + Vector3(0, -0.01, 0), Vector3(side, 0.15, 0.2), Vector3(0, 0.35, 0), 0.2, 0.045, bark, bark.lightened(0.22), 4, 7)
		s.spike(a1.lerp(a2, 0.55) + Vector3(side * 0.03, 0, 0), Vector3(-side * 0.7, 0.7, 0.1), Vector3(0, 0.1, 0), 0.15, 0.034, bark, bark.lightened(0.22), 3, 6)
	_lily(s, c + Vector3(0, 0.345, -0.04), 0.36)


## A lily pad and its lotus.
func _lily(s: T, p: Vector3, R: float) -> void:
	var tilt := Basis(Vector3.RIGHT, 0.2)
	var pad := PackedVector2Array([Vector2.ZERO])
	for i in 19:
		var a := deg_to_rad(lerpf(118.0, 442.0, float(i) / 18.0))
		pad.append(Vector2(cos(a), sin(a)) * R)
	s.plate(pad, Transform3D(tilt * Basis(Vector3.RIGHT, -PI * 0.5), p), 0.045, Color("36b088"), Color("1c7a6c"), Color("17605c"), 0.0)
	s.bone("sway_lotus", "head", p)
	var up := tilt.y
	for row in 2:
		for i in 7 - row * 2:
			var a := TAU * (float(i) + 0.5 * row) / float(7 - row * 2)
			var o := tilt * Vector3(cos(a), 0, sin(a))
			s.tuft(p + up * 0.02 + o * 0.03, (o * (0.85 - 0.35 * row) + up * (0.45 + 0.45 * row)), up * 0.35 - o * 0.15, 0.22, Vector2(0.065, 0.026), Color("e8488c"), Color("ffb4d4"), o.cross(up), 3, 6)
	s.ball(p + up * 0.09, Vector3.ONE * 0.055, Color("ffd848"), Color("e09a20"), 8, 6)


## ปลาโคลนพิษ: a fat mud catfish, its lip full of teeth, its fins loaded with venom.
func mud_fish(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("ffd8a0")
	s.rim_amount = 0.4
	var mud := Color("a0623c")
	var dark := Color("5c3230")
	var pale := Color("f0bc6c")
	var fin := Color("8a3cc8")
	var fin_tip := Color("d08cf0")
	var lime := Color("b6f03c")
	s.gloss(0.55)
	var c := Vector3(0, 0.62, 0.1)
	var r := Vector3(0.58, 0.47, 0.55)
	s.ball(c, r, mud, dark, 28, 16)
	s.gloss(0.0)
	s.patch(c, r, 0, -50, T.circle(0.74, 0.6, 20), pale, pale.darkened(0.12), 0.008)
	# Tiger bars of dark mud over its back.
	for k: Array in [[34, 46, 0.4], [-34, 46, -0.4], [180, 62, 0.0], [90, 34, 1.2], [-90, 34, -1.2], [128, 20, 0.6], [-128, 20, -0.6]]:
		s.patch(c, r, k[0], k[1], _spun(T.leaf(0.66, 0.15), k[2]), Color("4a2632"), Color("4a2632"), 0.008, 3)
	s.gloss(0.55)
	s.flex(["tail", "tail2"], "body", [Vector3(0, 0.64, -0.2), Vector3(0, 0.66, -0.46), Vector3(0, 0.72, -0.7), Vector3(0, 0.82, -0.92), Vector3(0, 0.9, -1.04)], [Vector2(0.4, 0.44), Vector2(0.29, 0.31), Vector2(0.19, 0.19), Vector2(0.115, 0.1), Vector2(0.05, 0.04)], [mud.lerp(dark, 0.35), mud.lerp(dark, 0.4), mud.lerp(dark, 0.5), dark, dark], 16)
	s.gloss(0.0)
	s.bone("tail2")
	for up: float in [1.0, -1.0]:
		_fin(s, Vector3(0, 0.88, -0.98), Vector3(0, up * 0.9, -0.55), Vector3(0, up * -0.25, -1), 0.52, 4, fin, fin_tip, lime)
	# The sail on its back, spines and all.
	s.bone("sway_sail", "body", Vector3(0, 1.0, -0.1))
	_fin(s, Vector3(0, 0.95, 0.16), Vector3(0, 1, 0.12), Vector3(0, 0.42, -1), 0.62, 5, fin, fin_tip, lime, Vector3(0, 0.0, -0.4))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("wing_" + tag, "body", Vector3(side * 0.48, 0.52, 0.02))
		_fin(s, Vector3(side * 0.48, 0.52, 0.04), Vector3(side, 0.35, -0.15), Vector3(side * 0.55, -0.8, -0.35), 0.5, 4, fin, fin_tip, lime)
	s.bone("body")
	for b: Array in [[62, 22, 0.11], [84, 30, 0.085], [78, 4, 0.07], [-62, 24, 0.1], [-86, 28, 0.09], [-80, 2, 0.06], [104, 14, 0.08], [-108, 12, 0.08]]:
		s.patch(c, r, b[0], b[1], T.circle(float(b[2]) * 1.45, float(b[2]) * 1.4, 12), dark, dark, 0.005, 2)
		s.paint(T.GLOW)
		s.patch(c, r, b[0], b[1], T.circle(b[2], -1.0, 12), lime, Color("86dc28"), 0.013, 2)
		s.paint(T.LIT)
	# The mouth: a wide lip, a jaw that drops, fangs from below.
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 0.5, 0.42), Vector3(0.4, 0.1, 0.26), Color("7a2440"), Color("4a1428"), 18, 7)
	s.paint(T.LIT, 0.5)
	var lip := []
	for i in 11:
		var a := lerpf(-1.25, 1.25, float(i) / 10.0)
		lip.append(Vector3(sin(a) * 0.47, 0.535 - 0.07 * absf(sin(a)) , 0.14 + cos(a) * 0.53))
	s.limb(lip, [Vector2(0.055, 0.055)], [mud.lightened(0.14)], 8, Vector3.UP)
	s.bone("jaw", "body", Vector3(0, 0.46, 0.1))
	s.ball(Vector3(0, 0.4, 0.34), Vector3(0.45, 0.14, 0.38), pale, pale.darkened(0.25), 22, 9)
	s.gloss(0.3)
	for k: Array in [[-0.3, 0.13], [-0.13, 0.17], [0.13, 0.17], [0.3, 0.13]]:
		s.spike(Vector3(k[0], 0.46, 0.68 - absf(k[0]) * 0.42), Vector3(float(k[0]) * 0.4, 1, 0.2), Vector3(0, 0, -0.15), k[1], 0.045, Color("e4d4ac"), Color("fff8e4"), 3, 7)
	s.gloss(0.0)
	s.bone("body")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("sway_barbel_" + tag, "body", Vector3(side * 0.4, 0.54, 0.46))
		s.tube([Vector3(side * 0.38, 0.54, 0.44), Vector3(side * 0.5, 0.605, 0.54), Vector3(side * 0.63, 0.625, 0.61), Vector3(side * 0.75, 0.58, 0.65), Vector3(side * 0.84, 0.47, 0.65), Vector3(side * 0.88, 0.3, 0.6)], [Vector2.ONE * 0.046, Vector2.ONE * 0.04, Vector2.ONE * 0.034, Vector2.ONE * 0.028, Vector2.ONE * 0.022, Vector2.ONE * 0.016], [mud, mud.lightened(0.1), mud.lightened(0.15), pale, pale, pale], 7, Vector3.BACK)
		s.paint(T.GLOW)
		s.ball(Vector3(side * 0.885, 0.27, 0.6), Vector3.ONE * 0.045, lime, Color("86dc28"), 9, 6)
		s.paint(T.LIT)
	s.bone("body")
	var spots := []
	for side: float in [-1.0, 1.0]:
		s.gloss(0.3)
		spots.append(_socket(s, Vector3(side * 0.27, 0.95, 0.36), 0.23, Vector3(side * 0.3, 0.14, 1), side, mud.lightened(0.05), mud))
	s.gloss(0.0)
	_eyes_at(s, "body", spots, 0.175, Color("7a2cb0"), Color("f08cff"), "sleepy", dark.lightened(0.1), 0.92)
	# Mud still dripping off it.
	for d: Array in [[0.3, 0.1, 0.2], [-0.24, -0.06, 0.28], [0.06, -0.2, 0.18], [-0.08, 0.26, 0.14]]:
		_drip(s, Vector3(d[0], 0.24, d[1]), d[2], 0.055, dark, dark.darkened(0.1))


## A spiny fin: `spines` rays fanned from `a` to `b` at p (their roots spread along `along`), skin scalloped between.
func _fin(s: T, p: Vector3, a: Vector3, b: Vector3, length: float, spines: int, base: Color, tip: Color, point: Color, along := Vector3.ZERO) -> void:
	a = a.normalized()
	b = b.normalized()
	var roots := []
	var ends := []
	for i in spines:
		var t := float(i) / float(spines - 1)
		var d := a.slerp(b, t)
		roots.append(p + along * t)
		ends.append(p + along * t + d * length * (1.0 - 0.32 * t))
	var n := a.cross(b).normalized()
	for side: float in [1.0, -1.0]:
		for i in spines - 1:
			var first := s.verts.size()
			for u in 5:
				var f := float(u) / 4.0
				var r0: Vector3 = (roots[i] as Vector3).lerp(roots[i + 1], f)
				var r1: Vector3 = (ends[i] as Vector3).lerp(ends[i + 1], f)
				for v in 4:
					var h := float(v) / 3.0 * (0.93 - 0.17 * sin(PI * f))
					s.verts.append(r0.lerp(r1, h) + n * side * 0.008)
					s.norms.append(n * side)
					s.cols.append(base.lerp(tip, h))
			for u in 4:
				for v in 3:
					var q := first + u * 4 + v
					s.idx.append_array([q, q + 4, q + 1, q + 1, q + 4, q + 5])
	for i in spines:
		s.tube([roots[i], (roots[i] as Vector3).lerp(ends[i], 0.6), ends[i]], [Vector2.ONE * length * 0.065, Vector2.ONE * length * 0.045, Vector2.ONE * 0.004], [base.darkened(0.25), base, point], 6, n)


## ราชากบพิษ: the toad king, all chins and majesty: crown, ermine, a sceptre and a very long tongue.
func toad_king(s: T) -> void:
	s.rig = "hop"
	s.strike = "bite"
	s.rim = Color("e0c0ff")
	s.rim_amount = 0.45
	var skin := Color("7a48cc")
	var deep := Color("442084")
	var belly := Color("f4be58")
	var belly_low := Color("cc7c2c")
	var gold := Color("f0b43c")
	var gold_low := Color("a4661c")
	var red := Color("c8243c")
	var red_low := Color("7c1434")
	var lime := Color("a8f23c")
	var bc := Vector3(0, 0.78, -0.12)
	var br := Vector3(0.88, 0.74, 0.76)
	s.gloss(0.3)
	s.ball(bc, br, skin, deep, 18, 10)
	s.gloss(0.0)
	s.patch(bc, br, 0, -10, T.circle(0.72, 0.84, 24), belly, belly_low, 0.012, 4)
	for i in 4:
		s.line_on(bc, br, 0, 10 - i * 15, T.arc(0.54 - 0.05 * absf(float(i) - 1.0), 0.07), 0.018, belly_low.darkened(0.1))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("leg_" + tag, "body", Vector3(side * 0.62, 0.5, -0.22))
		s.gloss(0.3)
		var tc := Vector3(side * 0.8, 0.44, -0.08)
		var tr := Vector3(0.33, 0.42, 0.52)
		s.ball(tc, tr, skin, deep, 12, 7)
		s.limb([Vector3(side * 0.84, 0.24, -0.4), Vector3(side * 0.94, 0.16, -0.1), Vector3(side * 0.92, 0.12, 0.24)], [Vector2(0.18, 0.18), Vector2(0.16, 0.15), Vector2(0.14, 0.12)], [deep, skin, skin], 9)
		s.gloss(0.0)
		for k: Array in [[70, 30, 0.2], [96, 8, 0.15], [44, 34, 0.14]]:
			s.patch(tc, tr, side * float(k[0]), k[1], _blotch(k[2], k[2], k[0]), Color("3cc8c0"), Color("2494a8"), 0.012, 2)
		_webbed(s, Vector3(side * 0.92, 0.0, 0.3), side * 0.4, 0.44, skin, deep, gold)
		var sh := Vector3(side * 0.66, 0.94, 0.26)
		s.bone("arm_" + tag, "body", sh)
		s.gloss(0.3)
		var wrist := sh + Vector3(side * 0.2, -0.4, 0.26)
		s.limb([sh + Vector3(-side * 0.08, 0.04, -0.06), sh + Vector3(side * 0.2, -0.18, 0.06), wrist], [Vector2(0.19, 0.19), Vector2(0.165, 0.165), Vector2(0.14, 0.14)], [skin, skin, deep.lerp(skin, 0.5)], 9, Vector3.BACK)
		s.gloss(0.6)
		s.ring(wrist + Vector3(-side * 0.01, 0.05, -0.03), Vector3(-side * 0.1, 1, -0.65), 0.15, 0.045, gold, gold_low, 12, 5)
		s.gloss(0.2)
		s.ball(wrist + Vector3(side * 0.01, -0.05, 0.05), Vector3(0.16, 0.13, 0.16), skin, deep, 10, 6)
		for k in 3:
			var d := Vector3((float(k) - 1.0) * 0.55 - side * 0.1, -0.35, 1).normalized()
			s.tube([wrist + Vector3(0, -0.06, 0.06), wrist + Vector3(0, -0.06, 0.06) + d * 0.2], [Vector2.ONE * 0.06, Vector2.ONE * 0.05], [skin, deep], 6, Vector3.UP)
			s.ball(wrist + Vector3(0, -0.06, 0.06) + d * 0.23, Vector3.ONE * 0.075, gold.lightened(0.1), gold, 8, 5)
		s.gloss(0.0)
		if side < 0.0:
			_sceptre(s, wrist + Vector3(-0.02, -0.02, 0.16), gold, gold_low, lime)
	# The cape, down his back.
	s.bone("sway_cape", "body", Vector3(0, 1.3, -0.3))
	var rows := []
	for k: Array in [[1.36, 0.72, 0.5, -0.1], [1.16, 0.88, 0.78, -0.12], [0.9, 1.0, 0.92, -0.14], [0.6, 1.06, 1.02, -0.18], [0.3, 1.12, 1.12, -0.24], [0.06, 1.18, 1.24, -0.32]]:
		var h: float = k[0]
		rows.append({"c": Vector3(0, h, k[3]), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": red_low.lerp(red, clampf(h * 0.9 - 0.05, 0.0, 1.0))})
	s.loft(rows, 18, PI * 1.04, PI * 1.96)
	for i in 13:
		var a := lerpf(PI * 1.04, PI * 1.96, float(i) / 12.0)
		s.ball(Vector3(cos(a) * 1.18, 0.09, -0.32 + sin(a) * 1.24), Vector3(0.13, 0.09, 0.1), Color("d6d0e4"), Color("a49cc0"), 6, 5)
	s.paint(T.LIT)
	s.bone("head", "body", Vector3(0, 1.26, -0.1))
	# The ermine.
	for i in 14:
		var a := TAU * float(i) / 14.0
		var p := Vector3(cos(a) * 0.74, 1.2 - 0.12 * sin(a), 0.02 + sin(a) * 0.62)
		s.bone("body")
		s.ball(p, Vector3(0.195, 0.155, 0.18), Color("dcd6ea"), Color("a49cc0"), 7, 5)
		if i % 2 == 0:
			var o := Vector3(cos(a), -0.1, sin(a)).normalized()
			s.ball(p + o * 0.15, Vector3(0.034, 0.05, 0.034), Color("2c2040"), Color("2c2040"), 5, 4)
	s.gloss(0.6)
	s.ball(Vector3(0, 1.04, 0.74), Vector3(0.13, 0.15, 0.07), gold, gold_low, 10, 6)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.04, 0.79), Vector3(0.075, 0.09, 0.05), lime, Color("4cc428"), 8, 7)
	s.paint(T.LIT, 0.3)
	s.bone("head")
	var c := Vector3(0, 1.66, 0.12)
	var r := Vector3(0.88, 0.48, 0.7)
	s.ball(c, r, skin.lightened(0.05), deep.lightened(0.08), 22, 11)
	s.gloss(0.0)
	for b: Array in [[74, 26, 0.13], [92, 8, 0.1], [-78, 24, 0.14], [-94, 6, 0.1], [150, 30, 0.16], [-160, 22, 0.14], [178, 48, 0.12], [118, 30, 0.1], [-128, 36, 0.12]]:
		s.patch(c, r, b[0], b[1], _blotch(b[2], b[2], float(b[0])), Color("3cc8c0"), Color("2494a8"), 0.012, 2)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.4, 0.22), Vector3(0.7, 0.16, 0.5), Color("6a1c3c"), Color("5a1434"), 14, 7)
	for side: float in [-1.0, 1.0]:
		var n: Array = T.on_ball(c, r, side * 7, 12)
		s.ball(n[0], Vector3(0.03, 0.02, 0.02), Color("2c1450"), Color("2c1450"), 7, 5)
	s.paint(T.LIT)
	# The jaw, a golden double chin.
	s.bone("jaw", "head", Vector3(0, 1.46, -0.16))
	var jc := Vector3(0, 1.4, 0.18)
	s.ball(jc, Vector3(0.82, 0.24, 0.62), belly, belly_low, 20, 7)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.52, 0.2), Vector3(0.7, 0.1, 0.52), Color("7a2444"), Color("4a1230"), 16, 6)
	s.paint(T.LIT, 0.6)
	s.bone("sway_tongue", "jaw", Vector3(0.24, 1.5, 0.66))
	s.limb([Vector3(0.12, 1.55, 0.3), Vector3(0.2, 1.57, 0.6), Vector3(0.24, 1.5, 0.8), Vector3(0.26, 1.32, 0.86), Vector3(0.28, 1.16, 0.88), Vector3(0.3, 1.06, 0.97)], [Vector2(0.05, 0.13), Vector2(0.05, 0.13), Vector2(0.05, 0.125), Vector2(0.05, 0.12), Vector2(0.055, 0.125), Vector2(0.075, 0.14)], [Color("d0406c"), Color("f0648c"), Color("f0648c"), Color("f0648c"), Color("f47c9c"), Color("f890ac")], 9)
	s.gloss(0.0)
	s.bone("head")
	var spots := []
	for side: float in [-1.0, 1.0]:
		s.gloss(0.3)
		spots.append(_socket(s, Vector3(side * 0.53, 1.98, 0.28), 0.34, Vector3(side * 0.26, 0.1, 1), side, skin.lightened(0.1), skin))
		s.gloss(0.0)
	s.crown(Vector3(0, 2.05, 0.04), 0.31, 0.56, gold, gold_low, Color("e2304e"), 6)
	_eyes_at(s, "head", spots, 0.26, Color("b02c14"), Color("ffc43a"), "angry", deep.lightened(0.1), 0.92)


func _sceptre(s: T, at: Vector3, gold: Color, low: Color, gem: Color) -> void:
	var up := Vector3(-0.22, 1, 0.12).normalized()
	s.gloss(0.6)
	s.limb([at - up * 0.42, at + up * 0.62], [Vector2.ONE * 0.05, Vector2.ONE * 0.045], [low, gold], 8)
	s.ball(at - up * 0.46, Vector3.ONE * 0.085, gold, low, 9, 7)
	var o := at + up * 0.84
	for i in 5:
		var a := TAU * float(i) / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		s.spike(at + up * 0.6, d * 0.95 + up * 0.35, up * 0.6 - d * 0.35, 0.27, 0.065, gold, gold.lightened(0.2), 4, 5)
	s.paint(T.GLOW)
	s.ball(o + up * 0.05, Vector3.ONE * 0.19, gem, Color("4cc428"), 11, 7)
	s.paint(T.LIT, 0.0)


# --- the thunder peaks -------------------------------------------------------------------

const BOLT := Color("ffd92e")
const BOLT_LOW := Color("ff9e1a")
const SPARK := Color("8af4ff")
const SPARK_LOW := Color("36b4f4")


## A flat bolt of lightning standing on p along `up`, 2 x size tall.
func _bolt(s: T, p: Vector3, up: Vector3, front: Vector3, size: float, top := BOLT, low := BOLT_LOW, thick := 0.05) -> void:
	s.paint(T.GLOW)
	s.plate(T.bolt(size), _at(p + up.normalized() * size, up, front), thick, top, low, low, 0.0)
	s.paint(T.LIT)


## A jagged horn or ray through `pts`, thinning to a point.
func _zig(s: T, pts: Array, r: float, from: Color, to: Color, sides := 6, ref := Vector3.BACK) -> void:
	var radii := []
	var tones := []
	for i in pts.size():
		var h := float(i) / float(pts.size() - 1)
		radii.append(Vector2.ONE * (r * pow(1.0 - h, 0.7) + 0.001))
		tones.append(from.lerp(to, h))
	s.tube(pts, radii, tones, sides, ref)


## A hewn block of stone: a box with worn edges (half sizes h), `wear` 0.2 sharp .. 1 a ball.
func _block(s: T, c: Vector3, h: Vector3, top: Color, low: Color, turn := Basis(), wear := 0.42, taper := 0.0) -> void:
	var sides := 16 if h.x > 0.3 else (10 if h.x > 0.1 else 8)
	var bands := 8 if h.x > 0.3 else (6 if h.x > 0.1 else 4)
	var base := s.verts.size()
	for i in bands + 1:
		var v := PI * float(i) / float(bands)
		for j in sides + 1:
			var u := TAU * (float(j % sides) + 0.5) / float(sides)
			var d := Vector3(_pw(sin(v), wear) * _pw(cos(u), wear), _pw(cos(v), wear), _pw(sin(v), wear) * _pw(sin(u), wear))
			var n := Vector3(_pw(sin(v), 2.0 - wear) * _pw(cos(u), 2.0 - wear) / h.x, _pw(cos(v), 2.0 - wear) / h.y, _pw(sin(v), 2.0 - wear) * _pw(sin(u), 2.0 - wear) / h.z)
			var k := 1.0 + taper * d.y
			s.verts.append(c + turn * Vector3(d.x * h.x * k, d.y * h.y, d.z * h.z * k))
			s.norms.append((turn * n).normalized())
			s.cols.append(low.lerp(top, 0.5 + 0.5 * d.y))
	for i in bands:
		for j in sides:
			var p := base + i * (sides + 1) + j
			s.idx.append_array([p, p + sides + 1, p + 1, p + 1, p + sides + 1, p + sides + 2])


static func _pw(x: float, k: float) -> float:
	return signf(x) * pow(absf(x), k) if absf(x) > 0.00001 else 0.0


## ลิงสายฟ้า: a cheeky golden monkey with hair on end, a circlet, and a stolen bolt for a club.
func volt_bunny(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("fff4b0")
	s.rim_amount = 0.4
	var fur := Color("f4b42a")
	var fur_low := Color("c4701c")
	var face := Color("f2d2a8")
	var face_low := Color("dca878")
	var cloth := Color("3c4cc0")
	var cloth_low := Color("262c80")
	var paw := Color("8a4a2c")
	var paw_low := Color("5c2e24")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.15, 0.36, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.03, 0), hip + Vector3(side * 0.05, -0.14, 0.03), hip + Vector3(side * 0.05, -0.27, 0.01)], [Vector2(0.125, 0.125), Vector2(0.1, 0.1), Vector2(0.085, 0.085)], [fur, fur, fur_low], 9)
		s.ball(hip + Vector3(side * 0.06, -0.3, 0.07), Vector3(0.105, 0.065, 0.16), paw, paw_low, 11, 7)
	s.bone("chest", "body", Vector3(0, 0.4, 0))
	var bc := Vector3(0, 0.57, 0)
	var br := Vector3(0.27, 0.29, 0.24)
	s.ball(bc, br, fur, fur_low, 16, 11)
	s.patch(bc, br, 0, 4, T.circle(0.62, 0.7, 16), face, face_low, 0.008)
	# A short blue kilt with a gold hem.
	var rows := []
	for k: Array in [[0.5, 0.262, 0.0], [0.42, 0.285, 0.3], [0.32, 0.315, 0.7], [0.245, 0.335, 1.0]]:
		rows.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.92), "col": cloth.lerp(cloth_low, k[2])})
	s.loft(rows, 20)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.245, 0), Vector3.UP, 0.333, 0.022, Color("f4c040"), Color("a8681c"), 22, 5, 0.92)
	s.ring(Vector3(0, 0.49, 0), Vector3.UP, 0.262, 0.032, Color("f4c040"), Color("a8681c"), 20, 5, 0.92)
	s.gloss(0.0)
	s.ball(Vector3(0, 0.49, 0.26), Vector3(0.07, 0.07, 0.035), Color("f4c040"), Color("a8681c"), 11, 6)
	# The tail: up, around, and out in a bolt.
	s.flex(["tail", "tail2", "tail3"], "body", [Vector3(0, 0.36, -0.18), Vector3(0.1, 0.24, -0.42), Vector3(0.3, 0.26, -0.58), Vector3(0.46, 0.46, -0.6), Vector3(0.46, 0.7, -0.54), Vector3(0.38, 0.86, -0.5)], [Vector2.ONE * 0.065, Vector2.ONE * 0.062, Vector2.ONE * 0.06, Vector2.ONE * 0.057, Vector2.ONE * 0.053, Vector2.ONE * 0.045], [fur_low, fur, fur, fur, paw, paw_low], 9, Vector3(1, 0, 1).normalized())
	s.bone("tail3")
	_bolt(s, Vector3(0.39, 0.8, -0.5), Vector3(0.1, 1, 0), Vector3(0.4, 0, 1), 0.23)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.24, 0.72, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.22, -0.24, 0.12)
		s.limb([sh + Vector3(-side * 0.03, 0.01, 0), sh + Vector3(side * 0.16, -0.1, 0.0), wrist], [Vector2(0.09, 0.09), Vector2(0.082, 0.082), Vector2(0.08, 0.08)], [fur, fur, fur_low], 9, Vector3.BACK)
		s.gloss(0.5)
		s.ring(wrist + Vector3(-side * 0.02, 0.03, -0.025), Vector3(-side * 0.35, 0.8, -0.7), 0.083, 0.024, Color("f4c040"), Color("a8681c"), 14, 5)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.015, -0.05, 0.035), Vector3(0.095, 0.088, 0.1), paw, paw_low, 10, 7)
		s.ball(wrist + Vector3(-side * 0.065, -0.03, 0.08), Vector3(0.036, 0.036, 0.05), paw, paw_low, 7, 5)
		if side < 0.0:
			_bolt(s, wrist + Vector3(0.06, -0.24, 0.0), Vector3(-0.42, 1, 0.3), Vector3(0.15, -0.2, 1), 0.36, BOLT, BOLT_LOW, 0.075)
	s.bone("head", "chest", Vector3(0, 0.82, 0.02))
	var c := Vector3(0, 1.1, 0.05)
	var r := Vector3(0.42, 0.37, 0.37)
	s.ball(c, r, fur.lightened(0.05), fur_low, 22, 13)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", Vector3(side * 0.38, 1.1, 0))
		s.ball(Vector3(side * 0.5, 1.12, -0.01), Vector3(0.17, 0.18, 0.07), fur, fur_low, 13, 7, Basis(Vector3.UP, -side * 0.25))
		s.ball(Vector3(side * 0.505, 1.115, 0.035), Vector3(0.115, 0.125, 0.045), Color("f49c8c"), Color("d8685c"), 11, 6, Basis(Vector3.UP, -side * 0.25))
	s.bone("head")
	# The face: a heart of pale skin, a soft muzzle.
	var heart := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		var x := cos(a) * 0.8
		heart.append(Vector2(x, sin(a) * 0.68 + (0.16 * absf(cos(a)) if sin(a) > 0.0 else 0.0) - (0.2 * (1.0 - absf(cos(a))) if sin(a) > 0.0 else 0.0)))
	s.patch(c, r, 0, -4, heart, face, face_low, 0.012, 5)
	var mc := Vector3(0, 0.975, 0.34)
	var mr := Vector3(0.2, 0.13, 0.14)
	s.ball(mc, mr, face.lightened(0.1), face_low, 16, 9)
	s.paint(T.UNLIT)
	s.ball(mc + Vector3(0, 0.085, 0.125), Vector3(0.042, 0.026, 0.026), Color("7a3a2c"), Color("5a2824"), 9, 6)
	s.paint(T.LIT)
	s.mouth(mc, mr, 0, -2, 0.52, 0.62, 2)
	s.eyes("head", c, r, 25, 7, 0.126, Color("1c6cc0"), Color("5ae4ff"), "cute", fur_low, 0.86)
	for side: float in [-1.0, 1.0]:
		s.paint(T.GLOW)
		s.patch(c, r, side * 60, -14, _spun(T.bolt(0.15), side * 0.5), SPARK, SPARK_LOW, 0.018, 1)
		s.paint(T.LIT)
		s.line_on(c, r, side * 25, 32, PackedVector2Array([Vector2(-0.15, -0.02 + side * 0.03), Vector2(0, 0.035), Vector2(0.15, -0.02 - side * 0.03)]), 0.024, paw)
	# A headband with a storm stone, and hair that never lies down.
	var band := []
	for i in 15:
		var a := lerpf(-PI, PI, float(i) / 14.0)
		band.append(c + Vector3(sin(a) * 0.4, 0.19 + 0.035 * cos(a), cos(a) * (0.335 if absf(a) < 1.6 else 0.36)))
	s.tube(band, [Vector2(0.03, 0.05)], [cloth], 6, Vector3.UP)
	s.gloss(0.6)
	s.ball(c + Vector3(0, 0.225, 0.345), Vector3(0.075, 0.06, 0.035), Color("f4c040"), Color("a8681c"), 11, 6)
	s.paint(T.GLOW)
	s.ball(c + Vector3(0, 0.225, 0.37), Vector3(0.045, 0.038, 0.022), SPARK, SPARK_LOW, 9, 5)
	s.paint(T.LIT, 0.0)
	s.bone("sway_knot", "head", c + Vector3(0, 0.17, -0.38))
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.02, 0.16, -0.37), Vector3(side * 0.7, 0.1, -0.7), Vector3(0, -0.7, 0), 0.3, Vector2(0.06, 0.022), cloth, cloth_low.lerp(cloth, 0.5), Vector3.UP, 5, 6)
	s.bone("sway_hair", "head", c + Vector3(0, 0.28, 0))
	for k: Array in [[0.05, 0.27, 0.14, 0.9, 0.6, 0.5, 0.26, 0.1], [0.2, 0.24, 0.05, 1.2, 0.7, 0.0, 0.3, 0.1], [-0.12, 0.28, 0.1, -0.2, 1.0, 0.3, 0.3, 0.11], [0.05, 0.32, 0.0, 0.35, 1.0, -0.1, 0.44, 0.14], [-0.22, 0.22, -0.04, -0.9, 0.8, -0.1, 0.3, 0.11], [0.22, 0.17, -0.14, 1.0, 0.4, -0.5, 0.26, 0.1], [-0.08, 0.28, -0.15, -0.3, 0.9, -0.6, 0.4, 0.14], [0.13, 0.22, -0.22, 0.5, 0.6, -1.0, 0.34, 0.13], [-0.16, 0.14, -0.27, -0.7, 0.35, -1.0, 0.3, 0.12], [0.02, 0.04, -0.33, 0.1, 0.0, -1.0, 0.24, 0.11]]:
		s.spike(c + Vector3(k[0], float(k[1]) - 0.03, k[2]), Vector3(k[3], k[4], k[5]), Vector3(0.22, 0.12, -0.12), k[6], k[7], paw.lerp(paw_low, 0.3), Color("ff9a34"), 5, 7)


static func _spun(outline: PackedVector2Array, angle: float) -> PackedVector2Array:
	for i in outline.size():
		outline[i] = outline[i].rotated(angle)
	return outline


## นกสายฟ้า: a round little thunderbird, bolts for a crest and a tail.
func volt_pigeon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("b8e8ff")
	s.rim_amount = 0.5
	var blue := Color("2c78f0")
	var navy := Color("2438a4")
	var white := Color("d4dcec")
	var white_low := Color("94a8d4")
	var beak := Color("ffb01c")
	var c := Vector3(0, 0.6, 0)
	var r := Vector3(0.5, 0.47, 0.46)
	var skin := s.tris()
	var rows := []
	for k: Array in [[0.12, 0.0, 0.0], [0.13, 0.16, 0.0], [0.19, 0.32, 0.0], [0.3, 0.44, 0.01], [0.44, 0.5, 0.015], [0.58, 0.51, 0.02], [0.72, 0.48, 0.03], [0.85, 0.415, 0.04], [0.96, 0.31, 0.04], [1.04, 0.18, 0.03], [1.075, 0.0, 0.03]]:
		rows.append({"c": Vector3(0, k[0], k[2]), "u": Vector3(maxf(k[1], 0.001), 0, 0), "w": Vector3(0, 0, maxf(k[1], 0.001) * 0.93), "col": navy.lerp(blue, clampf(float(k[0]) * 1.5 - 0.15, 0.0, 1.0))})
	s.loft(rows, 28)
	s.cling(skin)
	# White front: two cheeks and a bib ending in points.
	s.patch(c, r, 0, -22, PackedVector2Array([Vector2(0.62, 0.62), Vector2(0.3, 0.72), Vector2(0, 0.5), Vector2(-0.3, 0.72), Vector2(-0.62, 0.62), Vector2(-0.76, 0.3), Vector2(-0.7, 0.0), Vector2(-0.78, -0.22), Vector2(-0.52, -0.26), Vector2(-0.5, -0.5), Vector2(-0.26, -0.46), Vector2(0, -0.72), Vector2(0.26, -0.46), Vector2(0.5, -0.5), Vector2(0.52, -0.26), Vector2(0.78, -0.22), Vector2(0.7, 0.0), Vector2(0.76, 0.3)]), white, white_low, 0.01, 5)
	s.paint(T.GLOW)
	s.patch(c, r, 0, -34, T.bolt(0.22), BOLT, BOLT_LOW, 0.022, 2)
	s.paint(T.LIT)
	s.eyes("body", c, r, 29, 14, 0.165, Color("c05a08"), Color("ffd83a"), "angry", navy, 0.88)
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 53, 0, T.circle(0.1, 0.075, 10), Color("ff9e4a"), Color("ff9e4a"), 0.016, 2)
	# A dark hood that runs down the back in a flash, bars on the flanks.
	s.patch(c, r, 180, 40, _spun(T.bolt(0.62), PI), navy, navy, 0.008, 4)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			s.patch(c, r, side * (84.0 + 24.0 * k), -14 - 4 * k, _spun(T.leaf(0.4 - 0.08 * k, 0.085), side * 0.9), navy, navy, 0.008, 3)
	s.patch(c, r, 0, 47, PackedVector2Array([Vector2(-0.3, 0.3), Vector2(0.3, 0.3), Vector2(0.17, 0.05), Vector2(0.0, -0.26), Vector2(-0.17, 0.05)]), navy, navy, 0.008, 3)
	s.cling()
	# The beak.
	s.gloss(0.4)
	s.tube([Vector3(0, 0.64, 0.34), Vector3(0, 0.65, 0.48), Vector3(0, 0.625, 0.57), Vector3(0, 0.565, 0.64), Vector3(0, 0.51, 0.645)], [Vector2(0.12, 0.15), Vector2(0.1, 0.13), Vector2(0.07, 0.09), Vector2(0.035, 0.045), Vector2(0.002, 0.002)], [beak.lightened(0.1), beak, beak, beak.darkened(0.15), beak.darkened(0.25)], 12)
	s.bone("jaw", "body", Vector3(0, 0.55, 0.4))
	s.tube([Vector3(0, 0.55, 0.36), Vector3(0, 0.54, 0.5), Vector3(0, 0.53, 0.62)], [Vector2(0.06, 0.11), Vector2(0.05, 0.085), Vector2(0.004, 0.01)], [Color("e07c18")], 10)
	s.gloss(0.0)
	# The crest.
	s.bone("sway_crest", "body", Vector3(0, 1.0, 0.0))
	for k: Array in [[0.0, 0.06, 0.05, 0.25], [0.12, 0.02, 0.62, 0.19], [-0.12, 0.02, -0.62, 0.19]]:
		_bolt(s, Vector3(k[0], 0.98, k[1]), Vector3(k[2], 1, -0.3), Vector3(0, 0.3, 1), k[3])
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.wing_feather(side, Vector3(side * 0.42, 0.68, -0.06), 0.7, 0.66, blue, Color("58b4ff"), Color("ffd23a"), "body", 7)
		# Blue coverts on the back of the wing too.
		for k in 7:
			var u := float(k) / 6.0
			s.bone(("wing_" if k < 3 else "wing2_") + tag)
			s.tuft(Vector3(side * (0.46 + 0.42 * u), 0.72 + 0.27 * minf(u * 1.5, 1.0), -0.13 - 0.06 * u), Vector3(side * (0.35 + 0.75 * u), -0.95 + 1.15 * u, -0.1), Vector3(0, -0.1, 0), 0.24 + 0.16 * u, Vector2(0.085, 0.026), navy, blue, Vector3.BACK, 4, 6)
		s.bone("leg_" + tag, "body", Vector3(side * 0.17, 0.2, 0.04))
		s.limb([Vector3(side * 0.17, 0.2, 0.04), Vector3(side * 0.18, 0.05, 0.08)], [Vector2.ONE * 0.045, Vector2.ONE * 0.036], [beak.darkened(0.15)], 7)
		for k in 3:
			var d := Vector3((float(k) - 1.0) * 0.6, -0.25, 1).normalized()
			s.limb([Vector3(side * 0.18, 0.04, 0.09), Vector3(side * 0.18, 0.04, 0.09) + d * 0.12], [Vector2.ONE * 0.032, Vector2.ONE * 0.02], [beak, beak.darkened(0.15)], 6, Vector3.UP)
	s.bone("tail", "body", Vector3(0, 0.42, -0.36))
	for k: Array in [[0.0, 0.0, 0.36], [0.13, 0.95, 0.25], [-0.13, -0.95, 0.25]]:
		_bolt(s, Vector3(k[0], 0.4, -0.34), Vector3(k[1], 0.75, -0.8), Vector3(0, 0.8, 0.75), k[2], BOLT, BOLT_LOW, 0.05)
		s.tuft(Vector3(float(k[0]) * 1.1, 0.4, -0.3), Vector3(float(k[1]) * 1.1, 0.35, -1), Vector3(0, 0.1, 0), 0.38, Vector2(0.11, 0.035), navy, blue, Vector3.UP, 4, 6)


## นินจาพายุ: a swift ninja in a white fox's mask, a red scarf in the gale, a blade of lightning in each hand.
func storm_ninja(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("c0fff4")
	s.rim_amount = 0.45
	var garb := Color("1fa49c")
	var garb_low := Color("146070")
	var dark := Color("2c3464")
	var dark_low := Color("1e2246")
	var white := Color("dcdce6")
	var white_low := Color("a4acc8")
	var red := Color("e8344a")
	var red_low := Color("9c1c44")
	var gold := Color("f4c040")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.14, 0.42, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.05, -0.12, 0.02), hip + Vector3(side * 0.05, -0.2, 0.01)], [Vector2(0.135, 0.135), Vector2(0.13, 0.13), Vector2(0.1, 0.1)], [garb, garb, garb_low], 9)
		s.limb([hip + Vector3(side * 0.05, -0.19, 0.01), hip + Vector3(side * 0.055, -0.33, 0.01)], [Vector2.ONE * 0.09, Vector2.ONE * 0.085], [white_low, white_low], 9)
		for k in 2:
			s.ring(hip + Vector3(side * 0.05, -0.2 - 0.07 * k, 0.01), Vector3(side * 0.25, 1, 0.1), 0.088, 0.02, white, white_low, 12, 5)
		s.ball(hip + Vector3(side * 0.055, -0.35, 0.06), Vector3(0.1, 0.075, 0.155), dark, dark_low, 11, 7)
	s.bone("chest", "body", Vector3(0, 0.46, 0))
	var bc := Vector3(0, 0.62, 0)
	var br := Vector3(0.27, 0.27, 0.22)
	s.ball(bc, br, garb, garb_low, 16, 11)
	# The wrapped front, the sash and its tails.
	s.patch(bc, br, 0, 24, PackedVector2Array([Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.06, -0.52), Vector2(-0.06, -0.52)]), dark, dark, 0.01, 3)
	s.line_on(bc, br, 0, 20, PackedVector2Array([Vector2(0.52, 0.56), Vector2(0.3, 0.12), Vector2(-0.02, -0.42), Vector2(-0.2, -0.75)]), 0.022, white, false)
	s.line_on(bc, br, 0, 20, PackedVector2Array([Vector2(-0.52, 0.56), Vector2(-0.3, 0.12), Vector2(0.0, -0.4)]), 0.022, white, false)
	s.ring(Vector3(0, 0.5, 0), Vector3.UP, 0.245, 0.045, dark, dark_low, 18, 5, 0.84)
	s.ring(Vector3(0, 0.5, 0), Vector3.UP, 0.262, 0.018, gold, Color("a8681c"), 20, 5, 0.84)
	for k in 9:
		var a := TAU * float(k) / 9.0 + 0.2
		var o := Vector3(cos(a), 0, sin(a) * 0.85)
		s.tuft(Vector3(0, 0.48, 0) + o * 0.22, o * 0.5 + Vector3(0, -1, 0), Vector3.ZERO, 0.24, Vector2(0.095, 0.03), garb, garb_low, o, 3, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.24, 0.77, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.2, 0.13)
		s.limb([sh + Vector3(-side * 0.03, 0, 0), sh + Vector3(side * 0.13, -0.09, 0.01), wrist], [Vector2(0.105, 0.105), Vector2(0.1, 0.1), Vector2(0.07, 0.07)], [garb, garb, garb_low], 9, Vector3.BACK)
		s.gloss(0.4)
		s.limb([sh + Vector3(side * 0.12, -0.09, 0.02), wrist + Vector3(-side * 0.01, 0.01, -0.01)], [Vector2.ONE * 0.1, Vector2.ONE * 0.082], [dark.lightened(0.12), dark], 9, Vector3.BACK)
		s.ball(sh + Vector3(side * 0.05, 0.045, 0), Vector3(0.14, 0.09, 0.14), dark.lightened(0.15), dark_low, 11, 7)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.015, -0.03, 0.03), Vector3(0.075, 0.075, 0.08), white, white_low, 9, 7)
		_blade(s, wrist + Vector3(side * 0.02, -0.03, 0.05), Vector3(side * 0.75, 0.55, 0.6), gold, dark)
	# The scarf: a thick loop and two long tails on the wind.
	s.bone("chest")
	s.ring(Vector3(0, 0.86, 0.01), Vector3(0, 1, 0.12), 0.215, 0.088, red, red_low, 20, 8)
	s.bone("sway_scarf", "chest", Vector3(0.1, 0.88, -0.2))
	s.flex(["sway_scarf_a", "sway_scarf_b"], "sway_scarf", [Vector3(0.08, 0.88, -0.2), Vector3(0.24, 0.92, -0.42), Vector3(0.42, 0.84, -0.62), Vector3(0.62, 0.9, -0.8), Vector3(0.84, 0.86, -0.92)], [Vector2(0.03, 0.09), Vector2(0.024, 0.11), Vector2(0.022, 0.12), Vector2(0.02, 0.12), Vector2(0.012, 0.03)], [red_low, red, red, red, red.lightened(0.1)], 8, Vector3.UP)
	s.flex(["sway_scarf_c", "sway_scarf_d"], "sway_scarf", [Vector3(0.0, 0.88, -0.2), Vector3(0.04, 0.8, -0.42), Vector3(0.16, 0.68, -0.6), Vector3(0.2, 0.62, -0.82)], [Vector2(0.03, 0.08), Vector2(0.024, 0.1), Vector2(0.022, 0.105), Vector2(0.012, 0.03)], [red_low, red_low, red, red], 8, Vector3.UP)
	s.bone("head", "chest", Vector3(0, 0.9, 0.02))
	var c := Vector3(0, 1.2, 0.05)
	var r := Vector3(0.41, 0.36, 0.37)
	s.ball(c, r, garb.lightened(0.05), garb_low, 22, 13)
	# The mask.
	s.gloss(0.25)
	s.patch(c, r * 1.03, 0, -4, PackedVector2Array([Vector2(0.88, 0.5), Vector2(0.72, 0.84), Vector2(0.4, 1.0), Vector2(0, 0.88), Vector2(-0.4, 1.0), Vector2(-0.72, 0.84), Vector2(-0.88, 0.5), Vector2(-0.94, 0.12), Vector2(-0.8, -0.28), Vector2(-0.45, -0.56), Vector2(0, -0.72), Vector2(0.45, -0.56), Vector2(0.8, -0.28), Vector2(0.94, 0.12)]), white, white_low, 0.022, 5)
	s.limb([Vector3(0, 1.11, 0.34), Vector3(0, 1.085, 0.46), Vector3(0, 1.075, 0.52)], [Vector2(0.13, 0.17), Vector2(0.08, 0.1), Vector2(0.05, 0.06)], [white, white, white], 9)
	s.gloss(0.0)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.105, 0.56), Vector3(0.045, 0.034, 0.03), Color("2a1c30"), Color("2a1c30"), 9, 6)
	s.paint(T.LIT)
	var m := r * 1.055
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var flip := func(pts: Array) -> PackedVector2Array:
			var out := PackedVector2Array()
			for p: Vector2 in pts:
				out.append(Vector2(p.x * side, p.y))
			return out
		s.patch(c, m, side * 30, 7, flip.call([Vector2(0.18, 0.22), Vector2(0.5, 0.44), Vector2(0.4, 0.12), Vector2(0.36, -0.04), Vector2(0.24, -0.12)]), red, red, 0.006, 2)
		s.patch(c, m, side * 7, 26, flip.call([Vector2(0.0, -0.1), Vector2(0.05, 0.1), Vector2(0.17, 0.2), Vector2(0.1, 0.02)]), red, red, 0.006, 2)
		for k in 2:
			s.line_on(c, m, side * 46, -20 - 9 * k, PackedVector2Array([Vector2(-0.13, 0.0), Vector2(0, 0.015 * side), Vector2(0.13, 0.05 * side)]), 0.017, red)
		s.bone("ear_" + tag, "head", Vector3(side * 0.24, 1.46, 0.08))
		var ear := PackedVector2Array([Vector2(-0.13, 0), Vector2(0.13, 0), Vector2(0.115, 0.13), Vector2(0.02, 0.36), Vector2(-0.075, 0.22), Vector2(-0.125, 0.1)])
		if side < 0.0:
			for i in ear.size():
				ear[i].x = -ear[i].x
		var at := _at(Vector3(side * 0.22, 1.42, 0.12), Vector3(side * 0.3, 1, -0.05), Vector3(side * 0.12, 0, 1))
		s.plate(ear, at, 0.07, white, white_low, white_low, 0.02)
		for i in ear.size():
			ear[i] = ear[i] * 0.62 + Vector2(0, 0.05)
		s.plate(ear, at.translated_local(Vector3(0, 0, 0.05)), 0.03, red, red_low, red_low, 0.012)
		s.bone("head")
	s.eyes("head", c, m, 28, 5, 0.112, Color("c86a08"), Color("ffe04a"), "angry", red_low, 0.92)
	# A silver tail of hair, tied high.
	s.bone("sway_hair", "head", Vector3(0, 1.44, -0.22))
	s.ring(Vector3(0, 1.45, -0.21), Vector3(0, 0.7, -0.7), 0.075, 0.035, red, red_low, 10, 5)
	for k: Array in [[0.0, 1.0, -0.5, 0.5], [0.45, 0.85, -0.6, 0.42], [-0.45, 0.85, -0.6, 0.42], [0.22, 0.5, -0.9, 0.44], [-0.22, 0.5, -0.9, 0.44], [0.0, 0.2, -1.0, 0.4]]:
		s.tuft(Vector3(0, 1.45, -0.22), Vector3(k[0], k[1], k[2]), Vector3(0, -0.35, -0.4), k[3], Vector2(0.075, 0.07), Color("a8b0d0"), Color("e4e8f8"), Vector3.RIGHT, 4, 6)


## A short sword whose blade is a captured flash.
func _blade(s: T, at: Vector3, dir: Vector3, gold: Color, dark: Color) -> void:
	var up := dir.normalized()
	s.limb([at - up * 0.12, at + up * 0.07], [Vector2.ONE * 0.032], [dark], 8)
	s.gloss(0.6)
	s.ball(at - up * 0.14, Vector3.ONE * 0.04, gold, gold.darkened(0.3), 8, 5)
	s.ring(at + up * 0.09, up, 0.052, 0.026, gold, gold.darkened(0.3), 10, 5)
	s.gloss(0.0)
	s.paint(T.GLOW)
	var edge := PackedVector2Array([Vector2(-0.04, 0), Vector2(0.04, 0), Vector2(0.05, 0.22), Vector2(0.085, 0.21), Vector2(0.05, 0.46), Vector2(-0.015, 0.6), Vector2(-0.04, 0.36), Vector2(-0.075, 0.37)])
	s.plate(edge, _at(at + up * 0.09, up, Vector3(0, 0.45, 1)), 0.035, SPARK, SPARK_LOW, SPARK_LOW, 0.0)
	s.paint(T.LIT)


## ยักษ์หินสายฟ้า: a temple giant hewn from the mountain, storm light in its cracks: chada, tusks and a great club.
func thunder_golem(s: T) -> void:
	s.rig = "biped"
	s.strike = "spin"
	s.rim = Color("c8f4ff")
	s.rim_amount = 0.35
	var stone := Color("c0a88c")
	var stone_low := Color("6c5660")
	var dark := Color("8a7078")
	var dark_low := Color("50405a")
	var gold := Color("f0ac34")
	var gold_low := Color("9a5a20")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.27, 0.5, 0)
		s.bone("leg_" + tag, "body", hip)
		_block(s, hip + Vector3(side * 0.02, -0.12, 0), Vector3(0.19, 0.22, 0.2), stone, stone_low)
		s.gloss(0.4)
		s.ring(hip + Vector3(side * 0.03, -0.27, 0.01), Vector3.UP, 0.195, 0.045, gold, gold_low, 10, 5)
		s.gloss(0.0)
		_block(s, hip + Vector3(side * 0.05, -0.39, 0.07), Vector3(0.22, 0.115, 0.29), dark, dark_low)
		for k in 3:
			_block(s, hip + Vector3(side * 0.05 + (float(k) - 1.0) * 0.135, -0.42, 0.34), Vector3(0.062, 0.07, 0.07), stone, stone_low, Basis(), 0.6)
	_block(s, Vector3(0, 0.56, 0), Vector3(0.38, 0.18, 0.29), dark, dark_low)
	# The carved sash.
	var flap := PackedVector2Array([Vector2(-0.13, 0), Vector2(0.13, 0), Vector2(0.17, -0.27), Vector2(0, -0.42), Vector2(-0.17, -0.27)])
	s.gloss(0.3)
	s.plate(flap, _at(Vector3(0, 0.62, 0.32), Vector3(0, 1, -0.12), Vector3.BACK), 0.06, gold, gold_low, gold_low, 0.0)
	for i in flap.size():
		flap[i] = Vector2(flap[i].x * 0.68, flap[i].y * 0.76 - 0.03)
	s.plate(flap, _at(Vector3(0, 0.62, 0.345), Vector3(0, 1, -0.12), Vector3.BACK), 0.05, Color("2c8c94"), Color("1c5468"), Color("1c5468"), 0.0)
	s.gloss(0.0)
	s.bone("chest", "body", Vector3(0, 0.66, 0))
	var bc := Vector3(0, 0.99, -0.01)
	var bh := Vector3(0.53, 0.35, 0.37)
	var skin := s.tris()
	_block(s, bc, bh, stone, stone_low, Basis(), 0.46, 0.1)
	s.cling(skin)
	s.paint(T.GLOW)
	_crack(s, bc, bh, 40, 4, [Vector2(-0.35, -0.1), Vector2(-0.12, 0.08), Vector2(-0.04, -0.1), Vector2(0.22, 0.12), Vector2(0.3, 0.42)])
	_crack(s, bc, bh, -42, -6, [Vector2(0.32, 0.16), Vector2(0.1, -0.06), Vector2(0.02, 0.12), Vector2(-0.2, -0.14), Vector2(-0.26, -0.4)])
	_crack(s, bc, bh, 176, 10, [Vector2(-0.6, 0.3), Vector2(-0.24, 0.1), Vector2(-0.12, 0.3), Vector2(0.14, -0.06), Vector2(0.24, 0.12), Vector2(0.6, -0.3)])
	s.paint(T.LIT)
	s.cling()
	# Its heart: a storm crystal in a gold sun.
	s.gloss(0.5)
	for i in 6:
		var a := TAU * float(i) / 6.0
		var o := Vector3(cos(a), sin(a), 0)
		s.spike(Vector3(0, 1.0, 0.36) + o * 0.1, o + Vector3(0, 0, 0.1), Vector3.ZERO, 0.11, 0.045, gold, gold.lightened(0.2), 2, 5)
	s.ball(Vector3(0, 1.0, 0.36), Vector3(0.145, 0.145, 0.06), gold, gold_low, 12, 7)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.0, 0.39), Vector3(0.095, 0.095, 0.06), SPARK, SPARK_LOW, 10, 7)
	s.paint(T.LIT, 0.4)
	s.ring(Vector3(0, 0.67, 0), Vector3.UP, 0.4, 0.05, gold, gold_low, 20, 5, 0.78)
	s.gloss(0.0)
	# Crystals grown from its back.
	for k: Array in [[0.16, 1.24, -0.28, 0.25, 0.46, 0.09], [-0.12, 1.26, -0.3, -0.15, 0.56, 0.1], [0.02, 1.02, -0.36, 0.05, 0.4, 0.085], [-0.3, 1.16, -0.26, -0.5, 0.34, 0.07], [0.34, 1.14, -0.24, 0.6, 0.3, 0.065]]:
		_crystal(s, Vector3(k[0], k[1], k[2]), Vector3(k[3], 0.8, -0.75), k[4], k[5])
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.58, 1.18, 0)
		s.bone("arm_" + tag, "chest", sh)
		_block(s, sh + Vector3(side * 0.06, 0.0, 0), Vector3(0.21, 0.2, 0.22), stone, stone_low)
		_block(s, sh + Vector3(side * 0.12, -0.24, 0.03), Vector3(0.13, 0.15, 0.13), dark, dark_low, Basis(), 0.6)
		# Upturned gold on the shoulder.
		s.gloss(0.5)
		s.ring(sh + Vector3(side * 0.06, 0.1, 0), Vector3(side * 0.2, 1, 0), 0.225, 0.04, gold, gold_low, 10, 5)
		s.spike(sh + Vector3(side * 0.2, 0.1, 0), Vector3(side, 0.25, 0), Vector3(-side * 0.1, 0.75, 0), 0.3, 0.1, gold_low, gold.lightened(0.15), 5, 7)
		s.gloss(0.0)
		var wrist := sh + Vector3(side * 0.17, -0.44, 0.1)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		var fore := s.tris()
		_block(s, wrist + Vector3(0, -0.02, 0.02), Vector3(0.2, 0.2, 0.21), stone, stone_low, Basis(Vector3.BACK, side * 0.12), 0.42, -0.1)
		s.cling(fore)
		s.paint(T.GLOW)
		_crack(s, wrist, Vector3(0.2, 0.2, 0.21), side * 52, 8, [Vector2(-0.5, 0.2), Vector2(-0.1, -0.05), Vector2(0.05, 0.2), Vector2(0.45, -0.25)], 0.017)
		s.paint(T.LIT)
		s.cling()
		s.gloss(0.4)
		s.ring(wrist + Vector3(side * 0.02, -0.17, 0.03), Vector3(side * 0.12, 1, 0), 0.19, 0.036, gold, gold_low, 10, 5)
		s.gloss(0.0)
		_block(s, wrist + Vector3(side * 0.03, -0.29, 0.06), Vector3(0.165, 0.12, 0.17), dark, dark_low)
		for k in 3:
			_block(s, wrist + Vector3(side * 0.03 + (float(k) - 1.0) * 0.1, -0.32, 0.2), Vector3(0.052, 0.085, 0.06), dark, dark_low, Basis(), 0.55)
		if side < 0.0:
			_grabong(s, wrist + Vector3(-0.03, -0.3, 0.2), gold, gold_low, dark, dark_low)
	s.bone("head", "chest", Vector3(0, 1.32, 0.06))
	var c := Vector3(0, 1.6, 0.13)
	var h := Vector3(0.43, 0.35, 0.36)
	var face := s.tris()
	_block(s, c, h, stone.lightened(0.05), stone_low.lightened(0.08), Basis(), 0.62)
	s.cling(face)
	s.eyes("head", c, h, 27, 7, 0.128, Color("0c5cb0"), Color("7af4ff"), "angry", dark_low.lightened(0.12), 0.9)
	# A row of teeth and the tusks of a yaksha.
	s.paint(T.UNLIT)
	s.patch(c, h, 0, -26, PackedVector2Array([Vector2(-0.5, 0.12), Vector2(0, 0.06), Vector2(0.5, 0.12), Vector2(0.42, -0.1), Vector2(0, -0.16), Vector2(-0.42, -0.1)]), Color("3a2438"), Color("3a2438"), 0.01, 2)
	for i in 6:
		var x := (float(i) - 2.5) * 0.135
		s.patch(c, h, 0, -26, PackedVector2Array([Vector2(x - 0.056, 0.055), Vector2(x + 0.056, 0.055), Vector2(x + 0.05, -0.06), Vector2(x - 0.05, -0.06)]), Color("f0e6cc"), Color("d8c8a4"), 0.02, 1)
	s.paint(T.LIT)
	s.paint(T.GLOW)
	_crack(s, c, h, 62, 0, [Vector2(-0.1, -0.5), Vector2(0.06, -0.2), Vector2(-0.06, -0.08), Vector2(0.1, 0.3)], 0.016)
	s.paint(T.LIT)
	s.cling()
	s.ball(c + Vector3(0, -0.03, 0.36), Vector3(0.115, 0.075, 0.08), stone.lightened(0.14), stone, 10, 6)
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * 0.085, -0.05, 0.35), Vector3(0.06, 0.05, 0.06), stone.lightened(0.1), stone, 9, 6)
		s.gloss(0.3)
		s.spike(c + Vector3(side * 0.24, -0.2, 0.28), Vector3(side * 0.45, 1, 0.35), Vector3(-side * 0.25, 0, -0.1), 0.2, 0.05, Color("f0e2bc"), Color.WHITE, 5, 8)
		# The crown's flares behind the ears.
		s.gloss(0.5)
		var flare := PackedVector2Array([Vector2(-0.05, -0.16), Vector2(0.1, -0.12), Vector2(0.17, 0.04), Vector2(0.12, 0.2), Vector2(0.17, 0.42), Vector2(0.0, 0.26), Vector2(-0.06, 0.1)])
		if side < 0.0:
			for i in flare.size():
				flare[i].x = -flare[i].x
		s.plate(flare, _at(c + Vector3(side * 0.42, 0.04, 0.0), Vector3(side * 0.12, 1, 0), Vector3(side * 0.25, 0, 1)), 0.06, gold.lightened(0.1), gold_low, gold_low, 0.015)
		s.gloss(0.0)
	# The chada, tier on tier.
	s.gloss(0.5)
	var rows := []
	for k: Array in [[1.8, 0.36, 0], [1.82, 0.42, 0], [1.89, 0.42, 1], [1.91, 0.35, 0], [1.93, 0.345, 2], [1.99, 0.33, 2], [2.0, 0.355, 0], [2.05, 0.345, 1], [2.07, 0.27, 0], [2.09, 0.265, 2], [2.16, 0.24, 2], [2.17, 0.265, 0], [2.215, 0.25, 1], [2.235, 0.18, 0], [2.3, 0.165, 2], [2.33, 0.19, 1], [2.37, 0.12, 0], [2.46, 0.085, 1], [2.62, 0.045, 1], [2.78, 0.002, 1]]:
		var tint: Color = [gold_low, gold, Color("2c8c94")][k[2]]
		rows.append({"c": Vector3(0, float(k[0]), 0.1 - (float(k[0]) - 1.8) * 0.12), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.94), "col": tint})
	s.loft(rows, 13)
	s.plate(T.leaf(0.24, 0.1), _at(Vector3(0, 1.86, 0.49), Vector3(0, 1, -0.1), Vector3.BACK), 0.05, gold.lightened(0.15), gold_low, gold_low, 0.02)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.94, 0.53), Vector3(0.045, 0.06, 0.035), SPARK, SPARK_LOW, 9, 6)
	s.paint(T.LIT, 0.0)


func _crack(s: T, c: Vector3, h: Vector3, yaw: float, pitch: float, pts: Array, width := 0.024) -> void:
	s.line_on(c, h, yaw, pitch, PackedVector2Array(pts), width, SPARK)


## A six-sided crystal, its tip nearly white.
func _crystal(s: T, p: Vector3, dir: Vector3, length: float, r: float) -> void:
	var up := dir.normalized()
	s.paint(T.GLOW)
	s.tube([p - up * 0.04, p + up * length * 0.62, p + up * length], [Vector2.ONE * r * 0.75, Vector2.ONE * r, Vector2.ONE * 0.002], [SPARK_LOW.darkened(0.2), SPARK, Color("e4fdff")], 6)
	s.paint(T.LIT)


## The temple guardian's club: ribs of stone, bands of gold, a spark in its head.
func _grabong(s: T, at: Vector3, gold: Color, gold_low: Color, stone: Color, stone_low: Color) -> void:
	var up := Vector3(-0.3, 1, 0.3).normalized()
	var row := func(k: float, r: float, col: Color) -> Dictionary:
		var x := up.cross(Vector3.RIGHT).normalized()
		return {"c": at + up * k, "u": Vector3.RIGHT * r, "w": x * r, "col": col}
	s.loft([row.call(-0.34, 0.001, gold_low), row.call(-0.32, 0.06, gold), row.call(-0.24, 0.07, gold), row.call(-0.22, 0.045, stone_low), row.call(0.16, 0.05, stone_low), row.call(0.18, 0.09, gold_low), row.call(0.24, 0.095, gold), row.call(0.26, 0.085, stone), row.call(0.4, 0.13, stone), row.call(0.42, 0.155, gold_low), row.call(0.48, 0.16, gold), row.call(0.5, 0.135, stone), row.call(0.64, 0.165, stone), row.call(0.66, 0.185, gold_low), row.call(0.72, 0.18, gold), row.call(0.75, 0.12, gold_low), row.call(0.76, 0.001, gold_low)], 8)
	_crystal(s, at + up * 0.74, up, 0.22, 0.085)


## จอมเวทพายุ: a tiny old mage with a cloud for a beard and another for a chair.
func storm_wizard(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("e0d0ff")
	s.rim_amount = 0.4
	var robe := Color("6c40d0")
	var robe_low := Color("3a2288")
	var gold := Color("f4c040")
	var gold_low := Color("a8681c")
	var skin := Color("f0b890")
	var skin_low := Color("d08868")
	var cloud := Color("d2d8f0")
	var cloud_low := Color("8890c4")
	var storm := Color("8c94d0")
	var storm_low := Color("363a86")
	# The chair: a small thunderhead.
	_puffs(s, [[Vector3(0, 0.34, 0), 0.34], [Vector3(0.36, 0.32, 0.1), 0.25], [Vector3(-0.36, 0.33, 0.08), 0.26], [Vector3(0.2, 0.28, 0.34), 0.22], [Vector3(-0.18, 0.27, 0.36), 0.23], [Vector3(0.22, 0.34, -0.3), 0.27], [Vector3(-0.24, 0.32, -0.28), 0.25]], storm, storm_low, 9, 6)
	s.bone("tail", "body", Vector3(0, 0.3, -0.4))
	_puffs(s, [[Vector3(0.06, 0.3, -0.5), 0.19], [Vector3(0.18, 0.36, -0.72), 0.13], [Vector3(0.32, 0.46, -0.86), 0.08]], storm, storm_low, 8, 5)
	s.bone("sway_rain", "body", Vector3(0, 0.2, 0))
	for k: Array in [[0.24, 0.12, 0.2, 0.12], [-0.22, 0.1, 0.16, 0.15], [0.02, 0.06, -0.16, 0.12]]:
		_bolt(s, Vector3(k[0], float(k[1]) - float(k[3]) * 1.4, k[2]), Vector3.UP, Vector3.BACK, k[3], BOLT, BOLT_LOW, 0.04)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	var rows := []
	for k: Array in [[0.44, 0.38, 0.0], [0.56, 0.355, 0.3], [0.7, 0.3, 0.6], [0.84, 0.25, 0.9], [0.96, 0.2, 1.0], [1.02, 0.1, 1.0]]:
		rows.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.9), "col": robe_low.lerp(robe, k[2])})
	s.loft(rows, 18)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.52, 0), Vector3.UP, 0.366, 0.028, gold, gold_low, 18, 4, 0.9)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.2, 0.9, 0.02)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.27, -0.13, 0.2)
		var d := (wrist - sh).normalized()
		s.limb([sh, sh.lerp(wrist, 0.5) + Vector3(0, 0.02, 0)], [Vector2(0.1, 0.1), Vector2(0.1, 0.1)], [robe, robe], 7, Vector3.UP)
		s.tube([sh.lerp(wrist, 0.3), sh.lerp(wrist, 0.7) + Vector3(0, -0.01, 0), wrist + Vector3(0, -0.035, 0)], [Vector2(0.095, 0.095), Vector2(0.125, 0.12), Vector2(0.17, 0.145)], [robe, robe.lerp(robe_low, 0.3), robe_low], 11, Vector3.UP)
		s.gloss(0.5)
		s.ring(wrist + Vector3(0, -0.035, 0), d + Vector3(0, 0.0, 0), 0.155, 0.022, gold, gold_low, 16, 5)
		s.gloss(0.0)
		s.ball(wrist - d * 0.03 + Vector3(0, -0.03, 0), Vector3(0.12, 0.12, 0.06), robe_low, robe_low.darkened(0.3), 9, 4, Basis(Vector3.UP, side * 0.9))
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + d * 0.06, Vector3(0.085, 0.08, 0.085), skin, skin_low, 9, 7)
		s.ball(wrist + d * 0.07 + Vector3(-side * 0.05, 0.05, 0.02), Vector3(0.034, 0.045, 0.034), skin, skin_low, 7, 5)
		if side < 0.0:
			_staff(s, wrist + d * 0.1, gold, gold_low)
		else:
			_bolt(s, wrist + d * 0.12 + Vector3(0.02, 0.1, 0.02), Vector3(0.1, 1, 0), Vector3.BACK, 0.11, SPARK, SPARK_LOW, 0.04)
	s.bone("head", "chest", Vector3(0, 0.98, 0.04))
	var c := Vector3(0, 1.22, 0.08)
	var r := Vector3(0.36, 0.31, 0.32)
	s.ball(c, r, skin, skin_low, 18, 11)
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * 0.35, -0.02, -0.01), Vector3(0.075, 0.095, 0.05), skin, skin_low, 8, 5)
	s.eyes("head", c, r, 25, 4, 0.108, Color("5a2ab0"), Color("6ad8ff"), "cute", skin_low, 0.86)
	s.cheeks(c, r, 46, -14, 0.14, Color("f07c70"))
	s.ball(c + Vector3(0, -0.06, 0.34), Vector3(0.085, 0.075, 0.085), Color("f4a080"), Color("dc7460"), 10, 6)
	# The beard, brows and moustache, all weather.
	_puffs(s, [[c + Vector3(0.24, -0.2, 0.12), 0.14], [c + Vector3(-0.24, -0.2, 0.12), 0.14], [c + Vector3(0.12, -0.27, 0.22), 0.15], [c + Vector3(-0.12, -0.27, 0.22), 0.15], [c + Vector3(0.31, -0.07, 0.02), 0.095], [c + Vector3(-0.31, -0.07, 0.02), 0.095]], cloud, cloud_low, 8, 5)
	s.bone("sway_beard", "head", c + Vector3(0, -0.26, 0.2))
	_puffs(s, [[c + Vector3(0, -0.36, 0.24), 0.16], [c + Vector3(0.1, -0.44, 0.22), 0.115], [c + Vector3(-0.09, -0.46, 0.23), 0.12], [c + Vector3(0.0, -0.56, 0.26), 0.095], [c + Vector3(0.04, -0.65, 0.3), 0.06]], cloud, cloud_low, 8, 5)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.limb([c + Vector3(side * 0.03, -0.13, 0.36), c + Vector3(side * 0.13, -0.15, 0.36), c + Vector3(side * 0.24, -0.13, 0.3), c + Vector3(side * 0.31, -0.06, 0.27)], [Vector2.ONE * 0.05, Vector2.ONE * 0.058, Vector2.ONE * 0.042, Vector2.ONE * 0.016], [cloud.lightened(0.15)], 6, Vector3.UP)
		s.limb([c + Vector3(side * 0.06, 0.15, 0.3), c + Vector3(side * 0.16, 0.185, 0.29), c + Vector3(side * 0.29, 0.17, 0.22)], [Vector2.ONE * 0.036, Vector2.ONE * 0.045, Vector2.ONE * 0.022], [cloud.lightened(0.15)], 6, Vector3.UP)
	# The hat: a wide brim worn back, a peak blown over, a cloud caught on it.
	var tilt := Basis(Vector3.RIGHT, -0.24)
	var hc := c + Vector3(0, 0.2, -0.05)
	rows = []
	for k: Array in [[-0.02, 0.3, 0.0, 0.0], [-0.015, 0.54, 0.0, 0.0], [0.01, 0.57, 0.0, 0.2], [0.035, 0.53, 0.0, 0.5], [0.07, 0.36, 0.0, 0.7], [0.16, 0.315, 0.0, 0.75], [0.3, 0.255, 0.0, 0.85], [0.45, 0.185, 0.02, 0.95], [0.58, 0.13, 0.07, 1.0], [0.67, 0.09, 0.15, 1.0], [0.7, 0.055, 0.24, 1.0], [0.67, 0.01, 0.32, 1.0]]:
		var bend := clampf((float(k[0]) - 0.45) * 4.0, 0.0, 1.2) if float(k[2]) > 0.0 else 0.0
		if float(k[2]) > 0.3:
			bend = 1.5
		var turn := tilt * Basis(Vector3.BACK, -bend)
		rows.append({"c": hc + tilt * Vector3(k[2], k[0], 0), "u": turn.x * float(k[1]), "w": turn.z * float(k[1]), "col": robe_low.lerp(robe, k[3])})
	s.loft(rows, 18)
	s.gloss(0.5)
	s.ring(hc + tilt.y * 0.015, tilt.y, 0.56, 0.02, gold, gold_low, 18, 4)
	s.ring(hc + tilt.y * 0.12, tilt.y, 0.335, 0.036, gold, gold_low, 18, 4)
	s.gloss(0.0)
	_bolt(s, hc + tilt * Vector3(0, 0.1, 0.35), tilt * Vector3(0, 1, -0.22), tilt * Vector3(0, 0.22, 1), 0.12, BOLT, BOLT_LOW, 0.05)
	s.bone("sway_tip", "head", hc + tilt * Vector3(0.24, 0.7, 0))
	_puffs(s, [[hc + tilt * Vector3(0.34, 0.64, 0), 0.095], [hc + tilt * Vector3(0.42, 0.61, 0.03), 0.07], [hc + tilt * Vector3(0.3, 0.6, 0.06), 0.07]], cloud, cloud_low, 8, 5)
	# Three sparks that circle him.
	s.bone("spin_sparks", "body", Vector3(0, 0.62, 0))
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.5
		s.paint(T.GLOW)
		s.ball(Vector3(cos(a) * 0.72, 0.56 + 0.08 * float(i), sin(a) * 0.72), Vector3.ONE * 0.05, SPARK, SPARK_LOW, 8, 5)
		s.paint(T.LIT)


func _staff(s: T, at: Vector3, gold: Color, gold_low: Color) -> void:
	var up := Vector3(-0.14, 1, 0.08).normalized()
	var wood := Color("8a5440")
	s.limb([at - up * 0.42, at - up * 0.1 + Vector3(0.015, 0, 0), at + up * 0.25, at + up * 0.46], [Vector2.ONE * 0.03, Vector2.ONE * 0.036, Vector2.ONE * 0.036, Vector2.ONE * 0.048], [wood.darkened(0.3), wood, wood, wood.lightened(0.1)], 8)
	var o := at + up * 0.63
	for side: float in [-1.0, 1.0]:
		s.tube([at + up * 0.42, o + Vector3(side * 0.15, -0.06, 0), o + Vector3(side * 0.13, 0.09, 0), o + Vector3(side * 0.03, 0.17, 0)], [Vector2.ONE * 0.042, Vector2.ONE * 0.036, Vector2.ONE * 0.026, Vector2.ONE * 0.004], [wood, wood.lightened(0.1), wood.lightened(0.1), gold], 7, Vector3.BACK)
	s.gloss(0.5)
	s.ring(at + up * 0.4, up, 0.045, 0.022, gold, gold_low, 10, 5)
	s.paint(T.GLOW)
	s.ball(o, Vector3.ONE * 0.105, SPARK, SPARK_LOW, 11, 6)
	s.paint(T.LIT, 0.0)


## มังกรสายฟ้าคำราม: the dragon that roars thunder: a long serpent's body, horns and wings of lightning, a thunderhead for a mane.
func storm_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("a0e8ff")
	s.rim_amount = 0.55
	var blue := Color("3c5ad8")
	var navy := Color("262a80")
	var ice := Color("b4d0ec")
	var ice_low := Color("7894d0")
	var cloud := Color("b4b8e8")
	var cloud_low := Color("5654a4")
	var claw := Color("ffe9a0")
	# The body rises from a coil behind: chest, belly, then the tail around and up.
	var c := Vector3(0, 1.16, 0.0)
	var r := Vector3(0.42, 0.5, 0.42)
	s.gloss(0.3)
	s.ball(c, r, blue, blue.lerp(navy, 0.6), 20, 12)
	var path := [Vector3(0, 0.98, -0.06), Vector3(0, 0.68, -0.18), Vector3(-0.08, 0.42, -0.42), Vector3(-0.32, 0.3, -0.7), Vector3(-0.68, 0.34, -0.8), Vector3(-0.98, 0.52, -0.68), Vector3(-1.14, 0.78, -0.5), Vector3(-1.18, 1.02, -0.42)]
	s.flex(["tail", "tail2", "tail3", "tail4"], "body", path, [Vector2.ONE * 0.36, Vector2.ONE * 0.31, Vector2.ONE * 0.26, Vector2.ONE * 0.215, Vector2.ONE * 0.17, Vector2.ONE * 0.13, Vector2.ONE * 0.095, Vector2.ONE * 0.06], [blue.lerp(navy, 0.4), blue.lerp(navy, 0.4), blue, blue, blue, blue.lerp(navy, 0.4), navy, navy], 14, Vector3(0.6, 0.2, 0.77).normalized())
	s.gloss(0.0)
	s.bone("tail4")
	_puffs(s, [[Vector3(-1.18, 1.0, -0.42), 0.14], [Vector3(-1.28, 1.08, -0.38), 0.1], [Vector3(-1.09, 1.08, -0.44), 0.1]], cloud, cloud_low, 8, 6)
	_bolt(s, Vector3(-1.19, 1.02, -0.42), Vector3(-0.25, 1, 0.05), Vector3(0.3, 0, 1), 0.27, BOLT, BOLT_LOW, 0.07)
	s.bone("body")
	s.patch(c, r, 0, -8, T.circle(0.62, 0.95, 20), ice, ice_low, 0.012, 4)
	for i in 4:
		s.line_on(c, r, 0, 22 - i * 20, T.arc(0.44 - absf(float(i) - 1.4) * 0.05, 0.06), 0.013, ice_low.darkened(0.15))
	# Fins of light down the tail.
	for i in 5:
		s.bone(["tail", "tail", "tail2", "tail2", "tail3"][i])
		var p: Vector3 = path[i + 1]
		var out: Vector3 = [Vector3(0, 0.5, -1), Vector3(0.1, 0.6, -0.8), Vector3(0.1, 1, -0.5), Vector3(-0.1, 1, -0.4), Vector3(-0.5, 1, -0.4)][i]
		s.paint(T.GLOW)
		s.spike(p + out.normalized() * ([0.27, 0.22, 0.18, 0.14, 0.1][i]), out, Vector3(-0.1, 0.1, -0.2), 0.24 - 0.02 * i, 0.07 - 0.006 * i, BOLT_LOW, BOLT, 3, 5)
		s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.28, 0.76, -0.06)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.05, -0.02, 0.03), Vector3(0.18, 0.22, 0.23), blue, navy, 11, 7)
		s.limb([hip + Vector3(side * 0.09, -0.1, 0.1), hip + Vector3(side * 0.12, -0.26, 0.06), hip + Vector3(side * 0.12, -0.34, 0.16)], [Vector2.ONE * 0.12, Vector2.ONE * 0.09, Vector2.ONE * 0.1], [blue, navy, blue], 8)
		_claws(s, hip + Vector3(side * 0.12, -0.36, 0.24), Vector3(0, -0.35, 1), 0.075, claw)
		var sh := Vector3(side * 0.36, 1.32, 0.14)
		s.bone("arm_" + tag, "body", sh)
		var wrist := sh + Vector3(side * 0.14, -0.22, 0.3)
		s.limb([sh, sh + Vector3(side * 0.18, -0.16, 0.08), wrist], [Vector2.ONE * 0.13, Vector2.ONE * 0.1, Vector2.ONE * 0.085], [blue, blue, navy], 9, Vector3.BACK)
		s.ball(wrist + Vector3(0, -0.01, 0.04), Vector3(0.115, 0.09, 0.12), blue, navy, 9, 7)
		_claws(s, wrist + Vector3(0, -0.03, 0.11), Vector3(0, -0.4, 1), 0.06, claw)
		_puffs(s, [[sh + Vector3(side * 0.17, -0.09, -0.03), 0.09], [sh + Vector3(side * 0.2, -0.17, 0.0), 0.075]], cloud, cloud_low, 9, 6)
		_storm_wing(s, side, Vector3(side * 0.22, 1.46, -0.28), 1.55, 1.35)
	# Neck and head.
	s.bone("neck", "body", Vector3(0, 1.5, 0.04))
	s.tube([Vector3(0, 1.38, 0.0), Vector3(0, 1.62, 0.06), Vector3(0, 1.84, 0.14)], [Vector2.ONE * 0.32, Vector2.ONE * 0.28, Vector2.ONE * 0.28], [blue], 14)
	# The thunderhead: a ruff of cloud, lit gold from within.
	for i in 11:
		var a := TAU * float(i) / 11.0 + 0.28
		var big := 0.2 + 0.035 * sin(float(i) * 2.4)
		s.ball(Vector3(cos(a) * 0.4, 1.62 + 0.14 * -sin(a) + 0.05 * sin(float(i) * 1.9), 0.04 + sin(a) * 0.34), Vector3(1, 0.92, 1) * big, cloud, cloud_low, 8, 6)
	s.bone("head", "neck", Vector3(0, 1.8, 0.12))
	var hc := Vector3(0, 2.08, 0.2)
	var hr := Vector3(0.46, 0.4, 0.42)
	s.ball(hc, hr, blue.lightened(0.06), blue.lerp(navy, 0.55), 22, 13)
	var sc := Vector3(0, 1.94, 0.56)
	var sr := Vector3(0.27, 0.17, 0.34)
	s.ball(sc, sr, blue.lightened(0.12), blue, 18, 9)
	s.bone("jaw", "head", Vector3(0, 1.88, 0.3))
	s.ball(Vector3(0, 1.815, 0.52), Vector3(0.24, 0.1, 0.32), ice, ice_low, 16, 7)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.865, 0.54), Vector3(0.21, 0.055, 0.29), Color("8c2c6c"), Color("4a1450"), 13, 6)
	s.paint(T.LIT)
	# A little beard of cloud under the chin.
	_puffs(s, [[Vector3(0, 1.72, 0.66), 0.09], [Vector3(0.09, 1.73, 0.56), 0.075], [Vector3(-0.09, 1.73, 0.56), 0.075], [Vector3(0, 1.64, 0.68), 0.05]], cloud, cloud_low, 9, 6)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.ball(sc + Vector3(side * 0.12, 0.11, 0.22), Vector3(0.075, 0.06, 0.08), blue.lightened(0.18), blue, 9, 6)
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.125, 0.12, 0.29), Vector3(0.03, 0.022, 0.016), Color("1a1650"), Color("1a1650"), 7, 5)
		s.paint(T.LIT, 0.3)
		s.spike(sc + Vector3(side * 0.16, -0.09, 0.22), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.14, 0.038, claw, Color.WHITE, 3)
		s.spike(sc + Vector3(side * 0.06, -0.11, 0.3), Vector3(0, -1, 0.1), Vector3.ZERO, 0.08, 0.026, claw, Color.WHITE, 2)
		s.gloss(0.0)
		# Horns: two flashes that never went out.
		s.ball(hc + Vector3(side * 0.24, 0.3, -0.06), Vector3(0.12, 0.1, 0.12), navy.lightened(0.1), navy, 10, 7)
		s.paint(T.GLOW)
		var b := hc + Vector3(side * 0.24, 0.32, -0.06)
		_zig(s, [b, b + Vector3(side * 0.17, 0.22, -0.06), b + Vector3(side * 0.07, 0.31, -0.08), b + Vector3(side * 0.3, 0.55, -0.16), b + Vector3(side * 0.2, 0.63, -0.18), b + Vector3(side * 0.42, 0.98, -0.28)], 0.085, BOLT_LOW, Color("fff27a"), 6)
		_zig(s, [b + Vector3(side * 0.13, 0.18, -0.05), b + Vector3(side * 0.34, 0.24, -0.02), b + Vector3(side * 0.34, 0.33, -0.03), b + Vector3(side * 0.54, 0.44, -0.04)], 0.05, BOLT_LOW, Color("fff27a"), 5)
		s.paint(T.LIT)
		# Whiskers, ears, brows of cloud.
		s.bone("sway_whisker_" + tag, "head", sc + Vector3(side * 0.2, 0.02, 0.2))
		s.tube([sc + Vector3(side * 0.18, 0.02, 0.2), sc + Vector3(side * 0.42, 0.06, 0.26), sc + Vector3(side * 0.6, -0.08, 0.2), sc + Vector3(side * 0.78, -0.02, 0.08), sc + Vector3(side * 0.94, 0.1, 0.0)], [Vector2.ONE * 0.026, Vector2.ONE * 0.022, Vector2.ONE * 0.018, Vector2.ONE * 0.012, Vector2.ONE * 0.002], [BOLT_LOW, BOLT, BOLT, BOLT, Color("fff27a")], 6, Vector3.UP)
		s.bone("ear_" + tag, "head", hc + Vector3(side * 0.38, 0.06, -0.08))
		s.plate(T.leaf(0.36, 0.1), _at(hc + Vector3(side * 0.36, 0.05, -0.08), Vector3(side, 0.35, -0.5), Vector3(-side * 0.3, 0.2, 1)), 0.04, SPARK_LOW, blue, navy, 0.025)
		s.bone("head")
		_puffs(s, [[hc + Vector3(side * 0.36, -0.16, 0.06), 0.12], [hc + Vector3(side * 0.42, -0.04, -0.06), 0.11]], cloud, cloud_low, 8, 6)
	s.eyes("head", hc, hr, 31, 6, 0.132, Color("c06a08"), Color("ffe94a"), "angry", navy.lightened(0.08))
	s.paint(T.GLOW)
	s.patch(hc, hr, 0, 34, T.bolt(0.24), BOLT, BOLT_LOW, 0.014, 2)
	s.paint(T.LIT)
	s.bone("sway_mane", "head", hc + Vector3(0, 0.3, -0.1))
	_puffs(s, [[hc + Vector3(0, 0.36, -0.1), 0.19], [hc + Vector3(0.14, 0.3, -0.24), 0.17], [hc + Vector3(-0.14, 0.3, -0.24), 0.17], [hc + Vector3(0, 0.16, -0.4), 0.2], [hc + Vector3(0, 0.5, -0.16), 0.12], [hc + Vector3(0.2, 0.06, -0.34), 0.16], [hc + Vector3(-0.2, 0.06, -0.34), 0.16], [hc + Vector3(0, -0.08, -0.42), 0.18]], cloud, cloud_low, 9, 6)


func _claws(s: T, at: Vector3, dir: Vector3, spread: float, col: Color) -> void:
	s.gloss(0.3)
	for k in 3:
		s.spike(at + Vector3((float(k) - 1.0) * spread, 0, 0), dir + Vector3((float(k) - 1.0) * 0.3, 0, 0), Vector3(0, -0.3, 0), 0.12, 0.034, col, Color.WHITE, 3, 6)
	s.gloss(0.0)


## A wing torn from a storm: rays of lightning for fingers, skin of night cloud with a jagged hem.
func _storm_wing(s: T, side: float, root: Vector3, span: float, tall: float) -> void:
	var tag := "l" if side > 0.0 else "r"
	var top := Color("4a3cb4")
	var low := Color("4ab8f4")
	var wrist := root + Vector3(side * span * 0.4, tall * 0.56, -span * 0.12)
	s.bone("wing_" + tag, "body", root)
	s.limb([root, root.lerp(wrist, 0.5) + Vector3(0, tall * 0.08, 0), wrist], [Vector2.ONE * 0.1, Vector2.ONE * 0.075, Vector2.ONE * 0.07], [Color("3c5ad8"), Color("3c5ad8"), Color("262a80")], 9, Vector3.BACK)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	var tips := [root + Vector3(side * span * 1.06, tall * 0.6, -span * 0.2), root + Vector3(side * span * 1.0, tall * 0.06, -span * 0.2), root + Vector3(side * span * 0.72, -tall * 0.3, -span * 0.16), root + Vector3(side * span * 0.36, -tall * 0.44, -span * 0.1)]
	s.paint(T.GLOW)
	for tip: Vector3 in tips:
		var d := tip - wrist
		var n := Vector3(-d.y, d.x, 0).normalized() * span * 0.035
		_zig(s, [wrist, wrist + d * 0.26 + n, wrist + d * 0.33 - n * 0.6, wrist + d * 0.62 + n, wrist + d * 0.69 - n * 0.6, wrist + d * 1.04], 0.042, BOLT_LOW, Color("fff27a"), 5)
	s.spike(wrist, Vector3(side * 0.15, 1, 0.1), Vector3(side * 0.3, 0, 0), 0.26, 0.05, BOLT_LOW, Color("fff27a"), 3, 6)
	s.paint(T.LIT)
	var first := s.verts.size()
	var ends := tips.duplicate()
	ends.append(root + Vector3(side * 0.05, -tall * 0.28, -0.03))
	for f in ends.size() - 1:
		var a: Vector3 = ends[f]
		var b: Vector3 = ends[f + 1]
		for face: float in [1.0, -1.0]:
			var base := s.verts.size()
			for i in 7:
				var u := float(i) / 6.0
				# A hem of teeth between the rays.
				var bite: float = [0.0, 0.2, 0.12, 0.27, 0.12, 0.2, 0.0][i]
				var edge := a.lerp(b, u).lerp(wrist, bite)
				for k in 4:
					var v := float(k) / 3.0
					var p := wrist.lerp(edge, v)
					if f == ends.size() - 2:
						p = wrist.lerp(root, u * 0.9).lerp(edge, v)
					p.z += face * 0.008 - sin(PI * u) * sin(PI * v) * span * 0.04
					s.verts.append(p)
					s.norms.append(Vector3(0, 0.15, face).normalized())
					s.cols.append(top.lerp(low, v * v))
			for i in 6:
				for k in 3:
					var p := base + i * 4 + k
					s.idx.append_array([p, p + 4, p + 1, p + 1, p + 4, p + 5])
	s.soften(first, "wing_" + tag, "wing2_" + tag, Vector3(root.x, 0, 0), Vector3(wrist.x, 0, 0))
	s.bone("body")
