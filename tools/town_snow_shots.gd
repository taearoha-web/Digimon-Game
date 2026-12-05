extends Node
## Screenshots of the snow lying in the village over the Christmas festival
## (Christmas.snow_cover, ChristmasTown's drifts and the town_snow shaders): the village at
## noon on 5 Dec (10%), 7 Dec (40%), 13 Dec (~70%) and 20 Dec (100%), from the plaza with
## the tree, down the market street's roofs and from above, into the directory in the
## BOOK_SHOTS env var (user:// when unset).
##   xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/town_snow_shots.tscn

var out := ""


func thai(year: int, month: int, day: int, hour: int, minute := 0) -> float:
	return float(Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": hour, "minute": minute, "second": 0}) - WorldPlayers.TZ)


func _ready() -> void:
	out = OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	GameSettings.load_settings()
	GameSettings.quality = 2
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.relay = false
	Game.new_profile(&"warrior", "หิมะ", FaceKit.default_look())
	Game.profile.level = 60
	var views := [
		["plaza", Vector3(3.0, 4.2, 25.0), Vector3(0, 2.5, 0)],
		["street", Vector3(21.0, 3.0, 1.5), Vector3(55, 1.0, -1.0)],
		["homes", Vector3(-14.0, 3.2, 36.0), Vector3(-30, 0.3, 46)],
		["low", Vector3(-15.0, 1.8, 2.0), Vector3(-26, 0.0, 2.5)],
		["above", Vector3(-30.0, 42.0, 62.0), Vector3(0, 0, 6)],
	]
	var days := [["05dec", thai(2026, 12, 5, 12)], ["07dec", thai(2026, 12, 7, 12)], ["13dec", thai(2026, 12, 13, 12)], ["20dec", thai(2026, 12, 20, 12)]]
	var only := OS.get_environment("SNOW_DAYS")
	for d in days:
		if only != "" and not only.contains(String(d[0])):
			continue
		await _day(String(d[0]), float(d[1]), views)
	get_tree().quit(0)


func _day(tag: String, t: float, views: Array) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()
	# Daylight (SNOW_HOUR, default noon) so the snow reads; the clock still picks the day.
	DayNight.fixed_hour = float(OS.get_environment("SNOW_HOUR")) if OS.get_environment("SNOW_HOUR") != "" else 12.0
	Game.current_zone = &"town"
	Game.profile["spawn_override"] = ""
	var zone := Zone.new()
	zone.zone_id = &"town"
	zone.layout_seed = 5
	add_child(zone)
	for i in 2000:
		if zone.is_built:
			break
		await get_tree().process_frame
	if zone.hero != null:
		zone.hero.global_position = Vector3(0, 0, 19)
	var cam := Camera3D.new()
	cam.fov = 60.0
	zone.add_child(cam)
	cam.make_current()
	for v in views:
		cam.global_position = v[1]
		cam.look_at(v[2])
		for i in 40:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(out.path_join("snow_%s_%s.png" % [tag, String(v[0])]))
		print("shot %s %s cover=%.2f" % [tag, String(v[0]), Christmas.snow_cover()])
	zone.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
