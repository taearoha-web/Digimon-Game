class_name DungeonPay
extends RefCounted
## What the daily dungeons (RaidData, DungeonData) pay at each stage of a hero, from
## MapPlan.OPEN_UNIX on: coins and EXP measured against hunting the map that suits the hero
## (MapPlan.best_for, at WorldGear's kills a minute) for the minutes a run takes, and the
## goods of the stage: what a hero of these stars forges with. Runs are limited a day, so one
## pays more than the same minutes of hunting. The goods are never
## fewer than before (RaidData / DungeonData merge these with their old tables, the higher
## counts); the coins stop at COIN_TOP.
##
## A goods table is {id: amount}: an ItemData.JEWELS id, "gear" (a piece of the stage for the
## hero's own class) or "book" (a skill book of its class). An amount's fraction is a chance:
## 1.5 is one, and every second time another.

## The stages: [id, the level it starts at, the stars, its name].
const STAGES := [
	["level", 30, 0, "Lv.30–99"],
	["star", 100, 1, "★1–199"],
	["divine", 100, 200, "★200–299"],
	["heaven", 100, 300, "★300–499"],
	["chatur", 100, 500, "★500"],
]


static func open(t := -1.0) -> bool:
	return MapPlan.open(t if t >= 0.0 else WorldPresence.clock())


## The stage (index in STAGES) of a hero.
static func stage_of(level: int, stars: int) -> int:
	var out := 0
	for i in STAGES.size():
		if level >= int(STAGES[i][1]) and stars >= int(STAGES[i][2]):
			out = i
	return out


static func stage_name(stage: int) -> String:
	return String(STAGES[clampi(stage, 0, STAGES.size() - 1)][3])


static var _per_kill := {}


## {gold, exp} that `minutes` of hunting the map that suits the hero bring in: its camps'
## monsters' own coins and EXP (no drops, no boss, no event).
static func hunt(level: int, stars: int, minutes: float) -> Dictionary:
	var id := MapPlan.best_for(level, stars)
	if not _per_kill.has(id):
		var zone := ZoneData.get_zone(id)
		var gold := 0.0
		var xp := 0.0
		var n := 0
		for camp in zone.get("camps", []):
			var band: Array = camp.get("levels", zone.level)
			for m in camp.monsters:
				var s := MonsterData.stats_for(StringName(m), (int(band[0]) + int(band[1])) / 2)
				gold += float(s.gold)
				xp += float(s.exp)
				n += 1
		var boost := 1.0 + maxf(0.0, float(zone.get("gear_star", 0)) / 25.0)
		_per_kill[id] = Vector2(gold, xp * boost) / float(maxi(1, n))
	var per: Vector2 = _per_kill[id]
	var kills := WorldGear.kills_per_minute(level, stars) * minutes
	return {"gold": per.x * kills, "exp": per.y * kills}


## Table `a` with everything at least as in `b`.
static func merged(a: Dictionary, b: Dictionary) -> Dictionary:
	var out := a.duplicate()
	for id in b:
		out[id] = maxf(float(out.get(id, 0.0)), float(b[id]))
	return out


## The items a goods table gives this time, for a hero of class `cls`.
static func roll(goods: Dictionary, level: int, stars: int, cls: StringName, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for id in goods:
		var amount := float(goods[id])
		var n := int(floor(amount))
		if amount - float(n) > 0.0001 and rng.randf() < amount - float(n):
			n += 1
		if n <= 0:
			continue
		match String(id):
			"gear":
				for k in n:
					out.append(gear(level, stars, cls, rng))
			"book":
				for k in n:
					var book := own_book(cls, level, rng)
					if not book.is_empty():
						out.append(book)
			_:
				out.append(ItemData.jewel(String(id), n))
	return out


## The star tier of gear a hero of `stars` hunts for (StarProgression.TIERS), 0 before ★1.
static func gear_tier(stars: int) -> int:
	if stars < 1:
		return 0
	var out: int = StarProgression.TIERS[0]
	for i in StarProgression.TIERS.size():
		if stars >= int(StarProgression.ENTRY[i]):
			out = StarProgression.TIERS[i]
	return out


## A piece of the hero's stage and class: of its star tier, before the stars one of its
## level, legendary or better.
static func gear(level: int, stars: int, cls: StringName, rng: RandomNumberGenerator) -> Dictionary:
	var tier := gear_tier(stars)
	if tier > 0:
		return StarProgression.random_item(cls, tier, rng)
	return ItemData.generate(level, cls, rng, maxi(3, ItemData.roll_rarity(rng, 0.3)))


## A skill book of class `cls`: the lowest one the hero may read at `level` and has not yet,
## else any of its class's up to that level ({} when there is none).
static func own_book(cls: StringName, level: int, rng: RandomNumberGenerator) -> Dictionary:
	var known: Dictionary = Game.profile.get("books", {}) if Game.has_profile and Game.class_id() == cls else {}
	var pool: Array = []
	var next := {}
	for s in SkillBook.stages(cls):
		if int(s.level) > level:
			continue
		pool.append(String(s.id))
		if not known.has(String(s.id)) and (next.is_empty() or int(s.level) < int(next.level)):
			next = s
	if not next.is_empty():
		return SkillBook.item(String(next.id))
	return SkillBook.item(String(pool[rng.randi() % pool.size()])) if not pool.is_empty() else {}


## "เพชรม่วง x10 · แก่นเทพหลอมเซต โอกาส 50% · ...": a goods table in words.
static func goods_text(goods: Dictionary, level: int, stars: int) -> String:
	var out: PackedStringArray = []
	for id in goods:
		var amount := float(goods[id])
		var n := int(floor(amount))
		var chance := int(round((amount - float(n)) * 100.0))
		var name := String(id)
		match name:
			"gear":
				var tier := gear_tier(stars)
				name = ("อุปกรณ์ดาว %d อาชีพคุณ" % tier) if tier > 0 else "อุปกรณ์ตำนานอาชีพคุณ"
			"book":
				name = "หนังสือสกิลอาชีพคุณ"
			_:
				name = String(ItemData.JEWELS[name].name)
		if n > 0:
			out.append("%s x%d%s" % [name, n, (" (ลุ้นอีก 1: %d%%)" % chance) if chance > 0 else ""])
		elif chance > 0:
			out.append("%s (ลุ้น %d%%)" % [name, chance])
	return " · ".join(out)


## "เหรียญ 120,000 · EXP 300,000 · เพชรม่วง x6 · ...": coins, EXP (none at ★500, the top) and
## a goods table in words.
static func pay_text(amounts: Dictionary, goods: Dictionary, level: int, stars: int) -> String:
	var out: PackedStringArray = ["เหรียญ %s" % PlayerStall.thousands(int(amounts.gold))]
	if stars < Game.PARAGON_MAX:
		out.append("EXP %s" % PlayerStall.thousands(int(amounts.exp)))
	out.append(goods_text(goods, level, stars))
	return " · ".join(out)


## The stage after the hero's ([level, stars] where it starts), or [] at the top.
static func next_stage(level: int, stars: int) -> Array:
	var at := stage_of(level, stars) + 1
	return [int(STAGES[at][1]), int(STAGES[at][2])] if at < STAGES.size() else []
