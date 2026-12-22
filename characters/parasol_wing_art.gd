class_name ParasolWingArt
extends Node3D
## The umbrella mage's wings (every tier but the Chaturapak's, ChaturWingArt): silk parasol
## fans. Each wing is a great fan of canopy panels stretched between gold ribs from a hub at
## the wrist, a second fan falling from the elbow and a small open parasol at the hub; the
## panels are pleated and scalloped like a Bo Sang umbrella's, painted with a flower each and
## hemmed in gold, and a prismatic light sweeps out over them.
##   lv100    vermilion to cream, bamboo ribs
##   star100  a wider fan, a petal ruff over the hub, drifting petals
##   dragon   gold ribs, a jade hem, jade scales down the arm
##   heaven   two tiers of pearl silk (ฉัตรสวรรค์), a turning parasol halo and a gold glow
## Two surfaces a wing (silk and light) from cached meshes, shared materials; the wing clips
## (DragonWingArt._clips) drive beat, fold and air as they do every pair.

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const SIZE := 0.6
const HEAVEN_SIZE := 0.64
const TIERS := ["lv100", "star100", "dragon", "heaven"]
const BEAT := [15.0, 17.0, 19.0, 22.0]
const ELBOW := Vector3(0.36, 0.2, -0.05)
const HUB := Vector3(0.62, 0.66, -0.12)
const VERMILION := Color("f0485a")
const PETAL := Color("ff9ab8")
const CREAM := Color("fff4e8")
const GOLD := Color("ffd878")
const BAMBOO := Color("d9a45c")
const SKY := Color("7ad8ff")
const VIOLET := Color("b48aff")
const HALO_AT := Vector3(0.0, 0.98, -0.62)
## Panel grid: along the ribs and across.
const ALONG := 7
const ACROSS := 4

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
	var art := ParasolWingArt.new()
	art.tier = p_tier if p_tier in TIERS else "lv100"
	art.name = "Wings_parasol_" + art.tier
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
	holder.set_meta("frame", Vector3(0.0, 0.78, 1.72))
	return holder


func _make(light: bool) -> void:
	var still := light or GameSettings.quality == 0
	_fit = Node3D.new()
	_fit.name = "Fit"
	_fit.scale = Vector3.ONE * FIT
	_fit.position = BACK
	add_child(_fit)
	for side in [1.0, -1.0]:
		var mi := _part("Wing" + ("L" if side > 0.0 else "R"), wing_mesh(tier), still)
		mi.set_meta("side", side)
		_wings.append(mi)
	var harness := _part("Harness", harness_mesh(tier), still)
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
	if tier == "heaven":
		var halo := MeshInstance3D.new()
		halo.name = "Halo"
		halo.mesh = halo_mesh()
		halo.material_override = GunslingerWingArt.glow_material(still)
		halo.position = HALO_AT
		_dress(halo)
	if not light and tier in ["dragon", "heaven"]:
		var aura := MeshInstance3D.new()
		aura.name = "Aura"
		aura.mesh = GunslingerWingArt.aura_mesh(tier)
		aura.material_override = GunslingerWingArt.aura_material(still)
		aura.position = HALO_AT + Vector3(0, 0, 0.04) if tier == "heaven" else Vector3(0, 0.25, -0.5)
		_dress(aura)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


func _part(part: String, mesh: ArrayMesh, still: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part
	mi.mesh = mesh
	mi.set_surface_override_material(0, silk_material(tier, still))
	mi.set_surface_override_material(1, GunslingerWingArt.glow_material(still))
	_dress(mi)
	return mi


func _dress(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_outline", true)
	_fit.add_child(mi)


func _place() -> void:
	if _fit == null or _wings.size() < 2:
		return
	var size := (HEAVEN_SIZE if tier == "heaven" else SIZE) * lerpf(1.0, 0.62, fold)
	var amp: float = BEAT[maxi(TIERS.find(tier), 0)]
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 4.0 - 92.0 * fold)))
	# Folding also draws the fan's ribs together, as an umbrella closes.
	var across := Basis(Vector3.BACK, PI * 0.25) * Basis.from_scale(Vector3(1.0, lerpf(1.0, 0.5, fold), 1.0)) * Basis(Vector3.BACK, -PI * 0.25)
	open = open * across * Basis.from_scale(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


## Vertex colour shaded soft; where UV2.y is 1 the point is on a canopy panel (UV.x across,
## UV.y out from the hub, UV2.x the panel's own number) and gets its painted silk.
const SILK_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform vec4 hem_col : source_color = vec4(1.0, 0.85, 0.47, 1.0);
uniform vec4 flower_col : source_color = vec4(1.0);
uniform vec4 heart_col : source_color = vec4(1.0, 0.85, 0.47, 1.0);
uniform float prism = 0.3;
uniform float motion = 1.0;
varying float v_out;

// One five-petalled flower of radius r: x the petals, y the heart.
vec2 flower(vec2 p, float r, float turn) {
	float d = length(p) / r;
	float a = atan(p.x, p.y) + turn;
	float edge = 0.62 + 0.38 * sqrt(abs(cos(a * 2.5)));
	float w = max(fwidth(d), 0.01) * 1.2;
	return vec2(1.0 - smoothstep(edge - w, edge + w, d), 1.0 - smoothstep(0.24 - w, 0.24 + w, d));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(abs(dot(n, normalize(VIEW))), 0.0, 1.0);
	vec3 col = COLOR.rgb * mix(0.78, 1.0, smoothstep(0.05, 0.6, facing));
	if (UV2.y > 0.5) {
		float t = TIME * motion;
		float y = UV.y;
		float x = UV.x - 0.5;
		// Pleats: each panel lit on one side of its fold.
		col *= 0.9 + 0.13 * smoothstep(0.0, 1.0, UV.x);
		vec2 p = vec2(x * y * 0.62, y - 0.66);
		vec2 f = flower(p, 0.14, UV2.x * 1.7);
		vec2 g = flower(p - vec2(0.055 * (mod(UV2.x, 2.0) * 2.0 - 1.0), -0.21), 0.062, UV2.x);
		col = mix(col, flower_col.rgb, max(f.x, g.x) * 0.92);
		col = mix(col, heart_col.rgb, max(f.y, g.y));
		float w = max(fwidth(y), 0.002);
		float hem = smoothstep(0.915 - w, 0.915 + w, y) + (smoothstep(0.865 - w, 0.865 + w, y) - smoothstep(0.88 - w, 0.88 + w, y))
				+ (smoothstep(0.2 - w, 0.2 + w, y) - smoothstep(0.235 - w, 0.235 + w, y));
		col = mix(col, hem_col.rgb, clamp(hem, 0.0, 1.0));
		// Prismatic light: a rainbow band running out over the silk.
		float run = fract(y * 0.55 + x * 0.12 + UV2.x * 0.035 - t * 0.16);
		float band = smoothstep(0.0, 0.16, run) * (1.0 - smoothstep(0.16, 0.42, run));
		vec3 rainbow = 0.62 + 0.38 * cos(6.2832 * (run * 2.6 + vec3(0.0, 0.33, 0.67)));
		col = mix(col, rainbow, band * prism * smoothstep(0.12, 0.7, y));
	}
	ALBEDO = col;
}
"""


static func silk_material(p_tier: String, still := false) -> ShaderMaterial:
	var key := "silk_%s_%s" % [p_tier, still]
	if not _mats.has(key):
		if _shader == null:
			_shader = Shader.new()
			_shader.code = SILK_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = _shader
		var look := _look(p_tier)
		for param in ["hem_col", "flower_col", "heart_col", "prism"]:
			mat.set_shader_parameter(param, look[param])
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


## A tier's silk (hub, middle, edge), metal and light, and its fans' ribs.
static func _look(p_tier: String) -> Dictionary:
	var l := {
		"silk": [Color("d8304a"), Color("f7667e"), Color("ffc4d0")], "rib": BAMBOO, "knuckle": GOLD, "arm": Color("a8283e"),
		"hem_col": GOLD, "flower_col": Color("fffaf4"), "heart_col": Color("ffc93c"), "prism": 0.3,
		"panels": 6, "low": 3, "length": 1.62, "mote": PETAL, "mote2": CREAM, "tassel": Color("e0344e"),
	}
	match p_tier:
		"star100":
			l.silk = [Color("c01e46"), Color("ff6f94"), Color("ffe2ea")]
			l.rib = GOLD
			l.arm = Color("e8b85a")
			l.prism = 0.5
			l.panels = 7
			l.low = 4
			l.length = 1.78
			l.mote = Color("ffb8cc")
		"dragon":
			l.silk = [Color("7a1430"), Color("e83a50"), Color("ffb090")]
			l.rib = DragonGearData.GOLD
			l.knuckle = DragonGearData.GOLD_LIGHT
			l.arm = DragonGearData.GOLD
			l.hem_col = DragonGearData.JADE
			l.flower_col = Color("ffe9a8")
			l.heart_col = Color("e0344e")
			l.prism = 0.4
			l.panels = 7
			l.low = 4
			l.length = 1.86
			l.mote = DragonGearData.GLOW
			l.mote2 = DragonGearData.GOLD_LIGHT
			l.tassel = DragonGearData.JADE
		"heaven":
			l.silk = [Color("ff8aa8"), Color("ffe6ec"), Color("fffdf6")]
			l.rib = Star500Gear.GOLD
			l.knuckle = Color("fff0b8")
			l.arm = Star500Gear.GOLD
			l.hem_col = Color("ffcf5a")
			l.flower_col = Color("ff6f94")
			l.heart_col = Color("ffe07a")
			l.prism = 0.75
			l.panels = 8
			l.low = 5
			l.length = 1.95
			l.mote = Color("ffc0d4")
			l.mote2 = GOLD
			l.tassel = Color("ff8aa8")
	return l


## A point [param u] of the way out along a rib leaving [param hub] at [param deg], arched
## forward like an umbrella's.
static func _rib(hub: Vector3, deg: float, length: float, u: float, dome: float) -> Vector3:
	var a := deg_to_rad(deg)
	return hub + Vector3(cos(a), sin(a), 0) * length * sin(u * 1.35) / sin(1.35) + Vector3(0, 0, dome * length * (1.0 - cos(u * 1.35)))


## A fan of [param n] panels from [param from] to [param to] degrees; [param reach] gives a
## rib's length by its share of the way (0 leading, 1 trailing).
static func _fan(body: SurfaceTool, glow: SurfaceTool, look: Dictionary, hub: Vector3, from: float, to: float, n: int, reach: Callable, rib_r: float, seed := 0, dome := 0.16) -> Array:
	var silk: Array = look.silk
	var tips := []
	for i in n:
		var a0 := lerpf(from, to, float(i) / n)
		var a1 := lerpf(from, to, float(i + 1) / n)
		var l0: float = reach.call(float(i) / n)
		var l1: float = reach.call(float(i + 1) / n)
		var grid := []
		for u_i in ALONG + 1:
			var row := []
			for t_i in ACROSS + 1:
				var t := float(t_i) / ACROSS
				var bow := sin(PI * t)
				var u := float(u_i) / ALONG * (1.0 - 0.085 * bow)
				var at := _rib(hub, lerpf(a0, a1, t), lerpf(l0, l1, t), u, dome)
				row.append(at + Vector3(0, 0, 0.07 * bow * float(u_i) / ALONG))
			grid.append(row)
		var id := float(i + seed)
		for u_i in ALONG:
			for t_i in ACROSS:
				var quad := [[u_i, t_i], [u_i + 1, t_i], [u_i + 1, t_i + 1], [u_i, t_i], [u_i + 1, t_i + 1], [u_i, t_i + 1]]
				var e0: Vector3 = grid[u_i + 1][t_i] - grid[u_i][t_i + 1]
				var e1: Vector3 = grid[u_i + 1][t_i + 1] - grid[u_i][t_i]
				var normal := e0.cross(e1).normalized()
				for q in quad:
					var v := float(q[0]) / ALONG
					var c: Color = (silk[0] as Color).lerp(silk[1], v / 0.5) if v < 0.5 else (silk[1] as Color).lerp(silk[2], (v - 0.5) / 0.5)
					GunslingerWingArt._vx(body, grid[q[0]][q[1]], normal, c, Vector2(float(q[1]) / ACROSS, maxf(v, 0.001)), Vector2(id, 1.0))
	for i in n + 1:
		var share := float(i) / n
		var deg := lerpf(from, to, share)
		var length: float = reach.call(share)
		var path := []
		for k in 6:
			path.append(_rib(hub, deg, length * 1.02, float(k) / 5.0, dome))
		var lead := 1.5 if i == 0 else 1.0
		GunslingerWingArt._tube(body, path, [rib_r * 1.5 * lead, rib_r * 1.2 * lead, rib_r * lead, rib_r * lead, rib_r * 0.8, rib_r * 0.6], look.rib, 5)
		var tip: Vector3 = path[5]
		GunslingerWingArt._ball(glow, tip, rib_r * 1.9, look.knuckle, Vector2(share, 1.0))
		tips.append([tip, deg])
	return tips


## A whole open parasol seen from above, lying in the wing's plane and facing [param face].
static func _canopy(body: SurfaceTool, look: Dictionary, at: Vector3, r: float, n: int, face: float, seed := 0) -> void:
	var silk: Array = look.silk
	for i in n:
		for step in 2:
			var a0 := TAU * (float(i) + 0.5 * step) / n
			var a1 := TAU * (float(i) + 0.5 * (step + 1)) / n
			var r0 := r * (1.0 if step == 0 else 0.88)
			var r1 := r * (0.88 if step == 0 else 1.0)
			var top := at + Vector3(0, 0, face * r * 0.3)
			var p0 := at + Vector3(cos(a0), sin(a0), 0) * r0
			var p1 := at + Vector3(cos(a1), sin(a1), 0) * r1
			var x0 := 0.5 * step
			var normal := Vector3(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), face * 2.0).normalized()
			for v in [[top, silk[0], Vector2(x0, 0.001)], [p0, silk[2], Vector2(x0, 1.0)], [p1, silk[2], Vector2(x0 + 0.5, 1.0)]]:
				GunslingerWingArt._vx(body, v[0], normal, v[1], v[2], Vector2(i + seed, 1.0))
		var a := TAU * float(i) / n
		GunslingerWingArt._tube(body, [at + Vector3(0, 0, face * r * 0.31), at + Vector3(cos(a), sin(a), 0) * r * 1.04], [r * 0.03, r * 0.025], look.rib, 3)
	GunslingerWingArt._ball(body, at + Vector3(0, 0, face * r * 0.34), r * 0.12, look.knuckle)


## A tassel hanging from a rib's tip.
static func _tassel(body: SurfaceTool, look: Dictionary, at: Vector3, length: float) -> void:
	GunslingerWingArt._tube(body, [at, at + Vector3(0, -length * 0.35, 0)], [0.008], look.rib, 3)
	GunslingerWingArt._ball(body, at + Vector3(0, -length * 0.38, 0), 0.026, look.knuckle)
	GunslingerWingArt._tube(body, [at + Vector3(0, -length * 0.42, 0), at + Vector3(0, -length * 0.6, 0), at + Vector3(0, -length, 0)], [0.016, 0.03, 0.024], look.tassel, 5)


## A loose petal the light shader drifts (kind 2).
static func _petal(st: SurfaceTool, at: Vector3, r: float, color: Color, seed: float, turn: float) -> void:
	var pts := [Vector2(0, -1.0), Vector2(0.62, 0.0), Vector2(0.4, 0.8), Vector2(0, 0.55), Vector2(-0.4, 0.8), Vector2(-0.62, 0.0)]
	for k in pts.size():
		for p in [Vector2.ZERO, pts[k], pts[(k + 1) % pts.size()]]:
			var q := (p as Vector2).rotated(turn) * r
			GunslingerWingArt._vx(st, at + Vector3(q.x, q.y, 0), Vector3.BACK, color, Vector2(seed, 2.0), Vector2(at.x, at.y))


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
	var tips := _fan(body, glow, look, ELBOW + Vector3(0, 0, 0.05), -14.0, -86.0, look.low, func(s: float) -> float: return length * lerpf(0.86, 0.6, s), 0.013, 20)
	var great := func(s: float) -> float: return length * (0.92 + 0.16 * sin(PI * clampf(s * 1.1 + 0.12, 0.0, 1.0)) - 0.18 * s)
	var main := _fan(body, glow, look, HUB, 92.0, -24.0, look.panels, great, 0.016)
	tips.append_array(main)
	if p_tier == "heaven":
		# The upper tier of the royal parasol: a shorter fan standing off the great one.
		var crown := look.duplicate()
		crown.silk = [Color("f0486e"), Color("ff9ab8"), Color("ffe8c8")]
		_fan(body, glow, crown, HUB + Vector3(0, 0, -0.09), 98.0, -30.0, look.panels, func(s: float) -> float: return float(great.call(s)) * 0.56, 0.014, 40)
	GunslingerWingArt._tube(body, [Vector3(-0.16, -0.02, 0.06), Vector3.ZERO, ELBOW, HUB], [0.08, 0.085, 0.06, 0.05], look.arm, 8)
	GunslingerWingArt._ball(body, ELBOW, 0.075, look.knuckle)
	# The small parasol at the hub, on both faces, over a ruff of petals.
	var rose := 0.25 + 0.03 * rank
	for face in [-1.0, 1.0]:
		var at := HUB + Vector3(0, 0, face * 0.05 + (-0.1 if p_tier == "heaven" and face < 0.0 else 0.0))
		if rank >= 1:
			for k in 8:
				var a := TAU * (k + 0.5) / 8.0
				var d := Vector3(cos(a), sin(a), 0)
				GunslingerWingArt._leaf(body, at + d * rose * 0.5, d * rose * 0.95, rose * 0.36, look.silk[2], look.silk[1], face, 0.3)
		_canopy(body, look, at + Vector3(0, 0, face * 0.02), rose, 8, face, 60)
	for k in 2 + rank:
		var tip: Array = tips[k + 1] if k <= int(look.low) - 1 else main[main.size() - 1]
		_tassel(body, look, tip[0], 0.3 + 0.03 * rank)
	if rank >= 1:
		var motes := 6 + 3 * rank
		for k in motes:
			var tip: Array = tips[(k * 3) % tips.size()]
			_petal(glow, (tip[0] as Vector3) + Vector3(0, 0, -0.05), 0.05 + 0.006 * rank, look.mote if k % 3 != 2 else look.mote2, fmod(k * 0.618, 1.0), k * 1.3)
	if p_tier == "dragon":
		_dragon(body, glow, main)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[p_tier] = mesh
	return mesh


## Jade scales down the arm and gold horns at the leading ribs.
static func _dragon(body: SurfaceTool, glow: SurfaceTool, main: Array) -> void:
	for face in [-1.0, 1.0]:
		for k in 9:
			var s := float(k) / 8.0
			var at := Vector3.ZERO.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(HUB, s * 2.0 - 1.0)
			GunslingerWingArt._leaf(body, at + Vector3(0, 0, 0.075 * face), Vector3(0.1, 0.13, 0), 0.055, DragonGearData.JADE, DragonGearData.JADE_LIGHT, face)
	for k in 4:
		var deg := 92.0 - 116.0 * float(k) / 7.0
		var a := deg_to_rad(deg)
		var d := Vector3(cos(a), sin(a), 0)
		var tip: Vector3 = main[k][0]
		GunslingerWingArt._tube(body, [tip - d * 0.03, tip + d * 0.12 + Vector3(-0.02, 0.02, 0), tip + d * 0.24 + Vector3(-0.09, 0.05, 0)], [0.036, 0.024, 0.002], DragonGearData.GOLD, 6)
	GunslingerWingArt._ball(glow, HUB + Vector3(0, 0, -0.17), 0.045, DragonGearData.GLOW, Vector2(0.0, 1.0))


static func harness_mesh(p_tier := "lv100") -> ArrayMesh:
	var key := "harness_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var look := _look(p_tier)
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A closed parasol's cap: a gold-hemmed rosette between the shoulders.
	_canopy(body, look, Vector3(0, 0, -0.05), 0.2, 8, -1.0, 70)
	GunslingerWingArt._tube(body, [Vector3(-0.16, 0, 0), Vector3(0.16, 0, 0)], [0.07], look.arm, 8)
	GunslingerWingArt._ring(glow, Vector3(0, 0, -0.06), 0.215, 0.011, look.knuckle, 0.0)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


## The ★500 pair's halo: the rim of a great open parasol turning behind the head, its
## panels in the colours of the rainbow, gold ribs and a counter-turning ring of petals.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tints := [Color("ff9ab8"), Color("ffc88a"), Color("ffeaa0"), Color("a8f0c0"), Color("8ad8ff"), Color("c0a4ff")]
	var n := 12
	for i in n:
		var c: Color = tints[i % 6]
		for step in 4:
			var t0 := step / 4.0
			var t1 := (step + 1) / 4.0
			var a0 := TAU * (i + t0) / n
			var a1 := TAU * (i + t1) / n
			var d0 := Vector3(cos(a0), sin(a0), 0)
			var d1 := Vector3(cos(a1), sin(a1), 0)
			var o0 := d0 * (0.78 - 0.05 * sin(PI * t0))
			var o1 := d1 * (0.78 - 0.05 * sin(PI * t1))
			for v in [[d0 * 0.56, Color("fffaf0")], [o0, c], [o1, c], [d0 * 0.56, Color("fffaf0")], [o1, c], [d1 * 0.56, Color("fffaf0")]]:
				GunslingerWingArt._vx(st, v[0], Vector3.BACK, v[1], Vector2(0.0, 4.0))
		var a := TAU * i / float(n)
		var d := Vector3(cos(a), sin(a), 0)
		GunslingerWingArt._tube(st, [d * 0.54, d * 0.84], [0.012, 0.009], GOLD, 4, Vector2.ZERO, 4.0)
		GunslingerWingArt._ball(st, d * 0.85, 0.026, Color("fff0b8"), Vector2(float(i) / n, 4.0))
	GunslingerWingArt._ring(st, Vector3.ZERO, 0.55, 0.016, GOLD, 0.0, 4.0, 48)
	GunslingerWingArt._ring(st, Vector3.ZERO, 0.95, 0.008, Color("fff0b8"), 0.5, 5.0, 48)
	for k in 8:
		var a := TAU * k / 8.0
		var d := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-d.y, d.x, 0)
		for v in [d * 0.88, d * 0.96 + side * 0.035, d * 1.05, d * 0.88, d * 1.05, d * 0.96 - side * 0.035]:
			GunslingerWingArt._vx(st, v, Vector3.BACK, PETAL if k % 2 == 0 else SKY, Vector2(k / 8.0, 5.0))
	var mesh := st.commit()
	_meshes["halo"] = mesh
	return mesh
