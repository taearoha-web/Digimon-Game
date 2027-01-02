class_name GhostFox
extends Node3D
## Another real player's nine-tailed fox (the Summoner's จตุรเทพ skill) as this game shows it
## (ChaturGhost): the same body and the same mind as the summoned one (FoxSummonVisual,
## FoxSummon), a picture only. It is no Summon: it has no health, nobody can strike it, its
## bites and moves hurt and slow nobody (FoxSummon.hurt); their own game has the real one. It
## follows its summoner, goes for the foes near them and leaves when its minute is up, or with
## its summoner.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")

var summoner: Node3D
var size_mult := 1.0
var life := FoxSummon.SECS
var fox: FoxSummon
var _visual: FoxSummonVisual
var _target: Node3D
var _bite_in := 0.5
var _look_in := 0.0
var _fading := false


## The fox of [param who], out of its gate at [param from], to land at [param to]; an earlier
## one leaves.
static func call_fox(who: RemotePlayer, field: Node, size: float, from: Vector3, to: Vector3) -> GhostFox:
	var old := of(who)
	if old != null:
		old.dismiss()
	var node := GhostFox.new()
	node.name = "SummonedNineTail"
	node.summoner = who
	node.size_mult = size
	node.position = from
	field.add_child(node, true)
	node.fox.arrive(from, to)
	return node


static func of(who: RemotePlayer) -> GhostFox:
	var field := who.get_parent()
	if field != null:
		for node in field.get_children():
			if node is GhostFox and node.summoner == who and not node._fading:
				return node
	return null


func _ready() -> void:
	_visual = FoxSummonVisual.make_summon(self, float(_kind().height))
	fox = FoxSummon.new(self, _visual)
	scale = Vector3.ONE * size_mult


static func _kind() -> Dictionary:
	return Summon.KINDS[FoxSummon.KIND]


func is_dead() -> bool:
	return _fading


func dismiss() -> void:
	if _fading:
		return
	_fading = true
	var going := create_tween()
	going.tween_interval(fox.leave(false) + 0.05)
	going.tween_callback(queue_free)


func _exit_tree() -> void:
	if fox != null:
		fox.stop()


func _process(delta: float) -> void:
	if not is_instance_valid(summoner) or not summoner.is_inside_tree():
		queue_free()
		return
	if _fading:
		return
	life -= delta
	if life <= 0.0 or bool(summoner.call("is_dead")):
		dismiss()
		return
	_bite_in -= delta
	if fox.tick(delta) or fox.try_farewell():
		global_position.y = summoner.global_position.y
		return
	_look_in -= delta
	if _look_in <= 0.0 or not fox._valid(_target):
		_look_in = 0.4
		_target = _pick()
	_walk(delta)
	if _target == null:
		return
	var dist := _flat(_target.global_position - global_position).length() - Kit.body(_target)
	if fox.try_move(_target, dist):
		return
	if _bite_in <= 0.0 and dist <= _reach() + 0.4:
		_bite_in = 1.3
		fox.bite(_target)


## Whom its summoner fights, else the nearest to them (as Summon._pick_target).
func _pick() -> Node3D:
	var who := summoner as RemotePlayer
	var near := ChaturGhost.target(who) if who.anim == "attack" else null
	if near != null:
		return near
	var best: Node3D = null
	var far := 16.0
	for foe in ChaturGhost.foes(who):
		var d := _flat(foe.global_position - who.global_position).length()
		if d < far:
			far = d
			best = foe
	return best


func _walk(delta: float) -> void:
	var goal := _target.global_position if _target != null else summoner.global_position + Vector3(0, 0, 2.6 + 1.2 * (size_mult - 1.0))
	var stop := _reach() * 0.85 if _target != null else 0.0
	var to := _flat(goal - global_position)
	var speed := float(_kind().speed)
	if to.length() > stop + 0.3:
		global_position += to.normalized() * minf(to.length() - stop, speed * delta * (1.0 if _target != null else 1.6))
		_visual.play("run")
	else:
		_visual.play("idle")
	if to.length() > 0.3 and (_target != null or to.length() > stop + 0.3):
		rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.0 - exp(-14.0 * delta))
	global_position.y = summoner.global_position.y


func _reach() -> float:
	return float(_kind().range) * (1.0 + 0.5 * (size_mult - 1.0))


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
