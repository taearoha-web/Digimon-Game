extends RefCounted
## The gods' spear of the lancer, after the one the hero has always known: a blade of living
## flame held in golden claws between a dragon's crimson wings, on a shaft of two strands
## twisted dark as ember. Now of one house with the ivory and crimson outfit: the flame is
## forged in layers round a heart of light, ivory leaves lie under the wings.
## WeaponKit's grip frame: the hand at the origin, +Y to the point, the flat to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const R := preload("res://characters/regalia/lancer_regalia.gd")
const Spears := preload("res://characters/regalia/arms/spear_arms.gd")
const HEAD := 1.86
const TIP := 2.94


static func draw(root: Node3D, kind: String) -> bool:
	if kind != "spear":
		return false
	P.forge(root, "divine_lancer_spear", "lancer", _spear)
	return true


static func _spear(b: Dictionary) -> void:
	var q := R.dress(GearFinish.palette(StarGearData.palette(200, "lancer")), Regalia.DIVINE)
	q.web = GearFinish.satin(Color("a81a26"))
	var trim: Color = q.trim
	_shaft(b, q)
	Spears._pennon(b, q, 14, HEAD)
	# The socket and its gold cup.
	Tailor.turn(b, Vector3(0, HEAD, 0), Basis.IDENTITY, [Vector2(0.03, 0.16), Vector2(0.075, 0.1), Vector2(0.09, 0.05), Vector2(0.066, 0.0), Vector2(0.044, -0.06), Vector2(0.06, -0.09), Vector2(0.04, -0.14)], [trim.lightened(0.2), trim, trim.lightened(0.16), trim.darkened(0.15), trim, trim.lightened(0.14), trim.darkened(0.2)], 10)
	# The wings: crimson skin between gold bones, ivory leaves before them.
	for side in [-1.0, 1.0]:
		var ribs := []
		for e in [[30.0, 0.6], [56.0, 0.62], [82.0, 0.5], [110.0, 0.36]]:
			var a := deg_to_rad(float(e[0]))
			ribs.append([Vector3(side * sin(a), cos(a), 0), e[1]])
		D.web(b, Vector3(side * 0.04, HEAD - 0.05, 0), Vector3(0, 0, 1), ribs, q.web, trim, q.horn, {"r": 0.019, "sag": 0.28, "claw": 0.14, "band": 0.1})
		for k in 3:
			var a := deg_to_rad(38.0 + 32.0 * k)
			for face in [1.0, -1.0]:
				P.tress(b, Vector3(side * 0.05, HEAD - 0.01 - 0.03 * k, 0.026 * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), 0.33 - 0.05 * k, 0.12, q.plate, (q.plate as Color).lightened(0.1), -0.3 * side * face, 0.08, {"rows": 3, "rim": trim, "edge": 0.2, "crease": 0.2})
	_flame(b, q)
	# The claws that hold it: two great ones in the flat, two before and behind.
	for side in [-1.0, 1.0]:
		D.horn(b, [Vector3(side * 0.05, HEAD + 0.02, 0), Vector3(side * 0.22, HEAD + 0.06, 0), Vector3(side * 0.31, HEAD + 0.26, 0), Vector3(side * 0.25, HEAD + 0.46, 0), Vector3(side * 0.14, HEAD + 0.6, 0)], 0.05, trim, 1, 3, 7)
		D.horn(b, [Vector3(0, HEAD + 0.02, side * 0.05), Vector3(0, HEAD + 0.08, side * 0.13), Vector3(0, HEAD + 0.2, side * 0.13), Vector3(0, HEAD + 0.32, side * 0.075)], 0.032, trim, 0, 2, 6)
		var turn := Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
		P.stone(b, P.on(turn * Vector3(0, HEAD - 0.01, 0.07), turn), Vector2.ZERO, Vector3(0.056, 0.076, 0.07), q.jewel, trim, "drop")


## The two strands of the shaft, the wound grip, the rings and the butt.
static func _shaft(b: Dictionary, q: Dictionary) -> void:
	var trim: Color = q.trim
	var ember := GearFinish.metal(Color("4a0e14"))
	for part in [[0.24, HEAD, 13], [-0.62, -0.24, 5]]:
		var n: int = part[2]
		for strand in 2:
			var pts := []
			var cols := []
			var outs := []
			for i in n * 2 + 1:
				var y := lerpf(part[0], part[1], i / (n * 2.0))
				var a := y * 9.0 + PI * strand
				var mid := Vector3(sin(a), 0, cos(a)) * 0.017
				var row := []
				var tint := []
				var out := []
				for k in 6:
					var t := TAU * k / 5.0
					var o := Vector3(sin(t), 0, cos(t))
					row.append(mid + o * 0.031 + Vector3(0, y, 0))
					tint.append(ember.lightened(0.12 if strand == 0 else 0.0))
					out.append(o)
				pts.append(row)
				cols.append(tint)
				outs.append(out)
			K.grid(b, pts, cols, outs)
	var wind := GearFinish.tag((q.shade as Color).lightened(0.06), GearFinish.CLOTH)
	var pts := []
	var ramp := []
	for k in 6:
		pts.append(Vector2(0.053, 0.23 - 0.08 * k))
		pts.append(Vector2(0.044, 0.19 - 0.08 * k))
		ramp.append_array([wind.lightened(0.1), trim.darkened(0.1)])
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, pts, ramp, 8)
	for y in [0.25, -0.25, 0.92, 1.3, -0.56]:
		Tailor.turn(b, Vector3(0, y, 0), Basis.IDENTITY, [Vector2(0.046, 0.04), Vector2(0.066, 0.016), Vector2(0.066, -0.016), Vector2(0.046, -0.04)], [trim.lightened(0.15), trim, trim.lightened(0.12), trim.darkened(0.2)], 8)
	# A ruby in four gold claws.
	Tailor.turn(b, Vector3(0, -0.68, 0), Basis.IDENTITY, [Vector2(0.034, 0.08), Vector2(0.064, 0.03), Vector2(0.06, -0.03), Vector2(0.0, -0.13)], [(q.jewel as Color).lightened(0.2), q.jewel, (q.jewel as Color).darkened(0.1), (q.jewel as Color).darkened(0.25)], 7)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var out := Vector3(sin(a), 0, cos(a))
		P.tress(b, Vector3(0, -0.6, 0) + out * 0.052, (out * 0.6 - Vector3.UP).normalized(), (out + Vector3.UP * 0.5).normalized(), 0.2, 0.062, trim, trim.lightened(0.2), 0.0, -0.5, {"rows": 3})


## The flame: crimson steel with a burning edge, tongues that leap off it, a heart of light.
static func _flame(b: Dictionary, q: Dictionary) -> void:
	var red := GearFinish.metal(Color("c22a16"))
	var fire := GearFinish.metal(Color("f0701a"))
	var gold := GearFinish.metal(Color("ffae2e"))
	var cut := func(y0: float, y1: float, wide: float, thick: float) -> Array:
		var rows := []
		for k in [[0.0, 0.4, 0.0], [0.08, 0.74, 0.0], [0.18, 1.0, 0.02], [0.28, 0.92, 0.06], [0.38, 0.62, 0.06], [0.46, 0.52, 0.0], [0.56, 0.7, -0.08], [0.66, 0.74, -0.1], [0.78, 0.5, -0.02], [0.89, 0.25, 0.1], [1.0, 0.0, 0.14]]:
			var u: float = k[0]
			rows.append([lerpf(y0, y1, u), wide * (float(k[2]) - float(k[1])), wide * (float(k[2]) + float(k[1])), thick * (1.0 - 0.6 * u * u)])
		return rows
	P.blade(b, Vector3.ZERO, Basis.IDENTITY, cut.call(HEAD + 0.06, TIP, 0.2, 0.075), [[0.0, 0.72, red.darkened(0.1)], [0.34, 0.96, red], [0.34, 1.02, q.trim], [0.44, 1.0, (q.trim as Color).lightened(0.14)], [0.44, 0.84, red.lightened(0.04)], [0.74, 0.55, fire], [0.74, 0.6, gold], [1.0, 0.0, gold.lightened(0.25)]])
	# The heart of light on both flats.
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		var flip := 1.0 if face == 0.0 else -1.0
		for layer in 2:
			var line := []
			var tone := []
			for r in cut.call(HEAD + 0.18, TIP - 0.2 - 0.14 * layer, 0.085 - 0.036 * layer, 0.0):
				var z := 0.066 - 0.022 * inverse_lerp(HEAD, TIP, float(r[0])) + 0.004 * layer
				line.append([turn * Vector3(float(r[1]) * flip, r[0], z), turn * Vector3(float(r[2]) * flip, r[0], z)])
				tone.append([Color("ff9a20"), Color("ffb640")] if layer == 0 else [Color("ffe680"), Color("fffbe0")])
			K.grid(b, line, tone, turn.z, true)
	# Tongues of it leap off both edges; three sparks have left it.
	for e in [[1.0, 0.24, 0.17, 0.42, 0.3], [-1.0, 0.3, 0.16, 0.4, 0.3], [1.0, 0.56, 0.1, 0.34, 0.3], [-1.0, 0.68, 0.13, 0.3, 0.3]]:
		var side: float = e[0]
		var lit := float(e[1]) < 0.28 or float(e[1]) > 0.6
		for face in [1.0, -1.0]:
			P.tress(b, Vector3(side * float(e[2]), HEAD + float(e[1]), 0.004 * face), Vector3(side * 0.42, 1.0, 0).normalized(), Vector3(0, 0, face), e[3], 0.13, fire if lit else red, gold if lit else fire, -0.42 * side * face, 0.0, {"rows": 4, "taper": 1.2, "rim": gold, "edge": 0.2})
	for e in [[0.3, 0.86, 0.1], [-0.25, 1.0, 0.085], [0.17, 1.06, 0.07]]:
		var s: float = e[2]
		P.blade(b, Vector3(e[0], HEAD + float(e[1]), 0), Basis(Vector3.BACK, -0.2 * signf(e[0])), [[-s * 0.6, 0.0, 0.0, 0.0], [-s * 0.15, -s * 0.36, s * 0.36, s * 0.3], [s, 0.0, 0.0, 0.0]], [[0.0, 1.0, gold.lightened(0.3)], [1.0, 0.0, fire]])
