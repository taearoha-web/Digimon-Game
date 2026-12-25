extends RefCounted
## The shaman's heavenly pair (★500, Star500WingArt places and beats it): the moon fox's
## wings. A great silver crescent is their bone, nine tails of teal spirit silk stream out
## and up from it, white at the tip like a fox's, under two rows of moon feathers and a ruff
## of white fur.

const Web := preload("res://characters/regalia/wings/webbing.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const BOW := [Vector3(0, 0, 0), Vector3(0.32, 0.5, -0.03), Vector3(0.84, 1.06, -0.05), Vector3(1.62, 1.34, -0.06)]


static func _dir(a: float) -> Vector3:
	return Vector3(sin(a), cos(a), 0.0)


## [param p] Star500GearArt's palette, [param t] the class's own three colours.
static func draw(b: Dictionary, p: Dictionary, t: Array) -> void:
	var bow := Tailor.curve(BOW, 5)
	var silver: Color = t[0]
	var teal: Color = t[1]
	var ice: Color = t[2]
	# Nine tails, the long ones streaming from the hand, the last sweeping down.
	for k in 9:
		var f := k / 8.0
		var a := lerpf(0.72, 2.86, pow(f, 0.92))
		var l := lerpf(1.6, 1.12, f) * (1.0 + 0.2 * sin(PI * minf(f * 1.3, 1.0)))
		var root := Web.along(bow, lerpf(0.86, 0.2, f)) + Vector3(0, 0, 0.02 + 0.016 * k)
		_tail(b, root, a, l, lerpf(0.58, 0.44, f), lerpf(-0.26, -0.34, f), teal.darkened(0.12) if k % 2 == 0 else teal.lerp(p.jade, 0.45), ice, p.metal)
		# A wisp of moonlight between two tails.
		if k < 8:
			_tail(b, root + Vector3(0, 0, -0.012), a + 0.13, l * 0.94, 0.11, lerpf(-0.26, -0.34, f), ice, Color.WHITE, null, true)
	# Two rows of moon feathers over the roots, one on the front.
	var mint: Color = (p.jade as Color).lerp(ice, 0.5)
	Web.fan(b, bow, 8, 0.9, 0.12, 36.0, -78.0, 0.9, 0.58, 0.34, [teal, p.jade, mint.lightened(0.45)], p.metal, -0.05, Web.REAR, -0.08, 4)
	Web.fan(b, bow, 8, 0.9, 0.12, 36.0, -78.0, 0.9, 0.58, 0.36, [teal, p.jade, mint.lightened(0.45)], p.metal, 0.2, Vector3.BACK, 0.08, 3)
	Web.fan(b, bow, 8, 0.86, 0.06, 26.0, -86.0, 0.5, 0.36, 0.27, [silver, Color.WHITE, Color.WHITE], p.metal, -0.1, Web.REAR, -0.04, 3)
	# The crescent: broad at its waist, drawn out to a horn past the hand; a rim of gold, a
	# body of silver, a line of jade with the moon's phases along it.
	var n := bow.size()
	var line := bow.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, -0.12))
	for layer: Array in [[1.0, 0.04, 0.05, [p.metal], [p.metal]], [0.7, 0.012, 0.075, [Color.WHITE], [silver]]]:
		var out := []
		var inn := []
		for i in n:
			var u := float(i) / (n - 1)
			out.append((float(layer[1]) + 0.17 * float(layer[0]) * sin(PI * pow(u, 0.9))) if i < n - 1 else 0.0)
			inn.append((float(layer[1]) + 0.045 * float(layer[0]) * sin(PI * u)) if i < n - 1 else 0.0)
		Cuts.blade(b, line, out, inn, layer[2], layer[3], layer[4])
	for k in 5:
		var u := 0.24 + 0.13 * k
		var r := 0.05 - 0.009 * absf(k - 2.0)
		var at := Web.along(line, u)
		var d := (Web.along(line, u + 0.03) - Web.along(line, u - 0.03)).normalized()
		if k != 3:
			Star500WingArt._oval(b, at + Vector3(-d.y, d.x, 0) * 0.045 + Vector3(0, 0, -0.07), r, r, p.jade if k % 2 == 0 else ice, true)
	# A ruff of the fox's white fur where the wing leaves the back.
	for k in 5:
		var f := k / 4.0
		Cuts.quill(b, Web.along(line, lerpf(0.26, 0.02, f)) + Vector3(0, -0.02, -0.03), Cuts.aim(_dir(lerpf(1.5, 2.9, f)), Web.REAR), 0.36, 0.2, [Color.WHITE, silver], null, 0.0, -0.05, false, 3)
	# The jade moon with the class's sigil at the wrist.
	var wrist := Web.along(line, 0.62) + Vector3(-0.02, 0.0, -0.1)
	Weaver.moon(b, wrist, Basis(Vector3.BACK, -0.7), 0.27, 0.42, p.metal, false, 110.0, 0.14, p.gold, 12)
	StarGearArt._part(b, MeshKit.sphere_low(), p.jade, wrist + Vector3(0, 0, -0.02), Vector3(0.14, 0.14, 0.09), Vector3.ZERO, true)
	SetGearArt._sigil(b, p, "summoner", wrist + Vector3(0, 0, -0.09), 0.09)


## A fox's tail of silk: slim at the root, full past its middle, curling to a point; dark in
## [param dark] to a jagged edge, then white by way of [param ice].
static func _tail(b: Dictionary, root: Vector3, a: float, l: float, w: float, curl: float, dark: Color, ice: Color, rim: Variant, glow := false) -> void:
	const WIDE := [0.22, 0.5, 0.82, 1.0, 0.94, 0.6, 0.0]
	const DOWN := [0.0, 0.2, 0.42, 0.62, 0.78, 0.92, 1.0]
	var d := _dir(a)
	var side := Vector3(d.y, -d.x, 0)
	var across: Array = [-1.0, -0.86, -0.4, 0.0, 0.4, 0.86, 1.0] if rim is Color else [-1.0, 0.0, 1.0]
	var pts := []
	var cols := []
	for i in 7:
		var u: float = DOWN[i]
		var mid := root + d * l * u + side * curl * l * u * u
		var along := (d + side * curl * 2.0 * u).normalized()
		var over := Vector3(along.y, -along.x, 0) * w * 0.5 * float(WIDE[i])
		var line := []
		var tint := []
		for j in across.size():
			var x: float = across[j]
			line.append(mid + over * x + along * 0.1 * w * (1.0 - absf(x)) * float(j % 2) + Vector3(0, 0, -w * 0.12 * (1.0 - x * x) * sin(PI * minf(u + 0.12, 1.0))))
			if rim is Color:
				var white := 4 if j % 2 == 0 else 3
				var fill := dark.lerp(ice, 0.55 * u) if i < white else ice.lerp(Color.WHITE, 0.55 + 0.45 * u)
				tint.append(rim if j == 0 or j == across.size() - 1 else fill.lightened(0.12 if j == 3 else 0.0))
			else:
				tint.append(dark.lerp(ice, u))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, root + d * l * 0.5 + Vector3(0, 0, 4.0), glow)
