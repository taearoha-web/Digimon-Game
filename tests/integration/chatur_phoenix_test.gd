extends Node3D
## หงส์เพลิงหมื่นดาบ, the Warrior's skill of the full Chatur set (chatur_infernal_sovereign.gd),
## does what its description says:
##   the plan     six blows whose shares add up to 1, the cut the biggest; the scene's times lie
##                between them; the Thai text gives the numbers of the data;
##   the blows    one foe alone, and each of a pack of twelve, take the whole in six blows; of
##                twenty in reach twelve do, one out of reach none; the cut stuns and breaks armour;
##   the swords   every foe has at least one standing in it;
##   a foe dies   it takes nothing more, the others the whole;
##   cut short    the caster falls, changes map or is gone: no blow after it, the scene burns away;
##   everyone     a companion, an AI player and a guild fighter cast it whole; low quality too;
##   the button   wind-up, the scene that takes over from it, each of its parts, and the end;
## and nothing of it stays on the field.
##   godot --headless --path . res://tests/integration/chatur_phoenix_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"warrior"
const ID := "chatur_infernal_sovereign"
const Ult := preload("res://combat/chatur_ult/chatur_infernal_sovereign.gd")
const Stage := preload("res://combat/chatur_ult/_phoenix_stage.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
var checks := 0
var failures := 0


class RecHero:
	extends Hero
	## Per struck mob: the multipliers of its blows.
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		var list: Array = log.get(mob.get_instance_id(), [])
		list.append(mult)
		log[mob.get_instance_id()] = list
		super._deal(mob, mult, color, vfx, melee, skill)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	ClassRoles.enabled = false
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	GameSettings.combat_hitstop = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_plan()
	await _blows()
	await _foe_dies()
	await _cut_short()
	await _everyone()
	await _whole_cast()
	Game.has_profile = false
	print("CHATUR PHOENIX: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------
# The stage
# ---------------------------------------------------------------------------

func _hero(field: Node3D, at := Vector3.ZERO) -> RecHero:
	Game.new_profile(CLS, "Phoenix QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {"wings": StarProgression.item(CLS, 100, "wings", Game.rng)}
	Game.profile.mp = 100000
	var hero := RecHero.new()
	hero.field = field
	hero.position = at
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	camera.fov = 40.0
	field.add_child(camera)
	camera.position = Vector3(0, 16, 15)
	camera.look_at(Vector3(0, 1, 0))
	camera.make_current()
	return field


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"forest_orc", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 1000000000000
	mob.max_hp = mob.hp
	return mob


func _skill() -> Dictionary:
	return ChaturSkillData.pool(CLS)[0]


func _beat(index: int, what: int) -> float:
	return float(ChaturSkillData.beats(CLS)[index][what])


func _by_hand(node: Node) -> Node:
	node.set_process(false)
	if is_instance_valid(node._stage):
		node._stage.set_process(false)
	return node


func _cast(hero: Hero, target: Mob) -> Node:
	return _by_hand(AscendUlt.hero_cast(hero, _skill(), target.global_position if target else hero.global_position, target))


## Steps a cast, and its scene, by hand; the scene goes on when the cast has ended.
func _run(node: Node, scene: Node, seconds: float) -> void:
	for i in int(round(seconds / STEP)):
		if is_instance_valid(node) and not bool(node.get("gone")):
			node._process(STEP)
		if is_instance_valid(scene) and not scene.is_queued_for_deletion():
			scene._process(STEP)


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _whole(dealt: Dictionary, foe: Node) -> bool:
	return is_equal_approx(float(dealt.get(foe.get_instance_id(), 0.0)), 1.0)


## What of the skill is still on [param field].
func _left(field: Node) -> Array[String]:
	var out: Array[String] = []
	for child in field.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is GodRangedKit or child is CanvasLayer or child is StarSkillArt or child.get_script() == Stage or String(child.name).begins_with("AscendUlt"):
			out.append(String(child.name))
	return out


# ---------------------------------------------------------------------------
# The plan
# ---------------------------------------------------------------------------

func _plan() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var total := 0.0
	var before := 0.0
	for beat in beats:
		total += float(beat[1])
		check(float(beat[0]) > before, "the blows come one after the other (%.2f s)" % float(beat[0]))
		before = float(beat[0])
	check(beats.size() == 6 and Ult.CUT == 5, "six blows")
	check(is_equal_approx(total, 1.0), "the shares add up to 1 (%.3f)" % total)
	for i in Ult.CUT:
		check(is_equal_approx(_beat(i, 1), _beat(0, 1)) and _beat(i, 1) < _beat(Ult.CUT, 1), "the cut is the biggest, the others alike")
	check(_beat(Ult.FIRST, 0) - Ult.LOOSE > _beat(Ult.RING, 0), "the feathers come loose after the ring has closed")
	check(_beat(Ult.CUT, 0) - Ult.SWING > _beat(Ult.THIRD, 0), "the hero draws back after the last volley")
	var skill := _skill()
	var fx: Array = ChaturSkillData.FX[CLS]
	check(String(skill.name) == "หงส์เพลิงหมื่นดาบ" and is_equal_approx(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "its name, and its step of the ladder")
	var text := String(skill.desc)
	var light := int(round(_beat(0, 1) * 100.0))
	for part: String in ["รอยแยกรูปปีก (%d%%)" % light, "ล้อมศัตรู (%d%%)" % int(round(_beat(Ult.RING, 1) * 100.0)), "%d ระลอก (ระลอกละ %d%%)" % [Stage.VOLLEYS, light],
			"ติดไฟ %d วิ" % int(fx[0].burn[1]), "(%d%% ของพลังสกิล" % int(round(_beat(Ult.CUT, 1) * 100.0)), "มึน %d วิ" % int(fx[1].stun),
			"เกราะแตก %d%% นาน %d วิ" % [int(round(float(fx[1].shred[0]) * 100.0)), int(fx[1].shred[1])],
			"ระยะ %d เมตร" % int(ChaturSkillData.REACH), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES, "ครบ %d ชิ้น" % ChaturSkillData.FULL]:
		check(part in text, "the description says '%s'" % part)
	check("%d ระลอก" % Stage.VOLLEYS in String(ChaturSkillData.SCENES[CLS]), "the scene's line counts the volleys")
	for word in ["ผนึก", "ราชัน", "โลกันตร์"]:
		check(not (word in text) and not (word in String(ChaturSkillData.SCENES[CLS])), "nothing of the old skill: %s" % word)
	check(AscendUlt.script_for(skill) == Ult, "the skill plays this script")
	check(StarSkillArt.handles(skill), "its wind-up is drawn")
	for shader in ["phoenix_sword", "phoenix_fire", "phoenix_cut", "fire_phoenix", "fire_phoenix_flames", "fire_phoenix_shadow"]:
		check("res://shaders/%s.gdshader" % shader in ShaderWarm.MESH_SHADERS, "%s is drawn while the zone loads" % shader)


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------

func _blows() -> void:
	for quality: int in [2, 0]:
		GameSettings.quality = quality
		for many: int in [1, 12, 20]:
			var field := _field()
			var hero := _hero(field)
			var foes: Array[Mob] = []
			for i in many:
				var a: float = TAU * i / many
				foes.append(_mob(field, hero, Vector3(sin(a), 0, cos(a)) * (3.0 + 0.4 * i)))
			var far := _mob(field, hero, Vector3(0, 0, -18))
			await _frames()
			var node := _cast(hero, foes[0])
			var scene: Node = node._stage
			var dealt: Dictionary = node.dealt
			var note := "quality %d, %d foes" % [quality, many]
			check(is_instance_valid(scene) and scene.rich == (quality > 0), "%s: the scene is up, lean at low quality" % note)
			_run(node, scene, _beat(Ult.OUT, 0) - 0.05)
			check(dealt.is_empty(), "%s: nothing lands before it breaks out" % note)
			_run(node, scene, 0.1)
			check(is_equal_approx(float(dealt.get(foes[0].get_instance_id(), 0.0)), _beat(Ult.OUT, 1)), "%s: the first blow" % note)
			_run(node, scene, _beat(Ult.THIRD, 0) + 0.2 - _beat(Ult.OUT, 0))
			var stood := 0
			for foe in foes:
				for s: Dictionary in scene._swords:
					var at: Vector3 = scene.to_global(scene._turn * (s.stand as Transform3D).origin)
					if Kit.flat(at - foe.global_position).length() < foe.body_radius() * 0.6 + 0.05:
						stood += 1
						break
			check(stood == mini(many, ChaturSkillData.MAX_FOES), "%s: a sword stands in every struck foe (%d)" % [note, stood])
			_run(node, scene, _beat(Ult.CUT, 0) - _beat(Ult.THIRD, 0))
			var total := Kit.hero_total(hero, _skill())
			var struck := 0
			for foe in foes:
				var list: Array = hero.log.get(foe.get_instance_id(), [])
				if list.is_empty():
					check(foe.hp == foe.max_hp, "%s: a foe past the twelfth is untouched" % note)
					continue
				struck += 1
				check(_whole(dealt, foe) and list.size() == 6, "%s: the whole in six blows (%s)" % [note, str(list)])
				check(absf(float(list.reduce(func(sum: float, m: float) -> float: return sum + m, 0.0)) / total - 1.0) < 0.001, "%s: the skill's whole power" % note)
				check(foe.hp < foe.max_hp and foe._stun >= 1.8 and foe.debuff_left("shred") > 9.0, "%s: hurt, stunned, its armour broken" % note)
			check(struck == mini(many, ChaturSkillData.MAX_FOES), "%s: %d are struck" % [note, struck])
			check(hero.log.has(foes[0].get_instance_id()), "%s: the target among them" % note)
			check(far.hp == far.max_hp and not dealt.has(far.get_instance_id()), "%s: 18 m away nothing" % note)
			_run(node, scene, Stage.AFTER + 0.2)
			await _frames()
			check(not is_instance_valid(node) and not is_instance_valid(scene), "%s: the cast and its scene end" % note)
			check(_left(field).is_empty(), "%s: nothing stays (%s)" % [note, str(_left(field))])
			field.queue_free()
			await _frames()
	GameSettings.quality = 2


func _foe_dies() -> void:
	var field := _field()
	var hero := _hero(field)
	var foes: Array[Mob] = [_mob(field, hero, Vector3(0, 0, -3)), _mob(field, hero, Vector3(3, 0, -5))]
	await _frames()
	var node := _cast(hero, foes[0])
	var scene: Node = node._stage
	var dealt: Dictionary = node.dealt
	_run(node, scene, _beat(Ult.RING, 0) + 0.1)
	foes[0]._dead = true
	_run(node, scene, 0.7)
	foes[1].free()
	_run(node, scene, 1.0)
	check(is_equal_approx(float(dealt.values()[0]), _beat(Ult.OUT, 1) + _beat(Ult.RING, 1)), "a dead foe takes nothing more (%s)" % str(dealt.values()))
	_run(node, scene, 4.0)
	await _frames()
	check(not is_instance_valid(node) and _left(field).is_empty(), "with no foe left it plays out and ends (%s)" % str(_left(field)))
	# No foe at all: the scene, and no blow.
	foes[0].free()
	var alone := _cast(hero, null)
	scene = alone._stage
	dealt = alone.dealt
	_run(alone, scene, 6.0)
	await _frames()
	check(dealt.is_empty() and _left(field).is_empty(), "cast at nobody it ends as well")
	field.queue_free()
	await _frames()


func _cut_short() -> void:
	for at: float in [0.05, 1.0, 2.6, 3.4, 3.8]:
		for why: String in ["falls", "map", "gone"]:
			var field := _field()
			var hero := _hero(field)
			var foe := _mob(field, hero, Vector3(0, 0, -4))
			await _frames()
			var node := _cast(hero, foe)
			var scene: Node = node._stage
			var dealt: Dictionary = node.dealt
			_run(node, scene, at)
			var had := float(dealt.get(foe.get_instance_id(), 0.0))
			match why:
				"falls": hero._dead = true
				"map": Game.current_zone = &"elsewhere"
				"gone": hero.free()
			_run(node, scene, 0.5)
			await _frames()
			var note := "%s at %.2f s" % [why, at]
			check(not is_instance_valid(node), "%s: the cast ends" % note)
			check(is_equal_approx(float(dealt.get(foe.get_instance_id(), 0.0)), had), "%s: no blow after it" % note)
			# After the cut every blow is dealt: its embers may burn out.
			_run(null, scene, Stage.AFTER if at > _beat(Ult.CUT, 0) else 0.0)
			await _frames()
			check(_left(field).is_empty(), "%s: nothing stays (%s)" % [note, str(_left(field))])
			Game.current_zone = &"meadow"
			field.queue_free()
			await _frames()


func _everyone() -> void:
	var field := _field()
	var hero := _hero(field, Vector3(20, 0, 20))
	# A companion.
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3.ZERO
	var foes: Array[Mob] = [_mob(field, hero, Vector3(0, 0, -5)), _mob(field, hero, Vector3(4, 0, -4))]
	await _frames()
	check(AscendUlt.ally_cast(buddy, _skill(), foes[0].global_position, foes[0]), "a companion casts it")
	var node := _by_hand(field.get_node("AscendUlt_" + ID))
	var scene: Node = node._stage
	var dealt: Dictionary = node.dealt
	check(is_instance_valid(scene) and not scene.rich and not scene.has_node("Dusk"), "in the lean version, without the dark")
	_run(node, scene, 6.0)
	check(_whole(dealt, foes[0]) and _whole(dealt, foes[1]), "the companion's lands whole (%s)" % str(dealt.values()))
	await _frames()
	check(not is_instance_valid(node), "and ends")
	buddy.free()
	for foe in foes:
		foe.free()
	# An AI player and a guild fighter, on the hero.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var info := {"member": {"class": String(CLS), "name": "QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}
	for kind: String in ["AI player", "guild fighter"]:
		var foe: Rival
		if kind == "AI player":
			foe = Rival.new()
			foe.setup_rival(info, Vector3(20, 0, 14), hero, "QA")
		else:
			foe = GuildFighter.new()
			(foe as GuildFighter).setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(20, 0, 14), "[QA]")
		field.add_child(foe)
		foe.set_physics_process(false)
		foe.global_position = Vector3(20, 0, 14)
		if foe is GuildFighter:
			foe._frozen = false
			foe._guard_until = 0
		else:
			foe.start_fight()
		await _frames()
		Game.profile.hp = 2000000000
		check(AscendUlt.rival_cast(foe, _skill(), hero.global_position, hero), "%s casts it" % kind)
		node = _by_hand(field.get_node("AscendUlt_" + ID))
		scene = node._stage
		dealt = node.dealt
		for i in 6:
			Game.profile.hp = 2000000000
			_run(node, scene, 1.0)
		check(_whole(dealt, hero), "the %s's lands whole (%s)" % [kind, str(dealt.values())])
		await _frames()
		check(not is_instance_valid(node), "and ends")
		foe.free()
	check(_left(field).is_empty(), "nothing of theirs stays (%s)" % str(_left(field)))
	field.queue_free()
	await _frames()


## The real thing, from the button to the end.
func _whole_cast() -> void:
	var field := _field()
	var hero := _hero(field)
	for slot in ItemData.EQUIP_SLOTS:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	for stage in SkillBook.stages(String(CLS)):
		Game.books()[String(stage.id)] = 1
	hero.refresh_stats()
	Game.profile.mp = 100000
	check(Game.skill_unlocked(_skill()), "the full set opens the skill")
	var foe := _mob(field, hero, Vector3(0, 0, -4))
	hero.target = foe
	await _frames()
	hero._cast(_skill())
	await _frames(4)
	var gather := field.find_child("StarGodPhoenix*", true, false)
	check(gather != null and int(gather.get_meta(&"phoenix_of", 0)) == hero.get_instance_id(), "the wind-up is drawn")
	Engine.time_scale = 2.0
	var node: Node = null
	var ran := false
	var scenes := 0
	var draws := 0
	var seen := {}
	var until := Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var scene: Node = null
		for child in field.get_children():
			if child.get_script() == Stage and not child.is_queued_for_deletion():
				scene = child
		if node == null:
			node = field.get_node_or_null("AscendUlt_" + ID)
			if node != null:
				ran = true
				check(not is_instance_valid(gather) or gather.is_queued_for_deletion(), "the scene takes over from the wind-up")
		if scene:
			scenes += 1
			var now := 0
			for piece in scene.find_children("*", "GeometryInstance3D", true, false):
				if not piece.is_queued_for_deletion() and (piece as GeometryInstance3D).is_visible_in_tree():
					seen[String(piece.name)] = true
					now += 1
			draws = maxi(draws, now)
		elif ran:
			break
	Engine.time_scale = 1.0
	check(ran and scenes > 5, "it runs")
	for piece in ["Dusk", "Ground", "Cracks", "Wings", "Wall", "Swords", "Cards", "Cut", "Feathers", "FirePhoenixBody", "FirePhoenixFlames", "FirePhoenixShadow"]:
		check(seen.has(piece), "%s was seen" % piece)
	check(draws > 0 and draws <= 12, "never more than twelve draws at once (%d)" % draws)
	check((hero.log.get(foe.get_instance_id(), []) as Array).size() == 6, "six blows and no other")
	await get_tree().create_timer(1.0).timeout
	check(_left(field).is_empty(), "nothing stays (%s)" % str(_left(field)))
	field.queue_free()
	await _frames()
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the budget is back (%s)" % VfxBudget.counters())
