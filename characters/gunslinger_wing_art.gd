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
	# The ★500 halo rides above the head, out of the icon's frame: the icon shows the wings.
	var halo := wings.find_child("Halo", true, false)
	if halo:
		halo.free()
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
	# The harness between the shoulder blades: a gold rune medallion the two wing sockets
	# meet in, so no seam shows where the wings leave the back.
	var harness := MeshInstance3D.new()
	harness.name = "Harness"
	harness.mesh = harness_mesh()
	harness.set_surface_override_material(0, body_material())
	harness.set_surface_override_material(1, glow_material())
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
	harness.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	harness.set_meta("no_outline", true)
	_fit.add_child(harness)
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


## The medallion: a flattened gold boss, its left half pearl and its right night, a rune
## ring of the class's colour round it.
static func harness_mesh() -> ArrayMesh:
	if _meshes.has("harness"):
		return _meshes["harness"]
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 6
	var sides := 16
	var flat := Vector3(0.2, 0.17, 0.08)
	for i in rows:
		var t0 := PI * float(i) / rows
		var t1 := PI * float(i + 1) / rows
		for j in sides:
			var p0 := TAU * float(j) / sides
			var p1 := TAU * float(j + 1) / sides
			for q in [[t0, p0], [t1, p0], [t1, p1], [t0, p0], [t1, p1], [t0, p1]]:
				var d := Vector3(sin(q[0]) * cos(q[1]), cos(q[0]), sin(q[0]) * sin(q[1]))
				var c: Color = GOLD.darkened(0.15)
				if d.z < -0.55:
					c = WHITE[2] if d.x > 0.0 else BLACK[2]
				body.set_color(c)
				body.set_normal((d / flat).normalized())
				body.add_vertex(d * flat)
	var ring: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		ring.append(Vector3(cos(a) * 0.15, sin(a) * 0.125, -0.07))
	_tube(glow, ring, [0.012], RUNE, 4)
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes["harness"] = mesh
	return mesh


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


## A surface over a grid f(i / steps_u, j / steps_v), its normals from the grid itself.
static func _sheet(st: SurfaceTool, f: Callable, steps_u: int, steps_v: int, inner: Color, outer: Color, outer_on_u := true) -> void:
	var pts: Array = []
	for i in steps_u + 1:
		var row: Array = []
		for j in steps_v + 1:
			row.append(f.call(float(i) / steps_u, float(j) / steps_v))
		pts.append(row)
	for i in steps_u:
		for j in steps_v:
			var quad := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]
			for q in quad:
				var qi: int = q[0]
				var qj: int = q[1]
				var du: Vector3 = pts[mini(qi + 1, steps_u)][qj] - pts[maxi(qi - 1, 0)][qj]
				var dv: Vector3 = pts[qi][mini(qj + 1, steps_v)] - pts[qi][maxi(qj - 1, 0)]
				var w := float(qi) / steps_u if outer_on_u else float(qj) / steps_v
				st.set_color(inner.lerp(outer, w * w))
				st.set_normal(du.cross(dv).normalized())
				st.add_vertex(pts[qi][qj])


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
	var cols: Array = WHITE if white else BLACK
	var membrane: Color = cols[0]
	var edge: Color = cols[1]
	var bone: Color = cols[2]
	var vein := Color("e2cf9e") if white else Color("4a2450")
	var claw := GOLD if p_tier != "lv100" else (Color("e8e0d0") if white else Color("141018"))
	if p_tier == "dragon":
		bone = bone.lerp(DragonGearData.JADE, 0.35)
		claw = DragonGearData.GOLD
	elif p_tier == "heaven":
		bone = bone.lerp(Star500Gear.GOLD, 0.3)
	var rune := DragonGearData.GLOW if p_tier == "dragon" else RUNE
	# The edge glow and the membrane runes: gold on the white wing; crimson (violet at ★500)
	# on the black.
	var rim := GOLD if white else (VIOLET if p_tier == "heaven" else CRIMSON)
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
		_sheet(body, func(u: float, t: float) -> Vector3: return _panel(a, b, true, b_finger, u, t), STEPS, STEPS, membrane, edge)
	_sheet(body, func(s: float, v: float) -> Vector3: return _root(s, v), STEPS + 1, STEPS, membrane, edge, false)
	# Veins: fine lines branching through every panel, lying in the membrane.
	for i in spokes.size() - 1:
		var a: Vector3 = spokes[i]
		var b: Vector3 = spokes[i + 1]
		var b_finger := i + 1 < tips.size()
		for t0 in [0.34, 0.68]:
			var path := _trace(func(u: float) -> Vector3: return _panel(a, b, true, b_finger, u, t0 + 0.06 * sin(u * 7.0)), 0.18, 0.9, 6)
			_tube(body, path, [0.009, 0.006, 0.003], vein, 4)
	for s0 in [0.35, 0.7]:
		_tube(body, _trace(func(v: float) -> Vector3: return _root(s0 + 0.04 * sin(v * 6.0), v), 0.1, 0.85, 5), [0.009, 0.006, 0.003], vein, 4)
	# Bones: tapered round tubes with knuckles; the shoulder joint a socket into the back.
	_tube(body, _trace(func(s: float) -> Vector3: return _arm(s), 0.0, 1.0, 8), [0.075, 0.06, 0.055, 0.05, 0.06, 0.05, 0.045, 0.042, 0.05], bone, 8)
	_ball(body, SHOULDER, 0.12, bone)
	_tube(body, [SHOULDER, SHOULDER + Vector3(-0.16, -0.02, 0.06)], [0.11, 0.09], bone, 8)
	_ball(body, SHOULDER + Vector3(-0.16, -0.02, 0.06), 0.09, bone)
	_ball(body, ELBOW, 0.07, bone)
	_ball(body, WRIST, 0.065, bone)
	for tip: Vector3 in tips:
		_tube(body, _trace(func(u: float) -> Vector3: return _finger(tip, u), 0.0, 1.0, 6), [0.04, 0.034, 0.03, 0.026, 0.021, 0.016, 0.012], bone, 6)
		_ball(body, _finger(tip, 0.5), 0.034, bone)
		# The claw at the tip, curving on along the finger.
		var dir: Vector3 = (tip - WRIST).normalized()
		_tube(body, [tip, tip + dir * 0.12 + Vector3(0, -0.03, 0), tip + dir * 0.18 + Vector3(0, -0.1, 0)], [0.03, 0.018, 0.002], claw, 6)
	# The thumb at the wrist: a short bone and a hooked claw.
	var thumb := WRIST + Vector3(0.02, 0.14, 0.04)
	_tube(body, [WRIST, thumb], [0.04, 0.03], bone, 6)
	_tube(body, [thumb, thumb + Vector3(0.0, 0.08, 0.01), thumb + Vector3(-0.07, 0.12, 0.02)], [0.032, 0.02, 0.002], claw, 6)
	# The rune gunnery: gold studs down the arm, a ring of six rune chambers at the wrist.
	for k in 4:
		_ball(body, _arm(0.15 + 0.22 * float(k)) + Vector3(0, 0, -0.05), 0.032, GOLD)
	_ball(body, SHOULDER + Vector3(0, 0, -0.1), 0.05, GOLD)
	var rings := 1 if p_tier == "lv100" else (3 if p_tier == "heaven" else 2)
	for r in rings:
		var radius := 0.15 + 0.07 * float(r)
		_ring(glow, WRIST + Vector3(0, 0, -0.05 - 0.01 * float(r)), radius, 0.014, rune if r % 2 == 0 else GOLD)
	for k in 6:
		var ang := TAU * float(k) / 6.0
		_ball(glow, WRIST + Vector3(cos(ang) * 0.15, sin(ang) * 0.15, -0.07), 0.026, rune)
	# The edge glow: a soft rim all along the trailing edge, thicker by tier.
	var rim_r := 0.012 + 0.003 * float(rank)
	for i in spokes.size() - 1:
		var a: Vector3 = spokes[i]
		var b: Vector3 = spokes[i + 1]
		var b_finger := i + 1 < tips.size()
		_tube(glow, _trace(func(t: float) -> Vector3: return _panel(a, b, true, b_finger, 1.0, t), 0.0, 1.0, 10), [rim_r], rim, 4)
	_tube(glow, _trace(func(s: float) -> Vector3: return _root(s, 1.0), 0.0, 1.0, 10), [rim_r], rim, 4)
	# Star tiers: a rune line down every finger, a rune sigil in every panel, rune motes
	# drifting off the trailing edge.
	if rank >= 1:
		for tip: Vector3 in tips:
			_tube(glow, _trace(func(u: float) -> Vector3: return _finger(tip, u) + Vector3(0, 0, -0.035), 0.15, 0.85, 5), [0.009, 0.006], rune, 4)
		for i in spokes.size() - 1:
			var a: Vector3 = spokes[i]
			var b: Vector3 = spokes[i + 1]
			var b_finger := i + 1 < tips.size()
			var c := _panel(a, b, true, b_finger, 0.62, 0.5)
			var n := (_panel(a, b, true, b_finger, 0.7, 0.5) - c).cross(_panel(a, b, true, b_finger, 0.62, 0.6) - c).normalized()
			_sigil(glow, c, n, 0.06 + 0.01 * float(rank), rim)
		var motes := 4 + 3 * rank
		for k in motes:
			var i := k % (spokes.size() - 1)
			var b_finger := i + 1 < tips.size()
			var at := _panel(spokes[i], spokes[i + 1], true, b_finger, 1.0, 0.3 + 0.4 * fmod(float(k) * 0.37, 1.0))
			at += (at - WRIST).normalized() * (0.1 + 0.08 * fmod(float(k) * 0.61, 1.0)) + Vector3(0, 0, -0.05)
			_diamond(glow, at, 0.03 + 0.008 * float(rank), rim if k % 2 == 0 else rune)
	# The higher tiers layer covert membranes (dragon: jade scales; ★500: feathers) along the
	# arm on both faces, laid over the sheet so nothing opens up.
	if rank >= 2:
		var count := 6 if p_tier == "dragon" else 9
		var cover := bone.lerp(GOLD, 0.25) if p_tier == "heaven" else bone.lerp(membrane, 0.4)
		for k in count:
			var s := 0.08 + 0.86 * float(k) / float(count - 1)
			var base := _root(s, 0.0)
			var down := (_root(s, 0.55) - base)
			for face in [-1.0, 1.0]:
				_leaf(body, base + Vector3(0, 0, 0.022 * face), down * (0.7 if p_tier == "dragon" else 0.85), 0.07 + 0.02 * float(k % 2), cover, membrane)
	# The dragon's spines along the arm.
	if p_tier == "dragon":
		for k in 5:
			var at := _arm(0.12 + 0.18 * float(k))
			_tube(body, [at, at + Vector3(-0.05, 0.12, 0.0)], [0.025, 0.002], claw, 6)
	var mesh := body.commit()
	glow.commit(mesh)
	_meshes[key] = mesh
	return mesh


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


## A round knuckle (a small UV sphere).
static func _ball(st: SurfaceTool, at: Vector3, r: float, color: Color) -> void:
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
				st.set_color(color)
				st.set_normal(d)
				st.add_vertex(at + d * r)


static func _ring(st: SurfaceTool, at: Vector3, radius: float, thick: float, color: Color) -> void:
	var path: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		path.append(at + Vector3(cos(a), sin(a), 0) * radius)
	_tube(st, path, [thick], color, 4)


## A rune sigil lying in the membrane (a ring with a six-chamber star inside), centred on
## the sheet so it shows from both faces.
static func _sigil(st: SurfaceTool, at: Vector3, n: Vector3, r: float, color: Color) -> void:
	var u := n.cross(Vector3.UP if absf(n.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).normalized()
	var w := n.cross(u).normalized()
	var ring: Array = []
	for k in 19:
		var a := TAU * float(k) / 18.0
		ring.append(at + (u * cos(a) + w * sin(a)) * r)
	_tube(st, ring, [0.006], color, 4)
	for k in 3:
		var a := TAU * float(k) / 3.0
		var b := a + PI / 3.0
		_tube(st, [at + (u * cos(a) + w * sin(a)) * r * 0.75, at + (u * cos(b + TAU / 3.0) + w * sin(b + TAU / 3.0)) * r * 0.75], [0.005], color, 4)


## A small rune mote (an octahedron).
static func _diamond(st: SurfaceTool, at: Vector3, r: float, color: Color) -> void:
	var axes := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var a: Vector3 = axes[0] * sx * r
				var b: Vector3 = axes[1] * sy * r * 1.6
				var c: Vector3 = axes[2] * sz * r
				var n := (a + b + c).normalized()
				for p in [a, b, c]:
					st.set_color(color)
					st.set_normal(n)
					st.add_vertex(at + p)


## A covert leaf (a scale or a feather): a solid lens from [param base] along [param along],
## [param width] wide, its tip shading toward [param tip_color].
static func _leaf(st: SurfaceTool, base: Vector3, along: Vector3, width: float, color: Color, tip_color: Color) -> void:
	var side := along.cross(Vector3.BACK).normalized() * width
	var n := along.cross(side).normalized()
	var pts: Array = []
	for k in 7:
		var t := float(k) / 6.0
		var half := sin(PI * minf(t * 1.1, 1.0)) * (1.0 - t * 0.3)
		pts.append([base + along * t + side * half, base + along * t - side * half, t])
	for k in 6:
		var a: Array = pts[k]
		var b: Array = pts[k + 1]
		for v in [[a[0], a[2]], [b[0], b[2]], [b[1], b[2]], [a[0], a[2]], [b[1], b[2]], [a[1], a[2]]]:
			st.set_color(color.lerp(tip_color, float(v[1]) * 0.6))
			st.set_normal(n)
			st.add_vertex(v[0])
