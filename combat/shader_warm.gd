class_name ShaderWarm
extends RefCounted
## Draws every effect shader once while a zone loads, so no cast, pet or aura compiles
## one in the middle of a fight. The browser (WebGL, the Compatibility renderer) compiles
## a material's shader the first time something draws it, and a second variant the first
## time a particle emitter or multimesh draws it (instanced): on a phone either is a
## 30-200 ms stall, felt on the first cast of each new effect (the skill layer cards,
## melee art, signature art, the Mage ultimates' pieces) or the first time another
## player's ★100 pet walks in (its rim light).
## A tiny, invisible sample of each (a quad, and a one-particle emitter for those effects
## that draw instanced) sits in front of the hero for a moment and is freed again. The
## compiled program is kept by the Shader resource, which the effects preload, so every
## later material of the same shader finds it ready.

## Effect shaders drawn on plain meshes.
const MESH_SHADERS: Array[String] = [
	"res://shaders/town_portal.gdshader",
	"res://shaders/parasol_beam.gdshader",
	# The class skills' painted toon shapes (combat/skill_art/_paint.gd).
	"res://shaders/skill_paint.gdshader",
	"res://shaders/skill_layer_ring.gdshader",
	"res://shaders/skill_layer_haze.gdshader",
	"res://shaders/skill_layer_glow.gdshader",
	"res://shaders/skill_layer_smoke.gdshader",
	"res://shaders/melee_art.gdshader",
	"res://shaders/melee_glow.gdshader",
	"res://shaders/melee_chain.gdshader",
	"res://shaders/signature_glow.gdshader",
	"res://shaders/signature_ink.gdshader",
	"res://shaders/pet_form_rim.gdshader",
	"res://shaders/summon_aura.gdshader",
	"res://shaders/martial_art.gdshader",
	"res://shaders/star_skill.gdshader",
	"res://shaders/shadow_glow.gdshader",
	"res://shaders/shadow_ink.gdshader",
	"res://shaders/shadow_wing.gdshader",
	"res://shaders/shadow_wing_glow.gdshader",
	"res://shaders/elite_skill.gdshader",
	"res://shaders/vfx_spirit.gdshader",
	# The god-tier (300 star) signature art (combat/god_art): the melee, ranged and
	# arcane kits' set pieces, light and debris.
	"res://shaders/god_melee_solid.gdshader",
	"res://shaders/god_melee_flat.gdshader",
	"res://shaders/god_melee_bits.gdshader",
	"res://shaders/god_solid.gdshader",
	"res://shaders/god_sun.gdshader",
	"res://shaders/god_glow.gdshader",
	"res://shaders/god_veil.gdshader",
	"res://shaders/skill_toon.gdshader",
	"res://shaders/god_arcane_solid.gdshader",
	"res://shaders/god_arcane_path.gdshader",
	"res://shaders/god_arcane_glow.gdshader",
	"res://shaders/god_arcane_veil.gdshader",
	# ดาบเหินฟ้า's breaking ground (combat/ascend_ult/_quake_kit.gd): rock, dust, flat light.
	"res://shaders/quake_rock.gdshader",
	"res://shaders/quake_cloud.gdshader",
	"res://shaders/quake_light.gdshader",
	# The Bard's สายพิณตัดฟ้า (combat/chatur_ult/_sky_harp.gd): frames, strings, crescents.
	"res://shaders/chatur_harp_frame.gdshader",
	"res://shaders/chatur_harp_strings.gdshader",
	"res://shaders/chatur_harp_blades.gdshader",
	# วิหารศักดิ์สิทธิ์ (combat/star_art/_sanctum_kit.gd): the pillar, the floor, the gilded pieces.
	"res://shaders/sanctum_light.gdshader",
	"res://shaders/sanctum_seal.gdshader",
	"res://shaders/sanctum_gild.gdshader",
	# Its golden dragon (combat/ascend_ult/_sky_dragon.gd): body, halo and sparks, shadow.
	"res://shaders/ascend_sky_dragon.gdshader",
	"res://shaders/ascend_sky_dragon_aura.gdshader",
	"res://shaders/ascend_sky_dragon_shadow.gdshader",
	# The fire phoenix of หงส์เพลิงหมื่นดาบ (combat/chatur_ult/_fire_phoenix.gd): the same three.
	"res://shaders/fire_phoenix.gdshader",
	"res://shaders/fire_phoenix_flames.gdshader",
	"res://shaders/fire_phoenix_shadow.gdshader",
	# Its swords, its fire on the field and the cut (combat/chatur_ult/_phoenix_stage.gd).
	"res://shaders/phoenix_sword.gdshader",
	"res://shaders/phoenix_fire.gdshader",
	"res://shaders/phoenix_cut.gdshader",
	# The Muay Thai fighter's Chatur skill (combat/chatur_ult/_tiger_kit.gd).
	"res://shaders/chatur_tiger.gdshader",
	"res://shaders/chatur_tiger_mark.gdshader",
	# The Archer's ฝูงนกล่าเหยื่อ (combat/chatur_ult/_spirit_flock.gd): the birds, what they leave.
	"res://shaders/spirit_bird.gdshader",
	"res://shaders/spirit_bird_fx.gdshader",
	# The Summoner's, the Assassin's and the Dark Lord's regular skills (combat/skill_art/_arcana.gd).
	"res://shaders/arcana_toon.gdshader",
	"res://shaders/arcana_ink.gdshader",
	# เกาะลอยฟ้าเทพมังกร's creatures (Kirin, CelestialDragon: the isle's dragons, the Dragon
	# God, the rare crystal dragon and the sky dragon mount), so the first kirin or dragon
	# that walks into view does not stall the frame compiling its body shader.
	"res://shaders/kirin.gdshader",
	"res://shaders/celestial_dragon.gdshader",
	# The enhanced gear's looks (EnhanceFx): the pieces' glow, the set's orbs, lightning
	# and +15 light, the light past the outline and round the body, worn by whoever walks in.
	"res://shaders/enhance_glow.gdshader",
	"res://shaders/enhance_orb.gdshader",
	"res://shaders/enhance_bolt.gdshader",
	"res://shaders/enhance_god_light.gdshader",
	"res://shaders/enhance_hull.gdshader",
	"res://shaders/enhance_hull_wing.gdshader",
	"res://shaders/enhance_halo.gdshader",
	# The Muay Thai fighter's Ramakien giants (RamakienArt): their spirit body, light, dusk.
	"res://shaders/ramakien_spirit.gdshader",
	"res://shaders/ramakien_light.gdshader",
	"res://shaders/ramakien_veil.gdshader",
	"res://shaders/boost_icon.gdshader",
	# The umbrella caster (combat/parasol_art): painted umbrellas, petals, silk and rainbows.
	"res://shaders/parasol_paper.gdshader",
	"res://shaders/parasol_petal.gdshader",
	"res://shaders/parasol_silk.gdshader",
	# The Assassin's พายุกลีบโลหิต (combat/chatur_ult/_blood_petals.gd): silk, the shade.
	"res://shaders/chatur_petals_silk.gdshader",
	"res://shaders/chatur_petals_shade.gdshader",
	# The Moon Goddess's ระบำเสี้ยวจันทร์ (combat/chatur_ult/_crescent_dance.gd).
	"res://shaders/crescent_blade.gdshader",
	"res://shaders/crescent_ribbon.gdshader",
	"res://shaders/crescent_shadow.gdshader",
	"res://shaders/crescent_moon.gdshader",
	"res://shaders/crescent_shard.gdshader",
	"res://shaders/crescent_seal.gdshader",
	# เหมันต์ปะทะอัคคี (combat/chatur_ult/_ice_fire.gd) and the block a body is held in
	# (combat/ice_hold.gd).
	"res://shaders/icefire_star.gdshader",
	"res://shaders/icefire_flame.gdshader",
	"res://shaders/icefire_floor.gdshader",
	"res://shaders/icefire_fern.gdshader",
	"res://shaders/icefire_pillar.gdshader",
	"res://shaders/ice_hold.gdshader",
]
## Shaders only one zone draws: warmed when that zone loads, not on every zone (each costs
## the first load in the village time on a phone: the heaven realm's five added about a
## third to it).
const ZONE_SHADERS := {
	# ดินแดนเทวาลัย's monsters: the lantern deva and cloud hermit (HeavenFolk), the kinnari
	# and garuda (HeavenBird), the gate giants (HeavenYaksha) and the golden naga, with
	# their ink.
	&"heaven_realm": [
		"res://shaders/heaven_folk.gdshader",
		"res://shaders/heaven_folk_line.gdshader",
		"res://shaders/heaven_bird.gdshader",
		"res://shaders/heaven_bird_ink.gdshader",
		"res://shaders/heaven_yaksha.gdshader",
		"res://shaders/heaven_yaksha_outline.gdshader",
		"res://shaders/heaven_naga.gdshader",
	],
	&"underworld": [
		"res://shaders/underworld.gdshader",
		"res://shaders/underworld_monster.gdshader",
	],
	# ศาลเจ้าจิ้งจอกเก้าหาง: the map, the fox and its moves.
	&"fox_shrine": [
		"res://shaders/nine_tail_fox.gdshader",
		"res://shaders/nine_tail_fox_melt.gdshader",
		"res://shaders/fox_shrine.gdshader",
		"res://shaders/fox_shrine_tall.gdshader",
		"res://shaders/fox_shrine_ground.gdshader",
		"res://shaders/fox_shrine_sky.gdshader",
		"res://shaders/fox_shrine_far.gdshader",
		"res://shaders/fox_shrine_fire.gdshader",
		"res://shaders/fox_shrine_stone.gdshader",
		# Its moves (FoxFx): warnings, blood moon, safe light, wind-ups, blows, beam.
		"res://shaders/fox_fx_warn.gdshader",
		"res://shaders/fox_fx_moon.gdshader",
		"res://shaders/fox_fx_ward.gdshader",
		"res://shaders/fox_fx_wind.gdshader",
		"res://shaders/fox_fx_blow.gdshader",
		"res://shaders/fox_fx_beam.gdshader",
	],
}
## The same for shaders only one zone draws instanced.
const ZONE_INSTANCED := {
	&"fox_shrine": [
		"res://shaders/fox_fx_petal.gdshader",
	],
}
## Effect shaders that particles or multimeshes draw (the instanced variant).
const INSTANCED_SHADERS: Array[String] = [
	"res://shaders/skill_paint.gdshader",
	"res://shaders/skill_layer_glow.gdshader",
	"res://shaders/skill_layer_smoke.gdshader",
	"res://shaders/melee_spark.gdshader",
	"res://shaders/melee_debris.gdshader",
	"res://shaders/summon_aura.gdshader",
	# The ranged god kit's swarms (GodRangedKit.swarm: one MultiMesh per volley).
	"res://shaders/god_solid.gdshader",
	"res://shaders/god_glow.gdshader",
	"res://shaders/god_veil.gdshader",
	# สายพิณตัดฟ้า's cuts, notes, petals and knots.
	"res://shaders/chatur_harp_bits.gdshader",
	"res://shaders/skill_toon.gdshader",
	"res://shaders/parasol_paper.gdshader",
	"res://shaders/parasol_petal.gdshader",
	"res://shaders/parasol_silk.gdshader",
	# พายุกลีบโลหิต's petals, cuts and lilies.
	"res://shaders/chatur_petals.gdshader",
	"res://shaders/chatur_petals_omen.gdshader",
	"res://shaders/chatur_petals_cut.gdshader",
	"res://shaders/chatur_petals_lily.gdshader",
	"res://shaders/chatur_tiger.gdshader",
	"res://shaders/chatur_tiger_mark.gdshader",
	"res://shaders/spirit_bird.gdshader",
	"res://shaders/spirit_bird_fx.gdshader",
	"res://shaders/crescent_cut.gdshader",
	"res://shaders/sanctum_light.gdshader",
	"res://shaders/sanctum_feather.gdshader",
	"res://shaders/icefire_ice.gdshader",
	"res://shaders/icefire_shard.gdshader",
	"res://shaders/icefire_drift.gdshader",
]
## Seconds the samples stay drawn.
const HOLD := 0.4

## Off in tests that count a zone's nodes right after it loads.
static var enabled := true
## Samples drawn by the last warm (tests).
static var last_count := 0


## Draws the samples near [param at] (the hero, in view) under [param parent]; with a
## [param slicer] they are spread over frames (loading a shader compiles it at once, ~4
## programs: in one go that was a frame of seconds on a phone, the loading bar frozen),
## and [param progress] (0..1) hears how far it got.
static func warm(parent: Node3D, at: Vector3, slicer: SceneTree = null, progress := Callable()) -> void:
	last_count = 0
	if not enabled or parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var holder := Node3D.new()
	holder.name = "ShaderWarm"
	parent.add_child(holder)
	holder.global_position = at + Vector3(0, 1.0, 0)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.01, 0.01)
	var paths: Array = MESH_SHADERS.duplicate()
	var instanced: Array = INSTANCED_SHADERS.duplicate()
	var zone_id: Variant = parent.get("zone_id")
	if zone_id != null:
		paths.append_array(ZONE_SHADERS.get(StringName(zone_id), []))
		instanced.append_array(ZONE_INSTANCED.get(StringName(zone_id), []))
	var total := float(paths.size() + instanced.size())
	var done := 0
	for path in paths:
		var mat := _material(path)
		done += 1
		if mat == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		holder.add_child(mi)
		last_count += 1
		if slicer:
			if progress.is_valid():
				progress.call(done / total)
			await FrameSlicer.pace(slicer)
			if not is_instance_valid(holder):
				return
	await FrameSlicer.pace(slicer)
	if not is_instance_valid(holder):
		return
	for path in instanced:
		var mat := _material(path)
		if mat == null:
			continue
		var p := CPUParticles3D.new()
		p.amount = 1
		p.lifetime = HOLD
		p.mesh = quad
		p.material_override = mat
		p.gravity = Vector3.ZERO
		p.initial_velocity_min = 0.0
		p.initial_velocity_max = 0.0
		p.emitting = true
		holder.add_child(p)
		last_count += 1
	holder.get_tree().create_timer(HOLD).timeout.connect(holder.queue_free)
	if zone_id != null and StringName(zone_id) == &"fox_shrine":
		await FoxFx.warm(slicer)


static func _material(path: String) -> ShaderMaterial:
	var shader := load(path) as Shader
	if shader == null:
		return null
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat
