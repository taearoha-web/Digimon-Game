extends Node3D
## จอมเวทย์ร่ม's greatest skills do what their descriptions say:
##   the five star skills     art of their own (their contacts: star_expansion_test)
##   หมื่นร่มพิทักษ์สวรรค์ (★500)      every foe within 12 m: stun 2.5 s, armour -25%, weakness 20%,
##                            shares that add up to 1; no foe outside; the same for an AI
##   บุปผาไม่โรยรา, ฉัตรหยก      every key of the buffs on hero, companion and guild fighter
##   ผีเสื้อแก้วพันตัว (จตุรเทพ)   its five blows add up to 1 (all of it: chatur_butterfly_test)
## and every piece of art is gone afterwards.
##   godot --headless --path . res://tests/integration/parasol_star_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"parasol"
const ULT := "myriad_parasol_heaven"
const BUFF := "undying_blossom"
const CHATUR := "chatur_mekhala"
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
	_plans()
	await _ult()
	await _chatur()
	await _buffs()
	Game.has_profile = false
	print("PARASOL STARS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _profile() -> void:
	Game.new_profile(CLS, "Parasol QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.hp = 100000
	Game.profile.mp = 100000


func _hero(field: Node3D) -> Hero:
	_profile()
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
	mob.hp = 1000000000
	mob.max_hp = mob.hp
	return mob


func _fighter(field: Node3D, team: int, at: Vector3, hero: Node3D, faithful: bool) -> GuildFighter:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var f := GuildFighter.new()
	f.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), team, hero, at, "[QA]")
	field.add_child(f)
	f.set_physics_process(false)
	f.global_position = at
	f._frozen = false
	f.faithful = faithful
	f._guard_until = 0
	return f


func _buddy(hero: Hero, field: Node3D) -> Companion:
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3(2, 0, 0)
	return buddy


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _run(node: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds and is_instance_valid(node) and not bool(node.get("gone")):
		node._process(STEP)
		t += STEP


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _plans() -> void:
	for id in ["petal_blizzard", "thousand_petal_lance", "jade_canopy", "sky_of_umbrellas", BUFF]:
		check(StarSignature.script_for(id) != null, "%s has its own art" % id)
	for id in ["rain_goddess_parasol", ULT, CHATUR]:
		check(GodSkillArt.signature(id) != null, "%s has its own art" % id)
	check(AscendUlt.script_for(ClassData.find_skill(CLS, ULT)) != null, "the ultimate plays its own script")
	check(AscendUlt.script_for(ClassData.find_skill(CLS, CHATUR)) != null, "the จตุรเทพ skill plays its own script")


func _leftovers(field: Node3D, note: String) -> void:
	await _wait(4.4)
	var left := []
	for child in field.get_children():
		if child is GodRangedKit or child is CanvasLayer:
			left.append(String(child.name))
	check(left.is_empty(), "%s: the art is freed (%s)" % [note, ", ".join(left)])


func _ult() -> void:
	var skill := ClassData.find_skill(CLS, ULT)
	var script := load(AscendUlt.SCRIPTS[ULT])
	check(is_equal_approx(script.LIGHT + script.BURST, 1.0), "the ultimate's shares make one whole")
	check(skill.fx.stun == script.STUN and skill.fx.shred == script.SHRED and skill.fx.weaken == script.WEAKEN, "the blows carry the skill's own stun, armour break and weakness")
	var field := _field()
	var hero := _hero(field)
	var near := [_mob(field, hero, Vector3(0, 0, 3)), _mob(field, hero, Vector3(9, 0, 5)), _mob(field, hero, Vector3(-11.5, 0, 0))]
	var far := _mob(field, hero, Vector3(0, 0, 18))
	await _frames()
	var node := AscendUlt.hero_cast(hero, skill, near[0].global_position, near[0])
	node.set_process(false)
	check(node.marked.size() == 3, "three foes stand within 12 m (%d)" % node.marked.size())
	_run(node, script.FIRE_AT + 0.05)
	for mob: Mob in near:
		check(mob._stun >= 2.4, "the rays stun for 2.5 s (%.2f)" % mob._stun)
		check(is_equal_approx(mob._weaken, 0.2) and mob._weaken_time > 7.5, "and weaken 20%% for 8 s (%.2f, %.1f s)" % [mob._weaken, mob._weaken_time])
	var dealt: Dictionary = node.dealt
	_run(node, 2.0)
	for mob: Mob in near:
		check(mob.debuff_left("shred") > 7.5, "the bloom breaks armour for 8 s")
		check(mob.hp < mob.max_hp, "and hurts")
		check(is_equal_approx(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "one whole blow a foe (%s)" % str(dealt.get(mob.get_instance_id())))
	check(far.hp == far.max_hp and far._stun == 0.0, "a foe 18 m away is untouched")
	await _leftovers(field, "ultimate")
	# An AI casts it on the hero's side.
	var foe := _fighter(field, GuildFighter.TEAM_ENEMY, Vector3(0, 0, -4), hero, true)
	await _frames()
	var ai: Node = script.new()
	field.add_child(ai)
	ai.begin_rival(foe, skill, hero.global_position, hero)
	ai.set_process(false)
	var ai_dealt: Dictionary = ai.dealt
	_run(ai, 2.5)
	await _wait(3.6)
	check(not ai_dealt.is_empty() and is_equal_approx(float(ai_dealt.values()[0]), 1.0), "a guild fighter's cast lands whole too (%s)" % str(ai_dealt.values()))
	# Freed mid-cast: the sky goes with the caster.
	var again := AscendUlt.hero_cast(hero, skill, near[0].global_position, near[0])
	again.set_process(false)
	_run(again, 0.5)
	hero.safe_zone = true
	_run(again, 0.1)
	await _frames()
	check(not is_instance_valid(again), "leaving the fight ends the cast")
	var sky := 0
	for child in field.get_children():
		if String(child.name).begins_with("Myriad"):
			sky += 1
	check(sky == 0, "and folds the sky at once (%d left)" % sky)
	field.queue_free()
	await _frames()


func _chatur() -> void:
	var skill := ClassData.find_skill(CLS, CHATUR)
	var field := _field()
	var hero := _hero(field)
	var mobs := [_mob(field, hero, Vector3(0, 0, 3)), _mob(field, hero, Vector3(6, 0, -5))]
	await _frames()
	var node := AscendUlt.hero_cast(hero, skill, mobs[0].global_position, mobs[0])
	node.set_process(false)
	var dealt: Dictionary = node.dealt
	var beats: Array = ChaturSkillData.beats(CLS)
	_run(node, float(beats[0][0]) + 0.05)
	check(is_equal_approx(float(dealt.get(mobs[0].get_instance_id(), 0.0)), float(beats[0][1])), "the first pulse at %.2f s" % float(beats[0][0]))
	_run(node, float(beats.back()[0]) + node.linger())
	for mob: Mob in mobs:
		check(is_equal_approx(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "the pulses and the two bursts make one whole (%s)" % str(dealt.get(mob.get_instance_id())))
		check(mob._stun >= 1.9 and mob.debuff_left("shred") > 7.5, "the shatter stuns 2 s and breaks armour 8 s (%.2f)" % mob._stun)
	await _leftovers(field, "จตุรเทพ")
	field.queue_free()
	await _frames()


func _entry(list: Array, id: String) -> Dictionary:
	for b in list:
		if String((b as Dictionary).get("skill_id", "")) == id and int(b.until) > Time.get_ticks_msec():
			return b
	return {}


func _buffs() -> void:
	var field := _field()
	var hero := _hero(field)
	var buddy := _buddy(hero, field)
	await _frames()
	for id in [BUFF, "jade_canopy"]:
		var skill := ClassData.find_skill(CLS, id)
		var buff: Dictionary = skill.fx.buff
		hero._buffs.clear()
		buddy._book.buffs.clear()
		hero.refresh_stats()
		var plain: Dictionary = hero.stats.duplicate()
		hero._cast_until = 0
		hero.cooldowns.clear()
		Game.profile.mp = 99999
		hero._cast_now(skill)
		await _wait(1.6)
		var entry := _entry(hero._buffs, id)
		check(not entry.is_empty() and int(entry.get("until", 0)) - Time.get_ticks_msec() > 55000, "%s: a minute on the hero" % id)
		check(_entry(buddy._book.buffs, id).is_empty(), "%s: the caster only" % id)
		hero.refresh_stats()
		check(absf(float(hero.stats.atk) / float(plain.atk) - (1.0 + float(buff.atk))) < 0.02, "%s: hero ATK rises (x%.2f)" % [id, float(hero.stats.atk) / float(plain.atk)])
		check(is_equal_approx(minf(float(plain.dodge) + float(buff.dodge), HeroStats.MAX_DODGE), float(hero.stats.dodge)), "%s: hero dodge +%d%%" % [id, int(round(float(buff.dodge) * 100.0))])
		if buff.has("crit"):
			check(is_equal_approx(float(plain.crit) + float(buff.crit), float(hero.stats.crit)), "%s: hero crit %.3f -> %.3f" % [id, float(plain.crit), float(hero.stats.crit)])
		if buff.has("def"):
			check(float(hero.stats.def) > float(plain.def), "%s: hero DEF rises" % id)
		if buff.has("guard"):
			check(BuffBook.absorb(hero._buffs, 1000, 0.0) == 850, "%s: hero takes 15%% less" % id)
		if buff.has("regen"):
			var max_hp := int(hero.stats.max_hp)
			Game.profile.hp = max_hp / 2
			AscendBuffsB.tick(hero, 1.0)
			check(absi(int(Game.profile.hp) - max_hp / 2 - int(ceil(max_hp * 0.005))) <= 1, "%s: hero regenerates 0.5%% a second" % id)
		var halo := hero.get_node_or_null("ParasolHalo_" + id)
		check(halo != null and halo.visible, "%s: its sign stays on the hero" % id)
		# A companion.
		buddy._book.buffs.clear()
		var atk := buddy._buffed_atk()
		buddy._book.add(buff, skill.color, String(skill.name), false, id)
		check(is_equal_approx(buddy._book.total("dodge"), float(buff.dodge)), "%s: the companion's dodge" % id)
		check(is_equal_approx(buddy._buffed_atk(), atk * (1.0 + float(buff.atk))), "%s: the companion's ATK" % id)
		var hits := 0
		seed(11)
		buddy.stats["dodge"] = 0.0
		for i in 1500:
			buddy.hp = buddy.max_hp
			buddy.take_damage(10.0)
			hits += 1 if buddy.hp < buddy.max_hp else 0
		var rate := 1.0 - float(hits) / 1500.0
		check(absf(rate - float(buff.dodge)) < 0.03, "%s: the companion dodges %.1f%%" % [id, rate * 100.0])
		if buff.has("regen"):
			buddy.hp = buddy.max_hp / 2
			AscendBuffsB.tick(buddy, 1.0)
			check(buddy.hp > buddy.max_hp / 2, "%s: the companion regenerates" % id)
		# A guild fighter playing a real character, and an ordinary one.
		for faithful in [true, false]:
			var f := _fighter(field, GuildFighter.TEAM_ALLY, Vector3(30, 0, 0), hero, faithful)
			await _frames()
			f._resolve(skill, null, Vector3.ZERO)
			check(not _entry(f._buff_art.buffs, id).is_empty(), "%s: the fighter has it" % id)
			f._tick_status(0.0001)
			check(is_equal_approx(f._atk_boost, 1.0 + float(buff.atk)), "%s: fighter ATK x%.2f" % [id, f._atk_boost])
			if faithful:
				f._restack_buffs()
				check(is_equal_approx(f._buff_dodge, float(buff.dodge)) and is_equal_approx(f._buff_crit, float(buff.get("crit", 0.0))), "%s: a player's own fighter counts crit and dodge" % id)
			if buff.has("regen"):
				f.hp = f.max_hp / 2
				f._tick_status(1.0)
				check(f.hp > f.max_hp / 2, "%s: the fighter regenerates" % id)
			f.queue_free()
			await _frames()
		# The sign leaves with the buff.
		for b in hero._buffs:
			b["until"] = 0
		await _wait(1.0)
		check(hero.get_node_or_null("ParasolHalo_" + id) == null, "%s: the sign leaves with the buff" % id)
	field.queue_free()
	await _frames()
