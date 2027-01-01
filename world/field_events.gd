class_name FieldEvents
extends Node
## The field events (เหตุการณ์ในแมพ): every map of MapPlan.order() has one event each
## MapPlan.EVENT_PERIOD seconds, MapPlan.EVENT_LENGTH long, read off the clock: its kind,
## its moment inside the period and its place, the same on every device and its own in
## every map. Nothing before MapPlan.OPEN_UNIX.
##
## - "chest"  หีบสมบัติ beside one of the map's ways, a few of the map's monsters watching
##            it. With them down it opens for the hero who walks up to it.
## - "horde"  ฝูงบุก: a pack of the map's monsters takes one of its camps; bringing the pack
##            down in time pays.
## - "leader" จ่าฝูง: one big monster of the map's own kind under a crown, HP for about
##            LEADER_SECONDS of a fitting hero's fight, with two telegraphed moves.
##
## The statics (now, next, chip_text, worth) know nothing of a zone: the world map, the
## world players and the chat read them. The node (attach, one a hunting map) runs the event
## of the map the hero is in:
## - It never adds to the map's living monsters: every slot of an event's monster is lent by
##   another camp (_lend) and given back when the event is over.
## - A hero is paid once an event (profile.flags "fev|<map>" keeps the last one paid), on the
##   ground like any loot: PAY_MINUTES of plain hunting in gold and forge jewels, the leader
##   also one roll of what the map is hunted for (feature_drops), and hunt points.
## - It tells of itself in one chat line and a mark on the minimap, nothing else.
## - Online the zone's host runs the monsters (EntitySync kind "fevent": the others see their
##   mirrors, and a new host takes them over as they stand); every game pays its own hero by
##   its own part in them; the chest is each hero's own.

## --- The plan (read by everyone) ------------------------------------------------------------

const NAMES := {"chest": "หีบสมบัติ", "horde": "ฝูงบุก", "leader": "จ่าฝูง"}
const COLORS := {"chest": Color("ffc83c"), "horde": Color("ff7a3c"), "leader": Color("c77dff")}
## An event starts on a whole START_STEP seconds of its period.
const START_STEP := 5
## The minutes of plain hunting in its map an event is worth (worth, pay).
const PAY_MINUTES := {"chest": 4.0, "horde": 4.5, "leader": 5.0}
## Never fewer jewels than these on average (the star maps' kills are slow and few).
const PAY_LEAST := {"purple": 1.0, "pink": 0.5, "chaos": 0.5}
## The leader's roll of what its map is hunted for: this many times a kill's chance, never
## more than certain, and in the maps from ★300 on never more than FEATURE_CAP.
const FEATURE_TIMES := 10.0
const FEATURE_CAP := 0.5
const CAPPED: Array[StringName] = [&"sky_dragon_isle", &"heaven_realm", &"underworld"]

static var _spots := {}
static var _rates := {}


## A well-mixed number (0 .. 2^31-1) for a map's salt and a number, without an object.
static func _mix(salt: int, n: int) -> int:
	var x := (salt * 73856093) ^ (n * 19349663)
	x = ((x >> 16) ^ x) & 0xffffffff
	x = (x * 0x45d9f3b) & 0xffffffff
	x = ((x >> 16) ^ x) & 0xffffffff
	x = (x * 0x45d9f3b) & 0xffffffff
	return ((x >> 16) ^ x) & 0x7fffffff


static func _salt(zone: StringName) -> int:
	return String(zone).hash() & 0xffffff


static func number_at(t: float) -> int:
	return int(floor(t / float(MapPlan.EVENT_PERIOD)))


## Unix time event `n` of a map begins.
static func start_of(zone: StringName, n: int) -> float:
	var steps := (MapPlan.EVENT_PERIOD - MapPlan.EVENT_LENGTH) / START_STEP + 1
	return float(n * MapPlan.EVENT_PERIOD + START_STEP * (_mix(_salt(zone), n) % steps))


## Its kind: of three events in a row in a map each kind is one, in a shuffled order.
static func kind_of(zone: StringName, n: int) -> String:
	var kinds: Array = MapPlan.EVENT_KINDS
	var turn := _mix(_salt(zone) + 7, floori(float(n) / 3.0)) % 6
	var k := posmod(n, 3)
	return String(kinds[(turn + k) % 3 if turn < 3 else posmod(turn - k, 3)])


## Event `n` of a map: {n, kind, start, until, camp, spot} ({} for none). `camp` is the index
## of a camp of ZoneData (where the horde and the leader stand, the nearest one of a chest),
## `spot` the place on the ground (x, z).
static func event(zone: StringName, n: int) -> Dictionary:
	if not MapPlan.has(zone):
		return {}
	var start := start_of(zone, n)
	if not MapPlan.open(start):
		return {}
	var out := {"n": n, "kind": kind_of(zone, n), "start": start, "until": start + float(MapPlan.EVENT_LENGTH), "camp": 0, "spot": Vector2.ZERO}
	var camps: Array = ZoneData.get_zone(zone).get("camps", [])
	var roll := _mix(_salt(zone) + 31, n)
	if out.kind == "chest":
		var spots := chest_spots(zone)
		if not spots.is_empty():
			out.spot = spots[roll % spots.size()]
			var best := INF
			for i in camps.size():
				var d: float = (camps[i].pos as Vector2).distance_to(out.spot)
				if d < best:
					best = d
					out.camp = i
		return out
	# Never in the camp another visitor of those minutes stands in.
	var taken := _taken_camps(zone, start, float(out.until), camps.size())
	var free: Array[int] = []
	for i in camps.size():
		if not taken.has(i):
			free.append(i)
	if not free.is_empty():
		out.camp = free[roll % free.size()]
	if not camps.is_empty():
		out.spot = camps[int(out.camp)].pos
	return out


## The camps the golden monster (WorldEvents.golden_pick) and the rare dragon (rare_camp)
## visit between `from` and `to`.
static func _taken_camps(zone: StringName, from: float, to: float, camps: int) -> Dictionary:
	var out := {}
	for n in range(int(floor(from / float(WorldEvents.GOLDEN_PERIOD))), int(floor(to / float(WorldEvents.GOLDEN_PERIOD))) + 1):
		var at := WorldEvents.golden_start(n)
		if at < to and at + float(WorldEvents.GOLDEN_LENGTH) > from:
			out[WorldEvents.golden_pick(n, zone, camps, 1).x] = true
	if bool(ZoneData.get_zone(zone).get("rare_dragon", false)):
		for t in [from, to]:
			var rare := WorldEvents.rare_now(t)
			if not rare.is_empty():
				out[WorldEvents.rare_camp(int(rare.window), camps)] = true
	return out


## The event running in a map at `t` (event()), or {}.
static func now(zone: StringName, t: float) -> Dictionary:
	if not MapPlan.has(zone) or not MapPlan.open(t):
		return {}
	var n := number_at(t)
	var start := start_of(zone, n)
	if t < start or t >= start + float(MapPlan.EVENT_LENGTH):
		return {}
	return event(zone, n)


## The next event to begin after `t` (the running one is not it).
static func next(zone: StringName, t: float) -> Dictionary:
	if not MapPlan.has(zone):
		return {}
	t = maxf(t, float(MapPlan.OPEN_UNIX) - 1.0)
	var n := number_at(t)
	for k in 3:
		if start_of(zone, n + k) > t and MapPlan.open(start_of(zone, n + k)):
			return event(zone, n + k)
	return {}


## The map card's line: "หีบสมบัติ เหลือ 2:10", "เหตุการณ์ถัดไปอีก 5 นาที" ("" before the events
## begin and in a map without them).
static func chip_text(zone: StringName, t: float) -> String:
	if not MapPlan.has(zone) or not MapPlan.open(t):
		return ""
	var n := number_at(t)
	var start := start_of(zone, n)
	if t >= start and t < start + float(MapPlan.EVENT_LENGTH) and MapPlan.open(start):
		var left := int(ceil(start + float(MapPlan.EVENT_LENGTH) - t))
		return "%s เหลือ %d:%02d" % [NAMES[kind_of(zone, n)], left / 60, left % 60]
	if t >= start:
		start = start_of(zone, n + 1)
	return "เหตุการณ์ถัดไปอีก %d นาที" % maxi(1, int(ceil((start - t) / 60.0)))


## Whether this hero was paid for event `n` of a map already.
static func done(zone: StringName, n: int) -> bool:
	return Game.has_profile and int(Game.profile.flags.get(flag_of(zone), -1)) >= n


static func flag_of(zone: StringName) -> String:
	return "fev|%s" % zone


## The ways, the entrance, the doors and the boss's court of a map (Zone._build_field,
## the star maps' own layouts): {paths, keep}, keep as [x, z, radius].
static func _ground(zone: StringName) -> Dictionary:
	var data := ZoneData.get_zone(zone)
	var layout := {}
	match zone:
		DivineRegionData.ID: layout = DivineRegionArt.layout()
		DrownedAbyssData.ID: layout = DrownedAbyssArt.layout()
		SkyIsleData.ID: layout = SkyIsleArt.layout()
		HeavenRealmData.ID: layout = HeavenRealmArt.layout()
		UnderworldData.ID: layout = UnderworldArt.layout()
		_:
			if StarProgression.is_region(zone):
				layout = StarRegionArt.layout(zone)
	var paths: Array = []
	var keep: Array[Vector3] = []
	if layout.is_empty():
		var r := Zone.HUNT_RADIUS
		paths = [PackedVector2Array([Vector2(-r, 0), Vector2(-20, 4), Vector2(0, -2), Vector2(26, 6), Vector2(r, 0)])]
		keep = [Vector3(-r + 8.0, 0, 16.0), Vector3(r - 8.0, 0, 14.0), Vector3(30, 26, 14.0)]
	else:
		paths = layout.paths
		keep = [Vector3(layout.spawn.x, layout.spawn.z, 14.0), Vector3(layout.exit.x, layout.exit.z, 10.0), Vector3(layout.boss_pos.x, layout.boss_pos.z, 15.0)]
		if zone == DrownedAbyssData.ID:
			keep.append(Vector3(Zone.HEAVEN_PORTAL_SPOT.x, Zone.HEAVEN_PORTAL_SPOT.z, 9.0))
	for camp in data.get("camps", []):
		keep.append(Vector3(camp.pos.x, camp.pos.y, float(camp.radius) + 2.5))
	return {"paths": paths, "keep": keep}


## Where a chest may stand in a map: at the side of its ways (nothing grows or is built
## there, and everyone can walk there), off the camps, the doors and the boss's court.
static func chest_spots(zone: StringName) -> Array:
	if _spots.has(zone):
		return _spots[zone]
	var out: Array[Vector2] = []
	var ground := _ground(zone)
	for path: PackedVector2Array in ground.paths:
		for i in path.size() - 1:
			var side := (path[i + 1] - path[i]).normalized().orthogonal() * 0.9
			var steps := maxi(1, int(path[i].distance_to(path[i + 1]) / 3.0))
			for k in steps:
				var p := path[i].lerp(path[i + 1], (float(k) + 0.5) / float(steps)) + side * (1.0 if (k + i) % 2 == 0 else -1.0)
				var ok := true
				for c: Vector3 in ground.keep:
					if p.distance_to(Vector2(c.x, c.y)) < c.z:
						ok = false
						break
				if ok and not out.any(func(o: Vector2) -> bool: return o.distance_to(p) < 2.0):
					out.append(p)
	_spots[zone] = out
	return out


## The gold a minute of plain hunting in a map pays (the world players' pace), and the forge
## jewels: {"gold", "jewels": {id: count}}.
static func minute(zone: StringName) -> Dictionary:
	if _rates.has(zone):
		return _rates[zone]
	var data := ZoneData.get_zone(zone)
	var sum := 0.0
	var n := 0
	for camp in data.get("camps", []):
		for id in camp.monsters:
			sum += float(MonsterData.stats_for(StringName(id), (int(camp.levels[0]) + int(camp.levels[1])) / 2).gold)
			n += 1
	var star := int(data.get("star", 0))
	var top := MapPlan.by_stars(zone) or zone == &"void"
	var pace := WorldGear.kills_per_minute(Game.MAX_LEVEL if top else mini(int(data.level[1]), Game.MAX_LEVEL - 1), star)
	var jewels := {}
	var rates: Dictionary = data.get("jewel_drop", ItemData.JEWEL_DROP)
	var stack := 1.0
	if bool(data.get("underworld_loot", false)):
		stack = float(int(UnderworldData.DIAMOND_STACK[0]) + int(UnderworldData.DIAMOND_STACK[1])) * 0.5
	for id in rates:
		jewels[String(id)] = float(rates[id]) * pace * stack
	_rates[zone] = {"gold": sum / float(maxi(1, n)) * pace, "jewels": jewels}
	return _rates[zone]


## What an event pays on average (drops of its monsters aside), before the hero's own boosts:
## {"gold": int, "jewels": {"purple": x, "pink": x, "chaos": x}, "minutes": x}. The leader
## adds feature_drops, whose chance is FEATURE_TIMES a kill's.
static func worth(zone: StringName, kind: String) -> Dictionary:
	if not MapPlan.has(zone) or not PAY_MINUTES.has(kind):
		return {"gold": 0, "jewels": {}, "minutes": 0.0}
	var minutes := float(PAY_MINUTES[kind])
	var rate := minute(zone)
	var jewels := {}
	for id in rate.jewels:
		jewels[id] = maxf(float(rate.jewels[id]) * minutes, float(PAY_LEAST.get(id, 0.0)))
	return {"gold": maxi(100, int(round(float(rate.gold) * minutes / 100.0)) * 100), "jewels": jewels, "minutes": minutes}


## The jewels of one pay (worth's averages: the whole part sure, the rest a chance), on `roll`.
static func jewel_drops(zone: StringName, kind: String, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	var jewels: Dictionary = worth(zone, kind).jewels
	for id in jewels:
		var sure := int(floor(float(jewels[id])))
		var count := SantaBox.jewel_n(sure) if sure > 0 else 0
		if roll.randf() < SantaBox.jewel(float(jewels[id]) - float(sure)):
			count += 1
		if count > 0:
			out.append(ItemData.jewel(String(id), count))
	return out


## The leader's extra chance at `chance` a kill: FEATURE_TIMES of it, as the hero's boosts
## and the festivals raise it, inside the caps.
static func _times(zone: StringName, chance: float, jewel := false) -> float:
	var c := minf(1.0, chance * FEATURE_TIMES)
	c = SantaBox.jewel(c) if jewel else SantaBox.gear(c)
	return minf(c, FEATURE_CAP) if CAPPED.has(zone) else c


## The leader's one roll of what its map is hunted for (MapPlan.feature): a list of items,
## often empty. `level` its level, `cls` the hero's class.
static func feature_drops(zone: StringName, cls: StringName, level: int, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	var f := MapPlan.feature(zone)
	match String(f.get("kind", "")):
		"slot":
			if roll.randf() < _times(zone, float(f.chance)):
				out.append(ItemData.generate(level, ItemData.drop_class(cls, roll), roll, maxi(int(f.rarity), ItemData.roll_rarity(roll)), String(f.slot)))
		"book":
			var book := SkillBook.drop_for(level, false, roll, FEATURE_TIMES * WorldEvents.drop_multiplier(WorldPresence.clock()))
			if not book.is_empty():
				out.append(book)
		"wing":
			if roll.randf() < _times(zone, float(f.chance)):
				out.append(ItemData.wings(roll, String(ItemData.drop_class(cls, roll))))
		"double":
			for what in f.what:
				match String(what):
					"divine":
						for i in int(FEATURE_TIMES):
							var got := DivineGearData.drops(ItemData.drop_class(cls, roll), false, false, roll)
							if not got.is_empty():
								out.append_array(got)
								break
					"scale":
						if roll.randf() < _times(zone, EndgameFields.SCALE_NORMAL, true):
							out.append(ItemData.jewel(EndgameFields.SCALE))
					"core":
						if roll.randf() < _times(zone, EndgameFields.SET_CORE_DROP * WorldEvents.core_multiplier(WorldPresence.clock()), true):
							out.append(ItemData.jewel(EndgameFields.SET_CORE))
					"jewel":
						for id in EndgameFields.JEWEL_DROP:
							if roll.randf() < _times(zone, float(EndgameFields.JEWEL_DROP[id]), true):
								out.append(ItemData.jewel(String(id)))
		"own":
			_own_drops(zone, cls, roll, out)
	return out


## The maps whose own table is their feature.
static func _own_drops(zone: StringName, cls: StringName, roll: RandomNumberGenerator, out: Array) -> void:
	match zone:
		SkyIsleData.ID:
			if roll.randf() < _times(zone, SkyIsleLoot.WEAPON_DROP):
				out.append(DragonGearData.weapon(ItemData.drop_class(cls, roll), roll))
			if roll.randf() < _times(zone, SkyIsleLoot.WING_DROP):
				out.append(DragonGearData.wings(ItemData.drop_class(cls, roll), roll))
			if roll.randf() < _times(zone, Star350Gear.DROP_NORMAL):
				out.append(Star350Gear.item(String(ItemData.drop_class(cls, roll)), Star350Gear.SLOTS[roll.randi() % Star350Gear.SLOTS.size()]))
		HeavenRealmData.ID:
			if roll.randf() < _times(zone, Star500Gear.PIECE_CHANCE):
				out.append(Star500Gear.item(String(ItemData.drop_class(cls, roll)), Star500Gear.roll_slot(roll)))
		UnderworldData.ID:
			for i in int(FEATURE_TIMES):
				var got := UnderworldData.chatur_drops(cls, roll)
				if not got.is_empty():
					out.append(got[0])
					break
			if roll.randf() < minf(FEATURE_CAP, MountData.DROP * FEATURE_TIMES * WorldEvents.drop_multiplier(WorldPresence.clock())):
				out.append(ItemData.jewel(MountData.mat_of("dark_steed")))
		_:
			if StarProgression.is_region(zone) and roll.randf() < _times(zone, Zone.STAR_GEAR_NORMAL):
				out.append(StarProgression.random_item(ItemData.drop_class(cls, roll), int(ZoneData.get_zone(zone).gear_star), roll))
