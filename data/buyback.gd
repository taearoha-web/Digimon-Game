class_name Buyback
extends RefCounted
## "ซื้อคืน": what the hero sold to the shop and can have back for the coins it brought.
## Every sale to the shop is noted, whichever way it was made: one item or a count
## (Game.sell_item), many at once (Game.sell_many), the bag by the rules
## (LootRules.sell_bag) and a drop sold as it is picked up (LootDrop). What goes to another
## player (the hero's stall, a world player's stall, a trade) is not here: it is theirs.
##
## Saved with the hero (profile "buyback"), the newest first: [{item (the whole item as it
## was, a stack with the count sold), gold (what the sale paid), at (unix time)}]. At most
## MAX of them: the KEEP_NEWEST last sales always stay, and of the older ones the least
## worth goes first (_trim), so a hunt's worth of junk never pushes a good piece out.
##
## A sale is bought back whole and once, for exactly its gold: the entry leaves the list
## as the item goes into the bag, so nothing is gained by selling and buying back.
##
## Everything here is static; BuybackView shows it (the shop, the bag, the loot rules).

const KEY := "buyback"
## (hosting/accounts/server/accounts.js refuses a longer list: BUYBACK_MAX.)
const MAX := 30
const KEEP_NEWEST := 10
## What a sale can hold: never a costume or the Legendary Guild Wings, which no shop takes.
const KINDS := ["equip", "potion", "jewel", SkillBook.KIND]
## The worth of one of a stack (its sale price) from which it counts as grade 1, 2, 3 and 4
## beside gear's own grade: a feather, a dragon's scale, a set core, a class core.
const STACK_GRADES := [1000, 8000, 20000, 60000]


# --- The list ---------------------------------------------------------------------------

## The hero's sales, newest first (the saved list itself).
static func entries() -> Array:
	if not Game.profile.get(KEY) is Array:
		Game.profile[KEY] = []
	return Game.profile[KEY]


## [param item] was sold to the shop for [param gold] coins ([param count] of a stack, all
## of it by default). Called before the coins are paid, so whoever hears of them finds it.
static func note(item: Dictionary, gold: int, count := 0) -> void:
	var sold := item.duplicate()
	if count > 0 and ItemData.is_stackable(sold):
		sold["count"] = count
	note_all([[sold, gold]])


## Several sold in one go ([[item, gold], ...]): the best of them count as the newest, so
## the list keeps those when more were sold than it holds.
static func note_all(sold: Array) -> void:
	var at := maxi(0, int(WorldPresence.clock()))
	var fresh: Array = sold.map(func(s): return {"item": (s[0] as Dictionary).duplicate(true), "gold": maxi(0, int(s[1])), "at": at})
	fresh.sort_custom(worth_more)
	var list := entries()
	for k in range(fresh.size() - 1, -1, -1):
		list.push_front(fresh[k])
	_trim(list)
	Game.mark_dirty()


## Over MAX: out of what is older than the KEEP_NEWEST last sales, the lowest grade goes
## first, then the cheapest, then the oldest.
static func _trim(list: Array) -> void:
	while list.size() > MAX:
		var least := KEEP_NEWEST
		for k in range(KEEP_NEWEST + 1, list.size()):
			if not worth_more(list[k], list[least]):
				least = k
		list.remove_at(least)


## Is sale [param a] worth more than [param b] (its grade, then its coins)?
static func worth_more(a: Dictionary, b: Dictionary) -> bool:
	var ga := grade_of(a.item)
	var gb := grade_of(b.item)
	return ga > gb if ga != gb else int(a.gold) > int(b.gold)


## How rare a sold item is, 0..4: gear by its grade, a piece of the weekly collection by its
## rank, any other stack by what one of it sells for.
static func grade_of(item: Dictionary) -> int:
	if item.get("kind", "") == "equip":
		return clampi(int(item.get("rarity", 0)), 0, 4)
	if WeeklyCollect.is_piece(item):
		return clampi(WeeklyCollect.rank_of(item), 0, 4)
	var unit := ItemData.unit_sell_price(item)
	var grade := 0
	for least in STACK_GRADES:
		if unit >= int(least):
			grade += 1
	return grade


## The sales as the view lists them: newest first, or the best first (of equals the newest).
static func shown(best_first: bool) -> Array:
	var list := entries()
	if not best_first:
		return list.duplicate()
	var order := range(list.size())
	order.sort_custom(func(a, b):
		if worth_more(list[a], list[b]) or worth_more(list[b], list[a]):
			return worth_more(list[a], list[b])
		return a < b)
	return order.map(func(k): return list[k])


## What every sale of many things says before it is made.
static func promise() -> String:
	return "ขายแล้วซื้อคืนได้ในราคาเดิม (เก็บไว้ %d รายการ ของมีค่าน้อยหายไปก่อน)" % MAX


# --- Buying back --------------------------------------------------------------------------

## Why [param entry] cannot be bought back now: "gone" (it was already, or the list let it
## go), "gold" (not enough coins), "bag" (no room), "" when it can.
static func problem(entry: Dictionary) -> String:
	if _index_of(entry) < 0:
		return "gone"
	if int(Game.profile.gold) < int(entry.gold):
		return "gold"
	return "" if _fits(entry.item) else "bag"


## Room for it in the bag: a free slot, or a pile a stack joins (Game.add_item).
static func _fits(item: Dictionary) -> bool:
	if Game.inventory_free() > 0:
		return true
	return ItemData.is_stackable(item) and Game.profile.inv.any(func(have):
		return have.get("kind", "") == item.get("kind", "") and have.get("id") == item.get("id"))


## Buys [param entry] (one of [method entries]) back: its coins paid, the item in the bag as
## it was, the entry gone. Returns "" or the [method problem] that kept it, with nothing changed.
## No daily quest, guild goal or drop counts it: it was the hero's already.
static func buy(entry: Dictionary) -> String:
	var why := problem(entry)
	if why != "":
		return why
	entries().remove_at(_index_of(entry))
	Game.spend_gold(int(entry.gold))
	Game.add_item((entry.item as Dictionary).duplicate(true))
	Game.save_soon()
	return ""


## Where this very sale stands in the list (two alike sales are two entries), -1 when gone.
static func _index_of(entry: Dictionary) -> int:
	var list := entries()
	for k in list.size():
		if is_same(list[k], entry):
			return k
	return -1


# --- Save ---------------------------------------------------------------------------------

## A saved sale that may be loaded: an item the bag could hold and a shop takes, never
## locked, and whole numbers. The server checks the same (validBuyback).
static func valid_entry(entry: Variant) -> bool:
	if not entry is Dictionary or entry.size() != 3 or not entry.get("item") is Dictionary:
		return false
	var item: Dictionary = entry.item
	if not item.get("kind") in KINDS or item.has(ItemData.LOCK_KEY) or not Game._valid_item(item) or LegendWings.is_item(item):
		return false
	return Game._valid_integer(entry.get("gold")) and Game._valid_integer(entry.get("at"))


static func valid(value: Variant) -> bool:
	return value is Array and value.size() <= MAX and value.all(func(entry): return valid_entry(entry))


## A save being read, before any check: a sale that cannot be read goes, and only that; no
## list at all when it is not one.
static func clean(data: Variant) -> void:
	if not data is Dictionary or not data.has(KEY):
		return
	if not data[KEY] is Array:
		data.erase(KEY)
		return
	var list: Array = (data[KEY] as Array).filter(func(entry): return valid_entry(entry))
	_trim(list)
	data[KEY] = list


## Restores the types JSON loses (and the shape older saves lack: an empty list).
static func repair(data: Dictionary) -> void:
	if not data.get(KEY) is Array:
		data[KEY] = []
	for entry in data[KEY]:
		entry["gold"] = int(entry.gold)
		entry["at"] = int(entry.at)
		Game._repair_item(entry.item)
		ItemData.migrate_wings(entry.item, String(data.get("class", "warrior")))
