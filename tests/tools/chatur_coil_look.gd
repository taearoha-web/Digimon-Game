extends Node3D
## The guardian dragon of มังกรขดพิทักษ์ alone (combat/chatur_ult/_coil_dragon.gd), close up, on
## a bare meadow, in poses of _coil_path.gd.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path . \
##     res://tests/tools/chatur_coil_look.tscn -- OUT_DIR SHOTS [LEAN]
##   SHOTS "name;pose;clock;camera x:y:z;at x:y:z;fov" separated by "|"; the pose "wall" (its
##   first five seconds), "guard" (the later ones), "arrive" or "leave" at that clock; "head"
##   for the second point: its head; "field" for the camera: the game's own.
const Dragon := preload("res://combat/chatur_ult/_coil_dragon.gd")
const Path := preload("res://combat/chatur_ult/_coil_path.gd")


static func point(text: String) -> Vector3:
	var b := text.split(":")
	return Vector3(float(b[0]), float(b[1]), float(b[2]))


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
	ground.material_override = MeshKit.toon(Color("6aa84f"))
	add_child(ground)
	var rich := args.size() < 3
	var began := Time.get_ticks_usec()
	var mesh: ArrayMesh = Dragon.dragon_mesh(rich)
	print("SAY sculpted in %.0f ms" % ((Time.get_ticks_usec() - began) / 1000.0))
	for part in [["rich", Dragon.dragon_mesh(true)], ["lean", Dragon.dragon_mesh(false)], ["shadow", Dragon.shadow_mesh()]]:
		var arrays: Array = (part[1] as ArrayMesh).surface_get_arrays(0)
		print("SAY %s: %d triangles, %d vertices" % [part[0], arrays[Mesh.ARRAY_INDEX].size() / 3, arrays[Mesh.ARRAY_VERTEX].size()])
	for i in 4:
		var body := MeshInstance3D.new()
		var pill := CapsuleMesh.new()
		pill.radius = 0.4
		pill.height = 1.7
		body.mesh = pill
		body.material_override = MeshKit.toon(Color("e8b070"))
		body.position = Vector3(sin(i * 1.7) * (0.0 if i == 0 else 2.2), 0.85, cos(i * 1.7) * (0.0 if i == 0 else 2.0))
		add_child(body)
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	var dragon: Node3D = Dragon.call_up(self, rich)
	var path := Path.new()
	began = Time.get_ticks_usec()
	for i in 200:
		path.coil(-2.0, 0.7)
		path.neck(-2.0, Path.round_at(-1.4, 5.6, 4.3 + 0.001 * i), Vector3(1, 0, 0.2).normalized())
		dragon.pose(path.spine, path.ups)
	print("SAY the spine bent and sent in %.2f ms" % ((Time.get_ticks_usec() - began) / 200000.0))
	for shot in args[1].split("|"):
		var b := shot.split(";")
		var clock := float(b[2])
		var head := deg_to_rad(-115.0)
		var at := Path.round_at(head + 0.62, 5.6, 4.3)
		var gaze := (Path.round_at(head + 1.25, 1.0, 0.12)).normalized()
		var wall := Vector4(0.16, 100.0, 0.55, 1.0)
		var slim := 1.0
		var body := 1.0
		var near_body := 0.8
		var jaw := 0.1
		var gone := 0.0
		match b[1]:
			"arrive":
				path.plan_arrival(Vector3(0.0, 0.4, 1.0), head)
				path.arrive(clock, head, at, gaze)
				wall.y = clock * 40.0 - 40.0
			"wall":
				path.coil(head, 1.0)
				path.neck(head, at, gaze)
			"guard":
				slim = 0.66
				body = 0.82
				near_body = 0.5
				path.coil(head, slim)
				path.neck(head, at * 0.92, gaze)
				wall = Vector4(0.16, -10.0, 0.55, 0.0)
			"leave":
				path.coil(head, 0.9, 0.82, 0.3)
				path.neck(head, Path.round_at(head + 0.4, 3.8, 8.0), gaze)
				path.plan_leaving(head, Vector3(3.0, 0.0, 1.5), Vector3(0, 0, 1))
				if clock >= 0.45:
					path.leave(clock)
				jaw = 0.8
				gone = clampf((clock - 1.8) / 0.9, 0.0, 1.0)
		dragon.pose(path.spine, path.ups)
		dragon.look(slim, 2.0 + clock, jaw, gone, wall, body, near_body)
		var skull: Vector3 = path.spine[2]
		if b[3] == "field":
			cam.rotation = Vector3(deg_to_rad(-47.0), 0, 0)
			cam.position = Vector3(0, 0.9, 0) + cam.basis.z * 22.0
			cam.fov = 40.0
		else:
			cam.position = point(b[3]) + (skull if b[4] == "head" else Vector3.ZERO)
			cam.look_at(skull if b[4] == "head" else point(b[4]))
			cam.fov = float(b[5])
		for k in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [args[0], b[0]])
	get_tree().quit()
