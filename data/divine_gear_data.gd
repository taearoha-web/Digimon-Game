class_name DivineGearData
extends RefCounted
## Uploaded class collections, earned only in Lotus Sanctum. Keep their identity
## separate from the crafted Eclipse sets so old equipment and investments survive.
const COLLECTION := "lotus_200"
const STARS := 200
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots"]
const PREMIUM := 1.4
## Mythic gear carries four bonus lines (spread over hp, mp, crit, atk, def).
const MYTHIC_LINES := 4.0
const THEMES := {"warrior":"พันดาบเทวะ", "archer":"พฤกษาเทพ", "lancer":"มังกรเทพเพลิง", "mage":"นภาจักรวาล", "priest":"เซราฟิม", "summoner":"ราชินีผีเสื้อ", "defender":"ดาราจักรนิรันดร์", "assassin":"ราตรีสุริยคราส", "darklord":"จักรพรรดิอีกาทมิฬ", "bard":"คีตาสวรรค์", "muaythai":"มวยเทพอัคนี", "gunslinger":"ลำกล้องเทวะ"}
const PREFIXES := {"warrior":"ดาบ", "archer":"ธนู", "lancer":"หอก", "mage":"คทา", "priest":"คทา", "summoner":"โคม", "defender":"โล่", "assassin":"มีดคู่", "darklord":"คทา", "bard":"พิณ", "muaythai":"สนับมือ", "gunslinger":"ปืนคู่"}

static func is_item(value: Variant) -> bool:
	return value is Dictionary and value.get("collection", "") == COLLECTION

static func set_id(cls: String) -> String:
	return "divine_%s_200" % cls

static func set_label(cls: String) -> String:
	return "ชุดเทพ" + String(THEMES.get(cls, ""))

static func item_name(cls: String, slot: String) -> String:
	var prefix: String = PREFIXES.get(cls, "อาวุธ") if slot == "weapon" else {"armor":"ชุด", "helm":"มงกุฎ", "boots":"รองเท้า"}.get(slot, "")
	return prefix + String(THEMES.get(cls, ""))

static func look_of(item: Dictionary) -> String:
	var cls := String(item.get("star_class", item.get("class", "warrior")))
	var slot := String(item.get("slot", "weapon"))
	var kind: String = StarGearData.WEAPON_KIND.get(cls, "sword") if slot == "weapon" else slot
	return "divine_%s_%s_200" % [kind, cls]

## A piece's stats for one shared [param roll] (StarProgression.roll_of, 0.98-1.00):
## the top divine piece is stats_for(cls, slot, StarProgression.ROLL_MAX).
static func stats_for(cls: StringName, slot: String, roll: float) -> Dictionary:
	var stats: Dictionary = ItemData.tiered_stats(slot, ItemData.MAX_GEAR_LEVEL, 4, MYTHIC_LINES, roll)
	for key in stats:
		stats[key] = snappedf(float(stats[key]) * PREMIUM, 0.001) if key == "crit" else int(ceil(float(stats[key]) * PREMIUM))
	# And clearly above the best 200-star piece in every stat, whatever the roll.
	var top := StarProgression.top_stats(slot)
	for key in top:
		var floor_value := float(top[key]) * 1.1
		stats[key] = maxf(float(stats.get(key, 0)), snappedf(floor_value, 0.001)) if key == "crit" else maxi(int(stats.get(key, 0)), int(ceil(floor_value)))
	# Never left to luck: the slot's main stat clears the best roll any other
	# piece can reach (mythic Lv.300 with every bonus line on it) by 15%.
	var main := "atk" if slot == "weapon" else "def"
	stats[main] = maxi(int(stats.get(main, 0)), int(ceil(best_other_roll(slot) * 1.15)))
	if SetGearData.caster(String(cls)) and stats.has("atk"):
		stats["matk"] = stats.atk
		stats.erase("atk")
	if slot == "armor":
		match cls:
			&"warrior": stats.def += 200; stats.hp += 1000
			&"lancer": stats["atk"] = int(stats.get("atk", 0)) + 200; stats.hp += 600
			&"defender": stats.def += 80; stats.hp += 900
			&"assassin": stats["atk"] = int(stats.get("atk", 0)) + 220; stats["crit"] = float(stats.get("crit", 0)) + 0.04
			&"darklord": stats["atk"] = int(stats.get("atk", 0)) + 200; stats.hp += 700
			&"archer": stats["atk"] = int(stats.get("atk", 0)) + 240; stats["crit"] = float(stats.get("crit", 0)) + 0.03
			&"mage": stats["matk"] = int(stats.get("matk", 0)) + 240; stats["mp"] = int(stats.get("mp", 0)) + 1000
			&"priest": stats.hp += 1300; stats["mp"] = int(stats.get("mp", 0)) + 1000
			&"summoner": stats["matk"] = int(stats.get("matk", 0)) + 200; stats.hp += 800
			&"bard": stats["matk"] = int(stats.get("matk", 0)) + 200; stats.hp += 700
			&"muaythai": stats["atk"] = int(stats.get("atk", 0)) + 180; stats.hp += 900
			&"gunslinger": stats["matk"] = int(stats.get("matk", 0)) + 220; stats["crit"] = float(stats.get("crit", 0)) + 0.03
	return stats

static func item(cls: StringName, slot: String, rng: RandomNumberGenerator) -> Dictionary:
	if not THEMES.has(String(cls)) or not SLOTS.has(slot): return {}
	var result := ItemData.generate(300, cls, rng, 4, slot)
	result["stats"] = stats_for(cls, slot, StarProgression.roll_of(result))
	result.merge({"collection":COLLECTION, "star_tier":STARS, "star_class":String(cls), "class":String(cls),
		"star_set":set_id(String(cls)), "set":set_id(String(cls)), "name":item_name(String(cls), slot)}, true)
	result["look"] = look_of(result)
	return result

## The blacksmith's other way in (Game.upgrade_divine): the hero's own ★200 Eclipse piece
## (StarProgression.item(cls, 200, slot): ชุดดาวสุริยคราส, legendary or mythic) of a
## divine slot becomes this class's divine piece of that slot, its + (and lock) kept. Every
## try costs UPGRADE_COST, success or fail; a failed try leaves the piece as it was. The
## chance is UPGRADE_BASE at +0 and rises evenly with the piece's + to a sure success at
## +UPGRADE_SURE_PLUS (upgrade_chance). The world players upgrade the same way (WorldGear).
const UPGRADE_COST := {"purple": 10, "pink": 10, "chaos": 10}
const UPGRADE_BASE := 0.2
const UPGRADE_SURE_PLUS := 15
## The star tier an upgradable piece comes from (the Eclipse set).
const UPGRADE_FROM := 200


## The chance one try upgrades a piece at +[param plus]: 20% at +0, 100% from +15.
static func upgrade_chance(plus: int) -> float:
	return clampf(UPGRADE_BASE + float(maxi(plus, 0)) * (1.0 - UPGRADE_BASE) / float(UPGRADE_SURE_PLUS), 0.0, 1.0)


## Whether one try at [param chance] succeeds with [param roll] (0-1; a sure chance never misses).
static func upgrade_hits(chance: float, roll: float) -> bool:
	return chance >= 1.0 or roll < chance


## Why [param item] is no piece a hero of [param cls] can upgrade ("" when it is): an
## Eclipse (★200) piece of that class in a divine slot, not divine already.
static func upgrade_piece_problem(item: Variant, cls: String) -> String:
	if not item is Dictionary or String((item as Dictionary).get("kind", "")) != "equip":
		return "เลือกชิ้นชุดดาวสุริยคราส 200 ดาว"
	if is_item(item):
		return "ชิ้นนี้เป็นชุดประจำอาชีพอยู่แล้ว"
	if not SLOTS.has(String(item.get("slot", ""))):
		return "อัปเกรดได้เฉพาะอาวุธ เกราะ หมวก รองเท้า (ชุดประจำอาชีพไม่มีแหวน/สร้อย)"
	if int(item.get("star_tier", 0)) != UPGRADE_FROM:
		return "อัปเกรดได้เฉพาะชุดดาวสุริยคราส 200 ดาว"
	if not THEMES.has(cls) or String(item.get("star_class", "")) != cls:
		return "ใช้ได้เฉพาะชุดดาวสุริยคราสของอาชีพตัวเอง"
	return ""


static func can_upgrade(item: Variant, cls: String) -> bool:
	return upgrade_piece_problem(item, cls) == ""


## "เพชรม่วง 10 + เพชรชมพู 10 + เพชรชาออส 10".
static func upgrade_cost_text() -> String:
	var parts: PackedStringArray = []
	for id in UPGRADE_COST:
		parts.append("%s %d" % [ItemData.JEWELS[id].name, int(UPGRADE_COST[id])])
	return " + ".join(parts)


## The divine piece [param item] (an upgradable piece) becomes: a fresh class piece of its
## slot (rolled on [param rng]) with the old one's uid, + and lock, priced as the forge
## prices a + (12% a grade).
static func upgraded(old: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var cls := StringName(String(old.get("star_class", "")))
	var piece := item(cls, String(old.get("slot", "")), rng)
	if piece.is_empty():
		return {}
	var plus := clampi(int(old.get("plus", 0)), 0, ItemData.MAX_PLUS)
	piece["plus"] = plus
	for k in plus:
		piece["price"] = int(int(piece.price) * 1.12)
	if old.has("uid"):
		piece["uid"] = old.uid
	if ItemData.is_locked(old):
		piece[ItemData.LOCK_KEY] = true
	return piece


## What [param item] would become, for the forge's preview (a fixed roll: the real one is
## rolled on success).
static func upgrade_preview(old: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("divine_up|%s|%s" % [String(old.get("star_class", "")), String(old.get("slot", ""))])
	return upgraded(old, rng)


## Rare by design: 0.5% from an ordinary enemy, 4% from an elite and a 30%
## chance of one piece from the guardian boss.
const DROP_NORMAL := 0.005
const DROP_ELITE := 0.04
const DROP_BOSS := 0.30

## The highest main stat (attack on a weapon, defence elsewhere) that any
## non-divine piece can roll: Lv.300 mythic, top random roll, all four bonus
## lines on that stat. Mirrors ItemData.generate.
static func best_other_roll(slot: String) -> float:
	var power := ItemData.gear_power(ItemData.MAX_GEAR_LEVEL)
	var level := float(ItemData.MAX_GEAR_LEVEL)
	match slot:
		"weapon": return power * ItemData.rarity_mult(4, 0.22) * 1.08 + 4.0 * (power * 0.12 + 1.0)
		"armor": return power * 0.75 * ItemData.rarity_mult(4, 0.2) * 1.08 + 4.0 * (power * 0.1 + 1.0)
		"helm": return power * 0.4 * ItemData.rarity_mult(4, 0.2) + 4.0 * (power * 0.1 + 1.0)
		"boots": return power * 0.3 * ItemData.rarity_mult(4, 0.2) + 4.0 * (power * 0.1 + 1.0)
	return 0.0

static func drop_chance(elite: bool, boss := false) -> float:
	return DROP_BOSS if boss else (DROP_ELITE if elite else DROP_NORMAL)

## One own-class piece in a random slot when the roll succeeds. Keeping the
## selection here makes the actual field loot reproducible in QA.
static func drops(cls: StringName, boss: bool, elite: bool, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not THEMES.has(String(cls)): return out
	if rng.randf() >= SantaBox.gear(drop_chance(elite, boss)): return out
	out.append(item(cls, SLOTS[rng.randi() % SLOTS.size()], rng))
	return out
