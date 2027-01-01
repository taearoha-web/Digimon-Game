class_name TowerData
extends RefCounted
## The Void Tower: an endless climb of Lv.100 monster waves. Every floor the
## monsters get tougher; every 10th floor is the Void Emperor with an escort.
## Floors pay gold and Void Shards (spent at the tower keeper: the two old offers, COST_*,
## and from MapPlan.OPEN_UNIX the goods of the hero's own stage, OFFERS).

const MIN_LEVEL := 100
const POOL: Array[StringName] = [&"void_golem", &"star_wraith", &"rift_stalker", &"tentacle_horror", &"nova_drake"]
const CHECKPOINT_EVERY := 10

## Shard prices at the keeper.
const COST_REROLL := 40
const COST_GEAR := 60

## What else the shards buy from MapPlan.OPEN_UNIX on: each opens at `stars` stars and once
## the hero has cleared floor `floor` (a climb of that floor shows it can earn them: some 250
## shards from floor 1 to 60), as often as the hero likes: the first `week` of a week (Monday
## 00:00 Thai, GuildLeague.week_of) at `cost`, each one after that a `cost` dearer than the
## last (price: the tower itself has no daily limit). `goods` is a DungeonPay goods table, or one
## a DungeonPay stage ("by_stage"); `until` the stars it is no more use from.
const OFFERS := [
	{"id": "jewels", "name": "เพชรตีบวกชุดใหญ่", "cost": 30, "stars": 0, "floor": 1, "week": 10, "by_stage": [
		{"purple": 3, "pink": 2, "chaos": 3}, {"purple": 3, "pink": 2, "chaos": 3}, {"purple": 4, "pink": 3, "chaos": 4}, {"purple": 5, "pink": 4, "chaos": 5}, {"purple": 10, "pink": 5, "chaos": 10}]},
	{"id": "star_gear", "name": "หีบอุปกรณ์ดาว", "cost": 90, "stars": 1, "until": 250, "floor": 10, "week": 7, "goods": {"gear": 1}},
	{"id": "feather", "name": "ขนนก", "cost": 35, "stars": 50, "floor": 10, "week": 5, "goods": {"feather": 1}},
	{"id": "lotus", "name": "เกล็ดบัวดารา", "cost": 80, "stars": 200, "floor": 20, "week": 5, "goods": {"lotus_scale": 1}},
	{"id": "core", "name": "แก่นเทพหลอมเซต", "cost": 150, "stars": 200, "floor": 30, "week": 3, "goods": {"set_core": 1}},
	{"id": "heaven", "name": "แก่นเทวาลัย", "cost": 180, "stars": 300, "floor": 40, "week": 4, "goods": {"heaven_core": 1}},
	{"id": "chatur", "name": "แก่นอาชีพจตุรเทพ", "cost": 350, "stars": 500, "floor": 60, "week": 2, "goods": {"chatur_core": 1}},
]
## The week of the counters in the save's "tower" dictionary, and their keys' head.
const WEEK_KEY := "wk"
const COUNT_KEY := "wk_"


static func is_boss_floor(floor_no: int) -> bool:
	return floor_no % CHECKPOINT_EVERY == 0


## HP / attack multipliers of the monsters on a floor.
static func hp_mult(floor_no: int) -> float:
	return 1.0 + 0.09 * float(floor_no - 1)


static func atk_mult(floor_no: int) -> float:
	return 1.0 + 0.035 * float(floor_no - 1)


## { ids: Array[StringName], boss: bool } for a floor.
static func spec(floor_no: int, rng: RandomNumberGenerator) -> Dictionary:
	var ids: Array[StringName] = []
	if is_boss_floor(floor_no):
		ids.append(&"void_emperor")
		for i in 4:
			ids.append(POOL[rng.randi() % POOL.size()])
		return {"ids": ids, "boss": true}
	var count := clampi(5 + floor_no / 4, 5, 12)
	for i in count:
		ids.append(POOL[rng.randi() % POOL.size()])
	return {"ids": ids, "boss": false}


static func gold_reward(floor_no: int) -> int:
	return floor_no * 2500 * (3 if is_boss_floor(floor_no) else 1)


static func shard_reward(floor_no: int) -> int:
	return 1 + floor_no / 10 + (6 if is_boss_floor(floor_no) else 0)


## Floors you may start from: 1 and every checkpoint (11, 21 ...) up to your best.
static func start_floors(best: int) -> Array[int]:
	var out: Array[int] = [1]
	var f := CHECKPOINT_EVERY + 1
	while f <= best:
		out.append(f)
		f += CHECKPOINT_EVERY
	return out


# --- The keeper's exchange by stage (OFFERS) ---------------------------------------------

static func offer(id: String) -> Dictionary:
	for e in OFFERS:
		if String(e.id) == id:
			return e
	return {}


## The offers a hero of `stars` is shown: what it can use now, then what opens later.
static func offers_for(stars: int, t := -1.0) -> Array:
	if not DungeonPay.open(t):
		return []
	var now: Array = []
	var later: Array = []
	for e in OFFERS:
		if stars >= int(e.get("until", Game.PARAGON_MAX + 1)):
			continue
		(now if stars >= int(e.stars) else later).append(e)
	now.reverse()
	return now + later


## What an offer gives a hero of `level` and `stars`, as a goods table.
static func offer_goods(e: Dictionary, level: int, stars: int) -> Dictionary:
	if e.has("by_stage"):
		return e.by_stage[DungeonPay.stage_of(level, stars)]
	return e.goods


## How often the hero took offer `id` this week.
static func taken(id: String, t := -1.0) -> int:
	var tower := Game.tower()
	if int(tower.get(WEEK_KEY, -1)) != DungeonData.week_of(t):
		return 0
	return maxi(0, int(tower.get(COUNT_KEY + id, 0)))


## What offer `id` costs the hero now: `cost` for the first `week` of a week, then twice,
## three times, ... as much.
static func price(id: String, t := -1.0) -> int:
	var e := offer(id)
	return int(e.cost) * (1 + maxi(0, taken(id, t) + 1 - int(e.week)))


## "" when the hero may take offer `id` now, else why not (Thai).
static func offer_block(id: String, t := -1.0) -> String:
	var e := offer(id)
	var stars := int(Game.paragon().level)
	if e.is_empty() or not DungeonPay.open(t) or stars >= int(e.get("until", Game.PARAGON_MAX + 1)):
		return "ไม่มีสินค้านี้"
	if stars < int(e.stars):
		return "ต้องมีดาว %d ขึ้นไป" % int(e.stars)
	if int(Game.tower().best) < int(e.floor):
		return "ต้องผ่านชั้น %d ก่อน" % int(e.floor)
	if int(Game.tower().shards) < price(id, t):
		return "ผลึกไม่พอ (ต้องใช้ %d)" % price(id, t)
	return ""


## Exchanges shards for offer `id`: "ok:<what came>", or why not (nothing is spent then).
static func exchange(id: String, rng: RandomNumberGenerator, t := -1.0) -> String:
	var why := offer_block(id, t)
	if why != "":
		return why
	var e := offer(id)
	var level := int(Game.profile.level)
	var stars := int(Game.paragon().level)
	var items := DungeonPay.roll(offer_goods(e, level, stars), level, stars, Game.class_id(), rng)
	if Game.inventory_free() < items.size():
		return "กระเป๋าต้องว่าง %d ช่อง" % items.size()
	var cost := price(id, t)
	var tower := Game.tower()
	var week := DungeonData.week_of(t)
	if int(tower.get(WEEK_KEY, -1)) != week:
		for o in OFFERS:
			tower.erase(COUNT_KEY + String(o.id))
		tower[WEEK_KEY] = week
	tower[COUNT_KEY + id] = int(tower.get(COUNT_KEY + id, 0)) + 1
	Game.tower_spend(cost)
	var names: PackedStringArray = []
	for item in items:
		Game.add_item(item)
		names.append(ItemData.name_of(item) + (" x%d" % int(item.count) if int(item.get("count", 1)) > 1 else ""))
	Game.mark_dirty()
	return "ok:" + " · ".join(names)
