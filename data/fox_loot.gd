class_name FoxLoot
extends RefCounted
## The prizes of the nine-tailed fox (FoxShrineData, paid by FoxRaid once a window to every
## one who fought it). Certain for everyone: the fox mount's orb (more for the first three of
## the damage board), forge jewels, the cores that fit the fighter's stars, gold and event
## points. By luck: a ★500 piece and a จตุรเทพ ring or amulet, both of the fighter's own class.
## A Santa box's boosts reach the jewels, the cores and the ★500 piece, as on an UnderworldData
## boss; the orb and the ring / amulet are never multiplied (as the horn and the rings there).
## The world players earn the same at the same odds (WorldGear, from OPEN_UNIX on).

## The fox mount's material (MountData "nine_tail_fox"), certain for everyone who helped.
const ORB := "fox_orb"
const MOUNT := "nine_tail_fox"
## The first window the world players are paid for starts after this (the map's release).
const OPEN_UNIX := 1798084800

## Orbs for everyone, and the extra ones of the 1st, 2nd and 3rd of the damage board.
const ORBS := 1
const RANK_ORBS: Array[int] = [3, 2, 1]
## Forge jewels (an UnderworldData boss gives 12 / 6 / 12).
const DIAMONDS := {"purple": 25, "pink": 12, "chaos": 25}
## Cores, as many as an UnderworldData boss gives.
const CORES := 3
const GOLD := 500000
## Event points (RewardShop) of every window, as many as the daily world boss gives.
const EP := RewardShop.BOSS_EP
## The ★500 piece of the own class (an UnderworldData boss: 30% for a piece, 19.5% for one of
## the own class) and the จตุรเทพ ring or amulet of the own class, one or the other evenly
## (an UnderworldData boss: 1% each of any class, 0.6% together for one of the own class).
const PIECE_CHANCE := 0.25
const JEWELRY_CHANCE := 0.05


## Orbs of a place on the damage board (1 = dealt the most, 0 = not in the first three).
static func orbs(rank: int) -> int:
	return ORBS + (RANK_ORBS[rank - 1] if rank >= 1 and rank <= RANK_ORBS.size() else 0)


## The core that fits `stars`: จตุรเทพ's from the ★ that gear needs, เทวาลัย's from the ★350 a
## piece needs for its step to ★500, the 250★ set's below it.
static func core(stars: int) -> String:
	if stars >= ChaturGear.STARS:
		return ChaturGear.CORE
	return Star500Gear.CORE if stars >= Star350Gear.STARS else SetGearData.CORE


## What one fighter gets. `rank`: 1 = dealt the most, 0 = not in the first three; `stars`: its stars.
## {items: Array of items (ItemData), gold: int, ep: int}.
static func rewards(cls: StringName, stars: int, rank: int, roll: RandomNumberGenerator) -> Dictionary:
	var items: Array = [ItemData.jewel(ORB, orbs(rank))]
	for id in DIAMONDS:
		items.append(ItemData.jewel(String(id), SantaBox.jewel_n(int(DIAMONDS[id]))))
	items.append(ItemData.jewel(core(stars), SantaBox.jewel_n(CORES)))
	var own := String(cls) if ClassData.IDS.has(cls) else "warrior"
	if roll.randf() < SantaBox.gear(PIECE_CHANCE):
		items.append(Star500Gear.item(own, Star500Gear.roll_slot(roll)))
	if roll.randf() < JEWELRY_CHANCE * WorldEvents.drop_multiplier(WorldPresence.clock()):
		items.append(ChaturGear.item(own, ChaturGear.DROP_SLOTS[roll.randi() % ChaturGear.DROP_SLOTS.size()]))
	return {"items": items, "gold": GOLD, "ep": EP}


# --- The world players ------------------------------------------------------------------
# They earn what the hero earns: a window they took part in (WorldPlayers.fox_attends, the
# same answer the crowd at the shrine is made of) pays WorldGear the jewels, cores and
# pieces above and RewardShop its event points, at the window's end. As the hero they hunt
# nothing while they stand there (WorldGear._fox_away: from comes_at to ends_at).

## Player -> [the next window to look at, the windows it took part in so far, in order].
static var _seen := {}
static var _attends := "?"
## The seconds of the gathering over which the crowd comes (WorldPlayers.FOX_COMING), -1: not read.
static var _coming := -1


## The real time window n opens and ends at (FoxShrineData.window_at's `from` and `until`).
static func opens_at(n: int) -> float:
	return float(n) * float(FoxShrineData.PERIOD) - float(WorldPlayers.TZ - FoxShrineData.FIRST)


static func ends_at(n: int) -> float:
	return opens_at(n) + float(FoxShrineData.LENGTH)


## The first window anyone is paid for: the first to open at OPEN_UNIX or later.
static func first_window() -> int:
	var n := int(FoxShrineData.window_at(float(OPEN_UNIX)).window)
	return n if opens_at(n) >= float(OPEN_UNIX) else n + 1


## Whether world player i took part in window n: it stood at the stone as the seal broke, the
## same answer the crowd there is made of (WorldPlayers.fox_attends if there is one, else its
## fox_duty; a stall keeper minds its stall). Never asks WorldGear, which asks this.
static func attends(i: int, n: int) -> bool:
	if _attends == "?":
		_attends = ""
		for m in (load("res://data/world_players.gd") as Script).get_script_method_list():
			if String(m.name) in ["fox_attends", "fox_duty"] and _attends != "fox_attends":
				_attends = String(m.name)
	var them: Script = load("res://data/world_players.gd")
	if _attends == "fox_attends":
		return bool(them.call(_attends, i, n))
	var at := opens_at(n)
	var s := WorldPlayers.session_at(i, at)
	if s.is_empty() or WorldPlayers.town_time(i, float(s[0]), float(s[1]), at):
		return false
	var e := WorldPlayers.entry(i)
	if _attends == "fox_duty":
		return bool(them.call(_attends, e, WorldPlayers.progress_at(i, at), at))
	if WorldEvents.roll("fox|%s|%d" % [e.name, n]) % 100 >= 60:
		return false
	var p := WorldPlayers.progress_at(i, at)
	return int(p.level) >= Game.MAX_LEVEL and int(p.stars) >= FoxShrineData.ENTRY_STAR


## When world player i comes to the stone for window n it takes part in: one by one over the
## start of the gathering, by the same roll as the crowd (WorldPlayers.fox_duty).
static func comes_at(i: int, n: int) -> float:
	if _coming < 0:
		_coming = int((load("res://data/world_players.gd") as Script).get_script_constant_map().get("FOX_COMING", 240))
	var roll := WorldEvents.roll("fox|%s|%d" % [WorldPlayers.entry(i).name, n])
	return opens_at(n) - float(FoxShrineData.GATHER) + float(roll / 100 % _coming)


## The first window from n on, up to window `last`, that player i took part in; -1 for none.
static func next_window(i: int, n: int, last: int) -> int:
	look(i, n, last)
	var got: PackedInt32Array = (_seen[i] as Array)[1]
	if got.is_empty() or got[got.size() - 1] < n:
		return -1
	var at: int = got[got.bsearch(n)]
	return at if at <= last else -1


## Goes through the windows next_window(i, n, last) needs, one at a time, until
## Time.get_ticks_usec() reaches `until` (-1: all of them): true once that read is a look-up,
## false to be carried on later. A player's first read goes through every window since the
## opening, all those before it reached the fox's stars too: months of them are tens of
## milliseconds, more than a frame has (WorldGear._fox_ready).
static func look(i: int, n: int, last: int, until := -1) -> bool:
	var mine: Array = _seen.get(i, [])
	if mine.is_empty():
		mine = [first_window(), PackedInt32Array()]
		_seen[i] = mine
	var got: PackedInt32Array = mine[1]
	if not got.is_empty() and got[got.size() - 1] >= n:
		return true
	var k: int = mine[0]
	var found := false
	var out_of_time := false
	while k <= last and not found and not out_of_time:
		if attends(i, k):
			got.append(k)
			found = k >= n
		k += 1
		out_of_time = until >= 0 and Time.get_ticks_usec() >= until
	mine[0] = k
	mine[1] = got
	return found or k > last


## How many windows player i was paid for by real time t.
static func windows_by(i: int, t: float) -> int:
	if t < ends_at(first_window()) or WorldPlayers.work_at(i, t) < WorldGear.work_of_point(Game.MAX_LEVEL + FoxShrineData.ENTRY_STAR):
		return 0
	var last := int(FoxShrineData.window_at(t).window)
	if ends_at(last) > t:
		last -= 1
	var n := first_window()
	while n >= 0 and n <= last:
		n = next_window(i, n, last)
		if n >= 0:
			n += 1
	var mine: PackedInt32Array = (_seen[i] as Array)[1]
	return mine.bsearch(last, false)


## Forgets what was read of player i (its progress was changed: WorldGear._extend).
static func forget(i: int) -> void:
	_seen.erase(i)


static func forget_all() -> void:
	_seen.clear()


# --- Texts ----------------------------------------------------------------------------

static func pct(chance: float) -> String:
	return String.num(chance * 100.0, 1).trim_suffix(".0")


static func orb_name() -> String:
	return String(ItemData.JEWELS[ORB].name)


## "4/3/2": the orbs of the first three.
static func rank_text() -> String:
	var out: PackedStringArray = []
	for n in RANK_ORBS.size():
		out.append(str(orbs(n + 1)))
	return "/".join(out)


## Everything the fox gives, with its counts and odds, in two lines for the sign.
static func drop_text() -> String:
	return "%s %d ลูกแน่นอน (อันดับ 1-%d ได้ %s) · เพชรม่วง %d · ชมพู %d · ชาออส %d\n%s · เหรียญ %s · %s %d · ลุ้นตามอาชีพ: ชุดดาว %d %s%% แหวน/สร้อย%s %s%%" % [
		orb_name(), ORBS, RANK_ORBS.size(), rank_text(), int(DIAMONDS.purple), int(DIAMONDS.pink), int(DIAMONDS.chaos),
		"แก่นตามดาว %d ชิ้น" % CORES, PlayerStall.thousands(GOLD), RewardShop.POINT_NAME, EP,
		Star500Gear.STARS, pct(PIECE_CHANCE), ChaturGear.TAG, pct(JEWELRY_CHANCE)]


## Which core comes at which stars.
static func core_text() -> String:
	return "ดาว %d+ %s · ดาว %d+ %s · ต่ำกว่านั้น %s" % [ChaturGear.STARS, _core_name(ChaturGear.CORE), Star350Gear.STARS, _core_name(Star500Gear.CORE), _core_name(SetGearData.CORE)]


static func _core_name(id: String) -> String:
	return String(ItemData.JEWELS[id].name)


## Where the orb comes from and what it makes, for the bag ("" for another item).
static func help(id: String) -> String:
	if id != ORB:
		return ""
	return "ใช้สร้าง/อัปเลเวล%sที่เมนู สัตว์ขี่ (ครั้งละ 1 ลูก + เพชรชาออส %d เม็ด โอกาสสำเร็จ %s ถ้าพลาดลูกแก้วกับเพชรจะหายไป) · ได้แน่นอน %d ลูกทุกครั้งที่ร่วมสู้%sที่%s อันดับ 1-%d ได้ %s ลูก · ไม่ดรอปที่อื่น" % [
		String(MountData.info(MOUNT).name), MountData.CHAOS, MountData.chance_text(MOUNT), ORBS, FoxShrineData.BOSS_NAME, FoxShrineData.TITLE, RANK_ORBS.size(), rank_text()]
