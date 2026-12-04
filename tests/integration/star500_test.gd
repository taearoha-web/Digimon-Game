extends Node
## The star cap at ★500 and the star tree (StarTree, Game.tree_*):
## - PARAGON_MAX is 500; every star gives one tree point (500 at ★500), the tree holds
##   TOTAL_ROOM (900), its nodes open rank by rank (OPEN_AT points in the rank before).
## - Past ★300 every star asks 1.5x the curve's continuation (HeroStats.star_need).
## - The special shares the tree gives: crit damage, DEF ignored (ClassRoles.pierced), damage
##   taken (BuffBook.absorb, still under 45% in all), lifesteal, cooldowns.
## - The gold reset, the AI's style-based tree (StarTree.auto), the save check, repair and
##   round trips (old saves with the retired pools load and no longer count), the star page's tree.

var checks := 0
var failures := 0


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func hero_at(cls: StringName, stars: int) -> void:
	Game.new_profile(cls, "Star500 QA")
	Game.profile.level = Game.MAX_LEVEL
	Game.profile.exp = 0
	Game.profile.adv = JobData.GOD_ADV if stars >= JobData.GOD_STARS else JobData.LEGEND_ADV
	Game.profile.paragon = {"level": stars, "exp": 0, "points": mini(stars, 300), "spent": 0, "tree": {}}
	Game.profile.equip = {}
	Game.profile.party = []
	Game.fill_loadout()
	Game.check_achievements()
	Game.profile.gold = 0


func _ready() -> void:
	Game.set_process(false)
	_cap()
	_curve()
	_climb()
	_spend_and_reset()
	_effects()
	await _live_hero()
	_ai()
	_saves()
	await _ui()
	Game.has_profile = false
	print("STAR500: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _cap() -> void:
	check(Game.PARAGON_MAX == 500, "★500 cap")
	check(JobData.GOD_STARS == 300, "the God step stays at ★300")
	check(StarTree.earned(300) == 300 and StarTree.earned(301) == 301 and StarTree.earned(500) == 500 and StarTree.earned(999) == 500 and StarTree.earned(-3) == 0, "one tree point a star, 500 at most")
	var room := 0
	for id in StarTree.NODES:
		var node: Array = StarTree.NODES[id]
		check(int(node[5]) == (20 if int(node[1]) == StarTree.RANKS else 40), "%s holds %d points" % [id, int(node[5])])
		check(StarTree.SHARE_NAMES.has(String(node[3])), "%s's share %s is one HeroStats adds up" % [id, node[3]])
		room += int(node[5])
	check(room == StarTree.TOTAL_ROOM and room > StarTree.earned(Game.PARAGON_MAX) * 1.5, "the tree holds %d, far more than ★500 earns" % room)
	# The special shares at a full node: 60% of what the old pool's 40 points gave (the
	# stars also give stat points now, StatBuild.points_for, so the tree gives less).
	var full := {"a4": ["cdmg", 0.24], "m5": ["cdmg", 0.24], "a5": ["pierce", 0.20], "d4": ["guard", 0.06], "d8": ["guard", 0.04],
		"d5": ["leech", 0.02], "m7": ["leech", 0.02], "m1": ["cdr", 0.08], "m4": ["cdr", 0.06], "m8": ["cdr", 0.06]}
	for id in full:
		var node: Array = StarTree.NODES[id]
		check(String(node[3]) == String(full[id][0]) and is_equal_approx(float(node[4]) * float(node[5]), 0.6 * float(full[id][1])), "%s full gives %s %.2f" % [id, full[id][0], float(full[id][1])])
	var a1_top := String.num(_full("a1") * 100.0, 2) + "%"
	check(StarTree.node_text("a1").contains("ต่อแต้ม") and StarTree.node_text("a1").contains(a1_top), "a node's line names its top %s (%s)" % [a1_top, StarTree.node_text("a1")])


func _curve() -> void:
	var base := float(HeroStats.exp_to_next(100)) * HeroStats.STAR_EXP
	for star in [0, 150, 299]:
		var growth := 0.02 * float(star) + 0.02 * float(maxi(0, star - 200))
		check(HeroStats.star_need(star) == int(base * (1.0 + growth)), "★%d's cost is unchanged" % star)
	for star in [300, 400, 499]:
		var growth := 0.02 * float(star) + 0.02 * float(star - 200)
		check(HeroStats.star_need(star) == int(base * (1.0 + growth) * 1.5), "★%d costs 1.5x the curve's continuation" % star)
	var low := 0.0
	var high := 0.0
	for star in 300:
		low += HeroStats.star_need(star)
	for star in range(300, 500):
		high += HeroStats.star_need(star)
	check(high > low * 2.0, "★300 -> ★500 is a long goal (%.2fx the ★0 -> ★300 EXP)" % (high / low))


func _climb() -> void:
	hero_at(&"warrior", 298)
	while int(Game.paragon().level) < 301:
		Game.add_exp(1 if int(Game.paragon().level) == 300 else maxi(1, Game.paragon_need() - int(Game.paragon().exp)))
	var p := Game.paragon()
	check(int(p.level) == 301 and Game.tree_points() == 301, "★301: one tree point a star past ★300 too (★%d, %d)" % [int(p.level), Game.tree_points()])
	var guard := 0
	while int(Game.paragon().level) < Game.PARAGON_MAX and guard < 400:
		Game.add_exp(maxi(1, Game.paragon_need() - int(Game.paragon().exp)))
		guard += 1
	p = Game.paragon()
	check(int(p.level) == 500 and Game.tree_points() == 500, "climbs to ★500: 500 tree points (%d)" % Game.tree_points())
	check(Game.paragon_need() == 0 and int(p.exp) == 0, "no EXP kept at ★500")
	Game.add_exp(999999999)
	check(int(Game.paragon().level) == 500, "no star past 500")
	check(Game.exp_ratio() >= 0.0 and Game.exp_ratio() <= 1.0, "the EXP bar stays valid at ★500")


func _spend_and_reset() -> void:
	hero_at(&"warrior", 350)
	var tree: Dictionary = Game.paragon().tree
	check(Game.tree_points() == 350, "★350: 350 tree points")
	check(not Game.tree_spend("cdmg", 1) and not Game.tree_spend("a1", 0) and not Game.tree_spend("a1", -5), "unknown node / zero count refused")
	check(not Game.tree_spend("a2", 1) and not Game.tree_spend("d4", 1) and not Game.tree_spend("m8", 1), "rank 2+ nodes start closed")
	check(Game.tree_spend("a1", StarTree.OPEN_AT - 1) and not StarTree.is_open(tree, "a2") and not Game.tree_spend("a2", 1), "%d points in rank 1 do not open rank 2" % (StarTree.OPEN_AT - 1))
	check(Game.tree_spend("a1", 1) and StarTree.is_open(tree, "a2") and StarTree.is_open(tree, "a3"), "%d points open the whole rank 2 of the path" % StarTree.OPEN_AT)
	check(not StarTree.is_open(tree, "d2") and not StarTree.is_open(tree, "a4"), "but not another path's, nor rank 3")
	check(not StarTree.lock_text(tree, "a4").is_empty() and StarTree.lock_text(tree, "a2").is_empty(), "the lock line names what is missing")
	check(Game.tree_spend("a1", 1000) and int(tree.a1) == 40, "a1 stops at 40")
	check(Game.tree_spend("a2", 1000) and int(tree.a2) == 40 and Game.tree_spend("a4", 1000) and int(tree.a4) == 40, "rank 3 opens behind rank 2")
	check(Game.tree_points() == 350 - 120, "every point counted (%d left)" % Game.tree_points())
	for id in ["a3", "a5", "a6", "a7"]:
		Game.tree_spend(id, 40)
	check(Game.tree_points() == 70 and Game.tree_spend("a8", 1000) and int(tree.a8) == 20, "the rank-5 node holds 20")
	check(Game.tree_spend("d1", 1000) and int(tree.d1) == 40 and Game.tree_spend("d2", 1000) and int(tree.d2) == 10 and Game.tree_points() == 0, "the rest goes where it fits, nothing left")
	check(not Game.tree_spend("d1", 1) and not Game.tree_spend("m1", 1), "no point left")
	check(Game.paragon().tree == tree and Game._valid_profile(Game.profile), "the spent tree is a valid save")
	var cost := Game.tree_reset_cost()
	check(cost == StarTree.RESET_BASE + StarTree.RESET_PER_POINT * 350, "the reset costs %d + %d a point (%d)" % [StarTree.RESET_BASE, StarTree.RESET_PER_POINT, cost])
	Game.profile.gold = cost - 1
	check(not Game.tree_reset() and int(Game.paragon().tree.a1) == 40 and int(Game.profile.gold) == cost - 1, "the reset needs %d gold" % cost)
	Game.profile.gold = cost + 7
	check(Game.tree_reset() and int(Game.profile.gold) == 7, "the reset takes its gold")
	check(Game.tree_points() == 350 and StarTree.spent_of(Game.paragon().tree) == 0, "every tree point comes back")
	check(not Game.tree_reset() and int(Game.profile.gold) == 7, "nothing to reset")
	hero_at(&"warrior", 0)
	check(Game.tree_points() == 0 and not Game.tree_spend("a1", 1), "no point at ★0")


## The rank 1 and 2 nodes the special ones need open; they give no special share.
const OPENERS := {"a1": 10, "a2": 10, "d1": 10, "d2": 10, "m1": 10, "m2": 10}
## On top of OPENERS: crit damage, pierce, guard, lifesteal and cooldowns.
const SPECIALS := {"a4": 40, "a5": 40, "d4": 40, "d5": 40, "m4": 40}


## What node `id` gives at `points` (its max when -1): StarTree.NODES's share a point.
func _full(id: String, points := -1) -> float:
	var node: Array = StarTree.NODES[id]
	return float(node[4]) * float(node[5] if points < 0 else points)


## "+24%" for a share.
func _pct(share: float) -> String:
	return "%s%%" % String.num(share * 100.0, 2)


func _sheet(tree: Dictionary) -> Dictionary:
	return {"class": "warrior", "level": 100, "attrs": {}, "equip": {}, "adv": 5,
		"paragon": {"level": 500, "tree": tree}}


func _effects() -> void:
	var zero := HeroStats.compute(_sheet({}))
	var base := HeroStats.compute(_sheet(OPENERS))
	var tree := OPENERS.merged(SPECIALS)
	check(StarTree.repair(tree, 500) == StarTree.clean(tree), "the test tree is one a player can spend")
	var full := HeroStats.compute(_sheet(tree))
	check(float(zero.pierce) == 0.0 and float(zero.guard) == 0.0 and float(base.pierce) == 0.0 and float(base.guard) == 0.0, "no pierce or guard without those nodes")
	check(is_equal_approx(float(full.crit_dmg) - float(base.crit_dmg), _full("a4")), "a4 40: crit damage +" + _pct(_full("a4")))
	check(is_equal_approx(float(full.pierce), _full("a5")), "a5 40: %s of DEF ignored" % _pct(_full("a5")))
	check(is_equal_approx(float(full.guard), _full("d4")), "d4 40: %s less damage taken" % _pct(_full("d4")))
	check(is_equal_approx(float(full.lifesteal) - float(base.lifesteal), _full("d5")), "d5 40: lifesteal +" + _pct(_full("d5")))
	check(is_equal_approx(float(full.cdr) - float(base.cdr), _full("m4")) and is_equal_approx(float(base.cdr) - float(zero.cdr), _full("m1", 10)), "m4 40: cooldowns -%s (m1 10: -%s)" % [_pct(_full("m4")), _pct(_full("m1", 10))])
	check(is_equal_approx(float(full.atk), float(base.atk)) and int(full.max_hp) == int(base.max_hp) and is_equal_approx(float(full.def), float(base.def)), "the special nodes leave ATK, DEF and HP alone")
	check(float(base.atk) > float(zero.atk) and int(base.max_hp) > int(zero.max_hp) and float(base.def) > float(zero.def) and float(base.crit) > float(zero.crit), "the rank 1-2 nodes raise ATK, HP, DEF and crit")
	var over := HeroStats.compute(_sheet(OPENERS.merged({"a4": 99})))
	check(is_equal_approx(float(over.crit_dmg) - float(base.crit_dmg), _full("a4")), "a forged 99 counts as 40")
	# The retired pools of an old save count for nothing now.
	var old := _sheet(tree)
	old.paragon["alloc"] = {"atk": 60, "def": 60, "hp": 60, "crit": 60, "haste": 60}
	old.paragon["special"] = {"cdmg": 40, "pierce": 40, "guard": 40, "leech": 40, "cdr": 40}
	check(HeroStats.compute(old) == full, "an old save's alloc and special pools give nothing")
	# On top of the gems' capped parts: onyx / pearl / opal past their caps.
	var gems := _sheet(OPENERS.merged({"a4": 40, "d5": 40, "m4": 40}))
	var gem_ids: Array = []
	for i in 4:
		gem_ids.append_array([ItemData.gem("onyx", 4).id, ItemData.gem("pearl", 4).id, ItemData.gem("opal", 4).id])
	gems.equip = {"weapon": {"id": "w", "slot": "weapon", "level": 100, "stats": {"atk": 10}, "gems": gem_ids}}
	var capped := HeroStats.compute(gems)
	check(is_equal_approx(float(capped.crit_dmg), HeroStats.MAX_CRIT_DMG + _full("a4")), "crit damage: gems' cap + %s (%.3f)" % [_pct(_full("a4")), float(capped.crit_dmg)])
	check(is_equal_approx(float(capped.lifesteal), HeroStats.MAX_LIFESTEAL + _full("d5")), "lifesteal: gems' cap + %s (%.3f)" % [_pct(_full("d5")), float(capped.lifesteal)])
	check(is_equal_approx(float(capped.cdr), HeroStats.MAX_CDR + _full("m4") + _full("m1", 10)), "cdr: gems' cap + %s (%.3f)" % [_pct(_full("m4") + _full("m1", 10)), float(capped.cdr)])
	# Guard: a separate cut with the buffs', never past 45% in all.
	var far := Time.get_ticks_msec() + 60000
	check(BuffBook.absorb([], 1000, 0.06) == 940, "6% guard alone: 1000 -> 940")
	check(BuffBook.absorb([{"until": far, "guard": 0.2}], 1000, 0.06) == int(ceil(1000.0 * 0.8 * 0.94)), "with a 20%% guard buff: multiplicative (%d)" % BuffBook.absorb([{"until": far, "guard": 0.2}], 1000, 0.06))
	check(BuffBook.absorb([{"until": far, "guard": 0.45}], 1000, 0.06) == 550, "a 45% guard buff: the total stays at 45%")
	check(BuffBook.absorb([{"until": far, "guard": 0.42}], 1000, 0.06) == 550, "42% + 6%: capped at 45%")
	check(BuffBook.absorb([], 1000) == 1000, "no guard, no cut")
	# Guild war power counts pierce and guard (0 without those nodes).
	check(GuildWarData.power_of(full) > GuildWarData.power_of(base), "guild war power counts the tree's pierce and guard")
	check(is_equal_approx(GuildWarData.power_of(base), sqrt(float(base.atk) * float(base.max_hp) * (1.0 + float(base.def) / 100.0))), "power unchanged without them")
	# A rival / guild fighter's own pierce (rstats), and its guard on the blows it takes.
	var rival := Rival.new()
	rival.rstats = {"pierce": 0.2, "guard": 0.06}
	check(is_equal_approx(ClassRoles.own_pierce(rival), 0.2) and is_equal_approx(ClassRoles.pierced(rival, 100.0), 80.0), "a fighter's own pierce: 100 DEF -> 80")
	rival.free()
	check(ClassRoles.own_pierce(null) == 0.0, "no attacker, no pierce")


func _live_hero() -> void:
	hero_at(&"warrior", 500)
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	for id in OPENERS:
		Game.tree_spend(id, int(OPENERS[id]))
	hero.refresh_stats()
	await get_tree().process_frame
	var crit0 := hero.crit_mult()
	var cdr0 := float(hero.stats.cdr)
	var skill: Dictionary = ClassData.pool(&"warrior")[0]
	var cd0 := hero.cooldown_of(skill)
	var hits0 := _hit_taken(hero)
	check(is_equal_approx(ClassRoles.pierced(hero, 100.0), 100.0), "no pierce before the points")
	for id in SPECIALS:
		check(Game.tree_spend(id, int(SPECIALS[id])), "the hero spends %d on %s" % [int(SPECIALS[id]), id])
	hero.refresh_stats()
	check(is_equal_approx(hero.crit_mult() - crit0, _full("a4")), "the hero's crits hit %s harder (%.2f -> %.2f)" % [_pct(_full("a4")), crit0, hero.crit_mult()])
	check(is_equal_approx(ClassRoles.pierced(hero, 100.0), 100.0 * (1.0 - _full("a5"))), "the hero's hits see %s less DEF" % _pct(_full("a5")))
	check(is_equal_approx(float(hero.stats.cdr) - cdr0, _full("m4")) and is_equal_approx(hero.cooldown_of(skill), cd0 * (1.0 - float(hero.stats.cdr)) / (1.0 - cdr0)), "the hero's cooldowns %s shorter (%.3f -> %.3f)" % [_pct(_full("m4")), cd0, hero.cooldown_of(skill)])
	var hits1 := _hit_taken(hero)
	var kept := 1.0 - _full("d4")
	check(hits1 == int(ceil(float(hits0) * kept)) or absi(hits1 - int(round(float(hits0) * kept))) <= 1, "the hero takes %s less (%d -> %d)" % [_pct(_full("d4")), hits0, hits1])
	var max_hp := int(hero.stats.max_hp)
	Game.profile.hp = max_hp / 2
	hero._leech_left = 0.0
	hero._leech(10000)
	var healed := int(10000.0 * _full("d5"))
	check(absi(int(Game.profile.hp) - (max_hp / 2 + healed)) <= 1, "lifesteal %s: 10000 dealt heals %d (%d)" % [_pct(_full("d5")), healed, int(Game.profile.hp) - max_hp / 2])
	field.queue_free()
	await field.tree_exited


## HP the hero loses to a 5000 raw blow (no dodge, no invulnerability).
func _hit_taken(hero: Hero) -> int:
	hero.stats["dodge"] = 0.0
	hero._invulnerable_until = 0
	Game.profile.hp = 10000000
	var before := int(Game.profile.hp)
	hero.take_damage(50000.0, null)
	return before - int(Game.profile.hp)


func _ai() -> void:
	for style in StarTree.STYLE_PATHS:
		check(StarTree.spent_of(StarTree.auto(0, style)) == 0, "%s: no point at ★0" % style)
		for stars in [37, 160, 300, 444, 500]:
			var t := StarTree.auto(stars, style)
			check(StarTree.spent_of(t) == stars and t == StarTree.auto(stars, style) and StarTree.repair(t, stars) == t, "%s ★%d: every point spent, legally, the same every time" % [style, stars])
	var hit := StarTree.auto(340, "บุก")
	check(int(hit.a4) == 40 and int(hit.a5) == 40 and int(hit.a8) == 20 and int(hit.d1) == 40, "บุก: the warrior's path to its end first, then the guardian's")
	var tank := StarTree.auto(350, "ถึก")
	check(int(tank.d4) == 40 and int(tank.d8) == 20 and int(tank.a1) == 40 and int(tank.a2) == 10 and int(tank.m1) == 0, "ถึก: the guardian's path first")
	var crit := StarTree.auto(120, "คริ")
	check(int(crit.a1) == 40 and int(crit.a2) == 40 and int(crit.a3) == 40 and int(crit.a4) == 0, "คริ: crit and haste before crit damage")
	var skill := StarTree.auto(310, "ชำนาญ")
	check(int(skill.m1) == 40 and int(skill.m8) == 20 and int(skill.a1) == 10, "ชำนาญ: the master's path first")
	check(StatBuild.style_for_class("defender") == "ถึก" and StatBuild.style_for_class("priest") == "ชำนาญ" and StatBuild.style_for_class("bard") == "ชำนาญ" and StatBuild.style_for_class("summoner") == "ชำนาญ" and StatBuild.style_for_class("mage") == "บุก", "a companion's style by its role")
	var m := {"class": "mage", "name": "Star500 AI", "level": 100, "stars": 360, "frac": 0.0, "divine_frac": 0.0}
	var sheet := WorldPlayers.profile(m)
	var plan := StarTree.auto_all(360, WorldPlayers.style_of(m), "mage")
	check(sheet.paragon.tree == plan.tree and sheet.paragon.skills == plan.skills and not sheet.paragon.has("alloc") and not sheet.paragon.has("special"), "a world player's sheet spends its tree by its style (%s)" % WorldPlayers.style_of(m))
	check(StarTree.spent_of(sheet.paragon.tree) + SkillPath.spent_of(sheet.paragon.skills) == 360, "every one of its 360 points")
	var own := HeroStats.extra_shares(sheet)
	check(is_equal_approx(float(HeroStats.compute(sheet).pierce), float(own.get("pierce", 0.0))) and is_equal_approx(float(own.get("pierce", 0.0)), float(StarTree.bonus_of(sheet.paragon.tree).get("pierce", 0.0)) + float(StatBuild.bonus(sheet).get("pierce", 0.0))), "and it counts in its stats")
	var party := Game.party_profile({"class": "defender", "name": "Star500 Mate", "level": 100, "stars": 320})
	check(party.paragon.tree == StarTree.auto_all(320, "ถึก", "defender").tree and party.paragon.tree == StarTree.auto(320, "ถึก") and int(party.paragon.tree.d4) == 40 and float(HeroStats.compute(party).guard) >= 0.10, "a companion's sheet spends its tree by role (guard %.3f)" % float(HeroStats.compute(party).guard))
	var healer := Game.party_profile({"class": "priest", "name": "Star500 Heal", "level": 100, "stars": 360})
	var heal_plan := StarTree.auto_all(360, "ชำนาญ", "priest")
	check(healer.paragon.tree == heal_plan.tree and healer.paragon.skills == heal_plan.skills and int(healer.paragon.tree.m1) == 40, "a healer companion: the master's path (cooldowns) (%s)" % str(healer.paragon.tree))
	check(StarTree.spent_of(healer.paragon.tree) + SkillPath.spent_of(healer.paragon.skills) == 360, "its skill path and tree share its 360 points")
	check(StatBuild.total_spent(party) == StatBuild.points_for(100, 320), "a companion's stat points are all spent, its level's and its stars' (%d of %d)" % [StatBuild.total_spent(party), StatBuild.points_for(100, 320)])
	# The pace model: endless play reaches ★500, past ★300 the stars take longer.
	var steps := WorldPlayers._steps()
	check(steps.size() == Game.MAX_LEVEL + Game.PARAGON_MAX, "the progress table runs to ★500 (%d)" % steps.size())
	var full := WorldPlayers.progress_for(1e10, 0.3)
	check(int(full.stars) == 500, "endless play reaches ★500")
	var to300 := steps[Game.MAX_LEVEL - 1 + 300] - steps[Game.MAX_LEVEL - 1]
	var to500 := steps[Game.MAX_LEVEL - 1 + 500] - steps[Game.MAX_LEVEL - 1 + 300]
	check(to500 > to300 * 1.5, "★300 -> ★500 takes longer than ★0 -> ★300 (%.0f vs %.0f probe minutes)" % [to500, to300])
	var tanky := GuildWarData.tank_build({"profile": WorldPlayers.profile({"class": "lancer", "name": "Star500 Tank", "level": 100, "stars": 340, "frac": 0.0, "divine_frac": 0.0})})
	check(tanky.profile.paragon.tree == StarTree.auto_all(340, "ถึก", "lancer").tree and int(tanky.profile.paragon.tree.d4) == 40, "a guild leader's tank build: the guardian's path first")


func _saves() -> void:
	hero_at(&"darklord", 500)
	for path in StarTree.STYLE_PATHS["บุก"]:
		for id in path:
			Game.tree_spend(String(id), 40)
	check(Game.tree_points() == 0 and StarTree.spent_of(Game.paragon().tree) == 500, "a ★500 hero spends all 500 points")
	check(Game._valid_profile(Game.profile), "a ★500 hero with every point spent passes the save check")
	check(Game.save_code_roundtrip(), "and the save code")
	var spent: Dictionary = Game.paragon().tree.duplicate()
	Game.slot = 1
	check(Game.save(), "it saves")
	Game.paragon().tree.a1 = 0
	check(Game.load_game(1) and Game.paragon().tree == spent and int(Game.paragon().level) == 500, "the tree comes back from the save file")
	var bundle := Game.build_cloud_bundle()
	var cloud: Variant = bundle.slots.get("1")
	check(cloud is Dictionary and int(cloud.paragon.tree.d4) == int(spent.d4) and int(cloud.paragon.tree.a8) == 20, "the cloud bundle carries it")
	var bad: Dictionary = Game.profile.duplicate(true)
	bad.paragon.tree.a1 = 41
	check(not Game._valid_profile(bad), "41 points in a node refused")
	bad = Game.profile.duplicate(true)
	bad.paragon.tree.a8 = 21
	check(not Game._valid_profile(bad), "21 in a rank-5 node refused")
	bad = Game.profile.duplicate(true)
	bad.paragon.tree["bogus"] = 1
	check(not Game._valid_profile(bad), "an unknown node refused")
	bad = Game.profile.duplicate(true)
	bad.paragon.tree = [1]
	check(not Game._valid_profile(bad), "a tree that is not a dictionary refused")
	bad = Game.profile.duplicate(true)
	bad.paragon.tree.a1 = 1.5
	check(not Game._valid_profile(bad), "a fraction refused")
	bad = Game.profile.duplicate(true)
	bad.paragon.level = 310
	bad.paragon.tree = {"a1": 40, "a2": 40, "a3": 40, "a4": 40, "a5": 40, "a6": 40, "a7": 40, "a8": 20, "d1": 11}
	check(not Game._valid_profile(bad), "more points than stars refused")
	bad.paragon.tree.d1 = 10
	check(Game._valid_profile(bad), "exactly the earned points pass")
	bad.paragon.tree = {"a1": 9, "a2": 1}
	check(not Game._valid_profile(bad), "a point on a closed node refused")
	# Repair: closed nodes and points past what the stars earned come off (the highest
	# ranks first), idempotent.
	var trim := StarTree.repair({"a1": 40, "a2": 40, "a4": 30, "d2": 5, "m1": 3, "bogus": 9}, 100)
	check(trim == StarTree.clean({"a1": 40, "a2": 40, "a4": 17, "m1": 3}), "repair drops closed nodes and trims the top ranks to the earned points (%s)" % str(trim))
	check(StarTree.repair(trim, 100) == trim, "repair is idempotent")
	var cut := StarTree.repair({"a1": 40, "a2": 12, "a4": 40}, 50)
	check(cut == StarTree.clean({"a1": 40, "a2": 10}), "a rank losing its points closes the one above (%s)" % str(cut))
	# A save from before the tree (the retired five stats and special pool) loads and
	# repairs to an empty tree; its old pools stay valid but count for nothing.
	var old: Dictionary = Game.profile.duplicate(true)
	old.paragon = {"level": 500, "exp": 0, "points": 300, "spent": 300, "alloc": {"atk": 60, "def": 60, "hp": 60, "crit": 60, "haste": 60},
		"special": {"cdmg": 40, "pierce": 40, "guard": 40, "leech": 40, "cdr": 40}}
	check(Game._valid_profile(old), "a ★500 save from before the tree passes")
	var fixed := Game._repair(old.duplicate(true))
	check(StarTree.spent_of(fixed.paragon.get("tree", {})) == 0 and fixed.paragon.tree.size() == StarTree.NODES.size() and Game._valid_profile(fixed), "and repairs to an empty tree")
	var twice := Game._repair(fixed.duplicate(true))
	check(twice.paragon == fixed.paragon, "repairing twice changes nothing")
	var bare: Dictionary = fixed.duplicate(true)
	bare.paragon.erase("alloc")
	bare.paragon.erase("special")
	check(HeroStats.compute(fixed) == HeroStats.compute(bare), "its old pools give nothing")
	# The old pools' checks still guard what an old save may carry.
	bad = old.duplicate(true)
	bad.paragon.special.cdmg = 41
	check(not Game._valid_profile(bad), "an old special stat over 40 refused")
	bad = old.duplicate(true)
	bad.paragon.level = 310
	bad.paragon.special = {"cdmg": 11}
	check(not Game._valid_profile(bad), "more old special points than stars past 300 refused")
	var high: Dictionary = Game.profile.duplicate(true)
	var repaired := Game._repair(high.duplicate(true))
	check(repaired.paragon.tree == spent and int(repaired.paragon.level) == 500, "repair keeps a valid ★500 tree")


func _ui() -> void:
	hero_at(&"warrior", 300)
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"character")
	await get_tree().process_frame
	check(menu.find_child("StarTree", true, false) != null, "★300: the star tree shows")
	var closed := menu.find_child("Tree_a2_1", true, false) as Button
	check(closed != null and closed.disabled, "a closed node's buttons are disabled")
	check(menu.find_child("TreeReset", true, false) == null, "no reset before a point is spent")
	var plus := menu.find_child("Tree_a1_10", true, false) as Button
	check(plus != null and not plus.disabled, "the +10 button of a1")
	if plus:
		plus.pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		check(int(Game.paragon().tree.a1) == 10, "it spends 10 points on a1")
	var max_btn := menu.find_child("Tree_a2_max", true, false) as Button
	check(max_btn != null and not max_btn.disabled, "a2 opens on the page once a1 has %d" % StarTree.OPEN_AT)
	if max_btn:
		max_btn.pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
	check(int(Game.paragon().tree.a2) == 40 and Game.tree_points() == 250, "สุด fills a2 to its max (%d left)" % Game.tree_points())
	Game.paragon().level = 50
	Game.paragon().tree = StarTree.repair(Game.paragon().tree, 50)
	menu._rebuild()
	await get_tree().process_frame
	var full := menu.find_child("Tree_d1_1", true, false) as Button
	check(full != null and full.disabled and Game.tree_points() == 0, "no point left: the buttons are disabled")
	var found := false
	for label in menu.find_children("*", "Label", true, false):
		if (label as Label).text.contains("ต้นไม้ดาว"):
			found = true
	check(found, "the section header ต้นไม้ดาว")
	var reset := menu.find_child("TreeReset", true, false) as Button
	check(reset != null, "the reset button once points are spent")
	if reset:
		Game.profile.gold = Game.tree_reset_cost()
		reset.pressed.emit()
		await get_tree().process_frame
		check(StarTree.spent_of(Game.paragon().tree) == 0 and int(Game.profile.gold) == 0 and Game.tree_points() == 50, "the reset button gives every point back for its gold")
	menu.queue_free()
	await menu.tree_exited
	get_tree().paused = false
