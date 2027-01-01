class_name MapLife
extends RefCounted
## What the world players (WorldGear, ChatThreads) and the chat (ChatGuide, ChatFacts) ask of
## the map plan's parts: the exchanges of hunt points (HuntPoints), the field events
## (FieldEvents) and what a map drops (MapLoot). Each is read from its own class when that is
## in the game; without it the answer is "none", so nothing is ever said or counted of a
## thing that is not there.

const PARTS := {"points": "res://data/hunt_points.gd", "events": "res://world/field_events.gd", "loot": "res://data/map_loot.gd"}
## The world players take part in one event in so many (joins, WorldGear.EVENT_PART).
const EVENT_ONE_IN := 3
## They come to it this many seconds after it began, and are paid for it at its end.
const EVENT_COMING := 45.0

static var _parts := {}
static var _worth := {}
static var _costs := {}
static var _cheapest := {}


## The script of a part, null when the game has none.
static func part(id: String) -> GDScript:
	if not _parts.has(id):
		var path := String(PARTS[id])
		var script: GDScript = load(path) if ResourceLoader.exists(path) else null
		_parts[id] = script if script != null and script.can_instantiate() else null
	return _parts[id]


# --- Hunt points ------------------------------------------------------------------------

## What `zone` exchanges its points for (HuntPoints.OFFERS): [{id, what, cost, ...}], [] none.
static func offers(zone: StringName) -> Array:
	var points := part("points")
	return [] if points == null else (points.OFFERS as Dictionary).get(zone, [])


## The price of offer `id` of `zone` (of its slot `choice`), INF when there is no such offer.
static func cost(zone: StringName, id: String, choice := "") -> float:
	var key := [zone, id, choice]
	if not _costs.has(key):
		_costs[key] = INF
		for e: Dictionary in offers(zone):
			if String(e.id) == id:
				_costs[key] = float(part("points").cost_of(zone, id, choice))
	return _costs[key]


## The price of the cheapest offer of `zone`, INF for none.
static func cheapest(zone: StringName) -> float:
	if not _cheapest.has(zone):
		var least := INF
		for e: Dictionary in offers(zone):
			least = minf(least, cost(zone, String(e.id)))
		_cheapest[zone] = least
	return _cheapest[zone]


## The short name of offer `id` ("อุปกรณ์ดาว 150"; the จตุรเทพ jewellery by its slot `choice`),
## "" for none.
static func offer_name(zone: StringName, id: String, choice := "") -> String:
	for e: Dictionary in offers(zone):
		if String(e.id) == id:
			if String(e.what) == "chatur" and choice != "":
				return String(ItemData.SLOT_NAMES[choice]) + ChaturGear.TAG
			return String(part("points").short_name(zone, e))
	return ""


static func has_points(t: float) -> bool:
	return MapPlan.open(t) and part("points") != null


# --- Field events -----------------------------------------------------------------------

static func has_events(t: float) -> bool:
	return MapPlan.open(t) and part("events") != null


## The event running in `zone` at t ({n, kind, start, until, name}), {} for none.
static func event_now(zone: StringName, t: float) -> Dictionary:
	if not has_events(t) or not MapPlan.has(zone):
		return {}
	var e: Dictionary = part("events").now(zone, t)
	return {} if e.is_empty() else e.merged({"name": event_name(String(e.kind))})


## The next one to begin there, {} for none.
static func event_next(zone: StringName, t: float) -> Dictionary:
	if not has_events(t) or not MapPlan.has(zone):
		return {}
	var e: Dictionary = part("events").next(zone, t)
	return {} if e.is_empty() else e.merged({"name": event_name(String(e.kind))})


static func event_name(kind: String) -> String:
	return "" if part("events") == null else String(part("events").NAMES.get(kind, ""))


## Whether the player called `name` goes to event `n` of `zone` while it hunts there (one
## event in EVENT_ONE_IN; its own roll, the same on every device).
static func joins(name: String, zone: StringName, n: int) -> bool:
	return WorldEvents.roll("fieldevent|%s|%s|%d" % [name, zone, n]) % EVENT_ONE_IN == 0


## The forge jewels an event of `zone` pays on average, and the kills' worth of what the map is
## hunted for that its leader's own roll comes to (over the three kinds):
## {"purple", "pink", "chaos", "feature"}.
static func event_worth(zone: StringName) -> Dictionary:
	if _worth.has(zone):
		return _worth[zone]
	var out := {"purple": 0.0, "pink": 0.0, "chaos": 0.0, "feature": 0.0}
	var events := part("events")
	if events != null and MapPlan.has(zone):
		for kind in MapPlan.EVENT_KINDS:
			var jewels: Dictionary = events.worth(zone, kind).get("jewels", {})
			for id in ["purple", "pink", "chaos"]:
				out[id] += float(jewels.get(id, 0.0)) / float(MapPlan.EVENT_KINDS.size())
		out.feature = float(events.FEATURE_TIMES) / float(MapPlan.EVENT_KINDS.size())
	_worth[zone] = out
	return out


# --- What a map drops -------------------------------------------------------------------

## MapLoot.rows of `zone` at t ([] when the game has no such table).
static func rows(zone: StringName, t: float) -> Array:
	var loot := part("loot")
	return [] if loot == null or not MapPlan.has(zone) else loot.rows(zone, t)
