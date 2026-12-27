extends Node3D
## Pictures of the town's quarters built alone (TownBuild), in seconds, for working on them.
##   xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/quarter_shots.tscn -- OUT.png QUARTER[,QUARTER|all] [VIEW ...]
## VIEW: "eye:x,z,yaw" the game's own camera behind a hero standing there (yaw in degrees, 0
## looks north, 90 west); "high:x,z,dist,yaw" from above; "at:ex,ey,ez,tx,ty,tz" free. Several
## views make a sheet, two a row. HOUR=21 in the environment: that hour's light. TRIS=1
## prints each piece's triangles, MEM=1 the graphics memory each step takes. PLANT=1 the
## planting, SKY=1 the sky and the grading, NPCS=1 the villagers, SNOW=0.6 the festival's
## snow line. XMAS=1 the Christmas dressing and its snow, on the first day of the new town
## (27 December, full cover), and what it costs; XMAS=ny the last seconds of the year.
## SMALL=1 half the size, for a flight of many views.


var _held := Vector2.ZERO


## MEM=1: megabytes of buffers and textures since the last call.
func _mem(what: String) -> void:
	if not OS.has_environment("MEM"):
		return
	var now := Vector2(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)) / 1048576.0
	print("MEM %-10s buffers %5.1f MB, textures %5.1f MB" % [what, now.x - _held.x, now.y - _held.y])
	_held = now


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Game.set_process(false)
	GameSettings.load_settings()
	GameSettings.quality = 2
	var size := Vector2i(1280, 720)
	if OS.has_environment("SMALL"):
		size /= 2
	get_window().size = size
	get_window().content_scale_size = size
	TownSky.air(self)
	_mem("start")
	var t := TownBuild.new()
	t.zone = self
	t.root = Node3D.new()
	add_child(t.root)
	t._body = StaticBody3D.new()
	t.root.add_child(t._body)
	var ids: Array = TownBuild.QUARTERS if args[1] == "all" else Array(args[1].split(","))
	for id in ids:
		var t0 := Time.get_ticks_msec()
		var before := t.root.get_child_count()
		await (load(TownBuild.PATH % id) as Script).build(t)
		var tris := 0
		var verts := 0
		for i in range(before, t.root.get_child_count()):
			var node := t.root.get_child(i)
			var n := 0
			var vn := 0
			if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
				n = _tris((node as MeshInstance3D).mesh)
				vn = _verts((node as MeshInstance3D).mesh)
			elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh.mesh != null:
				n = _tris((node as MultiMeshInstance3D).multimesh.mesh) * (node as MultiMeshInstance3D).multimesh.instance_count
			tris += n
			verts += vn
			if OS.has_environment("TRIS"):
				print("  %-28s %7d" % [node.name, n])
		print("QUARTER %s: %d nodes, %d triangles, %d vertices, %d ms" % [id, t.root.get_child_count() - before, tris, verts, Time.get_ticks_msec() - t0])
		if (load(TownBuild.PATH % id) as Script).get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "life"):
			await (load(TownBuild.PATH % id) as Script).life(t)
		_mem(id)
	t._glow()
	var ground_from := Time.get_ticks_msec()
	TownGround.build(self, t.green)
	print("GROUND %d ms" % (Time.get_ticks_msec() - ground_from))
	TownPlan.survey(t.solids)
	_mem("ground")
	if OS.has_environment("PLANT"):
		await _plant(t)
		_mem("plant")
	if OS.has_environment("HOUR"):
		DayNight.fixed_hour = float(OS.get_environment("HOUR"))
	if OS.has_environment("XMAS"):
		var now := float(Christmas.NEW_YEAR) - (30.0 if OS.get_environment("XMAS") == "ny" else 5.0 * 86400.0 - 36000.0)
		Christmas.test_time = now
		var from := Time.get_ticks_msec()
		var town := ChristmasTown.build(self)
		print("XMAS %d ms, %d bulbs, %d drifts" % [Time.get_ticks_msec() - from, town.bulb_count, town.drift_count])
		_cost(town)
		_mem("xmas")
	if OS.has_environment("SKY"):
		var sky_from := Time.get_ticks_msec()
		TownSky.build(self, TownSky.LOOK)
		print("SKY %d ms" % (Time.get_ticks_msec() - sky_from))
		for node in ["SkyDressing/FarLand", "SkyDressing/Veil"]:
			print("  %s: %d triangles" % [node, _tris((get_node(node) as MeshInstance3D).mesh)])
		# Graded as the zone is, so HOUR shows too.
		SkyArt.dress(self, &"town", &"village", TownPlan.RADIUS)
		DayNight.attach(self, get_children().filter(func(n: Node) -> bool: return n is WorldEnvironment)[0], TownPlan.RADIUS, 1.0)
	if OS.has_environment("SNOW"):
		RenderingServer.global_shader_parameter_set("snow_line", float(OS.get_environment("SNOW")))
	_mem("sky")
	if OS.has_environment("NPCS"):
		_people()
		_mem("villagers")
	var hero := HeroVisual.new()
	add_child(hero)
	hero.setup(&"mage", "", true, {}, {"gender": 1, "body": 0, "style": 0})
	var cam := Camera3D.new()
	cam.fov = 58
	cam.far = 500
	add_child(cam)
	var views: Array = Array(args.slice(2))
	if views.is_empty():
		views = ["high:0,0,60,0"]
	var shots: Array[Image] = []
	for view: String in views:
		var kind := view.get_slice(":", 0)
		var n := Array(view.get_slice(":", 1).split(",")).map(func(s: String) -> float: return float(s))
		match kind:
			"eye":
				var back := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(n[2]))
				var at := Vector3(n[0], 0, n[1])
				hero.position = at
				hero.rotation.y = deg_to_rad(n[2]) + PI
				cam.look_at_from_position(at + back * 8.41 + Vector3(0, 3.29, 0), at + Vector3(0, 1.5, 0))
			"high":
				var back := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(n[3] if n.size() > 3 else 0.0))
				var at := Vector3(n[0], 0, n[1])
				cam.look_at_from_position(at + back * float(n[2]) * 0.8 + Vector3(0, float(n[2]) * 0.6, 0), at + Vector3(0, 2, 0))
			_:
				cam.look_at_from_position(Vector3(n[0], n[1], n[2]), Vector3(n[3], n[4], n[5]))
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
	var cols := 1 if shots.size() == 1 else 2
	var sheet := Image.create(size.x * cols, size.y * int(ceil(shots.size() / float(cols))), false, Image.FORMAT_RGB8)
	for i in shots.size():
		shots[i].convert(Image.FORMAT_RGB8)
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, size), Vector2i(i % cols, i / cols) * size)
	sheet.save_png(args[0])
	print("SHEET ", args[0])
	get_tree().quit()


## PLANT=1: what grows between the quarters too, on the places the zone keeps clear
## (Zone._build_town).
func _plant(t: TownBuild) -> void:
	var clear := t.clear.duplicate()
	for stall in TownPlan.STALLS:
		clear.append(Vector3(stall.x, stall.z, 1.6))
	clear.append(Vector3(TownPlan.PET_PEN.x, TownPlan.PET_PEN.z, 9.5))
	clear.append(Vector3(TownPlan.HALL_DOOR.x, TownPlan.HALL_DOOR.z, 3.0))
	if OS.has_environment("XMAS"):
		clear.append_array(ChristmasTown.clear_spots())
	var from := Time.get_ticks_msec()
	await TownGround.plant(self, t.rng, clear)
	print("PLANT %d ms" % (Time.get_ticks_msec() - from))


## The villagers and the guild halls' door, as the zone stands them.
func _people() -> void:
	var zone := Zone.new()
	for v in zone._villagers():
		var npc := Npc.new()
		npc.position = v[4]
		add_child(npc)
		npc.setup(v[0], v[1], v[2], v[3], v[5], Npc.LOOKS.get(v[0], {}))
		npc.face(v[6])
	zone.free()
	var door := HallDoor.new()
	door.position = TownPlan.HALL_DOOR
	door.rotation.y = -PI * 0.75
	add_child(door)
	var board := NoticeBoard.new()
	board.position = TownPlan.NOTICE
	board.rotation.y = atan2(TownPlan.START.x - TownPlan.NOTICE.x, TownPlan.START.z - TownPlan.NOTICE.z)
	add_child(board)
	board.setup("daily", "กระดานเควสต์รายวัน", &"mage", "งานประจำวัน")
	var stone := WarpStone.new()
	stone.position = TownPlan.WARP
	add_child(stone)
	stone.setup("warp", "เสาวาร์ป", &"mage", "จุดวาร์ปข้ามแมพ / กลับเมือง")
	door.setup("hall_door", "ประตูโถงกิลด์", &"warrior", "เฉพาะสมาชิกกิลด์")


## What `node` costs: draws, triangles drawn, vertices kept.
func _cost(node: Node) -> void:
	var sum := [0, 0, 0]
	var seen := {}
	for n in node.find_children("*", "GeometryInstance3D", true, false):
		var mesh: Mesh = null
		var times := 1
		if n is MultiMeshInstance3D:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
			times = (n as MultiMeshInstance3D).multimesh.instance_count
		elif n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
		if mesh == null:
			continue
		sum[0] += mesh.get_surface_count()
		sum[1] += _tris(mesh) * times
		if not seen.has(mesh):
			sum[2] += _verts(mesh)
		seen[mesh] = true
		if OS.has_environment("TRIS"):
			print("  %-20s %7d tris x%d %7d verts" % [n.name, _tris(mesh) * times, times, _verts(mesh)])
	print("XMAS COST %d draws, %d triangles, %d vertices" % sum)


func _tris(mesh: Mesh) -> int:
	var n := 0
	for i in mesh.get_surface_count():
		n += (mesh as ArrayMesh).surface_get_array_index_len(i) / 3 if mesh is ArrayMesh else 0
	return n


func _verts(mesh: Mesh) -> int:
	var n := 0
	for i in mesh.get_surface_count():
		n += (mesh as ArrayMesh).surface_get_array_len(i) if mesh is ArrayMesh else 0
	return n
