extends Node
## Saves that still hold something of the Loy Krathong festival, which is gone from the
## game (LoyKrathongSaves): its record, items (bag, old storage, shared storage, stall),
## costume (item, worn, owned), flags, achievements and chosen title. They load as if the
## festival's things had never been in them: exactly the same hero and storage as the
## save without them, nothing else missing, nothing salvaged or set aside. The same by a
## save code and by a backup; a hero deleted on purpose does not come back from an old
## backup; the title after the two removed ones keeps its saved number; a save without
## anything of it is not changed at all.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/old_festival_save_test.tscn
const OLD_ITEMS: Array[String] = ["lk_leaf", "lk_lotus", "lk_candle", "lk_scale", "lk_k0", "lk_k1", "lk_k2", "lk_k3", "lk_piece"]

var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	_reset()
	for id in OLD_ITEMS:
		check(not ItemData.JEWELS.has(id) and not Game._valid_item(ItemData.jewel(id)), "%s is no item of the game any more" % id)
	check(not RewardShop.COSTUMES.has("loykrathong"), "nor is its costume")
	var clean := _hero_save()
	_untouched(clean)
	_slot(clean)
	_titles(clean)
	_shared()
	_code(clean)
	_backup(clean)
	_deleted_stays_deleted(clean)
	_broken_types()
	_reset()
	print("OLD FESTIVAL SAVE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _reset() -> void:
	Game.has_profile = false
	for i in range(1, Game.SLOT_COUNT + 1):
		Game.delete_save(i)
		_remove(Game.save_path(i) + ".damaged.json")
	_remove(SharedStorage.PATH)
	_remove(SharedStorage.BAD_PATH)
	SharedStorage.read_file()
	Game.slot = 1


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _write(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func _gear(level: int, slot: String, uid: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(uid)
	var item := ItemData.generate(level, &"warrior", rng, 2, slot)
	item["uid"] = uid
	return item


## A hero with a bag, an old storage of its own, a stall, costumes and a title, as saved.
func _hero_save() -> Dictionary:
	Game.slot = 1
	Game.new_profile(&"warrior", "ผู้เก็บของเก่า", FaceKit.default_look())
	Game.profile.level = 60
	Game.profile.gold = 1234567
	Game.profile.inv = [_gear(50, "weapon", "bag-1"), ItemData.jewel("purple", 40), ItemData.jewel("wk0_2", 3), ItemData.jewel("xm_piece", 7),
		RewardShop.costume_item("sakura"), {"kind": "potion", "id": "hp_m", "count": 9}, _gear(55, "ring", "bag-2")]
	ItemData.set_locked(Game.profile.inv[0], true)
	RewardShop.data()["own"] = ["sakura", "santa"]
	RewardShop.data()["cos"] = "santa"
	Game.profile.flags["cos_item_sakura"] = 1
	Game.profile.flags["cos_item_santa"] = 1
	Game.profile.ach["t_kill1"] = true
	Game.set_title(Achievements.index_of("t_kill1"))
	check(Game.save(), "the hero is saved")
	var out: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Game.save_path(1)))
	out["stall"] = {"lots": [{"lot": 1, "item": ItemData.jewel("pink", 5), "price": 900, "listed_at": 0}, {"lot": 3, "item": _gear(40, "boots", "lot-1"), "price": 5000, "listed_at": 0}],
		"next": 5, "log": [], "tick": 0}
	Game.has_profile = false
	return out


## The same save with the festival's things in every place it could leave them.
func _with_old(clean: Dictionary) -> Dictionary:
	var old := clean.duplicate(true)
	old["loyk"] = {"day": 20416, "n": 3, "fl": 11, "pts": 420, "pg": 1234, "pgd": 20416, "pgg": 1, "got": 3}
	for k in OLD_ITEMS.size():
		(old.inv as Array).insert(mini(k * 2, old.inv.size()), ItemData.jewel(OLD_ITEMS[k], k + 1))
	var locked := ItemData.jewel("lk_leaf", 2)
	ItemData.set_locked(locked, true)
	old.inv.append(locked)
	old.inv.append({"kind": "costume", "id": "loykrathong", "rarity": 4})
	(old.stall.lots as Array).insert(1, {"lot": 2, "item": ItemData.jewel("lk_k3", 2), "price": 77, "listed_at": 0})
	(old.rshop.own as Array).insert(1, "loykrathong")
	for flag in ["lk_queen", "lk_king", "lk_naga", "cos_item_loykrathong"]:
		old.flags[flag] = 1
	old.ach["t_lk_queen"] = true
	old.ach["t_lk_king"] = true
	return old


## The hero of slot 1 as the game plays it, as text ("" when it does not load).
func _loaded() -> String:
	if not Game.load_game(1):
		return ""
	var out := JSON.stringify(Game.profile, "", true)
	Game.has_profile = false
	return out


func _traces(text: String) -> bool:
	return text.contains("lk_") or text.contains("krathong") or text.contains("loyk")


func _untouched(clean: Dictionary) -> void:
	var text := JSON.stringify(clean)
	check(JSON.stringify(Game.parse_save_text(text)) == JSON.stringify(JSON.parse_string(text)), "a save without anything of it is read as it is")
	check(not _traces(text) and Game._valid_profile(JSON.parse_string(text)), "(the clean save is a valid one)")


func _slot(clean: Dictionary) -> void:
	_write(Game.save_path(1), clean)
	var want := _loaded()
	check(want != "" and want.contains("bag-2") and want.contains("lot-1"), "the clean save loads")
	var old := _with_old(clean)
	check(not Game._valid_profile(old.duplicate(true)), "(the old entries would fail the save check)")
	_write(Game.save_path(1), old)
	check(Game._valid_profile(Game._read_slot_json(1)), "the slot passes the save check as read: nothing to salvage")
	check(String(Game.slot_info(1).get("name", "")) == clean.name and not Game.slot_damaged(1), "the character select shows it")
	check(_loaded() == want, "it loads as the very same hero")
	check(not _traces(want), "nothing of the festival in it")
	check(not FileAccess.file_exists(Game.save_path(1) + ".damaged.json"), "no damaged copy was set aside")
	# Worn: the costume slot is empty, the rest of the shop's record stays.
	old.rshop.cos = "loykrathong"
	_write(Game.save_path(1), old)
	check(Game.load_game(1) and RewardShop.worn_costume() == "" and RewardShop.data().own == ["sakura", "santa"], "the worn costume is off, the others still owned")
	check(Game.profile.inv.size() == clean.inv.size() and Game.profile.stall.lots.size() == 2, "the bag and the stall keep all the rest")
	check(Game.save() and not _traces(FileAccess.get_file_as_string(Game.save_path(1))), "and the next save is written without it")
	# The hero's own storage from before the shared one: the rest moves on, nothing else.
	old["storage"] = [ItemData.jewel("lk_leaf", 5), _gear(30, "helm", "own-1"), {"kind": "costume", "id": "loykrathong", "rarity": 4}, ItemData.jewel("chaos", 2)]
	_write(Game.save_path(1), old)
	check(Game.load_game(1) and SharedStorage.items().size() == 2 and not _traces(JSON.stringify(SharedStorage.items())), "an old storage moves into the shared one without them (%d)" % SharedStorage.items().size())
	_reset()


func _titles(clean: Dictionary) -> void:
	var old := _with_old(clean)
	for k in [Achievements.GONE_AT, Achievements.GONE_AT + 1]:
		old.flags["title"] = k
		_write(Game.save_path(1), old)
		check(Game.load_game(1) and Achievements.title_of(Game.profile) == "" and Achievements.title_index(Game.profile) == -1, "the removed title %d: none worn" % k)
		check(not Game.profile.flags.has("title") and Achievements.is_earned("t_kill1", Game.profile), "its number is gone, the earned ones stay")
		check(Game.set_title(Achievements.index_of("t_kill1")) and Achievements.title_of(Game.profile) != "", "another title is worn as ever")
	# The last title before the two and the first after them keep the numbers they were saved under.
	check(Achievements.index_of("t_wcol_all") == 35 and Achievements.saved_index(35) == 35, "the titles before them keep their number")
	check(Achievements.saved_index(Achievements.index_of(MazeCrown.ACH_ID)) == 38, "the crown's title is still saved as 38")
	old.flags["title"] = 38
	old.ach[MazeCrown.ACH_ID] = true
	old[MazeCrown.KEY] = {"done": 1, "until": int(MazeCrown.now()) + 3600, "wins": 1, "last": 1}
	_write(Game.save_path(1), old)
	check(Game.load_game(1) and Achievements.title_of(Game.profile) == MazeCrown.TITLE_NAME, "the crown's title is still worn (%s)" % Achievements.title_of(Game.profile))
	_reset()


func _shared() -> void:
	var kept: Array = [_gear(80, "armor", "shared-1"), ItemData.jewel("purple", 999), RewardShop.costume_item("royal"), {"kind": "potion", "id": "hp_l", "count": 30},
		ItemData.jewel("wk0_0", 12), _gear(20, "amulet", "shared-2")]
	var record := {"u:abc": 1, "h:def": 2}
	_write(SharedStorage.PATH, {"version": 1, "epoch": Game.WORLD_EPOCH, "items": kept, "migrated": record})
	check(SharedStorage.read_file(), "a clean storage reads")
	var want := JSON.stringify(SharedStorage.items(), "", true)
	var mixed: Array = []
	for k in kept.size():
		mixed.append(ItemData.jewel(OLD_ITEMS[k], 4))
		mixed.append(kept[k])
	mixed.append_array([ItemData.jewel("lk_k3", 1), ItemData.jewel("lk_piece", 30), {"kind": "costume", "id": "loykrathong", "rarity": 4}])
	_write(SharedStorage.PATH, {"version": 1, "epoch": Game.WORLD_EPOCH, "items": mixed, "migrated": record})
	check(SharedStorage.read_file(), "a storage with the festival's items reads as a sound one")
	check(JSON.stringify(SharedStorage.items(), "", true) == want and SharedStorage.items().size() == kept.size(), "every other item is still there, in order (%d of %d)" % [SharedStorage.items().size(), kept.size()])
	check(SharedStorage.migrated().size() == 2, "and the record of moved items")
	check(not FileAccess.file_exists(SharedStorage.BAD_PATH), "the file was not set aside")
	check(not _traces(SharedStorage.bundle_fields_json()), "the cloud gets it without them")
	check(SharedStorage.store() and SharedStorage.read_file() and SharedStorage.items().size() == kept.size(), "stored and read again")
	_reset()


func _code(clean: Dictionary) -> void:
	var made := Marshalls.utf8_to_base64(JSON.stringify(_with_old(clean)))
	check(Game.import_code(made, 1), "a save code from the festival is taken")
	check(Game.profile.inv.size() == clean.inv.size() and Game.profile.name == clean.name and not _traces(JSON.stringify(Game.profile)), "with everything but the festival's things")
	_reset()


func _backup(clean: Dictionary) -> void:
	_write(Game.save_path(1), _with_old(clean))
	_write(SharedStorage.PATH, {"version": 1, "epoch": Game.WORLD_EPOCH, "items": [ItemData.jewel("lk_scale", 2), _gear(70, "helm", "back-1")], "migrated": {}})
	SharedStorage.read_file()
	var dir := SaveBackup.backup_now("manual")
	check(dir != "", "a backup is made")
	_reset()
	check(SaveBackup.restore_all(dir), "it is restored, storage and all")
	check(Game.load_game(1) and Game.profile.inv.size() == clean.inv.size() and not _traces(JSON.stringify(Game.profile)), "the hero is back")
	check(SharedStorage.items().size() == 1 and String(SharedStorage.items()[0].uid) == "back-1", "and the storage's other item")
	_reset()


## A sound backup of a hero that is not there any more means it was deleted: only copies
## the save check refused are brought back (SaveBackup.recover_hidden).
func _deleted_stays_deleted(clean: Dictionary) -> void:
	_write(Game.save_path(1), _with_old(clean))
	SaveBackup.backup_now("manual")
	_remove(Game.save_path(1))
	check(SaveBackup.recover_hidden().is_empty() and not Game.has_save(1), "a hero deleted on purpose stays deleted")
	_reset()


## Any JSON may be in a file: nothing here trips over it.
func _broken_types() -> void:
	for data in [null, 5, "x", [], {}, {"inv": 3, "storage": {}, "stall": [], "rshop": 1, "flags": [], "ach": "a"},
			{"inv": [null, 1, {}, {"kind": 1, "id": 2}, {"kind": "jewel", "id": 7}], "stall": {"lots": [null, {"item": 3}]}, "rshop": {"own": "x", "cos": 4}, "flags": {"title": "a"}}]:
		var before := JSON.stringify(data)
		LoyKrathongSaves.clean_profile(data)
		check(JSON.stringify(data) == before, "left as it is: %s" % before)
