extends Node3D
## Skill books and use ranks (SkillBook), headless:
## - the books: every class has its book stages, a line's first stages up to FREE_LEVEL and
##   the star skills need none, the stat a stage asks (need) and its price;
## - the item: a valid stackable "book" (Game._valid_item, also after JSON), its name, icon,
##   sell price, stall worth and trade, stacking in the bag, the shared storage;
## - the Skill Master (Game.buy_book) and reading (Game.read_book), with their refusals;
## - a skill (and a line's evolution) is cast only once its book is read and its stat met;
## - use ranks (Game.note_skill_use / note_kill_use) and the save keeping books and uses;
## - the drops (SkillBook.drop_for, Zone._drop_loot), the world players' ranks and stats;
## - the bag's detail panel reads a book.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/skill_book_test.tscn
var checks := 0
var failures := 0
const SLOT := 6


class RecordingZone:
	extends Zone
	var items: Array[Dictionary] = []
	func _ready() -> void: pass
	func _spawn_loot(item: Dictionary, _coins: int, _from: Vector3) -> void:
		if not item.is_empty():
			items.append(item)


class QuietMob:
	extends Mob
	func _ready() -> void: pass


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.ticking = false
	WorldEvents.festival_enabled = false
	ZoneData.ensure()
	Game.slot = SLOT
	Game.delete_save(SLOT)
	SharedStorage.items().clear()
	SharedStorage.store()
	_basics()
	_item()
	_stacking()
	_buy()
	_read()
	_unlock()
	_evolution()
	_ranks()
	_save()
	_storage()
	_drops()
	_zone_drops()
	_world_players()
	await _ui()
	Game.delete_save(SLOT)
	Game.has_profile = false
	print("SKILL BOOK: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## A fresh hero of `cls` at `level` and job step `adv` with `attrs` spent and gold to spare.
func _hero(cls: StringName, level: int, adv: int, attrs := {}) -> void:
	Game.new_profile(cls, "ตำราQA", FaceKit.default_look())
	Game.has_profile = true
	Game.profile.level = level
	Game.profile.adv = adv
	var spent := {"str": 0, "int": 0, "dex": 0, "vit": 0}
	spent.merge(attrs, true)
	Game.profile.attrs = spent
	Game.profile.gold = 50_000_000
	Game.profile.inv = []
	Game.fill_loadout()


func _bag_index(id: String) -> int:
	for k in (Game.profile.inv as Array).size():
		var it: Variant = Game.profile.inv[k]
		if SkillBook.is_item(it) and String(it.id) == id:
			return k
	return -1


func _bag_count(id: String) -> int:
	var at := _bag_index(id)
	return int(Game.profile.inv[at].get("count", 1)) if at >= 0 else 0


# --- Books ---------------------------------------------------------------------------

func _basics() -> void:
	check(ClassData.IDS.size() == 15, "fifteen classes (%d)" % ClassData.IDS.size())
	for cls in ClassData.IDS:
		var stages := SkillBook.stages(cls)
		check(ClassData.has_lines(cls) and stages.size() >= 10, "%s has its book stages (%d)" % [cls, stages.size()])
		var own := true
		for s in stages:
			own = own and SkillBook.class_of(String(s.id)) == String(cls) and SkillBook.stage(String(s.id)) == s and int(s.level) > SkillBook.FREE_LEVEL
		check(own, "%s: every book stage is its own, above Lv.%d" % [cls, SkillBook.FREE_LEVEL])
		var free_ok := true
		for line in ClassData.line_ids(cls):
			for s in ClassData.line_stages(cls, String(line)):
				if int(s.level) <= SkillBook.FREE_LEVEL:
					free_ok = free_ok and not SkillBook.is_book(s) and SkillBook.need(s, cls).is_empty() and SkillBook.class_of(String(s.id)) == ""
		check(free_ok, "%s: the stages up to Lv.%d need no book" % [cls, SkillBook.FREE_LEVEL])
		var stars_ok := true
		var star_count := 0
		for s in ClassData.pool(cls):
			if s.has("star"):
				star_count += 1
				stars_ok = stars_ok and not SkillBook.is_book(s) and SkillBook.learned({}, s)
		check(stars_ok and star_count > 0, "%s: its %d star skills need no book" % [cls, star_count])
	# need(): the stat rules.
	var swing := ClassData.find_skill(&"warrior", "brutal_swing")
	var n := SkillBook.need(swing, &"warrior")
	check(String(n.get("stat", "")) == "str" and int(n.get("points", 0)) == int(floor(StatBuild.need_level(int(swing.level)) * SkillBook.NEED_MAIN)), "a warrior's damage move asks its main stat x %.2f (%s)" % [SkillBook.NEED_MAIN, n])
	var fan := {"id": "qa_fan", "skill_line": "qa", "level": 50, "mult": 1.5, "shape": "fan"}
	check(SkillBook.need(fan, &"warrior") == {"stat": "dex", "points": int(floor(50 * SkillBook.NEED_FAST))}, "a STR class's fan move asks DEX x %.2f (%s)" % [SkillBook.NEED_FAST, SkillBook.need(fan, &"warrior")])
	var three := {"id": "qa_three", "skill_line": "qa", "level": 50, "mult": 1.0, "hits": 3}
	check(String(SkillBook.need(three, &"warrior").stat) == "dex", "three hits or more asks DEX of a STR class")
	check(String(SkillBook.need(three, &"archer").stat) == StatBuild.main_stat(&"archer") and int(SkillBook.need(three, &"archer").points) == 30, "a DEX class's fast move asks its main stat in full")
	var heal := {"id": "qa_heal", "skill_line": "qa", "level": 50, "mult": 0.0, "fx": {"heal": 0.3}}
	check(SkillBook.need(heal, &"warrior") == {"stat": "int", "points": 20}, "a STR class's heal asks INT x %.2f (%s)" % [SkillBook.NEED_SUPPORT, SkillBook.need(heal, &"warrior")])
	check(SkillBook.need(heal, &"mage") == {"stat": "int", "points": 30}, "an INT class's heal asks its main stat in full (%s)" % SkillBook.need(heal, &"mage"))
	var guard := {"id": "qa_guard", "skill_line": "qa", "level": 50, "mult": 0.0, "fx": {"buff": {"def": 0.2}}}
	check(SkillBook.need(guard, &"mage") == {"stat": "vit", "points": 20}, "a guard buff asks VIT (%s)" % SkillBook.need(guard, &"mage"))
	var star := {"id": "qa_star", "skill_line": "qa", "level": 100, "mult": 2.0, "star": 50}
	check(SkillBook.need(star, &"warrior").is_empty() and not SkillBook.is_book(star), "a star skill asks nothing")
	var past := {"id": "qa_past", "skill_line": "qa", "level": 150, "mult": 2.0}
	check(int(SkillBook.need(past, &"warrior").points) == int(floor(StatBuild.need_level(150) * SkillBook.NEED_MAIN)) and int(SkillBook.need(past, &"warrior").points) < 90, "past Lv.100 a level counts little")
	# Prices.
	check(SkillBook.price(swing) == SkillBook.PRICE_BASE + SkillBook.PRICE_PER_LEVEL2 * 100, "a Lv.10 book costs %d (%d)" % [SkillBook.PRICE_BASE + SkillBook.PRICE_PER_LEVEL2 * 100, SkillBook.price(swing)])
	var top := ClassData.find_skill(&"warrior", "gladiator")
	check(SkillBook.price(top) == SkillBook.PRICE_BASE + SkillBook.PRICE_PER_LEVEL2 * int(top.level) * int(top.level) and SkillBook.price(top) > SkillBook.price(swing) * 50, "a Lv.%d book costs far more (%d)" % [int(top.level), SkillBook.price(top)])
	check(SkillBook.sell_price(SkillBook.item("brutal_swing")) == int(round(SkillBook.price(swing) * SkillBook.SELL_SHARE)), "a book sells for a quarter of its price")
	# needs_for: the most of each stat the known stages ask.
	var needs := SkillBook.needs_for(&"warrior", 4, 100)
	check(int(needs.get("str", 0)) == int(SkillBook.need(top, &"warrior", 4).points) and needs.has("dex") and needs.has("int"), "a Lv.100 warrior's books ask STR %d, DEX and INT (%s)" % [int(SkillBook.need(top, &"warrior", 4).points), needs])
	check(SkillBook.needs_for(&"warrior", 0, 5).is_empty(), "a Lv.5 hero's moves ask nothing")


func _item() -> void:
	var b := SkillBook.item("brutal_swing", 2)
	check(b == {"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 2}, "SkillBook.item builds the stack (%s)" % b)
	check(SkillBook.valid_item(b) and Game._valid_item(b), "a book is a valid item")
	var json: Variant = JSON.parse_string(JSON.stringify(b))
	check(json is Dictionary and Game._valid_item(json) and SkillBook.is_item(json), "and still after JSON (count %s)" % str(json.get("count") if json is Dictionary else "?"))
	var locked := b.duplicate()
	locked[ItemData.LOCK_KEY] = true
	check(Game._valid_item(locked), "a locked book is valid")
	for bad in [
		{"kind": "book", "id": "brutal_swing", "class": "archer", "count": 1},
		{"kind": "book", "id": "raving", "class": "warrior", "count": 1},
		{"kind": "book", "id": "no_such_move", "class": "warrior", "count": 1},
		{"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 0},
		{"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 1.5},
		{"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 1, "stats": {"atk": 9}},
		{"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 1, "level": 10},
		{"kind": "book", "id": 7, "class": "warrior", "count": 1},
		{"kind": "book", "id": "brutal_swing", "class": "warrior", "count": 1, "lock": false},
	]:
		check(not Game._valid_item(bad), "refused: %s" % JSON.stringify(bad))
	check(ItemData.is_stackable(b) and ItemData.tile_text(b) == "×2", "a book stacks and its tile reads ×2")
	check(ItemData.name_of(b) == "ตำรา " + String(ClassData.find_skill(&"warrior", "brutal_swing").name), "its name (%s)" % ItemData.name_of(b))
	check(ItemData.color_of(b) == ItemData.BOOK_COLOR, "its colour")
	var lines := ItemData.detail_lines(b)
	check(lines.size() == 1 and String(lines[0]).contains("Lv.10") and String(lines[0]).contains("STR"), "its detail line tells the level and stat (%s)" % ", ".join(lines))
	check(ItemData.unit_sell_price(b) == SkillBook.sell_price(b) and ItemData.sell_price(b) == SkillBook.sell_price(b) * 2, "the merchant pays per book (%d)" % ItemData.sell_price(b))
	check(ItemData.buy_price(b) == SkillBook.price(SkillBook.stage("brutal_swing")), "its buy price is the Skill Master's")
	var icon := ItemLook.icon(b)
	check(icon != null and icon == ItemLook.icon(SkillBook.item("brutal_swing")), "a book has an icon, built once per book")
	check(ItemLook.icon(SkillBook.item("arrow_of_rage")) != null and ItemLook.icon(SkillBook.item("arrow_of_rage")) != icon, "another book its own")
	check(ItemData.can_lock(b) and OnlineTrade.tradable(b), "a book can be locked and traded")
	check(OnlineTrade.TRADE_KINDS.has(SkillBook.KIND), "the trade takes books")
	check(StallStock.sellable(b) and PlayerStall.fair_price(b) > 0 and StallStock.goods_price(b) > 0, "a stall lays it out (fair %d, goods %d)" % [PlayerStall.fair_price(b), StallStock.goods_price(b)])
	check(PlayerStall.sale_odds(b, PlayerStall.fair_price(b)) > 0.0, "and it sells there")
	var archer_buyer := {"cls": "archer", "online": true, "eff": 40, "name": "a"}
	var warrior_buyer := {"cls": "warrior", "online": true, "eff": 40, "name": "w"}
	check(PlayerStall.interest(b, warrior_buyer) > 0.0 and PlayerStall.interest(b, archer_buyer) == 0.0, "only its class's players want it")
	check(ItemData.class_tag(b, "warrior") == "" and ItemData.class_tag(b, "archer") != "", "another class's book is tagged (%s)" % ItemData.class_tag(b, "archer"))
	check(LootRules.takes(b) and LootRules.pickup_sale(b) == 0, "a book is picked up and kept")


func _stacking() -> void:
	_hero(&"warrior", 10, 0)
	check(Game.add_item(SkillBook.item("roar")) and Game.add_item(SkillBook.item("roar", 2)), "two books in")
	check(_bag_count("roar") == 3 and (Game.profile.inv as Array).filter(func(e): return SkillBook.is_item(e)).size() == 1, "they stack on one tile (%d)" % _bag_count("roar"))
	Game.add_item(SkillBook.item("sword_blast"))
	check((Game.profile.inv as Array).filter(func(e): return SkillBook.is_item(e)).size() == 2, "another book takes its own tile")
	var gold := int(Game.profile.gold)
	var at := _bag_index("roar")
	Game.sell_item(at, 2)
	check(_bag_count("roar") == 1 and int(Game.profile.gold) == gold + 2 * SkillBook.sell_price(SkillBook.item("roar")), "two sold to the merchant, one left")
	# The stall: listed and back.
	at = _bag_index("roar")
	var lot := PlayerStall.list_item(at, PlayerStall.fair_price(Game.profile.inv[at]))
	check(lot > 0 and _bag_count("roar") == 0, "a book goes on the hero's stall")
	check(PlayerStall.valid(Game.profile.stall), "the stall with a book is valid")
	check(PlayerStall.unlist(lot) and _bag_count("roar") == 1, "and comes back off it")


# --- Buying and reading -------------------------------------------------------------

func _buy() -> void:
	_hero(&"warrior", 10, 0, {"str": 6})
	var swing := SkillBook.stage("brutal_swing")
	var gold := int(Game.profile.gold)
	check(Game.book_problem(swing) == "", "a Lv.10 warrior with STR 6 can read the Lv.10 book")
	check(Game.buy_book("brutal_swing") == "", "it buys it")
	check(SkillBook.learned(Game.profile, swing) and _bag_index("brutal_swing") < 0, "read at once, nothing in the bag")
	check(int(Game.profile.gold) == gold - SkillBook.price(swing), "its price is taken (%d)" % (gold - int(Game.profile.gold)))
	check(Game.buy_book("brutal_swing") != "", "a book read is not sold again")
	gold = int(Game.profile.gold)
	check(Game.buy_book("roar") == "" and _bag_count("roar") == 1 and not SkillBook.learned(Game.profile, SkillBook.stage("roar")), "a Lv.15 book bought at Lv.10 goes in the bag")
	check(int(Game.profile.gold) == gold - SkillBook.price(SkillBook.stage("roar")), "and is paid for")
	_hero(&"warrior", 20, 1, {"str": 6})
	check(Game.buy_book("sword_blast") == "" and _bag_count("sword_blast") == 1 and not SkillBook.learned(Game.profile, SkillBook.stage("sword_blast")), "STR short: the Lv.20 book goes in the bag")
	gold = int(Game.profile.gold)
	check(Game.buy_book("arrow_of_rage") != "" and int(Game.profile.gold) == gold and _bag_index("arrow_of_rage") < 0, "another class's book is not sold")
	check(Game.buy_book("raving") != "", "a free stage has no book")
	Game.profile.gold = 10
	var inv := (Game.profile.inv as Array).size()
	var r := Game.buy_book("brutal_swing")
	check(r.contains("เหรียญไม่พอ") and int(Game.profile.gold) == 10 and (Game.profile.inv as Array).size() == inv and not SkillBook.learned(Game.profile, SkillBook.stage("brutal_swing")), "too poor: refused, nothing taken (%s)" % r)


func _read() -> void:
	_hero(&"warrior", 10, 0, {"str": 30})
	Game.add_item(SkillBook.item("roar", 2))
	Game.add_item(SkillBook.item("arrow_of_rage"))
	var roar := SkillBook.stage("roar")
	var r := Game.read_book(_bag_index("roar"))
	check(r.contains("15") and _bag_count("roar") == 2 and not SkillBook.learned(Game.profile, roar), "too low a level: refused (%s)" % r)
	r = Game.read_book(_bag_index("arrow_of_rage"))
	check(r.contains("อาชีพอื่น") and _bag_index("arrow_of_rage") >= 0, "another class's book: refused (%s)" % r)
	check(Game.read_book(-1) != "" and Game.read_book(99) != "", "no book there: refused")
	Game.profile.level = 15
	check(Game.read_book(_bag_index("roar")) == "", "at Lv.15 it reads")
	check(SkillBook.learned(Game.profile, roar) and Game.books().has("roar") and _bag_count("roar") == 1, "one book used, the move learnt")
	r = Game.read_book(_bag_index("roar"))
	check(r != "" and _bag_count("roar") == 1, "a move learnt is not read again (%s)" % r)
	# The stat short.
	_hero(&"warrior", 20, 1, {"str": 6})
	Game.add_item(SkillBook.item("sword_blast"))
	r = Game.read_book(_bag_index("sword_blast"))
	check(r.contains("STR") and r.contains("12") and _bag_count("sword_blast") == 1, "STR short: refused with the need (%s)" % r)
	Game.profile.adv = 0
	r = Game.read_book(_bag_index("sword_blast"))
	check(r != "" and _bag_count("sword_blast") == 1, "without the job step: refused (%s)" % r)
	Game.profile.adv = 1
	Game.profile.attrs.str = 12
	check(Game.read_book(_bag_index("sword_blast")) == "" and _bag_index("sword_blast") < 0, "STR 12: read, the last book gone from the bag")
	# A book of another class bought by that class reads there.
	_hero(&"archer", 10, 0, {"dex": 6})
	Game.add_item(SkillBook.item("arrow_of_rage"))
	check(Game.read_book(_bag_index("arrow_of_rage")) == "" and SkillBook.learned(Game.profile, SkillBook.stage("arrow_of_rage")), "the archer reads its own book")


func _unlock() -> void:
	_hero(&"warrior", 10, 0, {"str": 6})
	var swing := ClassData.find_skill(&"warrior", "brutal_swing")
	check(not Game.skill_unlocked(swing) and Game.effective_rank(swing) == 0, "a Lv.10 line is locked before its book")
	check(Game.skill_lock_reason(swing).contains("ต้องอ่าน"), "the reason says to read the book (%s)" % Game.skill_lock_reason(swing))
	check(not Game.loadout().has("brutal_swing"), "the line waits off the bar")
	check(Game.skill_unlocked(ClassData.find_skill(&"warrior", "raving")) and Game.skill_unlocked(ClassData.find_skill(&"warrior", "impact")), "the Lv.1 and Lv.5 lines need no book")
	Game.add_item(SkillBook.item("brutal_swing"))
	check(Game.read_book(_bag_index("brutal_swing")) == "", "the book read")
	check(Game.skill_unlocked(swing) and Game.effective_rank(swing) >= 1, "now it is unlocked")
	check(Game.loadout().has("brutal_swing"), "and on the bar")
	Game.profile.attrs.str = 2
	check(not Game.skill_unlocked(swing), "STR short again: locked like gear")
	var why := SkillBook.lock_text(Game.profile, swing)
	check(why.contains("STR") and why.contains("6") and Game.skill_lock_reason(swing) == why, "lock_text gives the need (%s)" % why)
	check(SkillBook.lacks(Game.profile, swing) == 4, "4 points short (%d)" % SkillBook.lacks(Game.profile, swing))
	check(SkillBook.learned(Game.profile, swing), "still learnt")
	Game.profile.attrs.str = 6
	check(Game.skill_unlocked(swing) and SkillBook.lock_text(Game.profile, swing) == "", "back at STR 6: unlocked")


## The raving line evolves into Triple Impact at Lv.60, only once its book is read.
func _cast_ids() -> Array:
	var out: Array = []
	for s in Game.loadout_skills():
		out.append(String((s as Dictionary).get("id", "")))
	return out


func _evolution() -> void:
	_hero(&"warrior", 60, 3, {"str": 36})
	var triple := ClassData.find_skill(&"warrior", "triple_impact")
	check(ClassData.skill_tier(triple) <= Game.class_tier() and int(triple.level) == 60, "Triple Impact is the raving line's Lv.60 stage")
	check(Game.loadout().has("raving"), "raving is on the bar")
	check(_cast_ids().has("raving") and not _cast_ids().has("triple_impact"), "at Lv.60 without its book raving is still cast (%s)" % ", ".join(_cast_ids()))
	check(String(ClassData.current_stage(&"warrior", "raving", 60, Game.class_tier(), Game.books()).id) == "raving", "current_stage stays on raving")
	check(String(ClassData.current_stage(&"warrior", "raving", 60, Game.class_tier()).id) == "triple_impact", "a world player (every book read) casts Triple Impact")
	check(not Game.skill_unlocked(triple), "Triple Impact is locked")
	check(Game.evolution_note(ClassData.find_skill(&"warrior", "raving")).contains("ต้องอ่าน"), "the evolution note asks for the book (%s)" % Game.evolution_note(ClassData.find_skill(&"warrior", "raving")))
	check(Game.buy_book("triple_impact") == "" and SkillBook.learned(Game.profile, triple), "bought and read at the Skill Master")
	check(_cast_ids().has("triple_impact") and not _cast_ids().has("raving"), "now Triple Impact is cast (%s)" % ", ".join(_cast_ids()))
	check(Game.skill_unlocked(triple), "and unlocked")
	Game.profile.attrs.str = 20
	check(not Game.skill_unlocked(triple) and SkillBook.lock_text(Game.profile, triple).contains("STR"), "STR short: the stage is locked (%s)" % SkillBook.lock_text(Game.profile, triple))


# --- Use ranks ------------------------------------------------------------------------

func _ranks() -> void:
	_hero(&"warrior", 30, 2, {"str": 50})
	var raving := ClassData.find_skill(&"warrior", "raving")
	var id := ClassData.rank_id(raving)
	var w := SkillBook.weight(raving)
	check(w == maxi(1, int(round(float(raving.get("cd", 0.0)) / SkillBook.USE_CD_UNIT))), "a cast adds %d uses (its cooldown)" % w)
	check(SkillBook.weight({"cd": 60.0}) == 12 and SkillBook.weight({"cd": 0.5}) == 1, "a 60 s skill counts 12 uses, a quick one 1")
	check(Game.skill_rank(id) <= 1, "raving starts at ★1 (%d)" % Game.skill_rank(id))
	var to2 := int(ceil(float(SkillBook.USES[2]) / float(w)))
	for i in to2 - 1:
		Game.note_skill_use(raving, false)
	check(Game.skill_rank(id) <= 1 and int(Game.skill_uses(id)[0]) == (to2 - 1) * w, "%d uses: still ★1" % ((to2 - 1) * w))
	Game.note_skill_use(raving, false)
	check(Game.skill_rank(id) == 2, "%d uses: ★2 (%d)" % [to2 * w, Game.skill_rank(id)])
	while int(Game.skill_uses(id)[0]) < int(SkillBook.USES[4]):
		Game.note_skill_use(raving, false)
	check(Game.skill_rank(id) == 3 and int(Game.skill_uses(id)[1]) == 0, "%d uses, none worthy: ★3, not ★4 (%d)" % [int(Game.skill_uses(id)[0]), Game.skill_rank(id)])
	var to4 := int(ceil(float(SkillBook.WORTHY[4]) / float(w)))
	for i in to4 - 1:
		Game.note_skill_use(raving, true)
	check(Game.skill_rank(id) == 3, "one worthy use short of %d: ★3" % SkillBook.WORTHY[4])
	Game.note_skill_use(raving, true)
	check(Game.skill_rank(id) == 4 and int(Game.skill_uses(id)[1]) >= int(SkillBook.WORTHY[4]), "%d worthy uses: ★4" % int(Game.skill_uses(id)[1]))
	check(SkillBook.rank_of(SkillBook.USES[5], SkillBook.WORTHY[5]) == 5 and SkillBook.rank_of(SkillBook.USES[5], SkillBook.WORTHY[5] - 1) == 4, "★5 asks %d worthy uses" % SkillBook.WORTHY[5])
	check(SkillBook.progress_text(0, 0).contains("150") and SkillBook.progress_text(99999, 99999) == "★5 เต็มแล้ว", "the progress text")
	# Worthy: a boss, or a monster at most WORTHY_GAP levels under the hero.
	check(SkillBook.worthy(50, 40, false) and not SkillBook.worthy(50, 39, false) and SkillBook.worthy(50, 1, true), "worthy: a boss or a monster near the hero's level")
	check(SkillBook.worthy(100 + 200, 90, false), "past Lv.100 the hero counts as Lv.100")
	# A line's evolutions share its rank (rank_id is the line's).
	check(ClassData.rank_id(ClassData.find_skill(&"warrior", "triple_impact")) == id, "the line's stages share its uses")
	# Passives grow by kills.
	var known: Array = []
	var later: Array = []
	for p in ClassData.passives(&"warrior"):
		if int(p.level) <= 30 and ClassData.skill_tier(p) <= Game.class_tier():
			known.append(String(p.id))
		else:
			later.append(String(p.id))
	check(not known.is_empty(), "a Lv.30 warrior has a passive (%s)" % ", ".join(known))
	for i in 3:
		Game.note_kill_use(i < 2)
	var ok := true
	for p in known:
		ok = ok and Game.skill_uses(p) == [3, 2]
	for p in later:
		ok = ok and Game.skill_uses(p) == [0, 0]
	check(ok, "three kills (two worthy): each known passive [3, 2], the later ones nothing")
	check(SkillBook.clean_uses({"a": [5, 9], "b": [-2, 0], "c": "x", 4: [1, 1]}) == {"a": [5, 5], "b": [0, 0]}, "clean_uses keeps worthy within uses and drops junk (%s)" % SkillBook.clean_uses({"a": [5, 9], "b": [-2, 0], "c": "x", 4: [1, 1]}))


# --- Save ------------------------------------------------------------------------------

func _save() -> void:
	_hero(&"warrior", 60, 3, {"str": 40})
	check(Game.buy_book("triple_impact") == "" and Game.buy_book("brutal_swing") == "", "two books read")
	Game.add_item(SkillBook.item("gladiator", 2))
	Game.add_item(SkillBook.item("arrow_of_rage"))
	var raving := ClassData.find_skill(&"warrior", "raving")
	for i in 40:
		Game.note_skill_use(raving, i % 2 == 0)
	Game.note_kill_use(true)
	var uses: Array = Game.skill_uses("raving")
	Game.slot = SLOT
	check(Game.save(), "saved")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(Game.save_path(SLOT)))
	check(parsed is Dictionary and Game._valid_profile(parsed), "the slot file is a valid profile (%s)" % (", ".join(Game.profile_problems(parsed)) if parsed is Dictionary else "not JSON"))
	# Another hero in another slot (a new hero is written to its slot at once).
	Game.slot = SLOT + 1
	Game.new_profile(&"mage", "อื่น", FaceKit.default_look())
	check(Game.load_game(SLOT) and Game.slot == SLOT, "loaded")
	Game.delete_save(SLOT + 1)
	check(String(Game.profile.class) == "warrior" and Game.books().has("triple_impact") and Game.books().has("brutal_swing") and Game.books().size() == 2, "the books read are kept (%s)" % Game.books())
	check(Game.skill_uses("raving") == uses and uses[0] > 0 and uses[1] > 0, "the uses are kept (%s)" % str(Game.skill_uses("raving")))
	check(_bag_count("gladiator") == 2 and _bag_count("arrow_of_rage") == 1, "the books in the bag are kept")
	check(_cast_ids().has("triple_impact"), "Triple Impact is still cast")
	# Repair: another class's book id or a book of no stage is dropped; worthy within uses.
	var raw: Dictionary = (parsed as Dictionary).duplicate(true)
	raw.books["arrow_of_rage"] = 1
	raw.books["no_such"] = 1
	raw.skill_use["raving"] = [10, 10]
	var fixed: Dictionary = Game._repair(raw)
	check(not fixed.books.has("arrow_of_rage") and not fixed.books.has("no_such") and fixed.books.has("triple_impact"), "repair keeps only the class's books (%s)" % fixed.books)
	var again: Variant = JSON.parse_string(JSON.stringify(fixed))
	check(again is Dictionary and Game._valid_profile(again), "the repaired profile is valid after JSON")
	var bad: Dictionary = (parsed as Dictionary).duplicate(true)
	bad.skill_use["raving"] = [3, 9]
	check(not Game._valid_profile(bad), "more worthy uses than uses fail the strict check")
	bad = (parsed as Dictionary).duplicate(true)
	bad.books["triple_impact"] = 2
	check(not Game._valid_profile(bad), "a book read twice fails the strict check")
	bad = (parsed as Dictionary).duplicate(true)
	(bad.inv as Array).append({"kind": "book", "id": "triple_impact", "class": "archer", "count": 1})
	check(not Game._valid_profile(bad), "a bag book of the wrong class fails the strict check")
	check(Game.save_code_roundtrip(), "the save code round trips")


func _storage() -> void:
	_hero(&"warrior", 10, 0)
	Game.add_item(SkillBook.item("arrow_of_rage", 2))
	check(Game.deposit_item(_bag_index("arrow_of_rage")), "the warrior stores the archer's books")
	var at := -1
	for k in Game.storage().size():
		if SkillBook.is_item(Game.storage()[k]):
			at = k
	check(at >= 0 and SharedStorage.valid_items(Game.storage()), "the storage holds them, valid")
	check(Game.storage_lock(Game.storage()[at]) == "", "any hero may take a book out")
	_hero(&"archer", 10, 0, {"dex": 6})
	at = -1
	for k in Game.storage().size():
		if SkillBook.is_item(Game.storage()[k]):
			at = k
	check(at >= 0 and Game.withdraw_item(at) and _bag_count("arrow_of_rage") == 2, "the archer takes them out")
	check(Game.read_book(_bag_index("arrow_of_rage")) == "" and _bag_count("arrow_of_rage") == 1, "and reads one")


# --- Drops ------------------------------------------------------------------------------

func _drops() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var n := 200000
	var got := 0
	var in_window := true
	var classes := {}
	for i in n:
		var b := SkillBook.drop_for(50, false, rng)
		if b.is_empty():
			continue
		got += 1
		var lv := int(SkillBook.stage(String(b.id)).level)
		in_window = in_window and lv <= 50 + SkillBook.DROP_ABOVE and lv >= 50 - SkillBook.DROP_BELOW and Game._valid_item(b)
		classes[String(b["class"])] = true
	check(absf(float(got) / n - SkillBook.DROP_CHANCE) < SkillBook.DROP_CHANCE * 0.2, "a Lv.50 monster drops a book at %.1f%% (%d of %d)" % [SkillBook.DROP_CHANCE * 100.0, got, n])
	check(in_window, "every book of Lv.%d-%d, valid" % [50 - SkillBook.DROP_BELOW, 50 + SkillBook.DROP_ABOVE])
	check(classes.size() >= 10, "books of every class drop (%d classes)" % classes.size())
	var boss := 0
	for i in 20000:
		if not SkillBook.drop_for(50, true, rng).is_empty():
			boss += 1
	check(absf(float(boss) / 20000.0 - SkillBook.BOSS_DROP) < SkillBook.BOSS_DROP * 0.15, "a boss at %d%% (%d)" % [int(SkillBook.BOSS_DROP * 100.0), boss])
	var lucky := 0
	for i in n:
		if not SkillBook.drop_for(50, false, rng, 2.0).is_empty():
			lucky += 1
	check(float(lucky) / float(maxi(got, 1)) > 1.6 and float(lucky) / float(maxi(got, 1)) < 2.4, "double luck: twice the books (%d vs %d)" % [lucky, got])
	var low := 0
	for i in 2000:
		if not SkillBook.drop_for(3, true, rng, 100.0).is_empty():
			low += 1
	check(low == 0, "a Lv.3 monster has no book to drop")
	var young := RandomNumberGenerator.new()
	young.seed = 5
	var ok := true
	for i in 3000:
		var b := SkillBook.drop_for(10, true, young, 100.0)
		ok = ok and not b.is_empty() and int(SkillBook.stage(String(b.id)).level) <= 10 + SkillBook.DROP_ABOVE
	check(ok, "a Lv.10 boss drops books up to Lv.%d" % (10 + SkillBook.DROP_ABOVE))


func _zone_drops() -> void:
	_hero(&"warrior", 40, 2)
	var zone := RecordingZone.new()
	zone.zone_id = &"volcano"
	zone.data = ZoneData.get_zone(&"volcano")
	zone.rng.seed = 7
	zone._book_rng.seed = 7
	add_child(zone)
	zone.set_process(false)
	var mob := QuietMob.new()
	mob.setup(StringName(zone.data.camps[0].monsters[0]), 40, Vector3.ZERO, null)
	zone.add_child(mob)
	mob.set_physics_process(false)
	var kills := 30000
	for i in kills:
		zone._drop_loot(mob)
	var books: Array = zone.items.filter(func(it): return SkillBook.is_item(it))
	var luck := 1.0 + zone._drop_fortune()
	var want := float(kills) * SkillBook.DROP_CHANCE * luck
	check(absf(float(books.size()) - want) < want * 0.35 + 5.0, "a field's kills drop books (%d of %d, ~%d)" % [books.size(), kills, int(want)])
	var valid := true
	for b in books:
		valid = valid and Game._valid_item(b) and int(SkillBook.stage(String(b.id)).level) <= 40 + SkillBook.DROP_ABOVE
	check(valid and not books.is_empty(), "each one a valid book near the monster's level")
	zone.items.clear()
	zone.is_town = true
	mob.is_boss = true
	for i in 3000:
		zone._book_drop(mob, Vector3.ZERO)
	check(zone.items.is_empty(), "no book drops in town")
	zone.is_town = false
	zone.is_tower = true
	for i in 3000:
		zone._book_drop(mob, Vector3.ZERO)
	check(zone.items.is_empty(), "nor in the tower")
	zone.is_tower = false
	for i in 3000:
		zone._book_drop(mob, Vector3.ZERO)
	check(zone.items.size() > 120, "a field boss drops them often (%d of 3000)" % zone.items.size())
	# The drop on the ground shows and picks up.
	var drop := LootDrop.new()
	drop.setup(SkillBook.item("roar"), 0, null, Vector3.ZERO)
	add_child(drop)
	check(drop.find_children("*", "Sprite3D", true, false).size() >= 1, "the book lies on the ground with its icon")
	check(drop.fits(), "and fits the bag")
	drop.queue_free()
	zone.queue_free()


# --- World players -------------------------------------------------------------------

func _world_players() -> void:
	for cls in ClassData.IDS:
		var r30 := WorldPlayers.skill_ranks(cls, 30, 0)
		var r90 := WorldPlayers.skill_ranks(cls, 90, 0)
		var never_lower := true
		var s30 := 0
		var s90 := 0
		for id in r30:
			never_lower = never_lower and int(r90.get(id, 0)) >= int(r30[id])
			s30 += int(r30[id])
		for id in r90:
			s90 += int(r90[id])
		check(never_lower and s90 > s30 and r90.size() >= r30.size(), "%s: a Lv.90 world player has more ★ than a Lv.30 one (%d vs %d), none lower" % [cls, s90, s30])
		var top := WorldPlayers.skill_ranks(cls, 100, 500, true, 0.0)
		var maxed := 0
		for id in top:
			if int(top[id]) >= 4:
				maxed += 1
		check(maxed > 0, "%s: a ★500 world player has skills at ★4+ (%d)" % [cls, maxed])
		for level in [10, 30, 60, 90, 100]:
			var adv := JobData.adv_for_level(level)
			var points := StatBuild.points_for(level, 0)
			var attrs := StatBuild.ai_attrs(points, cls, adv, {}, StatBuild.style_for_class(cls), level)
			var needs := SkillBook.needs_for(cls, adv, level)
			var met := true
			var total := 0
			for stat in attrs:
				total += int(attrs[stat])
			for stat in needs:
				met = met and int(attrs.get(stat, 0)) >= int(needs[stat])
			check(met and total == points, "%s Lv.%d: the AI's stats meet its books (%s vs %s)" % [cls, level, attrs, needs])


# --- The bag ---------------------------------------------------------------------------

func _ui() -> void:
	_hero(&"warrior", 15, 0, {"str": 9})
	Game.add_item(SkillBook.item("roar", 2))
	Game.add_item(SkillBook.item("arrow_of_rage"))
	Game.add_item(ItemData.potion("hp_s", 3))
	var order := GameMenu.bag_order(Game.profile.inv)
	check(order[0] == _bag_index("hp_s") if _bag_index("hp_s") >= 0 else true, "potions first in the bag")
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(&"inventory")
	await _frames(3)
	menu._selected_index = _bag_index("arrow_of_rage")
	menu._rebuild()
	await _frames(2)
	check(menu.find_child("ReadBook", true, false) == null, "another class's book has no อ่าน")
	var state := menu.find_child("BookState", true, false) as Label
	check(state != null and state.text.contains("อาชีพ"), "it says whose it is (%s)" % (state.text if state else "-"))
	check(menu.find_child("StackSell", true, false) != null and menu.find_child("StallItem", true, false) != null, "it can be sold or set on the stall")
	menu._selected_index = _bag_index("roar")
	menu._rebuild()
	await _frames(2)
	var read := menu.find_child("ReadBook", true, false) as Button
	check(read != null and not read.disabled, "the warrior's own book has อ่าน")
	if read != null:
		read.pressed.emit()
		await _frames(2)
	check(SkillBook.learned(Game.profile, SkillBook.stage("roar")) and _bag_count("roar") == 1, "อ่าน reads one book")
	menu._selected_index = _bag_index("roar")
	menu._rebuild()
	await _frames(2)
	read = menu.find_child("ReadBook", true, false) as Button
	state = menu.find_child("BookState", true, false) as Label
	check(read != null and read.disabled and state != null and state.text.contains("แล้ว"), "the second copy: อ่าน off, learnt already (%s)" % (state.text if state else "-"))
	menu.close_menu()
	menu.queue_free()
	# The merchant and the storage list a book.
	var shop := ShopScreen.new()
	add_child(shop)
	shop.open_shop()
	await _frames(3)
	check(shop.is_inside_tree(), "the merchant opens with books in the bag")
	shop.close_shop()
	shop.queue_free()
	var store := StorageScreen.new()
	add_child(store)
	store.open_storage()
	await _frames(3)
	check(store.is_inside_tree(), "the storage opens with books in the bag")
	store.queue_free()
	await _frames(1)
