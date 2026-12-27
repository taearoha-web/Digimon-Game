class_name NoticeBoard
extends Npc
## The daily-quest notice board on the plaza: a carved frame under a little shingle roof,
## full of pinned papers with wax seals, a lantern at its side and flowers at its feet. Talking to it opens the daily quests like a villager would.


func setup(p_role: String, p_name: String, _p_class: StringName, p_title := "", _p_model := "", _p_look := {}) -> void:
	role = p_role
	display_name = p_name
	var board := MeshInstance3D.new()
	board.name = "Board"
	var k := TownKit.new()
	_draw(k)
	board.mesh = k.mesh()
	add_child(board)
	JapanKit.collider(self, Vector3(0, 1.3, 0), Vector3(2.4, 2.6, 0.4))
	var label := Label3D.new()
	label.text = p_name if p_title == "" else "%s\n%s" % [p_name, p_title]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0048
	label.font_size = 40
	label.outline_size = 12
	label.modulate = Color("fff2c0")
	label.position = Vector3(0, 3.6, 0)
	label.visibility_range_end = 22.0
	add_child(label)


func face(_point: Vector3) -> void:
	pass


static func _draw(k: TownKit) -> void:
	const FRONT := Basis.IDENTITY
	for x in [-1.22, 1.22]:
		k.tower(Vector3(x, 0, 0), [[0.27, 0.0], [0.27, 0.2], [0.19, 0.3], [0.0, 0.3]], TownKit.MARBLE, TownKit.PAINT, 8)
		k.post(Vector3(x, 0.25, 0), Vector3(x, 2.86, 0), 0.12, 0.1, TownKit.TIMBER, 8)
		for y in [0.55, 2.2]:
			k.post(Vector3(x, y, 0), Vector3(x, y + 0.09, 0), 0.15, 0.15, TownKit.TRIM_GOLD, 8)
	# The board: dark planks in a light frame, back and front.
	k.of(TownKit.WOOD, func() -> void: k.block(Vector3(0, 1.4, 0), Vector3(2.3, 1.5, 0.1), Color("9a6a48"), TownKit.WOOD))
	for y in [0.62, 2.18]:
		k.box(Vector3(0, y, 0), Vector3(2.46, 0.13, 0.2), Color("c98f5c"))
	k.box(Vector3(0, 2.62, 0), Vector3(2.7, 0.14, 0.16), Color("c98f5c"))
	k.gable(Vector3(0, 2.5, 0), 3.1, 0.9, 0.72, TownKit.ROOFS.azure)
	k.ball(Vector3(0, 3.4, 0), Vector3.ONE * 0.2, TownKit.TRIM_GOLD)
	# Pinned papers, a little askew, each with its seal.
	var papers := [[-0.78, 1.68, 0.5, 0.62, "fff3d2", "ff6f7d", 4], [-0.2, 1.78, 0.46, 0.5, "ffe1ea", "7cc4ff", -5], [0.36, 1.66, 0.52, 0.66, "fff8e4", "ffc24d", 3],
		[0.86, 1.76, 0.4, 0.5, "dff2ff", "ff8fc0", -4], [-0.82, 1.02, 0.44, 0.44, "e6f7d8", "b48cff", -3], [-0.26, 1.08, 0.52, 0.56, "fff3d2", "5fd0a4", 5],
		[0.34, 1.0, 0.44, 0.42, "f0e6ff", "ff6f7d", -6], [0.84, 1.06, 0.42, 0.54, "fff8e4", "7cc4ff", 4]]
	for side in [1.0, -1.0]:
		for p in papers:
			var turn := (Basis(Vector3.UP, PI) if side < 0.0 else FRONT) * Basis(Vector3.BACK, deg_to_rad(p[6]))
			var at := Vector3(p[0] * side, p[1], 0.068 * side)
			var ahead := Vector3(0, 0, 0.012 * side)
			k.box(at, Vector3(p[2], p[3], 0.016), Color(p[4]), turn, 0.08)
			for line in 3:
				k.box(at + ahead + turn * Vector3(0, p[3] * (0.12 - 0.17 * line), 0), Vector3(p[2] * (0.7 if line < 2 else 0.42), 0.035, 0.012), Color("b79a86"), turn, 0.0)
			k.ball(at + turn * Vector3(0, p[3] * 0.4, 0.02), Vector3(0.1, 0.1, 0.06), Color(p[5]), Color(0, 0, 0, 0), 7, 4)
	# A lantern on a bracket, flower tubs at the feet.
	k.tube([Vector3(1.3, 2.3, 0), Vector3(1.55, 2.5, 0), Vector3(1.72, 2.38, 0)], [0.035, 0.035, 0.03], TownKit.TRIM_GOLD, 5)
	k.lantern(Vector3(1.72, 2.36, 0), TownKit.WARM_LIGHT, 0.9)
	for x in [-1.22, 1.22]:
		k.flower_bed(Vector3(x, 0.02, 0.36), 0.42, [Color("ff8fb4"), Color("ffd45e"), Color("fff6ee")], int(x * 10.0))
