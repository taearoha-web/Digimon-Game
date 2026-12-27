class_name HallDoor
extends Npc
## The door to the guild halls at the foot of the village keep (TownPlan.GUILD_HALL):
## a marble plinth with a floating key-crystal and the four guilds' pennants. Talking to it takes a guild
## member into its own guild's hall (GuildHallData.enter_problem); anyone else is turned
## away in Thai (Main._on_npc "hall_door").


func setup(p_role: String, p_name: String, _p_class: StringName, p_title := "", _p_model := "", _p_look := {}) -> void:
	role = p_role
	display_name = p_name
	# Before the castle's own gate: a marble plinth with the halls' floating key-crystal in a
	# golden ring, and the four guilds' pennants round it.
	var k := TownKit.new()
	k.tower(Vector3.ZERO, [[0.95, 0.0], [0.95, 0.16], [0.72, 0.24], [0.5, 0.34], [0.42, 0.95], [0.62, 1.1], [0.62, 1.2], [0.0, 1.2]], TownKit.MARBLE, TownKit.PAINT)
	k.rim(Vector3(0, 1.5, 0), Basis.IDENTITY, 1.25, 1.35, 0.1, 0.1, TownKit.TRIM_GOLD)
	k.shard(Vector3(0, 2.05, 0), 0.26, 1.0, Color("7fd4ff"))
	k.light(Vector3(0, 2.05, 0), Color("9fdcff"), 1.4)
	var side := 0
	for g in WorldPlayers.GUILDS:
		var color: Color = WorldPlayers.GUILD_COLORS[g]
		var x: float = [-1.35, -0.8, 0.8, 1.35][side]
		k.post(Vector3(x, 0, -0.25), Vector3(x, 2.5, -0.25), 0.035, 0.035, TownKit.TRIM_GOLD, 6)
		k.banner(Vector3(x, 2.4, -0.2), Basis.IDENTITY, 0.4, 1.2, color)
		side += 1
	var plinth := MeshInstance3D.new()
	plinth.name = "Door"
	plinth.mesh = k.mesh()
	add_child(plinth)
	JapanKit.collider(self, Vector3(0, 0.8, 0), Vector3(1.4, 1.6, 1.0))
	var label := Label3D.new()
	label.text = p_name if p_title == "" else "%s\n%s" % [p_name, p_title]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0048
	label.font_size = 40
	label.outline_size = 12
	label.modulate = Color("fff2c0")
	label.position = Vector3(0, 3.5, 0)
	label.visibility_range_end = 22.0
	add_child(label)


func face(_point: Vector3) -> void:
	pass
