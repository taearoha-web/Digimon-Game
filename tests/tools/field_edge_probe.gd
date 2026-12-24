extends Node
## Every map's ground, measured once it stands (no picture): do the monsters' and the boss's
## spots lie clear of the scenery's bodies and inside the map; is there ground a hero could be
## put on and not walk off (a pocket shut in by rocks); is the edge wall at the ground.
## With SECONDS every monster is kept awake that long and those that walk without getting
## anywhere (2 s and less than 0.3 m) are counted.
##   godot --headless --path . res://tests/tools/field_edge_probe.tscn -- [zone,zone...] [SECONDS]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const STEP := 1.0
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	Probe.build(&"warrior", 100, 500)
	ZoneData.ensure()
	var zones: Array = Array(args[0].split(",")) if args.size() > 0 and args[0] != "" else ZoneData.ZONES.keys()
	for id in zones:
		if String(id) in ["guildwar", "pvp"]:
			continue
		await main.go(StringName(id), true)
		await get_tree().create_timer(0.6).timeout
		if main.zone.zone_id != StringName(id):
			print("SKIP %s (went to %s)" % [id, main.zone.zone_id])
			continue
		_measure(String(id), main.zone)
		if args.size() > 1 and float(args[1]) > 0.0:
			await _watch(String(id), main.zone, float(args[1]))
	get_tree().quit()


func _measure(id: String, zone: Zone) -> void:
	var space := get_viewport().world_3d.direct_space_state
	var limit: float = zone.hero.field_radius
	var lines: Array = []
	for camp in zone._camps:
		var r := 0.35
		for m in camp.monsters:
			var t := MonsterData.get_monster(m)
			r = maxf(r, float(t.girth) * 0.7 if t.has("girth") else clampf(float(t.height) * 0.3, 0.35, 1.2))
		var bad := 0
		var stuck := {}
		for i in 200:
			var p := zone._camp_spot(camp)
			var hit := _hits(space, p, r)
			if not hit.is_empty():
				bad += 1
				for h in hit:
					stuck[h] = int(stuck.get(h, 0)) + 1
		var far := Vector2(camp.pos.x, camp.pos.y).length() + float(camp.radius)
		if bad > 0 or far > limit:
			lines.append("  camp %s r %.1f far %.1f/%.1f mob r %.2f: %d%% of spots in a body %s" % [camp.get("name", "?"), camp.radius, far, limit, r, bad / 2, stuck])
	if zone.data.has("boss"):
		var b := MonsterData.get_monster(zone.data.boss.monster)
		var r := float(b.girth) * 0.7 if b.has("girth") else clampf(float(b.height) * 0.3, 0.35, 1.2)
		var hit := _hits(space, zone._boss_spot, r)
		if not hit.is_empty():
			lines.append("  boss spot in a body: %s" % [hit])
	# Walk the map: cells free for a hero, joined to where it arrives.
	var n := int(ceil(limit / STEP))
	var free := {}
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			var p := Vector3(x * STEP, 0, z * STEP)
			if Vector2(p.x, p.z).length() <= limit and _hits(space, p, 0.4).is_empty():
				free[Vector2i(x, z)] = true
	var start := Vector2i(roundi(zone._start.x / STEP), roundi(zone._start.z / STEP))
	var seen := _flood(free, start)
	var pockets: Array = []
	var left := {}
	for c in free:
		if not seen.has(c):
			left[c] = true
	while not left.is_empty():
		var c: Vector2i = left.keys()[0]
		var part := _flood(left, c)
		for k in part:
			left.erase(k)
		pockets.append([part.size(), c])
	pockets.sort_custom(func(a, b): return a[0] > b[0])
	for portal in zone.portals:
		var c := Vector2i(roundi(portal.pos.x / STEP), roundi(portal.pos.z / STEP))
		var ok := false
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				ok = ok or seen.has(c + Vector2i(dx, dz))
		if not ok:
			lines.append("  portal %s at %s cannot be reached" % [portal.to, portal.pos])
	var outside: Array = []
	for m in get_tree().get_nodes_in_group("mobs"):
		if Vector2(m.global_position.x, m.global_position.z).length() > limit:
			outside.append("%s %.1f" % [m.monster_id, Vector2(m.global_position.x, m.global_position.z).length()])
	print("ZONE %s radius %.0f start %s free %d reached %d pockets %s outside %s" % [id, limit, zone._start, free.size(), seen.size(), pockets.slice(0, 6), outside])
	for l in lines:
		print(l)


func _watch(id: String, zone: Zone, seconds: float) -> void:
	zone.hero._invulnerable_until = Time.get_ticks_msec() + 10000000
	Engine.time_scale = 3.0
	var last := {}
	var stuck := {}
	var windows := 0
	var t := 0.0
	while t < seconds:
		for m in get_tree().get_nodes_in_group("mobs"):
			(m as Mob).set_dormant(false)
			last[m.get_instance_id()] = [m.global_position, m._pause <= 0.0 and not m.hostile, m._goal]
		zone._lod_timer = 1.0e9
		await get_tree().create_timer(2.0).timeout
		t += 2.0
		for m in get_tree().get_nodes_in_group("mobs"):
			var was: Variant = last.get(m.get_instance_id())
			if was == null or m.rooted():
				continue
			windows += 1
			if was[1] and m._goal == was[2] and m._pause <= 0.0 and not m.hostile and (m.global_position - was[0]).length() < 0.3:
				var key := "%s@%d,%d" % [m.monster_id, roundi(m.global_position.x), roundi(m.global_position.z)]
				stuck[key] = int(stuck.get(key, 0)) + 1
	Engine.time_scale = 1.0
	print("WATCH %s %.0f s: %d windows, stuck %s" % [id, seconds, windows, stuck])


func _flood(cells: Dictionary, from: Vector2i) -> Dictionary:
	var seen := {}
	if not cells.has(from):
		return seen
	var open := [from]
	seen[from] = true
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var o: Vector2i = c + d
			if cells.has(o) and not seen.has(o):
				seen[o] = true
				open.append(o)
	return seen


## The names of the bodies a capsule of radius r standing at p would be inside.
func _hits(space: PhysicsDirectSpaceState3D, p: Vector3, r: float) -> Array:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = r
	cap.height = maxf(1.7, r * 2.0)
	q.shape = cap
	q.transform = Transform3D(Basis(), p + Vector3(0, cap.height * 0.5 + 0.15, 0))
	q.collision_mask = 1
	var out: Array = []
	for h in space.intersect_shape(q, 4):
		var body := h.collider as Node
		if body.name != "Floor":
			out.append("%s/%s" % [body.get_parent().name, body.name])
	return out
