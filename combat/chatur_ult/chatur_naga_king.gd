extends "res://combat/chatur_ult/_chatur_ult.gd"
## อัญเชิญจิ้งจอกเก้าหาง (the Summoner's skill of the full Chatur set): the world boss's own
## nine-tailed fox, as tall as a person, leaps out of a gate of foxfire beside its summoner, over
## its head, and comes down among the foes. This node is the coming alone: it calls the fox
## (FoxSummon.call_fox) and deals the one blow of its landing (ChaturSkillData.BEATS). From then
## on the fox is a summon like the others and fights by itself for a minute (FoxSummon).

const Fx := preload("res://combat/fox_summon_fx.gd")
## Everyone this near the place it lands on is struck, and the farthest it leaps.
const LAND := 8.0
const LEAP_FAR := 8.0
## Metres from its summoner to the gate.
const GATE_OUT := 3.3
## The place of the gate, left on the caster by the wind-up (combat/god_art/chatur_naga_king.gd):
## [place, yaw, GameClock ms].
const GATE_META := &"fox_gate"

## The summoned fox, and where it lands.
var fox: Node3D
var land_at := Vector3.ZERO


static func warm(slicer: SceneTree = null) -> void:
	# A load without a slicer leaves the fox to the frames after it, as it is the largest.
	if slicer == null:
		Fx.warm(Engine.get_main_loop() as SceneTree)
	else:
		await Fx.warm(slicer)


## Where the gate stands for [param who] casting at [param aim]: beside it as the camera sees it
## (behind it its own wings would hide the gate), on the side away from the foes, its face half
## to them and half to the camera. [place, yaw]
static func gate_for(who: Node3D, aim: Vector3) -> Array:
	var me := who.global_position
	var dir := Kit.flat(aim - me)
	dir = dir.normalized() if dir.length() > 0.5 else Kit.facing(who)
	var eye := _toward_camera(who, me)
	var side := Vector3(eye.z, 0, -eye.x)
	if side.dot(dir) > 0.0:
		side = -side
	var at := me + side * GATE_OUT - eye * 0.5
	var face := dir + eye * (1.0 if dir.dot(eye) >= -0.2 else -1.0)
	return [at, atan2(face.x, face.z)]


## The size a fox called by [param who] has.
static func size_of(who: Node3D, data: Dictionary) -> float:
	var rank := 1
	if who is Hero:
		rank = maxi(1, Game.effective_rank(data))
	elif who is RemotePlayer:
		rank = 3
	elif who.has_method("skill_rank"):
		rank = int(who.call("skill_rank", data))
	return Summon.size_for_rank(rank)


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	super._begin(who, data, aim, target, hero_side, mult)
	land_at = _landing(who, aim)
	_foes = near_landing()
	marked.clear()
	for foe in _foes:
		marked.append(foe.get_instance_id())
	var gate := gate_for(who, _foes[0].global_position if not _foes.is_empty() else aim)
	if who.has_meta(GATE_META):
		var left: Array = who.get_meta(GATE_META)
		if GameClock.msec() - int(left[2]) < 4000 and (left[0] as Vector3).distance_to(who.global_position) < 6.0:
			gate = left
		who.remove_meta(GATE_META)
	# (Kit.hero_total and ally_total leave the skills' common factor out; Hero._deal adds it.)
	var whole := mult * (1.0 if who is Rival else HeroStats.SKILL_POWER)
	fox = FoxSummon.call_fox(who, _field, data, whole, gate[0], land_at)


## Beside its first foe, on its summoner's side of it; four steps ahead with nobody there.
func _landing(who: Node3D, aim: Vector3) -> Vector3:
	var me := who.global_position
	var to := Kit.flat(aim - me)
	var dir := to.normalized() if to.length() > 0.5 else Kit.facing(who)
	var far := 4.0
	if not _foes.is_empty():
		var foe := _foes[0]
		to = Kit.flat(foe.global_position - me)
		if to.length() > 0.1:
			dir = to.normalized()
		far = to.length() - Kit.body(foe) - 1.7
	return me + dir * clampf(far, 1.2, LEAP_FAR)


## Whom the landing strikes: the target first, then the nearest to the place, twelve at most.
func near_landing() -> Array[Node3D]:
	var rows: Array = []
	for foe: Node3D in Kit.foes(caster, by_hero):
		var d := Kit.flat(foe.global_position - land_at).length()
		if d <= LAND + Kit.body(foe):
			rows.append([-1.0 if not _foes.is_empty() and foe == _foes[0] else d, foe])
	rows.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var out: Array[Node3D] = []
	for row in rows:
		if out.size() >= ChaturSkillData.MAX_FOES:
			break
		out.append(row[1])
	return out


## The cast's pictures are the fox's own (FoxSummonFx.landing).
func stage_open() -> void:
	pass


func stage_beat(_index: int, _live: Array[Node3D]) -> void:
	pass


## Beaten or sent away before it touched the ground, it strikes nobody.
func struck(_index: int, live: Array[Node3D]) -> Array[Node3D]:
	var none: Array[Node3D] = []
	return live if is_instance_valid(fox) and not fox.is_dead() else none
