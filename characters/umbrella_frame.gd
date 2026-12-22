class_name UmbrellaFrame
extends RefCounted
## The still part of GearedUmbrella's umbrellas: grip, shaft, guard and finial, drawn into
## StarGearArt's builder. p: metal edge gem cloth dark glow rib hang.


static func draw(b: Dictionary, p: Dictionary, s: Dictionary) -> void:
	var tip := float(s.get("tip", GearedUmbrella.TIP_Y))
	shaft(b, p, tip - 0.14)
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


## The shaft, its wrapped handle at the origin and the collar above it.
static func shaft(b: Dictionary, p: Dictionary, top: float) -> void:
	_c(b, p.dark, Vector3(0, (top - 0.2) * 0.5, 0), Vector3(0.05, top + 0.2, 0.05))
	_c(b, p.cloth, Vector3(0, 0, 0), Vector3(0.078, 0.27, 0.078))
	for y: float in [-0.09, -0.03, 0.03, 0.09]:
		_c(b, (p.cloth as Color).lightened(0.22), Vector3(0, y, 0), Vector3(0.086, 0.018, 0.086), Vector3(9, 0, 9))
	for y: float in [-0.145, 0.145]:
		_c(b, p.metal, Vector3(0, y, 0), Vector3(0.105, 0.036, 0.105))


static func _grip(b: Dictionary, p: Dictionary, kind: String) -> void:
	var low := -0.16
	match kind:
		"hook":
			_curve(b, p.dark, [0, low, 0, -0.27, 0.012, -0.34, 0.05, -0.395, 0.11, -0.405, 0.155, -0.37, 0.165, -0.31], 0.033)
			_b(b, p.metal, Vector3(0.166, -0.295, 0), Vector3(0.075, 0.06, 0.075))
		"ring":
			_c(b, p.dark, Vector3(0, -0.2, 0), Vector3(0.055, 0.1, 0.055))
			StarGearArt._ring_at(b, Vector3(0, -0.32, 0), 0.085, 0.13, p.metal)
			_b(b, p.gem, Vector3(0, -0.32, 0), Vector3(0.08, 0.08, 0.05), true)
			_k(b, p.metal, Vector3(0, -0.425, 0), Vector3(0.04, 0.06, 0.04), Vector3(180, 0, 0))
		"scroll":
			_curve(b, p.metal, [0, low, 0, -0.25, 0.02, -0.31, 0.07, -0.36, 0.135, -0.36, 0.17, -0.31, 0.155, -0.26, 0.11, -0.255, 0.095, -0.29], 0.028)
			_curve(b, p.metal, [0, -0.25, -0.05, -0.31, -0.1, -0.31, -0.11, -0.27], 0.018)
			_b(b, p.gem, Vector3(0.1, -0.3, 0), Vector3(0.055, 0.055, 0.055), true)
		"claw":
			_c(b, p.dark, Vector3(0, -0.21, 0), Vector3(0.06, 0.12, 0.06))
			for k in 4:
				var a := TAU * float(k) / 4.0 + 0.4
				var d := Vector3(cos(a), 0, sin(a))
				_k(b, p.metal, Vector3(0, -0.31, 0) + d * 0.062, Vector3(0.036, 0.14, 0.036), Vector3(180.0 + 24.0 * d.z, 0, -24.0 * d.x))
			_b(b, p.gem, Vector3(0, -0.33, 0), Vector3(0.105, 0.115, 0.105), true)
		"crystal":
			_c(b, p.metal, Vector3(0, -0.2, 0), Vector3(0.09, 0.07, 0.09))
			ChaturGearArt._crystal(b, Vector3(0, -0.3, 0), 0.1, 0.24, p.gem, true, 45.0, 0.3)
			for side: float in [-1.0, 1.0]:
				_k(b, p.edge, Vector3(side * 0.05, -0.25, 0), Vector3(0.04, 0.12, 0.04), Vector3(180, 0, side * -26.0))
		"lotus":
			_c(b, p.metal, Vector3(0, -0.2, 0), Vector3(0.075, 0.07, 0.075))
			_petals(b, p.cloth, Vector3(0, -0.24, 0), 6, 0.13, 0.07, -58.0)
			_petals(b, (p.cloth as Color).lerp(Color.WHITE, 0.4), Vector3(0, -0.25, 0), 6, 0.11, 0.05, -80.0, 0.5)
			_b(b, p.gem, Vector3(0, -0.37, 0), Vector3(0.065, 0.08, 0.065), true)
		"vine":
			_curve(b, p.dark, [0, low, 0.0, -0.27, 0.03, -0.35, 0.09, -0.395, 0.15, -0.37, 0.16, -0.31, 0.12, -0.28], 0.032)
			_curve(b, p.rib, [0.05, -0.12, -0.05, -0.18, 0.045, -0.25, -0.02, -0.31, 0.07, -0.37, 0.12, -0.43], 0.012)
			for q: Array in [[Vector3(-0.06, -0.2, 0.03), 60.0], [Vector3(0.07, -0.27, 0.03), -70.0], [Vector3(0.14, -0.43, 0.0), -110.0]]:
				StarGearArt._feather(b, q[0], 0.12, 0.06, deg_to_rad(q[1]), p.rib)


## The collar's ornament, between the hand and the furled silk.
static func _guard(b: Dictionary, p: Dictionary, kind: String) -> void:
	var y := 0.24
	match kind:
		"wings", "seraph":
			var rows := 2 if kind == "seraph" else 1
			for side: float in [-1.0, 1.0]:
				for row in rows:
					for k in 4:
						StarGearArt._feather(b, Vector3(side * (0.07 + 0.042 * k), y - 0.02 - 0.09 * row + 0.018 * k, -0.012 * row), 0.24 - 0.03 * k - 0.05 * row, 0.062, side * (-1.0 - 0.17 * k - 0.3 * row), p.edge if row == 0 else p.metal)
			StarGearArt._gem(b, Vector3(0, y - 0.03, 0.045), Vector3(0.09, 0.12, 0.05), p)
			StarGearArt._gem(b, Vector3(0, y - 0.03, -0.045), Vector3(0.09, 0.12, 0.05), p)
		"ribbon":
			for side: float in [-1.0, 1.0]:
				StarGearArt._feather(b, Vector3(side * 0.1, y, 0), 0.2, 0.13, side * -1.35, p.cloth)
				StarGearArt._feather(b, Vector3(side * 0.075, y - 0.12, 0.01), 0.24, 0.07, side * -2.75, (p.cloth as Color).lightened(0.18))
			_b(b, p.gem, Vector3(0, y, 0), Vector3(0.095, 0.085, 0.095), true)
		"leaves":
			for k in 5:
				var a := deg_to_rad(-100.0 + 50.0 * k)
				StarGearArt._feather(b, Vector3(sin(a) * 0.1, y + cos(a) * 0.03, 0), 0.2, 0.085, -a, p.rib if k % 2 == 0 else (p.rib as Color).darkened(0.18))
			_petals(b, p.hang, Vector3(0, y - 0.01, 0.045), 5, 0.06, 0.045, 0.0)
			_b(b, p.glow, Vector3(0, y - 0.01, 0.05), Vector3.ONE * 0.045, true)
		"shards":
			for side: float in [-1.0, 1.0]:
				for k in 3:
					ChaturGearArt._crystal(b, Vector3(side * (0.09 + 0.02 * k), y + 0.05 - 0.06 * k, 0), 0.05, 0.2 - 0.04 * k, p.gem if k != 1 else p.edge, k != 1)
			_c(b, p.metal, Vector3(0, y - 0.03, 0), Vector3(0.12, 0.05, 0.12))
		"rays":
			for k in 9:
				var a := TAU * float(k) / 9.0
				_k(b, p.metal if k % 2 == 0 else p.gem, Vector3(cos(a), 0, sin(a)) * 0.095 + Vector3(0, y, 0), Vector3(0.045, 0.11, 0.045), Vector3(rad_to_deg(sin(a) * PI * 0.5), 0, rad_to_deg(-cos(a) * PI * 0.5)), k % 2 == 1)
			_c(b, p.dark, Vector3(0, y, 0), Vector3(0.13, 0.05, 0.13))
		"clouds":
			for q: Array in [[-0.11, 0.0, 0.11], [0.11, 0.0, 0.11], [-0.05, 0.03, 0.13], [0.06, 0.035, 0.12], [0.0, -0.01, 0.12]]:
				_b(b, Color("ffffff"), Vector3(q[0], y + q[1], 0.02), Vector3(q[2], q[2] * 0.8, q[2] * 0.9))


## What crowns the shaft, its point at [param tip].
static func _finial(b: Dictionary, p: Dictionary, kind: String, tip: float) -> void:
	var y := tip - 0.16
	match kind:
		"knob":
			_c(b, p.metal, Vector3(0, y - 0.03, 0), Vector3(0.12, 0.05, 0.12))
			_b(b, p.gem, Vector3(0, y + 0.04, 0), Vector3(0.09, 0.1, 0.09))
		"bead":
			_c(b, p.metal, Vector3(0, y - 0.04, 0), Vector3(0.15, 0.045, 0.15))
			_b(b, p.metal, Vector3(0, y + 0.02, 0), Vector3(0.105, 0.09, 0.105))
			_b(b, p.gem, Vector3(0, y + 0.09, 0), Vector3(0.07, 0.07, 0.07))
			_k(b, p.metal, Vector3(0, y + 0.15, 0), Vector3(0.035, 0.07, 0.035))
		"spike":
			_c(b, p.metal, Vector3(0, y - 0.04, 0), Vector3(0.15, 0.05, 0.15))
			_k(b, p.edge, Vector3(0, y + 0.08, 0), Vector3(0.08, 0.24, 0.08))
			StarGearArt._ring_at(b, Vector3(0, y + 0.02, 0), 0.07, 0.1, p.gem, Vector3.ZERO, true)
		"crown":
			_c(b, p.metal, Vector3(0, y - 0.03, 0), Vector3(0.18, 0.06, 0.18))
			for k in 6:
				var a := TAU * float(k) / 6.0
				_k(b, p.metal, Vector3(cos(a) * 0.082, y + 0.045, sin(a) * 0.082), Vector3(0.05, 0.12, 0.05))
				_b(b, p.gem, Vector3(cos(a) * 0.09, y + 0.11, sin(a) * 0.09), Vector3.ONE * 0.034, true)
			_b(b, p.gem, Vector3(0, y + 0.06, 0), Vector3(0.1, 0.13, 0.1), true)
		"horns":
			_c(b, p.metal, Vector3(0, y - 0.04, 0), Vector3(0.14, 0.06, 0.14))
			for side: float in [-1.0, 1.0]:
				_curve(b, p.metal, [side * 0.03, y - 0.02, side * 0.12, y + 0.01, side * 0.165, y + 0.09, side * 0.13, y + 0.19], 0.024)
			ChaturGearArt._flame(b, Vector3(0, y - 0.02, 0), 0.3, 0.13, 0.0, p.gem, 1.0, 0.045)
			ChaturGearArt._flame(b, Vector3(0, y - 0.01, 0), 0.18, 0.07, 0.0, p.glow, -1.0, 0.06)
		"crystal":
			_c(b, p.metal, Vector3(0, y - 0.05, 0), Vector3(0.14, 0.05, 0.14))
			ChaturGearArt._crystal(b, Vector3(0, y + 0.03, 0), 0.1, 0.3, p.gem)
			for k in 3:
				var a := TAU * float(k) / 3.0
				_k(b, p.edge, Vector3(cos(a) * 0.06, y + 0.03, sin(a) * 0.06), Vector3(0.05, 0.16, 0.05), Vector3(sin(a) * 28.0, 0, -cos(a) * 28.0))
		"crescent":
			_c(b, p.metal, Vector3(0, y - 0.05, 0), Vector3(0.12, 0.05, 0.12))
			TwinCrescents.emblem(b, Vector3(0, y + 0.07, 0), 0.12, p.metal, false, 90.0, 0.05)
			_b(b, p.gem, Vector3(0, y + 0.08, 0), Vector3.ONE * 0.085, true)
		"wings":
			_c(b, p.metal, Vector3(0, y - 0.05, 0), Vector3(0.15, 0.05, 0.15))
			for side: float in [-1.0, 1.0]:
				for k in 3:
					StarGearArt._feather(b, Vector3(side * (0.07 + 0.035 * k), y + 0.03 - 0.02 * k, 0), 0.2 - 0.03 * k, 0.055, side * (-0.5 - 0.35 * k), p.edge)
			_k(b, p.gem, Vector3(0, y + 0.09, 0), Vector3(0.06, 0.2, 0.06), Vector3.ZERO, true)
			StarGearArt._ring_at(b, Vector3(0, y + 0.17, 0), 0.1, 0.07, p.glow, Vector3.ZERO, true)
		"bolt":
			_c(b, p.metal, Vector3(0, y - 0.05, 0), Vector3(0.13, 0.05, 0.13))
			StarGearArt._shape(b, [Vector2(-0.02, -0.12), Vector2(0.075, 0.03), Vector2(0.02, 0.025), Vector2(0.05, 0.17), Vector2(-0.075, -0.015), Vector2(-0.015, -0.01)], Vector3(0, y + 0.07, 0), 0.035, p.gem, true)
			for side: float in [-1.0, 1.0]:
				StarGearArt._feather(b, Vector3(side * 0.08, y + 0.02, 0), 0.16, 0.05, side * -0.6, p.metal)
		"flower":
			_c(b, p.metal, Vector3(0, y - 0.06, 0), Vector3(0.1, 0.05, 0.1))
			_petals(b, p.gem, Vector3(0, y - 0.02, 0), 6, 0.17, 0.09, 12.0)
			_petals(b, (p.gem as Color).lerp(Color.WHITE, 0.45), Vector3(0, y, 0), 6, 0.14, 0.07, 42.0, 0.5)
			_b(b, p.metal, Vector3(0, y + 0.05, 0), Vector3.ONE * 0.075)
			_k(b, p.glow, Vector3(0, y + 0.12, 0), Vector3(0.03, 0.1, 0.03), Vector3.ZERO, true)
		"sprout":
			_c(b, p.metal, Vector3(0, y - 0.06, 0), Vector3(0.11, 0.05, 0.11))
			for k in 4:
				_leaf(b, p.rib, Vector3(0, y - 0.03, 0), TAU * float(k) / 4.0, 0.17, 0.08, 34.0)
			_b(b, p.gem, Vector3(0, y + 0.05, 0), Vector3(0.09, 0.14, 0.09), true)
			_k(b, p.glow, Vector3(0, y + 0.13, 0), Vector3(0.035, 0.08, 0.035), Vector3.ZERO, true)
		"cluster":
			_c(b, p.metal, Vector3(0, y - 0.06, 0), Vector3(0.16, 0.05, 0.16))
			ChaturGearArt._crystal(b, Vector3(0, y + 0.02, 0), 0.12, 0.32, p.gem)
			for k in 5:
				var a := TAU * float(k) / 5.0
				_k(b, p.edge if k % 2 == 0 else p.gem, Vector3(cos(a) * 0.08, y + 0.02, sin(a) * 0.08), Vector3(0.06, 0.2, 0.06), Vector3(sin(a) * 26.0, 0, -cos(a) * 26.0), k % 2 == 1)
		"spire":
			spire(b, p, y, 0.32)
		"eclipse":
			_c(b, p.metal, Vector3(0, y - 0.12, 0), Vector3(0.14, 0.06, 0.14))
			_b(b, Color("120a14"), Vector3(0, y, 0), Vector3(0.18, 0.18, 0.09))
			StarGearArt._ring_at(b, Vector3(0, y, 0), 0.115, 0.13, p.gem, Vector3(90, 0, 0), true)
			for k in 10:
				var a := TAU * float(k) / 10.0
				_k(b, p.glow if k % 2 == 0 else p.metal, Vector3(cos(a), sin(a), 0) * (0.165 if k % 2 == 0 else 0.15) + Vector3(0, y, 0), Vector3(0.04, 0.1 if k % 2 == 0 else 0.07, 0.03), Vector3(0, 0, rad_to_deg(a) - 90.0), k % 2 == 0)
		"raindrop":
			_c(b, p.metal, Vector3(0, y - 0.1, 0), Vector3(0.13, 0.05, 0.13))
			_petals(b, p.cloth, Vector3(0, y - 0.08, 0), 6, 0.14, 0.075, 20.0)
			_b(b, p.gem, Vector3(0, y, 0), Vector3(0.14, 0.14, 0.14), true)
			_k(b, p.gem, Vector3(0, y + 0.1, 0), Vector3(0.115, 0.15, 0.115), Vector3.ZERO, true)
			_b(b, Color("f4feff"), Vector3(-0.03, y + 0.03, 0.05), Vector3(0.035, 0.05, 0.03), true)
		"goddess":
			_c(b, p.metal, Vector3(0, y - 0.13, 0), Vector3(0.16, 0.05, 0.16))
			_petals(b, p.cloth, Vector3(0, y - 0.1, 0), 8, 0.18, 0.08, 10.0)
			_petals(b, p.edge, Vector3(0, y - 0.08, 0), 8, 0.15, 0.065, 40.0, 0.5)
			ChaturGearArt._crystal(b, Vector3(0, y + 0.02, 0), 0.11, 0.26, p.gem)
			StarGearArt._ring_at(b, Vector3(0, y + 0.03, 0), 0.15, 0.06, p.glow, Vector3(24, 0, 12), true)
			for side: float in [-1.0, 1.0]:
				for k in 3:
					StarGearArt._feather(b, Vector3(side * (0.1 + 0.05 * k), y + 0.012 * k, 0), 0.24 - 0.04 * k, 0.06, side * (-0.7 - 0.3 * k), p.edge)
		"rainbow":
			_c(b, p.metal, Vector3(0, y - 0.09, 0), Vector3(0.12, 0.05, 0.12))
			var hues := [Color("ff6a7a"), Color("ffc85a"), Color("7ae08a"), Color("6ac8ff"), Color("b48aff")]
			for k in hues.size():
				ChaturGearArt._arc(b, Vector3(0, y - 0.05, 0), 0.2 - 0.026 * k, 0.0, 180.0, 0.014, hues[k], true, 12)
			for side: float in [-1.0, 1.0]:
				_b(b, Color("ffffff"), Vector3(side * 0.15, y - 0.05, 0), Vector3(0.12, 0.1, 0.11))
				_b(b, Color("ffffff"), Vector3(side * 0.09, y - 0.07, 0), Vector3(0.1, 0.08, 0.1))
			ChaturGearArt._star4(b, Vector3(0, y + 0.09, 0), 0.1, p.glow, true, 0.7, 0.03)
		"pearl":
			_c(b, p.metal, Vector3(0, y - 0.1, 0), Vector3(0.14, 0.06, 0.14))
			for k in 5:
				var a := TAU * float(k) / 5.0
				_k(b, p.metal, Vector3(cos(a) * 0.075, y - 0.03, sin(a) * 0.075), Vector3(0.04, 0.16, 0.04), Vector3(sin(a) * 14.0, 0, -cos(a) * 14.0))
			_b(b, p.gem, Vector3(0, y + 0.04, 0), Vector3.ONE * 0.16, true)
			_b(b, Color("fff4f8"), Vector3(-0.03, y + 0.075, 0.05), Vector3.ONE * 0.05, true)


## A royal parasol's spire: rings that narrow to a needle.
static func spire(b: Dictionary, p: Dictionary, y: float, high: float) -> void:
	for k in 5:
		var t := float(k) / 5.0
		var w := lerpf(0.17, 0.05, t)
		_c(b, p.metal if k % 2 == 0 else p.edge, Vector3(0, y - 0.14 + high * 0.6 * t, 0), Vector3(w, high * 0.09, w))
		_c(b, p.metal, Vector3(0, y - 0.11 + high * 0.6 * t, 0), Vector3(w * 0.6, high * 0.09, w * 0.6))
	_b(b, p.gem, Vector3(0, y + high * 0.5 - 0.13, 0), Vector3(0.075, 0.085, 0.075), true)
	_k(b, p.metal, Vector3(0, y + high * 0.72 - 0.1, 0), Vector3(0.035, high * 0.36, 0.035))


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


## A petal or leaf rising from [param foot] towards angle [param a], [param lift] degrees
## over the level.
static func _leaf(b: Dictionary, color: Color, foot: Vector3, a: float, length: float, width: float, lift: float, glow := false) -> void:
	var l := deg_to_rad(lift)
	var y := Vector3(cos(a) * cos(l), sin(l), sin(a) * cos(l))
	var x := Vector3(-sin(a), 0, cos(a))
	var z := x.cross(y).normalized()
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var ring: Array[Vector2] = [Vector2.ZERO, Vector2(-0.36, 0.3), Vector2(-0.5, 0.62), Vector2(0, 1), Vector2(0.5, 0.62), Vector2(0.36, 0.3)]
	var mid := foot + y * length * 0.5 + z * width * 0.22
	for i in ring.size():
		var q := ring[i]
		var r := ring[(i + 1) % ring.size()]
		var v0 := foot + x * q.x * width + y * q.y * length
		var v1 := foot + x * r.x * width + y * r.y * length
		var n := (mid - v0).cross(v1 - v0).normalized()
		var shade := color.lightened(0.1) if i in [2, 3] else color
		for v: Vector3 in [v0, v1, mid]:
			st.set_color(shade)
			st.set_normal(n)
			st.add_vertex(v)
	b[layer + "_count"] += ring.size() * 3


static func _petals(b: Dictionary, color: Color, foot: Vector3, count: int, length: float, width: float, lift: float, turn := 0.0) -> void:
	for k in count:
		_leaf(b, color, foot, TAU * (float(k) + turn) / float(count), length, width, lift)
