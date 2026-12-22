extends RefCounted
## The priest's Dragon God pair: a dawn dragon's. The hand is a rose window: four gold claws
## leaded with panes of stained glass that burn from the sun at the wrist to the blue of the
## morning, ivory feathers breaking out past the hem; the horned gold arm is covered in
## scale-feathers of white and gold (dragon_rig.gd places and beats it).

const Couture := preload("res://characters/regalia/couture.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const Web := preload("res://characters/regalia/wings/webbing.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const SIZE := 0.81
const TILT := 3.0
const GOLD := Color("f4bc48")
const LIGHT := Color("fff0b8")
const INK := Color("274a9e")
const PLUME := [Color("b9c8e8"), Color("fffaf0"), Color("ffffff")]
const DAWN := [Color("d9a648"), Color("fff2cc"), Color("ffffff")]
## The panes from the sun out: two a ring, the hem's last.
const PANES := [[Color("ffd65a"), Color("ffb648")], [Color("ff8e6a"), Color("ffa87a")], [Color("4fb2f4"), Color("7ccdfb")], [Color("2f6fdc"), Color("3f86ea")]]
const RINGS := [0.1, 0.34, 0.57, 0.77, 0.93]
const WRIST := Vector3(0.86, 1.04, -0.06)
const TIPS := [Vector3(1.4, 2.16, -0.1), Vector3(2.24, 1.78, -0.12), Vector3(2.66, 0.88, -0.1), Vector3(2.32, -0.08, -0.04)]
const SAG := 0.17


static func draw(b: Dictionary) -> void:
	var arm := Tailor.curve([Vector3.ZERO, Vector3(0.36, 0.34, -0.03), Vector3(0.6, 0.72, -0.05), WRIST], 3)
	var bones := []
	for tip: Vector3 in TIPS:
		bones.append(Web.bone(WRIST, tip, 0.07))
	for i in 3:
		_window(b, bones[i], bones[i + 1], i)
	for i in 4:
		Web.spar(b, bones[i], 0.062, GOLD, LIGHT, 0.32 if i == 0 else 0.25, 0.5 if i > 1 else 0.3)
	# Long feathers from the last claw in to the hip, two rows, and scales up the arm.
	Web.fan(b, arm, 9, 0.98, 0.1, -32.0, -96.0, 1.5, 1.0, 0.36, [PLUME[0], PLUME[1], Color("ffe2a0")], GOLD, 0.02, Web.REAR, 0.04, 5, 0.06)
	Web.fan(b, arm, 8, 0.97, 0.08, -26.0, -98.0, 0.92, 0.64, 0.33, PLUME, GOLD, -0.05, Web.REAR, 0.0)
	Web.fan(b, arm, 8, 0.93, 0.05, -14.0, -100.0, 0.52, 0.42, 0.3, DAWN, INK, -0.1, Web.REAR, 0.0)
	Web.fan(b, arm, 7, 0.96, 0.1, -22.0, -98.0, 0.9, 0.66, 0.38, PLUME, GOLD, 0.075, Vector3.BACK, 0.0)
	Web.arm(b, arm, 0.095, GOLD, [0.2, 0.44, 0.68], LIGHT)
	# Horns along the arm, the thumb's the greatest.
	for k in 4:
		var u := 0.2 + 0.19 * k
		Web.tusk(b, Web.along(arm, u) + Vector3(0, 0, -0.02), Vector3(-0.8, 0.6, 0), Vector3(0.35, 0.94, 0), 0.3 + 0.045 * k, 0.062, [GOLD, LIGHT, Color.WHITE])
	Web.tusk(b, WRIST, Vector3(-0.3, 0.95, 0), Vector3(1.0, 0.25, 0), 0.68, 0.085, [GOLD, LIGHT, Color.WHITE])
	sun(b, WRIST + Vector3(0, 0, -0.04), 0.23)


## One leaded window between two claws, feathers behind its hem.
static func _window(b: Dictionary, one: Array, two: Array, i: int) -> void:
	for k in 2:
		var mid := Web.on(one, two, 0.72, 0.28 + 0.44 * k, SAG) + Vector3(0, 0, 0.05)
		var way := (mid - WRIST).normalized()
		var long := WRIST.distance_to(Web.on(one, two, 1.0, 0.28 + 0.44 * k, SAG)) * (0.43 if k != i % 2 else 0.38)
		Cuts.quill(b, mid, Cuts.aim(way, Web.REAR), long, 0.36, [PLUME[1], Color("fff0cc"), Color("ffc65a")], GOLD, 0.0, 0.0, false, 4)
	for r in RINGS.size() - 1:
		for h in 2:
			var tint: Color = PANES[r][(h + i) % 2]
			Web.web(b, one, two, [RINGS[r], lerpf(RINGS[r], RINGS[r + 1], 0.5), RINGS[r + 1]], [tint.lightened(0.22), tint.lightened(0.08), tint.darkened(0.06)], SAG, 0.08, 0.1, h * 0.5, 0.5 + h * 0.5, 0.0, true, 2)
	# The hem, bound in gold and inked, then the leads.
	Web.web(b, one, two, [0.925, 0.985, 0.986, 1.02], [GOLD.lightened(0.2), GOLD, INK, INK], SAG, 0.08, 0.0)
	for r in range(1, RINGS.size() - 1):
		var arc := []
		for t in 5:
			arc.append(Web.on(one, two, RINGS[r], t / 4.0, SAG))
		Web.strip(b, arc, 0.036, GOLD)
	var stem := []
	for u: float in [0.12, 0.4, 0.7, 0.95]:
		stem.append(Web.on(one, two, u, 0.5, SAG))
	Web.strip(b, stem, 0.036, GOLD)


## A sun of gold rays round a rose of light, seen from both faces.
static func sun(b: Dictionary, at: Vector3, r: float) -> void:
	Weaver.star(b, at, Basis.IDENTITY, r * 1.85, 12, GOLD, false, 0.6, 0.16)
	for face: float in [-1.0, 1.0]:
		var lie := Basis(Vector3.RIGHT, face * PI * 0.5)
		Tailor.turn(b, at, lie, [Vector2(r * 0.96, 0.1), Vector2(r * 1.06, 0.07), Vector2(r * 1.06, 0.0)], [LIGHT, GOLD, GOLD.darkened(0.15)], 14)
		Tailor.turn(b, at, lie, [Vector2(0.0, 0.17), Vector2(r * 0.5, 0.15), Vector2(r * 0.96, 0.1)], [Color.WHITE, Color("fff0a0"), Color("ffb338")], 14, true)


static func clasp(b: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for k in 2:
			var a := deg_to_rad(-52.0 - 24.0 * k)
			Cuts.quill(b, Vector3(side * 0.06, -0.06, -0.02 - 0.01 * k), Cuts.aim(Vector3(cos(a) * side, sin(a), 0), Web.REAR), 0.52, 0.2, PLUME, GOLD, 0.0, 0.0, false, 4)
	sun(b, Vector3(0, 0, -0.03), 0.16)
	Couture.cross(b, Vector3(0, -0.36, -0.07), Basis(Vector3.UP, PI), 0.13, GOLD, Color("4fb2f4"), 1.7)
