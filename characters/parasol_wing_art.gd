class_name ParasolWingArt
extends Node3D
## The umbrella mage's wings (every tier but the Chaturapak's, ChaturWingArt): silk parasol
## fans. Each wing is a great fan of canopy panels stretched between gold ribs from a hub at
## the wrist, a second fan falling from the elbow and a small open parasol at the hub; the
## panels are pleated and scalloped like a Bo Sang umbrella's, painted with a flower each and
## hemmed in gold, and a prismatic light sweeps out over them.
##   lv100    vermilion to cream, bamboo ribs
##   star100  a wider fan of night silk under a second of blossom, gold stars at its ribs, a
##            petal ruff over the hub, drifting petals
##   dragon   a dragon's wing of scaled crimson silk, deep scallops hemmed in jade between
##            horned gold ribs that end in claws; jade plates and horns down the arm
##   heaven   two tiers of pearl silk (ฉัตรสวรรค์) with gilded leaves at every rib, a turning
##            parasol halo and a gold glow
## Two surfaces a wing (silk and light) from cached meshes, shared materials; the wing clips
## (DragonWingArt._clips) drive beat, fold and air as they do every pair.

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const SIZE := 0.6
const DRAGON_SIZE := 0.595
const HEAVEN_SIZE := 0.68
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
const HALO_AT := Vector3(0.0, 1.2, -0.55)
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
		halo.set_surface_override_material(0, silk_material(tier, still))
		halo.set_surface_override_material(1, GunslingerWingArt.glow_material(still))
		halo.position = HALO_AT
		_dress(halo)
	if not light and tier in ["dragon", "heaven"]:
		var aura := MeshInstance3D.new()
		aura.name = "Aura"
		aura.mesh = GunslingerWingArt.aura_mesh(tier)
		aura.material_override = GunslingerWingArt.aura_material(still)
		aura.position = HALO_AT + Vector3(0, 0, 0.04) if tier == "heaven" else Vector3(0, 0.62, -0.5)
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
	var size := float({"dragon": DRAGON_SIZE, "heaven": HEAVEN_SIZE}.get(tier, SIZE)) * lerpf(1.0, 0.62, fold)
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
// Above 0 the great fans (not the small canopies, numbered from 60) wear dragon scales for flowers.
uniform float scales = 0.0;
uniform float motion = 1.0;

// A canopy that sways about the mesh's own origin (UV2.y 2: the ★500's halo).
void vertex() {
	if (UV2.y > 1.5) {
		float a = sin(TIME * motion * 0.55) * 0.16;
		VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	}
}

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
	if (UV2.y > 0.5 && UV.y > 0.0) {
		float t = TIME * motion;
		float y = UV.y;
		float x = UV.x - 0.5;
		// Pleats: each panel lit on one side of its fold.
		col *= 0.9 + 0.13 * smoothstep(0.0, 1.0, UV.x);
		vec2 p = vec2(x * y * 0.62, y - 0.66);
		vec2 f = flower(p, 0.14, UV2.x * 1.7);
		// ... and one loose petal falling toward the hub.
		vec2 q = p - vec2(0.03 * (mod(UV2.x, 2.0) * 2.0 - 1.0), -0.2);
		q = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * q * vec2(1.7, 1.0);
		float g = 1.0 - smoothstep(0.036, 0.044, length(q));
		if (scales > 0.5 && UV2.x < 50.0) {
			// Rows of round scales, each half a scale aside from the last, growing to the hem.
			float row = pow(y, 0.75) * 7.0;
			float wide = 1.0 + step(3.5, row);
			vec2 cell = vec2(fract(UV.x * wide + 0.5 * mod(floor(row), 2.0)) - 0.5, fract(row));
			float d = length(vec2(cell.x * 1.25, cell.y));
			float w = max(fwidth(row), 0.02);
			// Dark at its root, lit to its lip; the next row's root shows in the shade beyond.
			float beyond = smoothstep(0.84, 0.84 + w, d);
			col = mix(col * (0.74 + 0.34 * d), col * 0.62, beyond);
			col = mix(col, flower_col.rgb, smoothstep(0.5, 0.8, d) * (1.0 - beyond) * 0.5);
		} else {
			col = mix(col, flower_col.rgb, max(f.x, g) * 0.92);
			col = mix(col, heart_col.rgb, f.y);
		}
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
		for param in ["hem_col", "flower_col", "heart_col", "prism", "scales"]:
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
		"panels": 6, "low": 3, "length": 1.62, "mote": PETAL, "mote2": CREAM, "tassel": Color("e0344e"), "scales": 0.0, "scallop": 0.085,
		# Whether the ribs end in something of their own (claws, gilded leaves), not a knob of light.
		"tipped": p_tier in ["dragon", "heaven"],
	}
	match p_tier:
		"star100":
			# Blossoms on a starlit night: indigo silk rising to orchid, gold ribs.
			l.silk = [Color("3a2a98"), Color("9a5ae0"), Color("ffb4dc")]
			l.rib = GOLD
			l.arm = Color("e8b85a")
			l.flower_col = Color("fff4fa")
			l.heart_col = Color("ffd25a")
			l.prism = 0.5
			l.panels = 8
			l.low = 5
			l.length = 1.9
			l.mote = Color("ffb8dc")
			l.tassel = Color("ff6fa8")
		"dragon":
			l.silk = [Color("5c0c2c"), Color("d8203e"), Color("ff7a4a")]
			l.scales = 1.0
			l.scallop = 0.2
			l.rib = DragonGearData.GOLD
			l.knuckle = DragonGearData.GOLD_LIGHT
			l.arm = DragonGearData.GOLD
			l.hem_col = DragonGearData.JADE
			l.flower_col = Color("ffc65a")
			l.heart_col = Color("e0344e")
			l.prism = 0.22
			l.panels = 7
			l.low = 4
			l.length = 2.02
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
				var u := float(u_i) / ALONG * (1.0 - float(look.scallop) * bow)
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
		if not look.tipped:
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
	# Longest up and out, so the open fan still reads as a wing.
	var great := func(s: float) -> float: return length * (0.8 + 0.4 * exp(-pow((s - 0.34) / 0.3, 2.0)) - 0.06 * s)
	if p_tier == "dragon":
		# A dragon's: the leading rib long, the longest just below it, then falling away.
		great = func(s: float) -> float: return length * (0.86 + 0.42 * exp(-pow((s - 0.38) / 0.34, 2.0)) - 0.1 * s)
	var main := _fan(body, glow, look, HUB, 98.0, -24.0, look.panels, great, 0.03 if p_tier == "dragon" else 0.016)
	tips.append_array(main)
	if p_tier in ["star100", "heaven"]:
		# The upper tier of the royal parasol: a shorter fan standing off the great one.
		var crown := look.duplicate()
		crown.silk = [Color("f0486e"), Color("ff9ab8"), Color("ffe8c8")] if p_tier == "heaven" else [Color("e0347a"), Color("ff86b4"), Color("ffe6f0")]
		_fan(body, glow, crown, HUB + Vector3(0, 0, -0.09), 104.0, -30.0, look.panels, func(s: float) -> float: return float(great.call(s)) * (0.56 if p_tier == "heaven" else 0.5), 0.014, 40)
	if p_tier == "star100":
		# Gold stars standing off the great fan's ribs.
		for k in range(1, main.size() - 1):
			var a := deg_to_rad(float(main[k][1]))
			var d := Vector3(cos(a), sin(a), 0)
			for j in 4:
				var e := d.rotated(Vector3.BACK, TAU * j / 4.0)
				var side := Vector3(-e.y, e.x, 0) * 0.022
				for v: Vector3 in [side, e * (0.15 if j == 0 else 0.085), -side]:
					GunslingerWingArt._vx(glow, (main[k][0] as Vector3) + d * 0.1 + v, Vector3.BACK, Color("fff0b0"), Vector2(k * 0.1, 0.0))
	GunslingerWingArt._tube(body, [Vector3(-0.16, -0.02, 0.06), Vector3.ZERO, ELBOW, HUB], [0.08, 0.085, 0.06, 0.05], look.arm, 8)
	GunslingerWingArt._ball(body, ELBOW, 0.075, look.knuckle)
	# The small parasol at the hub, on both faces, over a ruff of petals.
	var rose := 0.25 + 0.03 * rank
	for face in [-1.0, 1.0]:
		var at := HUB + Vector3(0, 0, face * 0.05 + (-0.1 if p_tier in ["star100", "heaven"] and face < 0.0 else 0.0))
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
		_dragon(body, glow, main, tips.slice(0, int(look.low) + 1))
	if p_tier == "heaven":
		_gild(body, glow, main, tips.slice(0, int(look.low) + 1))
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[p_tier] = mesh
	return mesh


## A curved spike from [param at] along [param way], hooked toward [param hook]: claws, horns.
static func _spike(st: SurfaceTool, at: Vector3, way: Vector3, hook: Vector3, long: float, r: float, root: Color, tip: Color) -> void:
	var path := [at, at + way * long * 0.36 + hook * long * 0.03, at + way * long * 0.7 + hook * long * 0.13, at + way * long + hook * long * 0.36]
	GunslingerWingArt._tube(st, path.slice(0, 2), [r, r * 0.86], root, 5)
	GunslingerWingArt._tube(st, path.slice(1, 3), [r * 0.86, r * 0.52], root.lerp(tip, 0.55), 5)
	GunslingerWingArt._tube(st, path.slice(2, 4), [r * 0.52, 0.001], tip, 5)


## What makes the fan a dragon's: a claw at the end of every rib, horns along the leading
## ones, jade plates over a horned arm and an eye of light on the hub.
static func _dragon(body: SurfaceTool, glow: SurfaceTool, main: Array, low: Array) -> void:
	var gold := DragonGearData.GOLD
	var pale := DragonGearData.GOLD_LIGHT
	for fan in [main, low]:
		for k in fan.size():
			var a := deg_to_rad(float(fan[k][1]))
			var d := Vector3(cos(a), sin(a), 0)
			var turn := 1.0 if k == 0 and fan == main else -1.0
			var big := 1.0 if fan == main else 0.72
			_spike(body, (fan[k][0] as Vector3) - d * 0.05, d, Vector3(-d.y, d.x, 0) * turn, (0.5 if k < 3 else 0.42) * big, 0.062 * big, gold, pale)
			# The claw's jade socket.
			GunslingerWingArt._tube(body, [(fan[k][0] as Vector3) - d * 0.1, (fan[k][0] as Vector3) - d * 0.03, (fan[k][0] as Vector3) + d * 0.04], [0.035 * big, 0.082 * big, 0.06 * big], DragonGearData.JADE, 5)
	for k in 2:
		# Horns on the two leading ribs, shorter toward the claw.
		var tip: Vector3 = main[k][0]
		var a := deg_to_rad(float(main[k][1]))
		var d := Vector3(cos(a), sin(a), 0)
		for j in 3:
			var at := HUB.lerp(tip, 0.42 + 0.18 * j) + Vector3(0, 0, -0.03)
			_spike(body, at, (Vector3(-d.y, d.x, 0) * 0.9 + d * 0.5).normalized(), d, 0.26 - 0.03 * j, 0.045, gold, pale)
	for face in [-1.0, 1.0]:
		for k in 10:
			var s := float(k) / 9.0
			var at := Vector3.ZERO.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(HUB, s * 2.0 - 1.0)
			GunslingerWingArt._leaf(body, at + Vector3(-0.02, -0.03, 0.085 * face), Vector3(0.12, 0.17, 0), 0.085, DragonGearData.JADE_DEEP if k % 2 == 0 else DragonGearData.JADE, DragonGearData.JADE_LIGHT, face)
	for k in 3:
		var at := Vector3.ZERO.lerp(ELBOW, 0.45) if k == 0 else ELBOW.lerp(HUB, 0.1 + 0.42 * (k - 1))
		_spike(body, at, Vector3(-0.9, 0.42, 0).normalized(), Vector3(0.2, 1.0, 0), 0.3 + 0.03 * k, 0.06, gold, pale)
	GunslingerWingArt._ball(glow, HUB + Vector3(0, 0, -0.2), 0.06, DragonGearData.GLOW, Vector2(0.0, 1.0))


## The royal parasol's gilded leaves (ใบโพธิ์) at the end of every rib of the ★500 pair.
static func _gild(body: SurfaceTool, glow: SurfaceTool, main: Array, low: Array) -> void:
	for fan in [main, low]:
		for k in fan.size():
			var a := deg_to_rad(float(fan[k][1]))
			var d := Vector3(cos(a), sin(a), 0)
			var big := 1.0 if fan == main else 0.7
			for face in [-1.0, 1.0]:
				GunslingerWingArt._leaf(body, (fan[k][0] as Vector3) - d * 0.02 + Vector3(0, 0, 0.006 * face), d * 0.34 * big, 0.1 * big, Color("ffb93c"), Color("fff2b8"), face, 0.7)
				GunslingerWingArt._leaf(glow, (fan[k][0] as Vector3) + d * 0.05 * big + Vector3(0, 0, 0.035 * face), d * 0.18 * big, 0.045 * big, PETAL if k % 2 == 0 else SKY, Color.WHITE, face, 0.7)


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


## The ★500 pair's halo: the rim of a great open parasol standing round the head, open
## below, its panels in the colours of the rainbow, in an arch of petals swaying against it.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tints := [Color("ffa6c2"), Color("ffce96"), Color("fff0a8"), Color("b0f4cc"), Color("96deff"), Color("c8b0ff")]
	var n := 14
	var from := deg_to_rad(90.0 - GunslingerWingArt.HALO_OPEN)
	var sweep := deg_to_rad(GunslingerWingArt.HALO_OPEN * 2.0)
	for i in n:
		var c: Color = tints[i % 6]
		for step in 4:
			var row := []
			for t: float in [step / 4.0, (step + 1) / 4.0]:
				var a := from + sweep * (i + t) / n
				var d := Vector3(cos(a), sin(a), 0)
				row.append([d * 0.72, Color("fffaf0"), Vector2(t, 0.3)])
				row.append([d * (0.92 - 0.045 * sin(PI * t)), c, Vector2(t, 1.0)])
			for k in [0, 1, 3, 0, 3, 2]:
				GunslingerWingArt._vx(body, row[k][0], Vector3.BACK, row[k][1], row[k][2], Vector2(i, 2.0))
	for i in n + 1:
		var a := from + sweep * i / float(n)
		var d := Vector3(cos(a), sin(a), 0)
		for v in [[0.71, -0.011], [0.97, -0.008], [0.97, 0.008], [0.71, -0.011], [0.97, 0.008], [0.71, 0.011]]:
			GunslingerWingArt._vx(body, d * float(v[0]) + Vector3(-d.y, d.x, 0) * float(v[1]) + Vector3(0, 0, -0.006), Vector3.BACK, GOLD, Vector2(0.0, 0.0), Vector2(0.0, 2.0))
	GunslingerWingArt._arch(glow, 0.72, 0.014, GOLD, 0.0, 4.0)
	GunslingerWingArt._arch(glow, 1.06, 0.008, Color("fff0b8"), 0.5, 5.0)
	for k in 7:
		var a := PI * 0.5 + deg_to_rad(GunslingerWingArt.HALO_OPEN - 8.0) * (k / 3.0 - 1.0)
		var d := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-d.y, d.x, 0)
		for v in [d * 0.99, d * 1.07 + side * 0.035, d * 1.16, d * 0.99, d * 1.16, d * 1.07 - side * 0.035]:
			GunslingerWingArt._vx(glow, v, Vector3.BACK, PETAL if k % 2 == 0 else SKY, Vector2(k / 8.0, 5.0))
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes["halo"] = mesh
	return mesh


# --- The chatur pair: Manimekhala's sea-silk parasols (ChaturWingArt's builder) ----

const CHATUR_HUB := Vector3(0.76, 0.48, 0.0)
const _SEA_SILKS := [Color("d8452f"), Color("ff7a66"), Color("ffc4ae")]
const _PEARL_SILKS := [Color("ffb49c"), Color("fff2ea"), Color("fffaf4")]
## The lotuses on them, the blue of her sea.
const _SEA_LOTUS := Color("2f9fd0")
const _RAINBOW := [Color("ff8ab4"), Color("ffc88a"), Color("fff0a0"), Color("8affc8"), Color("7ad8ff"), Color("b89aff")]


## Tier 0 the great fan with lotus petals at its ribs, tier 1 the low one with its tails.
static func chatur_cut(b: Dictionary, i: int) -> void:
	if i == 1:
		_chatur_fan(b, Vector3(0.42, 0.12, 0.07), 98.0, 176.0, 5, func(s: float) -> float: return 1.72 - 0.62 * s, false)
		return
	_chatur_fan(b, CHATUR_HUB, 2.0, 118.0, 8, func(s: float) -> float: return 1.7 + 0.62 * exp(-pow((s - 0.38) / 0.3, 2.0)), true)
	ChaturWingArt._gold_arm(b, [Vector3.ZERO, Vector3(0.3, 0.32, -0.02), CHATUR_HUB], 0.07)
	ChaturWingArt._jewel(b, Vector3(0.2, 0.22, -0.03), 0.12, Color("7ae8ff"))


## A fan of silk panels between gold ribs, seen from both sides: alternate sea and pearl
## panels, each with a painted lotus, a gold hem and a line of rainbow beyond it.
static func _chatur_fan(b: Dictionary, hub: Vector3, from: float, to: float, n: int, reach: Callable, petals: bool) -> void:
	var gold := ChaturGearArt.GA_GOLD
	var rings := [0.14, 0.42, 0.7, 0.945, 1.0]
	var at := func(s: float, u: float, dip: float) -> Vector3:
		var a := deg_to_rad(lerpf(from, to, s))
		var l: float = reach.call(s)
		return hub + Vector3(sin(a), cos(a), 0) * l * u * (1.0 - 0.075 * dip * u) + Vector3(0, 0, -0.05 * dip * u)
	for i in n:
		var s0 := float(i) / n
		var s1 := float(i + 1) / n
		var sm := (s0 + s1) * 0.5
		var silk: Array = _SEA_SILKS if i % 2 == 0 else _PEARL_SILKS
		for face: float in [-1.0, 1.0]:
			var lift := Vector3(0, 0, face * 0.008)
			for half in 2:
				var h0 := s0 if half == 0 else sm
				var h1 := sm if half == 0 else s1
				var d0 := float(half)
				var d1 := 1.0 - d0
				var shade := 0.0 if half == 0 else 0.08
				for j in 4:
					var c0: Color = ((silk[0] as Color).lerp(silk[1], minf(1.0, rings[j] * 1.7)) as Color).lerp(silk[2], maxf(0.0, rings[j] * 2.0 - 1.0)).darkened(shade)
					var c1: Color = ((silk[0] as Color).lerp(silk[1], minf(1.0, rings[j + 1] * 1.7)) as Color).lerp(silk[2], maxf(0.0, rings[j + 1] * 2.0 - 1.0)).darkened(shade)
					if j == 3:
						c0 = gold
						c1 = gold
					ParasolGearArt._quad(b, at.call(h0, rings[j], d0) + lift, at.call(h1, rings[j], d1) + lift, at.call(h1, rings[j + 1], d1) + lift, at.call(h0, rings[j + 1], d0) + lift, c0, c1, Vector3(0, 0, face))
			if i % 2 == 0:
				continue
			# On the pearl panels only; the front one lies over the pleat's valley.
			var bloom: Vector3 = at.call(sm, 0.7, 1.0) + Vector3(0, 0, 0.04 if face > 0.0 else 0.0)
			var turn := Basis(Vector3.BACK, -deg_to_rad(lerpf(from, to, sm)))
			var size: float = 0.23 * float(reach.call(sm)) / 2.0
			ParasolGearArt.blossom(b, bloom + lift * 2.4, turn * (Basis.IDENTITY if face > 0.0 else Basis(Vector3.UP, PI)), size, _SEA_LOTUS, gold)
		# The rainbow line past the hem.
		for half in 2:
			var h0 := s0 if half == 0 else sm
			var h1 := sm if half == 0 else s1
			var c: Color = _RAINBOW[(i * 2 + half) % 6]
			ParasolGearArt._quad(b, at.call(h0, 1.012, float(half)), at.call(h1, 1.012, 1.0 - half), at.call(h1, 1.045, 1.0 - half), at.call(h0, 1.045, float(half)), c, c, Vector3.BACK, true)
	for i in n + 1:
		var s := float(i) / n
		var tip: Vector3 = at.call(s, 1.05, 0.0)
		StarGearArt._line(b, [hub, tip], 0.02, gold)
		var a := deg_to_rad(lerpf(from, to, s))
		var out := Vector3(sin(a), cos(a), 0)
		if petals:
			ChaturWingArt._gilt(b, "leaf", tip - out * 0.04, a, 0.34, 0.17, _SEA_LOTUS if i % 2 == 0 else ParasolGearArt.PEARL)
		else:
			ParasolGearArt.bead(b, tip, Basis.IDENTITY, 0.05, ParasolGearArt.PEARL)
			var fall := 0.24 + 0.06 * (i % 2)
			ParasolGearArt.bead(b, tip - Vector3(0, fall, 0), Basis.IDENTITY, 0.045, Color("ffd4c0"), true)
			StarGearArt._line(b, [tip, tip - Vector3(0, fall, 0)], 0.008, gold)


## The small parasol turning on the fan's hub, open to both sides.
static func chatur_canopy(b: Dictionary) -> void:
	var p := ParasolGearArt.chatur_palette()
	for face: float in [-1.0, 1.0]:
		var basis := Basis(Vector3.RIGHT, face * PI * 0.5)
		ParasolGearArt.canopy(b, Vector3(0, 0, face * 0.05), basis, 0.42, 0.16, 8, [_SEA_LOTUS, ParasolGearArt.PEARL], p.metal, p.metal, 0.0, 360.0, face < 0.0)
		ParasolGearArt.bead(b, Vector3(0, 0, face * 0.22), basis, 0.07, Color("7ae8ff"), true)
