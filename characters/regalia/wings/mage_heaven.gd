extends RefCounted
## The archmage's heavenly pair (★500, Star500WingArt places and beats it): a great wing of
## cut crystal. A gilt arm bears feathers of violet stone in four overlapping rows, the long
## ones deep at the quill and rose-lit at the tip, down to a ruff of pearl; crystals stand on
## its wrist and a constellation in gold is strung across the fan.

const Web := preload("res://characters/regalia/wings/webbing.gd")
const Shard := preload("res://characters/regalia/wings/shard.gd")
const ARM := [Vector3(0, 0, 0), Vector3(0.4, 0.42, -0.03), Vector3(0.88, 0.96, -0.05), Vector3(1.3, 1.24, -0.06)]
const WRIST := 0.68


static func _dir(a: float) -> Vector3:
	return Vector3(sin(a), cos(a), 0.0)


## [param p] Star500GearArt's palette, [param t] the class's own three colours.
static func draw(b: Dictionary, p: Dictionary, t: Array) -> void:
	var arm := Tailor.curve(ARM, 4)
	var violet: Color = t[0]
	var deep: Color = t[1]
	var rose: Color = t[2]
	var pearl := Color("f3e2ff")
	var lilac := violet.lightened(0.35)
	var stars := []
	# The long feathers, from the hand in to the elbow.
	for k in 10:
		var f := k / 9.0
		var a := lerpf(0.42, 2.72, pow(f, 0.94))
		var l := lerpf(1.62, 1.02, f) * (1.0 + 0.24 * sin(PI * minf(f * 1.25, 1.0)))
		var root := Web.along(arm, lerpf(1.0, 0.34, f)) + Vector3(0, 0, 0.02 + 0.014 * k)
		var c := violet if k % 2 == 0 else violet.lerp(deep, 0.42)
		Shard.draw(b, root, a, l, lerpf(0.42, 0.34, f), [deep, c, c.lerp(rose, 0.55)], p.gold, rose)
		if k < 9:
			stars.append(root + _dir(a) * l * [0.6, 0.82, 0.66][k % 3] + Vector3(0, 0, -0.1 - 0.014 * k))
	# The coverts: brighter stones over the quills, on both faces.
	for k in 8:
		var f := k / 7.0
		var a := lerpf(0.52, 2.8, f)
		var root := Web.along(arm, lerpf(0.98, 0.16, f)) + Vector3(0, 0, -0.055 + 0.004 * k)
		Shard.draw(b, root, a, lerpf(0.86, 0.56, f), 0.3, [violet.lerp(deep, 0.25), violet.lightened(0.12), lilac.lerp(rose, 0.4)], p.gold, rose, 0.02, [-1.0])
		Shard.draw(b, root + Vector3(0, 0, 0.2), a, lerpf(0.86, 0.56, f), 0.32, [violet.lerp(deep, 0.3), violet.lightened(0.12), lilac.lerp(rose, 0.4)], p.gold, rose, 0.02, [1.0])
	# A ruff of pearl stones along the arm.
	for k in 8:
		var f := k / 7.0
		var root := Web.along(arm, lerpf(0.94, 0.04, f)) + Vector3(0, 0, -0.1)
		Shard.draw(b, root, lerpf(0.66, 2.86, f), lerpf(0.46, 0.34, f), 0.22, [violet, lilac, pearl], p.metal, rose, 0.018, [-1.0])
	# Crystals standing on the wrist.
	for k in 3:
		var f := k / 2.0
		Shard.draw(b, Web.along(arm, lerpf(0.98, 0.62, f)) + Vector3(0, 0, -0.03 + 0.03 * k), lerpf(0.12, -0.42, f), [0.72, 0.54, 0.36][k], [0.24, 0.2, 0.17][k], [violet, violet.lightened(0.25), rose.lerp(pearl, 0.5)], p.gold, rose, 0.02)
	# The gilt arm rides over the quills, seen from behind.
	var bone := arm.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0.02, -0.13))
	Web.arm(b, bone, 0.048, p.metal, [0.28, 0.46, 0.88], p.gold)
	Web.strip(b, bone, 0.03, p.gold, 0.056, true, false)
	# The constellation across the fan.
	Web.strip(b, stars, 0.016, Color("fff3c4"), 0.0, true, false)
	for k in stars.size():
		SetGearArt._spark(b, stars[k] + Vector3(0, 0, -0.012), 0.13 if k % 2 == 0 else 0.085, Color("fffbe6"))
	# The compass star, the set's jade and the class's sigil at the wrist.
	var wrist := Web.along(arm, WRIST) + Vector3(0, 0.02, -0.19)
	var rays: Array[Vector2] = []
	for k in 16:
		var a := TAU * k / 16.0
		rays.append(Vector2(sin(a), cos(a)) * (0.12 if k % 2 == 1 else (0.34 if k % 4 == 0 else 0.22)))
	StarGearArt._shape(b, rays, wrist, 0.05, p.metal)
	StarGearArt._ring_at(b, wrist + Vector3(0, 0, -0.02), 0.13, 0.03, p.gold)
	StarGearArt._part(b, MeshKit.sphere_low(), p.jade, wrist + Vector3(0, 0, -0.03), Vector3(0.12, 0.12, 0.08), Vector3.ZERO, true)
	SetGearArt._sigil(b, p, "mage", wrist + Vector3(0, 0, -0.09), 0.09)
