extends Node3D
## ล็อกเป้าจากฟ้า, the gunslinger's จตุรเทพ skill, does what its description says:
##   four blows at most, their shares one whole, the last the biggest
##   one foe and a pack of twelve each take the whole; of twenty foes twelve are struck, the
##   target first, then the nearest
##   a foe that dies loses its sight and nobody else anything; a caster that falls, or a
##   change of map, ends it all at once
##   the same from a companion and a guild fighter; nothing is left on the field afterwards
##   its Thai text agrees with the numbers
##   godot --headless --path . res://tests/integration/chatur_missiles_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"gunslinger"
const ID := "chatur_thunderbolt"
const SkyLock := preload("res://combat/chatur_ult/_sky_lock.gd")
const SkyGuns := preload("res://combat/chatur_ult/_sky_guns.gd")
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
	await _pack()
	await _crowd()
	await _death()
	await _broken()
	await _others()
	await _windup()
	await _nobody()
	Game.has_profile = false
	print("CHATUR MISSILES: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _hero(field: Node3D) -> Hero:
	Game.new_profile(CLS, "Missiles QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.mp = 100000
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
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


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## A cast by [param hero], its clock in the test's hands.
func _cast(hero: Hero, target: Mob) -> Node:
	var skill := ClassData.find_skill(CLS, ID)
	var node := AscendUlt.hero_cast(hero, skill, target.global_position if target else hero.global_position, target)
	node.set_process(false)
	return node


func _sky(field: Node3D) -> Node3D:
	for child in field.get_children():
		if child.get_script() == SkyLock and not child.is_queued_for_deletion():
			return child
	return null


## Runs the skill and what it draws together.
func _run(field: Node3D, node: Node, seconds: float) -> void:
	var sky := _sky(field)
	if sky:
		sky.set_process(false)
	var t := 0.0
	while t < seconds:
		if is_instance_valid(node) and not bool(node.get("gone")):
			node._process(STEP)
		if is_instance_valid(sky) and not sky.is_queued_for_deletion():
			sky._process(STEP)
		t += STEP


func _shares(node: Node) -> Dictionary:
	return node.dealt


## Nothing of the skill stands on [param field], and none of its effects is still counted.
func _clean(field: Node3D, note: String) -> void:
	await _wait(0.1)
	var left := []
	for child in field.get_children():
		if child.get_script() in [SkyLock, SkyGuns] or child is CanvasLayer or child is GodRangedKit or child is MultiMeshInstance3D:
			left.append(String(child.name))
	check(left.is_empty(), "%s: nothing is left on the field (%s)" % [note, ", ".join(left)])
	for i in 60:
		if VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}:
			break
		await _wait(0.1)
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "%s: no effect is still counted (%s)" % [note, str(VfxBudget.counters())])
	field.queue_free()
	await _frames()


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
	check(beats.size() <= 4 and ordered, "four blows at most, in order")
	check(is_equal_approx(float(beats.back()[1]), biggest) and biggest > 0.5, "the last is the biggest")
	check(AscendUlt.script_for(ClassData.find_skill(CLS, ID)) != null, "it plays its own script")
	check(GodSkillArt.signature(ID) != null and StarSkillArt.handles(ClassData.find_skill(CLS, ID)), "and its own wind-up")


## The name and the words, against the numbers.
func _words() -> void:
	check(ChaturSkillData.NAMES[CLS] == "ล็อกเป้าจากฟ้า", "its name")
	check(String(ClassData.find_skill(CLS, ID).name) == ChaturSkillData.NAMES[CLS], "the skill bears it")
	var text := ChaturSkillData.desc(CLS)
	var beats := ChaturSkillData.beats(CLS)
	var fx: Array = ChaturSkillData.FX[CLS]
	var small: Dictionary = fx[int(beats[0][2])]
	var great: Dictionary = fx[int(beats.back()[2])]
	for want: String in [
		"%d เมตร" % int(ChaturSkillData.REACH),
		"%d ตัว" % ChaturSkillData.MAX_FOES,
		"%d ระลอก" % (beats.size() - 1),
		"ระลอกละ %d%%" % roundi(float(beats[0][1]) * 100.0),
		"%d%% ของพลังสกิล" % roundi(float(beats.back()[1]) * 100.0),
		"ช้าลง %d วิ" % int(small.slow),
		"มึน %d วิ" % int(great.stun),
		"เกราะแตก %d%% นาน %d วิ" % [roundi(float(great.shred[0]) * 100.0), int(great.shred[1])],
	]:
		check(want in text, "its words say '%s': %s" % [want, text])
	for beat: Array in beats.slice(0, -1):
		check(is_equal_approx(float(beat[1]), float(beats[0][1])) and beat[2] == beats[0][2], "every ripple is the same")
	check(small.size() == 1 and great.size() == 2, "and leave no effect unsaid")
	for old in ["อสนีบาตพิฆาตสวรรค์", "เทพอสนี", "ผนึก"]:
		check(not old in text and not old in String(ChaturSkillData.SCENES[CLS]), "nothing of the old skill in it (%s)" % old)


func _one() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 5))
	await _frames()
	var node := _cast(hero, mob)
	var dealt := _shares(node)
	var key := mob.get_instance_id()
	var beats := ChaturSkillData.beats(CLS)
	check(_sky(field) != null, "its picture stands on the field")
	check(_sky(field).draws <= 8, "in eight draws at most (%d)" % _sky(field).draws)
	_run(field, node, float(beats[0][0]) - 0.1)
	check(dealt.is_empty() and mob.hp == mob.max_hp, "nobody is hurt before the first rocket lands")
	_run(field, node, 0.15)
	check(is_equal_approx(float(dealt.get(key, 0.0)), float(beats[0][1])), "the first ripple's share (%s)" % str(dealt.get(key)))
	check(mob._stun <= 0.0, "a ripple does not stun")
	_run(field, node, float(beats.back()[0]) - float(beats[0][0]))
	check(is_equal_approx(float(dealt.get(key, 0.0)), 1.0), "a lone foe takes the whole (%s)" % str(dealt.get(key)))
	check(mob.hp < mob.max_hp and mob._stun >= 1.8 and mob.debuff_left("shred") > 7.5, "and is stunned, its armour broken")
	check(not is_instance_valid(node) or bool(node.gone), "the skill ends with its last blow")
	var sky := _sky(field)
	check(sky != null, "its smoke outlives it")
	_run(field, node, SkyLock.AFTER + 0.2)
	await _clean(field, "one foe")


## [param n] foes in rings, the nearest 2.5 m away, every one inside the reach.
func _ring(field: Node3D, hero: Hero, n: int) -> Array[Mob]:
	var out: Array[Mob] = []
	for i in n:
		var a := TAU * float(i) * 0.618
		out.append(_mob(field, hero, Vector3(cos(a), 0, sin(a)) * (2.5 + 9.0 * float(i) / float(maxi(n - 1, 1)))))
	return out


func _pack() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 12)
	await _frames()
	var node := _cast(hero, mobs[0])
	var dealt := _shares(node)
	check(_sky(field).draws <= 8, "a pack costs no more draws (%d)" % _sky(field).draws)
	_run(field, node, ChaturSkillData.ends_at(CLS) + 0.1)
	check(dealt.size() == 12, "all twelve are struck (%d)" % dealt.size())
	for mob in mobs:
		check(is_equal_approx(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "one of twelve takes the whole too (%s)" % str(dealt.get(mob.get_instance_id())))
		check(mob.hp < mob.max_hp and mob._stun >= 1.8, "and is hurt and stunned")
	_run(field, node, SkyLock.AFTER + 0.2)
	await _clean(field, "twelve foes")


func _crowd() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 20)
	var outside := _mob(field, hero, Vector3(0, 0, 19))
	await _frames()
	# The target is the farthest but one: it comes before the nearest all the same.
	var target := mobs[18]
	var node := _cast(hero, target)
	var dealt := _shares(node)
	check(node.marked.size() == ChaturSkillData.MAX_FOES and node.marked[0] == target.get_instance_id(), "twelve of twenty, the target first")
	for i in 11:
		check(node.marked[i + 1] == mobs[i].get_instance_id(), "then the nearest, in order (%d)" % i)
	_run(field, node, ChaturSkillData.ends_at(CLS) + 0.1)
	var struck := mobs.filter(func(m: Mob) -> bool: return m.hp < m.max_hp)
	check(struck.size() == 12 and target in struck, "twelve are hurt, the target too (%d)" % struck.size())
	for i in range(11, 20):
		check(i == 18 or not mobs[i] in struck, "number %d is out of its twelve" % (i + 1))
	check(outside.hp == outside.max_hp, "a foe out of reach is untouched")
	for key in dealt:
		check(is_equal_approx(float(dealt[key]), 1.0), "each takes the whole")
	_run(field, node, SkyLock.AFTER + 0.2)
	await _clean(field, "twenty foes")


## A foe dies, another is taken off the field in the middle of it.
func _death() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 5)
	await _frames()
	var node := _cast(hero, mobs[0])
	var dealt := _shares(node)
	var sky := _sky(field)
	_run(field, node, 2.1)
	mobs[1]._dead = true
	mobs[2].free()
	var before := float(dealt[mobs[1].get_instance_id()])
	_run(field, node, 0.05)
	check(sky._feet[1].w <= sky.clock and sky._feet[2].w <= sky.clock, "their sights break at once")
	check(sky._feet[0].w > sky.clock and sky._feet[3].w > sky.clock, "the others stay")
	_run(field, node, 1.0)
	check(is_equal_approx(float(dealt[mobs[1].get_instance_id()]), before), "the fallen is not struck again")
	for i in [0, 3, 4]:
		check(is_equal_approx(float(dealt[mobs[i].get_instance_id()]), 1.0), "the others take the whole")
	mobs[1]._dead = false
	_run(field, node, SkyLock.AFTER + 0.2)
	await _clean(field, "a foe that died")


## The caster falls; the hero changes map; it steps into a safe zone.
func _broken() -> void:
	for how in ["falls", "map", "safe"]:
		var field := _field()
		var hero := _hero(field)
		var mobs := _ring(field, hero, 4)
		await _frames()
		var node := _cast(hero, mobs[0])
		var dealt := _shares(node)
		_run(field, node, 2.3)
		var before := dealt.duplicate()
		var hp: Array = mobs.map(func(m: Mob) -> int: return m.hp)
		match how:
			"falls": hero._dead = true
			"map": Game.current_zone = &"village"
			"safe": hero.safe_zone = true
		_run(field, node, 0.4)
		await _frames()
		check(not is_instance_valid(node), "%s: the cast ends" % how)
		check(dealt == before and mobs.map(func(m: Mob) -> int: return m.hp) == hp, "%s: no blow falls after it" % how)
		check(_sky(field) == null, "%s: the sights and the storm go with it at once" % how)
		Game.current_zone = &"meadow"
		await _clean(field, how)


func _others() -> void:
	var skill := ClassData.find_skill(CLS, ID)
	# A companion.
	var field := _field()
	var hero := _hero(field)
	var mobs := _ring(field, hero, 3)
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3(2, 0, 0)
	await _frames()
	var node: Node = AscendUlt.script_for(skill).new()
	field.add_child(node)
	node.set_process(false)
	node.begin_ally(buddy, skill, mobs[0].global_position, mobs[0])
	var dealt := _shares(node)
	check(_sky(field) != null and _sky(field)._storm == null and _sky(field)._dusk == null, "a companion's is leaner: no storm, no dimmed day")
	_run(field, node, ChaturSkillData.ends_at(CLS) + 0.1)
	check(dealt.size() == 3 and mobs.all(func(m: Mob) -> bool: return is_equal_approx(float(dealt.get(m.get_instance_id(), 0.0)), 1.0) and m.hp < m.max_hp), "a companion's cast lands whole on each")
	_run(field, node, SkyLock.AFTER + 0.2)
	buddy.queue_free()
	await _frames()
	# A guild fighter, on the hero.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var foe := GuildFighter.new()
	foe.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(0, 0, -5), "[QA]")
	field.add_child(foe)
	foe.set_physics_process(false)
	foe.global_position = Vector3(0, 0, -5)
	foe._frozen = false
	foe.faithful = true
	await _frames()
	hero.stats.dodge = 0.0
	node = AscendUlt.script_for(skill).new()
	field.add_child(node)
	node.set_process(false)
	node.begin_rival(foe, skill, hero.global_position, hero)
	dealt = _shares(node)
	_run(field, node, ChaturSkillData.ends_at(CLS) + 0.1)
	check(is_equal_approx(float(dealt.get(hero.get_instance_id(), 0.0)), 1.0), "a guild fighter's lands whole on the hero (%s)" % str(dealt.values()))
	_run(field, node, SkyLock.AFTER + 0.2)
	foe.queue_free()
	await _clean(field, "companion and guild fighter")


## The guns of the wind-up: they come with it, fire, and leave; broken off, they go.
func _windup() -> void:
	var skill := ClassData.find_skill(CLS, ID)
	for broken in [false, true]:
		var field := _field()
		var hero := _hero(field)
		await _frames()
		var art := StarSkillArt.telegraph(hero, skill, Vector3(0, 0, 4), 1.5)
		check(art != null, "the wind-up is drawn")
		var guns: Node3D = null
		for child in field.get_children():
			if child.get_script() == SkyGuns:
				guns = child
		check(guns != null, "two guns over the gunslinger")
		if guns == null:
			continue
		guns.set_process(false)
		for i in 60:
			guns._process(STEP)
		check(is_instance_valid(guns) and guns._gone < 0.0, "they stay through the wind-up")
		if broken:
			hero._dead = true
			for i in 24:
				guns._process(STEP)
		else:
			for i in 150:
				if is_instance_valid(guns) and not guns.is_queued_for_deletion():
					guns._process(STEP)
		await _frames()
		check(not is_instance_valid(guns), "and leave (%s)" % ("the caster fell" if broken else "after the last rocket"))
		await _wait(1.6)
		await _clean(field, "wind-up")


## Nobody in reach: the rockets fall all the same and nothing breaks.
func _nobody() -> void:
	var field := _field()
	var hero := _hero(field)
	await _frames()
	var node := _cast(hero, null)
	check(node.marked.is_empty() and _sky(field) != null, "no mark, but a salvo")
	_run(field, node, ChaturSkillData.ends_at(CLS) + SkyLock.AFTER + 0.3)
	await _clean(field, "nobody")
