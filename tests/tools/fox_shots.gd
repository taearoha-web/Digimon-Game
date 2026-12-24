extends Node3D
## The nine-tailed fox (NineTailFoxVisual) in its poses, for art review, with a hero in front
## of it for scale, under the shrine's own light.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy --path . \
##     res://tests/tools/fox_shots.tscn -- OUT_DIR [QUALITY] [pose,pose...] [view,view...] [day]
## Poses: idle claw claw_hit tails tails_hit rain beam spirits moon moon_hit roar rage hurt snap die melt emerge
##   (a name with _hit is taken after the release). "all" is every one.
## Views: hero (behind a hero standing before its paws, tilted level), field (the other
##   maps' high fighting camera), game (the shrine's: 25 degrees down, 26 m off, fov 50), flat (12 degrees
##   down, 28 m off, fov 58: all of it in the picture), face, low (from the paws, looking
##   up), quarter, side, back, far (30 m), top. "all" is every one. Writes <pose>_<view>.jpg and prints the cost.

const VIEWS := {
	"hero": [Vector3(0, 5.2, 28.0), Vector3(0, 6.6, 0), 55.0],
	"game": [Vector3(0, 12.14, 39.06), Vector3(0, 1.15, 15.5), 50.0],
	"flat": [Vector3(0, 6.97, 42.89), Vector3(0, 1.15, 15.5), 58.0],
	"field": [Vector3(0, 17.0, 27.0), Vector3(0, 0.9, 12.0), 40.0],
	"face": [Vector3(3.2, 9.6, 25.0), Vector3(0, 9.6, 4), 32.0],
	"low": [Vector3(3.0, 1.9, 17.0), Vector3(0, 8.0, 2), 62.0],
	"quarter": [Vector3(21, 9, 25), Vector3(0, 9, -1), 50.0],
	"side": [Vector3(38, 8, 0), Vector3(0, 9, -2), 46.0],
	"back": [Vector3(-13, 10, -34), Vector3(0, 9, -3), 50.0],
	"far": [Vector3(0, 5.5, 46.0), Vector3(0, 8.0, 0), 50.0],
	"top": [Vector3(0, 34, 26), Vector3(0, 5, 0), 50.0],
}
## pose: [seconds of wind-up shown, seconds after the release or -1].
const POSES := {"idle": [0.8, -1.0], "claw": [1.4, -1.0], "claw_hit": [1.4, 0.19], "tails": [1.9, -1.0], "tails_hit": [1.9, 0.62], "rain": [1.6, 0.4], "beam": [2.2, -1.0], "beam_hit": [2.2, 0.35],
	"spirits": [1.8, -1.0], "moon": [3.2, -1.0], "moon_hit": [3.2, 0.5], "roar": [0.8, -1.0], "rage": [1.4, -1.0], "hurt": [0.05, -1.0], "snap": [0.3, -1.0], "die": [1.3, -1.0], "melt": [2.6, -1.0], "emerge": [1.5, -1.0]}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://fox"
	GameSettings.quality = int(args[1]) if args.size() > 1 else 1
	var poses := POSES.keys() if args.size() < 3 or args[2] == "all" else Array(args[2].split(","))
	var views := VIEWS.keys() if args.size() < 4 or args[3] == "all" else Array(args[3].split(","))
	var day := args.size() > 4 and args[4] == "day"
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	_stage(day)
	var cam := Camera3D.new()
	cam.far = 400.0
	add_child(cam)
	cam.make_current()
	Game.new_profile(&"warrior", "ทดสอบ")
	for at: Vector3 in [Vector3(1.8, 0, 15.5), Vector3(-6.5, 0, 9.5)]:
		var hero := HeroVisual.new()
		add_child(hero)
		hero.setup(&"warrior", "", true, {}, FaceKit.default_look())
		hero.position = at
		hero.rotation.y = atan2(-at.x, -at.z)
	var t0 := Time.get_ticks_usec()
	var fox := NineTailFoxVisual.make(self, FoxShrineData.monster(FoxShrineData.BOSS))
	var took := (Time.get_ticks_usec() - t0) / 1000.0
	print("FOX q%d built in %.0f ms, %d triangles, %d vertices" % [GameSettings.quality, took, MeshArrays.triangles(fox.body_mesh.mesh as ArrayMesh),
		((fox.body_mesh.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()])
	fox.set_process(false)
	for pose: String in poses:
		var spec: Array = POSES[pose]
		if is_instance_valid(fox):
			fox.free()
		fox = NineTailFoxVisual.make(self, FoxShrineData.monster(FoxShrineData.BOSS))
		fox.set_process(false)
		fox._blink_at = 60.0
		fox._breeze = 3.0
		var kind := pose.trim_suffix("_hit")
		match kind:
			"idle": pass
			"roar": fox.roar()
			"rage": fox.set_enraged(true)
			"hurt": fox.action("hurt")
			"snap": fox.action("attack", 700)
			"die", "melt": fox.hold("die")
			"emerge": fox.emerge(2.4)
			_: fox.move_windup(kind, FoxMoves.lead(kind))
		await _run(fox, float(spec[0]))
		if float(spec[1]) >= 0.0:
			fox.move_release(kind, 1.0)
			await _run(fox, float(spec[1]))
		for view: String in views:
			var v: Array = VIEWS[view]
			cam.fov = v[2]
			cam.position = v[0]
			cam.look_at(v[1])
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [out, pose, view], 0.92)
	print("DRAWS ", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	get_tree().quit()


## Plays the fox `secs` forward in steps of a sixtieth (tweens need real frames).
func _run(fox: NineTailFoxVisual, secs: float) -> void:
	var tweened := secs > 0.5 and (fox.enraged or fox.move == "emerge")
	var left := secs
	while left > 0.0:
		fox._process(minf(left, 1.0 / 60.0))
		left -= 1.0 / 60.0
		if tweened:
			await get_tree().create_timer(1.0 / 60.0).timeout


func _stage(day: bool) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var paint := ProceduralSkyMaterial.new()
	paint.sky_top_color = Color("0a0c2c") if not day else Color("5aa0e8")
	paint.sky_horizon_color = Color("5a3f90") if not day else Color("cfe6f8")
	paint.ground_horizon_color = paint.sky_horizon_color
	paint.ground_bottom_color = Color("3a2f6e") if not day else Color("9cb8a0")
	paint.sun_angle_max = 0.0
	sky.sky_material = paint
	e.sky = sky
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b9b4f0") if not day else Color(0.6, 0.62, 0.68)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 25, 0)
	sun.light_color = Color("dfe4ff")
	sun.light_energy = 0.7
	add_child(sun)
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 55.0
	disc.bottom_radius = 55.0
	disc.height = 0.2
	ground.mesh = disc
	ground.position.y = -0.1
	ground.material_override = MeshKit.toon(Color("5a5488") if not day else Color("8fb06a"), {})
	add_child(ground)
