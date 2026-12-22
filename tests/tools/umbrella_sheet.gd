extends Node3D
## Contact sheets of the magic umbrella (GearedUmbrella).
##   xvfb-run -a godot --rendering-driver opengl3 --path . res://tests/tools/umbrella_sheet.tscn -- OUT.png looks [KEY ...]
##   ... -- OUT.png held [GENDER] [BODY]          every look in a hero's hand: carried, open
##   ... -- OUT.png poses [GENDER] [BODY] [LOOK] [YAW]   one look through the class's clips
## GENDER 2 is the KayKit body.
const KEYS := ["umbrella_0", "umbrella_1", "umbrella_2", "umbrella_3", "umbrella_4", "umbrella_5", "umbrella_6", "umbrella_7", "umbrella_8", "umbrella_9",
	"star_umbrella_50", "star_umbrella_100", "star_umbrella_150", "star_umbrella_200", "set_umbrella_parasol", "divine_umbrella_parasol_200",
	"sky_umbrella_parasol", "dragon_umbrella_parasol", "heaven_umbrella_parasol", "chatur_umbrella_parasol"]
const NAMES := ["ขั้น 0 ฝึกหัด", "ขั้น 1 ผ้าไหม", "ขั้น 2 มิธริล", "ขั้น 3 ราชวงศ์", "ขั้น 4 มังกรเพลิง", "ขั้น 5 น้ำแข็ง", "ขั้น 6 เงามืด", "ขั้น 7 ศักดิ์สิทธิ์", "ขั้น 8 สายฟ้า", "ขั้น 9 เทพบุปผา",
	"★50 พฤกษาอรุณ", "★100 ผลึกคราม", "★150 ราชันนภา", "★200 สุริยคราส", "เซ็ต ★250 บุปผาพิรุณ", "เทพ บุปผาเทวี", "นภา ★350 สายรุ้งเมฆา", "มังกร บุปผาฝน", "เทวาลัย ★500 ฉัตรสวรรค์", "จตุรเทพ มณีเมขลา"]
const POSES := [["Idle", 0.3, 0.0], ["Walking_A", 0.25, 0.0], ["Running_A", 0.75, 0.0], ["Fly_Hover", 0.4, 0.0], ["Spellcast_Shoot", 0.2, 0.0], ["Spellcast_Shoot", 0.4, 0.6],
	["1H_Melee_Attack_Stab", 0.38, 0.6], ["Spellcast_Raise", 0.5, 1.0], ["Spellcast_Long", 0.6, 1.0], ["2H_Melee_Attack_Spin", 0.3, 1.0], ["2H_Melee_Attack_Spin", 0.55, 1.0], ["Spellcasting", 0.4, 1.0],
	["Cheer", 0.2, 1.0], ["Cheer", 0.42, 1.0], ["Cheer", 0.82, 1.0], ["Blocking", 0.5, 1.0]]

var cam: Camera3D
var cell := Vector2i(330, 330)
var sheet: Image


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("a9c8dc")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.95, 0.97, 1.0)
	e.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-42, 24, 0)
	l.light_energy = 0.95
	add_child(l)
	cam = Camera3D.new()
	add_child(cam)
	var args := OS.get_cmdline_user_args()
	var mode := args[1] if args.size() > 1 else "looks"
	if mode == "looks":
		await _looks(args.slice(2))
	elif mode == "held":
		await _held(int(args[2]) if args.size() > 2 else 1, int(args[3]) if args.size() > 3 else 0)
	else:
		await _poses(int(args[2]) if args.size() > 2 else 1, int(args[3]) if args.size() > 3 else 0, args[4] if args.size() > 4 else "umbrella_1", float(args[5]) if args.size() > 5 else 30.0)
	if args[0].ends_with(".jpg"):
		sheet.convert(Image.FORMAT_RGB8)
		sheet.save_jpg(args[0], 0.9)
	else:
		sheet.save_png(args[0])
	get_tree().quit()


func _begin(cols: int, rows: int) -> void:
	get_viewport().size = cell
	sheet = Image.create(cell.x * cols, cell.y * rows, false, Image.FORMAT_RGBA8)


func _shoot(col: int, row: int, text := "") -> void:
	var tag: Label
	if text != "":
		tag = Label.new()
		tag.text = text
		tag.add_theme_font_override("font", load("res://assets/fonts/Mitr-Medium.ttf"))
		tag.add_theme_font_size_override("font_size", 20)
		tag.add_theme_color_override("font_color", Color("16324a"))
		tag.position = Vector2(8, 4)
		add_child(tag)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(col * cell.x, row * cell.y))
	if tag != null:
		tag.queue_free()


## Furled, open from the side, open from above: two looks a row.
func _looks(only: Array) -> void:
	var keys: Array = KEYS if only.is_empty() else only
	if keys.size() < 7:
		cell = Vector2i(500, 560)
	_begin(6, ceili(keys.size() / 2.0))
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3(0, 0.82, 6)
	cam.size = 2.75
	for i in keys.size():
		for view in 3:
			var item := WeaponKit.build(keys[i])
			add_child(item)
			UmbrellaPose.set_open(item, 0.0 if view == 0 else 1.0, 0.0)
			item.rotation_degrees = [Vector3(0, 20, -8), Vector3(-6, 20, -8), Vector3(66, 0, -14)][view]
			if view == 2:
				item.position = Vector3(0, 0.5, 0)
			if view == 0:
				var n := 0
				for mi in item.find_children("*", "MeshInstance3D", true, false):
					for s in (mi as MeshInstance3D).mesh.get_surface_count():
						n += (mi as MeshInstance3D).mesh.surface_get_array_index_len(s) / 3
				print("%s: %d triangles" % [keys[i], n])
			await _shoot((i % 2) * 3 + view, i / 2, NAMES[KEYS.find(keys[i])] if view == 0 else "")
			item.free()


func _hero(gender: int, body: int, look_id: String) -> HeroVisual:
	var h := HeroVisual.new()
	add_child(h)
	var look := {}
	if gender < 2:
		look = FaceKit.default_look()
		look["gender"] = gender
		look["body"] = body
	h.setup(&"parasol", "", true, {}, look)
	for held in h._hold_nodes:
		held.free()
	h._hold_nodes.clear()
	h._hold(look_id, "handslot.r")
	return h


func _pose(h: HeroVisual, clip: String, at: float, open: float) -> void:
	if h.anim.has_animation(clip):
		h.anim.play(clip, 0.0)
		h.anim.seek(h.anim.get_animation(clip).length * at, true)
		h.anim.pause()
	UmbrellaPose.set_open(h, open, 0.0)


func _held(gender: int, body: int) -> void:
	_begin(8, 5)
	cam.fov = 34
	cam.position = Vector3(0, 1.75, 6.6)
	cam.rotation_degrees = Vector3(-4, 0, 0)
	for i in KEYS.size():
		var h := _hero(gender, body, KEYS[i])
		h.rotation_degrees.y = 25.0
		_pose(h, "Idle", 0.3, 0.0)
		await _shoot((i % 4) * 2, i / 4, NAMES[i])
		_pose(h, "2H_Melee_Attack_Spin", 0.55, 1.0)
		await _shoot((i % 4) * 2 + 1, i / 4)
		h.free()


func _poses(gender: int, body: int, look_id: String, yaw: float) -> void:
	_begin(4, 4)
	cam.fov = 34
	cam.position = Vector3(0, 1.75, 6.6)
	cam.rotation_degrees = Vector3(-4, 0, 0)
	for i in POSES.size():
		var h := _hero(gender, body, look_id)
		h.rotation_degrees.y = yaw
		_pose(h, POSES[i][0], POSES[i][1], POSES[i][2])
		await _shoot(i % 4, i / 4, "%s %.2f" % [POSES[i][0], POSES[i][1]])
		h.free()
