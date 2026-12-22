extends RefCounted
## The priest's heavenly pair (★500, Star500WingArt places and beats it): the seraph's six
## wings in full. The great pair is snow falling to the light of the class, three rows deep;
## a pair of dawn gold stands up behind it and another sweeps down to the hem of the robe,
## every one from a gold bough with a rose of jade glass at its joint.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Web := preload("res://characters/regalia/wings/webbing.gd")
const SNOW := [Color("c6d2ec"), Color("ffffff"), Color("ffffff")]
const DAWN := [Color("ffe9b0"), Color("fff6dc"), Color("ffcf62")]


## [param p] Star500GearArt's palette, [param t] the class's own three colours.
static func draw(b: Dictionary, p: Dictionary, t: Array) -> void:
	var elbow := Vector3(0.44, 0.4, -0.03)
	var wrist := Vector3(0.92, 0.88, -0.05)
	var arm := Tailor.curve([Vector3.ZERO, elbow, wrist, Vector3(1.2, 1.04, -0.06)], 3)
	var up := Tailor.curve([Vector3(0.04, 0.1, 0.06), Vector3(0.16, 0.5, 0.07), Vector3(0.5, 0.86, 0.07)], 3)
	var low := Tailor.curve([Vector3(0.04, -0.06, 0.06), Vector3(0.26, -0.3, 0.07), Vector3(0.62, -0.5, 0.07)], 3)
	# The raised and the lowered pair, behind.
	Web.fan(b, up, 6, 0.8, 1.0, 104.0, 46.0, 1.04, 1.14, 0.3, DAWN, p.metal, 0.03, Web.REAR, 0.03, 4)
	Web.fan(b, up, 5, 0.8, 1.0, 100.0, 52.0, 0.66, 0.72, 0.28, SNOW, p.metal, -0.03, Web.REAR, 0.0, 3)
	Web.fan(b, low, 8, 1.0, 0.1, -22.0, -84.0, 1.32, 0.82, 0.33, DAWN, p.metal, 0.05, Web.REAR, 0.03, 4)
	Web.fan(b, low, 6, 1.0, 0.15, -26.0, -80.0, 0.8, 0.5, 0.28, SNOW, p.metal, -0.01, Web.REAR, 0.0, 3)
	for line: Array in [up, low]:
		Tailor.horn(b, line, [0.04, 0.045, 0.045, 0.045, 0.04, 0.03, 0.02], [p.metal, p.gold], false, 6)
		_rose(b, Web.along(line, 0.86) + Vector3(0, 0, -0.06), 0.1, p, t)
	# The great pair: long feathers tipped in light, two rows of coverts, both faces.
	var light: Color = (t[2] as Color).lerp(Color("5ab8f0"), 0.35)
	Web.fan(b, arm, 13, 1.0, 0.12, 42.0, -64.0, 1.5, 0.92, 0.35, [SNOW[0], SNOW[1], light], p.metal, 0.0, Web.REAR, 0.04, 5, 0.08)
	Web.fan(b, arm, 10, 0.98, 0.1, 38.0, -72.0, 0.96, 0.64, 0.32, [SNOW[1], SNOW[1], (p.jade as Color).lightened(0.45)], p.metal, -0.06)
	Web.fan(b, arm, 9, 0.96, 0.06, 32.0, -80.0, 0.56, 0.42, 0.27, DAWN, p.metal, -0.12, Web.REAR, 0.0, 3)
	Web.fan(b, arm, 9, 0.98, 0.1, 38.0, -72.0, 0.96, 0.64, 0.34, [SNOW[1], SNOW[1], light], p.metal, 0.05, Vector3.BACK, 0.0, 3)
	Web.arm(b, arm, 0.07, p.metal, [0.3, 0.52], p.gold)
	_rose(b, wrist + Vector3(0, 0, -0.1), 0.21, p, t)


## A rose of jade and light in a sun of gold.
static func _rose(b: Dictionary, at: Vector3, r: float, p: Dictionary, t: Array) -> void:
	Weaver.star(b, at, Basis.IDENTITY, r * 1.6, 12, p.metal, false, 0.62, 0.18)
	for face: float in [-1.0, 1.0]:
		var lie := Basis(Vector3.RIGHT, face * PI * 0.5)
		Tailor.turn(b, at, lie, [Vector2(r * 0.94, r * 0.42), Vector2(r * 1.08, r * 0.3), Vector2(r * 1.08, 0.0)], [p.gold, p.metal, (p.metal as Color).darkened(0.15)], 12)
		Tailor.turn(b, at, lie, [Vector2(r * 0.42, r * 0.6), Vector2(r * 0.94, r * 0.42)], [(p.jade as Color).lightened(0.35), p.jade], 12, true)
		Tailor.turn(b, at, lie, [Vector2(0.0, r * 0.82), Vector2(r * 0.42, r * 0.6)], [Color.WHITE, t[2]], 8, true)
