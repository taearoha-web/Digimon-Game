class_name StoryChapter2Art
extends RefCounted
## The chapter's looks (StoryChapter2): the landmark markers of the investigation, the
## throne stage's throne (SpecialStageArt.build for STAGE_ID) and the finale's
## cosmetic, รัศมีดาวเงา, a dark-violet star ring at the hero's feet with rising motes
## (HeroVisual._make_aura when flags[AURA_FLAG] is set). Cheap meshes only, no lights.

const VIOLET := Color("8a5cff")
const DEEP := Color("2a1b4a")
const STAR := Color("e8d8ff")


## A landmark to walk to: a slowly turning violet ring, a floating rune and the name.
static func landmark(parent: Node3D, pos: Vector3, title: String, index := 0) -> Node3D:
	var holder := Node3D.new()
	holder.name = "StoryMark%d" % index
	holder.position = pos
	holder.set_meta("visual_only", true)
	parent.add_child(holder)
	var ring := MeshInstance3D.new()
	ring.mesh = MeshKit.torus()
	ring.material_override = MeshKit.toon(VIOLET, {"emission": 0.8, "unshaded": true})
	ring.scale = Vector3(2.4, 0.2, 2.4)
	ring.position = Vector3(0, 0.08, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(ring)
	var spin := ring.create_tween().set_loops()
	spin.tween_property(ring, "rotation:y", TAU, 6.0)
	var rune := MeshKit.part(holder, MeshKit.prism(), MeshKit.toon(STAR, {"emission": 0.9, "unshaded": true}), Vector3(0, 1.6, 0), Vector3(0.5, 0.9, 0.5))
	rune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bob := rune.create_tween().set_loops()
	bob.tween_property(rune, "position:y", 2.0, 1.4).set_trans(Tween.TRANS_SINE)
	bob.tween_property(rune, "position:y", 1.6, 1.4).set_trans(Tween.TRANS_SINE)
	var label := Label3D.new()
	label.text = "สำรวจ: " + title
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.005
	label.font_size = 40
	label.outline_size = 9
	label.modulate = Color("e3d4ff")
	label.position = Vector3(0, 3.0, 0)
	label.visibility_range_end = 40.0
	holder.add_child(label)
	return holder


## รัศมีดาวเงา: the finale's aura at the hero's feet (visual space). A violet star ring
## with five small stars and, unless [param light], rising motes. The caller frees it with
## the outfit (HeroVisual._body_nodes).
static func aura(light := false) -> Node3D:
	var root := Node3D.new()
	root.name = "ShadowStarAura"
	root.set_meta("story_aura", true)
	var ring := MeshInstance3D.new()
	ring.mesh = MeshKit.torus()
	ring.material_override = MeshKit.toon(VIOLET, {"emission": 0.9, "unshaded": true})
	ring.scale = Vector3(0.9, 0.05, 0.9)
	ring.position = Vector3(0, 0.03, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	var spin := ring.create_tween().set_loops()
	spin.tween_property(ring, "rotation:y", TAU, 9.0)
	var stars := Node3D.new()
	stars.name = "Stars"
	root.add_child(stars)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var star := MeshKit.part(stars, MeshKit.prism(), MeshKit.toon(STAR, {"emission": 1.0, "unshaded": true}), Vector3(sin(a) * 0.95, 0.12, cos(a) * 0.95), Vector3(0.09, 0.16, 0.09))
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var turn := stars.create_tween().set_loops()
	turn.tween_property(stars, "rotation:y", -TAU, 14.0)
	if not light and GameSettings.quality > 0:
		var motes := CPUParticles3D.new()
		motes.name = "ShadowMotes"
		var quad := QuadMesh.new()
		quad.size = Vector2(0.14, 0.14)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_texture = VfxKit.soft_dot()
		mat.albedo_color = Color(VIOLET.r, VIOLET.g, VIOLET.b, 0.7)
		quad.material = mat
		motes.mesh = quad
		motes.amount = VfxBudget.count(16)
		motes.lifetime = 1.9
		motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		motes.emission_ring_axis = Vector3.UP
		motes.emission_ring_radius = 0.9
		motes.emission_ring_inner_radius = 0.6
		motes.emission_ring_height = 0.05
		motes.direction = Vector3.UP
		motes.spread = 12.0
		motes.initial_velocity_min = 0.35
		motes.initial_velocity_max = 0.7
		motes.gravity = Vector3.ZERO
		root.add_child(motes)
	return root


## The court of the final battle: the shadow throne on its dais past the arena's east edge,
## facing the hero's way in. Colonnade, knights and black sun are world/decor/stages.gd,
## which also draws the throne.
static func throne_court(parent: Node3D) -> void:
	var kit := DecorKit.new()
	kit.root = Node3D.new()
	kit.root.name = "ShadowThroneArt"
	parent.add_child(kit.root)
	var throne := kit.site("EclipseThrone", Vector3(64, 0, 0), -PI * 0.5, load("res://world/decor/stages.gd").throne, 0.0)
	throne.add_to_group(ThirdPersonCamera.FADE_GROUP)
