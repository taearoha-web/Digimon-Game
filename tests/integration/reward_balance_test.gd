extends Node
## The rewards against plain hunting (one scale for all of them): the golden monster, the
## guild war, the world boss, the ★ fields' gold, the daily quests and the ranked duels.

var _fails := 0
var _checks := 0


func check(ok: bool, text: String) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		printerr("FAIL: ", text)


func _ready() -> void:
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	ZoneData.ensure()
	_fields()
	_golden()
	_boss()
	_war()
	_dailies()
	_duels()
	WorldPresence.clock_offset = 0.0
	print("REWARD BALANCE: %s | %d checks, %d failures" % ["PASS" if _fails == 0 else "FAIL", _checks, _fails])
	get_tree().quit(0 if _fails == 0 else 1)


## Gold an hour of plain hunting in a field, at the world players' pace.
func _hour(id: StringName) -> float:
	var z := ZoneData.get_zone(id)
	var sum := 0.0
	var n := 0
	for camp in z.camps:
		for mid in camp.monsters:
			sum += float(MonsterData.stats_for(StringName(mid), int(camp.levels[1])).gold)
			n += 1
	var star := int(z.get("star", 0))
	var level := int(z.level[1])
	var pace := WorldGear.kills_per_minute(Game.MAX_LEVEL if star > 0 or id == &"void" else mini(level, Game.MAX_LEVEL - 1), star)
	return sum / float(n) * pace * 60.0


func _fields() -> void:
	var void_hour := _hour(&"void")
	var boss_before := 0
	for id in [&"dawn_forest", &"crystal_valley", &"sky_citadel", &"eclipse_realm", &"lotus_sanctum", &"drowned_abyss", &"sky_dragon_isle", &"heaven_realm"]:
		var hour := _hour(id)
		print("  %s: %d gold an hour (the void %d)" % [id, int(hour), int(void_hour)])
		check(hour >= void_hour and hour <= void_hour * 1.6, "%s pays an hour as the void does, up to 1.6 times it in the highest" % id)
		var boss: Dictionary = ZoneData.get_zone(id).boss
		var gold := int(MonsterData.stats_for(StringName(boss.monster), int(boss.level)).gold)
		check(gold >= boss_before, "%s: its boss pays no less than the field's before (%d)" % [id, gold])
		boss_before = gold
	check(int(MonsterData.stats_for(&"void_golem", 100).gold) == 1515, "the void keeps its gold")


func _golden() -> void:
	var before := 0
	for id in ZoneData.ZONES:
		var z := ZoneData.get_zone(id)
		if not WorldEvents.golden_field(z):
			continue
		var gold := WorldEvents.golden_gold(z)
		check(gold >= 3000 and gold <= 300000, "%s: %d gold" % [id, gold])
		check(float(gold) <= _hour(id) * 0.5, "%s: a golden monster (%d) is at most half an hour of hunting (%d)" % [id, gold, int(_hour(id))])
	for at in range(6, 401):
		var g := WorldEvents.golden_gold({"level": [1, mini(at, 100)], "star": maxi(0, at - 100)})
		check(g >= before, "never less in a higher field (%d: %d)" % [at, g])
		before = g


func _boss() -> void:
	check(WorldEvents.boss_gold(100) == WorldEvents.BOSS_GOLD, "Lv.100: %d gold" % WorldEvents.BOSS_GOLD)
	for level in range(2, 101):
		check(WorldEvents.boss_gold(level) >= WorldEvents.boss_gold(level - 1), "Lv.%d: no less than a level below" % level)
	check(WorldEvents.boss_gold(10) < 12000, "Lv.10: %d gold" % WorldEvents.boss_gold(10))
	var roll := RandomNumberGenerator.new()
	roll.seed = 7
	for row in [[10, 0], [60, 0], [100, 0], [100, 60], [100, 149], [100, 200], [100, 360], [100, 500]]:
		var level := int(row[0])
		var stars := int(row[1])
		var jewels := WorldEvents.boss_jewels(level, stars)
		for id in jewels:
			check(ItemData.JEWELS.has(id) and int(jewels[id]) >= 1, "Lv.%d ★%d: %s x%d" % [level, stars, id, int(jewels[id])])
		check(jewels.size() == (4 if stars >= 200 else 3), "Lv.%d ★%d: a core from ★200 on (%s)" % [level, stars, jewels])
		for cls in ClassData.IDS:
			var piece := WorldEvents.boss_piece(cls, level, stars, roll)
			check(String(piece.get("class", "")) in [String(cls), ""] and int(piece.rarity) >= 3, "%s Lv.%d ★%d: a fine piece of the class" % [cls, level, stars])
			var tier := int(piece.get("star_tier", 0))
			check(tier <= stars and (stars < 50 or tier == mini(200, stars / 50 * 50)), "%s ★%d: the highest tier it can wear (%d)" % [cls, stars, tier])


func _war() -> void:
	check(GuildWarData.gold_reward(true) == 3000000 and GuildWarData.gold_reward(false) == 500000, "a war: 3,000,000 won, 500,000 lost")


func _dailies() -> void:
	var plain := GoalsData.reward_for(100)
	check(GoalsData.reward_for(100, 0) == plain and int(plain.gold) == 6120, "★0 keeps its daily reward (%s)" % plain)
	var top := GoalsData.reward_for(100, 500)
	check(int(top.gold) == 61200 and absi(int(top.exp) - int(plain.exp) * 10) <= 10, "★500: ten times (%s)" % top)
	for stars in range(1, 501):
		check(int(GoalsData.reward_for(100, stars).gold) > int(GoalsData.reward_for(100, stars - 1).gold), "★%d pays more than a star below" % stars)
	check(DailyPass.quest_gold(100, false, 500) == DailyPass.quest_gold(100, false) * 10 and DailyPass.quest_gold(100, true, 500) == DailyPass.quest_gold(100, true) * 10, "the pass quests too")
	check(DailyPass.quest_exp(100, false, 0) == DailyPass.quest_exp(100, false), "★0 pass quests unchanged")


func _duels() -> void:
	Game.new_profile(&"warrior", "Reward QA")
	Game.profile.level = 100
	WorldPresence.clock_offset = 1798171200.0 - WorldPlayers.now()
	var foe := {"member": {"level": 100, "class": "mage"}}
	check(int(Game.pvp_finish(true, false, foe, "คู่ซ้อม").gold) == 3000 and Game.pvp_bonus_left() == PvpData.STAR_WINS - 1, "★0: the plain 3,000")
	Game.paragon()["level"] = 500
	Game.profile["pvp"] = {}
	for k in PvpData.STAR_WINS + 3:
		Game.pvp().rp = 0
		var left := Game.pvp_bonus_left()
		check(left == maxi(0, PvpData.STAR_WINS - k), "win %d: %d bonus wins left" % [k + 1, left])
		var got := int(Game.pvp_finish(true, false, foe, "คู่ซ้อม").gold)
		check(got == (30000 if k < PvpData.STAR_WINS else 3000), "win %d of the day pays %d" % [k + 1, got])
	Game.pvp().rp = 0
	WorldPresence.clock_offset += 86400.0
	check(Game.pvp_bonus_left() == PvpData.STAR_WINS, "a new day, the bonus again")
	check(int(Game.pvp_finish(false, false, foe, "คู่ซ้อม").gold) == 600 and Game.pvp_bonus_left() == PvpData.STAR_WINS, "a loss pays the plain sum and uses no bonus win")
	check(Game._valid_profile(JSON.parse_string(JSON.stringify(Game.profile)) as Dictionary), "the save keeps its shape")
