extends Node3D
## เหมันต์ปะทะอัคคี's mountain of ice and falling star alone (combat/chatur_ult/_ice_fire.gd),
## close up, at chosen moments, and what they are made of.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path . \
##     res://tests/tools/ice_fire_look.tscn -- OUT_DIR SHOTS [lean]
##   SHOTS "clock:x:y:z:tx:ty:tz:fov" separated by commas: the camera at the first point
##   looking at the second ("star" for the second: at the fireball). The mage stands at 0.
const IceFire := preload("res://combat/chatur_ult/_ice_fire.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	GameSettings.load_settings()
	GameSettings.quality = 2
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	Scenery.environment(self, Color("6db4ec"), Color("bfe6ff"), Color("ffffff"), Color("fff2d8"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("5f9a48"))
	add_child(ground)
	var began := Time.get_ticks_usec()
	IceFire.warm()
	print("SAY made in %.0f ms" % ((Time.get_ticks_usec() - began) / 1000.0))
	for kind: String in IceFire._meshes:
		var arrays: Array = (IceFire._meshes[kind] as Mesh).surface_get_arrays(0)
		var index: Variant = arrays[Mesh.ARRAY_INDEX]
		print("SAY mesh %s: %d triangles" % [kind, (index.size() if index != null and index.size() > 0 else arrays[Mesh.ARRAY_VERTEX].size()) / 3])
	var spots: Array = []
	for i in 7:
		var a := TAU * i / 6.0
		var r := 0.0 if i == 6 else 2.6
		var at := Vector3(cos(a) * r * 1.2, 0, -4.8 + sin(a) * r)
		var foe := CelestialDragonVisual.make(self, MonsterData.get_monster(&"forest_orc"))
		foe.position = at
		spots.append([at, 1.9, 0.6])
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	cam.position = Vector3(5.6, 5.0, 7.8)
	cam.look_at(Vector3(-0.4, 3.1, -5.2))
	cam.fov = 56
	var scene := IceFire.raise(self, Vector3.ZERO, Vector3(0.2, 0, 1), spots, args.size() < 3)
	scene.set_process(false)
	for size in 2:
		scene.spring(size, spots)
	scene.close_over(spots)
	print("SAY counts %s" % scene.counts)
	var i := 0
	for shot in args[1].split(","):
		var b := shot.split(":")
		if b.size() > 8:
			for k in scene.get_child_count():
				scene.get_child(k).visible = str(k) in b[8].split("+") or b[8] == "all"
		scene.step(float(b[0]))
		cam.position = Vector3(float(b[1]), float(b[2]), float(b[3]))
		cam.look_at(Vector3(float(b[4]), float(b[5]), float(b[6])) if b[4] != "star" else scene._star.global_position)
		cam.fov = float(b[7] if b[4] != "star" else b[5])
		for k in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/look_%02d_%s.png" % [args[0], i, b[0]])
		i += 1
	get_tree().quit()

