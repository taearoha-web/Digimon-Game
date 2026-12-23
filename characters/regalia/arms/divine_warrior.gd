extends RefCounted
## The gods' sword and shield of the warrior, after the ones the hero has always known: a
## broad blade of dark steel with a line of sunlight down it, between golden wings, a crown
## of dark blades round its root; a kite shield of white steel with the cross of light, a red
## heart in it and the halo over its brow. Now of one house with the white and crimson
## outfit: laurel in gold up the steel, swan's feathers under the gold, crimson enamel.
## WeaponKit's grip frame: the hand at the origin, +Y to the point, the face to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")
const S := preload("res://characters/regalia/arms/sword_arms.gd")
const LIGHT := Color("ffe45c")
const RUBY := Color("e0202c")


static func draw(root: Node3D, kind: String) -> bool:
	match kind:
		"sword": P.forge(root, "divine_warrior_sword", "warrior", _sword)
		"shield": P.forge(root, "divine_warrior_shield", "warrior", _shield)
		_: return false
	return true


static func _dress() -> Dictionary:
	var q := W.dress(GearFinish.palette(StarGearData.palette(200, "warrior")), Regalia.DIVINE)
	q["night"] = GearFinish.metal(Color("343a48"))
	q["gem"] = GearFinish.gem(RUBY)
	q["snow"] = GearFinish.feather(Color("f3efe6"))
	q["gild"] = GearFinish.feather(Color("d8983a"))
	return q


static func _sword(b: Dictionary) -> void:
	var q := _dress()
	var trim: Color = q.trim
	var night: Color = q.night
	var steel := GearFinish.metal(Color("e6e9f0"))
	var wide := 0.215
	var thick := 0.066
	var tip := 2.26
	var rows := []
	for k in [[0.0, 0.6], [0.05, 0.86], [0.11, 0.98], [0.16, 0.8], [0.24, 0.76], [0.56, 0.86], [0.7, 0.96], [0.78, 1.0], [0.85, 0.82], [0.93, 0.44], [1.0, 0.0]]:
		var u: float = k[0]
		rows.append([lerpf(0.26, tip, u), -wide * float(k[1]), wide * float(k[1]), thick * (1.0 - 0.7 * u * u)])
	# A deep fuller for the light, the gold beads, the dark flat, the honed white edge.
	P.blade(b, Vector3.ZERO, Basis.IDENTITY, rows, [[0.0, 0.5, night.darkened(0.35)], [0.17, 0.5, night.darkened(0.2)], [0.17, 1.0, trim], [0.25, 1.02, trim.lightened(0.14)], [0.25, 0.86, night.lightened(0.05)], [0.7, 0.62, night.lightened(0.1)], [0.7, 0.7, trim], [0.76, 0.62, trim.lightened(0.12)], [0.76, 0.56, steel], [1.0, 0.0, steel.lightened(0.15)]])
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		var ground := P.on(Vector3.ZERO, turn)
		# The line of sunlight, from the ruby to the point.
		var line := []
		var tone := []
		for k in 7:
			var u := k / 6.0
			var y := lerpf(0.72, tip - 0.12, u)
			var w := 0.02 * sin(PI * clampf(0.14 + 0.86 * u, 0.0, 1.0)) + 0.001
			var z := thick * (1.0 - 0.7 * pow(inverse_lerp(0.26, tip, y), 2.0)) * 0.56 + 0.002
			line.append([turn * Vector3(-w, y, z), turn * Vector3(w, y, z)])
			tone.append([LIGHT, LIGHT.lightened(0.45)])
		K.grid(b, line, tone, turn.z, true)
		# Laurel up both flats.
		for side in [-1.0, 1.0]:
			P.laurel(b, ground, [Vector2(side * 0.098, 0.7), Vector2(side * 0.088, 1.1), Vector2(side * 0.104, 1.52)], 0.125, 5, thick * 0.84, trim.darkened(0.04), trim.lightened(0.16))
		# The ruby at the blade's root and the great one in the guard.
		P.stone(b, P.on(turn * Vector3(0, 0.6, 0.046), turn), Vector2.ZERO, Vector3(0.05, 0.08, 0.046), q.gem, trim, "drop")
		P.stone(b, P.on(turn * Vector3(0, 0.25, 0.05), turn), Vector2.ZERO, Vector3(0.088, 0.112, 0.075), q.gem, trim, "oval")
		# A crown of gold leaves round it.
		for k in 5:
			var a := deg_to_rad(-72.0 + 36.0 * k)
			P.tress(b, turn * Vector3(sin(a) * 0.09, 0.27 + cos(a) * 0.1, 0.045), turn * Vector3(sin(a), cos(a), 0.12).normalized(), turn.z, 0.19 if k % 2 == 0 else 0.14, 0.085, trim, trim.lightened(0.2), 0.0, 0.0, {"rows": 3, "crease": 0.22})
	S._hilt(b, q, 14)
	# The cross guard: a gold bar with balls, wings of gold over swan's down.
	for side in [-1.0, 1.0]:
		var bar := Tailor.curve([Vector3(0, 0.215, 0), Vector3(side * 0.2, 0.2, 0), Vector3(side * 0.36, 0.215, 0), Vector3(side * 0.45, 0.29, 0)], 3)
		Tailor.horn(b, bar, [0.056, 0.052, 0.046, 0.04, 0.036, 0.034, 0.03, 0.026, 0.022, 0.018], [trim.darkened(0.12), trim, trim.lightened(0.16)], false, 7)
		Tailor.turn(b, bar[-1], Basis.IDENTITY, [Vector2(0.0, 0.046), Vector2(0.034, 0.03), Vector2(0.046, 0.0), Vector2(0.034, -0.03), Vector2(0.0, -0.046)], [trim.lightened(0.3), trim.lightened(0.16), trim, trim.darkened(0.1), trim.darkened(0.2)], 8)
		for layer in 2:
			var n := 5 if layer == 0 else 4
			for k in n:
				var u := float(k) / (n - 1)
				var a := deg_to_rad(lerpf(20.0, 98.0, u) if layer == 0 else lerpf(28.0, 92.0, u))
				var long: float = (0.6 - 0.22 * u) if layer == 0 else (0.34 - 0.08 * u)
				for face in [1.0, -1.0]:
					P.tress(b, Vector3(side * (0.09 + 0.08 * u), 0.27 - 0.03 * u, (0.01 + 0.018 * layer) * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), long, 0.15 - 0.02 * layer, q.snow if layer == 0 else q.gild, (q.snow as Color).lightened(0.2) if layer == 0 else (q.gild as Color).lightened(0.18), -0.3 * side * face, 0.05, {"rows": 3, "taper": 0.6, "crease": 0.2, "rim": trim if layer == 0 else null, "edge": 0.2})
	# The sun behind the blade: a gold ring, a crimson one in it, dark blades for its rays.
	var hub := Vector3(0, 0.74, 0)
	K.arc(b, hub, Basis.IDENTITY, 0.35, 0.046, 0.026, -180.0, 180.0, trim, 28)
	K.arc(b, hub, Basis.IDENTITY, 0.295, 0.03, 0.02, -180.0, 180.0, q.enamel, 26)
	for k in 9:
		var a := deg_to_rad(-120.0 + 30.0 * k)
		if absf(a) < 0.1:
			continue
		var long := 0.24 if k % 2 == 0 else 0.17
		P.blade(b, hub + Vector3(sin(a), cos(a), 0) * 0.365, Basis(Vector3.BACK, -a), [[0.0, -0.02, 0.02, 0.018], [long * 0.3, -0.042, 0.042, 0.024], [long, 0.0, 0.0, 0.0]], [[0.0, 1.0, night.lightened(0.12)], [0.55, 0.7, night], [0.55, 0.8, trim], [1.0, 0.0, trim.lightened(0.16)]])
	# Four blades of the host keep pace with the great one.
	for side in [-1.0, 1.0]:
		for k in 2:
			var long := 0.44 - 0.08 * k
			P.blade(b, Vector3(side * (0.375 - 0.03 * k), 1.36 + 0.46 * k, 0), Basis(Vector3.BACK, -side * 0.07), [[-long * 0.5, 0.0, 0.0, 0.0], [-long * 0.26, -0.05, 0.05, 0.026], [long * 0.2, -0.042, 0.042, 0.022], [long * 0.5, 0.0, 0.0, 0.0]], [[0.0, 1.0, night.lightened(0.16)], [0.55, 0.7, night], [0.55, 0.82, trim], [1.0, 0.0, trim.lightened(0.18)]])


static func _shield(b: Dictionary) -> void:
	var q := _dress()
	var trim: Color = q.trim
	var night: Color = q.night
	var white: Color = GearFinish.metal(Color("dfe2ea"))
	var at := Vector3(0, 0.02, 0.085)
	var line := K.outline([Vector2(0, 0.46), Vector2(0.2, 0.5), Vector2(0.42, 0.44), Vector2(0.51, 0.2), Vector2(0.43, -0.12), Vector2(0.24, -0.46), Vector2(0, -0.76)], 1)
	StarGearArt._part(b, MeshKit.box(), GearFinish.tag(q.dark, GearFinish.CLOTH), Vector3.ZERO, Vector3(0.3, 0.06, 0.06))
	var ground := P.on(at, Basis.IDENTITY, 1.4, 1.9)
	P.back(b, ground, line, trim, q.wine, W.LEATHER)
	# Gold rim, crimson enamel, a gold bead, the white field.
	P.board(b, ground, line, [[0.0, 0.0, trim.darkened(0.2)], [0.02, 0.054, trim], [0.044, 0.07, trim.lightened(0.18)], [0.07, 0.05, trim.darkened(0.1)], [0.07, 0.048, (q.enamel as Color).darkened(0.2)], [0.118, 0.056, q.enamel], [0.118, 0.06, trim], [0.134, 0.074, trim.lightened(0.16)], [0.15, 0.06, trim.darkened(0.06)], [0.15, 0.058, white.darkened(0.16)], [0.17, 0.062, white], [0.17, 0.11, white.lightened(0.1), 0.0]], Vector2(0, 0.02))
	# The cross of light: flared arms of gold, a seam of sun in each.
	var heart := Vector2(0, 0.03)
	for k in 4:
		var a := k * PI * 0.5
		var dir := Vector2(sin(a), cos(a))
		var side := Vector2(dir.y, -dir.x)
		var long: float = [0.31, 0.33, 0.52, 0.33][k]
		var arm := []
		for e in [[0.09, -0.036], [long * 0.66, -0.042], [long, -0.092], [long * 1.09, 0.0], [long, 0.092], [long * 0.66, 0.042], [0.09, 0.036]]:
			arm.append(heart + dir * float(e[0]) + side * float(e[1]))
		P.board(b, ground, arm, [[0.0, 0.07, trim.darkened(0.16)], [0.012, 0.104, trim.lightened(0.18)], [0.022, 0.1, trim], [0.022, 0.092, (q.enamel as Color).darkened(0.1)], [0.022, 0.1, q.enamel, 0.0]], heart + dir * long * 0.72)
		var seam := []
		for e in [[0.13, 0.0], [long * 0.62, -0.02], [long * 1.0, 0.0], [long * 0.62, 0.02]]:
			seam.append(heart + dir * float(e[0]) + side * float(e[1]))
		P.board(b, ground, seam, [[0.0, 0.108, LIGHT], [0.0, 0.112, LIGHT.lightened(0.5), 0.0]], heart + dir * long * 0.6, true)
	# A wreath of laurel round the ruby: two sprays that meet over it.
	for side in [-1.0, 1.0]:
		for k in 8:
			var a := deg_to_rad(168.0 - 21.0 * k)
			var out := Vector3(side * sin(a), cos(a), 0)
			var along := Vector3(-side * cos(a), sin(a), 0)
			for way in [-1.0, 1.0]:
				P._leaf(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(heart.x, heart.y, 0)), out * 0.192, (along + out * way * 0.62).normalized(), 0.1 - 0.003 * k, 0.108, trim.darkened(0.02), trim.lightened(0.2))
	_gem(b, ground, heart, Vector3(0.096, 0.096, 0.2), q.gem, trim, "oval")
	for side in [-1.0, 1.0]:
		_gem(b, ground, Vector2(side * 0.34, 0.34), Vector3(0.034, 0.04, 0.1), q.gem, trim, "drop")
	_gem(b, ground, Vector2(0, -0.62), Vector3(0.034, 0.05, 0.11), q.gem, trim, "drop")
	# The crown of dark blades round the rim, swan's feathers between them.
	for side in [-1.0, 1.0]:
		for k in 4:
			var a := deg_to_rad([38.0, 70.0, 101.0, 132.0][k])
			var foot: Vector2 = [Vector2(0.41, 0.42), Vector2(0.5, 0.25), Vector2(0.47, 0.0), Vector2(0.36, -0.26)][k]
			var long: float = [0.36, 0.36, 0.32, 0.27][k]
			P.blade(b, at + Vector3(side * foot.x * 0.97, foot.y * 0.97, -0.015), Basis(Vector3.BACK, -side * a), [[0.0, -0.032, 0.032, 0.022], [long * 0.36, -0.062, 0.062, 0.03], [long, 0.0, 0.0, 0.0]], [[0.0, 1.0, night.lightened(0.14)], [0.55, 0.7, night], [0.55, 0.82, trim], [1.0, 0.0, trim.lightened(0.18)]])
		for k in 3:
			var a := deg_to_rad([54.0, 86.0, 117.0][k])
			var foot: Vector2 = [Vector2(0.48, 0.34), Vector2(0.48, 0.12), Vector2(0.4, -0.14)][k]
			for face in [1.0, -1.0]:
				P.tress(b, at + Vector3(side * foot.x * 0.9, foot.y * 0.92, -0.022 + 0.004 * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), 0.3 - 0.02 * k, 0.17, q.snow, (q.snow as Color).lightened(0.2), -0.12 * side * face, 0.0, {"rows": 3, "rim": trim, "edge": 0.18, "taper": 0.65, "crease": 0.18})
	# The halo over its brow.
	var hub := at + Vector3(0, 0.38, -0.03)
	K.arc(b, hub, Basis.IDENTITY, 0.3, 0.04, 0.024, -86.0, 86.0, trim, 18)
	K.arc(b, hub, Basis.IDENTITY, 0.26, 0.022, 0.014, -86.0, 86.0, LIGHT, 18, false, true)


## A set stone on the board, its foot sunk no deeper than the plate (nothing shows behind).
static func _gem(b: Dictionary, ground: Callable, at: Vector2, size: Vector3, color: Color, metal: Color, shape: String) -> void:
	P.stone(b, func(v: Vector3) -> Vector3: return ground.call(v + Vector3(0, 0, 0.05)), at, size - Vector3(0, 0, 0.05), color, metal, shape)
