extends Node3D
## A close look at a class's gear: any tiers, views and poses on one sheet, with triangle counts.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/regalia_look.tscn -- OUT.jpg class tier[,tier] [yaw,yaw] [clip:seconds,...] [body] [zoom] [bare]
## or, with one argument, a JOBS.txt holding such a line a sheet.
## Clips: Idle, Walking_A, Running_A, any attack clip, or "sit"; body: 0 boy, 1 girl, then ChibiBodies.
const TILE := Vector2i(460, 480)
const Ladder := preload("res://tests/tools/gear_ladder.gd")


func _tris(node: Node) -> int:
	return DragonGearArt.triangles(node as Node3D)


func _measure(hero: HeroVisual) -> void:
	for bone in ["Hips", "Chest", "Head", "LeftUpperArm", "LeftLowerLeg", "LeftFoot", "LeftHand", "Neck"]:
		var i := hero._skeleton.find_bone(bone)
		if i >= 0:
			print("bone ", bone, " ", hero._skeleton.get_bone_global_rest(i).origin)
	for node in hero.model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.skin == null:
			continue
		print("mesh ", mi.name, " ", mi.transform, " ", mi.mesh.get_aabb())
		var v: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for k in 26:
			var y := k * 0.04
			var box := AABB(Vector3(0, y, 0), Vector3.ZERO)
			var wide := 0.0
			var side := 0.0
			for p in v:
				if absf(p.y - y) < 0.02:
					if absf(p.x) < 0.05:
						box = box.expand(p)
					wide = maxf(wide, absf(p.x))
					if absf(p.z) < 0.04 and absf(p.x) < 0.2:
						side = maxf(side, absf(p.x))
			print("  y %.2f  mid z %.3f..%.3f  x at z0 %.3f widest %.3f" % [y, box.position.z, box.end.z, side, wide])


## Every regalia script loads, or the sheets would be drawn from half of them.
func _sound() -> bool:
	var ok := true
	for dir: String in ["res://characters/regalia/", "res://characters/regalia/arms/", "res://characters/regalia/wings/"]:
		for file in DirAccess.get_files_at(dir):
			if file.ends_with(".gd") and not (load(dir + file) as GDScript).can_instantiate():
				print("BAD ", file)
				ok = false
	return ok


func _ready() -> void:
	if not _sound():
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var jobs: Array[PackedStringArray] = []
	if args[0].ends_with(".txt"):
		for line in FileAccess.get_file_as_string(args[0]).split("\n", false):
			jobs.append(line.split(" ", false))
	else:
		jobs.append(args)
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = TILE
	get_window().content_scale_size = TILE
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a9c8e8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.95, 0.97, 1.0)
	env.ambient_light_energy = 0.75
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.95
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("7fae72"))
	add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	for job in jobs:
		await _sheet(job, cam, sun)
	get_tree().quit()


## The bounds of what a hand holds.
func _held(hero: HeroVisual, which: int) -> AABB:
	var nodes := hero._hold_nodes.filter(func(n: Variant) -> bool: return is_instance_valid(n))
	var box := AABB()
	var first := true
	for mi in (nodes[mini(which, nodes.size() - 1)] as Node3D).find_children("*", "MeshInstance3D", true, false):
		var one := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		box = one if first else box.merge(one)
		first = false
	return box


func _sheet(args: PackedStringArray, cam: Camera3D, sun: DirectionalLight3D) -> void:
	var cls := args[1]
	var tiers := args[2].split(",")
	var yaws := args[3].split(",") if args.size() > 3 else PackedStringArray(["30", "180"])
	var clips := args[4].split(",") if args.size() > 4 else PackedStringArray(["Idle:0.4"])
	var body := int(args[5]) if args.size() > 5 else -1
	var zoom := float(args[6]) if args.size() > 6 else 1.0
	var flags := args[7] if args.size() > 7 else ""
	var maker := Ladder.new()
	var shots: Array[Image] = []
	for i in tiers.size():
		for clip in clips:
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			var who := body if body >= 0 else i % 2
			look["gender"] = who % 2
			if who > 1:
				look["body"] = who / 2
			var e: Dictionary = maker.gear(cls, tiers[i])
			if flags.contains("bare"):
				e.erase("wings")
			hero.setup(StringName(cls), "", true, e, look)
			if flags.contains("measure") and shots.is_empty():
				_measure(hero)
			var spec: PackedStringArray = clip.split(":")
			if spec[0] == "sit":
				hero.set_seated(true)
			elif spec[0] != "Idle":
				hero.play(spec[0])
			await get_tree().create_timer(float(spec[1]) if spec.size() > 1 else 0.4).timeout
			if clip == clips[0]:
				var worn := 0
				if flags.contains("parts"):
					for n in hero._body_nodes:
						if is_instance_valid(n):
							print("  part ", cls, " ", tiers[i], " ", n.name, " ", _tris(n))
				var held := 0
				for n in hero._body_nodes:
					if is_instance_valid(n) and n is BoneAttachment3D and n.name != "Wings":
						worn += _tris(n)
				for n in hero._hold_nodes:
					if is_instance_valid(n):
						held += _tris(n)
				print("tris %s %s worn %d held %d" % [cls, tiers[i], worn, held])
			for yaw in yaws:
				var a := deg_to_rad(float(yaw))
				var mid := Vector3(0, 1.45, 0)
				var near := zoom
				if flags.contains("held"):
					var box := _held(hero, 1 if flags.contains("left") else 0)
					mid = box.get_center()
					near = zoom * 3.2 / maxf(box.size.length(), 0.1)
				cam.position = mid + Vector3(sin(a), 0.16, cos(a)) * 7.2 / near
				cam.look_at(mid)
				sun.rotation_degrees = Vector3(-35, float(yaw) + 25, 0)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
			hero.queue_free()
			await get_tree().process_frame
	maker.free()
	var cols := mini(shots.size(), 4)
	var sheet := Image.create(TILE.x * cols, TILE.y * ceili(shots.size() / float(cols)), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, TILE), Vector2i((i % cols) * TILE.x, (i / cols) * TILE.y))
	sheet.save_jpg(args[0], 0.88)
	print("look ", args[0])
