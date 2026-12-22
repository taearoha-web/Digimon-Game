extends RefCounted
## The first three, and the measure of the rest: a jelly, a brute and a flying dragon boss.
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["pink_slime", "forest_orc", "fire_dragon"]


func pink_slime(s: T) -> void:
	s.rig = "hop"
	s.rim = Color("ffd0ec")
	s.rim_amount = 0.5
	var c := Vector3(0, 0.47, 0)
	var r := Vector3(0.6, 0.5, 0.56)
	var top := Color("f478b4")
	var low := Color("c93a86")
	s.gloss(0.8)
	# A drop of jelly: round, a flat wet hem, a curl on top.
	var rings := []
	for k: Array in [[0.0, 0.3, 0.0], [0.0, 0.5, 0.0], [0.03, 0.6, 0.08], [0.1, 0.655, 0.2], [0.2, 0.665, 0.32], [0.34, 0.65, 0.48], [0.48, 0.61, 0.62], [0.62, 0.535, 0.76], [0.74, 0.43, 0.88], [0.84, 0.3, 0.96], [0.91, 0.18, 1.0], [0.98, 0.1, 1.0], [1.06, 0.06, 1.0]]:
		var col := low.lerp(top, float(k[2]))
		var lean := maxf(float(k[0]) - 0.8, 0.0)
		rings.append({"c": Vector3(lean * 0.35, k[0], -lean * 0.2), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, float(k[1]) * 0.94), "col": col})
	var skin := s.tris()
	s.loft(rings, 30)
	s.bone("sway_curl", "body", Vector3(0.05, 1.0, -0.04))
	s.ball(Vector3(0.12, 1.1, -0.06), Vector3(0.1, 0.1, 0.1), top.lightened(0.25), top, 12, 8)
	s.bone("body")
	# Bubbles inside.
	s.cling(skin)
	s.gloss(0.0)
	for b: Array in [[52, -14, 0.07], [66, 6, 0.045], [-58, 2, 0.055], [-70, -16, 0.04]]:
		s.patch(c, r, b[0], b[1], T.circle(b[2], -1.0, 12), Color("ffc4e2"), Color("f79acb"), 0.006, 2)
	s.eyes("body", c, r, 27, 10, 0.155, Color("7a1f5c"), Color("e2489c"))
	s.cheeks(c, r, 45, -12, 0.13, Color("ff9ab4"))
	s.mouth(c, r, 0, -4, 0.15, 0.2)
	s.cling()


func forest_orc(s: T) -> void:
	s.rig = "biped"
	s.rim = Color("d8f0a0")
	var skin := Color("7cb23c")
	var shade := Color("4c7d2a")
	var hide := Color("7a4a2c")
	var hide_low := Color("4c2c1e")
	var iron := Color("6c6878")
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.21, 0.4, 0)
		s.bone("leg_" + tag, "body", hip)
		s.limb([hip + Vector3(0, 0.04, 0), hip + Vector3(side * 0.02, -0.16, 0), hip + Vector3(side * 0.03, -0.3, 0.02)], [Vector2(0.17, 0.17), Vector2(0.15, 0.15), Vector2(0.13, 0.13)], [skin, skin, shade], 12)
		s.ball(hip + Vector3(side * 0.03, -0.31, 0.07), Vector3(0.15, 0.1, 0.2), hide, hide_low)
		s.ring(hip + Vector3(side * 0.03, -0.22, 0.01), Vector3.UP, 0.135, 0.035, Color("c8a878"), Color("8a6848"), 14, 6)
	s.bone("chest", "body", Vector3(0, 0.44, 0))
	s.ball(Vector3(0, 0.66, 0), Vector3(0.43, 0.38, 0.36), skin, shade, 20, 12)
	s.patch(Vector3(0, 0.66, 0), Vector3(0.43, 0.38, 0.36), 0, -8, T.circle(0.68, 0.62, 20), Color("c6d886"), Color("9ab860"), 0.008)
	# The hide kilt, its belt and a skull buckle.
	var kilt := []
	for k: Array in [[0.56, 0.425, 0.36], [0.46, 0.43, 0.37], [0.34, 0.45, 0.39], [0.24, 0.47, 0.41]]:
		kilt.append({"c": Vector3(0, k[0], 0), "u": Vector3(k[1], 0, 0), "w": Vector3(0, 0, k[2]), "col": hide.lerp(hide_low, (0.56 - float(k[0])) * 2.6)})
	s.loft(kilt, 22)
	for i in 11:
		var a := TAU * float(i) / 11.0
		s.tuft(Vector3(cos(a) * 0.45, 0.27, sin(a) * 0.39), Vector3(cos(a) * 0.2, -1, sin(a) * 0.2), Vector3.ZERO, 0.13, Vector2(0.1, 0.03), hide, hide_low, Vector3(cos(a), 0, sin(a)), 3, 6)
	s.ring(Vector3(0, 0.53, 0), Vector3.UP, 0.42, 0.04, Color("a86e3a"), Color("6a3e22"), 24, 6, 0.86)
	s.ball(Vector3(0, 0.53, 0.39), Vector3(0.09, 0.085, 0.05), Color("f0e6cc"), Color("c8b890"), 10, 7)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(Vector3(side * 0.035, 0.535, 0.43), Vector3(0.022, 0.026, 0.014), Color("3a2030"), Color("3a2030"), 7, 5)
	s.paint(T.LIT)
	# A strap over the shoulder with an iron pad.
	s.tube([Vector3(-0.3, 0.42, 0.24), Vector3(-0.1, 0.62, 0.38), Vector3(0.16, 0.84, 0.31), Vector3(0.3, 0.97, 0.08)], [Vector2(0.05, 0.03)], [Color("8a5630")], 6, Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.42, 0.86, 0)
		s.bone("arm_" + tag, "chest", sh)
		var wrist := sh + Vector3(side * 0.2, -0.36, 0.1)
		s.limb([sh + Vector3(-side * 0.05, 0.03, 0), sh + Vector3(side * 0.1, -0.12, 0.02), wrist], [Vector2(0.14, 0.14), Vector2(0.135, 0.135), Vector2(0.12, 0.12)], [skin, skin, shade], 12, Vector3.BACK)
		s.gloss(0.4)
		s.tube([sh + Vector3(side * 0.13, -0.2, 0.05), wrist + Vector3(0, 0.03, 0)], [Vector2(0.145, 0.145), Vector2(0.14, 0.14)], [iron.lightened(0.1), iron.darkened(0.2)], 12, Vector3.BACK)
		if side > 0.0:
			s.ball(sh + Vector3(0.04, 0.07, 0), Vector3(0.2, 0.15, 0.2), iron.lightened(0.25), iron.darkened(0.2), 14, 8)
			for k: Array in [[0.06, 0.2, 0.0], [0.16, 0.14, 0.08], [0.15, 0.14, -0.1]]:
				s.spike(sh + Vector3(k[0], k[1], k[2]), Vector3(k[0], 0.16, k[2]), Vector3.ZERO, 0.16, 0.05, Color("d8d0c0"), Color.WHITE, 3)
		s.gloss(0.0)
		s.bone("hand_" + tag, "arm_" + tag, wrist)
		s.ball(wrist + Vector3(side * 0.02, -0.07, 0.03), Vector3(0.13, 0.12, 0.14), skin, shade, 12, 8)
		s.ball(wrist + Vector3(-side * 0.1, -0.05, 0.1), Vector3(0.05, 0.05, 0.07), skin, shade, 8, 6)
		if side < 0.0:
			_club(s, wrist + Vector3(-0.02, -0.08, 0.08))
	s.bone("head", "chest", Vector3(0, 1.0, 0.04))
	var c := Vector3(0, 1.24, 0.06)
	var r := Vector3(0.42, 0.36, 0.37)
	s.ball(c, r, skin.lightened(0.06), shade.lightened(0.08), 24, 14)
	var jaw := Vector3(0, 1.08, 0.13)
	var jr := Vector3(0.35, 0.19, 0.32)
	s.ball(jaw, jr, skin, shade.lightened(0.05), 20, 10)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.bone("ear_" + tag, "head", Vector3(side * 0.37, 1.24, 0.02))
		var ear := T.leaf(0.36, 0.11)
		var at := Transform3D(Basis(Vector3(0, side, 0.0), Vector3(side, 0.42, -0.25).normalized(), Vector3(0.1 * side, 0, 1).normalized()), Vector3(side * 0.34, 1.24, 0.03))
		s.plate(ear, at, 0.05, skin.lightened(0.1), shade, shade, 0.03)
		s.plate(T.leaf(0.24, 0.06), at.translated_local(Vector3(0, 0.05, 0.045)), 0.02, Color("e8a0a0"), Color("c07078"), Color("c07078"), 0.01)
		s.bone("head")
		s.gloss(0.3)
		s.spike(jaw + Vector3(side * 0.2, 0.05, 0.27), Vector3(side * 0.5, 1, 0.1), Vector3(-side * 0.1, 0, -0.1), 0.12, 0.042, Color("f2e6c4"), Color.WHITE, 4)
		s.gloss(0.0)
	s.ring(Vector3(0.63, 1.3, -0.05), Vector3.RIGHT, 0.05, 0.014, Color("ffd860"), Color("b8801e"), 12, 5)
	s.ball(c + Vector3(0, -0.05, 0.38), Vector3(0.1, 0.075, 0.07), skin.lightened(0.14), skin, 12, 8)
	s.eyes("head", c, r, 25, 6, 0.115, Color("9a3a12"), Color("f8a628"), "angry", shade.lightened(0.06))
	s.line_on(jaw, jr, 0, 16, T.arc(0.42, -0.08), 0.02, Color("2c3a18"))
	for side: float in [-1.0, 1.0]:
		s.patch(c, r, side * 52, 14, PackedVector2Array([Vector2(-0.16, 0.05), Vector2(0.14, 0.11), Vector2(0.14, 0.04), Vector2(-0.16, -0.02)]), Color("d8482e"), Color("d8482e"), 0.007, 1)
		s.patch(c, r, side * 52, 2, PackedVector2Array([Vector2(-0.14, 0.05), Vector2(0.12, 0.1), Vector2(0.12, 0.03), Vector2(-0.14, -0.02)]), Color("d8482e"), Color("d8482e"), 0.007, 1)
	# A crest of dark hair tied with a bone.
	s.bone("sway_hair", "head", Vector3(0, 1.56, 0))
	for i in 7:
		var t := float(i) / 6.0
		s.tuft(Vector3(0, 1.56 - t * t * 0.18, 0.12 - t * 0.38), Vector3(sin(float(i) * 2.4) * 0.16, 1.0 - t * 0.6, -0.25 - t * 0.6), Vector3(0, -0.1, -0.25), 0.32 - t * 0.08, Vector2(0.075, 0.075), Color("2e2234"), Color("6a4058"))


func _club(s: T, at: Vector3) -> void:
	var up := Vector3(0, 0.28, 1).normalized()
	var wood := Color("8a5a34")
	s.tube([at - up * 0.14, at + up * 0.16, at + up * 0.42, at + up * 0.6, at + up * 0.68], [Vector2(0.04, 0.04), Vector2(0.05, 0.05), Vector2(0.115, 0.115), Vector2(0.125, 0.125), Vector2(0.03, 0.03)], [wood.darkened(0.3), wood, wood.lightened(0.08), wood.lightened(0.14), wood], 12)
	s.gloss(0.4)
	var x := up.cross(Vector3.RIGHT).normalized()
	for row in 2:
		for i in 5:
			var a := TAU * (float(i) + 0.5 * float(row)) / 5.0
			var out := (Vector3.RIGHT * cos(a) + x * sin(a)).normalized()
			s.spike(at + up * (0.4 + 0.15 * float(row)) + out * 0.1, out, Vector3.ZERO, 0.1, 0.03, Color("b8b4c4"), Color.WHITE, 2, 6)
	s.gloss(0.0)


func fire_dragon(s: T) -> void:
	s.rig = "fly"
	s.strike = "bite"
	s.rim = Color("ffb060")
	s.rim_amount = 0.55
	var red := Color("d8442a")
	var deep := Color("8e2026")
	var cream := Color("f0c888")
	var cream_low := Color("d08a4a")
	var horn := Color("fff0cc")
	var c := Vector3(0, 1.1, -0.05)
	var r := Vector3(0.5, 0.56, 0.5)
	s.ball(c, r, red, deep, 24, 14)
	s.patch(c, r, 0, -6, T.circle(0.62, 0.92, 22), cream, cream_low, 0.012, 4)
	for i in 4:
		s.line_on(c, r, 0, 26 - i * 20, T.arc(0.44 - absf(float(i) - 1.4) * 0.05, 0.05), 0.012, cream_low.darkened(0.18))
	# Tail with a flame at the end.
	var path := [Vector3(0, 0.82, -0.36), Vector3(0, 0.66, -0.62), Vector3(0.06, 0.56, -0.9), Vector3(0.16, 0.6, -1.16), Vector3(0.24, 0.76, -1.36), Vector3(0.26, 0.98, -1.44)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.27, 0.27), Vector2(0.22, 0.22), Vector2(0.17, 0.17), Vector2(0.125, 0.125), Vector2(0.09, 0.09), Vector2(0.05, 0.05)], [red, red, red.lerp(deep, 0.3), red.lerp(deep, 0.5), deep, deep], 14)
	s.bone("tail3")
	_flame(s, Vector3(0.26, 0.96, -1.44), 0.42)
	for i in 5:
		var p: Vector3 = path[i]
		s.bone(["tail", "tail", "tail2", "tail2", "tail3"][i])
		s.spike(p + Vector3(0, [0.24, 0.2, 0.15, 0.11, 0.07][i], 0), Vector3(0, 1, -0.5), Vector3(0, 0, -0.2), 0.2 - i * 0.02, 0.07 - i * 0.008, Color("ff9a30"), Color("ffe080"), 3)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.34, 0.78, 0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.05, -0.04, 0.02), Vector3(0.2, 0.25, 0.24), red, deep, 14, 9)
		s.ball(hip + Vector3(side * 0.08, -0.26, 0.14), Vector3(0.15, 0.1, 0.22), red, deep, 14, 8)
		for k in 3:
			s.spike(hip + Vector3(side * 0.08 + (float(k) - 1.0) * 0.09, -0.29, 0.31), Vector3((float(k) - 1.0) * 0.2, -0.2, 1), Vector3(0, -0.2, 0), 0.12, 0.042, horn, Color.WHITE, 3)
		var sh := Vector3(side * 0.42, 1.24, 0.18)
		s.bone("arm_" + tag, "body", sh)
		s.limb([sh, sh + Vector3(side * 0.13, -0.14, 0.1), sh + Vector3(side * 0.08, -0.22, 0.27)], [Vector2(0.12, 0.12), Vector2(0.1, 0.1), Vector2(0.09, 0.09)], [red, red, deep], 10, Vector3.BACK)
		s.ball(sh + Vector3(side * 0.07, -0.22, 0.3), Vector3(0.11, 0.095, 0.11), red, deep, 10, 7)
		for k in 3:
			s.spike(sh + Vector3(side * 0.07 + (float(k) - 1.0) * 0.06, -0.24, 0.38), Vector3((float(k) - 1.0) * 0.3, -0.5, 1), Vector3(0, -0.3, 0), 0.1, 0.032, horn, Color.WHITE, 3)
		s.wing_skin(side, Vector3(side * 0.24, 1.5, -0.36), 1.6, 1.3, Color("ff9a34"), Color("d8482a"), deep)
	# The head: a round skull, a soft snout, great horns, a mane of flame.
	s.bone("neck", "body", Vector3(0, 1.5, 0.05))
	s.tube([Vector3(0, 1.36, 0.02), Vector3(0, 1.6, 0.08), Vector3(0, 1.8, 0.14)], [Vector2(0.33, 0.33), Vector2(0.27, 0.27), Vector2(0.27, 0.27)], [red], 14)
	s.bone("head", "neck", Vector3(0, 1.74, 0.12))
	var hc := Vector3(0, 2.02, 0.2)
	var hr := Vector3(0.47, 0.41, 0.43)
	s.ball(hc, hr, red.lightened(0.05), deep.lightened(0.06), 24, 14)
	var sc := Vector3(0, 1.9, 0.52)
	var sr := Vector3(0.31, 0.19, 0.31)
	s.ball(sc, sr, red.lightened(0.08), red, 20, 10)
	s.bone("jaw", "head", Vector3(0, 1.84, 0.3))
	s.ball(Vector3(0, 1.775, 0.48), Vector3(0.27, 0.11, 0.3), cream, cream_low, 18, 8)
	s.paint(T.UNLIT)
	s.ball(Vector3(0, 1.83, 0.5), Vector3(0.24, 0.06, 0.27), Color("a02c40"), Color("5a1428"), 14, 6)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(sc + Vector3(side * 0.11, 0.1, 0.25), Vector3(0.03, 0.022, 0.02), Color("5a1420"), Color("5a1420"), 8, 5)
		s.paint(T.LIT, 0.3)
		s.spike(sc + Vector3(side * 0.18, -0.1, 0.2), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.14, 0.04, horn, Color.WHITE, 3)
		s.spike(sc + Vector3(side * 0.07, -0.12, 0.27), Vector3(0, -1, 0.1), Vector3.ZERO, 0.08, 0.026, horn, Color.WHITE, 2)
		s.spike(hc + Vector3(side * 0.27, 0.26, -0.08), Vector3(side * 0.6, 0.8, -0.35), Vector3(side * -0.12, 0.35, -0.1), 0.62, 0.105, Color("5a2a30"), horn, 8, 9)
		s.gloss(0.0)
		s.spike(hc + Vector3(side * 0.4, 0.02, -0.06), Vector3(side, 0.25, -0.5), Vector3(0, 0.1, -0.2), 0.32, 0.08, Color("ff9a30"), Color("ffe080"), 4)
		s.spike(hc + Vector3(side * 0.4, -0.12, -0.02), Vector3(side, -0.1, -0.5), Vector3(0, 0.1, -0.2), 0.24, 0.065, Color("ff9a30"), Color("ffe080"), 4)
	s.eyes("head", hc, hr, 31, 6, 0.135, Color("b03a08"), Color("ffc22c"), "angry", deep.lightened(0.05))
	s.bone("sway_mane", "head", hc + Vector3(0, 0.36, -0.04))
	_flame(s, hc + Vector3(0, 0.3, -0.02), 0.5)
	s.bone("body")
	for i in 3:
		s.spike(Vector3(0, 1.5 - i * 0.24, -0.4 - i * 0.07), Vector3(0, 0.7, -1), Vector3(0, 0.1, -0.1), 0.26, 0.09, Color("ff9a30"), Color("ffe080"), 4)


func _flame(s: T, at: Vector3, size: float) -> void:
	s.paint(T.GLOW)
	for i in 7:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 6 else 1.0)
		s.tuft(at + out * size * 0.16, Vector3(0, 1, -0.2) + out * 0.42, Vector3(0, 0.25, -0.1) - out * 0.3, size * (1.25 if i == 6 else 0.72), Vector2.ONE * size * (0.24 if i == 6 else 0.17), Color("ff6a1c") if i < 6 else Color("ffb52e"), Color("ffc93c") if i < 6 else Color("fff2a4"), Vector3.RIGHT, 5, 7)
	s.paint(T.LIT)
