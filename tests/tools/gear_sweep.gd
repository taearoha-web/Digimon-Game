extends "res://tests/tools/gear_ladder.gd"
## Every tier of a class on every body of one gender, one contact sheet a clip (a row a tier, two
## columns a body: front and back), and how much of the face stays clear of the worn gear and the
## weapon from the front and from 30 degrees either side.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/gear_sweep.tscn -- OUT_DIR class gender [clip[:part],...] [tier,...] [nowings] [seat] [yaw=25]
## Clips: "" = the carry clips, "attacks" = every clip the class's skills use; part 0..1 of the clip.
const TILE_PX := 150
const MASK := Color(1, 0, 1)
const CARRY := "Idle,Walking_A,Running_A,Blocking,Sit_Floor_Idle,Fly_Hover,Fly_Forward"

var _cam: Camera3D
var _sun: DirectionalLight3D
var _fronts := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	while args.size() < 6:
		args.append("")
	var cls := args[1]
	var gender := int(args[2])
	var flags := args[5]
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = Vector2i(TILE_PX, TILE_PX)
	get_window().content_scale_size = Vector2i(TILE_PX, TILE_PX)
	_stage()
	var clips := _clips(cls, args[3])
	var tiers := args[4].split(",") if args[4] != "" else PackedStringArray(TIERS)
	var bodies := ChibiBodies.count(gender)
	var yaw := float(flags.get_slice("yaw=", 1)) if flags.contains("yaw=") else 25.0
	var sheets := {}
	for clip in clips:
		sheets[clip] = Image.create(TILE_PX * bodies * 2, TILE_PX * tiers.size(), false, Image.FORMAT_RGB8)
	var clear := {}   # (clip, body, yaw, sample) -> the face's pixels with no gear on
	var worst := {}
	var lines := PackedStringArray()
	for row in tiers.size():
		for body in bodies:
			var hero := HeroVisual.new()
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = gender
			look["body"] = body
			var worn := gear(cls, tiers[row])
			if flags.contains("nowings"):
				worn.erase("wings")
			hero.setup(StringName(cls), "", true, worn, look)
			if flags.contains("seat"):
				hero.set_seated(true)
			var mask := _mask(hero, gender, body)
			for spec in clips:
				var clip := String(spec).get_slice(":", 0)
				if not hero.anim.has_animation(clip):
					continue
				hero.set_wing_mode(HeroVisual.WING_FLY if clip.begins_with("Fly_") else HeroVisual.WING_FOLD, true)
				var parts := [float(String(spec).get_slice(":", 1))] if String(spec).contains(":") else [0.4, 0.75]
				for n in parts.size():
					hero.busy_until = 0
					hero.play(clip, 0.0)
					hero.anim.play(clip, 0.0)
					hero.anim.seek(hero.anim.get_animation(clip).length * float(parts[n]), true)
					hero.anim.pause()
					await get_tree().process_frame
					if n == 0:
						mask.visible = false
						for side in 2:
							_aim(Vector3(0, 1.3, 0), yaw + 180.0 * side, 6.0, 30.0)
							var img := await _shot()
							(sheets[spec] as Image).blit_rect(img, Rect2i(0, 0, TILE_PX, TILE_PX), Vector2i((body * 2 + side) * TILE_PX, row * TILE_PX))
						mask.visible = true
					for turn in [0.0, 30.0, -30.0]:
						_aim(mask.global_position, turn, 6.0, 7.0)
						var key := "%s %d %d %d" % [clip, body, turn, n]
						if not clear.has(key):
							_gear_shown(hero, mask, false)
							clear[key] = _count(await _shot())
							_gear_shown(hero, mask, true)
						var share := 100.0 * _count(await _shot()) / maxf(float(clear[key]), 1.0)
						if int(clear[key]) < 200:
							continue  # (the pose itself turns the face away)
						if share < float(worst.get(spec, [101.0])[0]):
							worst[spec] = [share, tiers[row], body, turn]
						if share < 85.0:
							lines.append("  %s %s body %d yaw %d at %.2f: face %d%%" % [clip, tiers[row], body, turn, parts[n], share])
			hero.free()
	DirAccess.make_dir_recursive_absolute(args[0])
	for clip in clips:
		var name := "%s_%s_%s%s.jpg" % [cls, "girl" if gender == 1 else "boy", String(clip).replace(":", "-"), "_seat" if flags.contains("seat") else ""]
		(sheets[clip] as Image).save_jpg(args[0].path_join(name), 0.88)
		if worst.has(clip):
			print("sweep %s | worst face %d%% (%s body %d yaw %d)" % [name, worst[clip][0], worst[clip][1], worst[clip][2], worst[clip][3]])
	for l in lines:
		print(l)
	get_tree().quit()


func _clips(cls: String, wish: String) -> PackedStringArray:
	if wish not in ["", "attacks"]:
		return wish.split(",")
	if wish == "":
		return CARRY.split(",")
	var data := ClassData.get_class_data(StringName(cls))
	var out := PackedStringArray()
	for clip in data.attack.anims:
		if not String(clip) in out:
			out.append(String(clip))
	for skill in ClassData.pool(StringName(cls)):
		var clip := String(skill.get("anim", ""))
		if clip != "" and not clip in out and not clip in CARRY.split(","):
			out.append(clip)
	return out


func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fb0cf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.90, 0.98)
	env.ambient_light_energy = 0.42
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	_sun = DirectionalLight3D.new()
	_sun.light_energy = 0.68
	_sun.light_color = Color("fff2dc")
	add_child(_sun)
	_cam = Camera3D.new()
	add_child(_cam)


func _aim(at: Vector3, yaw: float, far: float, fov: float) -> void:
	var a := deg_to_rad(yaw)
	_cam.fov = fov
	_cam.position = at + Vector3(sin(a), 0.14, cos(a)).normalized() * far
	_cam.look_at(at)
	_sun.rotation_degrees = Vector3(-35, yaw + 25, 0)


func _shot() -> Image:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _count(img: Image) -> int:
	var px := img.get_data()
	var n := 0
	for i in range(0, px.size(), 3):
		if px[i] > 190 and px[i + 1] < 70 and px[i + 2] > 190:
			n += 1
	return n


func _gear_shown(hero: HeroVisual, mask: Node3D, on: bool) -> void:
	for child in hero._skeleton.get_children():
		if child is BoneAttachment3D and child != mask.get_parent():
			child.visible = on


## A bright disc laid on the face, from the chin to the brow, riding the head bone.
func _mask(hero: HeroVisual, gender: int, body: int) -> MeshInstance3D:
	var sk := hero._skeleton
	var rest := sk.get_bone_global_rest(sk.find_bone("Head"))
	if not _fronts.has(body):
		var front := -9.0
		for mi in sk.find_children("*", "MeshInstance3D", true, false):
			if mi.skin == null or mi.mesh == null:
				continue
			for s in mi.mesh.get_surface_count():
				for p in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					if absf(p.x) < 0.05 and p.y > rest.origin.y + 0.04 and p.y < rest.origin.y + 0.15:
						front = maxf(front, p.z)
		_fronts[body] = front
	var hold := BoneAttachment3D.new()
	hold.bone_name = "Head"
	sk.add_child(hold)
	var disc := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	disc.mesh = ball
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = MASK
	disc.material_override = mat
	hold.add_child(disc)
	disc.transform = rest.affine_inverse() * Transform3D(Basis.from_scale(Vector3(0.1, 0.07, 0.012)), Vector3(0, rest.origin.y + 0.105, float(_fronts[body]) + 0.006))
	return disc
