class_name StatBuild
extends RefCounted
## What the stat points a player spends (profile "attrs": STR / INT / DEX / VIT, three a
## level and one a star past Lv.100 (points_for): 297 at Lv.100, 797 at ★500) do beyond the base formulas (HeroStats.compute), and what the
## gear asks of them (the owner's MU-style rule: "ใช้การอัพค่าเพื่อใส่ของ").
##
## Only the points the player spent count here, not the class's automatic growth per
## level or a job advancement's attributes: those are the same for everyone of a class,
## and the build is what makes two players of one class differ.
##
## 1. Every point gives a share (EFFECTS) on top of the flat stats it already gave, with
##    diminishing returns (effective): full up to 100 points, 60% from 100 to 200, 30%
##    past 200, so spreading points pays as well as piling them into one stat.
## 2. At 100, 200 and 300 points spent in one stat it unlocks that stat's ability (BREAKS).
##    Lv.100's 297 points reach 200 in one stat at most; ★500's 797 reach 300 in two
##    stats, or 200 in all four, never every ability: where they go is the build.
## 3. A piece of gear needs points spent (need): the weapon in the class's main stat,
##    the armour, helm and boots in VIT, the ring and amulet in the class's second stat.
##    More for a rarer piece, a higher level and every + of enhancement. A piece whose need
##    is not met cannot be put on, and one worn while the points fall short (after a
##    reset) gives nothing until they are back (HeroStats.gear_bonus).

const KEYS: Array[String] = ["str", "int", "dex", "vit"]
## Stat points: three a level (Game.STAT_POINTS_PER_LEVEL) and STAR_POINTS a star.
const STAR_POINTS := 1


## The stat points a hero of `level` and ★`stars` has earned.
static func points_for(level: int, stars: int) -> int:
	return Game.STAT_POINTS_PER_LEVEL * maxi(0, level - 1) + STAR_POINTS * clampi(stars, 0, Game.PARAGON_MAX)
const NAMES := {"str": "STR", "int": "INT", "dex": "DEX", "vit": "VIT"}

## Diminishing returns: [points from, share of each point past it].
const SOFT := [[0, 1.0], [100, 0.8], [200, 0.6]]

## Per effective point: stat -> {share key: amount}. The share keys are the ones
## HeroStats.compute adds up (bonus): atk, def, hp, mp, crit, haste, dodge, cdmg,
## pierce, guard, leech, cdr.
const EFFECTS := {
	"str": {"atk": 0.0008, "cdmg": 0.001},
	"int": {"cdr": 0.0006, "haste": 0.0006, "mp": 0.003},
	"dex": {"crit": 0.0003},
	"vit": {"hp": 0.0007, "guard": 0.0001},
}
const EFFECT_TEXT := {
	"str": "พลังโจมตี +0.06%% และดาเมจคริติคอล +0.1%% ต่อแต้ม",
	"int": "ลดคูลดาวน์ +0.03%%, ความเร็วสกิล +0.03%% และ MP +0.3%% ต่อแต้ม",
	"dex": "คริติคอล +0.03%% ต่อแต้ม",
	"vit": "HP สูงสุด +0.1%% และลดความเสียหาย +0.01%% ต่อแต้ม",
}

## The abilities: stat -> [[points, name, {share: amount}, Thai line], ...].
const BREAKS := {
	"str": [[100, "แรงปะทะ", {"pierce": 0.08}, "เจาะเกราะ 8%%"], [200, "พลังทำลายล้าง", {"cdmg": 0.2}, "ดาเมจคริติคอล +20%%"], [300, "ราชันย์พลัง", {"atk": 0.08}, "พลังโจมตี +8%%"]],
	"int": [[100, "สมาธิ", {"cdr": 0.05}, "ลดคูลดาวน์ 5%%"], [200, "จิตตื่นรู้", {"atk": 0.08}, "พลังโจมตี +8%%"], [300, "ปัญญาไร้ขอบ", {"cdr": 0.05, "haste": 0.03}, "ลดคูลดาวน์ 5%% และความเร็วสกิล +3%%"]],
	"dex": [[100, "ตาเหยี่ยว", {"crit": 0.05}, "คริติคอล +5%%"], [200, "ไร้เงา", {"haste": 0.06}, "ความเร็วสกิล +6%%"], [300, "เงาสายฟ้า", {"crit": 0.05, "cdmg": 0.1}, "คริติคอล +5%% และดาเมจคริติคอล +10%%"]],
	"vit": [[100, "หนังเหนียว", {"guard": 0.04}, "ลดความเสียหาย 4%%"], [200, "เลือดอมตะ", {"leech": 0.02}, "ดูดเลือด 2%% ของดาเมจที่ทำ"], [300, "กายาเหล็กไหล", {"hp": 0.12, "guard": 0.03}, "HP สูงสุด +12%% และลดความเสียหาย 3%%"]],
}

## Gear needs, per point of the piece's level (counted as need_level) and rarity
## (0 ธรรมดา .. 4 เทพนิยาย): [base, per rarity, per +].
## Tuned so Lv.100's best (เทพนิยาย +15) asks 73 + 38 + 23 = 134 of its 297 points:
## the rest is the player's own choice.
const NEED_WEAPON := [0.15, 0.1, 1.2]
const NEED_ARMOR := [0.03, 0.05, 1.0]
const NEED_JEWEL := [0.02, 0.03, 0.6]
const ARMOR_SLOTS: Array[String] = ["armor", "helm", "boots"]
const JEWEL_SLOTS: Array[String] = ["ring", "amulet"]
## A piece past Lv.100 (the stars' gear) counts as Lv.100 plus this share of the stars.
const STAR_LEVEL_SHARE := 0.04

## The first reset of the spent points is free; each later one costs gold.
const RESET_FREE_FLAG := "attr_reset_used"
const RESET_COST_BASE := 10000
const RESET_COST_PER_POINT := 200


## Points as they count after the diminishing returns.
static func effective(points: int) -> float:
	var p := float(maxi(points, 0))
	var out := 0.0
	for i in SOFT.size():
		var from := float(SOFT[i][0])
		var to := float(SOFT[i + 1][0]) if i + 1 < SOFT.size() else INF
		if p <= from:
			break
		out += (minf(p, to) - from) * float(SOFT[i][1])
	return out


## The points a profile spent: {str, int, dex, vit}.
static func spent(profile: Dictionary) -> Dictionary:
	var raw: Variant = profile.get("attrs", {})
	var out := {}
	for key in KEYS:
		out[key] = maxi(0, int((raw as Dictionary).get(key, 0))) if raw is Dictionary else 0
	return out


static func total_spent(profile: Dictionary) -> int:
	var n := 0
	var s := spent(profile)
	for key in KEYS:
		n += int(s[key])
	return n


## The abilities a profile has unlocked: [[stat, points, name, Thai line], ...].
static func unlocked(profile: Dictionary) -> Array:
	var out := []
	var s := spent(profile)
	for key in KEYS:
		for b in BREAKS[key]:
			if int(s[key]) >= int(b[0]):
				out.append([key, int(b[0]), String(b[1]), String(b[3]).replace("%%", "%")])
	return out


## The shares the spent points give: {atk, cdmg, cdr, haste, mp, crit, hp, guard, pierce, leech}.
static func bonus(profile: Dictionary) -> Dictionary:
	var out := {}
	var s := spent(profile)
	for key in KEYS:
		var eff := effective(int(s[key]))
		var fx: Dictionary = EFFECTS[key]
		for share in fx:
			out[share] = float(out.get(share, 0.0)) + float(fx[share]) * eff
		for b in BREAKS[key]:
			if int(s[key]) >= int(b[0]):
				for share in b[2]:
					out[share] = float(out.get(share, 0.0)) + float(b[2][share])
	return out


# --- Gear needs ------------------------------------------------------------------------

## The class's main and second stat at its job step.
static func main_stat(cls: Variant, adv := 0) -> String:
	return String(JobData.resolve(StringName(String(cls)), adv).main)


static func jewel_stat(cls: Variant, adv := 0) -> String:
	var data := JobData.resolve(StringName(String(cls)), adv)
	if data.has("sub") and String(data.sub) != "":
		return String(data.sub)
	return "vit" if String(data.main) == "dex" else "dex"


## The stat a slot asks for from a class ("" for the wings and anything else).
static func need_stat(slot: String, cls: Variant, adv := 0) -> String:
	if slot == "weapon":
		return main_stat(cls, adv)
	if slot in ARMOR_SLOTS:
		return "vit"
	if slot in JEWEL_SLOTS:
		return jewel_stat(cls, adv)
	return ""


static func need_level(level: int) -> float:
	return float(mini(level, Game.MAX_LEVEL)) + float(maxi(0, level - Game.MAX_LEVEL)) * STAR_LEVEL_SHARE


## What a piece asks of a class: {"stat": "str", "points": 125}, {} for none.
static func need(item: Dictionary, cls: Variant, adv := 0) -> Dictionary:
	if String(item.get("kind", "")) != "equip":
		return {}
	var slot := String(item.get("slot", ""))
	var stat := need_stat(slot, cls, adv)
	if stat == "":
		return {}
	var k: Array = NEED_WEAPON if slot == "weapon" else (NEED_ARMOR if slot in ARMOR_SLOTS else NEED_JEWEL)
	var rarity := clampi(int(item.get("rarity", 0)), 0, 4)
	var points := need_level(int(item.get("level", 1))) * (float(k[0]) + float(k[1]) * rarity) + float(k[2]) * float(maxi(0, int(item.get("plus", 0))))
	return {"stat": stat, "points": int(floor(points))}


## The points `profile` still lacks for `item` (0 when met). [param plus] overrides the
## piece's + (the forge's look ahead).
static func short_of(profile: Dictionary, item: Dictionary, plus := -1) -> int:
	var piece := item
	if plus >= 0:
		piece = item.duplicate()
		piece["plus"] = plus
	var n := need(piece, profile.get("class", ""), int(profile.get("adv", 0)))
	if n.is_empty():
		return 0
	return maxi(0, int(n.points) - int(spent(profile).get(String(n.stat), 0)))


static func meets(profile: Dictionary, item: Dictionary) -> bool:
	return short_of(profile, item) <= 0


## `profile` itself when every worn piece's need is met, else a copy whose "equip" holds
## only the pieces that work.
static func usable(profile: Dictionary) -> Dictionary:
	var equip: Variant = profile.get("equip")
	if not equip is Dictionary or (equip as Dictionary).is_empty():
		return profile
	var keep := {}
	var dropped := false
	for slot in equip:
		var item: Variant = equip[slot]
		if item is Dictionary and not meets(profile, item):
			dropped = true
		else:
			keep[slot] = item
	if not dropped:
		return profile
	var out := profile.duplicate()
	out["equip"] = keep
	return out


## "ต้องอัพ INT 42 (ขาดอีก 5 แต้ม)" / "ต้องอัพ INT 42 (ครบแล้ว)": a stat need and what
## `profile` still lacks for it (its own points put in, spent), read fresh each time the
## page is built, so every point put in shows at once.
static func need_line(stat: String, points: int, profile: Dictionary) -> String:
	var short := maxi(0, points - int(spent(profile).get(stat, 0)))
	return "ต้องอัพ %s %d (%s)" % [NAMES.get(stat, stat.to_upper()), points, ("ขาดอีก %d แต้ม" % short) if short > 0 else "ครบแล้ว"]


## "ต้องอัพ STR 125 (ขาดอีก 12 แต้ม)" for a piece (with what the viewer lacks), "" for none.
static func need_text(item: Dictionary, profile: Dictionary) -> String:
	if profile.is_empty() or not profile.has("class"):
		return ""
	var cls := ItemData.gear_class(item)
	var n := need(item, cls if cls != "" else String(profile["class"]), int(profile.get("adv", 0)) if cls == "" or cls == String(profile["class"]) else 0)
	if n.is_empty() or int(n.points) <= 0:
		return ""
	# Another class's piece: its need alone (this hero can't wear it anyway).
	if cls != "" and cls != String(profile["class"]):
		return "ต้องอัพ %s %d" % [NAMES[n.stat], int(n.points)]
	return need_line(String(n.stat), int(n.points), profile)


## The fewest points to put where for every worn piece (and `extra` pieces) to work:
## {stat: points still to spend}.
## missing_for plus the stat needs of the skill books the hero has read (SkillBook.need):
## what the stats tab asks for and attr_fill_for_gear fills.
static func missing_with_books(profile: Dictionary) -> Dictionary:
	var out := missing_for(profile)
	var books: Variant = profile.get("books")
	if not books is Dictionary:
		return out
	var cls := StringName(String(profile.get("class", "")))
	for id in books:
		var lack := SkillBook.lacks(profile, ClassData.find_skill(cls, String(id)))
		if lack > 0:
			var stat := String(SkillBook.need(ClassData.find_skill(cls, String(id)), cls, int(profile.get("adv", 0))).stat)
			out[stat] = maxi(int(out.get(stat, 0)), lack)
	return out


static func missing_for(profile: Dictionary, extra: Array = []) -> Dictionary:
	var want := {}
	var pieces: Array = []
	var equip: Variant = profile.get("equip", {})
	if equip is Dictionary:
		for slot in equip:
			pieces.append(equip[slot])
	pieces.append_array(extra)
	for item in pieces:
		if not item is Dictionary:
			continue
		var n := need(item, profile.get("class", ""), int(profile.get("adv", 0)))
		if n.is_empty():
			continue
		want[n.stat] = maxi(int(want.get(n.stat, 0)), int(n.points))
	var s := spent(profile)
	var out := {}
	for key in want:
		var lack := int(want[key]) - int(s[key])
		if lack > 0:
			out[key] = lack
	return out


# --- A world player's or companion's points ------------------------------------------

## The build styles of the world players and companions (style_of): what they put the
## points left after their gear's needs into, as weights over the stats ("main" is the
## class's main stat; a weight on a stat that is also the main one adds to it).
const STYLES := {
	"บุก": {"main": 0.75, "vit": 0.25},
	"ถึก": {"main": 0.35, "vit": 0.65},
	"คริ": {"main": 0.35, "dex": 0.45, "vit": 0.2},
	"ชำนาญ": {"main": 0.4, "int": 0.34, "vit": 0.26},
}
const STYLE_ORDER: Array[String] = ["บุก", "ถึก", "คริ", "ชำนาญ"]
const STYLE_PARTNER := {"dex": "str", "int": "dex"}


## A style from a name (the same name always the same style).
static func style_for_name(name: String) -> String:
	return STYLE_ORDER[absi(hash(name)) % STYLE_ORDER.size()]


## A companion's style by its class's role (Defender, healers and support): the Defender holds,
## the healers and support use their skills, the rest hit.
static func style_for_class(cls: Variant) -> String:
	match String(cls):
		"defender":
			return "ถึก"
		"priest", "bard", "summoner":
			return "ชำนาญ"
	return "บุก"


## `points` spent the way a player of `style` would: first what its worn gear needs
## (the weapon's, then the armour's, then the jewels', as far as the points go), then
## the rest by the style's weights. Deterministic.
static func ai_attrs(points: int, cls: Variant, adv: int, equip: Dictionary, style: String, level := 0) -> Dictionary:
	var attrs := {"str": 0, "int": 0, "dex": 0, "vit": 0}
	var left := maxi(0, points)
	# The skill books it has read by `level` ask their stats too (SkillBook.need): met
	# first like a player who wants every move of its kit.
	if level > 0:
		var books := SkillBook.needs_for(cls, adv, level)
		for stat in books:
			var put := mini(left, int(books[stat]))
			attrs[stat] = int(attrs[stat]) + put
			left -= put
	for slots in [["weapon"], ARMOR_SLOTS, JEWEL_SLOTS]:
		for slot in slots:
			var item: Variant = equip.get(slot)
			if not item is Dictionary:
				continue
			var n := need(item, cls, adv)
			if n.is_empty():
				continue
			var lack := mini(left, int(n.points) - int(attrs[n.stat]))
			if lack > 0:
				attrs[n.stat] = int(attrs[n.stat]) + lack
				left -= lack
	var weights: Dictionary = STYLES.get(style, STYLES["บุก"])
	var main := main_stat(cls, adv)
	var shares := {}
	for key in weights:
		var stat := main if key == "main" else String(key)
		# A style's own stat that is the class's main already (a DEX class's คริ, an INT
		# class's ชำนาญ) goes to its partner instead: STR's crit damage, DEX's crit.
		if key != "main" and stat == main and STYLE_PARTNER.has(stat):
			stat = String(STYLE_PARTNER[stat])
		shares[stat] = float(shares.get(stat, 0.0)) + float(weights[key])
	# Each stat gets its share of the whole points (gear needs counted in), never less
	# than what the gear already took; what the rounding leaves goes to the main stat.
	var target := {}
	var room := 0
	for stat in shares:
		var want := int(float(points) * float(shares[stat]))
		target[stat] = maxi(0, want - int(attrs[stat]))
		room += int(target[stat])
	var budget := left
	for stat in shares:
		var put := int(target[stat]) if room <= budget else int(float(budget) * float(target[stat]) / float(maxi(room, 1)))
		attrs[stat] = int(attrs[stat]) + put
		left -= put
	attrs[main] = int(attrs[main]) + maxi(0, left)
	return attrs
