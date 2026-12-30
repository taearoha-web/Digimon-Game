extends Node3D
## The fire phoenix alone (combat/chatur_ult/_fire_phoenix.gd): what it is made of, and its
## picture sheet: before a plain grey and in the real meadow by day, from the front, the side
## and three quarters, from the game's own camera, and as a black shape.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --path . res://tests/tools/phoenix_sheet.tscn -- OUT.png [WHAT]
##   WHAT: "sheet" (default), or names of SHOTS, comma separated (each a file beside OUT.png: a
##   quick look, before the grey), with "@map" added in the meadow, "@lean" the AI's bird.
const FirePhoenix := preload("res://combat/chatur_ult/_fire_phoenix.gd")
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const CELL := Vector2i(960, 600)

## Flying level past the camera, wings beating.
const GLIDE := {
	"points": [Vector3(-30, 5.2, 6), Vector3(-20, 4.6, 3), Vector3(-10, 5.4, 0.6), Vector3(0, 6.2, 0), Vector3(10, 6.4, -0.6), Vector3(20, 6.4, -2)],
	"backs": [Vector3(0, 1, 0.12), Vector3(0, 1, 0.12), Vector3(0, 1, 0.1), Vector3(0, 1, 0.08), Vector3(0, 1, 0), Vector3(0, 1, 0)],
	"keys": [[0.0, 0.8, 1.0, 0.75, 1.0, 0.85, 0.06, 0.0, -0.6, 0.0, 0.46], [2.0, 4.4, 1.0, 0.75, 1.0, 0.85, 0.06, 0.0, -0.6, 0.0, 0.46]],
}
## Risen before the camera, reared up, the wings thrown wide, the tail hanging below.
const HOLD := {
	"points": [Vector3(-6.0, -2.4, -3), Vector3(-2.2, 0.0, -0.6), Vector3(0.4, 2.9, 0.4), Vector3(0.25, 5.8, 0.3), Vector3(0, 8.5, 0), Vector3(0.1, 11, -0.4)],
	"backs": [Vector3(0.1, 0.6, -1), Vector3(0.1, 0.4, -1), Vector3(0, 0.1, -1), Vector3(0.05, 0.1, -1), Vector3(0.05, 0.1, -1), Vector3(0.05, 0.1, -1)],
	"keys": [[0.0, 1.0, 0.7, 0.5, 1.2, 0.3, 0.0, 0.0, -0.5, 0.0, 0.4], [1.0, 4.0, 1.45, 0.16, 0.6, 1.1, -0.15, -0.6, -1.15, 1.0, -0.36], [4.0, 4.02, 1.45, 0.16, 0.6, 1.1, -0.15, -0.6, -1.15, 1.0, -0.36]],
}
## As the field's own camera sees it (22 m off, 47 degrees down): climbing away over the foes
## with its back to the camera, the wings thrown wide, the tail streaming down round the hero.
const BEFORE_HERO := {
	"points": [Vector3(-4.0, 0.9, -7.0), Vector3(-8.2, 0.9, -3.4), Vector3(-7.0, 1.0, 1.4), Vector3(-2.8, 1.4, 2.6), Vector3(0.0, 2.6, -0.4), Vector3(0.6, 3.8, -3.6)],
	"backs": [Vector3(0.2, 1, 0.2), Vector3(0.3, 1, 0.2), Vector3(0.3, 1, 0), Vector3(-0.2, 1, 0.3), Vector3(-0.1, 0.8, 0.6), Vector3(0, 0.8, 0.6)],
	"keys": [[0.0, 1.0, 1.0, 0.6, 1.2, 0.6, 0.0, 0.0, -0.6, 0.0, 0.4], [1.0, 4.25, 1.4, 0.16, 0.6, 1.3, 0.1, 0.7, -0.5, -0.9, 0.0], [4.0, 4.27, 1.4, 0.16, 0.6, 1.3, 0.1, 0.7, -0.5, -0.9, 0.0]],
}
## Wings folded, head first.
const DIVE := {
	"points": [Vector3(-6, 14, -6), Vector3(-4, 11, -4), Vector3(-2, 8, -2), Vector3(0, 5, 0), Vector3(2, 2, 2), Vector3(4, -1, 4)],
	"backs": [Vector3(0.4, 1, 0.4), Vector3(0.4, 1, 0.4), Vector3(0.4, 1, 0.4), Vector3(0.4, 1, 0.4), Vector3(0.4, 1, 0.4), Vector3(0.4, 1, 0.4)],
	"keys": [[0.0, 0.5, 0.0, 0.0, 1.0, 0.12, 0.0, 0.0, -1.0, 0.0, 0.9], [1.0, 5.0, 0.0, 0.0, 1.0, 0.12, 0.0, 0.0, -1.0, 0.0, 0.9]],
}
## name -> [flight, clock, the camera from the trunk, what it looks at from the trunk, field of view].
const SHOTS := {
	"front": [GLIDE, 1.28, Vector3(12.5, 1.2, 0.4), Vector3(0, 0.3, 0), 58.0],
	"side": [GLIDE, 1.36, Vector3(-1.4, 1.6, 15.0), Vector3(-2.6, 1.3, 0), 52.0],
	"above": [GLIDE, 1.5, Vector3(3.0, 11.5, 6.5), Vector3(-2.0, 0, 0), 60.0],
	"wide": [HOLD, 2.0, Vector3(7.8, -1.6, 12.2), Vector3(0.4, -2.3, 0), 56.0],
	"wide_front": [HOLD, 2.4, Vector3(0.0, -1.0, 14.8), Vector3(0, -2.2, 0), 52.0],
	"dive": [DIVE, 0.55, Vector3(5.5, 1.5, 9.5), Vector3(-1.2, 1.2, -1.2), 52.0],
	"head": [HOLD, 2.4, Vector3(0.6, 2.2, 5.2), Vector3(0.05, 1.6, 0.0), 40.0],
	"head_side": [GLIDE, 1.36, Vector3(2.6, 1.0, 4.0), Vector3(1.4, 0.6, 0), 34.0],
	"wing": [HOLD, 2.4, Vector3(4.6, 1.5, 6.5), Vector3(4.2, 0.6, 0.0), 50.0],
	# From the game's own camera: it sweeps in, turns, and climbs with its wings wide.
	"game_in": [BEFORE_HERO, 0.36],
	"game_turn": [BEFORE_HERO, 0.62],
	"game": [BEFORE_HERO, 2.4],
	"beat_a": [GLIDE, 1.0, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"beat_b": [GLIDE, 1.17, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"beat_c": [GLIDE, 1.33, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"beat_d": [GLIDE, 1.5, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"beat_e": [GLIDE, 1.67, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"beat_f": [GLIDE, 1.83, Vector3(9.5, 3.0, 9.5), Vector3(-1.4, 0.3, 0), 58.0],
	"ash": [HOLD, 2.4, Vector3(3.0, 0.2, 14.0), Vector3(0, -2.4, 0), 54.0],
}

## The sheet, row by row: [shot, where ("grey", "map", "shape")].
const SHEET := [
	[["wide_front", "grey"], ["side", "grey"], ["wide", "grey"]],
	[["wide_front", "map"], ["side", "map"], ["wide", "map"]],
	[["game_in", "map"], ["game_turn", "map"], ["game", "map"]],
	[["above", "map"], ["head", "map"], ["ash", "grey"]],
	[["wide_front", "shape"], ["side", "shape"], ["wide", "shape"]],
]

var _cam: Camera3D
var _room: Array[Node] = []
var _zone: Zone


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var what := args[1] if args.size() > 1 else "sheet"
	GameSettings.load_settings()
	GameSettings.quality = 2
	get_window().size = CELL
	get_window().content_scale_size = CELL
	var began := Time.get_ticks_usec()
	FirePhoenix.warm()
	print("SAY sculpted in %.0f ms" % ((Time.get_ticks_usec() - began) / 1000.0))
	for part in [["bird", FirePhoenix.bird_mesh(true)], ["bird, lean", FirePhoenix.bird_mesh(false)], ["flames and embers", FirePhoenix.flames_mesh()], ["shadow", FirePhoenix.shadow_mesh()]]:
		var arrays: Array = (part[1] as ArrayMesh).surface_get_arrays(0)
		print("SAY %s: %d triangles, %d vertices" % [part[0], arrays[Mesh.ARRAY_INDEX].size() / 3, arrays[Mesh.ARRAY_VERTEX].size()])
	_cam = Camera3D.new()
	add_child(_cam)
	if what == "sheet":
		await _sheet(args[0])
	else:
		var map := what.contains("@map")
		if map:
			await _meadow()
		else:
			await _grey()
		var lean := what.contains("@lean")
		for name: String in what.replace("@map", "").replace("@lean", "").split(",", false):
			(await _shoot(name, not lean)).save_png(args[0].get_basename() + "_" + name + ("_map" if map else "") + ("_lean" if lean else "") + ".png")
	get_tree().quit()


## A plain mid-grey room with a grey floor.
func _grey() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("7f8388")
	add_child(env)
	_room.append(env)
	await get_tree().process_frame


## The real first field by day, its interface and monsters gone, the hero left standing: the
## bird is called at his feet, and seen from the game's own camera ("game") or a shot's.
func _meadow() -> void:
	DayNight.fixed_hour = 13.0
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	Probe.build(&"warrior", 100, 500)
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(&"meadow", true)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	_zone = main.zone
	_zone._boss_timer = 1.0e9
	for camp in _zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	var base := _zone._boss_spot
	_zone.hero.global_position = Vector3(base.x, _zone.hero.global_position.y, base.z + 3.0)
	_zone.hero.velocity = Vector3.ZERO
	_zone.camera_rig.set_yaw_behind(0.0)
	_zone.camera_rig.snap_to_target()
	await get_tree().create_timer(1.5).timeout
	for label in get_tree().root.find_children("*", "Label3D", true, false):
		(label as Label3D).visible = false


## A shot's picture. [param rich]: the hero's bird, not an AI's; [param bare]: without its
## flames and its shadow.
func _shoot(name: String, rich := true, bare := false) -> Image:
	var shot: Array = SHOTS[name]
	var holder := Node3D.new()
	add_child(holder)
	if _zone:
		holder.global_position = Vector3(_zone.hero.global_position.x, 0.0, _zone.hero.global_position.z - 1.5)
	var bird := FirePhoenix.call_up(holder, shot[0], 0.0, 1.0, rich)
	if name == "ash":
		var flight: Dictionary = (shot[0] as Dictionary).duplicate(true)
		flight.keys[1].append(0.0)
		flight.keys[2].append(1.0)
		bird.queue_free()
		bird = FirePhoenix.call_up(holder, flight, 0.0, 1.0, rich)
	bird.fly(shot[1])
	if bare:
		for part in ["FirePhoenixShadow", "FirePhoenixFlames"]:
			bird.get_node(part).visible = false
	if _zone:
		_zone.hero.visible = name.begins_with("game")
	if name.begins_with("game"):
		_zone.camera_rig.camera.make_current()
	else:
		var at: Vector3 = holder.global_position + bird.trunk.origin
		_cam.global_position = at + (shot[2] as Vector3)
		_cam.look_at(at + (shot[3] as Vector3))
		_cam.fov = shot[4]
		_cam.make_current()
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	holder.queue_free()
	img.convert(Image.FORMAT_RGB8)
	return img


## Every cell of SHEET into one picture.
func _sheet(out: String) -> void:
	var cells := {}
	for where in ["grey", "map"]:
		if where == "map":
			for node in _room:
				node.queue_free()
			await _meadow()
		else:
			await _grey()
		for row: Array in SHEET:
			for cell: Array in row:
				if cell[1] == where:
					cells[cell] = await _shoot(cell[0])
				elif cell[1] == "shape" and where == "grey":
					cells[cell] = _black(await _shoot(cell[0], true, true))
	var gap := 8
	var sheet := Image.create(SHEET[0].size() * (CELL.x + gap) + gap, SHEET.size() * (CELL.y + gap) + gap, false, Image.FORMAT_RGB8)
	sheet.fill(Color("202226"))
	for y in SHEET.size():
		for x in SHEET[y].size():
			sheet.blit_rect(cells[SHEET[y][x]], Rect2i(Vector2i.ZERO, CELL), Vector2i(gap + x * (CELL.x + gap), gap + y * (CELL.y + gap)))
	sheet.save_png(out)
	print("SAY sheet %s" % out)
	var bird := FirePhoenix.call_up(self, HOLD)
	var from := Time.get_ticks_usec()
	for i in 200:
		bird.fly(0.01 * i)
	print("SAY a frame of it costs the script %.3f ms, %d draws" % [(Time.get_ticks_usec() - from) / 200000.0, bird.get_child_count()])


## The bird's shape alone, black on white: whatever is not the grey room.
func _black(img: Image) -> Image:
	var wall := img.get_pixel(2, 2)
	for y in img.get_height():
		for x in img.get_width():
			var p := img.get_pixel(x, y)
			img.set_pixel(x, y, Color.BLACK if absf(p.r - wall.r) + absf(p.g - wall.g) + absf(p.b - wall.b) > 0.06 else Color.WHITE)
	return img
