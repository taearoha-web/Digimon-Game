class_name MechanicWingArt
extends Node3D

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const SIZE := 0.6
const STAR_SIZE := 0.66
## The pairs above 100 stars (CLOCKWORK), drawn at the hero's own size.
const CLOCKWORK := preload("res://characters/regalia/wings/clockwork_wings.gd")
const GREAT := {"dragon": 0.78, "heaven": 0.8}
const SHOULDER := GunslingerWingArt.SHOULDER
const ELBOW := GunslingerWingArt.ELBOW
const WRIST := GunslingerWingArt.WRIST
const TIERS := ["lv100", "star100", "dragon", "heaven"]
const BEAT := [15.0, 17.0, 20.0, 24.0]
const BRASS := Color("d0a048")
const COPPER := Color("b8683a")
const STEEL := Color("6e747e")
const FURNACE := Color("ff8a2a")
const STEAM := Color("f4efe6")
const GOLD := Color("ffd060")

const HALO_AT := Vector3(0.0, 1.2, -0.55)

@export var beat := 0.0:
	set(value):
		beat = value
		_place()
@export var fold := 0.0:
	set(value):
		fold = value
		_place()
@export var air := 0.0:
	set(value):
		air = value
		_place()

var tier := "lv100"
var _fit: Node3D
var _wings: Array[Node3D] = []
static var _meshes := {}
static var _mats := {}
static var _shader: Shader


static func build(p_tier: String, light := false) -> Node3D:
	var art := MechanicWingArt.new()
	art.tier = p_tier if p_tier in TIERS else "lv100"
	art.name = "Wings_mechanic_" + art.tier
	art._make(light)
	return art


static func build_icon_node(p_tier: String) -> Node3D:
	var holder := Node3D.new()
	var wings := build(p_tier, true)
	wings.rotation_degrees = Vector3(0, 180, 0)
	var halo := wings.find_child("Halo", true, false)
	if halo:
		halo.free()
	holder.add_child(wings)
	if GREAT.has(p_tier):
		holder.set_meta("zoom", 1.12)
	else:
		holder.set_meta("frame", Vector3(0.0, 0.8, 1.72))
	return holder


func _make(light: bool) -> void:
	var still := light or GameSettings.quality == 0
	_fit = Node3D.new()
	_fit.name = "Fit"
	_fit.scale = Vector3.ONE * FIT
	_fit.position = BACK
	add_child(_fit)
	for side in [1.0, -1.0]:
		var mi := MeshInstance3D.new()
		mi.name = "Wing" + ("L" if side > 0.0 else "R")
		mi.mesh = wing_mesh(tier)
		_dress(mi, still)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		mi.set_meta("side", side)
		_fit.add_child(mi)
		_wings.append(mi)
	var harness := MeshInstance3D.new()
	harness.name = "Harness"
	harness.mesh = harness_mesh(tier)
	_dress(harness, still)
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
	harness.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	harness.set_meta("no_outline", true)
	_fit.add_child(harness)
	if tier == "heaven":
		var halo := MeshInstance3D.new()
		halo.name = "Halo"
		halo.mesh = halo_mesh()
		halo.set_surface_override_material(0, body_material(tier, still))
		halo.set_surface_override_material(1, GunslingerWingArt.glow_material(still))
		halo.position = HALO_AT
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.set_meta("no_outline", true)
		_fit.add_child(halo)
	if not light and (tier == "heaven" or tier == "dragon"):
		var aura := MeshInstance3D.new()
		aura.name = "Aura"
		aura.mesh = GunslingerWingArt.aura_mesh(tier)
		aura.material_override = GunslingerWingArt.aura_material(still)
		aura.position = HALO_AT + Vector3(0, 0.0, 0.04) if tier == "heaven" else Vector3(0, 0.62, -0.5)
		aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aura.set_meta("no_outline", true)
		_fit.add_child(aura)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


## The great pairs keep the regalia's shared solid; the others wear the steel's own shader.
func _dress(mi: MeshInstance3D, still: bool) -> void:
	if not GREAT.has(tier):
		mi.set_surface_override_material(0, body_material(tier, still))
	mi.set_surface_override_material(1, GunslingerWingArt.glow_material(still))


func _place() -> void:
	if _fit == null or _wings.size() < 2:
		return
	var size := float(GREAT.get(tier, STAR_SIZE if tier == "star100" else SIZE)) * lerpf(1.0, 0.5, fold)
	var amp: float = BEAT[maxi(TIERS.find(tier), 0)]
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 96.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


static func body_material(p_tier: String, still := false) -> ShaderMaterial:
	var key := "body_%s_%s" % [p_tier, still]
	if not _mats.has(key):
		if _shader == null:
			_shader = Shader.new()
			_shader.code = LunarWingArt.BODY_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = _shader
		var look := _look(p_tier if p_tier in TIERS else "lv100")
		mat.set_shader_parameter("sheen_col", look.sheen_col)
		mat.set_shader_parameter("star_col", look.hub)
		mat.set_shader_parameter("sheen", look.sheen)
		mat.set_shader_parameter("stars", 0.0)
		mat.set_shader_parameter("shade_col", Vector3(0.96, 0.80, 0.62))
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


static func _look(p_tier: String) -> Dictionary:
	var l := {
		"root": Color("5c6674"), "tip": Color("d4dce6"), "plate": COPPER, "plate_tip": Color("e09a50"),
		"arm": BRASS, "gear": BRASS, "hub": FURNACE, "seam": Color("3a3438"), "rivet": Color("e8c070"),
		"piston": Color("4a4e56"), "rod": Color("d8dce4"), "spark": Color("ffb040"), "steam": STEAM,
		"sheen_col": Color("ffd8a0"), "sheen": 0.3, "glow_seams": false, "pistons": 1,
		"primaries": 7, "secondaries": 7, "plates": 2, "length": 1.45, "width": 0.25,
		"edge": Color("e0a848"), "jets": 0,
	}
	match p_tier:
		"star100":
			l.root = Color("8a3a1c")
			l.tip = Color("ffb648")
			l.plate = Color("8a94a4")
			l.plate_tip = Color("eef4fa")
			l.gear = Color("f0b840")
			l.arm = Color("e0a438")
			l.edge = Color("fff0c0")
			l.jets = 3
			l.sheen = 0.42
			l.glow_seams = true
			l.seam = Color("fff0b0")
			l.pistons = 2
			l.primaries = 9
			l.secondaries = 9
			l.plates = 3
			l.length = 1.75
			l.width = 0.27
		"heaven":
			# (Its halo's steel alone: the pair itself is CLOCKWORK's.)
			l.hub = Color("ffa040")
			l.sheen_col = Color("fff2d0")
			l.sheen = 0.55
	return l


static func _blade(st: SurfaceTool, base: Vector3, along: Vector3, width: float, root_c: Color, tip_c: Color) -> void:
	var side := along.cross(Vector3.BACK).normalized() * width * 0.5
	var n := along.cross(side).normalized()
	var rows := [[0.0, 0.7, 0.7], [0.15, 1.0, 1.0], [0.72, 1.0, 1.05], [0.88, 0.55, 1.0], [1.0, -0.2, 0.2]]
	for k in rows.size() - 1:
		var a: Array = rows[k]
		var b: Array = rows[k + 1]
		var a0 := base + along * float(a[0]) + side * float(a[1])
		var a1 := base + along * float(a[0]) - side * float(a[2])
		var b0 := base + along * float(b[0]) + side * float(b[1])
		var b1 := base + along * float(b[0]) - side * float(b[2])
		var ca := root_c.lerp(tip_c, pow(float(a[0]), 1.3))
		var cb := root_c.lerp(tip_c, pow(float(b[0]), 1.3))
		for v in [[a0, ca, a[0]], [b0, cb, b[0]], [b1, cb, b[0]], [a0, ca, a[0]], [b1, cb, b[0]], [a1, ca, a[0]]]:
			GunslingerWingArt._vx(st, v[0], n, v[1], Vector2(0.0, maxf(float(v[2]), 0.02)))


static func _strip(st: SurfaceTool, a: Vector3, b: Vector3, w: float, color: Color, lift: float, uv := Vector2.ZERO) -> void:
	for face in [-1.0, 1.0]:
		var n := Vector3(0, 0, face)
		var side := (b - a).cross(n).normalized() * w * 0.5
		var off := n * lift
		for p in [a + side + off, b + side + off, b - side + off, a + side + off, b - side + off, a - side + off]:
			GunslingerWingArt._vx(st, p, n, color, uv)


static func _gear(st: SurfaceTool, at: Vector3, r: float, teeth: int, thick: float, color: Color, uv := Vector2.ZERO) -> void:
	var outline: Array = []
	for k in teeth:
		var a := TAU * float(k) / float(teeth)
		var step := TAU / float(teeth)
		for q in [[0.0, 0.8], [0.12, 1.0], [0.38, 1.0], [0.5, 0.8]]:
			var ang := a + step * float(q[0])
			outline.append(Vector2(cos(ang), sin(ang)) * r * float(q[1]))
		var ang2 := a + step * 0.75
		outline.append(Vector2(cos(ang2), sin(ang2)) * r * 0.8)
	var count := outline.size()
	var dark := color.darkened(0.18)
	for face in [-1.0, 1.0]:
		var n := Vector3(0, 0, face)
		var z := Vector3(0, 0, face * thick * 0.5)
		for k in count:
			var p0: Vector2 = outline[k]
			var p1: Vector2 = outline[(k + 1) % count]
			for p in [at + z, at + z + Vector3(p0.x, p0.y, 0), at + z + Vector3(p1.x, p1.y, 0)]:
				GunslingerWingArt._vx(st, p, n, color, uv)
	for k in count:
		var p0: Vector2 = outline[k]
		var p1: Vector2 = outline[(k + 1) % count]
		var n := Vector3(p0.x + p1.x, p0.y + p1.y, 0).normalized()
		var f := Vector3(0, 0, thick * 0.5)
		var q0 := at + Vector3(p0.x, p0.y, 0)
		var q1 := at + Vector3(p1.x, p1.y, 0)
		for p in [q0 + f, q1 + f, q1 - f, q0 + f, q1 - f, q0 - f]:
			GunslingerWingArt._vx(st, p, n, dark, uv)


static func _joint(body: SurfaceTool, glow: SurfaceTool, at: Vector3, r: float, teeth: int, look: Dictionary, phase: float, lift: float) -> void:
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face * lift)
		_gear(body, at + z, r, teeth, 0.04, look.gear)
		var top := z + Vector3(0, 0, face * 0.025)
		for k in 3:
			var a := PI * float(k) / 3.0
			var d := Vector3(cos(a), sin(a), 0) * r * 0.62
			GunslingerWingArt._tube(body, [at + top - d, at + top + d], [r * 0.08], (look.gear as Color).darkened(0.35), 4)
		GunslingerWingArt._ball(body, at + top, r * 0.34, (look.gear as Color).darkened(0.4))
		GunslingerWingArt._ball(glow, at + top + Vector3(0, 0, face * 0.02), r * 0.22, look.hub, Vector2(phase, 1.0))


static func wing_mesh(p_tier: String) -> ArrayMesh:
	if GREAT.has(p_tier):
		return _great("wing", p_tier)
	if _meshes.has(p_tier):
		return _meshes[p_tier]
	var look := _look(p_tier)
	var rank := TIERS.find(p_tier)
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length: float = look.length
	var width: float = look.width
	var seams: bool = look.glow_seams
	var tips: Array = []
	var primaries: int = look.primaries
	var secondaries: int = look.secondaries
	var blades: Array = []
	for k in primaries:
		var u := float(k) / float(primaries - 1)
		var s := lerpf(1.4, 1.02, u)
		var along := LunarWingArt._hang(s) * length * (0.84 + 0.26 * sin(PI * (0.2 + 0.65 * u)))
		blades.append([LunarWingArt._arm(s) + Vector3(0, 0, -0.004 * float(k)), along, width, u * 0.5, look.root, look.tip])
	for k in secondaries:
		var u := float(k) / float(secondaries - 1)
		var s := lerpf(1.0, 0.05, u)
		var along := LunarWingArt._hang(s) * length * lerpf(0.78, 0.5, u)
		blades.append([LunarWingArt._arm(s) + Vector3(0, 0, -0.04 - 0.004 * float(k)), along, width * 1.05, 0.5 + 0.5 * u, look.root, (look.tip as Color).lerp(look.root, 0.3)])
	for bl in blades:
		var base: Vector3 = bl[0]
		var along: Vector3 = bl[1]
		var w: float = bl[2]
		if look.has("edge"):
			# The blade on both sides of a wider one, its bright bevel showing all round it.
			for z: float in [-0.003, 0.003]:
				_blade(body, base + Vector3(0, 0, z), along, w, bl[4], bl[5])
			_blade(body, base + along * 0.03, along * 1.05, w * 1.3, (look.edge as Color).darkened(0.25), look.edge)
		else:
			_blade(body, base, along, w, bl[4], bl[5])
		var a := base + along * 0.1
		var b := base + along * 0.8
		if seams:
			_strip(glow, a, b, w * 0.12, look.seam, 0.008, Vector2(float(bl[3]), 1.0))
		else:
			_strip(body, a, b, w * 0.1, look.seam, 0.006)
		var side := along.cross(Vector3.BACK).normalized() * w * 0.26
		for face in [-1.0, 1.0]:
			for sd in ([-1.0, 1.0] if not look.has("edge") else []):
				GunslingerWingArt._ball(body, base + along * 0.08 + side * sd + Vector3(0, 0, 0.008 * face), 0.018, look.rivet)
		tips.append([base + along, along, float(bl[3])])
	var rows: int = look.plates
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face)
		for row in rows:
			var count := 11 - 2 * row
			for k in count:
				var s := lerpf(0.03, 1.36 - 0.12 * float(row), (float(k) + 0.5 * float(row % 2)) / float(count - 1))
				var base := LunarWingArt._arm(s) + z * (0.06 + 0.024 * float(row) + 0.003 * float(k))
				var along := LunarWingArt._hang(s) * length * (0.32 - 0.06 * float(row))
				var plate_c: Color = (look.plate as Color).lerp(look.plate_tip, 0.25 * float(row))
				GunslingerWingArt._leaf(body, base, along, width * (0.85 - 0.08 * float(row)), plate_c, look.plate_tip, face)
				if not look.has("edge"):
					GunslingerWingArt._ball(body, base + along * 0.55 + z * 0.02, 0.016, look.rivet)
	GunslingerWingArt._tube(body, GunslingerWingArt._trace(func(s: float) -> Vector3: return LunarWingArt._arm(s), 0.0, 1.4, 10), [0.08, 0.068, 0.06, 0.056, 0.062, 0.055, 0.05, 0.046, 0.042, 0.036, 0.028], look.arm, 8)
	GunslingerWingArt._tube(body, [SHOULDER, SHOULDER + Vector3(-0.16, -0.02, 0.06)], [0.11, 0.095], look.arm, 8)
	GunslingerWingArt._ball(body, SHOULDER + Vector3(-0.16, -0.02, 0.06), 0.095, look.arm)
	var lift := 0.09 + 0.024 * float(rows)
	var big := 1.0 if not look.has("edge") else (1.12 if rank == 0 else 1.34)
	_joint(body, glow, SHOULDER, 0.24 * big, 12, look, 0.0, lift)
	_joint(body, glow, ELBOW, 0.19 * big, 10, look, 0.33, lift)
	_joint(body, glow, WRIST, 0.16 * big, 9, look, 0.66, lift)
	for k in int(look.jets):
		# Thrusters along the arm, their fire streaming between the blades.
		var s: float = [0.3, 0.72, 1.16][k]
		var from := LunarWingArt._arm(s) + Vector3(0, 0, -0.16)
		var along := LunarWingArt._hang(s)
		var from2 := from + along * 0.34
		GunslingerWingArt._tube(body, [from, from + along * 0.1, from + along * 0.26, from2], [0.05, 0.085, 0.07, 0.1], look.piston, 8)
		GunslingerWingArt._tube(body, [from + along * 0.29, from + along * 0.35], [0.108, 0.112], look.gear, 8)
		GunslingerWingArt._tube(glow, [from2, from2 + along * 0.16, from2 + along * 0.42, from2 + along * 0.8], [0.08, 0.098, 0.055, 0.004], look.hub, 7, Vector2(float(k) / 3.0, 0.0), 0.0)
		GunslingerWingArt._tube(glow, [from2, from2 + along * 0.14, from2 + along * 0.42], [0.045, 0.05, 0.004], look.seam, 6, Vector2(float(k) / 3.0, 0.0), 0.0)
	var pistons: int = look.pistons
	for k in pistons:
		for face in [-1.0, 1.0]:
			var a := LunarWingArt._arm(0.2 + 0.52 * float(k)) + Vector3(0, -0.1, face * lift * 0.85)
			var b := LunarWingArt._arm(0.62 + 0.5 * float(k)) + Vector3(0, -0.08, face * lift * 0.85)
			var mid := a.lerp(b, 0.55)
			GunslingerWingArt._tube(body, [a, mid], [0.034], look.piston, 6)
			GunslingerWingArt._tube(body, [mid, b], [0.017], look.rod, 6)
			GunslingerWingArt._ball(body, a, 0.04, look.gear)
			GunslingerWingArt._ball(body, b, 0.03, look.gear)
	var vent := SHOULDER + Vector3(0.14, 0.16, -0.06)
	GunslingerWingArt._tube(body, [vent, vent + Vector3(-0.04, 0.16, -0.02)], [0.04, 0.035], look.piston, 6)
	GunslingerWingArt._tube(body, [vent + Vector3(-0.04, 0.16, -0.02), vent + Vector3(-0.044, 0.19, -0.022)], [0.05], look.gear, 6)
	var puffs := 4 + 2 * rank
	for k in puffs:
		GunslingerWingArt._diamond(glow, vent + Vector3(-0.045, 0.2, -0.02), 0.03, look.spark, fmod(float(k) * 0.618, 1.0), 3.0)
	if rank >= 1:
		var sparks := 6 + 3 * rank
		for k in sparks:
			var t: Array = tips[k % tips.size()]
			var at: Vector3 = (t[0] as Vector3) - (t[1] as Vector3).normalized() * 0.06 + Vector3(0, 0, -0.04)
			GunslingerWingArt._diamond(glow, at, 0.022 + 0.004 * float(rank), look.spark, fmod(float(k) * 0.618, 1.0), 2.0)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[p_tier] = mesh
	return mesh


static func _great(part: String, p_tier: String) -> ArrayMesh:
	var key := "clockwork|%s|%s" % [part, p_tier]
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		if part == "clasp":
			CLOCKWORK.clasp(b, p_tier)
		elif p_tier == "dragon":
			CLOCKWORK.dragon(b)
		else:
			CLOCKWORK.heaven(b)
		StarGearArt._store(key, b)
	return StarGearArt._cache[key]


static func harness_mesh(p_tier := "lv100") -> ArrayMesh:
	if GREAT.has(p_tier):
		return _great("clasp", p_tier)
	var key := "harness_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var look := _look(p_tier)
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 6
	var sides := 16
	var flat := Vector3(0.19, 0.17, 0.08)
	for i in rows:
		var t0 := PI * float(i) / rows
		var t1 := PI * float(i + 1) / rows
		for j in sides:
			var p0 := TAU * float(j) / sides
			var p1 := TAU * float(j + 1) / sides
			for q in [[t0, p0], [t1, p0], [t1, p1], [t0, p0], [t1, p1], [t0, p1]]:
				var d := Vector3(sin(q[0]) * cos(q[1]), cos(q[0]), sin(q[0]) * sin(q[1]))
				GunslingerWingArt._vx(body, d * flat, (d / flat).normalized(), look.piston)
	_gear(body, Vector3(0, 0.02, -0.075), 0.13, 10, 0.03, look.gear)
	GunslingerWingArt._ball(glow, Vector3(0, 0.02, -0.095), 0.055, look.hub, Vector2(0.0, 1.0))
	for k in 3:
		var y := -0.02 + 0.04 * float(k - 1)
		GunslingerWingArt._tube(body, [Vector3(-0.045, 0.02 + y, -0.11), Vector3(0.045, 0.02 + y, -0.11)], [0.008], look.piston, 4)
	for k in 8:
		var a := TAU * float(k) / 8.0
		GunslingerWingArt._ball(body, Vector3(cos(a) * 0.165, sin(a) * 0.15, -0.035), 0.016, look.rivet)
	for sx in [-1.0, 1.0]:
		var base := Vector3(sx * 0.09, 0.12, -0.02)
		GunslingerWingArt._tube(body, [base, base + Vector3(sx * 0.02, 0.12, -0.02)], [0.028, 0.024], look.piston, 6)
		GunslingerWingArt._tube(body, [base + Vector3(sx * 0.02, 0.12, -0.02), base + Vector3(sx * 0.022, 0.145, -0.022)], [0.036], look.gear, 6)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


## The ★500's halo: the great gear of the sky as an open arch round the head, a small gear
## with the furnace's heart meshed into its top.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 0.92
	_rim(glow, r, r * 0.86, 24, GOLD, Vector2(0.0, 4.0), GunslingerWingArt.HALO_OPEN)
	GunslingerWingArt._arch(glow, r * 0.81, 0.012, Color("fff0c0"), 0.0, 4.0)
	var top := Vector3(0, r * 0.93, -0.03)
	_rim(glow, 0.2, 0.13, 10, Color("ffb040"), Vector2(0.0, 0.0), 180.0, top)
	for k in 5:
		var a := TAU * float(k) / 5.0 + PI * 0.5
		GunslingerWingArt._tube(glow, [top, top + Vector3(cos(a), sin(a), 0) * 0.14], [0.014], Color("ffc070"), 4)
	GunslingerWingArt._ball(body, top, 0.08, Star500Gear.GOLD.darkened(0.2))
	GunslingerWingArt._ball(glow, top + Vector3(0, 0, -0.03), 0.06, FURNACE, Vector2(0.0, 0.0))
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes["halo"] = mesh
	return mesh


static func _rim(st: SurfaceTool, r: float, inner: float, teeth: int, color: Color, uv: Vector2, open := 180.0, at := Vector3.ZERO) -> void:
	var segs := teeth * 4
	for k in segs:
		var mid := absf(wrapf(360.0 * (float(k) + 0.5) / float(segs) - 90.0, -180.0, 180.0))
		if mid > open:
			continue
		var a0 := TAU * float(k) / float(segs)
		var a1 := TAU * float(k + 1) / float(segs)
		var tooth := (k % 4) in [1, 2]
		var outer := r if tooth else r * 0.9
		var d0 := Vector3(cos(a0), sin(a0), 0)
		var d1 := Vector3(cos(a1), sin(a1), 0)
		for face in [-1.0, 1.0]:
			var n := Vector3(0, 0, face)
			var z := at + n * 0.012
			for p in [d0 * inner + z, d0 * outer + z, d1 * outer + z, d0 * inner + z, d1 * outer + z, d1 * inner + z]:
				GunslingerWingArt._vx(st, p, n, color, uv)
