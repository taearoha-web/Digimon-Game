class_name UmbrellaFrame
extends RefCounted
## The still part of GearedUmbrella's umbrellas: grip, shaft, guard and finial, drawn into
## StarGearArt's builder with the regalia's own bench (court_kit, bloom_kit).
## p (GearedUmbrella.palette, tagged for GearFinish): metal pale edge gem cloth second light
## dark glow rib hang bloom bloom2.

const C := preload("res://characters/regalia/court_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const I := Basis.IDENTITY


static func draw(b: Dictionary, p: Dictionary, s: Dictionary) -> void:
	var tip := float(s.get("tip", GearedUmbrella.TIP_Y))
	shaft(b, p, tip - 0.14)
	if String(s.grip) == "naga":
		naga(b, p, tip)
		return
	_grip(b, p, String(s.grip))
	_guard(b, p, String(s.get("guard", "")))
	_finial(b, p, String(s.finial), tip)


static var _rod_mesh: CylinderMesh

## A cylinder of few sides: everything here is slim.
static func _rod() -> Mesh:
	if _rod_mesh == null:
		_rod_mesh = CylinderMesh.new()
		_rod_mesh.top_radius = 0.5
		_rod_mesh.bottom_radius = 0.5
		_rod_mesh.height = 1.0
		_rod_mesh.radial_segments = 9
		_rod_mesh.rings = 0
	return _rod_mesh


static func _c(b: Dictionary, color: Color, at: Vector3, size: Vector3, rot := Vector3.ZERO, glow := false) -> void:
	StarGearArt._part(b, _rod(), color, at, size, rot, glow)


static func _b(b: Dictionary, color: Color, at: Vector3, size: Vector3, glow := false) -> void:
	StarGearArt._part(b, MeshKit.sphere_low(), color, at, size, Vector3.ZERO, glow)


static func _k(b: Dictionary, color: Color, at: Vector3, size: Vector3, rot := Vector3.ZERO, glow := false) -> void:
	StarGearArt._part(b, MeshKit.cone(), color, at, size, rot, glow)


## A knop: a turned gold moulding round the shaft.
static func _knop(b: Dictionary, p: Dictionary, y: float, r: float, h: float, sides := 8) -> void:
	C.turn(b, Vector3(0, y, 0), I, [Vector2(0.024, h * 0.5), Vector2(r * 0.8, h * 0.3), Vector2(r, 0.0), Vector2(r * 0.8, -h * 0.3), Vector2(0.024, -h * 0.5)], [p.get("pale", p.edge), p.metal, p.metal], sides)


## The shaft, its handle at the origin bound in silk with a gold cord, and its collars.
static func shaft(b: Dictionary, p: Dictionary, top: float) -> void:
	C.turn(b, Vector3.ZERO, I, [Vector2(0.021, top), Vector2(0.025, 0.2), Vector2(0.025, -0.2)], [p.dark], 7)
	C.turn(b, Vector3.ZERO, I, [Vector2(0.034, 0.14), Vector2(0.042, 0.07), Vector2(0.038, 0.0), Vector2(0.043, -0.07), Vector2(0.034, -0.14)], [p.cloth], 8)
	for turned: float in [-1.0, 1.0]:
		var path := C.coil(-0.128, 0.128, Vector2(0.044, 0.044), turned * 1.5, 0.4, 14)
		var ways := []
		for q: Vector3 in path:
			ways.append(Vector3(q.x, 0, q.z))
		C.strip(b, path, ways, 0.011, [p.metal, p.metal], {"bulge": 0.4})
	for y: float in [-0.148, 0.148]:
		_knop(b, p, y, 0.056, 0.05)


## A cut crystal pointing along the basis' +y: [param h] from its foot, [param r] wide.
static func _prism(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, color: Color, glow := false, sides := 6) -> void:
	var light := color.lightened(0.35)
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var tone: Color = [color, light, color.darkened(0.14)][k % 3]
		var d0 := basis * Vector3(sin(a0), 0, cos(a0))
		var d1 := basis * Vector3(sin(a1), 0, cos(a1))
		var foot := at + basis.y * h * 0.0
		var belly := at + basis.y * h * 0.3
		var tip := at + basis.y * h
		C.sheet(b, [[foot, foot], [belly + d0 * r, belly + d1 * r], [tip, tip]], [[tone, tone], [tone, tone], [light, light]], d0 + d1, glow)


static func _grip(b: Dictionary, p: Dictionary, kind: String) -> void:
	var pale: Color = p.get("pale", p.edge)
	match kind:
		"hook":
			C.scroll(b, Vector3(0, -0.16, 0), I, [Vector2(0, 0), Vector2(0, -0.11), Vector2(0.03, -0.2), Vector2(0.1, -0.235), Vector2(0.165, -0.2), Vector2(0.172, -0.13)], 0.036, p.dark, false, 3, 7)
			_knop(b, p, -0.2, 0.044, 0.04)
			C.turn(b, Vector3(0.172, -0.28, 0), I, [Vector2(0.0, 0.05), Vector2(0.03, 0.03), Vector2(0.034, -0.02), Vector2(0.02, -0.04)], [pale, p.metal], 7)
		"ring":
			_knop(b, p, -0.2, 0.05, 0.06)
			C.hoop(b, Vector3(0, -0.315, 0), I, 0.085, 0.016, p.metal, 0.0, 360.0, 16)
			C.ring(b, Vector3(0, -0.315, 0), Basis(Vector3.RIGHT, PI * 0.5), 0.0, Vector2(0.088, 0.088), 5, 0.05, 0.05, "leaf", [p.metal, pale], null, -88.0, -130.0, 130.0, {"rows": 3, "both": true, "back": p.metal})
			for z: float in [1.0, -1.0]:
				C.gem(b, Vector3(0, -0.315, 0), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), Vector3(0.105, 0.105, 0.05), p.gem, pale)
			C.turn(b, Vector3(0, -0.41, 0), I, [Vector2(0.02, 0.02), Vector2(0.03, -0.01), Vector2(0.0, -0.07)], [p.metal, pale], 6)
		"scroll":
			_knop(b, p, -0.2, 0.05, 0.06)
			C.scroll(b, Vector3(0, -0.2, 0), I, [Vector2(0, 0), Vector2(0.0, -0.07), Vector2(0.03, -0.15), Vector2(0.1, -0.18), Vector2(0.16, -0.14), Vector2(0.15, -0.07), Vector2(0.1, -0.065)], 0.032, p.metal)
			C.scroll(b, Vector3(0, -0.23, 0), I, [Vector2(0, 0), Vector2(-0.04, -0.06), Vector2(-0.1, -0.07), Vector2(-0.12, -0.02), Vector2(-0.085, 0.0)], 0.021, p.metal)
			for k in 2:
				C.petal(b, Vector3(-0.01, -0.29, 0), Basis(Vector3.BACK, 2.6 - 0.9 * k), 0.13, 0.05, "leaf", [p.metal, pale], null, {"rows": 3, "both": true, "back": p.metal})
			for z: float in [1.0, -1.0]:
				C.gem(b, Vector3(0.02, -0.3, z * 0.026), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), Vector3(0.056, 0.07, 0.03), p.gem, pale)
		"claw":
			_knop(b, p, -0.2, 0.056, 0.07)
			C.ball(b, Vector3(0, -0.33, 0), 0.068, p.gem, 9)
			C.ring(b, Vector3(0, -0.225, 0), I, 0.0, Vector2(0.052, 0.052), 5, 0.17, 0.062, "leaf", [p.metal, pale], null, -20.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.metal, "lean": -0.075}, true)
		"crystal":
			_knop(b, p, -0.19, 0.056, 0.06)
			_prism(b, Vector3(0, -0.2, 0), C.down(I), 0.066, 0.26, p.gem)
			C.ring(b, Vector3(0, -0.2, 0), I, 0.0, Vector2(0.042, 0.042), 5, 0.13, 0.055, "leaf", [p.metal, pale], null, -26.0, -180.0, 180.0, {"rows": 3, "both": true, "back": p.metal}, true)
		"lotus":
			_knop(b, p, -0.19, 0.052, 0.06)
			C.ring(b, Vector3(0, -0.21, 0), I, 0.0, Vector2(0.034, 0.034), 6, 0.15, 0.096, "lotus", [p.second, p.light], p.metal, -34.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.second, "edge": 0.008, "lean": -0.03}, true)
			C.turn(b, Vector3(0, -0.3, 0), I, [Vector2(0.02, 0.1), Vector2(0.05, 0.0), Vector2(0.036, -0.05), Vector2(0.0, -0.1)], [p.metal, p.gem, p.gem], 8)
		"vine":
			C.scroll(b, Vector3(0, -0.16, 0), I, [Vector2(0, 0), Vector2(0, -0.1), Vector2(0.03, -0.19), Vector2(0.09, -0.23), Vector2(0.15, -0.2), Vector2(0.155, -0.13), Vector2(0.11, -0.12)], 0.034, p.dark, false, 3, 7)
			C.scroll(b, Vector3.ZERO, I, [Vector3(0.03, -0.16, 0.03), Vector3(-0.04, -0.22, 0.02), Vector3(0.04, -0.28, 0.04), Vector3(0.05, -0.36, 0.045), Vector3(0.13, -0.41, 0.03)], 0.013, p.metal)
			for q: Array in [[-0.04, -0.23, 1.2], [0.06, -0.3, -1.3], [0.09, -0.42, -2.4], [0.17, -0.34, -0.9]]:
				C.petal(b, Vector3(q[0], q[1], 0.02), Basis(Vector3.BACK, q[2]), 0.13, 0.066, "leaf", [p.leaf, (p.leaf as Color).lightened(0.25)], p.metal, {"rows": 3, "both": true, "back": p.leaf, "edge": 0.006})
			for z: float in [1.0, -1.0]:
				B.blossom(b, Vector3(0.115, -0.29, z * 0.03), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), 0.066, p.bloom, p.metal, {"trim": p.metal})


## The collar's ornament, between the hand and the furled silk: most are a flower's cup out
## of which the silk rises.
static func _guard(b: Dictionary, p: Dictionary, kind: String) -> void:
	var y := 0.215
	var pale: Color = p.get("pale", p.edge)
	if kind == "" or kind == "none":
		return
	_knop(b, p, y - 0.01, 0.062, 0.055, 10)
	match kind:
		"cup":
			_cup(b, p, y, 6, 0.13, 0.09, 40.0)
		"flames":
			C.ring(b, Vector3(0, y, 0), I, 0.0, Vector2(0.044, 0.044), 7, 0.17, 0.066, "leaf", [p.gem, p.hang], p.metal, -52.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.metal, "sway": 0.03, "lean": -0.02})
		"moon":
			for z: float in [1.0, -1.0]:
				var turned := Basis(Vector3.UP, 0.0 if z > 0.0 else PI)
				B.moon(b, Vector3(0, y + 0.035, z * 0.045), turned, 0.13, p.metal, 0.18)
				C.gem(b, Vector3(0, y + 0.01, z * 0.052), turned, Vector3(0.07, 0.085, 0.04), p.gem, pale)
		"wings", "seraph":
			for side: float in [-1.0, 1.0]:
				C.wing(b, Vector3(side * 0.03, y + 0.01, 0), Basis(Vector3.UP, 0.0 if side > 0.0 else PI), 0.27, 5, [pale, p.light], p.metal, 52.0, -28.0, 0.3, kind == "wings")
			if kind == "seraph":
				_cup(b, p, y, 6, 0.12, 0.085, 46.0)
			for z: float in [1.0, -1.0]:
				C.gem(b, Vector3(0, y + 0.02, z * 0.05), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), Vector3(0.075, 0.1, 0.04), p.gem, pale, "drop")
		"ribbon":
			_cup(b, p, y, 5, 0.12, 0.1, 52.0)
			for z: float in [1.0, -1.0]:
				UmbrellaCanopy.bow(b, Vector3(0, y - 0.01, z * 0.05), Basis(Vector3.UP, 0.0 if z > 0.0 else PI), 0.15, p, 1.2)
		"leaves":
			C.ring(b, Vector3(0, y, 0), I, 0.0, Vector2(0.04, 0.04), 6, 0.18, 0.1, "leaf", [(p.leaf as Color).darkened(0.12), p.leaf, (p.leaf as Color).lightened(0.25)], p.metal, -58.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.leaf, "lean": -0.03})
			for k in 4:
				var a := TAU * k / 4.0
				B.blossom(b, Vector3(sin(a) * 0.066, y + 0.012, cos(a) * 0.066), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.4), 0.06, p.bloom if k % 2 == 0 else p.bloom2, p.metal, {"small": true, "trim": p.metal})
		"shards":
			for k in 7:
				var a := TAU * k / 7.0
				_prism(b, Vector3(sin(a) * 0.05, y, cos(a) * 0.05), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.85 + 0.2 * (k % 2)), 0.032 - 0.006 * (k % 2), 0.2 if k % 2 == 0 else 0.14, p.gem if k % 2 == 0 else p.hang, false, 4)
		"rays":
			C.ring(b, Vector3(0, y, 0), I, 0.0, Vector2(0.05, 0.05), 12, 0.15, 0.052, "leaf", [p.metal, pale], null, -80.0, -180.0, 180.0, {"rows": 3, "both": true, "back": p.metal, "other": [p.gem, p.hang], "tall": func(d: float) -> float: return 1.0 if int(round((d + 180.0) / 30.0)) % 2 == 0 else 0.66})
		"clouds":
			for k in 6:
				var a := TAU * k / 6.0
				C.ball(b, Vector3(sin(a) * 0.1, y + (0.02 if k % 2 == 0 else 0.0), cos(a) * 0.1), 0.064 if k % 2 == 0 else 0.052, p.hang, 7)
			for k in 3:
				var a := TAU * (k + 0.5) / 3.0
				_prism(b, Vector3(sin(a) * 0.09, y + 0.02, cos(a) * 0.09), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.7), 0.026, 0.14, p.gem, false, 4)


## A flower's cup opening upwards round the shaft.
static func _cup(b: Dictionary, p: Dictionary, y: float, n: int, h: float, w: float, tilt: float) -> void:
	C.ring(b, Vector3(0, y, 0), I, 0.0, Vector2(0.036, 0.036), n, h, w, "lotus", [p.second, p.light], p.metal, -tilt, -180.0, 180.0, {"rows": 3, "both": true, "back": p.second, "edge": 0.008, "lean": -0.02})


## What crowns the shaft, its point at [param tip].
static func _finial(b: Dictionary, p: Dictionary, kind: String, tip: float) -> void:
	var y := tip - 0.16
	var pale: Color = p.get("pale", p.edge)
	var face := func(z: float) -> Basis: return Basis(Vector3.UP, 0.0 if z > 0.0 else PI)
	if kind != "none" and kind != "spire":
		_knop(b, p, y - 0.08, 0.07, 0.06, 10)
	match kind:
		"knob":
			C.turn(b, Vector3(0, y, 0), I, [Vector2(0.0, 0.13), Vector2(0.03, 0.09), Vector2(0.056, 0.03), Vector2(0.03, -0.03), Vector2(0.044, -0.06)], [pale, p.metal, p.metal], 8)
		"bead":
			C.ring(b, Vector3(0, y - 0.05, 0), I, 0.0, Vector2(0.024, 0.024), 5, 0.1, 0.07, "lotus", [p.second, p.light], p.metal, -46.0, -180.0, 180.0, {"rows": 3, "both": true, "back": p.second, "edge": 0.006})
			C.ball(b, Vector3(0, y + 0.03, 0), 0.05, p.gem, 8)
			C.turn(b, Vector3(0, y + 0.07, 0), I, [Vector2(0.0, 0.09), Vector2(0.012, 0.03), Vector2(0.03, 0.0)], [pale, p.metal], 6)
		"spike", "crystal", "cluster":
			var n: int = {"spike": 0, "crystal": 4, "cluster": 6}[kind]
			_prism(b, Vector3(0, y - 0.08, 0), I, 0.056 if n > 0 else 0.045, 0.24, p.gem)
			for k in n:
				var a := TAU * k / maxi(n, 1)
				_prism(b, Vector3(sin(a) * 0.045, y - 0.07, cos(a) * 0.045), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.55 + 0.2 * (k % 2)), 0.032, 0.2 - 0.05 * (k % 2), p.hang if k % 2 == 1 else p.gem, false, 4)
			if kind == "spike":
				C.hoop(b, Vector3(0, y + 0.0, 0), Basis(Vector3.RIGHT, PI * 0.5), 0.066, 0.008, p.metal, 0.0, 360.0, 14)
			if kind == "cluster":
				for z: float in [1.0, -1.0]:
					B.moon(b, Vector3(0, y + 0.0, z * 0.062), face.call(z), 0.115, pale, 0.17)
		"crown":
			C.turn(b, Vector3(0, y - 0.04, 0), I, [Vector2(0.076, 0.03), Vector2(0.086, 0.0), Vector2(0.05, -0.03)], [pale, p.metal], 10)
			C.ring(b, Vector3(0, y - 0.02, 0), I, 0.0, Vector2(0.074, 0.074), 6, 0.12, 0.062, "leaf", [p.metal, pale], null, -14.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.metal})
			_prism(b, Vector3(0, y - 0.06, 0), I, 0.05, 0.22, p.gem)
		"horns":
			for side: float in [-1.0, 1.0]:
				C.scroll(b, Vector3(0, y - 0.06, 0), I, [Vector2(side * 0.02, 0), Vector2(side * 0.11, 0.01), Vector2(side * 0.17, 0.08), Vector2(side * 0.15, 0.17), Vector2(side * 0.1, 0.22)], 0.028, p.metal, false, 3, 6)
			C.ring(b, Vector3(0, y - 0.07, 0), I, 0.0, Vector2(0.022, 0.022), 4, 0.2, 0.09, "leaf", [p.gem, p.hang], null, -12.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.gem, "sway": 0.02})
			_prism(b, Vector3(0, y - 0.06, 0), I, 0.04, 0.22, p.hang, false, 5)
		"crescent":
			for z: float in [1.0, -1.0]:
				B.moon(b, Vector3(0, y + 0.05, z * 0.002), face.call(z) * Basis(Vector3.BACK, -0.35 * z), 0.135, p.metal, 0.22)
				C.gem(b, Vector3(0, y + 0.05, z * 0.004), face.call(z), Vector3(0.09, 0.11, 0.05), p.gem, pale, "diamond")
		"wings":
			for side: float in [-1.0, 1.0]:
				C.wing(b, Vector3(side * 0.02, y - 0.05, 0), Basis(Vector3.UP, 0.0 if side > 0.0 else PI), 0.23, 4, [pale, p.light], p.metal, 74.0, 12.0, 0.3, true)
			_prism(b, Vector3(0, y - 0.06, 0), I, 0.045, 0.22, p.gem)
			C.hoop(b, Vector3(0, y + 0.12, 0), Basis(Vector3.RIGHT, PI * 0.5 - 0.2), 0.066, 0.008, pale, 0.0, 360.0, 14)
		"bolt":
			for z: float in [1.0, -1.0]:
				C.plaque(b, Vector3(0, y + 0.05, z * 0.004), face.call(z), [Vector2(-0.03, -0.14), Vector2(0.09, 0.03), Vector2(0.03, 0.025), Vector2(0.055, 0.17), Vector2(-0.09, -0.02), Vector2(-0.02, -0.015)], p.metal, p.gem, 0.014, 0.66)
			for side: float in [-1.0, 1.0]:
				C.petal(b, Vector3(side * 0.03, y - 0.06, 0), Basis(Vector3.BACK, -side * 0.95), 0.18, 0.07, "leaf", [p.metal, pale], null, {"rows": 4, "both": true, "back": p.metal, "sway": side * 0.03})
		"flower", "sprout", "raindrop", "goddess":
			_flower(b, p, kind, y)
		"spire":
			spire(b, p, y, 0.32)
		"eclipse":
			C.scroll(b, Vector3(0, y - 0.11, 0), I, [Vector2(0, 0), Vector2(0.06, 0.01), Vector2(0.11, 0.06)], 0.016, p.metal)
			C.scroll(b, Vector3(0, y - 0.11, 0), I, [Vector2(0, 0), Vector2(-0.06, 0.01), Vector2(-0.11, 0.06)], 0.016, p.metal)
			for k in 12:
				C.beam(b, Vector3(0, y + 0.01, 0), I, TAU * k / 12.0, 0.085, 0.09 if k % 2 == 0 else 0.055, 0.044, p.metal if k % 2 == 0 else p.gem)
			for z: float in [1.0, -1.0]:
				C.plaque(b, Vector3(0, y + 0.01, z * 0.004), face.call(z), C.round_line(0.112, 0.112, 14), p.metal, F.gem(Color("1a0c18")), 0.022, 0.76)
		"rainbow":
			var hues := [Color("ff6a7a"), Color("ffc85a"), Color("7ae08a"), Color("6ac8ff"), Color("b48aff")]
			for k in hues.size():
				C.hoop(b, Vector3(0, y - 0.045, 0), I, 0.196 - 0.022 * k, 0.0125, F.gem(hues[k]), -90.0, 90.0, 12)
			C.hoop(b, Vector3(0, y - 0.045, 0), I, 0.213, 0.009, p.metal, -90.0, 90.0, 14)
			for q: Array in [[0.165, 0.0, 0.064], [0.1, -0.03, 0.05], [0.215, -0.02, 0.044]]:
				for side: float in [-1.0, 1.0]:
					C.ball(b, Vector3(side * q[0], y - 0.05 + q[1], 0), q[2], p.hang, 7)
			_prism(b, Vector3(0, y - 0.06, 0), I, 0.036, 0.16, p.gem)
		"pearl":
			C.ring(b, Vector3(0, y - 0.07, 0), I, 0.0, Vector2(0.05, 0.05), 5, 0.2, 0.066, "leaf", [p.metal, pale], null, -16.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.metal, "lean": -0.05})
			C.ball(b, Vector3(0, y + 0.04, 0), 0.084, p.gem, 10)
			for k in 3:
				C.petal(b, Vector3(0, y + 0.1, 0), Basis(Vector3.UP, TAU * k / 3.0) * Basis(Vector3.RIGHT, -0.3), 0.09, 0.05, "leaf", [p.metal, pale], null, {"rows": 3, "both": true, "back": p.metal})


## The dragon's own: a naga of jade wound round the shaft over the silk, its pearl in its
## coils, its crowned head reared above; its tail is the pommel.
static func naga(b: Dictionary, p: Dictionary, tip: float) -> void:
	var hide := F.scale(Color("18a07c"))
	var belly := F.satin(Color("f4e2a8"))
	var fin := F.gem(Color("ff9ab8"))
	var y := tip - 0.44
	var path := []
	for i in 31:
		var u := i / 30.0
		var a := 0.6 - TAU * 2.0 * u
		var r := lerpf(0.06, 0.125, sin(PI * minf(u * 1.25, 1.0) * 0.5)) * (1.0 - 0.55 * smoothstep(0.86, 1.0, u))
		path.append(Vector3(sin(a) * r, y + 0.32 * u + 0.05 * smoothstep(0.8, 1.0, u), cos(a) * r))
	C.serpent(b, path, func(u: float) -> float: return lerpf(0.016, 0.042, smoothstep(0.0, 0.5, u)) * lerpf(1.0, 0.8, smoothstep(0.85, 1.0, u)), hide, belly, fin, Vector3.ZERO, 9, 6)
	var head := path[-1] as Vector3
	C.naga(b, head + Vector3(0.02, 0.03, 0.02), Basis(Vector3.UP, 0.95) * Basis(Vector3.RIGHT, -0.12), 0.105, {"hide": hide, "belly": belly, "horn": p.metal, "fin": fin, "gem": F.gem(Color("fff2a0"))})
	C.ball(b, Vector3(0, y + 0.17, 0), 0.082, p.gem, 9)
	C.hoop(b, Vector3(0, y + 0.17, 0), Basis(Vector3.RIGHT, PI * 0.5 + 0.25), 0.1, 0.006, p.glow, 0.0, 360.0, 18, false, 1.0, true)
	# The tail, wound down from the handle to a fan of fins.
	var tail := []
	for i in 15:
		var u := i / 14.0
		var a := 1.0 + TAU * 1.25 * u
		tail.append(Vector3(sin(a) * 0.05 * (1.0 - 0.6 * u), -0.17 - 0.17 * u, cos(a) * 0.05 * (1.0 - 0.6 * u)))
	C.serpent(b, tail, func(u: float) -> float: return lerpf(0.032, 0.014, u), hide, belly, fin, Vector3.ZERO, 0, 6)
	for k in 3:
		C.petal(b, Vector3(0, -0.33, 0), C.down(Basis(Vector3.BACK, (k - 1) * 0.6)), 0.15 - 0.03 * absf(k - 1.0), 0.062, "leaf", [hide, fin], p.metal, {"rows": 3, "both": true, "back": fin, "edge": 0.006})


## An open flower on the crown with what it holds: a stamen, a bud, a raindrop, a jewel.
static func _flower(b: Dictionary, p: Dictionary, kind: String, y: float) -> void:
	var pale: Color = p.get("pale", p.edge)
	var foot := Vector3(0, y - 0.06, 0)
	var under: Array = [p.leaf, (p.leaf as Color).lightened(0.25)] if kind in ["flower", "sprout"] else [p.second, p.light]
	var n := 5 if kind != "goddess" else 6
	C.ring(b, foot, I, 0.0, Vector2(0.026, 0.026), n, 0.19, 0.115 if n == 5 else 0.1, "leaf" if kind in ["flower", "sprout"] else "lotus", under, p.metal, -68.0, -180.0, 180.0, {"rows": 3, "both": true, "back": under[0], "edge": 0.006})
	C.ring(b, foot + Vector3(0, 0.018, 0), I, 0.0, Vector2(0.026, 0.026), n, 0.17, 0.135 if n == 5 else 0.096, "heart" if n == 5 else "lotus", p.bloom, p.metal, -40.0, -180.0 + 180.0 / n, 180.0 + 180.0 / n, {"rows": 3, "both": true, "back": p.bloom[0], "edge": 0.006})
	match kind:
		"flower":
			C.turn(b, foot + Vector3(0, 0.05, 0), I, [Vector2(0.0, 0.17), Vector2(0.012, 0.09), Vector2(0.034, 0.05), Vector2(0.04, 0.01), Vector2(0.02, -0.02)], [pale, p.metal, p.gem, p.gem, p.metal], 7)
		"sprout":
			C.ring(b, foot + Vector3(0, 0.03, 0), I, 0.0, Vector2(0.026, 0.026), 4, 0.15, 0.095, "lotus", p.bloom2, null, -12.0, -180.0, 180.0, {"rows": 4, "both": true, "back": p.bloom2[0], "lean": 0.03})
			C.turn(b, foot + Vector3(0, 0.1, 0), I, [Vector2(0.0, 0.12), Vector2(0.01, 0.07), Vector2(0.026, 0.03), Vector2(0.0, -0.02)], [pale, p.gem], 6)
		"raindrop":
			C.turn(b, foot + Vector3(0, 0.05, 0), I, [Vector2(0.0, 0.2), Vector2(0.016, 0.14), Vector2(0.05, 0.075), Vector2(0.066, 0.03), Vector2(0.046, -0.02), Vector2(0.0, -0.04)], [p.gem], 9)
			C.hoop(b, foot + Vector3(0, 0.07, 0), Basis(Vector3.BACK, 0.3) * Basis(Vector3.RIGHT, PI * 0.5), 0.09, 0.006, pale, 0.0, 360.0, 16)
		"goddess":
			_prism(b, foot + Vector3(0, 0.02, 0), I, 0.056, 0.22, p.gem)
			for side: float in [-1.0, 1.0]:
				C.wing(b, foot + Vector3(side * 0.03, 0.03, 0), Basis(Vector3.UP, 0.0 if side > 0.0 else PI), 0.25, 4, [pale, p.light], p.metal, 62.0, 4.0, 0.3, true)
			C.hoop(b, foot + Vector3(0, 0.13, 0), Basis(Vector3.BACK, 0.25) * Basis(Vector3.RIGHT, PI * 0.5), 0.1, 0.007, p.metal, 0.0, 360.0, 18)


## A royal parasol's spire: rings that narrow to a needle.
static func spire(b: Dictionary, p: Dictionary, y: float, high: float) -> void:
	var pale: Color = p.get("pale", p.edge)
	var line := []
	var foot := y - 0.16
	var needle := y + 0.16
	line.append(Vector2(0.0, needle))
	line.append(Vector2(0.008, needle - high * 0.24))
	for k in 5:
		var w := lerpf(0.032, 0.094, k / 4.0)
		var at := lerpf(needle - high * 0.3, foot, k / 4.4)
		line.append_array([Vector2(w * 0.55, at + high * 0.05), Vector2(w, at)])
	line.append(Vector2(0.03, foot - 0.02))
	C.turn(b, Vector3.ZERO, I, line, [pale, p.metal, pale, p.metal, pale, p.metal], 9)
	C.ring(b, Vector3(0, foot + 0.02, 0), I, 0.0, Vector2(0.05, 0.05), 6, 0.12, 0.074, "lotus", [p.second, p.light], p.metal, -40.0, -180.0, 180.0, {"rows": 3, "both": true, "back": p.second, "edge": 0.006})
	for k in 4:
		var a := TAU * k / 4.0
		C.gem(b, Vector3(sin(a) * 0.07, foot + 0.06, cos(a) * 0.07), Basis(Vector3.UP, a), Vector3(0.036, 0.044, 0.02), p.gem, null, "oval", 6)


static func _curve(b: Dictionary, color: Color, flat: Array, radius: float, glow := false) -> void:
	var raw: Array[Vector3] = []
	for i in range(0, flat.size() - 1, 2):
		raw.append(Vector3(float(flat[i]), float(flat[i + 1]), 0))
	var pts: Array[Vector3] = []
	for i in raw.size() - 1:
		for k in 3:
			pts.append(raw[i].cubic_interpolate(raw[i + 1], raw[maxi(i - 1, 0)], raw[mini(i + 2, raw.size() - 1)], float(k) / 3.0))
	pts.append(raw[-1])
	StarGearArt._part(b, WeaponKit.tube(pts, Vector3.BACK, radius, 7), color, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, glow)
	StarGearArt._part(b, MeshKit.sphere_low(), color, pts[-1], Vector3.ONE * radius * 2.0, Vector3.ZERO, glow)
