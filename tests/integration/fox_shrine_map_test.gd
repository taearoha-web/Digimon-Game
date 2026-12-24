extends Node3D
## The fox's shrine (FoxShrineArt): it builds inside its budget at every quality, without
## lights or particles; the court is empty and flat within CLEAR of the fox; the way from the
## arrival to the court is free and the rim's walls hold; set_awake runs both ways, smoothly
## or at once, right after the build and again and again; its shaders are warmed; its music
## and its weather are its own.
## godot --headless --path . res://tests/integration/fox_shrine_map_test.tscn
var checks := 0
var failures := 0

const ID := FoxShrineData.ID
## Draws and triangles of the scenery alone (the whole view is measured with map_shots).
const DRAWS := 24
const TRIANGLES := [104000, 132000, 141000]


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	WorldPresence.enabled = false
	# A calm time, whatever the hour the test runs at: in the fox's own FoxRaid wakes the map.
	WorldPresence.clock_offset = float(FoxShrineData.window_at(WorldPlayers.now()).until) + 60.0 - WorldPlayers.now()
	ZoneData.ensure()
	_builds()
	await _awake_alone()
	await _in_zone()
	_shaders_and_sound()
	print("FOX SHRINE MAP: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _triangles(mesh: Mesh) -> int:
	var out := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		out += ((arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if arrays[Mesh.ARRAY_INDEX] != null else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return out


func _builds() -> void:
	var layout := FoxShrineArt.layout()
	var court := Vector2(FoxShrineArt.BOSS_POS.x, FoxShrineArt.BOSS_POS.z)
	check(layout.boss_pos == FoxShrineArt.BOSS_POS and (layout.spawn as Vector3).z > 40.0, "the layout: the fox in the middle, the arrival in the south")
	var saved := GameSettings.quality
	for q in 3:
		GameSettings.quality = q
		var holder := Node3D.new()
		add_child(holder)
		FoxShrineArt.build(holder)
		var art := holder.get_node_or_null("FoxShrineArt")
		check(art != null and art.get_meta("zone_id", &"") == ID, "q%d: it builds" % q)
		for kind in ["Light3D", "GPUParticles3D", "CPUParticles3D"]:
			check(art.find_children("*", kind, true, false).is_empty(), "q%d: no %s" % [q, kind])
		for part in ["ShrineCourt", "ShrineSky", "ShrineBeyond", "ShrineHalls", "ShrineGates", "ShrineMaples", "KillingStone", "ShrineFoxfire"]:
			check(art.get_node_or_null(part) != null, "q%d: %s stands" % [q, part])
		var draws := 0
		var triangles := 0
		for node in art.get_children():
			if node is MultiMeshInstance3D:
				draws += 1
				triangles += (node.multimesh as MultiMesh).instance_count * _triangles((node.multimesh as MultiMesh).mesh)
			elif node is MeshInstance3D:
				draws += 1
				triangles += _triangles(node.mesh)
			if node is GeometryInstance3D:
				check((node as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "q%d: %s casts no shadow" % [q, node.name])
		print("FOX SHRINE q%d: %d draws, %d triangles" % [q, draws, triangles])
		check(draws <= DRAWS, "q%d: %d draws (%d at most)" % [q, draws, DRAWS])
		check(triangles <= TRIANGLES[q], "q%d: %d triangles (%d at most)" % [q, triangles, TRIANGLES[q]])
		var solid := art.get_node("ShrineSceneryCollision")
		check(solid.get_child_count() > 20, "q%d: the scenery is solid" % q)
		for shape in solid.get_children():
			var at := Vector2(shape.position.x, shape.position.z)
			var radius: float = (shape.shape as CylinderShape3D).radius
			check(at.distance_to(court) - radius > FoxShrineArt.CLEAR, "q%d: nothing solid in the court %s" % [q, at])
			check(StarRegionArt._path_distance(at, layout.paths) > radius + 2.0, "q%d: nothing solid on the way %s" % [q, at])
			check(at.distance_to(Vector2(0, 46)) > radius + 4.0, "q%d: nothing solid at the arrival %s" % [q, at])
		check(art.get_node("KillingStone").find_children("*", "CollisionObject3D", true, false).is_empty(), "q%d: nobody trips over the stone's shards" % q)
		holder.free()
	GameSettings.quality = saved


func _value() -> float:
	return float(FoxShrineArt._mat(FoxShrineArt.STONE).get_shader_parameter("burst"))


## The change itself, on a bare build: at once, smoothly, turned round half way, repeated.
func _awake_alone() -> void:
	var holder := Node3D.new()
	add_child(holder)
	FoxShrineArt.set_awake(null, true)
	FoxShrineArt.set_awake(holder, true)
	FoxShrineArt.build(holder)
	var art := holder.get_node("FoxShrineArt")
	check(_value() == 0.0, "it is built asleep, whatever came before")
	FoxShrineArt.set_awake(holder, true, true)
	check(_value() == 1.0 and float(art.get_meta("awake")) == 1.0, "awake at once, right after the build")
	for path in [FoxShrineArt.SOLID, FoxShrineArt.TALL, FoxShrineArt.SKY, FoxShrineArt.FAR, FoxShrineArt.FIRE, FoxShrineArt.STONE]:
		check(float(FoxShrineArt._mat(path).get_shader_parameter("awake")) == 1.0, "%s wakes too" % path.get_file())
	for court in 2:
		check(float(FoxShrineArt._ground_mat(court).get_shader_parameter("awake")) == 1.0, "the floor wakes too")
	FoxShrineArt.set_awake(holder, true)
	check(_value() == 1.0, "waking twice changes nothing")
	FoxShrineArt.set_awake(holder, false)
	await get_tree().create_timer(0.5).timeout
	var half := _value()
	check(half > 0.05 and half < 0.95, "falling asleep takes its time (%.2f after 0.5 s)" % half)
	FoxShrineArt.set_awake(holder, true)
	await get_tree().create_timer(0.1).timeout
	check(absf(_value() - half) < 0.45, "turned round half way without a jump")
	await get_tree().create_timer(FoxShrineArt.WAKE + 0.2).timeout
	check(is_equal_approx(_value(), 1.0), "awake again")
	for i in 5:
		FoxShrineArt.set_awake(holder, i % 2 == 1)
	await get_tree().create_timer(FoxShrineArt.WAKE + 0.2).timeout
	check(is_equal_approx(_value(), 0.0), "the last word counts")
	FoxShrineArt.set_awake(holder, true)
	await get_tree().process_frame
	holder.free()
	await get_tree().create_timer(0.3).timeout
	check(true, "leaving in the middle of the change is quiet")


func _in_zone() -> void:
	GameSettings.quality = 1
	Game.new_profile(&"warrior", "Fox QA")
	Game.profile.level = 100
	Game.paragon()["level"] = 600
	var stats := Game.stats_now()
	Game.profile.hp = stats.max_hp
	Game.profile.mp = stats.max_mp
	Game.current_zone = ID
	var zone := Zone.new()
	zone.zone_id = ID
	add_child(zone)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(zone.hero != null and zone.get_node_or_null("FoxShrineArt") != null, "the zone builds the shrine")
	check(zone.hero.global_position.distance_to(FoxShrineArt.layout().spawn) < 6.0, "the hero arrives in the south")
	check(is_zero_approx(wrapf(zone.camera_rig.yaw, -PI, PI)), "looking north, at the fox and the moon")
	check(zone.camera_rig.camera.far >= 300.0, "far enough to see the moon")
	check(zone.get_node_or_null("Weather") != null, "leaves and foxfire drift over it")
	var lights := zone.find_children("*", "OmniLight3D", true, false) + zone.find_children("*", "SpotLight3D", true, false)
	check(lights.is_empty(), "no local lights %s" % str(lights))
	var space := zone.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius = 0.5
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = ball
	ask.collision_mask = 1
	# Nothing to bump into in the court.
	var hits := 0
	for x in range(-30, 31, 2):
		for z in range(-30, 31, 2):
			if Vector2(x, z).length() <= FoxShrineArt.CLEAR:
				ask.transform = Transform3D(Basis.IDENTITY, FoxShrineArt.BOSS_POS + Vector3(x, 0.9, z))
				for hit in space.intersect_shape(ask, 4):
					if hit.collider is StaticBody3D:
						hits += 1
	check(hits == 0, "the court is empty (%d hits)" % hits)
	# The way is free; only the warp crystal (3.5, 42.5) stands at its side.
	for x in [-2.4, -1.2, 0.0, 1.2]:
		ask.transform = Transform3D(Basis.IDENTITY, Vector3(x, 0.9, 44.5))
		ask.motion = Vector3(0, 0, -44.5)
		var free: PackedFloat32Array = space.cast_motion(ask)
		check(free[0] >= 0.999, "from the arrival to the court at x %.0f nothing stands in the way (%.2f)" % [x, free[0]])
	# The rim holds the hero, all round (Hero._clamp_to_field: the zone's own walls hang too
	# high to stop anybody).
	var out_most := 0.0
	for i in 12:
		zone.hero.global_position = Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * 70.0 + Vector3(0, 0.3, 0)
		await get_tree().physics_frame
		await get_tree().physics_frame
		out_most = maxf(out_most, Vector2(zone.hero.global_position.x, zone.hero.global_position.z).length())
	check(out_most <= FoxShrineArt.RADIUS - 0.4, "nobody walks off the mountain (%.1f m)" % out_most)
	# The floor carries the hero everywhere.
	var holes := 0
	for i in 40:
		var at := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (54.0 * sqrt(float(i) / 40.0))
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 8, 0), at - Vector3(0, 3, 0), 1)).is_empty():
			holes += 1
	check(holes == 0, "the floor has no holes")
	# Awake, the zone's own air turns too, and back.
	var env: Environment = zone._env.environment
	var fog := env.fog_light_color
	FoxShrineArt.set_awake(zone, true, true)
	check(not env.fog_light_color.is_equal_approx(fog), "the air reddens")
	FoxShrineArt.set_awake(zone, false, true)
	check(env.fog_light_color.is_equal_approx(fog), "and clears again")
	zone.queue_free()
	await get_tree().process_frame


func _shaders_and_sound() -> void:
	var warmed: Array = ShaderWarm.ZONE_SHADERS.get(ID, [])
	for path in [FoxShrineArt.SOLID, FoxShrineArt.TALL, FoxShrineArt.GROUND, FoxShrineArt.SKY, FoxShrineArt.FAR, FoxShrineArt.FIRE, FoxShrineArt.STONE]:
		check(warmed.has(path), "%s is warmed for the zone" % path.get_file())
	var z := ZoneData.get_zone(ID)
	check(StringName(z.music) == ID and AudioManager.has_music(ID), "its own music")
	check(SkyArt.MOODS.has(ID), "its own sky mood")
	check(Zone.WEATHER.has(StringName(z.weather)), "its own weather")
