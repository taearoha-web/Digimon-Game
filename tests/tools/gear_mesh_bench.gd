extends Node
## Every class's endgame clothes and arms built from nothing: how long, and a hash of the
## meshes (the same hash from two trees: the same triangles).
func _ready() -> void:
	Game.set_process(false)
	await get_tree().create_timer(0.5).timeout
	var all := 0
	var h := 0
	var tris := 0
	var worst := {}
	for cls in ClassData.IDS:
		for tier in [Regalia.CHATUR, Regalia.HEAVEN] if Regalia.wears(String(cls)) else []:
			for part in ["chest", "belt", "pauldron", "helm", "boots", "amulet", "ring", "shoe"]:
				if part == "shoe" and not Regalia.art(String(cls)).get_script_constant_map().has("SHOES"):
					continue
				var t0 := Time.get_ticks_usec()
				var n := Regalia.piece(String(cls), part, Regalia.plain_palette(3), tier, 1.0)
				all += Time.get_ticks_usec() - t0
				n.free()
		var looks := [ItemLook.weapon_look(ChaturGear.item(String(cls), "weapon"), StringName(ClassData.get_class_data(cls).weapon_kind))]
		var other: String = {&"warrior": "shield", &"priest": "book", &"summoner": "tome", &"assassin": "dagger"}.get(cls, "")
		if other != "":
			looks.append("%s_%s_%s" % [ChaturGear.KEY, other, cls])
		for look in looks:
			var t0 := Time.get_ticks_usec()
			var n := ChaturGearArt.build(String(look))
			var us := Time.get_ticks_usec() - t0
			worst[look] = us / 1000
			all += us
			n.free()
	for key in StarGearArt._cache:
		var m: ArrayMesh = StarGearArt._cache[key]
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s)
			h = hash([h, key, s, a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_COLOR], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_INDEX]])
			tris += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	print("GEAR %d meshes, %d triangles, %.0f ms in all, hash %d, arms %s" % [StarGearArt._cache.size(), tris, all / 1000.0, h, worst])
	get_tree().quit()
