class_name MapDecor
extends RefCounted
## The extra decoration of every map: which file of world/decor/ dresses which zone, called
## by [Zone] while it builds. Each file has `static func build(k: DecorKit) -> void`, which
## switches on k.zone_id and awaits k.pace() between set pieces. See [DecorKit] for the rules.

const FILES := {
	&"meadow": "fields_a", &"dark_forest": "fields_a", &"desert": "fields_a", &"snow": "fields_a",
	&"volcano": "fields_b", &"graveyard": "fields_b", &"swamp": "fields_b", &"storm": "fields_b",
	&"sky": "fields_c", &"abyss": "fields_c", &"void": "fields_c",
	&"dawn_forest": "star_fields", &"crystal_valley": "star_fields", &"sky_citadel": "star_fields", &"eclipse_realm": "star_fields",
	&"lotus_sanctum": "realms", &"drowned_abyss": "realms", &"sky_dragon_isle": "realms", &"heaven_realm": "realms", &"underworld": "realms",
	&"town": "town", &"guildwar": "town", &"hall": "town",
	&"arena": "stages", &"tower": "stages", &"pvp": "stages", &"maze": "stages", &"raid": "stages", &"dungeon": "stages", &"story": "stages",
}


## The key of a zone in [constant FILES]: its own id, or the kind of place it is (the raid,
## the dungeon, the story and trial stages, the maze and the guild halls).
static func key(id: StringName, data: Dictionary) -> StringName:
	for pair in [["raid", &"raid"], ["dungeon", &"dungeon"], ["story_stage", &"story"], ["ascend_trial", &"story"], ["maze", &"maze"], ["hall", &"hall"]]:
		if bool(data.get(pair[0], false)):
			return pair[1]
	return id


## Builds the decorations of `zone`. `clear` holds the circles (x, z, r) to keep off; what is
## set is added to it, so whatever the zone plants afterwards keeps off the decorations.
static func build(zone: Node3D, zone_id: StringName, radius: float, clear: Array[Vector3]) -> void:
	var id := key(zone_id, zone.data)
	var path := "res://world/decor/%s.gd" % String(FILES.get(id, ""))
	if not FILES.has(id) or not ResourceLoader.exists(path):
		return
	var k := DecorKit.new()
	k.setup(zone, id, radius, clear)
	await load(path).build(k)
