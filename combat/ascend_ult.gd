class_name AscendUlt
extends RefCounted
## The Ascension's ultimates (★500) that play by mechanics of their own instead of their
## god skill's four waves and finale. Each lives in its own script (SCRIPTS), a Node:
##
##   static func lead(skill: Dictionary) -> float
##       (optional) how long after the release the hero's cast stays locked; default LEAD.
##   func begin_hero(hero: Hero, skill: Dictionary, aim: Vector3, target: Mob) -> void
##       the hero's cast, called at the release with the node already under hero.field.
##   func begin_rival(rival: Rival, skill: Dictionary, aim: Vector3, target: Node3D) -> void
##       (optional) an AI player's cast (guild war, duels); without it the AI plays the
##       skill by its shape like any other.
##
## The node owns its own clock, damage (Hero._deal / Rival._hit) and art, and frees
## itself when done; it must stop at once when its caster is gone (freed, dead, left).
## The cast's art up to the release is the skill's god_art script (GodSkillArt.telegraph).
const LEAD := 0.5

const MAX_AI_ART := 2
const SCRIPTS := {
	"emperor_heavensword": "res://combat/ascend_ult/emperor_heavensword.gd",
	"starfall_emperor_arrow": "res://combat/ascend_ult/starfall_emperor_arrow.gd",
	"dragon_emperor_lance": "res://combat/ascend_ult/dragon_emperor_lance.gd",
	"cosmos_genesis": "res://combat/ascend_ult/cosmos_genesis.gd",
	"eternal_dawn_judgment": "res://combat/ascend_ult/eternal_dawn_judgment.gd",
	"primordial_beast_court": "res://combat/ascend_ult/primordial_beast_court.gd",
	"eternal_bastion_fall": "res://combat/ascend_ult/eternal_bastion_fall.gd",
	"timeless_night_execution": "res://combat/ascend_ult/timeless_night_execution.gd",
	"heaven_hell_sovereign": "res://combat/ascend_ult/heaven_hell_sovereign.gd",
	"universe_hymn": "res://combat/ascend_ult/universe_hymn.gd",
	"chrono_six_judgment": "res://combat/ascend_ult/chrono_six_judgment.gd",
	"lunar_eclipse_stasis": "res://combat/ascend_ult/lunar_eclipse_stasis.gd",
	"iron_titan_judgment": "res://combat/ascend_ult/iron_titan_judgment.gd",
	"myriad_parasol_heaven": "res://combat/ascend_ult/myriad_parasol_heaven.gd",
}
static var _cache := {}

static var _warmed := {}

static var _ai_art: Array = []


static func script_for(skill: Dictionary) -> Script:
	var id := String(skill.get("id", ""))
	var chatur := ChaturSkillData.is_chatur(skill)
	if not SCRIPTS.has(id) and not chatur:
		return null
	if not _cache.has(id):
		var path: String = ChaturSkillData.script_path(id) if chatur else SCRIPTS[id]
		_cache[id] = load(path) if ResourceLoader.exists(path) else null
	return _cache[id]


static func warm_class(slicer: SceneTree = null) -> void:
	if not Game.has_profile:
		return
	for skill in ClassData.pool(Game.class_id()):
		var id := String(skill.get("id", ""))
		if int(skill.get("star", 0)) <= 0 or _warmed.has(id) or not Game.skill_unlocked(skill):
			continue
		_warmed[id] = true
		for script: Script in [GodSkillArt.signature(id), StarSignature.script_for(id), script_for(skill)]:
			await _warm_script(script, slicer)
		await FrameSlicer.pace(slicer)


## Calls the script's static warm() (its meshes), when it has one; one that takes a slicer
## gives frames back between its meshes.
static func _warm_script(script: Script, slicer: SceneTree = null) -> void:
	if script == null:
		return
	for m in script.get_script_method_list():
		if String(m.name) == "warm":
			if (m.args as Array).is_empty():
				script.call("warm")
			else:
				await script.call("warm", slicer)
			return


## A ★500 ultimate with its own script.
static func handles(skill: Dictionary) -> bool:
	return AscendSkillData.is_ult(skill) and script_for(skill) != null


static func lead(skill: Dictionary) -> float:
	var script := script_for(skill)
	if ChaturSkillData.is_chatur(skill):
		return float(script.call("lead", skill)) if script != null else ChaturSkillData.LEAD
	if script != null:
		for m in script.get_script_method_list():
			if String(m.name) == "lead":
				return float(script.call("lead", skill))
	return LEAD


## The hero's cast at its release (StarSkillSequence).
static func hero_cast(hero: Hero, skill: Dictionary, aim: Vector3, target: Mob) -> Node:
	var script := script_for(skill)
	if script == null or not is_instance_valid(hero) or not is_instance_valid(hero.field):
		return null
	var node: Node = script.new()
	node.name = "AscendUlt_" + String(skill.id)
	hero.field.add_child(node)
	node.call("begin_hero", hero, skill, aim, target)
	return node


static func ally_cast(ally: Companion, skill: Dictionary, aim: Vector3, target: Mob) -> bool:
	var script := script_for(skill)
	if script == null or not is_instance_valid(ally) or not is_instance_valid(ally.field):
		return false
	if ally.get_parent() != ally.field or not ally.ult_ok(ally.field):
		return false
	var node: Node = script.new()
	if not node.has_method("begin_ally"):
		node.free()
		return false
	node.name = "AscendUlt_" + String(skill.id)
	ally.field.add_child(node)
	node.call("begin_ally", ally, skill, aim, target)
	return true


static func ai_art_room(seconds: float) -> bool:
	if VfxBudget.quality() <= 0:
		return false
	var now := Time.get_ticks_msec()
	_ai_art = _ai_art.filter(func(t) -> bool: return int(t) > now)
	if _ai_art.size() >= MAX_AI_ART:
		return false
	_ai_art.append(now + int(seconds * 1000.0))
	return true


## An AI player's cast; false when the script has none (the AI then plays it by shape).
static func rival_cast(rival: Node3D, skill: Dictionary, aim: Vector3, target: Node3D) -> bool:
	var script := script_for(skill)
	if script == null or not is_instance_valid(rival):
		return false
	var node: Node = script.new()
	if not node.has_method("begin_rival"):
		node.free()
		return false
	var field := rival.get_parent()
	if not is_instance_valid(field):
		node.free()
		return false
	node.name = "AscendUlt_" + String(skill.id)
	field.add_child(node)
	node.call("begin_rival", rival, skill, aim, target)
	return true
