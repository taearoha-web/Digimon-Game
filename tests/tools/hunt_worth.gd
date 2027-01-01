class_name HuntWorth
extends RefCounted
## What hunting pays, for weighing the dungeons' rewards against it (dungeon_fit_test,
## tests/tools/dungeon_worth): the map that suits a hero (MapPlan.best_for) hunted for some
## minutes at WorldGear's measured kills a minute, every kill's drops rolled by the game's own
## tables (one in ten an elite, WorldGear.ELITE_SHARE, no bosses, no events).


## {gold (coins and what the drops sell for), exp, count: {jewel id: expected count}, kills}.
static func hunt(level: int, stars: int, minutes: float, cls: StringName = &"warrior", samples := 4000) -> Dictionary:
	var id := MapPlan.best_for(level, stars)
	var z := ZoneData.get_zone(id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var ids: Array = []
	for camp in z.camps:
		for m in camp.monsters:
			ids.append([StringName(m), camp.get("levels", z.level)])
	var gold := 0.0
	var exp_sum := 0.0
	var count := {}
	var boost := 1.0 + maxf(0.0, float(z.get("gear_star", 0)) / 25.0)
	for i in samples:
		var pick: Array = ids[i % ids.size()]
		var lv := rng.randi_range(int(pick[1][0]), int(pick[1][1]))
		var s := MonsterData.stats_for(pick[0], lv)
		var elite := rng.randf() < WorldGear.ELITE_SHARE
		gold += float(s.gold)
		exp_sum += float(s.exp) * boost
		for item in _drops(id, z, cls, lv, elite, rng):
			gold += float(ItemData.sell_price(item))
			if item.get("kind", "") == "jewel":
				count[item.id] = float(count.get(item.id, 0.0)) + float(item.get("count", 1))
	var kills := WorldGear.kills_per_minute(level, stars) * minutes
	var per := kills / float(samples)
	for key in count:
		count[key] = float(count[key]) * per
	return {"zone": id, "gold": gold * per, "exp": exp_sum * per, "count": count, "kills": kills}


static func _drops(id: StringName, z: Dictionary, cls: StringName, lv: int, elite: bool, rng: RandomNumberGenerator) -> Array:
	if bool(z.get("underworld_loot", false)):
		return UnderworldData.kill_drops(cls, false, 0.0, 1.0, rng)
	var out: Array = Zone.jewel_drops(z, 0.0, 1.0, rng)
	out.append_array(Zone.mount_mat_drops(0.0, rng))
	if rng.randf() < ItemData.feather_chance(int(z.get("star", 0))):
		out.append(ItemData.jewel("feather"))
	var book := SkillBook.drop_for(lv, false, rng, 1.0)
	if not book.is_empty():
		out.append(book)
	if bool(z.get("endgame_loot", false)):
		out.append_array(EndgameFields.kill_drops(cls, false, elite, 0.0, rng))
	elif bool(z.get("heaven_loot", false)):
		out.append_array(HeavenRealmData.kill_drops(cls, false, elite, 0.0, rng))
	elif bool(z.get("sky_isle_loot", false)):
		out.append_array(SkyIsleLoot.kill_drops(cls, false, elite, 0.0, rng))
	elif StarProgression.is_region(id):
		if rng.randf() < (Zone.STAR_GEAR_ELITE if elite else Zone.STAR_GEAR_NORMAL):
			out.append(StarProgression.random_item(ItemData.drop_class(cls, rng), int(z.gear_star), rng))
		if rng.randf() < Zone.STAR_WING_DROP:
			out.append(ItemData.wings(rng, String(ItemData.drop_class(cls, rng))))
	else:
		var loot: Dictionary = z.get("loot", {})
		if rng.randf() < float(loot.get("gear", Zone.DROP_RATE_GEAR)):
			out.append(ItemData.generate(lv, ItemData.drop_class(cls, rng), rng))
		if rng.randf() < float(loot.get("wing", 0.0)):
			out.append(ItemData.wings(rng, String(ItemData.drop_class(cls, rng))))
	return out


## What a dungeon's pay is worth in coins, {gold, exp, items: [..]} as hunt's gold.
static func pay(paid: Dictionary) -> float:
	var out := float(paid.gold)
	for item in paid.items:
		out += float(ItemData.sell_price(item))
	return out


static func count_of(items: Array, id: String) -> int:
	var n := 0
	for item in items:
		if item.get("kind", "") == "jewel" and String(item.id) == id:
			n += int(item.get("count", 1))
	return n
