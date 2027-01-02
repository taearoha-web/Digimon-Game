class_name MapFiles
extends RefCounted
## The big files that one map needs and the village does not: its picture, its music and the
## bodies of its monsters. The web build leaves most of them out of the first download and
## fetches them while the game runs (tools/web/pack_later.txt, written by pack_later_test from
## here); before a trip Main._fetch_map waits for those of the map ahead.

const MUSIC := "res://audio/music/%s.ogg"

static var _all: Array[String] = []
static var _roamers: Array[String] = []


## res:// paths of what the map `zone_id` needs; none for the village.
static func of(zone_id: StringName) -> PackedStringArray:
	var out: PackedStringArray = []
	if zone_id == &"town":
		return out
	var picture := TravelScreen.picture_path(zone_id)
	if picture != "":
		out.append(picture)
	out.append(MUSIC % String(ZoneData.get_zone(zone_id).get("music", &"meadow")))
	for look in looks(zone_id):
		out.append(ToonMonsterVisual.LOOK_DIR + look + ".res")
	return out


## The sculpted bodies (ToonMonsterVisual) that may appear on a map. A run through many kinds
## (the tower, the raid, the dragon tomb) may bring any of them.
static func looks(zone_id: StringName) -> Array[String]:
	var zone := ZoneData.get_zone(zone_id)
	var none: Array[String] = []
	if bool(zone.get("safe", false)) or bool(zone.get("pvp", false)) or bool(zone.get("guildwar", false)) or GuildHallData.is_hall(zone_id):
		return none
	_read()
	if bool(zone.get("story_stage", false)) or bool(zone.get("ascend_trial", false)):
		return _roamers
	var own := _own(zone)
	if own.is_empty():
		return _all
	for look in _roamers:
		if not own.has(look):
			own.append(look)
	return own


## Bodies no map calls its own: the rare dragon, the story's and the trial's foes, the run
## bosses. They may walk into any field.
static func roamers() -> Array[String]:
	_read()
	return _roamers


static func _read() -> void:
	if not _all.is_empty():
		return
	for file in DirAccess.get_files_at(ToonMonsterVisual.LOOK_DIR):
		_all.append(file.trim_suffix(".remap").trim_suffix(".res"))
	ZoneData.ensure()
	var settled := {}
	for zone_id: StringName in ZoneData.ZONES:
		for look in _own(ZoneData.ZONES[zone_id]):
			settled[look] = true
	for look in _all:
		if not settled.has(look):
			_roamers.append(look)


static func _own(zone: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var ids: Array = []
	for camp: Dictionary in zone.get("camps", []):
		ids.append_array(camp.monsters)
	ids.append(zone.get("boss", {}).get("monster", &""))
	for id: StringName in ids:
		var look := ToonMonsterVisual.look_of(MonsterData.get_monster(id)) if id != &"" else ""
		if look != "" and not out.has(look):
			out.append(look)
	return out
