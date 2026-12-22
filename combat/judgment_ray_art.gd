class_name JudgmentRayArt
extends Node3D
## Art only, painted (combat/skill_art/_mage_finale.gd). One sequence owns the clock and the
## single damage callback: a seal is written under the marked foe and another in the sky over
## him, golden rings come down on him, and the column falls through them as the hit lands.
const FINALE := preload("res://combat/skill_art/_mage_finale.gd")
const G := FINALE.G
const P := FINALE.P
const K := FINALE.K
const HEIGHT := 9.2
const TAIL := 1.35
## Where the sky seal hangs: over the foe and his health bar, in the player's view.
const SEAL_HIGH := 4.35
const LONG := 100.0
var _ground: MeshInstance3D
var _sky: MeshInstance3D
var _beam: MeshInstance3D
var _coil: MeshInstance3D
var _crowns: Array[MeshInstance3D] = []
## The wind-up length (set by JudgmentRaySequence): the gathering lasts until the ray lands.
var release_seconds := 1.05


## One painted piece. The three essential ones (both seals, the column) are never budgeted.
func _node(label: String, mesh: Mesh, priority: int, params := {}, optional := false) -> MeshInstance3D:
	if optional and not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	var mat := K.material(P.PAINT, {"life": LONG}.merged(params))
	mat.render_priority = priority
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 4.0
	add_child(node)
	if optional:
		VfxBudget.track_decoration(node)
	return node


func _ready() -> void:
	_ground = _node("JudgmentTargetSeal", G.rune(G.HOLY, 8, 3, 0.05, 0.42), -1, {"roll": 0.9})
	_ground.position.y = 0.07
	_sky = _node("JudgmentHeavenSeal", G.rune(G.HOLY, 8, 3, 0.06, 0.22), 0, {"roll": -0.7})
	_sky.position.y = SEAL_HIGH
	# Drawn a little behind the foe, so that he stands dark against the light.
	_beam = _node("JudgmentEssentialColumn", FINALE.column(), 1, {"face": 1, "near": -1.1})
	_coil = _node("JudgmentColumnCoil", P.coil(G.HOLY, 1.0, 1.0, 2.5, 0.05, 1), 2, {"roll": 5.0}, true)
	for i in VfxBudget.count(3, 1):
		var crown := _node("JudgmentOrbitalCrown", P.ring(G.HOLY, 0.16, 10, 0.24, 0.0, false), 2, {"roll": 2.2 if i % 2 == 0 else -2.2}, true)
		if crown:
			_crowns.append(crown)
	draw_stage(0.0, -1.0)
	if scale.x > 0.01:
		FINALE.verdict_gather(self, release_seconds)


func _paint(node: MeshInstance3D, age: float, fade: float) -> void:
	if not node:
		return
	node.visible = node.visible and fade > 0.004
	var mat := node.material_override as ShaderMaterial
	mat.set_shader_parameter("age", age)
	mat.set_shader_parameter("fade", fade)


## [param charge] 0..1 of the wind-up; [param after] seconds since the hit, negative before it.
func draw_stage(charge: float, after: float) -> void:
	var landed := after >= 0.0
	var age := charge * release_seconds + maxf(after, 0.0)
	var fade := 1.0 - smoothstep(0.75, TAIL, maxf(after, 0.0))
	var written := 1.0 if landed else 1.0 - pow(1.0 - clampf(charge / 0.6, 0.0, 1.0), 3.0)
	var kick := 0.16 * (1.0 - smoothstep(0.0, 0.25, after)) if landed else 0.0
	_ground.visible = true
	_ground.scale = Vector3.ONE * maxf(0.001, 2.7 * written * (1.0 + kick))
	_paint(_ground, age, fade)
	# The sky seal leans its face to the player.
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var yaw := 0.0
	if camera:
		var d := camera.global_position - global_position
		yaw = atan2(d.x, d.z)
	_sky.visible = true
	_sky.rotation = Vector3(0.62, yaw, 0.0)
	_sky.scale = Vector3.ONE * maxf(0.001, 2.35 * written * (1.0 + kick))
	_paint(_sky, age, 1.0 - smoothstep(0.55, 0.95, maxf(after, 0.0)))
	# Descent reaches the floor exactly when the sequence applies damage.
	var descent := 1.0 if landed else smoothstep(0.78, 1.0, charge)
	# It lands wide, holds, then narrows to a thread instead of fading to a mist.
	var width := 1.0 if not landed else (1.0 + 0.3 * (1.0 - smoothstep(0.0, 0.12, after))) * (1.0 - 0.96 * smoothstep(0.4, 0.72, after))
	var tall := maxf(0.001, HEIGHT * descent)
	var gone := 1.0 - smoothstep(0.62, 0.74, maxf(after, 0.0))
	_beam.visible = descent > 0.001
	_beam.scale = Vector3(1.9 * width, tall, 1.0)
	_beam.position.y = HEIGHT - tall
	_paint(_beam, age, gone)
	if _coil:
		_coil.visible = landed
		_coil.scale = Vector3(1.35 * (0.6 + 0.4 * width), HEIGHT * 0.72, 1.35 * (0.6 + 0.4 * width))
		_paint(_coil, age, (1.0 - smoothstep(0.4, 0.68, after)) if landed else 0.0)
	# The rings come down out of the seal one after another and burst wide as it lands.
	for i in _crowns.size():
		var crown := _crowns[i]
		var way := smoothstep(0.25 + 0.12 * float(i), 0.8 + 0.08 * float(i), charge)
		crown.visible = landed or way > 0.0
		crown.position.y = lerpf(SEAL_HIGH, 0.5 + 1.0 * float(i), way)
		var wide := 1.5 - 0.18 * float(i)
		crown.scale = Vector3.ONE * maxf(0.001, wide * (0.5 + 0.5 * way) * (1.0 + (1.1 * (1.0 - exp(-after * 7.0)) if landed else 0.0)))
		_paint(crown, age, (1.0 - smoothstep(0.18, 0.42, after)) if landed else minf(1.0, way * 4.0))


## Draws the painted column once while a zone loads (its shader: ShaderWarm).
static func warm_up(parent: Node3D, at: Vector3) -> void:
	var art := JudgmentRayArt.new()
	art.position = at
	art.scale = Vector3.ONE * 0.001
	parent.add_child(art)
	art.draw_stage(1.0, 0.1)
	art.create_tween().tween_interval(0.4).finished.connect(art.queue_free, CONNECT_ONE_SHOT)
