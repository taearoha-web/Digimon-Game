extends RefCounted
## What the world players had and did before MapPlan.OPEN_UNIX, in short digests: the map
## plan must not rewrite a moment of it. tests/tools/map_ai_record.tscn wrote
## tests/tools/map_ai_base.json with it from the code before the plan reached the world
## players (commit b497b5b); tests/integration/map_ai_test reads the same again.

const BASE := "res://tests/tools/map_ai_base.json"
const COUNT := 64
const DAY := 86400.0
## Days before the opening at which the gear worn is written down.
const MOMENTS := [20.0, 12.0, 6.0, 3.0, 1.0, 0.25, 0.0]
## And the places: every so many hours over the last days.
const PLACE_DAYS := 12
const PLACE_HOURS := 1.7


## The players looked at: spread over the whole roster.
static func players() -> Array[int]:
	var out: Array[int] = []
	var n := WorldPlayers.ROSTER.size()
	for k in COUNT:
		out.append(k * n / COUNT)
	return out


## Player i's digest: {gear: [what it wears at each of MOMENTS], events: how many and the hash of every one
## of them up to the opening (its work too), places: the hash of where it was}.
static func of(i: int) -> Dictionary:
	var open := float(MapPlan.OPEN_UNIX)
	var gear: Array = []
	for d in MOMENTS:
		gear.append(WorldGear.signature_at_work(i, WorldPlayers.work_at(i, open - float(d) * DAY)).sha256_text().left(16))
	var w := WorldPlayers.work_at(i, open)
	var sim := WorldGear._sim(i, w)
	var n := sim.works.bsearch(w, false)
	var lines: PackedStringArray = []
	for k in n:
		lines.append("%.5f %s" % [sim.works[k], var_to_str(WorldGear._tales[sim.told[k]]).replace("\n", "")])
	var places: PackedStringArray = []
	for k in int(PLACE_DAYS * 24.0 / PLACE_HOURS):
		var s := WorldPlayers.state(i, open - 60.0 - float(k) * PLACE_HOURS * 3600.0)
		places.append("%s %s %s %s" % [s.place, s.doing, s.errand, s.party_id])
	return {"name": String(WorldPlayers.entry(i).name), "gear": gear, "events": n, "told": "\n".join(lines).sha256_text().left(24),
		"mount": str(WorldGear.mount_at_work(i, w)), "places": "\n".join(places).sha256_text().left(24)}


static func ready_world() -> void:
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	WorldGear.clear()
	# The clock some hours past the opening, as a player who comes then finds it.
	WorldPresence.clock_offset = float(MapPlan.OPEN_UNIX) + 6.0 * 3600.0 - WorldPlayers.now()
