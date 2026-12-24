class_name UnderworldData
extends RefCounted

const ID: StringName = &"underworld"
const TITLE := "ยมโลก"
const ENTRY_STAR := 500

const GEAR_STAR := 500
const CAMP_MIN := 300
const CAMP_MAX := 330
const BOSS_LEVEL := 350

const BOSS_RESPAWN := 600.0

const CAMP_COUNT := 3
const CAMP_RADIUS := 8.0
const LIVE_MONSTERS := 24

const BOSS_HP_TIMES := 2.5

const TUNING := [3.3, 2800.0, 0.92, 3050.0]
const LATE_HP := 6.0

const DIAMOND_DROP := {"purple": 0.6, "pink": 0.3, "chaos": 0.6}
const DIAMOND_STACK := [2, 3]

const BOSS_DIAMONDS := {"purple": 12, "pink": 6, "chaos": 12}
const BOSS_CORES := 3

const STAR500_TIMES := 3.0
const STAR500_DROP := Star500Gear.PIECE_CHANCE * STAR500_TIMES
const STAR500_BOSS := Star500Gear.BOSS_PIECE_CHANCE * STAR500_TIMES

const CHATUR_PATH := "res://data/chatur_gear_data.gd"
static var chatur_path := CHATUR_PATH

const CAMPS := [
	["ทุ่งโคมวิญญาณ", [&"hell_reaper"]],
	["ลานสุนัขนรก", [&"hell_hound"]],
	["ป่างิ้วหนาม", [&"hungry_preta"]],
	["ทุ่งกระทะทองแดง", [&"lava_spirit"]],
	["สุสานตรวนกระดูก", [&"bone_warden"]],
	["ด่านยมบาลหัวม้า", [&"horse_guard"]],
	["ด่านยมบาลหัววัว", [&"ox_guard"]],
	["ลานรอคำพิพากษา", [&"ox_guard", &"horse_guard", &"hell_reaper"]],
]


static func camp_levels(i: int, n: int) -> Array:
	var span := CAMP_MAX - CAMP_MIN - 8
	var low := CAMP_MIN + int(round(float(span) * float(i) / float(maxi(n - 1, 1))))
	return [low, mini(low + (8 if i == n - 1 else 6), CAMP_MAX)]


static func zone() -> Dictionary:
	var positions: Array = UnderworldArt.layout().camp_positions
	var camps: Array = []
	for i in CAMPS.size():
		camps.append({"name": CAMPS[i][0], "monsters": (CAMPS[i][1] as Array).duplicate(), "levels": camp_levels(i, CAMPS.size()),
			"pos": positions[i], "radius": CAMP_RADIUS, "count": CAMP_COUNT})
	return {"name": TITLE, "scene": "field", "theme": ID,
		"level": [100, 100], "music": ID, "ambience": &"fire", "weather": ID,
		"sky": Color("3a0a12"), "fog": Color("3c0d16"), "ambient": Color("b4a6dc"), "sun": Color("ffe8da"), "ground": Color("2a2230"),
		"sky_palette": [Color("0e0408"), Color("4a0c14"), Color("c8371e")], "sun_size": 0.0, "moon": true,
		"camps": camps,
		"boss": {"monster": UnderworldMonsters.BOSS, "level": BOSS_LEVEL, "respawn": BOSS_RESPAWN, "star": ENTRY_STAR,
			"helpers": [UnderworldMonsters.HELPER]},
		"star": ENTRY_STAR, "gear_star": GEAR_STAR, "divine_region": true, "world_boss": false,
		"endgame_loot": false, "underworld_loot": true,
		"jewel_drop": DIAMOND_DROP.duplicate(),
		"prev": &"town", "next": &""}


static func sign_text() -> String:
	return "%s • ดาว %d ขึ้นไป" % [TITLE, ENTRY_STAR]


static func _horn_name() -> String:
	return String(ItemData.JEWELS[MountData.mat_of("dark_steed")].name)


static func drop_text() -> String:
	return "%s 1%% · แหวน/สร้อย%s 1%% · ชุดดาว 500 %s%% · %s %s%% · เพชรม่วง เพชรชมพู เพชรชาออส · ของอีเวนต์ (บอส: %s %d ชิ้นแน่นอน · ชุดดาว 500 %d%%)" % [ChaturGear.CORE_NAME, ChaturGear.TAG, _pct(STAR500_DROP), _horn_name(), _pct(MountData.DROP), ChaturGear.CORE_NAME, BOSS_CORES, int(round(STAR500_BOSS * 100.0))]


static func sign_board() -> String:
	return "%s\nดรอป: %s 1%% · แหวน/สร้อย%s 1%% · ชุดดาว 500 %s%%\n%s %s%% · เพชรม่วง · เพชรชมพู · เพชรชาออส · ของอีเวนต์\nบอส: %s %d ชิ้นแน่นอน · ชุดดาว 500 %d%%" % [sign_text(), ChaturGear.CORE_NAME, ChaturGear.TAG, _pct(STAR500_DROP), _horn_name(), _pct(MountData.DROP), ChaturGear.CORE_NAME, BOSS_CORES, int(round(STAR500_BOSS * 100.0))]


static func _pct(chance: float) -> String:
	return String.num(chance * 100.0, 1).trim_suffix(".0")


static func warp_text() -> String:
	return "ดาว %d+ · มอนสเตอร์ระดับบอส Lv.%d–%d" % [ENTRY_STAR, CAMP_MIN, CAMP_MAX]


static func _chatur_script() -> Script:
	if not ResourceLoader.exists(chatur_path):
		return null
	var script := load(chatur_path) as Script
	if script == null:
		return null
	for m in script.get_script_method_list():
		if String(m.get("name", "")) == "kill_drops":
			return script
	return null


static func chatur_ready() -> bool:
	return _chatur_script() != null


static func chatur_drops(cls: StringName, roll: RandomNumberGenerator) -> Array:
	var script := _chatur_script()
	if script == null:
		return []
	var got: Variant = script.call("kill_drops", cls, roll)
	var out: Array = []
	if got is Array:
		for item in got:
			if item is Dictionary and is_chatur(item):
				out.append(item)
	return out


static func diamond_drops(boss: bool, fortune: float, rush: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	for id in DIAMOND_DROP:
		if boss:
			out.append(ItemData.jewel(String(id), SantaBox.jewel_n(int(BOSS_DIAMONDS[id]))))
		elif roll.randf() < SantaBox.jewel(float(DIAMOND_DROP[id]) * (1.0 + maxf(fortune, 0.0)) * rush):
			out.append(ItemData.jewel(String(id), roll.randi_range(int(DIAMOND_STACK[0]), int(DIAMOND_STACK[1]))))
	return out


static func kill_drops(cls: StringName, boss: bool, fortune: float, rush: float, roll: RandomNumberGenerator) -> Array:
	var out := diamond_drops(boss, fortune, rush, roll)
	if boss and ItemData.JEWELS.has(ChaturGear.CORE):
		out.append(ItemData.jewel(ChaturGear.CORE, SantaBox.jewel_n(BOSS_CORES)))
	out.append_array(chatur_drops(cls, roll))
	if roll.randf() < MountData.DROP * WorldEvents.drop_multiplier(WorldPresence.clock()):
		out.append(ItemData.jewel(MountData.mat_of("dark_steed")))
	var piece := star500_drop(cls, boss, roll)
	if not piece.is_empty():
		out.append(piece)
	return out


static func star500_drop(cls: StringName, boss: bool, roll: RandomNumberGenerator) -> Dictionary:
	if roll.randf() >= SantaBox.gear(STAR500_BOSS if boss else STAR500_DROP):
		return {}
	var for_class := StringName(cls)
	if not boss or roll.randf() >= Star500Gear.BOSS_OWN_CLASS:
		for_class = ItemData.drop_class(StringName(cls), roll)
	return Star500Gear.item(String(for_class), Star500Gear.roll_slot(roll))


static func is_star500(item: Dictionary) -> bool:
	return Star500Gear.is_item(item)


static func is_diamond(item: Dictionary) -> bool:
	return String(item.get("kind", "")) == "jewel" and DIAMOND_DROP.has(String(item.get("id", "")))


static func is_chatur(item: Dictionary) -> bool:
	if String(item.get("kind", "")) == "jewel":
		return String(item.get("id", "")) == ChaturGear.CORE
	return ChaturGear.is_item(item) and String(item.get("slot", "")) in ["ring", "amulet"]


static func is_event_item(item: Dictionary) -> bool:
	var id := String(item.get("id", ""))
	match String(item.get("kind", "")):
		"potion":
			return id == Candy.ID or id == "halloween"
		"jewel":
			return Christmas.is_own_id(id) or id.begins_with("lk_") or id.begins_with("wk")
	return false


static func is_allowed(item: Dictionary) -> bool:
	return is_diamond(item) or is_chatur(item) or is_star500(item) or is_event_item(item) or is_steed_horn(item)


static func is_steed_horn(item: Dictionary) -> bool:
	return String(item.get("kind", "")) == "jewel" and String(item.get("id", "")) == MountData.mat_of("dark_steed")


static func table() -> Dictionary:
	return {"diamonds": DIAMOND_DROP.duplicate(), "stack": DIAMOND_STACK.duplicate(), "boss_diamonds": BOSS_DIAMONDS.duplicate(), "star500": STAR500_DROP,
		"boss_cores": BOSS_CORES, "steed_horn": MountData.DROP, "core": ChaturGear.CORE_CHANCE, "ring": ChaturGear.RING_CHANCE, "amulet": ChaturGear.AMULET_CHANCE}
