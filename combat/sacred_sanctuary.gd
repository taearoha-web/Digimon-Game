class_name SacredSanctuary
extends Node

const ID := "sacred_sanctuary"

const HOLD := 10.0

const PULSE := 2.0
const BEATS := [0.0, 2.0, 4.0, 6.0, 8.0]

const HEAL := 0.06

const SET_BONUS := 1.2

const FINALE_LEAD := 0.6
const FINALE := 5

const POSE := "Spellcasting"
const POSE_AT := 0.45

const CAST_NAME := "StarCast_" + ID

const WORTH_AT := 0.55

var caster_ref: WeakRef
var skill: Dictionary = {}
var centre := Vector3.ZERO
var origin := Vector3.ZERO
var forward := Vector3.BACK

var clock := 0.0
var end := HOLD

var heals := true
var _beat := 0
var _posed := false
var _closing := false
var _sip := 0.0


static func is_skill(skill: Dictionary) -> bool:
	return String(skill.get("id", "")) == ID


static func channeling(caster: Node) -> bool:
	return is_instance_valid(caster) and caster.has_node(CAST_NAME)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _alive(node: Variant) -> bool:
	if not is_instance_valid(node) or not (node is Node3D) or not (node as Node).is_inside_tree():
		return false
	return not (node.has_method("is_dead") and bool(node.call("is_dead")))


static func visual_of(caster: Node) -> HeroVisual:
	if not is_instance_valid(caster):
		return null
	if caster.get("visual") is HeroVisual:
		return caster.get("visual") as HeroVisual
	var rv: Variant = caster.get("_rv")
	if is_instance_valid(rv) and rv is RivalVisual:
		return (rv as RivalVisual).hero_visual
	return null


static func full_set(caster: Node) -> bool:
	if caster is Hero:
		return StarProgression.has_full_set(Game.profile, "priest")
	if caster is Rival:
		return (caster as Rival)._full_set("priest")
	return false


static func mates(caster: Node3D) -> Array:
	var out := []
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return out
	if caster is Hero:
		var tree := caster.get_tree()
		for node in tree.get_nodes_in_group("companions"):
			if node != caster and node.has_method("heal_fraction"):
				out.append(node)
		var guild := Game.guild()
		if guild > 0:
			for node in tree.get_nodes_in_group("world_players"):
				var player := node as FieldPlayer
				if player != null and not player.puppet and player.visible and player.guild_id() == guild and not out.has(player):
					out.append(player)
	elif caster is GuildFighter:
		out = (caster as GuildFighter)._teammates()
	return out


static func breathe(caster: Node3D, at: Vector3, radius: float) -> int:
	if not _alive(caster):
		return 0
	var share := HEAL * (SET_BONUS if full_set(caster) else 1.0)
	if _flat(caster.global_position, at) <= radius:
		if caster is Hero:
			(caster as Hero)._heal(HEAL, false)
		elif caster is Rival:
			var before := int((caster as Rival).hp)
			(caster as Rival).heal_self(HEAL)
			if caster is GuildFighter:
				(caster as GuildFighter).healed += maxi(0, int((caster as Rival).hp) - before)
	var healed := 0
	for mate in mates(caster):
		if not _alive(mate) or _flat((mate as Node3D).global_position, at) > radius:
			continue
		if mate is Hero:
			(mate as Hero)._heal(share, false)
		elif mate.has_method("heal_fraction"):
			var back: Variant = mate.call("heal_fraction", share)
			if caster is GuildFighter and back is int:
				(caster as GuildFighter).healed += int(back)
		else:
			continue
		healed += 1
	return healed


static func lowest_ratio(caster: Node3D, radius: float) -> float:
	var low := 1.0
	if caster is Hero:
		low = float(Game.profile.hp) / maxf(1.0, float((caster as Hero).stats.max_hp))
	elif caster is Mob:
		low = float((caster as Mob).hp) / maxf(1.0, float((caster as Mob).max_hp))
	for mate in mates(caster):
		if not _alive(mate) or _flat((mate as Node3D).global_position, caster.global_position) > radius:
			continue
		if mate is Hero:
			low = minf(low, float(Game.profile.hp) / maxf(1.0, float((mate as Hero).stats.max_hp)))
		elif mate.get("hp") != null and mate.get("max_hp") != null:
			low = minf(low, float(mate.get("hp")) / maxf(1.0, float(mate.get("max_hp"))))
	return low


static func worth_casting(caster: Node3D, skill: Dictionary) -> bool:
	return lowest_ratio(caster, float(skill.get("radius", 8.0))) < WORTH_AT


static func keep_pose(visual: HeroVisual) -> void:
	if visual == null or not is_instance_valid(visual) or visual.current == POSE:
		return
	if Time.get_ticks_msec() >= visual.busy_until or visual.current == "":
		visual.hold_loop(POSE)


static func drop_pose(visual: HeroVisual) -> void:
	if visual != null and is_instance_valid(visual) and visual.current == POSE:
		visual.release()


static func show(field: Node3D, cast: Node, skill: Dictionary, at: Vector3, index: int, source: Vector3) -> void:
	if not is_instance_valid(field) or not field.is_inside_tree():
		return
	GodSkillArt._casts[ID] = weakref(cast) if is_instance_valid(cast) else null
	StarSkillArt.strike(field, skill, at, index, source)


static func open(caster: Node3D, skill: Dictionary, heals := true, wait := 0.0) -> SacredSanctuary:
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return null
	var old := caster.get_node_or_null(CAST_NAME)
	if old != null:
		old.name = CAST_NAME + "_old"
		old.queue_free()
	var cast := SacredSanctuary.new()
	cast.name = CAST_NAME
	cast.caster_ref = weakref(caster)
	cast.skill = skill
	cast.heals = heals
	cast.clock = -maxf(0.0, wait)
	cast.origin = caster.global_position
	cast.centre = Vector3(cast.origin.x, 0.0, cast.origin.z)
	var visual := visual_of(caster)
	if visual != null:
		cast.forward = visual.global_basis.z * Vector3(1, 0, 1)
	caster.add_child(cast)
	if caster is Rival:
		(caster as Rival).hold_channel(HOLD - cast.clock)
	return cast


func _field() -> Node3D:
	var caster := caster_ref.get_ref() as Node3D if caster_ref != null else null
	return caster.get_parent() as Node3D if is_instance_valid(caster) else null


func _stands(caster: Node3D) -> bool:
	if not _alive(caster):
		return false
	if caster is Rival:
		var rival := caster as Rival
		if rival.duel_over:
			return false
		if heals and not BuffBook.contains(rival._buff_art.buffs, ID, false):
			return false
	return true


func _physics_process(delta: float) -> void:
	var caster := caster_ref.get_ref() as Node3D if caster_ref != null else null
	if not _stands(caster):
		queue_free()
		return
	clock += delta
	if clock < 0.0:
		return
	if heals and caster is Rival:
		_sip -= delta
		if _sip <= 0.0:
			_sip = 0.3
			(caster as Rival)._try_potion()
	var field := _field()
	while _beat < BEATS.size() and clock >= float(BEATS[_beat]):
		if heals:
			breathe(caster, centre, float(skill.get("radius", 8.0)))
		show(field, self, skill, centre, _beat, origin)
		AudioManager.play_sfx_at(centre, SkillSound.star_beat(_beat), -8.0)
		_beat += 1
	if clock >= POSE_AT:
		keep_pose(visual_of(caster))
		_posed = true
	if not _closing and clock >= HOLD - FINALE_LEAD:
		_closing = true
		show(field, self, skill, centre, FINALE, origin)
	if clock >= end:
		queue_free()


func _exit_tree() -> void:
	var caster := caster_ref.get_ref() as Node3D if caster_ref != null else null
	if not is_instance_valid(caster):
		return
	if _posed:
		drop_pose(visual_of(caster))
	if caster is Rival:
		(caster as Rival).end_channel()
