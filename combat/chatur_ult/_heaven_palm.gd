extends Node3D
## The golden hand of the Priest's ฝ่ามือสวรรค์ (chatur_brahma_radiance.gd): it comes down out of
## the torn clouds, presses the field flat, presses once more, closes round the light and bursts.
## open() puts one on the field; it runs by its own clock (its blows fall on ChaturSkillData's
## BEATS) and frees itself. let_go() ends it early and softly. Cosmetic only.
##
## The hand is one mesh (tools/sculpt_heaven_palm.py, bake_heaven_palm.gd) bent in the vertex
## stage (shaders/heaven_palm.gdshaderinc); this script only sets where the palm is and how the
## fingers are held. Around it one draw each: the ground (shadow, print, cracks, the burst's
## ring), clouds and dust, stones, the light in the fist, the flakes it crumbles into.
## Local space: +Z towards the camera, y 0 the ground, the caster at the origin.

const Q := preload("res://combat/ascend_ult/_quake_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const SKIN := preload("res://shaders/heaven_palm.gdshader")
const GROUND := preload("res://shaders/heaven_palm_ground.gdshader")
const FLAKES := preload("res://shaders/heaven_palm_flakes.gdshader")
const LIGHT := preload("res://shaders/heaven_palm_light.gdshader")
const DIR := "res://assets/vfx/heaven_palm/"

## Its blows, seconds after the release (ChaturSkillData.BEATS says the same).
const PRESS := 1.40
const HARDER := 2.05
const SQUEEZE := 2.90
const BURST := 3.40
const LIFE := 5.60
const CRUMBLE := 0.80

## Metres to a unit of the hand while it lies on the ground, and where: the caster stands in
## the gap between its first two fingers.
const SIZE := 7.8
const ASIDE := -2.2
const WRIST_Z := -12.4
## The arm comes down out of the sky at this slope (radians).
const ARM := 0.96
## The middle of the palm, in the hand's own units.
const PALM := Vector3(0.0, 0.9, 0.0)
const HEART := Vector4(0.0, 0.72, -0.32, 0.7)

## How the hand is held: thumb, index, middle, ring, little (spread, three bends), and the
## thumb's turn across the palm.
const HOLD := {
	"loose": [[Vector4(-0.10, 0.10, 0.22, 0.20), Vector4(0.08, 0.20, 0.30, 0.16), Vector4(-0.01, 0.30, 0.38, 0.20), Vector4(-0.05, 0.38, 0.44, 0.24), Vector4(-0.10, 0.42, 0.48, 0.26)], Vector3(0.06, -0.20, 0.0)],
	"cocked": [[Vector4(0.10, -0.05, -0.02, -0.10), Vector4(-0.05, -0.20, 0.06, -0.08), Vector4(0.0, -0.22, 0.05, -0.08), Vector4(0.02, -0.20, 0.06, -0.08), Vector4(0.05, -0.18, 0.08, -0.06)], Vector3.ZERO],
	"flat": [[Vector4(0.0, 0.0, 0.04, -0.06), Vector4(0.0, -0.02, 0.04, -0.06), Vector4(0.0, -0.02, 0.04, -0.06), Vector4(0.0, -0.02, 0.04, -0.06), Vector4(0.0, -0.02, 0.04, -0.06)], Vector3.ZERO],
	"braced": [[Vector4(0.02, 0.02, 0.16, 0.14), Vector4(-0.01, -0.12, 0.26, 0.18), Vector4(0.0, -0.13, 0.28, 0.18), Vector4(0.01, -0.13, 0.28, 0.18), Vector4(0.02, -0.12, 0.26, 0.18)], Vector3.ZERO],
	"fist": [[Vector4(-0.449, 0.147, 0.449, 1.107), Vector4(0.21, 1.42, 1.80, 1.15), Vector4(-0.03, 1.46, 1.85, 1.15), Vector4(-0.19, 1.50, 1.85, 1.15), Vector4(-0.35, 1.52, 1.80, 1.15)], Vector3(0.349, -0.717, -0.044)],
}
enum { STEADY, OUT, IN, SOFT }
## Its way: [seconds, middle of the palm, pitch (degrees, finger tips up), metres to a unit,
## how it is held, how it gets here from the row before].
const WAY := [
	[0.00, Vector3(-2.2, 17.0, -17.0), -55.0, 6.6, "loose", STEADY],
	[0.90, Vector3(-2.2, 6.6, -5.6), -16.0, 6.6, "loose", OUT],
	[1.24, Vector3(-2.2, 6.4, -5.0), 24.0, 6.8, "cocked", SOFT],
	[PRESS, Vector3(-2.2, 0.85, -5.38), 0.0, SIZE, "flat", IN],
	[1.78, Vector3(-2.2, 1.00, -5.38), 0.0, SIZE, "flat", OUT],
	[1.95, Vector3(-2.2, 2.30, -5.5), 5.0, SIZE, "cocked", SOFT],
	[HARDER, Vector3(-2.2, 0.50, -5.38), 0.0, SIZE, "braced", IN],
	[2.25, Vector3(-2.2, 0.55, -5.38), 0.0, SIZE, "braced", STEADY],
	[2.80, Vector3(-1.2, 4.4, -3.6), 4.0, 5.4, "fist", SOFT],
	[BURST, Vector3(-1.2, 4.6, -3.4), 4.0, 5.3, "fist", STEADY],
	[LIFE, Vector3(-1.2, 5.1, -3.4), 4.0, 5.3, "fist", STEADY],
]
## The fingers close one after the other, the little one first.
const CLOSING := [0.42, 0.30, 0.20, 0.10, 0.0]

static var _meshes := {}

var age := 0.0
## Who it holds down: [the foe's weak reference, how flat].
var _held: Array = []
var _leaving := -1.0
var _hand: MeshInstance3D
var _skin: ShaderMaterial
var _veil: ShaderMaterial
var _ground: ShaderMaterial
var _air: ShaderMaterial
var _rock: ShaderMaterial
var _light: ShaderMaterial
var _flakes: ShaderMaterial
var _posed: Array[ShaderMaterial] = []


## A hand over [param at] (the caster's feet), its fingers towards [param to_camera].
static func open(field: Node3D, at: Vector3, to_camera: Vector3) -> Node3D:
	var me: Node3D = (load("res://combat/chatur_ult/_heaven_palm.gd") as GDScript).new()
	me.name = "HeavenPalm"
	field.add_child(me)
	me.global_transform = Transform3D(Basis(Vector3.UP, atan2(to_camera.x, to_camera.z)), Vector3(at.x, 0.0, at.z))
	me._build()
	me._show()
	return me


## Loads and builds what it needs ahead of the cast.
static func warm(slicer: SceneTree = null) -> void:
	for kind in ["hand", "flakes", "air", "rock", "light", "card"]:
		_mesh(kind)
		await FrameSlicer.pace(slicer)
	load(DIR + "ornament.png")
	await FrameSlicer.pace(slicer)


# ---------------------------------------------------------------------------
# What it is made of
# ---------------------------------------------------------------------------

func _build() -> void:
	var ink: Texture2D = load(DIR + "ornament.png")
	var fine := Q._level() > 0
	_skin = _mat(SKIN, {"ornament": ink, "glass": 0.24 if fine else 0.0})
	# Clear gold needs its depth first; in the lean version it is solid and saves that draw.
	_veil = _mat(SKIN, {"veil": true}) if fine else null
	var first := _skin
	if _veil:
		_veil.next_pass = _skin
		_veil.render_priority = 1
		first = _veil
	_skin.render_priority = 2
	_hand = _add("Hand", _mesh("hand"), first, 40.0)
	_ground = _mat(GROUND, {"ornament": ink, "size": 24.0, "reach": ChaturSkillData.REACH, "lay": Vector2(SIZE, WRIST_Z), "aside": Vector2(ASIDE, ASIDE)})
	_ground.render_priority = -2
	var card := _add("Ground", _mesh("card"), _ground, 30.0)
	if card:
		card.position.y = 0.2
	_air = _quake(Q.CLOUD, {"fire_at": Vector3(0, 0.3, -6.0), "fire_reach": 9.0, "fire_color": Color("ffcf6a"), "shade_color": Vector3(0.96, 0.88, 0.80)})
	_air.render_priority = 3
	_add("Air", _mesh("air"), _air, 40.0)
	_rock = _quake(Q.ROCK, {"heat": 0.0, "edge_color": Color("ffc24a")})
	_add("Rock", _mesh("rock"), _rock, 40.0)
	_light = _mat(LIGHT, {"heart": HEART})
	_light.render_priority = 4
	_flakes = _mat(FLAKES, {"heart": HEART, "spell": CRUMBLE})
	_flakes.render_priority = 4
	for m in [_skin, _veil, _flakes]:
		if m:
			_posed.append(m)


func _add(label: String, mesh: Mesh, mat: Material, reach: float) -> MeshInstance3D:
	if mesh == null or not VfxBudget.can_decorate():
		return null
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	# The vertex stage moves it far from where it is written.
	node.custom_aabb = AABB(Vector3.ONE * -reach, Vector3.ONE * reach * 2.0)
	add_child(node)
	VfxBudget.track_decoration(node)
	return node


static func _mat(shader: Shader, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	for key in params:
		m.set_shader_parameter(key, params[key])
	return m


static func _quake(shader: Shader, params: Dictionary) -> ShaderMaterial:
	var m := _mat(shader, {"grain": Q.GRAIN, "life": LIFE, "leave": 0.9, "age": 0.0}.merged(params))
	if shader == Q.CLOUD:
		m.set_shader_parameter("puffs", Q.PUFFS)
	return m


# ---------------------------------------------------------------------------
# Its clock
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	age += delta
	if age >= LIFE or (_leaving >= 0.0 and age >= _leaving + 0.35):
		queue_free()
		return
	_show()


func _exit_tree() -> void:
	_raise_all()


## The caster fell or left before the last blow: it lets everyone up and fades at once.
func let_go() -> void:
	if _leaving < 0.0:
		_leaving = age
	_raise_all()


static func _ease(p: float, how: int) -> float:
	match how:
		OUT: return 1.0 - pow(1.0 - p, 3.0)
		IN: return p * p * p
		SOFT: return p * p * (3.0 - 2.0 * p)
	return p


static func _span(at: float, from: float, to: float) -> float:
	return clampf((at - from) / (to - from), 0.0, 1.0)


## Sets everything for the present age.
func _show() -> void:
	var row := 1
	while row < WAY.size() - 1 and age >= float(WAY[row][0]):
		row += 1
	var a: Array = WAY[row - 1]
	var b: Array = WAY[row]
	var t := _span(age, a[0], b[0])
	var p := _ease(t, b[5])
	var at: Vector3 = (a[1] as Vector3).lerp(b[1], p)
	var pitch := deg_to_rad(lerpf(a[2], b[2], p))
	var size := lerpf(a[3], b[3], p)
	var closed := 0.0
	if b[4] == "fist":
		closed = 1.0 if a[4] == "fist" else p
	# Straining: held back over the field, then squeezing with all its might.
	var strain := 0.05 * _bump(age, 1.0, 1.22, 1.24) + 0.10 * _bump(age, 2.75, SQUEEZE + 0.1, 3.2) + 0.03 * _bump(age, HARDER, HARDER + 0.01, 2.3)
	at += Vector3(sin(age * 71.0), sin(age * 93.0 + 1.0), 0.0) * strain
	# At the squeeze it clenches a little smaller.
	size *= 1.0 - 0.05 * _ease(_span(age, SQUEEZE - 0.06, SQUEEZE + 0.05), SOFT)
	_pose(a[4], b[4], t, p, closed)
	var up := Vector3(0.0, cos(pitch), -sin(pitch))
	var along := Vector3(0.0, sin(pitch), cos(pitch))
	var turn := Basis(Vector3.LEFT, along, up)
	var gone := _span(age, BURST, BURST + CRUMBLE)
	var fade := 1.0 - (_span(age, _leaving, _leaving + 0.3) if _leaving >= 0.0 else 0.0)
	var frame := Transform3D(turn.scaled(Vector3.ONE * size), at - turn * PALM * size)
	var wrist := Vector2(clampf(ARM + pitch, -0.2, 1.25), 0.0)
	for m in _posed:
		m.set_shader_parameter("wrist", wrist)
	if _hand:
		_hand.transform = frame
		_hand.visible = gone < 1.0
	for m in [_skin, _veil]:
		if m == null:
			continue
		m.set_shader_parameter("gone", gone)
		m.set_shader_parameter("fade", fade)
	_skin.set_shader_parameter("age", age)
	# The palm's sun wakes as it is drawn back; the fist fills with light until the burst.
	var held_light := _ease(_span(age, 2.35, SQUEEZE), SOFT) * lerpf(1.0, 0.35, _span(age, 3.12, 3.3))
	held_light = maxf(held_light, _span(age, BURST - 0.02, BURST + 0.02) * 1.5 * (1.0 - gone))
	var lines := 0.55 * _bump(age, 1.0, PRESS, 1.75) + 0.8 * _bump(age, HARDER - 0.05, HARDER, 2.5) + 0.35 * _span(age, SQUEEZE - 0.1, SQUEEZE)
	_skin.set_shader_parameter("blaze", Vector3(0.35 + 0.65 * _span(age, 0.9, 1.2), held_light, lines))
	_skin.set_shader_parameter("clear", Vector3(global_position.x, global_position.z, 1.9 * (1.0 - closed)))
	_lay_ground(at, size, pitch, closed, fade)
	for m in [_air, _rock]:
		if m:
			m.set_shader_parameter("age", age)
			if _leaving >= 0.0:
				m.set_shader_parameter("life", _leaving + 0.3)
				m.set_shader_parameter("leave", 0.3)
	_show_light(frame, held_light, fade)
	_press_down()


static func _bump(at: float, from: float, top: float, to: float) -> float:
	return _span(at, from, top) if at < top else 1.0 - _span(at, top, to)


func _pose(from: String, to: String, t: float, p: float, closed: float) -> void:
	var a: Array = HOLD[from]
	var b: Array = HOLD[to]
	var out: Array[Vector4] = []
	for f in 5:
		var q := p
		if to == "fist" and from != "fist":
			q = _ease(clampf((t * 1.42 - CLOSING[f]), 0.0, 1.0), SOFT)
		out.append((a[0][f] as Vector4).lerp(b[0][f], q))
	var thumb: Vector3 = (a[1] as Vector3).lerp(b[1], p if closed <= 0.0 or from == "fist" else _ease(clampf(t * 1.42 - CLOSING[0], 0.0, 1.0), SOFT))
	for m in _posed:
		m.set_shader_parameter("pose", out)
		m.set_shader_parameter("oppose", thumb)


func _lay_ground(at: Vector3, size: float, pitch: float, closed: float, fade: float) -> void:
	if _ground == null:
		return
	var high := maxf(at.y - 0.8, 0.0)
	var dark := 0.62 * _span(age, 0.1, 0.9) * (1.0 - _span(age, BURST, BURST + 0.25))
	if closed > 0.0:
		dark *= 0.8
	_ground.set_shader_parameter("above", Vector4(size, at.z - PALM.y * size * cos(pitch), high, dark))
	_ground.set_shader_parameter("aside", Vector2(ASIDE, at.x))
	_ground.set_shader_parameter("closed", closed)
	# The print: bent in by the first press; the second tears its lines open; it glows up once
	# more at the burst and cools.
	var print_ := _span(age, PRESS - 0.01, PRESS + 0.03) * (1.0 - _ease(_span(age, LIFE - 0.9, LIFE), SOFT))
	var hot := 0.0
	if age >= PRESS:
		hot = 0.62 + 0.38 * (1.0 - _span(age, PRESS, PRESS + 0.35))
		if age >= HARDER:
			hot = 0.72 + 0.4 * (1.0 - _span(age, HARDER, HARDER + 0.5))
		if age >= BURST:
			hot = 1.0 - _ease(_span(age, BURST + 0.3, LIFE - 0.6), SOFT)
	var cracks := 0.42 * _ease(_span(age, PRESS, PRESS + 0.12), OUT) + 0.58 * _ease(_span(age, HARDER, HARDER + 0.2), OUT)
	_ground.set_shader_parameter("mark", Vector4(print_, hot, cracks, _ease(_span(age, HARDER, HARDER + 0.12), OUT)))
	_ground.set_shader_parameter("light", Vector2(_span(age, 0.0, 0.6) * (1.0 - 0.7 * _span(age, PRESS, PRESS + 0.1)) * (1.0 - _span(age, BURST, BURST + 0.5)), _span(age, 0.1, 0.5) * (1.0 - _span(age, BURST, BURST + 0.4))))
	# Dusk outside the light; deepest in the held breath before the burst.
	var dusk := 0.42 * _span(age, 0.0, 0.5) + 0.22 * _bump(age, 3.05, 3.3, BURST + 0.05)
	_ground.set_shader_parameter("dusk", dusk * (1.0 - _ease(_span(age, BURST + 0.15, BURST + 0.8), SOFT)))
	var ring := Vector3.ZERO
	for beat: Array in [[PRESS, 0.7, -5.4, 15.0], [HARDER, 0.8, -5.4, 16.0], [BURST, 1.0, -3.4, 20.0]]:
		var q := _span(age, beat[0], float(beat[0]) + 0.55)
		if q > 0.0 and q < 1.0:
			ring = Vector3(2.0 + float(beat[3]) * _ease(q, OUT), float(beat[1]) * (1.0 - q), beat[2])
	_ground.set_shader_parameter("ring", ring)
	_ground.set_shader_parameter("fade", fade)
	_ground.set_shader_parameter("age", age)


## The light in the fist and, from the burst on, the flakes: put up when their time comes.
func _show_light(frame: Transform3D, held_light: float, fade: float) -> void:
	if _light == null:
		return
	if age >= 2.4 and age < BURST + 0.7 and not has_node("Light"):
		VfxBudget.carry(_add.bind("Light", _mesh("light"), _light, 40.0)).call()
	var glow := get_node_or_null("Light") as MeshInstance3D
	if glow:
		glow.transform = frame
		glow.visible = age < BURST + 0.7
		var leak := _span(age, 2.6, SQUEEZE + 0.12) * 0.75 + 0.35 * _bump(age, SQUEEZE - 0.05, SQUEEZE, SQUEEZE + 0.2)
		leak *= 1.0 - _ease(_span(age, 3.12, 3.24), SOFT)
		var burst := _span(age, BURST, BURST + 0.6)
		_light.set_shader_parameter("now", Vector4(leak, _span(age, 2.35, 3.1), held_light * (1.0 - burst), burst))
		_light.set_shader_parameter("age", age)
		_light.set_shader_parameter("fade", fade)
	if age >= BURST and _leaving < 0.0:
		if not has_node("Flakes"):
			_add("Flakes", _mesh("flakes"), _flakes, 40.0)
		var leaf := get_node_or_null("Flakes") as MeshInstance3D
		if leaf:
			leaf.transform = frame
		_flakes.set_shader_parameter("since", age - BURST)
		_flakes.set_shader_parameter("fade", 1.0 - _span(age, LIFE - 0.4, LIFE))


# ---------------------------------------------------------------------------
# Those under it
# ---------------------------------------------------------------------------

## Flattens [param foes] until the burst: only as many as may be drawn, the great ones less.
func hold_down(foes: Array[Node3D]) -> void:
	_raise_all()
	for foe in foes:
		if _held.size() >= (6 if K.lean() else 12):
			break
		var mob := foe as Mob
		if mob and is_instance_valid(mob.visual) and not mob.rooted():
			_held.append([weakref(mob), 0.82 if mob.is_boss else 0.42])


func _press_down() -> void:
	if _held.is_empty():
		return
	if age >= BURST:
		_raise_all()
		return
	var down := _ease(_span(age, PRESS, PRESS + 0.07), OUT) * (1.0 - 0.35 * _span(age, 2.3, 2.8))
	for pair: Array in _held:
		var mob := (pair[0] as WeakRef).get_ref() as Mob
		if mob and is_instance_valid(mob.visual) and not mob.is_dead():
			var tall := lerpf(1.0, pair[1], down)
			var wide := lerpf(1.0, 1.22, down)
			mob.visual.scale = Vector3(wide, tall, wide)


func _raise_all() -> void:
	for pair: Array in _held:
		var mob := (pair[0] as WeakRef).get_ref() as Mob
		if mob and is_instance_valid(mob.visual) and mob.visual.is_inside_tree() and not mob.is_dead():
			var tw := mob.visual.create_tween()
			tw.tween_property(mob.visual, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_held.clear()


# ---------------------------------------------------------------------------
# Meshes, built once
# ---------------------------------------------------------------------------

static func _mesh(kind: String) -> Mesh:
	var level := Q._level()
	var key := "%s%d" % [kind, level]
	if _meshes.has(key):
		return _meshes[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var share: float = [0.45, 0.75, 1.0][level]
	var mesh: Mesh
	match kind:
		"hand": mesh = load(DIR + ("hand_fine.res" if level > 0 else "hand_plain.res"))
		"flakes": mesh = load(DIR + "flakes.res")
		"card": mesh = _card()
		"air": mesh = _air_mesh(rng, share)
		"rock": mesh = _rock_mesh(rng, share)
		"light": mesh = _light_mesh(rng, share)
	_meshes[key] = mesh
	return mesh


static func _card() -> Mesh:
	var m := PlaneMesh.new()
	m.size = Vector2(2, 2)
	return m


## The edge of the print on the ground: [place, way out of the hand] along the five fingers,
## the heel and the sides of the palm.
static func _edge() -> Array:
	var out: Array = []
	# Root, direction, length and half width of each finger, as tools/sculpt_heaven_palm.py has them.
	for f: Array in [[Vector2(-0.25, 0.205), Vector2(-0.7, 0.7), 1.24, 0.13], [Vector2(-0.345, 1.04), Vector2(-0.265, 1), 1.23, 0.105], [Vector2(-0.108, 1.105), Vector2(0.07, 1), 1.35, 0.11],
			[Vector2(0.132, 1.05), Vector2(0.215, 1), 1.27, 0.105], [Vector2(0.35, 0.925), Vector2(0.415, 1), 1.02, 0.09]]:
		var dir := (f[1] as Vector2).normalized()
		var side := Vector2(dir.y, -dir.x)
		for k in 5:
			var along: Vector2 = f[0] + dir * float(f[2]) * lerpf(0.34, 0.94, k / 4.0)
			out.append([along + side * float(f[3]), (side + dir * 0.15).normalized()])
			out.append([along - side * float(f[3]), (dir * 0.15 - side).normalized()])
		out.append([f[0] + dir * (float(f[2]) + 0.06), dir])
	for p: Array in [[0.46, 0.75, 1, 0.1], [0.46, 0.5, 1, 0], [0.42, 0.25, 1, -0.1], [0.34, 0.03, 0.9, -0.4], [-0.33, 0.05, -0.8, -0.5], [-0.42, 0.85, -1, 0.2]]:
		out.append([Vector2(p[0], p[1]), Vector2(p[2], p[3]).normalized()])
	return out.map(func(e: Array) -> Array:
		var at: Vector2 = e[0]
		var way: Vector2 = e[1]
		return [Vector3(ASIDE - at.x * SIZE, 0.0, WRIST_Z + at.y * SIZE), Vector3(-way.x, 0.0, way.y)])


## Clouds that tear open over the field and close round the arm, the air pressed out ahead of
## the hand, the dust each blow throws out along its edge, the gold of the burst.
static func _air_mesh(rng: RandomNumberGenerator, share: float) -> Mesh:
	var s := Q.Cards.new()
	var list: Array = []
	var white := Color("fffdf8")
	# High up, round the arm.
	var ring := int(round(26 * share))
	for i in ring:
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / ring
		var dir := Vector3(sin(a), cos(a) * 0.35, cos(a) * 0.8)
		var hub := Vector3(-2.3, 13.5, -19.5)
		list.append([hub + dir * 1.5, Color(white, 0.95), rng.randf() * 0.1, 7.5 + rng.randf(), dir * rng.randf_range(9.0, 14.0), 1.9, 1.6, rng.randf_range(2.8, 4.2), 0.35])
	# Low, right over the field: blown apart in a ring as the sky opens.
	var torn := int(round(24 * share))
	for i in torn:
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / torn
		var dir := Vector3(sin(a), 0.0, cos(a))
		list.append([Vector3(0, rng.randf_range(4.4, 6.0), -5.0) + dir * 2.4, Color(white, 0.9), rng.randf() * 0.06, rng.randf_range(0.9, 1.25), dir * rng.randf_range(22, 30) + Vector3.UP * rng.randf_range(0.0, 1.5), 2.6, 1.1, rng.randf_range(2.2, 3.4), 0.35])
	var edge := _edge()
	var dust := Color("f7dfb4")
	for i in edge.size():
		if share < 0.7 and i % 2 == 1:
			continue
		var at: Vector3 = edge[i][0]
		var way: Vector3 = edge[i][1]
		# The caster stands between two fingers: nothing is blown over it.
		var near := Vector2(at.x, at.z).length() < 2.6
		if near:
			continue
		var tan := Vector3(way.z, 0, -way.x)
		# The air under it, before it lands.
		if i % 3 == 0:
			list.append([at * 0.8 + Vector3.UP * 0.3, Color(dust, 0.55), rng.randf_range(1.02, 1.2), 0.5, way * rng.randf_range(9, 14), 3.0, 0.4, rng.randf_range(1.2, 1.8), 0.4])
		# The first press: a wall that starts as the outline of the hand.
		for k in 2:
			var v := rng.randf_range(20.0, 27.0) if k == 0 else rng.randf_range(8.0, 15.0)
			list.append([at + tan * rng.randf_range(-0.4, 0.4) + Vector3.UP * 0.4, dust.lightened(rng.randf() * 0.25), PRESS - 0.02 + rng.randf() * 0.03, rng.randf_range(0.75, 1.15), way * v + Vector3.UP * rng.randf_range(2.5, 8.0) + tan * rng.randf_range(-2, 2), 3.6, 0.7, rng.randf_range(1.7, 2.9), 0.8])
		# The second: harder and higher, a little gold in it.
		list.append([at + Vector3.UP * 0.4, dust.lightened(rng.randf() * 0.2), HARDER - 0.02 + rng.randf() * 0.03, rng.randf_range(0.75, 1.2), way * rng.randf_range(16, 32) + Vector3.UP * rng.randf_range(5.0, 14.0), 3.8, 0.7, rng.randf_range(1.7, 2.9), 1.2])
	# The burst: a rolling ring of golden dust.
	var front := int(round(40 * share))
	for i in front:
		var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / front
		var dir := Vector3(sin(a), 0, cos(a))
		list.append([Vector3(-1.2, 0.5, -3.4) + dir * 2.0, dust.lightened(0.2 + rng.randf() * 0.2), BURST + rng.randf() * 0.02, rng.randf_range(0.7, 1.0), dir * rng.randf_range(38, 46) + Vector3.UP * rng.randf_range(0.5, 3.0), 4.2, 0.7, rng.randf_range(1.6, 2.5), 2.0])
	list.sort_custom(func(p, q): return (p[0] as Vector3).z < (q[0] as Vector3).z)
	for p in list:
		s.puff(rng, p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8])
	# The air it tears through as it falls.
	for i in int(round(34 * share)):
		var from: Array = edge[(i * 7) % edge.size()]
		s.needle((from[0] as Vector3) + Vector3.UP * rng.randf_range(8.0, 13.0), Q.PALE, PRESS - 0.16 + rng.randf() * 0.06, 0.2, Vector3.DOWN * rng.randf_range(50, 75), rng.randf_range(0.04, 0.08), 0.08, 0.1, 0.0)
	# Sparks of gold struck from the edge, and from the fist.
	for i in int(round(90 * share)):
		var from: Array = edge[rng.randi() % edge.size()]
		var second := i % 2 == 1
		var up := rng.randf_range(6.0, 16.0) if second else rng.randf_range(3.0, 10.0)
		s.needle((from[0] as Vector3) + Vector3.UP * 0.3, Q.PALE if i % 3 else Q.GOLD, (HARDER if second else PRESS) + rng.randf() * 0.05, rng.randf_range(0.3, 0.6), (from[1] as Vector3) * rng.randf_range(6, 17) + Vector3.UP * up, rng.randf_range(0.03, 0.065), rng.randf_range(0.08, 0.16), 1.7, 12.0)
	for i in int(round(70 * share)):
		var a := rng.randf() * TAU
		var tilt := rng.randf_range(0.1, 1.5)
		var dir := Vector3(sin(a) * sin(tilt), cos(tilt), cos(a) * sin(tilt))
		var from := Vector3(-1.2, 3.6, -3.4) + dir * 1.5
		if i % 3 == 0:
			s.ember(rng, from, Q.GOLD, BURST + rng.randf() * 0.1, rng.randf_range(0.8, 1.6), dir * rng.randf_range(8, 20), rng.randf_range(0.07, 0.15), 1.6, 7.0)
		else:
			s.needle(from, Q.PALE, BURST + rng.randf() * 0.06, rng.randf_range(0.35, 0.7), dir * rng.randf_range(18, 40), rng.randf_range(0.04, 0.09), rng.randf_range(0.1, 0.2), 1.7, 8.0)
	return s.done(20.0)


## Slabs of the ground tipped up along the edge of the print, and stones thrown out by both blows.
static func _rock_mesh(rng: RandomNumberGenerator, share: float) -> Mesh:
	var s := Q.Solid.new()
	var edge := _edge()
	for i in edge.size():
		var at: Vector3 = edge[i][0]
		var way: Vector3 = edge[i][1]
		if Vector2(at.x, at.z).length() < 2.4:
			continue
		if i % (2 if share > 0.6 else 3) == 0:
			_slab(s, rng, at + way * 0.45, way, rng.randf_range(0.8, 1.5), rng.randf_range(0.9, 1.5), rng.randf_range(0.35, 0.8), PRESS + rng.randf() * 0.04)
	for i in int(round(56 * share)):
		var from: Array = edge[rng.randi() % edge.size()]
		var tiny := i % 3 > 0
		var way: Vector3 = from[1]
		var second := i % 2 == 1
		var speed := way * rng.randf_range(2.5, 7.0) + Vector3.UP * (rng.randf_range(6.0, 10.5) if second else rng.randf_range(4.0, 8.0))
		if Vector2(from[0].x, from[0].z).length() < 4.0:
			continue
		Q._chunk(s, rng, (from[0] as Vector3) + way * 0.3 + Vector3.UP * 0.3, rng.randf_range(0.10, 0.2) if tiny else rng.randf_range(0.28, 0.55), speed, (HARDER if second else PRESS) + rng.randf() * 0.04, tiny)
	# Sunlit earth, not the quake's basalt.
	for i in s.c.size():
		s.c[i] = s.c[i].lerp(Color("f0cc98"), 0.55)
	return s.done(20.0)


## One broken slab: its foot in the edge, its top leaning along [param way].
static func _slab(s: Q.Solid, rng: RandomNumberGenerator, at: Vector3, way: Vector3, length: float, width: float, steep: float, delay: float) -> void:
	var side := Vector3(-way.z, 0, way.x)
	var run := (way + Vector3.UP * steep).normalized()
	var rise := Vector3.UP * (steep * length + 0.6)
	s.piece(rng, at, delay, Vector4(rise.x, rise.y, rise.z, 0), Q.STONE[rng.randi() % Q.STONE.size()], steep * length + 0.3)
	var thick := (way * steep - Vector3.UP).normalized() * rng.randf_range(0.22, 0.36)
	var top: Array = []
	for p in [[-0.35, -0.42], [0.28, -0.5], [0.72, -0.22], [1.0, 0.05], [0.66, 0.36], [0.2, 0.5], [-0.35, 0.4]]:
		top.append(at + run * length * (float(p[0]) + rng.randf_range(-0.05, 0.05)) + side * width * (float(p[1]) + rng.randf_range(-0.06, 0.06)))
	var mid: Vector3 = at + run * length * 0.3 + thick * 0.5
	s.face(top, mid, [0, 0, 0, 0, 0, 0, 0], [2, 3, 4])
	for i in top.size() - 1:
		s.face([top[i], top[i + 1], top[i + 1] + thick, top[i] + thick], mid, [0, 0, 0, 0], [0])


## The light of the fist (shaders/heaven_palm_light.gdshader).
static func _light_mesh(rng: RandomNumberGenerator, share: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var card := func(way: Vector3, kind: float, pick: float, across: Vector2, along: Vector2) -> void:
		for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			st.set_uv(Vector2(across[c[0]], along[c[1]]))
			st.set_uv2(Vector2(kind, pick))
			st.add_vertex(way)
	card.call(Vector3.UP, 3.0, 0.5, Vector2(-1, 1), Vector2(-1, 1))
	# Out between the closed fingers, under the thumb, through both ends of the fist.
	for i in int(round(22 * share)):
		var way := Vector3(-1.0 if i % 2 == 0 else 1.0, rng.randf_range(-0.3, 0.5), rng.randf_range(-0.5, 0.4))
		if i % 4 > 0:
			# Three gaps between four fingers, from under the palm over the finger tips to the knuckles.
			var turn := rng.randf_range(-1.6, 0.95)
			way = Vector3([-0.23, 0.0, 0.23][i % 3] + rng.randf_range(-0.04, 0.04), cos(turn), sin(turn))
		card.call(way.normalized(), 0.0, rng.randf(), Vector2(-1, 1), Vector2(0, 1))
	for i in int(round(30 * share)):
		var y := 1.0 - 2.0 * (float(i) + 0.5) / (30.0 * share)
		var a := float(i) * 2.39996
		var way := Vector3(cos(a) * sqrt(1.0 - y * y), sin(a) * sqrt(1.0 - y * y), y)
		card.call(way, 1.0, rng.randf(), Vector2(-1, 1), Vector2(0, 1))
	for i in int(round(46 * share)):
		var a := rng.randf() * TAU
		var y := rng.randf_range(-0.7, 0.7)
		card.call(Vector3(cos(a) * sqrt(1.0 - y * y), sin(a) * sqrt(1.0 - y * y), y), 2.0, rng.randf(), Vector2(-1, 1), Vector2(0, 1))
	return st.commit()
