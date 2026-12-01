extends Node
## The gunslinger's four wing tiers worn in a real hunting field through the real game
## scenes (main.tscn, the meadow, the HUD and the third-person camera), for judging the
## wings in play. Each tier: one shot from the play camera behind the hero and one with the
## camera swung round to a three-quarter view. Does not use the user's saves.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path . res://tests/tools/gunslinger_ingame_wings.tscn -- OUT_DIR
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir := args[0] if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1280, 720)
	GameSettings.quality = 2
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Game.new_profile(&"gunslinger", "มือปืนมนตรา")
	Game.profile["level"] = 100
	Game.profile["adv"] = 4
	Game.fill_loadout()
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	await main.go(&"meadow", true)
	await get_tree().create_timer(1.0).timeout
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var tiers := {
		"lv100": ItemData.wings(rng, "gunslinger", 3),
		"star100": StarWingData.item("gunslinger", rng),
		"dragon": DragonGearData.wings(&"gunslinger", rng),
		"heaven": Star500Gear.item("gunslinger", "wings"),
	}
	var hero := get_tree().get_first_node_in_group("hero") as Node3D
	var cam: Node = get_viewport().get_camera_3d()
	for tier in tiers:
		Game.profile.equip["wings"] = tiers[tier]
		Game.inventory_changed.emit()
		await get_tree().create_timer(1.2).timeout
		for view in ["back", "threequarter"]:
			if cam is ThirdPersonCamera:
				var base: float = hero.global_rotation.y if hero != null else 0.0
				cam.yaw = base + (0.0 if view == "back" else deg_to_rad(140.0))
				cam.snap_to_target()
			await get_tree().create_timer(0.6).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/ingame_%s_%s.png" % [out_dir, tier, view])
			print("SHOT ", tier, " ", view, " wings=", ItemData.name_of(tiers[tier]))
	get_tree().quit()
