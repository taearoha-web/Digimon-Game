extends Node3D
## The blacksmith's tier upgrade (Game.upgrade_gear, GearUpgrade): the hero's own-class star
## piece (weapon, armour, helm, boots, ring, amulet) in the bag or worn goes one step up the
## ladder of its slot, ★50 → ★100 → ★150 → ★200 → the class's divine piece (ชุดประจำอาชีพ),
## for 4 / 6 / 8 / 10 purple, pink and chaos jewels a try (spent on every try), at 20% from
## +0 rising evenly to a sure success at +15 (a ring / amulet, never raised, always 20%). A
## failed try keeps the piece as it was; a success keeps its uid, lock and where it is (a
## worn piece stays worn) but starts the new piece at +0 (so a +15 piece cannot chain up the
## ladder at 100%: its next try is 20% again), keeps a red (mythic) piece red on the star steps, and passes the
## save check. The divine set now has a ring and an amulet (DivineGearData.SLOTS), 10% over
## the best Eclipse ring / amulet in every stat, in its set id and its drops, and they can go
## into the 250★ set's ring / amulet instead of the Lotus Scales. Wrong class, an already
## divine piece, wings, the storage, a worn piece before its stars and too few jewels are
## refused; the worn piece needs the confirmation. Also the forge UI (the selected piece and
## the อัปเกรดชุดขั้นถัดไป section of the ผสมชุดเซต page) and the world players' forge doing
## the same (WorldGear).
##   godot --headless --path . res://tests/integration/divine_upgrade_test.tscn
var checks := 0
var failures := 0
var _rng := RandomNumberGenerator.new()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func settle(frames := 3) -> void:
	for i in frames:
		await get_tree().process_frame


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	_rng.seed = 2026
	_chance()
	_rules()
	_steps()
	_fail_and_success()
	_worn_and_lock()
	_refused()
	_jewellery()
	_set_ring()
	_texts()
	await _forge_ui()
	_world_players()
	print("DIVINE UPGRADE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _hero(cls: StringName, stars := 200) -> void:
	Game.new_profile(cls, "Divine QA", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = stars
	Game.profile["inv"] = []
	Game.profile["storage"] = []
	Game.storage().clear()
	_clear_jewels()


func _clear_jewels() -> void:
	for id in ["purple", "pink", "chaos", "lotus_scale", "set_core"]:
		var have := Game.jewel_count(id)
		if have > 0:
			Game._spend_jewels(id, have)


## Jewels for [param times] tries of the step from [param from].
func _give(times: int, from := 200) -> void:
	var cost: Dictionary = GearUpgrade.step_from(from).cost
	for id in cost:
		Game.add_item(ItemData.jewel(id, int(cost[id]) * times))


func _jewels() -> Array:
	return [Game.jewel_count("purple"), Game.jewel_count("pink"), Game.jewel_count("chaos")]


func _star(cls: StringName, slot: String, plus := 0, stars := 200, grade := StarProgression.GEAR_RARITY) -> Dictionary:
	var piece := StarProgression.item(cls, stars, slot, _rng, grade)
	piece["plus"] = plus
	return piece


func _chance() -> void:
	var costs := []
	for s in GearUpgrade.STEPS:
		costs.append([int(s[0]), int(s[1]), s[2]])
	check(costs == [[50, 100, {"purple": 4, "pink": 4, "chaos": 4}], [100, 150, {"purple": 6, "pink": 6, "chaos": 6}], [150, 200, {"purple": 8, "pink": 8, "chaos": 8}], [200, GearUpgrade.DIVINE, {"purple": 10, "pink": 10, "chaos": 10}]], "the ladder and its costs: 4 / 6 / 8 / 10 of each jewel (%s)" % str(costs))
	check(GearUpgrade.step_from(250).is_empty() and GearUpgrade.step_from(0).is_empty(), "no step from ★250 or a non-star piece")
	check(is_equal_approx(GearUpgrade.chance(0), 0.2), "20%% at +0 (%f)" % GearUpgrade.chance(0))
	check(is_equal_approx(GearUpgrade.chance(7), 0.2 + 7.0 * 0.8 / 15.0), "%.4f at +7 (0.2 + 7 x 0.8/15)" % GearUpgrade.chance(7))
	check(GearUpgrade.chance(15) >= 1.0 and GearUpgrade.chance(15) <= 1.0, "100%% at +15 (%f)" % GearUpgrade.chance(15))
	check(is_equal_approx(GearUpgrade.chance(20), 1.0), "100%% above +15 (+20: %f)" % GearUpgrade.chance(20))
	var rising := true
	for p in range(1, 16):
		rising = rising and GearUpgrade.chance(p) > GearUpgrade.chance(p - 1)
	check(rising, "the chance rises with every + up to +15")
	check(GearUpgrade.hits(1.0, 1.0) and GearUpgrade.hits(0.2, 0.19) and not GearUpgrade.hits(0.2, 0.2), "a sure chance never misses, a roll under the chance hits")


## Which pieces may be upgraded (GearUpgrade.piece_problem).
func _rules() -> void:
	for stars in StarProgression.TIERS:
		for slot in GearUpgrade.SLOTS:
			check(GearUpgrade.can_upgrade(_star(&"mage", slot, 0, stars), "mage"), "a mage's ★%d %s can be upgraded" % [stars, slot])
	check(GearUpgrade.SLOTS == DivineGearData.SLOTS, "the ladder's slots are the divine set's six")
	check(not GearUpgrade.can_upgrade(_star(&"archer", "weapon"), "mage"), "another class's star piece cannot")
	check(not GearUpgrade.can_upgrade(_star(&"mage", "weapon", 0, 100), "archer"), "nor for another class's hero")
	check(not GearUpgrade.can_upgrade(DivineGearData.item(&"mage", "weapon", _rng), "mage"), "a divine piece cannot (the top of the ladder)")
	check(not GearUpgrade.can_upgrade(StarWingData.item("mage", _rng), "mage"), "the 100★ wings cannot")
	check(not GearUpgrade.can_upgrade(ItemData.generate(300, &"mage", _rng, 4, "weapon"), "mage"), "a plain Lv.300 piece cannot")
	check(GearUpgrade.can_upgrade(SetGearData.item("mage", "weapon"), "mage"), "a 250★ set piece can (to the ★350 set)")
	check(not GearUpgrade.can_upgrade(SetGearData.item("mage", "weapon"), "archer"), "but not for another class's hero")
	check(not GearUpgrade.can_upgrade(Star500Gear.item("mage", "weapon"), "mage"), "a ★500 piece cannot (the top of the ladder)")
	check(GearUpgrade.can_upgrade(_star(&"mage", "helm", 0, 200, StarProgression.MYTHIC_RARITY), "mage"), "a red (mythic) Eclipse piece can")


## Every step of the ladder, legendary and mythic: the next tier's piece of the same slot,
## the grade and uid kept, the + back to +0, the step's cost spent.
func _steps() -> void:
	for grade in [StarProgression.GEAR_RARITY, StarProgression.MYTHIC_RARITY]:
		for s in GearUpgrade.STEPS:
			var from := int(s[0])
			var to := int(s[1])
			_hero(&"warrior", 200)
			var slot: String = ["weapon", "armor", "boots", "ring"][GearUpgrade.STEPS.find(s)]
			var piece := _star(&"warrior", slot, 5 if EnhanceFx.can_enhance({"kind": "equip", "slot": slot}) else 0, from, grade)
			var plus := int(piece.plus)
			var uid := String(piece.uid)
			Game.profile.inv.append(piece)
			_give(1, from)
			var cost := int((s[2] as Dictionary).purple)
			check(_jewels() == [cost, cost, cost], "jewels for one ★%d try" % from)
			var result := Game.upgrade_gear(piece, 0.0)
			var what := "%s ★%d %s" % ["red" if grade == 4 else "purple", from, slot]
			check(result == "ok" and _jewels() == [0, 0, 0], "%s: one try spends %d of each (%s, %s)" % [what, cost, result, str(_jewels())])
			check(String(piece.slot) == slot and String(piece.uid) == uid and int(piece.plus) == 0 and is_same(Game.profile.inv[0], piece), "%s: same slot and uid, +%d → +0, where it was" % [what, plus])
			if to == GearUpgrade.DIVINE:
				check(DivineGearData.is_item(piece) and String(piece.name) == DivineGearData.item_name("warrior", slot) and int(piece.rarity) == 4, "%s → the divine %s (%s)" % [what, slot, piece.name])
			else:
				check(not DivineGearData.is_item(piece) and int(piece.star_tier) == to and int(piece.level) == 100 + to and String(piece.star_class) == "warrior", "%s → ★%d (%d)" % [what, to, int(piece.star_tier)])
				check(String(piece.name) == StarGearData.item_name(slot, "warrior", to) and String(piece.star_set) == StarGearData.set_id("warrior", to), "%s: the ★%d name and set (%s)" % [what, to, piece.name])
				check(int(piece.rarity) == grade, "%s: the grade is kept (%d)" % [what, int(piece.rarity)])
				# Its stats are that tier's, in its own grade's roll band.
				var lo := StarProgression.tier_stats(slot, to, StarProgression.MYTHIC_ROLL_MIN if grade == 4 else StarProgression.ROLL_MIN)
				var hi := StarProgression.tier_stats(slot, to, StarProgression.MYTHIC_ROLL_MAX if grade == 4 else StarProgression.ROLL_MAX)
				var inside := true
				for key in lo:
					inside = inside and float(piece.stats.get(key, 0)) >= float(lo[key]) - 0.0011 and float(piece.stats.get(key, 0)) <= float(hi[key]) + 0.0011
				check(inside, "%s: ★%d stats in the grade's band (%s)" % [what, to, str(piece.stats)])
			check(Game._valid_item(piece) and Game._valid_item(JSON.parse_string(JSON.stringify(piece))), "%s: the save check accepts it (and after JSON)" % what)
			check(Game.profile_problems(Game.profile).is_empty(), "%s: the profile passes" % what)
	# A +15 piece cannot chain: its sure try gives the next tier at +0, whose try is 20%.
	_hero(&"bard", 200)
	var climb := _star(&"bard", "helm", 15, 50)
	Game.profile.inv.append(climb)
	_give(1, 50)
	_give(1, 100)
	check(Game.upgrade_gear(climb, 0.9999) == "ok" and int(climb.star_tier) == 100 and int(climb.plus) == 0, "+15 never misses, and the ★100 helm it gives is +0 (+%d)" % int(climb.plus))
	check(is_equal_approx(GearUpgrade.chance(int(climb.plus)), GearUpgrade.BASE), "its next try is back at 20%% (%s)" % str(GearUpgrade.chance(int(climb.plus))))
	check(Game.upgrade_gear(climb, 0.9999) == "fail" and int(climb.star_tier) == 100 and int(climb.plus) == 0 and _jewels() == [0, 0, 0], "so the same roll that was sure at +15 now misses: no chain to the top")
	# Enhanced again to +15 (by hand here) every rung is sure again: ★100 to divine.
	for from in [100, 150, 200]:
		_give(1, from)
	var path: Array = []
	for k in 3:
		climb["plus"] = 15
		check(Game.upgrade_gear(climb, 0.9999) == "ok" and int(climb.plus) == 0, "re-enhanced to +15 it never misses, and comes out +0 (step %d)" % k)
		path.append("divine" if DivineGearData.is_item(climb) else str(int(climb.star_tier)))
	check(path == ["150", "200", "divine"] and _jewels() == [0, 0, 0], "a re-enhanced helm climbs ★100 → 150 → 200 → divine for 6+8+10 of each (%s)" % str(path))
	check(Game.upgrade_gear(climb, 0.0).begins_with("ชิ้นนี้เป็นชุดประจำอาชีพอยู่แล้ว"), "and stops there")


func _fail_and_success() -> void:
	_hero(&"warrior")
	var piece := _star(&"warrior", "weapon", 7)
	Game.profile.inv.append(piece)
	_give(2)
	var before := piece.duplicate(true)
	check(Game.gear_upgrade_choices().size() == 1 and is_same(Game.gear_upgrade_choices()[0].item, piece) and Game.gear_upgrade_choices()[0].where == "bag", "the bag piece is a choice")
	check(Game.gear_upgrade_problem(piece) == "", "it can be tried (%s)" % Game.gear_upgrade_problem(piece))
	var result := Game.upgrade_gear(piece, 0.99)
	check(result == "fail", "a roll of 0.99 at +7 fails (%s)" % result)
	check(_jewels() == [10, 10, 10], "the failed try spent 10 of each jewel (%s)" % str(_jewels()))
	check(piece == before and is_same(Game.profile.inv[0], piece), "a failed try leaves the piece exactly as it was, in the bag")
	result = Game.upgrade_gear(piece, 0.0)
	check(result == "ok", "a roll of 0 succeeds (%s)" % result)
	check(_jewels() == [0, 0, 0], "the successful try spent 10 of each jewel too (%s)" % str(_jewels()))
	check(DivineGearData.is_item(piece) and String(piece.slot) == "weapon" and String(piece.star_class) == "warrior" and String(piece["class"]) == "warrior", "it is the warrior's divine weapon now")
	check(String(piece.name) == DivineGearData.item_name("warrior", "weapon") and String(piece.set) == DivineGearData.set_id("warrior"), "with its divine name and set (%s)" % piece.name)
	check(int(piece.plus) == 0 and String(piece.uid) == String(before.uid), "it keeps its uid, its +7 back to +0 (+%d)" % int(piece.plus))
	check(int(piece.level) == 300 and int(piece.rarity) == 4 and int(piece.star_tier) == 200, "Lv.300, mythic, 200★ like any divine piece")
	check(not piece.has(ItemData.LOCK_KEY), "an unlocked piece stays unlocked")
	var fresh := DivineGearData.item(&"warrior", "weapon", _rng)
	check(int(piece.price) == int(fresh.price), "its price is a +0 divine piece's (%d == %d)" % [int(piece.price), int(fresh.price)])
	check(Game.gear_upgrade_choices().is_empty(), "it is no longer a choice")
	# A failed star step keeps the piece too.
	var low := _star(&"warrior", "armor", 2, 100)
	Game.profile.inv.append(low)
	_give(1, 100)
	var kept := low.duplicate(true)
	check(Game.upgrade_gear(low, 0.99) == "fail" and low == kept and _jewels() == [0, 0, 0], "a failed ★100 try spends 6 of each and keeps the piece")


func _worn_and_lock() -> void:
	_hero(&"priest")
	var armor := _star(&"priest", "armor", 3)
	Game.profile.equip["armor"] = armor
	_give(3)
	var choices := Game.gear_upgrade_choices("armor")
	check(choices.size() == 1 and choices[0].where == "equip", "the worn armour is a choice (worn)")
	var result := Game.upgrade_gear(armor, 0.0)
	check(result == Game.GEAR_UP_WORN_CONFIRM and _jewels() == [30, 30, 30], "the worn piece needs the confirmation first; nothing spent (%s)" % result)
	check(Game.upgrade_gear(armor, 0.99, true) == "fail" and is_same(Game.profile.equip["armor"], armor) and not DivineGearData.is_item(armor), "a failed try on the worn piece keeps it worn as it was")
	check(Game.upgrade_gear(armor, 0.0, true) == "ok", "the confirmed worn piece upgrades")
	check(is_same(Game.profile.equip["armor"], armor) and DivineGearData.is_item(armor) and int(armor.plus) == 0 and String(armor.slot) == "armor", "the worn armour stays worn, now divine at +0 (was +3)")
	check(_jewels() == [10, 10, 10], "two tries spent 20 of each (%s)" % str(_jewels()))
	check(Game.profile_problems(Game.profile).is_empty(), "the profile with the worn divine armour passes the save check")
	var helm := _star(&"priest", "helm", 12)
	ItemData.set_locked(helm, true)
	Game.profile.inv.append(helm)
	check(Game.upgrade_gear(helm, 0.0) == "ok" and DivineGearData.is_item(helm) and ItemData.is_locked(helm) and int(helm.plus) == 0, "a locked +12 piece upgrades, stays locked, at +0")
	check(Game._valid_item(helm), "the locked divine helm passes the save check")
	# A worn piece goes up only once the hero can wear what it becomes; from the bag any time.
	_hero(&"priest", 60)
	var boots := _star(&"priest", "boots", 4, 50)
	Game.profile.equip["boots"] = boots
	_give(2, 50)
	result = Game.upgrade_gear(boots, 0.0, true)
	check(result.contains("ดาว 100") and int(boots.star_tier) == 50 and _jewels() == [8, 8, 8], "at ★60 the worn ★50 boots cannot become ★100 boots yet, nothing spent (%s)" % result)
	Game.profile.equip.erase("boots")
	Game.profile.inv.append(boots)
	check(Game.upgrade_gear(boots, 0.0) == "ok" and int(boots.star_tier) == 100 and Game.equip_problem(boots) != "", "from the bag they can (to wear at ★100)")
	Game.paragon()["level"] = 100
	var worn100 := _star(&"priest", "weapon", 0, 50)
	Game.profile.equip["weapon"] = worn100
	check(Game.upgrade_gear(worn100, 0.0, true) == "ok" and is_same(Game.profile.equip["weapon"], worn100) and int(worn100.star_tier) == 100, "at ★100 the worn ★50 weapon goes up and stays worn")


func _refused() -> void:
	_hero(&"lancer")
	_give(5)
	var cases := {
		"another class": _star(&"archer", "weapon"),
		"a divine piece": DivineGearData.item(&"lancer", "helm", _rng),
		"the 100★ wings": StarWingData.item("lancer", _rng),
		"a ★500 piece": Star500Gear.item("lancer", "boots"),
	}
	for what in cases:
		var piece: Dictionary = cases[what]
		Game.profile.inv.append(piece)
		var before := piece.duplicate(true)
		var result := Game.upgrade_gear(piece, 0.0)
		check(result not in ["ok", "fail", ""] and piece == before and _jewels() == [50, 50, 50], "%s is refused, nothing spent (%s)" % [what, result])
	var stored := _star(&"lancer", "boots")
	Game.storage().append(stored)
	check(Game.upgrade_gear(stored, 0.0) not in ["ok", "fail"] and not DivineGearData.is_item(stored), "a piece in the storage is refused")
	# Too few jewels, at each step's own cost.
	for s in GearUpgrade.STEPS:
		_clear_jewels()
		var n := int((s[2] as Dictionary).purple)
		Game.add_item(ItemData.jewel("purple", n))
		Game.add_item(ItemData.jewel("pink", n))
		Game.add_item(ItemData.jewel("chaos", n - 1))
		var piece := _star(&"lancer", "helm", 15, int(s[0]))
		Game.profile.inv.append(piece)
		var result := Game.upgrade_gear(piece, 0.0)
		check(result.begins_with("เพชรไม่พอ") and result.contains(str(n)) and _jewels() == [n, n, n - 1] and int(piece.star_tier) == int(s[0]), "★%d: %d chaos jewels are not enough, nothing spent (%s)" % [int(s[0]), n - 1, result])


## The divine ring and amulet: stats, set, look, drops, upgrade from the Eclipse ones.
func _jewellery() -> void:
	check(DivineGearData.SLOTS == ["weapon", "armor", "helm", "boots", "ring", "amulet"], "the divine set has six pieces")
	for cls in StarGearData.CLASSES:
		for slot in ["ring", "amulet"]:
			var low := DivineGearData.stats_for(StringName(cls), slot, StarProgression.ROLL_MIN)
			var top := StarProgression.top_stats(slot)
			var above := true
			for key in top:
				# (A caster's attack is its magic attack.)
				var mine := "matk" if key == "atk" and SetGearData.caster(cls) else String(key)
				above = above and float(low.get(mine, 0)) >= float(top[key]) * 1.099
			check(above, "%s's divine %s at its lowest roll is 10%% over the best Eclipse %s in every stat (%s vs %s)" % [cls, slot, slot, str(low), str(top)])
			var piece := DivineGearData.item(StringName(cls), slot, _rng)
			check(String(piece.name) == DivineGearData.item_name(cls, slot) and String(piece.name).begins_with("แหวน" if slot == "ring" else "สร้อย") and String(piece.name).ends_with(String(DivineGearData.THEMES[cls])), "its name (%s)" % piece.name)
			check(String(piece.set) == DivineGearData.set_id(cls) and Game._valid_item(piece), "%s %s: in the set and valid" % [cls, slot])
			check(ItemLook.icon(piece) != null, "%s %s has an icon (%s)" % [cls, slot, ItemLook.look_of(piece)])
			var set_piece := SetGearData.stats_for(cls, slot)
			var under := true
			for key in piece.stats:
				under = under and float(set_piece.get(key, 0)) > float(piece.stats[key])
			check(under, "%s's 250★ set %s still beats the divine one in every stat" % [cls, slot])
	# A full six-piece divine set counts six in its set id.
	var equip := {}
	for slot in DivineGearData.SLOTS:
		equip[slot] = DivineGearData.item(&"mage", slot, _rng)
	check(int(HeroStats.set_counts({"equip": equip}).get(DivineGearData.set_id("mage"), 0)) == 6, "six divine pieces count six in the set")
	# Drops: the slot is picked among the six at the same rates.
	var seen := {}
	var drng := RandomNumberGenerator.new()
	drng.seed = 99
	for k in 400:
		for piece in DivineGearData.drops(&"mage", true, false, drng):
			seen[String(piece.slot)] = int(seen.get(String(piece.slot), 0)) + 1
	check(seen.has("ring") and seen.has("amulet") and seen.size() == 6, "the boss's divine drop can be any of the six (%s)" % str(seen))
	# The Eclipse ring becomes the divine ring: 20% every time, + stays 0.
	_hero(&"gunslinger")
	var ring := _star(&"gunslinger", "ring", 0, 200, StarProgression.MYTHIC_RARITY)
	Game.profile.equip["ring"] = ring
	_give(2)
	check(is_equal_approx(GearUpgrade.chance(int(ring.plus)), 0.2), "the ring tries at 20%")
	check(Game.upgrade_gear(ring, 0.2, true) == "fail" and not DivineGearData.is_item(ring), "a roll of 0.2 misses the ring's 20%")
	check(Game.upgrade_gear(ring, 0.19, true) == "ok" and DivineGearData.is_item(ring) and is_same(Game.profile.equip["ring"], ring) and int(ring.plus) == 0, "0.19 makes the worn ring divine, still worn, +0")
	check(String(ring.name) == DivineGearData.item_name("gunslinger", "ring") and Game.profile_problems(Game.profile).is_empty(), "the divine ring (%s) passes the save check" % ring.name)
	var amulet := _star(&"gunslinger", "amulet", 0, 150)
	Game.profile.inv.append(amulet)
	_give(1, 150)
	check(Game.upgrade_gear(amulet, 0.0) == "ok" and int(amulet.star_tier) == 200 and String(amulet.slot) == "amulet" and String(amulet.set) == StarGearData.set_id("gunslinger", 200) and SetBonus.set_of(amulet) == StarGearData.set_id("gunslinger", 200), "a ★150 amulet becomes the ★200 Eclipse amulet, in its set")


## The 250★ set's ring / amulet: the Lotus Scales or the divine ring / amulet instead.
func _set_ring() -> void:
	_hero(&"warrior", SetGearData.STARS)
	Game.profile["equip"] = {}
	var need := SetGearData.recipe("warrior", "ring")
	check(bool(need.either) and int(need.scales) == SetGearData.SCALES and String(need.divine_slot) == "ring" and int(need.divine_plus) == 0, "the ring takes 5 scales or the divine ring at any + (%s)" % str(need))
	check(not bool(SetGearData.recipe("warrior", "weapon").either) and int(SetGearData.recipe("warrior", "weapon").divine_plus) == 10, "the weapon still takes the divine weapon at +10")
	check(SetGearData.requirement_text("warrior", "ring").contains("หรือ " + DivineGearData.item_name("warrior", "ring")), "the requirement names both (%s)" % SetGearData.requirement_text("warrior", "ring"))
	for id in SetGearData.CRAFT_COST:
		Game.add_item(ItemData.jewel(id, int(SetGearData.CRAFT_COST[id]) * 3))
	check(Game.set_piece_problem("ring").contains("หรือ"), "neither scales nor a divine ring: refused (%s)" % Game.set_piece_problem("ring"))
	var dring := DivineGearData.item(&"warrior", "ring", _rng)
	Game.profile.inv.append(dring)
	check(Game.set_source("ring") == "divine" and Game.set_piece_problem("ring") == "", "the divine ring (+0) will do")
	check(Game.craft_set_piece("ring", 0.0) == "ok" and not Game.profile.inv.any(func(x): return is_same(x, dring)) and Game.profile.inv.any(func(x): return SetGearData.is_item(x) and String(x.slot) == "ring"), "the set ring is made, the divine ring used up")
	# With scales too: no pick takes the scales, the divine piece only when picked.
	var damulet := DivineGearData.item(&"warrior", "amulet", _rng)
	Game.profile.inv.append(damulet)
	Game.add_item(ItemData.jewel("lotus_scale", 5))
	check(Game.set_source("amulet") == "scales", "with five scales the default is the scales")
	check(Game.set_source("amulet", damulet) == "divine" and Game.set_source("amulet", Game.SET_USE_SCALES) == "scales", "either can be picked")
	check(Game.craft_set_piece("amulet", 0.0, damulet) == "ok" and Game.jewel_count("lotus_scale") == 5 and not Game.profile.inv.any(func(x): return is_same(x, damulet)), "picking the divine amulet keeps the scales")
	check(Game.craft_set_piece("amulet", 0.0, Game.SET_USE_SCALES) == "ok" and Game.jewel_count("lotus_scale") == 0, "picking the scales uses them")
	check(Game.profile_problems(Game.profile).is_empty(), "the profile passes")


func _texts() -> void:
	var eclipse := _star(&"mage", "weapon")
	check(ItemData.detail_lines(eclipse).any(func(l): return String(l).contains("อัปเกรดเป็น★200 " + DivineGearData.item_name("mage", "weapon"))), "an Eclipse piece's detail tells of the upgrade")
	var low := _star(&"mage", "ring", 0, 50)
	check(ItemData.detail_lines(low).any(func(l): return String(l).contains("อัปเกรดเป็น★100 " + StarGearData.item_name("ring", "mage", 100)) and String(l).contains("เพชรม่วง 4") and String(l).contains("ทุกครั้ง")), "a ★50 ring's detail names the ★100 ring, 4 jewels and the fixed 20%%")
	var divine := DivineGearData.item(&"mage", "weapon", _rng)
	check(ItemData.detail_lines(divine).any(func(l): return String(l).contains("อัปเกรดจากชุดดาวสุริยคราส")), "a divine piece's detail names both ways to get it")
	check(ItemData.detail_lines(DivineGearData.item(&"mage", "amulet", _rng)).any(func(l): return String(l).contains("แทนเกล็ดบัวดารา")), "a divine amulet's detail tells it can stand in for the scales")
	check(EndgameFields.drop_text().contains("อัปเกรด"), "the endgame fields' line names the upgrade")
	var main_text := FileAccess.get_file_as_string("res://scenes/main.gd")
	check(main_text.contains("อัปเกรดขึ้นขั้นถัดไป") and main_text.contains("แหวน/สร้อยชุดประจำอาชีพ"), "the blacksmith tells of the ladder and the ring / amulet")
	check(main_text.contains("สำเร็จแล้วชิ้นใหม่เริ่ม +0") and not main_text.contains("+ ที่ตีไว้ยังอยู่"), "the blacksmith says a success starts the new piece at +0")
	var tip := ItemData.detail_lines(_star(&"mage", "boots", 9, 100))
	check(tip.any(func(l): return String(l).contains("เริ่ม +0")) and not tip.any(func(l): return String(l).contains("ที่ตีไว้ยังอยู่")), "a star piece's detail says the upgrade starts at +0")


func _forge_ui() -> void:
	_hero(&"mage")
	var toasts: Array[String] = []
	var on_toast := func(text: String, _kind: StringName): toasts.append(text)
	Game.toast.connect(on_toast)
	var piece := _star(&"mage", "boots", 6)
	Game.profile.inv.append(piece)
	var low := _star(&"mage", "helm", 2, 50, StarProgression.MYTHIC_RARITY)
	Game.profile.inv.append(low)
	var worn := _star(&"mage", "weapon", 0)
	Game.profile.equip["weapon"] = worn
	var menu := GameMenu.new()
	add_child(menu)
	menu.forge_mode = true
	menu.open_menu(&"inventory")
	await settle()
	menu._selected_index = Game.profile.inv.find(piece)
	menu._rebuild()
	await settle()
	var btn := menu.find_child("GearUpgradeButton", true, false) as Button
	var chance := GearUpgrade.chance(6)
	check(btn != null and btn.disabled and btn.text.contains(GameMenu._percent(chance) + "%"), "the selected Eclipse boots show the upgrade (%s), off without jewels" % (btn.text if btn else "none"))
	var cost := menu.find_child("GearUpgradeCost", true, false) as RichTextLabel
	check(cost != null and cost.get_parsed_text().contains("เพชรม่วง 0/10") and cost.get_parsed_text().contains("เพชรชาออส 0/10"), "the cost shows owned / needed (%s)" % (cost.get_parsed_text() if cost else ""))
	var odds := menu.find_child("GearUpgradeOdds", true, false) as Label
	check(odds != null and odds.text.contains("โอกาสสำเร็จ 52%") and odds.text.contains("+6"), "the chance at +6 is shown before the try (%s)" % (odds.text if odds else ""))
	check(odds != null and odds.text.contains("เริ่ม +0") and not odds.text.contains("ยังอยู่ครบ"), "and that the new piece starts at +0 (%s)" % (odds.text if odds else ""))
	menu._selected_index = Game.profile.inv.find(low)
	menu._rebuild()
	await settle()
	var head := menu.find_child("GearUpgradeTitle", true, false) as Label
	cost = menu.find_child("GearUpgradeCost", true, false) as RichTextLabel
	check(head != null and head.text.contains(StarGearData.item_name("helm", "mage", 100)) and cost != null and cost.get_parsed_text().contains("เพชรม่วง 0/4"), "a ★50 helm shows the ★100 helm for 4 of each (%s)" % (head.text if head else ""))
	_give(1)
	menu._selected_index = Game.profile.inv.find(piece)
	menu._rebuild()
	await settle()
	btn = menu.find_child("GearUpgradeButton", true, false) as Button
	check(btn != null and not btn.disabled, "with the jewels the button is on")
	if btn != null:
		toasts.clear()
		btn.pressed.emit()
		await settle()
		check(_jewels() == [0, 0, 0], "the press spent the jewels")
		var said := toasts.filter(func(t): return String(t).begins_with("อัปเกรด"))
		check(said.size() == 1 and ((DivineGearData.is_item(piece) and said[0].begins_with("อัปเกรดสำเร็จ!")) or (not DivineGearData.is_item(piece) and said[0].begins_with("อัปเกรดพลาด..."))), "a Thai toast tells the result (%s)" % str(said))
	menu._selected_slot = "weapon"
	menu._selected_index = -1
	menu._rebuild()
	await settle()
	check(menu.find_child("GearUpgradeButton", true, false) != null, "the worn Eclipse weapon shows the upgrade too")
	# The ผสมชุดเซต page lists every piece that can go up, with its target and chance.
	menu._selected_slot = ""
	menu.set_craft_open = true
	menu._rebuild()
	await settle()
	var intro := menu.find_child("GearUpgradeIntro", true, false) as Label
	check(intro != null and intro.text.contains("20%") and intro.text.contains("+15") and intro.text.contains("4/6/8/10"), "the page explains the ladder (%s)" % (intro.text if intro else ""))
	check(intro != null and intro.text.contains("เริ่ม +0") and not intro.text.contains("ที่ตีไว้ยังอยู่"), "and that a success starts the new piece at +0")
	var cards := 0
	var targets_ok := true
	var list := Game.gear_upgrade_choices()
	for k in 8:
		var card := menu.find_child("GearUp_%d" % k, true, false)
		if card != null:
			cards += 1
			check(card.find_child("Upgrade", true, false) is Button, "card %d has its button" % k)
			var into := card.find_child("Into", true, false) as Label
			var item: Dictionary = list[k].item
			targets_ok = targets_ok and into != null and into.text.contains(String(GearUpgrade.preview(item).name)) and into.text.contains(GearUpgrade.target_label(item)) and into.text.contains("+0")
	check(cards == list.size() and cards >= 2, "one card per piece that can be upgraded (%d)" % cards)
	check(targets_ok, "each card names what it becomes")
	menu.close_menu()
	menu.queue_free()
	Game.toast.disconnect(on_toast)
	await settle()


## The world players' forge takes the star pieces they wear up the same ladder.
func _world_players() -> void:
	WorldEvents.festival_enabled = false
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	WorldGear.clear()
	var ups := 0
	var tier_ups := 0
	var set_ups := 0
	var fails := 0
	var reset_plus := true
	var chained := 0
	var since_up := {}
	var from_eclipse := true
	var fail_keeps := true
	var at_stars := true
	var steps_ok := true
	var jewellery := 0
	var looked := 0
	var t := float(WorldPlayers.START_UNIX) + 40.0 * 86400.0
	WorldPlayers.ensure_until(t)
	for i in range(0, WorldPlayers.size(), 3):
		if looked >= 60 or (ups >= 20 and tier_ups >= 20):
			break
		looked += 1
		var w := WorldPlayers.work_at(i, t)
		var sim = WorldGear._sim(i, w)
		var st := {"worn": {}, "prev": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": ""}
		for ev in sim.events():
			var slot := String(ev.slot)
			var had: Array = ((st.worn as Dictionary).get(slot, ["", 0]) as Array).duplicate()
			var kind := String(ev.kind)
			var up := kind == "divine_piece" and bool(ev.get("up", false))
			# A try on a slot that went up, before any + was raised there, must be at +0.
			if (up or kind in ["tier_up", "tier_fail", "divine_fail"]) and bool(since_up.get(slot, false)) and int(had[1]) > 0:
				chained += 1
			if kind == "enhance_ok" or kind == "drop":
				since_up[slot] = false
			WorldGear._apply(st, ev)
			if up or kind == "tier_up":
				since_up[slot] = true
			var stars := WorldGear._step_of(float(ev.w)).y
			if up:
				ups += 1
				jewellery += 1 if slot in ["ring", "amulet"] else 0
				from_eclipse = from_eclipse and String(had[0]) == "s200"
				reset_plus = reset_plus and String(st.worn[slot][0]) == "divine" and int(st.worn[slot][1]) == 0 and int(ev.plus) == 0
				at_stars = at_stars and stars >= DivineGearData.STARS
			elif kind == "tier_up" and String(had[0]) in ["set", WorldGear.SKY]:
				# The set rungs (star350_gear_test): ★250 → ★350 → ★500, at +0.
				set_ups += 1
				var nxt := WorldGear.SKY if String(had[0]) == "set" else WorldGear.HEAVEN
				steps_ok = steps_ok and String(ev.key) == nxt and int(ev.from) == (GearUpgrade.S250 if String(had[0]) == "set" else GearUpgrade.S350)
				reset_plus = reset_plus and st.worn[slot] == [nxt, 0]
				at_stars = at_stars and stars >= int(ev.to)
			elif kind == "tier_up":
				tier_ups += 1
				var from := int(String(had[0]).substr(1))
				steps_ok = steps_ok and String(had[0]).begins_with("s") and String(ev.key) == "s%d" % (from + 50) and int(ev.from) == from and int(ev.to) == from + 50
				reset_plus = reset_plus and st.worn[slot] == [String(ev.key), 0]
				at_stars = at_stars and stars >= from + 50
			elif kind in ["divine_fail", "tier_fail"]:
				fails += 1
				fail_keeps = fail_keeps and (String(had[0]).begins_with("s") or String(had[0]) == WorldGear.SKY) and st.worn[slot] == had
	print("divine_upgrade_test: %d world players looked at, %d tier ups (+%d set rungs), %d divine ups (%d ring / amulet), %d failed tries" % [looked, tier_ups, set_ups, ups, jewellery, fails])
	check(tier_ups > 0, "world players take their star pieces a tier up at the forge (%d)" % tier_ups)
	check(ups > 0, "world players upgrade their Eclipse pieces into divine ones (%d)" % ups)
	check(steps_ok, "each tier up is one step: ★50 → 100 → 150 → 200, ★250 → 350 → 500")
	check(from_eclipse and reset_plus, "each upgrade puts the new piece on at +0, the divine ones from the worn ★200 piece")
	check(chained == 0, "no piece goes up again before its + is raised anew: every try after a success is at the + it has since (%d chained)" % chained)
	check(fail_keeps, "a failed try keeps the worn piece as it was (%d fails)" % fails)
	check(at_stars, "only once the player has the stars to wear the result")
	check(WorldGear.KINDS.has("divine_fail") and WorldGear.KINDS.has("tier_up") and WorldGear.KINDS.has("tier_fail"), "the new events are known kinds")
	# Their gear read back: a tier-up piece is the new tier's piece with the + kept.
	var g_ok := true
	for i in range(0, WorldPlayers.size(), 7):
		var g := WorldGear.gear(i, t)
		for slot in ["ring", "amulet"]:
			if String(g[slot].key) == "divine":
				g_ok = g_ok and String(g[slot].name) == "★200 " + DivineGearData.item_name(String(WorldPlayers.entry(i)["class"]), slot)
	check(g_ok, "a world player's divine ring / amulet reads back with its name")
