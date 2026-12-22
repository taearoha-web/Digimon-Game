extends RefCounted
## The defender's wings, the eternal galaxy: overlapping kite shields for feathers, night
## blue running to starlit violet, gold-rimmed, a star set in each. ★100: a third course,
## a ringed star at the wrist with small shields in orbit, and light between the
## plates.
const K := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const GOLD := Color("f6c04a")
const NIGHT := Color("16205e")
const BLUE := Color("3558d0")
const VIOLET := Color("8a5cf0")
const LIGHT := Color("9fe6ff")


static func arm(u: float) -> Vector3:
	var pts := [Vector3.ZERO, Vector3(0.42, 0.34, -0.03), Vector3(0.84, 0.9, -0.06), Vector3(1.2, 1.34, -0.08)]
	var at := clampf(u, 0.0, 1.0) * 3.0
	var i := mini(int(at), 2)
	return (pts[i] as Vector3).lerp(pts[i + 1], at - i)


## One shield-feather hanging from [param at] toward [param deg] (0 up, 90 out), a crease
## down it, a rim of gold and a star near its foot; the same from both sides.
static func plate(b: Dictionary, at: Vector3, deg: float, long: float, wide: float, ramp: Array, rim: Color, gem: Variant, star_at := 0.72) -> void:
	var turn := Basis(Vector3.BACK, -deg_to_rad(deg))
	var cut := [[0.0, 0.26], [0.16, 0.42], [0.5, 0.86], [0.7, 1.0], [0.84, 0.74], [1.0, 0.0]]
	for face in [1.0, -1.0]:
		var pts := []
		var cols := []
		for c in cut:
			var u: float = c[0]
			var half: float = float(c[1]) * wide
			var inner := maxf(0.0, half - 0.032) if u < 1.0 else 0.0
			var tone := Tailor.shade(ramp, u)
			var y := long * u
			var yi := y if u < 1.0 else y - 0.05
			pts.append([at + turn * Vector3(-half, y, 0), at + turn * Vector3(-inner, yi, 0.016 * face), at + turn * Vector3(-inner, yi, 0.016 * face), at + turn * Vector3(0, yi, 0.05 * face), at + turn * Vector3(inner, yi, 0.016 * face), at + turn * Vector3(inner, yi, 0.016 * face), at + turn * Vector3(half, y, 0)])
			cols.append([rim, rim.lightened(0.15), tone.lightened(0.1), tone, tone.darkened(0.18), rim.darkened(0.05), rim.darkened(0.15)])
		K.grid(b, pts, cols, Vector3(0, 0, face))
		if gem is Color:
			var spot := at + turn * Vector3(0, long * star_at, 0.05 * face)
			for k in 4:
				var d := turn * Vector3(sin(TAU * k / 4.0), cos(TAU * k / 4.0), 0)
				K.tuft(b, spot, d, Vector3(0, 0, face), wide * (0.95 if k % 2 == 0 else 0.6), wide * 0.3, gem, (gem as Color).lightened(0.5), 0.0, 0.0, true, 1)


static func draw(b: Dictionary, star: bool) -> void:
	var rim := GOLD
	var far := [NIGHT, BLUE, VIOLET if star else Color("7fa8ff")]
	var n := 7 if not star else 8
	for k in n:
		var u := float(k) / (n - 1)
		var root := arm(lerpf(1.0, 0.3, u)) + Vector3(0, 0, -0.02 * k)
		var long := (1.36 if not star else 1.62) * (0.78 + 0.3 * sin(PI * (0.24 + 0.56 * u)))
		plate(b, root, lerpf(20.0 if star else 28.0, 172.0, pow(u, 0.94)), long, 0.215 if not star else 0.22, far, rim, LIGHT)
	if star:
		for k in n - 1:
			# Starlight between the great plates.
			var u := (k + 0.5) / (n - 1)
			var a := deg_to_rad(lerpf(20.0, 172.0, pow(u, 0.94)))
			var dir := Vector3(sin(a), cos(a), 0)
			for face in [1.0, -1.0]:
				K.tuft(b, arm(lerpf(1.0, 0.3, u)) + dir * 0.7 + Vector3(0, 0, -0.09), dir, Vector3(0, 0, face), 1.02 * (0.8 + 0.28 * sin(PI * (0.24 + 0.56 * u))), 0.13, Color("d48aff"), LIGHT.lightened(0.4), 0.0, 0.0, true, 2)
	# The coverts, pale steel; from the star on a violet course between.
	var rows := [[5, 0.74, 0.17, [BLUE.darkened(0.2), Color("dfe9fa")], 0.07]] if not star else [[7, 1.0, 0.17, [Color("4a2fa8"), Color("b48cff")], 0.055], [6, 0.62, 0.165, [Color("6f8fe0"), Color("f2f6ff")], 0.11]]
	for r in rows:
		var m: int = r[0]
		for k in m:
			var u := float(k) / (m - 1)
			plate(b, arm(lerpf(0.98, 0.3, u)) + Vector3(0, 0, float(r[4]) - 0.012 * k), lerpf(40.0, 174.0, u), float(r[1]) * (1.0 - 0.2 * absf(u - 0.4)), r[2], r[3], rim, null)
			plate(b, arm(lerpf(0.98, 0.3, u)) + Vector3(0, 0, -float(r[4]) - 0.13 + 0.004 * k), lerpf(40.0, 174.0, u), float(r[1]) * (1.0 - 0.2 * absf(u - 0.4)), r[2], r[3], rim, null)
	var line := []
	var radii := []
	for k in 9:
		line.append(arm(k / 8.0) + Vector3(0, 0, -0.03))
		radii.append(lerpf(0.1, 0.055, k / 8.0))
	line.append(arm(1.0) + Vector3(0.12, 0.24, -0.03))
	radii.append(0.002)
	Tailor.horn(b, line, radii, [GOLD.darkened(0.15), GOLD, GOLD.lightened(0.3)], false, 7)
	var wrist := arm(0.68)
	var s := 0.26 if not star else 0.3
	var face_line := K.outline([Vector2(0, 1.0), Vector2(0.3, 0.78), Vector2(0.86, 0.9), Vector2(0.8, 0.0), Vector2(0.5, -0.62), Vector2(0, -1.05)], 1)
	for i in face_line.size():
		face_line[i] *= s
	for turn: Basis in [Basis.IDENTITY, Basis(Vector3.UP, PI)]:
		# The keep's shield at the wrist, a star on it.
		var at := wrist + turn * Vector3(0, 0, 0.17) - Vector3(0, 0, 0.05)
		K.board(b, at, turn, face_line, [[1.0, 0.0, GOLD.darkened(0.15)], [0.94, 0.05, GOLD.lightened(0.15)], [0.76, 0.05, GOLD], [0.76, 0.04, NIGHT], [0.0, 0.09, BLUE]])
		for k in 8:
			var a := TAU * k / 8.0
			K.tuft(b, at + turn * Vector3(0, 0, 0.08), turn * Vector3(sin(a), cos(a), 0), turn * Vector3(0, 0, 1), s * (0.72 if k % 2 == 0 else 0.4), s * 0.2, Color("ffe9a8") if k % 2 == 0 else LIGHT, Color.WHITE, 0.0, 0.0, k % 2 == 1, 1)
	if not star:
		return
	# The galaxy: a tilted ring of starlight round the shield, small shields in orbit.
	var tilt := Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.UP, 0.35)
	K.arc(b, wrist - Vector3(0, 0, 0.05), tilt, 0.5, 0.09, 0.02, -180.0, 180.0, Color("c88cff"), 26, false, true)
	K.arc(b, wrist - Vector3(0, 0, 0.05), tilt, 0.6, 0.035, 0.015, -180.0, 180.0, GOLD, 26)
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		plate(b, wrist + Vector3(sin(a) * 0.74, cos(a) * 0.74, -0.05), rad_to_deg(a), 0.24, 0.09, [NIGHT, VIOLET], GOLD, null)


static func clasp(b: Dictionary, star: bool) -> void:
	for side in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, 0.02, -0.02), Vector3(side * 0.16, 0.06, 0.0), Vector3(side * 0.27, 0.04, 0.0)], [0.05, 0.055, 0.035], [GOLD, GOLD.darkened(0.15)], false, 6)
	var turn := Basis(Vector3.UP, PI)
	K.boss(b, Vector3(0, 0.02, -0.05), turn, 0.15 if not star else 0.18, 0.05, GOLD, 12)
	K.boss(b, Vector3(0, 0.02, -0.08), turn, 0.1 if not star else 0.12, 0.05, NIGHT.lightened(0.1), 12)
	Tailor.jewel(b, Vector3(0, 0.02, -0.12), turn, Vector3(0.16, 0.16, 0.05), LIGHT, null, "star")
