class_name ChristmasTown
extends Node3D
## The town during the Christmas and New Year festival (Christmas.decor_on):
##   - the Tree of Light is the Christmas tree: a spiral of coloured bulbs and one of golden
##     tinsel up its crown, great glass baubles under it, ribbon round the trunk, a golden
##     star on top, presents heaped round the terrace; and round it, along the streets and on
##     the houses, everything ChristmasDress puts up (snowmen, candy canes, little firs, the
##     sleigh, ice, garlands, wreaths, the mistletoe arch);
##   - snow falling round the camera (one mesh of quads moved by its shader: SNOW flakes by
##     the quality setting, none while memory is strict);
##   - snow lying in the town, growing with Christmas.snow_cover: a dusting, so that the
##     town's colours stay (at full cover LIES of the open ground and of the roofs' slopes,
##     every roof capped along its ridge, the streets nearly clear). One world-space field
##     (shaders/town_snow.gdshaderinc) whitens what lies below the global `snow_line`; soft
##     drifts (one mesh, DRIFTS by quality, none while memory is strict) rise on the lawns
##     where the ground has gone white. The line only rises, so what has appeared stays;
##   - in the New Year countdown (Christmas.fireworks_on) fireworks in the sky the player
##     looks at (one mesh of sparks moved by its shader, FIREWORKS bursts by the quality
##     setting), a countdown sign before the tree, always on the camera's side of it, and at
##     midnight a big burst, "สวัสดีปีใหม่ 2027" on the sign and on the screen (the zone's banner).
## Everything is code-built: a few merged meshes of the town's own material, a few meshes of
## twinkling glow quads for every bulb, no lights, no particles; the script only looks at
## the clock once a second.

const Dress := preload("res://world/christmas_dress.gd")

## How much of the open ground and the roofs lies white at full cover (Christmas.snow_cover
## 1): a third and a bit, so jewel roofs, flowers and mosaics are seen. The line is
## snow_line(LIES * cover).
const LIES := 0.38
## Flakes by quality (0 low .. 2 high) and the box round the camera they fall in.
const SNOW: Array[int] = [220, 520, 1000]
const SNOW_BOX := Vector3(46.0, 26.0, 46.0)
## Snow drifts by quality, and how far out from the plaza they lie.
const DRIFTS: Array[int] = [28, 42, 52]
const DRIFT_RADIUS := 62.0
## A drift rises once the ground under it is this far into the snow (field units).
const DRIFT_LAG := 0.02
## Firework bursts by quality, sparks a burst. Each goes up in the sky the player looks at when
## it starts (this far off, this many radians beside the middle of the picture and over the
## horizon) and stays where it is: the town is far too wide for bursts over its middle alone.
const FIREWORKS: Array[int] = [3, 5, 8]
const SPARKS: Array[int] = [28, 40, 48]
const FIREWORK_FAR := Vector2(62.0, 104.0)
const FIREWORK_SIDE := Vector2(0.10, 0.62)
const FIREWORK_UP := Vector2(0.13, 0.25)
## Seconds a burst takes, from its rise to its last spark; about half of it in the big burst.
const FIREWORK_TIME := 3.6
## The countdown sign hangs this far before the camera, but between the trunk and the lamps
## (metres from the trunk), under the strings of bulbs, this high.
const SIGN_AHEAD := 14.0
const SIGN_OUT := Vector2(3.8, 17.0)
const SIGN_UP := 6.0

static var current: ChristmasTown = null
static var _twinkle_mat: ShaderMaterial
static var _snow_mat: ShaderMaterial
static var _fire_mat: ShaderMaterial
static var _drift_mat: ShaderMaterial
## The snow field's values over the town, sorted (snow_line's quantiles).
static var _field_sorted: PackedFloat32Array
## The global `snow_line` as last set (0: none; the headless renderer keeps no globals).
static var shown_line := 0.0

var zone: Node3D
## What stands and hangs in the town (ChristmasDress), one node.
var decor: Node3D
var snow: MeshInstance3D
var fireworks: MeshInstance3D
## How far each burst has come (0..1); where it bursts, and its colour (w).
var _shells := PackedFloat32Array()
var _skies := PackedVector4Array()
var _boost := 0.0
## The bulbs' glow round the tree; the other neighbourhoods' share its material.
var lights: MeshInstance3D
var drifts: MeshInstance3D
var drift_count := 0
## The cover fraction last shown (-1: not yet).
var cover := -1.0
var sign_label: Label3D
var bulb_count := 0
var _tick := 0.0
var _night := -1.0
var _told_new := false
## What is solid of it, in the form of TownPlan.solids. The zone learns of it with everything
## else that stands (TownPlan.standing), so the world players walk round it.
var solids: Array = []


## Dresses the village zone (only while Christmas.decor_on).
static func build(p_zone: Node3D) -> ChristmasTown:
	var node := ChristmasTown.new()
	node.name = "ChristmasTown"
	node.zone = p_zone
	p_zone.add_child(node)
	node._build()
	return node


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null
		# The lying snow belongs to this village only.
		_set_line(0.0)


## World spots the random trees and rocks keep off while the town is dressed: (x, z, r).
static func clear_spots() -> Array[Vector3]:
	return Dress.clear_spots()


# --- Building -------------------------------------------------------------------------------

func _build() -> void:
	var t := TownBuild.new()
	t.zone = zone
	t.root = Node3D.new()
	t.root.name = "ChristmasDecor"
	add_child(t.root)
	t._body = StaticBody3D.new()
	t._body.name = "Solids"
	t._body.collision_layer = 1
	t.root.add_child(t._body)
	Dress.build(t)
	decor = t.root
	solids = t.solids
	_twinkles(t._halos)
	_build_flight()
	_build_snow()
	_build_drifts()
	_build_fireworks()
	_build_sign()
	_update(Christmas.now())


# --- Twinkling bulbs --------------------------------------------------------------------------

const TWINKLE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform float night = 1.0;
varying vec4 tint;
void vertex() {
	float ph = UV2.x;
	float tw = 0.5 + 0.5 * sin(TIME * (1.4 + fract(ph * 7.13) * 2.6) + ph * 6.2832);
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	// From afar a bulb keeps its size on the screen, so the tree glitters over the roofs.
	float s = UV2.y * (0.85 + 0.3 * tw) * clamp(-view.z / 42.0, 1.0, 2.6);
	// Toward the eye by a third of its width: it glows before its bulb, not cut by the twigs.
	view.xyz -= normalize(view.xyz) * min(s * 0.35, -view.z * 0.3);
	view.xy += (UV - 0.5) * s;
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	tint = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a * mix(0.34, 1.0, night) * (0.35 + 0.65 * tw));
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float h = max(0.0, 1.0 - d);
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.75 * smoothstep(0.26, 0.0, d));
	ALPHA = (0.50 * h * h + 0.55 * smoothstep(0.24, 0.02, d)) * tint.a;
}
"""


static func twinkle_material() -> ShaderMaterial:
	if _twinkle_mat == null:
		var shader := Shader.new()
		shader.code = TWINKLE_SHADER
		_twinkle_mat = ShaderMaterial.new()
		_twinkle_mat.shader = shader
	return _twinkle_mat


## The neighbourhoods the glows are drawn by: the tree and its plaza, seen from afar, then
## what lies south, east, west and north of them.
const GLOWS: Array = [["ChristmasLights", TownBuild.SKYLINE], ["GlowSouth", 85.0], ["GlowEast", 85.0], ["GlowWest", 85.0], ["GlowNorth", 85.0]]


static func _glow_of(p: Vector3) -> int:
	if Vector2(p.x, p.z).length() < 24.5:
		return 0
	if absf(p.z) >= absf(p.x):
		return 1 if p.z > 0.0 else 4
	return 2 if p.x > 0.0 else 3


## One quad per bulb ([place, colour, size]), each on its own twinkle (UV2 = phase, size).
func _twinkles(bulbs: Array) -> void:
	bulb_count = bulbs.size()
	if bulbs.is_empty() or GameSettings.safe_picture:
		return
	# Its own copy: its strength follows this village's night.
	var mat := twinkle_material().duplicate() as ShaderMaterial
	for g in GLOWS.size():
		var mine: Array = bulbs.filter(func(e: Array) -> bool: return _glow_of(e[0]) == g)
		if mine.is_empty():
			continue
		var middle := Vector3.ZERO
		for e: Array in mine:
			middle += (e[0] as Vector3) / mine.size()
		var node := MeshInstance3D.new()
		node.name = GLOWS[g][0]
		node.position = middle
		node.mesh = _glow_mesh(mine, middle)
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.extra_cull_margin = 6.0
		node.visibility_range_end = float(GLOWS[g][1]) * GameSettings.view_scale()
		node.set_meta("visual_only", true)
		add_child(node)
		if lights == null:
			lights = node


## Father Christmas on his way round the Tree of Light, a trail of gold behind him.
func _build_flight() -> void:
	var parked := decor.get_node_or_null("Sleigh") as MeshInstance3D
	var trail: Array = []
	var arm := Dress.fly(decor, parked.mesh, trail)
	if lights == null:
		return
	bulb_count += trail.size()
	var glow := MeshInstance3D.new()
	glow.name = "FlightGlow"
	glow.mesh = _glow_mesh(trail, Vector3.ZERO)
	glow.material_override = lights.material_override
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.extra_cull_margin = 3.0
	glow.visibility_range_end = 110.0 * GameSettings.view_scale()
	glow.set_meta("visual_only", true)
	arm.add_child(glow)


static func _glow_mesh(bulbs: Array, middle: Vector3) -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in bulbs.size():
		var e: Array = bulbs[k]
		var phase := float(absi(hash(k * 7919 + 13)) % 1000) / 1000.0
		for corner: Vector2 in corners:
			v.append((e[0] as Vector3) - middle)
			c.append(Color((e[1] as Color).lightened(0.15), 0.8))
			uv.append(corner)
			uv2.append(Vector2(phase, float(e[2]) * 1.15))
		var i := k * 4
		ix.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# --- Snow ---------------------------------------------------------------------------------------

const SNOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform vec3 box = vec3(46.0, 26.0, 46.0);
uniform float fall = 1.3;
uniform float wind = 0.35;
varying float fade;
void vertex() {
	float ph = UV2.x;
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 p = VERTEX * box;
	p.y -= TIME * fall * (0.7 + 0.6 * ph);
	p.x += TIME * wind + sin(TIME * 0.9 + ph * 40.0) * 0.7;
	p.z += cos(TIME * 0.7 + ph * 30.0) * 0.5;
	vec3 rel = mod(p - cam + box * 0.5, box) - box * 0.5;
	vec3 world = cam + rel;
	vec3 e = abs(rel) / (box * 0.5);
	fade = (1.0 - smoothstep(0.7, 1.0, max(max(e.x, e.y), e.z))) * smoothstep(0.8, 2.5, length(rel)) * step(0.0, world.y);
	vec4 view = VIEW_MATRIX * vec4(world, 1.0);
	view.xy += (UV - 0.5) * UV2.y;
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float d = length(UV - 0.5);
	float a = smoothstep(0.5, 0.25, d) * 0.9 * fade;
	ALBEDO = vec3(1.0, 1.0, 1.0);
	ALPHA = a;
}
"""


static func snow_count() -> int:
	if MemoryGuard.pressure >= 2:
		return 0
	return int(float(SNOW[VfxBudget.quality()]) * MemoryGuard.effect_scale())


func _build_snow() -> void:
	var n := snow_count()
	if n <= 0:
		return
	if _snow_mat == null:
		var shader := Shader.new()
		shader.code = SNOW_SHADER
		_snow_mat = ShaderMaterial.new()
		_snow_mat.shader = shader
		_snow_mat.set_shader_parameter("box", SNOW_BOX)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1225
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in n:
		var home := Vector3(rng.randf(), rng.randf(), rng.randf())
		var phase := rng.randf()
		var size := rng.randf_range(0.07, 0.16)
		for c in corners:
			st.set_uv(c)
			st.set_uv2(Vector2(phase, size))
			st.set_normal(Vector3.BACK)
			st.add_vertex(home)
		var i := k * 4
		for j in [0, 1, 2, 0, 2, 3]:
			st.add_index(i + j)
	snow = MeshInstance3D.new()
	snow.name = "Snowfall"
	snow.mesh = st.commit()
	snow.material_override = _snow_mat
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The flakes follow the camera in the shader: never culled while in the village.
	snow.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800))
	snow.set_meta("visual_only", true)
	add_child(snow)


# --- Lying snow ---------------------------------------------------------------------------------

## The snow field at world (x, z), 0..1: shaders/town_snow.gdshaderinc's ts_field.
static func snow_field(x: float, z: float) -> float:
	return _value(x * 0.09, z * 0.09) * 0.55 + _value(x * 0.23 + 17.0, z * 0.23 + 5.0) * 0.3 + _value(x * 0.62 + 41.0, z * 0.62 + 23.0) * 0.15


static func _hash(x: float, y: float) -> float:
	var q := Vector3(x * 0.1031, y * 0.1030, x * 0.0973)
	q -= q.floor()
	var d := q.dot(Vector3(q.y, q.z, q.x) + Vector3(33.33, 33.33, 33.33))
	q += Vector3(d, d, d)
	var v := (q.x + q.y) * q.z
	return v - floorf(v)


static func _value(x: float, y: float) -> float:
	var cx := floorf(x)
	var cy := floorf(y)
	var fx := x - cx
	var fy := y - cy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(_hash(cx, cy), _hash(cx + 1.0, cy), fx), lerpf(_hash(cx, cy + 1.0), _hash(cx + 1.0, cy + 1.0), fx), fy)


## The field over the town (every 4 m inside the village), sorted: its quantiles turn a
## cover fraction into the shaders' snow line.
static func _field_values() -> PackedFloat32Array:
	if _field_sorted.is_empty():
		var out := PackedFloat32Array()
		var r := TownPlan.RADIUS
		var x := -r
		while x <= r:
			var z := -r
			while z <= r:
				if x * x + z * z <= r * r:
					out.append(snow_field(x, z))
				z += 4.0
			x += 4.0
		out.sort()
		_field_sorted = out
	return _field_sorted


## The field value below which snow lies when `fraction` of the town is white (0: none;
## 1: above the whole field, the streets and the drifts' lag included).
static func snow_line(fraction: float) -> float:
	if fraction <= 0.0:
		return 0.0
	var values := _field_values()
	if fraction >= 1.0:
		return values[values.size() - 1] + 0.1
	var at := fraction * float(values.size() - 1)
	var i := int(at)
	return lerpf(values[i], values[mini(i + 1, values.size() - 1)], at - float(i))


## The cover fraction at which field value `v` turns white (snow_line's inverse).
static func cover_at(v: float) -> float:
	var values := _field_values()
	if v > values[values.size() - 1]:
		return 1.0
	return float(values.bsearch(v)) / float(values.size() - 1)


static func drift_target() -> int:
	if MemoryGuard.pressure >= 2:
		return 0
	return int(float(DRIFTS[VfxBudget.quality()]) * MemoryGuard.effect_scale())


const DRIFT_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_back;
#include "res://shaders/town_snow.gdshaderinc"
uniform float cover = 0.0;
varying float crest;
varying vec2 spot;
void vertex() {
	// UV2.x: the cover a drift rises at; UV: the vertex's offset from its lobe's middle.
	float g = smoothstep(UV2.x, UV2.x + 0.05, cover);
	vec3 mid = vec3(VERTEX.x - UV.x, 0.0, VERTEX.z - UV.y);
	float s = mix(0.45, 1.0, g);
	if (g <= 0.0) {
		VERTEX = mid - vec3(0.0, 1.0, 0.0);
	} else {
		VERTEX = mid + vec3(UV.x * s, VERTEX.y * g, UV.y * s);
	}
	NORMAL = normalize(vec3(NORMAL.x * g, NORMAL.y * s, NORMAL.z * g) + vec3(0.0, 0.001, 0.0));
	crest = UV2.y;
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	ALBEDO = ts_color(spot, 0.012 + crest * 0.05);
	EMISSION = ALBEDO * 0.12 + vec3(1.5 * ts_glint(spot, fwidth(spot.x) + fwidth(spot.y)));
	ROUGHNESS = 1.0;
}
"""


## Spots the drifts keep off: (x, z, radius) — where villagers stand and where the hero
## walks up to them, the start, the gate's portal, the warp, the notice board, the stalls,
## the guild door, the lake, and whatever is solid.
func _drift_clear() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if zone != null and zone.has_method("_villagers"):
		for v in zone.call("_villagers"):
			var spot: Vector3 = v[4]
			out.append(Vector3(spot.x, spot.z, 2.0))
			var yard: Vector3 = spot + (v[6] - spot).normalized() * 2.0
			out.append(Vector3(yard.x, yard.z, 2.0))
	var P := TownPlan
	for p in [P.START, P.WARP, P.NOTICE]:
		out.append(Vector3(p.x, p.z, 2.6))
	out.append(Vector3(P.GATE.x, P.GATE.z + 4.0, 5.0))
	out.append(Vector3(P.HALL_DOOR.x, P.HALL_DOOR.z, 3.0))
	for p in P.STALLS:
		out.append(Vector3(p.x, p.z, 1.5))
	out.append(Vector3(P.LAKE.x, P.LAKE.z, P.LAKE_R + 1.0))
	out.append(Vector3(P.PET_PEN.x, P.PET_PEN.z, 9.0))
	for s: Array in P.solids + solids:
		var c: Vector2 = s[0]
		if c.length() < DRIFT_RADIUS + 8.0:
			out.append(Vector3(c.x, c.y, float(s[1]) + 0.3 if s.size() == 2 else (s[1] as Vector2).length() + 0.1))
	return out


## Soft drifts on the lawns: each one or two low lobes, a ragged oval mound sunk a little at
## its rim, rising (UV2.x) once the ground under it has gone white.
func _build_drifts() -> void:
	var want := drift_target()
	if want <= 0:
		return
	if _drift_mat == null:
		var shader := Shader.new()
		shader.code = DRIFT_SHADER
		_drift_mat = ShaderMaterial.new()
		_drift_mat.shader = shader
	var clear := _drift_clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var all: Array = []
	var seg := 9
	# [radius, height] of each ring (a (1 - r²)^1.5 mound), the rim sunk under the ground.
	var rings := [[0.5, 0.65], [0.84, 0.2], [1.0, -1.0]]
	var verts := 0
	var tries := 0
	while drift_count < want and tries < want * 40:
		tries += 1
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * DRIFT_RADIUS
		var c := Vector2(cos(a), sin(a)) * r
		# Only where the snow lies at full cover, and as the town whitens there.
		var rise := cover_at(snow_field(c.x, c.y) + DRIFT_LAG) / LIES
		if rise > 0.94 or not _drift_room(c, 0.0, clear):
			continue
		var lobes := 1 + rng.randi() % 2
		var added := 0
		var yaw := rng.randf() * TAU
		var size := rng.randf_range(0.6, 1.5)
		for l in lobes:
			var off := Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.4, 0.4)).rotated(yaw) * size * float(l)
			var mid := c + off
			var rx := size * rng.randf_range(0.8, 1.4) / (1.0 + 0.3 * float(l))
			var rz := rx * rng.randf_range(0.45, 0.75)
			if not _drift_room(mid, rx * 0.7, clear):
				continue
			added += 1
			var h := clampf(rx * rng.randf_range(0.14, 0.22), 0.08, 0.32)
			var turn := yaw + rng.randf_range(-0.4, 0.4)
			var p1 := rng.randf() * TAU
			var p2 := rng.randf() * TAU
			var base := verts
			# The crest, then the rings outward.
			st.set_uv(Vector2.ZERO)
			st.set_uv2(Vector2(rise, 1.0))
			st.add_vertex(Vector3(mid.x, h, mid.y))
			for ring in rings:
				for i in seg:
					var t := TAU * float(i) / float(seg)
					var wob := 1.0 + 0.16 * sin(3.0 * t + p1) + 0.08 * sin(5.0 * t + p2)
					var o := Vector2(cos(t) * rx, sin(t) * rz).rotated(turn) * float(ring[0]) * wob
					var y := h * float(ring[1]) if float(ring[1]) >= 0.0 else -0.03
					st.set_uv(o)
					st.set_uv2(Vector2(rise, clampf(y / h, 0.0, 1.0)))
					st.add_vertex(Vector3(mid.x + o.x, y, mid.y + o.y))
			for i in seg:
				var j := (i + 1) % seg
				st.add_index(base)
				st.add_index(base + 1 + i)
				st.add_index(base + 1 + j)
				for k in rings.size() - 1:
					var a0 := base + 1 + k * seg
					var a1 := a0 + seg
					st.add_index(a0 + i)
					st.add_index(a1 + i)
					st.add_index(a0 + j)
					st.add_index(a0 + j)
					st.add_index(a1 + i)
					st.add_index(a1 + j)
			verts += 1 + seg * rings.size()
		if added > 0:
			drift_count += 1
		if verts >= DRIFT_PART:
			_add_drifts(all, st)
			verts = 0
	if drift_count == 0:
		return
	if verts > 0:
		_add_drifts(all, st)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	drifts = MeshInstance3D.new()
	drifts.name = "SnowDrifts"
	drifts.mesh = mesh
	drifts.material_override = _drift_mat.duplicate()
	drifts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drifts.set_meta("visual_only", true)
	add_child(drifts)


## The drifts are one mesh, worked out this many vertices at a time: a SurfaceTool unfolds
## what it finds the normals of into 168 bytes a corner, all in one piece. For the whole town
## at once those pieces were the largest the game asked for (29 MB of a phone's page, which
## never gets smaller again).
const DRIFT_PART := 1000


## Finishes the lobes in `st` (none shares a vertex with another), puts them behind those in
## `all` (Mesh.ARRAY_*) and empties `st` for the next.
static func _add_drifts(all: Array, st: SurfaceTool) -> void:
	st.generate_normals()
	var part := st.commit_to_arrays()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if all.is_empty():
		all.assign(part)
		return
	var base := (all[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var corners: PackedInt32Array = part[Mesh.ARRAY_INDEX]
	for k in corners.size():
		corners[k] += base
	part[Mesh.ARRAY_INDEX] = corners
	for kind in Mesh.ARRAY_MAX:
		if part[kind] != null:
			var grown: Variant = all[kind]
			grown.append_array(part[kind])
			all[kind] = grown


## Whether a drift lobe at `c` reaching `reach` m stays off the clear spots and lies on a
## lawn, off the paving.
static func _drift_room(c: Vector2, reach: float, clear: Array[Vector3]) -> bool:
	if TownGround.off(c) < 0.7 + reach:
		return false
	for k in clear:
		if c.distance_to(Vector2(k.x, k.y)) < k.z + reach:
			return false
	return true


## Shows the snow at `fraction` of its full cover: the drifts' and the shaders' snow line.
func _set_cover(fraction: float) -> void:
	if absf(fraction - cover) < 0.0005:
		return
	cover = fraction
	if drifts != null:
		(drifts.material_override as ShaderMaterial).set_shader_parameter("cover", fraction)
	if current == self:
		_set_line(snow_line(LIES * fraction))


static func _set_line(value: float) -> void:
	shown_line = value
	RenderingServer.global_shader_parameter_set("snow_line", value)


# --- Fireworks ----------------------------------------------------------------------------------

const FIRE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform float shell[8];
uniform vec4 sky[8];
uniform float radius = 13.0;
uniform float boost = 0.0;
varying vec3 col;
varying float alpha;
vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}
void vertex() {
	int k = int(UV2.x);
	float f = shell[k];
	vec3 c = sky[k].xyz;
	float tone = sky[k].w;
	float rad = radius * (0.7 + 0.6 * fract(tone * 7.0)) * (1.0 + 0.6 * boost);
	vec3 pos;
	float s = UV2.y;
	float lift = 0.22;
	if (f < lift) {
		float u = f / lift;
		pos = vec3(c.x, mix(3.0, c.y, 1.0 - (1.0 - u) * (1.0 - u)), c.z);
		alpha = COLOR.r;
		s *= 0.7;
		col = vec3(1.0, 0.8, 0.5);
	} else {
		// A trail quad (COLOR.b) follows its spark a little behind, fainter and smaller.
		float u = max(0.0, (f - lift) / (1.0 - lift) - COLOR.b * 0.045);
		float e = 1.0 - pow(1.0 - u, 3.0);
		s *= 1.0 - COLOR.b * 0.35;
		pos = c + VERTEX * rad * e + vec3(0.0, -5.0 * u * u, 0.0);
		alpha = pow(1.0 - u, 1.3) * (0.7 + 0.3 * sin(TIME * 31.0 + COLOR.g * 60.0));
		col = mix(hue(tone), hue(fract(tone + 0.45)), step(0.62, COLOR.g));
		col = mix(col, vec3(1.0), smoothstep(0.12, 0.0, u) * 0.8);
		alpha *= 1.0 - COLOR.b * 0.5;
	}
	vec4 view = VIEW_MATRIX * vec4(pos, 1.0);
	// Far off a spark keeps its size on the screen.
	view.xy += (UV - 0.5) * s * clamp(-view.z / 40.0, 1.0, 3.0);
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float d = length(UV - 0.5);
	ALBEDO = mix(col, vec3(1.0), 0.8 * smoothstep(0.17, 0.0, d));
	ALPHA = (0.55 * pow(smoothstep(0.5, 0.0, d), 2.0) + 0.6 * smoothstep(0.17, 0.03, d)) * alpha;
}
"""


static func burst_count() -> int:
	if MemoryGuard.pressure >= 2:
		return 2
	return FIREWORKS[VfxBudget.quality()]


func _build_fireworks() -> void:
	if GameSettings.safe_picture:
		return
	var bursts := burst_count()
	var sparks: int = SPARKS[VfxBudget.quality()]
	if _fire_mat == null:
		var shader := Shader.new()
		shader.code = FIRE_SHADER
		_fire_mat = ShaderMaterial.new()
		_fire_mat.shader = shader
	var rng := RandomNumberGenerator.new()
	rng.seed = Christmas.YEAR
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	var q := 0
	for k in bursts:
		for s in sparks:
			# Evenly round a sphere (a Fibonacci spiral), a little jitter.
			var y := 1.0 - 2.0 * (float(s) + 0.5) / float(sparks)
			var r := sqrt(maxf(0.0, 1.0 - y * y))
			var a := float(s) * 2.39996 + float(k)
			var dir := Vector3(cos(a) * r, y, sin(a) * r) * rng.randf_range(0.85, 1.05)
			var tone := rng.randf()
			var size := rng.randf_range(1.4, 2.1)
			# The spark, then its trail quad.
			for trail in 2:
				for c in corners:
					st.set_color(Color(1.0 if s == 0 and trail == 0 else 0.0, tone, float(trail), 1.0))
					st.set_uv(c)
					st.set_uv2(Vector2(float(k) + 0.5, size))
					st.set_normal(Vector3.BACK)
					st.add_vertex(dir)
				for j in [0, 1, 2, 0, 2, 3]:
					st.add_index(q * 4 + j)
				q += 1
	fireworks = MeshInstance3D.new()
	fireworks.name = "Fireworks"
	fireworks.mesh = st.commit()
	fireworks.material_override = _fire_mat.duplicate()
	fireworks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fireworks.custom_aabb = AABB(Vector3(-280, -10, -280), Vector3(560, 110, 560))
	fireworks.set_meta("visual_only", true)
	fireworks.visible = false
	add_child(fireworks)
	_shells.resize(FIREWORKS.max())
	_skies.resize(FIREWORKS.max())
	for k in _shells.size():
		_shells[k] = float(k) / float(bursts)
		_skies[k] = _aim(k)
	_fly(0.0)


## Where burst `k` goes up next: in the sky ahead of whoever looks, to either side in turn,
## so that the tree in the middle of the plaza stays between them.
func _aim(k: int) -> Vector4:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var eye := cam.global_position if cam != null else TownPlan.START + Vector3(0, 3.3, 8.4)
	var ahead := -cam.global_basis.z if cam != null else Vector3.FORWARD
	var way := atan2(ahead.x, ahead.z) + randf_range(FIREWORK_SIDE.x, FIREWORK_SIDE.y) * (1.0 if k % 2 == 0 else -1.0)
	var far := randf_range(FIREWORK_FAR.x, FIREWORK_FAR.y)
	return Vector4(eye.x + sin(way) * far, eye.y + tan(randf_range(FIREWORK_UP.x, FIREWORK_UP.y)) * far, eye.z + cos(way) * far, randf())


## Every burst a little further; one that is out goes up anew somewhere else.
func _fly(delta: float) -> void:
	var fresh := delta <= 0.0
	for k in _shells.size():
		var pace := FIREWORK_TIME * (0.85 + 0.3 * fposmod(k * 0.618, 1.0)) * lerpf(1.0, 0.55, _boost)
		_shells[k] += delta / pace
		if _shells[k] >= 1.0:
			_shells[k] = 0.0
			_skies[k] = _aim(k)
			fresh = true
	var mat := fireworks.material_override as ShaderMaterial
	mat.set_shader_parameter("shell", _shells)
	if fresh:
		mat.set_shader_parameter("sky", _skies)


func _build_sign() -> void:
	sign_label = Label3D.new()
	sign_label.name = "NewYearSign"
	sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_label.font_size = 110
	sign_label.pixel_size = 0.0082
	sign_label.outline_size = 40
	sign_label.modulate = Color("ffe066")
	sign_label.outline_modulate = Color("4a0a24")
	sign_label.position = Vector3(0, SIGN_UP, SIGN_OUT.y)
	sign_label.visibility_range_end = 140.0
	sign_label.no_depth_test = false
	sign_label.visible = false
	add_child(sign_label)


# --- Every second -----------------------------------------------------------------------------

func _process(delta: float) -> void:
	if sign_label.visible:
		_turn_sign(delta)
	if fireworks != null and fireworks.visible:
		_fly(minf(delta, 0.1))
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 1.0
	_update(Christmas.now())


## The countdown swings round the tree to the side it is looked at from.
func _turn_sign(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var eye := Vector2(cam.global_position.x, cam.global_position.z)
	var at := Vector2(sign_label.position.x, sign_label.position.z)
	var a := lerp_angle(atan2(at.x, at.y), atan2(eye.x, eye.y), minf(1.0, delta * 2.5))
	var out := lerpf(at.length(), clampf(eye.length() - SIGN_AHEAD, SIGN_OUT.x, SIGN_OUT.y), minf(1.0, delta * 2.5))
	sign_label.position = Vector3(sin(a) * out, SIGN_UP, cos(a) * out)


## The bulbs follow the night, the fireworks and the sign the countdown; at midnight the
## banner and the big burst.
func _update(now: float) -> void:
	var night := 0.0
	var dn: Variant = zone.get("day_night") if zone != null else null
	if dn is DayNight and is_instance_valid(dn):
		night = clampf((dn as DayNight).now.night, 0.0, 1.0)
	elif not is_nan(DayNight.fixed_hour):
		night = clampf(DayNight.night_light(DayNight.fixed_hour), 0.0, 1.0)
	if Christmas.bonus_on(now):
		night = 1.0
	if lights != null and absf(night - _night) > 0.01:
		_night = night
		(lights.material_override as ShaderMaterial).set_shader_parameter("night", night)
	_set_cover(Christmas.snow_cover(now))
	var on_now := Christmas.fireworks_on(now)
	if fireworks != null:
		fireworks.visible = on_now
		if on_now:
			_boost = Christmas.burst(now)
			(fireworks.material_override as ShaderMaterial).set_shader_parameter("boost", _boost)
	sign_label.visible = on_now
	if on_now:
		if now < float(Christmas.NEW_YEAR):
			var left := int(ceil(float(Christmas.NEW_YEAR) - now))
			sign_label.text = "นับถอยหลังสู่ปี %d\n%02d:%02d:%02d" % [Christmas.YEAR, left / 3600, (left % 3600) / 60, left % 60]
			sign_label.modulate = Color("e8f4ff")
		else:
			sign_label.text = "%s!" % Christmas.NEW_YEAR_TEXT
			sign_label.modulate = Color("ffe066")
			if not _told_new and now - float(Christmas.NEW_YEAR) < Christmas.BURST_LENGTH:
				_told_new = true
				if zone != null and zone.has_signal("banner_requested"):
					zone.emit_signal("banner_requested", "%s!" % Christmas.NEW_YEAR_TEXT)
				if not GameSettings.safe_picture:
					Game.screen_flash.emit(Color("ffe066"), 0.25)
