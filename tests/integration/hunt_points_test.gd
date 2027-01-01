extends Node
## แต้มล่า (HuntPoints): earning, the opening, the exchange, a full bag, the save, and the
## price rule worked out from the game's own chances (see "The price rule").
var checks := 0
var failures := 0

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	ZoneData.ensure()
	_earning()
	_offers()
	_exchange()
	_saves()
	_prices()
	_levelling_prices()
	_chatur_hours()
	await _kills()
	await _view()
	print("hunt_points_test: %d checks, %d failures" % [checks, failures])
	print("PASS" if failures == 0 else "FAIL")
	get_tree().quit(0 if failures == 0 else 1)


func _hero(cls := &"warrior", level := 100) -> void:
	Game.new_profile(cls, "นักล่า")
	Game.profile["level"] = level


# --- Earning --------------------------------------------------------------------------

func _earning() -> void:
	_hero()
	var t := float(MapPlan.OPEN_UNIX)
	check(HuntPoints.add(&"meadow", "normal", t - 1.0) == 0 and HuntPoints.points(&"meadow") == 0, "nothing counts before the plan opens")
	var total := 0
	for kind in MapPlan.POINTS:
		total += int(MapPlan.POINTS[kind])
		check(HuntPoints.add(&"meadow", kind, t) == int(MapPlan.POINTS[kind]), "%s gives its points" % kind)
	check(HuntPoints.points(&"meadow") == total and HuntPoints.points(&"desert") == 0, "each map has its own purse")
	check(HuntPoints.add(&"town", "normal", t) == 0 and HuntPoints.add(&"meadow", "nothing", t) == 0, "only the plan's maps and kinds count")
	Game.profile.hunt["meadow"] = HuntPoints.MAX_POINTS
	HuntPoints.add(&"meadow", "boss", t)
	check(HuntPoints.points(&"meadow") == HuntPoints.MAX_POINTS, "a purse has a top")


## Real monsters in a real field: the points come with the loot, by what fell.
func _kills() -> void:
	var want_open := MapPlan.open(WorldPresence.clock())
	_hero()
	var zone := Zone.new()
	zone.zone_id = &"dawn_forest"
	add_child(zone)
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().process_frame
	var spot := zone.hero.global_position if is_instance_valid(zone.hero) else Vector3.ZERO
	var ids := StarMonsters.ids_for(&"dawn_forest")
	var rows := [[ids[0], false, 1.0, "normal"], [ids[4], false, 1.0, "elite"], [ids[6], true, 1.0, "boss"], [ids[0], false, 0.3, ""]]
	for r in rows:
		var mob := Mob.new()
		mob.setup(r[0], 105, spot, zone.hero)
		zone.add_child(mob)
		if bool(r[1]):
			zone._boss = mob
		# (Another fighter dealt the rest.)
		mob.party_damage = int(100.0 * float(r[2]))
		mob.others_damage = 100 - mob.party_damage
		var before := HuntPoints.points(&"dawn_forest")
		zone._on_mob_died(mob)
		var got := HuntPoints.points(&"dawn_forest") - before
		var want := int(MapPlan.POINTS.get(r[3], 0)) if want_open else 0
		check(got == want, "%s killed (share %.1f): %d points, want %d" % [r[0], r[2], got, want])
		mob.queue_free()
	zone.queue_free()
	await get_tree().process_frame


# --- The page -------------------------------------------------------------------------

func _view() -> void:
	_hero()
	Game.profile.hunt = {"sky_citadel": 1000, "heaven_realm": 9000}
	var view := HuntPointsView.new()
	add_child(view)
	check(not view.is_open and not view._root.visible, "it never opens by itself")
	view.open(&"sky_citadel")
	await get_tree().process_frame
	check(view.is_open and (view.find_child("HuntPurse", true, false).get_child(0) as Label).text == "1,000 แต้ม", "opened on the map asked for, with its purse")
	(view.find_child("HuntChoice_helm", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	check((view.find_child("HuntChoice_helm", true, false) as Button).disabled, "the slot picked is marked")
	var n: int = Game.profile.inv.size()
	(view.find_child("HuntBuy_star", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.profile.inv.size() == n + 1 and String(Game.profile.inv[-1].slot) == "helm" and HuntPoints.points(&"sky_citadel") == 630, "แลก gives the picked slot")
	check((view.find_child("HuntPurse", true, false).get_child(0) as Label).text == "630 แต้ม", "and the page shows what is left")
	# A dear one is asked about first.
	view.open(&"heaven_realm")
	await get_tree().process_frame
	(view.find_child("HuntBuy_star500", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(HuntPoints.points(&"heaven_realm") == 9000 and not view.find_children("*", "ModalDialog", true, false).is_empty(), "a dear exchange asks before it takes")
	view.close_screen()
	check(not view.is_open and view.find_child("HuntOffer_star500", true, false) == null, "closed, it keeps nothing")
	view.queue_free()
	var menu := GameMenu.new()
	add_child(menu)
	menu.open_menu(HuntPointsView.TAB_ID)
	await get_tree().process_frame
	check(GameMenu.TABS.any(func(tab): return tab[0] == "points") and menu.find_child("HuntPointsPage", true, false) != null, "the game menu has the page")
	menu.close_menu()
	menu.queue_free()
	await get_tree().process_frame


# --- The offers -----------------------------------------------------------------------

func _offers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for zone in MapPlan.order():
		check(HuntPoints.OFFERS.has(zone), "%s has offers" % zone)
	for cls in ClassData.IDS:
		_hero(cls)
		for zone in MapPlan.order():
			for o in HuntPoints.offers(zone):
				var picks: Array = o.choices if not (o.choices as Array).is_empty() else [o]
				for p in picks:
					var choice := String(p.id) if not (o.choices as Array).is_empty() else ""
					var item := HuntPoints.make(zone, o.id, choice, cls, 100, rng)
					check(not item.is_empty() and Game._valid_item(item), "%s %s/%s/%s is a real item" % [cls, zone, o.id, choice])
					check(ItemData.is_stackable(item) or not Game.is_other_class(item), "%s %s/%s/%s is the hero's own class's" % [cls, zone, o.id, choice])
					check(int(p.cost) > 0 and ItemLook.icon(p.item) != null, "%s/%s/%s has a price and an icon" % [zone, o.id, choice])
				check(String(o.name) != "" and String(o.note) != "", "%s/%s has words" % [zone, o.id])
	_hero(&"warrior", 3)
	check(int(HuntPoints.make(&"meadow", "gear", "", &"warrior", 3, rng).level) == 3 and int(HuntPoints.make(&"meadow", "gear", "", &"warrior", 100, rng).level) == 6, "levelling gear is for the hero who earns it")


# --- The exchange ---------------------------------------------------------------------

func _exchange() -> void:
	_hero()
	var z := &"sky_citadel"
	check(not HuntPoints.exchange(z, "star", "helm").ok and HuntPoints.problem(z, "star", "helm") == "ขาดอีก 370 แต้ม", "no points, no piece, and the page says how many lack")
	Game.profile.hunt = {String(z): 1000}
	var n: int = Game.profile.inv.size()
	check(not HuntPoints.exchange(z, "star").ok and not HuntPoints.exchange(z, "star", "wings").ok and not HuntPoints.exchange(z, "nothing").ok and HuntPoints.points(z) == 1000, "no slot, a wrong slot or a wrong offer takes nothing")
	var r := HuntPoints.exchange(z, "star", "helm")
	check(bool(r.ok) and HuntPoints.points(z) == 630 and Game.profile.inv.size() == n + 1, "the piece is in the bag and paid for")
	check(String(r.item.slot) == "helm" and int(r.item.star_tier) == 150 and ItemData.gear_class(r.item) == "warrior", "it is the piece asked for")
	check(bool(HuntPoints.exchange(z, "star", "ring").ok) and HuntPoints.points(z) == 260, "again at once: no limit")
	# A full bag: nothing taken; a stack still joins its pile.
	Game.profile.hunt[String(z)] = 1000
	Game.profile.inv = [ItemData.potion("hp_xl", 2)]
	while Game.inventory_free() > 0:
		Game.profile.inv.append(ItemData.generate(1, &"warrior", Game.rng, 0, "helm"))
	r = HuntPoints.exchange(z, "star", "helm")
	check(not bool(r.ok) and String(r.text) == "กระเป๋าเต็ม" and HuntPoints.points(z) == 1000, "a full bag takes no points and says so")
	r = HuntPoints.exchange(z, "small")
	check(bool(r.ok) and int(Game.profile.inv[0].count) == 5 and int(r.item.count) == 3 and HuntPoints.points(z) == 950, "potions join their pile in a full bag")
	# Books: only the hero's own, unread.
	_hero(&"mage")
	Game.profile.hunt = {"swamp": 5000}
	var o: Dictionary = HuntPoints.offers(&"swamp")[0]
	check(not (o.choices as Array).is_empty(), "the swamp has books for a mage")
	var id := String(o.choices[0].id)
	r = HuntPoints.exchange(&"swamp", "book", id)
	check(bool(r.ok) and SkillBook.is_item(r.item) and String(r.item.id) == id, "the book picked")
	for c in o.choices:
		Game.profile.books[String(c.id)] = 1
	check(not HuntPoints.can(&"swamp", "book", id) and HuntPoints.problem(&"swamp", "book") == "อ่านตำราช่วงเลเวลนี้ครบแล้ว", "read books are not sold")
	# A dearer slot.
	Game.profile.hunt = {"heaven_realm": HuntPoints.cost_of(&"heaven_realm", "star500", "helm")}
	check(HuntPoints.can(&"heaven_realm", "star500", "helm") and not HuntPoints.can(&"heaven_realm", "star500", "wings"), "the wings have their own price")
	for zone in MapPlan.order():
		check(HuntPoints.line(zone) != "", "%s has a line" % zone)


# --- The save -------------------------------------------------------------------------

func _saves() -> void:
	_hero()
	Game.profile.hunt = {"meadow": 12, "underworld": 345}
	var raw: Dictionary = JSON.parse_string(JSON.stringify(Game.profile))
	check(Game._valid_profile(raw), "a save with points is valid")
	var back: Dictionary = Game._repair(raw)
	check(back.hunt == {"meadow": 12, "underworld": 345} and back.hunt.meadow is int, "points survive a save (floats from JSON become ints)")
	var old: Dictionary = JSON.parse_string(JSON.stringify(Game.profile))
	old.erase("hunt")
	check(Game._valid_profile(old) and not Game._repair(old).has("hunt"), "an old save loads")
	Game.profile = Game._repair(old)
	check(HuntPoints.points(&"meadow") == 0 and HuntPoints.add(&"meadow", "elite", float(MapPlan.OPEN_UNIX)) == 3 and HuntPoints.points(&"meadow") == 3, "and starts earning")
	for bad in [[1, 2], "lots", 7, null]:
		var p: Dictionary = JSON.parse_string(JSON.stringify(Game.profile))
		p["hunt"] = bad
		check(Game._valid_profile(p) and not Game._repair(p).has("hunt"), "a damaged record (%s) never refuses the save" % str(bad))
	var q: Dictionary = JSON.parse_string(JSON.stringify(Game.profile))
	q["hunt"] = {"meadow": -5, "desert": "x", "nowhere": 9, "snow": 1e18, "volcano": 7.9, "sky": NAN, "storm": {}}
	check(Game._valid_profile(q) and Game._repair(q).hunt == {"snow": HuntPoints.MAX_POINTS, "volcano": 7}, "bad purses are cleaned, good ones stay")
	# The code a player copies out, and a saved slot.
	Game.profile.hunt = {"desert": 77}
	var code := Game.export_code()
	var decoded: Variant = JSON.parse_string(Marshalls.base64_to_utf8(code))
	check(decoded is Dictionary and int(decoded.hunt.desert) == 77, "the backup code carries them")
	var slot := Game.slot
	check(Game.save() and Game.load_game(slot) and HuntPoints.points(&"desert") == 77, "so does a saved slot")


# --- The price rule -------------------------------------------------------------------
#
# What an average hunter's hour on a map brings: its kills at WorldGear's pace, as many of
# them elites as the camps hold, BOSS_PART of the times the boss stands up, EVENT_PART of
# the map's events. Points an hour over usable finds an hour (own class: OWN_CLASS_DROP;
# one chosen slot of them) = the points earned while one falls by luck. A price is about
# twice that: never under LOW, never over HIGH times.

const BOSS_PART := 0.5
const EVENT_PART := 0.5
const LOW := 1.5
const HIGH := 2.6


func _pace(zone: StringName) -> float:
	match zone:
		&"lotus_sanctum", &"drowned_abyss", &"heaven_realm": return WorldGear.KILLS_ENDGAME
		&"sky_dragon_isle": return WorldGear.KILLS_ISLE
		&"underworld": return WorldGear.KILLS_UNDERWORLD
	var m: Dictionary = MapPlan.MAPS[zone]
	return _curve(WorldGear.KILLS_STAR if MapPlan.by_stars(zone) else WorldGear.KILLS_LEVEL, 0.5 * (float(m.from) + float(m.to)))


func _curve(table: Array, x: float) -> float:
	for i in range(1, table.size()):
		if x <= float(table[i][0]):
			return remap(maxf(x, float(table[i - 1][0])), table[i - 1][0], table[i][0], table[i - 1][1], table[i][1])
	return float(table[table.size() - 1][1])


## {normal, elite, boss, event} an hour.
func _hour(zone: StringName, boss_part := BOSS_PART, event_part := EVENT_PART) -> Dictionary:
	var data := ZoneData.get_zone(zone)
	var all := 0.0
	var elites := 0.0
	for camp in data.camps:
		for id in camp.monsters:
			var share := float(camp.count) / float((camp.monsters as Array).size())
			all += share
			elites += share if bool(MonsterData.get_monster(id).get("elite", false)) else 0.0
	var kills := 60.0 * _pace(zone)
	return {"normal": kills * (1.0 - elites / all), "elite": kills * elites / all, "boss": 3600.0 / float(data.boss.respawn) * boss_part,
		"event": 3600.0 / float(MapPlan.EVENT_PERIOD) * event_part}


func _points(hour: Dictionary) -> float:
	var event := 0.0
	for kind in MapPlan.EVENT_KINDS:
		event += float(MapPlan.POINTS[kind]) / float(MapPlan.EVENT_KINDS.size())
	return hour.normal * MapPlan.POINTS.normal + hour.elite * MapPlan.POINTS.elite + hour.boss * MapPlan.POINTS.boss + hour.event * event


## Finds [normal, elite, boss] a kill of one usable piece of an offer, off the game's tables.
func _luck(zone: StringName, e: Dictionary, choice: String) -> Array:
	var own := ItemData.OWN_CLASS_DROP
	var data := ZoneData.get_zone(zone)
	var loot: Dictionary = data.get("loot", {})
	var feature := MapPlan.feature(zone)
	var twice: Array = feature.get("what", [])
	var out := [0.0, 0.0, 0.0]
	match String(e.what):
		"wing":
			var wing := float(loot.get("wing", 0.0)) + float(feature.chance)
			out = [wing * own, wing * own, (float(loot.get("boss_wing", Zone.WING_DROP_RATE)) + float(feature.chance)) * own]
		"star":
			out = [Zone.STAR_GEAR_NORMAL, Zone.STAR_GEAR_ELITE, 3.0].map(func(c): return c * own / float(ItemData.SLOTS.size()))
		"divine":
			var k := 2.0 if twice.has("divine") else 1.0
			out = [DivineGearData.DROP_NORMAL, DivineGearData.DROP_ELITE, DivineGearData.DROP_BOSS].map(func(c): return c * k * own / float(DivineGearData.SLOTS.size()))
		"dragon_weapon":
			out = [SkyIsleLoot.WEAPON_DROP * own, SkyIsleLoot.WEAPON_DROP * own, (SkyIsleLoot.WEAPON_DROP + SkyIsleLoot.BOSS_WEAPON_BONUS) * own]
		"dragon_wings":
			out = [SkyIsleLoot.WING_DROP * own, SkyIsleLoot.WING_DROP * own, (SkyIsleLoot.WING_DROP + SkyIsleLoot.BOSS_WING_BONUS) * own]
		"star350":
			out = [Star350Gear.DROP_NORMAL, Star350Gear.DROP_ELITE, Star350Gear.DROP_BOSS].map(func(c): return c * own / float(Star350Gear.SLOTS.size()))
		"star500":
			var weight := 0.0
			for slot in Star500Gear.SLOT_WEIGHT:
				weight += float(Star500Gear.SLOT_WEIGHT[slot])
			var slot_share := float(Star500Gear.SLOT_WEIGHT[choice]) / weight
			var boss_own := Star500Gear.BOSS_OWN_CLASS + (1.0 - Star500Gear.BOSS_OWN_CLASS) * own
			if zone == UnderworldData.ID:
				out = [UnderworldData.STAR500_DROP * own, UnderworldData.STAR500_DROP * own, UnderworldData.STAR500_BOSS * boss_own]
			else:
				out = [Star500Gear.PIECE_CHANCE * own, Star500Gear.PIECE_CHANCE * HeavenRealmData.ELITE_TRIES * own, Star500Gear.BOSS_PIECE_CHANCE * boss_own]
			out = out.map(func(c): return c * slot_share)
		"chatur":
			var c: float = {"ring": ChaturGear.RING_CHANCE, "amulet": ChaturGear.AMULET_CHANCE}[choice] * own
			out = [c, c, c]
		"jewel", "potion":
			out = _stack_luck(zone, String(e.item), data, twice)
	return out


func _stack_luck(zone: StringName, id: String, data: Dictionary, twice: Array) -> Array:
	match id:
		"lotus_scale":
			if zone == HeavenRealmData.ID:
				return [HeavenRealmData.SCALE_NORMAL, HeavenRealmData.SCALE_ELITE, float(HeavenRealmData.SCALE_BOSS)]
			var k := 2.0 if twice.has("scale") else 1.0
			return [EndgameFields.SCALE_NORMAL * k, EndgameFields.SCALE_ELITE * k, EndgameFields.SCALE_BOSS * k]
		"set_core":
			var c := float(data.set_core_drop) * (2.0 if twice.has("core") else 1.0)
			return [c, c + HeavenRealmData.SET_CORE_ELITE, c + HeavenRealmData.SET_CORE_BOSS] if zone == HeavenRealmData.ID else [c, c, c]
		"sky_dragon_egg":
			return [SkyIsleLoot.EGG_DROP, SkyIsleLoot.EGG_DROP, SkyIsleLoot.EGG_DROP + SkyIsleLoot.BOSS_EGG_BONUS]
		"dragon_fragment":
			return [SkyIsleLoot.FRAGMENT_DROP, SkyIsleLoot.FRAGMENT_DROP, SkyIsleLoot.FRAGMENT_DROP + SkyIsleLoot.BOSS_FRAGMENTS]
		"chatur_core":
			return [ChaturGear.CORE_CHANCE, ChaturGear.CORE_CHANCE, ChaturGear.CORE_CHANCE + UnderworldData.BOSS_CORES]
		"dark_steed_horn":
			return [MountData.DROP, MountData.DROP, MountData.DROP]
		"purple", "pink", "chaos":
			if zone == UnderworldData.ID:
				var n := float(UnderworldData.DIAMOND_DROP[id]) * 0.5 * float(UnderworldData.DIAMOND_STACK[0] + UnderworldData.DIAMOND_STACK[1])
				return [n, n, float(UnderworldData.BOSS_DIAMONDS[id])]
			var c := float(data.get("jewel_drop", ItemData.JEWEL_DROP)[id]) * (2.0 if twice.has("jewel") else 1.0)
			return [c, c, c]
		"hp_god":
			if zone == HeavenRealmData.ID:
				return [HeavenRealmData.POTION_NORMAL, HeavenRealmData.POTION_ELITE, float(HeavenRealmData.POTION_BOSS)]
			return [EndgameFields.POTION_NORMAL, EndgameFields.POTION_ELITE, float(EndgameFields.POTION_BOSS)]
	# A levelling or star field's healing potion.
	if StarProgression.is_region(zone):
		return [0.35 * 0.55, 0.35 * 0.55, 3.0 * 0.55]
	var chance := float(data.get("loot", {}).get("potion", Zone.DROP_RATE_POTION)) * 0.6 * (0.7 if id == "hp_xl" else 1.0)
	return [chance, chance, 3.0]


func _per_find(zone: StringName, e: Dictionary, choice: String, hour: Dictionary) -> float:
	var luck := _luck(zone, e, choice)
	var finds := (float(hour.normal) * float(luck[0]) + float(hour.elite) * float(luck[1]) + float(hour.boss) * float(luck[2])) / float(e.get("n", 1))
	return _points(hour) / finds if finds > 0.0 else INF


func _prices() -> void:
	for zone in MapPlan.order():
		var hour := _hour(zone)
		print("%s: %.0f kills, %.0f points an hour" % [zone, hour.normal + hour.elite + hour.boss, _points(hour)])
		for e in HuntPoints.OFFERS[zone]:
			if String(e.what) in ["gear", "book"]:
				continue
			var slots := HuntPoints.choices_of(zone, e, &"warrior")
			for choice in (["helm", "wings"] if e.has("slot_cost") else ([slots[0]] if not slots.is_empty() else [""])):
				var fair := _per_find(zone, e, choice, hour)
				var cost := HuntPoints.cost_of(zone, e.id, choice)
				var hard := _per_find(zone, e, choice, _hour(zone, 0.0, 0.0))
				print("  %-10s %-6s %6d points, one falls in %7.0f (x%.2f; without the boss %.0f), %.1f hours" % [e.id, choice, cost, fair, cost / fair, hard, cost / _points(hour)])
				check(cost >= LOW * fair, "%s/%s/%s: %d is no less than %.1f x %.0f" % [zone, e.id, choice, cost, LOW, fair])
				# The Chatur core is held to the hunter who never fells the boss.
				if String(e.get("item", "")) == ChaturGear.CORE:
					check(cost >= LOW * hard, "the Chatur core is no short cut without the boss either")
				else:
					check(cost <= HIGH * fair, "%s/%s/%s: %d is no more than %.1f x %.0f" % [zone, e.id, choice, cost, HIGH, fair])


# --- The levelling maps ---------------------------------------------------------------

## The points a hero earns on a map from its first level to its last, hunting monsters of
## its own level (no quests, no candy).
func _passing(zone: StringName) -> float:
	var m: Dictionary = MapPlan.MAPS[zone]
	var data := ZoneData.get_zone(zone)
	var kills := 0.0
	for level in range(int(m.from), int(m.to) + 1):
		var exp_sum := 0.0
		var n := 0
		for camp in data.camps:
			for id in camp.monsters:
				exp_sum += float(MonsterData.stats_for(id, clampi(level, int(camp.levels[0]), int(camp.levels[1]))).exp)
				n += 1
		kills += float(HeroStats.exp_to_next(level)) / (exp_sum / float(n))
	var hour := _hour(zone)
	return kills * _points(hour) / (float(hour.normal) + float(hour.elite) + float(hour.boss))


func _levelling_prices() -> void:
	for zone in MapPlan.order():
		for e in HuntPoints.OFFERS[zone]:
			if not String(e.what) in ["gear", "book"]:
				continue
			var times := _passing(zone) / float(e.cost)
			print("%s/%s: %d points, %.0f earned levelling through: %.2f exchanges" % [zone, e.id, e.cost, _passing(zone), times])
			check(times >= 1.2 and times <= 2.2, "%s/%s: about one exchange, maybe two, on the way (%.2f)" % [zone, e.id, times])


## Underworld by points alone: the cores of every forged piece at the forge's chance, the
## ring, the amulet and the ★500 pieces the forge takes.
func _chatur_hours() -> void:
	var z := UnderworldData.ID
	var cores := 0.0
	var pieces := 0
	for slot in ChaturGear.FORGE_CORES:
		cores += float(ChaturGear.FORGE_CORES[slot]) / ChaturGear.FORGE_CHANCE
		pieces += HuntPoints.cost_of(z, "star500", slot)
	var cost := cores * HuntPoints.cost_of(z, "core") + 2.0 * HuntPoints.cost_of(z, "jewelry", "ring")
	var per_hour := _points(_hour(z))
	var hard := _points(_hour(z, 0.0, 0.0))
	var lucky := cores / (float(_hour(z).normal) * ChaturGear.CORE_CHANCE + float(_hour(z).boss) * (ChaturGear.CORE_CHANCE + UnderworldData.BOSS_CORES))
	print("full Chatur set by points alone: %.0f cores, %.0f points = %.0f hours (%.0f without the boss), + %d for the 500-star pieces = %.0f hours; the cores by luck %.0f hours" % [
		cores, cost, cost / per_hour, cost / hard, pieces, (cost + pieces) / per_hour, lucky])
	check(cost / per_hour >= 100.0, "points are no cheap road to the Chatur set")
