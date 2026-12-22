extends Node3D

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/mechanic_art/mech_fx.gd")
const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")
const ID := "iron_titan_judgment"
const REACH := 12.0
const MAX_FOES := 10
const SLAM_AT := 0.75
const WAVE_AT := SLAM_AT + 0.45
const STUN := 2.5
const SLAM := 0.4
const WAVE := 0.6
const SHRED := [0.25, 8.0]
const BURN := [0.4, 6.0]
const MAX_AI_SHOWN := 2

const LEAD := SLAM_AT + 0.35

const TITAN_SIZE := 1.25
const SHOULDER := Vector3(1.45, 4.2, 0.0)

const ARM_REACH := 4.2

const WARM := Color(1.0, 0.9, 0.78)
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")}
const FIRE := {"c_core": Color("fff0b0"), "c_mid": Color("ff7a1a"), "c_edge": Color("8a1a0a")}
const SPARK := {"c_core": Color("fff6d0"), "c_mid": Color("ffc23a"), "c_edge": Color("a0501a")}
const ELEC := {"c_core": Color("f0fbff"), "c_mid": Color("4ac8ff"), "c_edge": Color("1a4aa8")}
const TITAN_LOOK := {"glow": Color("ffd890"), "rim": 0.8, "shadow": Color("2a2a3a"), "tint": Color("ffffff"), "ember": Color("ffb050")}

var caster: Node3D
var skill: Dictionary = {}

var by_hero := false
var own := false
var shown := true
var total_mult := 0.0
var clock := 0.0
var slammed := false
var finished := false
var gone := false

var marked: Array[int] = []
var dealt := {}

var _field: Node
var _zone: StringName
var _foes: Array[Node3D] = []
var _tint: WeakRef

var _mid := Vector3.ZERO


static func lead(_skill: Dictionary) -> float:
	return LEAD


static func warm() -> void:
	for kind in ["titan", "titan_arm", "hammer", "plate", "gear", "nut"]:
		Meshes.get_mesh(kind)


func begin_hero(hero: Hero, data: Dictionary, aim: Vector3, target: Mob) -> void:
	_begin(hero, data, aim, target, true, Kit.hero_total(hero, data))


func begin_ally(ally: Companion, data: Dictionary, aim: Vector3, target: Mob) -> void:
	_begin(ally, data, aim, target, true, Kit.ally_total(ally, data))


func begin_rival(rival: Rival, data: Dictionary, aim: Vector3, target: Node3D) -> void:
	_begin(rival, data, aim, target, false, Kit.rival_total(rival, data))


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	caster = who
	skill = data
	by_hero = hero_side
	own = Kit.own(who)
	total_mult = mult
	_field = get_parent()
	_zone = Game.current_zone
	shown = own or (VfxBudget.quality() > 0 and get_tree().get_nodes_in_group("titan_ai_shown").size() < MAX_AI_SHOWN)
	if shown and not own:
		add_to_group("titan_ai_shown")
	_foes = pick_foes(who, hero_side, target, aim)
	for foe in _foes:
		marked.append(foe.get_instance_id())
	_mid = slam_spot(who, _foes)
	if by_hero and not _foes.is_empty():
		Kit.face(who, Kit.flat(_foes[0].global_position - who.global_position))
	if shown:
		Kit.with_room(own, _draw_titan)
	Kit.sound(own, who.global_position, SkillSound.star_beat(0), -4.0)
	if own:
		BattleVfx.floating_text(_field, who.global_position + Vector3.UP * 3.2, String(data.get("name", "")), FIRE.c_mid, 1.0)


static func pick_foes(who: Node3D, hero_side: bool, target: Node3D, aim: Vector3) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var from := Kit.flat(who.global_position)
	if Kit.valid(who, hero_side, target) and Kit.flat(target.global_position - from).length() <= REACH + Kit.body(target):
		out.append(target)
	var rest: Array = []
	for foe: Node3D in Kit.foes(who, hero_side):
		if foe in out:
			continue
		var d := Kit.flat(foe.global_position - from).length()
		if d <= REACH + Kit.body(foe):
			rest.append([d + 0.001 * Kit.flat(foe.global_position - aim).length(), foe])
	rest.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in rest:
		if out.size() >= MAX_FOES:
			break
		out.append(pair[1])
	return out


static func slam_spot(who: Node3D, foes: Array[Node3D]) -> Vector3:
	var from := Kit.flat(who.global_position)
	if foes.is_empty():
		return from + Kit.facing(who) * 3.0
	var sum := Vector3.ZERO
	for foe in foes:
		sum += Kit.flat(foe.global_position)
	var mid := sum / float(foes.size())
	var d := mid - from
	return from + d.limit_length(REACH * 0.5)


func _process(delta: float) -> void:
	if gone:
		return
	clock += delta
	if not Kit.caster_ok(caster, _field, _zone):
		_end()
		return
	if not slammed and clock >= SLAM_AT:
		slammed = true
		_slam()
	if not finished and clock >= WAVE_AT:
		finished = true
		_wave()
		_end()


func _exit_tree() -> void:
	gone = true


func live_foes() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for foe in _foes:
		if Kit.valid(caster, by_hero, foe):
			out.append(foe)
	return out


func _blow(foe: Node3D, share: float, fx: Dictionary) -> void:
	var key := foe.get_instance_id()
	dealt[key] = float(dealt.get(key, 0.0)) + share
	Kit.deal(caster, by_hero, foe, total_mult * share, FIRE.c_mid, Kit.strike(skill, fx))


func _slam() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_slam(live))
	for foe in live:
		_blow(foe, SLAM, {"stun": STUN})
	Kit.sound(own, _mid, SkillSound.star_beat(1), -2.0)


func _wave() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_wave(live))
	for foe in live:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, WAVE, {"shred": SHRED, "burn": BURN})
	Kit.sound(own, _mid, SkillSound.star_beat(1), -4.0)


func _end() -> void:
	if not finished and _tint and is_instance_valid(_tint.get_ref()):
		(_tint.get_ref() as Node).queue_free()
	remove_from_group("titan_ai_shown")
	gone = true
	queue_free()


static func frame(who: Node3D, mid: Vector3) -> Array:
	var camera := who.get_viewport().get_camera_3d() if who.is_inside_tree() else null
	var cam := Kit.flat((camera.global_position if camera else mid + Vector3(0, 6, 10)) - mid)
	cam = cam.normalized() if cam.length() > 0.1 else Vector3(0, 0, 1)
	var yaw := atan2(cam.x, cam.z)
	var basis := Basis(Vector3.UP, yaw)
	var stand := mid - basis.x * (SHOULDER.x * TITAN_SIZE) - basis.z * ahead()
	return [stand, yaw]


static func landing() -> float:
	return acos(clampf((0.85 - SHOULDER.y) / ARM_REACH, -1.0, 1.0))


static func ahead() -> float:
	return ARM_REACH * TITAN_SIZE * sin(landing())


static func arm_swing(at: float, from: float) -> Array:
	var down := landing()
	return [0.0, 0.2, from, -0.55, at - 0.14, -0.7, at, down + 0.05, at + 0.06, down]


func _draw_titan() -> void:
	if not is_instance_valid(_field) or not is_instance_valid(caster):
		return
	_warm_tint()
	var f := frame(caster, _mid)
	var stand: Vector3 = f[0]
	var yaw: float = f[1]
	var s := TITAN_SIZE
	var life := WAVE_AT + 0.9
	var g := K.open(_field as Node3D, _mid, life + 0.3, "TitanForge", _mid)
	if g:
		g.rotation = Vector3.ZERO
		MechanicSkillArt._seal(g, Vector3.ZERO, REACH * 0.85, FIRE, MechanicSkillArt.BRASS_LOOK, 0.0, life, 0.35, 0.5)
		for k in (2 if K.lean() else 3):
			g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 5, "p1": 40.0, "gain": 0.8}), Vector3.UP * (0.08 + 0.005 * k), Vector3.ONE * REACH, K.FLAT, 0.1 * float(k), SLAM_AT * 0.7,
				{"to": Vector3.ONE * 0.15, "fin": 0.1, "fout": 0.1})
	var t := K.open(_field as Node3D, stand, life, "TitanBody", stand)
	if not t:
		return
	t.rotation = Vector3.ZERO
	var basis := Basis(Vector3.UP, yaw)
	t.add(Meshes.get_mesh("titan"), K.SOLID, TITAN_LOOK, Vector3.DOWN * 1.2, Vector3.ONE * s, Vector3(0, yaw, 0), 0.0, life,
		{"grow": 0.28, "from": 0.5, "travel": Vector3.UP * 1.2, "tw": Vector2(0.0, 0.32), "ease": 2, "fin": 0.08, "fout": 0.45})
	var shoulder := basis * (SHOULDER * s)
	var swing := arm_swing(SLAM_AT, 0.3)
	t.add(Meshes.get_mesh("titan_arm"), K.SOLID, TITAN_LOOK, shoulder + Vector3.DOWN * 1.2, Vector3.ONE * s, Vector3(0, yaw, 0), 0.0, life,
		{"grow": 0.28, "from": 0.5, "travel": Vector3.UP * 1.2, "tw": Vector2(0.0, 0.32), "ease": 2, "fin": 0.08, "fout": 0.45, "rot_curve": swing})
	t.add(K.mesh("quad"), K.GLOW, FIRE.merged({"mode": 0, "billboard": true, "p1": 1.2, "gain": 0.9}), basis * (Vector3(0, 3.55, 0.95) * s), Vector3.ONE * 1.6 * s, Vector3.ZERO, 0.2, life - 0.4,
		{"fin": 0.15, "fout": 0.4})
	var cam := t.toward_camera()
	t.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 14.0, "p2": 0.45, "gain": 0.45}), Vector3.UP * 4.0 * s - cam * 1.4, Vector3.ONE * 7.0 * s, Vector3.ZERO, 0.15, life - 0.3,
		{"grow": 0.4, "from": 0.2, "yaw_cam": true, "fin": 0.15, "fout": 0.45, "priority": -1})
	var fx := Fx.new(t)
	for k in 4:
		var joint := basis * (Vector3([-1.2, 1.3, -0.6, 0.6][k], [3.8, 4.4, 1.4, 1.4][k], 0.5) * s)
		fx.flash(joint, 0.9, ELEC if k % 2 == 0 else SPARK, 0.08 + 0.09 * float(k), 0.16)
		fx.sparks(joint, 5, SPARK, 0.08 + 0.09 * float(k), 4.5, 0.4, 0.13, Vector3.UP, 1.0)
	fx.steam(basis * (Vector3(0, 5.6, -0.8) * s), 6, 0.15, 1.3, 1.1, 2.2, 0.8)
	fx.flush()
	MechanicSkillArt._light(t, Vector3.UP * 3.5 * s, MechanicSkillArt.LAMP_FIRE, 2.2, 10.0, 0.0, SLAM_AT)


func _draw_slam(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.2, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.55, 0.1)
	var g := K.open(_field as Node3D, _mid, 2.4, "TitanSlam", _mid)
	if g:
		g.rotation = Vector3.ZERO
		var fx := Fx.new(g)
		MechanicSkillArt._crater(fx, Vector3.ZERO, 4.0, GOLD, 0.0)
		fx.ring(Vector3.UP * 0.1, REACH * 1.05, GOLD, 0.02, 0.6, Vector3.UP, 0.7)
		fx.flash(Vector3.UP * 1.0, 4.0, GOLD, 0.0, 0.32)
		fx.sparks(Vector3.UP * 0.8, fx.n_of(24), SPARK, 0.0, 11.0, 0.65, 0.2, Vector3.UP, 1.0)
		fx.debris(Vector3.UP * 0.8, 5 if K.lean() else 8, MechanicSkillArt.BRASS_LOOK, 0.0, 5.0, 0.32, 0.8)
		fx.flush()
		MechanicSkillArt._light(g, Vector3.UP * 1.2, MechanicSkillArt.LAMP_GOLD, 3.0, REACH + 4.0, 0.0, 0.5)
	for i in live.size():
		var foe := live[i]
		var root := K.open(_field as Node3D, Kit.flat(foe.global_position), 1.6, "TitanStun", foe.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		var h := Kit.hit_point(foe).y - foe.global_position.y
		var fx := Fx.new(root)
		fx.flash(Vector3.UP * h, 1.2, SPARK, 0.0, 0.25)
		fx.dazed(Vector3.UP * (h + 1.0), SPARK, 0.05)
		fx.flush()


func _draw_wave(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	_lift_tint()
	var g := K.open(_field as Node3D, _mid, 2.6, "TitanWave", _mid)
	if g:
		g.rotation = Vector3.ZERO
		var fx := Fx.new(g)
		MechanicSkillArt.grooves(fx, Vector3.ZERO, [6, 8, 10][K.quality()], REACH * 0.9, 0.0, 1.8)
		fx.ring(Vector3.UP * 0.1, REACH, FIRE, 0.0, 0.8, Vector3.UP, 0.75)
		fx.steam(Vector3.ZERO, 8, 0.5, 1.4, 1.2, 1.2, REACH * 0.6)
		fx.flush()
		g.add(K.mesh("quad"), K.GLOW, FIRE.merged({"mode": 1, "p1": 1.2, "p2": 1.0, "gain": 0.6}), Vector3.UP * 0.12, Vector3.ONE * REACH * 0.3, K.FLAT, 0.0, 0.8,
			{"fin": 0.01, "to": Vector3.ONE * 4.0, "fout": 0.3})
	for i in live.size():
		var foe := live[i]
		var root := K.open(_field as Node3D, Kit.flat(foe.global_position), 1.8, "TitanBurn", foe.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		var h := Kit.hit_point(foe).y - foe.global_position.y
		var fx := Fx.new(root)
		fx.fireball(Vector3.UP * h * 0.6, 1.0 + Kit.body(foe), 0.02 * float(i % 4), 0.0, 3)
		if i < 4 or not K.lean():
			fx.debris(Vector3.UP * h, 2, MechanicSkillArt.STEEL_LOOK, 0.02, 1.6, 0.2, 0.4)
		fx.flush()


func _warm_tint() -> void:
	if not own or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "TitanTint"
	layer.layer = 5
	var tint := ColorRect.new()
	tint.name = "Tint"
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tint.material = mul
	tint.color = Color.WHITE
	layer.add_child(tint)
	_field.add_child(layer)
	_tint = weakref(layer)
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", WARM, SLAM_AT).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(WAVE_AT + 0.6)
	tw.tween_callback(layer.queue_free)


func _lift_tint() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if not is_instance_valid(layer):
		return
	var tint := layer.get_node_or_null("Tint") as ColorRect
	if tint == null:
		return
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", Color.WHITE, 0.45)
	tw.tween_callback(layer.queue_free)
