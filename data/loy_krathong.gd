class_name LoyKrathongSaves
extends RefCounted
## What the Loy Krathong festival of 2026 left in saves. The festival is gone from the game
## (its items, costume, titles and record), and a save that still holds something of it
## must load as if it never had: an unknown item or costume makes the save check refuse
## the whole profile or storage (Game._valid_item), so these entries are taken out right
## after a save is parsed, before any check (Game.parse_save_text: slots and backups,
## Game._decode_import: save codes, SharedStorage.read_file, SaveBackup.restore_all, the
## owner's tools). Nothing else is touched. Saves hold these for good (old backups and
## codes), so this stays.
##
## The server still takes saves with these ids and this record from older cached clients;
## hosting/accounts/tests/account.test.mjs holds MATS, PIECE and _KEYS against its lists.

## The festival's record in a profile, and its fields.
const KEY := "loyk"
const _KEYS := ["day", "n", "fl", "pts", "pg", "pgd", "pgg", "got"]
## Its jewel stacks (materials, krathongs, the costume's piece) and its costume.
const MATS: Array[String] = ["lk_leaf", "lk_lotus", "lk_candle", "lk_scale", "lk_k0", "lk_k1", "lk_k2", "lk_k3"]
const PIECE := "lk_piece"
const COSTUME := "loykrathong"
## Its flags (the pageant's winners, the Naga fought, the costume made an item) and achievements.
const FLAGS: Array[String] = ["lk_queen", "lk_king", "lk_naga", "cos_item_loykrathong"]
const ACHIEVEMENTS: Array[String] = ["t_lk_queen", "t_lk_king"]


static func is_old_item(item: Variant) -> bool:
	if not item is Dictionary or not item.get("id") is String:
		return false
	match item.get("kind"):
		"jewel": return MATS.has(item.id) or item.id == PIECE
		"costume": return item.id == COSTUME
	return false


## Takes the old items out of a list (a bag, a storage), the others in their order.
static func clean_items(list: Variant) -> void:
	if list is Array:
		for k in range(list.size() - 1, -1, -1):
			if is_old_item(list[k]):
				list.remove_at(k)


## Takes everything of the festival out of a parsed profile (any JSON, not checked yet).
static func clean_profile(data: Variant) -> void:
	if not data is Dictionary:
		return
	data.erase(KEY)
	clean_items(data.get("inv"))
	clean_items(data.get("storage"))
	var stall: Variant = data.get("stall")
	if stall is Dictionary and stall.get("lots") is Array:
		var lots: Array = stall.lots
		for k in range(lots.size() - 1, -1, -1):
			if lots[k] is Dictionary and is_old_item(lots[k].get("item")):
				lots.remove_at(k)
	var shop: Variant = data.get(RewardShop.KEY)
	if shop is Dictionary:
		if shop.get("own") is Array:
			while (shop.own as Array).has(COSTUME):
				(shop.own as Array).erase(COSTUME)
		if shop.get("cos") is String and shop.cos == COSTUME:
			shop["cos"] = ""
	var flags: Variant = data.get("flags")
	if flags is Dictionary:
		for flag in FLAGS:
			flags.erase(flag)
		var title: Variant = flags.get(Achievements.TITLE_FLAG)
		if (title is int or title is float) and Achievements.is_gone(int(title)):
			flags.erase(Achievements.TITLE_FLAG)
	var ach: Variant = data.get("ach")
	if ach is Dictionary:
		for id in ACHIEVEMENTS:
			ach.erase(id)
