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

## Where the decoration of the levelling maps stands over the main way (x).
const ARCHES: Array[float] = [-54.0, -47.0, -8.0, 14.0, 46.0, 53.0]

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
		# The arches and gates over the way (world/decor): a chest under one would be hidden.
		for x: float in ARCHES:
			for i in paths[0].size() - 1:
				var a: Vector2 = paths[0][i]
				var b: Vector2 = paths[0][i + 1]
				if x >= a.x and x < b.x:
					keep.append(Vector3(x, lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)), 6.0))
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


## --- The event of the hero's map ------------------------------------------------------------

## Mob metas: the number of the event it belongs to, and what it is in it.
const META := "fevent"
const ROLE := "fevent_role"
const HORDE := "horde"
const LEADER := "leader"
const GUARD := "guard"
## Seconds left below which an event does not begin any more for a hero who comes late.
const LATE := 45.0
## The pack (at most HORDE_PART of what the map holds: 12 in the star regions), the
## chest's watch.
const HORDE_SIZE := 14
const HORDE_PART := 0.6
const GUARDS := 3
## The kills of a horde the hero's side needs for the pay, and the share of one that counts.
const HORDE_KILLS := 3
const KILL_SHARE := 0.34
## The share of the leader's fight that earns its pay.
const LEADER_SHARE := 0.3
## World players that help the hero at once, and the share of the leader they stop at.
const HELPERS := 2
const HELPER_SHARE := 0.35
const HELP_RANGE := 40.0
## How near the chest opens, and the seconds it stands before it can.
const OPEN_RANGE := 2.6
const OPEN_AFTER := 2.0
## A monster nearer the hero than this is never taken away before his eyes.
const IN_SIGHT := 24.0
## The hero is this far from what fell: the pay drops beside him instead.
const NEAR := 25.0
const LEADER_ATK := 1.25
## Its body, a shade darker and toward violet.
const LEADER_TINT := Color(0.84, 0.66, 1.0)
## The leader's HP in HP of its own kind, and the HP of a horde's monsters and the chest's
## watch, by the map's place (see leader_hp, soft).
const LEADER_SECONDS := 50.0
const MOVES_MELEE: Array[String] = ["cleave", "spin", "pounce", "lunge"]
const MOVES_RANGED: Array[String] = ["volley", "mortar", "beam"]

static var _chest_body: ArrayMesh
static var _chest_lid: ArrayMesh
static var _crown: ArrayMesh
static var _flag: ArrayMesh
static var _ring: TorusMesh
static var _ring_mat: StandardMaterial3D

var zone: Zone
## The event of this window (event()), {} between events; `over` once it is done here.
var current := {}
var over := false
## The event's monsters this game runs.
var mobs: Array[Mob] = []
## The horde's monsters this game's hero (and party) brought down, and other real players.
var kills := 0
var theirs := 0
var chest: Node3D
## What was paid here, oldest first: {n, kind, gold, items} (tests).
var paid: Array = []
var roll := RandomNumberGenerator.new()
var _lid: Node3D
var _sign: Label3D
var _sign_text := ""
var _camp_flag: Node3D
var _base: Array[int] = []
var _pending := 0
var _pending_for := 0.0
var _size := 0
var _told := -1
var _was_mirror := false
var _since := 0.0
var _tell_in := 0.0
var _in := 0.5
var _step := 1.0


## The map's event node (made for a hunting map of the plan), or null.
static func attach(p_zone: Zone) -> FieldEvents:
	if p_zone == null or not MapPlan.has(p_zone.zone_id) or p_zone.is_town or p_zone.is_pvp or p_zone.is_tower or p_zone.is_hall:
		return null
	var old := of(p_zone)
	if old != null:
		return old
	var node := FieldEvents.new()
	node.name = "FieldEvents"
	node.zone = p_zone
	node.roll.randomize()
	p_zone.add_child(node)
	return node


static func of(p_zone: Node) -> FieldEvents:
	if p_zone == null or not is_instance_valid(p_zone):
		return null
	return p_zone.get_node_or_null("FieldEvents") as FieldEvents


func _process(delta: float) -> void:
	_in -= delta
	if _in > 0.0:
		return
	tick(_step)
	# Quicker while a pack gathers and while the hero is about to reach the chest.
	_step = 0.2 if _pending > 0 or _chest_near() else 1.0
	_in = _step


func _ready_to_run() -> bool:
	return zone != null and is_instance_valid(zone) and zone.is_built and Game.has_profile and is_instance_valid(zone.hero) and not zone._camps.is_empty()


func is_mirror() -> bool:
	return zone.sync != null and is_instance_valid(zone.sync) and zone.sync.is_mirror()


## Once a second (more often while a pack gathers): the event comes, goes and is looked after.
func tick(passed := 1.0) -> void:
	if not _ready_to_run():
		return
	var t := WorldPresence.clock()
	if not current.is_empty() and (t >= float(current.until) or number_at(t) != int(current.n)):
		_close()
	var mirror := is_mirror()
	if mirror != _was_mirror:
		_was_mirror = mirror
		_link_changed(mirror, t)
	if current.is_empty():
		current = now(zone.zone_id, t)
		if current.is_empty():
			return
		_begin(t, mirror)
	_since += passed
	if mirror:
		if not over and _told != int(current.n) and String(current.kind) != "chest" and living(String(current.kind)) > 0:
			_tell(t)
	else:
		_look_after(t, passed)
	if not over and chest != null:
		_tick_chest()
	elif not over and _camp_flag != null:
		_set_sign("ฝูงบุก เหลือ %d ตัว" % (living(HORDE) + _pending))


## The event of this window starts (or the hero comes in the middle of it).
func _begin(t: float, mirror: bool) -> void:
	over = false
	kills = 0
	theirs = 0
	_since = 0.0
	_tell_in = 0.0
	if done(zone.zone_id, int(current.n)) or float(current.until) - t < LATE or int(Game.paragon().level) < int(zone.data.get("star", 0)):
		over = true
		return
	if String(current.kind) == "chest":
		_place_chest()
		_tell(t)
	if not mirror:
		_call_monsters(t)


## Its monsters, run by this game.
func _call_monsters(t: float) -> void:
	_base.clear()
	var total := 0
	for camp in zone._camps:
		_base.append(int(camp.count))
		total += int(camp.count)
	match String(current.kind):
		"chest": _size = GUARDS
		"horde": _size = mini(HORDE_SIZE, int(float(total) * HORDE_PART))
		"leader": _size = 1
	_pending = _size
	_pending_for = 0.0
	_lend()
	_gather()
	if String(current.kind) != "chest":
		_tell(t)


## Every slot of the event's monsters is lent by a camp: the horde's own camp gives all of
## its, the others one at a time, the fullest first, and keep at least one.
func _lend() -> void:
	var counts := _base.duplicate()
	var need := _size
	var own := int(current.camp) if String(current.kind) == HORDE else -1
	if own >= 0 and own < counts.size():
		need -= mini(need, counts[own])
		counts[own] = 0
	while need > 0:
		var best := -1
		var most := -1000
		for i in counts.size():
			if i == own or counts[i] <= 1:
				continue
			# The camp the hero hunts in last of all.
			var camp: Dictionary = zone._camps[i]
			var near := Vector2(zone.hero.global_position.x - float(camp.pos.x), zone.hero.global_position.z - float(camp.pos.y)).length() < IN_SIGHT + float(camp.radius)
			var lends: int = counts[i] - (100 if near else 0)
			if lends > most:
				most = lends
				best = i
		if best < 0:
			break
		counts[best] -= 1
		need -= 1
	for i in mini(counts.size(), zone._camps.size()):
		zone._camps[i].count = counts[i]


func _give_back() -> void:
	for i in mini(_base.size(), zone._camps.size()):
		zone._camps[i].count = _base[i]
	_base.clear()


static func _idle(m: Variant) -> bool:
	return is_instance_valid(m) and m is Mob and not m.is_dead() and not m.is_queued_for_deletion() and not m.hostile and m.party_damage == 0 and m.others_damage == 0


## The map's living monsters, the event's among them (a boss and other visitors aside).
func _crowd() -> int:
	var n := 0
	for camp in zone._camps:
		for m in camp.mobs:
			if is_instance_valid(m) and not m.is_dead() and not m.is_queued_for_deletion():
				n += 1
	for m in mobs:
		if is_instance_valid(m) and not m.is_dead() and not m.is_queued_for_deletion():
			n += 1
	return n


## Brings the waiting monsters in, two at a time, while the map has room for them: the
## camps that lent a slot let an idle monster go first, out of the hero's sight.
func _gather() -> void:
	if _pending <= 0:
		return
	var limit := 0
	for c in _base:
		limit += c
	var room := limit - _crowd()
	for camp in zone._camps:
		if room >= 2:
			break
		var spare := (camp.mobs as Array).filter(func(m: Variant) -> bool: return is_instance_valid(m) and not m.is_dead()).size() - int(camp.count)
		for m in (camp.mobs as Array).duplicate():
			if spare <= 0 or room >= 2:
				break
			if not _idle(m) or zone.hero.target == m or _flat(m.global_position, zone.hero.global_position) < IN_SIGHT:
				continue
			camp.mobs.erase(m)
			m.remove_from_group("mobs")
			m.queue_free()
			spare -= 1
			room += 1
	for i in mini(mini(2, room), _pending):
		_pending -= 1
		_spawn(i)


func _spawn(_i: int) -> void:
	var role := {"chest": GUARD, "horde": HORDE, "leader": LEADER}[String(current.kind)] as String
	var camp: Dictionary = zone._camps[int(current.camp) % zone._camps.size()]
	var ids: Array = camp.monsters
	var id: StringName = ids[_mix(int(current.n), 5) % ids.size()] if role == LEADER else ids[roll.randi() % ids.size()]
	var level := int(camp.levels[1]) if role == LEADER else roll.randi_range(int(camp.levels[0]), int(camp.levels[1]))
	var angle := roll.randf() * TAU
	var r := sqrt(roll.randf()) * maxf(1.0, float(camp.radius) - 1.5)
	if role == GUARD:
		angle = TAU * float(mobs.size()) / float(GUARDS) + 0.6
		r = 3.0
	elif role == LEADER:
		r *= 0.4
	var spot := Vector3(current.spot.x + cos(angle) * r, 0, current.spot.y + sin(angle) * r)
	var m := Mob.new()
	m.setup(id, level, spot, zone.hero)
	m.set_meta(META, int(current.n))
	m.set_meta(ROLE, role)
	shape(m, zone.zone_id, true)
	m.position = spot + Vector3(0, 0.3, 0)
	zone.add_child(m)
	dress(m)
	mobs.append(m)


## The event's monsters on the host: the pack gathers, a leader nobody of the hero's side
## hit yet stays whole, the others here are told how it stands.
func _look_after(t: float, passed: float) -> void:
	mobs = mobs.filter(func(m: Variant) -> bool: return is_instance_valid(m) and not (m as Mob).is_dead() and not (m as Mob).is_queued_for_deletion())
	if over:
		_tell_in -= passed
		if _tell_in <= 0.0 and String(current.kind) != "chest":
			_tell_in = 15.0
			_send()
		return
	if _pending > 0:
		_pending_for += passed
		_gather()
		# No room for the rest of them (everything near is being fought): the pack is what came.
		if _pending_for > 25.0:
			_pending = 0
	match String(current.kind):
		"horde":
			# What world players took counts for nobody: the pack stays whole until the hero's side
			# begins on it, and never falls short of the kills it needs.
			var short := (_size if kills + theirs == 0 else HORDE_KILLS - kills - theirs) - mobs.size() - _pending
			if short > 0 and float(current.until) - t > 25.0:
				_pending += short
				_pending_for = 0.0
			elif mobs.is_empty() and _pending == 0:
				_clear()
			_plant_flag()
		"leader":
			for m in mobs:
				var moves: Array = m.get_meta("fevent_moves", [])
				if moves.size() > 1 and not m._winding:
					m.template["behavior"] = moves[int(_since / 3.0) % moves.size()]
				if m.party_damage <= 0 and m.hp < m.max_hp and not m.has_meta("fevent_taken") and not EntitySync.dealt_by_others(m):
					m.hp = m.max_hp
					m.others_damage = 0
					m._bar.set_ratio(1.0)
			if mobs.is_empty() and _pending == 0:
				_finish()


## Living monsters of a role of this event, whoever runs them.
func living(role: String) -> int:
	var n := 0
	for m in _all(role):
		n += 1
	return n


func _all(role: String) -> Array[Mob]:
	var out: Array[Mob] = []
	if current.is_empty() or not is_inside_tree():
		return out
	var from: Array = get_tree().get_nodes_in_group("mobs") if is_mirror() else mobs
	for node in from:
		if not is_instance_valid(node):
			continue
		var m := node as Mob
		if m != null and not m.is_dead() and not m.is_queued_for_deletion() and m.has_meta(ROLE) and String(m.get_meta(ROLE)) == role and int(m.get_meta(META, -1)) == int(current.n) and m.get_parent() == zone:
			out.append(m)
	return out


## One of them fell (Zone._on_mob_died, a real one or a mirror).
func died(m: Mob) -> void:
	mobs.erase(m)
	for part in ["LeaderCrown", "LeaderRing", "LeaderAura"]:
		if m.has_node(part):
			(m.get_node(part) as Node3D).visible = false
	if current.is_empty() or over or int(m.get_meta(META, -1)) != int(current.n):
		return
	var share := m.party_share()
	match String(m.get_meta(ROLE, "")):
		LEADER:
			if share >= LEADER_SHARE:
				_pay(m.global_position)
			_finish()
		HORDE:
			if share >= KILL_SHARE:
				kills += 1
				set_meta("last", m.global_position)
			elif EntitySync.dealt_by_others(m):
				theirs += 1
			if not is_mirror() and mobs.is_empty() and _pending == 0 and kills + theirs >= HORDE_KILLS:
				_clear()


## The pack is down in time.
func _clear() -> void:
	if kills >= HORDE_KILLS:
		_pay(get_meta("last", zone.hero.global_position))
	_finish()


## Nothing more of this event here; its slots go back to the camps.
func _finish() -> void:
	if over:
		return
	over = true
	_pending = 0
	_give_back()
	_drop_flag()
	_tell_in = 15.0
	_send()


## The window ends: what is left of it goes.
func _close() -> void:
	if not over:
		_give_back()
	for m in mobs:
		if not is_instance_valid(m) or m.is_dead() or m.is_queued_for_deletion():
			continue
		if String(m.get_meta(ROLE, "")) == HORDE and _settle(m):
			continue
		_send_off(m)
	mobs.clear()
	if chest != null and is_instance_valid(chest) and not over:
		_sink_chest(0.0)
	chest = null
	_lid = null
	_drop_flag()
	over = false
	_pending = 0
	current = {}


## One of a horde whose time is up lives on as a monster of the camp, if it has room.
func _settle(m: Mob) -> bool:
	var i := 0
	for camp in zone._camps:
		if Vector2(m.home.x - float(camp.pos.x), m.home.z - float(camp.pos.y)).length() <= float(camp.radius) + 1.0:
			camp.mobs = (camp.mobs as Array).filter(func(o: Variant) -> bool: return is_instance_valid(o) and not o.is_dead())
			if camp.mobs.size() < int(camp.count):
				camp.mobs.append(m)
				if m._label != null:
					m._label.modulate = Color(1, 0.95, 0.85)
				return true
			return false
		i += 1
	return false


func _send_off(m: Mob) -> void:
	m.remove_from_group("mobs")
	if zone.hero.target == m:
		zone.hero.set_target(null)
	if not m.is_dormant():
		VfxKit.sparks(zone, m.hit_point(), COLORS.leader, 12, 3.0, 0.5)
	m.queue_free()


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## --- The pay --------------------------------------------------------------------------------

func _pay(from: Vector3) -> void:
	var n := int(current.n)
	var kind := String(current.kind)
	if done(zone.zone_id, n):
		return
	Game.profile.flags[flag_of(zone.zone_id)] = n
	Game.mark_dirty()
	if _flat(from, zone.hero.global_position) > NEAR:
		from = zone.hero.global_position
	var t := WorldPresence.clock()
	var gold := int(float(worth(zone.zone_id, kind).gold) * WorldEvents.gold_multiplier(t))
	var piles := 3
	for i in piles:
		zone._spawn_loot({}, gold / piles if i > 0 else gold - gold / piles * (piles - 1), from + Vector3(cos(TAU * i / 3.0), 0, sin(TAU * i / 3.0)) * 0.7)
	var items := jewel_drops(zone.zone_id, kind, roll)
	if kind == LEADER:
		var level := int((zone._camps[int(current.camp) % zone._camps.size()].levels as Array)[1])
		for item in feature_drops(zone.zone_id, Game.class_id(), level, roll):
			items.append(item)
			zone._tell_drop(item, "%sดรอป %s!" % [NAMES.leader, ItemData.name_of(item)])
	for item in items:
		if not (item as Dictionary).is_empty():
			zone._spawn_loot(item, 0, from)
	VfxKit.sparks(zone, from + Vector3(0, 1.0, 0), COLORS.chest, 30, 5.0, 0.9)
	if ResourceLoader.exists("res://data/hunt_points.gd"):
		(load("res://data/hunt_points.gd") as GDScript).call("add", zone.zone_id, kind, t)
	paid.append({"n": n, "kind": kind, "gold": gold, "items": items})


## --- What it says and shows -----------------------------------------------------------------

## The one line of the event, in the chat, when it begins (or the hero comes to it).
func _tell(t: float) -> void:
	if _told == int(current.n):
		return
	_told = int(current.n)
	var left := float(current.until) - t
	var time := "%d นาที" % roundi(left / 60.0) if left >= 90.0 else "%d วินาที" % int(left)
	var place := String(zone._camps[int(current.camp) % zone._camps.size()].get("name", ""))
	var text := ""
	match String(current.kind):
		"chest": text = "หีบสมบัติโผล่ใกล้%s ล้มผู้เฝ้าแล้วเปิดได้เลย เหลือ %s" % [place, time]
		"horde": text = "ฝูงบุกที่%s ปราบให้หมดใน %s" % [place, time]
		"leader":
			var who := _all(LEADER)
			text = "%s โผล่ที่%s เหลือ %s" % [String(who[0].template.name) if not who.is_empty() else String(NAMES.leader), place, time]
	Game.world_chat.emit(Announcer.SPEAKER, text, COLORS[String(current.kind)])


## The minimap's mark: {"kind", "pos"}, {} when there is none.
func mark() -> Dictionary:
	if current.is_empty() or over or not _ready_to_run():
		return {}
	match String(current.kind):
		"chest":
			return {"kind": "chest", "pos": chest.global_position} if chest != null and is_instance_valid(chest) else {}
		"leader":
			var who := _all(LEADER)
			return {"kind": "leader", "pos": who[0].global_position} if not who.is_empty() else {}
	return {"kind": "horde", "pos": Vector3(current.spot.x, 0, current.spot.y)} if living(HORDE) > 0 or _pending > 0 else {}


## --- The chest ------------------------------------------------------------------------------

func _place_chest() -> void:
	chest = Node3D.new()
	chest.name = "EventChest"
	chest.position = Vector3(current.spot.x, 0.02, current.spot.y)
	# Its front to the middle of the map, where the hero comes from.
	chest.rotation.y = snappedf(atan2(-current.spot.x, -current.spot.y), PI * 0.25)
	zone.add_child(chest)
	_lid = chest_art(chest)
	# A soft shaft of gold light over it, seen from across the field (one draw).
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	beam.mesh = VfxKit._column_mesh()
	var glow := VfxKit.column_material(COLORS.chest, Color("fff0b8"), 0.8)
	glow.set_shader_parameter("falloff", 1.5)
	beam.material_override = glow
	beam.scale = Vector3(0.55, 6.5, 0.55)
	beam.position.y = 0.9
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chest.add_child(beam)
	_sign = _make_sign(chest, 2.15, COLORS.chest)
	_set_sign(NAMES.chest)


func _chest_near() -> bool:
	return not over and chest != null and is_instance_valid(chest) and is_instance_valid(zone.hero) and _flat(chest.global_position, zone.hero.global_position) < 14.0


func _tick_chest() -> void:
	var left := living(GUARD) + _pending
	_set_sign("%s\nล้มผู้เฝ้าก่อน (เหลือ %d)" % [NAMES.chest, left] if left > 0 else "%s\nเดินเข้าไปเปิดได้เลย" % NAMES.chest)
	if left > 0 or _since < OPEN_AFTER or zone.hero.is_dead() or _flat(chest.global_position, zone.hero.global_position) > OPEN_RANGE:
		return
	_open_chest()


func _open_chest() -> void:
	var at := chest.global_position
	_sign.visible = false
	(chest.get_node("Beam") as Node3D).visible = false
	var tween := _lid.create_tween()
	tween.tween_property(_lid, "rotation:x", deg_to_rad(-108.0), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	VfxKit.pillar(zone, at + Vector3(0, 0.5, 0), COLORS.chest, 4.5, 0.8, 0.9, Color("fff0b8"))
	AudioManager.play_sfx(&"quest_complete")
	_pay(at + Vector3(0, 0.5, 0))
	_finish()
	_sink_chest(5.0)


## It goes back into the ground after `wait` seconds.
func _sink_chest(wait: float) -> void:
	if chest == null or not is_instance_valid(chest):
		return
	var tween := chest.create_tween()
	tween.tween_interval(maxf(0.01, wait))
	tween.tween_property(chest, "scale", Vector3.ONE * 0.01, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(chest.queue_free)


func _make_sign(parent: Node3D, y: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0058 * BattleVfx.text_scale
	label.font_size = 44
	label.outline_size = 12
	label.modulate = color.lerp(Color.WHITE, 0.35)
	label.position = Vector3(0, y, 0)
	label.visibility_range_end = 34.0
	parent.add_child(label)
	return label


func _set_sign(text: String) -> void:
	if text == _sign_text and _sign != null and is_instance_valid(_sign) and _sign.text == text:
		return
	_sign_text = text
	if _sign != null and is_instance_valid(_sign):
		_sign.text = text


## A horde's war flag in the middle of its camp.
func _plant_flag() -> void:
	if _camp_flag != null or over:
		return
	_camp_flag = Node3D.new()
	_camp_flag.name = "HordeFlag"
	_camp_flag.position = Vector3(current.spot.x, 0, current.spot.y)
	zone.add_child(_camp_flag)
	var mi := MeshInstance3D.new()
	mi.mesh = flag_mesh()
	mi.visibility_range_end = 70.0
	_camp_flag.add_child(mi)
	_sign = _make_sign(_camp_flag, 4.5, COLORS.horde)


func _drop_flag() -> void:
	if _camp_flag != null and is_instance_valid(_camp_flag):
		_camp_flag.queue_free()
	_camp_flag = null


## --- The monsters' strength and look ----------------------------------------------------------

## What a horde's monster or a watchman of the chest has of its kind's HP: in the maps where
## one monster is a long fight a whole pack of them would not fall in an event's time.
static func soft(id: StringName) -> float:
	return float(SOFT.get(id, 1.0))


## The leader's HP in HP of its own kind: about LEADER_SECONDS of a fitting hero's blows.
static func leader_hp(id: StringName) -> float:
	return float(LEADER_HP.get(id, 12.0))


## By tests/tools/class_dps_probe (the three hitting classes in the map's gear, one foe).
const LEADER_HP := {
	&"meadow": 22.0, &"dark_forest": 30.0, &"desert": 38.0, &"snow": 38.0, &"volcano": 36.0, &"graveyard": 32.0,
	&"swamp": 28.0, &"storm": 31.0, &"sky": 38.0, &"abyss": 50.0, &"void": 62.0,
	&"dawn_forest": 27.0, &"crystal_valley": 24.0, &"sky_citadel": 24.0, &"eclipse_realm": 28.0,
	&"lotus_sanctum": 27.0, &"drowned_abyss": 37.0, &"sky_dragon_isle": 18.0, &"heaven_realm": 17.0, &"underworld": 1.0,
}
const SOFT := {&"underworld": 0.25}


## Makes `m` (set up, not in the tree yet; META and ROLE set) what it is in the event. A
## `fresh` one gets its HP too (a mirror has the host's).
static func shape(m: Mob, id: StringName, fresh: bool) -> void:
	if String(m.get_meta(ROLE, "")) == LEADER:
		m.template = m.template.duplicate()
		m.template["name"] = String(NAMES.leader) + String(m.template.name)
		m.template["height"] = float(m.template.height) * lerpf(1.7, 1.3, clampf((float(m.template.height) - 1.2) / 3.0, 0.0, 1.0))
		m.template["aggro"] = false
		m.template["toon_tint"] = (m.template.get("toon_tint", Color.WHITE) as Color) * LEADER_TINT
		m.template["tint"] = (m.template.get("tint", Color.WHITE) as Color) * LEADER_TINT
	_strengthen(m, id)
	if fresh:
		m.max_hp = maxi(1, int(float(m.max_hp) * _scale_of(m, id)))
		m.hp = m.max_hp


static func _scale_of(m: Mob, id: StringName) -> float:
	return leader_hp(id) if String(m.get_meta(ROLE, "")) == LEADER else soft(id)


## Its EXP (as much as its HP is worth), the leader's blows and moves; also of one taken
## over from a mirror, which has its look and HP already (adopt).
static func _strengthen(m: Mob, id: StringName) -> void:
	m.stats = m.stats.duplicate()
	m.stats["exp"] = maxi(1, int(float(m.stats.exp) * _scale_of(m, id)))
	if String(m.get_meta(ROLE, "")) == LEADER:
		m.stats["atk"] = maxi(1, int(float(m.stats.atk) * LEADER_ATK))
		m.set_meta("fevent_moves", _moves_of(m, id))


## The leader's two moves: its own, and one of another monster of its map (a plain one of
## MobAttack where the map's monsters have none).
static func _moves_of(m: Mob, id: StringName) -> Array:
	var own := String(MonsterData.get_monster(m.monster_id).get("behavior", ""))
	var out: Array = [own] if own != "" else []
	for camp in ZoneData.get_zone(id).get("camps", []):
		for other in camp.monsters:
			var template := MonsterData.get_monster(StringName(other))
			var move := String(template.get("behavior", ""))
			if out.size() < 2 and move != "" and not out.has(move) and not bool(template.get("elite", false)) and String(template.get("attack", "")) == String(m.template.get("attack", "")):
				out.append(move)
	if StarMonsters.has(m.monster_id) or DivineRegionData.has_monster(m.monster_id):
		return out
	var list := MOVES_RANGED if String(m.template.get("attack", "melee")) == "ranged" else MOVES_MELEE
	for move in list:
		if out.size() < 2 and not out.has(move):
			out.append(move)
	if own == "":
		m.template["behavior"] = out[0]
	return out


## Its look, on a monster already in the tree (a real one or a mirror).
static func dress(m: Mob) -> void:
	var role := String(m.get_meta(ROLE, ""))
	if m._label == null or m.has_meta("fevent_dressed"):
		return
	m.set_meta("fevent_dressed", true)
	m._label.modulate = (COLORS.leader if role == LEADER else COLORS.horde).lerp(Color.WHITE, 0.3)
	m._label.visibility_range_end = 40.0 if role == LEADER else 14.0
	if role != LEADER:
		return
	m._bar.scale = Vector3.ONE * 1.5
	var crown := MeshInstance3D.new()
	crown.name = "LeaderCrown"
	crown.mesh = crown_mesh()
	crown.scale = Vector3.ONE * clampf(m.visual.height * 0.28, 0.5, 1.3)
	crown.position.y = m.visual.height + 0.15
	# The name and the health bar over the crown.
	m._bar.position.y += crown.scale.y * 0.6
	m._label.position.y += crown.scale.y * 0.6 + 0.1
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(crown)
	var ring := MeshInstance3D.new()
	ring.name = "LeaderRing"
	ring.mesh = ring_mesh()
	ring.material_override = ring_material()
	var r := clampf(float(m.template.height) * 0.62, 1.0, 2.8)
	ring.scale = Vector3(r, 1.0, r)
	ring.position.y = 0.08
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(ring)
	var aura := VfxKit.buff_emitter(m, COLORS.leader)
	aura.name = "LeaderAura"
	aura.emission_sphere_radius = r
	aura.emitting = true


## Whether the loot of this kill is left out: a softened monster (soft) drops as often as its
## HP is worth, so a horde is no faster hunting than the map's own.
func poor(m: Mob) -> bool:
	return m.has_meta(ROLE) and String(m.get_meta(ROLE)) != LEADER and roll.randf() >= soft(zone.zone_id)


## --- Online (EntitySync) ------------------------------------------------------------------------

## The host ended the event: every game here pays its own and no new host starts it again.
func _send() -> void:
	if zone.sync != null and is_instance_valid(zone.sync) and zone.sync.is_host() and not current.is_empty():
		zone.sync._event(0, "fev", {"n": int(current.n), "done": 1})


func from_host(d: Dictionary) -> void:
	if current.is_empty() or over or int(Online.num(d.get("n", -1))) != int(current.n) or not is_mirror() or String(current.kind) == "chest":
		return
	if String(current.kind) == HORDE and kills >= HORDE_KILLS:
		_pay(get_meta("last", zone.hero.global_position))
	over = true
	_drop_flag()


## This game became a mirror of another's monsters, or runs its own again.
func _link_changed(mirror: bool, t: float) -> void:
	_pending = 0
	if mirror:
		mobs.clear()
		_give_back()
		_drop_flag()
		return
	if current.is_empty() or over or String(current.kind) == "chest":
		return
	mobs = mobs.filter(func(m: Variant) -> bool: return is_instance_valid(m))
	if not mobs.is_empty():
		_base.clear()
		for camp in zone._camps:
			_base.append(int(camp.count))
		_size = mobs.size()
		_lend()
	elif float(current.until) - t >= LATE:
		_call_monsters(t)
	else:
		over = true


## A new host of the zone took one of them over from its mirror (Zone.adopt_shared).
func adopt(m: Mob) -> void:
	# (Someone fought it before this game ran it: it keeps its wounds.)
	m.set_meta("fevent_taken", true)
	_strengthen(m, zone.zone_id)
	dress(m)
	if not current.is_empty() and int(m.get_meta(META, -1)) == int(current.n) and not over:
		mobs = mobs.filter(func(o: Variant) -> bool: return is_instance_valid(o))
		mobs.append(m)
	elif not _settle(m):
		_send_off.call_deferred(m)


## --- World players (FieldPlayer) --------------------------------------------------------------------

## Whether a world player may pick this monster of an event by itself: never the leader, and
## a horde's only once the hero's side has begun on it.
static func open_to_all(m: Mob, p_zone: Node) -> bool:
	match String(m.get_meta(ROLE, "")):
		LEADER: return false
		HORDE:
			var node := of(p_zone)
			return node == null or node.kills > 0 or node.over or node.current.is_empty()
	return true


## What `player` helps the hero's side with here, or null.
func help_for(player: FieldPlayer) -> Mob:
	if over or current.is_empty() or mobs.is_empty() or _was_mirror or String(current.kind) == "chest":
		return null
	if Vector2(player.global_position.x - current.spot.x, player.global_position.z - current.spot.y).length() > HELP_RANGE:
		return null
	var best: Mob = null
	if String(current.kind) == LEADER:
		best = mobs[0] if is_instance_valid(mobs[0]) and not mobs[0].is_dead() else null
		if best == null or best.party_damage <= 0 or float(best.others_damage) > HELPER_SHARE * float(best.others_damage + best.party_damage):
			return null
	elif kills > 0:
		var near := INF
		for m in mobs:
			if not is_instance_valid(m) or m.is_dead() or m.party_damage > 0 or zone.hero.target == m:
				continue
			var d := _flat(m.global_position, player.global_position) * (0.3 if player.target == m else 1.0)
			if d < near:
				near = d
				best = m
	if best == null:
		return null
	var busy := 0
	for node in get_tree().get_nodes_in_group("world_players"):
		var other := node as FieldPlayer
		if other != null and other != player and is_instance_valid(other.target) and other.target.has_meta(ROLE):
			busy += 1
	return best if busy < HELPERS else null


## --- Art (own-made, one mesh each, built once) ---------------------------------------------------

const WOOD := Color("c06a3c")
const WOOD_LOW := Color("8a4a2e")
const TRIM := Color("ffc94a")


## The chest's body under `parent`; returns the lid (it opens round its back edge).
static func chest_art(parent: Node3D) -> Node3D:
	if _chest_body == null:
		_chest_body = _body_mesh()
		_chest_lid = _lid_mesh()
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = _chest_body
	parent.add_child(body)
	var hinge := Node3D.new()
	hinge.name = "Lid"
	hinge.position = Vector3(0, 0.72, -0.46)
	parent.add_child(hinge)
	var lid := MeshInstance3D.new()
	lid.mesh = _chest_lid
	hinge.add_child(lid)
	return hinge


static func _body_mesh() -> ArrayMesh:
	var k := TownKit.new()
	# Four planked walls round an open box, a little wider at the top.
	k.block(Vector3(0, 0.38, 0.42), Vector3(1.5, 0.64, 0.08), WOOD, TownKit.WOOD)
	k.block(Vector3(0, 0.38, -0.42), Vector3(1.5, 0.64, 0.08), WOOD, TownKit.WOOD)
	k.block(Vector3(-0.71, 0.38, 0), Vector3(0.08, 0.64, 0.84), WOOD, TownKit.WOOD)
	k.block(Vector3(0.71, 0.38, 0), Vector3(0.08, 0.64, 0.84), WOOD, TownKit.WOOD)
	k.box(Vector3(0, 0.09, 0), Vector3(1.5, 0.1, 0.92), WOOD_LOW)
	k.of(TownKit.GOLD, func() -> void:
		# Foot and rim, corner straps, two bands, the lock's plate.
		k.box(Vector3(0, 0.1, 0.475), Vector3(1.6, 0.12, 0.05), TRIM)
		k.box(Vector3(0, 0.1, -0.475), Vector3(1.6, 0.12, 0.05), TRIM)
		k.box(Vector3(0, 0.67, 0.475), Vector3(1.6, 0.1, 0.05), TRIM)
		k.box(Vector3(0, 0.67, -0.475), Vector3(1.6, 0.1, 0.05), TRIM)
		for x: float in [-0.775, 0.775]:
			k.box(Vector3(x, 0.1, 0), Vector3(0.05, 0.12, 0.96), TRIM)
			k.box(Vector3(x, 0.67, 0), Vector3(0.05, 0.1, 0.96), TRIM)
			for z: float in [-0.44, 0.44]:
				k.box(Vector3(x * 0.965, 0.38, z), Vector3(0.14, 0.64, 0.14), TRIM)
				k.ball(Vector3(x, 0.06, z * 1.06), Vector3(0.13, 0.09, 0.13), TRIM, Color(0, 0, 0, 0), 8, 5)
		for x: float in [-0.36, 0.36]:
			k.box(Vector3(x, 0.38, 0.47), Vector3(0.11, 0.6, 0.04), TRIM)
		k.box(Vector3(0, 0.54, 0.49), Vector3(0.3, 0.32, 0.06), TRIM.lightened(0.12))
		# The hoard: coins heaped to the rim.
		k.ball(Vector3(0, 0.5, 0), Vector3(0.66, 0.24, 0.37), Color("ffd24a"), Color("e89a1c"), 14, 6, Basis.IDENTITY, 0.05)
		for i in 16:
			var a := float(i) * 2.4
			var r := 0.12 + 0.03 * float(i)
			k.lathe(Vector3(cos(a) * r * 1.1, 0.72 - r * 0.22, sin(a) * r * 0.55), [[0.0, -0.012], [0.075, -0.012], [0.075, 0.012], [0.0, 0.012]], Color("ffe27a") if i % 2 == 0 else Color("ffb830"), 8, Color(0, 0, 0, 0), true, Basis(Vector3(1, 0, 0.4).normalized(), 0.5 + float(i % 5) * 0.35))
		# A few spilled in front.
		for p: Vector3 in [Vector3(-0.62, 0.02, 0.74), Vector3(-0.42, 0.02, 0.86), Vector3(0.5, 0.02, 0.78), Vector3(0.72, 0.02, 0.66)]:
			k.lathe(p, [[0.0, 0.0], [0.08, 0.0], [0.08, 0.025], [0.0, 0.025]], Color("ffd24a"), 8, Color(0, 0, 0, 0), true))
	k.of(TownKit.CRYSTAL, func() -> void:
		for g: Array in [[Vector3(-0.3, 0.7, 0.14), Color("ff5d8f"), 0.1], [Vector3(0.34, 0.7, 0.06), Color("4fc8ff"), 0.11], [Vector3(0.06, 0.76, -0.1), Color("a978ff"), 0.1], [Vector3(0.0, 0.54, 0.535), Color("4fe0ff"), 0.075]]:
			k.lathe(g[0], [[0.0, -float(g[2])], [float(g[2]) * 0.8, 0.0], [0.0, float(g[2])]], g[1], 6, Color(0, 0, 0, 0), true))
	return k.mesh()


## The barrel lid: its hinge at the origin, its front at z 0.92.
static func _lid_mesh() -> ArrayMesh:
	var k := TownKit.new()
	var ribs := 8
	var rim := func(a: float, r: float) -> Vector3:
		return Vector3(0, sin(a) * r * 0.78, 0.46 - cos(a) * r)
	var arch := func(x0: float, x1: float, r: float, col: Color) -> void:
		for i in ribs:
			var a: Vector3 = rim.call(PI * float(i) / ribs, r)
			var b: Vector3 = rim.call(PI * float(i + 1) / ribs, r)
			var tone := col.darkened(0.1 if i % 2 == 0 else 0.0)
			k.quad(Vector3(x0, b.y, b.z), Vector3(x1, b.y, b.z), Vector3(x1, a.y, a.z), Vector3(x0, a.y, a.z), tone)
	arch.call(-0.75, 0.75, 0.46, WOOD)
	arch.call(0.73, -0.73, 0.41, WOOD_LOW)
	for side: float in [-0.75, 0.75]:
		for i in ribs:
			var a: Vector3 = rim.call(PI * float(i) / ribs, 0.46)
			var b: Vector3 = rim.call(PI * float(i + 1) / ribs, 0.46)
			k.tri(Vector3(side, 0, 0.46), Vector3(side, a.y, a.z), Vector3(side, b.y, b.z), WOOD_LOW, WOOD, WOOD)
	k.of(TownKit.GOLD, func() -> void:
		for band: Array in [[-0.79, -0.64], [-0.415, -0.305], [0.305, 0.415], [0.64, 0.79]]:
			arch.call(float(band[0]), float(band[1]), 0.495, TRIM)
			for side in 2:
				for i in ribs:
					var x := float(band[side])
					var a: Vector3 = rim.call(PI * float(i) / ribs, 0.495)
					var b: Vector3 = rim.call(PI * float(i + 1) / ribs, 0.495)
					var c: Vector3 = rim.call(PI * float(i + 1) / ribs, 0.45)
					var d: Vector3 = rim.call(PI * float(i) / ribs, 0.45)
					k.quad(Vector3(x, a.y, a.z), Vector3(x, b.y, b.z), Vector3(x, c.y, c.z), Vector3(x, d.y, d.z), TRIM.darkened(0.12))
		k.box(Vector3(0, 0.03, 0.935), Vector3(1.56, 0.08, 0.05), TRIM)
		k.box(Vector3(0, -0.02, 0.97), Vector3(0.17, 0.2, 0.05), TRIM.lightened(0.15)))
	return k.mesh()


## The leader's crown: a gold band, eight points with a pearl each, stones round it.
static func crown_mesh() -> ArrayMesh:
	if _crown != null:
		return _crown
	var k := TownKit.new()
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3.ZERO, [[0.44, 0.0], [0.47, 0.03], [0.44, 0.07], [0.45, 0.2], [0.41, 0.2], [0.4, 0.0], [0.44, 0.0]], TRIM, 20)
		for i in 8:
			var a := TAU * float(i) / 8.0 + PI * 0.5
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-out.z, 0, out.x)
			var high := 0.56 if i % 2 == 0 else 0.4
			var tip := out * 0.5 + Vector3(0, high, 0)
			for s: float in [0.44, 0.39]:
				k.tri(out * s + side * 0.175 + Vector3(0, 0.18, 0), tip, out * s - side * 0.175 + Vector3(0, 0.18, 0), TRIM, TRIM.lightened(0.3), TRIM)
			k.ball(tip, Vector3.ONE * 0.065, Color("fff3c8"), Color(0, 0, 0, 0), 8, 5))
	k.of(TownKit.CRYSTAL, func() -> void:
		for i in 8:
			var a := TAU * float(i) / 8.0 + PI * 0.5
			k.lathe(Vector3(cos(a), 0, sin(a)) * 0.46 + Vector3(0, 0.12, 0), [[0.0, -0.08], [0.065, 0.0], [0.0, 0.08]], Color("b46bff") if i % 2 == 0 else Color("ff5d8f"), 6, Color(0, 0, 0, 0), true))
	_crown = k.mesh()
	return _crown


## The horde's flag: a pole, a torn red cloth with two claw strokes, a horned tip.
static func flag_mesh() -> ArrayMesh:
	if _flag != null:
		return _flag
	var k := TownKit.new()
	k.post(Vector3.ZERO, Vector3(0, 3.9, 0), 0.085, 0.06, Color("6b4630"), 8)
	k.post(Vector3(-0.15, 3.55, 0), Vector3(1.65, 3.55, 0), 0.045, 0.045, Color("6b4630"), 6)
	for p: Vector3 in [Vector3(0.35, 0.05, 0.1), Vector3(-0.3, 0.05, 0.2), Vector3(0.05, 0.05, -0.35), Vector3(0.1, 0.05, 0.38)]:
		k.ball(p, Vector3(0.24, 0.17, 0.22), Color("9a93a6"), Color("6f6880"), 7, 5)
	k.ball(Vector3(0, 4.0, 0), Vector3.ONE * 0.15, Color("ffe9c8"), Color(0, 0, 0, 0), 9, 6)
	for side: float in [-1.0, 1.0]:
		k.tube([Vector3(0.1 * side, 4.05, 0), Vector3(0.32 * side, 4.14, 0), Vector3(0.38 * side, 4.42, 0)], [0.075, 0.055, 0.01], Color("fff0d8"), 6)
	var cols := 6
	var rows := 5
	var red := Color("d8402e")
	var dark := Color("8e1f2a")
	for y in rows:
		for x in cols:
			var spot := func(i: int, j: int) -> Vector3:
				var fx := float(i) / cols
				var fy := float(j) / rows
				var ragged := (0.32 if i % 2 == 1 else 0.0) * (1.0 if j == rows else 0.0)
				return Vector3(0.05 + fx * 1.5, 3.5 - fy * 1.75 + ragged, sin(fx * 5.0 + fy * 1.3) * 0.1 * fy)
			k.sway = float(y) / rows * 1.2
			k.quad(spot.call(x, y), spot.call(x + 1, y), spot.call(x + 1, y + 1), spot.call(x, y + 1), red.lerp(dark, float(y) / rows), red.lerp(dark, float(y + 1) / rows))
	k.sway = 0.5
	for i in 3:
		var x := 0.48 + 0.26 * i
		for z: float in [0.13, -0.13]:
			k.tri(Vector3(x + 0.24, 3.15, z), Vector3(x + 0.1, 3.15, z), Vector3(x - 0.06, 2.3, z), Color("ffe9c8"), Color("ffe9c8"), Color("ffe9c8"))
	_flag = k.mesh()
	return _flag


static func ring_mesh() -> TorusMesh:
	if _ring == null:
		_ring = TorusMesh.new()
		_ring.inner_radius = 0.86
		_ring.outer_radius = 1.0
		_ring.rings = 28
		_ring.ring_segments = 4
	return _ring


static func ring_material() -> StandardMaterial3D:
	if _ring_mat == null:
		_ring_mat = StandardMaterial3D.new()
		_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ring_mat.albedo_color = Color(COLORS.leader, 0.75)
	return _ring_mat
