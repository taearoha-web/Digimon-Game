extends Node3D
## Draws the mounts' portraits for the menu's สัตว์ขี่ page (assets/ui/mounts/<id>.webp, 256 px, no
## background), again after a mount's look changes:
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/mount_portrait.tscn
const SIZE := 512
const OUT := "res://assets/ui/mounts"


func _ready() -> void:
	get_window().size = Vector2i(SIZE, SIZE)
	var view := SubViewport.new()
	view.size = Vector2i(SIZE, SIZE)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.64, 0.65, 0.7)
	env.environment = e
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 28, 0)
	sun.light_energy = 0.95
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	cam.current = true
	for id in MountData.ALL:
		var mount := MountVisual.new()
		view.add_child(mount)
		mount.build(id)
		(mount.get_node("BlobShadow") as Node3D).visible = false
		# Three quarters from the front, the head large: framed on what is drawn.
		cam.position = Vector3(4.0, 3.2, 7.0)
		cam.look_at(Vector3(0, 1.2, 0))
		cam.size = 8.0
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var used := view.get_texture().get_image().get_used_rect()
		# The long sky dragon is framed on its front half.
		if id == "sky_dragon":
			var h := used.size.y
			used = Rect2i(used.position, Vector2i(mini(used.size.x, int(h * 1.15)), h))
		var per := cam.size / float(SIZE)
		var off := Vector2(used.get_center()) - Vector2(SIZE, SIZE) * 0.5
		cam.position += cam.basis.x * off.x * per - cam.basis.y * off.y * per
		cam.size = float(maxi(used.size.x, used.size.y)) * per * 1.06
		# Eyes open: no portrait in the middle of a blink.
		mount.set_process(false)
		(mount._eyes[0] as Node3D).visible = true
		(mount._eyes[1] as Node3D).visible = false
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := view.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.fix_alpha_edges()
		img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		img.save_webp(ProjectSettings.globalize_path("%s/%s.webp" % [OUT, id]), true, 0.92)
		print("PORTRAIT ", id, " ", used)
		mount.free()
	get_tree().quit()
