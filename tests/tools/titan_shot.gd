extends "res://tests/tools/star_class_sheet.gd"
## The ★500 summoner buff's Titan (พันธสัญญาไททัน, TitanVisual) photographed: mid-entrance,
## standing from the front, the side and close up, mid-slam (wind-up and impact), an
## enemy AI summoner's Titan (the SummonMob path), and crumbling when the buff ends.
## Also prints the Titan's draws beside a ★300 legend summon's.
##   XDG_DATA_HOME=/tmp/x xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --path . res://tests/tools/titan_shot.tscn -- OUT_DIR
## Writes OUT_DIR/titan_*.png.

var out_dir := ""


func _ready() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings(); GameSettings.quality = 2
	get_window().size = Vector2i(1280, 720); get_window().content_scale_size = Vector2i(1280, 720)
	Scenery.environment(self, Color("6d91ac"), Color("7f9b9c"), Color("d3e5f0"), Color("ffedda"))
	var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(160, 160)
	ground.mesh = plane; ground.material_override = MeshKit.toon(Color("6f9a4c")); add_child(ground)
	cam = Camera3D.new(); cam.fov = 40.0; add_child(cam); cam.make_current()
	_profile(&"summoner")
	var field := Node3D.new(); add_child(field)
	var hero := Hero.new(); hero.field = field; field.add_child(hero)
	hero.set_physics_process(false); hero.position = Vector3(-2, 0, 1)
	var mob := Mob.new(); mob.setup(&"eclipse_warrior", 100, Vector3(4, 0, -1), hero); mob.position = Vector3(4, 0, -1)
	field.add_child(mob); mob.set_physics_process(false); mob.hp = 100000000; mob.max_hp = mob.hp
	hero.target = mob
	await get_tree().create_timer(0.2).timeout
	# The entrance, caught as it breaks out of the ground.
	var titan := AscendBuffsB.call_titan(hero, 60.0) as Summon
	titan.set_process(false)
	await get_tree().create_timer(0.4).timeout
	await _snap(titan, Vector3(0.3, 0.35, 1.0), 16.0, 2.4, "titan_enter")
	await get_tree().create_timer(2.0).timeout
	_face(titan, mob.global_position)
	var shots := [[Vector3(0, 0.3, 1.0), 17.0, 3.2, "titan_front"], [Vector3(-1.0, 0.25, 0.35), 15.0, 3.0, "titan_side"], [Vector3(0.3, 0.45, 1.0), 9.5, 4.6, "titan_close"]]
	for s in shots:
		await _snap(titan, s[0], s[1], s[2], s[3])
	# The slam, caught at the wind-up and at the strike.
	var tv := titan._visual as TitanVisual
	tv.busy_until = 0
	tv.action("attack", 700)
	await get_tree().create_timer(0.24).timeout
	await _snap(titan, Vector3(-0.9, 0.3, 0.6), 17.0, 3.2, "titan_slam_windup")
	tv.busy_until = 0
	tv.action("attack", 700)
	await get_tree().create_timer(SLAM_AT).timeout
	await _snap(titan, Vector3(-0.9, 0.3, 0.6), 17.0, 2.6, "titan_slam")
	print("TITAN DRAWS %d (meshes %d, shadow casters %d) | legend summon (poseidon) draws %d" % [_draws(titan), _count(titan, false), _count(titan, true), await _legend_draws(hero, field)])
	# An enemy AI summoner's Titan (the SummonMob path).
	var enemy := GuildFighter.new()
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	enemy.setup_fighter(GuildWarData.make_fighter(&"summoner", 2, "QA Rival", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(12, 0, 0), "[QA]")
	field.add_child(enemy); enemy.set_physics_process(false); enemy.global_position = Vector3(12, 0, 0)
	await get_tree().process_frame
	var et := AscendBuffsB.call_titan(enemy, 60.0)
	print("RIVAL TITAN: ", et.get_class(), " ", (et as SummonMob).visual is TitanVisual if et is SummonMob else false)
	et.set_physics_process(false)
	await get_tree().create_timer(2.2).timeout
	await _snap(et, Vector3(0.2, 0.3, 1.0), 17.0, 3.2, "titan_rival")
	# The end of the covenant: it crumbles.
	titan._vanish()
	await get_tree().create_timer(0.45).timeout
	await _snap(titan, Vector3(0.3, 0.3, 1.0), 16.0, 2.0, "titan_crumble")
	Game.has_profile = false
	get_tree().quit()


## Where the slam is caught: just after the fists strike (TitanVisual.SLAM_HIT).
const SLAM_AT := 0.47


func _face(node: Node3D, at: Vector3) -> void:
	var d := at - node.global_position
	node.rotation.y = atan2(d.x, d.z)


func _snap(node: Node3D, dir: Vector3, dist: float, look_y: float, file: String) -> void:
	var c: Vector3 = node.global_position
	var yaw := node.rotation.y
	var d := dir.normalized().rotated(Vector3.UP, yaw)
	cam.position = c + d * dist + Vector3(0, 1.5, 0)
	cam.look_at(c + Vector3(0, look_y, 0))
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	print("SHOT ", file, " ", img.save_png("%s/%s.png" % [out_dir, file]))


## Draws of [param node]'s body: each visible surface, plus its overlay.
func _draws(node: Node) -> int:
	var n := 0
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		n += m.mesh.get_surface_count() * (2 if m.material_overlay != null else 1)
	return n


func _count(node: Node, shadows: bool) -> int:
	var n := 0
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		if not shadows or (mi as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			n += 1
	return n


func _legend_draws(hero: Hero, field: Node3D) -> int:
	var s := Summon.new()
	s.setup(hero, "qa_poseidon", {"kind": "poseidon", "count": 1, "secs": 30.0, "interval": 1.0}, 1.0, 0, 1, 1)
	field.add_child(s)
	s.set_process(false)
	s.position = Vector3(-30, 0, 0)
	await get_tree().process_frame
	var n := _draws(s)
	s.queue_free()
	return n
