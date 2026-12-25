class_name LunarWingArt
extends Node3D

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const SIZE := 0.6
const HEAVEN_SIZE := 0.66
const SHOULDER := GunslingerWingArt.SHOULDER
const ELBOW := GunslingerWingArt.ELBOW
const WRIST := GunslingerWingArt.WRIST

const HAND := Vector3(1.38, 1.62, -0.1)
const TIERS := ["lv100", "star100", "dragon", "heaven"]
const BEAT := [16.0, 18.0, 21.0, 26.0]
const SILVER := Color("f2f5ff")
const MOON := Color("e4ecff")
const VIOLET := Color("9a7aff")
const NIGHT := Color("3a2a78")
const GOLD := Color("ffd86a")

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
	var art := LunarWingArt.new()
	art.tier = p_tier if p_tier in TIERS else "lv100"
	art.name = "Wings_lunar_" + art.tier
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
		mi.set_surface_override_material(0, body_material(tier, still))
		mi.set_surface_override_material(1, GunslingerWingArt.glow_material(still))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		mi.set_meta("side", side)
		_fit.add_child(mi)
		_wings.append(mi)
	var harness := MeshInstance3D.new()
	harness.name = "Harness"
	harness.mesh = harness_mesh(tier)
	harness.set_surface_override_material(0, body_material(tier, still))
	harness.set_surface_override_material(1, GunslingerWingArt.glow_material(still))
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
	harness.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	harness.set_meta("no_outline", true)
	_fit.add_child(harness)
	if tier == "heaven":
		var halo := MeshInstance3D.new()
		halo.name = "Halo"
		halo.mesh = halo_mesh()
		halo.material_override = GunslingerWingArt.glow_material(still)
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


func _place() -> void:
	if _fit == null or _wings.size() < 2:
		return
	var size := (HEAVEN_SIZE if tier == "heaven" else SIZE) * lerpf(1.0, 0.5, fold)
	var amp: float = BEAT[maxi(TIERS.find(tier), 0)]
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 96.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))

const BODY_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform vec4 sheen_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 star_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float sheen = 0.4;
uniform float stars = 0.0;
uniform float motion = 1.0;
// What the feathers turned from the light keep: a clean tint of the pair's own, never grey.
uniform vec3 shade_col = vec3(0.80, 0.77, 0.98);
varying vec3 v_pos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	v_pos = VERTEX;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	// (The left wing is the right one mirrored: the engine's side of its normals is the far one.)
	n *= sign(dot(n, VIEW) + 0.0001);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	float key = smoothstep(-0.3, 0.9, dot(n, normalize(vec3(0.3, 0.8, 0.5))));
	float t = TIME * motion;
	vec3 col = COLOR.rgb * mix(shade_col, vec3(1.0), smoothstep(0.05, 0.6, facing)) * mix(mix(shade_col, vec3(1.0), 0.6), vec3(1.05), key);
	float along = UV.y;
	if (along > 0.0) {
		// The moonlight sheen: a soft band sweeping out along the wing, brightest mid-feather.
		float band = 0.5 + 0.5 * sin(v_pos.x * 2.0 + v_pos.y * 1.3 - t * 1.7);
		col = mix(col, sheen_col.rgb, pow(band, 5.0) * sheen * smoothstep(0.1, 0.6, along));
		if (stars > 0.0) {
			vec2 g = v_pos.xy * 22.0;
			vec2 cell = floor(g);
			float h = hash(cell);
			vec2 off = vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5;
			float r = length(fract(g) - 0.5 - off * 0.55);
			float rw = max(fwidth(r), 0.001);
			float tw = 0.5 + 0.5 * sin(t * (1.5 + h * 3.0) + h * 40.0);
			float s = step(1.0 - stars, h) * (1.0 - smoothstep(0.07, 0.07 + rw * 1.5, r));
			col = mix(col, star_col.rgb, clamp(s * (0.35 + 0.65 * tw) * smoothstep(0.2, 0.7, along), 0.0, 1.0));
		}
	}
	ALBEDO = col;
}
"""


static func body_material(p_tier: String, still := false) -> ShaderMaterial:
	var key := "body_%s_%s" % [p_tier, still]
	if not _mats.has(key):
		if _shader == null:
			_shader = Shader.new()
			_shader.code = BODY_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = _shader
		var look := _look(p_tier if p_tier in TIERS else "lv100")
		mat.set_shader_parameter("sheen_col", look.sheen_col)
		mat.set_shader_parameter("star_col", look.star_col)
		mat.set_shader_parameter("sheen", look.sheen)
		mat.set_shader_parameter("stars", look.stars)
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


static func _look(p_tier: String) -> Dictionary:
	var l := {
		"root": SILVER, "tip": Color("b8a8f0"), "covert": Color("ffffff"), "covert_tip": Color("d8d4fa"),
		"arm": Color("e8ecf6"), "knuckle": Color("c8d0e8"), "crescent": MOON, "quill": Color("dbe8ff"),
		"sheen_col": Color("ffffff"), "sheen": 0.35, "star_col": Color("ffffff"), "stars": 0.0,
		"primaries": 7, "secondaries": 7, "coverts": 1, "length": 1.45, "width": 0.19,
		"mote": MOON, "mote2": VIOLET,
	}
	match p_tier:
		"star100":
			l.tip = VIOLET
			l.covert_tip = Color("c8b8ff")
			l.knuckle = Color("b8a0ff")
			l.quill = Color("e4d8ff")
			l.sheen = 0.5
			l.stars = 0.05
			l.star_col = Color("fff6dc")
			l.primaries = 8
			l.secondaries = 9
			l.coverts = 2
			l.length = 1.6
		"dragon":
			l.root = Color("f4f8f0")
			l.tip = DragonGearData.JADE.lerp(VIOLET, 0.45)
			l.covert = DragonGearData.JADE_LIGHT
			l.covert_tip = DragonGearData.JADE
			l.arm = DragonGearData.GOLD
			l.knuckle = DragonGearData.GOLD
			l.crescent = DragonGearData.GOLD_LIGHT
			l.quill = DragonGearData.GLOW
			l.sheen_col = Color("d8fff0")
			l.sheen = 0.55
			l.stars = 0.04
			l.star_col = DragonGearData.JADE_LIGHT
			l.primaries = 8
			l.secondaries = 9
			l.coverts = 1
			l.length = 1.65
			l.width = 0.2
			l.mote = DragonGearData.GLOW
			l.mote2 = DragonGearData.GOLD
			l["scale"] = DragonGearData.JADE
			l["scale_tip"] = DragonGearData.JADE_LIGHT
		"heaven":
			l.root = Color("fffdf6")
			l.tip = Color("8a64ff")
			l.covert = Color("fffaf0")
			l.covert_tip = Color("e8d8ff")
			l.arm = Star500Gear.PEARL.lerp(Star500Gear.GOLD, 0.45)
			l.knuckle = Star500Gear.GOLD
			l.crescent = Color("fff0b8")
			l.quill = GOLD
			l.sheen_col = Color("fff6dc")
			l.sheen = 0.65
			l.stars = 0.1
			l.star_col = Color("fff2c0")
			l.primaries = 10
			l.secondaries = 11
			l.coverts = 3
			l.length = 1.85
			l.width = 0.21
			l.mote = GOLD
			l.mote2 = Color("d8c8ff")
	return l


static func _arm(s: float) -> Vector3:
	if s <= 1.0:
		return GunslingerWingArt._arm(s)
	return WRIST.lerp(HAND, clampf((s - 1.0) / 0.4, 0.0, 1.0))


static func _hang(s: float) -> Vector3:
	var deg: float
	if s <= 1.0:
		deg = lerpf(-94.0, -60.0, s)
	else:
		deg = lerpf(-60.0, 66.0, clampf((s - 1.0) / 0.4, 0.0, 1.0))
	var a := deg_to_rad(deg)
	return Vector3(cos(a), sin(a), -0.05).normalized()


static func _feather(st: SurfaceTool, base: Vector3, along: Vector3, width: float, root_c: Color, tip_c: Color) -> void:
	var side := along.cross(Vector3.BACK).normalized() * width
	var n := along.cross(side).normalized()
	var pts: Array = []
	for k in 8:
		var t := float(k) / 7.0
		var half := sin(PI * minf(t * 0.85 + 0.12, 1.0)) * (1.0 - t * 0.25) if t > 0.0 else 0.28
		pts.append([base + along * t + side * half * 1.08, base + along * t - side * half * 0.88, t, base + along * t])
	for k in 7:
		var a: Array = pts[k]
		var b: Array = pts[k + 1]
		for v in [[a[0], a[2]], [b[0], b[2]], [b[3], b[2]], [a[0], a[2]], [b[3], b[2]], [a[3], a[2]],
				[a[3], a[2]], [b[3], b[2]], [b[1], b[2]], [a[3], a[2]], [b[1], b[2]], [a[1], a[2]]]:
			var c := root_c.lerp(tip_c, pow(float(v[1]), 1.4))
			GunslingerWingArt._vx(st, v[0], n, c, Vector2(0.0, maxf(float(v[1]), 0.02)))


static func _crescent(st: SurfaceTool, tip: Vector3, along: Vector3, r: float, color: Color, phase: float) -> void:
	var fwd := along.normalized()
	var side := fwd.cross(Vector3.BACK).normalized()
	var centre := tip - fwd * r * 1.05
	var hollow := centre - fwd * r * 0.42
	var segs := 10
	for face in [-1.0, 1.0]:
		var lift := Vector3(0, 0, 0.016 * face)
		var n := Vector3(0, 0, face)
		for i in segs:
			var a0 := deg_to_rad(lerpf(-118.0, 118.0, float(i) / segs))
			var a1 := deg_to_rad(lerpf(-118.0, 118.0, float(i + 1) / segs))
			var o0 := centre + (fwd * cos(a0) + side * sin(a0)) * r + lift
			var o1 := centre + (fwd * cos(a1) + side * sin(a1)) * r + lift
			var i0 := hollow + (fwd * cos(a0) + side * sin(a0)) * r * 0.9 + lift
			var i1 := hollow + (fwd * cos(a1) + side * sin(a1)) * r * 0.9 + lift
			for p in [o0, o1, i1, o0, i1, i0]:
				GunslingerWingArt._vx(st, p, n, color, Vector2(phase, 1.0))


static func wing_mesh(p_tier: String) -> ArrayMesh:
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
	var primaries: int = look.primaries
	var tips: Array = []
	for k in primaries:
		var u := float(k) / float(primaries - 1)
		var s := lerpf(1.4, 1.02, u)
		var base := _arm(s) + Vector3(0, 0, -0.004 * float(k))
		var along := _hang(s) * length * (0.84 + 0.26 * sin(PI * (0.2 + 0.65 * u)))
		_feather(body, base, along, width, look.root, look.tip)
		tips.append([base + along, along, float(k) / float(primaries)])
		if rank >= 1:
			for face in [-1.0, 1.0]:
				GunslingerWingArt._tube(glow, [base + along * 0.08 + Vector3(0, 0, 0.012 * face), base + along * 0.8 + Vector3(0, 0, 0.012 * face)], [0.009, 0.004], look.quill, 3, Vector2(u * 0.6, u * 0.6 + 0.3), 1.0)
	var secondaries: int = look.secondaries
	for k in secondaries:
		var u := float(k) / float(secondaries - 1)
		var s := lerpf(1.0, 0.05, u)
		var base := _arm(s) + Vector3(0, 0, -0.04 - 0.004 * float(k))
		var along := _hang(s) * length * lerpf(0.78, 0.5, u)
		_feather(body, base, along, width * 0.95, look.root, look.tip.lerp(look.root, 0.25))
		tips.append([base + along, along, 0.5 + 0.5 * u])
		if rank >= 1:
			for face in [-1.0, 1.0]:
				GunslingerWingArt._tube(glow, [base + along * 0.1 + Vector3(0, 0, 0.012 * face), base + along * 0.75 + Vector3(0, 0, 0.012 * face)], [0.008, 0.003], look.quill, 3, Vector2(0.4 + 0.5 * u, 0.7 + 0.5 * u), 1.0)
	var r := 0.085 + 0.01 * float(rank)
	for t in tips:
		_crescent(glow, t[0], t[1], r, look.crescent, t[2])
	var rows: int = look.coverts
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face)
		for row in rows:
			var count := 12 - 2 * row
			for k in count:
				var s := lerpf(0.03, 1.36 - 0.12 * float(row), (float(k) + 0.5 * float(row % 2)) / float(count - 1))
				var base := _arm(s) + z * (0.06 + 0.024 * float(row) + 0.003 * float(k))
				var along := _hang(s) * length * (0.36 - 0.07 * float(row))
				_feather(body, base, along, width * (0.82 - 0.08 * float(row)), look.covert, look.covert_tip)
	GunslingerWingArt._tube(body, GunslingerWingArt._trace(func(s: float) -> Vector3: return _arm(s), 0.0, 1.4, 10), [0.07, 0.058, 0.052, 0.048, 0.055, 0.048, 0.042, 0.04, 0.036, 0.03, 0.022], look.arm, 8)
	GunslingerWingArt._ball(body, SHOULDER, 0.11, look.arm)
	GunslingerWingArt._tube(body, [SHOULDER, SHOULDER + Vector3(-0.16, -0.02, 0.06)], [0.1, 0.085], look.arm, 8)
	GunslingerWingArt._ball(body, SHOULDER + Vector3(-0.16, -0.02, 0.06), 0.085, look.arm)
	GunslingerWingArt._ball(body, ELBOW, 0.07, look.knuckle)
	GunslingerWingArt._ball(body, WRIST, 0.066, look.knuckle)
	var gems := 3 + rank
	for k in gems:
		var s := 0.15 + 1.1 * float(k) / float(gems - 1)
		for face in [-1.0, 1.0]:
			GunslingerWingArt._ball(glow, _arm(s) + Vector3(0, 0.02, 0.065 * face), 0.026, look.crescent if k % 2 == 0 else look.mote2, Vector2(float(k) / float(gems), 1.0))
	if rank >= 1:
		for face in [-1.0, 1.0]:
			_crescent(glow, WRIST + Vector3(0.0, 0.2, 0.06 * face), Vector3(0, 1, 0), 0.12, look.crescent, 0.0)
			GunslingerWingArt._ring(glow, WRIST + Vector3(0, 0, 0.07 * face), 0.17, 0.011, look.mote2, 0.2)
		var motes := 8 + 4 * rank
		for k in motes:
			var t: Array = tips[k % tips.size()]
			var at: Vector3 = (t[0] as Vector3) - (t[1] as Vector3).normalized() * 0.05 + Vector3(0, 0, -0.04)
			var seed := fmod(float(k) * 0.618, 1.0)
			GunslingerWingArt._diamond(glow, at, 0.026 + 0.005 * float(rank), look.mote if k % 2 == 0 else look.mote2, seed, 3.0 if p_tier == "dragon" else 2.0)
	if p_tier == "dragon":
		_dragon(body, glow, look)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[p_tier] = mesh
	return mesh


static func _dragon(body: SurfaceTool, glow: SurfaceTool, look: Dictionary) -> void:
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face)
		for k in 12:
			var s := 0.05 + 1.3 * float(k) / 11.0
			var base := _arm(s) + z * 0.1
			var along := (_arm(minf(s + 0.12, 1.4)) - _arm(s)) * 1.2 + _hang(s) * 0.12
			GunslingerWingArt._leaf(body, base, along, 0.06, look.scale, look.scale_tip, face)
	for k in 8:
		var s := 0.08 + 1.2 * float(k) / 7.0
		var at := _arm(s)
		var d := (_arm(minf(s + 0.05, 1.4)) - _arm(maxf(s - 0.05, 0.0))).normalized()
		var up := Vector3(-d.y, d.x, 0.0).normalized()
		var size := 0.14 + 0.14 * sin(PI * clampf(s / 1.3, 0.0, 1.0))
		var mid := at + up * size * 0.6 - d * size * 0.25
		var tip := at + up * size - d * size * 0.65
		GunslingerWingArt._tube(body, [at, mid], [0.032, 0.02], DragonGearData.GOLD, 6)
		GunslingerWingArt._tube(body, [mid, tip], [0.019, 0.002], DragonGearData.JADE, 6)
	for face in [-1.0, 1.0]:
		GunslingerWingArt._ball(glow, WRIST + Vector3(0, 0, 0.08 * face), 0.05, DragonGearData.GLOW, Vector2(0.0, 1.0))


static func harness_mesh(p_tier := "lv100") -> ArrayMesh:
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
				GunslingerWingArt._vx(body, d * flat, (d / flat).normalized(), (look.arm as Color).darkened(0.05))
	_crescent(glow, Vector3(0.0, 0.11, -0.07), Vector3(0, 1, 0), 0.1, look.crescent, 0.0)
	var ring: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		ring.append(Vector3(cos(a) * 0.15, sin(a) * 0.13, -0.075))
	GunslingerWingArt._tube(glow, ring, [0.011], look.mote2, 4, Vector2(0.0, 1.0), 1.0)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


## The ★500's halo: the crescent moon as an arch over the head, its horns down either side
## of the hair, in two hair-fine arches of light with the moon's phases as pearls.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 0.8
	var hollow := Vector3(0.0, -0.13, 0.0)
	var inner := r * 0.87
	var open := GunslingerWingArt.HALO_OPEN
	var segs := 28
	var rim := func(u: float) -> Array:
		var a := deg_to_rad(90.0 + open * u)
		var out := Vector3(cos(a), sin(a), 0) * r
		var low := hollow + Vector3(cos(a), sin(a), 0) * inner
		return [out, out.lerp(low, 1.0 - pow(absf(u), 4.0))]
	for i in segs:
		var p0: Array = rim.call(float(i) / segs * 2.0 - 1.0)
		var p1: Array = rim.call(float(i + 1) / segs * 2.0 - 1.0)
		for p in [p0[0], p1[0], p1[1], p0[0], p1[1], p0[1]]:
			GunslingerWingArt._vx(st, p, Vector3.BACK, GOLD, Vector2(0.0, 0.0))
	GunslingerWingArt._arch(st, r * 1.1, 0.012, Color("fff6dc"), 0.0, 4.0)
	GunslingerWingArt._arch(st, r * 1.2, 0.008, VIOLET, 0.5, 5.0)
	for k in 7:
		var a := PI * 0.5 + deg_to_rad(open - 6.0) * (float(k) / 3.0 - 1.0)
		var at := Vector3(cos(a), sin(a), 0) * r * 1.2
		GunslingerWingArt._ball(st, at, 0.032 if k % 2 == 1 else 0.02, Color("fff6dc") if k % 2 == 1 else Color("d8c8ff"), Vector2(float(k) / 8.0, 5.0))
	var mesh := st.commit()
	_meshes["halo"] = mesh
	return mesh
