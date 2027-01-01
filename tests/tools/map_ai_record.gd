extends Node
const MapAiDigest := preload("res://tests/tools/map_ai_digest.gd")
## Writes MapAiDigest.BASE (see there): run on the code before a change, never after it.
func _ready() -> void:
	MapAiDigest.ready_world()
	var out := {}
	var t0 := Time.get_ticks_msec()
	for i in MapAiDigest.players():
		out[str(i)] = MapAiDigest.of(i)
	print("RECORD %d players, %d ms" % [out.size(), Time.get_ticks_msec() - t0])
	var path := OS.get_environment("MAP_AI_OUT")
	var f := FileAccess.open(path if path != "" else ProjectSettings.globalize_path(MapAiDigest.BASE), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "\t"))
	f.close()
	var stars := {}
	for i in WorldPlayers.size():
		var p := WorldPlayers.progress_at(i, float(MapPlan.OPEN_UNIX))
		var k := "★%d" % (int(p.stars) / 50 * 50) if int(p.level) >= 100 else "Lv"
		stars[k] = int(stars.get(k, 0)) + 1
	print("at the opening: ", stars)
	get_tree().quit()
