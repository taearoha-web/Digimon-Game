class_name AiOwned

const KEY := "ai_owned"
const MAX_PER_SLOT := 3

const MAX_TOTAL := 120


static func record() -> Dictionary:
	if not Game.has_profile:
		return {}
	if not (Game.profile.get(KEY) is Dictionary):
		Game.profile[KEY] = {}
	return Game.profile[KEY]


static func keeps(item: Dictionary, cls: String) -> bool:
	if String(item.get("kind", "")) != "equip" or not ItemData.EQUIP_SLOTS.has(String(item.get("slot", ""))):
		return false
	var locked := ItemData.gear_class(item)
	return locked == "" or locked == cls


static func add(buyer_name: String, item: Dictionary) -> bool:
	var i := WorldPlayers.index_of(buyer_name)
	if i < 0 or not Game.has_profile:
		return false
	if not keeps(item, String(WorldPlayers.entry(i)["class"])):
		return false
	var rec := record()
	var mine: Array = rec.get(buyer_name, [])
	var slot := String(item.slot)
	mine.append(item.duplicate(true))
	var same: Array = mine.filter(func(it): return String(it.slot) == slot)
	if same.size() > MAX_PER_SLOT:
		same.sort_custom(func(a, b): return worth(a) > worth(b))
		mine.erase(same[same.size() - 1])
	rec[buyer_name] = mine
	_trim(rec)
	_sig = ""
	Game.mark_dirty()
	return true


static func _trim(rec: Dictionary) -> void:
	var total := 0
	for n in rec:
		total += (rec[n] as Array).size()
	while total > MAX_TOTAL:
		var low_name := ""
		var low_k := -1
		var low := INF
		for n in rec:
			var list: Array = rec[n]
			for k in list.size():
				var v := worth(list[k])
				if v < low:
					low = v
					low_name = n
					low_k = k
		if low_k < 0:
			return
		(rec[low_name] as Array).remove_at(low_k)
		if (rec[low_name] as Array).is_empty():
			rec.erase(low_name)
		total -= 1


static func worth(item: Dictionary) -> float:
	if item.is_empty():
		return -1.0
	var level := int(item.get("level", 1))
	var power := ItemData.gear_power(level) * ItemData.rarity_mult(int(item.get("rarity", 0)), 0.2) * (1.0 + HeroStats.PLUS_BONUS * float(int(item.get("plus", 0))))
	var rung := 0.5 if ChaturGear.is_item(item) else 0.0
	return (float(maxi(level, Game.MAX_LEVEL)) + rung) * TIER + power

const TIER := 1000000.0


static func wearable(item: Dictionary, level: int, stars: int) -> bool:
	var need := int(item.get("level", 1))
	if need <= Game.MAX_LEVEL:
		return level >= need
	return level >= Game.MAX_LEVEL and stars >= need - Game.MAX_LEVEL


static func best(i: int, level: int, stars: int) -> Dictionary:
	if not Game.has_profile or i < 0 or i >= WorldPlayers.size():
		return {}
	var mine: Variant = record().get(String(WorldPlayers.entry(i).name))
	if not (mine is Array) or (mine as Array).is_empty():
		return {}
	var out := {}
	for item: Dictionary in mine:
		if not wearable(item, level, stars):
			continue
		var slot := String(item.slot)
		if not out.has(slot) or worth(item) > worth(out[slot]):
			out[slot] = item
	return out


static func any() -> bool:
	if not Game.has_profile:
		return false
	var sig := "%d|%d" % [Game.slot, (Game.profile.get(KEY, {}) as Dictionary).size()]
	if sig != _sig:
		_sig = sig
		_any = not (Game.profile.get(KEY, {}) as Dictionary).is_empty()
	return _any

static var _sig := ""
static var _any := false
