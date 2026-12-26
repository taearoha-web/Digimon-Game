class_name CostumeArt
extends RefCounted
## The reward-shop costumes' own pieces (RewardShop.COSTUMES), built in code from
## primitives, sweeps and sheets: every costume dyes the outfit (HeroVisual) and adds
## layers on several bones, so it still reads on a hero in the 250-star set with big
## wings and an aura:
##   kitsune    nine fluffy fox tails fanned behind the hips (cream tips, swaying), big
##              fox ears with cream insides, a fur ruff round the neck, foxfire wisps
##   celestial  small white feathered wings (left off under gear wings), a starlit
##              shoulder capelet with a gold star clasp, a bright halo, twinkling stars
##   royal      (RoyalCostume) the mantle of state: crimson velvet bordered in ermine and
##              gold, to the heels (a train from the belt under gear wings)
##   shadow     (ShadowCostume) bat wings veined with light (left off under gear wings), a
##              ringed tail with a glowing spade tip, violet smoke
##   seafoam    (SeafoamCostume) a fighting fish's veil of coral-rayed fins (a train under
##              gear wings), a fin behind each ear, bubbles
##   sakura     a blossoming sakura branch hair ornament with tassels, an obi with a big
##              bow and ribbon tails at the back, falling petals
##   midnight   a starry night cape (a capelet under gear wings) with a high collar,
##              crescent horns, a gold crescent moon pin, a few faint stars
##   loykrathong the Loy Krathong festival's costume (LoyKrathong, exchanged for pieces or
##              festival points): a gold lotus crown with a tiered spire and ear ornaments,
##              a gold sabai across the chest with a jewelled collar and a hanging end, a
##              gold belt with a ruby buckle and a silk front panel, gold armlets, little
##              krathong candle lights drifting round
##   santa      the Christmas festival's costume (Christmas, gift boxes or pieces): a red
##              Santa hat with a fluffy white brim and a drooping tip with a pompom, a white
##              fur collar with gold buttons down the front, a black belt with a gold
##              buckle over a fur hem, fur cuffs, snowflakes drifting down round the wearer
##   maze_sovereign เทพราชันหนึ่งในใต้หล้า, หนึ่งในใต้หล้า's crown (MazeCrown, a week's reward): an
##              imperial crown of gold sun-flames over black velvet with the imperial jade,
##              a pearl finial, crown wings and jade ear tassels; a breathing sun halo
##              behind the head; a gold scale mantle with a high collar over a long black
##              brocade cape of gold dragon roundels; dragon-head gold pauldrons; a jade
##              belt with a sun buckle, a front panel and jade disc pendants; glints that
##              sweep up the gold; two golden dragons circling
##   dragon_god the isle-only costume (SkyIsleLoot, exchanged for fragments): gold dragon
##              antlers, a jade crest and ear fins, the dragon pearl on the brow, a long
##              scaled tail with gold dorsal spikes and a fin fan that sways, a scale
##              mantle with a spiked collar, gold clasps and chains (and a pointed scale
##              cape without gear wings), scale pauldrons, little spirit dragons flying round
##
## Everything is authored in the chibi's model space (x side, y up 0..1, z front) and
## HeroVisual mounts each part on its bone with the bone's rest undone. One mesh per
## bone, at most four surfaces (solid, sheet, sheet2, glow; or "finish", what goes with a
## whole outfit and is drawn in the gear's own finish), cached for every wearer;
## the costume shaders (shaders/costume*.gdshader) sway tails, ribbons and capes from
## the vertex data alone, so nothing runs per frame in script. The motes (motes()) are
## one mesh of camera-facing quads moved by their shader: left off at the lowest
## quality, under strict memory pressure and on the cheaply dressed players around
## (HeroVisual.decor_light). No lights, no particles, no shadow casting.

const SOLID := preload("res://shaders/costume_solid.gdshader")
const SHEET := preload("res://shaders/costume_sheet.gdshader")
const OUTLINE := preload("res://shaders/costume_outline.gdshader")
const MOTE := preload("res://shaders/costume_mote.gdshader")
const Court := preload("res://characters/regalia/court_kit.gd")
const Regal := preload("res://characters/regalia/regal_kit.gd")
const LAYERS: Array[String] = ["solid", "sheet", "sheet2", "glow"]
## The body's outline width in model units (HeroVisual: 0.012 x its gear scale).
const OUTLINE_WIDTH := 0.0045
const CACHE_LIMIT := 96
## Generous bounds: the sway moves tips and hems past their rest places.
const BOUNDS := AABB(Vector3(-0.9, -0.3, -0.9), Vector3(1.8, 1.9, 1.8))

## The bones each costume dresses and the part built on each.
const PARTS := {
	"kitsune": [["Head", "head"], ["Chest", "ruff"], ["Hips", "tails"]],
	"celestial": [["Head", "head"], ["Chest", "back"]],
	"royal": [["Chest", "back"]],
	"shadow": [["Chest", "back"], ["Hips", "tail"]],
	"seafoam": [["Head", "head"], ["Chest", "back"]],
	"sakura": [["Head", "head"], ["Hips", "obi"]],
	"midnight": [["Head", "head"], ["Chest", "back"]],
	"dragon_god": [["Head", "head"], ["Chest", "back"], ["Hips", "tail"], ["LeftUpperArm", "arm_l"], ["RightUpperArm", "arm_r"]],
	"loykrathong": [["Head", "head"], ["Chest", "back"], ["Hips", "belt"], ["LeftUpperArm", "arm_l"], ["RightUpperArm", "arm_r"]],
	"maze_sovereign": [["Head", "head"], ["Chest", "back"], ["Hips", "belt"], ["LeftUpperArm", "arm_l"], ["RightUpperArm", "arm_r"]],
	"santa": [["Head", "head"], ["Chest", "back"], ["Hips", "belt"], ["LeftUpperArm", "arm_l"], ["RightUpperArm", "arm_r"]],
}
## Each layer's look: sway (tip offset in model units), speed and lag down the piece,
## glow share, and for the cloth sheets the pattern, trim and lining (costume.gdshaderinc).
const STYLE := {
	"kitsune": {"solid": {"sway": Vector3(0.03, 0.012, 0.022), "speed": 1.35, "lag": 2.4}},
	"celestial": {"solid": {"sway": Vector3(0.0, 0.012, -0.018), "speed": 1.1, "lag": 1.0, "glow": 0.03},
		"sheet": {"pattern": 2.0, "trim": Color("ffd56a"), "trim_width": 0.06, "lining": Color("cfd6ff"), "speck": Color("ffe28a"), "glow": 0.08, "sway": Vector3(0.004, 0.0, -0.01), "speed": 1.3}},
	"royal": {"finish": {"sway": Vector3(0.01, 0.0, 0.034), "speed": 1.2, "lag": 2.6}},
	"shadow": {"finish": {"sway": Vector3(0.0, 0.03, 0.055), "speed": 1.5, "lag": 1.1}},
	"seafoam": {"finish": {"sway": Vector3(0.022, 0.02, 0.05), "speed": 1.5, "lag": 2.6}},
	"sakura": {"solid": {"sway": Vector3(0.014, 0.0, -0.014), "speed": 1.5, "lag": 2.0},
		"sheet": {"sway": Vector3(0.02, 0.0, -0.03), "speed": 1.4, "lag": 2.2, "trim": Color("ffd24a"), "trim_width": 0.07, "lining": Color("ffd0e2")}},
	"midnight": {"solid": {"glow": 0.06},
		"sheet": {"pattern": 1.0, "trim": Color("c9d4ff"), "trim_width": 0.03, "lining": Color("3a2a6a"), "speck": Color("eaf0ff"), "sway": Vector3(0.01, 0.0, -0.03), "speed": 1.15, "lag": 2.6},
		"sheet2": {"pattern": 1.0, "trim": Color("c9d4ff"), "trim_width": 0.12, "lining": Color("2a1f55"), "speck": Color("eaf0ff")}},
	"dragon_god": {"solid": {"sway": Vector3(0.05, 0.016, 0.02), "speed": 1.15, "lag": 3.0, "glow": 0.05},
		"sheet": {"pattern": 4.0, "trim": Color("ffd24a"), "trim_width": 0.05, "lining": Color("0d4a40"), "speck": Color("b8ffe0"), "sway": Vector3(0.01, 0.0, -0.03), "speed": 1.2, "lag": 2.6, "glow": 0.04},
		"sheet2": {"pattern": 4.0, "trim": Color("ffd24a"), "trim_width": 0.11, "lining": Color("0d4a40"), "speck": Color("b8ffe0"), "glow": 0.04}},
	"loykrathong": {"solid": {"sway": Vector3(0.006, 0.0, -0.012), "speed": 1.4, "lag": 1.6, "glow": 0.06},
		"sheet": {"pattern": 0.0, "trim": Color("e8264a"), "trim_width": 0.07, "lining": Color("c98a18"), "sway": Vector3(0.008, 0.0, -0.022), "speed": 1.3, "lag": 2.2, "glow": 0.08},
		"sheet2": {"pattern": 0.0, "trim": Color("ffcf3a"), "trim_width": 0.16, "lining": Color("8a1428"), "sway": Vector3(0.01, 0.0, 0.016), "speed": 1.5, "lag": 1.8}},
	# Santa's hat tip and pompom sway a little.
	"santa": {"solid": {"sway": Vector3(0.012, 0.0, -0.016), "speed": 1.6, "lag": 2.2, "glow": 0.04}},
	# The sovereign: glints sweep up its gold (shimmer) and its halo and gems breathe (pulse).
	"maze_sovereign": {"solid": {"sway": Vector3(0.012, 0.0, 0.016), "speed": 1.3, "lag": 1.6, "glow": 0.07, "shimmer": 0.9, "pulse": 0.35},
		"sheet": {"pattern": 5.0, "trim": Color("e0a32a"), "trim_width": 0.055, "lining": Color("8a1022"), "speck": Color("d9a030"), "sway": Vector3(0.012, 0.0, -0.034), "speed": 1.1, "lag": 2.6, "glow": 0.05, "shimmer": 0.6},
		"sheet2": {"pattern": 4.0, "trim": Color("fff0a0"), "trim_width": 0.1, "lining": Color("5a1a10"), "speck": Color("fff3b0"), "glow": 0.06, "shimmer": 0.8}},
}
## The drifting motes: how many, the quad shape (costume_mote.gdshader), colour, size in
## metres, the ring they keep (model units) and how they move.
const MOTES := {
	"kitsune": {"n": 3, "shape": 0.0, "color": Color("8fd8ff"), "size": 0.24, "r": [0.4, 0.47], "y": [0.5, 0.82], "orbit": 0.75, "bob": 0.05, "additive": 1.0},
	"celestial": {"n": 6, "shape": 1.0, "color": Color("fff0b0"), "size": 0.2, "r": [0.36, 0.5], "y": [0.2, 1.08], "orbit": 0.3, "bob": 0.03, "twinkle": 1.0, "additive": 1.0},
	"sakura": {"n": 9, "shape": 2.0, "color": Color("ffaacd"), "size": 0.1, "r": [0.28, 0.55], "y_lo": -0.02, "y_hi": 1.15, "rise": -0.075, "orbit": 0.15, "drift": 0.06, "spin": 1.3, "additive": 0.0},
	"shadow": {"n": 7, "shape": 4.0, "color": Color(0.55, 0.16, 0.85, 0.9), "size": 0.42, "r": [0.16, 0.3], "y_lo": 0.0, "y_hi": 0.34, "rise": 0.17, "orbit": 0.35, "drift": 0.03, "additive": 0.35},
	"seafoam": {"n": 6, "shape": 3.0, "color": Color("d4fbff"), "size": 0.13, "r": [0.32, 0.48], "y_lo": 0.05, "y_hi": 1.1, "rise": 0.1, "orbit": 0.25, "drift": 0.05, "additive": 0.5},
	"midnight": {"n": 4, "shape": 1.0, "color": Color("bcd0ff"), "size": 0.12, "r": [0.4, 0.5], "y": [0.45, 1.1], "orbit": 0.2, "twinkle": 1.0, "additive": 1.0},
	# Little spirit dragons flying head first round the wearer (shape 5, aligned to their path).
	# Little krathong candle lights drifting round the wearer.
	"loykrathong": {"n": 5, "shape": 0.0, "color": Color("ffc46a"), "size": 0.16, "r": [0.4, 0.5], "y": [0.25, 0.95], "orbit": 0.35, "bob": 0.05, "additive": 1.0},
	"dragon_god": {"n": 3, "shape": 5.0, "align": 1.0, "color": Color("7dffd0"), "size": 0.62, "r": [0.4, 0.5], "y": [0.3, 1.0], "orbit": 1.25, "bob": 0.07, "additive": 1.0},
	# Snowflakes drifting down round Santa (shape 6, a six-rayed flake turning slowly).
	"santa": {"n": 9, "shape": 6.0, "color": Color("e8f4ff"), "size": 0.13, "r": [0.3, 0.55], "y_lo": -0.02, "y_hi": 1.2, "rise": -0.06, "orbit": 0.12, "drift": 0.05, "spin": 0.6, "additive": 0.6},
	# Two golden imperial dragons circling the sovereign.
	"maze_sovereign": {"n": 2, "shape": 5.0, "align": 1.0, "color": Color("ffd24a"), "size": 0.74, "r": [0.46, 0.52], "y": [0.35, 1.0], "orbit": 1.0, "bob": 0.08, "additive": 1.0},
}

## How far a costume's headpiece lifts the name plates above it (the sovereign's crown and
## finial stand past where the plates sit).
const PLATE_LIFT := {"maze_sovereign": 0.5}

static var _meshes := {}
static var _materials := {}


static func plate_lift(id: String) -> float:
	return float(PLATE_LIFT.get(id, 0.0))


static func release_cache() -> void:
	_meshes.clear()
	_materials.clear()


## [[bone, part], ...] of costume id ([] for none).
static func parts(id: String) -> Array:
	return PARTS.get(id, [])


## The mesh node of one part (model-space authored; null when the part is empty, such
## as the celestial wings' place under gear wings). winged: gear wings or a cape are
## worn in the wing slot. outlined: the cartoon outline pass on the solid pieces.
static func piece(id: String, part: String, winged: bool, outlined: bool) -> MeshInstance3D:
	var mesh := mesh_of(id, part, winged)
	if mesh == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = "Costume_" + part
	mi.mesh = mesh
	var layers: Array = mesh.get_meta("layers", [])
	for i in mesh.get_surface_count():
		mi.set_surface_override_material(i, _material(id, String(layers[i]), outlined))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = BOUNDS
	mi.set_meta("no_outline", true)
	mi.set_meta("no_shadow_lod", true)
	mi.set_meta("costume_part", part)
	return mi


## The cached mesh of one part (null when empty).
static func mesh_of(id: String, part: String, winged: bool) -> ArrayMesh:
	var key := "%s|%s|%d" % [id, part, int(winged)]
	if _meshes.has(key):
		return _meshes[key]
	var b := _builder()
	match id:
		"kitsune": _kitsune(b, part)
		"celestial": _celestial(b, part, winged)
		"royal": _royal(b, winged)
		"shadow": _shadow(b, part, winged)
		"seafoam": _seafoam(b, part, winged)
		"sakura": _sakura(b, part)
		"midnight": _midnight(b, part, winged)
		"dragon_god": _dragon(b, part, winged)
		"loykrathong": _loykrathong(b, part)
		"maze_sovereign": _sovereign(b, part, winged)
		"santa": _santa(b, part)
	var mesh := _commit(b)
	if _meshes.size() >= CACHE_LIMIT:
		_meshes.erase(_meshes.keys()[0])
	_meshes[key] = mesh
	return mesh


## How many motes costume id shows now (0 at the lowest quality or under strict
## memory pressure; fewer at medium quality or while memory is tight).
static func mote_count(id: String) -> int:
	if not MOTES.has(id) or GameSettings.quality <= 0 or MemoryGuard.pressure >= 2:
		return 0
	return VfxBudget.count(int(MOTES[id].n))


## The costume's drifting motes as one mesh node in model space (null for none).
static func motes(id: String) -> MeshInstance3D:
	var n := mote_count(id)
	if n <= 0:
		return null
	var spec: Dictionary = MOTES[id]
	var key := "motes|%s|%d" % [id, n]
	if not _meshes.has(key):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("costume_motes_" + id)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var r: Array = spec.r
		var ys: Array = spec.get("y", [spec.get("y_lo", 0.0), spec.get("y_hi", 1.0)])
		var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
		for k in n:
			var a := TAU * (float(k) + rng.randf_range(-0.25, 0.25)) / float(n)
			var rad := rng.randf_range(float(r[0]), float(r[1]))
			var home := Vector3(cos(a) * rad, rng.randf_range(float(ys[0]), float(ys[1])), sin(a) * rad)
			var phase := (float(k) + rng.randf()) / float(n)
			if float(spec.get("align", 0.0)) > 0.5:
				# Aligned motes (the spirit dragons) all turn at one pace (the shader's pace
				# is by fract(phase * 7.31)), so they stay spread round the wearer.
				phase = float(k * 3 + 1) / 7.31
			var size := float(spec.size) * rng.randf_range(0.8, 1.15)
			for c in corners:
				st.set_color(spec.color)
				st.set_uv(c)
				st.set_uv2(Vector2(phase, size))
				st.set_normal(Vector3.BACK)
				st.add_vertex(home)
			var i := k * 4
			for j in [0, 1, 2, 0, 2, 3]:
				st.add_index(i + j)
		_meshes[key] = st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "CostumeMotes"
	mi.mesh = _meshes[key]
	mi.material_override = _mote_material(id)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = BOUNDS
	mi.set_meta("no_outline", true)
	mi.set_meta("no_shadow_lod", true)
	mi.set_meta("costume_motes", true)
	return mi


# --- Materials ------------------------------------------------------------------------

static func _material(id: String, layer: String, outlined: bool) -> ShaderMaterial:
	var key := "%s|%s|%d" % [id, layer, int(outlined and layer == "solid")]
	if _materials.has(key):
		return _materials[key]
	var style: Dictionary = (STYLE.get(id, {}) as Dictionary).get(layer if layer != "glow" else "solid", {})
	var mat := GearFinish.material(id).duplicate() as ShaderMaterial if layer == "finish" else ShaderMaterial.new()
	_sway_params(mat, style)
	if layer == "finish":
		_materials[key] = mat
		return mat
	mat.shader = SOLID if layer == "solid" or layer == "glow" else SHEET
	mat.set_shader_parameter("glow", 1.1 if layer == "glow" else float(style.get("glow", 0.0)))
	mat.set_shader_parameter("shimmer", float(style.get("shimmer", 0.0)))
	mat.set_shader_parameter("pulse", float(style.get("pulse", 0.0)))
	if layer == "sheet" or layer == "sheet2":
		mat.set_shader_parameter("pattern", float(style.get("pattern", 0.0)))
		mat.set_shader_parameter("trim_color", style.get("trim", Color.WHITE))
		mat.set_shader_parameter("trim_width", float(style.get("trim_width", 0.0)))
		mat.set_shader_parameter("ermine", float(style.get("ermine", 0.0)))
		mat.set_shader_parameter("lining_color", style.get("lining", Color(0.2, 0.1, 0.15)))
		mat.set_shader_parameter("speck_color", style.get("speck", Color.WHITE))
	if outlined and layer == "solid":
		var line := ShaderMaterial.new()
		line.shader = OUTLINE
		_sway_params(line, style)
		line.set_shader_parameter("width", OUTLINE_WIDTH)
		mat.next_pass = line
	_materials[key] = mat
	return mat


static func _sway_params(mat: ShaderMaterial, style: Dictionary) -> void:
	mat.set_shader_parameter("sway_amp", style.get("sway", Vector3.ZERO))
	mat.set_shader_parameter("sway_speed", float(style.get("speed", 1.6)))
	mat.set_shader_parameter("sway_lag", float(style.get("lag", 2.0)))


static func _mote_material(id: String) -> ShaderMaterial:
	var key := "motes|" + id
	if _materials.has(key):
		return _materials[key]
	var spec: Dictionary = MOTES[id]
	var mat := ShaderMaterial.new()
	mat.shader = MOTE
	for p in ["orbit", "rise", "y_lo", "y_hi", "bob", "drift", "twinkle", "spin", "shape", "additive", "align"]:
		if spec.has(p):
			mat.set_shader_parameter(p, float(spec[p]))
	if not spec.has("rise"):
		mat.set_shader_parameter("rise", 0.0)
	_materials[key] = mat
	return mat


# --- Building ---------------------------------------------------------------------------

static func _builder() -> Dictionary:
	var b := {}
	for layer in LAYERS:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		b[layer] = st
		b[layer + "_n"] = 0
	return b


static func _commit(b: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var layers: Array = []
	for layer in LAYERS:
		if int(b[layer + "_n"]) > 0:
			var st: SurfaceTool = b[layer]
			st.commit(mesh)
			layers.append(layer)
	if b.has("finish"):
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.finish)
		layers.append("finish")
	if layers.is_empty():
		return null
	mesh.set_meta("layers", layers)
	# How many tubes went in (tails, horns, cords): the tests count the nine tails by it.
	mesh.set_meta("sweeps", int(b.get("sweeps", 0)))
	return mesh


## The "finish" layer: what [param paint] draws with the gear's own kits (into StarGearArt's
## builder, in the frame of the bone at [param origin]), in the gear's own finish, so it is of
## one piece with the outfit (CostumeOutfit). [param free]: a point's sway data, as above.
static func _finished(b: Dictionary, origin: Vector3, paint: Callable, free: Callable) -> void:
	var k := StarGearArt._builder()
	paint.call(k)
	var st: SurfaceTool = k.solid
	st.index()
	var arrays := st.commit_to_arrays()
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var loose := PackedVector2Array()
	loose.resize(at.size())
	for i in at.size():
		loose[i] = free.call(at[i])
		at[i] += origin
	arrays[Mesh.ARRAY_VERTEX] = at
	arrays[Mesh.ARRAY_TEX_UV2] = loose
	b["finish"] = arrays


## One triangle, wound so its front faces where the vertex normals point.
static func _tri(b: Dictionary, layer: String, p: Array, n: Array, c: Array, uv: Array, fr: Array) -> void:
	var g: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if g.length_squared() < 1e-16:
		return
	var order := [0, 1, 2]
	# Godot's front faces wind clockwise: their cross product points away from the normal.
	if g.dot(n[0] + n[1] + n[2]) > 0.0:
		order = [0, 2, 1]
	var st: SurfaceTool = b[layer]
	for i in order:
		st.set_color(c[i])
		st.set_normal(n[i])
		st.set_uv(uv[i])
		st.set_uv2(fr[i])
		st.add_vertex(p[i])
	b[layer + "_n"] = int(b[layer + "_n"]) + 3


## A primitive (MeshKit) placed by pos / size / rot (degrees) or by `basis`; free is
## its sway data (Vector2) or a Callable(point) -> Vector2.
static func _prim(b: Dictionary, layer: String, mesh: Mesh, color: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO, free: Variant = Vector2.ZERO, basis_override: Variant = null) -> void:
	var basis: Basis = (basis_override as Basis) * Basis.from_scale(size) if basis_override is Basis else Basis.from_euler(rot * PI / 180.0) * Basis.from_scale(size)
	var xform := Transform3D(basis, pos)
	var nb := basis.inverse().transposed()
	var arrays := MeshArrays.of(mesh)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var count := idx.size() if not idx.is_empty() else verts.size()
	for t in range(0, count - 2, 3):
		var p := []
		var n := []
		var fr := []
		for j in 3:
			var k := idx[t + j] if not idx.is_empty() else t + j
			var at := xform * verts[k]
			p.append(at)
			n.append((nb * norms[k]).normalized())
			fr.append((free as Callable).call(at) if free is Callable else free)
		_tri(b, layer, p, n, [color, color, color], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], fr)


## A grid of rows x cols vertices (row-major) made into quads.
static func _grid(b: Dictionary, layer: String, rows: int, cols: int, P: Array, N: Array, C: Array, U: Array, F: Array) -> void:
	for r in rows - 1:
		for c in cols - 1:
			var i := r * cols + c
			for tri in [[i, i + cols, i + 1], [i + 1, i + cols, i + cols + 1]]:
				_tri(b, layer, [P[tri[0]], P[tri[1]], P[tri[2]]], [N[tri[0]], N[tri[1]], N[tri[2]]],
					[C[tri[0]], C[tri[1]], C[tri[2]]], [U[tri[0]], U[tri[1]], U[tri[2]]], [F[tri[0]], F[tri[1]], F[tri[2]]])


## A parametric sheet: pos(u, v) for u, v in 0..1, its colour(u, v), its sway data
## free(u, v) and `out` (Callable(point) -> Vector3), the side its front faces.
static func _surface(b: Dictionary, layer: String, rows: int, cols: int, pos: Callable, color: Callable, free: Callable, out: Callable) -> void:
	var P := []
	var N := []
	var C := []
	var U := []
	var F := []
	var e := 0.002
	for r in rows:
		var v := float(r) / float(rows - 1)
		for c in cols:
			var u := float(c) / float(cols - 1)
			var p: Vector3 = pos.call(u, v)
			var du: Vector3 = pos.call(minf(u + e, 1.0), v) - pos.call(maxf(u - e, 0.0), v)
			var dv: Vector3 = pos.call(u, minf(v + e, 1.0)) - pos.call(u, maxf(v - e, 0.0))
			var n := du.cross(dv)
			n = n.normalized() if n.length_squared() > 1e-14 else (out.call(p) as Vector3).normalized()
			if n.dot(out.call(p)) < 0.0:
				n = -n
			P.append(p)
			N.append(n)
			C.append(color.call(u, v))
			U.append(Vector2(u, v))
			F.append(free.call(u, v))
	_grid(b, layer, rows, cols, P, N, C, U, F)


## A tube along `pts` (sides around), radius(t), colour(t), sway data free(t) and an
## optional ridge(angle, t) multiplier for tufts; the first ring is closed with a cap.
static func _sweep(b: Dictionary, layer: String, pts: Array, sides: int, radius: Callable, color: Callable, free: Callable, ridge := Callable()) -> void:
	var rows := pts.size()
	var tangent := []
	for i in rows:
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var z: Vector3 = pts[mini(i + 1, rows - 1)]
		tangent.append((z - a).normalized())
	var t0: Vector3 = tangent[0]
	var side := t0.cross(Vector3.UP if absf(t0.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).normalized()
	var P := []
	var N := []
	var C := []
	var U := []
	var F := []
	var cols := sides + 1
	for i in rows:
		var tg: Vector3 = tangent[i]
		# Parallel transport keeps the rings from twisting along the curve.
		side = (side - tg * side.dot(tg)).normalized()
		var up := tg.cross(side).normalized()
		var t := float(i) / float(rows - 1)
		var r: float = radius.call(t)
		var col: Color = color.call(t)
		var fr: Vector2 = free.call(t)
		for k in cols:
			var a := TAU * float(k % sides) / float(sides)
			var dir := side * cos(a) + up * sin(a)
			var m: float = ridge.call(a, t) if ridge.is_valid() else 1.0
			P.append((pts[i] as Vector3) + dir * r * m)
			N.append(dir)
			C.append(col)
			U.append(Vector2(float(k) / float(sides), t))
			F.append(fr)
	_grid(b, layer, rows, cols, P, N, C, U, F)
	b["sweeps"] = int(b.get("sweeps", 0)) + 1
	# The root cap.
	var c0: Vector3 = pts[0]
	var back: Vector3 = -(tangent[0] as Vector3)
	for k in sides:
		_tri(b, layer, [c0, P[k], P[k + 1]], [back, back, back], [C[0], C[0], C[0]], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], [F[0], F[0], F[0]])


## A bevelled flat shape: the polygon `pts` (x, y; star-shaped about its middle) in
## the plane of `xf` (its z the thickness axis), rim colour(s) at the points and
## `middle` at the raised ridge. free: Vector2 or Callable(point) -> Vector2.
static func _flat(b: Dictionary, layer: String, pts: Array, xf: Transform3D, thick: float, middle: Color, rim: Variant, free: Variant = Vector2.ZERO) -> void:
	var mid := Vector2.ZERO
	for q in pts:
		mid += q
	mid /= float(pts.size())
	for face in [1.0, -1.0]:
		var peak := xf * Vector3(mid.x, mid.y, face * thick)
		for i in pts.size():
			var qa: Vector2 = pts[i]
			var qb: Vector2 = pts[(i + 1) % pts.size()]
			var pa := xf * Vector3(qa.x, qa.y, 0)
			var pb := xf * Vector3(qb.x, qb.y, 0)
			var n := (pa - peak).cross(pb - peak).normalized()
			var facing := (xf.basis * Vector3(0, 0, face)).normalized()
			if n.dot(facing) < 0.0:
				n = -n
			var ca: Color = (rim as Array)[i] if rim is Array else rim
			var cb: Color = (rim as Array)[(i + 1) % pts.size()] if rim is Array else rim
			var fp: Vector2 = (free as Callable).call(peak) if free is Callable else free
			var fa: Vector2 = (free as Callable).call(pa) if free is Callable else free
			var fb: Vector2 = (free as Callable).call(pb) if free is Callable else free
			_tri(b, layer, [peak, pa, pb], [n, n, n], [middle, ca, cb], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], [fp, fa, fb])


## A small low sphere for gems, pearls, beads and bells (48 triangles).
static var _dot_mesh: SphereMesh


static func _dot() -> Mesh:
	if _dot_mesh == null:
		_dot_mesh = SphereMesh.new()
		_dot_mesh.radius = 0.5
		_dot_mesh.height = 1.0
		_dot_mesh.radial_segments = 8
		_dot_mesh.rings = 4
	return _dot_mesh


static func _bezier(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: int) -> Array:
	var out := []
	for i in n:
		var t := float(i) / float(n - 1)
		var s := 1.0 - t
		out.append(p0 * s * s * s + p1 * 3.0 * s * s * t + p2 * 3.0 * s * t * t + p3 * t * t * t)
	return out


## Points through every control point (Catmull-Rom), `per` samples a span.
static func _spline(ctrl: Array, per: int) -> Array:
	var out := []
	for i in ctrl.size() - 1:
		var p0: Vector3 = ctrl[maxi(i - 1, 0)]
		var p1: Vector3 = ctrl[i]
		var p2: Vector3 = ctrl[i + 1]
		var p3: Vector3 = ctrl[mini(i + 2, ctrl.size() - 1)]
		for s in per:
			var t := float(s) / float(per)
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	out.append(ctrl[ctrl.size() - 1])
	return out


## A basis turning +Y onto dir.
static func _along(dir: Vector3) -> Basis:
	var d := dir.normalized()
	if d.dot(Vector3.UP) < -0.999:
		return Basis(Vector3.RIGHT, PI)
	return Basis(Quaternion(Vector3.UP, d))


## A transform whose x / y span the plane (x_axis, y_axis) at `at`, z its normal.
static func _plane(at: Vector3, x_axis: Vector3, y_axis: Vector3, scale := 1.0) -> Transform3D:
	var x := x_axis.normalized()
	var z := x.cross(y_axis).normalized()
	var y := z.cross(x).normalized()
	return Transform3D(Basis(x * scale, y * scale, z * scale), at)


## Sway data that grows with the distance from `root` over `length`.
static func _hang(root: Vector3, length: float, phase: float) -> Callable:
	return func(p: Vector3) -> Vector2: return Vector2(clampf(p.distance_to(root) / length, 0.0, 1.0), phase)


## Sway data that grows downwards from height `top` over `length`.
static func _drop(top: float, length: float, phase: float) -> Callable:
	return func(p: Vector3) -> Vector2: return Vector2(clampf((top - p.y) / length, 0.0, 1.0), phase)


static func _ellipse(rx: float, ry: float, n := 10, notch := 0.0) -> Array:
	var out := []
	for i in n:
		var a := TAU * float(i) / float(n)
		var r := 1.0 - notch * pow(maxf(0.0, cos(a - PI * 0.5)), 12.0)
		out.append(Vector2(cos(a) * rx * r, sin(a) * ry * r))
	return out


static func _star(outer: float, inner: float, points := 5, turn := 0.0) -> Array:
	var out := []
	for i in points * 2:
		var a := turn + PI * 0.5 + PI * float(i) / float(points)
		var r := outer if i % 2 == 0 else inner
		out.append(Vector2(cos(a) * r, sin(a) * r))
	return out


## A feather / leaf: pointed at the tip, rounder at the base, `length` along +y.
static func _leaf(length: float, width: float) -> Array:
	return [Vector2(0, 0), Vector2(width * 0.45, length * 0.18), Vector2(width * 0.5, length * 0.45), Vector2(width * 0.34, length * 0.75),
		Vector2(0, length), Vector2(-width * 0.34, length * 0.75), Vector2(-width * 0.5, length * 0.45), Vector2(-width * 0.45, length * 0.18)]


static func _crescent(r: float, thin := 0.55, n := 12) -> Array:
	# Outer arc then the inner arc back, offset to cut the moon.
	var out := []
	for i in n + 1:
		var a := lerpf(-PI * 0.78, PI * 0.78, float(i) / float(n))
		out.append(Vector2(cos(a + PI * 0.5) * -r, sin(a + PI * 0.5) * r).rotated(PI * 0.5))
	for i in range(n, -1, -1):
		var a := lerpf(-PI * 0.62, PI * 0.62, float(i) / float(n))
		out.append(Vector2(cos(a + PI * 0.5) * -r * thin + r * (1.0 - thin) * 0.9, sin(a + PI * 0.5) * r * 0.86).rotated(PI * 0.5))
	return out


# --- Kitsune (จิ้งจอกเก้าหาง) ------------------------------------------------------------

const FOX := Color("f47a26")
const FOX_DEEP := Color("d85a16")
const FOX_LIGHT := Color("ff9d4a")
const FOX_CREAM := Color("fff3e2")
const FOX_TIP := Color("4a2414")


static func _kitsune(b: Dictionary, part: String) -> void:
	match part:
		"head":
			for side in [-1.0, 1.0]:
				var base := Vector3(side * 0.142, 0.915, -0.005)
				var tilt := Basis(Vector3.FORWARD, side * deg_to_rad(20.0)) * Basis(Vector3.UP, side * deg_to_rad(-14.0)) * Basis(Vector3.RIGHT, deg_to_rad(-8.0))
				var outer := [Vector2(-0.07, 0), Vector2(-0.058, 0.08), Vector2(-0.03, 0.16), Vector2(0, 0.205), Vector2(0.03, 0.16), Vector2(0.058, 0.08), Vector2(0.07, 0)]
				var rims := []
				for q in outer:
					rims.append(FOX_TIP if q.y > 0.15 else (FOX_DEEP if q.y < 0.01 else FOX))
				_flat(b, "solid", outer, Transform3D(tilt, base), 0.026, FOX_LIGHT, rims)
				var inner := []
				for q in outer:
					inner.append(Vector2(q.x * 0.6, q.y * 0.7 + 0.012))
				_flat(b, "solid", inner, Transform3D(tilt, base + tilt * Vector3(0, 0, 0.018)), 0.01, FOX_CREAM, Color("ffd2b8"))
				# A tuft of cream fur at the ear's root.
				_prim(b, "solid", MeshKit.cone(), FOX_CREAM, base + tilt * Vector3(side * 0.02, 0.02, 0.03), Vector3(0.05, 0.07, 0.03), Vector3.ZERO, Vector2.ZERO, tilt * Basis(Vector3.FORWARD, side * 0.5))
		"ruff":
			var n := 18
			for k in n:
				var a := TAU * float(k) / float(n)
				var ring := Vector3(sin(a) * 0.118, 0.585, 0.035 + cos(a) * 0.104)
				var out := Vector3(sin(a), -0.55, cos(a) * 0.9)
				var col := FOX_CREAM if k % 2 == 0 else Color("ffe6c8")
				_prim(b, "solid", MeshKit.cone(), col, ring + out.normalized() * 0.03, Vector3(0.062, 0.085, 0.045), Vector3.ZERO, Vector2.ZERO, _along(out) * Basis(Vector3.UP, a))
			_prim(b, "solid", MeshKit.torus(), FOX_CREAM, Vector3(0, 0.592, 0.035), Vector3(0.27, 0.32, 0.245))
			# A red tassel cord with a little gold bell at the throat.
			_prim(b, "solid", MeshKit.torus(), Color("d8243a"), Vector3(0, 0.565, 0.04), Vector3(0.26, 0.12, 0.24), Vector3(8, 0, 0))
			_prim(b, "solid", _dot(), Color("ffd24a"), Vector3(0, 0.535, 0.158), Vector3.ONE * 0.034)
		"tails":
			var root := Vector3(0, 0.305, -0.055)
			for k in 9:
				var s := (float(k) - 4.0) / 4.0
				var th := s * deg_to_rad(88.0)
				var length := 0.47 - 0.07 * absf(s)
				var outward := Vector3(sin(th), cos(th), 0)
				var p0 := root + Vector3(s * 0.025, -0.01 * absf(s), 0)
				# Every other tail sits further back, so the fan layers instead of fusing.
				var depth := -0.19 - 0.05 * (1.0 - absf(s)) - (0.07 if k % 2 == 1 else 0.0)
				var curl := Vector3(-sin(th) * 0.09, 0.03 - 0.04 * absf(s), depth + 0.07)
				var pts := _bezier(p0, p0 + Vector3(s * 0.03, -0.06, -0.13), p0 + outward * length * 0.66 + Vector3(0, 0, depth),
					p0 + outward * length + curl, 13)
				var fat := 0.058 - 0.008 * absf(s)
				var phase := float(k) * 0.71
				_sweep(b, "solid", pts, 10,
					func(t: float) -> float: return maxf(0.016, fat * pow(maxf(sin(PI * pow(t, 0.72)), 0.0), 0.62)),
					func(t: float) -> Color:
						var c := FOX_DEEP.lerp(FOX, smoothstep(0.0, 0.25, t)).lerp(FOX_LIGHT, smoothstep(0.35, 0.62, t) * 0.6)
						return c.lerp(FOX_CREAM, smoothstep(0.66, 0.8, t)),
					func(t: float) -> Vector2: return Vector2(t, phase),
					func(a: float, t: float) -> float: return 1.0 + 0.16 * cos(5.0 * a + t * 9.0 + phase) * smoothstep(0.12, 0.4, t))


# --- Celestial (เทวดาแสงดาว) ---------------------------------------------------------------

const HOLY_GOLD := Color("ffd56a")
const HOLY_WHITE := Color("fbfaff")


static func _celestial(b: Dictionary, part: String, winged: bool) -> void:
	match part:
		"head":
			# The halo: a bright ring with six little stars, floating over the crown.
			var at := Vector3(0, 1.12, -0.05)
			var tilt := Basis(Vector3.RIGHT, deg_to_rad(-14.0))
			_prim(b, "glow", MeshKit.torus(), Color("ffc83a"), at, Vector3(0.4, 0.3, 0.4), Vector3.ZERO, Vector2.ZERO, tilt)
			_prim(b, "glow", MeshKit.torus(), Color("fff4c8"), at + Vector3(0, 0.006, 0), Vector3(0.37, 0.1, 0.37), Vector3.ZERO, Vector2.ZERO, tilt)
			for k in 8:
				var a := TAU * float(k) / 8.0
				var p := at + tilt * Vector3(cos(a) * 0.2, 0, sin(a) * 0.2)
				_flat(b, "glow", _star(0.045 if k % 2 == 0 else 0.03, 0.014, 4), Transform3D(Basis.IDENTITY, p + Vector3(0, 0.01, 0)), 0.008, Color.WHITE, Color("ffe07a"))
			# Little wings at the temples.
			for side in [-1.0, 1.0]:
				var root := Vector3(side * 0.235, 0.82, -0.04)
				for k in 3:
					var dir := Vector3(side * 0.55, 1.0 - 0.3 * k, -0.45).normalized()
					var xf := Transform3D(_along(dir) * Basis(Vector3.UP, side * 1.2), root)
					_flat(b, "solid", _leaf(0.14 - 0.028 * k, 0.05), xf, 0.007, HOLY_WHITE, [HOLY_WHITE, HOLY_WHITE, Color("eef0ff"), Color("ffeab0"), HOLY_GOLD, Color("ffeab0"), Color("eef0ff"), HOLY_WHITE])
		"back":
			_capelet(b, "sheet", 0.62, 0.17, 1.4, 0.115, 0.215, Color("f4f2ff"), Color("dcdcff"), 5.0, 0.1)
			# A gold star clasp at the throat.
			_flat(b, "glow", _star(0.042, 0.018, 5), Transform3D(Basis.IDENTITY, Vector3(0, 0.575, 0.128)), 0.012, Color("fff6c8"), HOLY_GOLD)
			if not winged:
				for side in [-1.0, 1.0]:
					_feather_wing(b, side)


## One small feathered wing on the back (side -1 / 1): long flight feathers fanned out
## and up, a row of shorter coverts over them.
static func _feather_wing(b: Dictionary, side: float) -> void:
	var root := Vector3(side * 0.045, 0.555, -0.085)
	var across := Vector3(side, 0.0, -0.32).normalized()
	var up := Vector3(0, 1, -0.22).normalized()
	var rows := [[7, 1.0, 0.0, Color("e4e7ff")], [5, 0.62, -0.012, Color("f4f2ff")]]
	for row in rows:
		var count: int = row[0]
		for k in count:
			var f := float(k) / float(count - 1)
			var ang := deg_to_rad(lerpf(78.0, -22.0, f))
			var dir := (across * cos(ang) + up * sin(ang)).normalized()
			var length: float = (0.16 + 0.12 * sin(PI * clampf(f * 1.1, 0.0, 1.0))) * float(row[1])
			var at := root + dir * 0.02 + across.cross(up) * float(row[2]) * side
			var xf := _plane(at, dir.cross(across.cross(up)), dir)
			var tipc := Color("ffe6a0") if row[1] > 0.9 else Color("e8eaff")
			var col: Color = row[3]
			_flat(b, "solid", _leaf(length, 0.05), xf, 0.008, col, [col, HOLY_WHITE, HOLY_WHITE, HOLY_WHITE.lerp(tipc, 0.5), tipc, HOLY_WHITE.lerp(tipc, 0.5), HOLY_WHITE, HOLY_WHITE], _hang(root, 0.3, 0.0))


# --- Royal (ราชันทองคำ) --------------------------------------------------------------------

# The coat, the crown and the ermine are RoyalCostume's; here the mantle of state.

static func _royal(b: Dictionary, winged: bool) -> void:
	var velvet := GearFinish.brocade(Color("a81130"))
	var gold := GearFinish.metal(Color("ffc548"))
	var fur := Color("fffcf6")
	# Under gear wings it is a train from the belt.
	var top := -0.09 if winged else 0.02
	var rows := [Vector4(-0.09, 0.128, 0.142, -0.02), Vector4(-0.22, 0.2, 0.22, -0.02), Vector4(-0.47, 0.29, 0.33, -0.03)] if winged else [Vector4(0.02, 0.104, 0.104, -0.016), Vector4(-0.08, 0.146, 0.146, -0.02), Vector4(-0.17, 0.19, 0.204, -0.026), Vector4(-0.475, 0.33, 0.39, -0.04)]
	var from := 112.0 if winged else 102.0
	_finished(b, Vector3(0, 0.51, 0.04), func(k: Dictionary) -> void:
		Court.robe(k, Vector3.ZERO, Basis.IDENTITY, rows, [velvet.darkened(0.06), velvet, velvet.lightened(0.05)], {"from": from, "to": 360.0 - from, "n": 24 if winged else 30, "steps": 5 if winged else 7, "folds": 5.0, "deep": 0.035, "shade": 0.3, "trim": fur, "band": 0.052, "side": 0.046, "line": [gold, 0.012], "lining": GearFinish.satin(Color("7a0c22")), "inset": 0.008, "weave": 0.8})
		var tail := Color("2b1c20")
		for r in 2:
			for i in 13 - r:
				var deg := lerpf(from + 4.0, 356.0 - from, (i + 0.5 * r) / 12.0)
				var out := Basis(Vector3.UP, deg_to_rad(deg)) * Vector3(0, 0.2, 1)
				Court.strip(k, Court.lay(rows, deg, rows[-1].x + 0.047 - 0.022 * r, 0.02, 0.0125, 2), out, func(u: float) -> float: return 0.013 * (1.0 - 0.75 * u), [tail, tail], {"bulge": 0.4})
		for s: float in [-1.0, 1.0]:
			for i in (7 if winged else 10):
				var y := lerpf(top - 0.03, -0.4, i / (6.0 if winged else 9.0))
				var deg := 180.0 + s * (180.0 - from - (3.0 if i % 2 == 0 else 7.0))
				Court.strip(k, Court.lay(rows, deg, y, 0.02, 0.0125, 2), Basis(Vector3.UP, deg_to_rad(deg)) * Vector3(0, 0.2, 1), func(u: float) -> float: return 0.012 * (1.0 - 0.75 * u), [tail, tail], {"bulge": 0.4}),
		func(p: Vector3) -> Vector2: return Vector2(pow(clampf((top - p.y) / 0.54, 0.0, 1.0), 1.2), p.x * 1.5))


## A short shoulder capelet: an arc round the back and sides, from height `top` down
## `length`, `spread` radians either side of the spine, radius r0 at the neck to r1 at
## the hem, hem points (count, depth) cut into it.
static func _capelet(b: Dictionary, layer: String, top: float, length: float, spread: float, r0: float, r1: float, col: Color, hem: Color, points: float, depth: float) -> void:
	_surface(b, layer, 9, 25,
		func(u: float, v: float) -> Vector3:
			var phi := (u * 2.0 - 1.0) * spread
			var cut := 1.0 + depth * absf(sin(u * PI * points)) if points > 0.0 else 1.0
			var vv := v * cut
			var rad := lerpf(r0, r1, pow(vv, 0.85))
			return Vector3(sin(phi) * rad * 1.08, top - vv * length, 0.035 - cos(phi) * rad),
		func(_u: float, v: float) -> Color: return col.lerp(hem, v),
		func(_u: float, v: float) -> Vector2: return Vector2(v * 0.6, 0.0),
		func(p: Vector3) -> Vector3: return Vector3(p.x, 0.2, p.z - 0.035))


## A long cape hanging from the shoulders: top height, length, width at the top and
## the hem, cloth colour into its hem colour, hem points (0 straight).
static func _long_cape(b: Dictionary, layer: String, top: float, length: float, w0: float, w1: float, col: Color, hem: Color, points: float) -> void:
	_surface(b, layer, 18, 15,
		func(u: float, v: float) -> Vector3:
			var s := u * 2.0 - 1.0
			var cut := 1.0 - 0.1 * absf(sin(u * PI * points)) if points > 0.0 else 1.0 + 0.04 * (1.0 - s * s)
			var vv := v * cut
			var half := lerpf(w0, w1, pow(vv, 0.8)) * 0.5
			var hug := 1.0 - smoothstep(0.0, 0.45, vv)
			var pleat := sin((u * 5.0) * TAU) * 0.012 * smoothstep(0.1, 1.0, vv)
			return Vector3(s * half, top - vv * length, -0.078 + s * s * 0.07 * hug - vv * 0.1 - pleat),
		func(_u: float, v: float) -> Color: return col.lerp(hem, smoothstep(0.1, 1.0, v)),
		func(_u: float, v: float) -> Vector2: return Vector2(pow(v, 1.2), 0.0),
		func(p: Vector3) -> Vector3: return Vector3(p.x * 0.3, 0.0, -1.0))


# --- Shadow (เงาอสูร) ------------------------------------------------------------------------

# The horns, the steel and the flames are ShadowCostume's; here the wings and the tail.

const Webbing := preload("res://characters/regalia/wings/webbing.gd")


static func _shadow(b: Dictionary, part: String, winged: bool) -> void:
	var steel := GearFinish.metal(Color("6d55ae"))
	var rim := GearFinish.metal(Color("cdbcfb"))
	var light := GearFinish.gem(Color("ff3ecb"))
	match part:
		"back":
			if winged:
				return
			_finished(b, Vector3(0, 0.51, 0.04), func(k: Dictionary) -> void:
				for s: float in [-1.0, 1.0]:
					_bat_wing(k, s, steel, rim, light),
				func(p: Vector3) -> Vector2: return Vector2(clampf((absf(p.x) - 0.05) / 0.62, 0.0, 1.0), 0.0))
		"tail":
			b["sweeps"] = 1
			_finished(b, Vector3(0, 0.3, 0.04), func(k: Dictionary) -> void:
				var line := Tailor.curve([Vector3(0, 0.03, -0.11), Vector3(-0.01, -0.09, -0.2), Vector3(-0.07, -0.18, -0.31), Vector3(-0.2, -0.17, -0.37), Vector3(-0.3, -0.06, -0.35), Vector3(-0.29, 0.06, -0.31), Vector3(-0.33, 0.15, -0.29)], 4)
				var fat := []
				for i in line.size():
					fat.append(lerpf(0.029, 0.0115, float(i) / (line.size() - 1)))
				Regal.tube(k, line, fat, [GearFinish.metal(Color("2c1a50")), GearFinish.metal(Color("4a3486")), steel], 8, {"ring": 0.12})
				var tip: Vector3 = line[-1]
				var up := (tip - (line[-3] as Vector3)).normalized()
				var x := up.cross(Vector3(0.2, 0, -1)).normalized()
				var turn := Basis(x, up, x.cross(up))
				var spade := [Vector2(0, 0.15), Vector2(0.034, 0.09), Vector2(0.075, 0.036), Vector2(0.066, -0.012), Vector2(0.03, -0.004), Vector2(0, -0.022), Vector2(-0.03, -0.004), Vector2(-0.066, -0.012), Vector2(-0.075, 0.036), Vector2(-0.034, 0.09)]
				Court.plaque(k, tip, turn, spade, rim, steel, 0.011, 0.74, true)
				for face: float in [1.0, -1.0]:
					Court.gem(k, tip + turn * Vector3(0, 0.042, face * 0.012), turn * Basis(Vector3.UP, 0.0 if face > 0.0 else PI), Vector3(0.034, 0.066, 0.016), light, null, "diamond"),
				func(p: Vector3) -> Vector2: return Vector2(clampf((Vector2(p.x, p.z + 0.11).length() - 0.05) / 0.36, 0.0, 1.0), 0.0))


## One wing in the chest's frame: an arm, four clawed fingers and the skin between them,
## night at the root, dusk at its scalloped edge, veined with light.
static func _bat_wing(k: Dictionary, s: float, steel: Color, rim: Color, light: Color) -> void:
	var root := Vector3(s * 0.035, 0.03, -0.15)
	var elbow := Vector3(s * 0.17, 0.2, -0.2)
	var wrist := Vector3(s * 0.33, 0.33, -0.21)
	var tips := [Vector3(s * 0.66, 0.5, -0.3), Vector3(s * 0.76, 0.2, -0.3), Vector3(s * 0.64, -0.1, -0.29), Vector3(s * 0.4, -0.3, -0.27)]
	var dusk := [Color("3a2478"), Color("6a44c8"), Color("b06cf6"), Color("ff96ec")].map(func(c: Color) -> Color: return GearFinish.satin(c))
	var bones := []
	for i in tips.size():
		bones.append(Webbing.bone(wrist, tips[i], [0.12, 0.1, 0.06, 0.02][i] * s, 3))
	bones.append(Webbing.bone(elbow, Vector3(s * 0.12, -0.24, -0.2), -0.05 * s, 3))
	for i in bones.size() - 1:
		Webbing.web(k, bones[i], bones[i + 1], [0.0, 0.3, 0.62, 0.84, 0.96, 0.96, 1.0], [dusk[0], dusk[1], dusk[1].lerp(dusk[2], 0.5), dusk[2], dusk[3], rim.darkened(0.05), rim], 0.24, -0.05, 0.12, 0.0, 1.0, 0.0, false, 5)
		var vein := []
		for j in 7:
			vein.append(Webbing.on(bones[i], bones[i + 1], 0.24 + 0.085 * j, 0.5 + (0.045 if j % 2 == 0 else -0.045), 0.24, -0.05))
		Webbing.strip(k, vein, 0.0075, light, 0.004)
	Webbing.web(k, [elbow, elbow.lerp(wrist, 0.5), wrist], [root, root.lerp(Vector3(s * 0.12, -0.24, -0.2), 0.3), elbow.lerp(Vector3(s * 0.12, -0.24, -0.2), 0.02)], [0.0, 0.5, 1.0], [dusk[0], dusk[0], dusk[0]], 0.0, 0.0)
	var arm := Tailor.curve([root, root.lerp(elbow, 0.5) + Vector3(-s * 0.012, 0.012, 0), elbow, elbow.lerp(wrist, 0.5) + Vector3(-s * 0.01, 0.014, 0), wrist], 3)
	Regal.tube(k, arm, [0.03, 0.028, 0.026, 0.026, 0.025, 0.025, 0.026, 0.023, 0.021, 0.02, 0.02, 0.021, 0.024], [GearFinish.metal(Color("3a2670")), steel, steel.lightened(0.1)], 8, {"ring": 0.08})
	for i in bones.size() - 1:
		var line: Array = bones[i].duplicate()
		var on: Vector3 = ((line[-1] as Vector3) - (line[-2] as Vector3)).normalized()
		line.append((line[-1] as Vector3) + on * 0.05 + Vector3(0, -0.012, 0))
		Regal.tube(k, line, Regal.taper(line.size(), 0.0165, 0.5), [steel, steel.lightened(0.1), rim, rim.lightened(0.3)], 6)
	# The thumb's hook over the wrist, a spur at the elbow, a stone in the joint.
	Regal.tube(k, Tailor.curve([wrist, wrist + Vector3(-s * 0.012, 0.06, -0.004), wrist + Vector3(s * 0.03, 0.115, -0.01), wrist + Vector3(s * 0.08, 0.125, -0.014)], 3), Regal.taper(10, 0.022, 0.7), [steel, rim, rim.lightened(0.3)], 6)
	Regal.tube(k, [elbow, elbow + Vector3(-s * 0.03, 0.05, -0.01), elbow + Vector3(-s * 0.036, 0.09, -0.012)], [0.018, 0.012, 0.0005], [steel, rim], 6)
	for face: float in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		Court.gem(k, wrist + turn * Vector3(0, 0, 0.018), turn, Vector3(0.032, 0.044, 0.016), light, rim, "diamond")


# --- Seafoam (คลื่นทะเล) -------------------------------------------------------------------
# The gown, the shells and the coral are SeafoamCostume's; here its fins.

const Veil := preload("res://characters/regalia/drake_kit.gd")


static func _seafoam(b: Dictionary, part: String, winged: bool) -> void:
	var deep := GearFinish.pearl(Color("2aa3c4"))
	var aqua := GearFinish.pearl(Color("7fdcec"))
	var foam := GearFinish.pearl(Color("eafcfb"))
	var coral := GearFinish.satin(Color("ff8a7c"))
	var ray := GearFinish.pearl(Color("ffd9cf"))
	match part:
		"head":
			# A fin behind each ear.
			_finished(b, Vector3(0, 0.665, 0.03), func(k: Dictionary) -> void:
				for s: float in [-1.0, 1.0]:
					var ribs := [[Vector3(s * 0.42, 1.0, -0.3), 0.19], [Vector3(s * 0.8, 0.75, -0.4), 0.225], [Vector3(s, 0.3, -0.45), 0.21], [Vector3(s, -0.15, -0.42), 0.17], [Vector3(s * 0.75, -0.55, -0.34), 0.115]]
					Veil.web(k, Vector3(s * 0.196, 0.135, -0.03), Vector3(-s * 0.35, 0.05, 1.0).normalized(), ribs, aqua, coral, ray, {"r": 0.0062, "sag": -0.06, "cup": 0.12, "claw": 0.02, "tip": foam, "band": 0.1}),
				func(p: Vector3) -> Vector2: return Vector2(clampf((absf(p.x) - 0.196) / 0.2, 0.0, 1.0), signf(p.x) * 0.5))
		"back":
			# The fighting fish's veil, open to both sides; under gear wings only its train.
			_finished(b, Vector3(0, 0.51, 0.04), func(k: Dictionary) -> void:
				for s: float in [-1.0, 1.0]:
					var root := Vector3(s * 0.008, -0.1 if winged else 0.0, -0.166)
					var face := Vector3(s * 0.32, 0.0, -1.0).normalized()
					for layer in (1 if winged else 2):
						var n := 5 if winged else 9 - 2 * layer
						var ribs := []
						for i in n:
							var u := float(i) / (n - 1)
							var a := deg_to_rad(lerpf(-34.0 if winged else 58.0 - 16.0 * layer, -93.0, u))
							var long := 0.36 if winged else lerpf(0.36, 0.5, u) + 0.1 * sin(PI * u)
							ribs.append([Vector3(s * cos(a), sin(a), -0.32 - 0.12 * layer), long * (1.0 - 0.36 * layer)])
						Veil.web(k, root + Vector3(0, 0, -0.012 * layer), face, ribs, deep.lerp(aqua, 0.35) if layer == 0 else deep, coral if layer == 0 else foam, ray, {"r": 0.0075, "sag": -0.08, "cup": 0.12, "claw": -0.02, "tip": foam if layer == 0 else aqua, "band": 0.065, "cells": 4 - layer}),
				func(p: Vector3) -> Vector2: return Vector2(clampf((Vector2(p.x, p.y + (0.1 if winged else 0.0)).length() - 0.06) / 0.5, 0.0, 1.0), signf(p.x) * 0.45 - p.y * 2.2))


# --- Sakura (ซากุระบาน) -------------------------------------------------------------------

const PETAL := Color("ffb6d3")
const PETAL_EDGE := Color("ff86b6")
const PETAL_HEART := Color("fff2f7")
const BARK := Color("5b3a2a")
const OBI := Color("e23f78")
const OBI_LIGHT := Color("ff7fac")


## A five-petal blossom facing `normal` at `at`.
static func _blossom(b: Dictionary, at: Vector3, normal: Vector3, size: float, turn := 0.0) -> void:
	var n := normal.normalized()
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := n.cross(x).normalized()
	for k in 5:
		var a := turn + TAU * float(k) / 5.0
		var dir := x * cos(a) + y * sin(a)
		var xf := _plane(at + dir * size * 0.08 + n * 0.004 * float(k % 2), dir.cross(n), dir, size)
		_flat(b, "solid", _ellipse(0.42, 0.6, 10, 0.35).map(func(q: Vector2) -> Vector2: return q + Vector2(0, 0.55)), xf, 0.05, PETAL_HEART, PETAL_EDGE.lerp(PETAL, 0.4))
	_prim(b, "glow", _dot(), Color("ffd84a"), at + n * size * 0.06, Vector3.ONE * size * 0.38)


static func _sakura(b: Dictionary, part: String) -> void:
	match part:
		"head":
			var ctrl := [Vector3(-0.1, 0.985, 0.1), Vector3(-0.19, 0.945, 0.03), Vector3(-0.255, 0.87, -0.05), Vector3(-0.27, 0.78, -0.11)]
			var twig := _spline(ctrl, 4)
			_sweep(b, "solid", twig, 6, func(t: float) -> float: return lerpf(0.013, 0.006, t), func(_t: float) -> Color: return BARK, func(_t: float) -> Vector2: return Vector2.ZERO)
			var spots := [[0.0, 0.066], [0.3, 0.08], [0.55, 0.072], [0.8, 0.064], [1.0, 0.05]]
			var centre := Vector3(0, 0.75, -0.02)
			for k in spots.size():
				var at: Vector3 = twig[int(round(float(spots[k][0]) * float(twig.size() - 1)))]
				var out := (at - centre).normalized()
				_blossom(b, at + out * 0.018, out + Vector3(0, 0.0, 0.35), float(spots[k][1]), float(k) * 0.9)
			for k in 2:
				var at: Vector3 = twig[4 + k * 5]
				var out := (at - centre).normalized()
				var xf := _plane(at + out * 0.01, out.cross(Vector3.UP), Vector3(0, -0.4, 1.0) if k == 0 else Vector3(0, 0.8, -0.6), 1.0)
				_flat(b, "solid", _leaf(0.06, 0.03), xf, 0.005, Color("9be27e"), Color("5aa84a"))
			# Two tassels of pink cord with a bead, hanging from the branch.
			for k in 2:
				var top: Vector3 = twig[twig.size() - 2 - k * 3] + Vector3(-0.012, -0.01, 0)
				var pts := _bezier(top, top + Vector3(-0.01, -0.05, 0), top + Vector3(-0.012, -0.1, 0.0), top + Vector3(-0.008, -0.15 + 0.03 * k, 0.0), 7)
				var phase := float(k) * 1.3
				_sweep(b, "solid", pts, 5, func(_t: float) -> float: return 0.0055, func(t: float) -> Color: return OBI_LIGHT.lerp(OBI, t),
					func(t: float) -> Vector2: return Vector2(t, phase))
				_prim(b, "solid", _dot(), Color("ffd24a"), pts[pts.size() - 1], Vector3.ONE * 0.022, Vector3.ZERO, Vector2(1.0, phase))
		"obi":
			# The obi round the waist, a gold cord, and the big bow at the back.
			_prim(b, "solid", MeshKit.cylinder(), OBI, Vector3(0, 0.392, 0.035), Vector3(0.292, 0.066, 0.268))
			_prim(b, "solid", MeshKit.torus(), Color("ffd24a"), Vector3(0, 0.392, 0.035), Vector3(0.302, 0.09, 0.278))
			_prim(b, "solid", MeshKit.torus(), PETAL_HEART, Vector3(0, 0.425, 0.035), Vector3(0.296, 0.06, 0.272))
			_prim(b, "solid", MeshKit.torus(), PETAL_HEART, Vector3(0, 0.359, 0.035), Vector3(0.296, 0.06, 0.272))
			var knot := Vector3(0, 0.4, -0.112)
			for side in [-1.0, 1.0]:
				var loop_at := knot + Vector3(side * 0.085, 0.03, -0.022)
				var turn := Basis(Vector3.FORWARD, side * deg_to_rad(-22.0))
				_prim(b, "solid", MeshKit.sphere_low(), OBI_LIGHT, loop_at, Vector3(0.15, 0.1, 0.05), Vector3.ZERO, Vector2.ZERO, turn)
				_prim(b, "solid", MeshKit.torus(), OBI, loop_at + Vector3(0, 0, -0.012), Vector3(0.15, 0.3, 0.1), Vector3.ZERO, Vector2.ZERO, turn * Basis(Vector3.RIGHT, PI * 0.5))
				# A ribbon tail hanging down from the knot.
				_surface(b, "sheet", 10, 4,
					func(u: float, v: float) -> Vector3:
						var w := lerpf(0.05, 0.064, v)
						var vcut := (1.0 - absf(u * 2.0 - 1.0)) * 0.035 * smoothstep(0.85, 1.0, v)
						return knot + Vector3(side * (0.018 + v * 0.05) + (u - 0.5) * w, -0.02 - v * 0.21 + vcut, -0.03 - v * 0.035),
					func(_u: float, v: float) -> Color: return OBI.lerp(OBI_LIGHT, v * 0.5),
					func(_u: float, v: float) -> Vector2: return Vector2(v, side * 0.8),
					func(_p: Vector3) -> Vector3: return Vector3(0, 0, -1))
			_prim(b, "solid", MeshKit.sphere_low(), OBI, knot + Vector3(0, 0.01, -0.03), Vector3(0.062, 0.07, 0.05))
			_prim(b, "glow", _dot(), Color("ffd24a"), knot + Vector3(0, 0.01, -0.056), Vector3(0.026, 0.026, 0.014))


# --- Midnight (ราตรีสีนิล) -------------------------------------------------------------------

const NIGHT := Color("1d2048")
const NIGHT_DEEP := Color("0b0c24")
const MOON := Color("ffe28a")
const SILVER := Color("c9d4ff")


static func _midnight(b: Dictionary, part: String, winged: bool) -> void:
	match part:
		"head":
			for side in [-1.0, 1.0]:
				# Slim crescents rising from the crown, their tips turned towards each other.
				var ctrl := [Vector3(side * 0.09, 0.935, 0.03), Vector3(side * 0.145, 1.0, 0.01), Vector3(side * 0.16, 1.075, -0.03),
					Vector3(side * 0.13, 1.135, -0.05), Vector3(side * 0.075, 1.16, -0.04)]
				_sweep(b, "solid", _spline(ctrl, 4), 8,
					func(t: float) -> float: return 0.032 * pow(1.0 - t, 0.85) + 0.003,
					func(t: float) -> Color: return Color("2a2e66").lerp(Color("aab6f2"), smoothstep(0.05, 0.55, t)).lerp(Color("f6f8ff"), smoothstep(0.65, 1.0, t)),
					func(_t: float) -> Vector2: return Vector2.ZERO)
				_flat(b, "glow", _star(0.022, 0.009, 4), Transform3D(Basis.IDENTITY, Vector3(side * 0.112, 0.94, 0.07)), 0.006, Color.WHITE, SILVER)
		"back":
			# A high collar behind the neck, then the night cape (a capelet under wings).
			_surface(b, "sheet2", 5, 17,
				func(u: float, v: float) -> Vector3:
					var phi := (u * 2.0 - 1.0) * 1.45
					var rad := lerpf(0.112, 0.17, v * v)
					var tooth := 0.02 * absf(sin(u * PI * 5.0)) * v
					return Vector3(sin(phi) * rad * 1.05, 0.585 + v * 0.13 + tooth, 0.035 - cos(phi) * rad),
				func(_u: float, v: float) -> Color: return NIGHT_DEEP.lerp(NIGHT, v),
				func(_u: float, _v: float) -> Vector2: return Vector2.ZERO,
				func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - 0.035))
			if winged:
				_capelet(b, "sheet", 0.615, 0.22, 1.35, 0.112, 0.22, NIGHT, NIGHT_DEEP, 4.0, 0.14)
			else:
				_long_cape(b, "sheet", 0.6, 0.52, 0.3, 0.58, NIGHT, NIGHT_DEEP, 3.0)
			_flat(b, "glow", _crescent(0.036), Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-25.0)), Vector3(0.07, 0.545, 0.132)), 0.01, Color("fff4c8"), MOON)
			_flat(b, "glow", _star(0.018, 0.007, 4), Transform3D(Basis.IDENTITY, Vector3(0.105, 0.575, 0.128)), 0.005, Color.WHITE, MOON)


# --- Dragon god (ชุดคอสตูมมังกรหยก, เกาะลอยฟ้าเทพมังกร) ----------------------------------------------

const JADE := Color("1fae8f")
const JADE_DEEP := Color("0c5f58")
const JADE_LIGHT := Color("8ff2cf")
const JADE_GLOW := Color("7dffd0")
const DRAGON_GOLD := Color("ffcf3a")
const DRAGON_GOLD_DEEP := Color("c98a18")
const HORN_TIP := Color("fff3c0")


static func _dragon(b: Dictionary, part: String, winged: bool) -> void:
	match part:
		"head": _dragon_head(b)
		"back": _dragon_back(b, winged)
		"tail": _dragon_tail(b)
		"arm_l", "arm_r": _dragon_arm(b, 1.0 if part == "arm_l" else -1.0)


## A horn tube from root to tip: dark gold into a pale tip, ringed like a real horn.
static func _dragon_horn(b: Dictionary, ctrl: Array, fat: float, rings: float, glow_tip := false) -> void:
	_sweep(b, "solid", _spline(ctrl, 4), 8,
		func(t: float) -> float: return fat * pow(1.0 - t, 0.8) + 0.003,
		func(t: float) -> Color: return DRAGON_GOLD_DEEP.lerp(DRAGON_GOLD, smoothstep(0.1, 0.6, t)).darkened(0.25 * smoothstep(0.3, 0.0, absf(fmod(t * rings, 1.0) - 0.5)) * (1.0 - t)).lerp(HORN_TIP, smoothstep(0.7, 1.0, t)),
		func(_t: float) -> Vector2: return Vector2.ZERO,
		func(_a: float, t: float) -> float: return 1.0 + 0.09 * smoothstep(0.55, 0.0, absf(fmod(t * rings, 1.0) - 0.5)) * (1.0 - t))
	if glow_tip:
		_prim(b, "glow", _dot(), JADE_GLOW, ctrl[ctrl.size() - 1], Vector3.ONE * 0.026)


static func _dragon_head(b: Dictionary) -> void:
	var fin_rim := [JADE_DEEP, JADE, JADE, DRAGON_GOLD, DRAGON_GOLD, DRAGON_GOLD, JADE, JADE]
	for side in [-1.0, 1.0]:
		# Eastern antlers: a beam rising back with two tines, gold into pale tips.
		_dragon_horn(b, [Vector3(side * 0.1, 0.93, 0.0), Vector3(side * 0.16, 1.0, -0.03), Vector3(side * 0.205, 1.09, -0.08), Vector3(side * 0.215, 1.19, -0.125), Vector3(side * 0.18, 1.275, -0.13)], 0.034, 7.0, true)
		_dragon_horn(b, [Vector3(side * 0.172, 1.02, -0.04), Vector3(side * 0.205, 1.085, 0.015), Vector3(side * 0.21, 1.15, 0.05)], 0.02, 3.0)
		_dragon_horn(b, [Vector3(side * 0.21, 1.13, -0.1), Vector3(side * 0.27, 1.18, -0.115), Vector3(side * 0.315, 1.25, -0.105)], 0.018, 3.0)
		# Dragon ears: a fin behind each temple.
		var ear := Vector3(side * 0.185, 0.875, -0.03)
		var out := Vector3(side * 0.75, 0.38, -0.55).normalized()
		_flat(b, "solid", _leaf(0.15, 0.085), _plane(ear, Vector3(0, 0.75, 0.65), out), 0.012, JADE_LIGHT, fin_rim)
	# The crest: fins down the middle of the head from the brow to the nape.
	var plates := 5
	for k in plates:
		var th := deg_to_rad(lerpf(18.0, 128.0, float(k) / float(plates - 1)))
		var out := Vector3(0, cos(th), -sin(th))
		var at := Vector3(0, 0.86, -0.005) + Vector3(0, out.y * 0.142, out.z * 0.17)
		var tall := 0.115 - 0.012 * absf(float(k) - 1.0)
		_flat(b, "solid", _leaf(tall, 0.075), _plane(at, Vector3(0, sin(th), cos(th)), out + Vector3(0, -0.1, -0.45)), 0.009, JADE_LIGHT, fin_rim)
	# The dragon pearl on the brow in a gold setting.
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-20.0))
	_flat(b, "solid", [Vector2(0, 0.046), Vector2(0.03, 0), Vector2(0, -0.034), Vector2(-0.03, 0)], Transform3D(tilt, Vector3(0, 0.878, 0.204)), 0.006, DRAGON_GOLD, DRAGON_GOLD_DEEP)
	_prim(b, "glow", _dot(), JADE_GLOW, Vector3(0, 0.88, 0.214), Vector3(0.034, 0.04, 0.02), Vector3.ZERO, Vector2.ZERO, tilt)


static func _dragon_tail(b: Dictionary) -> void:
	# Out of the hips, down and back, then curling to one side and up.
	var ctrl := [Vector3(0, 0.3, -0.055), Vector3(0, 0.25, -0.17), Vector3(0.02, 0.165, -0.3), Vector3(0.085, 0.105, -0.43),
		Vector3(0.19, 0.105, -0.525), Vector3(0.3, 0.17, -0.545), Vector3(0.365, 0.285, -0.5), Vector3(0.37, 0.4, -0.42)]
	var pts := _spline(ctrl, 6)
	var phase := 0.4
	var radius := func(t: float) -> float: return lerpf(0.056, 0.012, pow(t, 0.8)) * (0.7 + 0.3 * smoothstep(0.0, 0.08, t))
	_sweep(b, "solid", pts, 8, radius,
		func(t: float) -> Color:
			# Rows of scales: each row dark at its root, light at its edge.
			var row := fmod(t * 14.0, 1.0)
			return JADE_DEEP.lerp(JADE, smoothstep(0.0, 0.5, row)).lerp(JADE_LIGHT, smoothstep(0.6, 1.0, row) * 0.7),
		func(t: float) -> Vector2: return Vector2(t, phase),
		func(a: float, t: float) -> float:
			var row: float = floor(t * 14.0)
			return 1.0 + (0.1 * maxf(0.0, sin(a * 4.0 + row * PI)) + 0.05) * smoothstep(0.0, 0.7, fmod(t * 14.0, 1.0)) * (1.0 - t * 0.5))
	# Dorsal spikes along the top of the tail, gold, smaller towards the tip.
	var n := pts.size()
	var spikes := 9
	for k in spikes:
		var t := lerpf(0.06, 0.86, float(k) / float(spikes - 1))
		var i := clampi(int(round(t * float(n - 1))), 1, n - 2)
		var p: Vector3 = pts[i]
		var tg := ((pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)).normalized()
		var up := Vector3.UP - tg * Vector3.UP.dot(tg)
		up = up.normalized() if up.length() > 0.05 else Vector3.BACK
		var lean := (up - tg * 0.45).normalized()
		var h := lerpf(0.07, 0.03, t)
		var r: float = radius.call(float(i) / float(n - 1))
		_prim(b, "solid", MeshKit.cone(), DRAGON_GOLD, p + up * (r * 0.9) + lean * h * 0.5, Vector3(0.016 + r * 0.5, h, 0.03 + r * 0.25), Vector3.ZERO, Vector2(float(i) / float(n - 1), phase), _along(lean) * Basis(Vector3.UP, atan2(tg.x, tg.z)))
	# The tip: a fan of three fins, gold at the root into glowing jade, round a pearl.
	var tip: Vector3 = pts[n - 1]
	var dir := (tip - (pts[n - 3] as Vector3)).normalized()
	var across := dir.cross(Vector3.UP).normalized()
	var free := Vector2(1.0, phase)
	var lift := across.cross(dir).normalized()
	# Two fans crossed like an arrow's fletching, so the tip reads from every side.
	for fan in [across, lift]:
		var axis: Vector3 = fan
		for f in [-1.0, 0.0, 1.0]:
			var fd: Vector3 = (dir + axis * f * 0.7).normalized()
			_flat(b, "solid", _leaf(0.2 - 0.04 * absf(f), 0.1), _plane(tip - dir * 0.015, axis, fd), 0.008, JADE_LIGHT, [DRAGON_GOLD, DRAGON_GOLD, JADE, JADE, JADE_LIGHT, JADE, JADE, DRAGON_GOLD], free)
	_prim(b, "solid", _dot(), DRAGON_GOLD, tip - dir * 0.02, Vector3(0.06, 0.03, 0.06), Vector3.ZERO, free, _along(dir))
	_prim(b, "glow", _dot(), JADE_GLOW, tip + dir * 0.012, Vector3.ONE * 0.044, Vector3.ZERO, free)


static func _dragon_back(b: Dictionary, winged: bool) -> void:
	# The scale mantle over the shoulders, its hem cut into scale points; without gear
	# wings a pointed scale cape hangs below it.
	_capelet(b, "sheet2", 0.635, 0.15, 1.7, 0.108, 0.215, JADE, JADE_DEEP, 7.0, 0.16)
	if not winged:
		_long_cape(b, "sheet", 0.6, 0.4, 0.28, 0.5, JADE, JADE_DEEP, 3.0)
	# A high collar of scale spikes behind the neck.
	for k in 5:
		var a := deg_to_rad(lerpf(-62.0, 62.0, float(k) / 4.0))
		var at := Vector3(sin(a) * 0.125, 0.645, 0.03 - cos(a) * 0.12)
		var out := Vector3(sin(a) * 0.55, 1.0, -cos(a) * 0.55).normalized()
		_prim(b, "solid", MeshKit.cone(), DRAGON_GOLD if k % 2 == 0 else JADE, at + out * 0.035, Vector3(0.04, 0.09 - 0.012 * absf(float(k) - 2.0), 0.022), Vector3.ZERO, Vector2.ZERO, _along(out) * Basis(Vector3.UP, a))
	# Gold clasps with gems joined by a double chain, a dragon pearl hanging in the middle.
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.094, 0.562, 0.112)
		_prim(b, "solid", MeshKit.cylinder(), DRAGON_GOLD, at, Vector3(0.056, 0.014, 0.056), Vector3(78, 0, 0))
		_prim(b, "solid", MeshKit.cylinder(), DRAGON_GOLD_DEEP, at + Vector3(0, 0, -0.004), Vector3(0.07, 0.01, 0.07), Vector3(78, 0, 0))
		_prim(b, "glow", _dot(), JADE_GLOW, at + Vector3(0, 0.002, 0.011), Vector3(0.03, 0.03, 0.016))
	for drop in [0.0, 0.03]:
		var d: float = drop
		var chain := _bezier(Vector3(-0.09, 0.556 - d * 0.3, 0.118), Vector3(-0.04, 0.53 - d, 0.142), Vector3(0.04, 0.53 - d, 0.142), Vector3(0.09, 0.556 - d * 0.3, 0.118), 8)
		_sweep(b, "solid", chain, 5, func(_t: float) -> float: return 0.0055, func(_t: float) -> Color: return DRAGON_GOLD, func(_t: float) -> Vector2: return Vector2.ZERO)
	_prim(b, "solid", MeshKit.cylinder(), DRAGON_GOLD, Vector3(0, 0.498, 0.142), Vector3(0.052, 0.01, 0.056), Vector3(90, 0, 0))
	_prim(b, "glow", _dot(), JADE_GLOW, Vector3(0, 0.498, 0.148), Vector3(0.032, 0.036, 0.022))


static func _dragon_arm(b: Dictionary, side: float) -> void:
	var at := Vector3(side * 0.16, 0.6, 0.02)
	var turn := Basis(Vector3.FORWARD, side * deg_to_rad(26.0))
	# Three overlapping scale plates, gold rimmed, a horn spike on top and a jade gem.
	for k in 3:
		var drop := float(k)
		var plate := at + turn * Vector3(side * 0.022 * drop, -0.016 * drop, 0)
		# Each plate: a jade dome over a wider, flatter gold one that shows as its rim.
		_prim(b, "solid", _dot(), JADE.lerp(JADE_DEEP, 0.3 * drop), plate + turn * Vector3(0, 0.004, 0), Vector3(0.125 + 0.012 * drop, 0.075 - 0.01 * drop, 0.115 + 0.01 * drop), Vector3.ZERO, Vector2.ZERO, turn)
		_prim(b, "solid", _dot(), DRAGON_GOLD if k != 1 else DRAGON_GOLD_DEEP, plate, Vector3(0.142 + 0.012 * drop, 0.036, 0.132 + 0.01 * drop), Vector3.ZERO, Vector2.ZERO, turn)
	var lean := (turn * Vector3(side * 0.5, 1.0, 0)).normalized()
	_prim(b, "solid", MeshKit.cone(), HORN_TIP, at + turn * Vector3(0, 0.03, 0) + lean * 0.042, Vector3(0.034, 0.085, 0.034), Vector3.ZERO, Vector2.ZERO, _along(lean))
	_prim(b, "glow", _dot(), JADE_GLOW, at + turn * Vector3(side * 0.066, 0.004, 0.0), Vector3(0.022, 0.03, 0.03))


# --- Loy Krathong (ชุดลอยกระทง) ------------------------------------------------------------

const THAI_GOLD := Color("ffcf3a")
const THAI_GOLD_DEEP := Color("c98a18")
const THAI_GOLD_LIGHT := Color("fff0a8")
const THAI_RUBY := Color("e8264a")
const THAI_LOTUS := Color("ff8fc8")
const THAI_LOTUS_DEEP := Color("e8508f")


static func _loykrathong(b: Dictionary, part: String) -> void:
	match part:
		"head":
			_lk_crown(b)
		"back":
			_lk_sabai(b)
		"belt":
			_lk_belt(b)
		"arm_l", "arm_r":
			var side := 1.0 if part == "arm_l" else -1.0
			var at := Vector3(side * 0.162, 0.565, 0.022)
			var turn := Basis(Vector3.FORWARD, side * deg_to_rad(26.0))
			# A gold armlet (พาหุรัด) with a flame-shaped kanok point rising from it.
			_prim(b, "solid", MeshKit.torus(), THAI_GOLD, at, Vector3(0.092, 0.2, 0.088), Vector3.ZERO, Vector2.ZERO, turn)
			var tip := at + turn * Vector3(side * 0.03, 0.01, 0.04)
			var xf := _plane(tip, turn * Vector3(1, 0, 0), turn * Vector3(0, 1, 0), 1.0)
			_flat(b, "solid", _leaf(0.06, 0.038), xf, 0.006, THAI_GOLD, THAI_GOLD_DEEP)
			_prim(b, "glow", _dot(), THAI_RUBY, tip + turn * Vector3(0, 0.014, 0.006), Vector3.ONE * 0.018)


## The lotus crown: a gold band round the head ringed with lotus petals, a tiered spire
## (ยอดชฎา) rising from a lotus bud, gems, and gold ear ornaments (กรรเจียก) at the sides.
static func _lk_crown(b: Dictionary) -> void:
	var c := Vector3(0, 0.955, -0.01)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var at := func(p: Vector3) -> Vector3: return c + tilt * p
	_prim(b, "solid", MeshKit.cylinder(), THAI_GOLD, at.call(Vector3(0, 0.0, 0)), Vector3(0.262, 0.05, 0.25), Vector3.ZERO, Vector2.ZERO, tilt)
	_prim(b, "solid", MeshKit.torus(), THAI_GOLD_DEEP, at.call(Vector3(0, -0.024, 0)), Vector3(0.276, 0.18, 0.264), Vector3.ZERO, Vector2.ZERO, tilt)
	# Lotus petals round the band, pink tipped, pointing up and out.
	for k in 10:
		var a := TAU * float(k) / 10.0
		var dir := Vector3(sin(a), 0, cos(a))
		var base: Vector3 = at.call(dir * 0.12 + Vector3(0, 0.03, 0))
		var up := (tilt * (Vector3.UP + dir * 0.45)).normalized()
		var xf := _plane(base, tilt * Vector3(cos(a), 0, -sin(a)), up, 1.0)
		_flat(b, "solid", _leaf(0.085, 0.05), xf, 0.007, THAI_LOTUS if k % 2 == 0 else THAI_GOLD_LIGHT, THAI_GOLD_DEEP)
		_prim(b, "glow", _dot(), [THAI_RUBY, Color("2fd8a8")][k % 2], at.call(dir * 0.133 + Vector3(0, 0.0, 0)), Vector3(0.022, 0.022, 0.012), Vector3.ZERO, Vector2.ZERO, Basis(Vector3.UP, a))
	# The spire: a lotus bud on a cap, then five gold tiers narrowing to a fine point.
	_prim(b, "solid", MeshKit.hemisphere(), THAI_GOLD, at.call(Vector3(0, 0.03, 0)), Vector3(0.2, 0.12, 0.19), Vector3.ZERO, Vector2.ZERO, tilt)
	var y := 0.09
	for k in 5:
		var w := lerpf(0.13, 0.045, float(k) / 4.0)
		_prim(b, "solid", MeshKit.cylinder(), THAI_GOLD if k % 2 == 0 else THAI_GOLD_LIGHT, at.call(Vector3(0, y, 0)), Vector3(w, 0.028, w), Vector3.ZERO, Vector2.ZERO, tilt)
		y += 0.034
	_prim(b, "solid", MeshKit.cone(), THAI_GOLD, at.call(Vector3(0, y + 0.06, 0)), Vector3(0.036, 0.13, 0.036), Vector3.ZERO, Vector2.ZERO, tilt)
	_prim(b, "glow", _dot(), Color("fff6d8"), at.call(Vector3(0, y + 0.13, 0)), Vector3.ONE * 0.024)
	_prim(b, "glow", _dot(), THAI_RUBY, at.call(Vector3(0, 0.07, 0.112)), Vector3(0.034, 0.04, 0.02))
	# Gold flowers on the band over each temple, a tassel of beads hanging from each.
	for side in [-1.0, 1.0]:
		var root: Vector3 = at.call(Vector3(side * 0.128, 0.0, 0.05))
		for k in 5:
			var a := TAU * float(k) / 5.0
			var xf := _plane(root + Vector3(side * 0.008, 0, 0), Vector3(0, cos(a), sin(a)), Vector3(side, 0, 0).cross(Vector3(0, cos(a), sin(a))), 1.0)
			_flat(b, "solid", _leaf(0.034, 0.024), Transform3D(xf.basis, root + Vector3(0, cos(a), sin(a)) * 0.004 + Vector3(side * 0.01, 0, 0)), 0.004, THAI_LOTUS, THAI_GOLD_DEEP)
		_prim(b, "glow", _dot(), THAI_GOLD_LIGHT, root + Vector3(side * 0.016, 0, 0), Vector3.ONE * 0.022)
		var pts := _bezier(root, root + Vector3(side * 0.01, -0.03, 0.01), root + Vector3(side * 0.012, -0.07, 0.0), root + Vector3(side * 0.01, -0.1, -0.005), 6)
		_sweep(b, "solid", pts, 5, func(_t: float) -> float: return 0.006, func(t: float) -> Color: return THAI_GOLD.lerp(THAI_GOLD_DEEP, t),
			func(t: float) -> Vector2: return Vector2(t, side))
		_prim(b, "glow", _dot(), THAI_RUBY, pts[pts.size() - 1], Vector3.ONE * 0.02, Vector3.ZERO, Vector2(1.0, side))


## The gold sabai (สไบ): a sash wound from the right hip over the left shoulder, a broad
## gold collar (สังวาล) with a pendant, and the sabai's long end hanging down the back.
static func _lk_sabai(b: Dictionary) -> void:
	var centre := Vector3(0, 0.52, 0.035)
	var tilt := Basis(Vector3.FORWARD, deg_to_rad(-34.0))
	# The band round the torso, in the tilted plane (ellipse round the chest).
	_surface(b, "sheet", 33, 4,
		func(u: float, v: float) -> Vector3:
			var a := v * TAU + PI
			var r := Vector3(sin(a) * 0.14, (u - 0.5) * 0.08, cos(a) * 0.132)
			return centre + tilt * r,
		func(u: float, _v: float) -> Color: return THAI_GOLD.lerp(THAI_GOLD_DEEP, absf(u - 0.5) * 0.8),
		func(_u: float, _v: float) -> Vector2: return Vector2.ZERO,
		func(p: Vector3) -> Vector3: return Vector3(p.x - centre.x, 0.0, p.z - centre.z))
	# The hanging end, from the back of the left shoulder down past the waist.
	var top := centre + tilt * Vector3(0.05, 0.0, -0.12)
	_surface(b, "sheet", 12, 4,
		func(u: float, v: float) -> Vector3:
			var w := lerpf(0.07, 0.085, v)
			return top + Vector3((u - 0.5) * w + v * 0.02, -v * 0.3, -0.02 - v * 0.05),
		func(_u: float, v: float) -> Color: return THAI_GOLD.lerp(THAI_GOLD_LIGHT, v * 0.4),
		func(_u: float, v: float) -> Vector2: return Vector2(v, 0.6),
		func(_p: Vector3) -> Vector3: return Vector3(0, 0, -1))
	# A fringe of gold beads at its end.
	for k in 5:
		var x := lerpf(-0.04, 0.045, float(k) / 4.0)
		_prim(b, "solid", _dot(), THAI_GOLD_DEEP, top + Vector3(x + 0.02, -0.31, -0.07), Vector3.ONE * 0.016, Vector3.ZERO, Vector2(1.0, 0.6))
	# The collar: a gold crescent across the chest with rubies, a pendant in the middle.
	var collar := _bezier(Vector3(-0.1, 0.6, 0.1), Vector3(-0.06, 0.55, 0.15), Vector3(0.06, 0.55, 0.15), Vector3(0.1, 0.6, 0.1), 9)
	_sweep(b, "solid", collar, 6, func(t: float) -> float: return 0.012 - 0.004 * absf(t - 0.5), func(_t: float) -> Color: return THAI_GOLD, func(_t: float) -> Vector2: return Vector2.ZERO)
	for k in [2, 4, 6]:
		_prim(b, "glow", _dot(), THAI_RUBY if k != 4 else Color("2fd8a8"), collar[k] + Vector3(0, -0.006, 0.01), Vector3.ONE * 0.02)
	var pendant := Vector3(0, 0.525, 0.152)
	var pxf := _plane(pendant, Vector3.RIGHT, Vector3(0, -1, 0.15), 1.0)
	_flat(b, "solid", _leaf(0.05, 0.04), pxf, 0.008, THAI_GOLD, THAI_GOLD_DEEP)
	_prim(b, "glow", _dot(), THAI_RUBY, pendant + Vector3(0, -0.02, 0.008), Vector3(0.022, 0.026, 0.014))


## The belt (เข็มขัด): a gold band round the waist, a jewelled buckle, and the front panel
## (ชายไหว) hanging from it in gold-trimmed silk.
static func _lk_belt(b: Dictionary) -> void:
	_prim(b, "solid", MeshKit.cylinder(), THAI_GOLD, Vector3(0, 0.392, 0.035), Vector3(0.29, 0.05, 0.266))
	_prim(b, "solid", MeshKit.torus(), THAI_GOLD_DEEP, Vector3(0, 0.374, 0.035), Vector3(0.298, 0.08, 0.274))
	var buckle := Vector3(0, 0.392, 0.172)
	_prim(b, "solid", _dot(), THAI_GOLD, buckle, Vector3(0.09, 0.07, 0.03))
	_prim(b, "glow", _dot(), THAI_RUBY, buckle + Vector3(0, 0, 0.014), Vector3(0.038, 0.034, 0.016))
	for side in [-1.0, 1.0]:
		_prim(b, "glow", _dot(), Color("2fd8a8"), buckle + Vector3(side * 0.03, 0, 0.01), Vector3.ONE * 0.016)
	_surface(b, "sheet2", 9, 4,
		func(u: float, v: float) -> Vector3:
			var w := lerpf(0.09, 0.07, v)
			var point := (1.0 - absf(u * 2.0 - 1.0)) * 0.03 * smoothstep(0.8, 1.0, v)
			return buckle + Vector3((u - 0.5) * w, -0.03 - v * 0.17 - point, 0.002 - v * 0.012),
		func(_u: float, v: float) -> Color: return THAI_RUBY.lerp(Color("b81a3a"), v),
		func(_u: float, v: float) -> Vector2: return Vector2(v, 0.0),
		func(_p: Vector3) -> Vector3: return Vector3(0, 0, 1))


# --- Sovereign of all under heaven (เทพราชันหนึ่งในใต้หล้า, MazeCrown) -------------------------

const IMP_GOLD := Color("ffcf3a")
const IMP_GOLD_DEEP := Color("b8740e")
const IMP_GOLD_LIGHT := Color("fff0a0")
const IMP_BLACK := Color("1c1622")
const IMP_BLACK_2 := Color("2f2438")
const IMP_JADE := Color("46f0b0")
const IMP_JADE_DEEP := Color("118a64")
const IMP_RED := Color("e0233c")
const IMP_PEARL := Color("fff8e6")
## The halo's gold: deeper than the crown's so its glow reads as light, not a yellow plate.
const HALO_GOLD := Color("e09a22")


static func _sovereign(b: Dictionary, part: String, winged: bool) -> void:
	match part:
		"head":
			_sov_crown(b)
			_sov_halo(b)
		"back":
			_sov_back(b, winged)
		"belt":
			_sov_belt(b)
		"arm_l", "arm_r":
			_sov_arm(b, 1.0 if part == "arm_l" else -1.0)


## A flame / sun-ray point `h` tall and `w` wide at its foot, curling to its tip.
static func _flame(h: float, w: float) -> Array:
	return [Vector2(0, 0), Vector2(w * 0.5, h * 0.08), Vector2(w * 0.56, h * 0.32), Vector2(w * 0.36, h * 0.56),
		Vector2(w * 0.2, h * 0.78), Vector2(0, h), Vector2(-w * 0.2, h * 0.78), Vector2(-w * 0.36, h * 0.56),
		Vector2(-w * 0.56, h * 0.32), Vector2(-w * 0.5, h * 0.08)]


## The imperial crown: a black velvet cap in a gold band, seven gold sun-flames round the
## front (jade and ruby at their feet), the great imperial jade in a sun setting on the
## brow, a finial with a glowing pearl, two gold crown wings at the back and jade bead
## tassels over the ears.
static func _sov_crown(b: Dictionary) -> void:
	var c := Vector3(0, 0.965, -0.012)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var at := func(p: Vector3) -> Vector3: return c + tilt * p
	_prim(b, "solid", MeshKit.hemisphere(), IMP_BLACK_2, at.call(Vector3(0, 0.03, 0)), Vector3(0.236, 0.21, 0.226), Vector3.ZERO, Vector2.ZERO, tilt)
	_prim(b, "solid", MeshKit.cylinder(), IMP_GOLD, at.call(Vector3(0, 0.014, 0)), Vector3(0.268, 0.062, 0.256), Vector3.ZERO, Vector2.ZERO, tilt)
	_prim(b, "solid", MeshKit.cylinder(), IMP_GOLD_DEEP, at.call(Vector3(0, -0.017, 0)), Vector3(0.282, 0.016, 0.27), Vector3.ZERO, Vector2.ZERO, tilt)
	# A gold ridge over the cap from the brow to the nape.
	var ridge := []
	for k in 7:
		var th := deg_to_rad(lerpf(-70.0, 70.0, float(k) / 6.0))
		ridge.append(at.call(Vector3(0, 0.03 + cos(th) * 0.108, sin(th) * 0.118)))
	_sweep(b, "solid", ridge, 5, func(_t: float) -> float: return 0.011, func(_t: float) -> Color: return IMP_GOLD, func(_t: float) -> Vector2: return Vector2.ZERO)
	# Seven sun-flames round the front half, the middle one tallest.
	for k in 7:
		var s := (float(k) - 3.0) / 3.0
		var a := s * deg_to_rad(96.0)
		var dir := Vector3(sin(a), 0, cos(a))
		var base: Vector3 = at.call(dir * 0.129 + Vector3(0, 0.03, 0))
		var h := lerpf(0.16, 0.075, absf(s))
		var up := (tilt * (Vector3.UP + dir * 0.28)).normalized()
		var xf := _plane(base, tilt * Vector3(cos(a), 0, -sin(a)), up, 1.0)
		_flat(b, "solid", _flame(h, 0.07 - 0.012 * absf(s)), xf, 0.008, IMP_GOLD_LIGHT, IMP_GOLD_DEEP)
		_prim(b, "glow", _dot(), IMP_JADE if k % 2 == 1 else IMP_RED, at.call(dir * 0.138 + Vector3(0, 0.016, 0)), Vector3(0.024, 0.026, 0.014), Vector3.ZERO, Vector2.ZERO, Basis(Vector3.UP, a))
	# The imperial jade on the brow, in a gold sun.
	var brow: Vector3 = at.call(Vector3(0, 0.078, 0.142))
	var face := _plane(brow, Vector3.RIGHT, tilt * Vector3(0, 1, -0.25), 1.0)
	_flat(b, "solid", _star(0.052, 0.034, 12), face, 0.01, IMP_GOLD_LIGHT, IMP_GOLD_DEEP)
	_prim(b, "glow", _dot(), IMP_JADE, brow + tilt * Vector3(0, 0.0, 0.014), Vector3(0.042, 0.048, 0.022), Vector3.ZERO, Vector2.ZERO, tilt)
	# A gold sun with a ruby at the back of the band, for the view from behind.
	var nape: Vector3 = at.call(Vector3(0, 0.05, -0.136))
	var back := _plane(nape, Vector3.LEFT, tilt * Vector3(0, 1, 0.25), 1.0)
	_flat(b, "solid", _star(0.046, 0.03, 10), back, 0.01, IMP_GOLD_LIGHT, IMP_GOLD_DEEP)
	_prim(b, "glow", _dot(), IMP_RED, nape + tilt * Vector3(0, 0.0, -0.014), Vector3(0.034, 0.036, 0.018), Vector3.ZERO, Vector2.ZERO, tilt)
	# The finial: a gold bead, a spike and the glowing pearl.
	_prim(b, "solid", _dot(), IMP_GOLD, at.call(Vector3(0, 0.15, 0)), Vector3(0.06, 0.05, 0.06))
	_prim(b, "solid", MeshKit.cone(), IMP_GOLD, at.call(Vector3(0, 0.205, 0)), Vector3(0.032, 0.1, 0.032), Vector3.ZERO, Vector2.ZERO, tilt)
	_prim(b, "glow", _dot(), IMP_PEARL, at.call(Vector3(0, 0.262, 0)), Vector3.ONE * 0.034)
	# Crown wings at the back, gold rimmed in black, rising out to the sides.
	for side in [-1.0, 1.0]:
		var root: Vector3 = at.call(Vector3(side * 0.09, 0.07, -0.1))
		var out := (tilt * Vector3(side * 0.85, 0.55, -0.3)).normalized()
		var xf := _plane(root, out, tilt * Vector3(0, 0.3, -1.0), 1.0)
		var wing := [Vector2(0, -0.03), Vector2(0.06, -0.04), Vector2(0.13, -0.036), Vector2(0.19, -0.01), Vector2(0.205, 0.04), Vector2(0.17, 0.075), Vector2(0.09, 0.07), Vector2(0, 0.04)]
		_flat(b, "solid", wing, xf, 0.008, IMP_GOLD, [IMP_GOLD_DEEP, IMP_GOLD_DEEP, IMP_GOLD, IMP_GOLD_LIGHT, IMP_GOLD_LIGHT, IMP_GOLD, IMP_GOLD_DEEP, IMP_GOLD_DEEP], _hang(root, 0.22, side))
		# A jade bead tassel over each ear: a gold cord, two jade beads, a red tassel.
		var top: Vector3 = at.call(Vector3(side * 0.136, -0.012, 0.035))
		var cord := _bezier(top, top + Vector3(side * 0.012, -0.03, 0.006), top + Vector3(side * 0.016, -0.08, 0.0), top + Vector3(side * 0.014, -0.13, -0.006), 6)
		_sweep(b, "solid", cord, 4, func(_t: float) -> float: return 0.0055, func(t: float) -> Color: return IMP_GOLD.lerp(IMP_GOLD_DEEP, t), func(t: float) -> Vector2: return Vector2(t, side))
		_prim(b, "glow", _dot(), IMP_JADE, cord[4], Vector3.ONE * 0.03, Vector3.ZERO, Vector2(0.8, side))
		_prim(b, "solid", MeshKit.cone(), IMP_RED, cord[5] + Vector3(0, -0.014, 0), Vector3(0.026, 0.04, 0.026), Vector3(180, 0, 0), Vector2(1.0, side))


## The sun halo behind the head: a ring with sixteen rays (long and short), glowing and
## breathing (the glow layer's pulse).
static func _sov_halo(b: Dictionary) -> void:
	var hc := Vector3(0, 0.93, -0.235)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(8.0))
	var ring := []
	for k in 25:
		var a := TAU * float(k) / 24.0
		ring.append(hc + tilt * Vector3(cos(a) * 0.235, sin(a) * 0.235, 0))
	_sweep(b, "glow", ring, 4, func(_t: float) -> float: return 0.0075, func(_t: float) -> Color: return HALO_GOLD, func(_t: float) -> Vector2: return Vector2.ZERO)
	for k in 16:
		var a := TAU * float(k) / 16.0
		var long := k % 2 == 0
		var dir := Vector3(cos(a), sin(a), 0)
		var root := hc + tilt * (dir * 0.245)
		var xf := Transform3D(tilt * Basis(Vector3.BACK, a - PI * 0.5), root)
		var h := 0.1 if long else 0.05
		var w := 0.022 if long else 0.018
		_flat(b, "glow", [Vector2(0, 0), Vector2(w * 0.5, h * 0.2), Vector2(0, h), Vector2(-w * 0.5, h * 0.2)], xf, 0.003, HALO_GOLD.lightened(0.3) if long else HALO_GOLD, HALO_GOLD)


## The back: a gold scale mantle with a high flared collar, a long black brocade cape
## worked with gold dragon roundels (a short mantle only under gear wings), gold
## dragon-eye clasps and double chains, and the sun medallion with a jade pearl on the chest.
static func _sov_back(b: Dictionary, winged: bool) -> void:
	_capelet(b, "sheet2", 0.64, 0.15, 1.78, 0.11, 0.228, IMP_GOLD_LIGHT, IMP_GOLD, 9.0, 0.14)
	if not winged:
		_long_cape(b, "sheet", 0.61, 0.56, 0.32, 0.66, IMP_BLACK_2, IMP_BLACK, 0.0)
	# The standing collar, flaring out behind the neck.
	_surface(b, "sheet2", 4, 15,
		func(u: float, v: float) -> Vector3:
			var phi := (u * 2.0 - 1.0) * 1.3
			var rad := lerpf(0.1, 0.16, v * v)
			var lift := 0.15 - 0.05 * absf(u * 2.0 - 1.0)
			return Vector3(sin(phi) * rad * 1.08, 0.62 + v * lift, 0.03 - cos(phi) * rad),
		func(_u: float, v: float) -> Color: return IMP_GOLD_DEEP.lerp(IMP_GOLD, v),
		func(_u: float, _v: float) -> Vector2: return Vector2.ZERO,
		func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - 0.03))
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.094, 0.563, 0.112)
		_prim(b, "solid", MeshKit.cylinder(), IMP_GOLD, at, Vector3(0.06, 0.014, 0.06), Vector3(78, 0, 0))
		_prim(b, "glow", _dot(), IMP_RED, at + Vector3(0, 0.002, 0.011), Vector3(0.032, 0.03, 0.016))
	for drop in [0.0, 0.032]:
		var d: float = drop
		var chain := _bezier(Vector3(-0.09, 0.556 - d * 0.3, 0.118), Vector3(-0.04, 0.53 - d, 0.143), Vector3(0.04, 0.53 - d, 0.143), Vector3(0.09, 0.556 - d * 0.3, 0.118), 8)
		_sweep(b, "solid", chain, 4, func(_t: float) -> float: return 0.0055, func(_t: float) -> Color: return IMP_GOLD, func(_t: float) -> Vector2: return Vector2.ZERO)
	# The sun medallion on the chest: gold rays, a dark ring and the glowing jade pearl.
	var med := Vector3(0, 0.49, 0.152)
	var mxf := _plane(med, Vector3.RIGHT, Vector3(0, 1, 0.12), 1.0)
	_flat(b, "solid", _star(0.056, 0.036, 12), mxf, 0.01, IMP_GOLD_LIGHT, IMP_GOLD_DEEP)
	_flat(b, "solid", _ellipse(0.03, 0.03, 10), Transform3D(mxf.basis, med + mxf.basis.z * 0.008), 0.004, IMP_BLACK_2, IMP_GOLD_DEEP)
	_prim(b, "glow", _dot(), IMP_JADE, med + mxf.basis.z * 0.016, Vector3(0.036, 0.036, 0.02), Vector3.ZERO, Vector2.ZERO, mxf.basis)


## The belt: black lacquer in gold rims set with jade plaques, a gold sun buckle with a
## jade eye, a black brocade front panel hanging to the knees, and a jade disc pendant
## with a red tassel swinging at each hip.
static func _sov_belt(b: Dictionary) -> void:
	_prim(b, "solid", MeshKit.cylinder(), IMP_BLACK_2, Vector3(0, 0.392, 0.035), Vector3(0.292, 0.058, 0.268))
	for y in [0.42, 0.364]:
		_prim(b, "solid", MeshKit.cylinder(), IMP_GOLD, Vector3(0, y, 0.035), Vector3(0.3, 0.012, 0.276))
	for k in 8:
		var a := deg_to_rad(lerpf(-150.0, 150.0, (float(k) + 0.5) / 8.0))
		if absf(a) < 0.3:
			continue
		var p := Vector3(sin(a) * 0.148, 0.392, 0.035 + cos(a) * 0.136)
		_prim(b, "solid", MeshKit.box(), IMP_JADE.lerp(IMP_JADE_DEEP, 0.35), p, Vector3(0.03, 0.034, 0.012), Vector3.ZERO, Vector2.ZERO, Basis(Vector3.UP, a))
	var buckle := Vector3(0, 0.392, 0.174)
	var bxf := _plane(buckle, Vector3.RIGHT, Vector3.UP, 1.0)
	_flat(b, "solid", _star(0.05, 0.036, 10), bxf, 0.012, IMP_GOLD_LIGHT, IMP_GOLD_DEEP)
	_prim(b, "glow", _dot(), IMP_JADE, buckle + Vector3(0, 0, 0.014), Vector3(0.034, 0.03, 0.016))
	_surface(b, "sheet", 9, 4,
		func(u: float, v: float) -> Vector3:
			var w := lerpf(0.1, 0.085, v)
			var point := (1.0 - absf(u * 2.0 - 1.0)) * 0.035 * smoothstep(0.8, 1.0, v)
			return buckle + Vector3((u - 0.5) * w, -0.036 - v * 0.19 - point, -0.004 - v * 0.014),
		func(_u: float, v: float) -> Color: return IMP_BLACK_2.lerp(IMP_BLACK, v),
		func(_u: float, v: float) -> Vector2: return Vector2(v, 0.0),
		func(_p: Vector3) -> Vector3: return Vector3(0, 0, 1))
	for side in [-1.0, 1.0]:
		var top := Vector3(side * 0.14, 0.372, 0.075)
		var cord := _bezier(top, top + Vector3(side * 0.012, -0.03, 0.006), top + Vector3(side * 0.018, -0.06, 0.004), top + Vector3(side * 0.02, -0.085, 0.0), 5)
		var phase := 0.7 if side > 0.0 else 1.9
		_sweep(b, "solid", cord, 4, func(_t: float) -> float: return 0.0055, func(_t: float) -> Color: return IMP_GOLD, func(t: float) -> Vector2: return Vector2(t * 0.6, phase))
		var disc: Vector3 = cord[4] + Vector3(0, -0.032, 0)
		var dxf := _plane(disc, Vector3(0, 0, 1), Vector3.UP, 1.0)
		_flat(b, "solid", _ellipse(0.032, 0.032, 10), dxf, 0.008, IMP_JADE, IMP_JADE_DEEP, Vector2(0.75, phase))
		_prim(b, "solid", MeshKit.cone(), IMP_RED, disc + Vector3(0, -0.062, 0), Vector3(0.03, 0.06, 0.03), Vector3(180, 0, 0), Vector2(1.0, phase))


## A gold dragon-head pauldron: three layered plates (black lacquer under gold), a dragon
## head looking out from the shoulder with jade eyes and horns swept back.
static func _sov_arm(b: Dictionary, side: float) -> void:
	var at := Vector3(side * 0.16, 0.602, 0.02)
	var turn := Basis(Vector3.FORWARD, side * deg_to_rad(26.0))
	for k in 3:
		var drop := float(k)
		var plate := at + turn * Vector3(side * 0.024 * drop, -0.017 * drop, 0)
		_prim(b, "solid", _dot(), IMP_BLACK_2 if k == 1 else IMP_GOLD, plate + turn * Vector3(0, 0.004, 0), Vector3(0.128 + 0.012 * drop, 0.072 - 0.01 * drop, 0.118 + 0.01 * drop), Vector3.ZERO, Vector2.ZERO, turn)
		_prim(b, "solid", _dot(), IMP_GOLD_DEEP if k != 0 else IMP_GOLD_LIGHT, plate, Vector3(0.145 + 0.012 * drop, 0.034, 0.134 + 0.01 * drop), Vector3.ZERO, Vector2.ZERO, turn)
	var head := at + turn * Vector3(side * 0.02, 0.045, 0.018)
	var look := (turn * Vector3(side * 0.9, 0.05, 0.6)).normalized()
	var up := (turn * Vector3.UP).normalized()
	_prim(b, "solid", _dot(), IMP_GOLD, head, Vector3(0.06, 0.05, 0.062), Vector3.ZERO, Vector2.ZERO, _along(look))
	_prim(b, "solid", MeshKit.cone(), IMP_GOLD_LIGHT, head + look * 0.05, Vector3(0.042, 0.07, 0.034), Vector3.ZERO, Vector2.ZERO, _along(look))
	var across := look.cross(up).normalized()
	for s in [-1.0, 1.0]:
		_prim(b, "glow", _dot(), IMP_JADE, head + look * 0.02 + up * 0.018 + across * s * 0.02, Vector3.ONE * 0.016)
		var root: Vector3 = head + up * 0.02 + across * s * 0.016
		_dragon_horn_gold(b, [root, root - look * 0.03 + up * 0.035, root - look * 0.075 + up * 0.05 + across * s * 0.01, root - look * 0.11 + up * 0.045 + across * s * 0.02], 0.011)


static func _dragon_horn_gold(b: Dictionary, ctrl: Array, fat: float) -> void:
	_sweep(b, "solid", _spline(ctrl, 2), 5,
		func(t: float) -> float: return fat * pow(1.0 - t, 0.8) + 0.002,
		func(t: float) -> Color: return IMP_GOLD_DEEP.lerp(IMP_GOLD_LIGHT, t),
		func(_t: float) -> Vector2: return Vector2.ZERO)


# --- Santa (ชุดซานต้า, Christmas) ------------------------------------------------------------

const SANTA_RED := Color("d8202f")
const SANTA_RED_DEEP := Color("9a1020")
const FUR := Color("fbfbff")
const FUR_SHADE := Color("dfe6f2")
const SANTA_BLACK := Color("1e1a1c")
const SANTA_GOLD := Color("ffcf3a")


static func _santa(b: Dictionary, part: String) -> void:
	match part:
		"head":
			_santa_hat(b)
		"back":
			_santa_collar(b)
		"belt":
			_santa_belt(b)
		"arm_l", "arm_r":
			var side := 1.0 if part == "arm_l" else -1.0
			var at := Vector3(side * 0.16, 0.56, 0.022)
			var turn := Basis(Vector3.FORWARD, side * deg_to_rad(26.0))
			# A fluffy fur cuff: a fat white torus with a few tufts round it.
			_prim(b, "solid", MeshKit.torus(), FUR, at, Vector3(0.112, 0.36, 0.106), Vector3.ZERO, Vector2.ZERO, turn)
			for k in 6:
				var a := TAU * float(k) / 6.0
				_prim(b, "solid", _dot(), FUR if k % 2 == 0 else FUR_SHADE, at + turn * Vector3(cos(a) * 0.05, 0.0, sin(a) * 0.048), Vector3.ONE * 0.034)


## The Santa hat: a red cap over the head under a fat fur brim, its tip curving up, back
## and over to one side, a white pompom at the end.
static func _santa_hat(b: Dictionary) -> void:
	var c := Vector3(0, 0.948, -0.012)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-10.0)) * Basis(Vector3.FORWARD, deg_to_rad(-6.0))
	var at := func(p: Vector3) -> Vector3: return c + tilt * p
	_prim(b, "solid", MeshKit.hemisphere(), SANTA_RED, at.call(Vector3(0, 0.012, 0)), Vector3(0.262, 0.2, 0.25), Vector3.ZERO, Vector2.ZERO, tilt)
	# The tip: a sweep from the crown, up and back, flopping down over the left side.
	var root: Vector3 = at.call(Vector3(0, 0.08, 0))
	var pts := _bezier(root, root + Vector3(0.0, 0.12, -0.03), root + Vector3(0.1, 0.17, -0.08), root + Vector3(0.17, 0.07, -0.1), 12)
	_sweep(b, "solid", pts, 9, func(t: float) -> float: return lerpf(0.105, 0.022, pow(t, 0.8)),
		func(t: float) -> Color: return SANTA_RED.lerp(SANTA_RED_DEEP, t * 0.45),
		func(t: float) -> Vector2: return Vector2(t * t, 0.0))
	# The pompom, swaying with the tip's end.
	var tip: Vector3 = pts[pts.size() - 1]
	_prim(b, "solid", _dot(), FUR, tip + Vector3(0.012, -0.02, 0), Vector3.ONE * 0.075, Vector3.ZERO, Vector2(1.0, 0.0))
	for k in 5:
		var a := TAU * float(k) / 5.0
		_prim(b, "solid", _dot(), FUR_SHADE, tip + Vector3(0.012 + cos(a) * 0.026, -0.02 + sin(a) * 0.026, 0.012), Vector3.ONE * 0.032, Vector3.ZERO, Vector2(1.0, 0.0))
	# The fur brim: a fat ring with fluffy tufts all round.
	_prim(b, "solid", MeshKit.torus(), FUR, at.call(Vector3(0, -0.004, 0)), Vector3(0.29, 0.5, 0.278), Vector3.ZERO, Vector2.ZERO, tilt)
	for k in 14:
		var a := TAU * float(k) / 14.0
		var p: Vector3 = at.call(Vector3(sin(a) * 0.14, -0.004 + 0.012 * float(k % 2), cos(a) * 0.134))
		_prim(b, "solid", _dot(), FUR if k % 3 != 0 else FUR_SHADE, p, Vector3.ONE * 0.05)
	# A little gold holly-berry pin at the front of the brim.
	_prim(b, "glow", _dot(), Color("ff3040"), at.call(Vector3(0.035, 0.012, 0.15)), Vector3.ONE * 0.022)
	_prim(b, "glow", _dot(), Color("ff3040"), at.call(Vector3(0.012, 0.024, 0.152)), Vector3.ONE * 0.02)
	var leaf_xf := _plane(at.call(Vector3(-0.012, 0.016, 0.152)), Vector3(1, 0.3, 0).normalized(), Vector3(-0.3, 1, 0).normalized(), 1.0)
	_flat(b, "solid", _leaf(0.05, 0.026), leaf_xf, 0.004, Color("2f9a4a"), Color("1a6a30"))


## The fur collar round the neck, a fur strip down the front with gold buttons.
static func _santa_collar(b: Dictionary) -> void:
	_prim(b, "solid", MeshKit.torus(), FUR, Vector3(0, 0.625, 0.03), Vector3(0.25, 0.55, 0.24))
	for k in 12:
		var a := TAU * float(k) / 12.0
		_prim(b, "solid", _dot(), FUR if k % 2 == 0 else FUR_SHADE, Vector3(sin(a) * 0.118, 0.62 + 0.01 * float(k % 2), 0.03 + cos(a) * 0.112), Vector3.ONE * 0.05)
	# The front strip of fur from the collar to the belt, three gold buttons on it.
	_prim(b, "solid", MeshKit.box(), FUR, Vector3(0, 0.5, 0.15), Vector3(0.05, 0.2, 0.024), Vector3(-8, 0, 0))
	for k in 3:
		_prim(b, "glow", _dot(), SANTA_GOLD, Vector3(0, 0.565 - 0.055 * float(k), 0.163 + 0.004 * float(k)), Vector3(0.026, 0.026, 0.014))


## The black belt with its gold buckle, over a fur hem round the hips.
static func _santa_belt(b: Dictionary) -> void:
	_prim(b, "solid", MeshKit.cylinder(), SANTA_BLACK, Vector3(0, 0.395, 0.035), Vector3(0.292, 0.05, 0.268))
	var buckle := Vector3(0, 0.395, 0.17)
	_prim(b, "solid", MeshKit.box(), SANTA_GOLD, buckle, Vector3(0.075, 0.06, 0.016))
	_prim(b, "solid", MeshKit.box(), SANTA_BLACK, buckle + Vector3(0, 0, 0.006), Vector3(0.045, 0.032, 0.012))
	_prim(b, "glow", _dot(), Color("fff0a0"), buckle + Vector3(0.026, 0.02, 0.01), Vector3.ONE * 0.012)
	# The hem: a ring of fur tufts lower down.
	_prim(b, "solid", MeshKit.torus(), FUR, Vector3(0, 0.3, 0.035), Vector3(0.31, 0.45, 0.29))
	for k in 14:
		var a := TAU * float(k) / 14.0
		_prim(b, "solid", _dot(), FUR if k % 2 == 0 else FUR_SHADE, Vector3(sin(a) * 0.15, 0.298 - 0.008 * float(k % 2), 0.035 + cos(a) * 0.142), Vector3.ONE * 0.048)
