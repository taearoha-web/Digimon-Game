extends Node3D
## มังกรขดพิทักษ์, the Defender's Chatur skill (chatur_four_guardians.gd, CoilWard):
##   the wall    5 s: monsters do nothing to the guarded, players 20 % (never less in all)
##   the guard   15 s: half of everything, 75 % with every other cut together at most
##   who         the caster's team within 14 m at the cast, a guild war's party alone, by the
##               hero, a companion, a rival, a guild fighter; no buff slot taken or lost
##   the end     two blows that add up to the whole on each of at most 12 foes; bites besides
##   and a clean end: the time out, the caster fallen, freed, or on another map
##   godot --headless --path . res://tests/integration/chatur_coil_test.tscn
const ID := "chatur_four_guardians"
const Skill := preload("res://combat/chatur_ult/chatur_four_guardians.gd")

var checks := 0
var failures := 0


class RecHero:
	extends Hero
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		if String(skill.get("id", "")) == ID:
			log[mob.get_instance_id()] = float(log.get(mob.get_instance_id(), 0.0)) + mult
		super._deal(mob, mult, color, vfx, melee, skill)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL: ", note)


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	_words()
	_caps()
	await _team()
	await _protects()
	await _strikes()
	await _bites()
	await _stops()
	await _others_cast()
	await _wait(1.6)
	Engine.time_scale = 1.0
	await _wait(0.5)
	check(CoilWard._live.is_empty(), "no protection is left behind")
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the budget is back %s" % VfxBudget.counters())
	Game.has_profile = false
	print("CHATUR COIL: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


static func skill() -> Dictionary:
	return ChaturSkillData.pool(&"defender")[0]


# ---------------------------------------------------------------------------
# What it says, and its caps
# ---------------------------------------------------------------------------

func _words() -> void:
	var beats: Array = ChaturSkillData.beats(&"defender")
	var sum := 0.0
	var most := 0.0
	for b in beats:
		sum += float(b[1])
		most = maxf(most, float(b[1]))
	check(is_equal_approx(sum, 1.0) and beats.size() <= 6, "the end's blows add up to the whole (%.3f)" % sum)
	check(is_equal_approx(float(beats.back()[1]), most), "the last blow is the hardest")
	check(float(beats[0][0]) >= CoilWard.SECS, "it strikes only after the guard")
	var s := skill()
	check(String(s.name) == "มังกรขดพิทักษ์" and String(s.desc).begins_with("สกิลจตุรเทพ"), "its name (%s)" % s.name)
	var desc := String(s.desc)
	for word in ["%d วิ" % int(CoilWard.SECS), "รัศมี %d เมตร" % int(CoilWard.REACH), "%d วิแรก" % int(CoilWard.WALL), "เป็น 0", "ลดลง %d%% (รวมการลดอื่นแล้ว)" % int(round((1.0 - CoilWard.PLAYER_KEEP) * 100.0)),
			"%d วิถัดมา" % int(CoilWard.GUARD), "ลดลง %d%%" % int(round((1.0 - CoilWard.GUARD_KEEP) * 100.0)), "สูงสุด %d%%" % int(round(CoilWard.GUARD_CAP * 100.0)), "%.1f วิ" % Skill.BITE_EVERY, "%.1f%%" % (Skill.BITE * 100.0),
			"กวาดรอบสนาม %d%%" % int(round(float(beats[0][1]) * 100.0)), "โหม่งลงกลางฝูง %d%%" % int(round(float(beats[1][1]) * 100.0)), "%d ตัว" % ChaturSkillData.MAX_FOES, "รัศมี %d เมตร" % int(ChaturSkillData.REACH),
			"ช้าลง 1 วิ", "มึน 2.5 วิ", "โจมตีคุณ 5 วิ", "ไม่ใช้ช่องบัฟ"]:
		check(desc.contains(word), "its text says '%s'" % word)
	check(not desc.contains("จตุโลกบาล") and not desc.contains("3 ระลอก"), "nothing of the old skill is left in it")
	check(float(s.cd) * 0.4 > CoilWard.SECS + 2.0, "no cooldown reduction closes the gap (%.0f s for %.0f)" % [float(s.cd), CoilWard.SECS])


func _caps() -> void:
	var ward := CoilWard.new()
	ward.clock = 1.0
	check(ward.keep(false) == 0.0 and ward.keep(false, 0.5) == 0.0, "the wall lets nothing of a monster's blow through")
	check(is_equal_approx(ward.keep(true), 0.2), "a player's to a fifth")
	check(is_equal_approx(ward.keep(true, 0.5) * 0.5, 0.2), "and no less with other cuts (80 %% in all): %.3f" % (ward.keep(true, 0.5) * 0.5))
	ward.clock = 6.0
	check(is_equal_approx(ward.keep(false), 0.5) and is_equal_approx(ward.keep(true), 0.5), "the guard halves everything")
	check(is_equal_approx(ward.keep(true, 0.8), 0.5), "it is a factor of its own beside a cut of 20 %")
	check(is_equal_approx(ward.keep(true, 0.4) * 0.4, 0.25), "75 %% in all at most: %.3f" % (ward.keep(true, 0.4) * 0.4))
	check(is_equal_approx(ward.keep(true, 0.2), 1.0), "it never makes a blow worse than the other cuts alone")


# ---------------------------------------------------------------------------
# Bodies
# ---------------------------------------------------------------------------

func _profile(cls: StringName) -> void:
	Game.new_profile(cls, "Coil QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.paragon()["level"] = 500
	Game.profile.party = []


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	field.add_child(camera)
	camera.position = Vector3(0, 16, 15)
	camera.look_at(Vector3.ZERO)
	camera.make_current()
	return field


func _hero(field: Node3D) -> RecHero:
	_profile(&"defender")
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	hero.stats["crit"] = 0.0
	hero.stats["lifesteal"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	Game.profile.mp = 1000000
	return hero


func _buddy(hero: Hero, field: Node3D, at: Vector3, cls := &"warrior") -> Companion:
	var buddy := Companion.new()
	buddy.hero = hero
	buddy.field = field
	buddy.member = {"class": cls, "name": "QA %s" % cls, "level": 100}
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.stats["dodge"] = 0.0
	buddy.max_hp = 10000000
	buddy.hp = buddy.max_hp
	buddy.global_position = at
	return buddy


func _fighter(field: Node3D, cls: StringName, team: int, at: Vector3, hero: Node3D, seed_value: int) -> GuildFighter:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var f := GuildFighter.new()
	f.setup_fighter(GuildWarData.make_fighter(cls, 2, "QA %s %d" % [cls, seed_value], rng), team, hero, at, "[QA]")
	field.add_child(f)
	f.set_physics_process(false)
	f.global_position = at
	f._frozen = false
	f._dodge = 0.0
	f._guard_until = 0
	return f


func _mob(field: Node3D, hero: Hero, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"dawn_stag", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.max_hp = 1000000000
	mob.hp = mob.max_hp
	return mob


func _node(field: Node) -> Node:
	return field.get_node_or_null("AscendUlt_" + ID) if is_instance_valid(field) else null


## Casts by the release alone (AscendUlt, as the star sequence does).
func _cast(hero: Hero, target: Mob = null) -> Skill:
	AscendUlt.hero_cast(hero, hero._ranked(skill()), hero.global_position + Vector3(0, 0, 3), target)
	return _node(hero.field) as Skill


func _free(field: Node) -> void:
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame


func _hero_loses(hero: Hero, raw: float, by: Node) -> int:
	Game.profile.hp = int(hero.stats.max_hp)
	hero._invulnerable_until = 0
	hero.take_damage(raw, by)
	return int(hero.stats.max_hp) - int(Game.profile.hp)


func _loses(unit: Node, raw: float, by: Node) -> int:
	unit.hp = unit.max_hp
	unit.take_damage(raw, by)
	return int(unit.max_hp) - int(unit.hp)


func _near(got: int, want: float, note: String) -> void:
	check(absf(float(got) - want) <= maxf(2.0, want * 0.02), "%s: %d, wanted %.0f" % [note, got, want])


# ---------------------------------------------------------------------------
# Who, and the slots
# ---------------------------------------------------------------------------

func _team() -> void:
	var field := _field()
	var hero := _hero(field)
	var near := _buddy(hero, field, Vector3(5, 0, 3))
	var far := _buddy(hero, field, Vector3(0, 0, 20), &"mage")
	await get_tree().process_frame
	# Four buffs of its own fill the Defender's slots.
	for i in 4:
		hero.receive_buff({"atk": 0.1, "secs": 60.0}, Color.WHITE, "own %d" % i, false, "own_%d" % i)
	var cast := _cast(hero)
	check(cast != null and cast.ward != null, "the dragon answers")
	var own: Array = hero._buffs.filter(func(b): return String(b.skill_id).begins_with("own_"))
	check(own.size() == 4, "it pushes none of the four own buffs out (%d left)" % own.size())
	check(BuffBook.group_count(hero._buffs, false) == 4, "and takes no slot")
	hero.receive_buff({"atk": 0.1, "secs": 60.0}, Color.WHITE, "own 5", false, "own_5")
	check(CoilWard.over(hero) != null, "a further buff does not push it out")
	check(BuffBook.group_count(hero._buffs, false) == 4, "(that one took the oldest one's place)")
	var chip: Array = hero.timer_status().filter(func(e): return String(e.name) == "มังกรขดพิทักษ์")
	check(chip.size() == 1 and float(chip[0].left) > 18.0 and is_equal_approx(float(chip[0].total), 20.0), "the hero's buff bar shows it with its time %s" % [chip])
	check(CoilWard.over(near) != null and not CoilWard.entry_of(near, cast.ward.id).is_empty(), "a companion near is guarded")
	check(CoilWard.over(far) == null, "one 20 m away is not")
	near.global_position = Vector3(40, 0, 0)
	check(CoilWard.over(near) != null, "it stays with a companion that walks off")
	far.global_position = Vector3(1, 0, 1)
	check(CoilWard.over(far) == null, "and is not caught up later")
	near.take_damage(1.0e12, null)
	check(near.hp == near.max_hp, "a guarded companion loses nothing to a monster's huge blow")
	cast._end()
	check(CoilWard.over(hero) == null and hero._buffs.size() == 4, "ended, only the dragon's entry is gone")
	await _free(field)


# ---------------------------------------------------------------------------
# 0 / 20 % for 5 s, half for 15 s, nothing after
# ---------------------------------------------------------------------------

func _protects() -> void:
	var field := _field()
	var hero := _hero(field)
	var buddy := _buddy(hero, field, Vector3(3, 0, 0))
	var mob := _mob(field, hero, Vector3(0, 0, -30))
	var foe := _fighter(field, &"warrior", GuildFighter.TEAM_ENEMY, Vector3(0, 0, -40), hero, 3)
	await get_tree().process_frame
	hero.stats["dodge"] = 0.0
	hero._buffs.clear()
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	var raw := float(hero.stats.max_hp) * 0.2 * (100.0 + float(hero.stats.def)) / 100.0
	var plain := _hero_loses(hero, raw, mob)
	var plain_buddy := _loses(buddy, 100000.0, mob)
	# (A guild fighter's blow counts more than a monster's: measured by itself.)
	var versus := _hero_loses(hero, raw, foe)
	var versus_buddy := _loses(buddy, 100000.0, foe)
	check(plain > 100 and plain_buddy > 100 and versus > 100, "the blows hurt without it (%d, %d)" % [plain, plain_buddy])
	# 80 % in all: the party's own cuts (a Defender's -10 %) are in it already.
	var fifth := 0.2 / ClassRoles.taken(hero)
	var cast := _cast(hero)
	cast.set_process(false)
	for at: float in [0.0, 2.0, 4.95]:
		cast.ward.clock = at
		check(_hero_loses(hero, raw, mob) == 0, "%.2f s: a monster takes nothing off the hero" % at)
		check(_hero_loses(hero, raw * 1000.0, mob) == 0, "%.2f s: nor does a blow a thousand times as hard" % at)
		check(_loses(buddy, 100000.0, mob) == 0, "%.2f s: nor off a companion" % at)
		_near(_hero_loses(hero, raw, foe), versus * fifth, "%.2f s: a player's blow on the hero is cut by 80 %%" % at)
		_near(_loses(buddy, 100000.0, foe), versus_buddy * fifth, "%.2f s: and on a companion" % at)
	for at: float in [5.0, 12.0, 19.9]:
		cast.ward.clock = at
		_near(_hero_loses(hero, raw, mob), plain * 0.5, "%.2f s: a monster's blow is halved" % at)
		_near(_hero_loses(hero, raw, foe), versus * 0.5, "%.2f s: a player's too" % at)
		_near(_loses(buddy, 100000.0, mob), plain_buddy * 0.5, "%.2f s: a companion's too" % at)
	# With the strongest guard buffs on top: 75 % in all, no wall for good.
	hero.receive_buff({"guard": 0.45, "secs": 60.0}, Color.WHITE, "guard", false, "guard_qa")
	hero.receive_buff({"guard": 0.45, "secs": 60.0}, Color.WHITE, "guard", false, "guard_qb")
	cast.ward.clock = 12.0
	hero.stats["dodge"] = 0.0
	var both := _hero_loses(hero, raw, mob)
	check(float(both) >= plain * 0.25 - 2.0 and float(both) <= plain * 0.28 + 2.0, "with guard buffs at their cap it stops at 75 %% (%d of %d)" % [both, plain])
	cast.ward.clock = 2.0
	_near(_hero_loses(hero, raw, foe), versus * fifth, "in the wall a player still gets a fifth through beside guard buffs")
	hero._buffs = hero._buffs.filter(func(b): return not String(b.skill_id).begins_with("guard_q"))
	# The dark fire of a player's ★500 buff burns through at the same share.
	cast.ward.clock = 12.0
	check(CoilWard.burn(hero, 1000) == 500, "a burn is halved as well")
	# The time runs out.
	cast.ward.clock = CoilWard.SECS - 0.01
	cast.ward.tick(0.02)
	check(cast.ward.ended and CoilWard.over(hero) == null and CoilWard.over(buddy) == null, "after 20 s it is over for everyone")
	_near(_hero_loses(hero, raw, mob), plain, "and the blows hurt in full again")
	check(hero.timer_status().filter(func(e): return String(e.name) == "มังกรขดพิทักษ์").is_empty(), "off the buff bar")
	# A fall drops it: who comes back is not guarded any more.
	cast._end()
	await get_tree().process_frame
	await _free(field)


# ---------------------------------------------------------------------------
# The end's blows
# ---------------------------------------------------------------------------

func _strikes() -> void:
	for pack: int in [1, 5, 20]:
		var field := _field()
		var hero := _hero(field)
		var mobs: Array[Mob] = []
		for i in pack:
			mobs.append(_mob(field, hero, Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * (3.0 + 0.3 * i)))
		await get_tree().process_frame
		var whole := float(hero._ranked(skill()).mult) * hero.rank_mult(hero._ranked(skill()))
		var cast := _cast(hero, mobs[0])
		Engine.time_scale = 6.0
		await _wait(0.4)
		check(hero.log.is_empty(), "%d foes: no blow while it guards" % pack)
		if pack == 20:
			# The team walks: the end strikes round where the caster stands then.
			hero.global_position += Vector3(1.5, 0, 0)
		var dies: Mob = mobs[2] if pack == 5 else null
		while is_instance_valid(cast) and cast.waves_done < 1:
			await get_tree().process_frame
		if dies != null:
			dies.queue_free()
		while is_instance_valid(cast):
			await get_tree().process_frame
		Engine.time_scale = 1.0
		var full := 0
		var struck := 0
		for mob in mobs:
			if not is_instance_valid(mob) or mob == dies:
				continue
			var got := float(hero.log.get(mob.get_instance_id(), 0.0))
			struck += 1 if got > 0.0 else 0
			full += 1 if absf(got - whole) <= whole * 0.001 else 0
		var want := mini(pack - (1 if pack == 5 else 0), ChaturSkillData.MAX_FOES)
		check(struck == want and full == want, "%d foes: %d struck, %d of them by the whole x%.1f (wanted %d)" % [pack, struck, full, whole, want])
		await _wait(0.2)
		var left := field.get_children().filter(func(n): return n is GodRangedKit or String(n.name).begins_with("AscendUlt_") or String(n.name).begins_with("Chatur"))
		Engine.time_scale = 4.0
		await _wait(0.9)
		Engine.time_scale = 1.0
		left = field.get_children().filter(func(n): return is_instance_valid(n) and (n is GodRangedKit or String(n.name).begins_with("AscendUlt_") or String(n.name).begins_with("Chatur")))
		check(left.is_empty(), "%d foes: nothing of it is left on the field %s" % [pack, left])
		await _free(field)


# ---------------------------------------------------------------------------
# The bites
# ---------------------------------------------------------------------------

func _bites() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(4, 0, 0))
	var idle := _mob(field, hero, Vector3(-4, 0, 0))
	var far := _mob(field, hero, Vector3(0, 0, 25))
	await get_tree().process_frame
	var whole := float(hero._ranked(skill()).mult) * hero.rank_mult(hero._ranked(skill()))
	var cast := _cast(hero, mob)
	Engine.time_scale = 4.0
	while is_instance_valid(cast) and cast.clock < CoilWard.SECS - 0.2:
		hero.take_damage(1.0, mob)
		hero.take_damage(1.0, far)
		await get_tree().process_frame
	var most := int(floor((CoilWard.SECS - Skill.BITES_FROM) / Skill.BITE_EVERY)) + 1
	check(cast.bites >= 5 and cast.bites <= most, "it bites who strikes the team, never faster than every %.1f s (%d, at most %d)" % [Skill.BITE_EVERY, cast.bites, most])
	check(absf(float(hero.log.get(mob.get_instance_id(), 0.0)) - whole * Skill.BITE * cast.bites) < whole * 0.001, "each bite is %.1f %% of the whole" % (Skill.BITE * 100.0))
	check(not hero.log.has(idle.get_instance_id()) and not hero.log.has(far.get_instance_id()), "who does not strike, or stands out of reach, is not bitten")
	Engine.time_scale = 1.0
	await _free(field)


# ---------------------------------------------------------------------------
# Cut short
# ---------------------------------------------------------------------------

func _stops() -> void:
	# The caster falls in the wall, in the guard, and between the end's two blows.
	for at: float in [2.0, 9.0, 21.3]:
		var field := _field()
		var hero := _hero(field)
		var buddy := _buddy(hero, field, Vector3(2, 0, 0))
		var mob := _mob(field, hero, Vector3(3, 0, 1))
		await get_tree().process_frame
		var cast := _cast(hero, mob)
		Engine.time_scale = 6.0
		while is_instance_valid(cast) and cast.clock < at:
			await get_tree().process_frame
		Engine.time_scale = 1.0
		var before := float(hero.log.get(mob.get_instance_id(), 0.0))
		hero._dead = true
		await get_tree().process_frame
		await get_tree().process_frame
		check(CoilWard.over(hero) == null and CoilWard.over(buddy) == null, "%.1f s, the caster falls: the protection ends at once" % at)
		check(CoilWard._live.is_empty() and AscendBuffsB.entries(buddy).is_empty(), "%.1f s: no entry is left" % at)
		await _wait(1.0)
		check(_node(field) == null, "%.1f s: the dragon is gone" % at)
		check(is_equal_approx(float(hero.log.get(mob.get_instance_id(), 0.0)), before), "%.1f s: no blow after the fall" % at)
		await _free(field)
	# Another map: the old field stands a moment longer, and goes.
	var field := _field()
	var hero := _hero(field)
	await get_tree().process_frame
	_cast(hero)
	var zone := Game.current_zone
	Game.current_zone = &"qa_elsewhere"
	await get_tree().process_frame
	await get_tree().process_frame
	check(CoilWard.over(hero) == null and _node(field) == null, "another map: it ends at once")
	Game.current_zone = zone
	_cast(hero)
	await get_tree().process_frame
	check(CoilWard.over(hero) != null, "(cast again)")
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame
	check(CoilWard._live.is_empty(), "the field freed: the protection with it")


# ---------------------------------------------------------------------------
# A companion, a rival, guild fighters
# ---------------------------------------------------------------------------

func _others_cast() -> void:
	var field := _field()
	var hero := _hero(field)
	var buddy := _buddy(hero, field, Vector3(2, 0, 0), &"defender")
	var mob := _mob(field, hero, Vector3(4, 0, 1))
	await get_tree().process_frame
	AscendUlt.ally_cast(buddy, skill(), mob.global_position, mob)
	check(CoilWard.over(hero) != null and CoilWard.over(buddy) != null, "a companion's dragon guards the hero and itself")
	check(_hero_loses(hero, 1.0e9, mob) == 0, "the hero behind it loses nothing to a monster")
	var chip: Array = hero.timer_status().filter(func(e): return String(e.name) == "มังกรขดพิทักษ์")
	check(chip.size() == 1 and bool(chip[0].ally), "it shows on the hero's bar as a friend's")
	(_node(field) as Skill)._end()
	# When it is worth it.
	check(not CoilWard.worth(buddy, 0, false, 0.2), "never on an empty field")
	check(not CoilWard.worth(buddy, 1, false, 1.0), "nor for one plain foe")
	check(CoilWard.worth(buddy, 1, true, 1.0) and CoilWard.worth(buddy, 3, false, 1.0) and CoilWard.worth(buddy, 1, false, 0.3), "for a boss, a pack, or a foe and somebody badly hurt")
	buddy.target = mob
	mob.hostile = true
	check(buddy._ascend_score(skill(), 3.0) == 0.0, "the companion keeps it for more than one foe")
	mob.is_boss = true
	check(buddy._ascend_score(skill(), 3.0) > 9.0, "and calls it against a boss")
	await _free(field)

	field = _field()
	hero = _hero(field)
	var caster := _fighter(field, &"defender", GuildFighter.TEAM_ENEMY, Vector3(0, 0, -6), hero, 11)
	var mate := _fighter(field, &"mage", GuildFighter.TEAM_ENEMY, Vector3(3, 0, -7), hero, 12)
	var other := _fighter(field, &"archer", GuildFighter.TEAM_ALLY, Vector3(-3, 0, -5), hero, 13)
	var beast := _mob(field, hero, Vector3(0, 0, -12))
	await get_tree().process_frame
	var plain := _loses(mate, 1200.0, other)
	AscendUlt.rival_cast(caster, skill(), hero.global_position, hero)
	var cast := _node(field) as Skill
	check(cast != null and CoilWard.over(caster) != null and CoilWard.over(mate) != null, "a guild fighter's dragon guards its side")
	check(CoilWard.over(other) == null and CoilWard.over(hero) == null, "and nobody of the other")
	cast.set_process(false)
	BurstGuard.forget(mate.get_instance_id())
	var cut := float(_loses(mate, 1200.0, other)) / float(plain)
	check(cut > 0.19 and cut < 0.25, "another fighter's blow is cut by 80 %% with the party's own cut in it (%.3f left)" % cut)
	BurstGuard.forget(mate.get_instance_id())
	check(_loses(mate, 1200.0, beast) == 0, "a monster's does nothing")
	mate.hp = mate.max_hp
	mate.take_hit(500, false, Color.WHITE, hero)
	check(mate.hp < mate.max_hp, "the hero's own blow still tells")
	cast.ward.clock = 10.0
	BurstGuard.forget(mate.get_instance_id())
	_near(_loses(mate, 1200.0, other), plain * 0.5, "in the guard half of it")
	# The end strikes the other side, the hero too.
	other.hp = other.max_hp
	cast.set_process(true)
	Engine.time_scale = 6.0
	while is_instance_valid(cast) and not cast.finished:
		Game.profile.hp = int(hero.stats.max_hp)
		await get_tree().process_frame
	check(cast.dealt.has(hero.get_instance_id()) and is_equal_approx(float(cast.dealt[hero.get_instance_id()]), 1.0), "its end strikes the hero with the whole of it")
	check(cast.dealt.has(other.get_instance_id()) and other.hp > 0 and not other.is_dead(), "and does not fell a fighter of equal gear from full HP (%d of %d left)" % [other.hp, other.max_hp])
	print("  SAY a fighter of equal gear keeps %.0f %% after the whole end" % (100.0 * other.hp / other.max_hp))
	Engine.time_scale = 1.0
	while is_instance_valid(cast) and cast.is_inside_tree() and not cast.is_queued_for_deletion():
		await get_tree().process_frame
	mate._die()
	await _free(field)
