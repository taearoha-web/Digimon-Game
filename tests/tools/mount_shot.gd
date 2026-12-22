extends Node3D
## Screenshots of the mounts with a rider (MountVisual), for art review.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/mount_shot.tscn -- <out_dir> [ids,comma] [rider class, "-" for none] [views,comma]
## Writes mount_<id>_<view>.png and prints each mount's meshes and triangles.

## name: [camera, look at, field of view, running]
const VIEWS := {
	"side": [Vector3(6.2, 2.0, 0.3), Vector3(0, 1.45, 0.0), 34.0, true],
	"front": [Vector3(2.9, 2.2, 5.4), Vector3(0, 1.45, 0.15), 34.0, false],
	"face": [Vector3(1.3, 2.0, 4.6), Vector3(0, 1.65, 0.8), 22.0, false],
	"back": [Vector3(-2.6, 2.9, -5.6), Vector3(0, 1.3, -0.3), 36.0, true],
	"game": [Vector3(0.0, 7.6, -8.2), Vector3(0, 1.2, 0.6), 36.0, true],
}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if args.size() > 0 else "user://shots"
	var ids := (args[1] if args.size() > 1 else ",".join(MountData.ALL)).split(",")
	var rider_class := args[2] if args.size() > 2 else "-"
	var views := (args[3] if args.size() > 3 else ",".join(VIEWS.keys())).split(",")
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(900, 780)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("9cc9ec")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.52, 0.58)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.8
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("7fb35a"), {})
	add_child(ground)
	var cam := Camera3D.new()
	add_child(cam)
	Game.new_profile(&"warrior", "ทดสอบ")
	for id in ids:
		for n in get_children():
			if n is MountVisual or n is HeroVisual:
				n.queue_free()
		await get_tree().process_frame
		var t0 := Time.get_ticks_usec()
		var mount := MountVisual.new()
		add_child(mount)
		mount.build(String(id))
		var took := (Time.get_ticks_usec() - t0) / 1000.0
		var rider: HeroVisual = null
		if rider_class != "-":
			rider = HeroVisual.new()
			add_child(rider)
			rider.setup(StringName(rider_class), "", true, {}, FaceKit.default_look())
		var tris := 0
		for node in mount.find_children("*", "MeshInstance3D", true, false):
			var mesh := (node as MeshInstance3D).mesh
			if mesh != null:
				for k in mesh.get_surface_count():
					var arrays := mesh.surface_get_arrays(k)
					var idx: Variant = arrays[Mesh.ARRAY_INDEX]
					tris += ((idx as PackedInt32Array).size() if idx != null else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
		print("SHOT built %s: %d meshes, %d triangles, %.0f ms, seat %.2f m" % [id, mount.drawn_parts(), tris, took, mount.seat_height()])
		for view in views:
			var v: Array = VIEWS[view]
			mount.set_motion(v[3])
			var until := Time.get_ticks_msec() + 650
			while Time.get_ticks_msec() < until:
				if rider != null:
					MountVisual.carry(mount, rider, 0.0, 5.0 if v[3] else 0.0, 6.0, Hero.RIDE_UPPER)
				await get_tree().process_frame
			cam.fov = v[2]
			var k := 1.45 if String(id) == "sky_dragon" and view in ["side", "back"] else 1.0
			cam.position = v[0] * k
			cam.look_at(v[1])
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/mount_%s_%s.png" % [out_dir, id, view])
	get_tree().quit()
