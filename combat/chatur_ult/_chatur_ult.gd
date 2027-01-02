extends Node3D
## The skill of the full Chatur set. A class with an entry in ChaturSkillData.BEATS has a
## shape of its own: it draws everything itself in stage_open / stage_beat and may choose whom
## each blow strikes (struck); the others share the seal, its four pillars and three waves.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const MAX_AI_SHOWN := 2
const GROUP := "chatur_ai_shown"
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd45a"), "c_edge": Color("8a5a1a")}
const WHITE := {"c_core": Color("ffffff"), "c_mid": Color("fff6dc"), "c_edge": Color("c8b48a")}

const PILLAR_OUT := 0.82
const PILLAR_TALL := 10.0

var caster: Node3D
var skill: Dictionary = {}
var cls: StringName = &""

var by_hero := false
var own := false
## Another real player's (ChaturGhost): a picture only, their own game deals the blows.
var cosmetic := false
var shown := true
var total_mult := 0.0
var clock := 0.0
var waves_done := 0
var finished := false
var gone := false

var marked: Array[int] = []
var dealt := {}

var mid := Vector3.ZERO
var cam_dir := Vector3(0, 0, 1)

var c_main := Color.WHITE
var c_core := Color.WHITE
var c_shade := Color.BLACK
var MAIN := {}
var CORE := {}
var SHADE := {}

var _field: Node
var _zone: StringName
var _foes: Array[Node3D] = []
var _tint: WeakRef
var _beats: Array = []


static func lead(_skill: Dictionary) -> float:
	return ChaturSkillData.LEAD


static func warm(_slicer: SceneTree = null) -> void:
	pass


func begin_hero(hero: Hero, data: Dictionary, aim: Vector3, target: Mob) -> void:
	_begin(hero, data, aim, target, true, Kit.hero_total(hero, data))


func begin_ally(ally: Companion, data: Dictionary, aim: Vector3, target: Mob) -> void:
	_begin(ally, data, aim, target, true, Kit.ally_total(ally, data))


func begin_rival(rival: Rival, data: Dictionary, aim: Vector3, target: Node3D) -> void:
	_begin(rival, data, aim, target, false, Kit.rival_total(rival, data))


## Another real player's, seen here only (ChaturGhost).
func begin_ghost(body: RemotePlayer, data: Dictionary, aim: Vector3, target: Node3D) -> void:
	cosmetic = true
	_begin(body, data, aim, target, false, 0.0)


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	caster = who
	skill = data
	cls = ChaturSkillData.class_of(String(data.get("id", "")))
	_beats = ChaturSkillData.beats(cls)
	by_hero = hero_side
	own = Kit.own(who)
	total_mult = mult
	_field = get_parent()
	_zone = Game.current_zone
	_palette(String(data.get("id", "")))
	shown = own or cosmetic or (VfxBudget.quality() > 0 and get_tree().get_nodes_in_group(GROUP).size() < MAX_AI_SHOWN)
	if shown and not own and not cosmetic:
		add_to_group(GROUP)
	_foes = pick_foes(who, hero_side, target, aim, ChaturSkillData.max_foes(cls))
	for foe in _foes:
		marked.append(foe.get_instance_id())
	mid = Kit.flat(who.global_position)
	cam_dir = _toward_camera(who, mid)
	if by_hero and not _foes.is_empty():
		Kit.face(who, Kit.flat(_foes[0].global_position - who.global_position))
	if shown:
		Kit.with_room(own, stage_open if shaped() else _draw_open)
	Kit.sound(own, who.global_position, SkillSound.star_beat(0), -3.0)
	if own:
		BattleVfx.floating_text(_field, who.global_position + Vector3.UP * 3.4, String(data.get("name", "")), c_main.lightened(0.25), 1.1)


func _palette(id: String) -> void:
	var colors: Array = ChaturSkillData.COLORS.get(id, ["ffd45a", "fffbe6", "3a2a10"])
	c_main = Color(colors[0])
	c_core = Color(colors[1])
	c_shade = Color(colors[2])
	MAIN = {"c_core": c_core, "c_mid": c_main, "c_edge": c_shade.lerp(c_main, 0.35)}
	CORE = {"c_core": Color.WHITE, "c_mid": c_core, "c_edge": c_main}
	SHADE = {"c_core": c_main, "c_mid": c_shade.lerp(c_main, 0.3), "c_edge": c_shade}


static func pick_foes(who: Node3D, hero_side: bool, target: Node3D, aim: Vector3, most := ChaturSkillData.MAX_FOES) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var reach := ChaturSkillData.REACH
	var from := Kit.flat(who.global_position)
	if Kit.valid(who, hero_side, target) and Kit.flat(target.global_position - from).length() <= reach + Kit.body(target):
		out.append(target)
	var rest: Array = []
	for foe: Node3D in Kit.foes(who, hero_side):
		if foe in out:
			continue
		var d := Kit.flat(foe.global_position - from).length()
		if d <= reach + Kit.body(foe):
			rest.append([d + 0.001 * Kit.flat(foe.global_position - aim).length(), foe])
	rest.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in rest:
		if out.size() >= most:
			break
		out.append(pair[1])
	return out


static func _toward_camera(who: Node3D, at: Vector3) -> Vector3:
	var camera := who.get_viewport().get_camera_3d() if is_instance_valid(who) and who.is_inside_tree() else null
	var d := Kit.flat((camera.global_position if camera else at + Vector3(0, 16, 16)) - at)
	return d.normalized() if d.length() > 0.1 else Vector3(0, 0, 1)


func _process(delta: float) -> void:
	if gone:
		return
	clock += delta
	if not Kit.caster_ok(caster, _field, _zone):
		_end()
		return
	while waves_done < _beats.size() - 1 and clock >= float(_beats[waves_done][0]):
		_wave(waves_done)
		waves_done += 1
	if not finished and clock >= float(_beats.back()[0]):
		finished = true
		_finale()
	if finished and clock >= float(_beats.back()[0]) + linger():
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
	Kit.deal(caster, by_hero, foe, total_mult * share, c_main, Kit.strike(skill, fx))


func _fx(index: int) -> Dictionary:
	var fx: Array = ChaturSkillData.FX.get(cls, [{}, {}])
	return (fx[index] as Dictionary).duplicate(true)


func _wave(index: int) -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func():
			if shaped():
				stage_beat(index, live)
			else:
				_draw_wave(index, live)
				wave_art(index, live))
	for foe in struck(index, live):
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, float(_beats[index][1]), _fx(int(_beats[index][2])))
	Kit.sound(own, mid, SkillSound.star_beat(1), -5.0)


func _finale() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func():
			if shaped():
				stage_beat(_beats.size() - 1, live)
			else:
				_draw_finale(live)
				finale_art(live))
	var last: Array = _beats.back()
	for foe in struck(_beats.size() - 1, live):
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, float(last[1]), _fx(int(last[2])))
	Kit.sound(own, mid, SkillSound.star_beat(0), -1.0)
	Kit.sound(own, mid, SkillSound.star_beat(1), -3.0)


func _end() -> void:
	if not finished and _tint and is_instance_valid(_tint.get_ref()):
		(_tint.get_ref() as Node).queue_free()
	remove_from_group(GROUP)
	gone = true
	queue_free()


## Has this class a shape of its own (ChaturSkillData.BEATS)?
func shaped() -> bool:
	return ChaturSkillData.BEATS.has(cls)


## A shape of its own, drawn: at the release, and at each blow (index into its BEATS, the
## last one included). What they add lives on the field (root), not under this node.
func stage_open() -> void:
	pass


func stage_beat(_index: int, _live: Array[Node3D]) -> void:
	pass


## Whom blow [param _index] strikes, out of the foes still standing.
func struck(_index: int, live: Array[Node3D]) -> Array[Node3D]:
	return live


## Seconds this node stays after the last blow (a scene that moves by its _process).
func linger() -> float:
	return 0.0


func god_art(_g: GodRangedKit, _life: float) -> void:
	pass


func wave_art(_index: int, _live: Array[Node3D]) -> void:
	pass


func finale_art(_live: Array[Node3D]) -> void:
	pass


func root(at: Vector3, seconds: float, label: String) -> GodRangedKit:
	if not is_instance_valid(_field):
		return null
	var g := K.open(_field as Node3D, at, seconds, "Chatur%s_%s" % [label, String(skill.get("id", ""))], at)
	if g:
		g.rotation = Vector3.ZERO
	return g


func facing_root(at: Vector3, seconds: float, label: String) -> GodRangedKit:
	var g := root(at, seconds, label)
	if g:
		g.rotation.y = atan2(cam_dir.x, cam_dir.z)
	return g


static func foot(foe: Node3D) -> Vector3:
	return Kit.flat(foe.global_position)


static func height(foe: Node3D) -> float:
	return Kit.hit_point(foe).y - foe.global_position.y


func god_spot() -> Vector3:
	return mid - cam_dir * (ChaturSkillData.REACH * 0.62)


func god_fit(tall: float) -> float:
	return GodSkillArt.fit(_field, god_spot(), tall, 0.6) if is_instance_valid(_field) else 1.0


func quarters() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var side := Vector3.UP.cross(cam_dir).normalized()
	var r := ChaturSkillData.REACH * PILLAR_OUT
	for k in 4:
		var sx := -1.0 if k % 2 == 0 else 1.0
		var sz := -1.0 if k < 2 else 1.0
		out.append(mid + (side * sx + cam_dir * sz).normalized() * r)
	return out


func ground_band(g: GodRangedKit, a: Vector3, b: Vector3, width: float, params: Dictionary, start: float, seconds: float, lift := 0.07) -> void:
	var d := b - a
	d.y = 0.0
	var length := d.length()
	if length < 0.05:
		return
	var yaw := atan2(-d.x, -d.z)
	g.add(K.mesh("quad"), K.GLOW, params.merged({"mode": 16, "p1": 2.0}), (a + b) * 0.5 + Vector3.UP * lift, Vector3(width, length * 0.5, 1.0), Vector3(-PI / 2, yaw, 0.0), start, seconds,
		{"fin": 0.05, "fout": 0.3})


func _draw_open() -> void:
	if not is_instance_valid(_field) or not is_instance_valid(caster):
		return
	_shade_screen()
	var reach := ChaturSkillData.REACH
	var life := ChaturSkillData.FINALE_AT + 0.9
	var lean := K.lean()
	var d := root(mid, life + 0.2, "Domain")
	if d:
		d.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 1.6, "gain": 0.55}), Vector3.UP * 0.04, Vector3.ONE * reach * 1.08, K.FLAT, 0.0, life,
			{"grow": 0.35, "from": 0.15, "fin": 0.2, "fout": 0.5, "priority": -2})
		d.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 8.0, "p2": 0.22, "gain": 1.15}), Vector3.UP * 0.08, Vector3.ONE * reach, K.FLAT, 0.0, life,
			{"spin": Vector3(0, 0.12, 0), "fin": 0.05, "fout": 0.45})
		d.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 17, "p1": 16.0, "p2": 0.3, "gain": 1.1}), Vector3.UP * 0.1, Vector3.ONE * reach * 0.6, K.FLAT, 0.1, life - 0.1,
			{"spin": Vector3(0, -0.3, 0), "fin": 0.05, "fout": 0.45})
		if not lean:
			d.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 17, "p1": 6.0, "p2": 0.4, "gain": 0.9}), Vector3.UP * 0.12, Vector3.ONE * reach * 0.3, K.FLAT, 0.2, life - 0.2,
				{"spin": Vector3(0, 0.6, 0), "fin": 0.05, "fout": 0.45})
		d.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 5, "p1": 48.0, "gain": 1.0}), Vector3.UP * 0.09, Vector3.ONE * reach, K.FLAT, 0.0, life,
			{"fin": 0.1, "fout": 0.4})
		var q := quarters()
		for k in q.size():
			var at := q[k] - mid
			var start := 0.06 + 0.09 * float(k)
			var near := k >= 2
			var fit := GodSkillArt.fit(_field, q[k], PILLAR_TALL, 0.55) * (0.5 if near else 1.0)
			var wide := 0.55 if near else 0.95
			d.add(K.mesh("column"), K.GLOW, MAIN.merged({"mode": 3, "p1": 2.4, "p2": 0.6, "gain": 0.8 if near else 0.95}), at, Vector3(wide, PILLAR_TALL * fit, wide), Vector3.ZERO, start, life - start,
				{"fin": 0.04, "fout": 0.5})
			d.add(K.mesh("column"), K.GLOW, CORE.merged({"mode": 3, "p1": 3.2, "p2": 0.8, "gain": 0.8}), at, Vector3(wide * 0.42, PILLAR_TALL * fit, wide * 0.42), Vector3.ZERO, start + 0.03, life - start - 0.03,
				{"fin": 0.04, "fout": 0.5})
			d.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.4, "gain": 0.9}), at + Vector3.UP * 0.1, Vector3.ONE * 2.2, K.FLAT, start, 0.6,
				{"grow": 0.15, "from": 0.2, "fin": 0.02, "fout": 0.4})
			d.add(K.mesh("crystal"), K.SOLID, {"tint": Color("ffd45a"), "ember": c_core, "glow": c_main, "shadow": c_shade, "rim": 0.8}, at + Vector3.UP * (PILLAR_TALL * fit * 0.55), Vector3.ONE * (0.6 if near else 0.9),
				Vector3.ZERO, start + 0.12, life - start - 0.12, {"grow": 0.25, "from": 0.1, "spin": Vector3(0, 1.6, 0), "bob": 0.12, "fin": 0.05, "fout": 0.35})
			d.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.0}), at + Vector3.UP * (PILLAR_TALL * fit * 0.55), Vector3.ONE * (1.1 if near else 1.6), Vector3.ZERO, start + 0.12, life - start - 0.12,
				{"fin": 0.05, "fout": 0.35})
		var ring := [q[0], q[1], q[3], q[2]]
		for k in 4:
			ground_band(d, (ring[k] as Vector3) - mid, (ring[(k + 1) % 4] as Vector3) - mid, 0.34, GOLD.merged({"gain": 1.0}), 0.35 + 0.06 * float(k), life - 0.35 - 0.06 * float(k))
	var g := facing_root(god_spot(), life + 0.3, "God")
	if g:
		var fit := god_fit(11.0)
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 16.0, "p2": 0.42, "gain": 0.55}), Vector3(0, 6.0 * fit, -1.2), Vector3.ONE * 7.5 * fit, Vector3.ZERO, 0.15, life,
			{"grow": 0.4, "from": 0.2, "fin": 0.2, "fout": 0.5, "priority": -1, "spin": Vector3(0, 0, 0.15)})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 0.6, "gain": 0.7}), Vector3(0, 6.0 * fit, -1.1), Vector3.ONE * 6.0 * fit, Vector3.ZERO, 0.2, 0.9,
			{"fin": 0.02, "fout": 0.3, "priority": -1})
		god_art(g, life)


func _draw_wave(index: int, live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 1.2, "Wave%d" % index)
	if g:
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 0.8, "p2": 0.6, "gain": 0.9}), Vector3.UP * 0.15, Vector3.ONE * reach * 1.05, K.FLAT, 0.0, 0.7,
			{"fin": 0.01, "fout": 0.25})
	for i in live.size():
		if K.lean() and i >= 6:
			break
		var foe := live[i]
		var f := root(foot(foe), 0.8, "WaveHit%d" % index)
		if not f:
			continue
		f.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.2}), Vector3.UP * height(foe), Vector3.ONE * (1.8 + Kit.body(foe)), Vector3.ZERO, 0.0, 0.45,
			{"fin": 0.01, "fout": 0.25})


func _draw_finale(live: Array[Node3D]) -> void:
	_lift_screen()
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.6, "Heaven")
	if g:
		var fit := GodSkillArt.fit(_field, mid, 16.0, 0.6)
		g.add(K.mesh("column"), K.GLOW, CORE.merged({"mode": 3, "p1": 3.0, "p2": 0.7, "gain": 0.55}), Vector3.ZERO, Vector3(reach * 0.26, 16.0 * fit, reach * 0.32), Vector3.ZERO, 0.0, 1.3,
			{"fin": 0.02, "fout": 0.6, "to": Vector3(1.25, 1.0, 1.25)})
		g.add(K.mesh("column"), K.GLOW, GOLD.merged({"mode": 3, "p1": 4.0, "p2": 1.0, "gain": 0.6}), Vector3.ZERO, Vector3(reach * 0.14, 16.0 * fit, reach * 0.14), Vector3.ZERO, 0.0, 1.0,
			{"fin": 0.02, "fout": 0.5})
		g.add(K.mesh("quad"), K.GLOW, WHITE.merged({"mode": 0, "p1": 1.4, "gain": 0.45}), Vector3.UP * 0.2, Vector3.ONE * reach * 0.5, K.FLAT, 0.0, 0.5,
			{"fin": 0.01, "fout": 0.4})
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 1.0, "p2": 0.6, "gain": 0.55}), Vector3.UP * 0.2, Vector3.ONE * reach * 1.25, K.FLAT, 0.0, 0.9,
			{"fin": 0.01, "fout": 0.3})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 1, "p1": 0.9, "gain": 0.55, "prism": 0.25}), Vector3.UP * 0.25, Vector3.ONE * reach * 1.1, K.FLAT, 0.12, 0.9,
			{"fin": 0.01, "fout": 0.3})
		g.add(K.mesh("quad"), K.GLOW, MAIN.merged({"mode": 7, "gain": 0.8}), Vector3.UP * 0.05, Vector3.ONE * reach * 0.55, K.FLAT, 0.0, 2.4,
			{"fin": 0.02, "fout": 0.8})
		for k in (4 if K.lean() else 8):
			var a := TAU * float(k) / (4.0 if K.lean() else 8.0) + 0.3
			var at := Vector3(sin(a), 0.0, cos(a)) * reach * (0.35 + 0.35 * K.rand(float(k) + 3.0)) + Vector3.UP * (1.2 + 2.0 * K.rand(float(k)))
			g.add(K.mesh("quad"), K.GLOW, CORE.merged({"mode": 10, "billboard": true, "gain": 1.1}), at, Vector3.ONE * 1.4, Vector3.ZERO, 0.04 * float(k), 0.6,
				{"fin": 0.02, "fout": 0.3, "travel": Vector3.UP * 1.5})
	for i in live.size():
		if K.lean() and i >= 6:
			break
		var foe := live[i]
		var f := root(foot(foe), 1.0, "FinaleHit")
		if not f:
			continue
		f.add(K.mesh("quad"), K.GLOW, WHITE.merged({"mode": 0, "billboard": true, "p1": 1.2, "gain": 0.8}), Vector3.UP * height(foe), Vector3.ONE * (2.0 + Kit.body(foe)), Vector3.ZERO, 0.0, 0.35,
			{"fin": 0.01, "fout": 0.25})
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.6, 0.12)
		_flash_screen()


func _shade_screen() -> void:
	if not own or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "ChaturTint"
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
	var shade := Color.WHITE.lerp(c_shade.lerp(c_main, 0.5), 0.22) * 0.9
	shade.a = 1.0
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", shade, 0.45).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(ChaturSkillData.ends_at(cls) + 1.0)
	tw.tween_callback(layer.queue_free)


func _lift_screen() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if not is_instance_valid(layer):
		return
	var tint := layer.get_node_or_null("Tint") as ColorRect
	if tint == null:
		return
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", Color.WHITE, 0.6)
	tw.tween_callback(layer.queue_free)


func _flash_screen() -> void:
	if not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "ChaturFlash"
	layer.layer = 5
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.color = Color(c_core.r, c_core.g, c_core.b, 0.22)
	layer.add_child(rect)
	_field.add_child(layer)
	var tw := layer.create_tween()
	tw.tween_property(rect, "color:a", 0.0, 0.4).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(layer.queue_free)
