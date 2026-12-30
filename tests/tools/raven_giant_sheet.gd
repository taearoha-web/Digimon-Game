extends Node3D
## The giant raven of chatur_lord_yama (combat/chatur_ult/_giant_raven.gd) from the front, the
## side, the back, above, with its rider from the game's own camera, and its shadow: one sheet.
##   godot --rendering-driver opengl3 --path . res://tests/tools/raven_giant_sheet.tscn -- OUT.png
const Giant := preload("res://combat/chatur_ult/_giant_raven.gd")
const SHOT := Vector2i(960, 620)
var camera: Camera3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Game.set_process(false)
	GameSettings.load_settings()
	GameSettings.quality = 2
	get_window().size = SHOT
	get_window().content_scale_size = SHOT
	Scenery.environment(self, Color("789bba"), Color("adc2c6"), Color("d9e5f0"), Color("ffe4bf"))
	var paths: Array[PackedVector2Array] = []
	Scenery.ground(self, 60.0, Color("607f61"), Color("779265"), 912, Color("a59f7e"), paths, 2.5, [Vector3.ZERO], &"meadow")
	camera = Camera3D.new()
	add_child(camera)
	var look := DarkRaven.palette(DarkRaven.look_for(ChaturGear.item("darklord", "weapon")))
	print("SAY look %d triangles %d" % [DarkRaven.look_for(ChaturGear.item("darklord", "weapon")), Giant.triangles()])
	var bird: Node3D = Giant.make(look, 1.0)
	add_child(bird)
	var rider := HeroVisual.new()
	add_child(rider)
	var equip := {}
	for slot in ["weapon", "armor", "helm", "boots", "wings"]:
		equip[slot] = ChaturGear.item("darklord", slot)
	rider.setup(&"darklord", "", true, equip, FaceKit.default_look())
	rider.set_seated(true)
	for worn in rider.find_children("Wings_*", "", true, false):
		(worn as Node3D).visible = false
	await get_tree().create_timer(0.6).timeout
	var images: Array[Image] = []
	# [height, yaw, pitch, bank, beat phase, wants, camera from, camera at, fov, rider]
	var shots := [
		[3.2, 0.5, -0.7, 0.0, 0.5, {"amp": 0.55, "rake": 0.3, "jaw": 0.8, "fan": 0.8}, Vector3(1.2, 3.6, 5.5), Vector3(0.4, 4.0, 0.6), 34.0, false],
		[3.2, PI / 2, 0.0, 0.0, 0.6, {"amp": 0.5, "rake": 0.0, "fan": 0.5}, Vector3(3.6, 3.9, 4.0), Vector3(2.0, 3.8, 0), 34.0, false],
		[3.2, 0.0, -0.1, 0.0, 0.5, {"amp": 0.55, "rake": 0.9, "jaw": 0.8, "fan": 0.8, "head": Vector2(0, -0.2)}, Vector3(2.6, 3.6, 9.5), Vector3(0, 3.2, 0.4), 46.0, false],
		[3.2, PI / 2, 0.0, 0.0, 2.2, {"amp": 0.5, "rake": 0.0, "fan": 0.5}, Vector3(0.6, 4.4, 9.5), Vector3(0, 3.0, 0), 42.0, true],
		[3.0, PI, 0.0, 0.0, 0.2, {"amp": 0.35, "fan": 0.9}, Vector3(1.5, 7.0, 8.0), Vector3(0, 3.0, 0), 50.0, true],
		[3.0, 0.7, 0.0, 0.35, 0.0, {"amp": 0.3, "rake": 1.0, "jaw": 0.6, "fan": 0.8}, Vector3(0, 0.9 + 22.0 * sin(deg_to_rad(47.0)), 22.0 * cos(deg_to_rad(47.0))), Vector3(0, 0.9, 0), 40.0, true],
		[3.6, 0.5, -0.9, 0.0, 0.0, {"amp": 0.05, "spread": 0.0, "fan": 0.0}, Vector3(1.5, 4.2, 9.0), Vector3(0, 3.0, 0), 44.0, false],
		[2.6, 2.4, 0.0, -0.4, 0.4, {"amp": 0.6, "fan": 0.9, "jaw": 0.7}, Vector3(3.0, 3.2, 5.2), Vector3(-0.4, 2.8, 0), 60.0, true],
	]
	for shot in shots:
		bird.global_transform = Transform3D(Basis.from_euler(Vector3(shot[2], shot[1], shot[3])), Vector3(0, shot[0], 0))
		for key in (shot[5] as Dictionary):
			bird.want[key] = shot[5][key]
		bird.want.rate = 0.0
		bird.beat = shot[4]
		for i in 60:
			bird.pose(1.0 / 30.0, -bird.global_basis.z * 6.0)
		rider.visible = shot[9]
		rider.global_transform = bird.seat()
		camera.fov = shot[8]
		camera.position = shot[6]
		camera.look_at(shot[7])
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		images.append(get_viewport().get_texture().get_image())
		bird.want = {"amp": 0.6, "spread": 1.0, "rake": 0.0, "jaw": 0.0, "fan": 0.4, "tail": 0.0, "head": Vector2.ZERO, "dihedral": 0.12, "rate": 7.0}
	var sheet := Image.create(SHOT.x * 2, SHOT.y * ((images.size() + 1) / 2), false, Image.FORMAT_RGB8)
	for i in images.size():
		images[i].convert(Image.FORMAT_RGB8)
		sheet.blit_rect(images[i], Rect2i(Vector2i.ZERO, SHOT), Vector2i((i % 2) * SHOT.x, (i / 2) * SHOT.y))
	sheet.save_png(args[0])
	print("SAY done")
	get_tree().quit()
