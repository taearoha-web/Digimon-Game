extends RefCounted
## The defender's ★500 pair (Star500WingArt), the bastion of heaven: tall pearl shields for
## feathers, gold-rimmed round sky-blue fields, fanned from a castle wall: white towers under
## blue spires stand along the arm, the keep at the wrist highest of all, and beams of light
## shine between the shields. Drawn into StarGearArt's builder: x out, y up, the rear -z.

const K := preload("res://characters/regalia/heavy_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f6c04a")
const PALE := Color("fff2bc")
const PEARL := Color("fbfaff")
const SKY := Color("58a4f2")
const ROYAL := Color("2450b4")
const JADE := Color("2fd0a0")
const LIGHT := Color("bff0ff")
const ELBOW := Vector3(0.46, 0.3, -0.02)
const WRIST := Vector3(0.98, 0.72, -0.04)


static func arm(u: float) -> Vector3:
	return Vector3.ZERO.lerp(ELBOW, u * 2.0) if u < 0.5 else ELBOW.lerp(WRIST, u * 2.0 - 1.0)


## A long shield from [param at] toward [param deg] (0 up, 90 out), drawn on [param faces]
## (-1 the rear, 1 the front): a gold rim, a border of [param edge], a creased field, a
## jewel of light.
static func shield(b: Dictionary, at: Vector3, deg: float, long: float, wide: float, field: Array, edge: Color, gem: Variant, faces := [-1.0, 1.0]) -> void:
	const DOWN := [0.0, 0.1, 0.52, 0.8, 1.0]
	const WIDE := [0.5, 0.84, 1.0, 0.8, 0.0]
	var turn := Basis(Vector3.BACK, -deg_to_rad(deg))
	for face: float in faces:
		var pts := []
		var cols := []
		for r in DOWN.size():
			var v: float = DOWN[r]
			var half: float = float(WIDE[r]) * wide * 0.5
			var rim := maxf(0.0, half - wide * 0.085)
			var bed := maxf(0.0, half - wide * 0.2)
			var y := long * v
			var y1 := y - (long * 0.055 if v == 1.0 else 0.0)
			var y2 := y - (long * 0.14 if v == 1.0 else 0.0)
			var tone := Tailor.shade(field, v)
			var row := []
			for q: Vector3 in [Vector3(-half, y, 0), Vector3(-rim, y1, 0.03), Vector3(-rim, y1, 0.03), Vector3(-bed, y2, 0.03), Vector3(-bed, y2, 0.03), Vector3(0, y2, 0.075), Vector3(bed, y2, 0.03), Vector3(bed, y2, 0.03), Vector3(rim, y1, 0.03), Vector3(rim, y1, 0.03), Vector3(half, y, 0)]:
				row.append(at + turn * Vector3(q.x, q.y, q.z * face))
			pts.append(row)
			cols.append([GOLD, PALE, edge, edge, tone.lightened(0.14), tone, tone.darkened(0.16), edge.darkened(0.08), edge.darkened(0.08), GOLD, GOLD.darkened(0.15)])
		K.grid(b, pts, cols, Vector3(0, 0, face))
		if gem is Color:
			Weaver.star(b, at + turn * Vector3(0, long * 0.6, 0.07 * face), turn, wide * 0.17, 4, gem, true, 0.42, 0.3, 1.0, 1.0)


## A round tower standing at [param at] toward [param deg]: a pearl drum, a gold parapet of
## merlons and a blue spire with a light at its point.
static func tower(b: Dictionary, at: Vector3, deg: float, tall: float, r: float) -> void:
	var up := Basis(Vector3.BACK, -deg_to_rad(deg))
	Tailor.turn(b, at, up, [Vector2(r * 0.82, tall * 0.56), Vector2(r * 0.8, 0.0)], [PEARL, Color("c4d4f2")], 8)
	Tailor.turn(b, at, up, [Vector2(r * 1.2, tall * 0.62), Vector2(r * 1.24, tall * 0.55), Vector2(r * 0.82, tall * 0.48)], [PALE, GOLD, GOLD.darkened(0.2)], 8)
	for k in 6:
		var a := TAU * k / 6.0
		Tailor.panel(b, at + up * Vector3(sin(a) * r * 1.1, tall * 0.72, cos(a) * r * 1.1), up * Basis(Vector3.UP, a), tall * 0.12, r * 0.7, [PALE, GOLD], null, "straight", 0.0, 0.0, 0.0, 0.0, 0.0, false, 1)
	Tailor.turn(b, at, up, [Vector2(0.0, tall), Vector2(r * 0.42, tall * 0.8), Vector2(r * 1.02, tall * 0.6)], [SKY.lightened(0.3), SKY, ROYAL], 8)
	Weaver.star(b, at + up * Vector3(0, tall * 1.03, 0), up, r * 0.5, 4, PALE, true, 0.4, 0.35, 1.0, 1.7)


static func draw(b: Dictionary) -> void:
	var n := 7
	var turn_at := func(u: float) -> float: return lerpf(24.0, 176.0, pow(u, 0.92))
	var root_at := func(u: float) -> Vector3: return arm(lerpf(1.0, 0.24, smoothstep(0.3, 1.0, u)))
	var long_at := func(u: float) -> float: return 1.12 + 0.42 * exp(-pow((u - 0.24) / 0.3, 2.0))
	for k in n:
		var u := float(k) / (n - 1)
		shield(b, root_at.call(u) + Vector3(0, 0, 0.05 + 0.014 * k), turn_at.call(u), long_at.call(u), 0.45, [ROYAL, SKY, Color("a8d8ff")], PEARL, LIGHT)
	for k in n - 1:
		# Beams of light between the great shields.
		var u := (k + 0.5) / (n - 1)
		var a := deg_to_rad(turn_at.call(u))
		for face: float in [-1.0, 1.0]:
			K.tuft(b, root_at.call(u) + Vector3(0, 0, 0.1), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), float(long_at.call(u)) * 0.94, 0.28, Color("ffe08a"), Color("fffbe0"), 0.0, 0.0, true, 3)
	for k in 6:
		var u := k / 5.0
		for z: float in [-0.07, 0.2]:
			shield(b, root_at.call(u) + Vector3(0, 0, z + 0.008 * k), lerpf(42.0, 178.0, u), 0.86 - 0.14 * u, 0.36, [PEARL, Color("dbe8ff"), SKY], GOLD, JADE if z < 0.0 else null, [signf(z)])
	# The wall: the arm in pearl and gold, its towers rising from the shoulder to the keep.
	Tailor.horn(b, [arm(0.0) + REAR * 0.12, arm(0.5) + REAR * 0.12, arm(1.0) + REAR * 0.12], [0.1, 0.11, 0.12], [PEARL.darkened(0.06), PEARL], false, 8)
	for u: float in [0.12, 0.46, 0.8]:
		var at := arm(u) + REAR * 0.12
		var way := (arm(u + 0.02) - arm(u - 0.02)).normalized() * 0.05
		Tailor.horn(b, [at - way, at - way * 0.7, at + way * 0.7, at + way], [0.1, 0.15, 0.15, 0.1], [GOLD.darkened(0.12), PALE, GOLD], false, 8)
	tower(b, arm(0.3) + REAR * 0.12, -24.0, 0.56, 0.085)
	tower(b, arm(0.64) + REAR * 0.12, -14.0, 0.78, 0.1)
	tower(b, arm(1.0) + REAR * 0.12, -2.0, 1.22, 0.14)
	var turn := Basis(Vector3.UP, PI)
	for face: Basis in [turn, Basis.IDENTITY]:
		var at := WRIST + face.z * 0.2 + REAR * 0.04
		K.boss(b, at, face, 0.23, 0.05, GOLD, 14)
		K.boss(b, at + face.z * 0.03, face, 0.17, 0.05, ROYAL, 14)
		Weaver.star(b, at + face.z * 0.09, face, 0.1, 8, JADE.lightened(0.25), true, 0.38, 0.2, 1.6)
