class_name LootRules
extends RefCounted
## What the hero does with each kind of drop, chosen by the player on one screen
## (LootRulesView, the bag's "เก็บ/ขายอัตโนมัติ"): KEEP it, SELL it the moment it is picked
## up, or LEAVE it (it does not drop for the hero at all: Zone._spawn_loot).
##
## Every item falls under one key (key_of): gear by grade (Lv.1-100) or by its stars and its
## grade (ในตำนาน, เทพนิยาย), wings by their tier and grade, the class sets, every potion, every jewel and material, books, costumes.
## Gear and books have two keys, the hero's own class and another's (key + OTHER). Coins are
## always taken; a seasonal pair of guild wings (LegendWings) has no key: always kept.
##
## A choice is one integer flag of the hero ("lr_<key>"); without one a grade's key follows
## its plain one (GRADES: the choice from before the grades), and that what the old filter said (its "loot_mask" and "autosell_other" flags), else KEEP. For gear a
## slot rule (SLOT_KEYS) may overrule the grade, a SELL has a level limit (LEVEL_FLAG) and
## spares a piece better than the worn one (BETTER_FLAG, on by default).
##
## The same SELL rules sell what is already in the bag on request (bag_sale, sell_bag).
## Never sold: a locked or enhanced piece, and anything without a price (a costume).
## What was sold, either way, can be bought back (Buyback).

const LEAVE := 0
const KEEP := 1
const SELL := 2
const NAMES := {LEAVE: "ไม่เก็บ", KEEP: "เก็บ", SELL: "ขาย"}
const FLAG := "lr_"
const OTHER := "_x"
## The kinds that fall in more than one grade: rarity -> the key ending of that grade; the
## plain key is the lowest grade's.
const GRADES := {"st50": {4: "r"}, "st100": {4: "r"}, "st150": {4: "r"}, "st200": {4: "r"}, "w_star": {4: "r"}, "w100": {1: "b", 2: "g", 3: "p", 4: "r"}}
## The tabs whose rows keep_from sets.
const GRADED_TABS: Array[String] = ["gear", "star", "wings"]
const LEVEL_FLAG := "lr_level"
const BETTER_FLAG := "lr_better"
## The level limits offered for selling Lv.1-100 gear (0 = every level).
const LEVEL_STEPS: Array[int] = [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100]
const STAR_TIERS: Array[int] = [50, 100, 150, 200]
## A choice about something worth this much (or a RARE key) is asked about first.
const DEAR := 20000
const RARE := ["div", "set", "dragon", "s350", "s500", "chatur", "w_dragon", "w500", "w_chatur", "wk3", "wk4"]
const TABS := [["gear", "อุปกรณ์"], ["star", "อุปกรณ์ดาว"], ["wings", "ปีก"], ["potion", "ยา"], ["jewel", "เพชร/วัตถุดิบ"], ["more", "ตำรา/อื่น ๆ"]]


# --- The rules ------------------------------------------------------------------------

## The key an item falls under ("" = always kept, no choice).
static func key_of(item: Dictionary) -> String:
	match String(item.get("kind", "")):
		"potion":
			return "p_" + String(item.get("id", ""))
		"jewel":
			if WeeklyCollect.is_piece(item):
				return "wk%d" % WeeklyCollect.rank_of(item)
			return "j_" + String(item.get("id", ""))
		"equip":
			if LegendWings.is_item(item):
				return ""
			return _gear_key(item) + (OTHER if Game.is_other_class(item) else "")
	if SkillBook.is_item(item):
		if String(item.get("class", "")) != String(Game.profile.get("class", "")):
			return "book" + OTHER
		return "book_read" if SkillBook.learned(Game.profile, SkillBook.stage(String(item.get("id", "")))) else "book"
	return ""


static func _gear_key(item: Dictionary) -> String:
	var wings := String(item.get("slot", "")) == "wings"
	if ChaturGear.is_item(item):
		return "w_chatur" if wings else "chatur"
	if Star500Gear.is_item(item):
		return "w500" if wings else "s500"
	if DragonGearData.is_item(item):
		return "w_dragon" if wings else "dragon"
	if wings:
		return _graded("w_star" if StarWingData.is_wing(item) else "w100", item)
	if Star350Gear.is_item(item):
		return "s350"
	if SetGearData.is_item(item):
		return "set"
	if DivineGearData.is_item(item):
		return "div"
	if StarGearData.is_star(item):
		return _graded("st%d" % StarGearData.item_tier(item), item)
	return "g%d" % clampi(int(item.get("rarity", 0)), 0, 4)


## [param base]'s key for the item's grade (GRADES).
static func _graded(base: String, item: Dictionary) -> String:
	return base + String(GRADES.get(base, {}).get(int(item.get("rarity", 0)), ""))


## The plain key of a grade's key, own or other class ("st50r_x" -> "st50_x"), "" for any other.
static func plain_of(key: String) -> String:
	var tail := OTHER if key.ends_with(OTHER) else ""
	var body := key.trim_suffix(OTHER)
	for base: String in GRADES:
		if GRADES[base].values().any(func(end): return body == base + String(end)):
			return base + tail
	return ""


## What the player chose for [param key] (KEEP / SELL / LEAVE).
static func value(key: String) -> int:
	if key == "":
		return KEEP
	var flags: Dictionary = Game.profile.get("flags", {})
	if flags.has(FLAG + key):
		return clampi(int(flags[FLAG + key]), LEAVE, SELL)
	var plain := plain_of(key)
	return value(plain) if plain != "" else default_of(key)


## Without a choice: the old pickup filter's grades and its "sell the other classes' gear".
static func default_of(key: String) -> int:
	var base := key.trim_suffix(OTHER)
	var grade := -1
	if base.length() == 2 and base.begins_with("g"):
		grade = int(base.substr(1))
	elif base.begins_with("st") or base == "div":
		grade = 4
	if grade < 0:
		return KEEP
	var flags: Dictionary = Game.profile.get("flags", {})
	if (int(flags.get("loot_mask", 31)) >> grade) & 1 == 0:
		return LEAVE
	return SELL if key.ends_with(OTHER) and int(flags.get("autosell_other", 0)) == 1 else KEEP


static func set_value(key: String, choice: int) -> void:
	# The grades that only followed this key stay as they were.
	var tail := OTHER if key.ends_with(OTHER) else ""
	for end: String in GRADES.get(key.trim_suffix(OTHER), {}).values():
		var grade := key.trim_suffix(OTHER) + end + tail
		if not Game.profile.flags.has(FLAG + grade):
			Game.profile.flags[FLAG + grade] = value(grade)
	Game.profile.flags[FLAG + key] = clampi(choice, LEAVE, SELL)
	Game.mark_dirty()


## The level limit for selling gear by its grade: only below it (0 = every level).
static func level_limit() -> int:
	return int(Game.profile.get("flags", {}).get(LEVEL_FLAG, 0))


static func set_level_limit(level: int) -> void:
	Game.profile.flags[LEVEL_FLAG] = clampi(level, 0, 100)
	Game.mark_dirty()


## A piece better than the one worn is kept, not sold.
static func spares_better() -> bool:
	return int(Game.profile.get("flags", {}).get(BETTER_FLAG, 1)) == 1


static func set_spares_better(on: bool) -> void:
	Game.profile.flags[BETTER_FLAG] = 1 if on else 0
	Game.mark_dirty()


## What happens to [param item] when it drops.
static func rule(item: Dictionary) -> int:
	if not Game.has_profile or item.is_empty():
		return KEEP
	var key := key_of(item)
	var choice := value(key)
	var graded := key.length() >= 2 and key.begins_with("g") and key[1].is_valid_int()
	if graded:
		# The slot's own rule comes first (KEEP there = by the grade).
		var by_slot := value("s_" + String(item.get("slot", "")))
		if by_slot != KEEP:
			choice = by_slot
	if choice != SELL:
		return choice
	if graded and level_limit() > 0 and int(item.get("level", 1)) >= level_limit():
		return KEEP
	if not sellable(item) or (spares_better() and is_better(item)):
		return KEEP
	return SELL


## Whether a drop appears for the hero at all.
static func takes(item: Dictionary) -> bool:
	return rule(item) != LEAVE


## May the rules sell it at all?
static func sellable(item: Dictionary) -> bool:
	return not ItemData.is_locked(item) and int(item.get("plus", 0)) <= 0 and ItemData.sell_price(item) > 0


## The coins a picked-up [param item] is sold for at once (0: it goes into the bag).
static func pickup_sale(item: Dictionary) -> int:
	return ItemData.sell_price(item) if rule(item) == SELL else 0


## Whether gear of the hero's own class would make the hero stronger than what is worn in
## its slot.
static func is_better(item: Dictionary) -> bool:
	if String(item.get("kind", "")) != "equip" or Game.is_other_class(item):
		return false
	var slot := String(item.get("slot", ""))
	var worn: Dictionary = Game.profile.get("equip", {})
	if not worn.has(slot):
		return true
	# Both weighed with their stat needs met, on the same stats.
	var who: Dictionary = Game.profile.duplicate()
	var attrs: Dictionary = (who["attrs"] as Dictionary).duplicate()
	for piece in [item, worn[slot]]:
		var n := StatBuild.need(piece, who["class"], int(who.get("adv", 0)))
		if not n.is_empty():
			attrs[String(n.stat)] = maxi(int(attrs.get(String(n.stat), 0)), int(n.points))
	who["attrs"] = attrs
	var now := GuildWarData.power_of(HeroStats.compute(who))
	who["equip"] = worn.duplicate()
	who["equip"][slot] = item
	return GuildWarData.power_of(HeroStats.compute(who)) > now * 1.0001


# --- The bag --------------------------------------------------------------------------

## Bag indices the SELL rules would sell now.
static func bag_sale() -> Array[int]:
	var out: Array[int] = []
	for i in Game.profile["inv"].size():
		if rule(Game.profile["inv"][i]) == SELL:
			out.append(i)
	return out


## Sells what [method bag_sale] picks, in one go. Returns {count, gold}.
static func sell_bag() -> Dictionary:
	var picked := bag_sale()
	var inv: Array = Game.profile["inv"]
	var total := 0
	var sold: Array = []
	for k in range(picked.size() - 1, -1, -1):
		var price := ItemData.sell_price(inv[picked[k]])
		total += price
		sold.append([inv[picked[k]], price])
		inv.remove_at(picked[k])
	if not picked.is_empty():
		Buyback.note_all(sold)
		Game.add_gold(total)
		Game.inventory_changed.emit()
		Game.save_soon()
	return {"count": picked.size(), "gold": total}


# --- The screen's rows ----------------------------------------------------------------

## The rows of a tab: {head} for a heading, else {key, name, color, item (a sample, for its
## icon and price), pair (own / another class)}; "slot": KEEP there reads "ตามเกรด".
static func rows(tab: String) -> Array[Dictionary]:
	var cls := String(Game.profile.get("class", "warrior"))
	var roll := RandomNumberGenerator.new()
	roll.seed = 7
	var out: Array[Dictionary] = []
	match tab:
		"gear":
			out.append({"head": "เกรดของอุปกรณ์ Lv.1–100"})
			for r in 5:
				out.append(_row("g%d" % r, ItemData.RARITY_NAMES[r], ItemData.generate(20 + r * 20, StringName(cls), roll, r, "weapon"), true))
			out.append({"head": "เจาะจงชนิด (มาก่อนเกรด)"})
			for slot in ItemData.SLOTS:
				var row := _row("s_" + slot, ItemData.SLOT_NAMES[slot], ItemData.generate(60, StringName(cls), roll, 0, slot), false)
				row["slot"] = true
				out.append(row)
		"star":
			out.append({"head": "อุปกรณ์ดาว"})
			for tier in STAR_TIERS:
				for grade in [3, 4]:
					out.append(_row("st%d%s" % [tier, GRADES["st%d" % tier].get(grade, "")], "อุปกรณ์ %d ดาว %s" % [tier, ItemData.RARITY_NAMES[grade]], StarProgression.item(StringName(cls), tier, "weapon", roll, grade), true))
			out.append({"head": "ชุดพิเศษ (ระดับเทพนิยายทุกชิ้น)"})
			out.append(_row("div", "ชุดประจำอาชีพ 200 ดาว", DivineGearData.item(StringName(cls), "weapon", roll), true))
			out.append(_row("set", "ชุดเซต 250 ดาว", SetGearData.item(cls, "weapon"), true))
			out.append(_row("dragon", "อาวุธเทพมังกร 300 ดาว", DragonGearData.weapon(StringName(cls), roll), true))
			out.append(_row("s350", "ชุด%s 350 ดาว" % Star350Gear.TAG, Star350Gear.item(cls, "weapon"), true))
			out.append(_row("s500", "ชุด%s 500 ดาว" % Star500Gear.TAG, Star500Gear.item(cls, "weapon"), true))
			out.append(_row("chatur", "ชุด%s" % ChaturGear.TAG, ChaturGear.item(cls, "weapon"), true))
		"wings":
			for grade in 5:
				out.append(_row("w100" + String(GRADES.w100.get(grade, "")), "ปีก Lv.100 %s" % ItemData.RARITY_NAMES[grade], ItemData.wings(roll, cls, grade), true))
			for grade in [3, 4]:
				out.append(_row("w_star" + String(GRADES.w_star.get(grade, "")), "ปีก 100 ดาว %s" % ItemData.RARITY_NAMES[grade], StarWingData.item(cls, roll, grade), true))
			out.append(_row("w_dragon", "ปีกเทพมังกร 300 ดาว", DragonGearData.wings(StringName(cls), roll), true))
			out.append(_row("w500", "ปีก 500 ดาว", Star500Gear.item(cls, "wings"), true))
			out.append(_row("w_chatur", "ปีก%s" % ChaturGear.TAG, ChaturGear.item(cls, "wings"), true))
		"potion":
			for id in ["hp_s", "hp_m", "hp_l", "hp_xl", "hp_war", "hp_xxl", "hp_god", "mp_s", "mp_m", "mp_l", "mp_xl", "mp_xxl"]:
				out.append(_row("p_" + id, ItemData.POTIONS[id].name, ItemData.potion(id, 1), false))
			for id in ItemData.POTIONS:
				if not String(id).begins_with("hp_") and not String(id).begins_with("mp_"):
					out.append(_row("p_" + String(id), ItemData.POTIONS[id].name, ItemData.potion(String(id), 1), false))
		"jewel":
			for id in ItemData.JEWELS:
				if not WeeklyCollect.is_piece({"kind": "jewel", "id": id}):
					out.append(_row("j_" + String(id), ItemData.JEWELS[id].name, ItemData.jewel(String(id)), false))
		"more":
			out.append({"head": "ตำราสกิล"})
			var own := SkillBook.stages(cls)
			if not own.is_empty():
				out.append(_row("book", "ตำราอาชีพฉันที่ยังไม่ได้เรียน", SkillBook.item(String(own[0].id)), false))
				out.append(_row("book_read", "ตำราอาชีพฉันที่เรียนแล้ว", SkillBook.item(String(own[-1].id)), false))
			for id in ClassData.IDS:
				var stages := SkillBook.stages(id)
				if String(id) != cls and not stages.is_empty():
					out.append(_row("book" + OTHER, "ตำราอาชีพอื่น", SkillBook.item(String(stages[0].id)), false))
					break
			out.append({"head": "ของสะสมประจำสัปดาห์"})
			for r in WeeklyCollect.PIECES:
				var row := _row("wk%d" % r, "ของสะสมระดับ%s" % WeeklyCollect.RANKS[r], ItemData.jewel("wk1_%d" % r), false)
				row["color"] = WeeklyCollect.RANK_COLORS[r]
				out.append(row)
	return out


static func _row(key: String, title: String, sample: Dictionary, pair: bool) -> Dictionary:
	return {"key": key, "name": title, "item": sample, "color": ItemData.color_of(sample), "pair": pair}


## Every key of a tab (own and other class).
static func keys(tab: String) -> Array[String]:
	var out: Array[String] = []
	for row in rows(tab):
		if row.has("key"):
			out.append(String(row.key))
			if bool(row.pair):
				out.append(String(row.key) + OTHER)
	return out


## Worth asking about before it is sold or left behind.
static func is_dear(row: Dictionary) -> bool:
	return RARE.has(String(row.key)) or ItemData.unit_sell_price(row.item) >= DEAR


## "แนะนำ": plain gear of both classes and small potions are sold, everything else is kept.
static func recommend() -> void:
	reset()
	for r in 2:
		set_value("g%d" % r, SELL)
	for r in 3:
		set_value("g%d%s" % [r, OTHER], SELL)
	for id in ["hp_s", "mp_s"]:
		set_value("p_" + id, SELL)


## "เก็บตั้งแต่ระดับ": gear, star gear and wings of both classes are kept from the grade
## [param rarity] up (4: เทพนิยาย alone), and [param below] (SELL / LEAVE) is done with every
## lower one, at every level. Potions, jewels and the rest stay as chosen.
static func keep_from(rarity: int, below := SELL) -> void:
	for tab in GRADED_TABS:
		for row in rows(tab):
			if not row.has("key"):
				continue
			var choice := KEEP if _grade(row) >= rarity else below
			set_value(String(row.key), choice)
			if bool(row.pair):
				set_value(String(row.key) + OTHER, choice)
	set_level_limit(0)


## The grade everything is kept from now ({from, below}); from = -1 when the rows say
## something keep_from would not.
static func kept_from() -> Dictionary:
	var lowest := value("g0")
	var from := 0
	if lowest != KEEP:
		while from < 5 and value("g%d" % from) == lowest:
			from += 1
	if from > 4 or (from > 0 and level_limit() > 0):
		return {"from": -1, "below": SELL}
	for tab in GRADED_TABS:
		for row in rows(tab):
			if not row.has("key"):
				continue
			var due := KEEP if _grade(row) >= from else lowest
			if value(String(row.key)) != due or (bool(row.pair) and value(String(row.key) + OTHER) != due):
				return {"from": -1, "below": SELL}
	return {"from": from, "below": lowest if from > 0 else SELL}


## (A slot's rule has no grade: it gives way to the grade's.)
static func _grade(row: Dictionary) -> int:
	return 99 if bool(row.get("slot", false)) else int((row.item as Dictionary).get("rarity", 0))


## Everything is kept again.
static func reset() -> void:
	var flags: Dictionary = Game.profile.flags
	for key in flags.keys():
		if String(key).begins_with(FLAG) or String(key) in ["loot_mask", "autosell_other", "autosell_mask", "autosell_level"]:
			flags.erase(key)
	Game.mark_dirty()
