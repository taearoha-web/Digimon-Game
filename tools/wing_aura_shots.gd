extends Node
## Screenshots of the wings' enhancement look (EnhanceFx: the +7/+9 glow on the feathers,
## the wing aura from +10, EnhanceFx.WING_STYLE) on a ★500 warrior in the Christmas village
## at night (and by day), close up, at every + where the look changes, for each wing-aura
## style; a side-by-side of the styles at +15; and the village camera under a street bulb
## string (ChristmasTown's wires). Into the directory in the BOOK_SHOTS env var.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/wing_aura_shots.tscn
## WING_STYLES (default "0,1,2"), WING_STEPS (default every step), WING_DAY=0 (no day shots),
## WING_CLASS (default warrior).

## The + where the wings' look changes: +7 the glow, +9 clearer, +10..+15 the aura's steps.
const STEPS: Array[int] = [0, 7, 9, 10, 11, 12, 13, 14, 15]
const STYLE_FILES: Array[String] = ["current", "designA", "designB"]
const SPOT := Vector3(1.5, 0.0, 15.0)

var out := ""
var zone: Zone
var cam: Camera3D


func thai(year: int, month: int, day: int, hour: int) -> float:
	return float(Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": hour, "minute": 0, "second": 0}) - WorldPlayers.TZ)


func _ready() -> void:
	out = OS.get_environment("BOOK_SHOTS")
	if out == "":
		out = "user://"
	GameSettings.load_settings()
	GameSettings.quality = 2
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.relay = false
	var cls := OS.get_environment("WING_CLASS") if OS.get_environment("WING_CLASS") != "" else "warrior"
	Game.new_profile(StringName(cls), "ปีกเทพ", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = 500
	for slot in ["weapon", "armor", "helm", "boots", "wings"]:
		Game.profile.equip[slot] = Star500Gear.item(cls, slot)
	WorldPresence.clock_offset = thai(2026, 12, 20, 12) - WorldPlayers.now()
	DayNight.fixed_hour = 21.0
	Game.current_zone = &"town"
	Game.profile["spawn_override"] = ""
	zone = Zone.new()
	zone.zone_id = &"town"
	zone.layout_seed = 5
	add_child(zone)
	for i in 3000:
		if zone.is_built:
			break
		await get_tree().process_frame
	var hero := zone.hero
	if OS.get_environment("WING_WIRE") != "0":
		await _wire_shot(hero)
	hero.global_position = SPOT
	hero.set_facing(0.0)
	hero.set_physics_process(false)
	hero.set_process(false)
	cam = Camera3D.new()
	cam.fov = 50.0
	zone.add_child(cam)
	cam.make_current()
	var styles := _ints("WING_STYLES", [0, 1, 2])
	var steps := _ints("WING_STEPS", STEPS)
	var day := OS.get_environment("WING_DAY") != "0"
	for style in styles:
		EnhanceFx.WING_STYLE = style
		var file: String = STYLE_FILES[clampi(style, 0, STYLE_FILES.size() - 1)]
		for plus in steps:
			await _shot(hero, plus, "%s_plus%02d" % [file, plus], false)
		if steps.has(15):
			await _shot(hero, 15, "%s_plus15_back" % file, true)
		if day:
			DayNight.fixed_hour = 12.0
			for plus in [10, 15]:
				if steps.has(plus):
					await _shot(hero, plus, "%s_plus%02d_day" % [file, plus], false)
			DayNight.fixed_hour = 21.0
	EnhanceFx.WING_STYLE = 0
	_side_by_side(styles)
	get_tree().quit(0)


func _ints(env: String, fallback: Array) -> Array:
	var text := OS.get_environment(env)
	if text == "":
		return fallback
	var list := []
	for part in text.split(","):
		list.append(int(part))
	return list


## Dresses the hero with its wings at +plus and shoots it close up from the front three
## quarters (or from behind).
func _shot(hero: Hero, plus: int, file: String, back: bool) -> void:
	var equip: Dictionary = Game.profile.equip
	equip["wings"]["plus"] = plus
	hero.visual.set_equipment(equip)
	_clear_view(hero)
	var yaw := deg_to_rad(195.0 if back else -28.0)
	hero.set_facing(deg_to_rad(-16.0))
	var at := hero.global_position + Vector3(0, 1.4, 0)
	cam.global_position = at + Vector3(sin(yaw) * 7.0, 0.7, cos(yaw) * 7.0)
	cam.look_at(at)
	for i in 45:
		await get_tree().process_frame
	var flair := hero.visual.find_child("WingFlair", true, false) as Node3D
	if flair != null and file.ends_with("plus15"):
		print("flair scale ", flair.global_transform.basis.get_scale(), " at ", flair.global_position - hero.global_position)
	_save(file)


## The village camera's own view (ThirdPersonCamera in town: 8 m back, 22° down, 1.5 m
## up) walking east down the market street just past a bulb string (x 24).
func _wire_shot(hero: Hero) -> void:
	hero.global_position = Vector3(27.5, 0.0, 0.5)
	hero.set_facing(PI * 0.5)
	var rig := zone.camera_rig
	if rig != null:
		rig.set_yaw_behind(PI * 1.5)
		rig.snap_to_target()
	for i in 45:
		await get_tree().process_frame
	_save("wire_night")
	print("camera at ", get_viewport().get_camera_3d().global_position)


## Keeps the villagers and other players out of the close-ups (hidden near the hero).
func _clear_view(hero: Hero) -> void:
	for body in zone.find_children("*", "Node3D", true, false):
		if body != hero and (body is CharacterBody3D or body is Npc or body is Villager) and (body as Node3D).global_position.distance_to(hero.global_position) < 12.0:
			(body as Node3D).visible = false


func _save(file: String) -> void:
	get_viewport().get_texture().get_image().save_png(out.path_join(file + ".png"))
	print("shot ", file)


## The styles at +15 side by side (the middle 3/5 of each shot).
func _side_by_side(styles: Array) -> void:
	var panels: Array[Image] = []
	for style in styles:
		var img := Image.load_from_file(out.path_join("%s_plus15.png" % STYLE_FILES[clampi(style, 0, 2)]))
		if img != null and not img.is_empty():
			panels.append(img)
	if panels.size() < 2:
		return
	var w := panels[0].get_width() * 3 / 5
	var h := panels[0].get_height()
	var sheet := Image.create(w * panels.size(), h, false, panels[0].get_format())
	for k in panels.size():
		sheet.blit_rect(panels[k], Rect2i((panels[k].get_width() - w) / 2, 0, w, h), Vector2i(w * k, 0))
	sheet.save_png(out.path_join("side_by_side_plus15.png"))
	print("shot side_by_side_plus15")
