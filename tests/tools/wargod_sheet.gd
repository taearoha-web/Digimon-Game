extends Node3D
## The Lancer's war god alone (combat/chatur_ult/_war_god_figure.gd) on a bare green field:
## one picture per view / pose, and what the figure costs to draw.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --audio-driver Dummy \
##     --fixed-fps 30 --path . res://tests/tools/wargod_sheet.tscn -- OUT_DIR [SHOT,SHOT...] [lean]
## A shot is VIEW:POSE; VIEW front back side quarter field fieldback fieldside face top,
## POSE guard walk or any key pose of the figure (hit0 .. release), or glass / build0.5 / shade.
const Figure := preload("res://combat/chatur_ult/_war_god_figure.gd")
const VIEWS := {
	"front": [0.0, 6.0, 17.0, 3.9], "back": [180.0, 6.0, 17.0, 3.9], "side": [90.0, 6.0, 17.0, 3.9], "quarter": [35.0, 12.0, 16.0, 3.9],
	"quarterback": [145.0, 16.0, 16.0, 3.9],
	"field": [0.0, 47.0, 27.0, 2.5], "fieldback": [180.0, 47.0, 27.0, 2.5], "fieldside": [90.0, 47.0, 27.0, 2.5], "fieldquarter": [215.0, 47.0, 27.0, 2.5],
	"face": [14.0, 4.0, 4.6, 5.9], "chest": [20.0, 8.0, 6.5, 4.6], "top": [180.0, 25.0, 9.0, 5.4]}
var figure: Node3D
var cam: Camera3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var shots := args[1].split(",") if args.size() > 1 else PackedStringArray(["front:guard", "back:guard", "side:guard", "field:guard"])
	var lean := args.has("lean")
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	Scenery.environment(self, Color("6db4ec"), Color("bfe6ff"), Color("ffffff"), Color("fff2d8"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("5f9a48"))
	add_child(ground)
	cam = Camera3D.new()
	cam.fov = 40.0
	add_child(cam)
	cam.make_current()
	var man := HeroVisual.new()
	add_child(man)
	man.setup(&"lancer")
	man.position = Vector3(3.6, 0, 1.0)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var tris := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var t0 := Time.get_ticks_usec()
	figure = Figure.new()
	add_child(figure)
	figure.setup(not lean, not lean)
	print("sculpted in %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var n := 0
	for shot in shots:
		var part := shot.split(":")
		var v: Array = VIEWS[part[0]]
		var how := Basis.from_euler(Vector3(-deg_to_rad(v[1]), deg_to_rad(v[0]), 0))
		cam.transform = Transform3D(how, Vector3(0, v[3], 0) + how * Vector3(0, 0, v[2]))
		figure.windows.clear()
		figure.build = 1.0
		figure.speed = 0.0
		figure.wind = Vector3(0, 0, -0.25)
		figure._t = -1.0
		var key := part[1] if part.size() > 1 else "guard"
		var skin: Material = figure._hull.material_override
		if key == "shade":
			# Its outline alone, all ink.
			figure._hull.material_override = figure._ink
			figure._flare.visible = false
			figure.tick(0.2)
		elif key == "walk":
			figure.speed = 6.0
			for i in 26:
				figure.tick(0.033)
		elif key == "glass":
			figure.windows.assign([Vector4(0.5, 0.42, 0.09, 1.0)])
			figure.tick(0.5)
		elif key.begins_with("build"):
			figure.build = float(key.substr(5))
			figure.tick(0.5)
		else:
			figure._now = Figure.pose(key).duplicate()
			figure._from = figure._now
			figure._keys = [[99.0, key, 1.0]]
			figure._t = 0.0
			figure.age += 0.4
			figure.tick(0.0)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var png := get_viewport().get_texture().get_image()
		png.save_png("%s/%02d_%s_%s.png" % [out, n, part[0], key])
		n += 1
		figure._hull.material_override = skin
		figure._flare.visible = true
	print("draws +%d tris +%d (outline counted)" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)) - draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) - tris])
	var t := Time.get_ticks_usec()
	for i in 200:
		figure.tick(0.016)
	print("tick %.0f us" % ((Time.get_ticks_usec() - t) / 200.0))
	get_tree().quit()
