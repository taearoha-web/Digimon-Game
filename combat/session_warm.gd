class_name SessionWarm
extends RefCounted
## The first zone of a session paid for everything compiled once per session behind its
## loading bar: the effect textures VfxArt paints pixel by pixel (~3 s of script) and the
## effect shaders. The browser compiles a shader the first time something draws it, and
## then all four of its base programs at once (ShaderWarm's ~50 shaders were most of the
## ~450 programs of a first load). While the character select is up the player reads and
## picks, so that work starts there, a little per frame: each effect shader is drawn once,
## as a speck hidden behind the select's painted backdrop, and the textures are painted.
## The zone finds it done; its own ShaderWarm still draws every shader (only the light
## setup's variant is left to compile) and warms whatever was not reached yet.

## Frames between two shaders drawn (each is a short GPU stall: the select stays smooth).
const PACE_FRAMES := 2
## How far behind the camera's near plane the samples sit: past the painted backdrop
## (TitleStage.BACKDROP_DEPTH), so the painting hides them, still inside the far plane.
const SAMPLE_DEPTH := 150.0

## Shaders every field draws besides ShaderWarm's: the zone's VfxKit warm and the world's
## plants, rocks and ground (the rest of a first field's programs, measured in a browser).
const SESSION_SHADERS: Array[String] = [
	"res://shaders/meteor_flame.gdshader",
	"res://shaders/thunder_impact.gdshader",
	"res://shaders/thunder_seal.gdshader",
	"res://shaders/thunder_sky_seal.gdshader",
	"res://shaders/vfx_burst.gdshader",
	"res://shaders/vfx_column.gdshader",
	"res://shaders/vfx_crystal.gdshader",
	"res://shaders/vfx_energy.gdshader",
	"res://shaders/vfx_flame.gdshader",
	"res://shaders/vfx_vine.gdshader",
	"res://shaders/skill_ribbon.gdshader",
	"res://shaders/skill_sigil.gdshader",
	"res://shaders/skill_art_brush.gdshader",
	"res://shaders/spectacle_body.gdshader",
	"res://shaders/song_wing.gdshader",
	"res://shaders/song_wing_glow.gdshader",
	"res://shaders/muay_paint.gdshader",
	"res://shaders/grass_sway.gdshader",
	"res://shaders/foliage.gdshader",
	"res://shaders/terrain_art.gdshader",
	"res://shaders/rock.gdshader",
	# The town, where every session begins.
	"res://shaders/town.gdshader",
	"res://shaders/town_ground.gdshader",
	"res://shaders/town_leaves.gdshader",
	"res://shaders/town_meadow.gdshader",
	"res://shaders/town_water.gdshader",
	"res://shaders/town_veil.gdshader",
]

static var _started := false
## Shaders drawn here: held so they stay compiled for the session.
static var _keep: Array[Shader] = []
## Off in tests (no renderer: nothing to save, and they time zone builds).
static var enabled := true
## Shaders drawn so far (probes, tests).
static var drawn := 0


## Starts the warm under [param stage] (the character select's 3D scene, with its
## camera): it stops by itself when the stage is freed (the game started early).
static func begin(tree: SceneTree, stage: Node3D = null) -> void:
	if _started or not enabled or tree == null or DisplayServer.get_name() == "headless":
		return
	_started = true
	# Give the title its first frames before any of this.
	await tree.process_frame
	await tree.process_frame
	if stage != null and is_instance_valid(stage) and stage.is_inside_tree():
		await _draw_shaders(tree, stage)
	FrameSlicer.begin()
	await VfxArt.warm_textures(tree)
	# The pattern books of the townspeople's clothes (some 40 ms each to read), one at a time.
	for role in Zone._villagers().map(func(v: Array) -> String: return v[0]) + (TownFolk.WALKS + TownFolk.STANDS).map(func(w: Array) -> String: return w[0]):
		CostumeOutfit.art(CostumeOutfit.NPC + role)
		for i in PACE_FRAMES:
			await tree.process_frame


static func _draw_shaders(tree: SceneTree, stage: Node3D) -> void:
	var camera := stage.get_viewport().get_camera_3d()
	if camera == null:
		return
	var holder := Node3D.new()
	holder.name = "SessionWarm"
	stage.add_child(holder)
	holder.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -SAMPLE_DEPTH))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.01, 0.01)
	# The first draw of a shader compiles its four base programs (plain and instanced,
	# colour and depth) whichever way it is drawn; the instanced-only ones are drawn by
	# an emitter all the same.
	var jobs: Array = []
	for path in ShaderWarm.MESH_SHADERS + SESSION_SHADERS:
		jobs.append([path, false])
	for path in ShaderWarm.INSTANCED_SHADERS:
		if not ShaderWarm.MESH_SHADERS.has(path):
			jobs.append([path, true])
	for job in jobs:
		var shader := load(job[0]) as Shader
		if shader == null:
			continue
		_keep.append(shader)
		var mat := ShaderMaterial.new()
		mat.shader = shader
		var sample: GeometryInstance3D
		if job[1]:
			var p := CPUParticles3D.new()
			p.amount = 1
			p.lifetime = 1.0
			p.mesh = quad
			p.gravity = Vector3.ZERO
			p.initial_velocity_min = 0.0
			p.initial_velocity_max = 0.0
			p.emitting = true
			sample = p
		else:
			var mi := MeshInstance3D.new()
			mi.mesh = quad
			sample = mi
		sample.material_override = mat
		sample.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(sample)
		drawn += 1
		for i in PACE_FRAMES:
			await tree.process_frame
		if not is_instance_valid(holder):
			return
		# Drawn (compiled): the next one replaces it.
		sample.queue_free()
	holder.queue_free()


## True once begin() has started (tests).
static func started() -> bool:
	return _started
