extends Node3D
## The nine-tailed fox's effects (FoxFx) frame by frame, on the shrine's night floor and on a
## bright meadow, from behind a hero and from above: one sheet per move and floor.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/fox_fx_shots.tscn -- OUT_DIR [claw,tails,rain,beam,spirits,moon,emerge,roar,roar3,fall,seal|all] [night|day|both] [q0|q1|q2] [hero|near|above|side|both] [big] [at=0.3,0.9,+0.05,...]
## Times: 0.3 is a share of the warning, +0.2 seconds after the first blow (after the call for
## emerge, roar, fall and seal). "big" also saves every frame at full size.
## "check" as the move: draws each warning alone from straight above and compares its pixels
## with FoxMoves.hits.
## Views: hero is the shrine's own camera behind a hero (FoxShrineData.zone().camera), near the
## other maps' closer one.
## The clock is stepped by hand, so a frame shows exactly the time asked for.
const TILE := Vector2i(560, 315)
const MOVES := ["claw", "tails", "rain", "beam", "spirits", "moon"]
const ALL := ["claw", "tails", "rain", "beam", "spirits", "moon", "emerge", "roar", "roar3", "fall", "seal"]
const FOX_AT := Vector3(0, 0, -12)
const DT := 1.0 / 30.0
var cam: Camera3D
var stage: Node3D
var fox: Stand
var hero_at := Vector3(2.5, 0, 6)


## A plain stand-in for the fox: the right size, with its parts in the right places.
class Body:
	extends Node3D

	func part_at(part: String) -> Vector3:
		var p := Vector3(0, 8, 0)
		if part.begins_with("tail"):
			var a := (float(part.trim_prefix("tail").to_int()) - 4.0) * 0.27
			p = Vector3(sin(a) * 13.0, 7.0 + cos(a) * 11.0, -5.0)
		else:
			p = {"mouth": Vector3(0, 9.2, 5.6), "head": Vector3(0, 11.4, 3.2), "chest": Vector3(0, 6.4, 1.6), "paw_l": Vector3(2.0, 1.0, 4.4), "paw_r": Vector3(-2.4, 4.6, 5.6)}.get(part, p)
		return global_transform * p


class Stand:
	extends Node3D
	var visual: Body

	func is_dead() -> bool:
		return false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameSettings.load_settings()
	GameSettings.quality = 2
	var kinds: Array = ALL
	var floors := ["night", "day"]
	var views := ["hero", "above"]
	var times: Array = []
	var big := false
	for i in range(1, args.size()):
		var a := String(args[i])
		if a in ["night", "day"]: floors = [a]
		elif a == "both": pass
		elif a in ["hero", "near", "above", "side"]: views = [a]
		elif a in ["q0", "q1", "q2"]: GameSettings.quality = int(a.substr(1))
		elif a == "big": big = true
		elif a.begins_with("at="): times = Array(a.substr(3).split(","))
		elif a != "all": kinds = Array(a.split(","))
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	cam = Camera3D.new()
	cam.far = 400.0
	add_child(cam)
	cam.make_current()
	if kinds == ["check"]:
		await _check(out)
		get_tree().quit()
		return
	for floor_ in floors:
		_build(floor_)
		await get_tree().process_frame
		for kind in kinds:
			await _sheet(out, floor_, kind, views, times, big)
	get_tree().quit()


func _build(floor_: String, bare := false) -> void:
	if stage != null:
		stage.free()
	stage = Node3D.new()
	add_child(stage)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	ground.mesh = plane
	if bare:
		ground.material_override = StandardMaterial3D.new()
		(ground.material_override as StandardMaterial3D).albedo_color = Color.BLACK
		(ground.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		stage.add_child(ground)
		return
	if floor_ == "night":
		var z := FoxShrineData.zone()
		Scenery.environment(stage, z.sky, z.fog, z.ambient, z.sun, {"palette": z.sky_palette, "sun_size": 0.0, "theme": &"fox_shrine"})
		ground.material_override = _tiles(z.ground, 0.10)
	else:
		Scenery.environment(stage, Color("6fb4e8"), Color("cfe6f0"), Color("d3e5f0"), Color("ffedda"))
		ground.material_override = _tiles(Color("7fae62"), 0.05)
	stage.add_child(ground)
	fox = Stand.new()
	fox.visual = Body.new()
	fox.add_child(fox.visual)
	stage.add_child(fox)
	fox.position = FOX_AT
	var fur := MeshKit.toon(Color("f4ead8"))
	for part in [[Vector3(0, 5.6, -1.5), Vector3(3.6, 3.8, 5.0)], [Vector3(0, 10.4, 3.0), Vector3(3.2, 2.9, 3.4)], [Vector3(-1.7, 14.0, 2.4), Vector3(0.8, 1.9, 0.6)], [Vector3(1.7, 14.0, 2.4), Vector3(0.8, 1.9, 0.6)], [Vector3(2, 2.2, 3.0), Vector3(1.0, 2.4, 1.1)], [Vector3(-2, 2.2, 3.0), Vector3(1.0, 2.4, 1.1)]]:
		var m := _ball(fur)
		m.position = part[0]
		m.scale = part[1]
	for i in 9:
		var tip := fox.visual.to_local(fox.visual.part_at("tail%d" % i))
		var from := Vector3(0, 4.5, -4.5)
		var m := _ball(fur)
		m.position = from.lerp(tip, 0.55)
		m.quaternion = Quaternion(Vector3.UP, (tip - from).normalized())
		m.scale = Vector3(1.3, from.distance_to(tip) * 0.52, 1.3)
	# People of the right size: the hero in white, a crowd round it.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 13:
		var p := hero_at if i == 0 else Vector3(rng.randf_range(-14, 14), 0, rng.randf_range(-6, 24))
		var m := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.36
		cap.height = 1.6
		m.mesh = cap
		m.material_override = MeshKit.toon(Color.WHITE if i == 0 else Color.from_hsv(rng.randf(), 0.5, 0.9))
		m.position = p + Vector3.UP * 0.8
		stage.add_child(m)


func _ball(mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	m.mesh = s
	m.material_override = mat
	fox.visual.add_child(m)
	return m


## Flagstones, so the floor has a scale.
func _tiles(c: Color, amount: float) -> StandardMaterial3D:
	var img := Image.create(128, 128, true, Image.FORMAT_RGB8)
	for y in 128:
		for x in 128:
			var line := x % 64 < 2 or (y + (32 if x < 64 else 0)) % 64 < 2
			img.set_pixel(x, y, c.darkened(amount * 2.2) if line else c.lightened(amount * float((x / 64 + y / 64) % 2)))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.uv1_scale = Vector3(80, 80, 1)
	m.roughness = 1.0
	return m


func _look(view: String, kind: String) -> void:
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 58.0
	match view:
		"hero", "near":
			var at := hero_at
			var own: Dictionary = FoxShrineData.zone().get("camera", {}) if view == "hero" else {"pitch_degrees": -15.0, "distance": 9.0, "base_fov": 58.0, "height_offset": 1.3}
			var pitch := deg_to_rad(float(own.get("pitch_degrees", -16.0)))
			var pivot := at + Vector3.UP * float(own.get("height_offset", 3.4))
			var to := (FOX_AT - at) * Vector3(1, 0, 1)
			var yaw := atan2(-to.x, -to.z) + 0.10
			cam.fov = float(own.get("base_fov", 57.0))
			cam.position = pivot + Vector3(0, -sin(pitch), cos(pitch)).rotated(Vector3.UP, yaw) * float(own.get("distance", 29.0))
			cam.rotation = Vector3(pitch, yaw, 0)
		"side":
			cam.position = Vector3(34, 16, 14)
			cam.look_at(Vector3(0, 3, 0))
		_:
			var up := 78.0 if kind in ["moon"] else (56.0 if kind in ["beam", "emerge", "roar", "roar3"] else 40.0)
			cam.position = Vector3(0, up, up * 0.62 + (8.0 if kind == "beam" else -4.0))
			cam.look_at(Vector3(0, 0, 8.0 if kind == "beam" else -6.0))


func _sheet(out: String, floor_: String, kind: String, views: Array, times: Array, big: bool) -> void:
	var is_move := kind in MOVES
	var lead := FoxMoves.lead(kind) if is_move else 0.0
	var marks: Array = times
	if marks.is_empty():
		marks = ["0.3", "0.9", "+0.05", "+0.2", "+0.5", "+1.0"] if is_move else ["+0.05", "+0.2", "+0.5", "+1.0", "+1.7", "+2.6"]
	var rows: Array = []
	var info := []
	for view in views:
		_look(view, kind)
		var frames: Array[Image] = []
		_clear()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var base_draws := _draws()
		var base_tris := _tris()
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		var targets := [hero_at, Vector3(-5, 0, 4), Vector3(7, 0, 0), Vector3(-9, 0, -3), Vector3(1, 0, 13)]
		var shapes: Array = FoxMoves.plan(kind, FOX_AT, hero_at - FOX_AT if kind != "beam" else Vector3(0.12, 0, 1), targets, rng) if is_move else []
		var todo: Array = shapes.duplicate()
		FoxFx._flash_ms = -100000
		if is_move:
			FoxFx.telegraph(stage, kind, shapes, lead)
			FoxFx.windup(fox, kind, shapes, lead)
		else:
			match kind:
				"emerge": FoxFx.emerge(stage, FOX_AT)
				"roar": FoxFx.roar(fox, 1)
				"roar3": FoxFx.roar(fox, 3)
				"fall": FoxFx.fall(stage, fox)
				"seal": FoxFx.seal(stage, FOX_AT)
			fox.visible = kind != "fall"
		var t := 0.0
		for mark in marks:
			var goal := lead + String(mark).to_float() if String(mark).begins_with("+") else lead * String(mark).to_float()
			while t < goal - 0.0001:
				var d := minf(DT, goal - t)
				t += d
				_step(d)
				while not todo.is_empty() and t >= lead + float(todo[0].at) - 0.0001:
					FoxFx.strike(stage, fox, kind, todo.pop_front())
					_step(0.0)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			info.append("%s %s draws +%d tris +%d" % [view, mark, _draws() - base_draws, _tris() - base_tris])
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			if big:
				img.save_jpg("%s/%s_%s_q%d_%s_%s.jpg" % [out, kind, floor_, GameSettings.quality, view, String(mark).replace("+", "p")], 0.92)
			img.resize(TILE.x, TILE.y, Image.INTERPOLATE_LANCZOS)
			frames.append(img)
		rows.append(frames)
		fox.visible = true
	_clear()
	var across := 3
	var down := ceili(float(marks.size()) / across)
	var sheet := Image.create(TILE.x * across, TILE.y * down * rows.size(), false, Image.FORMAT_RGB8)
	for r in rows.size():
		for i in (rows[r] as Array).size():
			sheet.blit_rect(rows[r][i], Rect2i(Vector2i.ZERO, TILE), Vector2i((i % across) * TILE.x, (r * down + i / across) * TILE.y))
	sheet.save_jpg("%s/sheet_%s_%s_q%d.jpg" % [out, kind, floor_, GameSettings.quality], 0.9)
	print("SHEET ", kind, " ", floor_, " q", GameSettings.quality, " | ", " | ".join(info))


func _step(d: float) -> void:
	for node in get_tree().get_nodes_in_group(FoxFx.K.GROUP):
		node.set_process(false)
		if not node.is_queued_for_deletion():
			node.step(d)


func _clear() -> void:
	for node in get_tree().get_nodes_in_group(FoxFx.K.GROUP):
		node.free()


func _draws() -> int:
	return int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))


func _tris() -> int:
	return int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))


# ---------------------------------------------------------------------------
# Do the painted warnings show what FoxMoves.hits says?
# ---------------------------------------------------------------------------

func _check(out: String) -> void:
	_build("", true)
	var bad := 0
	for q in [0, 2]:
		GameSettings.quality = q
		for kind in MOVES:
			_clear()
			var rng := RandomNumberGenerator.new()
			rng.seed = 11
			var shapes: Array = FoxMoves.plan(kind, FOX_AT, Vector3(0.4, 0, 1), [Vector3(3, 0, 5), Vector3(-6, 0, 0)], rng)
			var lead := FoxMoves.lead(kind)
			var node := FoxFx.telegraph(stage, kind, shapes, lead)
			# The light over the safe circles and the standing foxfire are not the floor's paint.
			var wards := node.get_node_or_null("Wards") as Node3D
			if wards != null:
				wards.visible = false
				((node.get_node("Flood") as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("guide", 0.0)
			_step(lead * 0.6)
			var wide := 132.0 if kind in ["moon", "beam"] else 76.0
			var mid := FOX_AT + (Vector3(0, 0, 28) if kind == "beam" else Vector3.ZERO)
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = wide
			cam.position = mid + Vector3.UP * 90.0
			cam.rotation = Vector3(-PI * 0.5, 0, 0)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/check_%s_q%d.png" % [out, kind, q])
			var wrong := 0
			var seen := 0
			var worst := ""
			for y in range(4, img.get_height() - 4, 6):
				for x in range(4, img.get_width() - 4, 6):
					var p := mid + Vector3((float(x) + 0.5) / img.get_height() - 0.5 * img.get_width() / img.get_height(), 0, (float(y) + 0.5) / img.get_height() - 0.5) * wide
					var hit := _any(shapes, p)
					# Within 0.3 m of an edge either answer is right.
					var edge := false
					for k in 8:
						if _any(shapes, p + Vector3(cos(k * PI / 4.0), 0, sin(k * PI / 4.0)) * 0.3) != hit:
							edge = true
					if edge:
						continue
					seen += 1
					var c := img.get_pixel(x, y)
					var painted := c.r > 0.12 if kind != "moon" and kind != "spirits" else (c.r > c.b if kind == "moon" else c.b > 0.2)
					if painted != hit:
						wrong += 1
						worst = "%s painted %s hits %s colour %s" % [p, painted, hit, c]
			bad += wrong
			print("CHECK %s q%d: %d of %d points differ %s" % [kind, q, wrong, seen, worst])
	print("CHECK ", "OK" if bad == 0 else "FAILED")


func _any(shapes: Array, p: Vector3) -> bool:
	for s in shapes:
		if FoxMoves.hits(s, p):
			return true
	return false
