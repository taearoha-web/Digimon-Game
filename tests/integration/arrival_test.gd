extends Node
## Coming into a map through a portal: the hero stands on the map's side of it, well clear of
## every portal and of anything solid, walks on into the map without being sent back, and a
## thumb still on the stick does nothing while the portals rest (Zone.ARRIVAL_REST). Walking
## into the portal afterwards travels, once.
## Run a share of the maps with -- PART OF (0 3, 1 3, 2 3).

var failures := 0
var checks := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func _zone(id: StringName, from: String) -> Zone:
	Game.current_zone = id
	Game.profile["spawn_override"] = from
	var zone := Zone.new()
	zone.zone_id = id
	add_child(zone)
	while not zone.is_built:
		await get_tree().process_frame
	return zone


## The nearest a straight walk from a to b comes to p.
func _passes(a: Vector3, b: Vector3, p: Vector3) -> float:
	return Geometry3D.get_closest_point_to_segment(_flat(p), _flat(a), _flat(b)).distance_to(_flat(p))


func _solid_at(zone: Zone, at: Vector3) -> String:
	var shape := CapsuleShape3D.new()
	shape.radius = 0.45
	shape.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform.origin = at + Vector3(0, 1.1, 0)
	q.exclude = [zone.hero.get_rid()]
	for hit in zone.get_world_3d().direct_space_state.intersect_shape(q):
		if hit.collider is StaticBody3D:
			return str((hit.collider as Node).get_path())
	return ""


func _check_map(id: StringName, froms: Array) -> void:
	var zone := await _zone(id, String(froms[0]))
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(_flat(zone.hero.global_position).distance_to(_flat(zone._spawn_for(String(froms[0])))) < 1.0, "%s: the hero appears at its arrival spot" % id)
	for portal in zone.portals:
		var at := zone._spawn_for(String(portal.to))
		for other in zone.portals:
			var d := _flat(at).distance_to(_flat(other.pos))
			check(d >= Zone.PORTAL_REACH + 2.0, "%s from %s: %.1f m clear of the portal to %s" % [id, portal.to, d, other.to])
			var near := _passes(at, JapanVillage.START if zone.is_town else Vector3.ZERO, other.pos)
			check(near >= Zone.PORTAL_REACH + 1.0, "%s from %s: the way into the map keeps off the portal to %s (%.1f m)" % [id, portal.to, other.to, near])
		var solid := _solid_at(zone, at)
		check(solid == "", "%s from %s: nothing solid where the hero appears (%s)" % [id, portal.to, solid])
	zone.queue_free()
	await get_tree().process_frame


func _walk_village() -> void:
	var zone := await _zone(&"town", "meadow")
	var trips: Array[StringName] = []
	zone.travel_requested.connect(func(to: StringName): trips.append(to))
	var gate := _flat(zone.portals[0].pos)
	check(zone.hero.global_position.z < JapanVillage.GATE.z - 4.0, "the hero appears inside the village gate (z %.1f)" % zone.hero.global_position.z)
	check(cos(zone.hero.facing()) < -0.9, "and faces the village")
	# Straight on into the village.
	var from := zone.hero.global_position
	zone.hero.move_input = Vector2(0, -1)
	for i in 240:
		await get_tree().physics_frame
	check(zone.hero.global_position.z < from.z - 5.0, "it walks on into the village (z %.1f -> %.1f)" % [from.z, zone.hero.global_position.z])
	check(trips.is_empty(), "and is not sent back to the meadow")
	# On the portal right after an arrival: nothing until the rest is over.
	zone.hero.move_input = Vector2.ZERO
	zone._portal_rest = Zone.ARRIVAL_REST
	zone.hero.global_position = gate + Vector3(0, 0.2, 0)
	for i in 20:
		zone._check_portals(0.1)
	check(trips.is_empty(), "the portal rests for %.0f s after an arrival" % Zone.ARRIVAL_REST)
	for i in 16:
		zone._check_portals(0.1)
	check(trips.size() == 1 and trips[0] == &"meadow", "then it takes the hero to the meadow, once (%s)" % [trips])
	zone.queue_free()


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.ticking = false
	Game.new_profile(&"warrior", "Arrival QA", FaceKit.default_look())
	Game.profile.level = 100
	var args := OS.get_cmdline_user_args()
	var part := int(args[0]) if args.size() > 1 else 0
	var of := int(args[1]) if args.size() > 1 else 1
	var maps: Array = []
	for id in ZoneData.ZONES:
		var data := ZoneData.get_zone(id)
		if String(data.get("scene", "")) == "field" and not data.get("raid", false) and not data.get("dungeon", false) and not data.get("tower", false) and data.has("prev"):
			maps.append([id, [data.prev]])
	maps.append([&"town", [&"meadow"]])
	for k in maps.size():
		if k % of == part:
			await _check_map(maps[k][0], maps[k][1])
	if part == 0:
		await _walk_village()
	print("ARRIVAL: %s | %d maps of %d, %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", ceili((maps.size() - part) / float(of)), maps.size(), checks, failures])
	get_tree().quit(1 if failures else 0)
