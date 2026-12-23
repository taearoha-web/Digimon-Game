extends Node3D
## ดาบเหินฟ้า's breaking ground (combat/ascend_ult/_quake_kit.gd): each burst over time from
## the game's own camera (58 degrees, looking down 24, its farthest distance), a hero in the
## middle and foes round it for scale, on a noon meadow or on dark ground at night.
##   xvfb-run godot --rendering-driver opengl3 --path . res://tests/tools/quake_sheet.tscn -- OUT.jpg bright|dark [burst,burst] [distance[:down]] [columns] [quality] [moment,moment]
## Also prints each burst's triangles and draws.
const Kit := preload("res://combat/ascend_ult/_quake_kit.gd")
const TILE := Vector2i(480, 270)
## burst: [seconds, the moments shown]
const SHOTS := {
	"eruption": [2.6, [0.06, 0.14, 0.28, 0.5, 0.85, 1.4, 2.0, 2.4]],
	"blast": [1.2, [0.03, 0.08, 0.14, 0.2, 0.28, 0.38, 0.52, 0.7]],
	"crater": [3.0, [0.08, 0.16, 0.3, 0.55, 0.9, 1.5, 2.2, 2.75]],
	"both": [3.0, [0.05, 0.12, 0.22, 0.35, 0.55, 0.9, 1.5, 2.6]],
	"slash_ring": [1.2, [0.05, 0.12, 0.2, 0.32, 0.5, 0.7, 0.9, 1.05]],
}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0]
	var dark := args.size() > 1 and args[1] == "dark"
	var only: PackedStringArray = args[2].split(",") if args.size() > 2 and args[2] != "all" else PackedStringArray(["eruption", "blast", "crater", "slash_ring"])
	var view: PackedStringArray = args[3].split(":") if args.size() > 3 else PackedStringArray(["10"])
	var far := float(view[0])
	var down := float(view[1]) if view.size() > 1 else 24.0
	var cols := int(args[4]) if args.size() > 4 else 4
	Game.set_process(false)
	GameSettings.load_settings()
	GameSettings.quality = int(args[5]) if args.size() > 5 else 2
	get_window().size = TILE * 2
	get_window().content_scale_size = TILE * 2
	_stage(dark)
	var cam := Camera3D.new()
	cam.fov = 58.0
	add_child(cam)
	cam.position = Vector3(0, 1.15, 0) + Vector3(0, sin(deg_to_rad(down)), cos(deg_to_rad(down))) * far
	cam.rotation.x = deg_to_rad(-down)
	cam.make_current()
	for i in 6:
		await get_tree().process_frame
	var tiles: Array[Image] = []
	for kind in only:
		var plan: Array = SHOTS[kind]
		var nodes: Array = _cast(kind, plan[0])
		var tris := 0
		var draws := 0
		for node: Node3D in nodes:
			node.set_process(false)
			for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
				var n: int = mi.mesh.surface_get_array_len(0) / 3
				print("  %s/%s %d triangles" % [node.name, mi.name, n])
				tris += n
				draws += 1
		print("BURST %s: %d triangles, %d draws" % [kind, tris, draws])
		var moments: Array = plan[1]
		if args.size() > 6:
			moments = Array(args[6].split(",")).map(func(x): return float(x))
		for t: float in moments:
			for node: Node3D in nodes:
				node.show_at(t)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(TILE.x * 4 / cols, TILE.y * 4 / cols, Image.INTERPOLATE_LANCZOS)
			tiles.append(img)
		for node: Node3D in nodes:
			node.queue_free()
		await get_tree().process_frame
	var size := tiles[0].get_size()
	var rows := int(ceil(float(tiles.size()) / cols))
	var sheet := Image.create(size.x * cols, size.y * rows, false, Image.FORMAT_RGB8)
	for i in tiles.size():
		sheet.blit_rect(tiles[i], Rect2i(Vector2i.ZERO, size), Vector2i((i % cols) * size.x, (i / cols) * size.y))
	print("SHEET ", out, " ", sheet.save_jpg(out, 0.92) if out.ends_with("jpg") else sheet.save_png(out))
	get_tree().quit()


func _cast(kind: String, seconds: float) -> Array:
	match kind:
		"eruption": return [Kit.eruption(self, 10.0, seconds, 3)]
		"blast": return [Kit.blast(self, 10.0, seconds, 3)]
		"crater": return [Kit.crater(self, 10.0, seconds, 3)]
		"both": return [Kit.blast(self, 10.0, 1.3, 3), Kit.crater(self, 10.0, seconds, 3)]
	return [Kit.slash_ring(self, 2.6, seconds, 0.4)]


func _stage(dark: bool) -> void:
	if dark:
		Scenery.environment(self, Color("161c34"), Color("222c48"), Color("6c7cb0"), Color("7f92c8"))
	else:
		Scenery.environment(self, Color("6db4e8"), Color("cfe6ee"), Color("e2f0f5"), Color("fff0d0"))
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = MeshKit.toon(Color("4a5472") if dark else Color("86b955"))
	add_child(ground)
	var hero := HeroVisual.new()
	add_child(hero)
	hero.setup(&"warrior", "", true, {}, FaceKit.default_look())
	hero.rotation.y = PI
	for p: Vector3 in [Vector3(3.2, 0, -2.4), Vector3(-3.6, 0, -1.6), Vector3(1.2, 0, -6.0), Vector3(-6.0, 0, 1.5)]:
		var foe := MeshInstance3D.new()
		var body := CapsuleMesh.new()
		body.radius = 0.45
		body.height = 1.7
		foe.mesh = body
		foe.material_override = MeshKit.toon(Color("b04a5a"))
		foe.position = p + Vector3.UP * 0.85
		add_child(foe)
