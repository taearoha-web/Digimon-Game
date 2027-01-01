class_name SkillBook
extends RefCounted
## Skill books and use ranks (the owner's choice: MU-style books with stat needs, and
## skills that grow by being used).
##
## Books (ตำรา): every stage of a class's skill lines past FREE_LEVEL (a line's first
## move and each of its evolutions) is learnt from its own book, an item of kind KIND
## ({"kind": "book", "id": stage id, "class": class, "count": n}). The Skill Master sells
## the hero's own class's books (price), monsters drop books of any class (drop_for) and
## they trade and sell like any stack. Reading one needs the stage's level and job step,
## and the stat it asks (need); a learnt stage stays learnt (profile "books"
## {stage id: 1}), but it is only cast while its stat need is met, like gear.
## The line's first stages up to FREE_LEVEL and the star skills need no book.
##
## Use ranks (★1-5): a skill starts at ★1 once it can be cast; every cast that meets an
## enemy adds weight(skill) uses to its line ("skill_use" {rank id: [uses, worthy]});
## a cast against a boss or a monster at most WORTHY_GAP levels under the hero is also
## worthy. ★2 and ★3 ask for uses (USES), ★4 and ★5 for uses and worthy uses (WORTHY).

const KIND := "book"
const FREE_LEVEL := 5
## Price at the Skill Master: PRICE_BASE + PRICE_PER_LEVEL2 x level².
const PRICE_BASE := 500
const PRICE_PER_LEVEL2 := 20
const SELL_SHARE := 0.25
## Stat need of a stage, x its level (StatBuild.need_level: past Lv.100 counts little):
## a damage move asks the class's main stat; a fast move (fan, chain, three hits or more)
## of a STR class asks DEX; a support move asks INT (heals and other buffs) or VIT (guard
## buffs).
const NEED_MAIN := 0.6
const NEED_FAST := 0.35
const NEED_SUPPORT := 0.4
const GUARD_KEYS := ["def", "guard", "shield", "hp", "reflect", "dodge"]
## Uses needed for ★1..★5 (index = rank) and worthy uses among them.
const USES := [0, 0, 150, 500, 1200, 2500]
const WORTHY := [0, 0, 0, 0, 400, 1000]
## One use per USE_CD_UNIT seconds of the skill's cooldown (a 60 s star skill: 12).
const USE_CD_UNIT := 5.0
const WORTHY_GAP := 10
## Monsters drop a book at this chance a kill (Zone._drop_loot), bosses BOSS_DROP.
const DROP_CHANCE := 0.004
const BOSS_DROP := 0.08
## A drop is a book of a stage at most DROP_ABOVE levels over the monster and at most
## DROP_BELOW under it.
const DROP_ABOVE := 5
const DROP_BELOW := 25
## World players (WorldPlayers.skill_ranks): uses each bar skill gets a probe minute of
## progress, and the share of them that is worthy (they hunt at their level). A probe
## minute is about 1/0.3 real minutes of a player's play, half that under a candy (x2
## EXP): about 1.7 real minutes, at a hero's 4 casts a minute of one skill.
const AI_USES_PER_MINUTE := 6.0
const AI_WORTHY_SHARE := 0.6
const NAMES := {"str": "STR", "int": "INT", "dex": "DEX", "vit": "VIT"}


# --- Books ---------------------------------------------------------------------------

## Whether `skill` (a pool skill dict) is learnt from a book.
static func is_book(skill: Dictionary) -> bool:
	return skill.has("skill_line") and not skill.has("star") and int(skill.get("level", 1)) > FREE_LEVEL


## The book stages of class `cls`, line by line, first stage first.
static func stages(cls: Variant) -> Array:
	var c := StringName(String(cls))
	var out: Array = []
	if not ClassData.has_lines(c):
		return out
	for line in ClassData.line_ids(c):
		for stage in ClassData.line_stages(c, String(line)):
			if is_book(stage):
				out.append(stage)
	return out


static var _owner := {}


## The class a book stage id belongs to ("" for none).
static func class_of(id: String) -> String:
	if _owner.is_empty():
		for cls in ClassData.IDS:
			for stage in stages(cls):
				_owner[String(stage.id)] = String(cls)
	return String(_owner.get(id, ""))


## The stage dict of book `id` ({} for none).
static func stage(id: String) -> Dictionary:
	var cls := class_of(id)
	return ClassData.find_skill(StringName(cls), id) if cls != "" else {}


static func item(id: String, count := 1) -> Dictionary:
	return {"kind": KIND, "id": id, "class": class_of(id), "count": maxi(1, count)}


static func is_item(value: Variant) -> bool:
	return value is Dictionary and String((value as Dictionary).get("kind", "")) == KIND


## A saved book item: its id a book stage, its class that stage's, a count, nothing else.
static func valid_item(value: Variant) -> bool:
	if not is_item(value):
		return false
	var it: Dictionary = value
	for key in it:
		if key not in ["kind", "id", "class", "count", ItemData.LOCK_KEY]:
			return false
	if not it.get("id") is String or not it.get("class") is String:
		return false
	var c: Variant = it.get("count", 1)
	if not (c is int or (c is float and float(c) == floor(float(c)))) or int(c) < 1:
		return false
	return class_of(String(it.id)) != "" and class_of(String(it.id)) == String(it["class"])


static func name_of(value: Dictionary) -> String:
	return "ตำรา " + String(stage(String(value.get("id", ""))).get("name", "ที่หายไป"))


## "ตำราอาชีพ... · ต้องอัป STR 54 (ขาดอีก 5 แต้ม)" for the bag and the shops (the lack for
## the hero's own class's books).
static func desc_of(value: Dictionary) -> String:
	var s := stage(String(value.get("id", "")))
	if s.is_empty():
		return ""
	var cls := String(value.get("class", ""))
	# The hero's own class's book: its need at the hero's job step and what it still lacks.
	var own := Game.has_profile and String(Game.profile.get("class", "")) == cls
	var n := need(s, cls, int(Game.profile.get("adv", 0)) if own else 0)
	var cname := String(ClassData.CLASSES.get(StringName(cls), {}).get("name", cls))
	var text := "ตำราอาชีพ%s · เรียนท่า %s ได้ที่ Lv.%d" % [cname, String(s.name), int(s.level)]
	var tier := ClassData.skill_tier(s)
	if tier >= 2:
		text += " (%s)" % JobData.tier_name(StringName(cls), tier)
	if not n.is_empty():
		text += " · " + (StatBuild.need_line(String(n.stat), int(n.points), Game.profile) if own else "ต้องอัป %s %d" % [NAMES[n.stat], int(n.points)])
	return text


static func price(s: Dictionary) -> int:
	var lv := int(s.get("level", 1))
	return PRICE_BASE + PRICE_PER_LEVEL2 * lv * lv


static func sell_price(value: Dictionary) -> int:
	return int(round(float(price(stage(String(value.get("id", ""))))) * SELL_SHARE))


## What a stage asks of a hero of class `cls` at job step `adv`: {"stat", "points"}, {} for none.
static func need(s: Dictionary, cls: Variant, adv := 0) -> Dictionary:
	if not is_book(s):
		return {}
	var main := StatBuild.main_stat(cls, adv)
	var stat := main
	var k := NEED_MAIN
	var fx: Dictionary = s.get("fx", {}) if s.get("fx") is Dictionary else {}
	if float(s.get("mult", 0.0)) <= 0.0:
		k = NEED_SUPPORT
		stat = "int"
		var buff: Dictionary = fx.get("buff", {}) if fx.get("buff") is Dictionary else {}
		if not fx.has("heal"):
			for key in GUARD_KEYS:
				if buff.has(key):
					stat = "vit"
					break
		if stat == main:
			k = NEED_MAIN
	elif main == "str" and (String(s.get("shape", "")) in ["fan", "chain"] or int(s.get("hits", 1)) >= 3):
		stat = "dex"
		k = NEED_FAST
	return {"stat": stat, "points": int(floor(StatBuild.need_level(int(s.get("level", 1))) * k))}


## The points `profile` still lacks for stage `s` (0 when met or no need).
static func lacks(profile: Dictionary, s: Dictionary) -> int:
	if not is_book(s):
		return 0
	var n := _need_of(s, profile.get("class", ""), int(profile.get("adv", 0)))
	if n.is_empty():
		return 0
	var attrs: Variant = profile.get("attrs", {})
	return maxi(0, int(n.points) - (maxi(0, int((attrs as Dictionary).get(n.stat, 0))) if attrs is Dictionary else 0))


## need() of a stage of the class's own pool, kept (the HUD asks for every book of the bar
## many times a second); of any other dict it is worked out. Not to be changed by callers.
static func _need_of(s: Dictionary, cls: Variant, adv: int) -> Dictionary:
	var id := String(s.id)
	if not is_same(s, ClassData.find_skill(StringName(cls), id)):
		return need(s, cls, adv)
	var per: Dictionary = _needs.get_or_add(cls, {})
	var by: Dictionary = per.get_or_add(adv, {})
	var hit: Variant = by.get(id)
	if hit == null:
		hit = need(s, cls, adv)
		by[id] = hit
	return hit


## class -> job step -> stage id -> need().
static var _needs := {}


static func learned(profile: Dictionary, s: Dictionary) -> bool:
	if not is_book(s):
		return true
	var books: Variant = profile.get("books")
	return books is Dictionary and (books as Dictionary).has(String(s.id))


## The profile's learnt books, only its class's book stages.
static func clean_books(raw: Variant, cls: Variant) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	for id in raw:
		if id is String and class_of(String(id)) == String(cls):
			out[String(id)] = 1
	return out


## "ต้องอ่านตำรา X" / "ต้องอัป INT 40 (มี 12)" for a stage the hero can't cast, "".
static func lock_text(profile: Dictionary, s: Dictionary) -> String:
	if not learned(profile, s):
		return "ต้องอ่าน%s (ซื้อที่ปรมาจารย์สกิล หรือดรอปจากมอน)" % name_of({"id": String(s.id)})
	var short := lacks(profile, s)
	if short > 0:
		var n := need(s, profile.get("class", ""), int(profile.get("adv", 0)))
		return StatBuild.need_line(String(n.stat), int(n.points), profile)
	return ""


## The most of each stat the stages a hero of `cls` at `level` / job step `adv` knows ask
## for: {stat: points} (world players and companions meet them, StatBuild.ai_attrs).
static func needs_for(cls: Variant, adv: int, level: int) -> Dictionary:
	var out := {}
	var tier := ClassData.tier_of(StringName(String(cls)), adv)
	for s in stages(cls):
		if int(s.level) <= level and ClassData.skill_tier(s) <= tier:
			var n := need(s, cls, adv)
			if not n.is_empty():
				out[n.stat] = maxi(int(out.get(n.stat, 0)), int(n.points))
	return out


## The book a kill of a level-`level` monster drops ({} for none this roll): any class's
## stage of a level in [level - DROP_BELOW, level + DROP_ABOVE].
static func drop_for(level: int, boss: bool, rng: RandomNumberGenerator, luck := 1.0) -> Dictionary:
	if rng.randf() >= (BOSS_DROP if boss else DROP_CHANCE) * luck:
		return {}
	var pool: Array = []
	for cls in ClassData.IDS:
		for s in stages(cls):
			if int(s.level) <= level + DROP_ABOVE and int(s.level) >= level - DROP_BELOW:
				pool.append(String(s.id))
	if pool.is_empty():
		return {}
	return item(String(pool[rng.randi() % pool.size()]))


static var _levels := {}

## Whether a level-`level` monster has a book to drop (drop_for's pool): none is written
## for the levels of the last ★ fields.
static func drops_at(level: int) -> bool:
	if _levels.is_empty():
		for cls in ClassData.IDS:
			for s in stages(cls):
				_levels[int(s.level)] = true
	return _levels.keys().any(func(l): return l <= level + DROP_ABOVE and l >= level - DROP_BELOW)


# --- Use ranks -----------------------------------------------------------------------

## Uses one cast of `skill` adds: one per USE_CD_UNIT seconds of its cooldown.
static func weight(skill: Dictionary) -> int:
	return maxi(1, int(round(float(skill.get("cd", 0.0)) / USE_CD_UNIT)))


static func rank_of(uses: int, worthy: int) -> int:
	var rank := 1
	for r in range(2, SkillRank.MAX + 1):
		if uses >= int(USES[r]) and worthy >= int(WORTHY[r]):
			rank = r
	return rank


## The profile's uses ({rank id: [uses, worthy]}): ints, worthy within uses.
static func clean_uses(raw: Variant) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	for id in raw:
		var v: Variant = raw[id]
		if not id is String or not v is Array or (v as Array).size() != 2:
			continue
		if not (v[0] is int or v[0] is float) or not (v[1] is int or v[1] is float):
			continue
		var u := maxi(0, int(v[0]))
		out[String(id)] = [u, clampi(int(v[1]), 0, u)]
	return out


## The ranks the uses give ({rank id: rank}).
static func ranks_from(uses: Dictionary) -> Dictionary:
	var out := {}
	for id in uses:
		out[id] = rank_of(int(uses[id][0]), int(uses[id][1]))
	return out


## "★2 → ★3: ใช้ 230/500" / "★4 → ★5: ใช้ 1,800/2,500 · ตีบอส/มอนเลเวลใกล้ 420/1,000" / "★5 เต็มแล้ว".
static func progress_text(uses: int, worthy: int) -> String:
	var rank := rank_of(uses, worthy)
	if rank >= SkillRank.MAX:
		return "★5 เต็มแล้ว"
	var text := "★%d → ★%d: ใช้ %d/%d ครั้ง" % [rank, rank + 1, mini(uses, int(USES[rank + 1])), int(USES[rank + 1])]
	if int(WORTHY[rank + 1]) > 0:
		text += " · ตีบอสหรือมอนเลเวลใกล้ตัว %d/%d" % [mini(worthy, int(WORTHY[rank + 1])), int(WORTHY[rank + 1])]
	return text


## Whether a cast at `target` counts toward ★4-5: a boss, or a monster at most WORTHY_GAP
## levels under the hero (past Lv.100 counted as Lv.100), or another fighter.
static func worthy(hero_level: int, target_level: int, boss: bool) -> bool:
	return boss or target_level >= mini(hero_level, Game.MAX_LEVEL) - WORTHY_GAP
