class_name GunslingerWingArt
extends Node3D
## The gunslinger's wings (every tier): a pair of DEVIL wings split angel and devil: the
## LEFT wing white (pearl membranes on pale bones), the RIGHT wing black (night membranes on
## dark bones). Each is bat-like: an arm (shoulder, elbow, wrist) with finger bones fanning
## from the wrist, one continuous membrane stretched between them with a shallow scalloped
## trailing edge (never a notch, never a hole), a claw at every finger tip and a thumb claw at
## the wrist, and the class's rune gunnery on top: rune glyphs down the bones, a revolver's
## six chambers in a rune ring at the wrist and a rune medallion harness at the back.
##
## Light lives in the membrane: it glows through near the bones and the wrist (pearl and
## gold in the white wing; crimson, emerald or violet in the black, over a field of
## twinkling star specks), veins of light branch through it with a pulse running out from
## the wrist, and a shimmer runs along its glowing hem. The tiers grade up in grandeur:
##   lv100    (ปีกเทพอสูรนักแม่นปืน, ItemData.WING_INFO)  4 fingers; a gold / crimson rim
##                  and veins, rune glyphs pulsing down the arm, one rune ring
##   star100  (ปีกลำกล้องดารา, StarWingData)         5 fingers; gold claws, rune lines and
##                  glyphs down every finger, a rune sigil in every panel, a second
##                  scalloped membrane layered along the arm, star specks, drifting rune
##                  motes, two rune rings
##   dragon   (the Dragon God's, DragonWingArt)      5 fingers on a gold arm with jade
##                  fingers; jade scales armouring the arm and the leading finger, gold
##                  horn spines along the top and an elbow spur, emerald veins and a double
##                  emerald-and-gold rim, jade flame embers rising off the hem, a jade
##                  glow behind the back
##   heaven   (the ★500 set's, Star500WingArt)       6 fingers, wider; pearl-and-gold
##                  bones, two rows of layered feathers over a covert membrane, violet
##                  starfield, a double rim, three rune rings, a great rune sigil turning
##                  behind the head with light rays and a gold glow, a stronger flap
## Built in code once per tier and side (two surfaces: the body, membrane and bones in one
## unshaded shader; the runes in an unshaded glow shader whose pulses, motes and embers
## move in the vertex stage, no particles), shared by every wearer; no lights. The ★500
## and Dragon God pairs add one additive glow mesh behind (left out of a crowd's light
## dress). [param light] and the lowest quality hold every shader still. It answers to the
## wing clips (DragonWingArt._clips: Idle, Flap, Glide, Fold, Unfold keying beat, fold, air),
## so HeroVisual poses it like any pair. Model space is the chibi's (x side, y up, z front),
## authored in metres at the hero's size under Fit.

const FIT := 1.0 / 2.45
const BACK := Vector3(0.0, 0.57, -0.09)
const PIVOT := Vector3(0.1, 0.06, -0.12)
const SIZE := 0.62
## The ★500 pair spreads a little wider.
const HEAVEN_SIZE := 0.7
const SHOULDER := Vector3.ZERO
const ELBOW := Vector3(0.48, 0.42, -0.04)
const WRIST := Vector3(0.9, 1.05, -0.08)
const WHITE := [Color("f6f2ea"), Color("d8d2c8"), Color("fffaf0")]  # membrane, membrane edge, bone
const BLACK := [Color("1a1622"), Color("2a2434"), Color("3a3446")]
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
		# The model's +X is the hero's left: the white wing there, the black on its right.
		var white: bool = side > 0.0
		mi.name = "Wing" + ("L" if white else "R")
		mi.mesh = wing_mesh(tier, white)
		mi.set_surface_override_material(0, body_material(tier, white, still))
		mi.set_surface_override_material(1, glow_material(still))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		mi.set_meta("side", side)
		_fit.add_child(mi)
		_wings.append(mi)
	# The harness between the shoulder blades: a gold rune medallion the two wing sockets
	# meet in, so no seam shows where the wings leave the back.
	var harness := MeshInstance3D.new()
	harness.name = "Harness"
	harness.mesh = harness_mesh(tier)
	harness.set_surface_override_material(0, body_material("harness", true, still))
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
		aura.position = HALO_AT + Vector3(0, 0.0, 0.04) if tier == "heaven" else Vector3(0, 0.25, -0.5)
		aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aura.set_meta("no_outline", true)
		_fit.add_child(aura)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


## Places the wings for the current beat and fold (the left one mirrors the right).
func _place() -> void:
	if _fit == null or _wings.size() < 2:
		return
	var size := (HEAVEN_SIZE if tier == "heaven" else SIZE) * lerpf(1.0, 0.5, fold)
	var amp: float = BEAT[maxi(TIERS.find(tier), 0)]
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 96.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


# ---------------------------------------------------------------------------
# Materials: three small shaders built in code
# ---------------------------------------------------------------------------

## The body: membranes (UV2.x 1) and solid bones, claws, scales and feathers (UV2.x 0) in
## one unshaded pass. A membrane vertex carries UV (how far from the wrist, how far toward
## the trailing edge), UV2.y (how near a bone) and COLOR.a (across its panel).
const BODY_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform vec4 glow_col : source_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform vec4 vein_col : source_color = vec4(0.9, 0.8, 0.5, 1.0);
uniform vec4 rim_col : source_color = vec4(1.0, 0.82, 0.35, 1.0);
uniform vec4 star_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float glow_amt = 0.4;
uniform float vein_amt = 0.8;
uniform float stars = 0.0;
uniform float shimmer = 0.4;
uniform float motion = 1.0;
varying vec3 v_pos;
varying vec4 v_info;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	v_pos = VERTEX;
	v_info = vec4(UV, UV2);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(abs(dot(n, normalize(VIEW))), 0.0, 1.0);
	float key = smoothstep(-0.3, 0.9, dot(n, normalize(vec3(0.3, 0.8, 0.5))));
	float t = TIME * motion;
	vec3 col = COLOR.rgb;
	if (v_info.z < 0.5) {
		// Solid: a lit ridge, inked toward the silhouette.
		col *= mix(0.6, 1.0, smoothstep(0.05, 0.6, facing)) * mix(0.85, 1.08, key);
		col = mix(col, min(col * 1.3 + 0.1, vec3(1.0)), smoothstep(0.82, 1.0, facing) * 0.45);
	} else {
		float flow = v_info.x;
		float edge = v_info.y;
		float bone = v_info.w;
		float across = COLOR.a;
		col *= mix(0.9, 1.04, key);
		// Light through the skin: strongest by the bones and the wrist, breathing.
		float breathe = 0.82 + 0.18 * sin(t * 1.6);
		float inner = clamp(bone * 0.85 + (1.0 - flow) * (1.0 - flow) * 0.35, 0.0, 1.0) * (1.0 - edge * 0.6) * breathe;
		col = mix(col, glow_col.rgb, clamp(inner * glow_amt, 0.0, 1.0));
		// The star field: specks twinkling in the skin.
		if (stars > 0.0) {
			vec2 g = v_pos.xy * 24.0;
			vec2 cell = floor(g);
			float h = hash(cell);
			vec2 off = vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5;
			float r = length(fract(g) - 0.5 - off * 0.55);
			float rw = max(fwidth(r), 0.001);
			float tw = 0.5 + 0.5 * sin(t * (1.5 + h * 3.0) + h * 40.0);
			float s = step(1.0 - stars, h) * (1.0 - smoothstep(0.07, 0.07 + rw * 1.5, r));
			float haze = step(1.0 - stars, h) * (1.0 - smoothstep(0.0, 0.32, r)) * 0.35;
			col = mix(col, star_col.rgb, clamp((s + haze) * (0.35 + 0.65 * tw), 0.0, 1.0));
		}
		// Veins fanning from the wrist, branching between, a pulse running out along them.
		float k = across * 2.0 + 0.06 * sin(edge * 8.0 + across * 9.0);
		float d = abs(fract(k) - 0.5);
		float w = max(fwidth(k), 0.0005);
		float trunk = (1.0 - smoothstep(0.014, 0.014 + w * 1.5, d)) * smoothstep(0.06, 0.22, edge) * (1.0 - smoothstep(0.9, 0.97, edge));
		float b = edge * 6.0 + d * 3.2;
		float bd = abs(fract(b) - 0.5);
		float bw = max(fwidth(b), 0.0005);
		float branch = (1.0 - smoothstep(0.03, 0.03 + bw * 1.5, bd)) * smoothstep(0.03, 0.1, d) * (1.0 - smoothstep(0.24, 0.42, d)) * smoothstep(0.25, 0.5, edge) * (1.0 - smoothstep(0.88, 0.95, edge));
		float pulse = 0.5 + 0.5 * sin(flow * 10.0 - t * 2.6);
		pulse = pulse * pulse * pulse;
		float vl = clamp(trunk * (0.5 + 0.5 * pulse) + branch * (0.12 + 0.3 * pulse), 0.0, 1.0) * vein_amt;
		col = mix(col, vein_col.rgb, vl);
		// The hem: a glowing band along the trailing edge, a shimmer running along it.
		float sh = 0.5 + 0.5 * sin(v_pos.x * 5.0 + v_pos.y * 5.0 - t * 3.2);
		float hem = smoothstep(0.84, 1.0, edge);
		col = mix(col, rim_col.rgb, hem * hem * (0.3 + shimmer * (0.25 + 0.45 * sh * sh)));
	}
	ALBEDO = col;
}
"""

## The runes: unshaded vertex colours; UV.y the kind (0 steady, 1 a pulse running along
## UV.x, 2 a drifting mote, 3 a rising ember, 4 / 5 turning about the mesh's origin), UV2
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
		float a = t * (UV.y > 4.5 ? -0.22 : 0.3);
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
		b = 0.88 + 0.22 * sin(t * 1.4 + v_phase * 6.28);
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


## The body material of a tier's wing (or of the harness: "harness").
static func body_material(p_tier: String, white: bool, still := false) -> ShaderMaterial:
	var key := "body_%s_%s_%s" % [p_tier, white, still]
	if not _mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = _shader("body", BODY_SHADER)
		var look := _look(p_tier if p_tier in TIERS else "lv100", white)
		for p in ["glow_col", "vein_col", "star_col", "glow_amt", "vein_amt", "stars", "shimmer"]:
			mat.set_shader_parameter(p, look[p])
		mat.set_shader_parameter("rim_col", look.rim)
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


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


## A tier's colours for the white or the black wing.
static func _look(p_tier: String, white: bool) -> Dictionary:
	var l := {
		"membrane": WHITE[0] if white else BLACK[0], "edge": WHITE[1] if white else BLACK[1],
		"arm": WHITE[2] if white else BLACK[2], "finger": WHITE[2] if white else BLACK[2],
		"knuckle": WHITE[2] if white else BLACK[2],
		"claw": Color("e8e0d0") if white else Color("141018"), "rune": RUNE, "rune2": GOLD,
		"rim": GOLD if white else CRIMSON, "rim2": GOLD,
		"glow_col": Color("ffe2a0") if white else Color("5a1028"), "glow_amt": 0.3 if white else 0.38,
		"vein_col": Color("e6c26a") if white else Color("c0284a"), "vein_amt": 0.55,
		"star_col": GOLD if white else Color("ffd6e0"), "stars": 0.0, "shimmer": 0.35,
		"mote": GOLD if white else CRIMSON, "mote2": RUNE,
	}
	match p_tier:
		"star100":
			l.claw = GOLD
			l.glow_col = Color("ffdc96") if white else Color("85163c")
			l.glow_amt = 0.35 if white else 0.42
			l.vein_col = Color("f0bf4a") if white else Color("ff3a5c")
			l.stars = 0.035 if white else 0.09
			l.shimmer = 0.6
			l["layer"] = Color("efe6d2") if white else Color("241c30")
			l["layer_edge"] = Color("e8d6aa") if white else Color("3a2440")
		"dragon":
			l.membrane = Color("f4f7ef") if white else Color("0f1816")
			l.edge = Color("e2f1e6") if white else Color("163c32")
			l.arm = DragonGearData.GOLD if white else DragonGearData.GOLD.darkened(0.25)
			l.finger = Color("8fe6c6") if white else Color("1d8f70")
			l.knuckle = DragonGearData.GOLD
			l.claw = DragonGearData.GOLD
			l.rune = DragonGearData.GLOW
			l.rune2 = DragonGearData.GOLD
			l.rim = Color("3ae8a8")
			l.rim2 = DragonGearData.GOLD
			l.glow_col = Color("e8eec0") if white else Color("0b5a44")
			l.glow_amt = 0.4 if white else 0.42
			l.vein_col = Color("22b886") if white else Color("3cf0b0")
			l.vein_amt = 0.6 if white else 0.5
			l.star_col = Color("4cd6a2") if white else Color("a8ffe0")
			l.stars = 0.03 if white else 0.07
			l.shimmer = 0.75
			l.mote = DragonGearData.GLOW
			l.mote2 = DragonGearData.GOLD
			l["scale"] = DragonGearData.JADE if white else DragonGearData.JADE_DEEP.lightened(0.1)
			l["scale_tip"] = DragonGearData.JADE_LIGHT if white else DragonGearData.JADE
		"heaven":
			l.membrane = Color("fbf7ee") if white else Color("17121f")
			l.edge = Color("f1e9d6") if white else Color("2e2244")
			l.arm = (WHITE[2] as Color).lerp(Star500Gear.GOLD, 0.45) if white else (BLACK[2] as Color).lerp(Star500Gear.GOLD, 0.3)
			l.finger = (WHITE[2] as Color).lerp(Star500Gear.GOLD, 0.25) if white else (BLACK[2] as Color).lerp(VIOLET, 0.2)
			l.knuckle = Star500Gear.GOLD
			l.claw = GOLD
			l.rim = GOLD if white else VIOLET
			l.rim2 = Color("fff6d8") if white else GOLD
			l.glow_col = Color("ffe6a8") if white else Color("4c1c86")
			l.glow_amt = 0.32 if white else 0.6
			l.vein_col = Color("e2b04a") if white else Color("c886ff")
			l.vein_amt = 0.6 if white else 0.65
			l.star_col = Color("ffe9a0") if white else Color("efe2ff")
			l.stars = 0.06 if white else 0.16
			l.shimmer = 1.0
			l.mote = GOLD if white else VIOLET
			l.mote2 = Color("fff6d8")
			l["layer"] = Color("f6ecd4") if white else Color("261a3a")
			l["layer_edge"] = Color("f0d590") if white else Color("40285e")
			l["feather"] = Color("ffffff") if white else Color("3a2a58")
			l["feather_tip"] = Color("e8b038") if white else Color("a66bff")
	return l


# ---------------------------------------------------------------------------
# The mesh: one wing, built once per tier and colour
# ---------------------------------------------------------------------------

## Where the membrane meets the back (below the shoulder) and the trailing corner it sweeps
## out to (the bat's "hip"): the root edge runs SHOULDER -> ROOT_LOW, hugging the back.
const ROOT_LOW := Vector3(-0.04, -0.52, 0.02)
const HIP := Vector3(0.36, -0.78, -0.05)
## The membrane grid (radial and across steps per panel) and the trailing scallop: the
## edge between two finger tips dips in by this share of the panel's reach, a shallow
## curve, never a notch.
const STEPS := 7
const SCALLOP := 0.09
## The membrane's billow: its middle bellies back by this share of a panel's span.
const BILLOW := 0.07
const CRIMSON := Color("ff3a5c")
const VIOLET := Color("b25cff")
## The ★500 sigil's centre (in Fit space): behind the head.
const HALO_AT := Vector3(0.0, 0.74, -0.62)


## Finger tips by tier (the wing's x out, y up; z a little back), first finger highest.
static func _tips(p_tier: String) -> Array:
	match p_tier:
		"lv100": return [Vector3(1.6, 1.85, -0.12), Vector3(2.3, 1.15, -0.14), Vector3(2.25, 0.2, -0.12), Vector3(1.6, -0.6, -0.1)]
		"heaven": return [Vector3(1.55, 2.2, -0.12), Vector3(2.25, 1.75, -0.14), Vector3(2.6, 0.95, -0.16), Vector3(2.5, 0.05, -0.14), Vector3(2.0, -0.7, -0.12), Vector3(1.3, -1.05, -0.1)]
	return [Vector3(1.6, 2.0, -0.12), Vector3(2.35, 1.45, -0.14), Vector3(2.5, 0.6, -0.15), Vector3(2.2, -0.25, -0.12), Vector3(1.55, -0.85, -0.1)]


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


## How near [param p] lies to a bone (1 on it, 0 a panel's half-width away).
static func _bone_near(p: Vector3, tips: Array) -> float:
	var d := minf(p.distance_to(Geometry3D.get_closest_point_to_segment(p, SHOULDER, ELBOW)), p.distance_to(Geometry3D.get_closest_point_to_segment(p, ELBOW, WRIST)))
	for tip: Vector3 in tips:
		d = minf(d, p.distance_to(Geometry3D.get_closest_point_to_segment(p, WRIST, tip)))
	var k := clampf(1.0 - d / 0.32, 0.0, 1.0)
	return k * k


## One vertex with every attribute the two surfaces read.
static func _vx(st: SurfaceTool, p: Vector3, n: Vector3, c: Color, uv := Vector2.ZERO, uv2 := Vector2.ZERO) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.set_uv(uv)
	st.set_uv2(uv2)
	st.add_vertex(p)


## A membrane over a grid f(i / steps_u, j / steps_v), its normals from the grid itself.
## Each vertex carries how far it lies from the wrist and toward the trailing edge (the
## u axis, or v when [param outer_on_u] is false), how near a bone, and across (COLOR.a),
## all functions of the point, so neighbouring sheets agree on their shared seams.
static func _sheet(st: SurfaceTool, f: Callable, steps_u: int, steps_v: int, inner: Color, outer: Color, tips: Array, outer_on_u := true, z_shift := 0.0) -> void:
	var pts: Array = []
	var near: Array = []
	for i in steps_u + 1:
		var row: Array = []
		var nrow: Array = []
		for j in steps_v + 1:
			var p: Vector3 = f.call(float(i) / steps_u, float(j) / steps_v)
			row.append(p + Vector3(0, 0, z_shift))
			nrow.append(_bone_near(p, tips))
		pts.append(row)
		near.append(nrow)
	for i in steps_u:
		for j in steps_v:
			var quad := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]
			for q in quad:
				var qi: int = q[0]
				var qj: int = q[1]
				var du: Vector3 = pts[mini(qi + 1, steps_u)][qj] - pts[maxi(qi - 1, 0)][qj]
				var dv: Vector3 = pts[qi][mini(qj + 1, steps_v)] - pts[qi][maxi(qj - 1, 0)]
				var w := float(qi) / steps_u if outer_on_u else float(qj) / steps_v
				var across := float(qj) / steps_v if outer_on_u else float(qi) / steps_u
				var p: Vector3 = pts[qi][qj]
				var c := inner.lerp(outer, w * w)
				c.a = across
				_vx(st, p, du.cross(dv).normalized(), c, Vector2(clampf(p.distance_to(WRIST) / 2.4, 0.0, 1.0), w), Vector2(1.0, near[qi][qj]))


## A path along f(k / steps) for k in from..to steps.
static func _trace(f: Callable, from: float, to: float, steps: int) -> Array:
	var path: Array = []
	for k in steps + 1:
		path.append(f.call(lerpf(from, to, float(k) / steps)))
	return path


static func wing_mesh(p_tier: String, white: bool) -> ArrayMesh:
	var key := "%s_%s" % [p_tier, "white" if white else "black"]
	if _meshes.has(key):
		return _meshes[key]
	var look := _look(p_tier, white)
	var membrane: Color = look.membrane
	var edge: Color = look.edge
	var arm_bone: Color = look.arm
	var bone: Color = look.finger
	var knuckle: Color = look.knuckle
	var claw: Color = look.claw
	var rune: Color = look.rune
	var rune2: Color = look.rune2
	var rim: Color = look.rim
	var rank := TIERS.find(p_tier)
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tips := _tips(p_tier)
	# The spokes from the wrist: every finger, then the straight edge to the trailing corner.
	var spokes: Array = tips.duplicate()
	spokes.append(HIP)
	# Membranes: one continuous, subdivided sheet per panel, sharing every seam on a bone.
	for i in spokes.size() - 1:
		var a: Vector3 = spokes[i]
		var b: Vector3 = spokes[i + 1]
		var b_finger := i + 1 < tips.size()
		_sheet(body, func(u: float, t: float) -> Vector3: return _panel(a, b, true, b_finger, u, t), STEPS, STEPS, membrane, edge, tips)
	_sheet(body, func(s: float, v: float) -> Vector3: return _root(s, v), STEPS + 1, STEPS, membrane, edge, tips, false)
	# The layered membrane over the arm (★100 and ★500): a second, scalloped sheet laid on
	# both faces of the root membrane.
	if look.has("layer"):
		for face in [-1.0, 1.0]:
			_sheet(body, func(s: float, v: float) -> Vector3: return _covert(s, v), 10, 3, look.layer, look.layer_edge, tips, false, 0.022 * face)
			_tube(glow, _trace(func(s: float) -> Vector3: return _covert(s, 1.0) + Vector3(0, 0, 0.026 * face), 0.03, 0.97, 24), [0.008], rune2 if white else rim, 4, Vector2(0.0, 1.5), 1.0)
	# Bones: tapered round tubes with knuckles; the shoulder joint a socket into the back.
	_tube(body, _trace(func(s: float) -> Vector3: return _arm(s), 0.0, 1.0, 8), [0.075, 0.06, 0.055, 0.05, 0.06, 0.05, 0.045, 0.042, 0.05], arm_bone, 8)
	_ball(body, SHOULDER, 0.12, arm_bone)
	_tube(body, [SHOULDER, SHOULDER + Vector3(-0.16, -0.02, 0.06)], [0.11, 0.09], arm_bone, 8)
	_ball(body, SHOULDER + Vector3(-0.16, -0.02, 0.06), 0.09, arm_bone)
	_ball(body, ELBOW, 0.075, knuckle)
	_ball(body, WRIST, 0.07, knuckle)
	for tip: Vector3 in tips:
		_tube(body, _trace(func(u: float) -> Vector3: return _finger(tip, u), 0.0, 1.0, 6), [0.04, 0.034, 0.03, 0.026, 0.021, 0.016, 0.012], bone, 6)
		_ball(body, _finger(tip, 0.5), 0.036, knuckle)
		# The claw at the tip, curving on along the finger.
		var dir: Vector3 = (tip - WRIST).normalized()
		_tube(body, [tip, tip + dir * 0.12 + Vector3(0, -0.03, 0), tip + dir * 0.18 + Vector3(0, -0.1, 0)], [0.03, 0.018, 0.002], claw, 6)
	# The thumb at the wrist: a short bone and a hooked claw.
	var thumb := WRIST + Vector3(0.02, 0.14, 0.04)
	_tube(body, [WRIST, thumb], [0.04, 0.03], bone, 6)
	_tube(body, [thumb, thumb + Vector3(0.0, 0.08, 0.01), thumb + Vector3(-0.07, 0.12, 0.02)], [0.032, 0.02, 0.002], claw, 6)
	# The rune gunnery: gold studs down the arm, rune glyphs pulsing out along the bones,
	# the revolver's six chambers in a rune ring at the wrist.
	for k in 4:
		_ball(body, _arm(0.15 + 0.22 * float(k)) + Vector3(0, 0, -0.05), 0.032, GOLD)
	_ball(body, SHOULDER + Vector3(0, 0, -0.1), 0.05, GOLD)
	var glyphs := 5 + rank
	for k in glyphs:
		var s := 0.1 + 0.85 * float(k) / float(glyphs - 1)
		var at := _arm(s)
		var along := (_arm(minf(s + 0.05, 1.0)) - _arm(maxf(s - 0.05, 0.0))).normalized()
		_glyph(glow, at, along, 0.066, k, rune if k % 2 == 0 else rune2, s * 0.45, 0.07 - 0.02 * s)
	if rank >= 1:
		for f in tips.size():
			var tip: Vector3 = tips[f]
			for face in [-1.0, 1.0]:
				_tube(glow, _trace(func(u: float) -> Vector3: return _finger(tip, u) + Vector3(0, 0, 0.034 * face), 0.12, 0.88, 6), [0.008, 0.006], rune, 4, Vector2(0.45, 1.0), 1.0)
			for g in 2:
				var u := 0.32 + 0.3 * float(g)
				_glyph(glow, _finger(tip, u), (tip - WRIST).normalized(), 0.05, f + g, rune2, 0.45 + 0.55 * u, 0.048 - 0.028 * u)
	var rings := 1 if rank == 0 else (3 if rank == 3 else 2)
	for r in rings:
		var radius := 0.15 + 0.07 * float(r)
		for face in [-1.0, 1.0]:
			_ring(glow, WRIST + Vector3(0, 0, (0.05 + 0.01 * float(r)) * face), radius, 0.013, rune if r % 2 == 0 else rune2, float(r) * 0.3)
	for k in 6:
		var ang := TAU * float(k) / 6.0
		for face in [-1.0, 1.0]:
			_ball(glow, WRIST + Vector3(cos(ang) * 0.15, sin(ang) * 0.15, 0.07 * face), 0.026, rune, Vector2(float(k) / 6.0, 1.0))
	# The rim: a glowing line all along the trailing edge, thicker by tier, a light running
	# along it; the grander tiers add a second line just inside.
	var rim_r := 0.013 + 0.003 * float(rank)
	var edge_len := float(spokes.size())
	for i in spokes.size() - 1:
		var a: Vector3 = spokes[i]
		var b: Vector3 = spokes[i + 1]
		var b_finger := i + 1 < tips.size()
		var ph := Vector2(float(i) / edge_len, float(i + 1) / edge_len) * 2.0
		_tube(glow, _trace(func(t: float) -> Vector3: return _panel(a, b, true, b_finger, 1.0, t), 0.0, 1.0, 10), [rim_r], rim, 4, ph, 1.0)
		if rank >= 2:
			_tube(glow, _trace(func(t: float) -> Vector3: return _panel(a, b, true, b_finger, 0.95, t), 0.0, 1.0, 10), [0.007], look.rim2, 4, ph + Vector2(0.5, 0.5), 1.0)
	var root_ph := Vector2(edge_len - 1.0, edge_len) / edge_len * 2.0
	_tube(glow, _trace(func(s: float) -> Vector3: return _root(s, 1.0), 1.0, 0.0, 10), [rim_r], rim, 4, root_ph, 1.0)
	if rank >= 2:
		_tube(glow, _trace(func(s: float) -> Vector3: return _root(s, 0.95), 1.0, 0.0, 10), [0.007], look.rim2, 4, root_ph + Vector2(0.5, 0.5), 1.0)
	# Star tiers: a rune sigil in every panel lighting in turn, rune motes drifting off the
	# trailing edge (the Dragon God's: jade flame embers rising from it).
	if rank >= 1:
		for i in spokes.size() - 1:
			var a: Vector3 = spokes[i]
			var b: Vector3 = spokes[i + 1]
			var b_finger := i + 1 < tips.size()
			var c := _panel(a, b, true, b_finger, 0.62, 0.5)
			var n := (_panel(a, b, true, b_finger, 0.7, 0.5) - c).cross(_panel(a, b, true, b_finger, 0.62, 0.6) - c).normalized()
			_sigil(glow, c, n, 0.06 + 0.012 * float(rank), rim, float(i) / float(spokes.size()))
		var motes := 8 + 4 * rank
		for k in motes:
			var i := k % (spokes.size() - 1)
			var b_finger := i + 1 < tips.size()
			var at := _panel(spokes[i], spokes[i + 1], true, b_finger, 0.97, 0.2 + 0.6 * fmod(float(k) * 0.37, 1.0))
			var seed := fmod(float(k) * 0.618, 1.0)
			if p_tier == "dragon":
				_diamond(glow, at + Vector3(0, 0, -0.03), 0.032, look.mote if k % 3 != 0 else look.mote2, seed, 3.0)
			else:
				_diamond(glow, at + Vector3(0, 0, -0.04), 0.024 + 0.006 * float(rank), look.mote if k % 2 == 0 else look.mote2, seed, 2.0)
		if p_tier == "dragon":
			# Embers off the root's hem too.
			for k in 4:
				var at := _root(0.2 + 0.2 * float(k), 0.97)
				_diamond(glow, at + Vector3(0, 0, -0.03), 0.03, look.mote, fmod(float(k) * 0.41 + 0.2, 1.0), 3.0)
	if p_tier == "dragon":
		_dragon(body, glow, look, white, tips)
	elif p_tier == "heaven":
		_feathers(body, glow, look, tips)
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


## The covert membrane laid over the arm: from the arm (v 0) a third of the way down the
## root membrane, its lower edge scalloped in shallow lobes.
static func _covert(s: float, v: float) -> Vector3:
	var lobes := 0.78 + 0.22 * absf(cos(PI * s * 4.0))
	var depth := (0.36 + 0.06 * sin(PI * s)) * lobes * smoothstep(0.0, 0.12, s)
	return _root(s, v * maxf(depth, 0.02))


## The Dragon God's armour: jade scales shingled along the arm and the leading finger on
## both faces, gold horn spines along the top of the arm and an elbow spur.
static func _dragon(body: SurfaceTool, glow: SurfaceTool, look: Dictionary, white: bool, tips: Array) -> void:
	var scale_c: Color = look.scale
	var scale_tip: Color = look.scale_tip
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face)
		# Two rows down the arm, the lower row's scales between the upper's.
		for row in 2:
			var count := 13 - row
			for k in count:
				var s := 0.04 + 0.92 * (float(k) + 0.5 * float(row)) / float(count)
				var base := _root(s, 0.02 + 0.1 * float(row))
				var down := _root(s, 0.2 + 0.1 * float(row)) - _root(s, 0.0)
				var out := (_arm(minf(s + 0.1, 1.0)) - _arm(maxf(s - 0.1, 0.0))).normalized()
				_leaf(body, base + z * (0.03 + 0.012 * float(row)), (down * 0.8 + out * 0.08), 0.06 + 0.012 * float(k % 2), scale_c, scale_tip, face)
		# Down the leading finger and over the thumb side of the wrist.
		var lead: Vector3 = tips[0]
		for k in 8:
			var u := 0.06 + 0.8 * float(k) / 7.0
			var base := _finger(lead, u)
			var along := (_finger(lead, minf(u + 0.12, 1.0)) - base) + Vector3(0.03, -0.06, 0)
			_leaf(body, base + z * 0.032, along, 0.05 - 0.02 * u, scale_c, scale_tip, face)
		# Scales on the upper arm's top edge as well.
		for k in 6:
			var s := 0.08 + 0.85 * float(k) / 5.0
			var base := _arm(s)
			var along := (_arm(minf(s + 0.12, 1.0)) - base)
			_leaf(body, base + z * 0.04, along * 1.1, 0.05, scale_c.lerp(DragonGearData.GOLD, 0.2), scale_tip, face)
	# Horn spines along the top of the arm, the largest at the elbow, swept back.
	for k in 7:
		var s := 0.08 + 0.84 * float(k) / 6.0
		var at := _arm(s)
		var d := (_arm(minf(s + 0.05, 1.0)) - _arm(maxf(s - 0.05, 0.0))).normalized()
		var up := Vector3(-d.y, d.x, 0.0).normalized()
		var size := 0.15 + 0.15 * sin(PI * s)
		var mid := at + up * size * 0.6 - d * size * 0.25
		var tip := at + up * size - d * size * 0.65
		_tube(body, [at, mid], [0.034, 0.02], DragonGearData.GOLD, 6)
		_tube(body, [mid, tip], [0.019, 0.002], Color("b9ffe6") if white else DragonGearData.JADE, 6)
	# Short spines down the leading finger.
	var lead_tip: Vector3 = tips[0]
	for k in 3:
		var u := 0.25 + 0.22 * float(k)
		var at := _finger(lead_tip, u)
		var d := (lead_tip - WRIST).normalized()
		var up := Vector3(-d.y, d.x, 0.0).normalized()
		_tube(body, [at, at + up * 0.09 - d * 0.05], [0.018, 0.002], DragonGearData.GOLD, 5)
	# The elbow spur.
	_tube(body, [ELBOW, ELBOW + Vector3(0.1, -0.12, -0.02), ELBOW + Vector3(0.12, -0.24, -0.04)], [0.04, 0.022, 0.002], DragonGearData.GOLD, 6)
	# The dragon's eye: a jade gem in the wrist ring, ringed in gold.
	for face in [-1.0, 1.0]:
		_ball(glow, WRIST + Vector3(0, 0, 0.075 * face), 0.05, DragonGearData.GLOW, Vector2(0.0, 1.0))


## The ★500's plumage: two rows of feathers layered over the covert membrane on both
## faces, each with a gold quill.
static func _feathers(body: SurfaceTool, glow: SurfaceTool, look: Dictionary, tips: Array) -> void:
	var c: Color = look.feather
	var tip_c: Color = look.feather_tip
	for face in [-1.0, 1.0]:
		var z := Vector3(0, 0, face)
		for row in 2:
			var count := 11 - 2 * row
			var reach := 0.6 if row == 0 else 0.36
			for k in count:
				var s := 0.06 + 0.9 * (float(k) + 0.5 * float(row)) / float(count)
				var base := _root(s, 0.0)
				var down := _root(s, reach * (0.75 + 0.25 * sin(PI * s))) - base
				var out := (_arm(minf(s + 0.1, 1.0)) - _arm(maxf(s - 0.1, 0.0))).normalized()
				var along := down + out * 0.12
				var lift := z * (0.045 + 0.018 * float(row))
				_leaf(body, base + lift, along, 0.1 - 0.015 * float(row), c, tip_c, face, 1.0)
				# The quill: a gold line down the feather.
				_tube(glow, [base + lift + z * 0.006 + along * 0.05, base + lift + z * 0.006 + along * 0.85], [0.006, 0.003], GOLD, 3, Vector2(s * 0.45, s * 0.45 + 0.1), 1.0)


## The harness medallion: a flattened gold boss, its left half pearl and its right night,
## a rune ring of the tier's colour round it (two in the grander tiers).
static func harness_mesh(p_tier := "lv100") -> ArrayMesh:
	var key := "harness_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 6
	var sides := 16
	var flat := Vector3(0.2, 0.17, 0.08)
	var gold := DragonGearData.GOLD if p_tier == "dragon" else GOLD
	for i in rows:
		var t0 := PI * float(i) / rows
		var t1 := PI * float(i + 1) / rows
		for j in sides:
			var p0 := TAU * float(j) / sides
			var p1 := TAU * float(j + 1) / sides
			for q in [[t0, p0], [t1, p0], [t1, p1], [t0, p0], [t1, p1], [t0, p1]]:
				var d := Vector3(sin(q[0]) * cos(q[1]), cos(q[0]), sin(q[0]) * sin(q[1]))
				var c: Color = gold.darkened(0.15)
				if d.z < -0.55:
					c = WHITE[2] if d.x > 0.0 else BLACK[2]
				_vx(body, d * flat, (d / flat).normalized(), c)
	var rune := DragonGearData.GLOW if p_tier == "dragon" else (VIOLET if p_tier == "heaven" else RUNE)
	var ring: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		ring.append(Vector3(cos(a) * 0.15, sin(a) * 0.125, -0.07))
	_tube(glow, ring, [0.012], rune, 4, Vector2(0.0, 1.0), 1.0)
	if p_tier != "lv100":
		var outer: Array = []
		for k in 25:
			var a := TAU * float(k) / 24.0
			outer.append(Vector3(cos(a) * 0.19, sin(a) * 0.16, -0.05))
		_tube(glow, outer, [0.008], gold, 4, Vector2(1.0, 0.0), 1.0)
	if p_tier == "dragon":
		_ball(glow, Vector3(0, 0, -0.085), 0.045, DragonGearData.GLOW, Vector2(0.0, 1.0))
	body.index()
	glow.index()
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


## The ★500's great rune sigil (one glow surface, upright about its origin): an outer
## ring of rune ticks turning one way, a hexagram and an inner ring the other, six orbs.
static func halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes["halo"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A band of runes framing the head (nothing crosses it): two gold rings, a ring of rune
	# ticks outside them, and between them six orbs on a violet ring turning the other way.
	var r := 0.6
	_ring(st, Vector3.ZERO, r, 0.016, GOLD, 0.0, 4.0, 48)
	_ring(st, Vector3.ZERO, r * 1.16, 0.01, Color("fff3c4"), 0.0, 4.0, 48)
	for k in 24:
		var a := TAU * float(k) / 24.0
		var d := Vector3(cos(a), sin(a), 0)
		var l := 0.1 if k % 2 == 0 else 0.055
		_tube(st, [d * (r * 1.16), d * (r * 1.16 + l)], [0.011, 0.003], GOLD if k % 2 == 0 else VIOLET, 3, Vector2(float(k) / 24.0, 4.0), 4.0)
	_ring(st, Vector3.ZERO, r * 1.08, 0.008, VIOLET, 0.5, 5.0, 48)
	for k in 6:
		var a := PI * 0.5 + TAU * float(k) / 6.0
		var at := Vector3(cos(a), sin(a), 0) * r * 1.08
		_ball(st, at, 0.032, RUNE if k % 2 == 0 else GOLD, Vector2(float(k) / 6.0, 5.0))
		# A small diamond rune on each orb's outer side.
		var d := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-d.y, d.x, 0)
		_tube(st, [at + d * 0.05, at + d * 0.09 + side * 0.03, at + d * 0.13, at + d * 0.09 - side * 0.03, at + d * 0.05], [0.007], Color("fff3c4"), 3, Vector2(float(k) / 6.0, 5.0), 5.0)
	var mesh := st.commit()
	_meshes["halo"] = mesh
	return mesh


## The additive glow behind the pair: a soft disc (and on the ★500, a crown of rays).
static func aura_mesh(p_tier: String) -> ArrayMesh:
	var key := "aura_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var heaven := p_tier == "heaven"
	var inner := Color("ffe6a0", 0.2) if heaven else Color("4dffc0", 0.15)
	var radius := 1.3 if heaven else 1.6
	var n := 24
	for k in n:
		var a0 := TAU * float(k) / n
		var a1 := TAU * float(k + 1) / n
		var outer := Color(inner.r, inner.g, inner.b, 0.0)
		for v in [[Vector3.ZERO, inner], [Vector3(cos(a0), sin(a0), 0) * radius, outer], [Vector3(cos(a1), sin(a1), 0) * radius, outer]]:
			_vx(st, v[0], Vector3.BACK, v[1], Vector2(0.0, 0.0))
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
			for v in [[d * 0.72 + side * w, c], [d * l, tip], [d * 0.72 - side * w, c]]:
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


## A rune glyph lying on a bone on both faces (a few flat strokes: a diamond, a chevron
## with a bar, a cross, a triangle, by [param shape]), lit when a pulse passes [param phase].
static func _glyph(st: SurfaceTool, at: Vector3, along: Vector3, size: float, shape: int, color: Color, phase: float, lift: float) -> void:
	var across := Vector3(-along.y, along.x, 0.0).normalized()
	var strokes: Array = [
		[Vector2(-1, 0), Vector2(0, 0.6), Vector2(0, 0.6), Vector2(1, 0), Vector2(1, 0), Vector2(0, -0.6), Vector2(0, -0.6), Vector2(-1, 0)],
		[Vector2(-0.7, 0.6), Vector2(0.3, 0), Vector2(0.3, 0), Vector2(-0.7, -0.6), Vector2(0.8, 0.6), Vector2(0.8, -0.6)],
		[Vector2(-1, 0), Vector2(1, 0), Vector2(0, 0.65), Vector2(0, -0.65), Vector2(-0.6, 0.4), Vector2(-0.6, -0.4)],
		[Vector2(-0.8, -0.6), Vector2(0, 0.65), Vector2(0, 0.65), Vector2(0.8, -0.6), Vector2(0.8, -0.6), Vector2(-0.8, -0.6)],
	][shape % 4]
	var w := size * 0.13
	for face in [-1.0, 1.0]:
		var n := Vector3(0, 0, face)
		var lifted := at + n * lift
		for k in range(0, strokes.size(), 2):
			var a: Vector2 = strokes[k]
			var b: Vector2 = strokes[k + 1]
			var pa := lifted + (along * a.x + across * a.y) * size * 0.5
			var pb := lifted + (along * b.x + across * b.y) * size * 0.5
			var side := (pb - pa).cross(n).normalized() * w
			var quad := [pa + side, pb + side, pb - side, pa + side, pb - side, pa - side]
			for p: Vector3 in quad:
				_vx(st, p, n, color, Vector2(phase, 1.0))


## A rune sigil lying in the membrane (a ring with a six-chamber star inside), centred on
## the sheet so it shows from both faces; it lights when a pulse passes [param phase].
static func _sigil(st: SurfaceTool, at: Vector3, n: Vector3, r: float, color: Color, phase: float) -> void:
	var u := n.cross(Vector3.UP if absf(n.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).normalized()
	var w := n.cross(u).normalized()
	var ring: Array = []
	for k in 19:
		var a := TAU * float(k) / 18.0
		ring.append(at + (u * cos(a) + w * sin(a)) * r)
	_tube(st, ring, [0.007], color, 4, Vector2(phase, phase), 1.0)
	for k in 3:
		var a := TAU * float(k) / 3.0
		var b := a + PI / 3.0
		_tube(st, [at + (u * cos(a) + w * sin(a)) * r * 0.75, at + (u * cos(b + TAU / 3.0) + w * sin(b + TAU / 3.0)) * r * 0.75], [0.006], color, 4, Vector2(phase, phase), 1.0)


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
