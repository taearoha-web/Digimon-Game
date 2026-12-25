class_name GunslingerWingArt
extends Node3D
## The gunslinger's wings (every tier): a pair of DEVIL wings split angel and devil: the
## LEFT wing white (pearl membranes), the RIGHT wing black (night membranes), both on gold
## spars that end in bayonets. Bat-like: an arm (shoulder, elbow, wrist) with the spars
## fanning from the wrist and one continuous membrane between them with a shallow scalloped
## hem (never a notch, never a hole), broad feathers laid over it, and the class's rune
## gunnery on top: a gun-barrel arm, a revolver's cylinder with six lit chambers in a
## crescent moon at the wrist, a smaller one clasping the pair to the back.
## regalia/wings/gunslinger_wings.gd draws them; each tier is wider and richer (SIZES):
##   lv100    (ปีกเทพอสูรนักแม่นปืน, ItemData.WING_INFO)  pearl to moon blue / night to crimson
##   star100  (ปีกลำกล้องดารา, StarWingData)         five spars, two rows of feathers, moons
##                  of light in the panels, tail blades, drifting motes
##   dragon   (the Dragon God's, DragonWingArt)      jade and emerald, horn spines, scales,
##                  flame blades behind, rising embers, a jade glow behind the back
##   heaven   (the ★500 set's, Star500WingArt)       six spars, feathers of light fanned
##                  behind; white gold / starlit violet, a great rune sigil turning behind
##                  the head with light rays and a gold glow, a stronger flap
## Built in code once per tier and side (two surfaces: StarGearArt's shared solid, and the
## runes in an unshaded glow shader whose pulses, motes and embers move in the vertex
## stage, no particles), shared by every wearer; no lights. The ★500 and Dragon God pairs
## add one additive glow mesh behind (left out of a crowd's light dress). [param light] and
## the lowest quality hold the glow still. It answers to the wing clips
## (DragonWingArt._clips: Idle, Flap, Glide, Fold, Unfold keying beat, fold, air), so
## HeroVisual poses it like any pair. Model space is the chibi's (x side, y up, z front),
## authored in metres at the hero's size under Fit.

const FIT := 1.0 / 2.45
const BACK := Vector3(0.0, 0.57, -0.09)
const PIVOT := Vector3(0.1, 0.06, -0.12)
## Each tier spreads wider than the last.
const SIZES := [0.66, 0.76, 0.79, 0.81]
const SHOULDER := Vector3.ZERO
const ELBOW := Vector3(0.48, 0.42, -0.04)
const WRIST := Vector3(0.9, 1.05, -0.08)
const RUNE := Color("5ae8f0")
const GOLD := Color("ffd25a")
const TIERS := ["lv100", "star100", "dragon", "heaven"]
## How far each tier's wings beat (degrees per unit of beat): the grander, the stronger.
const BEAT := [16.0, 18.0, 21.0, 27.0]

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
static var _shaders := {}


## The pair of [param p_tier] (one of TIERS). [param light]: a crowd's light dress (the
## shaders hold still and the glow behind is left out).
static func build(p_tier: String, light := false) -> Node3D:
	var art := GunslingerWingArt.new()
	art.tier = p_tier if p_tier in TIERS else "lv100"
	art.name = "Wings_gunslinger_" + art.tier
	art._make(light)
	return art


## The inventory icon model (ItemLook): the pair from behind, framed by its bounds.
static func build_icon_node(p_tier: String) -> Node3D:
	var holder := Node3D.new()
	var wings := build(p_tier, true)
	wings.rotation_degrees = Vector3(0, 180, 0)
	# The ★500 sigil rides behind the head, out of the icon's frame: the icon shows the wings.
	var halo := wings.find_child("Halo", true, false)
	if halo:
		halo.free()
	holder.add_child(wings)
	holder.set_meta("frame", Vector3(0.0, 0.76, [1.5, 1.8, 2.1, 2.32][maxi(TIERS.find(p_tier), 0)]))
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
		# The model's +X is the hero's left: the white wing there, the black on its right.
		var white: bool = side > 0.0
		mi.name = "Wing" + ("L" if white else "R")
		mi.mesh = _mesh("white" if white else "black")
		mi.set_surface_override_material(1, glow_material(still))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		mi.set_meta("side", side)
		_fit.add_child(mi)
		_wings.append(mi)
	# The harness between the shoulder blades: a cylinder in a crescent the two wing sockets
	# meet in, so no seam shows where the wings leave the back.
	var harness := MeshInstance3D.new()
	harness.name = "Harness"
	harness.mesh = _mesh("clasp")
	harness.set_surface_override_material(1, glow_material(still))
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
	harness.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	harness.set_meta("no_outline", true)
	_fit.add_child(harness)
	if tier == "heaven":
		# The great rune sigil turning behind the head.
		var halo := MeshInstance3D.new()
		halo.name = "Halo"
		halo.mesh = halo_mesh()
		halo.material_override = glow_material(still)
		halo.position = HALO_AT
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.set_meta("no_outline", true)
		_fit.add_child(halo)
	if not light and (tier == "heaven" or tier == "dragon"):
		# One additive mesh behind: the soft glow (and the ★500's rays).
		var aura := MeshInstance3D.new()
		aura.name = "Aura"
		aura.mesh = aura_mesh(tier)
		aura.material_override = aura_material(still)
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


## The mesh of the white wing, the black wing or the clasp, drawn once a tier.
func _mesh(part: String) -> Mesh:
	var key := "gunslinger_wing_%s_%s" % [tier, part]
	if not StarGearArt._cache.has(key):
		var art := load("res://characters/regalia/wings/gunslinger_wings.gd") as GDScript
		var b := StarGearArt._builder()
		if part == "clasp":
			art.clasp(b, tier)
		else:
			art.draw(b, tier, part == "white")
		StarGearArt._store(key, b)
	return StarGearArt._cache[key]


## Places the wings for the current beat and fold (the left one mirrors the right).
func _place() -> void:
	if _fit == null or _wings.size() < 2:
		return
	var rank := maxi(TIERS.find(tier), 0)
	var size: float = lerpf(SIZES[rank], 0.32 + 0.02 * rank, fold)
	var amp: float = BEAT[rank]
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 96.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


# ---------------------------------------------------------------------------
# Materials: two small shaders built in code
# ---------------------------------------------------------------------------

## The runes: unshaded vertex colours; UV.y the kind (0 steady, 1 a pulse running along
## UV.x, 2 a drifting mote, 3 a rising ember, 4 / 5 swaying about the mesh's origin, one
## against the other: the ★500 halos, open below so nothing crosses the hair), UV2
## a mote's centre.
const GLOW_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform float motion = 1.0;
varying float v_kind;
varying float v_phase;
varying float v_life;

void vertex() {
	float t = TIME * motion;
	v_kind = UV.y;
	v_phase = UV.x;
	v_life = 0.0;
	if (UV.y > 1.5 && UV.y < 3.5) {
		bool ember = UV.y > 2.5;
		float life = fract(t * (ember ? 0.42 : 0.2) + UV.x);
		if (motion < 0.5) {
			life = 0.3 + 0.35 * fract(UV.x * 7.31);
		}
		vec2 out_dir = normalize(UV2 - vec2(0.9, 1.05));
		vec2 drift = ember ? out_dir * 0.18 + vec2(0.0, 0.62) : out_dir * 0.42 + vec2(0.0, -0.2);
		drift += vec2(sin(t * 2.0 + UV.x * 30.0), 0.0) * 0.05;
		float sz = sin(3.14159 * life) * (ember ? 1.0 - life * 0.4 : 1.0);
		VERTEX.xy = UV2 + (VERTEX.xy - UV2) * sz + drift * life;
		v_life = life;
	} else if (UV.y > 3.5) {
		float a = sin(t * 0.55) * (UV.y > 4.5 ? -0.2 : 0.16);
		VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	}
}

void fragment() {
	float t = TIME * motion;
	vec3 c = COLOR.rgb;
	float b = 0.92 + 0.08 * sin(t * 2.0);
	if (v_kind > 0.5 && v_kind < 1.5) {
		float w = fract(v_phase - t * 0.45);
		w = min(w, 1.0 - w);
		b = 0.72 + 0.62 * exp(-w * w * 70.0);
	} else if (v_kind > 1.5 && v_kind < 3.5) {
		b = 1.3 - v_life * 0.55;
	} else if (v_kind > 3.5) {
		b = 1.0 + 0.14 * sin(t * 1.4 + v_phase * 6.28);
	}
	ALBEDO = c * min(b, 1.0) + (vec3(1.0) - c) * max(b - 1.0, 0.0) * 0.9;
}
"""

## The glow behind: additive vertex colours (alpha the strength), UV.y how fast it turns.
const AURA_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float motion = 1.0;

void vertex() {
	float a = TIME * motion * UV.y;
	VERTEX.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
}

void fragment() {
	float flick = 0.78 + 0.22 * sin(TIME * motion * 1.3 + UV.x * 6.28);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * flick;
}
"""


static func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		var s := Shader.new()
		s.code = code
		_shaders[key] = s
	return _shaders[key]


static func glow_material(still := false) -> ShaderMaterial:
	var key := "glow_%s" % still
	if not _mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = _shader("glow", GLOW_SHADER)
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


static func aura_material(still := false) -> ShaderMaterial:
	var key := "aura_%s" % still
	if not _mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = _shader("aura", AURA_SHADER)
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


# ---------------------------------------------------------------------------
# The mesh: one wing, built once per tier and colour
# ---------------------------------------------------------------------------

## Where the membrane meets the back (below the shoulder) and the trailing corner it sweeps
## out to (the bat's "hip"): the root edge runs SHOULDER -> ROOT_LOW, hugging the back.
const ROOT_LOW := Vector3(-0.04, -0.52, 0.02)
const HIP := Vector3(0.36, -0.78, -0.05)
## The membrane's trailing scallop: the edge between two finger tips dips in by this share of
## the panel's reach, a shallow curve, never a notch.
const SCALLOP := 0.09
## The membrane's billow: its middle bellies back by this share of a panel's span.
const BILLOW := 0.07
const VIOLET := Color("b25cff")
## The ★500 sigil's centre (in Fit space): behind and above the head, so that from the play
## camera (behind and above the hero) the head stands in its empty middle.
const HALO_AT := Vector3(0.0, 1.2, -0.55)
## A ★500 halo is an arch: this many degrees down each side from its top, then open.
const HALO_OPEN := 116.0


## Finger tips by tier (the wing's x out, y up; z a little back), first finger highest.
static func _tips(p_tier: String) -> Array:
	match p_tier:
		"lv100": return [Vector3(1.55, 1.95, -0.12), Vector3(2.3, 1.2, -0.14), Vector3(2.2, 0.2, -0.12), Vector3(1.5, -0.6, -0.1)]
		"dragon": return [Vector3(1.7, 2.3, -0.12), Vector3(2.55, 1.5, -0.14), Vector3(2.6, 0.55, -0.15), Vector3(2.2, -0.35, -0.12), Vector3(1.4, -0.95, -0.1)]
		"heaven": return [Vector3(1.6, 2.3, -0.12), Vector3(2.35, 1.8, -0.14), Vector3(2.65, 1.0, -0.16), Vector3(2.5, 0.1, -0.14), Vector3(2.0, -0.65, -0.12), Vector3(1.3, -1.0, -0.1)]
	return [Vector3(1.6, 2.1, -0.12), Vector3(2.35, 1.5, -0.14), Vector3(2.5, 0.6, -0.15), Vector3(2.15, -0.25, -0.12), Vector3(1.45, -0.85, -0.1)]


## A finger's bone from the wrist to [param tip] at [param u] (0..1), arched a little back.
static func _finger(tip: Vector3, u: float) -> Vector3:
	return WRIST.lerp(tip, u) + Vector3(0, 0, -0.06) * sin(PI * u)


## The arm from the shoulder (s 0) by the elbow (s 0.5) to the wrist (s 1).
static func _arm(s: float) -> Vector3:
	return SHOULDER.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(WRIST, s * 2.0 - 1.0)


## A point on the membrane panel between the bones [param a] and [param b] (each a spoke
## from the wrist: a finger tip, or HIP for the straight edge down to the trailing corner),
## [param u] out from the wrist, [param t] across. Exactly on the bones at t 0 and t 1, so
## neighbouring panels share their seam; the trailing edge scalloped, the middle billowed.
static func _panel(a: Vector3, b: Vector3, a_finger: bool, b_finger: bool, u: float, t: float) -> Vector3:
	var pa := _finger(a, u) if a_finger else WRIST.lerp(a, u)
	var pb := _finger(b, u) if b_finger else WRIST.lerp(b, u)
	var p := pa.lerp(pb, t)
	var bow := sin(PI * t)
	p = WRIST + (p - WRIST) * (1.0 - SCALLOP * bow * u * u * u)
	var n := (a - WRIST).cross(b - WRIST).normalized()
	if n.z > 0.0:
		n = -n
	return p + n * BILLOW * a.distance_to(b) * bow * sin(PI * minf(u * 1.15, 1.0))


## A point on the root membrane: between the arm (v 0) and the edge from the back down to
## the trailing corner (v 1); s 0 at the back, 1 at the wrist (where it meets WRIST -> HIP).
static func _root(s: float, v: float) -> Vector3:
	var low := ROOT_LOW.lerp(HIP, s)
	low = low.lerp(ELBOW, SCALLOP * 0.8 * sin(PI * s))
	var p := _arm(s).lerp(low, v)
	return p + Vector3(0, 0, -BILLOW * 0.9) * sin(PI * s) * sin(PI * v * 0.85)


## One vertex with every attribute the two surfaces read.
static func _vx(st: SurfaceTool, p: Vector3, n: Vector3, c: Color, uv := Vector2.ZERO, uv2 := Vector2.ZERO) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.set_uv(uv)
	st.set_uv2(uv2)
	st.add_vertex(p)


## A path along f(k / steps) for k in from..to steps.
static func _trace(f: Callable, from: float, to: float, steps: int) -> Array:
	var path: Array = []
	for k in steps + 1:
		path.append(f.call(lerpf(from, to, float(k) / steps)))
	return path


## The ★500's great rune sigil (one glow surface, upright about its origin): two rings
## and a dial of rays swaying one way, five lit chambers the other.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A revolver's cylinder of light framing the head (nothing crosses it): two gold arches
	# with a dial of rays outside them, and lit chambers swaying the other way.
	var r := 0.76
	_arch(st, r, 0.03, GOLD, 0.0, 4.0)
	_arch(st, r * 1.2, 0.022, Color("ffe89a"), 0.0, 4.0)
	for k in 17:
		var a := PI * 0.5 + deg_to_rad(HALO_OPEN) * (float(k) / 8.0 - 1.0)
		var d := Vector3(cos(a), sin(a), 0)
		var l := 0.2 if k % 2 == 0 else 0.1
		_tube(st, [d * (r * 1.2), d * (r * 1.2 + l * 0.3), d * (r * 1.2 + l)], [0.02, 0.034 if k % 2 == 0 else 0.022, 0.002], GOLD if k % 2 == 0 else VIOLET, 4, Vector2(float(k) / 24.0, 4.0), 4.0)
	for k in 5:
		var a := PI * 0.5 + deg_to_rad(HALO_OPEN - 14.0) * (float(k) / 2.0 - 1.0)
		var at := Vector3(cos(a), sin(a), 0) * r * 1.1
		_ball(st, at, 0.06, RUNE if k % 2 == 0 else Color("fff3c4"), Vector2(float(k) / 6.0, 5.0))
	var mesh := st.commit()
	_meshes["halo"] = mesh
	return mesh


## The additive glow behind the pair: a soft ring of light (and on the ★500, a crown of
## rays). Its middle is empty: the hair in front of it keeps its own colour from behind.
static func aura_mesh(p_tier: String) -> ArrayMesh:
	var key := "aura_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var heaven := p_tier == "heaven"
	var inner := Color("ffe6a0", 0.2) if heaven else Color("4dffc0", 0.15)
	var radius := 1.45 if heaven else 1.7
	var hollow := 0.66
	var n := 24
	for k in n:
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var none := Color(inner.r, inner.g, inner.b, 0.0)
		var d0 := Vector3(cos(a0), sin(a0), 0)
		var d1 := Vector3(cos(a1), sin(a1), 0)
		for band in [[hollow, none, hollow + 0.2, inner], [hollow + 0.2, inner, radius, none]]:
			for v in [[d0, 0], [d0, 2], [d1, 2], [d0, 0], [d1, 2], [d1, 0]]:
				_vx(st, v[0] * float(band[v[1]]), Vector3.BACK, band[int(v[1]) + 1], Vector2(0.0, 0.0))
	if heaven:
		# A crown of rays fanning up behind the head (held still, only flickering, so none
		# sweeps across the wings).
		for k in 13:
			var a := deg_to_rad(15.0 + 150.0 * float(k) / 12.0)
			var l := 2.0 if k % 2 == 0 else 1.5
			var w := 0.05
			var c := Color("fff0b8", 0.22) if k % 2 == 0 else Color("d8b0ff", 0.16)
			var tip := Color(c.r, c.g, c.b, 0.0)
			var d := Vector3(cos(a), sin(a), 0)
			var side := Vector3(-d.y, d.x, 0)
			for v in [[d * 0.86 + side * w, c], [d * l, tip], [d * 0.86 - side * w, c]]:
				_vx(st, v[0], Vector3.BACK, v[1], Vector2(float(k) / 13.0, 0.0))
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


## A tube along [param path]; [param phase] runs UV.x from start to end (a pulse's way)
## and [param kind] is the glow kind (UV.y; 0 in the body).
static func _tube(st: SurfaceTool, path: Array, radii: Array, color: Color, sides := 6, phase := Vector2.ZERO, kind := 0.0) -> void:
	var last := maxf(float(path.size() - 1), 1.0)
	for i in path.size() - 1:
		var p0: Vector3 = path[i]
		var p1: Vector3 = path[i + 1]
		var axis := (p1 - p0).normalized()
		var ref := Vector3.BACK if absf(axis.dot(Vector3.BACK)) < 0.9 else Vector3.UP
		var u := axis.cross(ref).normalized()
		var w := axis.cross(u).normalized()
		var r0 := float(radii[mini(i, radii.size() - 1)])
		var r1 := float(radii[mini(i + 1, radii.size() - 1)])
		var ph0 := lerpf(phase.x, phase.y, float(i) / last)
		var ph1 := lerpf(phase.x, phase.y, float(i + 1) / last)
		for s in sides:
			var a0 := TAU * float(s) / float(sides)
			var a1 := TAU * float(s + 1) / float(sides)
			var d0 := u * cos(a0) + w * sin(a0)
			var d1 := u * cos(a1) + w * sin(a1)
			for v in [[p0 + d0 * r0, d0, ph0], [p1 + d0 * r1, d0, ph1], [p1 + d1 * r1, d1, ph1], [p0 + d0 * r0, d0, ph0], [p1 + d1 * r1, d1, ph1], [p0 + d1 * r0, d1, ph0]]:
				_vx(st, v[0], v[1], color, Vector2(v[2], kind))


## A round knuckle (a small UV sphere); [param uv] its glow phase and kind.
static func _ball(st: SurfaceTool, at: Vector3, r: float, color: Color, uv := Vector2.ZERO) -> void:
	var rows := 5
	var sides := 8
	for i in rows:
		var t0 := PI * float(i) / rows
		var t1 := PI * float(i + 1) / rows
		for j in sides:
			var p0 := TAU * float(j) / sides
			var p1 := TAU * float(j + 1) / sides
			var quad := [[t0, p0], [t1, p0], [t1, p1], [t0, p0], [t1, p1], [t0, p1]]
			for q in quad:
				var d := Vector3(sin(q[0]) * cos(q[1]), cos(q[0]), sin(q[0]) * sin(q[1]))
				_vx(st, at + d * r, d, color, uv)


## A ring in the wing's plane, a pulse running once round it from [param phase].
static func _ring(st: SurfaceTool, at: Vector3, radius: float, thick: float, color: Color, phase := 0.0, kind := 1.0, segs := 24) -> void:
	var path: Array = []
	for k in segs + 1:
		var a := TAU * float(k) / float(segs)
		path.append(at + Vector3(cos(a), sin(a), 0) * radius)
	_tube(st, path, [thick], color, 4, Vector2(phase, phase + 1.0), kind)


## An open ring standing round the head, HALO_OPEN degrees down each side from its top.
static func _arch(st: SurfaceTool, radius: float, thick: float, color: Color, phase := 0.0, kind := 4.0, segs := 28) -> void:
	var path: Array = []
	var radii: Array = []
	for k in segs + 1:
		var u := float(k) / segs * 2.0 - 1.0
		var a := PI * 0.5 + deg_to_rad(HALO_OPEN) * u
		path.append(Vector3(cos(a), sin(a), 0) * radius)
		radii.append(thick * (1.0 - 0.75 * pow(absf(u), 5.0)))
	_tube(st, path, radii, color, 4, Vector2(phase, phase + 1.0), kind)


## A small rune mote (an octahedron) the glow shader drifts and fades: [param kind] 2 a
## mote, 3 an ember; [param seed] where in its life it starts.
static func _diamond(st: SurfaceTool, at: Vector3, r: float, color: Color, seed := 0.0, kind := 2.0) -> void:
	var axes := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var a: Vector3 = axes[0] * sx * r
				var b: Vector3 = axes[1] * sy * r * 1.6
				var c: Vector3 = axes[2] * sz * r
				var n := (a + b + c).normalized()
				for p in [a, b, c]:
					_vx(st, at + p, n, color, Vector2(seed, kind), Vector2(at.x, at.y))


## A covert leaf (a scale or a feather): a solid lens from [param base] along [param along],
## [param width] wide, its tip shading toward [param tip_color], facing [param face].
## [param point] sharpens it (a feather) from a rounded scale (0).
static func _leaf(st: SurfaceTool, base: Vector3, along: Vector3, width: float, color: Color, tip_color: Color, face := 1.0, point := 0.0) -> void:
	var side := along.cross(Vector3.BACK).normalized() * width
	var n := Vector3(0, 0, face)
	var pts: Array = []
	for k in 7:
		var t := float(k) / 6.0
		var round_half := sin(PI * minf(t * 0.62 + 0.38, 1.0)) * (1.0 - t * 0.2) if t > 0.0 else 0.55
		var sharp_half := sin(PI * minf(t * 1.1, 1.0)) * (1.0 - t * 0.3)
		var half := lerpf(round_half, sharp_half, point)
		# A scale bulges a little off the skin in its middle.
		var bulge := n * width * 0.25 * sin(PI * t)
		pts.append([base + along * t + side * half + bulge, base + along * t - side * half + bulge, t])
	for k in 6:
		var a: Array = pts[k]
		var b: Array = pts[k + 1]
		for v in [[a[0], a[2]], [b[0], b[2]], [b[1], b[2]], [a[0], a[2]], [b[1], b[2]], [a[1], a[2]]]:
			_vx(st, v[0], n, color.lerp(tip_color, float(v[1]) * 0.75))
