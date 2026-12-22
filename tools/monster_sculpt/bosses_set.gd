extends RefCounted
## The bosses that keep no field: the guild raid's blood king, the old dungeon's bone dragon,
## the trial's guardian deity and the second chapter's two shadows.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["raid_king", "dungeon_dragon", "trial_guardian", "shadow_seraph", "shadow_queen"]

const GOLD := Color("d99a2c")
const GOLD_HI := Color("f6c850")
const GOLD_LOW := Color("8e5618")


## An armoured boot-and-greave leg on bone leg_<tag>.
func _leg(s: T, side: float, hip: Vector3, w: float, cloth: Color, plate: Color, plate_low: Color, trim: Color) -> void:
	s.bone("leg_" + ("l" if side > 0.0 else "r"), "body", hip)
	var foot := Vector3(hip.x + side * 0.02, 0, hip.z)
	s.limb([hip, Vector3(foot.x, hip.y * 0.55, foot.z), Vector3(foot.x, 0.12, foot.z)], [Vector2.ONE * w, Vector2.ONE * w * 0.88, Vector2.ONE * w * 0.7], [cloth, cloth, cloth.darkened(0.2)], 12)
	s.gloss(0.5)
	s.loft([{"c": Vector3(foot.x, hip.y * 0.62, foot.z), "u": Vector3(w * 1.12, 0, 0), "w": Vector3(0, 0, w * 1.12), "col": plate},
		{"c": Vector3(foot.x, hip.y * 0.3, foot.z), "u": Vector3(w * 0.98, 0, 0), "w": Vector3(0, 0, w), "col": plate.lerp(plate_low, 0.5)},
		{"c": Vector3(foot.x, 0.06, foot.z), "u": Vector3(w * 1.15, 0, 0), "w": Vector3(0, 0, w * 1.2), "col": plate_low}], 14)
	s.ring(Vector3(foot.x, hip.y * 0.62, foot.z), Vector3.UP, w * 1.12, w * 0.16, trim.lightened(0.15), trim.darkened(0.2), 16, 6)
	s.ball(Vector3(foot.x, 0.085, foot.z + w * 0.6), Vector3(w * 1.05, 0.1, w * 1.6), plate, plate_low, 14, 8)
	s.ball(Vector3(foot.x, 0.1, foot.z + w * 1.75), Vector3(w * 0.6, 0.075, w * 0.55), trim, trim.darkened(0.25), 10, 6)
	s.gloss(0.0)


## A bent arm with a gauntlet; returns the wrist.
func _arm(s: T, side: float, sh: Vector3, wrist: Vector3, w: float, skin: Color, skin_low: Color, plate: Color, plate_low: Color, trim: Color, name := "arm_", hand := "hand_") -> void:
	var tag := "l" if side > 0.0 else "r"
	s.bone(name + tag, "chest", sh)
	var elbow := sh.lerp(wrist, 0.5) + Vector3(side * w * 0.7, -w * 0.2, -w * 0.3)
	s.limb([sh, elbow, wrist], [Vector2.ONE * w * 1.1, Vector2.ONE * w * 0.95, Vector2.ONE * w * 0.85], [skin, skin, skin_low], 12, Vector3.BACK)
	s.gloss(0.5)
	s.tube([elbow.lerp(wrist, 0.25), wrist], [Vector2.ONE * w * 1.12, Vector2.ONE * w * 1.05], [plate, plate_low], 14, Vector3.BACK)
	s.ring(elbow.lerp(wrist, 0.25), (wrist - elbow).normalized(), w * 1.12, w * 0.17, trim.lightened(0.15), trim.darkened(0.2), 14, 6)
	s.gloss(0.0)
	s.bone(hand + tag, name + tag, wrist)
	var down := (wrist - elbow).normalized()
	s.ball(wrist + down * w * 0.75, Vector3.ONE * w * 1.02, skin, skin_low, 12, 8)
	s.ball(wrist + down * w * 0.6 + Vector3(-side * w * 0.7, 0.0, w * 0.6), Vector3.ONE * w * 0.42, skin, skin_low, 8, 6)


## A cape hanging from the shoulders on two sway bones, flared to `hem`.
func _cape(s: T, y: float, half: float, z: float, hem_y: float, hem: float, out_z: float, col: Color, low: Color, inside: Color, points := 7) -> void:
	s.bone("sway_cape", "chest", Vector3(0, y, z))
	for face in 2:
		var base := s.verts.size()
		var cols := points * 2
		for i in cols + 1:
			var u := float(i) / float(cols) * 2.0 - 1.0
			for k in 7:
				var v := float(k) / 6.0
				var wide := lerpf(half, hem, pow(v, 0.8))
				var fold := cos(float(i) * PI) * 0.035 * hem * v
				var low_y := hem_y + (0.09 * hem if i % 2 == 0 else -0.04 * hem) * 1.4
				s.verts.append(Vector3(u * wide, lerpf(y - absf(u) * 0.06 * half, low_y, v), z - out_z * sin(v * PI * 0.5) * (1.0 - u * u * 0.55) + (1.0 - sqrt(maxf(1.0 - u * u * 0.8, 0.0))) * half * 0.8 + fold - face * 0.02))
				s.norms.append(Vector3(u * 0.5, 0.15, 1.0 if face == 0 else -1.0).normalized())
				s.cols.append(inside.lerp(inside.darkened(0.3), v) if face == 0 else col.lerp(low, v))
		for i in cols:
			for k in 6:
				var p := base + i * 7 + k
				s.idx.append_array([p, p + 7, p + 1, p + 1, p + 7, p + 8])


## A blade along `up` from `at`, flat side to `flat`; edge glows with `edge`.
func _sword(s: T, at: Vector3, up: Vector3, flat: Vector3, length: float, wide: float, steel: Color, dark: Color, guard: Color, gem: Color, glow := false) -> void:
	up = up.normalized()
	var x := up.cross(flat).normalized()
	var basis := Basis(x, up, x.cross(up).normalized())
	s.gloss(0.5)
	s.limb([at - up * wide * 1.5, at + up * wide * 0.9], [Vector2.ONE * wide * 0.28], [Color("4a2a30")], 8, flat)
	s.ball(at - up * wide * 1.7, Vector3.ONE * wide * 0.42, gem.lightened(0.3), gem, 8, 6)
	var root := at + up * wide * 1.0
	s.plate(PackedVector2Array([Vector2(-wide * 1.7, wide * 0.5), Vector2(-wide * 1.3, -wide * 0.2), Vector2(0, -wide * 0.25), Vector2(wide * 1.3, -wide * 0.2), Vector2(wide * 1.7, wide * 0.5), Vector2(wide * 0.7, wide * 0.25), Vector2(-wide * 0.7, wide * 0.25)]), Transform3D(basis, root), wide * 0.5, guard.lightened(0.2), guard.darkened(0.2), guard.darkened(0.35), wide * 0.1)
	var tip := length
	s.plate(PackedVector2Array([Vector2(-wide * 0.62, 0), Vector2(wide * 0.62, 0), Vector2(wide * 0.8, tip * 0.45), Vector2(wide * 0.95, tip * 0.72), Vector2(0, tip), Vector2(-wide * 0.95, tip * 0.72), Vector2(-wide * 0.8, tip * 0.45)]), Transform3D(basis, root), wide * 0.2, steel, dark, steel.lightened(0.3), wide * 0.12)
	s.gloss(0.0)
	s.paint(T.GLOW if glow else T.LIT)
	s.plate(PackedVector2Array([Vector2(-wide * 0.16, 0), Vector2(wide * 0.16, 0), Vector2(wide * 0.2, tip * 0.6), Vector2(0, tip * 0.82), Vector2(-wide * 0.2, tip * 0.6)]), Transform3D(basis, root + up * wide * 0.35), wide * 0.48, gem.lightened(0.25), gem, gem, wide * 0.05)
	s.paint(T.LIT)


## Sun rays round a ring: a halo standing behind a head or back.
func _halo(s: T, c: Vector3, R: float, rays: int, long: float, gold: Color, hot: Color, tilt := 0.0) -> void:
	var axis := Vector3(0, tilt, 1).normalized()
	s.gloss(0.5)
	s.ring(c, axis, R, R * 0.07, gold.lightened(0.2), gold.darkened(0.2), 32, 6)
	s.ring(c, axis, R * 0.78, R * 0.035, gold, gold.darkened(0.25), 28, 5)
	s.gloss(0.0)
	var x := Vector3.RIGHT
	var y := axis.cross(x).normalized()
	for i in rays:
		var a := TAU * float(i) / float(rays) + PI * 0.5
		var out := x * cos(a) + y * sin(a)
		var big := i % 2 == 0
		s.paint(T.GLOW if big else T.LIT)
		var l := long * (1.0 if big else 0.6)
		var b := Basis(axis.cross(out).normalized(), out, axis)
		s.plate(PackedVector2Array([Vector2(-R * 0.09, 0), Vector2(R * 0.09, 0), Vector2(R * 0.045, l * 0.5), Vector2(0, l), Vector2(-R * 0.045, l * 0.5)]), Transform3D(b, c + out * R * 1.04), R * 0.05, hot if big else gold.lightened(0.2), gold if not big else hot.darkened(0.15), gold, R * 0.03)
	s.paint(T.LIT)


func raid_king(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ff6a50")
	s.rim_amount = 0.55
	var skin := Color("d23a38")
	var low := Color("8a1a2c")
	var plate := Color("453a52")
	var plate_low := Color("221a30")
	var bone := Color("e6d8b8")
	for side: float in [-1.0, 1.0]:
		_leg(s, side, Vector3(side * 0.24, 0.62, 0), 0.17, Color("3a2434"), plate, plate_low, GOLD)
	# War skirt of black plates over blood cloth.
	s.bone("body")
	for i in 9:
		var a := TAU * float(i) / 9.0 + PI * 0.5
		var out := Vector3(cos(a), 0, sin(a) * 0.85)
		var b := Basis(Vector3(-sin(a), 0, cos(a)), (Vector3.DOWN + out * 0.28).normalized(), Vector3.ZERO)
		b.z = b.x.cross(b.y).normalized()
		var front := i == 0
		s.plate(T.leaf(0.52 if front else 0.42, 0.13), Transform3D(b, Vector3(0, 0.82, 0) + out * 0.36), 0.05, plate if not front else Color("b02034"), plate_low if not front else Color("6a1024"), GOLD, 0.03)
	s.bone("chest", "body", Vector3(0, 0.76, 0))
	var c := Vector3(0, 1.12, 0)
	var r := Vector3(0.48, 0.42, 0.36)
	s.ball(c, r, skin, low, 22, 12)
	s.gloss(0.45)
	s.ring(Vector3(0, 0.82, 0), Vector3.UP, 0.4, 0.055, GOLD_HI, GOLD_LOW, 24, 6, 0.84)
	# The breastplate, open over a burning heart.
	var first := s.tris()
	s.loft([{"c": Vector3(0, 0.88, 0), "u": Vector3(0.43, 0, 0), "w": Vector3(0, 0, 0.35), "col": plate_low}, {"c": Vector3(0, 1.06, 0.0), "u": Vector3(0.5, 0, 0), "w": Vector3(0, 0, 0.395), "col": plate}, {"c": Vector3(0, 1.26, 0), "u": Vector3(0.5, 0, 0), "w": Vector3(0, 0, 0.38), "col": plate.lightened(0.08)}, {"c": Vector3(0, 1.42, 0), "u": Vector3(0.38, 0, 0), "w": Vector3(0, 0, 0.3), "col": plate}], 26)
	s.cling(first)
	s.gloss(0.0)
	s.patch(c, r, 0, 4, T.star(4, 0.62, 0.34), GOLD_HI, GOLD_LOW, 0.02, 4)
	s.patch(c, r, 0, 4, T.star(4, 0.5, 0.26), plate, plate_low, 0.03, 4)
	s.paint(T.GLOW)
	s.patch(c, r, 0, 4, T.star(4, 0.36, 0.15), Color("ffd26a"), Color("ff3a2a"), 0.045, 4)
	s.paint(T.LIT)
	s.cling()
	for side: float in [-1.0, 1.0]:
		s.wing_skin(side, Vector3(side * 0.2, 1.36, -0.3), 1.7, 1.45, Color("a02236"), Color("4e1226"), Color("2e1a2a"), "chest")
		var sh := Vector3(side * 0.52, 1.3, 0)
		_arm(s, side, sh, sh + Vector3(side * 0.24, -0.48, 0.16), 0.125, skin, low, plate, plate_low, GOLD)
		s.bone("arm_" + ("l" if side > 0.0 else "r"))
		# A skull for a pauldron.
		var p := sh + Vector3(side * 0.08, 0.13, 0.02)
		var pr := Vector3(0.23, 0.21, 0.23)
		s.ball(p, pr, bone, bone.darkened(0.3), 16, 10)
		s.ball(p + Vector3(side * 0.03, -0.17, 0.09), Vector3(0.13, 0.08, 0.13), bone.darkened(0.08), bone.darkened(0.35), 10, 6)
		s.paint(T.UNLIT)
		for e: float in [-1.0, 1.0]:
			s.patch(p, pr, side * 18 + e * 26, -4, T.circle(0.25, 0.3, 12), Color("3a1626"), Color("1e0c18"), 0.008)
		s.paint(T.GLOW)
		for e: float in [-1.0, 1.0]:
			s.patch(p, pr, side * 18 + e * 26, -6, T.circle(0.1, 0.1, 8), Color("ff6a4a"), Color("ff3a2a"), 0.02, 1)
		s.paint(T.LIT)
		for k: Array in [[0.0, 1.0, 0.24], [0.62, 0.75, 0.2]]:
			s.spike(p + Vector3(side * float(k[0]) * 0.2, 0.17 * float(k[1]), -0.02), Vector3(side * float(k[0]), k[1], -0.1), Vector3(side * 0.1, 0.1, 0), k[2], 0.06, plate, bone, 4)
	_cape(s, 1.44, 0.4, -0.26, 0.12, 0.78, 0.42, Color("b01c34"), Color("5a0c20"), Color("6a1228"))
	s.bone("hand_r")
	var fist := Vector3(-0.8, 0.72, 0.24)
	_sword(s, fist, Vector3(-0.42, 0.9, 0.62), Vector3(0.35, -0.3, 1), 1.35, 0.15, Color("5a4a66"), Color("2c2238"), GOLD, Color("ff3a30"), true)
	# The head: brows of a king, a mane of fire between great horns.
	s.bone("head", "chest", Vector3(0, 1.46, 0.02))
	var hc := Vector3(0, 1.82, 0.06)
	var hr := Vector3(0.45, 0.42, 0.4)
	s.ball(hc, hr, skin.lightened(0.06), low.lightened(0.08), 24, 14)
	s.ball(hc + Vector3(0, -0.24, 0.14), Vector3(0.33, 0.19, 0.28), skin, low.lightened(0.06), 18, 9)
	for side: float in [-1.0, 1.0]:
		s.gloss(0.35)
		s.tube([hc + Vector3(side * 0.3, 0.22, 0), hc + Vector3(side * 0.56, 0.36, -0.02), hc + Vector3(side * 0.78, 0.56, 0.02), hc + Vector3(side * 0.82, 0.84, 0.1), hc + Vector3(side * 0.7, 1.06, 0.16)], [Vector2.ONE * 0.13, Vector2.ONE * 0.125, Vector2.ONE * 0.1, Vector2.ONE * 0.06, Vector2.ONE * 0.004], [Color("3a2838"), Color("5a3a44"), Color("a08068"), bone, Color("fff4d8")], 12, Vector3.BACK)
		for k in 2:
			s.ring(hc + Vector3(side * (0.42 + k * 0.16), 0.285 + k * 0.105, -0.01), Vector3(side, 0.62, 0), 0.128 - k * 0.012, 0.024, GOLD_HI, GOLD_LOW, 12, 5)
		s.spike(hc + Vector3(side * 0.17, -0.27, 0.36), Vector3(side * 0.35, 1, 0.1), Vector3(-side * 0.1, 0, -0.1), 0.16, 0.045, bone, Color.WHITE, 4)
		s.gloss(0.0)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.4, -0.04, 0))
		s.plate(T.leaf(0.36, 0.09), Transform3D(Basis(Vector3(0, side, 0), Vector3(side, 0.3, -0.3).normalized(), Vector3(0, 0, 1)), hc + Vector3(side * 0.38, -0.05, 0.02)), 0.05, skin, low, low, 0.02)
		s.bone("head")
	s.eyes("head", hc, hr, 25, 1, 0.125, Color("a01808"), Color("ffc638"), "angry", low.lightened(0.02))
	s.ball(hc + Vector3(0, -0.12, 0.41), Vector3(0.08, 0.06, 0.06), skin.lightened(0.1), skin, 10, 6)
	s.line_on(hc + Vector3(0, -0.24, 0.14), Vector3(0.33, 0.19, 0.28), 0, 6, T.arc(0.5, -0.1), 0.02, Color("4a0c1c"))
	s.crown(hc + Vector3(0, 0.27, -0.01), 0.33, 0.34, GOLD, GOLD_LOW, Color("ff2f3a"), 5)
	s.bone("sway_fire", "head", hc + Vector3(0, 0.4, -0.05))
	s.paint(T.GLOW)
	for i in 6:
		var a := TAU * float(i) / 5.0
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 5 else 0.14)
		s.tuft(hc + Vector3(0, 0.34, -0.03) + out, Vector3(out.x, 1, out.z - 0.15), Vector3(0, 0.2, -0.15), 0.62 if i == 5 else 0.4, Vector2.ONE * (0.13 if i == 5 else 0.09), Color("ff3a24"), Color("ffb84a"))
	s.paint(T.LIT)


func dungeon_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "bite"
	s.rim = Color("7affb4")
	s.rim_amount = 0.5
	var bone := Color("dccfa6")
	var low := Color("9a8a64")
	var dark := Color("2c3a34")
	var soul := Color("3cf08c")
	var soul_hot := Color("c8ffd8")
	# The heart of soul fire inside the ribs.
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.16, 0.02), Vector3(0.24, 0.3, 0.22), soul_hot, soul, 14, 9)
	s.paint(T.LIT)
	s.tube([Vector3(0, 0.78, -0.3), Vector3(0, 1.05, -0.4), Vector3(0, 1.4, -0.34), Vector3(0, 1.6, -0.14)], [Vector2.ONE * 0.15, Vector2.ONE * 0.16, Vector2.ONE * 0.15, Vector2.ONE * 0.13], [low, bone, bone, bone], 10)
	for i in 4:
		var y := 1.46 - i * 0.19
		var wide: float = [0.4, 0.46, 0.44, 0.34][i]
		for side: float in [-1.0, 1.0]:
			s.tube([Vector3(side * 0.06, y + 0.04, -0.36), Vector3(side * wide * 0.8, y + 0.02, -0.24), Vector3(side * wide, y - 0.05, 0.04), Vector3(side * wide * 0.7, y - 0.1, 0.32), Vector3(side * 0.07, y - 0.1, 0.4)], [Vector2.ONE * 0.055, Vector2.ONE * 0.06, Vector2.ONE * 0.06, Vector2.ONE * 0.05, Vector2.ONE * 0.04], [low, bone, bone, bone, bone.lightened(0.1)], 8, Vector3.UP)
	s.limb([Vector3(0, 1.42, 0.39), Vector3(0, 0.86, 0.38)], [Vector2(0.075, 0.05), Vector2(0.05, 0.04)], [bone.lightened(0.08), low], 10)
	s.ball(Vector3(0, 0.74, -0.16), Vector3(0.36, 0.17, 0.26), bone, low, 16, 9)
	# A tail of vertebrae.
	var path := [Vector3(0, 0.74, -0.36), Vector3(0, 0.6, -0.66), Vector3(-0.08, 0.5, -0.96), Vector3(-0.22, 0.5, -1.24), Vector3(-0.38, 0.62, -1.46), Vector3(-0.48, 0.86, -1.56)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2.ONE * 0.1, Vector2.ONE * 0.085, Vector2.ONE * 0.07, Vector2.ONE * 0.055, Vector2.ONE * 0.04, Vector2.ONE * 0.02], [dark, dark, dark, dark, dark, dark], 8)
	for i in 9:
		var t := float(i) / 8.0 * 5.0
		var k := mini(int(t), 4)
		var p: Vector3 = (path[k] as Vector3).lerp(path[k + 1], t - float(k))
		s.bone(["tail", "tail2", "tail3"][mini(int(t / 1.7), 2)])
		var w := 0.17 - i * 0.013
		s.ball(p, Vector3(w, w * 0.9, w * 0.7), bone, low, 10, 7)
		s.spike(p + Vector3(0, w * 0.7, 0), Vector3(0, 1, -0.4), Vector3.ZERO, w * 1.3, w * 0.42, bone, bone.lightened(0.3), 2, 6)
	s.paint(T.GLOW)
	s.tuft(Vector3(-0.48, 0.84, -1.56), Vector3(-0.1, 1, -0.2), Vector3(0, 0.2, -0.2), 0.5, Vector2.ONE * 0.13, soul, soul_hot)
	s.paint(T.LIT)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.34, 0.74, -0.08)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.03, 0, 0), Vector3(0.16, 0.16, 0.16), bone, low, 12, 8)
		s.limb([hip + Vector3(side * 0.05, -0.04, 0.02), hip + Vector3(side * 0.08, -0.24, 0.12)], [Vector2.ONE * 0.08, Vector2.ONE * 0.065], [bone, low], 9)
		s.ball(hip + Vector3(side * 0.09, -0.33, 0.18), Vector3(0.14, 0.09, 0.18), bone, low, 12, 7)
		for k in 3:
			s.spike(hip + Vector3(side * 0.09 + (float(k) - 1.0) * 0.09, -0.35, 0.31), Vector3((float(k) - 1.0) * 0.25, -0.15, 1), Vector3(0, -0.3, 0), 0.16, 0.045, dark.lightened(0.15), dark, 3)
		var sh := Vector3(side * 0.42, 1.4, 0.16)
		s.bone("arm_" + tag, "body", sh)
		s.ball(sh, Vector3.ONE * 0.13, bone, low, 10, 7)
		s.limb([sh, sh + Vector3(side * 0.18, -0.2, 0.06)], [Vector2.ONE * 0.075, Vector2.ONE * 0.06], [bone], 9, Vector3.BACK)
		s.limb([sh + Vector3(side * 0.18, -0.2, 0.06), sh + Vector3(side * 0.14, -0.36, 0.28)], [Vector2.ONE * 0.075, Vector2.ONE * 0.06], [bone, low], 9, Vector3.BACK)
		s.ball(sh + Vector3(side * 0.13, -0.38, 0.33), Vector3.ONE * 0.1, bone, low, 10, 7)
		for k in 3:
			s.spike(sh + Vector3(side * 0.13 + (float(k) - 1.0) * 0.07, -0.4, 0.4), Vector3((float(k) - 1.0) * 0.4, -0.6, 1), Vector3(0, -0.3, 0), 0.17, 0.038, dark.lightened(0.15), dark, 3)
		s.wing_skin(side, Vector3(side * 0.22, 1.56, -0.36), 1.95, 1.6, Color("2f8a62"), Color("16423c"), bone)
	s.bone("neck", "body", Vector3(0, 1.58, -0.06))
	for i in 4:
		var h := float(i) / 3.0
		var p := Vector3(0, 1.58 + h * 0.36, -0.1 + h * 0.22)
		s.ball(p, Vector3(0.16, 0.1, 0.16), bone, low, 12, 7)
		s.spike(p + Vector3(0, 0.04, -0.13), Vector3(0, 0.5, -1), Vector3.ZERO, 0.2, 0.06, bone, bone.lightened(0.3), 3, 6)
	# The skull, crowned.
	s.bone("head", "neck", Vector3(0, 1.94, 0.1))
	var hc := Vector3(0, 2.24, 0.16)
	var hr := Vector3(0.5, 0.42, 0.46)
	s.ball(hc, hr, bone.lightened(0.06), low.lightened(0.06), 24, 14)
	var sc := Vector3(0, 2.1, 0.52)
	var sr := Vector3(0.32, 0.18, 0.34)
	s.ball(sc, sr, bone.lightened(0.08), bone.darkened(0.12), 20, 10)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 32, 2, T.circle(0.34, 0.36, 18), Color("16261f"), Color("0c1712"), 0.004)
		s.patch(sc, sr, side * 16, 26, T.leaf(0.24, 0.1, 5), Color("1c2a24"), Color("1c2a24"), 0.006, 2)
	s.paint(T.LIT)
	s.bone("eyes", "head", T.on_ball(hc, hr, 0, 2)[0])
	s.paint(T.GLOW)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 32, 0, T.circle(0.2, 0.22, 14), soul_hot, soul, 0.03)
		s.patch(hc, hr, side * 32, 0, T.circle(0.055, 0.16, 10), Color("0f5a38"), Color("0f5a38"), 0.045, 1)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.line_on(hc, hr, side * 32, 26, PackedVector2Array([Vector2(-side * 0.42, -0.2), Vector2(0, 0.0), Vector2(side * 0.36, 0.14)]), 0.05, bone.darkened(0.1))
	s.line_on(hc, hr, -14, 52, PackedVector2Array([Vector2(-0.2, 0.3), Vector2(-0.05, 0.12), Vector2(-0.12, -0.02), Vector2(0.04, -0.2)]), 0.014, Color("5a4a34"))
	for i in 5:
		for side: float in [-1.0, 1.0]:
			var a := deg_to_rad(6 + i * 19)
			s.spike(sc + Vector3(side * sin(a) * 0.29, -0.09, cos(a) * 0.3), Vector3(side * 0.05, -1, 0.05), Vector3.ZERO, 0.15 if i == 1 else 0.09, 0.036, Color("efe6cc"), Color.WHITE, 2, 6)
	s.bone("jaw", "head", Vector3(0, 2.0, 0.28))
	s.ball(Vector3(0, 1.95, 0.47), Vector3(0.27, 0.075, 0.31), bone, low, 18, 7)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 2.0, 0.47), Vector3(0.21, 0.045, 0.25), soul_hot, soul, 12, 5)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.gloss(0.3)
		s.tube([hc + Vector3(side * 0.3, 0.24, -0.1), hc + Vector3(side * 0.52, 0.42, -0.26), hc + Vector3(side * 0.66, 0.68, -0.34), hc + Vector3(side * 0.64, 0.98, -0.28), hc + Vector3(side * 0.52, 1.18, -0.14)], [Vector2.ONE * 0.125, Vector2.ONE * 0.115, Vector2.ONE * 0.09, Vector2.ONE * 0.055, Vector2.ONE * 0.004], [dark, dark.lightened(0.1), Color("7a7a5c"), bone, bone.lightened(0.4)], 12, Vector3.BACK)
		s.spike(hc + Vector3(side * 0.44, -0.02, -0.12), Vector3(side, 0.2, -0.7), Vector3(0, 0.2, -0.2), 0.42, 0.09, bone, bone.lightened(0.3), 5)
		s.spike(hc + Vector3(side * 0.4, -0.18, -0.08), Vector3(side, -0.15, -0.7), Vector3(0, 0.2, -0.2), 0.3, 0.07, bone, bone.lightened(0.3), 4)
		s.gloss(0.0)
	s.crown(hc + Vector3(0, 0.27, -0.05), 0.31, 0.36, Color("b08a38"), Color("5e4a24"), Color("30e080"), 5)


func trial_guardian(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("ffe6a0")
	s.rim_amount = 0.5
	var skin := Color("3f78c8")
	var low := Color("28488e")
	var ivory := Color("c9bfae")
	var ivory_low := Color("8f86a0")
	var red := Color("c23a4c")
	for side: float in [-1.0, 1.0]:
		_leg(s, side, Vector3(side * 0.22, 0.62, 0), 0.155, red, GOLD, GOLD_LOW, GOLD_HI)
	s.bone("body")
	# The deity's folded loincloth and hip fins.
	var kilt := []
	for k: Array in [[0.9, 0.37, 0.31], [0.76, 0.42, 0.36], [0.58, 0.46, 0.4], [0.44, 0.49, 0.43]]:
		kilt.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": red.lerp(Color("7a1c3a"), (0.9 - float(k[0])) * 2.0)})
	s.loft(kilt, 24)
	s.ring(Vector3(0, 0.44, 0), Vector3.UP, 0.49, 0.035, GOLD_HI, GOLD_LOW, 28, 6, 0.88)
	for side: float in [-1.0, 0.0, 1.0]:
		var b := Basis(Vector3.RIGHT, Vector3(side * 0.28, -1, 0.14).normalized(), Vector3.ZERO)
		b.z = b.x.cross(b.y).normalized()
		s.plate(T.leaf(0.56 if side == 0.0 else 0.42, 0.13), Transform3D(b, Vector3(side * 0.22, 0.88, 0.36 - absf(side) * 0.06)), 0.05, GOLD_HI, GOLD, GOLD_LOW, 0.04)
	s.bone("chest", "body", Vector3(0, 0.84, 0))
	var c := Vector3(0, 1.16, 0)
	var r := Vector3(0.42, 0.38, 0.32)
	s.ball(c, r, ivory, ivory_low, 22, 12)
	s.gloss(0.45)
	s.ring(Vector3(0, 0.9, 0), Vector3.UP, 0.37, 0.055, GOLD_HI, GOLD_LOW, 24, 6, 0.84)
	s.ball(Vector3(0, 0.9, 0.35), Vector3(0.09, 0.09, 0.05), Color("6fe0ff"), Color("1c78c8"), 12, 7)
	s.patch(c, r, 0, 44, T.circle(1.0, 0.62, 24), GOLD_HI, GOLD, 0.03, 4)
	s.paint(T.GLOW)
	s.patch(c, r, 0, 14, T.star(8, 0.24, 0.12), Color("fff2b0"), Color("ffb42a"), 0.05)
	s.paint(T.LIT, 0.0)
	_halo(s, Vector3(0, 1.72, -0.42), 0.78, 16, 0.44, GOLD, Color("ffe07a"), 0.1)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.46, 1.32, 0)
		_arm(s, side, sh, sh + Vector3(side * 0.26, -0.44, 0.18), 0.105, skin, low, GOLD, GOLD_LOW, GOLD_HI)
		s.bone("arm_" + ("l" if side > 0.0 else "r"))
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.05, 0.08, 0), Vector3(0.21, 0.15, 0.2), GOLD_HI, GOLD_LOW, 16, 9)
		s.spike(sh + Vector3(side * 0.16, 0.14, 0), Vector3(side, 0.7, 0), Vector3(0, 0.5, 0), 0.26, 0.08, GOLD, GOLD_HI, 5)
		s.gloss(0.0)
		# The upper pair of arms raise the sun and the moon.
		var up := Vector3(side * 0.4, 1.42, -0.1)
		var palm := up + Vector3(side * 0.52, 0.42, 0.0)
		s.bone("sway_arm_" + ("l" if side > 0.0 else "r"), "chest", up)
		s.limb([up, up + Vector3(side * 0.38, 0.02, -0.02), palm], [Vector2.ONE * 0.1, Vector2.ONE * 0.09, Vector2.ONE * 0.075], [skin, skin, skin.lightened(0.08)], 10, Vector3.BACK)
		s.gloss(0.5)
		s.ring(palm + Vector3(-side * 0.03, -0.1, 0), Vector3(side * 0.3, 1, 0), 0.085, 0.03, GOLD_HI, GOLD_LOW, 14, 6)
		s.gloss(0.0)
		s.ball(palm + Vector3(side * 0.01, 0.06, 0.01), Vector3(0.1, 0.08, 0.1), skin.lightened(0.08), low, 10, 7)
		s.paint(T.GLOW)
		if side > 0.0:
			s.ball(palm + Vector3(0.02, 0.28, 0), Vector3.ONE * 0.13, Color("fff0a0"), Color("ffa42a"), 14, 9)
			for i in 8:
				var a := TAU * float(i) / 8.0
				s.spike(palm + Vector3(0.02 + cos(a) * 0.12, 0.28 + sin(a) * 0.12, 0), Vector3(cos(a), sin(a), 0), Vector3.ZERO, 0.12, 0.035, Color("ffb42a"), Color("fff0a0"), 2, 5)
		else:
			var moon := PackedVector2Array()
			for i in 13:
				var a := lerpf(-2.2, 2.2, float(i) / 12.0)
				moon.append(Vector2(cos(a), sin(a)) * 0.19)
			for i in 11:
				var a := lerpf(1.9, -1.9, float(i) / 10.0)
				moon.append(Vector2(-0.075, 0) + Vector2(cos(a), sin(a)) * 0.14)
			s.plate(moon, Transform3D(Basis(), palm + Vector3(-0.02, 0.28, 0)), 0.06, Color("eaf4ff"), Color("8ac4ff"), Color("9ad0ff"))
		s.paint(T.LIT)
	s.bone("hand_r")
	_sword(s, Vector3(-0.76, 0.76, 0.26), Vector3(-0.5, 0.9, 0.6), Vector3(0.35, -0.3, 1), 1.15, 0.115, Color("cfd8ea"), Color("8898c0"), GOLD, Color("ffb42a"), true)
	s.bone("hand_l")
	# A round shield of the sun.
	var sa := Vector3(0.86, 0.86, 0.36)
	var sn := Vector3(0.45, 0.1, 1).normalized()
	s.gloss(0.45)
	s.dome(sa, sn, Vector3.UP, 0.34, 0.34, 0.12, Color("e0b048"), Color("a86c20"), 24, 4)
	s.ring(sa, sn, 0.34, 0.035, GOLD_HI, GOLD_LOW, 24, 6)
	s.dome(sa + sn * 0.07, sn, Vector3.UP, 0.19, 0.19, 0.09, red.lightened(0.1), red.darkened(0.3), 18, 3)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(sa + sn * 0.17, Vector3.ONE * 0.065, Color("fff2b0"), Color("ffb42a"), 10, 7)
	s.paint(T.LIT)
	_cape(s, 1.46, 0.34, -0.24, 0.14, 0.66, 0.34, Color("e2d6c0"), Color("b89a78"), red.darkened(0.2))
	s.bone("head", "chest", Vector3(0, 1.48, 0.02))
	var hc := Vector3(0, 1.84, 0.06)
	var hr := Vector3(0.42, 0.4, 0.38)
	s.ball(hc, hr, skin.lightened(0.1), low.lightened(0.08), 24, 14)
	s.eyes("head", hc, hr, 25, -3, 0.12, Color("c8780a"), Color("ffe05a"), "angry", skin)
	s.line_on(hc, hr, 0, -34, T.arc(0.2, 0.06), 0.016, Color("16264e"))
	s.paint(T.GLOW)
	s.patch(hc, hr, 0, 20, T.leaf(0.24, 0.07), Color("fff2b0"), Color("ffb42a"), 0.02)
	s.paint(T.LIT, 0.5)
	# The tiered crown of the gods, with its ear flames.
	var y := hc.y + 0.24
	var tier := []
	for k: Array in [[0.0, 0.395, GOLD_LOW], [0.05, 0.41, GOLD], [0.13, 0.4, GOLD_HI], [0.15, 0.32, GOLD_LOW], [0.27, 0.31, GOLD], [0.29, 0.24, GOLD_LOW], [0.41, 0.22, GOLD_HI], [0.43, 0.15, GOLD_LOW], [0.56, 0.12, GOLD], [0.76, 0.05, GOLD_HI], [1.0, 0.004, Color("fff2b0")]]:
		tier.append({"c": Vector3(0, y + float(k[0]), 0.02 - float(k[0]) * 0.12), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.94), "col": k[2]})
	s.loft(tier, 22)
	s.ball(Vector3(0, y + 0.1, 0.4), Vector3(0.07, 0.085, 0.045), Color("ff8a8a"), Color("c81e3c"), 12, 7)
	for side: float in [-1.0, 1.0]:
		s.tuft(hc + Vector3(side * 0.4, 0.06, -0.02), Vector3(side * 0.42, 1, -0.1), Vector3(side * 0.4, 0.2, 0), 0.4, Vector2(0.09, 0.035), GOLD, GOLD_HI, Vector3.BACK)
		s.tuft(hc + Vector3(side * 0.42, -0.02, -0.02), Vector3(side * 0.9, 0.5, -0.1), Vector3(0, 0.5, 0), 0.3, Vector2(0.075, 0.03), GOLD_LOW, GOLD_HI, Vector3.BACK)
		s.ball(hc + Vector3(side * 0.42, -0.14, 0.02), Vector3(0.05, 0.08, 0.05), GOLD_HI, GOLD_LOW, 8, 6)
	s.gloss(0.0)


## A slender chibi lady's head: face, eyes, small mouth. Returns nothing; bone "head".
func _lady(s: T, hc: Vector3, hr: Vector3, skin: Color, low: Color, iris: Color, iris_low: Color, mood: String, lip: Color) -> void:
	s.bone("head", "chest", hc - Vector3(0, hr.y * 0.9, 0))
	s.ball(hc, hr, skin, low, 24, 14)
	s.eyes("head", hc, hr, 25, -6, 0.13, iris, iris_low, mood, low.darkened(0.1), 0.78)
	s.line_on(hc, hr, 0, -34, T.arc(0.12, 0.05), 0.014, lip)


func shadow_seraph(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("c8a0ff")
	s.rim_amount = 0.6
	var night := Color("4a3c96")
	var deep := Color("271f58")
	var silver := Color("a8a6d0")
	var silver_low := Color("5c588e")
	var skin := Color("cdb4e0")
	var skin_low := Color("9478bc")
	# A gown that closes like a bud, petals of night.
	s.bone("body")
	var gown := []
	for k: Array in [[1.0, 0.2, 0.17], [0.88, 0.25, 0.22], [0.7, 0.34, 0.31], [0.5, 0.36, 0.33], [0.3, 0.26, 0.24], [0.12, 0.12, 0.11], [0.0, 0.01, 0.01]]:
		gown.append({"c": Vector3(0, k[0], -0.06 * (1.0 - float(k[0]))), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": deep.lerp(night, float(k[0]))})
	s.loft(gown, 22)
	for i in 8:
		var a := TAU * float(i) / 8.0 + PI * 0.5
		s.bone("sway_petal%d" % (i % 4), "body", Vector3(0, 0.95, 0))
		var out := Vector3(cos(a), 0, sin(a))
		var b := Basis(Vector3(-sin(a), 0, cos(a)), (Vector3.DOWN + out * 0.52).normalized(), Vector3.ZERO)
		b.z = b.x.cross(b.y).normalized()
		s.plate(T.leaf(0.68 if i % 2 == 0 else 0.56, 0.14), Transform3D(b, Vector3(0, 0.94, 0) + out * 0.17), 0.03, night if i % 2 == 0 else silver_low, Color("8a6ae0") if i % 2 == 0 else silver, silver, 0.03)
	s.bone("chest", "body", Vector3(0, 0.96, 0))
	s.gloss(0.45)
	var first := s.tris()
	s.loft([{"c": Vector3(0, 0.94, 0), "u": Vector3(0.2, 0, 0), "w": Vector3(0, 0, 0.17), "col": silver_low}, {"c": Vector3(0, 1.1, 0.01), "u": Vector3(0.245, 0, 0), "w": Vector3(0, 0, 0.21), "col": silver}, {"c": Vector3(0, 1.24, 0), "u": Vector3(0.24, 0, 0), "w": Vector3(0, 0, 0.19), "col": silver}, {"c": Vector3(0, 1.34, 0), "u": Vector3(0.12, 0, 0), "w": Vector3(0, 0, 0.11), "col": skin}], 20)
	s.gloss(0.0)
	s.cling(first)
	s.paint(T.GLOW)
	s.patch(Vector3(0, 1.14, 0), Vector3(0.24, 0.2, 0.2), 0, 6, T.star(4, 0.5, 0.17), Color("f4e4ff"), Color("a86aff"), 0.02)
	s.paint(T.LIT)
	s.cling()
	# Six wings of dusk: two great pairs flap, a small one sways at the hips.
	for side: float in [-1.0, 1.0]:
		s.wing_feather(side, Vector3(side * 0.12, 1.24, -0.18), 1.6, 1.3, Color("6a54c8"), Color("4a3c9c"), Color("2a2260"), "chest", 8)
		var tag := "l" if side > 0.0 else "r"
		s.bone("sway_wing_" + tag, "chest", Vector3(side * 0.1, 1.1, -0.18))
		for row in 2:
			for i in 5:
				var a := lerpf(-1.25, -0.1, float(i) / 4.0)
				s.tuft(Vector3(side * 0.1, 1.08, -0.2 + row * 0.03), Vector3(cos(a) * side, sin(a), -0.25), Vector3(0, -0.12, 0), [1.0, 0.66][row] * (0.62 + 0.09 * i), Vector2(0.1, 0.025), [Color("8a7ad8"), Color("b8a8f0")][row].darkened(0.15), [Color("8a7ad8"), Color("c8baf6")][row], Vector3.BACK, 4, 6)
		var sh := Vector3(side * 0.25, 1.24, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.22, -0.26, 0.2)
		s.limb([sh, sh + Vector3(side * 0.16, -0.16, 0.02), wrist], [Vector2.ONE * 0.075, Vector2.ONE * 0.065, Vector2.ONE * 0.055], [skin, skin, skin_low], 10, Vector3.BACK)
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.02, 0.05, 0), Vector3(0.12, 0.09, 0.12), silver, silver_low, 14, 8)
		s.spike(sh + Vector3(side * 0.09, 0.09, 0), Vector3(side, 0.8, -0.1), Vector3(0, 0.3, 0), 0.2, 0.05, silver, Color("e8e4ff"), 4)
		s.tube([sh + Vector3(side * 0.17, -0.18, 0.05), wrist], [Vector2(0.08, 0.08), Vector2(0.075, 0.075)], [silver, silver_low], 12, Vector3.BACK)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.01, -0.03, 0.05), Vector3(0.068, 0.06, 0.075), skin, skin_low, 10, 7)
	# The moonlit lance.
	s.bone("hand_r")
	var at := Vector3(-0.48, 0.95, 0.25)
	var up := Vector3(-0.12, 1, 0.1).normalized()
	s.gloss(0.5)
	s.limb([at - up * 0.8, at + up * 0.75], [Vector2.ONE * 0.026], [silver_low, silver], 8)
	s.ring(at + up * 0.76, up, 0.06, 0.025, silver, silver_low, 12, 6)
	s.gloss(0.0)
	var lb := Basis(up.cross(Vector3.BACK).normalized(), up, Vector3.ZERO)
	lb.z = lb.x.cross(lb.y).normalized()
	s.plate(PackedVector2Array([Vector2(0, 0), Vector2(0.13, 0.12), Vector2(0.06, 0.24), Vector2(0, 0.62), Vector2(-0.06, 0.24), Vector2(-0.13, 0.12)]), Transform3D(lb, at + up * 0.78), 0.05, Color("e8e0ff"), silver_low, silver, 0.03)
	s.paint(T.GLOW)
	s.ball(at + up * 0.93, Vector3.ONE * 0.055, Color("f4e4ff"), Color("a86aff"), 10, 7)
	s.paint(T.LIT)
	var hc := Vector3(0, 1.66, 0.04)
	var hr := Vector3(0.36, 0.34, 0.33)
	_lady(s, hc, hr, skin, skin_low, Color("5a1c9a"), Color("d08aff"), "angry", Color("5a2a78"))
	# Long hair and a winged silver circlet.
	var hair := Color("3a3080")
	var hair_hi := Color("6a5ac0")
	_hair(s, hc, hr, hair, hair_hi, 0.95)
	s.gloss(0.5)
	s.ring(hc + Vector3(0, 0.15, 0.0), Vector3(0, 1, 0.22), 0.355, 0.028, silver, silver_low, 26, 6, 0.95)
	s.ball(hc + Vector3(0, 0.09, 0.35), Vector3(0.05, 0.065, 0.03), Color("f0c8ff"), Color("9a4aff"), 10, 7)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			s.tuft(hc + Vector3(side * 0.35, 0.14, 0.02), Vector3(side * (0.5 + i * 0.35), 1.0 - i * 0.32, -0.35), Vector3(0, 0.15, -0.1), 0.42 - i * 0.07, Vector2(0.06, 0.02), silver_low, Color("dcd8ff"), Vector3.BACK, 4, 6)
	s.gloss(0.0)
	s.bone("spin_halo", "head", hc + Vector3(0, 0.62, -0.06))
	s.paint(T.GLOW)
	s.ring(hc + Vector3(0, 0.62, -0.06), Vector3.UP, 0.3, 0.02, Color("e4c8ff"), Color("a070ff"), 28, 5)
	for i in 6:
		var a := TAU * float(i) / 6.0
		s.spike(hc + Vector3(cos(a) * 0.3, 0.62, -0.06 + sin(a) * 0.3), Vector3(cos(a), 0.5, sin(a)), Vector3.ZERO, 0.15, 0.032, Color("a070ff"), Color("f0e0ff"), 2, 5)
	s.paint(T.LIT)


## A cap of hair, a fringe parted over the brow and long locks down the back.
func _hair(s: T, hc: Vector3, hr: Vector3, hair: Color, hi: Color, long: float) -> void:
	s.bone("head")
	s.gloss(0.25)
	var cap := []
	for i in 8:
		var a := lerpf(-0.12, PI * 0.5, float(i) / 7.0)
		cap.append({"c": hc + Vector3(0, sin(a) * hr.y * 1.1 + 0.06 * (1.0 - float(i) / 7.0), -0.035 - cos(a) * 0.02), "u": Vector3(maxf(cos(a), 0.01) * hr.x * 1.1, 0, 0), "w": Vector3(0, 0, maxf(cos(a), 0.01) * hr.z * 0.86), "w2": Vector3(0, 0, maxf(cos(a), 0.01) * hr.z * 1.14), "col": hair.lerp(hi, float(i) / 9.0)})
	# (Open over the face: the front of the lowest rings lifts off the brow.)
	for i in 3:
		cap[i]["w"] = Vector3(0, 0.3 - i * 0.07, (cap[i]["w"] as Vector3).z * (0.9 + i * 0.03))
	s.loft(cap, 24)
	for i in 7:
		var u := float(i) / 6.0 * 2.0 - 1.0
		var root := hc + Vector3(u * hr.x * 0.72, hr.y * (1.02 - absf(u) * 0.3), hr.z * (0.72 - absf(u) * 0.3))
		s.tuft(root, Vector3(u * 0.75, -0.62 - absf(u) * 0.5, 0.62 - absf(u) * 0.35), Vector3(u * 0.12, -0.45, -0.3), hr.y * (0.52 + absf(u) * 0.5), Vector2(0.085, 0.045), hair.lightened(0.05), hi, Vector3.BACK, 5, 7)
	for i in 7:
		var u := float(i) / 6.0 * 2.0 - 1.0
		s.bone("sway_hair%d" % (i % 3), "head", hc + Vector3(0, 0, -hr.z * 0.7))
		s.tuft(hc + Vector3(u * hr.x * 0.92, hr.y * 0.1, -hr.z * (0.85 - absf(u) * 0.55)), Vector3(u * 0.35, -1, -0.35 + absf(u) * 0.2), Vector3(u * 0.12, 0.1, -0.16), long * (1.0 - absf(u) * 0.22), Vector2(0.125, 0.085), hair, hi, Vector3.BACK, 7, 8)
	s.bone("head")
	s.gloss(0.0)


func shadow_queen(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("7ae8ff")
	s.rim_amount = 0.55
	var ink := Color("3c2c78")
	var deep := Color("1e1846")
	var coral := Color("d84a8a")
	var teal := Color("38b8c0")
	var skin := Color("c4b6e2")
	var skin_low := Color("8a78b8")
	s.bone("body")
	# A gown that spreads into the deep: a bell with eight curling arms.
	var gown := []
	for k: Array in [[1.24, 0.2, 0.17], [1.1, 0.24, 0.21], [0.92, 0.34, 0.31], [0.72, 0.5, 0.46], [0.54, 0.64, 0.6], [0.44, 0.68, 0.64], [0.4, 0.6, 0.56], [0.46, 0.3, 0.3]]:
		gown.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": deep.lerp(ink.lightened(0.08), clampf((float(k[0]) - 0.36) * 1.3, 0.0, 1.0))})
	s.loft(gown, 28)
	for i in 14:
		var a := TAU * float(i) / 14.0
		s.ball(Vector3(cos(a) * 0.66, 0.45, sin(a) * 0.62), Vector3(0.05, 0.05, 0.05), Color("e8e4ff"), Color("9ab8e0"), 8, 6)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a) * 0.94)
		var turn := Vector3(-sin(a), 0, cos(a)) * (1.0 if i % 2 == 0 else -1.0)
		var root := out * 0.46 + Vector3(0, 0.5, 0)
		s.flex(["tail_%da" % i, "tail_%db" % i], "body", [root, root + out * 0.24 + Vector3(0, -0.22, 0), root + out * 0.52 + Vector3(0, -0.4, 0) + turn * 0.04, root + out * 0.76 + Vector3(0, -0.36, 0) + turn * 0.14, root + out * 0.82 + Vector3(0, -0.18, 0) + turn * 0.26, root + out * 0.7 + Vector3(0, -0.1, 0) + turn * 0.3], [Vector2.ONE * 0.13, Vector2.ONE * 0.115, Vector2.ONE * 0.09, Vector2.ONE * 0.065, Vector2.ONE * 0.045, Vector2.ONE * 0.02], [ink, ink, Color("5a3c9a"), Color("7a4ab8"), Color("a85ac8"), coral], 10, Vector3.UP)
	for side: float in [-1.0, 0.0, 1.0]:
		s.bone("sway_sash", "body", Vector3(0, 1.1, 0.1))
		var b := Basis(Vector3.RIGHT, Vector3(side * 0.42, -1, 0.5).normalized(), Vector3.ZERO)
		b.z = b.x.cross(b.y).normalized()
		s.plate(T.leaf(0.66 if side == 0.0 else 0.58, 0.12), Transform3D(b, Vector3(side * 0.12, 1.12, 0.2)), 0.03, teal, Color("1c5a80"), Color("8af0e8"), 0.02)
	s.bone("chest", "body", Vector3(0, 1.18, 0))
	s.gloss(0.35)
	s.loft([{"c": Vector3(0, 1.18, 0), "u": Vector3(0.2, 0, 0), "w": Vector3(0, 0, 0.17), "col": ink}, {"c": Vector3(0, 1.34, 0.01), "u": Vector3(0.25, 0, 0), "w": Vector3(0, 0, 0.21), "col": Color("54409c")}, {"c": Vector3(0, 1.46, 0), "u": Vector3(0.23, 0, 0), "w": Vector3(0, 0, 0.18), "col": Color("54409c")}, {"c": Vector3(0, 1.5, 0), "u": Vector3(0.18, 0, 0), "w": Vector3(0, 0, 0.14), "col": skin}, {"c": Vector3(0, 1.6, 0), "u": Vector3(0.1, 0, 0), "w": Vector3(0, 0, 0.1), "col": skin}], 20)
	s.ring(Vector3(0, 1.2, 0), Vector3.UP, 0.21, 0.035, GOLD_HI, GOLD_LOW, 20, 6, 0.86)
	s.gloss(0.0)
	s.paint(T.GLOW)
	s.ball(Vector3(0, 1.36, 0.215), Vector3(0.06, 0.075, 0.035), Color("d8fff8"), Color("2ad0d8"), 12, 7)
	s.paint(T.LIT)
	# A high collar of black coral fins.
	for i in 7:
		var u := float(i) / 6.0 * 2.0 - 1.0
		var a := u * 1.75
		var out := Vector3(sin(a), 0, -cos(a))
		var b := Basis(Vector3(cos(a), 0, sin(a)), (Vector3.UP + out * 0.75).normalized(), Vector3.ZERO)
		b.z = b.x.cross(b.y).normalized()
		s.plate(T.leaf(0.56 - absf(u) * 0.16, 0.11), Transform3D(b, Vector3(0, 1.48, -0.02) + out * 0.17), 0.03, coral, ink, coral.lightened(0.2), 0.02)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.25, 1.44, 0)
		var wrist := sh + Vector3(side * 0.3, -0.16, 0.24)
		s.bone("arm_" + tag, "chest", sh)
		s.limb([sh, sh + Vector3(side * 0.2, -0.17, 0.06), wrist], [Vector2.ONE * 0.075, Vector2.ONE * 0.065, Vector2.ONE * 0.055], [skin, skin, skin], 10, Vector3.BACK)
		# Trailing sleeves.
		s.tube([sh + Vector3(side * 0.12, -0.1, 0.03), wrist + Vector3(-side * 0.02, -0.02, 0)], [Vector2(0.09, 0.09), Vector2(0.16, 0.16)], [ink, Color("5a48a8")], 14, Vector3.BACK)
		s.tuft(wrist + Vector3(-side * 0.02, -0.08, -0.03), Vector3(side * 0.2, -1, -0.25), Vector3(0, 0, -0.2), 0.5, Vector2(0.13, 0.05), Color("5a48a8"), coral, Vector3.BACK)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.04, -0.01, 0.06), Vector3(0.068, 0.06, 0.075), skin, skin_low, 10, 7)
	# Her sceptre: a black pearl in a crescent of coral.
	s.bone("hand_r")
	var at := Vector3(-0.6, 1.27, 0.31)
	s.gloss(0.5)
	s.limb([at + Vector3(0, -0.8, 0), at + Vector3(0, 0.44, 0)], [Vector2.ONE * 0.028], [GOLD_LOW, GOLD_HI], 8)
	s.ring(at + Vector3(0, 0.44, 0), Vector3.UP, 0.05, 0.022, GOLD_HI, GOLD_LOW, 12, 6)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		s.spike(at + Vector3(side * 0.03, 0.46, 0), Vector3(side, 0.55, 0), Vector3(-side * 0.85, 0.75, 0), 0.4, 0.045, coral.darkened(0.2), coral.lightened(0.3), 7, 8)
	s.paint(T.GLOW)
	s.ball(at + Vector3(0, 0.68, 0), Vector3.ONE * 0.12, Color("d8fff8"), Color("2ab8e0"), 14, 9)
	s.paint(T.LIT)
	var hc := Vector3(0, 1.9, 0.05)
	var hr := Vector3(0.38, 0.35, 0.34)
	_lady(s, hc, hr, skin, skin_low, Color("0e5a78"), Color("4af0e0"), "angry", Color("8a2a68"))
	_hair(s, hc, hr, Color("2a2258"), Color("6a4aa8"), 1.05)
	s.patch(hc, hr, 0, 24, T.leaf(0.2, 0.07), Color("8af0e8"), teal, 0.012)
	# The crown: branching black coral with pearls.
	s.gloss(0.4)
	s.ring(hc + Vector3(0, 0.25, -0.03), Vector3(0, 1, 0.12), 0.31, 0.035, GOLD_HI, GOLD_LOW, 24, 6)
	for i in 7:
		var a := PI * 0.5 + TAU * float(i) / 7.0
		var out := Vector3(cos(a), 0, sin(a))
		var tall := 0.62 if i == 0 else 0.5
		var root := hc + Vector3(0, 0.27, -0.03) + out * 0.3
		s.spike(root, Vector3.UP + out * 0.35, -out * 0.1, tall, 0.05, Color("3a2468"), coral, 6, 7)
		s.spike(root + (Vector3.UP + out * 0.32) * tall * 0.4, Vector3.UP * 0.6 + Vector3(-sin(a), 0, cos(a)) * (1.0 if i % 2 == 0 else -1.0), Vector3(0, 0.4, 0), tall * 0.36, 0.028, Color("6a3a88"), coral.lightened(0.2), 4, 6)
		s.ball(root + Vector3(0, 0.02, 0) + out * 0.03, Vector3.ONE * 0.042, Color("f0f4ff"), Color("9ac0e8"), 8, 6)
	s.gloss(0.0)
