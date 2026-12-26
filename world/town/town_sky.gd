class_name TownSky
extends RefCounted
## What stands round and over the town: the mountains and waterfalls beyond the wall, the
## floating islands, the clouds and the sun.


static func build(parent: Node3D, look: Dictionary) -> void:
	WorldArt.landscape(parent, &"meadow", TownPlan.RADIUS, 2)
	Scenery.sky_dressing(parent, &"village", look, TownPlan.RADIUS, 2)
