extends Node3D
## The two great thunder guns of ล็อกเป้าจากฟ้า, over the gunslinger from its wind-up to its
## last rocket: they form on either side, cross before it, spin apart, snap up at the sky, and
## kick with every rocket they send (the rockets: _sky_lock.gd). One draw for both (its mesh
## and shader are the rockets'), moved by two matrices a frame. A kit, cosmetic only.
##
##   SkyGuns.draw(field, caster, windup)        # the wind-up (god_art/chatur_thunderbolt.gd)
##
## It goes with the cast: a wind-up broken off, a caster that falls or leaves ends it.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const SkyLock := preload("res://combat/chatur_ult/_sky_lock.gd")
const ID := "chatur_thunderbolt"
## How far they turn when they cross, from straight up.
const CROSS := 0.72
## How much they lean apart as they fire.
const LEAN := 0.12
const LEAVE := 0.32
const SIZE := 1.3

var clock := 0.0
var windup := 1.5
var _caster: WeakRef
var _visual: WeakRef
var _generation := -1
var _cast: WeakRef
var _field: Node
var _zone: StringName
var _many: MultiMesh
var _mat: ShaderMaterial
var _frame := Basis.IDENTITY
var _gone := -1.0
var _cocked := false


static func draw(field: Node3D, who: Node3D, seconds: float) -> Node3D:
	if not is_instance_valid(field) or not field.is_inside_tree() or not is_instance_valid(who) or not VfxBudget.can_decorate():
		return null
	var guns: Node3D = new()
	guns.name = "SkyGuns"
	field.add_child(guns)
	guns.top_level = true
	guns.global_transform = Transform3D.IDENTITY
	guns._begin(field, who, maxf(seconds, 0.2))
	return guns


func _begin(field: Node, who: Node3D, seconds: float) -> void:
	windup = seconds
	_field = field
	_zone = Game.current_zone
	_caster = weakref(who)
	var visual := StarSkillArt._visual(who)
	if visual:
		_visual = weakref(visual)
		_generation = visual.skill_generation
	var cast := who.get_node_or_null("StarCast_" + ID)
	if cast:
		_cast = weakref(cast)
	_frame = SkyLock.aim_frame(who)
	_many = MultiMesh.new()
	_many.transform_format = MultiMesh.TRANSFORM_3D
	_many.use_custom_data = true
	_many.mesh = SkyLock.mesh("gun")
	_many.instance_count = 2
	var node := MultiMeshInstance3D.new()
	node.multimesh = _many
	_mat = SkyLock.paint(SkyLock.ROCKET)
	_mat.set_shader_parameter("mode", 1)
	_mat.render_priority = 1
	node.material_override = _mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	VfxBudget.track_decoration(node)
	node.custom_aabb = AABB(Kit.flat(who.global_position) - Vector3(25, 5, 25), Vector3(50, 30, 50))
	_place()


## Seconds the guns fire after the release.
static func firing() -> float:
	return SkyLock.FIRE_FROM + SkyLock.FIRE_STEP * float(SkyLock.FIRE_PAIRS)


func _process(delta: float) -> void:
	clock += delta
	if _gone < 0.0 and (not _held() or clock >= windup + firing() + 0.12):
		_gone = clock
	if _gone >= 0.0 and clock >= _gone + LEAVE:
		queue_free()
		return
	if not _cocked and clock >= windup * 0.5:
		_cocked = true
		if Kit.own(_caster.get_ref()):
			AudioManager.play_sfx(&"gun_reload", -7.0)
	_place()


## Does the cast they belong to still run?
func _held() -> bool:
	var who: Variant = _caster.get_ref()
	if not Kit.caster_ok(who, _field, _zone):
		return false
	if clock < windup:
		if _visual:
			var visual := _visual.get_ref() as HeroVisual
			if not is_instance_valid(visual) or visual.skill_generation != _generation:
				return false
		if _cast and not is_instance_valid(_cast.get_ref()):
			return false
	return true


func _place() -> void:
	var who: Variant = _caster.get_ref()
	if not is_instance_valid(who) or not (who as Node3D).is_inside_tree():
		return
	var t := clock / windup
	var come := smoothstep(0.04, 0.24, t)
	var cross := smoothstep(0.18, 0.36, t) * (1.0 - smoothstep(0.5, 0.86, t))
	var spin := smoothstep(0.5, 0.88, t)
	spin = spin * spin * (3.0 - 2.0 * spin)
	var after := clock - windup
	var gone := 0.0 if _gone < 0.0 else clampf((clock - _gone) / LEAVE, 0.0, 1.0)
	var at := (who as Node3D).global_position + Vector3.UP * SkyLock.GUNS_UP
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		# Leaning in across each other, then twice round outward and up.
		var turn := lerpf(side * 0.5, -side * CROSS, smoothstep(0.1, 0.36, t))
		turn = lerpf(turn, side * LEAN, spin) + side * TAU * 2.0 * spin
		turn += side * gone * gone * 5.0
		var spread := lerpf(1.7, 0.62, cross)
		var kick := _kick(after, side)
		var dir := _frame.x * sin(turn) + _frame.y * cos(turn)
		# Their grips point outward, their backs to each other.
		var y := _frame.z.cross(dir) * side
		var z := dir.cross(y)
		var size := maxf(SIZE * come * (1.0 - gone * gone) * (1.0 + 0.12 * sin(clampf((t - 0.86) / 0.14, 0.0, 1.0) * PI)), 0.001)
		var spot := at + _frame.x * side * spread + _frame.y * (0.35 + 0.35 * spin) - dir * kick * 0.34 + _frame.z * side * 0.12 * cross
		_many.set_instance_transform(k, Transform3D(Basis(dir * size, y * size, z * size), spot))
		_many.set_instance_custom_data(k, Color(0, 0, 0, 0))
	_mat.set_shader_parameter("now", clock)


## The kick of a gun after each rocket it sends (0..1).
func _kick(after: float, side: float) -> float:
	var since := after - SkyLock.FIRE_FROM - (0.0 if side < 0.0 else SkyLock.FIRE_STEP * 0.5)
	if since < 0.0 or since > SkyLock.FIRE_STEP * float(SkyLock.FIRE_PAIRS) + 0.3:
		return 0.0
	var last := minf(since, SkyLock.FIRE_STEP * float(SkyLock.FIRE_PAIRS - 1))
	return exp(-(since - floorf(last / SkyLock.FIRE_STEP) * SkyLock.FIRE_STEP) * 16.0)
