extends Node
## The town's plan holds together: every villager, stall, gate, quarter and sight can be
## walked to from the start by TownPlan.route without crossing anything solid (by the plan's
## own solids and by the physics), nobody stands in a wall, the town map (TownGuide) names
## everything that is there and its "ไปทันที" sets the hero down on free ground, "เดินไป"
## arrives, and villagers far from the camera are not drawn.
## godot --headless --path . res://tests/integration/town_plan_test.tscn
const LAYOUTS := [1, 206, 4851753353769316937]
## Walked for real: across the town and round its corners.
const WALKS := ["skill", "maze", "guildwar", "at_lake", "warp"]

var failures: Array[String] = []
var checks := 0
var zone: Zone


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _town(layout: int) -> void:
	Game.current_zone = &"town"
	zone = Zone.new()
	zone.zone_id = &"town"
	zone.layout_seed = layout
	add_child(zone)
	for i in 3:
		await get_tree().physics_frame


func _drop() -> void:
	zone.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## Everything somebody goes to in the town: [its name, the spot].
func _goals() -> Array:
	var out: Array = [["the arrival", TownPlan.ARRIVAL], ["the gate", TownPlan.GATE], ["the board", TownPlan.NOTICE], ["the warp crystal", TownPlan.WARP]]
	for npc in zone.npcs:
		out.append([npc.role, npc.global_position])
	for p in zone.portals:
		out.append(["portal to %s" % p.to, p.pos])
	for k in TownPlan.STALLS.size():
		out.append(["stall %d" % k, TownPlan.STALLS[k]])
	for d in TownPlan.DISTRICTS:
		out.append(["quarter " + d.id, d.spot])
	for k in TownPlan.SIGHTS.size():
		for salt in 10:
			out.append(["sight %d (%d)" % [k, salt], TownPlan.sight_spot(k, salt)])
	for p in TownGuide.places():
		out.append(["map place " + p.id, TownPlan.free_near(p.stand)])
	return out


## What of the world stands in the way of a body walking from `a` to `b` ("" nothing).
func _hit(a: Vector3, b: Vector3) -> String:
	var q := PhysicsShapeQueryParameters3D.new()
	var body := CapsuleShape3D.new()
	body.radius = 0.35
	body.height = 1.2
	q.shape = body
	q.collision_mask = 1
	q.transform = Transform3D(Basis(), Vector3(a.x, 0.9, a.z))
	q.motion = Vector3(b.x - a.x, 0, b.z - a.z)
	var space := zone.get_world_3d().direct_space_state
	var free: PackedFloat32Array = space.cast_motion(q)
	if free[0] >= 1.0:
		return ""
	q.transform.origin += q.motion * free[1]
	q.motion = Vector3.ZERO
	var found := space.intersect_shape(q, 1)
	return "%s at (%.1f, %.1f)" % [found[0].collider.name if not found.is_empty() else "something", q.transform.origin.x, q.transform.origin.z]


func _inside(at: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.35
	q.shape = ball
	q.transform = Transform3D(Basis(), Vector3(at.x, 1.0, at.z))
	q.collision_mask = 1
	return not zone.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _every_place_is_reached(layout: int) -> void:
	var cost := 0
	var looks := 0
	for goal in _goals():
		var to: Vector3 = goal[1]
		to.y = 0.0
		for from: Vector3 in [TownPlan.START, TownPlan.ARRIVAL]:
			if from.distance_to(to) < 0.5:
				continue
			var t0 := Time.get_ticks_usec()
			var way := TownPlan.route(from, to)
			cost += Time.get_ticks_usec() - t0
			looks += 1
			var here := from
			var length := 0.0
			var bad := ""
			for k in way.size():
				if TownPlan.blocked(Vector2(here.x, here.z), Vector2(way[k].x, way[k].z)):
					bad = "the plan blocks leg %d" % k
				# The last step is up to it (a stall, the board and a gate stand on their own spot).
				var end: Vector3 = way[k]
				if k == way.size() - 1:
					end = here.move_toward(end, maxf(0.0, here.distance_to(end) - 1.7))
				var met := _hit(here, end)
				if met != "":
					bad = "%s in the way on leg %d" % [met, k]
				length += here.distance_to(way[k])
				here = way[k]
			check(bad == "" and way[-1].distance_to(to) < 0.01, "layout %d: %s is walked to from %s without crossing anything (%s)" % [layout, goal[0], from, bad])
			check(length < from.distance_to(to) * 1.5 + 25.0, "layout %d: %s is no great detour (%.0f m for %.0f)" % [layout, goal[0], length, from.distance_to(to)])
	print("  %d ways looked up, %.2f ms each" % [looks, cost / 1000.0 / maxi(looks, 1)])


func _nobody_stands_in_a_wall(layout: int) -> void:
	for npc in zone.npcs:
		if npc.visual == null:
			continue
		var at := Vector2(npc.global_position.x, npc.global_position.z)
		check(not TownPlan._inside(at, 0.3) and not _inside(npc.global_position), "layout %d: %s stands clear of every wall" % [layout, npc.role])
		var ahead := npc.global_position + Vector3(sin(npc.visual.rotation.y), 0, cos(npc.visual.rotation.y)) * 2.2
		check(not _inside(ahead), "layout %d: there is room to stand before %s" % [layout, npc.role])
	for k in TownPlan.STALLS.size():
		check(not TownPlan._inside(Vector2(TownPlan.STALLS[k].x, TownPlan.STALLS[k].z), 0.3) and not _inside(TownPlan.STALLS[k]), "layout %d: stall %d is free ground" % [layout, k])


## The town map knows everything there is, under true names.
func _the_guide_is_true() -> void:
	var roles := {}
	for p in TownGuide.places():
		roles[p.id] = p
		check(String(p.name) != "" and String(p.title) != "" and String(p["for"]) != "", "%s has its words" % p.id)
		check(TownPlan.district(String(p.district)).size() > 0, "%s is in a quarter" % p.id)
	for npc in zone.npcs:
		var id := "sage" if npc.role == AscensionData.ROLE else String(npc.role)
		if npc is NoticeBoard:
			id = "daily"
		check(roles.has(id), "the map has %s" % npc.role)
		if roles.has(id):
			check((roles[id].at as Vector3).distance_to(npc.global_position) < 0.6, "%s is where the map has it" % npc.role)
			check(String(roles[id].title) == npc.display_name or npc is NoticeBoard or id == "warp", "the map calls %s by its name (%s / %s)" % [npc.role, roles[id].title, npc.display_name])
	for d in TownPlan.DISTRICTS:
		check(roles.has(TownGuide.VIEW + d.id), "the map has the quarter " + String(d.name))
	for p in TownGuide.places():
		for said in TownGuide.answers("town:" + String(p.id)):
			check(String(said).length() <= ChatGuide.MAX and (String(said).contains(String(p.title)) or String(said).contains(String(p.name))), "the answer about %s fits and names it (%s)" % [p.id, said])
	# What faces whom.
	for pair in [["hall_door", Vector3.ZERO], ["daily", TownPlan.START]]:
		for npc in zone.npcs:
			var id := "daily" if npc is NoticeBoard else String(npc.role)
			if id == pair[0]:
				var front := npc.global_basis.z
				check(front.angle_to(((pair[1] as Vector3) - npc.global_position) * Vector3(1, 0, 1)) < 0.35, "%s looks at %s" % [id, pair[1]])


func _jumps_land_free() -> void:
	for p in TownGuide.places():
		zone.jump_to(p.stand, p.look)
		await get_tree().physics_frame
		var at := zone.hero.global_position
		check(not _inside(at) and not TownPlan._inside(Vector2(at.x, at.z), 0.3), "the hero lands on free ground at %s %s" % [p.id, at])
		check(at.distance_to(p.stand) < 4.0, "%s: it lands where the map says (%.1f m off)" % [p.id, at.distance_to(p.stand)])
		check(zone.camera_rig.global_position.distance_to(at) < 12.0, "%s: the camera is there at once" % p.id)
		if p.kind == "npc" and p.id != "gate":
			check(at.distance_to(p.at) < Npc.RADIUS + 1.2, "%s: near enough to talk (%.1f m)" % [p.id, at.distance_to(p.at)])
			var look: Vector3 = (p.at as Vector3) - at
			check(absf(angle_difference(zone.hero.facing(), atan2(look.x, look.z))) < 0.3, "%s: the hero looks at it" % p.id)


func _far_villagers_are_not_drawn() -> void:
	for spot: Vector3 in [TownPlan.START, TownPlan.ARRIVAL, Vector3(74, 0, 0), Vector3(-78, 0, 0)]:
		zone.jump_to(spot)
		for i in 60:
			await get_tree().physics_frame
		var camera := get_viewport().get_camera_3d().global_position
		var hidden := 0
		for npc in zone.npcs:
			if npc.visual == null:
				check(npc.visible, "%s (no body) stays" % npc.role)
				continue
			var far := npc.global_position.distance_to(camera)
			if far > Zone.NPC_VIEW + 0.5:
				hidden += 1
				check(not npc.is_visible_in_tree() and not npc.can_process(), "%s %.0f m away is not drawn and does nothing" % [npc.role, far])
			elif far < Zone.NPC_VIEW - Zone.NPC_BACK - 0.5:
				check(npc.is_visible_in_tree() and npc.can_process(), "%s %.0f m away is there" % [npc.role, far])
		print("  at %s: %d of %d villagers are not drawn" % [spot, hidden, zone.npcs.size()])
		check(hidden >= 6, "at %s most of the far villagers rest (%d)" % [spot, hidden])


func _the_walk_arrives() -> void:
	Engine.time_scale = 4.0
	zone.jump_to(TownPlan.START)
	for id in WALKS:
		var p := TownGuide.place(id)
		var goal := TownPlan.free_near(p.stand)
		var far := TownPlan.walk_length(zone.hero.global_position, goal)
		var ended := [-1]
		zone.hero.walk_ended.connect(func(ok: bool) -> void: ended[0] = 1 if ok else 0, CONNECT_ONE_SHOT)
		zone.hero.walk_to(goal, String(p.title), p.look)
		var seen_arrow := false
		var frames := 0
		while ended[0] < 0 and frames < 6000:
			await get_tree().physics_frame
			frames += 1
			seen_arrow = seen_arrow or (zone.walk_arrow != null and zone.walk_arrow.visible)
		var took := frames / 60.0
		check(ended[0] == 1 and zone.hero.global_position.distance_to(goal) < 1.0, "the hero walks to %s (%.0f m) by itself (%.0f s, ended %d at %s)" % [id, far, took, ended[0], zone.hero.global_position])
		check(seen_arrow, "the arrow went ahead of it to %s" % id)
		check(took < far / 5.4 * 1.35 + 4.0, "%s: without dawdling (%.0f m in %.0f s)" % [id, far, took])
	zone.hero.walk_to(TownPlan.ARRIVAL, "")
	for i in 20:
		await get_tree().physics_frame
	zone.hero.stop_walk()
	var at := zone.hero.global_position
	for i in 30:
		await get_tree().physics_frame
	check(zone.hero.global_position.distance_to(at) < 1.0 and not zone.walk_arrow.visible, "stopped, it stands and the arrow is gone")
	Engine.time_scale = 1.0


func _ready() -> void:
	Game.set_process(false)
	Game.new_profile(&"warrior", "Planner")
	for layout: int in LAYOUTS:
		await _town(layout)
		check(zone.is_built and TownPlan.solids.size() > 20, "layout %d: the town is built and its solids are known (%d)" % [layout, TownPlan.solids.size()])
		_every_place_is_reached(layout)
		_nobody_stands_in_a_wall(layout)
		if layout == LAYOUTS[0]:
			_the_guide_is_true()
			await _jumps_land_free()
			await _far_villagers_are_not_drawn()
			await _the_walk_arrives()
		await _drop()
	print("town_plan_test: %d checks, %d failures" % [checks, failures.size()])
	if failures.is_empty():
		print("PASS")
	get_tree().quit(1 if failures.size() > 0 else 0)
