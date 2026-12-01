class_name GunslingerWingArt
extends Node3D
## The gunslinger's wings (every tier): a pair of DEVIL wings split angel and devil: the
## LEFT wing white (pearl membranes on pale bones), the RIGHT wing black (night membranes on
## dark bones). Each is bat-like: an arm (shoulder, elbow, wrist) with finger bones fanning
## from the wrist, thin membranes stretched between them with a scalloped trailing edge, a
## claw at every finger tip and a thumb claw at the wrist, and the class's rune gunnery on
## top: gold rune studs down the arm and a glowing rune ring (a revolver's six chambers) at
## the wrist. The tiers grade up in grandeur:
##   lv100    (ปีกเทพอสูรนักแม่นปืน, ItemData.WING_INFO)  4 fingers, gold studs, a cyan rune ring
##   star100  (ปีกลำกล้องดารา, StarWingData)         5 fingers, glowing rune lines down every
##                                                   finger, gold claws, a second rune ring
##   dragon   (the Dragon God's, DragonWingArt)      5 fingers, jade-gold bones and claws,
##                                                   the dragon's glow in the runes, spines
##   heaven   (the ★500 set's, Star500WingArt)       6 fingers, pearl-and-gold bones, gold
##                                                   claws, rune lines, a gold halo ring
##                                                   between the wings and a third rune ring
## Built in code once per tier and side (two surfaces: a toon body in vertex colours and an
## unshaded glow for the runes), shared by every wearer; no lights, no particles. It answers
## to the wing clips (DragonWingArt._clips: Idle, Flap, Glide, Fold, Unfold keying beat, fold,
## air), so HeroVisual poses it like any pair: a gentle flap at rest. Model space is the
## chibi's (x side, y up, z front), authored in metres at the hero's size under Fit.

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
static var _body_mat: StandardMaterial3D
static var _glow_mat: StandardMaterial3D


## The pair of [param p_tier] (one of TIERS). [param light]: a crowd's light dress (the
## same pair: it carries no particles to leave out).
static func build(p_tier: String, _light := false) -> Node3D:
	var art := GunslingerWingArt.new()
	art.tier = p_tier if p_tier in TIERS else "lv100"
	art.name = "Wings_gunslinger_" + art.tier
	art._make()
	return art


## The inventory icon model (ItemLook): the pair from behind, framed by its bounds.
static func build_icon_node(p_tier: String) -> Node3D:
	var holder := Node3D.new()
	var wings := build(p_tier, true)
	wings.rotation_degrees = Vector3(0, 180, 0)
	holder.add_child(wings)
	holder.set_meta("frame", Vector3(0.0, 0.8, 1.72))
	return holder


func _make() -> void:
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
		mi.set_surface_override_material(0, body_material())
		if mi.mesh.get_surface_count() > 1:
			mi.set_surface_override_material(1, glow_material())
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		mi.set_meta("side", side)
		_fit.add_child(mi)
		_wings.append(mi)
	if tier == "heaven":
		var halo := MeshInstance3D.new()
		halo.name = "Halo"
		var torus := TorusMesh.new()
		torus.inner_radius = 0.26
		torus.outer_radius = 0.3
		torus.rings = 32
		torus.ring_segments = 6
		halo.mesh = torus
		halo.material_override = glow_material()
		halo.position = Vector3(0, 0.95, -0.32) / FIT
		halo.rotation_degrees = Vector3(90, 0, 0)
		halo.scale = Vector3.ONE / FIT * 0.9
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fit.add_child(halo)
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
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * 16.0 - 6.0 - 96.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


static func body_material() -> StandardMaterial3D:
	if _body_mat == null:
		_body_mat = StandardMaterial3D.new()
		_body_mat.vertex_color_use_as_albedo = true
		_body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_body_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		_body_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_body_mat.roughness = 1.0
		_body_mat.rim_enabled = true
		_body_mat.rim = 0.25
		MaterialKeeper.keep(_body_mat)
	return _body_mat


static func glow_material() -> StandardMaterial3D:
	if _glow_mat == null:
		_glow_mat = StandardMaterial3D.new()
		_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_mat.vertex_color_use_as_albedo = true
		_glow_mat.albedo_color = Color(1, 1, 1)
		_glow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		MaterialKeeper.keep(_glow_mat)
	return _glow_mat


# ---------------------------------------------------------------------------
# The mesh: one wing, built once per tier and colour
# ---------------------------------------------------------------------------

## Finger tips by tier (the wing's x out, y up; z a little back), first finger highest.
static func _tips(p_tier: String) -> Array:
	match p_tier:
		"lv100": return [Vector3(1.6, 1.85, -0.12), Vector3(2.3, 1.15, -0.14), Vector3(2.25, 0.2, -0.12), Vector3(1.6, -0.6, -0.1)]
		"heaven": return [Vector3(1.55, 2.2, -0.12), Vector3(2.25, 1.75, -0.14), Vector3(2.6, 0.95, -0.16), Vector3(2.5, 0.05, -0.14), Vector3(2.0, -0.7, -0.12), Vector3(1.3, -1.05, -0.1)]
	return [Vector3(1.6, 2.0, -0.12), Vector3(2.35, 1.45, -0.14), Vector3(2.5, 0.6, -0.15), Vector3(2.2, -0.25, -0.12), Vector3(1.55, -0.85, -0.1)]


static func wing_mesh(p_tier: String, white: bool) -> ArrayMesh:
	var key := "%s_%s" % [p_tier, "white" if white else "black"]
	if _meshes.has(key):
		return _meshes[key]
	var cols: Array = WHITE if white else BLACK
	var membrane: Color = cols[0]
	var edge: Color = cols[1]
	var bone: Color = cols[2]
	var claw := GOLD if p_tier != "lv100" else (Color("e8e0d0") if white else Color("141018"))
	if p_tier == "dragon":
		bone = bone.lerp(DragonGearData.JADE, 0.35)
		claw = DragonGearData.GOLD
	elif p_tier == "heaven":
		bone = bone.lerp(Star500Gear.GOLD, 0.3)
	var rune := DragonGearData.GLOW if p_tier == "dragon" else RUNE
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tips := _tips(p_tier)
	var hip := Vector3(0.3, -0.75, -0.06)
	# Membranes: from the wrist between each pair of fingers, the trailing edge scalloped
	# (pulled in toward the wrist between the tips), the last one down to the hip.
	var outline: Array = [WRIST]
	for i in tips.size():
		outline.append(tips[i])
	outline.append(hip)
	for i in outline.size() - 2:
		var a: Vector3 = outline[i + 1]
		var b: Vector3 = outline[i + 2]
		var mid := a.lerp(b, 0.5).lerp(WRIST if i + 2 < outline.size() - 1 else ELBOW, 0.24)
		var root := WRIST if i + 2 < outline.size() - 1 else ELBOW
		_tri(body, root, a, mid, membrane, edge, edge)
		_tri(body, root, mid, b, membrane, edge, edge)
	# The membrane between the arm and the hip (the wing's root).
	_tri(body, SHOULDER, ELBOW, hip, membrane, membrane, edge)
	_tri(body, ELBOW, WRIST, hip, membrane, membrane, edge)
	# Bones: the arm and every finger, tapering.
	_tube(body, [SHOULDER, ELBOW, WRIST], [0.06, 0.05, 0.045], bone)
	for tip: Vector3 in tips:
		_tube(body, [WRIST, WRIST.lerp(tip, 0.55) + Vector3(0, 0, -0.03), tip], [0.035, 0.025, 0.012], bone)
		# The claw at the tip, curving on along the finger.
		var dir: Vector3 = (tip - WRIST).normalized()
		_tube(body, [tip, tip + dir * 0.12 + Vector3(0, -0.03, 0), tip + dir * 0.18 + Vector3(0, -0.1, 0)], [0.03, 0.018, 0.002], claw)
	# The thumb claw at the wrist, hooked up.
	_tube(body, [WRIST, WRIST + Vector3(0.02, 0.16, 0.04), WRIST + Vector3(-0.06, 0.24, 0.05)], [0.035, 0.022, 0.002], claw)
	# The rune gunnery: gold studs down the arm, a ring of six rune chambers at the wrist.
	for k in 4:
		var at := SHOULDER.lerp(ELBOW, 0.3 + 0.2 * float(k)) if k < 2 else ELBOW.lerp(WRIST, 0.3 * float(k - 1))
		_ball(body, at + Vector3(0, 0, 0.05), 0.035, GOLD)
	var rings := 1 if p_tier == "lv100" else (3 if p_tier == "heaven" else 2)
	for r in rings:
		var radius := 0.15 + 0.07 * float(r)
		_ring(glow, WRIST + Vector3(0, 0, 0.04 + 0.01 * float(r)), radius, 0.014, rune if r % 2 == 0 else GOLD)
	for k in 6:
		var a := TAU * float(k) / 6.0
		_ball(glow, WRIST + Vector3(cos(a) * 0.15, sin(a) * 0.15, 0.06), 0.028, rune)
	# Star tiers: a glowing rune line down every finger.
	if p_tier != "lv100":
		for tip: Vector3 in tips:
			_tube(glow, [WRIST.lerp(tip, 0.15) + Vector3(0, 0, 0.03), WRIST.lerp(tip, 0.85) + Vector3(0, 0, 0.02)], [0.009, 0.006], rune)
	# The dragon's spines along the arm.
	if p_tier == "dragon":
		for k in 5:
			var at := SHOULDER.lerp(WRIST, 0.15 + 0.17 * float(k))
			_tube(body, [at, at + Vector3(-0.05, 0.12, 0.0)], [0.025, 0.002], claw)
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	for pair in [[a, ca], [b, cb], [c, cc]]:
		st.set_color(pair[1])
		st.set_normal(n)
		st.add_vertex(pair[0])


static func _tube(st: SurfaceTool, path: Array, radii: Array, color: Color, sides := 6) -> void:
	for i in path.size() - 1:
		var p0: Vector3 = path[i]
		var p1: Vector3 = path[i + 1]
		var axis := (p1 - p0).normalized()
		var ref := Vector3.BACK if absf(axis.dot(Vector3.BACK)) < 0.9 else Vector3.UP
		var u := axis.cross(ref).normalized()
		var w := axis.cross(u).normalized()
		var r0 := float(radii[mini(i, radii.size() - 1)])
		var r1 := float(radii[mini(i + 1, radii.size() - 1)])
		for s in sides:
			var a0 := TAU * float(s) / float(sides)
			var a1 := TAU * float(s + 1) / float(sides)
			var d0 := u * cos(a0) + w * sin(a0)
			var d1 := u * cos(a1) + w * sin(a1)
			for v in [[p0 + d0 * r0, d0], [p1 + d0 * r1, d0], [p1 + d1 * r1, d1], [p0 + d0 * r0, d0], [p1 + d1 * r1, d1], [p0 + d1 * r0, d1]]:
				st.set_color(color)
				st.set_normal(v[1])
				st.add_vertex(v[0])


static func _ball(st: SurfaceTool, at: Vector3, r: float, color: Color) -> void:
	_tube(st, [at + Vector3(0, -r, 0), at + Vector3(0, -r * 0.4, 0), at + Vector3(0, r * 0.4, 0), at + Vector3(0, r, 0)], [0.001, r, r, 0.001], color, 6)


static func _ring(st: SurfaceTool, at: Vector3, radius: float, thick: float, color: Color) -> void:
	var path: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		path.append(at + Vector3(cos(a), sin(a), 0) * radius)
	_tube(st, path, [thick], color, 4)
