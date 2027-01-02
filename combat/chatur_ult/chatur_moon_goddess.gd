extends "res://combat/chatur_ult/_chatur_ult.gd"
## ระบำเสี้ยวจันทร์, the Moon Goddess's skill of the full Chatur set: a full moon behind her back
## parts into eight great crescent blades (_crescent_dance.gd) that dance round her for six
## seconds while she walks, attacks and casts as she likes. Every cut of the dance strikes all
## the foes within BLADES metres of her there and then, so whoever stands outside is missed until
## she walks up; at the last the blades close to one great moon over her head that falls and
## breaks on the ground, on everyone within REACH. At most MAX_FOES foes a cast, the nearest
## first. The blows and their shares: ChaturSkillData.BEATS.

const Dance := preload("res://combat/chatur_ult/_crescent_dance.gd")

## How far the turning blades reach, to the edge of a foe's body.
const BLADES := 5.5
## The cast frees her this soon after the release.
const FREE_AT := 0.15
## A ranged class, but while the blades turn whoever fights by itself (an AI, the hero's auto)
## walks up to its foe, to this many metres.
const CLOSE_IN := 3.2

var dance: Node3D
var _turned := false


static func lead(_skill: Dictionary) -> float:
	return FREE_AT


static func warm(slicer: SceneTree = null) -> void:
	await Dance.warm(slicer)


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	super(who, data, aim, target, hero_side, mult)
	# Whom it strikes is settled at each cut (live_foes), not at the release.
	_foes.clear()
	marked.clear()
	if not cosmetic:
		who.set_meta(ChaturSkillData.CLOSE_IN, CLOSE_IN)
	if not shown and Dance.of(who) != null:
		Dance.of(who).leave()


## Whom this cut goes through: those it has cut before and new ones, the nearest first, till
## MAX_FOES different foes have been struck.
func live_foes() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var far := ChaturSkillData.REACH if finished else BLADES
	var from := Kit.flat(caster.global_position)
	var near: Array = []
	for foe: Node3D in Kit.foes(caster, by_hero):
		var d := Kit.flat(foe.global_position - from).length() - Kit.body(foe)
		if d <= far and Kit.valid(caster, by_hero, foe):
			near.append([d, foe])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in near:
		var id: int = pair[1].get_instance_id()
		if id not in marked:
			if marked.size() >= ChaturSkillData.MAX_FOES:
				continue
			marked.append(id)
		out.append(pair[1])
	return out


func stage_open() -> void:
	dance = Dance.of(caster)
	if dance == null:
		dance = Dance.call_up(_field as Node3D, caster, 0.05, own)
	if dance != null:
		dance.play(0.0)


func stage_beat(index: int, live: Array[Node3D]) -> void:
	var last := index == _beats.size() - 1
	if is_instance_valid(dance):
		dance.cut(live, last)
	for foe in live:
		_hold(foe)
	if last and own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.4, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.45, 0.05)


## A blink of hit-stop on the foe alone: a monster freezes as the blade goes through it.
func _hold(foe: Node3D) -> void:
	if not by_hero or not (foe is Mob) or (foe as Mob).is_boss or foe is Rival or not is_instance_valid((foe as Mob).visual):
		return
	var body: Node = (foe as Mob).visual
	if body.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	var was := body.process_mode
	body.process_mode = Node.PROCESS_MODE_DISABLED
	var ref: WeakRef = weakref(body)
	get_tree().create_timer(0.08).timeout.connect(func():
		var there: Node = ref.get_ref()
		if is_instance_valid(there):
			there.process_mode = was, CONNECT_ONE_SHOT)


func _process(delta: float) -> void:
	super(delta)
	if gone:
		return
	mid = Kit.flat(caster.global_position)
	if is_instance_valid(dance):
		dance.play(clock)
	if not _turned and clock >= Dance.CLOSE:
		_turned = true
		_turn()
	if finished:
		_let_go()


## As the blades close round her she turns once, if nothing else moves her.
func _turn() -> void:
	var visual := StarSkillArt._visual(caster)
	if not is_instance_valid(visual) or Time.get_ticks_msec() < visual.busy_until:
		return
	if caster is CharacterBody3D and Kit.flat((caster as CharacterBody3D).velocity).length() > 0.6:
		return
	var from := visual.rotation.y
	var tw := visual.create_tween()
	tw.tween_property(visual, "rotation:y", from + TAU, 0.78).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): visual.rotation.y = from)


func linger() -> float:
	return Dance.GONE - float(_beats.back()[0])


func _let_go() -> void:
	if is_instance_valid(caster) and caster.has_meta(ChaturSkillData.CLOSE_IN):
		caster.remove_meta(ChaturSkillData.CLOSE_IN)


## However it ends (its caster fallen or gone, the map left), nothing of it stays.
func _exit_tree() -> void:
	_let_go()
	if is_instance_valid(dance):
		dance.play(clock)
		dance.leave()
	super()
