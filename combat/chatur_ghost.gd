class_name ChaturGhost
extends Node
## Another real player's จตุรเทพ skill as this game shows it (RemotePlayer._set_anim, the state
## frame's "skill:<id>"): the same wind-up and the same scene as an AI player's, as a picture
## only. Their own game deals its damage, holds, throws and buffs; what comes of them here
## arrives on the ways it always did (the shared monsters, a duel's hits). Nothing but the
## skill's id, the caster's place, its yaw and the moment is needed: whom it was aimed at is
## the foe it looks at.
##
## The node is a child of its caster under the name a hero's own cast has (StarCast_<id>), so the
## wind-up's pieces watch it as they watch that one: the caster's fall before the release, its
## leaving the map or going offline takes them along. The scene itself watches its caster
## (Kit.caster_ok).
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
## Scenes of real players drawn at once, by quality; one under memory pressure. The others'
## casts show as the pose alone; only the Mechanic's fortress always stands, as it guards its
## party here (WalkingFort).
const SHOWN := [2, 2, 3]
const GROUP := "chatur_ghosts"

var skill: Dictionary = {}
var ult: Node
var clock := -RemotePlayer.INTERP_DELAY
var _release := 0.0
var _wound := false
var _freed := false
var _zone: StringName


## [param body]'s player has just cast [param data].
static func cast(body: RemotePlayer, data: Dictionary) -> ChaturGhost:
	if not ChaturSkillData.is_chatur(data) or not body.is_inside_tree() or body.is_dead() or of(body) != null:
		return null
	var most: int = 1 if MemoryGuard.pressure > 0 else SHOWN[clampi(VfxBudget.quality(), 0, 2)]
	if String(data.id) != WalkingFort.ID and body.get_tree().get_nodes_in_group(GROUP).size() >= most:
		return null
	var ghost := ChaturGhost.new()
	ghost.name = "StarCast_" + String(data.id)
	ghost.skill = data
	ghost._release = clampf(float(data.get("hit_delay", 1.5)), 0.1, 3.0)
	ghost._zone = Game.current_zone
	ghost.add_to_group(GROUP)
	body.add_child(ghost)
	return ghost


static var _warmed := {}
static var _to_warm: Array[StringName] = []


## Someone who can cast the skill of [param cls] is near (RemotePlayer.apply_look): its meshes
## are made now, a few a frame and one class after the other, not in the middle of a first cast.
static func warm(cls: StringName, tree: SceneTree) -> void:
	if ChaturSkillData.id_of(cls) == "" or _warmed.has(cls) or MemoryGuard.pressure > 0:
		return
	_warmed[cls] = true
	_to_warm.append(cls)
	if _to_warm.size() > 1:
		return
	while not _to_warm.is_empty():
		var next := _to_warm[0]
		for script: Callable in [GodSkillArt.signature.bind(ChaturSkillData.id_of(next)), AscendUlt.script_for.bind(ChaturSkillData.pool(next)[0])]:
			await tree.process_frame
			FrameSlicer.begin()
			await AscendUlt._warm_script(script.call(), tree)
		_to_warm.pop_front()


## The cast of [param body] that is being shown, or null.
static func of(body: Node) -> ChaturGhost:
	for node in body.get_children():
		if node is ChaturGhost and not node.is_queued_for_deletion():
			return node
	return null


## Whether [param who]'s art is always drawn (the hero's own; a real player's, which has its
## place already): the AI players' share what is left.
static func seen(who: Variant) -> bool:
	return who is Hero or who is RemotePlayer


## Whom another player's blows seem to meet here: the monsters, and in a duel or a maze
## (PvpProxy, MazeProxy: the stand-in at that player's own feet) this game's hero.
static func foes(who: RemotePlayer) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for node in who.get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or mob.is_dead() or mob.is_queued_for_deletion() or mob is CastleGate and not (mob as CastleGate).open_to(who):
			continue
		if "remote" in mob:
			if mob.get("remote") == who and is_instance_valid(who.hero):
				out.append(who.hero)
			continue
		out.append(mob)
	return out


## Whether [param foe] is being fought: a player, or a monster that has lost health.
static func in_fight(foe: Node3D) -> bool:
	return not foe is Mob or (foe as Mob).hp < (foe as Mob).max_hp


## The foe it looks at within [param reach] (a cast turns its caster to its target), or null.
static func target(who: RemotePlayer, reach := ChaturSkillData.REACH) -> Node3D:
	var best: Node3D = null
	var least := INF
	for foe in foes(who):
		var to := Kit.flat(foe.global_position - who.global_position)
		var far := to.length() - Kit.body(foe)
		if far > reach:
			continue
		var off := Kit.facing(who).angle_to(to.normalized()) if to.length() > 0.3 else 0.0
		var cost := off * 8.0 + maxf(far, 0.0) * 0.3
		if off < 0.9 and cost < least:
			least = cost
			best = foe
	return best


func _process(delta: float) -> void:
	var body := get_parent() as RemotePlayer
	if body == null or body.is_dead() or Game.current_zone != _zone:
		queue_free()
		return
	clock += delta
	# (Its place and its yaw play INTERP_DELAY behind: it stands where it cast from now on.)
	if not _wound and clock >= 0.0:
		_wound = true
		StarSkillArt.telegraph(body, skill, _aim(body), _release - clock)
	if not _freed and clock >= _release:
		_freed = true
		_open(body)
	if _freed and (ult == null or not is_instance_valid(ult) or ult.is_queued_for_deletion()):
		queue_free()


func _aim(body: RemotePlayer) -> Vector3:
	var foe := target(body)
	return foe.global_position if foe != null else body.global_position + Kit.facing(body) * 4.0


func _open(body: RemotePlayer) -> void:
	var script := AscendUlt.script_for(skill)
	if script == null:
		return
	ult = script.new()
	ult.name = "AscendUlt_" + String(skill.id)
	body.get_parent().add_child(ult)
	ult.call("begin_ghost", body, skill, _aim(body), target(body))
