extends Node
## The world players talk to each other and sell through the chat (headless):
## - the chatter (WorldPresence.chat_tick, ChatThreads): busier than the old one line every
##   7 s, conversations where 1-3 others answer the opener a few seconds later, names and
##   real state in the lines (the field, its boss, the God title at ★300), never over the
##   rate cap nor two lines within MIN_GAP, no line twice; guild and party banter too;
## - buy requests (ChatTrade.parse) in several Thai phrasings, and lines that are not one;
## - a keeper who has it answers with the lot, the price and where its stall is (at most
##   three), through AiChat a few seconds after the hero's line; nobody has it: one answer
##   says so and where it comes from;
## - whatever is named is what is answered: every piece, potion and material of the game by
##   its full name, short names and sets, in a market that has them all (_named_things,
##   _short_names, _one_market), the names a line may mean are asked back (_asked_back), what
##   nobody may sell is told how it is got, lines that ask for nothing are left alone;
## - the hero's next line is about the same thing and keeper (_follow_ups), one request is
##   open at a time (_one_at_a_time), and the world players ask for certain things that
##   suit them (_players_ask);
## - a stall's stock follows its keeper's level and stars (StallStock.lots_for / seller): a
##   low-level keeper never lays out high-tier gear, jewels or potions.
##   godot --headless --path . res://tests/integration/chat_trade_test.tscn
var checks := 0
var failures := 0
var said: Array = []


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _hear(who: String, text: String, color: Color) -> void:
	said.append({"who": who, "text": text, "color": color, "at": WorldPresence.chat_clock(), "channel": "world"})


func _hear_channel(channel: String, who: String, text: String, color: Color) -> void:
	said.append({"who": who, "text": text, "color": color, "at": WorldPresence.chat_clock(), "channel": channel})


func _ready() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldPresence.enabled = true
	Game.new_profile(&"warrior", "ผู้ซื้อQA", FaceKit.default_look())
	Game.profile.level = 60
	Game.world_chat.connect(_hear)
	Game.channel_chat.connect(_hear_channel)
	_parse()
	_stock_by_level()
	_busy_time()
	_sellers()
	_nobody()
	await _through_chat()
	_named_things()
	_short_names()
	_not_requests()
	_asked_back()
	_never_sold()
	_one_market()
	await _follow_ups()
	await _one_at_a_time()
	_players_ask()
	await _cold_start()
	_threads()
	_chatter()
	_guild_and_party()
	WorldPresence.clock_offset = 0.0
	WorldPresence.chat_clock_override = -1.0
	print("CHAT TRADE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## A time with many players online (and every stall kept), days into the world.
func _busy_time() -> void:
	var best := 0
	var best_t := 0.0
	for h in 24:
		var t := float(WorldPlayers.START_UNIX) + 6.0 * 86400.0 + h * 3600.0
		var n := WorldPresence.online_count(t)
		if n > best:
			best = n
			best_t = t
	WorldPresence.clock_offset = best_t - WorldPlayers.now()
	check(best >= 6, "a busy hour has players online (%d)" % best)


func _parse() -> void:
	var cases := [
		["หาซื้อเพชรม่วง", "jewel", ["purple"]],
		["ซื้อยาแดง 50 ขวด", "potion", ["hp_s", "hp_m", "hp_l", "hp_xl", "hp_war", "hp_xxl", "hp_god"]],
		["มีใครขายเพชรชมพูไหม", "jewel", ["pink"]],
		["ใครมีเพชรชาออสบ้าง", "jewel", ["chaos"]],
		["WTB chaos", "jewel", ["chaos"]],
		["ขอซื้อยาเลือดมหาเทพ", "potion", ["hp_god"]],
		["อยากได้ hp_god 10 ขวด", "potion", ["hp_god"]],
		["หาซื้อขนปีกกริฟฟิน", "jewel", ["griffin_plume"]],
		["หาซื้อแก่นเทพหลอมเซต", "jewel", ["set_core"]],
		["หาซื้อเกล็ดบัวดารา", "jewel", ["lotus_scale"]],
		["ใครมีเกล็ดบัวบ้าง", "jewel", ["lotus_scale"]],
		["อยากได้ของทำมอนท์", "jewel", ["wolf_fang", "stag_antler", "griffin_plume", "drake_scale"]],
		["ใครขายยามานาบ้าง", "potion", ["mp_s", "mp_m", "mp_l", "mp_xl", "mp_xxl"]],
	]
	for c in cases:
		var req := ChatTrade.parse(String(c[0]))
		check(String(req.get("kind", "")) == String(c[1]) and Array(req.get("ids", [])) == Array(c[2]), "parse '%s' -> %s %s (%s)" % [c[0], c[1], c[2], req])
	var wings := ChatTrade.parse("มีใครขายปีกไหม")
	check(String(wings.get("kind", "")) == "equip" and String(wings.get("slot", "")) == "wings", "parse 'มีใครขายปีกไหม' -> wings (%s)" % wings)
	var sword := ChatTrade.parse("อยากได้ดาบ lv 100")
	check(String(sword.get("slot", "")) == "weapon" and Array(sword.get("bases", [])) == ["sword"] and int(sword.get("level", 0)) == 100, "parse 'อยากได้ดาบ lv 100' -> a sword near Lv.100 (%s)" % sword)
	var bow := ChatTrade.parse("รับซื้อธนู")
	check(Array(bow.get("bases", [])) == ["bow"], "parse 'รับซื้อธนู' -> a bow (%s)" % bow)
	var armor := ChatTrade.parse("หาซื้อเกราะ")
	check(String(armor.get("slot", "")) == "armor", "parse 'หาซื้อเกราะ' -> armour (%s)" % armor)
	var archer := ChatTrade.parse("หาซื้ออาวุธสายธนู")
	check(String(archer.get("class", "")) == "archer" and String(archer.get("slot", "")) == "weapon", "parse 'หาซื้ออาวุธสายธนู' -> an archer's weapon (%s)" % archer)
	for text in ["สวัสดีทุกคน", "หาตี้ไปล่าบอส", "ขายเพชรม่วงราคาถูก", "ซื้ออะไรดี", "เพชรม่วงดรอปที่ไหน", ""]:
		check(ChatTrade.parse(text).is_empty(), "'%s' is not a buy request" % text)
	# A buy request matches only what it names.
	var purple := ChatTrade.parse("หาซื้อเพชรม่วง")
	check(ChatTrade.matches(purple, ItemData.jewel("purple", 3)) and not ChatTrade.matches(purple, ItemData.jewel("pink", 3)) and not ChatTrade.matches(purple, ItemData.potion("hp_s", 3)), "เพชรม่วง matches purple jewels only")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var blade := ItemData.generate(100, &"warrior", rng, 3, "weapon")
	var low_blade := ItemData.generate(40, &"warrior", rng, 3, "weapon")
	check(String(ChatTrade.parse("หาซื้อทับทิม").get("kind", "")) != "gem", "no gem requests (the gem system is gone)")
	check(ChatTrade.matches(sword, blade) and not ChatTrade.matches(sword, low_blade) and not ChatTrade.matches(bow, blade), "a sword near Lv.100 matches, a Lv.40 one or a bow request does not")


func _stock_by_level() -> void:
	# Pure stock rule: a low-level keeper never lays out high-tier goods.
	var high_jewels := ["chaos", "feather", "set_core", "drake_scale", "griffin_plume"]
	for spec in StallStock.KINDS:
		for n in 60:
			var key := "Low|%s|%d" % [spec, n]
			var lots := StallStock.lots_for(key, spec, 8, 0, &"warrior")
			check(_summary(lots) == _summary(StallStock.lots_for(key, spec, 8, 0, &"warrior")), "the same stock for the same keeper and window (%s)" % key)
			for e in lots:
				var item: Dictionary = e.item
				match String(item.get("kind", "")):
					"equip":
						check(int(item.level) <= 8 and int(item.level) >= 5 and int(item.rarity) < 4 and String(item.slot) != "wings", "Lv.8 keeper: %s Lv.%d rarity %d" % [item.name, int(item.level), int(item.rarity)])
					"potion":
						check(String(item.id) in ["hp_s", "mp_s", "hp_m", "mp_m"], "Lv.8 keeper: no strong potion (%s)" % item.id)
					"jewel":
						check(not high_jewels.has(String(item.id)), "Lv.8 keeper: no high-tier jewel (%s)" % item.id)
					"gem":
						check(false, "Lv.8 keeper: no gems at all (%s)" % item.id)
			var mid := StallStock.lots_for(key, spec, 50, 0, &"warrior")
			for e in mid:
				var item: Dictionary = e.item
				if String(item.get("kind", "")) == "equip":
					check(int(item.level) <= 50 and int(item.level) >= 47, "Lv.50 keeper: gear of its level (Lv.%d)" % int(item.level))
				elif String(item.get("kind", "")) == "potion":
					check(not String(item.id) in ["hp_god", "hp_xxl", "mp_xxl", "hp_war"], "Lv.50 keeper: no endgame potion (%s)" % item.id)
				elif String(item.get("kind", "")) == "jewel":
					check(not String(item.id) in ["chaos", "feather", "set_core", "drake_scale"], "Lv.50 keeper: no Lv.100 jewel (%s)" % item.id)
	# A ★250 keeper has the endgame's goods somewhere among its windows.
	var seen := {}
	for n in 80:
		for e in StallStock.lots_for("Top|%d" % n, ["mixed", "jewel", "potion", "weapon"][n % 4], 100, 250, &"warrior"):
			var item: Dictionary = e.item
			var kind := String(item.get("kind", ""))
			if kind == "equip":
				check(int(item.level) <= StallStock.gear_cap(100, 250), "★250 keeper: gear up to its stars (Lv.%d)" % int(item.level))
				seen["star_gear"] = seen.get("star_gear", false) or int(item.level) > 100
				seen["wings"] = seen.get("wings", false) or String(item.slot) == "wings"
				seen["mythic"] = seen.get("mythic", false) or int(item.rarity) == 4
			elif kind == "jewel" or kind == "potion":
				seen[String(item.id)] = true
	check(bool(seen.get("star_gear", false)) and bool(seen.get("wings", false)) and bool(seen.get("mythic", false)), "a ★250 keeper lays out star gear, wings and mythic pieces (%s)" % [seen.keys()])
	check(seen.has("set_core") and seen.has("chaos") and seen.has("hp_god"), "and set cores, chaos jewels and the god potion (%s)" % [seen.keys()])
	# The real keepers early in the world: their stalls follow their level (at the festival's
	# EXP x3 the first of them reach Lv.100 and their first stars on the first day).
	var t := float(WorldPlayers.START_UNIX) + 0.3 * 86400.0
	var keepers := 0
	for i in WorldPlayers.size():
		if not WorldPlayers.in_town_style(i):
			continue
		var who := StallStock.seller(i, t)
		var stars := int(who.get("stars", 0))
		check(stars < SetGearData.STARS, "%s has no set stars on the first day (★%d)" % [WorldPlayers.entry(i).name, stars])
		for e in StallStock.full_stock(i, t):
			var item: Dictionary = e.item
			if String(item.get("kind", "")) == "equip":
				check(int(item.level) <= StallStock.gear_cap(int(who.level), stars) and (String(item.slot) != "wings" or int(who.level) >= Game.MAX_LEVEL), "%s (Lv.%d ★%d) sells %s Lv.%d" % [WorldPlayers.entry(i).name, int(who.level), stars, item.name, int(item.level)])
			elif String(item.get("kind", "")) == "jewel":
				check(not high_jewels.has(String(item.id)) or int(who.level) >= Game.MAX_LEVEL, "%s (Lv.%d) has no %s" % [WorldPlayers.entry(i).name, int(who.level), item.id])
		keepers += 1
	check(keepers >= 10, "every keeper checked (%d)" % keepers)


static func _summary(lots: Array[Dictionary]) -> Array:
	return lots.map(func(e): return "%s|%s|%d|%d" % [ItemData.name_of(e.item), JSON.stringify(e.item.get("stats", {})), int(e.item.get("count", 1)), int(e.price)])


## A request some stall now has: the first jewel or potion lot of the first keeper.
func _wanted() -> Dictionary:
	var t := WorldPresence.clock()
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if not bool(s.online) or String(s.doing) != "stall":
			continue
		for e in StallStock.stock(i, t):
			var kind := String(e.item.get("kind", ""))
			if kind == "jewel" or kind == "potion":
				return {"text": "หาซื้อ" + ItemData.name_of(e.item), "name": ItemData.name_of(e.item)}
	return {}


func _sellers() -> void:
	var want := _wanted()
	check(not want.is_empty(), "some stall has a jewel or a potion")
	if want.is_empty():
		return
	var req := ChatTrade.parse(String(want.text))
	var found := ChatTrade.offers(req)
	check(not found.is_empty(), "the stalls that have %s are found" % want.name)
	var t := WorldPresence.clock()
	for o in found:
		var s := WorldPlayers.state(int(o.index), t)
		check(bool(s.online) and String(s.doing) == "stall", "%s keeps a stall now" % o.name)
		check((o.lots as Array).all(func(e): return ChatTrade.matches(req, e.item)), "%s's lots all match" % o.name)
	var lines := ChatTrade.answers(req, -1.0, 7, "ผู้ซื้อQA")
	check(lines.size() >= 1 and lines.size() <= ChatTrade.MAX_SELLERS and lines.size() == mini(ChatTrade.MAX_SELLERS, found.size()), "1-%d keepers answer (%d of %d)" % [ChatTrade.MAX_SELLERS, lines.size(), found.size()])
	var last := 0.0
	for k in lines.size():
		var a: Dictionary = lines[k]
		var o: Dictionary = found[k]
		var text := String(a.text)
		print("chat_trade_test: %s: %s" % [a.speaker, text])
		check(int(a.index) == int(o.index) and String(a.speaker) == String(o.name), "the keeper with it answers (%s)" % a.speaker)
		check(text.contains(String(want.name)) and text.contains(StallStock._thousands(int(o.price))), "it names the lot and its price (%s)" % text)
		check(text.contains(ChatTrade.where_text(int(o.index))) and text.contains(String(TownPlan.district("market").name)), "it says where its stall is (%s)" % text)
		check(float(a.delay) > last and float(a.delay) < 12.0, "a few seconds after the one before (%.1f s)" % float(a.delay))
		last = float(a.delay)
	# Where words for every stall spot.
	# (Every stall is in the market, on one of its two sides.)
	var market := String(TownPlan.district("market").name)
	for spot in TownPlan.STALLS:
		check(ChatTrade.place_words(spot) == market + ("ฝั่งเหนือ" if spot.z < 0.0 else "ฝั่งใต้"), "a stall at %s has words (%s)" % [spot, ChatTrade.place_words(spot)])
	# And every other place somebody may stand at goes by its quarter's name.
	for d in TownPlan.DISTRICTS:
		check(ChatTrade.place_words(d.spot).contains(String(d.name)), "%s is told by its name (%s)" % [d.id, ChatTrade.place_words(d.spot)])


func _nobody() -> void:
	var scale_hint := ChatTrade.hint(ChatTrade.parse("หาซื้อเกล็ดบัวดารา"))
	check(scale_hint.contains(DrownedAbyssData.TITLE) and scale_hint.contains(DivineRegionData.TITLE) and scale_hint.contains("%d เกล็ด" % SetGearData.SCALES), "Lotus Scales come from both endgame maps, five a jewellery piece (%s)" % scale_hint)
	var req := ChatTrade.parse("หาซื้อแก่นเทพหลอมเซต")
	# Nobody has it: every matching lot already bought from the stalls.
	var t := WorldPresence.clock()
	for o in ChatTrade.offers(req, t):
		for e in o.lots:
			Game.profile.flags["stall|%s|%d|%d" % [o.name, StallStock.window(int(o.index), t), int(e.k)]] = 1
	check(ChatTrade.offers(req, t).is_empty(), "no stall has a set core now")
	var lines := ChatTrade.answers(req, t, 3, "ผู้ซื้อQA")
	check(lines.size() == 1, "one answer when nobody sells it (%d)" % lines.size())
	var text := String(lines[0].text)
	print("chat_trade_test: %s: %s" % [lines[0].speaker, text])
	check(text.contains("ไม่มีใครขาย") and text.contains("แก่นเทพหลอมเซต"), "it says nobody sells it (%s)" % text)
	check(text.contains(DrownedAbyssData.TITLE), "and where it drops (%s)" % text)
	var who := int(lines[0].index)
	check(who < 0 or (bool(WorldPlayers.state(who, t).online) and String(WorldPlayers.state(who, t).doing) != "stall"), "said by an online player who keeps no stall, or the system")


func _through_chat() -> void:
	var chat := AiChat.new()
	add_child(chat)
	await get_tree().process_frame
	var want := _wanted()
	said.clear()
	var why := chat.submit(String(want.get("text", "หาซื้อเพชรม่วง")), {"index": -1, "channel": "world"})
	check(why == "" and said.size() == 1 and String(said[0].who) == "ผู้ซื้อQA", "the hero's buy request is in the world chat (%s)" % [said])
	check(not chat.last_trade.is_empty() and chat.timed_count() >= 1, "it is read as a buy request and answers are coming (%d)" % chat.timed_count())
	chat._process(0.5)
	check(said.size() == 1, "nobody answers in the same instant")
	for n in 30:
		chat._process(0.5)
	check(said.size() >= 2 and said.size() <= 1 + ChatTrade.MAX_SELLERS and chat.timed_count() == 0, "the keepers answer within seconds (%d lines)" % (said.size() - 1))
	for k in range(1, said.size()):
		check(said[k].color == ChatTrade.SELLER_COLOR and WorldPlayers.index_of(String(said[k].who)) >= 0 and String(said[k].text).contains(String(want.get("name", ""))), "a keeper's answer: %s: %s" % [said[k].who, said[k].text])
	# Not a buy request: the usual answer (ChatBrain), not the stalls.
	said.clear()
	chat.last_trade = {}
	chat.submit("สวัสดีทุกคน", {"index": -1, "channel": "world"})
	check(chat.last_trade.is_empty(), "a greeting is not a buy request")
	chat.queue_free()
	await get_tree().process_frame


# --- What is named is what is answered ------------------------------------------------------

const PHRASES := ["อยากได้%s", "อยากซื้อ%s", "หาซื้อ%sครับ", "มีใครขาย%sไหม", "ใครมี%sบ้าง", "WTB %s", "รับซื้อ%s", "ใครขาย%sบ้างคะ", "ขอซื้อ%sหน่อย", "ตามหา%sอยู่ค่ะ"]
var _things: Array[Dictionary] = []


## One of everything a player may name: [{item, name, tag (its set), cls, slot}].
func _catalogue() -> Array[Dictionary]:
	if not _things.is_empty():
		return _things
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var seen := {}
	var add := func(item: Dictionary, tag: String) -> void:
		if not item.is_empty() and not seen.has(_bare(item) + String(item.get("class", ""))):
			seen[_bare(item) + String(item.get("class", ""))] = true
			_things.append({"item": item, "name": _bare(item), "tag": tag, "cls": String(item.get("class", "")), "slot": String(item.get("slot", ""))})
	for id in ItemData.JEWELS:
		add.call(ItemData.jewel(id), "goods")
	for id in ItemData.POTIONS:
		add.call(ItemData.potion(id), "goods")
	for cls in ClassData.CLASSES:
		for slot in ItemData.SLOTS:
			for stars in StarProgression.TIERS:
				add.call(StarProgression.item(StringName(cls), int(stars), slot, rng), "star%d" % int(stars))
			add.call(DivineGearData.item(StringName(cls), slot, rng), "divine")
			add.call(SetGearData.item(String(cls), slot), "set")
			add.call(Star350Gear.item(String(cls), slot), "sky")
			add.call(Star500Gear.item(String(cls), slot), "heaven")
			add.call(ChaturGear.item(String(cls), slot), "chatur")
			for level in range(5, 100, 10):
				add.call(ItemData.generate(level, StringName(cls), rng, 2, slot), "tier")
		add.call(DragonGearData.weapon(StringName(cls), rng), "dragon")
		add.call(DragonGearData.wings(StringName(cls), rng), "dragon")
		add.call(ItemData.wings(rng, String(cls), 3), "wings")
		add.call(StarWingData.item(String(cls), rng), "starwing")
		add.call(Star500Gear.item(String(cls), "wings"), "heaven")
		add.call(ChaturGear.item(String(cls), "wings"), "chatur")
	return _things


## A piece's name without its +, stars and grade word.
static func _bare(item: Dictionary) -> String:
	var name := ItemData.name_of(item)
	if name.begins_with("+"):
		name = name.substr(name.find(" ") + 1)
	if name.begins_with("★"):
		name = name.substr(name.find(" ") + 1)
	for adj in ItemData.RARITY_ADJ:
		if String(adj) != "":
			name = name.trim_suffix(" " + String(adj))
	return name


## Everything in the game by its full name, in every way of asking: that and nothing else.
func _named_things() -> void:
	var wrong := {}
	var asked := 0
	var spent := 0
	ChatTrade.parse("หาซื้อเพชรม่วง")
	for thing in _catalogue():
		var text := String(PHRASES[asked % PHRASES.size()]) % String(thing.name)
		asked += 1
		var from := Time.get_ticks_usec()
		var req := ChatTrade.parse(text)
		spent += Time.get_ticks_usec() - from
		if not ChatTrade.matches(req, thing.item):
			wrong[text] = "not taken for it (%s %s)" % [req.get("label", "-"), req.get("choices", "")]
			continue
		for other in _things:
			if other.name != thing.name and (other.slot == thing.slot or thing.slot == "") and ChatTrade.matches(req, other.item):
				wrong[text] = "also answered with %s" % other.name
				break
	for text in wrong.keys().slice(0, 25):
		printerr("  ", text, " -> ", wrong[text])
	check(asked >= 800 and wrong.is_empty(), "every thing by its full name is that thing alone (%d of %d wrong)" % [wrong.size(), asked])
	var each := float(spent) / 1000.0 / float(asked)
	print("chat_trade_test: %d names asked for, %.2f ms a line" % [asked, each])
	check(each < 1.5, "a line is read in a moment (%.2f ms)" % each)


## The short names and the ways players write: [what is typed, what it is: goods ids, or
## the words of a piece {tag, slot, cls, name, base, level, plus, rarity}].
func _short_names() -> void:
	var hp := ["hp_s", "hp_m", "hp_l", "hp_xl", "hp_war", "hp_xxl", "hp_god"]
	var mp := ["mp_s", "mp_m", "mp_l", "mp_xl", "mp_xxl"]
	var goods := [
		["อยากได้เพชรม่วง", ["purple"]], ["อยากซื้อเพชรม่วง", ["purple"]], ["หาซื้อม่วง 20 เม็ด", ["purple"]], ["หาซื้อเพชรมวง", ["purple"]], ["หาซื้อเพรชม่วง", ["purple"]], ["wtb purple 20", ["purple"]],
		["อยากได้ชมพู", ["pink"]], ["หาซื้อเพชร ชมพู", ["pink"]], ["อยากซื้อเพชรชาออส", ["chaos"]], ["หาซื้อชาออส 5", ["chaos"]], ["อยากได้เพชร", ["purple", "pink", "chaos"]],
		["หาซื้อเพชรม่วงกับเพชรชมพู", ["purple", "pink"]], ["อยากได้ขนนก", ["feather"]], ["ใครขายขนนกบ้าง", ["feather"]], ["อยากได้ขนกริฟฟิน", ["griffin_plume"]],
		["อยากซื้อแก่นเทพ", ["set_core"]], ["หาซื้อแก่นเซต", ["set_core"]], ["อยากได้แก่นเทวาลัย", ["heaven_core"]], ["หาซื้อแก่นเทวาลัย 3 ชิ้น", ["heaven_core"]], ["หาซื้อแก่นจตุรเทพ", ["chatur_core"]], ["อยากได้แก่นอาชีพจตุรเทพ", ["chatur_core"]],
		["อยากได้เขากวาง", ["stag_antler"]], ["หาซื้อเขาม้าทมิฬ", ["dark_steed_horn"]], ["หาซื้อเขาม้า", ["dark_steed_horn"]], ["อยากซื้อเขี้ยวหมาป่า", ["wolf_fang"]], ["หาซื้อเกล็ดเพลิง", ["drake_scale"]], ["อยากได้เกล็ดมังกรเพลิง", ["drake_scale"]],
		["หาซื้อเกล็ดมังกรโบราณ", ["dragon_scale"]], ["หาซื้อเกล็ดบัว", ["lotus_scale"]], ["หาซื้อเกร็ดบัวดารา", ["lotus_scale"]], ["อยากได้ไข่มังกร", ["sky_dragon_egg"]], ["หาซื้อลูกแก้วจิ้งจอก", ["fox_orb"]], ["อยากได้กล่องเทพมังกร", ["dragon_chest"]],
		["อยากได้ยาเลือด", hp], ["อยากซื้อยามานา", mp], ["หาซื้อยา", hp + mp], ["อยากได้ยาแดงเล็ก", ["hp_s"]], ["หาซื้อยาเลือดใหญ่ 50 ขวด", ["hp_l"]], ["หาซื้อยาเลือดสงคราม", ["hp_war"]], ["อยากได้ยามหาเทพ", ["hp_god"]], ["อยากซื้อยาเลือดเทพ", ["hp_xxl"]],
		["หาซื้อยามานายักษ์", ["mp_xl"]], ["อยากได้ลูกกวาด", ["candy"]], ["หาซื้อใบวาร์ป", ["town_scroll"]],
	]
	for c in goods:
		var req := ChatTrade.parse(String(c[0]))
		var got: Array = (req.get("ids", []) as Array).duplicate()
		var want: Array = (c[1] as Array).duplicate()
		got.sort()
		want.sort()
		check(got == want and not req.has("ask"), "'%s' is %s (%s %s)" % [c[0], want, got, req.get("ask", "")])
	var pieces := [
		["อยากได้ดาบจตุรเทพ", {"tag": "chatur", "slot": "weapon", "base": "sword"}], ["อยากซื้อแหวนเทวาลัย", {"tag": "heaven", "slot": "ring"}], ["หาซื้อปีกจตุรเทพ", {"tag": "chatur", "slot": "wings"}],
		["อยากได้สร้อยจตุรเทพ", {"tag": "chatur", "slot": "amulet"}], ["หาซื้อเกราะเทวาลัย", {"tag": "heaven", "slot": "armor"}], ["หาซื้อแหวนมังกรฟ้า", {"tag": "sky", "slot": "ring"}], ["อยากได้ดาบเทพมังกร", {"tag": "dragon", "slot": "weapon", "base": "sword"}],
		["หาซื้อปีกเทพมังกร", {"tag": "dragon", "slot": "wings"}], ["หาซื้อแหวนเทวลัย", {"tag": "heaven", "slot": "ring"}], ["อยากได้แหวน เทวาลัย", {"tag": "heaven", "slot": "ring"}], ["หาซื้อแหวนสุริยคราส", {"tag": "star200", "slot": "ring"}],
		["อยากซื้อหมวกราชันนภา", {"tag": "star150", "slot": "helm"}], ["หาซื้อรองเท้าผลึกคราม", {"tag": "star100", "slot": "boots"}], ["หาซื้อสร้อยอรุณพฤกษา", {"tag": "star50", "slot": "amulet"}],
		["อยากได้แหวน ★350", {"tag": "sky", "slot": "ring"}], ["หาซื้อแหวนดาว 350", {"tag": "sky", "slot": "ring"}], ["หาซื้อแหวน 350", {"tag": "sky", "slot": "ring"}], ["หาซื้อเกราะ 250 ดาว", {"tag": "set", "slot": "armor"}],
		["หาซื้ออาวุธสายธนู", {"slot": "weapon", "cls": "archer"}], ["อยากได้อาวุธนักบวชเทวาลัย", {"tag": "heaven", "slot": "weapon", "cls": "priest"}], ["หาซื้อแหวนสายดาบ ★150", {"tag": "star150", "slot": "ring", "cls": "warrior"}],
		["หาซื้อปีกพฤกษาเทพ", {"name": "ปีกพฤกษาเทพ"}], ["อยากได้ปีกพันดาบ", {"name": "ปีกพันดาบเทวะ"}], ["หาซื้อโล่สุริยคราส", {"name": "โล่ป้อมสุริยคราส"}], ["อยากได้หอกจตุรเทพ", {"tag": "chatur", "slot": "weapon", "base": "spear"}],
		["หาซื้อแหวนกับสร้อยเทวาลัย", {"tag": "heaven", "slots": ["ring", "amulet"]}], ["หาซื้อเกราะเทวาลัย +15", {"tag": "heaven", "slot": "armor", "plus": 15}], ["หาซื้อดาบ +9 Lv.80", {"slot": "weapon", "base": "sword", "plus": 9, "level": 80}],
		["อยากได้แหวนระดับเทพนิยาย", {"slot": "ring", "rarity": 4}], ["หาซื้อชุดเทวาลัย", {"tag": "heaven"}], ["หาซื้อชุด 250 ดาว", {"tag": "set"}], ["ใครพอมีแหวนจตุรเทพบ้าง", {"tag": "chatur", "slot": "ring"}], ["อยากได้ปีก", {"slot": "wings"}], ["looking for sword", {"slot": "weapon", "base": "sword"}], ["i want to buy a ring", {"slot": "ring"}],
	]
	for c in pieces:
		var req := ChatTrade.parse(String(c[0]))
		var bad := ""
		var right := 0
		for thing in _catalogue():
			var item: Dictionary = thing.item
			# The piece as it is, and forged and levelled as asked: only the asked one will do.
			var tries: Array = [item]
			if c[1].has("plus") and String(item.get("kind", "")) == "equip":
				var forged := item.duplicate(true)
				forged["plus"] = int(c[1].plus)
				forged["level"] = int(c[1].get("level", item.level))
				tries.append(forged)
			for one in tries:
				var fits := _is_piece(one, thing, c[1])
				if fits:
					right += 1
				if fits != ChatTrade.matches(req, one) and bad == "":
					bad = "%s %s" % ["misses" if fits else "takes", ItemData.name_of(one)]
		check(bad == "" and right > 0 and not req.has("ask"), "'%s' is just that: %s (%s %s, %d fit)" % [c[0], bad, req.get("label", "-"), req.get("ask", ""), right])


static func _is_piece(item: Dictionary, thing: Dictionary, want: Dictionary) -> bool:
	if String(item.get("kind", "")) != "equip":
		return false
	return not ((want.has("tag") and thing.tag != want.tag) or (want.has("slot") and thing.slot != want.slot) or (want.has("slots") and not (want.slots as Array).has(thing.slot))
		or (want.has("cls") and thing.cls != want.cls) or (want.has("name") and thing.name != want.name) or (want.has("base") and String(item.get("base", "")) != want.base)
		or (want.has("plus") and int(item.get("plus", 0)) != int(want.plus)) or (want.has("level") and int(item.get("level", 0)) != int(want.level)) or (want.has("rarity") and int(item.get("rarity", 0)) != int(want.rarity)))


func _not_requests() -> void:
	for text in ["หาปาร์ตี้ลงดันหน่อย", "หาเพื่อนไปตีบอส", "อยากได้เพื่อน", "ต้องการคนช่วยตีบอส", "ใครมีเวลาบ้าง", "ใครมีเวลายามเย็นไหม", "หากิลด์อยู่ครับ", "ใครมีกิลด์แนะนำบ้าง", "พยายามต่อไป", "ยามเฝ้าประตูอยู่ไหน", "ทางยาวจัง",
			"ขายเพชรม่วง 10 เม็ด", "ขายดาบ สนใจไหม", "ใครอยากได้แหวนเทวาลัยบ้าง", "ใครรับซื้อเพชรบ้าง", "ได้แหวนเทวาลัยแล้ว", "มีแหวนเทวาลัยแล้ว", "ซื้อเพชรม่วงมาแล้ว", "ไม่อยากได้ดาบ", "ไม่ซื้อนะ", "ไปซื้อข้าวก่อนนะ", "อยากซื้อข้าว", "ไปกินยาก่อน",
			"ดาบเทวาลัยดรอปที่ไหน", "อยากได้ปีกต้องทำยังไง", "เพชรม่วงใช้ทำอะไร", "แหวนอะไรดี", "ตีบวกแหวนได้ไหม", "the spot was scaled", "i am waiting for the string", "what a potent boss", "ring me later", "หาบอสไม่เจอ", "หาทางออกไม่เจอ", "ใครมีคำถามบ้าง",
			"อยากได้กำลังใจ", "อยากได้เสื้อใหม่", "อยากได้แหวนแต่งงาน", "อยากได้ขนมปัง", "อยากได้ปีกไก่ทอด", "หายาไม่เจอ", "ใครมีแฟนแล้วบ้าง", "หาทีมลงเขาวงกต", "ต้องการฮีลคนนึง", "วันนี้ยาวแน่", "อยากนอน", "อยากได้เวลเยอะๆ", "มีใครอยู่ไหม", "เขาว่ากันว่าบอสเกิดแล้ว", "แก่นของเกมคือสนุก", "ใครมีดิสกิลด์บ้าง", "ขอบคุณครับ", "ไม่มีเพชรเลย"]:
		var req := ChatTrade.parse(text)
		check(req.is_empty(), "'%s' asks to buy nothing (%s %s)" % [text, req.get("label", ""), req.get("ask", "")])


## A name that may be several things, or none of the game's: asked back with real names.
func _asked_back() -> void:
	var names := {}
	for thing in _catalogue():
		names[String(thing.name)] = true
	for c in [["หาซื้อเขา", ["เขาม้าทมิฬ", "เขากวางเรืองแสง"]], ["อยากได้เกล็ดมังกร", ["เกล็ดมังกรเพลิง", "เกล็ดมังกรโบราณ"]], ["หาซื้อแก่น", ["แก่นเทพหลอมเซต", "แก่นเทวาลัย", "แก่นอาชีพจตุรเทพ"]], ["อยากได้เพชรดำ", ["เพชรม่วง", "เพชรชมพู", "เพชรชาออส"]], ["หาซื้อดาบมังกร", []], ["หาซื้อดาบเทพ", []]]:
		var req := ChatTrade.parse(String(c[0]))
		var choices: Array = req.get("choices", [])
		check(String(req.get("ask", "")) == "which" and choices.size() >= 2 and choices.all(func(n): return names.has(String(n))), "'%s' is asked back with real names (%s)" % [c[0], choices])
		for n in c[1]:
			check(choices.has(n), "'%s' may be %s (%s)" % [c[0], n, choices])
		var lines := ChatTrade.answers(req, -1.0, 4, "ผู้ซื้อQA")
		check(lines.size() == 1 and String(lines[0].text).contains("ผู้ซื้อQA") and choices.all(func(n): return String(lines[0].text).contains(String(n))) and String(lines[0].text).ends_with("?"), "one asks which (%s)" % [lines.map(func(x): return x.text)])
		for n in choices:
			var next := ChatTrade.follow("เอา" + String(n), req)
			check(String(next.get("do", "")) == "new" and String(next.req.get("label", "")) == String(n), "then '%s' picks it (%s)" % [n, next])
		var first := ChatTrade.follow("อันแรก", req)
		check(String(first.get("do", "")) == "new" and String(first.req.get("label", "")) == String(choices[0]), "'อันแรก' picks %s (%s)" % [choices[0], first])
	# What the game has not at all.
	var none := ChatTrade.parse("หาซื้อแหวนเทพมังกร")
	var said := ChatTrade.answers(none, -1.0, 4, "ผู้ซื้อQA")
	check(said.size() == 1 and String(said[0].text).contains("ไม่มีแหวนเทพมังกร"), "no such ring is said (%s)" % [said.map(func(x): return x.text)])


## What no stall may lay out is told how it is got, not "nobody sells it now".
func _never_sold() -> void:
	for c in [["หาซื้อม้าทมิฬ", "เมนูสัตว์ขี่"], ["อยากได้กริฟฟิน", "เมนูสัตว์ขี่"], ["มีใครขายจิ้งจอกเก้าหางไหม", "ลูกแก้วจิ้งจอก"], ["หาซื้อสัตว์เลี้ยง", "ผู้ดูแลสัตว์เลี้ยง"], ["หาซื้อคอสตูม", "ร้านแลกของรางวัล"], ["หาซื้อตำรา Brandish", "ปรมาจารย์สกิล"],
			["หาซื้อลูกแก้วจิ้งจอก", "บอสโลก"], ["หาซื้อเขาม้าทมิฬ", UnderworldData.TITLE], ["หาซื้อใบวาร์ป", "ร้านค้า"], ["อยากได้ดาบจตุรเทพ", ChaturGear.CORE_NAME], ["หาซื้อดาบเทพมังกร", DragonGearData.FIELD], ["หาซื้อปีกตำนานแห่งกิลด์", "กิลด์"]]:
		var req := ChatTrade.parse(String(c[0]))
		var lines := ChatTrade.answers(req, -1.0, 2, "ผู้ซื้อQA")
		var text := String(lines[0].text) if lines.size() == 1 else ""
		check(text.contains(String(req.get("label", "?"))) and text.contains("ผู้ซื้อQA") and text.contains(String(c[1])) and not text.contains("ไม่มีใครขาย"), "'%s': how it is got (%s)" % [c[0], lines.map(func(x): return x.text)])


## A market where every keeper has something else and together they have everything: the
## answers name what was asked, whoever is asked and however busy the stalls.
func _one_market() -> void:
	var t := WorldPresence.clock()
	_lay_out(t, _catalogue().map(func(x): return x.item))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var sold := 0
	var wrong := 0
	var longest := 0
	var long := ""
	for n in 260:
		var thing: Dictionary = _things[rng.randi() % _things.size()]
		var req := ChatTrade.parse(String(PHRASES[n % PHRASES.size()]) % String(thing.name))
		for a in ChatTrade.answers(req, t, n, "ผู้ซื้อQA"):
			var text := String(a.text)
			if bool(a.get("seller", false)):
				sold += 1
			longest = maxi(longest, text.length())
			if not text.contains("ผู้ซื้อQA") or not text.contains(String(thing.name)):
				wrong += 1
				printerr("  %s: %s" % [thing.name, text])
	check(sold > 150 and wrong == 0, "in a market with everything the answers are the thing asked for (%d answers, %d wrong)" % [sold, wrong])
	for thing in _things:
		var req := ChatTrade.parse("หาซื้อ" + String(thing.name))
		var text := ChatTrade.plain_answer(req, "ชื่อยาวสิบหกตัวนะ", rng)
		text = ChatTrade.none_line(req, "ชื่อยาวสิบหกตัวนะ", rng) if text == "" else text
		if text.length() > longest:
			longest = text.length()
			long = text
	check(longest <= 200, "every answer fits a line sent to the others (%d letters: %s)" % [longest, long])
	# Nobody has it: said by its name, and at most one other thing, openly as another.
	var rings := _things.filter(func(x): return x.tag == "heaven" and x.slot == "ring")
	_lay_out(t, _things.filter(func(x): return x.tag == "sky" and x.slot == "ring").map(func(x): return x.item))
	for ring in rings.slice(0, 5):
		var lines := ChatTrade.answers(ChatTrade.parse("หาซื้อ" + String(ring.name)), t, 3, "ผู้ซื้อQA")
		check(lines.size() >= 1 and lines.size() <= 2 and String(lines[0].text).contains("ไม่มีใครขาย" + String(ring.name)), "nobody sells %s is said (%s)" % [ring.name, lines.map(func(x): return x.text)])
		if lines.size() == 2:
			var text := String(lines[1].text)
			var own: Dictionary = ChatTrade.stalls(t).filter(func(x): return int(x.index) == int(lines[1].index))[0]
			check(text.contains("ไม่มี" + String(ring.name)) and text.contains("มีแต่") and text.contains(ItemData.name_of(own.lots[0].item)), "another ring is offered as another (%s)" % text)
			check(String(own.lots[0].item["class"]) == String(ring.cls), "that the same class can wear (%s)" % text)
	# Gear for materials, one jewel for another: never offered.
	_lay_out(t, [ItemData.jewel("pink", 5), ItemData.potion("hp_l")])
	check(ChatTrade.answers(ChatTrade.parse("หาซื้อเพชรม่วง"), t, 3, "ผู้ซื้อQA").size() == 1, "no other jewel is offered for a purple one")
	# As many as asked for come first.
	_lay_out(t, [ItemData.jewel("purple", 4), ItemData.jewel("purple", 30), ItemData.jewel("purple", 6)])
	var many := ChatTrade.answers(ChatTrade.parse("หาซื้อเพชรม่วง 20 เม็ด"), t, 3, "ผู้ซื้อQA")
	check(many.size() == 3 and String(many[0].text).contains("เพชรม่วง 30 เม็ด"), "the stall with 20 answers first (%s)" % [many.map(func(x): return x.text)])
	# Two things at once: each has its answer.
	_lay_out(t, [ItemData.jewel("purple", 4), ItemData.jewel("purple", 5), ItemData.jewel("purple", 6), ItemData.jewel("chaos", 6)])
	var both := ChatTrade.answers(ChatTrade.parse("หาซื้อเพชรม่วงกับชาออส"), t, 3, "ผู้ซื้อQA")
	check(both.any(func(a): return String(a.text).contains("เพชรม่วง")) and both.any(func(a): return String(a.text).contains("เพชรชาออส")), "both are answered (%s)" % [both.map(func(x): return x.text)])
	ChatTrade._stalls = {}


## The market of time t: `items` one to a keeper (the roster around again), at 100 each.
func _lay_out(t: float, items: Array) -> void:
	var keepers := {}
	for n in items.size():
		var i := n % WorldPlayers.size()
		if not keepers.has(i):
			keepers[i] = {"index": i, "name": String(WorldPlayers.entry(i).name), "lots": []}
		keepers[i].lots.append({"item": items[n], "price": 100 * maxi(1, int(items[n].get("count", 1))), "k": (keepers[i].lots as Array).size()})
	ChatTrade._stalls = {"key": ChatTrade._market_key(t), "list": keepers.values()}


func _say(chat: AiChat, text: String, target := {"index": -1, "channel": "world"}) -> Array:
	said.clear()
	chat.submit(text, target)
	while not chat._asked.is_empty():
		chat._process(0.001)
	for n in 40:
		chat._process(0.4)
	return said.filter(func(x): return not String(x.who).contains("ผู้ซื้อQA")).map(func(x): return {"who": x.who, "text": x.text, "channel": x.channel})


## The next lines are about the same thing at the same stall, all true now.
func _follow_ups() -> void:
	var chat := AiChat.new()
	add_child(chat)
	await get_tree().process_frame
	var want := _wanted()
	var answers := _say(chat, String(want.text))
	check(answers.size() >= 1 and (chat.last_trade.sellers as Array).size() >= 1, "somebody sells %s (%s)" % [want.name, answers])
	var keeper := int(chat.last_trade.sellers[-1])
	var who := String(WorldPlayers.entry(keeper).name)
	for line in ["เท่าไหร่", "อยู่ตรงไหน", "มีอีกไหม", "ถูกกว่านี้มีไหม", "เอา 10 อัน"]:
		var back := _say(chat, line)
		check(back.size() == 1 and String(back[0].who) == who and String(back[0].text).contains(String(want.name)) and String(back[0].text).contains("ผู้ซื้อQA"), "'%s': %s about %s (%s)" % [line, who, want.name, back])
	# "ถูกกว่า" is only said of a stall that is.
	var t := WorldPresence.clock()
	_lay_out(t, [ItemData.jewel("purple", 6), ItemData.jewel("purple", 40)])
	var purple := ChatTrade.parse("หาซื้อเพชรม่วง")
	check(not ChatTrade.follow_line(0, {"do": "cheaper"}, purple, t, "ผู้ซื้อQA").contains("ถูกกว่านะ"), "40 at the same price each are not cheaper than 6")
	var fair := ChatTrade.follow_line(1, {"do": "cheaper"}, purple, t, "ผู้ซื้อQA")
	check(fair.contains("ตกเม็ดละ 100 ทอง") and fair.contains("ร้าน %s มีกองเล็กกว่า เพชรม่วง 6 เม็ด ราคา 600 ทอง" % WorldPlayers.entry(0).name), "it says what one costs, and who has a smaller lot (%s)" % fair)
	ChatTrade._stalls.list[1].lots[0].price = 3000
	check(ChatTrade.follow_line(0, {"do": "cheaper"}, purple, t, "ผู้ซื้อQA").contains("ร้าน %s ถูกกว่านะ" % WorldPlayers.entry(1).name), "40 at a lower price each are")
	ChatTrade._stalls = {}
	# Another thing: asked for now, and asked back and picked.
	var pink := _say(chat, "แล้วเพชรชมพูล่ะ")
	check(not pink.is_empty() and pink.all(func(x): return String(x.text).contains("เพชรชมพู")), "'แล้วเพชรชมพูล่ะ' asks for that (%s)" % [pink])
	var ring := ChatTrade.parse("หาซื้อแหวนราชสีห์สุริยคราส")
	var next := ChatTrade.follow("แล้วสร้อยล่ะ", ring)
	check(String(next.get("do", "")) == "new" and Array(next.req.get("names", [])) == ["สร้อยราชสีห์สุริยคราส"], "'แล้วสร้อยล่ะ' after a ring is the amulet of its set (%s)" % [next])
	for line in ["ไปตีบอสกันไหม", "สวัสดีครับ", "วันนี้เล่นถึงกี่โมง", "เอาไงดีวันนี้ไปลงดันกันดีกว่า"]:
		check(ChatTrade.follow(line, purple).is_empty(), "'%s' is another talk (%s)" % [line, ChatTrade.follow(line, purple)])
	var which := _say(chat, "หาซื้อเขา")
	check(which.size() == 1 and String(which[0].text).contains("เขากวางเรืองแสง"), "'เขา' is asked back (%s)" % [which])
	var picked := _say(chat, "กวาง")
	check(not picked.is_empty() and picked.all(func(x): return String(x.text).contains("เขากวางเรืองแสง") and not String(x.text).contains("เขาม้าทมิฬ")), "'กวาง' picks the antler (%s)" % [picked])
	# To one player: it answers for itself, and then about the same.
	var asked := _say(chat, String(want.text), {"index": keeper, "channel": "direct"})
	check(asked.size() == 1 and String(asked[0].who).begins_with(who) and String(asked[0].text).contains(String(want.name)), "asked directly %s answers about %s (%s)" % [who, want.name, asked])
	var price := _say(chat, "เท่าไหร่", {"index": keeper, "channel": "direct"})
	check(price.size() == 1 and String(price[0].text).contains(String(want.name)) and String(price[0].text).contains("ทอง"), "and its price (%s)" % [price])
	# In the party: the member whose stall has it answers, the others' stalls are named else.
	var idle := -1
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, WorldPresence.clock())
		if idle < 0 and bool(s.online) and String(s.doing) != "stall":
			idle = i
	Game.world_party.assign([idle, keeper])
	var told := _say(chat, "ใครมี%sขายบ้าง" % want.name, {"index": -1, "channel": "party"})
	check(told.size() == 1 and String(told[0].channel) == "party" and String(told[0].text).contains(String(want.name)) and String(told[0].text).contains("ผู้ซื้อQA"), "in the party one answers about %s (%s)" % [want.name, told])
	Game.world_party.assign([idle])
	told = _say(chat, "หาซื้อ%s" % want.name, {"index": -1, "channel": "party"})
	check(told.size() == 1 and String(told[0].text).contains("เราไม่ได้ขายนะ แต่ร้าน") and String(told[0].text).contains(String(want.name)), "one with no stall names a stall that has it (%s)" % [told])
	Game.world_party.clear()
	chat.queue_free()
	await get_tree().process_frame


## A second request takes the place of the first, and no world player asks for something, nor
## goes on with its talk, before the hero's answers are out.
func _one_at_a_time() -> void:
	WorldPresence.chat_clock_override = 5000.0
	var chat := AiChat.new()
	add_child(chat)
	await get_tree().process_frame
	said.clear()
	chat.submit("หาซื้อเพชรม่วง", {"index": -1, "channel": "world"})
	chat.submit("หาซื้อเพชรชาออส", {"index": -1, "channel": "world"})
	for n in 40:
		chat._process(0.4)
	var back := said.filter(func(x): return String(x.who) != "ผู้ซื้อQA")
	check(not back.is_empty() and back.all(func(x): return String(x.text).contains("เพชรชาออส")), "only the latest request is answered (%s)" % [back.map(func(x): return x.text)])
	var presence := _presence()
	chat.submit("หาซื้อเพชรม่วง", {"index": -1, "channel": "world"})
	said.clear()
	check(not presence._online.slice(0, 40).any(func(s): return presence._start_trade(s)) and said.is_empty(), "no other request opens while the hero's is")
	presence._queue.append({"at": 0.0, "channel": "world", "state": presence._online[0], "options": ["มีแหวนขาย"], "put_off": 0})
	presence._flush_queue()
	check(said.is_empty() and presence._queue.is_empty(), "the talk that was going on gives way")
	WorldPresence.chat_clock_override += 60.0
	check(presence._online.any(func(s): return presence._start_trade(s)), "a minute later they ask again")
	presence.free()
	chat.queue_free()
	await get_tree().process_frame


## Right after a start nobody's forging is worked out: the stalls are read a little each
## frame, the hero's line stands at once, and the answers are those a read in one go gives.
func _cold_start() -> void:
	var chat := AiChat.new()
	add_child(chat)
	await get_tree().process_frame
	WorldPresence.chat_clock_override = 20000.0
	ChatTrade.hero_until = -1.0
	WorldGear.clear()
	ChatTrade._stalls = {}
	ChatTrade._reading = {}
	ChatTrade._read_at = -INF
	var presence := _presence()
	check(not presence._online.slice(0, 40).any(func(s): return presence._start_trade(s)), "the world players' trades wait for the stalls to be read")
	presence.free()
	said.clear()
	var from := Time.get_ticks_usec()
	chat.submit("หาซื้อเพชรม่วง", {"index": -1, "channel": "world"})
	var worst := Time.get_ticks_usec() - from
	check(said.size() == 1 and String(said[0].text) == "หาซื้อเพชรม่วง" and not chat._asked.is_empty(), "the hero's line stands at once, the stalls are still being read (%s)" % [said])
	var frames := 0
	var t := float(ChatTrade._reading.get("t", 0.0))
	while not chat._asked.is_empty() and frames < 20000:
		frames += 1
		var a := Time.get_ticks_usec()
		chat._process(0.016)
		worst = maxi(worst, Time.get_ticks_usec() - a)
	print("chat_trade_test: a cold market read over %d frames in %.0f ms, %.1f ms the longest" % [frames, (Time.get_ticks_usec() - from) / 1000.0, worst / 1000.0])
	check(frames > 5 and chat._asked.is_empty() and ChatTrade.is_read(t), "it is read over many frames (%d)" % frames)
	var bit: Array = (ChatTrade._stalls.get("list", []) as Array).duplicate(true)
	ChatTrade._stalls = {}
	check(not bit.is_empty() and str(bit) == str(ChatTrade.stalls(t)), "read bit by bit it is the same market (%d stalls)" % bit.size())
	for n in 60:
		chat._process(0.4)
	check(said.size() >= 2 and said.slice(1).all(func(x): return String(x.text).contains("เพชรม่วง")), "and answered (%s)" % [said])
	ChatTrade.hero_until = -1.0
	chat.queue_free()
	await get_tree().process_frame


func _presence() -> WorldPresence:
	var presence := WorldPresence.new()
	var t := WorldPresence.clock()
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			presence._online.append(s)
	return presence


## The world players ask for one certain thing by its full name, that they can use; the
## answers are about it and name who asked; the last word fits the answers.
func _players_ask() -> void:
	WorldPresence.chat_clock_override = 8000.0
	ChatTrade.hero_until = -1.0
	var presence := _presence()
	var names := {}
	for thing in _catalogue():
		names[String(thing.name)] = true
	seed(12)
	var talks := 0
	var closed := 0
	var kinds := {}
	for tries in 200:
		if talks >= 40:
			break
		var s: Dictionary = presence._online[randi() % presence._online.size()]
		said.clear()
		if String(s.doing) == "stall" or not presence._start_trade(s):
			continue
		talks += 1
		for n in 60:
			WorldPresence.chat_clock_override += 0.5
			presence._flush_queue()
		WorldPresence.chat_clock_override += 70.0
		var ask := String(said[0].text)
		var req := ChatTrade.parse(ask)
		kinds[String(req.get("kind", ""))] = true
		var thing := String(req.names[0]) if req.has("names") else (ItemData.name_of({"kind": req.kind, "id": req.ids[0]}) if req.has("ids") else "")
		check(names.has(thing) and ask.contains(thing), "%s asks for one certain thing (%s)" % [s.name, ask])
		if String(req.get("kind", "")) == "equip":
			var piece: Dictionary = _things.filter(func(x): return x.name == thing)[0].item
			# (A name stands for a whole tier of levels: the catalogue holds one piece of it.)
			var fits := int(piece.level) <= int(s.level) + int(s.stars) or int(s.stars) == 0 and int(piece.level) <= Game.MAX_LEVEL and ItemData.tier_for(int(piece.level)) == ItemData.tier_for(int(s.level))
			check(String(piece.get("class", "")) in ["", String(s["class"])] and fits, "that a %s Lv.%d ★%d can wear (%s)" % [s["class"], s.level, s.stars, ask])
		var priced := said.filter(func(x): return String(x.who) != String(s.name) and (String(x.text).contains("ราคา") or String(x.text).contains("ทอง") or String(x.text).contains("ทางนี้")))
		for x in said.slice(1):
			if String(x.who) != String(s.name):
				check(String(x.text).contains(String(s.name)) and String(x.text).contains(thing), "%s answers %s about %s (%s)" % [x.who, s.name, thing, x.text])
				continue
			closed += 1
			var text := String(x.text)
			check(x == said[-1], "the buyer has the last word (%s)" % text)
			if text.contains("แวะ") or text.contains("เดินไป") or text.contains("กลับหมู่บ้าน"):
				check(not priced.is_empty() and priced.any(func(p): return text.contains(String(p.who))), "it goes to one who answered (%s)" % text)
				check(String(s.place) == "town" or text.contains("กลับหมู่บ้าน"), "from the field only once back (%s, %s)" % [s.place, text])
	print("chat_trade_test: %d players asked for something, %d had the last word, %s" % [talks, closed, kinds.keys()])
	check(talks >= 30 and closed >= 15 and kinds.size() >= 2, "the players trade in the chat (%d talks, %d closed, %s)" % [talks, closed, kinds.keys()])
	presence.free()


func _threads() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var t := WorldPresence.clock()
	var people: Array = []
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			people.append(s)
	check(people.size() >= 4, "players online for the conversations (%d)" % people.size())
	var replies := {}
	var backs := 0
	for n in 200:
		people.shuffle()
		var group := people.slice(0, 4)
		var lines := ChatThreads.make("world", group, rng, {"online": people.size(), "names": ["Tor_Warrior"]})
		check(lines.size() >= 2 and int(lines[0].who) == 0, "a conversation has an opener and answers")
		var answers := 0
		for k in range(1, lines.size()):
			var line: Dictionary = lines[k]
			check(float(line.delay) >= ChatThreads.GAP.x and float(line.delay) <= ChatThreads.GAP.y, "an answer comes a few seconds later (%.1f)" % float(line.delay))
			check((line.options as Array).size() > 0 and (line.options as Array).all(func(x): return not String(x).contains("%")), "no placeholder left (%s)" % [line.options])
			if int(line.who) != 0:
				answers += 1
			else:
				backs += 1
		replies[answers] = int(replies.get(answers, 0)) + 1
	print("chat_trade_test: answers per conversation %s, %d words back" % [replies, backs])
	check(replies.has(1) and replies.has(2) and replies.has(3) and not replies.has(0), "1 to 3 answer a line (%s)" % [replies])
	check(backs > 40, "the opener often answers back (%d of 200)" % backs)
	# The lines carry real state: the opener's field and its boss, the God title, names.
	var hunter := {"name": "QA_Hunter", "index": 0, "level": 30, "stars": 0, "class": "archer", "guild": 0, "style": "regular", "place": &""}
	var field_id := WorldPlayers.hunting_zone(30, 0)
	var boss := String(MonsterData.get_monster(StringName(ZoneData.get_zone(field_id).boss.monster)).name)
	var lines := ChatThreads.make("world", [hunter, {"name": "QA_Friend", "index": 1, "level": 32}], rng, {"topic": "boss"})
	check((lines[0].options as Array).any(func(x): return String(x).contains(boss)), "a boss line names the field's real boss (%s: %s)" % [boss, lines[0].options])
	check(String(lines[1].options[0]) != "" and (lines[1].options as Array).any(func(x): return not String(x).contains("%")), "the answer is filled")
	var god := {"name": "QA_God", "index": 2, "level": 100, "stars": 300, "class": "darklord", "guild": 1, "style": "hardcore"}
	lines = ChatThreads.make("world", [god, hunter], rng, {"topic": "god_done"})
	check((lines[0].options as Array).any(func(x): return String(x).contains(JobData.god_name(&"darklord"))), "a ★300 player talks of being %s (%s)" % [JobData.god_name(&"darklord"), lines[0].options])
	var picked := {}
	# Away from a round's 10-minute call (GuildLeague.call_slot): nobody talks of the war.
	var keep_offset := WorldPresence.clock_offset
	var war_at := GuildLeague.slot_start(WorldEvents.day_of(float(WorldPlayers.START_UNIX) + 20.0 * 86400.0), 0)
	WorldPresence.clock_offset = float(war_at) - 3.0 * 3600.0 - WorldPlayers.now()
	for n in 300:
		picked[ChatThreads.topic_for("world", god, rng)] = true
		check(ChatThreads.topic_for("world", hunter, rng) not in ["god_done", "abyss", "set", "drop", "enhance_ok", "enhance_fail", "wings"], "a Lv.30 player with no news does not talk of the endgame, finds or the forge")
	check(picked.has("god_done") and picked.has("abyss") and picked.has("set") and not picked.has("war"), "a ★300 guild member talks of its God step, the abyss and the set; not of the war hours before it (%s)" % [picked.keys()])
	# In the 10 minutes before the round: the war comes up.
	WorldPresence.clock_offset = float(war_at) - 300.0 - WorldPlayers.now()
	var called := {}
	for n in 300:
		called[ChatThreads.topic_for("world", god, rng)] = true
	check(called.has("war"), "in the 10-minute call the guild member talks of the war (%s)" % [called.keys()])
	WorldPresence.clock_offset = keep_offset
	lines = ChatThreads.make("world", [hunter, god], rng, {"topic": "party"})
	check((lines[1].options as Array).any(func(x): return String(x).contains("QA_Hunter")), "an answer names who it answers (%s)" % [lines[1].options])


func _chatter() -> void:
	WorldPresence._said.clear()
	WorldPresence.chat_clock_override = 10000.0
	var presence := WorldPresence.new()
	var t := WorldPresence.clock()
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			presence._online.append(s)
	said.clear()
	var minutes := 10.0
	var step := 0.25
	for n in int(minutes * 60.0 / step):
		WorldPresence.chat_clock_override += step
		presence.chat_tick(step)
	var world := said.filter(func(x): return String(x.channel) == "world")
	var per_minute := float(world.size()) / minutes
	print("chat_trade_test: %.1f world lines a minute (was %.1f), cap %d" % [per_minute, 60.0 / 7.0, WorldPresence.RATE_CAP])
	for x in world.slice(0, 14):
		print("  %s: %s" % [x.who, x.text])
	check(per_minute >= 12.0, "the chat is busier than one line every 7 s (%.1f a minute)" % per_minute)
	check(per_minute <= float(WorldPresence.RATE_CAP), "never over the cap (%.1f a minute)" % per_minute)
	var worst := 0
	var close := 0
	var answered := 0
	var repeats := 0
	for k in world.size():
		repeats += world.slice(0, k).filter(func(x): return String(x.text) == String(world[k].text) and float(world[k].at) - float(x.at) <= WorldPresence.REPEAT_WINDOW).size()
		var inside := world.filter(func(x): return float(x.at) > float(world[k].at) - WorldPresence.RATE_WINDOW and float(x.at) <= float(world[k].at)).size()
		worst = maxi(worst, inside)
		if k > 0:
			var gap := float(world[k].at) - float(world[k - 1].at)
			close += 1 if gap < WorldPresence.MIN_GAP - 0.01 else 0
			if gap < 4.5 and String(world[k].who) != String(world[k - 1].who):
				answered += 1
	check(worst <= WorldPresence.RATE_CAP, "at most %d lines in any minute (%d)" % [WorldPresence.RATE_CAP, worst])
	check(close == 0, "never two lines within %.1f s (%d)" % [WorldPresence.MIN_GAP, close])
	check(repeats == 0, "no line twice within %d s (%d repeats of %d lines)" % [int(WorldPresence.REPEAT_WINDOW), repeats, world.size()])
	check(answered >= world.size() / 4, "many lines are answers seconds later from someone else (%d of %d)" % [answered, world.size()])
	var named := world.filter(func(x): return presence._online.any(func(o): return String(o.name) != String(x.who) and String(x.text).contains(String(o.name))))
	check(named.size() >= 5, "players name each other (%d lines)" % named.size())
	# The hero speaks: the players hold their talk a moment.
	presence._quiet_until = WorldPresence.chat_clock() + WorldPresence.HERO_QUIET
	presence._queue.clear()
	var before := said.size()
	presence.chat_once()
	check(said.size() == before, "quiet right after the hero speaks")
	presence.free()


func _guild_and_party() -> void:
	WorldPresence._said.clear()
	var presence := WorldPresence.new()
	var t := WorldPresence.clock()
	var by_guild := {}
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			presence._online.append(s)
			by_guild[int(s.guild)] = int(by_guild.get(int(s.guild), 0)) + 1
	var g := WorldPlayers.ALPHA if int(by_guild.get(WorldPlayers.ALPHA, 0)) >= int(by_guild.get(WorldPlayers.NEVERDIE, 0)) else WorldPlayers.NEVERDIE
	Game.profile.level = 100
	Game.profile.flags[Game.GUILD_FLAG] = g
	said.clear()
	var ok := false
	for n in 10:
		ok = presence.guild_once() or ok
		for k in 40:
			WorldPresence.chat_clock_override += 0.5
			presence.chat_tick(0.0)
	var guild := said.filter(func(x): return String(x.channel) == "guild")
	for x in guild.slice(0, 6):
		print("  [guild] %s: %s" % [x.who, x.text])
	check(int(by_guild.get(g, 0)) == 0 or (ok and guild.size() >= 2), "guild mates talk in the guild chat (%d lines)" % guild.size())
	check(guild.all(func(x): return WorldPlayers.guild_at(WorldPlayers.index_of(String(x.who)), 100) == g or int(WorldPlayers.state(WorldPlayers.index_of(String(x.who)), t).guild) == g), "only the hero's guild mates (%s)" % [guild.map(func(x): return x.who)])
	Game.profile.flags.erase(Game.GUILD_FLAG)
	# Party members banter among themselves now and then.
	var members: Array[int] = []
	for s in presence._online:
		if members.size() < 2:
			members.append(int(s.index))
	Game.world_party.assign(members)
	said.clear()
	WorldPresence.chat_clock_override += 100.0
	# A turn stays quiet when all its lines were said lately (WorldPresence._fresh_of): try a few.
	for tries in 5:
		ok = presence.party_once()
		if ok:
			break
	for k in 40:
		WorldPresence.chat_clock_override += 0.5
		presence.chat_tick(0.0)
	var party := said.filter(func(x): return String(x.channel) == "party")
	for x in party:
		print("  [party] %s: %s" % [x.who, x.text])
	check(ok and party.size() >= 1 and party.all(func(x): return members.has(WorldPlayers.index_of(String(x.who)))), "party members talk in the party chat (%s)" % [party.map(func(x): return "%s: %s" % [x.who, x.text])])
	Game.world_party.clear()
	presence.free()
