class_name HeroStats
extends RefCounted
## Derived stats from a profile (level, attributes, equipment) and its buffs.

const MOVE_SPEED := 5.4
## Each +1 of enhancement adds this share of the item's stats (+50% at +10).
const PLUS_BONUS := 0.05
## Crit chance: every class starts at BASE_CRIT (archer and assassin at their
## class "base_crit"); DEX, gear, job advancement, passives, star points and
## buffs add to it, up to 100%.
const MAX_CRIT := 1.0
const BASE_CRIT := 0.10
const CRIT_PER_DEX := 0.00025
## Items carry crit as a rating (the values they have always stored); this share
## of it is crit chance, so a full +10 set of the best gear gives about 30%.
## Socketed topaz gems count in full.
const GEAR_CRIT_SCALE := 0.2
const CRIT_DAMAGE := 1.6
## Dodge from DEX, passives and buffs stops here (the hero's and a faithful AI's alike).
const MAX_DODGE := 0.35
## Skill damage relative to the authored multipliers. Measured with
## tests/tools/balance_probe.tscn: at 1.0 the strongest skill one-shot a
## normal monster on every field (100-230% of its HP); at 0.4 it takes 2-3
## casts while basic attacks keep their pace.
const SKILL_POWER := 0.4
## DEX makes skills and attacks quicker with diminishing returns: the haste
## approaches MAX_HASTE, half of it at HASTE_HALF_DEX (about 13% at 130 DEX, 27%
## at 600). Star points add on top, up to MAX_HASTE.
const HASTE_HALF_DEX := 280.0
const MAX_HASTE := 0.4


static func exp_to_next(level: int) -> int:
	return int(36.0 * pow(float(level), 1.6))


## Past Lv.100 every star asks this much more than a Lv.100 level did (the climb to
## ★200 is the long farm), and 2% more per star already reached.
const STAR_EXP := 1.5
## Per star already reached, as a share of the ★0 cost: 2% up to ★200, then 4%
## from ★200 to ★300 (STAR_STEEP_FROM), so the last hundred stars keep getting
## harder: ★200 costs 5x the ★0 star, ★250 7x, ★299 about 9x, and ★200 -> ★300
## asks about 1.17x the EXP of the whole ★0 -> ★200 climb.
const STAR_GROWTH := 0.02
const STAR_STEEP_FROM := 200
const STAR_STEEP_GROWTH := 0.02


## Past ★300 (STAR_SPECIAL_FROM, the stars of the special pool, Game.SPECIAL_STATS) every
## star asks STAR_SPECIAL_MULT times the curve's continuation: ★300 costs about 13.5x the
## ★0 star, ★499 about 27x, and ★300 -> ★500 asks about 3x the EXP of the whole
## ★0 -> ★300 climb (the long goal of the endgame, festivals or not).
const STAR_SPECIAL_FROM := 300
const STAR_SPECIAL_MULT := 1.5


## EXP from star `star` to the next (★0 -> ★1 is `star` 0).
static func star_need(star: int) -> int:
	var growth := STAR_GROWTH * float(star) + STAR_STEEP_GROWTH * float(maxi(0, star - STAR_STEEP_FROM))
	var need := float(exp_to_next(100)) * STAR_EXP * (1.0 + growth)
	if star >= STAR_SPECIAL_FROM:
		need *= STAR_SPECIAL_MULT
	return int(need)


## The whole outfit enhanced (the owner's rule): when the armour, the helm and the boots
## are all at +N or more (the lowest of the three counts), DEF and max HP grow by
## OUTFIT_PLUS_BONUS[N]: +10 10%, +11 15%, +12 20%, +13 25%, +14 30%, +15 50%.
const OUTFIT_SLOTS: Array[String] = ["armor", "helm", "boots"]
const OUTFIT_PLUS_BONUS := {10: 0.10, 11: 0.15, 12: 0.20, 13: 0.25, 14: 0.30, 15: 0.50}


## The lowest + among the armour, the helm and the boots (0 when one is missing).
static func outfit_plus(equip: Dictionary) -> int:
	var low := 1 << 20
	for slot in OUTFIT_SLOTS:
		var item: Variant = equip.get(slot)
		low = mini(low, int((item as Dictionary).get("plus", 0)) if item is Dictionary else 0)
	return low


## The DEF / max HP share the outfit's + gives (0 below +10).
static func outfit_bonus(equip: Dictionary) -> float:
	return float(OUTFIT_PLUS_BONUS.get(mini(outfit_plus(equip), 15), 0.0))


## Attributes = class base + automatic growth per level + points the player spent.
static func attributes(profile: Dictionary) -> Dictionary:
	var data := ClassData.get_class_data(StringName(profile["class"]))
	var level: int = profile["level"]
	var result := {}
	var advance := JobData.attr_bonus(StringName(profile["class"]), int(profile.get("adv", 0)))
	for key in ["str", "int", "dex", "vit"]:
		result[key] = int(data.base[key]) + int(data.gain[key]) * (level - 1) + int(profile["attrs"].get(key, 0)) + int(advance[key])
	return result


## Physical and magic attack are kept apart (the owner's rule): a magic class (its
## main stat INT: mage, priest, summoner, bard) fights with magic attack only, every
## other class with physical attack only, so nothing counts twice.
static func magic_class(cls: StringName, adv := 0) -> bool:
	return String(JobData.resolve(cls, adv).main) == "int"


## Whether the profile's hero is a magic class (false without a class).
static func is_magic(profile: Dictionary) -> bool:
	return profile.has("class") and magic_class(StringName(profile["class"]), int(profile.get("adv", 0)))


## Which attack an item's attack line gives its wearer: "atk" / "matk", "" for none.
## A physical class takes the atk line only (a matk line does nothing for it). A magic
## class takes the matk line; an item with no matk line (generic gear every class wears:
## weapons, rings, ★ pieces, boss loot) gives it its atk as magic attack, while on an
## item with both lines (the Legendary Guild Wings) the atk line does nothing for it.
static func offence_key(stats: Dictionary, key: String, magic: bool) -> String:
	if key == "matk":
		return "matk" if magic else ""
	if key == "atk" and magic:
		return "" if stats.has("matk") else "matk"
	return key


## The gem stats that work for the wearer: ruby (atk) for physical classes only,
## sapphire (matk) raises a magic class's attack (and everyone's MP, in compute).
static func gem_works(stat: String, magic: bool) -> bool:
	return not (stat == "atk" and magic)


static func gear_bonus(profile: Dictionary) -> Dictionary:
	var total := {"atk": 0.0, "def": 0.0, "hp": 0.0, "mp": 0.0, "crit": 0.0, "matk": 0.0}
	var magic := is_magic(profile)
	var gems := {}
	var gem_count := {}
	var sets := {}
	for slot in profile["equip"]:
		var item: Dictionary = profile["equip"][slot]
		# A piece whose stat need is not met (StatBuild.need) gives nothing.
		if not StatBuild.meets(profile, item):
			continue
		var boost := 1.0 + PLUS_BONUS * float(item.get("plus", 0))
		var item_stats: Dictionary = item.get("stats", {})
		for key in item_stats:
			var into := offence_key(item_stats, String(key), magic)
			if into != "":
				total[into] = total.get(into, 0.0) + float(item_stats[key]) * (boost if key != "crit" else (1.0 + 0.04 * float(item.get("plus", 0))) * GEAR_CRIT_SCALE)
		var ring := 1.0 + ItemData.GEM_RESONANCE if ItemData.resonates(item) else 1.0
		for gem_id in item.get("gems", []):
			var info := ItemData.gem_info({"id": gem_id})
			if not gem_works(String(info.stat), magic):
				continue
			gems[info.stat] = float(gems.get(info.stat, 0.0)) + float(info.value) * ring
			gem_count[info.type] = int(gem_count.get(info.type, 0)) + 1
		var set_id := str(item.get("set", ""))
		if set_id != "":
			sets[set_id] = int(sets.get(set_id, 0)) + 1
			sets["%s_level" % set_id] = int(item.get("level", 1))
	for set_id in sets:
		if set_id.ends_with("_level"):
			continue
		var count: int = sets[set_id]
		var level: int = sets["%s_level" % set_id]
		if count >= 2:
			total.hp += 15.0 * level
		if count >= 3:
			total["matk" if magic else "atk"] += 3.0 * level
		if count >= 4:
			total.def += 2.0 * level
			total.crit += 0.03
	total["atk"] = int(total.atk)
	total["def"] = int(total.def)
	total["hp"] = int(total.hp)
	total["mp"] = int(total.mp)
	total["matk"] = int(total.matk)
	# Gem shares (ItemData.GEMS) and the set of 12 of one stat gem.
	total["gems"] = gems
	var gem_set := ""
	for type in ItemData.STAT_GEMS:
		# Rubies give a magic class nothing, their set included.
		if type == "ruby" and magic:
			continue
		if int(gem_count.get(type, 0)) >= ItemData.GEM_SET_COUNT:
			gem_set = type
	total["gem_set"] = gem_set
	# The 250-star class set (SetGearData.BONUS): pieces of the hero's own class.
	total["set_gear"] = SetGearData.worn_count(profile["equip"], String(profile.get("class", "")))
	return total


## The 2/4/6 piece bonus of the hero's 250-star class set: {hp, atk, def, crit, crit_dmg} shares.
static func set_gear_bonus(profile: Dictionary) -> Dictionary:
	return SetGearData.bonus(SetGearData.worn_count(profile.get("equip", {}), String(profile.get("class", ""))))


## Sum of the always-on passive skills (rank 1 once unlocked, up to 5 stars).
static func passive_bonus(profile: Dictionary) -> Dictionary:
	# hit_heal / combo: the Muay Thai fighter's passives (MuayThai): a share of damage
	# dealt healed back, seconds added to the combo window.
	var total := {"atk": 0.0, "def": 0.0, "hp": 0.0, "mp": 0.0, "crit": 0.0, "speed": 0.0, "dodge": 0.0, "hit_heal": 0.0, "combo": 0.0}
	var level: int = profile["level"]
	for passive in ClassData.passives(StringName(profile["class"])):
		if level < int(passive.level) or ClassData.skill_tier(passive) > ClassData.tier_of(StringName(profile["class"]), int(profile.get("adv", 0))):
			continue
		var rank := maxi(1, int(profile.get("skills", {}).get(passive.id, 0)))
		for key in passive.bonus:
			total[key] += float(passive.bonus[key]) * rank
	return total


## How many pieces of each set are worn: { set_id: count }.
static func set_counts(profile: Dictionary) -> Dictionary:
	var counts := {}
	for slot in profile["equip"]:
		var set_id := str(profile["equip"][slot].get("set", ""))
		if set_id != "":
			counts[set_id] = int(counts.get(set_id, 0)) + 1
	return counts


## buffs: { atk, def, speed, crit } fractions (0.3 = +30%).
## Gem set abilities applied in combat (Hero): ruby +25% ATK under 30% HP, amethyst +20%
## DEF under 50% HP. Topaz's +5% crit is in compute.
const GEM_SET_FURY := 0.25
const GEM_SET_BULWARK := 0.2
const GEM_SET_HAWK := 0.05
## Caps on the special gems' totals.
const MAX_LIFESTEAL := 0.1
const MAX_CDR := 0.3
const MAX_FORTUNE := 0.5
## Onyx crit damage on top of CRIT_DAMAGE (1.6): at most +0.6, crits up to x2.2.
const MAX_CRIT_DMG := 0.6
## The special star pool (★301-★500, Game.SPECIAL_STATS): key: [name, share per point,
## max points, Thai line]. 5 x 40 points = the 200 stars past ★300. They add on top of
## the gems' capped parts: cdmg to crit_dmg, leech to lifesteal, cdr to cdr; pierce is
## the share of the target's DEF ignored (ClassRoles.pierced) and guard a cut of the
## damage taken that counts with the guard buffs under their 45% (BuffBook.absorb).
const SPECIAL_STATS := {
	"cdmg": ["ดาเมจคริติคอล", 0.005, 40, "ดาเมจคริติคอล +0.5%% ต่อแต้ม (สูงสุด +20%%)"],
	"pierce": ["เจาะเกราะ", 0.005, 40, "ไม่สนพลังป้องกันของเป้าหมาย 0.5%% ต่อแต้ม (สูงสุด 20%%)"],
	"guard": ["ลดความเสียหาย", 0.0015, 40, "รับดาเมจลดลง 0.15%% ต่อแต้ม (สูงสุด 6%%, รวมทุกแหล่งไม่เกิน 45%%)"],
	"leech": ["ดูดเลือด", 0.0005, 40, "ดูดเลือด 0.05%% ของดาเมจที่ทำ ต่อแต้ม (สูงสุด 2%%)"],
	"cdr": ["ลดคูลดาวน์", 0.001, 40, "คูลดาวน์สกิลสั้นลง 0.1%% ต่อแต้ม (สูงสุด 4%%)"],
}


## The shares of the star tree and the spent stat points together ({atk, def, hp, mp,
## crit, haste, dodge, cdmg, pierce, guard, leech, cdr}; a key missing is 0).
static func extra_shares(profile: Dictionary) -> Dictionary:
	var out := StarTree.bonus(profile)
	var build := StatBuild.bonus(profile)
	for key in build:
		out[key] = float(out.get(key, 0.0)) + float(build[key])
	return out


## The special shares of a profile: {cdmg, pierce, guard, leech, cdr} (0 without).
static func special_bonus(profile: Dictionary) -> Dictionary:
	var ext := extra_shares(profile)
	var out := {}
	for key in SPECIAL_STATS:
		out[key] = float(ext.get(key, 0.0))
	return out


static func compute(profile: Dictionary, buffs := {}) -> Dictionary:
	# Worn pieces whose stat need is not met (StatBuild.need) count as not worn: no
	# stats, no set, no gems, no signature line.
	profile = StatBuild.usable(profile)
	var data := JobData.resolve(StringName(profile["class"]), int(profile.get("adv", 0)))
	var level: int = profile["level"]
	var attrs := attributes(profile)
	var gear := gear_bonus(profile)
	var passive := passive_bonus(profile)
	# The shares of the star tree (StarTree) and of the spent stat points (StatBuild).
	var ext := extra_shares(profile)
	var spec := ext
	var main_stat: int = attrs[data.main]
	var sub_stat: float = float(attrs[data.sub]) * 0.5 if data.has("sub") else 0.0
	var gems: Dictionary = gear.get("gems", {})
	var magic := String(data.main) == "int"
	# Physical and magic attack apart (magic_class): a physical class's attack is its
	# gear atk times its rubies, a magic class's its gear matk times its sapphires (the
	# sapphire also raises everyone's MP, below). Before the split a caster added both.
	var gem_atk := 1.0 + float(gems.get("matk" if magic else "atk", 0.0))
	var atk := (float(main_stat) * 1.0 + sub_stat + level * 1.5 + float(gear.matk if magic else gear.atk)) * (1.0 + float(buffs.get("atk", 0.0))) * float(data.get("atk_mult", 1.0)) * (1.0 + float(passive.atk)) * (1.0 + float(ext.get("atk", 0.0))) * gem_atk
	var def := (float(attrs.vit) * 0.9 + level * 1.0 + float(gear.def)) * (1.0 + float(buffs.get("def", 0.0))) * float(data.get("def_mult", 1.0)) * (1.0 + float(passive.def)) * (1.0 + float(ext.get("def", 0.0))) * (1.0 + float(gems.get("def", 0.0)))
	var gem_set := String(gear.get("gem_set", ""))
	# The active mount's bonus (MountData.bonus) counts ridden or not.
	var ride := mount_bonus(profile)
	atk *= 1.0 + float(ride.get("atk", 0.0))
	def *= 1.0 + float(ride.get("def", 0.0))
	# The whole outfit enhanced (armour, helm and boots all at +10 or more): DEF and max HP.
	var outfit := outfit_bonus(profile.get("equip", {}) as Dictionary)
	def *= 1.0 + outfit
	var set_bonus := SetGearData.bonus(int(gear.get("set_gear", 0)))
	atk *= 1.0 + float(set_bonus.get("atk", 0.0))
	def *= 1.0 + float(set_bonus.get("def", 0.0))
	# The Legendary Guild Wings' aura (LegendWings.AURA): the wearer's every stat; the party
	# near the wearer gets it through its buffs (Hero.refresh_stats, Companion).
	var aura := 1.0 + (LegendWings.AURA if LegendWings.worn(profile) else 0.0)
	atk *= aura
	def *= aura
	var out := {
		"legend_aura": aura > 1.0,
		"set_gear": int(gear.get("set_gear", 0)),
		"crit_dmg": minf(float(gems.get("crit_dmg", 0.0)), MAX_CRIT_DMG) + float(set_bonus.get("crit_dmg", 0.0)) + float(spec.get("cdmg", 0.0)),
		"lifesteal": minf(float(gems.get("lifesteal", 0.0)), MAX_LIFESTEAL) + float(spec.get("leech", 0.0)),
		"cdr": minf(float(gems.get("cdr", 0.0)), MAX_CDR) + float(spec.get("cdr", 0.0)),
		"pierce": float(spec.get("pierce", 0.0)),
		"guard": float(spec.get("guard", 0.0)),
		"fortune": minf(float(gems.get("fortune", 0.0)), MAX_FORTUNE),
		"gem_set": gem_set,
		"attrs": attrs,
		"hit_heal": float(passive.hit_heal),
		"combo_secs": float(passive.combo),
		"max_hp": int(((40.0 + attrs.vit * 5.0 + level * 8.0) * float(data.hp_mult) * (1.0 + float(passive.hp)) * (1.0 + float(ext.get("hp", 0.0))) + float(gear.hp)) * (1.0 + float(gems.get("hp", 0.0))) * (1.0 + float(ride.get("hp", 0.0))) * (1.0 + float(set_bonus.get("hp", 0.0))) * (1.0 + outfit) * (1.0 + float(buffs.get("hp", 0.0))) * aura),
		"max_mp": int(((20.0 + attrs.int * 3.0 + level * 3.0) * float(data.mp_mult) * (1.0 + float(passive.mp)) + float(gear.mp)) * (1.0 + float(gems.get("matk", 0.0))) * (1.0 + float(ext.get("mp", 0.0))) * aura),
		"atk": atk,
		"def": def,
		"crit": clampf((float(data.get("base_crit", BASE_CRIT)) + attrs.dex * CRIT_PER_DEX + float(gear.crit) + float(gems.get("crit", 0.0)) + (GEM_SET_HAWK if gem_set == "topaz" else 0.0) + float(buffs.get("crit", 0.0)) + float(data.get("crit_bonus", 0.0)) + float(passive.crit) + float(ext.get("crit", 0.0)) + float(ride.get("crit", 0.0)) + float(set_bonus.get("crit", 0.0))) * aura, 0.0, MAX_CRIT),
		"speed": MOVE_SPEED * (1.0 + float(buffs.get("speed", 0.0)) + float(data.get("speed_bonus", 0.0)) + float(passive.speed)),
		"dodge": clampf(attrs.dex * 0.0012 + float(passive.dodge) + float(buffs.get("dodge",0.0)) + float(ext.get("dodge", 0.0)), 0.0, MAX_DODGE),
		"haste": clampf(MAX_HASTE * float(attrs.dex) / (float(attrs.dex) + HASTE_HALF_DEX) + float(ext.get("haste", 0.0)), 0.0, MAX_HASTE),
	}
	# The Dragon God weapon's own line for the class (DragonGearData.SIGNATURE), then the
	# ★500 set's 2/4/6/7 piece bonus (Star500Gear.BONUS).
	return Star500Gear.apply_bonus(DragonGearData.apply_signature(out, profile), profile)


## Stat shares of the profile's active mount at its level (MountData.bonus; {} with none).
static func mount_bonus(profile: Dictionary) -> Dictionary:
	var id: Variant = profile.get("mount", "")
	var levels: Variant = profile.get("mounts", {})
	if not id is String or not levels is Dictionary:
		return {}
	return MountData.bonus(id, int(levels.get(id, 0)))


## Damage after the target's defence: 100 / (100 + def).
static func mitigate(raw: float, defence: float) -> float:
	return raw * 100.0 / (100.0 + maxf(defence, 0.0))


## Burn / poison / bleed per second a skill leaves: its share of attack per
## second, reduced by the target's defence like the hit itself.
static func burn_dps(atk: float, per_second: float, defence: float) -> float:
	return mitigate(atk * per_second, defence)
