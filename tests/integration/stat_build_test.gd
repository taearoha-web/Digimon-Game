extends Node3D
## The build systems (the owner's MU-style rules), headless:
## - StatBuild: the spent points' shares with diminishing returns, the abilities at
##   100 / 200 points, the gear's stat needs (weapon main stat, armour VIT, jewels the
##   second stat; more for rarer, higher and enhanced pieces), equip refused when short,
##   a worn piece short of its need giving nothing, the reset (first free, then gold) and
##   the fill-for-gear button;
## - StarTree: a point a star, ranks opened by OPEN_AT points in the rank below, node
##   caps, repair, the gold reset, and the AI's tree spending every point;
## - the world players, the guild war's hired fighters and the companions: their points
##   meet their gear's needs and are all spent, by a style their name (or role) picks;
## - balance: every style's power within BALANCE of the others, per class and tier.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/stat_build_test.tscn
var checks := 0
var failures := 0
const BALANCE := 1.2


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.ticking = false
	Game.new_profile(&"warrior", "ค่าพลังQA", FaceKit.default_look())
	_soft()
	_needs()
	_equip()
	_compare()
	_reset()
	_tree()
	_skill_path()
	_ai()
	_balance()
	print("STAT BUILD: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _soft() -> void:
	check(is_equal_approx(StatBuild.effective(80), 80.0) and is_equal_approx(StatBuild.effective(150), 140.0) and is_equal_approx(StatBuild.effective(297), 238.2), "diminishing returns: 80 -> 80, 150 -> 140, 297 -> 238.2 (%.1f)" % StatBuild.effective(297))
	var p := {"class": "warrior", "attrs": {"str": 99, "int": 0, "dex": 0, "vit": 0}}
	check(StatBuild.unlocked(p).is_empty() and not StatBuild.bonus(p).has("pierce"), "no ability at 99")
	p.attrs.str = 100
	check(StatBuild.unlocked(p).size() == 1 and is_equal_approx(float(StatBuild.bonus(p).pierce), 0.08), "STR 100: แรงปะทะ, pierce 8%")
	p.attrs.str = 200
	var b := StatBuild.bonus(p)
	check(StatBuild.unlocked(p).size() == 2 and is_equal_approx(float(b.cdmg), 0.2 + 0.001 * StatBuild.effective(200)), "STR 200: both, crit damage 20%% plus the points' (%.3f)" % float(b.cdmg))
	p.attrs = {"str": 100, "int": 100, "dex": 97, "vit": 0}
	check(StatBuild.unlocked(p).size() == 2, "297 points reach two abilities at most (100 + 100 + 97)")


func _needs() -> void:
	var w := {"kind": "equip", "slot": "weapon", "level": 100, "rarity": 4, "plus": 15}
	check(StatBuild.need(w, "warrior") == {"stat": "str", "points": 73}, "a Lv.100 mythic +15 weapon asks STR 73 of a warrior (%s)" % [StatBuild.need(w, "warrior")])
	check(String(StatBuild.need(w, "mage").stat) == "int" and String(StatBuild.need(w, "archer").stat) == "dex", "the weapon asks the class's main stat")
	var a := {"kind": "equip", "slot": "armor", "level": 100, "rarity": 4, "plus": 15}
	check(StatBuild.need(a, "mage") == {"stat": "vit", "points": 38}, "the armour asks VIT (%s)" % [StatBuild.need(a, "mage")])
	var r := {"kind": "equip", "slot": "ring", "level": 100, "rarity": 4, "plus": 0}
	check(String(StatBuild.need(r, "darklord").stat) == "int" and String(StatBuild.need(r, "warrior").stat) == "dex" and String(StatBuild.need(r, "archer").stat) == "vit", "the jewels ask the second stat (DEX without one, VIT for a DEX class)")
	check(StatBuild.need({"kind": "equip", "slot": "wings", "level": 100, "rarity": 4}, "warrior").is_empty(), "the wings ask nothing")
	var common := {"kind": "equip", "slot": "weapon", "level": 1, "rarity": 0, "plus": 0}
	check(int(StatBuild.need(common, "warrior").points) == 0, "a Lv.1 common weapon asks nothing")
	var star := {"kind": "equip", "slot": "weapon", "level": 600, "rarity": 4, "plus": 15}
	check(int(StatBuild.need(star, "warrior").points) == int(floor(120.0 * 0.55 + 18.0)), "a ★500 piece counts as Lv.120 (%d)" % int(StatBuild.need(star, "warrior").points))
	# The heaviest full outfit a hero can wear leaves points to choose.
	var worst := 0
	for slot in ["weapon", "armor", "ring"]:
		worst += int(StatBuild.need({"kind": "equip", "slot": slot, "level": 600, "rarity": 4, "plus": 15}, "darklord").points)
	check(worst <= 240, "the heaviest outfit asks %d of the 297 points" % worst)


func _equip() -> void:
	Game.profile.level = 100
	Game.profile.points = 297
	Game.profile.attrs = {"str": 0, "int": 0, "dex": 0, "vit": 0}
	Game.profile.equip = {}
	var w := ItemData.generate(100, "warrior", Game.rng, 4, "weapon")
	w["plus"] = 10
	var need := int(StatBuild.need(w, "warrior").points)
	check(Game.equip_problem(w).begins_with("ต้องอัพ STR"), "short of STR: refused (%s)" % Game.equip_problem(w))
	check(ItemData.stat_lines(w).back() == "ต้องอัพ STR %d (ขาดอีก %d แต้ม)" % [need, need], "the tooltip line: " + String(ItemData.stat_lines(w).back()))
	# Each point put in shows at once: what is still lacking goes down one by one.
	Game.spend_point("str", 1)
	check(ItemData.stat_lines(w).back() == "ต้องอัพ STR %d (ขาดอีก %d แต้ม)" % [need, need - 1], "one point in: %s" % ItemData.stat_lines(w).back())
	Game.spend_point("str", 1)
	check(ItemData.stat_lines(w).back() == "ต้องอัพ STR %d (ขาดอีก %d แต้ม)" % [need, need - 2], "two points in: %s" % ItemData.stat_lines(w).back())
	check(Game.equip_problem(w) == "ต้องอัพ STR %d (ขาดอีก %d แต้ม)" % [need, need - 2], "the refusal says the same: %s" % Game.equip_problem(w))
	Game.spend_point("str", need - 2)
	check(ItemData.stat_lines(w).back() == "ต้องอัพ STR %d (ครบแล้ว)" % need, "met: %s" % ItemData.stat_lines(w).back())
	# The stats page lists, under STR, what asks for it and what each still lacks.
	var menu := GameMenu.new()
	Game.profile.equip["weapon"] = w
	Game.profile.attrs.str = need - 3
	var line := menu._stat_needs_text("str")
	check(line.contains(ItemData.name_of(w)) and line.contains("ต้องอัพ STR %d (ขาดอีก 3 แต้ม)" % need), "the stats page under STR: %s" % line)
	Game.profile.attrs.str = need - 2
	check(menu._stat_needs_text("str").contains("(ขาดอีก 2 แต้ม)"), "one more point: %s" % menu._stat_needs_text("str"))
	Game.profile.attrs.str = need
	check(menu._stat_needs_text("str").contains("ครบแล้ว 1 อย่าง") and not menu._stat_needs_text("str").contains("ขาดอีก"), "met: %s" % menu._stat_needs_text("str"))
	check(menu._stat_needs_text("int") == "", "nothing asks for INT: no line")
	menu.free()
	Game.profile.equip.erase("weapon")
	check(Game.equip_problem(w) == "", "STR %d: it goes on" % need)
	Game.profile.equip["weapon"] = w
	var with := HeroStats.compute(Game.profile)
	Game.profile.attrs.str = need - 1
	var short := HeroStats.compute(Game.profile)
	Game.profile.equip.erase("weapon")
	var bare := HeroStats.compute(Game.profile)
	check(with.atk > short.atk and is_equal_approx(float(short.atk), float(bare.atk)), "worn while short: it gives nothing (%d / %d / %d)" % [int(with.atk), int(short.atk), int(bare.atk)])
	Game.profile.equip["weapon"] = w
	Game.profile.attrs.str = 0
	Game.profile.points = 297
	check(StatBuild.missing_for(Game.profile) == {"str": need}, "what the worn gear lacks")
	check(Game.attr_fill_for_gear() == need and int(Game.profile.attrs.str) == need and int(Game.profile.points) == 297 - need, "the fill button puts exactly that")



## The bag's "compared with what you wear": old value -> new value and by how much, the
## new piece read as worn (its need met), what it still lacks said below it.
func _compare() -> void:
	var keep_equip: Dictionary = Game.profile.equip.duplicate()
	var keep_attrs: Dictionary = Game.profile.attrs.duplicate()
	Game.profile.equip = {}
	Game.profile.attrs = {"str": 0, "int": 0, "dex": 0, "vit": 0}
	var old := ItemData.generate(17, "warrior", Game.rng, 1, "amulet")
	var new := ItemData.generate(58, "warrior", Game.rng, 2, "amulet")
	var n := StatBuild.need(new, "warrior", int(Game.profile.get("adv", 0)))
	Game.profile.attrs = {"str": 0, "int": 0, "dex": 0, "vit": 0}
	if not StatBuild.need(old, "warrior").is_empty():
		Game.profile.attrs[String(StatBuild.need(old, "warrior").stat)] = int(StatBuild.need(old, "warrior").points)
	Game.profile.equip["amulet"] = old
	var menu := GameMenu.new()
	menu._detail = VBoxContainer.new()
	menu._build_compare(new)
	var texts: PackedStringArray = []
	for node in menu._detail.get_children():
		if node is Label:
			texts.append((node as Label).text)
	var joined := "\n".join(texts)
	var hp_old := int(round(float(HeroStats.gear_bonus({"class": "warrior", "level": Game.profile.level, "adv": Game.profile.get("adv", 0), "attrs": Game.profile.attrs, "equip": {"amulet": old}}).get("hp", 0))))
	var full: Dictionary = Game.profile.attrs.duplicate()
	if not n.is_empty():
		full[String(n.stat)] = maxi(int(full.get(String(n.stat), 0)), int(n.points))
	var hp_new := int(round(float(HeroStats.gear_bonus({"class": "warrior", "level": Game.profile.level, "adv": Game.profile.get("adv", 0), "attrs": full, "equip": {"amulet": new}}).get("hp", 0))))
	check(hp_new > hp_old and joined.contains("HP: เดิม %d → ใหม่ %d (ดีกว่า +%d)" % [hp_old, hp_new, hp_new - hp_old]), "a better amulet still short of its need: old -> new, better (%s)" % joined.replace("\n", " | "))
	check(n.is_empty() or StatBuild.short_of(Game.profile, new) <= 0 or joined.contains("ค่าของใหม่จะได้เมื่อใส่ได้: ต้องอัพ %s %d (ขาดอีก" % [StatBuild.NAMES[n.stat], int(n.points)]), "and what it still lacks")
	check(not joined.contains("HP: เดิม %d → ใหม่ 0" % hp_old), "the new piece's HP is not read as 0 while its need isn't met yet")
	menu._detail.free()
	menu.free()
	Game.profile.equip = keep_equip
	Game.profile.attrs = keep_attrs


func _reset() -> void:
	Game.profile.gold = 1000000
	Game.profile.attrs = {"str": 50, "int": 0, "dex": 30, "vit": 20}
	Game.profile.points = 197
	check(Game.attr_reset_cost() == 0 and Game.attr_reset() and int(Game.profile.points) == 297 and int(Game.profile.gold) == 1000000, "the first reset is free and gives every point back")
	Game.profile.attrs.vit = 100
	Game.profile.points = 197
	var cost := Game.attr_reset_cost()
	check(cost == StatBuild.RESET_COST_BASE + StatBuild.RESET_COST_PER_POINT * 100 and Game.attr_reset() and int(Game.profile.gold) == 1000000 - cost, "later resets cost gold (%d)" % cost)


func _tree() -> void:
	var para := Game.paragon()
	para["level"] = 50
	para["tree"] = StarTree.clean({})
	check(Game.tree_points() == 50, "a point a star")
	check(not Game.tree_spend("a2", 1) and StarTree.lock_text(para.tree, "a2") != "", "rank 2 closed with rank 1 empty")
	check(Game.tree_spend("a1", 9) and not StarTree.is_open(para.tree, "a2"), "9 points in rank 1: still closed")
	check(Game.tree_spend("a1", 1) and StarTree.is_open(para.tree, "a2") and StarTree.is_open(para.tree, "a3") and not StarTree.is_open(para.tree, "d2"), "10 in rank 1 opens the path's rank 2, not another path's")
	check(Game.tree_spend("a1", 99) and int(para.tree.a1) == 40, "a node stops at its max")
	check(Game.tree_points() == 10 and Game.tree_spend("d1", 99) and Game.tree_points() == 0, "no more than earned")
	var stats := HeroStats.compute(Game.profile)
	para["tree"] = StarTree.clean({})
	var plain := HeroStats.compute(Game.profile)
	check(absf(float(stats.max_hp) / float(plain.max_hp) - (1.0 + 10.0 * float(StarTree.NODES.d1[4]))) < 0.01, "d1 10 points: HP up by its share (%.3f)" % (float(stats.max_hp) / float(plain.max_hp)))
	check(StarTree.repair({"a1": 5, "a2": 40}, 500) == StarTree.clean({"a1": 5}), "repair: a closed node loses its points")
	check(StarTree.spent_of(StarTree.repair({"a1": 40, "d1": 40}, 50)) == 50, "repair: no more than earned")
	var bad: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(bad), "the plain profile is valid")
	bad.paragon = {"level": 500, "tree": {"a1": 5, "a2": 40}}
	check(not Game._valid_profile(bad), "a save with a closed node is refused")
	bad.paragon = {"level": 500, "tree": {"a1": 40, "a2": 40}}
	check(Game._valid_profile(bad), "a save with an open tree loads")
	for style in StatBuild.STYLE_ORDER:
		var t := StarTree.auto(500, style)
		check(StarTree.spent_of(t) == 500 and StarTree.repair(t, 500) == t, "the AI's %s tree spends all 500 by the rules" % style)
	check(StarTree.auto(500, "ถึก").d1 == 40 and StarTree.auto(500, "บุก").a1 == 40 and StarTree.auto(500, "ชำนาญ").m1 == 40, "each style goes down its own path")
	para["tree"] = StarTree.auto(100, "บุก")
	var gold := int(Game.profile.gold)
	check(Game.tree_reset() and int(Game.profile.gold) == gold - StarTree.reset_cost(StarTree.auto(100, "บุก")) and Game.tree_points() == 50, "the tree reset gives every point back for gold")


func _ai() -> void:
	WorldPlayers.ensure_until(float(WorldPlayers.START_UNIX) + 40.0 * 86400.0)
	var styles := {}
	var ok_points := true
	var ok_gear := true
	var lv100 := 0
	for i in WorldPlayers.size():
		var m := WorldPlayers.member(i)
		var p := WorldPlayers.profile(m)
		styles[WorldPlayers.style_of(m)] = true
		ok_points = ok_points and StatBuild.total_spent(p) == StatBuild.points_for(int(p.level), Game.party_stars(m))
		if int(p.level) >= 100:
			lv100 += 1
			ok_gear = ok_gear and StatBuild.missing_for(p).is_empty()
	check(styles.size() == StatBuild.STYLE_ORDER.size(), "every style among the world players (%s)" % [styles.keys()])
	check(ok_points, "every world player spent all its points")
	check(lv100 == 0 or ok_gear, "every Lv.100 world player meets its gear's needs (%d of them)" % lv100)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for grade in GuildWarData.GRADES:
		var f := GuildWarData.make_fighter(&"mage", grade, "ทดสอบ", rng)
		check(StatBuild.missing_for(f.profile).is_empty() and StatBuild.total_spent(f.profile) == StatBuild.points_for(100, GuildWarData.STARS), "a hired grade-%d fighter meets its gear's needs" % grade)
		var tank := GuildWarData.tank_build(f)
		check(StatBuild.missing_for(tank.profile).is_empty() and int(tank.profile.attrs.vit) > int(f.profile.attrs.vit) or WorldPlayers.style_of({"name": "ทดสอบ"}) == "ถึก", "the leader's build holds (more VIT)")
	var member := {"class": "defender", "name": "ทดสอบ", "level": 60, "stars": 0}
	var pp := Game.party_profile(member)
	check(StatBuild.total_spent(pp) == 177 and int(pp.attrs.vit) > int(pp.attrs.str), "a companion spends its points by its role (Defender: VIT)")


func _skill_path() -> void:
	var para := Game.paragon()
	para["level"] = 100
	para["tree"] = StarTree.clean({})
	para["skills"] = {}
	var lines := SkillPath.lines("warrior")
	check(lines.size() >= 4 and not lines.has("concentration"), "the warrior's damage lines, its buffs left out (%s)" % [lines])
	var line := String(lines[0])
	var skill := ClassData.find_skill(&"warrior", line)
	check(not Game.skill_path_spend(line, true, 1), "mastery closed before strength %d" % SkillPath.OPEN_AT)
	check(Game.skill_path_spend(line, false, 99) and para.skills[line] == [20, 0] and Game.tree_points() == 80, "strength stops at 20, from the star points")
	check(is_equal_approx(SkillPath.mult(Game.profile, skill), 1.0 + 20.0 * SkillPath.STRENGTH_PER) and is_equal_approx(SkillPath.mult(Game.profile, ClassData.find_skill(&"warrior", String(lines[1]))), 1.0), "+%d%%%% damage to that skill only" % int(round(2000.0 * SkillPath.STRENGTH_PER)))
	check(Game.skill_path_spend(line, true, 19) and is_equal_approx(SkillPath.cd(Game.profile, skill), 1.0 - SkillPath.MASTERY_CD_PER * 19.0) and not SkillPath.awakened(Game.profile, skill), "mastery 19: cooldown down, not yet awakened")
	var hero_skill: Dictionary = {}
	Game.profile.loadout = [line]
	check(Game.skill_path_spend(line, true, 1) and SkillPath.awakened(Game.profile, skill) and is_equal_approx(SkillPath.mult(Game.profile, skill), 1.0 + 20.0 * SkillPath.STRENGTH_PER + SkillPath.MASTER_BONUS), "mastery 20: awakened, its bonus damage on top")
	hero_skill = Game.loadout_skills()[0]
	check(bool(hero_skill.get("awakened", false)) and Color(hero_skill.color) != Color(skill.color), "the bar casts it in its awakened colour")
	var bad: Dictionary = Game.profile.duplicate(true)
	bad.paragon = {"level": 100, "skills": {line: [5, 3]}}
	check(not Game._valid_profile(bad), "a save with mastery under strength 10 is refused")
	bad.paragon = {"level": 100, "skills": {line: [20, 20]}, "tree": {"a1": 40}}
	check(Game._valid_profile(bad), "a save with a full skill and a tree within the stars loads")
	bad.paragon = {"level": 50, "skills": {line: [20, 20]}, "tree": {"a1": 40}}
	check(not Game._valid_profile(bad), "a save past its stars is refused")
	Game.profile.gold = 10000000
	check(Game.tree_reset() and Game.paragon().skills.is_empty() and Game.tree_points() == 100, "the tree reset gives the skill path's points back too")
	var all := StarTree.auto_all(500, "ชำนาญ", "mage")
	check(SkillPath.spent_of(all.skills) == 4 * 40 and StarTree.spent_of(all.tree) == 340, "the skill style grows its four strongest skills fully, the rest in the tree")
	check(SkillPath.spent_of(StarTree.auto_all(500, "บุก", "mage").skills) == 0, "the other styles keep to the paths")


## Power of one sheet: attack with its crit and haste (and its skill path: half the
## damage is skills) against staying power.
static func power(s: Dictionary, p: Dictionary = {}) -> float:
	var gain := 0.0
	var lines := SkillPath.lines(p.get("class", ""))
	for line in lines:
		gain += SkillPath.mult(p, {"id": line}) / SkillPath.cd(p, {"id": line}) - 1.0
	var skills := 1.0 + 0.5 * gain / maxf(1.0, float(lines.size()))
	var offence := skills * float(s.atk) * (1.0 + float(s.crit) * (HeroStats.CRIT_DAMAGE + float(s.crit_dmg) - 1.0)) * (1.0 + float(s.haste)) * (1.0 + 0.5 * float(s.pierce)) / (1.0 - minf(float(s.cdr), 0.5) * 0.3)
	var staying := float(s.max_hp) * (1.0 + float(s.def) / 100.0) / (1.0 - minf(float(s.guard), 0.45)) / (1.0 - float(s.dodge)) * (1.0 + 4.0 * float(s.lifesteal))
	return sqrt(offence * staying)


func _balance() -> void:
	var rng := RandomNumberGenerator.new()
	for tier in [[0, 50], [300, 200], [500, GuildWarData.DIVINE]]:
		var worst := 1.0
		var line := ""
		for cls in ClassData.IDS:
			rng.seed = 11
			var base := GuildWarData.make_fighter(cls, int(tier[1]), "x", rng)
			var powers := {}
			for style in StatBuild.STYLE_ORDER:
				var p: Dictionary = base.profile.duplicate(true)
				p["paragon"] = {"level": int(tier[0])}.merged(StarTree.auto_all(int(tier[0]), style, cls))
				p["attrs"] = StatBuild.ai_attrs(StatBuild.points_for(100, int(tier[0])), cls, int(p.adv), p.equip, style)
				powers[style] = power(HeroStats.compute(p), p)
			var hi: float = powers.values().max()
			var lo: float = powers.values().min()
			worst = maxf(worst, hi / lo)
			line += " %s %.2f" % [cls, hi / lo]
			if cls == &"warrior" or cls == &"mage":
				print("  %s ★%d %s" % [cls, int(tier[0]), powers])
		print("BALANCE ★%d:%s" % [int(tier[0]), line])
		check(worst <= BALANCE, "★%d: every style within x%.2f of the others (worst x%.2f)" % [int(tier[0]), BALANCE, worst])
