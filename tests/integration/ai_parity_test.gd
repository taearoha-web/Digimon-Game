extends Node3D
## One standard for the AI and the player (the owner's rule): a faithful AI fighter (the
## player's own other character, Rival.faithful) resolves a skill as the hero does.
##   - fan, chain, single and burst on the same lone target: the same blows at the same
##     multipliers (per hit, the hero's Hero._resolve_now; the AI no longer piles a fan's
##     or a chain's hits on one target), and the same damage on average;
##   - with a crowd in reach a fan shoots each foe once and a chain jumps 15% weaker per
##     link, as the hero's; a converging fan (the Dark Lord's ravens) sends every shot to a
##     lone target on both sides;
##   - a faithful fighter dodges by its own sheet, under the hero's cap (HeroStats.MAX_DODGE);
##     an ordinary AI keeps its rank's fixed dodge;
##   - the hero's auto casts an area-round-self skill (burst) at a lone foe inside its ring
##     and never on empty air; the AI scores it by the same ring.
##   godot --headless --path . res://tests/integration/ai_parity_test.tscn
const ATK := 1000.0
const ROLLS := 40
const TestHero := preload("res://tests/integration/test_hero.gd")
var checks := 0
var failures := 0


class RecHero:
	extends Hero
	## Per struck mob: the multipliers of the hero's skill hits (before HeroStats.SKILL_POWER;
	## a Dark Lord's raven strikes, which carry no skill, are left out).
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		if not skill.is_empty():
			var key := mob.get_instance_id()
			var list: Array = log.get(key, [])
			list.append(mult)
			log[key] = list
		super._deal(mob, mult, color, vfx, melee, skill)


class RecRival:
	extends Rival
	## Per struck victim: the multipliers of the AI's hits (SKILL_POWER and rank included).
	var log := {}
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		var key := victim.get_instance_id()
		var list: Array = log.get(key, [])
		list.append(mult)
		log[key] = list
		super._hit(victim, mult, color, fx)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 0
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	# fan / chain / single (melee and projectile) / burst, at a star rank, and a converging fan.
	for pair in [[&"warrior", "divine_piercing"], [&"warrior", "piercing"], [&"warrior", "gladiator"],
			[&"warrior", "sword_blast"], [&"warrior", "grand_cross"], [&"darklord", "birds"]]:
		await _lone(pair[0], pair[1])
	await _crowd()
	await _dodge()
	await _auto_burst()
	Game.has_profile = false
	print("AI PARITY: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## A Lv.100 Ascension build of `cls`, no gear (no set bonuses), every skill of the test at ★3.
func profile(cls: StringName) -> void:
	Game.new_profile(cls, "Parity QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": 0, "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {}
	# The books its level reaches read and their stat needs met (SkillBook).
	TestHero.ready_skills()
	for skill in JobData.resolve(cls, JobData.ASCEND_ADV).skills:
		Game.profile.skills[ClassData.rank_id(skill)] = 3
	Game.profile.hp = 1000000000
	Game.profile.mp = 1000000


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _hero(field: Node3D, at := Vector3.ZERO) -> RecHero:
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = at
	_level_hero(hero)
	return hero


## The hero's numbers made plain: the same ATK as the AI's, no crit, no dodge, no defence.
func _level_hero(hero: Hero) -> void:
	hero.refresh_stats()
	hero.stats["atk"] = ATK
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	hero.stats["def"] = 0.0
	hero.stats["max_hp"] = 2000000000
	hero._invulnerable_until = 0
	Game.profile.hp = 2000000000


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 2000000000
	mob.max_hp = mob.hp
	mob.stats["def"] = 0.0
	return mob


func _rival(field: Node3D, hero: Hero, cls: StringName, at: Vector3, faithful := true) -> RecRival:
	var p: Dictionary = Game.profile.duplicate(true)
	var info := {"member": {"class": String(cls), "name": "AI QA", "level": 100}, "profile": p, "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": faithful}
	var rival := RecRival.new()
	rival.setup_rival(info, at, hero, "QA")
	field.add_child(rival)
	rival.global_position = at
	rival.set_physics_process(false)
	rival.start_fight()
	rival.rstats["atk"] = ATK
	rival.rstats["crit"] = 0.0
	rival._dodge = 0.0
	return rival


func _companion(field: Node3D, hero: Hero, index: int, at: Vector3) -> Companion:
	var c := Companion.new()
	c.setup({"name": "Mate %d" % index, "class": &"warrior", "level": 100, "stars": 0, "stance": "follow"}, index, hero, field)
	field.add_child(c)
	c.set_physics_process(false)
	c.set_process(false)
	c.global_position = at
	c.stats["dodge"] = 0.0
	return c


static func _sum(list: Array) -> float:
	var s := 0.0
	for v in list:
		s += float(v)
	return s


static func _scaled(list: Array, k: float) -> Array:
	var out: Array = []
	for v in list:
		out.append(snappedf(float(v) * k, 0.0001))
	return out


## The skill cast ROLLS times by the hero on a lone dummy and by a faithful AI on the lone
## hero: the same hits at the same multipliers, and the same damage within the variance.
func _lone(cls: StringName, id: String) -> void:
	profile(cls)
	var raw := ClassData.find_skill(cls, id)
	check(not raw.is_empty(), "%s exists" % id)
	if raw.is_empty():
		return
	var shape := String(raw.shape)
	# The hero on a lone monster.
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 2.0))
	hero.set_target(mob)
	await _frames()
	_level_hero(hero)
	var skill := hero._ranked(raw)
	var hp0 := mob.hp
	for i in ROLLS:
		hero._resolve_now(skill, mob, mob.global_position)
	await _wait(1.0)
	var hero_hits: Array = hero.log.get(mob.get_instance_id(), [])
	var hero_dmg := float(hp0 - mob.hp) / float(ROLLS)
	var hero_rank := hero.rank_mult(raw)
	field.queue_free()
	await _frames(3)
	# A faithful AI of the same build on the lone hero.
	field = _field()
	hero = _hero(field)
	var rival := _rival(field, hero, cls, Vector3(0, 0, 2.0))
	await _frames()
	_level_hero(hero)
	rival.rstats["atk"] = ATK
	var rskill := rival._ranked(raw)
	var before := int(Game.profile.hp)
	for i in ROLLS:
		rival._resolve(rskill, hero, hero.global_position)
	await _wait(1.0)
	var ai_hits: Array = rival.log.get(hero.get_instance_id(), [])
	var ai_dmg := float(before - int(Game.profile.hp)) / float(ROLLS)
	check(is_equal_approx(hero_rank, SkillRank.power(rival.skill_rank(raw))), "%s: the same star rank on both sides" % id)
	# The AI's multipliers carry HeroStats.SKILL_POWER (the hero's _deal applies it inside).
	var ai_as_hero := _scaled(ai_hits, 1.0 / HeroStats.SKILL_POWER)
	var hero_list := _scaled(hero_hits, 1.0)
	check(hero_list.size() > 0 and ai_as_hero == hero_list, "%s (%s): the same blows on a lone target (hero %d hits %s, AI %d hits %s)" % [id, shape, hero_list.size(), hero_list.slice(0, 3), ai_as_hero.size(), ai_as_hero.slice(0, 3)])
	check(hero_dmg > 0.0 and absf(ai_dmg - hero_dmg) <= hero_dmg * 0.04, "%s (%s): the same damage on a lone target (hero %.0f, AI %.0f a cast)" % [id, shape, hero_dmg, ai_dmg])
	if shape in ["fan", "chain"] and not bool(raw.get("converge", false)):
		check(hero_list.size() == ROLLS, "%s: one blow a cast on a lone target, as the hero's (%d)" % [id, hero_list.size()])
	if bool(raw.get("converge", false)):
		check(hero_list.size() == ROLLS * int(skill.hits) and ai_as_hero.size() == ROLLS * int(rskill.hits), "%s: a converging fan sends every shot to a lone target on both sides" % id)
	field.queue_free()
	await _frames(3)


## A crowd in reach: an AI's fan shoots each foe once, its chain jumps 15% weaker per link.
func _crowd() -> void:
	profile(&"warrior")
	var field := _field()
	var hero := _hero(field)
	var a := _companion(field, hero, 0, Vector3(1.5, 0, 0))
	var b := _companion(field, hero, 1, Vector3(-1.5, 0, 0))
	var rival := _rival(field, hero, &"warrior", Vector3(0, 0, 3.0))
	await _frames()
	_level_hero(hero)
	var fan := rival._ranked(ClassData.find_skill(&"warrior", "divine_piercing"))
	var m := float(fan.mult) * HeroStats.SKILL_POWER * SkillRank.power(rival.skill_rank(fan))
	rival._resolve(fan, hero, hero.global_position)
	await _wait(0.8)
	var counts := [rival.log.get(hero.get_instance_id(), []).size(), rival.log.get(a.get_instance_id(), []).size(), rival.log.get(b.get_instance_id(), []).size()]
	check(counts == [1, 1, 1], "a fan spreads over the crowd in reach, one shot each (%s)" % [counts])
	check(is_equal_approx(_sum(rival.log.get(a.get_instance_id(), [])), m), "each shot at the full multiplier")
	rival.log.clear()
	var chain := rival._ranked(ClassData.find_skill(&"warrior", "piercing"))
	var c := float(chain.mult) * HeroStats.SKILL_POWER * SkillRank.power(rival.skill_rank(chain))
	rival._resolve(chain, hero, hero.global_position)
	await _frames()
	var links := [_sum(rival.log.get(hero.get_instance_id(), [])) / c, _sum(rival.log.get(a.get_instance_id(), [])) / c, _sum(rival.log.get(b.get_instance_id(), [])) / c]
	links.sort()
	check(absf(links[2] - 1.0) < 0.001 and absf(links[1] - 0.85) < 0.001 and absf(links[0] - 0.7225) < 0.001, "a chain strikes the target, then the next ones 15%% weaker each (%s)" % [links])
	field.queue_free()
	await _frames(3)


## A faithful fighter's dodge is its sheet's (the hero's for the same save, capped the same);
## an ordinary AI's is its rank's.
func _dodge() -> void:
	profile(&"archer")
	Game.profile.attrs["dex"] = 200
	var field := _field()
	var hero := _hero(field)
	hero.refresh_stats()
	var sheet := HeroStats.compute(Game.profile)
	var setup_dodge := RecRival.new()
	setup_dodge.setup_rival({"member": {"class": "archer", "name": "D", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": true}, Vector3.ZERO, hero, "QA")
	check(float(sheet.dodge) > 0.18, "the test build dodges more than the old fixed 18%% (%.3f)" % float(sheet.dodge))
	check(is_equal_approx(setup_dodge._dodge, float(sheet.dodge)) and is_equal_approx(setup_dodge._dodge, float(hero.stats.dodge)), "a faithful fighter dodges by its sheet, as the hero (AI %.3f, sheet %.3f, hero %.3f)" % [setup_dodge._dodge, float(sheet.dodge), float(hero.stats.dodge)])
	setup_dodge._buff_dodge = 0.5
	check(is_equal_approx(setup_dodge.dodge_now(), HeroStats.MAX_DODGE), "its dodge buffs stack under the hero's cap (%.3f)" % setup_dodge.dodge_now())
	setup_dodge.free()
	Game.profile.attrs["dex"] = 600
	var capped := RecRival.new()
	capped.setup_rival({"member": {"class": "archer", "name": "D", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": true}, Vector3.ZERO, hero, "QA")
	hero.refresh_stats()
	check(is_equal_approx(capped._dodge, HeroStats.MAX_DODGE) and is_equal_approx(float(hero.stats.dodge), HeroStats.MAX_DODGE), "a high-DEX save is capped where the hero is (%.3f / %.3f)" % [capped._dodge, float(hero.stats.dodge)])
	capped.free()
	var plain := RecRival.new()
	plain.setup_rival({"member": {"class": "archer", "name": "D", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 0.5, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}, Vector3.ZERO, hero, "QA")
	check(not plain.faithful and is_equal_approx(plain._dodge, lerpf(0.0, 0.18, 0.5)) and is_equal_approx(plain.dodge_now(), plain._dodge), "an ordinary duel rival keeps its rank's dodge (%.3f)" % plain._dodge)
	plain.free()
	field.queue_free()
	await _frames(3)


## The hero's auto casts a burst at a lone foe inside its ring and holds it with nobody
## there; the AI scores the burst by the same ring.
func _auto_burst() -> void:
	profile(&"warrior")
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 3.0))
	await _frames()
	_level_hero(hero)
	Game.profile.mp = 1000000
	# The burst on the bar first (the auto casts from the bar), every other skill waiting.
	Game.profile.loadout = ["grand_cross", "brandish", "gladiator"]
	var skills: Array = Game.class_data().skills
	var burst := ClassData.find_skill(&"warrior", "grand_cross")
	for s in skills:
		if not (s as Dictionary).is_empty() and String(s.id) != "grand_cross":
			hero.cooldowns[s.id] = 999.0
	hero.set_target(mob)
	hero._pending = {}
	hero._auto_cast(1.0)
	check(String(hero._pending.get("id", "")) == "grand_cross", "the auto casts a burst at a lone foe in its ring (pending %s)" % hero._pending.get("id", "-"))
	hero._pending = {}
	mob.global_position = Vector3(0, 0, float(hero._ranked(burst).radius) + 6.0)
	hero._auto_cast(1.0)
	check(hero._pending.is_empty(), "and holds it with nobody in its ring (pending %s)" % hero._pending.get("id", "-"))
	var rival := _rival(field, hero, &"warrior", Vector3(0, 0, -3.0))
	var ranked := rival._ranked(burst)
	check(rival._score(ranked, "burst", 3.0, 1.0) > 0.0 and rival._score(ranked, "burst", float(ranked.radius) + 6.0, 1.0) == 0.0, "the AI follows the same ring: in reach it bursts, out of reach it does not")
	field.queue_free()
	await _frames(3)
