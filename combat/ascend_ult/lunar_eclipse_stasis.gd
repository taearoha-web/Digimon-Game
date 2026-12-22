extends Node3D

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/lunar_art/moon_fx.gd")
const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")
const ID := "lunar_eclipse_stasis"
const REACH := 12.0
const MAX_FOES := 10
const ECLIPSE_AT := 0.35
const STUN := 2.5
const BURST_AT := ECLIPSE_AT + STUN
const SHADOW := 0.15
const BURST := 0.85
const SHRED := [0.25, 8.0]
const MAX_AI_SHOWN := 2

const LEAD := ECLIPSE_AT + 0.65

const ECLIPSE_SIZE := 2.0
const ECLIPSE_UP := 5.0
const ECLIPSE_BACK := 5.0

const WARM := Color(1.0, 0.93, 0.8)
const TINT := Color(0.74, 0.83, 0.94)
const VIOLET := {"c_core": Color("f4f0ff"), "c_mid": Color("9a7aff"), "c_edge": Color("2a1470")}
const SILVER := {"c_core": Color("ffffff"), "c_mid": Color("c8dcff"), "c_edge": Color("3a5ab8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")}
const UMBRA := {"c_core": Color("1a1240"), "c_mid": Color("100a2c"), "c_edge": Color("06041a")}

const CLOCK_GOLD := {"c_core": Color("ffe7a0"), "c_mid": Color("ffbe30"), "c_edge": Color("a05a12")}
const FROST := {"c_core": Color("ffffff"), "c_mid": Color("bfe9ff"), "c_edge": Color("3f86c8")}
const FROST_VEIL := {"c_core": Color("f2fbff"), "c_mid": Color("d6ecfa"), "c_edge": Color("a9cbe6")}
const CLOCK_FACE := {"c_core": Color("1c3358"), "c_mid": Color("122444"), "c_edge": Color("08142c")}
const SHARD := {"glow": Color("dff4ff"), "rim": 1.4, "shadow": Color("6a9ccc"), "tint": Color("eaf8ff"), "ember": Color("ffffff")}
const BRIGHT_MOON := {"glow": Color("e8f0ff"), "rim": 0.9, "shadow": Color("8a9ad8"), "tint": Color("ffffff"), "ember": Color("f4f8ff")}
const DARK_MOON := {"glow": Color("c08aff"), "rim": 2.2, "shadow": Color("030208"), "tint": Color("140e28"), "ember": Color("1e1638")}

var caster: Node3D
var skill: Dictionary = {}

var by_hero := false
var own := false
var shown := true
var total_mult := 0.0
var clock := 0.0
var eclipsed := false
var finished := false
var gone := false

var marked: Array[int] = []
var dealt := {}

var _field: Node
var _zone: StringName
var _foes: Array[Node3D] = []
var _side := LunarPhase.BOTH
var _tint: WeakRef
var _sky_at := Vector3.ZERO
var _sky_basis := Basis.IDENTITY
var _sky_r := ECLIPSE_SIZE


static func lead(_skill: Dictionary) -> float:
	return LEAD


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
	_side = int(data.get("moon_side", LunarPhase.shown(who)))
	shown = own or (VfxBudget.quality() > 0 and get_tree().get_nodes_in_group("eclipse_ai_shown").size() < MAX_AI_SHOWN)
	if shown and not own:
		add_to_group("eclipse_ai_shown")
	_foes = pick_foes(who, hero_side, target, aim)
	for foe in _foes:
		marked.append(foe.get_instance_id())
	if by_hero and not _foes.is_empty():
		Kit.face(who, Kit.flat(_foes[0].global_position - who.global_position))
	if shown:
		Kit.with_room(own, _draw_sky)
	Kit.sound(own, who.global_position, SkillSound.star_beat(0), -4.0)
	if own:
		BattleVfx.floating_text(_field, who.global_position + Vector3.UP * 3.2, String(data.get("name", "")), VIOLET.c_mid, 1.0)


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


func _process(delta: float) -> void:
	if gone:
		return
	clock += delta
	if not Kit.caster_ok(caster, _field, _zone):
		_end()
		return
	if not eclipsed and clock >= ECLIPSE_AT:
		eclipsed = true
		_eclipse()
	if not finished and clock >= BURST_AT:
		finished = true
		_burst()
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
	Kit.deal(caster, by_hero, foe, total_mult * share, VIOLET.c_mid, Kit.strike(skill, fx))


func _eclipse() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_shadow(live))
	for foe in live:
		_blow(foe, SHADOW, {"stun": STUN})
	Kit.sound(own, caster.global_position, SkillSound.star_beat(1), -5.0)


func _burst() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_burst(live))
	for foe in live:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, BURST, {"shred": SHRED})
	Kit.sound(own, caster.global_position, SkillSound.star_beat(1), -2.0)


func _end() -> void:
	if not finished and _tint and is_instance_valid(_tint.get_ref()):
		(_tint.get_ref() as Node).queue_free()
	remove_from_group("eclipse_ai_shown")
	gone = true
	queue_free()


static func eclipse_frame(who: Node3D, hero_view: bool) -> Array:
	var at := Kit.flat(who.global_position) + Vector3.UP * ECLIPSE_UP
	var r := ECLIPSE_SIZE
	var camera := who.get_viewport().get_camera_3d() if who.is_inside_tree() else null
	if camera and hero_view:
		var cb := camera.global_basis
		var depth := camera.global_position.distance_to(who.global_position + Vector3.UP) + ECLIPSE_BACK
		var half := deg_to_rad(camera.fov * 0.5)
		r = clampf(depth * tan(half * 0.3), 1.3, 3.6)
		at = camera.global_position - cb.z * depth + cb.y * depth * tan(half * 0.58)
	var target := camera.global_position if camera else at + Vector3(0, 6, 10)
	var z := (at - target).normalized()
	var x := Vector3.UP.cross(z).normalized() if absf(z.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	return [at, Basis(x, z.cross(x).normalized(), z), r]


func _sky_root(seconds: float, label: String) -> K:
	var root := K.open(_field as Node3D, _sky_at, seconds, label, _sky_at)
	if root:
		root.global_basis = _sky_basis
	return root

const HANDS_FROM := TAU
const HANDS_STOP := TAU * 3.0 - PI / 3.0


func _draw_sky() -> void:
	if not is_instance_valid(_field):
		return
	var frame := eclipse_frame(caster, own)
	_sky_at = frame[0]
	_sky_basis = frame[1]
	_sky_r = frame[2]
	var life := BURST_AT + 0.1
	var s := _sky_r
	var winding := {"p1": [0.0, HANDS_FROM, ECLIPSE_AT, HANDS_STOP]}
	var cracking := {"p2": [0.0, 0.0, 0.3, 0.05, STUN, 1.0]}
	var c := _sky_root(life + 0.5, "EclipseSky")
	if c:
		var hold := {"grow": 0.12, "from": 0.9, "fin": 0.03, "fout": 0.08}
		c.add(K.mesh("quad"), K.VEIL, CLOCK_FACE.merged({"mode": 0, "p1": 0.35, "gain": 0.7}), Vector3(0, 0, 0.1), Vector3.ONE * s * 1.75, Vector3.ZERO, 0.0, life, hold.merged({"priority": -2}))
		c.add(Meshes.get_mesh("moon"), K.SOLID, BRIGHT_MOON, Vector3.ZERO, Vector3.ONE * s * 0.26, Vector3(PI * 0.5, 0, 0), 0.0, life, hold)
		c.add(K.mesh("quad"), K.GLOW, CLOCK_GOLD.merged({"mode": 18, "p1": HANDS_FROM, "gain": 1.15}), Vector3(0, 0, -s * 0.3), Vector3.ONE * s * 1.45, Vector3.ZERO, 0.0, ECLIPSE_AT + 0.12,
			{"fin": 0.03, "fout": 0.12, "curves": winding})
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 18, "p1": HANDS_STOP, "gain": 1.2, "seed": 3.0}), Vector3(0, 0, -s * 0.31), Vector3.ONE * s * 1.45, Vector3.ZERO, ECLIPSE_AT, life - ECLIPSE_AT,
			{"fin": 0.05, "fout": 0.05, "curves": cracking})
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 0.6, "gain": 1.0}), Vector3(0, 0, -s * 0.32), Vector3.ONE * s * 2.4, Vector3.ZERO, ECLIPSE_AT, 0.5, {"fin": 0.01})
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 0, "p1": 2.2, "gain": 0.35}), Vector3(0, 0, 0.05), Vector3.ONE * s * 2.1, Vector3.ZERO, ECLIPSE_AT, life - ECLIPSE_AT,
			{"fin": 0.1, "fout": 0.1, "priority": -1})
	_eclipse_tint()
	var g := K.open(_field as Node3D, Kit.flat(caster.global_position), life + 0.4, "EclipseUmbra", caster.global_position)
	if g:
		g.rotation = Vector3.ZERO
		g.add(K.mesh("quad"), K.GLOW, CLOCK_GOLD.merged({"mode": 18, "p1": HANDS_FROM, "gain": 0.95}), Vector3.UP * 0.07, Vector3.ONE * REACH, K.FLAT, 0.0, ECLIPSE_AT + 0.12,
			{"grow": 0.25, "from": 0.3, "fin": 0.05, "fout": 0.12, "curves": winding})
		g.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 18, "p1": HANDS_STOP, "gain": 1.0, "seed": 5.0}), Vector3.UP * 0.075, Vector3.ONE * REACH, K.FLAT, ECLIPSE_AT, life - ECLIPSE_AT,
			{"fin": 0.05, "fout": 0.15, "curves": cracking})
		g.add(K.mesh("quad"), K.VEIL, FROST_VEIL.merged({"mode": 0, "p1": 0.4, "gain": 0.3}), Vector3.UP * 0.04, Vector3.ONE * REACH * 1.02, K.FLAT, ECLIPSE_AT, life - ECLIPSE_AT,
			{"grow": 0.22, "from": 0.15, "fin": 0.05, "fout": 0.15, "priority": -2})
		g.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 0.7, "gain": 0.9}), Vector3.UP * 0.1, Vector3.ONE * REACH * 1.1, K.FLAT, ECLIPSE_AT, 0.55, {"fin": 0.01})
		_still_motes(g, REACH * 0.9, 10 if K.lean() else 22, 3.2, ECLIPSE_AT, life - ECLIPSE_AT, 0.0)


static func _still_motes(root: K, radius: float, n: int, height: float, start: float, seconds: float, salt: float) -> void:
	var xforms := []
	var customs := []
	for k in n:
		var r := K.rand(float(k) * 1.37 + salt)
		var spot := K.scatter(k, n, radius, salt + 0.7) + Vector3.UP * (0.4 + height * K.rand(float(k) * 4.1 + salt))
		xforms.append(K.card(spot, 0.16 + 0.16 * r))
		customs.append(Color(0.08 * r, r, 0, 0))
	root.swarm(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 10, "billboard": true, "gain": 1.3}), xforms, customs, start, seconds, {"fin": 0.06, "fout": 0.12})


func _eclipse_tint() -> void:
	if not own or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "EclipseTint"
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
	var flash := ColorRect.new()
	flash.name = "Flash"
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = add
	flash.color = Color.BLACK
	layer.add_child(flash)
	_field.add_child(layer)
	_tint = weakref(layer)
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", WARM, ECLIPSE_AT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(tint, "color", TINT, 0.06)
	tw.tween_interval(BURST_AT + 0.4)
	tw.tween_callback(layer.queue_free)
	var fw := layer.create_tween()
	fw.tween_interval(ECLIPSE_AT)
	fw.tween_property(flash, "color", Color(0.22, 0.3, 0.38), 0.04)
	fw.tween_property(flash, "color", Color.BLACK, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _lift_tint() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if not is_instance_valid(layer):
		return
	var tint := layer.get_node_or_null("Tint") as ColorRect
	var flash := layer.get_node_or_null("Flash") as ColorRect
	if tint == null or flash == null:
		return
	var tw := layer.create_tween()
	flash.color = Color(0.36, 0.38, 0.42)
	tw.tween_property(flash, "color", Color.BLACK, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(tint, "color", Color.WHITE, 0.35)
	tw.tween_callback(layer.queue_free)


func _draw_shadow(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	var life := STUN + 0.15
	for i in live.size():
		var foe := live[i]
		var r := 1.3 + Kit.body(foe) * 1.4
		var root := K.open(_field as Node3D, Kit.flat(foe.global_position), life + 0.1, "EclipseShadow", foe.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		var h := Kit.hit_point(foe).y - foe.global_position.y
		var stop := HANDS_STOP + float(i) * 1.3
		root.add(K.mesh("quad"), K.VEIL, FROST_VEIL.merged({"mode": 0, "p1": 0.6, "gain": 0.45}), Vector3.UP * 0.05, Vector3.ONE * r * 0.75, K.FLAT, 0.0, life,
			{"grow": 0.15, "from": 0.2, "fin": 0.05, "fout": 0.1, "priority": -1})
		root.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 18, "p1": stop, "gain": 1.1, "seed": float(i)}), Vector3.UP * 0.09, Vector3.ONE * r * 0.7, K.FLAT, 0.0, life,
			{"grow": 0.12, "from": 1.6, "fin": 0.04, "fout": 0.1, "curves": {"p2": [0.0, 0.0, 0.3, 0.05, STUN, 1.0]}})
		if K.lean() and i > 2:
			continue
		root.add(K.mesh("sphere"), K.GLOW, FROST.merged({"mode": 15, "p1": 2.0, "gain": 0.3}), Vector3.UP * h * 0.8, Vector3(r * 0.55, h * 0.9 + 0.5, r * 0.55), Vector3.ZERO, 0.0, life,
			{"grow": 0.1, "from": 1.5, "fin": 0.03, "fout": 0.08, "priority": -1})
		_still_motes(root, r * 0.6, 4 if K.lean() else 7, h + 1.2, 0.0, life, float(i) * 3.3)


func _draw_burst(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	_lift_tint()
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.4, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.5, 0.08)
	var p := LunarSkillArt.pal(_side)
	var c := _sky_root(1.4, "EclipseBreak")
	if c:
		var s := _sky_r
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 10, "gain": 1.3, "life": 0.6}), Vector3(0, 0, -s * 0.35), Vector3.ONE * s * 1.6, Vector3.ZERO, 0.0, 0.6, {"fin": 0.01, "fout": 0.4})
		c.add(Meshes.get_mesh("moon"), K.SOLID, BRIGHT_MOON, Vector3.ZERO, Vector3.ONE * s * 0.26, Vector3(PI * 0.5, 0, 0), 0.0, 0.55, {"fin": 0.01, "fout": 0.4, "to": Vector3.ONE * 1.4})
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 1.0, "gain": 0.9}), Vector3(0, 0, -s * 0.3), Vector3.ONE * s * 2.6, Vector3.ZERO, 0.0, 0.7, {"fin": 0.01})
		var pieces := 8 if K.lean() else 14
		for k in pieces:
			var a := TAU * float(k) / float(pieces) + 0.2 * K.rand(float(k))
			var out := Vector3(sin(a), cos(a), 0) * s * (0.5 + 0.4 * K.rand(float(k) * 2.3))
			c.add(K.mesh("shard"), K.SOLID, SHARD, out, Vector3.ONE * s * (0.1 + 0.06 * K.rand(float(k) * 5.1)), Vector3(0, 0, a), 0.0, 0.9,
				{"travel": out * 1.6 + Vector3(0, -s * 0.5, 0), "ease": 2, "spin": Vector3(3.0, 0, 4.0 * (1.0 if k % 2 == 0 else -1.0)), "fin": 0.01, "fout": 0.3})
	var g := K.open(_field as Node3D, Kit.flat(caster.global_position), 2.2, "EclipseBurst", caster.global_position)
	if g:
		g.rotation = Vector3.ZERO
		g.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 0.8, "gain": 0.7}), Vector3.UP * 0.1, Vector3.ONE * REACH * 1.15, K.FLAT, 0.0, 0.9, {"fin": 0.01})
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.9, "gain": 0.7, "prism": 0.5}), Vector3.UP * 0.11, Vector3.ONE * REACH * 0.7, K.FLAT, 0.08, 0.8, {"fin": 0.01})
		var fx := Fx.new(g)
		var n := fx.n_of(16, 8)
		for k in n:
			var a := TAU * float(k) / float(n)
			var rim := Vector3(sin(a), 0, cos(a)) * REACH * 0.98
			fx.tracer(rim, rim + Vector3.UP * 3.2 + rim.normalized() * 0.6, 0.3, FROST if k % 2 == 0 else GOLD, 0.02 * float(k % 4), 0.08, 0.3, 1.0)
		fx.flush()
		LunarSkillArt._light(g, Vector3.UP * 2.5, p.lamp, 2.2, REACH + 4.0, 0.0, 0.7)
	for i in live.size():
		var foe := live[i]
		var r := 1.3 + Kit.body(foe) * 1.4
		var root := K.open(_field as Node3D, Kit.flat(foe.global_position), 1.8, "EclipseRim", foe.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		var h := Kit.hit_point(foe).y - foe.global_position.y
		var fx := Fx.new(root)
		var rays := 10 if not K.lean() else 6
		for k in rays:
			var a := TAU * float(k) / float(rays) + float(i)
			var rim := Vector3(sin(a), 0, cos(a)) * r * 0.5
			fx.tracer(rim + Vector3.UP * 0.05, rim * 1.5 + Vector3.UP * (2.4 + h), 0.26, FROST if k % 2 == 0 else GOLD, 0.01 * float(k % 3), 0.06, 0.28, 1.2)
		fx.flash(Vector3.UP * h, 1.6, FROST, 0.0, 0.3)
		fx.ring(Vector3.UP * 0.08, r * 1.3, FROST, 0.0, 0.5)
		fx.sparks(Vector3.UP * h, 12, FROST, 0.02, 7.0, 0.55, 0.18, Vector3.UP, 1.0)
		fx.flush()
		if i < 4 or not K.lean():
			for k in 6:
				var a := TAU * float(k) / 6.0 + float(i)
				var at := Vector3(sin(a) * r * 0.4, h * 0.4 + 0.5 * K.rand(float(k + i)), cos(a) * r * 0.4)
				root.add(K.mesh("shard"), K.SOLID, SHARD, at, Vector3.ONE * (0.16 + 0.08 * K.rand(float(k) * 3.7)), Vector3(0, a, 0.6), 0.0, 0.8,
					{"travel": Vector3(sin(a), 0.5, cos(a)) * r * 0.9 + Vector3.DOWN * h * 0.3, "ease": 2, "spin": Vector3(5.0, 2.0, 0), "fin": 0.01, "fout": 0.3})
