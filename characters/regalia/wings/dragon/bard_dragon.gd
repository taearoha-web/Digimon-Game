extends RefCounted
## The bard's Dragon God pair: a singing dragon's. The arm is a harp's neck that ends in a
## fiddle's scroll, jade horns along it; from it five gold strings with claws at their ends
## carry a rose membrane swept round like a treble clef, the clef itself and the notes of its
## song cut in gold upon it (dragon_rig.gd places and beats it).

const Couture := preload("res://characters/regalia/couture.gd")
const Web := preload("res://characters/regalia/wings/webbing.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const SIZE := 0.82
const GOLD := Color("f7c24a")
const LIGHT := Color("fff0b8")
const JADE := [Color("0c7a5c"), Color("22c08c"), Color("b8ffe0")]
const INK := Color("5a1048")
const CLOTH := [Color("7c1458"), Color("c42c84"), Color("f468b0"), Color("ffb6da")]
const NECK := [Vector3(0, 0, 0), Vector3(0.24, 0.42, -0.03), Vector3(0.5, 0.96, -0.05), Vector3(0.98, 1.34, -0.07), Vector3(1.52, 1.36, -0.08), Vector3(2.02, 1.24, -0.08)]
const SCROLL := Vector3(2.12, 1.58, -0.08)
## The strings: how far along the neck each hangs, and where its claw is.
const STRINGS := [[0.99, Vector3(2.8, 0.66, -0.08)], [0.84, Vector3(2.62, -0.14, -0.08)], [0.67, Vector3(2.06, -0.76, -0.06)], [0.5, Vector3(1.34, -1.04, -0.03)], [0.3, Vector3(0.62, -0.94, 0.0)]]
const SAG := 0.16
## A treble clef from the heart of its curl, one high.
const CLEF := [Vector2(0.02, 0.0), Vector2(0.11, -0.08), Vector2(0.04, -0.19), Vector2(-0.11, -0.14), Vector2(-0.12, 0.03), Vector2(0.04, 0.12), Vector2(0.23, 0.02), Vector2(0.22, -0.2), Vector2(0.02, -0.32), Vector2(-0.22, -0.24), Vector2(-0.31, 0.02), Vector2(-0.18, 0.27), Vector2(0.04, 0.5), Vector2(0.16, 0.74), Vector2(0.1, 0.96), Vector2(-0.01, 0.84), Vector2(-0.01, 0.58), Vector2(0.07, 0.08), Vector2(0.14, -0.42), Vector2(0.06, -0.64), Vector2(-0.08, -0.6)]


static func draw(b: Dictionary) -> void:
	var neck := Tailor.curve(NECK, 3)
	var bones := []
	for row: Array in STRINGS:
		bones.append(Web.bone(Web.along(neck, row[0]), row[1], 0.1))
	bones.append(Web.bone(Web.along(neck, 0.06), Vector3(0.12, -0.6, 0.02), 0.0))
	var tints := [CLOTH[0], CLOTH[1], CLOTH[2], CLOTH[3], GOLD.lightened(0.2), GOLD, INK, INK]
	for i in bones.size() - 1:
		Web.web(b, bones[i], bones[i + 1], [0.0, 0.34, 0.68, 0.91, 0.911, 0.975, 0.976, 1.015], tints, SAG, 0.08, 0.16)
		if i < 4:
			# A string of light between the claws.
			var line := []
			for u: float in [0.03, 0.35, 0.65, 0.91]:
				line.append(Web.on(bones[i], bones[i + 1], u, 0.5, SAG))
			Web.strip(b, line, 0.026, Color("a8fff0"), 0.012, true)
	for i in STRINGS.size():
		Web.spar(b, bones[i], 0.05, GOLD, LIGHT, 0.24, 0.35)
	_scroll(b, neck)
	# Jade scales over the shoulder, horns of jade up the neck.
	Web.fan(b, neck, 7, 0.52, 0.04, -52.0, -100.0, 0.62, 0.46, 0.3, [JADE[1], JADE[0], JADE[0]], GOLD, -0.09)
	Web.fan(b, neck, 6, 0.52, 0.06, -52.0, -100.0, 0.62, 0.46, 0.32, [JADE[1], JADE[0], JADE[0]], GOLD, 0.09, Vector3.BACK)
	for k in 5:
		var u := 0.24 + 0.15 * k
		var d := (Web.along(neck, u + 0.04) - Web.along(neck, u - 0.04)).normalized()
		var out := Vector3(-d.y, d.x, 0)
		# (Swept up the neck: leaning in, they lay across the hair from behind.)
		var long: float = [0.26, 0.38, 0.52, 0.52, 0.4][k]
		Web.tusk(b, Web.along(neck, u), (out * 0.5 + d * 0.85).normalized(), out + d * 0.3, long, 0.1, [GOLD, JADE[1], JADE[1], JADE[2]])
	# The clef over the strings, a note on each of the outer panels.
	for face: float in [-1.0, 1.0]:
		var line := []
		for q: Vector3 in Tailor.curve(CLEF.map(func(v: Vector2) -> Vector3: return Vector3(v.x, v.y, 0)), 3):
			line.append(Vector3(1.16, 0.22, -0.07 + face * 0.13) + q * 1.12)
		Web.strip(b, line, 0.115, INK, 0.0, false, false)
		Web.strip(b, line.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, face * 0.012)), 0.075, GOLD.lightened(0.1), 0.0, false, false)
		for i in 2:
			var at := Web.on(bones[i], bones[i + 1], 0.62, 0.5, SAG) + Vector3(0, 0, face * 0.06)
			Couture.note(b, at + Vector3(-0.04, -0.12, 0), Basis(Vector3.UP, PI if face < 0.0 else 0.0), 0.4 - 0.05 * i, LIGHT, i == 0)


## The harp's neck and the scroll it ends in, a jade heart in the curl.
static func _scroll(b: Dictionary, neck: Array) -> void:
	Web.arm(b, neck, 0.085, GOLD, [0.16, 0.42, 0.68], LIGHT)
	var curl := []
	var fat := []
	for k in 15:
		var u := k / 14.0
		var a := deg_to_rad(lerpf(-102.0, 370.0, u))
		curl.append(SCROLL + Vector3(cos(a), sin(a), 0) * lerpf(0.35, 0.13, u) + Vector3(0, 0, -0.03 * u))
		fat.append(lerpf(0.078, 0.05, u))
	Tailor.horn(b, curl, fat, [GOLD, GOLD.lightened(0.2), LIGHT], false, 7)
	Cuts.orb(b, SCROLL + Vector3(0, 0, -0.03), 0.11, JADE[1])


static func clasp(b: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var a := deg_to_rad(-52.0 - 24.0 * k)
			Cuts.quill(b, Vector3(side * 0.06, -0.06, -0.02 - 0.01 * k), Cuts.aim(Vector3(cos(a) * side, sin(a), 0), Web.REAR), 0.5, 0.2, [CLOTH[1], CLOTH[2]], GOLD, 0.0, 0.0, false, 4)
	Tailor.turn(b, Vector3(0, 0, -0.03), Basis(Vector3.RIGHT, -PI * 0.5), [Vector2(0.0, 0.08), Vector2(0.12, 0.06), Vector2(0.17, 0.0)], [LIGHT, GOLD, GOLD.darkened(0.15)], 12)
	Tailor.jewel(b, Vector3(0, 0, -0.1), Basis(Vector3.UP, PI), Vector3(0.17, 0.17, 0.06), JADE[1], LIGHT)
