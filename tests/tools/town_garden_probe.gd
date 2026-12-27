extends Node3D
## What the town's ground, planting and sky cost (TownGround, TownGarden, TownSky) on their own,
## with nothing built: build times, nodes, and the draws and triangles in view of the game's
## camera from many places, at each quality (SHADOWS=1: with the passes the sun's shadow takes).
##   xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/town_garden_probe.tscn

const SPOTS := [Vector3(0, 24, 0), Vector3(0, 60, 0), Vector3(40, 0, 270), Vector3(-50, 0, 90), Vector3(0, -60, 0), Vector3(30, -30, 315), Vector3(-38, 96, 130), Vector3(-88, 46, 60),
	Vector3(-60, 88, 180), Vector3(-34, -92, 20), Vector3(98, -40, 250), Vector3(96, 40, 270), Vector3(0, 114, 0), Vector3(36, 22, 45), Vector3(-30, 20, 300), Vector3(60, 100, 100)]


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	get_window().size = Vector2i(1280, 720)
	var cam := Camera3D.new()
	cam.fov = 58
	cam.far = 260
	add_child(cam)
	for quality in 3:
		GameSettings.quality = quality
		var place := Node3D.new()
		add_child(place)
		TownSky.air(place)
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		var t0 := Time.get_ticks_usec()
		TownGround.build(place, [])
		var t1 := Time.get_ticks_usec()
		var bare: Array = await _measure(cam)
		TownPlan.solids = []
		var clear: Array[Vector3] = []
		var t2 := Time.get_ticks_usec()
		await TownGround.plant(place, rng, clear)
		var t3 := Time.get_ticks_usec()
		var grown: Array = await _measure(cam)
		var t4 := Time.get_ticks_usec()
		TownSky.build(place, TownSky.LOOK)
		var t5 := Time.get_ticks_usec()
		var all: Array = await _measure(cam)
		var kinds := {}
		for node in place.get_node("Garden").get_children():
			if node is MultiMeshInstance3D:
				var kind := String(node.name).get_slice("_", 0)
				var mm := (node as MultiMeshInstance3D).multimesh
				var had: Array = kinds.get(kind, [0, 0, 0])
				var tris: int = (mm.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
				kinds[kind] = [had[0] + 1, had[1] + mm.instance_count, had[2] + mm.instance_count * tris]
		print("QUALITY %d: ground %d ms, planting %d ms, sky %d ms" % [quality, (t1 - t0) / 1000, (t3 - t2) / 1000, (t5 - t4) / 1000])
		print("  cells, plants, triangles: ", kinds)
		print("  planting's triangles by spot: ", range(SPOTS.size()).map(func(i: int) -> int: return grown[i][1] - bare[i][1]))
		var worst := [0, 0, 0, 0]
		for i in SPOTS.size():
			worst[0] = maxi(worst[0], grown[i][0] - bare[i][0])
			worst[1] = maxi(worst[1], grown[i][1] - bare[i][1])
			worst[2] = maxi(worst[2], all[i][0] - grown[i][0])
			worst[3] = maxi(worst[3], all[i][1] - grown[i][1])
		print("  most in view: planting %d draws %d triangles, sky %d draws %d triangles" % worst)
		place.queue_free()
		await get_tree().process_frame
	get_tree().quit()


## [draws, triangles] in view from every spot.
func _measure(cam: Camera3D) -> Array:
	var out := []
	for light in get_tree().get_nodes_in_group("sun"):
		(light as DirectionalLight3D).shadow_enabled = OS.has_environment("SHADOWS") and GameSettings.shadow_distance() > 0.0
	for s: Vector3 in SPOTS:
		var back := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(s.z))
		var at := Vector3(s.x, 0, s.y)
		cam.look_at_from_position(at + back * 8.41 + Vector3(0, 3.29, 0), at + Vector3(0, 1.5, 0))
		for i in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		out.append([RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	return out
