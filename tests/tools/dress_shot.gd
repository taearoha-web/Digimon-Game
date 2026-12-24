extends Node3D
## A picture of the endgame figures of every class, side by side and still, with the skill
## bar of a hero over them: the same picture from two trees means the same look.
## Args: OUT.png [plain] (plain: gear without its enhancement, whose lightning is drawn at
## random in every run, so that two runs can be compared pixel by pixel).
func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	seed(7)
	Game.new_profile(&"mage", "Shot")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("5a6c80")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.6
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.6, 13.5)
	cam.fov = 40
	add_child(cam)
	cam.current = true
	var t := float(WorldPlayers.START_UNIX) + 20.7 * 86400.0
	var seen := {}
	for i in WorldPlayers.size():
		var m := WorldPlayers.member(i, t)
		if int(m.get("level", 1)) < 100 or seen.has(m["class"]):
			continue
		var k := seen.size()
		seen[m["class"]] = true
		var v := HeroVisual.new()
		add_child(v)
		v.position = Vector3((k % 8) * 1.75 - 6.1, 0.0 if k < 8 else 3.0, 0)
		v.rotation.y = 0.5 if k % 2 == 0 else -0.4
		var worn := WorldPlayers.equip(m).duplicate(true)
		if "plain" in OS.get_cmdline_user_args():
			for slot in worn:
				if worn[slot] is Dictionary:
					worn[slot]["plus"] = 0
		v.setup(StringName(m["class"]), "", true, worn, WorldPlayers.look(i))
	for n in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OS.get_cmdline_user_args()[0])
	print("SHOT %d figures %s" % [seen.size(), img.get_size()])
	get_tree().quit()
