extends Node3D
var checks := 0
var failures := 0

class RecordingZone:
	extends Zone
	var items: Array[Dictionary] = []
	func _spawn_loot(item: Dictionary, _gold: int, _from: Vector3) -> void:
		if item.get("kind", "") == "equip": items.append(item)

class QuietMob:
	extends Mob
	func _ready() -> void: pass

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok: failures += 1; printerr("FAIL ", note)

## The stat a slot is worn for: attack (or magic attack) on a weapon and a ring,
## HP on an amulet, defence on armour, helm and boots.
func _power(item: Dictionary) -> float:
	var stats: Dictionary = item.get("stats", {})
	if String(item.get("slot", "")) in ["weapon", "ring"]:
		return float(stats.get("atk", 0)) + float(stats.get("matk", 0))
	if String(item.get("slot", "")) == "amulet":
		return float(stats.get("hp", 0))
	return float(stats.get("def", 0))

func profile(cls: StringName) -> void:
	Game.new_profile(cls, "Divine collection QA")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile.paragon = {"level":200,"exp":0,"points":200,"spent":0,"alloc":{}}
	Game.profile.inv = []
	Game.profile.equip = {}
	# Its level's stat points spent the way a player would, the divine set's needs first
	# (StatBuild.need; the weapon at the +7 it gets below).
	var gear := {}
	for slot in DivineGearData.SLOTS:
		gear[slot] = DivineGearData.item(cls, slot, RandomNumberGenerator.new())
	gear.weapon["plus"] = 7
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(int(Game.profile.level), int(Game.paragon().level)), cls, 4, gear, "บุก")

func _ready() -> void:
	Game.set_process(false)
	# (The plain rates: the New Year festival's drop x3 is world_events_test's.)
	WorldEvents.festival_enabled = false
	ZoneData.ensure()
	check(ZoneData.access_reason(DivineRegionData.ID, 100, 199) != "", "199 stars cannot enter")
	check(ZoneData.access_reason(DivineRegionData.ID, 99, 200) != "", "level 99 cannot enter")
	check(ZoneData.access_reason(DivineRegionData.ID, 100, 200) == "", "200 stars enter")
	var route := WarpScreen.destinations()
	check(route.find(DivineRegionData.ID) == route.find(&"eclipse_realm") + 1 and route.slice(-4) == [DrownedAbyssData.ID, SkyIsleData.ID, HeavenRealmData.ID, UnderworldData.ID], "warp chain: post-story sanctuary, the 200-300 star field, the ★300 isle, the ★300 realm, the ★400 palace")
	check(StarProgression.REGIONS.size() == 4, "four milestone regions retained")
	var new_zone := ZoneData.get_zone(DivineRegionData.ID)
	check(new_zone.camps.size() == 5 and new_zone.boss.monster == &"lotus_seraph", "five farm camps and boss definitions")
	for camp in new_zone.camps:
		check(int(camp.count) == 10, "ten monsters per farm camp")
	for id in DivineRegionData.MONSTERS:
		var data := MonsterData.get_monster(id)
		check(data.name == DivineRegionData.MONSTERS[id].name, "monster dispatch " + String(id))
		check(ResourceLoader.exists("res://assets/models/monsters/%s.glb" % data.model) or ResourceLoader.exists("res://assets/models/monsters/%s.gltf" % data.model), "monster model " + String(id))
		check(is_equal_approx(float(data.hp), float(DivineRegionData.MONSTERS[id].hp) * 10.0), "ten times health " + String(id))
		var stats := MonsterData.stats_for(id, 160)
		check(stats.hp > 0 and stats.atk > 0 and stats.def > 0, "valid battle stats")
	var rng := RandomNumberGenerator.new()
	rng.seed = 93617
	var looks := {}
	for cls in ClassData.IDS:
		profile(cls)
		for slot in DivineGearData.SLOTS:
			var item := DivineGearData.item(cls, slot, rng)
			check(Game._valid_item(item), "valid uploaded collection item")
			check(item.level == 300 and item.star_tier == 200 and item.rarity == 4, "correct gate and mythic grade")
			check(item["class"] == String(cls), "own class equipment")
			check(ItemLook.look_of(item).begins_with("divine_"), "uploaded visual dispatch")
			check(ItemLook.icon(item) != null, "unique model icon")
			looks[ItemLook.look_of(item)] = true
			check(ItemData.set_label(item.set) == DivineGearData.set_label(String(cls)), "named set detail")
			check(Game.equip_problem(item).is_empty(), "200-star item equippable")
			Game.paragon().level = 199
			check(not Game.equip_problem(item).is_empty(), "199-star gear locked")
			Game.paragon().level = 200
			Game.profile["class"] = String(ClassData.IDS[(ClassData.IDS.find(cls) + 1) % 6])
			check(not Game.equip_problem(item).is_empty(), "other class blocked")
			Game.profile["class"] = String(cls)
			Game.profile.inv.append(item)
			check(Game.equip_from_bag(0), "equip actual bag item")
			if slot == "weapon":
				check(item.stats.has("matk" if SetGearData.caster(String(cls)) else "atk"), "class damage stat")
			var damaged := item.duplicate(true)
			damaged.level = 200
			check(not Game._valid_item(damaged), "import cannot bypass collection gate")
		check(StarProgression.has_full_set(Game.profile, String(cls)), "four uploaded pieces activate class bonus")
		# Three divine pieces and three ★200 Eclipse pieces: two sets of three, neither at four
		# (SetBonus counts each set id on its own).
		var uploaded := {}
		for swap in ["boots", "ring", "amulet"]:
			uploaded[swap] = Game.profile.equip[swap]
			Game.profile.equip[swap] = StarProgression.item(cls, 200, swap, rng)
		check(not StarProgression.has_full_set(Game.profile, String(cls)), "mixing crafted set does not complete new collection")
		for swap in uploaded:
			Game.profile.equip[swap] = uploaded[swap]
		Game.profile.equip.weapon.plus = 7
		Game.profile.inv.append(ItemData.wings(rng, String(cls), 3))
		Game.profile.inv.append(StarWingData.item(String(cls), rng, 3))
		Game.profile.storage.append(DivineGearData.item(cls, "armor", rng))
		Game.profile.zone = String(DivineRegionData.ID)
		var before := Game.profile.duplicate(true)
		check(Game.save_code_roundtrip(), "save transfer validates class collection")
		var repaired := Game._repair(JSON.parse_string(JSON.stringify(before)))
		check(repaired.equip.weapon.collection == DivineGearData.COLLECTION and repaired.equip.weapon.plus == 7, "reload retains collection and investment")
		check(repaired.storage[-1].collection == DivineGearData.COLLECTION and repaired.zone == String(DivineRegionData.ID), "storage and destination survive reload")
		check(int(repaired.inv[0].level) == 100 and int(repaired.inv[1].level) == 200, "both wing generations survive")
		var zone := RecordingZone.new()
		zone.zone_id = DivineRegionData.ID
		zone.data = new_zone
		zone.rng.seed = 93617
		add_child(zone)
		zone.set_process(false)
		var mob := QuietMob.new()
		mob.stats = {"gold":1}
		mob.template = {}
		mob.is_boss = true
		zone.add_child(mob)
		mob.set_physics_process(false)
		# Divine pieces are rare; the sanctuary's 200-star jewellery is not.
		var divine := func() -> Array:
			return zone.items.filter(func(it): return it is Dictionary and it.get("collection", "") == DivineGearData.COLLECTION)
		var jewels := func() -> Array:
			return zone.items.filter(func(it): return it is Dictionary and int(it.get("star_tier", 0)) == 200 and not it.has("collection") and it.get("slot", "") in ["ring", "amulet"])
		zone.items.clear()
		for i in 400: zone._drop_loot(mob)
		var boss_divine: int = divine.call().size()
		check(boss_divine > 80 and boss_divine < 160, "boss gives a divine piece about 30%% of the time (%d/400)" % boss_divine)
		check(jewels.call().size() == 400, "every boss gives a 200-star ring or amulet")
		# Drops come for every class (ItemData.drop_class): ~30% the hero's own.
		var own_divine := 0
		for item in divine.call():
			check(ClassData.IDS.has(StringName(item["class"])) and item["class"] == item.star_class, "a divine piece is one class's set piece")
			if item["class"] == String(cls):
				own_divine += 1
		check(own_divine > 0 and own_divine < boss_divine, "divine pieces of the hero's and other classes (%d/%d own)" % [own_divine, boss_divine])
		mob.is_boss = false
		# The sanctuary is the map for divine pieces: they roll twice from the map plan's opening (MapLoot).
		var twice := 2 if MapLoot.doubled(DivineRegionData.ID, "divine", WorldPresence.clock()) else 1
		zone.items.clear()
		for i in 4000: zone._drop_loot(mob)
		var normal_divine: int = divine.call().size()
		check(normal_divine >= 5 * twice and normal_divine < 45 * twice, "ordinary divine drops are rare (%d/4000)" % normal_divine)
		check(jewels.call().size() > 300 and jewels.call().size() < 520, "ordinary jewellery ~10%% (%d/4000)" % jewels.call().size())
		mob.template.elite = true
		zone.items.clear()
		for i in 2000: zone._drop_loot(mob)
		var elite_divine: int = divine.call().size()
		check(elite_divine > 50 * twice and elite_divine < 115 * twice, "elite divine drops ~%d%%%% (%d/2000)" % [4 * twice, elite_divine])
		zone.free()
	check(looks.size() == DivineGearData.SLOTS.size() * ClassData.IDS.size(), "six unique equipment looks per class")
	# The divine set is the strongest gear: its lowest roll beats the best roll
	# of any other piece (mythic Lv.300, 200-star set) in the same slot.
	for cls in ClassData.IDS:
		for slot in DivineGearData.SLOTS:
			var best := 0.0
			for i in 60:
				for other in [ItemData.generate(300, cls, rng, 4, slot), StarProgression.item(cls, 200, slot, rng)]:
					best = maxf(best, _power(other))
			var weakest := INF
			for i in 30:
				weakest = minf(weakest, _power(DivineGearData.item(cls, slot, rng)))
			check(weakest > best, "divine %s %s is the strongest (%.0f > %.0f)" % [cls, slot, weakest, best])
	# Generated (rolled) gear stops at 200 stars: no 201-star rolled gear or requirement exists
	# (the hero's stars go on to ★500, Game.PARAGON_MAX; only the fixed sets such as
	# SetGearData / Star500Gear sit above, with their own level).
	check(Game.PARAGON_MAX == 500 and ItemData.MAX_GEAR_STAR == 200 and ItemData.MAX_GEAR_LEVEL == 300, "200 stars is the gear ceiling, 500 the star cap")
	check(int(ItemData.generate(999, &"warrior", rng, 4, "weapon").level) == 300, "gear level clamps at 300 (200 stars)")
	check(int(DivineGearData.item(&"mage", "armor", rng).star_tier) == 200 and StarProgression.TIERS.max() == 200, "no star tier above 200")
	check(DivineGearData.item(&"mage", "wings", rng).is_empty(), "no unrequested 200-star wings")
	Game.has_profile = false
	print("DIVINE REGION: ", checks, " checks, ", failures, " failures")
	get_tree().quit(failures)
