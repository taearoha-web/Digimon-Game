extends "res://tests/tools/gear_ladder.gd"
## The start page's key art (tools/web/art, see tools/title_art.py), photographed in the real game:
## the nine-tailed fox awake in its shrine under the red moon and heroes of ★500 in front of it.
##   xvfb-run -a -s "-screen 0 3700x3700x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --path . res://tests/tools/title_art.tscn -- PLAN.json OUT_DIR [wait]
## PLAN: {"shots": {NAME: {"size": [w, h], "eye": [x, y, z], "at": [x, y, z], "fov": f,
##   "fox": [scale, x, z, turn], "heroes": [{"cls", "look", "x", "z", "turn", "clip", "sec", "lift", "layer"}…]}}, "layers": true}
## Writes NAME_all.png (everything) and, with "layers", NAME_back.png (the empty shrine) and
## NAME_LAYER_k/_g.png for "fox" and for each hero "layer" ("front" when none is named): it
## alone on black and on grey, from which the see-through layers are worked out. With "wait" it stays and does the plan again whenever the file changes.
const Dps := preload("res://tests/tools/class_dps_probe.gd")
const Probe := preload("res://tests/tools/fox_probe.gd")

var main: Node
var cam: Camera3D
var fox: NineTailFoxVisual
var party: Array = []
var env: Environment


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	GameSettings.quality = 2
	GameSettings.show_world_players = false
	WorldPresence.enabled = false
	# The clock stands an hour's quarter before a fight: the shrine is open and empty.
	var open := FoxShrineData.window_at(WorldPlayers.now())
	WorldPresence.clock_offset = float(FoxShrineData.window_at(float(open.until) + 1.0).from) - 900.0 - WorldPlayers.now()
	Announcer.ticking = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Dps.build(&"warrior", 100, 500)
	main.title_screen.queue_free()
	main.title_screen = null
	Game.playing = true
	await main.go(FoxShrineData.ID, true)
	await Probe.floor_under(main.zone)
	print("MAP ", Game.current_zone)
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var hero: Node3D = main.zone.hero
	hero.set_physics_process(false)
	hero.visible = false
	hero.global_position = Vector3(0, 0, 40)
	var raid := FoxRaid.of(main.zone)
	if raid != null:
		raid.set_process(false)
		raid.set_physics_process(false)
	FoxShrineArt.set_awake(main.zone, true, true)
	cam = Camera3D.new()
	cam.far = 600.0
	main.zone.add_child(cam)
	cam.make_current()
	for child in main.zone.get_children():
		if child is WorldEnvironment:
			env = (child as WorldEnvironment).environment
	DirAccess.make_dir_recursive_absolute(args[1])
	var seen := ""
	while true:
		var text := FileAccess.get_file_as_string(args[0])
		if text != seen and JSON.parse_string(text) is Dictionary:
			seen = text
			await take(JSON.parse_string(text), args[1])
			var f := FileAccess.open(args[1].path_join("done"), FileAccess.WRITE)
			f.store_string(str(text.hash()))
			f.close()
		if args.size() < 3:
			break
		await get_tree().create_timer(0.3).timeout
	get_tree().quit()


func take(plan: Dictionary, out: String) -> void:
	for shot_name: String in plan.shots:
		var shot: Dictionary = plan.shots[shot_name]
		var size := Vector2i(int(shot.size[0]), int(shot.size[1]))
		get_window().size = size
		get_window().content_scale_size = size
		for h in party:
			h.queue_free()
		party.clear()
		if fox != null:
			fox.free()
		fox = NineTailFoxVisual.make(main.zone, FoxShrineData.monster(FoxShrineData.BOSS))
		fox.set_process(false)
		fox._blink_at = 60.0
		fox._breeze = 3.0
		var f: Array = shot.fox
		fox.global_position = Vector3(f[1], 0, f[2])
		fox.scale *= float(f[0])
		fox.rotation.y += deg_to_rad(float(f[3]))
		match String(shot.get("pose", "rage")):
			"rage": fox.set_enraged(true)
			"roar": fox.roar()
		for i in int(30.0 * float(shot.get("pose_sec", 1.4))):
			fox._process(1.0 / 30.0)
		for h: Dictionary in shot.heroes:
			var worn := gear(h.cls, h.get("tier", "chatur"))
			for slot in worn:
				if not slot in ["ring", "amulet"]:
					worn[slot]["plus"] = int(h.get("plus", 0))
			var look: Dictionary = FaceKit.default_look().duplicate()
			look.merge(h.get("look", {}), true)
			var v := HeroVisual.new()
			main.zone.add_child(v)
			v.global_position = Vector3(h.x, float(h.get("lift", 0.0)), h.z)
			v.setup(StringName(h.cls), "", true, worn, look)
			v.rotation.y = deg_to_rad(float(h.get("turn", 0.0)))
			v.scale = Vector3.ONE * float(h.get("scale", 1.0))
			party.append(v)
		await get_tree().create_timer(1.2).timeout
		for i in party.size():
			var h: Dictionary = shot.heroes[i]
			if h.has("clip"):
				party[i].play(h.clip, 0.0)
				party[i].anim.seek(float(h.get("sec", 0.0)), true)
				party[i].anim.pause()
		cam.fov = float(shot.fov)
		cam.global_position = _v(shot.eye)
		cam.look_at(_v(shot.at))
		await get_tree().create_timer(0.3).timeout
		await snap(out.path_join(shot_name + "_all.png"))
		if not bool(plan.get("layers", false)):
			continue
		var others: Array = main.zone.get_children().filter(func(n): return n is Node3D and n.visible and not n is Light3D and n != cam and n != fox and not n in party)
		fox.visible = false
		_party("")
		await snap(out.path_join(shot_name + "_back.png"))
		for n in others:
			n.visible = false
		var was := [env.background_mode, env.background_color, env.fog_enabled, env.glow_enabled, env.background_energy_multiplier]
		env.background_mode = Environment.BG_COLOR
		env.fog_enabled = false
		env.glow_enabled = false
		var layers := ["fox"]
		for h: Dictionary in shot.heroes:
			if not h.get("layer", "front") in layers:
				layers.append(h.get("layer", "front"))
		for i in party.size():
			party[i].set_meta("layer", shot.heroes[i].get("layer", "front"))
		for who: String in layers:
			fox.visible = who == "fox"
			_party(who)
			for tone in ["k", "g"]:
				env.background_color = Color.BLACK if tone == "k" else Color(0.5, 0.5, 0.5)
				await snap(out.path_join("%s_%s_%s.png" % [shot_name, who, tone]))
		env.background_mode = was[0]
		env.background_color = was[1]
		env.fog_enabled = was[2]
		env.glow_enabled = was[3]
		for n in others:
			n.visible = true
		fox.visible = true


## Only the heroes of layer `who` are seen.
func _party(who: String) -> void:
	for h in party:
		h.visible = h.get_meta("layer", "front") == who


func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func snap(path: String) -> void:
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(path)
