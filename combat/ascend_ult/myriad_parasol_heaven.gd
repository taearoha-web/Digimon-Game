extends Node3D
## หมื่นร่มพิทักษ์สวรรค์ (★500 จอมเวทย์ร่ม): ten thousand umbrellas bloom across the sky round the
## caster, turn their silk to the field like so many dishes of light, and fire the rainbow
## down together on every foe within REACH m (MAX_FOES at most):
##   FIRE_AT   the rays land: LIGHT of the blow, stun STUN s and the weakening
##   BURST_AT  the great umbrella's own ray and the bloom: the rest, and the broken armour
## Shares add up to the skill's whole multiplier for every foe marked.
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const Fx := S.Fx
const ID := "myriad_parasol_heaven"
const REACH := 12.0
const MAX_FOES := 12
const BLOOM := 0.55
const TURN_AT := 0.62
const TURN := 0.34
const FIRE_AT := 1.0
const BURST_AT := 1.7
const LIGHT := 0.35
const BURST := 0.65
const STUN := 2.5
const WEAKEN := [0.2, 8.0]
const SHRED := [0.25, 8.0]
const LEAD := 1.1
const MAX_AI_SHOWN := 2
const GROUP := "myriad_ai_shown"
const DUSK := Color(0.8, 0.78, 0.92)
const COLOR := Color("ff6a8a")
## The rings of the sky: [umbrellas, radius, height, size].
const RINGS := [[8, 5.2, 7.2, 1.15], [13, 8.2, 6.9, 1.25], [19, 11.4, 6.4, 1.3], [24, 14.6, 5.6, 1.35]]

var caster: Node3D
var skill: Dictionary = {}
var by_hero := false
var own := false
var shown := true
var total_mult := 0.0
var clock := 0.0
var fired := false
var finished := false
var gone := false
## Who is struck (instance ids) and the share of the whole each took (for the tests).
var marked: Array[int] = []
var dealt := {}

var _field: Node
var _zone: StringName
var _foes: Array[Node3D] = []
var _tint: WeakRef
## The sky's umbrellas while they turn: the swarm and each one's [at, axis, size, target].
var _sky: WeakRef
var _dishes: Array = []
## Where they stood when they turned: the rays start there.
var _shots: Array = []


static func lead(_skill: Dictionary) -> float:
	return LEAD


static func warm() -> void:
	for kind in ["parasol", "parasol_lite", "petal", "peony", "sakura", "spiral"]:
		S.P.get_mesh(kind)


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
	shown = own or (VfxBudget.quality() > 0 and get_tree().get_nodes_in_group(GROUP).size() < MAX_AI_SHOWN)
	if shown and not own:
		add_to_group(GROUP)
	_foes = pick_foes(who, hero_side, target, aim)
	for foe in _foes:
		marked.append(foe.get_instance_id())
	if by_hero and not _foes.is_empty():
		Kit.face(who, Kit.flat(_foes[0].global_position - who.global_position))
	if shown:
		Kit.with_room(own, _draw_sky)
	Kit.sound(own, who.global_position, SkillSound.star_beat(0), -4.0)
	if own:
		BattleVfx.floating_text(_field, who.global_position + Vector3.UP * 3.2, String(data.get("name", "")), COLOR.lightened(0.3), 1.0)


## The target first, then the nearest, MAX_FOES at most.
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
	_turn()
	if not fired and clock >= FIRE_AT:
		fired = true
		_fire()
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
	Kit.deal(caster, by_hero, foe, total_mult * share, COLOR, Kit.strike(skill, fx))


func _fire() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_light(live))
	for foe in live:
		_blow(foe, LIGHT, {"stun": STUN, "weaken": WEAKEN})
	Kit.sound(own, caster.global_position, SkillSound.star_beat(1), -4.0)


func _burst() -> void:
	var live := live_foes()
	if shown:
		Kit.with_room(own, func(): _draw_bloom(live))
	for foe in live:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, BURST, {"shred": SHRED})
	Kit.sound(own, caster.global_position, SkillSound.star_beat(1), -2.0)


func _end() -> void:
	if not finished:
		if _tint and is_instance_valid(_tint.get_ref()):
			(_tint.get_ref() as Node).queue_free()
		for node in get_tree().get_nodes_in_group(_sky_group()) if is_inside_tree() else []:
			node.queue_free()
	remove_from_group(GROUP)
	gone = true
	queue_free()


# --- art ------------------------------------------------------------------------------

func _sky_group() -> StringName:
	return StringName("myriad_sky_%d" % get_instance_id())


func _root(at: Vector3, seconds: float, label: String) -> K:
	return S.root(_field as Node3D, at, seconds, label) if is_instance_valid(_field) else null


## The sky: rings of umbrellas in the nine colours, blooming from the caster outwards, and
## the great vermilion one above.
func _draw_sky() -> void:
	var at := Kit.flat(caster.global_position)
	var life := BURST_AT + 0.75
	var g := _root(at, life, "MyriadSky")
	if not g:
		return
	g.add_to_group(_sky_group())
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("5a2a6a"), "c_b": Color("3a2a7a"), "p1": 0.35, "gain": 0.6}, Vector3.UP * 0.04, Vector3.ONE * REACH * 1.1, 0.0, life, {"grow": 0.4, "from": 0.15, "fin": 0.2, "fout": 0.5, "priority": -2})
	S.printed(g, Vector3.ZERO, REACH, S.RAINBOW_SILK, 0.0, life - 0.1, BLOOM, 0.14, 0.62)
	var share: float = [0.55, 0.8, 1.0][K.quality()]
	var data := []
	var look_up := (_cam(g) * 0.68 + Vector3.UP * 0.73).normalized()
	var i := 0
	for ring: Array in RINGS:
		var n := int(ceil(float(ring[0]) * share))
		for k in n:
			var a := TAU * (float(k) + 0.5 * float(int(ring[0]) % 2)) / float(n) + 0.13 * float(ring[1])
			var s := K.rand(float(i) * 2.9)
			var spot := Vector3(sin(a), 0, cos(a)) * float(ring[1]) * (0.94 + 0.12 * s)
			var fit := GodSkillArt.fit(g, at + spot, float(ring[2]) + 1.2, 0.35)
			var from := spot + Vector3.UP * (float(ring[2]) - 0.5 + s) * fit
			var axis := (Vector3.UP + Vector3(sin(a), 0, cos(a)) * 0.25).normalized()
			var size := float(ring[3]) * (0.85 + 0.3 * s)
			# None between the camera and the caster.
			var past := from - Vector3.UP * 1.2
			if (past - look_up * past.dot(look_up)).length() < size + 1.3:
				i += 1
				continue
			var to := _target(at, spot)
			data.append([S.aim(from, axis, size), BLOOM * (float(ring[1]) / 15.0) * (0.55 + 0.45 * s), 2.2 * (1.0 if i % 2 == 0 else -1.0), 1 + i % 9])
			_dishes.append([from, axis, size, to])
			i += 1
	var node := S.umbrellas(g, data, {"glow": 0.12}, [0.0, 0.0, BLOOM, 1.0, BURST_AT + 0.1, 1.0, BURST_AT + 0.5, 0.0], 0.0, BURST_AT + 0.55, {"fin": 0.03, "fout": 0.25})
	_sky = weakref(node) if node else null
	# The great umbrella over the caster.
	var top := 7.6 * GodSkillArt.fit(g, at, 9.0, 0.5)
	S.umbrellas(g, [[S.aim(Vector3.UP * top - _cam(g) * 1.2, Vector3.UP - _cam(g) * 0.1, 3.0), 0.0, 1.4, 0]], S.RED_PAPER.merged({"glow": 0.2}), [0.0, 0.0, 0.1, 0.0, BLOOM, 1.0, BURST_AT + 0.15, 1.0, BURST_AT + 0.5, 0.05], 0.05, BURST_AT + 0.55,
		{"grow": 0.3, "from": 0.4, "fin": 0.05, "fout": 0.25, "bob": 0.12}, "parasol")
	var fx := Fx.new(g)
	fx.drift_petals(Vector3.ZERO, REACH, 44, Fx.PINK, 0.1, 2.0, 0.54, 7.0)
	fx.flush()
	_dusk()


static func _cam(g: K) -> Vector3:
	return g.toward_camera()


## Where the ray of the umbrella over [param spot] lands (in the sky root's space): on the
## foe nearest to it, or straight inwards, so all the rays together make one flower.
func _target(at: Vector3, spot: Vector3) -> Vector3:
	var to := spot * 0.42
	var best := 6.5
	for foe in _foes:
		if not is_instance_valid(foe):
			continue
		var p := Kit.flat(foe.global_position) - at
		var d := (p - spot).length()
		if d < best:
			best = d
			to = p
	return to


## Splashes over the field for the volley.
func _spots(at: Vector3) -> Array:
	var out: Array = []
	for k in 30:
		out.append(K.scatter(k, 30, REACH * 0.92, 1.3))
	for i in mini(_foes.size(), 6):
		for k in 2:
			out[(i * 4 + k * 13 + 1) % 30] = Kit.flat(_foes[i].global_position) - at
	return out


## Every umbrella swings its tip from the sky to the spot it will strike.
func _turn() -> void:
	if _dishes.is_empty() or _sky == null or clock < TURN_AT:
		return
	var node := _sky.get_ref() as MultiMeshInstance3D
	if not is_instance_valid(node):
		_dishes.clear()
		return
	var t := smoothstep(0.0, 1.0, clampf((clock - TURN_AT) / TURN, 0.0, 1.0))
	for i in mini(_dishes.size(), node.multimesh.instance_count):
		var d: Array = _dishes[i]
		var to := ((d[3] as Vector3) - (d[0] as Vector3)).normalized()
		var axis := (d[1] as Vector3).slerp(to, t * 0.86).normalized()
		node.multimesh.set_instance_transform(i, S.aim(d[0], axis, float(d[2])))
	if t >= 1.0:
		_shots = _dishes.duplicate()
		_dishes.clear()


func _draw_light(live: Array[Node3D]) -> void:
	var at := Kit.flat(caster.global_position)
	var g := _root(at, 1.4, "MyriadLight")
	if not g:
		return
	g.add_to_group(_sky_group())
	var shots := _shots if not _shots.is_empty() else _dishes
	var data := []
	for i in shots.size():
		var d: Array = shots[i]
		var to: Vector3 = (d[3] as Vector3) + Vector3.UP * 0.05
		var dir := (to - (d[0] as Vector3)).normalized()
		data.append([(d[0] as Vector3) + dir * 0.6 * float(d[2]), to, 0.72, S.hue(i), 0.02 * float(i % 3)])
	S.rays(g, data, 0.0, 0.72, 0.1)
	var fx := Fx.new(g)
	for k in fx.n_of(12, 5):
		var to: Vector3 = _spots(at)[(k * 7 + 1) % 30]
		fx.bloom_ring(to, 1.7, 0.03 * float(k % 4) + 0.05, 0.55, {} if k % 2 == 0 else S.ROSE_SILK, 0.8)
	fx.petal_burst(Vector3.UP * 0.5, 34, Fx.HUES, 0.05, 13.0, 1.1, 0.56)
	S.silk(g, 3, {"p1": 0.8, "panels": 24.0}, Vector3.UP * 0.1, Vector3.ONE * REACH * 1.05, 0.05, 0.75, {"fin": 0.01})
	for foe in live:
		var p := Kit.flat(foe.global_position) - at
		var h := Kit.hit_point(foe).y
		fx.flash(p + Vector3.UP * h, 1.7 + Kit.body(foe), S.ROSE_LIGHT, 0.06, 0.3)
		fx.petal_burst(p + Vector3.UP * h, 6, Fx.PINK, 0.06, 7.0, 0.8, 0.34)
	fx.flush()
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.2, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET * 0.6, 0.35, 0.08)


func _draw_bloom(live: Array[Node3D]) -> void:
	_lift_dusk()
	var at := Kit.flat(caster.global_position)
	var g := _root(at, 2.4, "MyriadBloom")
	if not g:
		return
	# A flower of light opens over the whole circle, a ray for every petal.
	var data := []
	for k in 14:
		var a := TAU * float(k) / 14.0
		var out := Vector3(sin(a), 0, cos(a))
		data.append([out * 1.2 + Vector3.UP * 0.3, out * REACH * 0.92 + Vector3.UP * 1.6, 1.15, S.hue(k), 0.0])
	S.rays(g, data, 0.0, 0.85, 0.18)
	S.silk(g, 3, {"p1": 1.2, "panels": 30.0}, Vector3.UP * 0.12, Vector3.ONE * REACH * 1.2, 0.0, 0.95, {"fin": 0.01})
	S.silk(g, 3, S.ROSE_SILK.merged({"p1": 0.9, "panels": 24.0}), Vector3.UP * 0.1, Vector3.ONE * REACH * 0.7, 0.1, 0.8, {"fin": 0.01})
	S.silk(g, 6, {"p1": 0.65, "panels": 18.0}, Vector3.ZERO, Vector3(REACH * 0.3, 7.0, REACH * 0.3), 0.0, 1.1, {"grow": 0.15, "from": 0.3, "fout": 0.55, "spin": Vector3(0, 0.8, 0)})
	var fx := Fx.new(g)
	fx.petal_wave(Vector3.UP * 0.2, REACH, 44, Fx.PINK, 0.0, 1.0, 0.6)
	fx.petal_rain(Vector3.ZERO, REACH * 0.9, 50, Fx.HUES, 0.15, 0.6, 5.0, 0.7, 0.7, 0.46)
	for i in live.size():
		var p := Kit.flat(live[i].global_position) - at
		var r := 1.6 + Kit.body(live[i])
		fx.flower(p + Vector3.UP * 0.12, r * 1.15, Fx.PINK if i % 2 == 0 else Fx.RED, 0.02, 1.1, Vector3.UP, "blossom")
		fx.bloom_ring(p, r * 1.6, 0.0, 0.6)
		fx.flash(p + Vector3.UP * Kit.hit_point(live[i]).y, r * 1.4, S.GOLD_LIGHT, 0.0, 0.3)
	fx.flush()
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.3, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.5, 0.1)


## The day dims a little under the umbrellas, so their light shows (the hero's cast only).
func _dusk() -> void:
	if not own or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "MyriadTint"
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
	tw.tween_property(tint, "color", DUSK, BLOOM).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(BURST_AT + 0.4)
	tw.tween_callback(layer.queue_free)


func _lift_dusk() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if not is_instance_valid(layer):
		return
	var tint := layer.get_node_or_null("Tint") as ColorRect
	if tint == null:
		return
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", Color.WHITE, 0.4)
	tw.tween_callback(layer.queue_free)
