class_name WorldGear
extends RefCounted
## What every world player really wears, and how it got there: a forge simulation run
## the same way on every device from the roster alone (no saved state). A player's
## life is played out in its own "work" (the probe minutes of WorldPlayers.work_at: real
## minutes played times its efficiency, plus its party EXP; it only grows), chunk by
## chunk on a fixed grid (_edge), so extending it later gives the very same answer:
##
## * Kills: KILLS_* (the auto-hunt kills per probe minute pace_probe measured in the
##   field of its level / stars) times the chunk; the kills roll the hero's real drop
##   chances: ItemData.JEWEL_DROP in the levelling and star fields; from ★200 (the drowned
##   abyss and the lotus sanctum, which share one drop table: EndgameFields) its jewels,
##   0.1% set core, Lotus Scales (SCALE_DROP) and divine pieces (DIVINE_DROP); the
##   feathers of ItemData.feather_chance; every mount's own material (MountData drop); Lv.100
##   wings in the star fields (WING_DROP, Zone.STAR_WING_DROP). Only its own class's
##   pieces and wings are kept (ItemData.OWN_CLASS_DROP). A chunk's count is its expected
##   count with the fraction rolled on the player's own seeded rng.
## * เกาะลอยฟ้าเทพมังกร (SkyIsleData, from ★300): WorldPlayers.session_zone sends a ★300
##   player there in ISLE_SHARE of its sessions, so that share of its ★300 kills are isle
##   kills (isle_share, KILLS_ISLE a probe minute). An isle kill drops what the two endgame
##   maps drop (the same jewels, core, scales and divine pieces: EndgameFields) but no
##   Lv.100 wings, and SkyIsleLoot's own: the Dragon God weapon (WEAPON_DROP a kill) and
##   the 300★ Dragon God wings (WING_DROP), of its own class at OWN_CLASS_DROP, the owner's
##   rates as they are (no ZEAL: the owner wants every piece really dropped by its own
##   kills), on a rng of their own (so the forge's rolls stay as they were). It puts one on
##   the moment it drops ("drop", the owner: ใส่เลย) and the forge raises it from +0 like
##   the rest (it is then the lowest worn piece, so the +1 loop takes it first). The weapon
##   stands in for the 250★ set's weapon (SetGearData.worn_count: the set count keeps it,
##   no set weapon is forged over it, no divine weapon or find replaces it); the wings
##   replace Lv.100 / 100★ wings (tier WTIER_DRAGON), never the Legendary Guild Wings
##   (LegendWings, worn over any at the read). A second one of a kind is a "spare" (an
##   event that changes nothing worn; IsleLuck announces them too). The boss's, the chests' and the rare dragon's extra chances are left out:
##   a world player hunts the isle's camps.
## * Finds: a piece per slot every level band (WorldPlayers' finds: some bands miss), the
##   star tiers' pieces after ★50/100/150/200, the divine set's four pieces as its divine
##   hours go by (WorldPlayers.DIVINE_HOURS); worn when better than what it has (its +
##   counts). A find comes at +0.
## * The forge, with the hero's own rules, at the village's blacksmith only: on its forge
##   trips (forge_window, about every WorldPlayers.ERRAND_EVERY real minutes of its play;
##   WorldPlayers.errand_at sends it there for them), with what it gathered since:
##   1. the 250★ set (from ★250, SetGearData.SLOTS order, the weapon skipped while the
##      Dragon God weapon stands in for it): weapon / armour / helm / boots
##      each take the divine piece of that slot at +10 or more, ring and amulet their Lotus
##      Scales (or, short of them, the divine ring / amulet worn there, as the hero's
##      Game.set_source), and every try a set core and the jewels (SetGearData.recipe), at its
##      chance; a success uses the divine piece / scales up, a failed try loses only the
##      core and the jewels;
##   1b. the tier upgrade (GearUpgrade, as the hero's Game.upgrade_gear): each own-class star
##      piece it wears goes one step up, ★50 → ★100 → ★150 → ★200 → the class's divine piece,
##      and each set piece it wears, the ★250 one → the ★350 one (SKY) → the ★500 one
##      (HEAVEN), once it has the stars to wear the result; its step's cost a try (the
##      jewels, the set's kept back; on the set steps also the isle's eggs it gathered, or
##      its แก่นเทวาลัย: GearUpgrade.set_step_from), at GearUpgrade.chance of its + (20% at
##      +0, sure at +15; a ring / amulet always 20%); a success puts the new piece on at +0
##      ("tier_up" with the new tier's key, or "divine_piece" with "up"; the + is not carried
##      up, so that slot waits for the next trip, its + raised anew by step 2 first, and its
##      next step tries at the new +), a failed try loses only the cost
##      ("tier_fail" / "divine_fail"). The piece it gets is that tier's piece of the slot as
##      it would find it (its own grade); at most 12 tries a stretch;
##   2. +1 for the lowest worn piece (ItemData.enhance_cost / enhance_chance, up to +15;
##      while a set piece waits for its divine piece's +10, that piece first; a failed try
##      uses up the jewels and keeps the grade, as at the hero's forge, so a + never drops);
##   3. the mount (MountData.cost / chance), for the players who take up mounts
##      (WorldPlayers.MOUNT_SHARE): the fox and the dark steed whenever it has an orb or a
##      horn, else the one it rides, its best (MountData.worth), up to the top; before
##      MountData.RANK_UNIX (all were equal) the one it had the highest level of first;
##      before EVEN_UNIX the wolf to Lv.5, then the stag, the griffin, the drake, at what
##      they took then (cost_before);
##   4. from ★100 the 100★ wings (a chaos jewel and a feather, StarWingData.CRAFT_CHANCE).
## * The maze race (MazeWar, from its opening): a player who takes part (MazeWar.interested)
##   is keener from then on, at Lv.100: MazeWar.JEWEL_DRIVE times the jewels and feathers.
##
## * Its Santa boxes (SantaBox.ai_plan, from the weekly pieces it finds: an hour of its play
##   each, one at a time; santa_shares): an EXP boost's work came N times as fast on the
##   same kills (1/N of the kills for that work, as the festival's); an item boost's kills
##   drop N times the divine pieces, Lv.100 wings and Dragon God gear; a jewel boost's N
##   times the forge jewels, set cores, Lotus Scales, feathers and mount materials.
##
## * The map plan (MapPlan, from OPEN_UNIX): its sessions by the plan's bands, what each map
##   is hunted for (_plan_gains, _plan_finds), its part of the field events, and its hunt
##   points and their exchanges (_swap), at a person's own odds and prices.
##
## Every step is an event ({at, kind, slot, from, to, item}) the chats can quote; gear(i, t)
## is the state after the events up to t. A player's simulation is kept and only ever
## extended (snapshots every SNAP events make a read at any t a short replay), and the
## state read for a moment is kept per player and event count.

## The chunk grid: CHUNK_GROWTH of the work so far, CHUNK_MIN..CHUNK_MAX probe minutes.
const CHUNK_MIN := 2.5
const CHUNK_MAX := 120.0
const CHUNK_GROWTH := 0.1
## Kills per probe minute of auto-hunting (pace_probe, warrior, 40 s a sample: Lv.5
## meadow 16.5, Lv.20 desert 42, Lv.60 swamp 46.5, Lv.90 abyss 39, ★30 dawn forest 9,
## ★120 sky citadel 6, ★200 drowned abyss 1.5): by level in the levelling fields, by
## stars in the star fields (ten times the monsters' health) and from ★200 in the two
## endgame maps (the same monster band).
const KILLS_LEVEL := [[1, 16.5], [5, 16.5], [20, 42.0], [60, 46.5], [90, 39.0], [99, 39.0]]
const KILLS_STAR := [[0, 9.0], [30, 9.0], [120, 6.0], [199, 6.0]]
const KILLS_ENDGAME := 1.5
## From here a player hunts the drowned abyss and the lotus sanctum (WorldPlayers.session_zone):
## the two endgame maps share one band and one drop table (EndgameFields).
const ENDGAME_STARS := EndgameFields.ENTRY_STAR
## A world player is a keen forger: besides its own kills' jewels it buys and trades for
## more with the gold its farming brings (the merchant's and the stalls' jewels), so its
## jewel (and feather) income is this many times what its kills alone drop.
const JEWEL_DILIGENCE := 2.5
## The race for the top (the owner: "ขยันกว่าเดิม 10 เท่า"): every world player forges for
## first place among them and for the hero's crown, ten times as hard as a plain farmer:
## ZEAL times the jewels and feathers it gets together (on top of JEWEL_DILIGENCE), the
## set cores, Lotus Scales and divine pieces it hunts and trades for (the forge's tries a
## stretch stay as they were: what is left over is forged in the next stretch).
const ZEAL := 10.0
## The share of an endgame map's kills that are elites (its camps' temple golems and the
## like): the divine pieces and Lotus Scales a kill drops blend EndgameFields' normal and
## elite chances by it.
const ELITE_SHARE := 0.1
const DIVINE_DROP := DivineGearData.DROP_NORMAL * (1.0 - ELITE_SHARE) + DivineGearData.DROP_ELITE * ELITE_SHARE
const SCALE_DROP := EndgameFields.SCALE_NORMAL * (1.0 - ELITE_SHARE) + EndgameFields.SCALE_ELITE * ELITE_SHARE
## Lv.100 wings a star-field kill drops (Zone.STAR_WING_DROP).
const WING_DROP := EndgameFields.WING_NORMAL
## เกาะลอยฟ้าเทพมังกร (see the class notes): from ISLE_STARS. Kills a probe minute there:
## the balance probe sized the isle's normal monster for a ★300 hero in the 250★ set at
## +15 to the abyss's band (about 175 hits a kill, SkyIsleData.TUNING), so the endgame
## maps' pace.
const ISLE_STARS := SkyIsleData.ENTRY_STAR
const KILLS_ISLE := 1.5
## The Dragon God's pieces of its own class an isle kill drops (SkyIsleLoot's owner's
## rates, its own class at ItemData.OWN_CLASS_DROP; never ZEAL).
const DRAGON_WEAPON_DROP := SkyIsleLoot.WEAPON_DROP * ItemData.OWN_CLASS_DROP
const DRAGON_WING_DROP := SkyIsleLoot.WING_DROP * ItemData.OWN_CLASS_DROP
## The find key of the Dragon God weapon / wings (DragonGearData) and the wings' tier.
const DRAGON := "dragon"
const WTIER_DRAGON := 4
## ชุดเทวาลัย (Star500Gear), as a player gets it: from ★300 its sessions in ดินแดนเทวาลัย
## (WorldPlayers.HEAVEN_SHARE of those off the isle, at the endgame maps' pace) drop
## แก่นเทวาลัย (CORE_CHANCE a kill, ZEAL times as the set cores) and now and then a piece
## of its own class (PIECE_CHANCE, ItemData.OWN_CLASS_DROP); from ★500 (when it may wear
## them) it puts on every piece it has, forges the wings at the forge (CRAFT_CORES,
## CRAFT_CHANCE, a failed try loses the cores) and takes its ★350 pieces up to ★500 by the
## tier upgrade (1b). The find key and the wings' tier.
const HEAVEN := "heaven"
const WTIER_HEAVEN := 5
const HEAVEN_ORDER: Array[String] = ["armor", "helm", "boots", "ring", "amulet", "wings", "weapon"]

const CHATUR := ChaturGear.KEY
const WTIER_CHATUR := 6
const KILLS_UNDERWORLD := KILLS_ENDGAME
const CHATUR_ORDER: Array[String] = ["weapon", "armor", "helm", "boots", "wings"]

const CORE_TRADERS := 0.25
const CORE_SALE := 0.4
## ชุดมังกรฟ้า (Star350Gear), as a player gets it: its isle kills drop a piece of its own
## class now and then (SKY_DROP: Star350Gear's odds blended by ELITE_SHARE, its own class at
## OWN_CLASS_DROP, never ZEAL, as the Dragon God's), on rolls of their own; from ★350 it
## puts on every one it has over what it wears there (its ★250 / Dragon God piece leaves the
## set count), and the tier upgrade (1b) takes its ★250 set pieces up to ★350. The find key.
const SKY := "isle"
const SKY_DROP := (Star350Gear.DROP_NORMAL * (1.0 - ELITE_SHARE) + Star350Gear.DROP_ELITE * ELITE_SHARE) * ItemData.OWN_CLASS_DROP
## The divine piece's + a set piece asks for (SetGearData.recipe's divine_plus).
const SET_DIVINE_PLUS := SetGearData.DIVINE_PLUS
## Events between two snapshots of the state.
const SNAP := 48
const ENHANCE_SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "wings"]

const KINDS: Array[String] = ["enhance_ok", "enhance_fail", "set_piece", "set_fail", "divine_piece", "divine_fail", "tier_up", "tier_fail", "wings_up", "wings_fail", "mount_up", "mount_fail", "drop", "spare", "chatur_up", "chatur_fail", "swap"]
static var _sims := {}
## What the players' events say, each different one once: {kind, slot, from, to, item and the
## extras of _emit}, and its number by its keys and values. A simulation keeps the numbers
## alone (Sim.told): 341 players have done 400,000 things by the world's third week and
## 7,600 more every day, and a Dictionary for each was the biggest thing in an iPhone page's
## memory (tests/tools/gear_memory.gd).
static var _tales: Array[Dictionary] = []
static var _tale_at := {}
## The last state read of each player ([its events by then, the state]), for an even and an odd count.
static var _read := {}


## Forgets every simulation (tests: worked out again from nothing, as another device would).
static func clear() -> void:
	_sims.clear()
	_every.clear()
	_trip_seed.clear()
	_fest.clear()
	_read.clear()
	FoxLoot.forget_all()


# --- The API -----------------------------------------------------------------------

## What player i wears at real time t (see the class notes): weapon / armor / helm / boots
## / ring / amulet {name, grade (item level), plus, rarity, kind (level / star / divine /
## set / dragon), key}, wings {tier (0 none, 1 Lv.100 wings, 2 the 100★ wings, 3 the
## Legendary Guild Wings, WTIER_DRAGON the 300★ Dragon God wings, WTIER_HEAVEN ชุดเทวาลัย's),
## name, plus}, heaven_pieces (ชุดเทวาลัย pieces worn, 0-7), set_pieces
## (the 250★ class set's pieces worn, 0-6, the Dragon God weapon standing in for its
## weapon), set_name, divine_pieces (0-6: the slots it has a divine piece for; one forged into a
## set piece is gone), divine_plus (the lowest + among the divine weapon / armour / helm /
## boots it wears, 0 with none worn), mount {name, level, id} or {}.
static func gear(i: int, t: float) -> Dictionary:
	return gear_at_work(i, WorldPlayers.work_at(i, t))


## The events of player i between real times t0 and t1 (t0 < at <= t1), oldest first:
## {at, kind, slot, from, to, item, key (the piece's find key when it has one: DRAGON
## for the Dragon God weapon / wings)}. Kinds: KINDS (a Dragon God piece dropped on the
## isle and put on is a "drop"). Without `timed` they come without their "at": finding the
## second each happened is nearly all of the cost (some 2 ms each; in a world's first hours a
## player does dozens of things in the chat's news window).
static func events(i: int, t0: float, t1: float, timed := true) -> Array:
	var out: Array = []
	if t1 <= t0:
		return out
	var w0 := WorldPlayers.work_at(i, t0)
	var w1 := WorldPlayers.work_at(i, t1)
	if w1 <= w0:
		return out
	var sim := _sim(i, w1)
	var a := sim.works.bsearch(w0, false)
	var b := sim.works.bsearch(w1, false)
	for k in range(a, b):
		var copy := _public(i, _tales[sim.told[k]])
		if timed:
			copy["at"] = _time_of(i, sim.works[k], t0, t1, w0, w1)
		out.append(copy)
	return out


## The latest event of `kind` of player i in (t - within, t], or {}.
static func last_event(i: int, t: float, kind: String, within: float) -> Dictionary:
	var list := events(i, t - within, t)
	for k in range(list.size() - 1, -1, -1):
		if String(list[k].kind) == kind:
			return list[k]
	return {}


## Brings the players' simulations up to real time t, one chunk at a time, for at most
## `budget` microseconds (WorldPresence calls it each frame): reads after it are a
## look-up. True once everyone is up to date.
static func warm(t: float, budget: int) -> bool:
	var start := Time.get_ticks_usec()
	var n := WorldPlayers.size()
	if n <= 0:
		return true
	# A few players a call (their work read is not free either), round the world.
	for k in mini(n, WARM_PLAYERS):
		var i := (_warm_next + k) % n
		# Its Santa boxes week by week first (SantaBox.prewarm), within the budget.
		if not SantaBox.prewarm(i, t, start + budget):
			_warm_next = i
			return false
		var w := WorldPlayers.work_at(i, t)
		var sim: Sim = _sims.get(i)
		if sim == null:
			sim = _new_sim(i)
			_sims[i] = sim
		_extend(i, sim)
		while _edge(sim.chunks) <= w:
			if not _fox_ready(i, sim, start + budget):
				_warm_next = i
				return false
			_run_chunk(i, sim, sim.chunks)
			sim.chunks += 1
			if Time.get_ticks_usec() - start > budget:
				_warm_next = i
				return false
		if Time.get_ticks_usec() - start > budget:
			_warm_next = (i + 1) % n
			return false
	_warm_next = (_warm_next + mini(n, WARM_PLAYERS)) % n
	return true


## Runs player i's simulation on to cover work w, a stretch (chunk) at a time, until
## Time.get_ticks_usec() reaches `until`: true once it covers w (a read is then a
## look-up), false to be carried on later (MazeWar.warm). The same simulation as _sim's.
static func advance(i: int, w: float, until: int) -> bool:
	var sim: Sim = _sims.get(i)
	if sim == null:
		sim = _new_sim(i)
		_sims[i] = sim
	if _edge(sim.chunks) > w:
		return true
	_extend(i, sim)
	while _edge(sim.chunks) <= w:
		if not _fox_ready(i, sim, until):
			return false
		_run_chunk(i, sim, sim.chunks)
		sim.chunks += 1
		if Time.get_ticks_usec() >= until and _edge(sim.chunks) <= w:
			return false
	return true


## Whether player i's forging is already worked out up to work w (a read is a look-up).
static func is_warm(i: int, w: float) -> bool:
	var sim: Sim = _sims.get(i)
	return sim != null and _edge(sim.chunks) > w


## A copy of the item behind find key `key` of player i's `slot` (_item).
static func piece(i: int, slot: String, key: String) -> Dictionary:
	return _item(i, slot, key).duplicate(true)


static var _warm_next := 0
## Players warm() looks at in one call.
const WARM_PLAYERS := 3


# --- The forge trips ------------------------------------------------------------------

## The owner: every world player does its enhancing at the village's blacksmith, like a
## real player. It gathers its jewels (and cores, scales, feathers, mount materials) while
## it hunts, and about every WorldPlayers.ERRAND_EVERY real minutes of its play (at its
## own pace: forge_every probe minutes of its work) it goes to town on a forge trip of
## ERRAND_MIN..ERRAND_MAX real minutes, at a moment of its own in each stretch (forge_window,
## seeded by its name and the trip's number). The forge (the 250★ set pieces, the +, the
## 100★ wings, the mount) runs there and only there: its events are stamped inside the
## trip (FORGE_MARGIN of each end kept clear), and WorldPlayers.errand_at sends it to the
## blacksmith ("enhance") for exactly that stretch of its work. So the + a card, a fight
## or a chat line reads only ever rises while it stands at the blacksmith, on every device
## alike. A stretch's forging (with the tries of the stretches since the last trip: credit,
## so the forge's pace stays what it was) is shared out in order over its trips.
const FORGE_EDGE := 4.0
const FORGE_EARLY := 6
const FORGE_MARGIN := 0.05
const CREDIT_MAX := 48.0
## The share of a stretch after which its kills' drops come.
const DROP_AT := 0.05
## Work a hero's party member may stand short of a trip and be on it (WorldPlayers.add_exp
## holds its party EXP at the trip's start).
const FORGE_EPS := 1e-6
static var _every := {}


## Probe minutes of work between two forge trips of player i: ERRAND_EVERY real minutes of
## its play at its pace (its efficiency, its parties' EXP).
static func forge_every(i: int) -> float:
	var hit: Variant = _every.get(i)
	if hit != null:
		return hit
	var every := maxf(0.01, WorldPlayers.ERRAND_EVERY * WorldPlayers.efficiency(i) * (1.0 + WorldParties.taste(i) * WorldParties.EXP_BONUS))
	_every[i] = every
	return every


## Forge trip k of player i as work [start, end]: one in each cell of its work (forge_cell:
## ERRAND_EVERY real minutes of play, half that for its first FORGE_EARLY trips, when a new
## player's few jewels go a long way), at a moment and for a length of its own.
static func forge_window(i: int, k: int) -> Array:
	var cell := forge_cell(i, k)
	var minutes := WorldPlayers.ERRAND_EVERY * (0.5 if k < FORGE_EARLY else 1.0)
	var h := _trip_roll(i, k)
	var length := lerpf(WorldPlayers.ERRAND_MIN, WorldPlayers.ERRAND_MAX, float(h % 1000) / 999.0) / minutes
	var edge := FORGE_EDGE / minutes
	var start := edge + float(h / 1000 % 1000) / 999.0 * maxf(0.0, 1.0 - length - 2.0 * edge)
	var c0 := float(cell[0])
	var size := float(cell[1])
	return [_work_of_pace(i, c0 + start * size), _work_of_pace(i, c0 + (start + length) * size)]


## The trips are laid out on the player's pace (forge_pace: its work as if the third
## festival's x3, its own Santa boxes' EXP xN and the candies' x2 were not in it), so they come every
## ERRAND_EVERY real minutes of play and last their real minutes inside those too (where
## its work runs that many times as fast): the pace of work w, and the work of pace u.
static func forge_pace(i: int, w: float) -> float:
	var pt := _pace(i, w, -INF)
	var ws: PackedFloat64Array = pt.w
	if ws.is_empty() or w <= ws[0]:
		return w
	var k := ws.bsearch(w, false) - 1
	return float(pt.u[k]) + (w - ws[k]) / float(pt.m[k])


static func _work_of_pace(i: int, u: float) -> float:
	var pt := _pace(i, -INF, u)
	var us: PackedFloat64Array = pt.u
	if us.is_empty() or u <= us[0]:
		return u
	var k := us.bsearch(u, false) - 1
	return float(pt.w[k]) + (u - us[k]) * float(pt.m[k])


## Player i's pace table, read as far as work `w` / pace `u` needs: the stretches where its
## work runs faster than its play, in its played minutes on its own schedule alone (the
## same on every device): the third festival (FESTIVAL3_EXP; none with the festival off),
## its Santa boxes' EXP hours (SantaBox.ai_plan, N) and from the candies' start every
## minute (Candy.EXP; WorldPlayers.candy_work), times each other where they meet,
## worked out at its plain rate from its head start (as the festival's always was).
## {p (breakpoints), w (the work at each), u (the pace at each), m (the speed from each to
## the next; after the last 1, or Candy.EXP under the candies), spans, week (the next week
## of boxes to read), cover (played minutes the boxes are read up to), cd (the candies'
## start in played minutes, INF without them)}.
static func _pace(i: int, w: float, u: float) -> Dictionary:
	var pt: Variant = _fest.get(i)
	if pt == null or bool(pt.fest_on) != WorldEvents.festival_enabled or bool(pt.cd_on) != Candy.ai_on:
		pt = {"p": PackedFloat64Array(), "w": PackedFloat64Array(), "u": PackedFloat64Array(), "m": PackedFloat64Array(),
			"spans": [], "fest": [], "fest_on": WorldEvents.festival_enabled, "cover": -INF, "cover_w": -INF, "cover_u": -INF,
			"cd_on": Candy.ai_on, "cd": WorldPlayers._candy_from(i) if Candy.ai_on else INF,
			"week": WeeklyCollect.week_of(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i))),
			"rate": WorldPlayers.efficiency(i) * (1.0 + WorldParties.taste(i) * WorldParties.EXP_BONUS), "head": WorldPlayers.head_work(i)}
		if WorldEvents.festival_enabled:
			pt.fest = [WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_START)), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_END)), WorldEvents.FESTIVAL3_EXP]
		_pace_build(pt)
		_fest[i] = pt
	# Its boxes week by week while the moment asked for lies past what was read (a week's
	# boxes start after the week before's end on its played minutes).
	if float(pt.cover_w) >= w and float(pt.cover_u) >= u:
		return pt
	var last := WeeklyCollect.week_of(WorldPresence.clock()) + SANTA_WEEKS_AHEAD
	var added := false
	while int(pt.week) >= 0 and int(pt.week) <= last and (_pace_at(pt, float(pt.cover), true) < w or _pace_at(pt, float(pt.cover), false) < u):
		for b in SantaBox.ai_plan(i, int(pt.week)):
			if SantaBox.covers(int(b.k), 0):
				pt.spans.append([float(b.p0), float(b.p1), float(b.m)])
				added = true
		pt.cover = WorldPlayers.played_minutes(i, WeeklyCollect.week_end(int(pt.week)), false)
		pt.week = int(pt.week) + 1
		# The table is built again once the weeks are read (or one more could change it).
		if added and _pace_at(pt, float(pt.cover), true) >= w and _pace_at(pt, float(pt.cover), false) >= u:
			_pace_build(pt)
			added = false
	if added:
		_pace_build(pt)
	# Read far enough for the work / pace up to here (or for as far as it can be read).
	if int(pt.week) >= 0 and int(pt.week) <= last:
		pt.cover_w = _pace_at(pt, float(pt.cover), true)
		pt.cover_u = _pace_at(pt, float(pt.cover), false)
	return pt


## The work (or the pace) of pace table `pt` at played minute `p`.
static func _pace_at(pt: Dictionary, p: float, work: bool) -> float:
	var rate := float(pt.rate)
	var ps: PackedFloat64Array = pt.p
	if p == -INF:
		return -INF
	if ps.is_empty() or p <= ps[0]:
		return float(pt.head) + rate * p
	var k := ps.bsearch(p, false) - 1
	if work:
		return float(pt.w[k]) + rate * (p - ps[k]) * float(pt.m[k])
	return float(pt.u[k]) + rate * (p - ps[k])


## Builds pace table `pt`'s breakpoints from its festival and its EXP hours (which never
## overlap one another: one box at a time), in one sweep.
static func _pace_build(pt: Dictionary) -> void:
	var boxes: Array = pt.spans
	var fest: Array = pt.fest
	var cuts := PackedFloat64Array()
	var cd := float(pt.cd)
	if cd < INF:
		cuts.append(cd)
	if not fest.is_empty():
		cuts.append(float(fest[0]))
		cuts.append(float(fest[1]))
	for sp in boxes:
		cuts.append(float(sp[0]))
		cuts.append(float(sp[1]))
	cuts.sort()
	var ps := PackedFloat64Array()
	for c in cuts:
		if ps.is_empty() or c != ps[ps.size() - 1]:
			ps.append(c)
	var ws := PackedFloat64Array()
	var us := PackedFloat64Array()
	var ms := PackedFloat64Array()
	var rate := float(pt.rate)
	var head := float(pt.head)
	var j := 0
	for k in ps.size():
		if k == 0:
			ws.append(head + rate * ps[0])
			us.append(head + rate * ps[0])
		else:
			var d := rate * (ps[k] - ps[k - 1])
			ws.append(ws[k - 1] + d * ms[k - 1])
			us.append(us[k - 1] + d)
		# (The candies run on past the last breakpoint: their start is one.)
		var m := Candy.EXP if ps[k] >= cd else 1.0
		if k + 1 < ps.size():
			var mid := (ps[k] + ps[k + 1]) * 0.5
			if not fest.is_empty() and mid >= float(fest[0]) and mid < float(fest[1]):
				m *= float(fest[2])
			while j < boxes.size() and float(boxes[j][1]) <= mid:
				j += 1
			if j < boxes.size() and mid >= float(boxes[j][0]):
				m *= float(boxes[j][2])
		ms.append(m)
	pt.p = ps
	pt.w = ws
	pt.u = us
	pt.m = ms


## Per player: its pace table (_pace).
static var _fest := {}


## Cell k of player i's pace (forge_pace) as [start, size].
static func forge_cell(i: int, k: int) -> Array:
	var every := forge_every(i)
	if k < FORGE_EARLY:
		return [float(k) * every * 0.5, every * 0.5]
	return [float(FORGE_EARLY) * every * 0.5 + float(k - FORGE_EARLY) * every, every]


## The cell player i's work w falls in.
static func forge_cell_of(i: int, w: float) -> int:
	w = forge_pace(i, w)
	var every := forge_every(i)
	var early := float(FORGE_EARLY) * every * 0.5
	if w < early:
		return maxi(0, int(floor(w / (every * 0.5))))
	return FORGE_EARLY + int(floor((w - early) / every))


## A roll of its own for player i's forge trip k (an integer mix of its name's seed and k:
## the same on every device, and cheap: the simulation reads one a trip).
static func _trip_roll(i: int, k: int) -> int:
	var seed_v: Variant = _trip_seed.get(i)
	if seed_v == null:
		seed_v = hash("forge_trip|%s" % WorldPlayers.entry(i).name) & 0xFFFFFFFF
		_trip_seed[i] = seed_v
	var x: int = (int(seed_v) ^ ((k & 0x7FFFFFFF) * 2654435761)) & 0xFFFFFFFF
	x = (((x >> 16) ^ x) * 0x45d9f3b) & 0xFFFFFFFF
	x = (((x >> 16) ^ x) * 0x45d9f3b) & 0xFFFFFFFF
	return (x >> 16) ^ x


static var _trip_seed := {}


## The forge trip player i is on at work w: [k, start, end], k -1 when it is on none.
static func forge_trip_at(i: int, w: float) -> Array:
	var k := forge_cell_of(i, w)
	var win := forge_window(i, k)
	if w >= float(win[0]) - FORGE_EPS and w < float(win[1]):
		return [k, float(win[0]), float(win[1])]
	return [-1, 0.0, 0.0]


## The work player i may reach from w before its next forge trip: that trip's start (w
## itself while it is on one).
static func forge_hold(i: int, w: float) -> float:
	var k := forge_cell_of(i, w)
	var win := forge_window(i, k)
	var a := float(win[0])
	if w < float(win[1]):
		return maxf(a, w) if w >= a - FORGE_EPS else a
	return float(forge_window(i, k + 1)[0])


## The first forge trip of player i that starts in work [w0, w1), or [].
static func _first_trip(i: int, w0: float, w1: float) -> Array:
	var k := forge_cell_of(i, w0)
	for n in 2:
		var win := forge_window(i, k + n)
		if float(win[0]) >= w1:
			return []
		if float(win[0]) >= w0:
			return win
	return []


## The forge trips of player i that start in work [w0, w1), oldest first.
static func _trips_in(i: int, w0: float, w1: float) -> Array:
	var out: Array = []
	for k in range(forge_cell_of(i, w0), forge_cell_of(i, w1) + 1):
		var win := forge_window(i, k)
		if float(win[0]) >= w0 and float(win[0]) < w1:
			out.append(win)
	return out

const BOUGHT := "bought"


## gear() at work w (probe minutes).
static func gear_at_work(i: int, w: float) -> Dictionary:
	var st := state_at_work(i, w)
	var cls := StringName(WorldPlayers.entry(i)["class"])
	var out := {}
	for slot in ItemData.SLOTS:
		var worn: Variant = (st.worn as Dictionary).get(slot)
		if worn == null:
			out[slot] = {"name": "", "grade": 0, "plus": 0, "rarity": 0, "kind": "", "key": ""}
			continue
		var item := _item(i, slot, String(worn[0]))
		out[slot] = {"name": ItemData.name_of(item), "grade": int(item.get("level", 0)), "plus": int(worn[1]),
			"rarity": int(item.get("rarity", 0)), "kind": _kind_of(String(worn[0])), "key": String(worn[0])}
	var wings: Variant = (st.worn as Dictionary).get("wings")
	if wings == null:
		out["wings"] = {"tier": 0, "name": "", "plus": 0}
	else:
		out["wings"] = {"tier": int(st.wtier), "name": ItemData.name_of(_item(i, "wings", String(wings[0]))), "plus": int(wings[1])}
	# A holder of the Legendary Guild Wings (LegendWings) wears that pair (tier 3) over any.
	var legend := LegendWings.ai_item(i)
	if not legend.is_empty():
		out["wings"] = {"tier": 3, "name": String(legend.name), "plus": 0}
	var bought := _bought(i, w, st)
	for slot in bought:
		var item: Dictionary = bought[slot]
		if slot == "wings":
			out["wings"] = {"tier": wing_tier_of(item), "name": ItemData.name_of(item), "plus": int(item.get("plus", 0))}
		else:
			out[slot] = {"name": ItemData.name_of(item), "grade": int(item.get("level", 0)), "plus": int(item.get("plus", 0)),
				"rarity": int(item.get("rarity", 0)), "kind": _kind_of(key_like(item)), "key": BOUGHT}
	var counts := {"set": 0, "divine": 0, HEAVEN: 0, SKY: 0, CHATUR: 0}
	for slot in ItemData.SLOTS:
		var key := ""
		if bought.has(slot):
			key = key_like(bought[slot])
		elif (st.worn as Dictionary).has(slot):
			key = String((st.worn[slot] as Array)[0])
		if counts.has(key):
			counts[key] = int(counts[key]) + 1
	var sim_set := 0
	var sim_divine := 0
	for slot in st.worn:
		var key := String((st.worn[slot] as Array)[0])
		sim_set += 1 if key == "set" else 0
		sim_divine += 1 if key == "divine" else 0
	out["set_pieces"] = maxi(0, int(st.set) - sim_set + int(counts.set))
	out["heaven_pieces"] = int(counts[HEAVEN])
	out["chatur_pieces"] = int(counts[CHATUR]) + (1 if int(out.wings.tier) == WTIER_CHATUR else 0)
	out["sky_pieces"] = int(counts[SKY])
	out["set_name"] = SetGearData.set_label(String(cls))
	out["divine_pieces"] = maxi(0, int(st.divine) - sim_divine + int(counts.divine))
	out["divine_plus"] = divine_plus_of(st)
	var mount := String(st.mount)
	out["mount"] = {} if mount == "" else {"name": String(MountData.info(mount).name), "level": int(st.mounts[mount]), "id": mount}
	return out


## The lowest + among the divine pieces worn (0 with none worn); the ring and amulet, which
## the forge never raises, are left out.
static func divine_plus_of(st: Dictionary) -> int:
	var low := -1
	for slot in st.worn:
		var worn: Array = st.worn[slot]
		if String(worn[0]) == "divine" and DivineGearData.PLUS_SLOTS.has(String(slot)):
			low = int(worn[1]) if low < 0 else mini(low, int(worn[1]))
	return maxi(low, 0)


## The worn pieces at work w as full items (WorldPlayers.equip: what HeroStats reads).
static func equip_at_work(i: int, w: float) -> Dictionary:
	var st := state_at_work(i, w)
	var out := {}
	for slot in st.worn:
		var worn: Array = st.worn[slot]
		var item := _item(i, String(slot), String(worn[0])).duplicate(true)
		if item.is_empty():
			continue
		if EnhanceFx.can_enhance(item):
			item["plus"] = int(worn[1])
		out[slot] = item
	var legend := LegendWings.ai_item(i)
	if not legend.is_empty():
		out["wings"] = legend.duplicate(true)
	var bought := _bought(i, w, st)
	for slot in bought:
		out[slot] = (bought[slot] as Dictionary).duplicate(true)
	return out


## One string for what is worn at work w (changes with a new piece or a +).
static func signature_at_work(i: int, w: float) -> String:
	var st := state_at_work(i, w)
	var parts: PackedStringArray = []
	for slot in ItemData.EQUIP_SLOTS:
		if (st.worn as Dictionary).has(slot):
			var worn: Array = st.worn[slot]
			parts.append("%s:%s+%d" % [slot, worn[0], int(worn[1])])
	var legend := LegendWings.ai_item(i)
	if not legend.is_empty():
		parts.append("legend:%d" % int(legend.legend_week))
	var bought := _bought(i, w, st)
	for slot in ItemData.EQUIP_SLOTS:
		if bought.has(slot):
			var item: Dictionary = bought[slot]
			parts.append("bought:%s:%s:%d:%d" % [slot, ItemData.name_of(item), int(item.get("level", 0)), int(item.get("plus", 0))])
	return ",".join(parts)


static func _bought(i: int, w: float, st: Dictionary) -> Dictionary:
	if not AiOwned.any():
		return {}
	var step := _step_of(w)
	var kept := AiOwned.best(i, step.x, step.y)
	var out := {}
	for slot in kept:
		var own := {}
		var legend := LegendWings.ai_item(i) if slot == "wings" else {}
		if not legend.is_empty():
			own = legend
		else:
			var worn: Variant = (st.worn as Dictionary).get(slot)
			if worn != null:
				own = _item(i, String(slot), String(worn[0])).duplicate()
				if EnhanceFx.can_enhance(own):
					own["plus"] = int(worn[1])
		if AiOwned.worth(kept[slot]) > AiOwned.worth(own):
			out[slot] = kept[slot]
	return out


static func key_like(item: Dictionary) -> String:
	if ChaturGear.is_item(item):
		return CHATUR
	if Star500Gear.is_item(item):
		return HEAVEN
	if Star350Gear.is_item(item):
		return SKY
	if DragonGearData.is_item(item):
		return DRAGON
	if SetGearData.is_item(item):
		return "set"
	if DivineGearData.is_item(item):
		return "divine"
	if StarGearData.is_star(item):
		return "s%d" % int(StarGearData.item_tier(item))
	return BOUGHT


static func wing_tier_of(item: Dictionary) -> int:
	if ChaturGear.is_item(item):
		return WTIER_CHATUR
	if Star500Gear.is_item(item):
		return 5
	if DragonGearData.is_item(item):
		return 4
	if item.has("legend_week"):
		return 3
	return 2 if int(item.get("level", 0)) > Game.MAX_LEVEL else 1


## The mount at work w: {id, level} or {}.
static func mount_at_work(i: int, w: float) -> Dictionary:
	var st := state_at_work(i, w)
	var id := String(st.mount)
	return {} if id == "" else {"id": id, "level": int(st.mounts[id])}


## The state after every event up to work w: {worn {slot: [key, plus]}, wtier, set,
## divine, mounts {id: level}, mount}. Kept per player and event count.
static func state_at_work(i: int, w: float) -> Dictionary:
	var sim := _sim(i, w)
	var n := sim.works.bsearch(w, false)
	# The last two of each player's are kept: one place for an even count, one for an odd.
	var key := i * 2 + (n & 1)
	var hit: Array = _read.get(key, [])
	if not hit.is_empty() and int(hit[0]) == n:
		return hit[1]
	var snap := mini(n / SNAP, sim.snap_at.size() - 1)
	var st := sim.snap(snap)
	for k in range(snap * SNAP, n):
		_apply(st, _tales[sim.told[k]])
	_read[key] = [n, st]
	return st


## The real time between t0 and t1 at which player i's work reaches w (bisection: the
## work only grows while it plays).
static func _time_of(i: int, w: float, t0: float, t1: float, w0: float, w1: float) -> float:
	var lo := t0
	var hi := t1
	if t1 - t0 < 2.0:
		return t1
	for step in 20:
		var mid := (lo + hi) * 0.5
		if WorldPlayers.work_at(i, mid) >= w:
			hi = mid
		else:
			lo = mid
		if hi - lo < 1.0:
			break
	return hi


static func _public(i: int, ev: Dictionary) -> Dictionary:
	var item := String(ev.item)
	if item == "" and ev.has("key"):
		# As the bag names it (ItemData.name_of at +0): a ★50-★500 set piece with its tier first.
		item = ItemData.name_of(_item(i, String(ev.slot), String(ev.key)))
	var out := {"kind": ev.kind, "slot": ev.slot, "from": ev.from, "to": ev.to, "item": item}
	if ev.has("used"):
		out["used"] = ev.used
	if bool(ev.get("up", false)):
		out["up"] = true
	if ev.has("key"):
		out["key"] = ev.key
	# An exchange of hunt points: whose points, and how many of it.
	if ev.has("zone"):
		out["zone"] = ev.zone
		out["n"] = ev.n
	return out


static func _kind_of(key: String) -> String:
	if key == CHATUR:
		return "chatur"
	if key == "set":
		return "set"
	if key == DRAGON:
		return "dragon"
	if key == HEAVEN:
		return "heaven"
	if key == SKY:
		return "sky"
	if key == "divine":
		return "divine"
	if key.begins_with("s"):
		return "star"
	return "level"


# --- Items ---------------------------------------------------------------------------

## The item behind a find key of player i's slot (made once, kept): "b<band>" a level
## band's find, "s<tier>" a star tier's, "divine", "set", "w<n>" its n-th Lv.100 wings,
## "sw" the 100★ wings, "f<level>r<rarity>" a piece a map is hunted for (_plan_finds), DRAGON the Dragon God weapon / wings (DragonGearData).
static func _item(i: int, slot: String, key: String) -> Dictionary:
	# Kept on the player's simulation too (the forge reads them every stretch).
	var own: Sim = _sims.get(i)
	var per: Dictionary = {}
	if own != null:
		var got: Variant = own.items.get(slot)
		if got == null:
			own.items[slot] = per
		else:
			per = got
			var mine: Variant = per.get(key)
			if mine != null:
				return mine
	var item := _make_item(i, slot, key)
	if own != null:
		if per.size() >= ITEMS_KEPT:
			_shed(own, slot, per)
		per[key] = item
	return item


## Pieces kept per player and slot: the one it wears and what was asked for lately. (An old
## one is made again just as it was, from its own seed.)
const ITEMS_KEPT := 4


static func _shed(sim: Sim, slot: String, per: Dictionary) -> void:
	var worn: Variant = (sim.live.worn as Dictionary).get(slot)
	for key: String in per.keys():
		if worn == null or String(worn[0]) != key:
			per.erase(key)


static func _make_item(i: int, slot: String, key: String) -> Dictionary:
	var e := WorldPlayers.entry(i)
	var name := String(e.name)
	var job := StringName(e["class"])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("wgear|%s|%s|%s" % [name, slot, key])
	var item := {}
	if key == "set":
		item = SetGearData.item(String(job), slot)
	elif key == "divine":
		item = DivineGearData.item(job, slot, rng)
	elif key == DRAGON:
		item = DragonGearData.weapon(job, rng) if slot == "weapon" else DragonGearData.wings(job, rng)
	elif key == HEAVEN:
		item = Star500Gear.item(String(job), slot)
	elif key == CHATUR:
		item = ChaturGear.item(String(job), slot)
	elif key == SKY:
		item = Star350Gear.item(String(job), slot)
	elif key == "sw":
		item = StarWingData.item(String(job), rng)
	elif key.begins_with("w"):
		var sim: Sim = _sims.get(i)
		var rarity := int(sim.wing_rarity.get(key, 0)) if sim != null else 0
		item = ItemData.wings(rng, String(job), rarity)
	elif key.begins_with("s"):
		item = StarProgression.item(job, int(key.substr(1)), slot, rng)
	elif key.begins_with("f"):
		item = ItemData.generate(int(key.substr(1).get_slice("r", 0)), job, rng, int(key.get_slice("r", 1)), slot)
	else:
		var find := _band(_sim(i, 0.0), slot, key)
		item = ItemData.generate(find[0], job, rng, find[1], slot)
		if key == "b0" and slot == "weapon" and item.has("base"):
			item["name"] = "%s ของมือใหม่" % ItemData.NAMES[item.base][0]
	item["plus"] = 0
	if item.has("uid"):
		# Its own for good: some looks are drawn from it (ItemLook), so a piece made again
		# must come back with the one it had.
		item["uid"] = "%x%04x" % [hash("wgear_uid|%s|%s|%s" % [name, slot, key]), i & 0xFFFF]
	return item


# --- The simulation ------------------------------------------------------------------

class Sim:
	extends RefCounted
	var rng := RandomNumberGenerator.new()
	var chunks := 0
	var eff := 0.3
	var purple := 0
	var pink := 0
	var chaos := 0
	var feather := 0
	var core := 0
	var scales := 0
	var mats := PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
	## Precomputed finds sorted by work: the work of each, and two bytes for what it is, its
	## slot (ItemData.SLOTS) and its find (_find_key): a list for each cost 17 MB.
	var find_works := PackedFloat64Array()
	var find_what := PackedByteArray()
	## [level, rarity] of the find of each level band, slot after slot (level 0: missed).
	var bands := PackedByteArray()
	var next_find := 0
	## Work at which the divine set's hours are done (the per-kill divine drops start).
	var divine_done := INF
	var live := {}
	## Its events, oldest first: the work of each and what it says (its number in _tales).
	var works := PackedFloat64Array()
	var told := PackedInt32Array()
	## The state every SNAP events (_pack: a state is some twenty Dictionaries and Arrays),
	## one after the other, and where each begins.
	var snaps := PackedByteArray()
	var snap_at := PackedInt32Array()
	var wing_drops := 0
	var wing_rarity := {}
	var rides := false
	var ride_from := 0
	var job := ""
	## The work from which the maze race drives it (MazeWar.drive_from; INF never).
	var maze_from := INF
	## Its items by slot and find key (_item), and the festival's work bounds of the
	## extension running now ([] until read: festival_kill_share).
	var items := {}
	var fest: Array = []
	## Its Santa boxes' hours (SantaBox.ai_plan) as work, [[w0, w1, kind index (SantaBox.ALL: all three), N]] in order,
	## read week by week as the stretches need them (santa_shares; read again once the party
	## EXP or pauses change): the next week to read and the work read up to.
	var sb: Array = []
	var sb_week := -2
	## The work at its first candy (WorldPlayers.candy_from_work; read once; -1: not yet).
	var cd_work := -1.0
	var ch_work := -1.0
	## The work at MountData.EVEN_UNIX (_even_work).
	var even_work := -1.0
	## The work at MountData.RANK_UNIX (_rank_work).
	var rank_work := -1.0
	var sb_cover := -INF
	## The played minute the last box read ends at, and what the work was read with.
	var last_t1 := -INF
	var sb_stamp := PackedFloat64Array()
	## The first of them not yet passed by (santa_shares) and the stretch it was looked for.
	var sb_i := 0
	var sb_w0 := -INF
	## เกาะลอยฟ้าเทพมังกร: the Dragon God's drops on their own rolls, its isle kills so far
	## and the pieces of its class they dropped (worn or spare).
	var drng := RandomNumberGenerator.new()
	var isle_kills := 0.0
	## The isle kills weighed by the item finds' multiplier they were made under (Santa
	## boxes, candies): what the Dragon God's drop rates apply to.
	var isle_luck := 0.0
	## Isle kills of the stretch it reached ★300 in, rolled with the next stretch.
	var isle_carry := 0.0
	var wing_carry := 0.0
	var dragon_weapons := 0
	var dragon_wings := 0
	## ชุดเทวาลัย (HEAVEN): its own rolls, the แก่นเทวาลัย it has and the pieces of its
	## class it found and has not put on yet (slot -> count).
	var hrng := RandomNumberGenerator.new()
	var heaven_core := 0
	var heaven_spare := {}
	## ชุดมังกรฟ้า (SKY): its own rolls and the pieces of its class the isle dropped that it
	## has not put on yet (slot -> count).
	var srng := RandomNumberGenerator.new()
	var sky_spare := {}
	var crng := RandomNumberGenerator.new()
	var steed_rng := RandomNumberGenerator.new()
	## The nine-tailed fox (FoxLoot): the tries of its mount on their own rolls, the work at
	## FoxLoot.OPEN_UNIX (-1: not read), and the next window it took part in with the work it
	## pays at (fox_n: the first window still to look at; fox_due -1: not looked up).
	var fox_rng := RandomNumberGenerator.new()
	var fox_open := -1.0
	var fox_n := 0
	var fox_due := -1.0
	## The window it stands at the stone for next (_fox_away: 0 not looked for yet), from work
	## away_from to away_to (-1: not looked up), and the work it stood there that no stretch has
	## left out yet.
	var away_owed := 0.0
	var away_n := 0
	var away_from := 0.0
	var away_to := -1.0
	var chatur_core := 0
	var chatur_spare := {}
	var csale := 0
	var csale_w := PackedFloat64Array()
	var csale_n := PackedInt32Array()
	## The map plan (MapPlan): the work at OPEN_UNIX (_plan_work; -1: not read), the rolls of what
	## came with it, and the best pair of Lv.100 wings found before it may wear them (-1: none).
	var plan_work := -1.0
	var prng := RandomNumberGenerator.new()
	var wing_spare := -1
	## Its hunt points, a purse a map.
	var purse := {}
	## The forge trips (forge_window): the stretches' worth of forge tries not used yet, and
	## the work of the latest event (the next one never comes before it).
	var credit := 0.0
	var last_w := 0.0
	## Whether anything came in since the last trip that left something undone (new
	## jewels or materials, a new piece): a trip with nothing new to forge is a look.
	var fresh := true

	## Event k as a Dictionary of its own: {w, kind, slot, from, to, item, the extras}.
	func event(k: int) -> Dictionary:
		var ev := {"w": works[k]}
		ev.merge(WorldGear._tales[told[k]])
		return ev

	## All of them (tests).
	func events() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for k in told.size():
			out.append(event(k))
		return out

	## The latest event's `to`, known only once it was applied.
	func set_to(to: int) -> void:
		var ev := WorldGear._tales[told[told.size() - 1]].duplicate()
		ev.to = to
		told[told.size() - 1] = WorldGear._tale(ev)

	## Snapshot k as a state of its own.
	func snap(k: int) -> Dictionary:
		return WorldGear._unpack(snaps, snap_at[k], live.liking)

	func keep_snap() -> void:
		snap_at.append(snaps.size())
		snaps.append_array(WorldGear._pack(live))


## The fixed chunk grid: edges[c] is where chunk c starts (narrow while levelling, wider
## later: CHUNK_GROWTH of the work so far, CHUNK_MIN..CHUNK_MAX probe minutes).
static var _edges := PackedFloat64Array([0.0])
## Sim.mats' slot of มังกรฟ้าเทพ's egg (MountData.ALL's fifth).
const EGG_SLOT := 4
const STEED_SLOT := 5
const FOX_SLOT := 6


static func _edge(c: int) -> float:
	if _edges.is_empty():
		# (Asked before this script's own statics were set: without a start the loop never ends.)
		_edges.append(0.0)
	while _edges.size() <= c + 1:
		var w := _edges[_edges.size() - 1]
		_edges.append(w + clampf(w * CHUNK_GROWTH, CHUNK_MIN, CHUNK_MAX))
	return _edges[c]


## Player i's simulation, run on to cover work w.
static func _sim(i: int, w: float) -> Sim:
	var sim: Sim = _sims.get(i)
	if sim == null:
		sim = _new_sim(i)
		_sims[i] = sim
	if _edge(sim.chunks) <= w:
		_extend(i, sim)
		while _edge(sim.chunks) <= w:
			_run_chunk(i, sim, sim.chunks)
			sim.chunks += 1
	return sim


## An extension of player i's simulation starts: the festival's bounds are read afresh,
## and its Santa hours as work too once the party EXP or pauses they were read with
## changed (they only move the work, not the hours).
static func _extend(i: int, sim: Sim) -> void:
	sim.fest = []
	var stamp := WorldPlayers.work_stamp(i)
	if stamp != sim.sb_stamp:
		sim.sb_stamp = stamp
		sim.sb = []
		sim.sb_week = -2
		sim.sb_cover = -INF
		sim.last_t1 = -INF
		sim.sb_i = 0
		sim.sb_w0 = -INF
		sim.cd_work = -1.0
		sim.ch_work = -1.0
		sim.even_work = -1.0
		sim.rank_work = -1.0
		sim.plan_work = -1.0
		sim.fox_open = -1.0
		sim.fox_due = -1.0
		sim.away_to = -1.0
		FoxLoot.forget(i)


static func _new_sim(i: int) -> Sim:
	var sim := Sim.new()
	var e := WorldPlayers.entry(i)
	var name := String(e.name)
	sim.rng.seed = hash("wgear_sim|%s" % name)
	sim.drng.seed = hash("wgear_dragon|%s" % name)
	sim.hrng.seed = hash("wgear_heaven|%s" % name)
	sim.srng.seed = hash("wgear_sky|%s" % name)
	sim.crng.seed = hash("wgear_chatur|%s" % name)
	sim.steed_rng.seed = hash("wgear_steed|%s" % name)
	sim.fox_rng.seed = hash("wgear_fox|%s" % name)
	sim.prng.seed = hash("wgear_plan|%s" % name)
	sim.eff = WorldPlayers.efficiency(i)
	sim.job = String(e["class"])
	sim.live = {"worn": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": "", "liking": hash("wgear_mount|%s" % name)}
	sim.keep_snap()
	# Who takes up mounts, and from which level: drawn as WorldPlayers always has.
	var mrng := RandomNumberGenerator.new()
	mrng.seed = hash("mount|%s" % name)
	sim.rides = mrng.randf() < WorldPlayers.MOUNT_SHARE
	sim.ride_from = mrng.randi_range(WorldPlayers.MOUNT_FROM.x, WorldPlayers.MOUNT_FROM.y)
	_finds(name, sim)
	sim.maze_from = MazeWar.drive_from(i)
	return sim


## Every find player `name` makes on its way, sorted by work.
## Its finds, worked out for good: into sim.find_works / find_what / bands.
static func _finds(name: String, sim: Sim) -> void:
	var out: Array = []
	sim.bands.resize(ItemData.SLOTS.size() * BANDS * 2)
	for s in ItemData.SLOTS.size():
		var slot := ItemData.SLOTS[s]
		for band in BANDS:
			var start := float(band * 10 + 1)
			var rng := WorldPlayers._find_rng(name, slot, "b%d" % band)
			var at := start + rng.randf() * WorldPlayers.FIND_LEVELS
			var rarity := WorldPlayers._roll_find_rarity(rng)
			var missed := rng.randf() < WorldPlayers.MISS
			if band == 0 and slot == "weapon":
				at = 1.0
				rarity = 0
				missed = false
			if missed:
				continue
			var level := clampi(int(at), int(start), int(start) + 9)
			sim.bands[(s * BANDS + band) * 2] = level
			sim.bands[(s * BANDS + band) * 2 + 1] = rarity
			out.append([work_of_point(at), s, band])
		for k in StarProgression.TIERS.size():
			var tier := int(StarProgression.TIERS[k])
			var start := float(Game.MAX_LEVEL + int(tier))
			var rng := WorldPlayers._find_rng(name, slot, "s%d" % tier)
			var at := start + rng.randf() * WorldPlayers.FIND_STARS
			if rng.randf() < WorldPlayers.STAR_MISS:
				continue
			out.append([work_of_point(at), s, BANDS + k])
	# The divine set as WorldPlayers models it: each piece at its own share of the
	# divine hours played from ★200 (all four by DIVINE_HOURS).
	var base := _steps_at(Game.MAX_LEVEL - 1 + WorldPlayers.DIVINE_STARS)
	var need := WorldPlayers.DIVINE_HOURS * 60.0 * sim.eff
	sim.divine_done = base + need
	for slot in DivineGearData.SLOTS:
		var rng := WorldPlayers._find_rng(name, slot, "divine")
		out.append([base + rng.randf_range(0.12, 1.0) * need, ItemData.SLOTS.find(slot), FOUND_DIVINE])
	out.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for f: Array in out:
		sim.find_works.append(f[0])
		sim.find_what.append(f[1])
		sim.find_what.append(f[2])


## The level bands of ten (sim.bands), and what find n of a player is: a band's (its number),
## a star tier's (BANDS + the tier's), or the divine set's.
const BANDS := 10
const FOUND_DIVINE := 255


static func _find_key(what: int) -> String:
	if what == FOUND_DIVINE:
		return "divine"
	return "b%d" % what if what < BANDS else "s%d" % int(StarProgression.TIERS[what - BANDS])


## [level, rarity] of the find behind key "b<band>" of a slot ([1, 0] for one it missed).
static func _band(sim: Sim, slot: String, key: String) -> Array:
	var at := (ItemData.SLOTS.find(slot) * BANDS + int(key.substr(1))) * 2
	if at < 0 or at >= sim.bands.size() or sim.bands[at] == 0:
		return [1, 0]
	return [sim.bands[at], sim.bands[at + 1]]


## What a find of a level band or star tier is worth at +0.
static func _find_worth(sim: Sim, slot: String, key: String) -> float:
	if key.begins_with("f"):
		return ItemData.gear_power(int(key.substr(1).get_slice("r", 0))) * ItemData.rarity_mult(int(key.get_slice("r", 1)), 0.2)
	if key.begins_with("s"):
		return ItemData.gear_power(Game.MAX_LEVEL + int(key.substr(1))) * ItemData.rarity_mult(3, 0.2)
	var f := _band(sim, slot, key)
	return ItemData.gear_power(f[0]) * ItemData.rarity_mult(f[1], 0.2)


static func _steps_at(k: int) -> float:
	var steps := WorldPlayers._steps()
	return steps[clampi(k, 0, steps.size() - 1)]


## Work (probe minutes) at point p (Lv.1-100 with the part of the level, then 100 + stars).
static func work_of_point(p: float) -> float:
	var steps := WorldPlayers._steps()
	var k := clampi(int(floor(p)) - 1, 0, steps.size() - 1)
	if k >= steps.size() - 1:
		return steps[k]
	return steps[k] + (p - floor(p)) * (steps[k + 1] - steps[k])


## [level, stars] at work w.
static func _step_of(w: float) -> Vector2i:
	var steps := WorldPlayers._steps()
	var k := clampi(steps.bsearch(w, false) - 1, 0, steps.size() - 1)
	return Vector2i(mini(k + 1, Game.MAX_LEVEL), clampi(k - (Game.MAX_LEVEL - 1), 0, Game.PARAGON_MAX))


static func kills_per_minute(level: int, stars: int) -> float:
	if level < Game.MAX_LEVEL:
		return _lerp(KILLS_LEVEL, level)
	if stars >= ISLE_STARS:
		return KILLS_ISLE * isle_share() + KILLS_ENDGAME * (1.0 - isle_share())
	if stars >= ENDGAME_STARS:
		return KILLS_ENDGAME
	return _lerp(KILLS_STAR, stars)


## The share of a ★300 player's kills made on เกาะลอยฟ้าเทพมังกร: the share of its
## sessions WorldPlayers.session_zone sends there.
static func isle_share() -> float:
	return float(WorldPlayers.ISLE_SHARE) / 100.0


## The work (probe minutes) at which a player reaches ★300 and the isle opens to it.
static func isle_work() -> float:
	var steps := WorldPlayers._steps()
	return steps[mini(Game.MAX_LEVEL - 1 + ISLE_STARS, steps.size() - 1)]


## The work at which a player reaches ★1 and the star fields open to it.
static func star_work() -> float:
	var steps := WorldPlayers._steps()
	return steps[mini(Game.MAX_LEVEL, steps.size() - 1)]


static func _lerp(table: Array, x: int) -> float:
	for k in range(1, table.size()):
		if x <= int(table[k][0]):
			var a: Array = table[k - 1]
			var b: Array = table[k]
			return lerpf(float(a[1]), float(b[1]), clampf(float(x - int(a[0])) / float(maxi(1, int(b[0]) - int(a[0]))), 0.0, 1.0))
	return float(table[-1][1])


## A count with mean `mean`: its whole part, and one more at the chance of its fraction.
static func _count(rng: RandomNumberGenerator, mean: float) -> int:
	var whole := int(mean)
	return whole + (1 if rng.randf() < mean - float(whole) else 0)


static func _emit(sim: Sim, w: float, kind: String, slot: String, from: int, to: int, item: String, extra := {}) -> void:
	var ev := {"kind": kind, "slot": slot, "from": from, "to": to, "item": item}
	for key in extra:
		ev[key] = extra[key]
	_apply(sim.live, ev)
	sim.works.append(w)
	sim.told.append(_tale(ev))
	if sim.told.size() % SNAP == 0:
		sim.keep_snap()


## The number of what `ev` says in _tales, written down there the first time it is said.
static func _tale(ev: Dictionary) -> int:
	# The place it is looked for first; two that fall on the same one stand side by side.
	var at := ev.hash()
	while true:
		var hit: int = _tale_at.get(at, -1)
		if hit < 0:
			break
		if _same_tale(_tales[hit], ev):
			return hit
		at += 1
	_tales.append(ev)
	_tale_at[at] = _tales.size() - 1
	return _tales.size() - 1


## The same keys in the same order with the same values (of the same types).
static func _same_tale(a: Dictionary, b: Dictionary) -> bool:
	return a.keys() == b.keys() and a.values() == b.values()


## A state as bytes: two for each number and each word (_word). In the order its Dictionaries
## are in, so that one read back answers in the same order.
static func _pack(st: Dictionary) -> PackedByteArray:
	var out := PackedInt32Array([st.wtier, st.set, st.divine, _word(st.mount), st.worn.size(), st.dv.size(), st.mounts.size()])
	for slot: String in st.worn:
		out.append(_word(slot))
		out.append(_word(st.worn[slot][0]))
		out.append(st.worn[slot][1])
	for part: Dictionary in [st.dv, st.mounts]:
		for key: String in part:
			out.append(_word(key))
			out.append(part[key])
	var bytes := PackedByteArray()
	bytes.resize(out.size() * 2)
	for k in out.size():
		bytes.encode_s16(k * 2, out[k])
	return bytes


## The state _pack wrote at `at`.
static func _unpack(bytes: PackedByteArray, at: int, liking: int) -> Dictionary:
	var worn := {}
	var dv := {}
	var mounts := {}
	var st := {"worn": worn, "dv": dv, "wtier": bytes.decode_s16(at), "set": bytes.decode_s16(at + 2), "divine": bytes.decode_s16(at + 4),
		"mounts": mounts, "mount": _words[bytes.decode_s16(at + 6)], "liking": liking}
	var k := at + 14
	for n in bytes.decode_s16(at + 8):
		worn[_words[bytes.decode_s16(k)]] = [_words[bytes.decode_s16(k + 2)], bytes.decode_s16(k + 4)]
		k += 6
	for n in bytes.decode_s16(at + 10):
		dv[_words[bytes.decode_s16(k)]] = bytes.decode_s16(k + 2)
		k += 4
	for n in bytes.decode_s16(at + 12):
		mounts[_words[bytes.decode_s16(k)]] = bytes.decode_s16(k + 2)
		k += 4
	return st


## The words of the states (slots, find keys, mounts), each once, and its number.
static var _words := PackedStringArray()
static var _word_at := {}


static func _word(what: String) -> int:
	var at: int = _word_at.get(what, -1)
	if at < 0:
		at = _words.size()
		_words.append(what)
		_word_at[what] = at
	return at


## Applies one event to a state (the simulation and every replay share it).
static func _apply(st: Dictionary, ev: Dictionary) -> void:
	var slot := String(ev.slot)
	var worn: Dictionary = st.worn
	match String(ev.kind):
		"drop":
			worn[slot] = [String(ev.key), 0]
			if slot == "wings":
				st.wtier = int(ev.get("wtier", 1))
			# The Dragon God weapon stands in for the 250★ set's weapon: the set count
			# it wears comes with the event.
			if ev.has("set"):
				st.set = int(ev.set)
		"swap":
			# An exchange of hunt points: a piece that goes on has its key.
			if ev.has("key"):
				worn[slot] = [String(ev.key), 0]
				if slot == "wings":
					st.wtier = int(ev.get("wtier", 1))
				if ev.has("set"):
					st.set = int(ev.set)
		"enhance_ok":
			(worn[slot] as Array)[1] = int(ev.to)
		"tier_up":
			# The worn piece one tier up at the forge: the new tier's piece at +0 (the + is
			# not carried up; a ★250 set piece leaving for the ★350 one takes the set count
			# with it).
			worn[slot] = [String(ev.key), int(ev.get("plus", 0))]
			if ev.has("set"):
				st.set = int(ev.set)
		"chatur_up":
			worn[slot] = [CHATUR, 0]
			if slot == "wings":
				st.wtier = WTIER_CHATUR
		"divine_piece":
			var dv: Dictionary = st.dv
			dv[slot] = int(dv.get(slot, 0)) + 1
			if bool(ev.get("wear", false)):
				# A found one comes at +0, and so does one upgraded from the worn ★200 piece.
				worn[slot] = ["divine", int(ev.get("plus", 0))]
			st.divine = _divine_count(st)
		"set_piece":
			# The +10 divine piece it wore there went into the forge (the jewellery's
			# Lotus Scales are no piece of its gear).
			if String(ev.get("used", "")).begins_with("divine_"):
				var dv: Dictionary = st.dv
				dv[slot] = int(dv.get(slot, 0)) - 1
				st.divine = _divine_count(st)
			worn[slot] = ["set", 0]
			st.set = int(ev.to)
		"wings_up":
			var plus := int((worn["wings"] as Array)[1]) if worn.has("wings") else 0
			worn["wings"] = [String(ev.key), plus]
			st.wtier = int(ev.to)
		"mount_up":
			st.mounts[String(ev.id)] = int(ev.to)
			st.mount = _best_mount(st.mounts, int(st.get("liking", 0)))


## The mount it rides: of those worth the most it has (MountData.worth) the one it likes best
## (`liking`, its own for good). Not `ranked`: as it chose while all were equal, by level alone.
static func _best_mount(mounts: Dictionary, liking: int, ranked := true) -> String:
	var best := ""
	var best_worth := 0.0
	var best_like := 0
	for m in MountData.ALL:
		var level := int(mounts.get(m, 0))
		var worth := MountData.worth(m, level) if ranked else float(level)
		if worth <= 0.0 or worth < best_worth:
			continue
		var like := hash("%d|%s" % [liking, m])
		if worth > best_worth or like > best_like:
			best = m
			best_worth = worth
			best_like = like
	return best


## The mount (its place in MountData.ALL) its next try goes to with `chaos` jewels to spend,
## -1 for none. The fox whenever it has an orb (each window it fought in gives one: _fox_prizes),
## the dark steed whenever it has a horn, then the one it rides, up to the top level (an ordinary
## one is no use beside a hard one); its first is whichever it has the material of, the hard ones
## first. While all were equal (not `ranked`): the one of its highest level, then the fox. Before
## that (`uneven`): the sky dragon and the dark steed whenever it had an egg or a horn, else the
## first of ORDER not at the top.
static func _mount_to_make(sim: Sim, chaos: int, uneven: bool, ranked: bool) -> int:
	var mounts: Dictionary = sim.live.mounts
	var order: Array = [EGG_SLOT, STEED_SLOT]
	if uneven:
		for k in MountData.ORDER.size():
			if int(mounts.get(MountData.ORDER[k], 0)) < MountData.MAX_LEVEL:
				order.append(k)
				break
	else:
		var own := MountData.ALL.find(_best_mount(mounts, sim.live.liking, ranked))
		order = range(MountData.ALL.size() - 1, -1, -1)
		if own >= 0:
			order = [FOX_SLOT, STEED_SLOT, own] if ranked else [own, FOX_SLOT]
	for k: int in order:
		var id: String = MountData.ALL[k]
		var lv := int(mounts.get(id, 0))
		if lv >= MountData.MAX_LEVEL:
			continue
		var step := MountData.cost_before(id, lv + 1) if uneven else MountData.cost(id, lv + 1)
		if sim.mats[k] >= int(step.mat) and chaos >= int(step.chaos):
			return k
	return -1


## Player i's work when the mounts became equal in price and odds (MountData.EVEN_UNIX).
static func _even_work(i: int, sim: Sim) -> float:
	if sim.even_work < 0.0:
		sim.even_work = WorldPlayers.work_at(i, float(MountData.EVEN_UNIX))
	return sim.even_work


## Player i's work when the hard mounts got their head start (MountData.RANK_UNIX).
static func _rank_work(i: int, sim: Sim) -> float:
	if sim.rank_work < 0.0:
		sim.rank_work = WorldPlayers.work_at(i, float(MountData.RANK_UNIX))
	return sim.rank_work


## Off in the tests that hold the world players to the pace from before the map plan.
static var plan_on := true


## Player i's work when the map plan starts (MapPlan.OPEN_UNIX): a stretch that begins at it or
## later goes by the plan, one that began before stays all of it as it was.
static func _plan_work(i: int, sim: Sim) -> float:
	if sim.plan_work < 0.0:
		sim.plan_work = WorldPlayers.work_at(i, float(MapPlan.OPEN_UNIX)) if plan_on else INF
	return sim.plan_work


## The drop chance of the material of MountData.ALL[k] over the work w0-w1: before the
## mounts became equal its own, after it the shared one, a stretch across both by its shares.
static func _mount_drop(i: int, sim: Sim, k: int, w0: float, w1: float) -> float:
	var was := float(MountData.BEFORE[MountData.ALL[k]].drop)
	if is_equal_approx(was, MountData.DROP):
		return was
	var since := clampf((w1 - maxf(w0, _even_work(i, sim))) / maxf(w1 - w0, 0.0001), 0.0, 1.0)
	return lerpf(was, MountData.DROP, since)


static func _divine_count(st: Dictionary) -> int:
	var n := 0
	for slot in st.dv:
		if int(st.dv[slot]) > 0:
			n += 1
	return n


## The worth of a worn piece with its + (finds of the level and star tiers compared).
static func _worn_worth(sim: Sim, slot: String) -> float:
	var worn: Variant = (sim.live.worn as Dictionary).get(slot)
	if worn == null:
		return -1.0
	var key := String(worn[0])
	if key == "set" or key == "divine" or key == DRAGON or key == HEAVEN or key == SKY or key == CHATUR:
		return INF
	return _find_worth(sim, slot, key) * (1.0 + HeroStats.PLUS_BONUS * float(int(worn[1])))


## One chunk of play: what its kills bring, then the stretch in the order of its work:
## its finds at their own work, the kills' drops a little way in (DROP_AT), and its forge
## trips (forge_window): the forge runs only there, with what it has gathered by then, and
## its events are stamped inside the trip. Every event comes after the one
## before it (a trip running on past the stretch's end pushes the next stretch's on: last_w).
static func _run_chunk(i: int, sim: Sim, c: int) -> void:
	var w0 := _edge(c)
	var w1 := _edge(c + 1)
	var step := _step_of((w0 + w1) * 0.5)
	var level := step.x
	var stars := step.y
	var live: Dictionary = sim.live
	var worn: Dictionary = live.worn
	# What the kills of this stretch drop (rolled before the finds, which roll nothing). Its
	# work inside the festival (EXP x3) took a third of the kills, and their jewels dropped
	# x3 (festival_kill_share).
	var rng := sim.rng
	var share: Array = festival_kill_share(i, w0, w1, sim)
	# Its Santa boxes (santa_shares): an EXP boost's work took 1/N of the kills, an item
	# boost's kills drop their items N times, a jewel boost's their jewels and materials.
	var santa := santa_shares(i, sim, w0, w1)
	var top := level >= Game.MAX_LEVEL
	var under := 0.0
	if top and stars >= ChaturGear.STARS:
		if sim.ch_work < 0.0:
			sim.ch_work = WorldPlayers.work_at(i, float(ChaturGear.OPEN_UNIX))
		under = underworld_share() * clampf((w1 - maxf(w0, sim.ch_work)) / (w1 - w0), 0.0, 1.0)
	var all_kills := (w1 - w0) * kills_per_minute(level, stars)
	# (None of them while it stood at the nine-tailed fox's stone.)
	var hunts := float(santa[0]) * (1.0 - _fox_away(i, sim, w0, w1))
	var kills := all_kills * float(share[0]) * hunts
	var gm := float(santa[1])
	var jm := float(santa[2])
	var jewel_kills := all_kills * float(share[1]) * hunts * jm
	# (The festival's x3 is on every drop: on the items and materials of the real kills too.)
	var fest := float(share[1]) / float(share[0])
	gm *= fest
	jm *= fest
	var endgame := top and stars >= ENDGAME_STARS
	# The maze race (MazeWar): a player in it buys and trades for more jewels to forge up.
	var driven := top and w0 >= sim.maze_from
	var diligence := JEWEL_DILIGENCE * ZEAL * (MazeWar.JEWEL_DRIVE if driven else 1.0)
	if endgame:
		sim.purple += _count(rng, jewel_kills * float(EndgameFields.JEWEL_DROP.purple) * diligence)
		sim.pink += _count(rng, jewel_kills * float(EndgameFields.JEWEL_DROP.pink) * diligence)
		sim.chaos += _count(rng, jewel_kills * float(EndgameFields.JEWEL_DROP.chaos) * diligence)
		sim.core += _count(rng, kills * (1.0 - under) * jm * EndgameFields.SET_CORE_DROP * ZEAL)
		sim.scales += _count(rng, kills * (1.0 - under) * jm * SCALE_DROP * ZEAL)
	else:
		sim.purple += _count(rng, jewel_kills * float(ItemData.JEWEL_DROP.purple) * diligence)
		sim.pink += _count(rng, jewel_kills * float(ItemData.JEWEL_DROP.pink) * diligence)
		sim.chaos += _count(rng, jewel_kills * float(ItemData.JEWEL_DROP.chaos) * diligence)
	if top:
		var field_star := ENDGAME_STARS if endgame else 0
		if not endgame:
			for k in StarProgression.REGIONS.size():
				if stars >= int(StarProgression.ENTRY[k]):
					field_star = int(StarProgression.ENTRY[k])
		sim.feather += _count(rng, kills * jm * ItemData.feather_chance(field_star) * diligence)
	for k in MountData.ORDER.size():
		sim.mats[k] += _count(rng, kills * jm * _mount_drop(i, sim, k, w0, w1))
	# From the map plan's opening on its sessions go by the plan's bands (★500: as ever), and its
	# maps give what each is hunted for.
	var planned := w0 >= _plan_work(i, sim)
	var banded := planned and top and stars >= ENDGAME_STARS and stars < UnderworldData.ENTRY_STAR
	if top and stars >= HeavenRealmData.ENTRY_STAR:
		var heaven := WorldPlayers.zone_share(level, stars, HeavenRealmData.ID) if banded else heaven_share()
		_heaven_drops(sim, (w1 - w0) * heaven * (1.0 - under) * KILLS_ENDGAME * float(share[0]) * hunts, gm, jm)
	if under > 0.0:
		_underworld_drops(i, sim, (w1 - w0) * under * KILLS_UNDERWORLD * float(share[1]) * hunts, w1)
	if planned:
		_plan_gains(sim, level, stars, kills, (w1 - w0) * float(share[0]) * hunts, jm)
	sim.fresh = true
	# The stretch in the order of its work. A stretch without a trip saves its tries for
	# the next one (credit), so the forge's pace stays as it was.
	# (Only the first trip is looked up unless there is forging to share out: cheap.)
	var first := _first_trip(i, w0, w1)
	var forged := first.is_empty()
	sim.credit = minf(sim.credit + 1.0, CREDIT_MAX)
	var drop_at := w0 + (w1 - w0) * DROP_AT
	var dropped := false
	var at := maxf(w0, sim.last_w)
	while true:
		var fw := INF
		if sim.next_find < sim.find_works.size() and sim.find_works[sim.next_find] < w1:
			fw = sim.find_works[sim.next_find]
		var tw: float = INF if forged else float(first[0])
		var dw := INF if dropped else drop_at
		if fw == INF and tw == INF and dw == INF:
			break
		if fw <= dw and fw <= tw:
			var slot := ItemData.SLOTS[sim.find_what[sim.next_find * 2]]
			var key := _find_key(sim.find_what[sim.next_find * 2 + 1])
			sim.next_find += 1
			at = maxf(at, fw)
			if key == "divine":
				var wear := not worn.has(slot) or String(worn[slot][0]) not in ["set", "divine", DRAGON, HEAVEN, SKY, CHATUR]
				_emit(sim, at, "divine_piece", slot, int(live.divine), 0, "", {"wear": wear, "key": "divine"})
				sim.set_to(int(live.divine))
			elif _find_worth(sim, slot, key) > _worn_worth(sim, slot):
				_emit(sim, at, "drop", slot, int(worn[slot][1]) if worn.has(slot) else 0, 0, "", {"key": key})
			sim.fresh = true
		elif dw <= tw:
			dropped = true
			at = maxf(at, drop_at)
			var d0 := sim.told.size()
			_drops(i, sim, at, w0, w1, kills * (1.0 - under), float(share[0]) * hunts * (1.0 - under), top, endgame, stars, gm,
				WorldPlayers.zone_share(level, stars, SkyIsleData.ID) if banded else isle_share())
			if planned:
				_plan_finds(sim, at, level, stars, kills, (w1 - w0) * float(share[0]) * hunts, gm)
			if sim.told.size() > d0:
				sim.fresh = true
			# Spread up to whatever comes next in the stretch.
			var upto := minf(w1, minf(fw, tw))
			at = _stamp(sim, d0, at, maxf(upto, at), at)
		else:
			# The stretch's forging (its tries: the stretches' since the last trip), shared out
			# in order over its trips: what it can pay for at the first, the rest at the
			# next ones (one forge a stretch, as it always was). What it finds meanwhile
			# comes after them.
			var f0 := sim.told.size()
			if stars >= FoxShrineData.ENTRY_STAR:
				_fox_prizes(i, sim, at)
			if planned:
				_swap(i, sim, at)
			if sim.fresh:
				# Left with tries undone (and so with nothing it can pay for), it only forges
				# again once something new comes in.
				sim.fresh = _forge(sim, at, level, stars, sim.credit, sim.rides and at < _even_work(i, sim), sim.rides and at >= _rank_work(i, sim))
			sim.credit = 0.0
			forged = true
			var n := sim.told.size() - f0
			if n > 0:
				var trips := _trips_in(i, w0, w1)
				var k := trips.size()
				for m in k:
					var win: Array = trips[m]
					var e0 := f0 + n * m / k
					var e1 := f0 + n * (m + 1) / k
					if e1 > e0:
						at = _stamp_part(sim, e0, e1, maxf(float(win[0]), at), float(win[1]), FORGE_MARGIN)
	if not sim.works.is_empty():
		sim.last_w = sim.works[sim.works.size() - 1]


## Stamps the events from index e0 on evenly between work a and b (a margin of each end
## kept clear), in their order; the work of the last one (`at` when there is none).
static func _stamp(sim: Sim, e0: int, a: float, b: float, at: float, margin := 0.0) -> float:
	var count := sim.told.size() - e0
	if count <= 0:
		return at
	if b <= a:
		b = a + 0.001
	var lo := a + (b - a) * margin
	var span := (b - a) * (1.0 - 2.0 * margin)
	var ws := a
	for k in count:
		ws = lo + span * float(k + 1) / float(count + 1)
		sim.works[e0 + k] = ws
	return ws


## _stamp for the events from index e0 to e1 (before e1).
static func _stamp_part(sim: Sim, e0: int, e1: int, a: float, b: float, margin: float) -> float:
	if b <= a:
		b = a + 0.001
	var count := e1 - e0
	var lo := a + (b - a) * margin
	var span := (b - a) * (1.0 - 2.0 * margin)
	var ws := a
	for k in count:
		ws = lo + span * float(k + 1) / float(count + 1)
		sim.works[e0 + k] = ws
	return ws


## The drops of a stretch's kills: more divine pieces of its own class once the set's
## hours are done, Lv.100 wings in the star fields, the Dragon God's on the isle.
static func _drops(i: int, sim: Sim, at: float, w0: float, w1: float, kills: float, kill_share: float, top: bool, endgame: bool, stars: int, gm := 1.0, isle := isle_share()) -> void:
	var rng := sim.rng
	var live: Dictionary = sim.live
	var worn: Dictionary = live.worn
	# More divine pieces of its own class once the set's hours are done (a forged one
	# is made good this way): DIVINE_DROP a kill, its own class's at OWN_CLASS_DROP.
	if endgame and w0 >= sim.divine_done:
		for n in _count(rng, kills * gm * DIVINE_DROP * ItemData.OWN_CLASS_DROP * ZEAL):
			var slot: String = DivineGearData.SLOTS[rng.randi() % DivineGearData.SLOTS.size()]
			var wear := not worn.has(slot) or String(worn[slot][0]) not in ["set", "divine", DRAGON, HEAVEN, SKY, CHATUR]
			at += 0.0001
			_emit(sim, at, "divine_piece", slot, int(live.divine), 0, "", {"wear": wear, "key": "divine"})
			sim.set_to(int(live.divine))
	# Lv.100 wings of its own class in the star fields; a better pair is worn.
	# The isle drops none (its kills are left out). Its kills are the stretch's work from
	# ★300 on; those of the stretch it reaches ★300 in are rolled with the next one, so
	# every Dragon God piece falls at ★300 or later.
	var isle_kills := maxf(0.0, w1 - maxf(w0, isle_work())) * KILLS_ISLE * isle * kill_share
	if w0 < isle_work():
		sim.isle_carry += isle_kills
	else:
		isle_kills += sim.isle_carry
		sim.isle_carry = 0.0
	if top and stars >= 1 and int(live.wtier) < 2:
		var field_kills := kills - maxf(0.0, w1 - maxf(w0, isle_work())) * KILLS_ISLE * isle * kill_share
		# The stretch it reaches ★1 in: only its kills from there on, rolled with the next one,
		# so nobody has Lv.100 wings at Lv.99.
		var from := star_work()
		if w0 < from:
			sim.wing_carry += field_kills * clampf((w1 - from) / (w1 - w0), 0.0, 1.0)
			field_kills = 0.0
		else:
			field_kills += sim.wing_carry
			sim.wing_carry = 0.0
		for n in _count(rng, maxf(0.0, field_kills) * gm * WING_DROP * ItemData.OWN_CLASS_DROP):
			var r := rng.randf()
			var rarity := 4 if r < 0.03 else (3 if r < 0.12 else (2 if r < 0.30 else (1 if r < 0.60 else 0)))
			var have_r := int(sim.wing_rarity.get(String(worn.wings[0]), -1)) if worn.has("wings") else -1
			if rarity > have_r:
				sim.wing_drops += 1
				var key := "w%d" % sim.wing_drops
				sim.wing_rarity[key] = rarity
				at += 0.0001
				if worn.has("wings"):
					_emit(sim, at, "drop", "wings", int(worn.wings[1]), 0, "", {"key": key})
				else:
					_emit(sim, at, "wings_up", "wings", 0, 1, "", {"key": key})
	if isle_kills > 0.0 and w0 >= isle_work():
		_isle_drops(sim, at, isle_kills, gm, _mount_drop(i, sim, EGG_SLOT, w0, w1))


# --- The map plan ---------------------------------------------------------------------

## What each map is hunted for from MapPlan.OPEN_UNIX on (MapPlan.feature, its hunt points,
## its field events), for the world players by a person's own odds: the plain chances, a kill
## a try, its own class's pieces at OWN_CLASS_DROP, no JEWEL_DILIGENCE and no ZEAL, no points
## for a boss (they hunt the camps) and EVENT_PART of the events alone. So a probe hour of
## theirs never brings more of it than a person's at the same place. All on rolls of its own
## (Sim.prng), from the first stretch that begins after the opening: nothing before it moves.
const EVENT_PART := 1.0 / float(MapLife.EVENT_ONE_IN)
## Hunt points an ordinary kill of a camp comes to (one in ten an elite: ELITE_SHARE).
const KILL_POINTS := float(MapPlan.POINTS.normal) * (1.0 - ELITE_SHARE) + float(MapPlan.POINTS.elite) * ELITE_SHARE


## The maps a player of `level` and `stars` hunts in (WorldPlayers.zone_share), worked out once
## a band: [[map, its part of the play, its feature, the jewels and points of a probe minute
## there from the events [purple, pink, chaos, points], the event leaders' kills' worth of the
## feature a probe minute, the doubled finds a kill [purple, pink, chaos, core, scale]], ...].
static func plan_parts(level: int, stars: int) -> Array:
	var key := WorldPlayers.hunting_zone(level, stars)
	var band := String(key) if stars < ENDGAME_STARS else "%d" % (mini(stars, Game.PARAGON_MAX) / 50)
	if _plan_parts.has(band):
		return _plan_parts[band]
	var out: Array = []
	for zone in MapPlan.order():
		var part := WorldPlayers.zone_share(level, stars, zone)
		if part <= 0.0:
			continue
		var feature := MapPlan.feature(zone)
		var pay := MapLife.event_worth(zone)
		var often := 60.0 / float(MapPlan.EVENT_PERIOD) * EVENT_PART
		var events := [often * float(pay.purple), often * float(pay.pink), often * float(pay.chaos), often * EVENT_POINTS]
		var twice := [0.0, 0.0, 0.0, 0.0, 0.0]
		if String(feature.kind) == "double":
			if (feature.what as Array).has("jewel"):
				twice = [float(EndgameFields.JEWEL_DROP.purple), float(EndgameFields.JEWEL_DROP.pink), float(EndgameFields.JEWEL_DROP.chaos), 0.0, 0.0]
			if (feature.what as Array).has("core"):
				twice[3] = EndgameFields.SET_CORE_DROP
			if (feature.what as Array).has("scale"):
				twice[4] = SCALE_DROP
		out.append([zone, part, feature, events, often * float(pay.feature), twice])
	_plan_parts[band] = out
	return out


static var _plan_parts := {}


## What a stretch of `kills` kills in `minutes` probe minutes brings that is no piece of gear:
## the doubled jewels, set cores and Lotus Scales, hunt points, and its part of the events.
static func _plan_gains(sim: Sim, level: int, stars: int, kills: float, minutes: float, jm: float) -> void:
	var rng := sim.prng
	var got := [0.0, 0.0, 0.0, 0.0, 0.0]
	for row: Array in plan_parts(level, stars):
		var part: float = row[1]
		var events: Array = row[3]
		var twice: Array = row[5]
		sim.purse[row[0]] = float(sim.purse.get(row[0], 0.0)) + part * (kills * KILL_POINTS + minutes * float(events[3]))
		var tries := part * (kills + minutes * float(row[4]))
		for k in 3:
			got[k] += part * minutes * float(events[k]) + tries * float(twice[k])
		got[3] += tries * float(twice[3])
		got[4] += tries * float(twice[4])
	sim.purple += _count(rng, float(got[0]) * jm)
	sim.pink += _count(rng, float(got[1]) * jm)
	sim.chaos += _count(rng, float(got[2]) * jm)
	if float(got[3]) > 0.0:
		sim.core += _count(rng, float(got[3]) * jm)
	if float(got[4]) > 0.0:
		sim.scales += _count(rng, float(got[4]) * jm)


## The hunt points a field event pays on average.
const EVENT_POINTS := float(MapPlan.POINTS.chest + MapPlan.POINTS.horde + MapPlan.POINTS.leader) / 3.0


## The pieces of gear a stretch's kills (`minutes` probe minutes of them) bring of it, emitted
## from `at` on as _drops' are: one more piece of the level field's own slot, put on when it is
## better; Lv.100 wings of ประตูนรก, kept until it may wear them; one more roll for a divine
## piece in the lotus sanctum. (The leaders' own rolls in the maps whose table is their feature
## are left out: a world player gets less there than a person, never more.)
static func _plan_finds(sim: Sim, at: float, level: int, stars: int, kills: float, minutes: float, gm: float) -> void:
	var rng := sim.prng
	var worn: Dictionary = sim.live.worn
	for row: Array in plan_parts(level, stars):
		var feature: Dictionary = row[2]
		if String(feature.kind) == "own":
			continue
		var zone: StringName = row[0]
		var here := float(row[1]) * (kills + minutes * float(row[4])) * gm * ItemData.OWN_CLASS_DROP
		match String(feature.kind):
			"slot":
				var slot := String(feature.slot)
				var best := -1
				for n in _count(rng, here * float(feature.chance)):
					best = maxi(best, maxi(int(feature.rarity), ItemData.roll_rarity(rng)))
				if best >= 0:
					# (As high as what it fights there, never above its own level.)
					var key := _plan_key(zone, _step_of(at).x, best)
					if _find_worth(sim, slot, key) > _worn_worth(sim, slot):
						at += 0.0001
						_emit(sim, at, "drop", slot, int(worn[slot][1]) if worn.has(slot) else 0, 0, "", {"key": key})
			"wing":
				for n in _count(rng, here * float(feature.chance)):
					sim.wing_spare = maxi(sim.wing_spare, _wing_grade(rng))
			"double":
				if (feature.what as Array).has("divine"):
					for n in _count(rng, here * DIVINE_DROP):
						var slot: String = DivineGearData.SLOTS[rng.randi() % DivineGearData.SLOTS.size()]
						var wear := not worn.has(slot) or String(worn[slot][0]) not in ["set", "divine", DRAGON, HEAVEN, SKY, CHATUR]
						at += 0.0001
						_emit(sim, at, "divine_piece", slot, int(sim.live.divine), 0, "", {"wear": wear, "key": "divine"})
						sim.set_to(int(sim.live.divine))
	if sim.wing_spare >= 0 and _step_of(at).x >= Game.MAX_LEVEL:
		at += 0.0001
		_spare_wings(sim, at, "drop", {})


## The find key of a piece of `zone`'s own slot at a player's `level`, of grade `rarity`.
static func _plan_key(zone: StringName, level: int, rarity: int) -> String:
	return "f%dr%d" % [clampi(level, 1, int(MapPlan.MAPS[zone].to)), rarity]


## The grade of a pair of Lv.100 wings (as ItemData.wings rolls it).
static func _wing_grade(rng: RandomNumberGenerator) -> int:
	var r := rng.randf()
	return 4 if r < 0.03 else (3 if r < 0.12 else (2 if r < 0.30 else (1 if r < 0.60 else 0)))


## Puts on the pair of Lv.100 wings it has kept, when it beats the one it wears: an event of
## `kind` with the `extra` ("drop", or its first pair's "wings_up"; "swap").
static func _spare_wings(sim: Sim, at: float, kind: String, extra: Dictionary) -> void:
	var worn: Dictionary = sim.live.worn
	var grade := sim.wing_spare
	sim.wing_spare = -1
	var have := int(sim.wing_rarity.get(String(worn.wings[0]), -1)) if worn.has("wings") else -1
	if int(sim.live.wtier) >= 2 or grade <= have:
		return
	sim.wing_drops += 1
	var key := "w%d" % sim.wing_drops
	sim.wing_rarity[key] = grade
	if kind == "drop" and not worn.has("wings"):
		_emit(sim, at, "wings_up", "wings", 0, 1, "", {"key": key})
	else:
		_emit(sim, at, kind, "wings", 0, 0, "", {"key": key}.merged(extra))


# --- Its exchanges of hunt points ---------------------------------------------------------

## On a forge trip it spends each map's hunt points on what it can use (HuntPoints.OFFERS, a
## person's prices): a better piece of the map's slot, wings when it has none, a ★ piece it may
## wear, the 250★ set's scales, divine pieces and cores, forge jewels, the Dragon God's weapon
## and the isle's eggs, ชุดเทวาลัย pieces, จตุรเทพ cores and jewellery and the steed's horns.
## What it can not use stays in the purse. Each is one "swap" event ({zone, n: how many}) the
## chat can tell of; a piece that goes on carries its key.
static func _swap(i: int, sim: Sim, at: float) -> void:
	var now := _step_of(at)
	var stars := now.y if now.x >= Game.MAX_LEVEL else 0
	for zone: StringName in sim.purse:
		if float(sim.purse[zone]) < MapLife.cheapest(zone):
			continue
		for guard in SWAPS_MAX:
			var pick := _swap_pick(i, sim, zone, now.x, stars)
			if pick.is_empty():
				break
			var price := MapLife.cost(zone, String(pick.id), String(pick.get("choice", "")))
			var n := mini(int(pick.get("n", 1)), int(float(sim.purse[zone]) / price))
			if n <= 0:
				break
			sim.purse[zone] = float(sim.purse[zone]) - price * float(n)
			at += 0.0001
			_swap_take(sim, at, zone, pick, n)


## Exchanges of one map on one trip at most.
const SWAPS_MAX := 6


## What it wants of `zone`'s offers now: {id, choice, n (as many as that), key (it goes on)}, {} for nothing.
static func _swap_pick(i: int, sim: Sim, zone: StringName, level: int, stars: int) -> Dictionary:
	var worn: Dictionary = sim.live.worn
	var wears := func(slot: String) -> String: return String((worn.get(slot, [""]) as Array)[0])
	match zone:
		&"dawn_forest", &"crystal_valley", &"sky_citadel", &"eclipse_realm":
			var tier := int(StarProgression.TIERS[StarProgression.REGIONS.find(zone)])
			if stars >= tier:
				for slot in ItemData.SLOTS:
					if _find_worth(sim, slot, "s%d" % tier) > _worn_worth(sim, slot):
						return {"id": "star", "choice": slot, "key": "s%d" % tier}
		&"abyss", &"void":
			if level >= Game.MAX_LEVEL and not worn.has("wings") and sim.wing_spare < 0:
				return {"id": "wing"}
		&"lotus_sanctum", &"heaven_realm":
			if _set_slot(sim, level, stars) != "":
				var short := SetGearData.SCALES * 2 - sim.scales
				if short > 0:
					return {"id": "scale", "n": short}
				if zone == HeavenRealmData.ID and sim.core < SetGearData.SLOTS.size():
					return {"id": "core", "n": SetGearData.SLOTS.size() - sim.core}
			if zone == HeavenRealmData.ID:
				if Star500Gear.THEMES.has(sim.job):
					for slot in HEAVEN_ORDER:
						if not wears.call(slot) in [HEAVEN, CHATUR] and int(sim.heaven_spare.get(slot, 0)) <= 0:
							return {"id": "star500", "choice": slot}
			elif DivineGearData.THEMES.has(sim.job):
				for slot in DivineGearData.SLOTS:
					if not wears.call(slot) in ["set", "divine", DRAGON, HEAVEN, SKY, CHATUR]:
						return {"id": "divine", "choice": slot, "key": "divine"}
		&"drowned_abyss":
			return {"id": "chaos" if sim.chaos <= sim.purple else "purple", "n": 5}
		&"sky_dragon_isle":
			if not wears.call("weapon") in [DRAGON, HEAVEN, SKY, CHATUR]:
				return {"id": "weapon", "key": DRAGON}
			# The eggs take its ★250 set up to ★350; then the pieces themselves, then the wings.
			if ItemData.SLOTS.any(func(slot): return wears.call(slot) == "set"):
				return {"id": "egg", "n": 5}
			if stars >= Star350Gear.STARS and Star350Gear.THEMES.has(sim.job):
				for slot in Star350Gear.SLOTS:
					if not wears.call(slot) in [SKY, HEAVEN, CHATUR] and int(sim.sky_spare.get(slot, 0)) <= 0:
						return {"id": "star350", "choice": slot}
			if int(sim.live.wtier) < WTIER_DRAGON:
				return {"id": "wings", "key": DRAGON}
		&"underworld":
			if not ChaturGear.THEMES.has(sim.job):
				return {"id": "small", "n": 20}
			# Some save up for the jewellery first, the others put cores first.
			var ring := ""
			for slot in ChaturGear.DROP_SLOTS:
				if ring == "" and wears.call(slot) != CHATUR and int(sim.chatur_spare.get(slot, 0)) <= 0:
					ring = slot
			var cores := CHATUR_ORDER.any(func(slot): return wears.call(slot) != CHATUR)
			if ring != "" and (not cores or hash("swap|%s" % WorldPlayers.entry(i).name) % 2 == 0):
				return {"id": "jewelry", "choice": ring}
			if cores:
				return {"id": "core", "n": 5}
			if sim.rides and int((sim.live.mounts as Dictionary).get("dark_steed", 0)) < MountData.MAX_LEVEL:
				return {"id": "horn"}
			return {"id": "small", "n": 20}
		_:
			var feature := MapPlan.feature(zone)
			if String(feature.kind) == "slot":
				var key := _plan_key(zone, maxi(level, int(MapPlan.MAPS[zone].from)), SWAP_RARITY)
				if level >= int(MapPlan.MAPS[zone].from) and _find_worth(sim, String(feature.slot), key) > _worn_worth(sim, String(feature.slot)):
					return {"id": "gear", "choice": String(feature.slot), "key": key}
	return {}


## The grade of the gear the level maps' points buy (HuntPoints.GEAR_RARITY).
const SWAP_RARITY := 3


static func _swap_take(sim: Sim, at: float, zone: StringName, pick: Dictionary, n: int) -> void:
	var worn: Dictionary = sim.live.worn
	var id := String(pick.id)
	var extra := {"zone": zone, "n": n}
	match "%s|%s" % [zone, id] if id in ["core", "small"] else id:
		"scale":
			sim.scales += n
		"heaven_realm|core":
			sim.core += n
		"underworld|core":
			sim.chatur_core += n
		"underworld|small":
			sim.purple += 10 * n
		"chaos":
			sim.chaos += n
		"purple":
			sim.purple += n
		"egg":
			sim.mats[EGG_SLOT] += n
		"horn":
			sim.mats[STEED_SLOT] += n
		"star350":
			sim.sky_spare[pick.choice] = int(sim.sky_spare.get(pick.choice, 0)) + n
		"star500":
			sim.heaven_spare[pick.choice] = int(sim.heaven_spare.get(pick.choice, 0)) + n
		"jewelry":
			sim.chatur_spare[pick.choice] = int(sim.chatur_spare.get(pick.choice, 0)) + n
		"wing":
			sim.wing_spare = _wing_grade(sim.prng)
			_spare_wings(sim, at, "swap", extra)
			sim.fresh = true
			return
		"wings":
			extra["key"] = DRAGON
			extra["wtier"] = WTIER_DRAGON
			_emit(sim, at, "swap", "wings", 0, 0, "", extra)
			return
		"weapon":
			extra["key"] = DRAGON
			var had := String((worn.get("weapon", [""]) as Array)[0])
			extra["set"] = mini(int(sim.live.set) + (1 if had != "set" and SetGearData.THEMES.has(sim.job) else 0), SetGearData.SLOTS.size())
			_emit(sim, at, "swap", "weapon", 0, 0, "", extra)
			sim.fresh = true
			return
		"divine":
			# A piece of its own like one found there: it counts among the divine ones.
			_emit(sim, at, "swap", "", 0, 0, MapLife.offer_name(zone, id), extra)
			_emit(sim, at + 0.0001, "divine_piece", String(pick.choice), int(sim.live.divine), 0, "", {"wear": true, "key": "divine"})
			sim.set_to(int(sim.live.divine))
			sim.fresh = true
			return
	if pick.has("key"):
		extra["key"] = pick.key
		_emit(sim, at, "swap", String(pick.choice), 0, 0, "", extra)
	else:
		_emit(sim, at, "swap", "", 0, 0, MapLife.offer_name(zone, id, String(pick.get("choice", ""))), extra)
	sim.fresh = true


## The third festival (WorldEvents.FESTIVAL3_*) in the stretch of work w0..w1 of player
## i: (the share of the stretch's kills it really made, the share its forge jewels come to).
## Inside the festival its work runs FESTIVAL3_EXP times as fast (WorldPlayers.
## festival3_work) on the same kills, each of which drops everything FESTIVAL3_DROP times as
## often: so a third of the kills, and the jewels (the second share; _run_chunk puts the
## items and materials on it too) as they were a work, x3 a real minute, as the hero's.
## (1, 1) outside it. The festival's work is read
## off the clock (work_at at its start and end), the same on every device.
static func festival_kill_share(i: int, w0: float, w1: float, sim: Sim = null) -> Array:
	if not WorldEvents.festival_enabled or w1 <= w0:
		return [1.0, 1.0]
	# The bounds are read once in an extension of the simulation (sim.fest, emptied as
	# each one starts: nothing changes them in between).
	if sim != null and sim.fest.is_empty():
		sim.fest = [WorldPlayers.work_at(i, float(WorldEvents.FESTIVAL3_START)), -1.0]
	var a := float(sim.fest[0]) if sim != null else WorldPlayers.work_at(i, float(WorldEvents.FESTIVAL3_START))
	if w1 <= a:
		return [1.0, 1.0]
	if sim != null and float(sim.fest[1]) < 0.0:
		sim.fest[1] = WorldPlayers.work_at(i, float(WorldEvents.FESTIVAL3_END))
	var b := float(sim.fest[1]) if sim != null else WorldPlayers.work_at(i, float(WorldEvents.FESTIVAL3_END))
	var inside := maxf(0.0, minf(w1, b) - maxf(w0, a)) / (w1 - w0)
	if inside <= 0.0:
		return [1.0, 1.0]
	var real := 1.0 / WorldEvents.FESTIVAL3_EXP
	return [1.0 - inside * (1.0 - real), 1.0 - inside * (1.0 - real * WorldEvents.FESTIVAL3_DROP)]


## Player i's Santa boxes (SantaBox.ai_plan) in the stretch of work w0..w1: [the share of
## the stretch's kills it really made (an EXP boost runs its work N times as fast on the
## same kills: 1/N of them for that work), the item drops' multiplier (1 + the share under
## an item boost times N-1), the jewels' and materials' (the same for a jewel boost)].
## [1, 1, 1] without one. The hours are read as work (WorldPlayers.work_at at their real
## start and end) once an extension, week by week as far as the stretch needs. The
## candies (Candy) multiply on top from their start.
static func santa_shares(i: int, sim: Sim, w0: float, w1: float) -> Array:
	if w1 <= w0:
		return [1.0, 1.0, 1.0]
	var out := _box_shares(i, sim, w0, w1) if WeeklyCollect.on(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i))) else [1.0, 1.0, 1.0]
	# The candies (Candy): from its first one every minute played runs under one, EXP x2 on
	# the same kills (half the kills for that work) and every find x Candy.DROP.
	if sim.cd_work < 0.0:
		sim.cd_work = WorldPlayers.candy_from_work(i)
	var cf := clampf((w1 - maxf(w0, sim.cd_work)) / (w1 - w0), 0.0, 1.0) if Candy.ai_on else 0.0
	if cf > 0.0:
		out[0] = float(out[0]) * (1.0 - cf * (1.0 - 1.0 / Candy.EXP))
		out[1] = float(out[1]) * (1.0 + cf * (Candy.DROP - 1.0))
		out[2] = float(out[2]) * (1.0 + cf * (Candy.DROP - 1.0))
	return out


static func _box_shares(i: int, sim: Sim, w0: float, w1: float) -> Array:
	if sim.sb_week == -2:
		sim.sb_week = WeeklyCollect.week_of(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i)))
	# Read the weeks whose boxes can reach this stretch (a week's boxes start inside it).
	var last := WeeklyCollect.week_of(WorldPresence.clock()) + SANTA_WEEKS_AHEAD
	while sim.sb_cover < w1 and sim.sb_week >= 0 and sim.sb_week <= last:
		var plan := SantaBox.ai_plan(i, sim.sb_week)
		for b in plan:
			# The work at its hour's played minutes (WorldPlayers.work_at_minute: no search
			# for the moments), kept with the box while the party EXP stays as it was; a box
			# queued behind the one before starts at its end.
			var wk: Variant = b.get("wk")
			if not (wk is Array and (wk as Array)[0] == sim.sb_stamp):
				var a := float(sim.sb[-1][1]) if not sim.sb.is_empty() and float(b.p0) == float(sim.last_t1) else WorldPlayers.work_at_minute(i, float(b.p0), int(b.w))
				wk = [sim.sb_stamp, a, WorldPlayers.work_at_minute(i, float(b.p1), int(b.w))]
				b["wk"] = wk
			sim.sb.append([float(wk[1]), float(wk[2]), int(b.k), float(b.m)])
			sim.last_t1 = float(b.p1)
		# The next week's boxes start after this week's end and after its last box's end
		# (one at a time): the work read so far covers up to there.
		sim.sb_cover = float(sim.sb[-1][1]) if not plan.is_empty() else WorldPlayers.work_at_minute(i, WorldPlayers.played_minutes(i, WeeklyCollect.week_end(sim.sb_week), false), sim.sb_week)
		sim.sb_week += 1
	var kill := 1.0
	var gm := 1.0
	var jm := 1.0
	var span := w1 - w0
	# The stretches come in order: the hours that ended before this one are passed by.
	if w0 < sim.sb_w0:
		sim.sb_i = 0
	sim.sb_w0 = w0
	while sim.sb_i < sim.sb.size() and float(sim.sb[sim.sb_i][1]) <= w0:
		sim.sb_i += 1
	for j in range(sim.sb_i, sim.sb.size()):
		var b: Array = sim.sb[j]
		if float(b[0]) >= w1:
			break
		var ov := minf(w1, float(b[1])) - maxf(w0, float(b[0]))
		if ov <= 0.0:
			continue
		var part := ov / span
		var n := float(b[3])
		if SantaBox.covers(int(b[2]), 0):
			kill -= part * (1.0 - 1.0 / n)
		if SantaBox.covers(int(b[2]), 1):
			gm += part * (n - 1.0)
		if SantaBox.covers(int(b[2]), 2):
			jm += part * (n - 1.0)
	return [kill, gm, jm]


## Weeks past the clock's whose Santa boxes santa_shares and _pace read at most: the
## world is read at the clock (a stretch reaches a little past it); a read further ahead
## (tests) sees no boxes there in the forge, as it does not know them yet.
const SANTA_WEEKS_AHEAD := 1


## What `isle_kills` kills on เกาะลอยฟ้าเทพมังกร drop of the Dragon God's gear (see the
## class notes), on the dragon rolls: a piece of its own class is put on at once ("drop",
## +0) unless it wears one already ("spare": kept, changes nothing worn). Returns the
## work of its last event.
static func _isle_drops(sim: Sim, at: float, isle_kills: float, gm := 1.0, egg := SkyIsleLoot.EGG_DROP) -> float:
	var live: Dictionary = sim.live
	var worn: Dictionary = live.worn
	var rng := sim.drng
	sim.isle_kills += isle_kills
	sim.isle_luck += isle_kills * gm
	# มังกรฟ้าเทพ's egg (`egg` a kill: SkyIsleLoot.EGG_DROP, the isle only), as a player finds it;
	# its own roll, so the isle's other drops come as they always did.
	var egg_rng := RandomNumberGenerator.new()
	egg_rng.seed = hash("sky_egg|%d|%.4f" % [sim.drng.seed, sim.isle_kills])
	sim.mats[EGG_SLOT] += _count(egg_rng, isle_kills * gm * egg)
	for n in _count(rng, isle_kills * gm * DRAGON_WEAPON_DROP):
		sim.dragon_weapons += 1
		var had: Array = worn.get("weapon", ["", 0])
		at += 0.0001
		if String(had[0]) == DRAGON or String(had[0]) == HEAVEN or String(had[0]) == SKY or String(had[0]) == CHATUR:
			_emit(sim, at, "spare", "weapon", 0, 0, "", {"key": DRAGON})
			continue
		# It stands in for the set's weapon: a set weapon it wore leaves the count as it was.
		var set_n := int(live.set)
		if String(had[0]) != "set" and SetGearData.THEMES.has(sim.job):
			set_n = mini(set_n + 1, SetGearData.SLOTS.size())
		_emit(sim, at, "drop", "weapon", int(had[1]), 0, "", {"key": DRAGON, "set": set_n})
	for n in _count(rng, isle_kills * gm * DRAGON_WING_DROP):
		sim.dragon_wings += 1
		var had: Array = worn.get("wings", ["", 0])
		at += 0.0001
		if String(had[0]) == DRAGON or String(had[0]) == HEAVEN or String(had[0]) == CHATUR:
			_emit(sim, at, "spare", "wings", 0, 0, "", {"key": DRAGON})
			continue
		_emit(sim, at, "drop", "wings", int(had[1]), 0, "", {"key": DRAGON, "wtier": WTIER_DRAGON})
	# ชุดมังกรฟ้า (Star350Gear) of its own class, kept until it may wear it (_sky_wear).
	for n in _count(sim.srng, isle_kills * gm * SKY_DROP):
		var slot: String = Star350Gear.SLOTS[sim.srng.randi() % Star350Gear.SLOTS.size()]
		sim.sky_spare[slot] = int(sim.sky_spare.get(slot, 0)) + 1
	return at


## The share of a ★300+ player's play spent in ดินแดนเทวาลัย (WorldPlayers.session_zone:
## HEAVEN_SHARE of the sessions off the isle).
static func heaven_share() -> float:
	return (1.0 - isle_share()) * float(WorldPlayers.HEAVEN_SHARE) / 100.0


## What `heaven_kills` kills in ดินแดนเทวาลัย drop of ชุดเทวาลัย (Star500Gear.drop's odds,
## on the heaven rolls): แก่นเทวาลัย (ZEAL times, as the set cores it hunts and trades
## for) and pieces of its own class, kept until it may wear them.
static func _heaven_drops(sim: Sim, heaven_kills: float, gm: float, jm: float) -> void:
	if heaven_kills <= 0.0:
		return
	var rng := sim.hrng
	sim.heaven_core += _count(rng, heaven_kills * jm * Star500Gear.CORE_CHANCE * ZEAL)
	for n in _count(rng, heaven_kills * gm * Star500Gear.PIECE_CHANCE * ItemData.OWN_CLASS_DROP * ZEAL):
		var slot := Star500Gear.roll_slot(rng)
		sim.heaven_spare[slot] = int(sim.heaven_spare.get(slot, 0)) + 1


static func underworld_share() -> float:
	var isle := float(WorldPlayers.ISLE_SHARE) / 100.0
	var high := isle + (1.0 - isle) * float(WorldPlayers.HEAVEN_SHARE) / 100.0
	return float(WorldPlayers.UNDERWORLD_SHARE) / 100.0 * high


static func _underworld_drops(i: int, sim: Sim, kills: float, w: float) -> void:
	if kills <= 0.0 or not ChaturGear.THEMES.has(sim.job):
		return
	var rng := sim.crng
	var horns := _count(sim.steed_rng, kills * MountData.DROP)
	if horns > 0:
		sim.mats[STEED_SLOT] += horns
		sim.fresh = true
	var cores := _count(rng, kills * ChaturGear.CORE_CHANCE)
	var rings := _count(rng, kills * ChaturGear.RING_CHANCE * ItemData.OWN_CLASS_DROP)
	var amulets := _count(rng, kills * ChaturGear.AMULET_CHANCE * ItemData.OWN_CLASS_DROP)
	_keep_cores(i, sim, cores, w, "coresale|%d|%d" % [i, sim.chunks])
	var pieces := _count(rng, kills * UnderworldData.STAR500_DROP * ItemData.OWN_CLASS_DROP)
	for n in pieces:
		var slot := Star500Gear.roll_slot(rng)
		sim.heaven_spare[slot] = int(sim.heaven_spare.get(slot, 0)) + 1
	if pieces > 0:
		sim.fresh = true
	if rings > 0:
		sim.chatur_spare["ring"] = int(sim.chatur_spare.get("ring", 0)) + rings
	if amulets > 0:
		sim.chatur_spare["amulet"] = int(sim.chatur_spare.get("amulet", 0)) + amulets
	if cores + rings + amulets > 0:
		sim.fresh = true


## The share of the stretch of work w0..w1 player i spent at the nine-tailed fox's stone, in the
## windows it takes part in from FoxLoot.OPEN_UNIX on: like the hero it hunts nothing there. (Its
## level and stars still follow its minutes, as in a guild war or the maze: WorldPlayers.) The
## stretch the release falls in keeps all its kills, its forging may lie before it: the next
## one makes up for it.
static func _fox_away(i: int, sim: Sim, w0: float, w1: float) -> float:
	if _step_of(w1).y < FoxShrineData.ENTRY_STAR:
		return 0.0
	if sim.fox_open < 0.0:
		sim.fox_open = WorldPlayers.work_at(i, float(FoxLoot.OPEN_UNIX))
	if w1 <= sim.fox_open:
		return 0.0
	if sim.away_n == 0:
		sim.away_n = FoxLoot.first_window()
	var last := _fox_last()
	var away := sim.away_owed
	while true:
		if sim.away_to < 0.0:
			var n := FoxLoot.next_window(i, sim.away_n, last)
			if n < 0:
				break
			sim.away_n = n
			sim.away_from = WorldPlayers.work_at(i, maxf(FoxLoot.comes_at(i, n), float(FoxLoot.OPEN_UNIX)))
			sim.away_to = WorldPlayers.work_at(i, FoxLoot.ends_at(n))
		away += maxf(0.0, minf(w1, sim.away_to) - maxf(w0, sim.away_from))
		if sim.away_to > w1:
			break
		sim.away_n += 1
		sim.away_to = -1.0
	var off := minf(away, w1 - w0) if w0 >= sim.fox_open else 0.0
	sim.away_owed = away - off
	return off / (w1 - w0)


## The last window looked for: SANTA_WEEKS_AHEAD past the clock.
static func _fox_last() -> int:
	return int(FoxShrineData.window_at(WorldPresence.clock() + SANTA_WEEKS_AHEAD * 7.0 * WorldPlayers.DAY).window)


## Looks for the window the next stretch of player i's simulation starts from (what its
## _fox_away would do at once: the first time, every window since the opening) until
## Time.get_ticks_usec() reaches `until`: true once that is a look-up, so the stretch is a
## short step whatever the world's age; false to be carried on later (warm, advance). It only
## changes when that is read, not what.
static func _fox_ready(i: int, sim: Sim, until: int) -> bool:
	if sim.away_to >= 0.0:
		return true
	var w1 := _edge(sim.chunks + 1)
	if _step_of(w1).y < FoxShrineData.ENTRY_STAR:
		return true
	if sim.fox_open < 0.0:
		sim.fox_open = WorldPlayers.work_at(i, float(FoxLoot.OPEN_UNIX))
	if w1 <= sim.fox_open:
		return true
	return FoxLoot.look(i, sim.away_n if sim.away_n > 0 else FoxLoot.first_window(), _fox_last(), until)


## The nine-tailed fox's prizes (FoxLoot.rewards) of every window player i took part in that
## ended by work `at`, its next trip: what the hero gets, at the same odds and under the same
## Santa box boosts, rolled on the window's own dice (so nothing else it rolls ever shifts).
## Windows are looked for up to SANTA_WEEKS_AHEAD past the clock, as its boxes are.
static func _fox_prizes(i: int, sim: Sim, at: float) -> void:
	if sim.fox_open < 0.0:
		sim.fox_open = WorldPlayers.work_at(i, float(FoxLoot.OPEN_UNIX))
	if at < sim.fox_open:
		return
	if sim.fox_n == 0:
		sim.fox_n = FoxLoot.first_window()
	var last := int(FoxShrineData.window_at(WorldPresence.clock() + SANTA_WEEKS_AHEAD * 7.0 * WorldPlayers.DAY).window)
	while true:
		if sim.fox_due < 0.0:
			var n := FoxLoot.next_window(i, sim.fox_n, last)
			if n < 0:
				return
			sim.fox_n = n
			sim.fox_due = WorldPlayers.work_at(i, FoxLoot.ends_at(n))
		if sim.fox_due > at:
			return
		_fox_pay(i, sim, sim.fox_n, sim.fox_due)
		sim.fox_n += 1
		sim.fox_due = -1.0


static func _fox_pay(i: int, sim: Sim, n: int, w: float) -> void:
	var stars := _step_of(w).y
	if stars < FoxShrineData.ENTRY_STAR or not ChaturGear.THEMES.has(sim.job):
		return
	var roll := RandomNumberGenerator.new()
	roll.seed = hash("fox_prize|%s|%d" % [WorldPlayers.entry(i).name, n])
	var box: Array = _box_shares(i, sim, w, w + 0.001) if WeeklyCollect.on(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i))) else [1.0, 1.0, 1.0]
	var jm := int(round(float(box[2])))
	var gm := float(box[1])
	if sim.cd_work < 0.0:
		sim.cd_work = WorldPlayers.candy_from_work(i)
	if Candy.ai_on and w >= sim.cd_work:
		gm *= Candy.DROP
	var fshare := festival_kill_share(i, w, w + 0.001, sim)
	var fest := float(fshare[1]) / float(fshare[0])
	gm *= fest
	sim.mats[FOX_SLOT] += FoxLoot.ORBS
	sim.purple += int(FoxLoot.DIAMONDS.purple) * jm
	sim.pink += int(FoxLoot.DIAMONDS.pink) * jm
	sim.chaos += int(FoxLoot.DIAMONDS.chaos) * jm
	match FoxLoot.core(stars):
		ChaturGear.CORE:
			_keep_cores(i, sim, FoxLoot.CORES * jm, w, "foxcoresale|%d|%d" % [i, n])
		Star500Gear.CORE:
			sim.heaven_core += FoxLoot.CORES * jm
		_:
			sim.core += FoxLoot.CORES * jm
	if roll.randf() < SantaBox.scaled(FoxLoot.PIECE_CHANCE, gm):
		var slot := Star500Gear.roll_slot(roll)
		sim.heaven_spare[slot] = int(sim.heaven_spare.get(slot, 0)) + 1
	if roll.randf() < FoxLoot.JEWELRY_CHANCE * fest:
		var slot: String = ChaturGear.DROP_SLOTS[roll.randi() % ChaturGear.DROP_SLOTS.size()]
		sim.chatur_spare[slot] = int(sim.chatur_spare.get(slot, 0)) + 1
	sim.fresh = true


## `cores` แก่นอาชีพจตุรเทพ found by work w: kept for the forge, or put up for sale once every
## piece is made (and some of them by a trader: core_trader, CORE_SALE).
static func _keep_cores(i: int, sim: Sim, cores: int, w: float, dice: String) -> void:
	var sell := 0
	if cores > 0:
		var done := true
		for slot in CHATUR_ORDER:
			done = done and String((sim.live.worn.get(slot, [""]) as Array)[0]) == CHATUR
		if done:
			sell = cores
		elif core_trader(i):
			var srng := RandomNumberGenerator.new()
			srng.seed = hash(dice)
			for n in cores:
				sell += 1 if srng.randf() < CORE_SALE else 0
	if sell > 0:
		sim.csale += sell
		var n := sim.csale_w.size()
		sim.csale_w.append(maxf(w, sim.csale_w[n - 1]) if n > 0 else w)
		sim.csale_n.append(sim.csale)
	sim.chatur_core += cores - sell


static func chatur_cores_for_sale(i: int, w: float) -> int:
	var sim := _sim(i, w)
	var k := sim.csale_w.bsearch(w, false) - 1
	return sim.csale_n[k] if k >= 0 else 0


static func core_trader(i: int) -> bool:
	return float(hash("coretrade|%s" % WorldPlayers.entry(i).name) % 1000) / 1000.0 < CORE_TRADERS


static func _chatur_forge(sim: Sim, at: float) -> float:
	var worn: Dictionary = sim.live.worn
	var cls := sim.job
	if not ChaturGear.THEMES.has(cls):
		return at
	for slot in ChaturGear.DROP_SLOTS:
		if int(sim.chatur_spare.get(slot, 0)) <= 0 or String((worn.get(slot, [""]) as Array)[0]) == CHATUR:
			continue
		sim.chatur_spare[slot] = int(sim.chatur_spare[slot]) - 1
		var had: Array = worn.get(slot, ["", 0])
		var extra := {"key": CHATUR}
		if String(had[0]) == "set":
			extra["set"] = maxi(0, int(sim.live.set) - 1)
		at += 0.0001
		_emit(sim, at, "drop", slot, int(had[1]) if not had.is_empty() else 0, 0, "", extra)
	for slot in CHATUR_ORDER:
		var need := ChaturGear.forge_cost(slot)
		while worn.has(slot) and String(worn[slot][0]) == HEAVEN and int(worn[slot][1]) == ChaturGear.FORGE_PLUS and sim.chatur_core >= need:
			sim.chatur_core -= need
			at += 0.0001
			if sim.crng.randf() < ChaturGear.FORGE_CHANCE:
				_emit(sim, at, "chatur_up", slot, ChaturGear.FORGE_PLUS, 0, "", {"key": CHATUR})
			else:
				_emit(sim, at, "chatur_fail", slot, ChaturGear.FORGE_PLUS, ChaturGear.FORGE_PLUS, "", {"key": HEAVEN})
	return at


## From ★500, at the forge: every ชุดเทวาลัย piece it has goes on, and the wings, when it
## has none, are forged as long as its แก่นเทวาลัย last (Star500Gear.CRAFT_SLOTS: a failed
## try loses them, as the hero's; the six other pieces come up from ★350, the tier upgrade).
## A piece put on starts at +0 (the forge takes it up from there); a 250★ set piece it
## replaces leaves the set count.
## Returns the work of its last event.
static func _heaven_forge(sim: Sim, at: float) -> float:
	var worn: Dictionary = sim.live.worn
	var cls := sim.job
	if not Star500Gear.THEMES.has(cls):
		return at
	for slot in HEAVEN_ORDER:
		if String((worn.get(slot, [""]) as Array)[0]) in [HEAVEN, CHATUR]:
			continue
		var got := int(sim.heaven_spare.get(slot, 0)) > 0
		if got:
			sim.heaven_spare[slot] = int(sim.heaven_spare[slot]) - 1
		elif Star500Gear.CRAFT_SLOTS.has(slot):
			while not got and sim.heaven_core >= int(Star500Gear.CRAFT_CORES[slot]):
				sim.heaven_core -= int(Star500Gear.CRAFT_CORES[slot])
				got = sim.hrng.randf() < Star500Gear.CRAFT_CHANCE
		if not got:
			continue
		var had: Array = worn.get(slot, ["", 0])
		var extra := {"key": HEAVEN}
		if String(had[0]) == "set" or (slot == "weapon" and String(had[0]) == DRAGON and SetGearData.THEMES.has(cls)):
			extra["set"] = maxi(0, int(sim.live.set) - 1)
		if slot == "wings":
			extra["wtier"] = WTIER_HEAVEN
		at += 0.0001
		_emit(sim, at, "drop", slot, int(had[1]) if not had.is_empty() else 0, 0, "", extra)
	return at


## From ★350, at the forge: every ชุดมังกรฟ้า piece the isle dropped for it goes on in a
## slot without a ★350 / ★500 piece (one there stays a spare); it starts at +0 (the forge
## takes it up from there) and a 250★ set piece (or the Dragon God weapon standing in for
## it) it replaces leaves the set count. Returns the work of its last event.
static func _sky_wear(sim: Sim, at: float) -> float:
	var worn: Dictionary = sim.live.worn
	var cls := sim.job
	if not Star350Gear.THEMES.has(cls):
		return at
	for slot in Star350Gear.SLOTS:
		if int(sim.sky_spare.get(slot, 0)) <= 0:
			continue
		var had: Array = worn.get(slot, ["", 0])
		if String(had[0]) == SKY or String(had[0]) == HEAVEN or String(had[0]) == CHATUR:
			continue
		sim.sky_spare[slot] = int(sim.sky_spare[slot]) - 1
		var extra := {"key": SKY}
		if String(had[0]) == "set" or (slot == "weapon" and String(had[0]) == DRAGON and SetGearData.THEMES.has(cls)):
			extra["set"] = maxi(0, int(sim.live.set) - 1)
		at += 0.0001
		_emit(sim, at, "drop", slot, int(had[1]) if not had.is_empty() else 0, 0, "", extra)
	return at


## The slot the next 250★ set piece is for ("" when the set is done or not open yet).
static func _set_slot(sim: Sim, level: int, stars: int) -> String:
	if level < Game.MAX_LEVEL or stars < SetGearData.STARS or not SetGearData.THEMES.has(sim.job):
		return ""
	if int(sim.live.set) >= SetGearData.SLOTS.size():
		return ""
	# The first slot without its piece: the Dragon God weapon is the set's weapon (no set
	# weapon is forged over it).
	var worn: Dictionary = sim.live.worn
	for slot in SetGearData.SLOTS:
		var key := String((worn.get(slot, [""]) as Array)[0])
		if key != "set" and key != HEAVEN and key != SKY and key != CHATUR and not (slot == "weapon" and key == DRAGON):
			return slot
	return ""


## The forge of a stretch with trips (credit: the stretches' worth of tries since the last
## trip; the tries of one stretch are those the forge always had: 12 set tries, 200 steps up
## to +9, 60 for the mount, 200 more from +9). `uneven`: before MountData.EVEN_UNIX; `ranked`:
## from RANK_UNIX on (a stretch goes by the moment of its first trip).
static func _forge(sim: Sim, at: float, level: int, stars: int, credit := 1.0, uneven := false, ranked := true) -> bool:
	var rng := sim.rng
	var try_cap := maxi(1, int(round(200.0 * credit)))
	var mount_cap := int(round(60.0 * credit))
	var set_cap := maxi(1, int(ceil(12.0 * credit)))
	var e0 := sim.told.size()
	var cls := sim.job
	var worn: Dictionary = sim.live.worn
	# (The stars read at the trip itself, as the tier upgrades below: nothing goes on before
	# it may be worn.)
	var trip := _step_of(at)
	if trip.x >= Game.MAX_LEVEL and trip.y >= Star500Gear.STARS:
		at = _heaven_forge(sim, at)
	if trip.x >= Game.MAX_LEVEL and trip.y >= ChaturGear.STARS:
		at = _chatur_forge(sim, at)
	if trip.x >= Game.MAX_LEVEL and trip.y >= Star350Gear.STARS:
		at = _sky_wear(sim, at)
	var ts := _set_slot(sim, level, stars)
	var need := SetGearData.recipe(cls, ts) if ts != "" else {}
	var jewels: Dictionary = need.get("jewels", {})
	var need_p := int(jewels.get("purple", 0))
	var need_k := int(jewels.get("pink", 0))
	var need_c := int(jewels.get("chaos", 0))
	var need_core := int(need.get("core", 1))
	# The 250★ set first, piece by piece in SetGearData.SLOTS order, by its recipe
	# (SetGearData.recipe): a weapon / armour / helm / boots piece takes the divine piece
	# it wears there at +divine_plus (used up on success), a ring or amulet its Lotus
	# Scales or, short of them, the divine ring / amulet it wears (as the hero's
	# Game.set_source; used up on success); every try a set core and the jewels, lost on a fail.
	var guard := 0
	while ts != "" and guard < set_cap:
		guard += 1
		var divine_slot := true
		if bool(need.get("either", false)) and sim.scales >= int(need.get("scales", 0)):
			divine_slot = false
		if divine_slot and (not worn.has(ts) or String(worn[ts][0]) != "divine" or int(worn[ts][1]) < int(need.divine_plus)):
			break
		if sim.core < need_core or sim.purple < need_p or sim.pink < need_k or sim.chaos < need_c:
			break
		sim.core -= need_core
		sim.purple -= need_p
		sim.pink -= need_k
		sim.chaos -= need_c
		var n := int(sim.live.set)
		at += 0.0001
		if rng.randf() < float(need.get("chance", SetGearData.CRAFT_CHANCE)):
			var used := "divine_%s" % ts
			if not divine_slot:
				sim.scales -= int(need.get("scales", 0))
				used = "scales"
			_emit(sim, at, "set_piece", ts, n, n + 1, SetBonus.titled(SetGearData.item_name(cls, ts), SetGearData.STARS), {"used": used})
		else:
			_emit(sim, at, "set_fail", ts, n, n, SetBonus.titled(SetGearData.item_name(cls, ts), SetGearData.STARS), {"kept": "divine_%s" % ts if divine_slot else "scales"})
		ts = _set_slot(sim, level, stars)
		need = SetGearData.recipe(cls, ts) if ts != "" else {}
		jewels = need.get("jewels", {})
		need_p = int(jewels.get("purple", 0))
		need_k = int(jewels.get("pink", 0))
		need_c = int(jewels.get("chaos", 0))
		need_core = int(need.get("core", 1))
	# While a set piece waits for its divine piece's +10, that piece is enhanced first; once
	# only the core or jewels are missing, the set's jewels are kept back.
	var focus := ""
	var reserve := false
	if ts != "":
		if int(need.get("divine_plus", 0)) > 0 and worn.has(ts) and String(worn[ts][0]) == "divine" and int(worn[ts][1]) < int(need.divine_plus):
			focus = ts
		elif sim.core >= need_core:
			reserve = true
	var keep_p := need_p if reserve else 0
	var keep_k := need_k if reserve else 0
	var keep_c := need_c if reserve else 0
	# The 100★ wings from Lv.100 wings: a chaos jewel and a feather, 30%; crafted before
	# the high grades, whose chaos jewels would otherwise always come first.
	if level >= Game.MAX_LEVEL and stars >= StarWingData.REQUIRED_STARS:
		var wc := int(StarWingData.CRAFT_COST.chaos)
		var wf := int(StarWingData.CRAFT_COST.feather)
		while int(sim.live.wtier) == 1 and sim.feather >= wf and sim.chaos - keep_c >= wc:
			sim.feather -= wf
			sim.chaos -= wc
			at += 0.0001
			if rng.randf() < StarWingData.CRAFT_CHANCE:
				_emit(sim, at, "wings_up", "wings", 1, 2, "", {"key": "sw"})
			else:
				_emit(sim, at, "wings_fail", "wings", 1, 1, StarWingData.item_name(cls))
	# The tier upgrade (GearUpgrade) as the hero does it (Game.upgrade_gear): each star
	# piece it wears one step up (★50 → ★100 → ★150 → ★200 → the divine piece) once it has
	# the stars to wear the result, the step's jewels a try from what it gathered (the set's
	# kept back), at GearUpgrade.chance of its +; a success puts the new piece on at +0 (the
	# + is not carried up) and leaves that slot for this trip, so the enhancing below raises
	# it before its next step; a failed try only loses the jewels.
	# (Its stars read at the trip itself, not the stretch's middle: no piece goes up before
	# it may wear the result.)
	var now := _step_of(at)
	if now.x >= Game.MAX_LEVEL:
		var ups := 0
		var up_cap := maxi(1, int(ceil(12.0 * credit)))
		for slot in GearUpgrade.SLOTS:
			while ups < up_cap and worn.has(slot):
				var key := String(worn[slot][0])
				# The set rungs: the ★250 piece → ★350 (the isle's eggs), ★350 → ★500 (แก่นเทวาลัย).
				if key == "set" or key == SKY:
					var sstep := GearUpgrade.set_step_from(GearUpgrade.S250 if key == "set" else GearUpgrade.S350, slot)
					if now.y < GearUpgrade.stars_for(sstep) or not Star350Gear.THEMES.has(cls):
						break
					var scost: Dictionary = sstep.cost
					var eggs := int(scost.get(SkyIsleLoot.EGG, 0))
					var cores := int(scost.get(Star500Gear.CORE, 0))
					if sim.purple - keep_p < int(scost.purple) or sim.pink - keep_k < int(scost.pink) or sim.chaos - keep_c < int(scost.chaos):
						break
					if sim.mats[EGG_SLOT] < eggs or sim.heaven_core < cores:
						break
					sim.purple -= int(scost.purple)
					sim.pink -= int(scost.pink)
					sim.chaos -= int(scost.chaos)
					sim.mats[EGG_SLOT] -= eggs
					sim.heaven_core -= cores
					ups += 1
					var sp := int(worn[slot][1])
					at += 0.0001
					if GearUpgrade.hits(GearUpgrade.chance(sp), rng.randf()):
						var extra := {"key": SKY if key == "set" else HEAVEN, "plus": 0}
						if key == "set":
							extra["set"] = maxi(0, int(sim.live.set) - 1)
						_emit(sim, at, "tier_up", slot, int(sstep.from), int(sstep.to), "", extra)
						break
					else:
						_emit(sim, at, "tier_fail", slot, int(sstep.from), int(sstep.from), "", {"key": key})
					continue
				if not key.begins_with("s") or not key.substr(1).is_valid_int():
					break
				var step := GearUpgrade.step_from(int(key.substr(1)))
				if step.is_empty() or now.y < GearUpgrade.stars_for(step):
					break
				var divine := int(step.to) == GearUpgrade.DIVINE
				if divine and not DivineGearData.THEMES.has(cls):
					break
				var cost: Dictionary = step.cost
				if sim.purple - keep_p < int(cost.purple) or sim.pink - keep_k < int(cost.pink) or sim.chaos - keep_c < int(cost.chaos):
					break
				sim.purple -= int(cost.purple)
				sim.pink -= int(cost.pink)
				sim.chaos -= int(cost.chaos)
				ups += 1
				var p := int(worn[slot][1])
				at += 0.0001
				var hit := GearUpgrade.hits(GearUpgrade.chance(p), rng.randf())
				if divine and hit:
					_emit(sim, at, "divine_piece", slot, int(sim.live.divine), 0, "", {"wear": true, "key": "divine", "plus": 0, "up": true})
					sim.set_to(int(sim.live.divine))
					break
				elif divine:
					_emit(sim, at, "divine_fail", slot, p, p, SetBonus.titled(DivineGearData.item_name(cls, slot), DivineGearData.STARS), {"key": key})
				elif hit:
					_emit(sim, at, "tier_up", slot, int(step.from), int(step.to), "", {"key": "s%d" % int(step.to), "plus": 0})
					break
				else:
					_emit(sim, at, "tier_fail", slot, int(step.from), int(step.from), "", {"key": key})
	# +1 for the lowest worn piece (the focus first), as long as the jewels last: first
	# the steps up to +9 (no chaos jewel), then the mount, then the steps from +9 on.
	var tries := 0
	var limited := ts != "" and guard >= set_cap
	for pass_n in 2:
		var cap := 9 if pass_n == 0 else ItemData.MAX_PLUS
		while tries < try_cap * (pass_n + 1):
			tries += 1
			var pick := focus if focus != "" and int(worn[focus][1]) < SET_DIVINE_PLUS else ""
			var low := ItemData.MAX_PLUS
			if pick != "":
				low = int(worn[pick][1])
			elif focus == "":
				for slot in ENHANCE_SLOTS:
					if worn.has(slot) and int(worn[slot][1]) < mini(low, cap):
						low = int(worn[slot][1])
						pick = slot
			if pick == "":
				break
			var p_cost := 0
			var k_cost := 0
			var c_cost := 0
			if low < 6:
				p_cost = 1
			elif low < 9:
				k_cost = 1
			else:
				var n := int(ItemData.ENHANCE_HIGH[clampi(low - 9, 0, ItemData.ENHANCE_HIGH.size() - 1)][1])
				p_cost = n
				k_cost = n
				c_cost = n
			if sim.purple - keep_p < p_cost or sim.pink - keep_k < k_cost or sim.chaos - keep_c < c_cost:
				break
			sim.purple -= p_cost
			sim.pink -= k_cost
			sim.chaos -= c_cost
			at += 0.0001
			var ref := {"key": String(worn[pick][0])}
			if rng.randf() < ItemData.enhance_chance(low):
				_emit(sim, at, "enhance_ok", pick, low, low + 1, "", ref)
			else:
				_emit(sim, at, "enhance_fail", pick, low, low, "", ref)
		limited = limited or tries >= try_cap * (pass_n + 1)
		if pass_n == 0:
			# The mount: every try takes its material and chaos jewels (what the set needs kept).
			if sim.rides and level >= sim.ride_from:
				while tries < try_cap * (pass_n + 1) + mount_cap:
					var k := _mount_to_make(sim, sim.chaos - keep_c, uneven, ranked)
					if k < 0:
						break
					tries += 1
					var id: String = MountData.ALL[k]
					var lv := int((sim.live.mounts as Dictionary).get(id, 0))
					var step := MountData.cost_before(id, lv + 1) if uneven else MountData.cost(id, lv + 1)
					sim.mats[k] -= int(step.mat)
					sim.chaos -= int(step.chaos)
					at += 0.0001
					var mname := String(MountData.info(id).name)
					if (sim.fox_rng if k == FOX_SLOT else rng).randf() < (float(MountData.BEFORE[id].chance) if uneven else MountData.chance(id)):
						_emit(sim, at, "mount_up", "mount", lv, lv + 1, mname, {"id": id})
					else:
						_emit(sim, at, "mount_fail", "mount", lv, lv, mname, {"id": id})
				limited = limited or tries >= try_cap + mount_cap
	# Something left undone, or a change that may open more (a divine piece at +10 for its
	# set piece): the next trip forges again. Otherwise it would find nothing to do.
	return limited or sim.told.size() > e0
