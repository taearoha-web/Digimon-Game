extends Node
## Writes real game-generated character saves for the account backend's tests.
## Every class the game ships, built the way a player gets there (made in its class
## on the create screen, levels, hires a companion, wears gear,
## wings, star gear, spends ★ points, plays dailies, duels, the tower, a guild
## war...), then saved by Game.save() and read back exactly as
## Game.build_cloud_bundle() would send it to the account server.
##
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . \
##     res://tests/tools/save_fixtures.tscn -- [OUT_FILE]
##
## OUT_FILE defaults to res://hosting/accounts/tests/fixtures/game_profiles.json.
## "storage", "storageGold" and "storageMigrated" are the shared storage (SharedStorage) as
## the bundle carries it, filled by the heroes' deposits.
## hosting/accounts/tests/account.test.mjs replays that file against the server.

const DEFAULT_OUT := "res://hosting/accounts/tests/fixtures/game_profiles.json"
const NAMES := {&"vagabond": "Assotix", &"warrior": "บราโว่", &"archer": "ลูน่า", &"mage": "มิกะ", &"priest": "นีน่า",
	&"summoner": "ไลรา", &"lancer": "เรย์", &"defender": "Assotix", &"assassin": "ยามิ", &"bard": "เมโลดี้", &"muaythai": "สิงห์มวย", &"gunslinger": "ปืนคู่",
	&"lunar": "จันทรา", &"mechanic": "ช่างเอก", &"parasol": "ร่มแดง"}

var profiles := {}
## The shared storage fields of the account bundle after every hero was built.
var shared := {}
var failures := 0


func _ready() -> void:
	Game.set_process(false)
	Game.rng.seed = 20261019
	seed(20261019)
	var args := OS.get_cmdline_user_args()
	var out_path := args[0] if args.size() > 0 and args[0] != "" else DEFAULT_OUT
	_build_all()
	var payload := {
		"generatedBy": "tests/tools/save_fixtures.gd",
		"saveVersion": Game.SAVE_VERSION,
		"classes": [String(ClassData.LEGACY)] + Array(ClassData.IDS).map(func(id): return String(id)),
		"profiles": profiles,
		"storage": shared.get("storage", []),
		"storageGold": shared.get("storageGold", 0),
		"storageMigrated": shared.get("storageMigrated", {}),
		"storageEpoch": shared.get("storageEpoch", 0),
	}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path).get_base_dir())
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		printerr("SAVE FIXTURES: cannot write ", out_path)
		get_tree().quit(1)
		return
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	print("SAVE FIXTURES: %s | %d profiles, %d failures -> %s" % ["PASS" if failures == 0 else "FAIL", profiles.size(), failures, out_path])
	get_tree().quit(0 if failures == 0 else 1)


func _fail(message: String) -> void:
	failures += 1
	printerr("FAIL: ", message)


## Saves the current hero through Game.save() and keeps what the file holds.
func _keep(key: String) -> void:
	Game.slot = 1 + profiles.size() % Game.SLOT_COUNT
	if not Game.save():
		_fail("%s: Game.save() failed" % key)
		return
	var bundle := Game.build_cloud_bundle()
	var saved: Variant = bundle.slots.get(String.num_int64(Game.slot))
	if not saved is Dictionary or saved.is_empty():
		_fail("%s: the saved slot does not read back" % key)
		return
	if not Game._valid_profile(saved):
		_fail("%s: the game refuses its own save" % key)
	profiles[key] = saved


func _level_to(level: int) -> void:
	var guard := 0
	while int(Game.profile.level) < level and guard < 400:
		Game.add_exp(maxi(1, HeroStats.exp_to_next(int(Game.profile.level)) - int(Game.profile.exp)))
		guard += 1


## Wears `piece` from the bag the way a player does: the stat points its need asks
## (StatBuild.need) spent first, as far as the free points go.
func _wear(piece: Dictionary) -> void:
	var short := StatBuild.short_of(Game.profile, piece)
	if short > 0:
		var n := StatBuild.need(piece, Game.profile["class"], Game.adv())
		Game.spend_point(String(n.stat), mini(short, int(Game.profile.points)))
	if not Game.equip_from_bag(Game.profile.inv.find(piece)):
		_fail("%s: %s not worn (%s)" % [Game.profile["class"], ItemData.name_of(piece), Game.equip_problem(piece)])


func _stars_to(stars: int) -> void:
	var guard := 0
	while int(Game.paragon().level) < stars and guard < 600:
		Game.add_exp(maxi(1, Game.paragon_need() - int(Game.paragon().exp)))
		guard += 1


func _first_zone() -> StringName:
	for id in ZoneData.ZONES:
		if id != &"town" and not bool(ZoneData.ZONES[id].get("safe", false)):
			return id
	return &"town"


func _build_all() -> void:
	# An old save: a Vagabond (the starter class before the class was picked on the create
	# screen) with a little progress, as such a save still reaches the server.
	Game.new_profile(ClassData.LEGACY, NAMES[ClassData.LEGACY], FaceKit.default_look())
	Game.playing = true
	Game.add_exp(900)
	Game.set_quest("slimes", "active", 3)
	Game.report_kill(&"pink_slime")
	Game.daily_progress("kills", 2)
	_keep("vagabond_lv5")
	for cls in ClassData.IDS:
		_build_line(cls)
		_build_direct(cls)
	_build_shared_storage()


## A few deposits into the storage every hero shares (beside what full bags sent there
## while the heroes above were built), as the bundle sends it.
func _build_shared_storage() -> void:
	Game.new_profile(&"warrior", "คลังรวม", FaceKit.default_look())
	Game.slot = 1
	Game.profile.inv.clear()
	Game.add_item(ItemData.jewel("chaos", 4))
	Game.add_item(ItemData.potion("hp_s", 7))
	Game.add_item(ItemData.generate(40, &"archer", Game.rng, 2, "weapon"))
	Game.add_item(ItemData.generate(40, &"warrior", Game.rng, 1, "armor"))
	# A reward-shop costume item on its way to another hero.
	RewardShop.add_coins(1000)
	RewardShop.buy("costume", "sakura")
	while not Game.profile.inv.is_empty():
		if not Game.deposit_item(0):
			_fail("shared storage: a deposit failed")
			return
	Game.add_gold(250000)
	if Game.deposit_gold(200000) != 200000:
		_fail("shared storage: the gold was not taken in")
	var bundle := Game.build_cloud_bundle()
	shared = {"storage": bundle.storage, "storageGold": bundle.get("storageGold", 0), "storageMigrated": bundle.storageMigrated, "storageEpoch": bundle.get("storageEpoch", 0)}
	if not SharedStorage.valid({"items": shared.storage, "gold": shared.storageGold, "migrated": shared.storageMigrated}):
		_fail("shared storage: the game refuses its own storage")
	Game.delete_save(1)


## A hero made in its class, played to Lv.23 and beyond.
func _build_line(cls: StringName) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(cls))
	Game.new_profile(cls, NAMES.get(cls, "Hero"), FaceKit.random_look(rng))
	Game.current_zone = _first_zone()
	Game.playing = true
	_level_to(23)
	Game.spend_point("str", 4)
	Game.spend_point("vit", 2)
	Game.add_gold(500000)
	# Ranks grow by use (SkillBook.USES): each unlocked skill used up to ★2.
	for skill in Game.skill_pool():
		if Game.skill_unlocked(skill):
			for i in int(ceil(float(SkillBook.USES[2]) / float(SkillBook.weight(skill)))):
				Game.note_skill_use(skill, false)
	Game.expand_bag()
	# Gear of the class in every slot, worn, with a few enhancement tries.
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet"]:
		var piece := ItemData.generate(int(Game.profile.level), cls, rng, 3, slot)
		if Game.add_item(piece):
			_wear(piece)
	var wings := ItemData.wings(rng, String(cls), 2)
	wings["level"] = mini(int(wings.level), int(Game.profile.level))
	if Game.add_item(wings):
		Game.equip_from_bag(Game.profile.inv.find(wings))
	Game.add_item(ItemData.jewel("purple", 8))
	Game.add_item(ItemData.jewel("pink", 2))
	for i in 6:
		Game.enhance_item(Game.profile.equip.armor)
	# Loot in the bag and the warehouse, potions, quests, kills, bosses, dailies.
	for i in 12:
		Game.add_item(ItemData.generate(rng.randi_range(5, 23), cls if i % 2 == 0 else ClassData.IDS[rng.randi() % ClassData.IDS.size()], rng))
	Game.add_item(ItemData.potion("hp_m", 20))
	Game.deposit_item(Game.profile.inv.size() - 1)
	Game.deposit_item(3)
	Game.set_quest("slimes", "done", 8)
	Game.set_quest("chickens", "active", 4)
	Game.set_quest("mush_king", "ready", 1)
	for i in 30:
		Game.report_kill(&"wild_chicken")
	Game.report_kill(&"mush_king", true)
	Game.boss_pity()["mush_king"] = 2
	Game.daily_progress("kills", 100000)
	Game.daily_progress("zone_kills", 100000)
	Game.daily_progress("boss", 100000)
	Game.daily_progress("gold", 100000)
	Game.daily_progress("skills", 100000)
	Game.daily_claim_all()
	Game.pvp_finish(true, false, {"member": {"level": 20, "class": "warrior"}}, "คู่ซ้อม")
	Game.pvp_finish(false, true, {"member": {"level": 25, "class": "mage"}}, "คู่ซ้อม")
	Game.tower_begin_run()
	Game.tower_floor_cleared(7)
	Game.tower_add_shards(40)
	Game.guildwar_save_checkpoint(123456789, 412.6, false, [3, 1], 4, 1)
	Game.flag_add("gw_played")
	Game.profile.flags["arena_day"] = GoalsData.today()
	Game.profile.flags["wing_mode"] = 1
	Game.profile.flags["loot_mask"] = 5
	LootRules.set_value("w100_x", LootRules.SELL)
	Game.profile["spawn_override"] = ""
	Game.profile["deaths"] = 2
	Game.profile["hp"] = maxi(1, int(Game.profile.hp) - 17)
	Game.profile["mp"] = maxi(0, int(Game.profile.mp) - 9)
	# The bard has bought two reward-shop costumes: one worn in the costume slot, one in the bag.
	if cls == &"bard":
		RewardShop.add_coins(2000)
		RewardShop.add_points(1000)
		for id in ["kitsune", "royal"]:
			if RewardShop.buy("costume", id) != "ok":
				_fail("bard: the %s costume was not bought" % id)
		if RewardShop.wear("costume", "kitsune") != "ok":
			_fail("bard: the kitsune costume was not worn")
	_keep("%s_lv23" % cls)

	# The same hero at Lv.100 with ★ levels, star gear, star wings and ★ points spent.
	Game.guildwar_finish(true, 5, 2, 6, 1, "กิลด์เรา", "กิลด์เขา")
	_level_to(Game.MAX_LEVEL)
	_stars_to(104)
	# Two mounts crafted from their drops, the wolf levelled to Lv.2 and the griffin
	# picked (profile "mounts" {id: level} / "mount").
	Game.add_item(ItemData.jewel("wolf_fang", 3))
	Game.add_item(ItemData.jewel("griffin_plume", 1))
	Game.add_item(ItemData.jewel("chaos", 25))
	if Game.craft_mount("thunder_wolf", 0.0) != "ok" or Game.craft_mount("thunder_wolf", 0.0) != "ok" or Game.craft_mount("griffin", 0.0) != "ok" or not Game.select_mount("griffin"):
		_fail("%s: mounts" % cls)
	# A pet chosen at the keeper (PetData; profile "pet"), one of the three by class order.
	var pet_id: String = PetData.ORDER[ClassData.IDS.find(cls) % PetData.ORDER.size()] if ClassData.IDS.has(cls) else "fire"
	if not Game.choose_pet(pet_id) or Game.choose_pet("water" if pet_id != "water" else "fire") or Game.pet_id() != pet_id:
		_fail("%s: pet" % cls)
	# ★104: 104 star tree points, 65 of them spent.
	Game.tree_spend("a1", 30)
	Game.tree_spend("d1", 25)
	Game.tree_spend("a2", 10)
	for key in ["weapon", "armor", "helm", "boots", "ring", "amulet"]:
		var star := StarProgression.item(cls, 100, key, rng)
		if not star.is_empty() and Game.add_item(star):
			_wear(star)
	var star_wings := StarWingData.item(String(cls), rng, 4)
	if Game.add_item(star_wings):
		Game.equip_from_bag(Game.profile.inv.find(star_wings))
	var divine := DivineGearData.item(cls, "weapon", rng)
	if not divine.is_empty():
		Game.add_item(divine)
	# The divine set's amulet (DivineGearData.SLOTS: the ring and amulet joined it).
	var divine_amulet := DivineGearData.item(cls, "amulet", rng)
	if not divine_amulet.is_empty():
		Game.add_item(divine_amulet)
	# The Dragon God's drops of เกาะลอยฟ้าเทพมังกร, kept in the bag (worn from ★300).
	Game.add_item(DragonGearData.weapon(cls, rng))
	Game.add_item(DragonGearData.wings(cls, rng))
	Game.add_item(ItemData.jewel("purple", 12))
	Game.add_item(ItemData.jewel("pink", 12))
	Game.add_item(ItemData.jewel("chaos", 2))
	Game.add_item(ItemData.jewel("feather", 1))
	for i in 10:
		Game.enhance_item(Game.profile.equip.weapon)
	# A 250-star set piece forged at the blacksmith (SetGearData.recipe: the ring takes
	# Lotus Scales; the divine weapon above stays), a spare set core and a spare scale.
	Game.add_item(ItemData.jewel("set_core", 2))
	Game.add_item(ItemData.jewel("purple", 20))
	Game.add_item(ItemData.jewel("pink", 20))
	Game.add_item(ItemData.jewel("chaos", 20))
	Game.add_item(ItemData.jewel(SetGearData.SCALE, SetGearData.SCALES + 1))
	if Game.craft_set_piece("ring", 0.0) != "ok":
		_fail("%s: craft_set_piece" % cls)
	# A ★350 piece from เกาะลอยฟ้าเทพมังกร (Star350Gear), kept in the bag (worn from ★350).
	if Star350Gear.THEMES.has(String(cls)) and not Game.add_item(Star350Gear.item(String(cls), "helm")):
		_fail("%s: a ★350 piece" % cls)
	# A guild at Lv.100 (the hero leads it) and the other guild led by another character of
	# the player (profile "guild_leaders").
	if not Game.join_guild(WorldPlayers.ALPHA):
		_fail("%s: join_guild" % cls)
	Game.profile.guild_leaders[str(WorldPlayers.NEVERDIE)] = Game.alt_pick(3)
	Game.tower_floor_cleared(60)
	Game.tower_buy("gear")
	# The hero's stall (PlayerStall): another class's drop and a few potions set out,
	# one more lot already sold to a world player.
	var other: StringName = ClassData.IDS[(ClassData.IDS.find(cls) + 1) % ClassData.IDS.size()]
	for piece: Dictionary in [ItemData.generate(90, other, rng, 3, "weapon"), ItemData.jewel("pink", 3), ItemData.generate(80, other, rng, 2, "weapon")]:
		if not Game.add_item(piece.duplicate(true)):
			continue
		var at: int = Game.profile.inv.size() - 1
		for k in Game.profile.inv.size():
			if ItemData.is_stackable(piece) and Game.profile.inv[k].get("id", "") == piece.get("id", ""):
				at = k
		var count: int = int(piece.get("count", 0))
		if PlayerStall.list_item(at, PlayerStall.fair_price(piece), count) < 0:
			_fail("%s: stall listing refused" % cls)
	if PlayerStall.lots().size() == 3:
		PlayerStall.sell(int(PlayerStall.lots()[2].lot), String(WorldPlayers.entry(WorldPlayers.first_of(other)).name))
	else:
		_fail("%s: the stall holds %d lots" % [cls, PlayerStall.lots().size()])
	_sell_some(cls, rng)
	Game.current_zone = &"town"
	_keep("%s_lv100_star" % cls)

	# The same hero at ★300 after the God promotion ("เทพเจ้าแห่ง<อาชีพ>", adv 5).
	_stars_to(Game.PARAGON_MAX)
	# Every Job Master step it skipped (Lv.20/40/60/80), then the God step.
	for i in JobData.MAX_ADV:
		if Game.next_step().is_empty():
			break
		Game.add_gold(Game.next_step_cost())
		Game.advance()
	if not Game.is_god():
		_fail("%s: God promotion refused (%s)" % [cls, Game.advance_problem()])
	Game.tree_spend("d2", 40)
	Game.tree_spend("a3", 40)
	Game.tree_spend("m1", 40)
	_keep("%s_god300" % cls)


## One of every kind of thing a shop takes, sold to it: what can be bought back (Buyback).
func _sell_some(cls: StringName, rng: RandomNumberGenerator) -> void:
	var goods: Array = [ItemData.generate(88, cls, rng, 3, "armor"), ItemData.potion("hp_l", 7), ItemData.jewel("purple", 5),
		SkillBook.item(String(SkillBook.stages(cls)[0].id)), ItemData.wings(rng, String(cls), 3), DragonGearData.weapon(cls, rng),
		Star350Gear.item(String(cls), "boots"), Star500Gear.item(String(cls), "weapon"), ChaturGear.item(String(cls), "helm")]
	var bag: Array = Game.profile.inv
	Game.profile.inv = goods.duplicate()
	while not Game.profile.inv.is_empty():
		Game.sell_item(0, int(Game.profile.inv[0].get("count", 1)))
	Game.profile.inv = bag
	if Buyback.entries().size() != goods.size():
		_fail("%s: %d of %d sales can be bought back" % [cls, Buyback.entries().size(), goods.size()])


## The class picked straight at creation (what tools and tests do).
func _build_direct(cls: StringName) -> void:
	Game.new_profile(cls, "ใหม่ %s" % cls, FaceKit.default_look())
	Game.playing = false
	_keep("%s_new" % cls)
