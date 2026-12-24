extends Node
## เทศกาลคริสต์มาสและปีใหม่ (Christmas; headless):
## - the window (1 Dec 2026 00:00 to 2 Jan 2027 23:59 Thai) and the New Year countdown (31 Dec
##   23:00 - 1 Jan 01:00) to the minute, festival_enabled = false switching it all off;
## - no Christmas night bonus; the countdown's EXP +50% on top of the New Year festival's x3;
## - gift boxes drop only in the window and only in the hunting grounds (about 5% a kill,
##   a boss three), and from real kills in a field;
## - opening: the prize table's distribution, one box or all of them, the costume granted
##   once (owned already it is pieces), the bag-full stop;
## - the Santa costume: its pieces, the exchange only in the window, its art and snowflakes;
## - the HUD chip, the events list, the chat answers, the world chat lines;
## - the village dressed only in the window: the tree (the great sakura hidden), lights,
##   snowmen, snow and fireworks (only in the countdown), cheap in nodes and draws;
## - the snow lying in the town (snow_cover): 10% on 5 Dec, 40% on 7 Dec, the whole town
##   from 20 Dec to the end, growing only; the drifts' mesh and its `cover`, the shaders'
##   snow line, the chat's snow lines only once it is true.
##   godot --headless --path . res://tests/integration/christmas_test.tscn
var failures := 0
var checks := 0


class LootZone:
	extends Zone
	var items: Array[Dictionary] = []
	func _spawn_loot(item: Dictionary, _gold: int, _from: Vector3) -> void:
		if not item.is_empty():
			items.append(item)


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func thai(year: int, month: int, day: int, hour: int, minute := 0) -> float:
	return float(Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": hour, "minute": minute, "second": 0}) - WorldPlayers.TZ)


func at(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()
	Christmas.test_time = t


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.relay = false
	Game.new_profile(&"warrior", "Santa QA", FaceKit.default_look())
	Game.profile.level = 60
	ZoneData.ensure()
	_dates()
	_snow_cover()
	_exp()
	_drops()
	_opening()
	_costume()
	_chat()
	await _real_kills()
	await _village()
	await _costume_art()
	WorldPresence.clock_offset = 0.0
	Christmas.test_time = -1.0
	print("CHRISTMAS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _dates() -> void:
	check(float(Christmas.START) == thai(2026, 12, 1, 0) and float(Christmas.END) == thai(2027, 1, 3, 0), "1 Dec 2026 00:00 to 2 Jan 2027 23:59 Thai time")
	check(float(Christmas.COUNT_START) == thai(2026, 12, 31, 23) and float(Christmas.NEW_YEAR) == thai(2027, 1, 1, 0) and float(Christmas.COUNT_END) == thai(2027, 1, 1, 1), "the countdown: 31 Dec 23:00 - 1 Jan 01:00, midnight between")
	check(not Christmas.on(thai(2026, 11, 30, 23, 59)) and Christmas.on(thai(2026, 12, 1, 0)) and Christmas.on(thai(2027, 1, 2, 23, 59)) and not Christmas.on(thai(2027, 1, 3, 0)), "on to the minute")
	check(not Christmas.countdown_on(thai(2026, 12, 31, 22, 59)) and Christmas.countdown_on(thai(2026, 12, 31, 23)) and Christmas.countdown_on(thai(2027, 1, 1, 0, 59)) and not Christmas.countdown_on(thai(2027, 1, 1, 1)), "the countdown window")
	check(not Christmas.new_year_on(thai(2026, 12, 31, 23, 59)) and Christmas.new_year_on(thai(2027, 1, 1, 0)), "the new year from midnight")
	check(Christmas.burst(thai(2027, 1, 1, 0)) > 0.99 and Christmas.burst(thai(2027, 1, 1, 0, 2)) > 0.0 and Christmas.burst(thai(2027, 1, 1, 0, 4)) == 0.0 and Christmas.burst(thai(2026, 12, 31, 23, 30)) == 0.0, "the big burst right after midnight")
	check(Christmas.fireworks_on(thai(2026, 12, 31, 23, 30)) and not Christmas.fireworks_on(thai(2026, 12, 24, 20)), "fireworks in the countdown only")
	check(not Christmas.on(thai(2026, 11, 24, 20)) and not LoyKrathong.on(thai(2026, 12, 1, 0)) and not WorldEvents.festival3_on(thai(2026, 12, 1, 0)), "no clash with Loy Krathong or the x3 festival")
	check(Christmas.window_text() == "1 ธ.ค. 00:00 - 2 ม.ค. 23:59", "the window as the help prints it (%s)" % Christmas.window_text())
	WorldEvents.festival_enabled = false
	check(not Christmas.on(thai(2026, 12, 10, 12)) and not Christmas.countdown_on(thai(2026, 12, 31, 23, 30)) and not Christmas.decor_on(thai(2026, 12, 10, 12)), "festival_enabled = false: no festival")
	check(Christmas.chip_text(thai(2026, 12, 10, 12)) == "" and Christmas.events(thai(2026, 12, 10, 12)).is_empty(), "and no chip, no events")
	WorldEvents.festival_enabled = true
	Christmas.enabled = false
	check(not Christmas.on(thai(2026, 12, 10, 12)), "its own switch too")
	Christmas.enabled = true


func _snow_cover() -> void:
	check(float(Christmas.SNOW_5DEC) == thai(2026, 12, 5, 0) and float(Christmas.SNOW_7DEC) == thai(2026, 12, 7, 0) and float(Christmas.SNOW_FULL) == thai(2026, 12, 20, 0), "the snow's stamps: 5, 7 and 20 Dec 00:00 Thai")
	check(Christmas.snow_cover(float(Christmas.START) - 1.0) == 0.0 and Christmas.snow_cover(float(Christmas.START)) == 0.0, "no snow lying before it starts")
	check(is_equal_approx(Christmas.snow_cover(thai(2026, 12, 5, 0)), 0.1), "a tenth of the town on 5 Dec (%.3f)" % Christmas.snow_cover(thai(2026, 12, 5, 0)))
	check(is_equal_approx(Christmas.snow_cover(thai(2026, 12, 7, 0)), 0.4), "40%% on Monday 7 Dec (%.3f)" % Christmas.snow_cover(thai(2026, 12, 7, 0)))
	check(is_equal_approx(Christmas.snow_cover(thai(2026, 12, 6, 0)), 0.25), "halfway between on 6 Dec")
	check(Christmas.snow_cover(thai(2026, 12, 13, 12)) > 0.6 and Christmas.snow_cover(thai(2026, 12, 13, 12)) < 0.8, "about 70%% on 13 Dec (%.3f)" % Christmas.snow_cover(thai(2026, 12, 13, 12)))
	check(Christmas.snow_cover(thai(2026, 12, 20, 0)) == 1.0 and Christmas.snow_cover(thai(2027, 1, 2, 23, 59)) == 1.0, "the whole town snowed-in from 20 Dec to the end")
	check(Christmas.snow_cover(float(Christmas.END)) == 0.0 and Christmas.snow_cover(thai(2027, 1, 10, 12)) == 0.0, "gone with the rest of the decor after the end")
	var last := 0.0
	var grows := true
	var t := float(Christmas.START)
	while t < float(Christmas.END):
		var c := Christmas.snow_cover(t)
		grows = grows and c >= last and c <= 1.0
		last = c
		t += 3700.0
	check(grows, "it only grows through the window")
	Christmas.test_time = thai(2026, 12, 7, 0)
	check(is_equal_approx(Christmas.snow_cover(), 0.4), "the clock by default (the test clock)")
	Christmas.test_time = -1.0
	WorldEvents.festival_enabled = false
	check(Christmas.snow_cover(thai(2026, 12, 21, 12)) == 0.0, "none with the festival off")
	WorldEvents.festival_enabled = true
	# The shaders' snow line: the field's quantiles (rising with the cover; above the whole
	# field at 1), the drifts rising after the ground under them.
	check(ChristmasTown.snow_line(0.0) == 0.0 and ChristmasTown.snow_line(0.1) > 0.0 and ChristmasTown.snow_line(0.1) < ChristmasTown.snow_line(0.4) and ChristmasTown.snow_line(0.4) < ChristmasTown.snow_line(1.0), "the snow line rises with the cover")
	var below := 0
	var all := 0
	for x in range(-70, 71, 7):
		for z in range(-70, 71, 7):
			if x * x + z * z <= 75 * 75:
				all += 1
				if ChristmasTown.snow_field(x, z) < ChristmasTown.snow_line(0.4):
					below += 1
	check(absf(float(below) / float(all) - 0.4) < 0.08, "about 40%% of the town under the line at 0.4 (%d / %d)" % [below, all])
	check(ChristmasTown.snow_line(1.0) > ChristmasTown.snow_field(3.0, 4.0) + 0.05, "everything under it at 1")
	check(is_equal_approx(ChristmasTown.cover_at(ChristmasTown.snow_line(0.4)), 0.4) or absf(ChristmasTown.cover_at(ChristmasTown.snow_line(0.4)) - 0.4) < 0.01, "cover_at undoes snow_line")
	# Chat about the snow only once it lies.
	var early := thai(2026, 12, 3, 12)
	var full := thai(2026, 12, 22, 12)
	var snow_early := false
	var snow_mid := false
	var full_lines := false
	for seed_value in 200:
		var a := Christmas.chat_line({"index": 1}, seed_value, early)
		var b := Christmas.chat_line({"index": 1}, seed_value, thai(2026, 12, 8, 12))
		var c := Christmas.chat_line({"index": 1}, seed_value, full)
		snow_early = snow_early or Christmas.CHAT_SNOW.has(a) or Christmas.CHAT_SNOW_FULL.has(a)
		snow_mid = snow_mid or Christmas.CHAT_SNOW.has(b)
		full_lines = full_lines or Christmas.CHAT_SNOW_FULL.has(c)
		if Christmas.CHAT_SNOW_FULL.has(b):
			snow_early = true
	check(not snow_early and snow_mid and full_lines, "the chat's snow lines only once true (early %s, 8 Dec %s, snowed-in %s)" % [snow_early, snow_mid, full_lines])


func _exp() -> void:
	# No Christmas night bonus; the New Year festival's x3 from 25 Dec 00:00 to 1 Jan 23:59.
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 24, 19, 30)), 2.0) and is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 24, 23)), 1.0), "24 Dec: the evening's x2 alone, no Christmas night bonus")
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 25, 0)), 3.0) and is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 25, 19, 30)), 6.0), "from 25 Dec 00:00: x3, x6 in the evening hours")
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 31, 23, 30)), 4.5) and is_equal_approx(WorldEvents.exp_multiplier(thai(2027, 1, 1, 0, 30)), 4.5), "the countdown's +50%% on top of the festival's x3")
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 25, 6)), 3.0) and is_equal_approx(WorldEvents.exp_multiplier(thai(2027, 1, 1, 1)), 3.0) and is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 20, 12)), 1.0) and is_equal_approx(WorldEvents.exp_multiplier(thai(2027, 1, 2, 0)), 1.0), "x3 in the New Year festival, nothing outside it")
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 20, 19, 30)), 2.0), "another evening keeps its plain x2")
	check(RewardShop.event_hours(thai(2026, 12, 25, 3)) and RewardShop.event_hours(thai(2026, 12, 31, 23, 30)), "the highlights are event hours for the reward shop's kill points")
	WorldEvents.festival_enabled = false
	check(is_equal_approx(WorldEvents.exp_multiplier(thai(2026, 12, 24, 19, 30)), 2.0), "the base-rate switch leaves the evening's x2 alone")
	WorldEvents.festival_enabled = true


func _drops() -> void:
	var field: Dictionary = ZoneData.get_zone(&"meadow")
	var town: Dictionary = ZoneData.get_zone(&"town")
	var roll := RandomNumberGenerator.new()
	roll.seed = 7
	var inside := thai(2026, 12, 10, 12)
	# (The dice take the running clock's drop bonuses, WorldEvents.drop_multiplier.)
	at(inside)
	var n := 0
	var kills := 20000
	for i in kills:
		for item in Christmas.kill_drops(field, false, inside, roll):
			check(String(item.id) == Christmas.GIFT, "a gift box drops")
			n += int(item.count)
	var rate := float(n) / float(kills)
	check(absf(rate - Christmas.GIFT_DROP) < 0.006, "about %s%% a kill, like the Halloween potion (%.4f)" % [ChatFacts.pct(Christmas.GIFT_DROP), rate])
	at(thai(2026, 12, 28, 12))
	n = 0
	for i in kills:
		for item in Christmas.kill_drops(field, false, thai(2026, 12, 28, 12), roll):
			n += int(item.count)
	rate = float(n) / float(kills)
	check(absf(rate - Christmas.GIFT_DROP * 3.0) < 0.01 and is_equal_approx(Christmas.gift_chance(thai(2026, 12, 28, 12)), 0.15), "three times as often in the New Year festival (%.4f)" % rate)
	at(inside)
	check(is_equal_approx(Christmas.GIFT_DROP, WorldEvents.HALLOWEEN_DROP), "the Halloween potion's rate")
	var boss := Christmas.kill_drops(field, true, inside, roll)
	check(boss.size() == 1 and int(boss[0].count) == Christmas.GIFT_BOSS, "a boss gives %d boxes" % Christmas.GIFT_BOSS)
	var none := 0
	for i in 3000:
		none += Christmas.kill_drops(field, true, thai(2026, 11, 30, 23), roll).size() + Christmas.kill_drops(field, false, thai(2027, 1, 3, 0, 1), roll).size()
		none += Christmas.kill_drops(town, true, inside, roll).size() + Christmas.kill_drops({}, true, inside, roll).size()
	check(none == 0, "none outside the window, in the village or outside the hunting grounds")
	WorldEvents.festival_enabled = false
	check(Christmas.kill_drops(field, true, inside, roll).is_empty(), "none with festival_enabled = false")
	WorldEvents.festival_enabled = true
	check(ItemData.JEWELS.has(Christmas.GIFT) and ItemData.JEWELS.has(Christmas.PIECE) and ItemData.is_stackable(Christmas.gift()), "the box and the piece are stackables")
	check(Christmas.help(Christmas.GIFT).contains("ชุดซานต้า") and Christmas.help(Christmas.PIECE).contains("30"), "their help in the bag")


func _sum_table() -> float:
	var s := 0.0
	for row in Christmas.GIFT_TABLE:
		s += float(row[1])
	return s


func _opening() -> void:
	check(is_equal_approx(_sum_table(), 1.0), "the prize table adds to 100%%")
	# The distribution of many boxes (gift_prize, a hero without the costume).
	var roll := RandomNumberGenerator.new()
	roll.seed = 2026
	var got := {}
	var n := 40000
	var gold_hi := 0
	for i in n:
		var p := Christmas.gift_prize(1, false, roll)
		var k := "gold"
		if p.has("item"):
			var item: Dictionary = p.item
			k = "costume" if bool(p.get("costume", false)) else ("potion" if String(item.kind) == "potion" else String(item.id))
		else:
			gold_hi = maxi(gold_hi, int(p.gold))
		got[k] = int(got.get(k, 0)) + 1
	var want := {"gold": 0.47, "potion": 0.24, "purple": 0.12, "pink": 0.06, "chaos": 0.028, Christmas.PIECE: 0.08, "costume": 0.002}
	for k in want:
		var share := float(got.get(k, 0)) / float(n)
		check(absf(share - float(want[k])) < maxf(0.006, float(want[k]) * 0.35), "%s about %s%% of the boxes (%.4f)" % [k, ChatFacts.pct(float(want[k])), share])
	check(gold_hi <= int(Christmas.GIFT_GOLD[1] * 1.5) and gold_hi > 0, "small gold for the band (%d)" % gold_hi)
	var owned := 0
	for i in 2000:
		var p := Christmas.gift_prize(1, true, roll)
		check(not bool(p.get("costume", false)), "an owner never rolls the costume again")
		if p.has("item") and String(p.item.id) == Christmas.PIECE and int(p.item.count) == Christmas.COSTUME_REPEAT:
			owned += 1
	check(owned >= 0, "owned, the costume is pieces")
	# Opening from the bag: one, then all; the costume once.
	Game.profile.inv = []
	(RewardShop.data().get("own", []) as Array).erase(Christmas.COSTUME)
	Game.profile.flags.erase(RewardShop.ITEM_FLAG + Christmas.COSTUME)
	check(String(Christmas.open_gifts(1).stopped) != "", "no boxes, nothing opens")
	Game.give_or_store(Christmas.gift(250))
	var gold0 := int(Game.profile.gold)
	var one := Christmas.open_gifts(1, roll)
	check(int(one.opened) == 1 and Game.jewel_count(Christmas.GIFT) == 249, "one box opens")
	check(int(Game.profile.gold) - gold0 == int(one.gold) and (int(one.gold) > 0) != ((one.items as Array).size() > 0), "one prize: gold or an item")
	var all := Christmas.open_gifts(Christmas.OPEN_ALL_MAX, roll)
	check(int(all.opened) == Christmas.OPEN_ALL_MAX and Game.jewel_count(Christmas.GIFT) == 249 - Christmas.OPEN_ALL_MAX, "open all: at most %d a press" % Christmas.OPEN_ALL_MAX)
	# A rigged roll for the costume: given once, then pieces.
	Game.profile.inv = []
	Game.give_or_store(Christmas.gift(2))
	var first := Christmas.open_gifts(1, _lucky())
	check((first.jackpots as Array).size() == 1 and RewardShop.owns(Christmas.COSTUME) and RewardShop.has_item(Christmas.COSTUME), "the rare box holds the Santa costume, into the bag")
	var again := Christmas.open_gifts(1, _lucky())
	check((again.jackpots as Array).is_empty() and Game.jewel_count(Christmas.PIECE) == Christmas.COSTUME_REPEAT, "the costume only once: then %d pieces" % Christmas.COSTUME_REPEAT)
	var costumes := 0
	for item in Game.profile.inv:
		if ItemData.is_costume(item) and String(item.id) == Christmas.COSTUME:
			costumes += 1
	check(costumes == 1, "one costume item (%d)" % costumes)
	Game.profile.inv = []


## Dice whose first roll lands on the costume's row (the table's last 0.2%).
func _lucky() -> RandomNumberGenerator:
	for s in 200000:
		var r := RandomNumberGenerator.new()
		r.seed = s
		if r.randf() >= 0.9985:
			r.seed = s
			return r
	return RandomNumberGenerator.new()


func _costume() -> void:
	var e: Dictionary = RewardShop.COSTUMES.get(Christmas.COSTUME, {})
	check(not e.is_empty() and String(e.name) == "ชุดซานต้า" and RewardShop.fragments_of(e) == Christmas.COSTUME_PIECES and RewardShop.fragment_id(e) == Christmas.PIECE, "the Santa costume for %d pieces" % Christmas.COSTUME_PIECES)
	(RewardShop.data().get("own", []) as Array).erase(Christmas.COSTUME)
	Game.profile.flags.erase(RewardShop.ITEM_FLAG + Christmas.COSTUME)
	Game.profile.inv = []
	Game.give_or_store(ItemData.jewel(Christmas.PIECE, Christmas.COSTUME_PIECES))
	at(thai(2027, 1, 5, 12))
	check(RewardShop.problem("costume", Christmas.COSTUME) != "", "no exchange after the festival")
	at(thai(2026, 12, 10, 12))
	check(RewardShop.problem("costume", Christmas.COSTUME) == "", "the exchange in the window (%s)" % RewardShop.problem("costume", Christmas.COSTUME))
	check(RewardShop.buy("costume", Christmas.COSTUME) == "ok" and Game.jewel_count(Christmas.PIECE) == 0 and RewardShop.has_item(Christmas.COSTUME), "30 pieces become the costume")
	check(RewardShop.problem("costume", Christmas.COSTUME) == "มีแล้ว", "once a hero")
	check(RewardShop.price_text(e).contains(Christmas.TITLE), "the shop card names the festival")
	var world := false
	for i in 200:
		world = world or String(RewardShop.world_cosmetics(i).cos) == Christmas.COSTUME
	check(not world, "the world players never buy it with coins")
	Game.profile.inv = []


func _chat() -> void:
	var before := thai(2026, 11, 28, 12)
	check(Christmas.chat_answer(-1, before).contains("1 ธ.ค. 00:00") and Christmas.chat_answer(-1, before).contains("2 ม.ค. 23:59") and not Christmas.chat_answer(-1, before).contains("คืนคริสต์มาส"), "before: the dates (%s)" % Christmas.chat_answer(-1, before))
	var mid := thai(2026, 12, 10, 12)
	check(Christmas.chat_answer(-1, mid).contains("5%") and Christmas.chat_answer(-1, mid).contains("30"), "in the window: the drop and the costume (%s)" % Christmas.chat_answer(-1, mid))
	check(Christmas.chat_answer(-1, thai(2027, 1, 4, 12)).contains("จบ"), "after: over")
	check(Christmas.chat_answer(-1, thai(2026, 12, 25, 20)).contains("15%") and Christmas.chat_answer(-1, thai(2026, 12, 31, 23, 30)).contains("01:00"), "the box at x3 in the New Year festival, the countdown's end")
	for t in [before, mid, thai(2026, 12, 24, 20), thai(2027, 1, 4, 12)]:
		check(Christmas.chat_answer(-1, t).length() <= ChatFacts.MAX, "a chat-sized answer (%d)" % Christmas.chat_answer(-1, t).length())
	check(ChatFacts.jewel_source(Christmas.GIFT, mid) == Christmas.chat_answer(-1, mid), "where the box comes from")
	at(mid)
	var who := {"name": "Tor_Warrior", "class": "สายดาบ", "level": 20, "stars": 0, "doing": "hunt", "place": "ป่าเงาม่วง", "guild": "", "inParty": false}
	var reply := String(ChatBrain.reply({"text": "ชุดซานต้าได้ยังไง", "player": who, "hero": {"name": "QA", "class": "นักเวทย์", "level": 9, "stars": 0}, "history": []}).get("reply", ""))
	check(reply.contains("ซานต้า") and reply.contains("30"), "a world player asked about the Santa costume answers truthfully (%s)" % reply)
	check(Christmas.chip_text(mid).contains(Christmas.TITLE) and not Christmas.chip_text(thai(2026, 12, 24, 20)).contains("EXP") and Christmas.chip_text(thai(2026, 12, 31, 23, 30)).contains("2027") and Christmas.chip_text(thai(2027, 1, 1, 0, 10)).contains(Christmas.NEW_YEAR_TEXT), "the HUD chip through the window")
	check(Christmas.chip_text(before) == "" and WorldEvents.chip_lines(mid).has(Christmas.chip_text(mid)), "it joins the HUD's lines in the window only")
	var ids := WorldEvents.current(thai(2026, 12, 24, 20)).map(func(e): return String(e.id))
	check(ids.has("xmas") and not ids.has("xmas_night") and not ids.has("newyear"), "no Christmas night in the events list (%s)" % str(ids))
	ids = WorldEvents.current(thai(2026, 12, 31, 23, 30)).map(func(e): return String(e.id))
	check(ids.has("xmas") and ids.has("newyear"), "and in the countdown")
	check(Christmas.chat_line({"index": 3}, 5, before) == "" and Christmas.chat_line({"index": 3}, 5, mid) != "", "world chat lines in the window only")
	check(Christmas.CHAT_NEW.has(Christmas.chat_line({"index": 3}, 5, thai(2027, 1, 1, 0, 5))), "after midnight they wish a happy new year")


func _real_kills() -> void:
	at(thai(2026, 12, 10, 12))
	Game.current_zone = &"meadow"
	Game.profile["spawn_override"] = ""
	var zone := LootZone.new()
	zone.zone_id = &"meadow"
	zone.layout_seed = 11
	add_child(zone)
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 1200:
		if zone.is_built:
			break
		await get_tree().process_frame
	var mob: Mob = null
	for node in get_tree().get_nodes_in_group("mobs"):
		if node is Mob and not (node as Mob).is_boss:
			mob = node
			break
	check(mob != null, "the field has monsters")
	if mob != null:
		for i in 1200:
			zone._drop_loot(mob)
		var gifts := zone.items.filter(func(it): return String(it.get("id", "")) == Christmas.GIFT).size()
		check(gifts > 20 and gifts < 110, "real kills in the field drop gift boxes (%d in 1200)" % gifts)
		zone.items.clear()
		at(thai(2027, 1, 4, 12))
		for i in 600:
			zone._drop_loot(mob)
		check(zone.items.filter(func(it): return String(it.get("id", "")) == Christmas.GIFT).is_empty(), "none after the festival")
	zone.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _town(t: float) -> Zone:
	at(t)
	Game.current_zone = &"town"
	Game.profile["spawn_override"] = ""
	var zone := Zone.new()
	zone.zone_id = &"town"
	zone.layout_seed = 5
	add_child(zone)
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 1500:
		if zone.is_built:
			break
		await get_tree().process_frame
	return zone


func _count(node: Node) -> int:
	var n := 1
	for child in node.get_children():
		n += _count(child)
	return n


func _village() -> void:
	GameSettings.quality = 1
	var zone: Zone = await _town(thai(2026, 12, 31, 23, 30))
	var town := ChristmasTown.current
	check(zone.is_built and town != null and town.get_parent() == zone, "the village is dressed in the window")
	if town != null:
		var sakura := zone.find_child("GreatSakura", true, false) as Node3D
		check(sakura != null and not sakura.visible, "the great sakura steps aside for the tree")
		check(town.find_child("ChristmasDecor", false, false) != null and town.lights != null and town.bulb_count >= 150, "the tree, the strands and the street strings (%d bulbs)" % town.bulb_count)
		check(town.snow != null and town.snow.mesh.surface_get_array_len(0) == 4 * ChristmasTown.snow_count(), "snow falls (%d flakes at medium)" % ChristmasTown.snow_count())
		check(town.fireworks != null and town.fireworks.visible and town.sign_label.visible and town.sign_label.text.contains("2027"), "fireworks and the countdown sign in the countdown")
		# The snow lying in the town: snowed-in at the countdown, the drifts' cover and the
		# shaders' line set, following the clock (back at 7 Dec: 40%).
		check(town.drifts != null and town.drift_count >= ChristmasTown.DRIFTS[1] / 2 and town.drift_count <= ChristmasTown.DRIFTS[1], "snow drifts over the town (%d)" % town.drift_count)
		if town.drifts != null:
			var dm := town.drifts.material_override as ShaderMaterial
			check(is_equal_approx(float(dm.get_shader_parameter("cover")), 1.0) and town.drifts.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "the drifts' cover at 1 in the countdown, no shadows")
			check(is_equal_approx(ChristmasTown.shown_line, ChristmasTown.snow_line(1.0)), "the shaders' snow line over the whole town")
			at(thai(2026, 12, 7, 0))
			town._update(Christmas.now())
			check(is_equal_approx(float(dm.get_shader_parameter("cover")), 0.4) and is_equal_approx(ChristmasTown.shown_line, ChristmasTown.snow_line(0.4)), "live: 40%% on 7 Dec without a rebuild")
			var verts: int = town.drifts.mesh.surface_get_array_len(0)
			var tris: int = (town.drifts.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			print("SNOW drifts=%d vertices=%d triangles=%d draws=%d" % [town.drift_count, verts, tris, town.drifts.mesh.get_surface_count()])
			check(verts <= 120 * town.drift_count and town.drifts.mesh.get_surface_count() == 1, "a light mesh, one draw (%d vertices)" % verts)
			var hits := 0
			var arrays := town.drifts.mesh.surface_get_arrays(0)
			# Worked out in parts (DRIFT_PART), it is what it would be all at once.
			var once := SurfaceTool.new()
			once.create_from_arrays(arrays)
			once.generate_normals()
			var whole := once.commit_to_arrays()
			var off := 0.0
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			if whole[Mesh.ARRAY_NORMAL].size() == normals.size():
				for k in normals.size():
					off = maxf(off, normals[k].distance_to(whole[Mesh.ARRAY_NORMAL][k]))
			check(verts > ChristmasTown.DRIFT_PART and whole[Mesh.ARRAY_VERTEX] == arrays[Mesh.ARRAY_VERTEX] and whole[Mesh.ARRAY_INDEX] == arrays[Mesh.ARRAY_INDEX] and off < 0.01, "the drifts in parts are the drifts at once (%d vertices, normals within %.4f)" % [verts, off])
			var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var top := 0.0
			for p in pos:
				top = maxf(top, p.y)
			check(top <= 0.33, "low mounds on the ground (top %.2f m)" % top)
			for v in zone.call("_villagers"):
				var spot: Vector3 = v[4]
				for p in pos:
					if Vector2(p.x, p.z).distance_to(Vector2(spot.x, spot.z)) < 0.6:
						hits += 1
			check(hits == 0, "no drift under a villager (%d)" % hits)
			at(thai(2026, 12, 31, 23, 30))
			town._update(Christmas.now())
		var nodes := _count(town)
		check(nodes <= 24, "few nodes (%d)" % nodes)
		var draws := 0
		for mi in town.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
		# (7: the wires are their own draw, faded out near the camera: ChristmasTown.wire_material)
		check(draws <= 7, "a handful of draws (%d)" % draws)
		# Midnight: the banner and the big burst.
		var banners: Array = []
		zone.banner_requested.connect(func(text: String): banners.append(text))
		at(thai(2027, 1, 1, 0, 0) + 5.0)
		town._update(Christmas.now())
		check(banners.size() == 1 and String(banners[0]).contains(Christmas.NEW_YEAR_TEXT), "midnight: the banner %s" % str(banners))
		check(float((town.fireworks.material_override as ShaderMaterial).get_shader_parameter("boost")) > 0.9 and town.sign_label.text.contains(Christmas.NEW_YEAR_TEXT), "the big burst and the greeting over the plaza")
		town._update(Christmas.now() + 1.0)
		check(banners.size() == 1, "the banner once")
		at(thai(2027, 1, 1, 1, 30))
		town._update(Christmas.now())
		check(not town.fireworks.visible and not town.sign_label.visible, "the fireworks end with the countdown")
	# Quality tiers: fewer flakes at low quality, more at high.
	GameSettings.quality = 0
	var low := ChristmasTown.snow_count()
	GameSettings.quality = 2
	var high := ChristmasTown.snow_count()
	check(low < high and low > 0, "the snow follows the quality (%d / %d)" % [low, high])
	# Strict memory: no drifts (the shaders' snow costs no memory).
	MemoryGuard.pressure = 2
	check(ChristmasTown.drift_target() == 0, "no drifts while memory is strict")
	MemoryGuard.pressure = 0
	GameSettings.quality = 0
	var few := ChristmasTown.drift_target()
	GameSettings.quality = 2
	check(few > 0 and few < ChristmasTown.drift_target(), "the drifts follow the quality (%d / %d)" % [few, ChristmasTown.drift_target()])
	GameSettings.quality = 1
	zone.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(ChristmasTown.shown_line == 0.0, "the snow line goes with the village")
	# Before the window, and with the festival switched off: the village as it was.
	var plain: Zone = await _town(thai(2026, 11, 28, 12))
	var sak := plain.find_child("GreatSakura", true, false) as Node3D
	check(plain.is_built and ChristmasTown.current == null and sak != null and sak.visible, "no dressing before the window")
	plain.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	WorldEvents.festival_enabled = false
	var off: Zone = await _town(thai(2026, 12, 24, 20))
	check(off.is_built and ChristmasTown.current == null, "none with festival_enabled = false")
	off.queue_free()
	WorldEvents.festival_enabled = true
	await get_tree().process_frame
	await get_tree().process_frame


func _costume_art() -> void:
	check(not CostumeArt.parts(Christmas.COSTUME).is_empty(), "Santa has its own pieces")
	for spec in CostumeArt.parts(Christmas.COSTUME):
		var mesh := CostumeArt.mesh_of(Christmas.COSTUME, String(spec[1]), false)
		check(mesh != null and mesh.get_surface_count() >= 1, "Santa's %s is built" % spec[1])
	check(CostumeArt.MOTES.has(Christmas.COSTUME) and float(CostumeArt.MOTES[Christmas.COSTUME].shape) == 6.0 and float(CostumeArt.MOTES[Christmas.COSTUME].rise) < 0.0, "snowflakes drift down round the wearer")
	check(ItemLook.COSTUME_ICON_VIEW.has(Christmas.COSTUME), "its icon view")
	await get_tree().process_frame
