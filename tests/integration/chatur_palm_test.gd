extends Node3D
## ฝ่ามือสวรรค์, the priest's จตุรเทพ skill, does what its description says:
##   four blows, their shares one whole, the last the biggest
##   one foe and a pack each take the whole; EVERY foe within the reach is struck (of twenty
##   all twenty), none outside it; only a few of them are drawn pressed flat
##   a foe that dies takes nothing more and nobody else less; a caster that falls, or a change
##   of map, ends it all at once and lets everyone up
##   the same from a companion, a rival and a guild fighter; nothing is left on the field
##   its Thai text agrees with the numbers
##   godot --headless --path . res://tests/integration/chatur_palm_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"priest"
const ID := "chatur_brahma_radiance"
const Palm := preload("res://combat/chatur_ult/_heaven_palm.gd")
## Foes drawn pressed flat, at most.
const FLAT := 12
var checks := 0
var failures := 0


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
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_plan()
	_words()
	await _one()
	await _crowd()
	await _others_keep_their_cap()
	await _death()
	await _broken()
	await _allies_and_foes()
	await _windup()
	await _nobody()
	Game.has_profile = false
	print("CHATUR PALM: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _profile() -> void:
	Game.new_profile(CLS, "Palm QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.mp = 100000


func _hero(field: Node3D) -> Hero:
	_profile()
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.max_hp = 1000000000000
	mob.hp = mob.max_hp
	return mob


## [param n] foes in rings, the nearest 2.5 m away, every one inside the reach.
func _ring(field: Node3D, hero: Hero, n: int) -> Array[Mob]:
	var out: Array[Mob] = []
	for i in n:
		var a := TAU * float(i) * 0.618
		out.append(_mob(field, hero, Vector3(cos(a), 0, sin(a)) * (2.5 + 9.0 * float(i) / float(maxi(n - 1, 1)))))
	return out


## Until those who just came have grown to their size (Mob._ready).
func _grown() -> void:
	await _wait(0.5)
	await _frames()


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


## A cast by [param hero], its clock in the test's hands.
func _cast(hero: Hero, target: Mob) -> Node:
	var skill := ClassData.find_skill(CLS, ID)
	var node := AscendUlt.hero_cast(hero, skill, target.global_position if target else hero.global_position, target)
	node.set_process(false)
	return node


func _palm(field: Node3D) -> Node3D:
	for child in field.get_children():
		if child.get_script() == Palm and not child.is_queued_for_deletion():
			return child
	return null


## Runs the skill and its hand together.
func _run(field: Node3D, node: Variant, seconds: float) -> void:
	var palm := _palm(field)
	if palm:
		palm.set_process(false)
	var t := 0.0
	while t < seconds:
		if is_instance_valid(node) and not bool(node.get("gone")):
			node._process(STEP)
		if is_instance_valid(palm) and not palm.is_queued_for_deletion():
			palm._process(STEP)
		t += STEP


func _took(dealt: Dictionary, foe: Node) -> float:
	return float(dealt.get(foe.get_instance_id(), 0.0))


## Nothing of the skill stands on [param field], and none of its effects is still counted.
func _clean(field: Node3D, note: String) -> void:
	await _wait(0.9)
	# The game's own sparks of each hit go out in their own time.
	for i in 30:
		if int(VfxBudget.counters().particles) == 0:
			break
		await _wait(0.1)
	await _frames()
	var left := []
	for child in field.get_children():
		if child.get_script() == Palm or child is CanvasLayer or child is GodRangedKit or child is MeshInstance3D:
			left.append(String(child.name))
	check(left.is_empty(), "%s: nothing is left on the field (%s)" % [note, ", ".join(left)])
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "%s: no effect is still counted (%s)" % [note, str(VfxBudget.counters())])
	field.queue_free()
	await _frames()


func _upright(mobs: Array[Mob]) -> bool:
	return mobs.all(func(m: Mob) -> bool: return not is_instance_valid(m.visual) or m.visual.scale.distance_to(Vector3.ONE) < 0.01)


func _plan() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var whole := 0.0
	var biggest := 0.0
	var last := -1.0
	var ordered := true
	for beat: Array in beats:
		whole += float(beat[1])
		biggest = maxf(biggest, float(beat[1]))
		ordered = ordered and float(beat[0]) > last
		last = float(beat[0])
	check(ChaturSkillData.BEATS.has(CLS), "it has a shape of its own")
	check(is_equal_approx(whole, 1.0), "the shares make one whole (%.3f)" % whole)
	check(beats.size() == 4 and ordered, "four blows, in order")
	check(is_equal_approx(float(beats.back()[1]), biggest) and biggest >= 0.5, "the last is the biggest")
	check([Palm.PRESS, Palm.HARDER, Palm.SQUEEZE, Palm.BURST] == beats.map(func(b: Array) -> float: return b[0]), "the hand moves to the same beats")
	check(ChaturSkillData.max_foes(CLS) > 1000, "no limit to its foes")
	check(AscendUlt.script_for(ClassData.find_skill(CLS, ID)) != null, "it plays its own script")
	check(GodSkillArt.signature(ID) != null, "and has a wind-up of its own")
	for cls: StringName in ChaturSkillData.IDS:
		if not ChaturSkillData.MAX_FOES_OF.has(cls):
			check(ChaturSkillData.max_foes(cls) == ChaturSkillData.MAX_FOES, "%s keeps the limit" % cls)


## The name and the words, against the numbers.
func _words() -> void:
	check(ChaturSkillData.NAMES[CLS] == "ฝ่ามือสวรรค์", "its name")
	var skill := ClassData.find_skill(CLS, ID)
	check(String(skill.name) == ChaturSkillData.NAMES[CLS] and String(skill.desc) == ChaturSkillData.desc(CLS), "the skill bears it, and its words")
	var text := ChaturSkillData.desc(CLS)
	var beats := ChaturSkillData.beats(CLS)
	var fx: Array = ChaturSkillData.FX[CLS]
	var small: Dictionary = fx[0]
	var great: Dictionary = fx[1]
	for want: String in [
		"รัศมี %d เมตร" % int(ChaturSkillData.REACH),
		"%d%% ของพลังสกิล" % roundi(float(beats[0][1]) * 100.0),
		"กดซ้ำจนแผ่นดินแตก %d%%" % roundi(float(beats[1][1]) * 100.0),
		"บีบแสง %d%%" % roundi(float(beats[2][1]) * 100.0),
		"ระเบิด %d%%" % roundi(float(beats[3][1]) * 100.0),
		"มึน %s วิ)" % ChaturSkillData._num(float(small.stun)),
		"มึน %s วิ เกราะแตก %d%% นาน %d วิ" % [ChaturSkillData._num(float(great.stun)), roundi(float(great.shred[0]) * 100.0), int(great.shred[1])],
		"ทุกตัวในวง ไม่จำกัดจำนวน",
	]:
		check(want in text, "its words say '%s': %s" % [want, text])
	check(beats.map(func(b: Array) -> int: return b[2]) == [0, 0, 0, 1], "the first three hold, the last breaks")
	check(small.size() == 1 and great.size() == 2, "no effect is left unsaid")
	for old in ["พรหมรังสี", "จตุรพักตร์", "ผนึก", "3 ระลอก", "ตัวสูงสุด"]:
		check(not old in text and not old in String(ChaturSkillData.SCENES[CLS]), "nothing of the old skill in it (%s)" % old)


func _one() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 5))
	await _grown()
	var node := _cast(hero, mob)
	var dealt: Dictionary = node.dealt
	var beats := ChaturSkillData.beats(CLS)
	var palm := _palm(field)
	check(palm != null, "its hand is over the field")
	_run(field, node, float(beats[0][0]) - 0.1)
	check(dealt.is_empty() and mob.hp == mob.max_hp, "nobody is hurt before it lands")
	var sum := 0.0
	var at := float(beats[0][0]) - 0.1
	for i in 3:
		_run(field, node, float(beats[i][0]) + 0.1 - at)
		at = float(beats[i][0]) + 0.1
		sum += float(beats[i][1])
		check(is_equal_approx(_took(dealt, mob), sum), "blow %d: %.2f of it in all (%.2f)" % [i + 1, sum, _took(dealt, mob)])
		check(mob._stun >= 0.9, "and the foe is held (%.2f s)" % mob._stun)
		if i < 2:
			check(mob.visual.scale.y < 0.6, "and pressed flat (%.2f)" % mob.visual.scale.y)
	check(palm.get_children().size() <= 7, "in few pieces (%d)" % palm.get_children().size())
	_run(field, node, float(beats[3][0]) + 0.1 - at)
	check(is_equal_approx(_took(dealt, mob), 1.0), "a lone foe takes the whole (%.3f)" % _took(dealt, mob))
	check(mob.hp < mob.max_hp and mob._stun >= 1.4 and mob.debuff_left("shred") > 7.5, "and is stunned, its armour broken")
	check(not is_instance_valid(node) or bool(node.gone), "the skill ends with its last blow")
	check(is_instance_valid(palm) and palm._leaving < 0.0, "the hand crumbles in its own time")
	_run(field, node, Palm.LIFE - Palm.BURST + 0.1)
	await _clean(field, "one foe")


## Twenty in the circle: every one is struck, whole.
func _crowd() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 20)
	var outside := _mob(field, hero, Vector3(0, 0, 19))
	await _grown()
	var node := _cast(hero, mobs[7])
	var dealt: Dictionary = node.dealt
	check(node.marked.size() == 20 and node.marked[0] == mobs[7].get_instance_id(), "all twenty, the target first (%d)" % node.marked.size())
	_run(field, node, Palm.PRESS + 0.15)
	var low := mobs.filter(func(m: Mob) -> bool: return m.visual.scale.y < 0.95).size()
	check(low > 0 and low <= FLAT, "%d of them are drawn flat, %d at most" % [low, FLAT])
	check(mobs.all(func(m: Mob) -> bool: return m._stun > 0.0), "but every one is held")
	_run(field, node, Palm.BURST - Palm.PRESS)
	check(dealt.size() == 20, "twenty are struck (%d)" % dealt.size())
	for mob in mobs:
		check(is_equal_approx(_took(dealt, mob), 1.0) and mob.hp < mob.max_hp, "each takes the whole (%.3f)" % _took(dealt, mob))
	check(outside.hp == outside.max_hp and outside._stun <= 0.0, "a foe out of reach is untouched")
	_run(field, node, Palm.LIFE - Palm.BURST + 0.1)
	await _wait(0.4)
	check(_upright(mobs), "and they all get up again (%s)" % str(mobs.map(func(m: Mob) -> Vector3: return m.visual.scale)))
	await _clean(field, "twenty foes")


## Another class's skill still picks its own number.
func _others_keep_their_cap() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 20)
	await _frames()
	var base := load("res://combat/chatur_ult/_chatur_ult.gd") as GDScript
	check(base.pick_foes(hero, true, mobs[3], mobs[3].global_position).size() == ChaturSkillData.MAX_FOES, "twelve for the others")
	check(base.pick_foes(hero, true, mobs[3], mobs[3].global_position, ChaturSkillData.max_foes(CLS)).size() == 20, "twenty for the priest")
	field.queue_free()
	await _frames()


func _death() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 5)
	await _frames()
	var node := _cast(hero, mobs[0])
	var dealt: Dictionary = node.dealt
	_run(field, node, Palm.PRESS + 0.1)
	var before := _took(dealt, mobs[1])
	mobs[1]._dead = true
	var freed := mobs[2]
	var freed_id := freed.get_instance_id()
	mobs.erase(freed)
	freed.free()
	_run(field, node, Palm.BURST - Palm.PRESS + 0.1)
	check(is_equal_approx(_took(dealt, mobs[1]), before), "the fallen is not struck again")
	check(is_equal_approx(float(dealt.get(freed_id, 0.0)), before), "nor one that is gone")
	for i in [0, 2, 3]:
		check(is_equal_approx(_took(dealt, mobs[i]), 1.0), "the others take the whole")
	_run(field, node, Palm.LIFE - Palm.BURST + 0.1)
	await _clean(field, "a foe that died")


## The caster falls; the hero changes map; it steps into a safe zone: before the hand lands
## and while it holds them down.
func _broken() -> void:
	for how in ["falls", "map", "safe"]:
		for at: float in [0.7, 2.3, 3.2]:
			var field := _field()
			var hero := _hero(field)
			var mobs := _ring(field, hero, 4)
			await _grown()
			var node: Variant = _cast(hero, mobs[0])
			var dealt: Dictionary = node.dealt
			_run(field, node, at)
			var before := dealt.duplicate()
			var hp: Array = mobs.map(func(m: Mob) -> int: return m.hp)
			match how:
				"falls": hero._dead = true
				"map": Game.current_zone = &"village"
				"safe": hero.safe_zone = true
			_run(field, node, STEP * 2.0)
			await _frames()
			check(not is_instance_valid(node), "%s at %.1f s: the cast ends" % [how, at])
			_run(field, null, 0.45)
			await _frames()
			check(_palm(field) == null, "%s at %.1f s: the hand fades at once" % [how, at])
			check(dealt == before and mobs.map(func(m: Mob) -> int: return m.hp) == hp, "%s at %.1f s: no blow falls after it" % [how, at])
			await _wait(0.4)
			check(_upright(mobs), "%s at %.1f s: nobody stays pressed flat" % [how, at])
			Game.current_zone = &"meadow"
			await _clean(field, "%s at %.1f s" % [how, at])


func _allies_and_foes() -> void:
	var skill := ClassData.find_skill(CLS, ID)
	# A companion.
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 14)
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3(0.3, 0, 0)
	await _frames()
	var node: Node = AscendUlt.script_for(skill).new()
	field.add_child(node)
	node.set_process(false)
	node.begin_ally(buddy, skill, mobs[0].global_position, mobs[0])
	var dealt: Dictionary = node.dealt
	check(_palm(field) != null and field.get_node_or_null("ChaturTint") == null, "a companion's hand comes too, without dimming the player's screen")
	_run(field, node, Palm.BURST + 0.1)
	check(dealt.size() == 14 and mobs.all(func(m: Mob) -> bool: return is_equal_approx(_took(dealt, m), 1.0) and m.hp < m.max_hp), "a companion's lands whole on every foe in reach (%d)" % dealt.size())
	_run(field, null, Palm.LIFE - Palm.BURST + 0.1)
	buddy.queue_free()
	await _frames()
	# A rival and a guild fighter, on the hero.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_profile()
	var copy: Dictionary = Game.profile.duplicate(true)
	var rival := Rival.new()
	rival.setup_rival({"member": {"class": String(CLS), "name": "QA", "level": 100}, "profile": copy, "look": {"gender": 0}, "difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}, Vector3(0, 0, -5), hero, "QA")
	var fighter := GuildFighter.new()
	fighter.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(0, 0, -5), "[QA]")
	for foe: Rival in [rival, fighter]:
		field.add_child(foe)
		foe.set_physics_process(false)
		foe.global_position = Vector3(0, 0, -5)
		await _frames()
		if foe is GuildFighter:
			foe._frozen = false
			foe.faithful = true
		else:
			foe.start_fight()
		Game.profile.hp = 1000000000
		node = AscendUlt.script_for(skill).new()
		field.add_child(node)
		node.set_process(false)
		node.begin_rival(foe, skill, hero.global_position, hero)
		dealt = node.dealt
		_run(field, node, Palm.BURST + 0.1)
		check(is_equal_approx(_took(dealt, hero), 1.0), "%s's lands whole on the hero (%s)" % [foe.get_class() if foe == rival else "a guild fighter", str(dealt.values())])
		_run(field, null, Palm.LIFE - Palm.BURST + 0.1)
		foe.queue_free()
		await _frames()
	await _clean(field, "companion, rival and guild fighter")


## The wind-up: a hand of light over the priest, that goes with it.
func _windup() -> void:
	var skill := ClassData.find_skill(CLS, ID)
	var field := _field()
	var hero := _hero(field)
	await _frames()
	var art := StarSkillArt.telegraph(hero, skill, Vector3(0, 0, 4), 0.8)
	check(art != null, "the wind-up is drawn")
	var kit: Node = null
	for child in field.get_children():
		if child is GodRangedKit:
			kit = child
	check(kit != null and kit.find_children("*", "MeshInstance3D", true, false).any(func(n: MeshInstance3D) -> bool: return n.mesh == Palm._mesh("hand")), "with a hand of its own")
	await _wait(2.4)
	await _clean(field, "wind-up")


## Nobody in reach: the hand comes down all the same and nothing breaks.
func _nobody() -> void:
	for level in [2, 0]:
		GameSettings.quality = level
		var field := _field()
		var hero := _hero(field)
		await _frames()
		var node := _cast(hero, null)
		check(node.marked.is_empty() and _palm(field) != null, "nobody there, but a hand (quality %d)" % level)
		_run(field, node, Palm.LIFE + 0.2)
		await _clean(field, "nobody, quality %d" % level)
	GameSettings.quality = 2
