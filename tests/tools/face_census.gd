extends "res://tests/tools/gear_sweep.gd"
## Every cast and basic attack a class really plays (HeroVisual.skill_action, the umbrella and
## all), watched through in time: how much of the face stays clear of the worn gear and the
## weapon, from the front and 30 degrees either side. One tile a gesture: its worst moment.
##   xvfb-run godot --fixed-fps 10 --rendering-driver opengl3 --path . res://tests/tools/face_census.tscn -- OUT_DIR class gender [gesture|clip,...] [tier,...] [bodies=0,2] [seat]
const RELEASE := 0.6


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	while args.size() < 6:
		args.append("")
	var cls := args[1]
	var gender := int(args[2])
	var tiers := args[4].split(",") if args[4] != "" else PackedStringArray(TIERS)
	var flags := " ".join(args.slice(5))
	var bodies: Array = Array(flags.get_slice("bodies=", 1).get_slice(" ", 0).split(",")).map(func(n: String) -> int: return int(n)) if flags.contains("bodies=") else range(ChibiBodies.count(gender))
	Game.set_process(false)
	GameSettings.quality = 2
	get_window().size = Vector2i(TILE_PX, TILE_PX)
	get_window().content_scale_size = Vector2i(TILE_PX, TILE_PX)
	_stage()
	var casts := _casts(cls, args[3])
	var clear := {}
	var found := {}   # gesture -> [worst share, words, tile, samples, samples under 85, under 70]
	for name in casts:
		found[name] = [101.0, "", null, 0, 0, 0]
	for tier in tiers:
		for body in bodies:
			var hero := HeroVisual.new()
			hero.process_mode = Node.PROCESS_MODE_PAUSABLE  # (this tool runs on while it stands)
			add_child(hero)
			var look: Dictionary = FaceKit.default_look().duplicate()
			look["gender"] = gender
			look["body"] = body
			var worn := gear(cls, tier)
			worn.erase("wings")
			hero.setup(StringName(cls), "", true, worn, look)
			if flags.contains("seat"):
				hero.set_seated(true)
			for p in hero.find_children("*", "CPUParticles3D", true, false):
				p.visible = false
			var mask := _mask(hero, gender, body)
			await _step()
			for name in casts:
				var skill: Dictionary = casts[name]
				var time := 0.0
				hero.release()
				hero.play("Idle", 0.0)
				for n in 2:
					await _step()
				if skill.has("clip"):
					time = hero.action(skill.clip)
				else:
					var cue := SkillChoreography.cue_for(skill)
					hero.skill_action(skill, RELEASE)
					time = RELEASE + minf(float(cue.recovery), 1.2)
				var steps := clampi(int(time / 0.1), 4, 16)
				for n in steps:
					await _step()
					if n % 2 == 0 and steps > 5:
						continue
					for turn in [0.0, 30.0, -30.0]:
						mask.visible = true
						_aim(mask.global_position, turn, 6.0, 7.0)
						var key := "%s %d %d %d" % [name, body, turn, n]
						var face := mask.global_transform
						if not clear.has(key) or not (clear[key][1] as Transform3D).origin.distance_to(face.origin) < 0.004 or (clear[key][1] as Transform3D).basis.z.angle_to(face.basis.z) > 0.03:
							_gear_shown(hero, mask, false)
							clear[key] = [_count(await _shot()), face]
							_gear_shown(hero, mask, true)
						if int(clear[key][0]) < 200:
							continue  # (the pose itself turns the face away)
						var share := 100.0 * _count(await _shot()) / float(clear[key][0])
						var f: Array = found[name]
						f[3] += 1
						f[4] += int(share < 85.0)
						f[5] += int(share < 70.0)
						if share < f[0]:
							mask.visible = false
							_aim(Vector3(0, 1.45 if not flags.contains("seat") else 1.2, 0), turn, 6.0, 26.0)
							f[0] = share
							f[1] = "%s body %d yaw %d at %.1fs" % [tier, body, turn, 0.1 * (n + 1)]
							f[2] = await _shot()
			hero.free()
	DirAccess.make_dir_recursive_absolute(args[0])
	var sheet := Image.create(TILE_PX * casts.size(), TILE_PX, false, Image.FORMAT_RGB8)
	var at := 0
	for name in casts:
		var f: Array = found[name]
		if f[2] != null:
			sheet.blit_rect(f[2], Rect2i(0, 0, TILE_PX, TILE_PX), Vector2i(at * TILE_PX, 0))
		at += 1
		print("census %s %s %-26s worst %3d%%  under85 %4.1f%%  under70 %4.1f%%  (%s)" % [cls, "girl" if gender == 1 else "boy", name, f[0], 100.0 * f[4] / maxf(f[3], 1), 100.0 * f[5] / maxf(f[3], 1), f[1]])
	sheet.save_jpg(args[0].path_join("%s_%s%s.jpg" % [cls, "girl" if gender == 1 else "boy", "_seat" if flags.contains("seat") else ""]), 0.9)
	get_tree().quit()


## One tenth of a second of the game (--fixed-fps 10), then everything stands still.
func _step() -> void:
	get_tree().paused = false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_tree().paused = true
	await RenderingServer.frame_post_draw  # (the bones' riders, the mask among them, follow a frame later)


## name -> skill (or {"clip"} for a basic attack), one for every motion that differs.
func _casts(cls: String, wish: String) -> Dictionary:
	var out := {}
	for clip in ClassData.get_class_data(StringName(cls)).attack.anims:
		out[String(clip)] = {"clip": String(clip)}
	var skills: Array = ClassData.pool(StringName(cls)) + StarSkillData.pool(StringName(cls)) + AscendSkillData.pool(StringName(cls)) + ChaturSkillData.pool(StringName(cls))
	var seen := {}
	for skill in skills:
		var cue := SkillChoreography.cue_for(skill)
		var key := "%s%s%s" % [cue.gesture, "+" if bool(cue.get("elite", false)) else "", "^" if cue.has("upper_pitch") else ""]
		if String(skill.get("shape", "")) != "passive" and not seen.has(key):
			seen[key] = true
			out[key] = skill
	if wish != "":
		for name in out.keys():
			if not String(name).trim_suffix("+") in wish.split(","):
				out.erase(name)
	return out
